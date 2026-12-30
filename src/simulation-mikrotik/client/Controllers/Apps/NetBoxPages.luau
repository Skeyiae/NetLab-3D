--!strict
local UIKit = require(script.Parent.Parent.Parent.UI.UIKit)
local Theme = require(script.Parent.Parent.Parent.UI.Theme)
local NetBridge = require(script.Parent.Parent.Parent.Net.NetBridge)
local NetBoxUi = require(script.Parent.NetBoxUi)
local NetBoxTerminal = require(script.Parent.NetBoxTerminal)

local NetBoxPages = {}
type Row = NetBoxUi.Row
type Result = { ok: boolean, output: string?, error: string? }

local function run(line: string, status: TextLabel, onSuccess: ((string) -> ())?)
	task.spawn(function()
		local result: Result = NetBridge.invokeAction({ kind = "cli", routerId = "r1", line = line })
		if not status.Parent then return end
		if result.ok then
			NetBoxUi.setStatus(status, "Data dibaca dari router r1.", true)
			if onSuccess then onSuccess(result.output or "") end
		else
			NetBoxUi.setStatus(status, result.error or "Perintah gagal.", false)
		end
	end)
end

local function gui(menu: string, operation: string, target: string?, params: { [string]: string }, status: TextLabel, onSuccess: (() -> ())?)
	task.spawn(function()
		local result: Result = NetBridge.invokeAction({
			kind = "gui", routerId = "r1", menu = menu, op = operation, target = target, params = params,
		})
		if not status.Parent then return end
		if result.ok then
			NetBoxUi.setStatus(status, if result.output and result.output ~= "" then result.output else "Perubahan diterapkan.", true)
			if onSuccess then onSuccess() end
		else
			NetBoxUi.setStatus(status, result.error or "Perubahan belum diterapkan.", false)
		end
	end)
end

local function renderQuickSet(container: Frame)
	local content, status = NetBoxUi.beginPage(container, "Quick Set", "RouterOS settings through the existing M1 interface.")
	local address = NetBoxUi.addField(content, "Address", "Address / CIDR", "192.168.1.1/24", 1)
	local interfaceName = NetBoxUi.addField(content, "Interface", "Interface", "Use a name from Interfaces", 2)
	local slot = NetBoxUi.tableSlot(content, "AddressTable", 4)
	local function refresh()
		run("/ip address print", status, function(output)
			local rows: { Row } = {}
			for line in string.gmatch(output, "[^\r\n]+") do
				local index, cidr, interface = string.match(line, "^(%d+) address=(%S+) interface=(.+)$")
				if index and cidr and interface then table.insert(rows, { values = { index, cidr, interface } }) end
			end
			NetBoxUi.addTable(slot, "AddressRows", { "#", "Address", "Interface" }, rows)
		end)
	end
	local add = UIKit.button(content, "AddAddress", "Add address", { Size = UDim2.new(1, -8, 0, 44), TextSize = 14, LayoutOrder = 3 })
	add.Activated:Connect(function()
		if address.Text == "" or interfaceName.Text == "" then
			NetBoxUi.setStatus(status, "Isi Address / CIDR dan Interface.", false)
			return
		end
		gui("ip address", "add", nil, { address = address.Text, interface = interfaceName.Text }, status, refresh)
	end)
	refresh()
end

local function renderAddresses(container: Frame)
	local content, status = NetBoxUi.beginPage(container, "IP Addresses", "Current address rows returned by RouterOS.")
	local slot = NetBoxUi.tableSlot(content, "AddressTable", 1)
	local function load()
		run("/ip address print", status, function(output)
			local rows: { Row } = {}
			for line in string.gmatch(output, "[^\r\n]+") do
				local index, cidr, interface = string.match(line, "^(%d+) address=(%S+) interface=(.+)$")
				if index and cidr and interface then table.insert(rows, { values = { index, cidr, interface } }) end
			end
			NetBoxUi.addTable(slot, "AddressRows", { "#", "Address", "Interface" }, rows)
		end)
	end
	local refresh = UIKit.button(content, "Refresh", "Refresh address list", {
		Size = UDim2.new(1, -8, 0, 44), TextSize = 14, BackgroundColor3 = Theme.Line, LayoutOrder = 2,
	})
	refresh.Activated:Connect(load)
	load()
end

local function renderInterfaces(container: Frame)
	local content, status = NetBoxUi.beginPage(container, "Interfaces", "Each toggle uses the M1 RouterOS interface control.")
	local slot = NetBoxUi.tableSlot(content, "InterfaceTable", 1)
	local function load()
		run("/interface print", status, function(output)
			local rows: { Row } = {}
			for line in string.gmatch(output, "[^\r\n]+") do
				local name, enabledText = string.match(line, "^(.-) enabled=(%a+)$")
				if name and enabledText then
					local enabled = enabledText == "true"
					table.insert(rows, {
						values = { name, if enabled then "Enabled" else "Disabled", "" },
						actionText = if enabled then "Disable" else "Enable",
						action = function()
							gui("interface", if enabled then "disable" else "enable", name, {}, status, load)
						end,
					})
				end
			end
			NetBoxUi.addTable(slot, "InterfaceRows", { "Interface", "State", "Control" }, rows)
		end)
	end
	load()
end

local function renderRoutes(container: Frame)
	local content, status = NetBoxUi.beginPage(container, "IP Routes", "Add and inspect routes supported by M1.")
	local destination = NetBoxUi.addField(content, "Destination", "Destination / CIDR", "0.0.0.0/0", 1)
	local gateway = NetBoxUi.addField(content, "Gateway", "Gateway", "192.168.1.1", 2)
	local slot = NetBoxUi.tableSlot(content, "RouteTable", 4)
	local function refresh()
		run("/ip route print", status, function(output)
			local rows: { Row } = {}
			for line in string.gmatch(output, "[^\r\n]+") do
				local index, dst, via = string.match(line, "^(%d+) dst-address=(%S+) gateway=(.+)$")
				if index and dst and via then table.insert(rows, { values = { index, dst, via } }) end
			end
			NetBoxUi.addTable(slot, "RouteRows", { "#", "Destination", "Gateway" }, rows)
		end)
	end
	local add = UIKit.button(content, "AddRoute", "Add route", { Size = UDim2.new(1, -8, 0, 44), TextSize = 14, LayoutOrder = 3 })
	add.Activated:Connect(function()
		if destination.Text == "" or gateway.Text == "" then
			NetBoxUi.setStatus(status, "Isi Destination / CIDR dan Gateway.", false)
			return
		end
		gui("ip route", "add", nil, { ["dst-address"] = destination.Text, gateway = gateway.Text }, status, refresh)
	end)
	refresh()
end

local function renderDns(container: Frame)
	local content, status = NetBoxUi.beginPage(container, "IP DNS", "Read or update DNS settings supported by M1.")
	local servers = NetBoxUi.addField(content, "DnsServers", "DNS servers (comma-separated)", "192.168.1.1, 8.8.8.8", 1)
	local remoteRequests = false
	local loaded = false
	local allow = UIKit.button(content, "AllowRemote", "Allow remote requests: loading", {
		Size = UDim2.new(1, -8, 0, 44), TextSize = 14, BackgroundColor3 = Theme.Line, LayoutOrder = 2,
	})
	allow.Active = false
	local slot = NetBoxUi.tableSlot(content, "DnsTable", 4)
	local function refresh()
		run("/ip dns print", status, function(output)
			servers.Text = string.match(output, "servers: ([^\r\n]*)") or ""
			remoteRequests = string.match(output, "allow%-remote%-requests: (%a+)") == "true"
			loaded = true
			allow.Text = "Allow remote requests: " .. (if remoteRequests then "Yes" else "No")
			allow.Active = true
			NetBoxUi.addTable(slot, "DnsRows", { "DNS servers", "Remote requests", "Source" }, {
				{ values = { servers.Text, if remoteRequests then "Yes" else "No", "RouterOS r1" } },
			})
		end)
	end
	allow.Activated:Connect(function()
		if loaded then
			remoteRequests = not remoteRequests
			allow.Text = "Allow remote requests: " .. (if remoteRequests then "Yes" else "No")
		end
	end)
	local save = UIKit.button(content, "SaveDns", "Apply DNS settings", { Size = UDim2.new(1, -8, 0, 44), TextSize = 14, LayoutOrder = 3 })
	save.Activated:Connect(function()
		if not loaded then
			NetBoxUi.setStatus(status, "Wait for DNS state to load before applying.", false)
			return
		end
		gui("ip dns", "set", nil, { servers = servers.Text, ["allow-remote-requests"] = if remoteRequests then "yes" else "no" }, status, refresh)
	end)
	refresh()
end

local function renderSystem(container: Frame)
	local content, status = NetBoxUi.beginPage(container, "System Identity", "Router identity is read and set through M1.")
	local identity = NetBoxUi.addField(content, "Identity", "Identity", "Router name", 1)
	local save = UIKit.button(content, "SaveIdentity", "Apply identity", { Size = UDim2.new(1, -8, 0, 44), TextSize = 14, LayoutOrder = 2 })
	local function refresh()
		run("/system identity print", status, function(output)
			identity.Text = string.match(output, "name: ([^\r\n]*)") or ""
		end)
	end
	save.Activated:Connect(function()
		if identity.Text == "" or #identity.Text > 32 then
			NetBoxUi.setStatus(status, "Identity harus berisi 1-32 karakter.", false)
			return
		end
		gui("system identity", "set", nil, { name = identity.Text }, status, refresh)
	end)
	refresh()
end

function NetBoxPages.render(container: Frame, pageId: string)
	if pageId == "terminal" then
		NetBoxTerminal.render(container)
	elseif pageId == "quickset" then
		renderQuickSet(container)
	elseif pageId == "interfaces" then
		renderInterfaces(container)
	elseif pageId == "addresses" then
		renderAddresses(container)
	elseif pageId == "routes" then
		renderRoutes(container)
	elseif pageId == "dns" then
		renderDns(container)
	elseif pageId == "system" then
		renderSystem(container)
	end
end

return NetBoxPages
