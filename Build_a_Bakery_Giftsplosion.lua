--[[
    Build a Bakery — Giftsplosion 2026 UGC Automation
    Target Reward : Baked Treats (Avatar Accessory via "Giftsplosion Quest!" BadgeId 1553525921230096)
    Credits       : @FhriiXPloit on YouTube
]]

if game.PlaceId ~= 113450637321433 then
    return
end

local SCRIPT_ID = "__BUILD_A_BAKERY_GIFTSPLOSION_UGC"
if type(_G[SCRIPT_ID]) == "function" then
    pcall(_G[SCRIPT_ID])
end

-- Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local BadgeService = game:GetService("BadgeService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local _, CoreGui = pcall(game.GetService, game, "CoreGui")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    return
end

-- Constants
local BADGE_ID = 1553525921230096
local REQUIRED_RECIPES = 6
local REQUIRED_PASTRIES = 10
local CONFIG_FILE = "build_a_bakery_giftsplosion_cfg.json"
local GUI_NAME = "BuildABakeryGiftsplosionUI"

-- Game Modules (Wait with safe timeout)
local function requireModule(parent, ...)
    local current = parent
    for _, childName in ipairs({ ... }) do
        if not current then
            return nil
        end
        current = current:WaitForChild(childName, 10)
    end
    if not current then
        return nil
    end
    local ok, mod = pcall(require, current)
    return ok and mod or nil
end

local Net = requireModule(ReplicatedStorage, "Net", "Client")
local StateController = requireModule(ReplicatedStorage, "Client", "Controllers", "StateController")
local PlotOwnership = requireModule(ReplicatedStorage, "Client", "World", "PlotOwnership")
local RecipeData = requireModule(ReplicatedStorage, "Shared", "RecipeData")
local Discovery = requireModule(ReplicatedStorage, "Shared", "Discovery")
local Plates = requireModule(ReplicatedStorage, "Shared", "Placeable", "Plates")
local PlaceableConfig = requireModule(ReplicatedStorage, "Shared", "Placeable", "Config")
local WinterEventConfig = requireModule(ReplicatedStorage, "Shared", "WinterEvent")
local StandPricing = requireModule(ReplicatedStorage, "Shared", "StandPricing")
local Theme = requireModule(ReplicatedStorage, "Client", "UI", "Foundation", "Theme")

if not (Net and StateController and PlotOwnership and RecipeData and Discovery and Plates and PlaceableConfig and WinterEventConfig) then
    warn("[GiftsplosionUGC] Failed to load required Build a Bakery modules.")
    return
end

-- Default & Persisted Settings
local Settings = {
    AutoGiftsplosion = true,
    AutoClaimCash = true,
    AutoUnbox = true,
    AntiAfk = true,
    Minimized = false,
}

local function loadSettings()
    if type(isfile) == "function" and type(readfile) == "function" then
        local ok, exists = pcall(isfile, CONFIG_FILE)
        if ok and exists then
            local okRead, raw = pcall(readfile, CONFIG_FILE)
            if okRead and type(raw) == "string" and #raw > 0 then
                local okDec, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
                if okDec and type(decoded) == "table" then
                    for k, v in pairs(Settings) do
                        if type(decoded[k]) == type(v) then
                            Settings[k] = decoded[k]
                        end
                    end
                end
            end
        end
    end
end

local function saveSettings()
    if type(writefile) == "function" then
        local okEnc, encoded = pcall(HttpService.JSONEncode, HttpService, Settings)
        if okEnc and type(encoded) == "string" then
            pcall(writefile, CONFIG_FILE, encoded)
        end
    end
end

loadSettings()

-- Runtime State
local Runtime = {
    Destroyed = false,
    Connections = {},
    BadgeOwned = false,
    LastBadgeCheck = 0,
    StatusText = "Initializing...",
    PhaseText = "Starting",
    RecipesCount = 0,
    TableCount = 0,
    BagPastryCount = 0,
    CashAmount = 0,
    OpCounter = 900000,
    LastRecoverAt = 0,
    StuckReason = "",
    DailyLoginAttempted = false,
}

local function nextOpId()
    local ok, id = pcall(StateController.TrackRequest)
    if ok and type(id) == "number" then
        return id
    end
    Runtime.OpCounter += 1
    return Runtime.OpCounter
end

-- Recipe Catalog (Verified modifier-free, sorted by tier, time, cost)
local TARGET_RECIPES = {
    -- Tier 0 (0 recipes needed, GeneralIngredients: Flour $2, Butter $5)
    {
        Output = "Bread",
        Dough = "Dough",
        ShapeId = "LoafPan",
        BakeTime = 6,
        Yield = 1,
        Tier = 0,
        Ingredients = { { StandId = "GeneralIngredients", ItemId = "Flour", Count = 1, Price = 2 } },
    },
    {
        Output = "FlatBread",
        Dough = "Dough",
        ShapeId = "BakingTray",
        BakeTime = 6,
        Yield = 6,
        Tier = 0,
        Ingredients = { { StandId = "GeneralIngredients", ItemId = "Flour", Count = 1, Price = 2 } },
    },
    {
        Output = "Cookie",
        Dough = "ButterDough",
        ShapeId = "BakingTray",
        BakeTime = 6,
        Yield = 4,
        Tier = 0,
        Ingredients = {
            { StandId = "GeneralIngredients", ItemId = "Flour", Count = 1, Price = 2 },
            { StandId = "GeneralIngredients", ItemId = "Butter", Count = 1, Price = 5 },
        },
    },
    {
        Output = "Buns",
        Dough = "ButterDough",
        ShapeId = "MuffinTin",
        BakeTime = 6,
        Yield = 4,
        Tier = 0,
        Ingredients = {
            { StandId = "GeneralIngredients", ItemId = "Flour", Count = 1, Price = 2 },
            { StandId = "GeneralIngredients", ItemId = "Butter", Count = 1, Price = 5 },
        },
    },
    -- Tier 2 (2 recipes needed, GeneralIngredients2: Milk $4, Egg $5)
    {
        Output = "MeringueKisses",
        Dough = "WhippedPeaks",
        ShapeId = "BakingTray",
        BakeTime = 30,
        Yield = 6,
        Tier = 2,
        Ingredients = { { StandId = "GeneralIngredients2", ItemId = "Egg", Count = 1, Price = 5 } },
    },
    {
        Output = "PastelDeNata",
        Dough = "Custard",
        ShapeId = "MuffinTin",
        BakeTime = 30,
        Yield = 6,
        Tier = 2,
        Ingredients = {
            { StandId = "GeneralIngredients2", ItemId = "Egg", Count = 1, Price = 5 },
            { StandId = "GeneralIngredients2", ItemId = "Milk", Count = 1, Price = 4 },
        },
    },
    {
        Output = "ButtermilkBiscuit",
        Dough = "FlakyDough",
        ShapeId = "MuffinTin",
        BakeTime = 30,
        Yield = 6,
        Tier = 2,
        Ingredients = {
            { StandId = "GeneralIngredients", ItemId = "Flour", Count = 1, Price = 2 },
            { StandId = "GeneralIngredients", ItemId = "Butter", Count = 1, Price = 5 },
            { StandId = "GeneralIngredients2", ItemId = "Milk", Count = 1, Price = 4 },
        },
    },
    {
        Output = "SimpleCake",
        Dough = "Batter",
        ShapeId = "CakePan",
        BakeTime = 30,
        Yield = 1,
        Tier = 2,
        Ingredients = {
            { StandId = "GeneralIngredients", ItemId = "Flour", Count = 1, Price = 2 },
            { StandId = "GeneralIngredients", ItemId = "Butter", Count = 1, Price = 5 },
            { StandId = "GeneralIngredients2", ItemId = "Milk", Count = 1, Price = 4 },
            { StandId = "GeneralIngredients2", ItemId = "Egg", Count = 1, Price = 5 },
        },
    },
    {
        Output = "Waffle",
        Dough = "Batter",
        ShapeId = "WaffleIron",
        BakeTime = 30,
        Yield = 1,
        Tier = 2,
        Ingredients = {
            { StandId = "GeneralIngredients", ItemId = "Flour", Count = 1, Price = 2 },
            { StandId = "GeneralIngredients", ItemId = "Butter", Count = 1, Price = 5 },
            { StandId = "GeneralIngredients2", ItemId = "Milk", Count = 1, Price = 4 },
            { StandId = "GeneralIngredients2", ItemId = "Egg", Count = 1, Price = 5 },
        },
    },
    {
        Output = "Muffin",
        Dough = "Batter",
        ShapeId = "MuffinTin",
        BakeTime = 30,
        Yield = 6,
        Tier = 2,
        Ingredients = {
            { StandId = "GeneralIngredients", ItemId = "Flour", Count = 1, Price = 2 },
            { StandId = "GeneralIngredients", ItemId = "Butter", Count = 1, Price = 5 },
            { StandId = "GeneralIngredients2", ItemId = "Milk", Count = 1, Price = 4 },
            { StandId = "GeneralIngredients2", ItemId = "Egg", Count = 1, Price = 5 },
        },
    },
}

local MASS_PASTRY_RECIPE = TARGET_RECIPES[2] -- FlatBread (1 Flour, 6s, yields 6)

-- Utility Helpers
local function getCharacterRoot()
    local char = LocalPlayer.Character
    if not char then
        return nil, nil
    end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then
        return nil, nil
    end
    return hrp, hum
end

local function moveNearPosition(targetPos, maxDist)
    local hrp, hum = getCharacterRoot()
    if not hrp or not hum then
        local deadline = os.clock() + 5
        while not Runtime.Destroyed and os.clock() < deadline do
            hrp, hum = getCharacterRoot()
            if hrp and hum then
                break
            end
            task.wait(0.15)
        end
    end
    if not hrp or not hum then
        return false
    end
    maxDist = maxDist or 6
    if (hrp.Position - targetPos).Magnitude <= maxDist then
        return true
    end
    if hum.Sit then
        hum.Sit = false
        task.wait(0.05)
    end
    local offset = Vector3.new(0, 3.2, 3.5)
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    hrp.CFrame = CFrame.new(targetPos + offset, targetPos + Vector3.new(0, 3.2, 0))
    task.wait(0.18)
    return true
end

local function getModelPosition(inst)
    if not inst then
        return nil
    end
    if inst:IsA("Model") then
        local ok, cf = pcall(inst.GetPivot, inst)
        return ok and cf.Position or nil
    elseif inst:IsA("BasePart") then
        return inst.Position
    end
    return nil
end

local function waitForCondition(predicate, timeoutSec, stepSec)
    local deadline = os.clock() + (timeoutSec or 3)
    stepSec = stepSec or 0.1
    while not Runtime.Destroyed and os.clock() < deadline do
        local ok, res = pcall(predicate)
        if ok and res then
            return true, res
        end
        task.wait(stepSec)
    end
    return false, nil
end

-- Authoritative State Readers
local function getDiscoveryFlags()
    local keys = StateController.GetKeys("Discovery")
    return Discovery.FlagsFromKeys(keys or {})
end

local function getDiscoveredRecipeCount()
    return Discovery.CountRecipesDiscovered(getDiscoveryFlags())
end

local function getInventoryStacks()
    local result = {}
    local keys = StateController.GetKeys("Inventory") or {}
    for _, stackId in ipairs(keys) do
        local entry = StateController.GetKey("Inventory", stackId)
        if type(entry) == "table" and not entry.Stored then
            local count = type(entry.Guids) == "table" and #entry.Guids or 0
            if count > 0 then
                table.insert(result, {
                    StackId = stackId,
                    ItemName = entry.ItemName,
                    Quality = entry.Quality or "",
                    Modifiers = entry.Modifiers or "",
                    Count = count,
                })
            end
        end
    end
    return result
end

local function countItemInInventory(itemName)
    local total = 0
    for _, stack in ipairs(getInventoryStacks()) do
        if stack.ItemName == itemName then
            total += stack.Count
        end
    end
    return total
end

local function findInventoryStack(itemName)
    local fallback = nil
    for _, stack in ipairs(getInventoryStacks()) do
        if stack.ItemName == itemName and stack.Count > 0 then
            if stack.Modifiers == "" then
                return stack
            end
            if not fallback then
                fallback = stack
            end
        end
    end
    return fallback
end

local function getPlateableStacks()
    local list = {}
    local total = 0
    for _, stack in ipairs(getInventoryStacks()) do
        if Plates.CanHold(stack.ItemName) then
            table.insert(list, stack)
            total += stack.Count
        end
    end
    return list, total
end

local function getOwnMachinesByType(machineType)
    local list = {}
    for _, model in ipairs(CollectionService:GetTagged(PlaceableConfig.Tag)) do
        if model:IsA("Model") and PlotOwnership.IsInOwnPlot(model) then
            if model:GetAttribute("MachineType") == machineType then
                local placementId = model:GetAttribute("PlacementId")
                if type(placementId) == "string" and placementId ~= "" then
                    table.insert(list, {
                        Model = model,
                        PlacementId = placementId,
                        Boxed = model:GetAttribute("Boxed") == true,
                        State = StateController.GetKey("Machine", placementId),
                    })
                end
            end
        end
    end
    return list
end

local function getStandModel(standId)
    local standsFolder = workspace:FindFirstChild("Stands")
    return standsFolder and standsFolder:FindFirstChild(standId) or nil
end

local function getStandSlotInfo(standId, itemId)
    local standState = StateController.GetKey("Stand", standId)
    if type(standState) ~= "table" or type(standState.Slots) ~= "table" then
        return nil
    end
    for _, slot in ipairs(standState.Slots) do
        if slot.ItemId == itemId then
            return slot
        end
    end
    return nil
end

local function getSlotEffectivePrice(money, slot)
    if StandPricing and type(StandPricing.GetStandSlotPrice) == "function" then
        local ok, p = pcall(StandPricing.GetStandSlotPrice, money, slot)
        if ok and type(p) == "number" then
            return p
        end
    end
    return slot and slot.Price or 0
end

local function getStandRestockSeconds(standId)
    local standState = StateController.GetKey("Stand", standId)
    if type(standState) ~= "table" or type(standState.NextDeliveryAt) ~= "number" then
        return nil
    end
    return math.max(0, math.ceil(standState.NextDeliveryAt - workspace:GetServerTimeNow()))
end

local function getHollyModel()
    local tagged = CollectionService:GetTagged(WinterEventConfig.GiverTag)
    if #tagged > 0 then
        return tagged[1]
    end
    return workspace:FindFirstChild("WinterGiver_NPC")
end

local function getWinterTableModel()
    local tagged = CollectionService:GetTagged(WinterEventConfig.Tag)
    if #tagged > 0 then
        return tagged[1]
    end
    return workspace:FindFirstChild("WinterTable")
end

local function checkBadgeOwned(force)
    local now = os.clock()
    if not force and (now - Runtime.LastBadgeCheck) < 12 then
        return Runtime.BadgeOwned
    end
    Runtime.LastBadgeCheck = now
    local ok, has = pcall(BadgeService.UserHasBadgeAsync, BadgeService, LocalPlayer.UserId, BADGE_ID)
    if ok and type(has) == "boolean" then
        Runtime.BadgeOwned = has
    end
    return Runtime.BadgeOwned
end

-- Game Actions
local function claimFreeCash()
    if not Settings.AutoClaimCash then
        return false
    end
    local claimedAny = false

    -- 1. Unclaimed discovery rewards
    for _, flag in ipairs(StateController.GetKeys("Discovery") or {}) do
        if type(flag) == "string" and flag:sub(1, #Discovery.ITEM_FLAG_PREFIX) == Discovery.ITEM_FLAG_PREFIX then
            local entry = StateController.GetKey("Discovery", flag)
            if type(entry) == "table" and not entry.RewardClaimed then
                local rest = flag:sub(#Discovery.ITEM_FLAG_PREFIX + 1)
                local itemName, flavor = rest:match("^([^|]+)|Flavor:(.+)$")
                if not itemName then
                    itemName = rest
                    flavor = nil
                end
                if itemName and itemName ~= "" then
                    pcall(Net.ClaimDiscoveryReward.Fire, {
                        ItemName = itemName,
                        Flavor = flavor,
                    })
                    claimedAny = true
                    task.wait(0.08)
                end
            end
        end
    end

    -- 2. Daily Login (attempt once per session if Day == 0)
    if not Runtime.DailyLoginAttempted then
        local dl = StateController.Get("DailyLogin")
        if type(dl) == "table" and (dl.Day == 0 or dl.LastDay == 0) then
            Runtime.DailyLoginAttempted = true
            pcall(Net.ClaimDailyLogin.Fire)
            task.wait(0.08)
        end
    end

    -- 3. Vault & TipJar
    local vault = StateController.Get("Vault")
    if type(vault) == "table" and (vault.Balance or 0) > 0 then
        pcall(Net.CollectVault.Fire, { OpId = nextOpId() })
        claimedAny = true
    end

    local tipJar = StateController.Get("TipJar")
    if type(tipJar) == "table" and (tipJar.Balance or 0) > 0 then
        pcall(Net.CollectTipJar.Fire, { OpId = nextOpId() })
        claimedAny = true
    end

    return claimedAny
end

local function advanceEarlyOnboarding()
    local ob = StateController.Get("Onboarding")
    if type(ob) ~= "table" or ob.IsFinished then
        return
    end
    if ob.CurrentStep == "building_ready" then
        pcall(Net.OnboardingAdvance.Fire, { StepId = "reveal_completed" })
        task.wait(0.25)
        ob = StateController.Get("Onboarding")
    end
    if type(ob) == "table" and ob.CurrentStep == "reveal_completed" then
        pcall(Net.OnboardingAdvance.Fire, { StepId = "personalize_completed" })
        task.wait(0.25)
    end
end

local function unboxStarterMachines()
    if not Settings.AutoUnbox then
        return false
    end
    local unboxedAny = false
    for _, mType in ipairs({ "Mixer", "Oven" }) do
        for _, m in ipairs(getOwnMachinesByType(mType)) do
            if m.Boxed then
                Runtime.PhaseText = "Unboxing " .. mType
                Runtime.StatusText = "Unboxing starter " .. mType .. "..."
                local pos = getModelPosition(m.Model)
                if pos and not moveNearPosition(pos, 8) then
                    continue
                end
                pcall(Net.MachineAction.Fire, {
                    PlacementId = m.PlacementId,
                    Action = "Unbox",
                })
                waitForCondition(function()
                    return m.Model:GetAttribute("Boxed") ~= true
                end, 4, 0.1)
                unboxedAny = true
            end
        end
    end
    return unboxedAny
end

local function buyIngredientFromStand(standId, itemId)
    local standModel = getStandModel(standId)
    local slot = getStandSlotInfo(standId, itemId)
    if not slot then
        return false, "Stand slot not found for " .. itemId, false
    end
    if (slot.Stock or 0) <= 0 then
        local rem = getStandRestockSeconds(standId)
        local suffix = rem and (" (restock in " .. rem .. "s)") or ""
        return false, itemId .. " out of stock at " .. standId .. suffix, true
    end

    local wallet = StateController.Get("Wallet")
    local money = type(wallet) == "table" and (wallet.Money or 0) or 0
    local effectivePrice = getSlotEffectivePrice(money, slot)
    if money < effectivePrice then
        return false, "Insufficient cash for " .. itemId, false
    end

    if standModel then
        local pos = getModelPosition(standModel)
        if pos and not moveNearPosition(pos, 6) then
            return false, "Character unavailable", false
        end
    end

    local beforeCount = countItemInInventory(itemId)
    pcall(Net.BuyStandSlot.Fire, {
        OpId = nextOpId(),
        StandId = standId,
        SlotIndex = slot.Index,
    })

    local ok = waitForCondition(function()
        return countItemInInventory(itemId) > beforeCount
    end, 3.5, 0.1)

    return ok, ok and "Bought" or ("Purchase timeout for " .. itemId), false
end

local function ensureIngredientsForRecipe(recipe)
    for _, req in ipairs(recipe.Ingredients) do
        local have = countItemInInventory(req.ItemId)
        while have < req.Count and not Runtime.Destroyed and Settings.AutoGiftsplosion do
            Runtime.PhaseText = "Shopping"
            Runtime.StatusText = string.format("Buying %s (%d/%d)...", req.ItemId, have, req.Count)
            local ok, reason, isOutOfStock = buyIngredientFromStand(req.StandId, req.ItemId)
            if not ok then
                return false, reason, isOutOfStock
            end
            have = countItemInInventory(req.ItemId)
        end
    end
    return true, "Ready", false
end

local function collectMachineIfReady(machine)
    local state = StateController.GetKey("Machine", machine.PlacementId)
    if not state then
        return false
    end
    local hasOutputs = type(state.Outputs) == "table" and #state.Outputs > 0
    if state.State == "Done" or state.State == "Ready" or hasOutputs then
        local pos = getModelPosition(machine.Model)
        if pos and not moveNearPosition(pos, 6) then
            return false
        end
        pcall(Net.MachineAction.Fire, {
            PlacementId = machine.PlacementId,
            Action = "Interact",
        })
        waitForCondition(function()
            local s = StateController.GetKey("Machine", machine.PlacementId)
            return s and s.State == "Idle" and (#(s.Outputs or {}) == 0)
        end, 3.5, 0.1)
        return true
    end
    return false
end

local function clearMachineInputs(machine)
    local state = StateController.GetKey("Machine", machine.PlacementId)
    if not state then
        return
    end
    if type(state.Inputs) == "table" and #state.Inputs > 0 and (state.State == "Idle" or state.State == "Loaded") then
        local pos = getModelPosition(machine.Model)
        if pos and not moveNearPosition(pos, 6) then
            return
        end
        local clearAction = (state.MachineType == "Oven") and "RemoveItem" or "ReturnItems"
        pcall(Net.MachineAction.Fire, {
            PlacementId = machine.PlacementId,
            Action = clearAction,
        })
        waitForCondition(function()
            local s = StateController.GetKey("Machine", machine.PlacementId)
            return s and #(s.Inputs or {}) == 0 and s.State == "Idle"
        end, 3.0, 0.1)
    end
end

local function runMixCycle(mixer, recipe)
    collectMachineIfReady(mixer)
    local mState = StateController.GetKey("Machine", mixer.PlacementId)
    if not mState then
        return false, "Missing mixer state"
    end

    if mState.State == "Working" then
        Runtime.PhaseText = "Mixing"
        Runtime.StatusText = "Waiting for active mix to finish..."
        waitForCondition(function()
            local s = StateController.GetKey("Machine", mixer.PlacementId)
            return s and (s.State == "Done" or s.State == "Ready" or #(s.Outputs or {}) > 0 or s.State == "Idle")
        end, 10.0, 0.15)
        collectMachineIfReady(mixer)
        mState = StateController.GetKey("Machine", mixer.PlacementId)
        if not mState then
            return false, "Missing mixer state"
        end
        if countItemInInventory(recipe.Dough) >= 1 then
            return true, "Mixed"
        end
    end

    if mState.State ~= "Idle" then
        return false, "Mixer busy: " .. tostring(mState.State)
    end

    -- Clear leftover mismatched inputs if any
    if type(mState.Inputs) == "table" and #mState.Inputs > 0 then
        clearMachineInputs(mixer)
    end

    local pos = getModelPosition(mixer.Model)
    if pos and not moveNearPosition(pos, 6) then
        return false, "Character unavailable"
    end

    for _, req in ipairs(recipe.Ingredients) do
        for _ = 1, req.Count do
            local stack = findInventoryStack(req.ItemId)
            if not stack then
                return false, "Missing ingredient in bag: " .. req.ItemId
            end
            local curState = StateController.GetKey("Machine", mixer.PlacementId)
            local prevInputs = (curState and type(curState.Inputs) == "table") and #curState.Inputs or 0
            pcall(Net.MachineAction.Fire, {
                PlacementId = mixer.PlacementId,
                Action = "Interact",
                ItemName = stack.ItemName,
                StackId = stack.StackId,
            })
            local loaded = waitForCondition(function()
                local s = StateController.GetKey("Machine", mixer.PlacementId)
                return s and type(s.Inputs) == "table" and #s.Inputs > prevInputs
            end, 3.0, 0.08)
            if not loaded then
                return false, "Failed loading " .. req.ItemId .. " into Mixer"
            end
        end
    end

    Runtime.PhaseText = "Mixing"
    Runtime.StatusText = "Mixing " .. recipe.Dough .. "..."
    pcall(Net.MachineAction.Fire, {
        PlacementId = mixer.PlacementId,
        Action = "StartMixing",
        RecipeName = recipe.Dough,
    })

    local mixed = waitForCondition(function()
        local s = StateController.GetKey("Machine", mixer.PlacementId)
        return s and (s.State == "Done" or s.State == "Ready" or #(s.Outputs or {}) > 0)
    end, 8.0, 0.1)

    if not mixed then
        return false, "Mixer did not finish " .. recipe.Dough
    end

    local prevDough = countItemInInventory(recipe.Dough)
    pcall(Net.MachineAction.Fire, {
        PlacementId = mixer.PlacementId,
        Action = "Interact",
    })
    local collected = waitForCondition(function()
        local s = StateController.GetKey("Machine", mixer.PlacementId)
        return countItemInInventory(recipe.Dough) > prevDough or (s and s.State == "Idle" and #(s.Outputs or {}) == 0)
    end, 3.5, 0.1)

    return collected, collected and "Mixed" or "Failed collecting dough"
end

local function runBakeCycle(oven, recipe)
    collectMachineIfReady(oven)
    local oState = StateController.GetKey("Machine", oven.PlacementId)
    if not oState then
        return false, "Missing oven state"
    end

    -- Clear mismatched loaded dough before baking
    if oState.State == "Loaded" then
        local loadedInput = type(oState.Inputs) == "table" and oState.Inputs[1] or nil
        if not loadedInput or loadedInput.ItemName ~= recipe.Dough then
            clearMachineInputs(oven)
            oState = StateController.GetKey("Machine", oven.PlacementId)
            if not oState then
                return false, "Missing oven state"
            end
        end
    end

    if oState.State == "Idle" then
        if type(oState.Inputs) == "table" and #oState.Inputs > 0 then
            clearMachineInputs(oven)
        end

        local doughStack = findInventoryStack(recipe.Dough)
        if not doughStack then
            return false, "Missing dough in bag: " .. recipe.Dough
        end

        local pos = getModelPosition(oven.Model)
        if pos and not moveNearPosition(pos, 6) then
            return false, "Character unavailable"
        end

        Runtime.PhaseText = "Loading Oven"
        Runtime.StatusText = "Loading " .. recipe.Dough .. " for " .. recipe.Output .. "..."
        pcall(Net.MachineAction.Fire, {
            PlacementId = oven.PlacementId,
            Action = "Interact",
            ItemName = doughStack.ItemName,
            StackId = doughStack.StackId,
        })

        local loaded = waitForCondition(function()
            local s = StateController.GetKey("Machine", oven.PlacementId)
            return s and (s.State == "Loaded" or #(s.Inputs or {}) > 0)
        end, 3.5, 0.08)
        if not loaded then
            return false, "Failed loading " .. recipe.Dough .. " into Oven"
        end
        oState = StateController.GetKey("Machine", oven.PlacementId)
    end

    if oState.State == "Loaded" then
        local pos = getModelPosition(oven.Model)
        if pos and not moveNearPosition(pos, 6) then
            return false, "Character unavailable"
        end
        Runtime.PhaseText = "Baking"
        Runtime.StatusText = "Baking " .. recipe.Output .. " (" .. recipe.ShapeId .. ")..."
        pcall(Net.MachineAction.Fire, {
            PlacementId = oven.PlacementId,
            Action = "StartBaking",
            ShapeId = recipe.ShapeId,
            Quality = "Perfect",
        })
        local started = waitForCondition(function()
            local s = StateController.GetKey("Machine", oven.PlacementId)
            return s and s.State ~= "Loaded" and s.State ~= "Idle"
        end, 4.0, 0.1)
        if not started then
            return false, "Oven failed to start baking " .. recipe.Output
        end
        oState = StateController.GetKey("Machine", oven.PlacementId) or oState
    end

    -- Wait for bake to finish with live timer
    local maxWait = math.max((oState and oState.Duration or 0), (recipe.BakeTime or 30)) + 15
    local baked = waitForCondition(function()
        local s = StateController.GetKey("Machine", oven.PlacementId)
        if not s then
            return false
        end
        if s.State == "Done" or s.State == "Ready" or #(s.Outputs or {}) > 0 then
            return true
        end
        if type(s.StartedAt) == "number" and type(s.Duration) == "number" and s.Duration > 0 then
            local rem = math.max(0, math.ceil((s.StartedAt + s.Duration) - workspace:GetServerTimeNow()))
            Runtime.PhaseText = "Baking"
            Runtime.StatusText = string.format("Baking %s (%ds left)", recipe.Output, rem)
        end
        return false
    end, maxWait, 0.2)

    if not baked then
        return false, "Oven bake timeout for " .. recipe.Output
    end

    local pos = getModelPosition(oven.Model)
    if pos and not moveNearPosition(pos, 6) then
        return false, "Character unavailable"
    end

    local prevCount = countItemInInventory(recipe.Output)
    pcall(Net.MachineAction.Fire, {
        PlacementId = oven.PlacementId,
        Action = "Interact",
    })
    local collected = waitForCondition(function()
        local s = StateController.GetKey("Machine", oven.PlacementId)
        return countItemInInventory(recipe.Output) > prevCount or (s and s.State == "Idle" and #(s.Outputs or {}) == 0)
    end, 4.0, 0.1)

    if collected then
        claimFreeCash()
    end

    return collected, collected and "Baked" or ("Failed collecting " .. recipe.Output)
end

local function stockOnePastryToDisplayCase()
    local cases = getOwnMachinesByType("DisplayCase")
    if #cases == 0 then
        return false
    end
    local plateables = getPlateableStacks()
    if #plateables == 0 then
        return false
    end
    local dc = cases[1]
    local dcState = StateController.GetKey("Machine", dc.PlacementId)
    local occupied = {}
    if type(dcState) == "table" then
        for _, list in ipairs({ dcState.Inputs, dcState.Outputs }) do
            if type(list) == "table" then
                for _, item in ipairs(list) do
                    if type(item) == "table" and type(item.SlotIndex) == "number" then
                        occupied[item.SlotIndex] = true
                    end
                end
            end
        end
    end
    local freeSlot = nil
    for idx = 1, 6 do
        if not occupied[idx] then
            freeSlot = idx
            break
        end
    end
    if not freeSlot then
        return false
    end
    local pos = getModelPosition(dc.Model)
    if pos and not moveNearPosition(pos, 6) then
        return false
    end
    local chosen = plateables[1]
    pcall(Net.MachineAction.Fire, {
        PlacementId = dc.PlacementId,
        Action = "Interact",
        ItemName = chosen.ItemName,
        StackId = chosen.StackId,
        SlotIndex = freeSlot,
    })
    task.wait(0.25)
    return true
end

local function recoverCashViaBakery()
    if (os.clock() - Runtime.LastRecoverAt) < 5 then
        return
    end
    Runtime.LastRecoverAt = os.clock()
    claimFreeCash()

    stockOnePastryToDisplayCase()

    -- Checkout waiting customers near own CashRegister (within 25 studs)
    local registers = getOwnMachinesByType("CashRegister")
    local regPos = #registers > 0 and getModelPosition(registers[1].Model) or nil
    if regPos then
        for _, child in ipairs(workspace:GetChildren()) do
            if child:IsA("Model") and child.Name:match("^Customer_") then
                local pos = getModelPosition(child)
                if pos and (pos - regPos).Magnitude <= 25 then
                    if moveNearPosition(pos, 8) then
                        pcall(Net.CheckoutCustomer.Fire, { Customer = child })
                        task.wait(0.15)
                    end
                end
            end
        end
    end
    claimFreeCash()
end

local function pickNextRecipe(discoveredCount, flags, totalPastriesNeeded)
    -- If we still need recipes for Gate2 (6 recipes), prioritize undiscovered recipes we can afford & access
    if discoveredCount < REQUIRED_RECIPES then
        local wallet = StateController.Get("Wallet")
        local money = type(wallet) == "table" and (wallet.Money or 0) or 0
        for _, recipe in ipairs(TARGET_RECIPES) do
            if recipe.Tier <= discoveredCount and not Discovery.IsItemDiscovered(recipe.Output, flags) then
                local canAffordAndStocked = true
                local totalCost = 0
                for _, req in ipairs(recipe.Ingredients) do
                    local have = countItemInInventory(req.ItemId)
                    local missing = math.max(0, req.Count - have)
                    if missing > 0 then
                        local slot = getStandSlotInfo(req.StandId, req.ItemId)
                        if not slot or (slot.Stock or 0) < missing then
                            canAffordAndStocked = false
                            break
                        end
                        totalCost += getSlotEffectivePrice(money, slot) * missing
                    end
                end
                if canAffordAndStocked and money >= totalCost then
                    return recipe
                end
            end
        end
        -- Fallback: any unlocked undiscovered recipe even if low cash (caller will recover cash)
        for _, recipe in ipairs(TARGET_RECIPES) do
            if recipe.Tier <= discoveredCount and not Discovery.IsItemDiscovered(recipe.Output, flags) then
                return recipe
            end
        end
    end

    -- Otherwise we just need plateable pastries
    if totalPastriesNeeded > 0 then
        return MASS_PASTRY_RECIPE
    end
    return nil
end

local function executeWinterEventTurnIn()
    local we = StateController.Get("WinterEvent")
    if type(we) ~= "table" then
        return false, "WinterEvent slice unavailable"
    end
    if we.Done then
        return true, "Done"
    end

    -- Step 1: Meet Holly
    if not we.Met then
        local holly = getHollyModel()
        if not holly then
            return false, "Holly NPC not found"
        end
        local pos = getModelPosition(holly)
        if pos and not moveNearPosition(pos, 6) then
            return false, "Character unavailable"
        end
        Runtime.PhaseText = "Meeting Holly"
        Runtime.StatusText = "Starting Giftsplosion quest with Holly..."
        pcall(Net.WinterEventAction.Fire, {
            OpId = nextOpId(),
            Intent = "Meet",
        })
        local metOk = waitForCondition(function()
            local w = StateController.Get("WinterEvent")
            return w and w.Met == true
        end, 4.0, 0.1)
        if not metOk then
            return false, "Holly did not accept Meet yet"
        end
    end

    -- Step 2: Place up to 10 pastries on WinterTable
    we = StateController.Get("WinterEvent")
    local placedCount = #(we.Pastries or {})
    if placedCount < REQUIRED_PASTRIES then
        local tbl = getWinterTableModel()
        if not tbl then
            return false, "WinterTable not found"
        end
        local pos = getModelPosition(tbl)
        if pos and not moveNearPosition(pos, 6) then
            return false, "Character unavailable"
        end

        while placedCount < REQUIRED_PASTRIES and not Runtime.Destroyed and Settings.AutoGiftsplosion do
            local freeSlot = nil
            for slotIdx = 1, REQUIRED_PASTRIES do
                if WinterEventConfig.At(we, slotIdx) == nil then
                    freeSlot = slotIdx
                    break
                end
            end
            if not freeSlot then
                break
            end

            local plateables = getPlateableStacks()
            if #plateables == 0 then
                return false, "Need more baked pastries for WinterTable"
            end

            local chosen = plateables[1]
            Runtime.PhaseText = "Decorating Table"
            Runtime.StatusText = string.format("Placing %s on slot %d/10...", chosen.ItemName, freeSlot)
            pcall(Net.WinterEventAction.Fire, {
                OpId = nextOpId(),
                Intent = "Place",
                StackId = chosen.StackId,
                Slot = freeSlot,
            })

            local placedOk = waitForCondition(function()
                local cur = StateController.Get("WinterEvent")
                return cur and WinterEventConfig.At(cur, freeSlot) ~= nil
            end, 3.5, 0.1)

            if not placedOk then
                return false, "Failed placing pastry on slot " .. tostring(freeSlot)
            end

            we = StateController.Get("WinterEvent")
            placedCount = #(we.Pastries or {})
            task.wait(0.08)
        end
    end

    -- Step 3: Finish with Holly
    we = StateController.Get("WinterEvent")
    if #(we.Pastries or {}) >= REQUIRED_PASTRIES and not we.Done then
        local holly = getHollyModel()
        if holly then
            local pos = getModelPosition(holly)
            if pos and not moveNearPosition(pos, 6) then
                return false, "Character unavailable"
            end
        end
        Runtime.PhaseText = "Claiming Badge"
        Runtime.StatusText = "Wrapping presents with Holly..."
        pcall(Net.WinterEventAction.Fire, {
            OpId = nextOpId(),
            Intent = "Finish",
        })
        local doneOk = waitForCondition(function()
            local cur = StateController.Get("WinterEvent")
            return cur and cur.Done == true
        end, 5.0, 0.15)
        if doneOk then
            checkBadgeOwned(true)
            return true, "Completed"
        end
        return false, "Finish did not complete yet"
    end

    return false, "Waiting for 10 pastries"
end

-- Safe UI Root Resolver (Rule from Roblox_Automation_Scripter.md)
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
    if isUiRootAccessible(CoreGui) then
        return CoreGui
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

-- Native Build a Bakery Theme Tokens
local C = {
    Cream = (Theme and Theme.Palette and Theme.Palette.Cream) or Color3.fromRGB(252, 244, 226),
    Tan = (Theme and Theme.Palette and Theme.Palette.Tan) or Color3.fromRGB(244, 222, 179),
    Card = (Theme and Theme.Colors and Theme.Colors.CardSection) or Color3.fromRGB(248, 241, 226),
    Brown = (Theme and Theme.Palette and Theme.Palette.Brown) or Color3.fromRGB(142, 90, 58),
    Cocoa = (Theme and Theme.Palette and Theme.Palette.Cocoa) or Color3.fromRGB(74, 46, 28),
    Coffee = (Theme and Theme.Palette and Theme.Palette.Coffee) or Color3.fromRGB(138, 103, 78),
    Ink = (Theme and Theme.Palette and Theme.Palette.Ink) or Color3.fromRGB(48, 30, 18),
    White = Color3.fromRGB(255, 255, 255),
    Green = (Theme and Theme.Palette and Theme.Palette.GreenAction) or Color3.fromHex("34B86A"),
    GreenFill = (Theme and Theme.Palette and Theme.Palette.GreenActionFill) or Color3.fromHex("B7E5B2"),
    GreenDeep = (Theme and Theme.Palette and Theme.Palette.GreenDeep) or Color3.fromHex("104435"),
    Gold = (Theme and Theme.Palette and Theme.Palette.GoldAction) or Color3.fromRGB(225, 151, 0),
    GoldFill = (Theme and Theme.Palette and Theme.Palette.GoldActionFill) or Color3.fromRGB(253, 213, 102),
    Red = (Theme and Theme.Palette and Theme.Palette.Red) or Color3.fromRGB(192, 80, 74),
    Track = (Theme and Theme.Palette and Theme.Palette.Groove) or Color3.fromRGB(83, 73, 63),
    TrackStroke = (Theme and Theme.Palette and Theme.Palette.GrooveRim) or Color3.fromRGB(143, 113, 83),
    Muted = (Theme and Theme.Palette and Theme.Palette.ClayMuted) or Color3.fromRGB(168, 152, 138),
}

local function applyFont(label, kind, fallbackEnum)
    local applied = false
    if Theme and Theme.Fonts and Theme.Fonts[kind] then
        applied = pcall(function()
            label.FontFace = Theme.Fonts[kind]
        end)
    end
    if not applied then
        label.Font = fallbackEnum or Enum.Font.GothamBold
    end
end

local function makeCorner(parent, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = radius or UDim.new(0, 10)
    corner.Parent = parent
    return corner
end

local function makeStroke(parent, color, thickness)
    local stroke = Instance.new("UIStroke")
    stroke.Color = color or C.Brown
    stroke.Thickness = thickness or 2
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Parent = parent
    return stroke
end

-- Build Native Bakery UI
local uiRoot = resolveUiRoot()
for _, container in ipairs({ uiRoot, LocalPlayer:FindFirstChild("PlayerGui") }) do
    if typeof(container) == "Instance" then
        pcall(function()
            local old = container:FindFirstChild(GUI_NAME)
            if old then
                old:Destroy()
            end
        end)
    end
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = GUI_NAME
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local okParent = pcall(function()
    ScreenGui.Parent = uiRoot
end)
if not okParent then
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

-- Shadow + Main Panel
local MainWrapper = Instance.new("Frame")
MainWrapper.Name = "MainWrapper"
MainWrapper.AnchorPoint = Vector2.new(0.5, 0.5)
MainWrapper.Position = UDim2.new(0.5, 0, 0.5, 0)
MainWrapper.Size = UDim2.fromOffset(360, 446)
MainWrapper.BackgroundTransparency = 1
MainWrapper.Parent = ScreenGui

local UIScaleObj = Instance.new("UIScale")
UIScaleObj.Parent = MainWrapper

local function updateResponsiveScale()
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    local minDim = math.min(vp.X, vp.Y)
    local scale = math.clamp(minDim / 720, 0.72, 1.05)
    UIScaleObj.Scale = scale
end

local camViewportConn = nil
local function bindCameraViewport()
    if camViewportConn then
        pcall(function()
            camViewportConn:Disconnect()
        end)
        camViewportConn = nil
    end
    updateResponsiveScale()
    local cam = workspace.CurrentCamera
    if cam then
        camViewportConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveScale)
        table.insert(Runtime.Connections, camViewportConn)
    end
end
bindCameraViewport()
table.insert(Runtime.Connections, workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCameraViewport))

local ShadowFrame = Instance.new("Frame")
ShadowFrame.Name = "Shadow"
ShadowFrame.Size = UDim2.new(1, 0, 1, 0)
ShadowFrame.Position = UDim2.new(0, 0, 0, 5)
ShadowFrame.BackgroundColor3 = C.Ink
ShadowFrame.BackgroundTransparency = 0.65
ShadowFrame.BorderSizePixel = 0
ShadowFrame.ZIndex = 1
ShadowFrame.Parent = MainWrapper
makeCorner(ShadowFrame, UDim.new(0, 18))

local Panel = Instance.new("Frame")
Panel.Name = "Panel"
Panel.Size = UDim2.fromScale(1, 1)
Panel.BackgroundColor3 = C.Cream
Panel.BorderSizePixel = 0
Panel.ZIndex = 2
Panel.ClipsDescendants = true
Panel.Parent = MainWrapper
makeCorner(Panel, UDim.new(0, 18))
makeStroke(Panel, C.Brown, 2.5)

-- Header Bar (Draggable)
local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 56)
Header.BackgroundColor3 = C.Tan
Header.BorderSizePixel = 0
Header.ZIndex = 3
Header.Parent = Panel
makeCorner(Header, UDim.new(0, 18))

local HeaderCover = Instance.new("Frame")
HeaderCover.Size = UDim2.new(1, 0, 0, 16)
HeaderCover.Position = UDim2.new(0, 0, 1, -16)
HeaderCover.BackgroundColor3 = C.Tan
HeaderCover.BorderSizePixel = 0
HeaderCover.ZIndex = 3
HeaderCover.Parent = Header

local HeaderDivider = Instance.new("Frame")
HeaderDivider.Size = UDim2.new(1, 0, 0, 2)
HeaderDivider.Position = UDim2.new(0, 0, 1, -2)
HeaderDivider.BackgroundColor3 = C.Brown
HeaderDivider.BorderSizePixel = 0
HeaderDivider.ZIndex = 4
HeaderDivider.Parent = Header

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -96, 0, 24)
TitleLabel.Position = UDim2.new(0, 14, 0, 7)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "Giftsplosion 2026 UGC"
TitleLabel.TextColor3 = C.Cocoa
TitleLabel.TextSize = 21
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.ZIndex = 5
TitleLabel.Parent = Header
applyFont(TitleLabel, "Title", Enum.Font.Cartoon)

local CreditLabel = Instance.new("TextLabel")
CreditLabel.Size = UDim2.new(1, -96, 0, 16)
CreditLabel.Position = UDim2.new(0, 14, 0, 32)
CreditLabel.BackgroundTransparency = 1
CreditLabel.Text = "Build a Bakery • Credit: @FhriiXPloit (YouTube)"
CreditLabel.TextColor3 = C.Coffee
CreditLabel.TextSize = 11
CreditLabel.TextXAlignment = Enum.TextXAlignment.Left
CreditLabel.ZIndex = 5
CreditLabel.Parent = Header
applyFont(CreditLabel, "Body", Enum.Font.GothamMedium)

local function bindButtonFeedback(btn, baseColor)
    local hoverColor = baseColor:Lerp(C.White, 0.14)
    local pressColor = baseColor:Lerp(C.Ink, 0.18)
    local tweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
    table.insert(Runtime.Connections, btn.MouseEnter:Connect(function()
        TweenService:Create(btn, tweenInfo, { BackgroundColor3 = hoverColor }):Play()
    end))
    table.insert(Runtime.Connections, btn.MouseLeave:Connect(function()
        TweenService:Create(btn, tweenInfo, { BackgroundColor3 = baseColor }):Play()
    end))
    table.insert(Runtime.Connections, btn.MouseButton1Down:Connect(function()
        TweenService:Create(btn, tweenInfo, { BackgroundColor3 = pressColor }):Play()
    end))
    table.insert(Runtime.Connections, btn.MouseButton1Up:Connect(function()
        TweenService:Create(btn, tweenInfo, { BackgroundColor3 = hoverColor }):Play()
    end))
end

-- Header Buttons (Minimize + Close)
local MinBtn = Instance.new("TextButton")
MinBtn.Name = "MinimizeBtn"
MinBtn.Size = UDim2.fromOffset(30, 30)
MinBtn.Position = UDim2.new(1, -72, 0.5, -15)
MinBtn.BackgroundColor3 = C.Gold
MinBtn.Text = "-"
MinBtn.TextColor3 = C.White
MinBtn.TextSize = 20
MinBtn.AutoButtonColor = false
MinBtn.ZIndex = 5
MinBtn.Parent = Header
applyFont(MinBtn, "Chip", Enum.Font.FredokaOne)
makeCorner(MinBtn, UDim.new(0, 8))
makeStroke(MinBtn, C.Ink, 2)
bindButtonFeedback(MinBtn, C.Gold)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Name = "CloseBtn"
CloseBtn.Size = UDim2.fromOffset(30, 30)
CloseBtn.Position = UDim2.new(1, -36, 0.5, -15)
CloseBtn.BackgroundColor3 = C.Red
CloseBtn.Text = "X"
CloseBtn.TextColor3 = C.White
CloseBtn.TextSize = 15
CloseBtn.AutoButtonColor = false
CloseBtn.ZIndex = 5
CloseBtn.Parent = Header
applyFont(CloseBtn, "Chip", Enum.Font.FredokaOne)
makeCorner(CloseBtn, UDim.new(0, 8))
makeStroke(CloseBtn, C.Ink, 2)
bindButtonFeedback(CloseBtn, C.Red)

-- Dragging Support
do
    local dragging = false
    local dragStart, startPos
    table.insert(Runtime.Connections, Header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = MainWrapper.Position
        end
    end))
    table.insert(Runtime.Connections, UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            local s = math.max(0.5, UIScaleObj.Scale)
            MainWrapper.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X / s, startPos.Y.Scale, startPos.Y.Offset + delta.Y / s)
        end
    end))
    table.insert(Runtime.Connections, UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
end

-- Content Container
local Content = Instance.new("Frame")
Content.Name = "Content"
Content.Size = UDim2.new(1, -24, 1, -68)
Content.Position = UDim2.new(0, 12, 0, 62)
Content.BackgroundTransparency = 1
Content.ZIndex = 3
Content.Parent = Panel

local ContentList = Instance.new("UIListLayout")
ContentList.Padding = UDim.new(0, 8)
ContentList.SortOrder = Enum.SortOrder.LayoutOrder
ContentList.Parent = Content

-- Reward & Progress Card
local StatusCard = Instance.new("Frame")
StatusCard.Name = "StatusCard"
StatusCard.LayoutOrder = 1
StatusCard.Size = UDim2.new(1, 0, 0, 148)
StatusCard.BackgroundColor3 = C.Card
StatusCard.BorderSizePixel = 0
StatusCard.ZIndex = 3
StatusCard.Parent = Content
makeCorner(StatusCard, UDim.new(0, 12))
makeStroke(StatusCard, C.Brown, 1.5)

local CardPad = Instance.new("UIPadding")
CardPad.PaddingTop = UDim.new(0, 8)
CardPad.PaddingBottom = UDim.new(0, 8)
CardPad.PaddingLeft = UDim.new(0, 10)
CardPad.PaddingRight = UDim.new(0, 10)
CardPad.Parent = StatusCard

local RewardTitle = Instance.new("TextLabel")
RewardTitle.Size = UDim2.new(1, -92, 0, 18)
RewardTitle.BackgroundTransparency = 1
RewardTitle.Text = "Reward: Baked Treats (Avatar)"
RewardTitle.TextColor3 = C.Cocoa
RewardTitle.TextSize = 14
RewardTitle.TextXAlignment = Enum.TextXAlignment.Left
RewardTitle.ZIndex = 4
RewardTitle.Parent = StatusCard
applyFont(RewardTitle, "Tag", Enum.Font.GothamBold)

local BadgePill = Instance.new("TextLabel")
BadgePill.Size = UDim2.fromOffset(88, 20)
BadgePill.Position = UDim2.new(1, -88, 0, -1)
BadgePill.BackgroundColor3 = C.Gold
BadgePill.Text = "IN PROGRESS"
BadgePill.TextColor3 = C.White
BadgePill.TextSize = 10
BadgePill.ZIndex = 4
BadgePill.Parent = StatusCard
applyFont(BadgePill, "Tag", Enum.Font.GothamBold)
makeCorner(BadgePill, UDim.new(1, 0))
makeStroke(BadgePill, C.Ink, 1.5)

local StatusLine = Instance.new("TextLabel")
StatusLine.Size = UDim2.new(1, 0, 0, 18)
StatusLine.Position = UDim2.new(0, 0, 0, 22)
StatusLine.BackgroundTransparency = 1
StatusLine.Text = "Status: Initializing..."
StatusLine.TextColor3 = C.Coffee
StatusLine.TextSize = 12
StatusLine.TextTruncate = Enum.TextTruncate.AtEnd
StatusLine.TextXAlignment = Enum.TextXAlignment.Left
StatusLine.ZIndex = 4
StatusLine.Parent = StatusCard
applyFont(StatusLine, "Body", Enum.Font.GothamMedium)

local StatsLine = Instance.new("TextLabel")
StatsLine.Size = UDim2.new(1, 0, 0, 16)
StatsLine.Position = UDim2.new(0, 0, 0, 42)
StatsLine.BackgroundTransparency = 1
StatsLine.Text = "Cash: $0  |  Bag Pastries: 0  |  Phase: Idle"
StatsLine.TextColor3 = C.Cocoa
StatsLine.TextSize = 12
StatsLine.TextXAlignment = Enum.TextXAlignment.Left
StatsLine.ZIndex = 4
StatsLine.Parent = StatusCard
applyFont(StatsLine, "Body", Enum.Font.GothamMedium)

local function createProgressBar(parent, yPos, titleText, fillColor)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 0, 15)
    lbl.Position = UDim2.new(0, 0, 0, yPos)
    lbl.BackgroundTransparency = 1
    lbl.Text = titleText
    lbl.TextColor3 = C.Cocoa
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 4
    lbl.Parent = parent
    applyFont(lbl, "Body", Enum.Font.GothamBold)

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, 0, 0, 12)
    track.Position = UDim2.new(0, 0, 0, yPos + 17)
    track.BackgroundColor3 = C.Track
    track.BorderSizePixel = 0
    track.ZIndex = 4
    track.Parent = parent
    makeCorner(track, UDim.new(1, 0))
    makeStroke(track, C.TrackStroke, 1.5)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.fromScale(0, 1)
    fill.BackgroundColor3 = fillColor
    fill.BorderSizePixel = 0
    fill.ZIndex = 5
    fill.Parent = track
    makeCorner(fill, UDim.new(1, 0))

    return lbl, fill
end

local RecipesLabel, RecipesFill = createProgressBar(StatusCard, 62, "Recipes Discovered: 0 / 6", C.GoldFill)
local TableLabel, TableFill = createProgressBar(StatusCard, 98, "Winter Table Decorated: 0 / 10", C.Green)

-- Toggles Section
local TogglesFrame = Instance.new("Frame")
TogglesFrame.Name = "TogglesFrame"
TogglesFrame.LayoutOrder = 2
TogglesFrame.Size = UDim2.new(1, 0, 0, 166)
TogglesFrame.BackgroundColor3 = C.Card
TogglesFrame.BorderSizePixel = 0
TogglesFrame.ZIndex = 3
TogglesFrame.Parent = Content
makeCorner(TogglesFrame, UDim.new(0, 12))
makeStroke(TogglesFrame, C.Brown, 1.5)

local TogglesLayout = Instance.new("UIListLayout")
TogglesLayout.Padding = UDim.new(0, 6)
TogglesLayout.SortOrder = Enum.SortOrder.LayoutOrder
TogglesLayout.Parent = TogglesFrame

local TogglesPad = Instance.new("UIPadding")
TogglesPad.PaddingTop = UDim.new(0, 8)
TogglesPad.PaddingBottom = UDim.new(0, 8)
TogglesPad.PaddingLeft = UDim.new(0, 10)
TogglesPad.PaddingRight = UDim.new(0, 10)
TogglesPad.Parent = TogglesFrame

local function createToggleRow(order, text, key)
    local row = Instance.new("Frame")
    row.LayoutOrder = order
    row.Size = UDim2.new(1, 0, 0, 32)
    row.BackgroundColor3 = C.Cream
    row.BorderSizePixel = 0
    row.ZIndex = 4
    row.Parent = TogglesFrame
    makeCorner(row, UDim.new(0, 8))
    makeStroke(row, C.Brown, 1.2)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -64, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = C.Cocoa
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 5
    lbl.Parent = row
    applyFont(lbl, "Body", Enum.Font.GothamBold)

    local pill = Instance.new("TextButton")
    pill.Size = UDim2.fromOffset(48, 22)
    pill.Position = UDim2.new(1, -56, 0.5, -11)
    pill.Text = ""
    pill.AutoButtonColor = false
    pill.ZIndex = 5
    pill.Parent = row
    makeCorner(pill, UDim.new(1, 0))
    makeStroke(pill, C.Ink, 1.5)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(16, 16)
    knob.BackgroundColor3 = C.White
    knob.BorderSizePixel = 0
    knob.ZIndex = 6
    knob.Parent = pill
    makeCorner(knob, UDim.new(1, 0))
    makeStroke(knob, C.Ink, 1.2)

    local function syncVisual(instant)
        local active = Settings[key] == true
        local targetColor = active and C.Green or C.Muted
        local targetPos = active and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
        if instant then
            pill.BackgroundColor3 = targetColor
            knob.Position = targetPos
        else
            TweenService:Create(pill, TweenInfo.new(0.14, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
                BackgroundColor3 = targetColor,
            }):Play()
            TweenService:Create(knob, TweenInfo.new(0.14, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
                Position = targetPos,
            }):Play()
        end
    end

    syncVisual(true)
    table.insert(Runtime.Connections, pill.MouseButton1Click:Connect(function()
        Settings[key] = not Settings[key]
        saveSettings()
        syncVisual(false)
    end))
end

createToggleRow(1, "Auto Giftsplosion UGC", "AutoGiftsplosion")
createToggleRow(2, "Auto Claim Cash Rewards", "AutoClaimCash")
createToggleRow(3, "Auto Unbox Starter Machines", "AutoUnbox")
createToggleRow(4, "Anti-AFK Protection", "AntiAfk")

-- Action Buttons Row
local ActionsRow = Instance.new("Frame")
ActionsRow.Name = "ActionsRow"
ActionsRow.LayoutOrder = 3
ActionsRow.Size = UDim2.new(1, 0, 0, 38)
ActionsRow.BackgroundTransparency = 1
ActionsRow.ZIndex = 3
ActionsRow.Parent = Content

local ActionsLayout = Instance.new("UIListLayout")
ActionsLayout.FillDirection = Enum.FillDirection.Horizontal
ActionsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
ActionsLayout.Padding = UDim.new(0, 8)
ActionsLayout.SortOrder = Enum.SortOrder.LayoutOrder
ActionsLayout.Parent = ActionsRow

local function createActionButton(order, text, bgColor, onClick)
    local btn = Instance.new("TextButton")
    btn.LayoutOrder = order
    btn.Size = UDim2.new(0.333, -6, 1, 0)
    btn.BackgroundColor3 = bgColor
    btn.Text = text
    btn.TextColor3 = C.White
    btn.TextSize = 12
    btn.AutoButtonColor = false
    btn.ZIndex = 4
    btn.Parent = ActionsRow
    applyFont(btn, "Chip", Enum.Font.FredokaOne)
    makeCorner(btn, UDim.new(0, 10))
    makeStroke(btn, C.Ink, 2)
    bindButtonFeedback(btn, bgColor)

    table.insert(Runtime.Connections, btn.MouseButton1Click:Connect(function()
        task.spawn(onClick)
    end))
    return btn
end

createActionButton(1, "TP Holly", C.Green, function()
    local holly = getHollyModel()
    local pos = getModelPosition(holly)
    if pos then
        moveNearPosition(pos, 4)
    end
end)

createActionButton(2, "TP Bakery", C.Gold, function()
    local ovens = getOwnMachinesByType("Oven")
    if #ovens > 0 then
        local pos = getModelPosition(ovens[1].Model)
        if pos then
            moveNearPosition(pos, 4)
        end
    end
end)

createActionButton(3, "Recover", C.Brown, function()
    Runtime.StuckReason = ""
    Runtime.LastRecoverAt = 0
    recoverCashViaBakery()
end)

-- Minimize Toggle Logic
local function applyMinimizedState()
    if Settings.Minimized then
        Content.Visible = false
        MainWrapper.Size = UDim2.fromOffset(360, 56)
        MinBtn.Text = "+"
    else
        MainWrapper.Size = UDim2.fromOffset(360, 446)
        Content.Visible = true
        MinBtn.Text = "-"
    end
end
applyMinimizedState()

table.insert(Runtime.Connections, MinBtn.MouseButton1Click:Connect(function()
    Settings.Minimized = not Settings.Minimized
    saveSettings()
    applyMinimizedState()
end))

-- Cleanup Handler
local function cleanupAll()
    if Runtime.Destroyed then
        return
    end
    Runtime.Destroyed = true
    for _, conn in ipairs(Runtime.Connections) do
        pcall(function()
            conn:Disconnect()
        end)
    end
    table.clear(Runtime.Connections)
    pcall(function()
        ScreenGui:Destroy()
    end)
    if _G[SCRIPT_ID] == cleanupAll then
        _G[SCRIPT_ID] = nil
    end
end

_G[SCRIPT_ID] = cleanupAll

table.insert(Runtime.Connections, CloseBtn.MouseButton1Click:Connect(cleanupAll))

-- Anti-AFK
table.insert(Runtime.Connections, LocalPlayer.Idled:Connect(function()
    if Settings.AntiAfk and not Runtime.Destroyed then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end))

-- UI Refresh Loop
task.spawn(function()
    while not Runtime.Destroyed do
        local hydrated = StateController.IsHydrated()
        if hydrated then
            local wallet = StateController.Get("Wallet")
            local we = StateController.Get("WinterEvent")
            local recipes = getDiscoveredRecipeCount()
            local _, bagPastries = getPlateableStacks()
            local tableCount = type(we) == "table" and #(we.Pastries or {}) or 0

            Runtime.RecipesCount = recipes
            Runtime.TableCount = tableCount
            Runtime.BagPastryCount = bagPastries
            Runtime.CashAmount = type(wallet) == "table" and (wallet.Money or 0) or 0

            local isDone = (type(we) == "table" and we.Done == true) or Runtime.BadgeOwned
            if isDone then
                BadgePill.BackgroundColor3 = C.Green
                BadgePill.Text = Runtime.BadgeOwned and "BADGE OWNED" or "QUEST DONE"
            elseif Settings.AutoGiftsplosion then
                BadgePill.BackgroundColor3 = C.Gold
                BadgePill.Text = "RUNNING"
            else
                BadgePill.BackgroundColor3 = C.Muted
                BadgePill.Text = "PAUSED"
            end

            StatusLine.Text = "Status: " .. Runtime.StatusText
            StatsLine.Text = string.format("Cash: $%d  |  Bag Pastries: %d  |  %s", Runtime.CashAmount, bagPastries, Runtime.PhaseText)
            RecipesLabel.Text = string.format("Recipes Discovered: %d / %d", math.min(recipes, REQUIRED_RECIPES), REQUIRED_RECIPES)
            RecipesFill.Size = UDim2.fromScale(math.clamp(recipes / REQUIRED_RECIPES, 0, 1), 1)
            TableLabel.Text = string.format("Winter Table Decorated: %d / %d", math.min(tableCount, REQUIRED_PASTRIES), REQUIRED_PASTRIES)
            TableFill.Size = UDim2.fromScale(math.clamp(tableCount / REQUIRED_PASTRIES, 0, 1), 1)
        else
            StatusLine.Text = "Status: Waiting for game state hydration..."
        end
        task.wait(0.25)
    end
end)

-- Main Automation Loop
task.spawn(function()
    while not Runtime.Destroyed do
        if not StateController.IsHydrated() then
            Runtime.PhaseText = "Loading"
            Runtime.StatusText = "Waiting for StateController hydration..."
            task.wait(0.5)
            continue
        end

        if not Settings.AutoGiftsplosion then
            Runtime.PhaseText = "Paused"
            Runtime.StatusText = "Paused by user toggle."
            task.wait(0.5)
            continue
        end

        local okStep, errStep = pcall(function()
            local we = StateController.Get("WinterEvent")

            if Runtime.BadgeOwned or (type(we) == "table" and we.Done == true) then
                if not Runtime.BadgeOwned then
                    checkBadgeOwned(false)
                end
                Runtime.PhaseText = "Completed"
                Runtime.StatusText = Runtime.BadgeOwned
                    and "Giftsplosion Quest complete! Baked Treats unlocked."
                    or "Quest finished! Verifying badge award..."
                task.wait(2.0)
                return
            end

            checkBadgeOwned(false)
            advanceEarlyOnboarding()
            claimFreeCash()
            unboxStarterMachines()

            local flags = getDiscoveryFlags()
            local discovered = Discovery.CountRecipesDiscovered(flags)
            local _, bagPastries = getPlateableStacks()
            local tablePlaced = type(we) == "table" and #(we.Pastries or {}) or 0
            local totalPastries = bagPastries + tablePlaced

            -- Turn in as soon as we have 6+ recipes AND 10+ total pastries (or table already full)
            if tablePlaced >= REQUIRED_PASTRIES or (discovered >= REQUIRED_RECIPES and totalPastries >= REQUIRED_PASTRIES) then
                local done, msg = executeWinterEventTurnIn()
                if not done then
                    Runtime.StatusText = msg or "Turn-in retrying..."
                end
                task.wait(0.5)
                return
            end

            -- Pick next recipe to discover or mass-bake
            local pastriesNeeded = math.max(0, REQUIRED_PASTRIES - totalPastries)
            local targetRecipe = pickNextRecipe(discovered, flags, pastriesNeeded)
            if not targetRecipe then
                task.wait(0.5)
                return
            end

            local mixers = getOwnMachinesByType("Mixer")
            local ovens = getOwnMachinesByType("Oven")
            if #mixers == 0 or #ovens == 0 then
                Runtime.PhaseText = "Waiting"
                Runtime.StatusText = "Waiting for Mixer and Oven on plot..."
                task.wait(1.0)
                return
            end

            local mixer = mixers[1]
            local oven = ovens[1]

            -- Always collect ready outputs first
            collectMachineIfReady(oven)
            collectMachineIfReady(mixer)

            -- If we don't have the dough yet, make it in the Mixer
            if countItemInInventory(targetRecipe.Dough) < 1 then
                local okIng, ingReason, isOutOfStock = ensureIngredientsForRecipe(targetRecipe)
                if not okIng then
                    if isOutOfStock then
                        Runtime.PhaseText = "Restocking"
                        Runtime.StatusText = ingReason or "Waiting for stand restock..."
                        task.wait(1.5)
                    else
                        Runtime.PhaseText = "Recovering"
                        Runtime.StatusText = (ingReason or "Low cash") .. " — checking cash/customers..."
                        recoverCashViaBakery()
                        task.wait(1.2)
                    end
                    return
                end

                local okMix, mixReason = runMixCycle(mixer, targetRecipe)
                if not okMix then
                    Runtime.PhaseText = "Retry Mix"
                    Runtime.StatusText = mixReason or "Mix failed, retrying..."
                    task.wait(0.8)
                    return
                end
            end

            -- Bake in Oven
            local okBake, bakeReason = runBakeCycle(oven, targetRecipe)
            if not okBake then
                Runtime.PhaseText = "Retry Bake"
                Runtime.StatusText = bakeReason or "Bake failed, retrying..."
                task.wait(0.8)
                return
            end

            claimFreeCash()
        end)

        if not okStep then
            Runtime.PhaseText = "Error"
            Runtime.StatusText = "Error: " .. tostring(errStep)
            task.wait(1.5)
        else
            task.wait(0.2)
        end
    end
end)
