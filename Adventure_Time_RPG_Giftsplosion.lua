--[[
    [❄️] Adventure Time RPG — Giftsplosion 2026 Free UGC Automation ("BMO Shoulder Pal")
    Target UniverseId : 10578076062
    Target BadgeId    : 54561314143347 ("Giftsplosion!" -> BMO Shoulder Pal Free UGC)
    Credit            : @FhriiXPloit (YouTube)

    Verified Acquisition Path:
      - Collect 3 Presents of Ooo ("PresentOfOoo" tag / ProximityPrompt) across Adventures:
          * Adventure_MountCragdor (98923127526381, Lv1 unlocked):
              - PresentOfOoo_01 (DayIndex 1) @ (255.31, 50.00, -352.79)
              - PresentOfOoo_07 (DayIndex 7) @ (180.75, 46.00, 850.76)
          * Adventure_ZombieCandyKingdom (85639533288143, Lv1 unlocked):
              - PresentOfOoo_04 (DayIndex 4) @ (305.19, -7.48, -763.35)
              - PresentOfOoo_06 (DayIndex 6) @ (611.98, -26.00, -602.90)
      - Plus dynamic CollectionService + RequestStreamAroundAsync scanning across any Adventure.
      - Earning 3 Presents automatically awards Badge 54561314143347 -> BMO Shoulder Pal UGC.
]]

-- ============================================================================
-- 0. UNIVERSE GUARD & SINGLE-INSTANCE TEARDOWN
-- ============================================================================
local TARGET_GAME_ID = 10578076062
local HUB_PLACE_ID = 118915268278945

if game.GameId ~= TARGET_GAME_ID then
    local now = os.clock()
    if _G.__AT_RPG_AUTOJOIN_TS__ and (now - _G.__AT_RPG_AUTOJOIN_TS__) < 10 then
        return
    end
    _G.__AT_RPG_AUTOJOIN_TS__ = now

    warn("[AdventureTime-UGC] Wrong game universe (" .. tostring(game.GameId) .. "); auto-joining [❄️] Adventure Time RPG (PlaceId " .. tostring(HUB_PLACE_ID) .. ")...")

    local PlayersSvc = game:GetService("Players")
    local TeleportSvc = game:GetService("TeleportService")
    local lp = PlayersSvc.LocalPlayer or PlayersSvc.PlayerAdded:Wait()

    local failConn
    failConn = TeleportSvc.TeleportInitFailed:Connect(function(failedPlayer, teleportResult, errMsg)
        if failedPlayer == lp then
            _G.__AT_RPG_AUTOJOIN_TS__ = nil
            if failConn then
                failConn:Disconnect()
                failConn = nil
            end
            warn("[AdventureTime-UGC] Auto-join teleport failed (" .. tostring(teleportResult) .. "): " .. tostring(errMsg))
        end
    end)

    local okTp, tpErr = pcall(function()
        TeleportSvc:Teleport(HUB_PLACE_ID, lp)
    end)
    if not okTp then
        _G.__AT_RPG_AUTOJOIN_TS__ = nil
        if failConn then
            failConn:Disconnect()
            failConn = nil
        end
        warn("[AdventureTime-UGC] Failed to initiate Teleport: " .. tostring(tpErr))
    end
    return
end

local SCRIPT_ID = "__AT_RPG_GIFTSPLOSION_CLEANUP__"
local GUI_NAME = "AT_RPG_Giftsplosion_FhriiXPloit"
local SETTINGS_FILE = "AdventureTimeRPG_Giftsplosion_Settings.json"
local CACHE_FILE = "AdventureTimeRPG_Giftsplosion_Cache.json"
local BADGE_ID = 54561314143347

if _G[SCRIPT_ID] and type(_G[SCRIPT_ID]) == "function" then
    pcall(_G[SCRIPT_ID])
    _G[SCRIPT_ID] = nil
    task.wait(0.12)
end

-- ============================================================================
-- 1. SERVICES & RUNTIME STATE
-- ============================================================================
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local BadgeService = game:GetService("BadgeService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local Workspace = game:GetService("Workspace")

local CoreGui = nil
pcall(function()
    CoreGui = game:GetService("CoreGui")
end)

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

local Session = {
    IsAlive = true,
    Connections = {},
    TempInstances = {},
    ScreenGui = nil,
    StatusText = "Ready — Press Start to Farm BMO UGC",
    PlaceLabel = "Detecting...",
    LastError = "",
    BadgeOwned = false,
    LastBadgeCheck = 0,
    PresentCount = 0,
    CollectedDayIndices = {},
    BlacklistedPresents = {},
    RouteCooldowns = {},
    PlaceScanExhausted = false,
    LastVisitedPlaceId = 0,
    LastProgressTick = os.clock(),
    CoordinatorThread = nil,
    IsMinimized = false,
}

local DefaultConfig = {
    AutoFarm = true,
    AutoSkipTutorial = true,
    AutoCollectPresents = true,
    AutoHopAdventures = true,
    AutoCombat = false,
    AntiAFK = true,
    AutoSave = true,
    Minimized = false,
    WindowPosX = 0.03,
    WindowPosY = 0.18,
}

local Config = {}
for k, v in pairs(DefaultConfig) do
    Config[k] = v
end

-- ============================================================================
-- 2. CONNECTION REGISTRY, CLEANUP & SETTINGS PERSISTENCE
-- ============================================================================
local function TrackConn(conn)
    if conn then
        table.insert(Session.Connections, conn)
    end
    return conn
end

local function TrackTemp(inst)
    if inst then
        table.insert(Session.TempInstances, inst)
    end
    return inst
end

local function CleanupTempFloors()
    for i = #Session.TempInstances, 1, -1 do
        local inst = Session.TempInstances[i]
        pcall(function()
            if inst and inst.Parent then
                inst:Destroy()
            end
        end)
        Session.TempInstances[i] = nil
    end
    pcall(function()
        local stray = Workspace:FindFirstChild("__AT_SafetyFloor")
        if stray then
            stray:Destroy()
        end
    end)
end

local function RestoreCharacterPhysics()
    pcall(function()
        local char = LocalPlayer.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.Anchored = false
        end
    end)
end

local function CleanupAll()
    Session.IsAlive = false
    Config.AutoFarm = false
    for _, conn in ipairs(Session.Connections) do
        pcall(function()
            conn:Disconnect()
        end)
    end
    table.clear(Session.Connections)
    CleanupTempFloors()
    RestoreCharacterPhysics()
    if Session.ScreenGui then
        pcall(function()
            Session.ScreenGui:Destroy()
        end)
        Session.ScreenGui = nil
    end
    local containers = {}
    if type(gethui) == "function" then
        local ok, hui = pcall(gethui)
        if ok and typeof(hui) == "Instance" then
            table.insert(containers, hui)
        end
    end
    if typeof(CoreGui) == "Instance" then
        table.insert(containers, CoreGui)
    end
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if pg then
        table.insert(containers, pg)
    end
    for _, root in ipairs(containers) do
        pcall(function()
            local old = root:FindFirstChild(GUI_NAME)
            if old then
                old:Destroy()
            end
        end)
    end
end

_G[SCRIPT_ID] = CleanupAll

local function SaveSettings()
    if not Config.AutoSave then return end
    if type(writefile) ~= "function" then return end
    pcall(function()
        local payload = HttpService:JSONEncode(Config)
        writefile(SETTINGS_FILE, payload)
    end)
end

local function LoadSettings()

local function SaveProgressCache()
    if type(writefile) ~= "function" then return end
    pcall(function()
        local allCaches = {}
        if type(readfile) == "function" and type(isfile) == "function" then
            local okEx, exists = pcall(isfile, CACHE_FILE)
            if okEx and exists then
                local okRd, raw = pcall(readfile, CACHE_FILE)
                if okRd and type(raw) == "string" and #raw > 0 then
                    local okDec, dec = pcall(function() return HttpService:JSONDecode(raw) end)
                    if okDec and type(dec) == "table" then
                        allCaches = dec
                    end
                end
            end
        end
        local daysList = {}
        for dayIdx, collected in pairs(Session.CollectedDayIndices) do
            if collected then
                daysList[tostring(dayIdx)] = true
            end
        end
        allCaches[tostring(LocalPlayer.UserId)] = {
            CollectedDays = daysList,
            LastVisitedPlaceId = Session.LastVisitedPlaceId,
        }
        writefile(CACHE_FILE, HttpService:JSONEncode(allCaches))
    end)
end

local function LoadProgressCache()
    if type(readfile) ~= "function" or type(isfile) ~= "function" then return end
    local okEx, exists = pcall(isfile, CACHE_FILE)
    if not okEx or not exists then return end
    local okRd, raw = pcall(readfile, CACHE_FILE)
    if not okRd or type(raw) ~= "string" or #raw == 0 then return end
    local okDec, dec = pcall(function() return HttpService:JSONDecode(raw) end)
    if not okDec or type(dec) ~= "table" then return end
    local userCache = dec[tostring(LocalPlayer.UserId)]
    if type(userCache) == "table" then
        if type(userCache.CollectedDays) == "table" then
            local count = 0
            for k, v in pairs(userCache.CollectedDays) do
                local n = tonumber(k)
                if n and n > 0 and v == true then
                    Session.CollectedDayIndices[n] = true
                    count += 1
                end
            end
            Session.PresentCount = math.max(Session.PresentCount, count)
        end
        if type(userCache.LastVisitedPlaceId) == "number" then
            Session.LastVisitedPlaceId = userCache.LastVisitedPlaceId
        end
    end
end

LoadProgressCache()
    if type(readfile) ~= "function" or type(isfile) ~= "function" then return end
    local okExists, exists = pcall(isfile, SETTINGS_FILE)
    if not okExists or not exists then return end
    local okRead, raw = pcall(readfile, SETTINGS_FILE)
    if not okRead or type(raw) ~= "string" or #raw == 0 then return end
    local okDec, decoded = pcall(function()
        return HttpService:JSONDecode(raw)
    end)
    if okDec and type(decoded) == "table" then
        for k, defVal in pairs(DefaultConfig) do
            if decoded[k] ~= nil and type(decoded[k]) == type(defVal) then
                Config[k] = decoded[k]
            end
        end
    end
end

LoadSettings()

local function SaveProgressCache()
    if type(writefile) ~= "function" then return end
    pcall(function()
        local allCaches = {}
        if type(readfile) == "function" and type(isfile) == "function" then
            local okEx, exists = pcall(isfile, CACHE_FILE)
            if okEx and exists then
                local okRd, raw = pcall(readfile, CACHE_FILE)
                if okRd and type(raw) == "string" and #raw > 0 then
                    local okDec, dec = pcall(function() return HttpService:JSONDecode(raw) end)
                    if okDec and type(dec) == "table" then
                        allCaches = dec
                    end
                end
            end
        end
        local daysList = {}
        for dayIdx, collected in pairs(Session.CollectedDayIndices) do
            if collected then
                daysList[tostring(dayIdx)] = true
            end
        end
        allCaches[tostring(LocalPlayer.UserId)] = {
            CollectedDays = daysList,
            LastVisitedPlaceId = Session.LastVisitedPlaceId,
        }
        writefile(CACHE_FILE, HttpService:JSONEncode(allCaches))
    end)
end

local function LoadProgressCache()
    if type(readfile) ~= "function" or type(isfile) ~= "function" then return end
    local okEx, exists = pcall(isfile, CACHE_FILE)
    if not okEx or not exists then return end
    local okRd, raw = pcall(readfile, CACHE_FILE)
    if not okRd or type(raw) ~= "string" or #raw == 0 then return end
    local okDec, dec = pcall(function() return HttpService:JSONDecode(raw) end)
    if not okDec or type(dec) ~= "table" then return end
    local userCache = dec[tostring(LocalPlayer.UserId)]
    if type(userCache) == "table" then
        if type(userCache.CollectedDays) == "table" then
            local count = 0
            for k, v in pairs(userCache.CollectedDays) do
                local n = tonumber(k)
                if n and n > 0 and v == true then
                    Session.CollectedDayIndices[n] = true
                    count += 1
                end
            end
            Session.PresentCount = math.max(Session.PresentCount, count)
        end
        if type(userCache.LastVisitedPlaceId) == "number" then
            Session.LastVisitedPlaceId = userCache.LastVisitedPlaceId
        end
    end
end

LoadProgressCache()

-- ============================================================================
-- 3. SAFE UI ROOT RESOLVER (top-level + Identity 2 + task.spawn)
-- ============================================================================
local function IsUiRootAccessible(root)
    if typeof(root) ~= "Instance" then
        return false
    end
    local okTop = pcall(function()
        local _ = root:FindFirstChild("__ATUiProbe")
        local f = Instance.new("Folder")
        f.Name = "__ATUiProbe"
        f.Parent = root
        f:Destroy()
    end)
    if not okTop then
        return false
    end
    if type(getthreadidentity) == "function" and type(setthreadidentity) == "function" then
        local oldId = getthreadidentity()
        local okId2 = pcall(function()
            setthreadidentity(2)
            local f = Instance.new("Folder")
            f.Name = "__ATUiId2Probe"
            f.Parent = root
            local _ = f.Name
            f:Destroy()
        end)
        pcall(setthreadidentity, oldId)
        if not okId2 then
            return false
        end
    end
    local done, okSpawn = false, false
    task.spawn(function()
        okSpawn = pcall(function()
            local f = Instance.new("Folder")
            f.Name = "__ATUiSpawnProbe"
            f.Parent = root
            local _ = f.Name
            f:Destroy()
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
        local ok, hui = pcall(gethui)
        if ok and IsUiRootAccessible(hui) then
            return hui
        end
    end
    if CoreGui and IsUiRootAccessible(CoreGui) then
        return CoreGui
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

-- ============================================================================
-- 4. VERIFIED PLACE & PRESENT DATABASE
-- ============================================================================
local PLACE_IDS = {
    Hub = 118915268278945,
    Tutorial = 140043332615553,
    SocialSpace = 124404945763526,
    Fishing_MountCragdorWoods = 123071041243114,
    Fishing_MysteryDungeonPool = 100447041348783,
    Adventure_MountCragdor = 98923127526381,
    Adventure_ZombieCandyKingdom = 85639533288143,
    Adventure_Dungeon = 88988201090461,
    Adventure_GuardiansOfSunshine = 95827754938478,
    Adventure_IceKingdom = 135867165574349,
}

-- Verified PresentOfOoo routes (accessible in Easy difficulty without combat)
local VERIFIED_ADVENTURE_ROUTES = {
    {
        ActivityId = "Adventure_MountCragdor",
        DisplayName = "Mount Cragdor",
        PlaceId = 98923127526381,
        Difficulty = "Easy",
        Presents = {
            {
                Name = "PresentOfOoo_01",
                DayIndex = 1,
                Position = Vector3.new(255.314, 50.0, -352.789),
                PathHint = "1-Easy / CombatArea03",
            },
            {
                Name = "PresentOfOoo_07",
                DayIndex = 7,
                Position = Vector3.new(180.752, 46.0, 850.761),
                PathHint = "2-Medium / CombatArea3",
            },
        },
    },
    {
        ActivityId = "Adventure_ZombieCandyKingdom",
        DisplayName = "Night of the Candy Zombies",
        PlaceId = 85639533288143,
        Difficulty = "Easy",
        Presents = {
            {
                Name = "PresentOfOoo_04",
                DayIndex = 4,
                Position = Vector3.new(305.188, -7.482, -763.353),
                PathHint = "1-Easy / BossArea",
            },
            {
                Name = "PresentOfOoo_06",
                DayIndex = 6,
                Position = Vector3.new(611.983, -26.0, -602.902),
                PathHint = "2-Medium / CombatArea2",
            },
        },
    },
}

local function GetCurrentPlaceKey()
    local pid = game.PlaceId
    for name, id in pairs(PLACE_IDS) do
        if id == pid then
            return name
        end
    end
    local okMod, mod = pcall(function()
        return require(ReplicatedStorage.Places.Modules:WaitForChild("PlaceIdDataModule", 2))
    end)
    if okMod and type(mod) == "table" then
        for name, envMap in pairs(mod) do
            if type(envMap) == "table" then
                for _, id in pairs(envMap) do
                    if id == pid then
                        return name
                    end
                end
            end
        end
    end
    return "UnknownPlace_" .. tostring(pid)
end

-- ============================================================================
-- 5. SAFE NETWORK, SAVE DATA & BADGE VERIFICATION
-- ============================================================================
local function SafeInvoke(remoteFunc, timeoutSec, ...)
    if not remoteFunc or not remoteFunc:IsA("RemoteFunction") then
        return false, "missing_remote"
    end
    local args = table.pack(...)
    local done = false
    local okCall, res = false, nil
    task.spawn(function()
        okCall, res = pcall(function()
            return remoteFunc:InvokeServer(table.unpack(args, 1, args.n))
        end)
        done = true
    end)
    local t0 = os.clock()
    while not done and (os.clock() - t0) < (timeoutSec or 4.5) do
        if not Session.IsAlive then
            return false, "aborted"
        end
        task.wait(0.05)
    end
    if not done then
        return false, "timeout"
    end
    return okCall, res
end

local function RecordPresentDay(dayIndex)
    if type(dayIndex) ~= "number" or dayIndex <= 0 then return end
    if not Session.CollectedDayIndices[dayIndex] then
        Session.CollectedDayIndices[dayIndex] = true
        local count = 0
        for _ in pairs(Session.CollectedDayIndices) do
            count += 1
        end
        Session.PresentCount = math.max(Session.PresentCount, count)
        Session.LastProgressTick = os.clock()
        SaveProgressCache()
    end
end

local function SyncSaveDataFromServer(timeoutSec)
    local progRemote = ReplicatedStorage:FindFirstChild("PlayerProgression")
        and ReplicatedStorage.PlayerProgression:FindFirstChild("Events")
        and ReplicatedStorage.PlayerProgression.Events:FindFirstChild("GetPlayerProgressionDataRemote")
    if not progRemote then
        return nil
    end
    local ok, data = SafeInvoke(progRemote, timeoutSec or 4.0)
    if ok and type(data) == "table" then
        local inv = data.Inventory
        local presents = inv and inv.Presents
        if type(presents) == "table" then
            local count = 0
            local changed = false
            for _, entry in ipairs(presents) do
                if type(entry) == "table" and entry.PresentId == "PresentOfOoo" then
                    count += 1
                    if type(entry.RewardIndex) == "number" and entry.RewardIndex > 0 then
                        if not Session.CollectedDayIndices[entry.RewardIndex] then
                            changed = true
                        end
                        Session.CollectedDayIndices[entry.RewardIndex] = true
                    end
                end
            end
            Session.PresentCount = math.max(Session.PresentCount, count)
            if changed then
                SaveProgressCache()
            end
        end
        return data
    end
    return nil
end

local function CheckBadgeOwned(forceCheck)
    if Session.BadgeOwned then
        Session.StatusText = "COMPLETE! Giftsplosion! Badge Earned (BMO Shoulder Pal Unlocked)"
        return true
    end
    local now = os.clock()
    if not forceCheck and (now - Session.LastBadgeCheck) < 15.0 then
        return Session.BadgeOwned
    end
    Session.LastBadgeCheck = now
    local ok, hasBadge = pcall(function()
        return BadgeService:UserHasBadgeAsync(LocalPlayer.UserId, BADGE_ID)
    end)
    if ok and hasBadge == true then
        Session.BadgeOwned = true
        Session.PresentCount = math.max(Session.PresentCount, 3)
        Session.StatusText = "COMPLETE! Giftsplosion! Badge Earned (BMO Shoulder Pal Unlocked)"
        Session.LastProgressTick = os.clock()
        return true
    end
    return false
end

-- Listen to live Present unlock event
pcall(function()
    local evFolder = ReplicatedStorage:WaitForChild("PlayerProgression", 5):WaitForChild("Events", 5)
    local unlockRemote = evFolder:FindFirstChild("PlayerUnlockedPresentRemote")
    if unlockRemote and unlockRemote:IsA("RemoteEvent") then
        TrackConn(unlockRemote.OnClientEvent:Connect(function(payload)
            if type(payload) == "table" and payload.PresentId == "PresentOfOoo" then
                RecordPresentDay(payload.RewardIndex)
            else
                Session.PresentCount = math.max(Session.PresentCount, Session.PresentCount + 1)
                Session.LastProgressTick = os.clock()
            end
            task.spawn(function()
                task.wait(0.8)
                CheckBadgeOwned(true)
            end)
        end))
    end
end)

-- ============================================================================
-- 6. CHARACTER, RESPAWN, STREAMING & MOVEMENT HELPERS
-- ============================================================================
local function GetCharacterParts()
    local char = LocalPlayer.Character
    if not char or not char.Parent then
        return nil, nil, nil
    end
    local hum = char:FindFirstChildWhichIsA("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
    return char, hum, hrp
end

local function EnsureCharacterAlive(maxWaitSec)
    local deadline = os.clock() + (maxWaitSec or 10)
    while Session.IsAlive and os.clock() < deadline do
        local char, hum, hrp = GetCharacterParts()
        if char and hum and hrp and hum.Health > 0 then
            return char, hum, hrp
        end
        -- Request server respawn if dead
        local combatEvents = ReplicatedStorage:FindFirstChild("CombatSystem")
            and ReplicatedStorage.CombatSystem:FindFirstChild("Events")
        local respawnRemote = combatEvents and combatEvents:FindFirstChild("PlayerRequestRespawnRemote")
        if respawnRemote and respawnRemote:IsA("RemoteEvent") then
            pcall(function()
                respawnRemote:FireServer()
            end)
        end
        task.wait(0.5)
    end
    return nil, nil, nil
end

local function SafeStreamAround(pos)
    pcall(function()
        LocalPlayer:RequestStreamAroundAsync(pos)
    end)
end

local function CreateSafetyFloorAt(pos)
    CleanupTempFloors()
    local floor = Instance.new("Part")
    floor.Name = "__AT_SafetyFloor"
    floor.Anchored = true
    floor.CanCollide = true
    floor.Transparency = 1
    floor.Size = Vector3.new(18, 1.5, 18)
    floor.CFrame = CFrame.new(pos - Vector3.new(0, 1.25, 0))
    floor.Parent = Workspace
    TrackTemp(floor)
    return floor
end

local function SafeTeleportTo(targetPos)
    local char, hum, hrp = EnsureCharacterAlive(8)
    if not char or not hum or not hrp then
        return false
    end
    SafeStreamAround(targetPos)
    CreateSafetyFloorAt(targetPos)
    pcall(function()
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        char:PivotTo(CFrame.new(targetPos + Vector3.new(0, 2.5, 0)))
    end)
    task.wait(0.15)
    return true
end

local function TriggerPromptReliable(prompt)
    if not prompt or not prompt.Parent then
        return false
    end
    pcall(function()
        prompt.RequiresLineOfSight = false
        prompt.HoldDuration = 0
    end)
    if type(fireproximityprompt) == "function" then
        local ok = pcall(fireproximityprompt, prompt)
        if ok then
            return true
        end
    end
    local okHold = pcall(function()
        prompt:InputHoldBegin()
        task.wait(0.1)
        prompt:InputHoldEnd()
    end)
    return okHold
end

-- ============================================================================
-- 7. PRESENT SCANNER & ZERO-COMBAT COLLECTOR
-- ============================================================================
local function IsPresentDestroyedForMe(presentModel)
    local attr = presentModel:GetAttribute("DestroyForClient.UserIds")
    if type(attr) == "string" and #attr > 2 then
        local ok, arr = pcall(function()
            return HttpService:JSONDecode(attr)
        end)
        if ok and type(arr) == "table" then
            if table.find(arr, LocalPlayer.UserId) then
                return true
            end
        end
    end
    return false
end

local function CollectPresentInstance(presentModel, manualScan)
    if not presentModel or not presentModel.Parent then
        return false
    end
    local dayIdx = presentModel:GetAttribute("PresentOfOoo.DayIndex") or 0
    if dayIdx > 0 and Session.CollectedDayIndices[dayIdx] then
        return false
    end
    local blKey = (dayIdx > 0) and dayIdx or presentModel
    if Session.BlacklistedPresents[blKey] and (os.clock() - Session.BlacklistedPresents[blKey]) < 20 then
        return false
    end
    if IsPresentDestroyedForMe(presentModel) then
        RecordPresentDay(dayIdx)
        return true
    end

    local prompt = presentModel:FindFirstChildWhichIsA("ProximityPrompt", true)
    if not prompt or not prompt.Enabled then
        return false
    end

    local okPivot, pivot = pcall(function()
        return presentModel:GetPivot()
    end)
    if not okPivot then
        return false
    end

    local standPos = pivot.Position + Vector3.new(0, 0, 4)
    local beforeCount = Session.PresentCount

    for attempt = 1, 3 do
        if not Session.IsAlive or (not manualScan and (not Config.AutoFarm or not Config.AutoCollectPresents)) then
            return false
        end
        if not presentModel.Parent then
            RecordPresentDay(dayIdx)
            return true
        end

        Session.StatusText = string.format("Collecting Present (Day %s) [%d/3]", tostring(dayIdx), attempt)
        if not SafeTeleportTo(standPos) then
            return false
        end
        task.wait(0.35)

        local _, hum, hrp = GetCharacterParts()
        if not hum or hum.Health <= 0 or not hrp then
            EnsureCharacterAlive(8)
        elseif (hrp.Position - pivot.Position).Magnitude <= 12 then
            TriggerPromptReliable(prompt)
            -- Wait and verify post-condition (no optimistic trap)
            local waitStart = os.clock()
            while (os.clock() - waitStart) < 1.3 do
                if not presentModel.Parent or IsPresentDestroyedForMe(presentModel) or Session.PresentCount > beforeCount then
                    RecordPresentDay(dayIdx)
                    CleanupTempFloors()
                    return true
                end
                task.wait(0.1)
            end
        end
    end

    -- Verify with server before blacklisting
    SyncSaveDataFromServer(3.5)
    if Session.CollectedDayIndices[dayIdx] or not presentModel.Parent then
        RecordPresentDay(dayIdx)
        CleanupTempFloors()
        return true
    end

    Session.BlacklistedPresents[blKey] = os.clock()
    CleanupTempFloors()
    return false
end

local function StreamAllAreasInPlace()
    local areas = Workspace:FindFirstChild("Areas")
    if not areas then return end
    for _, areaFolder in ipairs(areas:GetChildren()) do
        if not Session.IsAlive then return end
        for _, sub in ipairs(areaFolder:GetDescendants()) do
            if sub:IsA("Folder") and (sub.Name == "Gameplay" or sub.Name == "BossArea" or sub.Name:find("CombatArea")) then
                local bp = sub:FindFirstChildWhichIsA("BasePart", true)
                if bp then
                    SafeStreamAround(bp.Position)
                end
            end
        end
    end
end

local function CollectAvailablePresentsInPlace(manualScan)
    local currentPlaceId = game.PlaceId
    -- Step A: Stream known verified coordinates for this place first
    for _, route in ipairs(VERIFIED_ADVENTURE_ROUTES) do
        if route.PlaceId == currentPlaceId then
            for _, pInfo in ipairs(route.Presents) do
                if not Session.IsAlive or (not manualScan and not Config.AutoFarm) then return false end
                if not Session.CollectedDayIndices[pInfo.DayIndex] then
                    Session.StatusText = string.format("Streaming %s (%s)...", pInfo.Name, pInfo.PathHint)
                    SafeStreamAround(pInfo.Position)
                    task.wait(0.25)
                end
            end
        end
    end

    -- Step B: Scan all tagged PresentOfOoo instances currently streamed
    local anyCollected = false
    for _, pModel in ipairs(CollectionService:GetTagged("PresentOfOoo")) do
        if not Session.IsAlive or (not manualScan and (not Config.AutoFarm or not Config.AutoCollectPresents)) then
            break
        end
        if CollectPresentInstance(pModel, manualScan) then
            anyCollected = true
            if CheckBadgeOwned(true) then
                return true
            end
        end
    end

    -- Step C: Fallback full area stream if badge not yet earned & nothing collected
    if not Session.BadgeOwned and not anyCollected then
        StreamAllAreasInPlace()
        task.wait(0.3)
        for _, pModel in ipairs(CollectionService:GetTagged("PresentOfOoo")) do
            if not Session.IsAlive or (not manualScan and (not Config.AutoFarm or not Config.AutoCollectPresents)) then
                break
            end
            if CollectPresentInstance(pModel, manualScan) then
                anyCollected = true
                if CheckBadgeOwned(true) then
                    return true
                end
            end
        end
    end

    -- Check if any unblacklisted present remains in this place
    local remainingCollectable = false
    for _, pModel in ipairs(CollectionService:GetTagged("PresentOfOoo")) do
        local dayIdx = pModel:GetAttribute("PresentOfOoo.DayIndex") or 0
        local blKey = (dayIdx > 0) and dayIdx or pModel
        local blacklisted = Session.BlacklistedPresents[blKey] and (os.clock() - Session.BlacklistedPresents[blKey]) < 20
        if (dayIdx <= 0 or not Session.CollectedDayIndices[dayIdx]) and not IsPresentDestroyedForMe(pModel) and not blacklisted then
            remainingCollectable = true
            break
        end
    end
    if not remainingCollectable then
        Session.PlaceScanExhausted = true
        Session.LastVisitedPlaceId = currentPlaceId
        SaveProgressCache()
    end

    return anyCollected
end

-- ============================================================================
-- 8. OPTIONAL AUTO-COMBAT & ADVENTURE PROGRESSION MODULE
-- ============================================================================
local function GetBestCombatTarget(originPos)
    local spawned = Workspace:FindFirstChild("SpawnedEnemies")
    if not spawned then return nil end
    local bestEnemy, bestDist = nil, math.huge
    for _, model in ipairs(spawned:GetChildren()) do
        if model:IsA("Model") and model.PrimaryPart then
            local hum = model:FindFirstChildWhichIsA("Humanoid")
            if hum and hum.Health > 0 then
                local cs = hum:FindFirstChild("CombatSystem")
                local canDmg = not cs or cs:GetAttribute("ReceivePlayerDamage") ~= false
                local canTarget = model.PrimaryPart:GetAttribute("CombatCanTarget") ~= false
                if canDmg and canTarget then
                    local d = (model.PrimaryPart.Position - originPos).Magnitude
                    if d < bestDist then
                        bestDist = d
                        bestEnemy = model
                    end
                end
            end
        end
    end
    return bestEnemy, bestDist
end

local function RunCombatTick()
    if not Config.AutoCombat then return end
    local char, hum, hrp = EnsureCharacterAlive(5)
    if not char or not hum or hum.Health <= 0 or not hrp then
        return
    end
    local target = GetBestCombatTarget(hrp.Position)
    if not target or not target.PrimaryPart then
        CleanupTempFloors()
        return
    end

    local tPos = target.PrimaryPart.Position
    if (hrp.Position - tPos).Magnitude > 9 then
        CreateSafetyFloorAt(tPos + Vector3.new(0, 0, 5))
        pcall(function()
            char:PivotTo(CFrame.lookAt(tPos + Vector3.new(0, 2, 5), Vector3.new(tPos.X, tPos.Y + 2, tPos.Z)))
        end)
    else
        pcall(function()
            char:PivotTo(CFrame.lookAt(hrp.Position, Vector3.new(tPos.X, hrp.Position.Y, tPos.Z)))
        end)
    end

    -- Weapon combo attack
    local weaponFolder = char:FindFirstChild("PlayerEquipmentWeapon")
    local activateWeapon = weaponFolder and weaponFolder:FindFirstChild("ActivateWeaponRemote")
    if activateWeapon and activateWeapon:IsA("RemoteEvent") then
        for combo = 1, 3 do
            if not Config.AutoCombat or not Session.IsAlive or not target.Parent or not hrp.Parent then break end
            pcall(function()
                activateWeapon:FireServer(combo, nil, hrp.CFrame)
            end)
            task.wait(0.18)
        end
    end

    -- Ready abilities
    local abilHandler = char:FindFirstChild("PlayerAbilityHandler")
    local activateAbil = abilHandler and abilHandler:FindFirstChild("ActivateAbilityRemote")
    local abilitiesFolder = LocalPlayer:FindFirstChild("Abilities")
    if activateAbil and activateAbil:IsA("RemoteEvent") and abilitiesFolder then
        for _, abil in ipairs(abilitiesFolder:GetChildren()) do
            local uid = abil:GetAttribute("AbilityUID")
            local cdEnd = abil:GetAttribute("CooldownEndTime") or 0
            local active = abil:GetAttribute("Active") == true
            if uid and not active and workspace:GetServerTimeNow() >= cdEnd then
                pcall(function()
                    activateAbil:FireServer(uid)
                end)
            end
        end
    end
end

-- ============================================================================
-- 9. HUB SESSION LAUNCHER & MULTI-PLACE COORDINATOR
-- ============================================================================
local function ChooseNextAdventureRoute()
    local now = os.clock()
    local fallbackRoute = nil
    for _, route in ipairs(VERIFIED_ADVENTURE_ROUTES) do
        local onCooldown = Session.RouteCooldowns[route.ActivityId] and (now - Session.RouteCooldowns[route.ActivityId]) < 15
        if not onCooldown then
            local hasUncollected = false
            for _, pInfo in ipairs(route.Presents) do
                if not Session.CollectedDayIndices[pInfo.DayIndex] then
                    hasUncollected = true
                    break
                end
            end
            if hasUncollected then
                if route.PlaceId ~= Session.LastVisitedPlaceId then
                    return route
                elseif not fallbackRoute then
                    fallbackRoute = route
                end
            end
        end
    end
    return fallbackRoute or VERIFIED_ADVENTURE_ROUTES[1]
end

local function LaunchAdventureFromHub(route)
    local social = ReplicatedStorage:FindFirstChild("Social")
    local signals = social and social:FindFirstChild("Session") and social.Session:FindFirstChild("Signals")
    if not signals then
        Session.LastError = "Session signals not found in ReplicatedStorage"
        return false
    end

    local createRemote = signals:FindFirstChild("CreateSessionRemote")
    local leaveRemote = signals:FindFirstChild("LeaveSessionRemote")
    local readyRemote = signals:FindFirstChild("ActivityReadyRequestRemote")
    if not createRemote or not readyRemote then
        Session.LastError = "Missing CreateSessionRemote or ActivityReadyRequestRemote"
        return false
    end

    -- Leave stale session if attached
    if LocalPlayer:GetAttribute("SessionID") ~= nil and leaveRemote then
        Session.StatusText = "Clearing previous session..."
        SafeInvoke(leaveRemote, 3.0)
        task.wait(0.4)
    end

    Session.StatusText = "Launching " .. route.DisplayName .. " (" .. route.Difficulty .. ")..."
    local okCreate, resCreate = SafeInvoke(createRemote, 5.0, {
        ActivityType = "Adventure",
        ActivityID = route.ActivityId,
        Difficulty = route.Difficulty,
        MaxPlayers = 1,
        FriendsOnly = true,
    })

    if not okCreate or resCreate == false then
        Session.LastError = "CreateSession rejected: " .. tostring(resCreate)
        Session.RouteCooldowns[route.ActivityId] = os.clock()
        return false
    end

    local t0 = os.clock()
    while not LocalPlayer:GetAttribute("SessionID") and (os.clock() - t0) < 4.0 do
        task.wait(0.1)
    end

    if LocalPlayer:GetAttribute("SessionID") then
        Session.StatusText = "Readying up for " .. route.DisplayName .. "..."
        Session.LastVisitedPlaceId = route.PlaceId
        SaveProgressCache()
        pcall(function()
            readyRemote:FireServer()
        end)
        Session.LastProgressTick = os.clock()
        return true
    end

    Session.LastError = "SessionID did not replicate after CreateSessionRemote"
    Session.RouteCooldowns[route.ActivityId] = os.clock()
    return false
end

local function ReturnToHubFromAdventure()
    if GetCurrentPlaceKey() == "Hub" then
        Session.StatusText = "Already in Hub!"
        return false
    end
    local places = ReplicatedStorage:FindFirstChild("Places")
    local events = places and places:FindFirstChild("Events")
    local retRemote = events and events:FindFirstChild("ClientRequestReturnToLobbyRemote")
    if retRemote and retRemote:IsA("RemoteEvent") then
        Session.StatusText = "Returning to Hub for next Adventure..."
        pcall(function()
            retRemote:FireServer()
        end)
        Session.LastProgressTick = os.clock()
        return true
    end
    return false
end

local function RunCoordinatorLoop()
    local syncedInitial = false
    while Session.IsAlive do
        local placeKey = GetCurrentPlaceKey()
        Session.PlaceLabel = placeKey

        if not Config.AutoFarm then
            task.wait(0.35)
            continue
        end

        if CheckBadgeOwned(false) then
            Session.StatusText = "COMPLETE! Giftsplosion! Badge Earned (BMO Shoulder Pal Unlocked)"
            Config.AutoFarm = false
            CleanupTempFloors()
            SaveSettings()
            task.wait(0.5)
            continue
        end

        if not syncedInitial then
            syncedInitial = true
            Session.StatusText = "Syncing save data & badge status..."
            SyncSaveDataFromServer(3.5)
            if CheckBadgeOwned(true) then
                continue
            end
        end

        if placeKey == "Tutorial" then
            if Config.AutoSkipTutorial then
                Session.StatusText = "Skipping Tutorial -> Hub..."
                local skipEv = ReplicatedStorage:FindFirstChild("Tutorial")
                    and ReplicatedStorage.Tutorial:FindFirstChild("Events")
                    and ReplicatedStorage.Tutorial.Events:FindFirstChild("SkipTutorial")
                if skipEv and skipEv:IsA("RemoteEvent") then
                    pcall(function()
                        skipEv:FireServer()
                    end)
                    task.wait(6.0)
                else
                    task.wait(1.0)
                end
            else
                Session.StatusText = "In Tutorial (enable Auto Skip Tutorial)"
                task.wait(1.0)
            end
        elseif placeKey == "Hub" then
            local route = ChooseNextAdventureRoute()
            LaunchAdventureFromHub(route)
            task.wait(6.0)
        elseif placeKey:find("^Adventure_") or placeKey == "SocialSpace" or placeKey:find("^Fishing_") then
            if Config.AutoCollectPresents then
                CollectAvailablePresentsInPlace()
            end
            if CheckBadgeOwned(true) then
                continue
            end
            if Config.AutoCombat then
                RunCombatTick()
            end
            -- Check if all verified presents for this place are already collected or scan exhausted
            local allLocalDone = Session.PlaceScanExhausted
            if not allLocalDone then
                allLocalDone = true
                for _, route in ipairs(VERIFIED_ADVENTURE_ROUTES) do
                    if route.PlaceId == game.PlaceId then
                        for _, pInfo in ipairs(route.Presents) do
                            if not Session.CollectedDayIndices[pInfo.DayIndex] then
                                allLocalDone = false
                                break
                            end
                        end
                    end
                end
            end
            if allLocalDone and Config.AutoHopAdventures and not Config.AutoCombat then
                task.wait(1.2)
                if not CheckBadgeOwned(true) then
                    ReturnToHubFromAdventure()
                    task.wait(6.0)
                end
            else
                task.wait(0.8)
            end
        else
            Session.StatusText = "Scanning " .. placeKey .. " for Presents..."
            if Config.AutoCollectPresents then
                CollectAvailablePresentsInPlace()
            end
            task.wait(1.5)
        end
    end
end

local function StartCoordinatorWatchdog()
    Session.CoordinatorThread = task.spawn(function()
        while Session.IsAlive do
            local ok, err = pcall(RunCoordinatorLoop)
            if not ok and Session.IsAlive then
                Session.LastError = tostring(err)
                Session.StatusText = "Recovered from error, resuming..."
                CleanupTempFloors()
                task.wait(1.5)
            else
                task.wait(0.5)
            end
        end
    end)
end

-- Anti-AFK listener
TrackConn(LocalPlayer.Idled:Connect(function()
    if Session.IsAlive and Config.AntiAFK then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new(0, 0))
        end)
    end
end))

-- ============================================================================
-- 10. GAME-NATIVE GUI (ENCHIRIDION PARCHMENT x PRESETS OF OOO FESTIVE STYLE)
-- ============================================================================
local THEME = {
    ParchmentTop = Color3.fromHex("F2EFDC"),
    ParchmentBot = Color3.fromHex("E6DFC2"),
    InsetCard = Color3.fromHex("F1ECC9"),
    InsetDark = Color3.fromHex("D8CE98"),
    InkDark = Color3.fromHex("412B16"),
    InkDeep = Color3.fromHex("3F140F"),
    StrokeMuted = Color3.fromHex("978A63"),
    BannerRed = Color3.fromHex("D42F40"),
    BannerRedDark = Color3.fromHex("8D223B"),
    GreenTop = Color3.fromHex("64A70B"),
    GreenBot = Color3.fromHex("239309"),
    GreenStroke = Color3.fromHex("277D14"),
    OrangeTop = Color3.fromHex("F1A72E"),
    OrangeBot = Color3.fromHex("CC6018"),
    OrangeStroke = Color3.fromHex("6B2117"),
    RedTop = Color3.fromHex("D04756"),
    RedBot = Color3.fromHex("8D223B"),
    RedStroke = Color3.fromHex("3F140F"),
    BmoTeal = Color3.fromHex("13A9A0"),
    BmoTealDark = Color3.fromHex("0D7A73"),
    White = Color3.fromRGB(255, 255, 255),
}

local ASSETS = {
    Snowflake = "rbxassetid://113186453004514",
    Present1 = "rbxassetid://135915410669501",
    Present2 = "rbxassetid://104342747826850",
    Present3 = "rbxassetid://129692756962906",
}

local function AddCorner(parent, px)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, px)
    c.Parent = parent
    return c
end

local function AddStroke(parent, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thickness
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

local function CreateNative3DButton(parent, labelText, topCol, botCol, strokeCol, heightPx)
    local holder = Instance.new("Frame")
    holder.BackgroundTransparency = 1
    holder.Size = UDim2.new(1, 0, 0, heightPx or 34)
    holder.Parent = parent

    local bottomLip = Instance.new("Frame")
    bottomLip.Name = "BottomLip"
    bottomLip.BackgroundColor3 = botCol
    bottomLip.BorderSizePixel = 0
    bottomLip.Position = UDim2.new(0, 0, 0, 4)
    bottomLip.Size = UDim2.new(1, 0, 1, -4)
    bottomLip.Parent = holder
    AddCorner(bottomLip, 9)
    local botStroke = AddStroke(bottomLip, strokeCol, 2)

    local topFace = Instance.new("TextButton")
    topFace.Name = "TopFace"
    topFace.AutoButtonColor = false
    topFace.BackgroundColor3 = topCol
    topFace.BorderSizePixel = 0
    topFace.Position = UDim2.new(0, 0, 0, 0)
    topFace.Size = UDim2.new(1, 0, 1, -4)
    topFace.Font = Enum.Font.PatrickHand
    topFace.Text = labelText
    topFace.TextColor3 = THEME.White
    topFace.TextSize = 18
    topFace.ZIndex = 2
    topFace.Parent = holder
    AddCorner(topFace, 9)
    local topStroke = AddStroke(topFace, strokeCol, 2)

    local textStroke = Instance.new("UIStroke")
    textStroke.Color = strokeCol
    textStroke.Thickness = 1.5
    textStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
    textStroke.Parent = topFace

    TrackConn(topFace.MouseEnter:Connect(function()
        TweenService:Create(topFace, TweenInfo.new(0.1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Position = UDim2.new(0, 0, 0, -1),
        }):Play()
    end))
    TrackConn(topFace.MouseLeave:Connect(function()
        TweenService:Create(topFace, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Position = UDim2.new(0, 0, 0, 0),
        }):Play()
    end))
    TrackConn(topFace.MouseButton1Down:Connect(function()
        TweenService:Create(topFace, TweenInfo.new(0.06, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Position = UDim2.new(0, 0, 0, 3),
        }):Play()
    end))
    TrackConn(topFace.MouseButton1Up:Connect(function()
        TweenService:Create(topFace, TweenInfo.new(0.1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Position = UDim2.new(0, 0, 0, 0),
        }):Play()
    end))

    local function SetColors(newTop, newBot, newStroke, newText)
        topFace.BackgroundColor3 = newTop
        bottomLip.BackgroundColor3 = newBot
        botStroke.Color = newStroke
        topStroke.Color = newStroke
        textStroke.Color = newStroke
        if newText then
            topFace.Text = newText
        end
    end

    return holder, topFace, SetColors
end

local function CreateNativeToggleRow(parent, titleText, descText, configKey, onChanged)
    local row = Instance.new("Frame")
    row.BackgroundColor3 = THEME.InsetCard
    row.BorderSizePixel = 0
    row.Size = UDim2.new(1, 0, 0, 38)
    row.Parent = parent
    AddCorner(row, 8)
    AddStroke(row, THEME.StrokeMuted, 1.5)

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 10)
    pad.PaddingRight = UDim.new(0, 8)
    pad.Parent = row

    local textCol = Instance.new("Frame")
    textCol.BackgroundTransparency = 1
    textCol.Size = UDim2.new(1, -64, 1, 0)
    textCol.Parent = row

    local titleLbl = Instance.new("TextLabel")
    titleLbl.BackgroundTransparency = 1
    titleLbl.Position = UDim2.new(0, 0, 0, 2)
    titleLbl.Size = UDim2.new(1, 0, 0, 18)
    titleLbl.Font = Enum.Font.PatrickHand
    titleLbl.Text = titleText
    titleLbl.TextColor3 = THEME.InkDark
    titleLbl.TextSize = 16
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = textCol

    local descLbl = Instance.new("TextLabel")
    descLbl.BackgroundTransparency = 1
    descLbl.Position = UDim2.new(0, 0, 0, 19)
    descLbl.Size = UDim2.new(1, 0, 0, 15)
    descLbl.Font = Enum.Font.PatrickHand
    descLbl.Text = descText
    descLbl.TextColor3 = Color3.fromHex("6B563E")
    descLbl.TextSize = 12
    descLbl.TextXAlignment = Enum.TextXAlignment.Left
    descLbl.TextTruncate = Enum.TextTruncate.AtEnd
    descLbl.Parent = textCol

    local switchBtn = Instance.new("TextButton")
    switchBtn.AutoButtonColor = false
    switchBtn.AnchorPoint = Vector2.new(1, 0.5)
    switchBtn.Position = UDim2.new(1, 0, 0.5, 0)
    switchBtn.Size = UDim2.new(0, 52, 0, 24)
    switchBtn.Text = ""
    switchBtn.BorderSizePixel = 0
    switchBtn.Parent = row
    AddCorner(switchBtn, 12)
    local swStroke = AddStroke(switchBtn, THEME.InkDark, 1.5)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 18, 0, 18)
    knob.AnchorPoint = Vector2.new(0, 0.5)
    knob.BackgroundColor3 = THEME.White
    knob.BorderSizePixel = 0
    knob.Parent = switchBtn
    AddCorner(knob, 9)
    AddStroke(knob, THEME.InkDark, 1.2)

    local function RefreshVisual(instant)
        local on = Config[configKey] == true
        local targetBg = on and THEME.GreenTop or Color3.fromHex("A19B80")
        local targetStroke = on and THEME.GreenStroke or THEME.InkDark
        local targetPos = on and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
        if instant then
            switchBtn.BackgroundColor3 = targetBg
            swStroke.Color = targetStroke
            knob.Position = targetPos
        else
            TweenService:Create(switchBtn, TweenInfo.new(0.14), { BackgroundColor3 = targetBg }):Play()
            TweenService:Create(knob, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Position = targetPos,
            }):Play()
            swStroke.Color = targetStroke
        end
    end

    RefreshVisual(true)
    TrackConn(switchBtn.Activated:Connect(function()
        Config[configKey] = not Config[configKey]
        RefreshVisual(false)
        SaveSettings()
        if onChanged then
            onChanged(Config[configKey])
        end
    end))

    return RefreshVisual
end

local function BuildNativeGui()
    local uiRoot = ResolveUiRoot()
    local gui = Instance.new("ScreenGui")
    gui.Name = GUI_NAME
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = false
    gui.DisplayOrder = 10050
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    local okParent = pcall(function()
        gui.Parent = uiRoot
    end)
    if not okParent then
        gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end
    Session.ScreenGui = gui

    -- Main Enchiridion Parchment Window
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainWindow"
    mainFrame.Size = UDim2.new(0, 360, 0, 458)
    mainFrame.Position = UDim2.new(Config.WindowPosX, 0, Config.WindowPosY, 0)
    mainFrame.BackgroundColor3 = THEME.ParchmentTop
    mainFrame.BorderSizePixel = 0
    mainFrame.ClipsDescendants = true
    mainFrame.Visible = not Config.Minimized
    mainFrame.Parent = gui
    AddCorner(mainFrame, 14)
    AddStroke(mainFrame, THEME.InkDeep, 3)

    local mainScale = Instance.new("UIScale")
    mainScale.Parent = mainFrame

    local parchmentGrad = Instance.new("UIGradient")
    parchmentGrad.Rotation = 90
    parchmentGrad.Color = ColorSequence.new(THEME.ParchmentTop, THEME.ParchmentBot)
    parchmentGrad.Parent = mainFrame

    -- Festive Giftsplosion Banner Header
    local header = Instance.new("Frame")
    header.Name = "BannerHeader"
    header.Size = UDim2.new(1, 0, 0, 52)
    header.BackgroundColor3 = THEME.BannerRed
    header.BorderSizePixel = 0
    header.Parent = mainFrame

    local headerDivider = Instance.new("Frame")
    headerDivider.Name = "HeaderDivider"
    headerDivider.BackgroundColor3 = THEME.InkDeep
    headerDivider.BorderSizePixel = 0
    headerDivider.Position = UDim2.new(0, 0, 1, -3)
    headerDivider.Size = UDim2.new(1, 0, 0, 3)
    headerDivider.ZIndex = 3
    headerDivider.Parent = header

    for idx, xPos in ipairs({ 0.08, 0.28, 0.72, 0.90 }) do
        local sf = Instance.new("ImageLabel")
        sf.BackgroundTransparency = 1
        sf.AnchorPoint = Vector2.new(0.5, 0.5)
        sf.Position = UDim2.new(xPos, 0, (idx % 2 == 0) and 0.28 or 0.72, 0)
        sf.Size = UDim2.new(0, 16, 0, 16)
        sf.Image = ASSETS.Snowflake
        sf.ImageTransparency = 0.55
        sf.ZIndex = 1
        sf.Parent = header
    end

    local titleLabel = Instance.new("TextLabel")
    titleLabel.BackgroundTransparency = 1
    titleLabel.Position = UDim2.new(0, 12, 0, 4)
    titleLabel.Size = UDim2.new(1, -92, 0, 26)
    titleLabel.Font = Enum.Font.Fondamento
    titleLabel.Text = "Giftsplosion • BMO UGC"
    titleLabel.TextColor3 = THEME.White
    titleLabel.TextSize = 20
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.ZIndex = 3
    titleLabel.Parent = header
    local tStroke = Instance.new("UIStroke")
    tStroke.Color = THEME.InkDeep
    tStroke.Thickness = 2
    tStroke.Parent = titleLabel

    local creditLabel = Instance.new("TextLabel")
    creditLabel.BackgroundTransparency = 1
    creditLabel.Position = UDim2.new(0, 12, 0, 29)
    creditLabel.Size = UDim2.new(1, -92, 0, 18)
    creditLabel.Font = Enum.Font.PatrickHand
    creditLabel.Text = "Adventure Time RPG  •  Giftsplosion 2026"
    creditLabel.TextColor3 = Color3.fromHex("F1ECC9")
    creditLabel.TextSize = 13
    creditLabel.TextXAlignment = Enum.TextXAlignment.Left
    creditLabel.ZIndex = 3
    creditLabel.Parent = header

    -- Minimize & Close Buttons
    local _, minBtn = CreateNative3DButton(header, "—", THEME.OrangeTop, THEME.OrangeBot, THEME.OrangeStroke, 28)
    minBtn.Parent.AnchorPoint = Vector2.new(1, 0.5)
    minBtn.Parent.Position = UDim2.new(1, -44, 0.5, 0)
    minBtn.Parent.Size = UDim2.new(0, 30, 0, 28)
    minBtn.Parent.ZIndex = 4

    local _, closeBtn = CreateNative3DButton(header, "X", THEME.RedTop, THEME.RedBot, THEME.RedStroke, 28)
    closeBtn.Parent.AnchorPoint = Vector2.new(1, 0.5)
    closeBtn.Parent.Position = UDim2.new(1, -10, 0.5, 0)
    closeBtn.Parent.Size = UDim2.new(0, 30, 0, 28)
    closeBtn.Parent.ZIndex = 4

    -- Compact Minimized Pill
    local miniPill = Instance.new("Frame")
    miniPill.Name = "MinimizedPill"
    miniPill.Size = UDim2.new(0, 224, 0, 42)
    miniPill.Position = mainFrame.Position
    miniPill.BackgroundColor3 = THEME.BannerRed
    miniPill.BorderSizePixel = 0
    miniPill.Visible = Config.Minimized
    miniPill.Parent = gui
    AddCorner(miniPill, 12)
    AddStroke(miniPill, THEME.InkDeep, 2.5)

    local miniScale = Instance.new("UIScale")
    miniScale.Parent = miniPill

    local function UpdateResponsiveScale()
        local cam = Workspace.CurrentCamera
        if not cam then return end
        local vp = cam.ViewportSize
        local s = math.clamp(math.min(vp.X / 920, vp.Y / 620), 0.72, 1.08)
        mainScale.Scale = s
        miniScale.Scale = s
    end
    UpdateResponsiveScale()
    if Workspace.CurrentCamera then
        TrackConn(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateResponsiveScale))
    end

    local miniText = Instance.new("TextLabel")
    miniText.BackgroundTransparency = 1
    miniText.Position = UDim2.new(0, 10, 0, 0)
    miniText.Size = UDim2.new(1, -54, 1, 0)
    miniText.Font = Enum.Font.Fondamento
    miniText.Text = "BMO UGC • 0/3"
    miniText.TextColor3 = THEME.White
    miniText.TextSize = 15
    miniText.TextXAlignment = Enum.TextXAlignment.Left
    miniText.Parent = miniPill
    local mStroke = Instance.new("UIStroke")
    mStroke.Color = THEME.InkDeep
    mStroke.Thickness = 1.5
    mStroke.Parent = miniText

    local _, restoreBtn = CreateNative3DButton(miniPill, "+", THEME.GreenTop, THEME.GreenBot, THEME.GreenStroke, 28)
    restoreBtn.Parent.AnchorPoint = Vector2.new(1, 0.5)
    restoreBtn.Parent.Position = UDim2.new(1, -8, 0.5, 0)
    restoreBtn.Parent.Size = UDim2.new(0, 32, 0, 28)

    local function SetMinimized(state)
        Config.Minimized = state
        Session.IsMinimized = state
        mainFrame.Visible = not state
        miniPill.Visible = state
        if state then
            miniPill.Position = mainFrame.Position
        else
            mainFrame.Position = miniPill.Position
        end
        SaveSettings()
    end

    TrackConn(minBtn.Activated:Connect(function()
        SetMinimized(true)
    end))
    TrackConn(restoreBtn.Activated:Connect(function()
        SetMinimized(false)
    end))
    TrackConn(closeBtn.Activated:Connect(function()
        CleanupAll()
    end))

    -- Dragging support for Main Window and Minimized Pill (Mouse & Touch)
    local function AttachDrag(dragHandle, targetFrame)
        local dragging = false
        local dragStart, startPos
        TrackConn(dragHandle.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPos = targetFrame.Position
            end
        end))
        TrackConn(UserInputService.InputChanged:Connect(function(input)
            if not dragging then return end
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                local cam = Workspace.CurrentCamera
                local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
                local delta = input.Position - dragStart
                local maxX = math.max(0.01, 1 - (targetFrame.AbsoluteSize.X / math.max(vp.X, 1)) - 0.01)
                local maxY = math.max(0.02, 1 - (targetFrame.AbsoluteSize.Y / math.max(vp.Y, 1)) - 0.02)
                local nx = math.clamp(startPos.X.Scale + delta.X / math.max(vp.X, 1), 0.01, maxX)
                local ny = math.clamp(startPos.Y.Scale + delta.Y / math.max(vp.Y, 1), 0.02, maxY)
                targetFrame.Position = UDim2.new(nx, 0, ny, 0)
                Config.WindowPosX = nx
                Config.WindowPosY = ny
            end
        end))
        TrackConn(UserInputService.InputEnded:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
                dragging = false
                SaveSettings()
            end
        end))
    end
    AttachDrag(header, mainFrame)
    AttachDrag(miniPill, miniPill)

    -- Body Layout Container
    local body = Instance.new("Frame")
    body.BackgroundTransparency = 1
    body.Position = UDim2.new(0, 10, 0, 58)
    body.Size = UDim2.new(1, -20, 1, -66)
    body.Parent = mainFrame

    local bodyList = Instance.new("UIListLayout")
    bodyList.Padding = UDim.new(0, 7)
    bodyList.SortOrder = Enum.SortOrder.LayoutOrder
    bodyList.Parent = body

    -- Reward & Progress Card
    local progCard = Instance.new("Frame")
    progCard.LayoutOrder = 1
    progCard.BackgroundColor3 = THEME.InsetDark
    progCard.BorderSizePixel = 0
    progCard.Size = UDim2.new(1, 0, 0, 106)
    progCard.Parent = body
    AddCorner(progCard, 10)
    AddStroke(progCard, THEME.InkDark, 2)

    local badgeTag = Instance.new("TextLabel")
    badgeTag.Position = UDim2.new(0, 10, 0, 6)
    badgeTag.Size = UDim2.new(1, -20, 0, 20)
    badgeTag.BackgroundColor3 = THEME.BmoTeal
    badgeTag.BorderSizePixel = 0
    badgeTag.Font = Enum.Font.PatrickHand
    badgeTag.Text = "TARGET: BMO SHOULDER PAL  |  BADGE: CHECKING..."
    badgeTag.TextColor3 = THEME.White
    badgeTag.TextSize = 14
    badgeTag.Parent = progCard
    AddCorner(badgeTag, 6)
    AddStroke(badgeTag, THEME.InkDark, 1.5)

    -- 3 Present Icon Slots + Progress Bar
    local presentIcons = { ASSETS.Present1, ASSETS.Present2, ASSETS.Present3 }
    local slotLabels = {}
    local slotsRow = Instance.new("Frame")
    slotsRow.BackgroundTransparency = 1
    slotsRow.Position = UDim2.new(0, 10, 0, 30)
    slotsRow.Size = UDim2.new(1, -20, 0, 34)
    slotsRow.Parent = progCard

    for i = 1, 3 do
        local slot = Instance.new("Frame")
        slot.BackgroundColor3 = THEME.InsetCard
        slot.BorderSizePixel = 0
        slot.Position = UDim2.new((i - 1) * 0.34, 0, 0, 0)
        slot.Size = UDim2.new(0.315, 0, 1, 0)
        slot.Parent = slotsRow
        AddCorner(slot, 7)
        local sStroke = AddStroke(slot, THEME.StrokeMuted, 1.5)

        local icon = Instance.new("ImageLabel")
        icon.BackgroundTransparency = 1
        icon.Position = UDim2.new(0, 4, 0.5, -12)
        icon.Size = UDim2.new(0, 24, 0, 24)
        icon.Image = presentIcons[i]
        icon.ScaleType = Enum.ScaleType.Fit
        icon.Parent = slot

        local lbl = Instance.new("TextLabel")
        lbl.BackgroundTransparency = 1
        lbl.Position = UDim2.new(0, 30, 0, 0)
        lbl.Size = UDim2.new(1, -34, 1, 0)
        lbl.Font = Enum.Font.PatrickHand
        lbl.Text = "Gift #" .. i
        lbl.TextColor3 = THEME.InkDark
        lbl.TextSize = 14
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = slot

        slotLabels[i] = { Frame = slot, Stroke = sStroke, Label = lbl }
    end

    local barBg = Instance.new("Frame")
    barBg.Position = UDim2.new(0, 10, 0, 70)
    barBg.Size = UDim2.new(1, -20, 0, 14)
    barBg.BackgroundColor3 = THEME.ParchmentTop
    barBg.BorderSizePixel = 0
    barBg.Parent = progCard
    AddCorner(barBg, 7)
    AddStroke(barBg, THEME.InkDark, 1.5)

    local barFill = Instance.new("Frame")
    barFill.Size = UDim2.new(0, 0, 1, 0)
    barFill.BackgroundColor3 = THEME.GreenTop
    barFill.BorderSizePixel = 0
    barFill.Visible = false
    barFill.Parent = barBg
    AddCorner(barFill, 7)

    local statusLine = Instance.new("TextLabel")
    statusLine.BackgroundTransparency = 1
    statusLine.Position = UDim2.new(0, 10, 0, 86)
    statusLine.Size = UDim2.new(1, -20, 0, 18)
    statusLine.Font = Enum.Font.PatrickHand
    statusLine.Text = Session.StatusText
    statusLine.TextColor3 = THEME.InkDeep
    statusLine.TextSize = 13
    statusLine.TextXAlignment = Enum.TextXAlignment.Left
    statusLine.TextTruncate = Enum.TextTruncate.AtEnd
    statusLine.Parent = progCard

    -- Toggles Container
    local togglesWrap = Instance.new("Frame")
    togglesWrap.LayoutOrder = 2
    togglesWrap.BackgroundTransparency = 1
    togglesWrap.Size = UDim2.new(1, 0, 0, 167)
    togglesWrap.Parent = body

    local tList = Instance.new("UIListLayout")
    tList.Padding = UDim.new(0, 5)
    tList.Parent = togglesWrap

    local refreshMasterToggle = CreateNativeToggleRow(togglesWrap, "Auto Farm BMO UGC", "Full loop: Tutorial -> Hub -> Presents -> Badge", "AutoFarm", function(on)
        if not on then
            Session.StatusText = "Paused by user"
            CleanupTempFloors()
        else
            Session.StatusText = "Resuming Giftsplosion farm..."
        end
    end)
    CreateNativeToggleRow(togglesWrap, "Auto Skip Tutorial", "Skips Tutorial place straight to Hub", "AutoSkipTutorial")
    CreateNativeToggleRow(togglesWrap, "Auto Collect Presents", "Streams & grabs PresentOfOoo across maps", "AutoCollectPresents")
    CreateNativeToggleRow(togglesWrap, "Auto Combat Assist", "Optional: Auto attack & abilities on enemies", "AutoCombat")

    -- Action Buttons Row
    local primaryBtnHolder, primaryBtn, setPrimaryBtnColors = CreateNative3DButton(
        body,
        Config.AutoFarm and "PAUSE AUTO FARM" or "START AUTO FARM",
        Config.AutoFarm and THEME.RedTop or THEME.GreenTop,
        Config.AutoFarm and THEME.RedBot or THEME.GreenBot,
        Config.AutoFarm and THEME.RedStroke or THEME.GreenStroke,
        36
    )
    primaryBtnHolder.LayoutOrder = 3

    TrackConn(primaryBtn.Activated:Connect(function()
        Config.AutoFarm = not Config.AutoFarm
        refreshMasterToggle(false)
        SaveSettings()
        if not Config.AutoFarm then
            Session.StatusText = "Paused by user"
            CleanupTempFloors()
        else
            Session.StatusText = "Starting Giftsplosion BMO UGC farm..."
        end
    end))

    local quickRow = Instance.new("Frame")
    quickRow.LayoutOrder = 4
    quickRow.BackgroundTransparency = 1
    quickRow.Size = UDim2.new(1, 0, 0, 34)
    quickRow.Parent = body

    local _, scanBtn = CreateNative3DButton(quickRow, "Scan Presents", THEME.BmoTeal, THEME.BmoTealDark, THEME.InkDark, 32)
    scanBtn.Parent.Size = UDim2.new(0.485, 0, 0, 32)
    scanBtn.Parent.Position = UDim2.new(0, 0, 0, 0)

    local _, lobbyBtn = CreateNative3DButton(quickRow, "Return To Hub", THEME.OrangeTop, THEME.OrangeBot, THEME.OrangeStroke, 32)
    lobbyBtn.Parent.Size = UDim2.new(0.485, 0, 0, 32)
    lobbyBtn.Parent.Position = UDim2.new(0.515, 0, 0, 0)

    TrackConn(scanBtn.Activated:Connect(function()
        task.spawn(function()
            Session.StatusText = "Manual scan: checking presents in " .. Session.PlaceLabel .. "..."
            local found = CollectAvailablePresentsInPlace(true)
            CheckBadgeOwned(true)
            if not Session.BadgeOwned then
                Session.StatusText = found and ("Collected! Total: " .. Session.PresentCount .. "/3") or ("No uncollected presents in " .. Session.PlaceLabel)
            end
        end)
    end))
    TrackConn(lobbyBtn.Activated:Connect(function()
        task.spawn(function()
            ReturnToHubFromAdventure()
        end)
    end))

    local footerCredit = Instance.new("TextLabel")
    footerCredit.LayoutOrder = 5
    footerCredit.BackgroundColor3 = THEME.InsetDark
    footerCredit.BorderSizePixel = 0
    footerCredit.Size = UDim2.new(1, 0, 0, 22)
    footerCredit.Font = Enum.Font.PatrickHand
    footerCredit.Text = "Credit: @FhriiXPloit on YouTube  •  Auto-Save ON"
    footerCredit.TextColor3 = THEME.InkDark
    footerCredit.TextSize = 13
    footerCredit.Parent = body
    AddCorner(footerCredit, 6)
    AddStroke(footerCredit, THEME.StrokeMuted, 1.2)

    -- Live UI Updater Loop
    task.spawn(function()
        local lastCount = -1
        local lastAutoFarm = nil
        while Session.IsAlive and gui.Parent do
            local count = math.clamp(Session.PresentCount, 0, 3)
            if Session.BadgeOwned then
                count = 3
            end
            badgeTag.Text = Session.BadgeOwned
                and "BMO SHOULDER PAL: UNLOCKED! (GIFTSPLOSION BADGE)"
                or string.format("BMO SHOULDER PAL  |  %d/3 PRESENTS  |  %s", count, Session.PlaceLabel)
            badgeTag.BackgroundColor3 = Session.BadgeOwned and THEME.GreenTop or THEME.BmoTeal
            miniText.Text = Session.BadgeOwned and "BMO UGC • DONE!" or string.format("BMO UGC • %d/3", count)
            statusLine.Text = Session.StatusText

            if count ~= lastCount then
                lastCount = count
                barFill.Visible = count > 0
                TweenService:Create(barFill, TweenInfo.new(0.25), {
                    Size = UDim2.new(count / 3, 0, 1, 0),
                }):Play()
                for i = 1, 3 do
                    local done = i <= count
                    slotLabels[i].Frame.BackgroundColor3 = done and Color3.fromHex("D5F2B8") or THEME.InsetCard
                    slotLabels[i].Stroke.Color = done and THEME.GreenStroke or THEME.StrokeMuted
                    slotLabels[i].Label.Text = done and ("Gift #" .. i .. " ✓") or ("Gift #" .. i)
                end
            end

            if Config.AutoFarm ~= lastAutoFarm then
                lastAutoFarm = Config.AutoFarm
                refreshMasterToggle(false)
                if Config.AutoFarm then
                    setPrimaryBtnColors(THEME.RedTop, THEME.RedBot, THEME.RedStroke, "PAUSE AUTO FARM")
                else
                    setPrimaryBtnColors(THEME.GreenTop, THEME.GreenBot, THEME.GreenStroke, "START AUTO FARM")
                end
            end

            task.wait(0.25)
        end
    end)
end

-- ============================================================================
-- 11. BOOTSTRAP
-- ============================================================================
Session.PlaceLabel = GetCurrentPlaceKey()
BuildNativeGui()
task.spawn(function()
    CheckBadgeOwned(true)
    SyncSaveDataFromServer(3.5)
end)
StartCoordinatorWatchdog()
