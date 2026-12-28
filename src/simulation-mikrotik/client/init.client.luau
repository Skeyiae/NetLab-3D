--!strict
local Toast = require(script.Controllers.Toast)
local SeatController = require(script.Controllers.SeatController)
local DesktopController = require(script.Controllers.DesktopController)
local GuideController = require(script.Controllers.GuideController)

Toast.start()
DesktopController.bind(SeatController, GuideController)
GuideController.bind(SeatController, DesktopController)
SeatController.bind(DesktopController, GuideController)
DesktopController.start()
GuideController.start()
SeatController.start()
print("[NetLab] client started")
