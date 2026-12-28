--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SeatPrompts = {}
local occupancy: { [number]: number } = {}
local playerSeat: { [number]: number } = {}
local savedMovement: { [number]: { walkSpeed: number, jumpPower: number, jumpHeight: number, useJumpPower: boolean } } = {}
local humanoidConnections: { [number]: RBXScriptConnection } = {}
local diedConnections: { [number]: RBXScriptConnection } = {}
local lastRequest: { [number]: number } = {}
local changedRemote: RemoteEvent? = nil

type Result = { ok: boolean, error: string?, seated: boolean, seatNumber: number? }

local function getRemotes(): Folder
	local root = ReplicatedStorage:FindFirstChild("SimulationMikrotik")
	if not root then
		root = Instance.new("Folder")
		root.Name = "SimulationMikrotik"
		root.Parent = ReplicatedStorage
	end
	local remotes = root:FindFirstChild("Remotes")
	if not remotes then
		remotes = Instance.new("Folder")
		remotes.Name = "Remotes"
		remotes.Parent = root
	end
	return remotes :: Folder
end

local function takeRate(player: Player): boolean
	local now = os.clock()
	local previous = lastRequest[player.UserId] or 0
	if now - previous < 0.35 then
		return false
	end
	lastRequest[player.UserId] = now
	return true
end

local function fire(player: Player, payload: { seated: boolean, seatNumber: number?, error: string? })
	if changedRemote and player.Parent == Players then
		changedRemote:FireClient(player, payload)
	end
end

local findSeat: (number) -> Seat?

local function setPrompt(seatNumber: number, enabled: boolean)
	local seat = findSeat(seatNumber)
	local prompt = seat and seat:FindFirstChild("SitPrompt")
	if prompt and prompt:IsA("ProximityPrompt") then
		prompt.Enabled = enabled and seat ~= nil and seat.Occupant == nil
	end
end

local function findSeatModel(seatNumber: number): Model?
	local existing = workspace:FindFirstChild("ModelMikrotik")
	if existing then
		for _, descendant in existing:GetDescendants() do
			if descendant:IsA("Model") and descendant:GetAttribute("SeatNumber") == seatNumber then
				return descendant
			end
		end
	end
	local classroom = workspace:FindFirstChild("NetLabClassroom")
	local workstations = classroom and classroom:FindFirstChild("Workstations")
	local model = workstations and workstations:FindFirstChild(string.format("Workstation_%02d", seatNumber))
	if model and model:IsA("Model") then return model end
	return nil
end

findSeat = function(seatNumber: number): Seat?
	local model = findSeatModel(seatNumber)
	local seat = model and model:FindFirstChild("Chair")
	if seat and seat:IsA("Seat") and seat:GetAttribute("SeatNumber") == seatNumber then
		return seat
	end
	return nil
end

local function findStandPoint(seatNumber: number): BasePart?
	local seat = findSeat(seatNumber)
	local model = seat and seat.Parent
	local stand = model and model:FindFirstChild("StandPoint")
	if stand and stand:IsA("BasePart") then
		return stand
	end
	return nil
end

local function release(player: Player, moveCharacter: boolean, send: boolean)
	local userId = player.UserId
	local seatNumber = playerSeat[userId]
	if not seatNumber then
		return
	end
	playerSeat[userId] = nil
	occupancy[seatNumber] = nil
	local seat = findSeat(seatNumber)
	if seat and seat.Occupant then
		seat.Occupant.Sit = false
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.Sit = false
		local saved = savedMovement[userId]
		if saved then
			humanoid.WalkSpeed = saved.walkSpeed
			humanoid.UseJumpPower = saved.useJumpPower
			humanoid.JumpPower = saved.jumpPower
			humanoid.JumpHeight = saved.jumpHeight
		end
		if moveCharacter then
			local standPoint = findStandPoint(seatNumber)
			if standPoint and character then
				character:PivotTo(standPoint.CFrame + Vector3.new(0, 2.5, 0))
			end
		end
	end
	savedMovement[userId] = nil
	local connection = humanoidConnections[userId]
	if connection then
		connection:Disconnect()
		humanoidConnections[userId] = nil
	end
	local diedConnection = diedConnections[userId]
	if diedConnection then
		diedConnection:Disconnect()
		diedConnections[userId] = nil
	end
	setPrompt(seatNumber, true)
	if send then
		fire(player, { seated = false, seatNumber = seatNumber })
	end
end

local function sit(player: Player, seatNumber: number, rateAlreadyTaken: boolean?): Result
	local currentSeatNumber = playerSeat[player.UserId]
	if currentSeatNumber then
		return { ok = false, error = "Kamu sudah duduk", seated = true, seatNumber = currentSeatNumber }
	end
	if not rateAlreadyTaken and not takeRate(player) then
		return { ok = false, error = "Tunggu sebentar sebelum mencoba lagi", seated = false }
	end
	if typeof(seatNumber) ~= "number" or seatNumber % 1 ~= 0 or seatNumber < 1 then
		return { ok = false, error = "Nomor kursi tidak valid", seated = false }
	end
	local seat = findSeat(seatNumber)
	if not seat then
		return { ok = false, error = "Nomor kursi tidak valid", seated = false }
	end
	if occupancy[seatNumber] or seat.Occupant then
		return { ok = false, error = "Kursi sedang dipakai", seated = false }
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not character or not humanoid or humanoid.Health <= 0 or not rootPart then
		return { ok = false, error = "Karakter belum siap", seated = false }
	end
	if (rootPart.Position - seat.Position).Magnitude > 12 then
		return { ok = false, error = "Dekati kursi terlebih dahulu", seated = false }
	end
	occupancy[seatNumber] = player.UserId
	playerSeat[player.UserId] = seatNumber
	setPrompt(seatNumber, false)
	savedMovement[player.UserId] = {
		walkSpeed = humanoid.WalkSpeed,
		jumpPower = humanoid.JumpPower,
		jumpHeight = humanoid.JumpHeight,
		useJumpPower = humanoid.UseJumpPower,
	}
	local success = pcall(function()
		seat:Sit(humanoid)
	end)
	if not success or seat.Occupant ~= humanoid or not humanoid.Sit then
		release(player, false, false)
		local failure = "Tidak bisa duduk di kursi"
		fire(player, { seated = false, error = failure })
		return { ok = false, error = failure, seated = false }
	end
	humanoid.WalkSpeed = 0
	humanoid.JumpPower = 0
	humanoid.JumpHeight = 0
	humanoidConnections[player.UserId] = humanoid.Seated:Connect(function(active: boolean)
		if not active and playerSeat[player.UserId] == seatNumber then
			release(player, true, true)
		end
	end)
	diedConnections[player.UserId] = humanoid.Died:Connect(function()
		release(player, false, true)
	end)
	fire(player, { seated = true, seatNumber = seatNumber })
	return { ok = true, seated = true, seatNumber = seatNumber }
end

function SeatPrompts.start(): ()
	occupancy = {}
	playerSeat = {}
	diedConnections = {}
	local remotes = getRemotes()
	local changed = remotes:FindFirstChild("StudioSeatChanged")
	if not changed then
		changed = Instance.new("RemoteEvent")
		changed.Name = "StudioSeatChanged"
		changed.Parent = remotes
	end
	changedRemote = changed :: RemoteEvent
	local remote = remotes:FindFirstChild("StudioSeat")
	if not remote then
		remote = Instance.new("RemoteFunction")
		remote.Name = "StudioSeat"
		remote.Parent = remotes
	end
	local seatRemote = remote :: RemoteFunction
	seatRemote.OnServerInvoke = function(player: Player, payload: any): Result
		if not takeRate(player) then
			return { ok = false, error = "Tunggu sebentar sebelum mencoba lagi", seated = playerSeat[player.UserId] ~= nil }
		end
		local ok, result = pcall(function(): Result
			if typeof(payload) ~= "table" or typeof(payload.action) ~= "string" then
				return { ok = false, error = "Permintaan tidak valid", seated = playerSeat[player.UserId] ~= nil }
			end
			if payload.action == "sit" then
				return sit(player, payload.seatNumber, true)
			elseif payload.action == "stand" then
				if not playerSeat[player.UserId] then
					return { ok = false, error = "Kamu tidak sedang duduk", seated = false }
				end
				release(player, true, true)
				return { ok = true, seated = false }
			end
			return { ok = false, error = "Aksi tidak dikenal", seated = playerSeat[player.UserId] ~= nil }
		end)
		if not ok then
			warn("[NetLab] StudioSeat handler failed")
			return { ok = false, error = "Terjadi kesalahan", seated = playerSeat[player.UserId] ~= nil }
		end
		return result
	end
	for _, instance in workspace:GetDescendants() do
		if instance:IsA("Seat") then
			local seat = instance
			local prompt = seat:FindFirstChild("SitPrompt")
			local number = seat:GetAttribute("SeatNumber")
			if prompt and prompt:IsA("ProximityPrompt") and typeof(number) == "number" and number % 1 == 0 and number >= 1 and findSeat(number) == seat then
				seat:GetPropertyChangedSignal("Occupant"):Connect(function()
					if occupancy[number] == nil then prompt.Enabled = seat.Occupant == nil end
				end)
				prompt.Triggered:Connect(function(player: Player)
					if playerSeat[player.UserId] then return end
					local ok, result = pcall(sit, player, number)
					if not ok then
						warn("[NetLab] Sit prompt handler failed")
						fire(player, { seated = false, error = "Terjadi kesalahan" })
					elseif not result.ok and not result.seated then
						fire(player, { seated = result.seated, seatNumber = result.seatNumber, error = result.error })
					end
				end)
			end
		end
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		release(player, false, false)
		lastRequest[player.UserId] = nil
	end)
	Players.PlayerAdded:Connect(function(player: Player)
		player.CharacterRemoving:Connect(function()
			release(player, false, true)
		end)
	end)
	for _, player in Players:GetPlayers() do
		player.CharacterRemoving:Connect(function()
			release(player, false, true)
		end)
	end
end

return SeatPrompts
