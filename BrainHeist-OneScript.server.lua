local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local StarterGui = game:GetService("StarterGui")
local HttpService = game:GetService("HttpService")

local CONFIG = {
	StartingCash = 250,
	IncomeTickSeconds = 2,
	ConveyorSpawnSeconds = 8,
	NormalWalkSpeed = 16,
	CarryWalkSpeed = 12,
	RebirthCashCost = 5000,
	RebirthMultiplierGain = 0.2,
	BaseRadius = 18,
	BaseCount = 4,
}

local DEFINITIONS = {
	{ id = "toaster_goblin", name = "Toaster Goblin", cost = 100, incomePerTick = 8, color = Color3.fromRGB(163, 162, 165) },
	{ id = "tax_frog", name = "Tax Frog", cost = 300, incomePerTick = 24, color = Color3.fromRGB(81, 181, 104) },
	{ id = "laser_uncle", name = "Laser Uncle", cost = 900, incomePerTick = 80, color = Color3.fromRGB(255, 115, 0) },
	{ id = "moonlawyer", name = "Moon Lawyer", cost = 2400, incomePerTick = 250, color = Color3.fromRGB(153, 102, 255) },
}

local State = {
	Players = {},
	Bases = {},
	Carry = {},
	ConveyorParts = {},
}

local function clearGenerated()
	for _, name in ipairs({ "BrainHeistGenerated", "BaseUnits", "ConveyorUnits" }) do
		local existing = Workspace:FindFirstChild(name)
		if existing then
			existing:Destroy()
		end
	end

	local oldGui = StarterGui:FindFirstChild("BrainHeistHud")
	if oldGui then
		oldGui:Destroy()
	end
end

local function createPart(parent, name, size, position, color, anchored)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = position
	part.Color = color
	part.Anchored = anchored ~= false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local function ensureState(player)
	if not State.Players[player] then
		State.Players[player] = {
			Cash = CONFIG.StartingCash,
			Rebirths = 0,
			Multiplier = 1,
			Units = {},
		}
	end
	return State.Players[player]
end

local function cleanupState(player)
	State.Players[player] = nil
	State.Bases[player] = nil
	State.Carry[player] = nil
end

local function buildHud()
	local gui = Instance.new("ScreenGui")
	gui.Name = "BrainHeistHud"
	gui.ResetOnSpawn = false

	local label = Instance.new("TextLabel")
	label.Name = "Stats"
	label.Size = UDim2.new(0, 340, 0, 100)
	label.Position = UDim2.new(0, 20, 0, 20)
	label.BackgroundTransparency = 0.2
	label.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Top
	label.TextSize = 22
	label.Font = Enum.Font.GothamBold
	label.Text = "Cash: $0\nRebirths: 0\nTip: buy, defend, steal."
	label.Parent = gui

	local updater = Instance.new("LocalScript")
	updater.Source = [[
		local Players = game:GetService("Players")
		local player = Players.LocalPlayer
		local label = script.Parent:WaitForChild("Stats")
		while true do
			task.wait(0.5)
			local leaderstats = player:FindFirstChild("leaderstats")
			if leaderstats then
				local cash = leaderstats:FindFirstChild("Cash")
				local rebirths = leaderstats:FindFirstChild("Rebirths")
				label.Text = string.format("Cash: $%s\nRebirths: %s\nTip: buy, defend, steal.", cash and cash.Value or 0, rebirths and rebirths.Value or 0)
			end
		end
	]]
	updater.Parent = gui

	gui.Parent = StarterGui
end

local Generated = Instance.new("Folder")
Generated.Name = "BrainHeistGenerated"
Generated.Parent = Workspace

local BaseUnits = Instance.new("Folder")
BaseUnits.Name = "BaseUnits"
BaseUnits.Parent = Workspace

local ConveyorUnits = Instance.new("Folder")
ConveyorUnits.Name = "ConveyorUnits"
ConveyorUnits.Parent = Workspace

local BasesFolder = Instance.new("Folder")
BasesFolder.Name = "Bases"
BasesFolder.Parent = Generated

local MapFolder = Instance.new("Folder")
MapFolder.Name = "Map"
MapFolder.Parent = Generated

local function getOwnerFolder(owner)
	local folder = BaseUnits:FindFirstChild(tostring(owner.UserId))
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = tostring(owner.UserId)
		folder.Parent = BaseUnits
	end
	return folder
end

local function removeUnit(owner, unitId)
	local profile = ensureState(owner)
	for i, unit in ipairs(profile.Units) do
		if unit.instanceId == unitId then
			table.remove(profile.Units, i)
			return unit
		end
	end
	return nil
end

local refreshOwnerUnits

local function playerInOwnBase(player)
	local base = State.Bases[player]
	if not base then return false end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return false end
	return (root.Position - base.Center.Position).Magnitude <= CONFIG.BaseRadius
end

local function bankCarry(player)
	local carry = State.Carry[player]
	if not carry or not playerInOwnBase(player) then return false end
	local profile = ensureState(player)
	table.insert(profile.Units, {
		instanceId = carry.instanceId,
		name = carry.name,
		incomePerTick = carry.incomePerTick,
		color = carry.color,
	})
	State.Carry[player] = nil
	refreshOwnerUnits(player)
	return true
end

refreshOwnerUnits = function(owner)
	local folder = getOwnerFolder(owner)
	folder:ClearAllChildren()
	local profile = ensureState(owner)
	local base = State.Bases[owner]
	if not base then return end

	for index, unit in ipairs(profile.Units) do
		local row = math.floor((index - 1) / 4)
		local col = (index - 1) % 4
		local offset = Vector3.new(col * 5 - 8, 3, row * 5 - 4)
		local part = createPart(folder, unit.name, Vector3.new(3, 4, 3), base.Center.Position + offset, unit.color or Color3.new(1, 1, 1), true)
		part:SetAttribute("InstanceId", unit.instanceId)
		part:SetAttribute("OwnerUserId", owner.UserId)

		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = "Steal"
		prompt.ObjectText = unit.name
		prompt.KeyboardKeyCode = Enum.KeyCode.E
		prompt.RequiresLineOfSight = false
		prompt.MaxActivationDistance = 10
		prompt.Parent = part

		prompt.Triggered:Connect(function(player)
			if player == owner then return end
			if State.Carry[player] then return end
			local removed = removeUnit(owner, part:GetAttribute("InstanceId"))
			if not removed then return end
			State.Carry[player] = {
				instanceId = removed.instanceId,
				name = removed.name,
				incomePerTick = removed.incomePerTick,
				color = removed.color,
			}
			part:Destroy()
			refreshOwnerUnits(owner)
		end)
	end
end

local function buildMap()
	clearGenerated()
	Generated.Parent = Workspace
	BaseUnits.Parent = Workspace
	ConveyorUnits.Parent = Workspace

	createPart(MapFolder, "ArenaFloor", Vector3.new(220, 2, 220), Vector3.new(0, -1, 0), Color3.fromRGB(80, 80, 80), true)
	createPart(MapFolder, "CenterStrip", Vector3.new(90, 1, 10), Vector3.new(0, 0.5, 0), Color3.fromRGB(25, 25, 25), true)

	local positions = {
		Vector3.new(-60, 1, -60),
		Vector3.new(60, 1, -60),
		Vector3.new(-60, 1, 60),
		Vector3.new(60, 1, 60),
	}

	for i = 1, CONFIG.BaseCount do
		local center = createPart(BasesFolder, "Base" .. i, Vector3.new(28, 2, 28), positions[i], Color3.fromRGB(45, 45, 130), true)
		local ring = createPart(MapFolder, "BaseRing" .. i, Vector3.new(32, 1, 32), positions[i] + Vector3.new(0, 1.1, 0), Color3.fromRGB(100, 100, 255), true)
		ring.Transparency = 0.35
		local spawn = Instance.new("SpawnLocation")
		spawn.Name = "Spawn" .. i
		spawn.Size = Vector3.new(8, 1, 8)
		spawn.Position = positions[i] + Vector3.new(0, 2, 0)
		spawn.Anchored = true
		spawn.Neutral = false
		spawn.Transparency = 0.2
		spawn.Parent = BasesFolder
		State.Bases[i] = { Center = center, Spawn = spawn }
	end

	local rebirthPad = createPart(MapFolder, "RebirthPad", Vector3.new(12, 1, 12), Vector3.new(0, 1, 34), Color3.fromRGB(255, 215, 0), true)
	local rebirthPrompt = Instance.new("ProximityPrompt")
	rebirthPrompt.ActionText = "Rebirth ($" .. CONFIG.RebirthCashCost .. ")"
	rebirthPrompt.ObjectText = "Rebirth Pad"
	rebirthPrompt.MaxActivationDistance = 10
	rebirthPrompt.RequiresLineOfSight = false
	rebirthPrompt.Parent = rebirthPad

	rebirthPrompt.Triggered:Connect(function(player)
		local profile = ensureState(player)
		if profile.Cash < CONFIG.RebirthCashCost then return end
		profile.Cash = 0
		profile.Rebirths += 1
		profile.Multiplier += CONFIG.RebirthMultiplierGain
		profile.Units = {}
		refreshOwnerUnits(player)
	end)

	for i = 1, 6 do
		local marker = createPart(MapFolder, "ConveyorMarker" .. i, Vector3.new(8, 1, 8), Vector3.new(-30 + ((i - 1) * 12), 1, 0), Color3.fromRGB(20, 20, 20), true)
		marker.Material = Enum.Material.Neon
		State.ConveyorParts[i] = marker
	end
end

local function assignBases()
	for index, player in ipairs(Players:GetPlayers()) do
		local baseData = State.Bases[index]
		if baseData then
			State.Bases[player] = baseData
			player.RespawnLocation = baseData.Spawn
		end
	end
end

local function attachLeaderstats(player)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local cash = Instance.new("IntValue")
	cash.Name = "Cash"
	cash.Parent = leaderstats

	local rebirths = Instance.new("IntValue")
	rebirths.Name = "Rebirths"
	rebirths.Parent = leaderstats

	task.spawn(function()
		while player.Parent do
			task.wait(0.25)
			local profile = ensureState(player)
			cash.Value = profile.Cash
			rebirths.Value = profile.Rebirths
		end
	end)
end

local function bindCharacter(player)
	player.CharacterAdded:Connect(function(character)
		local humanoid = character:WaitForChild("Humanoid")
		humanoid.WalkSpeed = CONFIG.NormalWalkSpeed
		humanoid.HealthChanged:Connect(function(health)
			if health < humanoid.MaxHealth then
				State.Carry[player] = nil
			end
		end)

		task.spawn(function()
			while character.Parent do
				task.wait(0.5)
				if State.Carry[player] then
					if bankCarry(player) then
						humanoid.WalkSpeed = CONFIG.NormalWalkSpeed
					else
						humanoid.WalkSpeed = CONFIG.CarryWalkSpeed
					end
				else
					humanoid.WalkSpeed = CONFIG.NormalWalkSpeed
				end
			end
		end)
	end)
end

local function spawnConveyorUnit()
	local definition = DEFINITIONS[math.random(1, #DEFINITIONS)]
	local marker = State.ConveyorParts[math.random(1, #State.ConveyorParts)]
	if not marker then return end

	local part = createPart(ConveyorUnits, definition.name, Vector3.new(3, 3, 3), marker.Position + Vector3.new(0, 3, 0), definition.color, true)
	part.Shape = Enum.PartType.Ball
	part:SetAttribute("DefinitionId", definition.id)
	part:SetAttribute("Cost", definition.cost)
	part:SetAttribute("IncomePerTick", definition.incomePerTick)
	part:SetAttribute("InstanceId", HttpService:GenerateGUID(false))

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Buy for $" .. definition.cost
	prompt.ObjectText = definition.name
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = part

	prompt.Triggered:Connect(function(player)
		local profile = ensureState(player)
		if profile.Cash < definition.cost then return end
		profile.Cash -= definition.cost
		table.insert(profile.Units, {
			instanceId = part:GetAttribute("InstanceId"),
			name = definition.name,
			incomePerTick = definition.incomePerTick,
			color = definition.color,
		})
		refreshOwnerUnits(player)
		part:Destroy()
	end)
end

buildMap()
buildHud()

for _, player in ipairs(Players:GetPlayers()) do
	ensureState(player)
	attachLeaderstats(player)
	bindCharacter(player)
end
assignBases()

Players.PlayerAdded:Connect(function(player)
	ensureState(player)
	attachLeaderstats(player)
	bindCharacter(player)
	task.wait(1)
	assignBases()
	refreshOwnerUnits(player)
end)

Players.PlayerRemoving:Connect(function(player)
	cleanupState(player)
	local folder = BaseUnits:FindFirstChild(tostring(player.UserId))
	if folder then folder:Destroy() end
end)

task.spawn(function()
	while true do
		task.wait(CONFIG.IncomeTickSeconds)
		for player, profile in pairs(State.Players) do
			local income = 0
			for _, unit in ipairs(profile.Units) do
				income += unit.incomePerTick
			end
			profile.Cash += math.floor(income * profile.Multiplier)
		end
	end
end)

task.spawn(function()
	while true do
		task.wait(CONFIG.ConveyorSpawnSeconds)
		if #ConveyorUnits:GetChildren() < 8 then
			spawnConveyorUnit()
		end
	end
end)
