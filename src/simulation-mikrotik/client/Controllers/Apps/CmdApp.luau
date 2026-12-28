--!strict
local UIKit = require(script.Parent.Parent.Parent.UI.UIKit)
local Theme = require(script.Parent.Parent.Parent.UI.Theme)
local NetBridge = require(script.Parent.Parent.Parent.Net.NetBridge)
local CmdApp = {}

type Context = { seatNumber: number }

function CmdApp.render(container: Frame, context: Context): ()
	container.BackgroundColor3 = Theme.TerminalBackground
	local output = UIKit.scroll(container, "CmdOutput", {
		Position = UDim2.fromScale(0.02, 0.03),
		Size = UDim2.new(0.96, 0, 0.75, 0),
		BackgroundColor3 = Theme.TerminalBackground,
	})
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = output
	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		task.defer(function()
			output.CanvasPosition = Vector2.new(0, math.max(0, layout.AbsoluteContentSize.Y))
		end)
	end)
	local function append(text: string)
		local label = UIKit.label(output, "Line", text, {
			Size = UDim2.new(1, -16, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Font = Theme.MonoFont,
			TextSize = 15,
			TextYAlignment = Enum.TextYAlignment.Top,
		})
		label.LayoutOrder = #output:GetChildren()
	end
	append("Microsoft Windows [NetLab]")
	local input = UIKit.box(container, "Command", "C:\\Users\\murid>", {
		Position = UDim2.new(0.02, 0, 0.82, 0),
		Size = UDim2.new(0.76, -8, 0.14, 0),
		Font = Theme.MonoFont,
	})
	local send = UIKit.button(container, "Run", "Kirim", {
		Position = UDim2.new(0.8, 0, 0.82, 0),
		Size = UDim2.new(0.18, 0, 0.14, 0),
	})
	local busy = false
	local function submit()
		local line = string.gsub(input.Text, "^%s*(.-)%s*$", "%1")
		if line == "" or busy then
			return
		end
		busy = true
		input.Text = ""
		append("C:\\Users\\murid> " .. line)
		task.spawn(function()
			local result = NetBridge.invokeAction({
				kind = "host",
				hostId = "pc" .. tostring(context.seatNumber),
				op = "run",
				params = { line = line },
			})
			if typeof(result.output) == "string" then
				append(result.output)
			elseif typeof(result.error) == "string" then
				append(result.error)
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

return CmdApp
