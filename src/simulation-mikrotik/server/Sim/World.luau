--!strict

local IPv4 = require("./IPv4")
local Dhcp = require("./Dhcp")

export type Address = { cidr: string, interface: string, interfaceId: string?, disabled: boolean? }
export type DhcpPool = { name: string, range: string }
export type DhcpNetwork = { cidr: string, gateway: string, dns: { string } }
export type DhcpServer = { name: string, interface: string, pool: string, leaseSeconds: number, enabled: boolean }
export type Host = {
	id: string,
	kind: "pc" | "laptop",
	mode: "static" | "dhcp",
	ip: string?,
	prefix: number?,
	gateway: string?,
	dns: { string },
	leaseExpiresAt: number?,
	wifiSsid: string?,
}
export type Router = {
	id: string,
	identity: string,
	interfaces: { [string]: { name: string, enabled: boolean } },
	addresses: { Address },
	routes: { { dst: string, gateway: string, disabled: boolean? } },
	dns: { servers: { string }, allowRemoteRequests: boolean },
	pools: { DhcpPool },
	dhcpServers: { DhcpServer },
	dhcpNetworks: { DhcpNetwork },
	nat: { { chain: string, outInterface: string, action: string, disabled: boolean? } },
	users: { [string]: { password: string, group: string, disabled: boolean? } },
}
export type Cable = { a: string, b: string }
export type World = { levelId: string, routers: { [string]: Router }, hosts: { [string]: Host }, cables: { Cable }, events: { [string]: boolean } }

local World = {}

local function makeRouter(routerId: string): Router
	return {
		id = routerId,
		identity = "MikroTik",
		interfaces = {
			ether1 = { name = "ether1", enabled = true },
			ether2 = { name = "ether2", enabled = true },
			ether3 = { name = "ether3", enabled = true },
			ether4 = { name = "ether4", enabled = true },
			wlan1 = { name = "wlan1", enabled = false },
		},
		addresses = {},
		routes = {},
		dns = { servers = {}, allowRemoteRequests = false },
		pools = {},
		dhcpServers = {},
		dhcpNetworks = {},
		nat = {},
		users = { admin = { password = "", group = "full" } },
	}
end

function World.blankRouter(): Router
	return makeRouter("r1")
end

local function addAddress(router: Router, cidr: string, interfaceName: string)
	table.insert(router.addresses, { cidr = cidr, interface = interfaceName, interfaceId = World.interfaceIdByName(router, interfaceName) })
end

function World.defaultRouter(): Router
	local router = makeRouter("r1")
	addAddress(router, "192.168.88.1/24", "ether2")
	table.insert(router.nat, { chain = "srcnat", outInterface = "ether1", action = "masquerade" })
	return router
end

local function l3Baseline(router: Router)
	router.interfaces.ether1.name = "ether1_internet"
	router.interfaces.ether2.name = "ether2_LAN"
	addAddress(router, "192.168.110.139/25", "ether1_internet")
	addAddress(router, "192.200.100.1/24", "ether2_LAN")
	table.insert(router.routes, { dst = "0.0.0.0/0", gateway = "192.168.110.129" })
	router.dns.servers = { "192.168.110.129", "43.254.127.186", "43.254.127.234" }
	router.dns.allowRemoteRequests = true
	table.insert(router.nat, { chain = "srcnat", outInterface = "ether1_internet", action = "masquerade" })
end

local function newHost(hostId: string, mode: "static" | "dhcp"): Host
	return { id = hostId, kind = "pc", mode = mode, dns = {} }
end

local function addPeerHost(world: World, hostId: string)
	local peerId = hostId
	if world.hosts[peerId] then
		peerId ..= "-peer"
	end
	world.hosts[peerId] = newHost(peerId, "static")
end

function World.new(levelId: string, hostId: string): World
	local router = makeRouter("r1")
	local world: World = {
		levelId = levelId,
		routers = { r1 = router },
		hosts = { [hostId] = newHost(hostId, if levelId == "L4" then "dhcp" else "static") },
		cables = {},
		events = {},
	}
	if levelId == "L4" then
		l3Baseline(router)
	elseif levelId == "L2A" then
		addPeerHost(world, "pcB")
	elseif levelId == "L2B" then
		world.routers.r2 = makeRouter("r2")
		addPeerHost(world, "pc2")
	end
	return world
end

function World.findAddress(router: Router, ip: string): Address?
	for _, address in router.addresses do
		local cidr = IPv4.parseCidr(address.cidr)
		if cidr and IPv4.format(cidr.ip) == ip and not address.disabled then
			return address
		end
	end
	return nil
end

function World.interfaceIdByName(router: Router, name: string): string?
	for portId, interfaceData in pairs(router.interfaces) do
		if portId == name or interfaceData.name == name then
			return portId
		end
	end
	return nil
end

function World.interfaceByName(router: Router, name: string): { name: string, enabled: boolean }?
	for portId, interfaceData in pairs(router.interfaces) do
		if portId == name or interfaceData.name == name then
			return interfaceData
		end
	end
	return nil
end

function World.refresh(world: World, now: number)
	Dhcp.refresh(world, now)
end

function World.view(world: World): { [string]: any }
	local result = {}
	for routerId, router in world.routers do
		local addresses = {}
		for _, address in router.addresses do
			if not address.disabled then
				table.insert(addresses, { cidr = address.cidr, interface = address.interface })
			end
		end
		result[routerId] = {
			identity = router.identity,
			addresses = addresses,
			routes = router.routes,
			dns = router.dns.servers,
		}
	end
	return result
end

return World
