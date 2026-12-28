--!strict
local Classroom = require(script.Parent.Classroom)
local SeatPrompts = require(script.Parent.SeatPrompts)
local GuideService = require(script.Parent.GuideService)

local StudioRuntime = {}

function StudioRuntime.start(): ()
	Classroom.build()
	SeatPrompts.start()
	GuideService.start()
end

return StudioRuntime
