--!strict
local Workspace = game:GetService("Workspace")
local UIKit = require(script.Parent.Parent.Parent.UI.UIKit)
local Theme = require(script.Parent.Parent.Parent.UI.Theme)
local NetBoxIcons = require(script.Parent.NetBoxIcons)
local NetBoxLogin = require(script.Parent.NetBoxLogin)
local NetBoxPages = require(script.Parent.NetBoxPages)

local NetBoxApp = {}
type Context = { seatNumber: number }
type MenuItem = { id: string, title: string, icon: string }

local MENU: { MenuItem } = {
	{ id = "quickset", title = "Quick Set", icon = "quickset" },
	{ id = "interfaces", title = "Interfaces", icon = "interfaces" },
	{ id = "addresses", title = "IP Addresses", icon = "addresses" },
	{ id = "routes", title = "IP Routes", icon = "routes" },
	{ id = "dns", title = "IP DNS", icon = "dns" },
	{ id = "system", title = "System Identity", icon = "system" },
	{ id = "terminal", title = "Terminal", icon = "terminal" },
}

local function compactViewport(): boolean
	local camera = Workspace.CurrentCamera
	local viewport = if camera then camera.ViewportSize else Vector2.new(1280, 720)
	return viewport.X < 700 or viewport.Y < 500 or viewport.X / math.max(viewport.Y, 1) < 1.3
end

local function renderWorkspace(container: Frame, userName: string)
	container:ClearAllChildren()
	container.BackgroundColor3 = Theme.Background
	local compact = compactViewport()
	local top = UIKit.frame(container, "RouterHeader", {
		Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = Theme.WindowTitle,
	})
	NetBoxIcons.draw(top, "router", 22).Position = UDim2.new(0, 10, 0, 7)
	UIKit.label(top, "ConnectedRouter", "r1  |  " .. userName, {
		Position = UDim2.new(0, 40, 0, 0), Size = UDim2.new(1, -52, 1, 0), TextSize = 14,
	})
	local work = UIKit.frame(container, "Workspace", {
		Position = UDim2.new(0, 0, 0, 36), Size = UDim2.new(1, 0, 1, -36),
		BackgroundColor3 = Theme.Background,
	})
	local pageHost = UIKit.frame(work, "PageHost", { BackgroundColor3 = Theme.Background })
	local navButtons: { [string]: TextButton } = {}
	local currentPage = "quickset"
	local function selectPage(id: string)
		currentPage = id
		for key, button in navButtons do button.BackgroundColor3 = if key == id then Theme.Primary else Theme.Panel end
		NetBoxPages.render(pageHost, id)
	end

	local nav: ScrollingFrame
	if compact then
		nav = UIKit.scroll(work, "MobileMenu", {
			Position = UDim2.new(0, 4, 0, 4), Size = UDim2.new(1, -8, 0, 52),
			CanvasSize = UDim2.new(0, 0, 1, 0), AutomaticCanvasSize = Enum.AutomaticSize.X,
			ScrollingDirection = Enum.ScrollingDirection.X, ScrollBarThickness = 4,
			BackgroundColor3 = Theme.Panel,
		})
		pageHost.Position = UDim2.new(0, 4, 0, 60)
		pageHost.Size = UDim2.new(1, -8, 1, -64)
		UIKit.horizontal(nav, 4)
	else
		local sidebar = UIKit.panel(work, "Sidebar", {
			Position = UDim2.new(0, 4, 0, 4), Size = UDim2.new(0, 176, 1, -8),
			BackgroundColor3 = Theme.Panel,
		})
		UIKit.label(sidebar, "MenuTitle", "Router menu", {
			Position = UDim2.new(0, 12, 0, 4), Size = UDim2.new(1, -24, 0, 34),
			Font = Enum.Font.BuilderSansBold, TextSize = 14,
		})
		nav = UIKit.scroll(sidebar, "SidebarMenu", {
			Position = UDim2.new(0, 4, 0, 40), Size = UDim2.new(1, -8, 1, -44),
			BackgroundTransparency = 1, ScrollBarThickness = 4,
		})
		pageHost.Position = UDim2.new(0, 188, 0, 4)
		pageHost.Size = UDim2.new(1, -192, 1, -8)
		UIKit.vertical(nav, 4)
	end

	for index, item in MENU do
		local button = UIKit.button(nav, "Menu_" .. item.id, "", {
			Size = if compact then UDim2.fromOffset(132, 48) else UDim2.new(1, -4, 0, 48),
			BackgroundColor3 = if item.id == currentPage then Theme.Primary else Theme.Panel,
			LayoutOrder = index,
		})
		NetBoxIcons.draw(button, item.icon, 20).Position = UDim2.new(0, 10, 0.5, -10)
		local label = UIKit.label(button, "Label", item.title, {
			Position = UDim2.new(0, 38, 0, 0), Size = UDim2.new(1, -42, 1, 0), TextSize = 14,
		})
		label.TextTruncate = Enum.TextTruncate.AtEnd
		button.Activated:Connect(function() selectPage(item.id) end)
		navButtons[item.id] = button
	end
	selectPage("quickset")
end

function NetBoxApp.render(container: Frame, context: Context)
	NetBoxLogin.render(container, context, compactViewport(), function(userName: string)
		renderWorkspace(container, userName)
	end)
end

return NetBoxApp
