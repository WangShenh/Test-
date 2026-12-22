--[[
    Illegal Soccer - Giftsplosion 2026 Free UGC Automation Hub
    Target Qualifying Reward: Soccer Head (Free UGC via Giftsplosion Event)
    Verified Target Badge: "Giftsplosion: Special Delivery!" (BadgeId: 809893746887735)
    Verified Acquisition Path:
      [Optional Prereq] Complete Tutorial (if TutorialSession is active)
      -> Join Match ("NEW" Team1/Team2)
      -> Collect GameplayItemBoxes & Hit 5 Opponents with Offensive Items
      -> Complete Match -> Return to Lobby
      -> Walk within 8 studs of an Eligible Recipient & Give Holiday Gift
      -> Earn Badge 809893746887735 -> Claim Soccer Head UGC in Giftsplosion Hub (PlaceId 132335197074703)
    Credit: @FhriiXPloit (YouTube)
]]

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local TARGET_GAME_ID = 10155360168
local TARGET_PLACE_ID = 126987974021910
local GIFTSPLOSION_BADGE_ID = 809893746887735
local GIFTSPLOSION_HUB_PLACE_ID = 132335197074703

if game.GameId ~= TARGET_GAME_ID and game.PlaceId ~= TARGET_PLACE_ID then
    return
end

local Env = (type(getgenv) == "function" and getgenv()) or _G
if Env.IllegalSoccerGiftsplosionCleanup then
    pcall(Env.IllegalSoccerGiftsplosionCleanup)
    Env.IllegalSoccerGiftsplosionCleanup = nil
end

-- Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local BadgeService = game:GetService("BadgeService")
local VirtualUser = game:GetService("VirtualUser")

local CoreGui = nil
pcall(function()
    CoreGui = game:GetService("CoreGui")
end)

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 30)

-- Remove any orphaned GUI instances left behind by prior interrupted runs
for _, guiParent in ipairs({ CoreGui, PlayerGui }) do
    if guiParent then
        pcall(function()
            for _, child in ipairs(guiParent:GetChildren()) do
                if child.Name == "IllegalSoccerGiftsplosionHub" then
                    child:Destroy()
                end
            end
        end)
    end
end

-- Thread identity helpers for calling game modules safely
local GetIdentity = (type(getthreadidentity) == "function" and getthreadidentity)
    or (type(get_thread_identity) == "function" and get_thread_identity)
    or (type(getthreadcontext) == "function" and getthreadcontext)
    or nil
local SetIdentity = (type(setthreadidentity) == "function" and setthreadidentity)
    or (type(set_thread_identity) == "function" and set_thread_identity)
    or (type(setthreadcontext) == "function" and set_thread_context)
    or nil

local function callGameSafe(fn, ...)
    local ok, a, b, c = pcall(fn, ...)
    if ok then
        return true, a, b, c
    end
    if type(SetIdentity) == "function" then
        local prev = type(GetIdentity) == "function" and GetIdentity() or nil
        if prev ~= 2 then
            pcall(SetIdentity, 2)
        end
        local ok2, a2, b2, c2 = pcall(fn, ...)
        if prev ~= nil then
            pcall(SetIdentity, prev)
        end
        if ok2 then
            return true, a2, b2, c2
        end
    end
    return false, a
end

-- Session & Resource Registry
local Session = {
    Unloaded = false,
    Generation = ((Env.IllegalSoccerGiftsplosionState and Env.IllegalSoccerGiftsplosionState.Generation) or 0) + 1,
    Connections = {},
    Threads = {},
    RenderBindings = {},
}
Env.IllegalSoccerGiftsplosionState = Session

local function trackConn(conn)
    if conn then
        table.insert(Session.Connections, conn)
    end
    return conn
end

local function spawnManaged(fn)
    local t = task.spawn(function()
        fn()
    end)
    table.insert(Session.Threads, t)
    return t
end

local function bindRender(name, priority, fn)
    pcall(function()
        RunService:UnbindFromRenderStep(name)
    end)
    RunService:BindToRenderStep(name, priority, fn)
    Session.RenderBindings[name] = true
end

local function unbindRender(name)
    Session.RenderBindings[name] = nil
    pcall(function()
        RunService:UnbindFromRenderStep(name)
    end)
end

-- Settings & Persistence
local CONFIG_FOLDER = "FhriiXPloit"
local CONFIG_PATH = CONFIG_FOLDER .. "/IllegalSoccer_Giftsplosion.json"

local DefaultSettings = {
    AutoUGC = false,
    AutoTutorial = true,
    AutoJoinMatch = true,
    AutoFarmHits = true,
    AutoDeliverGift = true,
    AutoHelpScore = true,
    AutoAntiAFK = true,
    PreferredTeam = "Auto", -- "Auto" | "Team1" | "Team2"
    Minimized = false,
    WindowPosXScale = 0.985,
    WindowPosXOffset = 0,
    WindowPosYScale = 0.14,
    WindowPosYOffset = 0,
}

local Settings = {}
for k, v in pairs(DefaultSettings) do
    Settings[k] = v
end

local function loadSettings()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then
        return
    end
    local ok, raw = pcall(function()
        if isfile(CONFIG_PATH) then
            return readfile(CONFIG_PATH)
        end
        return nil
    end)
    if not ok or type(raw) ~= "string" or raw == "" then
        return
    end
    local okDec, decoded = pcall(function()
        return HttpService:JSONDecode(raw)
    end)
    if okDec and type(decoded) == "table" then
        for k, def in pairs(DefaultSettings) do
            if type(decoded[k]) == type(def) then
                Settings[k] = decoded[k]
            end
        end
    end
    Settings.WindowPosXScale = math.clamp(Settings.WindowPosXScale, 0.25, 0.995)
    Settings.WindowPosYScale = math.clamp(Settings.WindowPosYScale, 0.01, 0.92)
end

local savePending = false
local function writeSettingsToDisk()
    if type(writefile) ~= "function" then
        return
    end
    pcall(function()
        if type(isfolder) == "function" and type(makefolder) == "function" then
            if not isfolder(CONFIG_FOLDER) then
                makefolder(CONFIG_FOLDER)
            end
        end
        writefile(CONFIG_PATH, HttpService:JSONEncode(Settings))
    end)
end

local function saveSettings()
    if type(writefile) ~= "function" then
        return
    end
    if savePending then
        return
    end
    savePending = true
    task.delay(0.15, function()
        savePending = false
        if Session.Unloaded then
            return
        end
        writeSettingsToDisk()
    end)
end

loadSettings()

-- Game Module Resolution
local ModulesFolder = ReplicatedStorage:WaitForChild("Modules", 20)
local ClientFolder = ReplicatedStorage:WaitForChild("Client", 20)
local RemotesFolder = ReplicatedStorage:WaitForChild("Remotes", 20)

local function safeRequire(inst)
    if not inst then
        return nil
    end
    local ok, mod = callGameSafe(require, inst)
    if ok then
        return mod
    end
    return nil
end

local GameModules = {
    Colors = safeRequire(ModulesFolder and ModulesFolder:FindFirstChild("Visual") and ModulesFolder.Visual:FindFirstChild("Colors")),
    CharacterControllers = safeRequire(ModulesFolder and ModulesFolder:FindFirstChild("Characters") and ModulesFolder.Characters:FindFirstChild("CharacterControllers")),
    CharacterMotion = safeRequire(ModulesFolder and ModulesFolder:FindFirstChild("Characters") and ModulesFolder.Characters:FindFirstChild("CharacterMotion")),
    Actors = safeRequire(ModulesFolder and ModulesFolder:FindFirstChild("Characters") and ModulesFolder.Characters:FindFirstChild("Actors")),
    Ragdoll = safeRequire(ModulesFolder and ModulesFolder:FindFirstChild("Characters") and ModulesFolder.Characters:FindFirstChild("Ragdoll")),
    ItemIds = safeRequire(ModulesFolder and ModulesFolder:FindFirstChild("Items") and ModulesFolder.Items:FindFirstChild("ItemIds")),
    ItemCommands = safeRequire(ModulesFolder and ModulesFolder:FindFirstChild("Items") and ModulesFolder.Items:FindFirstChild("ItemCommands")),
    ItemBoxes = safeRequire(ModulesFolder and ModulesFolder:FindFirstChild("Items") and ModulesFolder.Items:FindFirstChild("ItemBoxes")),
    ItemActivation = safeRequire(ModulesFolder and ModulesFolder:FindFirstChild("Items") and ModulesFolder.Items:FindFirstChild("ItemActivation")),
    ActorTargeting = safeRequire(ModulesFolder and ModulesFolder:FindFirstChild("Items") and ModulesFolder.Items:FindFirstChild("ActorTargeting")),
    TeamJoinPlatforms = safeRequire(ModulesFolder and ModulesFolder:FindFirstChild("Gameplay") and ModulesFolder.Gameplay:FindFirstChild("TeamJoinPlatforms")),
    WinterGift = safeRequire(ModulesFolder and ModulesFolder:FindFirstChild("Gameplay") and ModulesFolder.Gameplay:FindFirstChild("WinterGift")),
    TutorialSettings = safeRequire(ModulesFolder and ModulesFolder:FindFirstChild("Gameplay") and ModulesFolder.Gameplay:FindFirstChild("TutorialSettings")),
    MatchSettings = safeRequire(ModulesFolder and ModulesFolder:FindFirstChild("Gameplay") and ModulesFolder.Gameplay:FindFirstChild("MatchSettings")),
    Controls = safeRequire(ModulesFolder and ModulesFolder:FindFirstChild("Gameplay") and ModulesFolder.Gameplay:FindFirstChild("Controls")),
    Keybinds = safeRequire(ModulesFolder and ModulesFolder:FindFirstChild("Gameplay") and ModulesFolder.Gameplay:FindFirstChild("Keybinds")),
    Sprint = safeRequire(ModulesFolder and ModulesFolder:FindFirstChild("Actions") and ModulesFolder.Actions:FindFirstChild("Sprint")),
}

local ClientModules = {
    TutorialSession = safeRequire(ClientFolder and ClientFolder:FindFirstChild("Gameplay") and ClientFolder.Gameplay:FindFirstChild("TutorialSession")),
    BallRenderer = safeRequire(ClientFolder and ClientFolder:FindFirstChild("Gameplay") and ClientFolder.Gameplay:FindFirstChild("Ball") and ClientFolder.Gameplay.Ball:FindFirstChild("Renderer")),
    ItemUseState = safeRequire(ClientFolder and ClientFolder:FindFirstChild("Gameplay") and ClientFolder.Gameplay:FindFirstChild("ItemUseState")),
    ActorTeams = safeRequire(ClientFolder and ClientFolder:FindFirstChild("Gameplay") and ClientFolder.Gameplay:FindFirstChild("ActorTeams")),
    Shoot = safeRequire(ClientFolder and ClientFolder:FindFirstChild("Gameplay") and ClientFolder.Gameplay:FindFirstChild("Actions") and ClientFolder.Gameplay.Actions:FindFirstChild("Shoot")),
    Pass = safeRequire(ClientFolder and ClientFolder:FindFirstChild("Gameplay") and ClientFolder.Gameplay:FindFirstChild("Actions") and ClientFolder.Gameplay.Actions:FindFirstChild("Pass")),
    SlideTackleInput = safeRequire(ClientFolder and ClientFolder:FindFirstChild("Gameplay") and ClientFolder.Gameplay:FindFirstChild("Actions") and ClientFolder.Gameplay.Actions:FindFirstChild("SlideTackleInput")),
    CallForPass = safeRequire(ClientFolder and ClientFolder:FindFirstChild("Gameplay") and ClientFolder.Gameplay:FindFirstChild("Actions") and ClientFolder.Gameplay.Actions:FindFirstChild("CallForPass")),
    Dodge = safeRequire(ClientFolder and ClientFolder:FindFirstChild("Gameplay") and ClientFolder.Gameplay:FindFirstChild("Actions") and ClientFolder.Gameplay.Actions:FindFirstChild("Dodge")),
    ItemsUI = safeRequire(ClientFolder and ClientFolder:FindFirstChild("Interface") and ClientFolder.Interface:FindFirstChild("Items")),
    Reticle = safeRequire(ClientFolder and ClientFolder:FindFirstChild("Interface") and ClientFolder.Interface:FindFirstChild("Reticle")),
    WinterGiftCarry = safeRequire(ClientFolder and ClientFolder:FindFirstChild("Interface") and ClientFolder.Interface:FindFirstChild("WinterGiftCarry")),
    MovementActivity = safeRequire(ClientFolder and ClientFolder:FindFirstChild("Player") and ClientFolder.Player:FindFirstChild("MovementActivity")),
    LobbyVisibility = safeRequire(ClientFolder and ClientFolder:FindFirstChild("Environment") and ClientFolder.Environment:FindFirstChild("LobbyVisibility")),
    RollsState = safeRequire(ClientFolder and ClientFolder:FindFirstChild("Interface") and ClientFolder.Interface:FindFirstChild("RollsState")),
    KickoffFreeze = safeRequire(ClientFolder and ClientFolder:FindFirstChild("Gameplay") and ClientFolder.Gameplay:FindFirstChild("KickoffFreeze")),
    GoalReplay = safeRequire(ClientFolder and ClientFolder:FindFirstChild("Gameplay") and ClientFolder.Gameplay:FindFirstChild("Replay") and ClientFolder.Gameplay.Replay:FindFirstChild("GoalReplay")),
    LocalKartDriving = safeRequire(ClientFolder and ClientFolder:FindFirstChild("Gameplay") and ClientFolder.Gameplay:FindFirstChild("ItemEffects") and ClientFolder.Gameplay.ItemEffects:FindFirstChild("LocalKartDriving")),
}

-- Remotes
local function getRemote(folderName, remoteName)
    if not RemotesFolder then
        return nil
    end
    local f = RemotesFolder:FindFirstChild(folderName)
    return f and f:FindFirstChild(remoteName) or nil
end

local Remotes = {
    WinterGiftRequest = getRemote("WinterGift", "Request"),
    WinterGiftState = getRemote("WinterGift", "State"),
    WinterGiftReceived = getRemote("WinterGift", "Received"),
    MatchAction = getRemote("Match", "Action"),
    MatchState = getRemote("Match", "State"),
    ItemsRequest = getRemote("Items", "Request"),
    ItemsState = getRemote("Items", "State"),
    TutorialAction = getRemote("Tutorial", "Action"),
    TutorialState = getRemote("Tutorial", "State"),
    BallCallForPass = getRemote("Ball", "CallForPass"),
    BadgesAwarded = getRemote("Badges", "Awarded"),
}

-- Live State Tracking
local RuntimeState = {
    Phase = "Idle",
    Detail = "Ready to start",
    LastAction = "None",
    WinterGift = {
        Enabled = true,
        HitCount = 0,
        RequiredHits = 5,
        Sent = false,
        BadgeAwarded = false,
        CanReturnToHub = false,
        EligibleRecipientIds = nil,
        Coins = 500,
    },
    Match = {
        IsActive = false,
        MatchMode = nil,
        LocalTeamName = nil,
        IsIntermission = false,
        CanNewTeam1 = false,
        CanNewTeam2 = false,
        PlayerTeams = {},
        IsAfkBenched = false,
    },
    Items = {
        Slots = {},
        EquippedItem = nil,
    },
    HasBadge = false,
    BadgeChecked = false,
    LocalActionId = math.floor(workspace:GetServerTimeNow() * 1000) + 1000,
    BlacklistedBoxes = {},
    LastProgressAt = os.clock(),
    LastHitCount = -1,
    LastMatchJoinRequestAt = 0,
    LastGiftFireAt = 0,
    LastItemUseAt = 0,
    LastSlotEquipAt = 0,
    LastRollRequestAt = 0,
    TutorialStepBusyUntil = 0,
    LastError = nil,
    MoveTarget = nil,
    MoveSprint = false,
    MoveActive = false,
    MoveJumpRequestAt = 0,
    AimLockTarget = nil,
    AimLockOffsetY = 1.3,
    AimLockUntil = 0,
    AimLockUseHighReticle = false,
    ItemAttempts = {},
    SkippedSlots = {},
    BlacklistedRecipients = {},
    BarricadeYawStep = 0,
}

local function nextActionId()
    RuntimeState.LocalActionId = RuntimeState.LocalActionId + 1
    return RuntimeState.LocalActionId
end

-- Seed WinterGift cached state if already received by game's LocalScript
if type(getconnections) == "function" and Remotes.WinterGiftState then
    pcall(function()
        for _, conn in ipairs(getconnections(Remotes.WinterGiftState.OnClientEvent)) do
            if conn.Function and debug and debug.getupvalues then
                for _, val in ipairs(debug.getupvalues(conn.Function)) do
                    if type(val) == "table" and val.Enabled ~= nil and val.RequiredHits ~= nil then
                        for k, v in pairs(val) do
                            RuntimeState.WinterGift[k] = v
                        end
                    end
                end
            end
        end
    end)
end

local function refreshBadgeOwnership(force)
    if RuntimeState.HasBadge and not force then
        return true
    end
    local ok, owned = callGameSafe(function()
        return BadgeService:UserHasBadgeAsync(LocalPlayer.UserId, GIFTSPLOSION_BADGE_ID)
    end)
    if ok and type(owned) == "boolean" then
        RuntimeState.HasBadge = owned
        RuntimeState.BadgeChecked = true
    end
    return RuntimeState.HasBadge
end

if Remotes.WinterGiftState then
    trackConn(Remotes.WinterGiftState.OnClientEvent:Connect(function(data)
        if type(data) ~= "table" then
            return
        end
        for k, v in pairs(data) do
            RuntimeState.WinterGift[k] = v
        end
        if data.HitCount ~= RuntimeState.LastHitCount then
            RuntimeState.LastHitCount = data.HitCount or 0
            RuntimeState.LastProgressAt = os.clock()
        end
        if data.BadgeAwarded == true then
            RuntimeState.HasBadge = true
            RuntimeState.BadgeChecked = true
        end
    end))
end

if Remotes.MatchState then
    trackConn(Remotes.MatchState.OnClientEvent:Connect(function(data)
        if type(data) ~= "table" or data.Kind == "StatDelta" then
            return
        end
        RuntimeState.Match = data
    end))
end

if Remotes.ItemsState then
    trackConn(Remotes.ItemsState.OnClientEvent:Connect(function(data)
        if type(data) ~= "table" then
            return
        end
        RuntimeState.Items = data
    end))
end

if Remotes.BadgesAwarded then
    trackConn(Remotes.BadgesAwarded.OnClientEvent:Connect(function(payload)
        if type(payload) == "table" and payload.BadgeId == GIFTSPLOSION_BADGE_ID then
            RuntimeState.HasBadge = true
            RuntimeState.BadgeChecked = true
        end
    end))
end

-- Request initial states
spawnManaged(function()
    task.wait(0.2)
    refreshBadgeOwnership(true)
    if Remotes.WinterGiftRequest then
        pcall(function() Remotes.WinterGiftRequest:FireServer() end)
    end
    if Remotes.MatchAction then
        pcall(function() Remotes.MatchAction:FireServer("RequestState") end)
    end
    if Remotes.ItemsRequest and GameModules.ItemCommands then
        pcall(function() Remotes.ItemsRequest:FireServer(GameModules.ItemCommands.RequestState()) end)
    end
end)

-- Character & Movement Engine (100% Native ControllerManager via CharacterControllers.SetMoveCommand)
local function getLocalCharacter()
    local char = LocalPlayer.Character
    if not char or not char.Parent then
        return nil, nil, nil
    end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then
        return nil, nil, nil
    end
    return char, hrp, hum
end

local lastSprintState = false

local function setSprinting(enabled)
    enabled = enabled == true
    if enabled == lastSprintState then
        return
    end
    local char = LocalPlayer.Character
    if not char or not GameModules.Sprint then
        return
    end
    lastSprintState = enabled
    callGameSafe(function()
        if GameModules.Sprint.SetCharacterIsSprinting then
            GameModules.Sprint.SetCharacterIsSprinting(LocalPlayer, enabled)
        end
    end)
end

local function stopMovement()
    RuntimeState.MoveActive = false
    RuntimeState.MoveTarget = nil
    RuntimeState.MoveSprint = false
    local char, hrp = getLocalCharacter()
    if char and GameModules.CharacterControllers then
        callGameSafe(function()
            local look = hrp and hrp.CFrame.LookVector or Vector3.new(0, 0, -1)
            GameModules.CharacterControllers.SetMoveCommand(char, Vector3.zero, look, false)
        end)
    end
    lastSprintState = false
    local char2 = LocalPlayer.Character
    if char2 and GameModules.Sprint then
        callGameSafe(function()
            if GameModules.Sprint.SetCharacterIsSprinting then
                GameModules.Sprint.SetCharacterIsSprinting(LocalPlayer, false)
            end
        end)
    end
end

trackConn(LocalPlayer.CharacterAdded:Connect(function()
    RuntimeState.AimLockTarget = nil
    RuntimeState.AimLockUntil = 0
    lastSprintState = false
    table.clear(RuntimeState.ItemAttempts)
end))

local function setMoveTarget(pos, useSprint)
    RuntimeState.MoveTarget = pos
    RuntimeState.MoveSprint = useSprint == true
    RuntimeState.MoveActive = pos ~= nil
end

local RENDER_MOVE_NAME = "IllegalSoccerGiftsplosionMove"
bindRender(RENDER_MOVE_NAME, Enum.RenderPriority.Input.Value + 50, function()
    if Session.Unloaded or not RuntimeState.MoveActive or not RuntimeState.MoveTarget then
        return
    end
    pcall(function()
        local char, hrp = getLocalCharacter()
        if not char or not hrp or not GameModules.CharacterControllers then
            return
        end
        local target = RuntimeState.MoveTarget
        local delta = Vector3.new(target.X - hrp.Position.X, 0, target.Z - hrp.Position.Z)
        if delta.Magnitude <= 1.25 then
            GameModules.CharacterControllers.SetMoveCommand(char, Vector3.zero, hrp.CFrame.LookVector, false)
            setSprinting(false)
            return
        end
        local dir = delta.Unit
        GameModules.CharacterControllers.SetMoveCommand(char, dir, dir, false)
        setSprinting(RuntimeState.MoveSprint)
    end)
end)

local function jumpOnce()
    local now = os.clock()
    if now - RuntimeState.MoveJumpRequestAt < 0.6 then
        return
    end
    RuntimeState.MoveJumpRequestAt = now
    local char = LocalPlayer.Character
    if char and GameModules.CharacterControllers then
        callGameSafe(function()
            GameModules.CharacterControllers.SetJumpCommand(char, true)
            task.delay(0.1, function()
                if char.Parent then
                    pcall(GameModules.CharacterControllers.SetJumpCommand, char, false)
                end
            end)
        end)
    end
end

-- Anti-AFK Protection
trackConn(LocalPlayer.Idled:Connect(function()
    if not Settings.AutoAntiAFK or Session.Unloaded then
        return
    end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
    if ClientModules.MovementActivity and ClientModules.MovementActivity.RecordActivity then
        callGameSafe(ClientModules.MovementActivity.RecordActivity)
    end
end))

spawnManaged(function()
    while not Session.Unloaded do
        if Settings.AutoUGC and Settings.AutoAntiAFK then
            if ClientModules.MovementActivity and ClientModules.MovementActivity.RecordActivity then
                callGameSafe(ClientModules.MovementActivity.RecordActivity)
            end
            if RuntimeState.Match and RuntimeState.Match.IsAfkBenched and Remotes.MatchAction then
                pcall(function() Remotes.MatchAction:FireServer("AfkReturn") end)
            end
        end
        task.wait(4)
    end
end)

-- Item Classification
local ItemIds = GameModules.ItemIds or {
    Barricades = "barricades",
    Boomerang = "boomerang",
    EnergyDrink = "energyDrink",
    Flintlock = "flintlock",
    Forcefield = "forcefield",
    FreezeGun = "freezeGun",
    GoKart = "goKart",
    GrapplingHook = "grapplingHook",
    Grenade = "grenade",
    Jetpack = "jetpack",
    Landmines = "landmines",
    Magnet = "magnet",
    OilSpill = "oilSpill",
    Bazooka = "bazooka",
    RocketPunch = "rocketPunch",
    Shotgun = "shotgun",
    Sledgehammer = "sledgehammer",
    Supercharge = "supercharge",
}

local OFFENSIVE_ITEMS = {
    [ItemIds.Flintlock] = { Range = 75, Style = "Ranged", AimY = 1.4, MultiShotWait = 0.85 },
    [ItemIds.Shotgun] = { Range = 42, Style = "Ranged", AimY = 1.3 },
    [ItemIds.Bazooka] = { Range = 75, Style = "Ranged", AimY = 1.0 },
    [ItemIds.FreezeGun] = { Range = 68, Style = "Ranged", AimY = 1.4 },
    [ItemIds.Boomerang] = { Range = 60, Style = "Ranged", AimY = 1.3 },
    [ItemIds.Grenade] = { Range = 52, Style = "Ranged", AimY = 1.6 },
    [ItemIds.RocketPunch] = { Range = 58, Style = "Ranged", AimY = 1.4 },
    [ItemIds.Sledgehammer] = { Range = 11, Style = "Melee", AimY = 1.2 },
    [ItemIds.Jetpack] = { Range = 26, Style = "Melee", AimY = 0.5 },
    [ItemIds.Landmines] = { Range = 7, Style = "Drop", AimY = 0 },
    [ItemIds.OilSpill] = { Range = 7, Style = "Drop", AimY = 0 },
}

local UTILITY_ITEMS = {
    [ItemIds.EnergyDrink] = true,
    [ItemIds.Forcefield] = true,
    [ItemIds.Supercharge] = true,
    [ItemIds.Barricades] = true,
    [ItemIds.Magnet] = true,
    [ItemIds.GrapplingHook] = true,
    [ItemIds.GoKart] = true,
}

-- Input Mock & Action Helpers (Works even when Roblox window is unfocused)
local function makeKeyInput(keyCode, userInputType)
    return {
        KeyCode = keyCode or Enum.KeyCode.Unknown,
        UserInputType = userInputType or Enum.UserInputType.Keyboard,
        UserInputState = Enum.UserInputState.Begin,
        Position = Vector3.zero,
        Delta = Vector3.zero,
    }
end

local function resolveActionInput(actionName)
    if GameModules.Keybinds then
        local ok, binding = callGameSafe(GameModules.Keybinds.Get, actionName)
        if ok and type(binding) == "table" then
            if binding.KeyCodes and binding.KeyCodes[1] then
                return makeKeyInput(binding.KeyCodes[1], Enum.UserInputType.Keyboard)
            end
            if binding.InputTypes and binding.InputTypes[1] then
                return makeKeyInput(Enum.KeyCode.Unknown, binding.InputTypes[1])
            end
        end
    end
    local fallbacks = {
        Kick = makeKeyInput(Enum.KeyCode.Unknown, Enum.UserInputType.MouseButton1),
        Pass = makeKeyInput(Enum.KeyCode.Unknown, Enum.UserInputType.MouseButton2),
        Lob = makeKeyInput(Enum.KeyCode.F, Enum.UserInputType.Keyboard),
        Request = makeKeyInput(Enum.KeyCode.R, Enum.UserInputType.Keyboard),
        Tackle = makeKeyInput(Enum.KeyCode.E, Enum.UserInputType.Keyboard),
        Dribble = makeKeyInput(Enum.KeyCode.Space, Enum.UserInputType.Keyboard),
    }
    return fallbacks[actionName] or makeKeyInput(Enum.KeyCode.Unknown, Enum.UserInputType.MouseButton1)
end

local GUN_RETICLE_ITEMS = {
    [ItemIds.Flintlock] = true,
    [ItemIds.FreezeGun] = true,
    [ItemIds.Bazooka] = true,
    [ItemIds.Shotgun] = true,
}

local function computeAimLookAt(worldPos, useHighReticle)
    local cam = workspace.CurrentCamera
    local _, hrp = getLocalCharacter()
    if not cam or not hrp then
        return nil
    end
    local delta = worldPos - hrp.Position
    if delta.Magnitude < 0.5 then
        return nil
    end
    local camOrigin = hrp.Position + Vector3.new(0, 4.5, 0) - delta.Unit * 9
    local cf = CFrame.lookAt(camOrigin, worldPos)
    if useHighReticle then
        -- Non-gun items raycast at screen Y=0.4 (0.1 above center); pitch slightly down so Y=0.4 hits worldPos
        local pitchOffset = math.rad(cam.FieldOfView * 0.1)
        cf = cf * CFrame.Angles(-pitchOffset, 0, 0)
    end
    return cf
end

local function pointCameraAt(worldPos, useHighReticle)
    local cam = workspace.CurrentCamera
    if not cam or not worldPos then
        return
    end
    local cf = computeAimLookAt(worldPos, useHighReticle)
    if cf then
        cam.CFrame = cf
    end
end

local RENDER_AIM_NAME = "IllegalSoccerGiftsplosionAim"
bindRender(RENDER_AIM_NAME, Enum.RenderPriority.Camera.Value + 50, function()
    if Session.Unloaded or not Settings.AutoUGC then
        return
    end
    if os.clock() > (RuntimeState.AimLockUntil or 0) then
        return
    end
    pcall(function()
        local target = RuntimeState.AimLockTarget
        if typeof(target) == "Instance" and target.Parent then
            local vel = target:IsA("BasePart") and target.AssemblyLinearVelocity or Vector3.zero
            local pos = target.Position + Vector3.new(0, RuntimeState.AimLockOffsetY or 1.3, 0) + vel * 0.06
            pointCameraAt(pos, RuntimeState.AimLockUseHighReticle)
        elseif typeof(target) == "Vector3" then
            pointCameraAt(target, RuntimeState.AimLockUseHighReticle)
        end
    end)
end)

local function triggerActionTap(actionName, holdDuration)
    local inp = resolveActionInput(actionName)
    if actionName == "Kick" and ClientModules.Shoot then
        callGameSafe(ClientModules.Shoot.HandleInputBegan, inp, false)
        task.wait(holdDuration or 0.18)
        callGameSafe(ClientModules.Shoot.HandleInputEnded, inp, false)
    elseif (actionName == "Pass" or actionName == "Lob") and ClientModules.Pass then
        callGameSafe(ClientModules.Pass.HandleInputBegan, inp, false)
        task.wait(holdDuration or 0.14)
        callGameSafe(ClientModules.Pass.HandleInputEnded, inp, false)
    elseif actionName == "Tackle" and ClientModules.SlideTackleInput then
        callGameSafe(ClientModules.SlideTackleInput.HandleInputBegan, inp, false)
    elseif actionName == "Dribble" and ClientModules.Dodge then
        callGameSafe(ClientModules.Dodge.HandleInputBegan, inp, false)
    elseif actionName == "Request" and ClientModules.CallForPass then
        callGameSafe(ClientModules.CallForPass.HandleInputBegan, inp, false)
    elseif actionName == "Request" and Remotes.BallCallForPass then
        pcall(function() Remotes.BallCallForPass:FireServer() end)
    end
end

-- Item Equip & Fire Helpers
local function isSlotRevealing(slotIndex)
    if ClientModules.ItemsUI and ClientModules.ItemsUI.IsSlotRevealing then
        local ok, res = callGameSafe(ClientModules.ItemsUI.IsSlotRevealing, slotIndex)
        if ok then
            return res == true
        end
    end
    return false
end

local function isSlotPickable(slotIndex)
    if ClientModules.ItemsUI and ClientModules.ItemsUI.IsSlotPickable then
        local ok, res = callGameSafe(ClientModules.ItemsUI.IsSlotPickable, slotIndex)
        if ok then
            return res == true
        end
    end
    return false
end

local function equipSlot(slotIndex)
    local now = os.clock()
    if now - RuntimeState.LastSlotEquipAt < 0.25 then
        return false
    end
    RuntimeState.LastSlotEquipAt = now

    if isSlotPickable(slotIndex) and ClientModules.ItemsUI and ClientModules.ItemsUI.PressSlotPicker then
        callGameSafe(ClientModules.ItemsUI.PressSlotPicker, slotIndex)
        return true
    end

    if Remotes.ItemsRequest and GameModules.ItemCommands then
        local aid = nextActionId()
        pcall(function()
            Remotes.ItemsRequest:FireServer(GameModules.ItemCommands.UseSlot(slotIndex, aid))
        end)
        return true
    end
    return false
end

local function activateEquippedItem(targetPos, targetRoot, aimY, itemId)
    local now = os.clock()
    if now - RuntimeState.LastItemUseAt < 0.25 then
        return false
    end
    RuntimeState.LastItemUseAt = now

    local useHighReticle = itemId ~= nil and not GUN_RETICLE_ITEMS[itemId]
    if targetRoot then
        RuntimeState.AimLockTarget = targetRoot
        RuntimeState.AimLockOffsetY = aimY or 1.3
        RuntimeState.AimLockUseHighReticle = useHighReticle
        RuntimeState.AimLockUntil = os.clock() + 0.9
        local pos = targetRoot.Position + Vector3.new(0, aimY or 1.3, 0) + targetRoot.AssemblyLinearVelocity * 0.06
        pointCameraAt(pos, useHighReticle)
    elseif targetPos then
        RuntimeState.AimLockTarget = targetPos
        RuntimeState.AimLockOffsetY = 0
        RuntimeState.AimLockUseHighReticle = useHighReticle
        RuntimeState.AimLockUntil = os.clock() + 0.6
        pointCameraAt(targetPos, useHighReticle)
    end

    if ClientModules.ItemUseState and ClientModules.ItemUseState.ActivateEquipped then
        local ok, fired = callGameSafe(ClientModules.ItemUseState.ActivateEquipped)
        if ok and fired then
            return true
        end
    end

    -- Fallback: construct FireEquipped directly via Reticle + ItemCommands
    local eq = RuntimeState.Items and RuntimeState.Items.EquippedItem
    if eq and eq.ItemId and ClientModules.Reticle and GameModules.ItemCommands and Remotes.ItemsRequest then
        local okRay, aimRay = callGameSafe(function()
            local q = ClientModules.Reticle.BuildAimHitQuery()
            return ClientModules.Reticle.GetCameraAimRay(q)
        end)
        if okRay and aimRay then
            local aid = nextActionId()
            pcall(function()
                Remotes.ItemsRequest:FireServer(GameModules.ItemCommands.FireEquipped(
                    aimRay,
                    workspace:GetServerTimeNow(),
                    aid,
                    eq.ItemId,
                    eq.EquipActionId,
                    false,
                    false
                ))
            end)
            return true
        end
    end
    return false
end

-- Actor & Team Helpers
local function getMyMatchTeam()
    if RuntimeState.Match and RuntimeState.Match.LocalTeamName then
        return RuntimeState.Match.LocalTeamName
    end
    local teams = RuntimeState.Match and RuntimeState.Match.PlayerTeams
    if teams then
        return teams[tostring(LocalPlayer.UserId)]
    end
    return nil
end

local function isActorInvulnerable(charModel)
    if not charModel then
        return false
    end
    local untilT = charModel:GetAttribute("ItemInvulnerableUntil")
    if type(untilT) == "number" and workspace:GetServerTimeNow() < untilT then
        return true
    end
    if charModel:GetAttribute("Ragdolled") == true then
        return true
    end
    return false
end

local function hasLineOfSight(origin, targetPos, ignoreList)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.RespectCanCollide = true
    local excludes = {}
    if ignoreList then
        for _, inst in ipairs(ignoreList) do
            if inst then table.insert(excludes, inst) end
        end
    end
    local charsFolder = workspace:FindFirstChild("Characters")
    if charsFolder then table.insert(excludes, charsFolder) end
    local misc = workspace:FindFirstChild("Misc")
    if misc then
        local vis = misc:FindFirstChild("Visuals")
        local deb = misc:FindFirstChild("Debris")
        if vis then table.insert(excludes, vis) end
        if deb then table.insert(excludes, deb) end
    end
    params.FilterDescendantsInstances = excludes
    local res = workspace:Raycast(origin, targetPos - origin, params)
    return res == nil
end

local function getMatchEnemies()
    local myTeam = getMyMatchTeam()
    if not myTeam then
        return {}
    end
    local _, myHrp = getLocalCharacter()
    if not myHrp then
        return {}
    end

    local enemies = {}
    local playerTeams = (RuntimeState.Match and RuntimeState.Match.PlayerTeams) or {}

    local function considerActor(actorObj, isBot)
        local uid = GameModules.Actors and GameModules.Actors.GetUserId(actorObj)
        local char = GameModules.Actors and GameModules.Actors.GetCharacter(actorObj)
        if not uid and typeof(actorObj) == "Instance" and actorObj:IsA("Player") then
            uid = actorObj.UserId
            char = actorObj.Character
        end
        if not uid or uid == LocalPlayer.UserId or not char or not char.Parent then
            return
        end
        local team = playerTeams[tostring(uid)]
        if not team and ClientModules.ActorTeams and ClientModules.ActorTeams.GetActorTeamName then
            local ok, t = callGameSafe(ClientModules.ActorTeams.GetActorTeamName, actorObj)
            if ok then team = t end
        end
        if not team or team == myTeam then
            return
        end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hum or hum.Health <= 0 or not hrp then
            return
        end
        if isActorInvulnerable(char) then
            return
        end
        local dist = (hrp.Position - myHrp.Position).Magnitude
        local los = hasLineOfSight(myHrp.Position + Vector3.new(0, 2, 0), hrp.Position + Vector3.new(0, 1.5, 0), { LocalPlayer.Character, char })
        table.insert(enemies, {
            Actor = actorObj,
            UserId = uid,
            Character = char,
            Root = hrp,
            Velocity = hrp.AssemblyLinearVelocity,
            Distance = dist,
            HasLOS = los,
            IsBot = isBot,
        })
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            considerActor(plr, false)
        end
    end

    if GameModules.Actors and GameModules.Actors.GetNpcsFolder then
        local npcs = GameModules.Actors.GetNpcsFolder()
        if npcs then
            for _, npc in ipairs(npcs:GetChildren()) do
                if npc:IsA("Model") and not npc.Name:find("^Practice") then
                    considerActor(npc, true)
                end
            end
        end
    end

    table.sort(enemies, function(a, b)
        -- Prefer real players & clear LOS, then nearest distance
        if a.IsBot ~= b.IsBot then
            return not a.IsBot
        end
        if a.HasLOS ~= b.HasLOS then
            return a.HasLOS
        end
        return a.Distance < b.Distance
    end)

    return enemies
end

local function getAvailableMatchItemBoxes()
    local _, myHrp = getLocalCharacter()
    if not myHrp then
        return {}
    end
    local now = os.clock()
    for b, untilT in pairs(RuntimeState.BlacklistedBoxes) do
        if not b or not b.Parent or now >= untilT then
            RuntimeState.BlacklistedBoxes[b] = nil
        end
    end
    local prefix = (GameModules.ItemBoxes and GameModules.ItemBoxes.PracticeBoxNamePrefix) or "PracticeItemBox"
    local boxes = {}

    for _, box in ipairs(CollectionService:GetTagged("GameplayItemBox")) do
        if box.Parent and string.sub(box.Name, 1, #prefix) ~= prefix then
            local blkUntil = RuntimeState.BlacklistedBoxes[box]
            if not blkUntil or now >= blkUntil then
                local hitbox = box:FindFirstChild("Hitbox")
                if hitbox and hitbox:IsA("BasePart") and hitbox.CanTouch then
                    local dist = (hitbox.Position - myHrp.Position).Magnitude
                    if dist < 600 then
                        table.insert(boxes, {
                            Model = box,
                            Hitbox = hitbox,
                            Position = hitbox.Position,
                            Distance = dist,
                        })
                    end
                end
            end
        end
    end

    table.sort(boxes, function(a, b)
        return a.Distance < b.Distance
    end)

    return boxes
end

-- Phase 1: Tutorial Automation (only runs if TutorialSession.IsActive())
local function runTutorialStep()
    local ts = ClientModules.TutorialSession
    if not ts or not ts.IsActive() then
        return false
    end

    RuntimeState.Phase = "Tutorial"
    if ts.IsCompleted() or ts.IsPlayReady() then
        RuntimeState.Detail = "Completing tutorial & entering lobby..."
        RuntimeState.LastAction = "RequestEnterMatch"
        stopMovement()
        callGameSafe(ts.RequestEnterMatch)
        task.wait(1.0)
        return true
    end

    local stepIdx = ts.GetStepIndex()
    local stepInfo = GameModules.TutorialSettings and GameModules.TutorialSettings.Steps and GameModules.TutorialSettings.Steps[stepIdx]
    local stepName = stepInfo and stepInfo.Name or ("Step " .. tostring(stepIdx))
    RuntimeState.Detail = "Tutorial: " .. stepName

    local state = ts.GetPromptState() or {}
    local ballId = state.BallId
    local ballPos = nil
    if ballId and ClientModules.BallRenderer and ClientModules.BallRenderer.GetPositionById then
        local okPos, bp = callGameSafe(ClientModules.BallRenderer.GetPositionById, ballId)
        if okPos then ballPos = bp end
    end
    local ownedId = nil
    if ballId and ClientModules.BallRenderer and ClientModules.BallRenderer.GetOrCreateRenderer then
        local ok, r = callGameSafe(ClientModules.BallRenderer.GetOrCreateRenderer, ballId)
        if ok and r and r.GetOwnedUserId then
            local okOwn, oid = callGameSafe(r.GetOwnedUserId)
            if okOwn then ownedId = oid end
        end
    end
    local hasBall = ownedId == LocalPlayer.UserId

    local char, hrp = getLocalCharacter()
    if not char or not hrp then
        return true
    end

    local arenaFolder = workspace:FindFirstChild("TutorialArenas")
    local arena = state.ArenaName and arenaFolder and arenaFolder:FindFirstChild(state.ArenaName)
    local marks = arena and arena:FindFirstChild("Marks")
    local goalPart = ts.GetGoalPart and ts.GetGoalPart()

    local function findBotByUserIds(idList)
        if not idList or not GameModules.Actors then return nil end
        local npcs = GameModules.Actors.GetNpcsFolder()
        if not npcs then return nil end
        for _, npc in ipairs(npcs:GetChildren()) do
            local uid = npc:GetAttribute("UserId")
            if uid and table.find(idList, uid) then
                return npc:FindFirstChild("HumanoidRootPart")
            end
        end
        return nil
    end

    if stepName == "TakeBall" then
        if ballPos then
            setMoveTarget(ballPos, false)
        end
    elseif stepName == "KickBall" then
        if not hasBall and ballPos then
            setMoveTarget(ballPos, false)
        else
            stopMovement()
            if goalPart then pointCameraAt(goalPart.Position) end
            triggerActionTap("Kick", 0.2)
        end
    elseif stepName == "PassToTeammate" then
        if not hasBall and ballPos then
            setMoveTarget(ballPos, false)
        else
            stopMovement()
            local mateRoot = findBotByUserIds(state.TeammateUserIds)
            if mateRoot then pointCameraAt(mateRoot.Position + Vector3.new(0, 1.5, 0)) end
            triggerActionTap("Pass", 0.15)
        end
    elseif stepName == "RequestBall" then
        stopMovement()
        triggerActionTap("Request", 0.05)
        task.wait(0.35)
    elseif stepName == "Lob" then
        if not hasBall and ballPos then
            setMoveTarget(ballPos, false)
        else
            stopMovement()
            local mateRoot = findBotByUserIds(state.TeammateUserIds)
            if mateRoot then pointCameraAt(mateRoot.Position + Vector3.new(0, 3, 0)) end
            triggerActionTap("Lob", 0.18)
        end
    elseif stepName == "KickThief" or stepName == "TackleCarrier" then
        local rivalRoot = findBotByUserIds(state.RivalUserIds)
        if rivalRoot then
            local dist = (rivalRoot.Position - hrp.Position).Magnitude
            if stepName == "KickThief" then
                if dist > 6 then
                    setMoveTarget(rivalRoot.Position, true)
                else
                    stopMovement()
                    pointCameraAt(rivalRoot.Position + Vector3.new(0, 1.5, 0))
                    triggerActionTap("Kick", 0.55)
                end
            else
                if dist > 16 then
                    setMoveTarget(rivalRoot.Position, true)
                elseif dist < 5 then
                    local diff = hrp.Position - rivalRoot.Position
                    local away = diff.Magnitude > 0.05 and diff.Unit or Vector3.new(1, 0, 0)
                    setMoveTarget(hrp.Position + away * 10, false)
                else
                    stopMovement()
                    pointCameraAt(rivalRoot.Position + Vector3.new(0, 1.0, 0))
                    triggerActionTap("Tackle", 0.1)
                end
            end
        elseif ballPos then
            setMoveTarget(ballPos, true)
        end
    elseif stepName == "DodgeKicker" then
        if not hasBall and ballPos then
            setMoveTarget(ballPos, true)
        else
            local rivalRoot = findBotByUserIds(state.RivalUserIds)
            if rivalRoot and (rivalRoot.Position - hrp.Position).Magnitude < 18 then
                triggerActionTap("Dribble", 0.05)
                task.wait(0.25)
            elseif rivalRoot then
                setMoveTarget(rivalRoot.Position, false)
            end
        end
    elseif stepName == "CollectBox" then
        local suffix = state.ArenaName and string.match(state.ArenaName, "%d+$")
        local box = arena and suffix and arena:FindFirstChild("TutorialItemBox" .. suffix)
        if not box and marks and marks:FindFirstChild("Box") then
            setMoveTarget(marks.Box.Position, true)
        elseif box then
            local hb = box:FindFirstChild("Hitbox") or box:FindFirstChildWhichIsA("BasePart")
            if hb then setMoveTarget(hb.Position, true) end
        end
    elseif stepName == "EquipFlintlock" then
        stopMovement()
        equipSlot(1)
        task.wait(0.3)
    elseif stepName == "ShootDefender" then
        stopMovement()
        local eq = RuntimeState.Items and RuntimeState.Items.EquippedItem
        if not eq or eq.ItemId ~= ItemIds.Flintlock then
            equipSlot(1)
            task.wait(0.25)
        end
        local rivalRoot = findBotByUserIds(state.RivalUserIds)
        if rivalRoot then
            activateEquippedItem(rivalRoot.Position + Vector3.new(0, 1.5, 0), rivalRoot, 1.5, ItemIds.Flintlock)
            task.wait(0.8)
        end
    elseif stepName == "FinalGoal" then
        if not hasBall and ballPos then
            setMoveTarget(ballPos, true)
        elseif goalPart then
            local distToGoal = (goalPart.Position - hrp.Position).Magnitude
            if distToGoal > 35 then
                setMoveTarget(goalPart.Position, true)
            else
                stopMovement()
                pointCameraAt(goalPart.Position)
                triggerActionTap("Kick", 0.45)
            end
        end
    end
    return true
end

-- Phase 2: Starter Rolls & Lobby Join Match
local function handleStarterRolls()
    local rsMod = ClientModules.RollsState
    if not rsMod or not rsMod.GetLatest or not rsMod.SendRequest then
        return false
    end
    local ok, st = callGameSafe(rsMod.GetLatest)
    if not ok or type(st) ~= "table" then
        return false
    end
    local now = os.clock()
    if st.PendingRoll then
        if now - RuntimeState.LastRollRequestAt >= 0.75 then
            RuntimeState.LastRollRequestAt = now
            RuntimeState.Phase = "Starter Rolls"
            if st.PendingRoll.Kind == "Starter" then
                RuntimeState.Detail = "Confirming starter item: " .. tostring(st.PendingRoll.ItemId or "")
                RuntimeState.LastAction = "Confirm Starter Roll"
                callGameSafe(rsMod.SendRequest, { Kind = "Confirm" })
                task.delay(0.4, function()
                    if not Session.Unloaded and Remotes.MatchAction then
                        pcall(function() Remotes.MatchAction:FireServer("RequestState") end)
                    end
                end)
            else
                RuntimeState.Detail = "Clearing pending roll blocker..."
                RuntimeState.LastAction = "Discard Pending Roll"
                callGameSafe(rsMod.SendRequest, { Kind = "Discard" })
            end
        end
        return true
    end
    if st.JoinBlockReason == "NoItems" or (#(st.OwnedItemIds or {}) < 3 and (st.FreeRollsRemaining or 0) > 0) then
        if now - RuntimeState.LastRollRequestAt >= 0.75 then
            RuntimeState.LastRollRequestAt = now
            RuntimeState.Phase = "Starter Rolls"
            RuntimeState.Detail = string.format("Rolling starter items (%d/3 owned)", #(st.OwnedItemIds or {}))
            RuntimeState.LastAction = "Roll Starter Item"
            callGameSafe(rsMod.SendRequest, { Kind = "Roll", Payment = "Starter" })
        end
        return true
    end
    return false
end

local function tryJoinMatch()
    if handleStarterRolls() then
        stopMovement()
        return
    end
    if not Settings.AutoJoinMatch then
        RuntimeState.Phase = "Lobby (Waiting)"
        RuntimeState.Detail = "Auto Join disabled"
        stopMovement()
        return
    end

    local ms = RuntimeState.Match or {}
    if ms.IsIntermission then
        RuntimeState.Phase = "Lobby"
        RuntimeState.Detail = "Waiting for intermission to end..."
        stopMovement()
        return
    end

    local targetTeam = nil
    if Settings.PreferredTeam == "Team1" and ms.CanNewTeam1 then
        targetTeam = "Team1"
    elseif Settings.PreferredTeam == "Team2" and ms.CanNewTeam2 then
        targetTeam = "Team2"
    elseif Settings.PreferredTeam == "Auto" then
        if ms.CanNewTeam1 then
            targetTeam = "Team1"
        elseif ms.CanNewTeam2 then
            targetTeam = "Team2"
        end
    end

    if targetTeam and Remotes.MatchAction then
        local now = os.clock()
        if now - RuntimeState.LastMatchJoinRequestAt >= 3.2 then
            RuntimeState.LastMatchJoinRequestAt = now
            RuntimeState.Phase = "Joining Match"
            RuntimeState.Detail = "Joining " .. targetTeam .. " (NEW)"
            RuntimeState.LastAction = "Join " .. targetTeam
            stopMovement()
            local modeName = (GameModules.MatchSettings and GameModules.MatchSettings.Constants and GameModules.MatchSettings.Constants.NewModeName) or "NEW"
            pcall(function()
                Remotes.MatchAction:FireServer(modeName, targetTeam)
            end)
        end
        return
    end

    -- Fallback: walk onto TeamJoinPlatform if remote state says blocked or stale
    RuntimeState.Phase = "Lobby"
    if Settings.PreferredTeam == "Team1" and not ms.CanNewTeam1 and ms.CanNewTeam2 then
        RuntimeState.Detail = "Team1 full/blocked (switch to Auto or Team2)"
    elseif Settings.PreferredTeam == "Team2" and not ms.CanNewTeam2 and ms.CanNewTeam1 then
        RuntimeState.Detail = "Team2 full/blocked (switch to Auto or Team1)"
    else
        RuntimeState.Detail = "Waiting for open team slot..."
    end
    if Remotes.MatchAction and (os.clock() - RuntimeState.LastMatchJoinRequestAt >= 4) then
        RuntimeState.LastMatchJoinRequestAt = os.clock()
        pcall(function() Remotes.MatchAction:FireServer("RequestState") end)
    end
end

local function isMatchPlayPaused()
    if ClientModules.GoalReplay and ClientModules.GoalReplay.IsActive then
        local ok, active = callGameSafe(ClientModules.GoalReplay.IsActive)
        if ok and active then
            return true
        end
    end
    if ClientModules.KickoffFreeze and ClientModules.KickoffFreeze.IsFrozen then
        local ok, frozen = callGameSafe(ClientModules.KickoffFreeze.IsFrozen)
        if ok and frozen then
            return true
        end
    end
    return false
end

-- Phase 3: Match Item Hit Farming
local function handleHeldItems(enemies)
    local itemsState = RuntimeState.Items or {}
    local slots = itemsState.Slots or {}
    local eq = itemsState.EquippedItem

    -- Check if currently equipped item is ready
    if eq and eq.ItemId and not eq.IsFired then
        local id = eq.ItemId
        if UTILITY_ITEMS[id] then
            local attemptKey = tostring(eq.EquipActionId or id)
            local attempts = (RuntimeState.ItemAttempts[attemptKey] or 0) + 1
            RuntimeState.ItemAttempts[attemptKey] = attempts
            local slotIdx = eq.SlotIndex or 1

            if id == ItemIds.GrapplingHook then
                local ownsBall = ClientModules.BallRenderer and ClientModules.BallRenderer.GetOwnedUserId and (function()
                    local ok, oid = callGameSafe(ClientModules.BallRenderer.GetOwnedUserId)
                    return ok and oid == LocalPlayer.UserId
                end)()
                if ownsBall then
                    if attempts >= 2 then
                        if ClientModules.ItemUseState and ClientModules.ItemUseState.RequestUnequip then
                            callGameSafe(ClientModules.ItemUseState.RequestUnequip)
                        end
                        RuntimeState.SkippedSlots[slotIdx] = os.clock() + 3
                        RuntimeState.ItemAttempts[attemptKey] = nil
                        return false
                    end
                    triggerActionTap("Kick", 0.15)
                    return true
                end
            end

            if attempts > 3 then
                RuntimeState.LastAction = "Unequip stuck item: " .. tostring(id)
                if ClientModules.ItemUseState and ClientModules.ItemUseState.RequestUnequip then
                    callGameSafe(ClientModules.ItemUseState.RequestUnequip)
                end
                RuntimeState.SkippedSlots[slotIdx] = os.clock() + 3
                RuntimeState.ItemAttempts[attemptKey] = nil
                return false
            end

            RuntimeState.LastAction = "Clear utility item: " .. tostring(id)
            stopMovement()
            local aimPos = nil
            if id == ItemIds.Barricades then
                local _, hrp = getLocalCharacter()
                if hrp then
                    local yaw = RuntimeState.BarricadeYawStep * math.rad(75)
                    RuntimeState.BarricadeYawStep = (RuntimeState.BarricadeYawStep + 1) % 6
                    local dir = Vector3.new(math.cos(yaw), -0.1, math.sin(yaw))
                    aimPos = hrp.Position + dir * 20
                end
            end
            activateEquippedItem(aimPos, nil, 0, id)
            if id == ItemIds.GoKart then
                task.wait(0.35)
                local exited = false
                if ClientModules.LocalKartDriving and ClientModules.LocalKartDriving.IsRiding then
                    local okRide, riding = callGameSafe(ClientModules.LocalKartDriving.IsRiding)
                    if okRide and riding and ClientModules.LocalKartDriving.LeaveForItem then
                        exited = callGameSafe(ClientModules.LocalKartDriving.LeaveForItem)
                    end
                end
                if not exited and Remotes.ItemsRequest and GameModules.ItemCommands then
                    local _, hrp = getLocalCharacter()
                    if hrp then
                        pcall(function()
                            Remotes.ItemsRequest:FireServer(GameModules.ItemCommands.ExitKart(hrp.CFrame, workspace:GetServerTimeNow()))
                        end)
                    end
                end
            end
            return true
        end

        local offCfg = OFFENSIVE_ITEMS[id]
        if offCfg then
            local target = enemies[1]
            if not target then
                return false
            end
            local _, myHrp = getLocalCharacter()
            if not myHrp then
                return true
            end
            if target.Distance <= offCfg.Range and (offCfg.Style ~= "Ranged" or target.HasLOS or target.Distance <= 18) then
                if id == ItemIds.OilSpill then
                    setMoveTarget(target.Root.Position, true)
                else
                    stopMovement()
                end
                local aimPos = target.Root.Position + Vector3.new(0, offCfg.AimY, 0) + target.Velocity * 0.06
                RuntimeState.Phase = "Attacking Enemy"
                RuntimeState.Detail = string.format("Using %s on %s (%.0f studs)", tostring(id), target.Character.Name, target.Distance)
                RuntimeState.LastAction = "Fire " .. tostring(id)
                local fired = activateEquippedItem(aimPos, target.Root, offCfg.AimY, id)
                if fired and offCfg.MultiShotWait then
                    task.wait(offCfg.MultiShotWait)
                end
                return true
            else
                RuntimeState.Phase = "Approaching Target"
                RuntimeState.Detail = string.format("Closing in for %s (%.0f studs)", tostring(id), target.Distance)
                setMoveTarget(target.Root.Position, true)
                return true
            end
        end
    end

    -- Inspect Slots 1 and 2
    local offensiveSlot = nil
    local utilitySlot = nil
    local now = os.clock()
    for idx = 1, 2 do
        local skipUntil = RuntimeState.SkippedSlots[idx]
        if not skipUntil or now >= skipUntil then
            RuntimeState.SkippedSlots[idx] = nil
            local s = slots[idx]
            if s and s.ItemId and not s.IsReturning and not isSlotRevealing(idx) then
                if OFFENSIVE_ITEMS[s.ItemId] then
                    offensiveSlot = offensiveSlot or idx
                elseif UTILITY_ITEMS[s.ItemId] then
                    utilitySlot = utilitySlot or idx
                end
            elseif isSlotPickable(idx) then
                equipSlot(idx)
                return true
            end
        end
    end

    if offensiveSlot and #enemies > 0 then
        local target = enemies[1]
        local itemId = slots[offensiveSlot].ItemId
        local offCfg = OFFENSIVE_ITEMS[itemId]
        if target.Distance <= offCfg.Range and (offCfg.Style ~= "Ranged" or target.HasLOS or target.Distance <= 18) then
            RuntimeState.LastAction = "Equip " .. tostring(itemId)
            RuntimeState.AimLockTarget = target.Root
            RuntimeState.AimLockOffsetY = offCfg.AimY
            RuntimeState.AimLockUseHighReticle = not GUN_RETICLE_ITEMS[itemId]
            RuntimeState.AimLockUntil = os.clock() + 1.0
            equipSlot(offensiveSlot)
            task.wait(0.12)
        else
            RuntimeState.Phase = "Approaching Target"
            RuntimeState.Detail = string.format("Chasing %s for %s (%.0f studs)", target.Character.Name, tostring(itemId), target.Distance)
            setMoveTarget(target.Root.Position, true)
        end
        return true
    end

    -- Clear utility items if no offensive item is ready, or if both slots are occupied
    local filledSlots = 0
    for idx = 1, 2 do
        if slots[idx] and slots[idx].ItemId then
            filledSlots = filledSlots + 1
        end
    end
    if utilitySlot and (filledSlots >= 2 or not offensiveSlot) then
        RuntimeState.LastAction = "Equip utility slot " .. tostring(utilitySlot)
        equipSlot(utilitySlot)
        task.wait(0.12)
        return true
    end

    return false
end

local lastBoxRef = nil
local lastBoxDist = math.huge
local lastBoxProgressAt = os.clock()

local function runMatchFarmStep()
    if isMatchPlayPaused() then
        stopMovement()
        RuntimeState.AimLockUntil = 0
        lastBoxProgressAt = os.clock()
        RuntimeState.Phase = "Match Paused"
        RuntimeState.Detail = "Paused during kickoff/goal replay..."
        return
    end
    local enemies = getMatchEnemies()
    if handleHeldItems(enemies) then
        return
    end

    local boxes = getAvailableMatchItemBoxes()
    if #boxes > 0 then
        local best = boxes[1]
        local now = os.clock()
        if best.Model ~= lastBoxRef then
            lastBoxRef = best.Model
            lastBoxDist = best.Distance
            lastBoxProgressAt = now
        elseif best.Distance < lastBoxDist - 1.5 then
            lastBoxDist = best.Distance
            lastBoxProgressAt = now
        elseif now - lastBoxProgressAt > 4.0 then
            -- Stuck reaching this box: jump once, or blacklist briefly
            if now - lastBoxProgressAt < 4.8 then
                jumpOnce()
            else
                RuntimeState.BlacklistedBoxes[best.Model] = now + 8
                lastBoxRef = nil
                return
            end
        end

        RuntimeState.Phase = "Collecting ItemBox"
        RuntimeState.Detail = string.format("Moving to ItemBox (%.0f studs)", best.Distance)
        RuntimeState.LastAction = "Collect ItemBox"
        setMoveTarget(best.Position, true)
        return
    end

    -- Wait near midfield center so average distance to all ItemBox spawns is minimal
    local _, myHrp = getLocalCharacter()
    local mapCenterObj = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Data") and workspace.Map.Data:FindFirstChild("Center")
    local centerPos = mapCenterObj and (mapCenterObj:IsA("BasePart") and mapCenterObj.Position or mapCenterObj:GetPivot().Position)
    if not centerPos then
        centerPos = ClientModules.BallRenderer and ClientModules.BallRenderer.GetPosition and ClientModules.BallRenderer.GetPosition()
    end
    if centerPos and myHrp then
        local d = (Vector3.new(centerPos.X - myHrp.Position.X, 0, centerPos.Z - myHrp.Position.Z)).Magnitude
        RuntimeState.Phase = "Waiting for ItemBox"
        if d > 14 then
            RuntimeState.Detail = string.format("Moving to midfield (%.0f studs)", d)
            setMoveTarget(centerPos, d > 35)
        else
            stopMovement()
            RuntimeState.Detail = "Holding midfield for next ItemBox spawn..."
        end
    else
        stopMovement()
        RuntimeState.Phase = "Waiting for ItemBox"
        RuntimeState.Detail = "Waiting for item boxes to spawn..."
    end
end

-- Phase 3B: Post-5-Hits Match Completion Assist
local function getEnemyGoalPosition()
    local mapData = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Data")
    if not mapData then
        return nil
    end
    local myTeam = getMyMatchTeam()
    local enemyTeamFolder = (myTeam == "Team1") and mapData:FindFirstChild("Team2") or mapData:FindFirstChild("Team1")
    local goalObj = enemyTeamFolder and enemyTeamFolder:FindFirstChild("Goal", true)
    if not goalObj then
        return nil
    end
    return goalObj:IsA("BasePart") and goalObj.Position or goalObj:GetPivot().Position
end

local function runPostHitMatchStep()
    if isMatchPlayPaused() then
        stopMovement()
        RuntimeState.AimLockUntil = 0
        RuntimeState.Phase = "Completing Match"
        RuntimeState.Detail = "Paused during kickoff/goal replay..."
        return
    end
    if Settings.AutoHelpScore then
        local ballPos = ClientModules.BallRenderer and ClientModules.BallRenderer.GetPosition and ClientModules.BallRenderer.GetPosition()
        local _, hrp = getLocalCharacter()
        if ballPos and hrp then
            local dist = (ballPos - hrp.Position).Magnitude
            RuntimeState.Phase = "Completing Match"
            RuntimeState.Detail = string.format("5/5 hits done! Staying active until match ends (ball %.0fm)", dist)
            setMoveTarget(ballPos, dist > 20)
            if dist < 8 then
                local enemyGoalPos = getEnemyGoalPosition()
                if enemyGoalPos then
                    pointCameraAt(enemyGoalPos, false)
                end
                triggerActionTap("Kick", 0.35)
            end
            return
        end
    end
    stopMovement()
    RuntimeState.Phase = "Completing Match"
    RuntimeState.Detail = "5/5 hits done! Waiting for match completion..."
end

-- Phase 4: Lobby Gift Delivery
local lastGiftTarget = nil
local lastGiftDist = math.huge
local lastGiftProgressAt = os.clock()

local function runGiftDeliveryStep()
    local wg = RuntimeState.WinterGift
    local eligible = wg.EligibleRecipientIds
    local char, hrp = getLocalCharacter()
    if not char or not hrp then
        return
    end

    local isLobbyReady = ClientModules.WinterGiftCarry and ClientModules.WinterGiftCarry.IsLobbyReady and ClientModules.WinterGiftCarry.IsLobbyReady()
    if not isLobbyReady then
        RuntimeState.Phase = "Returning to Lobby"
        RuntimeState.Detail = "Waiting for lobby character state..."
        return
    end

    if type(eligible) ~= "table" then
        stopMovement()
        RuntimeState.Phase = "Waiting for Recipient"
        RuntimeState.Detail = "Polling eligible recipients in lobby..."
        if Remotes.WinterGiftRequest then
            pcall(function() Remotes.WinterGiftRequest:FireServer() end)
        end
        return
    end

    local now = os.clock()
    for uid, untilT in pairs(RuntimeState.BlacklistedRecipients) do
        if now >= untilT then
            RuntimeState.BlacklistedRecipients[uid] = nil
        end
    end

    local bestPlayer, bestRoot, bestDist = nil, nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        local blkUntil = RuntimeState.BlacklistedRecipients[plr.UserId]
        if plr ~= LocalPlayer and table.find(eligible, plr.UserId) ~= nil and (not blkUntil or now >= blkUntil) then
            local pChar = plr.Character
            local pRoot = pChar and pChar:FindFirstChild("HumanoidRootPart")
            local pHum = pChar and pChar:FindFirstChildOfClass("Humanoid")
            local inLobby = not GameModules.CharacterMotion or GameModules.CharacterMotion.GetContext(pChar) == GameModules.CharacterMotion.Contexts.Lobby
            local hidden = ClientModules.LobbyVisibility and ClientModules.LobbyVisibility.IsCharacterHidden and (function()
                local ok, h = callGameSafe(ClientModules.LobbyVisibility.IsCharacterHidden, pChar)
                return ok and h == true
            end)() or false
            if pRoot and pHum and pHum.Health > 0 and inLobby and not hidden then
                local d = (pRoot.Position - hrp.Position).Magnitude
                if d < bestDist then
                    bestDist = d
                    bestPlayer = plr
                    bestRoot = pRoot
                end
            end
        end
    end

    if not bestPlayer or not bestRoot then
        stopMovement()
        lastGiftTarget = nil
        RuntimeState.Phase = "Waiting for Recipient"
        RuntimeState.Detail = "Waiting for an eligible player in the lobby..."
        if Remotes.WinterGiftRequest then
            pcall(function() Remotes.WinterGiftRequest:FireServer() end)
        end
        return
    end

    local giveDist = (GameModules.WinterGift and GameModules.WinterGift.GiveDistance) or 8
    if bestDist > math.min(5.0, giveDist - 2) then
        if bestPlayer.UserId ~= lastGiftTarget then
            lastGiftTarget = bestPlayer.UserId
            lastGiftDist = bestDist
            lastGiftProgressAt = now
        elseif bestDist < lastGiftDist - 1.2 then
            lastGiftDist = bestDist
            lastGiftProgressAt = now
        elseif now - lastGiftProgressAt > 5.5 then
            RuntimeState.BlacklistedRecipients[bestPlayer.UserId] = now + 6
            lastGiftTarget = nil
            stopMovement()
            return
        elseif now - lastGiftProgressAt > 3.0 then
            jumpOnce()
        end
        RuntimeState.Phase = "Delivering Gift"
        RuntimeState.Detail = string.format("Walking to %s (%.1f studs)", bestPlayer.Name, bestDist)
        setMoveTarget(bestRoot.Position, true)
    else
        stopMovement()
        lastGiftTarget = nil
        if now - RuntimeState.LastGiftFireAt >= 1.25 and Remotes.WinterGiftRequest then
            RuntimeState.LastGiftFireAt = now
            RuntimeState.Phase = "Sending Gift"
            RuntimeState.Detail = "Giving holiday gift to " .. bestPlayer.Name
            RuntimeState.LastAction = "Send Gift -> " .. bestPlayer.Name
            pcall(function()
                Remotes.WinterGiftRequest:FireServer(bestPlayer)
            end)
        end
    end
end

-- Master Automation Loop
Session.Runtime = RuntimeState

local function runMasterTick(lastStatePollRef)
    if Settings.AutoUGC then
        local now = os.clock()
        if now - lastStatePollRef.t >= 3.0 then
            lastStatePollRef.t = now
            if Remotes.WinterGiftRequest then
                pcall(function() Remotes.WinterGiftRequest:FireServer() end)
            end
            if Remotes.MatchAction then
                pcall(function() Remotes.MatchAction:FireServer("RequestState") end)
            end
        end

        local wg = RuntimeState.WinterGift
        if wg.Enabled == false then
            stopMovement()
            RuntimeState.Phase = "Event Inactive"
            RuntimeState.Detail = "WinterGift event is currently disabled on this server."
            Settings.AutoUGC = false
            saveSettings()
            return
        end
        if wg.Sent == true and not RuntimeState.HasBadge and (not lastStatePollRef.badgeAt or now - lastStatePollRef.badgeAt >= 3.0) then
            lastStatePollRef.badgeAt = now
            spawnManaged(function()
                refreshBadgeOwnership(true)
            end)
        end
        if RuntimeState.HasBadge or wg.BadgeAwarded == true or wg.Sent == true then
            stopMovement()
            RuntimeState.Phase = "Completed"
            RuntimeState.Detail = "Badge unlocked! Return to Giftsplosion Hub to equip Soccer Head UGC."
            Settings.AutoUGC = false
            saveSettings()
        elseif ClientModules.TutorialSession and ClientModules.TutorialSession.IsActive() then
            if Settings.AutoTutorial then
                runTutorialStep()
            else
                stopMovement()
                RuntimeState.Phase = "Tutorial"
                RuntimeState.Detail = "Complete tutorial or enable Auto Tutorial"
            end
        else
            local hitCount = wg.HitCount or 0
            local reqHits = wg.RequiredHits or 5
            local myTeam = getMyMatchTeam()
            local inMatch = myTeam ~= nil or (ClientModules.LobbyVisibility and ClientModules.LobbyVisibility.IsInMatch())

            if hitCount < reqHits then
                if not inMatch then
                    tryJoinMatch()
                elseif Settings.AutoFarmHits then
                    runMatchFarmStep()
                else
                    stopMovement()
                    RuntimeState.Phase = "In Match"
                    RuntimeState.Detail = "Auto Farm Item Hits disabled"
                end
            else
                if inMatch then
                    runPostHitMatchStep()
                elseif Settings.AutoDeliverGift then
                    runGiftDeliveryStep()
                else
                    stopMovement()
                    RuntimeState.Phase = "Lobby Ready"
                    RuntimeState.Detail = "5/5 hits complete! Enable Auto Deliver Gift."
                end
            end
        end
    else
        if RuntimeState.MoveActive then
            stopMovement()
        end
        if RuntimeState.HasBadge or RuntimeState.WinterGift.BadgeAwarded then
            RuntimeState.Phase = "Completed"
            RuntimeState.Detail = "Giftsplosion Badge Earned! Soccer Head UGC ready."
        else
            RuntimeState.Phase = "Idle"
            RuntimeState.Detail = "Toggle Auto UGC to start automation"
        end
    end
end

spawnManaged(function()
    local lastStatePollRef = { t = 0 }
    local lastWarnAt = 0
    while not Session.Unloaded do
        local ok, err = xpcall(function()
            runMasterTick(lastStatePollRef)
        end, debug.traceback)
        if not ok then
            RuntimeState.LastError = tostring(err)
            if os.clock() - lastWarnAt > 5 then
                lastWarnAt = os.clock()
                warn("[IllegalSoccerGiftsplosionHub] Loop error:", err)
            end
        end
        task.wait(0.18)
    end
end)

-- ============================================================================
-- NATIVE GAME-STYLE UI (Illegal Soccer Cream / Ink / RobotoCondensed / Corners)
-- ============================================================================
local Palette = {
    Cream = (GameModules.Colors and GameModules.Colors.Cream) or Color3.fromRGB(255, 249, 235),
    Oatmeal = (GameModules.Colors and GameModules.Colors.Oatmeal) or Color3.fromRGB(238, 233, 222),
    Ink = (GameModules.Colors and GameModules.Colors.Ink) or Color3.fromRGB(23, 21, 18),
    Gray = (GameModules.Colors and GameModules.Colors.Gray) or Color3.fromRGB(182, 179, 175),
    Divider = Color3.fromHex("D8CDBB"),
    WinterBlue = Color3.fromHex("168AFF"),
    WinterDark = Color3.fromHex("1265BB"),
    Red = (GameModules.Colors and GameModules.Colors.Red) or Color3.fromRGB(255, 48, 104),
    Green = Color3.fromRGB(34, 197, 94),
    Gold = (GameModules.Colors and GameModules.Colors.Gold) or Color3.fromRGB(243, 211, 49),
}

local FONT_BOLD = Font.new("rbxasset://fonts/families/RobotoCondensed.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
local FONT_REG = Font.new("rbxasset://fonts/families/RobotoCondensed.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
local DOTS_TEXTURE = "rbxassetid://104887615694958"

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "IllegalSoccerGiftsplosionHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 50
ScreenGui.Parent = CoreGui or PlayerGui

local function addCornerBrackets(parent, color, inset, armLen, thickness)
    inset = inset or 6
    armLen = armLen or 8
    thickness = thickness or 2
    local holder = Instance.new("Frame")
    holder.Name = "Corners"
    holder.BackgroundTransparency = 1
    holder.AnchorPoint = Vector2.new(0.5, 0.5)
    holder.Position = UDim2.fromScale(0.5, 0.5)
    holder.Size = UDim2.new(1, -inset * 2, 1, -inset * 2)
    holder.ZIndex = parent.ZIndex + 2
    holder.Parent = parent

    local specs = {
        { Anchor = Vector2.new(0, 0), Pos = UDim2.fromScale(0, 0), H = Vector2.new(0, 0), V = Vector2.new(0, 0) },
        { Anchor = Vector2.new(1, 0), Pos = UDim2.fromScale(1, 0), H = Vector2.new(1, 0), V = Vector2.new(1, 0) },
        { Anchor = Vector2.new(0, 1), Pos = UDim2.fromScale(0, 1), H = Vector2.new(0, 1), V = Vector2.new(0, 1) },
        { Anchor = Vector2.new(1, 1), Pos = UDim2.fromScale(1, 1), H = Vector2.new(1, 1), V = Vector2.new(1, 1) },
    }
    for _, s in ipairs(specs) do
        local cFrame = Instance.new("Frame")
        cFrame.BackgroundTransparency = 1
        cFrame.AnchorPoint = s.Anchor
        cFrame.Position = s.Pos
        cFrame.Size = UDim2.fromOffset(armLen, armLen)
        cFrame.Parent = holder

        local hBar = Instance.new("Frame")
        hBar.BorderSizePixel = 0
        hBar.BackgroundColor3 = color
        hBar.AnchorPoint = s.H
        hBar.Position = UDim2.fromScale(s.H.X, s.H.Y)
        hBar.Size = UDim2.fromOffset(armLen, thickness)
        hBar.Parent = cFrame

        local vBar = Instance.new("Frame")
        vBar.BorderSizePixel = 0
        vBar.BackgroundColor3 = color
        vBar.AnchorPoint = s.V
        vBar.Position = UDim2.fromScale(s.V.X, s.V.Y)
        vBar.Size = UDim2.fromOffset(thickness, armLen)
        vBar.Parent = cFrame
    end
    return holder
end

local function addDotsOverlay(parent, color, transparency)
    local dots = Instance.new("ImageLabel")
    dots.Name = "Dots"
    dots.BackgroundTransparency = 1
    dots.Image = DOTS_TEXTURE
    dots.ImageColor3 = color
    dots.ImageTransparency = transparency
    dots.ScaleType = Enum.ScaleType.Tile
    dots.TileSize = UDim2.fromOffset(22, 22)
    dots.Size = UDim2.fromScale(1, 1)
    dots.ZIndex = parent.ZIndex
    dots.Parent = parent
    return dots
end

local function createLiftButton(parent, text, faceColor, textColor, height, onClick)
    local wrap = Instance.new("Frame")
    wrap.BackgroundColor3 = Palette.Ink
    wrap.BorderSizePixel = 0
    wrap.Position = UDim2.fromOffset(0, 3)
    wrap.Size = UDim2.new(1, 0, 0, height)
    wrap.ZIndex = parent.ZIndex + 1
    wrap.Parent = parent

    local face = Instance.new("Frame")
    face.BackgroundColor3 = faceColor
    face.BorderSizePixel = 0
    face.Position = UDim2.fromOffset(0, -3)
    face.Size = UDim2.fromScale(1, 1)
    face.ZIndex = wrap.ZIndex + 1
    face.Parent = wrap

    local stroke = Instance.new("UIStroke")
    stroke.Color = Palette.Ink
    stroke.Thickness = 1.5
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Parent = face

    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.FontFace = FONT_BOLD
    lbl.Text = text
    lbl.TextColor3 = textColor
    lbl.TextSize = 15
    lbl.Size = UDim2.fromScale(1, 1)
    lbl.ZIndex = face.ZIndex + 1
    lbl.Parent = face

    local btn = Instance.new("TextButton")
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Size = UDim2.fromScale(1, 1)
    btn.ZIndex = face.ZIndex + 2
    btn.Parent = wrap

    btn.MouseButton1Down:Connect(function()
        TweenService:Create(face, TweenInfo.new(0.08, Enum.EasingStyle.Quad), { Position = UDim2.fromOffset(0, 0) }):Play()
    end)
    btn.MouseButton1Up:Connect(function()
        TweenService:Create(face, TweenInfo.new(0.12, Enum.EasingStyle.Back), { Position = UDim2.fromOffset(0, -3) }):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(face, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { Position = UDim2.fromOffset(0, -3) }):Play()
    end)
    btn.Activated:Connect(function()
        if onClick then onClick() end
    end)

    return wrap, face, lbl
end

-- Responsive Main Window
local MainWidth = 310
local HeaderHeight = 46
local BodyHeight = 402

local Window = Instance.new("Frame")
Window.Name = "MainWindow"
Window.AnchorPoint = Vector2.new(1, 0)
Window.Position = UDim2.new(Settings.WindowPosXScale, Settings.WindowPosXOffset, Settings.WindowPosYScale, Settings.WindowPosYOffset)
Window.Size = UDim2.fromOffset(MainWidth, Settings.Minimized and HeaderHeight or (HeaderHeight + BodyHeight))
Window.BackgroundColor3 = Palette.Cream
Window.BorderSizePixel = 0
Window.ClipsDescendants = true
Window.Parent = ScreenGui

local WindowScale = Instance.new("UIScale")
WindowScale.Parent = Window

local WindowStroke = Instance.new("UIStroke")
WindowStroke.Color = Palette.Ink
WindowStroke.Thickness = 2
WindowStroke.Parent = Window

local WindowShadow = Instance.new("Frame")
WindowShadow.Name = "DropShadow"
WindowShadow.AnchorPoint = Vector2.new(1, 0)
WindowShadow.BackgroundColor3 = Palette.Ink
WindowShadow.BackgroundTransparency = 0.72
WindowShadow.BorderSizePixel = 0
WindowShadow.ZIndex = 0
WindowShadow.Parent = ScreenGui

local function updateResponsiveScale()
    local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
    local scale = math.clamp(math.min(vp.X / 1180, vp.Y / 720), 0.72, 1.08)
    if vp.X < 650 then
        scale = math.clamp(vp.X / 440, 0.72, 0.92)
    end
    WindowScale.Scale = scale
    local minX = MainWidth * scale + 6
    local maxX = math.max(minX, vp.X - 6)
    local maxY = math.max(6, vp.Y - HeaderHeight * scale - 6)
    local pxX = Window.Position.X.Scale * vp.X + Window.Position.X.Offset
    local pxY = Window.Position.Y.Scale * vp.Y + Window.Position.Y.Offset
    local clampedX = math.clamp(pxX, minX, maxX)
    local clampedY = math.clamp(pxY, 6, maxY)
    if math.abs(clampedX - pxX) > 1 or math.abs(clampedY - pxY) > 1 then
        Window.Position = UDim2.new(clampedX / math.max(1, vp.X), 0, clampedY / math.max(1, vp.Y), 0)
    end
    WindowShadow.Size = UDim2.fromOffset(Window.Size.X.Offset * scale, Window.Size.Y.Offset * scale)
    WindowShadow.Position = UDim2.new(Window.Position.X.Scale, Window.Position.X.Offset + 4, Window.Position.Y.Scale, Window.Position.Y.Offset + 4)
end

-- Header Bar (Ink Theme matching Shop/WinterTracker)
local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, HeaderHeight)
Header.BackgroundColor3 = Palette.Ink
Header.BorderSizePixel = 0
Header.ZIndex = 2
Header.Parent = Window
addDotsOverlay(Header, Palette.Cream, 0.9)

local HeaderAccent = Instance.new("Frame")
HeaderAccent.Size = UDim2.new(1, 0, 0, 3)
HeaderAccent.Position = UDim2.new(0, 0, 1, -3)
HeaderAccent.BackgroundColor3 = Palette.WinterBlue
HeaderAccent.BorderSizePixel = 0
HeaderAccent.ZIndex = 3
HeaderAccent.Parent = Header

local TitleLabel = Instance.new("TextLabel")
TitleLabel.BackgroundTransparency = 1
TitleLabel.FontFace = FONT_BOLD
TitleLabel.Text = "ILLEGAL SOCCER • GIFTSPLOSION"
TitleLabel.TextColor3 = Palette.Cream
TitleLabel.TextSize = 15
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Position = UDim2.fromOffset(12, 5)
TitleLabel.Size = UDim2.new(1, -82, 0, 20)
TitleLabel.ZIndex = 3
TitleLabel.Parent = Header

local CreditLabel = Instance.new("TextLabel")
CreditLabel.BackgroundTransparency = 1
CreditLabel.FontFace = FONT_REG
CreditLabel.Text = "Free UGC: Soccer Head  •  @FhriiXPloit"
CreditLabel.TextColor3 = Palette.Gold
CreditLabel.TextSize = 11
CreditLabel.TextXAlignment = Enum.TextXAlignment.Left
CreditLabel.Position = UDim2.fromOffset(12, 24)
CreditLabel.Size = UDim2.new(1, -82, 0, 15)
CreditLabel.ZIndex = 3
CreditLabel.Parent = Header

local function makeHeaderBtn(text, xOffset, bgColor)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(26, 24)
    b.Position = UDim2.new(1, xOffset, 0.5, -12)
    b.BackgroundColor3 = bgColor
    b.BorderSizePixel = 0
    b.FontFace = FONT_BOLD
    b.Text = text
    b.TextColor3 = Palette.Cream
    b.TextSize = 15
    b.ZIndex = 4
    b.Parent = Header
    return b
end

local MinBtn = makeHeaderBtn(Settings.Minimized and "+" or "-", -60, Color3.fromRGB(48, 44, 38))
local CloseBtn = makeHeaderBtn("X", -30, Palette.Red)

-- Body Container
local Body = Instance.new("Frame")
Body.Name = "Body"
Body.Position = UDim2.fromOffset(0, HeaderHeight)
Body.Size = UDim2.new(1, 0, 0, BodyHeight)
Body.BackgroundColor3 = Palette.Cream
Body.BorderSizePixel = 0
Body.Visible = not Settings.Minimized
Body.ZIndex = 2
Body.Parent = Window
addDotsOverlay(Body, Palette.Divider, 0.86)
addCornerBrackets(Body, Palette.Ink, 5, 8, 2)

local Content = Instance.new("Frame")
Content.Name = "Content"
Content.Size = UDim2.fromScale(1, 1)
Content.BackgroundTransparency = 1
Content.BorderSizePixel = 0
Content.ZIndex = 3
Content.Parent = Body

local BodyPad = Instance.new("UIPadding")
BodyPad.PaddingTop = UDim.new(0, 12)
BodyPad.PaddingBottom = UDim.new(0, 12)
BodyPad.PaddingLeft = UDim.new(0, 14)
BodyPad.PaddingRight = UDim.new(0, 14)
BodyPad.Parent = Content

local BodyLayout = Instance.new("UIListLayout")
BodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
BodyLayout.Padding = UDim.new(0, 8)
BodyLayout.Parent = Content

-- Status & Segmented Progress Card
local StatusCard = Instance.new("Frame")
StatusCard.LayoutOrder = 1
StatusCard.Size = UDim2.new(1, 0, 0, 96)
StatusCard.BackgroundColor3 = Palette.Oatmeal
StatusCard.BorderSizePixel = 0
StatusCard.ZIndex = 3
StatusCard.Parent = Content

local StatusStroke = Instance.new("UIStroke")
StatusStroke.Color = Palette.Divider
StatusStroke.Thickness = 1
StatusStroke.Parent = StatusCard

local PhaseText = Instance.new("TextLabel")
PhaseText.BackgroundTransparency = 1
PhaseText.FontFace = FONT_BOLD
PhaseText.Text = "PHASE: IDLE"
PhaseText.TextColor3 = Palette.Ink
PhaseText.TextSize = 14
PhaseText.TextXAlignment = Enum.TextXAlignment.Left
PhaseText.Position = UDim2.fromOffset(10, 6)
PhaseText.Size = UDim2.new(1, -90, 0, 18)
PhaseText.ZIndex = 4
PhaseText.Parent = StatusCard

local HitCounterText = Instance.new("TextLabel")
HitCounterText.BackgroundTransparency = 1
HitCounterText.FontFace = FONT_BOLD
HitCounterText.Text = "0 / 5 HITS"
HitCounterText.TextColor3 = Palette.WinterDark
HitCounterText.TextSize = 14
HitCounterText.TextXAlignment = Enum.TextXAlignment.Right
HitCounterText.Position = UDim2.new(1, -86, 0, 6)
HitCounterText.Size = UDim2.fromOffset(76, 18)
HitCounterText.ZIndex = 4
HitCounterText.Parent = StatusCard

local DetailText = Instance.new("TextLabel")
DetailText.BackgroundTransparency = 1
DetailText.FontFace = FONT_REG
DetailText.Text = "Ready to start"
DetailText.TextColor3 = Color3.fromRGB(70, 65, 58)
DetailText.TextSize = 12
DetailText.TextWrapped = true
DetailText.TextXAlignment = Enum.TextXAlignment.Left
DetailText.TextYAlignment = Enum.TextYAlignment.Top
DetailText.Position = UDim2.fromOffset(10, 25)
DetailText.Size = UDim2.new(1, -20, 0, 28)
DetailText.ZIndex = 4
DetailText.Parent = StatusCard

-- 5-Segment Progress Track (Exact WinterGiftView style)
local SegmentTrack = Instance.new("Frame")
SegmentTrack.BackgroundTransparency = 1
SegmentTrack.Position = UDim2.fromOffset(10, 58)
SegmentTrack.Size = UDim2.new(1, -20, 0, 10)
SegmentTrack.ZIndex = 4
SegmentTrack.Parent = StatusCard

local SegmentLayout = Instance.new("UIListLayout")
SegmentLayout.FillDirection = Enum.FillDirection.Horizontal
SegmentLayout.Padding = UDim.new(0, 4)
SegmentLayout.Parent = SegmentTrack

local Segments = {}
for i = 1, 5 do
    local seg = Instance.new("Frame")
    seg.BorderSizePixel = 0
    seg.BackgroundColor3 = Palette.Divider
    seg.Size = UDim2.new(0.2, -3.2, 1, 0)
    seg.ZIndex = 4
    seg.Parent = SegmentTrack
    Segments[i] = seg
end

local BadgeStatusText = Instance.new("TextLabel")
BadgeStatusText.BackgroundTransparency = 1
BadgeStatusText.FontFace = FONT_BOLD
BadgeStatusText.Text = "BADGE: NOT EARNED  •  GIFT: PENDING"
BadgeStatusText.TextColor3 = Palette.Ink
BadgeStatusText.TextSize = 11
BadgeStatusText.TextXAlignment = Enum.TextXAlignment.Left
BadgeStatusText.Position = UDim2.fromOffset(10, 74)
BadgeStatusText.Size = UDim2.new(1, -20, 0, 16)
BadgeStatusText.ZIndex = 4
BadgeStatusText.Parent = StatusCard

-- Primary Master Toggle Button
local MasterHolder = Instance.new("Frame")
MasterHolder.LayoutOrder = 2
MasterHolder.BackgroundTransparency = 1
MasterHolder.Size = UDim2.new(1, 0, 0, 38)
MasterHolder.ZIndex = 3
MasterHolder.Parent = Content

local _, MasterFace, MasterLabel = createLiftButton(
    MasterHolder,
    Settings.AutoUGC and "AUTO UGC: ON" or "START AUTO UGC",
    Settings.AutoUGC and Palette.Green or Palette.WinterBlue,
    Palette.Cream,
    36,
    function()
        if RuntimeState.HasBadge or RuntimeState.WinterGift.BadgeAwarded == true then
            Settings.AutoUGC = false
            saveSettings()
            return
        end
        Settings.AutoUGC = not Settings.AutoUGC
        saveSettings()
    end
)

-- Divider
local Div1 = Instance.new("Frame")
Div1.LayoutOrder = 3
Div1.Size = UDim2.new(1, 0, 0, 1)
Div1.BackgroundColor3 = Palette.Divider
Div1.BorderSizePixel = 0
Div1.ZIndex = 3
Div1.Parent = Content

-- Toggles Container
local ToggleList = Instance.new("Frame")
ToggleList.LayoutOrder = 4
ToggleList.BackgroundTransparency = 1
ToggleList.Size = UDim2.new(1, 0, 0, 170)
ToggleList.ZIndex = 3
ToggleList.Parent = Content

local TLayout = Instance.new("UIListLayout")
TLayout.SortOrder = Enum.SortOrder.LayoutOrder
TLayout.Padding = UDim.new(0, 5)
TLayout.Parent = ToggleList

local ToggleRefs = {}
local function createToggleRow(order, labelText, settingKey)
    local row = Instance.new("Frame")
    row.LayoutOrder = order
    row.Size = UDim2.new(1, 0, 0, 24)
    row.BackgroundTransparency = 1
    row.ZIndex = 3
    row.Parent = ToggleList

    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.FontFace = FONT_BOLD
    lbl.Text = labelText
    lbl.TextColor3 = Palette.Ink
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Size = UDim2.new(1, -54, 1, 0)
    lbl.ZIndex = 4
    lbl.Parent = row

    local pill = Instance.new("TextButton")
    pill.AnchorPoint = Vector2.new(1, 0.5)
    pill.Position = UDim2.new(1, 0, 0.5, 0)
    pill.Size = UDim2.fromOffset(44, 20)
    pill.BorderSizePixel = 0
    pill.FontFace = FONT_BOLD
    pill.TextSize = 11
    pill.TextColor3 = Palette.Cream
    pill.ZIndex = 4
    pill.Parent = row

    local pillStroke = Instance.new("UIStroke")
    pillStroke.Color = Palette.Ink
    pillStroke.Thickness = 1.5
    pillStroke.Parent = pill

    local function sync()
        local val = Settings[settingKey] == true
        pill.BackgroundColor3 = val and Palette.WinterBlue or Palette.Gray
        pill.Text = val and "ON" or "OFF"
    end
    sync()

    pill.Activated:Connect(function()
        Settings[settingKey] = not Settings[settingKey]
        sync()
        saveSettings()
    end)

    ToggleRefs[settingKey] = sync
end

createToggleRow(1, "Auto Complete Tutorial (If Active)", "AutoTutorial")
createToggleRow(2, "Auto Join Casual Match", "AutoJoinMatch")
createToggleRow(3, "Auto Farm 5 Item Hits", "AutoFarmHits")
createToggleRow(4, "Auto Deliver Gift in Lobby", "AutoDeliverGift")
createToggleRow(5, "Auto Help Score After 5 Hits", "AutoHelpScore")
createToggleRow(6, "Anti-AFK & Bench Return", "AutoAntiAFK")

-- Bottom Action Row (Team Cycle + Hub Teleport)
local BottomRow = Instance.new("Frame")
BottomRow.LayoutOrder = 5
BottomRow.BackgroundTransparency = 1
BottomRow.Size = UDim2.new(1, 0, 0, 34)
BottomRow.ZIndex = 3
BottomRow.Parent = Content

local TeamBtnHolder = Instance.new("Frame")
TeamBtnHolder.BackgroundTransparency = 1
TeamBtnHolder.Size = UDim2.new(0.48, 0, 1, 0)
TeamBtnHolder.ZIndex = 3
TeamBtnHolder.Parent = BottomRow

local _, TeamFace, TeamBtnLabel = createLiftButton(
    TeamBtnHolder,
    "TEAM: " .. string.upper(Settings.PreferredTeam),
    Palette.Oatmeal,
    Palette.Ink,
    32,
    function()
        local order = { "Auto", "Team1", "Team2" }
        local idx = table.find(order, Settings.PreferredTeam) or 1
        Settings.PreferredTeam = order[(idx % #order) + 1]
        saveSettings()
    end
)

local HubBtnHolder = Instance.new("Frame")
HubBtnHolder.BackgroundTransparency = 1
HubBtnHolder.Position = UDim2.new(0.52, 0, 0, 0)
HubBtnHolder.Size = UDim2.new(0.48, 0, 1, 0)
HubBtnHolder.ZIndex = 3
HubBtnHolder.Parent = BottomRow

local _, HubFace, HubBtnLabel = createLiftButton(
    HubBtnHolder,
    "GIFTSPLOSION HUB",
    Palette.Ink,
    Palette.Cream,
    32,
    function()
        if Remotes.WinterGiftRequest and RuntimeState.WinterGift.CanReturnToHub then
            pcall(function()
                Remotes.WinterGiftRequest:FireServer("ReturnToHub")
            end)
        else
            pcall(function()
                game:GetService("TeleportService"):Teleport(GIFTSPLOSION_HUB_PLACE_ID, LocalPlayer)
            end)
        end
    end
)

-- Dragging (Clamped to Viewport)
local dragging = false
local dragMoved = false
local dragStart = nil
local startPos = nil

local function isPointInsideGui(pt, guiObj)
    if not guiObj then return false end
    local ap = guiObj.AbsolutePosition
    local as = guiObj.AbsoluteSize
    return pt.X >= ap.X and pt.X <= ap.X + as.X and pt.Y >= ap.Y and pt.Y <= ap.Y + as.Y
end

trackConn(Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if isPointInsideGui(input.Position, MinBtn) or isPointInsideGui(input.Position, CloseBtn) then
            return
        end
        dragging = true
        dragMoved = false
        dragStart = input.Position
        startPos = Window.Position
    end
end))

trackConn(UserInputService.InputChanged:Connect(function(input)
    if not dragging then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        local delta = input.Position - dragStart
        if delta.Magnitude >= 2 then
            dragMoved = true
        end
        local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
        local minX = MainWidth * WindowScale.Scale + 6
        local maxX = math.max(minX, vp.X - 6)
        local maxY = math.max(6, vp.Y - HeaderHeight * WindowScale.Scale - 6)
        local newX = math.clamp(startPos.X.Scale * vp.X + startPos.X.Offset + delta.X, minX, maxX)
        local newY = math.clamp(startPos.Y.Scale * vp.Y + startPos.Y.Offset + delta.Y, 6, maxY)
        Window.Position = UDim2.fromOffset(newX, newY)
        updateResponsiveScale()
    end
end))

trackConn(UserInputService.InputEnded:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
        dragging = false
        if dragMoved then
            local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
            local minX = MainWidth * WindowScale.Scale + 6
            local maxX = math.max(minX, vp.X - 6)
            local maxY = math.max(6, vp.Y - HeaderHeight * WindowScale.Scale - 6)
            local pxX = math.clamp(Window.Position.X.Scale * vp.X + Window.Position.X.Offset, minX, maxX)
            local pxY = math.clamp(Window.Position.Y.Scale * vp.Y + Window.Position.Y.Offset, 6, maxY)
            Settings.WindowPosXScale = math.clamp(pxX / math.max(1, vp.X), 0.25, 0.995)
            Settings.WindowPosXOffset = 0
            Settings.WindowPosYScale = math.clamp(pxY / math.max(1, vp.Y), 0.01, 0.92)
            Settings.WindowPosYOffset = 0
            Window.Position = UDim2.new(Settings.WindowPosXScale, 0, Settings.WindowPosYScale, 0)
            saveSettings()
        end
        dragMoved = false
    end
end))

-- Minimize / Collapse & Close
local function applyMinimized(minState)
    Settings.Minimized = minState
    MinBtn.Text = minState and "+" or "-"
    Body.Visible = not minState
    local targetH = minState and HeaderHeight or (HeaderHeight + BodyHeight)
    TweenService:Create(Window, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = UDim2.fromOffset(MainWidth, targetH)
    }):Play()
    task.delay(0.21, updateResponsiveScale)
    saveSettings()
end

MinBtn.Activated:Connect(function()
    applyMinimized(not Settings.Minimized)
end)

-- Cleanup Function
local function cleanupAll()
    if Session.Unloaded then
        return
    end
    if savePending then
        savePending = false
        writeSettingsToDisk()
    end
    Session.Unloaded = true
    stopMovement()
    for name in pairs(Session.RenderBindings) do
        unbindRender(name)
    end
    for _, conn in ipairs(Session.Connections) do
        pcall(function() conn:Disconnect() end)
    end
    table.clear(Session.Connections)
    for _, thr in ipairs(Session.Threads) do
        pcall(function() task.cancel(thr) end)
    end
    table.clear(Session.Threads)
    if ScreenGui and ScreenGui.Parent then
        ScreenGui:Destroy()
    end
end

Env.IllegalSoccerGiftsplosionCleanup = cleanupAll
CloseBtn.Activated:Connect(cleanupAll)

-- UI Refresh Loop
trackConn(RunService.Heartbeat:Connect(function()
    if Session.Unloaded then return end
    updateResponsiveScale()

    local wg = RuntimeState.WinterGift
    local req = math.max(1, wg.RequiredHits or 5)
    local hits = math.clamp(wg.HitCount or 0, 0, req)

    PhaseText.Text = "PHASE: " .. string.upper(RuntimeState.Phase or "IDLE")
    DetailText.Text = RuntimeState.Detail or ""
    HitCounterText.Text = string.format("%d / %d HITS", hits, req)

    local filledCount = math.floor((hits / req) * 5 + 0.0001)
    for i = 1, 5 do
        Segments[i].BackgroundColor3 = (i <= filledCount) and Palette.WinterBlue or Palette.Divider
    end

    local hasBadge = RuntimeState.HasBadge or wg.BadgeAwarded == true
    local badgeStr = hasBadge and "EARNED" or "NOT EARNED"
    local giftStr = wg.Sent and "DELIVERED" or (hits >= req and "READY IN LOBBY" or "LOCKED")
    BadgeStatusText.Text = string.format("BADGE: %s  •  GIFT: %s", badgeStr, giftStr)
    BadgeStatusText.TextColor3 = hasBadge and Palette.Green or Palette.Ink

    if hasBadge then
        MasterLabel.Text = "UGC BADGE COMPLETE"
        MasterFace.BackgroundColor3 = Palette.Green
    elseif Settings.AutoUGC then
        MasterLabel.Text = "AUTO UGC: RUNNING (STOP)"
        MasterFace.BackgroundColor3 = Palette.Red
    else
        MasterLabel.Text = "START AUTO UGC"
        MasterFace.BackgroundColor3 = Palette.WinterBlue
    end

    TeamBtnLabel.Text = "TEAM: " .. string.upper(Settings.PreferredTeam)
    HubFace.BackgroundColor3 = wg.CanReturnToHub and Palette.WinterBlue or Palette.Ink
    HubBtnLabel.Text = wg.CanReturnToHub and "CLAIM IN HUB ->" or "GIFTSPLOSION HUB"
end))

updateResponsiveScale()
