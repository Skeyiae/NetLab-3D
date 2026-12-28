--!strict
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local GuideSurface = require(script.Parent.Parent.UI.GuideSurface)
local NetBridge = require(script.Parent.Parent.Net.NetBridge)
local Toast = require(script.Parent.Toast)

local GuideController = {}
type SeatApi = { isSeated: () -> boolean }
type DesktopApi = { setModeLabel: (string) -> (), setTabletOpen: (boolean) -> () }
local seatController: SeatApi? = nil
local desktopController: DesktopApi? = nil
local model: Model? = nil
local bezel: BasePart? = nil
local display: BasePart? = nil
local surfaceGui: SurfaceGui? = nil
local view: GuideSurface.View? = nil
local closeGui: ScreenGui? = nil
local isOpen = false
local requestToken = 0
local animationToken = 0
local animationAlpha = 0
local levelId = "L0"
local page = 1
local renderConnection: RBXScriptConnection? = nil
local tabs = { "Tugas", "Materi", "Langkah", "Perintah", "Istilah" }

local function destroyTablet()
	if renderConnection then
		renderConnection:Disconnect()
		renderConnection = nil
	end
	if closeGui then
		closeGui:Destroy()
		closeGui = nil
	end
	if surfaceGui then
		surfaceGui:Destroy()
		surfaceGui = nil
	end
	if model then
		model:Destroy()
		model = nil
	end
	bezel = nil
	display = nil
	surfaceGui = nil
	view = nil
	isOpen = false
end

local function createOverlayButton()
	if closeGui then
		closeGui:Destroy()
		closeGui = nil
	end
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	closeGui = Instance.new("ScreenGui")
	closeGui.Name = "NetLabGuideControls"
	closeGui.ResetOnSpawn = false
	closeGui.DisplayOrder = 12
	closeGui.Parent = playerGui
	local button = Instance.new("TextButton")
	button.Name = "CloseGuide"
	button.AnchorPoint = Vector2.new(1, 1)
	button.Position = UDim2.new(0.98, 0, 0.88, 0)
	button.Size = UDim2.fromScale(0.28, 0.09)
	button.BackgroundColor3 = Color3.fromRGB(235, 87, 87)
	button.BorderSizePixel = 0
	button.Text = "Tutup Buku (J)"
	button.TextColor3 = Color3.fromRGB(255, 255, 255)
	button.TextSize = 16
	button.TextWrapped = true
	button.Font = Enum.Font.BuilderSans
	button.Parent = closeGui
	local constraint = Instance.new("UISizeConstraint")
	constraint.MinSize = Vector2.new(150, 48)
	constraint.Parent = button
	button.Activated:Connect(function() GuideController.close() end)
end

local function makeTablet()
	local newModel = Instance.new("Model")
	newModel.Name = "NetLabGuideTablet"
	local frame = Instance.new("Part")
	frame.Name = "Bezel"
	frame.Size = Vector3.new(5.8, 3.95, 0.22)
	frame.Anchored = true
	frame.CanCollide = false
	frame.CanTouch = false
	frame.CanQuery = true
	frame.Color = Color3.fromRGB(11, 15, 23)
	frame.Material = Enum.Material.SmoothPlastic
	frame.Parent = newModel
	local screen = Instance.new("Part")
	screen.Name = "Screen"
	screen.Size = Vector3.new(5.54, 3.69, 0.06)
	screen.Anchored = true
	screen.CanCollide = false
	screen.CanTouch = false
	screen.CanQuery = true
	screen.Color = Color3.fromRGB(16, 24, 38)
	screen.Material = Enum.Material.SmoothPlastic
	screen.Parent = newModel
	newModel.PrimaryPart = frame
	newModel.Parent = Workspace
	bezel = frame
	display = screen
	view = GuideSurface.create(screen, {
		selectLevel = function(value: string)
			levelId = value
			GuideController.loadPage()
		end,
		selectPage = function(value: number)
			page = value
			GuideController.loadPage()
		end,
		nextPage = function()
			page = page % 5 + 1
			GuideController.loadPage()
		end,
		previousPage = function()
			page = (page + 3) % 5 + 1
			GuideController.loadPage()
		end,
		close = function() GuideController.close() end,
	})
	surfaceGui = view.surface
	if surfaceGui then surfaceGui.Enabled = false end
	return newModel
end

local function tabletCFrame(alpha: number): CFrame?
	local camera = Workspace.CurrentCamera
	if not camera then return nil end
	local compact = camera.ViewportSize.X < 700 or camera.ViewportSize.X / math.max(camera.ViewportSize.Y, 1) < 1.1
	if bezel and display then
		if compact then
			bezel.Size = Vector3.new(4.4, 3.3, 0.22)
			display.Size = Vector3.new(4.14, 3.04, 0.06)
		else
			bezel.Size = Vector3.new(5.8, 3.95, 0.22)
			display.Size = Vector3.new(5.54, 3.69, 0.06)
		end
	end
	local from = if compact then CFrame.new(-1.2, -0.4, -3.4) else CFrame.new(-2.0, -0.3, -4.6)
	local closed = if compact then CFrame.new(-0.15, -2.6, -4.8) else CFrame.new(-4.6, -1.8, -4.6)
	return camera.CFrame * closed:Lerp(from, alpha)
end

local function setTabletCFrame(cf: CFrame)
	if not model or not bezel or not display then return end
	model:PivotTo(cf)
	display.CFrame = cf * CFrame.new(0, 0, 0.145)
end

local function animate(opening: boolean, token: number)
	if not model or not surfaceGui then return end
	local camera = Workspace.CurrentCamera
	if not camera then return end
	local started = os.clock()
	local duration = 0.25
	while os.clock() - started < duration and model and animationToken == token do
		local progress = math.clamp((os.clock() - started) / duration, 0, 1)
		local smooth = progress * progress * (3 - 2 * progress)
		local alpha = if opening then smooth else 1 - smooth
		animationAlpha = alpha
		local cf = tabletCFrame(alpha)
		if cf then setTabletCFrame(cf) end
		RunService.RenderStepped:Wait()
	end
	if opening and animationToken == token then
		animationAlpha = 1
		local cf = tabletCFrame(1)
		if cf then setTabletCFrame(cf) end
	end
	if not opening and animationToken == token then
		animationAlpha = 0
		if surfaceGui then surfaceGui.Enabled = false end
		if closeGui then
			closeGui:Destroy()
			closeGui = nil
		end
		if bezel then bezel.Transparency = 1 end
		if display then display.Transparency = 1 end
		if renderConnection then
			renderConnection:Disconnect()
			renderConnection = nil
		end
		if desktopController then desktopController.setTabletOpen(false) end
	end
end

function GuideController.loadPage(): ()
	if not isOpen or not view then return end
	requestToken += 1
	local token = requestToken
	view:setContent("Memuat halaman panduan…", page, 5, levelId, tabs[page])
	task.spawn(function()
		local result = NetBridge.getGuidePage(levelId, page)
		if token ~= requestToken or not isOpen or not view then return end
		if result.ok and typeof(result.text) == "string" then
			view:setContent(result.text, result.page or page, result.totalPages or 5, result.levelId or levelId, result.tab or tabs[page])
			if desktopController then desktopController.setModeLabel("Mode Belajar") end
		else
			local message = result.error or "Halaman tidak tersedia."
			view:setContent(message, page, 5, levelId, tabs[page])
			if desktopController then desktopController.setModeLabel("Mode selain Belajar") end
			Toast.show(message)
		end
	end)
end

function GuideController.refreshMode(): ()
	if not desktopController then return end
	task.spawn(function()
		local result = NetBridge.getGuidePage("L0", 1)
		if result.ok then
			desktopController.setModeLabel("Mode Belajar")
		elseif result.error == "Buku panduan hanya tersedia di mode Belajar" then
			desktopController.setModeLabel("Mode selain Belajar")
		end
	end)
end

function GuideController.open(): ()
	if isOpen or not seatController or not seatController.isSeated() then return end
	if not model then model = makeTablet() end
	if not model or not surfaceGui or not bezel or not display then return end
	isOpen = true
	animationAlpha = 0
	bezel.Transparency = 0
	display.Transparency = 0
	local closedPosition = tabletCFrame(0)
	if closedPosition then setTabletCFrame(closedPosition) end
	surfaceGui.Enabled = true
	createOverlayButton()
	if desktopController then desktopController.setTabletOpen(true) end
	if renderConnection then renderConnection:Disconnect() end
	renderConnection = RunService.RenderStepped:Connect(function()
		local cf = tabletCFrame(animationAlpha)
		if cf then setTabletCFrame(cf) end
	end)
	animationToken += 1
	local token = animationToken
	task.spawn(function() animate(true, token) end)
	GuideController.loadPage()
end

function GuideController.close(): ()
	if not isOpen then return end
	isOpen = false
	requestToken += 1
	animationToken += 1
	local token = animationToken
	task.spawn(function() animate(false, token) end)
end

function GuideController.toggle(): ()
	if isOpen then GuideController.close() else GuideController.open() end
end

function GuideController.forceClose(): ()
	requestToken += 1
	animationToken += 1
	if desktopController then desktopController.setTabletOpen(false) end
	destroyTablet()
end

function GuideController.bind(seatApi: SeatApi, desktopApi: DesktopApi): ()
	seatController = seatApi
	desktopController = desktopApi
end

function GuideController.start(): ()
	UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if processed or input.KeyCode ~= Enum.KeyCode.J then return end
		if seatController and seatController.isSeated() then GuideController.toggle() end
	end)
end

return GuideController
