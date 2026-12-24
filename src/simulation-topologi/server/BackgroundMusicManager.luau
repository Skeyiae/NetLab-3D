-- BackgroundMusicManager.luau
-- Manage background music that loops continuously for all players

local BackgroundMusicManager = {}

-- Configuration
local MUSIC_ID = "rbxassetid://92466827977438" -- Background music
local VOLUME = 0.3 -- Volume (0 to 1) - lower for background music
local FADE_TIME = 2 -- Fade in/out time in seconds

-- Internal state
local musicSound = nil
local isMusicPlaying = false

-- Initialize the background music system
function BackgroundMusicManager:Init()
	-- Create a Sound object in Workspace so all players can hear
	musicSound = Instance.new("Sound")
	musicSound.Name = "BackgroundMusic"
	musicSound.SoundId = MUSIC_ID
	musicSound.Volume = 0 -- Start at 0 for fade in
	musicSound.Looped = true -- Loop continuously
	musicSound.RollOffMode = Enum.RollOffMode.Inverse -- Sound fades with distance
	musicSound.RollOffMinDistance = 10
	musicSound.RollOffMaxDistance = 1000 -- Can hear from far away
	musicSound.Parent = workspace
	
	print("[BackgroundMusicManager] Initialized")
	
	-- Auto-start music
	self:Play()
end

-- Play background music with fade in
function BackgroundMusicManager:Play()
	if not musicSound then
		warn("[BackgroundMusicManager] Music sound not initialized")
		return
	end
	
	if isMusicPlaying then
		print("[BackgroundMusicManager] Music already playing")
		return
	end
	
	isMusicPlaying = true
	musicSound:Play()
	
	-- Fade in
	self:FadeIn()
	
	print("[BackgroundMusicManager] Background music started")
end

-- Stop background music with fade out
function BackgroundMusicManager:Stop()
	if not musicSound then
		return
	end
	
	if not isMusicPlaying then
		return
	end
	
	-- Fade out then stop
	self:FadeOut(function()
		musicSound:Stop()
		isMusicPlaying = false
		print("[BackgroundMusicManager] Background music stopped")
	end)
end

-- Fade in effect
function BackgroundMusicManager:FadeIn()
	if not musicSound then return end
	
	local targetVolume = VOLUME
	local startVolume = 0
	local elapsed = 0
	
	musicSound.Volume = startVolume
	
	task.spawn(function()
		while elapsed < FADE_TIME and isMusicPlaying do
			elapsed = elapsed + task.wait()
			local alpha = math.min(elapsed / FADE_TIME, 1)
			musicSound.Volume = startVolume + (targetVolume - startVolume) * alpha
		end
		musicSound.Volume = targetVolume
	end)
end

-- Fade out effect
function BackgroundMusicManager:FadeOut(callback)
	if not musicSound then return end
	
	local startVolume = musicSound.Volume
	local targetVolume = 0
	local elapsed = 0
	
	task.spawn(function()
		while elapsed < FADE_TIME do
			elapsed = elapsed + task.wait()
			local alpha = math.min(elapsed / FADE_TIME, 1)
			musicSound.Volume = startVolume + (targetVolume - startVolume) * alpha
		end
		musicSound.Volume = targetVolume
		
		if callback then
			callback()
		end
	end)
end

-- Change volume (with optional fade)
function BackgroundMusicManager:SetVolume(volume, fade)
	if not musicSound then return end
	
	local newVolume = math.clamp(volume, 0, 1)
	
	if fade then
		-- Smooth volume change
		local startVolume = musicSound.Volume
		local elapsed = 0
		
		task.spawn(function()
			while elapsed < FADE_TIME do
				elapsed = elapsed + task.wait()
				local alpha = math.min(elapsed / FADE_TIME, 1)
				musicSound.Volume = startVolume + (newVolume - startVolume) * alpha
			end
			musicSound.Volume = newVolume
		end)
	else
		-- Instant volume change
		musicSound.Volume = newVolume
	end
	
	print("[BackgroundMusicManager] Volume set to:", newVolume)
end

-- Pause (keeps position)
function BackgroundMusicManager:Pause()
	if musicSound and isMusicPlaying then
		self:FadeOut(function()
			musicSound:Pause()
			isMusicPlaying = false
			print("[BackgroundMusicManager] Music paused")
		end)
	end
end

-- Resume from pause
function BackgroundMusicManager:Resume()
	if musicSound and not isMusicPlaying then
		isMusicPlaying = true
		musicSound:Resume()
		self:FadeIn()
		print("[BackgroundMusicManager] Music resumed")
	end
end

-- Cleanup
function BackgroundMusicManager:Cleanup()
	self:Stop()
	
	if musicSound then
		musicSound:Destroy()
		musicSound = nil
	end
	
	print("[BackgroundMusicManager] Cleaned up")
end

return BackgroundMusicManager
