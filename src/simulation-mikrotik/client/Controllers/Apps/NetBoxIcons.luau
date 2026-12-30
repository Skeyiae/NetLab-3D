--!strict
local UIKit = require(script.Parent.Parent.Parent.UI.UIKit)
local Theme = require(script.Parent.Parent.Parent.UI.Theme)
local NetBoxIconAssets = require(script.Parent.Parent.Parent.UI.NetBoxIconAssets)

local NetBoxIcons = {}
local IMAGE_BY_KIND: { [string]: string } = {
	addresses = NetBoxIconAssets.IP,
	routes = NetBoxIconAssets.IP,
	dns = NetBoxIconAssets.IP,
	terminal = NetBoxIconAssets.NewTerminal,
}

function NetBoxIcons.draw(parent: Instance, kind: string, size: number): GuiObject
	local image = IMAGE_BY_KIND[kind]
	if image then
		local icon = Instance.new("ImageLabel")
		icon.Name = "Glyph_" .. kind
		icon.BackgroundColor3 = Theme.Text
		icon.BackgroundTransparency = 0
		icon.BorderSizePixel = 0
		icon.Image = image
		icon.ScaleType = Enum.ScaleType.Fit
		icon.Size = UDim2.fromOffset(size, size)
		icon.Parent = parent
		return icon
	end
	local root = UIKit.frame(parent, "Glyph_" .. kind, {
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
	})
	local function block(name: string, x: number, y: number, width: number, height: number, color: Color3?)
		return UIKit.frame(root, name, {
			Position = UDim2.fromScale(x, y),
			Size = UDim2.fromScale(width, height),
			BackgroundColor3 = color or Theme.Text,
		})
	end

	if kind == "quickset" then
		for index, x in { 0.24, 0.56, 0.72 } do
			block("Track" .. tostring(index), 0.12, 0.25 + (index - 1) * 0.24, 0.76, 0.08, Theme.Muted)
			block("Knob" .. tostring(index), x, 0.18 + (index - 1) * 0.24, 0.16, 0.2, Theme.Text)
		end
	elseif kind == "interfaces" then
		block("LinkA", 0.18, 0.45, 0.64, 0.1, Theme.Muted)
		block("PortA", 0.08, 0.28, 0.28, 0.42, Theme.Text)
		block("PortB", 0.64, 0.28, 0.28, 0.42, Theme.Text)
	elseif kind == "addresses" then
		block("Network", 0.1, 0.34, 0.8, 0.32, Theme.Muted)
		block("NodeA", 0.14, 0.14, 0.25, 0.26, Theme.Text)
		block("NodeB", 0.61, 0.6, 0.25, 0.26, Theme.Text)
	elseif kind == "routes" then
		block("Road", 0.12, 0.43, 0.76, 0.14, Theme.Muted)
		block("ArrowTop", 0.67, 0.22, 0.12, 0.28, Theme.Text)
		block("ArrowBottom", 0.67, 0.5, 0.12, 0.28, Theme.Text)
	elseif kind == "dns" then
		block("Center", 0.39, 0.39, 0.22, 0.22, Theme.Primary)
		block("NodeA", 0.06, 0.1, 0.2, 0.2, Theme.Text)
		block("NodeB", 0.74, 0.1, 0.2, 0.2, Theme.Text)
		block("NodeC", 0.06, 0.7, 0.2, 0.2, Theme.Text)
		block("NodeD", 0.74, 0.7, 0.2, 0.2, Theme.Text)
	elseif kind == "system" then
		block("Panel", 0.16, 0.16, 0.68, 0.68, Theme.Muted)
		block("Core", 0.34, 0.34, 0.32, 0.32, Theme.Text)
	elseif kind == "terminal" then
		block("Screen", 0.08, 0.12, 0.84, 0.66, Theme.Text)
		block("ScreenInner", 0.18, 0.22, 0.64, 0.46, Theme.Background)
		block("Prompt", 0.25, 0.43, 0.22, 0.08, Theme.Success)
		block("Caret", 0.5, 0.36, 0.08, 0.2, Theme.Success)
		block("Base", 0.28, 0.84, 0.44, 0.08, Theme.Muted)
	elseif kind == "router" then
		block("Body", 0.08, 0.2, 0.84, 0.6, Theme.Muted)
		block("Face", 0.16, 0.3, 0.68, 0.36, Theme.Background)
		for index = 1, 3 do
			block("Port" .. tostring(index), 0.24 + (index - 1) * 0.2, 0.42, 0.12, 0.12, Theme.Success)
		end
	end
	return root
end

return NetBoxIcons
