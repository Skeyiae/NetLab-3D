--!strict

local IPv4 = require("./IPv4")

local Network = {}

local function routerOwns(router: any, ip: string): boolean
	for _, address in router.addresses do
		local cidr = IPv4.parseCidr(address.cidr)
		if cidr and IPv4.format(cidr.ip) == ip and not address.disabled then
			return true
		end
	end
	return false
end

local function internetReady(router: any): boolean
	local wanInterface = nil
	local wanNetwork = nil
	for _, address in router.addresses do
		local cidr = IPv4.parseCidr(address.cidr)
		if cidr and string.find(string.lower(address.interface), "internet", 1, true) then
			wanInterface = address.interface
			wanNetwork = cidr
			break
		end
	end
	if not wanInterface then
		for _, address in router.addresses do
			local cidr = IPv4.parseCidr(address.cidr)
			if cidr and IPv4.contains(cidr, 192 * 16777216 + 168 * 65536 + 110 * 256 + 129) then
				wanInterface = address.interface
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
		if route.dst == "0.0.0.0/0" and IPv4.parse(route.gateway) and IPv4.contains(wanNetwork, IPv4.parse(route.gateway) :: number) then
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

function Network.ping(world: any, hostId: string, targetIp: string): (boolean, string)
	local host = world.hosts[hostId]
	if not host or not host.ip or not IPv4.parse(host.ip) then
		return false, "no-address"
	end
	local target = IPv4.parse(targetIp)
	local hostIp = IPv4.parse(host.ip)
	if not target or not hostIp or not host.prefix then
		return false, "invalid-address"
	end
	local hostNetwork = IPv4.network(hostIp, host.prefix)
	if IPv4.network(target, host.prefix) == hostNetwork then
		for _, router in world.routers do
			if routerOwns(router, targetIp) then
				return true, "reply"
			end
		end
		for _, other in world.hosts do
			if other.ip == targetIp then
				return true, "reply"
			end
		end
		return false, "unreachable"
	end
	if not host.gateway then
		return false, "no-gateway"
	end
	local router = world.routers.r1
	if not routerOwns(router, host.gateway) then
		return false, "unreachable"
	end
	if not internetReady(router) then
		return false, "timeout"
	end
	return true, "reply"
end

function Network.internetReady(router: any): boolean
	return internetReady(router)
end

return Network
