--[=[
    +1 Speed Keyboard Escape | Candy & Chocolate (PlaceId: 95082159892680)
    Giftsplosion 2026 Free UGC Automation ("Plus 1 Keyboard Glasses")
    Path: Complete Builderman's Giftsplosion Quest -> Badge "Helped Builderman !" (420046184979012) -> Free UGC Accessory
    Credit: @FhriiXPloit (YouTube)
]=]

if game.PlaceId ~= 95082159892680 then
    return
end

-- ============================================================================
-- 1. SERVICES & SINGLE-INSTANCE LIFECYCLE REGISTRY
-- ============================================================================
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local PathfindingService = game:GetService("PathfindingService")
local BadgeService = game:GetService("BadgeService")
local HttpService = game:GetService("HttpService")
local okCoreGui, CoreGui = pcall(game.GetService, game, "CoreGui")
if not okCoreGui then
    CoreGui = nil
end
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

local SCRIPT_ID = "__P1SKE_GiftsplosionUGC"
local GUI_NAME = "P1SKE_Giftsplosion_UGC_UI"
local SETTINGS_FILE = "P1SKE_Giftsplosion_Settings.json"
local BADGE_ID = 420046184979012
local QUEST_ID = "xmas2026Builderman"
local EXPECTED_PLACE_ID = 95082159892680

if _G[SCRIPT_ID] and type(_G[SCRIPT_ID].Cleanup) == "function" then
    pcall(_G[SCRIPT_ID].Cleanup)
end

local Lifecycle = {
    Alive = true,
    Running = false,
    Connections = {},
    RemoUnsubs = {},
    ScreenGui = nil,
    ActiveStageConn = nil,
    ViewportConn = nil,
    OriginalCustomSpeed = nil,
    AppliedSpeedCap = false,
}
_G[SCRIPT_ID] = Lifecycle

local function TrackConn(conn)
    if conn then
        table.insert(Lifecycle.Connections, conn)
    end
    return conn
end

local function TrackRemo(unsub)
    if type(unsub) == "function" then
        table.insert(Lifecycle.RemoUnsubs, unsub)
    end
    return unsub
end

-- ============================================================================
-- 2. VERIFIED GAME MODULES & REMOTES
-- ============================================================================
local Framework = ReplicatedStorage:WaitForChild("_FRAMEWORK", 15)
local FeaturesFolder = Framework and Framework:WaitForChild("Features", 15)
if not FeaturesFolder then
    warn("[GiftsplosionUGC] Failed to locate ReplicatedStorage._FRAMEWORK.Features")
    return
end

local function SafeRequire(inst)
    if not inst then
        return nil
    end
    local ok, mod = pcall(require, inst)
    if not ok then
        warn("[GiftsplosionUGC] Failed to require " .. inst:GetFullName() .. ": " .. tostring(mod))
        return nil
    end
    return mod
end

local xmasBuildermanQuest = SafeRequire(FeaturesFolder:WaitForChild("xmasBuildermanQuest", 10))
local xmasTreeFolder = FeaturesFolder:WaitForChild("xmasTree", 10)
local xmasTree = SafeRequire(xmasTreeFolder)
local xmasTreeCatalog = SafeRequire(xmasTreeFolder and xmasTreeFolder:FindFirstChild("Catalog"))
local xmasTreeConfig = SafeRequire(xmasTreeFolder and xmasTreeFolder:FindFirstChild("Config"))
local adventFolder = FeaturesFolder:WaitForChild("adventCalendar", 10)
local adventCalendar = SafeRequire(adventFolder)
local adventConfig = SafeRequire(adventFolder and adventFolder:FindFirstChild("Config"))
local xmasRecycleFolder = FeaturesFolder:WaitForChild("xmasRecycle", 10)
local xmasRecycle = SafeRequire(xmasRecycleFolder)
local xmasRecycleFireplace = SafeRequire(xmasRecycleFolder and xmasRecycleFolder:FindFirstChild("Fireplace"))
local xmasRecycleLogic = SafeRequire(xmasRecycleFolder and xmasRecycleFolder:FindFirstChild("Recycling"))
local cottageEvent = SafeRequire(FeaturesFolder:WaitForChild("cottageEvent", 10))
local itemsSync = SafeRequire(FeaturesFolder:WaitForChild("itemsSync", 10))
local featureConfigs = ReplicatedStorage:FindFirstChild("FeatureConfigs")
local ItemsConfig = SafeRequire(featureConfigs and featureConfigs:FindFirstChild("Items"))
local ClientState = SafeRequire(ReplicatedStorage:FindFirstChild("ClientState"))
local RemotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
local SetCustomSpeedRemote = RemotesFolder and RemotesFolder:FindFirstChild("SetCustomSpeed")

if not (xmasBuildermanQuest and xmasTree and xmasTreeCatalog and xmasTreeConfig and adventCalendar and adventConfig and xmasRecycle and cottageEvent and itemsSync) then
    warn("[GiftsplosionUGC] Missing one or more required Giftsplosion modules.")
    return
end

-- ============================================================================
-- 3. PERSISTENT SETTINGS
-- ============================================================================
local DefaultSettings = {
    AutoStart = true,
    CapStageSpeed = true,
    StageSpeedCap = 40,
    Minimized = false,
    PosXScale = 0.86,
    PosXOffset = 0,
    PosYScale = 0.50,
    PosYOffset = 0,
}

local Settings = {}
for k, v in pairs(DefaultSettings) do
    Settings[k] = v
end

local function SaveSettings()
    if type(writefile) ~= "function" then
        return
    end
    pcall(function()
        writefile(SETTINGS_FILE, HttpService:JSONEncode(Settings))
    end)
end

local function LoadSettings()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then
        return
    end
    pcall(function()
        if isfile(SETTINGS_FILE) then
            local raw = readfile(SETTINGS_FILE)
            local decoded = HttpService:JSONDecode(raw)
            if type(decoded) == "table" then
                for k, defaultVal in pairs(DefaultSettings) do
                    if type(decoded[k]) == type(defaultVal) then
                        Settings[k] = decoded[k]
                    end
                end
            end
        end
    end)
end

LoadSettings()
if Settings.StageSpeedCap ~= 40 then
    Settings.StageSpeedCap = 40
    SaveSettings()
end
if Settings.PosXScale == 0 and Settings.PosXOffset > 0 then
    Settings.PosXScale = 0.86
    Settings.PosXOffset = 0
    Settings.PosYScale = 0.50
    Settings.PosYOffset = 0
    SaveSettings()
end

-- ============================================================================
-- 4. AUTHORITATIVE RUNTIME STATE (NO OPTIMISTIC COUNTERS)
-- ============================================================================
local State = {
    QuestDone = false,
    BadgeOwned = false,
    QuestData = {
        step = "",
        gifts = 0,
        wins = 0,
        donations = 0,
        isOff = false,
    },
    TreePayload = {
        owned = {},
        placed = {},
        components = 0,
        residentGiftClaimed = false,
    },
    AdventClaims = {},
    FloatingGifts = {},
    LastRecycleResult = nil,
    StatusText = "Initializing...",
    CurrentPhase = "Idle",
    RetryCount = 0,
    LastError = "",
    GiftBlacklistUntil = {},
    LastBadgeCheckAt = 0,
}

local LastRemoteClock = {
    visit = 0,
    talk = 0,
    requestStatus = 0,
    collectGift = 0,
    place = 0,
    advent = 0,
    recycle = 0,
}

local function ThrottleWait(key, minInterval)
    local now = os.clock()
    local elapsed = now - (LastRemoteClock[key] or 0)
    if elapsed < minInterval then
        task.wait(minInterval - elapsed)
    end
    LastRemoteClock[key] = os.clock()
end

local function BootstrapClientState()
    if ClientState and type(ClientState.Data) == "table" then
        local d = ClientState.Data
        if type(d.QuestFlags) == "table" and d.QuestFlags[QUEST_ID] == true then
            State.QuestDone = true
        end
        if type(d.XmasBuildermanState) == "table" then
            State.QuestData.step = tostring(d.XmasBuildermanState.step or "")
            State.QuestData.gifts = tonumber(d.XmasBuildermanState.gifts) or 0
            State.QuestData.wins = tonumber(d.XmasBuildermanState.wins) or 0
            State.QuestData.donations = tonumber(d.XmasBuildermanState.donations) or 0
            State.QuestData.isOff = d.XmasBuildermanState.isOff == true
        end
        if type(d.XmasTreeState) == "table" then
            State.TreePayload.owned = d.XmasTreeState.owned or {}
            State.TreePayload.placed = d.XmasTreeState.placed or {}
            State.TreePayload.components = tonumber(d.XmasTreeState.components) or 0
            State.TreePayload.residentGiftClaimed = d.XmasTreeState.residentGiftClaimed == true
        end
        if type(d.AdventCalendarState) == "table" and type(d.AdventCalendarState.claims) == "table" then
            State.AdventClaims = d.AdventCalendarState.claims
        end
    end

    local okPinned, pinned = pcall(xmasTree.getPinnedQuest)
    if okPinned and type(pinned) == "table" then
        if pinned.done == true then
            State.QuestDone = true
        end
        if type(pinned.goals) == "table" then
            for _, g in ipairs(pinned.goals) do
                if g.id == "gifts" then
                    State.QuestData.gifts = math.max(State.QuestData.gifts, tonumber(g.current) or 0)
                elseif g.id == "wins" then
                    State.QuestData.wins = math.max(State.QuestData.wins, tonumber(g.current) or 0)
                elseif g.id == "donations" then
                    State.QuestData.donations = math.max(State.QuestData.donations, tonumber(g.current) or 0)
                end
            end
        end
    end

    if State.QuestDone then
        State.CurrentPhase = "Completed"
        State.StatusText = "Quest complete! Checking badge status..."
    end
end

local function MarkBadgeVerified()
    State.BadgeOwned = true
    State.QuestDone = true
    State.RetryCount = 0
    State.CurrentPhase = "Completed"
    State.StatusText = "Badge 'Helped Builderman !' verified! Plus 1 Keyboard Glasses unlocked."
end

local function CheckBadgeAsync(force)
    local now = os.clock()
    if not force and (now - State.LastBadgeCheckAt < 3) then
        return State.BadgeOwned
    end
    State.LastBadgeCheckAt = now
    local ok, owned = pcall(BadgeService.UserHasBadgeAsync, BadgeService, LocalPlayer.UserId, BADGE_ID)
    if ok and owned == true then
        MarkBadgeVerified()
    end
    return State.BadgeOwned
end

-- Subscribe to authoritative Remo events
TrackRemo(xmasBuildermanQuest.remotes.status:connect(function(done, questState)
    State.QuestDone = (done == true) or State.BadgeOwned
    if type(questState) == "table" then
        State.QuestData.step = tostring(questState.step or "")
        State.QuestData.gifts = tonumber(questState.gifts) or 0
        State.QuestData.wins = tonumber(questState.wins) or 0
        State.QuestData.donations = tonumber(questState.donations) or 0
        State.QuestData.isOff = questState.isOff == true
    end
end))

TrackRemo(xmasBuildermanQuest.remotes.badgeAwarded:connect(function(awardedId)
    if awardedId == BADGE_ID or awardedId == nil then
        MarkBadgeVerified()
    end
end))

TrackRemo(xmasBuildermanQuest.remotes.badgeOwned:connect(function()
    MarkBadgeVerified()
end))

TrackRemo(xmasTree.remotes.stateUpdate:connect(function(payload)
    if type(payload) == "table" then
        State.TreePayload = payload
    end
end))

TrackRemo(xmasTree.remotes.giftsUpdate:connect(function(giftList)
    if type(giftList) == "table" then
        State.FloatingGifts = giftList
    end
end))

TrackRemo(adventCalendar.remotes.stateUpdate:connect(function(payload)
    if type(payload) == "table" and type(payload.claims) == "table" then
        State.AdventClaims = payload.claims
    end
end))

if adventCalendar.remotes.claimed then
    TrackRemo(adventCalendar.remotes.claimed:connect(function(day)
        if type(day) == "number" then
            State.AdventClaims[day] = 1
        end
    end))
end

TrackConn(xmasRecycle.recycledSignal:Connect(function(result)
    State.LastRecycleResult = result
end))

BootstrapClientState()
pcall(function()
    xmasBuildermanQuest.remotes.requestStatus:fire()
    xmasTree.remotes.requestState:fire()
    adventCalendar.remotes.requestState:fire()
    itemsSync.remotes.requestSnapshot:fire()
end)

-- ============================================================================
-- 5. CHARACTER, MOVEMENT & INTERACTION PRIMITIVES
-- ============================================================================
local function GetCharacterParts()
    local char = LocalPlayer.Character
    if not char or not char.Parent then
        return nil, nil, nil
    end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not (hrp and hum and hum.Health > 0) then
        return nil, nil, nil
    end
    return char, hrp, hum
end

local function WaitForCharacter(timeout)
    local deadline = os.clock() + (timeout or 10)
    while Lifecycle.Alive and os.clock() < deadline do
        local char, hrp, hum = GetCharacterParts()
        if char and hrp and hum then
            return char, hrp, hum
        end
        task.wait(0.1)
    end
    return nil, nil, nil
end

local function RestoreOriginalSpeed()
    if Lifecycle.AppliedSpeedCap and SetCustomSpeedRemote and SetCustomSpeedRemote:IsA("RemoteEvent") then
        local orig = Lifecycle.OriginalCustomSpeed
        local restoreVal = (type(orig) == "number" and orig >= 12) and orig or 999999
        pcall(function()
            SetCustomSpeedRemote:FireServer(restoreVal)
        end)
        Lifecycle.AppliedSpeedCap = false
    end
end

local function ApplyStageSpeedCap(capValue)
    if not (SetCustomSpeedRemote and SetCustomSpeedRemote:IsA("RemoteEvent")) then
        return
    end
    if not Lifecycle.AppliedSpeedCap and ClientState and type(ClientState.Data) == "table" then
        Lifecycle.OriginalCustomSpeed = ClientState.Data.CustomWalkSpeed
    end
    local _, _, hum = GetCharacterParts()
    if hum and math.abs(hum.WalkSpeed - capValue) > 1 then
        pcall(function()
            SetCustomSpeedRemote:FireServer(capValue)
        end)
        Lifecycle.AppliedSpeedCap = true
        task.wait(0.25)
    end
    local _, _, postHum = GetCharacterParts()
    if postHum and postHum.WalkSpeed < 38 then
        if math.abs(postHum.WalkSpeed - 20) > 1 then
            pcall(function()
                SetCustomSpeedRemote:FireServer(20)
            end)
            Lifecycle.AppliedSpeedCap = true
            task.wait(0.2)
        end
    end
end

local function IsInCottage(pos)
    if not pos then
        local _, hrp = GetCharacterParts()
        pos = hrp and hrp.Position
    end
    if not pos then
        return false
    end
    local ok, res = pcall(cottageEvent.isInMap, pos)
    return ok and res == true
end

local function EnsureInCottage(timeout)
    local _, hrp = WaitForCharacter(8)
    if not hrp then
        return false
    end
    if IsInCottage(hrp.Position) then
        return true
    end
    if cottageEvent.isEventRunning() then
        return false
    end
    ThrottleWait("visit", 3.15)
    pcall(function()
        xmasBuildermanQuest.remotes.visit:fire()
    end)
    local deadline = os.clock() + (timeout or 6)
    while Lifecycle.Alive and Lifecycle.Running and os.clock() < deadline do
        local _, curHrp = GetCharacterParts()
        if curHrp and IsInCottage(curHrp.Position) then
            task.wait(0.2)
            return true
        end
        task.wait(0.1)
    end
    return false
end

local function TriggerPrompt(prompt)
    if not (prompt and prompt:IsA("ProximityPrompt") and prompt.Enabled) then
        return false
    end
    if type(fireproximityprompt) == "function" then
        local ok = pcall(fireproximityprompt, prompt)
        if ok then
            return true
        end
    end
    local okHold = pcall(function()
        prompt:InputHoldBegin()
        task.wait((prompt.HoldDuration or 0) + 0.15)
        prompt:InputHoldEnd()
    end)
    return okHold
end

local function MoveToPoint(targetPos, arriveRadius, timeout, options)
    options = options or {}
    local radius = arriveRadius or 6
    local deadline = os.clock() + (timeout or 10)
    local lastPos = nil
    local stuckTime = 0
    local nextMoveAt = 0

    local waypoints = nil
    local wpIndex = 1
    if options.usePathfinding then
        local _, hrp = GetCharacterParts()
        if hrp and ((hrp.Position - targetPos) * Vector3.new(1, 0, 1)).Magnitude > 14 then
            local path = PathfindingService:CreatePath({
                AgentRadius = 2.5,
                AgentHeight = 5,
                AgentCanJump = true,
                WaypointSpacing = 6,
            })
            local okPath = pcall(function()
                path:ComputeAsync(hrp.Position, targetPos)
            end)
            if okPath and path.Status == Enum.PathStatus.Success then
                local pts = path:GetWaypoints()
                if #pts >= 2 then
                    waypoints = pts
                    wpIndex = 2
                end
            end
        end
    end

    while Lifecycle.Alive and Lifecycle.Running and os.clock() < deadline do
        if options.abortCheck and options.abortCheck() then
            return false, "aborted"
        end
        local _, hrp, hum = GetCharacterParts()
        if not (hrp and hum) then
            return false, "dead"
        end

        local flatDist = ((hrp.Position - targetPos) * Vector3.new(1, 0, 1)).Magnitude
        local fullDist = (hrp.Position - targetPos).Magnitude
        if (options.useFullDist and fullDist or flatDist) <= radius then
            return true, "arrived"
        end

        if hum.Sit then
            hum.Jump = true
        end

        local moveTarget = targetPos
        if waypoints and wpIndex <= #waypoints then
            local wp = waypoints[wpIndex]
            local wpFlatDist = ((hrp.Position - wp.Position) * Vector3.new(1, 0, 1)).Magnitude
            if wpFlatDist <= 4.5 then
                wpIndex = wpIndex + 1
                if wpIndex <= #waypoints then
                    wp = waypoints[wpIndex]
                else
                    wp = nil
                end
            end
            if wp then
                moveTarget = wp.Position
                if wp.Action == Enum.PathWaypointAction.Jump and hum.FloorMaterial ~= Enum.Material.Air then
                    hum.Jump = true
                end
            end
        end

        local now = os.clock()
        if now >= nextMoveAt then
            hum:MoveTo(moveTarget)
            nextMoveAt = now + 0.22
        end

        if lastPos then
            local moved = ((hrp.Position - lastPos) * Vector3.new(1, 0, 1)).Magnitude
            if moved < 0.35 then
                stuckTime = stuckTime + 0.1
                if stuckTime >= 1.0 then
                    hum.Jump = true
                    if not options.disableSideStep then
                        local side = (hrp.CFrame.RightVector * ((math.random(0, 1) == 0) and 6 or -6))
                        hum:MoveTo(hrp.Position + side)
                    end
                    waypoints = nil
                    stuckTime = 0
                end
            else
                stuckTime = 0
            end
        end
        lastPos = hrp.Position
        task.wait(0.1)
    end

    return false, "timeout"
end

local function TalkToBuilderman(waitTimeout)
    if not EnsureInCottage(6) then
        return false
    end
    local prevStep = State.QuestData.step
    local prevDone = State.QuestDone
    ThrottleWait("talk", 1.15)
    pcall(function()
        xmasBuildermanQuest.remotes.talk:fire()
    end)

    local deadline = os.clock() + (waitTimeout or 3)
    while Lifecycle.Alive and Lifecycle.Running and os.clock() < deadline do
        if State.QuestDone ~= prevDone or State.QuestData.step ~= prevStep then
            return true
        end
        task.wait(0.1)
    end
    return true
end

-- ============================================================================
-- 6. TASK IMPLEMENTATIONS (VERIFIED 4-STAGE QUEST PATH)
-- ============================================================================
local function GetTreePointsSafe()
    local ok, pts = pcall(xmasTree.getPoints)
    if ok and type(pts) == "number" then
        return pts
    end
    local sum = 0
    if type(State.TreePayload.placed) == "table" then
        for _, decoId in pairs(State.TreePayload.placed) do
            local parsed = xmasTreeCatalog.parse(decoId)
            if parsed and xmasTreeConfig.tierPoints[parsed.tier] then
                sum = sum + xmasTreeConfig.tierPoints[parsed.tier]
            end
        end
    end
    return sum
end

local function ClaimUnlockedAdventDays(dayList, allowWhenStopped)
    local now = Workspace:GetServerTimeNow()
    local claimedAny = false
    for _, day in ipairs(dayList) do
        if not Lifecycle.Alive or (not allowWhenStopped and not Lifecycle.Running) then
            break
        end
        local unlockAt = adventConfig.startAt + (day - 1) * adventConfig.daySeconds
        local already = State.AdventClaims[day]
        if unlockAt <= now and now < adventConfig.endAt and (already == nil or already == 0) then
            ThrottleWait("advent", 0.42)
            pcall(function()
                adventCalendar.remotes.claim:fire(day)
            end)
            claimedAny = true
            task.wait(0.25)
        end
    end
    if claimedAny then
        task.wait(0.45)
        pcall(function()
            adventCalendar.remotes.requestState:fire()
            xmasTree.remotes.requestState:fire()
            itemsSync.remotes.requestSnapshot:fire()
        end)
        task.wait(0.35)
    end
    return claimedAny
end

local function ComputeTreePlacements(ownedMap, placedMap)
    if type(ownedMap) ~= "table" then
        return {}
    end

    -- Build available decorations per family sorted by descending tier
    local byFamily = {}
    for decoId, count in pairs(ownedMap) do
        if type(count) == "number" and count > 0 then
            local parsed = xmasTreeCatalog.parse(decoId)
            if parsed then
                byFamily[parsed.family] = byFamily[parsed.family] or {}
                for _ = 1, count do
                    table.insert(byFamily[parsed.family], {
                        id = decoId,
                        tier = parsed.tier,
                    })
                end
            end
        end
    end

    for _, list in pairs(byFamily) do
        table.sort(list, function(a, b)
            return a.tier > b.tier
        end)
    end

    local workingPlaced = {}
    if type(placedMap) == "table" then
        for slotId, decoId in pairs(placedMap) do
            workingPlaced[slotId] = decoId
        end
    end

    local actions = {}
    -- Pass 1: fill empty slots first, Pass 2: upgrade lower-tier placed slots
    for pass = 1, 2 do
        for _, slot in ipairs(xmasTreeConfig.slots) do
            local pool = byFamily[slot.family]
            if pool and #pool > 0 then
                local currentId = workingPlaced[slot.id]
                local currentTier = 0
                if currentId then
                    local parsedCur = xmasTreeCatalog.parse(currentId)
                    currentTier = parsedCur and parsedCur.tier or 0
                end

                local best = pool[1]
                local shouldPlace = (pass == 1 and currentTier == 0) or (pass == 2 and best.tier > currentTier)
                if shouldPlace then
                    table.remove(pool, 1)
                    workingPlaced[slot.id] = best.id
                    table.insert(actions, {
                        slotId = slot.id,
                        decoId = best.id,
                    })
                end
            end
        end
    end

    return actions, workingPlaced
end
Lifecycle.ComputeTreePlacements = ComputeTreePlacements

local function OptimizeAndPlaceDecorations()
    local payload = State.TreePayload
    if type(payload.owned) ~= "table" then
        return
    end

    local actions = ComputeTreePlacements(payload.owned, payload.placed)
    for _, act in ipairs(actions) do
        if not (Lifecycle.Alive and Lifecycle.Running) then
            return
        end
        ThrottleWait("place", 0.36)
        pcall(function()
            xmasTree.remotes.place:fire(act.slotId, act.decoId)
        end)
        task.wait(0.15)
    end
end

local function TryUpgradeDecoration()
    local payload = State.TreePayload
    if type(payload.owned) ~= "table" then
        return false
    end
    local powder = tonumber(payload.components) or 0
    local bestCandidate = nil
    local bestTier = 0

    for decoId, count in pairs(payload.owned) do
        if type(count) == "number" and count > 0 then
            local parsed = xmasTreeCatalog.parse(decoId)
            if parsed and parsed.tier < xmasTreeCatalog.maxTier(parsed.family) then
                local cost = xmasTreeConfig.upgradeCost[parsed.tier]
                if cost and powder >= cost and parsed.tier > bestTier then
                    bestTier = parsed.tier
                    bestCandidate = decoId
                end
            end
        end
    end

    if bestCandidate then
        ThrottleWait("place", 0.36)
        pcall(function()
            xmasTree.remotes.upgrade:fire(bestCandidate)
        end)
        task.wait(0.45)
        return true
    end
    return false
end

local function CollectOneCottageGift(timeout)
    if not EnsureInCottage(6) then
        return false
    end
    local deadline = os.clock() + (timeout or 12)
    while Lifecycle.Alive and Lifecycle.Running and os.clock() < deadline do
        local _, hrp = GetCharacterParts()
        if not hrp then
            return false
        end

        local now = os.clock()
        local bestGift = nil
        local bestDist = math.huge
        for _, g in ipairs(State.FloatingGifts) do
            if type(g) == "table" and g.id and typeof(g.position) == "Vector3" then
                local blockedUntil = State.GiftBlacklistUntil[g.id] or 0
                if now >= blockedUntil and IsInCottage(g.position) then
                    local d = (g.position - hrp.Position).Magnitude
                    if d < bestDist then
                        bestDist = d
                        bestGift = g
                    end
                end
            end
        end

        if bestGift then
            local targetPos = bestGift.position
            local okMove = MoveToPoint(targetPos, 8.5, 11, {
                useFullDist = true,
                usePathfinding = true,
                abortCheck = function()
                    for _, g in ipairs(State.FloatingGifts) do
                        if g.id == bestGift.id then
                            return false
                        end
                    end
                    return true
                end,
            })

            local _, curHrp = GetCharacterParts()
            if curHrp and (curHrp.Position - targetPos).Magnitude <= 11.5 then
                local prevGifts = State.QuestData.gifts
                ThrottleWait("collectGift", 0.36)
                pcall(function()
                    xmasTree.remotes.collectGift:fire(bestGift.id)
                end)

                local confirmDeadline = os.clock() + 2.2
                while Lifecycle.Alive and Lifecycle.Running and os.clock() < confirmDeadline do
                    if State.QuestData.gifts > prevGifts then
                        return true
                    end
                    local stillExists = false
                    for _, g in ipairs(State.FloatingGifts) do
                        if g.id == bestGift.id then
                            stillExists = true
                            break
                        end
                    end
                    if not stillExists then
                        return true
                    end
                    task.wait(0.1)
                end
                State.GiftBlacklistUntil[bestGift.id] = os.clock() + 5
            elseif not okMove then
                State.GiftBlacklistUntil[bestGift.id] = os.clock() + 4
            end
        else
            task.wait(0.35)
        end
    end
    return false
end

local function RunTaskPoints()
    State.CurrentPhase = "Task 1: Decorate Tree"
    local initialPts = GetTreePointsSafe()
    if initialPts >= 10 then
        State.StatusText = string.format("Tree ready (%d/10 pts). Talking to Builderman...", initialPts)
        TalkToBuilderman(3)
        return true
    end

    State.StatusText = "Claiming Advent decorations..."

    -- Claim Advent decorations (2, 9, 10, 15, 19), powder (4, 12, 23), items (7, 11, 17, 21), levels (3, 18)
    ClaimUnlockedAdventDays({ 2, 9, 10, 15, 19, 4, 12, 23, 7, 11, 17, 21, 3, 18 })

    if not State.TreePayload.residentGiftClaimed then
        if EnsureInCottage(6) then
            pcall(function()
                xmasTree.remotes.claimResidentGift:fire()
            end)
            task.wait(0.5)
        end
    end

    State.StatusText = "Placing best decorations on tree..."
    OptimizeAndPlaceDecorations()
    task.wait(0.5)

    local pts = GetTreePointsSafe()
    if pts < 10 then
        State.StatusText = string.format("Tree at %d/10 pts, upgrading/collecting...", pts)
        if TryUpgradeDecoration() then
            OptimizeAndPlaceDecorations()
            task.wait(0.4)
            pts = GetTreePointsSafe()
        end
    end

    if pts < 10 then
        local attempts = 0
        while Lifecycle.Alive and Lifecycle.Running and pts < 10 and attempts < 4 do
            attempts = attempts + 1
            CollectOneCottageGift(10)
            OptimizeAndPlaceDecorations()
            task.wait(0.4)
            pts = GetTreePointsSafe()
        end
    end

    if pts >= 10 then
        State.StatusText = string.format("Tree ready (%d/10 pts). Talking to Builderman...", pts)
        TalkToBuilderman(3)
        return true
    end

    State.RetryCount = State.RetryCount + 1
    State.StatusText = string.format("Waiting for decorations (%d/10 pts)...", pts)
    return false
end

local function RunTaskGifts()
    State.CurrentPhase = "Task 2: Cottage Gifts"
    if State.QuestData.gifts >= 3 then
        State.StatusText = "Collected 3/3 gifts! Reporting to Builderman..."
        TalkToBuilderman(3)
        return true
    end

    State.StatusText = string.format("Collecting Cottage gifts (%d/3)...", State.QuestData.gifts)

    if not EnsureInCottage(6) then
        State.RetryCount = State.RetryCount + 1
        return false
    end

    local ok = CollectOneCottageGift(14)
    task.wait(0.25)

    if State.QuestData.gifts >= 3 then
        State.StatusText = "Collected 3/3 gifts! Reporting to Builderman..."
        TalkToBuilderman(3)
        return true
    end

    if not ok then
        State.RetryCount = State.RetryCount + 1
    end
    return false
end

local function ExitCottageToLobby()
    local _, hrp = WaitForCharacter(8)
    if not hrp then
        return false
    end
    if not IsInCottage(hrp.Position) then
        return true
    end

    local map = cottageEvent.getMap()
    local lobbyExit = map and map:FindFirstChild("LobbyExit")
    local exitPrompt = lobbyExit and lobbyExit:FindFirstChild("CottageExitPrompt")
    if not (lobbyExit and exitPrompt and exitPrompt:IsA("ProximityPrompt")) then
        State.StatusText = "Searching for Cottage exit..."
        return false
    end

    local exitPos = lobbyExit:IsA("BasePart") and lobbyExit.Position or lobbyExit:GetPivot().Position
    State.StatusText = "Walking to Cottage exit..."
    MoveToPoint(exitPos, 8, 14, { useFullDist = true, usePathfinding = true })

    local _, curHrp = GetCharacterParts()
    if curHrp and (curHrp.Position - exitPos).Magnitude <= (exitPrompt.MaxActivationDistance or 12) then
        TriggerPrompt(exitPrompt)
        local deadline = os.clock() + 4.5
        while Lifecycle.Alive and Lifecycle.Running and os.clock() < deadline do
            local _, checkHrp = GetCharacterParts()
            if checkHrp and not IsInCottage(checkHrp.Position) then
                task.wait(0.3)
                return true
            end
            task.wait(0.1)
        end
    end
    return false
end

local function TrainSpeedInLobby(minSpeed)
    State.StatusText = string.format("Training WalkSpeed to %d...", minSpeed)
    local tmModel = nil
    local treadmillFolder = Workspace:FindFirstChild("Treadmill")
    if treadmillFolder then
        for _, child in ipairs(treadmillFolder:GetChildren()) do
            if child.Name == "Treadmill" and child:IsA("PVInstance") and child:GetPivot().Position.Z < 50 then
                tmModel = child
                break
            end
        end
    end

    local deadline = os.clock() + 20
    local toggleDir = 1
    while Lifecycle.Alive and Lifecycle.Running and os.clock() < deadline do
        local _, hrp, hum = GetCharacterParts()
        if not (hrp and hum) then
            return false
        end
        if IsInCottage(hrp.Position) then
            return false
        end
        if hum.WalkSpeed >= minSpeed then
            return true
        end
        if tmModel then
            local pivot = tmModel:GetPivot().Position
            hum:MoveTo(pivot + Vector3.new(0, 0, toggleDir * 3))
            toggleDir = -toggleDir
        else
            hum:MoveTo(hrp.Position + Vector3.new(toggleDir * 12, 0, 0))
            toggleDir = -toggleDir
        end
        task.wait(0.45)
    end
    return false
end

local function RunStage1ForWin()
    local structure = Workspace:FindFirstChild("Structure")
    local stage2 = structure and structure:FindFirstChild("Stage2")
    local winBlock = stage2 and stage2:FindFirstChild("WinBlock1")
    if not (winBlock and winBlock:IsA("BasePart")) then
        State.StatusText = "WinBlock1 not found!"
        return false
    end

    local _, hrp, hum = WaitForCharacter(8)
    if not (hrp and hum) then
        return false
    end

    -- Wait if still falling/respawning from a prior lava hit
    if hrp.Position.Y < 2.5 then
        local respawnDeadline = os.clock() + 6
        while Lifecycle.Alive and Lifecycle.Running and os.clock() < respawnDeadline do
            local _, curHrp = GetCharacterParts()
            if curHrp and curHrp.Position.Y >= 4.0 and curHrp.Position.Z < 95 then
                hrp = curHrp
                break
            end
            task.wait(0.1)
        end
    end

    -- Claim speed levels from Advent if still unclaimed
    ClaimUnlockedAdventDays({ 3, 18 })

    local _, _, freshHum = GetCharacterParts()
    hum = freshHum or hum
    if not Lifecycle.AppliedSpeedCap and hum.WalkSpeed < 20 then
        TrainSpeedInLobby(22)
    end

    if Settings.CapStageSpeed then
        ApplyStageSpeedCap(Settings.StageSpeedCap)
    end

    -- Build raycast exclusion list for lava-gap detection
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.RespectCanCollide = true

    local function RefreshFilter()
        local chars = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Character then
                table.insert(chars, p.Character)
            end
        end
        rayParams.FilterDescendantsInstances = chars
    end
    RefreshFilter()

    if Lifecycle.ActiveStageConn then
        pcall(function()
            Lifecycle.ActiveStageConn:Disconnect()
        end)
        Lifecycle.ActiveStageConn = nil
    end

    local jumpConn
    local prevWins = State.QuestData.wins
    local startWinAt = os.clock()
    local fellInLava = false
    local lastJumpAt = 0

    jumpConn = RunService.Stepped:Connect(function()
        if not (Lifecycle.Alive and Lifecycle.Running) then
            return
        end
        local _, curHrp, curHum = GetCharacterParts()
        if not (curHrp and curHum) then
            fellInLava = true
            return
        end
        if curHrp.Position.Y < 1.0 then
            fellInLava = true
            return
        end
        if (os.clock() - lastJumpAt) >= 0.25 and curHrp.Position.Z > 110 and curHrp.Position.Z < 268 and curHum.FloorMaterial ~= Enum.Material.Air then
            local dirVec = curHum.WalkToPoint - curHrp.Position
            dirVec = Vector3.new(dirVec.X, 0, dirVec.Z)
            if dirVec.Magnitude < 0.2 then
                local vel = curHrp.AssemblyLinearVelocity
                dirVec = Vector3.new(vel.X, 0, vel.Z)
            end
            if dirVec.Magnitude > 0.2 then
                local flatDir = dirVec.Unit
                local lookDistances = (curHum.WalkSpeed >= 35) and { 1.4, 2.4 } or { 1.0, 1.8 }
                for _, dist in ipairs(lookDistances) do
                    local origin = curHrp.Position + flatDir * dist + Vector3.new(0, 1.5, 0)
                    local hit = Workspace:Raycast(origin, Vector3.new(0, -18, 0), rayParams)
                    if hit == nil or hit.Instance.Name == "Lava" or hit.Position.Y < (curHrp.Position.Y - 4.2) then
                        lastJumpAt = os.clock()
                        curHum.Jump = true
                        curHum:ChangeState(Enum.HumanoidStateType.Jumping)
                        break
                    end
                end
            end
        end
    end)
    Lifecycle.ActiveStageConn = jumpConn

    local function AbortStageCheck()
        if fellInLava then
            return true
        end
        if State.QuestData.wins > prevWins then
            return true
        end
        return false
    end

    local winTop = winBlock.Position + Vector3.new(0, winBlock.Size.Y / 2 + 1.5, 0)
    local _, startHrp = GetCharacterParts()
    local startZ = startHrp and startHrp.Position.Z or 0
    local waypoints = {}
    if not (startZ > 90 and startZ < 138) then
        table.insert(waypoints, { pos = Vector3.new(-4, 7, 88), rad = 7, timeout = 8 })
    end
    table.insert(waypoints, { pos = Vector3.new(-14, 7, 138), rad = 7, timeout = 8 })
    table.insert(waypoints, { pos = Vector3.new(-14, 7, 248), rad = 7, timeout = 12 })
    table.insert(waypoints, { pos = winTop, rad = 4.5, timeout = 8 })

    local okPath = true
    local okExec, execErr = pcall(function()
        for _, wp in ipairs(waypoints) do
            if State.QuestData.wins > prevWins or fellInLava then
                break
            end
            local reached = MoveToPoint(wp.pos, wp.rad, wp.timeout, {
                abortCheck = AbortStageCheck,
                disableSideStep = true,
            })
            if not reached and State.QuestData.wins <= prevWins then
                okPath = false
                break
            end
        end

        -- If on WinBlock1, nudge slightly to guarantee TouchInterest fires and wait for win confirmation
        if okPath and not fellInLava and State.QuestData.wins <= prevWins then
            local confirmDeadline = os.clock() + 3.5
            while Lifecycle.Alive and Lifecycle.Running and os.clock() < confirmDeadline do
                if State.QuestData.wins > prevWins then
                    break
                end
                local _, curHrp, curHum = GetCharacterParts()
                if curHrp and curHum then
                    if curHrp.Position.Z < 95 and (os.clock() - startWinAt) > 1.5 then
                        -- Server already teleported player back to Lobby after win
                        break
                    end
                    curHum:MoveTo(winTop + Vector3.new(math.random(-2, 2), 0, math.random(-2, 2)))
                end
                task.wait(0.2)
            end
        end
    end)

    if jumpConn then
        pcall(function()
            jumpConn:Disconnect()
        end)
    end
    if Lifecycle.ActiveStageConn == jumpConn then
        Lifecycle.ActiveStageConn = nil
    end
    if not okExec then
        State.LastError = tostring(execErr)
    end

    -- Wait briefly for status packet if teleported back to Lobby
    if State.QuestData.wins <= prevWins then
        local waitStatus = os.clock() + 1.5
        while Lifecycle.Alive and Lifecycle.Running and os.clock() < waitStatus do
            if State.QuestData.wins > prevWins then
                break
            end
            task.wait(0.1)
        end
    end

    -- If player died in lava, wait for clean respawn before next retry
    if fellInLava then
        local _, curHrp = GetCharacterParts()
        State.LastError = string.format("Stage 1 lava reset at %s", curHrp and tostring(curHrp.Position) or "dead")
        task.wait(1.2)
        WaitForCharacter(8)
    elseif State.QuestData.wins <= prevWins then
        local _, curHrp = GetCharacterParts()
        State.LastError = string.format("Stage 1 attempt incomplete at %s (okPath=%s)", curHrp and tostring(curHrp.Position) or "nil", tostring(okPath))
    end

    return State.QuestData.wins > prevWins
end

local function RunTaskWins()
    State.CurrentPhase = "Task 3: Win Buttons"
    if State.QuestData.wins >= 3 then
        RestoreOriginalSpeed()
        State.StatusText = "3/3 wins completed! Returning to Builderman..."
        if EnsureInCottage(6) then
            TalkToBuilderman(3)
        end
        return true
    end

    State.StatusText = string.format("Running Stage 1 for wins (%d/3)...", State.QuestData.wins)

    if not ExitCottageToLobby() then
        State.RetryCount = State.RetryCount + 1
        return false
    end

    local success = RunStage1ForWin()
    if not success then
        State.RetryCount = State.RetryCount + 1
    end

    if State.QuestData.wins >= 3 then
        RestoreOriginalSpeed()
        State.StatusText = "3/3 wins completed! Returning to Builderman..."
        if EnsureInCottage(6) then
            TalkToBuilderman(3)
        end
        return true
    end
    return false
end

local function FindCheapestEligibleItem()
    local okItems, list = pcall(itemsSync.getItems)
    if not (okItems and type(list) == "table") then
        return nil
    end

    local bestKey, bestTier, bestPoints = nil, nil, math.huge
    for _, entry in ipairs(list) do
        local okElig, elig = pcall(xmasRecycle.isEligible, entry)
        if okElig and elig == true then
            local key = entry.key or entry.Key or entry.itemKey or entry[1]
            local tier = tonumber(entry.tier or entry.Tier or entry[2]) or 0
            -- Fallback using hoisted Items config module if entry format is packed
            if ItemsConfig then
                if type(ItemsConfig.KeyOf) == "function" then
                    key = ItemsConfig.KeyOf(entry)
                end
                if type(ItemsConfig.TierOf) == "function" then
                    tier = ItemsConfig.TierOf(entry)
                end
            end
            if type(key) == "string" then
                local pts = xmasRecycleLogic and xmasRecycleLogic.pointsOf(key, tier) or 999999
                if pts < bestPoints then
                    bestPoints = pts
                    bestKey = key
                    bestTier = tier
                end
            end
        end
    end

    if bestKey then
        return {
            itemKey = bestKey,
            tier = bestTier or 0,
            points = bestPoints,
        }
    end
    return nil
end

local function RunTaskDonations()
    State.CurrentPhase = "Task 4: Donate to Santa"
    if State.QuestData.donations >= 1 then
        State.StatusText = "Donation confirmed! Reporting to Builderman..."
        if EnsureInCottage(6) then
            TalkToBuilderman(3)
        end
        return true
    end

    State.StatusText = "Checking inventory for eligible spare item..."

    if not xmasRecycle.isOpen() then
        State.StatusText = "Fireplace recycling is currently closed."
        TalkToBuilderman(3)
        return false
    end

    local item = FindCheapestEligibleItem()
    if not item then
        State.StatusText = "Claiming Advent item days..."
        ClaimUnlockedAdventDays({ 7, 11, 17, 21 })
        item = FindCheapestEligibleItem()
    end

    if not item then
        State.StatusText = "No eligible spare item found (buy a Common item in Shop)."
        State.LastError = "Need 1 spare item in inventory to donate at fireplace."
        task.wait(2.0)
        return false
    end

    if not EnsureInCottage(6) then
        State.RetryCount = State.RetryCount + 1
        return false
    end

    -- Walk to fireplace inside Cottage without triggering camera shot modal
    local fpObj = xmasRecycleFireplace and xmasRecycleFireplace.find()
    if fpObj then
        local approachCf = xmasRecycleFireplace.approach(fpObj)
        State.StatusText = "Walking to Cottage fireplace..."
        MoveToPoint(approachCf.Position, 6, 14, { usePathfinding = true })
    end

    local _, hrp = GetCharacterParts()
    if not (hrp and xmasRecycle.isAtFireplace(hrp.Position)) then
        State.StatusText = "Teleporting to fireplace..."
        pcall(function()
            xmasRecycle.goToFireplace()
        end)
        local deadline = os.clock() + 4
        while Lifecycle.Alive and Lifecycle.Running and os.clock() < deadline do
            local _, curHrp = GetCharacterParts()
            if curHrp and xmasRecycle.isAtFireplace(curHrp.Position) then
                break
            end
            task.wait(0.1)
        end
    end

    State.StatusText = string.format("Donating %s (Tier %d) to Santa...", item.itemKey, item.tier)
    State.LastRecycleResult = nil
    ThrottleWait("recycle", 0.6)
    pcall(function()
        xmasRecycle.recycle({
            {
                itemKey = item.itemKey,
                tier = item.tier,
                count = 1,
            },
        })
    end)

    local confirmDeadline = os.clock() + 4.5
    while Lifecycle.Alive and Lifecycle.Running and os.clock() < confirmDeadline do
        if State.QuestData.donations >= 1 then
            break
        end
        if State.LastRecycleResult and State.LastRecycleResult.ok == true then
            task.wait(0.25)
            break
        end
        task.wait(0.1)
    end

    -- Exit fireplace camera screen if it opened
    if xmasRecycle.isRecycling() then
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        local inset = pg and pg:FindFirstChild("InsetGameUI")
        local screen = inset and inset:FindFirstChild("XmasRecycleScreen")
        if screen then
            for _, d in ipairs(screen:GetDescendants()) do
                if d:IsA("GuiButton") and (d.Name:lower():find("exit") or d.Name:lower():find("close") or d.Name:lower():find("back")) then
                    pcall(function()
                        if type(firesignal) == "function" then
                            firesignal(d.Activated)
                        end
                    end)
                end
            end
        end
        if xmasRecycle.isRecycling() then
            if type(xmasRecycle.stopRecycling) == "function" then
                pcall(xmasRecycle.stopRecycling)
            elseif type(xmasRecycle.exit) == "function" then
                pcall(xmasRecycle.exit)
            end
        end
    end

    if State.QuestData.donations >= 1 then
        State.StatusText = "Donation confirmed! Reporting to Builderman..."
        TalkToBuilderman(3)
        return true
    end

    State.RetryCount = State.RetryCount + 1
    return false
end

-- ============================================================================
-- 7. GAME-NATIVE GIFTSPLOSION UI (Theme / giftsplosion.Skins / BuildermanTracker)
-- ============================================================================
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
    if IsUiRootAccessible(CoreGui) then
        return CoreGui
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

-- Exact color & typography palette from ReplicatedStorage._FRAMEWORK.ui.components.giftsplosion.Skins & Theme
local PALETTE = {
    SkyTop = Color3.fromRGB(132, 214, 255),
    SkyBot = Color3.fromRGB(46, 132, 236),
    Outline = Color3.fromRGB(16, 23, 30),
    White = Color3.fromRGB(255, 255, 255),
    Ink = Color3.fromRGB(18, 74, 170),
    TagTop = Color3.fromRGB(255, 255, 255),
    TagBot = Color3.fromRGB(222, 236, 255),
    TitleTop = Color3.fromRGB(255, 255, 255),
    TitleMid = Color3.fromRGB(255, 244, 170),
    TitleBot = Color3.fromRGB(255, 196, 40),
    TitleOutline = Color3.fromRGB(96, 6, 20),
    GoldTop = Color3.fromRGB(255, 244, 190),
    GoldBot = Color3.fromRGB(255, 190, 40),
    GoldInk = Color3.fromRGB(70, 40, 6),
    Track = Color3.fromRGB(24, 20, 60),
    SnowTop = Color3.fromRGB(255, 255, 255),
    SnowBot = Color3.fromRGB(214, 224, 238),
    SnowInk = Color3.fromRGB(28, 42, 68),
    RedTop = Color3.fromRGB(236, 84, 100),
    RedBot = Color3.fromRGB(176, 24, 44),
    DoneTop = Color3.fromRGB(136, 234, 112),
    DoneBot = Color3.fromRGB(38, 166, 66),
    DoneRim = Color3.fromRGB(222, 255, 212),
    WaitTop = Color3.fromRGB(150, 172, 204),
    WaitBot = Color3.fromRGB(104, 126, 164),
    WaitRim = Color3.fromRGB(206, 220, 240),
    Goals = {
        points = { top = Color3.fromRGB(255, 138, 110), bot = Color3.fromRGB(232, 66, 58), rim = Color3.fromRGB(255, 222, 212), icon = "rbxassetid://118504755479577", title = "Decorate Tree", goal = 10 },
        gifts = { top = Color3.fromRGB(255, 138, 206), bot = Color3.fromRGB(226, 60, 158), rim = Color3.fromRGB(255, 220, 240), icon = "rbxassetid://99672151618270", title = "Cottage Gifts", goal = 3 },
        wins = { top = Color3.fromRGB(255, 206, 84), bot = Color3.fromRGB(245, 140, 22), rim = Color3.fromRGB(255, 242, 204), icon = "rbxassetid://133477556172541", title = "Hit Win Buttons", goal = 3 },
        donations = { top = Color3.fromRGB(190, 136, 255), bot = Color3.fromRGB(124, 66, 226), rim = Color3.fromRGB(236, 220, 255), icon = "rbxassetid://129519577077045", title = "Donate to Santa", goal = 1 },
    },
}

local FontDisplay = Font.new("rbxasset://fonts/families/FredokaOne.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
local FontBody = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
local FontMedium = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal)

local UIRefs = {}

local function AddCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = radius
    c.Parent = parent
    return c
end

local function AddStroke(parent, color, thickness, mode)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thickness
    if mode then
        s.BorderStrokePosition = mode
    end
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

local function AddTextStroke(parent, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thickness
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
    s.Parent = parent
    return s
end

local function AddGradient(parent, topColor, botColor, rotation)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(topColor, botColor)
    g.Rotation = rotation or 90
    g.Parent = parent
    return g
end

local RefreshUI

local function BuildUI()
    local uiRoot = ResolveUiRoot()
    for _, container in ipairs({ uiRoot, LocalPlayer:FindFirstChild("PlayerGui") }) do
        if typeof(container) == "Instance" then
            pcall(function()
                local old = container:FindFirstChild(GUI_NAME)
                if old then
                    old:Destroy()
                end
            end)
        end
    end

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = GUI_NAME
    screenGui.ResetOnSpawn = false
    screenGui.DisplayOrder = 999
    screenGui.IgnoreGuiInset = true
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    local okParent = pcall(function()
        screenGui.Parent = uiRoot
    end)
    if not okParent then
        screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end
    Lifecycle.ScreenGui = screenGui

    local CARD_W, CARD_H = 310, 414
    local PILL_W, PILL_H = 212, 38

    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "GiftsplosionPanel"
    mainFrame.AnchorPoint = Vector2.new(1, 0.5)
    mainFrame.Position = UDim2.new(Settings.PosXScale, Settings.PosXOffset, Settings.PosYScale, Settings.PosYOffset)
    mainFrame.Size = Settings.Minimized and UDim2.fromOffset(PILL_W, PILL_H) or UDim2.fromOffset(CARD_W, CARD_H)
    mainFrame.BackgroundColor3 = PALETTE.White
    mainFrame.Active = true
    mainFrame.ClipsDescendants = false
    mainFrame.Parent = screenGui
    AddCorner(mainFrame, UDim.new(0, 14))
    AddGradient(mainFrame, PALETTE.SkyTop, PALETTE.SkyBot, 90)
    AddStroke(mainFrame, PALETTE.Outline, 3, Enum.BorderStrokePosition.Outer)

    -- Inner frosted rim frame
    local innerRim = Instance.new("Frame")
    innerRim.Name = "InnerRim"
    innerRim.Size = UDim2.fromScale(1, 1)
    innerRim.BackgroundTransparency = 1
    innerRim.ZIndex = 2
    innerRim.Parent = mainFrame
    AddCorner(innerRim, UDim.new(0, 14))
    AddStroke(innerRim, PALETTE.White, 2, Enum.BorderStrokePosition.Inner)

    -- Responsive UIScale + Viewport Clamp
    local uiScale = Instance.new("UIScale")
    uiScale.Parent = mainFrame

    local function ClampPanelToViewport()
        local cam = Workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
        if vp.X <= 0 or vp.Y <= 0 then
            return
        end
        local s = uiScale.Scale
        local curW = (Settings.Minimized and PILL_W or CARD_W) * s
        local curH = (Settings.Minimized and PILL_H or CARD_H) * s
        local rawX = mainFrame.Position.X.Scale * vp.X + mainFrame.Position.X.Offset
        local rawY = mainFrame.Position.Y.Scale * vp.Y + mainFrame.Position.Y.Offset
        local minX, maxX = curW + 8, vp.X - 8
        local minY, maxY = curH * 0.5 + 8, vp.Y - curH * 0.5 - 8
        local clampedX = (minX < maxX) and math.clamp(rawX, minX, maxX) or vp.X * 0.5
        local clampedY = (minY < maxY) and math.clamp(rawY, minY, maxY) or vp.Y * 0.5
        mainFrame.Position = UDim2.fromScale(clampedX / vp.X, clampedY / vp.Y)
    end

    local function UpdateScale()
        local cam = Workspace.CurrentCamera
        if not cam then
            return
        end
        local vp = cam.ViewportSize
        local s = math.clamp(math.min(vp.X / 1280, vp.Y / 720), 0.68, 1.15)
        if vp.Y < 500 then
            s = math.clamp(vp.Y / 540, 0.62, 0.85)
        end
        uiScale.Scale = s
        ClampPanelToViewport()
    end
    UpdateScale()
    local function BindCameraViewport(cam)
        if Lifecycle.ViewportConn then
            pcall(function()
                Lifecycle.ViewportConn:Disconnect()
            end)
            Lifecycle.ViewportConn = nil
        end
        if cam then
            Lifecycle.ViewportConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateScale)
        end
    end
    BindCameraViewport(Workspace.CurrentCamera)
    TrackConn(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
        BindCameraViewport(Workspace.CurrentCamera)
        UpdateScale()
    end))

    -- Subtle stud texture overlay matching Theme.textures.stud
    local studBg = Instance.new("ImageLabel")
    studBg.Name = "StudOverlay"
    studBg.Size = UDim2.fromScale(1, 1)
    studBg.BackgroundTransparency = 1
    studBg.Image = "rbxassetid://106467099323886"
    studBg.ImageTransparency = 0.88
    studBg.ScaleType = Enum.ScaleType.Tile
    studBg.TileSize = UDim2.fromOffset(36, 36)
    studBg.ZIndex = 1
    studBg.Parent = mainFrame
    AddCorner(studBg, UDim.new(0, 14))

    -- Top snow-cap accent matching BuildermanTracker
    local snowCap = Instance.new("ImageLabel")
    snowCap.Name = "SnowCap"
    snowCap.AnchorPoint = Vector2.new(0.5, 0.5)
    snowCap.Position = UDim2.new(0.5, 0, 0, -2)
    snowCap.Size = UDim2.new(0.95, 0, 0, 26)
    snowCap.BackgroundTransparency = 1
    snowCap.Image = "rbxassetid://89805712405304"
    snowCap.ScaleType = Enum.ScaleType.Stretch
    snowCap.ZIndex = 3
    snowCap.Parent = mainFrame

    -- Header Bar (always visible in both expanded & pill mode)
    local header = Instance.new("Frame")
    header.Name = "Header"
    header.Size = UDim2.new(1, 0, 0, 44)
    header.BackgroundTransparency = 1
    header.ZIndex = 5
    header.Parent = mainFrame

    -- Gold-rimmed Builderman Portrait
    local faceFrame = Instance.new("Frame")
    faceFrame.Name = "BuildermanFace"
    faceFrame.AnchorPoint = Vector2.new(0, 0.5)
    faceFrame.Position = UDim2.new(0, 8, 0.5, 0)
    faceFrame.Size = UDim2.fromOffset(34, 34)
    faceFrame.BackgroundColor3 = PALETTE.White
    faceFrame.ZIndex = 6
    faceFrame.Parent = header
    AddCorner(faceFrame, UDim.new(1, 0))
    AddGradient(faceFrame, PALETTE.GoldTop, PALETTE.GoldBot, 90)
    AddStroke(faceFrame, PALETTE.Outline, 2, Enum.BorderStrokePosition.Outer)

    local portrait = Instance.new("ImageLabel")
    portrait.AnchorPoint = Vector2.new(0.5, 0.5)
    portrait.Position = UDim2.fromScale(0.5, 0.5)
    portrait.Size = UDim2.fromScale(0.86, 0.86)
    portrait.BackgroundTransparency = 1
    portrait.Image = "rbxthumb://type=AvatarHeadShot&id=156&w=150&h=150"
    portrait.ZIndex = 7
    portrait.Parent = faceFrame
    AddCorner(portrait, UDim.new(1, 0))

    -- Title Text (Expanded)
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "Title"
    titleLabel.Position = UDim2.new(0, 48, 0, 4)
    titleLabel.Size = UDim2.new(1, -92, 0, 20)
    titleLabel.BackgroundTransparency = 1
    titleLabel.FontFace = FontDisplay
    titleLabel.Text = "GIFTSPLOSION UGC"
    titleLabel.TextColor3 = PALETTE.White
    titleLabel.TextSize = 16
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.ZIndex = 6
    titleLabel.Parent = header
    local titleGrad = Instance.new("UIGradient")
    titleGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, PALETTE.TitleTop),
        ColorSequenceKeypoint.new(0.45, PALETTE.TitleMid),
        ColorSequenceKeypoint.new(1, PALETTE.TitleBot),
    })
    titleGrad.Rotation = 90
    titleGrad.Parent = titleLabel
    AddTextStroke(titleLabel, PALETTE.TitleOutline, 1.8)

    local subLabel = Instance.new("TextLabel")
    subLabel.Name = "Subtitle"
    subLabel.Position = UDim2.new(0, 48, 0, 23)
    subLabel.Size = UDim2.new(1, -92, 0, 15)
    subLabel.BackgroundTransparency = 1
    subLabel.FontFace = FontBody
    subLabel.Text = "Plus 1 Keyboard Glasses"
    subLabel.TextColor3 = PALETTE.White
    subLabel.TextSize = 11
    subLabel.TextXAlignment = Enum.TextXAlignment.Left
    subLabel.ZIndex = 6
    subLabel.Parent = header
    AddTextStroke(subLabel, PALETTE.Outline, 1.2)

    -- Pill Text (Minimized)
    local pillLabel = Instance.new("TextLabel")
    pillLabel.Name = "PillText"
    pillLabel.Position = UDim2.new(0, 46, 0, 0)
    pillLabel.Size = UDim2.new(1, -86, 1, 0)
    pillLabel.BackgroundTransparency = 1
    pillLabel.FontFace = FontDisplay
    pillLabel.Text = "Giftsplosion · 0%"
    pillLabel.TextColor3 = PALETTE.White
    pillLabel.TextSize = 13
    pillLabel.TextXAlignment = Enum.TextXAlignment.Left
    pillLabel.ZIndex = 6
    pillLabel.Visible = false
    pillLabel.Parent = header
    AddTextStroke(pillLabel, PALETTE.TitleOutline, 1.4)

    -- Minimize Button (Snow Pill matching BuildermanTracker.Hide)
    local minBtn = Instance.new("TextButton")
    minBtn.Name = "MinimizeBtn"
    minBtn.AnchorPoint = Vector2.new(1, 0.5)
    minBtn.Position = UDim2.new(1, -8, 0.5, 0)
    minBtn.Size = UDim2.fromOffset(26, 26)
    minBtn.BackgroundColor3 = PALETTE.White
    minBtn.FontFace = FontDisplay
    minBtn.Text = Settings.Minimized and "+" or "–"
    minBtn.TextColor3 = PALETTE.SnowInk
    minBtn.TextSize = 16
    minBtn.AutoButtonColor = true
    minBtn.ZIndex = 7
    minBtn.Parent = header
    AddCorner(minBtn, UDim.new(1, 0))
    AddGradient(minBtn, PALETTE.SnowTop, PALETTE.SnowBot, 90)
    AddStroke(minBtn, PALETTE.Outline, 2, Enum.BorderStrokePosition.Outer)

    -- Content Container
    local content = Instance.new("Frame")
    content.Name = "Content"
    content.Position = UDim2.new(0, 10, 0, 46)
    content.Size = UDim2.new(1, -20, 1, -54)
    content.BackgroundTransparency = 1
    content.ZIndex = 5
    content.Visible = not Settings.Minimized
    content.Parent = mainFrame

    -- Credit Tag (Frost Tag matching EventTag)
    local creditTag = Instance.new("Frame")
    creditTag.Size = UDim2.new(1, 0, 0, 22)
    creditTag.BackgroundColor3 = PALETTE.White
    creditTag.ZIndex = 5
    creditTag.Parent = content
    AddCorner(creditTag, UDim.new(0.5, 0))
    AddGradient(creditTag, PALETTE.TagTop, PALETTE.TagBot, 90)
    AddStroke(creditTag, PALETTE.Outline, 1.8, Enum.BorderStrokePosition.Outer)

    local creditLbl = Instance.new("TextLabel")
    creditLbl.Size = UDim2.fromScale(1, 1)
    creditLbl.BackgroundTransparency = 1
    creditLbl.FontFace = FontBody
    creditLbl.Text = "YouTube: @FhriiXPloit  |  Badge #420046184979012"
    creditLbl.TextColor3 = PALETTE.Ink
    creditLbl.TextSize = 10
    creditLbl.ZIndex = 6
    creditLbl.Parent = creditTag

    -- Weighted Progress Bar
    local progTrack = Instance.new("Frame")
    progTrack.Position = UDim2.new(0, 0, 0, 28)
    progTrack.Size = UDim2.new(1, 0, 0, 18)
    progTrack.BackgroundColor3 = PALETTE.Track
    progTrack.ZIndex = 5
    progTrack.Parent = content
    AddCorner(progTrack, UDim.new(0.5, 0))
    AddStroke(progTrack, PALETTE.Outline, 2, Enum.BorderStrokePosition.Outer)

    local progFill = Instance.new("Frame")
    progFill.Size = UDim2.fromScale(0, 1)
    progFill.BackgroundColor3 = PALETTE.White
    progFill.ZIndex = 6
    progFill.Parent = progTrack
    AddCorner(progFill, UDim.new(0.5, 0))
    local progFillGrad = AddGradient(progFill, PALETTE.GoldTop, PALETTE.GoldBot, 90)

    local progText = Instance.new("TextLabel")
    progText.Size = UDim2.fromScale(1, 1)
    progText.BackgroundTransparency = 1
    progText.FontFace = FontBody
    progText.Text = "0% Complete"
    progText.TextColor3 = PALETTE.White
    progText.TextSize = 11
    progText.ZIndex = 7
    progText.Parent = progTrack
    AddTextStroke(progText, PALETTE.Outline, 1.3)

    -- 4 Color-Coded Milestone Cards (2x2 Grid)
    local gridFrame = Instance.new("Frame")
    gridFrame.Position = UDim2.new(0, 0, 0, 52)
    gridFrame.Size = UDim2.new(1, 0, 0, 132)
    gridFrame.BackgroundTransparency = 1
    gridFrame.ZIndex = 5
    gridFrame.Parent = content

    local gridLayout = Instance.new("UIGridLayout")
    gridLayout.CellSize = UDim2.new(0.5, -4, 0, 62)
    gridLayout.CellPadding = UDim2.fromOffset(8, 8)
    gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
    gridLayout.Parent = gridFrame

    local goalOrder = { "points", "gifts", "wins", "donations" }
    local goalCards = {}

    for idx, id in ipairs(goalOrder) do
        local spec = PALETTE.Goals[id]
        local card = Instance.new("Frame")
        card.Name = "Goal_" .. id
        card.LayoutOrder = idx
        card.BackgroundColor3 = PALETTE.White
        card.ZIndex = 5
        card.Parent = gridFrame
        AddCorner(card, UDim.new(0, 10))
        local cardGrad = AddGradient(card, spec.top, spec.bot, 90)
        AddStroke(card, PALETTE.Outline, 2, Enum.BorderStrokePosition.Outer)

        local rim = Instance.new("Frame")
        rim.Size = UDim2.fromScale(1, 1)
        rim.BackgroundTransparency = 1
        rim.ZIndex = 6
        rim.Parent = card
        AddCorner(rim, UDim.new(0, 10))
        local rimStroke = AddStroke(rim, spec.rim, 1.5, Enum.BorderStrokePosition.Inner)

        local icon = Instance.new("ImageLabel")
        icon.Position = UDim2.new(0, 6, 0.5, -15)
        icon.Size = UDim2.fromOffset(30, 30)
        icon.BackgroundTransparency = 1
        icon.Image = spec.icon
        icon.ScaleType = Enum.ScaleType.Fit
        icon.ZIndex = 7
        icon.Parent = card

        local nameLbl = Instance.new("TextLabel")
        nameLbl.Position = UDim2.new(0, 40, 0, 6)
        nameLbl.Size = UDim2.new(1, -44, 0, 16)
        nameLbl.BackgroundTransparency = 1
        nameLbl.FontFace = FontBody
        nameLbl.Text = spec.title
        nameLbl.TextColor3 = PALETTE.White
        nameLbl.TextSize = 11
        nameLbl.TextXAlignment = Enum.TextXAlignment.Left
        nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
        nameLbl.ZIndex = 7
        nameLbl.Parent = card
        AddTextStroke(nameLbl, PALETTE.Outline, 1.2)

        local countLbl = Instance.new("TextLabel")
        countLbl.Position = UDim2.new(0, 40, 0, 23)
        countLbl.Size = UDim2.new(1, -44, 0, 18)
        countLbl.BackgroundTransparency = 1
        countLbl.FontFace = FontDisplay
        countLbl.Text = "0/" .. tostring(spec.goal)
        countLbl.TextColor3 = PALETTE.White
        countLbl.TextSize = 14
        countLbl.TextXAlignment = Enum.TextXAlignment.Left
        countLbl.ZIndex = 7
        countLbl.Parent = card
        AddTextStroke(countLbl, PALETTE.Outline, 1.4)

        local tagLbl = Instance.new("TextLabel")
        tagLbl.Position = UDim2.new(0, 40, 0, 42)
        tagLbl.Size = UDim2.new(1, -44, 0, 14)
        tagLbl.BackgroundTransparency = 1
        tagLbl.FontFace = FontMedium
        tagLbl.Text = "PENDING"
        tagLbl.TextColor3 = PALETTE.White
        tagLbl.TextSize = 10
        tagLbl.TextXAlignment = Enum.TextXAlignment.Left
        tagLbl.ZIndex = 7
        tagLbl.Parent = card
        AddTextStroke(tagLbl, PALETTE.Outline, 1)

        goalCards[id] = {
            card = card,
            grad = cardGrad,
            rim = rimStroke,
            count = countLbl,
            tag = tagLbl,
            spec = spec,
        }
    end

    -- Status Box
    local statusBox = Instance.new("Frame")
    statusBox.Position = UDim2.new(0, 0, 0, 192)
    statusBox.Size = UDim2.new(1, 0, 0, 44)
    statusBox.BackgroundColor3 = PALETTE.Track
    statusBox.BackgroundTransparency = 0.2
    statusBox.ZIndex = 5
    statusBox.Parent = content
    AddCorner(statusBox, UDim.new(0, 10))
    AddStroke(statusBox, PALETTE.Outline, 2, Enum.BorderStrokePosition.Outer)

    local statusLbl = Instance.new("TextLabel")
    statusLbl.Position = UDim2.new(0, 8, 0, 4)
    statusLbl.Size = UDim2.new(1, -16, 1, -8)
    statusLbl.BackgroundTransparency = 1
    statusLbl.FontFace = FontMedium
    statusLbl.Text = "Ready."
    statusLbl.TextColor3 = PALETTE.White
    statusLbl.TextSize = 11
    statusLbl.TextWrapped = true
    statusLbl.TextXAlignment = Enum.TextXAlignment.Left
    statusLbl.TextYAlignment = Enum.TextYAlignment.Top
    statusLbl.ZIndex = 6
    statusLbl.Parent = statusBox

    -- Primary Start/Stop Button
    local mainBtn = Instance.new("TextButton")
    mainBtn.Name = "ToggleAutoBtn"
    mainBtn.Position = UDim2.new(0, 0, 0, 244)
    mainBtn.Size = UDim2.new(1, 0, 0, 38)
    mainBtn.BackgroundColor3 = PALETTE.White
    mainBtn.FontFace = FontDisplay
    mainBtn.Text = "Start Auto Quest"
    mainBtn.TextColor3 = PALETTE.GoldInk
    mainBtn.TextSize = 15
    mainBtn.ZIndex = 6
    mainBtn.Parent = content
    AddCorner(mainBtn, UDim.new(0.5, 0))
    local mainBtnGrad = AddGradient(mainBtn, PALETTE.GoldTop, PALETTE.GoldBot, 90)
    AddStroke(mainBtn, PALETTE.Outline, 2.2, Enum.BorderStrokePosition.Outer)
    local mainBtnTextStroke = AddTextStroke(mainBtn, PALETTE.Outline, 1.6)
    mainBtnTextStroke.Enabled = false

    -- Quick Action Buttons Row
    local quickRow = Instance.new("Frame")
    quickRow.Position = UDim2.new(0, 0, 0, 288)
    quickRow.Size = UDim2.new(1, 0, 0, 30)
    quickRow.BackgroundTransparency = 1
    quickRow.ZIndex = 5
    quickRow.Parent = content

    local function MakeQuickBtn(text, xScale, xOffset)
        local b = Instance.new("TextButton")
        b.Position = UDim2.new(xScale, xOffset, 0, 0)
        b.Size = UDim2.new(0.5, -4, 1, 0)
        b.BackgroundColor3 = PALETTE.White
        b.FontFace = FontBody
        b.Text = text
        b.TextColor3 = PALETTE.SnowInk
        b.TextSize = 11
        b.ZIndex = 6
        b.Parent = quickRow
        AddCorner(b, UDim.new(0.5, 0))
        AddGradient(b, PALETTE.SnowTop, PALETTE.SnowBot, 90)
        AddStroke(b, PALETTE.Outline, 1.8, Enum.BorderStrokePosition.Outer)
        return b
    end

    local visitBtn = MakeQuickBtn("Visit Builderman", 0, 0)
    local adventBtn = MakeQuickBtn("Claim Advent", 0.5, 4)

    -- Persistent Settings Toggles
    local function MakeToggle(labelText, yPos, initialState, onToggle)
        local row = Instance.new("TextButton")
        row.Position = UDim2.new(0, 0, 0, yPos)
        row.Size = UDim2.new(1, 0, 0, 20)
        row.BackgroundTransparency = 1
        row.Text = ""
        row.ZIndex = 6
        row.Parent = content

        local box = Instance.new("Frame")
        box.AnchorPoint = Vector2.new(0, 0.5)
        box.Position = UDim2.new(0, 2, 0.5, 0)
        box.Size = UDim2.fromOffset(16, 16)
        box.BackgroundColor3 = PALETTE.White
        box.ZIndex = 6
        box.Parent = row
        AddCorner(box, UDim.new(0, 5))
        local boxGrad = AddGradient(box, initialState and PALETTE.DoneTop or PALETTE.WaitTop, initialState and PALETTE.DoneBot or PALETTE.WaitBot, 90)
        AddStroke(box, PALETTE.Outline, 1.5, Enum.BorderStrokePosition.Outer)

        local checkLbl = Instance.new("TextLabel")
        checkLbl.Size = UDim2.fromScale(1, 1)
        checkLbl.BackgroundTransparency = 1
        checkLbl.FontFace = FontBody
        checkLbl.Text = initialState and "✓" or ""
        checkLbl.TextColor3 = PALETTE.White
        checkLbl.TextSize = 12
        checkLbl.ZIndex = 7
        checkLbl.Parent = box

        local lbl = Instance.new("TextLabel")
        lbl.Position = UDim2.new(0, 24, 0, 0)
        lbl.Size = UDim2.new(1, -24, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.FontFace = FontBody
        lbl.Text = labelText
        lbl.TextColor3 = PALETTE.White
        lbl.TextSize = 11
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.ZIndex = 6
        lbl.Parent = row
        AddTextStroke(lbl, PALETTE.Outline, 1.1)

        local cur = initialState
        TrackConn(row.Activated:Connect(function()
            cur = not cur
            boxGrad.Color = ColorSequence.new(cur and PALETTE.DoneTop or PALETTE.WaitTop, cur and PALETTE.DoneBot or PALETTE.WaitBot)
            checkLbl.Text = cur and "✓" or ""
            onToggle(cur)
        end))
    end

    MakeToggle("Auto-Start on Execute", 322, Settings.AutoStart, function(v)
        Settings.AutoStart = v
        SaveSettings()
    end)

    MakeToggle("Cap Stage 1 Speed (40)", 344, Settings.CapStageSpeed, function(v)
        Settings.CapStageSpeed = v
        SaveSettings()
        if not v then
            RestoreOriginalSpeed()
        end
    end)

    -- Minimize / Collapse behavior
    local function ApplyCollapsedState()
        local isMin = Settings.Minimized
        content.Visible = not isMin
        titleLabel.Visible = not isMin
        subLabel.Visible = not isMin
        pillLabel.Visible = isMin
        snowCap.Visible = not isMin
        minBtn.Text = isMin and "+" or "–"
        mainFrame.Size = isMin and UDim2.fromOffset(PILL_W, PILL_H) or UDim2.fromOffset(CARD_W, CARD_H)
        header.Size = isMin and UDim2.new(1, 0, 1, 0) or UDim2.new(1, 0, 0, 44)
        faceFrame.Size = isMin and UDim2.fromOffset(26, 26) or UDim2.fromOffset(34, 34)
        ClampPanelToViewport()
    end
    ApplyCollapsedState()

    TrackConn(minBtn.Activated:Connect(function()
        Settings.Minimized = not Settings.Minimized
        ApplyCollapsedState()
        SaveSettings()
    end))

    -- Draggable Header with Safe Viewport Clamp & Scale-Relative Persistence
    local dragging = false
    local movedDuringDrag = false
    local dragStart, startPos
    TrackConn(header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            movedDuringDrag = false
            dragStart = input.Position
            startPos = mainFrame.Position
        end
    end))
    TrackConn(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            if delta.Magnitude < 3 and not movedDuringDrag then
                return
            end
            movedDuringDrag = true
            local cam = Workspace.CurrentCamera
            local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
            local s = uiScale.Scale
            local curW = (Settings.Minimized and PILL_W or CARD_W) * s
            local curH = (Settings.Minimized and PILL_H or CARD_H) * s
            local rawX = startPos.X.Scale * vp.X + startPos.X.Offset + delta.X
            local rawY = startPos.Y.Scale * vp.Y + startPos.Y.Offset + delta.Y

            -- MainFrame has AnchorPoint (1, 0.5)
            local minX, maxX = curW + 8, vp.X - 8
            local minY, maxY = curH * 0.5 + 8, vp.Y - curH * 0.5 - 8
            local clampedX = (minX < maxX) and math.clamp(rawX, minX, maxX) or vp.X * 0.5
            local clampedY = (minY < maxY) and math.clamp(rawY, minY, maxY) or vp.Y * 0.5

            mainFrame.Position = UDim2.fromScale(clampedX / vp.X, clampedY / vp.Y)
        end
    end))
    TrackConn(UserInputService.InputEnded:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            dragging = false
            if movedDuringDrag then
                Settings.PosXScale = mainFrame.Position.X.Scale
                Settings.PosXOffset = 0
                Settings.PosYScale = mainFrame.Position.Y.Scale
                Settings.PosYOffset = 0
                SaveSettings()
            end
        end
    end))

    UIRefs = {
        mainFrame = mainFrame,
        pillLabel = pillLabel,
        progFill = progFill,
        progFillGrad = progFillGrad,
        progText = progText,
        goalCards = goalCards,
        statusLbl = statusLbl,
        mainBtn = mainBtn,
        mainBtnGrad = mainBtnGrad,
        mainBtnTextStroke = mainBtnTextStroke,
        visitBtn = visitBtn,
        adventBtn = adventBtn,
    }

    TrackConn(visitBtn.Activated:Connect(function()
        task.spawn(function()
            ThrottleWait("visit", 3.15)
            pcall(function()
                xmasBuildermanQuest.remotes.visit:fire()
            end)
        end)
    end))

    local adventClaimBusy = false
    TrackConn(adventBtn.Activated:Connect(function()
        if adventClaimBusy then
            return
        end
        adventClaimBusy = true
        task.spawn(function()
            local ok, err = pcall(ClaimUnlockedAdventDays, { 2, 9, 10, 15, 19, 4, 12, 23, 7, 11, 17, 21, 3, 18 }, true)
            if not ok then
                State.LastError = tostring(err)
            end
            adventClaimBusy = false
            RefreshUI()
        end)
    end))
end

RefreshUI = function()
    if not (UIRefs.mainFrame and UIRefs.mainFrame.Parent) then
        return
    end
    local pts = math.min(GetTreePointsSafe(), 10)
    local gifts = math.min(State.QuestData.gifts, 3)
    local wins = math.min(State.QuestData.wins, 3)
    local dons = math.min(State.QuestData.donations, 1)

    if State.QuestDone then
        pts, gifts, wins, dons = 10, 3, 3, 1
    end

    local pct = math.floor(((0.25 * (pts / 10)) + (0.25 * (gifts / 3)) + (0.35 * (wins / 3)) + (0.15 * (dons / 1))) * 100 + 0.5)
    if State.QuestDone then
        pct = 100
    end

    UIRefs.progFill.Size = UDim2.fromScale(math.clamp(pct / 100, 0, 1), 1)
    UIRefs.progText.Text = string.format("%d%% Complete%s", pct, State.BadgeOwned and " · Badge Verified ✓" or "")
    UIRefs.pillLabel.Text = State.BadgeOwned and "🎁 Badge Earned!" or string.format("🎁 Giftsplosion · %d%%", pct)

    if State.QuestDone or State.BadgeOwned then
        UIRefs.progFillGrad.Color = ColorSequence.new(PALETTE.DoneTop, PALETTE.DoneBot)
    else
        UIRefs.progFillGrad.Color = ColorSequence.new(PALETTE.GoldTop, PALETTE.GoldBot)
    end

    local vals = { points = pts, gifts = gifts, wins = wins, donations = dons }
    for id, cardObj in pairs(UIRefs.goalCards) do
        local cur = vals[id] or 0
        local goal = cardObj.spec.goal
        cardObj.count.Text = string.format("%d/%d", cur, goal)

        if cur >= goal or State.QuestDone then
            cardObj.grad.Color = ColorSequence.new(PALETTE.DoneTop, PALETTE.DoneBot)
            cardObj.rim.Color = PALETTE.DoneRim
            cardObj.tag.Text = "✔ DONE"
        elseif State.QuestData.step == id then
            cardObj.grad.Color = ColorSequence.new(cardObj.spec.top, cardObj.spec.bot)
            cardObj.rim.Color = cardObj.spec.rim
            cardObj.tag.Text = "⚡ ACTIVE"
        else
            cardObj.grad.Color = ColorSequence.new(PALETTE.WaitTop, PALETTE.WaitBot)
            cardObj.rim.Color = PALETTE.WaitRim
            cardObj.tag.Text = "⏸ PENDING"
        end
    end

    local retrySuffix = (State.RetryCount > 0 and not State.QuestDone) and string.format(" (Retries: %d)", State.RetryCount) or ""
    UIRefs.statusLbl.Text = string.format("[%s] %s%s", State.CurrentPhase, State.StatusText, retrySuffix)

    if State.QuestDone and State.BadgeOwned then
        UIRefs.mainBtn.Text = "Completed · Glasses Unlocked!"
        UIRefs.mainBtn.TextColor3 = PALETTE.White
        UIRefs.mainBtnTextStroke.Enabled = true
        UIRefs.mainBtnGrad.Color = ColorSequence.new(PALETTE.DoneTop, PALETTE.DoneBot)
    elseif Lifecycle.Running then
        UIRefs.mainBtn.Text = "Stop Auto Quest"
        UIRefs.mainBtn.TextColor3 = PALETTE.White
        UIRefs.mainBtnTextStroke.Enabled = true
        UIRefs.mainBtnGrad.Color = ColorSequence.new(PALETTE.RedTop, PALETTE.RedBot)
    else
        UIRefs.mainBtn.Text = "Start Auto Quest"
        UIRefs.mainBtn.TextColor3 = PALETTE.GoldInk
        UIRefs.mainBtnTextStroke.Enabled = false
        UIRefs.mainBtnGrad.Color = ColorSequence.new(PALETTE.GoldTop, PALETTE.GoldBot)
    end
end

-- ============================================================================
-- 8. MAIN AUTOMATION WORKER & CLEANUP
-- ============================================================================
local function RunAutomationLoop()
    if Lifecycle.Running then
        return
    end
    Lifecycle.Running = true
    State.RetryCount = 0
    State.StatusText = "Starting Giftsplosion quest automation..."
    RefreshUI()

    task.spawn(function()
        while Lifecycle.Alive and Lifecycle.Running do
            if game.PlaceId ~= EXPECTED_PLACE_ID then
                break
            end

            -- Refresh authoritative status
            if os.clock() - LastRemoteClock.requestStatus >= 2.2 then
                LastRemoteClock.requestStatus = os.clock()
                pcall(function()
                    xmasBuildermanQuest.remotes.requestStatus:fire()
                end)
            end

            if State.QuestDone then
                State.CurrentPhase = "Completed"
                if CheckBadgeAsync(true) then
                    State.StatusText = "Badge 'Helped Builderman !' verified! Plus 1 Keyboard Glasses unlocked."
                    Lifecycle.Running = false
                    RestoreOriginalSpeed()
                    RefreshUI()
                    break
                else
                    State.StatusText = "Quest complete! Waiting for badge 'Helped Builderman !'..."
                    RefreshUI()
                    task.wait(2.5)
                    continue
                end
            end

            if not (cottageEvent.isOpen() and cottageEvent.isResidentAround("Builderman")) then
                State.CurrentPhase = "Waiting"
                State.StatusText = "Builderman is not currently available at the Cottage."
                RefreshUI()
                task.wait(2)
                continue
            end

            if cottageEvent.isEventRunning() then
                State.CurrentPhase = "Paused"
                State.StatusText = "Waiting for active Cottage minigame to finish..."
                RefreshUI()
                task.wait(1.5)
                continue
            end

            if State.QuestData.isOff then
                State.StatusText = "Re-enabling Builderman quest tracker..."
                pcall(function()
                    xmasBuildermanQuest.remotes.setOff:fire(false)
                end)
                task.wait(0.8)
            end

            local step = State.QuestData.step
            if step == "" then
                State.CurrentPhase = "Accept Quest"
                State.StatusText = "Visiting Builderman to start Giftsplosion quest..."
                TalkToBuilderman(3)
            elseif step == "points" then
                RunTaskPoints()
            elseif step == "gifts" then
                RunTaskGifts()
            elseif step == "wins" then
                RunTaskWins()
            elseif step == "donations" then
                RunTaskDonations()
            else
                State.StatusText = "Syncing quest step (" .. tostring(step) .. ")..."
                TalkToBuilderman(2)
            end

            RefreshUI()
            task.wait(0.35)
        end

        RestoreOriginalSpeed()
        Lifecycle.Running = false
        RefreshUI()
    end)
end

Lifecycle.Cleanup = function()
    Lifecycle.Alive = false
    Lifecycle.Running = false
    RestoreOriginalSpeed()

    if Lifecycle.ActiveStageConn then
        pcall(function()
            Lifecycle.ActiveStageConn:Disconnect()
        end)
        Lifecycle.ActiveStageConn = nil
    end

    if Lifecycle.ViewportConn then
        pcall(function()
            Lifecycle.ViewportConn:Disconnect()
        end)
        Lifecycle.ViewportConn = nil
    end

    for _, conn in ipairs(Lifecycle.Connections) do
        pcall(function()
            conn:Disconnect()
        end)
    end
    table.clear(Lifecycle.Connections)

    for _, unsub in ipairs(Lifecycle.RemoUnsubs) do
        pcall(unsub)
    end
    table.clear(Lifecycle.RemoUnsubs)

    if Lifecycle.ScreenGui then
        pcall(function()
            Lifecycle.ScreenGui:Destroy()
        end)
        Lifecycle.ScreenGui = nil
    end
end

BuildUI()

TrackConn(UIRefs.mainBtn.Activated:Connect(function()
    if State.QuestDone and CheckBadgeAsync(true) then
        RefreshUI()
        return
    end
    if Lifecycle.Running then
        Lifecycle.Running = false
        RestoreOriginalSpeed()
        State.StatusText = "Stopped by user."
        RefreshUI()
    else
        RunAutomationLoop()
    end
end))

-- Periodic lightweight UI refresh loop
task.spawn(function()
    while Lifecycle.Alive do
        RefreshUI()
        task.wait(0.4)
    end
end)

task.spawn(function()
    CheckBadgeAsync(true)
    local syncDeadline = os.clock() + 1.0
    while Lifecycle.Alive and not (State.QuestDone and State.BadgeOwned) and os.clock() < syncDeadline do
        task.wait(0.1)
    end
    RefreshUI()
    if Lifecycle.Alive and Settings.AutoStart and not (State.QuestDone and State.BadgeOwned) then
        RunAutomationLoop()
    end
end)
