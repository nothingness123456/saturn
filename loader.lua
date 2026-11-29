-- Saturn loader: one line for every supported game
--   loadstring(game:HttpGet("https://raw.githubusercontent.com/nothingness123456/saturn/main/loader.lua"))()
-- Picks the game's script by game.GameId (one id covers all of a game's places) and runs it from Luarmor.
-- Keys: Luarmor's key check library (sdkapi-public.luarmor.net/library.lua). A saved / preset key is checked
-- and used; otherwise a Saturn window (the same UI library as the menu) asks for one. A good key is saved in
-- the executor's workspace (saturn_key.txt), so after a teleport or rejoin the line just runs.
local GET_KEY_LINK = "https://ads.luarmor.net/get_key?for=Saturn_Hub_Key-RrEImuDSQDVn" -- the Luarmor key link (https://ads.luarmor.net/get_key?for=...): copied by "Get key"
local KEY_FILE = "saturn_key.txt"
local LIBRARY_LOADER = "https://raw.githubusercontent.com/tntntnv2-afk/saturn-/main/loader.lua"
local LIBRARY_CACHE = "Saturn/library_cache.lua"
local GAMES = {
	[10778033190] = { "1a81b0221817c78571e047c159f88c8a", "Anime Champions X" },
	[7174773198] = { "c68850d3eaf4c4180744efd24d93ecc0", "Vox Seas" },
	[10419211403] = { "5aed8a35edc9e5e61cb7c03ac11cd62a", "Unbound Cultivation" },
	[2655311011] = { "a903a3ae5752b16a7c45c62a0f9487b8", "Anime Dimensions" },
	[2493491482] = { "a903a3ae5752b16a7c45c62a0f9487b8", "Anime Dimensions" },
	[4658598196] = { "9a956a5e7030096665654d1f28c1e83c", "AOT Revolution" },
}
local entry = GAMES[game.GameId]
if not entry then
	warn("[Saturn] this game isn't supported (GameId " .. tostring(game.GameId) .. ")")
	return
end
local G = getgenv()
local okLib, api = pcall(function()
	return loadstring(game:HttpGet("https://sdkapi-public.luarmor.net/library.lua"))()
end)
if not okLib or type(api) ~= "table" then
	warn("[Saturn] couldn't reach Luarmor: " .. tostring(api))
	return
end
api.script_id = entry[1]

local MESSAGES = {
	KEY_VALID = "Key accepted",
	KEY_EXPIRED = "That key has expired: get a new one",
	KEY_BANNED = "That key is banned",
	KEY_HWID_LOCKED = "That key is locked to another device",
	KEY_INCORRECT = "That key doesn't exist",
	KEY_INVALID = "That's not a valid key",
}
local function clean(key)
	return (tostring(key or ""):gsub("%s", ""))
end
local function check(key)
	key = clean(key)
	if key == "" then
		return false, "Paste your key first"
	end
	local ok, result = pcall(api.check_key, key)
	if not ok or type(result) ~= "table" then
		return false, "Couldn't check the key: " .. tostring(result)
	end
	return result.code == "KEY_VALID", MESSAGES[result.code] or tostring(result.message or result.code)
end
local function start(key)
	key = clean(key)
	script_key = key
	G.script_key = key
	pcall(writefile, KEY_FILE, key)
	api.load_script()
end

-- (a key set before running (script_key = "...") or the one saved last time)
local saved = G.script_key or script_key
if (type(saved) ~= "string" or saved == "") and type(isfile) == "function" then
	local okF, has = pcall(isfile, KEY_FILE)
	if okF and has then
		saved = readfile(KEY_FILE)
	end
end
if type(saved) == "string" and saved ~= "" then
	if check(saved) then
		start(saved)
		return
	end
	pcall(delfile, KEY_FILE)
end

-- the key window: the Saturn UI library itself (the same one the menu uses; the menu's own copy replaces it)
local okUi, Library = pcall(function()
	local okRemote, remote = pcall(function()
		return loadstring(game:HttpGet(LIBRARY_LOADER), "=Saturn loader")()
	end)
	if okRemote and type(remote) == "table" then
		return remote
	end
	return loadstring(readfile(LIBRARY_CACHE), "=Saturn")()
end)
if not okUi or type(Library) ~= "table" then
	warn("[Saturn] couldn't load the UI: run it again with your key first: script_key = \"YOUR KEY\";")
	return
end
Library.Lowercase = false
pcall(Library.SetFolder, Library, "Saturn/Key")
local Window = Library:CreateWindow({
	Title = "Saturn",
	Subtitle = entry[2],
	Footer = "Saturn · Key",
	FooterRight = "v1.0",
	Width = 560,
	Height = 300,
	ToggleKey = "RightControl",
})
local Tab = Window:AddTab("Key", "lock")
local Enter = Tab:AddLeftGroupbox("Enter your key")
Enter:AddInput("SaturnKeyInput", { Text = "Key", Default = "", Placeholder = "Paste your key here" })
local status = Enter:AddLabel("Paste your key, then check it.", true)
local function say(text)
	pcall(status.SetText, status, text)
end
local busy, lastTry = false, 0
Enter:AddButton({
	Text = "Check key",
	Func = function()
		-- (one check every 3 s at most: the key server is not to be spammed)
		if busy or os.clock() - lastTry < 3 then
			return
		end
		busy, lastTry = true, os.clock()
		local key = Library.Options.SaturnKeyInput and Library.Options.SaturnKeyInput.Value or ""
		say("Checking...")
		local valid, message = check(key)
		say(message)
		busy = false
		if valid then
			pcall(Library.Notify, Library, { Title = "Saturn", Description = "Key accepted: loading " .. entry[2], Time = 4 })
			task.wait(0.6)
			pcall(Library.Unload, Library)
			start(key)
		end
	end,
})
local Get = Tab:AddRightGroupbox("Get a key")
Get:AddLabel("Open the key link in your browser, finish the steps, then paste the key on the left.", true)
Get:AddButton({
	Text = "Copy key link",
	Func = function()
		if GET_KEY_LINK == "" then
			pcall(Library.Notify, Library, { Title = "Saturn", Description = "No key link yet: ask in the server for a key", Time = 5 })
			return
		end
		if type(setclipboard) == "function" then
			pcall(setclipboard, GET_KEY_LINK)
			pcall(Library.Notify, Library, { Title = "Saturn", Description = "Key link copied: open it in your browser", Time = 5 })
		else
			pcall(Library.Notify, Library, { Title = "Saturn", Description = GET_KEY_LINK, Time = 10 })
		end
	end,
})
Get:AddLabel("Your key is remembered on this device, so you only enter it once.", true)
pcall(Tab.Select, Tab)
