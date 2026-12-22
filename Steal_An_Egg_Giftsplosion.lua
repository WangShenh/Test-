--[[
	Giftsplosion 2026 - Free UGC Badge Automation
	Game: Steal An Egg (PlaceId: 107778070777162)
	Target Badge: 957768563013093 (Giftsplosion 2026 -> T-Rex Shoulder UGC)
	Credit: @FhriiXPloit on YouTube
]]

local BadgeService = game:GetService("BadgeService")
local CollectionService = game:GetService("CollectionService")
local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local TARGET_PLACE_ID = 107778070777162
if game.PlaceId ~= TARGET_PLACE_ID then
	return
end

local TARGET_BADGE_ID = 957768563013093
local SETTINGS_FILE = "StealAnEgg_Giftsplosion_Settings.json"
local GUI_NAME = "Giftsplosion_StealAnEgg_Hub"

local SPEED_OPTIONS = {
	{ Label = "Safe (280)", Speed = 280 },
	{ Label = "Balanced (380)", Speed = 380 },
	{ Label = "Fast (480)", Speed = 480 },
}

local DEFAULT_CONFIG = {
	AutoJoinRace = true,
	AutoRacePilot = true,
	AutoLeaveAfterFinish = true,
	AntiAfk = true,
	SpeedPreset = "Balanced (380)",
	UiMinimized = false,
}

-- Hot-reload cleanup of any previous instance
if type(_G.__GiftsplosionStealAnEggCleanup) == "function" then
	pcall(_G.__GiftsplosionStealAnEggCleanup)
end

local Config = {}
for key, val in pairs(DEFAULT_CONFIG) do
	Config[key] = val
end

local function GetSpeedForPreset(presetLabel)
	for _, opt in ipairs(SPEED_OPTIONS) do
		if opt.Label == presetLabel then
			return opt.Speed
		end
	end
	return 380
end

local function LoadSettings()
	if type(isfile) ~= "function" or type(readfile) ~= "function" then
		return
	end
	local okExists, exists = pcall(isfile, SETTINGS_FILE)
	if not okExists or not exists then
		return
	end
	local okRead, raw = pcall(readfile, SETTINGS_FILE)
	if not okRead or type(raw) ~= "string" then
		return
	end
	local okDecode, data = pcall(function()
		return HttpService:JSONDecode(raw)
	end)
	if not okDecode or type(data) ~= "table" then
		return
	end
	for key, defaultVal in pairs(DEFAULT_CONFIG) do
		local loadedVal = data[key]
		if type(loadedVal) == type(defaultVal) then
			if key == "SpeedPreset" then
				local valid = false
				for _, opt in ipairs(SPEED_OPTIONS) do
					if opt.Label == loadedVal then
						valid = true
						break
					end
				end
				if valid then
					Config[key] = loadedVal
				end
			else
				Config[key] = loadedVal
			end
		end
	end
end

local function SaveSettings()
	if type(writefile) ~= "function" then
		return
	end
	pcall(function()
		writefile(SETTINGS_FILE, HttpService:JSONEncode(Config))
	end)
end

-- Load settings strictly before UI construction and before any SaveSettings call
LoadSettings()

-- Game modules & direct networking instances
local NetworkingFolder = ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Networking")
local Remotes = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Remotes"))
local Save = require(ReplicatedStorage.Shared:WaitForChild("Save"))
local GiftsplosionData = require(ReplicatedStorage:WaitForChild("Data"):WaitForChild("Giftsplosion"))
local MountRaceData = require(ReplicatedStorage.Data:WaitForChild("MountRace"))
local GiftsplosionFlags = require(ReplicatedStorage.Shared:WaitForChild("Flags"):WaitForChild("GiftsplosionFlags"))

local AskEnterRemote = NetworkingFolder:FindFirstChild("RF/Giftsplosion/AskEnter") or (Remotes.Giftsplosion and Remotes.Giftsplosion.AskEnter)
local AskLeaveRemote = NetworkingFolder:FindFirstChild("RE/MountRace/AskLeave") or (Remotes.MountRace and Remotes.MountRace.AskLeave)
local SubmitIdleRemote = NetworkingFolder:FindFirstChild("RE/Telemetry/SubmitIdleState") or (Remotes.Telemetry and Remotes.Telemetry.SubmitIdleState)

-- Central registry for leak-free teardown
local Registry = {
	Connections = {},
	Threads = {},
	ScreenGui = nil,
}

local Runtime = {
	Active = true,
	Status = "Initializing...",
	Wins = 0,
	TargetWins = 3,
	Claimed = {},
	HasBadge = false,
	CurrentLap = 0,
	TotalLaps = 3,
	CurrentPlace = "-",
	LastBeat = os.clock(),
	ActiveMc = nil,
	LastGcScanAt = 0,
	LastBadgeCheckAt = 0,
	EnteringRace = false,
	WinsBeforeRace = 0,
	ActiveRaceHeatKey = nil,
	LastLeaveSentAt = 0,
	Logs = {},
	OnStateChanged = nil,
	OnLogAdded = nil,
	ActiveOverrideFn = nil,
}

local function TrackConn(conn)
	if conn then
		table.insert(Registry.Connections, conn)
	end
	return conn
end

local function TrackThread(thread)
	if thread then
		if #Registry.Threads >= 12 then
			for i = #Registry.Threads, 1, -1 do
				if coroutine.status(Registry.Threads[i]) == "dead" then
					table.remove(Registry.Threads, i)
				end
			end
		end
		table.insert(Registry.Threads, thread)
	end
	return thread
end

local function AppendLog(message)
	local text = tostring(message)
	if Runtime.Logs[#Runtime.Logs] and Runtime.Logs[#Runtime.Logs]:sub(12) == text then
		return
	end
	local stamp = os.date("%H:%M:%S")
	local entry = string.format("[%s] %s", stamp, text)
	table.insert(Runtime.Logs, entry)
	if #Runtime.Logs > 40 then
		table.remove(Runtime.Logs, 1)
	end
	if Runtime.OnLogAdded then
		pcall(Runtime.OnLogAdded, entry)
	end
end

local function SetStatus(newStatus, shouldLog)
	if Runtime.Status ~= newStatus then
		Runtime.Status = newStatus
		if shouldLog ~= false then
			AppendLog(newStatus)
		end
		if Runtime.OnStateChanged then
			pcall(Runtime.OnStateChanged)
		end
	end
end

local function NotifyUI()
	if Runtime.OnStateChanged then
		pcall(Runtime.OnStateChanged)
	end
end

-- Teardown and cleanup
local function CleanupAll()
	Runtime.Active = false
	if Runtime.ActiveMc and type(Runtime.ActiveMc) == "table" then
		pcall(function()
			if Runtime.ActiveMc.Override == Runtime.ActiveOverrideFn then
				Runtime.ActiveMc.Override = nil
			end
			if Runtime.ActiveMc.Drive then
				Runtime.ActiveMc.Drive.Enabled = true
			end
		end)
	end
	Runtime.ActiveMc = nil
	Runtime.ActiveOverrideFn = nil

	for _, conn in ipairs(Registry.Connections) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	table.clear(Registry.Connections)

	if Registry.ScreenGui then
		pcall(function()
			Registry.ScreenGui:Destroy()
		end)
		Registry.ScreenGui = nil
	end
	SaveSettings()

	local selfThread = coroutine.running()
	for _, thread in ipairs(Registry.Threads) do
		if thread ~= selfThread then
			pcall(function()
				if coroutine.status(thread) ~= "dead" then
					task.cancel(thread)
				end
			end)
		end
	end
	table.clear(Registry.Threads)
end

_G.__GiftsplosionStealAnEggCleanup = CleanupAll

-- Safe RemoteFunction invocation with timeout watchdog
local function InvokeWithTimeout(remoteFn, timeoutSec, ...)
	local args = table.pack(...)
	local done = false
	local okCall, res1, res2 = false, nil, nil

	local worker = task.spawn(function()
		okCall, res1, res2 = pcall(function()
			return remoteFn:InvokeServer(table.unpack(args, 1, args.n))
		end)
		done = true
	end)

	local deadline = os.clock() + (timeoutSec or 5)
	while not done and os.clock() < deadline and Runtime.Active do
		task.wait(0.05)
	end

	if not done then
		pcall(task.cancel, worker)
		return false, false, "Invoke timeout"
	end

	return okCall, res1, res2
end

-- Authoritative State Readers
local function GetTargetWins()
	local ok, val = pcall(function()
		return GiftsplosionFlags.WinsForBadge:Get()
	end)
	if ok and type(val) == "number" and val > 0 then
		return val
	end
	return 3
end

local function GetPodiumPlaces()
	local ok, val = pcall(function()
		return GiftsplosionFlags.PodiumPlaces:Get()
	end)
	if ok and type(val) == "number" and val >= 1 then
		return val
	end
	return 3
end

local function IsEventEnabled()
	local ok, val = pcall(function()
		return GiftsplosionFlags.ContentEnabled:Get()
	end)
	return ok and val == true
end

local function RefreshSaveState()
	local ok, snap = pcall(Save.Peek)
	if not ok or type(snap) ~= "table" then
		return
	end
	local gp = snap[GiftsplosionData.Event.Id]
	if type(gp) == "table" then
		Runtime.Wins = type(gp.Wins) == "number" and gp.Wins or 0
		if type(gp.Claimed) == "table" then
			Runtime.Claimed = gp.Claimed
		else
			Runtime.Claimed = {}
		end
	else
		Runtime.Wins = 0
		Runtime.Claimed = {}
	end
	Runtime.TargetWins = GetTargetWins()
	NotifyUI()
end

local function CheckBadgeOwnership(force)
	local now = os.clock()
	if not force and Runtime.LastBadgeCheckAt > 0 and (now - Runtime.LastBadgeCheckAt) < 5.0 then
		return Runtime.HasBadge
	end
	Runtime.LastBadgeCheckAt = now
	local ok, hasBadge = pcall(function()
		return BadgeService:UserHasBadgeAsync(LocalPlayer.UserId, TARGET_BADGE_ID)
	end)
	if ok and type(hasBadge) == "boolean" then
		Runtime.HasBadge = hasBadge
		NotifyUI()
		return hasBadge
	end
	return Runtime.HasBadge
end

RefreshSaveState()
TrackThread(task.spawn(function()
	CheckBadgeOwnership(true)
end))

TrackConn(Save.Changed:Connect(function(field)
	if field == GiftsplosionData.Event.Id then
		local prevWins = Runtime.Wins
		RefreshSaveState()
		if Runtime.Wins > prevWins then
			AppendLog(string.format("Win recorded on server: %d/%d", Runtime.Wins, Runtime.TargetWins))
			if Runtime.Wins >= Runtime.TargetWins then
				TrackThread(task.spawn(function()
					task.wait(1.0)
					CheckBadgeOwnership(true)
				end))
			end
		end
	end
end))

-- Anti-AFK listener using native telemetry idle-reset remote
TrackConn(LocalPlayer.Idled:Connect(function()
	if Config.AntiAfk and Runtime.Active then
		local idleRemote = SubmitIdleRemote or NetworkingFolder:FindFirstChild("RE/Telemetry/SubmitIdleState")
		if idleRemote then
			pcall(function()
				idleRemote:FireServer(false)
			end)
		end
	end
end))

-- Reset cached controller on respawn
TrackConn(LocalPlayer.CharacterRemoving:Connect(function()
	Runtime.ActiveMc = nil
	Runtime.ActiveOverrideFn = nil
end))

-- Racing Engine
local function FindGiftsplosionTrack()
	local direct = Workspace:FindFirstChild("GiftsplosionTrack")
	if direct then
		return direct
	end
	for _, tagged in ipairs(CollectionService:GetTagged(MountRaceData.TrackTag)) do
		if string.find(tagged.Name, "Giftsplosion", 1, true) then
			return tagged
		end
	end
	return nil
end

local function IsInGiftsplosionRace()
	local raceId = LocalPlayer:GetAttribute(MountRaceData.PlayerAttributes.RaceId)
	if type(raceId) ~= "string" then
		return false, nil
	end
	if raceId == "GiftsplosionTrack" or string.find(raceId, "Giftsplosion", 1, true) ~= nil then
		return true, raceId
	end
	return false, raceId
end

local function ResolveHeatState(track, heatName)
	if not track then
		return nil
	end
	if type(heatName) ~= "string" then
		return track
	end
	local heatsFolder = track:FindFirstChild(MountRaceData.HeatsFolder)
	if not heatsFolder then
		return nil
	end
	return heatsFolder:FindFirstChild(heatName)
end

local function ProjectTrackDistance(path, pos, refD)
	local len = path.Length
	if type(len) ~= "number" or len <= 0 then
		return 0
	end
	local d, dist
	if type(refD) == "number" then
		d, dist = path:Project(pos, refD, 250, 250)
		if type(dist) ~= "number" or dist > 80 then
			d = path:Project(pos, 0, 0, len)
		end
	else
		d = path:Project(pos, 0, 0, len)
	end
	if type(d) ~= "number" then
		return 0
	end
	return ((d % len) + len) % len
end

local function SyncRaceTelemetryFromAttributes()
	local lap = LocalPlayer:GetAttribute(MountRaceData.PlayerAttributes.Lap)
	local place = LocalPlayer:GetAttribute(MountRaceData.PlayerAttributes.Place)
	local finishPlace = LocalPlayer:GetAttribute(MountRaceData.PlayerAttributes.FinishPlace)
	Runtime.CurrentLap = type(lap) == "number" and lap or 0
	if type(finishPlace) == "number" then
		Runtime.CurrentPlace = tostring(finishPlace)
	elseif type(place) == "number" then
		Runtime.CurrentPlace = tostring(place)
	else
		Runtime.CurrentPlace = "-"
	end
end

local function FindMountController()
	local char = LocalPlayer.Character
	if not char or not char.Parent then
		return nil
	end

	local cached = Runtime.ActiveMc
	if cached and type(cached) == "table" and cached.Rig and cached.Rig.Character == char and cached.Rig.Root and cached.Rig.Root.Parent and cached.Rig.Mount and cached.Rig.Mount.Parent and cached.Drive and cached.Drive.Parent and cached.Path then
		return cached
	end
	Runtime.ActiveMc = nil

	local now = os.clock()
	if now - Runtime.LastGcScanAt < 2.0 then
		return nil
	end
	Runtime.LastGcScanAt = now

	if type(getgc) ~= "function" then
		return nil
	end

	local okScan, gcObjs = pcall(getgc, true)
	if not okScan or type(gcObjs) ~= "table" then
		return nil
	end

	for _, obj in ipairs(gcObjs) do
		if type(obj) == "table" then
			local drive = rawget(obj, "Drive")
			local rig = rawget(obj, "Rig")
			local path = rawget(obj, "Path")
			local holds = rawget(obj, "Holds")
			if drive and rig and path and holds and type(rig) == "table" and rig.Character == char and rig.Root and rig.Root.Parent and rig.Mount and rig.Mount.Parent and typeof(drive) == "Instance" and drive.Parent ~= nil then
				Runtime.ActiveMc = obj
				return obj
			end
		end
	end
	return nil
end

local function RequestEnterRace()
	if Runtime.EnteringRace then
		return false, "Busy"
	end
	local okErr, connErr = pcall(function()
		return GuiService:GetErrorCode()
	end)
	if okErr and connErr ~= Enum.ConnectionError.OK then
		SetStatus("Disconnected (rejoin Steal An Egg)")
		return false, "Disconnected"
	end
	if LocalPlayer:GetAttribute(MountRaceData.PlayerAttributes.RaceId) ~= nil then
		return false, "Already in race"
	end
	if not IsEventEnabled() then
		SetStatus("Giftsplosion event is currently disabled.")
		return false, "Disabled"
	end

	local enterRemote = AskEnterRemote or NetworkingFolder:FindFirstChild("RF/Giftsplosion/AskEnter")
	if not enterRemote then
		AppendLog("AskEnter remote not found.")
		return false, "Missing remote"
	end

	Runtime.EnteringRace = true
	local okCall, accepted, msg = InvokeWithTimeout(enterRemote, 5)
	Runtime.EnteringRace = false

	if not okCall then
		AppendLog("AskEnter failed: " .. tostring(msg or "network error"))
		return false, tostring(msg or "Error")
	end

	if accepted then
		AppendLog("Entered Giftsplosion race queue.")
		return true, nil
	end

	AppendLog("Queue response: " .. tostring(msg or "busy"))
	return false, tostring(msg or "Busy")
end

local function RestoreMountController(mc, expectedOverride)
	if not mc or type(mc) ~= "table" then
		return
	end
	pcall(function()
		if mc.Override == expectedOverride then
			mc.Override = nil
		end
		if mc.Rig and mc.Rig.Root and mc.Rig.Root.Parent then
			mc.Rig.Root.AssemblyLinearVelocity = Vector3.zero
			mc.Rig.Root.AssemblyAngularVelocity = Vector3.zero
		end
		if mc.Drive and mc.Drive.Parent then
			mc.Drive.Enabled = true
			mc.Drive.PlaneVelocity = Vector2.zero
		end
	end)
end

local function DriveGiftsplosionRace(mc)
	local path = mc.Path
	local rig = mc.Rig
	if not path or not rig or not rig.Root or not rig.Root.Parent or not rig.Mount or not rig.Mount.Parent then
		return
	end

	local currentD = ProjectTrackDistance(path, rig.Root.Position, nil)

	local function overrideStep(self, dt)
		local inRace = IsInGiftsplosionRace()
		local finishPlace = LocalPlayer:GetAttribute(MountRaceData.PlayerAttributes.FinishPlace)
		local r = self.Rig
		local validRig = r and r.Root and r.Root.Parent and r.Mount and r.Mount.Parent
		if not Runtime.Active or not Config.AutoRacePilot or not inRace or finishPlace ~= nil or not validRig then
			RestoreMountController(self, Runtime.ActiveOverrideFn)
			return
		end

		local stepDt = math.min(dt, 0.1)
		local speed = GetSpeedForPreset(Config.SpeedPreset)
		currentD = (currentD + speed * stepDt) % path.Length

		local cf = path:FrameAt(currentD)
		local targetCf = cf + cf.UpVector * 2.2
		local okRider, computedCf = pcall(MountRaceData.RiderFrame, r.Mount, cf)
		if okRider and typeof(computedCf) == "CFrame" then
			targetCf = computedCf
		end

		local root = r.Root
		root.CFrame = targetCf
		root.AssemblyLinearVelocity = cf.LookVector * speed
		root.AssemblyAngularVelocity = Vector3.zero
		if self.Align then
			self.Align.CFrame = cf.Rotation
		end
		if self.Drive then
			self.Drive.Enabled = false
			self.Drive.PlaneVelocity = Vector2.zero
		end
		if self.Push then
			self.Push.Force = Vector3.zero
		end
		self.Heading = cf.LookVector
		self.TravelDirection = cf.LookVector
		self.Up = cf.UpVector
		self.Speed = speed
		self.Grounded = true
		self.AirSeconds = 0
		self.Launched = false
	end

	Runtime.ActiveOverrideFn = overrideStep
	mc.Override = overrideStep
	AppendLog(string.format("Autopilot engaged (%s).", Config.SpeedPreset))

	local lastLap = LocalPlayer:GetAttribute(MountRaceData.PlayerAttributes.Lap) or 1
	local lastLapChangeAt = os.clock()
	local raceDeadline = os.clock() + 180

	while Runtime.Active and Config.AutoRacePilot and os.clock() < raceDeadline do
		Runtime.LastBeat = os.clock()
		local inRace = IsInGiftsplosionRace()
		local finishPlace = LocalPlayer:GetAttribute(MountRaceData.PlayerAttributes.FinishPlace)
		if not inRace or finishPlace ~= nil then
			break
		end
		if not rig.Root or not rig.Root.Parent or not rig.Mount or not rig.Mount.Parent then
			break
		end

		SyncRaceTelemetryFromAttributes()
		local lap = LocalPlayer:GetAttribute(MountRaceData.PlayerAttributes.Lap)
		if type(lap) == "number" and lap ~= lastLap then
			lastLap = lap
			lastLapChangeAt = os.clock()
			AppendLog(string.format("Lap %d/%d | Place: #%s", lap, Runtime.TotalLaps, Runtime.CurrentPlace))
		end

		-- Recover if game script cleared or replaced Override while still racing
		if mc.Override ~= overrideStep then
			currentD = ProjectTrackDistance(path, rig.Root.Position, currentD)
			mc.Override = overrideStep
			AppendLog("Re-attached mount autopilot after interruption.")
		end

		-- Recover if lap hasn't advanced for > 35s
		if os.clock() - lastLapChangeAt > 35 then
			currentD = ProjectTrackDistance(path, rig.Root.Position, nil)
			lastLapChangeAt = os.clock()
			AppendLog("Lap progress stall detected; re-projected track position.")
		end

		NotifyUI()
		task.wait(0.2)
	end

	RestoreMountController(mc, overrideStep)
	Runtime.ActiveOverrideFn = nil
end

-- Main Coordinator Loop
local function RunCoordinator()
	while Runtime.Active do
		Runtime.LastBeat = os.clock()

		local okErr, connErr = pcall(function()
			return GuiService:GetErrorCode()
		end)
		if okErr and connErr ~= Enum.ConnectionError.OK then
			SetStatus("Disconnected (rejoin Steal An Egg)")
			task.wait(2)
			continue
		end

		RefreshSaveState()

		local inRace, raceId = IsInGiftsplosionRace()
		local finishPlace = LocalPlayer:GetAttribute(MountRaceData.PlayerAttributes.FinishPlace)
		local goalReached = (Runtime.Wins >= Runtime.TargetWins) and Runtime.HasBadge

		if not inRace then
			Runtime.ActiveRaceHeatKey = nil
			Runtime.ActiveMc = nil
			Runtime.ActiveOverrideFn = nil
			if Runtime.CurrentLap ~= 0 or Runtime.CurrentPlace ~= "-" then
				Runtime.CurrentLap = 0
				Runtime.CurrentPlace = "-"
				NotifyUI()
			end
			if goalReached then
				SetStatus("Goal Complete — Badge Earned!")
				task.wait(2)
			elseif Runtime.Wins >= Runtime.TargetWins and not Runtime.HasBadge then
				SetStatus("3 Wins reached! Verifying badge...")
				CheckBadgeOwnership(false)
				task.wait(2)
			elseif raceId ~= nil then
				SetStatus("In non-Giftsplosion race (" .. tostring(raceId) .. ")")
				task.wait(1)
			elseif finishPlace ~= nil then
				SetStatus(string.format("Finished #%s | Waiting for race cleanup...", tostring(finishPlace)))
				task.wait(1)
			elseif Config.AutoJoinRace then
				SetStatus("Joining Giftsplosion race...")
				local joined, reason = RequestEnterRace()
				if joined then
					SetStatus("Queued for Giftsplosion race...")
					local waitStart = os.clock()
					while Runtime.Active and Config.AutoJoinRace and os.clock() - waitStart < 45 do
						Runtime.LastBeat = os.clock()
						local nowInRace = IsInGiftsplosionRace()
						if nowInRace then
							break
						end
						task.wait(0.35)
					end
				else
					SetStatus("Queue waiting: " .. tostring(reason or "retry"))
					task.wait(2.5)
				end
			else
				SetStatus("Standby (Auto Join OFF)")
				task.wait(0.8)
			end
		else
			-- Currently inside Giftsplosion race
			local track = FindGiftsplosionTrack()
			local heatName = MountRaceData.HeatOf(LocalPlayer)
			local heatKey = tostring(raceId) .. ":" .. tostring(heatName or "")
			if finishPlace == nil and Runtime.ActiveRaceHeatKey ~= heatKey then
				Runtime.ActiveRaceHeatKey = heatKey
				Runtime.WinsBeforeRace = Runtime.Wins
			end

			SyncRaceTelemetryFromAttributes()
			local heatState = ResolveHeatState(track, heatName)
			local phase = heatState and heatState:GetAttribute(MountRaceData.TrackAttributes.Phase) or "Joining"
			local goAt = heatState and heatState:GetAttribute(MountRaceData.TrackAttributes.GoAt)
			local trackLaps = heatState and heatState:GetAttribute(MountRaceData.TrackAttributes.Laps)
			if type(trackLaps) == "number" then
				Runtime.TotalLaps = trackLaps
			end

			if finishPlace ~= nil then
				SetStatus(string.format("Finished #%d! Syncing results...", finishPlace))

				if Config.AutoLeaveAfterFinish then
					-- Wait for server to increment Wins (if within podium places) before leaving race
					if finishPlace <= GetPodiumPlaces() and Runtime.Wins <= Runtime.WinsBeforeRace then
						local syncDeadline = os.clock() + 10
						while Runtime.Active and os.clock() < syncDeadline do
							Runtime.LastBeat = os.clock()
							RefreshSaveState()
							if Runtime.Wins > Runtime.WinsBeforeRace then
								break
							end
							local nowPhase = heatState and heatState:GetAttribute(MountRaceData.TrackAttributes.Phase)
							if nowPhase == MountRaceData.Phase.Results then
								task.wait(0.6)
								RefreshSaveState()
								break
							end
							task.wait(0.35)
						end
					end
					if os.clock() - Runtime.LastLeaveSentAt >= 4.0 then
						Runtime.LastLeaveSentAt = os.clock()
						local leaveRemote = AskLeaveRemote or NetworkingFolder:FindFirstChild("RE/MountRace/AskLeave")
						if leaveRemote then
							pcall(function()
								leaveRemote:FireServer()
							end)
							AppendLog("Fired AskLeave after finish.")
						end
					end
					task.wait(1.0)
				else
					task.wait(1)
				end
			elseif phase == MountRaceData.Phase.Joining then
				local joinEndsAt = heatState and heatState:GetAttribute(MountRaceData.TrackAttributes.JoinEndsAt)
				local left = type(joinEndsAt) == "number" and math.max(0, math.ceil(joinEndsAt - Workspace:GetServerTimeNow())) or 0
				SetStatus(string.format("On Grid | Joining (%ds)", left), false)
				task.wait(0.3)
			elseif phase == MountRaceData.Phase.Countdown or (type(goAt) == "number" and Workspace:GetServerTimeNow() < goAt) then
				local left = type(goAt) == "number" and math.max(0, math.ceil(goAt - Workspace:GetServerTimeNow())) or 0
				SetStatus(string.format("Countdown (%ds)", left), false)
				task.wait(0.1)
			elseif phase == MountRaceData.Phase.Racing or (type(goAt) == "number" and Workspace:GetServerTimeNow() >= goAt) then
				if Config.AutoRacePilot then
					local mc = FindMountController()
					if mc then
						if mc.Holds and mc.Holds.Grid then
							SetStatus("Waiting for grid release...")
							task.wait(0.05)
						else
							SetStatus("Racing (Autopilot Active)")
							DriveGiftsplosionRace(mc)
						end
					else
						SetStatus("Locating MountController...")
						task.wait(0.2)
					end
				else
					SetStatus("In Race (Autopilot OFF)")
					task.wait(0.5)
				end
			elseif phase == MountRaceData.Phase.Results then
				SetStatus("Race Results...")
				task.wait(0.5)
			else
				SetStatus("Phase: " .. tostring(phase))
				task.wait(0.4)
			end
		end

		task.wait(0.15)
	end
end

local coordinatorThread = TrackThread(task.spawn(RunCoordinator))

-- Supervisor Watchdog
TrackThread(task.spawn(function()
	while Runtime.Active do
		task.wait(6)
		if os.clock() - Runtime.LastBeat > 20 then
			AppendLog("Watchdog restarted stalled coordinator.")
			pcall(task.cancel, coordinatorThread)
			for i = #Registry.Threads, 1, -1 do
				if coroutine.status(Registry.Threads[i]) == "dead" then
					table.remove(Registry.Threads, i)
				end
			end
			Runtime.LastBeat = os.clock()
			coordinatorThread = TrackThread(task.spawn(RunCoordinator))
		end
	end
end))

-- ============================================================================
-- GAME-NATIVE GUI (Steal An Egg — Giftsplosion 2026 Theme)
-- ============================================================================
local FONT_HEAVY = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy)
local FONT_EXTRABOLD = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.ExtraBold)

local ASSETS = {
	BadgeIcon = "rbxassetid://129326078742983",
	Pattern = "rbxassetid://90325592797235",
	Checkmark = "rbxassetid://104873662023098",
}

local COLORS = {
	WineTop = Color3.fromRGB(124, 8, 30),
	WineBottom = Color3.fromRGB(66, 2, 14),
	WineCard = Color3.fromRGB(58, 3, 12),
	WineBorder = Color3.fromRGB(52, 14, 0),
	BarBorder = Color3.fromRGB(36, 4, 0),
	GoldLight = Color3.fromRGB(255, 244, 170),
	GoldBright = Color3.fromRGB(255, 216, 74),
	GoldBar = Color3.fromRGB(255, 204, 51),
	GoldGloss = Color3.fromRGB(255, 242, 170),
	GoldDeep = Color3.fromRGB(255, 170, 20),
	LimeStart = Color3.fromRGB(4, 255, 0),
	LimeEnd = Color3.fromRGB(210, 255, 7),
	BlueDark = Color3.fromRGB(24, 84, 200),
	BlueLight = Color3.fromRGB(76, 160, 255),
	BlueStroke = Color3.fromRGB(6, 24, 70),
	RedBright = Color3.fromRGB(255, 20, 20),
	RedDark = Color3.fromRGB(127, 9, 9),
	OffCard = Color3.fromRGB(84, 14, 26),
	White = Color3.fromRGB(255, 255, 255),
	Black = Color3.fromRGB(0, 0, 0),
}

local function DestroyExistingGuiIn(container)
	if typeof(container) ~= "Instance" then
		return
	end
	pcall(function()
		local existing = container:FindFirstChild(GUI_NAME)
		if existing then
			existing:Destroy()
		end
	end)
end

local function ParentScreenGui(screenGui)
	if type(gethui) == "function" then
		local okHui, hui = pcall(gethui)
		if okHui and typeof(hui) == "Instance" then
			DestroyExistingGuiIn(hui)
			local okParent = pcall(function()
				screenGui.Parent = hui
			end)
			if okParent and screenGui.Parent == hui then
				return "gethui"
			end
		end
	end

	if type(syn) == "table" and type(syn.protect_gui) == "function" then
		pcall(syn.protect_gui, screenGui)
	end
	DestroyExistingGuiIn(CoreGui)
	local okCore = pcall(function()
		screenGui.Parent = CoreGui
	end)
	if okCore and screenGui.Parent == CoreGui then
		return "CoreGui"
	end

	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	DestroyExistingGuiIn(playerGui)
	screenGui.Parent = playerGui
	return "PlayerGui"
end

local function AddCorner(parent, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = radius
	corner.Parent = parent
	return corner
end

local function AddStroke(parent, color, thickness, transparency)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = thickness or 2
	stroke.Transparency = transparency or 0
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = parent
	return stroke
end

local function AddTextStroke(label, color, thickness)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or COLORS.Black
	stroke.Thickness = thickness or 1.6
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	stroke.Parent = label
	return stroke
end

local function AddGradient(parent, c0, c1, rotation)
	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new(c0, c1)
	grad.Rotation = rotation or 90
	grad.Parent = parent
	return grad
end

local function AttachButtonFX(button)
	local scale = Instance.new("UIScale")
	scale.Name = "PressScale"
	scale.Scale = 1
	scale.Parent = button

	TrackConn(button.MouseEnter:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1.03 }):Play()
	end))
	TrackConn(button.MouseLeave:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	end))
	TrackConn(button.MouseButton1Down:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 0.96 }):Play()
	end))
	TrackConn(button.MouseButton1Up:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.03 }):Play()
	end))
end

local function BuildNativeGUI()
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = GUI_NAME
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.DisplayOrder = 100
	ParentScreenGui(screenGui)
	Registry.ScreenGui = screenGui

	local EXPANDED_SIZE = UDim2.fromOffset(368, 468)
	local MINIMIZED_SIZE = UDim2.fromOffset(300, 52)

	local mainFrame = Instance.new("Frame")
	mainFrame.Name = "MainFrame"
	mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	mainFrame.Position = UDim2.new(1, -200, 0.5, 0)
	mainFrame.Size = Config.UiMinimized and MINIMIZED_SIZE or EXPANDED_SIZE
	mainFrame.BackgroundColor3 = COLORS.White
	mainFrame.BorderSizePixel = 0
	mainFrame.ClipsDescendants = true
	mainFrame.Active = true
	mainFrame.Parent = screenGui

	AddCorner(mainFrame, UDim.new(0, 14))
	AddStroke(mainFrame, COLORS.WineBorder, 3, 0)
	AddGradient(mainFrame, COLORS.WineTop, COLORS.WineBottom, 90)

	local uiScale = Instance.new("UIScale")
	uiScale.Name = "ResponsiveScale"
	uiScale.Parent = mainFrame

	local function ClampMainFrameToViewport()
		local cam = Workspace.CurrentCamera
		if not cam then
			return
		end
		local vp = cam.ViewportSize
		local s = math.max(uiScale.Scale, 0.5)
		local halfW = (mainFrame.Size.X.Offset * s) * 0.5
		local halfH = (mainFrame.Size.Y.Offset * s) * 0.5
		local curX = mainFrame.Position.X.Scale * vp.X + mainFrame.Position.X.Offset
		local curY = mainFrame.Position.Y.Scale * vp.Y + mainFrame.Position.Y.Offset
		local clampedX = math.clamp(curX, halfW + 8, math.max(halfW + 8, vp.X - halfW - 12))
		local clampedY = math.clamp(curY, halfH + 8, math.max(halfH + 8, vp.Y - halfH - 8))
		mainFrame.Position = UDim2.fromOffset(clampedX, clampedY)
	end

	local function UpdateResponsiveScale()
		local cam = Workspace.CurrentCamera
		if not cam then
			return
		end
		local vp = cam.ViewportSize
		local targetW = Config.UiMinimized and 300 or 368
		local targetH = Config.UiMinimized and 52 or 468
		local maxScaleW = (vp.X - 24) / targetW
		local maxScaleH = (vp.Y - 24) / targetH
		local fit = math.min(maxScaleW, maxScaleH, 1.0)
		uiScale.Scale = math.clamp(fit, 0.62, 1.0)
		ClampMainFrameToViewport()
	end
	local camViewportConn = nil
	local function BindCameraViewport()
		if camViewportConn then
			local idx = table.find(Registry.Connections, camViewportConn)
			if idx then
				table.remove(Registry.Connections, idx)
			end
			camViewportConn:Disconnect()
			camViewportConn = nil
		end
		local cam = Workspace.CurrentCamera
		if cam then
			camViewportConn = TrackConn(cam:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateResponsiveScale))
		end
		UpdateResponsiveScale()
	end
	BindCameraViewport()
	TrackConn(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(BindCameraViewport))

	-- Subtle Giftsplosion background pattern
	local bgPattern = Instance.new("ImageLabel")
	bgPattern.Name = "Pattern"
	bgPattern.Size = UDim2.fromScale(1, 1)
	bgPattern.BackgroundTransparency = 1
	bgPattern.Image = ASSETS.Pattern
	bgPattern.ImageTransparency = 0.92
	bgPattern.ScaleType = Enum.ScaleType.Tile
	bgPattern.TileSize = UDim2.fromOffset(96, 96)
	bgPattern.ZIndex = 1
	bgPattern.Parent = mainFrame

	-- Header Bar (Drag handle + Pill Target)
	local header = Instance.new("Frame")
	header.Name = "Header"
	header.Size = UDim2.new(1, 0, 0, 52)
	header.BackgroundColor3 = COLORS.WineCard
	header.BackgroundTransparency = 0.15
	header.BorderSizePixel = 0
	header.ZIndex = 3
	header.Parent = mainFrame
	AddCorner(header, UDim.new(0, 14))

	local headerBottomCover = Instance.new("Frame")
	headerBottomCover.Name = "BottomCover"
	headerBottomCover.Size = UDim2.new(1, 0, 0, 14)
	headerBottomCover.Position = UDim2.new(0, 0, 1, -14)
	headerBottomCover.BackgroundColor3 = COLORS.WineCard
	headerBottomCover.BackgroundTransparency = 0.15
	headerBottomCover.BorderSizePixel = 0
	headerBottomCover.Visible = not Config.UiMinimized
	headerBottomCover.ZIndex = 2
	headerBottomCover.Parent = header

	local badgeIcon = Instance.new("ImageLabel")
	badgeIcon.Name = "BadgeIcon"
	badgeIcon.Size = UDim2.fromOffset(34, 34)
	badgeIcon.Position = UDim2.fromOffset(10, 9)
	badgeIcon.BackgroundTransparency = 1
	badgeIcon.Image = ASSETS.BadgeIcon
	badgeIcon.ScaleType = Enum.ScaleType.Fit
	badgeIcon.ZIndex = 4
	badgeIcon.Parent = header

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Name = "Title"
	titleLabel.Size = UDim2.new(1, -124, 0, 22)
	titleLabel.Position = UDim2.fromOffset(50, 6)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Text = "GIFTSPLOSION 2026"
	titleLabel.FontFace = FONT_HEAVY
	titleLabel.TextSize = 16
	titleLabel.TextColor3 = COLORS.White
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.ZIndex = 4
	titleLabel.Parent = header
	AddGradient(titleLabel, COLORS.GoldLight, COLORS.GoldDeep, 90)
	AddTextStroke(titleLabel, COLORS.Black, 1.8)

	local creditLabel = Instance.new("TextLabel")
	creditLabel.Name = "Credit"
	creditLabel.Size = UDim2.new(1, -124, 0, 16)
	creditLabel.Position = UDim2.fromOffset(50, 28)
	creditLabel.BackgroundTransparency = 1
	creditLabel.Text = "Steal An Egg • @FhriiXPloit"
	creditLabel.FontFace = FONT_EXTRABOLD
	creditLabel.TextSize = 11
	creditLabel.TextColor3 = COLORS.GoldBright
	creditLabel.TextXAlignment = Enum.TextXAlignment.Left
	creditLabel.ZIndex = 4
	creditLabel.Parent = header
	AddTextStroke(creditLabel, COLORS.Black, 1.2)

	local minBtn = Instance.new("TextButton")
	minBtn.Name = "MinimizeButton"
	minBtn.Size = UDim2.fromOffset(28, 28)
	minBtn.Position = UDim2.new(1, -68, 0, 12)
	minBtn.BackgroundColor3 = COLORS.White
	minBtn.BorderSizePixel = 0
	minBtn.Text = Config.UiMinimized and "+" or "-"
	minBtn.FontFace = FONT_HEAVY
	minBtn.TextSize = 18
	minBtn.TextColor3 = COLORS.White
	minBtn.AutoButtonColor = false
	minBtn.ZIndex = 5
	minBtn.Parent = header
	AddCorner(minBtn, UDim.new(0, 8))
	AddStroke(minBtn, COLORS.BlueStroke, 2, 0)
	AddGradient(minBtn, COLORS.BlueLight, COLORS.BlueDark, 90)
	AddTextStroke(minBtn, COLORS.Black, 1.5)
	AttachButtonFX(minBtn)

	local closeBtn = Instance.new("TextButton")
	closeBtn.Name = "CloseButton"
	closeBtn.Size = UDim2.fromOffset(28, 28)
	closeBtn.Position = UDim2.new(1, -34, 0, 12)
	closeBtn.BackgroundColor3 = COLORS.White
	closeBtn.BorderSizePixel = 0
	closeBtn.Text = "X"
	closeBtn.FontFace = FONT_HEAVY
	closeBtn.TextSize = 14
	closeBtn.TextColor3 = COLORS.White
	closeBtn.AutoButtonColor = false
	closeBtn.ZIndex = 5
	closeBtn.Parent = header
	AddCorner(closeBtn, UDim.new(0, 8))
	AddStroke(closeBtn, COLORS.Black, 2, 0)
	AddGradient(closeBtn, COLORS.RedBright, COLORS.RedDark, 90)
	AddTextStroke(closeBtn, COLORS.Black, 1.5)
	AttachButtonFX(closeBtn)

	-- Cross-platform Header Drag (Mouse + single-touch finger tracking, clamped inside viewport)
	local dragging = false
	local dragInput = nil
	local dragStart = nil
	local startPos = nil

	TrackConn(header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragInput = input
			dragStart = input.Position
			startPos = mainFrame.Position
		end
	end))
	TrackConn(UserInputService.InputChanged:Connect(function(input)
		if not dragging or not dragInput then
			return
		end
		local isMatchingMouse = (dragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
		local isMatchingTouch = (dragInput.UserInputType == Enum.UserInputType.Touch and input == dragInput)
		if isMatchingMouse or isMatchingTouch then
			local delta = input.Position - dragStart
			local cam = Workspace.CurrentCamera
			local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
			local s = math.max(uiScale.Scale, 0.5)
			local halfW = (mainFrame.Size.X.Offset * s) * 0.5
			local halfH = (mainFrame.Size.Y.Offset * s) * 0.5
			local rawX = startPos.X.Scale * vp.X + startPos.X.Offset + delta.X
			local rawY = startPos.Y.Scale * vp.Y + startPos.Y.Offset + delta.Y
			local clampedX = math.clamp(rawX, halfW + 4, math.max(halfW + 4, vp.X - halfW - 4))
			local clampedY = math.clamp(rawY, halfH + 4, math.max(halfH + 4, vp.Y - halfH - 4))
			mainFrame.Position = UDim2.fromOffset(clampedX, clampedY)
		end
	end))
	TrackConn(UserInputService.InputEnded:Connect(function(input)
		if dragging and input == dragInput then
			dragging = false
			dragInput = nil
		end
	end))

	-- Scrollable Body
	local bodyScroll = Instance.new("ScrollingFrame")
	bodyScroll.Name = "BodyScroll"
	bodyScroll.Position = UDim2.fromOffset(0, 56)
	bodyScroll.Size = UDim2.new(1, 0, 1, -56)
	bodyScroll.BackgroundTransparency = 1
	bodyScroll.BorderSizePixel = 0
	bodyScroll.ScrollBarThickness = 4
	bodyScroll.ScrollBarImageColor3 = COLORS.GoldBright
	bodyScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	bodyScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	bodyScroll.Visible = not Config.UiMinimized
	bodyScroll.ZIndex = 3
	bodyScroll.Parent = mainFrame

	local bodyPadding = Instance.new("UIPadding")
	bodyPadding.PaddingLeft = UDim.new(0, 12)
	bodyPadding.PaddingRight = UDim.new(0, 12)
	bodyPadding.PaddingTop = UDim.new(0, 4)
	bodyPadding.PaddingBottom = UDim.new(0, 10)
	bodyPadding.Parent = bodyScroll

	local bodyList = Instance.new("UIListLayout")
	bodyList.SortOrder = Enum.SortOrder.LayoutOrder
	bodyList.Padding = UDim.new(0, 5)
	bodyList.Parent = bodyScroll

	-- Section 1: Progress & Telemetry Card
	local progressCard = Instance.new("Frame")
	progressCard.Name = "ProgressCard"
	progressCard.Size = UDim2.new(1, 0, 0, 114)
	progressCard.BackgroundColor3 = COLORS.WineCard
	progressCard.BorderSizePixel = 0
	progressCard.LayoutOrder = 1
	progressCard.ZIndex = 3
	progressCard.Parent = bodyScroll
	AddCorner(progressCard, UDim.new(0, 10))
	AddStroke(progressCard, COLORS.WineBorder, 2, 0)

	local statusValue = Instance.new("TextLabel")
	statusValue.Name = "StatusValue"
	statusValue.Size = UDim2.new(1, -16, 0, 20)
	statusValue.Position = UDim2.fromOffset(8, 6)
	statusValue.BackgroundTransparency = 1
	statusValue.Text = "Status: " .. Runtime.Status
	statusValue.FontFace = FONT_HEAVY
	statusValue.TextSize = 13
	statusValue.TextColor3 = COLORS.GoldBright
	statusValue.TextXAlignment = Enum.TextXAlignment.Left
	statusValue.TextTruncate = Enum.TextTruncate.AtEnd
	statusValue.ZIndex = 4
	statusValue.Parent = progressCard
	AddTextStroke(statusValue, COLORS.Black, 1.3)

	local telemetryLabel = Instance.new("TextLabel")
	telemetryLabel.Name = "Telemetry"
	telemetryLabel.Size = UDim2.new(1, -16, 0, 18)
	telemetryLabel.Position = UDim2.fromOffset(8, 26)
	telemetryLabel.BackgroundTransparency = 1
	telemetryLabel.Text = "Wins: 0/3  |  Lap: 0/3  |  Place: -"
	telemetryLabel.FontFace = FONT_EXTRABOLD
	telemetryLabel.TextSize = 12
	telemetryLabel.TextColor3 = COLORS.White
	telemetryLabel.TextXAlignment = Enum.TextXAlignment.Left
	telemetryLabel.ZIndex = 4
	telemetryLabel.Parent = progressCard
	AddTextStroke(telemetryLabel, COLORS.Black, 1.2)

	-- Native Progress Bar Track
	local barTrack = Instance.new("Frame")
	barTrack.Name = "BarTrack"
	barTrack.Size = UDim2.new(1, -16, 0, 14)
	barTrack.Position = UDim2.fromOffset(8, 46)
	barTrack.BackgroundColor3 = COLORS.BarBorder
	barTrack.BorderSizePixel = 0
	barTrack.ClipsDescendants = true
	barTrack.ZIndex = 4
	barTrack.Parent = progressCard
	AddCorner(barTrack, UDim.new(1, 0))
	AddStroke(barTrack, COLORS.Black, 2, 0)

	local barFill = Instance.new("Frame")
	barFill.Name = "BarFill"
	barFill.Size = UDim2.new(0, 0, 1, 0)
	barFill.BackgroundColor3 = COLORS.GoldBar
	barFill.BorderSizePixel = 0
	barFill.ZIndex = 5
	barFill.Parent = barTrack
	AddCorner(barFill, UDim.new(1, 0))

	local barGloss = Instance.new("Frame")
	barGloss.Name = "Gloss"
	barGloss.Size = UDim2.new(1, -6, 0.38, 0)
	barGloss.Position = UDim2.new(0, 3, 0.1, 0)
	barGloss.BackgroundColor3 = COLORS.GoldGloss
	barGloss.BackgroundTransparency = 0.2
	barGloss.BorderSizePixel = 0
	barGloss.ZIndex = 6
	barGloss.Parent = barFill
	AddCorner(barGloss, UDim.new(1, 0))

	-- 3 Win Milestone Chips + Badge Status
	local milestoneRow = Instance.new("Frame")
	milestoneRow.Name = "MilestoneRow"
	milestoneRow.Size = UDim2.new(1, -16, 0, 24)
	milestoneRow.Position = UDim2.fromOffset(8, 65)
	milestoneRow.BackgroundTransparency = 1
	milestoneRow.ZIndex = 4
	milestoneRow.Parent = progressCard

	local milestoneLayout = Instance.new("UIListLayout")
	milestoneLayout.FillDirection = Enum.FillDirection.Horizontal
	milestoneLayout.Padding = UDim.new(0, 6)
	milestoneLayout.Parent = milestoneRow

	local milestoneChips = {}
	for i = 1, 3 do
		local chip = Instance.new("Frame")
		chip.Name = "Win" .. i
		chip.Size = UDim2.new(0.32, -2, 1, 0)
		chip.BackgroundColor3 = COLORS.OffCard
		chip.BorderSizePixel = 0
		chip.ZIndex = 4
		chip.Parent = milestoneRow
		AddCorner(chip, UDim.new(0, 6))
		AddStroke(chip, COLORS.WineBorder, 1.5, 0)

		local txt = Instance.new("TextLabel")
		txt.Size = UDim2.new(1, -20, 1, 0)
		txt.Position = UDim2.fromOffset(6, 0)
		txt.BackgroundTransparency = 1
		txt.Text = i == 1 and "1 Win" or (i .. " Wins")
		txt.FontFace = FONT_HEAVY
		txt.TextSize = 11
		txt.TextColor3 = COLORS.White
		txt.TextXAlignment = Enum.TextXAlignment.Left
		txt.ZIndex = 5
		txt.Parent = chip
		AddTextStroke(txt, COLORS.Black, 1.2)

		local check = Instance.new("ImageLabel")
		check.Size = UDim2.fromOffset(14, 14)
		check.Position = UDim2.new(1, -18, 0.5, -7)
		check.BackgroundTransparency = 1
		check.Image = ASSETS.Checkmark
		check.Visible = false
		check.ZIndex = 5
		check.Parent = chip

		milestoneChips[i] = { Frame = chip, Check = check }
	end

	local badgeStatusLabel = Instance.new("TextLabel")
	badgeStatusLabel.Name = "BadgeStatus"
	badgeStatusLabel.Size = UDim2.new(1, -16, 0, 16)
	badgeStatusLabel.Position = UDim2.fromOffset(8, 93)
	badgeStatusLabel.BackgroundTransparency = 1
	badgeStatusLabel.Text = "Badge 957768563013093: Checking..."
	badgeStatusLabel.FontFace = FONT_EXTRABOLD
	badgeStatusLabel.TextSize = 11
	badgeStatusLabel.TextColor3 = COLORS.GoldLight
	badgeStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
	badgeStatusLabel.TextTruncate = Enum.TextTruncate.AtEnd
	badgeStatusLabel.ZIndex = 4
	badgeStatusLabel.Parent = progressCard
	AddTextStroke(badgeStatusLabel, COLORS.Black, 1.2)

	-- Dropdown Overlay + Transparent Backdrop (declared early so toggles/minimize can close it)
	local dropdownBackdrop = Instance.new("TextButton")
	dropdownBackdrop.Name = "DropdownBackdrop"
	dropdownBackdrop.Size = UDim2.fromScale(1, 1)
	dropdownBackdrop.BackgroundTransparency = 1
	dropdownBackdrop.Text = ""
	dropdownBackdrop.AutoButtonColor = false
	dropdownBackdrop.Visible = false
	dropdownBackdrop.ZIndex = 29
	dropdownBackdrop.Parent = mainFrame

	local dropdownMenu = Instance.new("Frame")
	dropdownMenu.Name = "DropdownMenu"
	dropdownMenu.Size = UDim2.new(1, -24, 0, #SPEED_OPTIONS * 32 + 8)
	dropdownMenu.Position = UDim2.fromOffset(12, 230)
	dropdownMenu.BackgroundColor3 = COLORS.WineCard
	dropdownMenu.BorderSizePixel = 0
	dropdownMenu.Visible = false
	dropdownMenu.ZIndex = 30
	dropdownMenu.Parent = mainFrame
	AddCorner(dropdownMenu, UDim.new(0, 8))
	AddStroke(dropdownMenu, COLORS.GoldBright, 2, 0)

	local ddPad = Instance.new("UIPadding")
	ddPad.PaddingTop = UDim.new(0, 4)
	ddPad.PaddingBottom = UDim.new(0, 4)
	ddPad.PaddingLeft = UDim.new(0, 4)
	ddPad.PaddingRight = UDim.new(0, 4)
	ddPad.Parent = dropdownMenu

	local ddLayout = Instance.new("UIListLayout")
	ddLayout.Padding = UDim.new(0, 4)
	ddLayout.Parent = dropdownMenu

	local function CloseDropdown()
		dropdownMenu.Visible = false
		dropdownBackdrop.Visible = false
	end

	TrackConn(dropdownBackdrop.Activated:Connect(CloseDropdown))

	-- Orthogonal Toggle Builder
	local toggleUpdaters = {}
	local function CreateToggleRow(labelText, configKey, layoutOrder)
		local row = Instance.new("Frame")
		row.Name = "Row_" .. configKey
		row.Size = UDim2.new(1, 0, 0, 30)
		row.BackgroundColor3 = COLORS.WineCard
		row.BorderSizePixel = 0
		row.LayoutOrder = layoutOrder
		row.ZIndex = 3
		row.Parent = bodyScroll
		AddCorner(row, UDim.new(0, 8))
		AddStroke(row, COLORS.WineBorder, 1.5, 0)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -86, 1, 0)
		lbl.Position = UDim2.fromOffset(10, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = labelText
		lbl.FontFace = FONT_EXTRABOLD
		lbl.TextSize = 13
		lbl.TextColor3 = COLORS.White
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.ZIndex = 4
		lbl.Parent = row
		AddTextStroke(lbl, COLORS.Black, 1.3)

		local btn = Instance.new("TextButton")
		btn.Name = "ToggleBtn"
		btn.Size = UDim2.fromOffset(66, 24)
		btn.Position = UDim2.new(1, -74, 0.5, -12)
		btn.BackgroundColor3 = COLORS.White
		btn.BorderSizePixel = 0
		btn.Text = "ON"
		btn.FontFace = FONT_HEAVY
		btn.TextSize = 12
		btn.TextColor3 = COLORS.White
		btn.AutoButtonColor = false
		btn.ZIndex = 4
		btn.Parent = row
		AddCorner(btn, UDim.new(0, 6))
		AddStroke(btn, COLORS.Black, 1.8, 0)
		AddTextStroke(btn, COLORS.Black, 1.4)
		local grad = AddGradient(btn, COLORS.LimeStart, COLORS.LimeEnd, 90)
		AttachButtonFX(btn)

		local function sync()
			local isOn = Config[configKey] == true
			btn.Text = isOn and "ON" or "OFF"
			if isOn then
				grad.Color = ColorSequence.new(COLORS.LimeStart, COLORS.LimeEnd)
			else
				grad.Color = ColorSequence.new(COLORS.RedBright, COLORS.RedDark)
			end
		end

		TrackConn(btn.Activated:Connect(function()
			CloseDropdown()
			Config[configKey] = not Config[configKey]
			sync()
			SaveSettings()
			AppendLog(string.format("%s -> %s", labelText, Config[configKey] and "ON" or "OFF"))
		end))

		sync()
		toggleUpdaters[configKey] = sync
	end

	CreateToggleRow("Auto Join Race", "AutoJoinRace", 2)
	CreateToggleRow("Auto Race Pilot", "AutoRacePilot", 3)
	CreateToggleRow("Auto Leave After Win", "AutoLeaveAfterFinish", 4)
	CreateToggleRow("Anti-AFK Protection", "AntiAfk", 5)

	-- Interactive Dropdown Row for Speed Preset
	local speedRow = Instance.new("Frame")
	speedRow.Name = "Row_SpeedPreset"
	speedRow.Size = UDim2.new(1, 0, 0, 32)
	speedRow.BackgroundColor3 = COLORS.WineCard
	speedRow.BorderSizePixel = 0
	speedRow.LayoutOrder = 6
	speedRow.ZIndex = 3
	speedRow.Parent = bodyScroll
	AddCorner(speedRow, UDim.new(0, 8))
	AddStroke(speedRow, COLORS.WineBorder, 1.5, 0)

	local speedLbl = Instance.new("TextLabel")
	speedLbl.Size = UDim2.new(0.45, -8, 1, 0)
	speedLbl.Position = UDim2.fromOffset(10, 0)
	speedLbl.BackgroundTransparency = 1
	speedLbl.Text = "Autopilot Speed"
	speedLbl.FontFace = FONT_EXTRABOLD
	speedLbl.TextSize = 13
	speedLbl.TextColor3 = COLORS.White
	speedLbl.TextXAlignment = Enum.TextXAlignment.Left
	speedLbl.ZIndex = 4
	speedLbl.Parent = speedRow
	AddTextStroke(speedLbl, COLORS.Black, 1.3)

	local speedDropBtn = Instance.new("TextButton")
	speedDropBtn.Name = "SpeedDropdownBtn"
	speedDropBtn.Size = UDim2.new(0.55, -10, 0, 26)
	speedDropBtn.Position = UDim2.new(0.45, 2, 0.5, -13)
	speedDropBtn.BackgroundColor3 = COLORS.White
	speedDropBtn.BorderSizePixel = 0
	speedDropBtn.Text = Config.SpeedPreset .. "  v"
	speedDropBtn.FontFace = FONT_HEAVY
	speedDropBtn.TextSize = 12
	speedDropBtn.TextColor3 = COLORS.White
	speedDropBtn.AutoButtonColor = false
	speedDropBtn.ZIndex = 4
	speedDropBtn.Parent = speedRow
	AddCorner(speedDropBtn, UDim.new(0, 6))
	AddStroke(speedDropBtn, COLORS.BlueStroke, 1.8, 0)
	AddGradient(speedDropBtn, COLORS.BlueLight, COLORS.BlueDark, 90)
	AddTextStroke(speedDropBtn, COLORS.Black, 1.4)
	AttachButtonFX(speedDropBtn)

	local optionItems = {}
	local function SyncSpeedDropdownVisuals()
		for _, item in ipairs(optionItems) do
			local active = (item.Label == Config.SpeedPreset)
			item.Button.BackgroundColor3 = active and Color3.fromRGB(96, 52, 16) or COLORS.OffCard
			item.Stroke.Color = active and COLORS.GoldBright or COLORS.Black
			item.Button.TextColor3 = active and COLORS.GoldLight or COLORS.White
		end
	end

	for idx, opt in ipairs(SPEED_OPTIONS) do
		local optBtn = Instance.new("TextButton")
		optBtn.Name = "Opt_" .. idx
		optBtn.Size = UDim2.new(1, 0, 0, 28)
		optBtn.BackgroundColor3 = COLORS.OffCard
		optBtn.BorderSizePixel = 0
		optBtn.Text = opt.Label
		optBtn.FontFace = FONT_HEAVY
		optBtn.TextSize = 12
		optBtn.TextColor3 = COLORS.White
		optBtn.AutoButtonColor = false
		optBtn.ZIndex = 31
		optBtn.Parent = dropdownMenu
		AddCorner(optBtn, UDim.new(0, 6))
		local optStroke = AddStroke(optBtn, COLORS.Black, 1.4, 0)
		AddTextStroke(optBtn, COLORS.Black, 1.2)
		table.insert(optionItems, { Label = opt.Label, Button = optBtn, Stroke = optStroke })

		TrackConn(optBtn.Activated:Connect(function()
			Config.SpeedPreset = opt.Label
			speedDropBtn.Text = opt.Label .. "  v"
			SyncSpeedDropdownVisuals()
			SaveSettings()
			CloseDropdown()
			AppendLog("Speed preset set to " .. opt.Label)
		end))
	end
	SyncSpeedDropdownVisuals()

	local function IsPointInGui(guiObj, pos)
		local absPos = guiObj.AbsolutePosition
		local absSize = guiObj.AbsoluteSize
		return pos.X >= absPos.X and pos.X <= absPos.X + absSize.X and pos.Y >= absPos.Y and pos.Y <= absPos.Y + absSize.Y
	end

	TrackConn(UserInputService.InputBegan:Connect(function(input)
		if not dropdownMenu.Visible then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			local insetTopLeft = GuiService:GetGuiInset()
			local pos = Vector2.new(input.Position.X - insetTopLeft.X, input.Position.Y - insetTopLeft.Y)
			if not IsPointInGui(mainFrame, pos) then
				CloseDropdown()
			end
		end
	end))

	TrackConn(speedDropBtn.Activated:Connect(function()
		if dropdownMenu.Visible then
			CloseDropdown()
		else
			SyncSpeedDropdownVisuals()
			local rowPos = speedDropBtn.AbsolutePosition.Y - mainFrame.AbsolutePosition.Y
			local scaleVal = math.max(uiScale.Scale, 0.5)
			local relY = rowPos / scaleVal
			local menuH = dropdownMenu.Size.Y.Offset
			local mainH = mainFrame.Size.Y.Offset
			if relY + 30 + menuH > mainH - 10 then
				dropdownMenu.Position = UDim2.fromOffset(12, math.max(58, relY - menuH - 4))
			else
				dropdownMenu.Position = UDim2.fromOffset(12, relY + 30)
			end
			dropdownBackdrop.Visible = true
			dropdownMenu.Visible = true
		end
	end))

	-- Action Buttons Row
	local actionRow = Instance.new("Frame")
	actionRow.Name = "ActionRow"
	actionRow.Size = UDim2.new(1, 0, 0, 32)
	actionRow.BackgroundTransparency = 1
	actionRow.LayoutOrder = 7
	actionRow.ZIndex = 3
	actionRow.Parent = bodyScroll

	local actionLayout = Instance.new("UIListLayout")
	actionLayout.FillDirection = Enum.FillDirection.Horizontal
	actionLayout.Padding = UDim.new(0, 8)
	actionLayout.Parent = actionRow

	local joinNowBtn = Instance.new("TextButton")
	joinNowBtn.Name = "JoinNowBtn"
	joinNowBtn.Size = UDim2.new(0.5, -4, 1, 0)
	joinNowBtn.BackgroundColor3 = COLORS.White
	joinNowBtn.BorderSizePixel = 0
	joinNowBtn.Text = "Join Race Now"
	joinNowBtn.FontFace = FONT_HEAVY
	joinNowBtn.TextSize = 13
	joinNowBtn.TextColor3 = COLORS.White
	joinNowBtn.AutoButtonColor = false
	joinNowBtn.ZIndex = 4
	joinNowBtn.Parent = actionRow
	AddCorner(joinNowBtn, UDim.new(0, 8))
	AddStroke(joinNowBtn, COLORS.Black, 2, 0)
	AddGradient(joinNowBtn, COLORS.LimeStart, COLORS.LimeEnd, 90)
	AddTextStroke(joinNowBtn, COLORS.Black, 1.5)
	AttachButtonFX(joinNowBtn)

	local verifyBadgeBtn = Instance.new("TextButton")
	verifyBadgeBtn.Name = "VerifyBadgeBtn"
	verifyBadgeBtn.Size = UDim2.new(0.5, -4, 1, 0)
	verifyBadgeBtn.BackgroundColor3 = COLORS.White
	verifyBadgeBtn.BorderSizePixel = 0
	verifyBadgeBtn.Text = "Verify Badge"
	verifyBadgeBtn.FontFace = FONT_HEAVY
	verifyBadgeBtn.TextSize = 13
	verifyBadgeBtn.TextColor3 = COLORS.White
	verifyBadgeBtn.AutoButtonColor = false
	verifyBadgeBtn.ZIndex = 4
	verifyBadgeBtn.Parent = actionRow
	AddCorner(verifyBadgeBtn, UDim.new(0, 8))
	AddStroke(verifyBadgeBtn, COLORS.BlueStroke, 2, 0)
	AddGradient(verifyBadgeBtn, COLORS.BlueLight, COLORS.BlueDark, 90)
	AddTextStroke(verifyBadgeBtn, COLORS.Black, 1.5)
	AttachButtonFX(verifyBadgeBtn)

	TrackConn(joinNowBtn.Activated:Connect(function()
		CloseDropdown()
		task.spawn(RequestEnterRace)
	end))
	TrackConn(verifyBadgeBtn.Activated:Connect(function()
		CloseDropdown()
		TrackThread(task.spawn(function()
			local has = CheckBadgeOwnership(true)
			AppendLog("Badge check: " .. (has and "OWNED" or "NOT OWNED YET"))
		end))
	end))

	-- Activity Log Box
	local logFrame = Instance.new("Frame")
	logFrame.Name = "LogFrame"
	logFrame.Size = UDim2.new(1, 0, 0, 64)
	logFrame.BackgroundColor3 = COLORS.WineCard
	logFrame.BorderSizePixel = 0
	logFrame.LayoutOrder = 8
	logFrame.ZIndex = 3
	logFrame.Parent = bodyScroll
	AddCorner(logFrame, UDim.new(0, 8))
	AddStroke(logFrame, COLORS.WineBorder, 1.5, 0)

	local logText = Instance.new("TextLabel")
	logText.Name = "LogText"
	logText.Size = UDim2.new(1, -12, 1, -8)
	logText.Position = UDim2.fromOffset(6, 4)
	logText.BackgroundTransparency = 1
	logText.Text = ""
	logText.FontFace = FONT_EXTRABOLD
	logText.TextSize = 10
	logText.TextColor3 = COLORS.GoldLight
	logText.TextXAlignment = Enum.TextXAlignment.Left
	logText.TextYAlignment = Enum.TextYAlignment.Top
	logText.TextWrapped = true
	logText.ZIndex = 4
	logText.Parent = logFrame
	AddTextStroke(logText, COLORS.Black, 1)

	local function RefreshLogs()
		local startIdx = math.max(1, #Runtime.Logs - 3)
		local slice = {}
		for i = startIdx, #Runtime.Logs do
			table.insert(slice, Runtime.Logs[i])
		end
		logText.Text = table.concat(slice, "\n")
	end

	local function RefreshUI()
		statusValue.Text = "Status: " .. Runtime.Status
		telemetryLabel.Text = string.format(
			"Wins: %d/%d  |  Lap: %d/%d  |  Place: %s",
			Runtime.Wins,
			Runtime.TargetWins,
			Runtime.CurrentLap,
			Runtime.TotalLaps,
			tostring(Runtime.CurrentPlace)
		)
		local ratio = math.clamp(Runtime.Wins / math.max(Runtime.TargetWins, 1), 0, 1)
		barFill.Size = UDim2.new(ratio, 0, 1, 0)

		for i = 1, 3 do
			local reached = Runtime.Wins >= i
			milestoneChips[i].Check.Visible = reached
			milestoneChips[i].Frame.BackgroundColor3 = reached and Color3.fromRGB(48, 120, 32) or COLORS.OffCard
		end

		if Runtime.HasBadge then
			badgeStatusLabel.Text = "Badge 957768563013093: UNLOCKED (T-Rex Shoulder)"
			badgeStatusLabel.TextColor3 = Color3.fromRGB(130, 255, 110)
		else
			badgeStatusLabel.Text = "Badge 957768563013093: Locked • Need " .. tostring(math.max(0, Runtime.TargetWins - Runtime.Wins)) .. " more win(s)"
			badgeStatusLabel.TextColor3 = COLORS.GoldLight
		end
	end

	Runtime.OnStateChanged = RefreshUI
	Runtime.OnLogAdded = RefreshLogs

	-- Minimize Pill Transition
	local function ApplyMinimizeState()
		CloseDropdown()
		local min = Config.UiMinimized == true
		bodyScroll.Visible = not min
		headerBottomCover.Visible = not min
		minBtn.Text = min and "+" or "-"
		mainFrame.Size = min and MINIMIZED_SIZE or EXPANDED_SIZE
		UpdateResponsiveScale()
	end

	TrackConn(minBtn.Activated:Connect(function()
		Config.UiMinimized = not Config.UiMinimized
		ApplyMinimizeState()
		SaveSettings()
	end))

	TrackConn(closeBtn.Activated:Connect(function()
		CleanupAll()
	end))

	ApplyMinimizeState()
	RefreshUI()
	RefreshLogs()
end

BuildNativeGUI()
AppendLog("Hub initialized. Target Badge: 957768563013093")
