local GET_KEY_LINK = "https://ads.luarmor.net/get_key?for=Saturn_Hub_Key-RrEImuDSQDVn"
local KEY_FILE = "saturn_key.txt"
local GAMES = {
	[10778033190] = { "1a81b0221817c78571e047c159f88c8a", "Anime Champions X" },
	[7174773198] = { "c68850d3eaf4c4180744efd24d93ecc0", "Vox Seas" },
	[10419211403] = { "5aed8a35edc9e5e61cb7c03ac11cd62a", "Unbound Cultivation" },
	[2655311011] = { "a903a3ae5752b16a7c45c62a0f9487b8", "Anime Dimensions" },
	[2493491482] = { "a903a3ae5752b16a7c45c62a0f9487b8", "Anime Dimensions" },
	[4658598196] = { "9a956a5e7030096665654d1f28c1e83c", "AOT Revolution" },
	[10774764208] = { "0ba28d3a7098f2ff6478e9a9aa5c57e6", "Anime Pixel Legends" },
	[10778875696] = { "aac95690228c4f223167e38105ef10d8", "Rob Rush" },
	[10310616158] = { "a6fe34ee3baa4e301ad984fbdb837c68", "Tale of Cultivation" },
}
do
	local started = os.clock()
	while (game.GameId == 0 or not game:IsLoaded()) and os.clock() - started < 120 do
		task.wait(0.1)
	end
end
local entry = GAMES[game.GameId]
if not entry then
	warn("[Saturn] this game isn't supported (GameId " .. tostring(game.GameId) .. ")")
	return
end
local G = getgenv()
local RELOAD = [[
for _ = 1, 10 do
	local ok, source = pcall(function()
		return game:HttpGet("https://raw.githubusercontent.com/nothingness123456/saturn/main/loader.lua")
	end)
	local run = ok and type(source) == "string" and #source > 500 and loadstring(source)
	if run then
		run()
		break
	end
	task.wait(3)
end]]
G.SaturnAD_Loader = RELOAD
G.SaturnAPLLoader = RELOAD
G.SaturnTOCLoader = RELOAD
local function saturnScreen(subtitle)
	local G = getgenv()
	local running = G.SaturnScreen
	if type(running) == "table" and running.JobId == game.JobId and not running.Closed then
		return running
	end
	local Tweens = game:GetService("TweenService")
	local BACK, PANEL, FIELD = Color3.fromRGB(7, 7, 10), Color3.fromRGB(12, 13, 16), Color3.fromRGB(17, 18, 21)
	local LINE, SILVER, MUTED = Color3.fromRGB(42, 43, 49), Color3.fromRGB(230, 232, 236), Color3.fromRGB(130, 134, 143)
	local RED = Color3.fromRGB(229, 72, 77)
	local function new(class, props, parent)
		local object = Instance.new(class)
		if object:IsA("GuiObject") then
			object.BorderSizePixel = 0
		end
		for key, value in pairs(props) do
			object[key] = value
		end
		object.Parent = parent
		return object
	end
	local function round(object, radius)
		new("UICorner", { CornerRadius = radius and UDim.new(0, radius) or UDim.new(1, 0) }, object)
		return object
	end
	local function tween(object, seconds, props, ...)
		Tweens:Create(object, TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, ...), props):Play()
	end
	local parent
	pcall(function()
		parent = gethui and gethui()
	end)
	if typeof(parent) ~= "Instance" then
		local ok, core = pcall(function()
			local service = game:GetService("CoreGui")
			Instance.new("Folder", service):Destroy()
			return service
		end)
		parent = ok and core or game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
	end
	local Gui = new("ScreenGui", { Name = "SaturnLoading", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 9600, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, parent)
	local Back = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BACK, BackgroundTransparency = 1 }, Gui)
	tween(Back, 0.4, { BackgroundTransparency = 0.12 })
	for _ = 1, 40 do
		local size = math.random() < 0.25 and 3 or 2
		local star = round(new("Frame", { Size = UDim2.fromOffset(size, size), Position = UDim2.fromScale(math.random(), math.random()), BackgroundColor3 = SILVER, BackgroundTransparency = 0.9 }, Back))
		tween(star, 0.8 + math.random() * 2, { BackgroundTransparency = 0.35 }, -1, true)
	end
	local Center = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(360, 320), BackgroundTransparency = 1 }, Back)
	local view = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	new("UIScale", { Scale = math.clamp(math.min(view.X / 480, view.Y / 420), 0.55, 1) }, Center)

	local screen = { JobId = game.JobId, Closed = false, Value = 0, Asking = false }
	local since = os.clock()

	local Logo = new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(180, 90), BackgroundTransparency = 1 }, Center)
	local sheet
	pcall(function()
		local path = "Saturn/assets/saturn_logo_anim_v1.png"
		local asset = getcustomasset or getsynasset
		if asset and isfile(path) then
			sheet = asset(path)
		end
	end)
	if type(sheet) == "string" and sheet ~= "" then
		local image = new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = sheet, ImageRectSize = Vector2.new(160, 80) }, Logo)
		task.spawn(function()
			while not screen.Closed do
				local frame = math.floor(os.clock() * 30) % 60
				image.ImageRectOffset = Vector2.new(frame % 6 * 160, math.floor(frame / 6) * 80)
				task.wait(1 / 30)
			end
		end)
	else
		local function ring(z)
			local object = round(new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(128, 34), Rotation = -16, BackgroundTransparency = 1, ZIndex = z }, Logo))
			return new("UIStroke", { Color = SILVER, Thickness = 4, Transparency = 0.1 }, object)
		end
		ring(1)
		local planet = round(new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(62, 62), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 2 }, Logo))
		new("UIGradient", { Rotation = 55, Color = ColorSequence.new(SILVER, Color3.fromRGB(70, 72, 80)) }, planet)
		new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(0.52, 0), NumberSequenceKeypoint.new(1, 0) }) }, ring(3))
	end

	local function label(text, y, height, size, color, font, where, props)
		local object = new("TextLabel", { Text = text, Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, height), BackgroundTransparency = 1, TextColor3 = color, TextSize = size, Font = font, TextTruncate = Enum.TextTruncate.AtEnd }, where)
		for key, value in pairs(props or {}) do
			object[key] = value
		end
		return object
	end
	label("Saturn", 98, 32, 28, SILVER, Enum.Font.GothamBold, Center)
	label(subtitle, 130, 20, 14, MUTED, Enum.Font.Gotham, Center)

	local Loading = new("Frame", { Position = UDim2.fromOffset(30, 176), Size = UDim2.fromOffset(300, 60), BackgroundTransparency = 1 }, Center)
	local Bar = round(new("Frame", { Size = UDim2.new(1, 0, 0, 4), BackgroundColor3 = LINE }, Loading))
	local Fill = round(new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = SILVER }, Bar))
	local Status = label("Loading", 14, 18, 13, MUTED, Enum.Font.Gotham, Loading, { TextXAlignment = Enum.TextXAlignment.Left })
	local Percent = label("0%", 14, 18, 13, SILVER, Enum.Font.GothamMedium, Loading, { TextXAlignment = Enum.TextXAlignment.Right })
	Fill:GetPropertyChangedSignal("Size"):Connect(function()
		Percent.Text = math.floor(Fill.Size.X.Scale * 100 + 0.5) .. "%"
	end)

	function screen:Set(value, text, seconds)
		since = os.clock()
		if self.Closed then
			return
		end
		self.Value = math.max(self.Value, math.clamp(value, 0, 1))
		if text then
			Status.Text = text
		end
		tween(Fill, seconds or 0.4, { Size = UDim2.fromScale(self.Value, 1) })
	end
	function screen:Close()
		if self.Closed then
			return
		end
		self.Closed = true
		if G.SaturnScreen == self then
			G.SaturnScreen = nil
		end
		for _, object in ipairs(Gui:GetDescendants()) do
			if object:IsA("UIStroke") then
				tween(object, 0.25, { Transparency = 1 })
			elseif object:IsA("GuiObject") then
				local props = { BackgroundTransparency = 1 }
				if object:IsA("TextLabel") or object:IsA("TextBox") or object:IsA("TextButton") then
					props.TextTransparency = 1
				elseif object:IsA("ImageLabel") then
					props.ImageTransparency = 1
				end
				tween(object, 0.25, props)
			end
		end
		task.delay(0.3, function()
			Gui:Destroy()
		end)
	end
	function screen:Done()
		self:Set(1, "Ready")
		task.delay(0.7, function()
			self:Close()
		end)
	end
	function screen:AskKey(message, check, link)
		self.Asking = true
		Loading.Visible = false
		local Keys = new("Frame", { Position = UDim2.fromOffset(0, 170), Size = UDim2.fromOffset(360, 150), BackgroundTransparency = 1 }, Center)
		local Holder = round(new("Frame", { Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = PANEL }, Keys), 10)
		local Edge = new("UIStroke", { Color = LINE, Thickness = 1 }, Holder)
		local Box = new("TextBox", { Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -28, 1, 0), BackgroundTransparency = 1, Text = "", PlaceholderText = "Enter your key", PlaceholderColor3 = MUTED, TextColor3 = SILVER, TextSize = 14, Font = Enum.Font.Gotham, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, ClipsDescendants = true }, Holder)
		local function button(text, x, width, color, textColor)
			local object = round(new("TextButton", { Position = UDim2.fromOffset(x, 56), Size = UDim2.fromOffset(width, 42), BackgroundColor3 = color, Text = text, TextColor3 = textColor, TextSize = 14, Font = Enum.Font.GothamMedium, AutoButtonColor = true }, Keys), 10)
			return object
		end
		local Get = button("Get key", 0, 116, FIELD, SILVER)
		new("UIStroke", { Color = LINE, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, Get)
		local Go = button("Continue", 126, 234, SILVER, BACK)
		local Note = label("", 108, 34, 13, MUTED, Enum.Font.Gotham, Keys, { TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
		local X = round(new("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(34, 34), BackgroundColor3 = FIELD, Text = "×", TextColor3 = MUTED, TextSize = 20, Font = Enum.Font.Gotham }, Center), 9)
		local function say(text, bad)
			Note.Text = text or ""
			Note.TextColor3 = bad and RED or MUTED
			Edge.Color = bad and RED or LINE
		end
		say(message, message ~= nil)
		local answer = Instance.new("BindableEvent")
		local finished, busy, last = false, false, -10
		local function finish(key)
			if not finished then
				finished = true
				answer:Fire(key)
			end
		end
		local function try()
			if busy or finished or os.clock() - last < 3 then
				return
			end
			busy = true
			Go.Text = "Checking"
			say("")
			local key = Box.Text
			local ok, valid, text = pcall(check, key)
			busy, last = false, os.clock()
			Go.Text = "Continue"
			if not ok then
				valid, text = false, "Couldn't check the key, try again"
			end
			say(text, not valid)
			if valid then
				finish(key)
			end
		end
		Go.Activated:Connect(function()
			task.spawn(try)
		end)
		Box.FocusLost:Connect(function(enter)
			if enter then
				task.spawn(try)
			end
		end)
		Get.Activated:Connect(function()
			local copy = setclipboard or toclipboard
			if type(copy) == "function" and pcall(copy, link) then
				say("Link copied, open it in your browser")
			else
				Box.Text = link
				say("Open this link in your browser")
			end
		end)
		X.Activated:Connect(function()
			finish(nil)
			self:Close()
		end)
		local key = answer.Event:Wait()
		self.Asking = false
		if key and not self.Closed then
			Keys:Destroy()
			X:Destroy()
			Loading.Visible = true
		end
		return key
	end
	task.spawn(function()
		while not screen.Closed do
			task.wait(1)
			if screen.Asking then
				since = os.clock()
			elseif os.clock() - since > 90 then
				screen:Close()
			end
		end
	end)
	G.SaturnScreen = screen
	return screen
end

local isAD = entry[2] == "Anime Dimensions"
local hidden = isAD and pcall(function()
	assert(readfile("Saturn/AD/loading_screen.txt") == "0")
end)
local screen
local function show()
	local ok, made = pcall(saturnScreen, entry[2])
	screen = ok and made or nil
	if not ok then
		warn("[Saturn] " .. tostring(made))
	end
end
local function step(value, text)
	if screen then
		pcall(screen.Set, screen, value, text)
	end
end
if isAD and not hidden then
	show()
end
step(0.03, "Connecting")
local okLib, api
for try = 1, 5 do
	okLib, api = pcall(function()
		return loadstring(game:HttpGet("https://sdkapi-public.luarmor.net/library.lua"))()
	end)
	if okLib and type(api) == "table" then
		break
	end
	task.wait(try)
end
if not okLib or type(api) ~= "table" then
	warn("[Saturn] couldn't reach Luarmor: " .. tostring(api))
	step(0.03, "Couldn't connect, run it again")
	if screen then
		task.delay(5, function()
			pcall(screen.Close, screen)
		end)
	end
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
		return false, "Couldn't check the key: " .. tostring(result), true
	end
	return result.code == "KEY_VALID", MESSAGES[result.code] or tostring(result.message or result.code), MESSAGES[result.code] == nil
end
local function start(key)
	key = clean(key)
	script_key = key
	G.script_key = key
	pcall(writefile, KEY_FILE, key)
	step(0.12, "Loading " .. entry[2])
	if screen and (hidden or not isAD) then
		task.delay(1, function()
			pcall(screen.Done, screen)
		end)
	elseif screen then
		local before = G.SaturnADRuntime
		task.spawn(function()
			while not screen.Closed do
				local now = G.SaturnADRuntime
				if type(now) == "table" and now ~= before and now.Ready then
					pcall(screen.Done, screen)
					return
				end
				task.wait(0.5)
			end
		end)
	end
	api.load_script()
end

step(0.08, "Checking your key")
local saved = G.script_key or script_key
local problem
if (type(saved) ~= "string" or saved == "") and type(isfile) == "function" then
	local okF, has = pcall(isfile, KEY_FILE)
	if okF and has then
		saved = readfile(KEY_FILE)
	end
end
if type(saved) == "string" and saved ~= "" then
	local valid, text, unsure = check(saved)
	for _ = 1, 2 do
		if not unsure then
			break
		end
		task.wait(4)
		valid, text, unsure = check(saved)
	end
	if valid or unsure then
		start(saved)
		return
	end
	problem = text
	pcall(delfile, KEY_FILE)
end

if not screen then
	show()
end
if not screen then
	warn("[Saturn] couldn't show the key screen: run it again with your key first: script_key = \"YOUR KEY\";")
	return
end
local key = screen:AskKey(problem, check, GET_KEY_LINK)
if key then
	start(key)
end
