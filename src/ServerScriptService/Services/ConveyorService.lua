local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared:WaitForChild("GameConfig"))
local Definitions = require(Shared:WaitForChild("BrainrotDefinitions"))
local EconomyService = require(script.Parent:WaitForChild("EconomyService"))
local UnitService = require(script.Parent:WaitForChild("UnitService"))

local ConveyorService = {}

local function getConveyorFolder()
	local folder = Workspace:FindFirstChild("ConveyorUnits")
	if folder then
		return folder
	end

	folder = Instance.new("Folder")
	folder.Name = "ConveyorUnits"
	folder.Parent = Workspace
	return folder
end

local function spawnDisplayUnit(definition)
	local model = Instance.new("Part")
	model.Name = definition.name
	model.Size = Vector3.new(3, 3, 3)
	model.Shape = Enum.PartType.Ball
	model.Color = definition.color
	model.TopSurface = Enum.SurfaceType.Smooth
	model.BottomSurface = Enum.SurfaceType.Smooth
	model:SetAttribute("DefinitionId", definition.id)
	model:SetAttribute("Cost", definition.cost)
	model:SetAttribute("IncomePerTick", definition.incomePerTick)
	model:SetAttribute("InstanceId", HttpService:GenerateGUID(false))
	model.Parent = getConveyorFolder()

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = string.format("Buy for $%d", definition.cost)
	prompt.ObjectText = definition.name
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.RequiresLineOfSight = false
	prompt.MaxActivationDistance = 10
	prompt.Parent = model

	prompt.Triggered:Connect(function(player)
		if not EconomyService.TrySpend(player, definition.cost) then
			return
		end

		EconomyService.AddUnit(player, {
			instanceId = model:GetAttribute("InstanceId"),
			definitionId = definition.id,
			name = definition.name,
			incomePerTick = definition.incomePerTick,
			stolenFrom = nil,
		})
		UnitService.RefreshOwnerUnits(player)
		model:Destroy()
	end)
end

function ConveyorService.Start()
	task.spawn(function()
		while true do
			task.wait(GameConfig.ConveyorSpawnSeconds)
			local definition = Definitions[math.random(1, #Definitions)]
			spawnDisplayUnit(definition)
		end
	end)
end

return ConveyorService
