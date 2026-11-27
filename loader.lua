-- Saturn loader: one line for every supported game
--   loadstring(game:HttpGet("https://raw.githubusercontent.com/nothingness123456/saturn/main/loader.lua"))()
-- Picks the game's script by game.GameId (one id covers all of a game's places) and runs it from Luarmor.
-- Keys: Luarmor's key check library (sdkapi-public.luarmor.net/library.lua): a saved / preset key is checked
-- and used; otherwise a small key box asks for one ("Get key" copies the key link). A good key is saved in the
-- executor's workspace (saturn_key.txt), so after a teleport or rejoin the line just runs.
local GET_KEY_LINK = "" -- the Luarmor key link (https://ads.luarmor.net/get_key?for=...): shown by "Get key"
local KEY_FILE = "saturn_key.txt"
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
local okLib, api = pcall(function()
	return loadstring(game:HttpGet("https://sdkapi-public.luarmor.net/library.lua"))()
end)
if not okLib or type(api) ~= "table" then
	warn("[Saturn] couldn't reach Luarmor: " .. tostring(api))
	return
end
api.script_id = id

local MESSAGES = {
	KEY_VALID = "Key accepted",
	KEY_EXPIRED = "That key has expired: get a new one",
	KEY_BANNED = "That key is banned",
	KEY_HWID_LOCKED = "That key is locked to another device",
	KEY_INCORRECT = "That key doesn't exist",
	KEY_INVALID = "That's not a valid key",
}
local function check(key)
	key = tostring(key or ""):gsub("%s", "")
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
	key = tostring(key):gsub("%s", "")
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
	local valid = check(saved)
	if valid then
		start(saved)
		return
	end
	pcall(delfile, KEY_FILE)
end

-- the key box
local parent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui")
local gui = Instance.new("ScreenGui")
gui.Name = "SaturnKey"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function()
	gui.Parent = parent
end)
if not gui.Parent then
	gui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
end
local PURPLE = Color3.fromRGB(150, 80, 255)
local function corner(object, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = object
end
local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(340, 190)
frame.Position = UDim2.fromScale(0.5, 0.5)
frame.AnchorPoint = Vector2.new(0.5, 0.5)
frame.BackgroundColor3 = Color3.fromRGB(18, 16, 26)
frame.Active = true
frame.Draggable = true
frame.Parent = gui
corner(frame, 10)
local stroke = Instance.new("UIStroke")
stroke.Color = PURPLE
stroke.Thickness = 1.5
stroke.Parent = frame
local function label(text, y, size, color, bold)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = UDim2.new(1, -32, 0, size + 6)
	l.Position = UDim2.fromOffset(16, y)
	l.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
	l.TextSize = size
	l.TextColor3 = color
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextWrapped = true
	l.Text = text
	l.Parent = frame
	return l
end
label("Saturn", 12, 20, Color3.new(1, 1, 1), true)
label("Enter your key to continue", 38, 13, Color3.fromRGB(170, 165, 190), false)
local box = Instance.new("TextBox")
box.Size = UDim2.new(1, -32, 0, 34)
box.Position = UDim2.fromOffset(16, 64)
box.BackgroundColor3 = Color3.fromRGB(30, 27, 42)
box.TextColor3 = Color3.new(1, 1, 1)
box.PlaceholderText = "Paste key here"
box.PlaceholderColor3 = Color3.fromRGB(110, 105, 130)
box.Font = Enum.Font.Gotham
box.TextSize = 14
box.ClearTextOnFocus = false
box.Text = ""
box.Parent = frame
corner(box, 6)
local status = label("", 104, 12, Color3.fromRGB(255, 120, 140), false)
local function button(text, x, primary)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0.5, -22, 0, 34)
	b.Position = UDim2.new(x, x == 0 and 16 or 6, 0, 140)
	b.BackgroundColor3 = primary and PURPLE or Color3.fromRGB(40, 36, 56)
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 14
	b.Text = text
	b.AutoButtonColor = true
	b.Parent = frame
	corner(b, 6)
	return b
end
local getKey = button("Get key", 0, false)
local checkKey = button("Check key", 0.5, true)

getKey.MouseButton1Click:Connect(function()
	if GET_KEY_LINK == "" then
		status.Text = "No key link set up yet: ask in the server for a key"
		return
	end
	if type(setclipboard) == "function" then
		pcall(setclipboard, GET_KEY_LINK)
		status.TextColor3 = Color3.fromRGB(140, 220, 160)
		status.Text = "Key link copied: open it in your browser"
	else
		status.Text = GET_KEY_LINK
	end
end)
local busy, lastTry = false, 0
checkKey.MouseButton1Click:Connect(function()
	-- (one check every 3 s at most: the key server is not to be spammed)
	if busy or os.clock() - lastTry < 3 then
		return
	end
	busy, lastTry = true, os.clock()
	status.TextColor3 = Color3.fromRGB(170, 165, 190)
	status.Text = "Checking..."
	local valid, message = check(box.Text)
	if valid then
		status.TextColor3 = Color3.fromRGB(140, 220, 160)
		status.Text = message
		task.wait(0.4)
		gui:Destroy()
		start(box.Text)
	else
		status.TextColor3 = Color3.fromRGB(255, 120, 140)
		status.Text = message
	end
	busy = false
end)
