local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local GameState = require(script.Parent:WaitForChild("GameState"))
local BaseService = require(script.Parent:WaitForChild("BaseService"))
local EconomyService = require(script.Parent:WaitForChild("EconomyService"))
local State = GameState.Data

local UnitService = {}

local function getBaseUnitsFolder()
	local folder = Workspace:FindFirstChild("BaseUnits")
	if folder then
		return folder
	end

	folder = Instance.new("Folder")
	folder.Name = "BaseUnits"
	folder.Parent = Workspace
	return folder
end

local function getOwnerFolder(owner)
	local root = getBaseUnitsFolder()
	local folder = root:FindFirstChild(owner.UserId)
	if folder then
		return folder
	end

	folder = Instance.new("Folder")
	folder.Name = tostring(owner.UserId)
	folder.Parent = root
	return folder
end

local function getUnitCount(owner)
	local profile = State.Players[owner]
	return profile and #profile.Units or 0
end

function UnitService.CreateUnitPart(owner, unit)
	local ownerFolder = getOwnerFolder(owner)
	local base = State.Bases[owner]
	if not base or not base.Part then
		return nil
	end

	local index = getUnitCount(owner)
	local offset = Vector3.new((index % 4) * 4 - 6, 3, math.floor(index / 4) * 4)

	local part = Instance.new("Part")
	part.Name = unit.name
	part.Size = Vector3.new(3, 4, 3)
	part.Position = base.Part.Position + offset
	part.Anchored = true
	part.Color = Color3.fromRGB(255, 255, 255)
	part:SetAttribute("InstanceId", unit.instanceId or HttpService:GenerateGUID(false))
	part:SetAttribute("OwnerUserId", owner.UserId)
	part.Parent = ownerFolder

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Steal"
	prompt.ObjectText = unit.name
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.RequiresLineOfSight = false
	prompt.MaxActivationDistance = 10
	prompt.Parent = part

	prompt.Triggered:Connect(function(player)
		if player == owner or BaseService.IsLocked(owner) then
			return
		end

		if State.Carry[player] then
			return
		end

		local removedUnit = EconomyService.RemoveUnit(owner, part:GetAttribute("InstanceId"))
		if not removedUnit then
			return
		end

		State.Carry[player] = {
			instanceId = part:GetAttribute("InstanceId"),
			from = owner,
			name = removedUnit.name,
			incomePerTick = removedUnit.incomePerTick,
		}
		part:Destroy()
		UnitService.RefreshOwnerUnits(owner)
	end)

	return part
end

function UnitService.RefreshOwnerUnits(owner)
	local folder = getOwnerFolder(owner)
	folder:ClearAllChildren()
	local profile = GameState.EnsurePlayerState(owner)
	for _, unit in ipairs(profile.Units) do
		UnitService.CreateUnitPart(owner, unit)
	end
end

Players.PlayerRemoving:Connect(function(player)
	local root = Workspace:FindFirstChild("BaseUnits")
	if not root then
		return
	end
	local folder = root:FindFirstChild(tostring(player.UserId))
	if folder then
		folder:Destroy()
	end
end)

return UnitService
