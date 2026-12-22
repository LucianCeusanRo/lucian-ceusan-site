# Roblox Coin Collector (example for the "Roblox cu AI" tutorial)

Guide (RO): https://lucian-ceusan.vercel.app/tutoriale/roblox-ai

| File | Where it goes in Roblox Studio |
| --- | --- |
| ReplicatedStorage.CoinLogic.lua | ModuleScript in ReplicatedStorage, named CoinLogic |
| ServerScriptService.CoinGame.server.lua | Script in ServerScriptService, named CoinGame |
| StarterPlayerScripts.CoinHud.client.lua | LocalScript in StarterPlayerScripts, named CoinHud |
| CoinLogic.spec.lua | Script in ServerScriptService (run with F8), or run with the Luau CLI |

Also create a RemoteEvent named CoinUpdate in ReplicatedStorage.

Tested: the pure logic in CoinLogic (5 tests pass with the Luau CLI). Not run inside Roblox Studio by the author.
