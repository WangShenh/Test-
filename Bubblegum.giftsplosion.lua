local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer

local NPC_POS = Vector3.new(87, 9, -29)
local HEIGHT_OFFSET = 2.0
local PRESENT_DELAY = 3
local GOLDEN_DELAY = 3
local GIVE_DELAY = 1
local TALK_WAIT = 8
local PRESENT_TOTAL = 15
local GOLDEN_NAMES = { "GoldenGift1", "GoldenGift2", "GoldenGift3" }

local questEnabled, questSid = false, 0

local Window = Rayfield:CreateWindow({
	Name = "Bubble Gum Simulator",
	LoadingTitle = "Bubble Gum Simulator",
	LoadingSubtitle = "Loading...",
	ConfigurationSaving = {
		Enabled = false
	},
	KeySystem = false
})

local MainTab = Window:CreateTab("Main", "house")

local state = {
	talk = "Waiting",
	present = "0/" .. PRESENT_TOTAL,
	golden = "0/3",
	give = "Waiting",
	back = "Waiting"
}

local function getContent()
	return table.concat({
		"1. Talk To Quest NPC : " .. state.talk,
		"2. Collect Present : " .. state.present,
		"3. Collect GoldenGift : " .. state.golden,
		"4. Give Present : " .. state.give,
		"5. TP Back & Talk NPC : " .. state.back
	}, "\n")
end

local Paragraph = MainTab:CreateParagraph({
	Title = "Quest Check",
	Content = getContent()
})

local function setState(key, value)
	state[key] = value
	Paragraph:Set({
		Title = "Quest Check",
		Content = getContent()
	})
end

local function isActive(sid)
	return questEnabled and questSid == sid
end

local function waitWithSid(delaySec, sid)
	local waitUntil = os.clock() + delaySec
	repeat
		task.wait(0.1)
	until not isActive(sid) or os.clock() >= waitUntil
end

local function getCharRig()
	local char = LocalPlayer.Character
	if not char then return nil end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hrp and hum and hum.Health > 0 then
		return hrp, hum
	end
	return nil
end

local function getObjectPosition(obj)
	if not obj or not obj.Parent then return nil end
	if obj:IsA("BasePart") then
		return obj.Position
	end
	if obj:IsA("Model") then
		return obj:GetPivot().Position
	end
	local part = obj:FindFirstChildWhichIsA("BasePart", true)
	return part and part.Position
end

local function teleport(pos)
	local hrp, hum = getCharRig()
	if not (hrp and hum) then return false end
	if hum.Sit then
		hum.Sit = false
	end
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
	hrp.CFrame = CFrame.new(pos + Vector3.new(0, HEIGHT_OFFSET, 0))
	return true
end

local function getPresents()
	local event = Workspace:FindFirstChild("RobloxEvent26")
	local folder = event and event:FindFirstChild("Presents")
	if not folder then return {} end

	local list = {}
	for _, child in ipairs(folder:GetChildren()) do
		if getObjectPosition(child) then
			table.insert(list, child)
		end
	end
	table.sort(list, function(a, b)
		return (tonumber(a.Name:match("%d+")) or math.huge) < (tonumber(b.Name:match("%d+")) or math.huge)
	end)
	while #list > PRESENT_TOTAL do
		table.remove(list)
	end
	return list
end

local function getGoldenGifts()
	local event = Workspace:FindFirstChild("RobloxEvent26")
	if not event then return {} end

	local list = {}
	for _, name in ipairs(GOLDEN_NAMES) do
		local obj = event:FindFirstChild(name)
		if obj and getObjectPosition(obj) then
			table.insert(list, obj)
		end
	end
	return list
end

local function getGiveTargets()
	local christmas = Workspace:FindFirstChild("Christmas26")
	local folder = christmas and christmas:FindFirstChild("GiveGifts")
	if not folder then return {} end

	local children = folder:GetChildren()
	table.sort(children, function(a, b)
		return (tonumber(a.Name) or math.huge) < (tonumber(b.Name) or math.huge)
	end)

	local list = {}
	for _, child in ipairs(children) do
		local activation = child:FindFirstChild("Activation")
		if activation and getObjectPosition(activation) then
			table.insert(list, activation)
		end
	end
	return list
end

local function talkToNpc(sid)
	if not teleport(NPC_POS) then return false end
	waitWithSid(1, sid)
	if not isActive(sid) then return false end

	local hrp = getCharRig()
	if not hrp then return false end

	local nearest, nearestDist = nil, 15
	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc:IsA("ProximityPrompt") and desc.Enabled then
			local pos = getObjectPosition(desc.Parent)
			if desc.Parent:IsA("Attachment") then
				pos = desc.Parent.WorldPosition
			end
			if pos then
				local dist = (pos - hrp.Position).Magnitude
				if dist < nearestDist then
					nearest, nearestDist = desc, dist
				end
			end
		end
	end

	if nearest then
		nearest:InputHoldBegin()
		task.wait(nearest.HoldDuration + 0.2)
		nearest:InputHoldEnd()
	end

	Rayfield:Notify({
		Title = "Quest NPC",
		Content = "Selesaikan dialog NPC",
		Duration = TALK_WAIT
	})
	waitWithSid(TALK_WAIT, sid)
	return isActive(sid)
end

local function visitAll(sid, getList, key, delaySec, total)
	local list = getList()
	local tries = 0
	while #list == 0 and tries < 20 and isActive(sid) do
		task.wait(0.5)
		list = getList()
		tries += 1
	end
	if #list == 0 then
		setState(key, "Object tidak ditemukan")
		return false
	end

	local goal = total or #list
	local done = 0
	for _, obj in ipairs(list) do
		if not isActive(sid) then return false end
		local pos = getObjectPosition(obj)
		if pos and teleport(pos) then
			waitWithSid(delaySec, sid)
			if not isActive(sid) then return false end
			done += 1
			setState(key, done .. "/" .. goal)
		end
	end

	if done < goal then
		setState(key, done .. "/" .. goal .. " (Belum lengkap)")
		return false
	end

	setState(key, done .. "/" .. goal .. " (Done)")
	return true
end

local function runQuest(sid)
	setState("talk", "Proses...")
	setState("present", "0/" .. PRESENT_TOTAL)
	setState("golden", "0/3")
	setState("give", "Waiting")
	setState("back", "Waiting")

	if not talkToNpc(sid) then return end
	setState("talk", "Done")

	if not visitAll(sid, getPresents, "present", PRESENT_DELAY, PRESENT_TOTAL) then return end
	if not visitAll(sid, getGoldenGifts, "golden", GOLDEN_DELAY, #GOLDEN_NAMES) then return end
	if not visitAll(sid, getGiveTargets, "give", GIVE_DELAY) then return end

	setState("back", "Proses...")
	if not talkToNpc(sid) then return end
	setState("back", "Done")
end

MainTab:CreateToggle({
	Name = "Auto Quest",
	CurrentValue = false,
	Flag = "AutoQuest",
	Callback = function(value)
		questEnabled = value == true
		questSid += 1
		if questEnabled then
			task.spawn(runQuest, questSid)
		end
	end
})
