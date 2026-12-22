-- Teste pentru CoinLogic. In Studio: pune intr-un Script in ServerScriptService si
-- da Run (F8); rezultatul apare in Output. Pe PC cu Luau CLI: luau CoinLogic.spec.lua
local CoinLogic = require(game:GetService("ReplicatedStorage").CoinLogic)

local passed, failed = 0, 0
local function test(name, fn)
	local ok, err = pcall(fn)
	if ok then
		passed += 1
		print("PASS  " .. name)
	else
		failed += 1
		print("FAIL  " .. name .. " -> " .. tostring(err))
	end
end

test("valoarea monedelor", function()
	assert(CoinLogic.valueOf("Bronze") == 1)
	assert(CoinLogic.valueOf("Silver") == 5)
	assert(CoinLogic.valueOf("Gold") == 20)
	assert(CoinLogic.valueOf("Necunoscut") == 0)
	assert(CoinLogic.valueOf(nil) == 0)
end)

test("cooldown colectare", function()
	assert(CoinLogic.canCollect(nil, 10) == true)
	assert(CoinLogic.canCollect(10, 10.1) == false)
	assert(CoinLogic.canCollect(10, 10.25) == true)
end)

test("addCoins aduna si respecta plafonul", function()
	assert(CoinLogic.addCoins(0, 5) == 5)
	assert(CoinLogic.addCoins(CoinLogic.MAX_COINS - 1, 20) == CoinLogic.MAX_COINS)
end)

test("addCoins ignora sume invalide", function()
	assert(CoinLogic.addCoins(7, -3) == 7)
	assert(CoinLogic.addCoins(7, 0) == 7)
	assert(CoinLogic.addCoins(7, 0 / 0) == 7)
	assert(CoinLogic.addCoins(7, "10") == 7)
end)

test("sanitizeSaved curata date corupte", function()
	assert(CoinLogic.sanitizeSaved(nil) == 0)
	assert(CoinLogic.sanitizeSaved("abc") == 0)
	assert(CoinLogic.sanitizeSaved(-5) == 0)
	assert(CoinLogic.sanitizeSaved(0 / 0) == 0)
	assert(CoinLogic.sanitizeSaved(12.9) == 12)
	assert(CoinLogic.sanitizeSaved(10 ^ 12) == CoinLogic.MAX_COINS)
end)

print(("Rezultat: %d trecute, %d picate"):format(passed, failed))
assert(failed == 0, "Exista teste picate")
