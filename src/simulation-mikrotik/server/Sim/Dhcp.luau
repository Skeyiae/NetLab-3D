--!strict

local IPv4 = require("./IPv4")

local Dhcp = {}

local function splitDns(text: string): { string }
	local result = {}
	for server in string.gmatch(text, "[^,]+") do
		local trimmed = string.gsub(server, "^%s*(.-)%s*$", "%1")
		table.insert(result, trimmed)
	end
	return result
end

local function isUsed(world: any, ip: string, exceptHostId: string): boolean
	for hostId, host in world.hosts do
		if hostId ~= exceptHostId and host.ip == ip then
			return true
		end
	end
	return false
end

local function findConfiguration(world: any, server: any): (any?, any?)
	local router = world.routers.r1
	local routerAddress = nil
	local serverNetwork = nil
	for _, address in router.addresses do
		if address.interface == server.interface and not address.disabled then
			local cidr = IPv4.parseCidr(address.cidr)
			if cidr then
				for _, network in router.dhcpNetworks do
					local networkCidr = IPv4.parseCidr(network.cidr)
					if networkCidr and IPv4.network(cidr.ip, networkCidr.prefix) == IPv4.network(networkCidr.ip, networkCidr.prefix) then
						routerAddress = cidr
						serverNetwork = network
						break
					end
				end
			end
		end
		if serverNetwork then
			break
		end
	end
	return routerAddress, serverNetwork
end

local function fallbackAddress(hostId: string): string
	local suffix = tonumber(string.match(hostId, "(%d+)$")) or 2
	local third = math.floor(suffix / 250) % 250
	local fourth = suffix % 250 + 2
	return `169.254.{third}.{fourth}`
end

function Dhcp.refresh(world: any, now: number, renewHostId: string?)
	for hostId, host in world.hosts do
		if host.mode == "dhcp" then
			local leaseKept = false
			if hostId ~= renewHostId and host.ip and host.leaseExpiresAt and host.leaseExpiresAt > now then
				for _, server in world.routers.r1.dhcpServers do
					local address, network = findConfiguration(world, server)
					if server.enabled and address and network then
						local pool = nil
						for _, candidate in world.routers.r1.pools do
							if candidate.name == server.pool then
								pool = candidate
							end
						end
						local first, last = nil, nil
						if pool then
							first, last = IPv4.parseRange(pool.range)
						end
						local current = IPv4.parse(host.ip)
						if first and last and current and current >= first and current <= last then
							leaseKept = true
							break
						end
					end
				end
			end
			if not leaseKept then
				local allocated = false
				for _, server in world.routers.r1.dhcpServers do
					local address, network = findConfiguration(world, server)
					if server.enabled and address and network then
						local pool = nil
						for _, candidate in world.routers.r1.pools do
							if candidate.name == server.pool then
								pool = candidate
							end
						end
						local first, last = nil, nil
						if pool then
							first, last = IPv4.parseRange(pool.range)
						end
						if first and last then
							for value = first, last do
								local candidate = IPv4.format(value)
								if not isUsed(world, candidate, hostId) then
									host.ip = candidate
									host.prefix = (IPv4.parseCidr(network.cidr) :: any).prefix
									host.gateway = network.gateway
									host.dns = splitDns(table.concat(network.dns, ","))
									host.leaseExpiresAt = now + server.leaseSeconds
									allocated = true
									break
								end
							end
						end
					end
					if allocated then
						break
					end
				end
				if not allocated then
					host.ip = fallbackAddress(hostId)
					host.prefix = 16
					host.gateway = nil
					host.dns = {}
					host.leaseExpiresAt = nil
				end
			end
		else
			host.leaseExpiresAt = nil
		end
	end
end

return Dhcp
