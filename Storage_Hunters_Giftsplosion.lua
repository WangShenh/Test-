--[[
    Storage Hunters: Open World — Giftsplosion 2026 Free UGC Automation
    Qualifying Reward: Giftsplosion Badge (349238953800913) -> Free UGC Avatar Reward
    Author / Credit: @FhriiXPloit on YouTube
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BadgeService = game:GetService("BadgeService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local okCoreGui, CoreGui = pcall(game.GetService, game, "CoreGui")
if not okCoreGui then
    CoreGui = nil
end

local okVirtualUser, VirtualUser = pcall(game.GetService, game, "VirtualUser")
if not okVirtualUser then
    VirtualUser = nil
end

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
    LocalPlayer = Players.LocalPlayer
end

local TARGET_PLACE_ID = 98800969324557
local TARGET_GAME_ID = 10261267004
local GIFTSPLOSION_BADGE_ID = 349238953800913
local GUI_NAME = "SH_GiftsplosionAutomationUI"
local SETTINGS_FILE = "SH_Giftsplosion_Settings.json"
local SCRIPT_KEY = "SH_GiftsplosionUGC_2026"

if game.PlaceId ~= TARGET_PLACE_ID and game.GameId ~= TARGET_GAME_ID then
    warn(string.format("[SH-Giftsplosion] Wrong game (PlaceId=%d, GameId=%d). Expected Storage Hunters: Open World.", game.PlaceId, game.GameId))
    return
end

-- Clean up previous instance on hot-reload
if type(_G[SCRIPT_KEY .. "_Cleanup"]) == "function" then
    pcall(_G[SCRIPT_KEY .. "_Cleanup"])
end

-- ============================================================================
-- Configuration & Persistent Settings
-- ============================================================================
local DEFAULT_SETTINGS = {
    AutoGiftsplosion = false,
    AutoTutorial = true,
    AutoBid = true,
    AutoSellInTutorial = true,
    AutoDismissPopups = true,
    BidInterval = 0.42,
    ActionCooldown = 0.35,
    WindowMinimized = false,
}

local Settings = {}
for k, v in pairs(DEFAULT_SETTINGS) do
    Settings[k] = v
end

local function sanitizeSettings(raw)
    if type(raw) ~= "table" then
        return
    end
    if type(raw.AutoGiftsplosion) == "boolean" then Settings.AutoGiftsplosion = raw.AutoGiftsplosion end
    if type(raw.AutoTutorial) == "boolean" then Settings.AutoTutorial = raw.AutoTutorial end
    if type(raw.AutoBid) == "boolean" then Settings.AutoBid = raw.AutoBid end
    if type(raw.AutoSellInTutorial) == "boolean" then Settings.AutoSellInTutorial = raw.AutoSellInTutorial end
    if type(raw.AutoDismissPopups) == "boolean" then Settings.AutoDismissPopups = raw.AutoDismissPopups end
    if type(raw.WindowMinimized) == "boolean" then Settings.WindowMinimized = raw.WindowMinimized end
    if type(raw.BidInterval) == "number" then
        Settings.BidInterval = math.clamp(raw.BidInterval, 0.2, 2.0)
    end
    if type(raw.ActionCooldown) == "number" then
        Settings.ActionCooldown = math.clamp(raw.ActionCooldown, 0.15, 2.0)
    end
end

local function loadSettings()
    if type(isfile) == "function" and type(readfile) == "function" then
        local okExists, exists = pcall(isfile, SETTINGS_FILE)
        if okExists and exists then
            local okRead, content = pcall(readfile, SETTINGS_FILE)
            if okRead and type(content) == "string" and content ~= "" then
                local okDecode, decoded = pcall(HttpService.JSONDecode, HttpService, content)
                if okDecode then
                    sanitizeSettings(decoded)
                end
            end
        end
    end
end

local function saveSettings()
    if type(writefile) == "function" then
        local okEncode, encoded = pcall(HttpService.JSONEncode, HttpService, Settings)
        if okEncode and type(encoded) == "string" then
            pcall(writefile, SETTINGS_FILE, encoded)
        end
    end
end

loadSettings()

-- ============================================================================
-- Game Modules & Remotes (Verified Paths)
-- ============================================================================
local Modules = ReplicatedStorage:WaitForChild("Modules", 15)
local Events = ReplicatedStorage:WaitForChild("Events", 15)

local WinterHolidayConfig = nil
pcall(function()
    if Modules then
        WinterHolidayConfig = require(Modules:WaitForChild("WinterHolidayConfig", 10))
    end
end)

local UIConfig = nil
pcall(function()
    if Modules then
        UIConfig = require(Modules:WaitForChild("UIConfig", 10))
    end
end)

local UIController = nil
pcall(function()
    if Modules then
        UIController = require(Modules:WaitForChild("UIController", 10))
    end
end)

local GIFTS = (WinterHolidayConfig and WinterHolidayConfig.Gifts) or {
    { Owner = "Lethal682", Name = "Antlers", ItemId = "1940" },
    { Owner = "Peaspod", Name = "Domino Crown", ItemId = "1941" },
    { Owner = "SirEddie1234", Name = "Work ID", ItemId = "1942" },
    { Owner = "Gede1984", Name = "Fedora", ItemId = "1943" },
    { Owner = "loveliestgoat", Name = "Opal King of the Night", ItemId = "1944" },
    { Owner = "rahhhdgdg", Name = "Black Cat Backpack", ItemId = "1964" },
    { Owner = "MrMelagi", Name = "Pug in Backpack", ItemId = "1952" },
}
local TOTAL_GIFTS = #GIFTS

local function getRemote(folderName, remoteName)
    if not Events then return nil end
    if folderName then
        local folder = Events:FindFirstChild(folderName)
        if folder then
            return folder:FindFirstChild(remoteName)
        end
        return nil
    end
    return Events:FindFirstChild(remoteName)
end

-- ============================================================================
-- Lifecycle, Connections & Logging
-- ============================================================================
local State = {
    Running = true,
    WorkerActive = false,
    SessionGen = 0,
    Stage = "Idle",
    StatusText = "Ready — Enable Auto Giftsplosion to start",
    LastProgressAt = os.clock(),
    CurrentAuctionPrice = 0,
    CurrentWinningBidder = nil,
    CurrentGarageModel = nil,
    BiddingUIActive = false,
    InAuctionZone = true,
    HasBadge = false,
    LastBadgeCheckAt = 0,
    IntroSent = false,
    GarageRotationIndex = 0,
    FailedGarages = {},
    RespondedOffers = {},
    LastDialogQuestName = nil,
    LastVehicleSpawnAt = 0,
    Winter = {
        StateLoaded = false,
        Open = false,
        Count = 0,
        Complete = false,
        Badge = false,
        BadgeId = GIFTSPLOSION_BADGE_ID,
        OpeningSeen = false,
        Hunt = false,
        Vehicle = false,
        Wrap = false,
        Workshop = nil,
        Elf = nil,
        Entrance = nil,
        Pads = {},
    },
    Logs = {},
}

local Connections = {}
local ScreenGuiRef = nil

local function trackConn(conn)
    if conn then
        table.insert(Connections, conn)
    end
    return conn
end

local UIUpdaters = {}

local function addLog(msg, level)
    local prefix = level == "ERR" and "[ERR]" or (level == "OK" and "[OK]" or "[INFO]")
    local timestamp = os.date("%H:%M:%S")
    local line = string.format("%s %s %s", timestamp, prefix, tostring(msg))
    table.insert(State.Logs, 1, line)
    if #State.Logs > 25 then
        table.remove(State.Logs)
    end
    print("[SH-Giftsplosion] " .. line)
    if UIUpdaters.RefreshLogs then
        task.defer(UIUpdaters.RefreshLogs)
    end
end

local function setStatus(stage, text)
    State.Stage = stage
    State.StatusText = text
    if UIUpdaters.RefreshStatus then
        task.defer(UIUpdaters.RefreshStatus)
    end
end

local function markProgress()
    State.LastProgressAt = os.clock()
end

-- ============================================================================
-- Safe Utility Helpers (No Blocking Calls, Safe Spatial/Network Handling)
-- ============================================================================
local function invokeWithTimeout(rf, timeoutSec, ...)
    if not (rf and rf:IsA("RemoteFunction")) then
        return false, "Missing RemoteFunction"
    end
    local args = table.pack(...)
    local done = false
    local okCall = false
    local resultVal = nil

    task.spawn(function()
        okCall, resultVal = pcall(function()
            return rf:InvokeServer(table.unpack(args, 1, args.n))
        end)
        done = true
    end)

    local deadline = os.clock() + (timeoutSec or 5)
    while not done and os.clock() < deadline and State.Running do
        task.wait(0.05)
    end

    if not done then
        return false, "InvokeServer timeout"
    end
    return okCall, resultVal
end

local function parseVec3String(val)
    if typeof(val) == "Vector3" then
        return val
    end
    if typeof(val) == "CFrame" then
        return val.Position
    end
    if type(val) == "string" then
        local nums = {}
        for m in string.gmatch(val, "[-%d%.eE%+]+") do
            local n = tonumber(m)
            if n then
                table.insert(nums, n)
            end
        end
        if #nums >= 3 then
            return Vector3.new(nums[1], nums[2], nums[3])
        end
    end
    return nil
end

local function getCharacterParts()
    local char = LocalPlayer.Character
    if not char or not char.Parent then
        return nil, nil, nil
    end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    return char, hrp, hum
end

local function waitForCharacter(timeoutSec)
    local deadline = os.clock() + (timeoutSec or 10)
    while os.clock() < deadline and State.Running do
        local char, hrp, hum = getCharacterParts()
        if char and hrp and hum and hum.Health > 0 then
            return char, hrp, hum
        end
        task.wait(0.15)
    end
    return nil, nil, nil
end

local function unseatPlayer()
    local _, _, hum = getCharacterParts()
    if hum and hum.SeatPart then
        hum.Sit = false
        task.wait(0.15)
        if hum.SeatPart then
            hum.Jump = true
            task.wait(0.2)
        end
    end
end

local function zeroAssemblyVelocity(modelOrPart)
    if not modelOrPart then return end
    if modelOrPart:IsA("BasePart") then
        pcall(function()
            modelOrPart.AssemblyLinearVelocity = Vector3.zero
            modelOrPart.AssemblyAngularVelocity = Vector3.zero
        end)
    elseif modelOrPart:IsA("Model") then
        for _, d in ipairs(modelOrPart:GetDescendants()) do
            if d:IsA("BasePart") then
                pcall(function()
                    d.AssemblyLinearVelocity = Vector3.zero
                    d.AssemblyAngularVelocity = Vector3.zero
                end)
            end
        end
    end
end

local function moveToPosition(targetPos, keepSeated)
    if typeof(targetPos) ~= "Vector3" then
        return false
    end
    local char, hrp, hum = waitForCharacter(8)
    if not char or not hrp or not hum then
        return false
    end
    if not keepSeated and hum.SeatPart then
        unseatPlayer()
    end
    zeroAssemblyVelocity(char)
    local destCFrame = CFrame.new(targetPos)
    pcall(function()
        char:PivotTo(destCFrame)
    end)
    zeroAssemblyVelocity(char)
    task.wait(0.15)
    if not hrp or not hrp.Parent then
        return false
    end
    return (hrp.Position - targetPos).Magnitude < 16
end

local function getPromptWorldPosition(prompt)
    if not prompt or not prompt.Parent then
        return nil
    end
    local p = prompt.Parent
    if p:IsA("Attachment") then
        return p.WorldPosition
    elseif p:IsA("BasePart") then
        return p.Position
    elseif p:IsA("Model") then
        return p:GetPivot().Position
    end
    local partAncestor = prompt:FindFirstAncestorWhichIsA("BasePart")
    if partAncestor then
        return partAncestor.Position
    end
    return nil
end

local function triggerPrompt(prompt)
    if not prompt or not prompt.Parent or not prompt.Enabled then
        return false
    end
    local pos = getPromptWorldPosition(prompt)
    if pos then
        local _, hrp = getCharacterParts()
        if not hrp or (hrp.Position - pos).Magnitude > (prompt.MaxActivationDistance or 8) * 0.85 then
            moveToPosition(pos + Vector3.new(0, 2.5, 0))
            task.wait(0.2)
        end
    end
    if not prompt.Parent or not prompt.Enabled then
        return false
    end
    if type(fireproximityprompt) == "function" then
        local ok = pcall(fireproximityprompt, prompt, 1)
        if ok then
            return true
        end
    end
    local okHold = pcall(function()
        prompt:InputHoldBegin()
        task.wait(math.max(0.08, (prompt.HoldDuration or 0) + 0.12))
        prompt:InputHoldEnd()
    end)
    return okHold
end

local function safeClickButton(btn)
    if not btn or not btn.Parent or not btn:IsA("GuiButton") then
        return false
    end
    if type(firesignal) == "function" then
        pcall(firesignal, btn.Activated)
        pcall(firesignal, btn.MouseButton1Click)
        return true
    end
    return false
end

-- ============================================================================
-- Authoritative WinterHoliday & Badge Sync
-- ============================================================================
local function syncWinterTable(tbl)
    if type(tbl) ~= "table" then return end
    local wasLoaded = State.Winter.StateLoaded
    local prevOpen = State.Winter.Open
    local prevCount = State.Winter.Count
    local prevComplete = State.Winter.Complete
    local prevBadge = State.Winter.Badge

    State.Winter.StateLoaded = true
    if tbl.Open ~= nil then State.Winter.Open = tbl.Open == true end
    if type(tbl.Count) == "number" then State.Winter.Count = tbl.Count end
    if tbl.Complete ~= nil then State.Winter.Complete = tbl.Complete == true end
    if tbl.Badge ~= nil then State.Winter.Badge = tbl.Badge == true end
    if type(tbl.BadgeId) == "number" and tbl.BadgeId > 0 then State.Winter.BadgeId = tbl.BadgeId end
    if tbl.OpeningSeen ~= nil then State.Winter.OpeningSeen = tbl.OpeningSeen == true end
    if tbl.Hunt ~= nil then State.Winter.Hunt = tbl.Hunt == true end
    if tbl.Vehicle ~= nil then State.Winter.Vehicle = tbl.Vehicle == true end
    if tbl.Wrap ~= nil then State.Winter.Wrap = tbl.Wrap == true end
    if tbl.Workshop ~= nil then State.Winter.Workshop = parseVec3String(tbl.Workshop) end
    if tbl.Elf ~= nil then State.Winter.Elf = parseVec3String(tbl.Elf) end
    if tbl.Entrance ~= nil then State.Winter.Entrance = parseVec3String(tbl.Entrance) end
    if type(tbl.Pads) == "table" then
        local pads = {}
        for _, p in ipairs(tbl.Pads) do
            local v = parseVec3String(p)
            if v then
                table.insert(pads, v)
            end
        end
        State.Winter.Pads = pads
    end

    local changed = (not wasLoaded)
        or State.Winter.Open ~= prevOpen
        or State.Winter.Count ~= prevCount
        or State.Winter.Complete ~= prevComplete
        or State.Winter.Badge ~= prevBadge

    if changed then
        markProgress()
        if wasLoaded and State.Winter.Count > prevCount then
            addLog(string.format("Gift recovered! Progress: %d/%d", State.Winter.Count, TOTAL_GIFTS), "OK")
        end
        if wasLoaded and State.Winter.Complete and not prevComplete then
            addLog("All 7 gifts delivered to Jingle!", "OK")
        end
        if State.Winter.Badge and not prevBadge then
            State.HasBadge = true
            addLog("Giftsplosion Badge confirmed by server!", "OK")
        end
        if UIUpdaters.RefreshProgress then
            task.defer(UIUpdaters.RefreshProgress)
        end
    end
end

local function bootstrapWinterStateFromConnections()
    local whRemote = getRemote(nil, "WinterHoliday")
    if whRemote and type(getconnections) == "function" and type(debug) == "table" and type(debug.getupvalues) == "function" then
        for _, conn in ipairs(getconnections(whRemote.OnClientEvent)) do
            if conn.Function then
                local ok, ups = pcall(debug.getupvalues, conn.Function)
                if ok and type(ups) == "table" then
                    for _, uv in pairs(ups) do
                        if type(uv) == "table" and uv.Open ~= nil and uv.Count ~= nil then
                            syncWinterTable(uv)
                            return
                        end
                    end
                end
            end
        end
    end
end

local function refreshBadgeOwnership(force)
    local now = os.clock()
    if not force and (now - State.LastBadgeCheckAt) < 12 then
        return State.HasBadge
    end
    State.LastBadgeCheckAt = now
    local badgeId = State.Winter.BadgeId or GIFTSPLOSION_BADGE_ID
    local ok, owned = pcall(function()
        return BadgeService:UserHasBadgeAsync(LocalPlayer.UserId, badgeId)
    end)
    if ok and type(owned) == "boolean" then
        State.HasBadge = owned
        if UIUpdaters.RefreshProgress then
            task.defer(UIUpdaters.RefreshProgress)
        end
    end
    return State.HasBadge
end

local function requestWinterState()
    local whRemote = getRemote(nil, "WinterHoliday")
    if whRemote and whRemote:IsA("RemoteEvent") then
        pcall(whRemote.FireServer, whRemote, "State")
    end
end

-- Hook live game remotes & anti-AFK
do
    local whRemote = getRemote(nil, "WinterHoliday")
    if whRemote and whRemote:IsA("RemoteEvent") then
        trackConn(whRemote.OnClientEvent:Connect(function(payload)
            if type(payload) == "table" then
                syncWinterTable(payload)
            end
        end))
    end

    local startQuestDialog = getRemote("UI", "StartQuestDialog")
    if startQuestDialog and startQuestDialog:IsA("RemoteEvent") then
        trackConn(startQuestDialog.OnClientEvent:Connect(function(payload)
            if type(payload) == "table" and type(payload.QuestName) == "string" then
                State.LastDialogQuestName = payload.QuestName
            end
        end))
    end

    local updateBidRemote = getRemote("Auction", "UpdateCurrentWinningBid")
    if updateBidRemote and updateBidRemote:IsA("RemoteEvent") then
        trackConn(updateBidRemote.OnClientEvent:Connect(function(price, winnerName, _, _, garageModel)
            if type(price) == "number" then
                State.CurrentAuctionPrice = price
            end
            State.CurrentWinningBidder = winnerName
            if typeof(garageModel) == "Instance" then
                State.CurrentGarageModel = garageModel
            end
        end))
    end

    local toggleBiddingRemote = getRemote("Auction", "ToggleBiddingUI")
    if toggleBiddingRemote and toggleBiddingRemote:IsA("RemoteEvent") then
        trackConn(toggleBiddingRemote.OnClientEvent:Connect(function(isOpen)
            State.BiddingUIActive = (isOpen == true)
            if isOpen then
                State.CurrentWinningBidder = nil
                State.InAuctionZone = true
            else
                State.CurrentWinningBidder = nil
                State.CurrentGarageModel = nil
            end
        end))
    end

    local toggleZoneRemote = getRemote("Auction", "ToggleAuctionArea")
    if toggleZoneRemote and toggleZoneRemote:IsA("RemoteEvent") then
        trackConn(toggleZoneRemote.OnClientEvent:Connect(function(inZone, garageModel)
            State.InAuctionZone = (inZone == true)
            if typeof(garageModel) == "Instance" then
                State.CurrentGarageModel = garageModel
            end
        end))
    end

    local showOfferRemote = getRemote("NPCShopper", "ShowOffer")
    if showOfferRemote and showOfferRemote:IsA("RemoteEvent") then
        trackConn(showOfferRemote.OnClientEvent:Connect(function(offerId, _npcModel, _itemName, offerPrice)
            if not Settings.AutoSellInTutorial or not State.WorkerActive then
                return
            end
            if LocalPlayer:GetAttribute("Tutorial") ~= true and LocalPlayer:GetAttribute("TutorialStage") == nil then
                return
            end
            if State.RespondedOffers[offerId] then
                return
            end
            State.RespondedOffers[offerId] = true
            task.spawn(function()
                task.wait(0.45)
                if not State.Running then return end
                local respondRemote = getRemote("NPCShopper", "RespondOffer")
                if respondRemote and respondRemote:IsA("RemoteEvent") then
                    addLog(string.format("Accepting tutorial NPC offer ($%s)", tostring(offerPrice or "?")), "OK")
                    pcall(respondRemote.FireServer, respondRemote, offerId, true)
                    markProgress()
                end
            end)
        end))
    end

    if LocalPlayer:GetAttribute("DataLoaded") ~= true then
        trackConn(LocalPlayer:GetAttributeChangedSignal("DataLoaded"):Connect(function()
            if State.Running and LocalPlayer:GetAttribute("DataLoaded") == true then
                bootstrapWinterStateFromConnections()
                requestWinterState()
            end
        end))
    end

    if VirtualUser then
        trackConn(LocalPlayer.Idled:Connect(function()
            if State.Running then
                pcall(function()
                    VirtualUser:CaptureController()
                    VirtualUser:ClickButton2(Vector2.zero)
                end)
            end
        end))
    end

    bootstrapWinterStateFromConnections()
    requestWinterState()
    task.spawn(function()
        refreshBadgeOwnership(true)
    end)
end

-- ============================================================================
-- Popup & Modal Supervisor (Prevents Control/Camera/UI Deadlocks)
-- ============================================================================
local function handleBlockingPopups()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if not pg then return end

    -- Accept any active NPCShopperOffer_ GUI during tutorial (deduplicated)
    if Settings.AutoSellInTutorial and (LocalPlayer:GetAttribute("Tutorial") == true or LocalPlayer:GetAttribute("TutorialStage") ~= nil) then
        for _, child in ipairs(pg:GetChildren()) do
            if child:IsA("BillboardGui") and string.sub(child.Name, 1, 16) == "NPCShopperOffer_" then
                local offerId = string.sub(child.Name, 17)
                if not State.RespondedOffers[offerId] then
                    local acceptBtn = child:FindFirstChild("Accept", true)
                    if acceptBtn and acceptBtn:IsA("GuiButton") then
                        State.RespondedOffers[offerId] = true
                        safeClickButton(acceptBtn)
                    end
                end
            end
        end
    end

    -- Auto-dismiss QuestRewardPopup / modal overlays when automated (verified panel name: QuestRewardPopupPanel)
    if Settings.AutoDismissPopups then
        if UIController then
            local okOpen, isOpen = pcall(UIController.IsOpen, UIController, "QuestRewardPopup")
            if okOpen and isOpen then
                pcall(UIController.Close, UIController, "QuestRewardPopup")
            end
        end
        local uic = pg:FindFirstChild("UIControllerGui")
        if uic then
            local qrPopup = uic:FindFirstChild("QuestRewardPopupPanel") or uic:FindFirstChild("QuestRewardPopup")
            if qrPopup and qrPopup:IsA("GuiObject") and qrPopup.Visible then
                local closeBtn = qrPopup:FindFirstChild("CloseButton", true)
                    or qrPopup:FindFirstChild("ConfirmButton", true)
                    or qrPopup:FindFirstChild("OkButton", true)
                if closeBtn and closeBtn:IsA("GuiButton") and closeBtn.Visible then
                    safeClickButton(closeBtn)
                end
            end
        end
    end
end

-- ============================================================================
-- Auction Runner (Shared by Tutorial & Admin Storage Units)
-- ============================================================================
local function findActiveGarageAuctionZone()
    if State.CurrentGarageModel and State.CurrentGarageModel.Parent then
        local zone = State.CurrentGarageModel:FindFirstChild("AuctionZone")
        if zone and zone:IsA("BasePart") then
            return zone
        end
    end
    return nil
end

local function isBiddingReady(elapsedSec)
    if State.BiddingUIActive then
        return true
    end
    if UIController then
        local ok, open = pcall(UIController.IsOpen, UIController, "AuctionBidding")
        if ok and open then
            return true
        end
    end
    return elapsedSec >= 3.5
end

local function participateInAuction(mySessionGen, maxSeconds)
    local bidRemote = getRemote("Auction", "Bid")
    if not bidRemote or not bidRemote:IsA("RemoteEvent") then
        addLog("Auction.Bid remote not found", "ERR")
        return false
    end

    local startTime = os.clock()
    local lastBidAt = 0
    local didBid = false

    addLog("Auction joined — monitoring bids...", "INFO")
    setStatus("InAuction", "Auction active — bidding automatically...")

    while State.Running and State.WorkerActive and State.SessionGen == mySessionGen do
        if LocalPlayer:GetAttribute("InAuction") ~= true then
            break
        end
        local elapsed = os.clock() - startTime
        if elapsed > (maxSeconds or 95) then
            addLog("Auction watchdog timeout reached", "ERR")
            break
        end

        -- Keep player inside AuctionZone if server flags player outside
        if not State.InAuctionZone then
            local zone = findActiveGarageAuctionZone()
            if zone then
                moveToPosition(zone.Position + Vector3.new(0, 2, 0))
            end
        end

        if isBiddingReady(elapsed) then
            local isSponsored = (State.CurrentGarageModel and State.CurrentGarageModel:GetAttribute("WinterSponsored") == true)
            local canAfford = isSponsored or ((LocalPlayer:GetAttribute("Cash") or 0) >= (State.CurrentAuctionPrice or 0))
            local leading = (State.CurrentWinningBidder == LocalPlayer.Name)
            local shouldBid = Settings.AutoBid and not leading and canAfford

            if shouldBid and (os.clock() - lastBidAt) >= Settings.BidInterval then
                local okBid = pcall(bidRemote.FireServer, bidRemote)
                if okBid then
                    lastBidAt = os.clock()
                    didBid = true
                    markProgress()
                end
            end
        end

        task.wait(0.12)
    end

    -- Wait briefly for post-auction settlement
    task.wait(0.6)
    return didBid or (LocalPlayer:GetAttribute("InAuction") ~= true)
end

-- ============================================================================
-- Phase A: Tutorial Automation (Required before Admin Storage prompts unlock)
-- ============================================================================
local function findBillyNPC()
    local areas = workspace:FindFirstChild("Areas")
    local jy = areas and areas:FindFirstChild("Junk Yard")
    return jy and jy:FindFirstChild("Billy")
end

local function talkToBillyAndAccept(initialStage)
    local billy = findBillyNPC()
    if not billy then
        addLog("Billy NPC not found in Junk Yard", "ERR")
        return false
    end
    local hrp = billy:FindFirstChild("HumanoidRootPart") or billy.PrimaryPart
    if hrp then
        moveToPosition(hrp.Position + hrp.CFrame.LookVector * 6 + Vector3.new(0, 1, 0))
        task.wait(0.25)
    end

    local prompt = billy:FindFirstChild("NPCQuestPrompt", true)
    if prompt and prompt:IsA("ProximityPrompt") and prompt.Enabled then
        triggerPrompt(prompt)
        task.wait(0.6)
    end

    -- Wait up to 4.5s for QuestOptions UI before using SendQuestDialogResult fallback
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local startWait = os.clock()
    local deadline = startWait + 6
    while os.clock() < deadline and State.Running and State.WorkerActive do
        if initialStage and LocalPlayer:GetAttribute("TutorialStage") ~= initialStage then
            return true
        end
        local qOpts = pg and pg:FindFirstChild("QuestOptions")
        if qOpts then
            local optBtn = qOpts:FindFirstChild("Option1", true)
            if optBtn and optBtn:IsA("GuiButton") then
                safeClickButton(optBtn)
                task.wait(0.35)
                return true
            end
        end
        if (os.clock() - startWait) >= 4.5 and LocalPlayer:GetAttribute("DialogNPC") == "Billy" then
            local sendDialog = getRemote("UI", "SendQuestDialogResult")
            if sendDialog and sendDialog:IsA("RemoteEvent") then
                pcall(sendDialog.FireServer, sendDialog, billy, State.LastDialogQuestName or "Tutorial", "accept")
                task.wait(0.35)
                return true
            end
        end
        task.wait(0.2)
    end
    return false
end

local function findJunkYardAuctionPrompt()
    local garages = workspace:FindFirstChild("_Debris") and workspace._Debris:FindFirstChild("Garages")
    if not garages then return nil, nil end
    local _, hrp = getCharacterParts()
    local origin = hrp and hrp.Position or Vector3.zero

    local bestGarage, bestPrompt, bestDist = nil, nil, math.huge
    for _, g in ipairs(garages:GetChildren()) do
        if g:IsA("Model") and g:GetAttribute("AreaName") == "Junk Yard" and not State.FailedGarages[g] then
            local entrySq = g:FindFirstChild("EntrySquare")
            local promptPart = entrySq and entrySq:FindFirstChild("PromptPart")
            local prompt = promptPart and promptPart:FindFirstChild("EnterAuction")
            if prompt and prompt:IsA("ProximityPrompt") and prompt.Enabled then
                local dist = (promptPart.Position - origin).Magnitude
                if dist < bestDist then
                    bestDist = dist
                    bestGarage = g
                    bestPrompt = prompt
                end
            end
        end
    end
    return bestGarage, bestPrompt
end

local function findMyVehicleModel()
    for _, child in ipairs(workspace:GetChildren()) do
        if child:IsA("Model") and child:GetAttribute("VehicleGUID") and child:GetAttribute("OwnerUserId") == LocalPlayer.UserId then
            return child
        end
    end
    return nil
end

local function findMyPlotFolder()
    local plots = workspace:FindFirstChild("_Plots")
    if not plots then return nil end
    for _, child in ipairs(plots:GetChildren()) do
        if child:IsA("Folder") and child:GetAttribute("OwnerUserId") == LocalPlayer.UserId then
            return child
        end
    end
    return nil
end

local function findFirstShelfAnchorPosition(plot)
    if not plot then return nil end
    local furn = plot:FindFirstChild("Furniture")
    if furn then
        for _, f in ipairs(furn:GetChildren()) do
            if f:GetAttribute("IsShelf") then
                local part = f.PrimaryPart or f:FindFirstChildWhichIsA("BasePart")
                if part then
                    return part.Position
                end
            end
        end
    end
    local ox = plot:GetAttribute("OriginX") or 0
    local oy = plot:GetAttribute("OriginY") or 0
    local oz = plot:GetAttribute("OriginZ") or 0
    return Vector3.new(ox, oy + 4, oz)
end

local function runTutorialStep(mySessionGen)
    local stage = LocalPlayer:GetAttribute("TutorialStage")
    if not stage then
        return false
    end

    markProgress()

    if stage == "go_to_billy" or stage == "talk_to_billy_2" then
        setStatus("Tutorial: " .. stage, "Talking to Billy in Junk Yard...")
        addLog("Tutorial stage: " .. stage, "INFO")
        talkToBillyAndAccept(stage)
        task.wait(0.8)
        return true
    end

    if stage == "do_auction" then
        if LocalPlayer:GetAttribute("InAuction") == true then
            participateInAuction(mySessionGen, 90)
            return true
        end

        setStatus("Tutorial: do_auction", "Entering Junk Yard auction...")
        local garage, prompt = findJunkYardAuctionPrompt()
        if not garage or not prompt then
            table.clear(State.FailedGarages)
            task.wait(1)
            return true
        end

        local promptPos = getPromptWorldPosition(prompt)
        if promptPos then
            moveToPosition(promptPos + Vector3.new(0, 2.5, 0))
            task.wait(0.25)
        end
        State.CurrentGarageModel = garage
        State.InAuctionZone = true
        triggerPrompt(prompt)

        local waitEnd = os.clock() + 5.5
        while os.clock() < waitEnd and State.Running and State.WorkerActive and State.SessionGen == mySessionGen do
            if LocalPlayer:GetAttribute("InAuction") == true then
                break
            end
            task.wait(0.15)
        end

        if LocalPlayer:GetAttribute("InAuction") == true then
            participateInAuction(mySessionGen, 90)
        else
            State.FailedGarages[garage] = true
            addLog("Failed to enter Junk Yard garage, switching unit", "INFO")
        end
        return true
    end

    if stage == "pick_up_items" then
        setStatus("Tutorial: pick_up_items", "Opening boxes and picking up won items...")
        local foundAny = false
        local boxes = {}
        local pickups = {}

        for _, desc in ipairs(workspace:GetDescendants()) do
            if desc:IsA("ProximityPrompt") and desc.Enabled then
                if desc.Name == "OpenBoxPrompt" or desc.Name == "PickupPrompt" then
                    local model = desc:FindFirstAncestorOfClass("Model")
                    if model and model:GetAttribute("Owner") == LocalPlayer.UserId then
                        if desc.Name == "OpenBoxPrompt" then
                            table.insert(boxes, desc)
                        else
                            table.insert(pickups, desc)
                        end
                    end
                end
            end
        end

        for _, prompt in ipairs(boxes) do
            if LocalPlayer:GetAttribute("TutorialStage") ~= "pick_up_items" or not State.WorkerActive then break end
            if prompt.Parent and prompt.Enabled then
                foundAny = true
                triggerPrompt(prompt)
                markProgress()
                task.wait(0.35)
            end
        end

        for _, prompt in ipairs(pickups) do
            if LocalPlayer:GetAttribute("TutorialStage") ~= "pick_up_items" or not State.WorkerActive then break end
            if prompt.Parent and prompt.Enabled then
                foundAny = true
                triggerPrompt(prompt)
                markProgress()
                task.wait(0.35)
            end
        end

        if not foundAny then
            task.wait(0.5)
        end
        return true
    end

    if stage == "equip_vehicle" then
        -- Sub-step 1: Unload vehicle at store pad if not yet unloaded
        if not LocalPlayer:GetAttribute("TutorialUnloadedAll") then
            setStatus("Tutorial: Unload", "Sitting in vehicle & unloading at store...")
            local vehicle = findMyVehicleModel()
            if not vehicle and (os.clock() - State.LastVehicleSpawnAt) > 5 then
                local reqSpawn = getRemote("Vehicles", "RequestSpawn")
                local eqVeh = LocalPlayer:GetAttribute("EquippedVehicle")
                if reqSpawn and reqSpawn:IsA("RemoteEvent") and eqVeh then
                    State.LastVehicleSpawnAt = os.clock()
                    addLog("Spawning equipped vehicle...", "INFO")
                    pcall(reqSpawn.FireServer, reqSpawn, eqVeh)
                    task.wait(1.2)
                    vehicle = findMyVehicleModel()
                end
            end

            local plot = findMyPlotFolder()
            if not vehicle or not plot then
                addLog("Waiting for vehicle/plot spawn...", "INFO")
                task.wait(1)
                return true
            end

            local _, _, hum = waitForCharacter(5)
            local driveSeat = vehicle:FindFirstChild("DriveSeat", true)
            if hum and driveSeat and driveSeat:IsA("VehicleSeat") and hum.SeatPart ~= driveSeat then
                moveToPosition(driveSeat.Position + Vector3.new(0, 3, 0))
                task.wait(0.2)
                pcall(function()
                    driveSeat:Sit(hum)
                end)
                task.wait(0.4)
            end

            local ox = plot:GetAttribute("OriginX") or 0
            local oy = plot:GetAttribute("OriginY") or 0
            local oz = plot:GetAttribute("OriginZ") or 0
            local ry = math.rad(plot:GetAttribute("RotationY") or 0)
            local padPos = (CFrame.new(ox, oy, oz) * CFrame.Angles(0, ry, 0)):PointToWorldSpace(Vector3.new(0, 0, -100))

            zeroAssemblyVelocity(vehicle)
            pcall(function()
                vehicle:PivotTo(CFrame.new(padPos + Vector3.new(0, 4.5, 0)))
            end)
            zeroAssemblyVelocity(vehicle)
            task.wait(0.6)

            -- Query vehicle items and unload via remote
            local getVehItems = getRemote("Vehicles", "GetVehicleItems")
            local transferRemote = getRemote("Vehicles", "TransferVehicleItemsToInventory")
            local vehGuid = LocalPlayer:GetAttribute("EquippedVehicle") or vehicle:GetAttribute("VehicleGUID")
            local okVeh, itemsTbl = invokeWithTimeout(getVehItems, 5, vehGuid)
            if okVeh and type(itemsTbl) == "table" and transferRemote and transferRemote:IsA("RemoteEvent") then
                local guids = {}
                for k, v in pairs(itemsTbl) do
                    if type(k) == "string" then
                        table.insert(guids, k)
                    elseif type(v) == "table" and type(v.GUID) == "string" then
                        table.insert(guids, v.GUID)
                    end
                end
                if #guids > 0 then
                    addLog(string.format("Unloading %d vehicle items to inventory...", #guids), "INFO")
                    pcall(transferRemote.FireServer, transferRemote, guids)
                    markProgress()
                    task.wait(1.2)
                end
            end

            -- Fallback: click Unload button if UnloadVehiclePanel opened
            local pg = LocalPlayer:FindFirstChild("PlayerGui")
            local uic = pg and pg:FindFirstChild("UIControllerGui")
            local unloadFrame = uic and (uic:FindFirstChild("UnloadVehiclePanel") or uic:FindFirstChild("UnloadVehicle"))
            if unloadFrame and unloadFrame:IsA("GuiObject") and unloadFrame.Visible then
                local unloadBtn = unloadFrame:FindFirstChild("UnloadButton", true) or unloadFrame:FindFirstChild("Unload", true)
                if unloadBtn and unloadBtn:IsA("GuiButton") then
                    safeClickButton(unloadBtn)
                    task.wait(0.8)
                end
            end

            if LocalPlayer:GetAttribute("TutorialUnloadedAll") and UIController then
                pcall(UIController.Close, UIController, "UnloadVehicle")
            end
            return true
        end

        -- Sub-step 2: Stock an item onto a shelf if not yet listed
        local plot = findMyPlotFolder()
        local stockFolder = plot and plot:FindFirstChild("Stock")
        local alreadyStocked = (LocalPlayer:GetAttribute("ShelfItemListedAt") ~= nil)
            or (stockFolder and #stockFolder:GetChildren() > 0)

        if not alreadyStocked then
            setStatus("Tutorial: Stock Shelf", "Listing item on store shelf...")
            unseatPlayer()

            if UIController then
                pcall(UIController.Close, UIController, "UnloadVehicle")
            end

            local anchorPos = findFirstShelfAnchorPosition(plot)
            if anchorPos then
                moveToPosition(anchorPos + Vector3.new(0, 3, 4))
                task.wait(0.3)
            end

            local getInv = getRemote("Inventory", "GetPlayerInventory")
            local autoStock = getRemote("Plot", "ShelfAutoStock")

            -- Use ShelfAutoStock preview first to obtain server-verified fitting GUIDs
            local candidateGuids = {}
            if autoStock and autoStock:IsA("RemoteFunction") then
                local okPrev, prevRes = invokeWithTimeout(autoStock, 5, "preview")
                if okPrev and type(prevRes) == "table" and prevRes.Ok == true then
                    local fits = type(prevRes.Fits) == "table" and prevRes.Fits or {}
                    local planned = type(prevRes.Planned) == "table" and prevRes.Planned or {}
                    for guid, _ in pairs(planned) do
                        if fits[guid] == true then
                            table.insert(candidateGuids, guid)
                        end
                    end
                    if #candidateGuids == 0 then
                        for guid, doesFit in pairs(fits) do
                            if doesFit == true then
                                table.insert(candidateGuids, guid)
                            end
                        end
                    end
                end
            end

            local okInv, invTbl = invokeWithTimeout(getInv, 5)
            local pickedGuid, pickedEntry = candidateGuids[1], nil
            if okInv and type(invTbl) == "table" then
                if pickedGuid and type(invTbl[pickedGuid]) == "table" then
                    pickedEntry = invTbl[pickedGuid]
                end
                for k, v in pairs(invTbl) do
                    if type(v) == "table" and v.ItemId then
                        local g = type(k) == "string" and k or (v.GUID or v.guid)
                        if g and v.Favorited ~= true then
                            if #candidateGuids == 0 then
                                table.insert(candidateGuids, g)
                            end
                            if not pickedGuid then
                                pickedGuid = g
                                pickedEntry = v
                            end
                        end
                    end
                end
            end

            if #candidateGuids > 0 and autoStock and autoStock:IsA("RemoteFunction") then
                local okStock, res = invokeWithTimeout(autoStock, 5, "apply", candidateGuids)
                if okStock and type(res) == "table" and res.Ok == true and (tonumber(res.Placed) or 0) > 0 then
                    addLog("Stocked item via ShelfAutoStock!", "OK")
                    markProgress()
                    task.wait(1)
                    return true
                end
            end

            -- Fallback: trigger ShelfAddItemPrompt and click first item card in ShelfItemPicker
            if plot then
                local furn = plot:FindFirstChild("Furniture")
                if furn then
                    for _, f in ipairs(furn:GetChildren()) do
                        if f:GetAttribute("IsShelf") then
                            local prompt = f:FindFirstChild("ShelfAddItemPrompt", true)
                            if prompt and prompt:IsA("ProximityPrompt") and prompt.Enabled then
                                triggerPrompt(prompt)
                                task.wait(0.8)
                                local pg = LocalPlayer:FindFirstChild("PlayerGui")
                                local picker = pg and pg:FindFirstChild("ShelfItemPicker")
                                if picker then
                                    for _, btn in ipairs(picker:GetDescendants()) do
                                        if btn:IsA("GuiButton") and btn.Visible and btn.Name ~= "CloseButton" and btn.Name ~= "ToggleFavorites" then
                                            safeClickButton(btn)
                                            task.wait(0.6)
                                            break
                                        end
                                    end
                                end
                                break
                            end
                        end
                    end
                end
            end

            -- Second fallback: direct PlaceStockItem
            if LocalPlayer:GetAttribute("ShelfItemListedAt") == nil and pickedGuid and pickedEntry and plot then
                local furn = plot:FindFirstChild("Furniture")
                local placeRemote = getRemote("Plot", "PlaceStockItem")
                if furn and placeRemote then
                    for _, f in ipairs(furn:GetChildren()) do
                        if f:GetAttribute("IsShelf") then
                            local shelfGuid = f:GetAttribute("GUID")
                            local snap = f:FindFirstChildWhichIsA("Attachment", true)
                            if shelfGuid and snap then
                                local price = tonumber(pickedEntry.Price) or tonumber(pickedEntry.Value) or 10
                                local reqId = HttpService:GenerateGUID(false)
                                pcall(placeRemote.FireServer, placeRemote, pickedGuid, tostring(pickedEntry.ItemId), snap.WorldCFrame, price, shelfGuid, snap.Name, nil, nil, true, reqId)
                                addLog("Sent PlaceStockItem fallback", "INFO")
                                task.wait(1)
                                break
                            end
                        end
                    end
                end
            end
            return true
        end

        -- Sub-step 3: Stand near stocked shelf so NPC customer offers pass 55-stud Head check
        setStatus("Tutorial: First Sale", "Waiting for NPC customer offer in store...")
        local shelfPos = findFirstShelfAnchorPosition(plot)
        if shelfPos then
            local _, hrp = getCharacterParts()
            if hrp and (hrp.Position - shelfPos).Magnitude > 18 then
                moveToPosition(shelfPos + Vector3.new(0, 3, 4))
            end
        end
        handleBlockingPopups()
        task.wait(0.5)
        return true
    end

    task.wait(0.5)
    return true
end

-- ============================================================================
-- Phase B: Giftsplosion Admin Storage Automation
-- ============================================================================
local function findAdminStorageAuctionPrompt()
    local garages = workspace:FindFirstChild("_Debris") and workspace._Debris:FindFirstChild("Garages")
    if not garages then return nil, nil end

    local candidates = {}
    for _, g in ipairs(garages:GetChildren()) do
        if g:IsA("Model") and string.sub(g.Name, 1, 18) == "Admin Storage Unit" then
            local entrySq = g:FindFirstChild("EntrySquare")
            local promptPart = entrySq and entrySq:FindFirstChild("PromptPart")
            local prompt = promptPart and promptPart:FindFirstChild("EnterAuction")
            if prompt and prompt:IsA("ProximityPrompt") and prompt.Enabled then
                table.insert(candidates, { garage = g, prompt = prompt, pos = promptPart.Position })
            end
        end
    end

    if #candidates == 0 then
        return nil, nil
    end

    table.sort(candidates, function(a, b)
        return a.garage.Name < b.garage.Name
    end)

    State.GarageRotationIndex = (State.GarageRotationIndex % #candidates) + 1
    local pick = candidates[State.GarageRotationIndex]
    return pick.garage, pick.prompt
end

local function ensureWinterIntroDone()
    if State.IntroSent or State.Winter.OpeningSeen or State.Winter.Complete then
        return true
    end
    State.IntroSent = true
    local whRemote = getRemote(nil, "WinterHoliday")
    if whRemote and whRemote:IsA("RemoteEvent") then
        addLog("Sending WinterHoliday OpeningSeen handshake...", "INFO")
        pcall(whRemote.FireServer, whRemote, "OpeningSeen")
        task.wait(0.35)
        requestWinterState()
    end
    return State.Winter.OpeningSeen
end

local function getJinglePosition()
    if State.Winter.Elf then
        return State.Winter.Elf
    end
    local areas = workspace:FindFirstChild("Areas")
    local adminEv = areas and areas:FindFirstChild("Admin Event")
    local staff = adminEv and adminEv:FindFirstChild("Staff")
    local jingle = staff and staff:FindFirstChild("Jingle NPC")
    local hrp = jingle and (jingle:FindFirstChild("HumanoidRootPart") or jingle.PrimaryPart)
    return hrp and hrp.Position or Vector3.new(-1288, 1733, -1255)
end

local function handInGiftsToJingle()
    if State.Winter.Complete or State.HasBadge then
        addLog("All 7 gifts already delivered to Jingle!", "INFO")
        return false
    end
    if State.Winter.Count < TOTAL_GIFTS then
        addLog(string.format("Need %d/%d gifts before handing in to Jingle", State.Winter.Count, TOTAL_GIFTS), "INFO")
        return false
    end

    local prevStage, prevStatus = State.Stage, State.StatusText
    setStatus("Delivering Gifts", "Turning in all 7 admin gifts to Jingle...")

    local jinglePos = getJinglePosition()
    if jinglePos then
        moveToPosition(jinglePos + Vector3.new(0, 2, 5))
        task.wait(0.3)
    end

    local areas = workspace:FindFirstChild("Areas")
    local adminEv = areas and areas:FindFirstChild("Admin Event")
    local staff = adminEv and adminEv:FindFirstChild("Staff")
    local jingle = staff and staff:FindFirstChild("Jingle NPC")
    local jinglePrompt = jingle and jingle:FindFirstChild("WinterJingle", true)

    local whRemote = getRemote(nil, "WinterHoliday")
    if whRemote and whRemote:IsA("RemoteEvent") then
        addLog("Firing WinterHoliday('Jingle') hand-in...", "INFO")
        pcall(whRemote.FireServer, whRemote, "Jingle")
    end
    task.wait(0.4)
    if not State.Winter.Complete and jinglePrompt and jinglePrompt:IsA("ProximityPrompt") and jinglePrompt.Enabled then
        triggerPrompt(jinglePrompt)
    end
    task.wait(1.5)
    requestWinterState()

    if not State.WorkerActive and not State.Winter.Complete then
        setStatus(prevStage, prevStatus)
    end
    return true
end

local function runAutomationStep(mySessionGen)
    handleBlockingPopups()

    -- Watchdog check
    if (os.clock() - State.LastProgressAt) > 120 then
        addLog("No progress for 120s — resetting failed cache and requesting state", "ERR")
        table.clear(State.FailedGarages)
        requestWinterState()
        markProgress()
    end

    -- Check terminal badge ownership
    if State.Winter.Badge or refreshBadgeOwnership(false) then
        State.HasBadge = true
        setStatus("Completed", "Giftsplosion Badge earned! Free UGC unlocked.")
        addLog("Giftsplosion automation complete — Badge verified!", "OK")
        Settings.AutoGiftsplosion = false
        saveSettings()
        State.WorkerActive = false
        if UIUpdaters.RefreshToggles then
            task.defer(UIUpdaters.RefreshToggles)
        end
        return false
    end

    -- Phase A: Complete tutorial first if required
    local inTutorial = (LocalPlayer:GetAttribute("Tutorial") == true) or (LocalPlayer:GetAttribute("TutorialStage") ~= nil)
    if inTutorial then
        if Settings.AutoTutorial then
            runTutorialStep(mySessionGen)
            task.wait(Settings.ActionCooldown)
            return true
        else
            setStatus("Blocked by Tutorial", "Finish Tutorial or enable Auto Tutorial")
            task.wait(1)
            return true
        end
    end

    -- Wait briefly if tutorial celebration overlay is active
    if LocalPlayer:GetAttribute("TutorialCelebrating") == true then
        setStatus("Tutorial Complete", "Waiting for celebration to finish...")
        task.wait(0.5)
        return true
    end

    -- Ensure WinterHoliday state is synced before entering event auctions
    if not State.Winter.StateLoaded then
        setStatus("Syncing State", "Waiting for WinterHoliday server state...")
        bootstrapWinterStateFromConnections()
        requestWinterState()
        task.wait(0.8)
        return true
    end

    -- Phase B: Check if event is open
    if not State.Winter.Open then
        requestWinterState()
        setStatus("Waiting Event", "Waiting for Giftsplosion event state...")
        task.wait(1.5)
        return true
    end

    ensureWinterIntroDone()

    -- Step B1: Win 7 Admin Storage Units
    if not State.Winter.Complete and State.Winter.Count < TOTAL_GIFTS then
        if LocalPlayer:GetAttribute("InAuction") == true then
            participateInAuction(mySessionGen, 95)
            requestWinterState()
            task.wait(0.6)
            return true
        end

        setStatus(
            string.format("Winning Gifts (%d/%d)", State.Winter.Count, TOTAL_GIFTS),
            string.format("Entering Admin Storage Unit (%d/%d gifts)...", State.Winter.Count, TOTAL_GIFTS)
        )

        local garage, prompt = findAdminStorageAuctionPrompt()
        if not garage or not prompt then
            local pads = State.Winter.Pads
            local fallbackPos = (pads and pads[1]) or Vector3.new(-1373, 1731, -1474)
            moveToPosition(fallbackPos + Vector3.new(0, 3, 0))
            addLog("Waiting for Admin Storage Unit prompts...", "INFO")
            task.wait(1.2)
            return true
        end

        local promptPos = getPromptWorldPosition(prompt)
        if promptPos then
            moveToPosition(promptPos + Vector3.new(0, 2.5, 0))
            task.wait(0.25)
        end

        State.CurrentGarageModel = garage
        State.InAuctionZone = true
        addLog("Triggering " .. garage.Name .. " auction", "INFO")
        triggerPrompt(prompt)

        local enterDeadline = os.clock() + 6
        while os.clock() < enterDeadline and State.Running and State.WorkerActive and State.SessionGen == mySessionGen do
            if LocalPlayer:GetAttribute("InAuction") == true then
                break
            end
            task.wait(0.15)
        end

        if LocalPlayer:GetAttribute("InAuction") == true then
            participateInAuction(mySessionGen, 95)
            requestWinterState()
            task.wait(0.6)
        else
            addLog("Could not enter " .. garage.Name .. ", trying next unit", "INFO")
            task.wait(0.5)
        end
        return true
    end

    -- Step B2: Hand in all 7 gifts to Jingle
    if not State.Winter.Complete and State.Winter.Count >= TOTAL_GIFTS then
        handInGiftsToJingle()
        task.wait(2.5)
        return true
    end

    -- Step B3: Complete = true, waiting for Badge sync
    if State.Winter.Complete then
        setStatus("Verifying Badge", "Waiting for Giftsplosion Badge confirmation...")
        requestWinterState()
        refreshBadgeOwnership(true)
        task.wait(2)
    end
    return true
end

local function runAutomationLoop(mySessionGen)
    addLog("Automation loop started", "OK")
    markProgress()

    while State.Running and State.WorkerActive and State.SessionGen == mySessionGen do
        local okStep, keepGoing = xpcall(function()
            return runAutomationStep(mySessionGen)
        end, debug.traceback)

        if not okStep then
            addLog("Worker recovered from error: " .. tostring(keepGoing):sub(1, 90), "ERR")
            task.wait(1)
        elseif keepGoing == false then
            break
        end
    end
end

local function startWorker()
    if State.WorkerActive then return end
    State.SessionGen = State.SessionGen + 1
    local myGen = State.SessionGen
    State.WorkerActive = true
    markProgress()
    task.spawn(function()
        runAutomationLoop(myGen)
    end)
end

local function stopWorker()
    State.WorkerActive = false
    State.SessionGen = State.SessionGen + 1
    if State.HasBadge or State.Winter.Badge then
        setStatus("Completed", "Giftsplosion Badge already earned! Free UGC unlocked.")
    else
        setStatus("Paused", "Automation paused")
    end
end

-- ============================================================================
-- Guarded Multi-Tier UI Container Resolver (Roblox_Automation_Scripter 7.56)
-- ============================================================================
local function isUiRootAccessible(root)
    if typeof(root) ~= "Instance" then
        return false
    end
    local okTop = pcall(function()
        local _ = root:FindFirstChild("__SHProbe")
        local probe = Instance.new("Folder")
        probe.Name = "__SHProbe"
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
            probe.Name = "__SHProbe2"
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
            probe.Name = "__SHProbeSpawn"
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
    if CoreGui and isUiRootAccessible(CoreGui) then
        return CoreGui
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

-- ============================================================================
-- Game-Native GUI (Matched to UIConfig & WinterRewardsBoard Design System)
-- ============================================================================
local Theme = {
    PanelBg = (UIConfig and UIConfig.Colors and UIConfig.Colors.Panel and UIConfig.Colors.Panel.Background) or Color3.fromRGB(26, 26, 26),
    PanelAlt = (UIConfig and UIConfig.Colors and UIConfig.Colors.Panel and UIConfig.Colors.Panel.BackgroundAlt) or Color3.fromRGB(34, 34, 34),
    CardSurface = (UIConfig and UIConfig.Colors and UIConfig.Colors.Panel and UIConfig.Colors.Panel.Surface) or Color3.fromRGB(38, 38, 38),
    TextPrimary = (UIConfig and UIConfig.Colors and UIConfig.Colors.Text and UIConfig.Colors.Text.Primary) or Color3.fromRGB(255, 255, 255),
    TextSecondary = (UIConfig and UIConfig.Colors and UIConfig.Colors.Text and UIConfig.Colors.Text.Secondary) or Color3.fromRGB(176, 176, 176),
    AccentPrimary = (UIConfig and UIConfig.Colors and UIConfig.Colors.Accent and UIConfig.Colors.Accent.Primary) or Color3.fromRGB(209, 196, 233),
    Success = (UIConfig and UIConfig.Colors and UIConfig.Colors.Accent and UIConfig.Colors.Accent.Success) or Color3.fromRGB(129, 199, 132),
    Warning = (UIConfig and UIConfig.Colors and UIConfig.Colors.Accent and UIConfig.Colors.Accent.Warning) or Color3.fromRGB(255, 213, 79),
    Error = (UIConfig and UIConfig.Colors and UIConfig.Colors.Accent and UIConfig.Colors.Accent.Error) or Color3.fromRGB(229, 115, 115),
    Info = (UIConfig and UIConfig.Colors and UIConfig.Colors.Accent and UIConfig.Colors.Accent.Info) or Color3.fromRGB(144, 202, 249),
    Border = (UIConfig and UIConfig.Colors and UIConfig.Colors.Border and UIConfig.Colors.Border.Default) or Color3.fromRGB(128, 128, 128),
    HeaderTop = Color3.fromRGB(10, 26, 43),
    HeaderBottom = Color3.fromRGB(14, 48, 57),
    CreditBg = Color3.fromRGB(16, 36, 52),
    FontHeading = (UIConfig and UIConfig.Typography and UIConfig.Typography.Heading and UIConfig.Typography.Heading.Font) or Enum.Font.GothamBold,
    FontBody = (UIConfig and UIConfig.Typography and UIConfig.Typography.Body and UIConfig.Typography.Body.Font) or Enum.Font.GothamMedium,
    FontCaption = (UIConfig and UIConfig.Typography and UIConfig.Typography.Caption and UIConfig.Typography.Caption.Font) or Enum.Font.Gotham,
}

local function addNativeStroke(parent, color, thickness, transparency)
    local stroke = Instance.new("UIStroke")
    stroke.Color = color or Theme.Border
    stroke.Thickness = thickness or 1
    stroke.Transparency = transparency ~= nil and transparency or 0.6
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.LineJoinMode = Enum.LineJoinMode.Miter
    stroke.Parent = parent
    return stroke
end

local function addTextStroke(parent)
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(0, 0, 0)
    stroke.Thickness = 1.5
    stroke.Transparency = 0.3
    stroke.Parent = parent
    return stroke
end

local function makeDraggable(dragHandle, targetFrame, uiScale)
    local dragging = false
    local dragStart, startPos
    trackConn(dragHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = targetFrame.Position
        end
    end))
    trackConn(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
    trackConn(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local scale = (uiScale and uiScale.Scale > 0.1) and uiScale.Scale or 1
            local delta = (input.Position - dragStart) / scale
            targetFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end))
end

local function buildNativeGUI()
    local uiRoot = resolveUiRoot()
    for _, container in ipairs({ uiRoot, LocalPlayer:FindFirstChild("PlayerGui") }) do
        if typeof(container) == "Instance" then
            pcall(function()
                local existing = container:FindFirstChild(GUI_NAME)
                if existing then existing:Destroy() end
            end)
        end
    end

    local sg = Instance.new("ScreenGui")
    sg.Name = GUI_NAME
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 150
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    local okParent = pcall(function()
        sg.Parent = uiRoot
    end)
    if not okParent then
        sg.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end
    ScreenGuiRef = sg

    -- Keep ScreenGui visible if TutorialGuide disables non-whitelisted PlayerGui ScreenGuis
    trackConn(sg:GetPropertyChangedSignal("Enabled"):Connect(function()
        if State.Running and not sg.Enabled then
            task.defer(function()
                if State.Running and sg.Parent then
                    sg.Enabled = true
                end
            end)
        end
    end))
    task.defer(function()
        if State.Running and sg.Parent then
            sg.Enabled = true
        end
    end)

    -- Viewport-adaptive UIScale with CurrentCamera rebind
    local uiScale = Instance.new("UIScale")
    uiScale.Parent = sg
    local camVpConn = nil
    local function updateScale()
        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
        uiScale.Scale = math.clamp(math.min(vp.X / 1280, vp.Y / 720), 0.72, 1.15)
    end
    local function bindCamera()
        if camVpConn then
            pcall(function() camVpConn:Disconnect() end)
            camVpConn = nil
        end
        local cam = workspace.CurrentCamera
        if cam then
            camVpConn = trackConn(cam:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale))
        end
        updateScale()
    end
    bindCamera()
    trackConn(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCamera))

    -- Main Panel (Sharp 0px corners matching Storage Hunters native UIConfig)
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.fromOffset(370, 500)
    mainFrame.Position = UDim2.new(0.5, -185, 0.5, -250)
    mainFrame.BackgroundColor3 = Theme.PanelBg
    mainFrame.BackgroundTransparency = 0.08
    mainFrame.BorderSizePixel = 0
    mainFrame.ClipsDescendants = true
    mainFrame.Visible = not Settings.WindowMinimized
    mainFrame.Parent = sg
    addNativeStroke(mainFrame, Theme.Border, 1, 0.45)

    -- Tier 1: Giftsplosion Winter Header Bar (40px)
    local header = Instance.new("Frame")
    header.Name = "Header"
    header.Size = UDim2.new(1, 0, 0, 40)
    header.BackgroundColor3 = Theme.HeaderTop
    header.BorderSizePixel = 0
    header.Parent = mainFrame
    local hdrGrad = Instance.new("UIGradient")
    hdrGrad.Color = ColorSequence.new(Theme.HeaderTop, Theme.HeaderBottom)
    hdrGrad.Rotation = 90
    hdrGrad.Parent = header

    local headerAccentLine = Instance.new("Frame")
    headerAccentLine.Size = UDim2.new(1, 0, 0, 2)
    headerAccentLine.Position = UDim2.new(0, 0, 1, -2)
    headerAccentLine.BackgroundColor3 = Theme.Warning
    headerAccentLine.BorderSizePixel = 0
    headerAccentLine.Parent = header

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, -86, 1, 0)
    titleLabel.Position = UDim2.fromOffset(12, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Font = Theme.FontHeading
    titleLabel.TextSize = 15
    titleLabel.TextColor3 = Theme.TextPrimary
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Text = "GIFTSPLOSION  |  FREE UGC"
    titleLabel.Parent = header
    addTextStroke(titleLabel)

    local function createHeaderBtn(name, text, xOffset, color, textSize)
        local btn = Instance.new("TextButton")
        btn.Name = name
        btn.Size = UDim2.fromOffset(28, 26)
        btn.Position = UDim2.new(1, xOffset, 0.5, -13)
        btn.BackgroundColor3 = Theme.PanelBg
        btn.BackgroundTransparency = 0.15
        btn.BorderSizePixel = 0
        btn.AutoButtonColor = false
        btn.Font = Theme.FontHeading
        btn.TextSize = textSize or 16
        btn.TextColor3 = color
        btn.Text = text
        btn.Parent = header
        addNativeStroke(btn, color, 1, 0.35)
        addTextStroke(btn)
        return btn
    end

    local minBtn = createHeaderBtn("MinimizeButton", "-", -64, Theme.Warning, 18)
    local closeBtn = createHeaderBtn("CloseButton", "X", -32, Theme.Error, 15)

    -- Tier 2: Pinned Sub-Header Credit Banner (24px, outside ScrollingFrame)
    local creditBanner = Instance.new("Frame")
    creditBanner.Name = "CreditBanner"
    creditBanner.Size = UDim2.new(1, -16, 0, 24)
    creditBanner.Position = UDim2.fromOffset(8, 44)
    creditBanner.BackgroundColor3 = Theme.CreditBg
    creditBanner.BackgroundTransparency = 0.1
    creditBanner.BorderSizePixel = 0
    creditBanner.Parent = mainFrame
    addNativeStroke(creditBanner, Theme.Warning, 1, 0.55)

    local creditLabel = Instance.new("TextLabel")
    creditLabel.Size = UDim2.fromScale(1, 1)
    creditLabel.BackgroundTransparency = 1
    creditLabel.Font = Theme.FontHeading
    creditLabel.TextSize = 11
    creditLabel.TextColor3 = Theme.Warning
    creditLabel.Text = "Script by @FhriiXPloit on YouTube"
    creditLabel.Parent = creditBanner

    -- Tier 3: Scrolling Content Container
    local scroll = Instance.new("ScrollingFrame")
    scroll.Name = "ContentScroll"
    scroll.Size = UDim2.new(1, -16, 1, -78)
    scroll.Position = UDim2.fromOffset(8, 72)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 4
    scroll.ScrollBarImageColor3 = Theme.AccentPrimary
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.Parent = mainFrame

    local scrollLayout = Instance.new("UIListLayout")
    scrollLayout.SortOrder = Enum.SortOrder.LayoutOrder
    scrollLayout.Padding = UDim.new(0, 8)
    scrollLayout.Parent = scroll

    local scrollPad = Instance.new("UIPadding")
    scrollPad.PaddingBottom = UDim.new(0, 10)
    scrollPad.Parent = scroll

    -- Helper for native cards
    local function createCard(name, order, height)
        local card = Instance.new("Frame")
        card.Name = name
        card.LayoutOrder = order
        card.Size = UDim2.new(1, -4, 0, height)
        card.BackgroundColor3 = Theme.CardSurface
        card.BackgroundTransparency = 0.1
        card.BorderSizePixel = 0
        card.Parent = scroll
        addNativeStroke(card, Theme.Border, 1, 0.7)
        return card
    end

    -- Card 1: Status & Progress Card
    local statusCard = createCard("StatusCard", 1, 96)
    local stageBadge = Instance.new("TextLabel")
    stageBadge.Size = UDim2.new(1, -16, 0, 20)
    stageBadge.Position = UDim2.fromOffset(8, 6)
    stageBadge.BackgroundTransparency = 1
    stageBadge.Font = Theme.FontHeading
    stageBadge.TextSize = 13
    stageBadge.TextColor3 = Theme.Info
    stageBadge.TextXAlignment = Enum.TextXAlignment.Left
    stageBadge.Text = "STAGE: IDLE"
    stageBadge.Parent = statusCard

    local statusDetail = Instance.new("TextLabel")
    statusDetail.Size = UDim2.new(1, -16, 0, 18)
    statusDetail.Position = UDim2.fromOffset(8, 26)
    statusDetail.BackgroundTransparency = 1
    statusDetail.Font = Theme.FontBody
    statusDetail.TextSize = 12
    statusDetail.TextColor3 = Theme.TextSecondary
    statusDetail.TextXAlignment = Enum.TextXAlignment.Left
    statusDetail.TextTruncate = Enum.TextTruncate.AtEnd
    statusDetail.Text = State.StatusText
    statusDetail.Parent = statusCard

    local progressLabel = Instance.new("TextLabel")
    progressLabel.Size = UDim2.new(1, -16, 0, 18)
    progressLabel.Position = UDim2.fromOffset(8, 48)
    progressLabel.BackgroundTransparency = 1
    progressLabel.Font = Theme.FontHeading
    progressLabel.TextSize = 12
    progressLabel.TextColor3 = Theme.Warning
    progressLabel.TextXAlignment = Enum.TextXAlignment.Left
    progressLabel.Text = "Gifts: 0/7  |  Badge: Checking..."
    progressLabel.Parent = statusCard

    local barBg = Instance.new("Frame")
    barBg.Size = UDim2.new(1, -16, 0, 12)
    barBg.Position = UDim2.fromOffset(8, 72)
    barBg.BackgroundColor3 = Theme.PanelBg
    barBg.BorderSizePixel = 0
    barBg.Parent = statusCard
    addNativeStroke(barBg, Theme.Border, 1, 0.6)

    local barFill = Instance.new("Frame")
    barFill.Size = UDim2.new(0, 0, 1, 0)
    barFill.BackgroundColor3 = Theme.Success
    barFill.BorderSizePixel = 0
    barFill.Parent = barBg

    -- Card 2: Automation Toggles
    local toggleCard = createCard("ToggleCard", 2, 132)
    local togglePad = Instance.new("UIPadding")
    togglePad.PaddingTop = UDim.new(0, 6)
    togglePad.PaddingBottom = UDim.new(0, 6)
    togglePad.PaddingLeft = UDim.new(0, 8)
    togglePad.PaddingRight = UDim.new(0, 8)
    togglePad.Parent = toggleCard

    local toggleLayout = Instance.new("UIListLayout")
    toggleLayout.SortOrder = Enum.SortOrder.LayoutOrder
    toggleLayout.Padding = UDim.new(0, 5)
    toggleLayout.Parent = toggleCard

    local toggleRefreshers = {}
    local function createToggleRow(order, labelText, settingKey, onToggle)
        local row = Instance.new("TextButton")
        row.Name = "Toggle_" .. settingKey
        row.LayoutOrder = order
        row.Size = UDim2.new(1, 0, 0, 26)
        row.BackgroundColor3 = Theme.PanelBg
        row.BackgroundTransparency = 0.1
        row.BorderSizePixel = 0
        row.AutoButtonColor = false
        row.Text = ""
        row.Parent = toggleCard
        local rowStroke = addNativeStroke(row, Theme.Border, 1, 0.5)

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -64, 1, 0)
        lbl.Position = UDim2.fromOffset(8, 0)
        lbl.BackgroundTransparency = 1
        lbl.Font = Theme.FontBody
        lbl.TextSize = 12
        lbl.TextColor3 = Theme.TextPrimary
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Text = labelText
        lbl.Parent = row

        local pill = Instance.new("TextLabel")
        pill.Size = UDim2.fromOffset(48, 20)
        pill.Position = UDim2.new(1, -54, 0.5, -10)
        pill.BackgroundColor3 = Theme.PanelAlt
        pill.BorderSizePixel = 0
        pill.Font = Theme.FontHeading
        pill.TextSize = 11
        pill.Parent = row
        local pillStroke = addNativeStroke(pill, Theme.Border, 1, 0.4)

        local function refresh()
            local enabled = Settings[settingKey] == true
            pill.Text = enabled and "ON" or "OFF"
            pill.TextColor3 = enabled and Theme.Success or Theme.Error
            pillStroke.Color = enabled and Theme.Success or Theme.Error
            rowStroke.Color = enabled and Theme.Success or Theme.Border
        end
        refresh()
        table.insert(toggleRefreshers, refresh)

        trackConn(row.Activated:Connect(function()
            Settings[settingKey] = not Settings[settingKey]
            saveSettings()
            refresh()
            if onToggle then
                onToggle(Settings[settingKey])
            end
        end))
    end

    createToggleRow(1, "Auto Giftsplosion (Full UGC)", "AutoGiftsplosion", function(enabled)
        if enabled then
            startWorker()
        else
            stopWorker()
        end
    end)
    createToggleRow(2, "Auto Complete Tutorial (If Needed)", "AutoTutorial")
    createToggleRow(3, "Auto Bid in Auctions", "AutoBid")
    createToggleRow(4, "Auto Accept Tutorial NPC Offers", "AutoSellInTutorial")

    -- Card 3: 7 Admin Gifts Checklist
    local giftsCard = createCard("GiftsCard", 3, 158)
    local giftsTitle = Instance.new("TextLabel")
    giftsTitle.Size = UDim2.new(1, -16, 0, 18)
    giftsTitle.Position = UDim2.fromOffset(8, 4)
    giftsTitle.BackgroundTransparency = 1
    giftsTitle.Font = Theme.FontHeading
    giftsTitle.TextSize = 12
    giftsTitle.TextColor3 = Theme.AccentPrimary
    giftsTitle.TextXAlignment = Enum.TextXAlignment.Left
    giftsTitle.Text = "ADMIN GIFTS CHECKLIST (7/7 -> BADGE)"
    giftsTitle.Parent = giftsCard

    local giftRows = {}
    for i, gift in ipairs(GIFTS) do
        local row = Instance.new("TextLabel")
        row.Size = UDim2.new(1, -16, 0, 17)
        row.Position = UDim2.fromOffset(8, 24 + (i - 1) * 18)
        row.BackgroundTransparency = 1
        row.Font = Theme.FontCaption
        row.TextSize = 12
        row.TextXAlignment = Enum.TextXAlignment.Left
        row.Text = string.format("[ ] %d. %s's %s", i, gift.Owner, gift.Name)
        row.TextColor3 = Theme.TextSecondary
        row.Parent = giftsCard
        giftRows[i] = row
    end

    -- Card 4: Manual Quick Actions (Native CreateActionButton style)
    local actionsCard = createCard("ActionsCard", 4, 86)
    local actionsPad = Instance.new("UIPadding")
    actionsPad.PaddingTop = UDim.new(0, 8)
    actionsPad.PaddingLeft = UDim.new(0, 8)
    actionsPad.PaddingRight = UDim.new(0, 8)
    actionsPad.Parent = actionsCard

    local actionsGrid = Instance.new("UIGridLayout")
    actionsGrid.CellSize = UDim2.new(0.485, 0, 0, 31)
    actionsGrid.CellPadding = UDim2.fromOffset(8, 8)
    actionsGrid.SortOrder = Enum.SortOrder.LayoutOrder
    actionsGrid.Parent = actionsCard

    local lastActionAt = 0
    local function createNativeActionBtn(order, name, labelText, accentColor, callback)
        local btn = Instance.new("TextButton")
        btn.Name = name
        btn.LayoutOrder = order
        btn.BackgroundColor3 = Theme.PanelBg
        btn.BackgroundTransparency = 0.1
        btn.BorderSizePixel = 0
        btn.AutoButtonColor = false
        btn.Font = Theme.FontHeading
        btn.TextSize = 12
        btn.TextColor3 = accentColor
        btn.Text = labelText
        btn.Parent = actionsCard
        addNativeStroke(btn, accentColor, 1, 0.35)
        addTextStroke(btn)
        trackConn(btn.Activated:Connect(function()
            local now = os.clock()
            if (now - lastActionAt) < 0.35 then
                return
            end
            lastActionAt = now
            callback()
        end))
    end

    createNativeActionBtn(1, "HandInButton", "Hand In to Jingle", Theme.Success, function()
        task.spawn(handInGiftsToJingle)
    end)
    createNativeActionBtn(2, "TPJingleButton", "TP to Jingle NPC", Theme.Warning, function()
        task.spawn(function()
            local pos = getJinglePosition()
            if pos then
                moveToPosition(pos + Vector3.new(0, 2, 5))
                addLog("Teleported near Jingle NPC", "INFO")
            end
        end)
    end)
    createNativeActionBtn(3, "TPAdminStorageButton", "TP Admin Storage", Theme.Info, function()
        task.spawn(function()
            local pads = State.Winter.Pads
            local pos = (pads and pads[1]) or Vector3.new(-1373, 1731, -1474)
            moveToPosition(pos + Vector3.new(0, 3, 0))
            addLog("Teleported to Admin Storage area", "INFO")
        end)
    end)
    createNativeActionBtn(4, "RefreshButton", "Refresh State/Badge", Theme.AccentPrimary, function()
        task.spawn(function()
            requestWinterState()
            refreshBadgeOwnership(true)
            addLog("Refreshed server state & badge status", "INFO")
        end)
    end)

    -- Card 5: Activity Log
    local logCard = createCard("LogCard", 5, 124)
    local logTitle = Instance.new("TextLabel")
    logTitle.Size = UDim2.new(1, -16, 0, 18)
    logTitle.Position = UDim2.fromOffset(8, 4)
    logTitle.BackgroundTransparency = 1
    logTitle.Font = Theme.FontHeading
    logTitle.TextSize = 11
    logTitle.TextColor3 = Theme.TextSecondary
    logTitle.TextXAlignment = Enum.TextXAlignment.Left
    logTitle.Text = "ACTIVITY LOG  (AUTO-SAVES SETTINGS)"
    logTitle.Parent = logCard

    local logBody = Instance.new("TextLabel")
    logBody.Size = UDim2.new(1, -16, 1, -24)
    logBody.Position = UDim2.fromOffset(8, 22)
    logBody.BackgroundTransparency = 1
    logBody.Font = Theme.FontCaption
    logBody.TextSize = 11
    logBody.TextColor3 = Theme.TextSecondary
    logBody.TextXAlignment = Enum.TextXAlignment.Left
    logBody.TextYAlignment = Enum.TextYAlignment.Top
    logBody.TextWrapped = true
    logBody.TextTruncate = Enum.TextTruncate.AtEnd
    logBody.ClipsDescendants = true
    logBody.Text = "Ready."
    logBody.Parent = logCard

    -- Floating Mini-Pill (Shown when minimized)
    local miniPill = Instance.new("Frame")
    miniPill.Name = "MiniPill"
    miniPill.Size = UDim2.fromOffset(220, 32)
    miniPill.Position = UDim2.new(0, 18, 0.5, -16)
    miniPill.BackgroundColor3 = Theme.HeaderTop
    miniPill.BackgroundTransparency = 0.08
    miniPill.BorderSizePixel = 0
    miniPill.Visible = Settings.WindowMinimized
    miniPill.Parent = sg
    addNativeStroke(miniPill, Theme.Warning, 1, 0.35)
    local pillGrad = Instance.new("UIGradient")
    pillGrad.Color = ColorSequence.new(Theme.HeaderTop, Theme.HeaderBottom)
    pillGrad.Rotation = 90
    pillGrad.Parent = miniPill

    local pillDot = Instance.new("Frame")
    pillDot.Size = UDim2.fromOffset(8, 8)
    pillDot.Position = UDim2.new(0, 10, 0.5, -4)
    pillDot.BackgroundColor3 = Theme.Success
    pillDot.BorderSizePixel = 0
    pillDot.Parent = miniPill

    local pillText = Instance.new("TextLabel")
    pillText.Size = UDim2.new(1, -56, 1, 0)
    pillText.Position = UDim2.fromOffset(24, 0)
    pillText.BackgroundTransparency = 1
    pillText.Font = Theme.FontHeading
    pillText.TextSize = 12
    pillText.TextColor3 = Theme.TextPrimary
    pillText.TextXAlignment = Enum.TextXAlignment.Left
    pillText.Text = "GIFTSPLOSION (0/7)"
    pillText.Parent = miniPill

    local expandBtn = Instance.new("TextButton")
    expandBtn.Name = "ExpandButton"
    expandBtn.Size = UDim2.fromOffset(26, 22)
    expandBtn.Position = UDim2.new(1, -31, 0.5, -11)
    expandBtn.BackgroundColor3 = Theme.PanelBg
    expandBtn.BorderSizePixel = 0
    expandBtn.Font = Theme.FontHeading
    expandBtn.TextSize = 15
    expandBtn.TextColor3 = Theme.Warning
    expandBtn.Text = "+"
    expandBtn.Parent = miniPill
    addNativeStroke(expandBtn, Theme.Warning, 1, 0.35)
    addTextStroke(expandBtn)

    makeDraggable(header, mainFrame, uiScale)
    makeDraggable(miniPill, miniPill, uiScale)

    -- UI Updaters
    UIUpdaters.RefreshStatus = function()
        if not sg.Parent then return end
        stageBadge.Text = "STAGE: " .. string.upper(State.Stage)
        statusDetail.Text = State.StatusText
        pillDot.BackgroundColor3 = State.WorkerActive and Theme.Success or (State.HasBadge and Theme.Success or Theme.Warning)
    end

    UIUpdaters.RefreshProgress = function()
        if not sg.Parent then return end
        local count = math.clamp(State.Winter.Count, 0, TOTAL_GIFTS)
        local badgeStr = State.HasBadge and "EARNED" or (State.Winter.Complete and "DELIVERED" or "NOT EARNED")
        progressLabel.Text = string.format("Gifts: %d/%d  |  Badge: %s", count, TOTAL_GIFTS, badgeStr)
        progressLabel.TextColor3 = State.HasBadge and Theme.Success or Theme.Warning
        pillText.Text = string.format("GIFTSPLOSION (%d/%d)", count, TOTAL_GIFTS)

        local ratio = count / TOTAL_GIFTS
        TweenService:Create(barFill, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = UDim2.new(ratio, 0, 1, 0)
        }):Play()

        for i, gift in ipairs(GIFTS) do
            local row = giftRows[i]
            if row then
                local done = State.Winter.Complete or (count >= i)
                row.Text = string.format("%s %d. %s's %s", done and "[OK]" or "[  ]", i, gift.Owner, gift.Name)
                row.TextColor3 = done and Theme.Success or Theme.TextSecondary
            end
        end
    end

    UIUpdaters.RefreshToggles = function()
        for _, fn in ipairs(toggleRefreshers) do
            pcall(fn)
        end
    end

    UIUpdaters.RefreshLogs = function()
        if not sg.Parent then return end
        local slice = {}
        for i = 1, math.min(5, #State.Logs) do
            table.insert(slice, State.Logs[i])
        end
        logBody.Text = table.concat(slice, "\n")
    end

    trackConn(minBtn.Activated:Connect(function()
        Settings.WindowMinimized = true
        saveSettings()
        mainFrame.Visible = false
        miniPill.Visible = true
    end))

    trackConn(expandBtn.Activated:Connect(function()
        Settings.WindowMinimized = false
        saveSettings()
        miniPill.Visible = false
        mainFrame.Visible = true
    end))

    trackConn(closeBtn.Activated:Connect(function()
        if type(_G[SCRIPT_KEY .. "_Cleanup"]) == "function" then
            _G[SCRIPT_KEY .. "_Cleanup"]()
        end
    end))

    UIUpdaters.RefreshStatus()
    UIUpdaters.RefreshProgress()
    UIUpdaters.RefreshLogs()
end

-- ============================================================================
-- Cleanup Registration
-- ============================================================================
_G[SCRIPT_KEY .. "_Cleanup"] = function()
    State.Running = false
    State.WorkerActive = false
    State.SessionGen = State.SessionGen + 1
    for _, conn in ipairs(Connections) do
        pcall(function() conn:Disconnect() end)
    end
    table.clear(Connections)
    if ScreenGuiRef and ScreenGuiRef.Parent then
        pcall(function() ScreenGuiRef:Destroy() end)
    end
    ScreenGuiRef = nil
end

-- ============================================================================
-- Entry Point
-- ============================================================================
buildNativeGUI()
addLog("Loaded Storage Hunters: Giftsplosion Free UGC Hub", "OK")

if State.Winter.Badge or refreshBadgeOwnership(true) then
    State.HasBadge = true
    setStatus("Completed", "Giftsplosion Badge already earned! Free UGC unlocked.")
    addLog("Giftsplosion Badge verified on account", "OK")
    if UIUpdaters.RefreshProgress then
        task.defer(UIUpdaters.RefreshProgress)
    end
elseif Settings.AutoGiftsplosion then
    startWorker()
end
