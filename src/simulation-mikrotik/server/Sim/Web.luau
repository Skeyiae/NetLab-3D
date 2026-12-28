--!strict

local Dns = require("./Dns")
local Network = require("./Network")

local Web = {}

function Web.browse(world: any, hostId: string, url: string): (string, string)
	local domain = string.match(string.lower(url), "^https?://([^/%?]+)") or string.match(string.lower(url), "^([^/%?]+)") or ""
	local address = Dns.resolve(world, hostId, domain)
	if not address then
		return "dns", `DNS tidak dapat menemukan {domain}`
	end
	if not Network.ping(world, hostId, address) then
		return "timeout", "Server tujuan tidak dapat dijangkau"
	end
	return "ok", `Halaman {domain} dimuat`
end

return Web
