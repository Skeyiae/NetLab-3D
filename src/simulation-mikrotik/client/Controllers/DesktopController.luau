--!strict
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local UIKit = require(script.Parent.Parent.UI.UIKit)
local Theme = require(script.Parent.Parent.UI.Theme)
local DesktopShell = require(script.Parent.DesktopShell)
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
type App = DesktopShell.AppItem & { render: (Frame, AppContext) -> () }

local screenGui: ScreenGui? = nil
local shell: DesktopShell.View? = nil
local activeWindows: { [string]: Frame } = {}
local seatNumber = 0
local focusOrder = 10
local seatController: SeatApi? = nil
local guideController: GuideApi? = nil
local tabletOpen = false
local topbarRequest = 0

-- TopbarEnabled also hides Roblox CoreGui such as chat, inventory, and the player list.
local function setTopbarEnabled(enabled: boolean)
	topbarRequest += 1
	local request = topbarRequest
	task.spawn(function()
		local attempts = 0
		while request == topbarRequest do
			local ok = pcall(function()
				StarterGui:SetCore("TopbarEnabled", enabled)
			end)
			if ok then return end
			attempts += 1
			if not enabled and attempts >= 8 then
				if request == topbarRequest then
					setTopbarEnabled(true)
				end
				return
			end
			task.wait(if attempts < 4 then 0.25 else 1)
		end
	end)
end

local apps: { App } = {
	{ id = "terminal", name = "Terminal MikroTik", icon = ">_", desktopLabel = "Terminal", taskbarLabel = "Terminal", render = TerminalApp.render },
	{ id = "settings", name = "Pengaturan Internet", icon = "IP", desktopLabel = "Pengaturan", taskbarLabel = "Pengaturan", render = SettingsApp.render },
	{ id = "cmd", name = "CMD", icon = "C:\\", desktopLabel = "CMD", taskbarLabel = "CMD", render = CmdApp.render },
	{ id = "browser", name = "Browser", icon = "WEB", desktopLabel = "Browser", taskbarLabel = "Browser", render = BrowserApp.render },
	{ id = "netbox", name = "NetBox", icon = "RB", desktopLabel = "NetBox", taskbarLabel = "NetBox", render = function(container: Frame, context: AppContext)
		NetBoxApp.render(container, context)
	end },
}

local function setWindowLayers(window: Frame, base: number)
	window.ZIndex = base
	local function applyLayer(instance: Instance, depth: number)
		local childDepth = depth
		if instance:IsA("GuiObject") then
			instance.ZIndex = base + depth
			childDepth += 1
		end
		for _, child in instance:GetChildren() do
			applyLayer(child, childDepth)
		end
	end
	for _, child in window:GetChildren() do
		applyLayer(child, 1)
	end
end

local function focusWindow(window: Frame)
	focusOrder += 1
	setWindowLayers(window, focusOrder)
end

local function clearWindows()
	for _, window in activeWindows do
		window:Destroy()
	end
	activeWindows = {}
	if shell then
		local taskIds: { string } = {}
		for id in shell.taskButtons do
			table.insert(taskIds, id)
		end
		for _, id in taskIds do
			DesktopShell.removeTaskButton(shell, id)
		end
	end
end

function DesktopController.openApp(id: string): ()
	local currentShell = shell
	if not currentShell or seatNumber < 1 or tabletOpen then return end
	local existing = activeWindows[id]
	if existing then
		existing.Visible = true
		focusWindow(existing)
		return
	end
	local config: App? = nil
	for _, app in apps do
		if app.id == id then
			config = app
			break
		end
	end
	if not config then return end

	local window, body, close = UIKit.appWindow(currentShell.root, "Window_" .. id, config.name, focusOrder + 1, currentShell.compact)
	focusOrder += 1
	activeWindows[id] = window
	config.render(body, { seatNumber = seatNumber })
	setWindowLayers(window, focusOrder)
	DesktopShell.addTaskButton(currentShell, id, config.taskbarLabel, function()
		local active = activeWindows[id]
		if active then
			active.Visible = true
			focusWindow(active)
		end
	end)
	close.Activated:Connect(function()
		activeWindows[id] = nil
		DesktopShell.removeTaskButton(currentShell, id)
		window:Destroy()
	end)
	window.InputBegan:Connect(function()
		focusWindow(window)
	end)
	local titleBar = window:FindFirstChild("TitleBar")
	if titleBar and titleBar:IsA("GuiObject") then
		titleBar.InputBegan:Connect(function()
			focusWindow(window)
		end)
	end
end

local function buildDesktop()
	if not screenGui then
		local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
		local createdGui = Instance.new("ScreenGui")
		createdGui.Name = "NetLabDesktop"
		createdGui.ResetOnSpawn = false
		createdGui.IgnoreGuiInset = true
		createdGui.DisplayOrder = 5
		createdGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		createdGui.Destroying:Connect(function()
			setTopbarEnabled(true)
		end)
		createdGui.Parent = playerGui
		screenGui = createdGui
	end
	if shell then shell.root:Destroy() end
	activeWindows = {}
	tabletOpen = false
	shell = DesktopShell.build(screenGui, seatNumber, apps, {
		openApp = function(id: string)
			DesktopController.openApp(id)
		end,
		openBook = function()
			if guideController then guideController.toggle() end
		end,
		stand = function()
			if seatController then seatController.stand() end
		end,
	})
end

function DesktopController.bind(seatApi: SeatApi, guideApi: GuideApi): ()
	seatController = seatApi
	guideController = guideApi
end

function DesktopController.setModeLabel(text: string): ()
	if not shell then return end
	shell.modeLabel.Text = text
	shell.modeLabel.TextColor3 = if text == "Mode Belajar" then Theme.Success else Theme.Warning
	shell.bookButton.Visible = text == "Mode Belajar"
end

function DesktopController.setTabletOpen(open: boolean): ()
	local currentShell = shell
	if not currentShell then return end
	tabletOpen = open
	currentShell.root.BackgroundTransparency = if open then 1 else 0
	currentShell.wallpaper.BackgroundTransparency = if open then 0.72 else 0
	currentShell.wallpaperStripe.BackgroundTransparency = if open then 0.9 else 0.2
	for _, icon in currentShell.icons do
		icon.Visible = not open
	end
	for _, window in activeWindows do
		window.Visible = not open
	end
end

function DesktopController.setSeated(seated: boolean, number: number?): ()
	if seated then
		setTopbarEnabled(false)
		local ok, failure = pcall(function()
			seatNumber = number or seatNumber
			buildDesktop()
			if shell and screenGui and seatController then
				RollNumberLoginController.open(screenGui, shell.root, seatController)
			end
		end)
		if not ok then
			setTopbarEnabled(true)
			pcall(function()
				DesktopController.setSeated(false, nil)
			end)
			warn("[NetLab] Computer UI failed to open: " .. tostring(failure))
		end
		return
	end
	setTopbarEnabled(true)
	RollNumberLoginController.close()
	clearWindows()
	tabletOpen = false
	if shell then
		shell.root:Destroy()
		shell = nil
	end
	seatNumber = 0
	if screenGui then
		screenGui:Destroy()
		screenGui = nil
	end
end

function DesktopController.start(): ()
	local player = Players.LocalPlayer
	player.CharacterRemoving:Connect(function()
		DesktopController.setSeated(false, nil)
	end)
end

return DesktopController
