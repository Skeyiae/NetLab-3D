--!strict

local IPv4 = {}

export type Cidr = { ip: number, prefix: number }

function IPv4.parse(text: string): number?
	local a, b, c, d = string.match(text, "^(%d+)%.(%d+)%.(%d+)%.(%d+)$")
	local n1, n2, n3, n4 = tonumber(a), tonumber(b), tonumber(c), tonumber(d)
	if not (n1 and n2 and n3 and n4) or n1 > 255 or n2 > 255 or n3 > 255 or n4 > 255 then
		return nil
	end
	return n1 * 16777216 + n2 * 65536 + n3 * 256 + n4
end

function IPv4.format(address: number): string
	return `{bit32.extract(address, 24, 8)}.{bit32.extract(address, 16, 8)}.{bit32.extract(address, 8, 8)}.{bit32.extract(address, 0, 8)}`
end

function IPv4.parseCidr(text: string): Cidr?
	local address, prefixText = string.match(text, "^([%d%.]+)/(%d+)$")
	local ip = address and IPv4.parse(address)
	local prefix = tonumber(prefixText)
	if not ip or not prefix or prefix < 0 or prefix > 32 then
		return nil
	end
	return { ip = ip, prefix = prefix }
end

function IPv4.mask(prefix: number): number
	if prefix <= 0 then
		return 0
	end
	return bit32.lshift(0xFFFFFFFF, 32 - prefix)
end

function IPv4.network(ip: number, prefix: number): number
	return bit32.band(ip, IPv4.mask(prefix))
end

function IPv4.contains(cidr: Cidr, ip: number): boolean
	return IPv4.network(cidr.ip, cidr.prefix) == IPv4.network(ip, cidr.prefix)
end

function IPv4.parseRange(text: string): (number?, number?)
	local firstText, lastText = string.match(text, "^([%d%.]+)%s*%-%s*([%d%.]+)$")
	local first = firstText and IPv4.parse(firstText)
	local last = lastText and IPv4.parse(lastText)
	if not first or not last or first > last then
		return nil, nil
	end
	return first, last
end

function IPv4.toMask(prefix: number): string
	return IPv4.format(IPv4.mask(prefix))
end

return IPv4
