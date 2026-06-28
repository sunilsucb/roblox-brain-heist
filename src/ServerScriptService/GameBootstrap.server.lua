local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared:WaitForChild("GameConfig"))

local GameState = require(script.Services:WaitForChild("GameState"))
local BaseService = require(script.Services:WaitForChild("BaseService"))
local ConveyorService = require(script.Services:WaitForChild("ConveyorService"))
local EconomyService = require(script.Services:WaitForChild("EconomyService"))
local StealService = require(script.Services:WaitForChild("StealService"))
local UnitService = require(script.Services:WaitForChild("UnitService"))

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
			task.wait(0.5)
			local profile = GameState.EnsurePlayerState(player)
			cash.Value = profile.Cash
			rebirths.Value = profile.Rebirths
		end
	end)
end

Players.PlayerAdded:Connect(function(player)
	GameState.EnsurePlayerState(player)
	attachLeaderstats(player)
	StealService.BindCharacter(player)
	task.wait(1)
	BaseService.AssignBases()
	UnitService.RefreshOwnerUnits(player)
end)

for _, player in Players:GetPlayers() do
	attachLeaderstats(player)
	StealService.BindCharacter(player)
end

BaseService.AssignBases()
EconomyService.StartPassiveIncomeLoop()
ConveyorService.Start()

local rebirthPad = workspace:FindFirstChild("RebirthPad")
if rebirthPad then
	rebirthPad.Touched:Connect(function(hit)
		local character = hit.Parent
		local player = character and Players:GetPlayerFromCharacter(character)
		if not player then
			return
		end

		local profile = GameState.EnsurePlayerState(player)
		if profile.Cash < GameConfig.RebirthCashCost then
			return
		end

		profile.Cash = 0
		profile.Units = {}
		profile.Rebirths += 1
		profile.Multiplier += GameConfig.RebirthMultiplierGain
		UnitService.RefreshOwnerUnits(player)
	end)
end
