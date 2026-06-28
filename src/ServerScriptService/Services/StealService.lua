local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared:WaitForChild("GameConfig"))

local GameState = require(script.Parent:WaitForChild("GameState"))
local EconomyService = require(script.Parent:WaitForChild("EconomyService"))
local UnitService = require(script.Parent:WaitForChild("UnitService"))
local State = GameState.Data

local StealService = {}

local function characterInBase(player, owner)
	local base = State.Bases[owner]
	if not base or not base.Part then
		return false
	end

	local character = player.Character
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not rootPart then
		return false
	end

	return (rootPart.Position - base.Part.Position).Magnitude <= 18
end

function StealService.TryBankCarry(player)
	local carry = State.Carry[player]
	if not carry then
		return false
	end

	if not characterInBase(player, player) then
		return false
	end

	EconomyService.AddUnit(player, {
		instanceId = carry.instanceId,
		definitionId = carry.instanceId,
		name = carry.name,
		incomePerTick = carry.incomePerTick,
		stolenFrom = carry.from and carry.from.UserId or nil,
	})
	UnitService.RefreshOwnerUnits(player)
	State.Carry[player] = nil
	return true
end

function StealService.DropCarry(player)
	local carry = State.Carry[player]
	if not carry then
		return
	end

	local from = carry.from
	State.Carry[player] = nil
	if from and Players:FindFirstChild(from.Name) then
		UnitService.RefreshOwnerUnits(from)
	end
end

function StealService.BindCharacter(player)
	player.CharacterAdded:Connect(function(character)
		local humanoid = character:WaitForChild("Humanoid")
		humanoid.HealthChanged:Connect(function(health)
			if health < humanoid.MaxHealth then
				StealService.DropCarry(player)
			end
		end)
		task.spawn(function()
			while character.Parent do
				task.wait(1)
				if State.Carry[player] then
					local success = StealService.TryBankCarry(player)
					if success then
						humanoid.WalkSpeed = GameConfig.NormalWalkSpeed
					else
						humanoid.WalkSpeed = GameConfig.StealWalkSpeed
					end
				else
					humanoid.WalkSpeed = GameConfig.NormalWalkSpeed
				end
			end
		end)
	end)
end

return StealService
