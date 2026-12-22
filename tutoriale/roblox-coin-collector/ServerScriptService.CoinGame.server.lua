-- Script (server): ServerScriptService/CoinGame
-- Face harta mica de monede, tine scorul pe server si il salveaza in DataStore.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local CoinLogic = require(ReplicatedStorage:WaitForChild("CoinLogic"))
local coinUpdate = ReplicatedStorage:WaitForChild("CoinUpdate") -- RemoteEvent

local store = DataStoreService:GetDataStore("PlayerCoins_v1")
local RESPAWN_SECONDS = 5
local lastCollect = {} -- [Player] = os.clock() la ultima colectare
local canSave = {} -- [Player] = true doar daca incarcarea a reusit

local function keyFor(player)
	return "User_" .. player.UserId
end

-- 1) Monede generate din script (in cerc, in jurul lui 0,0,0)
local coinsFolder = Instance.new("Folder")
coinsFolder.Name = "Coins"
coinsFolder.Parent = workspace

local KINDS = { "Bronze", "Bronze", "Bronze", "Silver", "Gold" }
local COLORS = {
	Bronze = Color3.fromRGB(205, 127, 50),
	Silver = Color3.fromRGB(200, 200, 210),
	Gold = Color3.fromRGB(255, 200, 40),
}

local function onCoinTouched(coin, hit)
	local player = Players:GetPlayerFromCharacter(hit.Parent)
	if not player or not coin:GetAttribute("Active") then
		return
	end
	local now = os.clock()
	if not CoinLogic.canCollect(lastCollect[player], now) then
		return
	end
	lastCollect[player] = now

	coin:SetAttribute("Active", false)
	coin.Transparency = 1
	local value = CoinLogic.valueOf(coin:GetAttribute("Kind"))
	local stat = player:FindFirstChild("leaderstats") and player.leaderstats:FindFirstChild("Coins")
	if stat then
		stat.Value = CoinLogic.addCoins(stat.Value, value)
		coinUpdate:FireClient(player, stat.Value, value) -- doar pentru afisare
	end

	task.delay(RESPAWN_SECONDS, function()
		coin.Transparency = 0
		coin:SetAttribute("Active", true)
	end)
end

for i = 1, 20 do
	local angle = (i / 20) * math.pi * 2
	local kind = KINDS[(i - 1) % #KINDS + 1]
	local coin = Instance.new("Part")
	coin.Name = "Coin"
	coin.Shape = Enum.PartType.Ball
	coin.Size = Vector3.new(2, 2, 2)
	coin.Anchored = true
	coin.CanCollide = false
	coin.Color = COLORS[kind]
	coin.Material = Enum.Material.Metal
	coin.Position = Vector3.new(math.cos(angle) * 20, 3, math.sin(angle) * 20)
	coin:SetAttribute("Kind", kind)
	coin:SetAttribute("Active", true)
	coin.Touched:Connect(function(hit)
		onCoinTouched(coin, hit)
	end)
	coin.Parent = coinsFolder
end

-- 2) Incarcare / salvare
local function onPlayerAdded(player)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	local coins = Instance.new("IntValue")
	coins.Name = "Coins"
	coins.Parent = leaderstats
	leaderstats.Parent = player

	local ok, saved = pcall(function()
		return store:GetAsync(keyFor(player))
	end)
	if ok then
		coins.Value = CoinLogic.sanitizeSaved(saved)
		canSave[player] = true
		coinUpdate:FireClient(player, coins.Value, 0)
	else
		warn("Nu am putut incarca datele pentru " .. player.Name .. ": " .. tostring(saved))
		-- NU salvam peste datele vechi daca incarcarea a esuat
	end
end

local function savePlayer(player)
	if not canSave[player] then
		return
	end
	local stat = player:FindFirstChild("leaderstats") and player.leaderstats:FindFirstChild("Coins")
	if not stat then
		return
	end
	local ok, err = pcall(function()
		store:UpdateAsync(keyFor(player), function()
			return stat.Value
		end)
	end)
	if not ok then
		warn("Salvare esuata pentru " .. player.Name .. ": " .. tostring(err))
	end
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in Players:GetPlayers() do
	task.spawn(onPlayerAdded, player)
end

Players.PlayerRemoving:Connect(function(player)
	savePlayer(player)
	lastCollect[player] = nil
	canSave[player] = nil
end)

game:BindToClose(function()
	for _, player in Players:GetPlayers() do
		savePlayer(player)
	end
end)
