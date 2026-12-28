--!strict
local Players = game:GetService("Players")
local Theme = require(script.Parent.Parent.UI.Theme)
local UIKit = require(script.Parent.Parent.UI.UIKit)

local Toast = {}
local label: TextLabel? = nil
local card: Frame? = nil
local hideToken = 0

function Toast.start(): ()
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local gui = Instance.new("ScreenGui")
	gui.Name = "NetLabToast"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 30
	gui.Parent = playerGui
	card = UIKit.panel(gui, "Message", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.04),
		Size = UDim2.fromScale(0.7, 0.09),
		Visible = false,
	})
	local size = Instance.new("UISizeConstraint")
	size.MinSize = Vector2.new(220, 48)
	size.MaxSize = Vector2.new(650, 92)
	size.Parent = card
	label = UIKit.label(card, "Text", "", {
		Position = UDim2.fromScale(0.04, 0.04),
		Size = UDim2.fromScale(0.92, 0.92),
		TextColor3 = Theme.Text,
		TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Center,
	})
end

function Toast.show(message: string): ()
	if not label or not card then
		Toast.start()
	end
	if not label or not card then
		return
	end
	hideToken += 1
	local token = hideToken
	label.Text = message
	card.Visible = true
	task.delay(3.2, function()
		if hideToken == token and card then
			card.Visible = false
		end
	end)
end

return Toast
