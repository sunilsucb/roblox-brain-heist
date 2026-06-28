local Players = game:GetService("Players")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "BrainHeistHud"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local label = Instance.new("TextLabel")
label.Size = UDim2.new(0, 320, 0, 90)
label.Position = UDim2.new(0, 20, 0, 20)
label.BackgroundTransparency = 0.25
label.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
label.TextColor3 = Color3.fromRGB(255, 255, 255)
label.TextXAlignment = Enum.TextXAlignment.Left
label.TextYAlignment = Enum.TextYAlignment.Top
label.TextSize = 22
label.Font = Enum.Font.GothamBold
label.Parent = screenGui

local function refresh()
	local leaderstats = player:FindFirstChild("leaderstats")
	if not leaderstats then
		return
	end

	local cash = leaderstats:FindFirstChild("Cash")
	local rebirths = leaderstats:FindFirstChild("Rebirths")
	label.Text = string.format("Cash: $%s\nRebirths: %s\nTip: buy, defend, steal.", cash and cash.Value or 0, rebirths and rebirths.Value or 0)
end

task.spawn(function()
	while true do
		task.wait(0.5)
		refresh()
	end
end)
