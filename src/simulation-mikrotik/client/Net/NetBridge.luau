--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NetBridge = {}

type BridgeResult = { ok: boolean, error: string?, output: string?, [string]: any }

local function remote(name: string): Instance?
	local root = ReplicatedStorage:FindFirstChild("SimulationMikrotik")
	local remotes = root and root:FindFirstChild("Remotes")
	return remotes and remotes:FindFirstChild(name)
end

function NetBridge.invokeStudioSeat(payload: { action: string, seatNumber: number? }): BridgeResult
	local found = remote("StudioSeat")
	if not found or not found:IsA("RemoteFunction") then
		return { ok = false, error = "Layanan kursi belum siap" }
	end
	local ok, result = pcall(function()
		return found:InvokeServer(payload)
	end)
	if ok and typeof(result) == "table" then
		return result :: BridgeResult
	end
	return { ok = false, error = "Tidak dapat menghubungi layanan kursi" }
end

function NetBridge.setRollNumber(rollNumber: number): BridgeResult
	local found = remote("SetRollNumber")
	if not found or not found:IsA("RemoteFunction") then
		return { ok = false, error = "Layanan nomor absen belum siap." }
	end
	local ok, result = pcall(function()
		return found:InvokeServer(rollNumber)
	end)
	if ok and typeof(result) == "table" then
		return result :: BridgeResult
	end
	return { ok = false, error = "Tidak dapat menghubungi layanan nomor absen." }
end

function NetBridge.getGuidePage(levelId: string, page: number): BridgeResult
	local found = remote("GetGuidePage")
	if not found or not found:IsA("RemoteFunction") then
		return { ok = false, error = "Buku panduan belum siap" }
	end
	local ok, result = pcall(function()
		return found:InvokeServer(levelId, page)
	end)
	if ok and typeof(result) == "table" then
		return result :: BridgeResult
	end
	return { ok = false, error = "Tidak dapat memuat halaman buku" }
end

function NetBridge.hasAction(): boolean
	local found = remote("Action")
	return found ~= nil and found:IsA("RemoteFunction")
end

function NetBridge.invokeAction(payload: { [string]: any }): BridgeResult
	local found = remote("Action")
	if not found or not found:IsA("RemoteFunction") then
		return { ok = false, error = "Server simulasi (M1-SIM) belum aktif." }
	end
	local ok, result = pcall(function()
		return found:InvokeServer(payload)
	end)
	if ok and typeof(result) == "table" then
		return result :: BridgeResult
	end
	return { ok = false, error = "Server simulasi (M1-SIM) belum aktif." }
end

return NetBridge
