--!strict
-- Run from src/simulation-mikrotik: luau tests/issue1_test.luau
local SeatService = require("../server/Services/SeatService")
local SessionService = require("../server/Services/SessionService")
local ClassService = require("../server/Services/ClassService")
local Net = require("../server/Services/Net")
local RemoteNames = require("../shared/RemoteNames")
local Network = require("../server/Sim/Network")
local Commands = require("../server/Sim/Commands")
local World = require("../server/Sim/World")

local passed, failed = 0, 0

local function check(name: string, condition: boolean)
	if condition then
		passed += 1
	else
		failed += 1
		print("FAIL: " .. name)
	end
end

local function applyCommand(world: any, routerId: string, line: string)
	local ok, _, error = Commands.apply(world, routerId, line)
	assert(ok, error)
end

local function player(userId: number): any
	local result: any = { UserId = userId, attributes = {} }
	function result:SetAttribute(name: string, value: any)
		self.attributes[name] = value
	end
	function result:GetAttribute(name: string): any
		return self.attributes[name]
	end
	return result
end

local function seatRig(): (any, any)
	local physicalSeat: any = { seatNumber = 12, occupantUserId = nil :: number? }
	local occupantChanged: (() -> ())? = nil
	local connectionCount = 0
	local service = SeatService.new({
		getSeatNumber = function(seat: any): number?
			return seat.seatNumber
		end,
		getOccupantUserId = function(seat: any): number?
			return seat.occupantUserId
		end,
		connectOccupantChanged = function(_seat: any, callback: () -> ()): any
			connectionCount += 1
			occupantChanged = callback
			return { Disconnect = function() end }
		end,
	})
	assert(service:registerSeat(physicalSeat).ok)
	physicalSeat.changed = function()
		if occupantChanged then
			occupantChanged()
		end
	end
	physicalSeat.connectionCount = function()
		return connectionCount
	end
	return service, physicalSeat
end

do
	local seats = seatRig()
	check("first roll number is accepted", seats:setRollNumber(101, 1).ok)
	check("roll numbers are unique per server", not seats:setRollNumber(202, 1).ok)
	check("roll number zero is rejected", not seats:setRollNumber(202, 0).ok)
	check("roll number above fifty is rejected", not seats:setRollNumber(202, 51).ok)
	check("roll number can be changed", seats:setRollNumber(101, 50).ok)
	seats:releasePlayer(101)
	check("leaving frees the roll number", seats:setRollNumber(202, 1).ok)
end

do
	local seats, physicalSeat = seatRig()
	assert(seats:registerSeat(physicalSeat).ok)
	check("seat registration is idempotent", physicalSeat.connectionCount() == 1)
	physicalSeat.occupantUserId = 101
	physicalSeat.changed()
	check("SeatNumber maps to host pcN", seats:getOwnedHostId(101) == "pc12")
	check("the router mapping is server-owned r1", seats:getOwnedRouterId(101) == "r1")
	check("a seated player cannot claim another host", not seats:ownsHost(101, "pc13"))
	physicalSeat.occupantUserId = nil
	physicalSeat.changed()
	check("standing releases computer ownership", seats:getOwnedHostId(101) == nil)

	physicalSeat.occupantUserId = 101
	physicalSeat.changed()
	seats:releasePlayer(101)
	check("player exit releases computer ownership", seats:getOwnedHostId(101) == nil)
end

do
	local seats = SeatService.new({
		getSeatNumber = function(seat: any): number?
			return seat.seatNumber
		end,
		getOccupantUserId = function(seat: any): number?
			return seat.occupantUserId
		end,
	})
	local registeredCount = 0
	for number = 1, 42 do
		local seat: any = { seatNumber = number, occupantUserId = 1000 + number }
		if seats:registerSeat(seat).ok then registeredCount += 1 end
	end
	local outOfRangeSeat: any = { seatNumber = 43, occupantUserId = nil }
	check("all 42 existing chairs register", registeredCount == 42)
	check("the 41st existing chair maps to PC-41", seats:getOwnedHostId(1041) == "pc41")
	check("the 42nd existing chair maps to PC-42", seats:getOwnedHostId(1042) == "pc42")
	check("seat numbers after the 42 existing chairs are rejected", not seats:registerSeat(outOfRangeSeat).ok)
end

do
	local seats = seatRig()
	local murid = player(303)
	local sessions = SessionService.new({ seats = seats })
	sessions:registerPlayer(murid)
	check("new players default to learn mode", murid:GetAttribute("SimMode") == "learn")
end

local function seatedSession(levelId: string, mode: string): (any, any, any, any, (number) -> ())
	local seats, physicalSeat = seatRig()
	local murid = player(101)
	physicalSeat.occupantUserId = murid.UserId
	seats:syncSeat(physicalSeat)
	local now = 100
	local sessions = SessionService.new({ seats = seats, now = function() return now end })
	assert(sessions:start(murid, levelId, mode).ok)
	local world = sessions:getSession(murid.UserId).world
	if levelId == "L3" or levelId == "L4" then
		table.insert(world.cables, { a = "pc12:eth0", b = "r1:ether2_LAN" })
		table.insert(world.cables, { a = "r1:ether1_internet", b = "labgw:ether0" })
	end
	return seats, physicalSeat, murid, sessions, function(value: number) now = value end
end

do
	local _, _, murid, sessions = seatedSession("L3", "practice")
	local result = sessions:handle(murid, {
		kind = "host",
		hostId = "pc12",
		op = "config",
		params = {
			mode = "static",
			ip = "192.200.100.2",
			prefix = "24",
			gateway = "192.200.100.1",
			dns = "43.254.127.186,43.254.127.234",
		},
	})
	check("static host configuration is accepted", result.ok)
	local host = result.view and result.view.hosts.pc12
	check("static PC view carries documented IP and prefix", host ~= nil and host.ip == "192.200.100.2" and host.prefix == 24)
	check("static PC view carries gateway and DNS", host ~= nil and host.gateway == "192.200.100.1" and #host.dns == 2)
	local output = sessions:handle(murid, { kind = "host", hostId = "pc12", op = "run", params = { line = "ipconfig /all" } })
	check("ipconfig reads the same server state", output.ok and string.find(output.output or "", "192.200.100.2", 1, true) ~= nil)
	check("another seat computer is rejected", not sessions:handle(murid, { kind = "host", hostId = "pc13", op = "config", params = { mode = "dhcp" } }).ok)
end

do
	local _, _, murid, sessions = seatedSession("L3", "practice")
	assert(sessions:handle(murid, { kind = "login", routerId = "r1", hostId = "pc12", via = "mac", user = "admin", password = "" }).ok)
	local commands = {
		"/interface set ether1 name=ether1_internet",
		"/interface set ether2 name=ether2_LAN",
		"/ip address add address=192.168.110.139/25 interface=ether1_internet",
		"/ip address add address=192.200.100.1/24 interface=ether2_LAN",
		"/ip dns set servers=192.168.110.129,43.254.127.186,43.254.127.234 allow-remote-requests=yes",
		"/ip route add dst-address=0.0.0.0/0 gateway=192.168.110.129",
	}
	for _, line in commands do
		local commandResult = sessions:handle(murid, { kind = "cli", routerId = "r1", line = line })
		check("L3 RouterOS command accepted: " .. line, commandResult.ok == true)
	end
	local config = sessions:handle(murid, {
		kind = "host",
		hostId = "pc12",
		op = "config",
		params = { mode = "static", ip = "192.200.100.2", prefix = "24", gateway = "192.200.100.1", dns = "43.254.127.186,43.254.127.234" },
	})
	local gatewayPing = sessions:handle(murid, { kind = "host", hostId = "pc12", op = "run", params = { line = "ping 192.200.100.1" } })
	check("static PC can reach its router gateway", config.ok and string.find(gatewayPing.output or "", "Reply from", 1, true) ~= nil)
	local unplugged = sessions:handle(murid, { kind = "cable", op = "disconnect", a = "pc12:eth0", b = "r1:ether2_LAN" })
	local unpluggedPing = sessions:handle(murid, { kind = "host", hostId = "pc12", op = "run", params = { line = "ping 192.200.100.1" } })
	check("cable disconnect blocks a gateway ping", unplugged.ok and string.find(unpluggedPing.output or "", "bytes=32", 1, true) == nil)
	assert(sessions:handle(murid, { kind = "cable", op = "connect", a = "pc12:eth0", b = "r1:ether2_LAN" }).ok)
	assert(sessions:handle(murid, { kind = "cli", routerId = "r1", line = "/interface disable ether2_LAN" }).ok)
	local disabledPing = sessions:handle(murid, { kind = "host", hostId = "pc12", op = "run", params = { line = "ping 192.200.100.1" } })
	check("disabling the router interface blocks a gateway ping", string.find(disabledPing.output or "", "bytes=32", 1, true) == nil)
	assert(sessions:handle(murid, { kind = "cli", routerId = "r1", line = "/interface enable ether2_LAN" }).ok)
	local withoutNat = sessions:handle(murid, { kind = "host", hostId = "pc12", op = "run", params = { line = "ping cari.test" } })
	check("missing NAT prevents a successful DNS and internet ping", withoutNat.ok and string.find(withoutNat.output or "", "Reply from", 1, true) == nil)
	assert(sessions:handle(murid, { kind = "cli", routerId = "r1", line = "/ip firewall nat add chain=srcnat out-interface=ether1_internet action=masquerade" }).ok)
	local withNat = sessions:handle(murid, { kind = "host", hostId = "pc12", op = "run", params = { line = "ping cari.test" } })
	check("DNS and NAT make the documented cari.test target reachable", withNat.ok and string.find(withNat.output or "", "203.0.113.10", 1, true) ~= nil)
	local routerPrint = sessions:handle(murid, { kind = "cli", routerId = "r1", line = "/ip address print" })
	check("terminal print reflects server router state", routerPrint.ok and string.find(routerPrint.output or "", "192.168.110.139/25", 1, true) ~= nil)
end

do
	local _, _, murid, sessions, setTime = seatedSession("L4", "practice")
	assert(sessions:handle(murid, { kind = "login", routerId = "r1", hostId = "pc12", via = "mac", user = "admin", password = "" }).ok)
	local commands = {
		"/ip pool add name=pool-lan ranges=192.200.100.2-192.200.100.254",
		"/ip dhcp-server add name=dhcp1 interface=ether2_LAN address-pool=pool-lan lease-time=10m disabled=no",
		"/ip dhcp-server network add address=192.200.100.0/24 gateway=192.200.100.1 dns-server=192.168.110.129,43.254.127.186",
	}
	for _, line in commands do
		local commandResult = sessions:handle(murid, { kind = "cli", routerId = "r1", line = line })
		check("RouterOS command accepted: " .. line .. " (" .. tostring(commandResult.error) .. ")", commandResult.ok)
	end
	local result = sessions:handle(murid, {
		kind = "host",
		hostId = "pc12",
		op = "config",
		params = { mode = "dhcp" },
	})
	local host = result.view and result.view.hosts.pc12
	check("DHCP lease uses the first address in Materi 05 pool", result.ok == true and host ~= nil and host.ip == "192.200.100.2")
	check("DHCP lease includes gateway, DNS, and prefix", host ~= nil and host.prefix == 24 and host.gateway == "192.200.100.1" and #host.dns == 2)
	local all = sessions:handle(murid, { kind = "host", hostId = "pc12", op = "run", params = { line = "ipconfig /all" } })
	check("ipconfig reports DHCP enabled and lease configuration", all.ok and string.find(all.output or "", "DHCP Enabled", 1, true) ~= nil)
	local lease = sessions:getSession(murid.UserId).world.hosts.pc12.leaseExpiresAt
	check("Materi 05 ten minute DHCP lease is applied", lease == 700)
	setTime(701)
	local renewed = sessions:handle(murid, { kind = "host", hostId = "pc12", op = "run", params = { line = "ipconfig /renew" } })
	check("expired DHCP lease renews for another ten minutes", renewed.ok and sessions:getSession(murid.UserId).world.hosts.pc12.leaseExpiresAt == 1301)
	local dhcpNetwork = sessions:getSession(murid.UserId).world.routers.r1.dhcpNetworks[1]
	dhcpNetwork.gateway = "192.200.100.254"
	dhcpNetwork.dns = { "43.254.127.234" }
	setTime(702)
	local refreshed = sessions:handle(murid, { kind = "host", hostId = "pc12", op = "run", params = { line = "ipconfig /renew" } })
	local refreshedHost = sessions:getSession(murid.UserId).world.hosts.pc12
	check("active DHCP renew refreshes lease expiry and options", refreshed.ok == true and refreshedHost.leaseExpiresAt == 1302 and refreshedHost.gateway == "192.200.100.254" and refreshedHost.dns[1] == "43.254.127.234")
	assert(sessions:handle(murid, { kind = "cli", routerId = "r1", line = "/ip dhcp-server disable dhcp1" }).ok)
	local renew = sessions:handle(murid, { kind = "host", hostId = "pc12", op = "run", params = { line = "ipconfig /renew" } })
	check("disabled DHCP removes gateway and returns APIPA", renew.ok == true and string.find(renew.output or "", "169.254", 1, true) ~= nil and string.find(renew.output or "", "Default Gateway", 1, true) == nil)
	check("commands cannot target a different router", not sessions:handle(murid, { kind = "cli", routerId = "r2", line = "/ip address print" }).ok)
end

do
	local seats, physicalSeat, murid, sessions = seatedSession("L3", "practice")
	check("practice mode is stored on the server player", murid:GetAttribute("SimMode") == "practice")
	check("hint is rejected outside learn mode", not sessions:handle(murid, { kind = "hint", objectiveId = "o1", tier = 1 }).ok)
	local classService = ClassService.new(sessions)
	check("class mode change updates SimMode", classService:setMode(murid, "learn").ok and murid:GetAttribute("SimMode") == "learn")
	check("hint is accepted in learn mode", sessions:handle(murid, { kind = "hint", objectiveId = "o1", tier = 1 }).ok)
	physicalSeat.occupantUserId = nil
	seats:syncSeat(physicalSeat)
	check("actions stop working after standing", not sessions:handle(murid, { kind = "host", hostId = "pc12", op = "run", params = { line = "ipconfig" } }).ok)
end

do
	local _, _, learner, learnSessions = seatedSession("L3", "learn")
	assert(learnSessions:handle(learner, { kind = "login", routerId = "r1", hostId = "pc12", via = "mac", user = "admin", password = "" }).ok)
	local learnError = learnSessions:handle(learner, { kind = "cli", routerId = "r1", line = "/interface set ether9 name=wrong" })
	check("diagnostic guidance is included in learn mode", string.find(learnError.error or "", "Mungkin interface sudah kamu ganti namanya", 1, true) ~= nil)
	local _, _, trainee, practiceSessions = seatedSession("L3", "practice")
	assert(practiceSessions:handle(trainee, { kind = "login", routerId = "r1", hostId = "pc12", via = "mac", user = "admin", password = "" }).ok)
	local practiceError = practiceSessions:handle(trainee, { kind = "cli", routerId = "r1", line = "/interface set ether9 name=wrong" })
	check("diagnostic guidance is hidden outside learn mode", string.find(practiceError.error or "", "Mungkin interface sudah kamu ganti namanya", 1, true) == nil)
end

do
	local world: any = World.new("L3", "pc1")
	local router = world.routers.r1
	local host = world.hosts.pc1
	table.insert(router.addresses, { cidr = "192.168.1.1/24", interface = "ether2" })
	host.ip, host.prefix, host.gateway = "192.168.1.2", 24, "192.168.1.1"
	check("gateway ping fails without an attached cable", not Network.ping(world, "pc1", "192.168.1.1"))
	table.insert(world.cables, { a = "pc1:eth0", b = "r1:ether2" })
	check("gateway ping succeeds over an attached cable", Network.ping(world, "pc1", "192.168.1.1"))
	router.interfaces.ether2.enabled = false
	check("disabled interface blocks gateway ping", not Network.ping(world, "pc1", "192.168.1.1"))
	router.interfaces.ether2.enabled = true
	router.addresses[1].disabled = true
	check("disabled address blocks gateway ping", not Network.ping(world, "pc1", "192.168.1.1"))
end

do
	local l2a: any = World.new("L2A", "pcA")
	local l2b: any = World.new("L2B", "pc1")
	check("L2A includes two hosts and one router", l2a.hosts.pcA ~= nil and l2a.hosts.pcB ~= nil and l2a.routers.r1 ~= nil and l2a.routers.r2 == nil)
	check("L2B includes two hosts and two routers", l2b.hosts.pc1 ~= nil and l2b.hosts.pc2 ~= nil and l2b.routers.r1 ~= nil and l2b.routers.r2 ~= nil)
	table.insert(l2a.routers.r1.addresses, { cidr = "192.168.100.1/24", interface = "ether2" })
	table.insert(l2a.routers.r1.addresses, { cidr = "180.100.100.1/16", interface = "ether3" })
	l2a.hosts.pcA.ip, l2a.hosts.pcA.prefix, l2a.hosts.pcA.gateway = "192.168.100.2", 24, "192.168.100.1"
	l2a.hosts.pcB.ip, l2a.hosts.pcB.prefix, l2a.hosts.pcB.gateway = "180.100.100.2", 16, "180.100.100.1"
	l2a.cables = {
		{ a = "pcA:eth0", b = "r1:ether2" },
		{ a = "pcB:eth0", b = "r1:ether3" },
	}
	check("L2A hosts ping across one router", Network.ping(l2a, "pcA", "180.100.100.2") and Network.ping(l2a, "pcB", "192.168.100.2"))
	local r1, r2 = l2b.routers.r1, l2b.routers.r2
	applyCommand(l2b, "r1", "/interface set ether3 name=uplink-r1")
	applyCommand(l2b, "r2", "/interface set ether3 name=uplink-r2")
	applyCommand(l2b, "r1", "/ip address add address=192.168.1.1/24 interface=ether2")
	applyCommand(l2b, "r1", "/ip address add address=172.16.1.254/24 interface=uplink-r1")
	table.insert(r1.routes, { dst = "10.1.100.0/24", gateway = "172.16.1.253" })
	applyCommand(l2b, "r2", "/ip address add address=10.1.100.1/24 interface=ether2")
	applyCommand(l2b, "r2", "/ip address add address=172.16.1.253/24 interface=uplink-r2")
	table.insert(r2.routes, { dst = "192.168.1.0/24", gateway = "172.16.1.254" })
	r1.interfaces.ether3.name = "uplink-r1-renamed"
	r2.interfaces.ether3.name = "uplink-r2-renamed"
	l2b.hosts.pc1.ip, l2b.hosts.pc1.prefix, l2b.hosts.pc1.gateway = "192.168.1.254", 24, "192.168.1.1"
	l2b.hosts.pc2.ip, l2b.hosts.pc2.prefix, l2b.hosts.pc2.gateway = "10.1.100.254", 24, "10.1.100.1"
	l2b.cables = {
		{ a = "pc1:eth0", b = "r1:ether2" },
		{ a = "r1:ether3", b = "r2:ether3" },
		{ a = "r2:ether2", b = "pc2:eth0" },
	}
	check("routed L2B hosts ping across connected routers", Network.ping(l2b, "pc1", "10.1.100.254"))
	table.remove(l2b.cables, 2)
	check("routed L2B ping fails after inter-router cable removal", not Network.ping(l2b, "pc1", "10.1.100.254"))
end

do
	local _, _, learner, l2aSessions = seatedSession("L2A", "practice")
	local peerHostConfig = l2aSessions:handle(learner, {
		kind = "host",
		hostId = "pcB",
		op = "config",
		params = { mode = "static", ip = "180.100.100.2", prefix = "16", gateway = "180.100.100.1", dns = "1.1.1.1" },
	})
	check("L2A session can configure its peer host", peerHostConfig.ok and l2aSessions:getSession(learner.UserId).world.hosts.pcB.ip == "180.100.100.2")
	check("session cannot configure a host absent from its topology", not l2aSessions:handle(learner, {
		kind = "host", hostId = "pc99", op = "config", params = { mode = "dhcp" },
	}).ok)

	local _, _, l2bLearner, l2bSessions = seatedSession("L2B", "practice")
	local l2bPeerHostConfig = l2bSessions:handle(l2bLearner, {
		kind = "host",
		hostId = "pc2",
		op = "config",
		params = { mode = "static", ip = "10.1.100.254", prefix = "24", gateway = "10.1.100.1", dns = "1.1.1.1" },
	})
	check("L2B session can configure its peer host", l2bPeerHostConfig.ok and l2bSessions:getSession(l2bLearner.UserId).world.hosts.pc2.ip == "10.1.100.254")
	check("router login still requires the occupied host", not l2bSessions:handle(l2bLearner, {
		kind = "login", routerId = "r2", hostId = "pc2", via = "mac", user = "admin", password = "",
	}).ok)
	local loginR2 = l2bSessions:handle(l2bLearner, {
		kind = "login", routerId = "r2", hostId = "pc12", via = "mac", user = "admin", password = "",
	})
	check("L2B session can log in to its second router from the occupied host", loginR2.ok)
	local cliR2 = l2bSessions:handle(l2bLearner, { kind = "cli", routerId = "r2", line = "/system identity set name=router-two" })
	local r2 = l2bSessions:getSession(l2bLearner.UserId).world.routers.r2
	local cliApplied = r2.identity == "router-two"
	local guiR2 = l2bSessions:handle(l2bLearner, {
		kind = "gui", routerId = "r2", menu = "system identity", op = "set", params = { name = "router-two-gui" },
	})
	local wizardR2 = l2bSessions:handle(l2bLearner, {
		kind = "wizard", routerId = "r2", wizard = "dhcp",
		params = { ranges = "10.1.100.10-10.1.100.20", interface = "ether2", gateway = "10.1.100.1", dns = "1.1.1.1" },
	})
	check("L2B session can run CLI commands on its second router", cliR2.ok and cliApplied)
	check("L2B session can use GUI actions on its second router", guiR2.ok and r2.identity == "router-two-gui")
	check("L2B session can use the setup wizard on its second router", wizardR2.ok and #r2.dhcpServers == 1)
	check("session cannot configure a router absent from its topology", not l2bSessions:handle(l2bLearner, {
		kind = "cli", routerId = "r3", line = "/ip address print",
	}).ok)
	local seats = l2bSessions.seats
	seats:releasePlayer(l2bLearner.UserId)
	check("peer router actions still require the player's occupied seat", not l2bSessions:handle(l2bLearner, {
		kind = "cli", routerId = "r2", line = "/ip address print",
	}).ok)
end

do
	local children: { [string]: any } = {}
	local folder: any = { children = children }
	function folder:FindFirstChild(name: string): any
		return self.children[name]
	end
	local existingAction: any = { ClassName = "RemoteFunction" }
	function existingAction:IsA(className: string): boolean return self.ClassName == className end
	local existingSeat: any = { ClassName = "RemoteFunction", OnServerInvoke = "studio-seat-handler" }
	function existingSeat:IsA(className: string): boolean return self.ClassName == className end
	local existingGuide: any = { ClassName = "RemoteFunction", OnServerInvoke = "studio-guide-handler" }
	function existingGuide:IsA(className: string): boolean return self.ClassName == className end
	local existingChanged: any = { ClassName = "RemoteEvent" }
	children.Action = existingAction
	children.StudioSeat = existingSeat
	children.GetGuidePage = existingGuide
	children.StudioSeatChanged = existingChanged
	local created: { string } = {}
	local net = Net.new({
		actionHandler = function(_player: any, _payload: any) return { ok = true } end,
		startHandler = function(_player: any, _level: any, _mode: any) return { ok = true } end,
		rollHandler = function(_player: any, _number: any) return { ok = true } end,
		remoteNames = RemoteNames,
		remoteFactory = function(name: string, className: string): any
			local remote: any = { Name = name, ClassName = className }
			function remote:IsA(expected: string): boolean return self.ClassName == expected end
			children[name] = remote
			table.insert(created, name)
			return remote
		end,
	})
	local bound = net:init(folder)
	check("Net reuses the Studio folder Action instance", bound.Action == existingAction)
	check("Net creates documented StartLevel and SetRollNumber functions", children.StartLevel ~= nil and children.SetRollNumber ~= nil)
	check("Net does not duplicate or rebind Studio seat and guide remotes", existingSeat.OnServerInvoke == "studio-seat-handler" and existingGuide.OnServerInvoke == "studio-guide-handler" and children.StudioSeatChanged == existingChanged)
	check("Net creates no extra Action instance", #created == 2 and created[1] == "StartLevel" and created[2] == "SetRollNumber")
	check("Action handler returns the server action result", bound.Action.OnServerInvoke(player(404), { kind = "hint", objectiveId = "o1", tier = 1 }).ok)
end

do
	local now = 1
	local calls = 0
	local net = Net.new({
		now = function() return now end,
		actionHandler = function(_player: any, _payload: any)
			calls += 1
			return { ok = true }
		end,
	})
	for _ = 1, 20 do
		check("Action burst token accepted", net:handleAction(player(99), { kind = "hint", objectiveId = "o1", tier = 1 }).ok)
	end
	check("Action burst limit rejects call 21", not net:handleAction(player(99), { kind = "hint", objectiveId = "o1", tier = 1 }).ok)
	now += 0.1
	check("Action refills at ten calls per second", net:handleAction(player(99), { kind = "hint", objectiveId = "o1", tier = 1 }).ok)
	check("Action throttle is isolated by UserId", net:handleAction(player(100), { kind = "hint", objectiveId = "o1", tier = 1 }).ok)
	check("unknown Action tags are rejected", not net:handleAction(player(101), { kind = "guide", page = 1 }).ok)
	check("throttle does not call handler after rejection", calls == 22)
end

print(`{passed} passed, {failed} failed`)
if failed > 0 then
	error("issue 1 tests failed")
end
