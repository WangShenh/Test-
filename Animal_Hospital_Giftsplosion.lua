--[[
    ========================================================================================
    ANIMAL HOSPITAL: GIFTSPLOSION 2026 — "QUACK" BADGE MASTER
    Target UGC Asset ID: 82807982009448 ("Ratthew Plush Pal")
    Target Badge ID:     105332501206894 ("QUACK")
    Universe ID:         10148749921
    Lobby PlaceId:       78515283254292
    Match PlaceId:       104522435597696

    Developed by: @FhriiXPloit
    Language: Strictly English

    Architecture Overview:
      - Independent Parallel Workers:
          * Sanity Guard & Auto-Heal (Heartbeat lock + Chocolate Bar fallback)
          * Noclip, Instant ProximityPrompts & Anti-AFK
          * Tactical ESP (Thief Penguins, Penguin Boss, Active SnowPiles)
          * Modal Dialogue & Cutscene Unstuck Supervisor
          * Rate-Limited Authoritative Badge Poll (15s cooldown)
          * Supervisor Watchdog (auto-restarts stalled coordinator)
      - Priority Action Coordinator:
          1. Badge Owned Check -> Celebrate & Safe Idle
          2. Lobby Auto-Join -> RE/QuickPlay("Giftsplosion") when GiftsplosionActive == true
          3. Match Recovery -> Self-Revive / PlayAgainVote / Lobby Teleport if dead or all gifts lost
          4. Doctor Harlow Quest / Turn-In -> Nurse.PP + DialogDecision + QuestComplete handler
          5. Penguin Boss Combat -> Ballistic aim + elevated standoff + snowball loop
          6. Gift Defense -> Priority sniping (Gift-Carrying Thieves > Tree-Bound > Nearest)
      - Native Animal Hospital x Giftsplosion UI:
          * Matching game typography, deep navy/purple/festive palette, thick UIStrokes
          * Responsive UIScale across Mobile, Tablet, and PC (0.68 - 1.15)
          * Smooth draggable window & compact minimize pill
          * JSON auto-save configuration
    ========================================================================================
]]

-- ==============================================================================
-- 0. SERVICES & CONSTANTS
-- ==============================================================================
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")
local BadgeService = game:GetService("BadgeService")
local HttpService = game:GetService("HttpService")
local VirtualUser = game:GetService("VirtualUser")
local CoreGui = nil
pcall(function() CoreGui = game:GetService("CoreGui") end)

if game.GameId ~= 10148749921 then
    warn("[FhriiXPloit-Giftsplosion] Wrong game universe (" .. tostring(game.GameId) .. "); expected Animal Hospital (10148749921). Aborting.")
    return
end

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

local SCRIPT_ID = "AnimalHospitalGiftsplosionRuntime"
local GUI_NAME = "FhriiXPloit_AnimalHospital_Giftsplosion"
local CONFIG_FILE = "AnimalHospital_Giftsplosion_Config.json"

local BADGE_ID = 105332501206894 -- "QUACK"
local UGC_ASSET_ID = 82807982009448 -- "Ratthew Plush Pal"
local LOBBY_PLACE_ID = 78515283254292
local MATCH_PLACE_ID = 104522435597696

local TREE_ANCHOR = Vector3.new(-145.7, 2.45, -13.3)
local GUARD_STANDOFF = Vector3.new(-136.0, 2.6, -13.3)
local SNOWBALL_SPEED = 90
local SNOWBALL_GRAVITY = 40
local MAX_SNOWBALL_CHARGES = 5

-- ==============================================================================
-- 1. SINGLE-INSTANCE TEARDOWN & LIFECYCLE HYGIENE
-- ==============================================================================
if _G[SCRIPT_ID] then
    local prev = _G[SCRIPT_ID]
    prev.IsRunning = false
    if prev.Connections then
        for _, conn in ipairs(prev.Connections) do
            pcall(function() conn:Disconnect() end)
        end
    end
    if prev.Cleanup then
        pcall(prev.Cleanup)
    end
    task.wait(0.2)
end

local Runtime = {
    IsRunning = true,
    SessionGen = (os.clock() * 1000),
    Phase = "Initializing",
    Action = "Booting engine...",
    BadgeOwned = false,
    LastBadgeCheck = 0,
    LastCoordinatorBeat = os.clock(),
    PenguinsRepelled = 0,
    BossShotsFired = 0,
    BossMissStreak = 0,
    LastBossDiag = "",
    LastHitInst = "",
    LastThrowTime = 0,
    LastThrowAcceptedAt = 0,
    BossIframeUntil = 0,
    LastQuickPlayTime = 0,
    LastDialogueTime = 0,
    Connections = {},
    Highlights = {},
    PileBlacklist = {},
    TargetCooldown = {},
    ActiveGui = nil,
    Cleanup = nil,
}
_G[SCRIPT_ID] = Runtime

local function TrackConn(conn)
    if conn and typeof(conn) == "RBXScriptConnection" then
        table.insert(Runtime.Connections, conn)
    end
    return conn
end

local function Log(msg)
    print(string.format("[FhriiXPloit-Giftsplosion] %s", tostring(msg)))
end

-- ==============================================================================
-- 2. CONFIGURATION & AUTO-SAVE
-- ==============================================================================
local Settings = {
    AutoGiftsplosion = true,
    AutoSnowballDefense = true,
    AutoBossFight = true,
    AutoHarlowDialogue = true,
    AutoFinishShift = true,
    AutoLobbyJoin = true,
    StopWhenBadgeOwned = true,
    InfiniteSanity = true,
    InstantPrompts = true,
    TacticalESP = true,
    UIMinimized = false,
}

pcall(function()
    if isfile and readfile and isfile(CONFIG_FILE) then
        local decoded = HttpService:JSONDecode(readfile(CONFIG_FILE))
        if type(decoded) == "table" then
            for k, v in pairs(decoded) do
                if Settings[k] ~= nil and type(v) == type(Settings[k]) then
                    Settings[k] = v
                end
            end
        end
    end
end)

local function SaveSettings()
    pcall(function()
        if writefile then
            writefile(CONFIG_FILE, HttpService:JSONEncode(Settings))
        end
    end)
end

-- ==============================================================================
-- 3. SANDBOXED UI ROOT RESOLVER (MOBILE / PC / CAPABILITY SAFE)
-- ==============================================================================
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
            if existing then existing:Destroy() end
        end)
    end
end

-- ==============================================================================
-- 4. NETWORK & GAME DATA HELPERS
-- ==============================================================================
local NetFolder = ReplicatedStorage:FindFirstChild("Util") and ReplicatedStorage.Util:FindFirstChild("Net")
if not NetFolder then
    local util = ReplicatedStorage:WaitForChild("Util", 10)
    if util then
        NetFolder = util:WaitForChild("Net", 10)
    end
end

local function GetRemote(name)
    if not NetFolder then return nil end
    return NetFolder:FindFirstChild("RE/" .. name)
        or NetFolder:FindFirstChild("RF/" .. name)
        or NetFolder:FindFirstChild(name)
end

local function FireRemote(name, ...)
    local r = GetRemote(name)
    if r and r:IsA("RemoteEvent") then
        local args = { ... }
        local ok = pcall(function()
            r:FireServer(table.unpack(args))
        end)
        return ok
    end
    return false
end

local function InvokeRemoteWithTimeout(name, timeoutSec, ...)
    local r = GetRemote(name)
    if not (r and r:IsA("RemoteFunction")) then
        return false, nil
    end
    timeoutSec = timeoutSec or 4
    local args = { ... }
    local done, ok, res = false, false, nil
    task.spawn(function()
        ok, res = pcall(function()
            return r:InvokeServer(table.unpack(args))
        end)
        done = true
    end)
    local t0 = os.clock()
    while not done and (os.clock() - t0) < timeoutSec do
        task.wait(0.05)
    end
    if not done then
        return false, "timeout"
    end
    return ok, res
end

local function GetServerTime()
    local ok, now = pcall(function()
        return Workspace:GetServerTimeNow()
    end)
    return ok and now or os.time()
end

local function CheckBadgeOwnership(force)
    local now = os.clock()
    if not force and (now - Runtime.LastBadgeCheck) < 15 then
        return Runtime.BadgeOwned
    end
    Runtime.LastBadgeCheck = now
    local owned = false
    pcall(function()
        owned = BadgeService:UserHasBadgeAsync(LocalPlayer.UserId, BADGE_ID)
    end)
    if owned and not Runtime.BadgeOwned then
        Log("CONFIRMED: Badge QUACK (#" .. tostring(BADGE_ID) .. ") is now OWNED!")
    end
    Runtime.BadgeOwned = owned
    return owned
end

-- ==============================================================================
-- 5. CHARACTER, MOVEMENT & INTERACTION PRIMITIVES
-- ==============================================================================
local function GetCharacter(timeout)
    timeout = timeout or 2.5
    local t0 = os.clock()
    while os.clock() - t0 <= timeout do
        local char = LocalPlayer.Character
        if char and char.Parent then
            local hrp = char:FindFirstChild("HumanoidRootPart")
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hrp and hum and hum.Health > 0 then
                return char, hrp, hum
            end
        end
        if timeout <= 0 then break end
        task.wait(0.1)
    end
    return nil, nil, nil
end

local function SafeTeleport(targetPos, lookAtPos, settleDelay)
    local char, hrp, hum = GetCharacter(1.5)
    if not (char and hrp and hum) then return false end

    pcall(function()
        if hum.Sit then hum.Sit = false end
        hum:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
    end)

    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero

    if lookAtPos then
        local flatLook = Vector3.new(lookAtPos.X, targetPos.Y, lookAtPos.Z)
        if (flatLook - targetPos).Magnitude > 0.25 then
            hrp.CFrame = CFrame.lookAt(targetPos, flatLook)
        else
            hrp.CFrame = CFrame.new(targetPos)
        end
    else
        hrp.CFrame = CFrame.new(targetPos)
    end

    if settleDelay and settleDelay > 0 then
        task.wait(settleDelay)
        if hrp and hrp.Parent then
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end
    end
    return true
end

local function GetPromptWorldPos(prompt)
    local parent = prompt and prompt.Parent
    if not parent then return nil end
    if parent:IsA("Attachment") then
        return parent.WorldPosition
    elseif parent:IsA("BasePart") then
        return parent.Position
    elseif parent:IsA("Model") then
        local pp = parent.PrimaryPart or parent:FindFirstChildWhichIsA("BasePart", true)
        return pp and pp.Position or parent:GetPivot().Position
    end
    return nil
end

local function TriggerPrompt(prompt, standoffDist)
    if not (prompt and prompt:IsA("ProximityPrompt") and prompt.Parent and prompt.Enabled) then
        return false
    end
    local char, hrp = GetCharacter(1.5)
    if not (char and hrp) then return false end

    local targetPos = GetPromptWorldPos(prompt)
    if not targetPos then return false end

    local maxDist = tonumber(prompt.MaxActivationDistance) or 7
    if (hrp.Position - targetPos).Magnitude > math.max(maxDist - 1.5, 3.5) then
        standoffDist = standoffDist or 2.0
        local standPos = Vector3.new(targetPos.X, math.max(targetPos.Y + 0.5, 3.0), targetPos.Z + standoffDist)
        -- Wait >= 0.18s after teleport so server replicates character position within MaxActivationDistance
        SafeTeleport(standPos, targetPos, 0.18)
    end

    local origHold = prompt.HoldDuration
    pcall(function() prompt.HoldDuration = 0 end)

    local fired = false
    if type(fireproximityprompt) == "function" then
        fired = pcall(function()
            fireproximityprompt(prompt)
        end)
    end

    if not fired then
        pcall(function()
            prompt:InputHoldBegin()
            task.wait(0.08)
            prompt:InputHoldEnd()
        end)
    end

    if not Settings.InstantPrompts then
        pcall(function()
            if prompt.Parent then
                prompt.HoldDuration = origHold
            end
        end)
    end

    return true
end

-- ==============================================================================
-- 6. ENTITY & GAME STATE INSPECTION
-- ==============================================================================
local function FindSnowballTool()
    local char = LocalPlayer.Character
    if char then
        for _, child in ipairs(char:GetChildren()) do
            if child:IsA("Tool") and (child:GetAttribute("Snowball") or child.Name == "Snowball") then
                return child, true
            end
        end
    end
    local bp = LocalPlayer:FindFirstChild("Backpack")
    if bp then
        for _, child in ipairs(bp:GetChildren()) do
            if child:IsA("Tool") and (child:GetAttribute("Snowball") or child.Name == "Snowball") then
                return child, false
            end
        end
    end
    return nil, false
end

local function EnsureSnowballEquipped()
    local tool, equipped = FindSnowballTool()
    if not tool then return nil end
    local charges = tool:GetAttribute("Charges")
    if charges ~= nil and charges <= 0 then
        return nil
    end
    if not equipped then
        local char, _, hum = GetCharacter(1)
        if char and hum and tool.Parent then
            pcall(function()
                hum:EquipTool(tool)
            end)
            task.wait(0.08)
        end
        tool, equipped = FindSnowballTool()
        if not (tool and equipped) then
            return nil
        end
    end
    return tool
end

local function FindNearestSnowPile(refPos)
    local bestPile, bestPrompt, bestScore, bestDist = nil, nil, math.huge, math.huge
    local now = os.clock()
    for _, pile in ipairs(CollectionService:GetTagged("SnowPile")) do
        if pile and pile.Parent then
            local blk = Runtime.PileBlacklist[pile]
            if not blk or now > blk then
                local uses = pile:GetAttribute("Uses")
                if uses == nil or uses > 0 then
                    local pp = pile:FindFirstChildOfClass("ProximityPrompt") or pile:FindFirstChildWhichIsA("ProximityPrompt", true)
                    if pp and pp.Enabled then
                        local pos = GetPromptWorldPos(pp) or (pile:IsA("BasePart") and pile.Position or pile:GetPivot().Position)
                        local d = (pos - refPos).Magnitude
                        -- Strongly prefer nearby multi-charge SnowPiles (Uses=3) to batch multiple grabs per teleport
                        local score = d - math.min(uses or 1, 5) * 6
                        if score < bestScore then
                            bestScore = score
                            bestDist = d
                            bestPile = pile
                            bestPrompt = pp
                        end
                    end
                end
            end
        end
    end
    return bestPile, bestPrompt, bestDist
end

local function GetTotalSnowballCharges()
    local total = 0
    for _, container in ipairs({ LocalPlayer.Character, LocalPlayer:FindFirstChild("Backpack") }) do
        if container then
            for _, child in ipairs(container:GetChildren()) do
                if child:IsA("Tool") and (child:GetAttribute("Snowball") or child.Name == "Snowball") then
                    total = total + (child:GetAttribute("Charges") or 1)
                end
            end
        end
    end
    return total
end

local function HasUrgentThief(bossMode)
    local npcFolder = Workspace:FindFirstChild("NPCs")
    if not npcFolder then return false end
    local maxDist = bossMode and 28 or 42
    for _, n in ipairs(npcFolder:GetChildren()) do
        if n:IsA("Model") and n:GetAttribute("IsPenguin") and not n:GetAttribute("IsPatient")
            and not n:GetAttribute("AlwaysFaints") and not n:FindFirstChild("RagdollDummy") and not n:HasTag("Dead") then
            local hb = n:FindFirstChild("SnowballHitbox")
            local isBossModel = hb and hb:IsA("BasePart") and hb.Size.Magnitude > 12
            if not isBossModel then
                if n:FindFirstChild("gift") then
                    return true
                end
                local r = n:FindFirstChild("HumanoidRootPart") or n.PrimaryPart
                if r and (r.Position - TREE_ANCHOR).Magnitude <= maxDist then
                    return true
                end
            end
        end
    end
    return false
end

local function FirePromptImmediate(pp)
    pcall(function()
        pp.HoldDuration = 0
        pp.RequiresLineOfSight = false
    end)
    if type(fireproximityprompt) == "function" then
        local ok = pcall(function() fireproximityprompt(pp) end)
        if ok then return true end
    end
    local okHold = pcall(function()
        pp:InputHoldBegin()
        task.wait(0.05)
        pp:InputHoldEnd()
    end)
    return okHold
end

local function AcquireSnowball(targetCharges, interruptMode)
    targetCharges = math.min(targetCharges or 1, MAX_SNOWBALL_CHARGES)
    if GetTotalSnowballCharges() >= targetCharges then
        return EnsureSnowballEquipped()
    end

    local bossMode = (interruptMode == "boss" or interruptMode == true)
    local trips = 0
    while Runtime.IsRunning and GetTotalSnowballCharges() < targetCharges and trips < 6 do
        if interruptMode and GetTotalSnowballCharges() >= 1 and HasUrgentThief(bossMode) then
            break
        end

        local _, hrp = GetCharacter(1)
        if not hrp then break end
        local pile, pp = FindNearestSnowPile(hrp.Position)
        if not (pile and pp) then
            break
        end
        trips = trips + 1

        local pilePos = GetPromptWorldPos(pp) or (pile:IsA("BasePart") and pile.Position or pile:GetPivot().Position)
        local dist = (hrp.Position - pilePos).Magnitude
        if dist > 5.0 then
            local standPos = Vector3.new(pilePos.X, math.max(pilePos.Y + 2.0, 2.5), pilePos.Z)
            -- Measured 0.17-0.18s settle ensures server distance replication passes on Grab #1 (~105ms)
            SafeTeleport(standPos, pilePos, (dist > 35) and 0.18 or 0.17)
        end

        -- Drain all available charges from this pile in-place (~105ms per grab, 0 per-pile cooldown)
        local failedThisPile = false
        while Runtime.IsRunning
            and GetTotalSnowballCharges() < targetCharges
            and pile.Parent
            and (pile:GetAttribute("Uses") or 1) > 0
            and pp.Parent
            and pp.Enabled do

            if interruptMode and GetTotalSnowballCharges() >= 1 and HasUrgentThief(bossMode) then
                break
            end

            local before = GetTotalSnowballCharges()
            Runtime.Action = string.format("Turbo Stockpiling (%d/%d)...", before, targetCharges)

            local t0 = os.clock()
            local lastFire = 0
            local gained = false
            while os.clock() - t0 < 0.45 do
                if GetTotalSnowballCharges() > before then
                    gained = true
                    break
                end
                if os.clock() - lastFire >= 0.09 then
                    lastFire = os.clock()
                    FirePromptImmediate(pp)
                end
                task.wait(0.02)
            end

            if not gained then
                -- Position resync only if prompt missed
                local resyncPos = Vector3.new(pilePos.X, math.max(pilePos.Y + 2.0, 2.5), pilePos.Z)
                SafeTeleport(resyncPos, pilePos, 0.18)
                if pp.Parent and pp.Enabled and (pile:GetAttribute("Uses") or 1) > 0 then
                    FirePromptImmediate(pp)
                    local t1 = os.clock()
                    while os.clock() - t1 < 0.30 do
                        if GetTotalSnowballCharges() > before then
                            gained = true
                            break
                        end
                        task.wait(0.02)
                    end
                end
            end

            if not gained then
                Runtime.PileBlacklist[pile] = os.clock() + 1.0
                failedThisPile = true
                break
            end
        end

        if failedThisPile and GetTotalSnowballCharges() >= 1 and interruptMode and HasUrgentThief(bossMode) then
            break
        end
    end

    return EnsureSnowballEquipped()
end

local function HasClearLOS(originPos, targetPos, targetModel, sphereRadius)
    local rayVec = targetPos - originPos
    if rayVec.Magnitude <= 0.5 then
        return true
    end
    local exclude = {}
    if LocalPlayer.Character then table.insert(exclude, LocalPlayer.Character) end
    if targetModel then table.insert(exclude, targetModel) end
    for _, v in ipairs(CollectionService:GetTagged("GunIgnore")) do table.insert(exclude, v) end
    for _, v in ipairs(CollectionService:GetTagged("SnowPile")) do table.insert(exclude, v) end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = exclude
    if sphereRadius and sphereRadius > 0 then
        local okFwd, hitFwd = pcall(function()
            return Workspace:Spherecast(originPos, sphereRadius, rayVec, params)
        end)
        if okFwd then
            if hitFwd ~= nil then return false end
            local okRev, hitRev = pcall(function()
                return Workspace:Spherecast(targetPos, sphereRadius, -rayVec, params)
            end)
            if okRev then
                return hitRev == nil
            end
        end
    end
    return Workspace:Raycast(originPos, rayVec, params) == nil
        and Workspace:Raycast(targetPos, -rayVec, params) == nil
end

local function FindClearStandoff(targetModel, targetPos, distOrList, standY, preferredDir, angleOffset, preferInteriorX, sphereRadius)
    local dists = (type(distOrList) == "table") and distOrList or { distOrList or 8.0 }
    local offset = math.floor(tonumber(angleOffset) or 0)

    local dirs = {}
    if preferredDir and preferredDir.Magnitude > 0.1 then
        local flat = Vector3.new(preferredDir.X, 0, preferredDir.Z)
        if flat.Magnitude > 0.05 then
            table.insert(dirs, flat.Unit)
        end
    end
    -- Prioritize main hallway axis (-X / +X), then Z axis & diagonals
    local fallbackDirs = {
        Vector3.new(-1, 0, 0),
        Vector3.new(1, 0, 0),
        Vector3.new(0, 0, 1),
        Vector3.new(0, 0, -1),
        Vector3.new(-0.707, 0, 0.707),
        Vector3.new(-0.707, 0, -0.707),
        Vector3.new(0.707, 0, 0.707),
        Vector3.new(0.707, 0, -0.707),
    }
    for _, d in ipairs(fallbackDirs) do
        table.insert(dirs, d)
    end

    local count = #dirs
    -- Pass 1: Interior X + Spherecast (elevated Boss clearance)
    if preferInteriorX and sphereRadius and sphereRadius > 0 then
        for _, dist in ipairs(dists) do
            for i = 0, count - 1 do
                local idx = ((i + offset) % count) + 1
                local d = dirs[idx]
                local candidate = Vector3.new(targetPos.X, standY, targetPos.Z) + d * dist
                if candidate.X <= preferInteriorX then
                    local headOrigin = candidate + Vector3.new(0, 1.5, 0)
                    if HasClearLOS(headOrigin, targetPos, targetModel, sphereRadius) then
                        return candidate
                    end
                end
            end
        end
    end

    -- Pass 2: Interior X + crisp Raycast fallback (keeps player inside corridor)
    if preferInteriorX then
        for _, dist in ipairs(dists) do
            for i = 0, count - 1 do
                local idx = ((i + offset) % count) + 1
                local d = dirs[idx]
                local candidate = Vector3.new(targetPos.X, standY, targetPos.Z) + d * dist
                if candidate.X <= preferInteriorX then
                    local headOrigin = candidate + Vector3.new(0, 1.5, 0)
                    if HasClearLOS(headOrigin, targetPos, targetModel, 0) then
                        return candidate
                    end
                end
            end
        end
    end

    -- Pass 3: Unrestricted Raycast
    for _, dist in ipairs(dists) do
        for i = 0, count - 1 do
            local idx = ((i + offset) % count) + 1
            local d = dirs[idx]
            local candidate = Vector3.new(targetPos.X, standY, targetPos.Z) + d * dist
            local headOrigin = candidate + Vector3.new(0, 1.5, 0)
            if HasClearLOS(headOrigin, targetPos, targetModel, 0) then
                return candidate
            end
        end
    end

    local fallbackDir = dirs[((offset) % count) + 1] or Vector3.new(-1, 0, 0)
    return Vector3.new(targetPos.X, standY, targetPos.Z) + fallbackDir * dists[1]
end

local function GetModelRoot(model)
    if not model then return nil end
    return model:FindFirstChild("HumanoidRootPart")
        or model:FindFirstChild("RootPart")
        or model.PrimaryPart
        or model:FindFirstChildWhichIsA("BasePart")
end

local function IsValidThiefPenguin(npc)
    if not (npc and npc.Parent and npc:IsA("Model")) then return false end
    local bossMax = Players:GetAttribute("BossMaxHealth")
    local bossName = Players:GetAttribute("BossName")
    if bossMax and bossMax > 0 and type(bossName) == "string" and bossName ~= "" and npc.Name == bossName then
        return false
    end
    local hb = npc:FindFirstChild("SnowballHitbox")
    if hb and hb:IsA("BasePart") and hb.Size.Magnitude > 12 then
        return false
    end
    if not npc:GetAttribute("IsPenguin") then return false end
    if npc:GetAttribute("IsPatient") then return false end
    if npc:HasTag("SittingNPC") or npc:GetAttribute("AlwaysFaints") then return false end
    if npc:HasTag("ActivePatient") or npc:HasTag("VisitorAtCheckIn") or npc:HasTag("VisitorGoingCheckIn") then return false end
    if npc:FindFirstChild("RagdollDummy") or npc:HasTag("Dead") then return false end

    local hum = npc:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then return false end

    local root = GetModelRoot(npc)
    if not root then return false end

    local cd = Runtime.TargetCooldown[npc]
    if cd and os.clock() < cd then
        return false
    end

    return true
end

local function FindPenguinBoss()
    -- 1. Check authoritative Players BossName attribute first
    local bossName = Players:GetAttribute("BossName")
    local npcFolder = Workspace:FindFirstChild("NPCs")
    if type(bossName) == "string" and bossName ~= "" and npcFolder then
        local direct = npcFolder:FindFirstChild(bossName)
        if direct and direct:IsA("Model") and not direct:FindFirstChild("RagdollDummy") and not direct:HasTag("Dead") then
            local hum = direct:FindFirstChildOfClass("Humanoid")
            if not hum or hum.Health > 0 then
                return direct
            end
        end
    end

    -- 2. Dynamically inspect Workspace.NPCs and Workspace for the Penguin Boss
    local bestBoss, bestScore = nil, -1
    local function consider(m)
        if not (m and m.Parent and m:IsA("Model")) then return end
        if m == LocalPlayer.Character then return end
        if m:FindFirstChild("RagdollDummy") or m:HasTag("Dead") then return end
        local hum = m:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then return end

        local lname = string.lower(m.Name)
        local score = 0
        local hb = m:FindFirstChild("SnowballHitbox")
        if hb and hb:IsA("BasePart") and hb.Size.Magnitude > 12 then
            score = score + 120
        end
        if string.find(lname, "boss") or string.find(lname, "bigpenguin") or string.find(lname, "badpenguin") or string.find(lname, "frostbeak") or string.find(lname, "big ") or m:GetAttribute("IsBoss") or m:HasTag("Boss") then
            score = score + 100
        end
        if hum.MaxHealth > 150 then
            score = score + 80
        end
        local root = GetModelRoot(m)
        if root and root.Size.Magnitude > 5 then
            score = score + 40
        end
        local head = m:FindFirstChild("Head") or m:FindFirstChild("Head.001")
        if head and head:IsA("BasePart") and head.Size.Magnitude > 4 then
            score = score + 30
        end
        if m:GetAttribute("IsPenguin") and not m:GetAttribute("IsPatient") and not m:HasTag("SittingNPC") then
            score = score + 10
        end
        if score >= 40 and score > bestScore then
            bestScore = score
            bestBoss = m
        end
    end

    if npcFolder then
        for _, m in ipairs(npcFolder:GetChildren()) do
            consider(m)
        end
    end
    for _, m in ipairs(Workspace:GetChildren()) do
        if m:IsA("Model") and not Players:GetPlayerFromCharacter(m) then
            consider(m)
        end
    end
    return bestBoss
end

local function SelectPriorityThief()
    local npcFolder = Workspace:FindFirstChild("NPCs")
    if not npcFolder then return nil end

    local bestNpc, bestScore = nil, -1e9
    for _, npc in ipairs(npcFolder:GetChildren()) do
        if IsValidThiefPenguin(npc) then
            local root = GetModelRoot(npc)
            local pos = root.Position
            local vel = root.AssemblyLinearVelocity
            local hasGift = npc:FindFirstChild("gift") ~= nil
            local distToTree = (pos - TREE_ANCHOR).Magnitude

            local score = 0
            if hasGift then
                -- Urgent: escaping thief carrying gift! Highest X means closer to front exit!
                score = 10000 + pos.X * 10
            else
                -- Moving toward gifts or near gifts
                score = 1000 - distToTree
                if vel.X < -0.5 then
                    score = score + 250
                end
            end

            if score > bestScore then
                bestScore = score
                bestNpc = npc
            end
        end
    end
    return bestNpc
end

local function ComputeBallisticAim(originPos, targetPos, targetVel)
    local delta = targetPos - originPos
    local dist = delta.Magnitude
    local flightTime = dist / SNOWBALL_SPEED
    local predicted = targetPos + (targetVel or Vector3.zero) * math.clamp(flightTime + 0.03, 0, 0.75)
    local d2 = (predicted - originPos).Magnitude
    local t2 = d2 / SNOWBALL_SPEED
    local gravityDrop = 0.5 * SNOWBALL_GRAVITY * t2 * t2
    return predicted + Vector3.new(0, gravityDrop, 0)
end

-- ==============================================================================
-- 7. PARALLEL BACKGROUND WORKERS
-- ==============================================================================
-- 7.1 Noclip & Character Velocity Guard
TrackConn(RunService.Stepped:Connect(function()
    if not Runtime.IsRunning or not Settings.InstantPrompts then return end
    local char = LocalPlayer.Character
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") and part.CanCollide then
            part.CanCollide = false
        end
    end
end))

-- 7.2 Infinite Sanity & GodMode Guard
TrackConn(RunService.Heartbeat:Connect(function()
    if not Runtime.IsRunning or not Settings.InfiniteSanity then return end
    pcall(function()
        local cur = LocalPlayer:GetAttribute("Sanity")
        if cur ~= nil and cur < 100 then
            LocalPlayer:SetAttribute("Sanity", 100)
        end
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health > 0 and hum.Health < hum.MaxHealth then
            hum.Health = hum.MaxHealth
        end
    end)
end))

-- 7.3 Instant ProximityPrompts
if Settings.InstantPrompts then
    pcall(function() LocalPlayer:SetAttribute("InstantPrompts", true) end)
end
local function ApplyInstantPrompt(p)
    if p and p:IsA("ProximityPrompt") and Settings.InstantPrompts then
        pcall(function()
            if p.HoldDuration > 0 then
                p.HoldDuration = 0
            end
        end)
    end
end

if Settings.InstantPrompts then
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("ProximityPrompt") then
            ApplyInstantPrompt(d)
        end
    end
end
TrackConn(Workspace.DescendantAdded:Connect(function(d)
    if Runtime.IsRunning and Settings.InstantPrompts and d:IsA("ProximityPrompt") then
        ApplyInstantPrompt(d)
    end
end))

-- 7.4 Anti-AFK
TrackConn(LocalPlayer.Idled:Connect(function()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.zero)
    end)
end))

-- 7.5 Dialogue, QuestComplete & Cutscene Unstuck Supervisor
local function HandleDialogueUI()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if not pg then return false end

    -- Dismiss QuestComplete popup if visible
    local qc = pg:FindFirstChild("QuestComplete")
    if qc and qc.Enabled then
        local frame = qc:FindFirstChild("Frame")
        if frame and frame.Visible then
            local great = frame:FindFirstChild("great")
            if great and type(firesignal) == "function" then
                pcall(function() firesignal(great.Activated) end)
            end
            pcall(function() frame.Visible = false end)
        end
    end

    -- Auto-complete Shift 1 medical minigames if opened during AutoFinishShift
    if Settings.AutoGiftsplosion or Settings.AutoFinishShift then
        local hb = pg:FindFirstChild("HeartbeatMinigameUI")
        if hb and hb.Enabled and hb:FindFirstChild("Frame") and hb.Frame.Visible then
            pcall(function()
                local lib = require(ReplicatedStorage:WaitForChild("Lib"))
                if lib and lib.HeartMinigameComplete then
                    lib.HeartMinigameComplete(true)
                else
                    FireRemote("HeartbeatMinigameComplete", true, true)
                    hb.Frame.Visible = false
                end
            end)
        end

        local dna = pg:FindFirstChild("DNAMinigame")
        if dna and dna.Enabled and dna:FindFirstChild("Frame") and dna.Frame.Visible then
            local sc = dna.Frame:FindFirstChild("SkillCheck")
            local bar = dna.Frame:FindFirstChild("bar")
            local hitGoal = false
            if sc and bar then
                for _, g in ipairs(CollectionService:GetTagged("DNAGoal")) do
                    if not g:GetAttribute("Done") then
                        local bx = bar.AbsolutePosition.X + bar.AbsoluteSize.X * 0.5
                        local gx1 = g.AbsolutePosition.X
                        local gx2 = gx1 + g.AbsoluteSize.X
                        if bx >= gx1 and bx <= gx2 then
                            hitGoal = true
                            break
                        end
                    end
                end
                if hitGoal and type(firesignal) == "function" then
                    pcall(function() firesignal(sc.Activated) end)
                end
            end
        end

        local barMg = pg:FindFirstChild("BarMinigame")
        if barMg and barMg.Enabled and barMg:FindFirstChild("Base") and barMg.Base.Visible then
            pcall(function()
                FireRemote("OxygenPumpComplete", true)
                barMg.Base.Visible = false
                local exitBtn = pg:FindFirstChild("Minigame") and pg.Minigame:FindFirstChild("Exit")
                if exitBtn then exitBtn.Visible = false end
            end)
        end
    end

    if not Settings.AutoHarlowDialogue then return false end

    local dlg = pg:FindFirstChild("Dialogue")
    if dlg and dlg.Enabled then
        local frame = dlg:FindFirstChild("Frame")
        local options = frame and frame:FindFirstChild("Options")
        if options and options.Visible then
            local candidates = {}
            for _, child in ipairs(options:GetChildren()) do
                if child:IsA("TextButton") and child.Visible and child.Name ~= "Sample" then
                    table.insert(candidates, child)
                end
            end
            table.sort(candidates, function(a, b)
                return a.LayoutOrder < b.LayoutOrder
            end)
            local chosen = nil
            for _, btn in ipairs(candidates) do
                local lower = string.lower(btn.Text)
                if string.find(lower, "yes") or string.find(lower, "help") or string.find(lower, "sure") or string.find(lower, "okay") or string.find(lower, "accept") then
                    chosen = btn
                    break
                end
            end
            if not chosen then
                for _, btn in ipairs(candidates) do
                    local lower = string.lower(btn.Text)
                    if not string.find(lower, "%fno%f[%A]") and not string.find(lower, "later") and not string.find(lower, "cancel") and not string.find(lower, "busy") and not string.find(lower, "not now") then
                        chosen = btn
                        break
                    end
                end
            end
            chosen = chosen or candidates[1]
            if chosen and type(firesignal) == "function" then
                Log("Selecting DialogDecision option: " .. tostring(chosen.Text))
                pcall(function() firesignal(chosen.Activated) end)
                return true
            end
        end
    end

    -- Safety: restore Camera if stuck in Scriptable after cutscene
    local cam = Workspace.CurrentCamera
    if cam and cam.CameraType == Enum.CameraType.Scriptable and not CollectionService:HasTag(cam, "InCutscene") then
        local _, _, hum = GetCharacter(0)
        if hum then
            cam.CameraType = Enum.CameraType.Custom
            cam.CameraSubject = hum
        end
    end
    return false
end

task.spawn(function()
    while Runtime.IsRunning do
        pcall(HandleDialogueUI)
        task.wait(0.25)
    end
end)

-- 7.6 Tactical ESP Worker (Highlights Thief Penguins, Boss, SnowPiles)
local function ClearAllHighlights()
    for target, hl in pairs(Runtime.Highlights) do
        pcall(function() hl:Destroy() end)
        Runtime.Highlights[target] = nil
    end
end

local function SetHighlight(target, fillColor, outlineColor)
    if not (target and target.Parent) then return end
    local hl = Runtime.Highlights[target]
    if not hl or not hl.Parent then
        hl = Instance.new("Highlight")
        hl.Name = "FhriiXPloitESP"
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.FillTransparency = 0.55
        hl.OutlineTransparency = 0
        hl.Adornee = target
        hl.Parent = target
        Runtime.Highlights[target] = hl
    end
    hl.FillColor = fillColor
    hl.OutlineColor = outlineColor
end

task.spawn(function()
    while Runtime.IsRunning do
        if Settings.TacticalESP and game.PlaceId == MATCH_PLACE_ID then
            local activeSet = {}
            local npcFolder = Workspace:FindFirstChild("NPCs")
            if npcFolder then
                for _, npc in ipairs(npcFolder:GetChildren()) do
                    if IsValidThiefPenguin(npc) then
                        activeSet[npc] = true
                        if npc:FindFirstChild("gift") then
                            SetHighlight(npc, Color3.fromRGB(255, 45, 70), Color3.fromRGB(255, 220, 90))
                        else
                            SetHighlight(npc, Color3.fromRGB(255, 140, 45), Color3.fromRGB(255, 255, 255))
                        end
                    end
                end
            end

            if Players:GetAttribute("BossMaxHealth") then
                local boss = FindPenguinBoss()
                if boss then
                    activeSet[boss] = true
                    SetHighlight(boss, Color3.fromRGB(165, 55, 255), Color3.fromRGB(255, 215, 70))
                end
            end

            for _, pile in ipairs(CollectionService:GetTagged("SnowPile")) do
                if pile and pile.Parent and (pile:GetAttribute("Uses") or 1) > 0 then
                    activeSet[pile] = true
                    SetHighlight(pile, Color3.fromRGB(80, 215, 255), Color3.fromRGB(230, 250, 255))
                end
            end

            for target, hl in pairs(Runtime.Highlights) do
                if not activeSet[target] or not target.Parent then
                    pcall(function() hl:Destroy() end)
                    Runtime.Highlights[target] = nil
                end
            end
        else
            ClearAllHighlights()
        end
        task.wait(0.4)
    end
end)

-- 7.7 Network Event Listeners for Telemetry & Confirmation
local reQuestComplete = GetRemote("QuestComplete")
if reQuestComplete and reQuestComplete:IsA("RemoteEvent") then
    TrackConn(reQuestComplete.OnClientEvent:Connect(function()
        Log("RE/QuestComplete fired! Checking badge ownership...")
        task.delay(1.5, function()
            if Runtime.IsRunning then
                CheckBadgeOwnership(true)
            end
        end)
    end))
end

local reSnowballThrown = GetRemote("SnowballThrown")
if reSnowballThrown and reSnowballThrown:IsA("RemoteEvent") then
    TrackConn(reSnowballThrown.OnClientEvent:Connect(function(plr, origin, vel, grav)
        if plr ~= LocalPlayer or typeof(origin) ~= "Vector3" or typeof(vel) ~= "Vector3" then
            return
        end
        Runtime.LastThrowAcceptedAt = os.clock()
        task.spawn(function()
            local rp = RaycastParams.new()
            rp.FilterType = Enum.RaycastFilterType.Exclude
            local excl = CollectionService:GetTagged("GunIgnore")
            if LocalPlayer.Character then table.insert(excl, LocalPlayer.Character) end
            for _, sp in ipairs(CollectionService:GetTagged("SnowPile")) do table.insert(excl, sp) end
            rp.FilterDescendantsInstances = excl

            local pos = origin
            local curVel = vel
            local g = tonumber(grav) or SNOWBALL_GRAVITY
            local dt = 1 / 30
            for _ = 1, 45 do
                local nextVel = curVel - Vector3.new(0, 1, 0) * g * dt
                local step = (curVel + nextVel) * 0.5 * dt
                local ok, hit = pcall(function()
                    return Workspace:Spherecast(pos, 0.5, step, rp)
                end)
                if ok and hit and hit.Instance then
                    Runtime.LastHitInst = hit.Instance:GetFullName()
                    return
                end
                pos = pos + step
                curVel = nextVel
            end
        end)
    end))
end

-- ==============================================================================
-- 8. MAIN AUTOMATION COORDINATOR
-- ==============================================================================
local function ThrowSnowballAt(targetPos)
    local now = os.clock()
    if now - Runtime.LastThrowTime < 0.14 then
        return false
    end
    Runtime.LastThrowTime = now
    return FireRemote("ThrowSnowball", targetPos)
end

local function FindEnabledPrompt(container, actionFilter)
    if not container then return nil end
    for _, d in ipairs(container:GetDescendants()) do
        if d:IsA("ProximityPrompt") and d.Enabled then
            if actionFilter then
                if d.ActionText == actionFilter then
                    return d
                end
            elseif d.ActionText ~= "Inspect" then
                return d
            end
        end
    end
    return nil
end

local function FindDoctorHarlow()
    local npcFolder = Workspace:FindFirstChild("NPCs")
    if npcFolder then
        for _, m in ipairs(npcFolder:GetChildren()) do
            if m:IsA("Model") and (m.Name == "Doctor" or m:GetAttribute("DisplayDialogName") == "Dr. Harlow" or m:GetAttribute("ChristmasHarlowVisit") ~= nil) then
                return m, FindEnabledPrompt(m)
            end
        end
    end
    for _, m in ipairs(Workspace:GetChildren()) do
        if m:IsA("Model") and (m.Name == "Doctor" or m:GetAttribute("DisplayDialogName") == "Dr. Harlow" or m:GetAttribute("ChristmasHarlowVisit") ~= nil) then
            return m, FindEnabledPrompt(m)
        end
    end
    local misc = Workspace:FindFirstChild("Misc")
    local nurse = misc and misc:FindFirstChild("Nurse")
    local nursePP = FindEnabledPrompt(nurse)
    if nursePP then
        return nurse, nursePP
    end
    return nil, nil
end

local function FindToolByMatch(substr)
    local lowerSub = string.lower(substr)
    for _, container in ipairs({ LocalPlayer.Character, LocalPlayer:FindFirstChild("Backpack") }) do
        if container then
            for _, child in ipairs(container:GetChildren()) do
                if child:IsA("Tool") and string.find(string.lower(child.Name), lowerSub, 1, true) then
                    return child
                end
            end
        end
    end
    return nil
end

local function EquipToolSafe(tool)
    if not tool then return false end
    local char, _, hum = GetCharacter(1)
    if char and hum and tool.Parent then
        if tool.Parent ~= char then
            pcall(function() hum:EquipTool(tool) end)
            task.wait(0.15)
        end
        return tool.Parent == char
    end
    return false
end

local function FindItemPromptByAction(actionText)
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("ProximityPrompt") and d.Enabled and d.ActionText == actionText then
            return d
        end
    end
    return nil
end

local function RunFinishShiftStep()
    local misc = Workspace:FindFirstChild("Misc")
    local npcFolder = Workspace:FindFirstChild("NPCs")
    local checkin = misc and misc:FindFirstChild("CheckIn")

    -- 1. Check-In Desk Automation (for Shift 1 completion in solo runs)
    if checkin and npcFolder then
        local visitor = nil
        for _, n in ipairs(npcFolder:GetChildren()) do
            local isHarlow = (n.Name == "Doctor" or n:GetAttribute("DisplayDialogName") == "Dr. Harlow" or n:GetAttribute("ChristmasHarlowVisit") ~= nil)
            if not isHarlow and (n:HasTag("VisitorAtCheckIn") or n:HasTag("VisitorAtCheckIn2")) then
                visitor = n
                break
            end
        end

        local printed = checkin:FindFirstChild("PrintedBadge")
        local printedPP = printed and printed:FindFirstChild("PP")
        if printedPP and printedPP.Enabled then
            Runtime.Action = "Collecting Printed Badge..."
            TriggerPrompt(printedPP, 2.0)
            task.wait(0.35)
            return true
        end
        for _, deskItem in ipairs(checkin:GetChildren()) do
            local takePP = FindEnabledPrompt(deskItem, "Take")
            if takePP then
                Runtime.Action = "Collecting Badge..."
                TriggerPrompt(takePP, 2.0)
                task.wait(0.35)
                return true
            end
        end

        local badgeTool = FindToolByMatch("badge")
        if badgeTool and visitor then
            local vPP = FindEnabledPrompt(visitor)
            if vPP then
                EquipToolSafe(badgeTool)
                Runtime.Action = "Handing badge to " .. visitor.Name
                TriggerPrompt(vPP, 2.2)
                task.wait(0.45)
                return true
            end
        end

        if visitor then
            for _, stepName in ipairs({ "Form", "Camera", "Computer", "Printer" }) do
                local st = checkin:FindFirstChild(stepName)
                local stPP = FindEnabledPrompt(st)
                if stPP then
                    Runtime.Action = "Check-in: " .. stPP.ActionText
                    TriggerPrompt(stPP, 2.0)
                    task.wait(0.45)
                    return true
                end
            end

            local vPP = FindEnabledPrompt(visitor)
            if vPP then
                if vPP.ActionText == "Give Coffee" then
                    local coffee = FindToolByMatch("coffee")
                    if not coffee then
                        local cm = misc:FindFirstChild("CoffeeMachine")
                        local cmPP = FindEnabledPrompt(cm)
                        if cmPP then
                            TriggerPrompt(cmPP, 2.0)
                            task.wait(0.35)
                            coffee = FindToolByMatch("coffee")
                        end
                    end
                    if coffee then EquipToolSafe(coffee) end
                end
                Runtime.Action = "Check-in NPC: " .. vPP.ActionText
                TriggerPrompt(vPP, 2.2)
                task.wait(0.45)
                return true
            end
        end
    end

    -- 2. Room Diagnostics & Patient Treatment Automation
    local rooms = Workspace:FindFirstChild("Rooms")
    if rooms then
        for _, dept in ipairs(rooms:GetChildren()) do
            for _, room in ipairs(dept:GetChildren()) do
                local mg = room:FindFirstChild("Minigame")
                if mg then
                    -- Pre-exam & processing prompts
                    for _, d in ipairs(mg:GetDescendants()) do
                        if d:IsA("ProximityPrompt") and d.Enabled then
                            local act = d.ActionText
                            if act == "Begin" or act == "Begin X-Ray" or act == "Set Up" or act == "Turn On"
                                or act == "Prepare Patient" or act == "Sleep Patient" or act == "Collect"
                                or act == "Analyze Sample" or act == "Process Results" then
                                Runtime.Action = room.Name .. ": " .. act
                                TriggerPrompt(d, 2.0)
                                task.wait(0.55)
                                return true
                            end
                        end
                    end

                    -- Apply Treatment on Bed or ActivePatient
                    local treatPP = nil
                    local bed = mg:FindFirstChild("Bed")
                    local inBed = bed and bed:FindFirstChild("InBed")
                    local bedPP = inBed and inBed:FindFirstChild("PP")
                    if bedPP and bedPP.Enabled and bedPP.ActionText == "Apply Treatment" then
                        treatPP = bedPP
                    end
                    if not treatPP and npcFolder then
                        for _, n in ipairs(npcFolder:GetChildren()) do
                            if n:GetAttribute("DesignatedRoom") == room.Name then
                                local nPP = FindEnabledPrompt(n, "Apply Treatment")
                                if nPP then
                                    treatPP = nPP
                                    break
                                end
                            end
                        end
                    end

                    if treatPP then
                        local illText = ""
                        local mon = mg:FindFirstChild("Monitor")
                        local illLbl = mon and mon:FindFirstChild("illnesses", true)
                        if illLbl and illLbl:IsA("TextLabel") then
                            illText = illLbl.Text
                        end
                        local okMod, illMod = pcall(function()
                            return require(ReplicatedStorage.Data.IllnessesAndCures)
                        end)
                        for part in string.gmatch(illText, "[^,\r\n]+") do
                            local clean = string.gsub(part, "^[%s%-*]+", ""):gsub("[%s%-*]+$", "")
                            if clean ~= "" then
                                local cureName = clean
                                if okMod and illMod and illMod.GetIllnessByName then
                                    local info = illMod.GetIllnessByName(clean)
                                    if info and info.HealedWith then
                                        cureName = info.HealedWith
                                    end
                                end
                                local cureTool = FindToolByMatch(cureName)
                                if not cureTool then
                                    local itemPP = FindItemPromptByAction(cureName)
                                    if itemPP then
                                        Runtime.Action = "Fetching " .. cureName
                                        TriggerPrompt(itemPP, 2.0)
                                        task.wait(0.35)
                                        cureTool = FindToolByMatch(cureName)
                                    end
                                end
                                if cureTool and EquipToolSafe(cureTool) then
                                    Runtime.Action = "Treating " .. room.Name .. " (" .. cureName .. ")"
                                    TriggerPrompt(treatPP, 2.2)
                                    task.wait(0.6)
                                    return true
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    -- 2b. Insert collected DNA Sample into DNA Machine
    local dnaSampleTool = nil
    for _, container in ipairs({ LocalPlayer.Character, LocalPlayer:FindFirstChild("Backpack") }) do
        if container then
            for _, child in ipairs(container:GetChildren()) do
                if child:IsA("Tool") then
                    local lname = string.lower(child.Name)
                    if string.find(lname, "dna sample", 1, true) and not string.find(lname, "sampler", 1, true) then
                        dnaSampleTool = child
                        break
                    end
                end
            end
        end
        if dnaSampleTool then break end
    end
    if dnaSampleTool then
        local dnaMachine = Workspace:FindFirstChild("DNA Machine") or Workspace:FindFirstChild("DNA Machine", true)
        local dnaPP = dnaMachine and FindEnabledPrompt(dnaMachine, "Insert Sample")
        if dnaPP then
            EquipToolSafe(dnaSampleTool)
            Runtime.Action = "Inserting DNA Sample..."
            TriggerPrompt(dnaPP, 2.2)
            task.wait(0.45)
            return true
        end
    end

    -- 3. Take DNA Sample from ActivePatient & Ask to Leave for non-patients
    if npcFolder then
        for _, n in ipairs(npcFolder:GetChildren()) do
            local isHarlow = (n.Name == "Doctor" or n:GetAttribute("DisplayDialogName") == "Dr. Harlow" or n:GetAttribute("ChristmasHarlowVisit") ~= nil)
            local nPP = not isHarlow and FindEnabledPrompt(n)
            if nPP then
                if nPP.ActionText == "Take DNA Sample" then
                    local sampler = FindToolByMatch("dna sampler")
                    if not sampler then
                        local ss = Workspace:FindFirstChild("Model") and Workspace.Model:FindFirstChild("SamplerStation")
                        local ssPP = FindEnabledPrompt(ss)
                        if ssPP then
                            TriggerPrompt(ssPP, 2.0)
                            task.wait(0.35)
                            sampler = FindToolByMatch("dna sampler")
                        end
                    end
                    if sampler then EquipToolSafe(sampler) end
                    Runtime.Action = "Taking DNA Sample: " .. n.Name
                    TriggerPrompt(nPP, 2.2)
                    task.wait(0.5)
                    return true
                elseif nPP.ActionText == "Ask to Leave" then
                    Runtime.Action = "Dismissing visitor: " .. n.Name
                    TriggerPrompt(nPP, 2.2)
                    task.wait(0.4)
                    return true
                end
            end
        end
    end

    return false
end

local function AppendRunLog(tag)
    if type(writefile) ~= "function" then return end
    pcall(function()
        local prev = (type(isfile) == "function" and type(readfile) == "function" and isfile("AnimalHospital_LastRunLog.txt"))
            and readfile("AnimalHospital_LastRunLog.txt") or ""
        if #prev > 3500 then prev = string.sub(prev, -2000) end
        local entry = string.format(
            "[%.1f] %s | Gifts=%s/%s | Boss=%s | Deaths=%s | Repelled=%d | Shots=%d | Action=%s | Hit=%s\n",
            os.clock(), tostring(tag),
            tostring(Players:GetAttribute("GiftsLost")), tostring(Players:GetAttribute("GiftsTotal")),
            tostring(Players:GetAttribute("BossHealth")), tostring(Players:GetAttribute("DeathCount")),
            Runtime.PenguinsRepelled or 0, Runtime.BossShotsFired or 0,
            tostring(Runtime.Action), tostring(Runtime.LastHitInst)
        )
        writefile("AnimalHospital_LastRunLog.txt", prev .. entry)
    end)
end

local function WaitForThrowCooldown()
    local rem = 0.54 - (os.clock() - (Runtime.LastThrowAcceptedAt or 0))
    if rem > 0.01 and rem < 0.60 then
        task.wait(rem)
    end
end

local function RunMatchCycle()
    -- 1. Check Dead / GameOver Recovery
    if LocalPlayer:HasTag("DeadPlayer") then
        AppendRunLog("DeadPlayer")
        Runtime.Phase = "Recovery"
        Runtime.Action = "Attempting self-revive..."
        local okRev, revRes = InvokeRemoteWithTimeout("TrySelfRevive", 1.5)
        if not (okRev and revRes) then
            if Players:HasTag("GameOverWith3Deaths") then
                AppendRunLog("GameOverWith3Deaths")
                FireRemote("PlayAgainVote")
                task.wait(1.5)
            end
        end
        task.wait(0.25)
        return
    end

    local giftsTotal = Players:GetAttribute("GiftsTotal") or 0
    local giftsLost = Players:GetAttribute("GiftsLost") or 0
    if giftsTotal > 0 and giftsLost >= giftsTotal then
        Runtime.Phase = "Match Ended"
        Runtime.Action = "All gifts lost — returning to Lobby..."
        if os.clock() - Runtime.LastQuickPlayTime >= 5.0 then
            Runtime.LastQuickPlayTime = os.clock()
            AppendRunLog("AllGiftsLost_TeleportToLobby")
            FireRemote("TeleportToLobby")
        end
        task.wait(1.5)
        return
    end

    -- Helper: snipe a specific thief penguin cleanly with Raycast LOS
    local function SnipeThief(target)
        local hasGift = target:FindFirstChild("gift") ~= nil
        local tool = (GetTotalSnowballCharges() > 0) and EnsureSnowballEquipped()
            or AcquireSnowball(hasGift and 2 or MAX_SNOWBALL_CHARGES, "thief")
        if not tool then
            local _, hrp = GetCharacter(0)
            if hrp and (hrp.Position - GUARD_STANDOFF).Magnitude > 14 then
                SafeTeleport(GUARD_STANDOFF, TREE_ANCHOR, 0.05)
            end
            Runtime.Action = "No active SnowPile available"
            task.wait(0.15)
            return false
        end

        local tRoot = GetModelRoot(target)
        if not tRoot then
            task.wait(0.05)
            return false
        end

        local tHitbox = target:FindFirstChild("SnowballHitbox")
        local aimPart = (tHitbox and tHitbox:IsA("BasePart")) and tHitbox or tRoot
        local tPos = aimPart.Position
        local prefDir = (TREE_ANCHOR - tPos)
        local standPos = FindClearStandoff(target, tPos, 5.5, math.max(tRoot.Position.Y + 1.5, 3.0), prefDir)
        -- Fast 0.12s settle so server replicates standoff position before ThrowSnowball spawns projectile
        SafeTeleport(standPos, tPos, 0.12)

        if target.Parent and not target:FindFirstChild("RagdollDummy") then
            WaitForThrowCooldown()
            local char = LocalPlayer.Character
            local myHead = char and char:FindFirstChild("Head")
            local origin = myHead and myHead.Position or (standPos + Vector3.new(0, 1.5, 0))
            local aimPos = ComputeBallisticAim(origin, aimPart.Position, tRoot.AssemblyLinearVelocity)

            Runtime.Action = string.format("Sniping %s%s", target.Name, hasGift and " [GIFT THIEF!]" or "")
            local beforeCharges = GetTotalSnowballCharges()
            ThrowSnowballAt(aimPos)

            local t0 = os.clock()
            local confirmed = false
            while os.clock() - t0 < 0.28 do
                if not target.Parent or target:FindFirstChild("RagdollDummy") or target:HasTag("Dead") then
                    confirmed = true
                    Runtime.PenguinsRepelled = Runtime.PenguinsRepelled + 1
                    break
                end
                if GetTotalSnowballCharges() < beforeCharges then
                    task.wait(0.04)
                else
                    task.wait(0.03)
                end
            end
            -- Never put gift-carrying thieves on cooldown; re-fire until the gift drops
            if not confirmed and not hasGift then
                Runtime.TargetCooldown[target] = os.clock() + 0.20
            end
            return confirmed
        end
        return false
    end

    -- 2. Check Penguin Boss Active
    local bossMax = Players:GetAttribute("BossMaxHealth")
    local bossHp = Players:GetAttribute("BossHealth") or bossMax
    if bossMax and bossMax > 0 and bossHp > 0 and (Settings.AutoGiftsplosion or Settings.AutoBossFight) then
        -- Priority 2a: Always clear ANY active thief penguin before engaging Boss (no distance blindspot)
        if Settings.AutoGiftsplosion or Settings.AutoSnowballDefense then
            local urgentThief = SelectPriorityThief()
            if urgentThief then
                Runtime.Phase = urgentThief:FindFirstChild("gift") and "Intercepting Gift" or "Boss Escort Defense"
                SnipeThief(urgentThief)
                return
            end
        end

        Runtime.Phase = "Boss Fight"
        local boss = FindPenguinBoss()
        if not boss then
            Runtime.Action = "Locating Penguin Boss..."
            task.wait(0.15)
            return
        end

        -- Priority 2b: During Boss hit i-frame (~1.0s), use the window to top up 5/5 snowballs instead of wasting shots
        if os.clock() < (Runtime.BossIframeUntil or 0) then
            local curCharges = GetTotalSnowballCharges()
            if curCharges < MAX_SNOWBALL_CHARGES then
                local beforeGrab = curCharges
                AcquireSnowball(MAX_SNOWBALL_CHARGES, "boss")
                if GetTotalSnowballCharges() > beforeGrab then
                    return
                end
            end
            Runtime.Action = string.format("Boss I-Frame Window (%.1fs | %d/%d Snow)", math.max(0, (Runtime.BossIframeUntil or 0) - os.clock()), GetTotalSnowballCharges(), MAX_SNOWBALL_CHARGES)
            task.wait(0.06)
            return
        end

        -- Refill up to 5 charges if empty (or <= 1 when a pile is nearby)
        local charges = GetTotalSnowballCharges()
        if charges <= 1 then
            local _, hrpNow = GetCharacter(0)
            local _, _, nearPileDist = FindNearestSnowPile(hrpNow and hrpNow.Position or TREE_ANCHOR)
            if charges <= 0 or (nearPileDist and nearPileDist <= 28) then
                AcquireSnowball(MAX_SNOWBALL_CHARGES, "boss")
                charges = GetTotalSnowballCharges()
            end
        end
        if charges <= 0 then
            local _, hrp = GetCharacter(0)
            if hrp and (hrp.Position - GUARD_STANDOFF).Magnitude > 14 then
                SafeTeleport(GUARD_STANDOFF, TREE_ANCHOR, 0.05)
            end
            Runtime.Action = "Waiting for SnowPile..."
            task.wait(0.12)
            return
        end

        local bossRoot = GetModelRoot(boss)
        local bossHitbox = boss:FindFirstChild("SnowballHitbox") or boss:FindFirstChild("Head") or boss:FindFirstChild("Head.001") or bossRoot
        if not (bossRoot and bossHitbox) then
            task.wait(0.12)
            return
        end

        local function GetBossAimCenter()
            return Vector3.new(bossHitbox.Position.X, math.clamp(bossHitbox.Position.Y, 4.5, 8.2), bossHitbox.Position.Z)
        end

        -- Elevated Flank Perch outside Boss walk lane (avoids Boss contact/melee Deaths while hitting SnowballHitbox)
        local aimCenter = GetBossAimCenter()
        local char = LocalPlayer.Character
        local myHead = char and char:FindFirstChild("Head")
        local _, hrp = GetCharacter(0)
        local myHeadPos = myHead and myHead.Position or (hrp and (hrp.Position + Vector3.new(0, 1.5, 0)))

        local dist = myHeadPos and (myHeadPos - aimCenter).Magnitude or 999
        local tooLow = not hrp or hrp.Position.Y < (bossRoot.Position.Y + 0.8)
        if not myHeadPos or tooLow or dist < 11.5 or dist > 24.0 or myHeadPos.X > -78 or not HasClearLOS(myHeadPos, aimCenter, boss, 0.45) then
            local bPos = bossRoot.Position
            local fwd = TREE_ANCHOR - bPos
            local flank = Vector3.new(-fwd.Z, 0, fwd.X)
            if flank.Magnitude < 0.05 then
                flank = Vector3.new(0, 0, 1)
            end
            local standPos = FindClearStandoff(
                boss,
                aimCenter,
                { 16.5, 14.5, 19.5, 13.0 },
                math.max(bPos.Y + 1.4, 4.8),
                flank,
                Runtime.BossMissStreak,
                -80,
                0.45
            )
            SafeTeleport(standPos, aimCenter, 0.14)
            aimCenter = GetBossAimCenter()
            char = LocalPlayer.Character
            myHead = char and char:FindFirstChild("Head")
            _, hrp = GetCharacter(0)
            myHeadPos = myHead and myHead.Position or (standPos + Vector3.new(0, 1.5, 0))
            dist = (myHeadPos - aimCenter).Magnitude
        end

        if not EnsureSnowballEquipped() then
            return
        end

        -- Fire 1 verified Boss shot per cycle so every post-shot window immediately checks thieves
        WaitForThrowCooldown()
        local hpBefore = Players:GetAttribute("BossHealth") or 0
        local chargesBefore = GetTotalSnowballCharges()
        local aimPos = ComputeBallisticAim(myHeadPos, aimCenter, bossRoot.AssemblyLinearVelocity)
        Runtime.Action = string.format("Boss Snipe (%d/%d HP | %d Snow)", math.floor(hpBefore), math.floor(bossMax), chargesBefore)
        if not ThrowSnowballAt(aimPos) then
            task.wait(0.08)
            return
        end

        Runtime.BossShotsFired = Runtime.BossShotsFired + 1
        local hitConfirmed = false
        local t0 = os.clock()
        while os.clock() - t0 < 0.40 do
            if (Players:GetAttribute("BossHealth") or 0) < hpBefore then
                hitConfirmed = true
                break
            end
            task.wait(0.03)
        end

        local hpAfter = Players:GetAttribute("BossHealth") or 0
        local chargesAfter = GetTotalSnowballCharges()
        local bPosNow = bossRoot.Position
        Runtime.LastBossDiag = string.format(
            "d=%.1f hp=%d->%d ch=%d->%d hit=%s bPos=(%.0f,%.0f,%.0f) pPos=(%.0f,%.0f,%.0f)",
            dist, hpBefore, hpAfter, chargesBefore, chargesAfter,
            tostring(Runtime.LastHitInst or "none"),
            bPosNow.X, bPosNow.Y, bPosNow.Z,
            myHeadPos.X, myHeadPos.Y, myHeadPos.Z
        )

        if hitConfirmed then
            Runtime.BossMissStreak = 0
            -- Use 1.00s Boss i-frame window to clear thieves & top up 5/5 snowballs on next cycle
            Runtime.BossIframeUntil = os.clock() + 1.00
            return
        elseif chargesAfter >= chargesBefore then
            task.wait(0.10)
            return
        elseif string.find(string.lower(Runtime.LastHitInst or ""), "snowballhitbox", 1, true) then
            Runtime.BossIframeUntil = os.clock() + 0.55
            return
        else
            Runtime.BossMissStreak = (Runtime.BossMissStreak or 0) + 1
            task.wait(0.15)
            return
        end
    end

    -- 3. Check Doctor Harlow Quest Start / Post-Boss Turn-in (Prompt OR Proximity-triggered)
    local bossArrivesAt = Players:GetAttribute("BossArrivesAt")
    local harlowModel, harlowPP = FindDoctorHarlow()
    if harlowModel and not bossArrivesAt and (not bossMax or (bossHp or 0) <= 0) and (Settings.AutoGiftsplosion or Settings.AutoHarlowDialogue) then
        Runtime.Phase = "Quest Dialogue"
        if harlowPP and harlowPP.Enabled then
            if os.clock() - Runtime.LastDialogueTime > 1.5 then
                Runtime.Action = "Talking to Doctor Harlow..."
                Runtime.LastDialogueTime = os.clock()
                TriggerPrompt(harlowPP, 3.0)
                task.wait(0.35)
                HandleDialogueUI()
            end
        else
            local docPos = harlowModel:GetPivot().Position
            local _, hrp = GetCharacter(1)
            local standPos = Vector3.new(docPos.X, math.max(docPos.Y + 0.8, 3.1), docPos.Z + 3.2)
            if hrp and (hrp.Position - standPos).Magnitude > 4.5 then
                Runtime.Action = "Approaching Doctor Harlow..."
                SafeTeleport(standPos, docPos, 0.15)
            else
                Runtime.Action = "Waiting for Dr. Harlow dialogue..."
            end
            HandleDialogueUI()
        end
        task.wait(0.25)
        return
    end

    -- 4. Gift Defense Wave (Only when Quest is active and Boss has not been defeated yet)
    local cd = Workspace:FindFirstChild("ChristmasDecor")
    local hasQuest = cd and cd:FindFirstChild("Quest") ~= nil
    local bossNameAttr = Players:GetAttribute("BossName")
    local bossHpAttr = Players:GetAttribute("BossHealth")
    local bossDefeated = (bossHpAttr ~= nil and bossHpAttr <= 0 and ((bossMax ~= nil and bossMax > 0) or (type(bossNameAttr) == "string" and bossNameAttr ~= "")))
    if (Settings.AutoGiftsplosion or Settings.AutoSnowballDefense) and (bossArrivesAt ~= nil or (hasQuest and not bossDefeated)) then
        Runtime.Phase = "Defending Gifts"
        local target = SelectPriorityThief()

        if not target then
            local charges = GetTotalSnowballCharges()
            if charges < MAX_SNOWBALL_CHARGES then
                local before = charges
                AcquireSnowball(MAX_SNOWBALL_CHARGES, "thief")
                if GetTotalSnowballCharges() > before then
                    task.wait(0.05)
                    return
                end
            end

            -- Pre-Boss Ambush: stop Shift 1 chores in last 20s or when >=3 gifts lost so Tree stays defended
            local bossIn = bossArrivesAt and (bossArrivesAt - Workspace:GetServerTimeNow()) or 999
            if bossIn > 20 and giftsLost < 3 and (Settings.AutoGiftsplosion or Settings.AutoFinishShift) and (Players:GetAttribute("Night") or 1) == 1 and not Players:GetAttribute("NightCompleted") then
                if RunFinishShiftStep() then
                    return
                end
            end

            local _, hrp = GetCharacter(0)
            if hrp and (hrp.Position - GUARD_STANDOFF).Magnitude > 14 then
                SafeTeleport(GUARD_STANDOFF, TREE_ANCHOR, 0.05)
            end
            Runtime.Action = string.format("Armed (%d/%d Snow) & guarding Tree", GetTotalSnowballCharges(), MAX_SNOWBALL_CHARGES)
            task.wait(0.15)
            return
        end

        SnipeThief(target)
        return
    end

    -- 5. Post-Boss Shift / Check-In Queue Completion (unlocks Night 2 Dr. Harlow turn-in in Solo)
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local objRoot = pg and pg:FindFirstChild("Objective")
    local objLbl = objRoot and objRoot:FindFirstChild("objective", true)
    local objTxt = objLbl and objLbl.Text or ""
    if (Settings.AutoGiftsplosion or Settings.AutoFinishShift) and (objTxt == "Finish the shift" or objTxt == "Wait for Dr Harlow" or bossDefeated) then
        Runtime.Phase = "Finishing Shift"
        if RunFinishShiftStep() then
            return
        end
    end

    Runtime.Phase = "Standby"
    Runtime.Action = "Waiting for next objective..."
    task.wait(0.3)
end

local function RunCoordinatorLoop(myGen)
    Log("Automation Coordinator started (PlaceId=" .. tostring(game.PlaceId) .. ")")
    while Runtime.IsRunning and Runtime.SessionGen == myGen do
        Runtime.LastCoordinatorBeat = os.clock()

        local ok, err = pcall(function()
            -- Periodic authoritative badge verification
            if CheckBadgeOwnership(false) and Settings.StopWhenBadgeOwned then
                Runtime.Phase = "COMPLETED"
                Runtime.Action = "Badge QUACK (#" .. tostring(BADGE_ID) .. ") Unlocked!"
                task.wait(1.5)
                return
            end

            if not (Settings.AutoGiftsplosion or Settings.AutoLobbyJoin or Settings.AutoSnowballDefense or Settings.AutoBossFight or Settings.AutoHarlowDialogue) then
                Runtime.Phase = "Paused"
                Runtime.Action = "All automation toggles disabled"
                task.wait(0.4)
                return
            end

            if game.PlaceId == LOBBY_PLACE_ID then
                if Settings.AutoGiftsplosion or Settings.AutoLobbyJoin then
                    if Workspace:GetAttribute("GiftsplosionActive") == true then
                        Runtime.Phase = "Lobby"
                        if os.clock() - Runtime.LastQuickPlayTime >= 5.0 then
                            Runtime.LastQuickPlayTime = os.clock()
                            Runtime.Action = "Joining Giftsplosion match..."
                            FireRemote("QuickPlay", "Giftsplosion")
                        else
                            Runtime.Action = "Waiting for Giftsplosion teleport..."
                        end
                    else
                        Runtime.Phase = "Lobby"
                        Runtime.Action = "GiftsplosionActive is false on server"
                    end
                else
                    Runtime.Phase = "Lobby"
                    Runtime.Action = "Auto Lobby Join disabled"
                end
                task.wait(0.5)
            elseif game.PlaceId == MATCH_PLACE_ID then
                RunMatchCycle()
            else
                Runtime.Phase = "Unsupported Place"
                Runtime.Action = "PlaceId: " .. tostring(game.PlaceId)
                task.wait(1)
            end
        end)

        if not ok then
            Runtime.Action = "Recovered from error: " .. tostring(err)
            Log("Coordinator error: " .. tostring(err))
            task.wait(0.5)
        end
    end
end

-- Spawn Coordinator + Supervisor Watchdog (Rule 7.7)
local activeGen = Runtime.SessionGen
task.spawn(RunCoordinatorLoop, activeGen)

task.spawn(function()
    while Runtime.IsRunning do
        task.wait(3.0)
        if not Runtime.IsRunning then break end
        if (os.clock() - Runtime.LastCoordinatorBeat) > 12.0 then
            Log("Watchdog: Coordinator stalled >12s, restarting worker...")
            Runtime.SessionGen = os.clock() * 1000
            Runtime.LastCoordinatorBeat = os.clock()
            task.spawn(RunCoordinatorLoop, Runtime.SessionGen)
        end
    end
end)

-- ==============================================================================
-- 9. NATIVE ANIMAL HOSPITAL x GIFTSPLOSION GUI
-- ==============================================================================
local FONT_TITLE = Font.new("rbxassetid://12187376739", Enum.FontWeight.Heavy)
local FONT_BODY = Font.new("rbxassetid://12187366846", Enum.FontWeight.Bold)
local FONT_MONO = Font.fromEnum(Enum.Font.Code)

local PALETTE = {
    BgMain = Color3.fromRGB(17, 21, 34),
    BgCard = Color3.fromRGB(26, 32, 52),
    BgDark = Color3.fromRGB(11, 14, 24),
    Purple = Color3.fromRGB(135, 60, 210),
    LavenderStroke = Color3.fromRGB(205, 165, 255),
    FestiveRed = Color3.fromRGB(200, 35, 50),
    FestiveGreen = Color3.fromRGB(45, 210, 110),
    IceCyan = Color3.fromRGB(150, 235, 255),
    Gold = Color3.fromRGB(255, 215, 75),
    White = Color3.fromRGB(245, 248, 255),
    Muted = Color3.fromRGB(165, 178, 205),
    BorderDark = Color3.fromRGB(48, 58, 92),
}

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = GUI_NAME
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 500

local parentOk = pcall(function()
    ScreenGui.Parent = uiRoot
end)
if not parentOk or not ScreenGui.Parent then
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end
Runtime.ActiveGui = ScreenGui

local RootContainer = Instance.new("Frame")
RootContainer.Name = "RootContainer"
RootContainer.BackgroundTransparency = 1
RootContainer.AnchorPoint = Vector2.new(1, 0)
RootContainer.Position = UDim2.new(1, -18, 0, 18)
RootContainer.Size = UDim2.fromOffset(348, 430)
RootContainer.Parent = ScreenGui

local UiScale = Instance.new("UIScale")
UiScale.Parent = RootContainer

local function UpdateViewportScale()
    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
    local minAxis = math.min(vp.X, vp.Y)
    -- Mobile landscape ~360-450px height -> ~0.70-0.82; Desktop 1080p -> 1.0
    local scale = math.clamp(minAxis / 760, 0.68, 1.12)
    UiScale.Scale = scale
end
UpdateViewportScale()

local cam = Workspace.CurrentCamera
if cam then
    TrackConn(cam:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateViewportScale))
end

-- Helper constructors
local function AddCorner(obj, px)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, px or 10)
    c.Parent = obj
    return c
end

local function AddStroke(obj, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or PALETTE.BorderDark
    s.Thickness = thickness or 2
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = obj
    return s
end

-- Make any frame draggable with Mouse & Touch
local function MakeDraggable(dragHandle, targetFrame)
    local dragging = false
    local dragInput = nil
    local dragStart = nil
    local startPos = nil

    TrackConn(dragHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragInput = input
            dragStart = input.Position
            startPos = targetFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end))

    TrackConn(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            local scale = UiScale.Scale > 0 and UiScale.Scale or 1
            targetFrame.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + (delta.X / scale),
                startPos.Y.Scale,
                startPos.Y.Offset + (delta.Y / scale)
            )
        end
    end))
end

-- Main Card
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainCard"
MainFrame.Size = UDim2.fromScale(1, 1)
MainFrame.BackgroundColor3 = PALETTE.BgMain
MainFrame.Parent = RootContainer
AddCorner(MainFrame, 12)
AddStroke(MainFrame, PALETTE.LavenderStroke, 2.2)

local MainGrad = Instance.new("UIGradient")
MainGrad.Rotation = 135
MainGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(22, 27, 45)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(13, 16, 28)),
})
MainGrad.Parent = MainFrame

-- Header Bar (Purple Giftsplosion Accent)
local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 46)
Header.BackgroundColor3 = PALETTE.Purple
Header.Parent = MainFrame
AddCorner(Header, 12)

local HeaderFlat = Instance.new("Frame")
HeaderFlat.BorderSizePixel = 0
HeaderFlat.BackgroundColor3 = PALETTE.Purple
HeaderFlat.Position = UDim2.new(0, 0, 1, -12)
HeaderFlat.Size = UDim2.new(1, 0, 0, 12)
HeaderFlat.Parent = Header

local TitleLabel = Instance.new("TextLabel")
TitleLabel.BackgroundTransparency = 1
TitleLabel.Position = UDim2.fromOffset(12, 4)
TitleLabel.Size = UDim2.new(1, -60, 0, 22)
TitleLabel.FontFace = FONT_TITLE
TitleLabel.Text = "GIFTSPLOSION 2026"
TitleLabel.TextColor3 = PALETTE.White
TitleLabel.TextSize = 16
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = Header
AddStroke(TitleLabel, Color3.fromRGB(35, 15, 60), 1.5)

local SubLabel = Instance.new("TextLabel")
SubLabel.BackgroundTransparency = 1
SubLabel.Position = UDim2.fromOffset(12, 25)
SubLabel.Size = UDim2.new(1, -60, 0, 16)
SubLabel.FontFace = FONT_BODY
SubLabel.Text = "Animal Hospital  |  @FhriiXPloit"
SubLabel.TextColor3 = PALETTE.IceCyan
SubLabel.TextSize = 11
SubLabel.TextXAlignment = Enum.TextXAlignment.Left
SubLabel.Parent = Header

local MinBtn = Instance.new("TextButton")
MinBtn.Name = "MinimizeBtn"
MinBtn.AnchorPoint = Vector2.new(1, 0.5)
MinBtn.Position = UDim2.new(1, -10, 0.5, 0)
MinBtn.Size = UDim2.fromOffset(28, 28)
MinBtn.BackgroundColor3 = PALETTE.BgDark
MinBtn.FontFace = FONT_TITLE
MinBtn.Text = "-"
MinBtn.TextColor3 = PALETTE.White
MinBtn.TextSize = 18
MinBtn.Parent = Header
AddCorner(MinBtn, 8)
AddStroke(MinBtn, PALETTE.LavenderStroke, 1.5)

MakeDraggable(Header, RootContainer)

-- Minimized Pill
local MiniPill = Instance.new("TextButton")
MiniPill.Name = "MiniPill"
MiniPill.AnchorPoint = Vector2.new(1, 0)
MiniPill.Position = UDim2.new(1, 0, 0, 0)
MiniPill.Size = UDim2.fromOffset(230, 38)
MiniPill.BackgroundColor3 = PALETTE.Purple
MiniPill.Visible = false
MiniPill.Text = ""
MiniPill.AutoButtonColor = false
MiniPill.Parent = RootContainer
AddCorner(MiniPill, 19)
AddStroke(MiniPill, PALETTE.LavenderStroke, 2)

local MiniText = Instance.new("TextLabel")
MiniText.BackgroundTransparency = 1
MiniText.Position = UDim2.fromOffset(12, 0)
MiniText.Size = UDim2.new(1, -40, 1, 0)
MiniText.FontFace = FONT_BODY
MiniText.Text = "Giftsplosion | @FhriiXPloit"
MiniText.TextColor3 = PALETTE.White
MiniText.TextSize = 12
MiniText.TextXAlignment = Enum.TextXAlignment.Left
MiniText.Parent = MiniPill

local MiniExpand = Instance.new("TextLabel")
MiniExpand.BackgroundTransparency = 1
MiniExpand.AnchorPoint = Vector2.new(1, 0.5)
MiniExpand.Position = UDim2.new(1, -10, 0.5, 0)
MiniExpand.Size = UDim2.fromOffset(20, 20)
MiniExpand.FontFace = FONT_TITLE
MiniExpand.Text = "+"
MiniExpand.TextColor3 = PALETTE.IceCyan
MiniExpand.TextSize = 16
MiniExpand.Parent = MiniPill

MakeDraggable(MiniPill, RootContainer)

-- Telemetry Status Box
local StatusCard = Instance.new("Frame")
StatusCard.Position = UDim2.fromOffset(12, 56)
StatusCard.Size = UDim2.new(1, -24, 0, 114)
StatusCard.BackgroundColor3 = PALETTE.BgCard
StatusCard.Parent = MainFrame
AddCorner(StatusCard, 10)
AddStroke(StatusCard, PALETTE.BorderDark, 1.5)

local BadgeRow = Instance.new("TextLabel")
BadgeRow.BackgroundTransparency = 1
BadgeRow.Position = UDim2.fromOffset(10, 6)
BadgeRow.Size = UDim2.new(1, -20, 0, 18)
BadgeRow.FontFace = FONT_BODY
BadgeRow.Text = "Badge: QUACK (#105332501206894) [Checking...]"
BadgeRow.TextColor3 = PALETTE.Gold
BadgeRow.TextSize = 12
BadgeRow.TextXAlignment = Enum.TextXAlignment.Left
BadgeRow.Parent = StatusCard

local PhaseRow = Instance.new("TextLabel")
PhaseRow.BackgroundTransparency = 1
PhaseRow.Position = UDim2.fromOffset(10, 26)
PhaseRow.Size = UDim2.new(1, -20, 0, 18)
PhaseRow.FontFace = FONT_BODY
PhaseRow.Text = "Phase: Initializing..."
PhaseRow.TextColor3 = PALETTE.IceCyan
PhaseRow.TextSize = 12
PhaseRow.TextXAlignment = Enum.TextXAlignment.Left
PhaseRow.Parent = StatusCard

local ActionRow = Instance.new("TextLabel")
ActionRow.BackgroundTransparency = 1
ActionRow.Position = UDim2.fromOffset(10, 44)
ActionRow.Size = UDim2.new(1, -20, 0, 16)
ActionRow.FontFace = FONT_MONO
ActionRow.Text = "Action: Booting..."
ActionRow.TextColor3 = PALETTE.Muted
ActionRow.TextSize = 11
ActionRow.TextTruncate = Enum.TextTruncate.AtEnd
ActionRow.TextXAlignment = Enum.TextXAlignment.Left
ActionRow.Parent = StatusCard

local StatsRow = Instance.new("TextLabel")
StatsRow.BackgroundTransparency = 1
StatsRow.Position = UDim2.fromOffset(10, 63)
StatsRow.Size = UDim2.new(1, -20, 0, 16)
StatsRow.FontFace = FONT_MONO
StatsRow.Text = "Gifts: 0/0 | Sanity: 100% | Hits: 0"
StatsRow.TextColor3 = PALETTE.White
StatsRow.TextSize = 11
StatsRow.TextXAlignment = Enum.TextXAlignment.Left
StatsRow.Parent = StatusCard

-- Boss / Countdown Progress Bar (matches native BossHealthLocal)
local BarBg = Instance.new("Frame")
BarBg.Position = UDim2.fromOffset(10, 84)
BarBg.Size = UDim2.new(1, -20, 0, 20)
BarBg.BackgroundColor3 = PALETTE.BgDark
BarBg.ClipsDescendants = true
BarBg.Parent = StatusCard
AddCorner(BarBg, 6)
AddStroke(BarBg, Color3.fromRGB(0, 0, 0), 1.5)

local BarFill = Instance.new("Frame")
BarFill.Size = UDim2.fromScale(0, 1)
BarFill.BackgroundColor3 = PALETTE.FestiveGreen
BarFill.BorderSizePixel = 0
BarFill.Parent = BarBg
AddCorner(BarFill, 6)

local BarText = Instance.new("TextLabel")
BarText.BackgroundTransparency = 1
BarText.Size = UDim2.fromScale(1, 1)
BarText.FontFace = FONT_BODY
BarText.Text = "Boss Timer: --:--"
BarText.TextColor3 = PALETTE.White
BarText.TextSize = 11
BarText.ZIndex = 3
BarText.Parent = BarBg
AddStroke(BarText, Color3.fromRGB(0, 0, 0), 1)

-- Scrollable Toggles List
local ToggleList = Instance.new("ScrollingFrame")
ToggleList.Position = UDim2.fromOffset(12, 178)
ToggleList.Size = UDim2.new(1, -24, 1, -214)
ToggleList.BackgroundTransparency = 1
ToggleList.BorderSizePixel = 0
ToggleList.ScrollBarThickness = 4
ToggleList.ScrollBarImageColor3 = PALETTE.LavenderStroke
ToggleList.CanvasSize = UDim2.fromOffset(0, 0)
ToggleList.AutomaticCanvasSize = Enum.AutomaticSize.Y
ToggleList.Parent = MainFrame

local ListLayout = Instance.new("UIListLayout")
ListLayout.Padding = UDim.new(0, 6)
ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
ListLayout.Parent = ToggleList

local ToggleDefs = {
    { key = "AutoGiftsplosion", label = "Auto Giftsplosion (Master)", desc = "Full auto: Lobby -> Harlow -> Defend -> Boss" },
    { key = "AutoSnowballDefense", label = "Auto Defend Gifts", desc = "Snipe thief penguins with ballistic prediction" },
    { key = "AutoBossFight", label = "Auto Penguin Boss", desc = "Elevated safe standoff & rapid snowball DPS" },
    { key = "AutoHarlowDialogue", label = "Auto Harlow & Popups", desc = "Auto-talk Dr. Harlow & dismiss popups" },
    { key = "AutoFinishShift", label = "Auto Finish Shift 1", desc = "Interleaved solo check-in & patient treatment" },
    { key = "AutoLobbyJoin", label = "Auto Join Giftsplosion", desc = "Auto QuickPlay('Giftsplosion') from Lobby" },
    { key = "StopWhenBadgeOwned", label = "Stop When Badge Owned", desc = "Auto-idle once Badge QUACK is unlocked" },
    { key = "InfiniteSanity", label = "Infinite Sanity & Health", desc = "Locks Sanity 100% & protects Humanoid HP" },
    { key = "InstantPrompts", label = "Instant Prompts & Noclip", desc = "Zero hold time, wall bypass & Anti-AFK" },
    { key = "TacticalESP", label = "Tactical ESP Highlights", desc = "Highlight Thieves, Boss & active SnowPiles" },
}

for idx, def in ipairs(ToggleDefs) do
    local row = Instance.new("TextButton")
    row.Name = def.key
    row.LayoutOrder = idx
    row.Size = UDim2.new(1, -4, 0, 38)
    row.BackgroundColor3 = PALETTE.BgCard
    row.Text = ""
    row.AutoButtonColor = false
    row.Parent = ToggleList
    AddCorner(row, 8)
    local rowStroke = AddStroke(row, PALETTE.BorderDark, 1.2)

    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.Position = UDim2.fromOffset(10, 3)
    lbl.Size = UDim2.new(1, -60, 0, 18)
    lbl.FontFace = FONT_BODY
    lbl.Text = def.label
    lbl.TextColor3 = PALETTE.White
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local sub = Instance.new("TextLabel")
    sub.BackgroundTransparency = 1
    sub.Position = UDim2.fromOffset(10, 20)
    sub.Size = UDim2.new(1, -60, 0, 14)
    sub.FontFace = FONT_MONO
    sub.Text = def.desc
    sub.TextColor3 = PALETTE.Muted
    sub.TextSize = 10
    sub.TextTruncate = Enum.TextTruncate.AtEnd
    sub.TextXAlignment = Enum.TextXAlignment.Left
    sub.Parent = row

    local pill = Instance.new("Frame")
    pill.AnchorPoint = Vector2.new(1, 0.5)
    pill.Position = UDim2.new(1, -10, 0.5, 0)
    pill.Size = UDim2.fromOffset(40, 20)
    pill.Parent = row
    AddCorner(pill, 10)

    local knob = Instance.new("Frame")
    knob.AnchorPoint = Vector2.new(0, 0.5)
    knob.Size = UDim2.fromOffset(14, 14)
    knob.BackgroundColor3 = PALETTE.White
    knob.Parent = pill
    AddCorner(knob, 7)

    local function RefreshToggle(instant)
        local on = Settings[def.key] == true
        local targetColor = on and PALETTE.FestiveGreen or Color3.fromRGB(70, 76, 98)
        local targetKnob = on and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
        rowStroke.Color = on and Color3.fromRGB(65, 160, 110) or PALETTE.BorderDark
        if instant then
            pill.BackgroundColor3 = targetColor
            knob.Position = targetKnob
        else
            TweenService:Create(pill, TweenInfo.new(0.16), { BackgroundColor3 = targetColor }):Play()
            TweenService:Create(knob, TweenInfo.new(0.16), { Position = targetKnob }):Play()
        end
    end
    RefreshToggle(true)

    TrackConn(row.Activated:Connect(function()
        Settings[def.key] = not Settings[def.key]
        RefreshToggle(false)
        SaveSettings()
    end))
end

-- Footer Credit & UGC Target
local Footer = Instance.new("TextLabel")
Footer.BackgroundTransparency = 1
Footer.AnchorPoint = Vector2.new(0, 1)
Footer.Position = UDim2.new(0, 12, 1, -8)
Footer.Size = UDim2.new(1, -24, 0, 20)
Footer.FontFace = FONT_MONO
Footer.Text = "Target UGC: 82807982009448 (Ratthew Plush) | @FhriiXPloit"
Footer.TextColor3 = PALETTE.Muted
Footer.TextSize = 10
Footer.TextXAlignment = Enum.TextXAlignment.Left
Footer.Parent = MainFrame

-- Minimize Logic
local function ApplyMinimizedState()
    local min = Settings.UIMinimized == true
    MainFrame.Visible = not min
    MiniPill.Visible = min
end
ApplyMinimizedState()

TrackConn(MinBtn.Activated:Connect(function()
    Settings.UIMinimized = true
    ApplyMinimizedState()
    SaveSettings()
end))

TrackConn(MiniPill.Activated:Connect(function()
    Settings.UIMinimized = false
    ApplyMinimizedState()
    SaveSettings()
end))

-- Live UI Telemetry Updater
task.spawn(function()
    while Runtime.IsRunning do
        pcall(function()
            if Runtime.BadgeOwned then
                BadgeRow.Text = "Badge: QUACK (#105332501206894) [UNLOCKED!]"
                BadgeRow.TextColor3 = PALETTE.FestiveGreen
            else
                BadgeRow.Text = "Badge: QUACK (#105332501206894) [In Progress]"
                BadgeRow.TextColor3 = PALETTE.Gold
            end

            PhaseRow.Text = "Phase: " .. tostring(Runtime.Phase)
            ActionRow.Text = "Action: " .. tostring(Runtime.Action)

            local giftsTotal = Players:GetAttribute("GiftsTotal") or 0
            local giftsLost = Players:GetAttribute("GiftsLost") or 0
            local giftsSafe = math.max(0, giftsTotal - giftsLost)
            local sanity = math.round(LocalPlayer:GetAttribute("Sanity") or 100)
            StatsRow.Text = string.format("Gifts: %d/%d | Snow: %d/%d | Sanity: %d%% | Hits: %d", giftsSafe, giftsTotal, GetTotalSnowballCharges(), MAX_SNOWBALL_CHARGES, sanity, Runtime.PenguinsRepelled)

            local bossMax = Players:GetAttribute("BossMaxHealth")
            local bossHp = Players:GetAttribute("BossHealth") or bossMax
            local bossAt = Players:GetAttribute("BossArrivesAt")

            if bossMax and bossMax > 0 then
                local ratio = math.clamp((bossHp or 0) / bossMax, 0, 1)
                BarFill.BackgroundColor3 = PALETTE.FestiveRed
                BarFill.Size = UDim2.fromScale(ratio, 1)
                BarText.Text = string.format("Penguin Boss: %d / %d HP", math.max(0, math.floor(bossHp or 0)), math.floor(bossMax))
            elseif bossAt then
                local rem = math.max(0, math.ceil(bossAt - GetServerTime()))
                local ratio = math.clamp(1 - (rem / 600), 0.03, 1)
                BarFill.BackgroundColor3 = PALETTE.Purple
                BarFill.Size = UDim2.fromScale(ratio, 1)
                BarText.Text = string.format("Boss Arrives In: %d:%02d", rem // 60, rem % 60)
            else
                BarFill.BackgroundColor3 = PALETTE.FestiveGreen
                BarFill.Size = UDim2.fromScale(Runtime.BadgeOwned and 1 or 0, 1)
                BarText.Text = Runtime.BadgeOwned and "Badge Completed!" or "Waiting for Match / Harlow"
            end
        end)
        task.wait(0.2)
    end
end)

-- ==============================================================================
-- 10. FULL CLEANUP HOOK
-- ==============================================================================
Runtime.Cleanup = function()
    ClearAllHighlights()
    if Runtime.ActiveGui then
        pcall(function() Runtime.ActiveGui:Destroy() end)
    end
    local camObj = Workspace.CurrentCamera
    if camObj and camObj.CameraType == Enum.CameraType.Scriptable then
        local _, _, hum = GetCharacter(0)
        if hum then
            camObj.CameraType = Enum.CameraType.Custom
            camObj.CameraSubject = hum
        end
    end
end

Log("Loaded successfully! Credits: @FhriiXPloit")
