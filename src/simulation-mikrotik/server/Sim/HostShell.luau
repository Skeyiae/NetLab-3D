--!strict

local Dhcp = require("./Dhcp")
local Dns = require("./Dns")
local Network = require("./Network")

local HostShell = {}

local function addressFor(host: any): string
	if not host.ip then
		return "Media disconnected"
	end
	return `{host.ip}/{host.prefix or 0}`
end

local function ipconfig(host: any, detailed: boolean): string
	local lines = { `Ethernet adapter Ethernet:`, `   DHCP Enabled. . . . . . . . . . . : {if host.mode == "dhcp" then "Yes" else "No"}`, `   IPv4 Address. . . . . . . . . . . : {addressFor(host)}` }
	if host.gateway then
		table.insert(lines, `   Default Gateway . . . . . . . . . : {host.gateway}`)
	end
	for _, server in host.dns do
		table.insert(lines, `   DNS Servers . . . . . . . . . . . : {server}`)
	end
	if detailed and host.mode == "dhcp" and host.leaseExpiresAt then
		table.insert(lines, `   Lease Expires . . . . . . . . . . : {host.leaseExpiresAt}`)
	end
	return table.concat(lines, "\n")
end

function HostShell.run(world: any, hostId: string, line: string, now: number): (boolean, string, string?)
	local host = world.hosts[hostId]
	if not host then
		return false, "", "Komputer tidak ditemukan"
	end
	local trimmed = string.gsub(line, "^%s*(.-)%s*$", "%1")
	local lower = string.lower(trimmed)
	if lower == "help" then
		return true, "ipconfig, ipconfig /all, ipconfig /renew, ping <ip|nama>, nslookup <nama>, help", nil
	elseif lower == "ipconfig" then
		return true, ipconfig(host, false), nil
	elseif lower == "ipconfig /all" then
		return true, ipconfig(host, true), nil
	elseif lower == "ipconfig /renew" then
		host.mode = "dhcp"
		Dhcp.refresh(world, now, hostId)
		return true, ipconfig(host, true), nil
	end
	local target = string.match(trimmed, "^ping%s+([^%s]+)$")
	if target then
		local resolved = Dns.resolve(world, hostId, target)
		if not resolved then
			return true, `Ping request could not find host {target}.`, nil
		end
		local ok, reason = Network.ping(world, hostId, resolved)
		if ok then
			return true, `Pinging {target} [{resolved}] with 32 bytes of data:\nReply from {resolved}: bytes=32 time<1ms TTL=127\nPing statistics: Sent = 1, Received = 1, Lost = 0 (0% loss)`, nil
		end
		if reason == "no-gateway" then
			return true, "PING: transmit failed. General failure.", nil
		elseif reason == "unreachable" then
			return true, `Reply from {host.gateway or "0.0.0.0"}: Destination host unreachable.`, nil
		end
		return true, "Request timed out.", nil
	end
	local query = string.match(trimmed, "^nslookup%s+([^%s]+)$")
	if query then
		local resolved, reason = Dns.resolve(world, hostId, query)
		if resolved then
			return true, `Server: {host.dns[1] or "Unknown"}\nName: {query}\nAddress: {resolved}`, nil
		end
		return true, `Server: {host.dns[1] or "Unknown"}\n*** DNS request failed: {reason or "timeout"}`, nil
	end
	return false, "", `'` .. trimmed .. "' is not recognized as an internal or external command"
end

return HostShell
