--[[
    Untitled Boxing Game [UBGmas] — Giftsplosion 2026 UGC Badge Automation Hub
    Credit: @FhriiXPloit (YouTube)
    Target PlaceId: 13621938427 | GameId: 4730278139
    Qualifying Reward: Giftsplosion Partner UGC (Untitled Boxing Gloves / Avatar Reward)
    Verified Acquisition Chain:
      Get 5 Knockdowns -> "Jollysome's Gift" (Winter Workshop) -> Badge 3626082029467429 ("Winter") -> Claim UGC in Giftsplosion Hub (PlaceId 132335197074703)
]]

local SCRIPT_ID = "__UBG_GIFTSPLOSION_CLEANUP__"
local GUI_NAME = "UBG_Giftsplosion_FhriiXPloit"
local SETTINGS_FILE = "UBG_Giftsplosion_Hub_Settings.json"

-- 1. Single-Instance Pre-Execution Teardown
if _G[SCRIPT_ID] and type(_G[SCRIPT_ID]) == "function" then
    pcall(_G[SCRIPT_ID])
    _G[SCRIPT_ID] = nil
    task.wait(0.1)
end

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local TARGET_GAME_ID = 4730278139
local TARGET_PLACE_ID = 13621938427
local WINTER_BADGE_ID = 3626082029467429
local GIFTSPLOSION_HUB_PLACE_ID = 132335197074703
local TARGET_QUEST_TITLE = "Jollysome's Gift"
local TARGET_QUEST_ID = "winter_jollysome_s_gift"
local TARGET_KNOCKDOWNS = 5

if game.GameId ~= TARGET_GAME_ID and game.PlaceId ~= TARGET_PLACE_ID then
    return
end

-- 2. Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local BadgeService = game:GetService("BadgeService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")
local VirtualInputManager = nil
pcall(function()
    VirtualInputManager = game:GetService("VirtualInputManager")
end)
local CoreGui = nil
pcall(function()
    CoreGui = game:GetService("CoreGui")
end)

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

-- 3. Settings & Persistence
local DefaultSettings = {
    AutoFarm = false,
    MatchMode = "QuickPlay", -- "QuickPlay" | "LobbyRing"
    AutoDodge = true,
    AutoBlock = true,
    AutoUltimate = true,
    AutoHeavyGuardBreak = true,
    AutoClaimQuest = true,
    AutoPlayAgain = true,
    AntiAFK = true,
    StopOnBadgeEarned = true,
    Minimized = false,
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
        local encoded = HttpService:JSONEncode(Settings)
        writefile(SETTINGS_FILE, encoded)
    end)
end

local function LoadSettings()
    if type(readfile) ~= "function" then
        return
    end
    pcall(function()
        if type(isfile) == "function" and not isfile(SETTINGS_FILE) then
            return
        end
        local raw = readfile(SETTINGS_FILE)
        if type(raw) == "string" and raw ~= "" then
            local decoded = HttpService:JSONDecode(raw)
            if type(decoded) == "table" then
                for k, defaultVal in pairs(DefaultSettings) do
                    if decoded[k] ~= nil and type(decoded[k]) == type(defaultVal) then
                        Settings[k] = decoded[k]
                    end
                end
            end
        end
    end)
end

LoadSettings()

-- 4. Session & Teardown Registry
local Session = {
    IsAlive = true,
    Connections = {},
    Instances = {},
    HeldKeys = {},
    IsBlocking = false,
    ScreenGui = nil,
    StatusText = "Ready (Idle)",
    MatchStateText = "Lobby",
    OpponentText = "None",
    LastError = "",
    HasBadge = false,
    BadgeChecked = false,
    QuestProgress = 0,
    QuestGoal = TARGET_KNOCKDOWNS,
    QuestClaimed = false,
    TotalKnockdowns = 0,
    LastQuestSyncAt = 0,
    LastBadgeCheckAt = 0,
    LastQueueAttemptAt = 0,
    QueueFindingSince = nil,
    LastDashAt = 0,
    LastAttackAt = 0,
    LastBlockAt = 0,
    LastBlockReleaseAt = 0,
    LastClaimAttemptAt = 0,
    LastMetJollysomeAt = 0,
    LastMenuCloseAt = 0,
    DodgeSeq = 0,
    LobbyWalking = false,
    QuestRequestSeq = 900,
    MatchResultsShownAt = {},
    LastResultActionAt = {},
    ResultAttempts = {},
    ResultMatchOrder = {},
}

local function SendKey(keyCode, pressed)
    if not VirtualInputManager then
        return
    end
    local isHeld = (Session.HeldKeys[keyCode] == true)
    local wantHeld = (pressed == true)
    if isHeld == wantHeld then
        return
    end
    Session.HeldKeys[keyCode] = wantHeld and true or nil
    pcall(function()
        VirtualInputManager:SendKeyEvent(wantHeld, keyCode, false, game)
    end)
end

local function ReleaseAllMovementKeys()
    for _, keyCode in ipairs({ Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D }) do
        if Session.HeldKeys[keyCode] then
            Session.HeldKeys[keyCode] = nil
            if VirtualInputManager then
                pcall(function()
                    VirtualInputManager:SendKeyEvent(false, keyCode, false, game)
                end)
            end
        end
    end
end

local MobileEvents = ReplicatedStorage:WaitForChild("MobileEvents", 15)
local TryDashEvent = MobileEvents and MobileEvents:FindFirstChild("TryDash")
local TryPunchEvent = MobileEvents and MobileEvents:FindFirstChild("TryPunch")
local SetBlockEvent = MobileEvents and MobileEvents:FindFirstChild("SetBlock")
local UseSpecialEvent = MobileEvents and MobileEvents:FindFirstChild("UseSpecial")
local TrySwitchEquipEvent = MobileEvents and MobileEvents:FindFirstChild("TrySwitchEquip")

local function SetGuard(enable)
    if not SetBlockEvent then
        return
    end
    if enable then
        if not Session.IsBlocking then
            Session.IsBlocking = true
            Session.LastBlockAt = os.clock()
            pcall(function()
                SetBlockEvent:Fire(true)
            end)
        end
    else
        if Session.IsBlocking then
            Session.IsBlocking = false
            Session.LastBlockReleaseAt = os.clock()
            pcall(function()
                SetBlockEvent:Fire(false)
            end)
        end
    end
end

local function CleanupSession()
    Session.IsAlive = false
    ReleaseAllMovementKeys()
    SetGuard(false)
    for _, conn in ipairs(Session.Connections) do
        pcall(function()
            conn:Disconnect()
        end)
    end
    table.clear(Session.Connections)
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

-- 5. Protected UI Root Resolution (gethui -> CoreGui -> PlayerGui)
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

-- 6. BridgeNet2 & Authoritative Game References
local BridgeNet2 = nil
pcall(function()
    BridgeNet2 = require(ReplicatedFirst:WaitForChild("BridgeNet2", 10))
end)

local function GetBridge(name)
    if not BridgeNet2 or type(BridgeNet2.ReferenceBridge) ~= "function" then
        return nil
    end
    local ok, b = pcall(BridgeNet2.ReferenceBridge, name)
    return ok and b or nil
end

local RequestQuestDataBridge = GetBridge("RequestQuestData")
local QuestDataBridge = GetBridge("QuestData")
local QuestActionBridge = GetBridge("QuestAction")
local JoinQueueBridge = GetBridge("JoinMatchmakingQueue")
local LeaveQueueBridge = GetBridge("LeaveMatchmakingQueue")

local StylesModule = nil
pcall(function()
    StylesModule = require(ReplicatedStorage:WaitForChild("Modules", 10):WaitForChild("Styles", 10))
end)

local BroadcastCameraModule = nil
pcall(function()
    local modules = ReplicatedStorage:FindFirstChild("Modules")
    local bc = modules and modules:FindFirstChild("BroadcastCamera")
    if bc then
        BroadcastCameraModule = require(bc)
    end
end)

local function IsSideOrProCameraActive()
    if BroadcastCameraModule and type(BroadcastCameraModule.IsEnabled) == "function" then
        local ok, enabled = pcall(BroadcastCameraModule.IsEnabled)
        if ok and enabled == true then
            return true
        end
    end
    local fcm = workspace:FindFirstChild("FightCameraMode")
    return fcm and fcm:IsA("StringValue") and fcm.Value == "ProCamera" or false
end

local NORMAL_MOVE_KEYS = {
    Forward = Enum.KeyCode.W,
    Backward = Enum.KeyCode.S,
    Left = Enum.KeyCode.A,
    Right = Enum.KeyCode.D,
}

local SIDE_CAM_MOVE_KEYS = {
    Forward = Enum.KeyCode.D,
    Backward = Enum.KeyCode.A,
    Left = Enum.KeyCode.W,
    Right = Enum.KeyCode.S,
}

local OPPOSITE_DIR = {
    Forward = "Backward",
    Backward = "Forward",
    Left = "Right",
    Right = "Left",
}

local function ResolveMoveKey(logicalDir, reversed)
    local dir = reversed and (OPPOSITE_DIR[logicalDir] or logicalDir) or logicalDir
    local map = IsSideOrProCameraActive() and SIDE_CAM_MOVE_KEYS or NORMAL_MOVE_KEYS
    return map[dir] or Enum.KeyCode.W
end

local function StopLobbyWalk()
    if not Session.LobbyWalking then
        return
    end
    Session.LobbyWalking = false
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hum and hrp then
        pcall(function()
            hum:MoveTo(hrp.Position)
        end)
    end
end

SafeConnect(LocalPlayer.CharacterAdded, function()
    Session.IsBlocking = false
    Session.DodgeSeq = Session.DodgeSeq + 1
    Session.LobbyWalking = false
    Session.LastDashAt = 0
    Session.LastAttackAt = 0
    Session.LastBlockAt = 0
    ReleaseAllMovementKeys()
end)

local function GetPlayerStateFolder(playerName)
    local states = workspace:FindFirstChild("States")
    return states and states:FindFirstChild(playerName) or nil
end

local function GetLocalStateParts()
    local folder = GetPlayerStateFolder(LocalPlayer.Name)
    if not folder then
        return nil, nil, nil
    end
    return folder:FindFirstChild("CharacterData"), folder:FindFirstChild("Occupied"), folder:FindFirstChild("PlayerData")
end

local function GetMyHitRange()
    local _, _, pData = GetLocalStateParts()
    local styleName = pData and pData:FindFirstChild("Style") and pData.Style.Value or "Basic"
    local styleTbl = StylesModule and StylesModule[styleName]
    local sizeZ = styleTbl and styleTbl.HitboxInfo and styleTbl.HitboxInfo.Size and styleTbl.HitboxInfo.Size.Z or 2.9
    -- Base hitbox reach + mover advance (~2.7)
    return math.clamp(sizeZ + 3.1, 5.2, 7.8)
end

-- 7. Authoritative Progress & Badge Tracking
local function CheckWinterBadge(force)
    local now = os.clock()
    if not force and Session.BadgeChecked and (now - Session.LastBadgeCheckAt) < 8 then
        return Session.HasBadge
    end
    Session.LastBadgeCheckAt = now
    local ok, owned = pcall(function()
        return BadgeService:UserHasBadgeAsync(LocalPlayer.UserId, WINTER_BADGE_ID)
    end)
    if ok then
        Session.BadgeChecked = true
        Session.HasBadge = (owned == true)
    end
    return Session.HasBadge
end

local function ParseQuestDataTable(payload)
    if type(payload) ~= "table" then
        return
    end
    local winterStage = LocalPlayer:GetAttribute("WinterStage") or 1
    local winter = payload.Winter
    if type(winter) == "table" then
        local jg = winter[TARGET_QUEST_TITLE]
        if type(jg) == "table" then
            local prog = tonumber(jg.P) or tonumber(jg.Progress) or 0
            local goal = tonumber(jg.Amount) or tonumber(jg.Goal) or TARGET_KNOCKDOWNS
            local claimed = (jg.C == true) or (jg.Claimed == true) or (winterStage >= 3 and prog >= goal)
            Session.QuestProgress = math.clamp(prog, 0, goal)
            Session.QuestGoal = goal
            Session.QuestClaimed = claimed
        elseif winterStage >= 3 then
            Session.QuestProgress = Session.QuestGoal
            Session.QuestClaimed = true
        end
    end
end

if QuestDataBridge then
    SafeConnect(QuestDataBridge, function(payload)
        ParseQuestDataTable(payload)
    end)
end

local function RequestQuestSync(force)
    local now = os.clock()
    if not force and (now - Session.LastQuestSyncAt) < 4.5 then
        return
    end
    if not RequestQuestDataBridge then
        return
    end
    Session.LastQuestSyncAt = now
    Session.QuestRequestSeq = Session.QuestRequestSeq + 1
    pcall(function()
        RequestQuestDataBridge:Fire({
            Reason = "OpenMenu",
            RequestId = Session.QuestRequestSeq,
        })
    end)
end

local function InvokeWithTimeout(remote, timeoutSec, ...)
    if not remote then
        return false, "MissingRemote"
    end
    local args = table.pack(...)
    local done = false
    local ok, res = false, nil
    task.spawn(function()
        ok, res = pcall(function()
            return remote:InvokeServer(table.unpack(args, 1, args.n))
        end)
        done = true
    end)
    local t0 = os.clock()
    while not done and Session.IsAlive and (os.clock() - t0) < (timeoutSec or 4) do
        task.wait(0.05)
    end
    if not done then
        return false, "Timeout"
    end
    return ok, res
end

local function ClaimWinterQuest()
    local now = os.clock()
    if (now - Session.LastClaimAttemptAt) < 2.5 then
        return false
    end
    Session.LastClaimAttemptAt = now

    if Session.QuestClaimed then
        return true
    end

    local winterStage = LocalPlayer:GetAttribute("WinterStage") or 1
    if winterStage < 2 and (now - Session.LastMetJollysomeAt) >= 10 then
        Session.LastMetJollysomeAt = now
        local sharedFolder = ReplicatedStorage:FindFirstChild("Shared")
        local infoFolder = sharedFolder and sharedFolder:FindFirstChild("Info")
        local winterModule = infoFolder and infoFolder:FindFirstChild("WinterEventQuests")
        local metRemote = winterModule and winterModule:FindFirstChild("MetJollysome")
        if metRemote and metRemote:IsA("RemoteEvent") then
            pcall(function()
                metRemote:FireServer()
            end)
            task.wait(0.25)
        end
    end

    if QuestActionBridge then
        pcall(function()
            QuestActionBridge:Fire({
                Action = "ClaimQuest",
                Payload = {
                    tab = "Winter",
                    questId = TARGET_QUEST_ID,
                    title = TARGET_QUEST_TITLE,
                    name = TARGET_QUEST_TITLE,
                    difficulty = "Winter",
                    sourceType = "Knockdowns",
                },
            })
        end)
    end

    -- Fallback: invoke QuestsGui Claim button if QuestMenu is open or visible
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local qg = pg and pg:FindFirstChild("QuestsGui")
    if qg then
        local sf = qg:FindFirstChild("Quest")
            and qg.Quest:FindFirstChild("ScrollCanvas")
            and qg.Quest.ScrollCanvas:FindFirstChild("ScrollingFrame")
        if sf then
            for _, child in ipairs(sf:GetChildren()) do
                local tLbl = child:FindFirstChild("Title")
                if tLbl and tLbl:IsA("TextLabel") and string.find(string.upper(tLbl.Text), "JOLLYSOME", 1, true) then
                    local btn = child:FindFirstChild("ClaimButton")
                    if btn and btn:IsA("GuiButton") and type(firesignal) == "function" then
                        pcall(firesignal, btn.Activated)
                        pcall(firesignal, btn.MouseButton1Click)
                    end
                end
            end
        end
    end

    task.delay(0.6, function()
        if Session.IsAlive then
            RequestQuestSync(true)
            CheckWinterBadge(true)
        end
    end)
    return true
end

local function TeleportToGiftsplosionHub()
    Session.StatusText = "Teleporting to Giftsplosion Hub..."
    ReleaseAllMovementKeys()
    SetGuard(false)
    local ok, err = pcall(function()
        TeleportService:Teleport(GIFTSPLOSION_HUB_PLACE_ID, LocalPlayer)
    end)
    if not ok then
        Session.LastError = "Teleport failed: " .. tostring(err)
    end
end

-- 8. Match Results & Lobby Helpers
local function PruneResultTracking()
    while #Session.ResultMatchOrder > 16 do
        local oldId = table.remove(Session.ResultMatchOrder, 1)
        if oldId then
            Session.MatchResultsShownAt[oldId] = nil
            Session.LastResultActionAt[oldId] = nil
            Session.ResultAttempts[oldId] = nil
        end
    end
end

local function HandleMatchResultsUI()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if not pg then
        return false
    end
    local matchResults = pg:FindFirstChild("MatchResults")
    if not matchResults or not matchResults.Enabled then
        return false
    end

    ReleaseAllMovementKeys()
    SetGuard(false)
    StopLobbyWalk()
    Session.MatchStateText = "Match Results"

    local now = os.clock()
    local matchId = LocalPlayer:GetAttribute("RankedMatchId") or LocalPlayer:GetAttribute("RegularMatchId") or "__no_id__"
    if not Session.MatchResultsShownAt[matchId] then
        Session.MatchResultsShownAt[matchId] = now
        table.insert(Session.ResultMatchOrder, matchId)
        PruneResultTracking()
        Session.StatusText = "Match Results opened - settling..."
        return true
    end

    if (now - Session.MatchResultsShownAt[matchId]) < 1.0 then
        return true
    end

    local lastActionAt = Session.LastResultActionAt[matchId] or 0
    if (now - lastActionAt) < 2.5 then
        return true
    end
    Session.LastResultActionAt[matchId] = now
    local attempt = (Session.ResultAttempts[matchId] or 0) + 1
    Session.ResultAttempts[matchId] = attempt

    if matchId ~= "__no_id__" and Settings.AutoClaimQuest and Session.QuestProgress >= Session.QuestGoal and not Session.QuestClaimed then
        local rqc = ReplicatedStorage:FindFirstChild("ResultsQuestClaim")
        if rqc then
            Session.StatusText = "Claiming quest on MatchResults..."
            InvokeWithTimeout(rqc, 4, {
                MatchId = matchId,
                Quest = TARGET_QUEST_TITLE,
            })
            RequestQuestSync(true)
        end
    end

    local wantLeave = (Session.QuestProgress >= Session.QuestGoal and not Session.QuestClaimed)
        or Session.HasBadge
        or (not Settings.AutoPlayAgain)
        or (not Settings.AutoFarm)

    local desiredChoice = wantLeave and "Leave" or "PlayAgain"
    Session.StatusText = "MatchResults -> " .. desiredChoice

    local choiceEv = matchResults:FindFirstChild("Choice")
    -- Prefer native Choice BindableEvent on first attempt to avoid double InvokeServer
    if attempt == 1 and choiceEv and choiceEv:IsA("BindableEvent") then
        pcall(function()
            choiceEv:Fire(desiredChoice)
        end)
        return true
    end

    -- Fallback direct invoke if Choice event was absent or first attempt did not close results
    if matchId ~= "__no_id__" then
        local isRegular = LocalPlayer:GetAttribute("RegularMatchId") ~= nil
        if isRegular then
            local rem = ReplicatedStorage:FindFirstChild("RegularMatchResultChoice")
            if rem then
                InvokeWithTimeout(rem, 4, { MatchId = matchId, Choice = desiredChoice })
            end
        else
            local rem = ReplicatedStorage:FindFirstChild("RankedQueuePreferences")
            if rem then
                InvokeWithTimeout(rem, 4, "MatchResult", { MatchId = matchId, Choice = desiredChoice })
            end
        end
    end
    if choiceEv and choiceEv:IsA("BindableEvent") then
        pcall(function()
            choiceEv:Fire(desiredChoice)
        end)
    end
    return true
end

local function FindBestLobbyRingPad()
    local ringsFolder = workspace:FindFirstChild("Rings")
    if not ringsFolder then
        return nil
    end
    local waitingPad = nil
    local emptyPad = nil
    for _, ring in ipairs(ringsFolder:GetChildren()) do
        local isActive = ring:GetAttribute("IsActive") ~= nil
        if not isActive then
            local pad1 = ring:FindFirstChild("Pad1")
            local pad2 = ring:FindFirstChild("Pad2")
            local b1 = pad1 and pad1:FindFirstChild("Bounds")
            local b2 = pad2 and pad2:FindFirstChild("Bounds")
            local a1 = pad1 and pad1:FindFirstChild("IsActive")
            local a2 = pad2 and pad2:FindFirstChild("IsActive")
            local p1Busy = a1 and a1:IsA("BoolValue") and a1.Value
            local p2Busy = a2 and a2:IsA("BoolValue") and a2.Value
            if p1Busy and not p2Busy and b2 then
                waitingPad = b2
                break
            elseif p2Busy and not p1Busy and b1 then
                waitingPad = b1
                break
            elseif not p1Busy and not p2Busy and b1 and not emptyPad then
                emptyPad = b1
            end
        end
    end
    return waitingPad or emptyPad
end

local function StepLobbyMatchmaking()
    ReleaseAllMovementKeys()
    SetGuard(false)

    -- Close blocking menus if open (e.g., GloveShop after GiftVisit)
    local curMenu = workspace:FindFirstChild("CurrentMenu")
    if curMenu and curMenu:IsA("StringValue") and curMenu.Value ~= "" then
        Session.StatusText = "Menu open (" .. curMenu.Value .. ") - waiting..."
        if curMenu.Value == "GloveShop" and (os.clock() - Session.LastMenuCloseAt) >= 2.0 then
            Session.LastMenuCloseAt = os.clock()
            local pg = LocalPlayer:FindFirstChild("PlayerGui")
            local mainGui = pg and pg:FindFirstChild("Main")
            local gloveExec = mainGui
                and mainGui:FindFirstChild("LeftFrame")
                and mainGui.LeftFrame:FindFirstChild("Container")
                and mainGui.LeftFrame.Container:FindFirstChild("GloveShop")
                and mainGui.LeftFrame.Container.GloveShop:FindFirstChild("Execute")
            if gloveExec and gloveExec:IsA("BindableEvent") then
                pcall(function()
                    gloveExec:Fire()
                end)
            end
        end
        return
    end

    if Settings.MatchMode == "LobbyRing" then
        Session.MatchStateText = "Lobby Ring"
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local padBounds = FindBestLobbyRingPad()
        if hum and hrp and padBounds then
            local dist = (hrp.Position - padBounds.Position).Magnitude
            if dist > 4.5 then
                Session.LobbyWalking = true
                Session.StatusText = string.format("Walking to Ring Pad (%.0f studs)...", dist)
                hum:MoveTo(padBounds.Position)
            else
                StopLobbyWalk()
                Session.StatusText = "Waiting on Ring Pad for opponent..."
            end
        else
            StopLobbyWalk()
            Session.StatusText = "Searching for open Lobby Ring..."
        end
        return
    end
    StopLobbyWalk()

    -- QuickPlay mode via BridgeNet2
    local queueState = LocalPlayer:GetAttribute("RankedQueueState") or "Idle"
    Session.MatchStateText = "QuickPlay: " .. tostring(queueState)

    if queueState == "Finding" or queueState == "Requesting" then
        if not Session.QueueFindingSince then
            Session.QueueFindingSince = os.clock()
        end
        local elapsed = os.clock() - Session.QueueFindingSince
        Session.StatusText = string.format("Finding QuickPlay match (%.0fs)...", elapsed)
        -- Recover if queue stalls > 30s
        if elapsed > 30 and LeaveQueueBridge and (os.clock() - Session.LastQueueAttemptAt) > 3 then
            Session.QueueFindingSince = nil
            Session.LastQueueAttemptAt = os.clock()
            pcall(function()
                LeaveQueueBridge:Fire(false)
            end)
        end
        return
    end

    Session.QueueFindingSince = nil
    if queueState == "InMatch" or LocalPlayer:GetAttribute("RankedMatchId") ~= nil then
        Session.StatusText = "Loading QuickPlay match..."
        return
    end

    if (os.clock() - Session.LastQueueAttemptAt) >= 2.5 and JoinQueueBridge then
        Session.LastQueueAttemptAt = os.clock()
        Session.StatusText = "Joining QuickPlay queue..."
        pcall(function()
            JoinQueueBridge:Fire(false)
        end)
    end
end

-- 9. Combat Engine (Inside Active Match)
local function GetAttrOrChildValue(folder, name, fallback)
    local inst = folder and folder:FindFirstChild(name)
    if inst and inst:IsA("ValueBase") then
        return inst.Value
    end
    return fallback
end

local function PerformDirectionalDodge(char, oppModel, isReversed)
    local now = os.clock()
    if (now - Session.LastDashAt) < 0.45 then
        return false
    end
    if not TryDashEvent then
        return false
    end

    local needed = char:GetAttribute("NeededDirection")
    local atkHand = oppModel and oppModel:GetAttribute("AttackingHand")
    local logicalDir = "Left"
    if needed == "Right" then
        logicalDir = "Right"
    elseif needed == "Left" then
        logicalDir = "Left"
    elseif atkHand == "LeftHand" then
        logicalDir = "Right"
    elseif atkHand == "RightHand" then
        logicalDir = "Left"
    end
    local dashKey = ResolveMoveKey(logicalDir, isReversed)

    Session.DodgeSeq = Session.DodgeSeq + 1
    local seq = Session.DodgeSeq

    SetGuard(false)
    ReleaseAllMovementKeys()
    SendKey(dashKey, true)
    task.wait(0.03)
    if not Session.IsAlive or Session.DodgeSeq ~= seq then
        SendKey(dashKey, false)
        return false
    end
    Session.LastDashAt = os.clock()
    pcall(function()
        TryDashEvent:Fire()
    end)
    task.delay(0.14, function()
        if Session.IsAlive and Session.DodgeSeq == seq then
            SendKey(dashKey, false)
        end
    end)
    return true
end

local function StepCombat(cData, occ, opponentModel)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local oppHrp = opponentModel and (opponentModel.PrimaryPart or opponentModel:FindFirstChild("HumanoidRootPart"))

    if not (char and hrp and hum and hum.Health > 0 and oppHrp) then
        ReleaseAllMovementKeys()
        SetGuard(false)
        return
    end

    if GetAttrOrChildValue(cData, "Cutscene", false) == true then
        ReleaseAllMovementKeys()
        SetGuard(false)
        Session.MatchStateText = "In Match (Cutscene)"
        Session.StatusText = "Waiting for cutscene..."
        return
    end

    if not GetAttrOrChildValue(occ, "Equipped", false) then
        ReleaseAllMovementKeys()
        SetGuard(false)
        if TrySwitchEquipEvent then
            pcall(function()
                TrySwitchEquipEvent:Fire()
            end)
        end
        Session.StatusText = "Equipping gloves..."
        return
    end

    local oppState = GetPlayerStateFolder(opponentModel.Name)
    local oppCData = oppState and oppState:FindFirstChild("CharacterData")
    local oppOcc = oppState and oppState:FindFirstChild("Occupied")

    local myHealth = GetAttrOrChildValue(cData, "Health", 100)
    local myStamina = GetAttrOrChildValue(cData, "Stamina", 100)
    local myBlock = GetAttrOrChildValue(cData, "BlockEnergy", 50)
    local myUlt = GetAttrOrChildValue(cData, "UltimateEnergy", 0)
    local myAbility = GetAttrOrChildValue(cData, "AbilityEnergy", 0)
    local myStunned = GetAttrOrChildValue(cData, "Stunned", false) or GetAttrOrChildValue(occ, "Stunned", false)
    local canPunch = GetAttrOrChildValue(occ, "CanPunch", true)
    local canBlock = GetAttrOrChildValue(occ, "CanBlock", true)
    local punching = GetAttrOrChildValue(occ, "Punching", false)

    local oppHealth = GetAttrOrChildValue(oppCData, "Health", 100)
    local oppBlocking = GetAttrOrChildValue(oppOcc, "Blocking", false) or GetAttrOrChildValue(oppCData, "Blocking", false)
    local oppPunching = GetAttrOrChildValue(oppOcc, "Punching", false)
    local oppStunned = GetAttrOrChildValue(oppCData, "Stunned", false) or GetAttrOrChildValue(oppOcc, "Stunned", false)
    local oppKD = opponentModel:GetAttribute("MatchKD") or 0
    local myKD = tonumber(char:GetAttribute("MatchKD")) or 0
    local isReversed = GetAttrOrChildValue(occ, "ReverseInputs", false) == true

    Session.OpponentText = string.format("%s (HP %.0f | KD %s)", opponentModel.Name, oppHealth, tostring(oppKD))
    Session.MatchStateText = string.format("Fighting (HP %.0f | KD %d-%s | Ult %.0f%%)", myHealth, myKD, tostring(oppKD), myUlt)

    local dist = (hrp.Position - oppHrp.Position).Magnitude
    local hitRange = GetMyHitRange()

    if myStunned or char:GetAttribute("BlockBroken") then
        ReleaseAllMovementKeys()
        SetGuard(false)
        Session.StatusText = "Recovering from stun / guard break..."
        return
    end

    -- Defensive reaction: Perfect Dodge first, Block fallback
    local isPerfectWindow = char:GetAttribute("Perfect") ~= nil
    local oppLandTime = opponentModel:GetAttribute("LandTime")
    local serverNow = workspace:GetServerTimeNow()
    local incomingSoon = type(oppLandTime) == "number" and oppLandTime > serverNow and (oppLandTime - serverNow) <= 0.28

    if Settings.AutoDodge and (isPerfectWindow or (incomingSoon and oppPunching)) and dist <= 10.5 and myStamina >= 18 then
        if PerformDirectionalDodge(char, opponentModel, isReversed) then
            Session.StatusText = isPerfectWindow and "Perfect Dodge triggered!" or "Dodging incoming punch..."
            return
        end
    end

    if Settings.AutoBlock and oppPunching and dist <= 8.5 and myBlock >= 18 and canBlock and (os.clock() - Session.LastDashAt) > 0.35 then
        ReleaseAllMovementKeys()
        SetGuard(true)
        Session.StatusText = "Guarding incoming attack..."
        return
    end

    if Session.IsBlocking and (not oppPunching or dist > 9 or (os.clock() - Session.LastBlockAt) > 0.6) then
        SetGuard(false)
    end

    local forwardKey = ResolveMoveKey("Forward", isReversed)
    local backwardKey = ResolveMoveKey("Backward", isReversed)

    -- Positioning: Keep inside punch range with hysteresis unless recovering stamina
    if myStamina < 18 then
        SendKey(forwardKey, false)
        if dist < 8.5 then
            SendKey(backwardKey, true)
        else
            SendKey(backwardKey, false)
        end
        Session.StatusText = "Recovering stamina..."
        return
    else
        SendKey(backwardKey, false)
    end

    if Session.HeldKeys[forwardKey] then
        if dist <= hitRange - 1.3 then
            SendKey(forwardKey, false)
        end
    elseif dist > hitRange - 0.2 then
        SendKey(forwardKey, true)
    end

    -- Offense
    local now = os.clock()
    if dist <= hitRange + 0.6 and canPunch and not punching and (now - Session.LastAttackAt) >= 0.16 then
        SetGuard(false)

        if Settings.AutoUltimate and myUlt >= 100 and dist <= hitRange then
            Session.LastAttackAt = now
            Session.StatusText = "Firing Ultimate!"
            if TryPunchEvent then
                pcall(function()
                    TryPunchEvent:Fire({ IsUltimate = true })
                end)
            end
            return
        end

        if myAbility >= 100 and UseSpecialEvent and dist <= hitRange then
            pcall(function()
                UseSpecialEvent:Fire()
            end)
        end

        if Settings.AutoHeavyGuardBreak and (oppBlocking or char:GetAttribute("SlowMo") or oppStunned) and myStamina >= 22 then
            Session.LastAttackAt = now
            Session.StatusText = oppBlocking and "Heavy punch (Guard break)..." or "Heavy punch punish!"
            if TryPunchEvent then
                pcall(function()
                    TryPunchEvent:Fire({ IsHeavy = true })
                end)
            end
            return
        end

        if myStamina >= 20 and TryPunchEvent then
            Session.LastAttackAt = now
            Session.StatusText = string.format("Attacking %s (dist %.1f)...", opponentModel.Name, dist)
            pcall(function()
                TryPunchEvent:Fire()
            end)
            return
        end
    else
        Session.StatusText = dist > hitRange and string.format("Closing distance (%.1f -> %.1f)...", dist, hitRange) or "Waiting for attack window..."
    end
end

-- 10. Anti-AFK
SafeConnect(LocalPlayer.Idled, function()
    if not Settings.AntiAFK then
        return
    end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end)

-- 11. UBGmas Native GUI Construction
local THEME = {
    PanelBg = Color3.fromRGB(28, 22, 24),
    CardBg = Color3.fromRGB(46, 36, 39),
    WellBg = Color3.fromRGB(18, 12, 14),
    Evergreen = Color3.fromRGB(14, 38, 24),
    GreenAccent = Color3.fromRGB(26, 104, 58),
    PlayGreen = Color3.fromRGB(40, 150, 35),
    WinterRed = Color3.fromRGB(214, 48, 58),
    DangerRed = Color3.fromRGB(255, 89, 92),
    Gold = Color3.fromRGB(255, 214, 120),
    GoldBar = Color3.fromRGB(217, 187, 79),
    TrackBg = Color3.fromRGB(43, 46, 54),
    Stroke = Color3.fromRGB(255, 255, 255),
    Text = Color3.fromRGB(255, 255, 255),
    TextDim = Color3.fromRGB(222, 236, 226),
    Muted = Color3.fromRGB(170, 170, 176),
}

local UiRefs = {}

local function AddCorner(inst, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = radius or UDim.new(0, 8)
    c.Parent = inst
    return c
end

local function AddStroke(inst, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or THEME.Stroke
    s.Thickness = thickness or 2
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = inst
    return s
end

local function BuildNativeGui()
    local sg = Instance.new("ScreenGui")
    sg.Name = GUI_NAME
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sg.DisplayOrder = 100

    local main = Instance.new("Frame")
    main.Name = "MainPanel"
    main.Size = UDim2.fromOffset(356, 428)
    main.Position = UDim2.new(0.11, 0, 0.5, -214)
    main.BackgroundColor3 = THEME.PanelBg
    main.BorderSizePixel = 0
    main.ClipsDescendants = true
    main.Parent = sg
    AddCorner(main, UDim.new(0, 10))
    AddStroke(main, THEME.Stroke, 2)

    local uiScale = Instance.new("UIScale")
    uiScale.Scale = 1
    uiScale.Parent = main

    local camViewportConn = nil
    local function UpdateResponsiveScale()
        local cam = workspace.CurrentCamera
        if not cam then
            return
        end
        local vp = cam.ViewportSize
        local s = math.clamp(math.min(vp.X / 1280, vp.Y / 720), 0.72, 1.15)
        uiScale.Scale = s
    end
    local function BindCurrentCamera()
        if camViewportConn then
            pcall(function()
                camViewportConn:Disconnect()
            end)
            camViewportConn = nil
        end
        UpdateResponsiveScale()
        if workspace.CurrentCamera then
            camViewportConn = SafeConnect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), UpdateResponsiveScale)
        end
    end
    BindCurrentCamera()
    SafeConnect(workspace:GetPropertyChangedSignal("CurrentCamera"), BindCurrentCamera)

    -- Top Christmas Header Bar
    local header = Instance.new("Frame")
    header.Name = "Header"
    header.Size = UDim2.new(1, 0, 0, 46)
    header.BackgroundColor3 = THEME.Evergreen
    header.BorderSizePixel = 0
    header.Parent = main
    AddCorner(header, UDim.new(0, 10))

    local headerCover = Instance.new("Frame")
    headerCover.Size = UDim2.new(1, 0, 0, 12)
    headerCover.Position = UDim2.new(0, 0, 1, -12)
    headerCover.BackgroundColor3 = THEME.Evergreen
    headerCover.BorderSizePixel = 0
    headerCover.Parent = header

    local accentLine = Instance.new("Frame")
    accentLine.Size = UDim2.new(1, 0, 0, 3)
    accentLine.Position = UDim2.new(0, 0, 1, -3)
    accentLine.BackgroundColor3 = THEME.WinterRed
    accentLine.BorderSizePixel = 0
    accentLine.Parent = header

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -100, 0, 22)
    titleLbl.Position = UDim2.fromOffset(12, 4)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBlack
    titleLbl.TextSize = 15
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.TextColor3 = THEME.Text
    titleLbl.RichText = true
    titleLbl.Text = '<font color="#FFD678">❄</font> UBGmas GIFTSPLOSION'
    titleLbl.Parent = header

    local creditLbl = Instance.new("TextLabel")
    creditLbl.Size = UDim2.new(1, -100, 0, 14)
    creditLbl.Position = UDim2.fromOffset(12, 26)
    creditLbl.BackgroundTransparency = 1
    creditLbl.Font = Enum.Font.GothamMedium
    creditLbl.TextSize = 11
    creditLbl.TextXAlignment = Enum.TextXAlignment.Left
    creditLbl.TextColor3 = THEME.TextDim
    creditLbl.Text = "YouTube: @FhriiXPloit"
    creditLbl.Parent = header

    local minBtn = Instance.new("TextButton")
    minBtn.Name = "MinimizeButton"
    minBtn.Size = UDim2.fromOffset(28, 26)
    minBtn.Position = UDim2.new(1, -68, 0, 9)
    minBtn.BackgroundColor3 = THEME.CardBg
    minBtn.Font = Enum.Font.GothamBlack
    minBtn.TextSize = 16
    minBtn.TextColor3 = THEME.Gold
    minBtn.Text = Settings.Minimized and "+" or "-"
    minBtn.AutoButtonColor = true
    minBtn.Parent = header
    AddCorner(minBtn, UDim.new(0, 6))
    AddStroke(minBtn, THEME.Stroke, 1.5)

    local closeBtn = Instance.new("TextButton")
    closeBtn.Name = "CloseButton"
    closeBtn.Size = UDim2.fromOffset(28, 26)
    closeBtn.Position = UDim2.new(1, -34, 0, 9)
    closeBtn.BackgroundColor3 = THEME.DangerRed
    closeBtn.Font = Enum.Font.GothamBlack
    closeBtn.TextSize = 14
    closeBtn.TextColor3 = THEME.Text
    closeBtn.Text = "X"
    closeBtn.AutoButtonColor = true
    closeBtn.Parent = header
    AddCorner(closeBtn, UDim.new(0, 6))
    AddStroke(closeBtn, THEME.Stroke, 1.5)

    -- Dragging
    local dragging, dragStart, startPos = false, nil, nil
    SafeConnect(header.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
        end
    end)
    SafeConnect(UserInputService.InputChanged, function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    SafeConnect(UserInputService.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    -- Body Container
    local body = Instance.new("ScrollingFrame")
    body.Name = "Body"
    body.Size = UDim2.new(1, -16, 1, -56)
    body.Position = UDim2.fromOffset(8, 52)
    body.BackgroundTransparency = 1
    body.BorderSizePixel = 0
    body.ScrollBarThickness = 4
    body.ScrollBarImageColor3 = THEME.Gold
    body.AutomaticCanvasSize = Enum.AutomaticSize.Y
    body.CanvasSize = UDim2.fromOffset(0, 0)
    body.Parent = main

    local bodyLayout = Instance.new("UIListLayout")
    bodyLayout.Padding = UDim.new(0, 6)
    bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
    bodyLayout.Parent = body

    local bodyPad = Instance.new("UIPadding")
    bodyPad.PaddingBottom = UDim.new(0, 6)
    bodyPad.Parent = body

    -- Progress Card (Matches QuestsGui Workshop card + Gold progress bar)
    local progCard = Instance.new("Frame")
    progCard.LayoutOrder = 1
    progCard.Size = UDim2.new(1, -4, 0, 114)
    progCard.BackgroundColor3 = THEME.CardBg
    progCard.BorderSizePixel = 0
    progCard.Parent = body
    AddCorner(progCard, UDim.new(0, 8))
    AddStroke(progCard, THEME.Stroke, 1.6)

    local questTitle = Instance.new("TextLabel")
    questTitle.Size = UDim2.new(1, -110, 0, 18)
    questTitle.Position = UDim2.fromOffset(10, 7)
    questTitle.BackgroundTransparency = 1
    questTitle.Font = Enum.Font.GothamBlack
    questTitle.TextSize = 13
    questTitle.TextXAlignment = Enum.TextXAlignment.Left
    questTitle.TextColor3 = THEME.Gold
    questTitle.Text = "JOLLYSOME'S GIFT (WINTER UGC)"
    questTitle.Parent = progCard

    local badgePill = Instance.new("TextLabel")
    badgePill.Size = UDim2.fromOffset(92, 18)
    badgePill.Position = UDim2.new(1, -100, 0, 7)
    badgePill.BackgroundColor3 = THEME.WinterRed
    badgePill.Font = Enum.Font.GothamBold
    badgePill.TextSize = 10
    badgePill.TextColor3 = THEME.Text
    badgePill.Text = "BADGE: ..."
    badgePill.Parent = progCard
    AddCorner(badgePill, UDim.new(0, 5))

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -20, 0, 18)
    track.Position = UDim2.fromOffset(10, 30)
    track.BackgroundColor3 = THEME.TrackBg
    track.BorderSizePixel = 0
    track.ClipsDescendants = true
    track.Parent = progCard
    AddCorner(track, UDim.new(0, 10))

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = THEME.GoldBar
    fill.BorderSizePixel = 0
    fill.Parent = track
    AddCorner(fill, UDim.new(0, 10))

    local progLbl = Instance.new("TextLabel")
    progLbl.Size = UDim2.fromScale(1, 1)
    progLbl.BackgroundTransparency = 1
    progLbl.Font = Enum.Font.GothamBlack
    progLbl.TextSize = 11
    progLbl.TextColor3 = THEME.Text
    progLbl.Text = "0 / 5 KNOCKDOWNS"
    progLbl.ZIndex = 3
    progLbl.Parent = track
    local progStroke = Instance.new("UIStroke")
    progStroke.Thickness = 1.4
    progStroke.Color = Color3.fromRGB(0, 0, 0)
    progStroke.Parent = progLbl

    local statusLbl = Instance.new("TextLabel")
    statusLbl.Size = UDim2.new(1, -20, 0, 16)
    statusLbl.Position = UDim2.fromOffset(10, 54)
    statusLbl.BackgroundTransparency = 1
    statusLbl.Font = Enum.Font.GothamBold
    statusLbl.TextSize = 12
    statusLbl.TextXAlignment = Enum.TextXAlignment.Left
    statusLbl.TextTruncate = Enum.TextTruncate.AtEnd
    statusLbl.TextColor3 = THEME.Text
    statusLbl.Text = "Status: Initializing..."
    statusLbl.Parent = progCard

    local matchLbl = Instance.new("TextLabel")
    matchLbl.Size = UDim2.new(1, -20, 0, 15)
    matchLbl.Position = UDim2.fromOffset(10, 72)
    matchLbl.BackgroundTransparency = 1
    matchLbl.Font = Enum.Font.GothamMedium
    matchLbl.TextSize = 11
    matchLbl.TextXAlignment = Enum.TextXAlignment.Left
    matchLbl.TextTruncate = Enum.TextTruncate.AtEnd
    matchLbl.TextColor3 = THEME.TextDim
    matchLbl.Text = "Match: Lobby | KD: 0"
    matchLbl.Parent = progCard

    local oppLbl = Instance.new("TextLabel")
    oppLbl.Size = UDim2.new(1, -20, 0, 15)
    oppLbl.Position = UDim2.fromOffset(10, 90)
    oppLbl.BackgroundTransparency = 1
    oppLbl.Font = Enum.Font.GothamMedium
    oppLbl.TextSize = 11
    oppLbl.TextXAlignment = Enum.TextXAlignment.Left
    oppLbl.TextTruncate = Enum.TextTruncate.AtEnd
    oppLbl.TextColor3 = THEME.Muted
    oppLbl.Text = "Opponent: None"
    oppLbl.Parent = progCard

    -- Primary Start/Stop Button (Matches UBG PLAY button)
    local startBtn = Instance.new("TextButton")
    startBtn.LayoutOrder = 2
    startBtn.Size = UDim2.new(1, -4, 0, 34)
    startBtn.BackgroundColor3 = Settings.AutoFarm and THEME.WinterRed or THEME.PlayGreen
    startBtn.Font = Enum.Font.GothamBlack
    startBtn.TextSize = 15
    startBtn.TextColor3 = THEME.Text
    startBtn.Text = Settings.AutoFarm and "STOP AUTO UGC" or "START AUTO UGC"
    startBtn.AutoButtonColor = true
    startBtn.Parent = body
    AddCorner(startBtn, UDim.new(0, 8))
    AddStroke(startBtn, THEME.Stroke, 2)

    -- Mode Selector Row
    local modeRow = Instance.new("Frame")
    modeRow.LayoutOrder = 3
    modeRow.Size = UDim2.new(1, -4, 0, 30)
    modeRow.BackgroundColor3 = THEME.CardBg
    modeRow.BorderSizePixel = 0
    modeRow.Parent = body
    AddCorner(modeRow, UDim.new(0, 8))
    AddStroke(modeRow, THEME.Stroke, 1.5)

    local modeLbl = Instance.new("TextLabel")
    modeLbl.Size = UDim2.new(0.5, -8, 1, 0)
    modeLbl.Position = UDim2.fromOffset(10, 0)
    modeLbl.BackgroundTransparency = 1
    modeLbl.Font = Enum.Font.GothamBold
    modeLbl.TextSize = 12
    modeLbl.TextXAlignment = Enum.TextXAlignment.Left
    modeLbl.TextColor3 = THEME.Text
    modeLbl.Text = "Matchmaking Mode"
    modeLbl.Parent = modeRow

    local modeBtn = Instance.new("TextButton")
    modeBtn.Size = UDim2.new(0.46, -8, 0, 24)
    modeBtn.Position = UDim2.new(0.54, 0, 0.5, -12)
    modeBtn.BackgroundColor3 = THEME.WellBg
    modeBtn.Font = Enum.Font.GothamBold
    modeBtn.TextSize = 11
    modeBtn.TextColor3 = THEME.Gold
    modeBtn.Text = Settings.MatchMode == "QuickPlay" and "QuickPlay (Bots/1v1)" or "Lobby Rings"
    modeBtn.Parent = modeRow
    AddCorner(modeBtn, UDim.new(0, 6))
    AddStroke(modeBtn, THEME.Stroke, 1.2)

    SafeConnect(modeBtn.Activated, function()
        Settings.MatchMode = (Settings.MatchMode == "QuickPlay") and "LobbyRing" or "QuickPlay"
        modeBtn.Text = Settings.MatchMode == "QuickPlay" and "QuickPlay (Bots/1v1)" or "Lobby Rings"
        SaveSettings()
    end)

    -- Toggles Grid (Matches SettingsMenu Boolean rows)
    local function CreateToggle(order, labelText, settingKey)
        local row = Instance.new("Frame")
        row.LayoutOrder = order
        row.Size = UDim2.new(1, -4, 0, 28)
        row.BackgroundColor3 = THEME.CardBg
        row.BorderSizePixel = 0
        row.Parent = body
        AddCorner(row, UDim.new(0, 7))
        AddStroke(row, THEME.Stroke, 1.4)

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -74, 1, 0)
        lbl.Position = UDim2.fromOffset(10, 0)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 11
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.TextColor3 = THEME.Text
        lbl.Text = labelText
        lbl.Parent = row

        local pill = Instance.new("TextButton")
        pill.Name = "Toggle_" .. settingKey
        pill.Size = UDim2.fromOffset(48, 20)
        pill.Position = UDim2.new(1, -56, 0.5, -10)
        pill.BackgroundColor3 = THEME.WellBg
        pill.Text = ""
        pill.Parent = row
        AddCorner(pill, UDim.new(0, 6))
        AddStroke(pill, THEME.Stroke, 1.4)

        local knob = Instance.new("Frame")
        knob.Size = UDim2.fromOffset(20, 14)
        knob.Position = Settings[settingKey] and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3)
        knob.BackgroundColor3 = Settings[settingKey] and THEME.PlayGreen or THEME.Muted
        knob.BorderSizePixel = 0
        knob.Parent = pill
        AddCorner(knob, UDim.new(0, 4))

        local function Refresh()
            local on = Settings[settingKey] == true
            TweenService:Create(knob, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Position = on and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3),
                BackgroundColor3 = on and THEME.PlayGreen or THEME.Muted,
            }):Play()
        end

        SafeConnect(pill.Activated, function()
            Settings[settingKey] = not Settings[settingKey]
            Refresh()
            SaveSettings()
        end)
    end

    CreateToggle(4, "Auto Perfect Dodge", "AutoDodge")
    CreateToggle(5, "Auto Guard / Block", "AutoBlock")
    CreateToggle(6, "Auto Ultimate", "AutoUltimate")
    CreateToggle(7, "Auto Heavy / Guard Break", "AutoHeavyGuardBreak")
    CreateToggle(8, "Auto Claim Jollysome's Gift", "AutoClaimQuest")
    CreateToggle(9, "Auto Play Again (QuickPlay)", "AutoPlayAgain")
    CreateToggle(10, "Stop When Badge Earned", "StopOnBadgeEarned")
    CreateToggle(11, "Anti-AFK Protection", "AntiAFK")

    -- Bottom Action Buttons Row
    local actionsRow = Instance.new("Frame")
    actionsRow.LayoutOrder = 12
    actionsRow.Size = UDim2.new(1, -4, 0, 32)
    actionsRow.BackgroundTransparency = 1
    actionsRow.Parent = body

    local claimBtn = Instance.new("TextButton")
    claimBtn.Size = UDim2.new(0.48, 0, 1, 0)
    claimBtn.BackgroundColor3 = Color3.fromRGB(246, 196, 68)
    claimBtn.Font = Enum.Font.GothamBlack
    claimBtn.TextSize = 12
    claimBtn.TextColor3 = Color3.fromRGB(25, 20, 15)
    claimBtn.Text = "CLAIM QUEST"
    claimBtn.Parent = actionsRow
    AddCorner(claimBtn, UDim.new(0, 7))
    AddStroke(claimBtn, THEME.Stroke, 1.5)

    local hubBtn = Instance.new("TextButton")
    hubBtn.Size = UDim2.new(0.48, 0, 1, 0)
    hubBtn.Position = UDim2.new(0.52, 0, 0, 0)
    hubBtn.BackgroundColor3 = THEME.GreenAccent
    hubBtn.Font = Enum.Font.GothamBlack
    hubBtn.TextSize = 11
    hubBtn.TextColor3 = THEME.Text
    hubBtn.Text = "GIFTSPLOSION HUB"
    hubBtn.Parent = actionsRow
    AddCorner(hubBtn, UDim.new(0, 7))
    AddStroke(hubBtn, THEME.Stroke, 1.5)

    SafeConnect(claimBtn.Activated, function()
        RequestQuestSync(true)
        ClaimWinterQuest()
    end)

    SafeConnect(hubBtn.Activated, function()
        TeleportToGiftsplosionHub()
    end)

    SafeConnect(startBtn.Activated, function()
        Settings.AutoFarm = not Settings.AutoFarm
        startBtn.BackgroundColor3 = Settings.AutoFarm and THEME.WinterRed or THEME.PlayGreen
        startBtn.Text = Settings.AutoFarm and "STOP AUTO UGC" or "START AUTO UGC"
        if not Settings.AutoFarm then
            ReleaseAllMovementKeys()
            SetGuard(false)
            StopLobbyWalk()
            Session.StatusText = "Paused by user"
        else
            Session.StatusText = "Starting..."
        end
        SaveSettings()
    end)

    local function ApplyMinimized(minState)
        Settings.Minimized = minState
        body.Visible = not minState
        minBtn.Text = minState and "+" or "-"
        TweenService:Create(main, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = minState and UDim2.fromOffset(356, 46) or UDim2.fromOffset(356, 428),
        }):Play()
    end

    ApplyMinimized(Settings.Minimized)
    SafeConnect(minBtn.Activated, function()
        ApplyMinimized(not Settings.Minimized)
        SaveSettings()
    end)

    SafeConnect(closeBtn.Activated, function()
        CleanupSession()
    end)

    pcall(function()
        sg.Parent = uiRoot
    end)
    if not sg.Parent then
        pcall(function()
            sg.Parent = LocalPlayer:WaitForChild("PlayerGui")
        end)
    end
    Session.ScreenGui = sg

    UiRefs.StartBtn = startBtn
    UiRefs.BadgePill = badgePill
    UiRefs.Fill = fill
    UiRefs.ProgLbl = progLbl
    UiRefs.StatusLbl = statusLbl
    UiRefs.MatchLbl = matchLbl
    UiRefs.OppLbl = oppLbl
end

BuildNativeGui()

-- 12. Main State Machine Loop
SafeSpawn(function()
    CheckWinterBadge(true)
    RequestQuestSync(true)

    while Session.IsAlive do
        local cData, occ, pData = GetLocalStateParts()
        local kdVal = pData and pData:FindFirstChild("Knockdowns") and pData.Knockdowns.Value or 0
        Session.TotalKnockdowns = kdVal

        CheckWinterBadge(false)
        RequestQuestSync(false)

        if Session.HasBadge and Settings.StopOnBadgeEarned and Settings.AutoFarm then
            Settings.AutoFarm = false
            SaveSettings()
            ReleaseAllMovementKeys()
            SetGuard(false)
            StopLobbyWalk()
            Session.StatusText = "WINTER BADGE EARNED! Ready for Hub."
            if UiRefs.StartBtn then
                UiRefs.StartBtn.BackgroundColor3 = THEME.PlayGreen
                UiRefs.StartBtn.Text = "START AUTO UGC"
            end
        end

        if (LocalPlayer:GetAttribute("WinterStage") or 1) >= 3 and Session.QuestProgress >= Session.QuestGoal then
            Session.QuestClaimed = true
        end

        if Settings.AutoFarm then
            local oppObj = cData and cData:FindFirstChild("Opponent")
            local oppModel = oppObj and oppObj.Value or nil
            if HandleMatchResultsUI() then
                -- Handled match results transition first
            elseif LocalPlayer:GetAttribute("WinterCinematic") == true then
                ReleaseAllMovementKeys()
                SetGuard(false)
                StopLobbyWalk()
                Session.StatusText = "Waiting for Winter cinematic..."
            elseif oppModel and oppModel.Parent then
                StopLobbyWalk()
                StepCombat(cData, occ, oppModel)
            elseif Settings.AutoClaimQuest and Session.QuestProgress >= Session.QuestGoal and not Session.QuestClaimed then
                ReleaseAllMovementKeys()
                SetGuard(false)
                StopLobbyWalk()
                Session.StatusText = "Claiming Jollysome's Gift..."
                ClaimWinterQuest()
                task.wait(0.8)
            else
                Session.OpponentText = "None"
                StepLobbyMatchmaking()
            end
        else
            ReleaseAllMovementKeys()
            SetGuard(false)
            StopLobbyWalk()
            if Session.HasBadge then
                Session.StatusText = "Badge Owned (3626082029467429) - Click GIFTSPLOSION HUB"
            elseif Session.QuestClaimed then
                Session.StatusText = "Quest Claimed - Verifying Badge..."
            else
                Session.StatusText = "Idle (Press START AUTO UGC)"
            end
            Session.MatchStateText = "Queue: " .. tostring(LocalPlayer:GetAttribute("RankedQueueState") or "Idle")
        end

        -- Refresh UI Labels safely
        pcall(function()
            if UiRefs.BadgePill then
                UiRefs.BadgePill.BackgroundColor3 = Session.HasBadge and THEME.PlayGreen or THEME.WinterRed
                UiRefs.BadgePill.Text = Session.HasBadge and "BADGE: OWNED" or "BADGE: 0/1"
            end
            local ratio = math.clamp(Session.QuestProgress / math.max(Session.QuestGoal, 1), 0, 1)
            if UiRefs.Fill then
                UiRefs.Fill.Size = UDim2.new(ratio, 0, 1, 0)
            end
            if UiRefs.ProgLbl then
                if Session.QuestClaimed then
                    UiRefs.ProgLbl.Text = string.format("%d / %d (CLAIMED)", Session.QuestProgress, Session.QuestGoal)
                else
                    UiRefs.ProgLbl.Text = string.format("%d / %d KNOCKDOWNS", Session.QuestProgress, Session.QuestGoal)
                end
            end
            if UiRefs.StatusLbl then
                UiRefs.StatusLbl.Text = "Status: " .. tostring(Session.StatusText)
            end
            if UiRefs.MatchLbl then
                UiRefs.MatchLbl.Text = string.format("Match: %s | Total KD: %d", tostring(Session.MatchStateText), Session.TotalKnockdowns)
            end
            if UiRefs.OppLbl then
                UiRefs.OppLbl.Text = "Opponent: " .. tostring(Session.OpponentText)
            end
        end)

        task.wait(0.08)
    end
end)
