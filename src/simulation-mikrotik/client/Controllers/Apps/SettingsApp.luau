--!strict
local UIKit = require(script.Parent.Parent.Parent.UI.UIKit)
local Theme = require(script.Parent.Parent.Parent.UI.Theme)
local NetBridge = require(script.Parent.Parent.Parent.Net.NetBridge)
local SettingsApp = {}

type Context = { seatNumber: number }
type FormState = { mode: string, ip: string, mask: string, gateway: string, dns1: string, dns2: string }

local MASK_PREFIX: { [string]: number } = {
	["0.0.0.0"] = 0, ["128.0.0.0"] = 1, ["192.0.0.0"] = 2, ["224.0.0.0"] = 3,
	["240.0.0.0"] = 4, ["248.0.0.0"] = 5, ["252.0.0.0"] = 6, ["254.0.0.0"] = 7,
	["255.0.0.0"] = 8, ["255.128.0.0"] = 9, ["255.192.0.0"] = 10, ["255.224.0.0"] = 11,
	["255.240.0.0"] = 12, ["255.248.0.0"] = 13, ["255.252.0.0"] = 14, ["255.254.0.0"] = 15,
	["255.255.0.0"] = 16, ["255.255.128.0"] = 17, ["255.255.192.0"] = 18, ["255.255.224.0"] = 19,
	["255.255.240.0"] = 20, ["255.255.248.0"] = 21, ["255.255.252.0"] = 22, ["255.255.254.0"] = 23,
	["255.255.255.0"] = 24, ["255.255.255.128"] = 25, ["255.255.255.192"] = 26, ["255.255.255.224"] = 27,
	["255.255.255.240"] = 28, ["255.255.255.248"] = 29, ["255.255.255.252"] = 30, ["255.255.255.254"] = 31,
	["255.255.255.255"] = 32,
}

local function validIp(value: string): boolean
	local parts = string.split(value, ".")
	if #parts ~= 4 then
		return false
	end
	for _, part in parts do
		local octet = tonumber(part)
		if not octet or octet % 1 ~= 0 or octet < 0 or octet > 255 then
			return false
		end
	end
	return true
end

function SettingsApp.render(container: Frame, context: Context): ()
	local state: FormState = { mode = "dhcp", ip = "", mask = "", gateway = "", dns1 = "", dns2 = "" }
	local saved: FormState = table.clone(state)
	local content = UIKit.scroll(container, "SettingsContent", {
		Position = UDim2.new(0, 0, 0, 0),
		Size = UDim2.new(1, 0, 1, -104),
		BackgroundTransparency = 1,
		ScrollBarThickness = 6,
	})
	UIKit.addPadding(content, 12, 12, 8, 8)
	UIKit.vertical(content, 6)
	UIKit.label(content, "ConnectionStatus", "IPv4  |  Kabel: —    MAC: —", {
		Size = UDim2.new(1, 0, 0, 32),
		TextColor3 = Theme.Muted,
		TextSize = 14,
		LayoutOrder = 1,
	})
	local modeRow = UIKit.frame(content, "ModeRow", {
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundTransparency = 1,
		LayoutOrder = 2,
	})
	local dhcp = UIKit.button(modeRow, "Dhcp", "Otomatis (DHCP)", {
		Position = UDim2.new(0, 0, 0, 0),
		Size = UDim2.new(0.5, -4, 0, 44),
	})
	local static = UIKit.button(modeRow, "Static", "Manual (Statis)", {
		Position = UDim2.new(0.5, 4, 0, 0),
		Size = UDim2.new(0.5, -4, 0, 44),
	})
	local fields: { [string]: TextBox } = {}
	local fieldInfo = {
		{ key = "ip", label = "IP address", placeholder = "192.168.1.10" },
		{ key = "mask", label = "Subnet mask", placeholder = "255.255.255.0" },
		{ key = "gateway", label = "Gateway", placeholder = "192.168.1.1" },
		{ key = "dns1", label = "DNS 1", placeholder = "8.8.8.8" },
		{ key = "dns2", label = "DNS 2", placeholder = "8.8.4.4" },
	}
	for index, info in fieldInfo do
		local row = UIKit.frame(content, info.key .. "Row", {
			Size = UDim2.new(1, 0, 0, 48),
			BackgroundTransparency = 1,
			LayoutOrder = index + 2,
		})
		UIKit.label(row, info.key .. "Label", info.label, {
			Position = UDim2.new(0, 0, 0, 0),
			Size = UDim2.new(0.32, -6, 1, 0),
		})
		fields[info.key] = UIKit.box(row, info.key, info.placeholder, {
			Position = UDim2.new(0.32, 0, 0, 0),
			Size = UDim2.new(0.68, 0, 1, 0),
		})
	end
	local status = UIKit.label(container, "Status", "", {
		Position = UDim2.new(0.03, 0, 1, -94),
		Size = UDim2.new(0.94, 0, 0, 36),
		TextColor3 = Theme.Muted,
		TextSize = 14,
	})
	local save = UIKit.button(container, "Save", "Simpan", {
		Position = UDim2.new(0.52, 0, 1, -50),
		Size = UDim2.new(0.23, 0, 0, 44),
	})
	local cancel = UIKit.button(container, "Cancel", "Batal", {
		Position = UDim2.new(0.77, 0, 1, -50),
		Size = UDim2.new(0.2, 0, 0, 44),
		BackgroundColor3 = Theme.Line,
	})
	local function copyFields(target: FormState)
		target.ip = fields.ip.Text
		target.mask = fields.mask.Text
		target.gateway = fields.gateway.Text
		target.dns1 = fields.dns1.Text
		target.dns2 = fields.dns2.Text
	end
	local function refreshMode()
		local enabled = state.mode == "static"
		for _, box in fields do
			box.TextEditable = enabled
			box.BackgroundColor3 = if enabled then Theme.Background else Color3.fromRGB(45, 52, 65)
			box.TextColor3 = if enabled then Theme.Text else Theme.Muted
		end
		dhcp.BackgroundColor3 = if enabled then Theme.Line else Theme.Primary
		static.BackgroundColor3 = if enabled then Theme.Primary else Theme.Line
	end
	dhcp.Activated:Connect(function()
		state.mode = "dhcp"
		refreshMode()
	end)
	static.Activated:Connect(function()
		state.mode = "static"
		refreshMode()
	end)
	cancel.Activated:Connect(function()
		state = table.clone(saved)
		for key, box in fields do
			box.Text = (state :: any)[key]
		end
		status.Text = "Perubahan dibatalkan."
		refreshMode()
	end)
	save.Activated:Connect(function()
		copyFields(state)
		local params: { [string]: string }
		if state.mode == "dhcp" then
			params = { mode = "dhcp" }
		else
			if not validIp(state.ip) or not validIp(state.gateway) then
				status.Text = "Isi IP address dan gateway dengan format IPv4."
				status.TextColor3 = Theme.Warning
				return
			end
			local prefix = MASK_PREFIX[state.mask]
			if prefix == nil then
				status.Text = "Subnet mask tidak valid."
				status.TextColor3 = Theme.Warning
				return
			end
			if (state.dns1 ~= "" and not validIp(state.dns1)) or (state.dns2 ~= "" and not validIp(state.dns2)) then
				status.Text = "Alamat DNS harus berformat IPv4."
				status.TextColor3 = Theme.Warning
				return
			end
			local dnsParts = {}
			if state.dns1 ~= "" then table.insert(dnsParts, state.dns1) end
			if state.dns2 ~= "" then table.insert(dnsParts, state.dns2) end
			params = { mode = "static", ip = state.ip, prefix = tostring(prefix), gateway = state.gateway, dns = table.concat(dnsParts, ",") }
		end
		status.Text = "Mengirim pengaturan…"
		status.TextColor3 = Theme.Muted
		task.spawn(function()
			local result = NetBridge.invokeAction({
				kind = "host",
				hostId = "pc" .. tostring(context.seatNumber),
				op = "config",
				params = params,
			})
			if result.ok then
				saved = table.clone(state)
				status.Text = if typeof(result.output) == "string" then result.output else "Pengaturan diterapkan."
				status.TextColor3 = Theme.Success
			else
				status.Text = result.error or "Pengaturan belum diterapkan."
				status.TextColor3 = Theme.Warning
			end
		end)
	end)
	refreshMode()
end

return SettingsApp
