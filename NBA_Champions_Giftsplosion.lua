--[[
    NBA Champions Basketball — Giftsplosion 2026 Free UGC Hub
    Qualifying Reward:
      Score 50 Team Points in live matches -> Claim Step 1 -> Badge 45361759079869
      ("NBA Champions Giftsplosion") -> Unlocks Free UGC "Champions Belt" in Giftsplosion Hub.
    Credit: @BaconBossScripts on YouTube
]]

local SCRIPT_ID = "NBAChampionsGiftsplosionHub"
local GUI_NAME = "NBAChampionsGiftsplosionGui"
local SETTINGS_FILE = "nba_champions_giftsplosion_hub.json"

local TARGET_GAME_ID = 9032167172
local BADGE_ID = 45361759079869
local TARGET_POINTS = 50
local HUB_PLACE_ID = 132335197074703

-- Clean up previous instance on hot-reload
if type(_G[SCRIPT_ID]) == "table" and type(_G[SCRIPT_ID].Destroy) == "function" then
    pcall(_G[SCRIPT_ID].Destroy)
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local BadgeService = game:GetService("BadgeService")
local HttpService = game:GetService("HttpService")
local VirtualUser = game:GetService("VirtualUser")
local GuiService = game:GetService("GuiService")
local TeleportService = game:GetService("TeleportService")

if game.GameId ~= TARGET_GAME_ID then
    warn(string.format("[%s] Wrong GameId (%s). Expected NBA Champions Basketball (%d).", SCRIPT_ID, tostring(game.GameId), TARGET_GAME_ID))
    return
end

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    LocalPlayer = Players.PlayerAdded:Wait()
end

--------------------------------------------------------------------------------
-- State, Runtime Cleanup Registry & Persistent Settings
--------------------------------------------------------------------------------

local Runtime = {
    Alive = true,
    Connections = {},
    Threads = {},
    ScreenGui = nil,
    StatusText = "Initializing...",
    PlaceLabel = "Detecting...",
    MatchLabel = "Idle",
    LastShotInfo = "None",
    LastClaimNote = "",
    HasBadge = false,
    EventActive = true,
    EventState = {
        Step = 1,
        Progress = 0,
        Claimed = {},
        BadgeAwarded = false,
        FromHub = false,
    },
    LastBadgeCheckAt = 0,
    BadgeCheckInFlight = false,
    LastClaimAttemptAt = 0,
    LastTeleportAttemptAt = 0,
    LastTutorialLeaveAt = 0,
    LastStealAt = 0,
    LastBlockAt = 0,
    LastReboundAt = 0,
    LastJumpBallAt = 0,
    LastPassRequestAt = 0,
    LastShotEndedAt = 0,
    BallAcquiredAt = 0,
    WasHoldingBall = false,
    IsShooting = false,
    LastMoveTarget = nil,
    LastMoveAt = 0,
    LastStuckPos = nil,
    LastStuckCheckAt = 0,
    StuckSideFlip = 1,
    LastHudCheckAt = 0,
    LastMatchCleanupAt = 0,
}

local DefaultSettings = {
    AutoFarm = true,
    AutoGreenShot = true,
    AutoPassRequest = true,
    AutoDefense = true,
    AutoClaimBadge = true,
    AutoLeaveTutorial = true,
    AutoQueueMatch = true,
    AntiAfk = true,
    PreferredMode = "MainGame", -- "MainGame" (Play Now 5v5) or "ThePark"
    Minimized = false,
}

local Settings = {}
for k, v in pairs(DefaultSettings) do
    Settings[k] = v
end

local function saveSettings()
    if type(writefile) == "function" then
        local okJson, encoded = pcall(function()
            return HttpService:JSONEncode(Settings)
        end)
        if okJson and type(encoded) == "string" then
            pcall(writefile, SETTINGS_FILE, encoded)
        end
    end
end

local function loadSettings()
    if type(isfile) == "function" and type(readfile) == "function" then
        local okExists, exists = pcall(isfile, SETTINGS_FILE)
        if okExists and exists then
            local okRead, raw = pcall(readfile, SETTINGS_FILE)
            if okRead and type(raw) == "string" and raw ~= "" then
                local okJson, decoded = pcall(function()
                    return HttpService:JSONDecode(raw)
                end)
                if okJson and type(decoded) == "table" then
                    for k, defaultVal in pairs(DefaultSettings) do
                        if type(decoded[k]) == type(defaultVal) then
                            Settings[k] = decoded[k]
                        end
                    end
                    if Settings.PreferredMode ~= "MainGame" and Settings.PreferredMode ~= "ThePark" then
                        Settings.PreferredMode = "MainGame"
                    end
                end
            end
        end
    end
end

loadSettings()
if type(isfile) == "function" then
    local okExists, exists = pcall(isfile, SETTINGS_FILE)
    if okExists and not exists then
        saveSettings()
    end
else
    saveSettings()
end

local function trackConn(conn)
    if conn then
        table.insert(Runtime.Connections, conn)
    end
    return conn
end

local function trackThread(thread)
    if thread then
        table.insert(Runtime.Threads, thread)
    end
    return thread
end

local function destroyRuntime()
    if not Runtime.Alive then
        return
    end
    Runtime.Alive = false
    for _, conn in ipairs(Runtime.Connections) do
        pcall(function()
            if typeof(conn) == "RBXScriptConnection" then
                conn:Disconnect()
            elseif type(conn) == "table" and type(conn.Disconnect) == "function" then
                conn:Disconnect()
            end
        end)
    end
    table.clear(Runtime.Connections)
    for _, th in ipairs(Runtime.Threads) do
        pcall(task.cancel, th)
    end
    table.clear(Runtime.Threads)
    if Runtime.ScreenGui then
        pcall(function()
            Runtime.ScreenGui:Destroy()
        end)
        Runtime.ScreenGui = nil
    end
end

_G[SCRIPT_ID] = {
    Destroy = destroyRuntime,
    GetState = function()
        return {
            Alive = Runtime.Alive,
            HasBadge = Runtime.HasBadge,
            EventActive = Runtime.EventActive,
            EventState = Runtime.EventState,
            StatusText = Runtime.StatusText,
            PlaceLabel = Runtime.PlaceLabel,
            MatchLabel = Runtime.MatchLabel,
            LastShotInfo = Runtime.LastShotInfo,
            Settings = Settings,
        }
    end,
}

--------------------------------------------------------------------------------
-- Helpers: Timeout Wrapper & Safe Module Loader
--------------------------------------------------------------------------------

local function callWithTimeout(timeoutSec, fn, ...)
    local args = table.pack(...)
    local done = false
    local res = nil

    task.spawn(function()
        res = table.pack(pcall(fn, table.unpack(args, 1, args.n)))
        done = true
    end)

    local deadline = os.clock() + (timeoutSec or 5)
    while not done and os.clock() < deadline and Runtime.Alive do
        task.wait(0.05)
    end

    if not done then
        return false, "Timeout"
    end
    if not res or not res[1] then
        return false, res and res[2] or "Call failed"
    end
    return true, table.unpack(res, 2, res.n)
end

local function safeRequire(instancePath)
    if typeof(instancePath) ~= "Instance" then
        return nil
    end
    local ok, mod = pcall(require, instancePath)
    if ok then
        return mod
    end
    return nil
end

local function waitChildPath(root, names, timeoutPerStep)
    local cur = root
    for _, name in ipairs(names) do
        if not cur then
            return nil
        end
        cur = cur:FindFirstChild(name) or cur:WaitForChild(name, timeoutPerStep or 3)
    end
    return cur
end

local Mods = {}
local function initModules()
    local globalFolder = ReplicatedStorage:WaitForChild("Global", 10)
    local coreFolder = ReplicatedStorage:WaitForChild("CoreGame", 10)
    local clientFolder = ReplicatedStorage:WaitForChild("Client", 10)

    if globalFolder then
        Mods.PlaceUtilities = safeRequire(waitChildPath(globalFolder, { "Utils", "PlaceUtilities" }, 3))
        Mods.WinterEventConfig = safeRequire(waitChildPath(globalFolder, { "Data", "WinterEventConfig" }, 3))
        Mods.ParkStyle = safeRequire(waitChildPath(globalFolder, { "UI", "ParkStyle" }, 3))
    end

    Mods.Fusion = safeRequire(waitChildPath(ReplicatedStorage, { "Packages", "Fusion" }, 2))

    local mainGameFolder = ReplicatedStorage:FindFirstChild("MainGame")
    if mainGameFolder then
        Mods.Lobby = safeRequire(waitChildPath(mainGameFolder, { "Components", "Lobby" }, 2))
    end

    if clientFolder then
        Mods.WinterEventDataProvider = safeRequire(waitChildPath(clientFolder, { "Global", "Providers", "WinterEventDataProvider" }, 3))
        Mods.HudProvider = safeRequire(waitChildPath(clientFolder, { "CoreGame", "Providers", "HudProvider" }, 3))
        Mods.ActionProvider = safeRequire(waitChildPath(clientFolder, { "CoreGame", "Providers", "ActionProvider" }, 3))
        Mods.WindowUIProvider = safeRequire(waitChildPath(clientFolder, { "Global", "Providers", "WindowUIProvider" }, 3))

        -- Guard against ClientComm.new("ParkQueueProvider") WaitForChild hang outside ThePark
        local commsFolder = ReplicatedStorage:FindFirstChild("Comms")
        local isThePark = Mods.PlaceUtilities and Mods.PlaceUtilities.CurrentPlace == "ThePark"
        if isThePark and commsFolder and commsFolder:FindFirstChild("ParkQueueProvider") then
            Mods.QueueZoneController = safeRequire(waitChildPath(clientFolder, { "ThePark", "Providers", "QueueZoneController" }, 2))
        end
    end

    if coreFolder then
        Mods.Character = safeRequire(waitChildPath(coreFolder, { "Components", "Character" }, 3))
        Mods.CharacterConfig = safeRequire(waitChildPath(coreFolder, { "Data", "CharacterConfig" }, 3))
        Mods.ShotUtilities = safeRequire(waitChildPath(coreFolder, { "Utils", "ShotUtilities" }, 3))
        Mods.Match = safeRequire(waitChildPath(coreFolder, { "Components", "Match" }, 3))
        Mods.Court = safeRequire(waitChildPath(coreFolder, { "Components", "CharacterBot", "Court" }, 3))

        local actionsFolder = waitChildPath(coreFolder, { "Classes", "Action" }, 3)
        if actionsFolder then
            Mods.StartShot = safeRequire(actionsFolder:FindFirstChild("StartShot"))
            Mods.FinishShot = safeRequire(actionsFolder:FindFirstChild("FinishShot"))
            Mods.Pass = safeRequire(actionsFolder:FindFirstChild("Pass"))
            Mods.PassRequest = safeRequire(actionsFolder:FindFirstChild("PassRequest"))
            Mods.Steal = safeRequire(actionsFolder:FindFirstChild("Steal"))
            Mods.Block = safeRequire(actionsFolder:FindFirstChild("Block"))
            Mods.Rebound = safeRequire(actionsFolder:FindFirstChild("Rebound"))
            Mods.JumpBall = safeRequire(actionsFolder:FindFirstChild("JumpBall"))
            Mods.SetGuarding = safeRequire(actionsFolder:FindFirstChild("SetGuarding"))
            Mods.Sprint = safeRequire(actionsFolder:FindFirstChild("Sprint"))
        end
    end
end

initModules()

--------------------------------------------------------------------------------
-- Safe Protected UI Root Resolution (gethui -> CoreGui -> PlayerGui)
--------------------------------------------------------------------------------

local function isUiRootAccessible(root)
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

local function resolveUiRoot()
    if type(gethui) == "function" then
        local okHui, hui = pcall(gethui)
        if okHui and isUiRootAccessible(hui) then
            return hui
        end
    end
    local okCg, coreGui = pcall(game.GetService, game, "CoreGui")
    if okCg and isUiRootAccessible(coreGui) then
        return coreGui
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local uiRoot = resolveUiRoot()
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

--------------------------------------------------------------------------------
-- Game-Native Visual Theme (Reproduced from ParkStyle, PopupKit, WinterEvent)
--------------------------------------------------------------------------------

local Theme = {
    Images = {
        Panel = (Mods.ParkStyle and Mods.ParkStyle.Images and Mods.ParkStyle.Images.Panel) or "rbxassetid://87478848514490",
        Slot = (Mods.ParkStyle and Mods.ParkStyle.Images and Mods.ParkStyle.Images.Slot) or "rbxassetid://127620832337106",
        Button = (Mods.ParkStyle and Mods.ParkStyle.Images and Mods.ParkStyle.Images.Button) or "rbxassetid://81490821430689",
        Halftone = (Mods.ParkStyle and Mods.ParkStyle.Images and Mods.ParkStyle.Images.Halftone) or "rbxassetid://79296759210648",
        Gift = (Mods.WinterEventConfig and Mods.WinterEventConfig.Art and Mods.WinterEventConfig.Art.Gift) or "rbxassetid://109251238721863",
        Ball = (Mods.WinterEventConfig and Mods.WinterEventConfig.Art and Mods.WinterEventConfig.Art.Ball) or "rbxassetid://128125384364510",
        Check = "rbxassetid://70725838512591",
    },
    PanelSlice = (Mods.ParkStyle and Mods.ParkStyle.PanelSlice) or Rect.new(8, 8, 120, 120),
    SlotSlice = (Mods.ParkStyle and Mods.ParkStyle.SlotSlice) or Rect.new(8, 8, 120, 112),
    ButtonSlice = (Mods.ParkStyle and Mods.ParkStyle.ButtonSlice) or Rect.new(24, 24, 104, 96),
    Font = (Mods.ParkStyle and Mods.ParkStyle.Font) or Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy, Enum.FontStyle.Italic),
    LabelFont = (Mods.ParkStyle and Mods.ParkStyle.LabelFont) or Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.ExtraBold, Enum.FontStyle.Italic),
    Colors = {
        Ink = Color3.fromRGB(2, 6, 36),
        SurfaceTop = Color3.fromRGB(10, 30, 128),
        SurfaceBottom = Color3.fromRGB(4, 14, 84),
        DarkTop = Color3.fromRGB(6, 18, 82),
        DarkBottom = Color3.fromRGB(2, 7, 44),
        Track = Color3.fromRGB(2, 8, 60),
        RedTop = Color3.fromRGB(255, 64, 84),
        RedBottom = Color3.fromRGB(190, 8, 32),
        GoldTop = Color3.fromRGB(255, 236, 60),
        GoldBottom = Color3.fromRGB(255, 166, 0),
        GreenTop = Color3.fromRGB(46, 214, 98),
        GreenBottom = Color3.fromRGB(12, 138, 62),
        BlueTop = Color3.fromRGB(0, 175, 255),
        BlueBottom = Color3.fromRGB(0, 98, 224),
        OrangeTop = Color3.fromRGB(255, 120, 24),
        OrangeBottom = Color3.fromRGB(214, 62, 0),
        White = Color3.new(1, 1, 1),
        Dim = Color3.fromRGB(154, 168, 206),
        Gold = Color3.fromRGB(255, 196, 0),
        Green = Color3.fromRGB(36, 245, 110),
    },
}

local function applyTextStyle(label, text, size, color, strokeThickness, isBodyLabel, autoFit)
    label.BackgroundTransparency = 1
    label.FontFace = isBodyLabel and Theme.LabelFont or Theme.Font
    label.Text = text or ""
    label.TextColor3 = color or Theme.Colors.White
    label.TextSize = size or 16
    label.TextStrokeTransparency = 1

    if autoFit then
        label.TextScaled = true
        local constraint = label:FindFirstChildOfClass("UITextSizeConstraint") or Instance.new("UITextSizeConstraint")
        constraint.MaxTextSize = size or 16
        constraint.MinTextSize = 8
        constraint.Parent = label
    end

    local stroke = label:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
    stroke.Color = Theme.Colors.Ink
    stroke.LineJoinMode = Enum.LineJoinMode.Round
    stroke.Thickness = strokeThickness or 2
    stroke.Parent = label
end

local function styleSlicedImage(obj, kind, topColor, bottomColor, sliceScale)
    obj.BackgroundTransparency = 1
    obj.ScaleType = Enum.ScaleType.Slice
    obj.SliceScale = sliceScale or 0.45
    if kind == "Panel" then
        obj.Image = Theme.Images.Panel
        obj.SliceCenter = Theme.PanelSlice
    elseif kind == "Slot" then
        obj.Image = Theme.Images.Slot
        obj.SliceCenter = Theme.SlotSlice
    else
        obj.Image = Theme.Images.Button
        obj.SliceCenter = Theme.ButtonSlice
    end
    local grad = obj:FindFirstChild("ParkFill") or Instance.new("UIGradient")
    grad.Name = "ParkFill"
    grad.Rotation = 90
    grad.Color = ColorSequence.new(topColor, bottomColor or topColor)
    grad.Parent = obj
end

local function addBorderStroke(parent, thickness, color)
    local stroke = Instance.new("UIStroke")
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.LineJoinMode = Enum.LineJoinMode.Round
    stroke.Color = color or Theme.Colors.Ink
    stroke.Thickness = thickness or 2.5
    stroke.Parent = parent
    return stroke
end

--------------------------------------------------------------------------------
-- Build Game-Native UI
--------------------------------------------------------------------------------

local Gui = Instance.new("ScreenGui")
Gui.Name = GUI_NAME
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.DisplayOrder = 150
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local okParent = pcall(function()
    Gui.Parent = uiRoot
end)
if not okParent or not Gui.Parent then
    Gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end
Runtime.ScreenGui = Gui

local UIScale = Instance.new("UIScale")
UIScale.Scale = 1
UIScale.Parent = Gui

local function updateResponsiveScale()
    local cam = workspace.CurrentCamera
    if not cam then
        return
    end
    local vp = cam.ViewportSize
    if vp.X <= 0 or vp.Y <= 0 then
        return
    end
    local scaleX = (vp.X - 24) / 356
    local scaleY = (vp.Y - 96) / 456
    UIScale.Scale = math.clamp(math.min(scaleX, scaleY, 1.0), 0.60, 1.0)
end
local viewportConn = nil
local function attachCameraViewportListener()
    if viewportConn then
        pcall(function()
            viewportConn:Disconnect()
        end)
        viewportConn = nil
    end
    local cam = workspace.CurrentCamera
    if cam then
        viewportConn = trackConn(cam:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveScale))
    end
    updateResponsiveScale()
end

attachCameraViewportListener()
trackConn(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    task.defer(attachCameraViewportListener)
end))

-- Main Window Container
local MainCard = Instance.new("ImageLabel")
MainCard.Name = "MainCard"
MainCard.AnchorPoint = Vector2.new(0, 0.5)
MainCard.Position = UDim2.new(0, 16, 0.5, 36)
MainCard.Size = UDim2.fromOffset(338, 444)
MainCard.Active = true
MainCard.ZIndex = 10
styleSlicedImage(MainCard, "Panel", Theme.Colors.SurfaceTop, Theme.Colors.SurfaceBottom, 0.55)
MainCard.Parent = Gui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 14)
MainCorner.Parent = MainCard
addBorderStroke(MainCard, 3, Theme.Colors.Ink)

-- Subtle halftone accent matching PopupKit.Dots
local DotsOverlay = Instance.new("ImageLabel")
DotsOverlay.Name = "Halftone"
DotsOverlay.BackgroundTransparency = 1
DotsOverlay.Image = Theme.Images.Halftone
DotsOverlay.ImageColor3 = Theme.Colors.SurfaceBottom
DotsOverlay.ImageTransparency = 0.65
DotsOverlay.ScaleType = Enum.ScaleType.Tile
DotsOverlay.TileSize = UDim2.fromOffset(180, 180)
DotsOverlay.Size = UDim2.fromScale(1, 1)
DotsOverlay.ZIndex = 11
DotsOverlay.Parent = MainCard

local DotsCorner = Instance.new("UICorner")
DotsCorner.CornerRadius = UDim.new(0, 14)
DotsCorner.Parent = DotsOverlay

-- Header Ribbon (Draggable)
local HeaderBar = Instance.new("ImageLabel")
HeaderBar.Name = "HeaderBar"
HeaderBar.Position = UDim2.fromOffset(10, 10)
HeaderBar.Size = UDim2.new(1, -20, 0, 52)
HeaderBar.Active = true
HeaderBar.ZIndex = 15
styleSlicedImage(HeaderBar, "Button", Theme.Colors.RedTop, Theme.Colors.RedBottom, 0.45)
HeaderBar.Parent = MainCard

local HeaderBall = Instance.new("ImageLabel")
HeaderBall.Name = "GiftsplosionIcon"
HeaderBall.BackgroundTransparency = 1
HeaderBall.Image = Theme.Images.Gift
HeaderBall.ScaleType = Enum.ScaleType.Fit
HeaderBall.AnchorPoint = Vector2.new(0, 0.5)
HeaderBall.Position = UDim2.new(0, 8, 0.5, 0)
HeaderBall.Size = UDim2.fromOffset(38, 38)
HeaderBall.ZIndex = 17
HeaderBall.Parent = HeaderBar

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Name = "Title"
TitleLbl.Position = UDim2.fromOffset(52, 6)
TitleLbl.Size = UDim2.new(1, -124, 0, 22)
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.ZIndex = 17
applyTextStyle(TitleLbl, "NBA CHAMPIONS", 16, Theme.Colors.White, 2.2, false)
TitleLbl.Parent = HeaderBar

local SubTitleLbl = Instance.new("TextLabel")
SubTitleLbl.Name = "SubTitle"
SubTitleLbl.Position = UDim2.fromOffset(52, 26)
SubTitleLbl.Size = UDim2.new(1, -124, 0, 18)
SubTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
SubTitleLbl.ZIndex = 17
applyTextStyle(SubTitleLbl, "GIFTSPLOSION UGC HUB", 12, Theme.Colors.Gold, 1.8, true)
SubTitleLbl.Parent = HeaderBar

local MinBtn = Instance.new("ImageButton")
MinBtn.Name = "MinimizeBtn"
MinBtn.AutoButtonColor = false
MinBtn.AnchorPoint = Vector2.new(1, 0.5)
MinBtn.Position = UDim2.new(1, -40, 0.5, 0)
MinBtn.Size = UDim2.fromOffset(28, 28)
MinBtn.ZIndex = 18
styleSlicedImage(MinBtn, "Button", Theme.Colors.DarkTop, Theme.Colors.DarkBottom, 0.35)
MinBtn.Parent = HeaderBar
local MinTxt = Instance.new("TextLabel")
MinTxt.Size = UDim2.fromScale(1, 1)
MinTxt.ZIndex = 19
applyTextStyle(MinTxt, "-", 18, Theme.Colors.White, 2, false)
MinTxt.Parent = MinBtn

local CloseBtn = Instance.new("ImageButton")
CloseBtn.Name = "CloseBtn"
CloseBtn.AutoButtonColor = false
CloseBtn.AnchorPoint = Vector2.new(1, 0.5)
CloseBtn.Position = UDim2.new(1, -8, 0.5, 0)
CloseBtn.Size = UDim2.fromOffset(28, 28)
CloseBtn.ZIndex = 18
styleSlicedImage(CloseBtn, "Button", Theme.Colors.OrangeTop, Theme.Colors.OrangeBottom, 0.35)
CloseBtn.Parent = HeaderBar
local CloseTxt = Instance.new("TextLabel")
CloseTxt.Size = UDim2.fromScale(1, 1)
CloseTxt.ZIndex = 19
applyTextStyle(CloseTxt, "X", 15, Theme.Colors.White, 2, false)
CloseTxt.Parent = CloseBtn

-- Minimized Floating Pill
local MiniPill = Instance.new("ImageButton")
MiniPill.Name = "MiniPill"
MiniPill.AutoButtonColor = false
MiniPill.Position = UDim2.new(0, 18, 0, 88)
MiniPill.Size = UDim2.fromOffset(230, 44)
MiniPill.Visible = false
MiniPill.Active = true
MiniPill.ZIndex = 20
styleSlicedImage(MiniPill, "Button", Theme.Colors.RedTop, Theme.Colors.RedBottom, 0.45)
MiniPill.Parent = Gui

local MiniIcon = Instance.new("ImageLabel")
MiniIcon.BackgroundTransparency = 1
MiniIcon.Image = Theme.Images.Ball
MiniIcon.ScaleType = Enum.ScaleType.Fit
MiniIcon.AnchorPoint = Vector2.new(0, 0.5)
MiniIcon.Position = UDim2.new(0, 8, 0.5, 0)
MiniIcon.Size = UDim2.fromOffset(30, 30)
MiniIcon.ZIndex = 22
MiniIcon.Parent = MiniPill

local MiniText = Instance.new("TextLabel")
MiniText.Position = UDim2.fromOffset(44, 0)
MiniText.Size = UDim2.new(1, -78, 1, 0)
MiniText.TextXAlignment = Enum.TextXAlignment.Left
MiniText.ZIndex = 22
applyTextStyle(MiniText, "0 / 50 PTS | NBA UGC", 13, Theme.Colors.White, 2, false)
MiniText.Parent = MiniPill

local MiniExpand = Instance.new("TextLabel")
MiniExpand.AnchorPoint = Vector2.new(1, 0.5)
MiniExpand.Position = UDim2.new(1, -10, 0.5, 0)
MiniExpand.Size = UDim2.fromOffset(22, 22)
MiniExpand.ZIndex = 22
applyTextStyle(MiniExpand, "+", 18, Theme.Colors.Gold, 2, false)
MiniExpand.Parent = MiniPill

-- Progress Slot Card
local ProgressCard = Instance.new("ImageLabel")
ProgressCard.Name = "ProgressCard"
ProgressCard.Position = UDim2.fromOffset(12, 68)
ProgressCard.Size = UDim2.new(1, -24, 0, 108)
ProgressCard.ZIndex = 14
styleSlicedImage(ProgressCard, "Slot", Theme.Colors.DarkTop, Theme.Colors.DarkBottom, 0.45)
ProgressCard.Parent = MainCard

local RewardTitle = Instance.new("TextLabel")
RewardTitle.Position = UDim2.fromOffset(12, 8)
RewardTitle.Size = UDim2.new(1, -24, 0, 18)
RewardTitle.TextXAlignment = Enum.TextXAlignment.Left
RewardTitle.ZIndex = 16
applyTextStyle(RewardTitle, "REWARD: CHAMPIONS BELT (BADGE)", 12, Theme.Colors.Gold, 1.8, false, true)
RewardTitle.Parent = ProgressCard

local PointsLabel = Instance.new("TextLabel")
PointsLabel.Position = UDim2.fromOffset(12, 26)
PointsLabel.Size = UDim2.new(0.55, 0, 0, 22)
PointsLabel.TextXAlignment = Enum.TextXAlignment.Left
PointsLabel.ZIndex = 16
applyTextStyle(PointsLabel, "0 / 50 TEAM PTS", 15, Theme.Colors.White, 2.2, false, true)
PointsLabel.Parent = ProgressCard

local BadgeStatusLbl = Instance.new("TextLabel")
BadgeStatusLbl.AnchorPoint = Vector2.new(1, 0)
BadgeStatusLbl.Position = UDim2.new(1, -12, 0, 28)
BadgeStatusLbl.Size = UDim2.new(0.42, 0, 0, 18)
BadgeStatusLbl.TextXAlignment = Enum.TextXAlignment.Right
BadgeStatusLbl.ZIndex = 16
applyTextStyle(BadgeStatusLbl, "BADGE: LOCKED", 11, Theme.Colors.Dim, 1.6, true, true)
BadgeStatusLbl.Parent = ProgressCard

local BarTrack = Instance.new("ImageLabel")
BarTrack.Name = "BarTrack"
BarTrack.Position = UDim2.fromOffset(12, 52)
BarTrack.Size = UDim2.new(1, -24, 0, 14)
BarTrack.ZIndex = 15
styleSlicedImage(BarTrack, "Panel", Theme.Colors.Track, Theme.Colors.Track, 0.3)
BarTrack.Parent = ProgressCard

local BarFill = Instance.new("ImageLabel")
BarFill.Name = "BarFill"
BarFill.Size = UDim2.fromScale(0, 1)
BarFill.Visible = false
BarFill.ZIndex = 16
styleSlicedImage(BarFill, "Panel", Theme.Colors.GoldTop, Theme.Colors.GoldBottom, 0.3)
BarFill.Parent = BarTrack

local StatusLine = Instance.new("TextLabel")
StatusLine.Position = UDim2.fromOffset(12, 70)
StatusLine.Size = UDim2.new(1, -24, 0, 16)
StatusLine.TextXAlignment = Enum.TextXAlignment.Left
StatusLine.TextTruncate = Enum.TextTruncate.AtEnd
StatusLine.ZIndex = 16
applyTextStyle(StatusLine, "STATUS: INITIALIZING", 11, Theme.Colors.White, 1.5, true, true)
StatusLine.Parent = ProgressCard

local MatchLine = Instance.new("TextLabel")
MatchLine.Position = UDim2.fromOffset(12, 86)
MatchLine.Size = UDim2.new(1, -24, 0, 16)
MatchLine.TextXAlignment = Enum.TextXAlignment.Left
MatchLine.TextTruncate = Enum.TextTruncate.AtEnd
MatchLine.ZIndex = 16
applyTextStyle(MatchLine, "PLACE: -- | MATCH: IDLE", 11, Theme.Colors.Dim, 1.5, true, true)
MatchLine.Parent = ProgressCard

-- Scrollable Controls Container
local ControlsFrame = Instance.new("ScrollingFrame")
ControlsFrame.Name = "Controls"
ControlsFrame.BackgroundTransparency = 1
ControlsFrame.BorderSizePixel = 0
ControlsFrame.Position = UDim2.fromOffset(12, 182)
ControlsFrame.Size = UDim2.new(1, -24, 1, -218)
ControlsFrame.CanvasSize = UDim2.fromOffset(0, 0)
ControlsFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
ControlsFrame.ScrollBarThickness = 4
ControlsFrame.ScrollBarImageColor3 = Theme.Colors.Gold
ControlsFrame.ZIndex = 14
ControlsFrame.Parent = MainCard

local ControlsLayout = Instance.new("UIListLayout")
ControlsLayout.Padding = UDim.new(0, 6)
ControlsLayout.SortOrder = Enum.SortOrder.LayoutOrder
ControlsLayout.Parent = ControlsFrame

local CreditLbl = Instance.new("TextLabel")
CreditLbl.Name = "Credit"
CreditLbl.AnchorPoint = Vector2.new(0.5, 1)
CreditLbl.Position = UDim2.new(0.5, 0, 1, -8)
CreditLbl.Size = UDim2.new(1, -20, 0, 20)
CreditLbl.ZIndex = 16
applyTextStyle(CreditLbl, "Credit: @FhriiX7/FhriiXPloit on YouTube", 11, Theme.Colors.Gold, 1.6, true)
CreditLbl.Parent = MainCard

local layoutIdx = 0
local toggleRefs = {}

local function createToggleRow(labelText, settingKey, onChanged)
    layoutIdx += 1
    local row = Instance.new("ImageButton")
    row.Name = "Toggle_" .. settingKey
    row.AutoButtonColor = false
    row.Size = UDim2.new(1, -4, 0, 32)
    row.LayoutOrder = layoutIdx
    row.ZIndex = 15
    styleSlicedImage(row, "Slot", Theme.Colors.DarkTop, Theme.Colors.DarkBottom, 0.35)
    row.Parent = ControlsFrame

    local lbl = Instance.new("TextLabel")
    lbl.Position = UDim2.fromOffset(10, 0)
    lbl.Size = UDim2.new(1, -78, 1, 0)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 17
    applyTextStyle(lbl, labelText, 12, Theme.Colors.White, 1.6, true, true)
    lbl.Parent = row

    local pill = Instance.new("ImageLabel")
    pill.AnchorPoint = Vector2.new(1, 0.5)
    pill.Position = UDim2.new(1, -8, 0.5, 0)
    pill.Size = UDim2.fromOffset(58, 22)
    pill.ZIndex = 16
    pill.Parent = row

    local pillTxt = Instance.new("TextLabel")
    pillTxt.Size = UDim2.fromScale(1, 1)
    pillTxt.ZIndex = 17
    applyTextStyle(pillTxt, "ON", 11, Theme.Colors.White, 1.6, false)
    pillTxt.Parent = pill

    local function refresh()
        local enabled = Settings[settingKey] == true
        if enabled then
            styleSlicedImage(pill, "Button", Theme.Colors.GreenTop, Theme.Colors.GreenBottom, 0.35)
            pillTxt.Text = "ON"
        else
            styleSlicedImage(pill, "Button", Theme.Colors.RedTop, Theme.Colors.RedBottom, 0.35)
            pillTxt.Text = "OFF"
        end
    end

    refresh()
    toggleRefs[settingKey] = refresh

    trackConn(row.Activated:Connect(function()
        Settings[settingKey] = not Settings[settingKey]
        refresh()
        saveSettings()
        if onChanged then
            pcall(onChanged, Settings[settingKey])
        end
    end))
end

local function createActionButton(text, topColor, bottomColor, callback)
    layoutIdx += 1
    local btn = Instance.new("ImageButton")
    btn.Name = "Action_" .. text:gsub("%s+", "")
    btn.AutoButtonColor = false
    btn.Size = UDim2.new(1, -4, 0, 34)
    btn.LayoutOrder = layoutIdx
    btn.ZIndex = 15
    styleSlicedImage(btn, "Button", topColor, bottomColor, 0.4)
    btn.Parent = ControlsFrame

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.fromScale(1, 1)
    lbl.ZIndex = 17
    applyTextStyle(lbl, text, 13, Theme.Colors.White, 2, false)
    lbl.Parent = btn

    trackConn(btn.Activated:Connect(function()
        pcall(callback, lbl)
    end))

    return btn, lbl
end

-- Create Toggles
createToggleRow("AUTO FARM (50 TEAM PTS)", "AutoFarm")
createToggleRow("AUTO PERFECT GREEN SHOT", "AutoGreenShot")
createToggleRow("AUTO PASS REQUEST (OFF-BALL)", "AutoPassRequest")
createToggleRow("AUTO DEFENSE / STEAL / BLOCK", "AutoDefense")
createToggleRow("AUTO CLAIM STEP 1 BADGE", "AutoClaimBadge")
createToggleRow("AUTO SKIP TUTORIAL -> MATCH", "AutoLeaveTutorial")
createToggleRow("AUTO DRAFT / PARK QUEUE", "AutoQueueMatch")
createToggleRow("ANTI-AFK PROTECTION", "AntiAfk")

-- Preferred Mode Switch Button
local _, modeBtnLabel = createActionButton(
    "TARGET MODE: PLAY NOW (5V5)",
    Theme.Colors.BlueTop,
    Theme.Colors.BlueBottom,
    function(lbl)
        Settings.PreferredMode = (Settings.PreferredMode == "MainGame") and "ThePark" or "MainGame"
        lbl.Text = Settings.PreferredMode == "MainGame" and "TARGET MODE: PLAY NOW (5V5)" or "TARGET MODE: THE PARK"
        saveSettings()
    end
)
modeBtnLabel.Text = Settings.PreferredMode == "MainGame" and "TARGET MODE: PLAY NOW (5V5)" or "TARGET MODE: THE PARK"

-- Teleport to Match Place Button
createActionButton("TELEPORT TO TARGET MATCH", Theme.Colors.GreenTop, Theme.Colors.GreenBottom, function()
    local tpRemote = ReplicatedStorage:FindFirstChild("Comms")
        and ReplicatedStorage.Comms:FindFirstChild("TeleportProvider")
        and ReplicatedStorage.Comms.TeleportProvider:FindFirstChild("RE")
        and ReplicatedStorage.Comms.TeleportProvider.RE:FindFirstChild("TeleportRequest")
    if tpRemote then
        Runtime.StatusText = "Teleporting to " .. Settings.PreferredMode .. "..."
        pcall(function()
            tpRemote:FireServer(Settings.PreferredMode)
        end)
    else
        local targetPlace = Settings.PreferredMode == "ThePark" and 101271234790940 or 106313794065284
        pcall(TeleportService.Teleport, TeleportService, targetPlace, LocalPlayer)
    end
end)

-- Claim Badge Step 1 Button
createActionButton("CLAIM STEP 1 (BADGE)", Theme.Colors.GoldTop, Theme.Colors.GoldBottom, function()
    if Mods.WinterEventDataProvider then
        task.spawn(function()
            Runtime.StatusText = "Claiming Step 1..."
            local ok, claimed, msg = callWithTimeout(6, function()
                return Mods.WinterEventDataProvider:Claim(1)
            end)
            if ok and claimed then
                Runtime.LastClaimNote = "Claimed!"
                Runtime.StatusText = "Step 1 claimed — verifying badge!"
            else
                Runtime.LastClaimNote = tostring(msg or claimed or "Not ready")
                Runtime.StatusText = "Claim: " .. Runtime.LastClaimNote
            end
        end)
    end
end)

-- Return to Giftsplosion Hub Button
createActionButton("TELEPORT TO GIFTSPLOSION HUB", Theme.Colors.BlueTop, Theme.Colors.BlueBottom, function()
    Runtime.StatusText = "Teleporting to Giftsplosion Hub..."
    task.spawn(function()
        local ok, success = false, false
        if Mods.WinterEventDataProvider then
            ok, success = callWithTimeout(6, function()
                return Mods.WinterEventDataProvider:ReturnToHub()
            end)
        end
        if not (ok and success) then
            pcall(TeleportService.Teleport, TeleportService, HUB_PLACE_ID, LocalPlayer)
        end
    end)
end)

-- Minimize / Expand / Close Behavior
local function applyMinimized(isMin)
    Settings.Minimized = isMin == true
    MainCard.Visible = not Settings.Minimized
    MiniPill.Visible = Settings.Minimized
end
applyMinimized(Settings.Minimized)

-- Smooth Dragging on HeaderBar & MiniPill (with drag-vs-click separation)
local function bindDrag(handle, target)
    local dragging = false
    local dragged = false
    local dragStart, startPos
    trackConn(handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragged = false
            dragStart = input.Position
            startPos = target.Position
        end
    end))
    trackConn(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            if delta.Magnitude > 6 then
                dragged = true
            end
            local s = math.max(UIScale.Scale, 0.1)
            target.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X / s,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y / s
            )
        end
    end))
    trackConn(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
    return function()
        local was = dragged
        dragged = false
        return was
    end
end
bindDrag(HeaderBar, MainCard)
local miniWasDragged = bindDrag(MiniPill, MiniPill)

trackConn(MinBtn.Activated:Connect(function()
    applyMinimized(true)
    saveSettings()
end))
trackConn(MiniPill.Activated:Connect(function()
    if miniWasDragged() then
        return
    end
    applyMinimized(false)
    saveSettings()
end))
trackConn(CloseBtn.Activated:Connect(function()
    destroyRuntime()
end))

--------------------------------------------------------------------------------
-- Event State & Badge Observation
--------------------------------------------------------------------------------

if Mods.WinterEventDataProvider then
    trackConn(Mods.WinterEventDataProvider:ObserveActive(function(active)
        Runtime.EventActive = active == true
    end))
    trackConn(Mods.WinterEventDataProvider:ObserveState(function(st)
        if type(st) == "table" then
            Runtime.EventState = st
        end
    end))
end

local function refreshBadgeOwnership(force)
    local now = os.clock()
    if not force and (now - Runtime.LastBadgeCheckAt < 15) then
        return Runtime.HasBadge
    end
    if Runtime.EventState and Runtime.EventState.BadgeAwarded == true then
        Runtime.HasBadge = true
        return true
    end
    if Runtime.BadgeCheckInFlight then
        return Runtime.HasBadge
    end
    Runtime.LastBadgeCheckAt = now
    Runtime.BadgeCheckInFlight = true
    task.spawn(function()
        local ok, has = callWithTimeout(4, function()
            return BadgeService:UserHasBadgeAsync(LocalPlayer.UserId, BADGE_ID)
        end)
        if ok and has == true then
            Runtime.HasBadge = true
        end
        Runtime.BadgeCheckInFlight = false
    end)
    return Runtime.HasBadge
end

--------------------------------------------------------------------------------
-- Anti-AFK
--------------------------------------------------------------------------------

trackConn(LocalPlayer.Idled:Connect(function()
    if Settings.AntiAfk and Runtime.Alive then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new(0, 0))
        end)
    end
end))

--------------------------------------------------------------------------------
-- Helper Functions for Grounded Navigation & Match Gameplay
--------------------------------------------------------------------------------

local function getHumanoid(pc)
    if pc and pc.GetHumanoid then
        local h = pc:GetHumanoid()
        if h then
            return h
        end
    end
    local char = LocalPlayer.Character
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function moveToGrounded(pc, targetPos)
    local hum = getHumanoid(pc)
    if not hum or not targetPos then
        return
    end
    local now = os.clock()
    if Runtime.LastMoveTarget and (Runtime.LastMoveTarget - targetPos).Magnitude < 1.2 and (now - Runtime.LastMoveAt) < 0.25 then
        return
    end
    Runtime.LastMoveTarget = targetPos
    Runtime.LastMoveAt = now
    hum:MoveTo(targetPos)
end

local function stopMoving(pc)
    local hum = getHumanoid(pc)
    local pos = pc and pc.GetPosition and pc:GetPosition()
    if hum and pos then
        hum:MoveTo(pos)
    end
    Runtime.LastMoveTarget = nil
end

local function runAsGameIdentity(fn, ...)
    if type(getthreadidentity) == "function" and type(setthreadidentity) == "function" then
        local oldId = getthreadidentity()
        if oldId ~= 2 then
            pcall(setthreadidentity, 2)
            local res = table.pack(pcall(fn, ...))
            pcall(setthreadidentity, oldId)
            if not res[1] then
                warn(string.format("[%s] Identity-2 call failed: %s", SCRIPT_ID, tostring(res[2])))
                return false
            end
            return true, table.unpack(res, 2, res.n)
        end
    end
    local res = table.pack(pcall(fn, ...))
    if not res[1] then
        warn(string.format("[%s] Call failed: %s", SCRIPT_ID, tostring(res[2])))
        return false
    end
    return true, table.unpack(res, 2, res.n)
end

local function requestActionSafe(act)
    if not (Mods.ActionProvider and act) then
        return false
    end
    local ok, ran = runAsGameIdentity(function()
        if act:Validate() then
            Mods.ActionProvider:RequestAction(act)
            return true
        end
        return false
    end)
    return ok and ran == true
end

local function setSprinting(pc, wantSprint)
    if not (Mods.Sprint and Mods.ActionProvider and pc) then
        return
    end
    local cur = pc._isSprinting == true
    if cur ~= wantSprint then
        requestActionSafe(Mods.Sprint.new(pc, wantSprint))
    end
end

local function setGuarding(pc, wantGuard)
    if not (Mods.SetGuarding and Mods.ActionProvider and pc) then
        return
    end
    local cur = pc.CurrentAction == "Guard"
    if cur ~= wantGuard then
        if wantGuard and pc.CurrentAction ~= nil then
            return
        end
        requestActionSafe(Mods.SetGuarding.new(pc, wantGuard, "Keyboard"))
    end
end

local function getBestShotSpots(frame, pc)
    -- Authentic court-scaled perimeter spots (24.5 = clean 3PT arc, 18-22 = wings)
    return {
        Mods.Court.Spot(frame, 24.5, 0),
        Mods.Court.Spot(frame, 22.0, 14 * Runtime.StuckSideFlip),
        Mods.Court.Spot(frame, 22.0, -14 * Runtime.StuckSideFlip),
        Mods.Court.Spot(frame, 17.5, 18 * Runtime.StuckSideFlip),
        Mods.Court.Spot(frame, 14.0, -18 * Runtime.StuckSideFlip),
    }
end

local function executeGreenJumpShot(pc)
    if Runtime.IsShooting or not (Mods.StartShot and Mods.FinishShot and Mods.ActionProvider) then
        return false
    end
    if pc.CanDoActions and not pc:CanDoActions("Shoot") then
        return false
    end
    local startAct = Mods.StartShot.new(pc)
    if not startAct:Validate() then
        return false
    end

    Runtime.IsShooting = true
    local okShot, errShot = pcall(function()
        setSprinting(pc, false)
        setGuarding(pc, false)
        stopMoving(pc)
        RunService.Heartbeat:Wait()

        if not pc:HasBall() then
            return
        end

        local act = Mods.StartShot.new(pc)
        if not act:Validate() then
            return
        end
        requestActionSafe(act)

        local fillSpeed = (Mods.CharacterConfig and Mods.CharacterConfig.FORCE_BAR_SPEED) or 2.85
        local targetTime = 1.0 / fillSpeed
        local startedAt = os.clock()
        local maxWait = startedAt + 0.78
        local sawFill = false
        local lastFill = nil

        while Runtime.Alive and os.clock() < maxWait do
            if not pc:HasBall() and pc.CurrentAction ~= "Shoot" then
                break
            end
            local fill = pc.Instance and pc.Instance:GetAttribute("CurrentShotFill")
            if type(fill) == "number" then
                sawFill = true
                lastFill = fill
                if fill >= 0.955 then
                    break
                end
            elseif not sawFill and (os.clock() - startedAt) >= (targetTime + 0.08) then
                break
            end
            RunService.Heartbeat:Wait()
        end

        local finAct = Mods.FinishShot.new(pc)
        if finAct:Validate() then
            requestActionSafe(finAct)
            Runtime.LastShotInfo = string.format("Fill %.2f @ %.2fs", lastFill or -1, os.clock() - startedAt)
        else
            local finSignal = ReplicatedStorage:FindFirstChild("Comms")
                and ReplicatedStorage.Comms:FindFirstChild("ActionProvider")
                and ReplicatedStorage.Comms.ActionProvider:FindFirstChild("RE")
                and ReplicatedStorage.Comms.ActionProvider.RE:FindFirstChild("RequestAction")
            if finSignal and pc.Instance then
                pcall(function()
                    pc.Instance:SetAttribute("ShotReleased", true)
                end)
            end
        end
    end)

    if not okShot then
        warn(string.format("[%s] Shot error: %s", SCRIPT_ID, tostring(errShot)))
    end

    Runtime.LastShotEndedAt = os.clock()
    Runtime.IsShooting = false
    return true
end

local function findBestPassTeammate(pc, pos, frame, requireClearLane)
    local team = pc:GetTeam()
    if not team then
        return nil
    end
    local bestMate = nil
    local bestScore = -1e9
    for _, mate in ipairs(team:GetCharacters()) do
        if mate ~= pc and mate.Instance and mate.Instance.Parent and not (mate.IsDestroyed and mate:IsDestroyed()) then
            local mPos = mate:GetPosition()
            if mPos then
                local laneBlocked = Mods.Court and Mods.Court.LaneBlocked(pc, pos, mPos)
                if not requireClearLane or not laneBlocked then
                    local openness = Mods.Court and Mods.Court.Openness(mate) or 5
                    local distPenalty = (mPos - pos).Magnitude * 0.08
                    local score = openness - distPenalty - (laneBlocked and 10 or 0)
                    if score > bestScore then
                        bestScore = score
                        bestMate = mate
                    end
                end
            end
        end
    end
    return bestMate
end

--------------------------------------------------------------------------------
-- Lobby / Tutorial / Park Matchmaking Automation
--------------------------------------------------------------------------------

local function isInTutorial()
    if Mods.PlaceUtilities and Mods.PlaceUtilities.IsTutorialPlace and Mods.PlaceUtilities.IsTutorialPlace() then
        return true
    end
    return LocalPlayer:GetAttribute("InTutorial") == true
end

local function handleTutorialExit()
    local now = os.clock()
    local comms = ReplicatedStorage:FindFirstChild("Comms")
    if not comms then
        return
    end

    if (now - Runtime.LastTutorialLeaveAt) >= 4.0 then
        Runtime.LastTutorialLeaveAt = now
        local tutProv = comms:FindFirstChild("TutorialProvider")
        local leaveRe = tutProv and tutProv:FindFirstChild("RE") and tutProv.RE:FindFirstChild("LeaveTutorial")
        if leaveRe then
            Runtime.StatusText = "Leaving tutorial..."
            pcall(function()
                leaveRe:FireServer()
            end)
        end
        return
    end

    if (now - Runtime.LastTutorialLeaveAt) >= 1.0 and (now - Runtime.LastTeleportAttemptAt) >= 7.5 then
        Runtime.LastTeleportAttemptAt = now
        local tpProv = comms:FindFirstChild("TeleportProvider")
        local tpReq = tpProv and tpProv:FindFirstChild("RE") and tpProv.RE:FindFirstChild("TeleportRequest")
        if tpReq then
            Runtime.StatusText = "Leaving tutorial -> " .. Settings.PreferredMode
            pcall(function()
                tpReq:FireServer(Settings.PreferredMode)
            end)
        end
    end
end

local function handleMainGameLobby()
    -- Dismiss main menu overlay if active
    if Mods.HudProvider and Mods.HudProvider.MainMenuEnabled and Mods.Fusion then
        pcall(function()
            if Mods.Fusion.peek(Mods.HudProvider.MainMenuEnabled) == true then
                Mods.HudProvider:SetMainMenuEnabled(false)
            end
        end)
    end

    -- Check PickTeam UI if shown (skip Close/Cancel/Leave/Exit/Back buttons)
    local pickTeamGui = LocalPlayer:FindFirstChild("PlayerGui") and LocalPlayer.PlayerGui:FindFirstChild("PickTeam")
    if pickTeamGui and pickTeamGui:IsA("ScreenGui") and pickTeamGui.Enabled then
        for _, desc in ipairs(pickTeamGui:GetDescendants()) do
            if desc:IsA("GuiButton") and desc.Visible then
                local btnName = string.lower(desc.Name)
                local txtObj = desc:FindFirstChildWhichIsA("TextLabel", true)
                local btnText = string.lower((desc:IsA("TextButton") and desc.Text) or (txtObj and txtObj.Text) or "")
                local combined = btnName .. " " .. btnText
                if not (combined:find("close") or combined:find("cancel") or combined:find("leave") or combined:find("exit") or combined:find("back")) then
                    pcall(function()
                        if type(firesignal) == "function" then
                            firesignal(desc.Activated)
                        end
                    end)
                    break
                end
            end
        end
    end

    -- Auto-pick teammate if local player is Captain during Drafting
    local LobbyMod = Mods.Lobby
    if LobbyMod and LobbyMod.GetAll then
        local okLobbies, lobbies = pcall(function()
            return LobbyMod:GetAll()
        end)
        if okLobbies and type(lobbies) == "table" then
            for _, lobby in ipairs(lobbies) do
                local state = lobby.LobbyState and lobby.LobbyState:Get()
                if state then
                    Runtime.MatchLabel = "Lobby: " .. tostring(state)
                end
                if state == "Drafting" then
                    local homeCap = lobby.HomeCaptain and lobby.HomeCaptain:Get()
                    local awayCap = lobby.AwayCaptain and lobby.AwayCaptain:Get()
                    local homeTurn = lobby.HomePickTurn and lobby.HomePickTurn:Get()
                    local isMyTurn = (homeTurn and homeCap == LocalPlayer) or ((not homeTurn) and awayCap == LocalPlayer)
                    if isMyTurn and lobby.PickTeammate then
                        local Teams = game:GetService("Teams")
                        local unpicked = Teams:FindFirstChild("Unpicked")
                        local candidates = unpicked and unpicked:GetPlayers()
                        if candidates and #candidates > 0 then
                            pcall(function()
                                lobby.PickTeammate:Fire(candidates[1])
                            end)
                        end
                    end
                end
            end
        end
    end
end

local function handleParkQueue(pc)
    if not Mods.QueueZoneController then
        return
    end
    if Mods.QueueZoneController:IsInQueue() then
        Runtime.MatchLabel = "In Park Queue (Court " .. tostring(Mods.QueueZoneController:GetCurrentQueueCourt()) .. ")"
        return
    end

    local queues = Mods.QueueZoneController:GetAllCourtQueues()
    if type(queues) ~= "table" then
        return
    end

    local bestSlotPart = nil
    local bestScore = -1e9
    local myPos = pc and pc:GetPosition() or (LocalPlayer.Character and LocalPlayer.Character.PrimaryPart and LocalPlayer.Character.PrimaryPart.Position)

    for courtId, info in pairs(queues) do
        if courtId ~= 999 and not info.HasActiveMatch and type(info.SlotParts) == "table" then
            local occupiedCount = #(info.Home or {}) + #(info.Away or {})
            for _, slotPart in pairs(info.SlotParts) do
                local playerOn = slotPart:FindFirstChild("PlayerOn")
                if not playerOn or playerOn.Value == "" then
                    local dist = myPos and (slotPart.Position - myPos).Magnitude or 100
                    local score = occupiedCount * 200 - dist
                    if score > bestScore then
                        bestScore = score
                        bestSlotPart = slotPart
                    end
                end
            end
        end
    end

    if bestSlotPart then
        Runtime.MatchLabel = "Walking to Park Queue"
        moveToGrounded(pc, bestSlotPart.Position)
    end
end

--------------------------------------------------------------------------------
-- Active Match Gameplay AI Loop
--------------------------------------------------------------------------------

local function stepMatchGameplay(pc, match)
    if not pc or (pc.IsDestroyed and pc:IsDestroyed()) or not pc.Instance or not pc.Instance.Parent then
        return
    end
    local pos = pc:GetPosition()
    if not pos then
        return
    end

    local now = os.clock()
    local cfg = match.Config
    if cfg and (cfg.IsPractice == true or cfg.IsTutorial == true) then
        Runtime.MatchLabel = cfg.IsTutorial and "Tutorial Match (No Event Pts)" or "Practice (No Event Pts)"
        return
    end

    local myTeam = pc:GetTeam()
    local oppTeam = pc:GetOpposingTeam()
    if not (myTeam and oppTeam) then
        Runtime.MatchLabel = "Match Loading..."
        return
    end

    local myScore = myTeam.Score and myTeam.Score:Get() or 0
    local oppScore = oppTeam.Score and oppTeam.Score:Get() or 0
    Runtime.MatchLabel = string.format("Live %d - %d", myScore, oppScore)

    -- 1. Jump Ball handling
    if match.JumpBallActive and match.JumpBallActive:Get() then
        Runtime.StatusText = "Match: Jump Ball"
        if (now - Runtime.LastJumpBallAt) >= 0.45 then
            Runtime.LastJumpBallAt = now
            if Mods.JumpBall and Mods.ActionProvider then
                requestActionSafe(Mods.JumpBall.new(pc))
            end
            if pc.Instance:GetAttribute("JumpBallReady") then
                if Mods.Rebound and Mods.ActionProvider and (now - Runtime.LastReboundAt) > 0.6 then
                    Runtime.LastReboundAt = now
                    requestActionSafe(Mods.Rebound.new(pc))
                end
                local submitJB = ReplicatedStorage:FindFirstChild("Events") and ReplicatedStorage.Events:FindFirstChild("SubmitJumpBall")
                if submitJB and submitJB:IsA("RemoteFunction") then
                    task.spawn(function()
                        callWithTimeout(2, function()
                            return submitJB:InvokeServer()
                        end)
                    end)
                end
            end
        end
        return
    end

    local ball = pc:GetBall()
    if not ball then
        return
    end

    local holdingBall = pc:HasBall()
    if holdingBall and not Runtime.WasHoldingBall then
        Runtime.BallAcquiredAt = now
    end
    Runtime.WasHoldingBall = holdingBall

    -- Anti-stuck check
    if (now - Runtime.LastStuckCheckAt) >= 4.0 then
        Runtime.LastStuckCheckAt = now
        if Runtime.LastStuckPos and (pos - Runtime.LastStuckPos).Magnitude < 1.0 and Runtime.LastMoveTarget and (pos - Runtime.LastMoveTarget).Magnitude > 6 then
            Runtime.StuckSideFlip = -Runtime.StuckSideFlip
        end
        Runtime.LastStuckPos = pos
    end

    -- 2. Inbounding state
    if match.IsInbounding and match:IsInbounding() then
        setGuarding(pc, false)
        if holdingBall then
            Runtime.StatusText = "Match: Inbounding Pass"
            setSprinting(pc, false)
            stopMoving(pc)
            if (now - Runtime.BallAcquiredAt) >= 0.55 and Mods.Pass and Mods.ActionProvider then
                local inboundTimer = match.InboundViolationTimer
                local rem = (inboundTimer and inboundTimer.IsRunning and inboundTimer.IsRunning:Get() and inboundTimer.TimeRemaining:Get()) or 99
                local urgent = rem < 2.2 or (now - Runtime.BallAcquiredAt) > 2.5
                local mate = findBestPassTeammate(pc, pos, nil, not urgent)
                if mate then
                    requestActionSafe(Mods.Pass.new(pc, mate))
                end
            end
            return
        end

        local holder = ball:GetHolder()
        local possTeam = match.TeamWithPossession and match.TeamWithPossession:Get()
        if possTeam == myTeam and not holder then
            local ibZone = match.InboundZone and match.InboundZone:Get()
            if ibZone and ibZone.GetPosition then
                local ibPos = ibZone:GetPosition()
                local nearestToZone = true
                for _, mate in ipairs(myTeam:GetCharacters()) do
                    if mate ~= pc and mate.Instance and mate.Instance.Parent then
                        local mPos = mate:GetPosition()
                        if mPos and (mPos - ibPos).Magnitude + 1 < (pos - ibPos).Magnitude then
                            nearestToZone = false
                            break
                        end
                    end
                end
                if nearestToZone then
                    Runtime.StatusText = "Match: Moving to Inbound"
                    setSprinting(pc, true)
                    moveToGrounded(pc, ibPos)
                    return
                end
            end
        end

        local atkFrame = Mods.Court and Mods.Court.AttackFrame(pc)
        local defFrame = Mods.Court and Mods.Court.DefendFrame(pc)
        if possTeam == myTeam and atkFrame then
            local target = Mods.Court.Spot(atkFrame, 24, 10 * Runtime.StuckSideFlip)
            if target then
                setSprinting(pc, (pos - target).Magnitude > 14)
                moveToGrounded(pc, target)
            end
        elseif defFrame then
            local target = Mods.Court.Spot(defFrame, 20, 0)
            if target then
                setSprinting(pc, (pos - target).Magnitude > 14)
                moveToGrounded(pc, target)
            end
        end
        return
    end

    -- Dead-ball / cutscene / halftime guard
    if match.ActionsEnabled and match.ActionsEnabled:Get() == false then
        setGuarding(pc, false)
        setSprinting(pc, false)
        stopMoving(pc)
        Runtime.StatusText = "Match: Dead Ball / Cutscene"
        return
    end

    -- 3. On-Ball Offense
    if holdingBall then
        setGuarding(pc, false)
        if Runtime.IsShooting or (now - Runtime.LastShotEndedAt) < 0.55 then
            return
        end

        local frame = Mods.Court and Mods.Court.AttackFrame(pc)
        if not frame then
            return
        end

        local rawDistToRim = Mods.Court.FlatDistance(pos, frame.Rim)
        local openness = Mods.Court.Openness(pc)
        local coverage = (pc.GetCoverage and pc:GetCoverage("JumpShot")) or 0
        local inFrontcourt = Mods.Court.InFrontcourt(frame, pos)
        local outDist = Mods.Court.Out(frame, pos)
        local shotClockRem = (match.ShotClockTimer and match.ShotClockTimer.IsRunning and match.ShotClockTimer.IsRunning:Get() and match.ShotClockTimer.TimeRemaining:Get()) or 24

        if not inFrontcourt then
            Runtime.StatusText = "Offense: Advancing Ball"
            local dest = Mods.Court.Spot(frame, 26, math.clamp(Mods.Court.Across(frame, pos), -10, 10))
            dest = Mods.Court.DriveAround(pc, dest)
            setSprinting(pc, pc:GetStamina() > 0.8)
            moveToGrounded(pc, dest)
            return
        end

        local goodRange = rawDistToRim >= 12 and rawDistToRim <= 43 and outDist >= 2.5
        local openEnough = coverage <= 0.25 and openness >= 7.5
        local clockEmergency = shotClockRem <= 2.2 and rawDistToRim <= 46 and outDist >= 2.0

        if Settings.AutoGreenShot and ((goodRange and openEnough) or clockEmergency) then
            Runtime.StatusText = string.format("Offense: Auto-Green (%.0f st)", rawDistToRim)
            executeGreenJumpShot(pc)
            return
        end

        -- If heavily contested and held > 2.2s, consider passing to open teammate
        if (now - Runtime.BallAcquiredAt) > 2.2 and (coverage > 0.38 or openness < 6.5) and Mods.Pass and Mods.ActionProvider then
            local mate = findBestPassTeammate(pc, pos, frame, true)
            if mate and Mods.Court.Openness(mate) > openness + 2.0 then
                Runtime.StatusText = "Offense: Passing to Open Teammate"
                setSprinting(pc, false)
                stopMoving(pc)
                if requestActionSafe(Mods.Pass.new(pc, mate)) then
                    return
                end
            end
        end

        -- Otherwise reposition toward open 3-point / mid-range spot
        Runtime.StatusText = "Offense: Finding Open Shot"
        local spots = getBestShotSpots(frame, pc)
        local bestSpot = spots[1]
        local bestClearance = -1e9
        for _, sp in ipairs(spots) do
            local nearestDef = 99
            for _, def in ipairs(oppTeam:GetCharacters()) do
                if def.Instance and def.Instance.Parent and not (def.IsDestroyed and def:IsDestroyed()) then
                    local dPos = def:GetPosition()
                    if dPos then
                        nearestDef = math.min(nearestDef, Mods.Court.FlatDistance(sp, dPos))
                    end
                end
            end
            local score = nearestDef - Mods.Court.FlatDistance(pos, sp) * 0.15
            if score > bestClearance then
                bestClearance = score
                bestSpot = sp
            end
        end

        local steered = Mods.Court.DriveAround(pc, bestSpot)
        setSprinting(pc, pc:GetStamina() > 0.9 and Mods.Court.FlatDistance(pos, steered) > 10)
        moveToGrounded(pc, steered)
        return
    end

    local holder = ball:GetHolder()

    -- 4. Loose Ball / Rebound
    if not holder then
        setGuarding(pc, false)
        local ballPos = pc:GetBallPosition()
        if not ballPos then
            return
        end
        Runtime.StatusText = "Match: Chasing Loose Ball"
        setSprinting(pc, pc:GetStamina() > 0.5)
        moveToGrounded(pc, ballPos)

        if Mods.Rebound and Mods.ActionProvider and (now - Runtime.LastReboundAt) > 0.9 then
            Runtime.LastReboundAt = now
            requestActionSafe(Mods.Rebound.new(pc))
        end
        return
    end

    -- 5. Off-Ball Offense (Teammate holds ball)
    if holder:GetTeam() == myTeam then
        setGuarding(pc, false)
        if ball.GetPassTarget and ball:GetPassTarget() == pc then
            Runtime.StatusText = "Offense: Catching Pass"
            setSprinting(pc, false)
            moveToGrounded(pc, pc:GetBallPosition() or pos)
            return
        end

        local frame = Mods.Court and Mods.Court.AttackFrame(pc)
        if frame then
            local myId = (pc.TeamCharacterId and pc.TeamCharacterId:Get()) or 1
            local offsets = { { 25.5, 0 }, { 18, 18.5 }, { 18, -18.5 }, { 14, 20 }, { 14, -20 } }
            local choice = offsets[((myId - 1) % #offsets) + 1]
            local spot = Mods.Court.Spot(frame, choice[1], choice[2] * Runtime.StuckSideFlip)
            Runtime.StatusText = "Offense: Spacing Off-Ball"
            setSprinting(pc, pc:GetStamina() > 1.0 and Mods.Court.FlatDistance(pos, spot) > 16)
            moveToGrounded(pc, spot)

            if Settings.AutoPassRequest and Mods.PassRequest and Mods.ActionProvider and (now - Runtime.LastPassRequestAt) >= 3.0 then
                Runtime.LastPassRequestAt = now
                requestActionSafe(Mods.PassRequest.new(pc))
            end
        end
        return
    end

    -- 6. Defense (Opponent holds ball)
    if not Settings.AutoDefense then
        setGuarding(pc, false)
        Runtime.StatusText = "Defense: Manual Mode"
        return
    end

    if not holder.Instance or not holder.Instance.Parent or (holder.IsDestroyed and holder:IsDestroyed()) then
        return
    end

    local defFrame = Mods.Court and Mods.Court.DefendFrame(pc)
    local hPos = holder:GetPosition()
    if not hPos then
        return
    end
    local distToHolder = Mods.Court.FlatDistance(pos, hPos)

    if defFrame then
        local toRim = Mods.Court.Flat(defFrame.Rim - hPos)
        local guardOffset = toRim.Magnitude > 0.1 and toRim.Unit * 4.2 or defFrame.Forward * 4.2
        local guardPos = hPos + guardOffset

        setSprinting(pc, pc:GetStamina() > 0.6 and distToHolder > 12)
        moveToGrounded(pc, guardPos)
        setGuarding(pc, distToHolder <= 10.5 and holder.CurrentAction ~= "Shoot")
    end

    if holder.CurrentAction == "Shoot" and distToHolder <= 9.5 and Mods.Block and Mods.ActionProvider and (now - Runtime.LastBlockAt) > 1.0 then
        local blk = Mods.Block.new(pc)
        if blk:Validate() then
            Runtime.LastBlockAt = now
            Runtime.StatusText = "Defense: Contest / Block!"
            setGuarding(pc, false)
            if requestActionSafe(blk) then
                return
            end
        end
    end

    if distToHolder <= 8.5 and Mods.Steal and Mods.ActionProvider and (now - Runtime.LastStealAt) >= 1.5 then
        local stl = Mods.Steal.new(pc)
        if stl:Validate() then
            Runtime.LastStealAt = now
            Runtime.StatusText = "Defense: Attempting Steal"
            setGuarding(pc, false)
            if requestActionSafe(stl) then
                return
            end
        end
    end

    Runtime.StatusText = string.format("Defense: Guarding (%.1f st)", distToHolder)
end

--------------------------------------------------------------------------------
-- Auto-Claim & UI Refresh Loop
--------------------------------------------------------------------------------

local function tryAutoClaimBadge()
    if not (Settings.AutoClaimBadge and Mods.WinterEventConfig and Mods.WinterEventDataProvider) then
        return
    end
    local st = Runtime.EventState
    if type(st) ~= "table" then
        return
    end
    if not Mods.WinterEventConfig.IsClaimable(st, 1) then
        return
    end
    local now = os.clock()
    if (now - Runtime.LastClaimAttemptAt) < 6.0 then
        return
    end
    Runtime.LastClaimAttemptAt = now
    Runtime.StatusText = "Claiming Step 1 Badge Reward..."
    task.spawn(function()
        local ok, claimed, msg = callWithTimeout(6, function()
            return Mods.WinterEventDataProvider:Claim(1)
        end)
        if ok and claimed then
            Runtime.LastClaimNote = "Claimed!"
            refreshBadgeOwnership(true)
        else
            Runtime.LastClaimNote = tostring(msg or "Retry pending")
        end
    end)
end

local function updateUiDisplay()
    local st = Runtime.EventState or {}
    local step = tonumber(st.Step) or 1
    local rawProg = tonumber(st.Progress) or 0
    local shownPts = (step > 1 or Runtime.HasBadge or st.BadgeAwarded == true) and TARGET_POINTS or math.clamp(math.floor(rawProg + 0.5), 0, TARGET_POINTS)
    local pct = math.clamp(shownPts / TARGET_POINTS, 0, 1)

    PointsLabel.Text = string.format("%d / %d TEAM PTS", shownPts, TARGET_POINTS)
    MiniText.Text = Runtime.HasBadge
        and "BADGE EARNED! | NBA UGC"
        or string.format("%d / %d PTS | NBA UGC", shownPts, TARGET_POINTS)

    BarFill.Visible = pct > 0
    BarFill.Size = UDim2.fromScale(pct, 1)

    if Runtime.HasBadge or st.BadgeAwarded == true then
        BadgeStatusLbl.Text = "BADGE: OWNED"
        BadgeStatusLbl.TextColor3 = Theme.Colors.Green
    elseif step > 1 then
        BadgeStatusLbl.Text = "BADGE: CLAIMABLE!"
        BadgeStatusLbl.TextColor3 = Theme.Colors.Gold
    else
        BadgeStatusLbl.Text = "BADGE: LOCKED"
        BadgeStatusLbl.TextColor3 = Theme.Colors.Dim
    end

    StatusLine.Text = "STATUS: " .. tostring(Runtime.StatusText)
    MatchLine.Text = string.format("PLACE: %s | %s", tostring(Runtime.PlaceLabel), tostring(Runtime.MatchLabel))
end

-- Main Automation Loop
trackThread(task.spawn(function()
    while Runtime.Alive do
        local okTick, errTick = pcall(function()
            refreshBadgeOwnership(false)

            local placeName = "Unknown"
            if Mods.PlaceUtilities and Mods.PlaceUtilities.CurrentPlace then
                placeName = tostring(Mods.PlaceUtilities.CurrentPlace)
            end
            if placeName == "Unknown" then
                local pid = game.PlaceId
                if pid == 93904768517418 or pid == 106313794065284 then
                    placeName = "MainGame"
                elseif pid == 101271234790940 or pid == 108857569970054 then
                    placeName = "ThePark"
                elseif pid == 103071471541874 then
                    placeName = "Tutorial"
                end
            end
            if isInTutorial() then
                placeName = "Tutorial"
            end
            Runtime.PlaceLabel = placeName

            tryAutoClaimBadge()

            if Runtime.HasBadge or (Runtime.EventState and Runtime.EventState.BadgeAwarded == true) then
                Runtime.StatusText = "COMPLETE! Champions Belt Unlocked in Hub"
                Runtime.MatchLabel = "Badge Earned (45361759079869)"
                updateUiDisplay()
                return
            end

            if not Settings.AutoFarm then
                Runtime.StatusText = "Paused (Toggle Auto Farm ON)"
                updateUiDisplay()
                return
            end

            if isInTutorial() then
                Runtime.MatchLabel = "Tutorial Place"
                if Settings.AutoLeaveTutorial then
                    handleTutorialExit()
                else
                    Runtime.StatusText = "In Tutorial (Auto Skip OFF)"
                end
                updateUiDisplay()
                return
            end

            local pc = Mods.Character and Mods.Character.GetPlayerCharacter and Mods.Character.GetPlayerCharacter()
            local match = pc and pc.GetMatch and pc:GetMatch()

            if match then
                stepMatchGameplay(pc, match)
            else
                Runtime.WasHoldingBall = false
                if Settings.AutoQueueMatch then
                    if placeName == "MainGame" then
                        Runtime.StatusText = "Lobby: Waiting for 5v5 Match..."
                        handleMainGameLobby()
                    elseif placeName == "ThePark" then
                        Runtime.StatusText = "Park: Seeking Available Court..."
                        handleParkQueue(pc)
                    else
                        Runtime.StatusText = "Place: " .. placeName .. " (Idle)"
                    end
                else
                    Runtime.StatusText = "Waiting for Match (Auto Queue OFF)"
                end
            end

            updateUiDisplay()
        end)

        if not okTick then
            Runtime.StatusText = "Recovered from error"
            warn(string.format("[%s] Tick error: %s", SCRIPT_ID, tostring(errTick)))
        end

        task.wait(0.08)
    end
end))

print(string.format("[%s] Loaded successfully! PlaceId=%s GameId=%s", SCRIPT_ID, tostring(game.PlaceId), tostring(game.GameId)))
