--[[
    Dragon Adventures — Giftsplosion 2026 Free UGC (Mereen Shoulder Plush) Automation
    Target Reward: Badge 2435351337095301 ("Dragon Adventures Giftsplosion 2026") -> Mereen Shoulder Plush
    Credit: @FhriiXPloit on YouTube
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local BadgeService = game:GetService("BadgeService")
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local okCoreGui, CoreGui = pcall(game.GetService, game, "CoreGui")
if not okCoreGui then
    CoreGui = nil
end

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

--------------------------------------------------------------------------------
-- 1. Constants & Configuration
--------------------------------------------------------------------------------
local SCRIPT_KEY = "DragonAdventuresGiftsplosionHub"
local GUI_NAME = "DA_Giftsplosion_UGC_Hub"
local SETTINGS_DIR = "DragonAdventures_Giftsplosion"
local SETTINGS_FILE = SETTINGS_DIR .. "/settings.json"

local TARGET_GAME_ID = 1235188606
if game.GameId ~= TARGET_GAME_ID then
    return
end
local EVENT_WORLD_NAME = "Christmas2026"
local EVENT_PLACE_ID = 5777228223
local BADGE_ID = 2435351337095301

local POSITIONS = {
    Snowman = Vector3.new(145, 14, 503),
    DeliveryQueue = Vector3.new(-100.1, 20, 456.9),
    DeliveryConveyor = Vector3.new(-29.9, 40, 445.1),
    DeliverySpawner = Vector3.new(-30.6, 34, 468.9),
    BakeryQueue = Vector3.new(62.9, 14, 848.4),
    NutcrackerQueue = Vector3.new(140.2, 45, 973.4),
    NutcrackerBoundary = Vector3.new(772.9366, 96.008, 2297.773),
    TreeTopper = Vector3.new(140.1434, 183.7232, 608.5034),
    PresentSpot = Vector3.new(150.5, 6.0, 579.0),
}

local SPEED_PRESETS = { 140, 180, 215 }

local DEFAULT_SETTINGS = {
    AutoEnabled = true,
    AutoSkipCutscenes = true,
    AutoClaimRewards = true,
    AutoWorldTeleport = true,
    FlightSpeed = SPEED_PRESETS[2],
    Collapsed = false,
    WindowPosXScale = 1,
    WindowPosXOffset = -18,
    WindowPosYScale = 0,
    WindowPosYOffset = 74,
}

--------------------------------------------------------------------------------
-- 2. Single-Instance Teardown & Connection/Thread Registry
--------------------------------------------------------------------------------
local function safeCall(fn, ...)
    local ok, a, b, c = pcall(fn, ...)
    return ok, a, b, c
end

if type(_G[SCRIPT_KEY]) == "table" and type(_G[SCRIPT_KEY].Cleanup) == "function" then
    safeCall(_G[SCRIPT_KEY].Cleanup)
end

local Runtime = {
    Alive = true,
    Connections = {},
    Threads = {},
    ScreenGui = nil,
    StatusText = "Initializing...",
    DetailText = "Checking game state",
    ActiveStepId = "World",
    IsBusy = false,
    BadgeOwned = false,
    LastBadgeCheck = 0,
    StepRetries = {},
    Settings = table.clone(DEFAULT_SETTINGS),
}

local function trackConn(conn)
    if conn then
        table.insert(Runtime.Connections, conn)
    end
    return conn
end

local function spawnTracked(fn)
    local co = task.spawn(function()
        if not Runtime.Alive then
            return
        end
        fn()
    end)
    table.insert(Runtime.Threads, co)
    return co
end

local function restoreCharacterAndCamera()
    safeCall(function()
        local cam = Workspace.CurrentCamera
        if cam and cam.CameraType ~= Enum.CameraType.Custom then
            cam.CameraType = Enum.CameraType.Custom
        end
    end)
    safeCall(function()
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp and hrp:IsA("BasePart") then
            hrp.Anchored = false
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end
        local dragons = char and char:FindFirstChild("Dragons")
        if dragons then
            for _, m in ipairs(dragons:GetChildren()) do
                local root = m:FindFirstChild("HumanoidRootPart")
                if root and root:IsA("BasePart") then
                    root.Anchored = false
                    root.AssemblyLinearVelocity = Vector3.zero
                    root.AssemblyAngularVelocity = Vector3.zero
                end
            end
        end
    end)
end

function Runtime.Cleanup()
    Runtime.Alive = false
    if Runtime.ActivePinConn then
        safeCall(function()
            Runtime.ActivePinConn:Disconnect()
        end)
        Runtime.ActivePinConn = nil
    end
    for _, conn in ipairs(Runtime.Connections) do
        safeCall(function()
            conn:Disconnect()
        end)
    end
    table.clear(Runtime.Connections)

    for _, co in ipairs(Runtime.Threads) do
        safeCall(function()
            if coroutine.status(co) ~= "dead" then
                task.cancel(co)
            end
        end)
    end
    table.clear(Runtime.Threads)

    if typeof(Runtime.ScreenGui) == "Instance" then
        safeCall(function()
            Runtime.ScreenGui:Destroy()
        end)
    end
    Runtime.ScreenGui = nil
    restoreCharacterAndCamera()
end

_G[SCRIPT_KEY] = Runtime

--------------------------------------------------------------------------------
-- 3. Thread Identity Bridge & Settings Persistence
--------------------------------------------------------------------------------
local GetIdentityFn = (type(getthreadidentity) == "function" and getthreadidentity)
    or (type(get_thread_identity) == "function" and get_thread_identity)
    or (type(getthreadcontext) == "function" and getthreadcontext)
    or (type(syn) == "table" and type(syn.get_thread_identity) == "function" and syn.get_thread_identity)
    or nil

local SetIdentityFn = (type(setthreadidentity) == "function" and setthreadidentity)
    or (type(set_thread_identity) == "function" and set_thread_identity)
    or (type(setthreadcontext) == "function" and setthreadcontext)
    or (type(syn) == "table" and type(syn.set_thread_identity) == "function" and syn.set_thread_identity)
    or nil

local function callWithGameIdentity(fn, ...)
    local args = table.pack(...)
    if GetIdentityFn and SetIdentityFn then
        local okOld, oldId = pcall(GetIdentityFn)
        if okOld and oldId ~= 2 then
            pcall(SetIdentityFn, 2)
            local ok, r1, r2, r3 = pcall(fn, table.unpack(args, 1, args.n))
            pcall(SetIdentityFn, oldId)
            return ok, r1, r2, r3
        end
    end
    return pcall(fn, table.unpack(args, 1, args.n))
end

local function loadSettings()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then
        return
    end
    safeCall(function()
        if not isfile(SETTINGS_FILE) then
            return
        end
        local raw = readfile(SETTINGS_FILE)
        local decoded = HttpService:JSONDecode(raw)
        if type(decoded) == "table" then
            for k, v in pairs(DEFAULT_SETTINGS) do
                if type(decoded[k]) == type(v) then
                    Runtime.Settings[k] = decoded[k]
                end
            end
        end
        local spd = Runtime.Settings.FlightSpeed
        if spd <= 95 then
            Runtime.Settings.FlightSpeed = DEFAULT_SETTINGS.FlightSpeed
        else
            local bestPreset = SPEED_PRESETS[1]
            local bestDiff = math.huge
            for _, preset in ipairs(SPEED_PRESETS) do
                local diff = math.abs(spd - preset)
                if diff < bestDiff then
                    bestDiff = diff
                    bestPreset = preset
                end
            end
            Runtime.Settings.FlightSpeed = bestPreset
        end
        Runtime.Settings.WindowPosXOffset = math.clamp(Runtime.Settings.WindowPosXOffset, -900, 900)
        Runtime.Settings.WindowPosYOffset = math.clamp(Runtime.Settings.WindowPosYOffset, -200, 600)
    end)
end

local function saveSettings()
    if type(writefile) ~= "function" then
        return
    end
    safeCall(function()
        if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(SETTINGS_DIR) then
            makefolder(SETTINGS_DIR)
        end
        writefile(SETTINGS_FILE, HttpService:JSONEncode(Runtime.Settings))
    end)
end

loadSettings()
saveSettings()

--------------------------------------------------------------------------------
-- 4. Game Modules & Remote Helpers
--------------------------------------------------------------------------------
local SonarModule = ReplicatedStorage:FindFirstChild("Sonar")
local SonarFn = nil
if SonarModule then
    local ok, res = callWithGameIdentity(require, SonarModule)
    if ok and (type(res) == "function" or type(res) == "table") then
        SonarFn = res
    end
end

local SonarCache = {}
local function getSonar(name)
    if SonarCache[name] ~= nil then
        return SonarCache[name] or nil
    end
    if not SonarFn then
        return nil
    end
    local ok, mod = callWithGameIdentity(function()
        return SonarFn(name)
    end)
    if ok and mod ~= nil then
        SonarCache[name] = mod
        return mod
    end
    SonarCache[name] = false
    return nil
end

local RemotesFolder = ReplicatedStorage:WaitForChild("Remotes", 15)
local function getRemote(name)
    if not RemotesFolder then
        RemotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
    end
    return RemotesFolder and RemotesFolder:FindFirstChild(name) or nil
end

local function invokeWithTimeout(rf, timeoutSec, ...)
    if typeof(rf) ~= "Instance" or not rf:IsA("RemoteFunction") then
        return false, "MissingRemoteFunction"
    end
    local args = table.pack(...)
    local done = false
    local okCall = false
    local r1, r2, r3 = nil, nil, nil
    local co = task.spawn(function()
        okCall, r1, r2, r3 = pcall(rf.InvokeServer, rf, table.unpack(args, 1, args.n))
        done = true
    end)
    local deadline = os.clock() + (timeoutSec or 5)
    while not done and Runtime.Alive and os.clock() < deadline do
        task.wait(0.05)
    end
    if not done then
        safeCall(task.cancel, co)
        return false, "Timeout"
    end
    return okCall, r1, r2, r3
end

local function fireClick(btn)
    if typeof(btn) ~= "Instance" then
        return false
    end
    if type(firesignal) == "function" then
        local fired = false
        for _, sigName in ipairs({ "Activated", "MouseButton1Click" }) do
            local ok = pcall(function()
                local sig = btn[sigName]
                if sig then
                    firesignal(sig)
                    fired = true
                end
            end)
            if ok and fired then
                return true
            end
        end
    end
    return false
end

--------------------------------------------------------------------------------
-- 5. Authoritative State & Progression Reader
--------------------------------------------------------------------------------
local function getPlayerClient()
    local pw = getSonar("PlayerWrapper")
    if pw and type(pw.GetClient) == "function" then
        local ok, client = callWithGameIdentity(pw.GetClient)
        if ok and client then
            return client
        end
    end
    return nil
end

local function getPlayerDataFolder()
    local client = getPlayerClient()
    if client and client.PlayerData then
        return client.PlayerData
    end
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local pdg = pg and pg:FindFirstChild("PlayerDataGui")
    return pdg and pdg:FindFirstChild("Data") or nil
end

local function getWorldName()
    local ws = getSonar("WorldService")
    if ws and type(ws.GetWorldName) == "function" then
        local ok, name = callWithGameIdentity(ws.GetWorldName)
        if ok and type(name) == "string" then
            return name
        end
    end
    if game.PlaceId == EVENT_PLACE_ID then
        return EVENT_WORLD_NAME
    end
    return "Unknown"
end

local function isGiftsplosionAvailable()
    local gs = getSonar("GiftsplosionService")
    if gs and type(gs.IsAvailable) == "function" then
        local ok, avail = callWithGameIdentity(gs.IsAvailable)
        if ok then
            return avail == true
        end
    end
    local rel = Workspace:FindFirstChild("EventChristmasReleaseTime")
    local fin = Workspace:FindFirstChild("EventChristmasEndTime")
    if rel and fin and rel:IsA("IntValue") and fin:IsA("IntValue") then
        local now = Workspace:GetServerTimeNow()
        return now >= rel.Value and now <= fin.Value
    end
    return true
end

local function refreshBadgeOwnership(force)
    local now = os.clock()
    if not force and (now - Runtime.LastBadgeCheck) < 10 then
        return Runtime.BadgeOwned
    end
    Runtime.LastBadgeCheck = now
    local ok, hasBadge = pcall(BadgeService.UserHasBadgeAsync, BadgeService, LocalPlayer.UserId, BADGE_ID)
    if ok then
        Runtime.BadgeOwned = (hasBadge == true)
    end
    return Runtime.BadgeOwned
end

local function getQuestTaskBool(questFolder, chapterNum, taskNum)
    if not questFolder then
        return false
    end
    local chapters = questFolder:FindFirstChild("Chapters")
    local ch = chapters and chapters:FindFirstChild(tostring(chapterNum))
    local tk = ch and ch:FindFirstChild(tostring(taskNum))
    if tk and tk:IsA("BoolValue") then
        return tk.Value
    end
    return false
end

local function readProgressionSnapshot()
    local worldName = getWorldName()
    local inWinter = (worldName == EVENT_WORLD_NAME) or (game.PlaceId == EVENT_PLACE_ID)
    local pd = getPlayerDataFolder()
    local quests = pd and pd:FindFirstChild("Quests")
    local introQuest = quests and quests:FindFirstChild("ChristmasIntroQuest2026")
    local introCompleted = introQuest and introQuest:FindFirstChild("Completed")
    local isIntroDone = introCompleted and introCompleted:IsA("BoolValue") and introCompleted.Value or false

    local ce = pd and pd:FindFirstChild("ChristmasEvent2026")
    local topperQuest = ce and ce:FindFirstChild("TopperQuest")
    local topperDone = topperQuest and topperQuest:IsA("BoolValue") and topperQuest.Value or false

    local function topperStage(stageStr)
        local child = topperQuest and topperQuest:FindFirstChild(stageStr)
        return child and child:IsA("BoolValue") and child.Value or false
    end

    local enteredWorld = inWinter or getQuestTaskBool(introQuest, 1, 1)
    local talkedSnowman = isIntroDone or getQuestTaskBool(introQuest, 1, 2)
    local playedDelivery = isIntroDone and topperStage("1") or getQuestTaskBool(introQuest, 1, 3)
    local playedBakery = isIntroDone and topperStage("2") or getQuestTaskBool(introQuest, 1, 4)
    local playedNutcracker = isIntroDone and topperStage("3") or getQuestTaskBool(introQuest, 1, 5)
    local placedTopper = isIntroDone and topperStage("4") or getQuestTaskBool(introQuest, 1, 6)
    local collectedPresent = isIntroDone and topperDone or getQuestTaskBool(introQuest, 2, 1)
    local openedPresent = isIntroDone and topperDone or getQuestTaskBool(introQuest, 2, 2)

    local badgeOwned = Runtime.BadgeOwned

    -- Determine authoritative completion per milestone
    local steps = {
        {
            id = "World",
            label = "1. Enter Winter Wonderland",
            weight = 0.05,
            done = inWinter,
        },
        {
            id = "Snowman",
            label = "2. Talk to Snowman",
            weight = 0.05,
            done = talkedSnowman or badgeOwned,
        },
        {
            id = "DeliveryPresent",
            label = "3. Santa's Helper",
            weight = 0.30,
            done = playedDelivery or placedTopper or collectedPresent or badgeOwned,
        },
        {
            id = "Bakery",
            label = "4. Gingerbread Baker",
            weight = 0.25,
            done = playedBakery or placedTopper or collectedPresent or badgeOwned,
        },
        {
            id = "Nutcracker",
            label = "5. Nutcracker Minigame",
            weight = 0.20,
            done = playedNutcracker or placedTopper or collectedPresent or badgeOwned,
        },
        {
            id = "Topper",
            label = "6. Place Tree Topper",
            weight = 0.08,
            done = placedTopper or collectedPresent or badgeOwned,
        },
        {
            id = "Present",
            label = "7. Claim Present & Badge",
            weight = 0.07,
            done = badgeOwned or topperDone or (collectedPresent and (isIntroDone or openedPresent)),
        },
    }

    local totalWeight = 0
    local nextAction = "Complete"
    for _, step in ipairs(steps) do
        if step.done then
            totalWeight += step.weight
        elseif nextAction == "Complete" then
            nextAction = step.id
        end
    end

    if badgeOwned then
        totalWeight = 1.0
        nextAction = "Complete"
    end

    return {
        WorldName = worldName,
        InWinter = inWinter,
        Available = isGiftsplosionAvailable(),
        IsIntroDone = isIntroDone,
        TopperDone = topperDone,
        CollectedPresent = collectedPresent,
        OpenedPresent = openedPresent,
        BadgeOwned = badgeOwned,
        Progress = math.clamp(totalWeight, 0, 1),
        NextStep = nextAction,
        Steps = steps,
    }
end

--------------------------------------------------------------------------------
-- 6. Dragon Mount & Smooth Anti-Cheat Safe Flight Controller
--------------------------------------------------------------------------------
local function getCharacterRoot()
    local char = LocalPlayer.Character
    if not char then
        return nil, nil
    end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    return hrp, hum
end

local function getActiveDragon()
    local client = getPlayerClient()
    if client and client.CurrentDragon and client.CurrentDragon.DragonModel then
        local model = client.CurrentDragon.DragonModel
        if model.Parent then
            return client.CurrentDragon
        end
    end
    local chars = Workspace:FindFirstChild("Characters")
    local charFolder = (chars and chars:FindFirstChild(LocalPlayer.Name)) or LocalPlayer.Character
    local dragons = charFolder and charFolder:FindFirstChild("Dragons")
    if dragons then
        for _, m in ipairs(dragons:GetChildren()) do
            if m:IsA("Model") and m.Parent then
                local rem = m:FindFirstChild("Remotes")
                return {
                    DragonModel = m,
                    CanFly = true,
                    DamageRemote = rem and rem:FindFirstChild("PlaySoundRemote") or nil,
                }
            end
        end
    end
    return nil
end

local function getDragonPrimaryPart(dragon)
    if dragon and dragon.DragonModel then
        return dragon.DragonModel.PrimaryPart or dragon.DragonModel:FindFirstChild("HumanoidRootPart")
    end
    return nil
end

local function ensureDragonEquippedAndMounted()
    local client = getPlayerClient()
    local dragon = getActiveDragon()

    if not dragon then
        local pd = getPlayerDataFolder()
        local dragonsFolder = pd and pd:FindFirstChild("Dragons")
        if dragonsFolder then
            local bestSlot = nil
            for _, d in ipairs(dragonsFolder:GetChildren()) do
                bestSlot = d.Name
                break
            end
            if bestSlot then
                local equipRemote = getRemote("EquipDragonRemote")
                if equipRemote then
                    invokeWithTimeout(equipRemote, 5, bestSlot)
                    task.wait(0.8)
                end
            end
        end
        dragon = getActiveDragon()
    end

    if not dragon then
        return nil
    end

    -- Mount onto dragon seat if not seated
    local _, hum = getCharacterRoot()
    if hum and (not hum.SeatPart or not hum.SeatPart:IsDescendantOf(dragon.DragonModel)) then
        if type(dragon._sit) == "function" then
            callWithGameIdentity(dragon._sit, dragon)
            task.wait(0.35)
        end
    end

    -- Enable flying if supported
    if dragon.CanFly and not dragon.Flying and type(dragon._setFlying) == "function" then
        callWithGameIdentity(dragon._setFlying, dragon, true, true)
        task.wait(0.15)
    end

    return dragon
end

local function zeroAssemblyPhysics(part)
    if not part or not part:IsA("BasePart") then
        return
    end
    part.AssemblyLinearVelocity = Vector3.zero
    part.AssemblyAngularVelocity = Vector3.zero
end

local function setDragonVelocity(dragon, hrp, dir, speed, lookTarget)
    local dRoot = getDragonPrimaryPart(dragon)
    local part = dRoot or hrp
    if not part then
        return
    end
    part.Anchored = false
    if dragon and dragon.CanFly and not dragon.Flying and type(dragon._setFlying) == "function" then
        callWithGameIdentity(dragon._setFlying, dragon, true, true)
    end
    local bv = part:FindFirstChild("BodyVelocity")
    if bv and bv:IsA("BodyVelocity") then
        bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
        bv.Velocity = dir * speed
    end
    part.AssemblyLinearVelocity = dir * speed
    local bg = part:FindFirstChild("BodyGyro")
    if bg and bg:IsA("BodyGyro") and lookTarget then
        local flatLook = Vector3.new(lookTarget.X, part.Position.Y, lookTarget.Z)
        if (flatLook - part.Position).Magnitude > 0.2 then
            bg.CFrame = CFrame.lookAt(part.Position, flatLook)
        end
    end
end

local function stopDragonVelocity(dragon)
    local hrp = getCharacterRoot()
    local dRoot = getDragonPrimaryPart(dragon or getActiveDragon())
    for _, part in ipairs({ dRoot, hrp }) do
        if part and part:IsA("BasePart") then
            part.Anchored = false
            local bv = part:FindFirstChild("BodyVelocity")
            if bv and bv:IsA("BodyVelocity") then
                bv.Velocity = Vector3.zero
            end
            zeroAssemblyPhysics(part)
        end
    end
end

-- Smooth unanchored velocity flight (passes DeliveryPresent BlockTeleports check)
local function smoothMoveTo(targetPos, options)
    options = options or {}
    local stopDist = options.StopDistance or 8
    local speed = math.clamp(options.Speed or Runtime.Settings.FlightSpeed or DEFAULT_SETTINGS.FlightSpeed, 35, 240)
    local timeout = options.Timeout or 28
    local cruiseClearance = options.CruiseClearance or 18
    local shouldAbort = options.ShouldAbort

    local dragon = ensureDragonEquippedAndMounted()
    local hrp = getCharacterRoot()
    local dRoot = getDragonPrimaryPart(dragon)
    local anchorPart = dRoot or hrp
    if not anchorPart then
        return false, "NoCharacter"
    end

    local startPos = anchorPart.Position
    local totalDist = (targetPos - startPos).Magnitude
    timeout = math.max(timeout, (totalDist / speed) + 14)

    local waypoints = {}
    if cruiseClearance > 0 and totalDist > 35 then
        local cruiseY = math.max(startPos.Y, targetPos.Y + cruiseClearance)
        if startPos.Y < targetPos.Y + cruiseClearance then
            cruiseY = math.max(startPos.Y, targetPos.Y) + cruiseClearance
            table.insert(waypoints, Vector3.new(startPos.X, cruiseY, startPos.Z))
        end
        table.insert(waypoints, Vector3.new(targetPos.X, cruiseY, targetPos.Z))
    end
    table.insert(waypoints, targetPos)

    local deadline = os.clock() + timeout
    local okMoved = true
    local failReason = nil

    for idx, wp in ipairs(waypoints) do
        local tol = (idx == #waypoints) and stopDist or 10
        local lastBestDist = math.huge
        local lastProgressTime = os.clock()
        local climbUntil = 0
        while Runtime.Alive and os.clock() < deadline do
            if shouldAbort and shouldAbort() then
                okMoved = false
                failReason = "Aborted"
                break
            end
            dragon = getActiveDragon() or dragon
            hrp = getCharacterRoot()
            dRoot = getDragonPrimaryPart(dragon)
            anchorPart = dRoot or hrp
            if not anchorPart then
                okMoved = false
                failReason = "LostRoot"
                break
            end

            local currentPos = anchorPart.Position
            local delta = wp - currentPos
            local dist = delta.Magnitude
            if dist <= tol then
                break
            end

            local now = os.clock()
            if now < climbUntil then
                setDragonVelocity(dragon, hrp, Vector3.new(0, 1, 0), speed, wp)
                RunService.Heartbeat:Wait()
                continue
            end

            if dist < lastBestDist - 1.5 then
                lastBestDist = dist
                lastProgressTime = now
            elseif now - lastProgressTime > 2.2 then
                -- Climb briefly for 0.65s to clear obstacle, then resume heading toward waypoint
                climbUntil = now + 0.65
                lastProgressTime = now
                lastBestDist = math.huge
                setDragonVelocity(dragon, hrp, Vector3.new(0, 1, 0), speed, wp)
                RunService.Heartbeat:Wait()
                continue
            end

            setDragonVelocity(dragon, hrp, delta.Unit, speed, wp)
            RunService.Heartbeat:Wait()
        end
        if not okMoved then
            break
        end
        if os.clock() >= deadline then
            okMoved = false
            failReason = "Timeout"
            break
        end
    end

    stopDragonVelocity(dragon)
    return okMoved, failReason
end

--------------------------------------------------------------------------------
-- 7. Modal, Cutscene & Minigame Reward Supervisor
--------------------------------------------------------------------------------
local function handleCutsceneSkip()
    if not Runtime.Settings.AutoSkipCutscenes then
        return false
    end
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local crd = pg and pg:FindFirstChild("CutsceneRunnerDialogueGui")
    if not crd then
        return false
    end
    local skipFrame = crd:FindFirstChild("SkipFrame")
    local skipBtn = skipFrame and skipFrame:FindFirstChild("SkipButton")
    if skipFrame and skipFrame.Visible and skipBtn and skipBtn.Visible then
        local cr = getSonar("CutsceneRunner")
        if cr and type(cr.GetActiveCutscene) == "function" then
            local okGet, activeCutscene = callWithGameIdentity(cr.GetActiveCutscene)
            if okGet and activeCutscene and type(activeCutscene.RequestSkip) == "function" then
                callWithGameIdentity(activeCutscene.RequestSkip, activeCutscene)
            end
        end
        fireClick(skipBtn)
        return true
    end
    return false
end

local function handleMinigameRewardFrames()
    if not Runtime.Settings.AutoClaimRewards then
        return false
    end
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local mGui = pg and pg:FindFirstChild("MinigamesGui")
    if not mGui then
        return false
    end

    local handled = false
    for _, frameName in ipairs({ "RewardFrame", "LeaderboardRewardFrame" }) do
        local frame = mGui:FindFirstChild(frameName)
        if frame and frame:IsA("GuiObject") and frame.Visible and frame.Position.Y.Scale > -0.5 then
            handled = true
            local rewardsFrame = frame:FindFirstChild("RewardsFrame")
            if rewardsFrame then
                for _, child in ipairs(rewardsFrame:GetChildren()) do
                    local claimBtn = child:FindFirstChild("ClaimButton")
                    if claimBtn and claimBtn:IsA("GuiButton") and claimBtn.Visible then
                        fireClick(claimBtn)
                        task.wait(0.15)
                    end
                end
            end
            local closeBtn = frame:FindFirstChild("CloseButton")
            if closeBtn and closeBtn:IsA("GuiButton") and closeBtn.Visible then
                fireClick(closeBtn)
                task.wait(0.2)
            end
            local mrc = getSonar("MinigameRewardClient")
            if mrc and type(mrc.End) == "function" then
                callWithGameIdentity(mrc.End)
            end
        end
    end
    return handled
end

local function handleGiftsplosionRewardPopup()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local grg = pg and pg:FindFirstChild("GiftsplosionRewardGui")
    if not grg then
        return false
    end
    local cf = grg:FindFirstChild("ContainerFrame")
    if cf and cf:IsA("GuiObject") and cf.Visible then
        local claimBtn = cf:FindFirstChild("ClaimButton")
        if claimBtn and claimBtn:IsA("GuiButton") then
            fireClick(claimBtn)
        end
        return true
    end
    return false
end

local function isAnyGameModalOpen()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if not pg then
        return false
    end
    local crd = pg:FindFirstChild("CutsceneRunnerDialogueGui")
    if crd and crd:FindFirstChild("SkipFrame") and crd.SkipFrame.Visible then
        return true
    end
    local grg = pg:FindFirstChild("GiftsplosionRewardGui")
    if grg and grg:FindFirstChild("ContainerFrame") and grg.ContainerFrame.Visible then
        return true
    end
    local mGui = pg:FindFirstChild("MinigamesGui")
    if mGui then
        local rf = mGui:FindFirstChild("RewardFrame")
        local lrf = mGui:FindFirstChild("LeaderboardRewardFrame")
        if (rf and rf:IsA("GuiObject") and rf.Visible and rf.Position.Y.Scale > -0.5)
            or (lrf and lrf:IsA("GuiObject") and lrf.Visible and lrf.Position.Y.Scale > -0.5) then
            return true
        end
    end
    return false
end

--------------------------------------------------------------------------------
-- 8. Gameplay Step Modules
--------------------------------------------------------------------------------
local lastUiTextPush = 0
local function setStatus(statusText, detailText, stepId)
    Runtime.StatusText = statusText
    if detailText then
        Runtime.DetailText = detailText
    end
    if stepId then
        Runtime.ActiveStepId = stepId
    end
    if type(Runtime.RefreshStatus) == "function" and (os.clock() - lastUiTextPush) >= 0.1 then
        lastUiTextPush = os.clock()
        safeCall(Runtime.RefreshStatus)
    end
end

local function getMinigameStartCountdown(mgFolder)
    if not mgFolder then
        return 0
    end
    local now = Workspace:GetServerTimeNow()
    local actualStart = mgFolder:FindFirstChild("ActualStart")
    if actualStart and (actualStart:IsA("IntValue") or actualStart:IsA("NumberValue")) and actualStart.Value > 0 then
        return math.max(0, math.ceil(actualStart.Value - now))
    end
    local nextStart = mgFolder:FindFirstChild("NextStart")
    if nextStart and (nextStart:IsA("IntValue") or nextStart:IsA("NumberValue")) and nextStart.Value > 0 then
        return math.max(0, math.ceil(nextStart.Value - now))
    end
    return 0
end

local function getMyDeliveryRunFolder(dpFolder)
    if not dpFolder then
        return nil
    end
    local runAttrName = "DeliveryPresentRun"
    local runsFolderName = "Runs"
    local dps = getSonar("DeliveryPresentService")
    if dps then
        if type(dps.RunAttribute) == "string" and dps.RunAttribute ~= "" then
            runAttrName = dps.RunAttribute
        end
        if type(dps.RunsFolderName) == "string" and dps.RunsFolderName ~= "" then
            runsFolderName = dps.RunsFolderName
        end
    end
    local runId = LocalPlayer:GetAttribute(runAttrName)
    if runId == nil then
        return nil
    end
    local runsFolder = dpFolder:FindFirstChild(runsFolderName)
    if not runsFolder then
        return nil
    end
    return runsFolder:FindFirstChild(tostring(runId))
end

local function isInDeliveryPresentRun()
    local dps = getSonar("DeliveryPresentService")
    if dps and type(dps.IsPlayerInRun) == "function" then
        local ok, inRun = callWithGameIdentity(dps.IsPlayerInRun, LocalPlayer)
        if ok and inRun then
            return true
        end
    end
    if LocalPlayer:GetAttribute("DeliveryPresentRun") ~= nil then
        return true
    end
    return false
end

local function isInMinigameSession(minigameName)
    if minigameName == "DeliveryPresent" and isInDeliveryPresentRun() then
        return true
    end
    local consts = getSonar("Constants")
    if consts and consts.Minigame == minigameName then
        return true
    end
    local mgRoot = ReplicatedStorage:FindFirstChild("Minigames")
    local mgFolder = mgRoot and mgRoot:FindFirstChild(minigameName)
    local qPlayers = mgFolder and mgFolder:FindFirstChild("QueuePlayers")
    if qPlayers then
        for _, slot in ipairs(qPlayers:GetChildren()) do
            if slot:IsA("ObjectValue") and slot.Value == LocalPlayer then
                local active = mgFolder:FindFirstChild("Active")
                if active and active:IsA("BoolValue") and active.Value then
                    return true
                end
            end
        end
    end
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local mGui = pg and pg:FindFirstChild("MinigamesGui")
    local sub = mGui and mGui:FindFirstChild(minigameName)
    local tl = sub and sub:FindFirstChild("TimeLabel")
    if sub and sub:IsA("GuiObject") and sub.Visible and sub.Position.Y.Scale > -0.5
        and tl and tl:IsA("GuiObject") and tl.Visible then
        return true
    end
    return false
end

local function stepEnterWinterWorld()
    setStatus("Teleporting to Winter Wonderland...", "Invoking WorldTeleportRemote", "World")
    local remote = getRemote("WorldTeleportRemote")
    if not remote then
        return false, "WorldTeleportRemote missing"
    end
    invokeWithTimeout(remote, 12, EVENT_PLACE_ID, {})
    task.wait(2)
    return getWorldName() == EVENT_WORLD_NAME
end

local function stepTalkToSnowman()
    setStatus("Talking to Snowman...", "Flying to Advent Tree Snowman", "Snowman")
    smoothMoveTo(POSITIONS.Snowman + Vector3.new(0, 4, 0), { StopDistance = 10, Timeout = 15, Speed = 95 })
    local talkRemote = getRemote("TalkToDynamicNPCQuestRemote")
    if talkRemote and talkRemote:IsA("RemoteEvent") then
        talkRemote:FireServer("ChristmasIntroQuest2026_TalkedToSnowman")
    end
    task.wait(0.8)
    return true
end

-- Minigame 1: Santa's Helper (DeliveryPresent) — Zero Instant Teleport
local function findMyDeliveryPresent()
    local consts = getSonar("Constants")
    if consts and consts.DeliveryPresent and consts.DeliveryPresent.PresentModel then
        local pm = consts.DeliveryPresent.PresentModel
        if pm.Parent then
            return pm, consts.DeliveryPresent.Color or pm:GetAttribute("Color")
        end
    end
    local env = Workspace:FindFirstChild("Environment")
    local dec = env and env:FindFirstChild("Decorational")
    local containers = { dec, Workspace }
    for _, container in ipairs(containers) do
        if container then
            for _, obj in ipairs(container:GetChildren()) do
                local pv = obj:FindFirstChild("Player")
                local box = obj:FindFirstChild("Box")
                if pv and pv:IsA("ObjectValue") and pv.Value == LocalPlayer and box then
                    return obj, obj:GetAttribute("Color")
                end
            end
        end
    end
    for _, obj in ipairs(CollectionService:GetTagged("DroppedPresent")) do
        local pv = obj:FindFirstChild("Player")
        local box = obj:FindFirstChild("Box")
        if pv and pv:IsA("ObjectValue") and pv.Value == LocalPlayer and box then
            return obj, obj:GetAttribute("Color")
        end
    end
    return nil, nil
end

local function getChimneyTargetPos(colorName)
    local interactions = Workspace:FindFirstChild("Interactions")
    local ceDirect = interactions and interactions:FindFirstChild("ChristmasEvent")
    if ceDirect then
        local dp = ceDirect:FindFirstChild("DeliveryPresent")
        local ch = dp and dp:FindFirstChild("Chimneys")
        local col = ch and ch:FindFirstChild(tostring(colorName))
        local interact = col and col:FindFirstChild("Interact")
        if interact and interact:IsA("BasePart") then
            return interact.Position
        end
    end
    local gu = getSonar("GameUtils")
    if gu and type(gu.GetWorkspaceInteraction) == "function" then
        local ok, ce = callWithGameIdentity(gu.GetWorkspaceInteraction, "ChristmasEvent")
        if ok and ce then
            local dp = ce:FindFirstChild("DeliveryPresent")
            local ch = dp and dp:FindFirstChild("Chimneys")
            local col = ch and ch:FindFirstChild(tostring(colorName))
            local interact = col and col:FindFirstChild("Interact")
            if interact and interact:IsA("BasePart") then
                return interact.Position
            end
        end
    end
    local att = Workspace.Terrain:FindFirstChild(tostring(colorName) .. "ChimneyAttachment")
    if att and att:IsA("Attachment") then
        return att.WorldPosition
    end
    return nil
end

local function getDeliverySafeSpeedCap(dragon)
    local flySpeed = (dragon and tonumber(dragon.FlySpeed)) or 32
    local tpMult = 10
    local dps = getSonar("DeliveryPresentService")
    if dps and type(dps.GetTeleportSpeedMultiplier) == "function" then
        local ok, val = callWithGameIdentity(dps.GetTeleportSpeedMultiplier)
        if ok and type(val) == "number" and val > 0 then
            tpMult = val
        end
    end
    return math.clamp(math.floor(flySpeed * math.min(tpMult * 0.70, 7.0)), 135, SPEED_PRESETS[3])
end

local CHIMNEY_CENTROID = Vector3.new(460, 120, 760)

local function getBestDeliveryPickupPoint(refPos)
    local targetRef = refPos or CHIMNEY_CENTROID
    local bestInteract = nil
    local bestDist = math.huge
    for _, obj in ipairs(CollectionService:GetTagged("DeliveryPickup")) do
        local interact = obj:FindFirstChild("Interact")
        if interact and interact:IsA("BasePart") then
            local d = (interact.Position - targetRef).Magnitude
            if d < bestDist then
                bestDist = d
                bestInteract = interact
            end
        end
    end
    if not bestInteract then
        return Vector3.new(-17.5, 52.0, 474.0), nil
    end
    local rel = bestInteract.CFrame:PointToObjectSpace(targetRef)
    local half = Vector3.new(
        math.max(1, bestInteract.Size.X * 0.5 - 3),
        math.max(1, bestInteract.Size.Y * 0.5 - 4),
        math.max(1, bestInteract.Size.Z * 0.5 - 3)
    )
    local clamped = Vector3.new(
        math.clamp(rel.X, -half.X, half.X),
        math.clamp(rel.Y, -half.Y, half.Y),
        math.clamp(rel.Z, -half.Z, half.Z)
    )
    return bestInteract.CFrame:PointToWorldSpace(clamped), bestInteract
end

-- Unanchored straight-line velocity flight with RenderStepped pin to override DragonMovementClass idle damping
local function flyDeliveryDirect(targetPos, options)
    options = options or {}
    local speed = math.clamp(options.Speed or SPEED_PRESETS[2], 45, SPEED_PRESETS[3])
    local stopDist = options.StopDistance or 6
    local keepMomentum = options.KeepMomentum == true
    local shouldAbort = options.ShouldAbort

    local dragon = ensureDragonEquippedAndMounted()
    local hrp = getCharacterRoot()
    local dRoot = getDragonPrimaryPart(dragon)
    local anchorPart = dRoot or hrp
    if not anchorPart then
        return false, "NoCharacter"
    end

    local startDist = (targetPos - anchorPart.Position).Magnitude
    local timeout = options.Timeout or math.max(10, (startDist / math.max(speed, 45)) + 8)

    local desiredVel = Vector3.zero
    if Runtime.ActivePinConn then
        safeCall(function()
            Runtime.ActivePinConn:Disconnect()
        end)
        Runtime.ActivePinConn = nil
    end

    local pinConn = RunService.RenderStepped:Connect(function()
        if not Runtime.Alive then
            return
        end
        local part = anchorPart
        if not part or not part.Parent then
            return
        end
        part.Anchored = false
        local bv = part:FindFirstChild("BodyVelocity")
        if bv and bv:IsA("BodyVelocity") then
            bv.MaxForce = Vector3.new(1e7, 1e7, 1e7)
            bv.P = 1e5
            bv.Velocity = desiredVel
        end
        part.AssemblyLinearVelocity = desiredVel
        local bg = part:FindFirstChild("BodyGyro")
        if bg and bg:IsA("BodyGyro") and desiredVel.Magnitude > 1 then
            local flatLook = Vector3.new(targetPos.X, part.Position.Y, targetPos.Z)
            if (flatLook - part.Position).Magnitude > 0.2 then
                bg.CFrame = CFrame.lookAt(part.Position, flatLook)
            end
        end
    end)
    Runtime.ActivePinConn = pinConn

    local deadline = os.clock() + timeout
    local prevPos = anchorPart.Position
    local lastBestDist = math.huge
    local lastProgressTime = os.clock()
    local climbUntil = 0
    local okMoved = true
    local failReason = nil

    while Runtime.Alive and os.clock() < deadline do
        if shouldAbort and shouldAbort() then
            okMoved = true
            failReason = "Aborted"
            break
        end

        dragon = getActiveDragon() or dragon
        hrp = getCharacterRoot()
        dRoot = getDragonPrimaryPart(dragon)
        anchorPart = dRoot or hrp
        if not anchorPart or not anchorPart.Parent then
            okMoved = false
            failReason = "LostRoot"
            break
        end

        if dragon and dragon.CanFly and not dragon.Flying and type(dragon._setFlying) == "function" then
            callWithGameIdentity(dragon._setFlying, dragon, true, true)
        end

        local curPos = anchorPart.Position
        local stepDelta = curPos - prevPos
        local delta = targetPos - curPos
        local dist = delta.Magnitude

        if dist <= stopDist then
            break
        end

        local desiredDir = delta.Unit
        if stepDelta.Magnitude > 55 and stepDelta:Dot(desiredDir) < -15 then
            okMoved = false
            failReason = "Rollback"
            break
        end
        prevPos = curPos

        local now = os.clock()
        if now < climbUntil then
            desiredVel = (desiredDir + Vector3.new(0, 0.85, 0)).Unit * speed
            RunService.Heartbeat:Wait()
            continue
        end

        if dist < lastBestDist - 2.0 then
            lastBestDist = dist
            lastProgressTime = now
        elseif now - lastProgressTime > 1.2 then
            climbUntil = now + 0.5
            lastProgressTime = now
            lastBestDist = math.huge
            desiredVel = (desiredDir + Vector3.new(0, 0.85, 0)).Unit * speed
            RunService.Heartbeat:Wait()
            continue
        end

        desiredVel = desiredDir * speed
        RunService.Heartbeat:Wait()
    end

    if os.clock() >= deadline and failReason == nil then
        okMoved = false
        failReason = "Timeout"
    end

    pinConn:Disconnect()
    if Runtime.ActivePinConn == pinConn then
        Runtime.ActivePinConn = nil
    end

    if not keepMomentum then
        desiredVel = Vector3.zero
        stopDragonVelocity(dragon)
    end

    return okMoved, failReason
end

local function stepDeliveryPresent(checkDoneFn)
    local mgRoot = ReplicatedStorage:FindFirstChild("Minigames")
    local dpFolder = mgRoot and mgRoot:FindFirstChild("DeliveryPresent")
    if not dpFolder then
        return false, "DeliveryPresent folder missing"
    end
    local activeVal = dpFolder:WaitForChild("Active", 5)
    local nextEndVal = dpFolder:FindFirstChild("NextEnd")
    local queueRemote = getRemote("MinigameQueueRemote")
    local spawnRemote = getRemote("SpawnDeliveryPresentRemote")
    local pickupRemote = getRemote("PickUpDeliveryPresentRemote")

    -- Support both instanced per-run DeliveryPresent (Runs/<id> + DeliveryPresentRun attribute)
    -- and legacy shared Active.Value matches.
    local function isDeliveryRunningForUs()
        if isInMinigameSession("DeliveryPresent") then
            return true
        end
        return false
    end

    local function getRunNextEndVal()
        local runFolder = getMyDeliveryRunFolder(dpFolder)
        local runEnd = runFolder and runFolder:FindFirstChild("NextEnd")
        if runEnd and (runEnd:IsA("IntValue") or runEnd:IsA("NumberValue")) then
            return runEnd
        end
        return nextEndVal
    end

    local function getRunCountdownVal()
        local runFolder = getMyDeliveryRunFolder(dpFolder)
        local runCd = runFolder and runFolder:FindFirstChild("Countdown")
        if runCd and (runCd:IsA("IntValue") or runCd:IsA("NumberValue")) then
            return runCd
        end
        return dpFolder:FindFirstChild("Countdown")
    end

    -- Legacy shared match check (only applies when top-level Active is true and we are not in a run)
    if activeVal and activeVal.Value and not isDeliveryRunningForUs() then
        setStatus("Santa's Helper: Waiting Match", "Current match active without us; flying to StartZone", "DeliveryPresent")
        smoothMoveTo(POSITIONS.DeliveryQueue, { StopDistance = 10, Timeout = 25, Speed = 115, CruiseClearance = 20 })
        local matchWaitStart = os.clock()
        while Runtime.Alive and Runtime.Settings.AutoEnabled and activeVal.Value and not isDeliveryRunningForUs() do
            if checkDoneFn() then
                return true
            end
            handleCutsceneSkip()
            handleMinigameRewardFrames()
            local rem = (nextEndVal and nextEndVal.Value > 0) and math.max(0, math.ceil(nextEndVal.Value - Workspace:GetServerTimeNow())) or 0
            setStatus("Santa's Helper: Waiting Match", rem > 0 and ("Next match in ~" .. rem .. "s") or "Waiting for active match to end", "DeliveryPresent")
            if os.clock() - matchWaitStart > 320 then
                return false, "Active match wait timeout"
            end
            task.wait(1)
        end
    end

    -- Join queue ONLY if we are not already inside a DeliveryPresent session/run
    if not isDeliveryRunningForUs() then
        setStatus("Santa's Helper: Queuing", "Flying to DeliveryPresent StartZone", "DeliveryPresent")
        smoothMoveTo(POSITIONS.DeliveryQueue, { StopDistance = 10, Timeout = 25, Speed = 115, CruiseClearance = 20 })
        if not isDeliveryRunningForUs() and queueRemote then
            invokeWithTimeout(queueRemote, 5, "DeliveryPresent", true)
        end

        local waitStart = os.clock()
        while Runtime.Alive and Runtime.Settings.AutoEnabled and not isDeliveryRunningForUs() do
            if checkDoneFn() then
                return true
            end
            handleCutsceneSkip()
            handleMinigameRewardFrames()
            if os.clock() - waitStart > 90 then
                return false, "Queue wait timeout"
            end
            local rem = getMinigameStartCountdown(dpFolder)
            setStatus("Santa's Helper: In Queue", rem > 0 and ("Starts in " .. rem .. "s") or "Waiting for match start", "DeliveryPresent")
            local qPlayers = dpFolder:FindFirstChild("QueuePlayers")
            local inSlot = false
            if qPlayers then
                for _, slot in ipairs(qPlayers:GetChildren()) do
                    if slot:IsA("ObjectValue") and slot.Value == LocalPlayer then
                        inSlot = true
                        break
                    end
                end
            end
            if not inSlot and not isDeliveryRunningForUs() and queueRemote then
                local dRoot = getDragonPrimaryPart(getActiveDragon()) or getCharacterRoot()
                if not dRoot or (dRoot.Position - POSITIONS.DeliveryQueue).Magnitude > 18 then
                    smoothMoveTo(POSITIONS.DeliveryQueue, { StopDistance = 10, Timeout = 10, Speed = 115 })
                end
                if not isDeliveryRunningForUs() then
                    invokeWithTimeout(queueRemote, 4, "DeliveryPresent", true)
                end
            end
            task.wait(0.35)
        end
    end

    if not isDeliveryRunningForUs() then
        return false, "Not in DeliveryPresent session"
    end

    -- Pre-position directly at Conveyor 2's chimney-facing corner during the 5s countdown
    setStatus("Santa's Helper: Starting", "Pre-positioning at nearest conveyor corner", "DeliveryPresent")
    local initialPickupPt = getBestDeliveryPickupPoint(nil)
    flyDeliveryDirect(initialPickupPt, {
        Speed = 140,
        StopDistance = 8,
        KeepMomentum = false,
        Timeout = 6,
        ShouldAbort = function()
            return not isDeliveryRunningForUs() or not Runtime.Settings.AutoEnabled
        end,
    })

    local countWait = os.clock()
    while Runtime.Alive and Runtime.Settings.AutoEnabled and isDeliveryRunningForUs() and os.clock() - countWait < 6.5 do
        local runCd = getRunCountdownVal()
        local runEnd = getRunNextEndVal()
        if runCd and runCd.Value == 0 then
            break
        end
        if runEnd and runEnd.Value > 0 and Workspace:GetServerTimeNow() >= (runEnd.Value - 299.5) then
            break
        end
        local consts = getSonar("Constants")
        if consts and consts.Minigame == "DeliveryPresent" then
            local pg = LocalPlayer:FindFirstChild("PlayerGui")
            local topFrame = pg and pg:FindFirstChild("MinigamesGui") and pg.MinigamesGui:FindFirstChild("TopFrame")
            if not topFrame or not topFrame.Visible or topFrame.Position.Y.Scale < -0.5 then
                if #CollectionService:GetTagged("DeliveryPickup") > 0 then
                    break
                end
            end
        end
        task.wait(0.15)
    end

    local deliveredCount = 0
    local matchStartClock = os.clock()
    local speedCapOverride = SPEED_PRESETS[3]
    local dropRemote = getRemote("PresentDroppedRemote")
    local dropConn = nil
    if dropRemote and dropRemote:IsA("RemoteEvent") then
        dropConn = trackConn(dropRemote.OnClientEvent:Connect(function(_, plr)
            if plr == LocalPlayer then
                deliveredCount += 1
            end
        end))
    end

    local function getRatePerMin()
        local elapsedMin = math.max((os.clock() - matchStartClock) / 60, 0.05)
        return deliveredCount / elapsedMin
    end

    while Runtime.Alive and Runtime.Settings.AutoEnabled and isDeliveryRunningForUs() do
        if checkDoneFn() then
            break
        end
        handleCutsceneSkip()

        local dragon = ensureDragonEquippedAndMounted()
        local dRoot = getDragonPrimaryPart(dragon)
        local hrp = getCharacterRoot()
        local curPos = (dRoot and dRoot.Position) or (hrp and hrp.Position) or POSITIONS.DeliveryConveyor
        local effectiveSpeed = math.min(
            Runtime.Settings.FlightSpeed or SPEED_PRESETS[2],
            getDeliverySafeSpeedCap(dragon),
            speedCapOverride
        )

        local present, colorName = findMyDeliveryPresent()
        if not present then
            setStatus(
                "Santa's Helper: Fetching Present",
                ("Delivered %d (%.1f/min) | %d spd -> Conveyor 2"):format(deliveredCount, getRatePerMin(), effectiveSpeed),
                "DeliveryPresent"
            )
            local pickupTarget = getBestDeliveryPickupPoint(curPos)
            local okPick, pickReason = flyDeliveryDirect(pickupTarget, {
                Speed = effectiveSpeed,
                StopDistance = 8,
                KeepMomentum = true,
                ShouldAbort = function()
                    return not isDeliveryRunningForUs() or not Runtime.Settings.AutoEnabled or (findMyDeliveryPresent() ~= nil)
                end,
            })
            if not okPick and pickReason == "Rollback" then
                speedCapOverride = math.max(125, effectiveSpeed - 25)
            end

            if not isDeliveryRunningForUs() or not Runtime.Settings.AutoEnabled then
                break
            end

            present, colorName = findMyDeliveryPresent()
            if not present and spawnRemote then
                invokeWithTimeout(spawnRemote, 2.5)
                local pollDeadline = os.clock() + 0.65
                while Runtime.Alive and isDeliveryRunningForUs() and os.clock() < pollDeadline do
                    present, colorName = findMyDeliveryPresent()
                    if present then
                        break
                    end
                    task.wait(0.04)
                end
            end
        else
            -- Re-tether if present detached onto ground
            local rope = present:FindFirstChild("RopeConstraint")
            local box = present:FindFirstChild("Box")
            if rope and rope:IsA("RopeConstraint") and not rope.Attachment1 and box and box:IsA("BasePart") then
                setStatus("Santa's Helper: Re-picking Present", "Recovering detached present", "DeliveryPresent")
                flyDeliveryDirect(box.Position + Vector3.new(0, 5, 0), {
                    Speed = effectiveSpeed,
                    StopDistance = 10,
                    KeepMomentum = true,
                    ShouldAbort = function()
                        return not isDeliveryRunningForUs() or not present.Parent or not Runtime.Settings.AutoEnabled
                    end,
                })
                if pickupRemote and pickupRemote:IsA("RemoteEvent") then
                    pickupRemote:FireServer()
                end
                task.wait(0.15)
            end

            local targetPos = colorName and getChimneyTargetPos(colorName) or nil
            if targetPos and present.Parent then
                setStatus(
                    "Santa's Helper: Delivering",
                    ("Color: %s | %d delivered (%.1f/min) | %d spd"):format(tostring(colorName), deliveredCount, getRatePerMin(), effectiveSpeed),
                    "DeliveryPresent"
                )
                local dropsBefore = deliveredCount
                local approachOrigin = (dRoot and dRoot.Position) or (hrp and hrp.Position) or curPos
                local flatVec = Vector3.new(targetPos.X - approachOrigin.X, 0, targetPos.Z - approachOrigin.Z)
                local approachDir = (flatVec.Magnitude > 0.1) and flatVec.Unit or Vector3.new(1, 0, 0)
                local passThroughPos = targetPos + Vector3.new(0, 4, 0) + (approachDir * 14)

                local okFly, flyReason = flyDeliveryDirect(passThroughPos, {
                    Speed = effectiveSpeed,
                    StopDistance = 5,
                    KeepMomentum = true,
                    ShouldAbort = function()
                        return not isDeliveryRunningForUs() or not present.Parent or not Runtime.Settings.AutoEnabled
                    end,
                })

                if okFly == false and flyReason == "Rollback" then
                    speedCapOverride = math.max(125, effectiveSpeed - 25)
                end

                -- Fallback tight pass through chimney center only if present did not trigger on initial fly-through
                if isDeliveryRunningForUs() and Runtime.Settings.AutoEnabled and present.Parent then
                    flyDeliveryDirect(targetPos + Vector3.new(0, 2, 0), {
                        Speed = math.min(effectiveSpeed, 110),
                        StopDistance = 4,
                        KeepMomentum = false,
                        Timeout = 2.0,
                        ShouldAbort = function()
                            return not isDeliveryRunningForUs() or not present.Parent or not Runtime.Settings.AutoEnabled
                        end,
                    })
                end

                -- Confirm PresentDroppedRemote fired if present vanished near chimney; downshift on BlockTeleports rejection
                if not present.Parent then
                    local ackDeadline = os.clock() + 0.35
                    while deliveredCount == dropsBefore and Runtime.Alive and os.clock() < ackDeadline do
                        task.wait(0.04)
                    end
                    if deliveredCount == dropsBefore and isDeliveryRunningForUs() and not checkDoneFn() then
                        speedCapOverride = math.max(125, effectiveSpeed - 25)
                    end
                end
            else
                task.wait(0.1)
            end
        end
    end

    stopDragonVelocity(getActiveDragon())

    if dropConn then
        dropConn:Disconnect()
    end

    -- Claim & close reward frame cleanly
    setStatus("Santa's Helper: Finishing", "Claiming minigame rewards", "DeliveryPresent")
    local rewardWait = os.clock()
    while Runtime.Alive and os.clock() - rewardWait < 12 do
        if handleMinigameRewardFrames() then
            task.wait(0.5)
        elseif checkDoneFn() then
            break
        else
            task.wait(0.35)
        end
    end
    task.wait(0.6)
    return true
end

-- Minigame 2: Gingerbread Baker (Bakery)
local function stepBakery(checkDoneFn)
    local startRemote = getRemote("StartBakeryMinigameRemote")
    local getOrderRemote = getRemote("GetBakeryOrderRemote")
    local submitOrderRemote = getRemote("SubmitBakeryOrderRemote")
    if not (startRemote and getOrderRemote and submitOrderRemote) then
        return false, "Bakery remotes missing"
    end

    setStatus("Gingerbread Baker: Moving", "Flying to Bakery StartZone", "Bakery")
    smoothMoveTo(POSITIONS.BakeryQueue, { StopDistance = 10, Timeout = 20, Speed = 95 })

    -- Wait out Bakery cooldown if any
    local pd = getPlayerDataFolder()
    local ce = pd and pd:FindFirstChild("ChristmasEvent2026")
    local bakeryCD = ce and ce:FindFirstChild("Bakery")
    if bakeryCD and (bakeryCD:IsA("NumberValue") or bakeryCD:IsA("IntValue")) then
        local waitDeadline = os.clock() + 18
        while Runtime.Alive and Runtime.Settings.AutoEnabled and bakeryCD.Value > Workspace:GetServerTimeNow() and os.clock() < waitDeadline do
            local rem = math.max(0, math.ceil(bakeryCD.Value - Workspace:GetServerTimeNow()))
            setStatus("Gingerbread Baker: Cooldown", ("Available in %ds"):format(rem), "Bakery")
            task.wait(0.5)
        end
    end

    setStatus("Gingerbread Baker: Starting", "Invoking StartBakeryMinigameRemote", "Bakery")
    local okStart, started = invokeWithTimeout(startRemote, 6)
    if not okStart or not started then
        -- Fallback: step into Bakery StartZone to trigger client queue countdown if server rejected direct start
        smoothMoveTo(POSITIONS.BakeryQueue - Vector3.new(0, 3, 0), { StopDistance = 4, Timeout = 8, Speed = 70 })
        task.wait(6)
    end

    local cookiesBaked = 0
    local maxIterations = 35
    local runDeadline = os.clock() + 90

    for _ = 1, maxIterations do
        if not Runtime.Alive or not Runtime.Settings.AutoEnabled or checkDoneFn() or os.clock() >= runDeadline then
            break
        end
        handleCutsceneSkip()

        -- If BakeryClient UI took over, drive it; otherwise use verified server order RPC directly
        local okOrd, orderTbl = invokeWithTimeout(getOrderRemote, 5)
        if not okOrd or type(orderTbl) ~= "table" then
            break
        end

        -- Build clean copy of required order ingredients and pace naturally
        local submission = {}
        for ingredientName, required in pairs(orderTbl) do
            if required then
                submission[ingredientName] = true
            end
        end

        setStatus("Gingerbread Baker: Baking", ("Completed %d cookies"):format(cookiesBaked), "Bakery")
        task.wait(0.65)

        local okSub, correct, ended, correctCount = invokeWithTimeout(submitOrderRemote, 5, submission)
        if okSub and correct then
            cookiesBaked = tonumber(correctCount) or (cookiesBaked + 1)
        end
        if okSub and ended then
            break
        end
        task.wait(0.25)
    end

    -- Ensure BakeryClient camera/controls are restored if it opened
    local consts = getSonar("Constants")
    if consts and consts.Minigame == "Bakery" then
        local bc = getSonar("BakeryClient")
        if bc and type(bc.End) == "function" then
            callWithGameIdentity(bc.End)
        end
    end
    restoreCharacterAndCamera()

    setStatus("Gingerbread Baker: Finishing", "Claiming minigame rewards", "Bakery")
    local rewardWait = os.clock()
    while Runtime.Alive and os.clock() - rewardWait < 12 do
        if handleMinigameRewardFrames() then
            task.wait(0.5)
        elseif checkDoneFn() then
            break
        else
            task.wait(0.35)
        end
    end
    task.wait(0.6)
    return true
end

-- Minigame 3: Nutcracker
local function findValidNutcracker(dragonPos)
    local bestRoot = nil
    local bestDist = math.huge
    for _, model in ipairs(CollectionService:GetTagged("Nutcracker")) do
        if model:IsA("Model") and model.Parent then
            local upVal = model:FindFirstChild("Up")
            local showPrompt = model:GetAttribute("ShowPrompt") == true
            local isPenguin = model:GetAttribute("Penguin") == true
            if upVal and upVal:IsA("BoolValue") and upVal.Value and showPrompt and not isPenguin then
                local root = model:FindFirstChild("BasePart") or model.PrimaryPart
                if root and root:IsA("BasePart") then
                    -- Respect arena boundary
                    if (root.Position - POSITIONS.NutcrackerBoundary).Magnitude <= 330 then
                        local d = (root.Position - dragonPos).Magnitude
                        if d < bestDist then
                            bestDist = d
                            bestRoot = root
                        end
                    end
                end
            end
        end
    end
    return bestRoot, bestDist
end

local function stepNutcracker(checkDoneFn)
    local mgRoot = ReplicatedStorage:FindFirstChild("Minigames")
    local ncFolder = mgRoot and mgRoot:FindFirstChild("Nutcracker")
    if not ncFolder then
        return false, "Nutcracker folder missing"
    end
    local activeVal = ncFolder:WaitForChild("Active", 5)
    local hitsVal = ncFolder:WaitForChild("NutcrackersHit", 5)
    local queueRemote = getRemote("MinigameQueueRemote")

    local dragon = ensureDragonEquippedAndMounted()
    if not dragon then
        return false, "No dragon equipped for Nutcracker"
    end

    if activeVal.Value and not isInMinigameSession("Nutcracker") then
        setStatus("Nutcracker: Waiting Match", "Current match active without us; flying to StartZone", "Nutcracker")
        smoothMoveTo(POSITIONS.NutcrackerQueue, { StopDistance = 10, Timeout = 25, Speed = 95, CruiseClearance = 20 })
        local matchWaitStart = os.clock()
        while Runtime.Alive and Runtime.Settings.AutoEnabled and activeVal.Value and not isInMinigameSession("Nutcracker") do
            if checkDoneFn() then
                return true
            end
            handleCutsceneSkip()
            handleMinigameRewardFrames()
            local nextEnd = ncFolder:FindFirstChild("NextEnd")
            local rem = (nextEnd and nextEnd.Value > 0) and math.max(0, math.ceil(nextEnd.Value - Workspace:GetServerTimeNow())) or 0
            setStatus("Nutcracker: Waiting Match", rem > 0 and ("Next match in ~" .. rem .. "s") or "Waiting for active match to end", "Nutcracker")
            if os.clock() - matchWaitStart > 180 then
                return false, "Active match wait timeout"
            end
            task.wait(1)
        end
    end

    if not activeVal.Value and not isInMinigameSession("Nutcracker") then
        setStatus("Nutcracker: Queuing", "Flying to Nutcracker StartZone", "Nutcracker")
        smoothMoveTo(POSITIONS.NutcrackerQueue, { StopDistance = 12, Timeout = 20, Speed = 95 })
        if not isInMinigameSession("Nutcracker") and queueRemote then
            invokeWithTimeout(queueRemote, 5, "Nutcracker", true)
        end

        local waitStart = os.clock()
        while Runtime.Alive and Runtime.Settings.AutoEnabled and not activeVal.Value and not isInMinigameSession("Nutcracker") do
            if checkDoneFn() then
                return true
            end
            handleCutsceneSkip()
            handleMinigameRewardFrames()
            if os.clock() - waitStart > 60 then
                return false, "Nutcracker queue timeout"
            end
            local rem = getMinigameStartCountdown(ncFolder)
            setStatus("Nutcracker: In Queue", rem > 0 and ("Starts in " .. rem .. "s") or "Waiting for match start", "Nutcracker")
            local qPlayers = ncFolder:FindFirstChild("QueuePlayers")
            local inSlot = false
            if qPlayers then
                for _, slot in ipairs(qPlayers:GetChildren()) do
                    if slot:IsA("ObjectValue") and slot.Value == LocalPlayer then
                        inSlot = true
                        break
                    end
                end
            end
            if not inSlot and not isInMinigameSession("Nutcracker") and queueRemote then
                local dRoot = getDragonPrimaryPart(getActiveDragon()) or getCharacterRoot()
                if not dRoot or (dRoot.Position - POSITIONS.NutcrackerQueue).Magnitude > 18 then
                    smoothMoveTo(POSITIONS.NutcrackerQueue, { StopDistance = 10, Timeout = 8, Speed = 95 })
                end
                if not isInMinigameSession("Nutcracker") then
                    invokeWithTimeout(queueRemote, 4, "Nutcracker", true)
                end
            end
            task.wait(0.5)
        end
    end

    setStatus("Nutcracker: Starting", "Waiting for arena teleport", "Nutcracker")
    task.wait(6.5)

    local lastHitTick = 0
    while Runtime.Alive and Runtime.Settings.AutoEnabled and activeVal.Value do
        if checkDoneFn() then
            break
        end
        handleCutsceneSkip()

        dragon = ensureDragonEquippedAndMounted()
        local dRoot = getDragonPrimaryPart(dragon)
        local hrp = getCharacterRoot()
        local curPos = (dRoot and dRoot.Position) or (hrp and hrp.Position) or POSITIONS.NutcrackerBoundary
        local dmgRemote = dragon and dragon.DamageRemote

        local targetRoot, dist = findValidNutcracker(curPos)
        if targetRoot and dmgRemote then
            setStatus("Nutcracker: Whacking", ("Hits: %d | Targeting active nutcracker"):format(hitsVal and hitsVal.Value or 0), "Nutcracker")
            if dist > 65 then
                local hoverPos = targetRoot.Position + Vector3.new(0, 18, 0)
                smoothMoveTo(hoverPos, {
                    StopDistance = 28,
                    Timeout = 8,
                    Speed = 105,
                    CruiseClearance = 0,
                    ShouldAbort = function()
                        return not activeVal.Value or not targetRoot.Parent
                    end,
                })
            end
            if targetRoot.Parent and (os.clock() - lastHitTick) >= 0.14 then
                local model = targetRoot.Parent
                if model and model:GetAttribute("ShowPrompt") == true and model:GetAttribute("Penguin") ~= true then
                    safeCall(function()
                        dmgRemote:FireServer("Breath", "Nutcrackers", targetRoot)
                    end)
                    lastHitTick = os.clock()
                end
            end
            task.wait(0.08)
        else
            setStatus("Nutcracker: Scanning", ("Hits: %d | Waiting for wave"):format(hitsVal and hitsVal.Value or 0), "Nutcracker")
            task.wait(0.2)
        end
    end

    setStatus("Nutcracker: Finishing", "Claiming minigame rewards", "Nutcracker")
    local rewardWait = os.clock()
    while Runtime.Alive and os.clock() - rewardWait < 15 do
        if handleMinigameRewardFrames() then
            task.wait(0.5)
        elseif checkDoneFn() then
            break
        else
            task.wait(0.4)
        end
    end
    task.wait(0.8)
    return true
end

local function stepPlaceTreeTopper()
    setStatus("Placing Tree Topper...", "Flying to top of Advent Tree", "Topper")
    local topperPos = POSITIONS.TreeTopper
    local topperSvc = getSonar("ChristmasIntroTopperService")
    if topperSvc and type(topperSvc.GetSpot) == "function" then
        local ok, cf = callWithGameIdentity(topperSvc.GetSpot)
        if ok and typeof(cf) == "CFrame" then
            topperPos = cf.Position
        end
    end

    smoothMoveTo(topperPos + Vector3.new(0, 4, 4), { StopDistance = 12, Timeout = 25, Speed = 95, CruiseClearance = 25 })
    local placeRemote = getRemote("PlaceTreeTopperRemote")
    if not placeRemote then
        return false, "PlaceTreeTopperRemote missing"
    end
    local ok, res = invokeWithTimeout(placeRemote, 8)
    task.wait(1.0)
    handleCutsceneSkip()
    return ok and (res == true)
end

local function stepClaimRodgerPresent()
    setStatus("Claiming Rodger's Present...", "Waiting for airdrop & flying to Advent Tree", "Present")

    -- Skip airdrop / topper cutscenes so present spawns promptly
    local skipDeadline = os.clock() + 14
    while Runtime.Alive and os.clock() < skipDeadline do
        handleCutsceneSkip()
        if handleGiftsplosionRewardPopup() then
            break
        end
        -- Check if present is already spawned or ready to open
        smoothMoveTo(POSITIONS.PresentSpot + Vector3.new(0, 4, 0), { StopDistance = 10, Timeout = 12, Speed = 95 })
        local openRemote = getRemote("OpenIntroPresentRemote")
        if openRemote then
            local ok, res = invokeWithTimeout(openRemote, 6)
            if ok and res then
                task.wait(1.2)
                handleGiftsplosionRewardPopup()
                refreshBadgeOwnership(true)
                if Runtime.BadgeOwned then
                    return true
                end
            end
        end
        task.wait(0.8)
    end

    handleGiftsplosionRewardPopup()
    refreshBadgeOwnership(true)
    return Runtime.BadgeOwned
end

--------------------------------------------------------------------------------
-- 9. Native Dragon Adventures GUI (FredokaOne + Midnight Violet / Ice Theme)
--------------------------------------------------------------------------------
local function isUiRootAccessible(root)
    if typeof(root) ~= "Instance" then
        return false
    end
    local okTop = pcall(function()
        local _ = root:FindFirstChild("__DAUiProbe")
        local f = Instance.new("Folder")
        f.Name = "__DAUiProbe"
        f.Parent = root
        f:Destroy()
    end)
    if not okTop then
        return false
    end
    if GetIdentityFn and SetIdentityFn then
        local okOld, oldId = pcall(GetIdentityFn)
        if okOld then
            local okId2 = pcall(function()
                SetIdentityFn(2)
                local f = Instance.new("Folder")
                f.Name = "__DAUiId2Probe"
                f.Parent = root
                local _ = f.Name
                f:Destroy()
            end)
            pcall(SetIdentityFn, oldId)
            if not okId2 then
                return false
            end
        end
    end
    local done, okSpawn = false, false
    task.spawn(function()
        okSpawn = pcall(function()
            local f = Instance.new("Folder")
            f.Name = "__DAUiSpawnProbe"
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

local function resolveUiRoot()
    if type(gethui) == "function" then
        local okHui, hui = pcall(gethui)
        if okHui and isUiRootAccessible(hui) then
            return hui
        end
    end
    if isUiRootAccessible(CoreGui) then
        return CoreGui
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local function buildNativeGui()
    local uiRoot = resolveUiRoot()
    for _, container in ipairs({ uiRoot, LocalPlayer:FindFirstChild("PlayerGui") }) do
        if typeof(container) == "Instance" then
            safeCall(function()
                local old = container:FindFirstChild(GUI_NAME)
                if old then
                    old:Destroy()
                end
            end)
        end
    end

    local THEME = {
        Font = Enum.Font.FredokaOne,
        PanelBg = Color3.fromRGB(26, 12, 62),
        CardBg = Color3.fromRGB(39, 20, 84),
        CardAlt = Color3.fromRGB(48, 25, 102),
        StrokeOuter = Color3.fromRGB(95, 76, 168),
        StrokeAccent = Color3.fromRGB(44, 200, 255),
        HeaderGradTop = Color3.fromRGB(192, 192, 192),
        HeaderGradBot = Color3.fromRGB(231, 231, 231),
        HeaderStroke = Color3.fromRGB(13, 26, 107),
        TextPrimary = Color3.fromRGB(255, 255, 255),
        TextMuted = Color3.fromRGB(189, 178, 217),
        TextStroke = Color3.fromRGB(48, 31, 84),
        Gold = Color3.fromRGB(255, 171, 14),
        GoldBright = Color3.fromRGB(255, 214, 92),
        Emerald = Color3.fromRGB(34, 186, 98),
        EmeraldStroke = Color3.fromRGB(0, 93, 34),
        Crimson = Color3.fromRGB(214, 68, 92),
        Amber = Color3.fromRGB(245, 178, 42),
        GrayPill = Color3.fromRGB(76, 62, 118),
    }

    local gui = Instance.new("ScreenGui")
    gui.Name = GUI_NAME
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 50
    local parentOk = pcall(function()
        gui.Parent = uiRoot
    end)
    if not parentOk or not gui.Parent then
        gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end
    Runtime.ScreenGui = gui

    local uiScale = Instance.new("UIScale")
    uiScale.Parent = gui

    local function updateScale()
        local cam = Workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
        local minDim = math.min(vp.X, vp.Y)
        if minDim < 520 then
            uiScale.Scale = 0.78
        elseif minDim < 720 then
            uiScale.Scale = 0.88
        else
            uiScale.Scale = 1.0
        end
    end
    local camConn = nil
    local function bindCameraScale()
        if camConn then
            camConn:Disconnect()
            camConn = nil
        end
        updateScale()
        if Workspace.CurrentCamera then
            camConn = trackConn(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale))
        end
    end
    bindCameraScale()
    trackConn(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCameraScale))

    local EXPANDED_SIZE = UDim2.fromOffset(338, 438)
    local COLLAPSED_SIZE = UDim2.fromOffset(238, 38)

    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.AnchorPoint = Vector2.new(1, 0)
    mainFrame.Position = UDim2.new(
        Runtime.Settings.WindowPosXScale,
        Runtime.Settings.WindowPosXOffset,
        Runtime.Settings.WindowPosYScale,
        Runtime.Settings.WindowPosYOffset
    )
    mainFrame.Size = Runtime.Settings.Collapsed and COLLAPSED_SIZE or EXPANDED_SIZE
    mainFrame.BackgroundColor3 = THEME.PanelBg
    mainFrame.BackgroundTransparency = 0.06
    mainFrame.Active = true
    mainFrame.Parent = gui

    local mainCorner = Instance.new("UICorner")
    mainCorner.CornerRadius = UDim.new(0, 14)
    mainCorner.Parent = mainFrame

    local mainStroke = Instance.new("UIStroke")
    mainStroke.Color = THEME.StrokeAccent
    mainStroke.Thickness = 2
    mainStroke.Transparency = 0.25
    mainStroke.Parent = mainFrame

    local mainGrad = Instance.new("UIGradient")
    mainGrad.Rotation = 90
    mainGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(36, 17, 84)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 9, 48)),
    })
    mainGrad.Parent = mainFrame

    -- Native Dragon Adventures 9-slice inner sheen overlay
    local sliceOverlay = Instance.new("ImageLabel")
    sliceOverlay.Name = "NativeOverlay"
    sliceOverlay.BackgroundTransparency = 1
    sliceOverlay.Size = UDim2.fromScale(1, 1)
    sliceOverlay.Image = "rbxassetid://14826716009"
    sliceOverlay.ImageTransparency = 0.88
    sliceOverlay.ScaleType = Enum.ScaleType.Slice
    sliceOverlay.SliceCenter = Rect.new(259, 131, 259, 193)
    sliceOverlay.ZIndex = 1
    sliceOverlay.Parent = mainFrame

    -- Header Bar (Draggable + Collapse Pill)
    local header = Instance.new("Frame")
    header.Name = "Header"
    header.Size = UDim2.new(1, 0, 0, 38)
    header.BackgroundColor3 = THEME.CardBg
    header.BackgroundTransparency = 0.15
    header.Active = true
    header.ZIndex = 3
    header.Parent = mainFrame

    local headerCorner = Instance.new("UICorner")
    headerCorner.CornerRadius = UDim.new(0, 14)
    headerCorner.Parent = header

    local headerBanner = Instance.new("ImageLabel")
    headerBanner.BackgroundTransparency = 1
    headerBanner.Size = UDim2.fromScale(1, 1)
    headerBanner.Image = "rbxassetid://15555956874"
    headerBanner.ImageTransparency = 0.72
    headerBanner.ScaleType = Enum.ScaleType.Stretch
    headerBanner.ZIndex = 3
    headerBanner.Parent = header

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "TitleLabel"
    titleLabel.BackgroundTransparency = 1
    titleLabel.Position = UDim2.fromOffset(12, 2)
    titleLabel.Size = UDim2.new(1, -54, 0, 22)
    titleLabel.Font = THEME.Font
    titleLabel.Text = "GIFTSPLOSION UGC"
    titleLabel.TextColor3 = THEME.TextPrimary
    titleLabel.TextSize = 15
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.ZIndex = 4
    titleLabel.Parent = header

    local titleStroke = Instance.new("UIStroke")
    titleStroke.Color = THEME.HeaderStroke
    titleStroke.Thickness = 1.6
    titleStroke.Parent = titleLabel

    local pillStatusLabel = Instance.new("TextLabel")
    pillStatusLabel.Name = "PillStatus"
    pillStatusLabel.BackgroundTransparency = 1
    pillStatusLabel.Position = UDim2.fromOffset(12, 21)
    pillStatusLabel.Size = UDim2.new(1, -54, 0, 14)
    pillStatusLabel.Font = THEME.Font
    pillStatusLabel.Text = "YouTube: @FhriiXPloit"
    pillStatusLabel.TextColor3 = THEME.GoldBright
    pillStatusLabel.TextSize = 10
    pillStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
    pillStatusLabel.ZIndex = 4
    pillStatusLabel.Parent = header

    local collapseBtn = Instance.new("TextButton")
    collapseBtn.Name = "CollapseButton"
    collapseBtn.AnchorPoint = Vector2.new(1, 0.5)
    collapseBtn.Position = UDim2.new(1, -8, 0.5, 0)
    collapseBtn.Size = UDim2.fromOffset(26, 24)
    collapseBtn.BackgroundColor3 = THEME.CardAlt
    collapseBtn.Font = THEME.Font
    collapseBtn.Text = Runtime.Settings.Collapsed and "+" or "-"
    collapseBtn.TextColor3 = THEME.TextPrimary
    collapseBtn.TextSize = 16
    collapseBtn.ZIndex = 5
    collapseBtn.Parent = header

    local collapseCorner = Instance.new("UICorner")
    collapseCorner.CornerRadius = UDim.new(0, 8)
    collapseCorner.Parent = collapseBtn

    local collapseStroke = Instance.new("UIStroke")
    collapseStroke.Color = THEME.StrokeAccent
    collapseStroke.Thickness = 1.2
    collapseStroke.Parent = collapseBtn

    -- Drag support on header
    do
        local dragging = false
        local dragStart = Vector2.zero
        local startPos = mainFrame.Position

        trackConn(header.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPos = mainFrame.Position
            end
        end))

        trackConn(UserInputService.InputChanged:Connect(function(input)
            if not dragging then
                return
            end
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                local delta = input.Position - dragStart
                local sc = math.max(uiScale.Scale, 0.5)
                local nx = startPos.X.Offset + (delta.X / sc)
                local ny = startPos.Y.Offset + (delta.Y / sc)
                mainFrame.Position = UDim2.new(startPos.X.Scale, nx, startPos.Y.Scale, ny)
            end
        end))

        trackConn(UserInputService.InputEnded:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
                dragging = false
                Runtime.Settings.WindowPosXScale = mainFrame.Position.X.Scale
                Runtime.Settings.WindowPosXOffset = math.round(mainFrame.Position.X.Offset)
                Runtime.Settings.WindowPosYScale = mainFrame.Position.Y.Scale
                Runtime.Settings.WindowPosYOffset = math.round(mainFrame.Position.Y.Offset)
                saveSettings()
            end
        end))
    end

    -- Body Container
    local body = Instance.new("Frame")
    body.Name = "Body"
    body.BackgroundTransparency = 1
    body.Position = UDim2.fromOffset(10, 42)
    body.Size = UDim2.new(1, -20, 1, -50)
    body.Visible = not Runtime.Settings.Collapsed
    body.ZIndex = 3
    body.Parent = mainFrame

    local bodyLayout = Instance.new("UIListLayout")
    bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
    bodyLayout.Padding = UDim.new(0, 6)
    bodyLayout.Parent = body

    -- Reward & Progress Card
    local statusCard = Instance.new("Frame")
    statusCard.Name = "StatusCard"
    statusCard.LayoutOrder = 1
    statusCard.Size = UDim2.new(1, 0, 0, 74)
    statusCard.BackgroundColor3 = THEME.CardBg
    statusCard.ZIndex = 3
    statusCard.Parent = body

    local scCorner = Instance.new("UICorner")
    scCorner.CornerRadius = UDim.new(0, 10)
    scCorner.Parent = statusCard

    local scStroke = Instance.new("UIStroke")
    scStroke.Color = THEME.StrokeOuter
    scStroke.Thickness = 1.2
    scStroke.Parent = statusCard

    local rewardTargetLbl = Instance.new("TextLabel")
    rewardTargetLbl.BackgroundTransparency = 1
    rewardTargetLbl.Position = UDim2.fromOffset(10, 5)
    rewardTargetLbl.Size = UDim2.new(1, -76, 0, 16)
    rewardTargetLbl.Font = THEME.Font
    rewardTargetLbl.Text = "Target: Mereen Shoulder Plush"
    rewardTargetLbl.TextColor3 = THEME.GoldBright
    rewardTargetLbl.TextSize = 12
    rewardTargetLbl.TextXAlignment = Enum.TextXAlignment.Left
    rewardTargetLbl.ZIndex = 4
    rewardTargetLbl.Parent = statusCard

    local pctLbl = Instance.new("TextLabel")
    pctLbl.BackgroundTransparency = 1
    pctLbl.AnchorPoint = Vector2.new(1, 0)
    pctLbl.Position = UDim2.new(1, -10, 0, 5)
    pctLbl.Size = UDim2.fromOffset(60, 16)
    pctLbl.Font = THEME.Font
    pctLbl.Text = "0%"
    pctLbl.TextColor3 = THEME.StrokeAccent
    pctLbl.TextSize = 12
    pctLbl.TextXAlignment = Enum.TextXAlignment.Right
    pctLbl.ZIndex = 4
    pctLbl.Parent = statusCard

    local statusLineLbl = Instance.new("TextLabel")
    statusLineLbl.BackgroundTransparency = 1
    statusLineLbl.Position = UDim2.fromOffset(10, 22)
    statusLineLbl.Size = UDim2.new(1, -20, 0, 16)
    statusLineLbl.Font = THEME.Font
    statusLineLbl.Text = "Status: Initializing"
    statusLineLbl.TextColor3 = THEME.TextPrimary
    statusLineLbl.TextSize = 12
    statusLineLbl.TextXAlignment = Enum.TextXAlignment.Left
    statusLineLbl.TextTruncate = Enum.TextTruncate.AtEnd
    statusLineLbl.ZIndex = 4
    statusLineLbl.Parent = statusCard

    local detailLineLbl = Instance.new("TextLabel")
    detailLineLbl.BackgroundTransparency = 1
    detailLineLbl.Position = UDim2.fromOffset(10, 38)
    detailLineLbl.Size = UDim2.new(1, -20, 0, 14)
    detailLineLbl.Font = THEME.Font
    detailLineLbl.Text = "Inspecting player data..."
    detailLineLbl.TextColor3 = THEME.TextMuted
    detailLineLbl.TextSize = 10
    detailLineLbl.TextXAlignment = Enum.TextXAlignment.Left
    detailLineLbl.TextTruncate = Enum.TextTruncate.AtEnd
    detailLineLbl.ZIndex = 4
    detailLineLbl.Parent = statusCard

    local barBg = Instance.new("Frame")
    barBg.Position = UDim2.new(0, 10, 1, -14)
    barBg.Size = UDim2.new(1, -20, 0, 8)
    barBg.BackgroundColor3 = Color3.fromRGB(19, 8, 44)
    barBg.ZIndex = 4
    barBg.Parent = statusCard

    local barBgCorner = Instance.new("UICorner")
    barBgCorner.CornerRadius = UDim.new(1, 0)
    barBgCorner.Parent = barBg

    local barFill = Instance.new("Frame")
    barFill.Size = UDim2.fromScale(0, 1)
    barFill.BackgroundColor3 = THEME.Emerald
    barFill.ZIndex = 5
    barFill.Parent = barBg

    local barFillCorner = Instance.new("UICorner")
    barFillCorner.CornerRadius = UDim.new(1, 0)
    barFillCorner.Parent = barFill

    local barFillGrad = Instance.new("UIGradient")
    barFillGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, THEME.StrokeAccent),
        ColorSequenceKeypoint.new(1, THEME.Emerald),
    })
    barFillGrad.Parent = barFill

    -- Milestone Stepper Card (7 compact rows)
    local stepsCard = Instance.new("Frame")
    stepsCard.Name = "StepsCard"
    stepsCard.LayoutOrder = 2
    stepsCard.Size = UDim2.new(1, 0, 0, 148)
    stepsCard.BackgroundColor3 = THEME.CardBg
    stepsCard.ZIndex = 3
    stepsCard.Parent = body

    local stCorner = Instance.new("UICorner")
    stCorner.CornerRadius = UDim.new(0, 10)
    stCorner.Parent = stepsCard

    local stStroke = Instance.new("UIStroke")
    stStroke.Color = THEME.StrokeOuter
    stStroke.Thickness = 1.2
    stStroke.Parent = stepsCard

    local stPad = Instance.new("UIPadding")
    stPad.PaddingTop = UDim.new(0, 6)
    stPad.PaddingBottom = UDim.new(0, 6)
    stPad.PaddingLeft = UDim.new(0, 8)
    stPad.PaddingRight = UDim.new(0, 8)
    stPad.Parent = stepsCard

    local stLayout = Instance.new("UIListLayout")
    stLayout.SortOrder = Enum.SortOrder.LayoutOrder
    stLayout.Padding = UDim.new(0, 2)
    stLayout.Parent = stepsCard

    local stepRowRefs = {}
    local placeholderLabels = {
        { id = "World", label = "1. Enter Winter Wonderland" },
        { id = "Snowman", label = "2. Talk to Snowman" },
        { id = "DeliveryPresent", label = "3. Santa's Helper" },
        { id = "Bakery", label = "4. Gingerbread Baker" },
        { id = "Nutcracker", label = "5. Nutcracker Minigame" },
        { id = "Topper", label = "6. Place Tree Topper" },
        { id = "Present", label = "7. Claim Present & Badge" },
    }

    for idx, info in ipairs(placeholderLabels) do
        local row = Instance.new("Frame")
        row.Name = "Step_" .. info.id
        row.LayoutOrder = idx
        row.Size = UDim2.new(1, 0, 0, 17)
        row.BackgroundTransparency = 1
        row.ZIndex = 4
        row.Parent = stepsCard

        local lbl = Instance.new("TextLabel")
        lbl.BackgroundTransparency = 1
        lbl.Size = UDim2.new(1, -66, 1, 0)
        lbl.Font = THEME.Font
        lbl.Text = info.label
        lbl.TextColor3 = THEME.TextMuted
        lbl.TextSize = 11
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.ZIndex = 4
        lbl.Parent = row

        local pill = Instance.new("TextLabel")
        pill.AnchorPoint = Vector2.new(1, 0.5)
        pill.Position = UDim2.new(1, 0, 0.5, 0)
        pill.Size = UDim2.fromOffset(60, 16)
        pill.BackgroundColor3 = THEME.GrayPill
        pill.Font = THEME.Font
        pill.Text = "PENDING"
        pill.TextColor3 = THEME.TextPrimary
        pill.TextSize = 9
        pill.ZIndex = 4
        pill.Parent = row

        local pCorner = Instance.new("UICorner")
        pCorner.CornerRadius = UDim.new(0, 6)
        pCorner.Parent = pill

        stepRowRefs[info.id] = { Label = lbl, Pill = pill }
    end

    -- Controls Card (Toggles & Speed Selector)
    local ctrlCard = Instance.new("Frame")
    ctrlCard.Name = "ControlsCard"
    ctrlCard.LayoutOrder = 3
    ctrlCard.Size = UDim2.new(1, 0, 0, 108)
    ctrlCard.BackgroundColor3 = THEME.CardBg
    ctrlCard.ZIndex = 3
    ctrlCard.Parent = body

    local ccCorner = Instance.new("UICorner")
    ccCorner.CornerRadius = UDim.new(0, 10)
    ccCorner.Parent = ctrlCard

    local ccStroke = Instance.new("UIStroke")
    ccStroke.Color = THEME.StrokeOuter
    ccStroke.Thickness = 1.2
    ccStroke.Parent = ctrlCard

    local ccPad = Instance.new("UIPadding")
    ccPad.PaddingTop = UDim.new(0, 6)
    ccPad.PaddingBottom = UDim.new(0, 6)
    ccPad.PaddingLeft = UDim.new(0, 8)
    ccPad.PaddingRight = UDim.new(0, 8)
    ccPad.Parent = ctrlCard

    local ccLayout = Instance.new("UIListLayout")
    ccLayout.SortOrder = Enum.SortOrder.LayoutOrder
    ccLayout.Padding = UDim.new(0, 2)
    ccLayout.Parent = ctrlCard

    local function createToggle(order, labelText, settingKey)
        local row = Instance.new("Frame")
        row.LayoutOrder = order
        row.Size = UDim2.new(1, 0, 0, 20)
        row.BackgroundTransparency = 1
        row.ZIndex = 4
        row.Parent = ctrlCard

        local lbl = Instance.new("TextLabel")
        lbl.BackgroundTransparency = 1
        lbl.Size = UDim2.new(1, -56, 1, 0)
        lbl.Font = THEME.Font
        lbl.Text = labelText
        lbl.TextColor3 = THEME.TextPrimary
        lbl.TextSize = 11
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.ZIndex = 4
        lbl.Parent = row

        local btn = Instance.new("TextButton")
        btn.AnchorPoint = Vector2.new(1, 0.5)
        btn.Position = UDim2.new(1, 0, 0.5, 0)
        btn.Size = UDim2.fromOffset(48, 18)
        btn.Font = THEME.Font
        btn.TextSize = 10
        btn.TextColor3 = THEME.TextPrimary
        btn.ZIndex = 5
        btn.Parent = row

        local bc = Instance.new("UICorner")
        bc.CornerRadius = UDim.new(0, 7)
        bc.Parent = btn

        local function sync()
            local on = Runtime.Settings[settingKey] == true
            btn.BackgroundColor3 = on and THEME.Emerald or THEME.Crimson
            btn.Text = on and "ON" or "OFF"
        end
        sync()

        trackConn(btn.MouseButton1Click:Connect(function()
            Runtime.Settings[settingKey] = not (Runtime.Settings[settingKey] == true)
            sync()
            saveSettings()
        end))
    end

    createToggle(1, "Auto Giftsplosion Quest", "AutoEnabled")
    createToggle(2, "Auto Skip Cutscenes", "AutoSkipCutscenes")
    createToggle(3, "Auto Claim Minigame Rewards", "AutoClaimRewards")
    createToggle(4, "Auto Teleport to Winter World", "AutoWorldTeleport")

    -- Speed Selector Row
    local speedRow = Instance.new("Frame")
    speedRow.LayoutOrder = 5
    speedRow.Size = UDim2.new(1, 0, 0, 20)
    speedRow.BackgroundTransparency = 1
    speedRow.ZIndex = 4
    speedRow.Parent = ctrlCard

    local speedLbl = Instance.new("TextLabel")
    speedLbl.BackgroundTransparency = 1
    speedLbl.Size = UDim2.new(0.45, 0, 1, 0)
    speedLbl.Font = THEME.Font
    speedLbl.Text = "Flight Speed"
    speedLbl.TextColor3 = THEME.TextMuted
    speedLbl.TextSize = 11
    speedLbl.TextXAlignment = Enum.TextXAlignment.Left
    speedLbl.ZIndex = 4
    speedLbl.Parent = speedRow

    local speedBtns = {}
    for i, spd in ipairs(SPEED_PRESETS) do
        local b = Instance.new("TextButton")
        b.AnchorPoint = Vector2.new(1, 0.5)
        b.Position = UDim2.new(1, -((3 - i) * 48), 0.5, 0)
        b.Size = UDim2.fromOffset(44, 18)
        b.Font = THEME.Font
        b.Text = tostring(spd)
        b.TextColor3 = THEME.TextPrimary
        b.TextSize = 10
        b.ZIndex = 5
        b.Parent = speedRow

        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 6)
        c.Parent = b

        speedBtns[spd] = b
        trackConn(b.MouseButton1Click:Connect(function()
            Runtime.Settings.FlightSpeed = spd
            saveSettings()
            for s, btnRef in pairs(speedBtns) do
                btnRef.BackgroundColor3 = (s == spd) and THEME.StrokeAccent or THEME.CardAlt
            end
        end))
    end
    for s, btnRef in pairs(speedBtns) do
        btnRef.BackgroundColor3 = (s == Runtime.Settings.FlightSpeed) and THEME.StrokeAccent or THEME.CardAlt
    end

    -- Bottom Action Buttons (Native 3D Pill Style)
    local actionRow = Instance.new("Frame")
    actionRow.Name = "ActionRow"
    actionRow.LayoutOrder = 4
    actionRow.Size = UDim2.new(1, 0, 0, 32)
    actionRow.BackgroundTransparency = 1
    actionRow.ZIndex = 4
    actionRow.Parent = body

    local claimActionBtn = Instance.new("ImageButton")
    claimActionBtn.Name = "ClaimNowButton"
    claimActionBtn.Size = UDim2.new(0.62, -3, 1, 0)
    claimActionBtn.BackgroundTransparency = 1
    claimActionBtn.Image = "rbxassetid://15169825226"
    claimActionBtn.ImageColor3 = THEME.Emerald
    claimActionBtn.ScaleType = Enum.ScaleType.Slice
    claimActionBtn.SliceCenter = Rect.new(41, 26, 131, 26)
    claimActionBtn.ZIndex = 5
    claimActionBtn.Parent = actionRow

    local claimLbl = Instance.new("TextLabel")
    claimLbl.BackgroundTransparency = 1
    claimLbl.Size = UDim2.fromScale(1, 1)
    claimLbl.Font = THEME.Font
    claimLbl.Text = "CLAIM PRESENT NOW"
    claimLbl.TextColor3 = THEME.TextPrimary
    claimLbl.TextSize = 11
    claimLbl.ZIndex = 6
    claimLbl.Parent = claimActionBtn

    local claimLblStroke = Instance.new("UIStroke")
    claimLblStroke.Color = THEME.EmeraldStroke
    claimLblStroke.Thickness = 1.4
    claimLblStroke.Parent = claimLbl

    local verifyBadgeBtn = Instance.new("ImageButton")
    verifyBadgeBtn.Name = "VerifyBadgeButton"
    verifyBadgeBtn.AnchorPoint = Vector2.new(1, 0)
    verifyBadgeBtn.Position = UDim2.fromScale(1, 0)
    verifyBadgeBtn.Size = UDim2.new(0.38, -3, 1, 0)
    verifyBadgeBtn.BackgroundTransparency = 1
    verifyBadgeBtn.Image = "rbxassetid://15169825226"
    verifyBadgeBtn.ImageColor3 = THEME.Gold
    verifyBadgeBtn.ScaleType = Enum.ScaleType.Slice
    verifyBadgeBtn.SliceCenter = Rect.new(41, 26, 131, 26)
    verifyBadgeBtn.ZIndex = 5
    verifyBadgeBtn.Parent = actionRow

    local verifyLbl = Instance.new("TextLabel")
    verifyLbl.BackgroundTransparency = 1
    verifyLbl.Size = UDim2.fromScale(1, 1)
    verifyLbl.Font = THEME.Font
    verifyLbl.Text = "CHECK BADGE"
    verifyLbl.TextColor3 = THEME.TextPrimary
    verifyLbl.TextSize = 11
    verifyLbl.ZIndex = 6
    verifyLbl.Parent = verifyBadgeBtn

    local verifyLblStroke = Instance.new("UIStroke")
    verifyLblStroke.Color = THEME.HeaderStroke
    verifyLblStroke.Thickness = 1.4
    verifyLblStroke.Parent = verifyLbl

    -- Footer Credit
    local creditLbl = Instance.new("TextLabel")
    creditLbl.LayoutOrder = 5
    creditLbl.Size = UDim2.new(1, 0, 0, 14)
    creditLbl.BackgroundTransparency = 1
    creditLbl.Font = THEME.Font
    creditLbl.Text = "YouTube: @FhriiXPloit  |  Badge ID: " .. tostring(BADGE_ID)
    creditLbl.TextColor3 = THEME.TextMuted
    creditLbl.TextSize = 9
    creditLbl.ZIndex = 4
    creditLbl.Parent = body

    -- Collapse / Expand Logic
    local function applyCollapsedState()
        local c = Runtime.Settings.Collapsed == true
        body.Visible = not c
        collapseBtn.Text = c and "+" or "-"
        if c then
            pillStatusLabel.Text = Runtime.StatusText
        else
            pillStatusLabel.Text = "YouTube: @FhriiXPloit"
        end
        local targetSize = c and COLLAPSED_SIZE or EXPANDED_SIZE
        TweenService:Create(mainFrame, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = targetSize,
        }):Play()
    end

    trackConn(collapseBtn.MouseButton1Click:Connect(function()
        Runtime.Settings.Collapsed = not (Runtime.Settings.Collapsed == true)
        applyCollapsedState()
        saveSettings()
    end))

    trackConn(claimActionBtn.MouseButton1Click:Connect(function()
        if not Runtime.IsBusy then
            spawnTracked(function()
                Runtime.IsBusy = true
                stepClaimRodgerPresent()
                Runtime.IsBusy = false
            end)
        end
    end))

    local updateUiSnapshot = nil
    trackConn(verifyBadgeBtn.MouseButton1Click:Connect(function()
        spawnTracked(function()
            refreshBadgeOwnership(true)
            if updateUiSnapshot then
                safeCall(updateUiSnapshot, readProgressionSnapshot())
            end
        end)
    end))

    local function refreshStatusOnly()
        if not Runtime.Alive then
            return
        end
        statusLineLbl.Text = Runtime.StatusText
        detailLineLbl.Text = Runtime.DetailText
        if Runtime.Settings.Collapsed then
            pillStatusLabel.Text = Runtime.StatusText
        end
    end
    Runtime.RefreshStatus = refreshStatusOnly

    updateUiSnapshot = function(snap)
        if not Runtime.Alive then
            return
        end
        local pct = math.round(snap.Progress * 100)
        pctLbl.Text = pct .. "%"
        TweenService:Create(barFill, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = UDim2.fromScale(snap.Progress, 1),
        }):Play()

        statusLineLbl.Text = Runtime.StatusText
        detailLineLbl.Text = Runtime.DetailText

        if Runtime.Settings.Collapsed then
            pillStatusLabel.Text = ("%d%% | %s"):format(pct, Runtime.StatusText)
        else
            pillStatusLabel.Text = "YouTube: @FhriiXPloit"
        end

        for _, st in ipairs(snap.Steps) do
            local ref = stepRowRefs[st.id]
            if ref then
                if st.done then
                    ref.Label.TextColor3 = THEME.TextPrimary
                    ref.Pill.BackgroundColor3 = THEME.Emerald
                    ref.Pill.Text = "DONE"
                elseif st.id == snap.NextStep then
                    ref.Label.TextColor3 = THEME.GoldBright
                    ref.Pill.BackgroundColor3 = (st.id == "Present") and Color3.fromRGB(162, 68, 224) or THEME.Amber
                    ref.Pill.Text = (st.id == "Present") and "CLAIM" or "ACTIVE"
                else
                    ref.Label.TextColor3 = THEME.TextMuted
                    ref.Pill.BackgroundColor3 = THEME.GrayPill
                    ref.Pill.Text = "PENDING"
                end
            end
        end

        -- Modal occlusion guard: pass clicks through when game modal is visible
        local modalOpen = isAnyGameModalOpen()
        mainFrame.Active = not modalOpen
    end

    return updateUiSnapshot
end

--------------------------------------------------------------------------------
-- 10. Main Automation Loop & Watchdog
--------------------------------------------------------------------------------
local updateGui = buildNativeGui()

-- Fast Modal/Cutscene Supervisor + Live UI Refresh loop
spawnTracked(function()
    local lastUiSync = 0
    while Runtime.Alive do
        handleCutsceneSkip()
        handleMinigameRewardFrames()
        handleGiftsplosionRewardPopup()
        if updateGui and (os.clock() - lastUiSync) >= 1.0 then
            lastUiSync = os.clock()
            safeCall(updateGui, readProgressionSnapshot())
        end
        task.wait(0.35)
    end
end)

-- Respawn cleanup guard
trackConn(LocalPlayer.CharacterAdded:Connect(function()
    if Runtime.Alive then
        task.wait(0.5)
        restoreCharacterAndCamera()
    end
end))

-- Main State Machine Loop
spawnTracked(function()
    refreshBadgeOwnership(true)

    while Runtime.Alive do
        local snap = readProgressionSnapshot()
        if updateGui then
            safeCall(updateGui, snap)
        end

        if snap.BadgeOwned then
            setStatus("QUALIFYING BADGE EARNED!", "Mereen Shoulder Plush unlocked via Giftsplosion hub", "Present")
            if updateGui then
                safeCall(updateGui, snap)
            end
            task.wait(2.5)
            refreshBadgeOwnership(false)
            continue
        end

        if not snap.Available then
            setStatus("Giftsplosion Inactive", "GiftsplosionService.IsAvailable() == false", "World")
            task.wait(3)
            continue
        end

        if not Runtime.Settings.AutoEnabled then
            setStatus("Paused (Toggle OFF)", "Next step: " .. snap.NextStep, snap.NextStep)
            task.wait(0.6)
            continue
        end

        local function runStepSafely(stepId, stepFn)
            Runtime.IsBusy = true
            local ok, res, err = pcall(stepFn)
            if Runtime.ActivePinConn then
                safeCall(function()
                    Runtime.ActivePinConn:Disconnect()
                end)
                Runtime.ActivePinConn = nil
            end
            if not ok then
                stopDragonVelocity(getActiveDragon())
                setStatus("Recovering (" .. stepId .. ")", tostring(res):sub(1, 64), stepId)
                task.wait(1.5)
            elseif res == false and err then
                setStatus("Retrying (" .. stepId .. ")", tostring(err):sub(1, 64), stepId)
                task.wait(1.0)
            end
            Runtime.IsBusy = false
        end

        local nextStep = snap.NextStep
        if nextStep == "World" then
            if Runtime.Settings.AutoWorldTeleport then
                runStepSafely("World", stepEnterWinterWorld)
            else
                setStatus("Waiting for Winter World", "Enable Auto World Teleport or enter Christmas2026", "World")
                task.wait(1.5)
            end
        elseif nextStep == "Snowman" then
            runStepSafely("Snowman", stepTalkToSnowman)
        elseif nextStep == "DeliveryPresent" then
            runStepSafely("DeliveryPresent", function()
                return stepDeliveryPresent(function()
                    return readProgressionSnapshot().Steps[3].done
                end)
            end)
        elseif nextStep == "Bakery" then
            runStepSafely("Bakery", function()
                return stepBakery(function()
                    return readProgressionSnapshot().Steps[4].done
                end)
            end)
        elseif nextStep == "Nutcracker" then
            runStepSafely("Nutcracker", function()
                return stepNutcracker(function()
                    return readProgressionSnapshot().Steps[5].done
                end)
            end)
        elseif nextStep == "Topper" then
            runStepSafely("Topper", stepPlaceTreeTopper)
        elseif nextStep == "Present" then
            runStepSafely("Present", stepClaimRodgerPresent)
        else
            refreshBadgeOwnership(true)
            task.wait(1.5)
        end

        if updateGui then
            safeCall(updateGui, readProgressionSnapshot())
        end
        task.wait(0.6)
    end
end)
