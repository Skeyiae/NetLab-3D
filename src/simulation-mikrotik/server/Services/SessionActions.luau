--!strict

local Commands = require("../Sim/Commands")
local HostShell = require("../Sim/HostShell")
local IPv4 = require("../Sim/IPv4")
local Web = require("../Sim/Web")
local World = require("../Sim/World")

local SessionActions = {}

local function fail(session: any, error: string): any
	session.errors += 1
	return { ok = false, error = error }
end

local diagnosticRules = {
	{ needle = "Request timed out.", message = "Paket berangkat, balasannya tidak kembali. Cek route balik atau NAT." },
	{ needle = "Destination net unreachable", message = "Router tidak tahu jalan ke jaringan itu." },
	{ needle = "Destination host unreachable", message = "Router tidak tahu jalan ke jaringan itu." },
	{ needle = "could not find host", message = "Cek DNS server dan Allow Remote Requests." },
	{ needle = "input does not match any value of interface", message = "Mungkin interface sudah kamu ganti namanya." },
	{ needle = "Terlalu cepat melepas tombol reset", message = "Kamu melepas sebelum LED berkedip." },
	{ needle = "Terlalu lama menahan tombol reset", message = "Cabut daya lalu ulangi." },
}

local function addLearnDiagnostic(session: any, text: string?): string?
	if session.mode ~= "learn" or not text then
		return text
	end
	for _, rule in diagnosticRules do
		if string.find(text, rule.needle, 1, true) then
			return `{text}\n{rule.message}`
		end
	end
	return text
end

local function splitDns(value: string): ({ string }?, string?)
	local servers: { string } = {}
	for server in string.gmatch(value, "[^,]+") do
		local trimmed = string.gsub(server, "^%s*(.-)%s*$", "%1")
		if not IPv4.parse(trimmed) then
			return nil, "DNS tidak valid"
		end
		table.insert(servers, trimmed)
	end
	if #servers == 0 then
		return nil, "DNS wajib diisi"
	end
	return servers, nil
end

local function staticConfig(host: any, params: { [string]: string }): (boolean, string?)
	local ip = params.ip
	local prefix = tonumber(params.prefix)
	local gateway = params.gateway
	if not ip or not IPv4.parse(ip) then
		return false, "IP tidak valid"
	end
	if not prefix or prefix % 1 ~= 0 or prefix < 0 or prefix > 32 then
		return false, "Prefix harus bilangan bulat 0 sampai 32"
	end
	if not gateway or not IPv4.parse(gateway) then
		return false, "Gateway tidak valid"
	end
	if not params.dns then
		return false, "DNS wajib diisi"
	end
	local dns, dnsError = splitDns(params.dns)
	if not dns then
		return false, dnsError
	end
	host.mode = "static"
	host.ip = ip
	host.prefix = prefix
	host.gateway = gateway
	host.dns = dns
	host.leaseExpiresAt = nil
	return true, nil
end

local function handleHost(service: any, session: any, hostId: string, op: string, params: { [string]: string }): (boolean, string?, string?)
	local host = session.world.hosts[hostId]
	if not host then
		return false, nil, "Komputer tidak ditemukan"
	end
	if op == "config" then
		if params.mode == "static" then
			local ok, error = staticConfig(host, params)
			return ok, if ok then "Pengaturan IP disimpan" else nil, error
		elseif params.mode == "dhcp" then
			host.mode = "dhcp"
			host.ip = nil
			host.prefix = nil
			host.gateway = nil
			host.dns = {}
			host.leaseExpiresAt = nil
			World.refresh(session.world, service.now())
			return true, "Meminta alamat DHCP", nil
		end
		return false, nil, "mode harus static atau dhcp"
	elseif op == "run" then
		local line = params.line
		if not line or #line > 200 then
			return false, nil, "Perintah kosong atau terlalu panjang"
		end
		local ok, output, error = HostShell.run(session.world, hostId, line, service.now())
		return ok, output, error
	elseif op == "browse" then
		local url = params.url
		if not url or #url > 200 then
			return false, nil, "URL kosong atau terlalu panjang"
		end
		local status, output = Web.browse(session.world, hostId, url)
		return status == "ok", output, if status == "ok" then nil else status
	elseif op == "wifi" then
		if not params.ssid or #params.ssid > 32 then
			return false, nil, "SSID tidak valid"
		end
		host.wifiSsid = params.ssid
		return true, "Wi-Fi diperbarui", nil
	elseif op == "hotspotLogin" then
		if not params.user or not params.password then
			return false, nil, "Nama pengguna dan kata sandi wajib"
		end
		return false, nil, "Hotspot belum aktif pada level ini"
	end
	return false, nil, "Aksi komputer tidak dikenal"
end

local function handleLogin(session: any, routerId: string, hostId: string, via: string, user: string, password: string): (boolean, string?, string?)
	if via ~= "mac" and via ~= "ip" then
		return false, nil, "Metode login tidak valid"
	end
	local router = session.world.routers[routerId]
	local host = session.world.hosts[hostId]
	if not router or not host then
		return false, nil, "Komputer atau router tidak ditemukan"
	end
	local account = router.users[user]
	if not account or account.disabled or account.password ~= password then
		return false, nil, "Login gagal"
	end
	if via == "ip" then
		local hasAddress = false
		for _, address in router.addresses do
			hasAddress = hasAddress or not address.disabled
		end
		if not hasAddress or not host.ip then
			return false, nil, "Router tidak dapat dijangkau lewat IP"
		end
	end
	session.loggedIn[routerId] = true
	return true, "Login berhasil", nil
end

local function isSessionRouter(session: any, routerId: any): boolean
	return type(routerId) == "string" and session.world.routers[routerId] ~= nil
end

local function canonicalPort(world: any, port: string): string?
	local deviceId, portName = string.match(port, "^([^:]+):(.+)$")
	if not deviceId or not portName then
		return nil
	end
	if world.hosts[deviceId] and portName == "eth0" then
		return port
	end
	local router = world.routers[deviceId]
	if router then
		if router.interfaces[portName] then
			return `{deviceId}:{portName}`
		end
		local interfaces: { [string]: any } = router.interfaces
		for stablePort, interfaceData in pairs(interfaces) do
			if interfaceData.name == portName then
				return `{deviceId}:{stablePort}`
			end
		end
	end
	if deviceId == "labgw" and portName == "ether0" then
		return port
	end
	return nil
end

local function handleCable(session: any, op: string, a: string, b: string): (boolean, string?, string?)
	local firstPort = canonicalPort(session.world, a)
	local secondPort = canonicalPort(session.world, b)
	if not firstPort or not secondPort or firstPort == secondPort then
		return false, nil, "Port kabel tidak valid untuk topologi ini"
	end
	local cables = session.world.cables
	if op == "connect" then
		for _, cable in cables do
			local cableA = canonicalPort(session.world, cable.a) or cable.a
			local cableB = canonicalPort(session.world, cable.b) or cable.b
			if cableA == firstPort or cableB == firstPort or cableA == secondPort or cableB == secondPort then
				return false, nil, "Port sudah dipakai"
			end
		end
		table.insert(cables, { a = firstPort, b = secondPort })
		return true, "Kabel tersambung", nil
	elseif op == "disconnect" then
		for index, cable in cables do
			local cableA = canonicalPort(session.world, cable.a) or cable.a
			local cableB = canonicalPort(session.world, cable.b) or cable.b
			if (cableA == firstPort and cableB == secondPort) or (cableA == secondPort and cableB == firstPort) then
				table.remove(cables, index)
				return true, "Kabel dilepas", nil
			end
		end
		return false, nil, "Kabel tidak ditemukan"
	end
	return false, nil, "Aksi kabel tidak valid"
end
local function handleButton(service: any, session: any, event: string): (boolean, string?, string?)
	local reset = session.reset
	if event == "holdReset" then
		reset.held = true
		return true, "Tombol reset ditahan", nil
	elseif event == "powerOn" then
		reset.poweredAt = service.now()
		reset.heldAtPower = reset.held
		return true, "Adaptor terpasang", nil
	elseif event == "releaseReset" then
		local elapsed = if reset.poweredAt then service.now() - reset.poweredAt else 0
		reset.held = false
		if not reset.heldAtPower then
			return false, nil, "Tahan tombol sebelum memberi daya"
		elseif elapsed < 3 then
			return false, nil, "Terlalu cepat melepas tombol reset"
		elseif elapsed < 6 then
			session.world.routers.r1 = World.blankRouter()
			session.loggedIn.r1 = nil
			return true, "Router berhasil direset", nil
		end
		return false, nil, "Terlalu lama menahan tombol reset"
	elseif event == "powerOff" then
		session.world.routers.r1 = World.blankRouter()
		session.loggedIn.r1 = nil
		return true, "Router dimatikan", nil
	end
	return false, nil, "Aksi tombol tidak valid"
end

function SessionActions.handle(service: any, session: any, payload: any, hostId: string, userId: number): any
	local ok, output, error
	if payload.kind == "host" then
		if type(payload.hostId) ~= "string" or not session.world.hosts[payload.hostId] then return fail(session, "Komputer tidak ditemukan") end
		ok, output, error = handleHost(service, session, payload.hostId, payload.op, payload.params)
	elseif payload.kind == "login" then
		if not isSessionRouter(session, payload.routerId) or payload.hostId ~= hostId then return fail(session, "Komputer atau router tidak sesuai kursi") end
		ok, output, error = handleLogin(session, payload.routerId, payload.hostId, payload.via, payload.user, payload.password)
	elseif payload.kind == "cli" then
		if not isSessionRouter(session, payload.routerId) or not session.loggedIn[payload.routerId] then return fail(session, "Login ke router terlebih dahulu") end
		ok, output, error = Commands.apply(session.world, payload.routerId, payload.line)
	elseif payload.kind == "gui" then
		if not isSessionRouter(session, payload.routerId) or not session.loggedIn[payload.routerId] then return fail(session, "Login ke router terlebih dahulu") end
		ok, output, error = Commands.fromGui(session.world, payload.routerId, payload.menu, payload.op, payload.target, payload.params)
	elseif payload.kind == "wizard" then
		if not isSessionRouter(session, payload.routerId) or not session.loggedIn[payload.routerId] then return fail(session, "Login ke router terlebih dahulu") end
		ok, output, error = Commands.wizard(session.world, payload.routerId, payload.wizard, payload.params)
	elseif payload.kind == "cable" then
		ok, output, error = handleCable(session, payload.op, payload.a, payload.b)
	elseif payload.kind == "button" then
		if payload.routerId ~= "r1" then return fail(session, "Router tidak ditemukan") end
		ok, output, error = handleButton(service, session, payload.event)
	elseif payload.kind == "phone" then
		if payload.upstreamId ~= "phone1" or payload.op ~= "tether" then return fail(session, "HP tidak ditemukan") end
		session.world.events["tether:phone1"] = not session.world.events["tether:phone1"]
		ok, output, error = true, if session.world.events["tether:phone1"] then "Tethering aktif" else "Tethering mati", nil
	elseif payload.kind == "portQuiz" then
		if payload.role ~= "internet" and payload.role ~= "lan" then return fail(session, "Peran port tidak valid") end
		session.world.events.portQuiz = true
		ok, output, error = true, "Jawaban port diterima", nil
	elseif payload.kind == "hint" then
		if session.mode ~= "learn" then return fail(session, "Petunjuk hanya tersedia pada mode Belajar") end
		if type(payload.objectiveId) ~= "string" or #payload.objectiveId > 80 or type(payload.tier) ~= "number" or payload.tier % 1 ~= 0 or payload.tier < 1 or payload.tier > 3 then
			return fail(session, "Permintaan petunjuk tidak valid")
		end
		session.hintsUsed += 1
		ok, output, error = true, `Petunjuk tingkat {payload.tier} untuk {payload.objectiveId}`, nil
	else
		return fail(session, "Jenis aksi tidak dikenal")
	end
	if not ok then
		session.errors += 1
	end
	output = addLearnDiagnostic(session, output)
	error = addLearnDiagnostic(session, error)
	World.refresh(session.world, service.now())
	return { ok = ok, output = output, error = error, view = service:view(userId) }
end

return SessionActions
