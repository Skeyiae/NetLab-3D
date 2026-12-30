--!strict
local NetBridge = require(script.Parent.Parent.Net.NetBridge)
local Theme = require(script.Parent.Parent.UI.Theme)
local UIKit = require(script.Parent.Parent.UI.UIKit)
local Workspace = game:GetService("Workspace")

local RollNumberLoginController = {}
type Callback = () -> ()
type SeatApi = { stand: () -> () }

local root: Frame? = nil
local numberLabel: TextLabel? = nil
local statusLabel: TextLabel? = nil
local submitButton: TextButton? = nil
local inputButtons: { TextButton } = {}
local entry = ""
local busy = false
local generation = 0

local function refresh()
	if numberLabel then
		numberLabel.Text = if entry == "" then "Nomor absen" else entry
	end
	if submitButton then
		local ready = #entry > 0 and not busy
		submitButton.Active = ready
		submitButton.AutoButtonColor = ready
		submitButton.BackgroundColor3 = if ready then Theme.Primary else Theme.Line
	end
	for _, button in inputButtons do
		button.Active = not busy
		button.AutoButtonColor = not busy
	end
end

local function setMessage(message: string, color: Color3?)
	if statusLabel then
		statusLabel.Text = message
		statusLabel.TextColor3 = color or Theme.Muted
	end
end

local function addDigit(digit: string)
	if busy or #entry >= 2 then return end
	entry ..= digit
	setMessage("Nomor absen harus 1 sampai 50.")
	refresh()
end

local function clearEntry()
	if busy then return end
	entry = ""
	setMessage("Pilih nomor absen pada keypad.")
	refresh()
end

local function removeDigit()
	if busy then return end
	entry = string.sub(entry, 1, math.max(0, #entry - 1))
	setMessage("Pilih nomor absen pada keypad.")
	refresh()
end

local function addKey(parent: Frame, name: string, text: string, order: number, action: () -> ())
	local button = UIKit.button(parent, name, text, {
		BackgroundColor3 = Theme.Line,
		TextSize = 16,
		LayoutOrder = order,
		Size = UDim2.new(0.32, 0, 0, 44),
	})
	button.Activated:Connect(action)
	table.insert(inputButtons, button)
end

local function submit(onAccepted: Callback)
	if busy or entry == "" then return end
	local number = tonumber(entry)
	if not number then
		setMessage("Masukkan nomor absen dari keypad.", Theme.Danger)
		return
	end

	busy = true
	setMessage("Memeriksa nomor absen…")
	refresh()
	local requestGeneration = generation
	task.spawn(function()
		local result = NetBridge.setRollNumber(number)
		if requestGeneration ~= generation then return end
		busy = false
		if result.ok then
			onAccepted()
			return
		end
		setMessage(result.error or "Nomor absen ditolak. Silakan coba lagi.", Theme.Danger)
		refresh()
	end)
end

function RollNumberLoginController.open(parent: ScreenGui, desktopRoot: Frame, seatApi: SeatApi)
	RollNumberLoginController.close()
	generation += 1
	entry = ""
	busy = false
	inputButtons = {}
	desktopRoot.Visible = false

	local overlay = UIKit.frame(parent, "RollNumberLogin", {
		Position = UDim2.fromOffset(0, 36),
		Size = UDim2.new(1, 0, 1, -36),
		BackgroundColor3 = Theme.Background,
		BackgroundTransparency = 0.08,
		ZIndex = 20,
	})
	root = overlay
	local card = UIKit.panel(overlay, "LoginCard", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(0.96, 0, 0.96, 0),
		BackgroundColor3 = Theme.Panel,
		ZIndex = 21,
	})
	card.ClipsDescendants = true
	local sizeConstraint = Instance.new("UISizeConstraint")
	sizeConstraint.MaxSize = Vector2.new(540, 640)
	sizeConstraint.Parent = card
	UIKit.addPadding(card, 12, 12, 10, 10)
	local layout = UIKit.vertical(card, 2)
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	local camera = Workspace.CurrentCamera
	local viewport = camera and camera.ViewportSize or Vector2.new(1366, 768)
	local compactLandscape = viewport.Y < 500 and viewport.X > 650
	if compactLandscape then
		layout.FillDirection = Enum.FillDirection.Horizontal
	end

	local infoColumn = UIKit.frame(card, "LoginInfo", {
		Size = UDim2.new(if compactLandscape then 0.46 else 1, 0, 0, 202),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		ZIndex = 22,
	})
	local infoLayout = UIKit.vertical(infoColumn, 2)
	infoLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	UIKit.label(infoColumn, "Title", "NetLab Quest", {
		Size = UDim2.new(1, 0, 0, 28),
		TextSize = 20,
		TextXAlignment = Enum.TextXAlignment.Center,
		LayoutOrder = 1,
		ZIndex = 23,
	})
	UIKit.label(infoColumn, "Subtitle", "Masuk dengan nomor absen", {
		Size = UDim2.new(1, 0, 0, 20),
		TextSize = 14,
		TextColor3 = Theme.Muted,
		TextXAlignment = Enum.TextXAlignment.Center,
		LayoutOrder = 2,
		ZIndex = 23,
	})
	local display = UIKit.panel(infoColumn, "NumberDisplay", {
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundColor3 = Theme.Background,
		LayoutOrder = 3,
		ZIndex = 23,
	})
	numberLabel = UIKit.label(display, "Number", "Nomor absen", {
		Size = UDim2.fromScale(1, 1),
		TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 24,
	})
	statusLabel = UIKit.label(infoColumn, "Status", "Pilih nomor absen pada keypad.", {
		Size = UDim2.new(1, 0, 0, 20),
		TextSize = 14,
		TextColor3 = Theme.Muted,
		TextXAlignment = Enum.TextXAlignment.Center,
		LayoutOrder = 4,
		ZIndex = 23,
	})
	UIKit.label(infoColumn, "Disclaimer", "Simulasi independen untuk pembelajaran. Bukan produk resmi MikroTik.", {
		Size = UDim2.new(1, 0, 0, 42),
		TextSize = 14,
		TextColor3 = Theme.Muted,
		TextXAlignment = Enum.TextXAlignment.Center,
		LayoutOrder = 5,
		ZIndex = 23,
	})
	local stand = UIKit.button(infoColumn, "Stand", "Berdiri", {
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundColor3 = Theme.Line,
		LayoutOrder = 6,
		ZIndex = 23,
	})
	stand.Activated:Connect(function()
		seatApi.stand()
	end)

	local keypadColumn = UIKit.frame(card, "KeypadColumn", {
		Size = UDim2.new(if compactLandscape then 0.52 else 1, 0, 0, 225),
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		ZIndex = 22,
	})
	local keypadLayout = UIKit.vertical(keypadColumn, 2)
	keypadLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	local keypad = UIKit.frame(keypadColumn, "NumericKeypad", {
		Size = UDim2.new(1, 0, 0, 179),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		ZIndex = 23,
	})
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(0.32, 0, 0, 44)
	grid.CellPadding = UDim2.new(0.02, 0, 0, 1)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = keypad
	for digit = 1, 9 do
		local value = tostring(digit)
		addKey(keypad, "Digit" .. value, value, digit, function()
			addDigit(value)
		end)
	end
	addKey(keypad, "Clear", "Hapus", 10, clearEntry)
	addKey(keypad, "Digit0", "0", 11, function()
		addDigit("0")
	end)
	addKey(keypad, "Backspace", "Koreksi", 12, removeDigit)

	submitButton = UIKit.button(keypadColumn, "Submit", "Masuk", {
		Size = UDim2.new(1, 0, 0, 44),
		LayoutOrder = 2,
		ZIndex = 23,
	})
	submitButton.Activated:Connect(function()
		submit(function()
			RollNumberLoginController.close()
			desktopRoot.Visible = true
		end)
	end)
	refresh()
end

function RollNumberLoginController.close()
	generation += 1
	if root then
		root:Destroy()
		root = nil
	end
	numberLabel = nil
	statusLabel = nil
	submitButton = nil
	inputButtons = {}
	entry = ""
	busy = false
end

return RollNumberLoginController
