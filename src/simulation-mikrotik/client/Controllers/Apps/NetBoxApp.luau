--!strict
local UIKit = require(script.Parent.Parent.Parent.UI.UIKit)
local Theme = require(script.Parent.Parent.Parent.UI.Theme)
local NetBoxApp = {}

function NetBoxApp.render(container: Frame): ()
	container.BackgroundColor3 = Theme.Background
	local icon = UIKit.frame(container, "RouterIcon", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.12),
		Size = UDim2.fromScale(0.25, 0.22),
		BackgroundColor3 = Theme.Primary,
	})
	local bar = UIKit.frame(icon, "RouterBar", {
		Position = UDim2.fromScale(0.12, 0.32),
		Size = UDim2.fromScale(0.76, 0.32),
		BackgroundColor3 = Theme.Panel,
	})
	local light = UIKit.frame(icon, "Indicator", {
		Position = UDim2.fromScale(0.76, 0.68),
		Size = UDim2.fromScale(0.1, 0.1),
		BackgroundColor3 = Theme.Success,
	})
	light.BorderSizePixel = 0
	bar.BorderSizePixel = 0
	local text = UIKit.label(container, "Placeholder", "NetBox GUI lengkap tersedia pada tahap berikutnya (T13).\nIkon ini adalah ilustrasi buatan sendiri.", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.43),
		Size = UDim2.fromScale(0.8, 0.35),
		TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Top,
	})
	text.TextColor3 = Theme.Text
end

return NetBoxApp
