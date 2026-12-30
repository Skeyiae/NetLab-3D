# Run from the repository root: .\src\simulation-mikrotik\tests\startup_regression_test.ps1
$ErrorActionPreference = "Stop"

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..\..")).Path
$script:passed = 0

function Read-LuauSource([string] $relativePath) {
	$path = Join-Path $repoRoot $relativePath
	$bytes = [System.IO.File]::ReadAllBytes($path)
	if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
		throw "$relativePath begins with UTF-8 BOM (U+FEFF); Roblox cannot parse the mapped startup script."
	}
	$encoding = [System.Text.UTF8Encoding]::new($false, $true)
	return $encoding.GetString($bytes)
}

function Assert-Contains([string] $source, [string] $expected, [string] $description) {
	if (-not $source.Contains($expected)) {
		throw "FAIL: $description (missing '$expected')"
	}
	$script:passed++
	Write-Host "PASS: $description"
}

function Assert-StartsWith([string] $source, [string] $expected, [string] $description) {
	if (-not $source.StartsWith($expected, [System.StringComparison]::Ordinal)) {
		throw "FAIL: $description"
	}
	$script:passed++
	Write-Host "PASS: $description"
}

function Assert-Ordered([string] $source, [string] $first, [string] $second, [string] $description) {
	$firstIndex = $source.IndexOf($first, [System.StringComparison]::Ordinal)
	$secondIndex = $source.IndexOf($second, [System.StringComparison]::Ordinal)
	if ($firstIndex -lt 0 -or $secondIndex -lt 0 -or $firstIndex -ge $secondIndex) {
		throw "FAIL: $description"
	}
	$script:passed++
	Write-Host "PASS: $description"
}

$sourceRoot = Join-Path $repoRoot "src\simulation-mikrotik"
$luauFiles = Get-ChildItem $sourceRoot -Recurse -File -Filter "*.luau"
foreach ($file in $luauFiles) {
	$bytes = [System.IO.File]::ReadAllBytes($file.FullName)
	if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
		$relativePath = $file.FullName.Substring($repoRoot.Length + 1)
		throw "$relativePath begins with UTF-8 BOM (U+FEFF); Roblox cannot parse the mapped Luau source."
	}
}
$script:passed++
Write-Host "PASS: all mapped Luau files are UTF-8 without BOM"

$server = Read-LuauSource "src\simulation-mikrotik\server\init.server.luau"
$client = Read-LuauSource "src\simulation-mikrotik\client\init.client.luau"
$runtime = Read-LuauSource "src\simulation-mikrotik\server\Studio\StudioRuntime.luau"
$classroom = Read-LuauSource "src\simulation-mikrotik\server\Studio\Classroom.luau"
$seatService = Read-LuauSource "src\simulation-mikrotik\server\Services\SeatService.luau"
$seatPrompts = Read-LuauSource "src\simulation-mikrotik\server\Studio\SeatPrompts.luau"
$seatController = Read-LuauSource "src\simulation-mikrotik\client\Controllers\SeatController.luau"
$desktopController = Read-LuauSource "src\simulation-mikrotik\client\Controllers\DesktopController.luau"
$rollNumberLogin = Read-LuauSource "src\simulation-mikrotik\client\Controllers\RollNumberLoginController.luau"
$netBridge = Read-LuauSource "src\simulation-mikrotik\client\Net\NetBridge.luau"

Assert-StartsWith $server "--!strict" "server entrypoint is valid UTF-8 and starts with strict mode"
Assert-StartsWith $client "--!strict" "client entrypoint is valid UTF-8 and starts with strict mode"
Assert-Ordered $server "StudioRuntime.start()" "local SeatService = require" "studio chair setup starts before seat registration"
Assert-Contains $runtime "Classroom.build()" "startup builds the classroom chairs"
Assert-Contains $runtime "SeatPrompts.start()" "startup connects replicated chair prompts"
Assert-Contains $classroom 'root:FindFirstChild("Kelas1")' "existing classroom is discovered by its Kelas1 container"
Assert-Contains $classroom 'class:FindFirstChild("Kursi1")' "existing chairs are discovered by their Kursi1 container"
Assert-Contains $classroom 'descendant.Name == "Kursi" and findChairMesh(descendant)' "chair models require their Kursi mesh"
Assert-Contains $classroom 'Instance.new("Seat")' "existing chair models receive a physical Seat"
Assert-Contains $classroom 'chairSeat:SetAttribute("SeatNumber", number)' "generated seats receive the attribute required by server registration"
Assert-Contains $classroom 'Instance.new("ProximityPrompt")' "existing chair seats receive a ProximityPrompt"
Assert-Contains $seatService 'local MAX_SEAT_NUMBER = 42' "seat service supports the 42 existing chair models"
Assert-Contains $seatPrompts 'prompt.Triggered:Connect(function(player: Player)' "chair prompts invoke the server sitting flow"
Assert-Contains $seatPrompts 'changedRemote:FireClient(player, payload)' "sitting state is replicated to the seated player"
Assert-Ordered $seatPrompts 'seat:Sit(humanoid)' 'fire(player, { seated = true, seatNumber = seatNumber })' "server validates and seats before notifying the client"
Assert-Contains $seatPrompts 'release(player, true, true)' "standing releases server occupancy and moves the player to the stand point"
Assert-Contains $seatPrompts 'seat.Occupant.Sit = false' "standing clears the server humanoid seat state"
Assert-Contains $seatController 'changed.OnClientEvent:Connect(function(payload: any)' "client receives replicated sitting state"
Assert-Contains $seatController 'seat:Sit(humanoid)' "client creates its authoritative seat weld for the sitting animation"
Assert-Contains $seatController 'humanoid.Sit = false' "client releases the local seat when the server reports standing"
Assert-Contains $seatController 'onSeated(payload.seatNumber)' "client switches to seated mode from the server event"
Assert-Contains $seatController 'onStanding()' "client exits seated mode from the server event"
Assert-Ordered $desktopController 'buildDesktop()' 'RollNumberLoginController.open(screenGui, desktopRoot' "sitting builds the desktop behind the roll-number login"
Assert-Ordered $rollNumberLogin 'desktopRoot.Visible = false' 'submit(function()' "desktop stays hidden until the server accepts a roll number"
Assert-Ordered $rollNumberLogin 'submit(function()' 'desktopRoot.Visible = true' "desktop opens only after the server accepts the roll number"
Assert-Contains $rollNumberLogin 'desktopRoot.Visible = true' "accepted login reveals the desktop"
Assert-Contains $desktopController 'RollNumberLoginController.close()' "standing closes the roll-number login UI"
Assert-Contains $rollNumberLogin 'NetBridge.setRollNumber(number)' "login submits the selected number through the existing server remote"
Assert-Contains $rollNumberLogin 'Bukan produk resmi MikroTik.' "login shows the independent simulation disclaimer"
Assert-Contains $rollNumberLogin 'addKey(keypad, "Digit0"' "login provides a numeric keypad"
Assert-Contains $rollNumberLogin 'Size = UDim2.new(0.32, 0, 0, 44)' "keypad controls meet the minimum touch target"
Assert-Contains $netBridge 'remote("SetRollNumber")' "network bridge uses the existing SetRollNumber remote"
if ($rollNumberLogin.Contains("TextBox")) {
	throw "FAIL: roll-number login must not provide free-text input."
}
$script:passed++
Write-Host "PASS: roll-number login does not provide free-text input"

$project = Get-Content -Raw (Join-Path $repoRoot "default.project.json") | ConvertFrom-Json
$serverMapping = $project.tree.ServerScriptService.SimulationMikrotik.PSObject.Properties["`$path"].Value
$clientMapping = $project.tree.StarterPlayer.StarterPlayerScripts.SimulationMikrotik.PSObject.Properties["`$path"].Value
if ($serverMapping -ne "src/simulation-mikrotik/server" -or $clientMapping -ne "src/simulation-mikrotik/client") {
	throw "FAIL: default Rojo project no longer maps the tested server and client entrypoints."
}
$script:passed++
Write-Host "PASS: default Rojo project maps the tested server and client entrypoints"

$devProject = Get-Content -Raw (Join-Path $repoRoot "src\simulation-mikrotik\dev.project.json") | ConvertFrom-Json
$devServerMapping = $devProject.tree.ServerScriptService.SimulationMikrotik.PSObject.Properties["`$path"].Value
$devClientMapping = $devProject.tree.StarterPlayer.StarterPlayerScripts.SimulationMikrotik.PSObject.Properties["`$path"].Value
if ($devServerMapping -ne "server" -or $devClientMapping -ne "client") {
	throw "FAIL: developer Rojo project no longer maps the tested server and client entrypoints."
}
$script:passed++
Write-Host "PASS: developer Rojo project maps the tested server and client entrypoints"

Write-Host "startup regression checks: $script:passed passed, 0 failed"
