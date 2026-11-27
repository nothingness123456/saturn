-- Saturn loader: one line for every supported game
--   loadstring(game:HttpGet("https://raw.githubusercontent.com/nothingness123456/saturn/main/loader.lua"))()
-- (your key goes first: script_key = "YOUR KEY"; then the line above)
-- Picks the game's script by game.GameId (one id covers all of a game's places) and runs it from Luarmor.
-- After a teleport or rejoin, run the line again.
local SELF = "https://raw.githubusercontent.com/nothingness123456/saturn/main/loader.lua"
local LUARMOR = "https://api.luarmor.net/files/v3/loaders/%s.lua"
local GAMES = {
	[10778033190] = "1a81b0221817c78571e047c159f88c8a", -- Anime Champions X
	[7174773198] = "c68850d3eaf4c4180744efd24d93ecc0", -- Vox Seas
	[10419211403] = "5aed8a35edc9e5e61cb7c03ac11cd62a", -- Unbound Cultivation
	[2655311011] = "a903a3ae5752b16a7c45c62a0f9487b8", -- Anime Dimensions
	[2493491482] = "a903a3ae5752b16a7c45c62a0f9487b8", -- Anime Dimensions (raid lobby)
}
local id = GAMES[game.GameId]
if not id then
	warn("[Saturn] this game isn't supported (GameId " .. tostring(game.GameId) .. ")")
	return
end
local G = getgenv()
-- (the Luarmor key, if the script needs one: set as script_key before this loader ran)
local key = G.script_key or script_key
if type(key) == "string" and key ~= "" then
	G.script_key = key
	script_key = key
else
	key = nil
end
local ok, source = pcall(game.HttpGet, game, LUARMOR:format(id))
if not ok or type(source) ~= "string" or source == "" then
	warn("[Saturn] couldn't reach Luarmor: " .. tostring(source))
	return
end
local run, err = loadstring(source)
if not run then
	warn("[Saturn] the Luarmor loader didn't compile: " .. tostring(err))
	return
end
run()
