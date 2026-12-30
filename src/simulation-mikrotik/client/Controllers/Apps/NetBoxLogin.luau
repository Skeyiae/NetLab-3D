--!strict
local UIKit = require(script.Parent.Parent.Parent.UI.UIKit)
local Theme = require(script.Parent.Parent.Parent.UI.Theme)
local NetBridge = require(script.Parent.Parent.Parent.Net.NetBridge)
local NetBoxIcons = require(script.Parent.NetBoxIcons)

local NetBoxLogin = {}
type Context = { seatNumber: number }
type ActionResult = { ok: boolean, error: string? }

local function makeNeighborTable(parent: Instance, seatNumber: number)
	local tableFrame = UIKit.panel(parent, "NeighborTable", {
		Position = UDim2.new(0.04, 0, 0, 54), Size = UDim2.new(0.92, 0, 0, 88),
		BackgroundColor3 = Theme.Background,
	})
	local headers = { "Router ID", "Login path", "Workstation" }
	local values = { "r1", "MAC", string.format("PC-%02d", seatNumber) }
	for index, header in headers do
		local x = (index - 1) / 3
		local heading = UIKit.label(tableFrame, "Header" .. tostring(index), header, {
			Position = UDim2.new(x, 8, 0, 4), Size = UDim2.new(1 / 3, -12, 0, 32),
			TextColor3 = Theme.Muted, TextSize = 14,
		})
		heading.TextTruncate = Enum.TextTruncate.AtEnd
		local value = UIKit.label(tableFrame, "Value" .. tostring(index), values[index], {
			Position = UDim2.new(x, 8, 0, 42), Size = UDim2.new(1 / 3, -12, 0, 36), TextSize = 14,
		})
		value.TextTruncate = Enum.TextTruncate.AtEnd
	end
	UIKit.label(parent, "NeighborNote", "MAC/IP values are not exposed by the current M1 session.", {
		Position = UDim2.new(0.04, 0, 0, 148), Size = UDim2.new(0.92, 0, 0, 38),
		TextColor3 = Theme.Muted, TextSize = 14, TextYAlignment = Enum.TextYAlignment.Top,
	})
end

local function connectionPanel(parent: Instance, context: Context, onConnected: (string) -> (), compact: boolean): Frame
	local panel = UIKit.panel(parent, "ConnectionPanel", {
		BackgroundColor3 = Theme.Panel, Size = UDim2.new(1, -8, 0, 270),
		LayoutOrder = if compact then 1 else 0,
	})
	NetBoxIcons.draw(panel, "router", 38).Position = UDim2.new(0, 14, 0, 12)
	UIKit.label(panel, "ConnectionTitle", "Router connection", {
		Position = UDim2.new(0, 62, 0, 12), Size = UDim2.new(1, -74, 0, 26),
		Font = Enum.Font.BuilderSansBold, TextSize = 16,
	})
	UIKit.label(panel, "ConnectionTarget", "Connect to  r1  (router di meja aktif)", {
		Position = UDim2.new(0, 14, 0, 56), Size = UDim2.new(1, -28, 0, 32), TextSize = 14,
	})
	UIKit.label(panel, "UserLabel", "Login", {
		Position = UDim2.new(0, 14, 0, 94), Size = UDim2.new(0.28, -12, 0, 44), TextSize = 14,
	})
	local user = UIKit.box(panel, "User", "admin", {
		Position = UDim2.new(0.28, 0, 0, 94), Size = UDim2.new(0.68, -14, 0, 44),
	})
	user.Text = "admin"
	UIKit.label(panel, "PasswordLabel", "Password", {
		Position = UDim2.new(0, 14, 0, 144), Size = UDim2.new(0.28, -12, 0, 44), TextSize = 14,
	})
	local password = UIKit.box(panel, "Password", "Router password", {
		Position = UDim2.new(0.28, 0, 0, 144), Size = UDim2.new(0.68, -14, 0, 44),
	})
	local status = UIKit.label(panel, "LoginStatus", "M1 supports local MAC login to r1.", {
		Position = UDim2.new(0, 14, 0, 194), Size = UDim2.new(0.58, -20, 0, 56),
		TextSize = 14, TextColor3 = Theme.Muted, TextYAlignment = Enum.TextYAlignment.Top,
	})
	local connect = UIKit.button(panel, "Connect", "Connect", {
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 200),
		Size = UDim2.new(0.34, -14, 0, 48), TextSize = 14,
	})
	local busy = false
	connect.Activated:Connect(function()
		if busy then return end
		if context.seatNumber < 1 then
			status.Text = "Duduk di workstation sebelum login."
			status.TextColor3 = Theme.Warning
			return
		end
		busy = true
		status.Text = "Connecting to r1..."
		status.TextColor3 = Theme.Muted
		task.spawn(function()
			local result: ActionResult = NetBridge.invokeAction({
				kind = "login", routerId = "r1", hostId = "pc" .. tostring(context.seatNumber),
				via = "mac", user = user.Text, password = password.Text,
			})
			busy = false
			if not status.Parent then return end
			if result.ok then
				onConnected(user.Text)
			elseif status.Parent then
				status.Text = result.error or "Login gagal."
				status.TextColor3 = Theme.Warning
			end
		end)
	end)
	return panel
end

function NetBoxLogin.render(container: Frame, context: Context, compact: boolean, onConnected: (string) -> ())
	container:ClearAllChildren()
	container.BackgroundColor3 = Theme.Background
	if compact then
		local scroll = UIKit.scroll(container, "LoginCompactScroll", {
			Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScrollBarThickness = 5,
		})
		UIKit.addPadding(scroll, 8, 8, 8, 8)
		UIKit.vertical(scroll, 8)
		local heading = UIKit.frame(scroll, "LoginHeading", {
			Size = UDim2.new(1, -8, 0, 46), BackgroundTransparency = 1, LayoutOrder = 0,
		})
		NetBoxIcons.draw(heading, "router", 30).Position = UDim2.new(0, 2, 0, 8)
		UIKit.label(heading, "Title", "NetBox login", {
			Position = UDim2.new(0, 42, 0, 0), Size = UDim2.new(1, -50, 1, 0),
			Font = Enum.Font.BuilderSansBold, TextSize = 16,
		})
		connectionPanel(scroll, context, onConnected, true)
		local neighbors = UIKit.panel(scroll, "Neighbors", {
			Size = UDim2.new(1, -8, 0, 202), BackgroundColor3 = Theme.Panel, LayoutOrder = 2,
		})
		UIKit.label(neighbors, "NeighborsTitle", "Neighbors", {
			Position = UDim2.new(0.04, 0, 0, 8), Size = UDim2.new(0.92, 0, 0, 32),
			Font = Enum.Font.BuilderSansBold, TextSize = 16,
		})
		makeNeighborTable(neighbors, context.seatNumber)
		return
	end

	local neighbors = UIKit.panel(container, "Neighbors", {
		Position = UDim2.new(0.49, 0, 0.04, 0), Size = UDim2.new(0.49, -8, 0.92, 0),
		BackgroundColor3 = Theme.Panel,
	})
	UIKit.label(neighbors, "NeighborsTitle", "Neighbors", {
		Position = UDim2.new(0.04, 0, 0, 12), Size = UDim2.new(0.92, 0, 0, 34),
		Font = Enum.Font.BuilderSansBold, TextSize = 16,
	})
	makeNeighborTable(neighbors, context.seatNumber)
	local area = UIKit.frame(container, "ConnectionArea", {
		Position = UDim2.new(0.015, 0, 0.04, 0), Size = UDim2.new(0.46, -8, 0.92, 0),
		BackgroundTransparency = 1,
	})
	local heading = UIKit.frame(area, "LoginHeading", { Size = UDim2.new(1, -8, 0, 46), BackgroundTransparency = 1 })
	NetBoxIcons.draw(heading, "router", 30).Position = UDim2.new(0, 2, 0, 8)
	UIKit.label(heading, "Title", "NetBox login", {
		Position = UDim2.new(0, 42, 0, 0), Size = UDim2.new(1, -50, 1, 0),
		Font = Enum.Font.BuilderSansBold, TextSize = 16,
	})
	local panel = connectionPanel(area, context, onConnected, false)
	panel.Position = UDim2.new(0, 0, 0, 52)
end

return NetBoxLogin
