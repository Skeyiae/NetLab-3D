--!strict
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local UIKit = require(script.Parent.Parent.UI.UIKit)
local Theme = require(script.Parent.Parent.UI.Theme)
local TerminalApp = require(script.Parent.Apps.TerminalApp)
local SettingsApp = require(script.Parent.Apps.SettingsApp)
local CmdApp = require(script.Parent.Apps.CmdApp)
local BrowserApp = require(script.Parent.Apps.BrowserApp)
local NetBoxApp = require(script.Parent.Apps.NetBoxApp)
local RollNumberLoginController = require(script.Parent.RollNumberLoginController)

local DesktopController = {}
type SeatApi = { stand: () -> () }
type GuideApi = { toggle: () -> (), forceClose: () -> () }
type AppContext = { seatNumber: number }
type App = { id: string, name: string, icon: string, render: (Frame, AppContext) -> () }
local screenGui: ScreenGui? = nil
local desktopRoot: Frame? = nil
local activeWindows: { [string]: Frame } = {}
local taskButtons: { [string]: TextButton } = {}
local seatNumber = 0
local focusOrder = 10
local seatController: SeatApi? = nil
local guideController: GuideApi? = nil
local modeLabel: TextLabel? = nil
local wallpaper: Frame? = nil
local wallpaperStripe: Frame? = nil
local iconButtons: { TextButton } = {}
local tabletOpen = false
local apps: { App } = {
	{ id = "terminal", name = "Terminal MikroTik", icon = ">_", render = TerminalApp.render },
	{ id = "settings", name = "Pengaturan Internet", icon = "IP", render = SettingsApp.render },
	{ id = "cmd", name = "CMD", icon = "C:\\", render = CmdApp.render },
	{ id = "browser", name = "Browser", icon = "WEB", render = BrowserApp.render },
	{ id = "netbox", name = "NetBox", icon = "RB", render = function(container: Frame, _context: AppContext)
		NetBoxApp.render(container)
	end },
}
local function clearWindows()
	for _, window in activeWindows do
		window:Destroy()
	end
	activeWindows = {}
	for _, button in taskButtons do
		button:Destroy()
	end
	taskButtons = {}
end
local function addTaskButton(taskbar: Frame, id: string, name: string)
	local scroller = taskbar:FindFirstChild("RunningApps") :: ScrollingFrame
	local button = UIKit.button(scroller, "Task_" .. id, name, {
		Size = UDim2.fromOffset(136, 44),
		BackgroundColor3 = Theme.Line,
		LayoutOrder = #scroller:GetChildren(),
	})
	button.Activated:Connect(function()
		if tabletOpen then return end
		local window = activeWindows[id]
		if window then
			window.Visible = true
			focusOrder += 1
			window.ZIndex = focusOrder
		end
	end)
	taskButtons[id] = button
end
function DesktopController.openApp(id: string): ()
	if not desktopRoot or seatNumber < 1 or tabletOpen then
		return
	end
	local existing = activeWindows[id]
	if existing then
		existing.Visible = true
		focusOrder += 1
		existing.ZIndex = focusOrder
		return
	end
	local config: App? = nil
	for _, app in apps do
		if app.id == id then
			config = app
			break
		end
	end
	if not config then
		return
	end
	local mobile = Workspace.CurrentCamera ~= nil and (Workspace.CurrentCamera.ViewportSize.X < 700 or Workspace.CurrentCamera.ViewportSize.X / math.max(Workspace.CurrentCamera.ViewportSize.Y, 1) < 1.3)
	local window = UIKit.panel(desktopRoot, "Window_" .. id, {
		Position = if mobile then UDim2.new(0.015, 0, 0.105, 0) else UDim2.fromScale(0.19, 0.14),
		Size = if mobile then UDim2.new(0.97, 0, 0.79, 0) else UDim2.fromScale(0.62, 0.68),
		BackgroundColor3 = Theme.Panel,
		ZIndex = focusOrder + 1,
	})
	focusOrder += 1
	window.ZIndex = focusOrder
	window.ClipsDescendants = true
	local titleBar = UIKit.frame(window, "TitleBar", {
		Position = UDim2.fromScale(0, 0),
		Size = UDim2.new(1, 0, 0.105, 0),
		BackgroundColor3 = Theme.Background,
		ZIndex = focusOrder + 1,
	})
	local title = UIKit.label(titleBar, "Title", config.name, {
		Position = UDim2.new(0.03, 0, 0, 0),
		Size = UDim2.new(0.78, 0, 1, 0),
		TextSize = 16,
		ZIndex = focusOrder + 2,
	})
	title.InputBegan:Connect(function()
		focusOrder += 1
		window.ZIndex = focusOrder
	end)
	local close = UIKit.button(titleBar, "Close", "X", {
		Position = UDim2.new(0.84, 0, 0.05, 0),
		Size = UDim2.new(0.14, 0, 0.9, 0),
		BackgroundColor3 = Theme.Danger,
		ZIndex = focusOrder + 2,
	})
	local body = UIKit.frame(window, "Body", {
		Position = UDim2.new(0, 0, 0.11, 0),
		Size = UDim2.new(1, 0, 0.89, 0),
		BackgroundColor3 = Theme.Background,
		ZIndex = focusOrder + 1,
	})
	activeWindows[id] = window
	local taskbar = desktopRoot:FindFirstChild("Taskbar") :: Frame
	addTaskButton(taskbar, id, config.name)
	close.Activated:Connect(function()
		activeWindows[id] = nil
		local taskButton = taskButtons[id]
		if taskButton then
			taskButton:Destroy()
			taskButtons[id] = nil
		end
		window:Destroy()
	end)
	window.InputBegan:Connect(function()
		focusOrder += 1
		window.ZIndex = focusOrder
	end)
	config.render(body, { seatNumber = seatNumber })
end
local function buildDesktop()
	if not screenGui then
		local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
		screenGui = Instance.new("ScreenGui")
		screenGui.Name = "NetLabDesktop"
		screenGui.ResetOnSpawn = false
		screenGui.DisplayOrder = 5
		screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		screenGui.Parent = playerGui
	end
	if desktopRoot then
		desktopRoot:Destroy()
	end
	desktopRoot = UIKit.frame(screenGui, "Desktop", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(24, 50, 77),
		BackgroundTransparency = 0.08,
	})
	wallpaper = UIKit.frame(desktopRoot, "Wallpaper", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(20, 58, 91),
	})
	wallpaperStripe = UIKit.frame(wallpaper, "BluePartition", {
		Position = UDim2.fromScale(0.42, 0.1),
		Size = UDim2.fromScale(0.58, 0.78),
		BackgroundColor3 = Color3.fromRGB(33, 98, 147),
		BackgroundTransparency = 0.28,
	})
	wallpaperStripe.Rotation = -8
	local header = UIKit.frame(desktopRoot, "Topbar", {
		Position = UDim2.fromScale(0, 0),
		Size = UDim2.new(1, 0, 0.095, 0),
		BackgroundColor3 = Theme.Background,
		BackgroundTransparency = 0.04,
	})
	UIKit.label(header, "Computer", string.format("PC-%02d", seatNumber), {
		Position = UDim2.new(0.02, 0, 0, 0),
		Size = UDim2.new(0.18, 0, 1, 0),
		TextSize = 18,
	})
	modeLabel = UIKit.label(header, "Mode", "Mode Belajar", {
		Position = UDim2.new(0.2, 0, 0, 0),
		Size = UDim2.new(0.28, 0, 1, 0),
		TextColor3 = Theme.Success,
	})
	local book = UIKit.button(header, "Book", "Buku", {
		Position = UDim2.new(0.61, 0, 0.08, 0),
		Size = UDim2.new(0.17, 0, 0.84, 0),
		BackgroundColor3 = Theme.Line,
	})
	book.Activated:Connect(function()
		if guideController then guideController.toggle() end
	end)
	local stand = UIKit.button(header, "Stand", "Berdiri", {
		Position = UDim2.new(0.8, 0, 0.08, 0),
		Size = UDim2.new(0.18, 0, 0.84, 0),
		BackgroundColor3 = Theme.Danger,
	})
	stand.Activated:Connect(function()
		if seatController then seatController.stand() end
	end)
	for index, app in apps do
		local column = (index - 1) % 3
		local row = math.floor((index - 1) / 3)
		local icon = UIKit.button(desktopRoot, "Icon_" .. app.id, app.icon .. "\n" .. app.name, {
			Position = UDim2.new(0.09 + column * 0.29, 0, 0.23 + row * 0.28, 0),
			Size = UDim2.new(0.22, 0, 0.22, 0),
			BackgroundColor3 = Color3.fromRGB(31, 58, 84),
			TextSize = 15,
		})
		local constraint = icon:FindFirstChildOfClass("UISizeConstraint")
		if constraint then constraint.MinSize = Vector2.new(76, 72) end
		table.insert(iconButtons, icon)
		icon.Activated:Connect(function()
			DesktopController.openApp(app.id)
		end)
	end
	local taskbar = UIKit.frame(desktopRoot, "Taskbar", {
		Position = UDim2.new(0, 0, 0.9, 0),
		Size = UDim2.new(1, 0, 0.1, 0),
		BackgroundColor3 = Theme.Background,
	})
	UIKit.button(taskbar, "NetLab", "NetLab", {
		Position = UDim2.new(0.01, 0, 0.1, 0),
		Size = UDim2.new(0.15, 0, 0.8, 0),
		BackgroundColor3 = Theme.Primary,
	})
	local running = Instance.new("ScrollingFrame")
	running.Name = "RunningApps"
	running.Position = UDim2.new(0.17, 0, 0.08, 0)
	running.Size = UDim2.new(0.64, 0, 0.84, 0)
	running.BackgroundTransparency = 1
	running.BorderSizePixel = 0
	running.ScrollBarThickness = 4
	running.ScrollingDirection = Enum.ScrollingDirection.X
	running.AutomaticCanvasSize = Enum.AutomaticSize.X
	running.CanvasSize = UDim2.new(0, 0, 1, 0)
	running.Parent = taskbar
	UIKit.horizontal(running, 6)
	UIKit.label(taskbar, "Clock", "LAB  •  Siap", {
		Position = UDim2.new(0.82, 0, 0, 0),
		Size = UDim2.new(0.17, 0, 1, 0),
		TextColor3 = Theme.Muted,
		TextXAlignment = Enum.TextXAlignment.Center,
	})
end
function DesktopController.bind(seatApi: SeatApi, guideApi: GuideApi): ()
	seatController = seatApi
	guideController = guideApi
end
function DesktopController.setModeLabel(text: string): ()
	if modeLabel then
		modeLabel.Text = text
		modeLabel.TextColor3 = if text == "Mode Belajar" then Theme.Success else Theme.Warning
	end
end
function DesktopController.setTabletOpen(open: boolean): ()
	if not desktopRoot then return end
	tabletOpen = open
	desktopRoot.BackgroundTransparency = if open then 1 else 0.08
	if wallpaper then wallpaper.BackgroundTransparency = if open then 0.72 else 0 end
	if wallpaperStripe then wallpaperStripe.BackgroundTransparency = if open then 0.9 else 0.28 end
	for _, icon in iconButtons do
		icon.Visible = not open
	end
	for _, window in activeWindows do
		window.Visible = not open
	end
end
function DesktopController.setSeated(seated: boolean, number: number?): ()
	if seated then
		seatNumber = number or seatNumber
		buildDesktop()
		if desktopRoot and screenGui and seatController then RollNumberLoginController.open(screenGui, desktopRoot, seatController) end
		return
	end
	RollNumberLoginController.close()
	clearWindows()
	tabletOpen = false
	iconButtons = {}
	wallpaper = nil
	wallpaperStripe = nil
	if desktopRoot then
		desktopRoot:Destroy()
		desktopRoot = nil
	end
	seatNumber = 0
	modeLabel = nil
	if screenGui then
		screenGui:Destroy()
		screenGui = nil
	end
end
function DesktopController.start(): () end

return DesktopController
