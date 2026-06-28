local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local GameState = require(script.Parent:WaitForChild("GameState"))
local State = GameState.Data

local BaseService = {}

local function findBaseFolder()
	local folder = Workspace:FindFirstChild("Bases")
	if folder then
		return folder
	end

	folder = Instance.new("Folder")
	folder.Name = "Bases"
	folder.Parent = Workspace
	return folder
end

function BaseService.AssignBases()
	local basesFolder = findBaseFolder()
	local baseSpawns = basesFolder:GetChildren()

	table.sort(baseSpawns, function(a, b)
		return a.Name < b.Name
	end)

	for index, player in ipairs(Players:GetPlayers()) do
		local spawnPart = baseSpawns[index]
		if spawnPart then
			State.Bases[player] = {
				Part = spawnPart,
				LockedUntil = 0,
				LockCooldownUntil = 0,
			}
			player.RespawnLocation = spawnPart
		end
	end
end

function BaseService.IsLocked(owner)
	local base = State.Bases[owner]
	if not base then
		return false
	end

	return time() < base.LockedUntil
end

function BaseService.TryLock(owner, duration, cooldown)
	local base = State.Bases[owner]
	if not base then
		return false, "No base"
	end

	if time() < base.LockCooldownUntil then
		return false, "Cooldown active"
	end

	base.LockedUntil = time() + duration
	base.LockCooldownUntil = time() + cooldown
	return true
end

return BaseService
