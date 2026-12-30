--!strict
local UIKit = require(script.Parent.Parent.Parent.UI.UIKit)
local Theme = require(script.Parent.Parent.Parent.UI.Theme)

local NetBoxUi = {}
export type Row = { values: { string }, actionText: string?, action: (() -> ())? }

function NetBoxUi.setStatus(status: TextLabel, text: string, ok: boolean?)
	if not status.Parent then return end
	status.Text = text
	status.TextColor3 = if ok == true then Theme.Success elseif ok == false then Theme.Warning else Theme.Muted
end

function NetBoxUi.beginPage(container: Frame, titleText: string, detail: string): (ScrollingFrame, TextLabel)
	container:ClearAllChildren()
	local title = UIKit.label(container, "PageTitle", titleText, {
		Position = UDim2.new(0, 12, 0, 2), Size = UDim2.new(1, -24, 0, 26),
		Font = Enum.Font.BuilderSansBold, TextSize = 16,
	})
	title.TextTruncate = Enum.TextTruncate.AtEnd
	local status = UIKit.label(container, "Status", detail, {
		Position = UDim2.new(0, 12, 0, 28), Size = UDim2.new(1, -24, 0, 22),
		TextSize = 14, TextColor3 = Theme.Muted,
	})
	status.TextTruncate = Enum.TextTruncate.AtEnd
	local content = UIKit.scroll(container, "PageContent", {
		Position = UDim2.new(0, 8, 0, 52), Size = UDim2.new(1, -16, 1, -58),
		BackgroundTransparency = 1, ScrollBarThickness = 5,
	})
	UIKit.addPadding(content, 4, 4, 4, 8)
	UIKit.vertical(content, 8)
	return content, status
end

function NetBoxUi.addField(parent: Instance, key: string, caption: string, placeholder: string, order: number): TextBox
	local row = UIKit.frame(parent, key .. "Field", {
		Size = UDim2.new(1, -8, 0, 70), BackgroundTransparency = 1, LayoutOrder = order,
	})
	UIKit.label(row, key .. "Label", caption, {
		Position = UDim2.new(0, 0, 0, 0), Size = UDim2.new(1, -4, 0, 22), TextSize = 14,
	})
	return UIKit.box(row, key, placeholder, {
		Position = UDim2.new(0, 0, 0, 24), Size = UDim2.new(1, -4, 0, 44),
	})
end

function NetBoxUi.tableSlot(parent: Instance, name: string, order: number): Frame
	return UIKit.frame(parent, name, {
		Size = UDim2.new(1, -8, 0, 184), BackgroundTransparency = 1, LayoutOrder = order,
	})
end

function NetBoxUi.addTable(parent: Frame, name: string, headers: { string }, rows: { Row })
	parent:ClearAllChildren()
	local width = 520
	local tableView = UIKit.scroll(parent, name, {
		Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(0, width, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.XY,
		ScrollBarThickness = 5,
	})
	UIKit.vertical(tableView, 2)
	local function addRow(index: number, values: { string }, actionText: string?, action: (() -> ())?)
		local row = UIKit.frame(tableView, "Row" .. tostring(index), {
			Size = UDim2.new(0, width, 0, 44),
			BackgroundColor3 = if index % 2 == 0 then Theme.Panel else Theme.Background,
			LayoutOrder = index,
		})
		local count = #headers
		for cellIndex = 1, count do
			local cell = UIKit.label(row, "Cell" .. tostring(cellIndex), values[cellIndex] or "", {
				Position = UDim2.new((cellIndex - 1) / count, 6, 0, 0),
				Size = UDim2.new(1 / count, -12, 1, 0), TextSize = 14,
			})
			cell.TextTruncate = Enum.TextTruncate.AtEnd
		end
		if actionText and action then
			local actionCell = row:FindFirstChild("Cell" .. tostring(count))
			if actionCell and actionCell:IsA("TextLabel") then actionCell.Text = "" end
			local button = UIKit.button(row, "RowAction", actionText, {
				AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -4, 0, 0),
				Size = UDim2.new(1 / count, -8, 0, 44), TextSize = 14, BackgroundColor3 = Theme.Line,
			})
			button.Activated:Connect(action)
		end
	end
	addRow(1, table.clone(headers), nil, nil)
	if #rows == 0 then
		addRow(2, { "No rows reported by RouterOS" }, nil, nil)
	else
		for index, row in rows do addRow(index + 1, row.values, row.actionText, row.action) end
	end
end

return NetBoxUi
