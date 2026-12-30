--!strict
local Workspace = game:GetService("Workspace")
local UIKit = require(script.Parent.Parent.UI.UIKit)
local Theme = require(script.Parent.Parent.UI.Theme)

local DesktopShell = {}

export type AppItem = { id: string, name: string, icon: string, desktopLabel: string, taskbarLabel: string }
export type Actions = { openApp: (string) -> (), openBook: () -> (), stand: () -> () }
export type View = {
	root: Frame,
	wallpaper: Frame,
	wallpaperStripe: Frame,
	modeLabel: TextLabel,
	bookButton: TextButton,
	icons: { TextButton },
	compact: boolean,
	taskScroll: ScrollingFrame,
	taskButtons: { [string]: TextButton },
}

local function viewportSize(): Vector2
	local camera = Workspace.CurrentCamera
	return if camera then camera.ViewportSize else Vector2.new(1280, 720)
end

local function addWallpaper(root: Frame): (Frame, Frame)
	local wallpaper = UIKit.frame(root, "Wallpaper", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.DesktopBackground,
	})
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(Theme.DesktopBackground, Theme.DesktopBlue)
	gradient.Rotation = 28
	gradient.Parent = wallpaper

	local stripe = UIKit.frame(wallpaper, "BluePartition", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.6, 0.46),
		Size = UDim2.fromScale(0.64, 0.92),
		BackgroundColor3 = Theme.DesktopBlue,
		BackgroundTransparency = 0.2,
	})
	stripe.Rotation = -12
	local stripeCorner = Instance.new("UICorner")
	stripeCorner.CornerRadius = UDim.new(1, 0)
	stripeCorner.Parent = stripe
	local stripeGradient = Instance.new("UIGradient")
	stripeGradient.Color = ColorSequence.new(Theme.DesktopBlue, Theme.DesktopGlow)
	stripeGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.32),
		NumberSequenceKeypoint.new(1, 0.72),
	})
	stripeGradient.Rotation = 42
	stripeGradient.Parent = stripe

	local glow = UIKit.frame(wallpaper, "SoftGlow", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.78, 0.4),
		Size = UDim2.fromScale(0.3, 0.55),
		BackgroundColor3 = Theme.DesktopGlow,
		BackgroundTransparency = 0.72,
	})
	local glowCorner = Instance.new("UICorner")
	glowCorner.CornerRadius = UDim.new(1, 0)
	glowCorner.Parent = glow
	return wallpaper, stripe
end

local function addIcon(parent: Instance, app: AppItem, order: number, compact: boolean, callback: () -> ()): TextButton
	local button = UIKit.button(parent, "Icon_" .. app.id, "", {
		BackgroundColor3 = Theme.DesktopChrome,
		BackgroundTransparency = 0.52,
		Size = if compact then UDim2.fromOffset(76, 72) else UDim2.fromOffset(92, 88),
		LayoutOrder = order,
	})
	button.Text = ""
	local tile = UIKit.frame(button, "GlyphTile", {
		Position = UDim2.new(0.5, if compact then -20 else -23, 0, if compact then 4 else 6),
		Size = if compact then UDim2.fromOffset(40, 38) else UDim2.fromOffset(46, 44),
		BackgroundColor3 = Theme.IconTile,
		ZIndex = button.ZIndex + 1,
	})
	local mark = UIKit.label(tile, "Glyph", app.icon, {
		Size = UDim2.fromScale(1, 1),
		Font = Theme.MonoFont,
		TextSize = 17,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = tile.ZIndex + 1,
	})
	mark.TextTruncate = Enum.TextTruncate.AtEnd
	local label = UIKit.label(button, "Label", app.desktopLabel, {
		Position = UDim2.new(0, 3, 0, if compact then 45 else 53),
		Size = UDim2.new(1, -6, 0, if compact then 23 else 30),
		TextSize = 14,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = tile.ZIndex + 1,
	})
	label.TextTruncate = Enum.TextTruncate.AtEnd
	button.Activated:Connect(callback)
	return button
end

local function addTaskbar(root: Frame, compact: boolean): ScrollingFrame
	local taskbar = UIKit.panel(root, "Taskbar", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -8),
		Size = UDim2.new(if compact then 0.96 else 0.68, 0, 0, 60),
		BackgroundColor3 = Theme.DesktopChrome,
		BackgroundTransparency = 0.08,
	})
	local constraint = Instance.new("UISizeConstraint")
	constraint.MinSize = Vector2.new(300, 54)
	constraint.MaxSize = Vector2.new(900, 64)
	constraint.Parent = taskbar
	local mark = UIKit.frame(taskbar, "NetLabMark", {
		Position = UDim2.new(0, 10, 0.5, -20),
		Size = UDim2.fromOffset(40, 40),
		BackgroundTransparency = 1,
	})
	for index, offset in { Vector2.new(3, 3), Vector2.new(21, 3), Vector2.new(3, 21), Vector2.new(21, 21) } do
		local square = UIKit.frame(mark, "Tile" .. tostring(index), {
			Position = UDim2.fromOffset(offset.X, offset.Y),
			Size = UDim2.fromOffset(14, 14),
			BackgroundColor3 = if index == 1 then Theme.Primary else Theme.DesktopGlow,
		})
		local rounding = Instance.new("UICorner")
		rounding.CornerRadius = UDim.new(0, 3)
		rounding.Parent = square
	end
	local status = UIKit.label(taskbar, "Status", "LAB • Siap", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -8, 0, 8),
		Size = UDim2.fromOffset(82, 44),
		TextColor3 = Theme.Muted,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	status.TextTruncate = Enum.TextTruncate.AtEnd
	local scroller = Instance.new("ScrollingFrame")
	scroller.Name = "RunningApps"
	scroller.Position = UDim2.new(0, 58, 0, 8)
	scroller.Size = UDim2.new(1, -154, 0, 44)
	scroller.BackgroundTransparency = 1
	scroller.BorderSizePixel = 0
	scroller.ScrollBarThickness = 0
	scroller.ScrollingDirection = Enum.ScrollingDirection.X
	scroller.AutomaticCanvasSize = Enum.AutomaticSize.X
	scroller.CanvasSize = UDim2.new(0, 0, 1, 0)
	scroller.Parent = taskbar
	UIKit.horizontal(scroller, 6)
	return scroller
end

function DesktopShell.build(parent: ScreenGui, seatNumber: number, apps: { AppItem }, actions: Actions): View
	local viewport = viewportSize()
	local compact = viewport.X < 700 or viewport.Y < 500 or viewport.X / math.max(viewport.Y, 1) < 1.3
	local compactWide = compact and viewport.X >= 600
	local root = UIKit.frame(parent, "Desktop", {
		Position = UDim2.fromOffset(0, 36),
		Size = UDim2.new(1, 0, 1, -36),
		BackgroundColor3 = Theme.DesktopBackground,
	})
	local wallpaper, stripe = addWallpaper(root)
	local headerHeight = if compactWide then 60 else if compact then 100 else 64
	local header = UIKit.frame(root, "Topbar", {
		Size = UDim2.new(1, 0, 0, headerHeight),
		BackgroundColor3 = Theme.DesktopChrome,
		BackgroundTransparency = 0.1,
	})
	local computer = UIKit.label(header, "Computer", string.format("PC-%02d", seatNumber), {
		Position = if compactWide then UDim2.fromOffset(12, 8) else UDim2.new(0, 14, 0, 0),
		Size = if compactWide then UDim2.fromOffset(70, 44) else UDim2.new(0, if compact then 112 else 132, 0, 52),
		TextSize = 16,
		Font = Enum.Font.BuilderSansBold,
	})
	computer.TextTruncate = Enum.TextTruncate.AtEnd
	local modeLabel = UIKit.label(header, "Mode", "Memeriksa mode...", {
		Position = if compactWide then UDim2.fromOffset(86, 8) else UDim2.new(0, if compact then 128 else 156, 0, 0),
		Size = if compactWide then UDim2.fromOffset(150, 44) else UDim2.new(0, if compact then 150 else 230, 0, 52),
		TextColor3 = Theme.Muted,
		TextSize = 14,
	})
	modeLabel.TextTruncate = Enum.TextTruncate.AtEnd
	local book = UIKit.button(header, "Book", "Buku", {
		Position = if compactWide then UDim2.new(1, -220, 0, 8) else if compact then UDim2.new(0, 12, 0, 52) else UDim2.new(1, -238, 0, 10),
		Size = UDim2.fromOffset(104, 44),
		BackgroundColor3 = Theme.Line,
		Visible = false,
	})
	book.Activated:Connect(actions.openBook)
	local stand = UIKit.button(header, "Stand", "Berdiri", {
		Position = if compactWide then UDim2.new(1, -112, 0, 8) else if compact then UDim2.new(1, -116, 0, 52) else UDim2.new(1, -122, 0, 10),
		Size = UDim2.fromOffset(108, 44),
		BackgroundColor3 = Theme.Danger,
	})
	stand.Activated:Connect(actions.stand)

	local launcher = UIKit.scroll(root, "DesktopIcons", {
		Position = UDim2.new(0.02, 0, 0, headerHeight + 8),
		Size = UDim2.new(if compact then 0.56 else 0.19, 0, 1, -(headerHeight + (if compactWide then 78 else 86))),
		BackgroundTransparency = 1,
		ScrollBarThickness = 4,
	})
	UIKit.addPadding(launcher, 4, 4, 4, 4)
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = if compact then UDim2.fromOffset(76, 72) else UDim2.fromOffset(92, 88)
	grid.CellPadding = UDim2.fromOffset(8, 8)
	grid.FillDirection = Enum.FillDirection.Horizontal
	grid.FillDirectionMaxCells = if compactWide then 3 else if compact then 2 else 1
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = launcher
	local icons = {}
	for index, app in apps do
		table.insert(icons, addIcon(launcher, app, index, compact, function()
			actions.openApp(app.id)
		end))
	end
	local taskScroll = addTaskbar(root, compact)
	return {
		root = root,
		wallpaper = wallpaper,
		wallpaperStripe = stripe,
		modeLabel = modeLabel,
		bookButton = book,
		icons = icons,
		compact = compact,
		taskScroll = taskScroll,
		taskButtons = {},
	}
end

function DesktopShell.addTaskButton(view: View, id: string, name: string, callback: () -> ()): TextButton
	local button = UIKit.button(view.taskScroll, "Task_" .. id, name, {
		Size = UDim2.fromOffset(136, 44),
		BackgroundColor3 = Theme.Line,
		TextSize = 14,
		LayoutOrder = #view.taskScroll:GetChildren(),
	})
	button.TextTruncate = Enum.TextTruncate.AtEnd
	button.Activated:Connect(callback)
	view.taskButtons[id] = button
	return button
end

function DesktopShell.removeTaskButton(view: View, id: string): ()
	local button = view.taskButtons[id]
	if button then button:Destroy() end
	view.taskButtons[id] = nil
end

return DesktopShell
