-- AmbientAudioManager.luau
-- Manage ambient/background audio that plays periodically for all players

local AmbientAudioManager = {}

-- Configuration
local AUDIO_CONFIG = {
	-- Add your audio IDs here (rbxassetid://XXXXXX)
	-- Format: {soundId = "rbxassetid://123456", delay = seconds}
	{soundId = "rbxassetid://119527032735966", delay = 30},  -- Plays at 30 seconds
	{soundId = "rbxassetid://119527032735966", delay = 60},  -- Plays at 60 seconds (30s after audio 1)
	{soundId = "rbxassetid://119527032735966", delay = 90},  -- Plays at 90 seconds (30s after audio 2)
	{soundId = "rbxassetid://119527032735966", delay = 120}, -- Plays at 120 seconds (30s after audio 3)
	{soundId = "rbxassetid://119527032735966", delay = 150}, -- Plays at 150 seconds (30s after audio 4)
	-- Loop back to audio 1 after this
}

-- Sound settings
local VOLUME = 0.5 -- Volume (0 to 1)
local ROLLOFF_MIN_DISTANCE = 10 -- How far before sound starts fading
local ROLLOFF_MAX_DISTANCE = 500 -- Maximum hearing distance

-- Internal state
local currentAudioIndex = 1
local audioLoopRunning = false
local soundObject = nil

-- Initialize the audio system
function AmbientAudioManager:Init()
	-- Create a Sound object in Workspace so all players can hear
	soundObject = Instance.new("Sound")
	soundObject.Name = "AmbientAudio"
	soundObject.Volume = VOLUME
	soundObject.Looped = false -- We control looping manually
	soundObject.RollOffMinDistance = ROLLOFF_MIN_DISTANCE
	soundObject.RollOffMaxDistance = ROLLOFF_MAX_DISTANCE
	soundObject.Parent = workspace
	
	print("[AmbientAudioManager] Initialized with", #AUDIO_CONFIG, "audio files")
	
	-- Start the audio loop
	self:StartAudioLoop()
end

-- Start the ambient audio loop
function AmbientAudioManager:StartAudioLoop()
	if audioLoopRunning then
		warn("[AmbientAudioManager] Audio loop already running")
		return
	end
	
	audioLoopRunning = true
	print("[AmbientAudioManager] Starting audio loop...")
	
	-- Spawn a coroutine to manage the audio loop
	task.spawn(function()
		local startTime = tick()
		
		while audioLoopRunning do
			local currentTime = tick() - startTime
			local audioConfig = AUDIO_CONFIG[currentAudioIndex]
			
			-- Check if it's time to play this audio
			if currentTime >= audioConfig.delay then
				self:PlayAudio(currentAudioIndex)
				
				-- Move to next audio
				currentAudioIndex = currentAudioIndex + 1
				
				-- Loop back to first audio if we reached the end
				if currentAudioIndex > #AUDIO_CONFIG then
					currentAudioIndex = 1
					startTime = tick() -- Reset timer
					print("[AmbientAudioManager] Looping back to audio 1")
				end
			end
			
			-- Check every 1 second
			task.wait(1)
		end
	end)
end

-- Play a specific audio by index
function AmbientAudioManager:PlayAudio(index)
	if not soundObject then
		warn("[AmbientAudioManager] Sound object not initialized")
		return
	end
	
	local audioConfig = AUDIO_CONFIG[index]
	if not audioConfig then
		warn("[AmbientAudioManager] Audio index", index, "not found")
		return
	end
	
	-- Update sound ID and play
	soundObject.SoundId = audioConfig.soundId
	soundObject:Play()
	
	print("[AmbientAudioManager] Playing audio", index, "-", audioConfig.soundId, "at", audioConfig.delay, "seconds")
end

-- Stop the audio loop
function AmbientAudioManager:StopAudioLoop()
	audioLoopRunning = false
	
	if soundObject then
		soundObject:Stop()
	end
	
	print("[AmbientAudioManager] Audio loop stopped")
end

-- Change volume
function AmbientAudioManager:SetVolume(volume)
	if soundObject then
		soundObject.Volume = math.clamp(volume, 0, 1)
		print("[AmbientAudioManager] Volume set to:", soundObject.Volume)
	end
end

-- Cleanup
function AmbientAudioManager:Cleanup()
	self:StopAudioLoop()
	
	if soundObject then
		soundObject:Destroy()
		soundObject = nil
	end
	
	print("[AmbientAudioManager] Cleaned up")
end

return AmbientAudioManager
