--!strict
local Theme = require(script.Parent.Theme)
local UIKit = {}

local function apply(instance: Instance, props: { [string]: any }?)
	if not props then
		return
	end
	for key, value in props do
		(instance :: any)[key] = value
	end
end

local function corner(instance: GuiObject)
	local rounding = Instance.new("UICorner")
	rounding.CornerRadius = UDim.new(0, Theme.Radius)
	rounding.Parent = instance
end

local function border(instance: GuiObject, color: Color3?)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or Theme.Line
	stroke.Thickness = 1
	stroke.Parent = instance
end

function UIKit.frame(parent: Instance, name: string, props: { [string]: any }?): Frame
	local object = Instance.new("Frame")
	object.Name = name
	object.BackgroundColor3 = Theme.Panel
	object.BorderSizePixel = 0
	apply(object, props)
	object.Parent = parent
	return object
end

function UIKit.label(parent: Instance, name: string, text: string, props: { [string]: any }?): TextLabel
	local object = Instance.new("TextLabel")
	object.Name = name
	object.BackgroundTransparency = 1
	object.Text = text
	object.TextColor3 = Theme.Text
	object.TextSize = 16
	object.Font = Theme.Font
	object.TextWrapped = true
	object.TextXAlignment = Enum.TextXAlignment.Left
	object.TextYAlignment = Enum.TextYAlignment.Center
	apply(object, props)
	object.Parent = parent
	return object
end

function UIKit.button(parent: Instance, name: string, text: string, props: { [string]: any }?): TextButton
	local object = Instance.new("TextButton")
	object.Name = name
	object.Text = text
	object.BackgroundColor3 = Theme.Primary
	object.BorderSizePixel = 0
	object.TextColor3 = Theme.Text
	object.TextSize = 16
	object.Font = Theme.Font
	object.TextWrapped = true
	object.AutoButtonColor = true
	object.Size = UDim2.fromScale(0.2, 0.12)
	apply(object, props)
	local constraint = Instance.new("UISizeConstraint")
	constraint.MinSize = Vector2.new(44, 44)
	constraint.Parent = object
	corner(object)
	object.Parent = parent
	return object
end

function UIKit.box(parent: Instance, name: string, placeholder: string, props: { [string]: any }?): TextBox
	local object = Instance.new("TextBox")
	object.Name = name
	object.PlaceholderText = placeholder
	object.Text = ""
	object.ClearTextOnFocus = false
	object.BackgroundColor3 = Theme.Background
	object.BorderSizePixel = 0
	object.TextColor3 = Theme.Text
	object.PlaceholderColor3 = Theme.Muted
	object.TextSize = 16
	object.Font = Theme.Font
	object.TextXAlignment = Enum.TextXAlignment.Left
	object.Size = UDim2.fromScale(0.3, 0.12)
	apply(object, props)
	local constraint = Instance.new("UISizeConstraint")
	constraint.MinSize = Vector2.new(80, 44)
	constraint.Parent = object
	corner(object)
	border(object)
	object.Parent = parent
	return object
end

function UIKit.scroll(parent: Instance, name: string, props: { [string]: any }?): ScrollingFrame
	local object = Instance.new("ScrollingFrame")
	object.Name = name
	object.BackgroundColor3 = Theme.Background
	object.BorderSizePixel = 0
	object.ScrollBarThickness = 8
	object.CanvasSize = UDim2.fromOffset(0, 0)
	object.AutomaticCanvasSize = Enum.AutomaticSize.Y
	object.Size = UDim2.fromScale(1, 1)
	apply(object, props)
	corner(object)
	object.Parent = parent
	return object
end

function UIKit.panel(parent: Instance, name: string, props: { [string]: any }?): Frame
	local object = UIKit.frame(parent, name, props)
	corner(object)
	border(object)
	return object
end

function UIKit.appWindow(parent: Instance, name: string, titleText: string, zIndex: number, compact: boolean): (Frame, Frame, TextButton)
	local window = UIKit.panel(parent, name, {
		Position = if compact then UDim2.new(0.015, 0, 0.1, 0) else UDim2.fromScale(0.19, 0.14),
		Size = if compact then UDim2.new(0.97, 0, 0.7, 0) else UDim2.fromScale(0.62, 0.68),
		BackgroundColor3 = Theme.Background,
		ZIndex = zIndex,
	})
	window.ClipsDescendants = true
	local minSize = Instance.new("UISizeConstraint")
	minSize.MinSize = Vector2.new(280, 220)
	minSize.MaxSize = Vector2.new(1600, 1000)
	minSize.Parent = window

	local titleBar = UIKit.frame(window, "TitleBar", {
		Size = UDim2.new(1, 0, 0, 52),
		BackgroundColor3 = Theme.WindowTitle,
		ZIndex = zIndex + 1,
	})
	local title = UIKit.label(titleBar, "Title", titleText, {
		Position = UDim2.new(0, 16, 0, 0),
		Size = UDim2.new(1, -76, 1, 0),
		TextSize = 16,
		ZIndex = zIndex + 2,
	})
	title.TextTruncate = Enum.TextTruncate.AtEnd
	local close = UIKit.button(titleBar, "Close", "×", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -4, 0, 4),
		Size = UDim2.fromOffset(44, 44),
		BackgroundColor3 = Theme.Danger,
		TextSize = 18,
		ZIndex = zIndex + 2,
	})
	local body = UIKit.frame(window, "Body", {
		Position = UDim2.fromOffset(0, 52),
		Size = UDim2.new(1, 0, 1, -52),
		BackgroundColor3 = Theme.Background,
		ZIndex = zIndex + 1,
	})
	return window, body, close
end

function UIKit.addPadding(instance: GuiObject, left: number?, right: number?, top: number?, bottom: number?): UIPadding
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, left or 12)
	padding.PaddingRight = UDim.new(0, right or 12)
	padding.PaddingTop = UDim.new(0, top or 8)
	padding.PaddingBottom = UDim.new(0, bottom or 8)
	padding.Parent = instance
	return padding
end

function UIKit.vertical(parent: Instance, padding: number?): UIListLayout
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Vertical
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, padding or 8)
	layout.Parent = parent
	return layout
end

function UIKit.horizontal(parent: Instance, padding: number?): UIListLayout
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, padding or 8)
	layout.Parent = parent
	return layout
end

return UIKit
