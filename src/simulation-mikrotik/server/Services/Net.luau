--!strict

local Net = {}
Net.__index = Net

local function validString(value: any): boolean
	return type(value) == "string" and #value <= 200
end

local function validParams(params: any): boolean
	if type(params) ~= "table" then
		return false
	end
	local count = 0
	for key, value in params do
		count += 1
		if count > 20 or not validString(key) or not validString(value) then
			return false
		end
	end
	return true
end

local function validAction(payload: any): boolean
	if type(payload) ~= "table" or type(payload.kind) ~= "string" then
		return false
	end
	local kind = payload.kind
	if kind == "cli" then return validString(payload.routerId) and validString(payload.line) end
	if kind == "gui" then return validString(payload.routerId) and validString(payload.menu) and validString(payload.op) and (payload.target == nil or validString(payload.target)) and validParams(payload.params) end
	if kind == "wizard" then return validString(payload.routerId) and (payload.wizard == "dhcp" or payload.wizard == "hotspot") and validParams(payload.params) end
	if kind == "login" then return validString(payload.routerId) and validString(payload.hostId) and (payload.via == "mac" or payload.via == "ip") and validString(payload.user) and validString(payload.password) end
	if kind == "cable" then return (payload.op == "connect" or payload.op == "disconnect") and validString(payload.a) and validString(payload.b) end
	if kind == "button" then return validString(payload.routerId) and (payload.event == "holdReset" or payload.event == "powerOn" or payload.event == "releaseReset" or payload.event == "powerOff") end
	if kind == "host" then return validString(payload.hostId) and (payload.op == "config" or payload.op == "run" or payload.op == "browse" or payload.op == "wifi" or payload.op == "hotspotLogin") and validParams(payload.params) end
	if kind == "phone" then return validString(payload.upstreamId) and payload.op == "tether" end
	if kind == "portQuiz" then return validString(payload.port) and (payload.role == "internet" or payload.role == "lan") end
	if kind == "hint" then return validString(payload.objectiveId) and type(payload.tier) == "number" and payload.tier % 1 == 0 and payload.tier >= 1 and payload.tier <= 3 end
	return false
end

function Net.new(deps: any): any
	return setmetatable({
		now = deps.now or os.clock,
		actionHandler = deps.actionHandler,
		startHandler = deps.startHandler,
		rollHandler = deps.rollHandler,
		remoteFactory = deps.remoteFactory,
		remoteNames = deps.remoteNames or { Action = "Action", StartLevel = "StartLevel", SetRollNumber = "SetRollNumber" },
		warnHandler = deps.warnHandler or function(message: string) print(message) end,
		buckets = {} :: { [string]: { tokens: number, last: number } },
	}, Net)
end

function Net._take(self: any, userId: number, key: string, rate: number, capacity: number): boolean
	local now = self.now()
	local bucketKey = `{userId}:{key}`
	local bucket = self.buckets[bucketKey]
	if not bucket then
		bucket = { tokens = capacity, last = now }
		self.buckets[bucketKey] = bucket
	end
	bucket.tokens = math.min(capacity, bucket.tokens + math.max(0, now - bucket.last) * rate)
	bucket.last = now
	if bucket.tokens < 1 then
		return false
	end
	bucket.tokens -= 1
	return true
end

function Net.handleAction(self: any, player: any, payload: any): any
	if not self:_take(player.UserId, "Action", 10, 20) then
		return { ok = false, error = "Terlalu banyak aksi" }
	end
	if not validAction(payload) then
		return { ok = false, error = "Payload aksi tidak valid" }
	end
	local ok, result = pcall(self.actionHandler, player, payload)
	if not ok then
		self.warnHandler(`Action gagal: {tostring(result)}`)
		return { ok = false, error = "Terjadi kesalahan" }
	end
	return result
end

function Net.handleStart(self: any, player: any, levelId: any, mode: any): any
	if not self:_take(player.UserId, "StartLevel", 1, 1) then
		return { ok = false, error = "Terlalu banyak permintaan level" }
	end
	if not validString(levelId) or not validString(mode) then
		return { ok = false, error = "Permintaan level tidak valid" }
	end
	local ok, result = pcall(self.startHandler, player, levelId, mode)
	if not ok then
		self.warnHandler(`StartLevel gagal: {tostring(result)}`)
		return { ok = false, error = "Terjadi kesalahan" }
	end
	return result
end

function Net.handleRollNumber(self: any, player: any, rollNumber: any): any
	if not self:_take(player.UserId, "SetRollNumber", 1, 1) then
		return { ok = false, error = "Terlalu banyak permintaan nomor absen" }
	end
	if type(rollNumber) ~= "number" or rollNumber % 1 ~= 0 or rollNumber < 1 or rollNumber > 50 then
		return { ok = false, error = "Nomor absen harus bilangan bulat 1 sampai 50" }
	end
	local ok, result = pcall(self.rollHandler, player, rollNumber)
	if not ok then
		self.warnHandler(`SetRollNumber gagal: {tostring(result)}`)
		return { ok = false, error = "Terjadi kesalahan" }
	end
	return result
end

function Net.init(self: any, folder: any)
	local function bind(name: string, handler: (...any) -> any): any
		local remote = folder:FindFirstChild(name)
		if not remote then
			assert(self.remoteFactory, "Remote factory is required")
			local factory = self.remoteFactory :: ((string, string) -> any)?
			assert(factory, "Remote factory is required")
			remote = factory(name, "RemoteFunction")
			remote.Parent = folder
		end
		assert(remote:IsA("RemoteFunction"), `{name} harus RemoteFunction`)
		remote.OnServerInvoke = handler
		return remote
	end
	local action = bind(self.remoteNames.Action, function(player: any, payload: any)
		return self:handleAction(player, payload)
	end)
	local startLevel = bind(self.remoteNames.StartLevel, function(player: any, levelId: any, mode: any)
		return self:handleStart(player, levelId, mode)
	end)
	local setRollNumber = bind(self.remoteNames.SetRollNumber, function(player: any, rollNumber: any)
		return self:handleRollNumber(player, rollNumber)
	end)
	return { Action = action, StartLevel = startLevel, SetRollNumber = setRollNumber }
end

function Net.removePlayer(self: any, userId: number)
	for key in self.buckets do
		if string.sub(key, 1, #tostring(userId) + 1) == tostring(userId) .. ":" then
			self.buckets[key] = nil
		end
	end
end

return Net
