--!strict

export type Adapter = {
	getSeatNumber: (seat: any) -> number?,
	getOccupantUserId: (seat: any) -> number?,
	connectOccupantChanged: ((seat: any, callback: () -> ()) -> any)?,
}

type SeatState = { seat: any, seatNumber: number, hostId: string, ownerUserId: number? }
type Result = { ok: boolean, error: string?, hostId: string? }

local SeatService = {}
SeatService.__index = SeatService
local MAX_SEAT_NUMBER = 42

function SeatService.new(adapter: any): any
	return setmetatable({
		adapter = adapter,
		seatsByNumber = {} :: { [number]: SeatState },
		stateBySeat = {} :: { [any]: SeatState },
		seatNumberByUserId = {} :: { [number]: number },
		rollNumberByUserId = {} :: { [number]: number },
		rollOwnerByNumber = {} :: { [number]: number },
		suppressedUserIds = {} :: { [number]: boolean },
		departedUserIds = {} :: { [number]: boolean },
		connections = {} :: { any },
	}, SeatService)
end

function SeatService.registerSeat(self: any, seat: any): Result
	local registered = self.stateBySeat[seat]
	if registered then
		self:syncSeat(seat)
		return { ok = true, hostId = registered.hostId }
	end
	local seatNumber = self.adapter.getSeatNumber(seat)
	if type(seatNumber) ~= "number" or seatNumber % 1 ~= 0 or seatNumber < 1 or seatNumber > MAX_SEAT_NUMBER then
		return { ok = false, error = "Nomor kursi harus bilangan bulat 1 sampai 42" }
	end
	local existing = self.seatsByNumber[seatNumber]
	if existing and existing.seat ~= seat then
		return { ok = false, error = "Nomor kursi sudah terdaftar" }
	end
	local state: SeatState = { seat = seat, seatNumber = seatNumber, hostId = `pc{seatNumber}`, ownerUserId = nil }
	self.seatsByNumber[seatNumber] = state
	self.stateBySeat[seat] = state
	local connectOccupantChanged = self.adapter.connectOccupantChanged :: ((any, () -> ()) -> any)?
	if connectOccupantChanged then
		local connection = connectOccupantChanged(seat, function()
			self.syncSeat(self, seat)
		end)
		if connection then
			table.insert(self.connections, connection)
		end
	end
	self:syncSeat(seat)
	return { ok = true, hostId = state.hostId }
end

function SeatService.syncSeat(self: any, seat: any)
	local state = self.stateBySeat[seat]
	if not state then
		return
	end
	local occupantUserId = self.adapter.getOccupantUserId(seat)
	if state.ownerUserId == occupantUserId then
		return
	end
	if state.ownerUserId then
		self.seatNumberByUserId[state.ownerUserId] = nil
	end
	state.ownerUserId = nil
	if not occupantUserId then
		return
	end
	if self.suppressedUserIds[occupantUserId] or self.departedUserIds[occupantUserId] then
		return
	end
	local previousSeatNumber = self.seatNumberByUserId[occupantUserId]
	if previousSeatNumber then
		local previous = self.seatsByNumber[previousSeatNumber]
		if previous then
			previous.ownerUserId = nil
		end
	end
	state.ownerUserId = occupantUserId
	self.seatNumberByUserId[occupantUserId] = state.seatNumber
end

function SeatService.syncAll(self: any)
	for _, state in self.seatsByNumber do
		self:syncSeat(state.seat)
	end
end

function SeatService.setRollNumber(self: any, userId: number, rollNumber: number): Result
	if type(userId) ~= "number" or userId % 1 ~= 0 or userId <= 0 then
		return { ok = false, error = "Pemain tidak valid" }
	end
	if type(rollNumber) ~= "number" or rollNumber % 1 ~= 0 or rollNumber < 1 or rollNumber > 50 then
		return { ok = false, error = "Nomor absen harus bilangan bulat 1 sampai 50" }
	end
	local owner = self.rollOwnerByNumber[rollNumber]
	if owner and owner ~= userId then
		return { ok = false, error = "Nomor absen sudah dipakai" }
	end
	self.departedUserIds[userId] = nil
	self.suppressedUserIds[userId] = nil
	local oldNumber = self.rollNumberByUserId[userId]
	if oldNumber then
		self.rollOwnerByNumber[oldNumber] = nil
	end
	self.rollNumberByUserId[userId] = rollNumber
	self.rollOwnerByNumber[rollNumber] = userId
	return { ok = true }
end

function SeatService.registerPlayer(self: any, userId: number)
	self.departedUserIds[userId] = nil
	self.suppressedUserIds[userId] = nil
end

function SeatService.getRollNumber(self: any, userId: number): number?
	return self.rollNumberByUserId[userId]
end

function SeatService.getSeatNumber(self: any, userId: number): number?
	self:syncAll()
	return self.seatNumberByUserId[userId]
end

function SeatService.getOwnedHostId(self: any, userId: number): string?
	local seatNumber = self:getSeatNumber(userId)
	return if seatNumber then `pc{seatNumber}` else nil
end

function SeatService.getOwnedRouterId(self: any, userId: number): string?
	return if self:getSeatNumber(userId) then "r1" else nil
end

function SeatService.ownsHost(self: any, userId: number, hostId: string): boolean
	return self:getOwnedHostId(userId) == hostId
end

function SeatService.ownsRouter(self: any, userId: number, routerId: string): boolean
	return self:getOwnedRouterId(userId) == routerId
end

function SeatService.releaseSeatForUser(self: any, userId: number)
	local seatNumber = self.seatNumberByUserId[userId]
	if not seatNumber then
		return
	end
	local state = self.seatsByNumber[seatNumber]
	if state and state.ownerUserId == userId then
		state.ownerUserId = nil
	end
	self.seatNumberByUserId[userId] = nil
	self.suppressedUserIds[userId] = true
end

function SeatService.releasePlayer(self: any, userId: number)
	self.departedUserIds[userId] = true
	self:releaseSeatForUser(userId)
	local rollNumber = self.rollNumberByUserId[userId]
	if rollNumber then
		self.rollOwnerByNumber[rollNumber] = nil
		self.rollNumberByUserId[userId] = nil
	end
end

function SeatService.destroy(self: any)
	for _, connection in self.connections do
		local disconnect = connection and connection.Disconnect
		if type(disconnect) == "function" then
			disconnect(connection)
		end
	end
	table.clear(self.connections)
end

return SeatService
