--!strict
local UIKit = require(script.Parent.Parent.Parent.UI.UIKit)
local Theme = require(script.Parent.Parent.Parent.UI.Theme)
local NetBridge = require(script.Parent.Parent.Parent.Net.NetBridge)
local TerminalApp = {}

type Context = { seatNumber: number }

local function append(output: ScrollingFrame, text: string)
	local line = UIKit.label(output, "Line", text, {
		Size = UDim2.new(1, -16, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextColor3 = Theme.TerminalText,
		Font = Theme.MonoFont,
		TextSize = 15,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
	})
	line.LayoutOrder = #output:GetChildren()
end

function TerminalApp.render(container: Frame, _context: Context): ()
	container.BackgroundColor3 = Theme.TerminalBackground
	local output = UIKit.scroll(container, "TerminalOutput", {
		Position = UDim2.fromScale(0, 0),
		Size = UDim2.new(1, 0, 0.78, 0),
		BackgroundColor3 = Theme.TerminalBackground,
	})
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 10)
	padding.PaddingRight = UDim.new(0, 10)
	padding.PaddingTop = UDim.new(0, 8)
	padding.Parent = output
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 3)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = output
	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		task.defer(function()
			output.CanvasPosition = Vector2.new(0, math.max(0, layout.AbsoluteContentSize.Y))
		end)
	end)
	append(output, "RouterOS console — masukkan perintah.")
	local controls = UIKit.frame(container, "InputRow", {
		Position = UDim2.new(0, 0, 0.8, 0),
		Size = UDim2.new(1, 0, 0.18, 0),
		BackgroundTransparency = 1,
	})
	local input = UIKit.box(controls, "CommandInput", "[admin@MikroTik] >", {
		Position = UDim2.fromScale(0, 0),
		Size = UDim2.new(0.78, -6, 1, 0),
		BackgroundColor3 = Theme.TerminalBackground,
		TextColor3 = Theme.TerminalText,
		Font = Theme.MonoFont,
	})
	local send = UIKit.button(controls, "Send", "Kirim", {
		Position = UDim2.new(0.79, 0, 0, 0),
		Size = UDim2.new(0.21, 0, 1, 0),
	})
	local busy = false
	local function submit()
		local line = string.gsub(input.Text, "^%s*(.-)%s*$", "%1")
		if line == "" or busy then
			return
		end
		busy = true
		input.Text = ""
		append(output, "[admin@MikroTik] > " .. line)
		task.spawn(function()
			local result = NetBridge.invokeAction({ kind = "cli", routerId = "r1", line = line })
			if result.ok and typeof(result.output) == "string" then
				append(output, result.output)
			elseif typeof(result.error) == "string" then
				append(output, result.error)
			end
			busy = false
		end)
	end
	send.Activated:Connect(submit)
	input.FocusLost:Connect(function(enterPressed: boolean)
		if enterPressed then
			submit()
		end
	end)
end

return TerminalApp
