--!strict

local ClassService = {}
ClassService.__index = ClassService

function ClassService.new(sessionService: any): any
	return setmetatable({ sessions = sessionService }, ClassService)
end

function ClassService.setMode(self: any, player: any, mode: string): any
	return self.sessions:setMode(player, mode)
end

function ClassService.setModeForPlayers(self: any, players: { any }, mode: string): { any }
	local results: { any } = {}
	for _, player in players do
		local modeResult = self.setMode(self, player, mode)
		table.insert(results, modeResult)
	end
	return results
end

return ClassService
