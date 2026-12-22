-- KPop Demon Hunters: Giftsplosion (Gift Rush) Free UGC Automation
-- Credit: FhriiXPloit | YouTube: @FhriiXPloit

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local BadgeService = game:GetService("BadgeService")
local TeleportService = game:GetService("TeleportService")
local okVirtualUser, VirtualUser = pcall(game.GetService, game, "VirtualUser")
if not okVirtualUser then
	VirtualUser = nil
end
local okCoreGui, CoreGui = pcall(game.GetService, game, "CoreGui")
if not okCoreGui then
	CoreGui = nil
end

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
	return
end

local EXPECTED_PLACE_ID = 118806061296143
local GIFTSPLOSION_HUB_PLACE_ID = 132335197074703
if game.PlaceId ~= EXPECTED_PLACE_ID then
	return
end

local SCRIPT_ID = "KPDH_GiftRush_Hub"
local GUI_NAME = "KPDH_GiftRush_UI"
local SETTINGS_FILE = "KPDH_GiftRush_Settings.json"
local DISCORD_INVITE = "https://discord.gg/FhriiXPloit"
local YOUTUBE_CREDIT = "YouTube: @FhriiXPloit"

local DEFAULT_QUEST_CONFIG = {
	DataID = "ChristmasEvent_2026",
	SeasonAttribute = "Christmas",
	StartRemote = "ChristmasQuestStart",
	StartedEntry = "Started",
	BadgeID = 2942979486197394,
	CollectGoal = 15,
	DefeatGoal = 15,
	DefeatUnlockAt = 5,
	DeliverGoal = 15,
}

local ZONE_WARPS = {
	{ Name = "Lobby", WarpKey = "FromHuntrixToStreets", Anchor = Vector3.new(-1369, 10, -142) },
	{ Name = "CityPlaza", WarpKey = "ToHuntrixExterior", Anchor = Vector3.new(-1406, 10, 507) },
	{ Name = "Riverside", WarpKey = "FromRiversideToHuntrix", Anchor = Vector3.new(-1515, 44, -2271) },
}

local TRAVEL_MODES = {
	"Zone Warp + Step",
	"Smooth Tween",
	"Direct Offset",
}

local PREFERRED_WEAPONS = {
	"RumiSword_Black",
	"RumiSword_Blue",
	"RumiSword_Purple",
	"RumiSword",
	"MiraSpear",
	"ZoeyKnife",
}

-- Clean up any prior instance on hot-reload
if type(_G[SCRIPT_ID]) == "table" and type(_G[SCRIPT_ID].Cleanup) == "function" then
	pcall(_G[SCRIPT_ID].Cleanup)
end

local Runtime = {
	Alive = true,
	Connections = {},
	Threads = {},
	ActiveTween = nil,
	ScreenGui = nil,
	StatusText = "Initializing...",
	CurrentTask = "Idle",
	BadgeOwned = false,
	LastBadgeCheck = 0,
	HubPlaceId = nil,
	Rewarded = false,
	TargetCooldowns = {},
	FailCounts = {},
	DemonCooldowns = setmetatable({}, { __mode = "k" }),
	DemonFails = setmetatable({}, { __mode = "k" }),
	LastAttackAt = 0,
	SlashIndex = 1,
	LastAreaSweepAt = 0,
	AreaSweepIdx = 1,
	LastStartAttemptAt = 0,
	HubTeleportAttemptedAt = 0,
	Minimized = false,
	DropdownOpen = false,
}

local Config = {
	AutoStart = true,
	AutoCollectPresents = true,
	AutoDefeatDemons = true,
	AutoDeliverGifts = true,
	AutoHubTeleport = false,
	AntiAFK = true,
	TravelMode = "Zone Warp + Step",
}

local SlashAngles = { -100, 70, -20, 110 }

local function TrackConnection(conn)
	if conn then
		table.insert(Runtime.Connections, conn)
	end
	return conn
end

local function SpawnTracked(fn)
	local co = task.spawn(fn)
	table.insert(Runtime.Threads, co)
	return co
end

local function CancelActiveTween()
	if Runtime.ActiveTween then
		pcall(function()
			Runtime.ActiveTween:Cancel()
		end)
		Runtime.ActiveTween = nil
	end
end

local function LoadSettings()
	if type(isfile) ~= "function" or type(readfile) ~= "function" then
		return
	end
	local existsOk, exists = pcall(isfile, SETTINGS_FILE)
	if not existsOk or not exists then
		return
	end
	pcall(function()
		local raw = readfile(SETTINGS_FILE)
		local decoded = HttpService:JSONDecode(raw)
		if type(decoded) == "table" then
			for key, defaultVal in pairs(Config) do
				local loadedVal = decoded[key]
				if loadedVal ~= nil and type(loadedVal) == type(defaultVal) then
					if key == "TravelMode" then
						for _, mode in ipairs(TRAVEL_MODES) do
							if loadedVal == mode then
								Config[key] = loadedVal
								break
							end
						end
					else
						Config[key] = loadedVal
					end
				end
			end
		end
	end)
end

local function SaveSettings()
	if type(writefile) ~= "function" then
		return
	end
	pcall(function()
		writefile(SETTINGS_FILE, HttpService:JSONEncode(Config))
	end)
end

-- Load saved settings BEFORE any SaveSettings call
LoadSettings()

local function IsUiRootAccessible(root)
	if typeof(root) ~= "Instance" then
		return false
	end
	local okTop = pcall(function()
		local _ = root:FindFirstChild("__UiAccessProbe")
		local probe = Instance.new("Folder")
		probe.Name = "__UiAccessProbe"
		probe.Parent = root
		probe:Destroy()
	end)
	if not okTop then
		return false
	end
	if type(getthreadidentity) == "function" and type(setthreadidentity) == "function" then
		local oldId = getthreadidentity()
		local okId2 = pcall(function()
			setthreadidentity(2)
			local probe = Instance.new("Folder")
			probe.Name = "__UiId2Probe"
			probe.Parent = root
			local _ = probe.Name
			probe:Destroy()
		end)
		pcall(setthreadidentity, oldId)
		if not okId2 then
			return false
		end
	end
	local done, okSpawn = false, false
	task.spawn(function()
		okSpawn = pcall(function()
			local probe = Instance.new("Folder")
			probe.Name = "__UiSpawnProbe"
			probe.Parent = root
			local _ = probe.Name
			probe:Destroy()
		end)
		done = true
	end)
	local t0 = os.clock()
	while not done and (os.clock() - t0) < 0.25 do
		task.wait()
	end
	return okSpawn
end

local function ResolveUiRoot()
	if type(gethui) == "function" then
		local okHui, hui = pcall(gethui)
		if okHui and IsUiRootAccessible(hui) then
			return hui
		end
	end
	if CoreGui and IsUiRootAccessible(CoreGui) then
		return CoreGui
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local function GetQuestConfig()
	local cfg = table.clone(DEFAULT_QUEST_CONFIG)
	local raw = ReplicatedStorage:GetAttribute("FestiveQuests")
	if type(raw) == "string" and #raw > 2 then
		local ok, parsed = pcall(HttpService.JSONDecode, HttpService, raw)
		if ok and type(parsed) == "table" then
			if type(parsed.DataID) == "string" then
				cfg.DataID = parsed.DataID
			end
			if type(parsed.SeasonAttribute) == "string" then
				cfg.SeasonAttribute = parsed.SeasonAttribute
			end
			if type(parsed.StartRemote) == "string" then
				cfg.StartRemote = parsed.StartRemote
			end
			if type(parsed.StartedEntry) == "string" then
				cfg.StartedEntry = parsed.StartedEntry
			end
			if type(parsed.Groups) == "table" and parsed.Groups[1] and tonumber(parsed.Groups[1].BadgeID) then
				cfg.BadgeID = tonumber(parsed.Groups[1].BadgeID)
			end
			if type(parsed.Quests) == "table" then
				for _, q in ipairs(parsed.Quests) do
					if q.ID == "CollectPresents" and tonumber(q.Goal) then
						cfg.CollectGoal = tonumber(q.Goal)
					elseif q.ID == "DefeatDemons" then
						if tonumber(q.Goal) then
							cfg.DefeatGoal = tonumber(q.Goal)
						end
						if tonumber(q.UnlockAt) then
							cfg.DefeatUnlockAt = tonumber(q.UnlockAt)
						end
					elseif q.ID == "DeliverGifts" and tonumber(q.Goal) then
						cfg.DeliverGoal = tonumber(q.Goal)
					end
				end
			end
		end
	end
	return cfg
end

local QuestConfig = GetQuestConfig()

local function GetEventDataFolder()
	local profile = ReplicatedStorage:FindFirstChild(LocalPlayer.Name .. "Profile")
	if not profile then
		return nil
	end
	local eventData = profile:FindFirstChild("EventData")
	if not eventData then
		return nil
	end
	return eventData:FindFirstChild(QuestConfig.DataID)
end

local function ReadEventEntry(entryName)
	local folder = GetEventDataFolder()
	if not folder then
		return 0
	end
	local valObj = folder:FindFirstChild(entryName)
	if valObj and (valObj:IsA("NumberValue") or valObj:IsA("IntValue") or valObj:IsA("ValueBase")) then
		local num = tonumber(valObj.Value)
		if num then
			return num
		end
		if valObj.Value == true then
			return 1
		end
	end
	return 0
end

local function ReadProgressState()
	local started = ReadEventEntry(QuestConfig.StartedEntry)
	local presents = ReadEventEntry("CollectPresents")
	local demons = ReadEventEntry("DefeatDemons")
	local deliver = ReadEventEntry("DeliverGifts")
	local rewarded = ReadEventEntry("GiftRushRewarded")
	local hubPrompted = ReadEventEntry("EventHubPrompted")
	return {
		Started = started,
		CollectPresents = presents,
		DefeatDemons = demons,
		DeliverGifts = deliver,
		Rewarded = rewarded > 0,
		HubPrompted = hubPrompted > 0,
		CanPlayAttr = LocalPlayer:GetAttribute("RobloxChristmasEvent") == true,
		SeasonActive = workspace:GetAttribute(QuestConfig.SeasonAttribute) == true,
	}
end

local function InvokeWithTimeout(remoteFn, timeoutSec, ...)
	if typeof(remoteFn) ~= "Instance" or not remoteFn:IsA("RemoteFunction") then
		return false, "Invalid RemoteFunction"
	end
	local args = table.pack(...)
	local finished = false
	local okCall, res = false, nil
	task.spawn(function()
		okCall, res = pcall(function()
			return remoteFn:InvokeServer(table.unpack(args, 1, args.n))
		end)
		finished = true
	end)
	local t0 = os.clock()
	while Runtime.Alive and not finished and (os.clock() - t0) < (timeoutSec or 5) do
		task.wait(0.05)
	end
	if not finished then
		return false, "InvokeServer timeout"
	end
	return okCall, res
end

local function GetCharacterParts()
	local char = LocalPlayer.Character
	if not char or not char.Parent then
		return nil, nil, nil
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
	if not hum or hum.Health <= 0 or not hrp then
		return nil, nil, nil
	end
	return char, hum, hrp
end

local function WaitForUsableCharacter(maxWait)
	local t0 = os.clock()
	while Runtime.Alive and (os.clock() - t0) < (maxWait or 10) do
		local char, hum, hrp = GetCharacterParts()
		if char and hum and hrp then
			if not char:GetAttribute("Ragdoll") then
				return char, hum, hrp
			end
		end
		task.wait(0.15)
	end
	return GetCharacterParts()
end

local function GetGroundedPosition(targetPos)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local excludes = {}
	if LocalPlayer.Character then
		table.insert(excludes, LocalPlayer.Character)
	end
	local demonsFolder = workspace:FindFirstChild("Demons")
	if demonsFolder then
		table.insert(excludes, demonsFolder)
	end
	params.FilterDescendantsInstances = excludes

	local rayResult = workspace:Raycast(targetPos + Vector3.new(0, 12, 0), Vector3.new(0, -35, 0), params)
	if rayResult and rayResult.Instance and rayResult.Instance.CanCollide then
		return rayResult.Position + Vector3.new(0, 3.2, 0)
	end
	return targetPos + Vector3.new(0, 2.5, 0)
end

local function StreamAround(pos)
	if workspace.StreamingEnabled then
		pcall(function()
			LocalPlayer:RequestStreamAroundAsync(pos)
		end)
	end
end

local function GetNearestWarpForPosition(pos)
	local bestWarp = nil
	local bestDist = math.huge
	for _, entry in ipairs(ZONE_WARPS) do
		local d = (entry.Anchor - pos).Magnitude
		if d < bestDist then
			bestDist = d
			bestWarp = entry
		end
	end
	return bestWarp, bestDist
end

local function MoveToTarget(targetCFrame, stopCheckFn)
	local char, hum, hrp = WaitForUsableCharacter(8)
	if not char or not hrp or not hum then
		return false
	end

	StreamAround(targetCFrame.Position)
	local dist = (hrp.Position - targetCFrame.Position).Magnitude

	if Config.TravelMode == "Zone Warp + Step" and dist > 380 then
		local warpEntry = GetNearestWarpForPosition(targetCFrame.Position)
		if warpEntry then
			local warpRemote = ReplicatedStorage:FindFirstChild("Systems")
				and ReplicatedStorage.Systems:FindFirstChild("Teleport")
				and ReplicatedStorage.Systems.Teleport:FindFirstChild("Warp")
			if warpRemote then
				InvokeWithTimeout(warpRemote, 4, warpEntry.WarpKey)
				task.wait(0.35)
				char, hum, hrp = GetCharacterParts()
				if not hrp then
					return false
				end
				StreamAround(targetCFrame.Position)
				dist = (hrp.Position - targetCFrame.Position).Magnitude
			end
		end
	end

	if Config.TravelMode == "Smooth Tween" and dist > 12 then
		CancelActiveTween()
		local speed = 175
		local duration = math.clamp(dist / speed, 0.18, 3.0)
		local tween = TweenService:Create(
			hrp,
			TweenInfo.new(duration, Enum.EasingStyle.Linear),
			{ CFrame = targetCFrame }
		)
		Runtime.ActiveTween = tween
		local done = false
		local conn = tween.Completed:Connect(function()
			done = true
		end)
		tween:Play()
		while Runtime.Alive and not done do
			if stopCheckFn and stopCheckFn() then
				CancelActiveTween()
				conn:Disconnect()
				return false
			end
			local _, curHum, curHrp = GetCharacterParts()
			if not curHum or not curHrp then
				CancelActiveTween()
				conn:Disconnect()
				return false
			end
			curHrp.AssemblyLinearVelocity = Vector3.zero
			task.wait(0.05)
		end
		conn:Disconnect()
		Runtime.ActiveTween = nil
	else
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.CFrame = targetCFrame
	end

	return true
end

local function IsTargetOnCooldown(key)
	local untilTime = Runtime.TargetCooldowns[key]
	if untilTime and os.clock() < untilTime then
		return true
	end
	return false
end

local function RecordTargetFailure(key, duration)
	local count = (Runtime.FailCounts[key] or 0) + 1
	Runtime.FailCounts[key] = count
	if count >= 2 then
		Runtime.TargetCooldowns[key] = os.clock() + (duration or 8)
		Runtime.FailCounts[key] = 0
	end
end

local function ClearTargetFailure(key)
	Runtime.FailCounts[key] = nil
	Runtime.TargetCooldowns[key] = nil
end

local function IsDemonOnCooldown(demonModel)
	local untilTime = Runtime.DemonCooldowns[demonModel]
	if untilTime and os.clock() < untilTime then
		return true
	end
	return false
end

local function RecordDemonFailure(demonModel, duration)
	local count = (Runtime.DemonFails[demonModel] or 0) + 1
	Runtime.DemonFails[demonModel] = count
	if count >= 2 then
		Runtime.DemonCooldowns[demonModel] = os.clock() + (duration or 8)
		Runtime.DemonFails[demonModel] = 0
	end
end

local function ClearDemonFailure(demonModel)
	Runtime.DemonFails[demonModel] = nil
	Runtime.DemonCooldowns[demonModel] = nil
end

local function GetOwnedMeleeWeapon()
	local char = LocalPlayer.Character
	local currentTool = char and char:FindFirstChild("Properties") and char.Properties:GetAttribute("Tool")
	for _, w in ipairs(PREFERRED_WEAPONS) do
		if currentTool == w then
			return w
		end
	end
	local profile = ReplicatedStorage:FindFirstChild(LocalPlayer.Name .. "Profile")
	local inv = profile and profile:FindFirstChild("Inventory") and profile.Inventory:FindFirstChild("Items")
	if inv then
		for _, w in ipairs(PREFERRED_WEAPONS) do
			if inv:FindFirstChild(w) then
				return w
			end
		end
		for _, item in ipairs(inv:GetChildren()) do
			if item.Name:find("Sword") or item.Name:find("Spear") or item.Name:find("Knife") then
				return item.Name
			end
		end
	end
	return "RumiSword"
end

local function EnsureWeaponEquipped()
	local char = LocalPlayer.Character
	if not char then
		return false
	end
	local props = char:FindFirstChild("Properties")
	if not props then
		return false
	end
	local targetWeapon = GetOwnedMeleeWeapon()
	if props:GetAttribute("Tool") == targetWeapon then
		return true
	end
	local toolsSys = ReplicatedStorage:FindFirstChild("Systems") and ReplicatedStorage.Systems:FindFirstChild("Tools")
	local equipRemote = toolsSys and toolsSys:FindFirstChild("EquipTool")
	if equipRemote and equipRemote:IsA("RemoteEvent") then
		equipRemote:FireServer(targetWeapon)
		local t0 = os.clock()
		while Runtime.Alive and os.clock() - t0 < 1.0 do
			if props:GetAttribute("Tool") == targetWeapon then
				return true
			end
			task.wait(0.08)
		end
	end
	return props:GetAttribute("Tool") ~= nil
end

local function GetActiveGiftRushDemon()
	local char, _, hrp = GetCharacterParts()
	if not char or not hrp then
		return nil
	end
	local bestOwned, bestOwnedDist = nil, math.huge
	local bestAny, bestAnyDist = nil, math.huge

	for _, d in ipairs(CollectionService:GetTagged("%GiftRushDemon")) do
		if d:IsDescendantOf(workspace) and not d:HasTag("Dead") and (d:GetAttribute("Hit") or 1) > 0 then
			if not IsDemonOnCooldown(d) then
				local pp = d.PrimaryPart or d:FindFirstChild("HumanoidRootPart")
				if pp then
					local dist = (pp.Position - hrp.Position).Magnitude
					local hunted = d:GetAttribute("HuntedUserId")
					if hunted == LocalPlayer.UserId then
						if dist < bestOwnedDist then
							bestOwnedDist = dist
							bestOwned = d
						end
					elseif hunted == nil then
						if dist < bestAnyDist then
							bestAnyDist = dist
							bestAny = d
						end
					end
				end
			end
		end
	end
	return bestOwned or bestAny
end

local function GetUncollectedPresents()
	local list = {}
	for _, m in ipairs(CollectionService:GetTagged("%GiftRushPresent")) do
		local entry = m:GetAttribute("PresentEntry")
		if entry and ReadEventEntry(entry) <= 0 and not IsTargetOnCooldown(entry) then
			local pp = m:FindFirstChild("Primary") or m.PrimaryPart
			if pp and m:IsDescendantOf(workspace) then
				table.insert(list, {
					Model = m,
					Part = pp,
					Entry = entry,
					Area = m:GetAttribute("PresentArea") or "Lobby",
				})
			end
		end
	end
	local areaOrder = { Lobby = 1, CityPlaza = 2, Riverside = 3 }
	local _, _, hrp = GetCharacterParts()
	local hrpPos = hrp and hrp.Position or Vector3.zero
	table.sort(list, function(a, b)
		local oa = areaOrder[a.Area] or 9
		local ob = areaOrder[b.Area] or 9
		if oa ~= ob then
			return oa < ob
		end
		return (a.Part.Position - hrpPos).Magnitude < (b.Part.Position - hrpPos).Magnitude
	end)
	return list
end

local function GetUndeliveredFans()
	local list = {}
	local _, _, hrp = GetCharacterParts()
	local hrpPos = hrp and hrp.Position or Vector3.zero
	local tagged = CollectionService:GetTagged("GiftFanReady")
	if #tagged == 0 then
		tagged = CollectionService:GetTagged("%GiftFan")
	end
	for _, fan in ipairs(tagged) do
		if fan:IsA("BasePart") and fan:IsDescendantOf(workspace) then
			local fanId = fan:GetAttribute("FanID")
			if fanId then
				local entry = "DeliveredFan" .. tostring(fanId)
				if ReadEventEntry(entry) <= 0 and not IsTargetOnCooldown(entry) then
					table.insert(list, {
						Part = fan,
						FanID = fanId,
						Entry = entry,
						Dist = (fan.Position - hrpPos).Magnitude,
					})
				end
			end
		end
	end
	table.sort(list, function(a, b)
		return a.Dist < b.Dist
	end)
	return list
end

local function TouchPresent(presentItem)
	local char, _, hrp = WaitForUsableCharacter(6)
	if not char or not hrp then
		return false
	end
	local pp = presentItem.Part
	if not pp or not pp.Parent then
		return false
	end

	local targetCf = CFrame.new(pp.Position.X, pp.Position.Y + 1.5, pp.Position.Z)
	local moved = MoveToTarget(targetCf, function()
		return not Config.AutoCollectPresents
	end)
	if not moved then
		return false
	end

	char, _, hrp = GetCharacterParts()
	if not char or not hrp or not pp.Parent then
		return false
	end

	task.wait(0.22)
	if type(firetouchinterest) == "function" then
		local touchedParts = {}
		for _, part in ipairs(char:GetChildren()) do
			if part:IsA("BasePart") and part.CanTouch then
				table.insert(touchedParts, part)
				pcall(firetouchinterest, part, pp, 0)
			end
		end
		task.wait(0.06)
		for _, part in ipairs(touchedParts) do
			pcall(firetouchinterest, part, pp, 1)
		end
	else
		-- Physical step fallback
		hrp.CFrame = CFrame.new(pp.Position.X, pp.Position.Y + 0.5, pp.Position.Z)
		task.wait(0.25)
	end

	local t0 = os.clock()
	while Runtime.Alive and os.clock() - t0 < 1.1 do
		if ReadEventEntry(presentItem.Entry) > 0 then
			ClearTargetFailure(presentItem.Entry)
			return true
		end
		task.wait(0.1)
	end

	RecordTargetFailure(presentItem.Entry, 6)
	return false
end

local function AttackDemonStep(demonModel)
	local char, _, hrp = WaitForUsableCharacter(6)
	if not char or not hrp then
		return false
	end
	if not EnsureWeaponEquipped() then
		return false
	end
	local pp = demonModel.PrimaryPart or demonModel:FindFirstChild("HumanoidRootPart")
	if not pp or not pp.Parent then
		return false
	end

	local attackRemote = ReplicatedStorage:FindFirstChild("Systems")
		and ReplicatedStorage.Systems:FindFirstChild("Demons")
		and ReplicatedStorage.Systems.Demons:FindFirstChild("AttackDemon")
	if not attackRemote or not attackRemote:IsA("RemoteEvent") then
		return false
	end

	if (hrp.Position - pp.Position).Magnitude > 25 then
		local approachPos = GetGroundedPosition(pp.Position + Vector3.new(0, 0, 5.6))
		local approachCf = CFrame.new(approachPos, Vector3.new(pp.Position.X, approachPos.Y, pp.Position.Z))
		if not MoveToTarget(approachCf, function()
			return not Config.AutoDefeatDemons
		end) then
			return false
		end
		char, _, hrp = GetCharacterParts()
		if not char or not hrp then
			return false
		end
	end

	local tStart = os.clock()
	while Runtime.Alive and Config.AutoDefeatDemons and os.clock() - tStart < 8 do
		if not demonModel.Parent or demonModel:HasTag("Dead") or (demonModel:GetAttribute("Hit") or 0) <= 0 then
			ClearDemonFailure(demonModel)
			return true
		end
		char, _, hrp = GetCharacterParts()
		if not char or not hrp then
			return false
		end
		if char:GetAttribute("Ragdoll") then
			task.wait(0.2)
			continue
		end

		pp = demonModel.PrimaryPart or demonModel:FindFirstChild("HumanoidRootPart")
		if not pp then
			return false
		end

		-- Keep safe ~5.6 stud standoff outside demon melee hit range (< 5 studs)
		local dir = (hrp.Position - pp.Position)
		local flatDir = Vector3.new(dir.X, 0, dir.Z)
		if flatDir.Magnitude < 0.05 then
			flatDir = Vector3.new(0, 0, 1)
		else
			flatDir = flatDir.Unit
		end
		local standPos = GetGroundedPosition(pp.Position + flatDir * 5.6)
		local standCf = CFrame.new(standPos, Vector3.new(pp.Position.X, standPos.Y, pp.Position.Z))
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.CFrame = standCf

		local now = os.clock()
		if now - Runtime.LastAttackAt >= 0.25 then
			Runtime.LastAttackAt = now
			local slashAngle = SlashAngles[Runtime.SlashIndex]
			Runtime.SlashIndex = (Runtime.SlashIndex % #SlashAngles) + 1
			local strikePos = (standCf + standCf.LookVector * 3).Position
			attackRemote:FireServer(strikePos, 6.5, slashAngle)
		end
		task.wait(0.08)
	end

	if demonModel.Parent and not demonModel:HasTag("Dead") and (demonModel:GetAttribute("Hit") or 0) > 0 then
		RecordDemonFailure(demonModel, 5)
		return false
	end
	ClearDemonFailure(demonModel)
	return true
end

local function DeliverGiftToFan(fanItem)
	local char, _, hrp = WaitForUsableCharacter(6)
	if not char or not hrp then
		return false
	end
	local fanPart = fanItem.Part
	if not fanPart or not fanPart.Parent then
		return false
	end

	local standPos = GetGroundedPosition(fanPart.Position + fanPart.CFrame.LookVector * 4.5)
	local standCf = CFrame.new(standPos, Vector3.new(fanPart.Position.X, standPos.Y, fanPart.Position.Z))
	local moved = MoveToTarget(standCf, function()
		return not Config.AutoDeliverGifts
	end)
	if not moved then
		return false
	end

	task.wait(0.25)
	char, _, hrp = GetCharacterParts()
	if not char or not hrp or not fanPart.Parent then
		return false
	end
	if (hrp.Position - fanPart.Position).Magnitude > 11 then
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.CFrame = standCf
		task.wait(0.12)
	end
	local deliverRemote = ReplicatedStorage:FindFirstChild("Remotes")
		and ReplicatedStorage.Remotes:FindFirstChild("DeliverFestiveGift")
	if not deliverRemote then
		return false
	end

	local ok, res = InvokeWithTimeout(deliverRemote, 5, fanPart)
	task.wait(0.25)
	if ok and res then
		ClearTargetFailure(fanItem.Entry)
		return true
	end
	if ReadEventEntry(fanItem.Entry) > 0 then
		ClearTargetFailure(fanItem.Entry)
		return true
	end
	RecordTargetFailure(fanItem.Entry, 10)
	return false
end

local function TryStartGiftRush()
	if os.clock() - Runtime.LastStartAttemptAt < 4 then
		return false
	end
	Runtime.LastStartAttemptAt = os.clock()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local startRemote = remotes and remotes:FindFirstChild(QuestConfig.StartRemote)
	if not startRemote then
		return false
	end
	local ok, res = InvokeWithTimeout(startRemote, 5)
	return ok and res == true
end

local function TryClaimCompletedQuests(state)
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local claimRemote = remotes and remotes:FindFirstChild("ChristmasQuestClaim")
	if not claimRemote then
		return
	end
	if state.CollectPresents >= QuestConfig.CollectGoal and ReadEventEntry("CollectPresentsClaimed") <= 0 then
		InvokeWithTimeout(claimRemote, 4, "CollectPresents")
	end
	if state.DefeatDemons >= QuestConfig.DefeatGoal and ReadEventEntry("DefeatDemonsClaimed") <= 0 then
		InvokeWithTimeout(claimRemote, 4, "DefeatDemons")
	end
	if state.DeliverGifts >= QuestConfig.DeliverGoal and ReadEventEntry("DeliverGiftsClaimed") <= 0 then
		InvokeWithTimeout(claimRemote, 4, "DeliverGifts")
	end
end

local function SweepNextZoneForDemons()
	if os.clock() - Runtime.LastAreaSweepAt < 5.0 then
		return
	end
	Runtime.LastAreaSweepAt = os.clock()
	local zone = ZONE_WARPS[Runtime.AreaSweepIdx]
	Runtime.AreaSweepIdx = (Runtime.AreaSweepIdx % #ZONE_WARPS) + 1
	local warpRemote = ReplicatedStorage:FindFirstChild("Systems")
		and ReplicatedStorage.Systems:FindFirstChild("Teleport")
		and ReplicatedStorage.Systems.Teleport:FindFirstChild("Warp")
	if Config.TravelMode == "Zone Warp + Step" and warpRemote then
		InvokeWithTimeout(warpRemote, 4, zone.WarpKey)
	else
		local ground = GetGroundedPosition(zone.Anchor)
		MoveToTarget(CFrame.new(ground), function()
			return not Config.AutoDefeatDemons
		end)
	end
	local waitStart = os.clock()
	while Runtime.Alive and Config.AutoDefeatDemons and (os.clock() - waitStart) < 1.8 do
		if GetActiveGiftRushDemon() then
			break
		end
		task.wait(0.2)
	end
end

local function CheckBadgeOwnership(force)
	local now = os.clock()
	if not force and (now - Runtime.LastBadgeCheck) < 15 then
		return Runtime.BadgeOwned
	end
	Runtime.LastBadgeCheck = now
	local ok, hasBadge = pcall(function()
		return BadgeService:UserHasBadgeAsync(LocalPlayer.UserId, QuestConfig.BadgeID)
	end)
	if ok then
		Runtime.BadgeOwned = hasBadge == true
	end
	return Runtime.BadgeOwned
end

local function TeleportToGiftsplosionHub()
	SaveSettings()
	local targetPlace = Runtime.HubPlaceId or GIFTSPLOSION_HUB_PLACE_ID
	local ok, err = pcall(function()
		TeleportService:Teleport(targetPlace, LocalPlayer)
	end)
	return ok, err
end

-- Build Game-Native GUI (FestiveEventTracker Honmoon Dark-Indigo + Cyan/Violet Theme)
local UiRefs = {}

local function SafeFont(name, weight, fallback)
	local ok, f = pcall(function()
		return Font.fromName(name, weight or Enum.FontWeight.Bold)
	end)
	if ok and f then
		return f
	end
	return Font.fromEnum(fallback or Enum.Font.GothamBold)
end

local FONT_MICHROMA = SafeFont("Michroma", Enum.FontWeight.Bold, Enum.Font.GothamBold)
local FONT_SARPANCH = SafeFont("Sarpanch", Enum.FontWeight.Bold, Enum.Font.GothamBold)
local FONT_ROBOTO = Font.fromEnum(Enum.Font.GothamMedium)

local function ApplyStroke(parent, color, thickness, transparency)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = thickness or 1.5
	stroke.Transparency = transparency or 0
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = parent
	return stroke
end

local function ApplyTextStroke(parent, color, thickness, transparency)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or Color3.fromHex("#1E005F")
	stroke.Thickness = thickness or 0.8
	stroke.Transparency = transparency or 0.45
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	stroke.Parent = parent
	return stroke
end

local function BuildNativeGui()
	local uiRoot = ResolveUiRoot()
	for _, container in ipairs({ uiRoot, LocalPlayer:FindFirstChild("PlayerGui") }) do
		if typeof(container) == "Instance" then
			pcall(function()
				local existing = container:FindFirstChild(GUI_NAME)
				if existing then
					existing:Destroy()
				end
			end)
		end
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = GUI_NAME
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.IgnoreGuiInset = true

	local vpSize = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	local winW = math.clamp(math.floor(vpSize.X * 0.29), 340, 410)
	local winH = math.clamp(math.floor(vpSize.Y * 0.72), 420, 540)

	local mainFrame = Instance.new("Frame")
	mainFrame.Name = "MainFrame"
	mainFrame.Size = UDim2.fromOffset(winW, winH)
	mainFrame.Position = UDim2.fromOffset(math.max(16, vpSize.X - winW - 24), math.max(16, math.floor((vpSize.Y - winH) / 2)))
	mainFrame.BackgroundColor3 = Color3.fromHex("#140B38")
	mainFrame.BorderSizePixel = 0
	mainFrame.ClipsDescendants = true

	local mainCorner = Instance.new("UICorner")
	mainCorner.CornerRadius = UDim.new(0, 14)
	mainCorner.Parent = mainFrame

	local mainGradient = Instance.new("UIGradient")
	mainGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHex("#283A81")),
		ColorSequenceKeypoint.new(1, Color3.fromHex("#140B38")),
	})
	mainGradient.Rotation = 90
	mainGradient.Parent = mainFrame

	ApplyStroke(mainFrame, Color3.fromHex("#66B8FA"), 2, 0.15)

	local sizeConstraint = Instance.new("UISizeConstraint")
	sizeConstraint.MinSize = Vector2.new(320, 380)
	sizeConstraint.MaxSize = Vector2.new(440, 620)
	sizeConstraint.Parent = mainFrame

	-- Header Bar
	local header = Instance.new("Frame")
	header.Name = "Header"
	header.Size = UDim2.new(1, 0, 0, 44)
	header.BackgroundColor3 = Color3.fromHex("#FFFFFF")
	header.BorderSizePixel = 0
	header.ZIndex = 3
	header.Parent = mainFrame

	local headerCorner = Instance.new("UICorner")
	headerCorner.CornerRadius = UDim.new(0, 14)
	headerCorner.Parent = header

	local headerBottomCover = Instance.new("Frame")
	headerBottomCover.Name = "BottomCover"
	headerBottomCover.Size = UDim2.new(1, 0, 0, 14)
	headerBottomCover.Position = UDim2.new(0, 0, 1, -14)
	headerBottomCover.BackgroundColor3 = Color3.fromHex("#FFFFFF")
	headerBottomCover.BorderSizePixel = 0
	headerBottomCover.ZIndex = 2
	headerBottomCover.Parent = header

	local headerGrad = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHex("#6A6DCD")),
		ColorSequenceKeypoint.new(0.25, Color3.fromHex("#66B8FA")),
		ColorSequenceKeypoint.new(0.5, Color3.fromHex("#74D1EA")),
		ColorSequenceKeypoint.new(0.75, Color3.fromHex("#66B8FA")),
		ColorSequenceKeypoint.new(1, Color3.fromHex("#6A6DCD")),
	})
	local hg1 = Instance.new("UIGradient")
	hg1.Color = headerGrad
	hg1.Parent = header

	local hg2 = Instance.new("UIGradient")
	hg2.Color = headerGrad
	hg2.Parent = headerBottomCover

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Name = "Title"
	titleLabel.Size = UDim2.new(1, -86, 1, 0)
	titleLabel.Position = UDim2.fromOffset(14, 0)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Text = "KPDH GIFT RUSH"
	titleLabel.TextColor3 = Color3.fromHex("#FFFFFF")
	titleLabel.FontFace = FONT_MICHROMA
	titleLabel.TextSize = 15
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.ZIndex = 4
	titleLabel.Parent = header
	ApplyTextStroke(titleLabel, Color3.fromHex("#1E005F"), 0.8, 0.5)

	local minBtn = Instance.new("TextButton")
	minBtn.Name = "MinimizeButton"
	minBtn.Size = UDim2.fromOffset(28, 28)
	minBtn.Position = UDim2.new(1, -66, 0.5, -14)
	minBtn.BackgroundColor3 = Color3.fromHex("#1E005F")
	minBtn.BackgroundTransparency = 0.25
	minBtn.Text = "-"
	minBtn.TextColor3 = Color3.fromHex("#FFFFFF")
	minBtn.FontFace = Font.fromEnum(Enum.Font.GothamBold)
	minBtn.TextSize = 16
	minBtn.AutoButtonColor = true
	minBtn.ZIndex = 5
	minBtn.Parent = header
	local minCorner = Instance.new("UICorner")
	minCorner.CornerRadius = UDim.new(0, 8)
	minCorner.Parent = minBtn
	ApplyStroke(minBtn, Color3.fromHex("#FFFFFF"), 1, 0.5)

	local closeBtn = Instance.new("TextButton")
	closeBtn.Name = "CloseButton"
	closeBtn.Size = UDim2.fromOffset(28, 28)
	closeBtn.Position = UDim2.new(1, -34, 0.5, -14)
	closeBtn.BackgroundColor3 = Color3.fromHex("#D94A64")
	closeBtn.BackgroundTransparency = 0.1
	closeBtn.Text = "X"
	closeBtn.TextColor3 = Color3.fromHex("#FFFFFF")
	closeBtn.FontFace = Font.fromEnum(Enum.Font.GothamBold)
	closeBtn.TextSize = 13
	closeBtn.AutoButtonColor = true
	closeBtn.ZIndex = 5
	closeBtn.Parent = header
	local closeCorner = Instance.new("UICorner")
	closeCorner.CornerRadius = UDim.new(0, 8)
	closeCorner.Parent = closeBtn
	ApplyStroke(closeBtn, Color3.fromHex("#FFFFFF"), 1, 0.5)

	-- Body Container
	local body = Instance.new("Frame")
	body.Name = "Body"
	body.Size = UDim2.new(1, 0, 1, -78)
	body.Position = UDim2.fromOffset(0, 44)
	body.BackgroundTransparency = 1
	body.Parent = mainFrame

	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "Scroll"
	scroll.Size = UDim2.new(1, 0, 1, 0)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroll.ScrollBarThickness = 4
	scroll.ScrollBarImageColor3 = Color3.fromHex("#74D1EA")
	scroll.Parent = body

	local scrollPad = Instance.new("UIPadding")
	scrollPad.PaddingLeft = UDim.new(0, 12)
	scrollPad.PaddingRight = UDim.new(0, 12)
	scrollPad.PaddingTop = UDim.new(0, 10)
	scrollPad.PaddingBottom = UDim.new(0, 18)
	scrollPad.Parent = scroll

	local listLayout = Instance.new("UIListLayout")
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Padding = UDim.new(0, 8)
	listLayout.Parent = scroll

	-- Reward & Status Banner Card
	local banner = Instance.new("Frame")
	banner.Name = "RewardBanner"
	banner.LayoutOrder = 1
	banner.Size = UDim2.new(1, 0, 0, 62)
	banner.BackgroundColor3 = Color3.fromHex("#1E005F")
	banner.BackgroundTransparency = 0.25
	banner.Parent = scroll
	local bannerCorner = Instance.new("UICorner")
	bannerCorner.CornerRadius = UDim.new(0, 10)
	bannerCorner.Parent = banner
	local bannerStroke = ApplyStroke(banner, Color3.fromHex("#FFE960"), 1.5, 0.2)

	local bannerTitle = Instance.new("TextLabel")
	bannerTitle.Size = UDim2.new(1, -16, 0, 20)
	bannerTitle.Position = UDim2.fromOffset(8, 6)
	bannerTitle.BackgroundTransparency = 1
	bannerTitle.Text = "FREE UGC: KPOP PLATINUM VINYL"
	bannerTitle.TextColor3 = Color3.fromHex("#FFE960")
	bannerTitle.FontFace = FONT_SARPANCH
	bannerTitle.TextSize = 13
	bannerTitle.TextXAlignment = Enum.TextXAlignment.Left
	bannerTitle.Parent = banner
	ApplyTextStroke(bannerTitle, Color3.fromHex("#1E005F"), 0.7, 0.45)

	local statusLabel = Instance.new("TextLabel")
	statusLabel.Size = UDim2.new(1, -16, 0, 16)
	statusLabel.Position = UDim2.fromOffset(8, 26)
	statusLabel.BackgroundTransparency = 1
	statusLabel.Text = "State: Standby"
	statusLabel.TextColor3 = Color3.fromHex("#FFFFFF")
	statusLabel.FontFace = FONT_ROBOTO
	statusLabel.TextSize = 12
	statusLabel.TextXAlignment = Enum.TextXAlignment.Left
	statusLabel.TextTruncate = Enum.TextTruncate.AtEnd
	statusLabel.Parent = banner

	local badgeLabel = Instance.new("TextLabel")
	badgeLabel.Size = UDim2.new(1, -16, 0, 15)
	badgeLabel.Position = UDim2.fromOffset(8, 43)
	badgeLabel.BackgroundTransparency = 1
	badgeLabel.Text = "Badge (KPDH Giftsplosion): Pending"
	badgeLabel.TextColor3 = Color3.fromHex("#74D1EA")
	badgeLabel.FontFace = FONT_ROBOTO
	badgeLabel.TextSize = 11
	badgeLabel.TextXAlignment = Enum.TextXAlignment.Left
	badgeLabel.Parent = banner

	local function CreateQuestCard(order, titleText)
		local card = Instance.new("Frame")
		card.LayoutOrder = order
		card.Size = UDim2.new(1, 0, 0, 48)
		card.BackgroundColor3 = Color3.fromHex("#283A81")
		card.BackgroundTransparency = 0.2
		card.Parent = scroll

		local cCorner = Instance.new("UICorner")
		cCorner.CornerRadius = UDim.new(0, 10)
		cCorner.Parent = card

		local cGrad = Instance.new("UIGradient")
		cGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#283A81")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#1E005F")),
		})
		cGrad.Rotation = 90
		cGrad.Parent = card

		local cStroke = ApplyStroke(card, Color3.fromHex("#30217E"), 1.5, 0)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -76, 0, 18)
		lbl.Position = UDim2.fromOffset(10, 5)
		lbl.BackgroundTransparency = 1
		lbl.Text = titleText
		lbl.TextColor3 = Color3.fromHex("#FFFFFF")
		lbl.FontFace = FONT_ROBOTO
		lbl.TextSize = 12
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = card

		local countLbl = Instance.new("TextLabel")
		countLbl.Size = UDim2.new(0, 62, 0, 18)
		countLbl.Position = UDim2.new(1, -70, 0, 5)
		countLbl.BackgroundTransparency = 1
		countLbl.Text = "0/15"
		countLbl.TextColor3 = Color3.fromHex("#FFE960")
		countLbl.FontFace = FONT_ROBOTO
		countLbl.TextSize = 12
		countLbl.TextXAlignment = Enum.TextXAlignment.Right
		countLbl.Parent = card

		local barBg = Instance.new("Frame")
		barBg.Size = UDim2.new(1, -20, 0, 14)
		barBg.Position = UDim2.fromOffset(10, 27)
		barBg.BackgroundColor3 = Color3.fromHex("#30217E")
		barBg.BackgroundTransparency = 0.4
		barBg.ClipsDescendants = true
		barBg.Parent = card
		local bgCorner = Instance.new("UICorner")
		bgCorner.CornerRadius = UDim.new(0, 99)
		bgCorner.Parent = barBg
		ApplyStroke(barBg, Color3.fromHex("#30217E"), 1.2, 0.2)

		local barFill = Instance.new("Frame")
		barFill.Size = UDim2.new(0, 0, 1, 0)
		barFill.BackgroundColor3 = Color3.fromHex("#FFFFFF")
		barFill.BorderSizePixel = 0
		barFill.Parent = barBg
		local fillCorner = Instance.new("UICorner")
		fillCorner.CornerRadius = UDim.new(0, 99)
		fillCorner.Parent = barFill
		local fillGrad = Instance.new("UIGradient")
		fillGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#6A6DCD")),
			ColorSequenceKeypoint.new(0.5, Color3.fromHex("#66B8FA")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#74D1EA")),
		})
		fillGrad.Parent = barFill

		return {
			Card = card,
			Stroke = cStroke,
			CountLabel = countLbl,
			Fill = barFill,
			FillGrad = fillGrad,
		}
	end

	local questCards = {
		Presents = CreateQuestCard(2, "1. Collect Lost Presents"),
		Demons = CreateQuestCard(3, "2. Defeat Gift Rush Demons"),
		Fans = CreateQuestCard(4, "3. Deliver Gifts to Fans"),
	}

	-- Section Header: Controls
	local ctrlHeader = Instance.new("TextLabel")
	ctrlHeader.LayoutOrder = 5
	ctrlHeader.Size = UDim2.new(1, 0, 0, 18)
	ctrlHeader.BackgroundTransparency = 1
	ctrlHeader.Text = "AUTOMATION CONTROLS"
	ctrlHeader.TextColor3 = Color3.fromHex("#74D1EA")
	ctrlHeader.FontFace = FONT_SARPANCH
	ctrlHeader.TextSize = 12
	ctrlHeader.TextXAlignment = Enum.TextXAlignment.Left
	ctrlHeader.Parent = scroll

	local toggleRefreshers = {}

	local function CreateToggleRow(order, labelText, configKey)
		local row = Instance.new("Frame")
		row.LayoutOrder = order
		row.Size = UDim2.new(1, 0, 0, 34)
		row.BackgroundColor3 = Color3.fromHex("#1E005F")
		row.BackgroundTransparency = 0.35
		row.Parent = scroll
		local rCorner = Instance.new("UICorner")
		rCorner.CornerRadius = UDim.new(0, 9)
		rCorner.Parent = row
		ApplyStroke(row, Color3.fromHex("#30217E"), 1.2, 0.1)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -78, 1, 0)
		lbl.Position = UDim2.fromOffset(10, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = labelText
		lbl.TextColor3 = Color3.fromHex("#FFFFFF")
		lbl.FontFace = FONT_ROBOTO
		lbl.TextSize = 12
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = row

		local pill = Instance.new("TextButton")
		pill.Size = UDim2.fromOffset(58, 22)
		pill.Position = UDim2.new(1, -66, 0.5, -11)
		pill.TextSize = 11
		pill.FontFace = Font.fromEnum(Enum.Font.GothamBold)
		pill.AutoButtonColor = true
		pill.Parent = row
		local pCorner = Instance.new("UICorner")
		pCorner.CornerRadius = UDim.new(0, 99)
		pCorner.Parent = pill

		local function refresh()
			local on = Config[configKey] == true
			pill.Text = on and "ON" or "OFF"
			pill.BackgroundColor3 = on and Color3.fromHex("#81E0A8") or Color3.fromHex("#30217E")
			pill.TextColor3 = on and Color3.fromHex("#007169") or Color3.fromHex("#A9AFAC")
		end
		refresh()
		toggleRefreshers[configKey] = refresh

		TrackConnection(pill.Activated:Connect(function()
			Config[configKey] = not Config[configKey]
			refresh()
			SaveSettings()
		end))

		return row
	end

	CreateToggleRow(6, "Auto Start Gift Rush", "AutoStart")
	CreateToggleRow(7, "Auto Collect Presents", "AutoCollectPresents")
	CreateToggleRow(8, "Auto Defeat Demons", "AutoDefeatDemons")
	CreateToggleRow(9, "Auto Deliver Gifts", "AutoDeliverGifts")
	CreateToggleRow(10, "Auto Teleport to Hub on Complete", "AutoHubTeleport")
	CreateToggleRow(11, "Anti-AFK Protection", "AntiAFK")

	-- Interactive Dropdown for Travel Mode
	local ddFrame = Instance.new("Frame")
	ddFrame.Name = "TravelDropdown"
	ddFrame.LayoutOrder = 12
	ddFrame.Size = UDim2.new(1, 0, 0, 36)
	ddFrame.BackgroundColor3 = Color3.fromHex("#1E005F")
	ddFrame.BackgroundTransparency = 0.35
	ddFrame.Parent = scroll
	local ddCorner = Instance.new("UICorner")
	ddCorner.CornerRadius = UDim.new(0, 9)
	ddCorner.Parent = ddFrame
	ApplyStroke(ddFrame, Color3.fromHex("#30217E"), 1.2, 0.1)

	local ddTitle = Instance.new("TextLabel")
	ddTitle.Size = UDim2.new(0.45, 0, 1, 0)
	ddTitle.Position = UDim2.fromOffset(10, 0)
	ddTitle.BackgroundTransparency = 1
	ddTitle.Text = "Travel Mode"
	ddTitle.TextColor3 = Color3.fromHex("#FFFFFF")
	ddTitle.FontFace = FONT_ROBOTO
	ddTitle.TextSize = 12
	ddTitle.TextXAlignment = Enum.TextXAlignment.Left
	ddTitle.Parent = ddFrame

	local ddBtn = Instance.new("TextButton")
	ddBtn.Size = UDim2.new(0.52, -10, 0, 24)
	ddBtn.Position = UDim2.new(0.48, 0, 0.5, -12)
	ddBtn.BackgroundColor3 = Color3.fromHex("#283A81")
	ddBtn.Text = Config.TravelMode .. " v"
	ddBtn.TextColor3 = Color3.fromHex("#74D1EA")
	ddBtn.FontFace = FONT_ROBOTO
	ddBtn.TextSize = 11
	ddBtn.AutoButtonColor = true
	ddBtn.Parent = ddFrame
	local ddbCorner = Instance.new("UICorner")
	ddbCorner.CornerRadius = UDim.new(0, 7)
	ddbCorner.Parent = ddBtn
	ApplyStroke(ddBtn, Color3.fromHex("#66B8FA"), 1, 0.35)

	-- Dropdown Overlay Menu inside mainFrame
	local ddOverlay = Instance.new("TextButton")
	ddOverlay.Name = "DropdownOverlay"
	ddOverlay.Size = UDim2.fromScale(1, 1)
	ddOverlay.BackgroundTransparency = 1
	ddOverlay.Text = ""
	ddOverlay.Visible = false
	ddOverlay.ZIndex = 20
	ddOverlay.Parent = mainFrame

	local ddMenu = Instance.new("Frame")
	ddMenu.Name = "DropdownMenu"
	ddMenu.Size = UDim2.fromOffset(180, #TRAVEL_MODES * 28 + 8)
	ddMenu.BackgroundColor3 = Color3.fromHex("#140B38")
	ddMenu.ZIndex = 21
	ddMenu.Parent = ddOverlay
	local ddmCorner = Instance.new("UICorner")
	ddmCorner.CornerRadius = UDim.new(0, 8)
	ddmCorner.Parent = ddMenu
	ApplyStroke(ddMenu, Color3.fromHex("#74D1EA"), 1.5, 0.1)

	local ddmLayout = Instance.new("UIListLayout")
	ddmLayout.Padding = UDim.new(0, 2)
	ddmLayout.Parent = ddMenu
	local ddmPad = Instance.new("UIPadding")
	ddmPad.PaddingTop = UDim.new(0, 4)
	ddmPad.PaddingLeft = UDim.new(0, 4)
	ddmPad.PaddingRight = UDim.new(0, 4)
	ddmPad.Parent = ddMenu

	local function CloseDropdown()
		Runtime.DropdownOpen = false
		ddOverlay.Visible = false
		ddBtn.Text = Config.TravelMode .. " v"
	end

	local optionButtons = {}
	for _, modeName in ipairs(TRAVEL_MODES) do
		local optBtn = Instance.new("TextButton")
		optBtn.Size = UDim2.new(1, 0, 0, 26)
		optBtn.BackgroundColor3 = Color3.fromHex("#283A81")
		optBtn.BackgroundTransparency = (Config.TravelMode == modeName) and 0.15 or 0.7
		optBtn.Text = modeName
		optBtn.TextColor3 = (Config.TravelMode == modeName) and Color3.fromHex("#81E0A8") or Color3.fromHex("#FFFFFF")
		optBtn.FontFace = FONT_ROBOTO
		optBtn.TextSize = 11
		optBtn.ZIndex = 22
		optBtn.Parent = ddMenu
		local oc = Instance.new("UICorner")
		oc.CornerRadius = UDim.new(0, 6)
		oc.Parent = optBtn
		optionButtons[modeName] = optBtn

		TrackConnection(optBtn.Activated:Connect(function()
			Config.TravelMode = modeName
			SaveSettings()
			for mName, btn in pairs(optionButtons) do
				local sel = (mName == modeName)
				btn.BackgroundTransparency = sel and 0.15 or 0.7
				btn.TextColor3 = sel and Color3.fromHex("#81E0A8") or Color3.fromHex("#FFFFFF")
			end
			CloseDropdown()
		end))
	end

	TrackConnection(scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		if Runtime.DropdownOpen then
			CloseDropdown()
		end
	end))

	TrackConnection(ddOverlay.Activated:Connect(CloseDropdown))
	TrackConnection(ddBtn.Activated:Connect(function()
		if Runtime.DropdownOpen then
			CloseDropdown()
			return
		end
		Runtime.DropdownOpen = true
		local menuW = math.max(150, math.floor(ddBtn.AbsoluteSize.X))
		local menuH = #TRAVEL_MODES * 28 + 8
		ddMenu.Size = UDim2.fromOffset(menuW, menuH)
		local absBtn = ddBtn.AbsolutePosition
		local absMain = mainFrame.AbsolutePosition
		local relX = math.clamp(absBtn.X - absMain.X, 8, math.max(8, mainFrame.AbsoluteSize.X - menuW - 8))
		local relY = absBtn.Y - absMain.Y + ddBtn.AbsoluteSize.Y + 4
		if relY + menuH > mainFrame.AbsoluteSize.Y - 12 then
			relY = math.max(48, absBtn.Y - absMain.Y - menuH - 4)
		end
		ddMenu.Position = UDim2.fromOffset(relX, relY)
		ddBtn.Text = Config.TravelMode .. " ^"
		ddOverlay.Visible = true
	end))

	-- Action Buttons Row (Hub Teleport + Copy Discord)
	local hubBtn = Instance.new("TextButton")
	hubBtn.Name = "HubTeleportButton"
	hubBtn.LayoutOrder = 13
	hubBtn.Size = UDim2.new(1, 0, 0, 34)
	hubBtn.BackgroundColor3 = Color3.fromHex("#30217E")
	hubBtn.Text = "WAITING FOR QUEST COMPLETION"
	hubBtn.TextColor3 = Color3.fromHex("#A9AFAC")
	hubBtn.FontFace = Font.fromEnum(Enum.Font.GothamBold)
	hubBtn.TextSize = 12
	hubBtn.AutoButtonColor = true
	hubBtn.Parent = scroll
	local hbCorner = Instance.new("UICorner")
	hbCorner.CornerRadius = UDim.new(0, 10)
	hbCorner.Parent = hubBtn
	local hbStroke = ApplyStroke(hubBtn, Color3.fromHex("#66B8FA"), 1.5, 0.4)

	TrackConnection(hubBtn.Activated:Connect(function()
		local st = ReadProgressState()
		local doneAll = st.CollectPresents >= QuestConfig.CollectGoal
			and st.DefeatDemons >= QuestConfig.DefeatGoal
			and st.DeliverGifts >= QuestConfig.DeliverGoal
		if Runtime.HubPlaceId or Runtime.BadgeOwned or doneAll then
			TeleportToGiftsplosionHub()
		end
	end))

	-- Footer Bar (Credit + Discord)
	local footer = Instance.new("Frame")
	footer.Name = "Footer"
	footer.Size = UDim2.new(1, 0, 0, 34)
	footer.Position = UDim2.new(0, 0, 1, -34)
	footer.BackgroundColor3 = Color3.fromHex("#12082E")
	footer.BorderSizePixel = 0
	footer.Parent = mainFrame

	local creditLbl = Instance.new("TextLabel")
	creditLbl.Size = UDim2.new(1, -110, 1, 0)
	creditLbl.Position = UDim2.fromOffset(12, 0)
	creditLbl.BackgroundTransparency = 1
	creditLbl.Text = YOUTUBE_CREDIT
	creditLbl.TextColor3 = Color3.fromHex("#A9AFAC")
	creditLbl.FontFace = FONT_ROBOTO
	creditLbl.TextSize = 11
	creditLbl.TextXAlignment = Enum.TextXAlignment.Left
	creditLbl.Parent = footer

	local discordBtn = Instance.new("TextButton")
	discordBtn.Size = UDim2.fromOffset(92, 22)
	discordBtn.Position = UDim2.new(1, -102, 0.5, -11)
	discordBtn.BackgroundColor3 = Color3.fromHex("#5865F2")
	discordBtn.Text = "Copy Discord"
	discordBtn.TextColor3 = Color3.fromHex("#FFFFFF")
	discordBtn.FontFace = FONT_ROBOTO
	discordBtn.TextSize = 11
	discordBtn.AutoButtonColor = true
	discordBtn.Parent = footer
	local discCorner = Instance.new("UICorner")
	discCorner.CornerRadius = UDim.new(0, 6)
	discCorner.Parent = discordBtn

	TrackConnection(discordBtn.Activated:Connect(function()
		local copyFn = (type(setclipboard) == "function" and setclipboard)
			or (type(toclipboard) == "function" and toclipboard)
		if copyFn then
			pcall(copyFn, DISCORD_INVITE)
			discordBtn.Text = "Copied!"
		else
			discordBtn.Text = "No Clipboard"
		end
		task.delay(1.5, function()
			if Runtime.Alive and discordBtn.Parent then
				discordBtn.Text = "Copy Discord"
			end
		end)
	end))

	local function ClampWindowToViewport(targetW, targetH)
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local w = targetW or mainFrame.AbsoluteSize.X
		local h = targetH or mainFrame.AbsoluteSize.Y
		local clampedX = math.clamp(mainFrame.Position.X.Offset, 0, math.max(0, vp.X - w))
		local clampedY = math.clamp(mainFrame.Position.Y.Offset, 0, math.max(0, vp.Y - h))
		mainFrame.Position = UDim2.fromOffset(clampedX, clampedY)
	end

	-- Seamless Minimize / Collapse logic (updates UISizeConstraint + CornerCover)
	local expandedSize = UDim2.fromOffset(winW, winH)
	TrackConnection(minBtn.Activated:Connect(function()
		CloseDropdown()
		Runtime.Minimized = not Runtime.Minimized
		if Runtime.Minimized then
			expandedSize = mainFrame.Size
			sizeConstraint.MinSize = Vector2.new(260, 44)
			body.Visible = false
			footer.Visible = false
			headerBottomCover.Visible = false
			minBtn.Text = "+"
			mainFrame.Size = UDim2.fromOffset(mainFrame.AbsoluteSize.X, 44)
		else
			sizeConstraint.MinSize = Vector2.new(320, 380)
			body.Visible = true
			footer.Visible = true
			headerBottomCover.Visible = true
			minBtn.Text = "-"
			mainFrame.Size = expandedSize
			ClampWindowToViewport(expandedSize.X.Offset, expandedSize.Y.Offset)
		end
	end))

	TrackConnection(closeBtn.Activated:Connect(function()
		if type(_G[SCRIPT_ID]) == "table" and type(_G[SCRIPT_ID].Cleanup) == "function" then
			_G[SCRIPT_ID].Cleanup()
		end
	end))

	-- Header Dragging (Mouse + Touch)
	local dragging = false
	local dragStart = Vector2.zero
	local frameStart = UDim2.new()
	TrackConnection(header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = Vector2.new(input.Position.X, input.Position.Y)
			frameStart = mainFrame.Position
		end
	end))
	TrackConnection(UserInputService.InputChanged:Connect(function(input)
		if not dragging then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStart
			local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
			local newX = math.clamp(frameStart.X.Offset + delta.X, 0, math.max(0, vp.X - mainFrame.AbsoluteSize.X))
			local newY = math.clamp(frameStart.Y.Offset + delta.Y, 0, math.max(0, vp.Y - mainFrame.AbsoluteSize.Y))
			mainFrame.Position = UDim2.fromOffset(newX, newY)
		end
	end))
	TrackConnection(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))

	local camConn = nil
	local function BindCameraViewport()
		if camConn then
			pcall(function()
				camConn:Disconnect()
			end)
			camConn = nil
		end
		local cam = workspace.CurrentCamera
		if cam then
			camConn = TrackConnection(cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
				if mainFrame.Parent then
					ClampWindowToViewport()
				end
			end))
		end
	end
	BindCameraViewport()
	TrackConnection(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(BindCameraViewport))

	mainFrame.Parent = screenGui
	local okParent = pcall(function()
		screenGui.Parent = uiRoot
	end)
	if not okParent then
		screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	end

	Runtime.ScreenGui = screenGui
	UiRefs = {
		StatusLabel = statusLabel,
		BadgeLabel = badgeLabel,
		BannerStroke = bannerStroke,
		QuestCards = questCards,
		HubButton = hubBtn,
		HubStroke = hbStroke,
		ToggleRefreshers = toggleRefreshers,
	}
end

local function UpdateQuestCard(cardRef, current, goal)
	if not cardRef then
		return
	end
	local clamped = math.min(current, goal)
	local ratio = goal > 0 and math.clamp(clamped / goal, 0, 1) or 0
	cardRef.CountLabel.Text = string.format("%d/%d", clamped, goal)
	cardRef.Fill.Size = UDim2.new(ratio, 0, 1, 0)
	local done = clamped >= goal
	cardRef.Stroke.Color = done and Color3.fromHex("#81E0A8") or Color3.fromHex("#30217E")
	if done then
		cardRef.FillGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#81E0A8")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#00C48C")),
		})
	else
		cardRef.FillGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#6A6DCD")),
			ColorSequenceKeypoint.new(0.5, Color3.fromHex("#66B8FA")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#74D1EA")),
		})
	end
end

local function RefreshUI(state)
	if not Runtime.ScreenGui or not Runtime.ScreenGui.Parent then
		return
	end
	local isActive = Config.AutoStart or Config.AutoCollectPresents or Config.AutoDefeatDemons or Config.AutoDeliverGifts
	local aggStatus = isActive and Runtime.CurrentTask or "Standby / Idle"
	UiRefs.StatusLabel.Text = "Status: " .. aggStatus

	UpdateQuestCard(UiRefs.QuestCards.Presents, state.CollectPresents, QuestConfig.CollectGoal)
	UpdateQuestCard(UiRefs.QuestCards.Demons, state.DefeatDemons, QuestConfig.DefeatGoal)
	UpdateQuestCard(UiRefs.QuestCards.Fans, state.DeliverGifts, QuestConfig.DeliverGoal)

	local allDone = state.CollectPresents >= QuestConfig.CollectGoal
		and state.DefeatDemons >= QuestConfig.DefeatGoal
		and state.DeliverGifts >= QuestConfig.DeliverGoal

	if Runtime.BadgeOwned then
		UiRefs.BadgeLabel.Text = "Badge (KPDH Giftsplosion): EARNED! Free UGC Ready in Hub"
		UiRefs.BadgeLabel.TextColor3 = Color3.fromHex("#81E0A8")
		UiRefs.BannerStroke.Color = Color3.fromHex("#81E0A8")
	elseif allDone then
		UiRefs.BadgeLabel.Text = "Badge (KPDH Giftsplosion): Verifying..."
		UiRefs.BadgeLabel.TextColor3 = Color3.fromHex("#FFE960")
	else
		UiRefs.BadgeLabel.Text = "Badge (KPDH Giftsplosion): Complete 3/3 Quests"
		UiRefs.BadgeLabel.TextColor3 = Color3.fromHex("#74D1EA")
	end

	if Runtime.HubPlaceId or Runtime.BadgeOwned or allDone then
		UiRefs.HubButton.Text = "TELEPORT TO GIFTSPLOSION HUB"
		UiRefs.HubButton.BackgroundColor3 = Color3.fromHex("#81E0A8")
		UiRefs.HubButton.TextColor3 = Color3.fromHex("#007169")
		UiRefs.HubStroke.Color = Color3.fromHex("#FFFFFF")
	else
		UiRefs.HubButton.Text = "IN PROGRESS (" .. tostring(
			(state.CollectPresents >= QuestConfig.CollectGoal and 1 or 0)
			+ (state.DefeatDemons >= QuestConfig.DefeatGoal and 1 or 0)
			+ (state.DeliverGifts >= QuestConfig.DeliverGoal and 1 or 0)
		) .. "/3 QUESTS)"
		UiRefs.HubButton.BackgroundColor3 = Color3.fromHex("#30217E")
		UiRefs.HubButton.TextColor3 = Color3.fromHex("#A9AFAC")
	end
end

-- FestiveQuests attribute listener (handles late replication)
TrackConnection(ReplicatedStorage:GetAttributeChangedSignal("FestiveQuests"):Connect(function()
	QuestConfig = GetQuestConfig()
end))

-- EventHubPrompt listener (captures Hub PlaceId when all 3 quests finish)
SpawnTracked(function()
	local remotes = ReplicatedStorage:WaitForChild("Remotes", 15)
	local eventHubRemote = remotes and remotes:WaitForChild("EventHubPrompt", 15)
	if eventHubRemote and eventHubRemote:IsA("RemoteEvent") and Runtime.Alive then
		TrackConnection(eventHubRemote.OnClientEvent:Connect(function(placeId)
			if tonumber(placeId) then
				Runtime.HubPlaceId = tonumber(placeId)
				if Config.AutoHubTeleport and Runtime.Alive then
					Runtime.HubTeleportAttemptedAt = os.clock()
					TeleportToGiftsplosionHub()
				end
			end
		end))
	end
end)

-- Anti-AFK listener
TrackConnection(LocalPlayer.Idled:Connect(function()
	if not Runtime.Alive or not Config.AntiAFK or not VirtualUser then
		return
	end
	pcall(function()
		VirtualUser:CaptureController()
		VirtualUser:ClickButton2(Vector2.zero)
	end)
end))

-- Build UI and start reactive refresh + automation loop
BuildNativeGui()

-- Re-sync UI toggles from loaded Config
for _, refresher in pairs(UiRefs.ToggleRefreshers) do
	refresher()
end

SpawnTracked(function()
	RefreshUI(ReadProgressState())
	CheckBadgeOwnership(true)
	while Runtime.Alive do
		local state = ReadProgressState()
		local allDone = state.CollectPresents >= QuestConfig.CollectGoal
			and state.DefeatDemons >= QuestConfig.DefeatGoal
			and state.DeliverGifts >= QuestConfig.DeliverGoal
		if allDone and not Runtime.BadgeOwned then
			CheckBadgeOwnership(false)
		end
		RefreshUI(state)
		task.wait(0.35)
	end
end)

SpawnTracked(function()
	while Runtime.Alive do
		local state = ReadProgressState()

		if not state.SeasonActive then
			Runtime.CurrentTask = "Christmas event inactive"
			task.wait(1.0)
			continue
		end

		local allDone = state.CollectPresents >= QuestConfig.CollectGoal
			and state.DefeatDemons >= QuestConfig.DefeatGoal
			and state.DeliverGifts >= QuestConfig.DeliverGoal

		if allDone then
			TryClaimCompletedQuests(state)
			CheckBadgeOwnership(false)
			if Runtime.BadgeOwned then
				Runtime.CurrentTask = "Completed! Free UGC unlocked via Badge"
				if Config.AutoHubTeleport and (os.clock() - Runtime.HubTeleportAttemptedAt) > 12 then
					Runtime.HubTeleportAttemptedAt = os.clock()
					TeleportToGiftsplosionHub()
				end
			else
				Runtime.CurrentTask = "Quests 3/3 done, confirming badge..."
			end
			task.wait(1.5)
			continue
		end

		-- Step 1: Start Gift Rush if not started
		if state.Started <= 0 then
			if Config.AutoStart then
				Runtime.CurrentTask = "Starting Gift Rush..."
				TryStartGiftRush()
				task.wait(0.6)
				continue
			else
				Runtime.CurrentTask = "Waiting for Gift Rush start"
				task.wait(0.6)
				continue
			end
		end

		-- Priority interrupt: if a Gift Rush Demon is active and DefeatDemons < Goal, fight it
		if Config.AutoDefeatDemons and state.DefeatDemons < QuestConfig.DefeatGoal then
			local demon = GetActiveGiftRushDemon()
			if demon then
				Runtime.CurrentTask = string.format("Fighting Gift Rush Demon (%d/%d)", state.DefeatDemons, QuestConfig.DefeatGoal)
				AttackDemonStep(demon)
				task.wait(0.15)
				continue
			end
		end

		-- Step 2: Collect Lost Presents
		if Config.AutoCollectPresents and state.CollectPresents < QuestConfig.CollectGoal then
			local presents = GetUncollectedPresents()
			if #presents > 0 then
				Runtime.CurrentTask = string.format("Collecting present (%d/%d) [%s]", state.CollectPresents, QuestConfig.CollectGoal, presents[1].Area)
				TouchPresent(presents[1])
				task.wait(0.15)
				continue
			end
		end

		-- Step 3: Deliver Gifts to Fans (unlocks once CollectPresents >= 15 and DefeatDemons >= 5)
		local deliverUnlocked = state.CollectPresents >= QuestConfig.CollectGoal
			and state.DefeatDemons >= QuestConfig.DefeatUnlockAt
		if Config.AutoDeliverGifts and deliverUnlocked and state.DeliverGifts < QuestConfig.DeliverGoal then
			local fans = GetUndeliveredFans()
			if #fans > 0 then
				Runtime.CurrentTask = string.format("Delivering gift to fan (%d/%d)", state.DeliverGifts, QuestConfig.DeliverGoal)
				DeliverGiftToFan(fans[1])
				task.wait(0.25)
				continue
			end
		end

		-- Step 4: Sweep zones to trigger remaining Gift Rush Demon spawns
		if Config.AutoDefeatDemons and state.DefeatDemons < QuestConfig.DefeatGoal then
			Runtime.CurrentTask = string.format("Searching zones for Demons (%d/%d)", state.DefeatDemons, QuestConfig.DefeatGoal)
			SweepNextZoneForDemons()
			task.wait(0.5)
			continue
		end

		Runtime.CurrentTask = "Waiting for next objective"
		task.wait(0.4)
	end
end)

_G[SCRIPT_ID] = {
	Cleanup = function()
		Runtime.Alive = false
		SaveSettings()
		CancelActiveTween()
		for _, conn in ipairs(Runtime.Connections) do
			pcall(function()
				conn:Disconnect()
			end)
		end
		table.clear(Runtime.Connections)
		local running = coroutine.running()
		for _, co in ipairs(Runtime.Threads) do
			if co ~= running then
				pcall(task.cancel, co)
			end
		end
		table.clear(Runtime.Threads)
		if Runtime.ScreenGui then
			pcall(function()
				Runtime.ScreenGui:Destroy()
			end)
			Runtime.ScreenGui = nil
		end
		_G[SCRIPT_ID] = nil
	end,
}
