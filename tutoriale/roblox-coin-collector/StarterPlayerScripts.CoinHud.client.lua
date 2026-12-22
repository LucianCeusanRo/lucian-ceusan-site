-- LocalScript: StarterPlayer/StarterPlayerScripts/CoinHud
-- Doar afisare. Serverul decide scorul; clientul nu poate "da" monede.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local coinUpdate = ReplicatedStorage:WaitForChild("CoinUpdate")

local gui = Instance.new("ScreenGui")
gui.Name = "CoinHud"
gui.ResetOnSpawn = false
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local label = Instance.new("TextLabel")
label.Size = UDim2.new(0, 260, 0, 50)
label.Position = UDim2.new(0.5, -130, 0, 12)
label.BackgroundTransparency = 0.4
label.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
label.TextColor3 = Color3.fromRGB(255, 220, 90)
label.TextScaled = true
label.Font = Enum.Font.GothamBold
label.Text = "Monede: 0"
label.Parent = gui

coinUpdate.OnClientEvent:Connect(function(total, gained)
	label.Text = "Monede: " .. total .. (gained > 0 and ("  (+" .. gained .. ")") or "")
end)
