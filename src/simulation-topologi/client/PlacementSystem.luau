-- PlacementSystem.luau
-- Handle device placement: ghost model, validation, placement

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local DeviceTypes = require(ReplicatedStorage.SimulationMikrotik.Shared.DeviceTypes)
local Remotes = require(ReplicatedStorage.SimulationMikrotik.Shared.NetworkRemotes)

local PlacementSystem = {}
PlacementSystem.isPlacing = false
PlacementSystem.currentDeviceType = nil
PlacementSystem.ghostModel = nil
PlacementSystem.placementConnection = nil
PlacementSystem.isCableMode = false -- Track if in cable/connection mode
PlacementSystem.connectionMode = nil -- Reference to ConnectionMode module
PlacementSystem.deviceModelTemplates = {} -- Cache of device models from ReplicatedStorage

-- Helper: Load device model templates
local function LoadDeviceModels()
	-- Try to find DeviceModels folder
	local possiblePaths = {
		ReplicatedStorage:FindFirstChild("DeviceModels"),
		ReplicatedStorage:FindFirstChild("Models"),
		ReplicatedStorage:FindFirstChild("Devices"),
	}
	
	for _, folder in ipairs(possiblePaths) do
		if folder then
			print("[PlacementSystem] Found device models at:", folder:GetFullName())
			
			-- Load models
			local deviceMap = {
				PC = "PC",
				Switch = "Switch",
				Router = "Router",
				Firewall = "Firewall",
				AccessPoint = "AP",
				Server = "Server",
			}
			
			for deviceType, modelName in pairs(deviceMap) do
				local template = folder:FindFirstChild(modelName)
				if template then
					PlacementSystem.deviceModelTemplates[deviceType] = template
					print("[PlacementSystem] Loaded template for:", deviceType)
				end
			end
			
			return
		end
	end
	
	warn("[PlacementSystem] No device models folder found - using fallback ghost models")
end

-- Helper: Create a ghost model from template
local function CreateGhostFromTemplate(deviceType: string): Model | Part | nil
	local template = PlacementSystem.deviceModelTemplates[deviceType]
	if not template then
		return nil
	end
	
	local ghost = template:Clone()
	ghost.Name = "GhostModel"
	
	-- Handle Model objects (like PC with multiple parts)
	if ghost:IsA("Model") then
		-- Make all parts transparent and non-collidable
		for _, descendant in ipairs(ghost:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.Transparency = 0.5
				descendant.CanCollide = false
				descendant.Anchored = true -- IMPORTANT: Anchor all parts!
				descendant.CastShadow = true -- Keep shadow for ground reference
				descendant.Material = Enum.Material.ForceField -- Cool ghost effect
			end
			-- Keep surface guis visible but make them transparent too
			if descendant:IsA("SurfaceGui") then
				for _, child in ipairs(descendant:GetDescendants()) do
					if child:IsA("GuiObject") then
						child.BackgroundTransparency = 0.7
						child.TextTransparency = 0.5
					end
				end
			end
		end
		
		-- Set PrimaryPart if not set
		if not ghost.PrimaryPart then
			for _, child in ipairs(ghost:GetChildren()) do
				if child:IsA("BasePart") then
					ghost.PrimaryPart = child
					break
				end
			end
		end
		
		-- Anchor the PrimaryPart explicitly
		if ghost.PrimaryPart then
			ghost.PrimaryPart.Anchored = true
		end
	-- Handle single Part/MeshPart objects (like Switch, Router, Server)
	elseif ghost:IsA("BasePart") then
		ghost.Transparency = 0.5
		ghost.CanCollide = false
		ghost.Anchored = true
		ghost.CastShadow = true
		ghost.Material = Enum.Material.ForceField
		
		-- Also handle any descendants (decals, surface guis, etc)
		for _, descendant in ipairs(ghost:GetDescendants()) do
			if descendant:IsA("SurfaceGui") then
				for _, child in ipairs(descendant:GetDescendants()) do
					if child:IsA("GuiObject") then
						child.BackgroundTransparency = 0.7
						child.TextTransparency = 0.5
					end
				end
			end
		end
	end
	
	return ghost
end

-- Helper: Create a ghost model (semi-transparent preview)
local function CreateGhostModel(deviceType: string): Model | Part
	-- Try to create from template first
	local ghostFromTemplate = CreateGhostFromTemplate(deviceType)
	if ghostFromTemplate then
		print("[PlacementSystem] Created ghost from template for:", deviceType)
		return ghostFromTemplate
	end
	
	-- Fallback: create simple Part ghost
	print("[PlacementSystem] Using fallback Part ghost for:", deviceType)
	local size = DeviceTypes:GetProperties(deviceType).Size
	local color = DeviceTypes:GetProperties(deviceType).Color

	local ghost = Instance.new("Part")
	ghost.Name = "GhostModel"
	ghost.Shape = Enum.PartType.Block
	ghost.Size = size
	ghost.Color = color
	ghost.Transparency = 0.5
	ghost.CanCollide = false
	ghost.Anchored = true  -- IMPORTANT: Prevent falling
	ghost.CastShadow = true
	ghost.TopSurface = Enum.SurfaceType.Smooth
	ghost.BottomSurface = Enum.SurfaceType.Smooth
	ghost.Material = Enum.Material.ForceField

	return ghost
end

-- Helper: Check if placement position is valid
local function IsValidPlacement(position: Vector3): boolean
	-- Check if position is valid (allow Y = 0 for baseplate)
	if position.Y < -10 then -- Allow baseplate at Y=0
		return false
	end

	-- Check if position is within arena bounds (roughly)
	local maxDistance = 500 -- Increased from 200
	if position.Magnitude > maxDistance then
		return false
	end

	-- Skip overlap check for now - just return true if basic checks pass
	return true
	
	--[[ DISABLED OVERLAP CHECK - Enable later if needed
	-- Simple overlap check
	local size = Vector3.new(5, 5, 5)
	local cframe = CFrame.new(position)
	local overlapParams = OverlapParams.new()
	overlapParams.FilterType = Enum.RaycastFilterType.Exclude
	overlapParams.FilterDescendantsInstances = {Players.LocalPlayer.Character}
	
	-- Try GetPartBoundsInBox if available
	local success, partsInRegion = pcall(function()
		return workspace:GetPartBoundsInBox(cframe, size, overlapParams)
	end)
	
	if not success then
		-- Fallback: just return true if GetPartBoundsInBox not available
		return true
	end
	
	for _, part in ipairs(partsInRegion) do
		-- Ignore ghost model
		if part.Name == "GhostModel" then
			continue
		end
		-- Ignore baseplate/terrain
		if part.Name == "Baseplate" or part.Parent == workspace.Terrain then
			continue
		end
		-- Found an obstruction
		if part.Parent ~= nil and part:IsDescendantOf(workspace) then
			return false
		end
	end

	return true
	]]--
end

-- Start placement mode
function PlacementSystem:StartPlacement(deviceType: string)
	-- Check if this is a cable type (connection tool)
	if DeviceTypes:IsCableType(deviceType) then
		self:StartCableMode(deviceType)
		return
	end
	
	if not DeviceTypes:IsValidType(deviceType) then
		warn("[PlacementSystem] Invalid device type:", deviceType)
		return
	end

	-- Cancel previous placement if any
	if self.isPlacing then
		self:CancelPlacement()
	end

	self.isPlacing = true
	self.isCableMode = false
	self.currentDeviceType = deviceType

	-- Create ghost model
	self.ghostModel = CreateGhostModel(deviceType)
	self.ghostModel.Parent = workspace

	print("[PlacementSystem] Created ghost model for:", deviceType)

	-- Connect mouse movement
	self.placementConnection = game:GetService("RunService").RenderStepped:Connect(function()
		if not self.isPlacing or not self.ghostModel then
			return
		end

		local player = Players.LocalPlayer
		local mouse = player:GetMouse()
		local camera = workspace.CurrentCamera
		
		-- Get mouse ray from camera using ViewportPointToRay for accuracy
		local unitRay = camera:ViewportPointToRay(mouse.X, mouse.Y)
		local rayOrigin = unitRay.Origin
		local rayDirection = unitRay.Direction * 1000

		-- Use RaycastParams for more accurate results
		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		
		-- Build filter list: character AND ghost model
		local filterList = {self.ghostModel}
		if player.Character then
			table.insert(filterList, player.Character)
		end
		raycastParams.FilterDescendantsInstances = filterList
		
		-- Only hit terrain and workspace parts
		raycastParams.IgnoreWater = true
		
		local raycastResult = workspace:Raycast(rayOrigin, rayDirection, raycastParams)
		
		if raycastResult then
			-- Position ghost at ground level (bottom touching surface)
			local groundPosition = raycastResult.Position
			
			-- For Model ghosts (like PC with multiple parts)
			if self.ghostModel:IsA("Model") then
				-- Find the actual lowest point among all parts (same as server)
				local lowestY = math.huge
				local highestY = -math.huge
				
				for _, descendant in ipairs(self.ghostModel:GetDescendants()) do
					if descendant:IsA("BasePart") then
						local partBottom = descendant.Position.Y - (descendant.Size.Y / 2)
						local partTop = descendant.Position.Y + (descendant.Size.Y / 2)
						
						if partBottom < lowestY then
							lowestY = partBottom
						end
						if partTop > highestY then
							highestY = partTop
						end
					end
				end
				
				-- Calculate offset to move lowest point to ground
				local currentLowest = lowestY
				local targetLowest = groundPosition.Y + 0.05 -- Small offset to prevent z-fighting
				local offsetY = targetLowest - currentLowest
				
				-- Calculate target pivot Y position
				local currentPivot = self.ghostModel:GetPivot()
				local targetPivotY = currentPivot.Position.Y + offsetY
				
				-- Set target position: use raycast hit X/Z, calculated pivot Y
				local targetPosition = Vector3.new(groundPosition.X, targetPivotY, groundPosition.Z)
				
				-- Move ghost smoothly (no rotation, keep upright)
				self.ghostModel:PivotTo(CFrame.new(targetPosition))
			-- For single Part/MeshPart ghosts (like Switch, Router, Server)
			elseif self.ghostModel:IsA("BasePart") then
				local deviceSize = self.ghostModel.Size
				-- Position so bottom touches ground
				local targetPosition = groundPosition + Vector3.new(0, deviceSize.Y / 2, 0)
				self.ghostModel.CFrame = CFrame.new(targetPosition)
			end

			-- Update color/material based on validity
			local isValid = IsValidPlacement(groundPosition)
			
			-- Update color for Model ghosts
			if self.ghostModel:IsA("Model") then
				for _, descendant in ipairs(self.ghostModel:GetDescendants()) do
					if descendant:IsA("BasePart") then
						if isValid then
							descendant.Color = Color3.fromRGB(100, 255, 100) -- Light green
						else
							descendant.Color = Color3.fromRGB(255, 100, 100) -- Light red
						end
					end
				end
			-- Update color for single Part ghosts
			elseif self.ghostModel:IsA("BasePart") then
				if isValid then
					self.ghostModel.Color = Color3.fromRGB(100, 255, 100) -- Light green
				else
					self.ghostModel.Color = Color3.fromRGB(255, 100, 100) -- Light red
				end
			end
		else
			-- No raycast hit - hide ghost or move it far away
			if self.ghostModel:IsA("Model") then
				self.ghostModel:PivotTo(CFrame.new(0, -1000, 0))
			elseif self.ghostModel:IsA("BasePart") then
				self.ghostModel.CFrame = CFrame.new(0, -1000, 0)
			end
		end
	end)

	print("[PlacementSystem] Started placement mode for:", deviceType)
end

-- Start cable/connection mode
function PlacementSystem:StartCableMode(cableType: string)
	-- Cancel previous placement if any
	if self.isPlacing then
		self:CancelPlacement()
	end

	self.isPlacing = true
	self.isCableMode = true
	self.currentDeviceType = cableType

	print("[PlacementSystem] Started cable mode:", cableType)
	
	-- Delegate to ConnectionMode
	if self.connectionMode then
		self.connectionMode:StartConnectionMode(cableType)
	else
		warn("[PlacementSystem] ConnectionMode module not initialized")
	end
end

-- Cancel placement
function PlacementSystem:CancelPlacement()
	if not self.isPlacing then
		return
	end

	-- If in cable mode, cancel connection mode
	if self.isCableMode and self.connectionMode then
		self.connectionMode:CancelConnectionMode()
	end

	self.isPlacing = false
	self.isCableMode = false
	self.currentDeviceType = nil

	if self.placementConnection then
		self.placementConnection:Disconnect()
		self.placementConnection = nil
	end

	if self.ghostModel then
		self.ghostModel:Destroy()
		self.ghostModel = nil
	end

	print("[PlacementSystem] Cancelled placement")
end

-- Complete placement
function PlacementSystem:CompletePlacement(position: Vector3): boolean
	if not self.isPlacing or not self.currentDeviceType then
		warn("[PlacementSystem] Cannot complete placement - not in placement mode")
		return false
	end

	print("[PlacementSystem] Attempting to complete placement at:", position)

	-- Validate placement
	if not IsValidPlacement(position) then
		warn("[PlacementSystem] Invalid placement position")
		return false
	end
	
	print("[PlacementSystem] Position validated, sending to server...")

	-- Send placement request to server
	Remotes.PlaceDevice:FireServer(self.currentDeviceType, position)

	-- Cancel placement mode
	self:CancelPlacement()
	
	print("[PlacementSystem] Placement request sent!")

	return true
end

-- Setup input for placement
function PlacementSystem:SetupInputHandlers()
	-- Left click to place
	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		-- Skip if typing in chat or clicking UI
		if gameProcessed then
			return
		end

		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			if self.isPlacing then
				-- Skip if in cable mode (handled differently)
				if self.isCableMode then
					return
				end
				
				-- USE GHOST POSITION directly - this ensures WYSIWYG (What You See Is What You Get)
				if self.ghostModel then
					local groundPosition = nil
					
					if self.ghostModel:IsA("Model") then
						-- Calculate center X/Z from all parts (not just pivot)
						local sumX, sumZ, partCount = 0, 0, 0
						local lowestY = math.huge
						
						for _, descendant in ipairs(self.ghostModel:GetDescendants()) do
							if descendant:IsA("BasePart") then
								sumX = sumX + descendant.Position.X
								sumZ = sumZ + descendant.Position.Z
								partCount = partCount + 1
								
								local partBottom = descendant.Position.Y - (descendant.Size.Y / 2)
								if partBottom < lowestY then
									lowestY = partBottom
								end
							end
						end
						
						local centerX = sumX / partCount
						local centerZ = sumZ / partCount
						local groundY = lowestY - 0.05
						
						groundPosition = Vector3.new(centerX, groundY, centerZ)
					elseif self.ghostModel:IsA("BasePart") then
						local ghostPos = self.ghostModel.Position
						local ghostSize = self.ghostModel.Size
						local groundY = ghostPos.Y - (ghostSize.Y / 2)
						groundPosition = Vector3.new(ghostPos.X, groundY, ghostPos.Z)
					end
					
					if groundPosition then
						self:CompletePlacement(groundPosition)
					else
						warn("[PlacementSystem] Could not determine ground position from ghost")
					end
				else
					warn("[PlacementSystem] No ghost model found")
				end
			end
		end

		-- Esc to cancel
		if input.KeyCode == Enum.KeyCode.Escape then
			if self.isPlacing then
				print("[PlacementSystem] ESC pressed, cancelling placement")
				self:CancelPlacement()
			end
		end
	end)
	
	print("[PlacementSystem] Input handlers setup complete")
end

-- Initialize
function PlacementSystem:Init(connectionModeModule)
	self.connectionMode = connectionModeModule
	
	-- Load device model templates
	LoadDeviceModels()
	
	self:SetupInputHandlers()
	print("[PlacementSystem] Initialized")
end

return PlacementSystem
