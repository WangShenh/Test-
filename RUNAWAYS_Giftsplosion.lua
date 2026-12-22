--[[
    RUNAWAYS — Giftsplosion 2026 Free UGC Automation Hub
    Credit: @FhriiXPloit (YouTube)
    Target: [🎁] RUNAWAYS [beta] (GameId 7585140258)
      - Lobby PlaceId: 118418618261207
      - GAME [XMAS] PlaceId: 140037534872382
    Qualifying Reward:
      - Badge 2909661780015839 ("Giftsplosion: RUNAWAYS" — Defeat 3rd boss in XMAS Event Mode)
        -> Unlocks Free UGC Back Accessory: RUNAWAY Bag-o-Cash
      - Optional Secondary Badge 3184668166824495 ("Defeated Christmas" — Defeat all 10 bosses)
]]

local SCRIPT_ID = "__RUNAWAYS_GIFTSPLOSION_CLEANUP__"
local GUI_NAME = "RunawaysGiftsplosionUGC_FhriiXPloit"
local SETTINGS_FILE = "RUNAWAYS_Giftsplosion_UGC_Settings.json"

local GAME_ID = 7585140258
local LOBBY_PLACE_ID = 118418618261207
local XMAS_PLACE_ID = 140037534872382
local BADGE_UGC_ID = 2909661780015839
local BADGE_ALL_ID = 3184668166824495

-- 1. Single-Instance Pre-Execution Teardown
if _G[SCRIPT_ID] and type(_G[SCRIPT_ID]) == "function" then
    pcall(_G[SCRIPT_ID])
    _G[SCRIPT_ID] = nil
    task.wait(0.1)
end

if game.GameId ~= GAME_ID then
    warn("[RUNAWAYS UGC] Wrong experience (GameId=" .. tostring(game.GameId) .. "). Expected " .. tostring(GAME_ID))
    return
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
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

-- 3. Settings & Persistence
local DefaultSettings = {
    AutoBossFarm = true,
    TargetBosses = 3,
    AutoJoinXmasFromLobby = true,
    AutoSkipIntro = true,
    AutoCollectPresents = false,
    AutoReplayOnDeath = true,
    AutoAntiAFK = true,
    HoverHeight = 85,
    DamagePerHit = 450,
    Minimized = false,
    PosX = nil,
    PosY = nil,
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
    local ok, raw = pcall(function()
        if isfile(SETTINGS_FILE) then
            return readfile(SETTINGS_FILE)
        end
        return nil
    end)
    if ok and type(raw) == "string" and #raw > 0 then
        local decOk, parsed = pcall(function()
            return HttpService:JSONDecode(raw)
        end)
        if decOk and type(parsed) == "table" then
            for k, defVal in pairs(DefaultSettings) do
                if parsed[k] ~= nil then
                    if defVal == nil or typeof(parsed[k]) == typeof(defVal) then
                        Settings[k] = parsed[k]
                    end
                end
            end
        end
    end
end

LoadSettings()
if Settings.TargetBosses ~= 3 and Settings.TargetBosses ~= 10 then
    Settings.TargetBosses = 3
end
Settings.HoverHeight = math.clamp(tonumber(Settings.HoverHeight) or 85, 45, 160)
Settings.DamagePerHit = math.clamp(tonumber(Settings.DamagePerHit) or 450, 50, 1000)
SaveSettings()

-- 4. Session State & Teardown Registry
local Session = {
    IsAlive = true,
    Connections = {},
    Instances = {},
    ScreenGui = nil,
    StateText = "Initializing...",
    BossStatusText = "No active boss",
    BossHpRatio = 0,
    BossHpText = "0 / 0",
    HasUgcBadge = false,
    HasAllBadge = false,
    LastBadgeCheck = 0,
    DefeatedCount = 0,
    ClearedArenas = {},
    LastClearedAlong = 0,
    ActionBusy = false,
    ReplayCooldownUntil = 0,
    LobbyJoinCooldownUntil = 0,
    HoverTarget = nil,
    CompletedReleased = false,
    FreefallDisabledHum = nil,
}

local function SafeConnect(signal, callback)
    if not signal then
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
        if not Session.IsAlive then
            return
        end
        local ok, err = pcall(fn)
        if not ok then
            warn("[RUNAWAYS UGC] Worker error:", err)
        end
    end)
end

local function GetCharParts()
    local char = LocalPlayer.Character
    if not char then
        return nil, nil, nil
    end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    return char, hrp, hum
end

local function SetFreefallEnabled(hum, enabled)
    if not (hum and hum.Parent) then
        return
    end
    pcall(function()
        hum:SetStateEnabled(Enum.HumanoidStateType.Freefall, enabled)
        if not enabled then
            Session.FreefallDisabledHum = hum
            if hum:GetState() == Enum.HumanoidStateType.Freefall then
                hum:ChangeState(Enum.HumanoidStateType.Running)
            end
        elseif Session.FreefallDisabledHum == hum then
            Session.FreefallDisabledHum = nil
        end
    end)
end

local function SafeGroundRelease()
    Session.HoverTarget = nil
    local char, hrp, hum = GetCharParts()
    local restoreHum = hum or Session.FreefallDisabledHum
    if not (char and hrp and hrp.Parent) then
        if restoreHum then
            SetFreefallEnabled(restoreHum, true)
        end
        return
    end
    pcall(function()
        SetFreefallEnabled(hum, false)
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        local ignore = { char }
        local fx = workspace:FindFirstChild("Effects")
        if fx then
            table.insert(ignore, fx)
        end
        params.FilterDescendantsInstances = ignore
        params.RespectCanCollide = true
        local origin = hrp.Position + Vector3.new(0, 5, 0)
        local hit = workspace:Raycast(origin, Vector3.new(0, -400, 0), params)
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        if hit then
            hrp.CFrame = CFrame.new(hit.Position + Vector3.new(0, 3.2, 0))
        end
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        hrp.Anchored = false
        if hum then
            hum:ChangeState(Enum.HumanoidStateType.Running)
        end
    end)
    if restoreHum then
        if Session.IsAlive then
            task.wait()
            if restoreHum.Parent then
                SetFreefallEnabled(restoreHum, true)
            end
        else
            task.delay(0.15, function()
                if restoreHum.Parent then
                    pcall(function()
                        restoreHum:SetStateEnabled(Enum.HumanoidStateType.Freefall, true)
                    end)
                end
            end)
        end
    end
end

local function HoverAt(pos)
    local _, hrp, hum = GetCharParts()
    if not (hrp and hrp.Parent) then
        return false
    end
    Session.HoverTarget = pos
    SetFreefallEnabled(hum, false)
    hrp.Anchored = false
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    hrp.CFrame = CFrame.new(pos)
    return true
end

SafeConnect(RunService.Heartbeat, function()
    if not Session.HoverTarget then
        return
    end
    local _, hrp, hum = GetCharParts()
    if hrp and hrp.Parent then
        SetFreefallEnabled(hum, false)
        hrp.Anchored = false
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        hrp.CFrame = CFrame.new(Session.HoverTarget)
    end
end)

local function CleanupSession()
    Session.IsAlive = false
    SafeGroundRelease()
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

-- 5. Sandboxed UI Root Probe (gethui -> CoreGui -> PlayerGui)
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
    local okCg, cg = pcall(game.GetService, game, "CoreGui")
    if okCg and IsUiRootAccessible(cg) then
        return cg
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

-- 6. FlowClient & Data References
local FlowClient = nil
local DataModule = nil
local PackagesModule = nil

local function EnsureFlowClient()
    if FlowClient then
        return FlowClient
    end
    local okFc, fc = pcall(function()
        return require(ReplicatedStorage:WaitForChild("FlowClient", 10))
    end)
    if okFc and type(fc) == "table" then
        FlowClient = fc
    end
    local okD, dm = pcall(function()
        return require(ReplicatedStorage:WaitForChild("Data", 10))
    end)
    if okD and type(dm) == "table" then
        DataModule = dm
    end
    local okP, pm = pcall(function()
        return require(ReplicatedStorage:WaitForChild("Packages", 10))
    end)
    if okP and type(pm) == "table" then
        PackagesModule = pm
    end
    return FlowClient
end

-- 7. Badge Verification
local function RefreshBadges(force)
    local now = os.clock()
    if not force and (now - Session.LastBadgeCheck) < 6 then
        return
    end
    Session.LastBadgeCheck = now
    local ok1, has1 = pcall(function()
        return BadgeService:UserHasBadgeAsync(LocalPlayer.UserId, BADGE_UGC_ID)
    end)
    if ok1 and type(has1) == "boolean" then
        Session.HasUgcBadge = has1
    end
    local ok2, has2 = pcall(function()
        return BadgeService:UserHasBadgeAsync(LocalPlayer.UserId, BADGE_ALL_ID)
    end)
    if ok2 and type(has2) == "boolean" then
        Session.HasAllBadge = has2
    end
end

local function IsTargetCompleted()
    if Settings.TargetBosses == 10 then
        return Session.HasAllBadge and Session.HasUgcBadge
    end
    return Session.HasUgcBadge
end

RefreshBadges(true)

-- 8. Game-Native GUI (RUNAWAYS Dark Carbon + Xmas Crimson / Gold / Green Theme)
local PALETTE = {
    WindowBg = Color3.fromRGB(7, 9, 12),        -- CreateLobby.Background
    CardBg = Color3.fromRGB(27, 31, 38),        -- CreateLobby QuickButton dark
    CardHover = Color3.fromRGB(38, 43, 52),
    BorderDark = Color3.fromRGB(48, 54, 66),
    AccentCrimson = Color3.fromRGB(188, 30, 30), -- Close button & Xmas sleigh crimson
    AccentCrimsonStroke = Color3.fromRGB(255, 65, 65),
    ActionGreen = Color3.fromRGB(81, 188, 0),   -- DailyRewards Claimable green
    AccentGold = Color3.fromRGB(255, 196, 45),  -- XmasLevel gold
    TextWhite = Color3.fromRGB(255, 255, 255),
    TextMuted = Color3.fromRGB(170, 178, 190),
    BarBg = Color3.fromRGB(0, 0, 0),
    CrimsonBar = Color3.fromRGB(255, 45, 45),
}

local FontBold, FontExtraBold
do
    local okF1, f1 = pcall(function()
        return Font.new("rbxassetid://12187373592", Enum.FontWeight.Bold)
    end)
    local okF2, f2 = pcall(function()
        return Font.new("rbxassetid://12187373592", Enum.FontWeight.ExtraBold)
    end)
    FontBold = (okF1 and f1) or Font.fromEnum(Enum.Font.GothamBold)
    FontExtraBold = (okF2 and f2) or Font.fromEnum(Enum.Font.GothamBlack)
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = GUI_NAME
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 100
local parentOk = pcall(function()
    ScreenGui.Parent = uiRoot
end)
if not parentOk or not ScreenGui.Parent then
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end
Session.ScreenGui = ScreenGui

local UIScale = Instance.new("UIScale")
UIScale.Scale = 1
UIScale.Parent = ScreenGui

local function UpdateResponsiveScale()
    local cam = workspace.CurrentCamera
    if not cam then
        return
    end
    local vp = cam.ViewportSize
    local scaleW = vp.X / 1280
    local scaleH = vp.Y / 720
    local s = math.clamp(math.min(scaleW, scaleH), 0.72, 1.15)
    if vp.X <= 820 then
        s = math.clamp(vp.X / 480, 0.7, 0.95)
    end
    UIScale.Scale = s
end

local FULL_HEIGHT = 486
local MIN_HEIGHT = 50
local WINDOW_WIDTH = 368

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.fromOffset(WINDOW_WIDTH, Settings.Minimized and MIN_HEIGHT or FULL_HEIGHT)
MainFrame.Position = UDim2.fromOffset(
    tonumber(Settings.PosX) or 28,
    tonumber(Settings.PosY) or 90
)
MainFrame.BackgroundColor3 = PALETTE.WindowBg
MainFrame.BackgroundTransparency = 0.075
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

local function ClampWindowPosition()
    local cam = workspace.CurrentCamera
    if not cam then
        return
    end
    local vp = cam.ViewportSize
    local scale = math.max(UIScale.Scale, 0.5)
    local maxX = math.max(8, math.floor(vp.X / scale) - WINDOW_WIDTH - 8)
    local curH = Settings.Minimized and MIN_HEIGHT or FULL_HEIGHT
    local maxY = math.max(8, math.floor(vp.Y / scale) - curH - 8)
    local nx = math.clamp(MainFrame.Position.X.Offset, 8, maxX)
    local ny = math.clamp(MainFrame.Position.Y.Offset, 8, maxY)
    MainFrame.Position = UDim2.fromOffset(nx, ny)
end

local ViewportConn = nil
local function BindCameraViewport()
    if ViewportConn then
        pcall(function()
            ViewportConn:Disconnect()
        end)
        ViewportConn = nil
    end
    UpdateResponsiveScale()
    ClampWindowPosition()
    local cam = workspace.CurrentCamera
    if cam then
        ViewportConn = SafeConnect(cam:GetPropertyChangedSignal("ViewportSize"), function()
            UpdateResponsiveScale()
            ClampWindowPosition()
        end)
    end
end

BindCameraViewport()
SafeConnect(workspace:GetPropertyChangedSignal("CurrentCamera"), BindCameraViewport)

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = PALETTE.BorderDark
MainStroke.Thickness = 1.5
MainStroke.Parent = MainFrame

local TopStripe = Instance.new("Frame")
TopStripe.Name = "TopStripe"
TopStripe.Size = UDim2.new(1, 0, 0, 3)
TopStripe.BackgroundColor3 = PALETTE.AccentCrimson
TopStripe.BorderSizePixel = 0
TopStripe.ZIndex = 5
TopStripe.Parent = MainFrame

-- Header (Draggable)
local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, MIN_HEIGHT)
Header.BackgroundTransparency = 1
Header.ZIndex = 3
Header.Parent = MainFrame

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -88, 0, 22)
TitleLabel.Position = UDim2.fromOffset(14, 7)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "RUNAWAYS // GIFTSPLOSION"
TitleLabel.TextColor3 = PALETTE.TextWhite
TitleLabel.TextSize = 15
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.FontFace = FontExtraBold
TitleLabel.ZIndex = 4
TitleLabel.Parent = Header

local TitleStroke = Instance.new("UIStroke")
TitleStroke.Color = PALETTE.BarBg
TitleStroke.Thickness = 1.2
TitleStroke.Parent = TitleLabel

local CreditLabel = Instance.new("TextLabel")
CreditLabel.Size = UDim2.new(1, -88, 0, 14)
CreditLabel.Position = UDim2.fromOffset(14, 29)
CreditLabel.BackgroundTransparency = 1
CreditLabel.Text = "Credit: @FhriiXPloit (YouTube)"
CreditLabel.TextColor3 = PALETTE.AccentGold
CreditLabel.TextSize = 11
CreditLabel.TextXAlignment = Enum.TextXAlignment.Left
CreditLabel.FontFace = FontBold
CreditLabel.ZIndex = 4
CreditLabel.Parent = Header

local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Name = "MinimizeBtn"
MinimizeBtn.Size = UDim2.fromOffset(28, 26)
MinimizeBtn.Position = UDim2.new(1, -68, 0.5, -13)
MinimizeBtn.BackgroundColor3 = PALETTE.CardBg
MinimizeBtn.Text = Settings.Minimized and "+" or "-"
MinimizeBtn.TextColor3 = PALETTE.TextWhite
MinimizeBtn.TextSize = 16
MinimizeBtn.FontFace = FontExtraBold
MinimizeBtn.AutoButtonColor = false
MinimizeBtn.ZIndex = 5
MinimizeBtn.Parent = Header

local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(0.22, 0)
MinCorner.Parent = MinimizeBtn

local MinStroke = Instance.new("UIStroke")
MinStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
MinStroke.Color = PALETTE.BorderDark
MinStroke.Thickness = 1
MinStroke.Parent = MinimizeBtn

local CloseBtn = Instance.new("TextButton")
CloseBtn.Name = "CloseBtn"
CloseBtn.Size = UDim2.fromOffset(28, 26)
CloseBtn.Position = UDim2.new(1, -34, 0.5, -13)
CloseBtn.BackgroundColor3 = PALETTE.AccentCrimson
CloseBtn.Text = "x"
CloseBtn.TextColor3 = PALETTE.TextWhite
CloseBtn.TextSize = 14
CloseBtn.FontFace = FontExtraBold
CloseBtn.AutoButtonColor = false
CloseBtn.ZIndex = 5
CloseBtn.Parent = Header

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0.22, 0)
CloseCorner.Parent = CloseBtn

local CloseStroke = Instance.new("UIStroke")
CloseStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
CloseStroke.Color = PALETTE.AccentCrimsonStroke
CloseStroke.Thickness = 1
CloseStroke.Parent = CloseBtn

-- Header Divider
local HeaderDivider = Instance.new("Frame")
HeaderDivider.Size = UDim2.new(1, -24, 0, 1)
HeaderDivider.Position = UDim2.fromOffset(12, MIN_HEIGHT - 1)
HeaderDivider.BackgroundColor3 = PALETTE.BorderDark
HeaderDivider.BackgroundTransparency = 0.35
HeaderDivider.BorderSizePixel = 0
HeaderDivider.ZIndex = 3
HeaderDivider.Parent = MainFrame

-- Content Container
local ContentFrame = Instance.new("Frame")
ContentFrame.Name = "ContentFrame"
ContentFrame.Size = UDim2.new(1, -20, 1, -(MIN_HEIGHT + 8))
ContentFrame.Position = UDim2.fromOffset(10, MIN_HEIGHT + 4)
ContentFrame.BackgroundTransparency = 1
ContentFrame.Visible = not Settings.Minimized
ContentFrame.ZIndex = 3
ContentFrame.Parent = MainFrame

local ContentLayout = Instance.new("UIListLayout")
ContentLayout.SortOrder = Enum.SortOrder.LayoutOrder
ContentLayout.Padding = UDim.new(0, 7)
ContentLayout.Parent = ContentFrame

-- Status Card (Native RUNAWAYS Progress & Boss Bar style)
local StatusCard = Instance.new("Frame")
StatusCard.Name = "StatusCard"
StatusCard.Size = UDim2.new(1, 0, 0, 118)
StatusCard.BackgroundColor3 = PALETTE.CardBg
StatusCard.BorderSizePixel = 0
StatusCard.LayoutOrder = 1
StatusCard.ZIndex = 3
StatusCard.Parent = ContentFrame

local StatusCorner = Instance.new("UICorner")
StatusCorner.CornerRadius = UDim.new(0, 9)
StatusCorner.Parent = StatusCard

local StatusStroke = Instance.new("UIStroke")
StatusStroke.Color = PALETTE.BorderDark
StatusStroke.Thickness = 1
StatusStroke.Parent = StatusCard

local StatusPad = Instance.new("UIPadding")
StatusPad.PaddingLeft = UDim.new(0, 10)
StatusPad.PaddingRight = UDim.new(0, 10)
StatusPad.PaddingTop = UDim.new(0, 7)
StatusPad.PaddingBottom = UDim.new(0, 7)
StatusPad.Parent = StatusCard

local StatusLayout = Instance.new("UIListLayout")
StatusLayout.SortOrder = Enum.SortOrder.LayoutOrder
StatusLayout.Padding = UDim.new(0, 4)
StatusLayout.Parent = StatusCard

local function MakeStatusLabel(order, text, color, size)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 0, 16)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = color or PALETTE.TextWhite
    lbl.TextSize = size or 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.FontFace = FontBold
    lbl.LayoutOrder = order
    lbl.ZIndex = 4
    lbl.Parent = StatusCard
    return lbl
end

local LblPlaceState = MakeStatusLabel(1, "Place: Checking...", PALETTE.AccentGold, 12)
local LblActionState = MakeStatusLabel(2, "Status: Initializing...", PALETTE.TextWhite, 12)
local LblBadgeState = MakeStatusLabel(3, "UGC Badge: Checking...", PALETTE.TextMuted, 12)

local function MakeBar(order, fillColor)
    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(1, 0, 0, 16)
    bg.BackgroundColor3 = PALETTE.BarBg
    bg.BackgroundTransparency = 0.4
    bg.BorderSizePixel = 0
    bg.LayoutOrder = order
    bg.ZIndex = 4
    bg.Parent = StatusCard

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(1, 0)
    c.Parent = bg

    local s = Instance.new("UIStroke")
    s.Color = PALETTE.BarBg
    s.Thickness = 2
    s.Parent = bg

    local fill = Instance.new("Frame")
    fill.Size = UDim2.fromScale(0, 1)
    fill.BackgroundColor3 = fillColor
    fill.BorderSizePixel = 0
    fill.ZIndex = 5
    fill.Parent = bg

    local fc = Instance.new("UICorner")
    fc.CornerRadius = UDim.new(1, 0)
    fc.Parent = fill

    local txt = Instance.new("TextLabel")
    txt.Size = UDim2.fromScale(1, 1)
    txt.BackgroundTransparency = 1
    txt.Text = ""
    txt.TextColor3 = PALETTE.TextWhite
    txt.TextSize = 11
    txt.FontFace = FontExtraBold
    txt.ZIndex = 6
    txt.Parent = bg

    local ts = Instance.new("UIStroke")
    ts.Color = PALETTE.BarBg
    ts.Thickness = 1.5
    ts.Parent = txt

    return bg, fill, txt
end

local _, StepFill, StepBarText = MakeBar(4, PALETTE.AccentGold)
local _, BossFill, BossBarText = MakeBar(5, PALETTE.CrimsonBar)

-- Toggle Builder (RUNAWAYS Green / Dark Pill Style)
local ToggleRefreshers = {}

local function MakeToggle(order, labelText, settingKey, onChanged)
    local row = Instance.new("TextButton")
    row.Name = "Toggle_" .. settingKey
    row.Size = UDim2.new(1, 0, 0, 32)
    row.BackgroundColor3 = PALETTE.CardBg
    row.Text = ""
    row.AutoButtonColor = false
    row.LayoutOrder = order
    row.ZIndex = 3
    row.Parent = ContentFrame

    local rc = Instance.new("UICorner")
    rc.CornerRadius = UDim.new(0, 8)
    rc.Parent = row

    local rs = Instance.new("UIStroke")
    rs.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    rs.Color = PALETTE.BorderDark
    rs.Thickness = 1
    rs.Parent = row

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -60, 1, 0)
    lbl.Position = UDim2.fromOffset(10, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = labelText
    lbl.TextColor3 = PALETTE.TextWhite
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.FontFace = FontBold
    lbl.ZIndex = 4
    lbl.Parent = row

    local pill = Instance.new("Frame")
    pill.Size = UDim2.fromOffset(42, 20)
    pill.Position = UDim2.new(1, -50, 0.5, -10)
    pill.BorderSizePixel = 0
    pill.ZIndex = 4
    pill.Parent = row

    local pc = Instance.new("UICorner")
    pc.CornerRadius = UDim.new(1, 0)
    pc.Parent = pill

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(14, 14)
    knob.BackgroundColor3 = PALETTE.TextWhite
    knob.BorderSizePixel = 0
    knob.ZIndex = 5
    knob.Parent = pill

    local kc = Instance.new("UICorner")
    kc.CornerRadius = UDim.new(1, 0)
    kc.Parent = knob

    local function RefreshVisual(instant)
        local enabled = Settings[settingKey] == true
        local targetColor = enabled and PALETTE.ActionGreen or Color3.fromRGB(48, 54, 66)
        local targetPos = enabled and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3)
        if instant then
            pill.BackgroundColor3 = targetColor
            knob.Position = targetPos
        else
            TweenService:Create(pill, TweenInfo.new(0.14, Enum.EasingStyle.Quad), { BackgroundColor3 = targetColor }):Play()
            TweenService:Create(knob, TweenInfo.new(0.14, Enum.EasingStyle.Quad), { Position = targetPos }):Play()
        end
    end

    ToggleRefreshers[settingKey] = RefreshVisual
    RefreshVisual(true)

    SafeConnect(row.Activated, function()
        Settings[settingKey] = not Settings[settingKey]
        RefreshVisual(false)
        SaveSettings()
        if onChanged then
            onChanged(Settings[settingKey])
        end
    end)

    return row
end

MakeToggle(2, "Auto Boss Farm (Safe Hover + Damage)", "AutoBossFarm", function(val)
    if not val then
        SafeGroundRelease()
        Session.StateText = "Paused by user"
    end
end)
MakeToggle(3, "Auto Join XMAS Mode (Lobby)", "AutoJoinXmasFromLobby")
MakeToggle(4, "Auto Collect Presents & Upgrade", "AutoCollectPresents")
MakeToggle(5, "Auto Replay on Death / EndScreen", "AutoReplayOnDeath")
MakeToggle(6, "Anti-AFK Protection", "AutoAntiAFK")

-- Target Mode Switcher Button (3 Bosses UGC vs 10 Bosses All)
local TargetModeBtn = Instance.new("TextButton")
TargetModeBtn.Name = "TargetModeBtn"
TargetModeBtn.Size = UDim2.new(1, 0, 0, 30)
TargetModeBtn.BackgroundColor3 = PALETTE.CardBg
TargetModeBtn.TextColor3 = PALETTE.AccentGold
TargetModeBtn.TextSize = 12
TargetModeBtn.FontFace = FontExtraBold
TargetModeBtn.AutoButtonColor = false
TargetModeBtn.LayoutOrder = 7
TargetModeBtn.ZIndex = 4
TargetModeBtn.Parent = ContentFrame

local TargetCorner = Instance.new("UICorner")
TargetCorner.CornerRadius = UDim.new(0, 8)
TargetCorner.Parent = TargetModeBtn

local TargetStroke = Instance.new("UIStroke")
TargetStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
TargetStroke.Color = PALETTE.AccentGold
TargetStroke.Thickness = 1
TargetStroke.Transparency = 0.4
TargetStroke.Parent = TargetModeBtn

local function UpdateTargetModeLabel()
    if Settings.TargetBosses == 10 then
        TargetModeBtn.Text = "Goal: 10 Bosses (Both Badges) [Click to Switch]"
    else
        TargetModeBtn.Text = "Goal: 3 Bosses (Free UGC Badge) [Click to Switch]"
    end
end
UpdateTargetModeLabel()

SafeConnect(TargetModeBtn.Activated, function()
    Settings.TargetBosses = (Settings.TargetBosses == 3) and 10 or 3
    UpdateTargetModeLabel()
    SaveSettings()
end)

-- Action Buttons Grid
local function MakeActionRow(order)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 32)
    row.BackgroundTransparency = 1
    row.LayoutOrder = order
    row.ZIndex = 3
    row.Parent = ContentFrame

    local layout = Instance.new("UIListLayout")
    layout.FillDirection = Enum.FillDirection.Horizontal
    layout.Padding = UDim.new(0, 8)
    layout.Parent = row
    return row
end

local function MakeActionButton(parent, name, text, bgColor, strokeColor, textColor, callback)
    local btn = Instance.new("TextButton")
    btn.Name = name
    btn.Size = UDim2.new(0.5, -4, 1, 0)
    btn.BackgroundColor3 = bgColor
    btn.Text = text
    btn.TextColor3 = textColor or PALETTE.TextWhite
    btn.TextSize = 12
    btn.FontFace = FontExtraBold
    btn.AutoButtonColor = true
    btn.ZIndex = 4
    btn.Parent = parent

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0.2, 0)
    c.Parent = btn

    local s = Instance.new("UIStroke")
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Color = strokeColor or PALETTE.BorderDark
    s.Thickness = 1.2
    s.Parent = btn

    local ts = Instance.new("UIStroke")
    ts.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
    ts.Color = PALETTE.BarBg
    ts.Thickness = 1.2
    ts.Parent = btn

    SafeConnect(btn.Activated, function()
        SafeSpawn(callback)
    end)
    return btn
end

local Row1 = MakeActionRow(8)
local Row2 = MakeActionRow(9)

-- Minimize & Dragging
local function ApplyMinimized(instant)
    local isMin = Settings.Minimized == true
    MinimizeBtn.Text = isMin and "+" or "-"
    local targetSize = UDim2.fromOffset(WINDOW_WIDTH, isMin and MIN_HEIGHT or FULL_HEIGHT)
    ContentFrame.Visible = not isMin
    if instant then
        MainFrame.Size = targetSize
    else
        TweenService:Create(MainFrame, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = targetSize,
        }):Play()
    end
end

ApplyMinimized(true)

SafeConnect(MinimizeBtn.Activated, function()
    Settings.Minimized = not Settings.Minimized
    ApplyMinimized(false)
    SaveSettings()
end)

SafeConnect(CloseBtn.Activated, function()
    CleanupSession()
end)

do
    local dragging = false
    local dragInput = nil
    local dragStart = nil
    local startPos = nil

    SafeConnect(Header.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = MainFrame.Position
            dragInput = input
        end
    end)

    SafeConnect(UserInputService.InputChanged, function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            local scale = math.max(UIScale.Scale, 0.5)
            local nx = math.round(startPos.X.Offset + delta.X / scale)
            local ny = math.round(startPos.Y.Offset + delta.Y / scale)
            MainFrame.Position = UDim2.fromOffset(nx, ny)
        end
    end)

    SafeConnect(UserInputService.InputEnded, function(input)
        if dragging and input == dragInput then
            dragging = false
            ClampWindowPosition()
            Settings.PosX = MainFrame.Position.X.Offset
            Settings.PosY = MainFrame.Position.Y.Offset
            SaveSettings()
        end
    end)
end

-- 9. Gameplay Automation Modules

-- A. Anti-AFK
SafeConnect(LocalPlayer.Idled, function()
    if Settings.AutoAntiAFK then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end)

-- B. Lobby Module (Join XMAS Solo Run)
local function FindAvailableXmasLot()
    local lobbies = workspace:FindFirstChild("Lobbies")
    local xmasLots = lobbies and lobbies:FindFirstChild("XmasLots")
    if not xmasLots then
        return nil
    end
    for _, lot in ipairs(xmasLots:GetChildren()) do
        for _, d in ipairs(lot:GetDescendants()) do
            if d:IsA("TextLabel") and string.find(string.upper(d.Text), "AVAILABLE") then
                return lot
            end
        end
    end
    return nil
end

local function JoinXmasSoloFromLobby()
    if game.PlaceId ~= LOBBY_PLACE_ID then
        return false, "Not in Lobby"
    end
    if os.clock() < Session.LobbyJoinCooldownUntil then
        return false, "Lobby cooldown"
    end
    local fc = EnsureFlowClient()
    if not (fc and fc.LobbyServer and DataModule and PackagesModule) then
        return false, "FlowClient not ready"
    end
    local _, hrp = GetCharParts()
    if not hrp then
        return false, "No HumanoidRootPart"
    end
    local lot = FindAvailableXmasLot()
    if not lot then
        return false, "No available XMAS lot"
    end
    local spawnPart = lot:FindFirstChild("Spawn") or lot:FindFirstChild("Fade") or lot:FindFirstChildWhichIsA("BasePart")
    if not spawnPart then
        return false, "Lot has no BasePart"
    end

    Session.LobbyJoinCooldownUntil = os.clock() + 8
    Session.StateText = "Joining XMAS lobby lot..."
    hrp.CFrame = CFrame.new(spawnPart.Position + Vector3.new(0, 3, 0))
    task.wait(0.9)

    local mods = PackagesModule.ModifierSet.fromPreset(DataModule.GameModifiers.DefaultPreset)
    local okC, errC = pcall(function()
        fc.LobbyServer.create({
            maxPlayers = 1,
            permissions = "All",
            car = nil,
            gameMode = "xmas",
            modifiers = mods,
        })
    end)
    if not okC then
        return false, "LobbyServer.create failed: " .. tostring(errC)
    end
    task.wait(0.8)
    local okS, errS = pcall(function()
        fc.LobbyServer.startNow()
    end)
    if not okS then
        return false, "LobbyServer.startNow failed: " .. tostring(errS)
    end
    Session.StateText = "Teleporting to GAME [XMAS]..."
    return true, "Joined XMAS"
end

-- C. Presents & Upgrade Helper
local function PickBestUpgradeChoice()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local hud = pg and pg:FindFirstChild("HudGui")
    if not hud then
        return 1
    end
    local bestIdx, bestScore = 1, -1
    for i = 1, 3 do
        local choice = hud:FindFirstChild("Choice" .. i, true)
        if choice then
            local kindLbl = choice:FindFirstChild("Kind")
            local titleLbl = choice:FindFirstChild("Label")
            local kind = kindLbl and string.upper(kindLbl.Text) or ""
            local title = titleLbl and string.upper(titleLbl.Text) or ""
            local score = 1
            if string.find(kind, "WEAPON") then
                score = 100
            elseif string.find(title, "HEALTH") or string.find(title, "LIFE STEAL") then
                score = 50
            elseif string.find(title, "GUN") or string.find(title, "FIRE RATE") then
                score = 40
            elseif string.find(kind, "PRESENT") then
                score = 10
            end
            if score > bestScore then
                bestScore = score
                bestIdx = i
            end
        end
    end
    return bestIdx
end

local function DrainLevelUps(fc)
    for _ = 1, 8 do
        if not Session.IsAlive then
            break
        end
        local ready = LocalPlayer:GetAttribute("XmasLevelReady") == true
        local offer = LocalPlayer:GetAttribute("XmasOfferOpen") == true
        if not (ready or offer) then
            break
        end
        if ready then
            local _, hrp, hum = GetCharParts()
            local pawn = workspace:FindFirstChild("PawnShopGuy")
            local pRoot = pawn and pawn:FindFirstChild("HumanoidRootPart")
            if hrp and hum and hum.Health > 0 and pRoot and (pRoot.Position - hrp.Position).Magnitude > 10 then
                Session.HoverTarget = nil
                SetFreefallEnabled(hum, false)
                hrp.Anchored = false
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
                hrp.CFrame = CFrame.lookAt(pRoot.Position + Vector3.new(0, 0, 6), pRoot.Position)
                task.wait(0.25)
            end
            pcall(function()
                fc.XmasPawnGuy.LevelUp()
            end)
            task.wait(0.45)
        end
        if LocalPlayer:GetAttribute("XmasOfferOpen") == true then
            local idx = PickBestUpgradeChoice()
            pcall(function()
                fc.XmasUpgrades.Pick(idx)
            end)
            task.wait(0.35)
        end
    end
end

local function TryCollectPresentsAndUpgrade(isManual)
    if game.PlaceId ~= XMAS_PLACE_ID then
        return false
    end
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local endFrame = pg and pg:FindFirstChild("EndFrame")
    if endFrame and endFrame.Enabled then
        return false
    end
    local fc = EnsureFlowClient()
    local _, hrp, hum = GetCharParts()
    if not (fc and hrp and hum and hum.Health > 0) then
        return false
    end

    DrainLevelUps(fc)

    local count = tonumber(LocalPlayer:GetAttribute("XmasPresentCount")) or 0
    local cap = tonumber(LocalPlayer:GetAttribute("XmasPresentCapacity")) or 10

    if count < cap then
        local sg = workspace:FindFirstChild("XmasStartGiftsLocal")
        if sg then
            local startList = {}
            for _, g in ipairs(sg:GetChildren()) do
                if g:IsA("PVInstance") then
                    table.insert(startList, { inst = g, pos = g:GetPivot().Position })
                end
            end
            table.sort(startList, function(a, b)
                return (a.pos - hrp.Position).Magnitude < (b.pos - hrp.Position).Magnitude
            end)
            for _, item in ipairs(startList) do
                if not Session.IsAlive or (tonumber(LocalPlayer:GetAttribute("XmasPresentCount")) or 0) >= cap then
                    break
                end
                if item.inst:IsDescendantOf(workspace) then
                    HoverAt(item.pos + Vector3.new(0, 2, 0))
                    task.wait(0.22)
                end
            end
        end

        local presentList = {}
        for _, p in ipairs(CollectionService:GetTagged("XmasPresent")) do
            if p:IsA("PVInstance") and p:IsDescendantOf(workspace) then
                table.insert(presentList, { inst = p, pos = p:GetPivot().Position })
            end
        end
        table.sort(presentList, function(a, b)
            return (a.pos - hrp.Position).Magnitude < (b.pos - hrp.Position).Magnitude
        end)
        for _, item in ipairs(presentList) do
            if not Session.IsAlive or (tonumber(LocalPlayer:GetAttribute("XmasPresentCount")) or 0) >= cap then
                break
            end
            if item.inst:IsDescendantOf(workspace) then
                HoverAt(item.pos + Vector3.new(0, 2, 0))
                task.wait(0.22)
            end
        end
    end

    local newCount = tonumber(LocalPlayer:GetAttribute("XmasPresentCount")) or 0
    local pawn = workspace:FindFirstChild("PawnShopGuy")
    if newCount > 0 and pawn and pawn:FindFirstChild("HumanoidRootPart") then
        local pPos = pawn.HumanoidRootPart.Position
        local cam = workspace.CurrentCamera
        local prevCamType = cam and cam.CameraType or nil
        local prevCamCF = cam and cam.CFrame or nil
        Session.HoverTarget = nil
        SetFreefallEnabled(hum, false)
        hrp.Anchored = false
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        hrp.CFrame = CFrame.lookAt(pPos + Vector3.new(0, 0, 6), pPos)
        local t0 = os.clock()
        local lastCount = newCount
        local lastProgressTime = t0
        while Session.IsAlive do
            local cur = tonumber(LocalPlayer:GetAttribute("XmasPresentCount")) or 0
            if cur <= 0 or (os.clock() - t0) >= 12 or (os.clock() - lastProgressTime) >= 2.8 then
                break
            end
            if cur < lastCount then
                lastCount = cur
                lastProgressTime = os.clock()
            end
            if cam then
                pcall(function()
                    cam.CameraType = Enum.CameraType.Scriptable
                    cam.CFrame = CFrame.lookAt(pPos + Vector3.new(0, 3, 7), pPos + Vector3.new(0, 1, 0))
                end)
            end
            pcall(function()
                fc.XmasPawnGuy.Watching(true)
            end)
            task.wait(0.2)
        end
        if cam and prevCamType and prevCamCF then
            pcall(function()
                cam.CameraType = prevCamType
                cam.CFrame = prevCamCF
            end)
        end
        pcall(function()
            fc.XmasPawnGuy.Watching(false)
        end)
    end

    DrainLevelUps(fc)

    if isManual or not Settings.AutoBossFarm then
        SafeGroundRelease()
    end
    return true
end

-- D. XMAS Boss Combat & Arena Progression
local function GetAliveBoss()
    for _, b in ipairs(CollectionService:GetTagged("XmasBoss")) do
        if b:IsA("Model") and b:IsDescendantOf(workspace) then
            local hum = b:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                return b, hum, b:FindFirstChild("HumanoidRootPart")
            end
        end
    end
    return nil, nil, nil
end

local function FindNextUnclearedArena(rp)
    local buildings = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Buildings")
    if not buildings then
        return nil, nil
    end
    local bestArena, bestAlong = nil, math.huge
    for _, b in ipairs(buildings:GetChildren()) do
        if b.Name == "BossArena" and not Session.ClearedArenas[b] then
            local along = rp.Along(b:GetPivot().Position)
            if along > Session.LastClearedAlong + 500 and along < bestAlong then
                bestAlong = along
                bestArena = b
            end
        end
    end
    return bestArena, bestArena and bestAlong or nil
end

local function MarkNearestArenaCleared(rp, pos)
    local buildings = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Buildings")
    if not buildings then
        return
    end
    local refAlong = rp.Along(pos)
    for _, b in ipairs(buildings:GetChildren()) do
        if b.Name == "BossArena" then
            local aAlong = rp.Along(b:GetPivot().Position)
            if math.abs(aAlong - refAlong) < 1600 then
                Session.ClearedArenas[b] = true
                if aAlong > Session.LastClearedAlong then
                    Session.LastClearedAlong = aAlong
                end
            end
        end
    end
end

local function FightActiveBoss(fc, rp)
    local boss, bHum, bRoot = GetAliveBoss()
    if not (boss and bHum) then
        return false
    end

    local bossName = tostring(boss:GetAttribute("XmasBossName") or boss.Name)
    local bossStep = tonumber(boss:GetAttribute("XmasBoss")) or (Session.DefeatedCount + 1)

    while Session.IsAlive and Settings.AutoBossFarm and not Session.ActionBusy and not IsTargetCompleted() and boss:IsDescendantOf(workspace) and bHum.Health > 0 do
        bRoot = boss:FindFirstChild("HumanoidRootPart") or boss.PrimaryPart
        if bRoot then
            HoverAt(bRoot.Position + Vector3.new(0, Settings.HoverHeight, 0))
        end

        local falling = boss:GetAttribute("XmasBossFalling") == true
        local maxHp = math.max(bHum.MaxHealth, 1)
        Session.BossHpRatio = math.clamp(bHum.Health / maxHp, 0, 1)
        Session.BossHpText = string.format("%s (#%d) — %d / %d", bossName, bossStep, math.ceil(bHum.Health), math.ceil(maxHp))
        Session.BossStatusText = Session.BossHpText

        if falling then
            Session.StateText = string.format("Boss #%d (%s) landing...", bossStep, bossName)
            task.wait(0.2)
        else
            Session.StateText = string.format("Attacking Boss #%d: %s", bossStep, bossName)
            local dmg = math.min(Settings.DamagePerHit, bHum.Health)
            pcall(function()
                fc.NPCs.Damage(bHum, dmg)
            end)
            task.wait(0.14)
        end
    end

    if (not boss:IsDescendantOf(workspace)) or bHum.Health <= 0 then
        Session.DefeatedCount = math.max(Session.DefeatedCount, bossStep)
        Session.BossHpRatio = 0
        Session.BossHpText = string.format("Defeated #%d: %s", bossStep, bossName)
        Session.BossStatusText = Session.BossHpText
        local refPos = bRoot and bRoot.Position or (GetCharParts() and select(2, GetCharParts()).Position)
        if refPos then
            MarkNearestArenaCleared(rp, refPos)
        end
        task.wait(1.2)
        RefreshBadges(true)
        if IsTargetCompleted() then
            Session.CompletedReleased = true
            SafeGroundRelease()
            Session.StateText = "COMPLETE! Badge verified owned."
        end
        return true
    end
    return false
end

local function StepXmasAutomation()
    if game.PlaceId ~= XMAS_PLACE_ID then
        return
    end
    if Session.ActionBusy then
        task.wait(0.2)
        return
    end
    local fc = EnsureFlowClient()
    if not (fc and fc.RoadProgressClient and fc.NPCs) then
        Session.StateText = "Waiting for FlowClient..."
        task.wait(0.5)
        return
    end

    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local endFrame = pg and pg:FindFirstChild("EndFrame")
    if endFrame and endFrame.Enabled then
        if Settings.AutoReplayOnDeath and not IsTargetCompleted() and os.clock() >= Session.ReplayCooldownUntil then
            Session.ReplayCooldownUntil = os.clock() + 10
            Session.StateText = "Run ended — triggering Replay..."
            pcall(function()
                fc.GameManager.Replay()
            end)
            task.delay(5, function()
                if Session.IsAlive and pg:FindFirstChild("EndFrame") and pg.EndFrame.Enabled then
                    pcall(function()
                        fc.GameManager.BackToLobby()
                    end)
                end
            end)
        else
            Session.StateText = "Run ended (EndFrame visible)"
        end
        task.wait(1.0)
        return
    else
        Session.ReplayCooldownUntil = 0
    end

    local skipGui = pg and pg:FindFirstChild("XmasIntroCutsceneSkip")
    if Settings.AutoSkipIntro and skipGui and skipGui.Enabled and fc.IntroCutsceneServer then
        Session.StateText = "Skipping Xmas intro cutscene..."
        pcall(function()
            fc.IntroCutsceneServer.SkipVote()
        end)
        task.wait(0.8)
    end

    local rp = fc.RoadProgressClient
    if not rp.IsReady() then
        Session.StateText = "Waiting for RoadProgressClient..."
        rp.WaitReady()
    end

    local _, hrp, hum = GetCharParts()
    if not (hrp and hum and hum.Health > 0) then
        Session.StateText = "Waiting for character respawn..."
        task.wait(0.5)
        return
    end

    -- Priority 1: Fight active boss if already spawned
    local activeBoss = GetAliveBoss()
    if activeBoss then
        FightActiveBoss(fc, rp)
        return
    end

    -- Priority 2: Optional early present collection & upgrade before moving forward
    if Settings.AutoCollectPresents and (tonumber(LocalPlayer:GetAttribute("XmasLevel")) or 1) < 2 and Session.DefeatedCount == 0 then
        Session.StateText = "Collecting starter presents..."
        TryCollectPresentsAndUpgrade(false)
    end

    -- Priority 3: Locate or stream in next uncleared BossArena
    local arena, arenaAlong = FindNextUnclearedArena(rp)
    if not arena then
        local curAlong = math.max(rp.Along(hrp.Position), Session.LastClearedAlong + 450)
        local totalRoad = rp.Total()
        if curAlong >= totalRoad - 100 then
            Session.StateText = "Reached end of road; resetting along scan..."
            Session.LastClearedAlong = 0
            task.wait(1.0)
            return
        end
        local nextAlong = math.min(curAlong + 550, totalRoad)
        local probePos = rp.PositionAt(nextAlong, 2003 + Settings.HoverHeight)
        if probePos then
            Session.StateText = string.format("Scanning road for Boss #%d (along %.0f)...", Session.DefeatedCount + 1, nextAlong)
            HoverAt(probePos)
        end
        task.wait(0.45)
        return
    end

    -- Priority 4: Trigger BossArena spawn (touch road unanchored inside arena briefly, then hover safely)
    for _, offset in ipairs({ 320, 520, 720 }) do
        if not Session.IsAlive or not Settings.AutoBossFarm or Session.ActionBusy then
            return
        end
        local touchPos = rp.PositionAt(arenaAlong + offset, 2003)
        local safePos = rp.PositionAt(arenaAlong + offset, 2003 + Settings.HoverHeight)
        if touchPos and safePos then
            Session.StateText = string.format("Triggering Boss #%d arena (offset +%d)...", Session.DefeatedCount + 1, offset)
            Session.HoverTarget = nil
            SetFreefallEnabled(hum, false)
            hrp.Anchored = false
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            hrp.CFrame = CFrame.new(touchPos)
            local touchStart = os.clock()
            while Session.IsAlive and Settings.AutoBossFarm and not Session.ActionBusy and not IsTargetCompleted() and (os.clock() - touchStart) < 0.75 do
                if GetAliveBoss() then
                    break
                end
                task.wait(0.15)
            end
            HoverAt(safePos)

            local t0 = os.clock()
            while Session.IsAlive and Settings.AutoBossFarm and not Session.ActionBusy and not IsTargetCompleted() and (os.clock() - t0) < 6.5 do
                local b = GetAliveBoss()
                if b then
                    FightActiveBoss(fc, rp)
                    return
                end
                HoverAt(safePos)
                task.wait(0.25)
            end
        end
    end

    -- If no boss spawned after all 3 offsets, mark arena cleared so we advance forward
    Session.ClearedArenas[arena] = true
    if arenaAlong > Session.LastClearedAlong then
        Session.LastClearedAlong = arenaAlong
    end
end

-- 10. Wire Manual Action Buttons
MakeActionButton(Row1, "Btn_JoinOrReplay", "Join XMAS / Lobby", PALETTE.ActionGreen, PALETTE.BorderDark, PALETTE.BarBg, function()
    if Session.ActionBusy then
        return
    end
    Session.ActionBusy = true
    if game.PlaceId == LOBBY_PLACE_ID then
        local ok, msg = JoinXmasSoloFromLobby()
        Session.StateText = ok and msg or ("Join: " .. msg)
    elseif game.PlaceId == XMAS_PLACE_ID then
        local fc = EnsureFlowClient()
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        local endFrame = pg and pg:FindFirstChild("EndFrame")
        if fc and fc.GameManager then
            if endFrame and endFrame.Enabled then
                Session.StateText = "Replaying XMAS run..."
                pcall(function()
                    fc.GameManager.Replay()
                end)
            else
                SafeGroundRelease()
                Session.StateText = "Returning to Lobby..."
                pcall(function()
                    fc.GameManager.BackToLobby()
                end)
            end
        end
    end
    Session.ActionBusy = false
end)

MakeActionButton(Row1, "Btn_CollectGifts", "Collect & Sell Gifts", PALETTE.CardHover, PALETTE.BorderDark, PALETTE.TextWhite, function()
    if Session.ActionBusy then
        return
    end
    Session.ActionBusy = true
    if game.PlaceId == XMAS_PLACE_ID then
        Session.StateText = "Collecting presents..."
        TryCollectPresentsAndUpgrade(true)
        Session.StateText = "Present cycle finished"
    else
        Session.StateText = "Only available in GAME [XMAS]"
    end
    Session.ActionBusy = false
end)

MakeActionButton(Row2, "Btn_RefreshBadge", "Refresh Badge Status", PALETTE.CardHover, PALETTE.AccentGold, PALETTE.AccentGold, function()
    RefreshBadges(true)
    Session.StateText = Session.HasUgcBadge and "UGC Badge OWNED!" or "UGC Badge not yet owned"
end)

MakeActionButton(Row2, "Btn_SafeUnanchor", "Safe Unanchor", PALETTE.AccentCrimson, PALETTE.AccentCrimsonStroke, PALETTE.TextWhite, function()
    Settings.AutoBossFarm = false
    if ToggleRefreshers.AutoBossFarm then
        ToggleRefreshers.AutoBossFarm(false)
    end
    SaveSettings()
    SafeGroundRelease()
    Session.StateText = "Released safely to ground"
end)

-- 11. Main Automation Loop & UI Sync Loop
SafeSpawn(function()
    while Session.IsAlive do
        RefreshBadges(false)
        if IsTargetCompleted() then
            if not Session.CompletedReleased then
                Session.CompletedReleased = true
                SafeGroundRelease()
            end
            Session.StateText = "GOAL REACHED! Badge verified."
            task.wait(1.5)
        else
            Session.CompletedReleased = false
            if game.PlaceId == LOBBY_PLACE_ID then
                if Settings.AutoJoinXmasFromLobby then
                    local ok, msg = JoinXmasSoloFromLobby()
                    if not ok then
                        Session.StateText = "Lobby: " .. tostring(msg)
                    end
                else
                    Session.StateText = "In Lobby (Auto Join OFF)"
                end
                task.wait(1.5)
            elseif game.PlaceId == XMAS_PLACE_ID then
                if Settings.AutoBossFarm then
                    StepXmasAutomation()
                else
                    Session.StateText = "In GAME [XMAS] (Paused)"
                    task.wait(0.5)
                end
            else
                Session.StateText = "Unsupported PlaceId: " .. tostring(game.PlaceId)
                task.wait(2.0)
            end
        end
    end
end)

SafeSpawn(function()
    while Session.IsAlive do
        local placeStr = (game.PlaceId == LOBBY_PLACE_ID and "LOBBY")
            or (game.PlaceId == XMAS_PLACE_ID and "GAME [XMAS]")
            or ("Place " .. tostring(game.PlaceId))
        local _, _, hum = GetCharParts()
        local hpStr = hum and string.format("%d HP", math.ceil(hum.Health)) or "N/A"
        LblPlaceState.Text = string.format("Mode: %s  |  Player: %s", placeStr, hpStr)
        LblActionState.Text = "Status: " .. tostring(Session.StateText)

        local ugcTag = Session.HasUgcBadge and "OWNED" or "NOT OWNED"
        local allTag = Session.HasAllBadge and "OWNED" or "NO"
        LblBadgeState.Text = string.format("UGC Badge (3 Bosses): %s  |  10 Bosses: %s", ugcTag, allTag)
        LblBadgeState.TextColor3 = Session.HasUgcBadge and PALETTE.ActionGreen or PALETTE.TextMuted

        local goal = math.max(Settings.TargetBosses, 1)
        local displayCount = Session.DefeatedCount
        local completedForGoal = (goal == 3 and Session.HasUgcBadge) or (goal == 10 and Session.HasAllBadge)
        if completedForGoal then
            displayCount = math.max(displayCount, goal)
        end
        local prog = completedForGoal and 1 or math.clamp(displayCount / goal, 0, 1)
        StepFill.Size = UDim2.fromScale(prog, 1)
        StepBarText.Text = string.format("Boss Progress: %d / %d", displayCount, goal)

        BossFill.Size = UDim2.fromScale(math.clamp(Session.BossHpRatio, 0, 1), 1)
        BossBarText.Text = Session.BossHpText

        task.wait(0.2)
    end
end)
