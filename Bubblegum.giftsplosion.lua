local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer

local ZenithUI = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/JustAScriptAoi/TestOnly/refs/heads/LOL/ZenithLibrary.lua"
))()

local Window = ZenithUI:CreateWindow({
    Title = "Bubblegum Simulator X Giftsplosion",
    Icon = "snowflake",
    Author = "Ryuu/FhriiX7",
    Theme = "NewYear",
    Size = UDim2.fromOffset(520, 420)
})

local Main = Window:CreateTab({ Title = "Main", Icon = "snowflake" })

local collecting = false
local giving = false
local COLLECT_DELAY = 1.1

local function getRoot()
    local char = LocalPlayer.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function getPos(obj)
    if obj:IsA("BasePart") then
        return obj.Position
    elseif obj:IsA("Model") then
        return obj:GetPivot().Position
    end
end

local function firePrompts(obj)
    if not fireproximityprompt then return end
    for _, d in ipairs(obj:GetDescendants()) do
        if d:IsA("ProximityPrompt") then
            fireproximityprompt(d)
        end
    end
    if obj:IsA("ProximityPrompt") then
        fireproximityprompt(obj)
    end
end

local function teleportTo(obj)
    local root = getRoot()
    local pos = getPos(obj)
    if not root or not pos then return end
    root.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
    root.AssemblyLinearVelocity = Vector3.zero
    task.wait(0.1)
    firePrompts(obj)
    task.wait(0.1)
end

local function collectPresents()
    local event = workspace:FindFirstChild("RobloxEvent26")
    if not event then return end
    local presents = event:FindFirstChild("Presents")
    if presents then
        for i = 1, 20 do
            if not collecting then return end
            local p = presents:FindFirstChild("Present" .. i)
            if p then teleportTo(p) end
        end
    end
    for i = 1, 3 do
        if not collecting then return end
        local g = event:FindFirstChild("GoldenGift" .. i)
        if g then teleportTo(g) end
    end
end

local function givePresents()
    local xmas = workspace:FindFirstChild("Christmas26")
    local give = xmas and xmas:FindFirstChild("GiveGifts")
    if not give then return end
    local list = give:GetChildren()
    table.sort(list, function(a, b)
        return (tonumber(a.Name) or math.huge) < (tonumber(b.Name) or math.huge)
    end)
    for _, v in ipairs(list) do
        if not giving then return end
        local target = v:FindFirstChild("Activation") or v
        teleportTo(target)
    end
end

Main:CreateToggle({
    Title = "Auto Collect Present",
    Default = false,
    Callback = function(state)
        collecting = state
        if state then
            task.spawn(function()
                while collecting do
                    collectPresents()
                    task.wait(COLLECT_DELAY)
                end
            end)
        end
    end
})

Main:CreateToggle({
    Title = "Auto Give Present",
    Default = false,
    Callback = function(state)
        giving = state
        if state then
            task.spawn(function()
                while giving do
                    givePresents()
                    task.wait()
                end
            end)
        end
    end
})
