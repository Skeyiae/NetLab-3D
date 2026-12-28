--!strict

local CliParser = require("./CliParser")
local IPv4 = require("./IPv4")
local World = require("./World")

local Commands = {}

local function yes(value: string?): boolean
	return string.lower(value or "") == "yes"
end

local function seconds(text: string?): number
	if not text then
		return 600
	end
	local minutes = tonumber(string.match(text, "^(%d+)m$"))
	if minutes then
		return minutes * 60
	end
	local hours, mins, secs = string.match(text, "^(%d+):(%d+):(%d+)$")
	if hours and mins and secs then
		return (tonumber(hours) or 0) * 3600 + (tonumber(mins) or 0) * 60 + (tonumber(secs) or 0)
	end
	return 600
end

local function printList(items: { string }): string
	if #items == 0 then
		return "Flags: X - disabled"
	end
	return table.concat(items, "\n")
end

local function apply(world: any, router: any, command: any): (boolean, string?, string?)
	local params = command.params
	local menu = command.menu
	local action = command.action
	if action == "help" then
		return true, "Perintah: /system identity, /user, /interface, /ip address, /ip dns, /ip route, /ip pool, /ip dhcp-server, /ip firewall nat, /ping", nil
	end
	if menu == "system identity" then
		if action == "set" and params.name and #params.name <= 32 then
			router.identity = params.name
			return true, "", nil
		elseif action == "print" then
			return true, `name: {router.identity}`, nil
		end
	elseif menu == "user" then
		if action == "add" then
			if not params.name or not params.group or not params.password then
				return false, nil, "parameter wajib: name, group, password"
			end
			router.users[params.name] = { password = params.password, group = params.group }
			return true, "", nil
		end
	elseif menu == "system" and action == "reset-configuration" then
		router = if yes(params["no-defaults"]) then World.blankRouter() else World.defaultRouter()
		world.routers.r1 = router
		return true, "Reset Configuration selesai", nil
	elseif menu == "interface" then
		if action == "set" and command.target then
			local interfaceData = World.interfaceByName(router, command.target)
			if not interfaceData then
				return false, nil, "input does not match any value of interface"
			end
			if params.name then
				interfaceData.name = params.name
			end
			return true, "", nil
		elseif action == "enable" or action == "disable" then
			local interfaceData = command.target and World.interfaceByName(router, command.target)
			if not interfaceData then
				return false, nil, "input does not match any value of interface"
			end
			interfaceData.enabled = action == "enable"
			return true, "", nil
		elseif action == "print" then
			local rows = {}
			for _, interfaceData in router.interfaces do
				table.insert(rows, `{interfaceData.name} enabled={tostring(interfaceData.enabled)}`)
			end
			return true, printList(rows), nil
		end
	elseif menu == "ip address" then
		if action == "add" then
			local cidr = params.address and IPv4.parseCidr(params.address)
			if not cidr then
				return false, nil, "address tidak valid"
			end
			local interfaceId = params.interface and World.interfaceIdByName(router, params.interface)
			if not params.interface or not interfaceId then
				return false, nil, "input does not match any value of interface"
			end
			table.insert(router.addresses, { cidr = params.address, interface = params.interface, interfaceId = interfaceId })
			return true, "", nil
		elseif action == "print" then
			local rows = {}
			for index, address in router.addresses do
				table.insert(rows, `{index - 1} address={address.cidr} interface={address.interface}`)
			end
			return true, printList(rows), nil
		end
	elseif menu == "ip dns" then
		if action == "set" then
			local servers = {}
			for server in string.gmatch(params.servers or "", "[^,]+") do
				local value = string.gsub(server, "^%s*(.-)%s*$", "%1")
				if not IPv4.parse(value) then
					return false, nil, "DNS tidak valid"
				end
				table.insert(servers, value)
			end
			router.dns.servers = servers
			router.dns.allowRemoteRequests = yes(params["allow-remote-requests"])
			return true, "", nil
		elseif action == "print" then
			return true, `servers: {table.concat(router.dns.servers, ",")}\nallow-remote-requests: {tostring(router.dns.allowRemoteRequests)}`, nil
		end
	elseif menu == "ip route" then
		if action == "add" then
			if not params["dst-address"] or not IPv4.parseCidr(params["dst-address"]) or not IPv4.parse(params.gateway or "") then
				return false, nil, "dst-address atau gateway tidak valid"
			end
			table.insert(router.routes, { dst = params["dst-address"], gateway = params.gateway })
			return true, "", nil
		elseif action == "print" then
			local rows = {}
			for index, route in router.routes do
				table.insert(rows, `{index - 1} dst-address={route.dst} gateway={route.gateway}`)
			end
			return true, printList(rows), nil
		end
	elseif menu == "ip pool" and action == "add" then
		local first, last = nil, nil
		if params.ranges then
			first, last = IPv4.parseRange(params.ranges)
		end
		if not params.name or not first or not last then
			return false, nil, "name dan ranges IPv4 valid wajib diisi"
		end
		table.insert(router.pools, { name = params.name, range = params.ranges })
		return true, "", nil
	elseif menu == "ip dhcp-server" then
		if action == "add" then
			local interfaceData = params.interface and World.interfaceByName(router, params.interface)
			local poolExists = false
			for _, pool in router.pools do
				poolExists = poolExists or pool.name == params["address-pool"]
			end
			if not interfaceData or not poolExists then
				return false, nil, "interface atau address-pool tidak valid"
			end
			table.insert(router.dhcpServers, {
				name = params.name or `dhcp{#router.dhcpServers + 1}`,
				interface = params.interface,
				pool = params["address-pool"],
				leaseSeconds = seconds(params["lease-time"]),
				enabled = not yes(params.disabled),
			})
			return true, "", nil
		elseif action == "disable" or action == "enable" then
			for _, server in router.dhcpServers do
				if not command.target or server.name == command.target then
					server.enabled = action == "enable"
				end
			end
			return true, "", nil
		elseif action == "setup" then
			return true, "DHCP Setup siap; isi interface, pool, gateway, DNS, dan lease.", nil
		elseif action == "print" then
			local rows = {}
			for index, server in router.dhcpServers do
				table.insert(rows, `{index - 1} name={server.name} interface={server.interface} address-pool={server.pool} disabled={tostring(not server.enabled)}`)
			end
			return true, printList(rows), nil
		end
	elseif menu == "ip dhcp-server network" and action == "add" then
		if not params.address or not IPv4.parseCidr(params.address) or not IPv4.parse(params.gateway or "") then
			return false, nil, "address atau gateway tidak valid"
		end
		local dns = {}
		for server in string.gmatch(params["dns-server"] or "", "[^,]+") do
			local value = string.gsub(server, "^%s*(.-)%s*$", "%1")
			if not IPv4.parse(value) then
				return false, nil, "DNS tidak valid"
			end
			table.insert(dns, value)
		end
		table.insert(router.dhcpNetworks, { cidr = params.address, gateway = params.gateway, dns = dns })
		return true, "", nil
	elseif menu == "ip firewall nat" then
		if action == "add" then
			if params.chain ~= "srcnat" or params.action ~= "masquerade" or not params["out-interface"] then
				return false, nil, "chain srcnat, out-interface, action masquerade wajib"
			end
			if not World.interfaceByName(router, params["out-interface"]) then
				return false, nil, "input does not match any value of interface"
			end
			table.insert(router.nat, { chain = params.chain, outInterface = params["out-interface"], action = params.action })
			return true, "", nil
		elseif action == "print" then
			local rows = {}
			for index, rule in router.nat do
				table.insert(rows, `{index - 1} chain={rule.chain} out-interface={rule.outInterface} action={rule.action}`)
			end
			return true, printList(rows), nil
		end
	end
	return false, nil, `bad command name {menu} {action}`
end

function Commands.apply(world: any, routerId: string, line: string): (boolean, string?, string?)
	local router = world.routers[routerId]
	if not router then
		return false, nil, "router tidak ditemukan"
	end
	local command, parseError = CliParser.parse(line)
	if not command then
		return false, nil, parseError
	end
	return apply(world, router, command)
end

function Commands.fromGui(world: any, routerId: string, menu: string, op: string, target: string?, params: { [string]: string }): (boolean, string?, string?)
	local router = world.routers[routerId]
	if not router then
		return false, nil, "router tidak ditemukan"
	end
	return apply(world, router, { menu = menu, action = op, target = target, params = params })
end

function Commands.wizard(world: any, routerId: string, name: string, params: { [string]: string }): (boolean, string?, string?)
	local router = world.routers[routerId]
	if not router then
		return false, nil, "router tidak ditemukan"
	end
	if name == "dhcp" then
		local first, last = nil, nil
		if params.ranges then
			first, last = IPv4.parseRange(params.ranges)
		end
		local interfaceName = params.interface
		local gateway = params.gateway
		if not first or not last or not interfaceName or not World.interfaceByName(router, interfaceName) or not gateway or not IPv4.parse(gateway) then
			return false, nil, "parameter DHCP tidak valid"
		end
		local network = params.address or `192.200.100.0/24`
		local dns = {}
		for server in string.gmatch(params.dns or "", "[^,]+") do table.insert(dns, server) end
		local poolName = params.pool or "pool-lan"
		table.insert(router.pools, { name = poolName, range = params.ranges })
		table.insert(router.dhcpServers, { name = "dhcp1", interface = interfaceName, pool = poolName, leaseSeconds = seconds(params.lease), enabled = true })
		table.insert(router.dhcpNetworks, { cidr = network, gateway = gateway, dns = dns })
		return true, "DHCP Setup selesai", nil
	end
	return false, nil, `wizard tidak didukung: {name}`
end

return Commands
