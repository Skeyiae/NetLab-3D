--!strict

local IPv4 = require("./IPv4")

local NetworkPath = {}
local function interfaceIdByName(router: any, name: string): string?
	for portId, interfaceData in pairs(router.interfaces) do
		if portId == name or interfaceData.name == name then
			return portId
		end
	end
	return nil
end

local function interfaceByName(router: any, name: string): any?
	for portName, interfaceData in pairs(router.interfaces) do
		if portName == name or interfaceData.name == name then
			return interfaceData
		end
	end
	return nil
end

local function interfacePortNames(router: any, name: string): ({ string }?, any?)
	for portName, interfaceData in pairs(router.interfaces) do
		if portName == name or interfaceData.name == name then
			local names = { portName }
			if interfaceData.name ~= portName then
				table.insert(names, interfaceData.name)
			end
			return names, interfaceData
		end
	end
	return nil, nil
end

local function addressInterfaceId(router: any, address: any): string?
	local interfaceId = address.interfaceId
	if type(interfaceId) == "string" and router.interfaces[interfaceId] then
		return interfaceId
	end
	return interfaceIdByName(router, address.interface)
end

local function splitEndpoint(endpoint: string): (string?, string?)
	return string.match(endpoint, "^([^:]+):(.+)$")
end

local function routerPortIsLinked(world: any, routerId: string, interfaceName: string): boolean
	local router = world.routers[routerId]
	local portNames, interfaceData = nil, nil
	if router then
		portNames, interfaceData = interfacePortNames(router, interfaceName)
	end
	if not portNames or not interfaceData or not interfaceData.enabled then
		return false
	end
	local endpoints = {}
	local portRefs = portNames :: { string }
	for _, portName in portRefs do
		endpoints[`{routerId}:{portName}`] = true
	end
	for _, cable in world.cables do
		local peer = if endpoints[cable.a] then cable.b else if endpoints[cable.b] then cable.a else nil
		if peer then
			local peerId, peerPort = splitEndpoint(peer)
			local peerRouter = peerId and world.routers[peerId]
			if peerRouter and peerPort then
				local peerInterface = interfaceByName(peerRouter, peerPort)
				if peerInterface and peerInterface.enabled then
					return true
				end
			else
				local peerHost = peerId and world.hosts[peerId]
				if (peerHost and peerPort == "eth0") or (peerId == "labgw" and peerPort == "ether0") then
					return true
				end
			end
		end
	end
	return false
end
local function hostsLinked(world: any, firstHostId: string, secondHostId: string): boolean
	local firstEndpoint = `{firstHostId}:eth0`
	local secondEndpoint = `{secondHostId}:eth0`
	for _, cable in world.cables do
		if (cable.a == firstEndpoint and cable.b == secondEndpoint) or (cable.a == secondEndpoint and cable.b == firstEndpoint) then
			return world.hosts[firstHostId] ~= nil and world.hosts[secondHostId] ~= nil
		end
	end
	return false
end

local function activeAddress(router: any, address: any): any?
	if address.disabled then
		return nil
	end
	local interfaceId = addressInterfaceId(router, address)
	local interfaceData = interfaceId and router.interfaces[interfaceId]
	if not interfaceData or not interfaceData.enabled then
		return nil
	end
	local cidr = IPv4.parseCidr(address.cidr)
	if not cidr then
		return nil
	end
	return cidr
end

local function routerOwns(router: any, ip: string): boolean
	for _, address in router.addresses do
		local cidr = activeAddress(router, address)
		if cidr and IPv4.format(cidr.ip) == ip then
			return true
		end
	end
	return false
end

local function hostConnectedToRouter(world: any, hostId: string, routerId: string, interfaceName: string): boolean
	local host = world.hosts[hostId]
	local router = world.routers[routerId]
	local portNames = nil
	if router then
		portNames = interfacePortNames(router, interfaceName)
	end
	if not host or not portNames or not routerPortIsLinked(world, routerId, interfaceName) then
		return false
	end
	local hostEndpoint = `{hostId}:eth0`
	local portRefs = portNames :: { string }
	for _, portName in portRefs do
		local routerEndpoint = `{routerId}:{portName}`
		for _, cable in world.cables do
			if (cable.a == hostEndpoint and cable.b == routerEndpoint) or (cable.a == routerEndpoint and cable.b == hostEndpoint) then
				return true
			end
		end
	end
	return false
end
local function routerForAddress(world: any, ip: string): (string?, any?)
	for routerId, router in world.routers do
		if routerOwns(router, ip) then
			return routerId, router
		end
	end
	return nil, nil
end

local function hasConfiguredAddress(world: any, ip: string): boolean
	for _, router in world.routers do
		for _, address in router.addresses do
			local cidr = IPv4.parseCidr(address.cidr)
			if cidr and IPv4.format(cidr.ip) == ip then
				return true
			end
		end
	end
	return false
end
local function gatewayRouter(world: any, hostId: string, hostIp: number, prefix: number, gateway: string): (string?, any?)
	for routerId, router in world.routers do
		for _, address in router.addresses do
			local cidr = activeAddress(router, address)
			if cidr and IPv4.format(cidr.ip) == gateway and IPv4.network(hostIp, prefix) == IPv4.network(cidr.ip, prefix)
				and hostConnectedToRouter(world, hostId, routerId, addressInterfaceId(router, address) or address.interface) then
				return routerId, router
			end
		end
	end
	return nil, nil
end

local function connectedRouterForHost(world: any, hostId: string): (string?, any?)
	local host = world.hosts[hostId]
	local hostIp = host and host.ip and IPv4.parse(host.ip)
	if not host or not hostIp or not host.prefix then
		return nil, nil
	end
	for routerId, router in world.routers do
		for _, address in router.addresses do
			local cidr = activeAddress(router, address)
			if cidr and IPv4.contains(cidr, hostIp) and IPv4.network(cidr.ip, host.prefix) == IPv4.network(hostIp, host.prefix)
				and hostConnectedToRouter(world, hostId, routerId, addressInterfaceId(router, address) or address.interface) then
				return routerId, router
			end
		end
	end
	return nil, nil
end

local function routerHasConnectedNetwork(world: any, routerId: string, targetIp: number): boolean
	local router = world.routers[routerId]
	for _, address in router.addresses do
		local cidr = activeAddress(router, address)
		if cidr and routerPortIsLinked(world, routerId, addressInterfaceId(router, address) or address.interface) and IPv4.contains(cidr, targetIp) then
			return true
		end
	end
	return false
end

local function routerCanReachAddress(world: any, routerId: string, targetIp: number, visited: { [string]: boolean }): boolean
	if visited[routerId] then
		return false
	end
	visited[routerId] = true
	if routerHasConnectedNetwork(world, routerId, targetIp) then
		return true
	end

	local router = world.routers[routerId]
	local matchingRoutes: { { route: any, prefix: number } } = {}
	for _, route in router.routes do
		local destination = IPv4.parseCidr(route.dst)
		if destination and not route.disabled and IPv4.contains(destination, targetIp) then
			table.insert(matchingRoutes, { route = route, prefix = destination.prefix })
		end
	end
	table.sort(matchingRoutes, function(first: { route: any, prefix: number }, second: { route: any, prefix: number }): boolean
		return first.prefix > second.prefix
	end)

	for _, item in matchingRoutes do
		local gateway = IPv4.parse(item.route.gateway)
		if gateway then
			for _, cable in world.cables do
				local routerEndpoint = nil
				local peerEndpoint = nil
				if string.sub(cable.a, 1, #routerId + 1) == routerId .. ":" then
					routerEndpoint = cable.a
					peerEndpoint = cable.b
				elseif string.sub(cable.b, 1, #routerId + 1) == routerId .. ":" then
					routerEndpoint = cable.b
					peerEndpoint = cable.a
				end
				if routerEndpoint and peerEndpoint then
					local _, localPort = splitEndpoint(routerEndpoint)
					local peerId, peerPort = splitEndpoint(peerEndpoint)
					local peerRouter = peerId and world.routers[peerId]
					local localInterface = localPort and interfaceByName(router, localPort)
					local peerInterface = peerRouter and peerPort and interfaceByName(peerRouter, peerPort)
					if peerRouter and peerId and peerPort and localInterface and localInterface.enabled and peerInterface and peerInterface.enabled then
						local gatewayOnLocalLink = false
						for _, localAddress in router.addresses do
							local localCidr = activeAddress(router, localAddress)
							if localInterface and addressInterfaceId(router, localAddress) == localPort and localCidr and IPv4.contains(localCidr, gateway) then
								for _, peerAddress in peerRouter.addresses do
									local peerCidr = activeAddress(peerRouter, peerAddress)
									if peerInterface and addressInterfaceId(peerRouter, peerAddress) == peerPort and peerCidr and IPv4.format(peerCidr.ip) == item.route.gateway
										and IPv4.contains(localCidr, peerCidr.ip) then
										gatewayOnLocalLink = true
									end
								end
							end
						end
						if gatewayOnLocalLink and routerCanReachAddress(world, peerId, targetIp, visited) then
							return true
						end
					end
				end
			end
		end
	end
	return false
end

local function internetReady(world: any, routerId: string): boolean
	local router = world.routers[routerId]
	if not router then
		return false
	end
	local labGateway = IPv4.parse("192.168.110.129") :: number
	local wanInterface = nil
	local wanNetwork = nil
	for _, address in router.addresses do
		local cidr = activeAddress(router, address)
		local interfaceId = addressInterfaceId(router, address)
		local interfaceData = interfaceId and router.interfaces[interfaceId]
		local interfaceName = if interfaceData then interfaceData.name else address.interface
		if cidr and string.find(string.lower(interfaceName), "internet", 1, true) and routerPortIsLinked(world, routerId, interfaceId or address.interface) then
			wanInterface = interfaceName
			wanNetwork = cidr
			break
		end
	end
	if not wanInterface then
		for _, address in router.addresses do
			local cidr = activeAddress(router, address)
			local interfaceId = addressInterfaceId(router, address)
			local interfaceData = interfaceId and router.interfaces[interfaceId]
			local interfaceName = if interfaceData then interfaceData.name else address.interface
			if cidr and IPv4.contains(cidr, labGateway) and routerPortIsLinked(world, routerId, interfaceId or address.interface) then
				wanInterface = interfaceName
				wanNetwork = cidr
				break
			end
		end
	end
	if not wanInterface or not wanNetwork then
		return false
	end
	local hasRoute = false
	for _, route in router.routes do
		local gateway = IPv4.parse(route.gateway)
		if route.dst == "0.0.0.0/0" and not route.disabled and gateway and IPv4.contains(wanNetwork, gateway) then
			hasRoute = true
		end
	end
	local hasNat = false
	for _, rule in router.nat do
		if rule.chain == "srcnat" and rule.action == "masquerade" and rule.outInterface == wanInterface and not rule.disabled then
			hasNat = true
		end
	end
	return hasRoute and hasNat
end
function NetworkPath.hostConnectedToRouter(world: any, hostId: string, routerId: string, interfaceName: string): boolean
	return hostConnectedToRouter(world, hostId, routerId, interfaceName)
end

function NetworkPath.hostsLinked(world: any, firstHostId: string, secondHostId: string): boolean
	return hostsLinked(world, firstHostId, secondHostId)
end

function NetworkPath.routerForAddress(world: any, ip: string): (string?, any?)
	return routerForAddress(world, ip)
end

function NetworkPath.hasConfiguredAddress(world: any, ip: string): boolean
	return hasConfiguredAddress(world, ip)
end
function NetworkPath.gatewayRouter(world: any, hostId: string, hostIp: number, prefix: number, gateway: string): (string?, any?)
	return gatewayRouter(world, hostId, hostIp, prefix, gateway)
end

function NetworkPath.connectedRouterForHost(world: any, hostId: string): (string?, any?)
	return connectedRouterForHost(world, hostId)
end

function NetworkPath.routerCanReachAddress(world: any, routerId: string, targetIp: number): boolean
	return routerCanReachAddress(world, routerId, targetIp, {})
end

function NetworkPath.internetReady(world: any, routerId: string): boolean
	return internetReady(world, routerId)
end

return NetworkPath
