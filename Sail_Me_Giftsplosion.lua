--[[
    Sail Me! - Giftsplosion 2026 Free UGC Automation Hub
    Qualifying Target: Santa's Gift Helper (BadgeId 1222375529113673) -> Skellys Mask UGC (Giftsplosion Hub 132335197074703) + Cozy Set
    Verified Multi-Place Flow: BeginnerBattle (Leave) -> Lobby (Santa TalkPrompt + Claim/Go) -> Christmas (Sail + Ballistic Cannon Gift Shots)
    Credit: @FhriiXPloit (YouTube)
]]

local TARGET_GAME_ID = 10335163811
local PLACE_LOBBY = 124159981366805
local PLACE_BEGINNER = 110662766921766
local PLACE_CHRISTMAS = 139723923440999
local PLACE_GIFTSPLOSION_HUB = 132335197074703
local WINTER_BADGE_ID = 1222375529113673
local GIVE_GOAL = 15
local KEEP_AT_MOST = 7

if game.GameId ~= TARGET_GAME_ID then
    return
end

local SCRIPT_ID = "__SAIL_ME_GIFTSPLOSION_CLEANUP__"
local GUI_NAME = "SailMeGiftsplosionHub_FhriiXPloit"
local SETTINGS_FILE = "SailMe_Giftsplosion_UGC_Settings.json"
local DISCORD_INVITE = "https://discord.gg/FhriiXPloit"

-- 1. Single-Instance Pre-Execution Teardown
if _G[SCRIPT_ID] and type(_G[SCRIPT_ID]) == "function" then
    pcall(_G[SCRIPT_ID])
    _G[SCRIPT_ID] = nil
    task.wait(0.1)
end

if not game:IsLoaded() then
    game.Loaded:Wait()
end

-- 2. Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local BadgeService = game:GetService("BadgeService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")

local CoreGui = nil
pcall(function()
    CoreGui = game:GetService("CoreGui")
end)

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

-- Thread identity UNC aliases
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

-- 3. Session & Teardown Registry
local Session = {
    IsAlive = true,
    Connections = {},
    Instances = {},
    ScreenGui = nil,
    HasBadge = false,
    BadgeCheckedAt = 0,
    SantaState = nil,
    LastStatus = "Initializing...",
    LastAlert = "",
    LastAlertAt = 0,
    LastSantaTalkAt = 0,
    SantaSyncAttempts = 0,
    OnboardingSubmitted = false,
    QuestDoneAt = nil,
    AnchorCmd = nil,
    SailCmd = nil,
    BroadsideSide = nil,
    CannonCooldowns = {},
    HookedRemotes = {},
    ActiveStation = nil,
    LastShotAt = 0,
    ServerReloadUntil = 0,
    LastLeaveAt = 0,
    LastGoAt = 0,
    LastClaimAt = 0,
    LastEndChoiceAt = 0,
    SailingActive = false,
    TurningDir = 0,
}

local function SetAlert(msg)
    Session.LastAlert = tostring(msg or "")
    Session.LastAlertAt = os.clock()
end

local function CallWithGameIdentityRetry(fn)
    local ok, res = pcall(fn)
    if ok then
        return true, res
    end
    if type(GetIdentityFn) == "function" and type(SetIdentityFn) == "function" then
        local oldId = GetIdentityFn()
        local okId, idRes = pcall(function()
            SetIdentityFn(2)
            return fn()
        end)
        pcall(SetIdentityFn, oldId)
        if okId then
            return true, idRes
        end
        return false, idRes
    end
    return false, res
end

local function ReleaseActiveStation()
    local rem = ReplicatedStorage:FindFirstChild("Remotes")
    local sci = rem and rem:FindFirstChild("ShipControlIntent")
    if sci then
        pcall(function()
            if Session.TurningDir ~= 0 then
                sci:FireServer("stopTurn")
                Session.TurningDir = 0
            end
            if Session.SailingActive then
                sci:FireServer("stopSail")
                Session.SailingActive = false
            end
            sci:FireServer("release")
        end)
    end
    Session.ActiveStation = nil
    Session.AnchorCmd = nil
    Session.SailCmd = nil
    Session.BroadsideSide = nil
end

local function CleanupSession()
    Session.IsAlive = false
    ReleaseActiveStation()
    for _, conn in ipairs(Session.Connections) do
        pcall(function()
            conn:Disconnect()
        end)
    end
    table.clear(Session.Connections)
    table.clear(Session.HookedRemotes)
    table.clear(Session.CannonCooldowns)
    if Session.ScreenGui then
        pcall(function()
            Session.ScreenGui:Destroy()
        end)
        Session.ScreenGui = nil
    end
    for _, inst in ipairs(Session.Instances) do
        pcall(function()
            inst:Destroy()
        end)
    end
    table.clear(Session.Instances)
    if _G[SCRIPT_ID] == CleanupSession then
        _G[SCRIPT_ID] = nil
    end
end

_G[SCRIPT_ID] = CleanupSession

local function SafeConnect(signal, callback)
    if not Session.IsAlive or not signal then
        return nil
    end
    local conn = signal:Connect(function(...)
        if not Session.IsAlive then
            return
        end
        callback(...)
    end)
    table.insert(Session.Connections, conn)
    return conn
end

local function SafeSpawn(fn)
    return task.spawn(function()
        if Session.IsAlive then
            fn()
        end
    end)
end

-- 4. Protected UI Root Resolution (gethui -> CoreGui -> PlayerGui)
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
    if type(GetIdentityFn) == "function" and type(SetIdentityFn) == "function" then
        local oldId = GetIdentityFn()
        local okId2 = pcall(function()
            SetIdentityFn(2)
            local probe = Instance.new("Folder")
            probe.Name = "__UiId2Probe"
            probe.Parent = root
            local _ = probe.Name
            probe:Destroy()
        end)
        pcall(SetIdentityFn, oldId)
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

local UiRoot = ResolveUiRoot()
for _, container in ipairs({ UiRoot, CoreGui, LocalPlayer:FindFirstChild("PlayerGui") }) do
    if typeof(container) == "Instance" then
        pcall(function()
            local existing = container:FindFirstChild(GUI_NAME)
            if existing then
                existing:Destroy()
            end
        end)
    end
end

-- 5. Cross-Platform Helpers
local function SafeFirePrompt(prompt)
    if typeof(prompt) ~= "Instance" or not prompt:IsA("ProximityPrompt") then
        return false
    end
    pcall(function()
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
        task.wait(0.06)
        prompt:InputHoldEnd()
    end)
    return okHold
end

local function SafeClickButton(btn)
    if typeof(btn) ~= "Instance" then
        return false
    end
    if type(getconnections) == "function" then
        local fired = false
        for _, sig in ipairs({ btn.Activated, btn.MouseButton1Click }) do
            local okConns, conns = pcall(getconnections, sig)
            if okConns and type(conns) == "table" and #conns > 0 then
                for _, conn in ipairs(conns) do
                    if pcall(function() conn:Fire() end) then
                        fired = true
                    end
                end
                if fired then
                    return true
                end
            end
        end
    end
    if type(firesignal) == "function" then
        local okAct = pcall(firesignal, btn.Activated)
        if okAct then
            return true
        end
        local okClk = pcall(firesignal, btn.MouseButton1Click)
        if okClk then
            return true
        end
    end
    return false
end

local function SafeSetClipboard(text)
    if type(setclipboard) ~= "function" then
        return false, "No Clipboard"
    end
    local ok = pcall(setclipboard, tostring(text or ""))
    return ok, ok and "Copied!" or "Copy Failed"
end

-- 6. Configuration & Persistence (Load-Before-Save)
local STRATEGY_OPTIONS = {
    "Closest in Arc",
    "Fewest Gifts (#1 Leader)",
    "Most Stationary",
}

local Config = {
    AutoFireGifts = true,
    AutoSailBroadside = true,
    AutoLobbyFlow = true,
    AntiAFK = true,
    TargetStrategy = "Closest in Arc",
    Minimized = false,
}

local function LoadSettings()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then
        return
    end
    local okExists, exists = pcall(isfile, SETTINGS_FILE)
    if not okExists or not exists then
        return
    end
    pcall(function()
        local raw = readfile(SETTINGS_FILE)
        local data = HttpService:JSONDecode(raw)
        if type(data) ~= "table" then
            return
        end
        for _, k in ipairs({ "AutoFireGifts", "AutoSailBroadside", "AutoLobbyFlow", "AntiAFK", "Minimized" }) do
            if type(data[k]) == "boolean" then
                Config[k] = data[k]
            end
        end
        if type(data.TargetStrategy) == "string" and table.find(STRATEGY_OPTIONS, data.TargetStrategy) then
            Config.TargetStrategy = data.TargetStrategy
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

LoadSettings()

-- 7. Sail Me! Native Palette & Fonts (Verified from FirstShipNamingClient / WinterHowGui / GiftHudGui)
local PALETTE = {
    PanelBg = Color3.fromRGB(46, 28, 16),
    HeaderBg = Color3.fromRGB(70, 44, 24),
    CardBg = Color3.fromRGB(24, 15, 8),
    ButtonWood = Color3.fromRGB(92, 64, 40),
    ButtonMuted = Color3.fromRGB(96, 70, 48),
    BrassStroke = Color3.fromRGB(206, 160, 104),
    CreamText = Color3.fromRGB(247, 224, 160),
    GoldText = Color3.fromRGB(255, 214, 80),
    MutedText = Color3.fromRGB(190, 170, 138),
    GreenOn = Color3.fromRGB(70, 160, 70),
    GreenBright = Color3.fromRGB(88, 196, 92),
    Crimson = Color3.fromRGB(176, 52, 34),
    TextOutline = Color3.fromRGB(40, 24, 10),
}

local FONT_TITLE = Enum.Font.LuckiestGuy
local FONT_BODY = Enum.Font.FredokaOne

-- 8. Gameplay Helpers & State Tracking
local function CheckBadgeOwnership(force)
    local now = os.clock()
    if not force and (Session.HasBadge or (now - Session.BadgeCheckedAt < 20)) then
        return Session.HasBadge
    end
    Session.BadgeCheckedAt = now
    local ok, has = pcall(BadgeService.UserHasBadgeAsync, BadgeService, LocalPlayer.UserId, WINTER_BADGE_ID)
    if ok and has == true then
        Session.HasBadge = true
    end
    return Session.HasBadge
end

local function GetPlaceLabel()
    if game.PlaceId == PLACE_LOBBY then
        return "Lobby"
    elseif game.PlaceId == PLACE_CHRISTMAS then
        return "Winter Gift Arena"
    elseif game.PlaceId == PLACE_BEGINNER then
        return "Beginner Battle"
    elseif game.PlaceId == PLACE_GIFTSPLOSION_HUB then
        return "Giftsplosion Hub"
    end
    return "Place " .. tostring(game.PlaceId)
end

local function GetMyShip()
    local uidStr = tostring(LocalPlayer.UserId)
    for _, s in ipairs(CollectionService:GetTagged("Ship")) do
        if s:IsDescendantOf(workspace) and s:GetAttribute("Doomed") ~= true then
            local crew = tostring(s:GetAttribute("CrewUserIds") or "")
            if table.find(string.split(crew, ","), uidStr) then
                return s
            end
        end
    end
    return nil
end

local function GetPromptWorldPosition(prompt)
    local parent = prompt and prompt.Parent
    if not parent then
        return nil
    end
    if parent:IsA("Attachment") then
        return parent.WorldPosition
    elseif parent:IsA("BasePart") then
        return parent.Position
    elseif parent:IsA("Model") then
        return parent:GetPivot().Position
    end
    return nil
end

local function GetCharacterParts()
    local char = LocalPlayer.Character
    if not char then
        return nil, nil, nil
    end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if hum and hrp and hum.Health > 0 then
        return char, hum, hrp
    end
    return nil, nil, nil
end

local function GetSailControlRemote()
    local rem = ReplicatedStorage:FindFirstChild("Remotes")
    return rem and rem:FindFirstChild("ShipControlIntent") or nil
end

local function EnsureShipSafety(myHull)
    if not myHull or not myHull.Parent then
        return
    end
    local _, hum, hrp = GetCharacterParts()
    if not hum or not hrp then
        return
    end
    if hum.SeatPart == nil and hrp.Position.Y < 98 then
        hrp.CFrame = myHull.CFrame * CFrame.new(0, 14, 0)
        hrp.AssemblyLinearVelocity = myHull.AssemblyLinearVelocity
    end
end

local function ClaimStation(prompt, myHull)
    local sci = GetSailControlRemote()
    if not sci or not prompt then
        return false
    end
    local _, hum, hrp = GetCharacterParts()
    if not hum or not hrp then
        return false
    end

    if hum.SeatPart ~= nil then
        ReleaseActiveStation()
        hum.Sit = false
        local tRel = os.clock()
        while (hum.SeatPart ~= nil or not prompt.Enabled) and os.clock() - tRel < 1.2 and Session.IsAlive do
            task.wait(0.05)
        end
    end

    if not prompt.Enabled then
        return false
    end

    local granted = false
    local denied = false
    local conn = sci.OnClientEvent:Connect(function(cmd)
        if cmd == "granted" then
            granted = true
        elseif cmd == "denied" then
            denied = true
        end
    end)

    pcall(function()
        -- Keep HRP synced with moving ship while triggering prompt
        for _ = 1, 6 do
            if not Session.IsAlive or hum.Health <= 0 then break end
            local pos = GetPromptWorldPosition(prompt)
            if pos and hrp and hrp.Parent then
                hrp.CFrame = CFrame.new(pos + Vector3.new(0, 2, 0))
                if myHull and myHull.Parent then
                    hrp.AssemblyLinearVelocity = myHull.AssemblyLinearVelocity
                end
            end
            task.wait(0.05)
        end

        if Session.IsAlive and hum.Health > 0 then
            SafeFirePrompt(prompt)
        end

        local tWait = os.clock()
        while not granted and not denied and hum.Parent and hum.Health > 0 and hum.SeatPart == nil and os.clock() - tWait < 1.3 and Session.IsAlive do
            local pos = GetPromptWorldPosition(prompt)
            if pos and hrp and hrp.Parent then
                hrp.CFrame = CFrame.new(pos + Vector3.new(0, 2, 0))
                if myHull and myHull.Parent then
                    hrp.AssemblyLinearVelocity = myHull.AssemblyLinearVelocity
                end
            end
            task.wait(0.05)
        end
    end)

    pcall(function() conn:Disconnect() end)

    local success = granted or (hum.Parent ~= nil and hum.SeatPart ~= nil)
    if success then
        Session.ActiveStation = prompt
    end
    return success
end

-- Compute neutral cannon yaw matching CannonMode (lines 3972-3978)
local function GetCannonNeutralYaw(cannonModel, rotPart)
    local pitchJoint = nil
    for _, d in ipairs(cannonModel:GetDescendants()) do
        if d:IsA("Motor6D") and d.Part1 == rotPart then
            pitchJoint = d
            break
        end
    end
    if pitchJoint then
        local origPitch = pitchJoint:FindFirstChild("OriginalC0")
        local pC0 = origPitch and origPitch.Value or pitchJoint.C0
        local part0 = pitchJoint.Part0
        local yawJoint = nil
        if part0 then
            for _, d in ipairs(cannonModel:GetDescendants()) do
                if d:IsA("Motor6D") and d.Part1 == part0 then
                    yawJoint = d
                    break
                end
            end
        end
        if yawJoint and part0 and origPitch then
            local origYaw = yawJoint:FindFirstChild("OriginalC0")
            local yC0 = origYaw and origYaw.Value or yawJoint.C0
            local neutralBasis = ((yawJoint.Part0 and yawJoint.Part0.CFrame * yC0 * yawJoint.C1:Inverse()) or part0.CFrame) * pC0 * pitchJoint.C1:Inverse()
            local right = neutralBasis.RightVector
            return math.atan2(-right.X, -right.Z)
        end
    end
    local right = rotPart.CFrame.RightVector
    return math.atan2(-right.X, -right.Z)
end

local MUZZLE_SPAWN_LOCAL = Vector3.new(7.0967, -0.0991, -0.0093)
local BALL_SPEED = 220 / 1.8
local MAX_CANNON_RANGE = 755
local MAX_YAW_RAD = 0.76 -- ~43.5 deg (inside +/-45 deg limit)

local function GetCannonList(myShip)
    local list = {}
    if not myShip then
        return list
    end
    local _, myHum = GetCharacterParts()
    for _, d in ipairs(myShip:GetDescendants()) do
        if d:IsA("ProximityPrompt") and CollectionService:HasTag(d, "CannonPrompt") and not d:GetAttribute("AIHeld") then
            local cm = d.Parent and d.Parent.Parent and d.Parent.Parent.Parent
            local rp = cm and cm:FindFirstChild("RotationPart")
            local seat = cm and cm:FindFirstChildWhichIsA("Seat", true)
            local occupiedByOther = seat and seat.Occupant ~= nil and seat.Occupant ~= myHum
            if cm and rp and rp:IsA("BasePart") and not occupiedByOther then
                table.insert(list, {
                    model = cm,
                    prompt = d,
                    rotPart = rp,
                    baseYaw = GetCannonNeutralYaw(cm, rp),
                })
            end
        end
    end
    return list
end

local function GetEnemyShips(myShip)
    local enemies = {}
    for _, s in ipairs(CollectionService:GetTagged("Ship")) do
        if s ~= myShip and s:IsDescendantOf(workspace) and s:GetAttribute("Doomed") ~= true then
            local eh = s:FindFirstChild("Hull")
            if eh and eh:IsA("BasePart") then
                table.insert(enemies, {
                    ship = s,
                    hull = eh,
                    gifts = tonumber(s:GetAttribute("Gifts")) or 0,
                })
            end
        end
    end
    return enemies
end

local function ScoreTarget(entry, dist, strategy)
    if strategy == "Fewest Gifts (#1 Leader)" then
        return entry.gifts * 10000 + dist
    elseif strategy == "Most Stationary" then
        local spd = entry.hull.AssemblyLinearVelocity.Magnitude
        return spd * 50 + dist
    end
    return dist
end

local function SolveBallisticShot(muzzlePos, myShipVel, enemyHull)
    if not enemyHull or not enemyHull.Parent then
        return nil
    end
    local g = workspace.Gravity * 0.3 / (1.8 * 1.8)
    local v = BALL_SPEED
    local v2 = v * v
    local eVel = enemyHull.AssemblyLinearVelocity
    local tFlight = (enemyHull.Position - muzzlePos).Magnitude / v
    local targetPos = enemyHull.Position + Vector3.new(0, 6, 0)

    for _ = 1, 3 do
        targetPos = enemyHull.Position + Vector3.new(0, 6, 0) + eVel * tFlight
        local disp = targetPos - muzzlePos
        local flat = Vector3.new(disp.X, 0, disp.Z).Magnitude
        local dy = disp.Y
        local disc = v2 * v2 - g * (g * flat * flat + 2 * dy * v2)
        if disc >= 0 and flat > 1 then
            local theta = math.atan((v2 - math.sqrt(disc)) / (g * flat))
            tFlight = flat / (v * math.cos(theta))
        end
    end

    local disp = targetPos - muzzlePos
    local flatVec = Vector3.new(disp.X, 0, disp.Z)
    local flat = flatVec.Magnitude
    local dy = disp.Y
    local disc = v2 * v2 - g * (g * flat * flat + 2 * dy * v2)
    if disc < 0 or flat < 1 then
        return nil
    end
    local theta = math.atan((v2 - math.sqrt(disc)) / (g * flat))
    if theta > 0.72 or theta < -0.65 then
        return nil
    end
    local flatUnit = flatVec.Unit
    local dir = (flatUnit * math.cos(theta) + Vector3.new(0, math.sin(theta), 0)).Unit
    local launchVel = dir * v + myShipVel / 1.8
    local dYaw = math.atan2(-disp.X, -disp.Z)
    return {
        launchVel = launchVel,
        theta = theta,
        dYaw = dYaw,
        tFlight = tFlight,
    }
end

local function FindBestCannonTarget(myShip, myHull, preferredCannonModel)
    if not myHull or not myHull.Parent then
        return nil
    end
    local cannons = GetCannonList(myShip)
    local enemies = GetEnemyShips(myShip)
    local myShipVel = myHull.AssemblyLinearVelocity
    local now = os.clock()
    local best = nil

    for _, c in ipairs(cannons) do
        local cooldownUntil = Session.CannonCooldowns[c.model] or 0
        if now >= cooldownUntil then
            local muzzlePos = c.rotPart.CFrame:PointToWorldSpace(MUZZLE_SPAWN_LOCAL)
            for _, e in ipairs(enemies) do
                local disp = (e.hull.Position + Vector3.new(0, 6, 0)) - c.rotPart.Position
                local dist = disp.Magnitude
                if dist <= MAX_CANNON_RANGE then
                    local sol = SolveBallisticShot(muzzlePos, myShipVel, e.hull)
                    if sol then
                        local yOff = math.atan2(math.sin(sol.dYaw - c.baseYaw), math.cos(sol.dYaw - c.baseYaw))
                        if math.abs(yOff) <= MAX_YAW_RAD then
                            local score = ScoreTarget(e, dist, Config.TargetStrategy)
                            -- Small hysteresis bonus to keep using currently seated cannon
                            if preferredCannonModel and c.model == preferredCannonModel then
                                score = score - 80
                            end
                            if not best or score < best.score then
                                best = {
                                    cannon = c,
                                    enemy = e,
                                    dist = dist,
                                    yawOff = yOff,
                                    sol = sol,
                                    score = score,
                                }
                            end
                        end
                    end
                end
            end
        end
    end
    return best
end

-- 9. Hook Arena & Lobby Remotes
local function AttachRemoteListeners()
    local winterRemote = ReplicatedStorage:FindFirstChild("WinterEventRemote")
    if winterRemote and winterRemote:IsA("RemoteEvent") and not Session.HookedRemotes[winterRemote] then
        Session.HookedRemotes[winterRemote] = true
        SafeConnect(winterRemote.OnClientEvent, function(cmd, payload)
            if cmd == "open" and type(payload) == "table" then
                Session.SantaState = payload
                if payload.badge == true then
                    Session.HasBadge = true
                end
            elseif cmd == "claimed" then
                Session.SantaState = Session.SantaState or {}
                Session.SantaState.done = true
                Session.SantaState.cozy = true
                Session.SantaState.badge = true
                Session.HasBadge = true
                Session.LastStatus = "Reward Claimed! Badge + Cozy Set!"
                SafeSpawn(function()
                    task.wait(0.8)
                    CheckBadgeOwnership(true)
                end)
            elseif cmd == "refused" and type(payload) == "string" then
                SetAlert(payload)
            end
        end)
    end

    local rem = ReplicatedStorage:FindFirstChild("Remotes")
    if rem then
        local sci = rem:FindFirstChild("ShipControlIntent")
        if sci and sci:IsA("RemoteEvent") and not Session.HookedRemotes[sci] then
            Session.HookedRemotes[sci] = true
            SafeConnect(sci.OnClientEvent, function(cmd, a, b)
                if cmd == "ReloadStart" then
                    local dur = tonumber(a) or 2.5
                    local ends = tonumber(b) and (b - workspace:GetServerTimeNow()) or dur
                    Session.ServerReloadUntil = os.clock() + math.clamp(ends, 0.2, 4.0)
                elseif cmd == "ReloadComplete" then
                    Session.ServerReloadUntil = 0
                elseif cmd == "released" then
                    Session.ActiveStation = nil
                    Session.SailingActive = false
                    Session.TurningDir = 0
                    Session.AnchorCmd = nil
                    Session.SailCmd = nil
                end
            end)
        end

        local ac = rem:FindFirstChild("AntiCheatNotify")
        if ac and ac:IsA("RemoteEvent") and not Session.HookedRemotes[ac] then
            Session.HookedRemotes[ac] = true
            SafeConnect(ac.OnClientEvent, function(msg)
                SetAlert("AntiCheat: " .. tostring(msg):gsub("^%[AntiCheat%]%s*", ""))
            end)
        end
    end
end

AttachRemoteListeners()

-- 10. Sail Me! Game-Native GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = GUI_NAME
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = false
ScreenGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
ScreenGui.DisplayOrder = 90
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = UiRoot
Session.ScreenGui = ScreenGui

local EXPANDED_W, EXPANDED_H = 340, 482
local MIN_W, MIN_H = 264, 42

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
MainFrame.Size = UDim2.fromOffset(EXPANDED_W, EXPANDED_H)
MainFrame.BackgroundColor3 = PALETTE.PanelBg
MainFrame.BackgroundTransparency = 0.06
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 16)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
MainStroke.Color = PALETTE.BrassStroke
MainStroke.Thickness = 2.5
MainStroke.Parent = MainFrame

local MainSizeConstraint = Instance.new("UISizeConstraint")
MainSizeConstraint.MinSize = Vector2.new(280, 360)
MainSizeConstraint.MaxSize = Vector2.new(420, 540)
MainSizeConstraint.Parent = MainFrame

local UiScale = Instance.new("UIScale")
UiScale.Name = "ResponsiveScale"
UiScale.Parent = MainFrame

-- Modal cursor helper so panel stays clickable even when CannonMode locks center cursor
local ModalUnlockBtn = Instance.new("TextButton")
ModalUnlockBtn.Name = "ModalCursorUnlock"
ModalUnlockBtn.Size = UDim2.fromOffset(1, 1)
ModalUnlockBtn.BackgroundTransparency = 1
ModalUnlockBtn.Text = ""
ModalUnlockBtn.AutoButtonColor = false
ModalUnlockBtn.Selectable = false
ModalUnlockBtn.Modal = not Config.Minimized
ModalUnlockBtn.Parent = MainFrame

local function UpdateResponsiveScale()
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    if Config.Minimized then
        UiScale.Scale = math.clamp(math.min(vp.X / 360, vp.Y / 420), 0.75, 1)
    else
        local sx = (vp.X * 0.92) / EXPANDED_W
        local sy = (vp.Y * 0.90) / EXPANDED_H
        UiScale.Scale = math.clamp(math.min(sx, sy, 1), 0.58, 1)
    end
end
UpdateResponsiveScale()
local vpConn = nil
local function HookViewportScale()
    if vpConn then
        pcall(function() vpConn:Disconnect() end)
        vpConn = nil
    end
    if workspace.CurrentCamera then
        vpConn = SafeConnect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), UpdateResponsiveScale)
    end
end
HookViewportScale()
SafeConnect(workspace:GetPropertyChangedSignal("CurrentCamera"), function()
    UpdateResponsiveScale()
    HookViewportScale()
end)

local function AddTextOutline(lbl, thick)
    local st = Instance.new("UIStroke")
    st.Color = PALETTE.TextOutline
    st.Thickness = thick or 1.4
    st.Parent = lbl
end

local function AttachPressFeedback(btn)
    local sc = btn:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
    sc.Parent = btn
    local hover, down = false, false
    local ti = TweenInfo.new(0.11, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local function paint()
        TweenService:Create(sc, ti, { Scale = down and 0.95 or (hover and 1.03 or 1) }):Play()
    end
    SafeConnect(btn.MouseEnter, function() hover = true; paint() end)
    SafeConnect(btn.MouseLeave, function() hover = false; down = false; paint() end)
    SafeConnect(btn.MouseButton1Down, function() down = true; paint() end)
    SafeConnect(btn.MouseButton1Up, function() down = false; paint() end)
end

-- Header Bar
local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 42)
Header.BackgroundColor3 = PALETTE.HeaderBg
Header.BorderSizePixel = 0
Header.Parent = MainFrame

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 16)
HeaderCorner.Parent = Header

local HeaderBottomCover = Instance.new("Frame")
HeaderBottomCover.Name = "BottomCover"
HeaderBottomCover.AnchorPoint = Vector2.new(0, 1)
HeaderBottomCover.Position = UDim2.new(0, 0, 1, 0)
HeaderBottomCover.Size = UDim2.new(1, 0, 0, 16)
HeaderBottomCover.BackgroundColor3 = PALETTE.HeaderBg
HeaderBottomCover.BorderSizePixel = 0
HeaderBottomCover.Parent = Header

local HeaderDivider = Instance.new("Frame")
HeaderDivider.AnchorPoint = Vector2.new(0, 1)
HeaderDivider.Position = UDim2.new(0, 0, 1, 0)
HeaderDivider.Size = UDim2.new(1, 0, 0, 2)
HeaderDivider.BackgroundColor3 = PALETTE.BrassStroke
HeaderDivider.BackgroundTransparency = 0.45
HeaderDivider.BorderSizePixel = 0
HeaderDivider.Parent = Header

local TitleLbl = Instance.new("TextLabel")
TitleLbl.BackgroundTransparency = 1
TitleLbl.Position = UDim2.fromOffset(14, 0)
TitleLbl.Size = UDim2.new(1, -92, 1, 0)
TitleLbl.Font = FONT_TITLE
TitleLbl.Text = "SAIL ME! GIFTSPLOSION"
TitleLbl.TextColor3 = PALETTE.GoldText
TitleLbl.TextSize = 17
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.Parent = Header
AddTextOutline(TitleLbl, 1.5)

local MinBtn = Instance.new("TextButton")
MinBtn.Name = "MinimizeBtn"
MinBtn.AnchorPoint = Vector2.new(1, 0.5)
MinBtn.Position = UDim2.new(1, -42, 0.5, 0)
MinBtn.Size = UDim2.fromOffset(28, 26)
MinBtn.BackgroundColor3 = PALETTE.ButtonWood
MinBtn.Font = FONT_BODY
MinBtn.Text = "—"
MinBtn.TextColor3 = PALETTE.CreamText
MinBtn.TextSize = 16
MinBtn.AutoButtonColor = false
MinBtn.Parent = Header
local minC = Instance.new("UICorner"); minC.CornerRadius = UDim.new(0, 8); minC.Parent = MinBtn
local minS = Instance.new("UIStroke"); minS.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; minS.Color = PALETTE.BrassStroke; minS.Thickness = 1.3; minS.Parent = MinBtn
AttachPressFeedback(MinBtn)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Name = "CloseBtn"
CloseBtn.AnchorPoint = Vector2.new(1, 0.5)
CloseBtn.Position = UDim2.new(1, -10, 0.5, 0)
CloseBtn.Size = UDim2.fromOffset(28, 26)
CloseBtn.BackgroundColor3 = PALETTE.Crimson
CloseBtn.Font = FONT_BODY
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.new(1, 1, 1)
CloseBtn.TextSize = 14
CloseBtn.AutoButtonColor = false
CloseBtn.Parent = Header
local clsC = Instance.new("UICorner"); clsC.CornerRadius = UDim.new(0, 8); clsC.Parent = CloseBtn
local clsS = Instance.new("UIStroke"); clsS.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; clsS.Color = PALETTE.BrassStroke; clsS.Thickness = 1.3; clsS.Parent = CloseBtn
AttachPressFeedback(CloseBtn)

-- Smooth Header Dragging
do
    local dragging, dragInput, dragStart, startPos
    SafeConnect(Header.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = MainFrame.Position
            local endConn
            endConn = SafeConnect(input.Changed, function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if endConn then endConn:Disconnect() end
                end
            end)
        end
    end)
    SafeConnect(Header.InputChanged, function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    SafeConnect(UserInputService.InputChanged, function(input)
        if dragging and input == dragInput then
            local delta = input.Position - dragStart
            MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

-- Content Scrolling Container
local ContentScroll = Instance.new("ScrollingFrame")
ContentScroll.Name = "Content"
ContentScroll.Position = UDim2.new(0, 10, 0, 48)
ContentScroll.Size = UDim2.new(1, -20, 1, -92)
ContentScroll.BackgroundTransparency = 1
ContentScroll.BorderSizePixel = 0
ContentScroll.ScrollBarThickness = 4
ContentScroll.ScrollBarImageColor3 = PALETTE.BrassStroke
ContentScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
ContentScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
ContentScroll.Parent = MainFrame

local ContentPad = Instance.new("UIPadding")
ContentPad.PaddingTop = UDim.new(0, 4)
ContentPad.PaddingBottom = UDim.new(0, 10)
ContentPad.PaddingLeft = UDim.new(0, 2)
ContentPad.PaddingRight = UDim.new(0, 4)
ContentPad.Parent = ContentScroll

local ContentLayout = Instance.new("UIListLayout")
ContentLayout.FillDirection = Enum.FillDirection.Vertical
ContentLayout.SortOrder = Enum.SortOrder.LayoutOrder
ContentLayout.Padding = UDim.new(0, 6)
ContentLayout.Parent = ContentScroll

-- Footer (Credit & Discord)
local Footer = Instance.new("Frame")
Footer.Name = "Footer"
Footer.AnchorPoint = Vector2.new(0, 1)
Footer.Position = UDim2.new(0, 0, 1, 0)
Footer.Size = UDim2.new(1, 0, 0, 38)
Footer.BackgroundColor3 = PALETTE.CardBg
Footer.BorderSizePixel = 0
Footer.Parent = MainFrame

local FooterTopLine = Instance.new("Frame")
FooterTopLine.Size = UDim2.new(1, 0, 0, 1)
FooterTopLine.BackgroundColor3 = PALETTE.BrassStroke
FooterTopLine.BackgroundTransparency = 0.55
FooterTopLine.BorderSizePixel = 0
FooterTopLine.Parent = Footer

local CreditLbl = Instance.new("TextLabel")
CreditLbl.BackgroundTransparency = 1
CreditLbl.Position = UDim2.fromOffset(12, 0)
CreditLbl.Size = UDim2.new(1, -124, 1, 0)
CreditLbl.Font = FONT_BODY
CreditLbl.Text = "Credit: @FhriiXPloit"
CreditLbl.TextColor3 = PALETTE.CreamText
CreditLbl.TextSize = 13
CreditLbl.TextXAlignment = Enum.TextXAlignment.Left
CreditLbl.Parent = Footer

local DiscordBtn = Instance.new("TextButton")
DiscordBtn.Name = "DiscordBtn"
DiscordBtn.AnchorPoint = Vector2.new(1, 0.5)
DiscordBtn.Position = UDim2.new(1, -10, 0.5, 0)
DiscordBtn.Size = UDim2.fromOffset(104, 26)
DiscordBtn.BackgroundColor3 = PALETTE.ButtonWood
DiscordBtn.Font = FONT_BODY
DiscordBtn.Text = "Copy Discord"
DiscordBtn.TextColor3 = PALETTE.GoldText
DiscordBtn.TextSize = 12
DiscordBtn.AutoButtonColor = false
DiscordBtn.Parent = Footer
local dscC = Instance.new("UICorner"); dscC.CornerRadius = UDim.new(0, 8); dscC.Parent = DiscordBtn
local dscS = Instance.new("UIStroke"); dscS.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; dscS.Color = PALETTE.BrassStroke; dscS.Thickness = 1.2; dscS.Parent = DiscordBtn
AttachPressFeedback(DiscordBtn)

SafeConnect(DiscordBtn.Activated, function()
    local _, msg = SafeSetClipboard(DISCORD_INVITE)
    DiscordBtn.Text = msg
    task.delay(1.6, function()
        if Session.IsAlive and DiscordBtn.Parent then
            DiscordBtn.Text = "Copy Discord"
        end
    end)
end)

-- Status Card
local StatusCard = Instance.new("Frame")
StatusCard.Name = "StatusCard"
StatusCard.LayoutOrder = 1
StatusCard.Size = UDim2.new(1, 0, 0, 108)
StatusCard.BackgroundColor3 = PALETTE.CardBg
StatusCard.BackgroundTransparency = 0.12
StatusCard.Parent = ContentScroll
local scC = Instance.new("UICorner"); scC.CornerRadius = UDim.new(0, 10); scC.Parent = StatusCard
local scS = Instance.new("UIStroke"); scS.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; scS.Color = PALETTE.BrassStroke; scS.Thickness = 1.5; scS.Parent = StatusCard

local PlaceStatusLbl = Instance.new("TextLabel")
PlaceStatusLbl.BackgroundTransparency = 1
PlaceStatusLbl.Position = UDim2.fromOffset(10, 6)
PlaceStatusLbl.Size = UDim2.new(1, -20, 0, 18)
PlaceStatusLbl.Font = FONT_BODY
PlaceStatusLbl.Text = "Place: " .. GetPlaceLabel() .. "  |  Badge: Checking..."
PlaceStatusLbl.TextColor3 = PALETTE.GoldText
PlaceStatusLbl.TextSize = 13
PlaceStatusLbl.TextXAlignment = Enum.TextXAlignment.Left
PlaceStatusLbl.Parent = StatusCard

local LiveStateLbl = Instance.new("TextLabel")
LiveStateLbl.BackgroundTransparency = 1
LiveStateLbl.Position = UDim2.fromOffset(10, 26)
LiveStateLbl.Size = UDim2.new(1, -20, 0, 18)
LiveStateLbl.Font = FONT_BODY
LiveStateLbl.Text = "Status: Standby"
LiveStateLbl.TextColor3 = PALETTE.CreamText
LiveStateLbl.TextSize = 13
LiveStateLbl.TextTruncate = Enum.TextTruncate.AtEnd
LiveStateLbl.TextXAlignment = Enum.TextXAlignment.Left
LiveStateLbl.Parent = StatusCard

local MetricsLbl = Instance.new("TextLabel")
MetricsLbl.BackgroundTransparency = 1
MetricsLbl.Position = UDim2.fromOffset(10, 46)
MetricsLbl.Size = UDim2.new(1, -20, 0, 18)
MetricsLbl.Font = FONT_BODY
MetricsLbl.Text = "Gifts Given: 0 / 15  |  Deck: -- (<= 7)"
MetricsLbl.TextColor3 = PALETTE.MutedText
MetricsLbl.TextSize = 13
MetricsLbl.TextXAlignment = Enum.TextXAlignment.Left
MetricsLbl.Parent = StatusCard

local ProgressTrack = Instance.new("Frame")
ProgressTrack.Position = UDim2.new(0, 10, 0, 72)
ProgressTrack.Size = UDim2.new(1, -20, 0, 14)
ProgressTrack.BackgroundColor3 = PALETTE.PanelBg
ProgressTrack.Parent = StatusCard
local ptC = Instance.new("UICorner"); ptC.CornerRadius = UDim.new(1, 0); ptC.Parent = ProgressTrack
local ptS = Instance.new("UIStroke"); ptS.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; ptS.Color = PALETTE.BrassStroke; ptS.Thickness = 1.2; ptS.Parent = ProgressTrack

local ProgressFill = Instance.new("Frame")
ProgressFill.Size = UDim2.new(0, 0, 1, 0)
ProgressFill.BackgroundColor3 = PALETTE.GreenBright
ProgressFill.BorderSizePixel = 0
ProgressFill.Parent = ProgressTrack
local pfC = Instance.new("UICorner"); pfC.CornerRadius = UDim.new(1, 0); pfC.Parent = ProgressFill

local AlertLbl = Instance.new("TextLabel")
AlertLbl.BackgroundTransparency = 1
AlertLbl.Position = UDim2.fromOffset(10, 88)
AlertLbl.Size = UDim2.new(1, -20, 0, 16)
AlertLbl.Font = FONT_BODY
AlertLbl.Text = "Target: Santa's Gift Helper -> Skellys Mask"
AlertLbl.TextColor3 = PALETTE.MutedText
AlertLbl.TextSize = 11
AlertLbl.TextTruncate = Enum.TextTruncate.AtEnd
AlertLbl.TextXAlignment = Enum.TextXAlignment.Left
AlertLbl.Parent = StatusCard

-- Toggle Builder
local function MakeToggle(order, labelText, configKey)
    local Row = Instance.new("TextButton")
    Row.Name = "Toggle_" .. configKey
    Row.LayoutOrder = order
    Row.Size = UDim2.new(1, 0, 0, 32)
    Row.BackgroundColor3 = PALETTE.HeaderBg
    Row.AutoButtonColor = false
    Row.Text = ""
    Row.Parent = ContentScroll
    local rC = Instance.new("UICorner"); rC.CornerRadius = UDim.new(0, 10); rC.Parent = Row
    local rS = Instance.new("UIStroke"); rS.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; rS.Color = PALETTE.BrassStroke; rS.Thickness = 1.4; rS.Parent = Row
    AttachPressFeedback(Row)

    local Lbl = Instance.new("TextLabel")
    Lbl.BackgroundTransparency = 1
    Lbl.Position = UDim2.fromOffset(12, 0)
    Lbl.Size = UDim2.new(1, -76, 1, 0)
    Lbl.Font = FONT_BODY
    Lbl.Text = labelText
    Lbl.TextColor3 = PALETTE.CreamText
    Lbl.TextSize = 14
    Lbl.TextXAlignment = Enum.TextXAlignment.Left
    Lbl.Parent = Row

    local Pill = Instance.new("Frame")
    Pill.AnchorPoint = Vector2.new(1, 0.5)
    Pill.Position = UDim2.new(1, -10, 0.5, 0)
    Pill.Size = UDim2.fromOffset(48, 22)
    Pill.BorderSizePixel = 0
    Pill.Parent = Row
    local pC = Instance.new("UICorner"); pC.CornerRadius = UDim.new(1, 0); pC.Parent = Pill
    local pS = Instance.new("UIStroke"); pS.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; pS.Color = PALETTE.BrassStroke; pS.Thickness = 1.1; pS.Parent = Pill

    local Knob = Instance.new("Frame")
    Knob.AnchorPoint = Vector2.new(0, 0.5)
    Knob.Size = UDim2.fromOffset(16, 16)
    Knob.BackgroundColor3 = PALETTE.CreamText
    Knob.BorderSizePixel = 0
    Knob.Parent = Pill
    local kC = Instance.new("UICorner"); kC.CornerRadius = UDim.new(1, 0); kC.Parent = Knob

    local function Refresh(animate)
        local on = Config[configKey] == true
        local targetColor = on and PALETTE.GreenOn or PALETTE.ButtonMuted
        local targetPos = on and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
        if animate then
            TweenService:Create(Pill, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundColor3 = targetColor }):Play()
            TweenService:Create(Knob, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = targetPos }):Play()
        else
            Pill.BackgroundColor3 = targetColor
            Knob.Position = targetPos
        end
    end

    SafeConnect(Row.Activated, function()
        Config[configKey] = not Config[configKey]
        if (configKey == "AutoFireGifts" or configKey == "AutoSailBroadside") and not Config[configKey] then
            ReleaseActiveStation()
        end
        Refresh(true)
        SaveSettings()
    end)

    Refresh(false)
    return Row
end

MakeToggle(2, "Auto Fire Gift Cannons", "AutoFireGifts")
MakeToggle(3, "Auto Sail & Broadside", "AutoSailBroadside")
MakeToggle(4, "Auto Lobby Flow & Claim", "AutoLobbyFlow")
MakeToggle(5, "Anti-AFK Protection", "AntiAFK")

-- Interactive Dropdown for Target Strategy (Real Dropdown per Section 21.1)
local DropdownBtn = Instance.new("TextButton")
DropdownBtn.Name = "Dropdown_TargetStrategy"
DropdownBtn.LayoutOrder = 6
DropdownBtn.Size = UDim2.new(1, 0, 0, 34)
DropdownBtn.BackgroundColor3 = PALETTE.HeaderBg
DropdownBtn.AutoButtonColor = false
DropdownBtn.Text = ""
DropdownBtn.Parent = ContentScroll
local ddC = Instance.new("UICorner"); ddC.CornerRadius = UDim.new(0, 10); ddC.Parent = DropdownBtn
local ddS = Instance.new("UIStroke"); ddS.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; ddS.Color = PALETTE.BrassStroke; ddS.Thickness = 1.4; ddS.Parent = DropdownBtn
AttachPressFeedback(DropdownBtn)

local DdTitle = Instance.new("TextLabel")
DdTitle.BackgroundTransparency = 1
DdTitle.Position = UDim2.fromOffset(12, 0)
DdTitle.Size = UDim2.new(0.45, 0, 1, 0)
DdTitle.Font = FONT_BODY
DdTitle.Text = "Target Mode"
DdTitle.TextColor3 = PALETTE.MutedText
DdTitle.TextSize = 13
DdTitle.TextXAlignment = Enum.TextXAlignment.Left
DdTitle.Parent = DropdownBtn

local DdValue = Instance.new("TextLabel")
DdValue.BackgroundTransparency = 1
DdValue.Position = UDim2.new(0.45, 0, 0, 0)
DdValue.Size = UDim2.new(0.55, -12, 1, 0)
DdValue.Font = FONT_BODY
DdValue.Text = Config.TargetStrategy .. "  ▼"
DdValue.TextColor3 = PALETTE.GoldText
DdValue.TextSize = 13
DdValue.TextTruncate = Enum.TextTruncate.AtEnd
DdValue.TextXAlignment = Enum.TextXAlignment.Right
DdValue.Parent = DropdownBtn

-- Dropdown Overlay Clamped Inside MainFrame
local DropdownOverlay = Instance.new("TextButton")
DropdownOverlay.Name = "DropdownOverlay"
DropdownOverlay.Size = UDim2.fromScale(1, 1)
DropdownOverlay.BackgroundColor3 = Color3.new(0, 0, 0)
DropdownOverlay.BackgroundTransparency = 0.45
DropdownOverlay.Text = ""
DropdownOverlay.AutoButtonColor = false
DropdownOverlay.Visible = false
DropdownOverlay.ZIndex = 20
DropdownOverlay.Parent = MainFrame

local DropdownMenu = Instance.new("Frame")
DropdownMenu.Name = "DropdownMenu"
DropdownMenu.Size = UDim2.fromOffset(296, #STRATEGY_OPTIONS * 34 + 12)
DropdownMenu.BackgroundColor3 = PALETTE.CardBg
DropdownMenu.ZIndex = 21
DropdownMenu.Parent = DropdownOverlay
local dmC = Instance.new("UICorner"); dmC.CornerRadius = UDim.new(0, 10); dmC.Parent = DropdownMenu
local dmS = Instance.new("UIStroke"); dmS.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; dmS.Color = PALETTE.BrassStroke; dmS.Thickness = 1.8; dmS.Parent = DropdownMenu
local dmPad = Instance.new("UIPadding"); dmPad.PaddingTop = UDim.new(0, 6); dmPad.PaddingBottom = UDim.new(0, 6); dmPad.PaddingLeft = UDim.new(0, 6); dmPad.PaddingRight = UDim.new(0, 6); dmPad.Parent = DropdownMenu
local dmList = Instance.new("UIListLayout"); dmList.Padding = UDim.new(0, 4); dmList.SortOrder = Enum.SortOrder.LayoutOrder; dmList.Parent = DropdownMenu

local ddOptLabels = {}
local function RefreshDropdownMenu()
    DdValue.Text = Config.TargetStrategy .. (DropdownOverlay.Visible and "  ▲" or "  ▼")
    for opt, btn in pairs(ddOptLabels) do
        local selected = (opt == Config.TargetStrategy)
        btn.BackgroundColor3 = selected and PALETTE.GreenOn or PALETTE.ButtonWood
        btn.TextColor3 = selected and Color3.new(1, 1, 1) or PALETTE.CreamText
    end
end

for i, opt in ipairs(STRATEGY_OPTIONS) do
    local optBtn = Instance.new("TextButton")
    optBtn.LayoutOrder = i
    optBtn.Size = UDim2.new(1, 0, 0, 30)
    optBtn.Font = FONT_BODY
    optBtn.Text = opt
    optBtn.TextSize = 13
    optBtn.AutoButtonColor = false
    optBtn.ZIndex = 22
    optBtn.Parent = DropdownMenu
    local oc = Instance.new("UICorner"); oc.CornerRadius = UDim.new(0, 7); oc.Parent = optBtn
    ddOptLabels[opt] = optBtn
    SafeConnect(optBtn.Activated, function()
        Config.TargetStrategy = opt
        DropdownOverlay.Visible = false
        RefreshDropdownMenu()
        SaveSettings()
    end)
end

local function CloseDropdown()
    if DropdownOverlay.Visible then
        DropdownOverlay.Visible = false
        RefreshDropdownMenu()
    end
end

SafeConnect(DropdownOverlay.Activated, CloseDropdown)
SafeConnect(DropdownBtn.Activated, function()
    if DropdownOverlay.Visible then
        CloseDropdown()
        return
    end
    local mfPos = MainFrame.AbsolutePosition
    local mfSize = MainFrame.AbsoluteSize
    local dbPos = DropdownBtn.AbsolutePosition
    local dbSize = DropdownBtn.AbsoluteSize
    local sc = math.max(UiScale.Scale, 0.25)
    local relX = (dbPos.X - mfPos.X) / sc
    local relYBelow = (dbPos.Y + dbSize.Y - mfPos.Y + 4) / sc
    local menuH = DropdownMenu.Size.Y.Offset
    local maxH = mfSize.Y / sc - 10
    if relYBelow + menuH > maxH then
        relYBelow = math.max(46, (dbPos.Y - mfPos.Y) / sc - menuH - 4)
    end
    DropdownMenu.Position = UDim2.fromOffset(math.clamp(relX, 12, (mfSize.X / sc) - DropdownMenu.Size.X.Offset - 12), relYBelow)
    DropdownOverlay.Visible = true
    RefreshDropdownMenu()
end)
RefreshDropdownMenu()

-- Action Buttons
local function MakeActionButton(order, text, color, onClick)
    local Btn = Instance.new("TextButton")
    Btn.LayoutOrder = order
    Btn.Size = UDim2.new(1, 0, 0, 31)
    Btn.BackgroundColor3 = color
    Btn.Font = FONT_BODY
    Btn.Text = text
    Btn.TextColor3 = Color3.new(1, 1, 1)
    Btn.TextSize = 14
    Btn.AutoButtonColor = false
    Btn.Parent = ContentScroll
    local bC = Instance.new("UICorner"); bC.CornerRadius = UDim.new(0, 10); bC.Parent = Btn
    local bS = Instance.new("UIStroke"); bS.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; bS.Color = PALETTE.BrassStroke; bS.Thickness = 1.4; bS.Parent = Btn
    AttachPressFeedback(Btn)
    AddTextOutline(Btn, 1.2)
    SafeConnect(Btn.Activated, onClick)
    return Btn
end

MakeActionButton(7, "Go to Giftsplosion Hub (Claim UGC)", PALETTE.GreenOn, function()
    CloseDropdown()
    Session.LastStatus = "Teleporting to Giftsplosion Hub..."
    local winterRemote = ReplicatedStorage:FindFirstChild("WinterEventRemote")
    if game.PlaceId == PLACE_LOBBY and winterRemote then
        pcall(function()
            winterRemote:FireServer("hub")
        end)
    end
    task.delay(1.2, function()
        if Session.IsAlive and game.PlaceId ~= PLACE_GIFTSPLOSION_HUB then
            pcall(TeleportService.Teleport, TeleportService, PLACE_GIFTSPLOSION_HUB, LocalPlayer)
        end
    end)
end)

MakeActionButton(8, "Manual Claim / Enter Winter Match", PALETTE.ButtonWood, function()
    CloseDropdown()
    if game.PlaceId == PLACE_LOBBY then
        local winterRemote = ReplicatedStorage:FindFirstChild("WinterEventRemote")
        if winterRemote then
            if (Session.SantaState and Session.SantaState.done) or LocalPlayer:GetAttribute("WinterGift") == true then
                Session.LastStatus = "Claiming Santa Badge + Cozy Set..."
                winterRemote:FireServer("claim")
            else
                Session.LastStatus = "Sailing to Winter Gift Arena..."
                winterRemote:FireServer("go")
            end
        end
    elseif game.PlaceId == PLACE_CHRISTMAS or game.PlaceId == PLACE_BEGINNER then
        Session.LastStatus = "Returning to Lobby..."
        local mm = ReplicatedStorage:FindFirstChild("MatchMenu")
        local leave = mm and mm:FindFirstChild("Leave")
        if leave then
            leave:FireServer()
        end
    end
end)

-- Minimize / Expand Header Pill Transition (Section 21.11)
local function ApplyMinimizeState(minimized)
    Config.Minimized = minimized
    CloseDropdown()
    ModalUnlockBtn.Modal = not minimized
    if minimized then
        MainSizeConstraint.MinSize = Vector2.new(230, MIN_H)
        MainSizeConstraint.MaxSize = Vector2.new(320, MIN_H)
        HeaderBottomCover.Visible = false
        HeaderDivider.Visible = false
        ContentScroll.Visible = false
        Footer.Visible = false
        MainFrame.Size = UDim2.fromOffset(MIN_W, MIN_H)
        MinBtn.Text = "+"
        MinBtn.TextColor3 = PALETTE.GoldText
    else
        MainSizeConstraint.MinSize = Vector2.new(280, 360)
        MainSizeConstraint.MaxSize = Vector2.new(420, 540)
        MainFrame.Size = UDim2.fromOffset(EXPANDED_W, EXPANDED_H)
        HeaderBottomCover.Visible = true
        HeaderDivider.Visible = true
        ContentScroll.Visible = true
        Footer.Visible = true
        MinBtn.Text = "—"
        MinBtn.TextColor3 = PALETTE.CreamText
    end
    UpdateResponsiveScale()
end

SafeConnect(MinBtn.Activated, function()
    ApplyMinimizeState(not Config.Minimized)
    SaveSettings()
end)

SafeConnect(CloseBtn.Activated, function()
    CleanupSession()
end)

ApplyMinimizeState(Config.Minimized)

-- 11. Anti-AFK Protection
SafeConnect(LocalPlayer.Idled, function()
    if not Config.AntiAFK then
        return
    end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new(0, 0))
    end)
end)

-- 12. Place Workers
local function EnablePlayerControls()
    CallWithGameIdentityRetry(function()
        local ps = LocalPlayer:FindFirstChild("PlayerScripts")
        local pm = ps and ps:FindFirstChild("PlayerModule")
        if pm then
            require(pm):GetControls():Enable()
        end
    end)
end

local function DismissSantaModals()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if pg then
        local stg = pg:FindFirstChild("SantaTalkGui")
        if stg and stg:IsA("ScreenGui") and stg.Enabled then
            local box = stg:FindFirstChild("Box")
            local later = (box and box:FindFirstChild("Later")) or stg:FindFirstChild("Later", true)
            if later and (later:IsA("GuiButton")) then
                SafeClickButton(later)
            end
        end
        local whg = pg:FindFirstChild("WinterHowGui")
        if whg and whg:IsA("ScreenGui") and whg.Enabled then
            local panel = whg:FindFirstChild("Panel")
            local closeBtn = (panel and panel:FindFirstChild("Close")) or whg:FindFirstChild("Close", true)
            if closeBtn and closeBtn:IsA("GuiButton") then
                SafeClickButton(closeBtn)
            end
        end
    end

    CallWithGameIdentityRetry(function()
        local ps = LocalPlayer:FindFirstChild("PlayerScripts")
        local mod = (ps and ps:FindFirstChild("SantaTalk", true)) or ReplicatedStorage:FindFirstChild("SantaTalk", true)
        if mod and mod:IsA("ModuleScript") then
            local tbl = require(mod)
            if type(tbl) == "table" and type(tbl.close) == "function" then
                tbl.close()
            end
        end
    end)

    if pg then
        for _, name in ipairs({ "SantaTalkGui", "WinterHowGui" }) do
            local g = pg:FindFirstChild(name)
            if g and g:IsA("ScreenGui") and g.Enabled then
                g.Enabled = false
            end
        end
    end

    -- Ensure character stays visible if SantaTalk hid local parts
    local char = LocalPlayer.Character
    if char then
        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("BasePart") or d:IsA("Decal") then
                pcall(function()
                    d.LocalTransparencyModifier = 0
                end)
            end
        end
    end

    local cam = workspace.CurrentCamera
    if cam then
        cam.CameraType = Enum.CameraType.Custom
    end
    EnablePlayerControls()
end

local function DismissLobbyOnboarding()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if not pg then
        return
    end
    local fsg = pg:FindFirstChild("FirstShipNameGui")
    if fsg and fsg.Enabled then
        local skip = fsg:FindFirstChild("SkipButton", true)
        local clicked = skip and SafeClickButton(skip)
        if clicked then
            local t0 = os.clock()
            while fsg.Parent and fsg.Enabled and os.clock() - t0 < 0.3 do
                task.wait(0.05)
            end
        end
        if fsg.Parent and fsg.Enabled and not Session.OnboardingSubmitted then
            Session.OnboardingSubmitted = true
            local ssr = ReplicatedStorage:FindFirstChild("ShipSlotsRemotes")
            local nfs = ssr and ssr:FindFirstChild("NameFirstShip")
            if nfs then
                SafeSpawn(function()
                    pcall(nfs.InvokeServer, nfs, nil)
                end)
            end
            fsg.Enabled = false
        end
        LocalPlayer:SetAttribute("CustomShipsOnboarding", nil)
        if workspace.CurrentCamera then
            workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
        end
        EnablePlayerControls()
    end
    local tpg = pg:FindFirstChild("TutorialPromptGui")
    if tpg and tpg.Enabled then
        local tpr = ReplicatedStorage:FindFirstChild("TutorialPromptRemotes")
        local resp = tpr and tpr:FindFirstChild("Respond")
        if resp then
            pcall(function() resp:FireServer("skip") end)
        end
        tpg.Enabled = false
    end
end

local function RunLobbyStep()
    if not Config.AutoLobbyFlow then
        return
    end
    DismissLobbyOnboarding()

    if CheckBadgeOwnership(false) then
        DismissSantaModals()
        Session.LastStatus = "Badge Earned! Open Giftsplosion Hub"
        return
    end

    local winterRemote = ReplicatedStorage:FindFirstChild("WinterEventRemote")
    if not winterRemote then
        Session.LastStatus = "Waiting for WinterEventRemote..."
        return
    end

    -- Sync state with Santa before firing go/claim
    if not Session.SantaState and LocalPlayer:GetAttribute("WinterGift") ~= true then
        if os.clock() - Session.LastSantaTalkAt < 6 then
            Session.LastStatus = "Waiting for Santa state sync..."
            return
        end
        local winterFolder = workspace:FindFirstChild("WinterEvent")
        local santa = winterFolder and winterFolder:FindFirstChild("Santa")
        local talkPrompt = santa and santa:FindFirstChild("TalkPrompt", true)
        local _, _, hrp = GetCharacterParts()
        if talkPrompt and hrp then
            Session.LastSantaTalkAt = os.clock()
            Session.SantaSyncAttempts = Session.SantaSyncAttempts + 1
            Session.LastStatus = "Talking to Santa Skelly..."
            local cam = workspace.CurrentCamera
            if cam then
                cam.CameraType = Enum.CameraType.Custom
            end
            hrp.CFrame = santa:GetPivot() * CFrame.new(0, 0, -4.5)
            task.wait(0.35)
            SafeFirePrompt(talkPrompt)
            local tSync = os.clock()
            while not Session.SantaState and os.clock() - tSync < 1.5 and Session.IsAlive do
                task.wait(0.1)
            end
            DismissSantaModals()
            if not Session.SantaState and Session.SantaSyncAttempts < 2 then
                Session.LastStatus = "Retrying Santa state sync..."
                return
            end
        end
    end

    local st = Session.SantaState
    local isQuestDone = (st and st.done == true) or (LocalPlayer:GetAttribute("WinterGift") == true)

    if isQuestDone then
        if st and st.cozy == true and st.badge == true then
            Session.HasBadge = true
            Session.LastStatus = "Badge Earned! Open Giftsplosion Hub"
            return
        end
        if os.clock() - Session.LastClaimAt >= 4 then
            Session.LastClaimAt = os.clock()
            Session.LastStatus = "Claiming Santa Badge + Cozy Set..."
            winterRemote:FireServer("claim")
        end
        return
    end

    if os.clock() - Session.LastGoAt >= 12 then
        Session.LastGoAt = os.clock()
        Session.LastStatus = "Joining Winter Gift Arena..."
        winterRemote:FireServer("go")
    end
end

local function RunBeginnerStep()
    if not Config.AutoLobbyFlow then
        return
    end
    Session.LastStatus = "Leaving Beginner Battle for Lobby..."
    if os.clock() - Session.LastLeaveAt >= 8 then
        Session.LastLeaveAt = os.clock()
        local mm = ReplicatedStorage:FindFirstChild("MatchMenu")
        local leave = mm and mm:FindFirstChild("Leave")
        if leave then
            leave:FireServer()
        end
    end
end

local function SteerShipToward(myShip, myHull, targetPos, broadsideMode, evadeMode)
    local wheel = myShip:FindFirstChild("Stations") and myShip.Stations:FindFirstChild("Wheel")
    local helmPrompt = wheel and wheel:FindFirstChildWhichIsA("ProximityPrompt", true)
    local sci = GetSailControlRemote()
    if not helmPrompt or not sci then
        return
    end

    local _, hum = GetCharacterParts()
    local seatedHelm = hum and hum.SeatPart and wheel and hum.SeatPart:IsDescendantOf(wheel)
    if not seatedHelm then
        if not ClaimStation(helmPrompt, myHull) then
            return
        end
    end

    local anchorLv = tonumber(myShip:GetAttribute("AnchorLevel")) or 1
    local wantAnchor = (anchorLv < 0.9) and "startAnchor" or "holdAnchor"
    if wantAnchor ~= Session.AnchorCmd then
        Session.AnchorCmd = wantAnchor
        if wantAnchor == "startAnchor" then
            sci:FireServer("startAnchor", 1)
        else
            sci:FireServer("holdAnchor")
        end
    end

    local sailLv = tonumber(myShip:GetAttribute("SailLevel")) or 0
    local wantSail = (sailLv < 8) and "startSailDown" or "stopSail"
    if wantSail ~= Session.SailCmd then
        Session.SailCmd = wantSail
        if wantSail == "startSailDown" then
            sci:FireServer("startSailDown", 1)
            Session.SailingActive = true
        else
            sci:FireServer("stopSail")
            Session.SailingActive = false
        end
    end

    local toTarget = Vector3.new(targetPos.X - myHull.Position.X, 0, targetPos.Z - myHull.Position.Z)
    if toTarget.Magnitude < 5 then
        return
    end
    local flatLook = Vector3.new(myHull.CFrame.LookVector.X, 0, myHull.CFrame.LookVector.Z)
    local flatRight = Vector3.new(myHull.CFrame.RightVector.X, 0, myHull.CFrame.RightVector.Z)
    if flatLook.Magnitude < 0.01 or flatRight.Magnitude < 0.01 then
        return
    end

    local targetUnit = toTarget.Unit
    local desiredDir = evadeMode and -targetUnit or targetUnit
    local fwd = flatLook.Unit
    local right = flatRight.Unit

    if broadsideMode and not evadeMode then
        -- Align perpendicular to target with hysteresis so wave roll doesn't oscillate side
        local perpA = Vector3.new(-targetUnit.Z, 0, targetUnit.X)
        local perpB = -perpA
        local dotA = perpA:Dot(fwd)
        local dotB = perpB:Dot(fwd)
        if Session.BroadsideSide == 1 then
            if dotB > dotA + 0.25 then
                Session.BroadsideSide = -1
            end
        elseif Session.BroadsideSide == -1 then
            if dotA > dotB + 0.25 then
                Session.BroadsideSide = 1
            end
        else
            Session.BroadsideSide = (dotA >= dotB) and 1 or -1
        end
        desiredDir = (Session.BroadsideSide == 1) and perpA or perpB
    else
        Session.BroadsideSide = nil
    end

    local dotRight = desiredDir:Dot(right)
    local dotFwd = desiredDir:Dot(fwd)
    local turnDir = 0
    -- Verified live: startTurn(1) turns left (-right), startTurn(-1) turns right (+right)
    if dotFwd < -0.5 and math.abs(dotRight) <= 0.14 then
        turnDir = -1
    elseif dotRight > 0.14 then
        turnDir = -1
    elseif dotRight < -0.14 then
        turnDir = 1
    end

    if turnDir ~= Session.TurningDir then
        if turnDir == 0 then
            sci:FireServer("stopTurn")
        else
            sci:FireServer("startTurn", turnDir)
        end
        Session.TurningDir = turnDir
    end
end

local function RunChristmasStep()
    local dmState = ReplicatedStorage:GetAttribute("DmState")
    local giftsGiven = tonumber(LocalPlayer:GetAttribute("GiftsGiven")) or 0
    local questDone = LocalPlayer:GetAttribute("WinterQuestDone") == true or giftsGiven >= GIVE_GOAL
    local myShip = GetMyShip()
    local myGifts = myShip and (tonumber(myShip:GetAttribute("Gifts")) or 0) or 0
    local myHull = myShip and myShip:FindFirstChild("Hull")

    if myHull then
        EnsureShipSafety(myHull)
    end

    if not questDone then
        Session.QuestDoneAt = nil
    end

    -- Quest newly done (badge not earned yet) -> allow DataStore settle then return to Lobby to claim
    if Config.AutoLobbyFlow and questDone and not Session.HasBadge then
        Session.LastStatus = "Quest Done! Returning to Lobby..."
        ReleaseActiveStation()
        if dmState == "Results" then
            local rem = ReplicatedStorage:FindFirstChild("Remotes")
            local ec = rem and rem:FindFirstChild("EndChoice")
            if ec and os.clock() - Session.LastEndChoiceAt >= 4 then
                Session.LastEndChoiceAt = os.clock()
                ec:FireServer("lobby")
            end
        else
            Session.QuestDoneAt = Session.QuestDoneAt or os.clock()
            if os.clock() - Session.QuestDoneAt >= 2.0 and os.clock() - Session.LastLeaveAt >= 8 then
                Session.LastLeaveAt = os.clock()
                local mm = ReplicatedStorage:FindFirstChild("MatchMenu")
                local leave = mm and mm:FindFirstChild("Leave")
                if leave then
                    leave:FireServer()
                end
            end
        end
        return
    end

    -- Results screen handling
    if dmState == "Results" then
        ReleaseActiveStation()
        if Config.AutoLobbyFlow and not Session.HasBadge then
            local rem = ReplicatedStorage:FindFirstChild("Remotes")
            local ec = rem and rem:FindFirstChild("EndChoice")
            if ec and os.clock() - Session.LastEndChoiceAt >= 4 then
                Session.LastEndChoiceAt = os.clock()
                if myGifts <= KEEP_AT_MOST then
                    Session.LastStatus = "Round Won (<=7)! Waiting for QuestDone..."
                    task.delay(2.0, function()
                        if Session.IsAlive and (LocalPlayer:GetAttribute("WinterQuestDone") == true or (tonumber(LocalPlayer:GetAttribute("GiftsGiven")) or 0) >= GIVE_GOAL) then
                            ec:FireServer("lobby")
                        end
                    end)
                else
                    Session.LastStatus = "Round Over -> Queueing Rematch..."
                    ec:FireServer("rematch")
                end
            end
        else
            Session.LastStatus = "Round Over (Results)"
        end
        return
    end

    if dmState ~= "Round" or not myShip or not myHull then
        Session.LastStatus = "Waiting for Round (" .. tostring(dmState or "Init") .. ")"
        return
    end

    local _, hum = GetCharacterParts()
    local seatedCannonModel = nil
    if hum and hum.SeatPart then
        local cannonsFolder = myShip:FindFirstChild("Stations") and myShip.Stations:FindFirstChild("Cannons")
        if cannonsFolder and hum.SeatPart:IsDescendantOf(cannonsFolder) then
            seatedCannonModel = hum.SeatPart.Parent
        end
    end

    -- Find valid target in cannon arc (with pre-solved ballistics)
    local best = nil
    if Config.AutoFireGifts and myGifts > 0 then
        best = FindBestCannonTarget(myShip, myHull, seatedCannonModel)
    end

    if best then
        local sci = GetSailControlRemote()
        if not sci then
            return
        end

        -- Claim cannon if not already seated in it
        if seatedCannonModel ~= best.cannon.model then
            if Session.SailingActive or Session.TurningDir ~= 0 or Session.AnchorCmd ~= nil or Session.SailCmd ~= nil then
                ReleaseActiveStation()
            end
            Session.LastStatus = "Claiming " .. best.cannon.model.Name .. "..."
            if not ClaimStation(best.cannon.prompt, myHull) then
                Session.CannonCooldowns[best.cannon.model] = os.clock() + 4
                Session.LastStatus = "Retrying cannon claim..."
                return
            end
        end

        -- Wait for reload readiness
        local now = os.clock()
        if now < Session.ServerReloadUntil or (now - Session.LastShotAt < 2.6) then
            Session.LastStatus = ("Aiming at %s (%d studs)"):format(best.enemy.ship.Name, math.floor(best.dist))
            return
        end

        local rp = best.cannon.rotPart
        local sol = best.sol
        local baseYaw = GetCannonNeutralYaw(best.cannon.model, rp)
        local yOff = math.clamp(math.atan2(math.sin(sol.dYaw - baseYaw), math.cos(sol.dYaw - baseYaw)), -0.785, 0.785)
        local pitch = math.clamp(sol.theta - 0.0574, -0.698, 0.698)

        sci:FireServer("UpdateAim", yOff, pitch)
        task.wait(0.15)
        if not Session.IsAlive or ReplicatedStorage:GetAttribute("DmState") ~= "Round" then
            return
        end
        if not rp.Parent or not myHull.Parent or not best.enemy.hull.Parent then
            return
        end
        local _, hum2 = GetCharacterParts()
        if not hum2 or not hum2.SeatPart or not hum2.SeatPart:IsDescendantOf(best.cannon.model) then
            return
        end

        local actualMuzzle = rp.CFrame:PointToWorldSpace(MUZZLE_SPAWN_LOCAL)
        local sol2 = SolveBallisticShot(actualMuzzle, myHull.AssemblyLinearVelocity, best.enemy.hull)
        if not sol2 then
            Session.LastStatus = "Target moved out of arc"
            return
        end
        local baseYaw2 = GetCannonNeutralYaw(best.cannon.model, rp)
        local yOff2 = math.atan2(math.sin(sol2.dYaw - baseYaw2), math.cos(sol2.dYaw - baseYaw2))
        if math.abs(yOff2) > MAX_YAW_RAD + 0.05 then
            Session.LastStatus = "Target yaw drifted"
            return
        end

        sci:FireServer("Shoot", actualMuzzle, sol2.launchVel, workspace:GetServerTimeNow())
        Session.LastShotAt = os.clock()
        Session.LastStatus = ("Fired Gift -> %s (%d studs)"):format(best.enemy.ship.Name, math.floor(best.dist))
        return
    end

    -- No target in arc or 0 gifts left -> sail closer or evade
    if Config.AutoSailBroadside then
        local enemies = GetEnemyShips(myShip)
        table.sort(enemies, function(a, b)
            return (a.hull.Position - myHull.Position).Magnitude < (b.hull.Position - myHull.Position).Magnitude
        end)
        local nearest = enemies[1]
        if nearest then
            local dist = (nearest.hull.Position - myHull.Position).Magnitude
            if myGifts <= 0 then
                Session.LastStatus = ("0 Gifts! Evading (%d studs)"):format(math.floor(dist))
                SteerShipToward(myShip, myHull, nearest.hull.Position, false, true)
            else
                Session.LastStatus = ("Sailing toward %s (%d studs)"):format(nearest.ship.Name, math.floor(dist))
                SteerShipToward(myShip, myHull, nearest.hull.Position, dist <= 520, false)
            end
        else
            Session.LastStatus = "No enemy ships active"
        end
    else
        Session.LastStatus = myGifts <= 0 and "0 Gifts Left — Hold Position" or "No Target in Cannon Arc"
    end
end

-- 13. Live UI Refresh Loop
SafeSpawn(function()
    CheckBadgeOwnership(true)
    while Session.IsAlive do
        pcall(function()
            local hasBadge = Session.HasBadge
            local badgeText = hasBadge and "EARNED" or "Not Earned"
            PlaceStatusLbl.Text = "Place: " .. GetPlaceLabel() .. "  |  Badge: " .. badgeText
            PlaceStatusLbl.TextColor3 = hasBadge and PALETTE.GreenBright or PALETTE.GoldText

            local anyEnabled = Config.AutoFireGifts or Config.AutoSailBroadside or Config.AutoLobbyFlow
            if hasBadge and game.PlaceId ~= PLACE_CHRISTMAS then
                LiveStateLbl.Text = "Status: Complete (Skellys Mask Ready)"
            elseif anyEnabled then
                LiveStateLbl.Text = "Status: " .. Session.LastStatus
            else
                LiveStateLbl.Text = "Status: Standby / Idle"
            end

            local given = tonumber(LocalPlayer:GetAttribute("GiftsGiven"))
                or (Session.SantaState and tonumber(Session.SantaState.given))
                or 0
            local myShip = (game.PlaceId == PLACE_CHRISTMAS) and GetMyShip() or nil
            local deckStr = myShip and tostring(tonumber(myShip:GetAttribute("Gifts")) or 0) or "--"
            MetricsLbl.Text = ("Gifts Given: %d / %d  |  Deck: %s (<= %d)"):format(given, GIVE_GOAL, deckStr, KEEP_AT_MOST)

            local isComplete = hasBadge or LocalPlayer:GetAttribute("WinterQuestDone") == true or (Session.SantaState and Session.SantaState.done == true)
            local ratio = isComplete and 1 or math.clamp(given / GIVE_GOAL, 0, 1)
            ProgressFill.Size = UDim2.new(ratio, 0, 1, 0)

            if Session.LastAlert ~= "" and (os.clock() - Session.LastAlertAt) >= 8 then
                Session.LastAlert = ""
            end

            if Session.LastAlert ~= "" then
                AlertLbl.Text = Session.LastAlert
                AlertLbl.TextColor3 = PALETTE.Crimson
            else
                AlertLbl.Text = "Target: Santa's Gift Helper -> Skellys Mask"
                AlertLbl.TextColor3 = PALETTE.MutedText
            end
        end)
        task.wait(0.35)
    end
end)

-- 14. Main Automation Coordinator Loop
SafeSpawn(function()
    task.wait(0.6)
    while Session.IsAlive do
        AttachRemoteListeners()
        local pid = game.PlaceId
        local ok, err = pcall(function()
            if pid == PLACE_BEGINNER then
                RunBeginnerStep()
            elseif pid == PLACE_LOBBY then
                RunLobbyStep()
            elseif pid == PLACE_CHRISTMAS then
                RunChristmasStep()
            else
                Session.LastStatus = "Unsupported Place: " .. tostring(pid)
            end
        end)
        if not ok and err then
            SetAlert(tostring(err):sub(1, 70))
        end
        task.wait(0.35)
    end
end)
