--[[
    Huss Valley - Giftsplosion ("HOLIDAY HELPERS") Free UGC Automation
    Author / Credit: @FhriiXPloit (YouTube)
    Target Game: Huss Valley (UniverseId: 10764627709, PlaceId: 107535308163741)
    Qualifying Reward: Badge 3563171839952548 ("Huss Valley's Giftsplosion") -> Giftsplosion Free UGC + Candy Cane Shiv
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local PathfindingService = game:GetService("PathfindingService")
local BadgeService = game:GetService("BadgeService")
local HttpService = game:GetService("HttpService")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    return
end

local SCRIPT_ID = "HV_Giftsplosion_UGC_Automation"
local GUI_NAME = "HV_Giftsplosion_UGC_Gui"
local SETTINGS_FILE = "HussValley_Giftsplosion_Settings.json"
local RENDER_BIND_NAME = "HV_Giftsplosion_Steer"
local BADGE_ID = 3563171839952548
local EXPECTED_UNIVERSE_ID = 10764627709

-- Single-instance teardown for clean hot-reload
do
    local prev = _G[SCRIPT_ID]
    if type(prev) == "table" and type(prev.Cleanup) == "function" then
        pcall(prev.Cleanup)
    end
end

-- Game & module validation
if game.GameId ~= 0 and game.GameId ~= EXPECTED_UNIVERSE_ID then
    local chickenCheck = ReplicatedStorage:FindFirstChild("ChickenOrHero")
    local gameCheck = chickenCheck and chickenCheck:FindFirstChild("Game")
    if not (gameCheck and gameCheck:FindFirstChild("WinterEvent")) then
        warn("[HV Giftsplosion] Current experience is not Huss Valley.")
        return
    end
end

local ChickenOrHero = ReplicatedStorage:WaitForChild("ChickenOrHero", 20)
if not ChickenOrHero then
    warn("[HV Giftsplosion] ChickenOrHero folder not found.")
    return
end

local GameFolder = ChickenOrHero:WaitForChild("Game", 15)
local PresentationFolder = ChickenOrHero:WaitForChild("Presentation", 15)
if not (GameFolder and PresentationFolder) then
    warn("[HV Giftsplosion] Required game folders missing.")
    return
end

local WinterEventMod = require(GameFolder:WaitForChild("WinterEvent", 15))
local SantaRideMod = require(GameFolder:WaitForChild("SantaRide", 15))
local RescueConfig = require(GameFolder:WaitForChild("RescueConfig", 15))
local Session = GameFolder:WaitForChild("Session", 15)
local WinterEventRemote = GameFolder:WaitForChild("WinterEventRemote", 15)
local SantaRideRemote = GameFolder:WaitForChild("SantaRideRemote", 15)
local RescueEvent = GameFolder:WaitForChild("RescueEvent", 15)
local PlayerPreferences = GameFolder:FindFirstChild("PlayerPreferences") or GameFolder:WaitForChild("PlayerPreferences", 5)

local ParticipantDirectory = require(PresentationFolder:WaitForChild("ParticipantDirectory", 15))
local HudNavigation = require(PresentationFolder:WaitForChild("HudNavigation", 15))

local HVUI = ReplicatedStorage:FindFirstChild("HVUI")
local HVTheme = HVUI and HVUI:FindFirstChild("Theme") and require(HVUI.Theme) or nil
local HVWinterScreen = HVUI and HVUI:FindFirstChild("Screens") and HVUI.Screens:FindFirstChild("WinterEvent") and require(HVUI.Screens.WinterEvent) or nil

if not (WinterEventMod and SantaRideMod and RescueConfig and Session and WinterEventRemote and SantaRideRemote and RescueEvent) then
    warn("[HV Giftsplosion] Missing required WinterEvent/SantaRide/Rescue modules or remotes.")
    return
end

-- Lifecycle & connection registry
local Runtime = {
    Alive = true,
    Connections = {},
    Gui = nil,
    StatusText = "Initializing...",
    LastError = "",
    SteerTarget = nil,
    SteerActive = false,
    WasSteering = false,
    NavWaypoints = nil,
    NavWaypointIdx = 1,
    NavTargetPos = nil,
    NavComputedAt = 0,
    LastPos = nil,
    StuckTime = 0,
    LastRescueBeginAt = 0,
    RescueCancelledTarget = nil,
    RescueCancelledAt = 0,
    RescueJoinReason = nil,
    RescueJoinAt = 0,
    LastAfkToggleAt = 0,
    LastJoinRescueAt = 0,
    LastClaimAt = 0,
    LastStateSyncAt = 0,
    LastBadgeCheckAt = 0,
    ViewportConn = nil,
    TargetCooldowns = {},
}

local function TrackConn(conn)
    if conn then
        table.insert(Runtime.Connections, conn)
    end
    return conn
end

-- Persistent settings
local DefaultSettings = {
    AutoAll = true,
    AutoDelivery = true,
    AutoRescue = true,
    AutoClaim = true,
    SafeEvasion = true,
    Minimized = false,
}

local Settings = {}
for k, v in pairs(DefaultSettings) do
    Settings[k] = v
end

local function LoadSettings()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then
        return
    end
    local ok, raw = pcall(function()
        if isfile(SETTINGS_FILE) then
            return readfile(SETTINGS_FILE)
        end
        return nil
    end)
    if ok and type(raw) == "string" and raw ~= "" then
        local okDec, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
        if okDec and type(decoded) == "table" then
            for k, defVal in pairs(DefaultSettings) do
                if type(decoded[k]) == type(defVal) then
                    Settings[k] = decoded[k]
                end
            end
        end
    end
end

local function SaveSettings()
    if type(writefile) ~= "function" then
        return
    end
    pcall(function()
        writefile(SETTINGS_FILE, HttpService:JSONEncode(Settings))
    end)
end

LoadSettings()
SaveSettings()

-- Authoritative WinterEvent state
local EventState = {
    loaded = false,
    phase = "Soon",
    endsAt = WinterEventMod.Config.EndsAt,
    delivery = 0,
    deliveryTarget = 5,
    rescue = 0,
    rescueTarget = 3,
    claimed = false,
    claimable = false,
    introSeen = false,
    skin = WinterEventMod.Config.Skin,
    skinName = WinterEventMod.Config.SkinName,
    badgeOwned = false,
}

local OnStateUpdated = nil

local function ApplyEventView(view)
    if type(view) ~= "table" then
        return
    end
    EventState.loaded = true
    if type(view.phase) == "string" then
        EventState.phase = view.phase
    end
    if type(view.endsAt) == "number" then
        EventState.endsAt = view.endsAt
    end
    EventState.claimed = view.claimed == true
    EventState.claimable = view.claimable == true
    EventState.introSeen = view.introSeen == true
    if type(view.skin) == "string" then
        EventState.skin = view.skin
    end
    if type(view.skinName) == "string" then
        EventState.skinName = view.skinName
    end
    if type(view.quests) == "table" then
        for _, q in ipairs(view.quests) do
            if type(q) == "table" then
                if q.id == "Delivery" then
                    EventState.delivery = tonumber(q.progress) or EventState.delivery
                    EventState.deliveryTarget = tonumber(q.target) or 5
                elseif q.id == "Rescue" then
                    EventState.rescue = tonumber(q.progress) or EventState.rescue
                    EventState.rescueTarget = tonumber(q.target) or 3
                end
            end
        end
    end
    if OnStateUpdated then
        pcall(OnStateUpdated)
    end
end

if HVWinterScreen and HVWinterScreen.store and type(HVWinterScreen.store.get) == "function" then
    local okStore, storeView = pcall(function()
        return HVWinterScreen.store:get()
    end)
    if okStore and type(storeView) == "table" and storeView.loaded then
        ApplyEventView(storeView)
    end
end

local function SyncEventState(force)
    local now = os.clock()
    if not force and (now - Runtime.LastStateSyncAt) < 2.0 then
        return
    end
    Runtime.LastStateSyncAt = now
    pcall(function()
        WinterEventRemote:FireServer("Get")
    end)
end

local function CheckBadgeOwnership(force)
    local now = os.clock()
    if not force and (now - Runtime.LastBadgeCheckAt) < 15 then
        return EventState.badgeOwned
    end
    Runtime.LastBadgeCheckAt = now
    local ok, owned = pcall(BadgeService.UserHasBadgeAsync, BadgeService, LocalPlayer.UserId, BADGE_ID)
    if ok and type(owned) == "boolean" then
        EventState.badgeOwned = owned
        if OnStateUpdated then
            pcall(OnStateUpdated)
        end
    end
    return EventState.badgeOwned
end

TrackConn(WinterEventRemote.OnClientEvent:Connect(function(kind, payload, okFlag, extra)
    if not Runtime.Alive then
        return
    end
    if kind == "State" and type(payload) == "table" then
        ApplyEventView(payload)
    elseif kind == "Progress" and type(payload) == "table" then
        if payload.quest == "Delivery" then
            EventState.delivery = tonumber(payload.progress) or EventState.delivery
            if payload.done then
                EventState.delivery = EventState.deliveryTarget
            end
        elseif payload.quest == "Rescue" then
            EventState.rescue = tonumber(payload.progress) or EventState.rescue
            if payload.done then
                EventState.rescue = EventState.rescueTarget
            end
        end
        if EventState.delivery >= EventState.deliveryTarget and EventState.rescue >= EventState.rescueTarget and not EventState.claimed then
            EventState.claimable = true
        end
        if OnStateUpdated then
            pcall(OnStateUpdated)
        end
        task.defer(SyncEventState, true)
    elseif kind == "Claimed" then
        if okFlag == true then
            EventState.claimed = true
            EventState.claimable = false
            task.defer(CheckBadgeOwnership, true)
            task.defer(SyncEventState, true)
        end
    elseif kind == "RescueJoin" then
        Runtime.RescueJoinReason = tostring(payload)
        Runtime.RescueJoinAt = os.clock()
    end
end))

TrackConn(RescueEvent.OnClientEvent:Connect(function(kind, targetId)
    if not Runtime.Alive then
        return
    end
    if kind == "Cancelled" then
        Runtime.RescueCancelledTarget = targetId
        Runtime.RescueCancelledAt = os.clock()
    end
end))

-- Anti-Idle
TrackConn(LocalPlayer.Idled:Connect(function()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end))

-- Timeout-guarded RemoteFunction wrapper (prevents synchronous InvokeServer deadlock)
local function InvokeRemoteWithTimeout(remote, timeoutSec, ...)
    local args = table.pack(...)
    local finished = false
    local callOk, callRes = false, nil

    task.spawn(function()
        callOk, callRes = pcall(function()
            return remote:InvokeServer(table.unpack(args, 1, args.n))
        end)
        finished = true
    end)

    local deadline = os.clock() + (timeoutSec or 6)
    while Runtime.Alive and not finished and os.clock() < deadline do
        task.wait(0.05)
    end

    if not finished then
        return false, "Timeout"
    end
    return callOk, callRes
end

-- Safe UI Root resolution (probes top-level, Identity-2, and task.spawn)
local function IsUiRootAccessible(root)
    if typeof(root) ~= "Instance" then
        return false
    end
    local okTop = pcall(function()
        local _ = root:FindFirstChild("__HVUiAccessProbe")
        local probe = Instance.new("Folder")
        probe.Name = "__HVUiAccessProbe"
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
            probe.Name = "__HVUiId2Probe"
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
            probe.Name = "__HVUiSpawnProbe"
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
    local okCore, coreGui = pcall(game.GetService, game, "CoreGui")
    if okCore and IsUiRootAccessible(coreGui) then
        return coreGui
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

-- Clean old UI instances across containers
local UiRoot = ResolveUiRoot()
for _, container in ipairs({ UiRoot, LocalPlayer:FindFirstChild("PlayerGui") }) do
    if typeof(container) == "Instance" then
        pcall(function()
            local existing = container:FindFirstChild(GUI_NAME)
            if existing then
                existing:Destroy()
            end
        end)
    end
end

-- Character & map helpers
local function GetCharacterParts()
    local char = LocalPlayer.Character
    if not char then
        return nil, nil, nil
    end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not (hrp and hum and hum.Health > 0) then
        return nil, nil, nil
    end
    return char, hrp, hum
end

local function SetStatus(msg)
    if Runtime.StatusText ~= msg then
        Runtime.StatusText = msg
        if OnStateUpdated then
            pcall(OnStateUpdated)
        end
    end
end

local function ToggleAFK(desiredAfk)
    local targetState = desiredAfk == true
    if (LocalPlayer:GetAttribute("AFK") == true) == targetState then
        return true
    end
    local now = os.clock()
    if (now - Runtime.LastAfkToggleAt) < 1.2 then
        return false
    end
    Runtime.LastAfkToggleAt = now
    if PlayerPreferences and PlayerPreferences:IsA("RemoteEvent") then
        pcall(function()
            PlayerPreferences:FireServer("SetAFK", targetState)
        end)
    else
        pcall(function()
            HudNavigation.activate("AFK")
        end)
    end
    local waitEnd = os.clock() + 0.6
    while Runtime.Alive and os.clock() < waitEnd do
        if (LocalPlayer:GetAttribute("AFK") == true) == targetState then
            return true
        end
        task.wait(0.05)
    end
    return (LocalPlayer:GetAttribute("AFK") == true) == targetState
end

-- Legitimate steering controller (never sets CFrame or WalkSpeed; feeds CharacterMovementClient at priority 100)
local function ClearNavigation()
    Runtime.SteerActive = false
    Runtime.SteerTarget = nil
    Runtime.NavWaypoints = nil
    Runtime.NavWaypointIdx = 1
    Runtime.NavTargetPos = nil
end

TrackConn(LocalPlayer.CharacterAdded:Connect(function()
    Runtime.LastPos = nil
    Runtime.StuckTime = 0
    ClearNavigation()
end))

local function SetDirectMoveDirection(dirVec)
    if dirVec and dirVec.Magnitude > 0.01 then
        Runtime.SteerTarget = Vector3.new(dirVec.X, 0, dirVec.Z).Unit
        Runtime.SteerActive = true
    else
        ClearNavigation()
    end
end

local function ComputeLobbyPath(fromPos, toPos)
    local path = PathfindingService:CreatePath({
        AgentRadius = 2.2,
        AgentHeight = 5.0,
        AgentCanJump = true,
        WaypointSpacing = 5.0,
    })
    local ok = pcall(function()
        path:ComputeAsync(fromPos, toPos)
    end)
    if ok and path.Status == Enum.PathStatus.Success then
        return path:GetWaypoints()
    end
    return nil
end

local function SteerTowardWorldPos(targetPos, usePathfinding)
    local _, hrp, hum = GetCharacterParts()
    if not (hrp and hum) then
        ClearNavigation()
        return math.huge
    end

    local flatDist = Vector3.new(targetPos.X - hrp.Position.X, 0, targetPos.Z - hrp.Position.Z).Magnitude
    if usePathfinding then
        local now = os.clock()
        local targetMoved = (not Runtime.NavTargetPos) or (Runtime.NavTargetPos - targetPos).Magnitude > 6
        if (not Runtime.NavWaypoints) or targetMoved or (now - Runtime.NavComputedAt) > 2.5 then
            Runtime.NavTargetPos = targetPos
            Runtime.NavComputedAt = now
            Runtime.NavWaypoints = ComputeLobbyPath(hrp.Position, targetPos)
            Runtime.NavWaypointIdx = 2
        end

        if Runtime.NavWaypoints and Runtime.NavWaypointIdx <= #Runtime.NavWaypoints then
            local wp = Runtime.NavWaypoints[Runtime.NavWaypointIdx]
            while wp and Runtime.NavWaypointIdx < #Runtime.NavWaypoints do
                local wpDist = Vector3.new(wp.Position.X - hrp.Position.X, 0, wp.Position.Z - hrp.Position.Z).Magnitude
                if wpDist < 4.0 then
                    Runtime.NavWaypointIdx += 1
                    wp = Runtime.NavWaypoints[Runtime.NavWaypointIdx]
                    if wp and wp.Action == Enum.PathWaypointAction.Jump then
                        hum.Jump = true
                    end
                else
                    break
                end
            end
            if wp then
                if wp.Action == Enum.PathWaypointAction.Jump then
                    hum.Jump = true
                end
                local d = Vector3.new(wp.Position.X - hrp.Position.X, 0, wp.Position.Z - hrp.Position.Z)
                if d.Magnitude > 0.25 then
                    SetDirectMoveDirection(d.Unit)
                else
                    SetDirectMoveDirection((Vector3.new(targetPos.X - hrp.Position.X, 0, targetPos.Z - hrp.Position.Z)))
                end
                return flatDist
            end
        end
    end

    local delta = Vector3.new(targetPos.X - hrp.Position.X, 0, targetPos.Z - hrp.Position.Z)
    if delta.Magnitude > 0.2 then
        SetDirectMoveDirection(delta.Unit)
    else
        ClearNavigation()
    end
    return flatDist
end

pcall(RunService.UnbindFromRenderStep, RunService, RENDER_BIND_NAME)
RunService:BindToRenderStep(RENDER_BIND_NAME, Enum.RenderPriority.Input.Value, function(dt)
    if not Runtime.Alive then
        return
    end
    local char, hrp, hum = GetCharacterParts()
    if not (char and hrp and hum) then
        return
    end
    if Runtime.SteerActive and Runtime.SteerTarget then
        Runtime.WasSteering = true
        hum:Move(Runtime.SteerTarget, false)
        -- Anti-stall jump assist if stuck against small step
        if Runtime.LastPos then
            local moved = (Vector3.new(hrp.Position.X, 0, hrp.Position.Z) - Vector3.new(Runtime.LastPos.X, 0, Runtime.LastPos.Z)).Magnitude
            if moved < 0.08 and not char:GetAttribute("MovementLocked") then
                Runtime.StuckTime += dt
                if Runtime.StuckTime > 1.1 then
                    Runtime.StuckTime = 0
                    hum.Jump = true
                    Runtime.NavWaypoints = nil
                end
            else
                Runtime.StuckTime = 0
            end
        end
        Runtime.LastPos = hrp.Position
    elseif Runtime.WasSteering then
        Runtime.WasSteering = false
        Runtime.StuckTime = 0
        hum:Move(Vector3.zero, false)
    end
end)

-- ============================================================================
-- MODULE A: SPECIAL DELIVERY (Santa's Sleigh Present Drops)
-- ============================================================================
local function GetSantaSpot()
    local lobby = workspace:FindFirstChild("Lobby")
    local interactables = lobby and lobby:FindFirstChild("Interactables")
    local workshop = interactables and interactables:FindFirstChild("SantaWorkshop")
    if not workshop then
        return nil
    end
    local spot = workshop:FindFirstChild("SleighSpot") or workshop:FindFirstChild("SantaTalk")
    if spot and not spot:IsA("BasePart") then
        spot = spot:FindFirstChildWhichIsA("BasePart", true)
    end
    if spot and spot:IsA("BasePart") then
        return spot
    end
    return nil
end

local function FindThrowSurface(route)
    local char = LocalPlayer.Character
    local exclude = {}
    if char then
        table.insert(exclude, char)
    end
    local rideFolder = workspace:FindFirstChild("SantaRide")
    if rideFolder then
        table.insert(exclude, rideFolder)
    end

    local candidates = {
        Vector3.new(route.cx, route.y + 40, route.cz),
        Vector3.new(route.cx + 25, route.y + 40, route.cz),
        Vector3.new(route.cx - 25, route.y + 40, route.cz),
        Vector3.new(route.cx, route.y + 40, route.cz + 25),
        Vector3.new(route.cx, route.y + 40, route.cz - 25),
    }

    local activeMapVal = GameFolder:FindFirstChild("ActiveMap")
    local activeMap = activeMapVal and activeMapVal.Value
    local field = activeMap and activeMap:FindFirstChild("Field")
    if field and field:IsA("Model") then
        local pivot = field:GetPivot().Position
        table.insert(candidates, 1, Vector3.new(pivot.X, route.y + 40, pivot.Z))
    end

    for _, origin in ipairs(candidates) do
        local p = RaycastParams.new()
        p.FilterType = Enum.RaycastFilterType.Exclude
        p.FilterDescendantsInstances = table.clone(exclude)
        for _ = 1, 8 do
            local result = workspace:Raycast(origin, Vector3.new(0, -500, 0), p)
            if not result then
                break
            end
            if result.Instance:IsA("BasePart") and result.Instance.Transparency >= 0.9 then
                p:AddToFilter(result.Instance)
            else
                return result.Position
            end
        end
    end
    return nil
end

local function RunDeliveryStep()
    if LocalPlayer:GetAttribute("InMatch") == true then
        return
    end
    if Session:GetAttribute("LobbyLayout") ~= nil then
        SetStatus("Delivery paused: inside gym lobby layout")
        return
    end
    if LocalPlayer:GetAttribute("WinterDelivery") ~= true then
        SetStatus("Waiting for WinterDelivery free ride flag...")
        SyncEventState(false)
        return
    end

    -- Stay AFK during Delivery so match admission doesn't pull us out mid-flight
    if LocalPlayer:GetAttribute("AFK") ~= true then
        SetStatus("Enabling AFK for safe Santa sleigh flight...")
        ToggleAFK(true)
        task.wait(0.4)
    end

    local spot = GetSantaSpot()
    if not spot then
        SetStatus("Locating SantaWorkshop.SleighSpot...")
        return
    end

    local _, hrp = GetCharacterParts()
    if not hrp then
        SetStatus("Waiting for character respawn...")
        return
    end

    local dist = (hrp.Position - spot.Position).Magnitude
    if dist > (SantaRideMod.Config.Reach - 8) then
        SetStatus(string.format("Walking to Santa's Sleigh (%.0f studs)...", dist))
        SteerTowardWorldPos(spot.Position, true)
        return
    end

    ClearNavigation()
    SetStatus("Requesting free Santa sleigh ride...")

    local okRide, rideRes = InvokeRemoteWithTimeout(SantaRideRemote, 6, "Ride")
    if not okRide or type(rideRes) ~= "table" then
        SetStatus("SantaRide Invoke failed (" .. tostring(rideRes) .. "), retrying...")
        task.wait(1.5)
        return
    end

    if rideRes.ok ~= true then
        local reason = tostring(rideRes.reason)
        SetStatus("SantaRide waiting: " .. reason)
        if reason == "Gym" then
            return
        elseif reason == "Cooldown" or reason == "Riding" then
            task.wait(SantaRideMod.Config.Cooldown + 0.4)
        elseif reason == "Starting" then
            task.wait(2.5)
        else
            task.wait(1.5)
        end
        return
    end

    local route = SantaRideMod.clean(rideRes.route)
    local a0 = SantaRideMod.startAngle(spot.Position, route)
    local flightStart = SantaRideMod.flightStart()
    local flightDur = SantaRideMod.flight(route)
    local rideClock0 = os.clock()
    local nextThrowAt = 0

    SetStatus("Flying Santa's sleigh — preparing present drop...")
    local takeoffDeadline = os.clock() + flightStart + 0.2
    while Runtime.Alive and Settings.AutoAll and Settings.AutoDelivery and os.clock() < takeoffDeadline do
        if LocalPlayer:GetAttribute("InMatch") == true or Session:GetAttribute("LobbyLayout") ~= nil then
            return
        end
        task.wait(0.05)
    end

    while Runtime.Alive and Settings.AutoAll and Settings.AutoDelivery and EventState.delivery < EventState.deliveryTarget do
        if LocalPlayer:GetAttribute("InMatch") == true or Session:GetAttribute("LobbyLayout") ~= nil or LocalPlayer:GetAttribute("WinterDelivery") ~= true then
            break
        end
        local elapsedFlight = os.clock() - rideClock0 - flightStart
        if elapsedFlight >= (flightDur - 0.5) then
            break
        end

        local nowServer = workspace:GetServerTimeNow()
        if nowServer >= nextThrowAt then
            local alpha = math.clamp(elapsedFlight / math.max(1, flightDur), 0, 1)
            local sleighPos = SantaRideMod.pose(alpha, a0, route).Position
            local hitPos = FindThrowSurface(route)
            if hitPos then
                SetStatus(string.format("Dropping present (%d/%d)...", EventState.delivery, EventState.deliveryTarget))
                local okThrow, throwRes = InvokeRemoteWithTimeout(SantaRideRemote, 6, "Throw", hitPos, sleighPos)
                if okThrow and type(throwRes) == "table" then
                    if type(throwRes.readyAt) == "number" then
                        nextThrowAt = throwRes.readyAt + 0.1
                    else
                        nextThrowAt = workspace:GetServerTimeNow() + (SantaRideMod.Config.ThrowCooldown + 0.2)
                    end
                    if throwRes.ok then
                        SyncEventState(true)
                    else
                        local r = tostring(throwRes.reason)
                        if r == "NotRiding" then
                            break
                        elseif r == "NoMatch" then
                            SetStatus("In flight — waiting for active match to drop present...")
                            nextThrowAt = workspace:GetServerTimeNow() + 1.5
                        elseif r ~= "Cooldown" then
                            nextThrowAt = workspace:GetServerTimeNow() + 1.0
                        end
                    end
                else
                    nextThrowAt = workspace:GetServerTimeNow() + 1.5
                end
            else
                nextThrowAt = workspace:GetServerTimeNow() + 0.8
            end
        end
        task.wait(0.15)
    end

    SyncEventState(true)
    if Runtime.Alive and Settings.AutoAll and Settings.AutoDelivery and EventState.delivery < EventState.deliveryTarget then
        local cdEnd = os.clock() + SantaRideMod.Config.Cooldown + 0.4
        while Runtime.Alive and Settings.AutoAll and Settings.AutoDelivery and os.clock() < cdEnd do
            if LocalPlayer:GetAttribute("InMatch") == true or Session:GetAttribute("LobbyLayout") ~= nil then
                break
            end
            task.wait(0.1)
        end
    end
end

-- ============================================================================
-- MODULE B: HOLIDAY RESCUE (Revive Knocked-Down Runners + Safe Crossing)
-- ============================================================================
local function GetSafezoneTargetPart()
    local activeMapVal = GameFolder:FindFirstChild("ActiveMap")
    local activeMap = activeMapVal and activeMapVal.Value
    local field = activeMap and activeMap:FindFirstChild("Field")
    if not field then
        return nil
    end
    local startSide = Session:GetAttribute("StartSide")
    if startSide == "A" then
        return field:FindFirstChild("SafezoneBSide")
    elseif startSide == "B" then
        return field:FindFirstChild("SafezoneASide")
    end
    return field:FindFirstChild("SafezoneBSide") or field:FindFirstChild("SafezoneASide")
end

local function ReadParticipantAttr(p, char, attrName)
    if typeof(p) == "Instance" then
        local v = p:GetAttribute(attrName)
        if v ~= nil then
            return v
        end
    elseif type(p) == "table" then
        if type(p.GetAttribute) == "function" then
            local ok, v = pcall(p.GetAttribute, p, attrName)
            if ok and v ~= nil then
                return v
            end
        end
        local rec = p.record
        if typeof(rec) == "Instance" then
            local v = rec:GetAttribute(attrName)
            if v ~= nil then
                return v
            end
        end
    end
    if char then
        return char:GetAttribute(attrName)
    end
    return nil
end

local function CollectMatchParticipants()
    local chasers = {}
    local downed = {}
    local okList, list = pcall(ParticipantDirectory.list)
    if not okList or type(list) ~= "table" then
        return chasers, downed
    end

    for _, p in ipairs(list) do
        local isSelf = (p == LocalPlayer)
        local char = p.Character
        if char and char.Parent then
            local hrp = char:FindFirstChild("HumanoidRootPart")
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hrp and hum and hum.Health > 0 then
                local role = ReadParticipantAttr(p, char, "GameRole")
                local runState = ReadParticipantAttr(p, char, "RunState")
                if role == "Catcher" and runState ~= "Lobby" then
                    table.insert(chasers, hrp.Position)
                elseif not isSelf and char:GetAttribute("RescueAvailable") == true and char:GetAttribute("Ragdolled") == true then
                    local helperId = char:GetAttribute("RescueHelperId")
                    if helperId == nil or helperId == LocalPlayer.UserId then
                        table.insert(downed, {
                            participant = p,
                            userId = p.UserId,
                            character = char,
                            hrp = hrp,
                        })
                    end
                end
            end
        end
    end
    return chasers, downed
end

local function HasRescueLOS(myChar, myHrp, targetChar, targetHrp)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { myChar, targetChar }
    params.RespectCanCollide = true
    params.CollisionGroup = "CoHRunner"
    return workspace:Raycast(myHrp.Position, targetHrp.Position - myHrp.Position, params) == nil
end

local function ApplyChaserEvasion(desiredDir, myPos, chasers)
    if not Settings.SafeEvasion or #chasers == 0 then
        return desiredDir
    end
    local avoid = Vector3.zero
    for _, cPos in ipairs(chasers) do
        local diff = Vector3.new(myPos.X - cPos.X, 0, myPos.Z - cPos.Z)
        local d = diff.Magnitude
        if d > 0.1 and d < 24 then
            avoid += diff.Unit * ((24 - d) / 24) * 1.45
        end
    end
    local combined = Vector3.new(desiredDir.X, 0, desiredDir.Z) + avoid
    if combined.Magnitude > 0.05 then
        return combined.Unit
    end
    return desiredDir
end

local function PickBestDownedTarget(myPos, chasers, downed)
    local now = os.clock()
    for uid, cdUntil in pairs(Runtime.TargetCooldowns) do
        if now >= cdUntil then
            Runtime.TargetCooldowns[uid] = nil
        end
    end

    local best, bestScore = nil, math.huge
    for _, entry in ipairs(downed) do
        local cdUntil = Runtime.TargetCooldowns[entry.userId] or 0
        if now >= cdUntil then
            local dist = (entry.hrp.Position - myPos).Magnitude
            local minChaserDist = math.huge
            for _, cPos in ipairs(chasers) do
                local cd = (entry.hrp.Position - cPos).Magnitude
                if cd < minChaserDist then
                    minChaserDist = cd
                end
            end
            local penalty = (minChaserDist < 10) and 45 or 0
            local score = dist + penalty
            if score < bestScore then
                bestScore = score
                best = entry
            end
        end
    end
    return best
end

local function PerformRevive(target)
    local myChar, myHrp = GetCharacterParts()
    if not (myChar and myHrp) then
        return false
    end
    if not target.character.Parent or target.character:GetAttribute("RescueAvailable") ~= true then
        return false
    end

    local preDist = (myHrp.Position - target.hrp.Position).Magnitude
    if preDist > (RescueConfig.Range - 0.8) or not HasRescueLOS(myChar, myHrp, target.character, target.hrp) then
        return false
    end

    local sinceBegin = os.clock() - Runtime.LastRescueBeginAt
    if sinceBegin < 0.38 then
        task.wait(0.38 - sinceBegin)
    end

    myChar, myHrp = GetCharacterParts()
    if not (myChar and myHrp and target.character.Parent and target.character:GetAttribute("RescueAvailable") == true) then
        return false
    end
    preDist = (myHrp.Position - target.hrp.Position).Magnitude
    if preDist > (RescueConfig.Range - 0.8) or not HasRescueLOS(myChar, myHrp, target.character, target.hrp) then
        return false
    end

    local userId = target.userId
    local holdExtra = tonumber(target.character:GetAttribute("VowReviveExtra")) or 0
    local holdTotal = RescueConfig.HoldSeconds + holdExtra + 0.08
    local origin = myHrp.Position

    ClearNavigation()
    Runtime.RescueCancelledTarget = nil
    Runtime.LastRescueBeginAt = os.clock()
    SetStatus(string.format("Reviving downed runner (%d/%d)...", EventState.rescue, EventState.rescueTarget))

    RescueEvent:FireServer("Begin", userId)

    local t0 = os.clock()
    local aborted = false
    while Runtime.Alive and Settings.AutoAll and Settings.AutoRescue and (os.clock() - t0) < holdTotal do
        local c, r, h = GetCharacterParts()
        if not (c and r and h) then
            aborted = true
            break
        end
        if LocalPlayer:GetAttribute("GameRole") ~= "Runner" or LocalPlayer:GetAttribute("RunState") ~= "Active" then
            aborted = true
            break
        end
        if c:GetAttribute("Ragdolled") == true or c:GetAttribute("MovementLocked") == true then
            aborted = true
            break
        end
        if Runtime.RescueCancelledTarget == userId and Runtime.RescueCancelledAt >= t0 then
            aborted = true
            break
        end
        if not target.character.Parent or target.character:GetAttribute("RescueAvailable") ~= true or target.character:GetAttribute("Ragdolled") ~= true then
            aborted = true
            break
        end
        local dist = (r.Position - target.hrp.Position).Magnitude
        local drift = (r.Position - origin).Magnitude
        if dist > (RescueConfig.Range - 0.2) or drift > (RescueConfig.MoveTolerance - 1) then
            aborted = true
            break
        end
        -- Gently stay within range if downed runner is sliding or we had residual inertia
        if dist > 4.2 and dist <= 6.4 then
            SetDirectMoveDirection(target.hrp.Position - r.Position)
        elseif dist <= 3.5 then
            ClearNavigation()
        end
        task.wait(0.05)
    end

    ClearNavigation()

    if aborted then
        pcall(function()
            RescueEvent:FireServer("Cancel", userId)
        end)
        Runtime.TargetCooldowns[userId] = os.clock() + 1.5
        return false
    end

    RescueEvent:FireServer("Finish", userId)
    Runtime.TargetCooldowns[userId] = os.clock() + 2.0
    task.defer(SyncEventState, true)
    return true
end

local function RunRescueStep()
    local inMatch = LocalPlayer:GetAttribute("InMatch") == true
    if not inMatch then
        ClearNavigation()
        if LocalPlayer:GetAttribute("AFK") == true then
            SetStatus("Disabling AFK to join Rescue match...")
            ToggleAFK(false)
            task.wait(0.5)
        end
        local now = os.clock()
        if (now - Runtime.LastJoinRescueAt) >= 7.0 then
            local recentReason = (now - Runtime.RescueJoinAt) < 15 and Runtime.RescueJoinReason or nil
            if recentReason ~= "Joining" and recentReason ~= "Reserved" then
                Runtime.LastJoinRescueAt = now
                WinterEventRemote:FireServer("JoinRescue")
                SetStatus("Joining match via JoinRescue (" .. tostring(recentReason or "requested") .. ")...")
            else
                SetStatus("Bot spot reserved — waiting for next crossing...")
            end
        end
        task.wait(0.5)
        return
    end

    local role = LocalPlayer:GetAttribute("GameRole")
    local runState = LocalPlayer:GetAttribute("RunState")
    if role ~= "Runner" or runState ~= "Active" then
        ClearNavigation()
        SetStatus(string.format("In match (%s / %s) — waiting for active Runner crossing...", tostring(role), tostring(runState)))
        task.wait(0.4)
        return
    end

    local myChar, myHrp = GetCharacterParts()
    if not (myChar and myHrp) then
        ClearNavigation()
        return
    end

    if myChar:GetAttribute("MovementLocked") == true or myChar:GetAttribute("Ragdolled") == true then
        ClearNavigation()
        SetStatus("Waiting for crossing movement unlock...")
        task.wait(0.15)
        return
    end

    local chasers, downed = CollectMatchParticipants()
    local target = PickBestDownedTarget(myHrp.Position, chasers, downed)

    if target then
        local dist = (myHrp.Position - target.hrp.Position).Magnitude
        local losOk = HasRescueLOS(myChar, myHrp, target.character, target.hrp)
        local moveSpeed = tonumber(myChar:GetAttribute("MovementSpeed")) or 0
        if losOk and dist <= (RescueConfig.Range - 1.3) and (moveSpeed <= 14 or dist <= 4.2) then
            PerformRevive(target)
            return
        elseif losOk and dist <= 8.5 and moveSpeed > 12 then
            -- Brake early so inertia does not carry us outside RescueConfig.Range
            ClearNavigation()
            SetStatus(string.format("Braking near downed runner (%.1f studs)...", dist))
            return
        elseif not losOk then
            SetStatus(string.format("Pathing around obstacle to downed runner (%.1f studs)...", dist))
            SteerTowardWorldPos(target.hrp.Position, true)
            return
        else
            SetStatus(string.format("Moving to downed runner (%.1f studs)...", dist))
            local rawDir = Vector3.new(target.hrp.Position.X - myHrp.Position.X, 0, target.hrp.Position.Z - myHrp.Position.Z)
            if rawDir.Magnitude > 0.1 then
                local dir = ApplyChaserEvasion(rawDir.Unit, myHrp.Position, chasers)
                SetDirectMoveDirection(dir)
            end
            return
        end
    end

    -- No downed runner right now: survive crossing & reach safezone before timer expires
    local safePart = GetSafezoneTargetPart()
    local endsAt = tonumber(Session:GetAttribute("EndsAt")) or 0
    local timeLeft = endsAt - workspace:GetServerTimeNow()

    if safePart and safePart:IsA("BasePart") then
        local safePos = safePart.Position
        local toSafe = Vector3.new(safePos.X - myHrp.Position.X, 0, safePos.Z - myHrp.Position.Z)
        local distSafe = toSafe.Magnitude

        local nearestChaser = math.huge
        for _, cPos in ipairs(chasers) do
            local d = (myHrp.Position - cPos).Magnitude
            if d < nearestChaser then
                nearestChaser = d
            end
        end

        if timeLeft <= 13 or nearestChaser < 20 or EventState.rescue >= EventState.rescueTarget then
            SetStatus(string.format("Crossing to Safezone (%.1fs left, %.0f studs)...", math.max(0, timeLeft), distSafe))
            if distSafe > 3 then
                local dir = ApplyChaserEvasion(toSafe.Unit, myHrp.Position, chasers)
                SetDirectMoveDirection(dir)
            else
                ClearNavigation()
            end
        else
            -- Stay alert on field away from chasers while waiting for downed runners
            if nearestChaser < 32 then
                local dir = ApplyChaserEvasion(toSafe.Unit, myHrp.Position, chasers)
                SetDirectMoveDirection(dir)
                SetStatus(string.format("Evading chaser (%.0f studs) — watching for downed runners...", nearestChaser))
            else
                ClearNavigation()
                SetStatus(string.format("Waiting for downed runners (%.0fs left)...", math.max(0, timeLeft)))
            end
        end
    else
        ClearNavigation()
        SetStatus("Active Runner — scanning for downed runners...")
    end
end

-- ============================================================================
-- HUSS VALLEY NATIVE GUI (HVUI.Theme Parity)
-- ============================================================================
local Theme = {
    PanelTop = HVTheme and HVTheme.Color and HVTheme.Color.PanelTop or Color3.fromHex("28262E"),
    PanelBottom = HVTheme and HVTheme.Color and HVTheme.Color.PanelBottom or Color3.fromHex("15141A"),
    Edge = HVTheme and HVTheme.Color and HVTheme.Color.Edge or Color3.fromHex("08080A"),
    Inset = HVTheme and HVTheme.Color and HVTheme.Color.Inset or Color3.fromHex("08080C"),
    Surface = HVTheme and HVTheme.Color and HVTheme.Color.Surface or Color3.fromHex("171719"),
    Row = HVTheme and HVTheme.Color and HVTheme.Color.Row or Color3.fromHex("1E1E21"),
    Neutral = HVTheme and HVTheme.Color and HVTheme.Color.Neutral or Color3.fromHex("4C4C51"),
    HeaderA = HVTheme and HVTheme.Color and HVTheme.Color.HeaderA or Color3.fromHex("401C78"),
    HeaderB = HVTheme and HVTheme.Color and HVTheme.Color.HeaderB or Color3.fromHex("2A1860"),
    HeaderC = HVTheme and HVTheme.Color and HVTheme.Color.HeaderC or Color3.fromHex("162468"),
    Text = HVTheme and HVTheme.Color and HVTheme.Color.Text or Color3.fromHex("FFFFFF"),
    TextSecondary = HVTheme and HVTheme.Color and HVTheme.Color.TextSecondary or Color3.fromHex("DEDEDE"),
    TextMuted = HVTheme and HVTheme.Color and HVTheme.Color.TextMuted or Color3.fromHex("898989"),
    Subtitle = HVTheme and HVTheme.Color and HVTheme.Color.Subtitle or Color3.fromHex("FFC428"),
    Green = HVTheme and HVTheme.Color and HVTheme.Color.Green or Color3.fromHex("6EEC6E"),
    GreenDeep = HVTheme and HVTheme.Color and HVTheme.Color.GreenDeep or Color3.fromHex("28B446"),
    Gold = HVTheme and HVTheme.Color and HVTheme.Color.Gold or Color3.fromHex("FFCA3A"),
    Red = HVTheme and HVTheme.Color and HVTheme.Color.Red or Color3.fromHex("F03840"),
    RedInk = HVTheme and HVTheme.Color and HVTheme.Color.RedInk or Color3.fromHex("280608"),
}

local function MakeFont(weight)
    local ok, f = pcall(Font.new, "rbxasset://fonts/families/Montserrat.json", weight)
    if ok and f then
        return f
    end
    return Font.fromEnum(Enum.Font.GothamBold)
end

local FontHeavy = (HVTheme and HVTheme.Font and HVTheme.Font.Heavy) or MakeFont(Enum.FontWeight.Heavy)
local FontBold = (HVTheme and HVTheme.Font and HVTheme.Font.Bold) or MakeFont(Enum.FontWeight.Bold)
local FontMedium = (HVTheme and HVTheme.Font and HVTheme.Font.Medium) or MakeFont(Enum.FontWeight.Medium)

local function FormatEndsClock(sec)
    local s = math.max(0, math.floor(sec))
    local d = s // 86400
    local h = (s % 86400) // 3600
    local m = (s % 3600) // 60
    if d > 0 then
        return string.format("%dD %dH", d, h)
    elseif h > 0 then
        return string.format("%dH %dM", h, m)
    end
    return string.format("%dM %dS", m, s % 60)
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = GUI_NAME
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 100
pcall(function()
    ScreenGui:SetAttribute("SelfManagedText", true)
end)

local okMount = pcall(function()
    ScreenGui.Parent = UiRoot
end)
if not okMount then
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end
Runtime.Gui = ScreenGui

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainWindow"
MainFrame.AnchorPoint = Vector2.new(0, 0.5)
MainFrame.Position = UDim2.new(0, 20, 0.5, 0)
MainFrame.Size = UDim2.fromOffset(396, 488)
MainFrame.BackgroundColor3 = Color3.new(1, 1, 1)
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 14)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Theme.Edge
MainStroke.Thickness = 2.5
MainStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
MainStroke.Parent = MainFrame

local MainGrad = Instance.new("UIGradient")
MainGrad.Rotation = 90
MainGrad.Color = ColorSequence.new(Theme.PanelTop, Theme.PanelBottom)
MainGrad.Parent = MainFrame

local UiScale = Instance.new("UIScale")
UiScale.Parent = MainFrame

local function UpdateResponsiveScale()
    local cam = workspace.CurrentCamera
    if not cam then
        return
    end
    local vp = cam.ViewportSize
    local scaleX = math.clamp((vp.X - 24) / 430, 0.68, 1.0)
    local scaleY = math.clamp((vp.Y - 32) / 530, 0.68, 1.0)
    UiScale.Scale = math.min(scaleX, scaleY)
end

local function BindViewportScale()
    if Runtime.ViewportConn then
        pcall(function()
            Runtime.ViewportConn:Disconnect()
        end)
        Runtime.ViewportConn = nil
    end
    UpdateResponsiveScale()
    local cam = workspace.CurrentCamera
    if cam then
        Runtime.ViewportConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateResponsiveScale)
    end
end
BindViewportScale()
TrackConn(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(BindViewportScale))

-- Header (HVUI 3-stop purple-indigo gradient)
local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 64)
Header.BackgroundColor3 = Color3.new(1, 1, 1)
Header.BorderSizePixel = 0
Header.Parent = MainFrame

local HeaderGrad = Instance.new("UIGradient")
HeaderGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Theme.HeaderA),
    ColorSequenceKeypoint.new(0.55, Theme.HeaderB),
    ColorSequenceKeypoint.new(1, Theme.HeaderC),
})
HeaderGrad.Parent = Header

local HeaderDivider = Instance.new("Frame")
HeaderDivider.Size = UDim2.new(1, 0, 0, 2)
HeaderDivider.Position = UDim2.new(0, 0, 1, -2)
HeaderDivider.BackgroundColor3 = Theme.Edge
HeaderDivider.BorderSizePixel = 0
HeaderDivider.Parent = Header

local TitleShadow = Instance.new("TextLabel")
TitleShadow.BackgroundTransparency = 1
TitleShadow.Position = UDim2.fromOffset(14, 10)
TitleShadow.Size = UDim2.new(1, -180, 0, 22)
TitleShadow.FontFace = FontHeavy
TitleShadow.Text = "HUSS VALLEY"
TitleShadow.TextColor3 = Color3.new(0, 0, 0)
TitleShadow.TextSize = 18
TitleShadow.TextXAlignment = Enum.TextXAlignment.Left
TitleShadow.ZIndex = 2
TitleShadow.Parent = Header

local TitleLabel = Instance.new("TextLabel")
TitleLabel.BackgroundTransparency = 1
TitleLabel.Position = UDim2.fromOffset(14, 8)
TitleLabel.Size = UDim2.new(1, -180, 0, 22)
TitleLabel.FontFace = FontHeavy
TitleLabel.Text = "HUSS VALLEY"
TitleLabel.TextColor3 = Theme.Text
TitleLabel.TextSize = 18
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.ZIndex = 3
TitleLabel.Parent = Header

local SubtitleLabel = Instance.new("TextLabel")
SubtitleLabel.BackgroundTransparency = 1
SubtitleLabel.Position = UDim2.fromOffset(14, 32)
SubtitleLabel.Size = UDim2.new(1, -180, 0, 18)
SubtitleLabel.FontFace = FontBold
SubtitleLabel.Text = "GIFTSPLOSION · @FhriiXPloit"
SubtitleLabel.TextColor3 = Theme.Subtitle
SubtitleLabel.TextSize = 11
SubtitleLabel.TextXAlignment = Enum.TextXAlignment.Left
SubtitleLabel.ZIndex = 3
SubtitleLabel.Parent = Header

-- Red Ends-In Timer Pill
local TimerPill = Instance.new("Frame")
TimerPill.AnchorPoint = Vector2.new(1, 0.5)
TimerPill.Position = UDim2.new(1, -52, 0.5, 0)
TimerPill.Size = UDim2.fromOffset(112, 26)
TimerPill.BackgroundColor3 = Color3.new(1, 1, 1)
TimerPill.BorderSizePixel = 0
TimerPill.ZIndex = 3
TimerPill.Parent = Header

local TimerCorner = Instance.new("UICorner")
TimerCorner.CornerRadius = UDim.new(0.5, 0)
TimerCorner.Parent = TimerPill

local TimerStroke = Instance.new("UIStroke")
TimerStroke.Color = Theme.RedInk
TimerStroke.Thickness = 2
TimerStroke.Parent = TimerPill

local TimerGrad = Instance.new("UIGradient")
TimerGrad.Rotation = 90
TimerGrad.Color = ColorSequence.new(Theme.Red, Color3.fromRGB(188, 28, 40))
TimerGrad.Parent = TimerPill

local TimerLabel = Instance.new("TextLabel")
TimerLabel.BackgroundTransparency = 1
TimerLabel.Size = UDim2.fromScale(1, 1)
TimerLabel.FontFace = FontHeavy
TimerLabel.Text = "ENDS IN --"
TimerLabel.TextColor3 = Theme.Text
TimerLabel.TextSize = 10
TimerLabel.ZIndex = 4
TimerLabel.Parent = TimerPill

-- Minimize Button
local MinBtn = Instance.new("TextButton")
MinBtn.Name = "MinimizeButton"
MinBtn.AnchorPoint = Vector2.new(1, 0.5)
MinBtn.Position = UDim2.new(1, -12, 0.5, 0)
MinBtn.Size = UDim2.fromOffset(30, 30)
MinBtn.BackgroundColor3 = Theme.Row
MinBtn.BorderSizePixel = 0
MinBtn.FontFace = FontHeavy
MinBtn.Text = "-"
MinBtn.TextColor3 = Theme.Text
MinBtn.TextSize = 18
MinBtn.AutoButtonColor = false
MinBtn.ZIndex = 4
MinBtn.Parent = Header

local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(0, 8)
MinCorner.Parent = MinBtn

local MinStroke = Instance.new("UIStroke")
MinStroke.Color = Theme.Edge
MinStroke.Thickness = 2
MinStroke.Parent = MinBtn

-- Dragging via Header (clamped inside viewport, ignores MinimizeButton)
do
    local dragging = false
    local dragStart, startAbsPos = nil, nil
    TrackConn(Header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            local mPos = input.Position
            local btnPos, btnSize = MinBtn.AbsolutePosition, MinBtn.AbsoluteSize
            if mPos.X >= btnPos.X and mPos.X <= (btnPos.X + btnSize.X) and mPos.Y >= btnPos.Y and mPos.Y <= (btnPos.Y + btnSize.Y) then
                return
            end
            dragging = true
            dragStart = mPos
            startAbsPos = MainFrame.AbsolutePosition
        end
    end))
    TrackConn(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local cam = workspace.CurrentCamera
            local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
            local delta = input.Position - dragStart
            local sz = MainFrame.AbsoluteSize
            local newX = math.clamp(startAbsPos.X + delta.X, 4, math.max(4, vp.X - sz.X - 4))
            local newY = math.clamp(startAbsPos.Y + delta.Y, 4, math.max(4, vp.Y - sz.Y - 4))
            MainFrame.AnchorPoint = Vector2.new(0, 0)
            MainFrame.Position = UDim2.fromOffset(newX, newY)
        end
    end))
    TrackConn(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
end

-- Content Container
local Content = Instance.new("Frame")
Content.Name = "Content"
Content.Position = UDim2.fromOffset(12, 72)
Content.Size = UDim2.new(1, -24, 1, -82)
Content.BackgroundTransparency = 1
Content.Parent = MainFrame

local ContentLayout = Instance.new("UIListLayout")
ContentLayout.Padding = UDim.new(0, 8)
ContentLayout.SortOrder = Enum.SortOrder.LayoutOrder
ContentLayout.Parent = Content

-- Helper: HVUI Quest Progress Card
local function CreateQuestCard(order, titleText, descText)
    local card = Instance.new("Frame")
    card.LayoutOrder = order
    card.Size = UDim2.new(1, 0, 0, 56)
    card.BackgroundColor3 = Theme.Row
    card.BorderSizePixel = 0
    card.Parent = Content

    local cCorner = Instance.new("UICorner")
    cCorner.CornerRadius = UDim.new(0, 10)
    cCorner.Parent = card

    local cStroke = Instance.new("UIStroke")
    cStroke.Color = Theme.Edge
    cStroke.Thickness = 2
    cStroke.Parent = card

    local title = Instance.new("TextLabel")
    title.BackgroundTransparency = 1
    title.Position = UDim2.fromOffset(12, 6)
    title.Size = UDim2.new(1, -88, 0, 16)
    title.FontFace = FontHeavy
    title.Text = titleText
    title.TextColor3 = Theme.Text
    title.TextSize = 12
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = card

    local count = Instance.new("TextLabel")
    count.BackgroundTransparency = 1
    count.Position = UDim2.new(1, -76, 0, 6)
    count.Size = UDim2.fromOffset(64, 16)
    count.FontFace = FontHeavy
    count.Text = "0 / 0"
    count.TextColor3 = Theme.Gold
    count.TextSize = 12
    count.TextXAlignment = Enum.TextXAlignment.Right
    count.Parent = card

    local desc = Instance.new("TextLabel")
    desc.BackgroundTransparency = 1
    desc.Position = UDim2.fromOffset(12, 22)
    desc.Size = UDim2.new(1, -24, 0, 14)
    desc.FontFace = FontMedium
    desc.Text = descText
    desc.TextColor3 = Theme.TextMuted
    desc.TextSize = 10
    desc.TextXAlignment = Enum.TextXAlignment.Left
    desc.Parent = card

    local track = Instance.new("Frame")
    track.Position = UDim2.fromOffset(12, 40)
    track.Size = UDim2.new(1, -24, 0, 8)
    track.BackgroundColor3 = Theme.Inset
    track.BorderSizePixel = 0
    track.Parent = card

    local tCorner = Instance.new("UICorner")
    tCorner.CornerRadius = UDim.new(0.5, 0)
    tCorner.Parent = track

    local fill = Instance.new("Frame")
    fill.Size = UDim2.fromScale(0, 1)
    fill.BackgroundColor3 = Color3.new(1, 1, 1)
    fill.BorderSizePixel = 0
    fill.Parent = track

    local fCorner = Instance.new("UICorner")
    fCorner.CornerRadius = UDim.new(0.5, 0)
    fCorner.Parent = fill

    local fGrad = Instance.new("UIGradient")
    fGrad.Color = ColorSequence.new(Theme.Green, Theme.GreenDeep)
    fGrad.Parent = fill

    return {
        Count = count,
        Fill = fill,
    }
end

local DeliveryCard = CreateQuestCard(1, "SPECIAL DELIVERY", "Drop presents from Santa's sleigh (Free Ride)")
local RescueCard = CreateQuestCard(2, "HOLIDAY RESCUE", "Revive knocked-down runners in a match")

-- Reward / Badge Card
local RewardCard = Instance.new("Frame")
RewardCard.LayoutOrder = 3
RewardCard.Size = UDim2.new(1, 0, 0, 52)
RewardCard.BackgroundColor3 = Theme.Surface
RewardCard.BorderSizePixel = 0
RewardCard.Parent = Content

local rCorner = Instance.new("UICorner")
rCorner.CornerRadius = UDim.new(0, 10)
rCorner.Parent = RewardCard

local rStroke = Instance.new("UIStroke")
rStroke.Color = Theme.Edge
rStroke.Thickness = 2
rStroke.Parent = RewardCard

local RewardTitle = Instance.new("TextLabel")
RewardTitle.BackgroundTransparency = 1
RewardTitle.Position = UDim2.fromOffset(12, 7)
RewardTitle.Size = UDim2.new(1, -124, 0, 16)
RewardTitle.FontFace = FontHeavy
RewardTitle.Text = "CANDY CANE SHIV + UGC BADGE"
RewardTitle.TextColor3 = Theme.Gold
RewardTitle.TextSize = 11
RewardTitle.TextXAlignment = Enum.TextXAlignment.Left
RewardTitle.Parent = RewardCard

local RewardSub = Instance.new("TextLabel")
RewardSub.BackgroundTransparency = 1
RewardSub.Position = UDim2.fromOffset(12, 25)
RewardSub.Size = UDim2.new(1, -124, 0, 16)
RewardSub.FontFace = FontMedium
RewardSub.Text = "Badge 3563171839952548: Checking..."
RewardSub.TextColor3 = Theme.TextSecondary
RewardSub.TextSize = 10
RewardSub.TextXAlignment = Enum.TextXAlignment.Left
RewardSub.Parent = RewardCard

local ClaimBtn = Instance.new("TextButton")
ClaimBtn.AnchorPoint = Vector2.new(1, 0.5)
ClaimBtn.Position = UDim2.new(1, -10, 0.5, 0)
ClaimBtn.Size = UDim2.fromOffset(98, 32)
ClaimBtn.BackgroundColor3 = Color3.new(1, 1, 1)
ClaimBtn.BorderSizePixel = 0
ClaimBtn.FontFace = FontHeavy
ClaimBtn.Text = "LOCKED"
ClaimBtn.TextColor3 = Theme.Text
ClaimBtn.TextSize = 11
ClaimBtn.AutoButtonColor = false
ClaimBtn.Parent = RewardCard

local cbCorner = Instance.new("UICorner")
cbCorner.CornerRadius = UDim.new(0, 8)
cbCorner.Parent = ClaimBtn

local cbStroke = Instance.new("UIStroke")
cbStroke.Color = Theme.Edge
cbStroke.Thickness = 2
cbStroke.Parent = ClaimBtn

local ClaimGrad = Instance.new("UIGradient")
ClaimGrad.Rotation = 90
ClaimGrad.Color = ColorSequence.new(Theme.Neutral, Color3.fromRGB(48, 48, 56))
ClaimGrad.Parent = ClaimBtn

TrackConn(ClaimBtn.Activated:Connect(function()
    if EventState.claimable and not EventState.claimed then
        WinterEventRemote:FireServer("Claim")
        SetStatus("Manual Claim fired!")
    else
        SyncEventState(true)
    end
end))

-- Toggles Section
local ToggleList = Instance.new("Frame")
ToggleList.LayoutOrder = 4
ToggleList.Size = UDim2.new(1, 0, 0, 152)
ToggleList.BackgroundColor3 = Theme.Row
ToggleList.BorderSizePixel = 0
ToggleList.Parent = Content

local tlCorner = Instance.new("UICorner")
tlCorner.CornerRadius = UDim.new(0, 10)
tlCorner.Parent = ToggleList

local tlStroke = Instance.new("UIStroke")
tlStroke.Color = Theme.Edge
tlStroke.Thickness = 2
tlStroke.Parent = ToggleList

local tlLayout = Instance.new("UIListLayout")
tlLayout.Padding = UDim.new(0, 4)
tlLayout.SortOrder = Enum.SortOrder.LayoutOrder
tlLayout.Parent = ToggleList

local tlPad = Instance.new("UIPadding")
tlPad.PaddingTop = UDim.new(0, 6)
tlPad.PaddingBottom = UDim.new(0, 6)
tlPad.PaddingLeft = UDim.new(0, 10)
tlPad.PaddingRight = UDim.new(0, 10)
tlPad.Parent = ToggleList

local ToggleWidgets = {}
local ToggleButtons = {}

local function CreateToggleRow(order, labelText, settingKey)
    local row = Instance.new("Frame")
    row.LayoutOrder = order
    row.Size = UDim2.new(1, 0, 0, 24)
    row.BackgroundTransparency = 1
    row.Parent = ToggleList

    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(1, -54, 1, 0)
    lbl.FontFace = FontBold
    lbl.Text = labelText
    lbl.TextColor3 = Theme.TextSecondary
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local btn = Instance.new("TextButton")
    btn.Name = "Toggle_" .. settingKey
    btn.AnchorPoint = Vector2.new(1, 0.5)
    btn.Position = UDim2.new(1, 0, 0.5, 0)
    btn.Size = UDim2.fromOffset(44, 20)
    btn.BorderSizePixel = 0
    btn.FontFace = FontHeavy
    btn.TextSize = 9
    btn.TextColor3 = Theme.Text
    btn.AutoButtonColor = false
    btn.Parent = row

    local bCorner = Instance.new("UICorner")
    bCorner.CornerRadius = UDim.new(0.5, 0)
    bCorner.Parent = btn

    local bStroke = Instance.new("UIStroke")
    bStroke.Color = Theme.Edge
    bStroke.Thickness = 1.5
    bStroke.Parent = btn

    local function Refresh()
        local on = Settings[settingKey] == true
        TweenService:Create(btn, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundColor3 = on and Theme.GreenDeep or Theme.Neutral,
        }):Play()
        btn.Text = on and "ON" or "OFF"
    end
    btn.BackgroundColor3 = (Settings[settingKey] == true) and Theme.GreenDeep or Theme.Neutral
    btn.Text = (Settings[settingKey] == true) and "ON" or "OFF"

    TrackConn(btn.Activated:Connect(function()
        Settings[settingKey] = not Settings[settingKey]
        if not Settings[settingKey] and (settingKey == "AutoAll" or settingKey == "AutoDelivery" or settingKey == "AutoRescue") then
            ClearNavigation()
        end
        Refresh()
        SaveSettings()
    end))

    ToggleWidgets[settingKey] = Refresh
    ToggleButtons[settingKey] = btn
end

CreateToggleRow(1, "Master Automation (Enable)", "AutoAll")
CreateToggleRow(2, "Auto Special Delivery (5/5)", "AutoDelivery")
CreateToggleRow(3, "Auto Holiday Rescue (3/3)", "AutoRescue")
CreateToggleRow(4, "Auto Claim Reward & Badge", "AutoClaim")
CreateToggleRow(5, "Safe Chaser Evasion & Crossing", "SafeEvasion")

-- Status Footer + Credit
local Footer = Instance.new("Frame")
Footer.LayoutOrder = 5
Footer.Size = UDim2.new(1, 0, 0, 48)
Footer.BackgroundColor3 = Theme.Inset
Footer.BorderSizePixel = 0
Footer.Parent = Content

local fCorner = Instance.new("UICorner")
fCorner.CornerRadius = UDim.new(0, 8)
fCorner.Parent = Footer

local fStroke = Instance.new("UIStroke")
fStroke.Color = Theme.Edge
fStroke.Thickness = 1.5
fStroke.Parent = Footer

local TelemetryLabel = Instance.new("TextLabel")
TelemetryLabel.BackgroundTransparency = 1
TelemetryLabel.Position = UDim2.fromOffset(10, 5)
TelemetryLabel.Size = UDim2.new(1, -20, 0, 14)
TelemetryLabel.FontFace = FontBold
TelemetryLabel.Text = "Phase: -- | Role: -- | Credit: @FhriiXPloit"
TelemetryLabel.TextColor3 = Theme.Subtitle
TelemetryLabel.TextSize = 10
TelemetryLabel.TextXAlignment = Enum.TextXAlignment.Left
TelemetryLabel.TextTruncate = Enum.TextTruncate.AtEnd
TelemetryLabel.Parent = Footer

local StatusLabel = Instance.new("TextLabel")
StatusLabel.BackgroundTransparency = 1
StatusLabel.Position = UDim2.fromOffset(10, 22)
StatusLabel.Size = UDim2.new(1, -20, 0, 20)
StatusLabel.FontFace = FontMedium
StatusLabel.Text = "Initializing..."
StatusLabel.TextColor3 = Theme.TextSecondary
StatusLabel.TextSize = 10
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.TextTruncate = Enum.TextTruncate.AtEnd
StatusLabel.Parent = Footer

-- Minimize / Collapse behavior
local function ApplyMinimizeState(animate)
    local min = Settings.Minimized == true
    Content.Visible = not min
    local targetSize = min and UDim2.fromOffset(396, 64) or UDim2.fromOffset(396, 488)
    if animate then
        TweenService:Create(MainFrame, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = targetSize,
        }):Play()
    else
        MainFrame.Size = targetSize
    end
    MinBtn.Text = min and "+" or "-"
end
ApplyMinimizeState(false)

TrackConn(MinBtn.Activated:Connect(function()
    Settings.Minimized = not Settings.Minimized
    ApplyMinimizeState(true)
    SaveSettings()
end))

OnStateUpdated = function()
    if not Runtime.Alive then
        return
    end
    local dRatio = math.clamp(EventState.delivery / math.max(1, EventState.deliveryTarget), 0, 1)
    DeliveryCard.Count.Text = string.format("%d / %d", EventState.delivery, EventState.deliveryTarget)
    DeliveryCard.Fill.Size = UDim2.fromScale(dRatio, 1)

    local rRatio = math.clamp(EventState.rescue / math.max(1, EventState.rescueTarget), 0, 1)
    RescueCard.Count.Text = string.format("%d / %d", EventState.rescue, EventState.rescueTarget)
    RescueCard.Fill.Size = UDim2.fromScale(rRatio, 1)

    TimerLabel.Text = "ENDS IN " .. FormatEndsClock(EventState.endsAt - workspace:GetServerTimeNow())

    if EventState.claimed then
        ClaimBtn.Text = "CLAIMED"
        ClaimGrad.Color = ColorSequence.new(Theme.Green, Theme.GreenDeep)
    elseif EventState.claimable then
        ClaimBtn.Text = "CLAIM!"
        ClaimGrad.Color = ColorSequence.new(Theme.Gold, Color3.fromHex("E6A100"))
    else
        ClaimBtn.Text = "LOCKED"
        ClaimGrad.Color = ColorSequence.new(Theme.Neutral, Color3.fromRGB(48, 48, 56))
    end

    RewardSub.Text = string.format(
        "Badge %d: %s",
        BADGE_ID,
        EventState.badgeOwned and "OWNED" or (EventState.claimed and "Awarded / Syncing" or "Not Owned")
    )

    local phase = tostring(Session:GetAttribute("Phase") or "--")
    local role = tostring(LocalPlayer:GetAttribute("GameRole") or "Lobby")
    local inMatch = LocalPlayer:GetAttribute("InMatch") == true and "Match" or "Lobby"
    TelemetryLabel.Text = string.format("%s | %s (%s) | YouTube: @FhriiXPloit", phase, role, inMatch)
    StatusLabel.Text = Runtime.StatusText
end

-- Teardown registration
_G[SCRIPT_ID] = {
    Gui = ScreenGui,
    Runtime = Runtime,
    Settings = Settings,
    EventState = EventState,
    ToggleButtons = ToggleButtons,
    Cleanup = function()
        Runtime.Alive = false
        ClearNavigation()
        pcall(RunService.UnbindFromRenderStep, RunService, RENDER_BIND_NAME)
        local _, _, hum = GetCharacterParts()
        if hum then
            pcall(function()
                hum:Move(Vector3.zero, false)
            end)
        end
        if Runtime.ViewportConn then
            pcall(function()
                Runtime.ViewportConn:Disconnect()
            end)
            Runtime.ViewportConn = nil
        end
        for _, c in ipairs(Runtime.Connections) do
            pcall(function()
                c:Disconnect()
            end)
        end
        table.clear(Runtime.Connections)
        if Runtime.Gui then
            pcall(function()
                Runtime.Gui:Destroy()
            end)
            Runtime.Gui = nil
        end
    end,
}

-- ============================================================================
-- MAIN COORDINATOR LOOP
-- ============================================================================
task.spawn(function()
    SyncEventState(true)
    CheckBadgeOwnership(true)

    -- Dismiss welcome popup cleanly if unseen
    task.delay(0.5, function()
        if Runtime.Alive and not EventState.introSeen then
            pcall(function()
                WinterEventRemote:FireServer("Seen")
            end)
        end
    end)

    -- Periodic UI timer & state sync
    task.spawn(function()
        while Runtime.Alive do
            OnStateUpdated()
            if (os.clock() - Runtime.LastStateSyncAt) >= 10 then
                SyncEventState(true)
            end
            task.wait(1)
        end
    end)

    while Runtime.Alive do
        local okLoop, loopErr = pcall(function()
            if EventState.loaded and EventState.phase ~= "Live" then
                ClearNavigation()
                SetStatus("WinterEvent phase is " .. tostring(EventState.phase))
                task.wait(2)
                return
            end

            if not Settings.AutoAll then
                ClearNavigation()
                SetStatus("Paused — Master Automation is OFF.")
                task.wait(0.25)
                return
            end

            -- Step C: Claim reward & badge as soon as claimable
            if Settings.AutoClaim and EventState.claimable and not EventState.claimed then
                ClearNavigation()
                local now = os.clock()
                if (now - Runtime.LastClaimAt) >= 4.0 then
                    Runtime.LastClaimAt = now
                    SetStatus("Both quests complete — firing Claim for Badge + Knife...")
                    WinterEventRemote:FireServer("Claim")
                    task.wait(1.0)
                    SyncEventState(true)
                    CheckBadgeOwnership(true)
                end
                task.wait(0.5)
                return
            end

            if EventState.claimed then
                ClearNavigation()
                CheckBadgeOwnership(false)
                SetStatus(EventState.badgeOwned
                    and "COMPLETE! Giftsplosion Badge & Candy Cane Shiv verified."
                    or "Reward claimed! Verifying Giftsplosion Badge...")
                task.wait(2)
                return
            end

            local wantDelivery = Settings.AutoAll and Settings.AutoDelivery and (EventState.delivery < EventState.deliveryTarget)
            local wantRescue = Settings.AutoAll and Settings.AutoRescue and (EventState.rescue < EventState.rescueTarget)
            local canDeliveryNow = wantDelivery
                and LocalPlayer:GetAttribute("InMatch") ~= true
                and LocalPlayer:GetAttribute("WinterDelivery") == true
                and Session:GetAttribute("LobbyLayout") == nil

            -- Prioritize Delivery when in outdoor Lobby and WinterDelivery free ride is ready; otherwise run Rescue
            if canDeliveryNow then
                RunDeliveryStep()
            elseif wantRescue then
                RunRescueStep()
            elseif wantDelivery then
                ClearNavigation()
                if Session:GetAttribute("LobbyLayout") ~= nil then
                    SetStatus("Delivery waiting for outdoor map (currently in gym: " .. tostring(Session:GetAttribute("LobbyLayout")) .. ")...")
                elseif LocalPlayer:GetAttribute("WinterDelivery") ~= true then
                    SetStatus("Delivery waiting for WinterDelivery free-ride flag...")
                else
                    SetStatus("Delivery waiting for match/lobby readiness...")
                end
                task.wait(1.0)
            else
                ClearNavigation()
                SetStatus("Idle — enable an automation toggle to begin.")
                task.wait(0.5)
            end
        end)

        if not okLoop then
            Runtime.LastError = tostring(loopErr)
            ClearNavigation()
            SetStatus("Recovered from error: " .. Runtime.LastError)
            warn("[HV Giftsplosion]", loopErr)
            task.wait(1.0)
        end

        task.wait(0.12)
    end
end)
