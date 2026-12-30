--!strict
local UIKit = require(script.Parent.Parent.Parent.UI.UIKit)
local Theme = require(script.Parent.Parent.Parent.UI.Theme)
local NetBridge = require(script.Parent.Parent.Parent.Net.NetBridge)

local NetBoxTerminal = {}
local COMMANDS = {
	"/interface print",
	"/ip address print",
	"/ip route print",
	"/ip dns print",
	"/system identity print",
}

local function append(output: ScrollingFrame, text: string)
	if not output.Parent then return end
	local line = UIKit.label(output, "Line", text, {
		Size = UDim2.new(1, -16, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		Font = Theme.MonoFont, TextColor3 = Theme.TerminalText, TextSize = 14,
		TextYAlignment = Enum.TextYAlignment.Top,
	})
	line.LayoutOrder = #output:GetChildren()
end

function NetBoxTerminal.render(container: Frame)
	container:ClearAllChildren()
	container.BackgroundColor3 = Theme.TerminalBackground
	local content = UIKit.scroll(container, "TerminalContent", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScrollBarThickness = 5,
	})
	UIKit.addPadding(content, 8, 8, 4, 8)
	UIKit.vertical(content, 6)
	UIKit.label(content, "TerminalTitle", "Terminal RouterOS", {
		Size = UDim2.new(1, -16, 0, 28), TextSize = 16,
		Font = Enum.Font.BuilderSansBold, LayoutOrder = 1,
	})
	local chips = UIKit.scroll(content, "CommandChips", {
		Size = UDim2.new(1, -16, 0, 48), CanvasSize = UDim2.new(0, 0, 1, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X,
		ScrollBarThickness = 4, BackgroundTransparency = 1, LayoutOrder = 2,
	})
	UIKit.horizontal(chips, 6)
	local output = UIKit.scroll(content, "TerminalOutput", {
		Size = UDim2.new(1, -16, 0, 152), BackgroundColor3 = Theme.TerminalBackground,
		LayoutOrder = 3,
	})
	output.AutomaticCanvasSize = Enum.AutomaticSize.Y
	output.CanvasSize = UDim2.new(0, 0, 0, 0)
	output.ScrollingDirection = Enum.ScrollingDirection.Y
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 8)
	padding.PaddingTop = UDim.new(0, 6)
	padding.Parent = output
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 3)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = output
	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		task.defer(function()
			if output.Parent then output.CanvasPosition = Vector2.new(0, layout.AbsoluteContentSize.Y) end
		end)
	end)
	append(output, "RouterOS console - masukkan perintah atau pilih chip.")

	local inputRow = UIKit.frame(content, "InputRow", {
		Size = UDim2.new(1, -16, 0, 44), BackgroundTransparency = 1, LayoutOrder = 4,
	})
	local input = UIKit.box(inputRow, "CommandInput", "[admin@r1] >", {
		Size = UDim2.new(0.76, -6, 0, 44), BackgroundColor3 = Theme.TerminalBackground, Font = Theme.MonoFont,
	})
	local send = UIKit.button(inputRow, "SendCommand", "Kirim", {
		Position = UDim2.new(0.76, 4, 0, 0), Size = UDim2.new(0.24, -4, 0, 44), TextSize = 14,
	})
	local busy = false
	local function submit(line: string)
		line = string.gsub(line, "^%s*(.-)%s*$", "%1")
		if line == "" or busy then return end
		busy = true
		append(output, "[admin@r1] > " .. line)
		task.spawn(function()
			local result = NetBridge.invokeAction({ kind = "cli", routerId = "r1", line = line })
			if output.Parent then
				append(output, if result.ok then (result.output or "OK") else (result.error or "Perintah gagal"))
			end
			busy = false
		end)
	end
	send.Activated:Connect(function()
		local line = input.Text
		input.Text = ""
		submit(line)
	end)
	input.FocusLost:Connect(function(enterPressed: boolean)
		if enterPressed then
			local line = input.Text
			input.Text = ""
			submit(line)
		end
	end)
	for index, command in COMMANDS do
		local chip = UIKit.button(chips, "Command" .. tostring(index), command, {
			Size = UDim2.fromOffset(164, 44), TextSize = 14, Font = Theme.MonoFont,
			BackgroundColor3 = Theme.Line, LayoutOrder = index,
		})
		chip.Activated:Connect(function() submit(command) end)
	end
end

return NetBoxTerminal
