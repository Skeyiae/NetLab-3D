--!strict
local Players = game:GetService("Players")
local Theme = require(script.Parent.Theme)
local UIKit = require(script.Parent.UIKit)
local GuideSurface = {}

export type Callbacks = {
	selectLevel: (string) -> (),
	selectPage: (number) -> (),
	nextPage: () -> (),
	previousPage: () -> (),
	close: () -> (),
}

export type View = {
	surface: SurfaceGui,
	setContent: (self: View, string, number, number, string, string) -> (),
}

function GuideSurface.create(screen: BasePart, callbacks: Callbacks): View
	local surface = Instance.new("SurfaceGui")
	surface.Name = "GuideDisplay"
	surface.Face = Enum.NormalId.Front
	surface.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	surface.CanvasSize = Vector2.new(1200, 820)
	surface.PixelsPerStud = 190
	surface.LightInfluence = 0
	surface.Active = true
	surface.AlwaysOnTop = true
	surface.ResetOnSpawn = false
	surface.Enabled = false
	surface.Adornee = screen
	surface.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local root = UIKit.frame(surface, "Root", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.Background,
	})
	local title = UIKit.label(root, "Title", "Buku Panduan", {
		Position = UDim2.new(0.025, 0, 0.015, 0),
		Size = UDim2.new(0.72, 0, 0.1, 0),
		TextSize = 30,
		Font = Enum.Font.BuilderSansBold,
	})
	local close = UIKit.button(root, "Close", "X", {
		Position = UDim2.new(0.885, 0, 0.015, 0),
		Size = UDim2.new(0.09, 0, 0.1, 0),
		BackgroundColor3 = Theme.Danger,
		TextSize = 24,
	})
	close.Activated:Connect(callbacks.close)
	local levels = { "L0", "L1", "L2A", "L2B", "L3" }
	for index, level in levels do
		local button = UIKit.button(root, "Level_" .. level, level, {
			Position = UDim2.new(0.02 + (index - 1) * 0.192, 0, 0.13, 0),
			Size = UDim2.new(0.18, 0, 0.095, 0),
			BackgroundColor3 = Theme.Line,
			TextSize = 20,
		})
		button.Activated:Connect(function() callbacks.selectLevel(level) end)
	end
	local tabs = { "Tugas", "Materi", "Langkah", "Perintah", "Istilah" }
	for index, tab in tabs do
		local button = UIKit.button(root, "Tab_" .. tostring(index), tab, {
			Position = UDim2.new(0.02 + (index - 1) * 0.192, 0, 0.245, 0),
			Size = UDim2.new(0.18, 0, 0.095, 0),
			BackgroundColor3 = Theme.Panel,
			TextSize = 18,
		})
		button.Activated:Connect(function() callbacks.selectPage(index) end)
	end
	local scroll = UIKit.scroll(root, "GuideText", {
		Position = UDim2.new(0.02, 0, 0.365, 0),
		Size = UDim2.new(0.96, 0, 0.49, 0),
		BackgroundColor3 = Theme.Panel,
	})
	UIKit.addPadding(scroll, 20, 20, 18, 18)
	local content = UIKit.label(scroll, "Content", "Pilih halaman untuk memuat panduan.", {
		Size = UDim2.new(1, -40, 0, 100),
		TextSize = 25,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
	})
	content.AutomaticSize = Enum.AutomaticSize.Y
	local previous = UIKit.button(root, "Previous", "‹ Sebelumnya", {
		Position = UDim2.new(0.02, 0, 0.87, 0),
		Size = UDim2.new(0.3, 0, 0.105, 0),
		BackgroundColor3 = Theme.Line,
		TextSize = 18,
	})
	local pageInfo = UIKit.label(root, "PageInfo", "L0 · Tugas", {
		Position = UDim2.new(0.34, 0, 0.87, 0),
		Size = UDim2.new(0.3, 0, 0.105, 0),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextSize = 18,
	})
	local nextButton = UIKit.button(root, "Next", "Berikutnya ›", {
		Position = UDim2.new(0.66, 0, 0.87, 0),
		Size = UDim2.new(0.32, 0, 0.105, 0),
		TextSize = 18,
	})
	previous.Activated:Connect(callbacks.previousPage)
	nextButton.Activated:Connect(callbacks.nextPage)
	local view = { surface = surface } :: any
	function view:setContent(text: string, page: number, totalPages: number, level: string, tab: string): ()
		content.Text = text
		pageInfo.Text = string.format("%s · %s · %d/%d", level, tab, page, totalPages)
	end
	return view :: View
end

return GuideSurface
