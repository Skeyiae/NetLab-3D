--!strict

local Network = require("./Network")

local Dns = {}

local zone = {
	["cari.test"] = "203.0.113.10",
	["videoku.test"] = "203.0.113.20",
	["temanbook.test"] = "203.0.113.30",
	["situs-terlarang.test"] = "203.0.113.40",
	["elearning.kampus.test"] = "203.0.113.50",
	["info-router.test"] = "203.0.113.60",
	["film.test"] = "203.0.113.70",
}

function Dns.resolve(world: any, from: string, name: string): (string?, string?)
	if string.match(name, "^%d+%.%d+%.%d+%.%d+$") then
		return name, nil
	end
	local target = zone[string.lower(name)]
	if not target then
		return nil, "nxdomain"
	end
	local host = world.hosts[from]
	local router = world.routers[from]
	local servers = if host then host.dns else if router then router.dns.servers else {}
	if #servers == 0 then
		return nil, "no-dns"
	end
	local validServer = false
	for _, server in servers do
		validServer = validServer or server == "192.168.110.129" or server == "43.254.127.186" or server == "43.254.127.234" or server == "8.8.8.8"
	end
	if not validServer then
		return nil, "timeout"
	end
	if host and not Network.internetReady(world, "r1") then
		return nil, "timeout"
	end
	if router and not Network.internetReady(world, from) then
		return nil, "timeout"
	end
	return target, nil
end

return Dns
