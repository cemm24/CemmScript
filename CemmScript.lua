local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local VirtualUser = game:GetService("VirtualUser")
local ChatService = game:GetService("Chat")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local OldUI = PlayerGui:FindFirstChild("CemmScriptUI")
if OldUI then OldUI:Destroy() end

local Config = {
	PlayerESP = false,
	PlayerColor = "Merah",
	World = {
		Item = false,
		Chest = false,
		Vehicle = false,
		NPC = false,
		Objective = false,
		LootRarity = false
	}
}

local ColorMap = {
	Merah = Color3.fromRGB(239, 68, 68),
	Putih = Color3.fromRGB(248, 250, 252),
	Unggu = Color3.fromRGB(168, 85, 247)
}

local RarityMap = {
	Common = Color3.fromRGB(209, 213, 219),
	Uncommon = Color3.fromRGB(74, 222, 128),
	Rare = Color3.fromRGB(56, 189, 248),
	Epic = Color3.fromRGB(192, 132, 252),
	Legendary = Color3.fromRGB(250, 204, 21),
	Mythic = Color3.fromRGB(244, 63, 94)
}

local PlayerConfig = {
	Noclip = false,
	Walkspeed = false,
	WalkspeedValue = 16,
	JumpPower = false,
	JumpPowerValue = 50,
	Fly = false,
	FlySpeedValue = 50,
	TPTools = false
}

local TrollConfig = {
	TargetPlayer = nil,
	TargetActive = false,
	Bang = false,
	Fling = false,
	FlingPowerValue = 250,
	Spin = false,
	Headsit = false,
	Orbit = false
}

local MiscConfig = {
	Fullbright = false,
	Nofog = false,
	Antiidle = false,
	Vsay = false,
	Maxzoom = false,
	Antilag = false
}

local DefaultMovement = {
	WalkSpeed = 16,
	JumpPower = 50,
	UseJumpPower = true
}

local PlayerCache = {}
local WorldCache = {}

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CemmScriptUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

local function createCorner(parent, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
	return corner
end

local function createStroke(parent, color, thickness)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = thickness
	stroke.Parent = parent
	return stroke
end

local function makeDraggable(handle, target)
	local dragging = false
	local dragStart = Vector2.zero
	local startPosition = target.Position
	local wasDragged = false

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			wasDragged = false
			dragStart = input.Position
			startPosition = target.Position
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then
			local delta = input.Position - dragStart
			if delta.Magnitude > 7 then
				wasDragged = true
			end
			target.Position = UDim2.new(
				startPosition.X.Scale,
				startPosition.X.Offset + delta.X,
				startPosition.Y.Scale,
				startPosition.Y.Offset + delta.Y
			)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	return function()
		return wasDragged
	end
end

-- ==========================================
-- LOGO 3x3 + PANEL UTAMA
-- ==========================================
local LogoHolder = Instance.new("Frame")
LogoHolder.Name = "LogoHolder"
LogoHolder.Size = UDim2.fromOffset(66, 74)
LogoHolder.Position = UDim2.new(0, 20, 0.5, -37)
LogoHolder.BackgroundTransparency = 1
LogoHolder.Active = true
LogoHolder.Parent = ScreenGui

local LogoButton = Instance.new("TextButton")
LogoButton.Name = "LogoButton"
LogoButton.Size = UDim2.fromOffset(52, 52)
LogoButton.Position = UDim2.new(0.5, -26, 0, 0)
LogoButton.BackgroundColor3 = Color3.new(0, 0, 0)
LogoButton.BorderSizePixel = 0
LogoButton.AutoButtonColor = false
LogoButton.Active = true
LogoButton.Text = ""
LogoButton.Parent = LogoHolder
createCorner(LogoButton, 8)
createStroke(LogoButton, Color3.fromRGB(75, 75, 75), 1.2)

local Grid = Instance.new("UIGridLayout")
Grid.CellSize = UDim2.fromOffset(14, 14)
Grid.CellPadding = UDim2.fromOffset(2, 2)
Grid.HorizontalAlignment = Enum.HorizontalAlignment.Center
Grid.VerticalAlignment = Enum.VerticalAlignment.Center
Grid.Parent = LogoButton

for i = 1, 9 do
	local cell = Instance.new("Frame")
	cell.Name = "Cell_" .. tostring(i)
	cell.BackgroundColor3 = Color3.fromRGB(16, 16, 16)
	cell.BorderSizePixel = 0
	cell.Active = false
	cell.Parent = LogoButton
	createCorner(cell, 3)
	createStroke(cell, Color3.fromRGB(55, 55, 55), 0.8)
end

local LogoText = Instance.new("TextLabel")
LogoText.Name = "LogoText"
LogoText.Size = UDim2.new(1, 10, 0, 18)
LogoText.Position = UDim2.new(0, -5, 0, 54)
LogoText.BackgroundColor3 = Color3.new(0, 0, 0)
LogoText.BackgroundTransparency = 0.25
LogoText.Text = "Cemm Script"
LogoText.TextColor3 = Color3.new(1, 1, 1)
LogoText.Font = Enum.Font.Fondamento
LogoText.TextSize = 11
LogoText.ZIndex = 5
LogoText.Parent = LogoHolder
createCorner(LogoText, 4)

local Panel = Instance.new("Frame")
Panel.Name = "MainPanel"
Panel.Size = UDim2.fromOffset(320, 335)
Panel.Position = UDim2.new(0.5, -160, 0.5, -167)
Panel.BackgroundColor3 = Color3.new(0, 0, 0)
Panel.BorderSizePixel = 0
Panel.Active = true
Panel.Visible = false
Panel.Parent = ScreenGui
createCorner(Panel, 10)
createStroke(Panel, Color3.fromRGB(60, 60, 60), 1.2)

local wasLogoDragged = makeDraggable(LogoButton, LogoHolder)
makeDraggable(Panel, Panel)

LogoButton.MouseButton1Click:Connect(function()
	if wasLogoDragged() then return end
	Panel.Visible = not Panel.Visible
end)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -20, 0, 26)
Title.Position = UDim2.fromOffset(10, 5)
Title.BackgroundTransparency = 1
Title.Text = "Cemm Script"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.Parent = Panel

local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, -20, 0, 28)
TabBar.Position = UDim2.fromOffset(10, 34)
TabBar.BackgroundTransparency = 1
TabBar.ClipsDescendants = true
TabBar.Parent = Panel

local TabLayout = Instance.new("UIGridLayout")
TabLayout.CellSize = UDim2.new(0.2, -4, 1, 0)
TabLayout.CellPadding = UDim2.fromOffset(4, 0)
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.SortOrder = Enum.SortOrder.LayoutOrder
TabLayout.Parent = TabBar

local Tabs = {}
local Pages = {}

local function createTab(name, order)
	local button = Instance.new("TextButton")
	button.LayoutOrder = order or 1
	button.Text = name
	button.Font = Enum.Font.GothamBold
	button.TextSize = 9
	button.TextColor3 = Color3.new(1, 1, 1)
	button.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
	button.Parent = TabBar
	createCorner(button, 6)
	createStroke(button, Color3.fromRGB(65, 65, 65), 1)
	Tabs[name] = button
	return button
end

local function createPage(name)
	local page = Instance.new("ScrollingFrame")
	page.Name = name
	page.Size = UDim2.new(1, -20, 1, -76)
	page.Position = UDim2.fromOffset(10, 68)
	page.BackgroundTransparency = 1
	page.ScrollBarThickness = 3
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.CanvasSize = UDim2.new()
	page.Visible = false
	page.Parent = Panel

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = page

	Pages[name] = page
	return page
end

createTab("Visual", 1)
createTab("Player", 2)
createTab("Teleport", 3)
createTab("Troll", 4)
createTab("Misc", 5)

local VisualPage = createPage("Visual")
local PlayerPage = createPage("Player")
local TeleportPage = createPage("Teleport")
local TrollPage = createPage("Troll")
local MiscPage = createPage("Misc")

local rebuildPlayerList
local rebuildTrollTargetList

local function showTab(name)
	for tabName, page in pairs(Pages) do
		local active = (tabName == name)
		page.Visible = active
		local btn = Tabs[tabName]
		if btn then
			btn.BackgroundColor3 = active and Color3.fromRGB(20, 65, 35) or Color3.fromRGB(24, 24, 24)
		end
	end
	if name == "Teleport" and rebuildPlayerList then
		rebuildPlayerList()
	elseif name == "Troll" and rebuildTrollTargetList then
		rebuildTrollTargetList()
	end
end

for tabName, btn in pairs(Tabs) do
	btn.MouseButton1Click:Connect(function()
		showTab(tabName)
	end)
end

local function createButton(parent, text)
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(1, -4, 0, 30)
	button.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
	button.TextColor3 = Color3.new(1, 1, 1)
	button.Font = Enum.Font.GothamBold
	button.TextSize = 11
	button.Text = text
	button.Parent = parent
	createCorner(button, 7)
	createStroke(button, Color3.fromRGB(65, 65, 65), 1)
	return button
end

local function createInput(parent, placeholder, value)
	local box = Instance.new("TextBox")
	box.Size = UDim2.new(1, -4, 0, 30)
	box.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
	box.TextColor3 = Color3.new(1, 1, 1)
	box.PlaceholderText = placeholder
	box.Text = tostring(value)
	box.ClearTextOnFocus = false
	box.Font = Enum.Font.Gotham
	box.TextSize = 11
	box.Parent = parent
	createCorner(box, 7)
	createStroke(box, Color3.fromRGB(65, 65, 65), 1)
	return box
end

local function createSectionLabel(parent, text, order)
	local lbl = Instance.new("TextLabel")
	lbl.LayoutOrder = order or 0
	lbl.Size = UDim2.new(1, -4, 0, 20)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = Color3.fromRGB(180, 180, 180)
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 11
	lbl.Parent = parent
	return lbl
end

local function updateButton(button, label, enabled)
	button.Text = label .. ": " .. (enabled and "ON" or "OFF")
	button.BackgroundColor3 = enabled
		and Color3.fromRGB(20, 65, 35)
		or Color3.fromRGB(24, 24, 24)
end

local function getCharacter()
	local character = LocalPlayer.Character
	if not character then return nil, nil, nil end

	return character,
		character:FindFirstChildOfClass("Humanoid"),
		character:FindFirstChild("HumanoidRootPart")
end

local function getDistance(targetPos)
	local _, _, myRoot = getCharacter()
	if not myRoot or not targetPos then
		return "?"
	end
	return tostring(math.floor((myRoot.Position - targetPos).Magnitude)) .. " studs"
end

-- ==========================================
-- PLAYER ESP
-- ==========================================
local function clearPlayer(plr)
	local data = PlayerCache[plr]
	if not data then return end

	if data.Highlight then data.Highlight:Destroy() end
	if data.Billboard then data.Billboard:Destroy() end

	PlayerCache[plr] = nil
end

local function setupPlayer(plr)
	if plr == LocalPlayer then return end

	local function setupCharacter(character)
		clearPlayer(plr)

		if not Config.PlayerESP then return end

		local root = character:WaitForChild("HumanoidRootPart", 5)
		if not root or not character.Parent then return end

		local color = ColorMap[Config.PlayerColor] or ColorMap.Merah

		local highlight = Instance.new("Highlight")
		highlight.Adornee = character
		highlight.FillColor = color
		highlight.OutlineColor = color
		highlight.FillTransparency = 0.65
		highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		highlight.Parent = character

		local billboard = Instance.new("BillboardGui")
		billboard.Size = UDim2.fromOffset(150, 26)
		billboard.StudsOffset = Vector3.new(0, 3, 0)
		billboard.AlwaysOnTop = true
		billboard.Adornee = root
		billboard.Parent = root

		local label = Instance.new("TextLabel")
		label.Name = "Label"
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundColor3 = Color3.new(0, 0, 0)
		label.BackgroundTransparency = 0.35
		label.TextColor3 = color
		label.Font = Enum.Font.GothamBold
		label.TextSize = 11
		label.Parent = billboard
		createCorner(label, 5)

		PlayerCache[plr] = {
			Highlight = highlight,
			Billboard = billboard,
			Label = label,
			Character = character,
			Root = root
		}
	end

	plr.CharacterAdded:Connect(setupCharacter)

	if plr.Character then
		task.spawn(setupCharacter, plr.Character)
	end
end

local ColorButtons = {}

local function refreshPlayerUI()
	for name, button in pairs(ColorButtons) do
		local active = Config.PlayerColor == name
		button.BackgroundColor3 = active and ColorMap[name] or Color3.fromRGB(24, 24, 24)
		button.TextColor3 = (active and name == "Putih") and Color3.new(0, 0, 0) or Color3.new(1, 1, 1)
	end
end

local PlayerButton = createButton(VisualPage, "ESP Player: OFF")
local ColorRow = Instance.new("Frame")
ColorRow.Size = UDim2.new(1, -4, 0, 28)
ColorRow.BackgroundTransparency = 1
ColorRow.Parent = VisualPage

local ColorGrid = Instance.new("UIGridLayout")
ColorGrid.CellSize = UDim2.new(0.333, -4, 1, 0)
ColorGrid.CellPadding = UDim2.fromOffset(6, 0)
ColorGrid.Parent = ColorRow

for _, name in ipairs({"Merah", "Putih", "Unggu"}) do
	local button = Instance.new("TextButton")
	button.Text = name
	button.Font = Enum.Font.GothamBold
	button.TextSize = 10
	button.TextColor3 = Color3.new(1, 1, 1)
	button.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
	button.Parent = ColorRow
	createCorner(button, 6)
	createStroke(button, ColorMap[name], 1)

	ColorButtons[name] = button

	button.MouseButton1Click:Connect(function()
		Config.PlayerColor = name

		for _, data in pairs(PlayerCache) do
			if data.Highlight then
				data.Highlight.FillColor = ColorMap[name]
				data.Highlight.OutlineColor = ColorMap[name]
			end
			if data.Label then
				data.Label.TextColor3 = ColorMap[name]
			end
		end

		refreshPlayerUI()
	end)
end

PlayerButton.MouseButton1Click:Connect(function()
	Config.PlayerESP = not Config.PlayerESP
	updateButton(PlayerButton, "ESP Player", Config.PlayerESP)

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			if Config.PlayerESP then
				setupPlayer(plr)
			else
				clearPlayer(plr)
			end
		end
	end
end)

-- ==========================================
-- WORLD ESP + LOOT RARITY
-- ==========================================
local function isPlayerCharacter(model)
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character == model then
			return true
		end
	end
	return false
end

local function isAnyPlayerCharacterDescendant(obj)
	if not obj then return false end
	for _, plr in ipairs(Players:GetPlayers()) do
		local char = plr.Character
		if char and (obj == char or obj:IsDescendantOf(char)) then
			return true
		end
	end
	local myChar = LocalPlayer.Character
	if myChar and (obj == myChar or obj:IsDescendantOf(myChar)) then
		return true
	end
	return false
end

local function getRarity(obj)
	local attr = obj:GetAttribute("Rarity") or obj:GetAttribute("Tier")
	if type(attr) == "string" then
		for rName, rCol in pairs(RarityMap) do
			if string.lower(attr) == string.lower(rName) then
				return rName, rCol
			end
		end
	end

	local n = string.lower(obj.Name)
	if string.find(n, "mythic") then return "Mythic", RarityMap.Mythic end
	if string.find(n, "legendary") then return "Legendary", RarityMap.Legendary end
	if string.find(n, "epic") then return "Epic", RarityMap.Epic end
	if string.find(n, "rare") then return "Rare", RarityMap.Rare end
	if string.find(n, "uncommon") then return "Uncommon", RarityMap.Uncommon end
	return "Common", RarityMap.Common
end

local function getWorldCategory(obj)
	local attrCat = obj:GetAttribute("CemmCategory")
	if type(attrCat) == "string" and Config.World[attrCat] ~= nil then
		return attrCat
	end

	local n = string.lower(obj.Name)
	if obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid") and not isPlayerCharacter(obj) then
		return "NPC"
	end
	if string.find(n, "chest") or string.find(n, "crate") or string.find(n, "lootbox") then
		return "Chest"
	end
	if string.find(n, "vehicle") or string.find(n, "car") or string.find(n, "truck") or string.find(n, "bike") or string.find(n, "boat")
		or (obj:IsA("Model") and obj:FindFirstChildWhichIsA("VehicleSeat", true) ~= nil) then
		return "Vehicle"
	end
	if string.find(n, "objective") or string.find(n, "quest") or string.find(n, "target") or string.find(n, "mission") then
		return "Objective"
	end
	if obj:IsA("Tool") or string.find(n, "item") or string.find(n, "loot") or string.find(n, "pickup") or string.find(n, "key") or string.find(n, "gem") or string.find(n, "coin") then
		return "Item"
	end
	return nil
end

local function getAdornee(obj)
	if obj:IsA("BasePart") then
		return obj
	elseif obj:IsA("Model") then
		return obj.PrimaryPart or obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChildWhichIsA("BasePart", true)
	elseif obj:IsA("Tool") then
		return obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart", true)
	end
	return nil
end

local function clearWorld(obj)
	local billboard = WorldCache[obj]
	if billboard then
		billboard:Destroy()
		WorldCache[obj] = nil
	end
end

local function clearAllWorld()
	for obj in pairs(WorldCache) do
		clearWorld(obj)
	end
end

local function syncWorld(obj, category)
	if not obj or not obj.Parent then
		clearWorld(obj)
		return
	end

	category = category or getWorldCategory(obj)
	if not category then
		clearWorld(obj)
		return
	end

	local enabled = Config.World[category]
		or ((category == "Item" or category == "Chest") and Config.World.LootRarity)

	if not enabled then
		clearWorld(obj)
		return
	end

	local part = getAdornee(obj)
	if not part or not part.Parent then
		clearWorld(obj)
		return
	end

	local color = Color3.new(1, 1, 1)
	local text = category .. ": " .. obj.Name

	if category == "Item" then
		color = Color3.fromRGB(56, 189, 248)
	elseif category == "Chest" then
		color = Color3.fromRGB(250, 204, 21)
	elseif category == "Vehicle" then
		color = Color3.fromRGB(74, 222, 128)
	elseif category == "NPC" then
		color = Color3.fromRGB(251, 146, 60)
	elseif category == "Objective" then
		color = Color3.fromRGB(244, 114, 182)
	end

	if (category == "Item" or category == "Chest") and Config.World.LootRarity then
		local rName, rCol = getRarity(obj)
		color = rCol
		text = text .. " [" .. rName .. "]"
	end

	text = text .. " (" .. getDistance(part.Position) .. ")"

	local billboard = WorldCache[obj]
	if not billboard then
		billboard = Instance.new("BillboardGui")
		billboard.Name = "CemmWorldESP"
		billboard.Size = UDim2.fromOffset(175, 24)
		billboard.StudsOffset = Vector3.new(0, 2.2, 0)
		billboard.AlwaysOnTop = true
		billboard.Adornee = part
		billboard.Parent = part

		local label = Instance.new("TextLabel")
		label.Name = "Label"
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundColor3 = Color3.new(0, 0, 0)
		label.BackgroundTransparency = 0.35
		label.Font = Enum.Font.GothamBold
		label.TextSize = 10
		label.Parent = billboard
		createCorner(label, 5)

		WorldCache[obj] = billboard
	end

	billboard.Adornee = part

	local label = billboard:FindFirstChild("Label")
	if label then
		label.Text = text
		label.TextColor3 = color
	end
end

local function hasAnyWorldEnabled()
	local w = Config.World
	return w.Item or w.Chest or w.Vehicle or w.NPC or w.Objective or w.LootRarity
end

local function scanWorldOnce()
	if not hasAnyWorldEnabled() then
		clearAllWorld()
		return
	end

	local valid = {}
	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc:IsA("Model") or desc:IsA("Tool") or desc:IsA("BasePart") then
			local cat = getWorldCategory(desc)
			if cat then
				local active = Config.World[cat] or ((cat == "Item" or cat == "Chest") and Config.World.LootRarity)
				if active then
					valid[desc] = cat
					syncWorld(desc, cat)
				end
			end
		end
	end

	for obj in pairs(WorldCache) do
		if not valid[obj] then
			clearWorld(obj)
		end
	end
end

local function createWorldToggle(key, label)
	local button = createButton(VisualPage, label .. ": OFF")

	button.MouseButton1Click:Connect(function()
		Config.World[key] = not Config.World[key]
		updateButton(button, label, Config.World[key])
		scanWorldOnce()
	end)
end

createWorldToggle("Item", "Item ESP")
createWorldToggle("Chest", "Chest ESP")
createWorldToggle("Vehicle", "Vehicle ESP")
createWorldToggle("NPC", "NPC ESP")
createWorldToggle("Objective", "Objective ESP")
createWorldToggle("LootRarity", "Loot Rarity")

-- ==========================================
-- PLAYER MOVEMENT
-- ==========================================
local function captureDefaults(humanoid)
	if not humanoid then return end
	DefaultMovement.UseJumpPower = humanoid.UseJumpPower
	if humanoid.WalkSpeed > 0 and not PlayerConfig.Walkspeed then
		DefaultMovement.WalkSpeed = humanoid.WalkSpeed
	end
	if humanoid.JumpPower > 0 and not PlayerConfig.JumpPower then
		DefaultMovement.JumpPower = humanoid.JumpPower
	end
end

local NoclipButton = createButton(PlayerPage, "Noclip: OFF")
local FlingAutoNoclip = false
local NoclipBeforeFling = false

local function setNoclipState(enabled, fromFling)
	PlayerConfig.Noclip = enabled
	updateButton(NoclipButton, "Noclip", PlayerConfig.Noclip)
	if not fromFling then
		FlingAutoNoclip = false
	end
end

NoclipButton.MouseButton1Click:Connect(function()
	setNoclipState(not PlayerConfig.Noclip, false)
end)

local WalkspeedButton = createButton(PlayerPage, "Walkspeed: OFF")
local WalkspeedInput = createInput(PlayerPage, "Walkspeed value", 16)

WalkspeedInput.FocusLost:Connect(function()
	local value = tonumber(WalkspeedInput.Text)
	if value then
		PlayerConfig.WalkspeedValue = math.clamp(value, 0, 200)
	end
	WalkspeedInput.Text = tostring(PlayerConfig.WalkspeedValue)
end)

WalkspeedButton.MouseButton1Click:Connect(function()
	PlayerConfig.Walkspeed = not PlayerConfig.Walkspeed
	updateButton(WalkspeedButton, "Walkspeed", PlayerConfig.Walkspeed)
	if not PlayerConfig.Walkspeed then
		local _, humanoid = getCharacter()
		if humanoid then
			humanoid.WalkSpeed = DefaultMovement.WalkSpeed
		end
	end
end)

local JumpButton = createButton(PlayerPage, "Jump Power: OFF")
local JumpInput = createInput(PlayerPage, "Jump power value", 50)

JumpInput.FocusLost:Connect(function()
	local value = tonumber(JumpInput.Text)
	if value then
		PlayerConfig.JumpPowerValue = math.clamp(value, 0, 200)
	end
	JumpInput.Text = tostring(PlayerConfig.JumpPowerValue)
end)

JumpButton.MouseButton1Click:Connect(function()
	PlayerConfig.JumpPower = not PlayerConfig.JumpPower
	updateButton(JumpButton, "Jump Power", PlayerConfig.JumpPower)
	if not PlayerConfig.JumpPower then
		local _, humanoid = getCharacter()
		if humanoid then
			humanoid.UseJumpPower = DefaultMovement.UseJumpPower
			humanoid.JumpPower = DefaultMovement.JumpPower
		end
	end
end)

local FlyButton = createButton(PlayerPage, "Fly: OFF")
local FlySpeedInput = createInput(PlayerPage, "Fly speed value", 50)

FlySpeedInput.FocusLost:Connect(function()
	local value = tonumber(FlySpeedInput.Text)
	if value then
		PlayerConfig.FlySpeedValue = math.clamp(value, 1, 500)
	end
	FlySpeedInput.Text = tostring(PlayerConfig.FlySpeedValue)
end)

local FlyConnection
local FlyVelocity
local FlyGyro

local function stopFly()
	if FlyConnection then
		FlyConnection:Disconnect()
		FlyConnection = nil
	end

	if FlyVelocity then
		FlyVelocity:Destroy()
		FlyVelocity = nil
	end

	if FlyGyro then
		FlyGyro:Destroy()
		FlyGyro = nil
	end

	local _, humanoid = getCharacter()
	if humanoid then
		humanoid.PlatformStand = false
		humanoid.AutoRotate = true
	end
end

local function startFly()
	stopFly()
	local _, humanoid, root = getCharacter()
	if not humanoid or not root then return end

	FlyVelocity = Instance.new("BodyVelocity")
	FlyVelocity.MaxForce = Vector3.new(1e5, 1e5, 1e5)
	FlyVelocity.Velocity = Vector3.zero
	FlyVelocity.Parent = root

	FlyGyro = Instance.new("BodyGyro")
	FlyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
	FlyGyro.P = 10000
	FlyGyro.D = 500
	FlyGyro.CFrame = root.CFrame
	FlyGyro.Parent = root

	humanoid.PlatformStand = true
	humanoid.AutoRotate = false

	FlyConnection = RunService.RenderStepped:Connect(function()
		local char, hum, hrp = getCharacter()
		if not char or not hum or not hrp or not hrp.Parent then
			stopFly()
			return
		end

		local camera = Workspace.CurrentCamera
		if not camera then return end

		local flySpeed = PlayerConfig.FlySpeedValue
		local moveDir = hum.MoveDirection
		local velocity = Vector3.zero

		if moveDir.Magnitude > 0.05 then
			local forward = camera.CFrame.LookVector
			local right = camera.CFrame.RightVector

			local forwardFlat = Vector3.new(forward.X, 0, forward.Z)
			if forwardFlat.Magnitude > 0.001 then
				forwardFlat = forwardFlat.Unit
			end

			local rightFlat = Vector3.new(right.X, 0, right.Z)
			if rightFlat.Magnitude > 0.001 then
				rightFlat = rightFlat.Unit
			end

			local forwardAmount = moveDir:Dot(forwardFlat)
			local rightAmount = moveDir:Dot(rightFlat)

			local aimDir = (camera.CFrame.LookVector * forwardAmount + rightFlat * rightAmount)
			if aimDir.Magnitude > 0.001 then
				velocity = aimDir.Unit * flySpeed
			end
		end

		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
			velocity += Vector3.new(0, flySpeed, 0)
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
			velocity -= Vector3.new(0, flySpeed, 0)
		end

		FlyVelocity.Velocity = velocity

		local lookPos = hrp.Position + camera.CFrame.LookVector
		FlyGyro.CFrame = CFrame.lookAt(hrp.Position, lookPos)
	end)
end

FlyButton.MouseButton1Click:Connect(function()
	PlayerConfig.Fly = not PlayerConfig.Fly

	if PlayerConfig.Fly then
		startFly()
	else
		stopFly()
	end

	updateButton(FlyButton, "Fly", PlayerConfig.Fly)
end)

-- ==========================================
-- TELEPORT (TP TOOLS + GOTO PLAYER)
-- ==========================================
local TPButton = createButton(TeleportPage, "TP Tools: OFF")
TPButton.LayoutOrder = 1
local TPTool

local function removeTPTool()
	if TPTool then
		TPTool:Destroy()
		TPTool = nil
	end
	if LocalPlayer.Character then
		local equipped = LocalPlayer.Character:FindFirstChild("Cemm TP Tool")
		if equipped then equipped:Destroy() end
	end
	local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
	if backpack then
		local inPack = backpack:FindFirstChild("Cemm TP Tool")
		if inPack then inPack:Destroy() end
	end
end

local function createTPTool()
	removeTPTool()

	local tool = Instance.new("Tool")
	tool.Name = "Cemm TP Tool"
	tool.RequiresHandle = false
	tool.CanBeDropped = false

	tool.Activated:Connect(function()
		local mouse = LocalPlayer:GetMouse()
		local _, _, root = getCharacter()

		if root and mouse and mouse.Hit then
			root.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 4, 0))
		end
	end)

	local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
	if backpack then
		tool.Parent = backpack
	end
	TPTool = tool
end

TPButton.MouseButton1Click:Connect(function()
	PlayerConfig.TPTools = not PlayerConfig.TPTools
	if PlayerConfig.TPTools then
		createTPTool()
	else
		removeTPTool()
	end
	updateButton(TPButton, "TP Tools", PlayerConfig.TPTools)
end)

createSectionLabel(TeleportPage, "Goto Player", 2)

local RefreshTPBtn = createButton(TeleportPage, "Scan Server Players")
RefreshTPBtn.LayoutOrder = 3

local PlayerListHolder = Instance.new("Frame")
PlayerListHolder.Name = "GotoPlayerList"
PlayerListHolder.LayoutOrder = 4
PlayerListHolder.Size = UDim2.new(1, -4, 0, 0)
PlayerListHolder.AutomaticSize = Enum.AutomaticSize.Y
PlayerListHolder.BackgroundTransparency = 1
PlayerListHolder.Parent = TeleportPage

local PlayerListLayout = Instance.new("UIListLayout")
PlayerListLayout.Padding = UDim.new(0, 5)
PlayerListLayout.Parent = PlayerListHolder

local function isPlayerStillInServer(plr)
	return plr and plr.Parent == Players
end

local function teleportToPlayer(plr)
	if not isPlayerStillInServer(plr) then
		if rebuildPlayerList then rebuildPlayerList() end
		return
	end

	local targetChar = plr.Character
	local targetHRP = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
	local _, _, myHRP = getCharacter()

	if targetHRP and targetHRP.Parent and myHRP and myHRP.Parent then
		myHRP.CFrame = targetHRP.CFrame * CFrame.new(0, 0, 3) + Vector3.new(0, 1, 0)
	end
end

rebuildPlayerList = function()
	for _, child in ipairs(PlayerListHolder:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end

	local foundAny = false
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and isPlayerStillInServer(plr) then
			foundAny = true
			local targetHRP = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
			local distText = targetHRP and (" [" .. getDistance(targetHRP.Position) .. "]") or " [No Char]"

			local pBtn = Instance.new("TextButton")
			pBtn.Size = UDim2.new(1, 0, 0, 28)
			pBtn.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
			pBtn.TextColor3 = Color3.new(1, 1, 1)
			pBtn.Font = Enum.Font.GothamBold
			pBtn.TextSize = 10
			pBtn.Text = "Goto: " .. plr.DisplayName .. distText
			pBtn.Parent = PlayerListHolder
			createCorner(pBtn, 6)
			createStroke(pBtn, Color3.fromRGB(65, 65, 65), 1)

			pBtn.MouseButton1Click:Connect(function()
				teleportToPlayer(plr)
			end)
		end
	end

	if not foundAny then
		local emptyLbl = Instance.new("TextLabel")
		emptyLbl.Size = UDim2.new(1, 0, 0, 26)
		emptyLbl.BackgroundColor3 = Color3.fromRGB(16, 16, 16)
		emptyLbl.TextColor3 = Color3.fromRGB(150, 150, 150)
		emptyLbl.Font = Enum.Font.Gotham
		emptyLbl.TextSize = 10
		emptyLbl.Text = "Tiada pemain lain dalam server"
		emptyLbl.Parent = PlayerListHolder
		createCorner(emptyLbl, 6)
	end
end

RefreshTPBtn.MouseButton1Click:Connect(function()
	rebuildPlayerList()
end)

-- ==========================================
-- TROLL (TARGET ON/OFF + 5 FITUR)
-- ==========================================
createSectionLabel(TrollPage, "Target Player", 1)

local TargetToggleBtn = createButton(TrollPage, "Target Lock: OFF")
TargetToggleBtn.LayoutOrder = 2

local SelectedTargetLabel = Instance.new("TextLabel")
SelectedTargetLabel.LayoutOrder = 3
SelectedTargetLabel.Size = UDim2.new(1, -4, 0, 24)
SelectedTargetLabel.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
SelectedTargetLabel.TextColor3 = Color3.fromRGB(248, 113, 113)
SelectedTargetLabel.Font = Enum.Font.GothamBold
SelectedTargetLabel.TextSize = 10
SelectedTargetLabel.Text = "Target: Belum dipilih"
SelectedTargetLabel.Parent = TrollPage
createCorner(SelectedTargetLabel, 6)

local TrollTargetHolder = Instance.new("Frame")
TrollTargetHolder.LayoutOrder = 4
TrollTargetHolder.Size = UDim2.new(1, -4, 0, 0)
TrollTargetHolder.AutomaticSize = Enum.AutomaticSize.Y
TrollTargetHolder.BackgroundTransparency = 1
TrollTargetHolder.Parent = TrollPage

local TrollTargetLayout = Instance.new("UIListLayout")
TrollTargetLayout.Padding = UDim.new(0, 4)
TrollTargetLayout.Parent = TrollTargetHolder

local function updateTargetUI()
	updateButton(TargetToggleBtn, "Target Lock", TrollConfig.TargetActive)
	if TrollConfig.TargetPlayer and isPlayerStillInServer(TrollConfig.TargetPlayer) then
		SelectedTargetLabel.Text = "Target: " .. TrollConfig.TargetPlayer.DisplayName
		SelectedTargetLabel.TextColor3 = TrollConfig.TargetActive and Color3.fromRGB(74, 222, 128) or Color3.fromRGB(250, 204, 21)
	else
		TrollConfig.TargetPlayer = nil
		TrollConfig.TargetActive = false
		updateButton(TargetToggleBtn, "Target Lock", false)
		SelectedTargetLabel.Text = "Target: Belum dipilih"
		SelectedTargetLabel.TextColor3 = Color3.fromRGB(248, 113, 113)
	end
end

TargetToggleBtn.MouseButton1Click:Connect(function()
	if not TrollConfig.TargetPlayer or not isPlayerStillInServer(TrollConfig.TargetPlayer) then
		TrollConfig.TargetActive = false
		updateTargetUI()
		return
	end
	TrollConfig.TargetActive = not TrollConfig.TargetActive
	updateTargetUI()
end)

rebuildTrollTargetList = function()
	for _, child in ipairs(TrollTargetHolder:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end

	local foundAny = false
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and isPlayerStillInServer(plr) then
			foundAny = true
			local isSelected = (TrollConfig.TargetPlayer == plr)

			local tBtn = Instance.new("TextButton")
			tBtn.Size = UDim2.new(1, 0, 0, 24)
			tBtn.BackgroundColor3 = isSelected and Color3.fromRGB(20, 65, 35) or Color3.fromRGB(24, 24, 24)
			tBtn.TextColor3 = Color3.new(1, 1, 1)
			tBtn.Font = Enum.Font.GothamBold
			tBtn.TextSize = 10
			tBtn.Text = plr.DisplayName
			tBtn.Parent = TrollTargetHolder
			createCorner(tBtn, 6)
			createStroke(tBtn, isSelected and Color3.fromRGB(74, 222, 128) or Color3.fromRGB(65, 65, 65), 1)

			tBtn.MouseButton1Click:Connect(function()
				if TrollConfig.TargetPlayer == plr then
					TrollConfig.TargetPlayer = nil
					TrollConfig.TargetActive = false
				else
					TrollConfig.TargetPlayer = plr
					TrollConfig.TargetActive = true
				end
				updateTargetUI()
				rebuildTrollTargetList()
			end)
		end
	end

	if not foundAny then
		local emptyLbl = Instance.new("TextLabel")
		emptyLbl.Size = UDim2.new(1, 0, 0, 22)
		emptyLbl.BackgroundColor3 = Color3.fromRGB(16, 16, 16)
		emptyLbl.TextColor3 = Color3.fromRGB(150, 150, 150)
		emptyLbl.Font = Enum.Font.Gotham
		emptyLbl.TextSize = 10
		emptyLbl.Text = "Tiada pemain lain"
		emptyLbl.Parent = TrollTargetHolder
		createCorner(emptyLbl, 6)
	end
	updateTargetUI()
end

createSectionLabel(TrollPage, "Troll Features (5)", 5)

-- 1. Bang
local BangBtn = createButton(TrollPage, "Bang: OFF")
BangBtn.LayoutOrder = 6
local BangTime = 0

-- 2. Fling (Beta)
local FlingBtn = createButton(TrollPage, "Fling (Beta): OFF")
FlingBtn.LayoutOrder = 7

local FlingPowerInput = createInput(TrollPage, "Fling power (1-500000)", TrollConfig.FlingPowerValue)
FlingPowerInput.LayoutOrder = 8

local FlingBAV = nil
local SavedPhysicalState = {}

local function applyFlingCharacterPhysics(char, hrp)
	if not char or not hrp then return end

	for _, desc in ipairs(char:GetDescendants()) do
		if desc:IsA("BasePart") then
			if not SavedPhysicalState[desc] then
				SavedPhysicalState[desc] = {
					CustomPhysicalProperties = desc.CustomPhysicalProperties,
					Massless = desc.Massless
				}
			end

			if desc == hrp then
				desc.Massless = false
				desc.CustomPhysicalProperties = PhysicalProperties.new(100, 0, 0, 100, 1)
			else
				desc.Massless = true
				desc.CustomPhysicalProperties = PhysicalProperties.new(0.01, 0, 0, 1, 1)
			end
		end
	end
end

local function restoreFlingCharacterPhysics()
	for part, state in pairs(SavedPhysicalState) do
		if part and part.Parent then
			part.CustomPhysicalProperties = state.CustomPhysicalProperties
			part.Massless = state.Massless
		end
	end
	table.clear(SavedPhysicalState)
end

local function stabilizeSelfFling(hrp)
	if not hrp or not hrp.Parent then return end

	local angVel = hrp.AssemblyAngularVelocity
	hrp.AssemblyAngularVelocity = Vector3.new(0, angVel.Y, 0)

	local linVel = hrp.AssemblyLinearVelocity
	local horiz = Vector3.new(linVel.X, 0, linVel.Z)
	if horiz.Magnitude > 22 then
		horiz = horiz.Unit * 22
	end
	local clampedY = math.clamp(linVel.Y, -60, 12)
	hrp.AssemblyLinearVelocity = Vector3.new(horiz.X, clampedY, horiz.Z)
end

local function ensureFlingBAV(hrp)
	if not hrp or not hrp.Parent then return nil end

	local bav = hrp:FindFirstChild("CemmFlingBAV")
	if not bav or not bav:IsA("BodyAngularVelocity") then
		if FlingBAV then
			pcall(function() FlingBAV:Destroy() end)
		end
		bav = Instance.new("BodyAngularVelocity")
		bav.Name = "CemmFlingBAV"
		bav.Parent = hrp
		FlingBAV = bav
	end

	local pwr = TrollConfig.FlingPowerValue
	bav.AngularVelocity = Vector3.new(0, pwr, 0)
	bav.MaxTorque = Vector3.new(0, math.huge, 0)
	bav.P = math.clamp(pwr * 40, 8000, 500000)

	stabilizeSelfFling(hrp)
	return bav
end

local function syncFlingPower(finalizeText)
	local raw = FlingPowerInput.Text
	local value = tonumber(raw)
	if value then
		TrollConfig.FlingPowerValue = math.clamp(value, 1, 500000)
		local _, _, hrp = getCharacter()
		if TrollConfig.Fling and hrp then
			ensureFlingBAV(hrp)
		end
		if finalizeText then
			FlingPowerInput.Text = tostring(TrollConfig.FlingPowerValue)
		end
	elseif finalizeText then
		FlingPowerInput.Text = tostring(TrollConfig.FlingPowerValue)
	end
end

FlingPowerInput:GetPropertyChangedSignal("Text"):Connect(function()
	syncFlingPower(false)
end)

FlingPowerInput.FocusLost:Connect(function()
	syncFlingPower(true)
end)

local function stopFling()
	if FlingBAV then
		pcall(function() FlingBAV:Destroy() end)
		FlingBAV = nil
	end

	local char, _, hrp = getCharacter()
	if char then
		local stray = char:FindFirstChild("CemmFlingBAV", true)
		if stray then stray:Destroy() end
	end

	restoreFlingCharacterPhysics()

	if FlingAutoNoclip then
		setNoclipState(NoclipBeforeFling, false)
	end

	if hrp and hrp.Parent then
		hrp.RotVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
		hrp.AssemblyLinearVelocity = Vector3.zero
	end
end

local function startFling()
	stopFling()
	local char, _, hrp = getCharacter()
	if not char or not hrp then return end

	NoclipBeforeFling = PlayerConfig.Noclip
	if not PlayerConfig.Noclip then
		FlingAutoNoclip = true
		setNoclipState(true, true)
	end

	applyFlingCharacterPhysics(char, hrp)
	ensureFlingBAV(hrp)
end

-- 3. Spin
local SpinBtn = createButton(TrollPage, "Spin: OFF")
SpinBtn.LayoutOrder = 9
local SpinBAV = nil

local function stopSpin()
	if SpinBAV then
		SpinBAV:Destroy()
		SpinBAV = nil
	end
end

local function startSpin()
	stopSpin()
	local _, _, hrp = getCharacter()
	if not hrp then return end

	local bav = Instance.new("BodyAngularVelocity")
	bav.Name = "CemmSpinBAV"
	bav.AngularVelocity = Vector3.new(0, 22, 0)
	bav.MaxTorque = Vector3.new(0, 25000, 0)
	bav.P = 5000
	bav.Parent = hrp
	SpinBAV = bav
end

-- 4. Headsit
local HeadsitBtn = createButton(TrollPage, "Headsit: OFF")
HeadsitBtn.LayoutOrder = 10

-- 5. Orbit
local OrbitBtn = createButton(TrollPage, "Orbit: OFF")
OrbitBtn.LayoutOrder = 11
local OrbitAngle = 0

BangBtn.MouseButton1Click:Connect(function()
	TrollConfig.Bang = not TrollConfig.Bang
	if TrollConfig.Bang then
		TrollConfig.Headsit = false
		TrollConfig.Orbit = false
		updateButton(HeadsitBtn, "Headsit", false)
		updateButton(OrbitBtn, "Orbit", false)
	end
	updateButton(BangBtn, "Bang", TrollConfig.Bang)
end)

FlingBtn.MouseButton1Click:Connect(function()
	TrollConfig.Fling = not TrollConfig.Fling
	if TrollConfig.Fling then
		TrollConfig.Spin = false
		updateButton(SpinBtn, "Spin", false)
		stopSpin()
		startFling()
	else
		stopFling()
	end
	updateButton(FlingBtn, "Fling (Beta)", TrollConfig.Fling)
end)

SpinBtn.MouseButton1Click:Connect(function()
	TrollConfig.Spin = not TrollConfig.Spin
	if TrollConfig.Spin then
		TrollConfig.Fling = false
		updateButton(FlingBtn, "Fling (Beta)", false)
		stopFling()
		startSpin()
	else
		stopSpin()
	end
	updateButton(SpinBtn, "Spin", TrollConfig.Spin)
end)

HeadsitBtn.MouseButton1Click:Connect(function()
	TrollConfig.Headsit = not TrollConfig.Headsit
	if TrollConfig.Headsit then
		TrollConfig.Bang = false
		TrollConfig.Orbit = false
		updateButton(BangBtn, "Bang", false)
		updateButton(OrbitBtn, "Orbit", false)
	else
		local _, hum = getCharacter()
		if hum then hum.Sit = false end
	end
	updateButton(HeadsitBtn, "Headsit", TrollConfig.Headsit)
end)

OrbitBtn.MouseButton1Click:Connect(function()
	TrollConfig.Orbit = not TrollConfig.Orbit
	if TrollConfig.Orbit then
		TrollConfig.Bang = false
		TrollConfig.Headsit = false
		updateButton(BangBtn, "Bang", false)
		updateButton(OrbitBtn, "Orbit", false)
	end
	updateButton(OrbitBtn, "Orbit", TrollConfig.Orbit)
end)

-- ==========================================
-- MISC (INFINITE YIELD STYLE FEATURES)
-- ==========================================
createSectionLabel(MiscPage, "Misc", 1)

-- 1. Fullbright (ON / OFF)
local FullbrightBtn = createButton(MiscPage, "Fullbright: OFF")
FullbrightBtn.LayoutOrder = 2
local SavedLighting = {
	Brightness = Lighting.Brightness,
	ClockTime = Lighting.ClockTime,
	GlobalShadows = Lighting.GlobalShadows,
	Ambient = Lighting.Ambient,
	OutdoorAmbient = Lighting.OutdoorAmbient
}

local function applyFullbright()
	Lighting.Brightness = 2
	Lighting.ClockTime = 14
	Lighting.GlobalShadows = false
	Lighting.Ambient = Color3.fromRGB(180, 180, 180)
	Lighting.OutdoorAmbient = Color3.fromRGB(180, 180, 180)
end

local function restoreFullbright()
	Lighting.Brightness = SavedLighting.Brightness
	Lighting.ClockTime = SavedLighting.ClockTime
	Lighting.GlobalShadows = SavedLighting.GlobalShadows
	Lighting.Ambient = SavedLighting.Ambient
	Lighting.OutdoorAmbient = SavedLighting.OutdoorAmbient
end

FullbrightBtn.MouseButton1Click:Connect(function()
	MiscConfig.Fullbright = not MiscConfig.Fullbright
	if MiscConfig.Fullbright then
		applyFullbright()
	else
		restoreFullbright()
	end
	updateButton(FullbrightBtn, "Fullbright", MiscConfig.Fullbright)
end)

-- 2. Nofog (ON / OFF)
local NofogBtn = createButton(MiscPage, "Nofog: OFF")
NofogBtn.LayoutOrder = 3
local SavedFog = {
	FogStart = Lighting.FogStart,
	FogEnd = Lighting.FogEnd,
	FogColor = Lighting.FogColor,
	Atmospheres = {}
}

local function applyNofog()
	Lighting.FogStart = 1e6
	Lighting.FogEnd = 1e6
	for _, desc in ipairs(Lighting:GetDescendants()) do
		if desc:IsA("Atmosphere") then
			if SavedFog.Atmospheres[desc] == nil then
				SavedFog.Atmospheres[desc] = desc.Density
			end
			desc.Density = 0
		end
	end
end

local function restoreNofog()
	Lighting.FogStart = SavedFog.FogStart
	Lighting.FogEnd = SavedFog.FogEnd
	Lighting.FogColor = SavedFog.FogColor
	for atm, oldDensity in pairs(SavedFog.Atmospheres) do
		if atm and atm.Parent then
			atm.Density = oldDensity
		end
	end
end

NofogBtn.MouseButton1Click:Connect(function()
	MiscConfig.Nofog = not MiscConfig.Nofog
	if MiscConfig.Nofog then
		applyNofog()
	else
		restoreNofog()
	end
	updateButton(NofogBtn, "Nofog", MiscConfig.Nofog)
end)

-- 3. Antiidle (ON / OFF)
local AntiidleBtn = createButton(MiscPage, "Antiidle: OFF")
AntiidleBtn.LayoutOrder = 4
local AntiidleConn = nil
local AntiidleTimer = 0

local function enableAntiidle()
	if AntiidleConn then
		AntiidleConn:Disconnect()
		AntiidleConn = nil
	end
	AntiidleConn = LocalPlayer.Idled:Connect(function()
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.zero)
		end)
	end)
end

local function disableAntiidle()
	if AntiidleConn then
		AntiidleConn:Disconnect()
		AntiidleConn = nil
	end
end

AntiidleBtn.MouseButton1Click:Connect(function()
	MiscConfig.Antiidle = not MiscConfig.Antiidle
	if MiscConfig.Antiidle then
		enableAntiidle()
	else
		disableAntiidle()
	end
	updateButton(AntiidleBtn, "Antiidle", MiscConfig.Antiidle)
end)

-- 4. Vsay (ON / OFF)
local VsayBtn = createButton(MiscPage, "Vsay: OFF")
VsayBtn.LayoutOrder = 5
local VsayLines = {
	"[Voice] Yo!",
	"[Voice] On my way.",
	"[Voice] Watch out!",
	"[Voice] Nice one."
}
local VsayIndex = 1
local VsayTimer = 0

local function triggerVsayBubble()
	local char = LocalPlayer.Character
	local head = char and char:FindFirstChild("Head")
	local line = VsayLines[VsayIndex]
	VsayIndex = (VsayIndex % #VsayLines) + 1

	if head and ChatService then
		pcall(function()
			ChatService:Chat(head, line, Enum.ChatColor.White)
		end)
	end
end

VsayBtn.MouseButton1Click:Connect(function()
	MiscConfig.Vsay = not MiscConfig.Vsay
	VsayTimer = 0
	if MiscConfig.Vsay then
		triggerVsayBubble()
	end
	updateButton(VsayBtn, "Vsay", MiscConfig.Vsay)
end)

-- 5. Maxzoom 9999 (ON / OFF)
local MaxzoomBtn = createButton(MiscPage, "Maxzoom 9999: OFF")
MaxzoomBtn.LayoutOrder = 6
local SavedZoom = {
	MaxZoom = LocalPlayer.CameraMaxZoomDistance,
	MinZoom = LocalPlayer.CameraMinZoomDistance
}

local function applyMaxzoom()
	LocalPlayer.CameraMaxZoomDistance = 9999
	if LocalPlayer.CameraMinZoomDistance > 0.5 then
		LocalPlayer.CameraMinZoomDistance = 0.5
	end
end

local function restoreMaxzoom()
	LocalPlayer.CameraMaxZoomDistance = SavedZoom.MaxZoom
	LocalPlayer.CameraMinZoomDistance = SavedZoom.MinZoom
end

MaxzoomBtn.MouseButton1Click:Connect(function()
	MiscConfig.Maxzoom = not MiscConfig.Maxzoom
	if MiscConfig.Maxzoom then
		applyMaxzoom()
	else
		restoreMaxzoom()
	end
	updateButton(MaxzoomBtn, "Maxzoom 9999", MiscConfig.Maxzoom)
end)

-- 6. Antilag - Extreme Potato (Kekal apabila ditekan selagi dalam server)
local AntilagBtn = createButton(MiscPage, "Antilag: OFF")
AntilagBtn.LayoutOrder = 7

local PendingAntilagQueue = {}
local QueuedAntilagSet = {}
local isProcessingAntilagQueue = false
local AntilagDescendantConn = nil

local function applyExtremeLighting()
	pcall(function()
		Lighting.GlobalShadows = false
		Lighting.FogStart = 1e9
		Lighting.FogEnd = 1e9
		Lighting.Brightness = 1
	end)

	pcall(function()
		Lighting.EnvironmentSpecularScale = 0
		Lighting.EnvironmentDiffuseScale = 0
	end)

	pcall(function()
		if sethiddenproperty then
			sethiddenproperty(Lighting, "Technology", Enum.Technology.Compatibility)
		end
	end)

	for _, desc in ipairs(Lighting:GetDescendants()) do
		if desc:IsA("PostEffect") then
			pcall(function()
				desc.Enabled = false
			end)
		elseif desc:IsA("Atmosphere") then
			pcall(function()
				desc.Density = 0
			end)
		end
	end

	local terrain = Workspace:FindFirstChildOfClass("Terrain")
	if terrain then
		pcall(function()
			if sethiddenproperty then
				sethiddenproperty(terrain, "Decoration", false)
			end
			terrain.WaterWaveSize = 0
			terrain.WaterWaveSpeed = 0
			terrain.WaterReflectance = 0
			terrain.WaterTransparency = 1
		end)
	end
end

local function applyExtremeQuality()
	pcall(function()
		local gs = UserSettings():GetService("UserGameSettings")
		if gs then
			gs.SavedQualityLevel = Enum.SavedQualitySetting.QualityLevel1
		end
	end)
end

local function nukeAntilagInstance(desc)
	if not desc or not desc.Parent then return end
	if isAnyPlayerCharacterDescendant(desc) then return end

	if desc:IsA("PointLight")
		or desc:IsA("SpotLight")
		or desc:IsA("SurfaceLight") then
		pcall(function()
			desc.Enabled = false
		end)
		return
	end

	if desc:IsA("ParticleEmitter")
		or desc:IsA("Trail")
		or desc:IsA("Beam")
		or desc:IsA("Fire")
		or desc:IsA("Smoke")
		or desc:IsA("Sparkles") then
		pcall(function()
			desc.Enabled = false
		end)
		return
	end

	if desc:IsA("Decal") or desc:IsA("Texture") then
		pcall(function()
			desc.Transparency = 1
		end)
		return
	end

	if desc:IsA("BasePart") then
		pcall(function()
			desc.CastShadow = false
			desc.Reflectance = 0
			desc.Material = Enum.Material.Plastic
			if desc:IsA("MeshPart") then
				desc.RenderFidelity = Enum.RenderFidelity.Performance
				desc.TextureID = ""
			end
		end)
		return
	end

	if desc:IsA("SpecialMesh") then
		pcall(function()
			desc.TextureId = ""
		end)
		return
	end
end

local function enqueueAntilagInstance(desc)
	if not desc or QueuedAntilagSet[desc] or isAnyPlayerCharacterDescendant(desc) then
		return
	end
	QueuedAntilagSet[desc] = true
	table.insert(PendingAntilagQueue, desc)
end

local function processAntilagQueue()
	if isProcessingAntilagQueue then return end
	isProcessingAntilagQueue = true

	task.spawn(function()
		while #PendingAntilagQueue > 0 do
			local batchLimit = 250
			local count = 0

			while #PendingAntilagQueue > 0 and count < batchLimit do
				local item = table.remove(PendingAntilagQueue, 1)
				QueuedAntilagSet[item] = nil
				nukeAntilagInstance(item)
				count += 1
			end

			RunService.Heartbeat:Wait()
		end
		isProcessingAntilagQueue = false
	end)
end

local function applyAntilagPass()
	applyExtremeQuality()
	applyExtremeLighting()

	for _, desc in ipairs(Workspace:GetDescendants()) do
		enqueueAntilagInstance(desc)
	end
	processAntilagQueue()
end

local function lockExtremeAntilag()
	AntilagBtn.Text = "Antilag: LOCKED (EXTREME)"
	AntilagBtn.BackgroundColor3 = Color3.fromRGB(20, 65, 35)

	if not AntilagDescendantConn then
		AntilagDescendantConn = Workspace.DescendantAdded:Connect(function(desc)
			if MiscConfig.Antilag and not isAnyPlayerCharacterDescendant(desc) then
				enqueueAntilagInstance(desc)
				processAntilagQueue()
			end
		end)
	end

	applyAntilagPass()
end

AntilagBtn.MouseButton1Click:Connect(function()
	if MiscConfig.Antilag then
		lockExtremeAntilag()
		return
	end

	MiscConfig.Antilag = true
	lockExtremeAntilag()
end)

Players.PlayerAdded:Connect(function(plr)
	if Config.PlayerESP then setupPlayer(plr) end
	if TeleportPage.Visible then
		task.wait(0.2)
		rebuildPlayerList()
	end
	if TrollPage.Visible then
		task.wait(0.2)
		rebuildTrollTargetList()
	end
end)

Players.PlayerRemoving:Connect(function(plr)
	clearPlayer(plr)
	if TrollConfig.TargetPlayer == plr then
		TrollConfig.TargetPlayer = nil
		TrollConfig.TargetActive = false
		updateTargetUI()
	end
	if TeleportPage.Visible then
		task.defer(rebuildPlayerList)
	end
	if TrollPage.Visible then
		task.defer(rebuildTrollTargetList)
	end
end)

LocalPlayer.CharacterAdded:Connect(function(char)
	table.clear(SavedPhysicalState)
	FlingAutoNoclip = false
	task.wait(0.2)
	local hum = char:FindFirstChildOfClass("Humanoid")
	captureDefaults(hum)
	if MiscConfig.Maxzoom then
		applyMaxzoom()
	end
	if PlayerConfig.Fly then
		startFly()
	end
	if PlayerConfig.TPTools then
		createTPTool()
	end
	if TrollConfig.Fling then
		startFling()
	elseif TrollConfig.Spin then
		startSpin()
	end
end)

local worldScanTimer = 0
local listRefreshTimer = 0
local antilagTimer = 0
RunService.RenderStepped:Connect(function(dt)
	pcall(function()
		if Config.PlayerESP then
			for plr, data in pairs(PlayerCache) do
				if data.Root and data.Root.Parent and data.Label then
					data.Label.Text = plr.DisplayName .. " [" .. getDistance(data.Root.Position) .. "]"
				end
			end
		end

		if hasAnyWorldEnabled() then
			worldScanTimer += dt
			if worldScanTimer >= 0.3 then
				worldScanTimer = 0
				scanWorldOnce()
			end
		elseif next(WorldCache) ~= nil then
			clearAllWorld()
		end

		if TeleportPage.Visible then
			listRefreshTimer += dt
			if listRefreshTimer >= 1.0 then
				listRefreshTimer = 0
				rebuildPlayerList()
			end
		end

		if MiscConfig.Fullbright then
			applyFullbright()
		end
		if MiscConfig.Nofog then
			applyNofog()
		end
		if MiscConfig.Maxzoom then
			applyMaxzoom()
		end
		if MiscConfig.Antilag then
			antilagTimer += dt
			if antilagTimer >= 5.0 then
				antilagTimer = 0
				applyExtremeLighting()
			end
		end
		if MiscConfig.Antiidle then
			AntiidleTimer += dt
			if AntiidleTimer >= 25 then
				AntiidleTimer = 0
				pcall(function()
					VirtualUser:CaptureController()
					VirtualUser:ClickButton2(Vector2.zero)
				end)
			end
		end
		if MiscConfig.Vsay then
			VsayTimer += dt
			if VsayTimer >= 6 then
				VsayTimer = 0
				triggerVsayBubble()
			end
		end

		local target = TrollConfig.TargetPlayer
		if TrollConfig.TargetActive and target and isPlayerStillInServer(target) and target.Character then
			local targetHRP = target.Character:FindFirstChild("HumanoidRootPart")
			local targetHead = target.Character:FindFirstChild("Head")
			local _, myHum, myHRP = getCharacter()

			if myHRP and myHum then
				if TrollConfig.Bang and targetHRP then
					BangTime += dt * 14
					local zOffset = 1.5 + math.sin(BangTime) * 0.9
					myHRP.CFrame = targetHRP.CFrame * CFrame.new(0, 0, zOffset)
					myHRP.Velocity = Vector3.zero
				elseif TrollConfig.Headsit and targetHead then
					myHum.Sit = true
					myHRP.CFrame = targetHead.CFrame * CFrame.new(0, 2.2, 0)
					myHRP.Velocity = Vector3.zero
				elseif TrollConfig.Orbit and targetHRP then
					OrbitAngle += dt * 4
					local radius = 6
					local offset = Vector3.new(math.cos(OrbitAngle) * radius, 0, math.sin(OrbitAngle) * radius)
					myHRP.CFrame = CFrame.lookAt(targetHRP.Position + offset, targetHRP.Position)
					myHRP.Velocity = Vector3.zero
				end
			end
		end
	end)
end)

RunService.Stepped:Connect(function()
	local char, humanoid, hrp = getCharacter()
	if not char or not humanoid then return end

	captureDefaults(humanoid)

	if PlayerConfig.Noclip then
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = false
			end
		end
	end

	if TrollConfig.Fling and hrp then
		applyFlingCharacterPhysics(char, hrp)
		ensureFlingBAV(hrp)
	end

	if PlayerConfig.Walkspeed then
		humanoid.WalkSpeed = PlayerConfig.WalkspeedValue
	end

	if PlayerConfig.JumpPower then
		humanoid.UseJumpPower = true
		humanoid.JumpPower = PlayerConfig.JumpPowerValue
	end
end)

refreshPlayerUI()
rebuildPlayerList()
rebuildTrollTargetList()
showTab("Visual")