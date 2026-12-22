--// =========================================================================
--// [Giftsplosion] Caramel — Free UGC Automation ("8-Bit Caramel Candy")
--// Target Badge: 4324461726513786 ("One Last Present" -> Giftsplosion 2026 UGC)
--// YouTube Credit: @FhriiXPloit
--// =========================================================================

local TARGET_PLACE_ID = 120919334665902
local TARGET_BADGE_ID = 4324461726513786
local STORY_ID = "christmasWorkshop"
local TUTORIAL_ID = "arrivalTutorial"
local SCRIPT_KEY = "__CaramelGiftsplosionHub"
local GUI_NAME = "CaramelGiftsplosionUgcGui"
local SETTINGS_FILE = "caramel_giftsplosion_ugc_settings.json"

-- Single-instance teardown before starting fresh
do
    local prev = _G[SCRIPT_KEY]
    if type(prev) == "table" and type(prev.Cleanup) == "function" then
        pcall(prev.Cleanup)
    end
    _G[SCRIPT_KEY] = nil
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local okCoreGui, CoreGui = pcall(game.GetService, game, "CoreGui")
CoreGui = okCoreGui and CoreGui or nil
local HttpService = game:GetService("HttpService")
local BadgeService = game:GetService("BadgeService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
    LocalPlayer = Players.LocalPlayer
end

-- =========================================================================
-- Lifecycle & Connection Registry
-- =========================================================================
local State = {
    Destroyed = false,
    Running = false,
    WorkerThread = nil,
    UiThread = nil,
    Connections = {},
    Modules = {},
    LastBadgeCheckAt = 0,
    HasBadge = false,
    BadgeChecked = false,
    StatusText = "Ready — Press Start to earn Giftsplosion UGC",
    LastError = nil,
    StepRetries = {},
    StageEnteredAt = os.clock(),
    LastStageKey = "",
}

local function TrackConn(conn)
    if conn then
        table.insert(State.Connections, conn)
    end
    return conn
end

-- =========================================================================
-- Dual-Identity SafeRequire Bridge
-- =========================================================================
local function SafeRequire(mod)
    if typeof(mod) ~= "Instance" or not mod:IsA("ModuleScript") then
        return false, "Invalid ModuleScript"
    end
    if State.Modules[mod] ~= nil then
        return true, State.Modules[mod]
    end
    local oldId = nil
    if type(getthreadidentity) == "function" and type(setthreadidentity) == "function" then
        local okId, id = pcall(getthreadidentity)
        if okId and type(id) == "number" then
            oldId = id
            pcall(setthreadidentity, 2)
        end
    end
    local ok, res = pcall(require, mod)
    if oldId ~= nil then
        pcall(setthreadidentity, oldId)
    end
    if ok then
        State.Modules[mod] = res
    end
    return ok, res
end

-- =========================================================================
-- Safe UI Container Resolution (gethui / CoreGui / PlayerGui)
-- =========================================================================
local function IsUiRootAccessible(root)
    if typeof(root) ~= "Instance" then
        return false
    end
    local okTop = pcall(function()
        local _ = root:FindFirstChild("__CaramelUiProbe")
        local probe = Instance.new("Folder")
        probe.Name = "__CaramelUiProbe"
        probe.Parent = root
        probe:Destroy()
    end)
    if not okTop then
        return false
    end
    if type(getthreadidentity) == "function" and type(setthreadidentity) == "function" then
        local okGet, oldId = pcall(getthreadidentity)
        if okGet and type(oldId) == "number" then
            local okId2 = pcall(function()
                setthreadidentity(2)
                local probe = Instance.new("Folder")
                probe.Name = "__CaramelUiId2Probe"
                probe.Parent = root
                local _ = probe.Name
                probe:Destroy()
            end)
            pcall(setthreadidentity, oldId)
            if not okId2 then
                return false
            end
        end
    end
    local done, okSpawn = false, false
    task.spawn(function()
        okSpawn = pcall(function()
            local probe = Instance.new("Folder")
            probe.Name = "__CaramelUiSpawnProbe"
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

-- =========================================================================
-- Settings Persistence
-- =========================================================================
local DefaultSettings = {
    autoStart = false,
    autoFinishTutorial = true,
    autoSkipCutscenes = true,
    minimized = false,
    posX = 0.5,
    posY = 0.5,
    actionDelay = 0.25,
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

-- =========================================================================
-- Game Module Accessors (Lazy & Defensive)
-- =========================================================================
local Mods = {}

local function GetMods()
    if Mods._loaded then
        return Mods
    end
    local ps = LocalPlayer:WaitForChild("PlayerScripts", 15)
    if not ps then
        return nil
    end
    local tsClient = ps:WaitForChild("TS", 15)
    local tsShared = ReplicatedStorage:WaitForChild("TS", 15)
    local rbxtsInc = ReplicatedStorage:WaitForChild("rbxts_include", 15)
    if not tsClient or not tsShared or not rbxtsInc then
        return nil
    end

    local function req(inst)
        local ok, m = SafeRequire(inst)
        return ok and m or nil
    end

    Mods.Network = req(tsClient:FindFirstChild("network"))
    local store = tsClient:FindFirstChild("store")
    if store then
        Mods.PlayerSelectors = req(store:FindFirstChild("player-selectors-atom"))
        Mods.ActiveScene = req(store:FindFirstChild("active-scene-atom"))
        Mods.SceneLoaded = req(store:FindFirstChild("scene-loaded-atom"))
        Mods.Conversation = req(store:FindFirstChild("conversation-atom"))
        Mods.Cutscene = req(store:FindFirstChild("cutscene-atom"))
        Mods.WindowAtom = req(store:FindFirstChild("window-atom"))
        Mods.QuestAtom = req(store:FindFirstChild("quest-atom"))
        Mods.GuidancePlan = req(store:FindFirstChild("story-guidance-plan-atom"))
        Mods.ChristmasPresent = req(store:FindFirstChild("christmas-present-atom"))
        Mods.WorldBlocked = req(store:FindFirstChild("world-interactions-blocked-atom"))
        Mods.TeleportTrans = req(store:FindFirstChild("teleport-transition-atom"))
    end

    local actions = tsClient:FindFirstChild("actions")
    if actions then
        Mods.TeleportActions = req(actions:FindFirstChild("teleport-actions"))
    end

    local utilsClient = tsClient:FindFirstChild("utilities")
    if utilsClient then
        Mods.SceneReqCtx = req(utilsClient:FindFirstChild("scene-request-context"))
    end

    local dataShared = tsShared:FindFirstChild("data")
    if dataShared then
        Mods.ChristmasWorkshop = req(dataShared:FindFirstChild("christmas-workshop"))
        Mods.WrappingTuning = req(dataShared:FindFirstChild("wrapping-tuning"))
        Mods.Crops = req(dataShared:FindFirstChild("crops"))
        local ifaceData = dataShared:FindFirstChild("interface")
        if ifaceData then
            Mods.WindowsData = req(ifaceData:FindFirstChild("windows"))
        end
    end

    local utilsShared = tsShared:FindFirstChild("utilities")
    if utilsShared then
        Mods.WrappingSim = req(utilsShared:FindFirstChild("wrapping-simulation"))
    end

    local nodeMods = rbxtsInc:FindFirstChild("node_modules")
    if nodeMods then
        local caramel = nodeMods:FindFirstChild("@caramel")
        if caramel then
            local sugarOut = caramel:FindFirstChild("sugar") and caramel.sugar:FindFirstChild("out")
            Mods.Sugar = sugarOut and req(sugarOut) or nil
            local lolliOut = caramel:FindFirstChild("lollipop") and caramel.lollipop:FindFirstChild("out")
            Mods.Lollipop = lolliOut and req(lolliOut) or nil
        end
        local flamework = nodeMods:FindFirstChild("@flamework")
        if flamework and flamework:FindFirstChild("core") and flamework.core:FindFirstChild("out") then
            Mods.FlameworkMod = req(flamework.core.out)
        end
    end

    Mods._loaded = Mods.Network ~= nil and Mods.PlayerSelectors ~= nil
    return Mods
end

local function ResolveController(identifier)
    local m = GetMods()
    if not m or not m.FlameworkMod or not m.FlameworkMod.Flamework then
        return nil
    end
    local ok, ctrl = pcall(function()
        return m.FlameworkMod.Flamework.resolveDependency(identifier)
    end)
    return ok and ctrl or nil
end

-- =========================================================================
-- Deterministic Wrapping Minigame Solver (Verified Exact Math + Fallback)
-- =========================================================================
local FALLBACK_SEQUENCES = {
    maya = { "cut", "fold", "bow" },
    kalt = { "cut", "fold", "pull", "bow" },
    rowan = { "fold", "hammer", "pull", "bow" },
    kevin = { "cut", "fold", "hammer", "pull", "bow" },
}
local FALLBACK_RECIPIENTS = { "maya", "kalt", "rowan", "kevin" }
local FALLBACK_GIFTS = {
    maya = "watering-can",
    kalt = "compass",
    rowan = "hammer",
    kevin = "book",
}

local function ComputePerfectWrappingTasksFallback(userId, recipient)
    local idx = table.find(FALLBACK_RECIPIENTS, recipient) or 0
    local seed = math.abs(userId) * 10 + (idx - 1)
    local seq = FALLBACK_SEQUENCES[recipient]
    local m = GetMods()
    local tuning = m and m.WrappingTuning and m.WrappingTuning.WRAPPING_TUNING or {
        markerSweepsPerSecond = 0.6,
        zoneWidth = 0.26,
        minimumPressIntervalSeconds = 0.2,
        foldHits = 2,
        bowHits = 2,
        cutSnips = 8,
        hammerTaps = 6,
        pullSweepsPerSecond = 0.5,
        pullZoneLowest = 0.55,
        pullZoneHighest = 0.85,
    }

    local function nextMarkerTime(center, minTime)
        local speed = tuning.markerSweepsPerSecond
        local base = math.floor(minTime * speed / 2) * 2
        local first = true
        local offset = 0
        while true do
            if first then
                first = false
            else
                offset = offset + 2
            end
            for _, v in ipairs({ center, 2 - center }) do
                local t = (base + offset + v) / speed
                if t >= minTime then
                    return t
                end
            end
        end
    end

    local result = {}
    for i, kind in ipairs(seq) do
        local taskSeed = seed * 8 + (i - 1)
        local target = 1
        if kind == "cut" then target = tuning.cutSnips
        elseif kind == "hammer" then target = tuning.hammerTaps
        elseif kind == "fold" then target = tuning.foldHits
        elseif kind == "bow" then target = tuning.bowHits
        end

        if kind == "cut" or kind == "hammer" then
            local times = {}
            for k = 1, target do
                table.insert(times, k * 0.15)
            end
            result[i] = times
        elseif kind == "pull" then
            local rand = Random.new(taskSeed * 4):NextNumber()
            local rawCenter = tuning.pullZoneLowest + rand * (tuning.pullZoneHighest - tuning.pullZoneLowest)
            local center = math.clamp(rawCenter, tuning.zoneWidth / 2, 1 - tuning.zoneWidth / 2)
            result[i] = { 0, center / tuning.pullSweepsPerSecond }
        else
            local times = {}
            local countVal = 0
            local lastAt = nil
            while countVal < target do
                local rand = Random.new(taskSeed * 4 + countVal):NextNumber()
                local rawCenter = 0.2 + rand * 0.6
                local center = math.clamp(rawCenter, tuning.zoneWidth / 2, 1 - tuning.zoneWidth / 2)
                local minT = (lastAt == nil) and 0 or (lastAt + tuning.minimumPressIntervalSeconds)
                local t = nextMarkerTime(center, minT)
                table.insert(times, t)
                countVal = countVal + 1
                lastAt = t
            end
            result[i] = times
        end
    end
    return result
end

local function BuildWrapPayload(recipient)
    local m = GetMods()
    local cwData = m and m.ChristmasWorkshop
    local ws = m and m.WrappingSim
    local tasks
    if ws and ws.getWrappingSeed and ws.getWrappingSequence and ws.getPerfectWrappingTasks then
        local seed = ws.getWrappingSeed(LocalPlayer.UserId, recipient)
        local seq = ws.getWrappingSequence(recipient)
        tasks = ws.getPerfectWrappingTasks(seed, seq)
    else
        tasks = ComputePerfectWrappingTasksFallback(LocalPlayer.UserId, recipient)
    end
    local gift = (cwData and cwData.PRESENT_GIFTS and cwData.PRESENT_GIFTS[recipient] and cwData.PRESENT_GIFTS[recipient][1])
        or FALLBACK_GIFTS[recipient]
    local paper = (cwData and cwData.WRAPPING_PAPERS and cwData.WRAPPING_PAPERS[1]) or "red"
    local ribbon = (cwData and cwData.WRAPPING_RIBBONS and cwData.WRAPPING_RIBBONS[1]) or "gold"
    return {
        recipient = recipient,
        gift = gift,
        paper = paper,
        ribbon = ribbon,
        tasks = tasks,
    }
end

-- =========================================================================
-- State & Verification Helpers
-- =========================================================================
local function CheckBadgeOwnership(force)
    local now = os.clock()
    if not force and State.BadgeChecked and (now - State.LastBadgeCheckAt) < 3.0 then
        return State.HasBadge
    end
    State.LastBadgeCheckAt = now
    local ok, owned = pcall(function()
        return BadgeService:UserHasBadgeAsync(LocalPlayer.UserId, TARGET_BADGE_ID)
    end)
    if ok then
        State.BadgeChecked = true
        State.HasBadge = owned == true
    end
    return State.HasBadge
end

local function GetQuestsState()
    local m = GetMods()
    if not m or not m.PlayerSelectors or not m.PlayerSelectors.localQuestsAtom then
        return nil
    end
    local ok, q = pcall(m.PlayerSelectors.localQuestsAtom)
    return ok and q or nil
end

local function GetMailList()
    local m = GetMods()
    if not m or not m.PlayerSelectors or not m.PlayerSelectors.localMailAtom then
        return {}
    end
    local ok, mail = pcall(m.PlayerSelectors.localMailAtom)
    return (ok and type(mail) == "table") and mail or {}
end

local function GetActiveScene()
    local m = GetMods()
    if not m then
        return nil, false
    end
    local sceneId = m.ActiveScene and m.ActiveScene.activeSceneIdAtom and m.ActiveScene.activeSceneIdAtom() or nil
    local loaded = m.SceneLoaded and m.SceneLoaded.sceneLoadedAtom and m.SceneLoaded.sceneLoadedAtom() or false
    return sceneId, loaded == true
end

local function ClearBlockingUI()
    local m = GetMods()
    if not m then
        return
    end
    if m.WindowAtom and m.WindowAtom.windowAtom and m.WindowsData and m.WindowsData.WindowId then
        local cur = m.WindowAtom.windowAtom()
        if cur ~= m.WindowsData.WindowId.NONE then
            pcall(m.WindowAtom.windowAtom, m.WindowsData.WindowId.NONE)
        end
    end
    if m.QuestAtom and m.QuestAtom.questUiFocusedAtom then
        if m.QuestAtom.questUiFocusedAtom() then
            pcall(m.QuestAtom.questUiFocusedAtom, false)
        end
    end
end

local function PumpConversationAndCutscene(allowSkip)
    local m = GetMods()
    if not m then
        return false
    end
    local acted = false

    -- Handle cutscenes: NEVER skip christmas-last-present (its onSkip cancels it!)
    if allowSkip and m.Cutscene and m.Cutscene.cutsceneAtom then
        local cut = m.Cutscene.cutsceneAtom()
        if cut and cut.activePresentationId and cut.skippable then
            local pid = tostring(cut.activePresentationId)
            if not pid:find("last%-present") then
                m.Network.Signals.cutsceneSkipRequested:Fire()
                acted = true
            end
        end
    end

    -- Handle active dialogue & choices
    if m.Conversation and m.Conversation.conversationAtom then
        local conv = m.Conversation.conversationAtom()
        if conv and conv.active then
            if conv.choices and #conv.choices > 0 then
                local dlgCtrl = ResolveController("client/controllers/presentation/dialogue-controller@DialogueController")
                if dlgCtrl then
                    pcall(function()
                        dlgCtrl:selectChoice(0)
                    end)
                end
            else
                m.Network.Signals.conversationActivated:Fire()
            end
            acted = true
        end
    end

    -- Handle last-present recipient picker modal if open
    if m.ChristmasPresent and m.ChristmasPresent.christmasPresentPickerAtom then
        local picker = m.ChristmasPresent.christmasPresentPickerAtom()
        if picker and not picker.sending and picker.userIds and #picker.userIds > 0 then
            pcall(picker.choose, picker.userIds[1])
            acted = true
        end
    end

    return acted
end

local function MoveCharacterTo3D(pos3)
    local m = GetMods()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp or not pos3 then
        return false
    end
    hrp.CFrame = CFrame.new(pos3.X, hrp.Position.Y, pos3.Z)
    if m and m.Network and m.Network.Events and m.Network.Events.reportCharacterMove then
        pcall(function()
            m.Network.Events.reportCharacterMove:fire(
                hrp:GetAttribute("MovementEpoch") or 0,
                pos3.X,
                pos3.Z,
                os.clock()
            )
        end)
    end
    return true
end

local function MoveCharacterToSugar2D(v2)
    local m = GetMods()
    if not m or not m.Sugar or not m.Sugar.Sugar or not v2 then
        return false
    end
    local rPos = m.Sugar.Sugar.toRobloxCollisionPosition(v2)
    return MoveCharacterTo3D(rPos)
end

local function FindPrompt(filterFn)
    local best, bestScore = nil, -1e9
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("ProximityPrompt") and d.Parent and d.Parent:IsA("BasePart") then
            local ok, match, score = pcall(filterFn, d, d.Parent, hrp)
            if ok and match then
                local s = score or (hrp and -(d.Parent.Position - hrp.Position).Magnitude or 0)
                if s > bestScore then
                    bestScore = s
                    best = d
                end
            end
        end
    end
    return best
end

local function MoveAndFirePrompt(prompt)
    if not prompt or not prompt.Parent or not prompt.Parent:IsA("BasePart") then
        return false
    end
    ClearBlockingUI()
    MoveCharacterTo3D(prompt.Parent.Position)
    task.wait(0.35)
    if not prompt.Parent then
        return false
    end
    if not prompt.Enabled then
        -- Wait briefly for proximityPromptArbiter to enable prompt after move
        local t0 = os.clock()
        while not prompt.Enabled and (os.clock() - t0) < 1.2 do
            task.wait(0.1)
        end
    end
    if prompt.Enabled and type(fireproximityprompt) == "function" then
        pcall(fireproximityprompt, prompt)
        return true
    end
    return false
end

local function WaitUntilScene(targetScene, timeoutSec)
    local t0 = os.clock()
    while State.Running and not State.Destroyed and (os.clock() - t0) < (timeoutSec or 15) do
        PumpConversationAndCutscene(Settings.autoSkipCutscenes)
        local sc, loaded = GetActiveScene()
        if sc == targetScene and loaded then
            return true
        end
        task.wait(0.2)
    end
    local sc, loaded = GetActiveScene()
    return sc == targetScene and loaded
end

-- =========================================================================
-- Milestone Computation (for BenchNote UI & Progress Bar)
-- =========================================================================
local MILESTONES = {
    { id = "tutorial", label = "1. Complete Arrival Tutorial" },
    { id = "read-letter", label = "2. Read Captain Walnut's Letter" },
    { id = "meet-walnut", label = "3. Meet Captain Walnut & Enter Workshop" },
    { id = "wake-coyan", label = "4. Wake Coyan & Get Gift List" },
    { id = "wrap-presents", label = "5. Wrap All 4 Presents (Maya/Rowan/Kalt/Kevin)" },
    { id = "meet-at-sled", label = "6. Board Sled & Depart Workshop" },
    { id = "deliver-maya", label = "7. Deliver Presents at Maya's Party" },
    { id = "deliver-kalt", label = "8. Deliver Presents at Kalt's Party" },
    { id = "send-present", label = "9. Send / Settle Final Mystery Present" },
    { id = "finale", label = "10. Return to Workshop & Earn UGC Badge" },
}

local STAGE_TO_MILESTONE_IDX = {
    ["read-letter"] = 2,
    ["meet-walnut"] = 3,
    ["wake-coyan"] = 4,
    ["wrap-presents"] = 5,
    ["meet-at-sled"] = 6,
    ["deliver-maya"] = 7,
    ["deliver-kalt"] = 8,
    ["send-present"] = 9,
    ["return-to-workshop"] = 10,
}

local function GetMilestoneSnapshot()
    local q = GetQuestsState()
    local completedCw = q and q.completed and q.completed[STORY_ID] ~= nil
    local completedTut = q and q.completed and q.completed[TUTORIAL_ID] ~= nil
    local cwActive = q and q.active and q.active[STORY_ID]
    local tutActive = q and q.active and q.active[TUTORIAL_ID]

    local currentIdx = 1
    if State.HasBadge or completedCw then
        currentIdx = #MILESTONES + 1
    elseif cwActive and cwActive.stageId and STAGE_TO_MILESTONE_IDX[cwActive.stageId] then
        currentIdx = STAGE_TO_MILESTONE_IDX[cwActive.stageId]
    elseif completedTut then
        currentIdx = 2
    elseif tutActive then
        currentIdx = 1
    end

    local wrapCount = 0
    if cwActive and cwActive.distinctKeys and cwActive.distinctKeys["wrap-presents"] and cwActive.distinctKeys["wrap-presents"].presents then
        wrapCount = #cwActive.distinctKeys["wrap-presents"].presents
    elseif currentIdx > 5 then
        wrapCount = 4
    end

    local states = {}
    local doneCount = 0
    for i = 1, #MILESTONES do
        if i < currentIdx then
            states[i] = "done"
            doneCount = doneCount + 1
        elseif i == currentIdx then
            states[i] = "current"
        else
            states[i] = "open"
        end
    end

    local fraction = doneCount / #MILESTONES
    if currentIdx == 5 and wrapCount > 0 then
        fraction = (4 + (wrapCount / 4)) / #MILESTONES
    end

    return {
        states = states,
        currentIdx = currentIdx,
        doneCount = doneCount,
        totalCount = #MILESTONES,
        fraction = math.clamp(fraction, 0, 1),
        wrapCount = wrapCount,
        tutStage = tutActive and tutActive.stageId or (completedTut and "completed" or "none"),
        cwStage = cwActive and cwActive.stageId or (completedCw and "completed" or "none"),
        cwActive = cwActive,
        tutActive = tutActive,
    }
end

-- =========================================================================
-- Arrival Tutorial Prerequisite Handler (Full Coverage)
-- =========================================================================
local function StepArrivalTutorial(tutActive)
    local m = GetMods()
    if not m then
        return
    end
    local stage = tutActive.stageId
    State.StatusText = "Tutorial: " .. tostring(stage)

    if stage == "create-character" then
        -- Try confirming starter look via signal or GUI button if open
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        if pg then
            for _, d in ipairs(pg:GetDescendants()) do
                if (d:IsA("TextButton") or d:IsA("ImageButton")) and d.Visible then
                    local n = d.Name:lower()
                    if n:find("confirm") or n:find("done") or n:find("start") then
                        if type(firesignal) == "function" then
                            pcall(firesignal, d.Activated)
                        end
                    end
                end
            end
        end
        PumpConversationAndCutscene(Settings.autoSkipCutscenes)
        task.wait(0.6)
        return
    end

    if stage == "claim-mom-tools" then
        PumpConversationAndCutscene(Settings.autoSkipCutscenes)
        task.wait(0.4)
        return
    end

    if stage == "plant-first-crop" then
        local sceneId = GetActiveScene()
        if sceneId ~= "cravens-hollow" then
            m.Network.Events.teleportToDestination:fire("my-plot", HttpService:GenerateGUID(false))
            WaitUntilScene("cravens-hollow", 10)
        end
        local acc = m.PlayerSelectors.getLocalAccount()
        local toolbar = acc and acc.toolbar or {}
        local seedSlot = nil
        for idx, slot in pairs(toolbar) do
            if type(slot) == "table" and slot.itemId == "wheat-seeds" then
                seedSlot = idx
                break
            end
        end
        if seedSlot ~= nil then
            local plantSpam = ResolveController("client/controllers/admin/plant-spam-controller@PlantSpamController")
            local tile = nil
            if plantSpam and plantSpam.findNextFreeTile then
                pcall(function() tile = plantSpam:findNextFreeTile("wheat", {}) end)
            end
            if tile and m.SceneReqCtx then
                local ctx = m.SceneReqCtx.createSceneRequestContext("crop-place")
                local posStr = string.format("%s, %s", tostring(tile.X), tostring(tile.Y))
                m.Network.Events.placeCrop(ctx, "wheat", "toolbar", tonumber(seedSlot) or 0, posStr, nil)
            end
        end
        task.wait(0.8)
        return
    end

    if stage == "harvest-first-crop" then
        ClearBlockingUI()
        local harvestPrompt = FindPrompt(function(p)
            return p.ActionText:lower():find("harvest")
        end)
        if harvestPrompt then
            MoveAndFirePrompt(harvestPrompt)
        else
            local cropsList = m.PlayerSelectors.getLocalCrops and m.PlayerSelectors.getLocalCrops() or {}
            if #cropsList > 0 and m.SceneReqCtx then
                local ctx = m.SceneReqCtx.createSceneRequestContext("crop-harvest")
                m.Network.Events.harvestCrop(ctx, cropsList[1].id)
            end
        end
        task.wait(0.8)
        return
    end

    if stage == "use-plot-teleporter" then
        ClearBlockingUI()
        PumpConversationAndCutscene(Settings.autoSkipCutscenes)
        m.Network.Events.teleportToDestination:fire("farmers-market", HttpService:GenerateGUID(false))
        task.wait(1.5)
        return
    end

    if stage == "sell-harvest-to-kalt" then
        local c = m.Conversation and m.Conversation.conversationAtom()
        if c and c.active then
            PumpConversationAndCutscene(Settings.autoSkipCutscenes)
            task.wait(0.35)
            return
        end
        ClearBlockingUI()
        local kaltPrompt = FindPrompt(function(p, part, hrp)
            if part.Name == "Kalt" then
                local d = hrp and (part.Position - hrp.Position).Magnitude or 999
                return true, -d
            end
            return false
        end)
        if kaltPrompt then
            MoveAndFirePrompt(kaltPrompt)
            task.wait(0.5)
            for _ = 1, 12 do
                local cv = m.Conversation and m.Conversation.conversationAtom()
                if not cv or not cv.active then break end
                PumpConversationAndCutscene(Settings.autoSkipCutscenes)
                task.wait(0.25)
            end
        else
            m.Network.Events.teleportToDestination:fire("farmers-market", HttpService:GenerateGUID(false))
            task.wait(1.2)
        end
        return
    end

    if stage == "buy-seeds-from-maya" then
        local winOpen = m.WindowAtom and m.WindowAtom.windowAtom() or nil
        local cropShopId = m.WindowsData and m.WindowsData.WindowId and m.WindowsData.WindowId.CROP_SHOP or "CropShop"
        if winOpen ~= cropShopId then
            ClearBlockingUI()
            local mayaPrompt = FindPrompt(function(p, part, hrp)
                if part.Name == "Maya" then
                    local d = hrp and (part.Position - hrp.Position).Magnitude or 999
                    return true, -d
                end
                return false
            end)
            if mayaPrompt then
                MoveAndFirePrompt(mayaPrompt)
                task.wait(0.5)
                for _ = 1, 8 do
                    if m.WindowAtom.windowAtom() == cropShopId then break end
                    local cv = m.Conversation and m.Conversation.conversationAtom()
                    if not cv or not cv.active then break end
                    PumpConversationAndCutscene(Settings.autoSkipCutscenes)
                    task.wait(0.25)
                end
            else
                m.Network.Events.teleportToDestination:fire("farmers-market", HttpService:GenerateGUID(false))
                task.wait(1.2)
                return
            end
        end
        local price = (m.Crops and m.Crops.crops and m.Crops.crops.wheat and m.Crops.crops.wheat.seedsCost) or 6
        m.Network.Signals.buyShopItem:Fire({
            shop = "crop",
            itemId = "wheat-seeds",
            quantity = 1,
            currency = "gold",
            expectedPrice = price,
        })
        task.wait(1.0)
        return
    end

    if stage == "return-to-plot" then
        local dlgCtrl = ResolveController("client/controllers/presentation/dialogue-controller@DialogueController")
        if m.Conversation and m.Conversation.conversationAtom().active then
            if dlgCtrl then pcall(function() dlgCtrl:abortActiveConversation("cancelled") end) end
        end
        ClearBlockingUI()
        m.Network.Events.teleportToDestination:fire("my-plot", HttpService:GenerateGUID(false))
        task.wait(1.8)
        return
    end
end

-- =========================================================================
-- Christmas Workshop Quest State Machine
-- =========================================================================
local function StepChristmasWorkshop(q, cwActive)
    local m = GetMods()
    if not m then
        return
    end
    local stage = cwActive.stageId
    local sceneId, sceneLoaded = GetActiveScene()
    local facts = (q and q.facts and q.facts[STORY_ID]) or {}
    local receipts = cwActive.actionReceipts or {}

    local function FindNearScenePos(entryId)
        local plan = m.GuidancePlan and m.GuidancePlan.storyGuidancePlanAtom and m.GuidancePlan.storyGuidancePlanAtom() or nil
        if plan and plan.nearScenes then
            for _, ns in ipairs(plan.nearScenes) do
                if ns.storyId == STORY_ID and ns.entryId == entryId and ns.position then
                    return ns.position
                end
            end
        end
        return nil
    end

    -- Always clear active cutscenes (except last-present) and dialogues first
    local cut = m.Cutscene and m.Cutscene.cutsceneAtom()
    local conv = m.Conversation and m.Conversation.conversationAtom()
    if (cut and cut.activePresentationId ~= nil) or (conv and conv.active == true) then
        State.StatusText = "Playing / Advancing: " .. tostring(stage)
        PumpConversationAndCutscene(Settings.autoSkipCutscenes)
        task.wait(Settings.actionDelay)
        return
    end

    if not sceneLoaded then
        State.StatusText = "Waiting for scene to load..."
        task.wait(0.3)
        return
    end

    -- Stage 1: read-letter
    if stage == "read-letter" then
        State.StatusText = "Reading Captain Walnut's letter..."
        local mail = GetMailList()
        local walnutMailId = nil
        for _, item in ipairs(mail) do
            if item.templateId == "walnut-christmas-letter" then
                walnutMailId = item.id
                break
            end
        end
        if walnutMailId then
            m.Network.Events.markMailRead:fire(walnutMailId)
            task.wait(0.8)
        else
            -- Fallback: talk to Captain Walnut early at workshop door
            if sceneId ~= "cravens-hollow" then
                m.Network.Events.teleportToDestination:fire("my-plot", HttpService:GenerateGUID(false))
                WaitUntilScene("cravens-hollow", 10)
            end
            local cwPrompt = FindPrompt(function(_, part) return part.Name == "Captain Walnut" end)
            if cwPrompt then
                MoveAndFirePrompt(cwPrompt)
            end
            task.wait(0.8)
        end
        return
    end

    -- Stage 2: meet-walnut
    if stage == "meet-walnut" then
        State.StatusText = "Meeting Captain Walnut at the Workshop..."
        if sceneId ~= "cravens-hollow" then
            m.Network.Events.teleportToDestination:fire("my-plot", HttpService:GenerateGUID(false))
            WaitUntilScene("cravens-hollow", 10)
            return
        end
        ClearBlockingUI()
        local cwPrompt = FindPrompt(function(_, part) return part.Name == "Captain Walnut" end)
        if cwPrompt then
            MoveAndFirePrompt(cwPrompt)
        end
        task.wait(0.7)
        return
    end

    -- Stage 3: wake-coyan
    if stage == "wake-coyan" then
        State.StatusText = "Entering Winter Workshop & waking Coyan..."
        if sceneId ~= "winter-workshop" then
            -- If still outside, re-trigger Captain Walnut door
            local cwPrompt = FindPrompt(function(_, part) return part.Name == "Captain Walnut" end)
            if cwPrompt then
                MoveAndFirePrompt(cwPrompt)
            end
            WaitUntilScene("winter-workshop", 10)
        else
            -- Coyan stage-entry scene auto-plays; wait briefly and pump
            task.wait(0.4)
        end
        return
    end

    -- Stage 4: wrap-presents
    if stage == "wrap-presents" then
        local wrappedSet = {}
        if cwActive.distinctKeys and cwActive.distinctKeys["wrap-presents"] and cwActive.distinctKeys["wrap-presents"].presents then
            for _, r in ipairs(cwActive.distinctKeys["wrap-presents"].presents) do
                wrappedSet[r] = true
            end
        end
        for _, r in ipairs({ "maya", "rowan", "kalt", "kevin" }) do
            if facts["gift-" .. r] ~= nil and facts["gift-" .. r] ~= "none" then
                wrappedSet[r] = true
            end
        end
        for _, r in ipairs({ "maya", "rowan", "kalt", "kevin" }) do
            if not State.Running or State.Destroyed then break end
            if not wrappedSet[r] then
                State.StatusText = "Wrapping present for " .. r:upper() .. "..."
                local payload = BuildWrapPayload(r)
                local okCall, okPromise, res = pcall(function()
                    return m.Network.Functions.wrapPresent:invokeWithTimeout(10, payload):await()
                end)
                if okCall and okPromise and type(res) == "table" and (res.ok or res.reason == "already-wrapped") then
                    wrappedSet[r] = true
                else
                    State.LastError = "wrapPresent(" .. r .. "): " .. tostring(type(res) == "table" and res.reason or res)
                end
                task.wait(0.4)
            end
        end
        task.wait(0.4)
        return
    end

    -- Stage 5: meet-at-sled
    if stage == "meet-at-sled" then
        local sentToSled = facts.sentToSled == true or (receipts["meet-at-sled"] and receipts["meet-at-sled"]["send-to-sled"] ~= nil)
        local boarding = facts.boarding == true
        if not sentToSled then
            State.StatusText = "Waiting for sled departure scene..."
            task.wait(0.4)
            return
        elseif boarding then
            State.StatusText = "Departing Winter Workshop..."
            task.wait(0.4)
            return
        end
        State.StatusText = "Meeting Captain Walnut at the Sled..."
        ClearBlockingUI()
        local sledWalnut = FindPrompt(function(_, part)
            if part.Name:lower():find("walnut") then
                -- Prefer the sled Walnut (higher Z in winter-workshop: 21.4 vs 3.0)
                return true, part.Position.Z
            end
            return false
        end)
        if sledWalnut then
            MoveAndFirePrompt(sledWalnut)
        end
        task.wait(0.7)
        return
    end

    -- Stage 6: deliver-maya (strictly gated by landed -> given -> boarding)
    if stage == "deliver-maya" then
        if sceneId ~= "cravens-hollow" then
            WaitUntilScene("cravens-hollow", 10)
            return
        end
        local landed = facts.sledArrived == true or (receipts["deliver-maya"] and receipts["deliver-maya"].land ~= nil)
        local given = facts.presentGiven == true or (receipts["deliver-maya"] and receipts["deliver-maya"]["give-presents"] ~= nil)
        local boarding = facts.boarding == true

        if not landed then
            State.StatusText = "Landing at Maya's house..."
            task.wait(0.4)
            return
        elseif not given then
            State.StatusText = "Moving to Maya's party (visit)..."
            MoveCharacterToSugar2D(FindNearScenePos("visit") or Vector2.new(-780, -1510))
            task.wait(0.7)
            return
        elseif not boarding then
            State.StatusText = "Riding sled outside Maya's house..."
            local target3D = m.Sugar and m.Sugar.Sugar and m.Sugar.Sugar.toRobloxCollisionPosition(Vector2.new(-1068, -1668)) or nil
            local sledPrompt = FindPrompt(function(p, part)
                local act = p.ActionText:lower()
                local pn = part.Name:lower()
                if act:find("sled") or act:find("ride") or pn:find("sled") then
                    if target3D then
                        return true, -(part.Position - target3D).Magnitude
                    end
                    return true
                end
                return false
            end)
            if sledPrompt then
                MoveAndFirePrompt(sledPrompt)
            else
                MoveCharacterToSugar2D(Vector2.new(-1068, -1668))
            end
            task.wait(0.7)
            return
        else
            State.StatusText = "Departing Maya's sled (hop)..."
            MoveCharacterToSugar2D(FindNearScenePos("hop") or Vector2.new(-1068, -1668))
            task.wait(0.7)
            return
        end
    end

    -- Stage 7: deliver-kalt
    if stage == "deliver-kalt" then
        if sceneId ~= "cravens-hollow" then
            WaitUntilScene("cravens-hollow", 10)
            return
        end
        State.StatusText = "Moving to Kalt's party (visit)..."
        MoveCharacterToSugar2D(FindNearScenePos("visit") or Vector2.new(-1395, -1250))
        task.wait(0.7)
        return
    end

    -- Stage 8: send-present (strictly gated by settled -> askingWho)
    if stage == "send-present" then
        if sceneId ~= "cravens-hollow" then
            WaitUntilScene("cravens-hollow", 10)
            return
        end
        local settled = facts.presentSettled == true or (receipts["send-present"] and receipts["send-present"]["settle-present"] ~= nil)
        local askingWho = facts.askingWho == true

        if settled then
            State.StatusText = "Flying back to Winter Workshop..."
            PumpConversationAndCutscene(Settings.autoSkipCutscenes)
            task.wait(0.5)
            return
        elseif not askingWho then
            State.StatusText = "Interacting with Kalt's Sled (last present)..."
            local target3D = m.Sugar and m.Sugar.Sugar and m.Sugar.Sugar.toRobloxCollisionPosition(Vector2.new(-1477, -1452)) or nil
            local sledPrompt = FindPrompt(function(p, part)
                local act = p.ActionText:lower()
                local pn = part.Name:lower()
                if act:find("sled") or act:find("ride") or pn:find("sled") then
                    if target3D then
                        return true, -(part.Position - target3D).Magnitude
                    end
                    return true
                end
                return false
            end)
            if sledPrompt then
                MoveAndFirePrompt(sledPrompt)
            else
                MoveCharacterToSugar2D(Vector2.new(-1477, -1452))
            end
            task.wait(0.7)
            return
        else
            State.StatusText = "Triggering final present scene..."
            MoveCharacterToSugar2D(FindNearScenePos("last-present") or Vector2.new(-1477, -1452))
            task.wait(0.7)
            return
        end
    end

    -- Stage 9: return-to-workshop
    if stage == "return-to-workshop" then
        State.StatusText = "Returning to Winter Workshop for finale..."
        WaitUntilScene("winter-workshop", 12)
        PumpConversationAndCutscene(Settings.autoSkipCutscenes)
        task.wait(0.5)
        return
    end
end

-- =========================================================================
-- Caramel-Native Pixel-Cozy GUI (Matches WindowFrame / Golden Pass / BenchNote)
-- =========================================================================
local THEME = {
    WoodBg         = Color3.fromRGB(28, 17, 11),
    WoodPanel      = Color3.fromRGB(41, 26, 17),
    WoodHeader     = Color3.fromRGB(38, 23, 15),
    WoodTrim       = Color3.fromRGB(108, 72, 42),
    GoldTrim       = Color3.fromRGB(205, 160, 88),
    Parchment      = Color3.fromRGB(246, 236, 214),
    ParchmentLight = Color3.fromRGB(255, 248, 232),
    ParchmentDark  = Color3.fromRGB(232, 217, 189),
    CocoaBorder    = Color3.fromRGB(76, 44, 24),
    CocoaInk       = Color3.fromRGB(58, 40, 30),
    MutedTaupe     = Color3.fromRGB(150, 128, 104),
    CreamText      = Color3.fromRGB(248, 240, 224),
    WarmSubText    = Color3.fromRGB(214, 192, 158),
    HolidayRed     = Color3.fromRGB(168, 36, 44),
    Gold           = Color3.fromRGB(247, 181, 56),
    GoldHover      = Color3.fromRGB(255, 199, 92),
    Success        = Color3.fromRGB(78, 168, 44),
    SuccessHover   = Color3.fromRGB(104, 196, 62),
    Danger         = Color3.fromRGB(162, 47, 46),
    DangerHover    = Color3.fromRGB(190, 64, 62),
    Violet         = Color3.fromRGB(104, 72, 255),
    White          = Color3.fromRGB(255, 255, 255),
}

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

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = GUI_NAME
ScreenGui.DisplayOrder = 999
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true

local parentOk = pcall(function()
    ScreenGui.Parent = uiRoot
end)
if not parentOk then
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

-- Main Container with responsive UIScale
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.Position = UDim2.new(Settings.posX, 0, Settings.posY, 0)
MainFrame.Size = UDim2.fromOffset(386, 478)
MainFrame.BackgroundColor3 = THEME.WoodBg
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 8)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = THEME.GoldTrim
MainStroke.Thickness = 2.5
MainStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
MainStroke.Parent = MainFrame

local MainScale = Instance.new("UIScale")
MainScale.Scale = 1
MainScale.Parent = MainFrame

local function UpdateResponsiveScale()
    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    local baseW = math.max(MainFrame.Size.X.Offset, 1)
    local baseH = math.max(MainFrame.Size.Y.Offset, 1)
    local targetScale = math.clamp(math.min((vp.X - 24) / 386, (vp.Y - 32) / 478), 0.55, 1.05)
    MainScale.Scale = targetScale
    local halfW = (baseW * targetScale * 0.5) / math.max(vp.X, 1)
    local halfH = (baseH * targetScale * 0.5) / math.max(vp.Y, 1)
    local minX, maxX = halfW + 0.01, 1 - halfW - 0.01
    local minY, maxY = halfH + 0.02, 1 - halfH - 0.02
    Settings.posX = (minX < maxX) and math.clamp(Settings.posX, minX, maxX) or 0.5
    Settings.posY = (minY < maxY) and math.clamp(Settings.posY, minY, maxY) or 0.5
    MainFrame.Position = UDim2.new(Settings.posX, 0, Settings.posY, 0)
end

if Workspace.CurrentCamera then
    TrackConn(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateResponsiveScale))
end
TrackConn(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    if Workspace.CurrentCamera then
        TrackConn(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateResponsiveScale))
        UpdateResponsiveScale()
    end
end))

-- Inner Bevel Frame
local InnerFrame = Instance.new("Frame")
InnerFrame.Name = "InnerBevel"
InnerFrame.Position = UDim2.fromOffset(4, 4)
InnerFrame.Size = UDim2.new(1, -8, 1, -8)
InnerFrame.BackgroundColor3 = THEME.WoodBg
InnerFrame.BorderSizePixel = 0
InnerFrame.Parent = MainFrame

local InnerCorner = Instance.new("UICorner")
InnerCorner.CornerRadius = UDim.new(0, 6)
InnerCorner.Parent = InnerFrame

local InnerStroke = Instance.new("UIStroke")
InnerStroke.Color = THEME.WoodTrim
InnerStroke.Thickness = 1.5
InnerStroke.Parent = InnerFrame

-- Header Ribbon (Caramel Wood Header + Gold Trim)
local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 48)
Header.BackgroundColor3 = THEME.WoodHeader
Header.BorderSizePixel = 0
Header.Parent = InnerFrame

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 6)
HeaderCorner.Parent = Header

local HeaderFlatBottom = Instance.new("Frame")
HeaderFlatBottom.Position = UDim2.new(0, 0, 1, -8)
HeaderFlatBottom.Size = UDim2.new(1, 0, 0, 8)
HeaderFlatBottom.BackgroundColor3 = THEME.WoodHeader
HeaderFlatBottom.BorderSizePixel = 0
HeaderFlatBottom.Parent = Header

local GoldTrim = Instance.new("Frame")
GoldTrim.Position = UDim2.new(0, 0, 1, -2)
GoldTrim.Size = UDim2.new(1, 0, 0, 2)
GoldTrim.BackgroundColor3 = THEME.GoldTrim
GoldTrim.BorderSizePixel = 0
GoldTrim.ZIndex = 3
GoldTrim.Parent = Header

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Position = UDim2.fromOffset(12, 4)
TitleLabel.Size = UDim2.new(1, -88, 0, 22)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Font = Enum.Font.ArimoBold
TitleLabel.TextSize = 15
TitleLabel.TextColor3 = THEME.CreamText
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Text = "Caramel • Giftsplosion UGC"
TitleLabel.ZIndex = 3
TitleLabel.Parent = Header

local CreditLabel = Instance.new("TextLabel")
CreditLabel.Position = UDim2.fromOffset(12, 24)
CreditLabel.Size = UDim2.new(1, -88, 0, 16)
CreditLabel.BackgroundTransparency = 1
CreditLabel.Font = Enum.Font.Arimo
CreditLabel.TextSize = 11
CreditLabel.TextColor3 = THEME.Gold
CreditLabel.TextXAlignment = Enum.TextXAlignment.Left
CreditLabel.Text = "YouTube: @FhriiXPloit"
CreditLabel.ZIndex = 3
CreditLabel.Parent = Header

-- Header Minimize Button
local MinBtn = Instance.new("TextButton")
MinBtn.Name = "MinimizeBtn"
MinBtn.AnchorPoint = Vector2.new(1, 0.5)
MinBtn.Position = UDim2.new(1, -10, 0.5, -1)
MinBtn.Size = UDim2.fromOffset(28, 26)
MinBtn.BackgroundColor3 = THEME.Gold
MinBtn.BorderSizePixel = 0
MinBtn.Font = Enum.Font.ArimoBold
MinBtn.TextSize = 16
MinBtn.TextColor3 = THEME.CocoaInk
MinBtn.Text = "-"
MinBtn.ZIndex = 4
MinBtn.Parent = Header

local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(0, 5)
MinCorner.Parent = MinBtn

local MinStroke = Instance.new("UIStroke")
MinStroke.Color = THEME.CocoaBorder
MinStroke.Thickness = 1.5
MinStroke.Parent = MinBtn

-- Dragging Support on Header
do
    local dragging, dragStart, startPos
    TrackConn(Header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = MainFrame.Position
        end
    end))
    TrackConn(UserInputService.InputChanged:Connect(function(input)
        if not dragging then
            return
        end
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            local cam = Workspace.CurrentCamera
            local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
            local delta = input.Position - dragStart
            local newX = startPos.X.Scale + (delta.X / math.max(vp.X, 1))
            local newY = startPos.Y.Scale + (delta.Y / math.max(vp.Y, 1))
            Settings.posX = math.clamp(newX, 0.08, 0.92)
            Settings.posY = math.clamp(newY, 0.06, 0.94)
            MainFrame.Position = UDim2.new(Settings.posX, 0, Settings.posY, 0)
        end
    end))
    TrackConn(UserInputService.InputEnded:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            dragging = false
            SaveSettings()
        end
    end))
end

-- Content Body (hidden when minimized)
local Body = Instance.new("Frame")
Body.Name = "Body"
Body.Position = UDim2.fromOffset(0, 50)
Body.Size = UDim2.new(1, 0, 1, -50)
Body.BackgroundTransparency = 1
Body.Parent = InnerFrame

local BodyPad = Instance.new("UIPadding")
BodyPad.PaddingLeft = UDim.new(0, 10)
BodyPad.PaddingRight = UDim.new(0, 10)
BodyPad.PaddingTop = UDim.new(0, 6)
BodyPad.PaddingBottom = UDim.new(0, 8)
BodyPad.Parent = Body

-- Target & Badge Card
local RewardCard = Instance.new("Frame")
RewardCard.Size = UDim2.new(1, 0, 0, 64)
RewardCard.BackgroundColor3 = THEME.WoodPanel
RewardCard.BorderSizePixel = 0
RewardCard.Parent = Body

local RewardCorner = Instance.new("UICorner")
RewardCorner.CornerRadius = UDim.new(0, 6)
RewardCorner.Parent = RewardCard

local RewardStroke = Instance.new("UIStroke")
RewardStroke.Color = THEME.WoodTrim
RewardStroke.Thickness = 1.5
RewardStroke.Parent = RewardCard

local RewardName = Instance.new("TextLabel")
RewardName.Position = UDim2.fromOffset(10, 6)
RewardName.Size = UDim2.new(1, -118, 0, 18)
RewardName.BackgroundTransparency = 1
RewardName.Font = Enum.Font.ArimoBold
RewardName.TextSize = 13
RewardName.TextColor3 = THEME.CreamText
RewardName.TextXAlignment = Enum.TextXAlignment.Left
RewardName.Text = "UGC: 8-Bit Caramel Candy"
RewardName.Parent = RewardCard

local BadgePill = Instance.new("TextLabel")
BadgePill.AnchorPoint = Vector2.new(1, 0)
BadgePill.Position = UDim2.new(1, -8, 0, 6)
BadgePill.Size = UDim2.fromOffset(96, 20)
BadgePill.BackgroundColor3 = THEME.Danger
BadgePill.Font = Enum.Font.ArimoBold
BadgePill.TextSize = 11
BadgePill.TextColor3 = THEME.White
BadgePill.Text = "NOT OWNED"
BadgePill.Parent = RewardCard

local PillCorner = Instance.new("UICorner")
PillCorner.CornerRadius = UDim.new(0, 4)
PillCorner.Parent = BadgePill

local StatusLbl = Instance.new("TextLabel")
StatusLbl.Position = UDim2.fromOffset(10, 26)
StatusLbl.Size = UDim2.new(1, -20, 0, 16)
StatusLbl.BackgroundTransparency = 1
StatusLbl.Font = Enum.Font.Arimo
StatusLbl.TextSize = 11
StatusLbl.TextColor3 = THEME.WarmSubText
StatusLbl.TextXAlignment = Enum.TextXAlignment.Left
StatusLbl.TextTruncate = Enum.TextTruncate.AtEnd
StatusLbl.Text = State.StatusText
StatusLbl.Parent = RewardCard

local ProgTrack = Instance.new("Frame")
ProgTrack.Position = UDim2.fromOffset(10, 46)
ProgTrack.Size = UDim2.new(1, -56, 0, 10)
ProgTrack.BackgroundColor3 = THEME.WoodBg
ProgTrack.BorderSizePixel = 0
ProgTrack.Parent = RewardCard

local ProgTrackCorner = Instance.new("UICorner")
ProgTrackCorner.CornerRadius = UDim.new(0, 4)
ProgTrackCorner.Parent = ProgTrack

local ProgTrackStroke = Instance.new("UIStroke")
ProgTrackStroke.Color = THEME.WoodTrim
ProgTrackStroke.Thickness = 1
ProgTrackStroke.Parent = ProgTrack

local ProgFill = Instance.new("Frame")
ProgFill.Size = UDim2.fromScale(0, 1)
ProgFill.BackgroundColor3 = THEME.Success
ProgFill.BorderSizePixel = 0
ProgFill.Parent = ProgTrack

local ProgFillCorner = Instance.new("UICorner")
ProgFillCorner.CornerRadius = UDim.new(0, 4)
ProgFillCorner.Parent = ProgFill

local ProgPct = Instance.new("TextLabel")
ProgPct.AnchorPoint = Vector2.new(1, 0.5)
ProgPct.Position = UDim2.new(1, -10, 0, 51)
ProgPct.Size = UDim2.fromOffset(40, 14)
ProgPct.BackgroundTransparency = 1
ProgPct.Font = Enum.Font.ArimoBold
ProgPct.TextSize = 11
ProgPct.TextColor3 = THEME.Gold
ProgPct.TextXAlignment = Enum.TextXAlignment.Right
ProgPct.Text = "0%"
ProgPct.Parent = RewardCard

-- BenchNote-Styled Checklist Card
local NoteCard = Instance.new("ScrollingFrame")
NoteCard.Name = "BenchNoteChecklist"
NoteCard.Position = UDim2.fromOffset(0, 72)
NoteCard.Size = UDim2.new(1, 0, 0, 198)
NoteCard.BackgroundColor3 = THEME.ParchmentLight
NoteCard.BorderSizePixel = 0
NoteCard.ScrollBarThickness = 4
NoteCard.ScrollBarImageColor3 = THEME.CocoaBorder
NoteCard.CanvasSize = UDim2.new(0, 0, 0, 0)
NoteCard.AutomaticCanvasSize = Enum.AutomaticSize.Y
NoteCard.Parent = Body

local NoteCorner = Instance.new("UICorner")
NoteCorner.CornerRadius = UDim.new(0, 6)
NoteCorner.Parent = NoteCard

local NoteStroke = Instance.new("UIStroke")
NoteStroke.Color = THEME.CocoaBorder
NoteStroke.Thickness = 1.5
NoteStroke.Parent = NoteCard

local NotePad = Instance.new("UIPadding")
NotePad.PaddingLeft = UDim.new(0, 8)
NotePad.PaddingRight = UDim.new(0, 8)
NotePad.PaddingTop = UDim.new(0, 6)
NotePad.PaddingBottom = UDim.new(0, 6)
NotePad.Parent = NoteCard

local NoteLayout = Instance.new("UIListLayout")
NoteLayout.SortOrder = Enum.SortOrder.LayoutOrder
NoteLayout.Padding = UDim.new(0, 3)
NoteLayout.Parent = NoteCard

local MilestoneRows = {}
for idx, ms in ipairs(MILESTONES) do
    local row = Instance.new("Frame")
    row.LayoutOrder = idx
    row.Size = UDim2.new(1, 0, 0, 16)
    row.BackgroundTransparency = 1
    row.Parent = NoteCard

    local tag = Instance.new("TextLabel")
    tag.Size = UDim2.fromOffset(44, 16)
    tag.BackgroundColor3 = THEME.ParchmentDark
    tag.Font = Enum.Font.ArimoBold
    tag.TextSize = 10
    tag.TextColor3 = THEME.CocoaInk
    tag.Text = "OPEN"
    tag.Parent = row

    local tagCorner = Instance.new("UICorner")
    tagCorner.CornerRadius = UDim.new(0, 3)
    tagCorner.Parent = tag

    local lbl = Instance.new("TextLabel")
    lbl.Position = UDim2.fromOffset(50, 0)
    lbl.Size = UDim2.new(1, -50, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Arimo
    lbl.TextSize = 11
    lbl.TextColor3 = THEME.CocoaInk
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.Text = ms.label
    lbl.Parent = row

    MilestoneRows[idx] = { tag = tag, lbl = lbl }
end

-- Settings Toggles Card
local ToggleCard = Instance.new("Frame")
ToggleCard.Position = UDim2.fromOffset(0, 278)
ToggleCard.Size = UDim2.new(1, 0, 0, 72)
ToggleCard.BackgroundColor3 = THEME.WoodPanel
ToggleCard.BorderSizePixel = 0
ToggleCard.Parent = Body

local ToggleCorner = Instance.new("UICorner")
ToggleCorner.CornerRadius = UDim.new(0, 6)
ToggleCorner.Parent = ToggleCard

local ToggleStroke = Instance.new("UIStroke")
ToggleStroke.Color = THEME.WoodTrim
ToggleStroke.Thickness = 1.5
ToggleStroke.Parent = ToggleCard

local function CreateToggleRow(yPos, labelText, settingKey)
    local row = Instance.new("Frame")
    row.Position = UDim2.fromOffset(8, yPos)
    row.Size = UDim2.new(1, -16, 0, 20)
    row.BackgroundTransparency = 1
    row.Parent = ToggleCard

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -52, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.ArimoBold
    lbl.TextSize = 11
    lbl.TextColor3 = THEME.CreamText
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = labelText
    lbl.Parent = row

    local btn = Instance.new("TextButton")
    btn.AnchorPoint = Vector2.new(1, 0.5)
    btn.Position = UDim2.new(1, 0, 0.5, 0)
    btn.Size = UDim2.fromOffset(44, 18)
    btn.BorderSizePixel = 0
    btn.Font = Enum.Font.ArimoBold
    btn.TextSize = 10
    btn.TextColor3 = THEME.White
    btn.Parent = row

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 4)
    c.Parent = btn

    local function refresh()
        local on = Settings[settingKey] == true
        btn.BackgroundColor3 = on and THEME.Success or THEME.Danger
        btn.Text = on and "ON" or "OFF"
    end
    refresh()

    TrackConn(btn.Activated:Connect(function()
        Settings[settingKey] = not (Settings[settingKey] == true)
        refresh()
        SaveSettings()
    end))
end

CreateToggleRow(5, "Auto-Complete Arrival Tutorial", "autoFinishTutorial")
CreateToggleRow(26, "Auto-Skip Story Cutscenes (Safe)", "autoSkipCutscenes")
CreateToggleRow(47, "Auto-Start on Execute", "autoStart")

-- Action Buttons Row
local BtnRow = Instance.new("Frame")
BtnRow.Position = UDim2.fromOffset(0, 358)
BtnRow.Size = UDim2.new(1, 0, 0, 34)
BtnRow.BackgroundTransparency = 1
BtnRow.Parent = Body

local function MakeCaramelButton(name, posScale, sizeScale, bgDefault, bgHover, text)
    local b = Instance.new("TextButton")
    b.Name = name
    b.Position = posScale
    b.Size = sizeScale
    b.BackgroundColor3 = bgDefault
    b.BorderSizePixel = 0
    b.Font = Enum.Font.ArimoBold
    b.TextSize = 13
    b.TextColor3 = THEME.White
    b.Text = text
    b.Parent = BtnRow

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = b

    local s = Instance.new("UIStroke")
    s.Color = THEME.CocoaBorder
    s.Thickness = 2
    s.Parent = b

    b:SetAttribute("DefaultColor", bgDefault)
    b:SetAttribute("HoverColor", bgHover)

    TrackConn(b.MouseEnter:Connect(function()
        b.BackgroundColor3 = b:GetAttribute("HoverColor") or bgHover
    end))
    TrackConn(b.MouseLeave:Connect(function()
        b.BackgroundColor3 = b:GetAttribute("DefaultColor") or bgDefault
    end))
    return b
end

local StartBtn = MakeCaramelButton("StartStopBtn", UDim2.new(0, 0, 0, 0), UDim2.new(0.60, -4, 1, 0), THEME.Success, THEME.SuccessHover, "START AUTO UGC")
local CheckBtn = MakeCaramelButton("CheckBadgeBtn", UDim2.new(0.60, 4, 0, 0), UDim2.new(0.40, -4, 1, 0), Color3.fromRGB(198, 134, 28), Color3.fromRGB(224, 156, 42), "CHECK BADGE")
CheckBtn.TextSize = 12
CheckBtn.TextColor3 = THEME.White

-- Footer Meta
local FooterLbl = Instance.new("TextLabel")
FooterLbl.Position = UDim2.fromOffset(0, 399)
FooterLbl.Size = UDim2.new(1, 0, 0, 16)
FooterLbl.BackgroundTransparency = 1
FooterLbl.Font = Enum.Font.Arimo
FooterLbl.TextSize = 10
FooterLbl.TextColor3 = THEME.WarmSubText
FooterLbl.Text = "Badge ID: 4324461726513786 • @FhriiXPloit"
FooterLbl.Parent = Body

-- Minimize / Expand Logic
local function ApplyMinimizedState()
    local min = Settings.minimized == true
    Body.Visible = not min
    MainFrame.Size = min and UDim2.fromOffset(386, 56) or UDim2.fromOffset(386, 478)
    MinBtn.Text = min and "+" or "-"
    UpdateResponsiveScale()
end

TrackConn(MinBtn.Activated:Connect(function()
    Settings.minimized = not (Settings.minimized == true)
    ApplyMinimizedState()
    SaveSettings()
end))

ApplyMinimizedState()

-- =========================================================================
-- UI Refresh Loop
-- =========================================================================
local function RefreshUI()
    local snap = GetMilestoneSnapshot()
    ProgFill.Size = UDim2.fromScale(snap.fraction, 1)
    ProgPct.Text = string.format("%d%%", math.floor(snap.fraction * 100 + 0.5))

    if State.HasBadge then
        BadgePill.BackgroundColor3 = THEME.Success
        BadgePill.TextColor3 = THEME.CocoaInk
        BadgePill.Text = "BADGE OWNED"
        StatusLbl.Text = "Completed! 8-Bit Caramel Candy UGC unlocked."
    else
        BadgePill.BackgroundColor3 = THEME.Danger
        BadgePill.TextColor3 = THEME.White
        BadgePill.Text = "NOT OWNED"
        StatusLbl.Text = State.StatusText
    end

    for idx, row in ipairs(MilestoneRows) do
        local st = snap.states[idx]
        if st == "done" then
            row.tag.BackgroundColor3 = THEME.Success
            row.tag.TextColor3 = THEME.CocoaInk
            row.tag.Text = "DONE"
            row.lbl.TextColor3 = THEME.MutedTaupe
            row.lbl.Font = Enum.Font.Arimo
        elseif st == "current" then
            row.tag.BackgroundColor3 = THEME.HolidayRed
            row.tag.TextColor3 = THEME.White
            row.tag.Text = "NOW"
            row.lbl.TextColor3 = THEME.HolidayRed
            row.lbl.Font = Enum.Font.ArimoBold
        else
            row.tag.BackgroundColor3 = THEME.ParchmentDark
            row.tag.TextColor3 = THEME.CocoaInk
            row.tag.Text = "OPEN"
            row.lbl.TextColor3 = THEME.CocoaInk
            row.lbl.Font = Enum.Font.Arimo
        end
        if idx == 5 and snap.wrapCount > 0 and snap.wrapCount < 4 then
            row.lbl.Text = string.format("5. Wrap All 4 Presents (%d/4)", snap.wrapCount)
        else
            row.lbl.Text = MILESTONES[idx].label
        end
    end

    if State.Running then
        StartBtn:SetAttribute("DefaultColor", THEME.Danger)
        StartBtn:SetAttribute("HoverColor", THEME.DangerHover)
        StartBtn.BackgroundColor3 = THEME.Danger
        StartBtn.TextColor3 = THEME.White
        StartBtn.Text = "STOP"
    else
        local defC = State.HasBadge and THEME.Violet or THEME.Success
        local hovC = State.HasBadge and Color3.fromRGB(132, 104, 255) or THEME.SuccessHover
        StartBtn:SetAttribute("DefaultColor", defC)
        StartBtn:SetAttribute("HoverColor", hovC)
        StartBtn.BackgroundColor3 = defC
        StartBtn.TextColor3 = THEME.White
        StartBtn.Text = State.HasBadge and "COMPLETED" or "START AUTO UGC"
    end
end

-- =========================================================================
-- Automation Runner & Watchdog
-- =========================================================================
local function StopAutomation(reason)
    State.Running = false
    if reason then
        State.StatusText = reason
    end
    RefreshUI()
end

local function StartAutomation()
    if State.Running or State.Destroyed then
        return
    end
    if game.PlaceId ~= TARGET_PLACE_ID then
        State.StatusText = "Wrong game PlaceId (" .. tostring(game.PlaceId) .. ")"
        RefreshUI()
        return
    end
    if CheckBadgeOwnership(true) then
        State.StatusText = "Badge already owned! No action needed."
        RefreshUI()
        return
    end

    State.Running = true
    State.StageEnteredAt = os.clock()
    State.LastStageKey = ""
    table.clear(State.StepRetries)
    State.StatusText = "Starting Caramel Giftsplosion automation..."
    RefreshUI()

    State.WorkerThread = task.spawn(function()
        while State.Running and not State.Destroyed do
            local okStep, errStep = pcall(function()
                if CheckBadgeOwnership(false) then
                    StopAutomation("Badge 4324461726513786 earned!")
                    return
                end

                local q = GetQuestsState()
                if not q then
                    State.StatusText = "Waiting for player quest data..."
                    task.wait(0.5)
                    return
                end

                if q.completed and q.completed[STORY_ID] then
                    if CheckBadgeOwnership(true) then
                        StopAutomation("Completed! Badge earned.")
                    else
                        local m = GetMods()
                        if m and m.Network and m.Network.Functions and m.Network.Functions.settleStory then
                            pcall(function() m.Network.Functions.settleStory:invokeWithTimeout(10):await() end)
                        end
                        task.wait(1.0)
                        if CheckBadgeOwnership(true) then
                            StopAutomation("Completed! Badge earned.")
                        else
                            StopAutomation("Workshop story completed. Recheck badge.")
                        end
                    end
                    return
                end

                local cwActive = q.active and q.active[STORY_ID]
                local tutActive = q.active and q.active[TUTORIAL_ID]
                local stageKey = cwActive and ("cw:" .. tostring(cwActive.stageId))
                    or (tutActive and ("tut:" .. tostring(tutActive.stageId)) or "idle")

                if stageKey ~= State.LastStageKey then
                    State.LastStageKey = stageKey
                    State.StageEnteredAt = os.clock()
                    State.StepRetries[stageKey] = 0
                elseif (os.clock() - State.StageEnteredAt) > 25 then
                    -- Watchdog recovery: dismiss stale UI/dialogue and retry bounded times
                    State.StepRetries[stageKey] = (State.StepRetries[stageKey] or 0) + 1
                    local dlgCtrl = ResolveController("client/controllers/presentation/dialogue-controller@DialogueController")
                    if dlgCtrl then
                        pcall(function() dlgCtrl:abortActiveConversation("cancelled") end)
                    end
                    ClearBlockingUI()
                    State.StageEnteredAt = os.clock()
                    if State.StepRetries[stageKey] >= 3 then
                        StopAutomation("Stopped: stalled at " .. stageKey)
                        return
                    end
                end

                if cwActive then
                    StepChristmasWorkshop(q, cwActive)
                elseif tutActive then
                    if Settings.autoFinishTutorial then
                        StepArrivalTutorial(tutActive)
                    else
                        State.StatusText = "Paused: Enable Auto-Tutorial to finish prerequisite."
                        task.wait(0.8)
                    end
                else
                    State.StatusText = "Waiting for christmasWorkshop quest activation..."
                    PumpConversationAndCutscene(Settings.autoSkipCutscenes)
                    task.wait(0.6)
                end
            end)

            if not okStep then
                State.LastError = tostring(errStep)
                State.StatusText = "Recovering: " .. string.sub(State.LastError, 1, 48)
                task.wait(1.0)
            end

            RefreshUI()
            task.wait(Settings.actionDelay)
        end
    end)
end

TrackConn(StartBtn.Activated:Connect(function()
    if State.Running then
        StopAutomation("Stopped by user.")
    else
        StartAutomation()
    end
end))

TrackConn(CheckBtn.Activated:Connect(function()
    CheckBadgeOwnership(true)
    RefreshUI()
end))

-- Anti-AFK Listener
TrackConn(LocalPlayer.Idled:Connect(function()
    if State.Running then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end))

-- Periodic UI sync while idle
State.UiThread = task.spawn(function()
    CheckBadgeOwnership(true)
    UpdateResponsiveScale()
    RefreshUI()
    if Settings.autoStart and not State.HasBadge then
        StartAutomation()
    end
    while not State.Destroyed do
        if not State.Running then
            RefreshUI()
        end
        task.wait(1.0)
    end
end)

-- Register Cleanup Handle
_G[SCRIPT_KEY] = {
    Cleanup = function()
        State.Destroyed = true
        State.Running = false
        if State.WorkerThread then
            pcall(task.cancel, State.WorkerThread)
            State.WorkerThread = nil
        end
        if State.UiThread then
            pcall(task.cancel, State.UiThread)
            State.UiThread = nil
        end
        for _, conn in ipairs(State.Connections) do
            pcall(function()
                conn:Disconnect()
            end)
        end
        table.clear(State.Connections)
        pcall(function()
            ScreenGui:Destroy()
        end)
    end,
}
