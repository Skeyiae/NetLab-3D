--!strict

local IPv4 = require("./IPv4")
local NetworkPath = require("./NetworkPath")

local Network = {}

function Network.ping(world: any, hostId: string, targetIp: string): (boolean, string)
	local host = world.hosts[hostId]
	local hostIp = host and host.ip and IPv4.parse(host.ip)
	local target = IPv4.parse(targetIp)
	if not host or not hostIp then
		return false, "no-address"
	end
	if not target or not host.prefix then
		return false, "invalid-address"
	end
	if targetIp == host.ip then
		return true, "reply"
	end

	if IPv4.network(target, host.prefix) == IPv4.network(hostIp, host.prefix) then
		for routerId, router in world.routers do
			for _, address in router.addresses do
				local cidr = IPv4.parseCidr(address.cidr)
				if cidr and not address.disabled and IPv4.format(cidr.ip) == targetIp
					and NetworkPath.hostConnectedToRouter(world, hostId, routerId, address.interface) then
					return true, "reply"
				end
			end
		end
		for otherHostId, other in world.hosts do
			if otherHostId ~= hostId and other.ip == targetIp and NetworkPath.hostsLinked(world, hostId, otherHostId) then
				return true, "reply"
			end
		end
		return false, "unreachable"
	end

	if not host.gateway then
		return false, "no-gateway"
	end
	local sourceRouterId = NetworkPath.gatewayRouter(world, hostId, hostIp, host.prefix, host.gateway)
	if not sourceRouterId then
		return false, "unreachable"
	end

	for targetHostId, other in world.hosts do
		if targetHostId ~= hostId and other.ip == targetIp then
			local destinationRouterId = NetworkPath.connectedRouterForHost(world, targetHostId)
			local outbound = NetworkPath.routerCanReachAddress(world, sourceRouterId, target)
			local inbound = if destinationRouterId then NetworkPath.routerCanReachAddress(world, destinationRouterId, hostIp) else false
			return outbound and inbound, if outbound and inbound then "reply" else "unreachable"
		end
	end

	local targetRouterId = NetworkPath.routerForAddress(world, targetIp)
	if not targetRouterId and NetworkPath.hasConfiguredAddress(world, targetIp) then
		return false, "unreachable"
	end
	if targetRouterId then
		local outbound = NetworkPath.routerCanReachAddress(world, sourceRouterId, target)
		local inbound = NetworkPath.routerCanReachAddress(world, targetRouterId, hostIp)
		return outbound and inbound, if outbound and inbound then "reply" else "unreachable"
	end
	if not NetworkPath.internetReady(world, sourceRouterId) then
		return false, "timeout"
	end
	return true, "reply"
end

function Network.internetReady(world: any, routerId: string): boolean
	return NetworkPath.internetReady(world, routerId)
end

return Network
