-- ModuleScript: ReplicatedStorage/CoinLogic
-- Logica pura (fara Instance-uri), ca sa poata fi testata usor.
local CoinLogic = {}

CoinLogic.MAX_COINS = 1000000
CoinLogic.COOLDOWN_SECONDS = 0.2
CoinLogic.COIN_VALUES = {
	Bronze = 1,
	Silver = 5,
	Gold = 20,
}

-- Valoarea unei monede dupa tip; tip necunoscut = 0
function CoinLogic.valueOf(kind)
	return CoinLogic.COIN_VALUES[kind] or 0
end

-- Previne dublu-colectarea la atingeri foarte apropiate
function CoinLogic.canCollect(lastTime, now)
	return lastTime == nil or (now - lastTime) >= CoinLogic.COOLDOWN_SECONDS
end

-- Aduna monede, cu plafon; sume invalide se ignora
function CoinLogic.addCoins(current, amount)
	if type(amount) ~= "number" or amount ~= amount or amount <= 0 then
		return current
	end
	return math.min(current + amount, CoinLogic.MAX_COINS)
end

-- Curata ce vine din DataStore (poate fi nil, text, negativ, NaN etc.)
function CoinLogic.sanitizeSaved(value)
	if type(value) ~= "number" or value ~= value or value < 0 then
		return 0
	end
	return math.min(math.floor(value), CoinLogic.MAX_COINS)
end

return CoinLogic
