local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared:WaitForChild("GameConfig"))

local GameState = require(script.Parent:WaitForChild("GameState"))
local State = GameState.Data

local EconomyService = {}

function EconomyService.AddCash(player, amount)
	local profile = GameState.EnsurePlayerState(player)
	profile.Cash += amount
	return profile.Cash
end

function EconomyService.TrySpend(player, amount)
	local profile = GameState.EnsurePlayerState(player)
	if profile.Cash < amount then
		return false
	end

	profile.Cash -= amount
	return true
end

function EconomyService.AddUnit(owner, unitData)
	local profile = GameState.EnsurePlayerState(owner)
	table.insert(profile.Units, unitData)
end

function EconomyService.RemoveUnit(owner, unitId)
	local profile = GameState.EnsurePlayerState(owner)
	for index, unit in ipairs(profile.Units) do
		if unit.instanceId == unitId then
			table.remove(profile.Units, index)
			return unit
		end
	end

	return nil
end

function EconomyService.StartPassiveIncomeLoop()
	task.spawn(function()
		while true do
			task.wait(GameConfig.IncomeTickSeconds)
			for player, profile in pairs(State.Players) do
				local tickIncome = 0
				for _, unit in ipairs(profile.Units) do
					tickIncome += unit.incomePerTick
				end
				profile.Cash += math.floor(tickIncome * profile.Multiplier)
			end
		end
	end)
end

return EconomyService
