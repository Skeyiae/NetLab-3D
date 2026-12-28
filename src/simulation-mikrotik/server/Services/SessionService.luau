--!strict

local SessionActions = require("./SessionActions")
local World = require("../Sim/World")

local SessionService = {}
SessionService.__index = SessionService

local validModes = { learn = true, practice = true, exam = true, race = true }
local validLevels = { L0 = true, L1 = true, L2A = true, L2B = true, L3 = true, L4 = true, L5 = true, L6 = true, L8 = true, L10 = true, LX = true }

local function result(ok: boolean, output: string?, error: string?, view: any?): any
	return { ok = ok, output = output, error = error, view = view }
end

function SessionService.new(deps: any): any
	return setmetatable({ seats = deps.seats, now = deps.now or os.clock, sessions = {}, modes = {} }, SessionService)
end

function SessionService.registerPlayer(self: any, player: any)
	self:setMode(player, self.modes[player.UserId] or "learn")
end

function SessionService.setMode(self: any, player: any, mode: string): any
	if not validModes[mode] then
		return { ok = false, error = "Mode tidak valid" }
	end
	self.modes[player.UserId] = mode
	local session = self.sessions[player.UserId]
	if session then
		session.mode = mode
	end
	local setAttribute = player.SetAttribute :: ((any, string, any) -> ())?
	if setAttribute then
		setAttribute(player, "SimMode", mode)
	else
		player.attributes = player.attributes or {}
		player.attributes.SimMode = mode
	end
	return { ok = true }
end

function SessionService.start(self: any, player: any, levelId: string, mode: string): any
	if not validLevels[levelId] then
		return result(false, nil, "Level tidak ditemukan", nil)
	end
	if not validModes[mode] then
		return result(false, nil, "Mode tidak valid", nil)
	end
	local userId = player.UserId
	local hostId = self.seats:getOwnedHostId(userId)
	if not hostId then
		return result(false, nil, "Duduk di kursi sebelum memulai level", nil)
	end
	local session = {
		levelId = levelId,
		mode = mode,
		startedAt = self.now(),
		world = World.new(levelId, hostId),
		loggedIn = {} :: { [string]: boolean },
		errors = 0,
		hintsUsed = 0,
		cables = {} :: { { a: string, b: string } },
		reset = { held = false, poweredAt = nil :: number?, heldAtPower = false },
	}
	self.sessions[userId] = session
	self:setMode(player, mode)
	return result(true, "Level dimulai", nil, self:view(userId))
end

function SessionService.stop(self: any, player: any)
	self.sessions[player.UserId] = nil
	self.modes[player.UserId] = nil
	local setAttribute = player.SetAttribute :: ((any, string, any) -> ())?
	if setAttribute then
		setAttribute(player, "SimMode", "learn")
	end
end

function SessionService.getSession(self: any, userId: number): any?
	return self.sessions[userId]
end

function SessionService.view(self: any, userId: number): any?
	local session = self.sessions[userId]
	if not session then
		return nil
	end
	World.refresh(session.world, self.now())
	local hosts = {}
	for hostId, host in session.world.hosts do
		hosts[hostId] = {
			kind = host.kind,
			mode = host.mode,
			ip = host.ip or "",
			prefix = host.prefix,
			gateway = host.gateway or "",
			dns = table.clone(host.dns),
		}
	end
	return {
		levelId = session.levelId,
		mode = session.mode,
		elapsed = math.max(0, self.now() - session.startedAt),
		errors = session.errors,
		hintsUsed = session.hintsUsed,
		objectives = {},
		routers = World.view(session.world),
		hosts = hosts,
		cables = table.clone(session.cables),
		leds = {},
	}
end

function SessionService.handle(self: any, player: any, payload: any): any
	local userId = player.UserId
	if type(payload) ~= "table" or type(payload.kind) ~= "string" then
		return result(false, nil, "Payload aksi tidak valid", nil)
	end
	local hostId = self.seats:getOwnedHostId(userId)
	if not hostId then
		return result(false, nil, "Duduk di kursi untuk memakai komputer", nil)
	end
	local session = self.sessions[userId]
	if not session then
		return result(false, nil, "Mulai level dulu", nil)
	end
	if session.mode == "ended" then
		session.errors += 1
		return result(false, nil, "Sesi sudah berakhir", nil)
	end
	return SessionActions.handle(self, session, payload, hostId, userId)
end

return SessionService
