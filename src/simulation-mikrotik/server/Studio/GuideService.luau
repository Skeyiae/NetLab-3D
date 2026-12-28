--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuideContent = require(script.Parent.GuideContent)

local GuideService = {}
local lastRequest: { [number]: number } = {}
local tabs = { "Tugas", "Materi", "Langkah", "Perintah", "Istilah" }

local function getRemotes(): Folder
	local root = ReplicatedStorage:FindFirstChild("SimulationMikrotik")
	if not root then
		root = Instance.new("Folder")
		root.Name = "SimulationMikrotik"
		root.Parent = ReplicatedStorage
	end
	local remotes = root:FindFirstChild("Remotes")
	if not remotes then
		remotes = Instance.new("Folder")
		remotes.Name = "Remotes"
		remotes.Parent = root
	end
	return remotes :: Folder
end

local function takeRate(player: Player): boolean
	local now = os.clock()
	if now - (lastRequest[player.UserId] or 0) < 0.2 then
		return false
	end
	lastRequest[player.UserId] = now
	return true
end

function GuideService.start(): ()
	local remotes = getRemotes()
	local found = remotes:FindFirstChild("GetGuidePage")
	if not found then
		found = Instance.new("RemoteFunction")
		found.Name = "GetGuidePage"
		found.Parent = remotes
	end
	local remote = found :: RemoteFunction
	if remote.OnServerInvoke == nil then
		remote.OnServerInvoke = function(player: Player, levelId: any, page: any): { [string]: any }
			if not takeRate(player) then
				return { ok = false, error = "Terlalu banyak permintaan" }
			end
			local ok, result = pcall(function(): { [string]: any }
				if typeof(levelId) ~= "string" or #levelId > 12 or typeof(page) ~= "number" then
					return { ok = false, error = "Permintaan halaman tidak valid" }
				end
				if page % 1 ~= 0 or page < 1 or page > 5 then
					return { ok = false, error = "Nomor halaman tidak valid" }
				end
				if player:GetAttribute("SimMode") ~= nil and player:GetAttribute("SimMode") ~= "learn" then
					return { ok = false, error = "Buku panduan hanya tersedia di mode Belajar" }
				end
				local text = GuideContent.get(levelId, page)
				if not text then
					return { ok = false, error = "Level tidak ditemukan" }
				end
				return { ok = true, levelId = levelId, tab = tabs[page], text = text, page = page, totalPages = 5 }
			end)
			if not ok then
				warn("[NetLab] GetGuidePage handler failed")
				return { ok = false, error = "Terjadi kesalahan" }
			end
			return result
		end
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		lastRequest[player.UserId] = nil
	end)
end

return GuideService
