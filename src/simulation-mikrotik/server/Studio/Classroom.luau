--!strict
local Classroom = {}

local COLORS = {
	wall = Color3.fromRGB(224, 233, 241),
	floor = Color3.fromRGB(54, 95, 137),
	desk = Color3.fromRGB(64, 52, 46),
	metal = Color3.fromRGB(76, 86, 101),
	seat = Color3.fromRGB(39, 83, 128),
	monitor = Color3.fromRGB(22, 29, 38),
	green = Color3.fromRGB(56, 210, 124),
}

local function makePart(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material, anchored: boolean?): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cf
	part.Color = color
	part.Material = material
	part.Anchored = anchored ~= false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local function surfaceText(part: BasePart, text: string, color: Color3, background: Color3)
	local surface = Instance.new("SurfaceGui")
	surface.Name = "Display"
	surface.Face = Enum.NormalId.Front
	surface.PixelsPerStud = 80
	surface.LightInfluence = 0
	surface.Parent = part
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = background
	label.TextColor3 = color
	label.Text = text
	label.TextScaled = true
	label.Font = Enum.Font.BuilderSansBold
	label.Parent = surface
	return surface
end

local function buildWorkstation(folder: Instance, number: number, x: number, z: number)
	local model = Instance.new("Model")
	model.Name = string.format("Workstation_%02d", number)
	model:SetAttribute("SeatNumber", number)
	model.Parent = folder
	local deskTop = makePart(model, "Desk", Vector3.new(6.2, 0.45, 3.3), CFrame.new(x, 3.2, z), COLORS.desk, Enum.Material.WoodPlanks)
	deskTop:SetAttribute("SeatNumber", number)
	makePart(model, "MonitorStand", Vector3.new(0.85, 0.72, 0.75), CFrame.new(x, 3.78, z - 0.88), COLORS.metal, Enum.Material.Metal)
	local monitor = makePart(model, "Monitor", Vector3.new(3.55, 2.35, 0.28), CFrame.new(x, 5.1, z - 0.9), COLORS.monitor, Enum.Material.SmoothPlastic)
	surfaceText(monitor, string.format("PC-%02d\nNETLAB", number), Color3.fromRGB(230, 241, 255), Color3.fromRGB(24, 43, 68))
	makePart(model, "Keyboard", Vector3.new(2.25, 0.14, 0.78), CFrame.new(x - 0.45, 3.5, z + 0.45), Color3.fromRGB(34, 40, 49), Enum.Material.SmoothPlastic)
	makePart(model, "Mouse", Vector3.new(0.46, 0.18, 0.7), CFrame.new(x + 1.55, 3.53, z + 0.5), Color3.fromRGB(36, 43, 52), Enum.Material.SmoothPlastic)
	local router = makePart(model, "RouterMini", Vector3.new(1.1, 0.3, 0.85), CFrame.new(x - 2.05, 3.57, z + 0.8), Color3.fromRGB(36, 43, 51), Enum.Material.Metal)
	makePart(model, "RouterLED", Vector3.new(0.12, 0.09, 0.07), CFrame.new(router.Position + Vector3.new(0.28, 0.17, -0.43)), COLORS.green, Enum.Material.Neon)
	local switch = makePart(model, "SwitchMini", Vector3.new(0.9, 0.22, 0.58), CFrame.new(x - 2.15, 3.47, z + 1.35), Color3.fromRGB(65, 77, 91), Enum.Material.Metal)
	makePart(model, "SwitchLED", Vector3.new(0.1, 0.07, 0.06), CFrame.new(switch.Position + Vector3.new(0.24, 0.12, -0.31)), COLORS.green, Enum.Material.Neon)
	local seatPosition = Vector3.new(x, 1.35, z + 3.5)
	local seat = Instance.new("Seat")
	seat.Name = "Chair"
	seat.Size = Vector3.new(2.2, 0.5, 2.1)
	seat.CFrame = CFrame.lookAt(seatPosition, seatPosition + Vector3.new(0, 0, -1))
	seat.Color = COLORS.seat
	seat.Material = Enum.Material.SmoothPlastic
	seat.Anchored = true
	seat.CanTouch = false
	seat:SetAttribute("SeatNumber", number)
	seat.Parent = model
	makePart(model, "ChairBack", Vector3.new(2.15, 2.05, 0.35), CFrame.new(x, 2.55, z + 4.4), COLORS.seat, Enum.Material.SmoothPlastic)
	local cameraPosition = Vector3.new(x, 3.65, z + 2.3)
	local cameraPoint = makePart(model, "CameraPoint", Vector3.new(0.2, 0.2, 0.2), CFrame.lookAt(cameraPosition, monitor.Position), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic)
	cameraPoint.Transparency = 1
	cameraPoint.CanCollide = false
	cameraPoint.CanTouch = false
	cameraPoint.CanQuery = false
	local standPoint = makePart(model, "StandPoint", Vector3.new(0.4, 0.2, 0.4), CFrame.new(x + 1.8, 0.2, z + 3.4), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic)
	standPoint.Transparency = 1
	standPoint.CanCollide = false
	standPoint.CanTouch = false
	standPoint.CanQuery = false
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "SitPrompt"
	prompt.ActionText = "Duduk"
	prompt.ObjectText = string.format("Kursi %02d", number)
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 8
	prompt.RequiresLineOfSight = false
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.Parent = seat
	return seat, prompt
end

local function buildRoom(root: Folder)
	makePart(root, "Floor", Vector3.new(78, 1, 62), CFrame.new(0, -0.5, 8), COLORS.floor, Enum.Material.SmoothPlastic)
	makePart(root, "FrontWall", Vector3.new(78, 14, 1), CFrame.new(0, 6.5, -23), COLORS.wall, Enum.Material.SmoothPlastic)
	makePart(root, "BackWall", Vector3.new(78, 14, 1), CFrame.new(0, 6.5, 39), COLORS.wall, Enum.Material.SmoothPlastic)
	makePart(root, "LeftWall", Vector3.new(1, 14, 62), CFrame.new(-39, 6.5, 8), COLORS.wall, Enum.Material.SmoothPlastic)
	makePart(root, "RightWall", Vector3.new(1, 14, 62), CFrame.new(39, 6.5, 8), COLORS.wall, Enum.Material.SmoothPlastic)
	makePart(root, "Ceiling", Vector3.new(78, 1, 62), CFrame.new(0, 14, 8), Color3.fromRGB(241, 245, 249), Enum.Material.SmoothPlastic)
	local board = makePart(root, "Whiteboard", Vector3.new(24, 5.5, 0.35), CFrame.new(0, 7, -22.3), Color3.fromRGB(235, 241, 244), Enum.Material.SmoothPlastic)
	surfaceText(board, "LAB KOMPUTER  •  NETLAB QUEST", Color3.fromRGB(36, 62, 82), Color3.fromRGB(235, 241, 244))
	local teacher = Instance.new("Model")
	teacher.Name = "TeacherDesk"
	teacher.Parent = root
	makePart(teacher, "Desk", Vector3.new(8, 3, 3), CFrame.new(0, 1.5, -15), COLORS.desk, Enum.Material.WoodPlanks)
	makePart(teacher, "Chair", Vector3.new(2.2, 0.5, 2), CFrame.new(0, 0.3, -11.5), COLORS.seat, Enum.Material.SmoothPlastic)
	makePart(root, "DoorPanel", Vector3.new(5, 9, 0.35), CFrame.new(32, 4.5, 38.35), Color3.fromRGB(117, 145, 165), Enum.Material.Wood)
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "ClassSpawn"
	spawn.Size = Vector3.new(4, 0.35, 4)
	spawn.CFrame = CFrame.new(35, 0.2, 34.5)
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Enabled = true
	spawn.Transparency = 0.25
	spawn.Color = Color3.fromRGB(72, 139, 201)
	spawn.Parent = root
	local lightPart = makePart(root, "CeilingLight", Vector3.new(6, 0.18, 2), CFrame.new(0, 13.35, 5), Color3.fromRGB(255, 250, 225), Enum.Material.Neon)
	local light = Instance.new("SurfaceLight")
	light.Brightness = 1.2
	light.Range = 30
	light.Angle = 150
	light.Face = Enum.NormalId.Bottom
	light.Parent = lightPart
end

function Classroom.build(): Folder
	local previous = workspace:FindFirstChild("NetLabClassroom")
	if previous then
		previous:Destroy()
	end
	local root = Instance.new("Folder")
	root.Name = "NetLabClassroom"
	root.Parent = workspace
	buildRoom(root)
	local workstations = Instance.new("Folder")
	workstations.Name = "Workstations"
	workstations.Parent = root
	for row = 0, 4 do
		for col = 0, 3 do
			local leftNumber = row * 8 + col + 1
			buildWorkstation(workstations, leftNumber, -29 + col * 7, -8 + row * 9)
			local rightNumber = row * 8 + col + 5
			buildWorkstation(workstations, rightNumber, 8 + col * 7, -8 + row * 9)
		end
	end
	return root
end

return Classroom
