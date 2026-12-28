--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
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
local hiddenParts: { [BasePart]: number } = {}
local stateChanged = Instance.new("BindableEvent")
local transitionToken = 0

local function setControls(enabled: boolean)
	if not controls then
		local ok, module = pcall(function()
			return require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule"))
		end)
		if ok and module then
			local controlsOk, result = pcall(function() return module:GetControls() end)
			if controlsOk then controls = result end
		end
	end
	if controls then
		pcall(function()
			if enabled then controls:Enable() else controls:Disable() end
		end)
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

local function findCameraPoint(number: number): BasePart?
	local classroom = Workspace:FindFirstChild("NetLabClassroom")
	local workstations = classroom and classroom:FindFirstChild("Workstations")
	local workstation = workstations and workstations:FindFirstChild(string.format("Workstation_%02d", number))
	local point = workstation and workstation:FindFirstChild("CameraPoint")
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
	local camera = Workspace.CurrentCamera
	if not camera then return end
	camera.CameraType = Enum.CameraType.Scriptable
	local origin = camera.CFrame
	local started = os.clock()
	while os.clock() - started < 0.4 do
		if transitionToken ~= token then return end
		local alpha = math.clamp((os.clock() - started) / 0.4, 0, 1)
		local smooth = alpha * alpha * (3 - 2 * alpha)
		camera.CFrame = origin:Lerp(target, smooth)
		RunService.RenderStepped:Wait()
	end
	if transitionToken == token then
		camera.CFrame = target
		if done then done() end
	end
end

local function notify()
	stateChanged:Fire(seated, currentSeat)
end

local function onSeated(number: number)
	if seated then
		return
	end
	transitionToken += 1
	local token = transitionToken
	seated = true
	currentSeat = number
	hideCharacter(player.Character)
	setControls(false)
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
	transitionToken += 1
	local token = transitionToken
	seated = false
	currentSeat = nil
	if guideController then guideController.forceClose() end
	if desktopController then desktopController.setSeated(false, nil) end
	notify()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local target = if root and root:IsA("BasePart") then CFrame.lookAt(root.Position + Vector3.new(0, 1.6, 0), root.Position + Vector3.new(0, 1.6, 0) + root.CFrame.LookVector) else nil
	if target then
		tweenCamera(target, token, function()
			local camera = Workspace.CurrentCamera
			if camera then
				if humanoid then camera.CameraSubject = humanoid end
				camera.CameraType = Enum.CameraType.Custom
			end
			setControls(true)
			restoreCharacter()
		end)
	else
		local camera = Workspace.CurrentCamera
		if camera then camera.CameraType = Enum.CameraType.Custom end
		setControls(true)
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
			hideCharacter(character)
		else
			restoreCharacter()
		end
	end)
end

return SeatController
