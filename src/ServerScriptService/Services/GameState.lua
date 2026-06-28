local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared:WaitForChild("GameConfig"))

local GameState = {
	Players = {},
	Bases = {},
	Carry = {},
}

local function ensurePlayerState(player)
	if not GameState.Players[player] then
		GameState.Players[player] = {
			Cash = GameConfig.StartingCash,
			Rebirths = 0,
			Multiplier = 1,
			Units = {},
		}
	end

	return GameState.Players[player]
end

local function cleanupPlayerState(player)
	GameState.Players[player] = nil
	GameState.Carry[player] = nil
	GameState.Bases[player] = nil
end

Players.PlayerAdded:Connect(ensurePlayerState)
Players.PlayerRemoving:Connect(cleanupPlayerState)

for _, player in Players:GetPlayers() do
	ensurePlayerState(player)
end

return {
	EnsurePlayerState = ensurePlayerState,
	CleanupPlayerState = cleanupPlayerState,
	Data = GameState,
}
