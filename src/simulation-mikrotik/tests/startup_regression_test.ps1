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

function Get-ThemeColor([string] $source, [string] $name) {
	$pattern = [regex]::Escape($name) + '\s*=\s*Color3\.fromRGB\((\d+),\s*(\d+),\s*(\d+)\)'
	$match = [regex]::Match($source, $pattern)
	if (-not $match.Success) {
		throw "FAIL: Theme color $name must use explicit RGB values."
	}
	return @([int] $match.Groups[1].Value, [int] $match.Groups[2].Value, [int] $match.Groups[3].Value)
}

function Get-RelativeLuminance([int[]] $rgb) {
	$channels = @($rgb | ForEach-Object {
		$channel = $_ / 255.0
		if ($channel -le 0.04045) { $channel / 12.92 }
		else { [Math]::Pow(($channel + 0.055) / 1.055, 2.4) }
	})
	return 0.2126 * $channels[0] + 0.7152 * $channels[1] + 0.0722 * $channels[2]
}

function Get-ContrastRatio([int[]] $first, [int[]] $second) {
	$firstLuminance = Get-RelativeLuminance -rgb $first
	$secondLuminance = Get-RelativeLuminance -rgb $second
	$lighter = [Math]::Max($firstLuminance, $secondLuminance)
	$darker = [Math]::Min($firstLuminance, $secondLuminance)
	return ($lighter + 0.05) / ($darker + 0.05)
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
$desktopShell = Read-LuauSource "src\simulation-mikrotik\client\Controllers\DesktopShell.luau"
$uiKit = Read-LuauSource "src\simulation-mikrotik\client\UI\UIKit.luau"
$theme = Read-LuauSource "src\simulation-mikrotik\client\UI\Theme.luau"
$iconAssets = Read-LuauSource "src\simulation-mikrotik\client\UI\NetBoxIconAssets.luau"
$browserApp = Read-LuauSource "src\simulation-mikrotik\client\Controllers\Apps\BrowserApp.luau"
$cmdApp = Read-LuauSource "src\simulation-mikrotik\client\Controllers\Apps\CmdApp.luau"
$settingsApp = Read-LuauSource "src\simulation-mikrotik\client\Controllers\Apps\SettingsApp.luau"
$terminalApp = Read-LuauSource "src\simulation-mikrotik\client\Controllers\Apps\TerminalApp.luau"
$netBoxApp = Read-LuauSource "src\simulation-mikrotik\client\Controllers\Apps\NetBoxApp.luau"
$netBoxIcons = Read-LuauSource "src\simulation-mikrotik\client\Controllers\Apps\NetBoxIcons.luau"
$netBoxLogin = Read-LuauSource "src\simulation-mikrotik\client\Controllers\Apps\NetBoxLogin.luau"
$netBoxPages = Read-LuauSource "src\simulation-mikrotik\client\Controllers\Apps\NetBoxPages.luau"
$netBoxTerminal = Read-LuauSource "src\simulation-mikrotik\client\Controllers\Apps\NetBoxTerminal.luau"
$netBoxUi = Read-LuauSource "src\simulation-mikrotik\client\Controllers\Apps\NetBoxUi.luau"
$rollNumberLogin = Read-LuauSource "src\simulation-mikrotik\client\Controllers\RollNumberLoginController.luau"
$netBridge = Read-LuauSource "src\simulation-mikrotik\client\Net\NetBridge.luau"

$themeText = Get-ThemeColor -source $theme -name "Text"
$themePrimary = Get-ThemeColor -source $theme -name "Primary"
$themeDanger = Get-ThemeColor -source $theme -name "Danger"
foreach ($surface in @(@("Primary", $themePrimary), @("Danger", $themeDanger))) {
	$surfaceName = $surface[0]
	$surfaceColor = [int[]] $surface[1]
	$contrast = Get-ContrastRatio -first $themeText -second $surfaceColor
	if ($contrast -lt 4.5) {
		throw "FAIL: Theme.Text on Theme.$surfaceName is only $([Math]::Round($contrast, 2)):1; expected at least 4.5:1."
	}
	$script:passed++
	Write-Host ("PASS: Theme.Text on Theme.{0} meets 4.5:1 contrast ({1:N2}:1)" -f $surfaceName, $contrast)
}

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
Assert-Ordered $desktopController 'buildDesktop()' 'RollNumberLoginController.open(screenGui, shell.root' "sitting builds the desktop behind the roll-number login"
Assert-Ordered $rollNumberLogin 'desktopRoot.Visible = false' 'submit(function()' "desktop stays hidden until the server accepts a roll number"
Assert-Ordered $rollNumberLogin 'submit(function()' 'desktopRoot.Visible = true' "desktop opens only after the server accepts the roll number"
Assert-Contains $rollNumberLogin 'desktopRoot.Visible = true' "accepted login reveals the desktop"
Assert-Contains $desktopController 'RollNumberLoginController.close()' "standing closes the roll-number login UI"
Assert-Contains $desktopController 'StarterGui:SetCore("TopbarEnabled", enabled)' "computer UI toggles the Roblox topbar through StarterGui"
Assert-Contains $desktopController 'createdGui.Destroying:Connect(function()' "destroying the computer UI restores the Roblox topbar"
Assert-Contains $desktopController 'player.CharacterRemoving:Connect(function()' "character reset closes the computer UI and restores the Roblox topbar"
Assert-Contains $desktopShell 'Position = UDim2.fromOffset(0, 36)' "desktop controls stay below the disabled topbar capture region"
Assert-Contains $rollNumberLogin 'Position = UDim2.fromOffset(0, 36)' "login controls stay below the disabled topbar capture region"
Assert-Contains $rollNumberLogin 'NetBridge.setRollNumber(number)' "login submits the selected number through the existing server remote"
Assert-Contains $rollNumberLogin 'Bukan produk resmi MikroTik.' "login shows the independent simulation disclaimer"
Assert-Contains $rollNumberLogin 'addKey(keypad, "Digit0"' "login provides a numeric keypad"
Assert-Contains $rollNumberLogin 'Size = UDim2.new(0.32, 0, 0, 44)' "keypad controls meet the minimum touch target"
Assert-Contains $netBridge 'remote("SetRollNumber")' "network bridge uses the existing SetRollNumber remote"
Assert-Contains $desktopShell 'Position = UDim2.new(0.5, 0, 1, -8)' "desktop taskbar is centered at the bottom edge"
Assert-Contains $desktopShell 'AnchorPoint = Vector2.new(0.5, 1)' "desktop taskbar anchors from its bottom center"
Assert-Contains $desktopShell 'Position = UDim2.new(0.02, 0, 0, headerHeight + 8)' "desktop app icons stay on the left side"
Assert-Contains $desktopShell 'local compactWide = compact and viewport.X >= 600' "desktop separates wide mobile layouts from narrow compact layouts"
Assert-Contains $desktopShell 'grid.FillDirectionMaxCells = if compactWide then 3 else if compact then 2 else 1' "desktop launcher fits five existing icons into two rows on wide phones"
Assert-Contains $desktopShell 'local compact = viewport.X < 700 or viewport.Y < 500' "desktop recognizes small mobile viewports"
Assert-Contains $desktopShell 'TextSize = 14' "desktop app labels meet the minimum readable text size"
Assert-Contains $desktopShell 'Size = UDim2.new(if compact then 0.96 else 0.68, 0, 0, 60)' "taskbar fits narrow mobile viewports"
Assert-Contains $desktopShell 'LAB' "taskbar retains its ready status"
Assert-Contains $desktopController 'shell.bookButton.Visible = text == "Mode Belajar"' "Book stays available only in learn mode"
Assert-Contains $desktopController 'DesktopShell.addTaskButton' "opening an app adds its taskbar control"
Assert-Contains $desktopController 'focusWindow(active)' "taskbar controls focus open app windows"
Assert-Contains $desktopController 'DesktopShell.removeTaskButton(currentShell, id)' "closing an app removes its taskbar control"
foreach ($appId in @("terminal", "settings", "cmd", "browser", "netbox")) {
	Assert-Contains $desktopController ('id = "' + $appId + '"') "desktop keeps the $appId app"
}
Assert-Contains $uiKit 'function UIKit.appWindow' "UIKit exposes one shared app window frame"
Assert-Contains $desktopController 'UIKit.appWindow(currentShell.root' "desktop apps use the shared UIKit window frame"
Assert-Contains $uiKit 'Position = if compact then UDim2.new(0.015, 0, 0, 4)' "compact app windows use the available phone height"
Assert-Contains $uiKit 'Size = if compact then UDim2.new(0.97, 0, 1, -8)' "compact app windows fill the available phone height"
Assert-Contains $uiKit 'Size = UDim2.fromOffset(44, 44)' "shared window close control meets the touch target"
Assert-Contains $uiKit 'minSize.MinSize = Vector2.new(280, 220)' "app windows preserve a usable minimum size"
Assert-Contains $uiKit 'constraint.MinSize = Vector2.new(44, 44)' "shared buttons meet the minimum touch target"
Assert-Contains $settingsApp 'Size = UDim2.new(1, 0, 1, -104)' "settings form scrolls above its fixed footer on small screens"
foreach ($appSource in @($browserApp, $cmdApp, $settingsApp, $terminalApp, $netBoxApp)) {
	Assert-Contains $appSource 'UIKit.' "each desktop app uses shared UIKit controls"
}
Assert-Contains $desktopController 'NetBoxApp.render(container, context)' "NetBox receives the active workstation context"
Assert-Contains $netBoxApp 'return viewport.X < 700 or viewport.Y < 500' "NetBox detects compact PC and mobile viewports"
Assert-Contains $netBoxApp '"MobileMenu"' "compact workspace exposes its horizontal menu"
Assert-Contains $netBoxApp 'ScrollingDirection = Enum.ScrollingDirection.X' "compact menu remains reachable by horizontal scrolling"
Assert-Contains $netBoxApp 'Size = if compact then UDim2.fromOffset(132, 48)' "compact menu entries keep touch-sized controls"
Assert-Contains $netBoxPages 'NetBoxTerminal.render(container)' "NetBox workspace routes to the RouterOS terminal view"
Assert-Contains $netBoxIcons 'local image = IMAGE_BY_KIND[kind]' "NetBox menu entries resolve the correct inventory icon"
Assert-Contains $netBoxIcons 'BackgroundColor3 = Theme.Text' "dark inventory icon artwork stays visible on the NetBox sidebar"
Assert-Contains $netBoxIcons 'BackgroundTransparency = 0' "inventory icons use an opaque contrast backing"
Assert-Contains $iconAssets 'NewTerminal = "rbxassetid://104416969403548"' "NetBox Terminal uses the owner-uploaded terminal icon"
Assert-Contains $iconAssets 'IP = "rbxassetid://81305734895947"' "NetBox IP menus use the owner-uploaded IP icon"
Assert-Contains $netBoxIcons 'terminal = NetBoxIconAssets.NewTerminal' "NetBox maps the terminal icon to its existing Terminal menu"
Assert-Contains $netBoxIcons 'addresses = NetBoxIconAssets.IP' "NetBox maps the IP icon to its existing IP menus"
foreach ($netBoxSource in @($netBoxApp, $netBoxIcons, $netBoxLogin, $netBoxPages, $netBoxTerminal, $netBoxUi)) {
	if ($netBoxSource -match 'com\.mikrotik') {
		throw "FAIL: NetBox must not embed the official MikroTik logo."
	}
}
$script:passed++
Write-Host "PASS: NetBox uses original router art and approved inventory icons without an official logo"
Assert-Contains $netBoxLogin '"LoginCompactScroll"' "compact login stacks scrollable connection and neighbor panels"
Assert-Contains $netBoxLogin '"Neighbors"' "NetBox login includes the M1 neighbor list"
Assert-Contains $netBoxLogin 'kind = "login", routerId = "r1", hostId = "pc" .. tostring(context.seatNumber)' "NetBox login uses the active workstation over the existing M1 login action"
Assert-Contains $netBoxPages 'gui("ip address", "add"' "Quick Set writes addresses through an existing M1 GUI action"
Assert-Contains $netBoxPages 'gui("ip route", "add"' "route form uses an existing M1 GUI action"
Assert-Contains $netBoxPages 'gui("ip dns", "set"' "DNS form uses an existing M1 GUI action"
Assert-Contains $netBoxPages 'gui("interface", if enabled then "disable" else "enable"' "interface toggles use existing M1 controls"
Assert-Contains $netBoxTerminal 'local COMMANDS = {' "NetBox terminal offers real RouterOS command chips"
Assert-Contains $netBoxUi 'TextSize = 14' "NetBox tables and fields preserve minimum readable text"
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
