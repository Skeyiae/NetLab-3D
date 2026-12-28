--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local projectFolder = ReplicatedStorage:FindFirstChild("SimulationMikrotik")
if not projectFolder then
	projectFolder = Instance.new("Folder")
	projectFolder.Name = "SimulationMikrotik"
	projectFolder.Parent = ReplicatedStorage
end
local sharedFolder = projectFolder:FindFirstChild("Shared")
if not sharedFolder then
	sharedFolder = Instance.new("Folder")
	sharedFolder.Name = "Shared"
	sharedFolder.Parent = projectFolder
end
local remoteFolder = projectFolder:FindFirstChild("Remotes")
if not remoteFolder then
	remoteFolder = Instance.new("Folder")
	remoteFolder.Name = "Remotes"
	remoteFolder.Parent = projectFolder
end

local StudioRuntime = require(script.Studio.StudioRuntime)
StudioRuntime.start()

local SeatService = require(script.Services.SeatService)
local SessionService = require(script.Services.SessionService)
local ClassService = require(script.Services.ClassService)
local Net = require(script.Services.Net)
local RemoteNames = require(sharedFolder.RemoteNames)

local seats = SeatService.new({
	getSeatNumber = function(seat: Seat): number?
		local value = seat:GetAttribute("SeatNumber")
		return if type(value) == "number" then value else nil
	end,
	getOccupantUserId = function(seat: Seat): number?
		local occupant = seat.Occupant
		local character = occupant and occupant.Parent
		local player = character and Players:GetPlayerFromCharacter(character)
		return player and player.UserId or nil
	end,
	connectOccupantChanged = function(seat: Seat, callback: () -> ()): RBXScriptConnection
		return seat:GetPropertyChangedSignal("Occupant"):Connect(callback)
	end,
})

local function registerSeat(instance: Instance)
	if instance:IsA("Seat") and instance:GetAttribute("SeatNumber") ~= nil then
		local result = seats:registerSeat(instance)
		if not result.ok then
			warn(`[NetLab] Kursi tidak terdaftar: {result.error}`)
		end
	end
end

for _, instance in workspace:GetDescendants() do
	registerSeat(instance)
end
workspace.DescendantAdded:Connect(registerSeat)

local sessions = SessionService.new({ seats = seats })
local _classes = ClassService.new(sessions)
local net = Net.new({
	remoteNames = RemoteNames,
	remoteFactory = function(name: string, className: string): Instance
		local remote = Instance.new(className)
		remote.Name = name
		return remote
	end,
	warnHandler = warn,
	actionHandler = function(player: Player, payload: any)
		return sessions:handle(player, payload)
	end,
	startHandler = function(player: Player, levelId: string, mode: string)
		return sessions:start(player, levelId, mode)
	end,
	rollHandler = function(player: Player, rollNumber: number)
		return seats:setRollNumber(player.UserId, rollNumber)
	end,
})

net:init(remoteFolder)

local function registerPlayer(player: Player)
	seats:registerPlayer(player.UserId)
	sessions:registerPlayer(player)
	player.CharacterRemoving:Connect(function()
		seats:releaseSeatForUser(player.UserId)
	end)
	player.CharacterAdded:Connect(function()
		seats:registerPlayer(player.UserId)
	end)
end

Players.PlayerAdded:Connect(registerPlayer)
Players.PlayerRemoving:Connect(function(player: Player)
	sessions:stop(player)
	seats:releasePlayer(player.UserId)
	net:removePlayer(player.UserId)
	end)
for _, player in Players:GetPlayers() do
	registerPlayer(player)
end

print("[NetLab] server started")
