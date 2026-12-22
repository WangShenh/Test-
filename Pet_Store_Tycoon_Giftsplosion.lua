--[[
    Pet Store Tycoon — Giftsplosion 2026 Free UGC Automation
    Qualifying Reward (Type B):
      Badge: "Arctic Fox's Little Helper" (3028724184702738)
      Avatar/UGC Item (via Giftsplosion 2026 Hub 10787667405): Sleepy Reindeer Pup
    Credit: @FhriiXPloit on YouTube
]]

local SCRIPT_ID = "PST_Giftsplosion_UGC_Hub"
local GUI_NAME = "PSTGiftsplosionUGCHub"
local SETTINGS_FILE = "pet_store_tycoon_giftsplosion_ugc_settings.json"
local LOADER_FILE = "pst_giftsplosion_ugc_loader.lua"
local TARGET_BADGE_ID = 3028724184702738

--==============================================================================
-- Services
--==============================================================================
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local BadgeService = game:GetService("BadgeService")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
    LocalPlayer = Players.LocalPlayer
end

--==============================================================================
-- Single-Instance Teardown (_G Registrar Pattern)
--==============================================================================
local function destroyPreviousInstance()
    local prev = _G[SCRIPT_ID]
    if type(prev) == "table" then
        prev.stopped = true
        prev.running = false
        prev.runToken = (prev.runToken or 0) + 1
        if type(prev.conns) == "table" then
            for _, conn in ipairs(prev.conns) do
                pcall(function() conn:Disconnect() end)
            end
        end
        if typeof(prev.gui) == "Instance" then
            pcall(function() prev.gui:Destroy() end)
        end
    end
end

destroyPreviousInstance()

local Session = {
    stopped = false,
    running = false,
    runToken = 0,
    travelBusy = false,
    doneVerifyCount = 0,
    conns = {},
    gui = nil,
    activeRoot = nil,
    startedAt = os.clock(),
    badgeOwned = false,
    badgeLastChecked = 0,
    badgeCheckInFlight = false,
    lastScoopAt = nil,
    lastFrostAt = nil,
    lastRideBeganAt = nil,
    failedScatter = {},
    lastProgressSig = "",
    lastProgressAt = os.clock(),
    statusText = "Ready — Click Start Auto UGC",
    subStatusText = "Badge 3028724184702738 (Sleepy Reindeer Pup)",
    countdownText = "",
    countdownFrac = 0,
    currentAction = "idle",
    workshopState = {},
    lastError = nil,
}

_G[SCRIPT_ID] = Session

local function trackConn(conn)
    if conn then
        table.insert(Session.conns, conn)
    end
    return conn
end

--==============================================================================
-- Safe Protected GUI Attachment (No Identity-2 fake probing)
--==============================================================================
local function destroyExistingByName(root, name)
    if typeof(root) == "Instance" then
        pcall(function()
            local old = root:FindFirstChild(name)
            if old then
                old:Destroy()
            end
        end)
    end
end

local function attachScreenGuiSafely(screenGui)
    if type(gethui) == "function" then
        local okHui, hui = pcall(gethui)
        if okHui and typeof(hui) == "Instance" then
            destroyExistingByName(hui, screenGui.Name)
            local okSet = pcall(function()
                screenGui.Parent = hui
            end)
            if okSet and screenGui.Parent == hui then
                return hui
            end
        end
    end

    local okCore, coreGui = pcall(game.GetService, game, "CoreGui")
    if okCore and typeof(coreGui) == "Instance" then
        destroyExistingByName(coreGui, screenGui.Name)
        local okSet = pcall(function()
            screenGui.Parent = coreGui
        end)
        if okSet and screenGui.Parent == coreGui then
            return coreGui
        end
    end

    local playerGui = LocalPlayer:WaitForChild("PlayerGui")
    destroyExistingByName(playerGui, screenGui.Name)
    screenGui.Parent = playerGui
    return playerGui
end

--==============================================================================
-- Settings Persistence & Auto-Save
--==============================================================================
local DEFAULT_SETTINGS = {
    autoFarm = false,
    autoTravel = true,
    autoReturnHome = false,
    minimized = false,
    timingBuffer = 0.35,
    posX = nil,
    posY = nil,
}

local Settings = {}
for k, v in pairs(DEFAULT_SETTINGS) do
    Settings[k] = v
end

local function loadSettings()
    if type(readfile) ~= "function" then
        return
    end
    local ok, raw = pcall(readfile, SETTINGS_FILE)
    if not ok or type(raw) ~= "string" or raw == "" then
        return
    end
    local okDec, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
    if okDec and type(decoded) == "table" then
        for k, defaultVal in pairs(DEFAULT_SETTINGS) do
            local val = decoded[k]
            if val ~= nil then
                if k == "posX" or k == "posY" then
                    if type(val) == "number" and val == val and math.abs(val) < 10000 then
                        Settings[k] = val
                    end
                elseif type(val) == type(defaultVal) then
                    Settings[k] = val
                end
            end
        end
        if type(Settings.timingBuffer) == "number" then
            Settings.timingBuffer = math.clamp(Settings.timingBuffer, 0.1, 2.0)
        else
            Settings.timingBuffer = DEFAULT_SETTINGS.timingBuffer
        end
    end
end

local function saveSettings()
    if type(writefile) ~= "function" then
        return false
    end
    local okEnc, encoded = pcall(HttpService.JSONEncode, HttpService, Settings)
    if not okEnc then
        return false
    end
    local okWrite = pcall(writefile, SETTINGS_FILE, encoded)
    return okWrite
end

Session.settings = Settings

loadSettings()
if type(isfile) == "function" and type(writefile) == "function" then
    local okEx, exists = pcall(isfile, SETTINGS_FILE)
    if okEx and not exists then
        saveSettings()
    end
elseif type(writefile) == "function" then
    saveSettings()
end

local function queueTeleportResume()
    local qFn = (type(queue_on_teleport) == "function" and queue_on_teleport)
        or (type(syn) == "table" and type(syn.queue_on_teleport) == "function" and syn.queue_on_teleport)
        or (type(queueonteleport) == "function" and queueonteleport)
    if not qFn then
        return false
    end

    local hasLoaderFile = false
    if type(isfile) == "function" then
        local ok1, ex1 = pcall(isfile, LOADER_FILE)
        local ok2, ex2 = pcall(isfile, "pet_store_tycoon_giftsplosion_ugc.lua")
        hasLoaderFile = (ok1 and ex1 == true) or (ok2 and ex2 == true)
    end

    local inlineSource = type(_G.PST_GIFTSPLOSION_SOURCE) == "string" and #_G.PST_GIFTSPLOSION_SOURCE > 100 and _G.PST_GIFTSPLOSION_SOURCE or nil
    local sourceUrl = type(_G.PST_GIFTSPLOSION_URL) == "string" and _G.PST_GIFTSPLOSION_URL:match("^https?://") and _G.PST_GIFTSPLOSION_URL or nil

    if not hasLoaderFile and not inlineSource and not sourceUrl then
        return false
    end

    local loaderCode
    if inlineSource then
        loaderCode = "repeat task.wait(0.25) until game:IsLoaded()\n" .. inlineSource
    elseif hasLoaderFile then
        loaderCode = string.format(
            [[
repeat task.wait(0.25) until game:IsLoaded()
local okRead, src = pcall(function()
    if type(readfile) == "function" then
        if type(isfile) == "function" and isfile(%q) then
            return readfile(%q)
        end
        return readfile(%q)
    end
    return nil
end)
if okRead and type(src) == "string" and #src > 100 then
    local fn = loadstring(src)
    if fn then fn() end
end
]],
            LOADER_FILE,
            LOADER_FILE,
            "pet_store_tycoon_giftsplosion_ugc.lua"
        )
    else
        loaderCode = string.format(
            [[
repeat task.wait(0.25) until game:IsLoaded()
local okGet, src = pcall(function() return game:HttpGet(%q) end)
if okGet and type(src) == "string" and #src > 100 then
    local fn = loadstring(src)
    if fn then fn() end
end
]],
            sourceUrl
        )
    end

    local okQ = pcall(qFn, loaderCode)
    return okQ
end

--==============================================================================
-- Game Modules & Config Accessors (Safe Defensive Loading)
--==============================================================================
local WinterConfig = nil
local ExperienceConfig = nil

local function loadGameModules()
    local modules = ReplicatedStorage:FindFirstChild("Modules") or ReplicatedStorage:WaitForChild("Modules", 8)
    if not modules then
        return
    end
    local wwMod = modules:FindFirstChild("WinterWorkshopConfig")
    if wwMod and wwMod:IsA("ModuleScript") then
        local ok, res = pcall(require, wwMod)
        if ok and type(res) == "table" then
            WinterConfig = res
        end
    end
    local expMod = modules:FindFirstChild("ExperienceConfig")
    if expMod and expMod:IsA("ModuleScript") then
        local ok, res = pcall(require, expMod)
        if ok and type(res) == "table" then
            ExperienceConfig = res
        end
    end
end

loadGameModules()

local function getBadgeId()
    if ExperienceConfig and tonumber(ExperienceConfig.WINTER_WORKSHOP_BADGE_ID) then
        local id = tonumber(ExperienceConfig.WINTER_WORKSHOP_BADGE_ID)
        if id and id > 0 then
            return id
        end
    end
    return TARGET_BADGE_ID
end

-- Verified fallback constants from WinterWorkshopConfig (PlaceVersion 3587)
local FALLBACK_SPOTS_V2 = {
    tagBoard = { x = -8.5, z = -8.5, yaw = 0 },
    counter = { x = -10, z = -40, yaw = -53 },
    bench = { x = -9, z = -20.5, yaw = -113 },
    den = { x = -26.5, z = -27.5 },
    tree = { x = -45.5, z = -53.5 },
    roadSleigh = { x = 33, z = -27, yaw = 0 },
    shelves = {
        { x = -26.5, z = -10.5, yaw = 180 },
        { x = -40.6, z = -13.4, yaw = 135 },
        { x = -43.5, z = -27.5, yaw = 90 },
        { x = -40.6, z = -41.6, yaw = 45 },
        { x = -26.5, z = -44.5, yaw = 0 },
    },
    scatter = {
        { x = -15.5, z = -19.5 },
        { x = -15.5, z = -35.5 },
        { x = -19, z = -38.5 },
        { x = -34, z = -38.5 },
        { x = -37.5, z = -20 },
        { x = -33, z = -16.8 },
    },
}

local FALLBACK_FOX_DOOR = { x = 5.5, z = -29.5 }
local FALLBACK_CALL_FOX = { x = 22.5, z = -27.5 }
local FALLBACK_FOX_GLOBE = {
    wish = 4,
    bank = { x = 12, z = -17 },
    frost = { x = 14, z = -55 },
    frostMin = 3,
    ice = { x = 67, z = -23 },
    iceMin = 2,
}
local FALLBACK_CHASE = {
    wish = 2,
    bank = { x = 64, z = -64 },
    bankFront = { x = 59.5, z = -64 },
}

local ROWS_V2_UI = {
    { step = 9, text = "Read the pets' letters", doneText = "The pets' wishes, chosen" },
    { step = 3, text = "Build and wrap the gifts" },
    { step = 5, text = "Open the big present" },
    { step = 7, text = "Make the fox a home", doneText = "A home for the Arctic Fox" },
    { step = 10, text = "Call the sleigh", doneText = "The sleigh is here" },
    { step = 4, text = "Load the Sleigh" },
    { step = 8, text = "Ready the reindeer team" },
}

local REASON_MESSAGES = {
    reach = "Too far from station — repositioning",
    closed = "Winter Workshop is currently closed",
    done = "Wish List already completed!",
    coop = "Solo stores only — leave co-op first",
    ["solo only"] = "Solo stores only — leave co-op first",
    ["crew present"] = "Solo stores only — remove co-op crew",
    tutorial = "Finish the starter tutorial first",
    loading = "Store is still loading...",
    ["on the way"] = "Teleporting to Workshop...",
    ["teleport pending"] = "Teleport already in progress...",
    ["no server"] = "Workshop server busy — retrying",
    ["teleport failed"] = "Teleport failed — retrying",
    busy = "Server busy — retrying",
    travel = "Transitioning places...",
    ["too fast"] = "Waiting for server pacing...",
    ["wrong shelf"] = "Wrong shelf — re-checking missing parts",
    ["hands full"] = "Arms full — loading sleigh",
    ["switch in flight"] = "Workshop switch in flight...",
    rebuilding = "Store rebuilding...",
    ["store reset"] = "Store resetting...",
    workshop = "Not inside Winter Workshop yet",
    ["no call"] = "Sleigh is already on its way",
    timeout = "RPC timed out — retrying",
    missing = "WinterWorkshop.Action remote missing",
    error = "Remote call error",
}

--==============================================================================
-- State Reader & Badge Verifier
--==============================================================================
local function getMode()
    local attrName = (WinterConfig and WinterConfig.MODE_ATTRIBUTE) or "WinterWorkshopMode"
    local m = ReplicatedStorage:GetAttribute(attrName)
    return (type(m) == "string") and m or "off"
end

local function isWorkshopOpen()
    local attrName = (WinterConfig and WinterConfig.OPEN_ATTRIBUTE) or "WinterWorkshopOpen"
    return LocalPlayer:GetAttribute(attrName) == true
end

local function readRawState()
    local attrName = (WinterConfig and WinterConfig.STATE_ATTRIBUTE) or "WinterWorkshop"
    local raw = LocalPlayer:GetAttribute(attrName)
    if type(raw) == "string" and raw ~= "" then
        local ok, dec = pcall(HttpService.JSONDecode, HttpService, raw)
        if ok and type(dec) == "table" then
            return dec
        end
    end
    return {}
end

local function readNormalizedState()
    local raw = readRawState()
    if WinterConfig and type(WinterConfig.normalize) == "function" then
        local ok, norm = pcall(WinterConfig.normalize, raw)
        if ok and type(norm) == "table" then
            return norm, raw
        end
    end
    return raw, raw
end

local function computeProgressSignature(norm)
    return table.concat({
        tostring(norm.step or 0),
        tostring(norm.letters or 0),
        tostring(norm.wishes or 0),
        tostring(norm.dressed or 0),
        tostring(norm.tag or ""),
        tostring(norm.carry or ""),
        tostring(norm.chase or 0),
        tostring(norm.denCare or 0),
        tostring(norm.denDone == true),
        tostring(norm.called == true),
        tostring(norm.loaded or 0),
        tostring(norm.holding or 0),
        tostring(norm.harnessed or 0),
        tostring(norm.lit == true),
        tostring(norm.revealed == true),
        tostring(norm.done == true),
    }, "|")
end

-- Forward declaration for UI refresh helper
local refreshUI = function() end

local function checkBadgeAsync(force)
    if Session.badgeCheckInFlight then
        return
    end
    local now = os.clock()
    if not force and (now - Session.badgeLastChecked) < 10 then
        return
    end
    Session.badgeCheckInFlight = true
    Session.badgeLastChecked = now
    task.spawn(function()
        local bId = getBadgeId()
        local ok, has = pcall(function()
            return BadgeService:UserHasBadgeAsync(LocalPlayer.UserId, bId)
        end)
        Session.badgeCheckInFlight = false
        if ok and has == true then
            Session.badgeOwned = true
            if not Session.running then
                Session.statusText = "COMPLETE — Badge Earned!"
                Session.subStatusText = "Claim Sleepy Reindeer Pup in Giftsplosion Hub"
            end
            refreshUI()
        end
    end)
end

--==============================================================================
-- Safe Timeout-Wrapped RPC Layer
--==============================================================================
local function getActionRemote()
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local ww = remotes and remotes:FindFirstChild("WinterWorkshop")
    local action = ww and ww:FindFirstChild("Action")
    if action and action:IsA("RemoteFunction") then
        return action
    end
    return nil
end

local function invokeAction(actionName, payload, timeoutSec)
    local remote = getActionRemote()
    if not remote then
        return false, "missing"
    end

    local limit = timeoutSec or 10
    local finished = false
    local okCall = false
    local serverOk = false
    local serverReason = nil

    task.spawn(function()
        local ok, res1, res2 = pcall(function()
            return remote:InvokeServer(actionName, payload)
        end)
        if not finished then
            finished = true
            okCall = ok
            serverOk = (ok and res1 == true)
            serverReason = ok and res2 or tostring(res1)
        end
    end)

    local deadline = os.clock() + limit
    while not finished and os.clock() < deadline and not Session.stopped do
        task.wait(0.05)
    end

    if not finished then
        finished = true
        return false, "timeout"
    end
    if not okCall then
        return false, "error"
    end
    return serverOk, serverReason
end

local function waitWithCountdown(totalSec, label, token)
    if totalSec <= 0 then
        return true
    end
    local startT = os.clock()
    local endT = startT + totalSec
    while os.clock() < endT do
        if Session.stopped or not Session.running or (token ~= nil and token ~= Session.runToken) then
            Session.countdownText = ""
            Session.countdownFrac = 0
            return false
        end
        local rem = math.max(0, endT - os.clock())
        Session.countdownText = string.format("%s %.1fs", label or "Waiting", rem)
        Session.countdownFrac = math.clamp((os.clock() - startT) / math.max(totalSec, 0.01), 0, 1)
        refreshUI()
        task.wait(math.min(0.2, rem))
    end
    Session.countdownText = ""
    Session.countdownFrac = 1
    refreshUI()
    return true
end

local function invokePaced(actionName, payload, earliestClock, maxRetries, label, token)
    if earliestClock then
        local rem = earliestClock - os.clock()
        if rem > 0 then
            if not waitWithCountdown(rem, label or ("Timing " .. actionName), token) then
                return false, "cancelled"
            end
        end
    end

    if Session.stopped or not Session.running or (token ~= nil and token ~= Session.runToken) then
        return false, "cancelled"
    end

    local retries = maxRetries or 8
    local ok, reason = invokeAction(actionName, payload)
    local attempt = 1
    while not ok and reason == "too fast" and attempt < retries and not Session.stopped and Session.running and (token == nil or token == Session.runToken) do
        attempt += 1
        Session.statusText = string.format("Pacing %s (%d/%d)...", actionName, attempt, retries)
        refreshUI()
        task.wait(0.45)
        if Session.stopped or not Session.running or (token ~= nil and token ~= Session.runToken) then
            return false, "cancelled"
        end
        ok, reason = invokeAction(actionName, payload)
    end
    return ok, reason
end

--==============================================================================
-- Spatial Navigation & Plot/Station Resolution
--==============================================================================
local function getMyPlot()
    local plots = Workspace:FindFirstChild("Plots")
    if not plots then
        return nil
    end
    for _, child in ipairs(plots:GetChildren()) do
        if child:GetAttribute("OwnerUserId") == LocalPlayer.UserId then
            return child
        end
    end
    return nil
end

local function getWorkshopSet()
    local plot = getMyPlot()
    return plot and plot:FindFirstChild("WinterWorkshopSet") or nil
end

local function getPointOfReferenceCFrame()
    local plot = getMyPlot()
    if not plot then
        return nil
    end
    local por = plot:FindFirstChild("PointOfReference")
    if por and por:IsA("BasePart") then
        return por.CFrame
    end
    return nil
end

local function getInstanceCFrame(inst)
    if not inst then
        return nil
    end
    if inst:IsA("BasePart") then
        return inst.CFrame
    elseif inst:IsA("Model") then
        local ok, cf = pcall(function() return inst:GetPivot() end)
        if ok and typeof(cf) == "CFrame" then
            return cf
        end
        if inst.PrimaryPart then
            return inst.PrimaryPart.CFrame
        end
    elseif inst:IsA("Attachment") then
        return inst.WorldCFrame
    end
    return nil
end

local function localSpotCFrame(spot)
    local porCf = getPointOfReferenceCFrame()
    if not porCf or type(spot) ~= "table" then
        return nil
    end
    local x = tonumber(spot.x) or 0
    local z = tonumber(spot.z) or 0
    local yaw = math.rad(tonumber(spot.yaw) or 0)
    return porCf * CFrame.new(x, 3, z) * CFrame.Angles(0, yaw, 0)
end

local function getFallbackSpot(stationName)
    local layout = (WinterConfig and WinterConfig.LAYOUT_V2 and WinterConfig.LAYOUT_V2.spots) or FALLBACK_SPOTS_V2
    local foxDoor = (WinterConfig and WinterConfig.FOX_DOOR) or FALLBACK_FOX_DOOR
    local callFox = (WinterConfig and WinterConfig.CALL_FOX) or FALLBACK_CALL_FOX
    local foxGlobe = (WinterConfig and WinterConfig.FOX_GLOBE) or FALLBACK_FOX_GLOBE
    local chase = (WinterConfig and WinterConfig.CHASE) or FALLBACK_CHASE

    if stationName == "FoxDoor" then return foxDoor end
    if stationName == "TagBoard" then return layout.tagBoard end
    if stationName == "BuildBench" then return layout.bench end
    if stationName == "WrapCounter" then return layout.counter end
    if stationName == "BoxStation" or stationName == "DenStation" then return layout.den end
    if stationName == "CallStation" then return callFox end
    if stationName == "TeamStation" or stationName == "Sleigh" then return layout.roadSleigh end
    if stationName == "SnowScoop" then return foxGlobe.bank end
    if stationName == "FrostPuddle" then return foxGlobe.frost end
    if stationName == "IceBank" then return foxGlobe.ice end
    if stationName == "Stolen" then return chase.bankFront or chase.bank end
    if stationName == "Mailbox" then
        return { x = 6.5, z = -34 }
    end

    local shelfNum = string.match(stationName, "^ToyShelf(%d+)$")
    if shelfNum then
        local idx = tonumber(shelfNum)
        if layout.shelves and layout.shelves[idx] then
            return layout.shelves[idx]
        end
    end

    local scatterNum = string.match(stationName, "^Scatter(%d+)$")
    if scatterNum then
        local idx = tonumber(scatterNum)
        if layout.scatter and layout.scatter[idx] then
            return layout.scatter[idx]
        end
    end
    return nil
end

local function resolveStationCFrame(stationName)
    local set = getWorkshopSet()
    local plot = getMyPlot()

    if stationName == "Sleigh" and plot then
        for _, sleigh in ipairs(CollectionService:GetTagged("WinterWorkshopSleigh")) do
            if sleigh:GetAttribute("Plot") == plot.Name and sleigh:GetAttribute("Flow") == "v2" then
                local cf = getInstanceCFrame(sleigh)
                if cf then
                    return cf
                end
            end
        end
    end

    -- Check Station attribute match inside WinterWorkshopSet or CollectionService tag
    local attrTarget = nil
    local lowerName = string.lower(stationName)
    if lowerName == "foxdoor" then attrTarget = "fox"
    elseif lowerName == "mailbox" then attrTarget = "mailbox"
    elseif lowerName == "tagboard" then attrTarget = "tagBoard"
    elseif lowerName == "buildbench" then attrTarget = "bench"
    elseif lowerName == "wrapcounter" then attrTarget = "counter"
    elseif lowerName == "boxstation" then attrTarget = "box"
    elseif lowerName == "denstation" then attrTarget = "den"
    elseif lowerName == "callstation" then attrTarget = "call"
    elseif lowerName == "teamstation" then attrTarget = "team"
    elseif lowerName == "snowscoop" then attrTarget = "snowScoop"
    elseif lowerName == "frostpuddle" then attrTarget = "frostPuddle"
    elseif lowerName == "icebank" then attrTarget = "iceBank"
    elseif lowerName == "stolen" then attrTarget = "stolen"
    end

    if set then
        local direct = set:FindFirstChild(stationName)
        if direct then
            local cf = getInstanceCFrame(direct)
            if cf then
                return cf
            end
        end
        if attrTarget then
            for _, child in ipairs(set:GetChildren()) do
                if child:GetAttribute("Station") == attrTarget then
                    local cf = getInstanceCFrame(child)
                    if cf then
                        return cf
                    end
                end
            end
        end
    end

    if attrTarget then
        for _, inst in ipairs(CollectionService:GetTagged("WinterWorkshopStation")) do
            if inst:GetAttribute("OwnerUserId") == LocalPlayer.UserId and inst:GetAttribute("Station") == attrTarget then
                local cf = getInstanceCFrame(inst)
                if cf then
                    return cf
                end
            end
        end
    end

    local spot = getFallbackSpot(stationName)
    if spot then
        return localSpotCFrame(spot)
    end
    return nil
end

Session.resolveStation = resolveStationCFrame

local function getCharacterParts()
    local char = LocalPlayer.Character
    if not char then
        return nil, nil
    end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hrp and hum and hum.Health > 0 then
        return hrp, hum
    end
    return nil, nil
end

local function moveNearCFrame(targetCf, standoff, forceMove)
    if not targetCf then
        return false
    end
    local hrp, hum = getCharacterParts()
    if not hrp or not hum then
        return false
    end

    -- Anti-seat guard
    if hum.Sit then
        hum.Sit = false
        task.wait(0.08)
    end

    local dist = (hrp.Position - targetCf.Position).Magnitude
    local offset = standoff or 3.5
    if not forceMove and dist <= 7.5 then
        -- Already inside server REACH tolerance (REACH = 12)
        return true
    end

    local lookDir = targetCf.LookVector
    local flatLook = Vector3.new(lookDir.X, 0, lookDir.Z)
    if flatLook.Magnitude < 0.05 then
        flatLook = Vector3.new(0, 0, 1)
    else
        flatLook = flatLook.Unit
    end

    local destPos = targetCf.Position + flatLook * offset
    -- Ground raycast from low ceiling band to prevent landing on roofs or tall shelves
    local baseY = math.min(targetCf.Position.Y, 6.0)
    local y = math.max(baseY, 3.0)
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances = { LocalPlayer.Character }
    rp.RespectCanCollide = true
    local hit = Workspace:Raycast(Vector3.new(destPos.X, baseY + 3.0, destPos.Z), Vector3.new(0, -18, 0), rp)
    if hit and hit.Position.Y <= 6.0 then
        y = hit.Position.Y + 3.0
    end
    destPos = Vector3.new(destPos.X, y, destPos.Z)

    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    hrp.CFrame = CFrame.lookAt(destPos, Vector3.new(targetCf.Position.X, destPos.Y, targetCf.Position.Z))
    task.wait(0.22)
    return true
end

local function moveNearStation(stationName, standoff, forceMove)
    local cf = resolveStationCFrame(stationName)
    if not cf then
        return false
    end
    return moveNearCFrame(cf, standoff, forceMove)
end

local function doStationAction(stationName, actionName, payload, standoff)
    local cf = resolveStationCFrame(stationName)
    if cf then
        moveNearCFrame(cf, standoff or 3.5, false)
    end
    local ok, reason = invokeAction(actionName, payload)
    if not ok and reason == "reach" then
        -- Force move closer to station center
        moveNearStation(stationName, 1.5, true)
        task.wait(0.15)
        ok, reason = invokeAction(actionName, payload)
        if not ok and reason == "reach" then
            -- Fallback opposite-side standoff
            local retryCf = resolveStationCFrame(stationName)
            if retryCf then
                moveNearCFrame(retryCf, -(standoff or 2.5), true)
                task.wait(0.15)
                ok, reason = invokeAction(actionName, payload)
            end
        end
    end
    return ok, reason
end

local function findNextScatterGift()
    local set = getWorkshopSet()
    local now = os.clock()
    if set then
        local scatter = set:FindFirstChild("Scatter")
        if scatter then
            local candidates = {}
            for _, child in ipairs(scatter:GetChildren()) do
                local idx = child:GetAttribute("Index")
                if type(idx) == "number" and (child:GetAttribute("Taken") ~= true) then
                    local failedAt = Session.failedScatter[idx]
                    if not failedAt or (now - failedAt) > 6 then
                        local cf = getInstanceCFrame(child)
                        if cf then
                            table.insert(candidates, { index = idx, cf = cf, inst = child })
                        end
                    end
                end
            end
            table.sort(candidates, function(a, b) return a.index < b.index end)
            if candidates[1] then
                return candidates[1].index, candidates[1].cf
            end
        end
    end

    -- Fallback: try indices 1..SCATTER_GIFTS with cached scatter coordinates
    local total = (WinterConfig and WinterConfig.SCATTER_GIFTS) or 6
    for i = 1, total do
        local failedAt = Session.failedScatter[i]
        if not failedAt or (now - failedAt) > 6 then
            local cf = resolveStationCFrame("Scatter" .. tostring(i))
            return i, cf
        end
    end
    return nil, nil
end

local function getMissingPartsList(norm)
    if WinterConfig and type(WinterConfig.missingParts) == "function" then
        local ok, list = pcall(WinterConfig.missingParts, norm)
        if ok and type(list) == "table" then
            return list
        end
    end
    return {}
end

local function getWishPaperColor(norm)
    if WinterConfig and type(WinterConfig.isFoxWish) == "function" and WinterConfig.isFoxWish(norm) then
        return "gold"
    end
    if WinterConfig and type(WinterConfig.wishesOf) == "function" then
        local ok, wishes = pcall(WinterConfig.wishesOf, norm)
        if ok and type(wishes) == "table" then
            local w = wishes[norm.tag or (norm.wishes or 0) + 1]
            if w and type(w.likes) == "string" and w.likes ~= "gold" then
                return w.likes
            end
        end
    end
    return "red"
end

--==============================================================================
-- Main State Machine Step Executor
--==============================================================================
local function waitForWorkshopOpen(timeoutSec)
    local deadline = os.clock() + (timeoutSec or 12)
    while os.clock() < deadline and not Session.stopped and Session.running do
        if isWorkshopOpen() and getWorkshopSet() then
            task.wait(0.35)
            return true
        end
        task.wait(0.25)
    end
    return isWorkshopOpen()
end

local function runOneStep(token)
    if Session.stopped or not Session.running or token ~= Session.runToken then
        return
    end
    local norm, raw = readNormalizedState()
    Session.workshopState = norm
    checkBadgeAsync(false)

    -- 1. Check completion
    if Session.badgeOwned or norm.done == true or raw.done == true then
        checkBadgeAsync(true)
        Session.currentAction = "done"
        Session.countdownText = ""
        Session.countdownFrac = 1
        Session.subStatusText = "Claim Sleepy Reindeer Pup in Giftsplosion Hub"

        if Session.badgeOwned then
            Session.statusText = "COMPLETE — Badge Earned!"
            refreshUI()
            if Settings.autoReturnHome and getMode() == "trip" then
                Session.statusText = "Returning to Giftsplosion Hub..."
                refreshUI()
                invokeAction("home", nil, 15)
            end
            Settings.autoFarm = false
            saveSettings()
            Session.running = false
            Session.runToken += 1
            return
        end

        Session.doneVerifyCount += 1
        if Session.doneVerifyCount >= 15 then
            Session.statusText = "Wish List Complete — Check Roblox Profile"
            Settings.autoFarm = false
            saveSettings()
            Session.running = false
            Session.runToken += 1
            refreshUI()
            return
        end
        Session.statusText = string.format("Wish List Complete — Verifying Badge (%d/15)...", Session.doneVerifyCount)
        refreshUI()
        task.wait(2.0)
        return
    end

    -- 2. Progress watchdog
    local sig = computeProgressSignature(norm)
    if sig ~= Session.lastProgressSig then
        Session.lastProgressSig = sig
        Session.lastProgressAt = os.clock()
    elseif (os.clock() - Session.lastProgressAt) > 55 then
        Session.lastProgressAt = os.clock()
        Session.failedScatter = {}
        Session.lastError = "Watchdog reset after 55s stall"
    end

    -- 3. Handle place mode & workshop opening
    local mode = getMode()
    if mode == "travel" then
        Session.currentAction = "travel"
        if not Settings.autoTravel then
            Session.statusText = "In Main Store — Enable Auto-Travel or click Enter"
            refreshUI()
            task.wait(1.0)
            return
        end
        local queued = queueTeleportResume()
        Session.statusText = "Traveling to Winter Workshop..."
        Session.subStatusText = queued
            and "Teleporting — auto-resume queued"
            or "Teleporting — re-run script in Workshop"
        refreshUI()
        local ok, reason = invokeAction("travel", "welcome", 20)
        if not ok then
            local msg = REASON_MESSAGES[tostring(reason or "")] or ("Travel failed: " .. tostring(reason))
            Session.statusText = msg
            Session.lastError = msg
            refreshUI()
            if reason == "tutorial" then
                Session.running = false
                Session.runToken += 1
                Settings.autoFarm = false
                saveSettings()
                return
            end
            task.wait(3.0)
        else
            Session.statusText = "Teleport initiated — waiting for sub-place..."
            refreshUI()
            task.wait(5.0)
        end
        return
    end

    if not isWorkshopOpen() then
        Session.currentAction = "start"
        if mode == "trip" then
            local waitEnd = os.clock() + 5
            while LocalPlayer:GetAttribute("WinterWorkshopTrip") == nil and os.clock() < waitEnd and Session.running and token == Session.runToken do
                Session.statusText = "Waiting for trip session data..."
                refreshUI()
                task.wait(0.3)
            end
            if token ~= Session.runToken then return end
            Session.statusText = "Opening Winter Workshop (trip)..."
            refreshUI()
            local ok, reason = invokeAction("start", "trip", 15)
            if ok then
                waitForWorkshopOpen(14)
            else
                Session.statusText = REASON_MESSAGES[tostring(reason or "")] or ("Start failed: " .. tostring(reason))
                refreshUI()
                task.wait(2.0)
            end
        elseif mode == "here" then
            Session.statusText = "Opening Winter Workshop..."
            refreshUI()
            local ok, reason = invokeAction("start", "welcome", 15)
            if ok then
                waitForWorkshopOpen(14)
            else
                Session.statusText = REASON_MESSAGES[tostring(reason or "")] or ("Start failed: " .. tostring(reason))
                refreshUI()
                task.wait(2.0)
            end
        else
            Session.statusText = "Workshop mode is '" .. tostring(mode) .. "' — waiting..."
            refreshUI()
            task.wait(2.0)
        end
        return
    end

    -- Wait for plot & WinterWorkshopSet
    if not getWorkshopSet() then
        Session.statusText = "Waiting for WinterWorkshopSet to load..."
        refreshUI()
        task.wait(0.5)
        return
    end

    -- 4. Post-harness sleigh ride completion
    local rideActive = (LocalPlayer:GetAttribute("WinterWorkshopRide") ~= nil)
    if norm.lit == true or rideActive then
        Session.currentAction = "rideDone"
        if not Session.lastRideBeganAt then
            Session.lastRideBeganAt = os.clock()
        end
        local rideMin = (WinterConfig and WinterConfig.RIDE_MIN) or 20
        local targetTime = Session.lastRideBeganAt + rideMin + 1.0
        Session.statusText = "Sleigh flight in progress..."
        Session.subStatusText = "Completing rideDone for Giftsplosion badge"
        refreshUI()
        local ok, reason = invokePaced("rideDone", 9, targetTime, 12, "Sleigh Ride", token)
        if ok then
            Session.statusText = "Ride complete! Verifying badge..."
            Session.lastRideBeganAt = nil
            checkBadgeAsync(true)
            task.wait(2.0)
        elseif reason ~= "cancelled" then
            Session.statusText = REASON_MESSAGES[tostring(reason or "")] or ("rideDone: " .. tostring(reason))
            task.wait(1.5)
        end
        return
    end

    -- 5. Resolve authoritative next action from WinterWorkshopConfig
    local action = nil
    local hint = ""
    if WinterConfig and type(WinterConfig.nextAction) == "function" then
        local ok, a, h = pcall(WinterConfig.nextAction, norm)
        if ok then
            action = a
            hint = tostring(h or "")
        end
    end
    Session.currentAction = tostring(action or "unknown")
    Session.subStatusText = hint ~= "" and hint or ("Step " .. tostring(norm.step or "?"))

    local buf = Settings.timingBuffer or 0.35

    if action == "meetFox" then
        Session.statusText = "Meeting the Arctic Fox..."
        refreshUI()
        local ok, reason = doStationAction("FoxDoor", "meetFox", nil, 4.0)
        if not ok then
            Session.statusText = REASON_MESSAGES[tostring(reason or "")] or ("meetFox: " .. tostring(reason))
        end
        task.wait(0.45)

    elseif action == "openLetter" or action == "readLetter" then
        local letterNum = (norm.letters or 0) + 1
        Session.statusText = string.format("Reading pet letter %d/3...", letterNum)
        refreshUI()
        local okOpen, reasonOpen = doStationAction("Mailbox", "openLetter", nil, 4.0)
        if not okOpen then
            Session.statusText = REASON_MESSAGES[tostring(reasonOpen or "")] or ("openLetter: " .. tostring(reasonOpen))
            task.wait(0.6)
            return
        end
        local minWait = (WinterConfig and WinterConfig.LETTER_READ_MIN) or 2.0
        local okRead, reasonRead = invokePaced("readLetter", 1, os.clock() + minWait + buf, 8, "Reading letter", token)
        if not okRead and reasonRead ~= "cancelled" then
            Session.statusText = REASON_MESSAGES[tostring(reasonRead or "")] or ("readLetter: " .. tostring(reasonRead))
            task.wait(0.6)
        end

    elseif action == "dress" then
        local dressIdx = (norm.dressed or 0) + 1
        local dressInfo = WinterConfig and WinterConfig.DRESS and WinterConfig.DRESS[dressIdx]
        local minWait = (dressInfo and dressInfo.min) or 2.0
        Session.statusText = string.format("Dressing big present (%d/3)...", dressIdx)
        refreshUI()
        local okBegin, reasonBegin = doStationAction("BoxStation", "dressBegin", nil, 4.5)
        if not okBegin then
            Session.statusText = REASON_MESSAGES[tostring(reasonBegin or "")] or ("dressBegin: " .. tostring(reasonBegin))
            task.wait(0.6)
            return
        end
        local okDone, reasonDone = invokePaced("dress", nil, os.clock() + minWait + buf, 8, "Dressing present", token)
        if not okDone and reasonDone ~= "cancelled" then
            Session.statusText = REASON_MESSAGES[tostring(reasonDone or "")] or ("dress: " .. tostring(reasonDone))
            task.wait(0.6)
        end

    elseif action == "foxWish" then
        Session.statusText = "Accepting the Arctic Fox's wish..."
        refreshUI()
        moveNearStation("TagBoard", 4.0, false)
        local ok, reason = invokePaced("foxWish", nil, nil, 8, nil, token)
        if not ok and reason ~= "cancelled" then
            Session.statusText = REASON_MESSAGES[tostring(reason or "")] or ("foxWish: " .. tostring(reason))
            task.wait(0.6)
        end

    elseif action == "takeTag" then
        Session.statusText = "Taking wish tag from board..."
        refreshUI()
        local ok, reason = doStationAction("TagBoard", "takeTag", nil, 4.0)
        if not ok then
            Session.statusText = REASON_MESSAGES[tostring(reason or "")] or ("takeTag: " .. tostring(reason))
            task.wait(0.6)
        end

    elseif action == "takePart" then
        local missing = getMissingPartsList(norm)
        local firstPart = missing[1]
        local partDef = firstPart and WinterConfig and WinterConfig.PARTS and WinterConfig.PARTS[firstPart]
        local shelfIdx = (partDef and partDef.shelf) or 1
        local chaseVal = (WinterConfig and type(WinterConfig.chaseOf) == "function") and WinterConfig.chaseOf(norm) or (norm.chase or 0)

        if chaseVal == 1 and norm.carry == "parts" then
            Session.statusText = "Triggering Arctic Fox chase..."
            refreshUI()
            local ok, reason = doStationAction("ToyShelf" .. tostring(shelfIdx), "foxSteal", nil, 4.0)
            if not ok then
                Session.statusText = REASON_MESSAGES[tostring(reason or "")] or ("foxSteal: " .. tostring(reason))
            end
            task.wait(0.6)
            return
        end

        Session.statusText = string.format("Collecting %s (Shelf %d)...", tostring(firstPart or "part"), shelfIdx)
        refreshUI()
        local ok, reason = doStationAction("ToyShelf" .. tostring(shelfIdx), "takePart", shelfIdx, 4.0)
        if not ok then
            Session.statusText = REASON_MESSAGES[tostring(reason or "")] or ("takePart: " .. tostring(reason))
            task.wait(0.6)
        end

    elseif action == "chase" then
        Session.statusText = "Recovering stolen parts from Arctic Fox..."
        refreshUI()
        local ok, reason = doStationAction("Stolen", "takeStolen", nil, 3.0)
        if not ok then
            -- Try bank coordinates if Stolen instance not yet placed
            local chaseCfg = (WinterConfig and WinterConfig.CHASE) or FALLBACK_CHASE
            local bankCf = localSpotCFrame(chaseCfg.bank)
            if bankCf then
                moveNearCFrame(bankCf, 3.0, true)
                ok, reason = invokeAction("takeStolen", nil)
            end
            if not ok then
                Session.statusText = REASON_MESSAGES[tostring(reason or "")] or ("takeStolen: " .. tostring(reason))
                task.wait(0.8)
            end
        end

    elseif action == "scoop" then
        Session.statusText = "Scooping snow from snowbank..."
        refreshUI()
        local ok, reason = doStationAction("SnowScoop", "scoopSnow", nil, 4.0)
        if ok then
            Session.lastScoopAt = os.clock()
        else
            Session.statusText = REASON_MESSAGES[tostring(reason or "")] or ("scoopSnow: " .. tostring(reason))
            task.wait(0.6)
        end

    elseif action == "frost" then
        local frostMin = (WinterConfig and WinterConfig.FOX_GLOBE and WinterConfig.FOX_GLOBE.frostMin) or 3
        local earliest = (Session.lastScoopAt or os.clock()) + frostMin + buf
        Session.statusText = "Getting frost dome at puddle..."
        refreshUI()
        moveNearStation("FrostPuddle", 4.0, false)
        local ok, reason = invokePaced("frostDome", nil, earliest, 8, "Frost Dome", token)
        if ok then
            Session.lastFrostAt = os.clock()
        elseif reason ~= "cancelled" then
            Session.statusText = REASON_MESSAGES[tostring(reason or "")] or ("frostDome: " .. tostring(reason))
            task.wait(0.6)
        end

    elseif action == "ice" then
        local iceMin = (WinterConfig and WinterConfig.FOX_GLOBE and WinterConfig.FOX_GLOBE.iceMin) or 2
        local earliest = (Session.lastFrostAt or os.clock()) + iceMin + buf
        Session.statusText = "Digging clear ice across the street..."
        refreshUI()
        moveNearStation("IceBank", 4.0, false)
        local ok, reason = invokePaced("digIce", nil, earliest, 8, "Digging Ice", token)
        if not ok and reason ~= "cancelled" then
            Session.statusText = REASON_MESSAGES[tostring(reason or "")] or ("digIce: " .. tostring(reason))
            task.wait(0.6)
        end

    elseif action == "build" then
        local minWait = (WinterConfig and WinterConfig.BUILD_MIN) or 2.0
        Session.statusText = "Building toy at workbench..."
        refreshUI()
        local okBegin, reasonBegin = doStationAction("BuildBench", "buildBegin", nil, 4.0)
        if not okBegin then
            Session.statusText = REASON_MESSAGES[tostring(reasonBegin or "")] or ("buildBegin: " .. tostring(reasonBegin))
            task.wait(0.6)
            return
        end
        local okDone, reasonDone = invokePaced("build", nil, os.clock() + minWait + buf, 8, "Building toy", token)
        if not okDone and reasonDone ~= "cancelled" then
            Session.statusText = REASON_MESSAGES[tostring(reasonDone or "")] or ("build: " .. tostring(reasonDone))
            task.wait(0.6)
        end

    elseif action == "wrap" then
        local minWait = (WinterConfig and WinterConfig.WRAP_MIN) or 2.5
        local paperId = getWishPaperColor(norm)
        Session.statusText = string.format("Wrapping gift (%s paper)...", paperId)
        refreshUI()
        local okBegin, reasonBegin = doStationAction("WrapCounter", "wrapBegin", nil, 4.0)
        if not okBegin then
            Session.statusText = REASON_MESSAGES[tostring(reasonBegin or "")] or ("wrapBegin: " .. tostring(reasonBegin))
            task.wait(0.6)
            return
        end
        local payload = { paper = paperId, bow = 3, stars = 3 }
        local okDone, reasonDone = invokePaced("wrap", payload, os.clock() + minWait + buf, 8, "Wrapping gift", token)
        if not okDone and reasonDone ~= "cancelled" then
            Session.statusText = REASON_MESSAGES[tostring(reasonDone or "")] or ("wrap: " .. tostring(reasonDone))
            task.wait(0.6)
        end

    elseif action == "placeGift" then
        Session.statusText = "Placing gift into big present..."
        refreshUI()
        local ok, reason = doStationAction("BoxStation", "placeGift", nil, 4.5)
        if not ok then
            Session.statusText = REASON_MESSAGES[tostring(reason or "")] or ("placeGift: " .. tostring(reason))
            task.wait(0.6)
        end

    elseif action == "unwrap" then
        local earlyMin = (WinterConfig and WinterConfig.REVEAL_EARLY_MIN) or 1.5
        Session.statusText = "Opening the big present..."
        refreshUI()
        local ok, reason = doStationAction("BoxStation", "unwrap", nil, 4.5)
        if not ok then
            Session.statusText = REASON_MESSAGES[tostring(reason or "")] or ("unwrap: " .. tostring(reason))
            task.wait(0.6)
            return
        end
        invokePaced("revealDone", nil, os.clock() + earlyMin + buf, 8, "Reveal cutscene", token)

    elseif action == "denCare" then
        local careIdx = math.min((norm.denCare or 0) + 1, 3)
        local beat = WinterConfig and WinterConfig.DEN_CARE and WinterConfig.DEN_CARE[careIdx]
        local minWait = (beat and beat.min) or 3.0
        Session.statusText = string.format("Caring for Arctic Fox (%d/3: %s)...", careIdx, (beat and beat.label) or "care")
        refreshUI()
        local okBegin, reasonBegin = doStationAction("DenStation", "denCareBegin", nil, 4.5)
        if not okBegin then
            Session.statusText = REASON_MESSAGES[tostring(reasonBegin or "")] or ("denCareBegin: " .. tostring(reasonBegin))
            task.wait(0.6)
            return
        end
        local okDone, reasonDone = invokePaced("denCare", nil, os.clock() + minWait + buf, 8, "Fox care", token)
        if not okDone and reasonDone ~= "cancelled" then
            Session.statusText = REASON_MESSAGES[tostring(reasonDone or "")] or ("denCare: " .. tostring(reasonDone))
            task.wait(0.6)
        end

    elseif action == "jingle" then
        local jingleMin = (WinterConfig and WinterConfig.JINGLE_MIN) or 30
        Session.statusText = "Calling sleigh with jingle bells..."
        refreshUI()
        local okBegin, reasonBegin = doStationAction("CallStation", "jingleBegin", nil, 4.0)
        if not okBegin then
            Session.statusText = REASON_MESSAGES[tostring(reasonBegin or "")] or ("jingleBegin: " .. tostring(reasonBegin))
            task.wait(0.6)
            return
        end
        local okDone, reasonDone = invokePaced("jingle", nil, os.clock() + jingleMin + buf, 10, "Jingle Bells", token)
        if not okDone and reasonDone ~= "cancelled" then
            Session.statusText = REASON_MESSAGES[tostring(reasonDone or "")] or ("jingle: " .. tostring(reasonDone))
            task.wait(0.8)
        end

    elseif action == "takeGift" then
        local idx, cf = findNextScatterGift()
        if not idx then
            Session.failedScatter = {}
            task.wait(0.4)
            return
        end
        Session.statusText = string.format("Picking up scatter gift #%d...", idx)
        refreshUI()
        if cf then
            moveNearCFrame(cf, 3.0, false)
        end
        local ok, reason = invokeAction("takeGift", idx)
        if not ok then
            if reason == "reach" and cf then
                moveNearCFrame(cf, 1.2, true)
                ok, reason = invokeAction("takeGift", idx)
            end
            if not ok then
                Session.failedScatter[idx] = os.clock()
                Session.statusText = REASON_MESSAGES[tostring(reason or "")] or ("takeGift: " .. tostring(reason))
                task.wait(0.25)
            end
        end

    elseif action == "loadSleigh" then
        Session.statusText = string.format("Loading gifts onto sleigh (%d/6)...", norm.loaded or 0)
        refreshUI()
        local ok, reason = doStationAction("Sleigh", "loadSleigh", nil, 5.0)
        if not ok then
            Session.statusText = REASON_MESSAGES[tostring(reason or "")] or ("loadSleigh: " .. tostring(reason))
            task.wait(0.6)
        end

    elseif action == "harness" then
        local teamSize = (WinterConfig and WinterConfig.TEAM_SIZE) or 4
        local harnessMin = (WinterConfig and WinterConfig.HARNESS_MIN) or 0.8
        local startPup = ((WinterConfig and type(WinterConfig.teamReady) == "function") and WinterConfig.teamReady(norm) or (norm.harnessed or 0)) + 1
        Session.statusText = string.format("Harnessing reindeer team (%d/%d)...", startPup - 1, teamSize)
        refreshUI()
        local okBegin, reasonBegin = doStationAction("TeamStation", "teamBegin", nil, 4.5)
        if not okBegin then
            Session.statusText = REASON_MESSAGES[tostring(reasonBegin or "")] or ("teamBegin: " .. tostring(reasonBegin))
            task.wait(0.6)
            return
        end
        local lastAt = os.clock()
        for pup = startPup, teamSize do
            if not Session.running or Session.stopped or token ~= Session.runToken then
                break
            end
            Session.statusText = string.format("Buckling reindeer pup %d/%d...", pup, teamSize)
            refreshUI()
            local okPup, reasonPup = invokePaced("harness", pup, lastAt + harnessMin + buf, 8, "Harness pup " .. pup, token)
            if not okPup then
                if reasonPup ~= "cancelled" then
                    Session.statusText = REASON_MESSAGES[tostring(reasonPup or "")] or ("harness: " .. tostring(reasonPup))
                end
                task.wait(0.6)
                break
            end
            lastAt = os.clock()
            if pup == teamSize then
                Session.lastRideBeganAt = os.clock()
            end
        end

    else
        Session.statusText = "Waiting for next state (" .. tostring(action) .. ")..."
        refreshUI()
        task.wait(0.8)
    end

    task.wait(0.18)
end

local function startAutomation()
    if Session.running or Session.stopped then
        return
    end
    Session.runToken += 1
    local myToken = Session.runToken
    Session.running = true
    Session.doneVerifyCount = 0
    Settings.autoFarm = true
    saveSettings()
    Session.lastProgressAt = os.clock()
    Session.lastError = nil
    refreshUI()

    task.spawn(function()
        while Session.running and not Session.stopped and myToken == Session.runToken do
            local ok, err = pcall(runOneStep, myToken)
            if not ok then
                Session.lastError = tostring(err)
                Session.statusText = "Step error — recovering..."
                warn("[PST Giftsplosion] Loop error: " .. tostring(err))
                refreshUI()
                task.wait(1.2)
            end
        end
        if myToken == Session.runToken then
            Session.countdownText = ""
            Session.countdownFrac = 0
            refreshUI()
        end
    end)
end

local function stopAutomation()
    Session.runToken += 1
    Session.running = false
    Settings.autoFarm = false
    saveSettings()
    Session.countdownText = ""
    Session.countdownFrac = 0
    Session.statusText = "Paused"
    refreshUI()
end

--==============================================================================
-- Game-Native GUI (Matched to Pet Store Tycoon UI3.Theme + WishList.Style)
--==============================================================================
local PALETTE = {
    ink = Color3.fromHex("222540"),
    paperTop = Color3.fromHex("FFFDF1"),
    paperBot = Color3.fromHex("FFEAC7"),
    paperEdge = Color3.fromHex("E7C697"),
    cocoa = Color3.fromHex("654132"),
    berryTop = Color3.fromHex("F05256"),
    berryBot = Color3.fromHex("B7203D"),
    goldTop = Color3.fromHex("FFD75E"),
    goldBot = Color3.fromHex("FFC531"),
    goldDeep = Color3.fromHex("E8A317"),
    greenTop = Color3.fromHex("5ECB67"),
    greenBot = Color3.fromHex("3FAC4A"),
    blueTop = Color3.fromHex("63ABFF"),
    blueBot = Color3.fromHex("3E8EF0"),
    redTop = Color3.fromHex("F0616A"),
    redBot = Color3.fromHex("DE3742"),
    frost = Color3.fromHex("68B7BC"),
    pineDone = Color3.fromHex("17634F"),
    doneFill = Color3.fromHex("D8F1DB"),
    activeFill = Color3.fromHex("D8F3ED"),
    idleFill = Color3.fromHex("F6F1E6"),
    wellFill = Color3.fromHex("E3E7F2"),
    muted = Color3.fromHex("8A8FA9"),
    white = Color3.fromHex("FFFFFF"),
}

local FONT_DISPLAY = Enum.Font.FredokaOne
local FONT_BODY = Enum.Font.Nunito

local screenGui = Instance.new("ScreenGui")
screenGui.Name = GUI_NAME
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.DisplayOrder = 100

Session.gui = screenGui
Session.activeRoot = attachScreenGuiSafely(screenGui)

local function addCorner(parent, radiusPx)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radiusPx)
    c.Parent = parent
    return c
end

local function addStroke(parent, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thickness
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

local function addGradient(parent, cTop, cBot, rot)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(cTop, cBot)
    g.Rotation = rot or 90
    g.Parent = parent
    return g
end

local function makeGradientButton(parent, text, cTop, cBot, size, pos, textColor, hasOutline)
    local holder = Instance.new("TextButton")
    holder.Text = ""
    holder.AutoButtonColor = false
    holder.BackgroundColor3 = cBot
    holder.Size = size
    holder.Position = pos
    holder.BorderSizePixel = 0
    holder.Parent = parent
    addCorner(holder, 11)
    addStroke(holder, PALETTE.ink, 2.5)

    local face = Instance.new("Frame")
    face.Name = "Face"
    face.BackgroundColor3 = PALETTE.white
    face.Size = UDim2.new(1, 0, 1, -4)
    face.Position = UDim2.new(0, 0, 0, 0)
    face.BorderSizePixel = 0
    face.Parent = holder
    addCorner(face, 9)
    addGradient(face, cTop, cBot, 90)

    local label = Instance.new("TextLabel")
    label.Name = "Label"
    label.BackgroundTransparency = 1
    label.Size = UDim2.new(1, -8, 1, 0)
    label.Position = UDim2.new(0, 4, 0, 0)
    label.Font = FONT_DISPLAY
    label.Text = text
    label.TextColor3 = textColor or PALETTE.white
    label.TextScaled = true
    label.Parent = face

    local tc = Instance.new("UITextSizeConstraint")
    tc.MaxTextSize = 15
    tc.MinTextSize = 9
    tc.Parent = label

    if hasOutline ~= false then
        local ts = Instance.new("UIStroke")
        ts.Color = PALETTE.ink
        ts.Thickness = 1.6
        ts.Parent = label
    end

    trackConn(holder.MouseButton1Down:Connect(function()
        TweenService:Create(face, TweenInfo.new(0.06), { Size = UDim2.new(1, 0, 1, -1), Position = UDim2.new(0, 0, 0, 2) }):Play()
    end))
    trackConn(holder.MouseButton1Up:Connect(function()
        TweenService:Create(face, TweenInfo.new(0.08), { Size = UDim2.new(1, 0, 1, -4), Position = UDim2.new(0, 0, 0, 0) }):Play()
    end))
    trackConn(holder.MouseLeave:Connect(function()
        TweenService:Create(face, TweenInfo.new(0.08), { Size = UDim2.new(1, 0, 1, -4), Position = UDim2.new(0, 0, 0, 0) }):Play()
    end))

    return holder, face, label
end

-- Main Window
local WINDOW_W = 324
local WINDOW_H_FULL = 436
local WINDOW_H_MIN = 48

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainWindow"
mainFrame.BackgroundColor3 = PALETTE.white
mainFrame.Size = UDim2.new(0, WINDOW_W, 0, Settings.minimized and WINDOW_H_MIN or WINDOW_H_FULL)
mainFrame.Position = UDim2.new(0, tonumber(Settings.posX) or 18, 0, tonumber(Settings.posY) or 58)
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Parent = screenGui
addCorner(mainFrame, 16)
addStroke(mainFrame, PALETTE.ink, 3.5)
addGradient(mainFrame, PALETTE.paperTop, PALETTE.paperBot, 90)

local uiScale = Instance.new("UIScale")
uiScale.Scale = 1
uiScale.Parent = mainFrame

local function updateResponsiveScale()
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    if vp.X <= 0 or vp.Y <= 0 then return end
    local maxScaleW = (vp.X - 24) / WINDOW_W
    local maxScaleH = (vp.Y - 108) / WINDOW_H_FULL
    local s = math.min(1.0, maxScaleW, maxScaleH)
    uiScale.Scale = math.clamp(s, 0.55, 1.0)

    -- Clamp window position inside safe viewport bounds (below topbar, above bottom edge)
    local curX = mainFrame.Position.X.Offset
    local curY = mainFrame.Position.Y.Offset
    local scaledW = WINDOW_W * uiScale.Scale
    local scaledH = (Settings.minimized and WINDOW_H_MIN or WINDOW_H_FULL) * uiScale.Scale
    local clampedX = math.clamp(curX, 8, math.max(8, vp.X - scaledW - 8))
    local clampedY = math.clamp(curY, 54, math.max(54, vp.Y - scaledH - 22))
    mainFrame.Position = UDim2.new(0, clampedX, 0, clampedY)
end

-- Header Ribbon (Berry Crimson + Gold Strip matching Stationery)
local header = Instance.new("Frame")
header.Name = "HeaderRibbon"
header.BackgroundColor3 = PALETTE.white
header.Size = UDim2.new(1, 0, 0, 44)
header.BorderSizePixel = 0
header.Parent = mainFrame
addGradient(header, PALETTE.berryTop, PALETTE.berryBot, 90)

local goldStrip = Instance.new("Frame")
goldStrip.Name = "GoldStrip"
goldStrip.BackgroundColor3 = PALETTE.goldBot
goldStrip.Size = UDim2.new(1, 0, 0, 4)
goldStrip.Position = UDim2.new(0, 0, 1, -4)
goldStrip.BorderSizePixel = 0
goldStrip.Parent = header

local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.BackgroundTransparency = 1
titleLabel.Position = UDim2.new(0, 11, 0, 2)
titleLabel.Size = UDim2.new(1, -84, 0, 22)
titleLabel.Font = FONT_DISPLAY
titleLabel.Text = "Giftsplosion UGC"
titleLabel.TextColor3 = PALETTE.white
titleLabel.TextSize = 18
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = header
local titleStroke = Instance.new("UIStroke")
titleStroke.Color = PALETTE.ink
titleStroke.Thickness = 2
titleStroke.Parent = titleLabel

local subtitleLabel = Instance.new("TextLabel")
subtitleLabel.Name = "Subtitle"
subtitleLabel.BackgroundTransparency = 1
subtitleLabel.Position = UDim2.new(0, 11, 0, 23)
subtitleLabel.Size = UDim2.new(1, -84, 0, 15)
subtitleLabel.Font = FONT_BODY
subtitleLabel.Text = "Pet Store Tycoon  •  Sleepy Reindeer Pup"
subtitleLabel.TextColor3 = Color3.fromHex("FFF4D4")
subtitleLabel.TextSize = 10
subtitleLabel.FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Bold)
subtitleLabel.TextXAlignment = Enum.TextXAlignment.Left
subtitleLabel.Parent = header

local minBtn, _, minLbl = makeGradientButton(
    header,
    Settings.minimized and "+" or "-",
    PALETTE.goldTop,
    PALETTE.goldBot,
    UDim2.new(0, 28, 0, 26),
    UDim2.new(1, -66, 0, 7),
    PALETTE.ink,
    false
)

local closeBtn = makeGradientButton(
    header,
    "X",
    PALETTE.redTop,
    PALETTE.redBot,
    UDim2.new(0, 28, 0, 26),
    UDim2.new(1, -34, 0, 7),
    PALETTE.white,
    true
)

-- Dragging support (Desktop + Multi-Touch safe Mobile)
do
    local dragging = false
    local dragInput = nil
    local dragStart = nil
    local startPos = nil

    trackConn(header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragInput = input
            dragStart = input.Position
            startPos = mainFrame.Position
        end
    end))

    trackConn(UserInputService.InputChanged:Connect(function(input)
        if not dragging or not dragStart or not startPos then
            return
        end
        local isSameTouch = (input.UserInputType == Enum.UserInputType.Touch and input == dragInput)
        local isMouseMove = (input.UserInputType == Enum.UserInputType.MouseMovement and dragInput and dragInput.UserInputType == Enum.UserInputType.MouseButton1)
        if isSameTouch or isMouseMove then
            local delta = input.Position - dragStart
            mainFrame.Position = UDim2.new(0, startPos.X.Offset + delta.X, 0, startPos.Y.Offset + delta.Y)
        end
    end))

    trackConn(UserInputService.InputEnded:Connect(function(input)
        if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseButton1 and dragInput and dragInput.UserInputType == Enum.UserInputType.MouseButton1) then
            dragging = false
            dragInput = nil
            updateResponsiveScale()
            Settings.posX = mainFrame.Position.X.Offset
            Settings.posY = mainFrame.Position.Y.Offset
            saveSettings()
        end
    end))
end

-- Content Body
local body = Instance.new("Frame")
body.Name = "Body"
body.BackgroundTransparency = 1
body.Position = UDim2.new(0, 10, 0, 50)
body.Size = UDim2.new(1, -20, 1, -56)
body.Visible = not Settings.minimized
body.Parent = mainFrame

-- Status Card
local statusCard = Instance.new("Frame")
statusCard.Name = "StatusCard"
statusCard.BackgroundColor3 = PALETTE.white
statusCard.Size = UDim2.new(1, 0, 0, 58)
statusCard.BorderSizePixel = 0
statusCard.Parent = body
addCorner(statusCard, 10)
addStroke(statusCard, PALETTE.paperEdge, 1.8)

local statusLbl = Instance.new("TextLabel")
statusLbl.Name = "StatusText"
statusLbl.BackgroundTransparency = 1
statusLbl.Position = UDim2.new(0, 8, 0, 4)
statusLbl.Size = UDim2.new(1, -16, 0, 17)
statusLbl.FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold)
statusLbl.Text = Session.statusText
statusLbl.TextColor3 = PALETTE.ink
statusLbl.TextSize = 12
statusLbl.TextTruncate = Enum.TextTruncate.AtEnd
statusLbl.TextXAlignment = Enum.TextXAlignment.Left
statusLbl.Parent = statusCard

local subStatusLbl = Instance.new("TextLabel")
subStatusLbl.Name = "SubStatusText"
subStatusLbl.BackgroundTransparency = 1
subStatusLbl.Position = UDim2.new(0, 8, 0, 21)
subStatusLbl.Size = UDim2.new(1, -16, 0, 14)
subStatusLbl.FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.SemiBold)
subStatusLbl.Text = Session.subStatusText
subStatusLbl.TextColor3 = PALETTE.cocoa
subStatusLbl.TextSize = 10
subStatusLbl.TextTruncate = Enum.TextTruncate.AtEnd
subStatusLbl.TextXAlignment = Enum.TextXAlignment.Left
subStatusLbl.Parent = statusCard

local progWell = Instance.new("Frame")
progWell.Name = "ProgressWell"
progWell.BackgroundColor3 = PALETTE.wellFill
progWell.Position = UDim2.new(0, 8, 0, 38)
progWell.Size = UDim2.new(1, -16, 0, 13)
progWell.BorderSizePixel = 0
progWell.ClipsDescendants = true
progWell.Parent = statusCard
addCorner(progWell, 7)
addStroke(progWell, PALETTE.paperEdge, 1.2)

local progFill = Instance.new("Frame")
progFill.Name = "Fill"
progFill.BackgroundColor3 = PALETTE.white
progFill.Size = UDim2.new(0, 0, 1, 0)
progFill.BorderSizePixel = 0
progFill.Parent = progWell
addCorner(progFill, 7)
addGradient(progFill, PALETTE.goldTop, PALETTE.greenTop, 0)

local progText = Instance.new("TextLabel")
progText.Name = "ProgressLabel"
progText.BackgroundTransparency = 1
progText.Size = UDim2.new(1, 0, 1, 0)
progText.FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold)
progText.Text = ""
progText.TextColor3 = PALETTE.ink
progText.TextSize = 10
progText.ZIndex = 3
progText.Parent = progWell

-- Wish List Rows (Exact match to WinterWorkshopConfig.ROWS_V2)
local listHeader = Instance.new("TextLabel")
listHeader.BackgroundTransparency = 1
listHeader.Position = UDim2.new(0, 2, 0, 63)
listHeader.Size = UDim2.new(1, -4, 0, 14)
listHeader.Font = FONT_DISPLAY
listHeader.Text = "WISH LIST PROGRESS (EVENT V2)"
listHeader.TextColor3 = PALETTE.cocoa
listHeader.TextSize = 11
listHeader.TextXAlignment = Enum.TextXAlignment.Left
listHeader.Parent = body

local listFrame = Instance.new("Frame")
listFrame.Name = "WishListRows"
listFrame.BackgroundTransparency = 1
listFrame.Position = UDim2.new(0, 0, 0, 79)
listFrame.Size = UDim2.new(1, 0, 0, 180)
listFrame.Parent = body

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 3)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = listFrame

local rowWidgets = {}
for idx, def in ipairs(ROWS_V2_UI) do
    local row = Instance.new("Frame")
    row.Name = "Row_" .. tostring(idx)
    row.LayoutOrder = idx
    row.BackgroundColor3 = PALETTE.idleFill
    row.Size = UDim2.new(1, 0, 0, 23)
    row.BorderSizePixel = 0
    row.Parent = listFrame
    addCorner(row, 7)
    local st = addStroke(row, PALETTE.paperEdge, 1.3)

    local iconCircle = Instance.new("Frame")
    iconCircle.Name = "IconCircle"
    iconCircle.BackgroundColor3 = PALETTE.white
    iconCircle.Position = UDim2.new(0, 5, 0.5, -8)
    iconCircle.Size = UDim2.new(0, 16, 0, 16)
    iconCircle.BorderSizePixel = 0
    iconCircle.Parent = row
    addCorner(iconCircle, 8)
    local iconStroke = addStroke(iconCircle, PALETTE.paperEdge, 1.2)

    local badgeIcon = Instance.new("TextLabel")
    badgeIcon.BackgroundTransparency = 1
    badgeIcon.Size = UDim2.new(1, 0, 1, 0)
    badgeIcon.Font = FONT_DISPLAY
    badgeIcon.Text = ""
    badgeIcon.TextColor3 = PALETTE.white
    badgeIcon.TextSize = 11
    badgeIcon.Parent = iconCircle

    local textLbl = Instance.new("TextLabel")
    textLbl.BackgroundTransparency = 1
    textLbl.Position = UDim2.new(0, 26, 0, 0)
    textLbl.Size = UDim2.new(1, -68, 1, 0)
    textLbl.FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Bold)
    textLbl.Text = def.text
    textLbl.TextColor3 = PALETTE.ink
    textLbl.TextSize = 11
    textLbl.TextTruncate = Enum.TextTruncate.AtEnd
    textLbl.TextXAlignment = Enum.TextXAlignment.Left
    textLbl.Parent = row

    local countPill = Instance.new("Frame")
    countPill.Name = "CountPill"
    countPill.BackgroundColor3 = Color3.fromHex("FFF0C8")
    countPill.Position = UDim2.new(1, -38, 0.5, -8)
    countPill.Size = UDim2.new(0, 33, 0, 16)
    countPill.BorderSizePixel = 0
    countPill.Visible = false
    countPill.Parent = row
    addCorner(countPill, 8)

    local countLbl = Instance.new("TextLabel")
    countLbl.BackgroundTransparency = 1
    countLbl.Size = UDim2.new(1, 0, 1, 0)
    countLbl.FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold)
    countLbl.Text = ""
    countLbl.TextColor3 = PALETTE.cocoa
    countLbl.TextSize = 10
    countLbl.Parent = countPill

    rowWidgets[idx] = {
        frame = row,
        stroke = st,
        iconCircle = iconCircle,
        iconStroke = iconStroke,
        icon = badgeIcon,
        text = textLbl,
        countPill = countPill,
        count = countLbl,
        def = def,
    }
end

-- Controls
local startBtn, startFace, startLbl = makeGradientButton(
    body,
    "Start Auto UGC",
    PALETTE.greenTop,
    PALETTE.greenBot,
    UDim2.new(0.60, -3, 0, 34),
    UDim2.new(0, 0, 0, 265),
    PALETTE.white,
    true
)

local travelBtn, travelFace, travelLbl = makeGradientButton(
    body,
    "Enter Shop",
    PALETTE.blueTop,
    PALETTE.blueBot,
    UDim2.new(0.40, -3, 0, 34),
    UDim2.new(0.60, 3, 0, 265),
    PALETTE.white,
    true
)

-- Toggle Pills
local autoTravelBtn, autoTravelFace, autoTravelLbl = makeGradientButton(
    body,
    "Auto-Travel: ON",
    PALETTE.frost,
    PALETTE.blueBot,
    UDim2.new(0.50, -3, 0, 28),
    UDim2.new(0, 0, 0, 306),
    PALETTE.white,
    true
)

local autoReturnBtn, autoReturnFace, autoReturnLbl = makeGradientButton(
    body,
    "Auto-Return: OFF",
    PALETTE.muted,
    Color3.fromHex("6A7096"),
    UDim2.new(0.50, -3, 0, 28),
    UDim2.new(0.50, 3, 0, 306),
    PALETTE.white,
    true
)

-- Reward Verification Chip
local rewardChip = Instance.new("Frame")
rewardChip.BackgroundColor3 = PALETTE.idleFill
rewardChip.Position = UDim2.new(0, 0, 0, 340)
rewardChip.Size = UDim2.new(1, 0, 0, 20)
rewardChip.BorderSizePixel = 0
rewardChip.Parent = body
addCorner(rewardChip, 6)
addStroke(rewardChip, PALETTE.paperEdge, 1.2)

local rewardChipLbl = Instance.new("TextLabel")
rewardChipLbl.BackgroundTransparency = 1
rewardChipLbl.Size = UDim2.new(1, -10, 1, 0)
rewardChipLbl.Position = UDim2.new(0, 5, 0, 0)
rewardChipLbl.FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Bold)
rewardChipLbl.Text = "Reward Badge: Not Owned Yet  •  Mode: ?"
rewardChipLbl.TextColor3 = PALETTE.cocoa
rewardChipLbl.TextSize = 10
rewardChipLbl.Parent = rewardChip

-- Credit Footer
local creditLbl = Instance.new("TextLabel")
creditLbl.Name = "CreditFooter"
creditLbl.BackgroundTransparency = 1
creditLbl.Position = UDim2.new(0, 0, 0, 364)
creditLbl.Size = UDim2.new(1, 0, 0, 15)
creditLbl.FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold)
creditLbl.Text = "YouTube: @FhriiXPloit  •  Auto-Save Enabled"
creditLbl.TextColor3 = PALETTE.cocoa
creditLbl.TextSize = 10
creditLbl.Parent = body

--==============================================================================
-- Dynamic UI Refresh
--==============================================================================
local function setButtonColors(face, btn, cTop, cBot)
    btn.BackgroundColor3 = cBot
    local g = face:FindFirstChildOfClass("UIGradient")
    if g then
        g.Color = ColorSequence.new(cTop, cBot)
    end
end

refreshUI = function()
    if Session.stopped or not screenGui.Parent then
        return
    end
    local norm = readNormalizedState()
    Session.workshopState = norm
    local mode = getMode()
    local open = isWorkshopOpen()

    statusLbl.Text = Session.statusText
    subStatusLbl.Text = Session.subStatusText

    if Session.running then
        startLbl.Text = "Stop Auto UGC"
        setButtonColors(startFace, startBtn, PALETTE.redTop, PALETTE.redBot)
    else
        startLbl.Text = Session.badgeOwned and "Badge Earned!" or "Start Auto UGC"
        setButtonColors(startFace, startBtn, PALETTE.greenTop, PALETTE.greenBot)
    end

    local travelOutline = travelLbl:FindFirstChildOfClass("UIStroke")
    if mode == "trip" and (Session.badgeOwned or norm.done == true) then
        travelLbl.Text = "Go Home"
        setButtonColors(travelFace, travelBtn, PALETTE.goldTop, PALETTE.goldBot)
        travelLbl.TextColor3 = PALETTE.ink
        if travelOutline then travelOutline.Enabled = false end
    elseif mode == "travel" then
        travelLbl.Text = "Enter Shop"
        setButtonColors(travelFace, travelBtn, PALETTE.blueTop, PALETTE.blueBot)
        travelLbl.TextColor3 = PALETTE.white
        if travelOutline then travelOutline.Enabled = true end
    elseif not open then
        travelLbl.Text = "Open Shop"
        setButtonColors(travelFace, travelBtn, PALETTE.blueTop, PALETTE.blueBot)
        travelLbl.TextColor3 = PALETTE.white
        if travelOutline then travelOutline.Enabled = true end
    else
        travelLbl.Text = "In Workshop"
        setButtonColors(travelFace, travelBtn, PALETTE.frost, PALETTE.blueBot)
        travelLbl.TextColor3 = PALETTE.white
        if travelOutline then travelOutline.Enabled = true end
    end

    autoTravelLbl.Text = Settings.autoTravel and "Auto-Travel: ON" or "Auto-Travel: OFF"
    if Settings.autoTravel then
        setButtonColors(autoTravelFace, autoTravelBtn, PALETTE.frost, PALETTE.blueBot)
    else
        setButtonColors(autoTravelFace, autoTravelBtn, PALETTE.muted, Color3.fromHex("6A7096"))
    end

    autoReturnLbl.Text = Settings.autoReturnHome and "Auto-Return: ON" or "Auto-Return: OFF"
    if Settings.autoReturnHome then
        setButtonColors(autoReturnFace, autoReturnBtn, PALETTE.frost, PALETTE.blueBot)
    else
        setButtonColors(autoReturnFace, autoReturnBtn, PALETTE.muted, Color3.fromHex("6A7096"))
    end

    -- Normalize lobby pre-start state to v2 flow so rows stay aligned to ROWS_V2_UI
    local displayNorm = norm
    if norm.begun ~= true and norm.done ~= true and norm.flow ~= "v2" then
        displayNorm = {}
        for k, v in pairs(norm) do
            displayNorm[k] = v
        end
        local configuredFlow = ReplicatedStorage:GetAttribute("WinterWorkshopFlow")
        displayNorm.flow = (configuredFlow == "v1" or configuredFlow == "v2") and configuredFlow or "v2"
        displayNorm.letters = 0
    end

    local earnedStep = 0
    if WinterConfig and type(WinterConfig.earnedStep) == "function" then
        local ok, s = pcall(WinterConfig.earnedStep, displayNorm)
        if ok and type(s) == "number" then earnedStep = s end
    end

    local doneCount = 0
    if WinterConfig and type(WinterConfig.rows) == "function" then
        local ok, rows = pcall(WinterConfig.rows, displayNorm)
        if ok and type(rows) == "table" then
            for i, entry in ipairs(rows) do
                local w = rowWidgets[i]
                if w then
                    w.text.Text = tostring(entry.text or w.def.text)
                    local countStr = tostring(entry.count or "")
                    w.count.Text = countStr
                    w.countPill.Visible = (countStr ~= "")
                    if entry.done then
                        doneCount += 1
                        w.frame.BackgroundColor3 = PALETTE.doneFill
                        w.stroke.Color = PALETTE.pineDone
                        w.iconCircle.BackgroundColor3 = PALETTE.greenBot
                        w.iconStroke.Color = PALETTE.pineDone
                        w.icon.Text = "✓"
                        w.icon.TextColor3 = PALETTE.white
                        w.text.TextColor3 = PALETTE.pineDone
                        w.countPill.BackgroundColor3 = Color3.fromHex("BFE8C4")
                        w.count.TextColor3 = PALETTE.pineDone
                    elseif entry.active or (w.def.step == earnedStep) then
                        w.frame.BackgroundColor3 = PALETTE.activeFill
                        w.stroke.Color = PALETTE.frost
                        w.iconCircle.BackgroundColor3 = PALETTE.goldBot
                        w.iconStroke.Color = PALETTE.ink
                        w.icon.Text = "►"
                        w.icon.TextColor3 = PALETTE.ink
                        w.text.TextColor3 = PALETTE.ink
                        w.countPill.BackgroundColor3 = PALETTE.goldTop
                        w.count.TextColor3 = PALETTE.ink
                    else
                        w.frame.BackgroundColor3 = PALETTE.idleFill
                        w.stroke.Color = PALETTE.paperEdge
                        w.iconCircle.BackgroundColor3 = PALETTE.white
                        w.iconStroke.Color = PALETTE.paperEdge
                        w.icon.Text = ""
                        w.text.TextColor3 = PALETTE.ink
                        w.countPill.BackgroundColor3 = Color3.fromHex("F3E6CE")
                        w.count.TextColor3 = PALETTE.cocoa
                    end
                end
            end
        end
    end

    if Session.countdownText ~= "" then
        progFill.Size = UDim2.new(math.clamp(Session.countdownFrac, 0, 1), 0, 1, 0)
        progText.Text = Session.countdownText
    else
        local frac = doneCount / #ROWS_V2_UI
        progFill.Size = UDim2.new(math.clamp(frac, 0, 1), 0, 1, 0)
        progText.Text = string.format("%d/%d Steps Complete", doneCount, #ROWS_V2_UI)
    end

    local badgeLabel = Session.badgeOwned and "OWNED" or (norm.done and "PENDING" or "NOT OWNED")
    rewardChipLbl.Text = string.format("Badge: %s  •  Mode: %s  •  Open: %s", badgeLabel, mode, tostring(open))
end

-- Button Actions
trackConn(startBtn.Activated:Connect(function()
    if Session.running then
        stopAutomation()
    else
        startAutomation()
    end
end))

trackConn(travelBtn.Activated:Connect(function()
    if Session.travelBusy or Session.stopped then
        return
    end
    Session.travelBusy = true
    task.spawn(function()
        local okRun, errRun = pcall(function()
            local mode = getMode()
            local norm = readNormalizedState()
            if mode == "trip" and (Session.badgeOwned or norm.done == true) then
                Session.statusText = "Returning to Giftsplosion Hub..."
                refreshUI()
                local ok, reason = invokeAction("home", nil, 15)
                if not ok then
                    Session.statusText = REASON_MESSAGES[tostring(reason or "")] or ("Go Home: " .. tostring(reason))
                    refreshUI()
                end
            elseif mode == "travel" then
                local queued = queueTeleportResume()
                Session.statusText = "Traveling to Winter Workshop..."
                Session.subStatusText = queued
                    and "Teleporting — auto-resume queued"
                    or "Teleporting — re-run script in Workshop"
                refreshUI()
                local ok, reason = invokeAction("travel", "welcome", 20)
                if not ok then
                    Session.statusText = REASON_MESSAGES[tostring(reason or "")] or ("Travel: " .. tostring(reason))
                    refreshUI()
                end
            elseif not isWorkshopOpen() then
                Session.statusText = "Opening Winter Workshop..."
                refreshUI()
                local ok, reason = invokeAction("start", mode == "trip" and "trip" or "welcome", 15)
                if not ok then
                    Session.statusText = REASON_MESSAGES[tostring(reason or "")] or ("Start: " .. tostring(reason))
                    refreshUI()
                end
            else
                Session.statusText = "Already inside Winter Workshop!"
                refreshUI()
            end
        end)
        if not okRun then
            warn("[PST Giftsplosion] travelBtn error: " .. tostring(errRun))
        end
        Session.travelBusy = false
    end)
end))

trackConn(autoTravelBtn.Activated:Connect(function()
    Settings.autoTravel = not Settings.autoTravel
    saveSettings()
    refreshUI()
end))

trackConn(autoReturnBtn.Activated:Connect(function()
    Settings.autoReturnHome = not Settings.autoReturnHome
    saveSettings()
    refreshUI()
end))

trackConn(minBtn.Activated:Connect(function()
    Settings.minimized = not Settings.minimized
    saveSettings()
    body.Visible = not Settings.minimized
    minLbl.Text = Settings.minimized and "+" or "-"
    local targetH = Settings.minimized and WINDOW_H_MIN or WINDOW_H_FULL
    TweenService:Create(mainFrame, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, WINDOW_W, 0, targetH)
    }):Play()
    updateResponsiveScale()
end))

trackConn(closeBtn.Activated:Connect(function()
    Session.runToken += 1
    Session.running = false
    Session.stopped = true
    for _, conn in ipairs(Session.conns) do
        pcall(function() conn:Disconnect() end)
    end
    pcall(function() screenGui:Destroy() end)
    _G[SCRIPT_ID] = nil
end))

-- Attribute listeners for live UI sync
local stateAttr = (WinterConfig and WinterConfig.STATE_ATTRIBUTE) or "WinterWorkshop"
local openAttr = (WinterConfig and WinterConfig.OPEN_ATTRIBUTE) or "WinterWorkshopOpen"
local modeAttr = (WinterConfig and WinterConfig.MODE_ATTRIBUTE) or "WinterWorkshopMode"

trackConn(LocalPlayer:GetAttributeChangedSignal(stateAttr):Connect(refreshUI))
trackConn(LocalPlayer:GetAttributeChangedSignal(openAttr):Connect(refreshUI))
trackConn(ReplicatedStorage:GetAttributeChangedSignal(modeAttr):Connect(refreshUI))

local cameraVpConn = nil
local function bindCameraViewport()
    if cameraVpConn then
        pcall(function() cameraVpConn:Disconnect() end)
        cameraVpConn = nil
    end
    local cam = Workspace.CurrentCamera
    if cam then
        cameraVpConn = trackConn(cam:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveScale))
    end
    updateResponsiveScale()
end

bindCameraViewport()
trackConn(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCameraViewport))

checkBadgeAsync(true)
refreshUI()

-- Auto-resume if user started automation before teleporting to Workshop sub-place
if Settings.autoFarm and not Session.badgeOwned then
    task.delay(1.2, function()
        if not Session.stopped and not Session.running and not Session.badgeOwned then
            startAutomation()
        end
    end)
end

print("[PST Giftsplosion UGC] Loaded successfully | Badge ID: " .. tostring(getBadgeId()) .. " | Credit: @FhriiXPloit")
