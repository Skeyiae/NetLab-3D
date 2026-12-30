--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local Workspace = game:GetService("Workspace")
local NetBridge = require(script.Parent.Parent.Net.NetBridge)
local Toast = require(script.Parent.Toast)

local SeatController = {}
type DesktopApi = { setSeated: (boolean, number?) -> () }
type GuideApi = { forceClose: () -> (), refreshMode: () -> () }
local player = Players.LocalPlayer
local seated = false
local currentSeat: number? = nil
local desktopController: DesktopApi? = nil
local guideController: GuideApi? = nil
local controls: any = nil
local controlsLoading = false
local controlsEnabled = true
local hiddenParts: { [BasePart]: number } = {}
local stateChanged = Instance.new("BindableEvent")
local transitionToken = 0
local cameraTweenConnection: RBXScriptConnection? = nil
local promptsPreviouslyEnabled = true
local promptsSuppressed = false

local function setControls(enabled: boolean)
	controlsEnabled = enabled
	if controls then
		pcall(function()
			if enabled then controls:Enable() else controls:Disable() end
		end)
		return
	end
	if enabled or controlsLoading then return end
	local playerScripts = player:FindFirstChild("PlayerScripts")
	local playerModule = playerScripts and playerScripts:FindFirstChild("PlayerModule")
	if not playerModule or not playerModule:IsA("ModuleScript") then return end
	controlsLoading = true
	task.spawn(function()
		local ok, module = pcall(require, playerModule)
		if ok and module then
			local controlsOk, result = pcall(function() return module:GetControls() end)
			if controlsOk and result then
				controls = result
				pcall(function()
					if controlsEnabled then controls:Enable() else controls:Disable() end
				end)
			end
		end
		controlsLoading = false
	end)
end

local function cancelCameraTween()
	if cameraTweenConnection then
		cameraTweenConnection:Disconnect()
		cameraTweenConnection = nil
	end
end

local function hideCharacter(character: Model?)
	if not character then return end
	for _, descendant in character:GetDescendants() do
		if descendant:IsA("BasePart") then
			hiddenParts[descendant] = descendant.LocalTransparencyModifier
			descendant.LocalTransparencyModifier = 1
		end
	end
end

local function restoreCharacter()
	for part, transparency in hiddenParts do
		if part.Parent then part.LocalTransparencyModifier = transparency end
	end
	hiddenParts = {}
end

local function findSeatModel(number: number): Model?
	local existing = Workspace:FindFirstChild("ModelMikrotik")
	if existing then
		for _, descendant in existing:GetDescendants() do
			if descendant:IsA("Model") and descendant:GetAttribute("SeatNumber") == number then
				local seat = descendant:FindFirstChild("Chair")
				if seat and seat:IsA("Seat") and seat:GetAttribute("SeatNumber") == number then return descendant end
			end
		end
	end
	local classroom = Workspace:FindFirstChild("NetLabClassroom")
	local workstations = classroom and classroom:FindFirstChild("Workstations")
	local workstation = workstations and workstations:FindFirstChild(string.format("Workstation_%02d", number))
	if workstation and workstation:IsA("Model") and workstation:GetAttribute("SeatNumber") == number then return workstation end
	return nil
end

local function findSeat(number: number): Seat?
	local model = findSeatModel(number)
	local seat = model and model:FindFirstChild("Chair")
	if seat and seat:IsA("Seat") and seat:GetAttribute("SeatNumber") == number then return seat end
	return nil
end

local function findCameraPoint(number: number): BasePart?
	local model = findSeatModel(number)
	local point = model and model:FindFirstChild("CameraPoint")
	if point and point:IsA("BasePart") then return point end
	return nil
end

function SeatController.getCameraPoint(number: number): BasePart?
	return findCameraPoint(number)
end

local function waitForCameraPoint(number: number, token: number): BasePart?
	for _ = 1, 24 do
		if transitionToken ~= token or not seated then return nil end
		local point = findCameraPoint(number)
		if point then return point end
		task.wait(0.1)
	end
	return nil
end

local function tweenCamera(target: CFrame, token: number, done: (() -> ())?)
	cancelCameraTween()
	local camera = Workspace.CurrentCamera
	if not camera then
		if done then done() end
		return
	end
	camera.CameraType = Enum.CameraType.Scriptable
	local origin = camera.CFrame
	local started = os.clock()
	cameraTweenConnection = RunService.RenderStepped:Connect(function()
		if transitionToken ~= token or Workspace.CurrentCamera ~= camera then
			cancelCameraTween()
			if transitionToken == token and done then done() end
			return
		end
		local alpha = math.clamp((os.clock() - started) / 0.4, 0, 1)
		local smooth = alpha * alpha * (3 - 2 * alpha)
		camera.CFrame = origin:Lerp(target, smooth)
		if alpha >= 1 then
			camera.CFrame = target
			cancelCameraTween()
			if done then done() end
		end
	end)
end

local function notify()
	stateChanged:Fire(seated, currentSeat)
end

local function onSeated(number: number)
	if seated then
		return
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local seat = findSeat(number)
	if humanoid and seat then
		-- Seat welds are client-authoritative, so realize the server-confirmed seat locally too.
		seat:Sit(humanoid)
	end
	transitionToken += 1
	cancelCameraTween()
	local token = transitionToken
	seated = true
	currentSeat = number
	hideCharacter(player.Character)
	setControls(false)
	if not promptsSuppressed then
		promptsPreviouslyEnabled = ProximityPromptService.Enabled
		promptsSuppressed = true
	end
	ProximityPromptService.Enabled = false
	if desktopController then desktopController.setSeated(true, number) end
	if guideController then
		guideController.forceClose()
		task.delay(0.5, function()
			if seated and currentSeat == number and guideController then
				guideController.refreshMode()
			end
		end)
	end
	notify()
	task.spawn(function()
		local point = waitForCameraPoint(number, token)
		if not point then
			if transitionToken == token then Toast.show("Tampilan kursi belum siap.") end
			return
		end
		tweenCamera(point.CFrame, token, nil)
	end)
end

local function onStanding()
	if not seated then return end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.Sit = false
	end
	transitionToken += 1
	cancelCameraTween()
	local token = transitionToken
	seated = false
	currentSeat = nil
	if guideController then guideController.forceClose() end
	if desktopController then desktopController.setSeated(false, nil) end
	notify()
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local target = if root and root:IsA("BasePart") then CFrame.lookAt(root.Position + Vector3.new(0, 1.6, 0), root.Position + Vector3.new(0, 1.6, 0) + root.CFrame.LookVector) else nil
	if target then
		tweenCamera(target, token, function()
			local camera = Workspace.CurrentCamera
			if camera then
				if humanoid then camera.CameraSubject = humanoid end
				camera.CameraType = Enum.CameraType.Custom
			end
			setControls(true)
			ProximityPromptService.Enabled = promptsPreviouslyEnabled
			promptsSuppressed = false
			restoreCharacter()
		end)
	else
		local camera = Workspace.CurrentCamera
		if camera then camera.CameraType = Enum.CameraType.Custom end
		setControls(true)
		ProximityPromptService.Enabled = promptsPreviouslyEnabled
		promptsSuppressed = false
		restoreCharacter()
	end
end

function SeatController.isSeated(): boolean
	return seated
end

function SeatController.getSeatNumber(): number?
	return currentSeat
end

function SeatController.stand(): ()
	local result = NetBridge.invokeStudioSeat({ action = "stand" })
	if not result.ok then Toast.show(result.error or "Tidak bisa berdiri sekarang.") end
end

function SeatController.onStateChanged(callback: (boolean, number?) -> ()): RBXScriptConnection
	return stateChanged.Event:Connect(callback)
end

function SeatController.bind(desktopApi: DesktopApi, guideApi: GuideApi): ()
	desktopController = desktopApi
	guideController = guideApi
end

function SeatController.start(): ()
	local root = ReplicatedStorage:WaitForChild("SimulationMikrotik", 10)
	local remotes = root and root:WaitForChild("Remotes", 10)
	local changed = remotes and remotes:WaitForChild("StudioSeatChanged", 10)
	if changed and changed:IsA("RemoteEvent") then
		changed.OnClientEvent:Connect(function(payload: any)
			if typeof(payload) ~= "table" or typeof(payload.seated) ~= "boolean" then return end
			if payload.error then Toast.show(tostring(payload.error)) end
			if payload.seated and typeof(payload.seatNumber) == "number" then
				onSeated(payload.seatNumber)
			elseif not payload.seated then
				onStanding()
			end
		end)
	else
		Toast.show("Layanan kursi belum siap.")
	end
	player.CharacterAdded:Connect(function(character: Model)
		if seated then
			task.spawn(function()
				local humanoid = character:WaitForChild("Humanoid", 10)
				local root = character:WaitForChild("HumanoidRootPart", 10)
				if humanoid and root and player.Character == character and seated then
					onStanding()
				else
					restoreCharacter()
				end
			end)
		else
			restoreCharacter()
		end
	end)
end

return SeatController
