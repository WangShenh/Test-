-- Dress To Impress | Giftsplosion Event (Lana Shoulder Doll Free UGC) Automation
-- Credit: @FhriiXPloit on YouTube

local BadgeService = game:GetService("BadgeService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    LocalPlayer = Players.PlayerAdded:Wait()
end

local GAME_ID = 5203828273
local BADGE_GIFTSPLOSION = 4028155095116150
local REWARD_NAME = "Lana Shoulder Doll"
local SETTINGS_FILE = "dti_giftsplosion_ugc_settings.json"
local SCRIPT_FILE = "dress_to_impress_giftsplosion_ugc.lua"
local GUI_NAME = "DTI_Giftsplosion_UGC_UI"
local INSTANCE_KEY = "DTI_Giftsplosion_UGC_ActiveInstance"

local PLACE_IDS = table.freeze({
    W2024_LOBBY = 75162152842511,
    W2024_PART1 = 91871924599325,
    W2024_PART2 = 101385542053286,
    W2024_PART3 = 129371234022752,
})

local MAIN_PLACE_SET = table.freeze({
    [110125451314286] = true, -- Classic
    [15101393044] = true,     -- Regular
    [17481176031] = true,     -- Freeplay
    [134615726608029] = true, -- QuickPlay
    [15642262165] = true,     -- VIP
    [15642275269] = true,     -- Pro
    [89606894431558] = true,  -- Master
})

local LANES = table.freeze({ -75, -60, -45, -30, -15, 0, 15, 30, 45, 60, 75 })

local THEME = table.freeze({
    Font = Enum.Font.FredokaOne,
    PanelBg = Color3.fromRGB(255, 165, 219),
    GradTop = Color3.fromRGB(255, 215, 235),
    GradMid = Color3.fromRGB(255, 165, 219),
    GradBot = Color3.fromRGB(245, 141, 201),
    HeaderA = Color3.fromRGB(254, 47, 140),
    HeaderB = Color3.fromRGB(254, 145, 194),
    CardBg = Color3.fromRGB(255, 245, 250),
    StrokeWhite = Color3.fromRGB(255, 255, 255),
    StrokePink = Color3.fromRGB(255, 129, 232),
    StrokeMagenta = Color3.fromRGB(217, 74, 158),
    BtnTop = Color3.fromRGB(255, 255, 255),
    BtnBot = Color3.fromRGB(255, 117, 211),
    TextWhite = Color3.fromRGB(255, 255, 255),
    TextSub = Color3.fromRGB(255, 240, 248),
    TextDark = Color3.fromRGB(130, 34, 88),
    ToggleOff = Color3.fromRGB(226, 181, 206),
    ToggleOn = Color3.fromRGB(254, 47, 140),
    OwnedGreen = Color3.fromRGB(56, 201, 118),
    TrackBg = Color3.fromRGB(255, 215, 235),
})

if game.GameId ~= GAME_ID then
    warn(string.format("[DTI-UGC] Wrong experience (GameId=%d, expected %d). Script aborted.", game.GameId, GAME_ID))
    return
end

-- Teardown previous instance if hot-reloading
do
    local prev = _G[INSTANCE_KEY]
    if type(prev) == "table" and type(prev.Destroy) == "function" then
        pcall(prev.Destroy)
    end
end

local Connections = {}
local CleanupCallbacks = {}
local SessionGen = 0
local Disconnected = false
local ScreenGuiRef: ScreenGui? = nil
local SaveDebounceThread: thread? = nil
local ConfigDirty = false
local DestroyInstance: (() -> ())? = nil

local function TrackConn(conn: RBXScriptConnection?): RBXScriptConnection?
    if conn then
        table.insert(Connections, conn)
    end
    return conn
end

local function PlayTween(inst: Instance, info: TweenInfo, props: { [string]: any })
    local tw = TweenService:Create(inst, info, props)
    tw.Completed:Once(function()
        tw:Destroy()
    end)
    tw:Play()
    return tw
end

local DEFAULT_CONFIG = table.freeze({
    AutoRun = true,
    AutoTeleportW24 = true,
    AutoSkipCutscenes = true,
    FastReindeerGlide = true,
    AutoResumeTeleport = true,
    ReplayIfOwned = false,
    Minimized = false,
    PosX = nil,
    PosY = nil,
})

local Config = {
    AutoRun = DEFAULT_CONFIG.AutoRun,
    AutoTeleportW24 = DEFAULT_CONFIG.AutoTeleportW24,
    AutoSkipCutscenes = DEFAULT_CONFIG.AutoSkipCutscenes,
    FastReindeerGlide = DEFAULT_CONFIG.FastReindeerGlide,
    AutoResumeTeleport = DEFAULT_CONFIG.AutoResumeTeleport,
    ReplayIfOwned = DEFAULT_CONFIG.ReplayIfOwned,
    Minimized = DEFAULT_CONFIG.Minimized,
    PosX = DEFAULT_CONFIG.PosX,
    PosY = DEFAULT_CONFIG.PosY,
}

local Runtime = {
    Running = false,
    PlaceRole = "Unknown",
    Stage = "Initializing",
    Status = "Waiting to start...",
    Progress = 0,
    HasBadge = false,
    BadgeChecked = false,
    RunCompleted = false,
    Chapter2Locked = false,
    Part1Phase = 0,
    WorkshopCount = 0,
    WorkshopGoal = 7,
    ObbyCP = 0,
    RacePct = 0,
    Retries = 0,
    LobbyStartedAt = os.clock(),
    LastTeleportAt = 0,
    LastSkipAt = 0,
    LastThawAt = 0,
    QueueEnteredAt = 0,
    StatusLogAt = 0,
    LastLoggedStatus = "",
}

local function LoadConfig()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then
        return
    end
    local okExists, exists = pcall(isfile, SETTINGS_FILE)
    if not okExists or exists ~= true then
        return
    end
    local okRead, raw = pcall(readfile, SETTINGS_FILE)
    if not okRead or type(raw) ~= "string" or raw == "" then
        return
    end
    local okDecode, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
    if not okDecode or type(decoded) ~= "table" then
        return
    end
    for k, defaultVal in pairs(DEFAULT_CONFIG) do
        local v = decoded[k]
        if v ~= nil and type(v) == type(defaultVal) then
            Config[k] = v
        end
    end
    if type(decoded.PosX) == "number" and type(decoded.PosY) == "number" then
        Config.PosX = decoded.PosX
        Config.PosY = decoded.PosY
    end
end

local function SaveConfigImmediate()
    if type(writefile) ~= "function" then
        return
    end
    local payload = {
        AutoRun = Config.AutoRun,
        AutoTeleportW24 = Config.AutoTeleportW24,
        AutoSkipCutscenes = Config.AutoSkipCutscenes,
        FastReindeerGlide = Config.FastReindeerGlide,
        AutoResumeTeleport = Config.AutoResumeTeleport,
        ReplayIfOwned = Config.ReplayIfOwned,
        Minimized = Config.Minimized,
        PosX = Config.PosX,
        PosY = Config.PosY,
    }
    local okEnc, encoded = pcall(HttpService.JSONEncode, HttpService, payload)
    if okEnc and type(encoded) == "string" then
        local okWrite = pcall(writefile, SETTINGS_FILE, encoded)
        if okWrite then
            ConfigDirty = false
        end
    end
end

local function ScheduleSaveConfig()
    ConfigDirty = true
    if SaveDebounceThread then
        pcall(task.cancel, SaveDebounceThread)
        SaveDebounceThread = nil
    end
    SaveDebounceThread = task.delay(0.25, function()
        SaveDebounceThread = nil
        if not Disconnected then
            SaveConfigImmediate()
        end
    end)
end

LoadConfig()
if type(isfile) == "function" then
    local okEx, ex = pcall(isfile, SETTINGS_FILE)
    if not okEx or ex ~= true then
        SaveConfigImmediate()
    end
else
    SaveConfigImmediate()
end
Runtime.Running = Config.AutoRun

local function SetStatus(stage: string, status: string, progress: number?)
    Runtime.Stage = stage
    Runtime.Status = status
    if type(progress) == "number" then
        Runtime.Progress = math.clamp(progress, 0, 1)
    end
    local now = os.clock()
    if status ~= Runtime.LastLoggedStatus and (now - Runtime.StatusLogAt >= 2.0 or Runtime.RunCompleted) then
        Runtime.LastLoggedStatus = status
        Runtime.StatusLogAt = now
    end
end

local function CheckGiftsplosionBadge(): (boolean, boolean)
    local ok, owned = pcall(BadgeService.UserHasBadgeAsync, BadgeService, LocalPlayer.UserId, BADGE_GIFTSPLOSION)
    if ok then
        Runtime.BadgeChecked = true
        Runtime.HasBadge = (owned == true)
        return true, (owned == true)
    end
    return false, Runtime.HasBadge
end

local function DetectPlaceRole(): string
    local pid = game.PlaceId
    if pid == PLACE_IDS.W2024_LOBBY then
        return "W2024_Lobby"
    elseif pid == PLACE_IDS.W2024_PART1 then
        return "W2024_Part1"
    elseif pid == PLACE_IDS.W2024_PART2 then
        return "W2024_Part2"
    elseif pid == PLACE_IDS.W2024_PART3 then
        return "W2024_Part3"
    elseif MAIN_PLACE_SET[pid] then
        return "MainDTI"
    end
    local rem = ReplicatedStorage:FindFirstChild("RemoteEvents")
    if rem and rem:FindFirstChild("JoinServer") and not workspace:FindFirstChild("Teleporters") and not workspace:FindFirstChild("Gameplay") then
        return "MainDTI"
    end
    return "UnknownDTIPlace"
end

-- Safe UI Root resolution (validates top-level, Identity 2, and task.spawn)
local function IsUiRootAccessible(root: Instance?): boolean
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

local function ResolveUiRoot(): Instance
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

-- Shared Network & Movement Helpers
local function GetRemoteMessenger(): RemoteEvent?
    local sm = ReplicatedStorage:FindFirstChild("SharedModules")
    local rm = sm and sm:FindFirstChild("RemoteMessenger")
    local re = rm and rm:FindFirstChild("RemoteEvent")
    if re and re:IsA("RemoteEvent") then
        return re
    end
    return nil
end

local function GetCharAndHRP(): (Model?, Humanoid?, BasePart?)
    local char = LocalPlayer.Character
    if not char then
        return nil, nil, nil
    end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if hrp and hrp:IsA("BasePart") then
        return char, hum, hrp
    end
    return char, hum, nil
end

local function SafeTeleportChar(targetCFrame: CFrame, keepAnchored: boolean?): boolean
    local _, _, hrp = GetCharAndHRP()
    if not hrp then
        return false
    end
    if not keepAnchored and hrp.Anchored then
        hrp.Anchored = false
    end
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    hrp.CFrame = targetCFrame
    return true
end

local function SafeTouchPart(part: BasePart?, dwell: number?): boolean
    if not part or not part:IsA("BasePart") then
        return false
    end
    local _, _, hrp = GetCharAndHRP()
    if not hrp then
        return false
    end
    if type(firetouchinterest) == "function" then
        local ok = pcall(function()
            firetouchinterest(hrp, part, 0)
            task.wait(dwell or 0.12)
            firetouchinterest(hrp, part, 1)
        end)
        return ok
    end
    return false
end

local function SafeFirePrompt(prompt: ProximityPrompt?): boolean
    if not prompt or not prompt:IsA("ProximityPrompt") or not prompt.Enabled then
        return false
    end
    if type(fireproximityprompt) == "function" then
        local ok = pcall(fireproximityprompt, prompt)
        return ok
    end
    local okInput = pcall(function()
        prompt:InputHoldBegin()
        task.wait(math.max(0.05, prompt.HoldDuration + 0.05))
        prompt:InputHoldEnd()
    end)
    return okInput
end

local function IsCutsceneActive(): boolean
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local cin = pg and pg:FindFirstChild("Cinematic")
    local skipBtn = cin and cin:FindFirstChild("SkipButton")
    if skipBtn and skipBtn:IsA("GuiObject") and skipBtn.Visible then
        return true
    end
    local cam = workspace.CurrentCamera
    if cam and cam.CameraType == Enum.CameraType.Scriptable then
        return true
    end
    return false
end

local function TrySkipCutscene(): boolean
    if not Config.AutoSkipCutscenes then
        return false
    end
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local cin = pg and pg:FindFirstChild("Cinematic")
    local skipBtn = cin and cin:FindFirstChild("SkipButton")
    if skipBtn and skipBtn:IsA("GuiObject") and skipBtn.Visible then
        local now = os.clock()
        if now - Runtime.LastSkipAt >= 1.2 then
            Runtime.LastSkipAt = now
            local rm = GetRemoteMessenger()
            if rm then
                pcall(rm.FireServer, rm, "SKIP_CUTSCENE")
                return true
            end
        end
    end
    return false
end

local QueueArmed = false
local function ArmTeleportContinuation()
    if QueueArmed or not Config.AutoResumeTeleport then
        return
    end
    local queueFn = nil
    if type(queue_on_teleport) == "function" then
        queueFn = queue_on_teleport
    elseif type(syn) == "table" and type(syn.queue_on_teleport) == "function" then
        queueFn = syn.queue_on_teleport
    end
    if not queueFn then
        return
    end
    if type(isfile) == "function" and type(readfile) == "function" then
        for _, candidatePath in ipairs({ SCRIPT_FILE, "free ugc scripts/" .. SCRIPT_FILE }) do
            local okHas, hasFile = pcall(isfile, candidatePath)
            if okHas and hasFile == true then
                local okRead, src = pcall(readfile, candidatePath)
                if okRead and type(src) == "string" and #src > 100 then
                    local okQueue = pcall(queueFn, src)
                    if okQueue then
                        QueueArmed = true
                        break
                    end
                end
            end
        end
    end
end

-- Anti-AFK
TrackConn(LocalPlayer.Idled:Connect(function()
    if Disconnected or not Runtime.Running then
        return
    end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end))

-- ============================================================================
-- DTI GAME-NATIVE UI IMPLEMENTATION
-- ============================================================================

local UI = {
    Update = function() end,
}

local function BuildNativeUI()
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

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = GUI_NAME
    screenGui.ResetOnSpawn = false
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.IgnoreGuiInset = true
    screenGui.DisplayOrder = 50
    ScreenGuiRef = screenGui

    local uiScale = Instance.new("UIScale")
    uiScale.Parent = screenGui

    local function UpdateViewportScale()
        local cam = workspace.CurrentCamera
        if not cam then
            uiScale.Scale = 1
            return
        end
        local vp = cam.ViewportSize
        local minDim = math.min(vp.X, vp.Y)
        if minDim <= 0 then
            uiScale.Scale = 1
            return
        end
        if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
            uiScale.Scale = math.clamp(minDim / 520, 0.72, 1.0)
        else
            uiScale.Scale = math.clamp(vp.Y / 920, 0.82, 1.12)
        end
    end
    UpdateViewportScale()

    local function AddCorner(parent: Instance, scale: number, offset: number)
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(scale, offset)
        c.Parent = parent
        return c
    end

    local function AddStroke(parent: Instance, color: Color3, thickness: number, transparency: number?)
        local s = Instance.new("UIStroke")
        s.Color = color
        s.Thickness = thickness
        s.Transparency = transparency or 0
        s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        s.Parent = parent
        return s
    end

    local function AddTextStroke(parent: Instance, color: Color3, thickness: number)
        local s = Instance.new("UIStroke")
        s.Color = color
        s.Thickness = thickness
        s.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
        s.Parent = parent
        return s
    end

    local function AddButtonHoverEffect(btn: GuiButton)
        local btnScale = Instance.new("UIScale")
        btnScale.Scale = 1
        btnScale.Parent = btn
        TrackConn(btn.MouseEnter:Connect(function()
            PlayTween(btnScale, TweenInfo.new(0.15, Enum.EasingStyle.Quad), { Scale = 1.03 })
        end))
        TrackConn(btn.MouseLeave:Connect(function()
            PlayTween(btnScale, TweenInfo.new(0.15, Enum.EasingStyle.Quad), { Scale = 1 })
        end))
        TrackConn(btn.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                PlayTween(btnScale, TweenInfo.new(0.1, Enum.EasingStyle.Quad), { Scale = 0.94 })
            end
        end))
        TrackConn(btn.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                PlayTween(btnScale, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { Scale = 1 })
            end
        end))
    end

    -- Main Window Frame
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainPanel"
    mainFrame.Size = UDim2.fromOffset(336, 444)
    mainFrame.AnchorPoint = Vector2.new(0, 0)
    mainFrame.BackgroundColor3 = THEME.PanelBg
    mainFrame.BackgroundTransparency = 0.12
    mainFrame.Active = true
    mainFrame.Visible = not Config.Minimized
    AddCorner(mainFrame, 0, 18)
    AddStroke(mainFrame, THEME.StrokeWhite, 2.2)

    local panelGrad = Instance.new("UIGradient")
    panelGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, THEME.GradTop),
        ColorSequenceKeypoint.new(0.5, THEME.GradMid),
        ColorSequenceKeypoint.new(1, THEME.GradBot),
    })
    panelGrad.Rotation = 90
    panelGrad.Parent = mainFrame

    -- Minimized Floating Pill
    local pillBtn = Instance.new("TextButton")
    pillBtn.Name = "MinimizedPill"
    pillBtn.Size = UDim2.fromOffset(204, 42)
    pillBtn.BackgroundColor3 = THEME.PanelBg
    pillBtn.BackgroundTransparency = 0.1
    pillBtn.Text = ""
    pillBtn.AutoButtonColor = false
    pillBtn.Active = true
    pillBtn.Visible = Config.Minimized
    AddCorner(pillBtn, 1, 0)
    AddStroke(pillBtn, THEME.StrokeWhite, 2)

    local pillGrad = Instance.new("UIGradient")
    pillGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, THEME.HeaderB),
        ColorSequenceKeypoint.new(1, THEME.HeaderA),
    })
    pillGrad.Rotation = 90
    pillGrad.Parent = pillBtn

    local pillLabel = Instance.new("TextLabel")
    pillLabel.Size = UDim2.new(1, -16, 1, 0)
    pillLabel.Position = UDim2.fromOffset(8, 0)
    pillLabel.BackgroundTransparency = 1
    pillLabel.Font = THEME.Font
    pillLabel.TextSize = 15
    pillLabel.TextColor3 = THEME.TextWhite
    pillLabel.Text = "DTI UGC • 0%"
    AddTextStroke(pillLabel, THEME.StrokeMagenta, 1.5)
    pillLabel.Parent = pillBtn

    -- Position restoration & viewport clamping
    local function ClampWindowPosition(x: number, y: number, width: number, height: number): (number, number)
        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
        local scale = math.max(0.5, uiScale.Scale)
        local maxX = math.max(8, (vp.X / scale) - width - 8)
        local maxY = math.max(8, (vp.Y / scale) - height - 8)
        return math.clamp(x, 8, maxX), math.clamp(y, 8, maxY)
    end

    local defaultX, defaultY = 22, 92
    if type(Config.PosX) == "number" and type(Config.PosY) == "number" then
        defaultX, defaultY = Config.PosX, Config.PosY
    end
    local cx, cy = ClampWindowPosition(defaultX, defaultY, 336, 444)
    mainFrame.Position = UDim2.fromOffset(cx, cy)
    local px, py = ClampWindowPosition(defaultX, defaultY, 204, 42)
    pillBtn.Position = UDim2.fromOffset(px, py)

    local viewportConn: RBXScriptConnection? = nil
    local function HandleViewportChanged()
        UpdateViewportScale()
        local curX = mainFrame.Position.X.Offset
        local curY = mainFrame.Position.Y.Offset
        local mx, my = ClampWindowPosition(curX, curY, 336, 444)
        mainFrame.Position = UDim2.fromOffset(mx, my)
        local pnx, pny = ClampWindowPosition(curX, curY, 204, 42)
        pillBtn.Position = UDim2.fromOffset(pnx, pny)
    end
    local function BindCurrentCamera()
        if viewportConn then
            viewportConn:Disconnect()
            viewportConn = nil
        end
        local cam = workspace.CurrentCamera
        if cam then
            viewportConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(HandleViewportChanged)
        end
        HandleViewportChanged()
    end
    BindCurrentCamera()
    TrackConn(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(BindCurrentCamera))
    table.insert(CleanupCallbacks, function()
        if viewportConn then
            viewportConn:Disconnect()
            viewportConn = nil
        end
    end)

    -- Header Bar
    local header = Instance.new("Frame")
    header.Name = "Header"
    header.Size = UDim2.new(1, -16, 0, 50)
    header.Position = UDim2.fromOffset(8, 8)
    header.BackgroundColor3 = THEME.HeaderA
    header.Active = true
    AddCorner(header, 0, 14)
    AddStroke(header, THEME.StrokeWhite, 1.6)

    local headerGrad = Instance.new("UIGradient")
    headerGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, THEME.HeaderA),
        ColorSequenceKeypoint.new(1, THEME.HeaderB),
    })
    headerGrad.Rotation = 90
    headerGrad.Parent = header

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, -84, 0, 24)
    titleLabel.Position = UDim2.fromOffset(12, 4)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Font = THEME.Font
    titleLabel.TextSize = 18
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.TextColor3 = THEME.TextWhite
    titleLabel.Text = "DTI • Giftsplosion UGC"
    AddTextStroke(titleLabel, THEME.StrokeMagenta, 1.8)
    titleLabel.Parent = header

    local subLabel = Instance.new("TextLabel")
    subLabel.Size = UDim2.new(1, -84, 0, 18)
    subLabel.Position = UDim2.fromOffset(12, 27)
    subLabel.BackgroundTransparency = 1
    subLabel.Font = THEME.Font
    subLabel.TextSize = 12
    subLabel.TextXAlignment = Enum.TextXAlignment.Left
    subLabel.TextColor3 = THEME.TextSub
    subLabel.Text = "Reward: " .. REWARD_NAME
    AddTextStroke(subLabel, THEME.StrokeMagenta, 1.2)
    subLabel.Parent = header

    local minBtn = Instance.new("TextButton")
    minBtn.Name = "MinimizeButton"
    minBtn.Size = UDim2.fromOffset(30, 30)
    minBtn.Position = UDim2.new(1, -68, 0.5, -15)
    minBtn.BackgroundColor3 = THEME.TextWhite
    minBtn.BackgroundTransparency = 0.25
    minBtn.Font = THEME.Font
    minBtn.TextSize = 20
    minBtn.TextColor3 = THEME.TextWhite
    minBtn.Text = "-"
    minBtn.AutoButtonColor = false
    AddCorner(minBtn, 1, 0)
    AddStroke(minBtn, THEME.StrokeWhite, 1.5)
    AddTextStroke(minBtn, THEME.StrokePink, 1.5)
    AddButtonHoverEffect(minBtn)
    minBtn.Parent = header

    local closeBtn = Instance.new("TextButton")
    closeBtn.Name = "CloseButton"
    closeBtn.Size = UDim2.fromOffset(30, 30)
    closeBtn.Position = UDim2.new(1, -34, 0.5, -15)
    closeBtn.BackgroundColor3 = THEME.TextWhite
    closeBtn.BackgroundTransparency = 0.25
    closeBtn.Font = THEME.Font
    closeBtn.TextSize = 16
    closeBtn.TextColor3 = THEME.TextWhite
    closeBtn.Text = "X"
    closeBtn.AutoButtonColor = false
    AddCorner(closeBtn, 1, 0)
    AddStroke(closeBtn, THEME.StrokeWhite, 1.5)
    AddTextStroke(closeBtn, THEME.StrokePink, 1.5)
    AddButtonHoverEffect(closeBtn)
    closeBtn.Parent = header

    header.Parent = mainFrame

    -- Body Container
    local body = Instance.new("Frame")
    body.Name = "Body"
    body.Size = UDim2.new(1, -16, 1, -94)
    body.Position = UDim2.fromOffset(8, 66)
    body.BackgroundTransparency = 1
    body.Parent = mainFrame

    local bodyLayout = Instance.new("UIListLayout")
    bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
    bodyLayout.Padding = UDim.new(0, 7)
    bodyLayout.Parent = body

    -- Status Card
    local statusCard = Instance.new("Frame")
    statusCard.Name = "StatusCard"
    statusCard.LayoutOrder = 1
    statusCard.Size = UDim2.new(1, 0, 0, 102)
    statusCard.BackgroundColor3 = THEME.CardBg
    statusCard.BackgroundTransparency = 0.1
    AddCorner(statusCard, 0, 14)
    AddStroke(statusCard, THEME.StrokePink, 1.6)
    statusCard.Parent = body

    local placeTag = Instance.new("TextLabel")
    placeTag.Size = UDim2.new(0.55, -10, 0, 22)
    placeTag.Position = UDim2.fromOffset(10, 8)
    placeTag.BackgroundTransparency = 1
    placeTag.Font = THEME.Font
    placeTag.TextSize = 13
    placeTag.TextXAlignment = Enum.TextXAlignment.Left
    placeTag.TextColor3 = THEME.TextDark
    placeTag.Text = "Place: Detecting..."
    placeTag.Parent = statusCard

    local badgePill = Instance.new("Frame")
    badgePill.Size = UDim2.new(0.45, -10, 0, 22)
    badgePill.Position = UDim2.new(0.55, 0, 0, 8)
    badgePill.BackgroundColor3 = THEME.HeaderA
    AddCorner(badgePill, 1, 0)
    AddStroke(badgePill, THEME.StrokeWhite, 1.2)
    badgePill.Parent = statusCard

    local badgePillText = Instance.new("TextLabel")
    badgePillText.Size = UDim2.fromScale(1, 1)
    badgePillText.BackgroundTransparency = 1
    badgePillText.Font = THEME.Font
    badgePillText.TextSize = 11
    badgePillText.TextColor3 = THEME.TextWhite
    badgePillText.Text = "Checking Badge..."
    AddTextStroke(badgePillText, THEME.StrokeMagenta, 1.0)
    badgePillText.Parent = badgePill

    local stageLabel = Instance.new("TextLabel")
    stageLabel.Size = UDim2.new(1, -20, 0, 18)
    stageLabel.Position = UDim2.fromOffset(10, 32)
    stageLabel.BackgroundTransparency = 1
    stageLabel.Font = THEME.Font
    stageLabel.TextSize = 14
    stageLabel.TextXAlignment = Enum.TextXAlignment.Left
    stageLabel.TextColor3 = THEME.HeaderA
    stageLabel.Text = "Stage: Ready"
    stageLabel.Parent = statusCard

    local statusLabel = Instance.new("TextLabel")
    statusLabel.Size = UDim2.new(1, -20, 0, 28)
    statusLabel.Position = UDim2.fromOffset(10, 50)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Font = THEME.Font
    statusLabel.TextSize = 12
    statusLabel.TextWrapped = true
    statusLabel.TextXAlignment = Enum.TextXAlignment.Left
    statusLabel.TextYAlignment = Enum.TextYAlignment.Top
    statusLabel.TextColor3 = THEME.TextDark
    statusLabel.Text = "Waiting for automation step..."
    statusLabel.Parent = statusCard

    local progressTrack = Instance.new("Frame")
    progressTrack.Size = UDim2.new(1, -20, 0, 12)
    progressTrack.Position = UDim2.fromOffset(10, 82)
    progressTrack.BackgroundColor3 = THEME.TrackBg
    AddCorner(progressTrack, 1, 0)
    AddStroke(progressTrack, THEME.StrokePink, 1.2)
    progressTrack.Parent = statusCard

    local progressFill = Instance.new("Frame")
    progressFill.Size = UDim2.fromScale(0, 1)
    progressFill.BackgroundColor3 = THEME.HeaderA
    AddCorner(progressFill, 1, 0)
    local pGrad = Instance.new("UIGradient")
    pGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, THEME.HeaderA),
        ColorSequenceKeypoint.new(1, THEME.BtnBot),
    })
    pGrad.Parent = progressFill
    progressFill.Parent = progressTrack

    local progressPctLabel = Instance.new("TextLabel")
    progressPctLabel.Size = UDim2.fromScale(1, 1)
    progressPctLabel.BackgroundTransparency = 1
    progressPctLabel.Font = THEME.Font
    progressPctLabel.TextSize = 10
    progressPctLabel.TextColor3 = THEME.TextWhite
    progressPctLabel.Text = "0%"
    AddTextStroke(progressPctLabel, THEME.StrokeMagenta, 1.2)
    progressPctLabel.ZIndex = 3
    progressPctLabel.Parent = progressTrack

    -- Primary Run Toggle CTA Button
    local runBtn = Instance.new("TextButton")
    runBtn.Name = "PrimaryToggleButton"
    runBtn.LayoutOrder = 2
    runBtn.Size = UDim2.new(1, 0, 0, 36)
    runBtn.BackgroundColor3 = THEME.TextWhite
    runBtn.BackgroundTransparency = 0.08
    runBtn.AutoButtonColor = false
    runBtn.Font = THEME.Font
    runBtn.TextSize = 16
    runBtn.TextColor3 = THEME.TextWhite
    runBtn.Text = "Pause Automation"
    AddCorner(runBtn, 1, 0)
    AddStroke(runBtn, THEME.StrokeWhite, 1.8)
    AddTextStroke(runBtn, THEME.StrokeMagenta, 1.6)
    local runGrad = Instance.new("UIGradient")
    runGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, THEME.HeaderB),
        ColorSequenceKeypoint.new(1, THEME.HeaderA),
    })
    runGrad.Rotation = 90
    runGrad.Parent = runBtn
    AddButtonHoverEffect(runBtn)
    runBtn.Parent = body

    TrackConn(runBtn.Activated:Connect(function()
        if Runtime.HasBadge and not Config.ReplayIfOwned and not Runtime.Running then
            SetStatus("Completed", "Badge already owned! Turn ON 'Replay If Badge Owned' to run again.", 1.0)
            UI.Update(true)
            return
        end
        if Runtime.RunCompleted and not Config.ReplayIfOwned then
            Runtime.RunCompleted = false
        end
        Runtime.Running = not Runtime.Running
        Config.AutoRun = Runtime.Running
        ScheduleSaveConfig()
        UI.Update(true)
    end))

    -- Toggles Container
    local toggleCard = Instance.new("Frame")
    toggleCard.Name = "TogglesCard"
    toggleCard.LayoutOrder = 3
    toggleCard.Size = UDim2.new(1, 0, 0, 152)
    toggleCard.BackgroundColor3 = THEME.CardBg
    toggleCard.BackgroundTransparency = 0.14
    AddCorner(toggleCard, 0, 14)
    AddStroke(toggleCard, THEME.StrokePink, 1.4)
    toggleCard.Parent = body

    local togglePad = Instance.new("UIPadding")
    togglePad.PaddingTop = UDim.new(0, 6)
    togglePad.PaddingBottom = UDim.new(0, 6)
    togglePad.PaddingLeft = UDim.new(0, 10)
    togglePad.PaddingRight = UDim.new(0, 10)
    togglePad.Parent = toggleCard

    local toggleLayout = Instance.new("UIListLayout")
    toggleLayout.SortOrder = Enum.SortOrder.LayoutOrder
    toggleLayout.Padding = UDim.new(0, 4)
    toggleLayout.Parent = toggleCard

    local function CreateToggleRow(order: number, labelText: string, configKey: string)
        local row = Instance.new("Frame")
        row.Name = "Row_" .. configKey
        row.LayoutOrder = order
        row.Size = UDim2.new(1, 0, 0, 24)
        row.BackgroundTransparency = 1
        row.Parent = toggleCard

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -50, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Font = THEME.Font
        lbl.TextSize = 13
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.TextColor3 = THEME.TextDark
        lbl.Text = labelText
        lbl.Parent = row

        local switchBtn = Instance.new("TextButton")
        switchBtn.Size = UDim2.fromOffset(42, 22)
        switchBtn.Position = UDim2.new(1, -42, 0.5, -11)
        switchBtn.Text = ""
        switchBtn.AutoButtonColor = false
        switchBtn.BackgroundColor3 = Config[configKey] and THEME.ToggleOn or THEME.ToggleOff
        AddCorner(switchBtn, 1, 0)
        AddStroke(switchBtn, THEME.StrokeWhite, 1.2)
        switchBtn.Parent = row

        local knob = Instance.new("Frame")
        knob.Size = UDim2.fromOffset(16, 16)
        knob.Position = Config[configKey] and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3)
        knob.BackgroundColor3 = THEME.TextWhite
        AddCorner(knob, 1, 0)
        knob.Parent = switchBtn

        local lastRendered = Config[configKey] == true
        local function Refresh()
            local enabled = Config[configKey] == true
            if enabled == lastRendered then
                return
            end
            lastRendered = enabled
            PlayTween(switchBtn, TweenInfo.new(0.16, Enum.EasingStyle.Quad), {
                BackgroundColor3 = enabled and THEME.ToggleOn or THEME.ToggleOff,
            })
            PlayTween(knob, TweenInfo.new(0.16, Enum.EasingStyle.Quad), {
                Position = enabled and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3),
            })
        end

        TrackConn(switchBtn.Activated:Connect(function()
            Config[configKey] = not Config[configKey]
            if configKey == "ReplayIfOwned" and Config.ReplayIfOwned then
                Runtime.RunCompleted = false
            end
            Refresh()
            ScheduleSaveConfig()
            UI.Update(true)
        end))
    end

    CreateToggleRow(1, "Auto Teleport to W24", "AutoTeleportW24")
    CreateToggleRow(2, "Auto Skip Cutscenes", "AutoSkipCutscenes")
    CreateToggleRow(3, "Fast Reindeer Glide", "FastReindeerGlide")
    CreateToggleRow(4, "Auto Resume on Teleport", "AutoResumeTeleport")
    CreateToggleRow(5, "Replay If Badge Owned", "ReplayIfOwned")

    -- Quick Action Buttons Row
    local actionRow = Instance.new("Frame")
    actionRow.Name = "ActionRow"
    actionRow.LayoutOrder = 4
    actionRow.Size = UDim2.new(1, 0, 0, 32)
    actionRow.BackgroundTransparency = 1
    actionRow.Parent = body

    local function MakeActionBtn(name: string, text: string, pos: UDim2): TextButton
        local btn = Instance.new("TextButton")
        btn.Name = name
        btn.Size = UDim2.new(0.485, 0, 1, 0)
        btn.Position = pos
        btn.BackgroundColor3 = THEME.TextWhite
        btn.BackgroundTransparency = 0.25
        btn.AutoButtonColor = false
        btn.Font = THEME.Font
        btn.TextSize = 12
        btn.TextColor3 = THEME.TextWhite
        btn.Text = text
        AddCorner(btn, 1, 0)
        AddStroke(btn, THEME.StrokePink, 1.4)
        AddTextStroke(btn, THEME.StrokeMagenta, 1.3)
        local g = Instance.new("UIGradient")
        g.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, THEME.BtnTop),
            ColorSequenceKeypoint.new(1, THEME.BtnBot),
        })
        g.Rotation = 90
        g.Parent = btn
        AddButtonHoverEffect(btn)
        btn.Parent = actionRow
        return btn
    end

    local goW24Btn = MakeActionBtn("GoW24Button", "Go to W24 Lobby", UDim2.fromScale(0, 0))
    local checkBadgeBtn = MakeActionBtn("CheckBadgeButton", "Recheck Badge", UDim2.fromScale(0.515, 0))

    TrackConn(goW24Btn.Activated:Connect(function()
        ArmTeleportContinuation()
        SetStatus("Teleporting", "Joining W2024_Lobby...", Runtime.Progress)
        UI.Update()
        local rem = ReplicatedStorage:FindFirstChild("RemoteEvents")
        local join = rem and rem:FindFirstChild("JoinServer")
        if join and join:IsA("RemoteEvent") then
            pcall(join.FireServer, join, "W24")
        else
            pcall(TeleportService.Teleport, TeleportService, PLACE_IDS.W2024_LOBBY, LocalPlayer)
        end
    end))

    TrackConn(checkBadgeBtn.Activated:Connect(function()
        task.spawn(function()
            local ok, has = CheckGiftsplosionBadge()
            if ok then
                SetStatus(Runtime.Stage, has and "Badge verified: OWNED!" or "Badge verified: NOT owned yet.", Runtime.Progress)
            else
                SetStatus(Runtime.Stage, "Badge check failed (network error).", Runtime.Progress)
            end
            UI.Update()
        end)
    end))

    -- Footer Credit Bar
    local footerLabel = Instance.new("TextLabel")
    footerLabel.Name = "CreditFooter"
    footerLabel.Size = UDim2.new(1, -16, 0, 20)
    footerLabel.Position = UDim2.new(0, 8, 1, -24)
    footerLabel.BackgroundTransparency = 1
    footerLabel.Font = THEME.Font
    footerLabel.TextSize = 12
    footerLabel.TextColor3 = THEME.TextWhite
    footerLabel.Text = "Credit: @FhriiXPloit on YouTube"
    AddTextStroke(footerLabel, THEME.StrokeMagenta, 1.4)
    footerLabel.Parent = mainFrame

    -- Minimize / Restore & Close handlers
    local function ApplyMinimizedState(minimized: boolean)
        Config.Minimized = minimized
        mainFrame.Visible = not minimized
        pillBtn.Visible = minimized
        ScheduleSaveConfig()
        UI.Update()
    end

    TrackConn(minBtn.Activated:Connect(function()
        ApplyMinimizedState(true)
    end))

    TrackConn(closeBtn.Activated:Connect(function()
        if DestroyInstance then
            DestroyInstance()
        end
    end))

    -- Scale-compensated Dragging for Header and Minimized Pill (also detects tap vs drag on Pill)
    local function AttachDrag(dragHandle: GuiObject, targetGui: GuiObject, onTap: (() -> ())?)
        local dragging = false
        local moved = false
        local startInputPos = Vector2.zero
        local startGuiPos = UDim2.new()

        TrackConn(dragHandle.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                moved = false
                startInputPos = Vector2.new(input.Position.X, input.Position.Y)
                startGuiPos = targetGui.Position
            end
        end))

        TrackConn(UserInputService.InputChanged:Connect(function(input)
            if not dragging then
                return
            end
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                local delta = Vector2.new(input.Position.X, input.Position.Y) - startInputPos
                if delta.Magnitude > 6 then
                    moved = true
                end
                local scale = math.max(0.5, uiScale.Scale)
                local nx = startGuiPos.X.Offset + delta.X / scale
                local ny = startGuiPos.Y.Offset + delta.Y / scale
                local clampedX, clampedY = ClampWindowPosition(nx, ny, targetGui.AbsoluteSize.X / scale, targetGui.AbsoluteSize.Y / scale)
                targetGui.Position = UDim2.fromOffset(clampedX, clampedY)
                Config.PosX = clampedX
                Config.PosY = clampedY
            end
        end))

        TrackConn(UserInputService.InputEnded:Connect(function(input)
            if not dragging then
                return
            end
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
                if moved then
                    local pos = targetGui.Position
                    mainFrame.Position = pos
                    pillBtn.Position = pos
                    ScheduleSaveConfig()
                elseif onTap then
                    onTap()
                end
            end
        end))
    end

    AttachDrag(header, mainFrame, nil)
    AttachDrag(pillBtn, pillBtn, function()
        ApplyMinimizedState(false)
    end)

    mainFrame.Parent = screenGui
    pillBtn.Parent = screenGui

    local okParent = pcall(function()
        screenGui.Parent = uiRoot
    end)
    if not okParent then
        pcall(function()
            screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
        end)
    end

    local lastUiPush = 0
    function UI.Update(force: boolean?)
        if Disconnected then
            return
        end
        local now = os.clock()
        if not force and (now - lastUiPush) < 0.09 then
            return
        end
        lastUiPush = now

        placeTag.Text = "Place: " .. Runtime.PlaceRole
        if Runtime.HasBadge then
            badgePill.BackgroundColor3 = THEME.OwnedGreen
            badgePillText.Text = "Badge Owned"
        elseif Runtime.BadgeChecked then
            badgePill.BackgroundColor3 = THEME.HeaderA
            badgePillText.Text = "Target Active"
        else
            badgePill.BackgroundColor3 = THEME.HeaderB
            badgePillText.Text = "Checking..."
        end

        stageLabel.Text = "Stage: " .. Runtime.Stage
        statusLabel.Text = Runtime.Status

        local pct = math.clamp(Runtime.Progress, 0, 1)
        progressFill.Size = UDim2.fromScale(pct, 1)
        local pctInt = math.floor(pct * 100 + 0.5)
        progressPctLabel.Text = tostring(pctInt) .. "%"

        if Runtime.HasBadge and not Config.ReplayIfOwned then
            runBtn.Text = Runtime.Running and "Completed (Replay Off)" or "Start Automation"
        else
            runBtn.Text = Runtime.Running and "Pause Automation" or "Start Automation"
        end

        if Runtime.HasBadge and not Config.ReplayIfOwned then
            pillLabel.Text = "DTI UGC • Owned"
        elseif Runtime.Running then
            pillLabel.Text = string.format("DTI UGC • %d%%", pctInt)
        else
            pillLabel.Text = "DTI UGC • Paused"
        end
    end

    UI.Update(true)
end

-- ============================================================================
-- PLACE AUTOMATION ADAPTERS
-- ============================================================================

local function StepMainDTI()
    if Runtime.HasBadge and not Config.ReplayIfOwned then
        Runtime.RunCompleted = true
        Runtime.Running = false
        SetStatus("Completed", "Giftsplosion badge already owned (" .. REWARD_NAME .. ").", 1.0)
        return
    end
    if not Config.AutoTeleportW24 then
        SetStatus("Main DTI", "Auto Teleport to W24 is disabled. Click 'Go to W24 Lobby' or enable toggle.", 0.05)
        return
    end
    local now = os.clock()
    if now - Runtime.LastTeleportAt < 15 then
        SetStatus("Teleporting", "Waiting for teleport to W2024_Lobby...", 0.1)
        return
    end
    local rem = ReplicatedStorage:FindFirstChild("RemoteEvents")
    local join = rem and rem:FindFirstChild("JoinServer")
    if join and join:IsA("RemoteEvent") then
        Runtime.LastTeleportAt = now
        ArmTeleportContinuation()
        SetStatus("Teleporting", "Joining Winter 2024 Quest Lobby (W24)...", 0.1)
        pcall(join.FireServer, join, "W24")
    else
        SetStatus("Waiting", "JoinServer remote not loaded yet...", 0.05)
    end
end

local function StepW2024Lobby()
    if Runtime.HasBadge and not Config.ReplayIfOwned then
        Runtime.RunCompleted = true
        Runtime.Running = false
        SetStatus("Completed", "Giftsplosion badge already owned (" .. REWARD_NAME .. ").", 1.0)
        return
    end

    if LocalPlayer:GetAttribute("DataLoaded") ~= true and (os.clock() - Runtime.LobbyStartedAt) < 6 then
        SetStatus("Lobby Wait", "Waiting for player data to replicate...", 0.14)
        return
    end

    -- Dismiss intro letter if present
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if pg and pg:FindFirstChild("Letter") then
        local rem = ReplicatedStorage:FindFirstChild("RemoteEvents")
        local lc = rem and rem:FindFirstChild("LetterClick")
        if lc and lc:IsA("RemoteEvent") then
            pcall(lc.FireServer, lc)
        end
    end

    -- Check active queue status
    local hud = pg and pg:FindFirstChild("HUD")
    local leaveQueue = hud and hud:FindFirstChild("LeaveQueue")
    local tpScreen = pg and pg:FindFirstChild("TeleportScreen")
    local tpFrame = tpScreen and tpScreen:FindFirstChild("Frame")

    if (tpFrame and tpFrame:IsA("GuiObject") and tpFrame.Visible) then
        SetStatus("Teleporting", "Teleporting into quest chapter...", 0.35)
        return
    end

    if leaveQueue and leaveQueue:IsA("GuiObject") and leaveQueue.Visible then
        if Runtime.QueueEnteredAt == 0 then
            Runtime.QueueEnteredAt = os.clock()
        end
        local elapsed = os.clock() - Runtime.QueueEnteredAt
        if elapsed > 24 then
            local rm = GetRemoteMessenger()
            if rm then
                pcall(rm.FireServer, rm, "LeaveQueue")
            end
            Runtime.QueueEnteredAt = 0
            Runtime.Retries += 1
            SetStatus("Lobby Recovery", "Queue timed out; re-entering solo pad...", 0.2)
            task.wait(0.8)
            return
        end
        SetStatus("In Queue", string.format("Waiting for solo chapter countdown (%ds)...", math.floor(elapsed)), 0.3)
        return
    end

    Runtime.QueueEnteredAt = 0

    local teleporters = workspace:FindFirstChild("Teleporters")
    if not teleporters then
        SetStatus("Lobby Wait", "Waiting for Teleporters to load...", 0.15)
        return
    end

    local function FindSoloPad(chapterName: string): Model?
        local folder = teleporters:FindFirstChild(chapterName)
        if not folder then
            return nil
        end
        for _, child in ipairs(folder:GetChildren()) do
            if child:GetAttribute("MaxPlayers") == 1 then
                return child
            end
        end
        return nil
    end

    local c2Pad = FindSoloPad("Chapter2")
    local c1Pad = FindSoloPad("Chapter1")
    local c2Barrier = c2Pad and c2Pad:FindFirstChild("Barrier")
    local c2Unlocked = (LocalPlayer:GetAttribute("Quest1") == true)
        or (c2Barrier ~= nil and c2Barrier:FindFirstChild("Locked") == nil)

    local useChapter2 = c2Unlocked and not Runtime.Chapter2Locked and c2Pad ~= nil
    local targetName = useChapter2 and "Chapter2" or "Chapter1"
    local targetPad = useChapter2 and c2Pad or c1Pad
    local trigger = targetPad and targetPad:FindFirstChild("Trigger")

    if not trigger or not trigger:IsA("BasePart") then
        SetStatus("Lobby Wait", "Waiting for " .. targetName .. " solo pad trigger...", 0.18)
        return
    end

    ArmTeleportContinuation()
    SetStatus("Entering Queue", "Entering " .. targetName .. " solo teleporter...", 0.22)
    SafeTeleportChar(trigger.CFrame + Vector3.new(0, 2, 0), false)
    task.wait(0.15)
    SafeTouchPart(trigger, 0.12)

    local confirmed = false
    local t0 = os.clock()
    while (os.clock() - t0) < 3.0 and not Disconnected and Runtime.Running do
        local lq = pg and pg:FindFirstChild("HUD") and pg.HUD:FindFirstChild("LeaveQueue")
        if lq and lq:IsA("GuiObject") and lq.Visible then
            confirmed = true
            break
        end
        task.wait(0.2)
    end

    if confirmed then
        Runtime.QueueEnteredAt = os.clock()
        SetStatus("In Queue", "Queued for " .. targetName .. " solo teleport.", 0.28)
    elseif useChapter2 then
        Runtime.Chapter2Locked = true
        SetStatus("Gate Detected", "Chapter 2 locked behind Chapter 1; switching to Chapter 1...", 0.2)
    else
        Runtime.Retries += 1
        SetStatus("Lobby Retry", "Queue pad did not confirm; retrying...", 0.18)
        task.wait(0.5)
    end
end

local function GetWorkshopNeededToys(gift: Instance): { { Slot: number, Toy: string } }
    local box = gift:FindFirstChild("Box")
    if not box then
        return {}
    end
    local count = tonumber(gift:GetAttribute("ToyCount")) or 0
    local needed = {}
    local reqFolder = box:FindFirstChild("RequestedToys")
    local reqList = reqFolder and reqFolder:FindFirstChild("List")
    for i = 1, count do
        local toyName = gift:GetAttribute("Toy" .. tostring(i))
        local slotObj = reqList and reqList:FindFirstChild(tostring(i))
        local slotVisible = true
        if slotObj and slotObj:IsA("GuiObject") then
            slotVisible = slotObj.Visible
        end
        if type(toyName) == "string" and toyName ~= "" and toyName ~= "Completed" and slotVisible then
            table.insert(needed, { Slot = i, Toy = toyName })
        end
    end
    return needed
end

local function StepW2024Part1()
    if Runtime.HasBadge and not Config.ReplayIfOwned then
        Runtime.RunCompleted = true
        Runtime.Running = false
        SetStatus("Completed", "Giftsplosion badge already owned (" .. REWARD_NAME .. ").", 1.0)
        return
    end

    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local failGui = pg and pg:FindFirstChild("Fail")
    if failGui and failGui:IsA("ScreenGui") and failGui.Enabled then
        local lobbyId = workspace:GetAttribute("LobbyID") or PLACE_IDS.W2024_LOBBY
        SetStatus("Recovery", "Chapter 1 failed; returning to W2024 Lobby...", 0.2)
        ArmTeleportContinuation()
        pcall(TeleportService.Teleport, TeleportService, lobbyId, LocalPlayer)
        task.wait(5)
        return
    end

    TrySkipCutscene()

    local char, _, hrp = GetCharAndHRP()
    if char and char:GetAttribute("Frozen") == true then
        local now = os.clock()
        if now - Runtime.LastThawAt >= 0.35 then
            Runtime.LastThawAt = now
            local rm = GetRemoteMessenger()
            if rm then
                pcall(rm.FireServer, rm, "ThawSelf")
            end
        end
    end

    local gameplay = workspace:FindFirstChild("Gameplay")
    if not gameplay then
        SetStatus("Chapter 1 Wait", "Waiting for Chapter 1 Gameplay folder...", 0.32)
        return
    end

    local mainGui = pg and pg:FindFirstChild("Main")
    local workshopHeader = mainGui and mainGui:FindFirstChild("WorkshopHeader")
    local workshopInst = mainGui and mainGui:FindFirstChild("WorkshopInstructions")
    local obby = gameplay:FindFirstChild("Obby")
    local obbyFinish = obby and obby:FindFirstChild("Finish")
    local obbyFinishActive = obbyFinish and obbyFinish:FindFirstChildOfClass("TouchTransmitter") ~= nil

    if workshopInst and workshopInst:IsA("GuiObject") and workshopInst.Visible then
        Runtime.Part1Phase = math.max(Runtime.Part1Phase, 1)
        SetStatus("Workshop Prep", "Waiting for Workshop 15s start countdown...", 0.38)
        return
    end

    -- Phase 1B: Workshop Gift Filling
    if workshopHeader and workshopHeader:IsA("GuiObject") and workshopHeader.Visible then
        Runtime.Part1Phase = math.max(Runtime.Part1Phase, 2)
        local workshop = gameplay:FindFirstChild("Workshop")
        local counter = workshopHeader:FindFirstChild("Counter")
        local amountLbl = counter and counter:FindFirstChild("Amount")
        if amountLbl and amountLbl:IsA("TextLabel") then
            local cur, goal = string.match(amountLbl.Text, "(%d+)%s*/%s*(%d+)")
            if cur and goal then
                Runtime.WorkshopCount = tonumber(cur) or Runtime.WorkshopCount
                Runtime.WorkshopGoal = tonumber(goal) or 7
            end
        end
        local ratio = math.clamp(Runtime.WorkshopCount / math.max(1, Runtime.WorkshopGoal), 0, 1)
        SetStatus(
            string.format("Workshop (%d/%d)", Runtime.WorkshopCount, Runtime.WorkshopGoal),
            "Filling requested toy gift boxes...",
            0.40 + ratio * 0.25
        )
        if Runtime.WorkshopCount >= Runtime.WorkshopGoal then
            return
        end

        if not workshop then
            return
        end
        local giftsFolder = workshop:FindFirstChild("Gifts")
        local cache = giftsFolder and giftsFolder:FindFirstChild("Cache")
        local toyBoxes = workshop:FindFirstChild("ToyBoxes")
        if not cache or not toyBoxes then
            return
        end

        local carriedToy = char and char:GetAttribute("Toy")
        local bestGift, bestNeeded = nil, nil
        local carriedMatchGift, carriedMatchNeeded = nil, nil
        for _, gift in ipairs(cache:GetChildren()) do
            if gift:GetAttribute("Completed") ~= true and gift:GetAttribute("Collected") ~= true then
                local box = gift:FindFirstChild("Box")
                local pp = box and box:FindFirstChildOfClass("ProximityPrompt")
                if box and box:IsA("BasePart") and pp and pp.Enabled and box.Position.Magnitude < 500 then
                    local needed = GetWorkshopNeededToys(gift)
                    if #needed > 0 then
                        if type(carriedToy) == "string" and carriedToy ~= "" then
                            for _, req in ipairs(needed) do
                                if req.Toy == carriedToy and (not carriedMatchNeeded or #needed < #carriedMatchNeeded) then
                                    carriedMatchGift = gift
                                    carriedMatchNeeded = needed
                                    break
                                end
                            end
                        end
                        if not bestNeeded or #needed < #bestNeeded then
                            bestGift = gift
                            bestNeeded = needed
                        end
                    end
                end
            end
        end

        if carriedMatchGift and carriedMatchNeeded then
            bestGift = carriedMatchGift
            bestNeeded = carriedMatchNeeded
        end

        if not bestGift or not bestNeeded then
            task.wait(0.15)
            return
        end

        local chosenReq = bestNeeded[1]
        if type(carriedToy) == "string" then
            for _, req in ipairs(bestNeeded) do
                if req.Toy == carriedToy then
                    chosenReq = req
                    break
                end
            end
        end

        if carriedToy ~= chosenReq.Toy then
            local tb = toyBoxes:FindFirstChild(chosenReq.Toy)
            local tpp = tb and tb:FindFirstChildWhichIsA("ProximityPrompt", true)
            local tbPart = tb and ((tb:IsA("Model") and tb.PrimaryPart) or tb:FindFirstChildWhichIsA("BasePart"))
            if tbPart and tpp and tpp.Enabled then
                SafeTeleportChar(tbPart.CFrame * CFrame.new(0, 3, 2), false)
                task.wait(0.1)
                SafeFirePrompt(tpp)
                local tPick = os.clock()
                while (os.clock() - tPick) < 0.7 and not Disconnected and Runtime.Running do
                    local c = LocalPlayer.Character
                    if c and c:GetAttribute("Toy") == chosenReq.Toy then
                        break
                    end
                    task.wait(0.05)
                end
            end
        end

        char = LocalPlayer.Character
        if char and char:GetAttribute("Toy") == chosenReq.Toy and bestGift.Parent == cache and bestGift:GetAttribute("Completed") ~= true then
            local box = bestGift:FindFirstChild("Box")
            local gpp = box and box:FindFirstChildOfClass("ProximityPrompt")
            if box and box:IsA("BasePart") and gpp and gpp.Enabled then
                SafeTeleportChar(CFrame.new(box.Position + Vector3.new(0, 3, 0)), false)
                task.wait(0.1)
                SafeFirePrompt(gpp)
                task.wait(0.14)
            end
        end
        return
    end

    -- Phase 1C: Obby Checkpoints & Finish
    if obby and obbyFinish and obbyFinish:IsA("BasePart") and obbyFinishActive then
        Runtime.Part1Phase = 3
        local cps = obby:FindFirstChild("CheckPoints")
        if cps and Runtime.ObbyCP < 4 then
            for idx = Runtime.ObbyCP + 1, 4 do
                if not Runtime.Running or Disconnected then
                    return
                end
                local cp = cps:FindFirstChild(tostring(idx))
                if cp and cp:IsA("BasePart") then
                    SetStatus("Chapter 1 Obby", string.format("Reaching checkpoint %d/4...", idx), 0.65 + (idx / 4) * 0.08)
                    SafeTeleportChar(cp.CFrame + Vector3.new(0, 4, 0), false)
                    task.wait(0.32)
                    Runtime.ObbyCP = idx
                end
            end
        end

        SetStatus("Chapter 1 Obby", "Touching Obby Finish to unlock Chapter 2...", 0.74)
        local rcParams = RaycastParams.new()
        rcParams.FilterType = Enum.RaycastFilterType.Exclude
        local excl = { obbyFinish }
        if char then
            table.insert(excl, char)
        end
        rcParams.FilterDescendantsInstances = excl
        local ray = workspace:Raycast(obbyFinish.Position + Vector3.new(0, 10, 0), Vector3.new(0, -100, 0), rcParams)
        local landPos = ray and (ray.Position + Vector3.new(0, 3, 0)) or obbyFinish.Position
        SafeTeleportChar(CFrame.new(landPos), false)
        task.wait(0.2)
        SafeTouchPart(obbyFinish, 0.15)
        ArmTeleportContinuation()

        local objLbl = pg and pg:FindFirstChild("Objective") and pg.Objective:FindFirstChild("Label")
        if objLbl and objLbl:IsA("TextLabel") and string.find(objLbl.Text, "made it through") then
            SetStatus("Chapter 1 Complete", "Teleporting to Chapter 2 (Reindeer Racing)...", 0.76)
            task.wait(2.0)
        end
        return
    end

    -- Phase 1A: Enter Workshop Trigger
    if Runtime.Part1Phase == 0 and not IsCutsceneActive() then
        local tpIn = gameplay:FindFirstChild("TeleportIn")
        local tpTouch = tpIn and tpIn:FindFirstChild("Touch")
        if tpTouch and tpTouch:IsA("BasePart") and hrp then
            local objLbl = pg and pg:FindFirstChild("Objective") and pg.Objective:FindFirstChild("Label")
            local objText = (objLbl and objLbl:IsA("TextLabel")) and objLbl.Text or ""
            if string.find(objText, "found Santa") then
                Runtime.Part1Phase = 1
                return
            end
            if objText == "" or string.find(objText, "Find Santa") or string.find(objText, "Workshop") then
                SetStatus("Chapter 1 Intro", "Entering Santa's Workshop trigger...", 0.35)
                SafeTeleportChar(tpTouch.CFrame, false)
                task.wait(0.15)
                SafeTouchPart(tpTouch, 0.15)
                task.wait(1.0)
                local afterLbl = pg and pg:FindFirstChild("Objective") and pg.Objective:FindFirstChild("Label")
                local afterText = (afterLbl and afterLbl:IsA("TextLabel")) and afterLbl.Text or ""
                if IsCutsceneActive() or string.find(afterText, "found Santa") then
                    Runtime.Part1Phase = 1
                end
            end
        end
    end
end

local SuppressedObstacles: { [Instance]: boolean } = setmetatable({}, { __mode = "k" })

local function SuppressObstacleCollisions(obstaclesFolder: Instance?)
    if not obstaclesFolder then
        return
    end
    for _, inst in ipairs(obstaclesFolder:GetDescendants()) do
        if inst:IsA("BasePart") and not SuppressedObstacles[inst] then
            SuppressedObstacles[inst] = true
            inst.CanTouch = false
            inst.CanCollide = false
        end
    end
end

local function ChooseBestRaceLane(rr: Instance, hrpPos: Vector3, startX: number): number
    local obstacles = rr:FindFirstChild("Obstacles")
    local boosts = rr:FindFirstChild("Boosts")
    local scores: { [number]: number } = {}
    for _, offset in ipairs(LANES) do
        scores[offset] = 0
    end

    if obstacles then
        for _, obs in ipairs(obstacles:GetChildren()) do
            local pos = obs:IsA("BasePart") and obs.Position or obs:GetPivot().Position
            local dz = hrpPos.Z - pos.Z
            if dz > -15 and dz < 140 then
                local obsOffset = pos.X - startX
                for _, offset in ipairs(LANES) do
                    if math.abs(obsOffset - offset) <= 10 then
                        scores[offset] -= 1000
                    end
                end
            end
        end
    end

    if boosts then
        for _, boost in ipairs(boosts:GetChildren()) do
            local pos = boost:IsA("BasePart") and boost.Position or boost:GetPivot().Position
            local dz = hrpPos.Z - pos.Z
            if dz > 5 and dz < 180 then
                local bOffset = pos.X - startX
                for _, offset in ipairs(LANES) do
                    if math.abs(bOffset - offset) <= 10 then
                        scores[offset] += (200 - dz)
                    end
                end
            end
        end
    end

    local bestOffset = 0
    local bestScore = -math.huge
    for _, offset in ipairs(LANES) do
        local s = scores[offset]
        if s > bestScore then
            bestScore = s
            bestOffset = offset
        end
    end
    return startX + bestOffset
end

local function StepW2024Part2()
    if Runtime.HasBadge and not Config.ReplayIfOwned then
        Runtime.RunCompleted = true
        Runtime.Running = false
        SetStatus("Completed", "Giftsplosion badge already owned (" .. REWARD_NAME .. ").", 1.0)
        return
    end

    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local diedGui = pg and pg:FindFirstChild("Died")
    if diedGui and diedGui:IsA("ScreenGui") and diedGui.Enabled then
        SetStatus("Recovery", "Race failed; returning to W2024 Lobby...", 0.75)
        ArmTeleportContinuation()
        local lobbyId = workspace:GetAttribute("LobbyID") or PLACE_IDS.W2024_LOBBY
        pcall(TeleportService.Teleport, TeleportService, lobbyId, LocalPlayer)
        task.wait(5)
        return
    end

    local gameState = workspace:GetAttribute("GameState")
    local finishedAttr = LocalPlayer:GetAttribute("Finished") == true

    if finishedAttr or gameState == "SleighSurfers" then
        SetStatus("Verifying Badge", "Race finished! Checking Giftsplosion badge...", 0.96)
        local verified = false
        for _ = 1, 5 do
            local ok, owned = CheckGiftsplosionBadge()
            if ok and owned then
                verified = true
                break
            end
            task.wait(1.2)
        end
        Runtime.RunCompleted = true
        Runtime.Running = false
        if verified or Runtime.HasBadge then
            SetStatus("Completed", "Giftsplosion badge verified (" .. REWARD_NAME .. " UGC)!", 1.0)
        else
            SetStatus("Race Finished", "FinishLine crossed; badge API may take a moment to sync.", 0.98)
        end
        return
    end

    TrySkipCutscene()

    local gameplay = workspace:FindFirstChild("Gameplay")
    local rr = gameplay and gameplay:FindFirstChild("ReindeerRace")
    if not rr then
        SetStatus("Chapter 2 Wait", "Waiting for ReindeerRace track...", 0.76)
        return
    end

    local startPart = rr:FindFirstChild("Start")
    local finishLine = rr:FindFirstChild("FinishLine")
    if not startPart or not startPart:IsA("BasePart") or not finishLine or not finishLine:IsA("BasePart") then
        SetStatus("Chapter 2 Wait", "Waiting for Start/FinishLine parts...", 0.76)
        return
    end

    if gameState ~= "ReindeerRace" or LocalPlayer:GetAttribute("Racing") ~= true then
        SetStatus("Chapter 2 Intro", "Waiting for Reindeer Race countdown...", 0.78)
        return
    end

    SuppressObstacleCollisions(rr:FindFirstChild("Obstacles"))

    local char, _, hrp = GetCharAndHRP()
    if not char or not hrp then
        return
    end

    local totalDist = math.max(1, math.abs(startPart.Position.Z - finishLine.Position.Z))
    local targetY = startPart.Position.Y
    local lastStep = os.clock()
    local lastFinishTouch = 0

    while Runtime.Running and not Disconnected do
        if LocalPlayer:GetAttribute("Finished") == true or workspace:GetAttribute("GameState") ~= "ReindeerRace" then
            break
        end
        local now = os.clock()
        local dt = math.clamp(now - lastStep, 0.01, 0.08)
        lastStep = now

        local curChar, _, curHrp = GetCharAndHRP()
        if not curChar or not curHrp then
            break
        end

        if LocalPlayer:GetAttribute("CanMove") ~= true then
            SetStatus("Reindeer Race", "Waiting for start signal...", 0.78)
            task.wait(0.05)
        else
            local laneX = ChooseBestRaceLane(rr, curHrp.Position, startPart.Position.X)
            if Config.FastReindeerGlide then
                local nextZ = curHrp.Position.Z - (145 * dt)
                if nextZ <= finishLine.Position.Z + 8 then
                    curHrp.CFrame = CFrame.new(finishLine.Position.X, targetY, finishLine.Position.Z - 6)
                    SafeTouchPart(finishLine, 0.12)
                    task.wait(0.45)
                    break
                else
                    curHrp.CFrame = CFrame.new(laneX, targetY, nextZ)
                end
            else
                local newX = curHrp.Position.X + math.clamp(laneX - curHrp.Position.X, -140 * dt, 140 * dt)
                curHrp.CFrame = CFrame.new(newX, targetY, curHrp.Position.Z)
                if math.abs(curHrp.Position.Z - finishLine.Position.Z) <= 25 and (now - lastFinishTouch) >= 0.5 then
                    lastFinishTouch = now
                    SafeTouchPart(finishLine, 0.12)
                end
            end

            local cov = math.clamp((startPart.Position.Z - curHrp.Position.Z) / totalDist, 0, 1)
            Runtime.RacePct = cov
            SetStatus(
                string.format("Reindeer Race (%d%%)", math.floor(cov * 100 + 0.5)),
                Config.FastReindeerGlide and "Gliding safely along clear lanes..." or "Steering lanes toward FinishLine...",
                0.78 + cov * 0.20
            )
            UI.Update()
            RunService.Heartbeat:Wait()
        end
    end
end

-- ============================================================================
-- CONTROLLER LIFECYCLE & COORDINATOR LOOP
-- ============================================================================

BuildNativeUI()

local InstanceController = {}
function InstanceController.Destroy()
    if Disconnected then
        return
    end
    Disconnected = true
    SessionGen += 1
    Runtime.Running = false
    if SaveDebounceThread then
        pcall(task.cancel, SaveDebounceThread)
        SaveDebounceThread = nil
    end
    if ConfigDirty then
        SaveConfigImmediate()
    end
    for _, cb in ipairs(CleanupCallbacks) do
        pcall(cb)
    end
    table.clear(CleanupCallbacks)
    for _, conn in ipairs(Connections) do
        pcall(function()
            conn:Disconnect()
        end)
    end
    table.clear(Connections)
    if ScreenGuiRef then
        pcall(function()
            ScreenGuiRef:Destroy()
        end)
        ScreenGuiRef = nil
    end
    if _G[INSTANCE_KEY] == InstanceController then
        _G[INSTANCE_KEY] = nil
    end
end
DestroyInstance = InstanceController.Destroy
_G[INSTANCE_KEY] = InstanceController

local MyGen = SessionGen
task.spawn(function()
    Runtime.PlaceRole = DetectPlaceRole()
    CheckGiftsplosionBadge()
    if Runtime.HasBadge and not Config.ReplayIfOwned then
        Runtime.RunCompleted = true
        Runtime.Running = false
        SetStatus("Completed", "Giftsplosion badge already owned (" .. REWARD_NAME .. ").", 1.0)
    else
        SetStatus("Ready", "Detected " .. Runtime.PlaceRole .. ". Automation active.", 0.05)
    end
    UI.Update(true)

    while not Disconnected and MyGen == SessionGen do
        Runtime.PlaceRole = DetectPlaceRole()
        if Runtime.Running then
            local okStep, errStep = pcall(function()
                if Runtime.PlaceRole == "MainDTI" then
                    StepMainDTI()
                elseif Runtime.PlaceRole == "W2024_Lobby" then
                    StepW2024Lobby()
                elseif Runtime.PlaceRole == "W2024_Part1" then
                    StepW2024Part1()
                elseif Runtime.PlaceRole == "W2024_Part2" then
                    StepW2024Part2()
                elseif Runtime.PlaceRole == "W2024_Part3" then
                    SetStatus("Wrong Chapter", "In Chapter 3; return to W2024 Lobby or Chapter 2.", 0.5)
                else
                    StepMainDTI()
                end
            end)
            if not okStep then
                Runtime.Retries += 1
                SetStatus("Recovered Error", tostring(errStep):sub(1, 90), Runtime.Progress)
                task.wait(0.8)
            end
        else
            if not Runtime.RunCompleted then
                SetStatus("Paused", "Press 'Start Automation' to continue.", Runtime.Progress)
            end
        end
        UI.Update()
        task.wait(0.25)
    end
end)
