--[[
    Pixel Blade — Giftsplosion 2026 Badge & Free UGC Automation
    Target Game: [CELESTIAL // GIFTSPLOSION] Pixel Blade (PlaceId: 18172550962, UniverseId: 6161049307)
    Target Reward: Giftsplosion Badge (ID: 233296233255480) -> Giftsplosion 2026 Partner Avatar/UGC Reward
    Author / Credit: @FhriiXPloit on YouTube
    UI Style: Native Pixel Blade HauntedTundra / FrostInvasion Retro-RPG Theme (Enum.Font.Arcade)
]]

local SCRIPT_ID = "PB_GIFTSPLOSION_AUTO"
local GUI_NAME = "PB_Giftsplosion_AutoGUI"
local NAV_BIND_NAME = "PB_Giftsplosion_Nav"
local CONFIG_FILE = "pixel_blade_giftsplosion_config.json"
local BADGE_ID = 233296233255480

-- ============================================================
-- 1. SINGLE-INSTANCE TEARDOWN
-- ============================================================
if type(_G[SCRIPT_ID]) == "table" and type(_G[SCRIPT_ID].Cleanup) == "function" then
    pcall(_G[SCRIPT_ID].Cleanup)
end

local Runtime = {
    Alive = true,
    Connections = {},
    Threads = {},
    Gui = nil,
    StatusText = "Initializing...",
    PhaseText = "Starting",
    BadgeOwned = false,
    BadgeCheckedAt = 0,
    BadgeCheckInFlight = false,
    KitingMode = false,
    VoteAttempts = {},
    LastTreeVoteAt = 0,
    LastBannerSig = "",
    LastBannerAt = 0,
    LastCutsceneSkipAt = 0,
    LastBootcampBeatAt = 0,
    LastDashAt = 0,
    LastSkill1At = 0,
    LastSkill2At = 0,
    LastAttackAt = 0,
    LastPotionAt = 0,
    LastReviveAt = 0,
    LastPadJoinAt = 0,
    LastPadStartAt = 0,
    LastRunVoteAt = 0,
    LastTeleportQueueAt = 0,
    LastActivityAt = 0,
    LastUiUpdateAt = 0,
    StuckTracker = { pos = nil, since = 0 },
    DebugLog = {},
}

_G[SCRIPT_ID] = Runtime

local function TrackConn(conn)
    if conn then
        table.insert(Runtime.Connections, conn)
    end
    return conn
end

local function Log(msg)
    local line = string.format("[%s] %s", os.date("%H:%M:%S"), tostring(msg))
    table.insert(Runtime.DebugLog, line)
    if #Runtime.DebugLog > 40 then
        table.remove(Runtime.DebugLog, 1)
    end
    print("[PB-Giftsplosion] " .. tostring(msg))
end

-- ============================================================
-- 2. SERVICES & SAFE HELPERS
-- ============================================================
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local PathfindingService = game:GetService("PathfindingService")
local HttpService = game:GetService("HttpService")
local BadgeService = game:GetService("BadgeService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local VirtualUser = nil
pcall(function() VirtualUser = game:GetService("VirtualUser") end)
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
    task.wait(0.1)
    LocalPlayer = Players.LocalPlayer
end

local function SafeRequire(inst)
    if not inst then return nil end
    local ok, mod = pcall(require, inst)
    if ok then return mod end
    return nil
end

local function GetChar()
    return LocalPlayer.Character
end

local function GetHRP()
    local c = GetChar()
    return c and c:FindFirstChild("HumanoidRootPart") or nil
end

local function GetHumanoid()
    local c = GetChar()
    return c and c:FindFirstChildOfClass("Humanoid") or nil
end

local function SafeDestroy(inst)
    if typeof(inst) == "Instance" then
        pcall(function() inst:Destroy() end)
    end
end

-- ============================================================
-- 3. SETTINGS PERSISTENCE (AUTO-SAVE & SCHEMA SANITIZATION)
-- ============================================================
local DEFAULT_SETTINGS = {
    AutoEnabled = true,
    AutoBootcamp = true,
    AutoJoinEventPad = true,
    AutoCombat = true,
    AutoUpgrades = true,
    AutoCollect = true,
    AutoSurvival = true,
    AutoSkipCutscenes = true,
    AutoTeleportBootstrap = true,
    Minimized = false,
    WindowPosX = 0.02,
    WindowPosY = 0.22,
}

local Settings = {}
for k, v in pairs(DEFAULT_SETTINGS) do
    Settings[k] = v
end

local function LoadSettings()
    if type(readfile) ~= "function" or type(isfile) ~= "function" then
        return
    end
    local okExists, exists = pcall(isfile, CONFIG_FILE)
    if not okExists or not exists then return end
    local okRead, raw = pcall(readfile, CONFIG_FILE)
    if not okRead or type(raw) ~= "string" or #raw == 0 then return end
    local okDec, data = pcall(function() return HttpService:JSONDecode(raw) end)
    if not okDec or type(data) ~= "table" then return end
    for k, def in pairs(DEFAULT_SETTINGS) do
        local val = data[k]
        if type(val) == type(def) then
            if type(val) == "number" then
                if val ~= val or val == math.huge or val == -math.huge then
                    Settings[k] = def
                elseif k == "WindowPosX" then
                    Settings[k] = math.clamp(val, 0.01, 0.85)
                elseif k == "WindowPosY" then
                    Settings[k] = math.clamp(val, 0.12, 0.85)
                else
                    Settings[k] = val
                end
            else
                Settings[k] = val
            end
        end
    end
end

local SaveScheduled = false
local function SaveSettings()
    if type(writefile) ~= "function" then return end
    if SaveScheduled then return end
    SaveScheduled = true
    task.defer(function()
        SaveScheduled = false
        local okEnc, encoded = pcall(function() return HttpService:JSONEncode(Settings) end)
        if okEnc and type(encoded) == "string" then
            pcall(writefile, CONFIG_FILE, encoded)
        end
    end)
end

LoadSettings()

-- ============================================================
-- 4. GAME MODULES (VERIFIED PATHS)
-- ============================================================
local src = ReplicatedStorage:WaitForChild("src", 15)
local components = src and SafeRequire(src:FindFirstChild("ecs") and src.ecs:FindFirstChild("components")) or nil
local network = src and SafeRequire(src:FindFirstChild("network")) or nil
local userInput = src and SafeRequire(src:FindFirstChild("client") and src.client:FindFirstChild("user_input")) or nil
local giftsplosionUtil = src and SafeRequire(src:FindFirstChild("giftsplosion_util")) or nil
local giftsplosionConfig = src and SafeRequire(src:FindFirstChild("configs") and src.configs:FindFirstChild("giftsplosion_config")) or nil
local uiThemeConfig = src and SafeRequire(src:FindFirstChild("configs") and src.configs:FindFirstChild("ui_theme_config")) or nil

local enumsFolder = src and src:FindFirstChild("types") and src.types:FindFirstChild("enums") or nil
local BootcampBeat = enumsFolder and SafeRequire(enumsFolder:FindFirstChild("BootcampBeat")) or {
    Arrived = "Arrived",
    BlockPressed = "BlockPressed",
    FreezeBlocked = "FreezeBlocked",
    SceneSkipped = "SceneSkipped",
}
local QuestClientEventId = enumsFolder and SafeRequire(enumsFolder:FindFirstChild("QuestClientEventId")) or {
    Dashed = "Dashed",
    MetClyde = "MetClyde",
    ArmoryLessonsDone = "ArmoryLessonsDone",
}
local RunVoteChoice = enumsFolder and SafeRequire(enumsFolder:FindFirstChild("RunVoteChoice")) or {
    Leave = "Leave",
    Replay = "Replay",
    Stay = "Stay",
}
local RunVoteKind = enumsFolder and SafeRequire(enumsFolder:FindFirstChild("RunVoteKind")) or {
    RaidContinue = "RaidContinue",
    RunOver = "RunOver",
}

-- ============================================================
-- 5. QUEUE_ON_TELEPORT RE-BOOTSTRAP
-- ============================================================
local function QueueSelfOnTeleport()
    if not Settings.AutoTeleportBootstrap then return end
    local now = os.clock()
    if now - Runtime.LastTeleportQueueAt < 10 then return end
    local qfunc = (syn and syn.queue_on_teleport)
        or queue_on_teleport
        or (fluxus and fluxus.queue_on_teleport)
    if type(qfunc) ~= "function" then return end
    Runtime.LastTeleportQueueAt = now
    local payload = [[
        task.spawn(function()
            local name = "pixel_blade_giftsplosion_ugc.lua"
            for _ = 1, 20 do
                if game:IsLoaded() then break end
                task.wait(0.5)
            end
            task.wait(3)
            if type(isfile) == "function" and type(loadfile) == "function" and isfile(name) then
                local fn = loadfile(name)
                if fn then pcall(fn) end
            end
        end)
    ]]
    pcall(qfunc, payload)
end

-- ============================================================
-- 6. ECS BRIDGE (CACHED, COOLDOWN-GUARDED GC RESOLUTION)
-- ============================================================
local Ecs = {
    World = nil,
    State = nil,
    Replicator = nil,
    LastScanAt = -999,
}

local function IsWorldValid(w)
    if type(w) ~= "table" or not components or not components.Place then return false end
    local ok, p = pcall(function() return w:get(components.Place, components.Place) end)
    return ok and type(p) == "table" and p.id ~= nil
end

local function ResolveEcs(force)
    if not components then return false end
    if not force and IsWorldValid(Ecs.World) and Ecs.State ~= nil then
        return true
    end
    local now = os.clock()
    if now - Ecs.LastScanAt < 2.5 then
        return IsWorldValid(Ecs.World)
    end
    Ecs.LastScanAt = now
    if type(getgc) ~= "function" then return false end

    local foundWorld, foundState = Ecs.World, Ecs.State
    local ok = pcall(function()
        for _, v in ipairs(getgc(true)) do
            if type(v) == "table" then
                if not foundState and rawget(v, "replicator") ~= nil and rawget(v, "local_player_entity") ~= nil then
                    foundState = v
                end
                if not IsWorldValid(foundWorld) and type(rawget(v, "query")) == "function" and type(rawget(v, "get")) == "function" then
                    local okP, placeVal = pcall(function() return v:get(components.Place, components.Place) end)
                    if okP and type(placeVal) == "table" and placeVal.id ~= nil then
                        foundWorld = v
                    end
                end
                if IsWorldValid(foundWorld) and foundState then
                    break
                end
            end
        end
    end)

    if ok then
        Ecs.World = foundWorld
        Ecs.State = foundState
        Ecs.Replicator = foundState and rawget(foundState, "replicator") or nil
    end
    return IsWorldValid(Ecs.World)
end

local function GetWorld()
    if IsWorldValid(Ecs.World) then
        return Ecs.World
    end
    ResolveEcs(false)
    return IsWorldValid(Ecs.World) and Ecs.World or nil
end

local function SafeGet(world, entity, comp)
    if not world or entity == nil or not comp then return nil end
    local ok, val = pcall(function()
        if not world:contains(entity) then return nil end
        return world:get(entity, comp)
    end)
    if ok then return val end
    return nil
end

local function SafeHas(world, entity, comp)
    if not world or entity == nil or not comp then return false end
    local ok, has = pcall(function()
        if not world:contains(entity) then return false end
        return world:has(entity, comp)
    end)
    return ok and has == true
end

local function GetLocalEntity(world)
    if not world or not components then return nil end
    if Ecs.State then
        local ent = rawget(Ecs.State, "local_player_entity")
        if ent and pcall(function() return world:contains(ent) end) then
            local okC, c = pcall(function() return world:contains(ent) end)
            if okC and c then return ent end
        end
    end
    local found = nil
    pcall(function()
        for e, p in world:query(components.Player) do
            if p == LocalPlayer then
                found = e
                break
            end
        end
    end)
    if not found then
        pcall(function()
            for e in world:query(components.Local) do
                found = e
                break
            end
        end)
    end
    return found
end

local function GetServerEntity(ent)
    if not ent or not Ecs.Replicator then return nil end
    local ok, s = pcall(function() return Ecs.Replicator:get_server_entity(ent) end)
    if ok then return s end
    return nil
end

local function GetPlaceId(world)
    if not world or not components or not components.Place then return nil end
    local p = SafeGet(world, components.Place, components.Place)
    return p and p.id or nil
end

local function GetQuests(world, lpEnt)
    if not world or not lpEnt or not components or not components.Quests then return nil end
    return SafeGet(world, lpEnt, components.Quests)
end

local function ParseVector3(v)
    if typeof(v) == "Vector3" then return v end
    if typeof(v) == "CFrame" then return v.Position end
    if type(v) == "string" then
        local x, y, z = v:match("([%-%d%.]+)%s*,%s*([%-%d%.]+)%s*,%s*([%-%d%.]+)")
        if x and y and z then
            return Vector3.new(tonumber(x), tonumber(y), tonumber(z))
        end
    end
    return nil
end

local function GetEntityPos(world, ent)
    if not world or not ent then return nil end
    local rp = components.RootPart and SafeGet(world, ent, components.RootPart)
    if typeof(rp) == "Instance" and rp:IsA("BasePart") then
        return rp.Position
    end
    local m = components.Model and SafeGet(world, ent, components.Model)
    if typeof(m) == "Instance" then
        if m:IsA("BasePart") then
            return m.Position
        elseif m:IsA("Model") then
            local ok, pv = pcall(function() return m:GetPivot().Position end)
            if ok and typeof(pv) == "Vector3" then return pv end
        end
    end
    local tr = components.Transform and SafeGet(world, ent, components.Transform)
    return ParseVector3(tr)
end

-- ============================================================
-- 7. NON-BLOCKING BADGE VERIFICATION & ANTI-AFK
-- ============================================================
local function CheckBadgeOwnership(force)
    if Runtime.BadgeOwned then
        return true
    end
    local now = os.clock()
    local interval = force and 3 or 15
    if Runtime.BadgeCheckInFlight or (now - Runtime.BadgeCheckedAt < interval) then
        return Runtime.BadgeOwned
    end
    Runtime.BadgeCheckedAt = now
    Runtime.BadgeCheckInFlight = true
    task.spawn(function()
        local ok, has = pcall(function()
            return BadgeService:UserHasBadgeAsync(LocalPlayer.UserId, BADGE_ID)
        end)
        Runtime.BadgeCheckInFlight = false
        if not Runtime.Alive then return end
        if ok and has == true then
            Runtime.BadgeOwned = true
            local hum = GetHumanoid()
            if hum then pcall(function() hum:Move(Vector3.zero, false) end) end
            Log("VERIFIED: Badge " .. tostring(BADGE_ID) .. " is OWNED!")
        end
    end)
    return Runtime.BadgeOwned
end

local function HandleAntiAfk(world, lpEnt)
    local now = os.clock()
    local isAfk = (world and lpEnt and components and ((components.Afk and SafeHas(world, lpEnt, components.Afk)) or (components.RunIdle and SafeHas(world, lpEnt, components.RunIdle)))) == true
    local interval = isAfk and 2.0 or 18.0
    if now - Runtime.LastActivityAt >= interval then
        Runtime.LastActivityAt = now
        if network and network.player_activity and type(network.player_activity.fire) == "function" then
            pcall(network.player_activity.fire)
        end
    end
end

TrackConn(LocalPlayer.Idled:Connect(function()
    if VirtualUser and Runtime.Alive then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new(0, 0))
        end)
    end
end))

-- ============================================================
-- 8. SMOOTH 60HZ NAVIGATION & PATHFINDING CONTROLLER
-- ============================================================
local Nav = {
    Goal = nil,
    StopDist = 5,
    FaceTarget = nil,
    AllowStepFallback = true,
    Waypoints = nil,
    WpIndex = 1,
    LastPathAt = 0,
    LastPathGoal = nil,
    PathInFlight = false,
    Reached = false,
    SmoothedKiteDir = nil,
    StuckPos = nil,
    StuckSince = 0,
    StuckCount = 0,
    StrafeUntil = 0,
    StrafeSign = 1,
    WantJumpUntil = 0,
}

local function MakeWorldRayParams()
    local mapFolder = Workspace:FindFirstChild("map")
    local params = RaycastParams.new()
    if mapFolder then
        params.FilterType = Enum.RaycastFilterType.Include
        params.FilterDescendantsInstances = { mapFolder, Workspace.Terrain }
    else
        params.FilterType = Enum.RaycastFilterType.Exclude
        local c = GetChar()
        params.FilterDescendantsInstances = c and { c } or {}
    end
    return params, mapFolder ~= nil
end

local function HasGroundBelow(pos)
    local params, usedMap = MakeWorldRayParams()
    local res = Workspace:Raycast(pos + Vector3.new(0, 4, 0), Vector3.new(0, -35, 0), params)
    if res and res.Instance and res.Instance.CanCollide then
        return res.Position
    end
    if usedMap then
        local fallback = RaycastParams.new()
        fallback.FilterType = Enum.RaycastFilterType.Exclude
        local c = GetChar()
        fallback.FilterDescendantsInstances = c and { c } or {}
        local res2 = Workspace:Raycast(pos + Vector3.new(0, 4, 0), Vector3.new(0, -35, 0), fallback)
        if res2 and res2.Instance and res2.Instance.CanCollide then
            return res2.Position
        end
    end
    return nil
end

local function HasClearLineOfSight(fromPos, toPos)
    local diff = Vector3.new(toPos.X - fromPos.X, toPos.Y - fromPos.Y, toPos.Z - fromPos.Z)
    if math.abs(diff.Y) > 5 then
        return false
    end
    local flat = Vector3.new(diff.X, 0, diff.Z)
    if flat.Magnitude < 2 then
        return true
    end
    local params = MakeWorldRayParams()
    local origin = fromPos + Vector3.new(0, 2.2, 0)
    local hit = Workspace:Raycast(origin, Vector3.new(flat.X, 0, flat.Z), params)
    if hit and hit.Instance and hit.Instance.CanCollide then
        return false
    end
    return true
end

local function StopMoving(clearFace)
    Nav.Goal = nil
    Nav.Waypoints = nil
    Nav.WpIndex = 1
    Nav.Reached = true
    Nav.StuckPos = nil
    Nav.StuckCount = 0
    Nav.StrafeUntil = 0
    if clearFace ~= false then
        Nav.FaceTarget = nil
    end
    local hum = GetHumanoid()
    if hum then
        pcall(function() hum:Move(Vector3.zero, false) end)
        if Nav._BaseWalk then
            pcall(function() hum.WalkSpeed = Nav._BaseWalk end)
            Nav._BaseWalk = nil
        end
    end
end

local function RequestPathAsync(fromPos, toPos)
    if Nav.PathInFlight then return end
    Nav.PathInFlight = true
    Nav.LastPathAt = os.clock()
    Nav.LastPathGoal = toPos
    task.spawn(function()
        local ok, path = pcall(function()
            local p = PathfindingService:CreatePath({
                AgentRadius = 2.5,
                AgentHeight = 5.5,
                AgentCanJump = true,
                WaypointSpacing = 6,
            })
            p:ComputeAsync(fromPos, toPos)
            return p
        end)
        Nav.PathInFlight = false
        if not Runtime.Alive or not Nav.Goal then return end
        if ok and path and path.Status == Enum.PathStatus.Success then
            local wps = path:GetWaypoints()
            if #wps >= 2 then
                Nav.Waypoints = wps
                Nav.WpIndex = 2
                return
            end
        end
        Nav.Waypoints = nil
        Nav.WpIndex = 1
    end)
end

-- Smoothly turn only when stationary (never fight AutoRotate while walking)
local function FacePosition(targetPos)
    Nav.FaceTarget = targetPos
end

local function MoveToward(targetPos, stopDist, allowStepFallback)
    local hrp = GetHRP()
    if not hrp or not targetPos then return false end
    stopDist = stopDist or 5
    local flatDist = Vector3.new(targetPos.X - hrp.Position.X, 0, targetPos.Z - hrp.Position.Z).Magnitude

    local goalChanged = (not Nav.Goal) or (Nav.Goal - targetPos).Magnitude > 3
    Nav.Goal = targetPos
    Nav.StopDist = stopDist
    Nav.AllowStepFallback = (allowStepFallback ~= false)

    if Nav.Reached then
        if flatDist > stopDist + 2.4 then
            Nav.Reached = false
        else
            return true
        end
    elseif flatDist <= stopDist then
        Nav.Reached = true
        local hum = GetHumanoid()
        if hum then pcall(function() hum:Move(Vector3.zero, false) end) end
        return true
    end

    if goalChanged and Nav.LastPathGoal and (Nav.LastPathGoal - targetPos).Magnitude > 8 then
        Nav.Waypoints = nil
        Nav.WpIndex = 1
    end
    return false
end

-- Post-Input RenderStep Locomotion (priority 101 runs strictly AFTER ControlModule at 100)
pcall(function() RunService:UnbindFromRenderStep(NAV_BIND_NAME) end)
RunService:BindToRenderStep(NAV_BIND_NAME, Enum.RenderPriority.Input.Value + 1, function(dt)
    if not Runtime.Alive or not Settings.AutoEnabled then
        return
    end
    local hrp = GetHRP()
    local hum = GetHumanoid()
    if not hrp or not hum or hum.Health <= 0 then
        return
    end
    if not hum.AutoRotate then
        hum.AutoRotate = true
    end

    local now = os.clock()
    local goal = Nav.Goal

    if not goal then
        if Nav._BaseWalk and hum.WalkSpeed ~= Nav._BaseWalk then
            hum.WalkSpeed = Nav._BaseWalk
            Nav._BaseWalk = nil
        end
        if Nav.FaceTarget then
            local flatLook = Vector3.new(Nav.FaceTarget.X, hrp.Position.Y, Nav.FaceTarget.Z)
            if (flatLook - hrp.Position).Magnitude > 0.4 then
                local desired = CFrame.lookAt(hrp.Position, flatLook)
                hrp.CFrame = hrp.CFrame:Lerp(desired, math.min(1, dt * 14))
            end
        end
        return
    end

    local goalOffset = Vector3.new(goal.X - hrp.Position.X, 0, goal.Z - hrp.Position.Z)
    local goalDist = goalOffset.Magnitude

    -- Stop / resume hysteresis to prevent jitter around stopDist
    if Nav.Reached then
        if goalDist > Nav.StopDist + 2.4 then
            Nav.Reached = false
        else
            hum:Move(Vector3.zero, false)
            local facePt = Nav.FaceTarget or goal
            local flatLook = Vector3.new(facePt.X, hrp.Position.Y, facePt.Z)
            if (flatLook - hrp.Position).Magnitude > 0.4 then
                local desired = CFrame.lookAt(hrp.Position, flatLook)
                hrp.CFrame = hrp.CFrame:Lerp(desired, math.min(1, dt * 14))
            end
            return
        end
    elseif goalDist <= Nav.StopDist then
        Nav.Reached = true
        Nav.Waypoints = nil
        Nav.StuckPos = nil
        Nav.StuckCount = 0
        hum:Move(Vector3.zero, false)
        return
    end

    -- Decide steer target: direct LOS or async Pathfinding waypoints
    local steerTarget = goal
    local clearLOS = HasClearLineOfSight(hrp.Position, goal)
    if clearLOS then
        Nav.Waypoints = nil
        Nav.WpIndex = 1
    else
        local needPath = (not Nav.Waypoints)
            or (not Nav.LastPathGoal)
            or ((Nav.LastPathGoal - goal).Magnitude > 8)
            or (now - Nav.LastPathAt >= 2.2)
        if needPath and (now - Nav.LastPathAt >= 1.0) then
            RequestPathAsync(hrp.Position, goal)
        end
        if Nav.Waypoints and Nav.WpIndex <= #Nav.Waypoints then
            local wp = Nav.Waypoints[Nav.WpIndex]
            while wp and Nav.WpIndex < #Nav.Waypoints do
                local wpDist = Vector3.new(wp.Position.X - hrp.Position.X, 0, wp.Position.Z - hrp.Position.Z).Magnitude
                if wpDist <= 4.5 then
                    Nav.WpIndex += 1
                    wp = Nav.Waypoints[Nav.WpIndex]
                else
                    break
                end
            end
            if wp then
                steerTarget = wp.Position
                if wp.Action == Enum.PathWaypointAction.Jump and hum.FloorMaterial ~= Enum.Material.Air then
                    Nav.WantJumpUntil = now + 0.15
                end
            end
        end
    end

    local steerOffset = Vector3.new(steerTarget.X - hrp.Position.X, 0, steerTarget.Z - hrp.Position.Z)
    if steerOffset.Magnitude < 0.1 then
        hum:Move(Vector3.zero, false)
        return
    end
    local moveDir = steerOffset.Unit

    -- Temporary obstacle strafe after a gentle stuck jump
    if now < Nav.StrafeUntil then
        local right = Vector3.new(-moveDir.Z, 0, moveDir.X) * Nav.StrafeSign
        moveDir = (moveDir * 0.35 + right * 0.95).Unit
    end

    if not Nav._BaseWalk then
        Nav._BaseWalk = hum.WalkSpeed
    end
    if hum.WalkSpeed < 36 then
        hum.WalkSpeed = 36
    end
    local glide = math.min(math.max(goalDist - Nav.StopDist, 0), 52 * dt)
    if glide > 0.35 and clearLOS then
        local dest = hrp.Position + moveDir * glide
        local ground = HasGroundBelow(dest)
        if ground then
            hrp.CFrame = CFrame.new(ground + Vector3.new(0, 3.0, 0), ground + moveDir)
        else
            hrp.CFrame = CFrame.new(hrp.Position + moveDir * glide)
        end
    end
    hum:Move(moveDir, false)
    if now < Nav.WantJumpUntil then
        hum.Jump = true
    end

    -- Gentle anti-stuck detection (jump + strafe + repath; tiny grounded step only after 4.5s)
    if not Nav.StuckPos or (hrp.Position - Nav.StuckPos).Magnitude > 2.2 then
        Nav.StuckPos = hrp.Position
        Nav.StuckSince = now
        Nav.StuckCount = 0
    elseif (now - Nav.StuckSince) >= 1.0 then
        Nav.StuckCount += 1
        Nav.StuckSince = now
        Nav.StuckPos = hrp.Position
        if Nav.StuckCount <= 3 then
            Nav.WantJumpUntil = now + 0.15
            hum.Jump = true
            Nav.StrafeSign = -Nav.StrafeSign
            Nav.StrafeUntil = now + 0.55
            if now - Nav.LastPathAt >= 0.9 then
                RequestPathAsync(hrp.Position, goal)
            end
        elseif Nav.AllowStepFallback and Nav.Waypoints and Nav.WpIndex <= #Nav.Waypoints then
            local nextWp = Nav.Waypoints[math.min(Nav.WpIndex + 1, #Nav.Waypoints)]
            local ground = nextWp and HasGroundBelow(nextWp.Position)
            if ground then
                hrp.CFrame = CFrame.new(ground + Vector3.new(0, 3.2, 0))
            else
                Nav.WantJumpUntil = now + 0.15
                hum.Jump = true
            end
            Nav.StuckCount = 0
        else
            Nav.WantJumpUntil = now + 0.15
            hum.Jump = true
            Nav.StrafeSign = -Nav.StrafeSign
            Nav.StrafeUntil = now + 0.65
            Nav.StuckCount = 0
        end
    end
end)

local function FindNearestEnemy(world, lpEnt, maxDist)
    local hrp = GetHRP()
    if not hrp or not world or not components or not components.Enemy then return nil, nil, math.huge end
    maxDist = maxDist or 250

    local bestEnt, bestPos, bestDist, bestScore = nil, nil, math.huge, math.huge
    local treePos = nil
    if components.RaidTree then
        pcall(function()
            for te in world:query(components.RaidTree) do
                treePos = GetEntityPos(world, te)
                if treePos then break end
            end
        end)
    end

    pcall(function()
        for ent, hp in world:query(components.Health, components.Enemy) do
            if ent ~= lpEnt
                and not SafeHas(world, ent, components.Friendly)
                and not SafeHas(world, ent, components.Dead)
                and not SafeHas(world, ent, components.Eliminated)
                and not SafeHas(world, ent, components.Station)
                and not SafeHas(world, ent, components.RaidTree)
                and type(hp) == "table" and (hp.value or 0) > 0 then
                local pos = GetEntityPos(world, ent)
                if pos then
                    local d = (pos - hrp.Position).Magnitude
                    if d <= maxDist then
                        -- Prioritize closest enemy to player to maximize continuous hits/kills
                        local score = d
                        if treePos and d > 25 then
                            local dt = (pos - treePos).Magnitude
                            score = d + dt * 0.1
                        end
                        if score < bestScore then
                            bestScore = score
                            bestDist = d
                            bestEnt = ent
                            bestPos = pos
                        end
                    end
                end
            end
        end
    end)
    return bestEnt, bestPos, bestDist
end

local function FireCombatAttack(targetPos)
    if not userInput then return end
    local now = os.clock()
    if targetPos then
        FacePosition(targetPos)
    end
    -- Try skills first when off cooldown (safe conservative pacing)
    if now - Runtime.LastSkill1At >= 3.2 then
        Runtime.LastSkill1At = now
        pcall(function() userInput.skill_one:Fire(now) end)
    elseif now - Runtime.LastSkill2At >= 4.2 then
        Runtime.LastSkill2At = now
        pcall(function() userInput.skill_two:Fire(now) end)
    end
    if now - Runtime.LastAttackAt >= 0.28 then
        Runtime.LastAttackAt = now
        pcall(function() userInput.attack:Fire(now) end)
    end
end

local function FireDash(dir)
    if not userInput then return end
    local now = os.clock()
    if now - Runtime.LastDashAt < 1.6 then return end
    Runtime.LastDashAt = now
    pcall(function() userInput.dash:Fire(now, dir) end)
end

-- ============================================================
-- 9. SHARED SUBSYSTEMS (CUTSCENES, SURVIVAL, UPGRADES, LOOT)
-- ============================================================
local function HandleCutscenes(world, lpEnt)
    if not Settings.AutoSkipCutscenes then return false end
    local now = os.clock()
    local holding = false
    if world and components and components.Cutscene then
        local ok, active = pcall(function()
            for _ in world:query(components.Cutscene) do
                return true
            end
            return false
        end)
        holding = ok and active
    end
    if holding and network and network.skip_cutscene and (now - Runtime.LastCutsceneSkipAt >= 0.8) then
        Runtime.LastCutsceneSkipAt = now
        pcall(network.skip_cutscene.fire)
    end
    -- Dismiss NPC / Clyde dialogue buttons if visible
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if pg and (now - Runtime.LastCutsceneSkipAt >= 0.5) then
        pcall(function()
            for _, guiName in ipairs({ "Cutscene", "NpcDialogue", "ClydeDialogue" }) do
                local g = pg:FindFirstChild(guiName)
                if g then
                    for _, desc in ipairs(g:GetDescendants()) do
                        if desc:IsA("TextButton") and desc.Visible then
                            local t = (desc.Text or ""):lower()
                            if t:find("skip") or t:find("continue") or t:find("next") or t:find("ok") then
                                if type(firesignal) == "function" then
                                    Runtime.LastCutsceneSkipAt = now
                                    local okAct = pcall(firesignal, desc.Activated)
                                    if not okAct then
                                        pcall(firesignal, desc.MouseButton1Click)
                                    end
                                    return
                                end
                            end
                        end
                    end
                end
            end
        end)
    end
    return holding
end

local function HandleSurvival(world, lpEnt)
    if not Settings.AutoSurvival or not world or not lpEnt then return end
    local now = os.clock()

    -- Free revive only (NEVER trigger paid Robux prompts!)
    if SafeHas(world, lpEnt, components.Dead) and not SafeHas(world, lpEnt, components.Eliminated) then
        if now - Runtime.LastReviveAt >= 2.0 then
            local rev = components.Revives and SafeGet(world, lpEnt, components.Revives)
            local hasFree = type(rev) == "table" and (rev.infinite == true or (rev.count or 0) > 0)
            if hasFree and network and network.request_revive then
                Runtime.LastReviveAt = now
                pcall(network.request_revive.fire)
                Log("Triggered FREE revive.")
            end
        end
        return
    end

    -- Auto-drink potion when HP drops below 55%
    local hp = components.Health and SafeGet(world, lpEnt, components.Health)
    if type(hp) == "table" and (hp.max or 0) > 0 and (hp.value or 0) / hp.max < 0.55 then
        if now - Runtime.LastPotionAt >= 1.5 and components.Potions then
            local pots = SafeGet(world, lpEnt, components.Potions)
            if type(pots) == "table" then
                for slot, pinfo in ipairs(pots) do
                    if type(pinfo) == "table" and (pinfo.uses or 0) > 0 and (pinfo.ready_at or 0) <= workspace:GetServerTimeNow() then
                        Runtime.LastPotionAt = now
                        if network and network.use_potion then
                            pcall(network.use_potion.fire, slot)
                        elseif userInput then
                            pcall(function() userInput.use_potion:Fire(slot) end)
                        end
                        Log("Used potion slot " .. tostring(slot))
                        break
                    end
                end
            end
        end
    end
end

local function HandleUpgrades(world, lpEnt)
    if not Settings.AutoUpgrades or not world or not lpEnt or not network then return false end
    local now = os.clock()
    local acted = false

    -- 1. Raid Tree Village Upgrade Vote (GS_01 objective 3; independent cooldown + max 2 attempts per wave)
    if components.RaidTreeVote then
        local vote = SafeGet(world, components.RaidTreeVote, components.RaidTreeVote)
        if type(vote) == "table" and vote.chosen == nil and type(vote.options) == "table" and #vote.options > 0 then
            local wave = vote.wave or 0
            local attempts = Runtime.VoteAttempts[wave] or 0
            if attempts < 2 and (now - Runtime.LastTreeVoteAt >= 3.0) then
                Runtime.VoteAttempts[wave] = attempts + 1
                Runtime.LastTreeVoteAt = now
                pcall(network.raid_tree_vote_pick.fire, 1)
                Log(string.format("Voted for RaidTree upgrade option 1 (wave %s, try %d)", tostring(wave), attempts + 1))
                acted = true
            end
        end
    end

    -- 2. Level-Up Banner Picker
    if components.Banners then
        local banners = nil
        pcall(function()
            for _, b in world:query(components.Banners):with(components.Local) do
                banners = b
                break
            end
        end)
        if type(banners) == "table" and #banners > 0 then
            local sig = table.concat(banners, ",")
            if sig ~= Runtime.LastBannerSig or (now - Runtime.LastBannerAt >= 2.5) then
                Runtime.LastBannerSig = sig
                Runtime.LastBannerAt = now
                local pick = banners[1]
                -- Prefer survivability keywords first, then offense
                local bestScore = 0
                for _, id in ipairs(banners) do
                    local s = tostring(id):lower()
                    local sc = 0
                    if s:find("heal") or s:find("regen") or s:find("vamp") then sc = 6
                    elseif s:find("health") or s:find("shield") then sc = 5
                    elseif s:find("speed") then sc = 4
                    elseif s:find("damage") or s:find("strength") or s:find("crit") then sc = 2
                    end
                    if sc > bestScore then
                        bestScore = sc
                        pick = id
                    end
                end
                pcall(network.select_banner.fire, pick)
                Log("Selected banner: " .. tostring(pick))
                acted = true
            end
        end
    end

    return acted
end

local function HandlePresentsAndDrops(world, lpEnt)
    if not Settings.AutoCollect or not world or not lpEnt then return false end
    local hrp = GetHRP()
    if not hrp then return false end

    -- 1. Collect FallingPresent / landed presents in Workspace or ECS
    local presentTarget = nil
    local presentDist = math.huge
    if components.FallingPresent then
        pcall(function()
            for ent, fp in world:query(components.FallingPresent) do
                local pos = (type(fp) == "table" and ParseVector3(fp.to)) or GetEntityPos(world, ent)
                if pos then
                    local d = (pos - hrp.Position).Magnitude
                    if d < presentDist then
                        presentDist = d
                        presentTarget = pos
                    end
                end
            end
        end)
    end

    -- Also scan Workspace strictly for present / gift models or ProximityPrompts (ignore SecretChest etc.)
    if not presentTarget then
        pcall(function()
            for _, desc in ipairs(Workspace:GetDescendants()) do
                if desc:IsA("ProximityPrompt") and desc.Enabled then
                    local pn = desc.Parent and desc.Parent.Name:lower() or ""
                    local gn = desc.Parent and desc.Parent.Parent and desc.Parent.Parent.Name:lower() or ""
                    local on = (desc.ObjectText or ""):lower()
                    local an = (desc.ActionText or ""):lower()
                    local isPresent = pn:find("present") or pn:find("gift")
                        or gn:find("present") or gn:find("gift")
                        or on:find("present") or on:find("gift")
                        or an:find("present") or an:find("gift")
                    if isPresent then
                        local part = desc.Parent
                        if part:IsA("Model") then part = part.PrimaryPart or part:FindFirstChildWhichIsA("BasePart") end
                        if part and part:IsA("BasePart") then
                            local d = (part.Position - hrp.Position).Magnitude
                            if d < presentDist then
                                presentDist = d
                                presentTarget = part.Position
                                if d <= (desc.MaxActivationDistance + 4) and type(fireproximityprompt) == "function" then
                                    pcall(fireproximityprompt, desc)
                                end
                            end
                        end
                    end
                end
            end
        end)
    end

    if presentTarget then
        local arrived = MoveToward(presentTarget, 5, true)
        if arrived then
            -- Trigger nearby prompts or attack/touch breakables
            pcall(function()
                for _, desc in ipairs(Workspace:GetDescendants()) do
                    if desc:IsA("ProximityPrompt") and desc.Enabled then
                        local pn = desc.Parent and desc.Parent.Name:lower() or ""
                        local gn = desc.Parent and desc.Parent.Parent and desc.Parent.Parent.Name:lower() or ""
                        local on = (desc.ObjectText or ""):lower()
                        local isPresent = pn:find("present") or pn:find("gift") or gn:find("present") or gn:find("gift") or on:find("present") or on:find("gift")
                        if isPresent then
                            local part = desc.Parent
                            if part:IsA("Model") then part = part.PrimaryPart or part:FindFirstChildWhichIsA("BasePart") end
                            if part and part:IsA("BasePart") and (part.Position - hrp.Position).Magnitude <= desc.MaxActivationDistance + 6 then
                                if type(fireproximityprompt) == "function" then
                                    pcall(fireproximityprompt, desc)
                                end
                            end
                        end
                    end
                end
            end)
        end
        return true
    end

    -- 2. Pull local drops & collect spirits safely
    if components.Drop and components.AlignPosition then
        pcall(function()
            for _, _, ap in world:query(components.Drop, components.AlignPosition) do
                if typeof(ap) == "Instance" and ap:IsA("AlignPosition") then
                    ap.Position = hrp.Position
                end
            end
        end)
    end
    if components.SpiritOrb and network and network.collect_spirit then
        pcall(function()
            for _, orb in world:query(components.SpiritOrb) do
                if type(orb) == "table" and orb.code then
                    pcall(network.collect_spirit.fire, orb.code)
                end
            end
        end)
    end

    return false
end

-- ============================================================
-- 10. STAGE A — BOOTCAMP AUTO-CLEAR
-- ============================================================
local function RunBootcamp(world, lpEnt)
    if not Settings.AutoBootcamp then
        Runtime.StatusText = "PAUSED (Auto Bootcamp OFF)"
        return
    end
    local now = os.clock()
    local bt = components.BootcampTutorial and SafeGet(world, components.BootcampTutorial, components.BootcampTutorial)
    local phase = bt and bt.phase or "Unknown"
    Runtime.PhaseText = "Bootcamp: " .. tostring(phase)

    -- Handle Clyde intro/skip beats
    if phase == "Arrival" and network and network.bootcamp_beat and (now - Runtime.LastBootcampBeatAt >= 1.5) then
        Runtime.LastBootcampBeatAt = now
        pcall(network.bootcamp_beat.fire, BootcampBeat.Arrived)
    end
    if (phase == "Welcome" or phase == "Campfire") and network and network.bootcamp_beat and (now - Runtime.LastBootcampBeatAt >= 1.5) then
        Runtime.LastBootcampBeatAt = now
        pcall(network.bootcamp_beat.fire, BootcampBeat.SceneSkipped)
    end
    HandleCutscenes(world, lpEnt)

    -- Handle ParryFreeze lesson immediately (ParryFreeze tag sits on the Giant enemy entity!)
    local hasParryFreeze = false
    if components.ParryFreeze then
        local okPF, foundPF = pcall(function()
            for _ in world:query(components.ParryFreeze) do
                return true
            end
            return false
        end)
        hasParryFreeze = okPF and foundPF
    end
    if hasParryFreeze then
        Runtime.StatusText = "Bootcamp: Blocking ParryFreeze..."
        if network and network.bootcamp_beat and (now - Runtime.LastBootcampBeatAt >= 0.6) then
            Runtime.LastBootcampBeatAt = now
            pcall(network.bootcamp_beat.fire, BootcampBeat.FreezeBlocked)
            pcall(network.bootcamp_beat.fire, BootcampBeat.BlockPressed)
        end
        if userInput then
            pcall(function() userInput.blocked:Fire(now) end)
            task.delay(0.25, function()
                pcall(function() userInput.unblocked:Fire(os.clock()) end)
            end)
        end
        return
    end

    -- Handle LevelUp banner or RunVote end screen
    if HandleUpgrades(world, lpEnt) then
        Runtime.StatusText = "Bootcamp: Picking banner upgrade..."
        return
    end

    if components.RunVote then
        local rv = SafeGet(world, components.RunVote, components.RunVote)
        if type(rv) == "table" and not rv.resolved and network and network.run_end_vote and (now - Runtime.LastRunVoteAt >= 2.0) then
            Runtime.LastRunVoteAt = now
            QueueSelfOnTeleport()
            pcall(network.run_end_vote.fire, RunVoteChoice.Leave)
            Runtime.StatusText = "Bootcamp cleared! Returning to Lobby..."
            Log("Voted Leave at Bootcamp end screen.")
            return
        end
    end

    if phase == "Cleared" then
        Runtime.StatusText = "Bootcamp cleared! Leaving run..."
        if now - Runtime.LastRunVoteAt >= 3.0 then
            Runtime.LastRunVoteAt = now
            QueueSelfOnTeleport()
            if network and network.leave_run then
                pcall(network.leave_run.fire)
            end
        end
        return
    end

    -- Required lesson actions
    if phase == "Dash" then
        FireDash()
        if network and network.quest_client_event and (now - Runtime.LastBootcampBeatAt >= 2.1) then
            Runtime.LastBootcampBeatAt = now
            pcall(network.quest_client_event.fire, QuestClientEventId.Dashed)
        end
    elseif phase == "Ability" and userInput and (now - Runtime.LastSkill1At >= 1.5) then
        Runtime.LastSkill1At = now
        pcall(function() userInput.skill_one:Fire(now) end)
    elseif phase == "Giant" and network and network.bootcamp_beat and (now - Runtime.LastBootcampBeatAt >= 2.0) then
        Runtime.LastBootcampBeatAt = now
        pcall(network.bootcamp_beat.fire, BootcampBeat.BlockPressed)
    end

    -- Combat against nearest enemy
    local eEnt, ePos, eDist = FindNearestEnemy(world, lpEnt, 180)
    if eEnt and ePos then
        Runtime.StatusText = string.format("Bootcamp [%s]: Fighting (%.0fm)", tostring(phase), eDist)
        Nav.FaceTarget = ePos
        MoveToward(ePos, 5.5, true)
        if eDist <= 14 then
            FireCombatAttack(ePos)
        end
        return
    end

    -- Otherwise follow BootcampTutorial target waypoint
    local target = bt and ParseVector3(bt.target)
    if target then
        Runtime.StatusText = string.format("Bootcamp [%s]: Moving to objective", tostring(phase))
        MoveToward(target, 4, true)
        return
    end

    Runtime.StatusText = "Bootcamp [" .. tostring(phase) .. "]: Waiting..."
end

-- ============================================================
-- 11. STAGE B — LOBBY EVENT PAD ENTRY
-- ============================================================
local function RunLobby(world, lpEnt)
    if CheckBadgeOwnership(false) then
        Runtime.PhaseText = "COMPLETED"
        Runtime.StatusText = "GIFTSPLOSION BADGE OWNED! Task complete."
        return
    end
    if not Settings.AutoJoinEventPad then
        Runtime.StatusText = "PAUSED (Auto Join Event Pad OFF)"
        return
    end

    Runtime.PhaseText = "Lobby -> FrostInvasion"
    Runtime.KitingMode = false
    HandleCutscenes(world, lpEnt)

    -- Check FTUE stage in Lobby
    local ftue = components.FtueState and SafeGet(world, lpEnt, components.FtueState)
    local ftueStage = ftue and ftue.stage or "Done"

    -- Locate Frost King Invasion event pad
    local padEnt, padPart = nil, nil
    if giftsplosionUtil and type(giftsplosionUtil.event_pad) == "function" then
        local ok, e, p = pcall(giftsplosionUtil.event_pad, world)
        if ok then
            padEnt, padPart = e, p
        end
    end
    if not padEnt and components.Pad then
        local eventPlace = giftsplosionConfig and giftsplosionConfig.event_place or "FrostInvasion"
        pcall(function()
            for e, pd in world:query(components.Pad) do
                if type(pd) == "table" and pd.event_place == eventPlace then
                    padEnt = e
                    padPart = components.Model and SafeGet(world, e, components.Model) or nil
                    break
                end
            end
        end)
    end

    local now = os.clock()
    local padPos = nil
    if padPart and typeof(padPart) == "Instance" and padPart:IsA("BasePart") then
        padPos = padPart.Position
    elseif padEnt then
        padPos = GetEntityPos(world, padEnt)
    end

    local cdText = ""
    if padEnt and components.PadCountdown then
        local cd = SafeGet(world, padEnt, components.PadCountdown)
        if type(cd) == "table" and type(cd.remaining) == "number" and cd.remaining > 0 then
            cdText = string.format(" (%.0fs)", cd.remaining)
        end
    end

    if padPos then
        local arrived = MoveToward(padPos, 6, true)
        if arrived then
            Runtime.StatusText = "On FrostInvasion event pad — queuing..." .. cdText
        else
            Runtime.StatusText = "Moving to FrostInvasion event pad (FTUE: " .. tostring(ftueStage) .. ")"
        end
    else
        Runtime.StatusText = "Searching for FrostInvasion event pad (FTUE: " .. tostring(ftueStage) .. ")"
    end

    if padEnt then
        local serverPad = GetServerEntity(padEnt)
        if serverPad and network and network.join_pad and (now - Runtime.LastPadJoinAt >= 3.0) then
            -- Only fire join_pad if not already seated in this pad session
            local alreadyOn = false
            local ps = components.PadSession and SafeGet(world, padEnt, components.PadSession)
            if type(ps) == "table" and type(ps.members) == "table" then
                for _, uid in ipairs(ps.members) do
                    if uid == LocalPlayer.UserId then
                        alreadyOn = true
                        break
                    end
                end
            end
            QueueSelfOnTeleport()
            if not alreadyOn then
                Runtime.LastPadJoinAt = now
                pcall(network.join_pad.fire, serverPad)
                Log("Fired join_pad for FrostInvasion event pad.")
            elseif type(ps) == "table" and ps.global ~= true and network.start_pad_session and (now - Runtime.LastPadStartAt >= 3.0) then
                Runtime.LastPadStartAt = now
                pcall(network.start_pad_session.fire)
            end
        end
    end
end

-- ============================================================
-- 12. STAGE C — FROST KING INVASION AUTO-RUNNER
-- ============================================================
local function GetGS01Progress(world, lpEnt)
    local q = GetQuests(world, lpEnt)
    local gs = q and q.GS_01 or nil
    if type(gs) ~= "table" then
        return {
            accepted = false,
            completed = false,
            counts = { 0, 0, 0, 0, 0, 0 },
        }
    end
    return {
        accepted = true,
        completed = gs.completed == true,
        counts = type(gs.counts) == "table" and gs.counts or { 0, 0, 0, 0, 0, 0 },
    }
end

local function RunFrostInvasion(world, lpEnt)
    local now = os.clock()
    local rs = components.RaidState and SafeGet(world, components.RaidState, components.RaidState)
    local wave = type(rs) == "table" and (rs.wave or 0) or 0
    local gs = GetGS01Progress(world, lpEnt)
    local badgeSettled = SafeHas(world, lpEnt, components.GiftsplosionBadgeSettled)

    if CheckBadgeOwnership(gs.completed) then
        StopMoving(true)
        Runtime.PhaseText = "COMPLETED"
        Runtime.StatusText = "GIFTSPLOSION BADGE EARNED! All objectives done."
        return
    end
    if badgeSettled then
        CheckBadgeOwnership(true)
    end

    Runtime.PhaseText = string.format("FrostInvasion — Wave %d", wave)

    -- 1. Skip intro cutscene
    HandleCutscenes(world, lpEnt)

    -- 2. Survival (free revive / potion / eliminated wait)
    HandleSurvival(world, lpEnt)
    if SafeHas(world, lpEnt, components.Dead) then
        Runtime.KitingMode = false
        StopMoving(true)
        Runtime.StatusText = "Downed — waiting for free revive / respawn..."
        return
    end
    if SafeHas(world, lpEnt, components.Eliminated) then
        Runtime.KitingMode = false
        StopMoving(true)
        Runtime.StatusText = string.format("Wave %d: Eliminated — waiting for wave clear...", wave)
        return
    end

    -- 3. Priority: RaidTreeVote & Level-Up Banners
    if HandleUpgrades(world, lpEnt) then
        Runtime.StatusText = "Voting / selecting upgrade..."
        return
    end

    -- 4. Handle Run End / RaidContinue vote
    if components.RunVote then
        local rv = SafeGet(world, components.RunVote, components.RunVote)
        if type(rv) == "table" and not rv.resolved and network and network.run_end_vote and (now - Runtime.LastRunVoteAt >= 2.0) then
            Runtime.LastRunVoteAt = now
            if gs.completed then
                QueueSelfOnTeleport()
                pcall(network.run_end_vote.fire, RunVoteChoice.Leave)
                Runtime.StatusText = "GS_01 completed! Leaving run to finalize..."
            elseif rv.kind == RunVoteKind.RaidContinue then
                pcall(network.run_end_vote.fire, RunVoteChoice.Stay)
                Runtime.StatusText = "Continuing FrostInvasion..."
            else
                pcall(network.run_end_vote.fire, RunVoteChoice.Replay)
                Runtime.StatusText = "Replaying FrostInvasion..."
            end
            return
        end
    end

    -- 5. Present collection (if PresentCollect objective not yet completed)
    local needPresent = (gs.counts[4] or 0) < 1
    if needPresent and HandlePresentsAndDrops(world, lpEnt) then
        Runtime.StatusText = "Collecting FrostInvasion present..."
        return
    end

    -- 6. Passive spirit / drop pickup even after PresentCollect is done
    if Settings.AutoCollect then
        pcall(function()
            local hrp = GetHRP()
            if hrp and components.Drop and components.AlignPosition then
                for _, _, ap in world:query(components.Drop, components.AlignPosition) do
                    if typeof(ap) == "Instance" and ap:IsA("AlignPosition") then
                        ap.Position = hrp.Position
                    end
                end
            end
            if components.SpiritOrb and network and network.collect_spirit then
                for _, orb in world:query(components.SpiritOrb) do
                    if type(orb) == "table" and orb.code then
                        pcall(network.collect_spirit.fire, orb.code)
                    end
                end
            end
        end)
    end

    -- 7. Combat / Smart Survival Kiting Mode
    local treePos = nil
    if components.RaidTree then
        pcall(function()
            for te in world:query(components.RaidTree) do
                treePos = GetEntityPos(world, te)
                if treePos then break end
            end
        end)
    end

    if Settings.AutoCombat then
        local hp = components.Health and SafeGet(world, lpEnt, components.Health)
        local hpRatio = (type(hp) == "table" and (hp.max or 0) > 0) and ((hp.value or 0) / hp.max) or 1
        local killsCount = gs.counts[5] or 0
        local killsDone = killsCount >= 30

        -- Strictly HP-based kiting (plus gs.completed badge wait) with hysteresis.
        -- Never freeze at the RaidTree just because kills >= 30 while healthy!
        if Runtime.KitingMode then
            if not gs.completed and hpRatio >= 0.70 then
                Runtime.KitingMode = false
            end
        elseif gs.completed or hpRatio < 0.42 then
            Runtime.KitingMode = true
        end

        if Runtime.KitingMode then
            local hrp = GetHRP()
            local eEnt, ePos, eDist = FindNearestEnemy(world, lpEnt, 120)
            if hrp and eEnt and ePos and eDist <= 24 then
                local away = Vector3.new(hrp.Position.X - ePos.X, 0, hrp.Position.Z - ePos.Z)
                local rawDir = away.Magnitude > 0.1 and away.Unit or Vector3.new(1, 0, 0)
                if treePos then
                    local toTree = Vector3.new(treePos.X - hrp.Position.X, 0, treePos.Z - hrp.Position.Z)
                    if toTree.Magnitude > 60 then
                        rawDir = (rawDir + toTree.Unit * 0.85).Unit
                    end
                end
                -- Low-pass filter kite direction so arcs glide smoothly instead of zigzagging
                if Nav.SmoothedKiteDir and Nav.SmoothedKiteDir.Magnitude > 0.1 then
                    local blended = Nav.SmoothedKiteDir:Lerp(rawDir, 0.25)
                    Nav.SmoothedKiteDir = blended.Magnitude > 0.05 and blended.Unit or rawDir
                else
                    Nav.SmoothedKiteDir = rawDir
                end
                local awayDir = Nav.SmoothedKiteDir
                local retreatRaw = hrp.Position + awayDir * 20
                local ground = HasGroundBelow(retreatRaw)
                local retreatPos = ground and (ground + Vector3.new(0, 3, 0)) or (treePos or hrp.Position + awayDir * 10)
                Nav.FaceTarget = nil
                MoveToward(retreatPos, 4, false)
                if eDist <= 12 then
                    FireDash(awayDir)
                end
                Runtime.StatusText = string.format("Wave %d: Survival kiting (HP %d%%, kills %d/30)", wave, math.floor(hpRatio * 100), killsCount)
                return
            elseif treePos then
                Nav.SmoothedKiteDir = nil
                Nav.FaceTarget = nil
                MoveToward(treePos, 18, false)
                Runtime.StatusText = string.format("Wave %d: Survival safe hold (HP %d%%, kills %d/30)", wave, math.floor(hpRatio * 100), killsCount)
                return
            end
            Nav.SmoothedKiteDir = nil
            Runtime.StatusText = string.format("Wave %d: Survival kiting (HP %d%%, kills %d/30)", wave, math.floor(hpRatio * 100), killsCount)
            return
        else
            Nav.SmoothedKiteDir = nil
        end

        local eEnt, ePos, eDist = FindNearestEnemy(world, lpEnt, 320)
        if eEnt and ePos then
            Runtime.StatusText = string.format("Wave %d: Engaging invader (%.0fm)", wave, eDist)
            Nav.FaceTarget = ePos
            MoveToward(ePos, 5.5, true)
            if eDist <= 14 then
                FireCombatAttack(ePos)
            end
            return
        end
    end

    -- 8. If no enemies visible, check presents/prompts again or hold near RaidTree
    if HandlePresentsAndDrops(world, lpEnt) then
        Runtime.StatusText = "Scanning & collecting drops/presents..."
        return
    end

    if treePos then
        MoveToward(treePos, 12, false)
        Runtime.StatusText = string.format("Wave %d: Defending village tree...", wave)
    else
        Runtime.StatusText = string.format("Wave %d: Waiting for invaders...", wave)
    end
end

-- ============================================================
-- 13. NATIVE PIXEL BLADE GUI (HauntedTundra / FrostInvasion Theme)
-- ============================================================
local ThemeSeed = (uiThemeConfig and uiThemeConfig.seeds and uiThemeConfig.seeds.HauntedTundra) or {
    border = Color3.fromHex("#8fd3e6"),
    panel = Color3.fromHex("#22303a"),
    panel_2 = Color3.fromHex("#3c5a68"),
    ink = Color3.fromHex("#12202a"),
    text = Color3.fromHex("#e6f4f9"),
    muted = Color3.fromHex("#a9c6d2"),
    accent_hi = Color3.fromHex("#cdf1ff"),
    accent = Color3.fromHex("#7fc4dd"),
    accent_low = Color3.fromHex("#2f6377"),
    accent_ink = Color3.fromHex("#08222c"),
    red = Color3.fromHex("#ff6d7a"),
}
local ColorSuccess = Color3.fromHex("#8fc94f")
local ColorGold = Color3.fromHex("#ffd061")
local NativeFont = Enum.Font.Arcade

local function DestroyPreviousGui(activeRoot)
    if typeof(Runtime.Gui) == "Instance" then
        SafeDestroy(Runtime.Gui)
        Runtime.Gui = nil
    end
    if typeof(activeRoot) == "Instance" then
        pcall(function()
            local old = activeRoot:FindFirstChild(GUI_NAME)
            if old then old:Destroy() end
        end)
    end
end

local function AttachScreenGuiSafely(screenGui)
    if type(gethui) == "function" then
        local okH, hui = pcall(gethui)
        if okH and typeof(hui) == "Instance" then
            DestroyPreviousGui(hui)
            local okSet = pcall(function() screenGui.Parent = hui end)
            if okSet and screenGui.Parent == hui then
                return hui
            end
        end
    end

    local okC, coreGui = pcall(game.GetService, game, "CoreGui")
    if okC and typeof(coreGui) == "Instance" then
        DestroyPreviousGui(coreGui)
        local okSet = pcall(function() screenGui.Parent = coreGui end)
        if okSet and screenGui.Parent == coreGui then
            return coreGui
        end
    end

    local pg = LocalPlayer:WaitForChild("PlayerGui")
    DestroyPreviousGui(pg)
    screenGui.Parent = pg
    return pg
end

local function AddCorner(parent, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 4)
    c.Parent = parent
    return c
end

local function AddStroke(parent, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or ThemeSeed.border
    s.Thickness = thickness or 2
    s.Transparency = transparency or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = GUI_NAME
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 50

local UIScaleObj = Instance.new("UIScale")
UIScaleObj.Parent = ScreenGui

local MainFrame, MiniPill
local CamResizeConn = nil

local function ClampWindowPosition(nx, ny)
    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    local active = (MiniPill and MiniPill.Visible) and MiniPill or MainFrame
    local absW = active and active.AbsoluteSize.X or (332 * UIScaleObj.Scale)
    local absH = active and active.AbsoluteSize.Y or (492 * UIScaleObj.Scale)
    if absW <= 0 then absW = 332 * UIScaleObj.Scale end
    if absH <= 0 then absH = 492 * UIScaleObj.Scale end
    local okIns, topLeftInset = pcall(function() return GuiService:GetGuiInset() end)
    local topInsetY = (okIns and typeof(topLeftInset) == "Vector2") and topLeftInset.Y or 58
    -- Account for RobloxGui topbar inset so AbsolutePosition.Y stays cleanly on-screen
    local minX = 0.005
    local minY = math.clamp((topInsetY + 10) / math.max(vp.Y, 1), 0.11, 0.22)
    local maxX = math.max(minX, (vp.X - absW - 4) / math.max(vp.X, 1))
    local maxY = math.max(minY, (vp.Y - absH - 4) / math.max(vp.Y, 1))
    return math.clamp(nx, minX, maxX), math.clamp(ny, minY, maxY)
end

local function UpdateResponsiveScale()
    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    local scale = math.clamp(math.min(vp.X / 1180, vp.Y / 680), 0.72, 1.15)
    UIScaleObj.Scale = scale
    if MainFrame and MiniPill then
        local cx, cy = ClampWindowPosition(Settings.WindowPosX, Settings.WindowPosY)
        Settings.WindowPosX, Settings.WindowPosY = cx, cy
        MainFrame.Position = UDim2.new(cx, 0, cy, 0)
        MiniPill.Position = UDim2.new(cx, 0, cy, 0)
    end
end

local function BindCameraListener()
    if CamResizeConn then
        pcall(function() CamResizeConn:Disconnect() end)
        CamResizeConn = nil
    end
    if Workspace.CurrentCamera then
        CamResizeConn = TrackConn(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateResponsiveScale))
    end
end
UpdateResponsiveScale()
BindCameraListener()
TrackConn(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    BindCameraListener()
    UpdateResponsiveScale()
end))

-- Minimized Floating Pill
MiniPill = Instance.new("TextButton")
MiniPill.Name = "MiniPill"
MiniPill.Size = UDim2.fromOffset(172, 34)
MiniPill.Position = UDim2.new(Settings.WindowPosX, 0, Settings.WindowPosY, 0)
MiniPill.BackgroundColor3 = ThemeSeed.panel
MiniPill.BorderSizePixel = 0
MiniPill.Font = NativeFont
MiniPill.Text = "PB GIFTSPLOSION [+]"
MiniPill.TextColor3 = ThemeSeed.accent_hi
MiniPill.TextSize = 11
MiniPill.AutoButtonColor = false
MiniPill.Visible = Settings.Minimized
MiniPill.Parent = ScreenGui
AddCorner(MiniPill, 5)
AddStroke(MiniPill, ThemeSeed.border, 2, 0)

-- Main Window
MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.fromOffset(332, 492)
MainFrame.Position = UDim2.new(Settings.WindowPosX, 0, Settings.WindowPosY, 0)
MainFrame.BackgroundColor3 = ThemeSeed.panel
MainFrame.BorderSizePixel = 0
MainFrame.Visible = not Settings.Minimized
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui
AddCorner(MainFrame, 6)
AddStroke(MainFrame, ThemeSeed.border, 2, 0)

local OuterGrad = Instance.new("UIGradient")
OuterGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, ThemeSeed.panel_2),
    ColorSequenceKeypoint.new(0.28, ThemeSeed.panel),
    ColorSequenceKeypoint.new(1, ThemeSeed.ink),
})
OuterGrad.Rotation = 90
OuterGrad.Parent = MainFrame

-- Title Header Bar (Draggable)
local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 34)
Header.BackgroundColor3 = ThemeSeed.ink
Header.BorderSizePixel = 0
Header.Parent = MainFrame

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -44, 1, 0)
TitleLabel.Position = UDim2.fromOffset(10, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Font = NativeFont
TitleLabel.Text = "PIXEL BLADE • GIFTSPLOSION"
TitleLabel.TextColor3 = ThemeSeed.accent_hi
TitleLabel.TextSize = 11
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = Header

local MinBtn = Instance.new("TextButton")
MinBtn.Name = "MinimizeBtn"
MinBtn.Size = UDim2.fromOffset(26, 22)
MinBtn.Position = UDim2.new(1, -32, 0.5, -11)
MinBtn.BackgroundColor3 = ThemeSeed.accent_low
MinBtn.BorderSizePixel = 0
MinBtn.Font = NativeFont
MinBtn.Text = "-"
MinBtn.TextColor3 = ThemeSeed.text
MinBtn.TextSize = 14
MinBtn.Parent = Header
AddCorner(MinBtn, 3)
AddStroke(MinBtn, ThemeSeed.border, 1, 0.25)

-- Pinned Sub-Header Credit Banner
local CreditBar = Instance.new("Frame")
CreditBar.Name = "CreditBar"
CreditBar.Size = UDim2.new(1, 0, 0, 20)
CreditBar.Position = UDim2.fromOffset(0, 34)
CreditBar.BackgroundColor3 = ThemeSeed.accent_low
CreditBar.BorderSizePixel = 0
CreditBar.Parent = MainFrame

local CreditLabel = Instance.new("TextLabel")
CreditLabel.Size = UDim2.new(1, -12, 1, 0)
CreditLabel.Position = UDim2.fromOffset(6, 0)
CreditLabel.BackgroundTransparency = 1
CreditLabel.Font = NativeFont
CreditLabel.Text = "Credit: @FhriiXPloit on YouTube"
CreditLabel.TextColor3 = ColorGold
CreditLabel.TextSize = 10
CreditLabel.Parent = CreditBar

-- Scrollable Body
local Body = Instance.new("ScrollingFrame")
Body.Name = "Body"
Body.Size = UDim2.new(1, -12, 1, -64)
Body.Position = UDim2.fromOffset(6, 58)
Body.BackgroundTransparency = 1
Body.BorderSizePixel = 0
Body.ScrollBarThickness = 4
Body.ScrollBarImageColor3 = ThemeSeed.accent
Body.AutomaticCanvasSize = Enum.AutomaticSize.Y
Body.CanvasSize = UDim2.new(0, 0, 0, 0)
Body.Parent = MainFrame

local BodyLayout = Instance.new("UIListLayout")
BodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
BodyLayout.Padding = UDim.new(0, 6)
BodyLayout.Parent = Body

local BodyPad = Instance.new("UIPadding")
BodyPad.PaddingTop = UDim.new(0, 2)
BodyPad.PaddingBottom = UDim.new(0, 8)
BodyPad.PaddingLeft = UDim.new(0, 2)
BodyPad.PaddingRight = UDim.new(0, 2)
BodyPad.Parent = Body

-- Status Card
local StatusCard = Instance.new("Frame")
StatusCard.Size = UDim2.new(1, 0, 0, 56)
StatusCard.BackgroundColor3 = ThemeSeed.ink
StatusCard.BorderSizePixel = 0
StatusCard.LayoutOrder = 1
StatusCard.Parent = Body
AddCorner(StatusCard, 4)
AddStroke(StatusCard, ThemeSeed.accent_low, 1.5, 0)

local PhaseLabel = Instance.new("TextLabel")
PhaseLabel.Size = UDim2.new(1, -14, 0, 18)
PhaseLabel.Position = UDim2.fromOffset(7, 5)
PhaseLabel.BackgroundTransparency = 1
PhaseLabel.Font = NativeFont
PhaseLabel.Text = "PHASE: Initializing"
PhaseLabel.TextColor3 = ThemeSeed.accent_hi
PhaseLabel.TextSize = 10
PhaseLabel.TextXAlignment = Enum.TextXAlignment.Left
PhaseLabel.TextTruncate = Enum.TextTruncate.AtEnd
PhaseLabel.Parent = StatusCard

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -14, 0, 28)
StatusLabel.Position = UDim2.fromOffset(7, 23)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Font = NativeFont
StatusLabel.Text = "STATUS: Waiting for ECS..."
StatusLabel.TextColor3 = ThemeSeed.muted
StatusLabel.TextSize = 10
StatusLabel.TextWrapped = true
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.TextYAlignment = Enum.TextYAlignment.Top
StatusLabel.Parent = StatusCard

-- GS_01 Objectives Tracker Card
local TrackerCard = Instance.new("Frame")
TrackerCard.Size = UDim2.new(1, 0, 0, 152)
TrackerCard.BackgroundColor3 = ThemeSeed.ink
TrackerCard.BorderSizePixel = 0
TrackerCard.LayoutOrder = 2
TrackerCard.Parent = Body
AddCorner(TrackerCard, 4)
AddStroke(TrackerCard, ThemeSeed.accent_low, 1.5, 0)

local TrackerHeader = Instance.new("TextLabel")
TrackerHeader.Size = UDim2.new(1, -14, 0, 18)
TrackerHeader.Position = UDim2.fromOffset(7, 5)
TrackerHeader.BackgroundTransparency = 1
TrackerHeader.Font = NativeFont
TrackerHeader.Text = "GS_01 • BADGE: 233296233255480"
TrackerHeader.TextColor3 = ColorGold
TrackerHeader.TextSize = 11
TrackerHeader.TextXAlignment = Enum.TextXAlignment.Left
TrackerHeader.Parent = TrackerCard

local ObjectiveSpecs = {
    { label = "1. Join Frost Invasion", max = 1 },
    { label = "2. Free frozen villagers", max = 1 },
    { label = "3. Choose village upgrade", max = 1 },
    { label = "4. Collect a present", max = 1 },
    { label = "5. Defeat frost invaders", max = 30 },
    { label = "6. Survive to wave 5", max = 5 },
}
local ObjectiveRows = {}
for idx, spec in ipairs(ObjectiveSpecs) do
    local row = Instance.new("TextLabel")
    row.Size = UDim2.new(1, -14, 0, 17)
    row.Position = UDim2.fromOffset(7, 25 + (idx - 1) * 17)
    row.BackgroundTransparency = 1
    row.Font = NativeFont
    row.Text = string.format("[ ] %s (0/%d)", spec.label, spec.max)
    row.TextColor3 = ThemeSeed.muted
    row.TextSize = 10
    row.TextXAlignment = Enum.TextXAlignment.Left
    row.TextTruncate = Enum.TextTruncate.AtEnd
    row.Parent = TrackerCard
    ObjectiveRows[idx] = row
end

local BadgeLabel = Instance.new("TextLabel")
BadgeLabel.Size = UDim2.new(1, -14, 0, 18)
BadgeLabel.Position = UDim2.fromOffset(7, 130)
BadgeLabel.BackgroundTransparency = 1
BadgeLabel.Font = NativeFont
BadgeLabel.Text = "BADGE STATUS: NOT OWNED"
BadgeLabel.TextColor3 = ThemeSeed.red
BadgeLabel.TextSize = 10
BadgeLabel.TextXAlignment = Enum.TextXAlignment.Left
BadgeLabel.Parent = TrackerCard

-- Toggle Factory (High-Contrast Switch Pill)
local ToggleUpdaters = {}
local function AddToggle(order, labelText, settingKey, onChanged)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 28)
    row.BackgroundColor3 = ThemeSeed.panel_2
    row.BackgroundTransparency = 0.25
    row.BorderSizePixel = 0
    row.LayoutOrder = order
    row.Parent = Body
    AddCorner(row, 4)
    AddStroke(row, ThemeSeed.ink, 1, 0.2)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -64, 1, 0)
    lbl.Position = UDim2.fromOffset(8, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = NativeFont
    lbl.Text = labelText
    lbl.TextColor3 = ThemeSeed.text
    lbl.TextSize = 10
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local pill = Instance.new("TextButton")
    pill.Size = UDim2.fromOffset(48, 20)
    pill.Position = UDim2.new(1, -55, 0.5, -10)
    pill.BorderSizePixel = 0
    pill.Text = ""
    pill.AutoButtonColor = false
    pill.Parent = row
    AddCorner(pill, 10)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(14, 14)
    knob.BorderSizePixel = 0
    knob.BackgroundColor3 = ThemeSeed.text
    knob.Parent = pill
    AddCorner(knob, 7)

    local function Refresh()
        local on = Settings[settingKey] == true
        pill.BackgroundColor3 = on and ColorSuccess or Color3.fromHex("#46505a")
        knob.Position = on and UDim2.fromOffset(31, 3) or UDim2.fromOffset(3, 3)
    end
    Refresh()
    ToggleUpdaters[settingKey] = Refresh

    TrackConn(pill.Activated:Connect(function()
        Settings[settingKey] = not Settings[settingKey]
        Refresh()
        SaveSettings()
        if onChanged then pcall(onChanged, Settings[settingKey]) end
    end))
end

AddToggle(10, "MASTER AUTO ENABLE", "AutoEnabled", function(on)
    if not on then
        StopMoving(true)
        Runtime.StatusText = "PAUSED (Master Auto is OFF)"
    else
        Runtime.StatusText = Runtime.BadgeOwned and "GIFTSPLOSION badge verified owned!" or "Resuming..."
    end
end)
AddToggle(11, "Auto Bootcamp Clear", "AutoBootcamp")
AddToggle(12, "Auto Join Event Pad", "AutoJoinEventPad")
AddToggle(13, "Auto Combat (Legit)", "AutoCombat")
AddToggle(14, "Auto Upgrades & Banners", "AutoUpgrades")
AddToggle(15, "Auto Presents & Drops", "AutoCollect")
AddToggle(16, "Auto Potion / Free Revive", "AutoSurvival")
AddToggle(17, "Auto Skip Cutscenes", "AutoSkipCutscenes")

-- Minimize / Restore
local function SetMinimized(min)
    Settings.Minimized = min == true
    MainFrame.Visible = not Settings.Minimized
    MiniPill.Visible = Settings.Minimized
    SaveSettings()
end

TrackConn(MinBtn.Activated:Connect(function()
    SetMinimized(true)
end))
TrackConn(MiniPill.Activated:Connect(function()
    SetMinimized(false)
end))

-- Dragging (works on mouse & touch)
local dragging, dragStart, startPos
local function BeginDrag(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
    end
end
TrackConn(Header.InputBegan:Connect(BeginDrag))
TrackConn(MiniPill.InputBegan:Connect(BeginDrag))
TrackConn(UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        local cam = Workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
        -- Position.Scale is relative to unscaled ScreenGui viewport, so do NOT divide delta by UIScale
        local nx, ny = ClampWindowPosition(
            startPos.X.Scale + delta.X / math.max(vp.X, 1),
            startPos.Y.Scale + delta.Y / math.max(vp.Y, 1)
        )
        MainFrame.Position = UDim2.new(nx, 0, ny, 0)
        MiniPill.Position = UDim2.new(nx, 0, ny, 0)
        Settings.WindowPosX = nx
        Settings.WindowPosY = ny
    end
end))
TrackConn(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if dragging then
            dragging = false
            SaveSettings()
        end
    end
end))

-- Restore / Check Badge Action Row
local BtnRow = Instance.new("Frame")
BtnRow.Size = UDim2.new(1, 0, 0, 26)
BtnRow.BackgroundTransparency = 1
BtnRow.LayoutOrder = 30
BtnRow.Parent = Body

local EnableAllBtn = Instance.new("TextButton")
EnableAllBtn.Size = UDim2.new(0.48, 0, 1, 0)
EnableAllBtn.BackgroundColor3 = ThemeSeed.accent_low
EnableAllBtn.BorderSizePixel = 0
EnableAllBtn.Font = NativeFont
EnableAllBtn.Text = "ENABLE ALL"
EnableAllBtn.TextColor3 = ThemeSeed.accent_hi
EnableAllBtn.TextSize = 9
EnableAllBtn.Parent = BtnRow
AddCorner(EnableAllBtn, 4)
AddStroke(EnableAllBtn, ThemeSeed.border, 1, 0.25)

local CheckBadgeBtn = Instance.new("TextButton")
CheckBadgeBtn.Size = UDim2.new(0.48, 0, 1, 0)
CheckBadgeBtn.Position = UDim2.new(0.52, 0, 0, 0)
CheckBadgeBtn.BackgroundColor3 = ThemeSeed.accent_low
CheckBadgeBtn.BorderSizePixel = 0
CheckBadgeBtn.Font = NativeFont
CheckBadgeBtn.Text = "CHECK BADGE"
CheckBadgeBtn.TextColor3 = ColorGold
CheckBadgeBtn.TextSize = 9
CheckBadgeBtn.Parent = BtnRow
AddCorner(CheckBadgeBtn, 4)
AddStroke(CheckBadgeBtn, ColorGold, 1, 0.35)

TrackConn(EnableAllBtn.Activated:Connect(function()
    for _, k in ipairs({ "AutoEnabled", "AutoBootcamp", "AutoJoinEventPad", "AutoCombat", "AutoUpgrades", "AutoCollect", "AutoSurvival", "AutoSkipCutscenes" }) do
        Settings[k] = true
        if ToggleUpdaters[k] then ToggleUpdaters[k]() end
    end
    Runtime.StatusText = Runtime.BadgeOwned and "GIFTSPLOSION badge verified owned!" or "Resuming..."
    SaveSettings()
end))
TrackConn(CheckBadgeBtn.Activated:Connect(function()
    task.spawn(function() CheckBadgeOwnership(true) end)
end))

AttachScreenGuiSafely(ScreenGui)
Runtime.Gui = ScreenGui
task.defer(UpdateResponsiveScale)

-- ============================================================
-- 14. UI REFRESH & CLEANUP
-- ============================================================
local function RefreshUI(world, lpEnt)
    local now = os.clock()
    if now - Runtime.LastUiUpdateAt < 0.25 then return end
    Runtime.LastUiUpdateAt = now

    pcall(function()
        PhaseLabel.Text = "PHASE: " .. tostring(Runtime.PhaseText)
        StatusLabel.Text = "STATUS: " .. tostring(Runtime.StatusText)

        if world and lpEnt then
            local gs = GetGS01Progress(world, lpEnt)
            for idx, spec in ipairs(ObjectiveSpecs) do
                local val = math.min(gs.counts[idx] or 0, spec.max)
                local done = gs.completed or val >= spec.max
                local row = ObjectiveRows[idx]
                row.Text = string.format("[%s] %s (%d/%d)", done and "X" or " ", spec.label, val, spec.max)
                row.TextColor3 = done and ColorSuccess or ThemeSeed.muted
            end
        end

        if Runtime.BadgeOwned then
            BadgeLabel.Text = "BADGE STATUS: OWNED (COMPLETE!)"
            BadgeLabel.TextColor3 = ColorSuccess
            MiniPill.Text = "GIFTSPLOSION [DONE]"
        else
            BadgeLabel.Text = "BADGE STATUS: NOT OWNED"
            BadgeLabel.TextColor3 = ThemeSeed.red
            MiniPill.Text = Settings.AutoEnabled and "PB GIFTSPLOSION [+]" or "PB PAUSED [+]"
        end
    end)
end

function Runtime.Cleanup()
    Runtime.Alive = false
    pcall(function() RunService:UnbindFromRenderStep(NAV_BIND_NAME) end)
    for _, conn in ipairs(Runtime.Connections) do
        pcall(function() conn:Disconnect() end)
    end
    table.clear(Runtime.Connections)
    local cur = coroutine.running()
    for _, th in ipairs(Runtime.Threads) do
        if typeof(th) == "thread" and th ~= cur then
            pcall(task.cancel, th)
        end
    end
    table.clear(Runtime.Threads)
    StopMoving(true)
    if Runtime.Gui then
        SafeDestroy(Runtime.Gui)
        Runtime.Gui = nil
    end
    Log("Cleaned up previous instance.")
end

-- ============================================================
-- 15. MAIN SUPERVISOR LOOP
-- ============================================================
local worker = task.spawn(function()
    Log("Started Pixel Blade Giftsplosion Auto (Badge " .. tostring(BADGE_ID) .. ")")
    CheckBadgeOwnership(true)
    QueueSelfOnTeleport()

    while Runtime.Alive do
        local okLoop, errLoop = pcall(function()
            local world = GetWorld()
            local lpEnt = world and GetLocalEntity(world) or nil

            if not Settings.AutoEnabled then
                StopMoving(true)
                Runtime.StatusText = "PAUSED (Master Auto is OFF)"
                RefreshUI(world, lpEnt)
                task.wait(0.4)
                return
            end

            HandleAntiAfk(world, lpEnt)

            if Runtime.BadgeOwned then
                StopMoving(true)
                Runtime.PhaseText = "COMPLETED"
                Runtime.StatusText = "GIFTSPLOSION badge verified owned!"
                RefreshUI(world, lpEnt)
                task.wait(2.0)
                return
            end

            if not world or not lpEnt then
                Runtime.PhaseText = "Connecting"
                Runtime.StatusText = "Waiting for ECS world & local entity..."
                RefreshUI(nil, nil)
                task.wait(0.8)
                return
            end

            local placeId = GetPlaceId(world)
            if placeId == "Bootcamp" then
                RunBootcamp(world, lpEnt)
            elseif placeId == "Lobby" then
                RunLobby(world, lpEnt)
            elseif placeId == "FrostInvasion" then
                RunFrostInvasion(world, lpEnt)
            else
                Runtime.PhaseText = "Place: " .. tostring(placeId)
                Runtime.StatusText = "Unsupported place — returning to Lobby..."
                if network and network.leave_run and (os.clock() - Runtime.LastRunVoteAt >= 5.0) then
                    Runtime.LastRunVoteAt = os.clock()
                    QueueSelfOnTeleport()
                    pcall(network.leave_run.fire)
                end
            end

            RefreshUI(world, lpEnt)
        end)

        if not okLoop then
            Runtime.StatusText = "Error: " .. tostring(errLoop):sub(1, 70)
            Log("Loop error: " .. tostring(errLoop))
        end

        task.wait(0.18)
    end
end)
table.insert(Runtime.Threads, worker)
