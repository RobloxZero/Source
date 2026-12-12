--[[
    SILO v2.26  -  Universal Roblox GUI (Luau)
    v2.26: AVATAR skin color (hex; uses Remotes.ChangeBodyColor when the game has it)
    v2.25: AVATAR save/load configs (named, saved to SILO_avatar_<name>.json)
    v2.24: AVATAR tab sends items through the game's Wear remote when it has one (visible to others)
    v2.23: AVATAR tab (remove accessories/hair; apply shirt, pants, accessory or hair by Roblox ID)
    v2.22: NoFling/Anti-Fling rewritten (blocks other players' pushes and flings); BEE SWARM tab removed from SILO GAMES
    v2.19: language/translation engine fixed (crash-proof worker, fallback translator, font coverage, feedback)
    v2.18: YouTube + Spotify tabs, tween engine fix, Hub animations, 27 new designs, AI Design Builder v2
    Sections: 1 Core/Theme engine  2 UI library  3 Window shell
              4 SILO Hub (50+ features)  5 Cloud Scripts  6 Home  7 Settings  8 Boot
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local PPS = game:GetService("ProximityPromptService")
local Stats = game:GetService("Stats")
local Workspace = game:GetService("Workspace")

local LP = Players.LocalPlayer
-- Optional: if the emblem PNG has a white background baked into the pixels, the script removes it at runtime
-- (needs an executor with EditableImage). Best long-term fix: re-upload a transparent PNG and paste its id here.
local Config = {
    LogoId = "105985635131868",
    LogoStyle = "silhouette", -- "silhouette" = clean glyph tinted by the theme text color, "original" = keep original colors, only remove white
}
local LOGO = "rbxassetid://" .. Config.LogoId
-- Games supported by SILO (shown in Home -> "SILO games supported").
-- Source = the game script (embedded). Logo and name are shown on the Games page.
Config.Games = {
    {Key = "MMV", Name = "MMV", Blurb = "Murder Mystery 2",
     HideCategories = {"Safety", "World", "Players", "Cosmetics", "Visuals", "Misc", "Trade", "Tracker", "Weather"}, Source = [==[
do
	if not game:IsLoaded() then game.Loaded:Wait() end
	local plrs = game:GetService("Players")
	while not plrs.LocalPlayer do task.wait() end
	local t0 = os.clock()
	while not workspace.CurrentCamera and os.clock() - t0 < 10 do task.wait() end
end

local __ok, __err = xpcall(function()

--// Services
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local CoreGui          = game:GetService("CoreGui")
local Lighting         = game:GetService("Lighting")
local StarterGui       = game:GetService("StarterGui")
local TextChatService  = game:GetService("TextChatService")

local LP   = Players.LocalPlayer

--// Single-instance guard
local ENV = (getgenv and getgenv()) or _G
local FN = {} -- helper functions used only once live here (keeps the chunk under the 200-local limit)
if ENV.ForgeMM2 and ENV.ForgeMM2.Unload then
	pcall(ENV.ForgeMM2.Unload)
end

--// Theme ---------------------------------------------------------------
local THEME = {
	Bg      = Color3.fromRGB(8, 8, 10),
	Panel   = Color3.fromRGB(22, 22, 25),
	Off     = Color3.fromRGB(48, 48, 53),
	Accent  = Color3.fromRGB(245, 245, 245),
	Accent2 = Color3.fromRGB(110, 110, 118),
	Text    = Color3.fromRGB(240, 240, 244),
	Sub     = Color3.fromRGB(140, 140, 148),
	White   = Color3.fromRGB(255, 255, 255),
}

local PRESETS = {
	["Monochrome"]   = { Color3.fromRGB(245, 245, 245), Color3.fromRGB(110, 110, 118) },
	["Cyber Cyan"]   = { Color3.fromRGB(0, 229, 255),  Color3.fromRGB(150, 90, 255) },
	["Neon Orange"]  = { Color3.fromRGB(255, 128, 0),  Color3.fromRGB(255, 45, 110) },
	["Matrix Green"] = { Color3.fromRGB(0, 255, 95),   Color3.fromRGB(0, 130, 60) },
	["Deep Purple"]  = { Color3.fromRGB(165, 95, 255), Color3.fromRGB(80, 40, 210) },
	["Blood Red"]    = { Color3.fromRGB(255, 40, 55),  Color3.fromRGB(130, 0, 20) },
}
local CurrentTheme = "Monochrome"

local ROLE_COLORS = {
	Murderer = Color3.fromRGB(255, 50, 50),
	Sheriff  = Color3.fromRGB(50, 150, 255),
	Innocent = Color3.fromRGB(50, 255, 100),
}

--// Config ----------------------------------------------------------------
local Config = {
	ESP    = { Murderer = false, Sheriff = false, Innocent = false, Gun = false, Tracers = false, Toast = true, Chat = false },
	Aim    = { Enabled = false, Speed = 12, Prediction = false, PredictionTime = 0.1, TouchHold = true },
	Silent = { Enabled = false, FOV = 120, ShowFOV = true },
	Auto   = { Enabled = false, Radius = 60, WallCheck = true },
	Hitbox = { Enabled = false, Size = 8, Target = "Murderer" },
	Reach  = { Enabled = false, Size = 10, Tool = "Knife" },
	Move   = {
		WalkEnabled = false, WalkSpeed = 32, JumpEnabled = false, JumpPower = 80,
		InfJump = false, Noclip = false, AutoGun = false, ReturnAfter = true,
	},
	Kill   = { Enabled = false, Delay = 0.3, Return = true },
	World  = { Fullbright = false, NoFog = false, FPS = false },
	AntiAim = { Enabled = false }, -- rotates your character so aim-predicting players/bots are thrown off
	Cosmetic = { Trail = false, KillFX = false, KillSoundId = "" },
	Spectate = { Enabled = false, Target = "Murderer" },
	Watch   = { Enabled = false, AutoHop = false },
	System  = { AntiAFK = false },
	UI      = { HopButton = true },
	Visual  = {
		Enabled = false, Preset = "Off", Bloom = 1.2, Contrast = 0.2, Saturation = 0.1, Blur = 0,
		Scanlines = false, Aberration = false, Vignette = false,
		Shadows = "Default", Sky = "Off", SkyId = "",
	},
	Trade   = { Mine = "", Theirs = "", Values = "", Margin = 10 },
	Tracker = { HUD = true, Weight = 0.5 },
	Weather = {
		Type = "Off", Intensity = 1, Wind = 0, Audio = true, Volume = 0.5,
		IdRain = "", IdSnow = "", IdBlossoms = "", IdEmbers = "", IdLofi = "",
	},
	Dodge   = { Enabled = false, Range = 16, Distance = 9, Cooldown = 0.7, Jump = true, Thrown = true },
	Extras  = {
		XRay = false, XRayAlpha = 0.7,
		DeathCam = false,
		Profiler = false,
		Lead = false, LeadTime = 0.15,
		KnifePath = false, Chime = true,
		AutoDodge = false, DodgeMode = "Smart", DodgeWindow = 0.4,
		DodgeBullets = false, EvadeAim = false, AimAngle = 8,
		AutoThrow = false, ThrowRange = 60, ThrowCooldown = 1.5, KnifeSpeed = 100,
		ThrowStable = true, PingComp = 1.0,
		RoundTimer = false, GameClock = false, TimerServer = true, TimerWarn = 30, TimerAlert = true,
		CreatorTools = true,
	},
}

local MenuKey = Enum.KeyCode.RightShift

local AIM_KEY = Enum.KeyCode.Q
local PanicKey = Enum.KeyCode.End

--// Helpers -----------------------------------------------------------------
local Connections = {}
local function track(conn)
	Connections[#Connections + 1] = conn
	return conn
end

-- Dot-path get/set on the Config table, used by the save/load config system below
local function getPath(tbl, path)
	local cur = tbl
	for key in path:gmatch("[^.]+") do
		if type(cur) ~= "table" then return nil end
		cur = cur[key]
	end
	return cur
end
function FN.setPath(tbl, path, value)
	local keys = {}
	for key in path:gmatch("[^.]+") do keys[#keys + 1] = key end
	local cur = tbl
	for i = 1, #keys - 1 do
		if type(cur[keys[i]]) ~= "table" then return end
		cur = cur[keys[i]]
	end
	cur[keys[#keys]] = value
end
-- UI controls register themselves here (path -> setter) so Load Config can refresh the menu
local ControlRegistry = {}

local function new(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do inst[k] = v end
	if parent then inst.Parent = parent end
	return inst
end

local function tween(obj, time, props, style, dir)
	local tw = TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

local function corner(parent, radius)
	return new("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end

local function stroke(parent, color, transparency, thickness)
	return new("UIStroke", {
		Color = color, Transparency = transparency, Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

-- Theme registry: any element that uses the accent registers a refresher here
local ThemeHooks = {}
local function onTheme(fn)
	ThemeHooks[#ThemeHooks + 1] = fn
	fn()
end
local function themed(inst, prop, key)
	onTheme(function() inst[prop] = THEME[key] end)
end
function FN.applyTheme(name)
	local p = PRESETS[name]
	if not p then return end
	CurrentTheme = name
	THEME.Accent, THEME.Accent2 = p[1], p[2]
	for _, fn in ipairs(ThemeHooks) do pcall(fn) end
end

function FN.resolveGuiParent()
	local ok, h = pcall(function() return gethui and gethui() end)
	if ok and typeof(h) == "Instance" then return h end

	local probe = Instance.new("Folder")
	local canUseCoreGui = pcall(function() probe.Parent = CoreGui end)
	probe:Destroy()
	if canUseCoreGui then return CoreGui end

	return LP:WaitForChild("PlayerGui")
end

--// Root GUI + overlays ------------------------------------------------------
local Gui = new("ScreenGui", {
	Name = "ForgeMM2", ResetOnSpawn = false, IgnoreGuiInset = true,
	DisplayOrder = 999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
pcall(function() if syn and syn.protect_gui then syn.protect_gui(Gui) end end)
Gui.Parent = FN.resolveGuiParent()

--// Logo loading: tries each URL and swaps every logo in place once one loads ----
local logoImage, LogoReady -- the only two names this module needs to expose
do
	local LOGO_ID = 134885781177002
	-- Tried in order: direct asset first, then the thumbnail URL (works even when the ID is a Decal)
	local LOGO_CANDIDATES = {
		"rbxassetid://" .. LOGO_ID,
		("rbxthumb://type=Asset&id=%d&w=420&h=420"):format(LOGO_ID),
	}
	local ContentProvider = game:GetService("ContentProvider")
	local LogoImages = {}
	local CurrentLogo, LogoFailed = LOGO_CANDIDATES[1], false
	LogoReady = false

	local function applyLogo(img)
		img.Image = CurrentLogo
	end

	function logoImage(class, props, parent)
		props.Image = CurrentLogo
		local img = new(class, props, parent)
		LogoImages[#LogoImages + 1] = img
		return img
	end

	task.spawn(function()
		local found
		for _, url in ipairs(LOGO_CANDIDATES) do
			local probe = Instance.new("ImageLabel")
			probe.Image = url
			pcall(function() ContentProvider:PreloadAsync({ probe }) end)
			local loaded = probe.IsLoaded
			probe:Destroy()
			if loaded then
				found = url
				break
			end
		end
		LogoFailed = (found == nil)
		CurrentLogo = found or LOGO_CANDIDATES[2]
		LogoReady = true
		for _, img in ipairs(LogoImages) do
			if img.Parent then applyLogo(img) end
		end
	end)
	task.delay(6, function() LogoReady = true end)
end

local ESPFolder    = new("Folder", { Name = "ESP" }, Gui)
local TracerFolder = new("Frame", { Name = "Tracers", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 1 }, Gui)

-- Silent-aim FOV circle (screen centre)
local Fov = new("Frame", {
	Name = "FOV", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(240, 240), BackgroundTransparency = 1, Visible = false, ZIndex = 2,
}, Gui)
corner(Fov, 9999)
local FovStroke = stroke(Fov, THEME.Accent, 0.1, 2)

-- Toast notifications
local ToastHolder = new("Frame", {
	Name = "Toasts", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 18),
	Size = UDim2.fromOffset(300, 200), BackgroundTransparency = 1, ZIndex = 200,
}, Gui)
new("UIListLayout", {
	Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
}, ToastHolder)

local function notify(text, color)
	color = color or THEME.Accent
	local t = new("CanvasGroup", {
		Size = UDim2.fromOffset(280, 34), BackgroundColor3 = THEME.Bg, BackgroundTransparency = 0.1,
		GroupTransparency = 1, ZIndex = 200, BorderSizePixel = 0,
	}, ToastHolder)
	corner(t, 10)
	stroke(t, color, 0.3, 1.5)
	new("Frame", { Size = UDim2.new(0, 4, 1, 0), BackgroundColor3 = color, BorderSizePixel = 0 }, t)
	new("TextLabel", {
		Text = text, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = THEME.Text, BackgroundTransparency = 1,
		Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -20, 1, 0), TextXAlignment = Enum.TextXAlignment.Left,
	}, t)
	tween(t, 0.25, { GroupTransparency = 0 })
	task.delay(4, function()
		pcall(function()
			tween(t, 0.3, { GroupTransparency = 1 })
			task.wait(0.3)
			t:Destroy()
		end)
	end)
end

local function chatSay(text, color)
	pcall(function()
		if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
			local ch = TextChatService.TextChannels:FindFirstChild("RBXGeneral")
			if ch then ch:DisplaySystemMessage(text) end
		else
			StarterGui:SetCore("ChatMakeSystemMessage", { Text = text, Color = color or THEME.White, Font = Enum.Font.GothamBold })
		end
	end)
end

--// Dragging (mouse + touch) ---------------------------------------------------
local function makeDraggable(handle, target)
	local state = { Moved = false }
	local dragging, dragStart, startPos = false, nil, nil

	track(handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging, state.Moved = true, false
			dragStart, startPos = input.Position, target.Position
			local c
			c = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					c:Disconnect()
				end
			end)
		end
	end))

	track(UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - dragStart
			if d.Magnitude > 8 then state.Moved = true end
			target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end))

	return state
end

------------------------------------------------------------------------
-- CORE LOGIC
------------------------------------------------------------------------

--// Roles ------------------------------------------------------------------
local RoleCache, RoleNames = {}, {}
local Murderer = nil -- murderer other than the local player

function FN.refreshRoles()
	local m, mAny, s = nil, nil, nil
	for _, plr in ipairs(Players:GetPlayers()) do
		local role = "Innocent"
		local char = plr.Character
		local backpack = plr:FindFirstChildOfClass("Backpack")
		if (char and char:FindFirstChild("Knife")) or (backpack and backpack:FindFirstChild("Knife")) then
			role = "Murderer"
		elseif (char and char:FindFirstChild("Gun")) or (backpack and backpack:FindFirstChild("Gun")) then
			role = "Sheriff"
		end
		RoleCache[plr] = role
		if role == "Murderer" then
			mAny = plr
			if plr ~= LP then m = plr end
		elseif role == "Sheriff" then
			s = plr
		end
	end
	Murderer = m
	RoleNames.Murderer, RoleNames.Sheriff = mAny, s
end

local function holdingGun()
	local char = LP.Character
	return char ~= nil and char:FindFirstChild("Gun") ~= nil
end

local function aliveRoot(plr)
	local char = plr and plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if hum and hrp and hum.Health > 0 then return hrp end
	return nil
end

--// ESP: whole-body highlight for the Murderer (red) and Sheriff (blue) -------------
local ESPStore = {}

local function removeESP(plr)
	local e = ESPStore[plr]
	if not e then return end
	pcall(function() e.Highlight:Destroy() end)
	pcall(function() e.Tag:Destroy() end)
	pcall(function() e.Tracer:Destroy() end)
	ESPStore[plr] = nil
end

function FN.createESP(plr, char, hrp)
	local hl = new("Highlight", {
		Name = plr.Name .. "_Highlight", Adornee = char, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
		FillTransparency = 0.35, OutlineTransparency = 0, FillColor = THEME.White, OutlineColor = THEME.White,
	}, ESPFolder)

	local tracer = new("Frame", {
		Name = plr.Name .. "_Tracer", AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0,
		BackgroundTransparency = 0.15, Visible = false, Size = UDim2.fromOffset(0, 2),
	}, TracerFolder)
	local tracerGlow = stroke(tracer, THEME.White, 0.75, 3)

	local tag = new("BillboardGui", {
		Name = plr.Name .. "_Tag", Adornee = char:FindFirstChild("Head") or hrp, AlwaysOnTop = true,
		Size = UDim2.fromOffset(180, 24), StudsOffset = Vector3.new(0, 2.2, 0), LightInfluence = 0,
	}, ESPFolder)
	local nameLabel = new("TextLabel", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 14,
		TextColor3 = THEME.White, TextStrokeTransparency = 0.35, Text = plr.DisplayName,
	}, tag)

	local e = { Highlight = hl, Tag = tag, NameLabel = nameLabel, Tracer = tracer, TracerGlow = tracerGlow, Root = hrp }
	ESPStore[plr] = e
	return e
end

function FN.roleWanted(role)
	-- Innocent ESP only applies once roles are known for the round, so it doesn't light up the lobby
	return (role == "Murderer" and Config.ESP.Murderer) or (role == "Sheriff" and Config.ESP.Sheriff)
		or (role == "Innocent" and Config.ESP.Innocent and RoleNames.Murderer ~= nil)
end

function FN.updateESP()
	local myRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP then
			local role = RoleCache[plr] or "Innocent"
			local hrp = aliveRoot(plr)

			if not hrp or not FN.roleWanted(role) then
				removeESP(plr)
			else
				local char = plr.Character
				local e = ESPStore[plr]
				if e and (e.Highlight.Adornee ~= char or e.Root ~= hrp) then
					removeESP(plr) -- respawned: rebuild on the new character
					e = nil
				end
				e = e or FN.createESP(plr, char, hrp)

				local color = ROLE_COLORS[role]
				e.Highlight.FillColor = color
				e.Highlight.OutlineColor = color
				e.NameLabel.TextColor3 = color
				if myRoot then
					e.NameLabel.Text = string.format("%s [%dm]", plr.DisplayName, (hrp.Position - myRoot.Position).Magnitude)
				else
					e.NameLabel.Text = plr.DisplayName
				end
			end
		end
	end
end

-- Runs every frame so tracer lines stay glued to players
function FN.updateTracers()
	local cam = workspace.CurrentCamera
	if not cam then return end
	local vp = cam.ViewportSize
	local origin = Vector2.new(vp.X / 2, vp.Y)

	for plr, e in pairs(ESPStore) do
		local t = e.Tracer
		local hrp = e.Root
		if not (Config.ESP.Tracers and hrp and hrp.Parent) then
			t.Visible = false
		else
			local v, onScreen = cam:WorldToViewportPoint(hrp.Position)
			if onScreen then
				local d = Vector2.new(v.X, v.Y) - origin
				local color = ROLE_COLORS[RoleCache[plr] or "Innocent"]
				t.Visible = true
				t.Size = UDim2.fromOffset(d.Magnitude, 2)
				t.Position = UDim2.fromOffset(origin.X + d.X / 2, origin.Y + d.Y / 2)
				t.Rotation = math.deg(math.atan2(d.Y, d.X))
				t.BackgroundColor3 = color
				e.TracerGlow.Color = color
			else
				t.Visible = false
			end
		end
	end
end

--// ESP: dropped gun (yellow) -------------------------------------------------------------
local GUN_COLOR = Color3.fromRGB(255, 215, 0)
local GunESP = nil

-- The dropped gun may sit directly in workspace or inside the map, so search recursively,
-- cache the result and also catch it the instant it is added.
local gunDropCache, lastGunScan = nil, 0
local function isGunDropName(n)
	n = string.lower(n)
	return n == "gundrop" or n == "droppedgun" or n == "gun_drop"
end

local function findGunDrop()
	if gunDropCache and gunDropCache.Parent then return gunDropCache end
	gunDropCache = nil
	if os.clock() - lastGunScan < 0.3 then return nil end
	lastGunScan = os.clock()

	local found = workspace:FindFirstChild("GunDrop", true)
	if not found then
		for _, c in ipairs(workspace:GetChildren()) do
			if isGunDropName(c.Name) then
				found = c
				break
			end
		end
	end
	gunDropCache = found
	return found
end

track(workspace.DescendantAdded:Connect(function(inst)
	if isGunDropName(inst.Name) then gunDropCache = inst end
end))

local function removeGunESP()
	if not GunESP then return end
	pcall(function() GunESP.Highlight:Destroy() end)
	pcall(function() GunESP.Box:Destroy() end)
	pcall(function() GunESP.Tag:Destroy() end)
	GunESP = nil
end

function FN.updateGunESP()
	if not Config.ESP.Gun then
		removeGunESP()
		return
	end

	local drop = findGunDrop()
	local part = drop and (drop:IsA("BasePart") and drop or drop:FindFirstChildWhichIsA("BasePart", true))
	if not drop or not part then
		removeGunESP()
		return
	end

	if GunESP and GunESP.Part ~= part then removeGunESP() end

	if not GunESP then
		local hl = new("Highlight", {
			Name = "GunDrop_Highlight", Adornee = (drop:IsA("Model") or drop:IsA("BasePart")) and drop or part, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
			FillColor = GUN_COLOR, OutlineColor = GUN_COLOR, FillTransparency = 0.25, OutlineTransparency = 0,
		}, ESPFolder)
		local tag = new("BillboardGui", {
			Name = "GunDrop_Tag", Adornee = part, AlwaysOnTop = true, Size = UDim2.fromOffset(140, 22),
			StudsOffset = Vector3.new(0, 2, 0), LightInfluence = 0,
		}, ESPFolder)
		local label = new("TextLabel", {
			Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 14,
			TextColor3 = GUN_COLOR, TextStrokeTransparency = 0.35, Text = "GUN",
		}, tag)
		-- Solid box as a second layer so the gun is visible even if the Highlight can't draw on it
		local box = new("BoxHandleAdornment", {
			Name = "GunDrop_Box", Adornee = part, AlwaysOnTop = true, ZIndex = 3, Color3 = GUN_COLOR,
			Transparency = 0.4, Size = part.Size + Vector3.new(0.6, 0.6, 0.6),
		}, ESPFolder)
		GunESP = { Highlight = hl, Box = box, Tag = tag, Label = label, Part = part }
	end

	local myRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	if myRoot then
		GunESP.Label.Text = string.format("GUN [%dm]", (part.Position - myRoot.Position).Magnitude)
	end
end

--// Hitbox multiplier ----------------------------------------------------------------
local HB = {}

local function restoreHitbox(plr)
	local d = HB[plr]
	if d and d.Part and d.Part.Parent then
		pcall(function()
			d.Part.Size = d.Size
			d.Part.Transparency = d.Transparency
			d.Part.CanCollide = d.CanCollide
			d.Part.Massless = d.Massless
		end)
	end
	HB[plr] = nil
end

function FN.updateHitboxes()
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP then
			local char = plr.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local want = Config.Hitbox.Enabled and hrp
				and (Config.Hitbox.Target == "All Players" or RoleCache[plr] == "Murderer")

			if want then
				local d = HB[plr]
				if not d or d.Part ~= hrp then
					restoreHitbox(plr)
					HB[plr] = {
						Part = hrp, Size = hrp.Size, Transparency = hrp.Transparency,
						CanCollide = hrp.CanCollide, Massless = hrp.Massless,
					}
				end
				local s = Config.Hitbox.Size
				hrp.Size = Vector3.new(s, s, s)
				hrp.Transparency = 0.8
				hrp.CanCollide = false
				hrp.Massless = true
			else
				restoreHitbox(plr)
			end
		end
	end
end

--// Reach modifier (Knife / Gun handle) -------------------------------------------------
local ReachStore = {}

function FN.restoreReach(handle)
	local d = ReachStore[handle]
	ReachStore[handle] = nil
	if d then
		pcall(function()
			handle.Size = d.Size
			handle.CanCollide = d.CanCollide
			handle.Massless = d.Massless
		end)
	end
end

local function reachWants(name)
	local t = Config.Reach.Tool
	return t == name or (t == "Both" and (name == "Knife" or name == "Gun"))
end

local function updateReach()
	local char = LP.Character

	for handle in pairs(ReachStore) do
		local tool = handle.Parent
		if not (Config.Reach.Enabled and tool and tool.Parent == char and reachWants(tool.Name)) then
			FN.restoreReach(handle)
		end
	end

	if Config.Reach.Enabled and char then
		for _, tool in ipairs(char:GetChildren()) do
			if tool:IsA("Tool") and reachWants(tool.Name) then
				local h = tool:FindFirstChild("Handle")
				if h and h:IsA("BasePart") then
					if not ReachStore[h] then
						ReachStore[h] = { Size = h.Size, CanCollide = h.CanCollide, Massless = h.Massless }
					end
					local s = Config.Reach.Size
					h.Size = Vector3.new(s, s, s)
					h.CanCollide = false
					h.Massless = true
				end
			end
		end
	end
end

--// Smooth aimlock (camera) ---------------------------------------------------------------
local AimInputs = { Mouse = false, Key = false, Button = false }
local ActiveTouches = 0

function FN.isAimHeld()
	return AimInputs.Mouse or AimInputs.Key or AimInputs.Button or ActiveTouches > 0
end

RunService:BindToRenderStep("ForgeAim", Enum.RenderPriority.Camera.Value + 1, function(dt)
	if not Config.Aim.Enabled or not FN.isAimHeld() or not holdingGun() or not Murderer then return end

	local hrp = aliveRoot(Murderer)
	local cam = workspace.CurrentCamera
	if not hrp or not cam then return end

	local targetPos = hrp.Position
	if Config.Aim.Prediction then
		targetPos += hrp.AssemblyLinearVelocity * Config.Aim.PredictionTime
	end

	local goal = CFrame.lookAt(cam.CFrame.Position, targetPos)
	local alpha = 1 - math.exp(-Config.Aim.Speed * dt)
	cam.CFrame = cam.CFrame:Lerp(goal, alpha)
end)

--// Gun firing helper: calls the gun's remote directly (falls back to Tool:Activate) ---------
local function shootGun(targetPos)
	local char = LP.Character
	local gun = char and char:FindFirstChild("Gun")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not gun or not root then return false end

	local hand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm") or root
	local origin = hand.Position

	-- Current MM2 gun: Gun.Shoot:FireServer(originCFrame, targetCFrame)
	local shoot = gun:FindFirstChild("Shoot", true)
	if shoot and shoot:IsA("RemoteEvent") then
		return (pcall(function() shoot:FireServer(CFrame.new(origin), CFrame.new(targetPos)) end))
	end

	-- Older MM2 gun: Gun.KnifeLocal.CreateBeam.RemoteFunction:InvokeServer(1, pos, "AH2")
	local rf = gun:FindFirstChild("RemoteFunction", true)
	if rf and rf:IsA("RemoteFunction") then
		task.spawn(function() pcall(function() rf:InvokeServer(1, targetPos, "AH2") end) end)
		return true
	end

	pcall(function() gun:Activate() end)
	return true
end

--// Silent aim: redirect the gun's shot to the Murderer while they are inside the FOV circle -----
-- Two hooks (either one is enough):
--   * __namecall : rewrites the target argument of the gun's Shoot / RemoteFunction call
--   * __index    : spoofs Mouse.Hit / Mouse.Target / Mouse.UnitRay for guns that read the mouse
-- Without any hook support, a tap/click fallback fires the gun remote at the target itself.
local HookAlive, HookOK = true, false
local IndexHookOK, RemoteHookOK = false, false
local SilentPos, SilentPart = nil, nil

do
	local mouse = LP:GetMouse()

	IndexHookOK = pcall(function()
		assert(hookmetamethod and newcclosure, "hookmetamethod unavailable")
		local old
		old = hookmetamethod(game, "__index", newcclosure(function(self, key)
			if HookAlive and SilentPos and self == mouse and not (checkcaller and checkcaller()) then
				if key == "Hit" then
					return CFrame.new(SilentPos)
				elseif key == "Target" then
					return SilentPart
				elseif key == "UnitRay" then
					local o = workspace.CurrentCamera.CFrame.Position
					return Ray.new(o, (SilentPos - o).Unit)
				end
			end
			return old(self, key)
		end))
	end)

	RemoteHookOK = pcall(function()
		assert(hookmetamethod and newcclosure and getnamecallmethod, "namecall hook unavailable")
		local old
		old = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
			if HookAlive and SilentPos and not (checkcaller and checkcaller()) and typeof(self) == "Instance" then
				local method = getnamecallmethod() -- read first, before touching the instance
				if method == "FireServer" and self.Name == "Shoot" then
					local args = table.pack(...)
					if typeof(args[2]) == "CFrame" then
						args[2] = CFrame.new(SilentPos)
						return old(self, table.unpack(args, 1, args.n))
					end
				elseif method == "InvokeServer" and self.Name == "RemoteFunction" then
					local args = table.pack(...)
					if typeof(args[2]) == "Vector3" then
						args[2] = SilentPos
						return old(self, table.unpack(args, 1, args.n))
					end
				end
			end
			return old(self, ...)
		end))
	end)

	HookOK = IndexHookOK or RemoteHookOK
end

function FN.updateSilent()
	SilentPos, SilentPart = nil, nil
	local show = Config.Silent.Enabled and Config.Silent.ShowFOV
	Fov.Visible = show
	if show then
		local d = Config.Silent.FOV * 2
		Fov.Size = UDim2.fromOffset(d, d)
	end

	local cam = workspace.CurrentCamera
	if Config.Silent.Enabled and cam and Murderer and holdingGun() then
		local hrp = aliveRoot(Murderer)
		if hrp then
			local v, onScreen = cam:WorldToViewportPoint(hrp.Position)
			if onScreen then
				local center = cam.ViewportSize / 2
				if (Vector2.new(v.X, v.Y) - center).Magnitude <= Config.Silent.FOV then
					local pos = hrp.Position
					if Config.Aim.Prediction then
						pos += hrp.AssemblyLinearVelocity * Config.Aim.PredictionTime
					end
					SilentPos, SilentPart = pos, hrp
				end
			end
		end
	end
	FovStroke.Color = SilentPos and THEME.White or THEME.Accent
end

-- Fallback when the executor has no hook support: fire the gun ourselves on tap / click
local lastClickShot = 0
track(UserInputService.InputBegan:Connect(function(input, processed)
	if HookOK or processed or not Config.Silent.Enabled then return end
	local t = input.UserInputType
	if t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch then return end
	if SilentPos and os.clock() - lastClickShot > 0.3 then
		lastClickShot = os.clock()
		shootGun(SilentPos)
	end
end))

--// Auto-shoot: fires the gun remote straight at the Murderer (no camera movement needed) ----------
local lastShot = 0
local ShootParams = RaycastParams.new()
ShootParams.FilterType = Enum.RaycastFilterType.Exclude

function FN.autoShoot()
	if not Config.Auto.Enabled or not Murderer then return end
	if os.clock() - lastShot < 0.6 then return end

	local char = LP.Character
	if not char or not char:FindFirstChild("Gun") then return end

	local hrp = aliveRoot(Murderer)
	local cam = workspace.CurrentCamera
	if not hrp or not cam then return end

	local v, onScreen = cam:WorldToViewportPoint(hrp.Position)
	if not onScreen then return end
	if (Vector2.new(v.X, v.Y) - cam.ViewportSize / 2).Magnitude > Config.Auto.Radius then return end

	-- Optional line-of-sight check (ignores both characters)
	if Config.Auto.WallCheck then
		ShootParams.FilterDescendantsInstances = { char, Murderer.Character }
		local origin = cam.CFrame.Position
		if workspace:Raycast(origin, hrp.Position - origin, ShootParams) then return end
	end

	local pos = hrp.Position
	if Config.Aim.Prediction then
		pos += hrp.AssemblyLinearVelocity * Config.Aim.PredictionTime
	end

	lastShot = os.clock()
	shootGun(pos)
end

--// Movement ----------------------------------------------------------------------------------------
local MoveOrig = {}

local function updateMovement()
	local char = LP.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum then return end

	if Config.Move.WalkEnabled then
		if MoveOrig.WalkSpeed == nil then MoveOrig.WalkSpeed = hum.WalkSpeed end
		hum.WalkSpeed = Config.Move.WalkSpeed
	elseif MoveOrig.WalkSpeed then
		hum.WalkSpeed = MoveOrig.WalkSpeed
		MoveOrig.WalkSpeed = nil
	end

	if Config.Move.JumpEnabled then
		if MoveOrig.JumpPower == nil then
			MoveOrig.JumpPower, MoveOrig.UseJumpPower = hum.JumpPower, hum.UseJumpPower
		end
		hum.UseJumpPower = true
		hum.JumpPower = Config.Move.JumpPower
	elseif MoveOrig.JumpPower then
		hum.UseJumpPower = MoveOrig.UseJumpPower
		hum.JumpPower = MoveOrig.JumpPower
		MoveOrig.JumpPower, MoveOrig.UseJumpPower = nil, nil
	end
end

track(UserInputService.JumpRequest:Connect(function()
	if not Config.Move.InfJump then return end
	local char = LP.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
end))

-- Noclip (remembers original collision so it restores cleanly)
local NoclipOrig = setmetatable({}, { __mode = "k" })

local function restoreNoclip()
	for part, cc in pairs(NoclipOrig) do
		pcall(function() part.CanCollide = cc end)
		NoclipOrig[part] = nil
	end
end

track(RunService.Stepped:Connect(function()
	if Config.Move.Noclip then
		local char = LP.Character
		if char then
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") then
					if NoclipOrig[part] == nil then NoclipOrig[part] = part.CanCollide end
					part.CanCollide = false
				end
			end
		end
	elseif next(NoclipOrig) then
		restoreNoclip()
	end
end))

-- Anti-aim / anti-look (rotates your character so knife-throw / aimbot prediction is thrown off)
local AntiAimOrig = nil

local function updateAntiAim()
	local char = LP.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hum or not hrp then return end

	if Config.AntiAim.Enabled then
		if AntiAimOrig == nil then AntiAimOrig = hum.AutoRotate end
		hum.AutoRotate = false
		local yaw = math.sin(os.clock() * 6) * 180 -- fast visual sweep; does not affect your real hitbox or movement
		hrp.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(0, math.rad(yaw), 0)
	elseif AntiAimOrig ~= nil then
		hum.AutoRotate = AntiAimOrig
		AntiAimOrig = nil
	end
end

-- Auto grab dropped gun (MM2 drops it as "GunDrop" in workspace)
local gunBusy = false

function FN.autoGun()
	if not Config.Move.AutoGun or gunBusy or RoleCache[LP] == "Murderer" then return end
	local drop = findGunDrop()
	if not drop then return end

	local part = drop:IsA("BasePart") and drop or drop:FindFirstChildWhichIsA("BasePart", true)
	local char = LP.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not part or not hrp then return end

	gunBusy = true
	task.spawn(function()
		local back = hrp.CFrame

		-- 1) Touch-based pickup when the executor supports it
		if firetouchinterest then
			pcall(function()
				firetouchinterest(hrp, part, 0)
				task.wait()
				firetouchinterest(hrp, part, 1)
			end)
		end
		task.wait(0.15)

		-- 2) Fallback: teleport onto it
		if drop.Parent and hrp.Parent then
			hrp.CFrame = part.CFrame + Vector3.new(0, 2, 0)
			task.wait(0.35)
			if Config.Move.ReturnAfter and hrp.Parent then
				hrp.CFrame = back
			end
		end

		task.wait(1)
		gunBusy = false
	end)
end

--// World: fullbright / fog / FPS booster ------------------------------------------------------------
local LightOrig, AtmoOrig = {}, {}

local function lightSet(prop, value)
	if LightOrig[prop] == nil then LightOrig[prop] = Lighting[prop] end
	Lighting[prop] = value
end

local function lightRestore(props)
	for _, p in ipairs(props) do
		if LightOrig[p] ~= nil then
			Lighting[p] = LightOrig[p]
			LightOrig[p] = nil
		end
	end
end


local function applyWorld()
	pcall(function()
		if Config.World.Fullbright then
			lightSet("Brightness", 2)
			lightSet("ClockTime", 14)
			lightSet("Ambient", Color3.fromRGB(190, 190, 190))
			lightSet("OutdoorAmbient", Color3.fromRGB(190, 190, 190))
		else
			lightRestore({ "Brightness", "ClockTime", "Ambient", "OutdoorAmbient" })
		end

		if Config.World.NoFog then
			lightSet("FogEnd", 1e6)
			lightSet("FogStart", 0)
			for _, a in ipairs(Lighting:GetChildren()) do
				if a:IsA("Atmosphere") then
					if not AtmoOrig[a] then AtmoOrig[a] = { Density = a.Density, Haze = a.Haze } end
					a.Density, a.Haze = 0, 0
				end
			end
		else
			lightRestore({ "FogEnd", "FogStart" })
			for a, d in pairs(AtmoOrig) do
				pcall(function() a.Density, a.Haze = d.Density, d.Haze end)
				AtmoOrig[a] = nil
			end
		end
	end)
end

-- FPS booster: reversible (originals are remembered), applied in chunks to avoid hitches
local FPSStore = setmetatable({}, { __mode = "k" })
local fpsConn, fpsOn, fpsQuality = nil, false, nil

local function fpsApply(inst)
	if FPSStore[inst] then return end
	if inst:IsA("BasePart") then
		FPSStore[inst] = { Material = inst.Material, CastShadow = inst.CastShadow }
		inst.Material = Enum.Material.SmoothPlastic
		inst.CastShadow = false
	elseif inst:IsA("Decal") or inst:IsA("Texture") then
		FPSStore[inst] = { Transparency = inst.Transparency }
		inst.Transparency = 1
	elseif inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") or inst:IsA("Fire")
		or inst:IsA("Smoke") or inst:IsA("Sparkles") or inst:IsA("PostEffect") then
		FPSStore[inst] = { Enabled = inst.Enabled }
		inst.Enabled = false
	end
end

local function setFPS(on)
	if on == fpsOn then return end
	fpsOn = on

	if on then
		pcall(function() fpsQuality = settings().Rendering.QualityLevel end)
		pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
		pcall(function() lightSet("GlobalShadows", false) end)
		fpsConn = workspace.DescendantAdded:Connect(function(i) pcall(fpsApply, i) end)

		task.spawn(function()
			local n = 0
			for _, inst in ipairs(workspace:GetDescendants()) do
				if not fpsOn then return end
				pcall(fpsApply, inst)
				n += 1
				if n % 400 == 0 then task.wait() end
			end
			for _, inst in ipairs(Lighting:GetDescendants()) do
				pcall(fpsApply, inst)
			end
		end)
	else
		if fpsConn then fpsConn:Disconnect() fpsConn = nil end
		pcall(function() lightRestore({ "GlobalShadows" }) end)
		if fpsQuality then pcall(function() settings().Rendering.QualityLevel = fpsQuality end) end

		task.spawn(function()
			local n = 0
			for inst, props in pairs(FPSStore) do
				if fpsOn then return end -- re-enabled mid-restore
				pcall(function()
					for k, v in pairs(props) do inst[k] = v end
				end)
				FPSStore[inst] = nil
				n += 1
				if n % 400 == 0 then task.wait() end
			end
		end)
	end
end

--// Server tools: rejoin / hop / anti-AFK ----------------------------------------------------------
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")

local function rejoinServer()
	pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) end)
end
-- Smart hop: asks Roblox's public server list for servers with room, prefers the lowest ping, never picks the
-- current server or one already tried this session. Falls back to a plain random Teleport if the list is unavailable.
local Hop = { busy = false, tried = {}, setText = nil, cmds = {}, features = {}, embedded = (ENV.SILO_EMBED == true) } -- one table keeps this file under Lua's local-variable limit

-- Every UI control registers itself here so chat commands can drive it (see the chat command block)
function Hop.reg(page, label, run)
	Hop.cmds[#Hop.cmds + 1] = { key = (tostring(label):lower():gsub("[^%w]", "")), label = label, page = page.Name, run = run }
end

function Hop.get(url)
	local req = (syn and syn.request) or request or http_request or (http and http.request)
	if req then
		local ok, res = pcall(req, { Url = url, Method = "GET" })
		if ok and type(res) == "table" and res.Body and (res.StatusCode == nil or res.StatusCode == 200) then
			return res.Body
		end
	end
	local ok, body = pcall(function() return game:HttpGet(url) end)
	if ok and type(body) == "string" then return body end
	return nil
end

function Hop.find()
	local Http = game:GetService("HttpService")
	local good, loose, cursor = {}, {}, nil
	for _ = 1, 3 do -- up to 300 servers
		local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100&excludeFullGames=true%s")
			:format(game.PlaceId, cursor and ("&cursor=" .. cursor) or "")
		local body = Hop.get(url)
		if not body then break end
		local ok, data = pcall(function() return Http:JSONDecode(body) end)
		if not ok or type(data) ~= "table" or type(data.data) ~= "table" then break end
		for _, srv in ipairs(data.data) do
			local playing, maxp = tonumber(srv.playing) or 0, tonumber(srv.maxPlayers) or 0
			if srv.id and srv.id ~= game.JobId and not Hop.tried[srv.id] and playing < maxp - 1 then
				loose[#loose + 1] = srv
				if playing >= 3 then good[#good + 1] = srv end -- prefer servers where a round can actually run
			end
		end
		cursor = data.nextPageCursor
		if not cursor then break end
	end
	local pool = (#good > 0) and good or loose
	if #pool == 0 then return nil end
	table.sort(pool, function(a, b) return (tonumber(a.ping) or 9999) < (tonumber(b.ping) or 9999) end)
	return pool[math.random(1, math.min(3, #pool))] -- random among the 3 best so repeated taps don't collide
end

local function hopServer()
	if Hop.busy then return end
	Hop.busy = true
	if Hop.setText then Hop.setText("...") end
	task.spawn(function()
		local srv = Hop.find()
		if srv then
			Hop.tried[srv.id] = true
			notify(("Hopping: %d/%d players%s"):format(
				tonumber(srv.playing) or 0, tonumber(srv.maxPlayers) or 0,
				srv.ping and (" | " .. math.floor(tonumber(srv.ping) or 0) .. " ms") or ""), THEME.Accent)
			local ok = pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, LP) end)
			if not ok then pcall(function() TeleportService:Teleport(game.PlaceId, LP) end) end
		else
			notify("Server list unavailable - random hop", THEME.Sub)
			pcall(function() TeleportService:Teleport(game.PlaceId, LP) end)
		end
		task.wait(8)
		Hop.busy = false
		if Hop.setText then Hop.setText("HOP") end
	end)
end
track(TeleportService.TeleportInitFailed:Connect(function()
	Hop.busy = false
	if Hop.setText then Hop.setText("HOP") end
	notify("Teleport failed - tap HOP to try another server", THEME.Sub)
end))

local antiAFKConn = nil
local function setAntiAFK(on)
	if on and not antiAFKConn then
		antiAFKConn = LP.Idled:Connect(function()
			pcall(function()
				VirtualUser:CaptureController()
				VirtualUser:ClickButton2(Vector2.new())
			end)
		end)
	elseif not on and antiAFKConn then
		antiAFKConn:Disconnect()
		antiAFKConn = nil
	end
end

--// Save / Load config (writes a JSON file through the executor's file functions) -----------------
local HttpService = game:GetService("HttpService")
local CONFIG_FILE = "ForgeMM2_Config.json"

function FN.saveConfig()
	if not (writefile and HttpService) then
		notify("This executor can't save files", THEME.Sub)
		return
	end
	local ok, enc = pcall(function() return HttpService:JSONEncode(Config) end)
	if ok and pcall(writefile, CONFIG_FILE, enc) then
		notify("Config saved", THEME.Accent)
	else
		notify("Save failed", THEME.Sub)
	end
end

-- merges saved data into the live Config and refreshes every registered menu control
local function applyConfigData(data)
	local function merge(dst, src)
		for k, v in pairs(src) do
			if type(v) == "table" and type(dst[k]) == "table" then
				merge(dst[k], v)
			elseif dst[k] ~= nil and type(v) == type(dst[k]) then
				dst[k] = v
			end
		end
	end
	merge(Config, data)
	for path, setter in pairs(ControlRegistry) do
		local v = getPath(Config, path)
		if v ~= nil then pcall(setter, v) end
	end
end

local function loadConfig(silent)
	if not (readfile and isfile and pcall(isfile, CONFIG_FILE) and isfile(CONFIG_FILE)) then
		if not silent then notify("No saved config found", THEME.Sub) end
		return
	end
	local ok, data = pcall(function() return HttpService:JSONDecode(readfile(CONFIG_FILE)) end)
	if not ok or type(data) ~= "table" then
		if not silent then notify("Config load failed", THEME.Sub) end
		return
	end
	applyConfigData(data)
	if not silent then notify("Config loaded", THEME.Accent) end
end

--// Named config slots (Config tab): 2 slots, each stores a name + a full copy of Config ----------
local SLOT_FILE = "ForgeMM2_Config_Slot%d.json"
local function readSlot(n)
	if not (readfile and isfile) then return nil end
	local file = string.format(SLOT_FILE, n)
	local okF, has = pcall(isfile, file)
	if not (okF and has) then return nil end
	local ok, pack = pcall(function() return HttpService:JSONDecode(readfile(file)) end)
	if ok and type(pack) == "table" and type(pack.data) == "table" then return pack end
	return nil
end

function FN.saveSlot(n, name)
	if not (writefile and HttpService) then
		notify("This executor can't save files", THEME.Sub)
		return false
	end
	name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if name == "" then name = "Config " .. n end
	local ok, enc = pcall(function() return HttpService:JSONEncode({ name = name, data = Config }) end)
	if ok and pcall(writefile, string.format(SLOT_FILE, n), enc) then
		notify("Saved \"" .. name .. "\" to slot " .. n, THEME.Accent)
		return true, name
	end
	notify("Save failed", THEME.Sub)
	return false
end

function FN.loadSlot(n)
	local pack = readSlot(n)
	if not pack then
		notify("Slot " .. n .. " is empty", THEME.Sub)
		return false
	end
	applyConfigData(pack.data)
	notify("Loaded \"" .. tostring(pack.name or ("Config " .. n)) .. "\" from slot " .. n, THEME.Accent)
	return true, pack.name
end

--// Cosmetics: weapon trail + local kill effects ---------------------------------------------------
local TrailStore = setmetatable({}, { __mode = "k" })
local Debris = game:GetService("Debris")

function FN.updateTrail()
	local char = LP.Character
	if not char then return end
	for _, tool in ipairs(char:GetChildren()) do
		if tool:IsA("Tool") then
			local handle = tool:FindFirstChild("Handle")
			if handle then
				local existing = handle:FindFirstChild("ForgeTrail")
				if Config.Cosmetic.Trail then
					if not existing then
						local a0 = new("Attachment", { Position = Vector3.new(0, 0, -handle.Size.Z / 2) }, handle)
						local a1 = new("Attachment", { Position = Vector3.new(0, 0, handle.Size.Z / 2) }, handle)
						local trail = new("Trail", {
							Name = "ForgeTrail", Attachment0 = a0, Attachment1 = a1, Lifetime = 0.35,
							MinLength = 0, FaceCamera = true, WidthScale = NumberSequence.new(1, 0),
						}, handle)
						onTheme(function() trail.Color = ColorSequence.new(THEME.Accent, THEME.Accent2) end)
						TrailStore[handle] = trail
					end
				elseif existing then
					existing:Destroy()
					TrailStore[handle] = nil
				end
			end
		end
	end
end

function FN.playKillEffect(atPos)
	if not atPos then return end
	if Config.Cosmetic.KillSoundId ~= "" then
		pcall(function()
			local snd = new("Sound", { SoundId = Config.Cosmetic.KillSoundId, Volume = 1 }, workspace)
			snd:Play()
			Debris:AddItem(snd, 4)
		end)
	end
	pcall(function()
		local part = new("Part", {
			Anchored = true, CanCollide = false, CanQuery = false, Transparency = 1,
			Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(atPos),
		}, workspace)
		local emitter = new("ParticleEmitter", {
			Color = ColorSequence.new(THEME.Accent), Lifetime = NumberRange.new(0.3, 0.7),
			Speed = NumberRange.new(6, 14), Rate = 0, SpreadAngle = Vector2.new(180, 180),
			Size = NumberSequence.new(0.4), Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1),
			}),
		}, part)
		emitter:Emit(28)
		Debris:AddItem(part, 2)
	end)
end

local WasAlive = {}
function FN.checkKillEffects()
	if not Config.Cosmetic.KillFX then return end
	local myRole = RoleCache[LP]
	if myRole ~= "Murderer" and myRole ~= "Sheriff" then return end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP then
			local alive = aliveRoot(plr) ~= nil
			if WasAlive[plr] == nil then WasAlive[plr] = alive end
			if WasAlive[plr] and not alive then
				local char = plr.Character
				local pos = char and char:FindFirstChild("HumanoidRootPart") and char.HumanoidRootPart.Position
				FN.playKillEffect(pos)
			end
			WasAlive[plr] = alive
		end
	end
end

--// Target lock: live info panel for a chosen player --------------------------------------------
local Target = nil
local TargetInfoRefresh = nil -- set once the Players tab builds the labels

function FN.updateTarget()
	if TargetInfoRefresh then TargetInfoRefresh() end
end

--// Spectate: follow whoever holds the Knife or Gun, even after you die -------------------------
local SpectateOrigSubject, SpectateOrigType = nil, nil

local function updateSpectate()
	local cam = workspace.CurrentCamera
	if not cam then return end

	if Config.Spectate.Enabled then
		local plr = Config.Spectate.Target == "Murderer" and RoleNames.Murderer or RoleNames.Sheriff
		local hum = plr and plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			if SpectateOrigSubject == nil then
				SpectateOrigSubject, SpectateOrigType = cam.CameraSubject, cam.CameraType
			end
			cam.CameraType = Enum.CameraType.Custom
			cam.CameraSubject = hum
		end
	elseif SpectateOrigSubject ~= nil then
		cam.CameraType = SpectateOrigType
		cam.CameraSubject = SpectateOrigSubject
		SpectateOrigSubject, SpectateOrigType = nil, nil
	end
end

--// Player watchlist: notifies (and optionally server-hops) when a named player joins ------------
-- NOTE: this can only match specific names/IDs you add yourself. There is no reliable client-side
-- way to detect Roblox staff or "flagged" accounts, so this does not attempt that.
local WatchList = {} -- lowercase username -> true
local WatchListRefresh = nil

function FN.watchCheck(plr)
	if not Config.Watch.Enabled then return end
	if WatchList[string.lower(plr.Name)] then
		notify("Watchlisted player joined: " .. plr.Name, Color3.fromRGB(255, 80, 80))
		if Config.Watch.AutoHop then
			task.wait(1)
			hopServer()
		end
	end
end
track(Players.PlayerAdded:Connect(FN.watchCheck))

--// Round announcer --------------------------------------------------------------------------------------
local lastRoundKey, murdererMissing = nil, 0

function FN.announceRoles()
	local m, s = RoleNames.Murderer, RoleNames.Sheriff
	local function nm(p)
		if not p then return "Unknown" end
		return p.DisplayName .. (p == LP and " (you)" or "")
	end

	if Config.ESP.Toast and not (Hop.toastAt and os.clock() - Hop.toastAt < 5) then -- the tracker already toasted the instant roles were handed out
		notify("Murderer: " .. nm(m), ROLE_COLORS.Murderer)
		notify("Sheriff: " .. nm(s), ROLE_COLORS.Sheriff)
	end
	if Config.ESP.Chat then
		chatSay(string.format("[Forge] Murderer: %s | Sheriff: %s", nm(m), nm(s)), ROLE_COLORS.Murderer)
	end
end

function FN.checkRound(step)
	local m = RoleNames.Murderer
	if m then
		murdererMissing = 0
		if m.UserId ~= lastRoundKey then
			lastRoundKey = m.UserId
			task.delay(0.8, function() -- let the sheriff's gun replicate first
				if Gui.Parent then FN.announceRoles() end
			end)
		end
	else
		murdererMissing += step
		if murdererMissing > 6 then lastRoundKey = nil end
	end
end

--// Auto kill all (hold the Knife) ---------------------------------------------------------
-- While you hold the Knife the loop re-scans the server every cycle: if any other player is
-- still alive it teleports behind the nearest one (any distance) and stabs; when nobody is
-- left it announces VICTORY, returns you to where you started and idles until the next round.
local killRunning = false

function FN.stabTarget(knife, targetChar)
	pcall(function() knife:Activate() end)
	local handle = knife:FindFirstChild("Handle")
	local troot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
	if firetouchinterest and handle and troot then
		pcall(function()
			firetouchinterest(handle, troot, 0)
			firetouchinterest(handle, troot, 1)
		end)
	end
end

function FN.startKillAll()
	if killRunning then return end
	killRunning = true

	task.spawn(function()
		local home, victory = nil, false

		while Config.Kill.Enabled and Gui.Parent do
			local char = LP.Character
			local myRoot = char and char:FindFirstChild("HumanoidRootPart")
			local knife = char and char:FindFirstChild("Knife") -- must be equipped

			if not (knife and myRoot) then
				victory, home = false, nil -- not holding the knife: idle
				task.wait(0.3)
			else
				home = home or myRoot.CFrame

				-- Who is still alive?
				local targets = {}
				for _, plr in ipairs(Players:GetPlayers()) do
					if plr ~= LP then
						local r = aliveRoot(plr)
						if r then targets[#targets + 1] = { plr = plr, root = r } end
					end
				end
				table.sort(targets, function(a, b)
					return (a.root.Position - myRoot.Position).Magnitude < (b.root.Position - myRoot.Position).Magnitude
				end)

				if #targets == 0 then
					-- Nobody left: victory
					if not victory then
						victory = true
						notify("VICTORY - no players left", Color3.fromRGB(255, 215, 0))
						if Config.Kill.Return and home then myRoot.CFrame = home end
						home = nil
					end
					task.wait(0.5)
				else
					victory = false
					for _, t in ipairs(targets) do
						if not Config.Kill.Enabled or not Gui.Parent then break end
						for _ = 1, 3 do -- up to 3 stabs per target
							local root = aliveRoot(t.plr)
							local c = LP.Character
							myRoot = c and c:FindFirstChild("HumanoidRootPart")
							knife = c and c:FindFirstChild("Knife")
							if not root or not myRoot or not knife then break end -- target dead / we lost the knife
							local behind = (root.CFrame * CFrame.new(0, 0, 2.5)).Position
							myRoot.CFrame = CFrame.lookAt(behind, root.Position)
							FN.stabTarget(knife, t.plr.Character)
							task.wait(Config.Kill.Delay)
						end
					end
				end
			end
			task.wait(0.05)
		end

		-- Stopped by the user: go back to where we started
		local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
		if r and home and Config.Kill.Return and Gui.Parent then r.CFrame = home end
		killRunning = false
	end)
end

--// Unload / panic ----------------------------------------------------------------------------------------------
local unloaded = false

local function unload()
	if unloaded then return end
	unloaded = true
	HookAlive = false
	SilentPos, SilentPart = nil, nil

	for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
	table.clear(Connections)
	pcall(function() RunService:UnbindFromRenderStep("ForgeAim") end)

	-- turn every feature off, then run each restore path once
	Config.Hitbox.Enabled, Config.Reach.Enabled = false, false
	Config.Move.WalkEnabled, Config.Move.JumpEnabled = false, false
	Config.Move.Noclip, Config.Move.InfJump, Config.Move.AutoGun = false, false, false
	Config.World.Fullbright, Config.World.NoFog = false, false
	Config.Kill.Enabled = false
	Config.AntiAim.Enabled = false
	Config.Cosmetic.Trail = false
	Config.Spectate.Enabled = false
	setAntiAFK(false)

	pcall(updateMovement)
	pcall(restoreNoclip)
	pcall(updateReach)
	pcall(updateAntiAim)
	pcall(updateSpectate)
	for plr in pairs(HB) do restoreHitbox(plr) end
	for plr in pairs(ESPStore) do removeESP(plr) end
	for handle, trail in pairs(TrailStore) do pcall(function() trail:Destroy() end) TrailStore[handle] = nil end
	removeGunESP()
	applyWorld()
	setFPS(false)

	pcall(function() Gui:Destroy() end)
	ENV.ForgeMM2 = nil
end

------------------------------------------------------------------------
-- UI
------------------------------------------------------------------------
local baseScale = math.clamp(workspace.CurrentCamera.ViewportSize.X / 720, 0.72, 1)

local Main = new("CanvasGroup", {
	Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(520, 340), BackgroundTransparency = 1,
	GroupTransparency = 1, Visible = false, BorderSizePixel = 0,
}, Gui)
corner(Main, 14)
stroke(Main, THEME.White, 0.75, 1)
-- Solid glass backdrop lives in its own Frame. A UIGradient placed directly on a
-- CanvasGroup tints everything inside it, which is what made the menu look invisible.
local MainBg = new("Frame", {
	Name = "Backdrop", Size = UDim2.fromScale(1, 1), BackgroundColor3 = THEME.White,
	BackgroundTransparency = 0.05, BorderSizePixel = 0, ZIndex = 0,
}, Main)
new("UIGradient", {
	Color = ColorSequence.new(Color3.fromRGB(26, 26, 29), Color3.fromRGB(4, 4, 5)), Rotation = 90,
}, MainBg)
logoImage("ImageLabel", { -- Forge logo watermark
	Name = "Watermark", BackgroundTransparency = 1, ImageTransparency = 0.9,
	AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -10), Size = UDim2.fromOffset(170, 170),
	ScaleType = Enum.ScaleType.Fit, ZIndex = 1,
}, Main)
local MainScale = new("UIScale", { Scale = baseScale * 0.9 }, Main)

-- Top bar
local TopBar = new("Frame", { Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1 }, Main)
logoImage("ImageLabel", {
	BackgroundTransparency = 1, Size = UDim2.fromOffset(26, 26), Position = UDim2.fromOffset(12, 8),
}, TopBar)
local Title = new("TextLabel", {
	Text = "", RichText = true, BackgroundTransparency = 1, Position = UDim2.fromOffset(46, 0),
	Size = UDim2.new(0, 200, 1, 0), TextXAlignment = Enum.TextXAlignment.Left,
	Font = Enum.Font.GothamBlack, TextSize = 16, TextColor3 = THEME.Text,
}, TopBar)
onTheme(function()
	Title.Text = string.format('FORGE <font color="#%s">MM2</font>', THEME.Accent:ToHex())
end)
local CloseBtn = new("TextButton", {
	Text = "–", Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = THEME.Text, AutoButtonColor = false,
	AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(28, 28),
	BackgroundColor3 = THEME.Panel, BackgroundTransparency = 0.3,
}, TopBar)
corner(CloseBtn, 8)
new("Frame", {
	Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1),
	BackgroundColor3 = THEME.White, BackgroundTransparency = 0.9, BorderSizePixel = 0,
}, TopBar)
makeDraggable(TopBar, Main)

-- Sidebar + content
local Sidebar = new("ScrollingFrame", {
	Position = UDim2.fromOffset(0, 42), Size = UDim2.new(0, 118, 1, -42), BackgroundTransparency = 1,
	BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y,
}, Main)
themed(Sidebar, "ScrollBarImageColor3", "Accent")
new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, Sidebar)
new("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 10) }, Sidebar)

local Content = new("Frame", {
	Position = UDim2.fromOffset(126, 50), Size = UDim2.new(1, -136, 1, -60), BackgroundTransparency = 1,
}, Main)

local pages, tabButtons, currentTab = {}, {}, nil

local function selectTab(name)
	currentTab = name
	for n, page in pairs(pages) do page.Visible = (n == name) end
	for n, btn in pairs(tabButtons) do
		local active = (n == name)
		tween(btn, 0.2, { BackgroundTransparency = active and 0.15 or 1, TextColor3 = active and THEME.Accent or THEME.Sub })
	end
end
onTheme(function() if currentTab then selectTab(currentTab) end end)

local function makePage(name, order)
	local page = new("ScrollingFrame", {
		Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false,
	}, Content)
	themed(page, "ScrollBarImageColor3", "Accent")
	new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, page)
	new("UIPadding", { PaddingBottom = UDim.new(0, 8), PaddingRight = UDim.new(0, 6) }, page)
	pages[name] = page

	local btn = new("TextButton", {
		Text = name, Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = THEME.Sub, AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = THEME.Panel, BackgroundTransparency = 1, LayoutOrder = order,
	}, Sidebar)
	corner(btn, 8)
	btn.Activated:Connect(function() selectTab(name) end)
	tabButtons[name] = btn
	return page
end

-- Control builders
local function makeRow(page, height)
	local row = new("Frame", {
		Size = UDim2.new(1, 0, 0, height), BackgroundColor3 = THEME.Panel,
		BackgroundTransparency = 0.35, BorderSizePixel = 0,
	}, page)
	corner(row, 8)
	stroke(row, THEME.White, 0.92, 1)
	return row
end

local function rowLabel(row, text, widthOffset)
	return new("TextLabel", {
		Text = text, Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = THEME.Text,
		BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, widthOffset or -70, 0, 36),
	}, row)
end

-- Every menu control is also recorded here so the SILO hub can list and drive it by category
function Hop.regFeature(page, label, kind, get, set, opts)
	Hop.features[#Hop.features + 1] = { page = page.Name, label = label, kind = kind, get = get, set = set, opts = opts }
end

local function addSection(page, text)
	new("TextLabel", {
		Text = string.upper(text), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = THEME.Sub,
		BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 18),
	}, page)
end

local function addInfo(page, text)
	new("TextLabel", {
		Text = text, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = THEME.Sub, TextWrapped = true,
		BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
		Size = UDim2.new(1, 0, 0, 44),
	}, page)
end

local function addToggle(page, text, default, callback, path)
	local row = makeRow(page, 36)
	rowLabel(row, text)
	local sw = new("TextButton", {
		Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(40, 20), AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0), BackgroundColor3 = THEME.Off,
	}, row)
	corner(sw, 10)
	local knob = new("Frame", {
		Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0),
		BackgroundColor3 = THEME.White,
	}, sw)
	corner(knob, 7)

	local state = default
	local function render(animate)
		local c = state and THEME.Accent or THEME.Off
		local p = state and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
		local kc = state and Color3.fromRGB(10, 10, 12) or Color3.fromRGB(210, 210, 215)
		if animate then
			tween(sw, 0.18, { BackgroundColor3 = c })
			tween(knob, 0.18, { Position = p, BackgroundColor3 = kc })
		else
			sw.BackgroundColor3, knob.Position, knob.BackgroundColor3 = c, p, kc
		end
	end
	onTheme(function() render(false) end)

	sw.Activated:Connect(function()
		state = not state
		render(true)
		local ok, err = pcall(callback, state)
		if not ok then warn("[Forge MM2] toggle error:", err) end
	end)

	if path then
		ControlRegistry[path] = function(v)
			state = v
			render(false)
		end
	end
	Hop.reg(page, text, function(arg)
		local v
		if arg == "on" or arg == "1" or arg == "true" then v = true
		elseif arg == "off" or arg == "0" or arg == "false" then v = false
		else v = not state end
		state = v
		render(true)
		pcall(callback, v)
		return text .. (v and ": ON" or ": OFF")
	end)
	Hop.regFeature(page, text, "toggle", function() return state end, function(v) state = v; render(true); pcall(callback, v) end)
end

local function addSlider(page, text, min, max, default, step, callback, path)
	local row = makeRow(page, 52)
	rowLabel(row, text, -80).Size = UDim2.new(1, -80, 0, 26)
	local fmt = step < 1 and "%.2f" or "%d"
	local valueLabel = new("TextLabel", {
		Text = string.format(fmt, default), Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = THEME.Accent,
		BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 0), Size = UDim2.fromOffset(60, 26),
	}, row)
	themed(valueLabel, "TextColor3", "Accent")

	local hit = new("TextButton", {
		Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
		Position = UDim2.new(0, 12, 0, 26), Size = UDim2.new(1, -24, 0, 22),
	}, row)
	local bar = new("Frame", {
		AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 6),
		BackgroundColor3 = THEME.Off, BorderSizePixel = 0,
	}, hit)
	corner(bar, 3)
	local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = THEME.White, BorderSizePixel = 0 }, bar)
	corner(fill, 3)
	local grad = new("UIGradient", {}, fill)
	onTheme(function() grad.Color = ColorSequence.new(THEME.Accent2, THEME.Accent) end)
	local knob = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = THEME.White,
	}, bar)
	corner(knob, 7)
	themed(stroke(knob, THEME.Accent, 0.2, 2), "Color", "Accent")

	local cur = default
	local function setValue(v, fire)
		v = math.clamp(math.floor(v / step + 0.5) * step, min, max)
		cur = v
		local rel = (v - min) / (max - min)
		fill.Size = UDim2.fromScale(rel, 1)
		knob.Position = UDim2.fromScale(rel, 0.5)
		valueLabel.Text = string.format(fmt, v)
		if fire then pcall(callback, v) end
	end
	setValue(default, false)

	local dragging = false
	local function fromX(x)
		local rel = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
		setValue(min + (max - min) * rel, true)
	end

	hit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			page.ScrollingEnabled = false
			fromX(input.Position.X)
		end
	end)
	track(UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			fromX(input.Position.X)
		end
	end))
	track(UserInputService.InputEnded:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			dragging = false
			page.ScrollingEnabled = true
		end
	end))

	if path then
		ControlRegistry[path] = function(v) setValue(v, false) end
	end
	Hop.reg(page, text, function(arg)
		local n = tonumber(arg)
		if not n then return text .. ": " .. string.format(fmt, cur) .. "  (range " .. min .. " to " .. max .. ")" end
		setValue(n, true)
		return text .. ": " .. string.format(fmt, cur)
	end)
	Hop.regFeature(page, text, "slider", function() return cur end, function(v) setValue(v, true) end, { min = min, max = max, step = step })
end

local function addCycle(page, text, options, default, callback, path)
	local row = makeRow(page, 36)
	rowLabel(row, text, -120)
	local idx = table.find(options, default) or 1
	local btn = new("TextButton", {
		Text = options[idx], Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = THEME.Accent, AutoButtonColor = false,
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(104, 24),
		BackgroundColor3 = THEME.Bg, BackgroundTransparency = 0.2,
	}, row)
	corner(btn, 6)
	themed(btn, "TextColor3", "Accent")
	themed(stroke(btn, THEME.Accent, 0.6, 1), "Color", "Accent")
	btn.Activated:Connect(function()
		idx = idx % #options + 1
		btn.Text = options[idx]
		pcall(callback, options[idx])
	end)

	if path then
		ControlRegistry[path] = function(v)
			local i = table.find(options, v)
			if i then
				idx = i
				btn.Text = options[idx]
			end
		end
	end
	Hop.reg(page, text, function(arg)
		local pick
		local want = (arg:lower():gsub("[^%w]", ""))
		if want ~= "" then
			for i, o in ipairs(options) do
				local key = (o:lower():gsub("[^%w]", ""))
				if key == want then pick = i break end
				if not pick and key:sub(1, #want) == want then pick = i end
			end
			if not pick then return text .. " options: " .. table.concat(options, ", ") end
		end
		idx = pick or (idx % #options + 1)
		btn.Text = options[idx]
		pcall(callback, options[idx])
		return text .. ": " .. options[idx]
	end)
	Hop.regFeature(page, text, "cycle", function() return options[idx] end, function(v)
		local i = table.find(options, v)
		if i then idx = i; btn.Text = options[idx]; pcall(callback, options[idx]) end
	end, { options = options })
end

local function addButton(page, text, callback)
	local btn = new("TextButton", {
		Text = text, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = THEME.Text, AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = THEME.Panel, BackgroundTransparency = 0.35,
	}, page)
	corner(btn, 8)
	themed(stroke(btn, THEME.Accent, 0.6, 1), "Color", "Accent")
	btn.Activated:Connect(function() pcall(callback) end)
	Hop.reg(page, text, function()
		pcall(callback)
		return text
	end)
	Hop.regFeature(page, text, "button", nil, function() pcall(callback) end)
	return btn
end

local function addInput(page, text, default, placeholder, callback, path)
	local row = makeRow(page, 58)
	rowLabel(row, text, -12).Size = UDim2.new(1, -24, 0, 22)
	local box = new("TextBox", {
		Text = default or "", PlaceholderText = placeholder or "", ClearTextOnFocus = false,
		Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = THEME.Text, PlaceholderColor3 = THEME.Sub,
		TextXAlignment = Enum.TextXAlignment.Left, BackgroundColor3 = THEME.Bg, BackgroundTransparency = 0.2,
		Position = UDim2.fromOffset(12, 26), Size = UDim2.new(1, -24, 0, 24),
	}, row)
	corner(box, 6)
	themed(stroke(box, THEME.Accent, 0.6, 1), "Color", "Accent")
	new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, box)
	box.FocusLost:Connect(function(enter)
		if enter then pcall(callback, box.Text) end
	end)
	if path then
		ControlRegistry[path] = function(v) box.Text = tostring(v) end
	end
	Hop.reg(page, text, function(_, raw)
		if raw == nil or raw == "" then return text .. ": " .. box.Text end
		box.Text = raw
		pcall(callback, raw)
		return text .. " set"
	end)
	Hop.regFeature(page, text, "input", function() return box.Text end, function(v) box.Text = tostring(v); pcall(callback, box.Text) end)
	return box
end

function FN.addSwatches(page)
	local row = makeRow(page, 58)
	rowLabel(row, "Accent Theme", -12).Size = UDim2.new(1, -140, 0, 26)
	local nameLabel = new("TextLabel", {
		Font = Enum.Font.GothamBold, TextSize = 12, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 0), Size = UDim2.fromOffset(120, 26), Text = "",
	}, row)
	onTheme(function()
		nameLabel.Text = CurrentTheme
		nameLabel.TextColor3 = THEME.Accent
	end)

	local holder = new("Frame", {
		BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 28), Size = UDim2.new(1, -24, 0, 24),
	}, row)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10) }, holder)
	for _, name in ipairs({ "Monochrome", "Cyber Cyan", "Neon Orange", "Matrix Green", "Deep Purple", "Blood Red" }) do
		local b = new("TextButton", {
			Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(24, 24), BackgroundColor3 = PRESETS[name][1],
		}, holder)
		corner(b, 12)
		stroke(b, THEME.White, 0.6, 1)
		b.Activated:Connect(function() FN.applyTheme(name) end)
	end
end

-- Pages
local espPage      = makePage("ESP", 1)
local aimPage      = makePage("Aim", 2)
local combatPage   = makePage("Combat", 3)
local movePage     = makePage("Move", 4)
local worldPage    = makePage("World", 5)
local safetyPage   = makePage("Safety", 6)
local cosmeticPage = makePage("Cosmetics", 7)
local playersPage  = makePage("Players", 8)
local miscPage     = makePage("Misc", 9)

-- ESP
addSection(espPage, "Body highlight")
addToggle(espPage, "ESP Murderer (Red)", Config.ESP.Murderer, function(v) Config.ESP.Murderer = v end, "ESP.Murderer")
addToggle(espPage, "ESP Sheriff (Blue)", Config.ESP.Sheriff, function(v) Config.ESP.Sheriff = v end, "ESP.Sheriff")
addToggle(espPage, "ESP Innocent (Green)", Config.ESP.Innocent, function(v) Config.ESP.Innocent = v end, "ESP.Innocent")
addToggle(espPage, "ESP Dropped Gun (Yellow)", Config.ESP.Gun, function(v) Config.ESP.Gun = v end, "ESP.Gun")
addToggle(espPage, "Tracer Lines", Config.ESP.Tracers, function(v) Config.ESP.Tracers = v end, "ESP.Tracers")
addInfo(espPage, "Highlights the whole body and shows the player's name through walls. Tracers only draw to the roles you turn on.")
addSection(espPage, "Round announcer")
addToggle(espPage, "On-Screen Notification", Config.ESP.Toast, function(v) Config.ESP.Toast = v end, "ESP.Toast")
addToggle(espPage, "Local Chat Message", Config.ESP.Chat, function(v) Config.ESP.Chat = v end, "ESP.Chat")

-- Aim
addSection(aimPage, "Smooth aimlock")
addToggle(aimPage, "Enable Aimlock", Config.Aim.Enabled, function(v)
	Config.Aim.Enabled = v
end, "Aim.Enabled")
addSlider(aimPage, "Lock Speed (low = smoother)", 1, 30, Config.Aim.Speed, 1, function(v) Config.Aim.Speed = v end)
addToggle(aimPage, "Movement Prediction", Config.Aim.Prediction, function(v) Config.Aim.Prediction = v end, "Aim.Prediction")
addToggle(aimPage, "Touch: Hold Screen To Aim", Config.Aim.TouchHold, function(v) Config.Aim.TouchHold = v end, "Aim.TouchHold")
addSection(aimPage, "Silent aim")
addToggle(aimPage, "Enable Silent Aim", Config.Silent.Enabled, function(v) Config.Silent.Enabled = v end, "Silent.Enabled")
addSlider(aimPage, "FOV Radius (px)", 30, 400, Config.Silent.FOV, 5, function(v) Config.Silent.FOV = v end)
addToggle(aimPage, "Show FOV Circle", Config.Silent.ShowFOV, function(v) Config.Silent.ShowFOV = v end, "Silent.ShowFOV")
addInfo(aimPage, (RemoteHookOK and IndexHookOK) and "Silent aim: remote + mouse hooks ACTIVE. Shots go to the Murderer while they are inside the circle."
	or HookOK and ("Silent aim: " .. (RemoteHookOK and "remote" or "mouse") .. " hook ACTIVE (other hook unavailable).")
	or "Silent aim: no hook support in this executor, using tap/click fallback (taps fire the gun at the Murderer).")
addSection(aimPage, "Auto-shoot")
addToggle(aimPage, "Auto-Shoot Murderer", Config.Auto.Enabled, function(v) Config.Auto.Enabled = v end, "Auto.Enabled")
addSlider(aimPage, "Trigger Radius (px)", 5, 200, Config.Auto.Radius, 1, function(v) Config.Auto.Radius = v end)
addToggle(aimPage, "Wall Check", Config.Auto.WallCheck, function(v) Config.Auto.WallCheck = v end, "Auto.WallCheck")
addInfo(aimPage, "Fires when the Murderer is in your crosshair with a clear line of sight (Gun equipped).")

-- Combat
addSection(combatPage, "Hitbox multiplier")
addToggle(combatPage, "Enable Hitbox", Config.Hitbox.Enabled, function(v)
	Config.Hitbox.Enabled = v
	if not v then
		for plr in pairs(HB) do restoreHitbox(plr) end
	end
end)
addSlider(combatPage, "Hitbox Size", 2, 30, Config.Hitbox.Size, 1, function(v) Config.Hitbox.Size = v end)
addCycle(combatPage, "Target", { "Murderer", "All Players" }, Config.Hitbox.Target, function(v) Config.Hitbox.Target = v end)
addSection(combatPage, "Reach modifier")
addToggle(combatPage, "Enable Reach", Config.Reach.Enabled, function(v) Config.Reach.Enabled = v end, "Reach.Enabled")
addSlider(combatPage, "Reach Size", 2, 30, Config.Reach.Size, 1, function(v) Config.Reach.Size = v end)
addCycle(combatPage, "Tool", { "Knife", "Gun", "Both" }, Config.Reach.Tool, function(v) Config.Reach.Tool = v end)
addInfo(combatPage, "Reach enlarges the tool handle. Whether hits count depends on how the game validates them.")
addSection(combatPage, "Murderer tools")
addToggle(combatPage, "Auto Kill All", Config.Kill.Enabled, function(v)
	Config.Kill.Enabled = v
	if v then FN.startKillAll() end
end)
addSlider(combatPage, "Stab Delay (sec)", 0.1, 1, Config.Kill.Delay, 0.05, function(v) Config.Kill.Delay = v end)
addToggle(combatPage, "Return To Start When Done", Config.Kill.Return, function(v) Config.Kill.Return = v end, "Kill.Return")
addInfo(combatPage, "Hold the Knife: teleports behind every living player from any distance and stabs, rechecking until nobody is left, then shows VICTORY.")

-- Move
addSection(movePage, "Speed & jump")
addToggle(movePage, "Custom WalkSpeed", Config.Move.WalkEnabled, function(v) Config.Move.WalkEnabled = v end, "Move.WalkEnabled")
addSlider(movePage, "WalkSpeed", 16, 150, Config.Move.WalkSpeed, 1, function(v) Config.Move.WalkSpeed = v end)
addToggle(movePage, "Custom JumpPower", Config.Move.JumpEnabled, function(v) Config.Move.JumpEnabled = v end, "Move.JumpEnabled")
addSlider(movePage, "JumpPower", 50, 250, Config.Move.JumpPower, 1, function(v) Config.Move.JumpPower = v end)
addSection(movePage, "Mobility")
addToggle(movePage, "Infinite Jump", Config.Move.InfJump, function(v) Config.Move.InfJump = v end, "Move.InfJump")
addToggle(movePage, "Noclip", Config.Move.Noclip, function(v) Config.Move.Noclip = v end, "Move.Noclip")
addSection(movePage, "Gun pickup")
addToggle(movePage, "Auto-Grab Dropped Gun", Config.Move.AutoGun, function(v) Config.Move.AutoGun = v end, "Move.AutoGun")
addToggle(movePage, "Return After Pickup", Config.Move.ReturnAfter, function(v) Config.Move.ReturnAfter = v end, "Move.ReturnAfter")

-- World
addSection(worldPage, "Lighting")
addToggle(worldPage, "Fullbright", Config.World.Fullbright, function(v) Config.World.Fullbright = v end, "World.Fullbright")
addToggle(worldPage, "Remove Fog", Config.World.NoFog, function(v) Config.World.NoFog = v end, "World.NoFog")
addSection(worldPage, "Performance")
addToggle(worldPage, "FPS Booster", Config.World.FPS, function(v)
	Config.World.FPS = v
	setFPS(v)
end)
addInfo(worldPage, "FPS Booster flattens materials, hides decals/particles and disables shadows. Turning it off restores them.")

-- Safety
addSection(safetyPage, "Anti-detection")
addToggle(safetyPage, "Anti-Aim (random body rotation)", Config.AntiAim.Enabled, function(v) Config.AntiAim.Enabled = v end, "AntiAim.Enabled")
addInfo(safetyPage, "Decouples which way your character visually faces from your real movement, to throw off aim-predicting players or bots. It does not change your hitbox or movement.")
addSection(safetyPage, "Server")
addButton(safetyPage, "Rejoin This Server", rejoinServer)
addButton(safetyPage, "Hop To A New Server", hopServer)
addToggle(safetyPage, "Anti-AFK Kicker", Config.System.AntiAFK, function(v)
	Config.System.AntiAFK = v
	setAntiAFK(v)
end, "System.AntiAFK")
addSection(safetyPage, "Menu keybind")
addCycle(safetyPage, "Toggle Menu Key", { "RightShift", "RightAlt", "F4", "Backquote" }, "RightShift", function(v) MenuKey = Enum.KeyCode[v] end)
addSection(safetyPage, "Config file")
addButton(safetyPage, "Save Config", FN.saveConfig)
addButton(safetyPage, "Load Config", function() loadConfig(false) end)
addInfo(safetyPage, "Saving/loading needs an executor with file support (writefile/readfile). Your last saved config loads automatically on startup.")

-- Config tab: named config slots ------------------------------------------------------------------
do
	local configPage = makePage("Config", 14)
	local CS = { slot = 1 }
	local nameBox
	local function slotName(n)
		local pack = readSlot(n)
		return pack and tostring(pack.name or "") or ""
	end
	addSection(configPage, "Config slots")
	addInfo(configPage, "Pick a slot, type a name, then press Save. Load restores every setting you saved in that slot. Each slot keeps its own name and settings.")
	addCycle(configPage, "Slot", { "Slot 1", "Slot 2" }, "Slot 1", function(v)
		CS.slot = tonumber(tostring(v):match("%d+")) or 1
		local nm = slotName(CS.slot)
		if nameBox then nameBox.Text = nm end
		notify(nm ~= "" and ("Slot " .. CS.slot .. ": " .. nm) or ("Slot " .. CS.slot .. " is empty"), THEME.Sub)
	end)
	nameBox = addInput(configPage, "Config Name", slotName(1), "e.g. Legit Sheriff", function(t) end)
	Hop.features[#Hop.features].opts = { commitOnBlur = true } -- SILO hub commits this box without needing Enter
	addButton(configPage, "Save Config To Slot", function()
		local ok, nm = FN.saveSlot(CS.slot, nameBox and nameBox.Text or "")
		if ok and nameBox then nameBox.Text = nm end
	end)
	addButton(configPage, "Load Config From Slot", function()
		local ok, nm = FN.loadSlot(CS.slot)
		if ok and nameBox and nm then nameBox.Text = tostring(nm) end
	end)
end

-- Cosmetics
addSection(cosmeticPage, "Weapon trail")
addToggle(cosmeticPage, "Knife / Gun Trail", Config.Cosmetic.Trail, function(v) Config.Cosmetic.Trail = v end, "Cosmetic.Trail")
addInfo(cosmeticPage, "Adds a glowing trail to whatever tool you're holding, in your current accent colors. Visible to you only.")
addSection(cosmeticPage, "Kill effects")
addToggle(cosmeticPage, "Kill Particle + Sound", Config.Cosmetic.KillFX, function(v) Config.Cosmetic.KillFX = v end, "Cosmetic.KillFX")
addInput(cosmeticPage, "Kill Sound ID", Config.Cosmetic.KillSoundId, "rbxassetid://... (optional)",
	function(text) Config.Cosmetic.KillSoundId = text end, "Cosmetic.KillSoundId")
addInfo(cosmeticPage, "Plays locally whenever a player dies while you're the Murderer or Sheriff. Leave the Sound ID blank for particles only.")
addInfo(cosmeticPage, "No weapon-skin changer: real MM2 skins are paid Roblox assets and we don't have their IDs to swap in correctly. The trail above is a safe stand-in.")

-- Players
addSection(playersPage, "Target lock")
local targetListFrame = new("Frame", {
	Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
}, playersPage)
new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, targetListFrame)

local targetInfoRow = makeRow(playersPage, 76)
local targetNameLabel = new("TextLabel", {
	Text = "No target selected", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = THEME.Text,
	BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -24, 0, 18),
}, targetInfoRow)
local targetDistLabel = new("TextLabel", {
	Text = "", Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = THEME.Sub, BackgroundTransparency = 1,
	TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(12, 26), Size = UDim2.new(1, -24, 0, 16),
}, targetInfoRow)
local targetItemLabel = new("TextLabel", {
	Text = "", Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = THEME.Sub, BackgroundTransparency = 1,
	TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(12, 44), Size = UDim2.new(1, -24, 0, 16),
}, targetInfoRow)
local targetHealthLabel = new("TextLabel", {
	Text = "", Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = THEME.Sub, BackgroundTransparency = 1,
	TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(12, 60), Size = UDim2.new(1, -24, 0, 16),
}, targetInfoRow)

local function rebuildTargetList()
	targetListFrame:ClearAllChildren()
	new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, targetListFrame)
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP then
			local row = makeRow(targetListFrame, 30)
			local btn = new("TextButton", {
				Text = plr.DisplayName, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = THEME.Text,
				AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
				TextXAlignment = Enum.TextXAlignment.Left,
			}, row)
			new("UIPadding", { PaddingLeft = UDim.new(0, 12) }, btn)
			btn.Activated:Connect(function()
				Target = plr
				rebuildTargetList()
			end)
			if plr == Target then stroke(row, THEME.Accent, 0.3, 1) end
		end
	end
end
rebuildTargetList()
track(Players.PlayerAdded:Connect(rebuildTargetList))
track(Players.PlayerRemoving:Connect(function(plr)
	if Target == plr then Target = nil end
	task.defer(rebuildTargetList)
end))

TargetInfoRefresh = function()
	if not Target or not Target.Parent then
		targetNameLabel.Text, targetDistLabel.Text, targetItemLabel.Text, targetHealthLabel.Text = "No target selected", "", "", ""
		return
	end
	local char = Target.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local myRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")

	targetNameLabel.Text = Target.DisplayName .. " (" .. (RoleCache[Target] or "Innocent") .. ")"
	targetDistLabel.Text = (hrp and myRoot) and ("Distance: " .. math.floor((hrp.Position - myRoot.Position).Magnitude) .. " studs") or "Distance: --"
	local tool = char and char:FindFirstChildWhichIsA("Tool")
	targetItemLabel.Text = "Holding: " .. (tool and tool.Name or "None")
	targetHealthLabel.Text = hum and ("Health: " .. math.floor(hum.Health) .. " / " .. math.floor(hum.MaxHealth)) or "Health: --"
end

addSection(playersPage, "Spectate")
addToggle(playersPage, "Spectate Enabled", Config.Spectate.Enabled, function(v) Config.Spectate.Enabled = v end, "Spectate.Enabled")
addCycle(playersPage, "Spectate Target", { "Murderer", "Sheriff" }, Config.Spectate.Target, function(v) Config.Spectate.Target = v end, "Spectate.Target")
addInfo(playersPage, "Switches your camera to whoever holds the Knife or Gun. Works even after you die; turn it off to return to normal.")

addSection(playersPage, "Player watchlist")
addInput(playersPage, "Add Username", "", "exact username", function(text)
	text = text:gsub("%s+", "")
	if text ~= "" then
		WatchList[string.lower(text)] = true
		notify("Added to watchlist: " .. text, THEME.Accent)
		if WatchListRefresh then WatchListRefresh() end
	end
end)
local watchListFrame = new("Frame", {
	Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
}, playersPage)
new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, watchListFrame)
WatchListRefresh = function()
	watchListFrame:ClearAllChildren()
	new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, watchListFrame)
	for name in pairs(WatchList) do
		local row = makeRow(watchListFrame, 30)
		new("TextLabel", {
			Text = name, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = THEME.Text,
			BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -44, 1, 0),
		}, row)
		local x = new("TextButton", {
			Text = "x", Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = THEME.Sub, AutoButtonColor = false,
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(22, 22),
			BackgroundTransparency = 1,
		}, row)
		x.Activated:Connect(function()
			WatchList[name] = nil
			WatchListRefresh()
		end)
	end
end
addToggle(playersPage, "Enable Watchlist Alerts", Config.Watch.Enabled, function(v) Config.Watch.Enabled = v end, "Watch.Enabled")
addToggle(playersPage, "Auto-Hop On Match", Config.Watch.AutoHop, function(v) Config.Watch.AutoHop = v end, "Watch.AutoHop")
addInfo(playersPage, "Matches only the exact usernames you add above. There's no reliable way to detect Roblox staff or \"flagged\" accounts from a script, so this can't do that.")


--// EXTRAS: X-Ray, map teleports, death replay, murderer profiler, lead dot, knife predictor, auto-dodge
-- Kept inside one function so it doesn't use up the script's 200-local limit.
xpcall(function()
	local X = Config.Extras
	local Workspace = workspace
	local Debris = game:GetService("Debris")

	local cleanups = {}
	local function onCleanup(f) cleanups[#cleanups + 1] = f end
	track({ Disconnect = function() for _, f in ipairs(cleanups) do pcall(f) end end })

	local function myRoot()
		local c = LP.Character
		return c and c:FindFirstChild("HumanoidRootPart")
	end
	local function myHum()
		local c = LP.Character
		return c and c:FindFirstChildOfClass("Humanoid")
	end

	-- Client-side scratch folder for 3D drawings (trajectory arc, replay ghosts)
	local Draw = Instance.new("Folder")
	Draw.Name = "ForgeDraw"
	Draw.Parent = Workspace
	onCleanup(function() Draw:Destroy() end)

	local rayP = RaycastParams.new()
	rayP.FilterType = Enum.RaycastFilterType.Exclude
	local function setFilter(...)
		local t = { Draw }
		local c = LP.Character
		if c then t[#t + 1] = c end
		for _, inst in ipairs({ ... }) do t[#t + 1] = inst end
		rayP.FilterDescendantsInstances = t
	end

	-- Target velocity tracker (from real position history, more reliable than AssemblyLinearVelocity on other players)
	local hist = setmetatable({}, { __mode = "k" })
	track(RunService.Heartbeat:Connect(function()
		if not (X.AutoThrow or X.Lead) then return end
		local now = os.clock()
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LP then
				local hrp = aliveRoot(plr)
				local h = hist[plr]
				if hrp then
					if not h then h = {} hist[plr] = h end
					h[#h + 1] = { t = now, p = hrp.Position }
					while #h > 0 and now - h[1].t > 0.8 do table.remove(h, 1) end
				elseif h then
					hist[plr] = nil
				end
			end
		end
	end))

	local function sampleAt(h, tt)
		for i = 1, #h do
			if h[i].t >= tt then return h[i] end
		end
		return h[#h]
	end

	-- returns horizontal velocity and whether the target has been moving steadily (not turning / starting / stopping)
	local function getVel(plr)
		local h = hist[plr]
		if not h or #h < 6 then
			local hrp = aliveRoot(plr)
			if hrp then
				local v = hrp.AssemblyLinearVelocity
				return Vector3.new(v.X, 0, v.Z), true
			end
			return Vector3.zero, true
		end
		local a = h[#h]
		local b, c = sampleAt(h, a.t - 0.25), sampleAt(h, a.t - 0.5)
		local dt1, dt0 = a.t - b.t, b.t - c.t
		if dt1 < 0.05 then return Vector3.zero, true end
		local v1 = (a.p - b.p) / dt1
		v1 = Vector3.new(v1.X, 0, v1.Z)
		local stable = true
		if dt0 > 0.05 then
			local v0 = (b.p - c.p) / dt0
			v0 = Vector3.new(v0.X, 0, v0.Z)
			local m1, m0 = v1.Magnitude, v0.Magnitude
			if m1 > 4 and m0 > 4 then
				stable = (v1:Dot(v0) / (m1 * m0)) > 0.8 and math.abs(m1 - m0) < 6
			elseif math.abs(m1 - m0) > 8 then
				stable = false
			end
		end
		return v1, stable
	end

	local function getPing()
		local ok, p = pcall(function() return LP:GetNetworkPing() end)
		if not ok or type(p) ~= "number" then return 0.08 end
		return math.clamp(p, 0, 0.4)
	end

	------------------------------------------------------------------
	-- 1) X-RAY VISION: makes big map parts (walls/floors) see-through, client-side only
	------------------------------------------------------------------
	local xrayOrig = setmetatable({}, { __mode = "k" }) -- part -> original LocalTransparencyModifier
	local xrayToken = 0

	local function xrayEligible(p)
		if not p:IsA("BasePart") or p:IsA("Terrain") then return false end
		if p.Transparency >= 0.95 or p.Size.Magnitude < 7 then return false end
		local m = p:FindFirstAncestorOfClass("Model")
		if m and m:FindFirstChildOfClass("Humanoid") then return false end
		return true
	end
	local function xrayApply(p)
		if xrayOrig[p] == nil then xrayOrig[p] = p.LocalTransparencyModifier end
		p.LocalTransparencyModifier = X.XRayAlpha
	end
	local function xrayScan()
		xrayToken += 1
		local mine = xrayToken
		task.spawn(function()
			local n = 0
			for _, d in ipairs(Workspace:GetDescendants()) do
				if mine ~= xrayToken or not X.XRay then return end
				if xrayEligible(d) then pcall(xrayApply, d) end
				n += 1
				if n % 400 == 0 then task.wait() end
			end
		end)
	end
	local function xrayRestore()
		xrayToken += 1
		for p, v in pairs(xrayOrig) do
			pcall(function() p.LocalTransparencyModifier = v end)
			xrayOrig[p] = nil
		end
	end
	local function xrayRetint()
		for p in pairs(xrayOrig) do
			pcall(function() p.LocalTransparencyModifier = X.XRayAlpha end)
		end
	end
	onCleanup(xrayRestore)

	track(Workspace.DescendantAdded:Connect(function(d)
		if X.XRay and d:IsA("BasePart") then
			task.defer(function()
				if X.XRay and d.Parent and xrayEligible(d) then pcall(xrayApply, d) end
			end)
		end
	end))

	local xrayOn, xrayShownAlpha, xrayAcc = false, nil, 0
	track(RunService.Heartbeat:Connect(function(dt)
		xrayAcc += dt
		if xrayAcc < 0.4 then return end
		xrayAcc = 0
		if X.XRay and not xrayOn then
			xrayOn, xrayShownAlpha = true, X.XRayAlpha
			xrayScan()
		elseif not X.XRay and xrayOn then
			xrayOn = false
			xrayRestore()
		elseif xrayOn and xrayShownAlpha ~= X.XRayAlpha then
			xrayShownAlpha = X.XRayAlpha
			xrayRetint()
		end
	end))

	------------------------------------------------------------------
	-- 2) MAP TELEPORTS (auto-scans the loaded map + per-map saved spots)
	------------------------------------------------------------------
	local prevCF
	local slots, slotSel = {}, 1

	local function findMap()
		local cc = Workspace:FindFirstChild("CoinContainer", true)
		if cc and cc.Parent and cc.Parent ~= Workspace then return cc.Parent end
		for _, m in ipairs(Workspace:GetChildren()) do
			if m:IsA("Model") and not Players:GetPlayerFromCharacter(m)
				and (m:FindFirstChild("Spawns") or m:FindFirstChild("Spawn")) then
				return m
			end
		end
		return nil
	end

	local function teleportTo(pos, label)
		local hrp = myRoot()
		if not hrp then notify("No character to teleport", THEME.Sub) return end
		prevCF = hrp.CFrame
		hrp.CFrame = CFrame.new(pos)
		hrp.AssemblyLinearVelocity = Vector3.zero
		notify("Teleported: " .. label, THEME.Accent)
	end

	local function collectCandidates(map)
		local list = {}
		for _, d in ipairs(map:GetDescendants()) do
			if d:IsA("BasePart") and d.CanCollide and d.Transparency < 0.9 and d.Size.X >= 3 and d.Size.Z >= 3 then
				list[#list + 1] = { pos = Vector3.new(d.Position.X, d.Position.Y + d.Size.Y / 2 + 3.2, d.Position.Z), part = d }
				if #list >= 2500 then break end
			end
		end
		return list
	end

	local function validSpot(c)
		setFilter()
		local down = Workspace:Raycast(c.pos + Vector3.new(0, 1, 0), Vector3.new(0, -6, 0), rayP)
		if not down or down.Normal.Y < 0.7 then return false end
		if Workspace:Raycast(c.pos, Vector3.new(0, 5, 0), rayP) then return false end
		return true
	end

	local DIRS = {}
	for i = 0, 7 do
		local a = math.rad(i * 45)
		DIRS[i + 1] = Vector3.new(math.cos(a), 0, math.sin(a))
	end
	local function enclosure(pos) -- how many of 8 directions are blocked within 10 studs (higher = more hidden nook)
		setFilter()
		local n = 0
		for _, d in ipairs(DIRS) do
			if Workspace:Raycast(pos + Vector3.new(0, 1, 0), d * 10, rayP) then n += 1 end
		end
		return n
	end

	local function runTeleport(kind)
		local map = findMap()
		if not map then notify("No map found (is a round running?)", THEME.Sub) return end
		local hrp = myRoot()
		if not hrp then return end

		if kind == "spawn" then
			local sp = map:FindFirstChild("Spawns") or map:FindFirstChild("Spawn")
			local parts = {}
			if sp then
				for _, c in ipairs(sp:GetDescendants()) do
					if c:IsA("BasePart") then parts[#parts + 1] = c end
				end
			end
			if #parts == 0 then notify("No spawn points found on " .. map.Name, THEME.Sub) return end
			teleportTo(parts[math.random(#parts)].Position + Vector3.new(0, 4, 0), "spawn (" .. map.Name .. ")")
			return
		end

		local list = collectCandidates(map)
		if #list == 0 then notify("Couldn't read this map's geometry", THEME.Sub) return end
		local mr = Murderer and aliveRoot(Murderer)
		local ref = mr and mr.Position or hrp.Position
		for _, c in ipairs(list) do c.d = (c.pos - ref).Magnitude end

		if kind == "high" then
			table.sort(list, function(a, b) return a.pos.Y > b.pos.Y end)
			for i = 1, math.min(#list, 250) do
				if validSpot(list[i]) then teleportTo(list[i].pos, "high ground (" .. map.Name .. ")") return end
			end
		elseif kind == "far" then
			table.sort(list, function(a, b) return a.d > b.d end)
			for i = 1, math.min(#list, 250) do
				if validSpot(list[i]) then
					teleportTo(list[i].pos, (mr and "farthest from Murderer" or "farthest from you") .. " (" .. map.Name .. ")")
					return
				end
			end
		elseif kind == "hide" then
			for i = #list, 2, -1 do
				local j = math.random(i)
				list[i], list[j] = list[j], list[i]
			end
			local best, bestScore
			for i = 1, math.min(#list, 220) do
				local c = list[i]
				if validSpot(c) then
					local score = enclosure(c.pos) * 8 + math.min(c.d, 150) * 0.25
					if not bestScore or score > bestScore then best, bestScore = c, score end
				end
			end
			if best then teleportTo(best.pos, "hideout (" .. map.Name .. ")") return end
		end
		notify("No suitable spot found", THEME.Sub)
	end

	local function slotKey()
		local m = findMap()
		return (m and m.Name or "?") .. ":" .. slotSel
	end

	------------------------------------------------------------------
	-- 3) DEATH / REPLAY CAMERA (records the last 5s of every player, replays top-down)
	------------------------------------------------------------------
	local REC_SECONDS, REC_HZ = 5, 10
	local rec, recAcc = {}, 0
	local replaying, ghosts, replayLabel = false, {}, nil

	track(RunService.Heartbeat:Connect(function(dt)
		if replaying or not X.DeathCam then return end
		recAcc += dt
		if recAcc < 1 / REC_HZ then return end
		recAcc = 0
		local h = myHum()
		if not h or h.Health <= 0 then return end -- keep the footage from before we died
		local frame = { t = os.clock(), d = {}, role = {} }
		for _, plr in ipairs(Players:GetPlayers()) do
			local hrp = aliveRoot(plr)
			if hrp then
				frame.d[plr] = hrp.CFrame
				frame.role[plr] = RoleCache[plr] or "Innocent"
			end
		end
		rec[#rec + 1] = frame
		while #rec > 1 and rec[#rec].t - rec[1].t > REC_SECONDS do table.remove(rec, 1) end
	end))

	local function stopReplay()
		if not replaying then return end
		replaying = false
		pcall(function() RunService:UnbindFromRenderStep("ForgeReplay") end)
		for _, g in pairs(ghosts) do pcall(function() g:Destroy() end) end
		ghosts = {}
		if replayLabel then pcall(function() replayLabel:Destroy() end) replayLabel = nil end
		local c = Workspace.CurrentCamera
		if c then
			c.CameraType = Enum.CameraType.Custom
			local h = myHum()
			if h then c.CameraSubject = h end
		end
	end
	onCleanup(stopReplay)

	local function startReplay()
		if replaying then return end
		if #rec < 8 then notify("Not enough footage recorded yet", THEME.Sub) return end
		local c0 = Workspace.CurrentCamera
		if not c0 then return end
		local frames = rec
		rec = {}
		replaying = true
		c0.CameraType = Enum.CameraType.Scriptable

		for _, f in ipairs(frames) do
			for plr in pairs(f.d) do
				if not ghosts[plr] then
					local role = f.role[plr]
					local col = (plr == LP) and Color3.new(1, 1, 1) or (ROLE_COLORS[role] or ROLE_COLORS.Innocent)
					local g = Instance.new("Part")
					g.Shape = Enum.PartType.Ball
					g.Size = Vector3.new(3, 3, 3)
					g.Anchored, g.CanCollide, g.CanQuery, g.CanTouch, g.CastShadow = true, false, false, false, false
					g.Material = Enum.Material.Neon
					g.Color = col
					g.Transparency = 0.15
					g.Parent = Draw
					local bb = Instance.new("BillboardGui")
					bb.Size = UDim2.fromOffset(120, 20)
					bb.StudsOffset = Vector3.new(0, 3, 0)
					bb.AlwaysOnTop = true
					bb.Adornee = g
					bb.Parent = g
					local tl = Instance.new("TextLabel")
					tl.Size = UDim2.fromScale(1, 1)
					tl.BackgroundTransparency = 1
					tl.Text = (plr == LP) and "YOU" or plr.DisplayName
					tl.TextColor3 = col
					tl.Font = Enum.Font.GothamBold
					tl.TextSize = 13
					tl.TextStrokeTransparency = 0.4
					tl.Parent = bb
					if plr == LP or role == "Murderer" then
						local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
						a0.Position, a1.Position = Vector3.new(0, 1, 0), Vector3.new(0, -1, 0)
						a0.Parent, a1.Parent = g, g
						local tr = Instance.new("Trail")
						tr.Attachment0, tr.Attachment1 = a0, a1
						tr.Lifetime = 1.5
						tr.Color = ColorSequence.new(col)
						tr.Transparency = NumberSequence.new(0.2, 1)
						tr.LightEmission = 1
						tr.Parent = g
					end
					ghosts[plr] = g
				end
			end
		end

		replayLabel = new("TextButton", {
			Text = "REPLAY  -  last 5s  (tap to skip)", Font = Enum.Font.GothamBold, TextSize = 14,
			TextColor3 = THEME.Text, BackgroundColor3 = THEME.Bg, BackgroundTransparency = 0.25,
			AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 70),
			Size = UDim2.fromOffset(280, 30), AutoButtonColor = false, ZIndex = 50,
		}, Gui)
		corner(replayLabel, 8)
		replayLabel.Activated:Connect(stopReplay)

		local t0 = frames[1].t
		local duration = frames[#frames].t - t0
		local elapsed, loops, focus = 0, 2, nil

		RunService:BindToRenderStep("ForgeReplay", Enum.RenderPriority.Camera.Value + 2, function(dt)
			elapsed += dt
			if elapsed > duration + 0.5 then
				loops -= 1
				if loops <= 0 then stopReplay() return end
				elapsed = 0
			end
			local t = math.min(elapsed, duration)
			local i = 1
			while i < #frames - 1 and frames[i + 1].t - t0 < t do i += 1 end
			local f1, f2 = frames[i], frames[i + 1]
			local span = f2.t - f1.t
			local a = span > 0 and math.clamp((t - (f1.t - t0)) / span, 0, 1) or 0

			local myPos, killerPos
			for plr, g in pairs(ghosts) do
				local c1, c2 = f1.d[plr], f2.d[plr]
				local cf = c1 and (c2 and c1:Lerp(c2, a) or c1) or c2
				if cf then
					g.CFrame = cf
					g.Transparency = 0.15
					if plr == LP then myPos = cf.Position end
					if plr ~= LP and f1.role[plr] == "Murderer" then killerPos = cf.Position end
				else
					g.Transparency = 1
				end
			end

			local target, sep = myPos or killerPos, 0
			if myPos and killerPos then
				target = (myPos + killerPos) / 2
				sep = (myPos - killerPos).Magnitude
			end
			if not target then return end
			focus = focus and focus:Lerp(target, 1 - math.exp(-6 * dt)) or target
			local height = 45 + sep * 0.6
			local yaw = elapsed * 0.35
			local off = Vector3.new(math.sin(yaw) * height * 0.3, height, math.cos(yaw) * height * 0.3)
			local cam = Workspace.CurrentCamera
			if cam then
				cam.CameraType = Enum.CameraType.Scriptable
				cam.CFrame = CFrame.lookAt(focus + off, focus)
			end
		end)
	end

	local diedConn
	local function hookChar(ch)
		local hum = ch:WaitForChild("Humanoid", 10)
		if not hum then return end
		if diedConn then diedConn:Disconnect() end
		diedConn = hum.Died:Connect(function()
			if X.DeathCam then task.delay(0.1, startReplay) end
		end)
	end
	if LP.Character then task.spawn(hookChar, LP.Character) end
	track(LP.CharacterAdded:Connect(function(ch)
		stopReplay()
		rec = {}
		hookChar(ch)
	end))
	onCleanup(function() if diedConn then diedConn:Disconnect() end end)

	------------------------------------------------------------------
	-- 4) MURDERER PLAYSTYLE PROFILER
	------------------------------------------------------------------
	local prof = { plr = nil, samples = {}, throws = {}, acc = 0, lastClass = nil, lastAlert = 0 }

	track(RunService.Heartbeat:Connect(function(dt)
		if not X.Profiler then return end
		prof.acc += dt
		if prof.acc < 0.25 then return end
		prof.acc = 0

		local m = Murderer
		if m ~= prof.plr then
			prof.plr, prof.samples, prof.throws, prof.lastClass = m, {}, {}, nil
		end
		if not m then return end
		local hrp = aliveRoot(m)
		if not hrp then return end

		local now = os.clock()
		local v = hrp.AssemblyLinearVelocity
		local nd = math.huge
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= m then
				local r = aliveRoot(p)
				if r then nd = math.min(nd, (r.Position - hrp.Position).Magnitude) end
			end
		end
		prof.samples[#prof.samples + 1] = { t = now, speed = Vector3.new(v.X, 0, v.Z).Magnitude, near = nd }
		while #prof.samples > 0 and now - prof.samples[1].t > 25 do table.remove(prof.samples, 1) end
		while #prof.throws > 0 and now - prof.throws[1] > 25 do table.remove(prof.throws, 1) end
		if #prof.samples < 40 then return end -- need roughly 10s of data first

		local still, sum, closing, n = 0, 0, 0, #prof.samples
		for i, s in ipairs(prof.samples) do
			sum += s.speed
			if s.speed < 2 then still += 1 end
			if i > 1 and s.near < prof.samples[i - 1].near and s.speed > 8 then closing += 1 end
		end
		local avg, stillR, closeR = sum / n, still / n, closing / n

		local class
		if #prof.throws >= 2 then class = "Knife Thrower"
		elseif stillR > 0.5 then class = "Camper"
		elseif avg > 13 and closeR > 0.35 then class = "Aggressive Rusher"
		else class = "Roamer" end

		if class ~= prof.lastClass and now - prof.lastAlert > 12 then
			prof.lastClass, prof.lastAlert = class, now
			notify(m.DisplayName .. ": " .. class, ROLE_COLORS.Murderer)
			chatSay("[Forge] Murderer profile - " .. m.DisplayName .. " looks like a " .. class, ROLE_COLORS.Murderer)
		end
	end))

	------------------------------------------------------------------
	-- 5) SHERIFF LEAD INDICATOR (dot ahead of the Murderer's velocity)
	------------------------------------------------------------------
	local leadLine = new("Frame", {
		Name = "ForgeLeadLine", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(0, 2),
		BackgroundColor3 = Color3.fromRGB(255, 90, 90), BackgroundTransparency = 0.4, BorderSizePixel = 0,
		Visible = false, ZIndex = 5,
	}, Gui)
	local leadDot = new("Frame", {
		Name = "ForgeLead", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(12, 12),
		BackgroundColor3 = Color3.fromRGB(255, 60, 60), BorderSizePixel = 0, Visible = false, ZIndex = 6,
	}, Gui)
	corner(leadDot, 6)
	stroke(leadDot, Color3.new(1, 1, 1), 0.1, 1.5)

	track(RunService.RenderStepped:Connect(function()
		local show = false
		local m = Murderer
		local cam = Workspace.CurrentCamera
		if X.Lead and m and cam and holdingGun() then
			local hrp = aliveRoot(m)
			if hrp then
				local v = getVel(m)
				local dist = (hrp.Position - cam.CFrame.Position).Magnitude
				local t = X.LeadTime + dist / 300 -- base lead + rough bullet flight time
				local leadPos = hrp.Position + Vector3.new(v.X, 0, v.Z) * t
				local a, onA = cam:WorldToViewportPoint(hrp.Position)
				local b, onB = cam:WorldToViewportPoint(leadPos)
				if onB and b.Z > 0 then
					show = true
					leadDot.Position = UDim2.fromOffset(b.X, b.Y)
					if onA then
						local d = Vector2.new(b.X - a.X, b.Y - a.Y)
						leadLine.Size = UDim2.fromOffset(d.Magnitude, 2)
						leadLine.Position = UDim2.fromOffset(a.X + d.X / 2, a.Y + d.Y / 2)
						leadLine.Rotation = math.deg(math.atan2(d.Y, d.X))
						leadLine.Visible = d.Magnitude > 4
					else
						leadLine.Visible = false
					end
				end
			end
		end
		leadDot.Visible = show
		if not show then leadLine.Visible = false end
	end))

	------------------------------------------------------------------
	-- 6 + 7) KNIFE TRAJECTORY PREDICTOR + AUTO-DODGE
	-- Detection is heuristic: any moving part/model with "knife" in its name that is not held by a player.
	------------------------------------------------------------------
	local knives = {}
	local STEP = 0.04
	local HIT_RADIUS = 3.0
	local OFFS = { 0, 1.6, -1.6 }
	local pool, marker = {}, nil
	local dodgeUntil = 0
	local knifeSpeedEst, knifeGravEst = nil, nil -- learned from your own thrown knives

	local function heldByPlayer(part)
		local tool = part:FindFirstAncestorOfClass("Tool")
		if tool then
			local par = tool.Parent
			if par and (par:IsA("Backpack") or par:FindFirstChildOfClass("Humanoid")) then return true end
		end
		local m = part:FindFirstAncestorOfClass("Model")
		if m and m:FindFirstChildOfClass("Humanoid") then return true end
		if part:FindFirstAncestorOfClass("Backpack") then return true end
		return false
	end

	local function registerKnife(inst, kind)
		if not inst.Parent then return end
		local part = inst:IsA("BasePart") and inst
			or (inst:IsA("Model") and (inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart", true)))
		if not part or knives[part] or heldByPlayer(part) then return end
		local nearest, nd = nil, math.huge
		for _, p in ipairs(Players:GetPlayers()) do
			local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if r then
				local d = (r.Position - part.Position).Magnitude
				if d < nd then nd, nearest = d, p end
			end
		end
		knives[part] = {
			inst = inst, part = part, kind = kind or "knife", pos = part.Position, vel = Vector3.zero, accY = 0,
			born = os.clock(), thrower = nearest, mine = (nearest == LP),
			hasPrev = false, confirmed = false, warned = false, slowSince = nil,
		}
	end

	local function projectileKind(name)
		name = string.lower(name)
		if string.find(name, "knife", 1, true) then return "knife" end
		if string.find(name, "bullet", 1, true) then return "bullet" end
		return nil
	end

	track(Workspace.DescendantAdded:Connect(function(d)
		if d:IsA("BasePart") or d:IsA("Model") then
			local kind = projectileKind(d.Name)
			if kind then task.defer(registerKnife, d, kind) end
		end
	end))

	local function ensurePool()
		if #pool > 0 then return end
		for i = 1, 40 do
			local p = Instance.new("Part")
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
			p.Material = Enum.Material.Neon
			p.Size = Vector3.new(0.2, 0.2, 1)
			p.Transparency = 1
			p.Parent = Draw
			pool[i] = p
		end
		marker = Instance.new("Part")
		marker.Shape = Enum.PartType.Ball
		marker.Size = Vector3.new(1.6, 1.6, 1.6)
		marker.Anchored, marker.CanCollide, marker.CanQuery, marker.CanTouch, marker.CastShadow = true, false, false, false, false
		marker.Material = Enum.Material.Neon
		marker.Transparency = 1
		marker.Parent = Draw
	end

	local function hidePath()
		for _, p in ipairs(pool) do p.Transparency = 1 end
		if marker then marker.Transparency = 1 end
	end

	local function drawPath(points, hit, danger)
		ensurePool()
		local col = danger and Color3.fromRGB(255, 50, 50) or THEME.Accent
		local n = #points
		for i = 1, #pool do
			local seg = pool[i]
			if i < n then
				local a, b = points[i], points[i + 1]
				local len = (b - a).Magnitude
				if len > 0.01 then
					seg.Size = Vector3.new(0.2, 0.2, len)
					seg.CFrame = CFrame.lookAt(a, b) * CFrame.new(0, 0, -len / 2)
					seg.Color = col
					seg.Transparency = 0.1 + 0.6 * (i / n)
				else
					seg.Transparency = 1
				end
			else
				seg.Transparency = 1
			end
		end
		if hit then
			marker.Position = hit
			marker.Color = col
			marker.Transparency = 0.2
		else
			marker.Transparency = 1
		end
	end

	local function simulate(k)
		local filter = { k.inst }
		if k.thrower and k.thrower.Character then filter[#filter + 1] = k.thrower.Character end
		setFilter(table.unpack(filter))
		local g = (k.accY < -Workspace.Gravity * 0.5) and k.accY or 0 -- only arc if it really is falling
		local pts, p, v, hit = { k.pos }, k.pos, k.vel, nil
		for _ = 1, 39 do
			local np = p + v * STEP + Vector3.new(0, 0.5 * g * STEP * STEP, 0)
			local res = Workspace:Raycast(p, np - p, rayP)
			if res then
				pts[#pts + 1] = res.Position
				hit = res.Position
				break
			end
			pts[#pts + 1] = np
			v = v + Vector3.new(0, g * STEP, 0)
			p = np
		end
		return pts, hit
	end

	local function threatOf(points)
		local hrp = myRoot()
		if not hrp then return math.huge, nil end
		local c = hrp.Position
		local best, bestT = math.huge, nil
		for i = 1, #points - 1 do
			local a, b = points[i], points[i + 1]
			local ab = b - a
			local len2 = ab:Dot(ab)
			for _, off in ipairs(OFFS) do
				local pt = c + Vector3.new(0, off, 0)
				local t = len2 > 0 and math.clamp((pt - a):Dot(ab) / len2, 0, 1) or 0
				local d = (a + ab * t - pt).Magnitude
				if d < best then best, bestT = d, (i - 1 + t) * STEP end
			end
		end
		return best, bestT
	end

	local function chime()
		if not X.Chime then return end
		local s = Instance.new("Sound")
		s.SoundId = "rbxasset://sounds/electronicpingshort.wav"
		s.Volume = 1.2
		s.Parent = Gui
		s:Play()
		Debris:AddItem(s, 2)
	end

	local function dash(move, jump)
		local hum = myHum()
		if not hum or hum.Health <= 0 then return end
		task.spawn(function()
			if jump then pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end) end
			if move then
				local t0 = os.clock()
				while os.clock() - t0 < 0.22 do
					local r = myRoot()
					if not r then break end
					r.AssemblyLinearVelocity = Vector3.new(move.X * 46, r.AssemblyLinearVelocity.Y, move.Z * 46)
					RunService.Heartbeat:Wait()
				end
			end
		end)
	end

	local function pickMove(dir, mode) -- dir = incoming horizontal direction (unit vector)
		local hrp = myRoot()
		if not hrp then return nil, false end
		setFilter()
		local function clear(d) return not Workspace:Raycast(hrp.Position, d * 7, rayP) end
		local right = Vector3.new(-dir.Z, 0, dir.X)
		local move, jump = nil, false
		if mode == "Jump" then
			jump = true
		elseif mode == "Back" then
			move = dir -- away from the shooter
		else -- Smart / Sidestep
			if clear(right) then move = right
			elseif clear(-right) then move = -right
			end
			if mode == "Smart" then jump = true end
		end
		return move, jump
	end

	local function doDodge(k)
		local hrp, hum = myRoot(), myHum()
		if not hrp or not hum or hum.Health <= 0 then return end
		dodgeUntil = os.clock() + 0.9
		local dir = Vector3.new(k.vel.X, 0, k.vel.Z)
		if dir.Magnitude < 0.1 then return end
		local move, jump = pickMove(dir.Unit, X.DodgeMode)
		dash(move, jump)
		notify("Dodged incoming " .. (k.kind == "bullet" and "bullet" or "knife"), Color3.fromRGB(255, 200, 60))
	end

	-- Evade when the Sheriff is holding the gun and facing you with a clear line of sight (jinks left/right)
	local aimedUntil, aimedSide, aimAcc = 0, 1, 0
	track(RunService.Heartbeat:Connect(function(dt)
		if not X.EvadeAim then return end
		aimAcc += dt
		if aimAcc < 0.1 then return end
		aimAcc = 0
		local sh = RoleNames.Sheriff
		if not sh or sh == LP then return end
		local sc = sh.Character
		if not sc or not sc:FindFirstChild("Gun") then return end
		local shr, me, hum = aliveRoot(sh), myRoot(), myHum()
		if not shr or not me or not hum or hum.Health <= 0 then return end
		local to = me.Position - shr.Position
		local dist = to.Magnitude
		if dist > 150 or dist < 3 then return end
		local flat = Vector3.new(to.X, 0, to.Z)
		local look = shr.CFrame.LookVector
		local fl = Vector3.new(look.X, 0, look.Z)
		if flat.Magnitude < 0.1 or fl.Magnitude < 0.1 then return end
		local angle = math.deg(math.acos(math.clamp(flat.Unit:Dot(fl.Unit), -1, 1)))
		if angle > X.AimAngle then return end
		setFilter(sc)
		if Workspace:Raycast(shr.Position, to, rayP) then return end -- wall in the way
		local now = os.clock()
		if now < aimedUntil then return end
		aimedUntil = now + 0.35
		aimedSide = -aimedSide
		local right = Vector3.new(-flat.Unit.Z, 0, flat.Unit.X) * aimedSide
		setFilter()
		local move = right
		if Workspace:Raycast(me.Position, right * 7, rayP) then move = -right end
		dash(move, math.random() < 0.3)
	end))

	-- Auto-throw: leads the target (intercept maths), needs a clear line of sight, then fires the knife's throw remote
	local function intercept(origin, tpos, tvel, speed)
		local rel = tpos - origin
		local a = tvel:Dot(tvel) - speed * speed
		local b = 2 * rel:Dot(tvel)
		local c = rel:Dot(rel)
		local t
		if math.abs(a) < 1e-3 then
			if math.abs(b) > 1e-6 then t = -c / b end
		else
			local disc = b * b - 4 * a * c
			if disc >= 0 then
				local sq = math.sqrt(disc)
				local t1, t2 = (-b - sq) / (2 * a), (-b + sq) / (2 * a)
				if t1 > 0 and t2 > 0 then t = math.min(t1, t2)
				elseif t1 > 0 then t = t1
				elseif t2 > 0 then t = t2 end
			end
		end
		if not t or t <= 0 or t > 3 then t = rel.Magnitude / speed end
		return tpos + tvel * t, t
	end

	local function findThrowRemote(knife)
		for _, d in ipairs(knife:GetDescendants()) do
			if (d:IsA("RemoteEvent") or d:IsA("RemoteFunction")) and string.find(string.lower(d.Name), "throw", 1, true) then
				return d
			end
		end
		return nil
	end

	local function fireThrow(knife, origin, aim)
		local remote = findThrowRemote(knife)
		if not remote then return false end
		return (pcall(function()
			if remote:IsA("RemoteEvent") then
				remote:FireServer(CFrame.new(origin), CFrame.new(aim))
			else
				task.spawn(function() pcall(function() remote:InvokeServer(CFrame.new(origin), CFrame.new(aim)) end) end)
			end
		end))
	end

	local function handPos()
		local c = LP.Character
		local h = c and (c:FindFirstChild("RightHand") or c:FindFirstChild("Right Arm") or c:FindFirstChild("HumanoidRootPart"))
		return h and h.Position
	end

	local nextThrow, throwAcc, lastThrowWarn = 0, 0, 0
	local leadGain, pending = 1, nil

	track(RunService.Heartbeat:Connect(function(dt)
		if not X.AutoThrow then return end
		throwAcc += dt
		if throwAcc < 0.05 then return end
		throwAcc = 0
		local now = os.clock()
		if now < nextThrow then return end
		local char = LP.Character
		local knife = char and char:FindFirstChild("Knife")
		local me, hum = myRoot(), myHum()
		if not knife or not me or not hum or hum.Health <= 0 then return end
		for _, k in pairs(knives) do
			if k.mine and k.confirmed then return end -- my last knife is still in the air
		end

		local origin = handPos()
		if not origin then return end
		local speed = math.clamp(knifeSpeedEst or X.KnifeSpeed, 30, 400)
		local ping = getPing() * X.PingComp

		local best, bestD, bestAim, bestT, bestV
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LP then
				local hrp = aliveRoot(plr)
				if hrp then
					local d = (hrp.Position - origin).Magnitude
					if d <= X.ThrowRange and (not bestD or d < bestD) then
						local th = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
						local airborne = th and th.FloorMaterial == Enum.Material.Air
						local v, stable = getVel(plr)
						if not airborne and (stable or not X.ThrowStable or d < 25) then
							-- our view of the target is ~ping old, so push it forward before leading the flight time
							local tpos = hrp.Position + v * ping
							local aim, t = intercept(origin, tpos, v * leadGain, speed)
							if knifeGravEst and knifeGravEst < 0 then
								aim = aim + Vector3.new(0, 0.5 * -knifeGravEst * t * t, 0) -- compensate knife drop
							end
							if t <= 1.2 then
								setFilter(plr.Character)
								if not Workspace:Raycast(origin, aim - origin, rayP) then
									best, bestD, bestAim, bestT, bestV = plr, d, aim, t, v
								end
							end
						end
					end
				end
			end
		end
		if not best then return end -- nobody hittable right now: keep the knife

		nextThrow = now + X.ThrowCooldown
		if not findThrowRemote(knife) then
			if now - lastThrowWarn > 10 then
				lastThrowWarn = now
				notify("Couldn't find the knife's throw remote", THEME.Sub)
			end
			return
		end
		if fireThrow(knife, origin, bestAim) then
			pending = { plr = best, t0 = now, flight = bestT, dir = bestV }
			notify("Knife thrown at " .. best.DisplayName, ROLE_COLORS.Murderer)
		end
	end))

	-- Self-correcting lead: after each throw, see whether the knife passed ahead of or behind the target and adjust
	track(RunService.Heartbeat:Connect(function()
		local pt = pending
		if not pt then return end
		local now = os.clock()
		local troot = aliveRoot(pt.plr)
		local kp
		for _, k in pairs(knives) do
			if k.mine and k.confirmed and k.kind == "knife" then kp = k.pos break end
		end
		if kp and troot then
			local err = Vector3.new(kp.X - troot.Position.X, 0, kp.Z - troot.Position.Z)
			local d = err.Magnitude
			if not pt.minD or d < pt.minD then
				pt.minD = d
				pt.minE = pt.dir.Magnitude > 0.1 and err:Dot(pt.dir.Unit) or 0
			end
		end
		if (not kp and now - pt.t0 > 0.15) or now - pt.t0 > pt.flight + 0.6 then
			pending = nil
			if pt.minD and pt.minD < 14 and pt.dir.Magnitude > 4 then
				local D = pt.dir.Magnitude * pt.flight
				local ratio = math.clamp(pt.minE / math.max(D, 1), -0.5, 0.5)
				leadGain = math.clamp(leadGain * (1 - ratio * 0.5), 0.5, 1.6) -- knife ahead of target => lead less
			end
		end
	end))

	------------------------------------------------------------------
	-- 5) SERVER TIME ELAPSED TRACKER (round HUD)
	--    * ROUND  : time since the current round started (first frame a Murderer exists)
	--    * LEFT   : the game's own countdown, read from its Timer label when one can be found
	--    * SERVER : how long this server has been running (workspace.DistributedGameTime)
	--    Colours shift amber / red as the round clock runs low, with an optional toast.
	------------------------------------------------------------------
	local RT = { roundStart = nil, lastM = nil, missing = 0, acc = 0, warned = false, urgent = false, last = nil }

	local function fmtClock(sec)
		sec = math.max(0, math.floor(sec + 0.5))
		local h, m, s = math.floor(sec / 3600), math.floor(sec / 60) % 60, sec % 60
		if h > 0 then return string.format("%d:%02d:%02d", h, m, s) end
		return string.format("%d:%02d", m, s)
	end

	-- Best effort: MM2 shows its countdown in a TextLabel named "Timer" under PlayerGui.MainGUI.
	-- Returns remaining seconds or nil. Cached so we don't search the whole GUI every tick.
	local timerLabel, nextTimerScan = nil, 0
	local function readGameTimer()
		if not (timerLabel and timerLabel.Parent) then
			timerLabel = nil
			if os.clock() < nextTimerScan then return nil end
			nextTimerScan = os.clock() + 2
			pcall(function()
				local pg = LP:FindFirstChildOfClass("PlayerGui")
				local main = pg and pg:FindFirstChild("MainGUI")
				local t = main and main:FindFirstChild("Timer", true)
				if t and t:IsA("TextLabel") then timerLabel = t end
			end)
			if not timerLabel then return nil end
		end
		local txt = timerLabel.Text or ""
		local m, s = txt:match("(%d+):(%d+)")
		if m then return tonumber(m) * 60 + tonumber(s) end
		local only = txt:match("^%s*(%d+)%s*$")
		return only and tonumber(only) or nil
	end

	local RTHud = new("Frame", {
		Name = "ForgeRoundTimer", Size = UDim2.fromOffset(150, 74), AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 80), BackgroundColor3 = THEME.Bg, BackgroundTransparency = 0.2,
		Visible = false, ZIndex = 10, BorderSizePixel = 0,
	}, Gui)
	corner(RTHud, 10)
	local rtStroke = stroke(RTHud, THEME.Accent, 0.35, 1.5)
	onTheme(function() rtStroke.Color = THEME.Accent end)
	new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }, RTHud)
	new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, RTHud)
	local function rtRow(order)
		return new("TextLabel", {
			LayoutOrder = order, Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, RichText = true,
			Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = THEME.Text, TextXAlignment = Enum.TextXAlignment.Left,
			Text = "", ZIndex = 11,
		}, RTHud)
	end
	local rtRound, rtLeft, rtServer = rtRow(1), rtRow(2), rtRow(3)
	makeDraggable(RTHud, RTHud)

	local function rtLine(label, value, color)
		return string.format('<font color="rgb(140,140,148)">%s</font>  <font color="rgb(%d,%d,%d)">%s</font>',
			label, math.floor(color.R * 255), math.floor(color.G * 255), math.floor(color.B * 255), value)
	end

	local function updateRoundTimer(step)
		if not X.RoundTimer then
			RTHud.Visible = false
			return
		end
		RTHud.Visible = true

		-- Round start / end detection from the role scan
		local m = RoleNames.Murderer
		if m then
			RT.missing = 0
			if m ~= RT.lastM or not RT.roundStart then
				RT.lastM, RT.roundStart = m, os.clock()
				RT.warned, RT.urgent = false, false
			end
		else
			RT.missing += step
			if RT.missing > 3 then RT.roundStart, RT.lastM = nil, nil end
		end

		local now = os.clock()
		local left = readGameTimer()
		local base = THEME.Text

		-- ROUND (elapsed)
		if RT.roundStart then
			rtRound.Text = rtLine("ROUND", fmtClock(now - RT.roundStart), base)
		else
			rtRound.Text = rtLine("ROUND", "waiting", THEME.Sub)
		end

		-- LEFT (game countdown) with warning colours
		if left then
			local col = base
			if left <= 10 then col = Color3.fromRGB(255, 70, 70)
			elseif left <= X.TimerWarn then col = Color3.fromRGB(255, 190, 60) end
			rtLeft.Text = rtLine("LEFT ", fmtClock(left), col)
			rtStroke.Color = (col == base) and THEME.Accent or col

			if X.TimerAlert and RT.roundStart then
				if left <= 10 and not RT.urgent then
					RT.urgent, RT.warned = true, true
					notify("Round ends in " .. math.floor(left) .. "s - expect a rush", Color3.fromRGB(255, 70, 70))
				elseif left <= X.TimerWarn and left > 10 and not RT.warned then
					RT.warned = true
					notify("Round ends in " .. math.floor(left) .. "s", Color3.fromRGB(255, 190, 60))
				end
			end
			if left > X.TimerWarn then RT.warned, RT.urgent = false, false end -- new countdown (next round)
		else
			rtLeft.Text = rtLine("LEFT ", "n/a", THEME.Sub)
			rtStroke.Color = THEME.Accent
		end

		-- SERVER uptime
		rtServer.Visible = X.TimerServer
		RTHud.Size = UDim2.fromOffset(150, X.TimerServer and 74 or 56)
		if X.TimerServer then
			rtServer.Text = rtLine("SERVER", fmtClock(workspace.DistributedGameTime), base)
		end
	end

	track(RunService.Heartbeat:Connect(function(dt)
		RT.acc += dt
		if RT.acc < 0.2 then return end
		local step = RT.acc
		RT.acc = 0
		local ok, err = pcall(updateRoundTimer, step)
		if not ok and err ~= RT.last then
			RT.last = err
			warn("[Forge MM2] round timer error:", err)
		end
	end))

	------------------------------------------------------------------
	-- Round Timer (from YARHM Hub): reads the game's own RoundTimerPart "Time" attribute
	------------------------------------------------------------------
	local function secondsToMinutes(seconds)
		if type(seconds) ~= "number" or seconds < 0 then return "" end
		return string.format("%dm %ds", math.floor(seconds / 60), math.floor(seconds % 60))
	end
	local GClock = new("TextLabel", {
		Name = "ForgeGameClock", BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(255, 255, 255),
		TextScaled = true, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.15),
		Size = UDim2.fromOffset(200, 35), Font = Enum.Font.Montserrat, Text = "", Visible = false, ZIndex = 10,
	}, Gui)
	new("UIStroke", { Thickness = 1.5, Color = Color3.new(0, 0, 0), Transparency = 0.3 }, GClock)
	local gcAcc = 0
	track(RunService.Heartbeat:Connect(function(dt)
		if not X.GameClock then
			GClock.Visible = false
			return
		end
		gcAcc += dt
		if gcAcc < 0.5 and GClock.Visible then return end
		gcAcc = 0
		local part = workspace:FindFirstChild("RoundTimerPart")
		local t = part and part:GetAttribute("Time")
		GClock.Text = secondsToMinutes(t)
		GClock.Visible = GClock.Text ~= ""
	end))

	------------------------------------------------------------------
	-- UI: Extras tab
	------------------------------------------------------------------
	local extraPage = makePage("Extras", 10)

	addSection(extraPage, "Server time elapsed tracker")
	addToggle(extraPage, "Round Timer (Game Clock)", X.GameClock, function(v) X.GameClock = v end, "Extras.GameClock")
	addToggle(extraPage, "Show Round Timer HUD", X.RoundTimer, function(v) X.RoundTimer = v end, "Extras.RoundTimer")
	addToggle(extraPage, "Show Server Uptime", X.TimerServer, function(v) X.TimerServer = v end, "Extras.TimerServer")
	addToggle(extraPage, "Low-Time Alerts", X.TimerAlert, function(v) X.TimerAlert = v end, "Extras.TimerAlert")
	addSlider(extraPage, "Warn When Time Left (sec)", 10, 90, X.TimerWarn, 5, function(v) X.TimerWarn = v end, "Extras.TimerWarn")
	addInfo(extraPage, "Draggable HUD: ROUND = time since the round started, LEFT = the game's own countdown (turns amber then red as it runs out; shows n/a if the game's timer label can't be found), SERVER = how long this server has been up. A toast fires at your warn time and again at 10s, when players tend to rush.")

	addSection(extraPage, "X-Ray vision")
	addToggle(extraPage, "X-Ray Walls", X.XRay, function(v) X.XRay = v end, "Extras.XRay")
	addSlider(extraPage, "Wall Transparency", 0.3, 0.95, X.XRayAlpha, 0.05, function(v) X.XRayAlpha = v end, "Extras.XRayAlpha")
	addInfo(extraPage, "Makes big map parts see-through (client-side only) so players and coins show through walls without ESP outlines. Turning it off restores everything.")

	addSection(extraPage, "Map teleports")
	addButton(extraPage, "TP: Highest Ground", function() runTeleport("high") end)
	addButton(extraPage, "TP: Hideout (enclosed nook, far from Murderer)", function() runTeleport("hide") end)
	addButton(extraPage, "TP: Farthest From Murderer", function() runTeleport("far") end)
	addButton(extraPage, "TP: Random Spawn", function() runTeleport("spawn") end)
	addButton(extraPage, "TP: Back To Previous Spot", function()
		local hrp = myRoot()
		if hrp and prevCF then
			local here = hrp.CFrame
			hrp.CFrame = prevCF
			prevCF = here
		else
			notify("No previous spot", THEME.Sub)
		end
	end)
	addCycle(extraPage, "Saved Spot Slot", { "1", "2", "3" }, "1", function(v) slotSel = tonumber(v) or 1 end)
	addButton(extraPage, "Save My Position As Spot (this map)", function()
		local hrp = myRoot()
		if not hrp then return end
		slots[slotKey()] = hrp.Position
		notify("Saved spot " .. slotSel, THEME.Accent)
	end)
	addButton(extraPage, "TP To Saved Spot (this map)", function()
		local p = slots[slotKey()]
		if p then teleportTo(p, "saved spot " .. slotSel) else notify("Nothing saved in this slot", THEME.Sub) end
	end)
	addInfo(extraPage, "Spots are found by scanning the loaded map, so they work on every map. I don't have verified hand-picked coordinates for each MM2 map, so save your own favourites with the slots above (remembered per map until you rejoin).")

	addSection(extraPage, "Death replay camera")
	addToggle(extraPage, "Replay Camera On Death", X.DeathCam, function(v)
		X.DeathCam = v
		if not v then rec = {} end
	end, "Extras.DeathCam")
	addButton(extraPage, "Replay Last 5s Now", function() startReplay() end)
	addInfo(extraPage, "Records everyone's movement while enabled. When you die it plays the last 5 seconds from a top-down orbit (white = you, red = Murderer). Tap the banner to skip.")

	addSection(extraPage, "Tactical intel")
	addToggle(extraPage, "Murderer Playstyle Profiler", X.Profiler, function(v) X.Profiler = v end, "Extras.Profiler")
	addInfo(extraPage, "After ~10s of data it labels the Murderer (Camper / Knife Thrower / Aggressive Rusher / Roamer) and posts it to your local chat.")
	addToggle(extraPage, "Sheriff Lead Indicator", X.Lead, function(v) X.Lead = v end, "Extras.Lead")
	addSlider(extraPage, "Lead Time (sec)", 0.05, 0.6, X.LeadTime, 0.05, function(v) X.LeadTime = v end, "Extras.LeadTime")
	addInfo(extraPage, "While holding the Gun, draws a dot where the Murderer will be based on their current velocity. Aim at the dot.")

	addSection(extraPage, "Knife defence")
	addToggle(extraPage, "Knife Trajectory + Warning", X.KnifePath, function(v) X.KnifePath = v end, "Extras.KnifePath")
	addToggle(extraPage, "Warning Chime", X.Chime, function(v) X.Chime = v end, "Extras.Chime")
	addToggle(extraPage, "Auto-Dodge Knives", X.AutoDodge, function(v) X.AutoDodge = v end, "Extras.AutoDodge")
	addCycle(extraPage, "Dodge Style", { "Smart", "Sidestep", "Jump", "Back" }, X.DodgeMode, function(v) X.DodgeMode = v end, "Extras.DodgeMode")
	addSlider(extraPage, "Dodge Window (sec)", 0.15, 0.8, X.DodgeWindow, 0.05, function(v) X.DodgeWindow = v end, "Extras.DodgeWindow")
	addInfo(extraPage, "Spots thrown knives by name + speed, draws their predicted path (red = heading at you) and dodges when the path crosses your body. Detection is heuristic and may need tuning if MM2 changes how knives are thrown.")

	addToggle(extraPage, "Auto-Dodge Bullets", X.DodgeBullets, function(v) X.DodgeBullets = v end, "Extras.DodgeBullets")
	addToggle(extraPage, "Evade When Sheriff Aims At You", X.EvadeAim, function(v) X.EvadeAim = v end, "Extras.EvadeAim")
	addSlider(extraPage, "Aim Detection Angle (deg)", 3, 20, X.AimAngle, 1, function(v) X.AimAngle = v end, "Extras.AimAngle")
	addInfo(extraPage, "Bullets are caught the same way as knives (moving parts named 'bullet'). If the gun is instant-hit there is nothing to see in flight, so 'Evade When Sheriff Aims At You' jinks left/right while the Sheriff faces you with a clear line of sight. Both are heuristics.")

	addSection(extraPage, "Auto knife throw (Murderer)")
	addToggle(extraPage, "Auto-Throw Knife (predicted aim)", X.AutoThrow, function(v) X.AutoThrow = v end, "Extras.AutoThrow")
	addSlider(extraPage, "Throw Range (studs)", 20, 200, X.ThrowRange, 5, function(v) X.ThrowRange = v end, "Extras.ThrowRange")
	addSlider(extraPage, "Throw Cooldown (sec)", 0.5, 5, X.ThrowCooldown, 0.1, function(v) X.ThrowCooldown = v end, "Extras.ThrowCooldown")
	addSlider(extraPage, "Knife Speed Fallback", 40, 250, X.KnifeSpeed, 5, function(v) X.KnifeSpeed = v end, "Extras.KnifeSpeed")
	addToggle(extraPage, "Only Throw At Steady Targets", X.ThrowStable, function(v) X.ThrowStable = v end, "Extras.ThrowStable")
	addSlider(extraPage, "Latency Compensation", 0, 2, X.PingComp, 0.1, function(v) X.PingComp = v end, "Extras.PingComp")
	addInfo(extraPage, "Hold the Knife. Throws only when a target is in range, on the ground, in a clear line of sight and moving steadily (close targets always count). Aim = their real position (latency-corrected) led by the knife's flight time, plus drop compensation. It also learns from each throw whether it passed ahead of or behind the target and corrects its lead automatically. Raise 'Latency Compensation' if it keeps missing behind targets, lower it if it leads too far.")
end, function(e) warn("[Forge MM2] Extras error: " .. tostring(e)) end)


-- Misc
local menuOpen = false
local function setMenu(open)
	if Hop.embedded then open = false end
	menuOpen = open
	if open then
		Main.Visible = true
		tween(Main, 0.3, { GroupTransparency = 0 })
		tween(MainScale, 0.3, { Scale = baseScale }, Enum.EasingStyle.Back)
	else
		tween(Main, 0.2, { GroupTransparency = 1 })
		tween(MainScale, 0.2, { Scale = baseScale * 0.92 })
		task.delay(0.22, function()
			if not menuOpen then Main.Visible = false end
		end)
	end
end

addSection(miscPage, "Customization")
FN.addSwatches(miscPage)
addSection(miscPage, "Panic / killswitch")
addCycle(miscPage, "Panic Key", { "End", "Delete", "Insert", "RightControl" }, "End", function(v) PanicKey = Enum.KeyCode[v] end)
addButton(miscPage, "PANIC (restore + destroy GUI)", unload)
addInfo(miscPage, "Panic reverts every change, stops all loops and removes the GUI. It does not make you undetectable.")
addSection(miscPage, "Interface")
addButton(miscPage, "Hide Menu", function() setMenu(false) end)
addButton(miscPage, "Unload Forge MM2", unload)

selectTab("ESP")
CloseBtn.Activated:Connect(function() setMenu(false) end)

-- Floating logo button (draggable, toggles the menu)
local Mini = logoImage("ImageButton", {
	Name = "ForgeToggle", AutoButtonColor = false, Size = UDim2.fromOffset(46, 46),
	Position = UDim2.new(0, 14, 0.5, -23), BackgroundColor3 = THEME.Bg, BackgroundTransparency = 0.15,
	Visible = false, ZIndex = 10,
}, Gui)
corner(Mini, 23)
themed(stroke(Mini, THEME.Accent, 0.35, 2), "Color", "Accent")
local miniState = makeDraggable(Mini, Mini)
Mini.Activated:Connect(function()
	if not miniState.Moved then setMenu(not menuOpen) end
end)

do -- Quick Hop button (scoped: the main chunk is close to Lua's 200-local limit)
-- Auto-height note label (addInfo has a fixed height and clips long text)
function Hop.note(page, text)
	return new("TextLabel", {
		Text = text, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = THEME.Sub, TextWrapped = true,
		BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
	}, page)
end
--// Quick Hop button (floating, draggable, always one tap away) ------------------------------------------------
local HopBtn = new("TextButton", {
	Name = "ForgeHopButton", Text = "HOP", Font = Enum.Font.GothamBlack, TextSize = 13, TextColor3 = THEME.Accent,
	AutoButtonColor = false, Size = UDim2.fromOffset(46, 46), Position = UDim2.new(0, 14, 0.5, 34),
	BackgroundColor3 = THEME.Bg, BackgroundTransparency = 0.15, Visible = false, ZIndex = 10,
}, Gui)
corner(HopBtn, 23)
themed(HopBtn, "TextColor3", "Accent")
themed(stroke(HopBtn, THEME.Accent, 0.35, 2), "Color", "Accent")
local hopBtnState = makeDraggable(HopBtn, HopBtn)
Hop.setText = function(text) HopBtn.Text = text end
local function syncHopBtn() HopBtn.Visible = Mini.Visible and Config.UI.HopButton end
track(Mini:GetPropertyChangedSignal("Visible"):Connect(syncHopBtn))
HopBtn.Activated:Connect(function()
	if not hopBtnState.Moved then hopServer() end
end)
syncHopBtn()

addSection(miscPage, "Quick access")
addToggle(miscPage, "Quick Hop Button", Config.UI.HopButton, function(v)
	Config.UI.HopButton = v
	syncHopBtn()
end, "UI.HopButton")
Hop.note(miscPage, "HOP (under the logo, draggable) jumps to the lowest-ping server with room.")
Hop.note(miscPage, "Chat commands (also /forge or /fg): every toggle, slider, dropdown and button has one. Type /e <setting name> [on|off|value], e.g. /e walk speed 50 or /e noclip off; names ignore case, spaces and dashes, and a unique start is enough. /e cmds lists tabs, /e cmds <tab> lists that tab's settings, /e tab <name> opens a tab. Shortcuts: hide, show, menu, reset (everything off, menu kept), esp, aim, silent, noclip, fb, dodge, hop, rejoin, panic, help.")
end -- Quick Hop button

do -- Chat commands
local C = {} -- all chat-command state lives in this one table (keeps the file under Lua's 200-local limit)
--// Chat commands ------------------------------------------------------------------------------------------------
-- Works as "/e <cmd>", "/forge <cmd>" or "/fg <cmd>". Everything is local - nothing is sent to other players.
C.RESET_PATHS = {
	"ESP.Murderer", "ESP.Sheriff", "ESP.Innocent", "ESP.Gun", "ESP.Tracers", "Aim.Enabled", "Silent.Enabled", "Auto.Enabled",
	"Hitbox.Enabled", "Reach.Enabled", "Move.WalkEnabled", "Move.JumpEnabled", "Move.InfJump", "Move.Noclip",
	"Move.AutoGun", "Kill.Enabled", "World.Fullbright", "World.NoFog", "World.FPS", "AntiAim.Enabled",
	"Cosmetic.Trail", "Spectate.Enabled", "Dodge.Enabled",
}
C.ESP_PATHS = { "ESP.Murderer", "ESP.Sheriff", "ESP.Innocent", "ESP.Gun" }
C.ESP_ALIAS = {
	murderer = "ESP.Murderer", murd = "ESP.Murderer", m = "ESP.Murderer",
	sheriff = "ESP.Sheriff", sher = "ESP.Sheriff", s = "ESP.Sheriff",
	innocent = "ESP.Innocent", innos = "ESP.Innocent", inno = "ESP.Innocent",
	gun = "ESP.Gun", g = "ESP.Gun", tracers = "ESP.Tracers", tracer = "ESP.Tracers", t = "ESP.Tracers",
}

function C.say(text) chatSay("[Forge] " .. text, THEME.White) end

-- Sets a config value, refreshes its menu switch and runs the same side effects the menu toggle would
function C.setFeature(path, v)
	FN.setPath(Config, path, v)
	local setter = ControlRegistry[path]
	if setter then pcall(setter, v) end
	if path == "Move.Noclip" then
		if not v then pcall(restoreNoclip) end
	elseif path == "World.FPS" then
		pcall(setFPS, v)
	elseif path:sub(1, 6) == "World." then
		pcall(applyWorld)
	end
end

function C.toggleFeature(path, label)
	local v = not getPath(Config, path)
	C.setFeature(path, v)
	C.say(label .. (v and ": ON" or ": OFF"))
end

function C.resetAll()
	for _, path in ipairs(C.RESET_PATHS) do C.setFeature(path, false) end
	pcall(updateMovement)
	pcall(restoreNoclip)
	pcall(updateReach)
	pcall(updateAntiAim)
	pcall(updateSpectate)
	for plr in pairs(HB) do pcall(restoreHitbox, plr) end
	for handle, trail in pairs(TrailStore) do pcall(function() trail:Destroy() end) TrailStore[handle] = nil end
	pcall(removeGunESP)
	pcall(applyWorld)
	pcall(setFPS, false)
	C.say("all features reset (menu kept)")
end

C.CHAT_HELP = "any setting by name: /e <name> [on|off|value] (e.g. /e walk speed 50) | /e cmds [tab] lists them | /e tab <name> | hide show menu reset esp aim silent noclip fb dodge hop rejoin panic"

C.ChatCommands = {
	hide   = function() Gui.Enabled = not Gui.Enabled; C.say(Gui.Enabled and "UI shown" or "UI hidden (type the same command to bring it back)") end,
	show   = function() Gui.Enabled = true; C.say("UI shown") end,
	menu   = function() Gui.Enabled = true; setMenu(not menuOpen) end,
	reset  = function() C.resetAll() end,
	esp    = function(arg)
		if arg ~= "" then
			local path = C.ESP_ALIAS[arg]
			if path then C.toggleFeature(path, "ESP " .. arg) else C.say("esp options: murd, sheriff, gun, tracers") end
			return
		end
		local anyOn = false
		for _, p in ipairs(C.ESP_PATHS) do if getPath(Config, p) then anyOn = true end end
		for _, p in ipairs(C.ESP_PATHS) do C.setFeature(p, not anyOn) end
		C.say("ESP: " .. (anyOn and "OFF" or "ON"))
	end,
	aim    = function() C.toggleFeature("Aim.Enabled", "Aimlock") end,
	silent = function() C.toggleFeature("Silent.Enabled", "Silent aim") end,
	noclip = function() C.toggleFeature("Move.Noclip", "Noclip") end,
	fb     = function() C.toggleFeature("World.Fullbright", "Fullbright") end,
	dodge  = function() C.toggleFeature("Dodge.Enabled", "Auto dodge") end,
	tab    = function(arg)
		local want = (arg:lower():gsub("[^%w]", ""))
		if want == "" then C.say("usage: /e tab <name>  (see /e cmds)") return end
		for name in pairs(pages) do
			if (name:lower():gsub("[^%w]", "")):sub(1, #want) == want then
				Gui.Enabled = true
				setMenu(true)
				selectTab(name)
				C.say("opened " .. name)
				return
			end
		end
		C.say("no such tab")
	end,
	cmds   = function(arg)
		local want = (arg:lower():gsub("[^%w]", ""))
		task.spawn(function()
			if want == "" then
				local seen, names = {}, {}
				for _, e in ipairs(Hop.cmds) do
					if not seen[e.page] then seen[e.page] = true; names[#names + 1] = e.page end
				end
				C.say("tabs: " .. table.concat(names, ", "))
				C.say("/e cmds <tab> lists a tab's settings. Use any setting by name: /e <name> [on|off|value]. Example: /e walk speed 50")
				return
			end
			local list = {}
			for _, e in ipairs(Hop.cmds) do
				if (e.page:lower():gsub("[^%w]", "")):sub(1, #want) == want then
					list[#list + 1] = (e.label:lower():gsub("[^%w]+", "-"):gsub("^%-+", ""):gsub("%-+$", ""))
				end
			end
			if #list == 0 then C.say("no such tab") return end
			local line = ""
			for _, name in ipairs(list) do
				if #line + #name > 170 then
					C.say(line)
					line = ""
					task.wait(0.4)
				end
				line = line .. (line == "" and "" or ", ") .. name
			end
			if line ~= "" then C.say(line) end
		end)
	end,
	hop    = function() hopServer() end,
	rejoin = function() C.say("rejoining..."); rejoinServer() end,
	panic  = function() unload() end,
	help   = function() C.say(C.CHAT_HELP) end,
}

C.lastText, C.lastAt = nil, 0

-- Finds a UI control from the typed words. Longest word-run wins; exact name beats prefix. Names ignore case/spaces/dashes.
function C.findControl(tokens, rawTokens, exactOnly, minN)
	local ambiguous
	for n = #tokens, minN, -1 do
		local typed = (table.concat(tokens, "", 1, n):gsub("[^%w]", ""))
		if typed ~= "" then
			local hit, partial = nil, {}
			for _, e in ipairs(Hop.cmds) do
				if e.key == typed then
					hit = hit or e
				elseif not exactOnly and #typed >= 3 and e.key:sub(1, #typed) == typed then
					partial[#partial + 1] = e
				end
			end
			local found = hit or (#partial == 1 and partial[1]) or nil
			if found then
				return found, table.concat(tokens, " ", n + 1), table.concat(rawTokens, " ", n + 1)
			end
			if #partial > 1 and not ambiguous then
				ambiguous = {}
				for i = 1, math.min(5, #partial) do ambiguous[i] = partial[i].label end
			end
		end
	end
	return nil, nil, nil, ambiguous
end

-- returns true when the text was one of our commands
function C.runChatCommand(raw)
	if type(raw) ~= "string" then return false end
	local clean = (raw:gsub("^%s+", ""))
	local text = clean:lower()
	local rest = text:match("^/e%s+(.-)%s*$") or text:match("^/forge%s*(.-)%s*$") or text:match("^/fg%s*(.-)%s*$")
	if not rest then return false end
	local rawRest = clean:match("^/[eE]%s+(.-)%s*$") or clean:match("^/[fF][oO][rR][gG][eE]%s*(.-)%s*$") or clean:match("^/[fF][gG]%s*(.-)%s*$") or ""
	local tokens, rawTokens = {}, {}
	for w in rest:gmatch("%S+") do tokens[#tokens + 1] = w end
	for w in rawRest:gmatch("%S+") do rawTokens[#rawTokens + 1] = w end
	local cmd = tokens[1] or "help"
	local arg = table.concat(tokens, " ", 2)
	local isForge = text:match("^/forge") or text:match("^/fg")

	local handler
	if #tokens >= 2 then -- multi-word setting names ("walk speed 50") beat the one-word shortcuts
		local e, a, ra = C.findControl(tokens, rawTokens, true, 2)
		if e then handler = function() return e.run(a, ra) end end
	end
	if not handler and C.ChatCommands[cmd] then
		local fn = C.ChatCommands[cmd]
		handler = function() return fn(arg) end
	end
	if not handler then
		local e, a, ra, amb = C.findControl(tokens, rawTokens, false, 1)
		if e then
			handler = function() return e.run(a, ra) end
		elseif amb then
			C.say("did you mean: " .. table.concat(amb, " | ") .. " ?")
			return true
		end
	end
	if not handler then
		if isForge then C.say("unknown command - try /e cmds") end
		return false
	end

	-- the same message can arrive through more than one chat hook; only run it once
	if text == C.lastText and os.clock() - C.lastAt < 0.5 then return true end
	C.lastText, C.lastAt = text, os.clock()
	local ok, res = pcall(handler)
	if not ok then
		warn("[Forge MM2] chat command error:", res)
	elseif type(res) == "string" and res ~= "" then
		C.say(res)
	end
	return true
end

-- Legacy chat (and some TextChatService setups) report your own messages through Player.Chatted
track(LP.Chatted:Connect(function(msg) C.runChatCommand(msg) end))
pcall(function() -- newer TextChatService event for messages you send (skipped if the engine doesn't have it)
	track(TextChatService.SendingMessage:Connect(function(m) C.runChatCommand(m.Text) end))
end)

-- TextChatService: register real slash commands. "/e" is Roblox's emote command, so while Forge is loaded we take
-- it over, run our commands, and forward anything else to Humanoid:PlayEmote so emotes keep working.
pcall(function()
	if TextChatService.ChatVersion ~= Enum.ChatVersion.TextChatService then return end
	local function register(name, primary, secondary, onUnhandled)
		local cmd = Instance.new("TextChatCommand")
		cmd.Name, cmd.PrimaryAlias, cmd.SecondaryAlias = name, primary, secondary or ""
		cmd.Triggered:Connect(function(_, text)
			if not C.runChatCommand(text) and onUnhandled then onUnhandled(text) end
		end)
		cmd.Parent = TextChatService
		track({ Disconnect = function() cmd:Destroy() end })
	end
	register("ForgeCommand", "/forge", "/fg")

	local builtin = TextChatService:FindFirstChild("RBXEmoteCommand")
	if builtin and builtin:IsA("TextChatCommand") then
		local wasEnabled = builtin.Enabled
		builtin.Enabled = false
		track({ Disconnect = function() builtin.Enabled = wasEnabled end })
		register("ForgeEmoteBridge", "/e", "/emote", function(text)
			local emote = text:match("^/%a+%s+(.-)%s*$")
			local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
			if emote and hum then pcall(function() hum:PlayEmote(emote) end) end
		end)
	end
end)
end -- Quick Hop / chat commands

do -- Visuals: post-processing, shadows, skyboxes (one table + one page local keeps us under the local limit)
local V = { fx = nil, ov = nil, stash = {}, captured = false, sig = "" }
local rgb = Color3.fromRGB
local pg = makePage("Visuals", 10)

V.PRESET_NAMES = { "Off", "Cinematic", "Retro VHS", "Neon", "Noir" }
V.PRESETS = {
	["Cinematic"] = { Bloom = 1.6, Contrast = 0.25, Saturation = 0.15, Blur = 0,   Scan = false, Aber = false, Vig = true, Tint = rgb(255, 250, 245), Rays = 0.12, Thresh = 0.85 },
	["Retro VHS"] = { Bloom = 0.6, Contrast = 0.1,  Saturation = -0.2, Blur = 1.5, Scan = true,  Aber = true,  Vig = true, Tint = rgb(255, 232, 215), Rays = 0,    Thresh = 0.9 },
	["Neon"]      = { Bloom = 2.4, Contrast = 0.35, Saturation = 0.6,  Blur = 0,   Scan = false, Aber = true,  Vig = true, Tint = rgb(255, 225, 255), Rays = 0.05, Thresh = 0.7 },
	["Noir"]      = { Bloom = 0.5, Contrast = 0.45, Saturation = -1,   Blur = 0,   Scan = false, Aber = false, Vig = true, Tint = rgb(240, 240, 245), Rays = 0,    Thresh = 0.95 },
}
V.CONTROL_PATHS = { "Visual.Enabled", "Visual.Bloom", "Visual.Contrast", "Visual.Saturation", "Visual.Blur",
	"Visual.Scanlines", "Visual.Aberration", "Visual.Vignette" }

function V.refreshControls(paths)
	for _, path in ipairs(paths) do
		local setter = ControlRegistry[path]
		if setter then pcall(setter, getPath(Config, path)) end
	end
end

--// Post-processing effects (live in Lighting, client-side only)
function V.ensureFX()
	if V.fx and V.fx.Bloom.Parent then return end
	local function mk(class, name)
		local old = Lighting:FindFirstChild(name)
		if old then old:Destroy() end
		local e = Instance.new(class)
		e.Name, e.Enabled = name, false
		e.Parent = Lighting
		return e
	end
	V.fx = {
		Bloom = mk("BloomEffect", "ForgeFX_Bloom"), CC = mk("ColorCorrectionEffect", "ForgeFX_CC"),
		Blur = mk("BlurEffect", "ForgeFX_Blur"), Rays = mk("SunRaysEffect", "ForgeFX_Rays"),
	}
end

--// Screen overlays: scanlines, vignette, edge colour fringing (no assets needed)
function V.ensureOverlay()
	if V.ov and V.ov.Gui.Parent then return V.ov end
	local sg = Instance.new("ScreenGui")
	sg.Name, sg.IgnoreGuiInset, sg.ResetOnSpawn, sg.DisplayOrder = "ForgeFX", true, false, 50
	sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	pcall(function() if syn and syn.protect_gui then syn.protect_gui(sg) end end)
	sg.Parent = Gui.Parent
	local ov = { Gui = sg }
	local function layer()
		local f = Instance.new("Frame")
		f.BackgroundTransparency, f.BorderSizePixel, f.Size, f.Visible = 1, 0, UDim2.fromScale(1, 1), false
		f.Parent = sg
		return f
	end
	ov.Scan, ov.Vig, ov.Aber = layer(), layer(), layer()

	for i = 0, 179 do
		local l = Instance.new("Frame")
		l.BackgroundColor3, l.BackgroundTransparency, l.BorderSizePixel = Color3.new(0, 0, 0), 0.8, 0
		l.Position, l.Size = UDim2.fromScale(0, i / 180), UDim2.new(1, 0, 0, 2)
		l.Parent = ov.Scan
	end
	local band = Instance.new("Frame")
	band.BackgroundColor3, band.BorderSizePixel, band.Size = Color3.new(1, 1, 1), 0, UDim2.fromScale(1, 0.08)
	local bg = Instance.new("UIGradient")
	bg.Rotation = 90
	bg.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.9), NumberSequenceKeypoint.new(1, 1) })
	bg.Parent = band
	band.Parent = ov.Scan
	ov.Band = band

	local function edge(parent, pos, size, anchor, rot, color, a)
		local f = Instance.new("Frame")
		f.BackgroundColor3, f.BorderSizePixel, f.Position, f.Size, f.AnchorPoint = color, 0, pos, size, anchor
		local g = Instance.new("UIGradient")
		g.Rotation = rot
		g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, a), NumberSequenceKeypoint.new(1, 1) })
		g.Parent = f
		f.Parent = parent
	end
	local black = Color3.new(0, 0, 0)
	edge(ov.Vig, UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.22), Vector2.new(0, 0), 90, black, 0.35)
	edge(ov.Vig, UDim2.fromScale(0, 1), UDim2.fromScale(1, 0.22), Vector2.new(0, 1), 270, black, 0.35)
	edge(ov.Vig, UDim2.fromScale(0, 0), UDim2.fromScale(0.16, 1), Vector2.new(0, 0), 0, black, 0.4)
	edge(ov.Vig, UDim2.fromScale(1, 0), UDim2.fromScale(0.16, 1), Vector2.new(1, 0), 180, black, 0.4)
	edge(ov.Aber, UDim2.fromScale(0, 0), UDim2.fromScale(0.07, 1), Vector2.new(0, 0), 0, rgb(255, 0, 90), 0.55)
	edge(ov.Aber, UDim2.fromScale(1, 0), UDim2.fromScale(0.07, 1), Vector2.new(1, 0), 180, rgb(0, 230, 255), 0.55)
	V.ov = ov
	return ov
end

track(RunService.RenderStepped:Connect(function()
	local ov = V.ov
	if ov and ov.Scan.Visible then
		ov.Band.Position = UDim2.fromScale(0, (os.clock() * 0.1) % 1.15 - 0.1) -- slow VHS tracking bar
	end
end))

function V.applyOverlay(on)
	local c = Config.Visual
	if not on and not V.ov then return end
	local ov = V.ensureOverlay()
	ov.Scan.Visible = on and c.Scanlines
	ov.Vig.Visible = on and c.Vignette
	ov.Aber.Visible = on and c.Aberration
end

--// Shadows
function V.applyShadows()
	local mode = Config.Visual.Shadows
	if mode == "Default" then
		if V.shadowOrig then
			pcall(function() Lighting.GlobalShadows, Lighting.ShadowSoftness = V.shadowOrig[1], V.shadowOrig[2] end)
			V.shadowOrig = nil
		end
		return
	end
	pcall(function()
		if not V.shadowOrig then V.shadowOrig = { Lighting.GlobalShadows, Lighting.ShadowSoftness } end
		if mode == "Hard" then
			Lighting.GlobalShadows, Lighting.ShadowSoftness = true, 0
		elseif mode == "Soft" then
			Lighting.GlobalShadows, Lighting.ShadowSoftness = true, 1
		else
			Lighting.GlobalShadows = false
		end
	end)
end

--// Sky / atmosphere presets
V.SKY_NAMES = { "Off", "Cyberpunk", "Deep Space", "Sunset Pink", "Midnight", "Custom ID" }
V.LPROPS = { "ClockTime", "Brightness", "Ambient", "OutdoorAmbient", "ColorShift_Top", "ColorShift_Bottom", "FogColor" }
V.FACES = { "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp" }
V.SKIES = {
	["Cyberpunk"] = {
		L = { ClockTime = 21.5, Brightness = 1.4, Ambient = rgb(70, 25, 120), OutdoorAmbient = rgb(100, 40, 170),
			ColorShift_Top = rgb(255, 0, 170), ColorShift_Bottom = rgb(0, 220, 255), FogColor = rgb(40, 10, 70) },
		A = { Color = rgb(190, 70, 255), Decay = rgb(70, 0, 130), Density = 0.45, Haze = 1.8, Glare = 0.2, Offset = 0.25 },
		Stars = 1500, Bodies = false,
	},
	["Deep Space"] = {
		L = { ClockTime = 0, Brightness = 0.6, Ambient = rgb(10, 12, 28), OutdoorAmbient = rgb(25, 30, 60),
			ColorShift_Top = rgb(0, 0, 0), ColorShift_Bottom = rgb(0, 0, 0), FogColor = rgb(0, 0, 0) },
		A = { Color = rgb(10, 10, 30), Decay = rgb(0, 0, 0), Density = 0, Haze = 0, Glare = 0, Offset = 0 },
		Stars = 5000, Bodies = false,
	},
	["Sunset Pink"] = {
		L = { ClockTime = 18.2, Brightness = 2, Ambient = rgb(150, 90, 120), OutdoorAmbient = rgb(230, 130, 170),
			ColorShift_Top = rgb(255, 150, 190), ColorShift_Bottom = rgb(255, 190, 150), FogColor = rgb(255, 170, 200) },
		A = { Color = rgb(255, 170, 200), Decay = rgb(255, 110, 150), Density = 0.35, Haze = 1.2, Glare = 0.6, Offset = 0.1 },
		Stars = 0, Bodies = true,
	},
	["Midnight"] = {
		L = { ClockTime = 0, Brightness = 0, Ambient = rgb(6, 6, 10), OutdoorAmbient = rgb(10, 10, 16),
			ColorShift_Top = rgb(0, 0, 0), ColorShift_Bottom = rgb(0, 0, 0), FogColor = rgb(0, 0, 0) },
		A = { Color = rgb(0, 0, 0), Decay = rgb(0, 0, 0), Density = 0, Haze = 0, Glare = 0, Offset = 0 },
		Stars = 0, Bodies = false,
	},
}

function V.restoreSky()
	if not V.captured then return end
	V.captured = false
	pcall(function() for prop, val in pairs(V.lightOrig) do Lighting[prop] = val end end)
	pcall(function()
		if V.atmoMade then
			if V.atmo then V.atmo:Destroy() end
		elseif V.atmo and V.atmoOrig then
			for prop, val in pairs(V.atmoOrig) do V.atmo[prop] = val end
		end
	end)
	V.atmo, V.atmoOrig, V.atmoMade = nil, nil, false
	if V.mySky then pcall(function() V.mySky:Destroy() end) V.mySky = nil end
	for sky in pairs(V.stash) do
		pcall(function() sky.Parent = Lighting end)
		V.stash[sky] = nil
	end
end

function V.applySky()
	local name = Config.Visual.Sky
	local def = V.SKIES[name]
	if name == "Off" or (not def and name ~= "Custom ID") then
		V.restoreSky()
		return
	end
	pcall(function()
		if not V.captured then
			V.captured, V.lightOrig = true, {}
			for _, prop in ipairs(V.LPROPS) do V.lightOrig[prop] = Lighting[prop] end
			V.atmo = Lighting:FindFirstChildOfClass("Atmosphere")
			if V.atmo then
				local a = V.atmo
				V.atmoOrig = { Color = a.Color, Decay = a.Decay, Density = a.Density, Haze = a.Haze, Glare = a.Glare, Offset = a.Offset }
				V.atmoMade = false
			else
				V.atmoMade = true
			end
		end
		-- hide the map's own skyboxes (a new one can appear every round)
		for _, ch in ipairs(Lighting:GetChildren()) do
			if ch:IsA("Sky") and ch ~= V.mySky then
				V.stash[ch] = true
				ch.Parent = nil
			end
		end
		if not V.mySky or V.mySky.Parent ~= Lighting then
			V.mySky = Instance.new("Sky")
			V.mySky.Name = "ForgeSky"
			V.mySky.Parent = Lighting
		end
		local tex = ""
		if name == "Custom ID" then
			local id = (tostring(Config.Visual.SkyId or ""):gsub("%D", ""))
			if id ~= "" then tex = "rbxassetid://" .. id end
		end
		for _, face in ipairs(V.FACES) do V.mySky[face] = tex end
		V.mySky.StarCount = def and def.Stars or 0
		V.mySky.CelestialBodiesShown = def and def.Bodies or false
		if def then
			for prop, val in pairs(def.L) do Lighting[prop] = val end
			if not V.atmo or not V.atmo.Parent then
				V.atmo = Instance.new("Atmosphere")
				V.atmo.Name = "ForgeAtmo"
				V.atmo.Parent = Lighting
				V.atmoMade = true
			end
			for prop, val in pairs(def.A) do V.atmo[prop] = val end
		end
	end)
end

function V.apply()
	local c = Config.Visual
	local on = c.Enabled
	pcall(function()
		if on then
			V.ensureFX()
			local p = V.PRESETS[c.Preset] or {}
			local fx = V.fx
			fx.Bloom.Enabled, fx.Bloom.Intensity, fx.Bloom.Size, fx.Bloom.Threshold = c.Bloom > 0.01, c.Bloom, 40, p.Thresh or 0.85
			fx.CC.Enabled = true
			fx.CC.Contrast, fx.CC.Saturation, fx.CC.TintColor = c.Contrast, c.Saturation, p.Tint or rgb(255, 255, 255)
			fx.Blur.Enabled, fx.Blur.Size = c.Blur > 0.05, c.Blur
			fx.Rays.Enabled, fx.Rays.Intensity = (p.Rays or 0) > 0, p.Rays or 0
		elseif V.fx then
			for _, e in pairs(V.fx) do e.Enabled = false end
		end
	end)
	pcall(V.applyOverlay, on)
	V.applyShadows()
	V.applySky()
end

function V.pickPreset(name)
	local c = Config.Visual
	c.Preset = name
	local p = V.PRESETS[name]
	if p then
		c.Enabled = true
		c.Bloom, c.Contrast, c.Saturation, c.Blur = p.Bloom, p.Contrast, p.Saturation, p.Blur
		c.Scanlines, c.Aberration, c.Vignette = p.Scan, p.Aber, p.Vig
	else
		c.Enabled = false
	end
	V.refreshControls(V.CONTROL_PATHS)
	V.apply()
end

function V.destroy()
	pcall(function()
		local c = Config.Visual
		c.Enabled, c.Sky, c.Shadows = false, "Off", "Default"
	end)
	pcall(V.restoreSky)
	pcall(V.applyShadows)
	if V.fx then for _, e in pairs(V.fx) do pcall(function() e:Destroy() end) end V.fx = nil end
	if V.ov then pcall(function() V.ov.Gui:Destroy() end) V.ov = nil end
end
track({ Disconnect = V.destroy })

-- Re-applies when a config file is loaded, and re-asserts the sky because the map can reset Lighting each round
task.spawn(function()
	while Gui.Parent do
		task.wait(1)
		local c = Config.Visual
		local sig = table.concat({ tostring(c.Enabled), c.Preset, tostring(c.Bloom), tostring(c.Contrast), tostring(c.Saturation),
			tostring(c.Blur), tostring(c.Scanlines), tostring(c.Aberration), tostring(c.Vignette), c.Shadows, c.Sky, tostring(c.SkyId) }, "|")
		if sig ~= V.sig then
			V.sig = sig
			V.apply()
		elseif c.Sky ~= "Off" then
			V.applySky()
		end
	end
end)

-- UI
addSection(pg, "Post-processing")
addCycle(pg, "Look Preset", V.PRESET_NAMES, Config.Visual.Preset, function(v) V.pickPreset(v) end, "Visual.Preset")
addToggle(pg, "Enable Effects", Config.Visual.Enabled, function(v) Config.Visual.Enabled = v; V.apply() end, "Visual.Enabled")
addSlider(pg, "Bloom", 0, 3, Config.Visual.Bloom, 0.05, function(v) Config.Visual.Bloom = v; V.apply() end, "Visual.Bloom")
addSlider(pg, "Contrast", -1, 1, Config.Visual.Contrast, 0.05, function(v) Config.Visual.Contrast = v; V.apply() end, "Visual.Contrast")
addSlider(pg, "Saturation", -1, 1, Config.Visual.Saturation, 0.05, function(v) Config.Visual.Saturation = v; V.apply() end, "Visual.Saturation")
addSlider(pg, "Blur", 0, 12, Config.Visual.Blur, 0.5, function(v) Config.Visual.Blur = v; V.apply() end, "Visual.Blur")
addToggle(pg, "VHS Scanlines", Config.Visual.Scanlines, function(v) Config.Visual.Scanlines = v; V.apply() end, "Visual.Scanlines")
addToggle(pg, "Colour Fringe (aberration look)", Config.Visual.Aberration, function(v) Config.Visual.Aberration = v; V.apply() end, "Visual.Aberration")
addToggle(pg, "Vignette", Config.Visual.Vignette, function(v) Config.Visual.Vignette = v; V.apply() end, "Visual.Vignette")
Hop.note(pg, "Everything here is local to your screen. Roblox scripts can't run custom shaders, so 'aberration' is a red/cyan edge-fringe overlay on top of bloom + colour grading, not a true lens effect.")
addSection(pg, "Shadows")
addCycle(pg, "Shadow Style", { "Default", "Hard", "Soft", "No Shadows" }, Config.Visual.Shadows, function(v) Config.Visual.Shadows = v; V.apply() end, "Visual.Shadows")
addSection(pg, "Skybox & lighting")
addCycle(pg, "Atmosphere", V.SKY_NAMES, Config.Visual.Sky, function(v) Config.Visual.Sky = v; V.apply() end, "Visual.Sky")
addInput(pg, "Custom sky image ID (use with 'Custom ID')", Config.Visual.SkyId, "e.g. 1234567890", function(t)
	Config.Visual.SkyId = (t:gsub("%D", ""))
	V.apply()
end, "Visual.SkyId")
Hop.note(pg, "Presets recolour the sky, ambient light, fog and atmosphere (no downloaded assets). 'Custom ID' puts one image on all six sky faces. Fullbright overrides ambient light while both are on.")
addButton(pg, "Reset All Visuals", function()
	Config.Visual.Sky, Config.Visual.Shadows = "Off", "Default"
	V.refreshControls({ "Visual.Sky", "Visual.Shadows" })
	V.pickPreset("Off")
end)
V.apply()
end -- Visuals

do -- Trade evaluator
local T = {}
local pg = makePage("Trade", 11)

function T.norm(s) return (tostring(s):lower():gsub("[^%w]", "")) end

function T.num(str)
	local n, suf = tostring(str):match("^%s*([%d%.]+)%s*([kKmM]?)%s*$")
	n = tonumber(n)
	if not n then return nil end
	suf = (suf or ""):lower()
	if suf == "k" then n = n * 1e3 elseif suf == "m" then n = n * 1e6 end
	return n
end

function T.fmt(n)
	local s = tostring(math.floor(n + 0.5))
	local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return (out:gsub("^,", ""))
end

-- "name=value, name=value" (k/m suffixes allowed) -> { normalisedName = value }
function T.parseValues(str)
	local map = {}
	for part in tostring(str):gmatch("[^,;\n]+") do
		local name, val = part:match("^%s*(.-)%s*[=:]%s*(.-)%s*$")
		local n = name and T.num(val)
		if name and name ~= "" and n then map[T.norm(name)] = n end
	end
	return map
end

function T.lookup(map, key)
	if key == "" then return nil end
	if map[key] then return map[key] end
	local best, bestLen = nil, 0
	for k, v in pairs(map) do
		if #k >= 3 and #k > bestLen and (k:find(key, 1, true) or key:find(k, 1, true)) then
			best, bestLen = v, #k
		end
	end
	return best
end

-- "Harvester, Luger x2, 3x Knife, Godly=450" -> total value, unknown item names
function T.offer(str, vals)
	local total, unknown, count = 0, {}, 0
	for part in tostring(str):gmatch("[^,;\n]+") do
		local tok = part:match("^%s*(.-)%s*$")
		if tok ~= "" then
			local name, inline = tok, nil
			local a, b = tok:match("^(.-)%s*[=:]%s*(.-)$")
			if a then name, inline = a, T.num(b) end
			local qty = 1
			local q1, rest = name:match("^(%d+)%s*[xX*]%s*(.+)$")
			if q1 then
				qty, name = tonumber(q1), rest
			else
				local r2, q2 = name:match("^(.-)%s+[xX]%s*(%d+)$")
				if not r2 then r2, q2 = name:match("^(.-)%s*%*%s*(%d+)$") end
				if r2 and r2 ~= "" then name, qty = r2, tonumber(q2) end
			end
			name = name:match("^%s*(.-)%s*$")
			local val = inline or T.lookup(vals, T.norm(name))
			count += qty
			if val then total += val * qty else unknown[#unknown + 1] = name end
		end
	end
	return total, unknown, count
end

function T.evaluate()
	local vals = T.parseValues(T.vbox.Text)
	local giveT, giveU, giveN = T.offer(T.mine.Text, vals)
	local getT, getU, getN = T.offer(T.theirs.Text, vals)
	local c = Config.Trade
	c.Mine, c.Theirs, c.Values = T.mine.Text, T.theirs.Text, T.vbox.Text
	local m = (tonumber(c.Margin) or 10) / 100

	local verdict, color, word
	if giveN == 0 and getN == 0 then
		T.out.Text = "Enter what you give and what you get, plus your item values, then press Evaluate."
		return
	elseif getT >= giveT * (1 + m) and getT > 0 then
		verdict, color, word = "W", "#55ff77", "Win"
	elseif getT <= giveT * (1 - m) then
		verdict, color, word = "L", "#ff5555", "Loss"
	else
		verdict, color, word = "F", "#ffd84d", "Fair"
	end

	local lines = {
		string.format('<font color="%s"><b>%s  -  %s</b></font>', color, verdict, word),
		string.format("You give: <b>%s</b>   |   You get: <b>%s</b>", T.fmt(giveT), T.fmt(getT)),
	}
	if giveT > 0 then
		lines[#lines + 1] = string.format("Difference: %+.1f%%  (fair band +/-%d%%)", (getT - giveT) / giveT * 100, math.floor(m * 100 + 0.5))
	end
	local unk = {}
	for _, n in ipairs(giveU) do unk[#unk + 1] = n end
	for _, n in ipairs(getU) do unk[#unk + 1] = n end
	if #unk > 0 then
		local shown = {}
		for i = 1, math.min(5, #unk) do shown[i] = unk[i] end
		lines[#lines + 1] = string.format('<font color="#ff9f43">No value for: %s%s - counted as 0.</font>',
			table.concat(shown, ", "), #unk > 5 and (" +" .. (#unk - 5) .. " more") or "")
	end
	T.out.Text = table.concat(lines, "\n")
end

addSection(pg, "Trade evaluator")
T.mine = addInput(pg, "You give", Config.Trade.Mine, "Harvester, Luger x2", function() T.evaluate() end, "Trade.Mine")
T.theirs = addInput(pg, "You get", Config.Trade.Theirs, "Icepiercer, 2x Chroma Seer", function() T.evaluate() end, "Trade.Theirs")
T.vbox = addInput(pg, "Item values (name=value, ...)", Config.Trade.Values, "harvester=300, luger=120, seer=1.5k", function() T.evaluate() end, "Trade.Values")
addSlider(pg, "Fair margin (%)", 0, 50, Config.Trade.Margin, 1, function(v) Config.Trade.Margin = v; T.evaluate() end, "Trade.Margin")
addButton(pg, "Evaluate Trade", T.evaluate)
addButton(pg, "Clear Offers", function()
	T.mine.Text, T.theirs.Text = "", ""
	T.evaluate()
end)

local resultBox = new("Frame", {
	Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = THEME.Panel,
	BackgroundTransparency = 0.35, BorderSizePixel = 0,
}, pg)
corner(resultBox, 8)
new("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, resultBox)
T.out = new("TextLabel", {
	Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Font = Enum.Font.Gotham,
	TextSize = 13, TextColor3 = THEME.Text, TextWrapped = true, RichText = true, TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top, Text = "",
}, resultBox)
Hop.note(pg, "Item values change often, so the script ships none: type your own list once (it's saved with Save Config). Offers accept quantities like 'Luger x2' or '2x Luger', and a one-off value like 'Godly=450'. Names match loosely. You get at least +margin% = W, within the margin = F, below it = L.")
T.evaluate()
end -- Trade evaluator

do -- Role tracker: pre-round odds + instant live-round confirmation
local R = {
	round = 0, players = {}, phase = "lobby", roles = {}, inst = {}, conns = {}, cards = {},
	startedAt = 0, counted = false, idleSince = nil, WINDOW = 4,
}
local pg = makePage("Tracker", 12)

function R.hex(c)
	return string.format("#%02x%02x%02x", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end

function R.get(plr)
	local d = R.players[plr.UserId]
	if not d then
		d = { name = plr.DisplayName, seen = 0, m = 0, s = 0, lastM = 0, lastS = 0, streak = 0, sm = 0, ss = 0 }
		R.players[plr.UserId] = d
	end
	d.name = plr.DisplayName
	return d
end

--// Phase 1: lobby odds. Each role has its own streak (rounds in a row without that role); the longer the wait, the higher the weight.
-- Murderer odds = weight / total weight (they add up to 100%), same for Sheriff.
function R.predict()
	local list, totalM, totalS = {}, 0, 0
	local k = tonumber(Config.Tracker.Weight) or 0.5
	for _, plr in ipairs(Players:GetPlayers()) do
		local d = R.get(plr)
		local e = { plr = plr, d = d, wm = 1 + d.sm * k, ws = 1 + d.ss * k }
		list[#list + 1] = e
		totalM += e.wm
		totalS += e.ws
	end
	for _, e in ipairs(list) do
		e.pm = e.wm / math.max(totalM, 1e-6) * 100
		e.ps = e.ws / math.max(totalS, 1e-6) * 100
	end
	return list
end

function R.who(plr)
	if not plr then return "waiting..." end
	return plr.DisplayName .. (plr == LP and " (you)" or "")
end

function R.render()
	local title, body
	if R.phase == "live" then
		title = "CONFIRMED ROLES"
		body = string.format('<font color="%s"><b>Murderer</b></font>   %s\n<font color="%s"><b>Sheriff</b></font>   %s',
			R.hex(ROLE_COLORS.Murderer), R.who(R.roles.m), R.hex(ROLE_COLORS.Sheriff), R.who(R.roles.s))
	else
		title = "Next Round Predictions"
		local list = R.predict()
		local function top(key, label, col, streakKey)
			local sorted = table.clone(list)
			table.sort(sorted, function(x, y)
				if x[key] ~= y[key] then return x[key] > y[key] end
				return x.d.name < y.d.name
			end)
			local lines = { string.format('<font color="%s"><b>%s</b></font>', R.hex(col), label) }
			for i = 1, math.min(3, #sorted) do
				local e = sorted[i]
				lines[#lines + 1] = string.format('%d. %s  <b>%.0f%%</b>  <font color="#8c8c94">%d round%s without</font>',
					i, R.who(e.plr), e[key], e.d[streakKey], e.d[streakKey] == 1 and "" or "s")
			end
			return table.concat(lines, "\n")
		end
		if #list == 0 then
			body = "No players yet."
		else
			body = string.format('%s\n\n%s\n<font color="#8c8c94">estimate | %d in lobby | %d round%s tracked</font>',
				top("pm", "Likely Murderer", ROLE_COLORS.Murderer, "sm"), top("ps", "Likely Sheriff", ROLE_COLORS.Sheriff, "ss"),
				#list, R.round, R.round == 1 and "" or "s")
		end
	end
	for _, c in ipairs(R.cards) do
		c.title.Text, c.body.Text = title, body
		c.title.TextColor3 = R.phase == "live" and THEME.Accent or THEME.Text
	end
end

--// Phase 2: live round. Roles are known the moment the Knife / Gun lands in a Backpack or Character.
function R.assign(plr, role, silent)
	R.roles[role] = plr
	if silent then -- script loaded mid-round: show roles but don't touch the streaks
		R.counted = true
		R.render()
		return
	end
	if not R.counted then
		R.counted = true
		R.round += 1
		for _, q in ipairs(Players:GetPlayers()) do
			local d = R.get(q)
			d.seen += 1
			if q ~= plr then d.streak += 1 end -- everyone else played another round as Innocent
			if not (q == plr and role == "m") then d.sm += 1 end -- rounds in a row without Murderer
			if not (q == plr and role == "s") then d.ss += 1 end -- rounds in a row without Sheriff
		end
	end
	local d = R.get(plr)
	d.streak = 0 -- the Murderer / Sheriff goes back to 0
	if role == "m" then d.sm = 0 else d.ss = 0 end
	d[role] += 1
	d[role == "m" and "lastM" or "lastS"] = R.round
	Hop.toastAt = os.clock()
	if Config.ESP.Toast then
		notify((role == "m" and "Murderer: " or "Sheriff: ") .. R.who(plr), role == "m" and ROLE_COLORS.Murderer or ROLE_COLORS.Sheriff)
	end
	R.render()
end

function R.begin()
	R.phase, R.startedAt, R.counted, R.idleSince = "live", os.clock(), false, nil
	R.roles, R.inst = {}, {}
end

function R.endRound()
	R.phase, R.roles, R.inst, R.counted, R.idleSince = "lobby", {}, {}, false, nil
	R.render()
end

function R.onTool(plr, inst, silent)
	if not inst:IsA("Tool") then return end
	local role = (inst.Name == "Knife" and "m") or (inst.Name == "Gun" and "s") or nil
	if not role then return end
	if R.phase == "live" then
		local oldM, oldS = R.inst.m, R.inst.s
		local knifeGone = oldM ~= nil and oldM.Parent == nil
		local newRound = (role == "m" and oldM ~= inst and knifeGone)
			or (role == "s" and oldS ~= inst and knifeGone and (oldS == nil or oldS.Parent == nil))
		if newRound then
			R.endRound() -- last round's tools were destroyed and fresh ones appeared
		else
			-- equips move the same Tool between Backpack and Character; a Gun picked up later is a pickup, not a new role
			if R.roles[role] == nil and os.clock() - R.startedAt <= R.WINDOW then
				R.inst[role] = inst
				R.assign(plr, role, silent)
			end
			return
		end
	end
	R.begin()
	R.inst[role] = inst
	R.assign(plr, role, silent)
end

function R.hook(plr, list, container)
	if not container then return end
	list[#list + 1] = container.ChildAdded:Connect(function(ch) R.onTool(plr, ch) end)
end

function R.watch(plr)
	if R.conns[plr] then return end
	local list = {}
	R.conns[plr] = list
	R.hook(plr, list, plr:FindFirstChildOfClass("Backpack"))
	R.hook(plr, list, plr.Character)
	list[#list + 1] = plr.ChildAdded:Connect(function(ch) -- the Backpack is recreated on every respawn
		if ch:IsA("Backpack") then R.hook(plr, list, ch) end
	end)
	list[#list + 1] = plr.CharacterAdded:Connect(function(ch) R.hook(plr, list, ch) end)
end

function R.unwatch(plr)
	local list = R.conns[plr]
	if list then
		for _, c in ipairs(list) do pcall(function() c:Disconnect() end) end
		R.conns[plr] = nil
	end
end

function R.holds(plr, name)
	local bp, ch = plr:FindFirstChildOfClass("Backpack"), plr.Character
	return (bp ~= nil and bp:FindFirstChild(name) ~= nil) or (ch ~= nil and ch:FindFirstChild(name) ~= nil)
end

for _, plr in ipairs(Players:GetPlayers()) do R.watch(plr) end
track(Players.PlayerAdded:Connect(function(plr) R.watch(plr); R.render() end))
track(Players.PlayerRemoving:Connect(function(plr) R.unwatch(plr); task.defer(R.render) end))
track({ Disconnect = function() for plr in pairs(R.conns) do R.unwatch(plr) end end })

-- Script loaded mid-round: pick up whoever already holds a Knife / Gun (no streak changes)
for _, name in ipairs({ "Knife", "Gun" }) do
	for _, plr in ipairs(Players:GetPlayers()) do
		local bp, ch = plr:FindFirstChildOfClass("Backpack"), plr.Character
		local tool = (bp and bp:FindFirstChild(name)) or (ch and ch:FindFirstChild(name))
		if tool then R.onTool(plr, tool, true) end
	end
end

-- Round over once nobody holds a Knife or Gun any more
task.spawn(function()
	while Gui.Parent do
		task.wait(0.5)
		if R.phase == "live" then
			local any = false
			for _, plr in ipairs(Players:GetPlayers()) do
				if R.holds(plr, "Knife") or R.holds(plr, "Gun") then any = true break end
			end
			if any then
				R.idleSince = nil
			else
				R.idleSince = R.idleSince or os.clock()
				if os.clock() - R.idleSince > 4 and os.clock() - R.startedAt > 5 then R.endRound() end
			end
		end
	end
end)

task.spawn(function() -- keeps the lobby list current as players join/leave
	while Gui.Parent do
		task.wait(1)
		R.render()
	end
end)

--// UI: one card on the Tracker tab, one floating card (draggable) on screen
function R.card(parent, width)
	local f = new("Frame", {
		Size = width and UDim2.fromOffset(width, 0) or UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = THEME.Panel, BackgroundTransparency = 0.25, BorderSizePixel = 0,
	}, parent)
	corner(f, 8)
	themed(stroke(f, THEME.Accent, 0.6, 1), "Color", "Accent")
	new("UIPadding", { PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 9), PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 11) }, f)
	new("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, f)
	local title = new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 13,
		TextColor3 = THEME.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = "", LayoutOrder = 1,
	}, f)
	local body = new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Font = Enum.Font.Gotham,
		TextSize = 12, TextColor3 = THEME.Text, TextWrapped = true, RichText = true, TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top, Text = "", LayoutOrder = 2,
	}, f)
	local c = { frame = f, title = title, body = body }
	R.cards[#R.cards + 1] = c
	return c
end

addSection(pg, "Role card")
R.card(pg)
local hud = R.card(Gui, 250)
hud.frame.AnchorPoint, hud.frame.Position, hud.frame.Visible, hud.frame.ZIndex = Vector2.new(1, 0), UDim2.new(1, -14, 0, 64), false, 5
makeDraggable(hud.frame, hud.frame)
function R.syncHud() hud.frame.Visible = Config.Tracker.HUD and Mini.Visible end
track(Mini:GetPropertyChangedSignal("Visible"):Connect(R.syncHud))
R.syncHud()

addToggle(pg, "Role Card HUD", Config.Tracker.HUD, function(v) Config.Tracker.HUD = v; R.syncHud() end, "Tracker.HUD")
addSlider(pg, "Streak Weight", 0, 2, Config.Tracker.Weight, 0.1, function(v) Config.Tracker.Weight = v; R.render() end, "Tracker.Weight")
addButton(pg, "Clear History", function()
	R.players, R.round = {}, 0
	R.render()
end)
Hop.note(pg, "Before a round the card lists who is most likely to be Murderer and who is most likely to be Sheriff, ranked by how many rounds in a row each player has gone without that role, as an estimated % chance (each list adds up to 100%). When the Knife or Gun is handed out it switches to CONFIRMED ROLES and the streaks update. The script can't see how the server really picks roles, so the percentages are a guess, not a guarantee.")
R.render()
end -- Role tracker

do -- Auto dodge (knife stabs + thrown knives)
local D = { last = 0, count = 0, knives = {}, params = RaycastParams.new() }
D.params.FilterType = Enum.RaycastFilterType.Exclude

local function flat(v) return Vector3.new(v.X, 0, v.Z) end

-- True while the murderer's character is playing a stab/slash style animation
function D.isStabbing(char)
	local hum = char:FindFirstChildOfClass("Humanoid")
	local animator = hum and hum:FindFirstChildOfClass("Animator")
	if not animator then return false end
	for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
		local n = (t.Name or ""):lower()
		if n:find("stab") or n:find("slash") or n:find("attack") or n:find("swing") or n:find("knife") then
			return true
		end
	end
	return false
end

-- Picks a safe spot to step to: sideways first (randomised), then straight away if allowed. Rejects walls and drops.
function D.pick(myPos, dirFlat, allowAway)
	local right = Vector3.new(-dirFlat.Z, 0, dirFlat.X)
	local opts = { right, -right }
	if math.random() < 0.5 then opts[1], opts[2] = opts[2], opts[1] end
	if allowAway then opts[3] = dirFlat end
	for _, dir in ipairs(opts) do
		local dist = Config.Dodge.Distance
		local wall = workspace:Raycast(myPos, dir * (dist + 1), D.params)
		if wall then dist = math.max(0, wall.Distance - 2) end
		if dist >= 4 then
			local target = myPos + dir * dist
			if workspace:Raycast(target + Vector3.new(0, 3, 0), Vector3.new(0, -14, 0), D.params) then
				return target
			end
		end
	end
	return nil
end

function D.dodge(dirFlat, allowAway)
	local now = os.clock()
	if now - D.last < Config.Dodge.Cooldown then return end
	local char = LP.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then return end
	D.params.FilterDescendantsInstances = { char }
	local target = D.pick(hrp.Position, dirFlat, allowAway)
	if not target then return end
	D.last = now
	hrp.CFrame = CFrame.new(target) * (hrp.CFrame - hrp.CFrame.Position)
	if Config.Dodge.Jump then pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end) end
	D.count += 1
	if D.label then D.label.Text = "Dodges this session: " .. D.count end
end

-- Thrown knives: remember loose parts with "knife" in the name that are not held by a player
track(workspace.DescendantAdded:Connect(function(inst)
	if not Config.Dodge.Thrown or not inst:IsA("BasePart") or not inst.Name:lower():find("knife") then return end
	if inst:FindFirstAncestorOfClass("Tool") then return end
	local model = inst:FindFirstAncestorOfClass("Model")
	if model and model:FindFirstChildOfClass("Humanoid") then return end
	D.knives[inst] = { pos = inst.Position, t = os.clock() }
end))

function D.checkThrown(myPos)
	for part, info in pairs(D.knives) do
		if not part.Parent then
			D.knives[part] = nil
		else
			local now = os.clock()
			local dt = now - info.t
			if dt > 0.016 then
				local vel = (part.Position - info.pos) / dt
				info.pos, info.t = part.Position, now
				if vel.Magnitude > 20 then
					local rel = myPos - part.Position
					local t = rel:Dot(vel) / vel:Dot(vel)
					if t > 0 and t < 0.7 then
						local closest = (part.Position + vel * t - myPos).Magnitude
						if closest < 6 and flat(vel).Magnitude > 1 then
							D.dodge(flat(vel).Unit, false) -- step perpendicular to its flight path
							return
						end
					end
				end
			end
		end
	end
end

track(RunService.RenderStepped:Connect(function()
	if not Config.Dodge.Enabled then return end
	pcall(function()
		local char = LP.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not hrp then return end

		if Config.Dodge.Thrown then D.checkThrown(hrp.Position) end

		local m = Murderer -- never the local player
		local mchar = m and m.Character
		local mhrp = mchar and mchar:FindFirstChild("HumanoidRootPart")
		local mhum = mchar and mchar:FindFirstChildOfClass("Humanoid")
		if not mhrp or not mhum or mhum.Health <= 0 or not mchar:FindFirstChild("Knife") then return end -- knife must be out

		local away = flat(hrp.Position - mhrp.Position)
		local d = away.Magnitude
		if d > Config.Dodge.Range or d < 0.1 then return end
		away = away.Unit

		local facing = flat(mhrp.CFrame.LookVector):Dot(away) -- > 0: he is facing you
		if facing < 0.3 then return end
		local closing = mhrp.AssemblyLinearVelocity:Dot(away) -- studs/s toward you
		if D.isStabbing(mchar) or d <= 7 or (d <= Config.Dodge.Range * 0.7 and closing > 10) then
			D.dodge(away, true)
		end
	end)
end))

addSection(safetyPage, "Auto dodge")
addToggle(safetyPage, "Auto Dodge Knife", Config.Dodge.Enabled, function(v) Config.Dodge.Enabled = v end, "Dodge.Enabled")
addToggle(safetyPage, "Dodge Thrown Knives", Config.Dodge.Thrown, function(v) Config.Dodge.Thrown = v end, "Dodge.Thrown")
addToggle(safetyPage, "Jump While Dodging", Config.Dodge.Jump, function(v) Config.Dodge.Jump = v end, "Dodge.Jump")
addSlider(safetyPage, "Detect Range", 8, 30, Config.Dodge.Range, 1, function(v) Config.Dodge.Range = v end, "Dodge.Range")
addSlider(safetyPage, "Sidestep Distance", 5, 15, Config.Dodge.Distance, 1, function(v) Config.Dodge.Distance = v end, "Dodge.Distance")
addSlider(safetyPage, "Cooldown (s)", 0.2, 2, Config.Dodge.Cooldown, 0.1, function(v) Config.Dodge.Cooldown = v end, "Dodge.Cooldown")
D.label = Hop.note(safetyPage, "Dodges this session: 0")
Hop.note(safetyPage, "Triggers when the murderer has the knife out, is facing you and is close, closing in, or playing a stab animation. It steps you sideways (or back) to a spot that has ground and no wall. Thrown knives are found by name, which is a best guess. The game's server may snap you back if it dislikes the move.")
end -- Auto dodge

do -- Weather & particle engine (client-side only)
local W = { part = nil, em = nil, prof = nil, curType = "Off", covered = false, lastCheck = 0, nextFlash = 0, sounds = {}, sig = "" }
local rgb = Color3.fromRGB
local pg = makePage("Weather", 13)
W.rp = RaycastParams.new()
W.rp.FilterType = Enum.RaycastFilterType.Exclude
W.rp.RespectCanCollide = true

W.TYPES = { "Off", "Rain", "Storm", "Snow", "Blizzard", "Blossoms", "Embers" }
-- which audio-ID setting each weather plays
W.AUDIO_KEYS = { Rain = "IdRain", Storm = "IdRain", Snow = "IdSnow", Blizzard = "IdSnow", Blossoms = "IdBlossoms", Embers = "IdEmbers" }
W.SOUND_KEYS = { "IdRain", "IdSnow", "IdBlossoms", "IdEmbers" }

W.PROFILES = {
	Rain = {
		area = Vector3.new(90, 1, 90), offset = Vector3.new(0, 38, 0), falling = true, rate = 420, vol = 0.8,
		accel = Vector3.new(0, -40, 0), windScale = 1.5,
		props = {
			Lifetime = NumberRange.new(1.0, 1.3), Speed = NumberRange.new(70, 85), Size = NumberSequence.new(0.16),
			Transparency = NumberSequence.new(0.35), Color = ColorSequence.new(rgb(170, 200, 255)), LightEmission = 0.25,
			Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = NumberSequence.new(-3),
			SpreadAngle = Vector2.new(2, 2), EmissionDirection = Enum.NormalId.Bottom,
		},
	},
	Storm = {
		area = Vector3.new(100, 1, 100), offset = Vector3.new(0, 40, 0), falling = true, rate = 800, vol = 1,
		accel = Vector3.new(-12, -55, 0), windScale = 2,
		props = {
			Lifetime = NumberRange.new(0.8, 1.1), Speed = NumberRange.new(90, 110), Size = NumberSequence.new(0.18),
			Transparency = NumberSequence.new(0.3), Color = ColorSequence.new(rgb(150, 180, 240)), LightEmission = 0.2,
			Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = NumberSequence.new(-3),
			SpreadAngle = Vector2.new(3, 3), EmissionDirection = Enum.NormalId.Bottom,
		},
	},
	Snow = {
		area = Vector3.new(90, 1, 90), offset = Vector3.new(0, 30, 0), falling = true, rate = 170, vol = 0.6,
		accel = Vector3.new(1, -1.5, 0.5), windScale = 0.4,
		props = {
			Lifetime = NumberRange.new(7, 9), Speed = NumberRange.new(3, 6), Size = NumberSequence.new(0.32),
			Transparency = NumberSequence.new(0.1), Color = ColorSequence.new(rgb(255, 255, 255)), LightEmission = 0.6,
			Orientation = Enum.ParticleOrientation.FacingCamera, RotSpeed = NumberRange.new(-60, 60), Rotation = NumberRange.new(0, 360),
			SpreadAngle = Vector2.new(15, 15), EmissionDirection = Enum.NormalId.Bottom,
		},
	},
	Blizzard = {
		area = Vector3.new(100, 1, 100), offset = Vector3.new(0, 32, 0), falling = true, rate = 560, vol = 1,
		accel = Vector3.new(-35, -6, 8), windScale = 1.2,
		props = {
			Lifetime = NumberRange.new(3.5, 5), Speed = NumberRange.new(12, 20), Size = NumberSequence.new(0.36),
			Transparency = NumberSequence.new(0.2), Color = ColorSequence.new(rgb(245, 250, 255)), LightEmission = 0.7,
			Orientation = Enum.ParticleOrientation.FacingCamera, RotSpeed = NumberRange.new(-120, 120), Rotation = NumberRange.new(0, 360),
			SpreadAngle = Vector2.new(25, 25), EmissionDirection = Enum.NormalId.Bottom,
		},
	},
	Blossoms = {
		area = Vector3.new(80, 1, 80), offset = Vector3.new(0, 26, 0), falling = true, rate = 45, vol = 0.5,
		accel = Vector3.new(3, -1.5, 2), windScale = 0.5,
		props = {
			Lifetime = NumberRange.new(9, 12), Speed = NumberRange.new(2, 4), Size = NumberSequence.new(0.5),
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.1, 0.05),
				NumberSequenceKeypoint.new(0.9, 0.05), NumberSequenceKeypoint.new(1, 1) }),
			Color = ColorSequence.new(rgb(255, 183, 197), rgb(255, 228, 234)), LightEmission = 0.1,
			Orientation = Enum.ParticleOrientation.FacingCamera, RotSpeed = NumberRange.new(-120, 120), Rotation = NumberRange.new(0, 360),
			SpreadAngle = Vector2.new(30, 30), EmissionDirection = Enum.NormalId.Bottom,
		},
	},
	Embers = {
		area = Vector3.new(60, 1, 60), offset = Vector3.new(0, -6, 0), falling = false, rate = 55, vol = 0.6,
		accel = Vector3.new(0, 3, 0), windScale = 0.3,
		props = {
			Lifetime = NumberRange.new(4, 7), Speed = NumberRange.new(2, 5),
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0) }),
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.8, 0.2), NumberSequenceKeypoint.new(1, 1) }),
			Color = ColorSequence.new(rgb(255, 170, 60), rgb(255, 60, 20)), LightEmission = 1,
			Orientation = Enum.ParticleOrientation.FacingCamera, RotSpeed = NumberRange.new(-90, 90), Rotation = NumberRange.new(0, 360),
			SpreadAngle = Vector2.new(35, 35), EmissionDirection = Enum.NormalId.Top,
		},
	},
}

function W.clear()
	if W.part then pcall(function() W.part:Destroy() end) end
	W.part, W.em, W.prof = nil, nil, nil
end

function W.build(prof)
	W.clear()
	local cam = workspace.CurrentCamera
	if not cam then return end
	local part = Instance.new("Part")
	part.Name, part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = "ForgeWX", true, false, false, false
	part.CastShadow, part.Transparency, part.Size = false, 1, prof.area
	local em = Instance.new("ParticleEmitter")
	for k, v in pairs(prof.props) do em[k] = v end
	em.Parent = part
	part.Parent = cam -- camera children are client-only and follow no one else
	W.part, W.em, W.prof = part, em, prof
end

function W.tune()
	local c, prof = Config.Weather, W.prof
	if not W.em or not prof then return end
	W.em.Rate = prof.rate * c.Intensity
	W.em.Acceleration = prof.accel + Vector3.new(c.Wind * prof.windScale, 0, 0)
end

--// Audio: one looped Sound per track, crossfaded when the weather changes
function W.setSound(name, id, vol)
	local snd = W.sounds[name]
	if id == "" or vol <= 0 then
		if snd then
			W.sounds[name] = nil
			TweenService:Create(snd, TweenInfo.new(1.2), { Volume = 0 }):Play()
			task.delay(1.4, function() pcall(function() snd:Stop(); snd:Destroy() end) end)
		end
		return
	end
	local want = "rbxassetid://" .. id
	if snd and snd.SoundId ~= want then
		pcall(function() snd:Destroy() end)
		snd = nil
	end
	if not snd then
		snd = Instance.new("Sound")
		snd.Name, snd.Looped, snd.Volume, snd.SoundId = "ForgeWX_" .. name, true, 0, want
		snd.Parent = game:GetService("SoundService")
		snd:Play()
		W.sounds[name] = snd
	end
	TweenService:Create(snd, TweenInfo.new(1.5), { Volume = vol }):Play()
end

function W.syncAudio()
	local c = Config.Weather
	local prof = W.PROFILES[c.Type]
	local function id(key) return (tostring(c[key] or ""):gsub("%D", "")) end
	local on = c.Audio and prof ~= nil
	local level = on and (c.Volume * prof.vol * (0.4 + 0.4 * c.Intensity) * (W.covered and 0.4 or 1)) or 0 -- heavier = louder, muffled indoors
	for _, key in ipairs(W.SOUND_KEYS) do
		W.setSound(key, id(key), (on and key == W.AUDIO_KEYS[c.Type]) and level or 0)
	end
	W.setSound("IdLofi", id("IdLofi"), on and c.Volume * 0.7 or 0)
end

function W.apply()
	local c = Config.Weather
	local prof = W.PROFILES[c.Type]
	if not prof then
		W.clear()
		W.curType = "Off"
	else
		if W.curType ~= c.Type or not W.part or not W.part.Parent then
			W.build(prof)
			W.curType = c.Type
		end
		W.tune()
	end
	W.syncAudio()
end

function W.flash() -- storm lightning
	local cc = Lighting:FindFirstChild("ForgeWX_Flash")
	if not cc then
		cc = Instance.new("ColorCorrectionEffect")
		cc.Name = "ForgeWX_Flash"
		cc.Parent = Lighting
	end
	cc.Brightness = 0.5
	TweenService:Create(cc, TweenInfo.new(0.3), { Brightness = 0 }):Play()
	task.wait(0.14)
	cc.Brightness = 0.3
	TweenService:Create(cc, TweenInfo.new(0.5), { Brightness = 0 }):Play()
end

track(RunService.RenderStepped:Connect(function()
	local part, prof = W.part, W.prof
	if not part or not prof then return end
	if not part.Parent then W.curType = "Off" return end -- camera was replaced; the sync loop rebuilds
	local cam = workspace.CurrentCamera
	if not cam then return end
	local cp = cam.CFrame.Position
	part.CFrame = CFrame.new(cp + prof.offset)

	local now = os.clock()
	if now - W.lastCheck > 0.25 then
		W.lastCheck = now
		local covered = false
		if prof.falling then -- no rain/snow indoors: stop emitting while something solid is overhead
			local filter = { cam }
			if LP.Character then filter[2] = LP.Character end
			W.rp.FilterDescendantsInstances = filter
			covered = workspace:Raycast(cp, Vector3.new(0, 60, 0), W.rp) ~= nil
		end
		if covered ~= W.covered then
			W.covered = covered
			W.syncAudio()
		end
		if W.em then W.em.Enabled = not covered end
	end
	if Config.Weather.Type == "Storm" and now > W.nextFlash then
		W.nextFlash = now + math.random(6, 14)
		task.spawn(W.flash)
	end
end))

function W.destroy()
	pcall(function() Config.Weather.Type = "Off" end)
	W.clear()
	for name, snd in pairs(W.sounds) do
		pcall(function() snd:Stop(); snd:Destroy() end)
		W.sounds[name] = nil
	end
	local cc = Lighting:FindFirstChild("ForgeWX_Flash")
	if cc then cc:Destroy() end
end
track({ Disconnect = W.destroy })

task.spawn(function() -- picks up a loaded config and rebuilds the emitter if the camera was swapped
	while Gui.Parent do
		task.wait(1)
		local c = Config.Weather
		local sig = table.concat({ c.Type, tostring(c.Intensity), tostring(c.Wind), tostring(c.Audio), tostring(c.Volume),
			tostring(c.IdRain), tostring(c.IdSnow), tostring(c.IdBlossoms), tostring(c.IdEmbers), tostring(c.IdLofi) }, "|")
		if sig ~= W.sig or (c.Type ~= "Off" and (not W.part or not W.part.Parent)) then
			W.sig = sig
			pcall(W.apply)
		end
	end
end)

-- UI
local function idInput(label, key)
	addInput(pg, label, Config.Weather[key], "audio asset ID", function(t)
		Config.Weather[key] = (t:gsub("%D", ""))
		W.syncAudio()
	end, "Weather." .. key)
end

addSection(pg, "Weather")
addCycle(pg, "Weather", W.TYPES, Config.Weather.Type, function(v) Config.Weather.Type = v; W.apply() end, "Weather.Type")
addSlider(pg, "Intensity", 0.2, 2, Config.Weather.Intensity, 0.1, function(v) Config.Weather.Intensity = v; W.apply() end, "Weather.Intensity")
addSlider(pg, "Wind", -20, 20, Config.Weather.Wind, 1, function(v) Config.Weather.Wind = v; W.apply() end, "Weather.Wind")
addButton(pg, "Stop Weather", function()
	Config.Weather.Type = "Off"
	if ControlRegistry["Weather.Type"] then ControlRegistry["Weather.Type"]("Off") end
	W.apply()
end)
Hop.note(pg, "Particles follow your camera and only you see them. Rain, snow and blossoms pause while something solid is overhead. Storm adds lightning flashes.")
addSection(pg, "Ambient audio")
addToggle(pg, "Weather Audio", Config.Weather.Audio, function(v) Config.Weather.Audio = v; W.syncAudio() end, "Weather.Audio")
addSlider(pg, "Audio Volume", 0, 1, Config.Weather.Volume, 0.05, function(v) Config.Weather.Volume = v; W.syncAudio() end, "Weather.Volume")
idInput("Rain / Storm track ID", "IdRain")
idInput("Snow / Blizzard track ID", "IdSnow")
idInput("Blossoms track ID (lo-fi works well)", "IdBlossoms")
idInput("Embers track ID", "IdEmbers")
idInput("Lo-fi layer ID (plays under any weather)", "IdLofi")
Hop.note(pg, "No audio is bundled: paste IDs of audio assets you're allowed to play (your own uploads or public ones that work in-game). Each track fades in and out with its weather, gets louder with Intensity and is muffled indoors; the lo-fi layer plays under whatever weather is on.")
W.apply()
end -- Weather

------------------------------------------------------------------------
-- INPUT
------------------------------------------------------------------------
track(UserInputService.InputBegan:Connect(function(input, processed)
	if input.KeyCode == PanicKey then
		unload()
		return
	end
	if input.KeyCode == MenuKey then
		setMenu(not menuOpen)
		return
	end
	if processed then return end
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		AimInputs.Mouse = true
	elseif input.KeyCode == AIM_KEY then
		AimInputs.Key = true
	end
end))

track(UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		AimInputs.Mouse = false
	elseif input.KeyCode == AIM_KEY then
		AimInputs.Key = false
	end
end))

local heldTouches = {}
track(UserInputService.TouchStarted:Connect(function(touch, processed)
	if processed or not Config.Aim.TouchHold then return end
	heldTouches[touch] = true
	ActiveTouches += 1
end))
track(UserInputService.TouchEnded:Connect(function(touch)
	if heldTouches[touch] then
		heldTouches[touch] = nil
		ActiveTouches = math.max(ActiveTouches - 1, 0)
	end
end))

------------------------------------------------------------------------
-- LOOPS
------------------------------------------------------------------------
-- Slow loop (10 Hz): roles, ESP boxes, hitbox, reach, world, gun pickup, announcer
local acc = 0
track(RunService.Heartbeat:Connect(function(dt)
	acc += dt
	if acc < 0.1 then return end
	local step = acc
	acc = 0
	local ok, err = pcall(function()
		FN.refreshRoles()
		FN.updateESP()
		FN.updateGunESP()
		FN.updateHitboxes()
		updateReach()
		applyWorld()
		FN.autoGun()
		FN.checkRound(step)
		FN.updateTrail()
		FN.checkKillEffects()
	end)
	if not ok then warn("[Forge MM2] loop error:", err) end
end))

-- Fast loop (every frame): tracers, silent target, auto-shoot, speed/jump
local lastErr
track(RunService.RenderStepped:Connect(function()
	local ok, err = pcall(function()
		FN.updateTracers()
		FN.updateSilent()
		FN.autoShoot()
		updateMovement()
		updateAntiAim()
		updateSpectate()
		FN.updateTarget()
	end)
	if not ok and err ~= lastErr then
		lastErr = err
		warn("[Forge MM2] frame error:", err)
	end
end))

track(Players.PlayerRemoving:Connect(function(plr)
	removeESP(plr)
	restoreHitbox(plr)
	RoleCache[plr] = nil
	if Murderer == plr then Murderer = nil end
end))

------------------------------------------------------------------------
-- CREATOR TOOLS: fixed star (bottom-left) opens a fixed panel with the MMV features
-- from the SILO Games page (ESP, Aim, Combat, Move, Extras). Toggle: Extras > Show Creator Tools Star.
------------------------------------------------------------------------
FN.creatorTools = (function() -- own function scope: avoids the 200-local limit of the MMV chunk
	local PANEL_W, HEAD_H, ROW_H = 300, 50, 36
	local PANEL_H = math.clamp(workspace.CurrentCamera.ViewportSize.Y - 170, 240, 420)
	local ALLOWED = { "ESP", "Aim", "Combat", "Move", "Extras" } -- the MMV tabs shown on SILO Games, up to Extras
	local ALLOWED_SET = {}
	for _, n in ipairs(ALLOWED) do ALLOWED_SET[n] = true end
	local KIND_OK = { toggle = true, slider = true, cycle = true, button = true, input = true }

	local C = {
		Panel = Color3.fromRGB(58, 58, 63), Top = Color3.fromRGB(70, 70, 76), Bot = Color3.fromRGB(48, 48, 53),
		Head  = Color3.fromRGB(44, 44, 49), Row = Color3.fromRGB(74, 74, 80), Chip = Color3.fromRGB(96, 96, 103),
		Hi    = Color3.fromRGB(244, 244, 247), Mid = Color3.fromRGB(190, 190, 196), Lo = Color3.fromRGB(132, 132, 140),
		Ink   = Color3.fromRGB(26, 26, 30),
	}

	local activeDrag = nil
	local minimized, acc, rowsBuilt, seq, panelToken = false, 0, -1, 0, 0
	local refreshers = {}

	local function nextOrder()
		seq += 1
		return seq
	end
	local function fade(obj, props, t)
		TweenService:Create(obj, TweenInfo.new(t or 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
	end

	-- star button (fixed)
	local starBtn = new("TextButton", {
		Name = "ForgeCreatorStar", Text = "★", Font = Enum.Font.GothamBold, TextSize = 24, TextColor3 = C.Hi,
		AutoButtonColor = false, AnchorPoint = Vector2.new(0, 1), Size = UDim2.fromOffset(46, 46),
		Position = UDim2.new(0, 14, 1, -14), BackgroundColor3 = C.Panel, BackgroundTransparency = 0.05,
		Visible = false, ZIndex = 10,
	}, Gui)
	corner(starBtn, 23)
	stroke(starBtn, Color3.new(1, 1, 1), 0.7, 1.5)

	-- soft shadow behind the panel (sibling, so it can fade with it)
	local shadow = new("ImageLabel", {
		Name = "CreatorShadow", BackgroundTransparency = 1, Image = "rbxassetid://6014261993",
		ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(49, 49, 450, 450), ImageColor3 = Color3.new(0, 0, 0),
		ImageTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14 - 22, 1, -48),
		Size = UDim2.fromOffset(PANEL_W + 44, PANEL_H + 44), Visible = false, ZIndex = 10,
	}, Gui)

	-- fixed panel
	local panel = new("CanvasGroup", {
		Name = "CreatorPanel", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -70),
		Size = UDim2.fromOffset(PANEL_W, PANEL_H), BackgroundTransparency = 1, BorderSizePixel = 0,
		GroupTransparency = 1, Visible = false, ClipsDescendants = true, ZIndex = 11,
	}, Gui)
	local back = new("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 11,
	}, panel)
	corner(back, 14)
	stroke(back, Color3.new(1, 1, 1), 0.85, 1)
	new("UIGradient", { Parent = back, Rotation = 90, Color = ColorSequence.new(C.Top, C.Bot) })

	-- header: title, count, minimize and close
	local head = new("Frame", { Size = UDim2.new(1, 0, 0, HEAD_H), BackgroundTransparency = 1, ZIndex = 12 }, panel)
	new("TextLabel", {
		Text = "Creator Tools", Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = C.Hi,
		BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(16, 8), Size = UDim2.new(1, -100, 0, 18), ZIndex = 13,
	}, head)
	local headSub = new("TextLabel", {
		Text = "", Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = C.Lo,
		BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(16, 27), Size = UDim2.new(1, -100, 0, 14), ZIndex = 13,
	}, head)
	local function headBtn(text, xOff)
		local b = new("TextButton", {
			Text = text, Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = C.Hi, AutoButtonColor = false,
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, xOff, 0.5, 0), Size = UDim2.fromOffset(28, 28),
			BackgroundColor3 = C.Row, BackgroundTransparency = 0.1, ZIndex = 13,
		}, head)
		corner(b, 14)
		return b
	end
	local closeBtn = headBtn("×", -10)
	local minBtn = headBtn("–", -44)
	new("Frame", {
		Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.88, BorderSizePixel = 0, ZIndex = 12,
	}, head)

	local body = new("ScrollingFrame", {
		Name = "Body", Position = UDim2.fromOffset(0, HEAD_H), Size = UDim2.new(1, 0, 1, -HEAD_H),
		BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = C.Mid,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 12,
	}, panel)
	new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, body)
	new("UIPadding", {
		PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 12),
		PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 10),
	}, body)

	local function chip(parent, text, xOff, w)
		local b = new("TextButton", {
			Text = text, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.Hi, AutoButtonColor = false,
			TextTruncate = Enum.TextTruncate.AtEnd, AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, xOff, 0.5, 0), Size = UDim2.fromOffset(w, 24),
			BackgroundColor3 = C.Chip, BackgroundTransparency = 0, ZIndex = 15,
		}, parent)
		corner(b, 7)
		return b
	end

	local function rowFrame(parent, text, rightPad, h)
		local row = new("Frame", {
			Size = UDim2.new(1, 0, 0, h or ROW_H), BackgroundColor3 = C.Row, BackgroundTransparency = 0.05,
			BorderSizePixel = 0, LayoutOrder = nextOrder(), ZIndex = 13,
		}, parent)
		corner(row, 9)
		if text then
			new("TextLabel", {
				Text = text, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.Hi,
				TextTruncate = Enum.TextTruncate.AtEnd, BackgroundTransparency = 1,
				TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(12, 0),
				Size = UDim2.new(1, -rightPad, 1, 0), ZIndex = 14,
			}, row)
		end
		return row
	end

	local function toggleRow(parent, f)
		local row = rowFrame(parent, f.label, 70)
		local sw = new("TextButton", {
			Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
			Size = UDim2.fromOffset(42, 22), BackgroundColor3 = C.Chip, ZIndex = 15,
		}, row)
		corner(sw, 11)
		local knob = new("Frame", {
			Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0),
			BackgroundColor3 = C.Hi, BorderSizePixel = 0, ZIndex = 16,
		}, sw)
		corner(knob, 8)
		local function paint()
			local on = f.get() and true or false
			sw.BackgroundColor3 = on and C.Hi or C.Chip
			knob.BackgroundColor3 = on and C.Ink or C.Hi
			knob.Position = on and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
		end
		sw.Activated:Connect(function()
			f.set(not (f.get() and true or false))
			paint()
		end)
		refreshers[#refreshers + 1] = paint
		paint()
	end

	local function sliderRow(parent, f)
		local o = f.opts or { min = 0, max = 1, step = 1 }
		local step = o.step or 1
		local fmt = step < 1 and "%.2f" or "%d"
		local row = rowFrame(parent, nil, 0, 46)
		new("TextLabel", {
			Text = f.label, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.Hi,
			TextTruncate = Enum.TextTruncate.AtEnd, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -80, 0, 16), ZIndex = 14,
		}, row)
		local valueL = new("TextLabel", {
			Text = "", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.Mid, BackgroundTransparency = 1,
			TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -12, 0, 6), Size = UDim2.fromOffset(60, 16), ZIndex = 14,
		}, row)
		local hit = new("TextButton", {
			Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
			Position = UDim2.fromOffset(12, 28), Size = UDim2.new(1, -24, 0, 12), ZIndex = 15,
		}, row)
		local bar = new("Frame", {
			BackgroundColor3 = C.Chip, BorderSizePixel = 0, Position = UDim2.new(0, 0, 0.5, -2),
			Size = UDim2.new(1, 0, 0, 4), ZIndex = 15,
		}, hit)
		corner(bar, 2)
		local fill = new("Frame", {
			BackgroundColor3 = C.Hi, BorderSizePixel = 0, Size = UDim2.fromScale(0, 1), ZIndex = 16,
		}, bar)
		corner(fill, 2)
		local knob = new("Frame", {
			BackgroundColor3 = C.Hi, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(12, 12), ZIndex = 17,
		}, bar)
		corner(knob, 6)

		local function paint()
			local cur = f.get() or o.min
			local p = math.clamp((cur - o.min) / math.max(o.max - o.min, 1e-6), 0, 1)
			fill.Size = UDim2.fromScale(p, 1)
			knob.Position = UDim2.fromScale(p, 0.5)
			valueL.Text = string.format(fmt, cur)
		end
		local function setFrom(x)
			local rel = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
			local nv = math.floor((o.min + rel * (o.max - o.min)) / step + 0.5) * step
			f.set(math.clamp(nv, o.min, o.max))
			paint()
		end
		hit.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				body.ScrollingEnabled = false
				activeDrag = setFrom
				setFrom(input.Position.X)
			end
		end)
		refreshers[#refreshers + 1] = paint
		paint()
	end

	local function cycleRow(parent, f)
		local opts = (f.opts and f.opts.options) or {}
		local row = rowFrame(parent, f.label, 124)
		local b = chip(row, "", -12, 100)
		local function paint()
			b.Text = tostring(f.get() or "")
		end
		b.Activated:Connect(function()
			if #opts == 0 then return end
			local idx = table.find(opts, f.get()) or 0
			f.set(opts[idx % #opts + 1])
			paint()
		end)
		refreshers[#refreshers + 1] = paint
		paint()
	end

	local function buttonRow(parent, f)
		local row = rowFrame(parent, f.label, 110)
		local b = chip(row, "Run", -12, 84)
		b.BackgroundColor3 = C.Hi
		b.TextColor3 = C.Ink
		b.Activated:Connect(function() f.set() end)
	end

	local function inputRow(parent, f)
		local row = rowFrame(parent, f.label, 146)
		local box = new("TextBox", {
			Text = "", ClearTextOnFocus = false, Font = Enum.Font.GothamMedium, TextSize = 12,
			TextColor3 = C.Hi, PlaceholderColor3 = C.Lo, AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(122, 24),
			BackgroundColor3 = C.Chip, BorderSizePixel = 0, ZIndex = 15,
		}, row)
		corner(box, 7)
		local function paint()
			if not box:IsFocused() then box.Text = tostring(f.get() or "") end
		end
		box.FocusLost:Connect(function() f.set(box.Text) end)
		refreshers[#refreshers + 1] = paint
		paint()
	end

	local function addRowFor(f, parent)
		if f.kind == "toggle" then toggleRow(parent, f)
		elseif f.kind == "slider" then sliderRow(parent, f)
		elseif f.kind == "cycle" then cycleRow(parent, f)
		elseif f.kind == "button" then buttonRow(parent, f)
		elseif f.kind == "input" then inputRow(parent, f)
		end
	end

	-- only the features of the allowed MMV tabs
	local function collect()
		local groups, total = {}, 0
		for _, n in ipairs(ALLOWED) do groups[n] = {} end
		for _, f in ipairs(Hop.features) do
			if ALLOWED_SET[f.page] and KIND_OK[f.kind] then
				table.insert(groups[f.page], f)
				total += 1
			end
		end
		return groups, total
	end

	local function buildRows()
		for _, child in ipairs(body:GetChildren()) do
			if child:IsA("GuiObject") then child:Destroy() end
		end
		refreshers = {}
		seq = 0
		local groups, total = collect()
		local tabs = 0
		for _, name in ipairs(ALLOWED) do
			local items = groups[name]
			if #items > 0 then
				tabs += 1
				local wrap = new("Frame", {
					BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
					LayoutOrder = nextOrder(), ZIndex = 12,
				}, body)
				new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, wrap)

				local hdr = new("TextButton", {
					Text = "", AutoButtonColor = false, BackgroundColor3 = C.Head, BackgroundTransparency = 0.1,
					BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 30), LayoutOrder = 1, ZIndex = 13,
				}, wrap)
				corner(hdr, 8)
				new("TextLabel", {
					Text = string.upper(name), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.Hi,
					BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
					Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -100, 1, 0), ZIndex = 14,
				}, hdr)
				new("TextLabel", {
					Text = #items .. " features", Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.Lo,
					BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -30, 0.5, 0), Size = UDim2.fromOffset(90, 14), ZIndex = 14,
				}, hdr)
				local arrow = new("TextLabel", {
					Text = "–", Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = C.Hi, BackgroundTransparency = 1,
					AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(16, 18), ZIndex = 14,
				}, hdr)

				local list = new("Frame", {
					BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
					LayoutOrder = 2, ZIndex = 13,
				}, wrap)
				new("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, list)
				for _, f in ipairs(items) do addRowFor(f, list) end

				local open = true
				hdr.Activated:Connect(function()
					open = not open
					list.Visible = open
					arrow.Text = open and "–" or "+"
				end)
			end
		end
		if tabs == 0 then
			new("TextLabel", {
				Text = "No features loaded yet", Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.Lo,
				BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30), LayoutOrder = 1, ZIndex = 13,
			}, body)
		end
		headSub.Text = total .. " features  ·  " .. tabs .. " tabs"
		rowsBuilt = total
	end

	local function setSize(v)
		minimized = v
		body.Visible = not v
		local h = v and HEAD_H or PANEL_H
		panel.Size = UDim2.fromOffset(PANEL_W, h)
		shadow.Size = UDim2.fromOffset(PANEL_W + 44, h + 44)
	end

	local function showPanel(v)
		panelToken += 1
		local tok = panelToken
		if v then
			local _, total = collect()
			if total ~= rowsBuilt then buildRows() end
			for _, fn in ipairs(refreshers) do pcall(fn) end
			setSize(false)
			panel.Visible = true
			shadow.Visible = true
			fade(panel, { GroupTransparency = 0 })
			fade(shadow, { ImageTransparency = 0.55 })
		else
			fade(panel, { GroupTransparency = 1 })
			fade(shadow, { ImageTransparency = 1 })
			task.delay(0.2, function()
				if tok == panelToken then
					panel.Visible = false
					shadow.Visible = false
				end
			end)
		end
	end

	minBtn.Activated:Connect(function() setSize(not minimized) end)
	closeBtn.Activated:Connect(function() showPanel(false) end)
	starBtn.Activated:Connect(function() showPanel(not panel.Visible) end)

	-- slider dragging (global so the pointer can leave the bar)
	track(UserInputService.InputChanged:Connect(function(input)
		if activeDrag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			activeDrag(input.Position.X)
		end
	end))
	track(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			activeDrag = nil
			body.ScrollingEnabled = true
		end
	end))

	-- star visibility follows the Extras toggle (also after Load Config); live values refresh while open
	track(RunService.Heartbeat:Connect(function(dt)
		local on = Config.Extras.CreatorTools and true or false
		starBtn.Visible = on
		if not on then
			if panel.Visible then
				panelToken += 1
				panel.Visible = false
				shadow.Visible = false
				panel.GroupTransparency = 1
				shadow.ImageTransparency = 1
			end
			return
		end
		if not panel.Visible then return end
		acc += dt
		if acc < 0.25 then return end
		acc = 0
		local _, total = collect()
		if total ~= rowsBuilt then buildRows() end
		for _, fn in ipairs(refreshers) do pcall(fn) end
	end))

	-- the on/off switch lives in the MMV Extras tab
	addSection(pages.Extras, "Creator Tools")
	addToggle(pages.Extras, "Show Creator Tools Star", Config.Extras.CreatorTools, function(v)
		Config.Extras.CreatorTools = v
		starBtn.Visible = v
		if not v then showPanel(false) end
	end, "Extras.CreatorTools")
	Hop.note(pages.Extras, "Shows the star at the bottom-left. It opens a fixed Creator Tools panel with the ESP, Aim, Combat, Move and Extras features from SILO Games.")
end)() -- Creator Tools


ENV.ForgeMM2 = { Unload = unload, Config = Config, Features = Hop.features, Embedded = Hop.embedded }
task.defer(function() pcall(loadConfig, true) end)

------------------------------------------------------------------------
-- LOADING SCREEN
------------------------------------------------------------------------
function FN.runLoader()
	local rng = Random.new()
	local waited = os.clock()
	while not LogoReady and os.clock() - waited < 4 do task.wait(0.05) end

	-- Strict black / white / grey palette
	local INK   = Color3.fromRGB(245, 245, 245)
	local SILV  = Color3.fromRGB(185, 185, 185)
	local GREY  = Color3.fromRGB(130, 130, 130)
	local BLACK = Color3.fromRGB(0, 0, 0)
	local kp    = NumberSequenceKeypoint.new

	local alive, cleaned = true, false
	local conns = {}
	local loader, flash

	-- Depth-of-field blur behind the loader, removed again on exit
	local blur = Instance.new("BlurEffect")
	blur.Name, blur.Size = "ForgeLoadBlur", 0
	blur.Parent = Lighting
	TweenService:Create(blur, TweenInfo.new(0.5), { Size = 22 }):Play()

	local function cleanup()
		if cleaned then return end
		cleaned, alive = true, false
		for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
		pcall(function() blur:Destroy() end)
		if flash then pcall(function() flash:Destroy() end) end
		if loader then pcall(function() loader:Destroy() end) end
	end
	track({ Disconnect = cleanup })

	local ok, err = pcall(function()
		loader = new("CanvasGroup", {
			Name = "Loader", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
			GroupTransparency = 1, ZIndex = 100, BorderSizePixel = 0,
		}, Gui)
		local function isAlive() return alive and loader.Parent ~= nil end

		--// 1. Cinematic backdrop + vignette
		new("Frame", {
			Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(8, 8, 8),
			BackgroundTransparency = 0.1, BorderSizePixel = 0, ZIndex = 1,
		}, loader)

		local vig = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 2 }, loader)
		local function edge(anchor, pos, size, rot)
			local f = new("Frame", { AnchorPoint = anchor, Position = pos, Size = size, BackgroundColor3 = BLACK, BorderSizePixel = 0 }, vig)
			new("UIGradient", { Rotation = rot, Transparency = NumberSequence.new({ kp(0, 0.04), kp(0.45, 0.55), kp(1, 1) }) }, f)
		end
		edge(Vector2.new(0, 0), UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.32), 90)
		edge(Vector2.new(0, 1), UDim2.fromScale(0, 1), UDim2.fromScale(1, 0.32), 270)
		edge(Vector2.new(0, 0), UDim2.fromScale(0, 0), UDim2.fromScale(0.28, 1), 0)
		edge(Vector2.new(1, 0), UDim2.fromScale(1, 0), UDim2.fromScale(0.28, 1), 180)
		-- corner boosters make the falloff feel radial
		edge(Vector2.new(0, 0), UDim2.fromScale(0, 0), UDim2.fromScale(0.45, 0.45), 45)
		edge(Vector2.new(1, 0), UDim2.fromScale(1, 0), UDim2.fromScale(0.45, 0.45), 135)
		edge(Vector2.new(1, 1), UDim2.fromScale(1, 1), UDim2.fromScale(0.45, 0.45), 225)
		edge(Vector2.new(0, 1), UDim2.fromScale(0, 1), UDim2.fromScale(0.45, 0.45), 315)

		--// 2. Floating cyber-dust (28 glowing specks drifting up with a sine sway)
		local dust = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 3 }, loader)
		local specks = {}
		for i = 1, 28 do
			local f = new("Frame", {
				Size = UDim2.new(0, 4, 0, 4), BackgroundColor3 = (i % 2 == 0) and INK or SILV,
				BorderSizePixel = 0, BackgroundTransparency = 1,
			}, dust)
			if i % 3 ~= 0 then corner(f, 9999) end -- mix of round and square specks
			local glow = stroke(f, INK, 1, 2)
			specks[i] = {
				f = f, glow = glow, x = rng:NextNumber(), y = rng:NextNumber(), v = rng:NextNumber(0.025, 0.07),
				amp = rng:NextNumber(0.008, 0.03), freq = rng:NextNumber(0.6, 1.6), ph = rng:NextNumber(0, 6.28),
				base = rng:NextNumber(0.45, 0.9),
			}
		end
		local t0 = os.clock()
		conns[#conns + 1] = RunService.RenderStepped:Connect(function(dt)
			local t = os.clock() - t0
			for _, sp in ipairs(specks) do
				sp.y -= sp.v * dt
				if sp.y < -0.05 then sp.y, sp.x = 1.05, rng:NextNumber() end
				sp.f.Position = UDim2.fromScale(sp.x + math.sin(t * sp.freq + sp.ph) * sp.amp, sp.y)
				local fade = math.clamp(math.min(sp.y, 1 - sp.y) * 5, 0, 1) -- fades out at the top and bottom
				local twinkle = 0.75 + 0.25 * math.sin(t * 2.2 + sp.ph)
				local a = fade * twinkle
				sp.f.BackgroundTransparency = 1 - a * sp.base
				sp.glow.Transparency = 1 - a * 0.4
			end
		end)

		--// 3. Holographic core: counter-rotating rings + laser scanner
		local stage = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(420, 400), BackgroundTransparency = 1, ZIndex = 4,
		}, loader)
		new("UIScale", { Scale = baseScale }, stage)

		local core = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(210, 150),
			Size = UDim2.fromOffset(240, 240), BackgroundTransparency = 1,
		}, stage)
		local coreScale = new("UIScale", { Scale = 1 }, core)

		local function ring(scale, thickness, color, seconds, reverse)
			local fr = new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(scale, scale), BackgroundTransparency = 1,
			}, core)
			corner(fr, 9999)
			stroke(fr, color, 0.88, thickness) -- faint full track
			local st = stroke(fr, color, 0, thickness) -- bright arc that travels around it
			local grad = new("UIGradient", {
				Transparency = NumberSequence.new({ kp(0, 0), kp(0.3, 0.55), kp(0.55, 1), kp(0.86, 1), kp(1, 0.15) }),
			}, st)
			TweenService:Create(grad, TweenInfo.new(seconds, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1),
				{ Rotation = reverse and -360 or 360 }):Play()
		end
		ring(1, 3, INK, 4.2, false)      -- outer ring: bright white, clockwise
		ring(0.8, 2, GREY, 2.6, true)    -- inner ring: grey, counter-clockwise, faster

		-- Scanner: a laser line sweeping up and down inside a circular window
		local window = new("CanvasGroup", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.68, 0.68), BackgroundTransparency = 1,
		}, core)
		corner(window, 9999)
		local sweep = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.05),
			Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1,
		}, window)
		local glow = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = INK, BorderSizePixel = 0 }, sweep)
		new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ kp(0, 1), kp(0.5, 0.8), kp(1, 1) }) }, glow)
		local beam = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 0, 0, 2),
			BackgroundColor3 = INK, BorderSizePixel = 0,
		}, sweep)
		new("UIGradient", { Transparency = NumberSequence.new({ kp(0, 1), kp(0.5, 0), kp(1, 1) }) }, beam)
		TweenService:Create(sweep, TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			{ Position = UDim2.fromScale(0.5, 0.95) }):Play()

		--// 4. Logo with a breathing pulse and an occasional hologram flicker
		local logo = logoImage("ImageLabel", {
			BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(96, 96), ScaleType = Enum.ScaleType.Fit, ImageTransparency = 1, ZIndex = 5,
		}, core)
		local logoScale = new("UIScale", { Scale = 0.6 }, logo)
		tween(logo, 0.6, { ImageTransparency = 0 })
		tween(logoScale, 0.6, { Scale = 1 }, Enum.EasingStyle.Back)
		local breathe
		task.delay(0.7, function()
			if isAlive() then
				breathe = TweenService:Create(logoScale, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Scale = 1.07 })
				breathe:Play()
			end
		end)
		task.spawn(function()
			task.wait(1.2)
			while isAlive() do
				task.wait(rng:NextNumber(1.4, 3))
				for _ = 1, 3 do
					if not isAlive() then return end
					logo.ImageTransparency = rng:NextNumber(0.35, 0.7)
					task.wait(0.04)
					logo.ImageTransparency = 0
					task.wait(0.03)
				end
			end
		end)

		-- Tiny corner brackets frame the stage
		for _, c in ipairs({ { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } }) do
			for _, sz in ipairs({ UDim2.fromOffset(26, 2), UDim2.fromOffset(2, 26) }) do
				new("Frame", {
					AnchorPoint = Vector2.new(c[1], c[2]), Position = UDim2.fromScale(c[1], c[2]), Size = sz,
					BackgroundColor3 = INK, BackgroundTransparency = 0.5, BorderSizePixel = 0,
				}, stage)
			end
		end

		-- Status line (monospace) with hologram ghosts for the glitch effect
		local STATUS_Y = 292
		local function statusLabel(color, z)
			return new("TextLabel", {
				Text = "", Font = Enum.Font.Code, TextSize = 14, TextColor3 = color, BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, STATUS_Y), Size = UDim2.new(1, 0, 0, 18), ZIndex = z,
			}, stage)
		end
		local ghostA, ghostB = statusLabel(SILV, 1), statusLabel(GREY, 1)
		local status = statusLabel(INK, 2)
		ghostA.TextTransparency, ghostB.TextTransparency = 1, 1

		local GLYPHS = { "#", "%", "&", "@", "0", "1", "/", "\\", "|", "?", "<", ">", "=", "+" }
		local typeToken = 0
		local function showStatus(full)
			typeToken += 1
			local mine = typeToken
			task.spawn(function()
				for _ = 1, 7 do -- scramble + RGB-split style jitter
					if mine ~= typeToken or not isAlive() then return end
					local chars = {}
					for ch in full:gmatch(".") do
						chars[#chars + 1] = (ch ~= " " and rng:NextNumber() < 0.35) and GLYPHS[rng:NextInteger(1, #GLYPHS)] or ch
					end
					local scrambled = table.concat(chars)
					status.Text, ghostA.Text, ghostB.Text = scrambled, scrambled, scrambled
					local dx = rng:NextInteger(-4, 4)
					ghostA.Position = UDim2.new(0.5, dx, 0, STATUS_Y + rng:NextInteger(-1, 1))
					ghostB.Position = UDim2.new(0.5, -dx, 0, STATUS_Y + rng:NextInteger(-1, 1))
					ghostA.TextTransparency, ghostB.TextTransparency = 0.5, 0.7
					task.wait(0.035)
				end
				ghostA.TextTransparency, ghostB.TextTransparency = 1, 1
				ghostA.Position = UDim2.new(0.5, 0, 0, STATUS_Y)
				ghostB.Position = UDim2.new(0.5, 0, 0, STATUS_Y)
				status.Text, ghostA.Text, ghostB.Text = full, full, full
				status.MaxVisibleGraphemes = 0
				for i = 1, #full do
					if mine ~= typeToken or not isAlive() then return end
					status.MaxVisibleGraphemes = i
					task.wait(0.012)
				end
				status.MaxVisibleGraphemes = -1
			end)
		end

		-- Progress bar + live percentage
		local barBack = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 326), Size = UDim2.new(0.74, 0, 0, 3),
			BackgroundColor3 = Color3.fromRGB(35, 35, 35), BorderSizePixel = 0,
		}, stage)
		corner(barBack, 2)
		local barFill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = INK, BorderSizePixel = 0 }, barBack)
		corner(barFill, 2)
		stroke(barFill, INK, 0.7, 2)
		local percent = new("TextLabel", {
			Text = "0%", Font = Enum.Font.Code, TextSize = 11, TextColor3 = GREY, BackgroundTransparency = 1,
			Position = UDim2.fromOffset(0, 338), Size = UDim2.new(1, 0, 0, 14),
		}, stage)

		--// Intro
		tween(loader, 0.4, { GroupTransparency = 0 })
		task.wait(0.5)

		--// Boot sequence
		local PHASES = {
			{ 0,   "[INIT] Establishing secure memory hook..." },
			{ 35,  "[LOAD] Injecting Glassmorphism UI framework..." },
			{ 70,  "[SYNC] Mounting Role Odds & ESP modules..." },
			{ 100, "[SUCCESS] Welcome, operator." },
		}
		local phase, prog = 0, 0
		while prog < 100 and isAlive() do
			while phase < #PHASES and prog >= PHASES[phase + 1][1] do
				phase += 1
				showStatus(string.format("%d%% - %s", PHASES[phase][1], PHASES[phase][2]))
			end
			barFill.Size = UDim2.fromScale(prog / 100, 1)
			percent.Text = string.format("%d%%", math.floor(prog))
			local dt = RunService.RenderStepped:Wait()
			prog = math.min(100, prog + dt * (20 + 12 * math.abs(math.sin(prog * 0.13)))) -- ~4s with natural pacing
		end
		barFill.Size = UDim2.fromScale(1, 1)
		percent.Text = "100%"
		if phase < #PHASES then showStatus(string.format("%d%% - %s", PHASES[#PHASES][1], PHASES[#PHASES][2])) end
		task.wait(0.75)

		--// 5. Cinematic exit: light burst, core blows up, everything fades (0.4s), blur lifts, panel opens
		if breathe then breathe:Cancel() end
		flash = new("Frame", {
			Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1,
			ZIndex = 400, BorderSizePixel = 0,
		}, Gui)
		tween(flash, 0.08, { BackgroundTransparency = 0.2 })
		tween(coreScale, 0.4, { Scale = 2.8 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		tween(loader, 0.4, { GroupTransparency = 1 })
		tween(blur, 0.4, { Size = 0 })
		task.delay(0.08, function()
			if flash and flash.Parent then tween(flash, 0.32, { BackgroundTransparency = 1 }) end
		end)
		task.wait(0.12) -- the main panel pops open right after we return, while the last of the fade plays out
	end)

	if ok then
		task.delay(0.5, cleanup)
	else
		cleanup()
		error(err, 0)
	end
end

task.spawn(function()
	math.randomseed(tick() % 1 * 1e6)
	local ok, err = true, nil
	if not Hop.embedded then ok, err = pcall(FN.runLoader) end
	if not ok then warn("[Forge MM2] loader error:", err) end
	if Gui.Parent and not Hop.embedded then
		Mini.Visible = true
		setMenu(true)
	end
end)

task.delay(15, function()
	if Gui and Gui.Parent and not Main.Visible and not Hop.embedded then
		local l = Gui:FindFirstChild("Loader")
		if l then l:Destroy() end
		local lb = Lighting:FindFirstChild("ForgeLoadBlur")
		if lb then lb:Destroy() end
		Mini.Visible = true
		setMenu(true)
	end
end)


end, function(e) return tostring(e) .. "\n" .. tostring(debug.traceback()) end)

if not __ok then
	warn("[Forge MM2] failed to load:\n" .. tostring(__err))
	pcall(function()
		local sg = Instance.new("ScreenGui")
		sg.Name = "ForgeMM2Error"; sg.ResetOnSpawn = false; sg.DisplayOrder = 10000; sg.IgnoreGuiInset = true
		local parent
		local okh, h = pcall(function() return gethui and gethui() end)
		if okh and typeof(h) == "Instance" then parent = h end
		if not parent then
			local okc = pcall(function() sg.Parent = game:GetService("CoreGui") end)
			if okc and sg.Parent then parent = sg.Parent end
		end
		sg.Parent = parent or game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(0.9, 0, 0.5, 0); b.Position = UDim2.new(0.05, 0, 0.05, 0)
		b.BackgroundColor3 = Color3.fromRGB(20, 0, 0); b.BackgroundTransparency = 0.1
		b.TextColor3 = Color3.fromRGB(255, 120, 120); b.TextSize = 13; b.Font = Enum.Font.Code
		b.TextWrapped = true; b.TextXAlignment = Enum.TextXAlignment.Left; b.TextYAlignment = Enum.TextYAlignment.Top
		b.Text = "Forge MM2 failed to load (tap to close). Send this to Claude:\n\n" .. tostring(__err)
		b.Activated:Connect(function() sg:Destroy() end)
		b.Parent = sg
	end)
end
]==]},
    {Key = "BROOKHAVEN", Name = "BROOKHAVEN", Blurb = "Brookhaven RP",
     Source = [==[
do
	if not game:IsLoaded() then game.Loaded:Wait() end
	while not game:GetService("Players").LocalPlayer do task.wait() end
end

--// Brookhaven RP features for SILO GAMES.
--// The feature code below is the original Brookhaven module; this small adapter turns its
--// UI calls (UI.Toggle / UI.Button / UI.Input / UI.Slider / Grid ...) into SILO feature rows.
local ENV = (getgenv and getgenv()) or _G
if ENV.SILO_BROOKHAVEN and ENV.SILO_BROOKHAVEN.Unload then pcall(ENV.SILO_BROOKHAVEN.Unload) end

local Players         = game:GetService("Players")
local RunService      = game:GetService("RunService")
local Lighting        = game:GetService("Lighting")
local Workspace       = game:GetService("Workspace")
local TweenService    = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local StarterGui      = game:GetService("StarterGui")
local LP = Players.LocalPlayer
local function svc(n) return game:GetService(n) end

local Features, Cleanups = {}, {}
local function notify(msg)
	local f = ENV.SILO_NOTIFY
	if f then
		local ok = pcall(f, tostring(msg))
		if ok then return end
	end
	pcall(function() StarterGui:SetCore("SendNotification", {Title = "SILO", Text = tostring(msg), Duration = 3}) end)
end
local function addCleanup(fn) Cleanups[#Cleanups + 1] = fn end

local function makeCatTab(name)
	local tab = {}
	function tab.add(id, pill, full) return {id = id, cur = full} end
	return tab
end

local UI = {}
function UI.Header(p, text) p.cur = text end
function UI.Info(p, text)
	Features[#Features + 1] = {page = p.cur, kind = "info", label = text}
end
function UI.Button(p, text, fn)
	Features[#Features + 1] = {page = p.cur, kind = "button", label = text, set = function() task.spawn(fn) end}
end
function UI.Toggle(p, text, default, fn)
	local value, bound = default and true or false, nil
	Features[#Features + 1] = {page = p.cur, kind = "toggle", label = text,
		get = function() return value end,
		set = function(v) value = v and true or false; task.spawn(fn, value) end,
		bind = function(setter) bound = setter end}
	local obj = {}
	function obj.Set(v, silent)
		value = v and true or false
		if bound then pcall(bound, value) end
		if not silent then task.spawn(fn, value) end
	end
	function obj.Get() return value end
	return obj
end
function UI.Input(p, placeholder, btn, fn)
	local text = ""
	Features[#Features + 1] = {page = p.cur, kind = "input", label = btn, placeholder = placeholder,
		get = function() return text end,
		set = function(v) text = tostring(v or ""); task.spawn(fn, text) end}
end
function UI.Slider(p, text, min, max, default, fn)
	local value = default
	Features[#Features + 1] = {page = p.cur, kind = "slider", label = text, opts = {min = min, max = max, step = 1},
		get = function() return value end,
		set = function(v) value = math.clamp(math.floor((tonumber(v) or min) + 0.5), min, max); task.spawn(fn, value) end}
end
local function Grid(p, cols, items, toggleable)
	Features[#Features + 1] = {page = p.cur, kind = "grid", label = "", cols = cols, items = items, toggleable = toggleable}
end

local API = {Features = Features, Embedded = true}
function API.Unload()
	for _, fn in ipairs(Cleanups) do pcall(fn) end
	table.clear(Cleanups)
	if ENV.SILO_BROOKHAVEN == API then ENV.SILO_BROOKHAVEN = nil end
end
ENV.SILO_BROOKHAVEN = API
ENV.SILO_GAME_API = API

do
	local ok, err = pcall(function()
		local ReplicatedStorage = svc("ReplicatedStorage")
		local SoundService = svc("SoundService")
		local Debris = svc("Debris")

		local BHAlive = true
		local startTick = tick()
		local BHConns = setmetatable({}, {__mode = "k"}) -- weak: finished connections are collected, live ones get disconnected on unload
		local BHCreated = {} -- instances made by the shader pack, destroyed on unload
		local RealInstance = Instance
		local function BHHeartbeat(fn)
			local c = RunService.Heartbeat:Connect(fn)
			BHConns[c] = true
			return c
		end

		-- ---------- tab + categories ----------
		local BHTab = makeCatTab("Brookhaven")
		local function cat(id, pill, full)
			local p = BHTab.add(id, pill, full)
			UI.Header(p, full)
			return p
		end
		local pInfo   = cat("Info",     "Info",       "Information")
		local pShade  = cat("Shaders",  "Shaders",    "Shaders")
		local pFx     = cat("Effects",  "Effects",    "Avatar Effects / Fires / Smokes")
		local pAvatar = cat("Avatar",   "Avatar",     "Avatar")
		local pTroll  = cat("Troll",    "Troll",      "Troll Players / Anti Tools / Sign")
		local pProps  = cat("Props",    "Props",      "Props")
		local pName   = cat("NameBio",  "Name & Bio", "Name & Bio")
		local pMusic  = cat("Music",    "Music",      "Music")
		local pHouse  = cat("House",    "House",      "House")
		local pCars   = cat("Vehicles", "Vehicles",   "Vehicles")
		local pTools  = cat("Tools",    "Items",      "Items / Tools")
		local pTP     = cat("Teleports", "Teleports", "Teleports")

		-- ---------- state ----------
		local State = {
			Target = nil, SelectedEffect = nil, SelectedFire = "Green", FireEnabled = false, FireLoop = nil,
			SelectedFireColor = "White", SelectedSmokeColor = "White", SelectedSkin = nil, SelectedVehicle = nil,
			PlacaText = "", RGBSpeed = 3, CarSpeed = 200, CarTurbo = 11.3,
			LoopTP = false, NameRGB = false, BioRGB = false, NameBioRGB = false, BicycleRGB = false, RadioRGB = false,
			KillAllCars = false, AntiToolsSingle = false, AntiToolsAll = false, GarageLoop = false, ShadersOn = false,
			PropRGBConn = nil, OrbitConn = nil, SpectateConn = nil, HouseRGB = nil, HouseTextRGB = nil, Hack3dHouseText = nil, VehicleRGB = nil,
			CamOrigSubject = nil, CamOrigType = nil,
		}

		-- ---------- helpers ----------
		local function resolveTarget(name)
			name = tostring(name or "")
			if name == "" then return nil end
			local direct = Players:FindFirstChild(name)
			if direct then return direct end
			local q, best = name:lower(), nil
			for _, p in ipairs(Players:GetPlayers()) do
				local n, d = p.Name:lower(), p.DisplayName:lower()
				if n == q or d == q then return p end
				if not best and (n:sub(1, #q) == q or d:sub(1, #q) == q) then best = p end
			end
			return best
		end
		local function setTarget(text)
			local p = resolveTarget(text)
			if p then
				State.Target = p.Name
				notify("Target set to: " .. p.Name)
			else
				State.Target = nil
				notify("No player matches \"" .. tostring(text) .. "\"")
			end
		end

		local function fireRE(remote, ...)
			pcall(function(...)
				local r = ReplicatedStorage:WaitForChild("RE", 5)
				if r and r:FindFirstChild(remote) then r[remote]:FireServer(...) end
			end, ...)
		end
		local function invokeRE(remote, ...)
			pcall(function(...)
				local r = ReplicatedStorage:WaitForChild("RE", 5)
				if r and r:FindFirstChild(remote) then r[remote]:InvokeServer(...) end
			end, ...)
		end
		local function findPath(root, names)
			local cur = root
			for _, n in ipairs(names) do
				cur = cur and cur:FindFirstChild(n)
			end
			return cur
		end
		local function waitPath(root, names, t)
			local cur = root
			for _, n in ipairs(names) do
				cur = cur and cur:WaitForChild(n, t or 5)
			end
			return cur
		end
		local function getRainbowColor(speed)
			return Color3.fromHSV(((tick() * (speed or 1)) % 5) / 5, 1, 1)
		end

		-- ---------- copy avatar ----------
		local function copyAvatar()
			local TPlayer = resolveTarget(State.Target)
			if not TPlayer then notify("No target selected.") return end
			if not TPlayer.Character then notify("Target has no character.") return end
			local LHumanoid = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
			local THumanoid = TPlayer.Character:FindFirstChildOfClass("Humanoid")
			if not (LHumanoid and THumanoid) then return end
			local Remotes = ReplicatedStorage:WaitForChild("Remotes", 10)
			if not Remotes then notify("Remotes folder not found.") return end

			local LDesc = LHumanoid:GetAppliedDescription()
			for _, acc in ipairs(LDesc:GetAccessories(true)) do
				if acc.AssetId and tonumber(acc.AssetId) then
					pcall(function() Remotes.Wear:InvokeServer(tonumber(acc.AssetId)) end)
					task.wait(0.2)
				end
			end
			if tonumber(LDesc.Shirt) then pcall(function() Remotes.Wear:InvokeServer(tonumber(LDesc.Shirt)) end) task.wait(0.2) end
			if tonumber(LDesc.Pants) then pcall(function() Remotes.Wear:InvokeServer(tonumber(LDesc.Pants)) end) task.wait(0.2) end
			if tonumber(LDesc.Face)  then pcall(function() Remotes.Wear:InvokeServer(tonumber(LDesc.Face))  end) task.wait(0.2) end

			local PDesc = THumanoid:GetAppliedDescription()
			local body = {PDesc.Torso, PDesc.RightArm, PDesc.LeftArm, PDesc.RightLeg, PDesc.LeftLeg, PDesc.Head}
			pcall(function() Remotes.ChangeCharacterBody:InvokeServer(body) end)
			task.wait(0.5)

			if tonumber(PDesc.Shirt) then pcall(function() Remotes.Wear:InvokeServer(tonumber(PDesc.Shirt)) end) task.wait(0.3) end
			if tonumber(PDesc.Pants) then pcall(function() Remotes.Wear:InvokeServer(tonumber(PDesc.Pants)) end) task.wait(0.3) end
			if tonumber(PDesc.Face)  then pcall(function() Remotes.Wear:InvokeServer(tonumber(PDesc.Face))  end) task.wait(0.3) end
			for _, v in ipairs(PDesc:GetAccessories(true)) do
				if v.AssetId and tonumber(v.AssetId) then
					pcall(function() Remotes.Wear:InvokeServer(tonumber(v.AssetId)) end)
					task.wait(0.3)
				end
			end
			local skin = TPlayer.Character:FindFirstChild("Body Colors")
			if skin then
				pcall(function() Remotes.ChangeBodyColor:FireServer(tostring(skin.HeadColor)) end)
				task.wait(0.3)
			end
			if tonumber(PDesc.IdleAnimation) then
				pcall(function() Remotes.Wear:InvokeServer(tonumber(PDesc.IdleAnimation)) end)
				task.wait(0.3)
			end
			local Bag = TPlayer:FindFirstChild("PlayersBag")
			if Bag then
				if Bag:FindFirstChild("RPName") and Bag.RPName.Value ~= "" then
					pcall(function() Remotes.RPNameText:FireServer("RolePlayName", Bag.RPName.Value) end) task.wait(0.3)
				end
				if Bag:FindFirstChild("RPBio") and Bag.RPBio.Value ~= "" then
					pcall(function() Remotes.RPNameText:FireServer("RolePlayBio", Bag.RPBio.Value) end) task.wait(0.3)
				end
				if Bag:FindFirstChild("RPNameColor") then
					pcall(function() Remotes.RPNameColor:FireServer("PickingRPNameColor", Bag.RPNameColor.Value) end) task.wait(0.3)
				end
				if Bag:FindFirstChild("RPBioColor") then
					pcall(function() Remotes.RPNameColor:FireServer("PickingRPBioColor", Bag.RPBioColor.Value) end) task.wait(0.3)
				end
			end
			notify("Avatar copied from " .. TPlayer.Name .. ".")
		end

		-- ---------- props ----------
		local function GetMyProps()
			local props = {}
			local wsCom = Workspace:FindFirstChild("WorkspaceCom")
			if not wsCom then return props end
			local myName = LP.Name
			for _, folder in ipairs(wsCom:GetChildren()) do
				for _, prop in ipairs(folder:GetChildren()) do
					if prop.Name:find(myName, 1, true) and prop:FindFirstChild("SetCurrentCFrame") then
						table.insert(props, prop)
					end
				end
			end
			return props
		end

		-- ---------- music ----------
		local function playMusic(id)
			id = tostring(id or "")
			fireRE("PlayerToolEvent", "ToolMusicText", id)
			fireRE("1Player1sHous1e", "PickHouseMusicText", id)
			fireRE("1Player1sCa1r", "PickingCarMusicText", id)
			fireRE("1NoMoto1rVehicle1s", "PickingScooterMusicText", id)
		end

		-- ---------- shaders (client-sided; every instance / loop / connection it makes is tracked and removed on unload) ----------
		local function enableShaders()
			local Instance = {new = function(...)
				local o = RealInstance.new(...)
				BHCreated[#BHCreated + 1] = o
				return o
			end}
			local player = LP
			local model = Workspace:FindFirstChild("Model")
	
			if model then
				local function setMat(obj)
					for _, c in pairs(obj:GetChildren()) do
						if c:IsA("BasePart") then c.Material = Enum.Material.Basalt
						elseif c:IsA("Model") or c:IsA("Folder") then setMat(c) end
					end
				end
				if model:FindFirstChild("001_SnowStreet") then setMat(model["001_SnowStreet"]) end
				if model:FindFirstChild("Street") then
					for _, o in pairs(model.Street:GetDescendants()) do
						if o:IsA("BasePart") then o.Material = Enum.Material.Basalt end
					end
				end
				for _, o in pairs(model:GetChildren()) do
					if o:IsA("BasePart") and (o.Name == "Sidewalk" or o.Name == "Wedge") and o.Material == Enum.Material.SmoothPlastic then
						o.Material = Enum.Material.Cobblestone
					end
				end
				model.ChildAdded:Connect(function(obj)
					if obj:IsA("BasePart") and (obj.Name == "Sidewalk" or obj.Name == "Wedge") and obj.Material == Enum.Material.SmoothPlastic then
						obj.Material = Enum.Material.Cobblestone
					end
				end)
			end
	
			local soundPart = Instance.new("Part")
			soundPart.Size = Vector3.new(1, 1, 1)
			soundPart.Transparency = 1
			soundPart.Anchored = true
			soundPart.CanCollide = false
			soundPart.Parent = Workspace
			local character = player.Character or player.CharacterAdded:Wait()
			local hrp = character:WaitForChild("HumanoidRootPart")
	
			local birdSound = Instance.new("Sound")
			birdSound.Name = "BirdsSound"
			birdSound.SoundId = "rbxassetid://1237969272"
			birdSound.Looped = true
			birdSound.Volume = 0.05
			birdSound.Parent = soundPart
	
			local wolfSound = Instance.new("Sound")
			wolfSound.SoundId = "rbxassetid://6654360741"
			wolfSound.Volume = 0.05
			wolfSound.Looped = false
			wolfSound.Parent = Workspace
	
			BHHeartbeat(function()
				if hrp and hrp.Parent then soundPart.Position = hrp.Position + Vector3.new(0, 10, 0) end
			end)
	
			local function isNight()
				local t = Lighting.ClockTime
				return (t >= 18 or t <= 6)
			end
			task.spawn(function()
				while BHAlive do
					if isNight() then
						if birdSound.IsPlaying then birdSound:Stop() end
						if wolfSound.IsPlaying then wolfSound:Stop() end
						wolfSound:Play()
					else
						if wolfSound.IsPlaying then wolfSound:Stop() end
						if not birdSound.IsPlaying then birdSound:Play() end
					end
					task.wait(20)
				end
			end)
	
			local fountainPart = Instance.new("Part")
			fountainPart.Anchored = true
			fountainPart.CanCollide = false
			fountainPart.Transparency = 1
			fountainPart.Size = Vector3.new(1, 1, 1)
			fountainPart.Position = Vector3.new(-27, 19, 15)
			fountainPart.Parent = Workspace
			local attachment = Instance.new("Attachment")
			attachment.Position = Vector3.new(-27, 19, 15)
			attachment.Parent = fountainPart
			local fountainSound = Instance.new("Sound")
			fountainSound.Name = "FountainSound"
			fountainSound.SoundId = "rbxassetid://4766793559"
			fountainSound.Looped = true
			fountainSound.Volume = 0.03
			fountainSound.EmitterSize = 10
			fountainSound.RollOffMode = Enum.RollOffMode.Linear
			fountainSound.MaxDistance = 100
			fountainSound.Parent = attachment
			fountainSound:Play()
	
			local customSound = Instance.new("Sound")
			customSound.Name = "MyCustomSound"
			customSound.SoundId = "rbxassetid://9048659736"
			customSound.Volume = 0.01
			customSound.Looped = true
			customSound.PlayOnRemove = false
			customSound.Parent = Workspace
			customSound:Play()
	
			local active = false
			local stars = {}
			local shootingStarsFolder = Instance.new("Folder", Workspace)
			shootingStarsFolder.Name = "ShootingStars"
			local STAR_COUNT = 300
			local SHOOTING_STAR_CHANCE = 0.3
			local SHOOTING_STAR_MAX = 12
			local shootingStarCooldown = 0.1
	
			local spaceSound = Instance.new("Sound", Workspace)
			spaceSound.SoundId = "rbxassetid://1843520836"
			spaceSound.Volume = 0.3
			spaceSound.Looped = true
			spaceSound.Name = "SpaceAmbience"
	
			local function createStar()
				local star = Instance.new("Part")
				local size = math.random(1, 3) * 0.5
				star.Size = Vector3.new(size, size, size)
				star.Position = Vector3.new(math.random(-1000, 1000), math.random(300, 700), math.random(-1000, 1000))
				star.Anchored = true
				star.CanCollide = false
				star.Material = Enum.Material.Neon
				local colors = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 255, 180), Color3.fromRGB(180, 200, 255) }
				star.Color = colors[math.random(1, #colors)]
				star.Name = "Star"
				star.Parent = Workspace
				local light = Instance.new("PointLight", star)
				light.Brightness = 2 + math.random() * 1.5
				light.Range = 12
				task.spawn(function()
					while star.Parent and active do
						star.Transparency = 0.2 + math.sin(tick() * math.random(2, 5)) * 0.2
						RunService.Heartbeat:Wait()
					end
					if star.Parent then star:Destroy() end
				end)
				table.insert(stars, star)
			end
	
			local function createShootingStar()
				if not active then return end
				local startPos = Vector3.new(math.random(-1000, 1000), math.random(350, 600), math.random(-1000, 1000))
				local dir = Vector3.new(math.random(-1, 1), math.random(-0.1, 0.1), math.random(-1, 1)).Unit
				local speed = math.random(350, 550)
				local isFire = math.random() <= SHOOTING_STAR_CHANCE
				local color = isFire and Color3.fromRGB(255, 50, 50) or Color3.fromRGB(255, 255, 220)
				local trailColor = isFire and ColorSequence.new(Color3.fromRGB(255, 120, 0), Color3.fromRGB(255, 230, 50))
					or ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 255, 180))
				local star = Instance.new("Part")
				star.Size = Vector3.new(0.5, 0.5, 3)
				star.Position = startPos
				star.Anchored = true
				star.CanCollide = false
				star.Material = Enum.Material.Neon
				star.Color = color
				star.Name = "ShootingStar"
				star.Parent = shootingStarsFolder
				local att0 = Instance.new("Attachment", star)
				local att1 = Instance.new("Attachment", star)
				att1.Position = Vector3.new(0, 0, -3)
				local trail = Instance.new("Trail", star)
				trail.Attachment0 = att0
				trail.Attachment1 = att1
				trail.Lifetime = 0.35
				trail.Color = trailColor
				trail.LightEmission = 1
				trail.WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) })
				local light = Instance.new("PointLight", star)
				light.Brightness = isFire and 12 or 7
				light.Range = 35
				light.Color = color
				if isFire then
					local fire = Instance.new("Fire", star)
					fire.Heat = 15
					fire.Size = 3.5
					fire.Color = Color3.fromRGB(255, 110, 0)
					fire.SecondaryColor = Color3.fromRGB(255, 210, 0)
				end
				local lifetime = math.random(1, 1.5)
				local timePassed = 0
				local conn
				conn = BHHeartbeat(function(dt)
					if not active then conn:Disconnect(); if star.Parent then star:Destroy() end; return end
					timePassed = timePassed + dt
					if timePassed >= lifetime then conn:Disconnect(); if star.Parent then star:Destroy() end; return end
					local curve = math.sin(timePassed * 20) * 0.5
					star.Position = star.Position + (dir + Vector3.new(0, curve, 0)).Unit * speed * dt
				end)
				Debris:AddItem(star, 4)
			end
	
			local function updateSky()
				local hour = Lighting.ClockTime
				local shouldBeActive = hour >= 18 or hour < 6
				if shouldBeActive and not active then
					active = true
					Lighting.FogColor = Color3.fromRGB(10, 10, 30)
					Lighting.FogEnd = 5000
					Lighting.Brightness = 2
					for _, s in ipairs(stars) do if s and s.Parent then s:Destroy() end end
					stars = {}
					for _, p in ipairs(shootingStarsFolder:GetChildren()) do p:Destroy() end
					for _ = 1, STAR_COUNT do createStar() end
					spaceSound:Play()
				elseif not shouldBeActive and active then
					active = false
					for _, s in ipairs(stars) do if s and s.Parent then s:Destroy() end end
					stars = {}
					for _, p in ipairs(shootingStarsFolder:GetChildren()) do p:Destroy() end
					spaceSound:Stop()
					Lighting.FogColor = Color3.fromRGB(192, 192, 192)
					Lighting.FogEnd = 100000
					Lighting.Brightness = 2
				end
			end
	
			task.spawn(function()
				while BHAlive do
					if active then
						for _ = 1, SHOOTING_STAR_MAX do
							createShootingStar()
							task.wait(shootingStarCooldown)
						end
					else task.wait(1) end
				end
			end)
			task.spawn(function() while BHAlive do updateSky(); task.wait(1) end end)
	
			local rainFolder = Instance.new("Folder", Workspace)
			rainFolder.Name = "FakeRain"
			local isRaining = false
	
			local birds = Instance.new("Sound", SoundService)
			birds.SoundId = "rbxassetid://9111139882"
			birds.Volume = 0.2
			birds.Looped = true
			birds:Play()
	
			local rainSound = Instance.new("Sound", SoundService)
			rainSound.SoundId = "rbxassetid://9118823106"
			rainSound.Volume = 0.3
			rainSound.Looped = true
			rainSound:Play()
	
			local thunder = Instance.new("Sound", SoundService)
			thunder.SoundId = "rbxassetid://9120018695"
			thunder.Volume = 0.4
	
			local function updateBirdSound() birds.Volume = isRaining and 0 or 0.2 end
	
			local function spawnRain()
				isRaining = true
				updateBirdSound()
				for _ = 1, 120 do
					local drop = Instance.new("Part")
					drop.Size = Vector3.new(0.1, 2, 0.1)
					drop.Anchored = true
					drop.CanCollide = false
					drop.Material = Enum.Material.Glass
					drop.Transparency = 0.5
					drop.Color = Color3.fromRGB(160, 160, 255)
					drop.Position = Vector3.new(math.random(-150, 150), 100, math.random(-150, 150))
					drop.Parent = rainFolder
					TweenService:Create(drop, TweenInfo.new(1), { Position = drop.Position - Vector3.new(0, 60, 0) }):Play()
					Debris:AddItem(drop, 1.5)
				end
				task.wait(1.5)
				isRaining = false
				updateBirdSound()
			end
	
			local function lightningStrike()
				local flash = Instance.new("Part")
				flash.Size = Vector3.new(1, 1000, 1)
				flash.Anchored = true
				flash.CanCollide = false
				flash.Transparency = 0.4
				flash.Material = Enum.Material.Neon
				flash.Color = Color3.new(1, 1, 1)
				flash.Position = Vector3.new(math.random(-100, 100), 500, math.random(-100, 100))
				flash.Parent = Workspace
				Lighting.Brightness = Lighting.Brightness + 1.5
				thunder:Play()
				task.wait(0.1)
				Lighting.Brightness = Lighting.Brightness - 1.5
				flash:Destroy()
			end
	
			for _, part in pairs(Workspace:GetDescendants()) do
				if part:IsA("BasePart") and part.Material == Enum.Material.SmoothPlastic then
					part.Reflectance = 0.25
				end
			end
	
			task.spawn(function()
				while BHAlive do
					spawnRain()
					if math.random() < 0.2 then lightningStrike() end
					task.wait(1)
				end
			end)
	
			Lighting.Brightness = 2
			Lighting.GlobalShadows = true
			Lighting.OutdoorAmbient = Color3.fromRGB(70, 70, 70)
			Lighting.FogColor = Color3.fromRGB(120, 130, 140)
			Lighting.FogStart = 80
			Lighting.FogEnd = 600
			Lighting.EnvironmentSpecularScale = 1
			Lighting.EnvironmentDiffuseScale = 0.5
	
			local sky = Instance.new("Sky")
			sky.SkyboxBk = "rbxassetid://159454299"
			sky.SkyboxDn = "rbxassetid://159454296"
			sky.SkyboxFt = "rbxassetid://159454293"
			sky.SkyboxLf = "rbxassetid://159454286"
			sky.SkyboxRt = "rbxassetid://159454300"
			sky.SkyboxUp = "rbxassetid://159454304"
			sky.Parent = Lighting
	
			local color = Instance.new("ColorCorrectionEffect", Lighting)
			color.Brightness = 0.03
			color.Contrast = 0.15
			color.Saturation = 0.05
			color.TintColor = Color3.fromRGB(255, 240, 220)
	
			local bloom = Instance.new("BloomEffect", Lighting)
			bloom.Intensity = 0.8
			bloom.Size = 56
			bloom.Threshold = 0.9
	
			local sunRays = Instance.new("SunRaysEffect", Lighting)
			sunRays.Intensity = 0.05
			sunRays.Spread = 0.8
	
			local blur = Instance.new("BlurEffect", Lighting)
			blur.Size = 0
		end

		local TOOLS_LIST = {
			{ "Glider",            "Glider" },
			{ "Cannon",            "Cannon" },
			{ "Golden Basketball", "GoldenBasketball" },
			{ "Water Balloon",     "Water Balloon", "Function" },
			{ "Egg Launcher",      "EggLauncher" },
			{ "Green Crystal",     "UraniumRod" },
			{ "Chainsaw",          "Chainsaw" },
			{ "Ski",               "Skis" },
			{ "Money Gun",         "MoneyGun" },
			{ "Snowboard",         "Snowboard" },
		}

		local TELEPORTS = {
			{ "Hotel",                 CFrame.new(192, 4, 272) },
			{ "Urban Center",          CFrame.new(136, 4, 117) },
			{ "Criminal Area",         CFrame.new(-119, -28, 235) },
			{ "Abandoned House",       CFrame.new(986, 4, 63) },
			{ "Agency Portal",         CFrame.new(672, 4, -296) },
			{ "Hideout",               CFrame.new(505, -75, 143) },
			{ "School",                CFrame.new(-312, 4, 211) },
			{ "Burger Barn",           CFrame.new(161, 8, 52) },
			{ "Starting Point",        CFrame.new(-26, 4, -23) },
			{ "Main Arch",             CFrame.new(-589, 141, -59) },
			{ "Hospital",              CFrame.new(-309, 4, 71) },
			{ "Agency Base",           CFrame.new(179, 4, -464) },
			{ "Hidden Workshop Place", CFrame.new(0, 4, -495) },
			{ "Secret Place",          CFrame.new(-343, 4, -613) },
			{ "Isolated Island",       CFrame.new(-1925, 23, 127) },
			{ "Hotel Square",          CFrame.new(182, 4, 150) },
			{ "Climb Mountain",        CFrame.new(-670, 251, 765) },
			{ "Main Bank",             CFrame.new(2.28, 4.65, 254.58) },
			{ "Clothing Store",        CFrame.new(-46.15, 4.65, 253.20) },
			{ "Veterinary",            CFrame.new(-88.48, 22.05, 262.34) },
			{ "Dental Clinic",         CFrame.new(-53.58, 22.15, 265.61) },
			{ "Coffee",                CFrame.new(-97.12, 4.65, 254.99) },
		}

		local EFFECTS = {
			{ name = "Yellow Hearts",       id = "18635672195", code = "001HeartsYellow" },
			{ name = "Green Hearts",        id = "18635727693", code = "002HeartsGreen" },
			{ name = "Blue Hearts",         id = "18635732186", code = "003HeartsBlue" },
			{ name = "Purple Hearts",       id = "18635723426", code = "004HeartsPurple" },
			{ name = "Pink Hearts",         id = "18635726250", code = "005HeartsPink" },
			{ name = "Red Hearts",          id = "18635729673", code = "006HeartsRed" },
			{ name = "Orange Dots",         id = "18637252424", code = "010DotsOrange" },
			{ name = "Yellow Dots",         id = "18637263004", code = "011DotsYellow" },
			{ name = "Green Dots",          id = "18637265264", code = "013DotsGreen" },
			{ name = "Blue Dots",           id = "18637256859", code = "014DotsBlue" },
			{ name = "Purple Dots",         id = "18637261058", code = "015DotsPurple" },
			{ name = "Pink Dots",           id = "18637259328", code = "016DotsPink" },
			{ name = "Red Dots",            id = "18637267290", code = "017DotsRed" },
			{ name = "White Twinkle",       id = "18637115654", code = "020TwinkleWhite" },
			{ name = "Yellow Twinkle",      id = "18637118923", code = "021TwinkleYellow" },
			{ name = "Green Twinkle",       id = "18637151114", code = "022TwinkleGreen" },
			{ name = "Purple Twinkle",      id = "18637153880", code = "023TwinklePurple" },
			{ name = "Pink Twinkle",        id = "18637157071", code = "024TwinklePink" },
			{ name = "Red Twinkle",         id = "18637155247", code = "025TwinkleRed" },
			{ name = "White Fire",          id = "18637074370", code = "030FireWhite" },
			{ name = "Orange Fire",         id = "18637025451", code = "031FireOrange" },
			{ name = "Green Fire",          id = "18637078598", code = "032FireGreen" },
			{ name = "Blue Fire",           id = "18637076370", code = "033FireBlue" },
			{ name = "Purple Fire",         id = "18637070174", code = "034FirePurple" },
			{ name = "Black Fire",          id = "18637072603", code = "035FireBlack" },
			{ name = "Small Yellow Hearts", id = "18637339451", code = "040SmallHeartsYellow" },
			{ name = "Small Green Hearts",  id = "18637337576", code = "041SmallHeartsGreen" },
			{ name = "Small Blue Hearts",   id = "18637345162", code = "042SmallHeartsBlue" },
			{ name = "Small Purple Hearts", id = "18637335865", code = "043SmallHeartsPurple" },
			{ name = "Small Pink Hearts",   id = "18637343416", code = "044SmallHeartsPink" },
			{ name = "Small Red Hearts",    id = "18637341847", code = "045SmallHeartsRed" },
			{ name = "White Sparks",        id = "18637383085", code = "050SparksWhite" },
			{ name = "Green Sparks",        id = "18637385236", code = "051SparksGreen" },
			{ name = "Blue Sparks",         id = "18637386856", code = "052SparksBlue" },
			{ name = "Purple Sparks",       id = "18637442447", code = "053SparksPurple" },
			{ name = "Pink Sparks",         id = "18637445897", code = "054SparksPink" },
			{ name = "Red Sparks",          id = "18637447550", code = "055SparksRed" },
			{ name = "Green Bubbles",       id = "18637493072", code = "061BubbleGreen" },
			{ name = "Blue Bubbles",        id = "18637499282", code = "062BubbleBlue" },
			{ name = "Purple Bubbles",      id = "18637497343", code = "063BubblePurple" },
			{ name = "Red Bubbles",         id = "18637500927", code = "064BubbleRed" },
			{ name = "White Music",         id = "18637675173", code = "070MusicWhite" },
			{ name = "Green Music",         id = "18637677789", code = "071MusicGreen" },
			{ name = "Blue Music",          id = "18637680960", code = "072MusicBlue" },
			{ name = "Purple Music",        id = "18637679384", code = "073MusicPurple" },
			{ name = "Red Music",           id = "18637672698", code = "074MusicRed" },
			{ name = "White Smoke",         id = "18637791748", code = "080SmokeWhite" },
			{ name = "Yellow Smoke",        id = "18637800482", code = "081SmokeYellow" },
			{ name = "Orange Smoke",        id = "18637793920", code = "082SmokeOrange" },
			{ name = "Green Smoke",         id = "18637789299", code = "083SmokeGreen" },
			{ name = "Blue Smoke",          id = "18637803021", code = "084SmokeBlue" },
			{ name = "Purple Smoke",        id = "18637813360", code = "085SmokePurple" },
			{ name = "Red Smoke",           id = "18637796598", code = "086SmokeRed" },
			{ name = "Black Smoke",         id = "18637798529", code = "087SmokeBlack" },
			{ name = "White Star",          id = "18637942956", code = "090StarWhite" },
			{ name = "Orange Star",         id = "18637946172", code = "091StarOrange" },
			{ name = "Green Star",          id = "18637934500", code = "092StarGreen" },
			{ name = "Blue Star",           id = "18637940338", code = "093StarBlue" },
			{ name = "Purple Star",         id = "18637944796", code = "094StarPurple" },
			{ name = "Pink Star",           id = "18637947820", code = "095StarPink" },
			{ name = "Red Star",            id = "18637949457", code = "096StarRed" },
		}

		local MUSIC = {
			Forro = {
				{ name = "forro mt bom",           id = "106412079335663" },
				{ name = "memories",               id = "111551362636063" },
				{ name = "Passinho do barão",      id = "127786586963377" },
				{ name = "Bloquinho Macumbeira",   id = "138345050819224" },
				{ name = "eu já tava bem",         id = "93590122047380" },
				{ name = "PISEIRO ESTOURADO",      id = "133190351316780" },
				{ name = "forro ja cansou",        id = "74812784884330" },
				{ name = "GRELO E O FE",           id = "72200166265935" },
				{ name = "lembro ate hoje",        id = "71531533552899" },
				{ name = "escolha certa",          id = "107088620814881" },
				{ name = "forro da rezenha",       id = "120973520531216" },
				{ name = "forro dudu",             id = "74404168179733" },
				{ name = "forro sao joao",         id = "106364874935196" },
				{ name = "forro engraçado paia",   id = "76524290482399" },
				{ name = "100% forro vaquejada",   id = "92295159623916" },
				{ name = "PASTOR MIRIM E A LÍNGUA DOS ANJOS", id = "71153532555470" },
				{ name = "PARA NÃO ESQUECER QUEM SOMOS", id = "88937498361674" },
				{ name = "Uno zero",               id = "112959083808887" },
				{ name = "Iate do neymar",         id = "135738534706063" },
				{ name = "Batidao na aldeia",      id = "79953696595578" },
			},
			Random = {
				{ name = "desca dai seu corno",    id = "119738878921996" },
				{ name = "GTA ESTOURADO",          id = "109337680029292" },
				{ name = "ANXIETY (Amapiano Re-fix)", id = "101483901475189" },
				{ name = "My body, my rules",      id = "127587901595282" },
				{ name = "Megalovania but its only the melodies", id = "104500091160463" },
				{ name = "androphono strikes back", id = "78312089943968" },
				{ name = "Bamm Bamm",              id = "128730685516895" },
				{ name = "longe de mais",          id = "124478512057763" },
				{ name = "Garoto de Copacabana",   id = "135648634110254" },
				{ name = "CELL!",                  id = "117634275895085" },
				{ name = "Boa vibe em Ubatuba",    id = "139059061493558" },
				{ name = "SLIP AWAY",              id = "126152928520174" },
				{ name = "Alone in Motion",        id = "122379348696948" },
				{ name = "Fade Away",              id = "81002139735874" },
				{ name = "Wounds & Wishes",        id = "109347979566607" },
				{ name = "Ascensão do Monarca",    id = "101864243033211" },
				{ name = "carro do ovo",           id = "3148329638" },
				{ name = "english bus",            id = "123268013026823" },
				{ name = "MIKU MIKU HATSUNE",      id = "112783541496955" },
				{ name = "Escalando a Seleção Brasileira para a Copa", id = "116546457407236" },
				{ name = "por supuesto deitei no seu sorriso", id = "8057071414" },
				{ name = "baile do cinga do 12",   id = "6514652603" },
				{ name = "let the word burn",      id = "72945904762370" },
			},
			Funk = {
				{ name = "Meu Hd Chei De Cp",      id = "118351471702293" },
				{ name = "157",                    id = "122488203955460" },
				{ name = "157 cafajeste",          id = "100162235063839" },
				{ name = "Terranova",              id = "82746224492420" },
				{ name = "Virtual Love",           id = "95504533309589" },
				{ name = "Insonia - Hungria",      id = "113039342592508" },
				{ name = "Spit In My Face",        id = "106869028772242" },
				{ name = "Fall Into The Sky",      id = "139748606209287" },
				{ name = "Nuts - Lil Peep",        id = "140637230317256" },
				{ name = "WingRiddenAngel - XXXtentacion", id = "78309234849039" },
				{ name = "I Don't wanna do this anymore", id = "119554282991865" },
				{ name = "MOONLIGHT - xxxtentacion", id = "99806916812608" },
				{ name = "Mega dos beats",         id = "112164486056611" },
				{ name = "eu tô apaixonado",       id = "89460438416730" },
				{ name = "quem não bafora nao transa", id = "125154299082694" },
				{ name = "sla",                    id = "134763052215450" },
				{ name = "tls",                    id = "126036553384258" },
				{ name = "hoje eu acordei",        id = "127870629973068" },
				{ name = "aquela sister",          id = "97708834121472" },
				{ name = "set mc mn funk",         id = "78631447496051" },
				{ name = "tô com o piru desgovernado", id = "115837046053738" },
				{ name = "eu tô doida pra te dar", id = "11505819302675" },
				{ name = "eu não sou gay",         id = "82816587043443" },
				{ name = "i like trains",          id = "94410505324605" },
				{ name = "quem gosta de bucetão",  id = "84434631780133" },
				{ name = "vai mamar o bonde",      id = "137888824649807" },
				{ name = "sla",                    id = "92524227941055" },
				{ name = "vem me fudendo",         id = "136574160308808" },
				{ name = "matar os policia e nossa meta", id = "72559750723073" },
				{ name = "AURA!",                  id = "112984167725214" },
				{ name = "Carnavel - mc mamãe",    id = "96934467275534" },
				{ name = "o sossego acabou",       id = "125354466627612" },
				{ name = "Uniao Flasco",           id = "81628621752701" },
				{ name = "ANALONG FUNK",           id = "112214814544629" },
				{ name = "LALALALA",               id = "107314654399868" },
				{ name = "BALINHA",                id = "112406825739796" },
				{ name = "Amor Hospitalar",        id = "96259351729049" },
				{ name = "Assobio Turbulento",     id = "88975584625558" },
				{ name = "Tentar",                 id = "131267110896054" },
				{ name = "FUNK NARUTO",            id = "89473100926016" },
				{ name = "eu gosto de tu fy",      id = "73937969824874" },
				{ name = "MACET 2 FUNK",           id = "97063553131882" },
				{ name = "Não Trate a Natalia mal", id = "76860168288557" },
				{ name = "ou ou ou",               id = "126196231406971" },
				{ name = "meca",                   id = "108226178439659" },
				{ name = "antares",                id = "122938948937941" },
				{ name = "Piranha Piranha",        id = "123238370098753" },
				{ name = "Batida do Tal Do Tbt",   id = "91007045451630" },
				{ name = "comeno uma prkinha",     id = "94214367115154" },
				{ name = "soca na danada",         id = "100337717591420" },
				{ name = "desce talarica",         id = "110363768678499" },
				{ name = "RITMADA DE VILAO",       id = "121405804171398" },
				{ name = "Paredao morcegao",       id = "138120757806690" },
				{ name = "Jogo",                   id = "73198805524530" },
				{ name = "BEM VINDO AO HELIPA",    id = "94672348312515" },
				{ name = "de sainha bem curtinha", id = "140655042547224" },
				{ name = "Ajoelha",                id = "127052251825619" },
				{ name = "Eu não nasci pra trabalhar", id = "95197852052116" },
				{ name = "BITCH!",                 id = "103288558732219" },
				{ name = "arabe funk",             id = "93451391025129" },
				{ name = "PUXANDO CBL",            id = "78631447496051" },
				{ name = "REBOLA",                 id = "121046655523341" },
				{ name = "JOGA NO PAI",            id = "128011871344522" },
				{ name = "RADINHO",                id = "139693447546059" },
				{ name = "ESTOURADAO",             id = "86839065790068" },
				{ name = "TIPO NINO",              id = "140336018782383" },
				{ name = "NINO PT2",               id = "97708834121472" },
				{ name = "EXCITADINHA?",           id = "110176270788146" },
				{ name = "BERIMBAU",               id = "77712236704085" },
				{ name = "NAT FUNK",               id = "107416893652681" },
				{ name = "MTG EXPLODE",            id = "81384105684889" },
				{ name = "envolvidão",             id = "127775034804421" },
				{ name = "RAIL GRIND ESTOURADOOO", id = "135958179501280" },
				{ name = "CLYXAL X NYT",           id = "100258273816054" },
				{ name = "SENTA E RBL",            id = "107513285979080" },
				{ name = "chairy",                 id = "130071638363509" },
				{ name = "Seu Pedreiro",           id = "116272171755349" },
				{ name = "fuga na viatura",        id = "131891110268352" },
				{ name = "funkphonk fumando verde", id = "112143944982807" },
				{ name = "que que sharke",         id = "129546408528391" },
				{ name = "pre treino",             id = "136869502216760" },
				{ name = "CVRL",                   id = "124244582950595" },
				{ name = "batida Brega Violino",   id = "99399643204701" },
				{ name = "Dança do Canguru",       id = "86876136192157" },
				{ name = "MONTAGEM ARABIANA",      id = "78076624091098" },
				{ name = "Manda o papo",           id = "132642647937688" },
				{ name = "Viver bem",              id = "82805460494325" },
				{ name = "Faixa estronda",         id = "121187736532042" },
				{ name = "Ritmo Pixelado",         id = "93928823862203" },
				{ name = "Viagem Sonora",          id = "79349174602261" },
				{ name = "Melodia Virtual",        id = "139147474886402" },
				{ name = "Melodia Serena",         id = "97011217688307" },
				{ name = "SENTA",                  id = "124085422276732" },
				{ name = "crazy-lol",              id = "106958630419629" },
				{ name = "V7",                     id = "80348640826643" },
				{ name = "UIUAH",                  id = "82894376737849" },
				{ name = "meta ritmo",             id = "110091098283354" },
				{ name = "CAPPUCCINO ASSASSINO (SPEDUP)", id = "132733033157915" },
				{ name = "haha",                   id = "122114766584918" },
				{ name = "Olha a Foto, Faz a Pose", id = "6696589252" },
			},
			Phonk = {
				{ name = "wyles",                  id = "85385155970460" },
				{ name = "Vai Que E No Vapor!",    id = "94845998956451" },
				{ name = "phonk kawai",            id = "91502410121438" },
				{ name = "querendo da a bucet@",   id = "72720721570850" },
				{ name = "vem no pocpoc",          id = "102333419023382" },
				{ name = "tatiu wim",              id = "122871512353520" },
				{ name = "novinha sapeca",         id = "111668097052966" },
				{ name = "novinha representa",     id = "93786060174790" },
				{ name = "phonk1",                 id = "77501611905348" },
				{ name = "phonk2",                 id = "126887144190812" },
				{ name = "phonk sarra",            id = "132436320685732" },
				{ name = "phonk3",                 id = "90323407842935" },
				{ name = "novinha dançapanpa",     id = "132245626038510" },
				{ name = "phonk sexoagreçivo",     id = "111995323199676" },
				{ name = "phonk4",                 id = "115016589376700" },
				{ name = "phonk5",                 id = "118740708757685" },
				{ name = "phonk6",                 id = "139435437308948" },
				{ name = "phonk chapaquente",      id = "109189438638906" },
				{ name = "phonk rajada",           id = "105126065014034" },
				{ name = "rede globo",             id = "138487820505005" },
				{ name = "phonk indiano",          id = "87968531262747" },
				{ name = "vapo do vapo",           id = "106317184644394" },
				{ name = "tutatatutata",           id = "112068892721408" },
				{ name = "phonk slower",           id = "122852029094656" },
				{ name = "phonk9",                 id = "91760524161503" },
				{ name = "phonk10",                id = "73140398421340" },
				{ name = "phonk11",                id = "137962454483542" },
				{ name = "phonk12",                id = "84733736048142" },
				{ name = "phonk13",                id = "106322173003761" },
				{ name = "phonk14",                id = "94604796823780" },
				{ name = "phonk15",                id = "118063577904953" },
				{ name = "phonk16",                id = "115567432786512" },
				{ name = "phonk toq",              id = "71304501822029" },
				{ name = "phonk hey",              id = "132218979961283" },
				{ name = "phonk17",                id = "102708912256857" },
				{ name = "phonk18",                id = "140642559093189" },
				{ name = "phonk neve",             id = "13530439660" },
				{ name = "phonk19",                id = "87863924786534" },
				{ name = "phonk20",                id = "133135085604736" },
				{ name = "phonk lento",            id = "97258811783169" },
				{ name = "phonk21",                id = "92308400487695" },
				{ name = "tipo wym",               id = "88064647826500" },
				{ name = "estouradassa1",          id = "92175624643620" },
				{ name = "estouradassa2",          id = "108099943758978" },
				{ name = "trem",                   id = "114608169341947" },
				{ name = "eoropa",                 id = "111346133543699" },
				{ name = "atimosphekika",          id = "77857496821844" },
				{ name = "phonk ALL THE TIME",     id = "123809083385992" },
				{ name = "Automotivo Blondie",     id = "74564219749776" },
				{ name = "MTG TU VAI SENTAR",      id = "115317874112657" },
				{ name = "Catuquanvan",            id = "88038595663211" },
				{ name = "F-D-1 (slowed)",         id = "124958445624871" },
				{ name = "Sucessagem",             id = "88551699463723" },
				{ name = "ILOVE phonksla",         id = "82148953715595" },
				{ name = "SPEED SLIDE",            id = "118959437310311" },
				{ name = "TOMA FUNK PHONK",        id = "126291069838831" },
				{ name = "PASSO BEM SOLTO X NEW JAZZ", id = "122706595087279" },
				{ name = "MONTAGEM BIONICA DIAMANTE", id = "122338822665007" },
				{ name = "BALA SELVAGEM!",         id = "96180057167470" },
				{ name = "COMO TU",                id = "86928685812280" },
				{ name = "MONTAGEM SOLAR TROPICANO (SPEED UP)", id = "116461681407294" },
				{ name = "MONTAGEM SOLAR TROPICANO (SLOWED)", id = "109308273341422" },
				{ name = "YO DE TI",               id = "125181345407169" },
				{ name = "Beauty (Phonk) Super sped up", id = "71123357599630" },
				{ name = "BRAZIL DO FUNK",         id = "133498554139200" },
				{ name = "FUNK DO RAVE 1.0",       id = "137135395010424" },
				{ name = "Portao Funk",            id = "70900514961735" },
				{ name = "FUTABA",                 id = "91834632690710" },
				{ name = "Melódica Explosão De Melodia", id = "98371771055411" },
				{ name = "HIPNOTIZA",              id = "117668905142866" },
				{ name = "CRISTAL NOTURNO",        id = "103695219371872" },
				{ name = "SKY HIGH",               id = "123517126955383" },
				{ name = "GOTH FUNK",              id = "97662362226511" },
				{ name = "SUBURBANA",              id = "139825057894568" },
				{ name = "STORYMODECOOL",          id = "87115976125426" },
				{ name = "KOBALT",                 id = "79381341943021" },
				{ name = "andante bacterial",      id = "105882833374061" },
				{ name = "ANGEL Speed Up",         id = "139593870988593" },
				{ name = "MALDITA",                id = "133814632960968" },
				{ name = "HIPNOTIZA v2",           id = "132015050363205" },
				{ name = "MIDZUKI speed up",       id = "129151948619922" },
				{ name = "CRISTAL",                id = "103445348511856" },
				{ name = "MONTAGEM DANCE RAT",     id = "112903678064836" },
				{ name = "505",                    id = "123731848829725" },
				{ name = "melodia de verão",       id = "118507373399694" },
			},
		}

		State.SelectedEffect = EFFECTS[1]

		local function giveTool(title, toolName, remoteType)
			if remoteType == "Function" then
				invokeRE("1Too1l", "PickingTools", toolName)
			else
				fireRE("1Playe1rTrigge1rEven1t", "AcceptedToolToServer", toolName, LP)
			end
			notify("Equipped: " .. title)
		end

		-- ---------- anti tools loop ----------
		local function startAntiToolsLoop(onlySingle)
			task.spawn(function()
				while BHAlive and ((onlySingle and State.AntiToolsSingle) or (not onlySingle and State.AntiToolsAll)) do
					local targets = onlySingle and {resolveTarget(State.Target)} or Players:GetPlayers()
					for _, t in ipairs(targets) do
						if t and t ~= LP and t.Character then
							local tool = t.Character:FindFirstChildOfClass("Tool")
							if tool then
								pcall(function()
									ReplicatedStorage.RE:FindFirstChild("1Playe1rTrigge1rEven1t"):FireServer("AcceptedToolToServer", tool.Name, t)
									ReplicatedStorage.RE:FindFirstChild("1Clea1rTool1s"):FireServer("ClearAllTools")
								end)
							end
						end
					end
					task.wait(0.01)
				end
			end)
		end

		-- ---------- vehicle helpers ----------
		local function vehiclesFolder() return Workspace:FindFirstChild("Vehicles") end
		-- sits in an empty car, then moves the whole car to `dest` (void if nil); returns true on success
		local function moveCar(car, dest, hrp, hum, originalPos)
			local seat = car:FindFirstChildWhichIsA("VehicleSeat", true)
			if not seat or seat.Occupant then return false end
			hrp.CFrame = seat.CFrame + Vector3.new(0, 5, 0)
			task.wait(0.1)
			seat:Sit(hum)
			task.wait(0.5)
			if hum.SeatPart ~= seat then return false end
			local body = car:FindFirstChild("Body", true) or car:FindFirstChild("Chassis", true)
			if body and body:IsA("BasePart") then car.PrimaryPart = car.PrimaryPart or body end
			if car.PrimaryPart then car:SetPrimaryPartCFrame(dest) end
			task.wait(0.1)
			hum.Sit = false
			task.wait(0.1)
			hrp.CFrame = CFrame.new(originalPos)
			return true
		end
		local function applyToAllCars(valueType, value)
			local n = 0
			local folder = vehiclesFolder()
			if folder then
				for _, v in pairs(folder:GetChildren()) do
					local seat = v:FindFirstChild("Seats") and v.Seats:FindFirstChild("VehicleSeat")
					if seat then
						local target = seat:FindFirstChild(valueType)
						if target and target.Value ~= nil then
							target.Value = value
							n = n + 1
						else
							pcall(function() seat[valueType] = value n = n + 1 end)
						end
					end
				end
			end
			notify(n .. " cars modified.")
		end

		-- ============================ INFO ============================
		UI.Info(pInfo, "These features only work inside Brookhaven RP. Remotes that don't exist in other games just fail silently.")
		UI.Button(pInfo, "Show Script Usage Time", function()
			local elapsed = math.floor(tick() - startTick)
			notify(string.format("Script Usage Time: %02d:%02d:%02d", math.floor(elapsed / 3600), math.floor((elapsed % 3600) / 60), elapsed % 60))
		end)
		UI.Button(pInfo, "Show Server Time", function()
			local secs = math.floor(Workspace.DistributedGameTime)
			notify(string.format("Time on Server: %02d:%02d:%02d", math.floor(secs / 3600), math.floor((secs % 3600) / 60), secs % 60))
		end)
		UI.Button(pInfo, "Rejoin Server", function()
			pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) end)
			notify("Rejoining...")
		end)

		-- ============================ SHADERS ============================
		UI.Info(pShade, "Type 1 (Client-Sided). Changes lighting, sky, rain, stars and ambience on your screen only. Unloading SILO removes what it added.")
		UI.Button(pShade, "Enable Shaders (Irreversible)", function()
			if State.ShadersOn then notify("Shaders already enabled.") return end
			State.ShadersOn = true
			notify("Enabling shaders...")
			local good, e = pcall(enableShaders)
			if good then notify("Shaders enabled!") else State.ShadersOn = false notify("Shaders failed: " .. tostring(e)) end
		end)

		-- ============================ EFFECTS / FIRES / SMOKES ============================
		UI.Header(pFx, "Gamepass - Avatar Effects")
		do
			local items = {}
			for _, e in ipairs(EFFECTS) do
				items[#items + 1] = {e.name, function()
					State.SelectedEffect = e
					notify("Selected effect: " .. e.name)
				end}
			end
			Grid(pFx, 4, items, true)
		end
		UI.Button(pFx, "Equip Selected Effect", function()
			if not State.SelectedEffect then notify("Select an effect first.") return end
			pcall(function() ReplicatedStorage.Remotes.ApplyEmmiter:InvokeServer(State.SelectedEffect.id, State.SelectedEffect.code) end)
			notify("Equipped: " .. State.SelectedEffect.name)
		end)

		UI.Header(pFx, "Fires")
		Grid(pFx, 4, {
			{"Red",    function() State.SelectedFire = "Red"    notify("Fire: Red") end},
			{"Purple", function() State.SelectedFire = "Purple" notify("Fire: Purple") end},
			{"Blue",   function() State.SelectedFire = "Blue"   notify("Fire: Blue") end},
			{"Green",  function() State.SelectedFire = "Green"  notify("Fire: Green") end},
		}, true)
		UI.Toggle(pFx, "Active Fire", false, function(value)
			State.FireEnabled = value
			local FIRE_TYPES = {
				Red    = {id = "18637500927", emitter = "064BubbleRed"},
				Purple = {id = "18637497343", emitter = "063BubblePurple"},
				Blue   = {id = "18637499282", emitter = "062BubbleBlue"},
				Green  = {id = "18637493072", emitter = "061BubbleGreen"},
			}
			if value then
				local data = FIRE_TYPES[State.SelectedFire]
				if data then
					pcall(function() ReplicatedStorage.Remotes.ApplyEmmiter:InvokeServer(data.id, data.emitter) end)
					task.wait(0.5)
					if State.FireLoop then pcall(task.cancel, State.FireLoop) end
					State.FireLoop = task.spawn(function()
						while BHAlive and State.FireEnabled do
							pcall(function()
								ReplicatedStorage.Remotes.SaveOutfit:InvokeServer(25, "Outfit 25")
								ReplicatedStorage.Remotes.LoadOutfit:InvokeServer(25)
							end)
							task.wait(0.1)
						end
					end)
				end
			else
				if State.FireLoop then pcall(task.cancel, State.FireLoop) State.FireLoop = nil end
			end
		end)

		UI.Header(pFx, "Fires and Smokes")
		Grid(pFx, 3, {
			{"White",  function() State.SelectedFireColor = "White"  notify("Fire color: White") end},
			{"Orange", function() State.SelectedFireColor = "Orange" notify("Fire color: Orange") end},
			{"Green",  function() State.SelectedFireColor = "Green"  notify("Fire color: Green") end},
			{"Blue",   function() State.SelectedFireColor = "Blue"   notify("Fire color: Blue") end},
			{"Purple", function() State.SelectedFireColor = "Purple" notify("Fire color: Purple") end},
			{"Black",  function() State.SelectedFireColor = "Black"  notify("Fire color: Black") end},
		}, true)
		UI.Button(pFx, "Equip Fire Color", function()
			local FIRE_COLORS = {
				White  = {id = "18637074370", code = "030FireWhite"},
				Orange = {id = "18637025451", code = "031FireOrange"},
				Green  = {id = "18637078598", code = "032FireGreen"},
				Blue   = {id = "18637076370", code = "033FireBlue"},
				Purple = {id = "18637070174", code = "034FirePurple"},
				Black  = {id = "18637072603", code = "035FireBlack"},
			}
			local c = FIRE_COLORS[State.SelectedFireColor or "White"]
			if c then
				pcall(function() ReplicatedStorage.Remotes.ApplyEmmiter:InvokeServer(c.id, c.code) end)
				notify("Equipped: " .. State.SelectedFireColor .. " Fire")
			end
		end)
		Grid(pFx, 4, {
			{"White",  function() State.SelectedSmokeColor = "White"  notify("Smoke color: White") end},
			{"Yellow", function() State.SelectedSmokeColor = "Yellow" notify("Smoke color: Yellow") end},
			{"Orange", function() State.SelectedSmokeColor = "Orange" notify("Smoke color: Orange") end},
			{"Green",  function() State.SelectedSmokeColor = "Green"  notify("Smoke color: Green") end},
			{"Blue",   function() State.SelectedSmokeColor = "Blue"   notify("Smoke color: Blue") end},
			{"Purple", function() State.SelectedSmokeColor = "Purple" notify("Smoke color: Purple") end},
			{"Red",    function() State.SelectedSmokeColor = "Red"    notify("Smoke color: Red") end},
			{"Black",  function() State.SelectedSmokeColor = "Black"  notify("Smoke color: Black") end},
		}, true)
		UI.Button(pFx, "Equip Smoke Color", function()
			local SMOKE_COLORS = {
				White  = {id = "18637791748", code = "080SmokeWhite"},
				Yellow = {id = "18637800482", code = "081SmokeYellow"},
				Orange = {id = "18637793920", code = "082SmokeOrange"},
				Green  = {id = "18637789299", code = "083SmokeGreen"},
				Blue   = {id = "18637803021", code = "084SmokeBlue"},
				Purple = {id = "18637813360", code = "085SmokePurple"},
				Red    = {id = "18637796598", code = "086SmokeRed"},
				Black  = {id = "18637798529", code = "087SmokeBlack"},
			}
			local c = SMOKE_COLORS[State.SelectedSmokeColor or "White"]
			if c then
				pcall(function() ReplicatedStorage.Remotes.ApplyEmmiter:InvokeServer(c.id, c.code) end)
				notify("Equipped: " .. State.SelectedSmokeColor .. " Smoke")
			end
		end)

		-- ============================ AVATAR ============================
		UI.Input(pAvatar, "Target player's username", "Select Target", function(text) setTarget(text) end)
		UI.Button(pAvatar, "Copy Avatar From Target", function() pcall(copyAvatar) end)
		UI.Header(pAvatar, "Required Heads")
		Grid(pAvatar, 3, {
			{"Headless Head",     function() State.SelectedSkin = "Headless Head"     notify("Selected: Headless Head") end},
			{"Korblox Blue Eye",  function() State.SelectedSkin = "Korblox Blue Eye"  notify("Selected: Korblox Blue Eye") end},
			{"Blaze Burner Head", function() State.SelectedSkin = "Blaze Burner Head" notify("Selected: Blaze Burner Head") end},
		}, true)
		UI.Button(pAvatar, "Change Skin", function()
			local SKINS = {["Headless Head"] = 134082579, ["Korblox Blue Eye"] = 16580493236, ["Blaze Burner Head"] = 3210773801}
			if not State.SelectedSkin or not SKINS[State.SelectedSkin] then notify("Select a skin first.") return end
			local id = SKINS[State.SelectedSkin]
			pcall(function() ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("ChangeCharacterBody"):InvokeServer({0, 0, 0, 0, 0, id}) end)
			notify("Skin changed to " .. State.SelectedSkin)
		end)

		-- ============================ TROLL PLAYERS ============================
		UI.Input(pTroll, "Target player's username", "Select Target", function(text) setTarget(text) end)
		local function restoreCamera()
			local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
			if h and Workspace.CurrentCamera then Workspace.CurrentCamera.CameraSubject = h end
		end
		UI.Toggle(pTroll, "Spectate Target", false, function(value)
			if State.SpectateConn then State.SpectateConn:Disconnect() State.SpectateConn = nil end
			if value then
				State.SpectateConn = RunService.Heartbeat:Connect(function()
					local t = resolveTarget(State.Target)
					local h = t and t.Character and t.Character:FindFirstChildOfClass("Humanoid")
					if h and Workspace.CurrentCamera then Workspace.CurrentCamera.CameraSubject = h end
				end)
			else
				restoreCamera()
			end
		end)
		UI.Button(pTroll, "Teleport To Target", function()
			local t = resolveTarget(State.Target)
			if not (t and t.Character) then notify("No valid target.") return end
			local myHRP, tHRP = root(), t.Character:FindFirstChild("HumanoidRootPart")
			if myHRP and tHRP then myHRP.CFrame = tHRP.CFrame * CFrame.new(0, 0, 3) end
		end)
		UI.Toggle(pTroll, "Loop Teleport To Player", false, function(state)
			State.LoopTP = state
			if not state then return end
			task.spawn(function()
				while BHAlive and State.LoopTP and State.Target do
					local t = resolveTarget(State.Target)
					local tHRP = t and t.Character and t.Character:FindFirstChild("HumanoidRootPart")
					local myHRP = root()
					if tHRP and myHRP then myHRP.CFrame = tHRP.CFrame end
					task.wait(0.02)
				end
			end)
		end)
		UI.Header(pTroll, "Anti Tools")
		UI.Toggle(pTroll, "Anti Tools (Single Target)", false, function(state)
			State.AntiToolsSingle = state
			if state then startAntiToolsLoop(true) end
		end)
		UI.Toggle(pTroll, "Anti Tools (ALL Players)", false, function(state)
			State.AntiToolsAll = state
			if state then startAntiToolsLoop(false) end
		end)
		UI.Header(pTroll, "Sign")
		UI.Input(pTroll, "Text to display on sign", "Save Text", function(value)
			State.PlacaText = value
			notify("Sign text set to: " .. value)
		end)
		UI.Button(pTroll, "Apply Sign Text To Everyone", function()
			local txt = State.PlacaText or ""
			for _, v in ipairs(Players:GetPlayers()) do
				if v.Character and v.Character:FindFirstChild("Sign") then
					pcall(function() v.Character:FindFirstChild("Sign").ToolSound:FireServer("Sign", "SignWords", txt) end)
				end
			end
			notify("Applied sign text to all players.")
		end)

		-- ============================ PROPS ============================
		UI.Toggle(pProps, "Prop RGB", false, function(value)
			if State.PropRGBConn then State.PropRGBConn:Disconnect() State.PropRGBConn = nil end
			if not value then return end
			State.PropRGBConn = RunService.Heartbeat:Connect(function()
				local color = Color3.fromHSV((tick() * 0.5) % 1, 1, 1)
				for _, prop in ipairs(GetMyProps()) do
					if prop.Parent and prop:FindFirstChild("ChangePropColor") then
						pcall(function() prop.ChangePropColor:InvokeServer(color) end)
					end
				end
				pcall(function()
					local r = findPath(LP, {"PlayerGui", "NoResetGUIHandler", "PropColorPicker", "SetColor"})
					if r then r:FireServer(color) end
				end)
			end)
		end)
		UI.Toggle(pProps, "Orbit Prop", false, function(value)
			if State.OrbitConn then State.OrbitConn:Disconnect() State.OrbitConn = nil end
			if not value then return end
			local speed, radius, heightOffset, angle = 2, 6, -3, 0
			State.OrbitConn = RunService.Heartbeat:Connect(function(delta)
				local rt = root()
				if not rt then return end
				local props = GetMyProps()
				if #props == 0 then return end
				angle = angle + delta * speed
				local spacing = (math.pi * 2) / #props
				for i, prop in ipairs(props) do
					if prop.Parent then
						local a = angle + i * spacing
						local pos = rt.Position + Vector3.new(math.cos(a) * radius, heightOffset, math.sin(a) * radius)
						local remote = prop:FindFirstChild("SetCurrentCFrame")
						if remote then pcall(function() remote:InvokeServer(CFrame.lookAt(pos, rt.Position)) end) end
					end
				end
			end)
		end)

		-- ============================ NAME & BIO ============================
		local RGB_LIST = {
			Color3.fromRGB(255, 0, 0), Color3.fromRGB(0, 255, 0), Color3.fromRGB(0, 0, 255),
			Color3.fromRGB(255, 255, 0), Color3.fromRGB(255, 0, 255), Color3.fromRGB(0, 255, 255),
			Color3.fromRGB(255, 165, 0), Color3.fromRGB(128, 0, 128), Color3.fromRGB(255, 20, 147),
		}
		UI.Slider(pName, "RGB Speed (1-5)", 1, 5, State.RGBSpeed, function(value)
			State.RGBSpeed = tonumber(value) or 1
		end, "", 1)
		UI.Toggle(pName, "Name + Bio RGB", false, function(state)
			State.NameBioRGB = state
			if not state then return end
			task.spawn(function()
				while BHAlive and State.NameBioRGB do
					local c = getRainbowColor(State.RGBSpeed)
					fireRE("1RPNam1eColo1r", "PickingRPNameColor", c)
					fireRE("1RPNam1eColo1r", "PickingRPBioColor", c)
					task.wait(0.03)
				end
			end)
		end)
		UI.Toggle(pName, "Name RGB", false, function(value)
			State.NameRGB = value
			if not value then return end
			task.spawn(function()
				while BHAlive and State.NameRGB do
					fireRE("1RPNam1eColo1r", "PickingRPNameColor", RGB_LIST[math.random(#RGB_LIST)])
					task.wait(0.1)
				end
			end)
		end)
		UI.Toggle(pName, "Bio RGB", false, function(value)
			State.BioRGB = value
			if not value then return end
			task.spawn(function()
				while BHAlive and State.BioRGB do
					fireRE("1RPNam1eColo1r", "PickingRPBioColor", RGB_LIST[math.random(#RGB_LIST)])
					task.wait(0.1)
				end
			end)
		end)
		UI.Toggle(pName, "Bicycle RGB", false, function(value)
			State.BicycleRGB = value
			if not value then return end
			task.spawn(function()
				while BHAlive and State.BicycleRGB do
					fireRE("1Player1sCa1r", "NoMotorColor", getRainbowColor(State.RGBSpeed))
					task.wait(0.1)
				end
			end)
		end)
		UI.Toggle(pName, "Radio RGB", false, function(state)
			State.RadioRGB = state
			if not state then return end
			task.spawn(function()
				while BHAlive and State.RadioRGB and LP.Character do
					local c = getRainbowColor(State.RGBSpeed)
					pcall(function()
						local r = findPath(LP, {"PlayerGui", "ToolGui", "ToolSettings", "Settings", "PropsColor", "SetColor"})
						if r then r:FireServer(c) end
					end)
					task.wait(0.03)
				end
			end)
		end)

		-- ============================ MUSIC ============================
		UI.Input(pMusic, "Music ID and press Enter", "Play Music ID", function(value)
			if value and value ~= "" then playMusic(value) end
		end)
		UI.Button(pMusic, "Stop All Music", function()
			playMusic("")
			notify("All music stopped.")
		end)
		local function addMusicGrid(title, list)
			local items = {}
			for _, entry in ipairs(list) do
				if entry.name ~= "" and entry.id ~= "" and entry.id ~= "4354908569" then
					items[#items + 1] = {entry.name, function() playMusic(entry.id) end}
				end
			end
			UI.Header(pMusic, title)
			Grid(pMusic, 3, items, false)
		end
		addMusicGrid("Forro", MUSIC.Forro)
		addMusicGrid("Random Music & Memes", MUSIC.Random)
		addMusicGrid("Funk", MUSIC.Funk)
		addMusicGrid("Phonk", MUSIC.Phonk)

		-- ============================ HOUSE ============================
		UI.Toggle(pHouse, "House RGB", false, function(value)
			if State.HouseRGB then State.HouseRGB:Disconnect() State.HouseRGB = nil end
			if not value then return end
			State.HouseRGB = RunService.RenderStepped:Connect(function()
				fireRE("1Player1sHous1e", "ColorPickHouse", Color3.fromHSV(math.random(), 1, 1))
			end)
		end)
		UI.Toggle(pHouse, "House Text RGB", false, function(value)
			if State.HouseTextRGB then State.HouseTextRGB:Disconnect() State.HouseTextRGB = nil end
			if not value then return end
			State.HouseTextRGB = RunService.RenderStepped:Connect(function()
				fireRE("1RPHous1eEven1tColo1r", "PickingBusinessNameColor", Color3.fromHSV(math.random(), 1, 1))
			end)
		end)
		UI.Toggle(pHouse, "Apply Glitched House Text", false, function(value)
			if State.Hack3dHouseText then State.Hack3dHouseText:Disconnect() State.Hack3dHouseText = nil end
			if not value then return end
			local lastUpdate, flag = 0, false
			local texts = {"Hello!", "Home Sweet Home", "Welcome", "Boom!!!", "Hi", "Come in!"}
			State.Hack3dHouseText = RunService.RenderStepped:Connect(function()
				if tick() - lastUpdate < 0.35 then return end
				lastUpdate = tick()
				flag = not flag
				fireRE("1RPHous1eEven1t", "BusinessName", texts[math.random(1, #texts)])
				fireRE("1RPHous1eEven1tColo1r", "PickingBusinessNameColor", flag and Color3.new(0, 0, 0) or Color3.new(0, 1, 0))
			end)
		end)
		UI.Button(pHouse, "Remove Ban From All Houses", function()
			local good, fail = 0, 0
			for i = 1, 37 do
				local b = Workspace:FindFirstChild("BannedBlock" .. i, true)
				if b then
					if pcall(function() b:Destroy() end) then good = good + 1 else fail = fail + 1 end
				end
			end
			for _, h in pairs(Workspace:GetDescendants()) do
				if h.Name:match("BannedBlock") then
					if pcall(function() h:Destroy() end) then good = good + 1 else fail = fail + 1 end
				end
			end
			if good > 0 then notify("Removed bans from " .. good .. " houses!") end
			if fail > 0 then notify("Failed to remove bans from " .. fail .. " houses.") end
			if good == 0 and fail == 0 then notify("No bans found to remove.") end
		end)
		UI.Toggle(pHouse, "Disable Prop Spawn (others)", false, function(value)
			pcall(function()
				local r = waitPath(Workspace, {"001_Lots", LP.Name .. "House", "HousePickedByPlayer", "HouseModel", "Permissions:SetPropPlacementBlockedForOthers"}, 5)
				if r then r:InvokeServer(value) else notify("House permissions not found (do you own a house?)") end
			end)
		end)
		UI.Button(pHouse, "Delete All Props (house)", function()
			pcall(function()
				local r = waitPath(Workspace, {"001_Lots", LP.Name .. "House", "HousePickedByPlayer", "HouseModel", "Permissions:ClearProps"}, 5)
				if r then r:InvokeServer() notify("Props cleared.") else notify("House permissions not found (do you own a house?)") end
			end)
		end)
		UI.Toggle(pHouse, "Loop Garage Door", false, function(value)
			State.GarageLoop = value
			if not value then return end
			task.spawn(function()
				while BHAlive and State.GarageLoop do
					fireRE("1Player1sHous1e", "GarageDoor")
					task.wait(7)
				end
			end)
		end)

		-- ============================ VEHICLES ============================
		UI.Input(pCars, "Car Speed (e.g. 300)", "Set Speed", function(text)
			local n = tonumber(text)
			if n then State.CarSpeed = n notify("Speed set to " .. n) else notify("Invalid number.") end
		end)
		UI.Input(pCars, "Turbo Power (e.g. 15)", "Set Turbo", function(text)
			local n = tonumber(text)
			if n then State.CarTurbo = n notify("Turbo set to " .. n) else notify("Invalid number.") end
		end)
		UI.Button(pCars, "Apply Speed", function() applyToAllCars("MaxSpeed", State.CarSpeed) end)
		UI.Button(pCars, "Apply Turbo", function() applyToAllCars("Turbo", State.CarTurbo) end)

		local killToggle
		killToggle = UI.Toggle(pCars, "Kill All Server Cars", false, function(state)
			State.KillAllCars = state
			if not state then return end
			local char = LP.Character
			local charHRP = char and char:FindFirstChild("HumanoidRootPart")
			local humanoid = char and char:FindFirstChildOfClass("Humanoid")
			local folder = vehiclesFolder()
			if not (charHRP and humanoid) then notify("Character not found!") killToggle.Set(false, true) State.KillAllCars = false return end
			if not folder then notify("Vehicles folder not found!") killToggle.Set(false, true) State.KillAllCars = false return end
			local originalPos = charHRP.Position
			humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
			humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
			humanoid:SetStateEnabled(Enum.HumanoidStateType.GettingUp, true)
			humanoid.PlatformStand = false
			for _, car in ipairs(folder:GetChildren()) do
				if not (BHAlive and State.KillAllCars) then break end
				if car.Name:match("Car$") or car:IsA("Model") then
					if moveCar(car, CFrame.new(0, -1000, 0), charHRP, humanoid, originalPos) then task.wait(0.5) end
				end
			end
			humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
			humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
			State.KillAllCars = false
			killToggle.Set(false, true)
			notify("Car cleanup finished!")
		end)

		UI.Input(pCars, "Vehicle name (e.g. PlayerNameCar)", "Select Vehicle", function(text)
			State.SelectedVehicle = text
			notify("Selected vehicle: " .. text)
		end)
		local camToggle
		camToggle = UI.Toggle(pCars, "View Selected Vehicle Camera", false, function(state)
			local cam = Workspace.CurrentCamera
			if state then
				local v = State.SelectedVehicle
				local function fail(msg) notify(msg) camToggle.Set(false, true) end
				if not v or v == "" then return fail("No vehicle selected!") end
				local folder = vehiclesFolder()
				if not folder then return fail("Vehicles folder not found!") end
				local vehicle = folder:FindFirstChild(v)
				if not vehicle then return fail("Vehicle not found!") end
				local seat = vehicle:FindFirstChildWhichIsA("VehicleSeat", true)
				if not seat then return fail("Vehicle seat not found!") end
				State.CamOrigSubject, State.CamOrigType = cam.CameraSubject, cam.CameraType
				cam.CameraSubject = seat
				cam.CameraType = Enum.CameraType.Follow
				notify("Camera following " .. v)
			elseif State.CamOrigSubject then
				cam.CameraSubject = State.CamOrigSubject
				cam.CameraType = State.CamOrigType or Enum.CameraType.Custom
				State.CamOrigSubject = nil
				notify("Camera restored.")
			end
		end)
		UI.Button(pCars, "Destroy Selected Vehicle", function()
			local v = State.SelectedVehicle
			if not v then notify("No vehicle selected!") return end
			local folder = vehiclesFolder()
			if not folder then notify("No Vehicles folder.") return end
			local vehicle = folder:FindFirstChild(v)
			if not vehicle then notify("Vehicle not found.") return end
			local seat = vehicle:FindFirstChildWhichIsA("VehicleSeat", true)
			if not seat then notify("No seat in vehicle.") return end
			if seat.Occupant then notify("Driver seat is occupied!") return end
			local hrp, hum = root(), hum()
			if not (hrp and hum) then return end
			if moveCar(vehicle, CFrame.new(0, -1000, 0), hrp, hum, hrp.Position) then notify("Vehicle " .. v .. " sent to the void.") else notify("Failed to sit in vehicle.") end
		end)
		UI.Button(pCars, "Bring Selected Vehicle", function()
			local v = State.SelectedVehicle
			if not v then notify("No vehicle selected!") return end
			local folder = vehiclesFolder()
			if not folder then notify("No Vehicles folder.") return end
			local vehicle = folder:FindFirstChild(v)
			if not vehicle then notify("Vehicle not found.") return end
			local seat = vehicle:FindFirstChildWhichIsA("VehicleSeat", true)
			if not seat then notify("No seat in vehicle.") return end
			if seat.Occupant then notify("Driver seat is occupied!") return end
			local hrp, hm = root(), hum()
			if not (hrp and hm) then return end
			local originalPos = hrp.Position
			if moveCar(vehicle, CFrame.new(originalPos + Vector3.new(5, 0, 5)), hrp, hm, originalPos) then notify("Vehicle " .. v .. " brought to you.") else notify("Failed to sit in vehicle.") end
		end)
		UI.Button(pCars, "Bring All Vehicles", function()
			local hrp, hm = root(), hum()
			if not (hrp and hm) then return end
			local originalPos = hrp.Position
			local folder = vehiclesFolder()
			if not folder then notify("No Vehicles folder.") return end
			for _, car in ipairs(folder:GetChildren()) do
				if car.Name:match("Car$") then
					if moveCar(car, CFrame.new(originalPos + Vector3.new(5, 0, 5)), hrp, hm, originalPos) then notify("Brought " .. car.Name) end
					task.wait(1)
				end
			end
		end)
		local vehRgbToggle
		vehRgbToggle = UI.Toggle(pCars, "Vehicle RGB", false, function(value)
			if State.VehicleRGB then State.VehicleRGB:Disconnect() State.VehicleRGB = nil end
			if not value then return end
			local remote = waitPath(LP, {"PlayerGui", "MainGUIHandler", "VehicleControl", "UIColorPicker", "SetColor"}, 5)
			if not remote then notify("Vehicle color remote not found (spawn a car first).") vehRgbToggle.Set(false, true) return end
			State.VehicleRGB = RunService.RenderStepped:Connect(function()
				pcall(function() remote:FireServer(Color3.fromRGB(math.random(0, 255), math.random(0, 255), math.random(0, 255))) end)
			end)
		end)

		-- ============================ ITEMS / TOOLS ============================
		do
			local items = {}
			for _, t in ipairs(TOOLS_LIST) do
				items[#items + 1] = {t[1], function() giveTool(t[1], t[2], t[3]) end}
			end
			Grid(pTools, 3, items, false)
		end

		-- ============================ TELEPORTS ============================
		do
			local items = {}
			for _, tp in ipairs(TELEPORTS) do
				items[#items + 1] = {tp[1], function()
					local hrp = root()
					if hrp then hrp.CFrame = tp[2] notify("Teleported to " .. tp[1]) end
				end}
			end
			Grid(pTP, 3, items, false)
		end

		-- ---------- cleanup on SILO unload ----------
		addCleanup(function()
			BHAlive = false
			State.LoopTP, State.NameRGB, State.BioRGB, State.NameBioRGB, State.BicycleRGB, State.RadioRGB = false, false, false, false, false, false
			State.KillAllCars, State.AntiToolsSingle, State.AntiToolsAll, State.GarageLoop, State.FireEnabled = false, false, false, false, false
			if State.FireLoop then pcall(task.cancel, State.FireLoop) end
			for _, k in ipairs({"PropRGBConn", "OrbitConn", "SpectateConn", "HouseRGB", "HouseTextRGB", "Hack3dHouseText", "VehicleRGB"}) do
				if State[k] then pcall(function() State[k]:Disconnect() end) end
			end
			for c in pairs(BHConns) do pcall(function() c:Disconnect() end) end
			for _, o in ipairs(BHCreated) do pcall(function() o:Destroy() end) end
			pcall(restoreCamera)
		end)
	end)
	if not ok then warn("[SILO] Brookhaven failed to load: " .. tostring(err)) end
end

]==]},
}

-- Centralized icon table. Every icon is vector line-art on a 24x24 grid (no emojis, no image ids needed).
-- Primitives: {"l",x1,y1,x2,y2} line | {"p",x1,y1,x2,y2,...} polyline | {"c",cx,cy,r} ring | {"d",cx,cy,r} filled dot
--             {"r",x,y,w,h,radius} rounded rect outline | {"a",cx,cy,r,deg1,deg2} arc (0deg = right, 90deg = down)
do
    local gear = {{"c", 12, 12, 3}, {"c", 12, 12, 6.5}}
    for i = 0, 7 do
        local a = math.rad(i * 45)
        table.insert(gear, {"l", 12 + math.cos(a) * 6.5, 12 + math.sin(a) * 6.5, 12 + math.cos(a) * 9.5, 12 + math.sin(a) * 9.5})
    end
    local chip = {{"r", 7, 7, 10, 10, 2}, {"r", 10, 10, 4, 4, 1}}
    for _, v in ipairs({9.5, 14.5}) do
        table.insert(chip, {"l", v, 3, v, 7}); table.insert(chip, {"l", v, 17, v, 21})
        table.insert(chip, {"l", 3, v, 7, v}); table.insert(chip, {"l", 17, v, 21, v})
    end
    local sun = {{"c", 12, 12, 4}}
    for i = 0, 7 do
        local a = math.rad(i * 45)
        table.insert(sun, {"l", 12 + math.cos(a) * 7, 12 + math.sin(a) * 7, 12 + math.cos(a) * 10, 12 + math.sin(a) * 10})
    end
    local lifering = {{"c", 12, 12, 9}, {"c", 12, 12, 4}}
    for _, q in ipairs({{5.6, 5.6, 8.8, 8.8}, {18.4, 5.6, 15.2, 8.8}, {5.6, 18.4, 8.8, 15.2}, {18.4, 18.4, 15.2, 15.2}}) do
        table.insert(lifering, {"l", q[1], q[2], q[3], q[4]})
    end
    Config.Icons = {
        -- navigation / chrome
        Home = {{"p", 3, 11, 12, 3, 21, 11}, {"p", 5, 10, 5, 20, 19, 20, 19, 10}, {"p", 10, 20, 10, 14, 14, 14, 14, 20}},
        Cloud = {{"p", 7, 19, 17.5, 19}, {"a", 7, 15.5, 3.5, 90, 270}, {"a", 12, 11, 5.5, 190, 360}, {"a", 17.5, 15.5, 3.5, 270, 450}},
        Settings = gear,
        Globe = {{"c", 12, 12, 9}, {"l", 3, 12, 21, 12}, {"l", 12, 3, 12, 21}, {"l", 4.5, 7.5, 19.5, 7.5}, {"l", 4.5, 16.5, 19.5, 16.5}},
        Resize = {{"r", 5, 5, 14, 14, 3}},
        Close = {{"l", 6, 6, 18, 18}, {"l", 18, 6, 6, 18}},
        Back = {{"p", 14, 6, 8, 12, 14, 18}},
        -- stat cards
        Gravity = {{"l", 12, 4, 12, 16}, {"p", 7, 11, 12, 16, 17, 11}, {"l", 5, 20, 19, 20}},
        Jump = {{"l", 12, 20, 12, 8}, {"p", 7, 13, 12, 8, 17, 13}, {"l", 6, 4, 18, 4}},
        Speed = {{"p", 13, 3, 6, 13, 12, 13, 11, 21, 18, 10, 12, 10, 13, 3}},
        -- hub categories
        Feather = {{"p", 5, 19, 5, 12, 12, 5, 19, 5, 19, 12, 12, 19, 5, 19}, {"l", 5, 19, 16, 8}, {"l", 10, 14, 10, 10}, {"l", 13, 11, 13, 8}},
        Eye = {{"a", 12, 20, 12.8, 218.7, 321.3}, {"a", 12, 4, 12.8, 38.7, 141.3}, {"c", 12, 12, 3}},
        Compass = {{"c", 12, 12, 9}, {"p", 15.5, 8.5, 13, 13, 8.5, 15.5, 11, 11, 15.5, 8.5}},
        User = {{"c", 12, 8, 4}, {"a", 12, 21, 8, 180, 360}},
        Server = {{"r", 4, 4, 16, 6, 2}, {"r", 4, 14, 16, 6, 2}, {"d", 8, 7, 1}, {"d", 8, 17, 1}},
        -- badges / misc
        Verified = {{"c", 12, 12, 9}, {"p", 8, 12.5, 11, 15.5, 16.5, 9}},
        Key = {{"c", 8, 15, 4}, {"l", 11, 12, 20, 3}, {"l", 16, 7, 19, 10}},
        Keyless = {{"r", 5, 11, 14, 10, 2}, {"a", 12, 8, 4, 180, 360}, {"l", 8, 8, 8, 11}, {"d", 12, 16, 1}},
        ScriptBlox = {{"r", 3, 3, 18, 18, 5}, {"p", 9, 8, 6, 12, 9, 16}, {"p", 15, 8, 18, 12, 15, 16}},
        Search = {{"c", 10.5, 10.5, 6.5}, {"l", 15.5, 15.5, 20.5, 20.5}},
        Trophy = {{"a", 12, 10, 5, 0, 180}, {"l", 7, 4, 17, 4}, {"l", 7, 4, 7, 10}, {"l", 17, 4, 17, 10}, {"l", 12, 15, 12, 19}, {"l", 8, 20, 16, 20}},
        Play = {{"p", 8, 5, 19, 12, 8, 19, 8, 5}},
        Copy = {{"r", 9, 9, 11, 11, 2}, {"p", 15, 9, 15, 5, 5, 5, 5, 15, 9, 15}},
        Game = {{"r", 3, 8, 18, 10, 5}, {"l", 8, 11, 8, 15}, {"l", 6, 13, 10, 13}, {"d", 15, 12, 1}, {"d", 17.5, 14, 1}},
        Palette = {{"c", 12, 12, 9}, {"d", 8, 10, 1.2}, {"d", 12, 7.5, 1.2}, {"d", 16, 10, 1.2}, {"d", 15, 15, 1.2}},
        Brush = {{"l", 19, 5, 10, 14}, {"p", 10, 14, 7, 13, 5, 17, 5, 19, 9, 19, 11, 17, 10, 14}},
        Rocket = {{"p", 12, 3, 16, 8, 16, 15, 8, 15, 8, 8, 12, 3}, {"l", 8, 12, 5, 16}, {"l", 16, 12, 19, 16}, {"d", 12, 10, 1.5}, {"l", 11, 18, 11, 21}, {"l", 13, 18, 13, 21}},
        Tools = {{"l", 4, 8, 20, 8}, {"l", 4, 16, 20, 16}, {"c", 9, 8, 2}, {"c", 15, 16, 2}},
        -- 32 universal features
        Fly = {{"p", 2, 10, 8, 6, 12, 12, 16, 6, 22, 10}, {"l", 12, 12, 12, 19}},
        Noclip = {{"a", 12, 11, 6, 180, 360}, {"l", 6, 11, 6, 19}, {"l", 18, 11, 18, 19}, {"p", 6, 19, 9, 17, 12, 19, 15, 17, 18, 19}, {"d", 10, 11, 0.8}, {"d", 14, 11, 0.8}},
        InfJump = {{"p", 6, 10, 12, 4, 18, 10}, {"p", 6, 18, 12, 12, 18, 18}},
        ClickTP = {{"p", 5, 4, 5, 18, 9, 14, 12, 20, 14, 19, 11, 13, 16, 13, 5, 4}},
        Swim = {{"p", 2, 10, 5, 7, 8, 10, 11, 7, 14, 10, 17, 7, 20, 10}, {"p", 2, 16, 5, 13, 8, 16, 11, 13, 14, 16, 17, 13, 20, 16}},
        Platform = {{"r", 3, 15, 18, 4, 1.5}, {"l", 12, 4, 12, 12}, {"p", 9, 9, 12, 12, 15, 9}},
        Spider = {{"l", 4, 3, 4, 21}, {"c", 14, 12, 2.5}, {"l", 11.5, 10, 7, 7}, {"l", 11.5, 14, 7, 17}, {"l", 16.5, 10, 20, 7}, {"l", 16.5, 14, 20, 17}},
        Sprint = {{"p", 5, 6, 11, 12, 5, 18}, {"p", 13, 6, 19, 12, 13, 18}},
        Fullbright = {{"c", 12, 10, 5.5}, {"l", 9.5, 18, 14.5, 18}, {"l", 10.5, 21, 13.5, 21}, {"l", 12, 1.5, 12, 2.5}},
        NoFog = {{"l", 3, 8, 15, 8}, {"l", 7, 12, 21, 12}, {"l", 3, 16, 15, 16}},
        Chams = {{"c", 12, 8, 3.5}, {"a", 12, 21, 7, 180, 360}, {"c", 12, 12, 10.5}},
        Tags = {{"p", 3, 12, 12, 3, 21, 3, 21, 12, 12, 21, 3, 12}, {"d", 16.5, 7.5, 1.3}},
        Freecam = {{"r", 3, 7, 18, 12, 3}, {"c", 12, 13, 3.5}, {"p", 8, 7, 9.5, 4, 14.5, 4, 16, 7}},
        FOV = {{"l", 12, 20, 4, 5}, {"l", 12, 20, 20, 5}, {"a", 12, 20, 10, 242, 298}},
        Zoom = {{"c", 10.5, 10.5, 6.5}, {"l", 15.5, 15.5, 20.5, 20.5}, {"l", 8, 10.5, 13, 10.5}, {"l", 10.5, 8, 10.5, 13}},
        XRay = {{"p", 12, 4, 3, 9, 12, 14, 21, 9, 12, 4}, {"p", 3, 13, 12, 18, 21, 13}},
        Selector = {{"c", 12, 12, 6.5}, {"l", 12, 2, 12, 7}, {"l", 12, 17, 12, 22}, {"l", 2, 12, 7, 12}, {"l", 17, 12, 22, 12}, {"d", 12, 12, 1}},
        TPPlayer = {{"l", 3, 12, 12, 12}, {"p", 8, 8, 12, 12, 8, 16}, {"c", 18, 8, 2.5}, {"a", 18, 20, 4, 180, 360}},
        Spectate = {{"r", 3, 5, 18, 12, 2}, {"l", 8, 21, 16, 21}, {"l", 12, 17, 12, 21}, {"c", 12, 11, 2.5}},
        Orbit = {{"c", 12, 12, 9}, {"d", 12, 12, 2}, {"d", 19, 7, 1.8}},
        Waypoint = {{"a", 12, 10, 6.5, 150, 390}, {"p", 6.4, 13.25, 12, 21, 17.6, 13.25}, {"c", 12, 10, 2.2}},
        Spawn = {{"l", 6, 3, 6, 21}, {"p", 6, 4, 18, 4, 15, 8, 18, 12, 6, 12}},
        Prompt = {{"r", 3, 5, 18, 14, 4}, {"p", 15, 9, 10, 9, 10, 15, 15, 15}, {"l", 10, 12, 14, 12}},
        Magnet = {{"a", 12, 10, 6, 180, 360}, {"l", 6, 10, 6, 21}, {"l", 18, 10, 18, 21}, {"l", 3.5, 17, 8.5, 17}, {"l", 15.5, 17, 20.5, 17}},
        AntiVoid = lifering,
        Respawn = {{"a", 12, 12, 8, 30, 330}, {"p", 19, 3, 19, 8, 14, 8}},
        State = {{"c", 8, 6, 2}, {"p", 8, 9, 8, 15, 14, 15, 14, 20}, {"l", 8, 12, 16, 12}},
        Spin = {{"a", 12, 12, 8, 20, 300}, {"p", 21, 5, 19, 11, 14, 8}},
        Rejoin = {{"l", 4, 9, 18, 9}, {"p", 14, 5, 18, 9, 14, 13}, {"l", 20, 15, 6, 15}, {"p", 10, 11, 6, 15, 10, 19}},
        Hop = {{"c", 12, 12, 9}, {"l", 3, 12, 21, 12}, {"l", 12, 3, 12, 21}, {"a", 3, 12, 9, 310, 410}, {"a", 21, 12, 9, 130, 230}},
        Potato = chip,
        AFK = {{"c", 12, 12, 9}, {"p", 12, 7, 12, 12, 16, 14}},
        AutoClick = {{"p", 6, 4, 6, 17, 10, 13, 13, 19, 15, 18, 12, 12, 17, 12, 6, 4}, {"l", 16, 5, 19, 3}, {"l", 18, 8, 21, 8}},
        Trash = {{"l", 4, 7, 20, 7}, {"p", 9, 7, 9, 4, 15, 4, 15, 7}, {"p", 6, 7, 7, 20, 17, 20, 18, 7}, {"l", 10, 11, 10, 16}, {"l", 14, 11, 14, 16}},
        Sun = sun,
        Map = {{"p", 3, 6, 9, 4, 15, 6, 21, 4, 21, 18, 15, 20, 9, 18, 3, 20, 3, 6}, {"l", 9, 4, 9, 18}, {"l", 15, 6, 15, 20}},
        Info = {{"c", 12, 12, 9}, {"l", 12, 11, 12, 17}, {"d", 12, 7.5, 1}},
        Snow = {{"l", 12, 3, 12, 21}, {"l", 4.2, 7.5, 19.8, 16.5}, {"l", 4.2, 16.5, 19.8, 7.5}},
        Mute = {{"p", 4, 9, 8, 9, 13, 5, 13, 19, 8, 15, 4, 15, 4, 9}, {"l", 16, 9, 21, 15}, {"l", 21, 9, 16, 15}},
        Save = {{"r", 4, 4, 16, 16, 2}, {"p", 8, 4, 8, 9, 15, 9, 15, 4}, {"r", 8, 13, 8, 7, 1}},
        Minus = {{"l", 6, 12, 18, 12}},
        Players = {{"c", 12, 8, 4}, {"a", 12, 20, 8, 180, 360}, {"l", 4, 20, 20, 20}},
        Keyboard = {{"r", 3, 6, 18, 12, 2}, {"d", 7, 10, 0.8}, {"d", 11, 10, 0.8}, {"d", 15, 10, 0.8}, {"d", 18, 10, 0.8}, {"l", 8, 14, 16, 14}},
        Folder = {{"p", 3, 7, 3, 19, 21, 19, 21, 9, 11, 9, 9, 6, 3, 6, 3, 7}},
        Light = {{"c", 12, 10, 5.5}, {"l", 9.5, 18, 14.5, 18}, {"l", 10.5, 21, 13.5, 21}},
        Shield = {{"p", 12, 3, 19, 6, 19, 12, 12, 21, 5, 12, 5, 6, 12, 3}, {"p", 9, 12, 11.5, 14.5, 15.5, 9.5}},
    }
end
for k, v in pairs({
    Box = {{"r", 3, 8, 13, 13, 1.5}, {"p", 3, 8, 8, 3, 21, 3, 16, 8}, {"p", 21, 3, 21, 16, 16, 21}},
    Crosshair = {{"c", 12, 12, 5}, {"l", 12, 2, 12, 7}, {"l", 12, 17, 12, 22}, {"l", 2, 12, 7, 12}, {"l", 17, 12, 22, 12}},
    Dash = {{"l", 3, 8, 12, 8}, {"l", 2, 12, 10, 12}, {"l", 3, 16, 12, 16}, {"p", 13, 6, 21, 12, 13, 18}},
    Glide = {{"p", 3, 9, 12, 4, 21, 9, 12, 12, 3, 9}, {"l", 12, 12, 12, 20}, {"l", 9, 20, 15, 20}},
    Follow = {{"c", 6, 12, 3}, {"c", 18, 12, 3}, {"l", 9, 12, 15, 12}, {"p", 12, 9, 15, 12, 12, 15}},
    Bell = {{"a", 12, 10, 6, 180, 360}, {"l", 6, 10, 6, 16}, {"l", 18, 10, 18, 16}, {"l", 4, 17, 20, 17}, {"c", 12, 20, 1.5}},
    Notes = {{"r", 5, 3, 14, 18, 2}, {"l", 8, 8, 16, 8}, {"l", 8, 12, 16, 12}, {"l", 8, 16, 13, 16}},
    Code = {{"p", 8, 6, 3, 12, 8, 18}, {"p", 16, 6, 21, 12, 16, 18}, {"l", 14, 4, 10, 20}},
}) do Config.Icons[k] = v end
local ENV = (getgenv and getgenv()) or _G

-- Unload any previous copy
if ENV.SILO_UNLOAD then pcall(ENV.SILO_UNLOAD) end

local C3 = Color3.fromRGB
local WHITE = Color3.new(1, 1, 1)
local GOOD, BAD = C3(70, 200, 120), C3(235, 80, 90)
local MB1, TOUCH, MMOVE = Enum.UserInputType.MouseButton1, Enum.UserInputType.Touch, Enum.UserInputType.MouseMovement

------------------------------------------------------------------------
-- 1. CORE: connections, themes, style registry
------------------------------------------------------------------------
local conns = {}      -- global connections (cleaned on unload)
local loops = {}      -- named feature connections
local offs = {}       -- feature shutdown callbacks
local unloadHooks = {} -- run once on unload
local UI = {}          -- shared hooks (panic, sizeSync)

local function connect(sig, fn)
    local c = sig:Connect(fn)
    table.insert(conns, c)
    return c
end
local function loop(name, sig, fn)
    if loops[name] then loops[name]:Disconnect() end
    loops[name] = sig:Connect(fn)
end
local function unloop(name)
    if loops[name] then loops[name]:Disconnect() loops[name] = nil end
end

local THEMES = {
    {name = "SILO Midnight", bg = C3(14,16,26), panel = C3(19,22,35), card = C3(27,31,47), input = C3(19,22,34), off = C3(56,62,86),
     text = C3(236,239,250), sub = C3(145,152,178), stroke = C3(52,58,88), accent = C3(99,102,241), corner = 12, bgT = 0, cardT = 0},
    {name = "Frosted Glass", bg = C3(110,130,170), panel = C3(255,255,255), card = C3(255,255,255), input = C3(255,255,255), off = C3(150,165,195),
     text = C3(255,255,255), sub = C3(228,236,250), stroke = C3(255,255,255), strokeT = 0.55, accent = C3(120,200,255), corner = 16, bgT = 0.3, cardT = 0.82,
     grad = {C3(110,130,175), C3(160,120,200), 35}},
    {name = "AMOLED Void", bg = C3(0,0,0), panel = C3(7,7,7), card = C3(14,14,14), input = C3(5,5,5), off = C3(42,42,42),
     text = C3(240,240,240), sub = C3(130,130,130), stroke = C3(38,38,38), accent = C3(0,230,160), corner = 10, bgT = 0, cardT = 0},
    {name = "Cyberpunk Neon", bg = C3(12,6,24), panel = C3(20,8,38), card = C3(30,12,54), input = C3(16,6,30), off = C3(64,30,96),
     text = C3(240,255,255), sub = C3(150,205,235), stroke = C3(255,0,170), strokeT = 0.35, accent = C3(255,0,200), corner = 4, bgT = 0, cardT = 0,
     grad = {C3(20,4,44), C3(2,24,52), 45}},
    {name = "Emerald Matrix", bg = C3(4,16,10), panel = C3(6,24,14), card = C3(8,32,20), input = C3(5,20,12), off = C3(20,70,44),
     text = C3(200,255,220), sub = C3(110,190,140), stroke = C3(20,90,50), accent = C3(0,255,110), corner = 6, bgT = 0, cardT = 0},
    {name = "Crimson Obsidian", bg = C3(14,8,10), panel = C3(22,10,13), card = C3(32,14,18), input = C3(20,9,12), off = C3(74,32,40),
     text = C3(248,235,236), sub = C3(180,140,146), stroke = C3(96,22,34), accent = C3(220,30,60), corner = 10, bgT = 0, cardT = 0,
     grad = {C3(26,8,12), C3(8,6,8), 60}},
    {name = "Arctic Light", bg = C3(243,246,250), panel = C3(232,238,245), card = C3(255,255,255), input = C3(236,240,246), off = C3(200,208,220),
     text = C3(28,36,52), sub = C3(100,112,135), stroke = C3(210,218,230), accent = C3(52,120,246), corner = 14, bgT = 0, cardT = 0},
    {name = "Royal Gold", bg = C3(12,12,14), panel = C3(20,20,22), card = C3(29,27,23), input = C3(18,17,15), off = C3(70,62,40),
     text = C3(246,236,206), sub = C3(176,160,118), stroke = C3(120,96,40), accent = C3(212,175,55), corner = 8, bgT = 0, cardT = 0,
     grad = {C3(22,20,16), C3(8,8,10), 90}},
    {name = "Vaporwave Dusk", bg = C3(50,18,90), panel = C3(70,26,110), card = C3(96,40,130), input = C3(66,24,104), off = C3(130,70,160),
     text = C3(255,240,255), sub = C3(210,180,235), stroke = C3(255,150,120), strokeT = 0.4, accent = C3(255,110,199), corner = 14, bgT = 0, cardT = 0.1,
     grad = {C3(60,20,115), C3(180,62,122), 50}},
    {name = "Retro Terminal", bg = C3(0,10,0), panel = C3(0,16,0), card = C3(0,22,0), input = C3(0,12,0), off = C3(0,70,0),
     text = C3(60,255,60), sub = C3(40,170,40), stroke = C3(40,140,40), accent = C3(60,255,60), corner = 0, bgT = 0, cardT = 0, code = true},
    {name = "Christmas", bg = C3(11,21,34), panel = C3(15,28,44), card = C3(22,40,62), input = C3(14,26,42), off = C3(58,78,104),
     text = C3(240,248,255), sub = C3(150,184,210), stroke = C3(200,232,255), strokeT = 0.55, accent = C3(56,189,248), accent2 = C3(239,68,68), gold = C3(250,204,21),
     corner = 14, bgT = 0, cardT = 0.18, grad = {C3(11,21,34), C3(17,33,54), 60}, xmas = true},
    {name = "Winter Frost", bg = C3(236,244,250), panel = C3(222,235,245), card = C3(255,255,255), input = C3(232,240,248), off = C3(196,210,224),
     text = C3(24,48,40), sub = C3(92,116,110), stroke = C3(200,214,226), accent = C3(200,32,50), accent2 = C3(56,189,248), corner = 14, bgT = 0, cardT = 0,
     grad = {C3(242,249,255), C3(220,235,246), 60}, xmas = true},
}

-- ===== SILO v2.18: 27 extra designs (colour + font + border + page transition + animated effects)
Config.DesignFX = Config.DesignFX or {}
Config.CustomFont = Config.CustomFont or nil           -- nil = theme font; otherwise an Enum.Font name
Config.AvatarFrame = Config.AvatarFrame or "None"
Config.Greeting = Config.Greeting or {Morning = "Good morning", Afternoon = "Good afternoon", Evening = "Good evening", Night = "Good night"}
do
    local function hx(s) return Color3.fromHex(s) end
    local function DESIGN(name, o)
        local bg, ac, tx = hx(o.bg), hx(o.accent), hx(o.text)
        local black = Color3.new(0, 0, 0)
        local th = {name = name, bg = bg, accent = ac, text = tx, corner = o.corner or 12, bgT = o.bgT or 0, cardT = o.cardT or 0,
            strokeT = o.strokeT, code = o.code, fontR = o.font, fontB = o.fontB, trans = o.trans, ease = o.ease, bw = o.bw,
            accent2 = o.accent2 and hx(o.accent2) or nil, glass = o.glass}
        local light = (0.299 * bg.R + 0.587 * bg.G + 0.114 * bg.B) > 0.6
        if o.glass then
            th.panel, th.card, th.input = WHITE, WHITE, WHITE
            th.off = o.off and hx(o.off) or bg:Lerp(WHITE, 0.35); th.sub = tx:Lerp(bg, 0.2); th.stroke = WHITE
            th.bgT = o.bgT or 0.3; th.cardT = o.cardT or 0.82; th.strokeT = o.strokeT or 0.55
        elseif light then
            th.panel = bg:Lerp(tx, 0.05); th.card = bg:Lerp(WHITE, 0.65); th.input = bg:Lerp(tx, 0.05)
            th.off = bg:Lerp(tx, 0.18); th.sub = tx:Lerp(bg, 0.42); th.stroke = bg:Lerp(tx, 0.16)
        else
            th.panel = bg:Lerp(tx, 0.05); th.card = bg:Lerp(tx, 0.10); th.input = bg:Lerp(black, 0.3)
            th.off = bg:Lerp(tx, 0.24); th.sub = tx:Lerp(bg, 0.42); th.stroke = bg:Lerp(ac, 0.38)
        end
        if o.stroke then th.stroke = hx(o.stroke) end
        if o.grad then th.grad = {hx(o.grad[1]), hx(o.grad[2]), o.grad[3]} end
        table.insert(THEMES, th)
        Config.DesignFX[name] = o.fx
    end

    DESIGN("Sakura Bloom", {bg = "#FDF1F5", accent = "#E8548C", text = "#4A2538", accent2 = "#F7A8C4", corner = 18, font = "Nunito",
        trans = "rise", ease = "Back", grad = {"#FFF4F8", "#FBD3E3", 70}, fx = {pulse = 0.7, "petals", "sparkle"}})
    DESIGN("Deep Ocean", {bg = "#04121F", accent = "#1FB6FF", text = "#DDF3FF", accent2 = "#00E0C6", corner = 14, font = "Jura",
        trans = "rise", ease = "Sine", grad = {"#04182B", "#02070F", 80}, fx = {pulse = 0.8, spin = 6, "bubbles", "mist"}})
    DESIGN("Aurora Borealis", {bg = "#060B1A", accent = "#3DF5A5", text = "#E6FFF5", accent2 = "#8B5CFF", corner = 12, font = "Ubuntu",
        trans = "zoom", ease = "Quint", grad = {"#07102A", "#04121A", 60}, fx = {pulse = 1, spin = 8, "aurora", "stars"}})
    DESIGN("Thunderstorm", {bg = "#0E1219", accent = "#F5C542", text = "#E9EEF7", accent2 = "#6C8CFF", corner = 6, font = "Oswald",
        trans = "drop", ease = "Back", grad = {"#141B27", "#080B10", 90}, fx = {pulse = 2.2, "lightning", "dust"}})
    DESIGN("Synthwave Grid", {bg = "#140827", accent = "#FF2BD6", text = "#FFE9FB", accent2 = "#19E6FF", corner = 2, font = "Michroma",
        trans = "swing", ease = "Quart", bw = 1.5, stroke = "#FF2BD6", strokeT = 0.35, grad = {"#1B0838", "#2C0B4F", 90}, fx = {pulse = 2, "grid", "sweep"}})
    DESIGN("Retro Arcade", {bg = "#0A0A18", accent = "#FFD400", text = "#FFFFFF", accent2 = "#FF3B30", corner = 0, font = "Arcade",
        trans = "swing", ease = "Linear", bw = 2, stroke = "#FFD400", fx = {pulse = 3, "pixels", "scan"}})
    DESIGN("Glitch Core", {bg = "#07070B", accent = "#FF2E4D", text = "#F4F4F8", accent2 = "#00F0FF", corner = 0, font = "SciFi",
        trans = "swing", ease = "Exponential", bw = 1.5, stroke = "#00F0FF", strokeT = 0.4, fx = {pulse = 3, "glitch", "neon"}})
    DESIGN("Firefly Forest", {bg = "#07140C", accent = "#B8F25C", text = "#E8F7D8", accent2 = "#3DDC84", corner = 14, font = "Merriweather",
        trans = "rise", ease = "Sine", grad = {"#0B2112", "#050D08", 70}, fx = {pulse = 0.8, "fireflies", "dust"}})
    DESIGN("Candy Pop", {bg = "#FFF3FB", accent = "#FF4FA3", text = "#3B1A4A", accent2 = "#3DD9EB", corner = 20, font = "FredokaOne",
        trans = "zoom", ease = "Elastic", bw = 1.5, stroke = "#FF4FA3", strokeT = 0.3, fx = {pulse = 1.4, "confetti", "bubbles"}})
    DESIGN("Lava Flow", {bg = "#130604", accent = "#FF5A1F", text = "#FFE8DC", accent2 = "#FFC21F", corner = 8, font = "Oswald",
        trans = "rise", ease = "Quint", grad = {"#2A0A04", "#0C0302", 100}, fx = {pulse = 1.5, spin = 10, "embers", "sweep"}})
    DESIGN("Solar Flare", {bg = "#120B02", accent = "#FFB300", text = "#FFF3D6", accent2 = "#FF6B00", corner = 10, font = "Michroma",
        trans = "zoom", ease = "Back", grad = {"#241502", "#0B0701", 45}, fx = {pulse = 1.2, "orbits", "sparkle"}})
    DESIGN("Neon Tokyo", {bg = "#0B0618", accent = "#B14CFF", text = "#F3E8FF", accent2 = "#FF3D9A", corner = 4, font = "Jura",
        trans = "swing", ease = "Quart", stroke = "#B14CFF", strokeT = 0.35, fx = {pulse = 2.6, "neon", "eq"}})
    DESIGN("Ice Crystal", {bg = "#EAF7FF", accent = "#1AA6E8", text = "#0F3550", accent2 = "#7DE0FF", corner = 12, font = "TitilliumWeb",
        trans = "drop", ease = "Sine", grad = {"#F2FBFF", "#D3EEFB", 60}, fx = {pulse = 0.8, "ripples", "sparkle"}})
    DESIGN("Spotify Dark", {bg = "#0B0B0B", accent = "#1ED760", text = "#FFFFFF", accent2 = "#1DB954", corner = 10,
        trans = "rise", ease = "Quint", stroke = "#1ED760", strokeT = 0.55, fx = {pulse = 1, "eq", "dust"}})
    DESIGN("YouTube Red", {bg = "#0F0F0F", accent = "#FF1A1A", text = "#F1F1F1", accent2 = "#FF6B6B", corner = 8,
        trans = "slide", ease = "Quad", stroke = "#3A3A3A", fx = {pulse = 1.1, "scan", "dust"}})
    DESIGN("Cosmic Nebula", {bg = "#0A0618", accent = "#A66BFF", text = "#EFE8FF", accent2 = "#4DA3FF", corner = 14, font = "Ubuntu",
        trans = "zoom", ease = "Quint", grad = {"#190A38", "#050A22", 50}, fx = {pulse = 0.9, spin = 7, "stars", "orbits", "comet"}})
    DESIGN("Desert Mirage", {bg = "#FBEBD0", accent = "#D9622B", text = "#4A2A12", accent2 = "#E9A23B", corner = 6, font = "JosefinSans",
        trans = "swing", ease = "Sine", grad = {"#FFF1D8", "#F2C58D", 80}, fx = {pulse = 0.6, "dust", "sweep"}})
    DESIGN("Toxic Waste", {bg = "#070D05", accent = "#9DFF00", text = "#EFFFD0", accent2 = "#B000FF", corner = 6, font = "Sarpanch",
        trans = "drop", ease = "Back", stroke = "#9DFF00", strokeT = 0.4, fx = {pulse = 1.8, "bubbles", "glitch"}})
    DESIGN("Rose Gold", {bg = "#FBEDE8", accent = "#C9766B", text = "#3E211F", accent2 = "#E8B4A0", corner = 16, font = "JosefinSans",
        trans = "rise", ease = "Sine", grad = {"#FFF3EE", "#F2CFC5", 60}, fx = {pulse = 0.8, "sparkle", "petals"}})
    DESIGN("Paper Minimal", {bg = "#F6F6F4", accent = "#111111", text = "#1B1B1B", accent2 = "#666666", corner = 6, font = "Roboto",
        trans = "slide", ease = "Quad", fx = {pulse = 0.4, "dust"}})
    DESIGN("Hacker Blue", {bg = "#00060F", accent = "#2E9BFF", text = "#BFE0FF", corner = 0, code = true,
        trans = "swing", ease = "Linear", stroke = "#2E9BFF", strokeT = 0.45, fx = {pulse = 2, "rain", "scan"}})
    DESIGN("Haunted Mansion", {bg = "#0D0912", accent = "#FF7A18", text = "#EFE6F7", accent2 = "#7B3FE4", corner = 8, font = "SpecialElite",
        trans = "drop", ease = "Sine", fx = {pulse = 1.3, "mist", "lightning", "fireflies"}})
    DESIGN("Blood Moon", {bg = "#100507", accent = "#E01E37", text = "#FBE4E7", accent2 = "#FF7A59", corner = 12, font = "Oswald",
        trans = "zoom", ease = "Quint", grad = {"#220509", "#0A0204", 120}, fx = {pulse = 1, "mist", "embers", "orbits"}})
    DESIGN("Mint Chocolate", {bg = "#1B120E", accent = "#5FF2C2", text = "#F3EAE2", accent2 = "#A0603C", corner = 16, font = "Nunito",
        trans = "rise", ease = "Back", fx = {pulse = 0.9, "bubbles", "dust"}})
    DESIGN("Galaxy Glass", {bg = "#4B5C93", accent = "#9CC9FF", text = "#FFFFFF", accent2 = "#C79BFF", corner = 18, glass = true,
        trans = "zoom", ease = "Quint", grad = {"#4B5C93", "#8B5FBF", 40}, fx = {pulse = 0.7, spin = 6, "aurora", "bokeh"}})
    DESIGN("Carbon Steel", {bg = "#0F1113", accent = "#FF8A00", text = "#E7E9EC", accent2 = "#8E99A6", corner = 4, font = "Oswald",
        trans = "swing", ease = "Quart", bw = 1.5, stroke = "#2B3036", grad = {"#171A1D", "#0B0C0E", 135}, fx = {pulse = 1, "sweep", "scan"}})
    DESIGN("Pastel Dream", {bg = "#F4EFFF", accent = "#8F6BFF", text = "#2D2350", accent2 = "#FF9ED8", corner = 20, font = "Nunito",
        trans = "zoom", ease = "Back", grad = {"#F8F2FF", "#E4DAFF", 60}, fx = {pulse = 0.7, spin = 6, "mist", "petals", "sparkle"}})
end

local XMAS = 11 -- default theme

local T = THEMES[11]
local themeIndex = 11
local Accent = T.accent
local S = {anim = true, low = false, quality = "High", mult = 1, opac = 1, uiScale = 1, toasts = true, toggleKey = Enum.KeyCode.RightShift,
    panicKey = Enum.KeyCode.End, dashKey = Enum.KeyCode.X, round = 0, remember = false, toastPos = "Top", snow = true}

local styles = {}
local function style(inst, fn)
    pcall(fn)
    table.insert(styles, {inst, fn})
end
local function applyAll()
    for i = #styles, 1, -1 do
        local s = styles[i]
        if s[1] and s[1].Parent then pcall(s[2]) else table.remove(styles, i) end
    end
end
local fontCache = {}
local function resolveFont(name, fallback)
    if not name then return fallback end
    local f = fontCache[name]
    if f == nil then
        local ok, v = pcall(function() return Enum.Font[name] end)
        f = ok and v or false
        fontCache[name] = f
    end
    return f or fallback
end
local function fontR()
    local cf = resolveFont(Config.CustomFont, nil)
    if cf then return cf end
    if Config.NonLatin then return Enum.Font.SourceSans end
    if T.code then return Enum.Font.Code end
    return resolveFont(T.fontR, Enum.Font.GothamMedium)
end
local function fontB()
    local cf = resolveFont(Config.CustomFont, nil)
    if cf then return cf end
    if Config.NonLatin then return Enum.Font.SourceSansBold end
    if T.code then return Enum.Font.Code end
    return resolveFont(T.fontB or T.fontR, Enum.Font.GothamBold)
end

------------------------------------------------------------------------
-- 2. UI LIBRARY
------------------------------------------------------------------------
local function New(class, props, children)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do if k ~= "Parent" then o[k] = v end end
    for _, c in ipairs(children or {}) do c.Parent = o end
    if props and props.Parent then o.Parent = props.Parent end
    return o
end

-- v2.18: one tween per property, and a new tween cancels the old one on the same property
-- (overlapping tweens were the main cause of jittery / stuck animations)
local activeTw = setmetatable({}, {__mode = "k"})
local function easeStyle()
    local ok, e = pcall(function() return Enum.EasingStyle[T.ease or "Quad"] end)
    return ok and e or Enum.EasingStyle.Quad
end
local function tw(inst, props, t, es, ed)
    if not inst then return end
    local reg = activeTw[inst]
    if not reg then reg = {}; activeTw[inst] = reg end
    for k, v in pairs(props) do
        local old = reg[k]
        if old then pcall(function() old:Cancel() end); reg[k] = nil end
        if not S.anim then
            inst[k] = v
        else
            local tween = TweenService:Create(inst, TweenInfo.new(t or 0.2, es or Enum.EasingStyle.Quad, ed or Enum.EasingDirection.Out), {[k] = v})
            reg[k] = tween
            tween.Completed:Connect(function() if reg[k] == tween then reg[k] = nil end end)
            tween:Play()
        end
    end
end

local function toastErr(e) return tostring(e):sub(1, 90) end
local toast -- forward

local function safeCall(fn, ...)
    local args = table.pack(...)
    task.spawn(function()
        local ok, err = pcall(fn, table.unpack(args, 1, args.n))
        if not ok then
            warn("[SILO] " .. tostring(err))
            if toast then toast("Error: " .. toastErr(err), "bad") end
        end
    end)
end

local function paintBG(inst, role)
    style(inst, function()
        inst.BackgroundColor3 = T[role]
        if role == "bg" then inst.BackgroundTransparency = T.bgT * S.mult
        elseif role == "panel" then inst.BackgroundTransparency = (T.bgT * 0.5 + ((T.name == "Frosted Glass" or T.glass) and 0.85 or 0)) * S.mult
        elseif role == "card" then inst.BackgroundTransparency = T.cardT * S.mult
        elseif role == "input" then inst.BackgroundTransparency = math.min(1, T.cardT * 0.6) * S.mult
        else inst.BackgroundTransparency = 0 end
        if role == "bg" or role == "panel" or role == "card" or role == "input" then
            inst.BackgroundTransparency = math.min(1, inst.BackgroundTransparency + (1 - S.opac) * 0.7)
        end
    end)
end

local function accentBG(inst)
    style(inst, function() inst.BackgroundColor3 = Accent end)
end

local function corner(p, kind)
    local c = New("UICorner", {Parent = p})
    style(c, function()
        local r = T.corner > 0 and math.max(0, T.corner + (S.round or 0)) or 0
        if kind == "p" then c.CornerRadius = UDim.new(0, T.corner > 0 and 999 or 0)
        elseif kind == "s" then c.CornerRadius = UDim.new(0, math.floor(r * 0.65))
        else c.CornerRadius = UDim.new(0, r) end
    end)
    return c
end

local function stroke(p)
    local s = New("UIStroke", {Parent = p, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
    style(s, function() s.Color = T.stroke; s.Transparency = T.strokeT or 0.25; s.Thickness = T.bw or 1 end)
    return s
end

local function pad(p, n)
    return New("UIPadding", {Parent = p, PaddingLeft = UDim.new(0, n), PaddingRight = UDim.new(0, n), PaddingTop = UDim.new(0, n), PaddingBottom = UDim.new(0, n)})
end

local function list(p, gap, dir, ha, va)
    return New("UIListLayout", {Parent = p, Padding = UDim.new(0, gap or 0), FillDirection = dir or Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = ha or Enum.HorizontalAlignment.Left,
        VerticalAlignment = va or Enum.VerticalAlignment.Top})
end

local function label(parent, text, size, role, bold, props)
    local l = New("TextLabel", {Parent = parent, BackgroundTransparency = 1, Text = text, TextSize = size, BorderSizePixel = 0,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Size = UDim2.new(1, 0, 0, size + 4)})
    for k, v in pairs(props or {}) do l[k] = v end
    style(l, function() l.TextColor3 = T[role or "text"]; l.Font = bold and fontB() or fontR() end)
    return l
end

local function frame(parent, role, size, props)
    local f = New("Frame", {Parent = parent, Size = size or UDim2.new(1, 0, 1, 0), BorderSizePixel = 0})
    for k, v in pairs(props or {}) do f[k] = v end
    paintBG(f, role)
    return f
end

local function card(parent, size, props)
    local f = frame(parent, "card", size, props)
    corner(f); stroke(f)
    return f
end

local function button(parent, text, size, cb, isAccent, props)
    local b = New("TextButton", {Parent = parent, Size = size or UDim2.fromOffset(80, 28), Text = text, TextSize = 12,
        BorderSizePixel = 0, AutoButtonColor = true})
    for k, v in pairs(props or {}) do b[k] = v end
    corner(b, "s")
    style(b, function()
        b.Font = fontB()
        if isAccent then
            b.BackgroundColor3 = Accent; b.BackgroundTransparency = 0; b.TextColor3 = WHITE
        else
            b.BackgroundColor3 = T.input; b.BackgroundTransparency = math.min(1, T.cardT * 0.6) * S.mult; b.TextColor3 = T.text
        end
    end)
    if cb then b.MouseButton1Click:Connect(function() safeCall(cb) end) end
    return b
end

-- Vector icon renderer: draws Config.Icons entries with thin rounded Frames / UIStrokes
local function resolveColor(c)
    if type(c) == "function" then return c() end
    if typeof(c) == "Color3" then return c end
    if c == "accent" then return Accent end
    return T[c or "text"] or T.text
end

local function drawIcon(parent, name, px, color, props)
    local def = Config.Icons[name] or Config.Icons.Home
    local holder = New("Frame", {Parent = parent, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromOffset(px, px), Name = "Icon_" .. tostring(name)})
    for k, v in pairs(props or {}) do holder[k] = v end
    local sc = px / 24
    local th = math.max(1.5, px / 13)
    local strokes, fills = {}, {}

    local function line(x1, y1, x2, y2)
        x1, y1, x2, y2 = x1 * sc, y1 * sc, x2 * sc, y2 * sc
        local dx, dy = x2 - x1, y2 - y1
        local len = math.sqrt(dx * dx + dy * dy) + th * 0.6
        local f = New("Frame", {Parent = holder, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2), Size = UDim2.fromOffset(len, th), Rotation = math.deg(math.atan2(dy, dx))})
        New("UICorner", {Parent = f, CornerRadius = UDim.new(0.5, 0)})
        table.insert(fills, f)
    end
    local function ring(cx, cy, r)
        local rr = r * sc - th / 2
        local f = New("Frame", {Parent = holder, BackgroundTransparency = 1, BorderSizePixel = 0,
            Position = UDim2.fromOffset(cx * sc - rr, cy * sc - rr), Size = UDim2.fromOffset(rr * 2, rr * 2)})
        New("UICorner", {Parent = f, CornerRadius = UDim.new(0.5, 0)})
        table.insert(strokes, New("UIStroke", {Parent = f, Thickness = th, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}))
    end
    local function dot(cx, cy, r)
        local rr = math.max(r * sc, th * 0.6)
        local f = New("Frame", {Parent = holder, BorderSizePixel = 0, Position = UDim2.fromOffset(cx * sc - rr, cy * sc - rr), Size = UDim2.fromOffset(rr * 2, rr * 2)})
        New("UICorner", {Parent = f, CornerRadius = UDim.new(0.5, 0)})
        table.insert(fills, f)
    end
    local function rect(x, y, w, h, rad)
        local f = New("Frame", {Parent = holder, BackgroundTransparency = 1, BorderSizePixel = 0,
            Position = UDim2.fromOffset(x * sc + th / 2, y * sc + th / 2), Size = UDim2.fromOffset(w * sc - th, h * sc - th)})
        New("UICorner", {Parent = f, CornerRadius = UDim.new(0, math.max(0, (rad or 0) * sc - th / 2))})
        table.insert(strokes, New("UIStroke", {Parent = f, Thickness = th, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}))
    end

    for _, pr in ipairs(def) do
        local k = pr[1]
        if k == "l" then
            line(pr[2], pr[3], pr[4], pr[5])
        elseif k == "p" then
            for i = 2, #pr - 3, 2 do line(pr[i], pr[i + 1], pr[i + 2], pr[i + 3]) end
        elseif k == "c" then
            ring(pr[2], pr[3], pr[4])
        elseif k == "d" then
            dot(pr[2], pr[3], pr[4])
        elseif k == "r" then
            rect(pr[2], pr[3], pr[4], pr[5], pr[6])
        elseif k == "a" then
            local cx, cy, r, a1, a2 = pr[2], pr[3], pr[4], pr[5], pr[6]
            local n = math.max(4, math.ceil(math.abs(a2 - a1) / 22))
            local px0, py0
            for i = 0, n do
                local a = math.rad(a1 + (a2 - a1) * i / n)
                local x, y = cx + math.cos(a) * r, cy + math.sin(a) * r
                if px0 then line(px0, py0, x, y) end
                px0, py0 = x, y
            end
        end
    end

    local function paint()
        local col = resolveColor(color)
        for _, f in ipairs(fills) do f.BackgroundColor3 = col end
        for _, st in ipairs(strokes) do st.Color = col end
    end
    style(holder, paint)
    return holder, paint
end

-- Emblem: removes the white box that is baked into the PNG (runtime knock-out via EditableImage), then tints it per theme
local logoLabels, logoContent = {}, nil
local function applyLogo(img)
    img.BackgroundTransparency = 1
    img.ImageTransparency = 0
    img.Image = LOGO
    New("UICorner", {Parent = img, CornerRadius = UDim.new(0.2, 0)})
    table.insert(logoLabels, img)
    style(img, function()
        img.ImageColor3 = (logoContent and Config.LogoStyle == "silhouette") and T.text or WHITE
    end)
    if logoContent then pcall(function() img.ImageContent = logoContent end) end
end
task.spawn(function()
    pcall(function()
        local AS = game:GetService("AssetService")
        local ei
        pcall(function() ei = AS:CreateEditableImageAsync(Content.fromAssetId(tonumber(Config.LogoId))) end)
        if not ei then pcall(function() ei = AS:CreateEditableImageAsync(LOGO) end) end
        if not ei then return end
        local size = ei.Size
        if size.X * size.Y > 2048 * 2048 then return end
        local buf = ei:ReadPixelsBuffer(Vector2.new(0, 0), size)
        local silhouette = Config.LogoStyle == "silhouette"
        for i = 0, size.X * size.Y - 1 do
            local o = i * 4
            local r, g, b, a = buffer.readu8(buf, o), buffer.readu8(buf, o + 1), buffer.readu8(buf, o + 2), buffer.readu8(buf, o + 3)
            local m = math.min(r, g, b)
            if silhouette then
                local na = (m >= 235) and 0 or math.min(a, 255, math.floor((255 - m) * 2))
                buffer.writeu8(buf, o, 255); buffer.writeu8(buf, o + 1, 255); buffer.writeu8(buf, o + 2, 255); buffer.writeu8(buf, o + 3, na)
            elseif m >= 238 then
                buffer.writeu8(buf, o + 3, 0)
            elseif m > 214 then
                buffer.writeu8(buf, o + 3, math.floor(a * (238 - m) / 24))
            end
            if i % 65536 == 0 then task.wait() end
        end
        ei:WritePixelsBuffer(Vector2.new(0, 0), size, buf)
        logoContent = Content.fromObject(ei)
        for _, l in ipairs(logoLabels) do pcall(function() l.ImageContent = logoContent end) end
        applyAll()
    end)
end)

-- Buttons with vector icons
local function iconButton(parent, name, size, cb, isAccent, px, props)
    local b = button(parent, "", size, cb, isAccent, props)
    drawIcon(b, name, px or 16, function() return isAccent and WHITE or T.text end, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5)})
    return b
end
local function textIconButton(parent, name, text, size, cb, isAccent, props)
    local b = button(parent, text, size, cb, isAccent, props)
    New("UIPadding", {Parent = b, PaddingLeft = UDim.new(0, 20)})
    drawIcon(b, name, 14, function() return isAccent and WHITE or T.text end, {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -14 + 0, 0.5, 0)})
    return b
end

-- A pill whose highlight state is controlled externally
local function pill(parent, text, cb)
    local active = false
    local b = New("TextButton", {Parent = parent, Size = UDim2.fromOffset(86, 26), Text = text, TextSize = 12, BorderSizePixel = 0, AutoButtonColor = false})
    corner(b, "p")
    local function paint()
        b.Font = fontB()
        b.BackgroundColor3 = active and Accent or T.input
        b.BackgroundTransparency = active and 0 or math.min(1, T.cardT * 0.6) * S.mult
        b.TextColor3 = active and WHITE or T.text
    end
    style(b, paint)
    b.MouseButton1Click:Connect(function() safeCall(cb) end)
    return b, function(v) active = v; paint() end
end

local function toggle(parent, default, cb)
    local on = default or false
    local track = New("TextButton", {Parent = parent, Size = UDim2.fromOffset(40, 22), Text = "", AutoButtonColor = false, BorderSizePixel = 0})
    corner(track, "p")
    local knob = New("Frame", {Parent = track, Size = UDim2.fromOffset(16, 16), BackgroundColor3 = WHITE, BorderSizePixel = 0,
        Position = on and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3)})
    New("UICorner", {Parent = knob, CornerRadius = UDim.new(1, 0)})
    style(track, function() track.BackgroundColor3 = on and Accent or T.off end)
    local obj = {}
    function obj.Set(v, silent)
        on = v
        tw(knob, {Position = on and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3)}, 0.15)
        tw(track, {BackgroundColor3 = on and Accent or T.off}, 0.15)
        if not silent and cb then safeCall(cb, on) end
    end
    function obj.Get() return on end
    track.MouseButton1Click:Connect(function() obj.Set(not on) end)
    obj.Frame = track
    return obj
end

local function textbox(parent, text, size, props)
    local b = New("TextBox", {Parent = parent, Size = size, Text = text, TextSize = 12, ClearTextOnFocus = false, BorderSizePixel = 0,
        PlaceholderText = "", TextXAlignment = Enum.TextXAlignment.Center})
    for k, v in pairs(props or {}) do b[k] = v end
    corner(b, "s"); paintBG(b, "input")
    style(b, function() b.TextColor3 = T.text; b.PlaceholderColor3 = T.sub; b.Font = fontR() end)
    return b
end

local function stepper(parent, val, min, max, step, cb)
    local f = New("Frame", {Parent = parent, Size = UDim2.fromOffset(104, 26), BackgroundTransparency = 1})
    local v = val
    local minus = button(f, "-", UDim2.fromOffset(26, 26))
    local box = textbox(f, tostring(v), UDim2.fromOffset(48, 26), {Position = UDim2.fromOffset(28, 0)})
    local plus = button(f, "+", UDim2.fromOffset(26, 26), nil, false, {Position = UDim2.fromOffset(78, 0)})
    local function set(n, silent)
        n = math.clamp(n, min, max)
        v = n; box.Text = tostring(v)
        if not silent and cb then safeCall(cb, v) end
    end
    minus.MouseButton1Click:Connect(function() set(v - step) end)
    plus.MouseButton1Click:Connect(function() set(v + step) end)
    box.FocusLost:Connect(function()
        local n = tonumber(box.Text)
        if n then set(n) else box.Text = tostring(v) end
    end)
    return {Set = function(n) set(n, true) end, Get = function() return v end, Frame = f}
end

local function slider(parent, min, max, val, cb, size, pos)
    local bar = New("Frame", {Parent = parent, Size = size or UDim2.new(1, 0, 0, 6), Position = pos or UDim2.new(), BorderSizePixel = 0})
    paintBG(bar, "off"); corner(bar, "p")
    local fill = New("Frame", {Parent = bar, Size = UDim2.fromScale(0, 1), BorderSizePixel = 0})
    accentBG(fill); corner(fill, "p")
    local knob = New("Frame", {Parent = bar, Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = WHITE, BorderSizePixel = 0})
    New("UICorner", {Parent = knob, CornerRadius = UDim.new(1, 0)})
    local hit = New("TextButton", {Parent = bar, Size = UDim2.new(1, 0, 0, 24), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), BackgroundTransparency = 1, Text = ""})
    local v, dragging = val, false
    local function render()
        local a = math.clamp((v - min) / (max - min), 0, 1)
        fill.Size = UDim2.fromScale(a, 1)
        knob.Position = UDim2.new(a, 0, 0.5, 0)
    end
    local function setFrom(x)
        local a = math.clamp((x - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X), 0, 1)
        v = math.floor(min + (max - min) * a + 0.5)
        render()
        if cb then cb(v) end
    end
    hit.InputBegan:Connect(function(i)
        if i.UserInputType == MB1 or i.UserInputType == TOUCH then dragging = true; setFrom(i.Position.X) end
    end)
    connect(UIS.InputChanged, function(i)
        if dragging and (i.UserInputType == MMOVE or i.UserInputType == TOUCH) then setFrom(i.Position.X) end
    end)
    connect(UIS.InputEnded, function(i)
        if i.UserInputType == MB1 or i.UserInputType == TOUCH then dragging = false end
    end)
    render()
    return {Set = function(n) v = math.clamp(n, min, max); render() end, Get = function() return v end, Bar = bar}
end

-- In-flow dropdown (expands downward inside AutomaticSize containers)
local function dropdown(parent, getOptions, onSelect, default, width)
    local holder = New("Frame", {Parent = parent, Size = UDim2.fromOffset(width or 150, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1})
    list(holder, 3)
    local cur = default or "Select"
    local btn = button(holder, cur .. "  v", UDim2.new(1, 0, 0, 28))
    local box = New("Frame", {Parent = holder, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Visible = false})
    list(box, 2)
    local obj = {}
    function obj.Rebuild()
        for _, c in ipairs(box:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
        for _, o in ipairs(getOptions()) do
            button(box, o, UDim2.new(1, 0, 0, 24), function()
                cur = o; btn.Text = o .. "  v"; box.Visible = false
                onSelect(o)
            end)
        end
    end
    function obj.Set(o) cur = o; btn.Text = o .. "  v" end
    function obj.Get() return cur end
    btn.MouseButton1Click:Connect(function() obj.Rebuild(); box.Visible = not box.Visible end)
    return obj
end

local function draggable(handle, target, onTap)
    local drag, moved, start, orig = false, false, nil, nil
    connect(handle.InputBegan, function(i)
        if i.UserInputType == MB1 or i.UserInputType == TOUCH then
            drag, moved, start, orig = true, false, i.Position, target.Position
            local c
            c = i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then
                    drag = false
                    c:Disconnect()
                    if not moved and onTap then onTap() end
                end
            end)
        end
    end)
    connect(UIS.InputChanged, function(i)
        if drag and (i.UserInputType == MMOVE or i.UserInputType == TOUCH) then
            local d = i.Position - start
            if d.Magnitude > 6 then moved = true end
            if moved then
                target.Position = UDim2.new(orig.X.Scale, orig.X.Offset + d.X, orig.Y.Scale, orig.Y.Offset + d.Y)
            end
        end
    end)
end

------------------------------------------------------------------------
-- 3. WINDOW SHELL
------------------------------------------------------------------------
local gui = New("ScreenGui", {Name = "SILO", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true, DisplayOrder = 999})
pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
do
    local targets = {
        function() return game:GetService("CoreGui") end,
        function() return gethui and gethui() end,
        function() return LP:WaitForChild("PlayerGui", 10) end,
    }
    for _, get in ipairs(targets) do
        local ok, p = pcall(get)
        if ok and p then
            pcall(function() gui.Parent = p end)
            if gui.Parent then break end
        end
    end
end

-- Toasts
local toastHolder = New("Frame", {Parent = gui, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 10),
    Size = UDim2.fromOffset(340, 10), AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 50})
list(toastHolder, 6, nil, Enum.HorizontalAlignment.Center)
toast = function(text, kind, dur)
    if S.toasts == false and kind ~= "bad" then return end
    local col = kind == "bad" and BAD or (kind == "good" and GOOD or Accent)
    local f = New("Frame", {Parent = toastHolder, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BorderSizePixel = 0,
        BackgroundColor3 = T.card, BackgroundTransparency = 1, ZIndex = 51})
    New("UICorner", {Parent = f, CornerRadius = UDim.new(0, 10)})
    local st = New("UIStroke", {Parent = f, Color = col, Thickness = 1.5, Transparency = 1})
    pad(f, 9)
    local l = New("TextLabel", {Parent = f, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = text,
        TextWrapped = true, TextSize = 13, Font = Enum.Font.GothamBold, TextColor3 = T.text, TextTransparency = 1, ZIndex = 52})
    tw(f, {BackgroundTransparency = 0.05}, 0.2); tw(st, {Transparency = 0}, 0.2); tw(l, {TextTransparency = 0}, 0.2)
    task.delay(dur or 3, function()
        if f.Parent then
            tw(f, {BackgroundTransparency = 1}, 0.25); tw(st, {Transparency = 1}, 0.25); tw(l, {TextTransparency = 1}, 0.25)
            task.wait(0.3)
            f:Destroy()
        end
    end)
end

-- Main window
local DESIGN_W, DESIGN_H = 660, 420
local SIZE_ORDER = {"Small", "Medium", "Large"}
-- Medium is exactly 2x Small, Large is exactly 2x Medium. Tune Small here; everything else follows.
local SMALL_SCALE = 0.6
local SIZE_SCALE = {Small = SMALL_SCALE, Medium = SMALL_SCALE * 2, Large = SMALL_SCALE * 4}
local sizeName = "Medium"
local function targetScale()
    local v = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
    return math.max(0.35, math.min(SIZE_SCALE[sizeName] * S.uiScale, (v.X - 24) / DESIGN_W, (v.Y - 24) / DESIGN_H))
end

local shadow = New("ImageLabel", {Parent = gui, BackgroundTransparency = 1, Image = "rbxassetid://6014261993", ImageColor3 = Color3.new(0, 0, 0),
    ImageTransparency = 0.5, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(49, 49, 450, 450), AnchorPoint = Vector2.new(0.5, 0.5), Visible = false, ZIndex = 0})

local main = New("Frame", {Name = "Main", Parent = gui, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(DESIGN_W, DESIGN_H), BorderSizePixel = 0, ClipsDescendants = true, Visible = false})
local mainScale = New("UIScale", {Parent = main, Scale = targetScale()})
local mainGrad = New("UIGradient", {Parent = main, Enabled = false})
corner(main); stroke(main)
style(main, function()
    if T.grad and not S.low then
        main.BackgroundColor3 = WHITE
        mainGrad.Color = ColorSequence.new(T.grad[1], T.grad[2])
        mainGrad.Rotation = T.grad[3]
        mainGrad.Enabled = true
    else
        main.BackgroundColor3 = T.bg
        mainGrad.Enabled = false
    end
    main.BackgroundTransparency = math.min(1, T.bgT * S.mult + (1 - S.opac) * 0.7)
    shadow.Visible = main.Visible and not S.low
end)
local function syncShadow()
    shadow.Position = main.Position
    shadow.Size = UDim2.fromOffset(DESIGN_W * mainScale.Scale + 46, DESIGN_H * mainScale.Scale + 46)
    shadow.Visible = main.Visible and not S.low
end
mainScale:GetPropertyChangedSignal("Scale"):Connect(syncShadow)
main:GetPropertyChangedSignal("Position"):Connect(syncShadow)
main:GetPropertyChangedSignal("Visible"):Connect(syncShadow)

-- Header
local header = frame(main, "panel", UDim2.new(1, 0, 0, 46))
local logo = New("ImageLabel", {Parent = header, BackgroundTransparency = 1, BorderSizePixel = 0, ImageTransparency = 0, Size = UDim2.fromOffset(30, 30), Position = UDim2.fromOffset(12, 8), ScaleType = Enum.ScaleType.Fit})
applyLogo(logo)
label(header, "SILO", 17, "text", true, {Position = UDim2.fromOffset(46, 8), Size = UDim2.fromOffset(60, 30), TextYAlignment = Enum.TextYAlignment.Center})

local tabHolder = New("Frame", {Parent = header, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(318, 30)})
list(tabHolder, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)

local winCtl = New("Frame", {Parent = header, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(66, 28)})
list(winCtl, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)

local content = New("Frame", {Parent = main, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 46), Size = UDim2.new(1, 0, 1, -46), ClipsDescendants = true})
local pages = {}
local pageUS = {}
for _, n in ipairs({"Home", "Cloud", "Settings", "Hub", "Games", "GameDetail"}) do
    pages[n] = New("Frame", {Name = n, Parent = content, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false,
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5)})
    pageUS[n] = New("UIScale", {Parent = pages[n], Scale = 1})
end

-- Theme effects: every theme has its own animated ambience (particles + a pulsing window border)
do
    local rng = Random.new()
    local NSK = NumberSequenceKeypoint.new
    local W, H = DESIGN_W, DESIGN_H
    local FX = {
        ["SILO Midnight"] = {pulse = 0.9, "stars", "comet"},
        ["Frosted Glass"] = {pulse = 0.6, "bokeh"},
        ["AMOLED Void"] = {pulse = 1.1, "stars", "comet", "sweep"},
        ["Cyberpunk Neon"] = {pulse = 3, "neon"},
        ["Emerald Matrix"] = {pulse = 1.6, "rain"},
        ["Crimson Obsidian"] = {pulse = 1.2, "embers"},
        ["Arctic Light"] = {pulse = 0.7, "sparkle"},
        ["Royal Gold"] = {pulse = 1, "sparkle", "sweep"},
        ["Vaporwave Dusk"] = {pulse = 1.8, "shapes"},
        ["Retro Terminal"] = {pulse = 2.4, "crt"},
        ["Christmas"] = {pulse = 0.8, "snow", "lights"},
        ["Winter Frost"] = {pulse = 0.7, "snow", "sparkle"},
    }
    Config.ThemeFX = FX
    for n, d in pairs(Config.DesignFX or {}) do FX[n] = d end
    local KIND = {snow = {40, "back"}, stars = {28, "back"}, sparkle = {22, "back"}, bokeh = {12, "back"}, embers = {26, "back"},
        shapes = {14, "back"}, rain = {26, "back"}, neon = {9, "top"}, comet = {2, "back"}, lights = {9, "top"}, crt = {2, "top"}, sweep = {1, "top"},
        petals = {26, "back"}, bubbles = {16, "back"}, fireflies = {16, "back"}, aurora = {3, "back"}, pixels = {20, "back"}, scan = {1, "top"}, glitch = {3, "top"},
        ripples = {4, "back"}, confetti = {30, "back"}, orbits = {10, "back"}, waves = {18, "back"}, dust = {24, "back"}, mist = {5, "back"}, grid = {10, "back"}, eq = {20, "back"}, lightning = {1, "top"}}
    local LIGHTS = {C3(239, 68, 68), C3(250, 204, 21), C3(74, 222, 128), C3(56, 189, 248)}
    local SHAPE = {C3(255, 110, 199), C3(90, 220, 255), C3(170, 100, 255)}
    local CH = "01ABCDEF<>/+*"
    local function rc() local n = rng:NextInteger(1, #CH) return CH:sub(n, n) end

    -- ===== extra effect kinds (v2.18): petals bubbles fireflies aurora pixels scan glitch ripples confetti orbits waves dust mist grid eq lightning
    local NEWINIT, NEWUPD, NEWCOL = {}, {}, {}
    local function acc2()
        if T.accent2 then return T.accent2 end
        local h, s, v = Accent:ToHSV()
        return Color3.fromHSV((h + 0.12) % 1, s, v)
    end
    local CONF = {C3(255, 79, 163), C3(61, 217, 235), C3(255, 214, 10), C3(139, 92, 255), C3(74, 222, 128)}
    local function snap8(n) return math.floor(n / 8) * 8 end

    NEWINIT.petals = function(p, f, g, idx)
        local n = rng:NextInteger(5, 9)
        f.Size = UDim2.fromOffset(n, math.floor(n * 0.6)); p.sz = n
        p.v = rng:NextNumber(14, 34); p.sw = rng:NextNumber(10, 30); p.spin = rng:NextNumber(-90, 90)
        p.rot = rng:NextNumber(0, 360); p.base = rng:NextNumber(0.1, 0.4)
    end
    NEWUPD.petals = function(p, f, dt, t)
        p.y += p.v * dt
        if p.y > H + 10 then p.y = -10; p.x = rng:NextNumber(0, W) end
        p.rot += p.spin * dt
        f.Rotation = p.rot; f.BackgroundTransparency = p.base
        f.Position = UDim2.fromOffset(p.x + math.sin(t * 0.8 + p.ph) * p.sw, p.y)
    end
    NEWCOL.petals = function(p) return (p.idx % 2 == 0) and Accent:Lerp(WHITE, 0.45) or acc2():Lerp(WHITE, 0.3) end

    NEWINIT.bubbles = function(p, f, g, idx)
        local n = rng:NextInteger(8, 26)
        f.Size = UDim2.fromOffset(n, n); p.sz = n
        p.vy = -rng:NextNumber(10, 30); p.sw = rng:NextNumber(4, 14)
        p.st.Enabled = true; p.st.Thickness = 1; p.st.Transparency = 0.45
    end
    NEWUPD.bubbles = function(p, f, dt, t)
        p.y += p.vy * dt
        if p.y < -p.sz then p.y = H + p.sz; p.x = rng:NextNumber(0, W) end
        f.BackgroundTransparency = 0.88
        f.Position = UDim2.fromOffset(p.x + math.sin(t * 0.9 + p.ph) * p.sw, p.y)
    end
    NEWCOL.bubbles = function(p) return Accent:Lerp(WHITE, 0.5) end

    NEWINIT.fireflies = function(p, f, g, idx)
        local n = rng:NextInteger(3, 5)
        f.Size = UDim2.fromOffset(n, n)
        p.bx, p.by = rng:NextNumber(0, W), rng:NextNumber(20, H)
        p.ax, p.ay = rng:NextNumber(20, 70), rng:NextNumber(14, 40)
        p.fa, p.fb, p.pv = rng:NextNumber(0.15, 0.5), rng:NextNumber(0.2, 0.6), rng:NextNumber(1, 3)
    end
    NEWUPD.fireflies = function(p, f, dt, t)
        f.Position = UDim2.fromOffset(p.bx + math.sin(t * p.fa + p.ph) * p.ax, p.by + math.cos(t * p.fb + p.ph * 1.7) * p.ay)
        f.BackgroundTransparency = 0.1 + 0.85 * (0.5 + 0.5 * math.sin(t * p.pv + p.ph))
    end
    NEWCOL.fireflies = function(p) return C3(210, 255, 110):Lerp(Accent, 0.3) end

    NEWINIT.aurora = function(p, f, g, idx)
        f.Size = UDim2.fromOffset(W * 1.2, rng:NextInteger(50, 90))
        p.cr.CornerRadius = UDim.new(0.5, 0)
        p.x = W / 2; p.y = H * (0.12 + 0.22 * ((idx - 1) % 3))
        f.Rotation = rng:NextNumber(-8, 8); f.BackgroundTransparency = 0.1
        g.Enabled = true; g.Rotation = 0; g.Transparency = NumberSequence.new({NSK(0, 1), NSK(0.5, 0.72), NSK(1, 1)})
    end
    NEWUPD.aurora = function(p, f, dt, t)
        f.Position = UDim2.fromOffset(p.x + math.sin(t * 0.25 + p.ph) * 50, p.y + math.sin(t * 0.4 + p.ph) * 14)
    end
    NEWCOL.aurora = function(p)
        local m = p.idx % 3
        if m == 1 then return Accent elseif m == 2 then return acc2() end
        return Accent:Lerp(acc2(), 0.5)
    end

    NEWINIT.pixels = function(p, f, g, idx)
        local n = rng:NextInteger(4, 6)
        f.Size = UDim2.fromOffset(n, n); p.cr.CornerRadius = UDim.new(0, 0)
        p.v = rng:NextNumber(0.6, 2); p.last = -1
        p.x, p.y = snap8(p.x), snap8(p.y)
    end
    NEWUPD.pixels = function(p, f, dt, t)
        local ph = math.floor(t * p.v + p.ph)
        if ph ~= p.last then
            p.last = ph
            if ph % 2 == 0 then p.x = snap8(rng:NextNumber(0, W)); p.y = snap8(rng:NextNumber(0, H)) end
        end
        f.BackgroundTransparency = (ph % 2 == 0) and 0.15 or 1
        f.Position = UDim2.fromOffset(p.x, p.y)
    end
    NEWCOL.pixels = function(p) return (p.idx % 3 == 0) and acc2() or Accent end

    NEWINIT.scan = function(p, f, g, idx)
        f.Size = UDim2.fromOffset(W, 14); p.cr.CornerRadius = UDim.new(0, 0)
        p.x = W / 2; p.y = -10; p.v = rng:NextNumber(70, 110); f.BackgroundTransparency = 0.1
        g.Enabled = true; g.Rotation = 90; g.Transparency = NumberSequence.new({NSK(0, 1), NSK(0.5, 0.55), NSK(1, 1)})
    end
    NEWUPD.scan = function(p, f, dt, t)
        p.y += p.v * dt
        if p.y > H + 14 then p.y = -14 end
        f.Position = UDim2.fromOffset(p.x, p.y)
    end
    NEWCOL.scan = function(p) return Accent end

    NEWINIT.glitch = function(p, f, g, idx)
        f.Size = UDim2.fromOffset(80, 3); p.cr.CornerRadius = UDim.new(0, 0)
        p.wait = rng:NextNumber(0.3, 2); p.on = false; f.BackgroundTransparency = 1
    end
    NEWUPD.glitch = function(p, f, dt, t)
        p.wait -= dt
        if p.wait > 0 then return end
        if p.on then
            p.on = false; p.wait = rng:NextNumber(0.4, 2.5); f.BackgroundTransparency = 1
        else
            p.on = true; p.wait = rng:NextNumber(0.04, 0.12)
            f.Size = UDim2.fromOffset(rng:NextInteger(60, 220), rng:NextInteger(2, 8))
            f.Position = UDim2.fromOffset(rng:NextNumber(0, W), rng:NextNumber(0, H))
            f.BackgroundTransparency = 0.3
        end
    end
    NEWCOL.glitch = function(p) return (p.idx % 2 == 0) and acc2() or Accent end

    NEWINIT.ripples = function(p, f, g, idx)
        f.BackgroundTransparency = 1
        p.st.Enabled = true
        p.life = rng:NextNumber(2.2, 3.6); p.age = rng:NextNumber(0, p.life)
    end
    NEWUPD.ripples = function(p, f, dt, t)
        p.age += dt
        if p.age >= p.life then p.age = 0; p.x = rng:NextNumber(0, W); p.y = rng:NextNumber(0, H) end
        local k = p.age / p.life
        local r = 8 + k * 80
        f.Size = UDim2.fromOffset(r * 2, r * 2)
        p.st.Transparency = 0.25 + 0.75 * k
        p.st.Thickness = math.max(0.5, 2 * (1 - k))
        f.Position = UDim2.fromOffset(p.x, p.y)
    end
    NEWCOL.ripples = function(p) return Accent end

    NEWINIT.confetti = function(p, f, g, idx)
        f.Size = UDim2.fromOffset(4, 8); p.cr.CornerRadius = UDim.new(0, 0)
        p.v = rng:NextNumber(30, 70); p.sw = rng:NextNumber(8, 24); p.spin = rng:NextNumber(-240, 240)
        p.rot = rng:NextNumber(0, 360)
    end
    NEWUPD.confetti = function(p, f, dt, t)
        p.y += p.v * dt
        if p.y > H + 10 then p.y = -10; p.x = rng:NextNumber(0, W) end
        p.rot += p.spin * dt
        f.Rotation = p.rot; f.BackgroundTransparency = 0.1
        f.Size = UDim2.fromOffset(2 + 4 * math.abs(math.sin(t * 3 + p.ph)), 8)
        f.Position = UDim2.fromOffset(p.x + math.sin(t * 0.9 + p.ph) * p.sw, p.y)
    end
    NEWCOL.confetti = function(p) return CONF[p.idx % 5 + 1] end

    NEWINIT.orbits = function(p, f, g, idx)
        local n = rng:NextInteger(3, 5)
        f.Size = UDim2.fromOffset(n, n)
        local cs = {Vector2.new(W * 0.78, H * 0.5), Vector2.new(W * 0.2, H * 0.7), Vector2.new(W * 0.5, H * 0.3)}
        p.c = cs[idx % 3 + 1]; p.R = 22 + (idx % 4) * 14
        p.w = (0.4 + 0.15 * (idx % 5)) * ((idx % 2 == 0) and 1 or -1)
        p.a = rng:NextNumber(0, 6.28); p.base = rng:NextNumber(0.2, 0.6)
    end
    NEWUPD.orbits = function(p, f, dt, t)
        p.a += p.w * dt
        f.BackgroundTransparency = p.base
        f.Position = UDim2.fromOffset(p.c.X + math.cos(p.a) * p.R, p.c.Y + math.sin(p.a) * p.R * 0.55)
    end
    NEWCOL.orbits = function(p) return (p.idx % 2 == 0) and Accent or acc2() end

    NEWINIT.waves = function(p, f, g, idx)
        f.Size = UDim2.fromOffset(4, 4); p.x = (idx - 0.5) * (W / 18); p.y0 = H - 16
    end
    NEWUPD.waves = function(p, f, dt, t)
        local s = math.sin(t * 1.8 + p.idx * 0.55)
        f.BackgroundTransparency = 0.35 + 0.3 * (0.5 + 0.5 * s)
        f.Position = UDim2.fromOffset(p.x, p.y0 + s * 9)
    end
    NEWCOL.waves = function(p) return Accent:Lerp(acc2(), p.idx / 18) end

    NEWINIT.dust = function(p, f, g, idx)
        local n = rng:NextInteger(1, 2)
        f.Size = UDim2.fromOffset(n, n)
        p.vx, p.vy = rng:NextNumber(-8, 8), rng:NextNumber(-8, 8); p.base = rng:NextNumber(0.4, 0.8)
    end
    NEWUPD.dust = function(p, f, dt, t)
        p.x += p.vx * dt; p.y += p.vy * dt
        if p.x < -4 then p.x = W + 4 elseif p.x > W + 4 then p.x = -4 end
        if p.y < -4 then p.y = H + 4 elseif p.y > H + 4 then p.y = -4 end
        f.BackgroundTransparency = math.clamp(p.base + 0.2 * math.sin(t + p.ph), 0, 1)
        f.Position = UDim2.fromOffset(p.x, p.y)
    end
    NEWCOL.dust = function(p, light) return light and Accent or WHITE end

    NEWINIT.mist = function(p, f, g, idx)
        local n = rng:NextInteger(100, 170)
        f.Size = UDim2.fromOffset(n, n); p.sz = n
        p.vx = rng:NextNumber(4, 14) * ((idx % 2 == 0) and 1 or -1); p.base = rng:NextNumber(0.93, 0.97)
    end
    NEWUPD.mist = function(p, f, dt, t)
        p.x += p.vx * dt
        if p.x > W + p.sz then p.x = -p.sz elseif p.x < -p.sz then p.x = W + p.sz end
        f.BackgroundTransparency = p.base
        f.Position = UDim2.fromOffset(p.x, p.y)
    end
    NEWCOL.mist = function(p) return (p.idx % 2 == 0) and Accent or acc2() end

    NEWINIT.grid = function(p, f, g, idx)
        f.Size = UDim2.fromOffset(W, 1); p.cr.CornerRadius = UDim.new(0, 0)
        p.x = W / 2; p.phase0 = (idx - 1) / 10
    end
    NEWUPD.grid = function(p, f, dt, t)
        local ph = (p.phase0 + t * 0.12) % 1
        f.Size = UDim2.fromOffset(W, 1 + 2 * ph)
        f.BackgroundTransparency = 0.15 + 0.75 * (1 - ph)
        f.Position = UDim2.fromOffset(W / 2, H * 0.5 + H * 0.5 * ph * ph)
    end
    NEWCOL.grid = function(p) return (p.idx % 2 == 0) and Accent or acc2() end

    NEWINIT.eq = function(p, f, g, idx)
        f.AnchorPoint = Vector2.new(0.5, 1)
        p.cr.CornerRadius = UDim.new(0, 2)
        p.bw = W / 20 * 0.7
        f.Size = UDim2.fromOffset(p.bw, 10)
        p.x = (idx - 0.5) * (W / 20); p.y = H; p.fr = rng:NextNumber(1.8, 5)
    end
    NEWUPD.eq = function(p, f, dt, t)
        local h = 6 + (0.5 + 0.5 * math.sin(t * p.fr + p.ph)) * (0.5 + 0.5 * math.sin(t * 0.7 + p.idx)) * 40
        f.Size = UDim2.fromOffset(p.bw, h)
        f.BackgroundTransparency = 0.55
        f.Position = UDim2.fromOffset(p.x, H)
    end
    NEWCOL.eq = function(p) return Accent:Lerp(acc2(), p.idx / 20) end

    NEWINIT.lightning = function(p, f, g, idx)
        f.Size = UDim2.fromOffset(W, H); p.cr.CornerRadius = UDim.new(0, 0)
        p.x, p.y = W / 2, H / 2; p.wait = rng:NextNumber(2, 6); p.flash = 0; f.BackgroundTransparency = 1
    end
    NEWUPD.lightning = function(p, f, dt, t)
        if p.flash > 0 then
            p.flash -= dt
            local k = math.max(p.flash, 0) / 0.4
            local flick = (math.floor(p.flash * 30) % 2 == 0) and 1 or 0.55
            f.BackgroundTransparency = 1 - 0.28 * k * flick
        else
            f.BackgroundTransparency = 1
            p.wait -= dt
            if p.wait <= 0 then p.flash = 0.4; p.wait = rng:NextNumber(2.5, 7) end
        end
    end
    NEWCOL.lightning = function(p) return C3(210, 225, 255) end

    local back = New("Frame", {Name = "ThemeFXBack", Parent = main,  BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 0, ClipsDescendants = true})
    local top = New("Frame", {Name = "ThemeFXTop", Parent = main, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 20, ClipsDescendants = true})
    back:SetAttribute("NoI18N", true); top:SetAttribute("NoI18N", true)

    local pool = {}
    for i = 1, 96 do
        local f = New("TextLabel", {Parent = back, BackgroundColor3 = WHITE, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Text = "", TextSize = 12,
            Font = Enum.Font.Code, TextColor3 = WHITE, ZIndex = 1, Visible = false})
        local cr = New("UICorner", {Parent = f, CornerRadius = UDim.new(1, 0)})
        pool[i] = {f = f, cr = cr, g = New("UIGradient", {Parent = f, Enabled = false}), st = New("UIStroke", {Parent = f, Enabled = false, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})}
    end

    local function init(p, kind, idx)
        local f, g = p.f, p.g
        p.kind, p.idx = kind, idx
        p.x, p.y = rng:NextNumber(0, W), rng:NextNumber(0, H)
        p.ph, p.sw, p.ice, p.rot = rng:NextNumber(0, 6.28), rng:NextNumber(6, 16), rng:NextNumber() < 0.4, 0
        f.Parent = (KIND[kind][2] == "top") and top or back
        f.Rotation = 0; f.Text = ""; f.TextTransparency = 0; f.BackgroundTransparency = 0
        g.Enabled = false; g.Rotation = 0
        f.AnchorPoint = Vector2.new(0.5, 0.5); p.st.Enabled = false
        p.cr.CornerRadius = UDim.new(1, 0)
        local function sz(n) p.sz = n; f.Size = UDim2.fromOffset(n, n) end
        if kind == "snow" then
            sz(rng:NextInteger(2, 5)); p.v = rng:NextNumber(16, 42); p.base = rng:NextNumber(0.15, 0.5)
        elseif kind == "stars" then
            sz(rng:NextInteger(1, 3)); p.v = rng:NextNumber(1, 3.2)
        elseif kind == "sparkle" then
            sz(rng:NextInteger(3, 5)); f.Rotation = 45; p.cr.CornerRadius = UDim.new(0, 0); p.v = rng:NextNumber(1.2, 3.5)
        elseif kind == "bokeh" then
            sz(rng:NextInteger(14, 40)); p.vy = -rng:NextNumber(6, 18); p.base = rng:NextNumber(0.86, 0.94)
        elseif kind == "embers" then
            sz(rng:NextInteger(2, 4)); p.vy = -rng:NextNumber(18, 46)
        elseif kind == "shapes" then
            sz(rng:NextInteger(8, 18)); p.cr.CornerRadius = UDim.new(0, p.ice and 0 or 99); p.vy = -rng:NextNumber(10, 24)
            p.spin = rng:NextNumber(-40, 40); p.base = rng:NextNumber(0.55, 0.75)
        elseif kind == "rain" then
            f.BackgroundTransparency = 1; f.Size = UDim2.fromOffset(12, 14); f.Text = rc(); p.sz = 14
            p.x = math.floor(rng:NextNumber(0, W) / 14) * 14 + 7; p.v = rng:NextNumber(50, 120)
        elseif kind == "neon" then
            f.Size = UDim2.fromOffset(rng:NextInteger(40, 120), rng:NextInteger(1, 2)); p.cr.CornerRadius = UDim.new(0, 0)
            p.v = rng:NextNumber(150, 380) * (p.ice and 1 or -1); p.base = rng:NextNumber(0.35, 0.7); p.y = rng:NextNumber(50, H - 10)
            g.Enabled = true; g.Rotation = p.ice and 0 or 180; g.Transparency = NumberSequence.new({NSK(0, 1), NSK(1, 0)})
        elseif kind == "crt" then
            f.Size = UDim2.fromOffset(W, 26); p.cr.CornerRadius = UDim.new(0, 0); p.x = W / 2; p.y = (idx == 1) and -13 or H / 2; p.v = rng:NextNumber(35, 60)
            g.Enabled = true; g.Rotation = 90; g.Transparency = NumberSequence.new({NSK(0, 1), NSK(0.5, 0.9), NSK(1, 1)})
        elseif kind == "comet" then
            f.Size = UDim2.fromOffset(70, 2); f.Rotation = 25; p.cr.CornerRadius = UDim.new(0, 0)
            p.wait = rng:NextNumber(0, 4); p.x = rng:NextNumber(-100, W * 0.5); p.y = rng:NextNumber(0, H * 0.4); p.v = rng:NextNumber(320, 480)
            g.Enabled = true; g.Rotation = 0; g.Transparency = NumberSequence.new({NSK(0, 1), NSK(1, 0)})
        elseif kind == "lights" then
            sz(6); p.x = (idx - 0.5) * (W / 9); p.y = 6 + (idx % 2) * 5; p.v = rng:NextNumber(1.5, 3)
        elseif kind == "sweep" then
            f.Size = UDim2.fromOffset(70, H * 1.8); f.Rotation = 18; p.cr.CornerRadius = UDim.new(0, 0); p.x = -150; p.y = H / 2
            g.Enabled = true; g.Transparency = NumberSequence.new({NSK(0, 1), NSK(0.5, 0.84), NSK(1, 1)})
        elseif NEWINIT[kind] then
            NEWINIT[kind](p, f, g, idx)
        end
        f.Position = UDim2.fromOffset(p.x, p.y)
        f.Visible = true
    end

    local current = nil
    local function rebuild(def)
        for _, p in ipairs(pool) do p.kind = nil; p.f.Visible = false end
        if not def then return end
        local n = 0
        for _, kind in ipairs(def) do
            for k = 1, KIND[kind][1] do
                n += 1
                if pool[n] then init(pool[n], kind, k) end
            end
        end
    end

    local function recolor()
        local light = T.bg.R > 0.7
        for _, p in ipairs(pool) do
            local k = p.kind
            if k then
                local c = WHITE
                if k == "snow" then c = light and C3(140, 175, 215) or (p.ice and C3(190, 230, 255) or WHITE)
                elseif k == "stars" then c = light and Accent or (p.ice and Accent:Lerp(WHITE, 0.5) or WHITE)
                elseif k == "sparkle" then c = (T.name == "Royal Gold") and C3(255, 214, 90) or Accent:Lerp(WHITE, light and 0 or 0.4)
                elseif k == "bokeh" then c = p.ice and Accent:Lerp(WHITE, 0.5) or WHITE
                elseif k == "embers" then c = p.ice and C3(255, 140, 60) or Accent
                elseif k == "shapes" then c = SHAPE[p.idx % 3 + 1]
                elseif k == "rain" or k == "crt" then c = Accent
                elseif k == "neon" then c = p.ice and C3(0, 230, 255) or C3(255, 0, 200)
                elseif k == "comet" then c = WHITE
                elseif k == "lights" then c = LIGHTS[p.idx % 4 + 1]
                elseif k == "sweep" then c = light and Accent or WHITE
                elseif NEWCOL[k] then c = NEWCOL[k](p, light) end
                if k == "rain" then p.f.TextColor3 = c else p.f.BackgroundColor3 = c end
                if p.st.Enabled then p.st.Color = c end
            end
        end
    end

    style(back, function()
        local def = FX[T.name]
        local on = def ~= nil and S.snow and not S.low
        back.Visible = on; top.Visible = on
        local key = on and T.name or ""
        if key ~= current then current = key; rebuild(on and def or nil) end
        recolor()
    end)

    local ms = main:FindFirstChildOfClass("UIStroke")
    loop("themefx", RunService.Heartbeat, function(dt)
        if not main.Visible or not back.Visible then return end
        local def = FX[T.name]
        if not def then return end
        local t = os.clock()
        if ms and S.anim then
            local a = 0.5 + 0.5 * math.sin(t * def.pulse * 2)
            ms.Color = T.stroke:Lerp(Accent, 0.2 + 0.8 * a)
            ms.Transparency = math.clamp((T.strokeT or 0.25) - 0.2 * a, 0, 1)
        end
        if def.spin and S.anim and mainGrad.Enabled and T.grad then mainGrad.Rotation = (T.grad[3] + t * def.spin) % 360 end
        for _, p in ipairs(pool) do
            local k, f = p.kind, p.f
            if k == "snow" then
                p.y += p.v * dt
                if p.y > H + 6 then p.y = -6; p.x = rng:NextNumber(0, W) end
                local fade = math.clamp((p.y - H * 0.72) / (H * 0.28), 0, 1)
                f.BackgroundTransparency = p.base + (1 - p.base) * fade
                f.Position = UDim2.fromOffset(p.x + math.sin(t * 0.9 + p.ph) * p.sw, p.y)
            elseif k == "stars" or k == "sparkle" then
                f.BackgroundTransparency = 0.12 + 0.85 * (0.5 + 0.5 * math.sin(t * p.v + p.ph))
            elseif k == "bokeh" or k == "embers" or k == "shapes" then
                p.y += p.vy * dt
                if p.y < -p.sz then p.y = H + p.sz; p.x = rng:NextNumber(0, W) end
                if k == "embers" then f.BackgroundTransparency = 0.1 + 0.9 * (1 - math.clamp(p.y / H, 0, 1))
                else f.BackgroundTransparency = p.base end
                if k == "shapes" then p.rot += p.spin * dt; f.Rotation = p.rot end
                f.Position = UDim2.fromOffset(p.x + math.sin(t * 0.5 + p.ph) * p.sw, p.y)
            elseif k == "rain" then
                p.y += p.v * dt
                if p.y > H + 14 then p.y = -14; p.x = math.floor(rng:NextNumber(0, W) / 14) * 14 + 7 end
                if rng:NextNumber() < dt * 3 then f.Text = rc() end
                f.TextTransparency = 0.1 + 0.8 * math.clamp(p.y / H, 0, 1)
                f.Position = UDim2.fromOffset(p.x, p.y)
            elseif k == "neon" then
                p.x += p.v * dt
                if (p.v > 0 and p.x > W + 140) or (p.v < 0 and p.x < -140) then
                    p.x = p.v > 0 and -140 or W + 140; p.y = rng:NextNumber(50, H - 10)
                end
                f.BackgroundTransparency = p.base + 0.15 * math.sin(t * 20 + p.ph)
                f.Position = UDim2.fromOffset(p.x, p.y)
            elseif k == "crt" then
                p.y += p.v * dt
                if p.y > H + 20 then p.y = -20 end
                f.Position = UDim2.fromOffset(p.x, p.y)
            elseif k == "comet" then
                if p.wait > 0 then
                    p.wait -= dt; f.BackgroundTransparency = 1
                else
                    local a = math.rad(25)
                    p.x += math.cos(a) * p.v * dt; p.y += math.sin(a) * p.v * dt
                    f.BackgroundTransparency = 0.05
                    f.Position = UDim2.fromOffset(p.x, p.y)
                    if p.x > W + 100 or p.y > H + 50 then
                        p.wait = rng:NextNumber(2, 6); p.x = rng:NextNumber(-100, W * 0.5); p.y = rng:NextNumber(-20, H * 0.4)
                    end
                end
            elseif k == "lights" then
                f.BackgroundTransparency = 0.05 + 0.75 * (0.5 + 0.5 * math.sin(t * p.v + p.ph))
            elseif k == "sweep" then
                p.x += 150 * dt
                if p.x > W + 420 then p.x = -150 end
                f.Position = UDim2.fromOffset(p.x, p.y)
            elseif NEWUPD[k] then
                NEWUPD[k](p, f, dt, t)
            end
        end
    end)
end

-- Tabs
local TABS = {{"Home", "Home"}, {"Cloud", "Cloud"}, {"Settings", "Settings"}}
local tabBtns, tabIconPaint, currentPage = {}, {}, "Home"
local tabWas = {}
local function refreshTabs()
    local hl = (currentPage == "Hub" or currentPage == "Games" or currentPage == "GameDetail") and "Home" or currentPage
    for n, b in pairs(tabBtns) do
        local a = (n == hl)
        b.BackgroundColor3 = Accent
        if tabWas[n] == nil or tabWas[n] == a then b.BackgroundTransparency = a and 0 or 1
        else tw(b, {BackgroundTransparency = a and 0 or 1}, 0.2) end
        tabWas[n] = a
        b.TextColor3 = a and WHITE or T.sub
        b.Font = fontB()
        if tabIconPaint[n] then tabIconPaint[n]() end
    end
end
local PAGE_FROM = {slide = {18, 0}, rise = {0, 16}, drop = {0, -16}, swing = {-18, 0}, zoom = {0, 0}}
local function showPage(name)
    local prev = currentPage
    currentPage = name
    for n, p in pairs(pages) do
        if n == name then
            if prev ~= name or not p.Visible then
                local us = pageUS[n]
                local from = PAGE_FROM[T.trans or "slide"] or PAGE_FROM.slide
                p.Visible = true
                us.Scale = 1
                p.Position = UDim2.new(0.5, 0, 0.5, 0)
                if S.anim then
                    p.Position = UDim2.new(0.5, from[1], 0.5, from[2])
                    if T.trans == "zoom" then us.Scale = 0.94; tw(us, {Scale = 1}, 0.28, easeStyle()) end
                    tw(p, {Position = UDim2.new(0.5, 0, 0.5, 0)}, 0.26, easeStyle())
                end
            end
        else
            p.Visible = false
        end
    end
    refreshTabs()
end
for _, t in ipairs(TABS) do
    local b = New("TextButton", {Parent = tabHolder, Size = UDim2.fromOffset(102, 30), Text = t[1], TextSize = 13, BorderSizePixel = 0, AutoButtonColor = false})
    corner(b, "s")
    New("UIPadding", {Parent = b, PaddingLeft = UDim.new(0, 22)})
    local _, ipaint = drawIcon(b, t[2], 16, function() return (((currentPage == "Hub" or currentPage == "Games" or currentPage == "GameDetail") and "Home" or currentPage) == t[1]) and WHITE or T.sub end,
        {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -12, 0.5, 0)})
    tabIconPaint[t[1]] = ipaint
    b.MouseButton1Click:Connect(function() showPage(t[1]) end)
    tabBtns[t[1]] = b
end
style(header, refreshTabs)

-- Open / close
local isOpen = false
local function setOpen(v)
    isOpen = v
    if v then
        main.Visible = true
        local ts = targetScale()
        mainScale.Scale = ts * 0.92
        tw(mainScale, {Scale = ts}, 0.22)
    else
        tw(mainScale, {Scale = targetScale() * 0.92}, 0.18)
        task.delay(S.anim and 0.19 or 0, function() if not isOpen then main.Visible = false end end)
    end
end

-- Window controls
iconButton(winCtl, "Resize", UDim2.fromOffset(28, 28), function()
    local idx = table.find(SIZE_ORDER, sizeName) or 2
    sizeName = SIZE_ORDER[idx % #SIZE_ORDER + 1]
    tw(mainScale, {Scale = targetScale()}, 0.3)
    if UI.sizeSync then UI.sizeSync() end
    toast("Window size: " .. sizeName, "good", 1.2)
end, false, 14)
iconButton(winCtl, "Close", UDim2.fromOffset(28, 28), function() setOpen(false) end, false, 14)

draggable(header, main)

-- Floating button (transparent, draggable)
local float = New("ImageButton", {Name = "SiloToggle", Parent = gui, Size = UDim2.fromOffset(45, 45), Position = UDim2.new(0, 16, 0.5, -22),
    Image = "", BorderSizePixel = 0, AutoButtonColor = false, ZIndex = 20})
New("UICorner", {Parent = float, CornerRadius = UDim.new(0, 14)})
do
    local fs = New("UIStroke", {Parent = float, Thickness = 1.2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
    style(float, function() float.BackgroundColor3 = T.panel; float.BackgroundTransparency = 0.12; fs.Color = Accent; fs.Transparency = 0.35 end)
    local fl = New("ImageLabel", {Parent = float, BackgroundTransparency = 1, BorderSizePixel = 0, ImageTransparency = 0, Active = false, ZIndex = 21,
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(29, 29), ScaleType = Enum.ScaleType.Fit})
    applyLogo(fl)
end

-- Hold the floating button -> 3 rotating shortcut icons (Home / Cloud Scripts / Settings)
do
    local HOLD_TIME, RADIUS, BTN = 0.35, 44, 32
    local radial = New("Frame", {Name = "SiloRadial", Parent = float, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 22})
    local items = {{"Home", "Home"}, {"Cloud", "Cloud Scripts"}, {"Settings", "Settings"}, {"Players", "Players"}}
    local orbBtns = {}
    local menuOpen, rad, radTarget, spin = false, 0, 0, 0

    for i, it in ipairs(items) do
        local b = New("TextButton", {Name = "Orb_" .. it[1], Parent = radial, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(BTN, BTN),
            Text = "", AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 23})
        New("UICorner", {Parent = b, CornerRadius = UDim.new(0, 11)})
        local st = New("UIStroke", {Parent = b, Thickness = 1.2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
        style(b, function() b.BackgroundColor3 = T.panel; b.BackgroundTransparency = 0.05; st.Color = Accent; st.Transparency = 0.2 end)
        drawIcon(b, it[1], 18, function() return T.text end, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 24})
        for _, d in ipairs(b:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex = 24 end end
        b.MouseButton1Click:Connect(function()
            if it[1] == "Players" then
                if UI.openPlayers then UI.openPlayers() end -- floating window, the main menu stays as it is
            else
                showPage(it[1])
                if not isOpen then setOpen(true) end
            end
            if UI.closeRadial then UI.closeRadial() end
        end)
        orbBtns[i] = b
    end

    local function openRadial()
        menuOpen = true; radTarget = RADIUS; radial.Visible = true
    end
    local function closeRadial()
        menuOpen = false; radTarget = 0
    end
    UI.closeRadial = closeRadial

    connect(RunService.RenderStepped, function(dt)
        if not radial.Visible then return end
        rad += (radTarget - rad) * math.min(1, dt * (S.anim and 14 or 100))
        spin += dt * 1.1
        if radTarget == 0 and rad < 0.8 then rad = 0; radial.Visible = false return end
        local k = rad / RADIUS
        local c = float.AbsoluteSize / 2
        for i, b in ipairs(orbBtns) do
            local a = spin + (i - 1) * (math.pi * 2 / #orbBtns) - math.pi / 2
            b.Position = UDim2.fromOffset(c.X + math.cos(a) * rad, c.Y + math.sin(a) * rad)
            b.Size = UDim2.fromOffset(BTN * (0.4 + 0.6 * k), BTN * (0.4 + 0.6 * k))
        end
    end)

    -- Drag + tap + hold on the button
    local drag, moved, held, start, orig, token = false, false, false, nil, nil, 0
    connect(float.InputBegan, function(i)
        if i.UserInputType == MB1 or i.UserInputType == TOUCH then
            drag, moved, held, start, orig = true, false, false, i.Position, float.Position
            token += 1
            local my = token
            task.delay(HOLD_TIME, function()
                if drag and not moved and token == my then
                    held = true
                    if menuOpen then closeRadial() else openRadial() end
                end
            end)
            local c
            c = i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then
                    drag = false
                    c:Disconnect()
                    if not moved and not held then
                        if menuOpen then closeRadial() else setOpen(not isOpen) end
                    end
                end
            end)
        end
    end)
    connect(UIS.InputChanged, function(i)
        if drag and (i.UserInputType == MMOVE or i.UserInputType == TOUCH) then
            local d = i.Position - start
            if d.Magnitude > 6 and not held then moved = true end
            if moved then
                float.Position = UDim2.new(orig.X.Scale, orig.X.Offset + d.X, orig.Y.Scale, orig.Y.Offset + d.Y)
            end
        end
    end)
    -- tap anywhere else in the game world closes the menu
    connect(UIS.InputBegan, function(i, gp)
        if menuOpen and not gp and (i.UserInputType == MB1 or i.UserInputType == TOUCH) then closeRadial() end
    end)
end

connect(UIS.InputBegan, function(i, gp)
    if S.binding and i.UserInputType == Enum.UserInputType.Keyboard then
        local f = S.binding; S.binding = nil; f(i.KeyCode)
        return
    end
    if gp then return end
    if i.KeyCode == S.toggleKey then setOpen(not isOpen)
    elseif i.KeyCode == S.panicKey then UI.panic() end
end)
UI.panic = function()
    for _, f in pairs(offs) do pcall(f) end
    setOpen(false)
    toast("Panic: all features off", "bad", 2)
end

------------------------------------------------------------------------
-- Character helpers
------------------------------------------------------------------------
local function hrp() local c = LP.Character return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c = LP.Character return c and c:FindFirstChildOfClass("Humanoid") end
local function cam() return Workspace.CurrentCamera end
local prevPos
local function markPos() local r = hrp() if r then prevPos = r.CFrame end end

local charHooks = {}
connect(LP.CharacterAdded, function(c)
    c:WaitForChild("HumanoidRootPart", 10)
    c:WaitForChild("Humanoid", 10)
    task.wait(0.3)
    for _, fn in ipairs(charHooks) do pcall(fn) end
end)

-- Shared: camera-relative movement vector (works for keyboard, gamepad and mobile thumbstick)
local function camMove()
    local h, c = hum(), cam()
    if not h or not c then return Vector3.zero end
    local md = h.MoveDirection
    if md.Magnitude < 0.01 then return Vector3.zero end
    local look = c.CFrame.LookVector
    local flat = Vector3.new(look.X, 0, look.Z)
    if flat.Magnitude < 0.001 then return md end
    flat = flat.Unit
    local right = flat:Cross(Vector3.yAxis)
    return look * md:Dot(flat) + c.CFrame.RightVector * md:Dot(right)
end

local function clipboardSet(txt)
    local c = setclipboard or toclipboard or (Clipboard and Clipboard.set)
    if c and txt then return (pcall(c, txt)) end
    return false
end

-- HTTP helper (executor request -> HttpGet -> HttpService)
local function httpGet(url)
    local req = request or http_request or (syn and syn.request) or (http and http.request)
    if req then
        local ok, res = pcall(req, {Url = url, Method = "GET"})
        if ok and res and res.Body and (res.StatusCode == 200 or res.Success) then return res.Body end
    end
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if ok and body then return body end
    ok, body = pcall(function() return HttpService:GetAsync(url) end)
    if ok then return body end
    return nil
end

------------------------------------------------------------------------
-- 4. SILO HUB  (5 categories, 32 features)
------------------------------------------------------------------------
local hubPage = pages.Hub
local hubTabs, hubBtns, hubRepaint = {}, {}, {}
local hubCurrent = nil

local sidebar = frame(hubPage, "panel", UDim2.new(0, 124, 1, 0))
list(sidebar, 3); pad(sidebar, 8)
textIconButton(sidebar, "Back", "Home", UDim2.new(1, 0, 0, 30), function() showPage("Home") end, true)

local hubContent = New("Frame", {Parent = hubPage, BackgroundTransparency = 1, Position = UDim2.fromOffset(124, 0), Size = UDim2.new(1, -124, 1, 0)})

local function newTabFrame()
    local sf = New("ScrollingFrame", {Parent = hubContent, BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 1, -36),
        ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false, ScrollingDirection = Enum.ScrollingDirection.Y})
    list(sf, 8); pad(sf, 10)
    return sf
end

local featureToggles, featureCards, featureCount = {}, {}, 0
local updateActive
local searchBox = textbox(hubContent, "", UDim2.new(1, -20, 0, 26), {Position = UDim2.fromOffset(10, 6), PlaceholderText = "Search features...", TextXAlignment = Enum.TextXAlignment.Left})
New("UIPadding", {Parent = searchBox, PaddingLeft = UDim.new(0, 28)})
drawIcon(searchBox, "Search", 14, "sub", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -20, 0.5, 0)})
local searchTab = newTabFrame()
local searchEmpty = label(searchTab, "No features match your search", 12, "sub", false, {Size = UDim2.new(1, 0, 0, 20), Visible = false, LayoutOrder = 0})

local HUB_FROM = {slide = {14, 36}, rise = {0, 50}, drop = {0, 22}, swing = {-14, 36}, zoom = {0, 44}}
local function selectHub(name)
    if hubCurrent == name and hubTabs[name] and hubTabs[name].Visible and searchBox.Text == "" then return end
    local prev = hubCurrent
    hubCurrent = name -- set BEFORE clearing the search box, otherwise the old tab flashes for a frame
    if searchBox.Text ~= "" then searchBox.Text = "" end
    for n, t in pairs(hubTabs) do
        if n == name then
            t.Visible = true
            if prev ~= name then
                t.CanvasPosition = Vector2.new(0, 0)
                if S.anim then
                    local from = HUB_FROM[T.trans or "slide"] or HUB_FROM.slide
                    t.Position = UDim2.fromOffset(from[1], from[2])
                    tw(t, {Position = UDim2.fromOffset(0, 36)}, 0.24, easeStyle())
                else
                    t.Position = UDim2.fromOffset(0, 36)
                end
            end
        else
            t.Visible = false
        end
    end
    for n, b in pairs(hubBtns) do
        tw(b, {BackgroundTransparency = (n == name) and 0 or 1}, 0.18)
        if hubRepaint[n] then hubRepaint[n]() end
    end
end

local function runSearch(q)
    q = string.lower(q or ""):match("^%s*(.-)%s*$")
    local hits = 0
    for _, fc in ipairs(featureCards) do
        local hit = q ~= "" and (string.find(string.lower(fc.title), q, 1, true) or string.find(string.lower(fc.desc), q, 1, true))
        if hit then hits += 1; fc.card.Parent = searchTab else fc.card.Parent = fc.parent end
    end
    searchTab.Visible = q ~= ""
    searchEmpty.Visible = q ~= "" and hits == 0
    for n, t in pairs(hubTabs) do t.Visible = (q == "") and (n == hubCurrent) end
end
searchBox:GetPropertyChangedSignal("Text"):Connect(function() runSearch(searchBox.Text) end)

local tabKeys = {}       -- feature keys per hub tab (for each tab's "All off" button)
local curTabKeys = nil

local function addHubTab(name, icon, builder, blurb)
    local tf = newTabFrame()
    hubTabs[name] = tf
    local b = New("TextButton", {Parent = sidebar, Size = UDim2.new(1, 0, 0, 32), Text = name, TextSize = 12, BorderSizePixel = 0, AutoButtonColor = false, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1})
    corner(b, "s")
    New("UIPadding", {Parent = b, PaddingLeft = UDim.new(0, 30)})
    local _, hubIconPaint = drawIcon(b, icon, 16, function() return (hubCurrent == name) and WHITE or T.text end, {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -22, 0.5, 0)})
    local cnt = New("TextLabel", {Parent = b, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(16, 14),
        TextSize = 10, Text = "", TextXAlignment = Enum.TextXAlignment.Right})
    local function paintB()
        local a = (hubCurrent == name)
        b.BackgroundColor3 = Accent
        b.TextColor3 = a and WHITE or T.text
        b.Font = fontB()
        cnt.Font = fontB()
        cnt.TextColor3 = a and WHITE or T.sub
        if hubIconPaint then hubIconPaint() end
    end
    style(b, paintB)
    hubRepaint[name] = paintB
    -- no applyAll() here any more: re-styling the whole GUI on every click caused the hitch and fought the tweens
    b.MouseButton1Click:Connect(function() selectHub(name) end)
    b.MouseEnter:Connect(function() if hubCurrent ~= name then tw(b, {BackgroundTransparency = 0.82}, 0.12) end end)
    b.MouseLeave:Connect(function() if hubCurrent ~= name then tw(b, {BackgroundTransparency = 1}, 0.12) end end)
    hubBtns[name] = b

    -- tab header: title, blurb and a per-tab "All off" button
    local keys = {}
    tabKeys[name] = keys
    curTabKeys = keys
    local hdr = New("Frame", {Parent = tf, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 24), LayoutOrder = 0})
    local lf = New("Frame", {Parent = hdr, BackgroundTransparency = 1, Size = UDim2.new(1, -84, 1, 0)})
    list(lf, 8, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center)
    label(lf, string.upper(name), 12, "text", true, {Size = UDim2.fromOffset(0, 18), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 1})
    label(lf, blurb or "", 10, "sub", false, {Size = UDim2.fromOffset(0, 14), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2})
    local ab = button(hdr, "All off", UDim2.fromOffset(74, 22), function()
        for _, k in ipairs(keys) do if offs[k] then pcall(offs[k]) end end
        toast(name .. ": all features off", "good", 1.2)
    end)
    ab.AnchorPoint = Vector2.new(1, 0.5); ab.Position = UDim2.fromScale(1, 0.5); ab.TextSize = 11

    local before = featureCount
    builder(tf)
    cnt.Text = tostring(featureCount - before)
    curTabKeys = nil
end

-- Feature card: header (icon, title, desc, right-side controls) + optional wrapping body.
-- A slim bar on the left and the card outline light up in the accent color while the feature is ON.
local function feature(parent, icon, title, desc)
    local c = frame(parent, "card", UDim2.new(1, 0, 0, 0), {AutomaticSize = Enum.AutomaticSize.Y})
    corner(c)
    local cs = New("UIStroke", {Parent = c, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
    pad(c, 8); list(c, 6)
    featureCount += 1
    c.LayoutOrder = featureCount
    table.insert(featureCards, {card = c, parent = parent, title = title, desc = desc or ""})
    local head = New("Frame", {Parent = c, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 38), LayoutOrder = 1})
    local ind = New("Frame", {Parent = head, BorderSizePixel = 0, Position = UDim2.fromOffset(-8, 3), Size = UDim2.fromOffset(3, 32)})
    New("UICorner", {Parent = ind, CornerRadius = UDim.new(1, 0)})
    local fon = false
    local function paintF(animate)
        local bc, bt = fon and Accent or T.off, fon and 0 or 0.55
        local sc, st = fon and Accent or T.stroke, fon and 0.2 or (T.strokeT or 0.25)
        if animate == true then
            tw(ind, {BackgroundColor3 = bc, BackgroundTransparency = bt}, 0.2)
            tw(cs, {Color = sc, Transparency = st}, 0.2)
        else
            ind.BackgroundColor3 = bc; ind.BackgroundTransparency = bt
            cs.Color = sc; cs.Transparency = st
        end
    end
    style(cs, paintF)
    drawIcon(head, icon, 20, "accent", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 4, 0.5, 0)})
    label(head, title, 13, "text", true, {Position = UDim2.fromOffset(34, 3), Size = UDim2.new(0.52, -34, 0, 18)})
    label(head, desc or "", 10, "sub", false, {Position = UDim2.fromOffset(34, 21), Size = UDim2.new(0.52, -34, 0, 14)})
    local right = New("Frame", {Parent = head, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X})
    list(right, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)
    local bodyF
    local obj = {Frame = c, Right = right, Title = title, Icon = icon}
    function obj.Body()
        if not bodyF then
            bodyF = New("Frame", {Parent = c, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2})
            list(bodyF, 6, Enum.FillDirection.Horizontal).Wraps = true
        end
        return bodyF
    end
    function obj.Paint(v)
        fon = v
        paintF(true)
    end
    return obj
end

-- Toggle that registers a shutdown callback
local function featToggle(f, key, onFn, offFn)
    local t
    t = toggle(f.Right, false, function(v)
        if v then onFn() else offFn() end
        if f.Paint then f.Paint(v) end
        if updateActive then updateActive() end
    end)
    offs[key] = function()
        pcall(offFn)
        t.Set(false, true)
        if f.Paint then f.Paint(false) end
        if updateActive then updateActive() end
    end
    -- Off(): switch the toggle back off from inside its own on-callback (e.g. "select a player first")
    t.Off = function()
        t.Set(false, true)
        if f.Paint then f.Paint(false) end
        if updateActive then updateActive() end
    end
    t.Title = f.Title; t.Icon = f.Icon
    featureToggles[key] = t
    if curTabKeys then table.insert(curTabKeys, key) end
    return t
end

-- Per-player hook helper (PlayerAdded / CharacterAdded / PlayerRemoving). Returns a stopper.
local function perPlayer(key, make, clear)
    local pc = {}
    local function hook(p)
        if p == LP then return end
        pc[p] = p.CharacterAdded:Connect(function() task.wait(0.2); pcall(make, p) end)
        if p.Character then pcall(make, p) end
    end
    for _, p in ipairs(Players:GetPlayers()) do hook(p) end
    loops[key .. "_add"] = Players.PlayerAdded:Connect(hook)
    loops[key .. "_rem"] = Players.PlayerRemoving:Connect(function(p)
        if pc[p] then pc[p]:Disconnect() pc[p] = nil end
        pcall(clear, p)
    end)
    return function()
        for _, c in pairs(pc) do c:Disconnect() end
        table.clear(pc)
        unloop(key .. "_add"); unloop(key .. "_rem")
        for _, p in ipairs(Players:GetPlayers()) do pcall(clear, p) end
    end
end

local function holdButton(parent, text, onChange)
    local b = button(parent, text, UDim2.fromOffset(90, 28))
    b.InputBegan:Connect(function(i) if i.UserInputType == MB1 or i.UserInputType == TOUCH then onChange(true) end end)
    b.InputEnded:Connect(function(i) if i.UserInputType == MB1 or i.UserInputType == TOUCH then onChange(false) end end)
    return b
end

------------------------------------------------------------------------
-- TAB A: Movement & Physics
------------------------------------------------------------------------
addHubTab("Movement", "Feather", function(tab)
    -- 1. Universal Fly
    local fly = {on = false, speed = 5, mode = "Default", up = false, down = false}
    local f1 = feature(tab, "Fly", "Universal Fly", "Fly with camera-relative controls")
    local bv, bgy
    local function flyStop()
        unloop("fly")
        if bv then bv:Destroy() bv = nil end
        if bgy then bgy:Destroy() bgy = nil end
        local h = hum()
        if h then h.PlatformStand = false end
    end
    local function flyStart()
        flyStop()
        local r, h = hrp(), hum()
        if not r or not h then toast("No character found", "bad") return end
        if fly.mode == "Default" then
            bv = Instance.new("BodyVelocity"); bv.MaxForce = Vector3.new(1e9, 1e9, 1e9); bv.Velocity = Vector3.zero; bv.Parent = r
            bgy = Instance.new("BodyGyro"); bgy.MaxTorque = Vector3.new(1e9, 1e9, 1e9); bgy.P = 9e4; bgy.CFrame = r.CFrame; bgy.Parent = r
            h.PlatformStand = true
        end
        loop("fly", RunService.RenderStepped, function(dt)
            local rr, hh, c = hrp(), hum(), cam()
            if not rr or not hh or not c then return end
            local dir = camMove() + Vector3.new(0, (fly.up and 1 or 0) - (fly.down and 1 or 0), 0)
            if dir.Magnitude > 1 then dir = dir.Unit end
            local spd = fly.speed * 10
            if fly.mode == "Default" then
                if bv then bv.Velocity = dir * spd end
                if bgy then
                    local l = c.CFrame.LookVector
                    bgy.CFrame = CFrame.lookAt(rr.Position, rr.Position + Vector3.new(l.X, 0, l.Z))
                end
            elseif fly.mode == "CFrame" then
                rr.AssemblyLinearVelocity = Vector3.zero
                rr.CFrame = rr.CFrame + dir * spd * dt
            else
                rr.AssemblyLinearVelocity = dir * spd
            end
        end)
    end
    local flyPad = New("Frame", {Parent = gui, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0),
        Size = UDim2.fromOffset(70, 130), Visible = false, ZIndex = 15})
    list(flyPad, 8)
    local function padBtn(txt, key)
        local b = button(flyPad, txt, UDim2.fromOffset(70, 56), nil, true, {TextSize = 14, ZIndex = 16})
        b.InputBegan:Connect(function(i) if i.UserInputType == MB1 or i.UserInputType == TOUCH then fly[key] = true end end)
        b.InputEnded:Connect(function(i) if i.UserInputType == MB1 or i.UserInputType == TOUCH then fly[key] = false end end)
    end
    padBtn("UP", "up"); padBtn("DOWN", "down")
    featToggle(f1, "fly", function() fly.on = true; flyStart(); flyPad.Visible = UIS.TouchEnabled end,
        function() fly.on = false; flyStop(); flyPad.Visible = false; fly.up = false; fly.down = false end)
    local b1 = f1.Body()
    holdButton(b1, "Fly UP", function(v) fly.up = v end)
    holdButton(b1, "Fly DOWN", function(v) fly.down = v end)
    stepper(b1, 5, 1, 50, 1, function(v) fly.speed = v end)
    dropdown(b1, function() return {"Default", "CFrame", "Velocity"} end, function(m)
        fly.mode = m
        if fly.on then flyStart() end
    end, "Default", 110)
    connect(UIS.InputBegan, function(i, gp)
        if gp then return end
        if i.KeyCode == Enum.KeyCode.E then fly.up = true elseif i.KeyCode == Enum.KeyCode.Q then fly.down = true end
    end)
    connect(UIS.InputEnded, function(i)
        if i.KeyCode == Enum.KeyCode.E then fly.up = false elseif i.KeyCode == Enum.KeyCode.Q then fly.down = false end
    end)
    table.insert(charHooks, function() if fly.on then flyStart() end end)

    -- 2. Noclip
    local f2 = feature(tab, "Noclip", "Noclip", "Walk through walls")
    featToggle(f2, "noclip", function()
        loop("noclip", RunService.Stepped, function()
            local c = LP.Character
            if not c then return end
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
            end
        end)
    end, function() unloop("noclip") end)

    -- 3. Infinite Jump
    local f3 = feature(tab, "InfJump", "Infinite Jump", "Jump again while airborne")
    featToggle(f3, "infjump", function()
        loop("infjump", UIS.JumpRequest, function()
            local h = hum()
            if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
        end)
    end, function() unloop("infjump") end)

    -- 4. Click-TP / Tap-TP
    local f4 = feature(tab, "ClickTP", "Click-TP / Tap-TP", "Ctrl+Click (PC) or tap (mobile)")
    featToggle(f4, "clicktp", function()
        loop("clicktp", UIS.InputBegan, function(i, gp)
            local r, c = hrp(), cam()
            if not r or not c then return end
            local pos
            if i.UserInputType == MB1 and (UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.RightControl)) then
                local m = LP:GetMouse()
                pos = m.Hit.Position
            elseif i.UserInputType == TOUCH and not gp then
                local ray = c:ScreenPointToRay(i.Position.X, i.Position.Y)
                local rp = RaycastParams.new()
                rp.FilterType = Enum.RaycastFilterType.Exclude
                rp.FilterDescendantsInstances = {LP.Character}
                local hit = Workspace:Raycast(ray.Origin, ray.Direction * 2000, rp)
                if hit then pos = hit.Position end
            end
            if pos then markPos(); r.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0)) end
        end)
    end, function() unloop("clicktp") end)

    -- 5. Swim in Air
    local f5 = feature(tab, "Swim", "Swim in Air", "Forces the swimming state mid-air")
    featToggle(f5, "swim", function()
        local h = hum()
        if h then h:SetStateEnabled(Enum.HumanoidStateType.Swimming, true) end
        loop("swim", RunService.Heartbeat, function()
            local hh = hum()
            if hh then hh:ChangeState(Enum.HumanoidStateType.Swimming) end
        end)
    end, function()
        unloop("swim")
        local h = hum()
        if h then h:ChangeState(Enum.HumanoidStateType.GettingUp) end
    end)

    -- 6. Platform / Float Pad
    local f6 = feature(tab, "Platform", "Platform / Float Pad", "Invisible pad that follows your X/Z")
    local plat
    featToggle(f6, "platform", function()
        local r, h = hrp(), hum()
        if not r or not h then return end
        local y = r.Position.Y - (h.HipHeight + r.Size.Y / 2) - 0.6
        plat = Instance.new("Part")
        plat.Name = "SiloPad"; plat.Size = Vector3.new(10, 1, 10); plat.Anchored = true; plat.CanCollide = true
        plat.Transparency = 0.85; plat.Material = Enum.Material.SmoothPlastic; plat.Color = Accent
        plat.CFrame = CFrame.new(r.Position.X, y, r.Position.Z)
        plat.Parent = Workspace
        local level = y
        loop("platform", RunService.Heartbeat, function()
            local rr = hrp()
            if rr and plat then plat.CFrame = CFrame.new(rr.Position.X, level, rr.Position.Z) end
        end)
    end, function()
        unloop("platform")
        if plat then plat:Destroy() plat = nil end
    end)

    -- 7. Wall Walk (Spider)
    local f7 = feature(tab, "Spider", "Wall Walk (Spider)", "Climb vertical surfaces while moving")
    featToggle(f7, "wallwalk", function()
        loop("wallwalk", RunService.Heartbeat, function()
            local r, h = hrp(), hum()
            if not r or not h or h.MoveDirection.Magnitude < 0.1 then return end
            local rp = RaycastParams.new()
            rp.FilterType = Enum.RaycastFilterType.Exclude
            rp.FilterDescendantsInstances = {LP.Character}
            local hit = Workspace:Raycast(r.Position, r.CFrame.LookVector * 3, rp)
            if hit and math.abs(hit.Normal.Y) < 0.5 then
                local v = r.AssemblyLinearVelocity
                r.AssemblyLinearVelocity = Vector3.new(v.X, 40, v.Z)
            end
        end)
    end, function() unloop("wallwalk") end)

    -- 8. Auto-Sprint Lock
    local lock = {on = false, val = 16}
    local f8 = feature(tab, "Sprint", "Auto-Sprint Lock", "Games can't reset your WalkSpeed")
    local function lockHook()
        unloop("lock")
        local h = hum()
        if lock.on and h then
            h.WalkSpeed = lock.val
            loops.lock = h:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
                if lock.on and h.WalkSpeed ~= lock.val then h.WalkSpeed = lock.val end
            end)
        end
    end
    featToggle(f8, "lock", function() lock.on = true; lockHook() end, function() lock.on = false; unloop("lock") end)
    local lockSl = slider(f8.Body(), 16, 150, 16, function(v) lock.val = v; if lock.on then lockHook() end end, UDim2.new(1, -10, 0, 6))
    table.insert(charHooks, lockHook)

    -- NEW: Bunny Hop
    local fbh = feature(tab, "InfJump", "Bunny Hop", "Auto-jump while Space is held (mobile: while moving)")
    featToggle(fbh, "bhop", function()
        loop("bhop", RunService.Heartbeat, function()
            local h = hum()
            if not h or h.Health <= 0 then return end
            local want = UIS:IsKeyDown(Enum.KeyCode.Space) or (UIS.TouchEnabled and not UIS.KeyboardEnabled and h.MoveDirection.Magnitude > 0.1)
            if want and h.FloorMaterial ~= Enum.Material.Air then h:ChangeState(Enum.HumanoidStateType.Jumping) end
        end)
    end, function() unloop("bhop") end)

    -- NEW: Dash
    local dash = {power = 80, keyOn = false}
    local fdash = feature(tab, "Dash", "Dash", "Burst forward - button, or the dash key when ON")
    local function doDash()
        local r, c = hrp(), cam()
        if not r or not c then return end
        local m = camMove()
        local d = Vector3.new(m.X, 0, m.Z)
        if d.Magnitude < 0.1 then
            local l = c.CFrame.LookVector
            d = Vector3.new(l.X, 0, l.Z)
        end
        if d.Magnitude < 0.01 then return end
        d = d.Unit
        local v = r.AssemblyLinearVelocity
        r.AssemblyLinearVelocity = Vector3.new(d.X * dash.power, math.max(v.Y, 10), d.Z * dash.power)
    end
    button(fdash.Right, "Dash", UDim2.fromOffset(56, 28), doDash, true)
    featToggle(fdash, "dashkey", function() dash.keyOn = true end, function() dash.keyOn = false end)
    stepper(fdash.Body(), 80, 20, 300, 10, function(v) dash.power = v end)
    connect(UIS.InputBegan, function(i, gp)
        if not gp and dash.keyOn and i.KeyCode == S.dashKey then doDash() end
    end)

    -- NEW: Glide / Slow Fall
    local gl = {limit = 12}
    local fgl = feature(tab, "Glide", "Glide / Slow Fall", "Caps your falling speed")
    featToggle(fgl, "glide", function()
        loop("glide", RunService.Heartbeat, function()
            local r, h = hrp(), hum()
            if not r or not h or h.FloorMaterial ~= Enum.Material.Air then return end
            local v = r.AssemblyLinearVelocity
            if v.Y < -gl.limit then r.AssemblyLinearVelocity = Vector3.new(v.X, -gl.limit, v.Z) end
        end)
    end, function() unloop("glide") end)
    slider(fgl.Body(), 2, 60, gl.limit, function(v) gl.limit = v end, UDim2.new(1, -10, 0, 6))
end, "speed, flight & physics")

------------------------------------------------------------------------
-- TAB B: Visuals & Camera
------------------------------------------------------------------------
addHubTab("Visuals", "Eye", function(tab)
    -- 9. Fullbright
    local f9 = feature(tab, "Fullbright", "Fullbright", "Max brightness, no shadows")
    local lightCache
    featToggle(f9, "fullbright", function()
        lightCache = {Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime, GlobalShadows = Lighting.GlobalShadows, Ambient = Lighting.Ambient}
        loop("fullbright", RunService.Heartbeat, function()
            Lighting.Brightness = 2; Lighting.ClockTime = 14; Lighting.GlobalShadows = false; Lighting.Ambient = Color3.new(1, 1, 1)
        end)
    end, function()
        unloop("fullbright")
        if lightCache then for k, v in pairs(lightCache) do Lighting[k] = v end lightCache = nil end
    end)

    -- 10. No Fog / Clear Sky
    local f10 = feature(tab, "NoFog", "No Fog / Clear Sky", "Removes fog and atmosphere haze")
    local fogCache, atmCache = nil, {}
    featToggle(f10, "nofog", function()
        fogCache = Lighting.FogEnd
        for _, a in ipairs(Lighting:GetChildren()) do
            if a:IsA("Atmosphere") then atmCache[a] = {a.Density, a.Haze, a.Glare} end
        end
        loop("nofog", RunService.Heartbeat, function()
            Lighting.FogEnd = 100000
            for a in pairs(atmCache) do if a.Parent then a.Density = 0; a.Haze = 0; a.Glare = 0 end end
        end)
    end, function()
        unloop("nofog")
        if fogCache then Lighting.FogEnd = fogCache fogCache = nil end
        for a, v in pairs(atmCache) do if a.Parent then a.Density, a.Haze, a.Glare = v[1], v[2], v[3] end end
        table.clear(atmCache)
    end)

    -- 11. Player Highlights (Chams)
    local f11 = feature(tab, "Chams", "Player Highlights (Chams)", "Highlights follow your accent color")
    local chams, stopCh = {}, nil
    featToggle(f11, "chams", function()
        stopCh = perPlayer("chams", function(p)
            local c = p.Character
            if not c then return end
            if chams[p] then chams[p]:Destroy() end
            local h = Instance.new("Highlight")
            h.FillColor = Accent; h.OutlineColor = WHITE; h.FillTransparency = 0.5
            h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            h.Parent = c
            chams[p] = h
        end, function(p) if chams[p] then chams[p]:Destroy() chams[p] = nil end end)
    end, function() if stopCh then stopCh() stopCh = nil end end)
    style(gui, function() for _, h in pairs(chams) do if h.Parent then h.FillColor = Accent end end end)

    -- 12. Name & Distance Tags
    local f12 = feature(tab, "Tags", "Name & Distance Tags", "Name, health and live distance")
    local tags, stopTg = {}, nil
    featToggle(f12, "tags", function()
        stopTg = perPlayer("tags", function(p)
            local c = p.Character
            local head = c and c:FindFirstChild("Head")
            if not head then return end
            if tags[p] then tags[p].gui:Destroy() end
            local b = New("BillboardGui", {Size = UDim2.fromOffset(160, 40), StudsOffset = Vector3.new(0, 2.6, 0), AlwaysOnTop = true, Adornee = head, Parent = gui})
            local l = New("TextLabel", {Parent = b, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), TextSize = 13, Font = Enum.Font.GothamBold,
                TextColor3 = WHITE, TextStrokeTransparency = 0.4, Text = ""})
            tags[p] = {gui = b, lbl = l}
        end, function(p) if tags[p] then tags[p].gui:Destroy() tags[p] = nil end end)
        local acc = 0
        loop("tags_upd", RunService.Heartbeat, function(dt)
            acc += dt
            if acc < 0.15 then return end
            acc = 0
            local r = hrp()
            for p, t in pairs(tags) do
                local c = p.Character
                local h = c and c:FindFirstChildOfClass("Humanoid")
                local pr = c and c:FindFirstChild("HumanoidRootPart")
                if h and pr and r then
                    t.lbl.Text = string.format("%s\nHP %d/%d  |  %d studs", p.DisplayName, h.Health, h.MaxHealth, (pr.Position - r.Position).Magnitude)
                end
            end
        end)
    end, function()
        unloop("tags_upd")
        if stopTg then stopTg() stopTg = nil end
    end)

    -- 13. Freecam
    local f13 = feature(tab, "Freecam", "Freecam", "Detach camera; character stays anchored")
    local fc = {pos = Vector3.zero, yaw = 0, pitch = 0}
    featToggle(f13, "freecam", function()
        local c = cam()
        local rx, ry = c.CFrame:ToOrientation()
        fc.pos, fc.pitch, fc.yaw = c.CFrame.Position, rx, ry
        local r = hrp()
        if r then r.Anchored = true end
        c.CameraType = Enum.CameraType.Scriptable
        loop("fc", RunService.RenderStepped, function(dt)
            local cc = cam()
            local dir = camMove()
            local v = (UIS:IsKeyDown(Enum.KeyCode.E) and 1 or 0) - (UIS:IsKeyDown(Enum.KeyCode.Q) and 1 or 0)
            dir = dir + Vector3.new(0, v, 0)
            local spd = UIS:IsKeyDown(Enum.KeyCode.LeftShift) and 150 or 50
            fc.pos = fc.pos + dir * spd * dt
            cc.CFrame = CFrame.new(fc.pos) * CFrame.fromOrientation(fc.pitch, fc.yaw, 0)
        end)
        loop("fc_look", UIS.InputChanged, function(i, gp)
            if i.UserInputType == MMOVE and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
                fc.yaw -= i.Delta.X * 0.004
                fc.pitch = math.clamp(fc.pitch - i.Delta.Y * 0.004, -1.5, 1.5)
            elseif i.UserInputType == TOUCH and not gp then
                fc.yaw -= i.Delta.X * 0.005
                fc.pitch = math.clamp(fc.pitch - i.Delta.Y * 0.005, -1.5, 1.5)
            end
        end)
    end, function()
        unloop("fc"); unloop("fc_look")
        local r, h, c = hrp(), hum(), cam()
        if r then r.Anchored = false end
        if c then
            c.CameraType = Enum.CameraType.Custom
            if h then c.CameraSubject = h end
        end
    end)

    -- 14. FOV Changer
    local f14 = feature(tab, "FOV", "FOV Changer", "Field of view 30 - 120")
    local fov = {v = math.floor(cam().FieldOfView + 0.5)}
    local fovSl
    local fovStep = stepper(f14.Right, fov.v, 30, 120, 5, function(v)
        fov.v = v; fovSl.Set(v)
        loop("fov", RunService.RenderStepped, function() local c = cam() if c and c.FieldOfView ~= fov.v then c.FieldOfView = fov.v end end)
    end)
    fovSl = slider(f14.Body(), 30, 120, fov.v, function(v)
        fov.v = v; fovStep.Set(v)
        loop("fov", RunService.RenderStepped, function() local c = cam() if c and c.FieldOfView ~= fov.v then c.FieldOfView = fov.v end end)
    end, UDim2.new(1, -10, 0, 6))
    offs.fov = function() unloop("fov") end

    -- 15. Infinite Zoom
    local f15 = feature(tab, "Zoom", "Infinite Zoom", "Removes the max zoom limit")
    local zoomOrig
    featToggle(f15, "zoom", function()
        zoomOrig = LP.CameraMaxZoomDistance
        LP.CameraMaxZoomDistance = 99999
    end, function()
        if zoomOrig then LP.CameraMaxZoomDistance = zoomOrig zoomOrig = nil end
    end)

    -- 16. X-Ray Mode
    local f16 = feature(tab, "XRay", "X-Ray Mode", "See through the map (LocalTransparencyModifier)")
    local xr = {parts = {}, on = false}
    local function xrOK(d)
        if not d:IsA("BasePart") or d:IsA("Terrain") then return false end
        for _, p in ipairs(Players:GetPlayers()) do
            local c = p.Character
            if c and d:IsDescendantOf(c) then return false end
        end
        return true
    end
    featToggle(f16, "xray", function()
        xr.on = true
        loops.xray_add = Workspace.DescendantAdded:Connect(function(d)
            if xr.on and xrOK(d) then d.LocalTransparencyModifier = 0.65; xr.parts[d] = true end
        end)
        task.spawn(function()
            for i, d in ipairs(Workspace:GetDescendants()) do
                if not xr.on then break end
                if xrOK(d) then d.LocalTransparencyModifier = 0.65; xr.parts[d] = true end
                if i % 400 == 0 then task.wait() end
            end
        end)
    end, function()
        xr.on = false
        unloop("xray_add")
        for d in pairs(xr.parts) do pcall(function() d.LocalTransparencyModifier = 0 end) end
        table.clear(xr.parts)
    end)

    -- NEW: Box ESP
    local fbx = feature(tab, "Box", "Box ESP", "Accent-colored boxes around players")
    local boxes, stopBx = {}, nil
    featToggle(fbx, "boxesp", function()
        stopBx = perPlayer("boxesp", function(p)
            local c = p.Character
            if not c then return end
            if boxes[p] then boxes[p]:Destroy() end
            local sb = Instance.new("SelectionBox")
            sb.Adornee = c; sb.LineThickness = 0.03; sb.Color3 = Accent; sb.SurfaceTransparency = 1
            sb.Parent = gui
            boxes[p] = sb
        end, function(p) if boxes[p] then boxes[p]:Destroy() boxes[p] = nil end end)
    end, function() if stopBx then stopBx() stopBx = nil end end)
    style(gui, function() for _, b in pairs(boxes) do if b.Parent then b.Color3 = Accent end end end)

    -- NEW: Custom Crosshair
    local fch = feature(tab, "Crosshair", "Custom Crosshair", "Accent-colored crosshair in the screen center")
    local ch = {size = 10, holder = nil}
    local function buildCross()
        if ch.holder then ch.holder:Destroy() end
        local h = New("Frame", {Parent = gui, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(4, 4), ZIndex = 5})
        local parts = {}
        local len, gap, th = ch.size, 4, 2
        local function bar(w, hgt, ox, oy)
            local f = New("Frame", {Parent = h, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, ox, 0.5, oy), Size = UDim2.fromOffset(w, hgt), ZIndex = 5})
            New("UIStroke", {Parent = f, Thickness = 1, Color = Color3.new(0, 0, 0), Transparency = 0.35})
            table.insert(parts, f)
        end
        local off = gap + len / 2
        bar(th, len, 0, -off); bar(th, len, 0, off); bar(len, th, -off, 0); bar(len, th, off, 0); bar(th, th, 0, 0)
        style(h, function() for _, p in ipairs(parts) do p.BackgroundColor3 = Accent end end)
        ch.holder = h
    end
    featToggle(fch, "crosshair", function() buildCross() end, function()
        if ch.holder then ch.holder:Destroy() ch.holder = nil end
    end)
    stepper(fch.Body(), 10, 4, 40, 2, function(v) ch.size = v; if ch.holder then buildCross() end end)

    -- NEW: No Post-Processing
    local fpx = feature(tab, "Sun", "No Post-Processing", "Disables blur, bloom, color grading, DoF, sun rays")
    local fxCache = {}
    featToggle(fpx, "nopost", function()
        local function kill(d)
            if (d:IsA("BlurEffect") or d:IsA("BloomEffect") or d:IsA("ColorCorrectionEffect") or d:IsA("DepthOfFieldEffect") or d:IsA("SunRaysEffect")) and d.Name ~= "SiloGrade" then
                if fxCache[d] == nil then fxCache[d] = d.Enabled end
                d.Enabled = false
            end
        end
        for _, d in ipairs(Lighting:GetDescendants()) do kill(d) end
        local c = cam()
        if c then for _, d in ipairs(c:GetChildren()) do kill(d) end end
        loops.nopost = Lighting.DescendantAdded:Connect(kill)
    end, function()
        unloop("nopost")
        for d, v in pairs(fxCache) do if d.Parent then d.Enabled = v end end
        table.clear(fxCache)
    end)

    -- NEW: Color Grade
    local fcg = feature(tab, "Palette", "Color Grade", "Saturation and contrast boost")
    local cg = {sat = 40, con = 10, fx = nil}
    local function cgApply() if cg.fx then cg.fx.Saturation = cg.sat / 100; cg.fx.Contrast = cg.con / 100 end end
    featToggle(fcg, "grade", function()
        cg.fx = Instance.new("ColorCorrectionEffect"); cg.fx.Name = "SiloGrade"; cg.fx.Parent = Lighting; cgApply()
    end, function() if cg.fx then cg.fx:Destroy() cg.fx = nil end end)
    label(fcg.Body(), "Saturation", 10, "sub", false, {Size = UDim2.new(1, -10, 0, 12)})
    slider(fcg.Body(), -100, 100, cg.sat, function(v) cg.sat = v; cgApply() end, UDim2.new(1, -10, 0, 6))
    label(fcg.Body(), "Contrast", 10, "sub", false, {Size = UDim2.new(1, -10, 0, 12)})
    slider(fcg.Body(), -50, 50, cg.con, function(v) cg.con = v; cgApply() end, UDim2.new(1, -10, 0, 6))

    -- NEW: Camera Clip
    local fcc = feature(tab, "Freecam", "Camera Clip", "Walls fade out between you and the camera")
    local ccOrig
    featToggle(fcc, "camclip", function()
        ccOrig = LP.DevCameraOcclusionMode
        LP.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Invisicam
    end, function()
        if ccOrig then LP.DevCameraOcclusionMode = ccOrig ccOrig = nil end
    end)

    -- NEW: Sky / Skybox Picker
    local fsk = feature(tab, "Sun", "Sky / Skybox Picker", "Preset skies or your own skybox image IDs")
    local skb = fsk.Body()
    local FACES = {"Bk", "Dn", "Ft", "Lf", "Rt", "Up"}
    local SKY_PRESETS = {
        Sunset   = {time = 17.9, top = C3(255,140,70),  amb = C3(110,70,80),  out = C3(170,105,100), atmo = C3(255,160,100), decay = C3(160,70,60),  dens = 0.35, haze = 1.8, glare = 0.6, stars = 0},
        Dawn     = {time = 5.8,  top = C3(255,190,150), amb = C3(100,90,110), out = C3(160,140,150), atmo = C3(255,200,170), decay = C3(150,110,120), dens = 0.3,  haze = 1.4, glare = 0.3, stars = 400},
        Midnight = {time = 0,    top = C3(60,80,160),   amb = C3(30,35,60),   out = C3(50,60,100),   atmo = C3(60,80,140),   decay = C3(20,30,70),    dens = 0.25, haze = 0.6, glare = 0,   stars = 5000},
        Neon     = {time = 0,    top = C3(255,0,200),   amb = C3(70,20,110),  out = C3(110,40,160),  atmo = C3(200,60,255),  decay = C3(90,0,160),    dens = 0.4,  haze = 1.2, glare = 0.5, stars = 3500},
        Overcast = {time = 12.5, top = C3(0,0,0),       amb = C3(120,125,135), out = C3(150,155,165), atmo = C3(185,190,200), decay = C3(130,135,145), dens = 0.55, haze = 3,   glare = 0,   stars = 0, bodies = false},
        Void     = {time = 0,    top = C3(0,0,0),       amb = C3(8,8,12),    out = C3(14,14,20),    atmo = C3(0,0,0),       decay = C3(0,0,0),       dens = 0.2,  haze = 0,   glare = 0,   stars = 0, bodies = false},
    }
    local PRESET_ORDER = {"Sunset", "Dawn", "Midnight", "Neon", "Overcast", "Void"}
    local sky = {mode = "Sunset", custom = "", own = nil, customActive = false, hidden = {}, skyBak = {}, atmoBak = {}, atmoMade = nil, lightBak = nil, stars = 3000, sun = 21}
    local skyTg

    local function skyBackupLight()
        if sky.lightBak then return end
        sky.lightBak = {ClockTime = Lighting.ClockTime, ColorShift_Top = Lighting.ColorShift_Top, Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient}
    end
    local function skyShowOthers()
        for _, c in ipairs(sky.hidden) do if c then c.Parent = Lighting end end
        table.clear(sky.hidden)
    end
    local function skyGet(custom)
        if custom then
            if not sky.own then
                sky.own = Instance.new("Sky"); sky.own.Name = "SiloSky"; sky.own.Parent = Lighting
            end
            for _, c in ipairs(Lighting:GetChildren()) do
                if c:IsA("Sky") and c ~= sky.own then table.insert(sky.hidden, c); c.Parent = nil end
            end
            sky.customActive = true
            return sky.own
        end
        if sky.customActive then
            if sky.own then sky.own:Destroy(); sky.own = nil end
            skyShowOthers(); sky.customActive = false
        end
        local s = Lighting:FindFirstChildOfClass("Sky")
        if not s then s = Instance.new("Sky"); s.Name = "SiloSky"; s.Parent = Lighting; sky.own = s end
        if not sky.skyBak[s] then
            sky.skyBak[s] = {StarCount = s.StarCount, SunAngularSize = s.SunAngularSize, MoonAngularSize = s.MoonAngularSize, CelestialBodiesShown = s.CelestialBodiesShown}
        end
        return s
    end
    local function skyAtmo()
        local a = Lighting:FindFirstChildOfClass("Atmosphere")
        if not a then a = Instance.new("Atmosphere"); a.Name = "SiloSkyAtmo"; a.Parent = Lighting; sky.atmoMade = a end
        if a ~= sky.atmoMade and not sky.atmoBak[a] then
            sky.atmoBak[a] = {Color = a.Color, Decay = a.Decay, Density = a.Density, Haze = a.Haze, Glare = a.Glare}
        end
        return a
    end
    local function skyApplyPreset(name)
        local p = SKY_PRESETS[name]
        if not p then return end
        skyBackupLight()
        Lighting.ClockTime = p.time
        Lighting.ColorShift_Top = p.top
        Lighting.Ambient = p.amb
        Lighting.OutdoorAmbient = p.out
        local s = skyGet(false)
        s.StarCount = p.stars
        s.CelestialBodiesShown = p.bodies ~= false
        local a = skyAtmo()
        a.Color = p.atmo; a.Decay = p.decay; a.Density = p.dens; a.Haze = p.haze; a.Glare = p.glare
    end
    local function skyApplyBox(txt)
        local ids = {}
        for n in tostring(txt):gmatch("%d+") do table.insert(ids, n) end
        if #ids ~= 1 and #ids ~= 6 then
            toast("Enter 1 image ID (all faces) or 6 IDs: bk, dn, ft, lf, rt, up", "bad", 3)
            return false
        end
        skyBackupLight()
        local s = skyGet(true)
        for i, f in ipairs(FACES) do
            s["Skybox" .. f] = "rbxassetid://" .. (ids[i] or ids[1])
        end
        s.StarCount = 0
        return true
    end
    local function skyApply()
        if sky.mode == "custom" then
            if not skyApplyBox(sky.custom) then return false end
        else
            skyApplyPreset(sky.mode)
        end
        return true
    end
    local function skyRestore()
        if sky.own then sky.own:Destroy(); sky.own = nil end
        skyShowOthers(); sky.customActive = false
        for s, b in pairs(sky.skyBak) do
            if s.Parent then for k, v in pairs(b) do pcall(function() s[k] = v end) end end
        end
        table.clear(sky.skyBak)
        for a, b in pairs(sky.atmoBak) do
            if a.Parent then for k, v in pairs(b) do pcall(function() a[k] = v end) end end
        end
        table.clear(sky.atmoBak)
        if sky.atmoMade then sky.atmoMade:Destroy(); sky.atmoMade = nil end
        if sky.lightBak then
            for k, v in pairs(sky.lightBak) do pcall(function() Lighting[k] = v end) end
            sky.lightBak = nil
        end
    end

    skyTg = featToggle(fsk, "customsky", function()
        if not skyApply() then skyTg.Off() end
    end, function() skyRestore() end)

    local skPills = {}
    for _, name in ipairs(PRESET_ORDER) do
        local _, setP = pill(skb, name, function()
            sky.mode = name
            for k, st in pairs(skPills) do st(k == name) end
            if skyTg.Get() then skyApply() else skyTg.Set(true) end
        end)
        skPills[name] = setP
    end
    skPills.Sunset(true)

    local skBox = textbox(skb, "", UDim2.new(1, -10, 0, 26), {PlaceholderText = "Skybox image ID, or 6 IDs (bk dn ft lf rt up)"})
    button(skb, "Apply Skybox", UDim2.fromOffset(110, 28), function()
        sky.custom = skBox.Text
        sky.mode = "custom"
        for _, st in pairs(skPills) do st(false) end
        if skyTg.Get() then skyApply() else skyTg.Set(true) end
    end, true)
    button(skb, "Reset Sky", UDim2.fromOffset(90, 28), function()
        if skyTg.Get() then skyTg.Set(false) else skyRestore() end
    end)
    label(skb, "Stars", 10, "sub", false, {Size = UDim2.new(1, -10, 0, 12)})
    slider(skb, 0, 5000, sky.stars, function(v)
        sky.stars = v
        if skyTg.Get() then
            local s = skyGet(sky.customActive)
            s.StarCount = v
        end
    end, UDim2.new(1, -10, 0, 6))
    label(skb, "Sun / Moon size", 10, "sub", false, {Size = UDim2.new(1, -10, 0, 12)})
    slider(skb, 5, 60, sky.sun, function(v)
        sky.sun = v
        if skyTg.Get() then
            local s = skyGet(sky.customActive)
            s.SunAngularSize = v; s.MoonAngularSize = v
        end
    end, UDim2.new(1, -10, 0, 6))
end, "camera, lighting & ESP")

------------------------------------------------------------------------
-- TAB C: Teleports & Interactions
------------------------------------------------------------------------
addHubTab("Teleports", "Compass", function(tab)
    local sel = {p = nil}
    local function names()
        local t = {}
        for _, p in ipairs(Players:GetPlayers()) do if p ~= LP then table.insert(t, p.Name) end end
        return t
    end

    -- 17. Player Selector
    local refreshPI
    local f17 = feature(tab, "Selector", "Player Selector", "Live list of players in the server")
    local dd = dropdown(f17.Body(), names, function(n) sel.p = Players:FindFirstChild(n); if refreshPI then refreshPI() end end, "Select player", 200)
    local function refresh()
        if sel.p and sel.p.Parent ~= Players then sel.p = nil; dd.Set("Select player") end
        if f17.Frame.Parent then dd.Rebuild() end
        if refreshPI then refreshPI() end
    end
    connect(Players.PlayerAdded, function() task.wait(0.1); refresh() end)
    connect(Players.PlayerRemoving, function() task.wait(0.1); refresh() end)

    local function target()
        if not sel.p then toast("Select a player first", "bad") return nil end
        local c = sel.p.Character
        return c, c and c:FindFirstChild("HumanoidRootPart")
    end

    -- 18. Teleport to Player
    local f18 = feature(tab, "TPPlayer", "Teleport to Player", "CFrame to the selected player")
    button(f18.Right, "TP", UDim2.fromOffset(60, 28), function()
        local c, tr = target()
        local r = hrp()
        if tr and r then markPos(); r.CFrame = tr.CFrame * CFrame.new(0, 0, 3) end
    end, true)

    -- shared with the Players window (same teleport as the button above)
    UI.tpTo = function(p)
        local c = p and p.Character
        local tr = c and c:FindFirstChild("HumanoidRootPart")
        local r = hrp()
        if tr and r then markPos(); r.CFrame = tr.CFrame * CFrame.new(0, 0, 3) return true end
        toast("Player has no loaded character", "bad")
        return false
    end

    -- 19. Spectate
    local f19 = feature(tab, "Spectate", "Spectate / View Player", "Locks camera onto their Humanoid")
    featToggle(f19, "spectate", function()
        if not sel.p then toast("Select a player first", "bad") featureToggles.spectate.Off() return end
        loop("spectate", RunService.RenderStepped, function()
            local c = sel.p and sel.p.Character
            local h = c and c:FindFirstChildOfClass("Humanoid")
            local cc = cam()
            if h and cc and cc.CameraSubject ~= h then cc.CameraSubject = h end
        end)
    end, function()
        unloop("spectate")
        local h, cc = hum(), cam()
        if h and cc then cc.CameraSubject = h end
    end)

    -- 20. Orbit
    local f20 = feature(tab, "Orbit", "Orbit Player", "Circle the selected player")
    local orbit = {radius = 10, ang = 0}
    featToggle(f20, "orbit", function()
        if not sel.p then toast("Select a player first", "bad") featureToggles.orbit.Off() return end
        loop("orbit", RunService.RenderStepped, function(dt)
            local c = sel.p and sel.p.Character
            local tr = c and c:FindFirstChild("HumanoidRootPart")
            local r = hrp()
            if not tr or not r then return end
            orbit.ang += dt * 2
            local pos = tr.Position + Vector3.new(math.cos(orbit.ang) * orbit.radius, 0, math.sin(orbit.ang) * orbit.radius)
            r.CFrame = CFrame.lookAt(pos, tr.Position)
            r.AssemblyLinearVelocity = Vector3.zero
        end)
    end, function() unloop("orbit") end)
    local radiusStep = stepper(f20.Body(), 10, 3, 80, 1, function(v) orbit.radius = v end)

    -- 21. Waypoint Saver (5 slots)
    local f21 = feature(tab, "Waypoint", "Waypoint Saver", "5 slots - save and return to positions")
    local wps, wslot = {}, 1
    local wpDD
    wpDD = dropdown(f21.Body(), function()
        local t = {}
        for i = 1, 5 do t[i] = "Slot " .. i .. (wps[i] and " *" or "") end
        return t
    end, function(o) wslot = tonumber(o:match("%d")) or 1 end, "Slot 1", 110)
    button(f21.Right, "Save Pos", UDim2.fromOffset(70, 28), function()
        local r = hrp()
        if r then wps[wslot] = r.CFrame; wpDD.Set("Slot " .. wslot .. " *"); toast("Saved to slot " .. wslot, "good") end
    end)
    button(f21.Right, "Load Pos", UDim2.fromOffset(70, 28), function()
        local r = hrp()
        if r and wps[wslot] then markPos(); r.CFrame = wps[wslot] elseif not wps[wslot] then toast("Slot " .. wslot .. " is empty", "bad") end
    end, true)

    -- 22. Teleport to Spawn
    local f22 = feature(tab, "Spawn", "Teleport to Spawn", "Finds a SpawnLocation or safe origin")
    button(f22.Right, "Go", UDim2.fromOffset(60, 28), function()
        local r = hrp()
        if not r then return end
        markPos()
        local sp = Workspace:FindFirstChildWhichIsA("SpawnLocation", true)
        if sp then
            r.CFrame = sp.CFrame + Vector3.new(0, 5, 0)
        else
            local hit = Workspace:Raycast(Vector3.new(0, 500, 0), Vector3.new(0, -1000, 0))
            r.CFrame = CFrame.new(hit and hit.Position + Vector3.new(0, 4, 0) or Vector3.new(0, 20, 0))
        end
    end, true)

    -- 23. Instant ProximityPrompts
    local f23 = feature(tab, "Prompt", "Instant ProximityPrompts", "HoldDuration = 0 and auto-fire")
    local pp = {orig = {}, on = false}
    local function ppApply(d)
        if d:IsA("ProximityPrompt") then
            if pp.orig[d] == nil then pp.orig[d] = d.HoldDuration end
            d.HoldDuration = 0
        end
    end
    featToggle(f23, "pp", function()
        pp.on = true
        loops.pp_add = Workspace.DescendantAdded:Connect(ppApply)
        loops.pp_hold = PPS.PromptButtonHoldBegan:Connect(function(prompt)
            if fireproximityprompt then pcall(fireproximityprompt, prompt) end
        end)
        task.spawn(function()
            for i, d in ipairs(Workspace:GetDescendants()) do
                if not pp.on then break end
                ppApply(d)
                if i % 500 == 0 then task.wait() end
            end
        end)
    end, function()
        pp.on = false
        unloop("pp_add"); unloop("pp_hold")
        for d, v in pairs(pp.orig) do if d.Parent then d.HoldDuration = v end end
        table.clear(pp.orig)
    end)

    -- 24. Auto-Collect / Magnet Touch
    local f24 = feature(tab, "Magnet", "Auto-Collect / Magnet Touch", "firetouchinterest within 30 studs")
    local mg = {parts = {}, last = {}, on = false}
    local function mgAdd(d)
        if d:IsA("TouchTransmitter") and d.Parent and d.Parent:IsA("BasePart") then mg.parts[d.Parent] = true end
    end
    featToggle(f24, "magnet", function()
        if not firetouchinterest then toast("firetouchinterest not supported by your executor", "bad") end
        mg.on = true
        loops.mg_add = Workspace.DescendantAdded:Connect(mgAdd)
        task.spawn(function()
            for i, d in ipairs(Workspace:GetDescendants()) do
                if not mg.on then break end
                mgAdd(d)
                if i % 500 == 0 then task.wait() end
            end
        end)
        local acc = 0
        loop("magnet", RunService.Heartbeat, function(dt)
            acc += dt
            if acc < 0.3 or not firetouchinterest then return end
            acc = 0
            local r = hrp()
            if not r then return end
            local now = os.clock()
            for part in pairs(mg.parts) do
                if not part.Parent then
                    mg.parts[part] = nil
                elseif (part.Position - r.Position).Magnitude <= 30 and (mg.last[part] or 0) + 1 < now and not part:IsDescendantOf(LP.Character) then
                    local m = part:FindFirstAncestorOfClass("Model")
                    if not (m and m:FindFirstChildOfClass("Humanoid")) then
                        mg.last[part] = now
                        pcall(firetouchinterest, r, part, 0)
                        pcall(firetouchinterest, r, part, 1)
                    end
                end
            end
        end)
    end, function()
        mg.on = false
        unloop("magnet"); unloop("mg_add")
        table.clear(mg.parts); table.clear(mg.last)
    end)

    -- NEW: Return to previous spot
    local fback = feature(tab, "Respawn", "Return to Previous Spot", "Undo your last teleport (press again to swap back)")
    button(fback.Right, "Back", UDim2.fromOffset(60, 28), function()
        local r = hrp()
        if not r then return end
        if not prevPos then toast("No previous position yet", "bad") return end
        local cur = r.CFrame
        r.CFrame = prevPos
        prevPos = cur
    end, true)

    -- NEW: Follow Player
    local fol = {dist = 6}
    local ffol = feature(tab, "Follow", "Follow Player", "Stick behind the selected player")
    featToggle(ffol, "follow", function()
        if not sel.p then toast("Select a player first", "bad") featureToggles.follow.Off() return end
        loop("follow", RunService.Heartbeat, function()
            local c = sel.p and sel.p.Character
            local tr = c and c:FindFirstChild("HumanoidRootPart")
            local r = hrp()
            if not tr or not r then return end
            r.CFrame = tr.CFrame * CFrame.new(0, 0, fol.dist)
            r.AssemblyLinearVelocity = Vector3.zero
        end)
    end, function() unloop("follow") end)
    stepper(ffol.Body(), 6, 2, 50, 1, function(v) fol.dist = v end)

    -- NEW: Player Info
    local fpi = feature(tab, "User", "Player Info", "Details about the selected player")
    local pinfo = label(fpi.Body(), "Select a player in the selector above", 11, "sub", false,
        {Size = UDim2.new(1, -4, 0, 30), TextWrapped = true, TextTruncate = Enum.TextTruncate.None, TextYAlignment = Enum.TextYAlignment.Top})
    refreshPI = function()
        local p = sel.p
        if not p then pinfo.Text = "Select a player in the selector above" return end
        local dist = "n/a"
        local r = hrp()
        local tr = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        if r and tr then dist = string.format("%d studs away", (r.Position - tr.Position).Magnitude) end
        pinfo.Text = string.format("%s (@%s)\nUserId %d  |  Age %d days  |  Team %s  |  %s", p.DisplayName, p.Name, p.UserId, p.AccountAge, p.Team and p.Team.Name or "none", dist)
    end
    button(fpi.Right, "Refresh", UDim2.fromOffset(60, 26), function() refreshPI() end)
    button(fpi.Right, "Copy ID", UDim2.fromOffset(60, 26), function()
        if not sel.p then toast("Select a player first", "bad") return end
        if clipboardSet(tostring(sel.p.UserId)) then toast("UserId copied", "good", 1.2) else toast("Clipboard not supported", "bad") end
    end)
end, "players, waypoints & touch")

------------------------------------------------------------------------
-- TAB D: Character & Fun Physics
------------------------------------------------------------------------
addHubTab("Character", "User", function(tab)
    -- 25. Anti-Void
    local f25 = feature(tab, "AntiVoid", "Anti-Void / Auto-Save", "Returns you to the last safe ground")
    featToggle(f25, "antivoid", function()
        local r0 = hrp()
        local safe = r0 and r0.CFrame
        local last = 0
        loop("antivoid", RunService.Heartbeat, function()
            local r, h = hrp(), hum()
            if not r or not h then return end
            local limit = Workspace.FallenPartsDestroyHeight + 25
            if r.Position.Y < limit then
                if safe then
                    r.CFrame = safe
                    r.AssemblyLinearVelocity = Vector3.zero
                end
            elseif h.FloorMaterial ~= Enum.Material.Air and os.clock() - last > 0.5 then
                safe = r.CFrame + Vector3.new(0, 3, 0)
                last = os.clock()
            end
        end)
    end, function() unloop("antivoid") end)

    -- 26. Fast Respawn (In-Place)
    local f26 = feature(tab, "Respawn", "Fast Respawn (In-Place)", "Reset and return to the same spot")
    button(f26.Right, "Respawn", UDim2.fromOffset(80, 28), function()
        local r, h = hrp(), hum()
        if not r or not h then return end
        local cf = r.CFrame
        local c
        c = LP.CharacterAdded:Connect(function(newChar)
            c:Disconnect()
            local nr = newChar:WaitForChild("HumanoidRootPart", 10)
            if not nr then return end
            local t0 = os.clock()
            while os.clock() - t0 < 0.6 and nr.Parent do
                nr.CFrame = cf
                task.wait()
            end
        end)
        h.Health = 0
    end, true)

    -- 27. Character State Trigger
    local f27 = feature(tab, "State", "Character State Trigger", "Sit, lay down or ragdoll")
    local st = {lay = false, plat = false}
    local b27 = f27.Body()
    local sitP, setSit
    sitP, setSit = pill(b27, "Sit", function()
        local h = hum()
        if h then h.Sit = not h.Sit; setSit(h.Sit) end
    end)
    local layP, setLay
    layP, setLay = pill(b27, "Lay", function()
        local r, h = hrp(), hum()
        if not r or not h then return end
        st.lay = not st.lay
        if st.lay then
            h.PlatformStand = true
            r.CFrame = r.CFrame * CFrame.Angles(-math.pi / 2, 0, 0)
        else
            local _, yaw = r.CFrame:ToOrientation()
            r.CFrame = CFrame.new(r.Position + Vector3.new(0, 3, 0)) * CFrame.Angles(0, yaw, 0)
            h.PlatformStand = false
            h:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
        setLay(st.lay)
    end)
    local psP, setPS
    psP, setPS = pill(b27, "PlatformStand", function()
        local h = hum()
        if not h then return end
        st.plat = not st.plat
        h.PlatformStand = st.plat
        setPS(st.plat)
    end)
    psP.Size = UDim2.fromOffset(112, 26)
    table.insert(charHooks, function() st.lay = false; st.plat = false; setLay(false); setPS(false); setSit(false) end)

    -- 28. Custom Spinbot
    local f28 = feature(tab, "Spin", "Custom Spinbot", "Smooth rotation of your root part")
    local spin = {rpm = 10}
    featToggle(f28, "spin", function()
        loop("spin", RunService.Heartbeat, function(dt)
            local r = hrp()
            if r then r.CFrame = r.CFrame * CFrame.Angles(0, math.rad(spin.rpm * 6 * dt), 0) end
        end)
    end, function() unloop("spin") end)
    stepper(f28.Body(), 10, 1, 500, 5, function(v) spin.rpm = v end)

    -- Anti-Fling / NoFling: nobody can push, spin or fling you
    local faf = feature(tab, "Shield", "Anti-Fling", "Blocks other players from pushing, spinning or flinging you")
    do
        local afParts = setmetatable({}, {__mode = "k"}) -- parts whose collision we switched off (restored when turned off)
        local afPrevV, afPrevW = nil, nil
        local function afStep(skipSpikes)
            -- 1) other players' bodies stop colliding with yours, so their pushes can't reach you
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP and p.Character then
                    for _, part in ipairs(p.Character:GetDescendants()) do
                        if part:IsA("BasePart") and part.CanCollide then
                            pcall(function() part.CanCollide = false end)
                            afParts[part] = true
                        end
                    end
                end
            end
            -- 2) cancel velocity or spin you didn't produce yourself, before physics moves you this step
            local char = LP.Character
            local r = char and char:FindFirstChild("HumanoidRootPart")
            if not r then afPrevV, afPrevW = nil, nil return end
            if not skipSpikes then
                local v, w = r.AssemblyLinearVelocity, r.AssemblyAngularVelocity
                local pv = afPrevV and afPrevV.Magnitude or 0
                local pw = afPrevW and afPrevW.Magnitude or 0
                -- a fling is a sudden jump in speed within one physics step; gravity/jumps/landings are gentler
                if v.Magnitude - pv > 120 or (v.Magnitude > 300 and v.Magnitude > pv) then
                    r.AssemblyLinearVelocity = afPrevV or Vector3.zero
                end
                if w.Magnitude - pw > 40 then
                    r.AssemblyAngularVelocity = afPrevW or Vector3.zero
                end
            end
            afPrevV, afPrevW = r.AssemblyLinearVelocity, r.AssemblyAngularVelocity
        end
        local function afRestore()
            for part in pairs(afParts) do
                pcall(function() part.CanCollide = true end)
            end
            afParts = {}
            afPrevV, afPrevW = nil, nil
        end
        featToggle(faf, "antifling", function()
            loop("antifling", RunService.Stepped, function()
                afStep(featureToggles.fly and featureToggles.fly.Get())
            end)
        end, function() unloop("antifling"); afRestore() end)
    end

    -- NEW: Fix / Unstick
    local fus = feature(tab, "Respawn", "Fix / Unstick", "Clears anchor, sit and platform-stand, then lifts you up")
    button(fus.Right, "Fix", UDim2.fromOffset(60, 28), function()
        local r, h = hrp(), hum()
        if not r or not h then return end
        r.Anchored = false
        h.PlatformStand = false; h.Sit = false
        r.AssemblyLinearVelocity = Vector3.zero
        r.CFrame = r.CFrame + Vector3.new(0, 6, 0)
        h:ChangeState(Enum.HumanoidStateType.GettingUp)
        if featureToggles.freeze and featureToggles.freeze.Get() then featureToggles.freeze.Off() end
        st.lay = false; st.plat = false
        setLay(false); setPS(false); setSit(false)
        toast("Character fixed", "good", 1.2)
    end, true)
end, "physics fun & safety")

------------------------------------------------------------------------
-- TAB E: Performance & Server Utilities
------------------------------------------------------------------------
-- AVATAR tab: remove accessories/hair, apply shirt, pants, accessory or hair by Roblox ID, save/load configs.
-- If the game has a Remotes.Wear remote (the same one used by the Brookhaven code above), IDs are sent
-- to the server, so other players see them. Otherwise the item is added on your own client only.
do
    local RS = game:GetService("ReplicatedStorage")
    local InsertService = game:GetService("InsertService")
    local HttpService = game:GetService("HttpService")
    local AV = {saved = {}, applied = {}, shirtTpl = nil, pantsTpl = nil, shirtOrig = nil, pantsOrig = nil,
                orig = nil, wear = {acc = {}}, conn = nil}

    -- avatar notices always show, even when the Settings "toasts" option is off
    local function avNotice(text, kind, dur)
        local prev = S.toasts
        S.toasts = true
        local ok = pcall(toast, text, kind, dur)
        S.toasts = prev
        if not ok then warn("[SILO avatar] " .. tostring(text)) end
    end

    local function avId(str)
        return tonumber(tostring(str or ""):match("%d+"))
    end

    local function avName(box)
        local n = (tostring(box.Text or ""):gsub("[^%w_%-]", ""))
        if n == "" then n = "default" end
        return n
    end

    local function avPath(name)
        return "SILO_avatar_" .. name .. ".json"
    end

    local function avWearRemote()
        local rem = RS:FindFirstChild("Remotes")
        local w = rem and rem:FindFirstChild("Wear")
        if w and (w:IsA("RemoteFunction") or w:IsA("RemoteEvent")) then return w end
        return nil
    end

    -- sends an ID to the game's Wear remote; true means the server did not refuse it
    local function avServerWear(id)
        local w = avWearRemote()
        if not w or not id or id <= 0 then return false end
        local ok, res = pcall(function()
            if w:IsA("RemoteFunction") then return w:InvokeServer(id) end
            w:FireServer(id)
            return true
        end)
        return ok and res ~= false
    end

    -- read the outfit the character is actually wearing: shirt, pants and accessory/hair IDs
    local function avReadOutfit(char)
        local out = {shirt = nil, pants = nil, acc = {}}
        local h = char and char:FindFirstChildOfClass("Humanoid")
        local ok, d = pcall(function() return h:GetAppliedDescription() end)
        if not (ok and d) then return nil end
        local sh, pa = tonumber(d.Shirt), tonumber(d.Pants)
        if sh and sh > 0 then out.shirt = sh end
        if pa and pa > 0 then out.pants = pa end
        for _, a in ipairs(d:GetAccessories(true)) do
            local id = tonumber(a.AssetId)
            if id and id > 0 then table.insert(out.acc, id) end
        end
        return out
    end

    -- remember what the character wore before the first change (Restore uses it)
    local function avSnapshot(char)
        if AV.orig then return end
        AV.orig = avReadOutfit(char) or {shirt = nil, pants = nil, acc = {}}
    end

    -- loads an asset and returns (container, item). Tries game:GetObjects first (works from an executor),
    -- then InsertService:LoadAsset; a loader that "succeeds" with an empty model no longer stops the other one.
    local function avLoad(id, want)
        local cls = (want == "shirt" and "Shirt") or (want == "pants" and "Pants") or "Accessory"
        local tries = {
            function() return game:GetObjects("rbxassetid://" .. id) end,
            function() return {InsertService:LoadAsset(id)} end,
            function() return game:GetObjects("rbxassetid://" .. id .. "?version=latest") end,
        }
        for n, try in ipairs(tries) do
            local ok, list = pcall(try)
            if not ok then
                warn("[SILO avatar] loader " .. n .. " failed for " .. id .. ": " .. tostring(list))
            elseif type(list) ~= "table" or #list == 0 then
                warn("[SILO avatar] loader " .. n .. " returned nothing for " .. id)
            end
            if ok and type(list) == "table" then
                for _, r in ipairs(list) do
                    if typeof(r) == "Instance" then
                        local item = r:IsA(cls) and r or r:FindFirstChildWhichIsA(cls, true)
                        if item then return r, item end
                    end
                end
            end
        end
        return nil, nil
    end

    local function avSetShirt(char, tpl)
        local sh = char:FindFirstChildOfClass("Shirt")
        if not sh then
            sh = Instance.new("Shirt")
            sh.Parent = char
        end
        sh.ShirtTemplate = tpl
    end

    local function avSetPants(char, tpl)
        local pt = char:FindFirstChildOfClass("Pants")
        if not pt then
            pt = Instance.new("Pants")
            pt.Parent = char
        end
        pt.PantsTemplate = tpl
    end

    -- attaches an accessory/hair: Humanoid:AddAccessory first; if it did not weld the Handle, weld it by hand
    local function avAdd(char, acc)
        local h = char and char:FindFirstChildOfClass("Humanoid")
        if not (h and acc) then return false end
        local handle = acc:FindFirstChild("Handle")
        if not (handle and handle:IsA("BasePart")) then return false end
        pcall(function() handle.Anchored = false; handle.CanCollide = false end)
        local function welded()
            return acc.Parent == char and handle.Parent == acc
                and (handle:FindFirstChild("AccessoryWeld") ~= nil or handle:FindFirstChildWhichIsA("JointInstance") ~= nil)
        end
        pcall(function() h:AddAccessory(acc) end)
        if welded() then return true end

        pcall(function() acc.Parent = char end)
        if acc.Parent ~= char then return false end
        local a1 = handle:FindFirstChildWhichIsA("Attachment")
        local p0, c0, c1
        if a1 then
            for _, d in ipairs(char:GetDescendants()) do
                if d:IsA("Attachment") and d.Name == a1.Name and d.Parent and d.Parent:IsA("BasePart")
                    and not d:FindFirstAncestorWhichIsA("Accessory") then
                    p0, c0, c1 = d.Parent, d.CFrame, a1.CFrame
                    break
                end
            end
        end
        if not p0 then
            local head = char:FindFirstChild("Head")
            if not head then return false end
            p0, c0, c1 = head, CFrame.new(0, head.Size.Y / 2, 0), acc.AttachmentPoint
        end
        local okW = pcall(function()
            local w = Instance.new("Weld")
            w.Name = "AccessoryWeld"
            w.Part0, w.Part1, w.C0, w.C1 = p0, handle, c0, c1
            w.Parent = handle
        end)
        return okW
    end

    -- last resort: add the item through the character's HumanoidDescription
    local function avDescAdd(char, id, accType, layered)
        local h = char and char:FindFirstChildOfClass("Humanoid")
        if not h then return false end
        local ok = pcall(function()
            local d = h:GetAppliedDescription()
            local list = d:GetAccessories(true)
            table.insert(list, {
                AssetId = id,
                AccessoryType = accType or Enum.AccessoryType.Hat,
                IsLayered = layered and true or false,
                Order = #list + 1,
            })
            d:SetAccessories(list, true)
            h:ApplyDescription(d)
        end)
        return ok
    end

    local function avAccSet(char)
        local s = {}
        for _, c in ipairs(char:GetChildren()) do
            if c:IsA("Accessory") then s[c] = true end
        end
        return s
    end

    -- applies one accessory/hair ID. Returns ok, how ("server" / "local" / "desc" / "load" / "attach")
    local function avApplyAcc(char, id)
        -- 1) game Wear remote (visible to others); only counts if a NEW accessory actually shows up
        if avWearRemote() then
            local before = avAccSet(char)
            if avServerWear(id) then
                local t0 = os.clock()
                repeat
                    task.wait(0.15)
                    local c2 = LP.Character or char
                    for c in pairs(avAccSet(c2)) do
                        if not before[c] then
                            if not table.find(AV.wear.acc, id) then table.insert(AV.wear.acc, id) end
                            return true, "server"
                        end
                    end
                until os.clock() - t0 > 1.5
            end
        end

        -- 2) load the item and put it on yourself
        local res, acc = avLoad(id, "acc")
        warn("[SILO avatar] id " .. id .. ": loaded=" .. tostring(acc ~= nil) .. " wearRemote=" .. tostring(avWearRemote() ~= nil))
        local accType, layered
        if acc then
            pcall(function() accType = acc.AccessoryType end)
            layered = acc:FindFirstChildWhichIsA("WrapLayer", true) ~= nil
            for _, c in ipairs(char:GetChildren()) do -- replace an older copy of the same ID
                if c:IsA("Accessory") and c:GetAttribute("SILOId") == id then c:Destroy() end
            end
            local tpl = acc:Clone()
            tpl:SetAttribute("SILOId", id)
            if avAdd(char, tpl:Clone()) then
                for i = #AV.applied, 1, -1 do
                    if AV.applied[i]:GetAttribute("SILOId") == id then table.remove(AV.applied, i) end
                end
                table.insert(AV.applied, tpl)
                if not table.find(AV.wear.acc, id) then table.insert(AV.wear.acc, id) end
                pcall(function() res:Destroy() end)
                return true, "local"
            end
            warn("[SILO avatar] id " .. id .. ": could not attach (no Handle or AddAccessory blocked)")
            pcall(function() res:Destroy() end)
        end

        -- 3) avatar description fallback
        if avDescAdd(char, id, accType or Enum.AccessoryType.Hat, layered) then
            if not table.find(AV.wear.acc, id) then table.insert(AV.wear.acc, id) end
            return true, "desc"
        end
        return false, acc and "attach" or "load"
    end

    local function avParseHex(str)
        local t = tostring(str or ""):gsub("#", "")
        if #t ~= 6 or not t:match("^%x+$") then return nil end
        return Color3.fromRGB(tonumber(t:sub(1, 2), 16), tonumber(t:sub(3, 4), 16), tonumber(t:sub(5, 6), 16))
    end

    local function avColorHex(c)
        return string.format("%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
    end

    local function avSkinRemote()
        local rem = RS:FindFirstChild("Remotes")
        local r = rem and rem:FindFirstChild("ChangeBodyColor")
        if r and (r:IsA("RemoteFunction") or r:IsA("RemoteEvent")) then return r end
        return nil
    end

    local function avCurrentSkinHex(char)
        local bc = char and char:FindFirstChildOfClass("BodyColors")
        return bc and avColorHex(bc.HeadColor3) or nil
    end

    -- game has ChangeBodyColor: the server sets it (BrickColor name, like the Brookhaven code); otherwise local only
    local function avSetSkin(char, c)
        local r = avSkinRemote()
        if r then
            local name = BrickColor.new(c).Name
            if r:IsA("RemoteFunction") then
                pcall(function() r:InvokeServer(name) end)
            else
                pcall(function() r:FireServer(name) end)
            end
            return true
        end
        if not char then return false end
        local bc = char:FindFirstChildOfClass("BodyColors")
        if not bc then
            bc = Instance.new("BodyColors")
            bc.Parent = char
        end
        bc.HeadColor3 = c
        bc.TorsoColor3 = c
        bc.LeftArmColor3 = c
        bc.RightArmColor3 = c
        bc.LeftLegColor3 = c
        bc.RightLegColor3 = c
        return true
    end

    local function avApplySkin(hex, quiet)
        local function say(t, k, d) if not quiet then avNotice(t, k, d) end end
        local c = avParseHex(hex)
        if not c then say("Enter a color like #C68642", "bad", 2.5) return false end
        local char = LP.Character
        if not char then say("No character yet", "bad", 2) return false end
        if AV.skinOrig == nil then AV.skinOrig = avCurrentSkinHex(char) or false end
        if not avSetSkin(char, c) then say("Could not change skin color", "bad", 2.5) return false end
        AV.skin = avColorHex(c)
        say(avSkinRemote() and "Skin sent to the server" or "Skin changed (local only)", "good", 2)
        return true
    end

    local function avStrip(char)
        avSnapshot(char)
        local n = 0
        for _, c in ipairs(char:GetChildren()) do
            if c:IsA("Accessory") then
                table.insert(AV.saved, c:Clone())
                c:Destroy()
                n += 1
            end
        end
        AV.applied = {}
        AV.wear.acc = {}
        return n
    end

    local function avRestore(char)
        local n = 0
        if char and AV.orig and avWearRemote() then
            if AV.orig.shirt then avServerWear(AV.orig.shirt) task.wait(0.2) end
            if AV.orig.pants then avServerWear(AV.orig.pants) task.wait(0.2) end
            for _, id in ipairs(AV.orig.acc) do
                avServerWear(id)
                task.wait(0.2)
                n += 1
            end
        end
        if char then
            for _, c in ipairs(AV.saved) do
                if avAdd(char, c:Clone()) then n += 1 end
            end
            if AV.shirtOrig then avSetShirt(char, AV.shirtOrig)
            elseif AV.shirtOrig == false then
                local sh = char:FindFirstChildOfClass("Shirt")
                if sh then sh:Destroy() end
            end
            if AV.pantsOrig then avSetPants(char, AV.pantsOrig)
            elseif AV.pantsOrig == false then
                local pt = char:FindFirstChildOfClass("Pants")
                if pt then pt:Destroy() end
            end
        end
        if char and AV.skinOrig then
            local c = avParseHex(AV.skinOrig)
            if c then avSetSkin(char, c) end
        end
        AV.skin, AV.skinOrig = nil, nil
        AV.saved = {}
        AV.orig = nil
        AV.wear = {acc = {}}
        AV.applied = {}
        AV.shirtOrig, AV.shirtTpl = nil, nil
        AV.pantsOrig, AV.pantsTpl = nil, nil
        return n
    end

    -- returns true when the item was applied; quiet = no toasts (used by Load config)
    local function avApply(id, want, quiet)
        local function say(t, k, d) if not quiet then avNotice(t, k, d) end end
        local char = LP.Character
        if not char then say("No character yet", "bad", 2) return false end
        if not id then say("Enter a valid ID or link", "bad", 2) return false end
        avSnapshot(char)

        if want == "acc" then
            local okA, how = avApplyAcc(char, id)
            AV.lastHow = okA and how or nil
            if okA then
                if how == "server" then say("Applied - EVERYONE can see it (sent to the server)", "good", 3)
                else say("Applied - only YOU can see it (this game has no way to share it)", "good", 3.5) end
            elseif how == "load" then
                say("Could not load ID " .. id .. " (not an accessory/hair, or it cannot be loaded here)", "bad", 3)
            else
                say("Loaded ID " .. id .. " but could not attach it", "bad", 3)
            end
            return okA
        end

        -- game has a Wear remote: the server applies it, so everyone can see it
        if avWearRemote() then
            if not avServerWear(id) then say("The server refused ID " .. id, "bad", 2.5) return false end
            if want == "shirt" then AV.wear.shirt = id
            elseif want == "pants" then AV.wear.pants = id
            else table.insert(AV.wear.acc, id) end
            say("Sent to the server (others can see it)", "good", 2)
            return true
        end

        -- no Wear remote: local only (visible to you)
        local res = avLoad(id, want)
        if not res then say("Could not load ID " .. id, "bad", 2.5) return false end
        local shirt = res:IsA("Shirt") and res or res:FindFirstChildWhichIsA("Shirt", true)
        local pants = res:IsA("Pants") and res or res:FindFirstChildWhichIsA("Pants", true)
        local acc = nil
        local done = false

        if want == "shirt" and shirt then
            if AV.shirtOrig == nil then
                local old = char:FindFirstChildOfClass("Shirt")
                AV.shirtOrig = old and old.ShirtTemplate or false
            end
            avSetShirt(char, shirt.ShirtTemplate)
            AV.shirtTpl = shirt.ShirtTemplate
            AV.wear.shirt = id
            done = true
        elseif want == "pants" and pants then
            if AV.pantsOrig == nil then
                local old = char:FindFirstChildOfClass("Pants")
                AV.pantsOrig = old and old.PantsTemplate or false
            end
            avSetPants(char, pants.PantsTemplate)
            AV.pantsTpl = pants.PantsTemplate
            AV.wear.pants = id
            done = true
        elseif want == "acc" and acc then
            local tpl = acc:Clone()
            if avAdd(char, tpl:Clone()) then
                table.insert(AV.applied, tpl)
                table.insert(AV.wear.acc, id)
                done = true
            end
        end

        pcall(function() res:Destroy() end)
        if done then
            say("Applied (local only: this game has no Wear remote)", "good", 2.5)
        elseif want == "shirt" then
            say("No shirt found in that ID", "bad", 2.5)
        elseif want == "pants" then
            say("No pants found in that ID", "bad", 2.5)
        else
            say("No accessory or hair found in that ID", "bad", 2.5)
        end
        return done
    end

    local function avReapply(char)
        if not char:WaitForChild("Humanoid", 5) then return end
        task.wait(1) -- let the new character finish loading
        if AV.skin then
            local c = avParseHex(AV.skin)
            if c then avSetSkin(char, c) end
        end
        if avWearRemote() then
            if AV.wear.shirt then avServerWear(AV.wear.shirt) task.wait(0.3) end
            if AV.wear.pants then avServerWear(AV.wear.pants) task.wait(0.3) end
            for _, id in ipairs(AV.wear.acc) do
                avServerWear(id)
                task.wait(0.3)
            end
        else
            if AV.shirtTpl then avSetShirt(char, AV.shirtTpl) end
            if AV.pantsTpl then avSetPants(char, AV.pantsTpl) end
            for _, tpl in ipairs(AV.applied) do avAdd(char, tpl:Clone()) end
        end
    end

    local function avSaveConfig(name)
        local char = LP.Character
        if not char then avNotice("No character yet", "bad", 2) return end
        if not writefile then avNotice("File saving not supported here", "bad", 2.5) return end
        local out = avReadOutfit(char)
        if not out then avNotice("Could not read your outfit", "bad", 2.5) return end
        out.skin = avCurrentSkinHex(char)
        for _, id in ipairs(AV.wear.acc) do
            if not table.find(out.acc, id) then table.insert(out.acc, id) end
        end
        local okE, json = pcall(function() return HttpService:JSONEncode(out) end)
        if not okE then avNotice("Could not encode the outfit", "bad", 2.5) return end
        local okW = pcall(writefile, avPath(name), json)
        if okW then
            avNotice("Saved '" .. name .. "' (" .. #out.acc .. " accessories)", "good", 2)
        else
            avNotice("Could not write the config file", "bad", 2.5)
        end
    end

    local function avLoadConfig(name)
        if not (isfile and readfile and isfile(avPath(name))) then
            avNotice("No saved config named '" .. name .. "'", "bad", 2.5)
            return
        end
        local okR, data = pcall(function() return HttpService:JSONDecode(readfile(avPath(name))) end)
        if not okR or type(data) ~= "table" then avNotice("Config file is damaged", "bad", 2.5) return end
        avNotice("Loading '" .. name .. "'...", "good", 1.5)
        task.spawn(function()
            local n, total = 0, 0
            local function go(id, kind)
                id = tonumber(id)
                if not id or id <= 0 then return end
                total += 1
                if avApply(id, kind, true) then n += 1 end
                task.wait(0.3)
            end
            go(data.shirt, "shirt")
            go(data.pants, "pants")
            if type(data.skin) == "string" then
                total += 1
                if avApplySkin(data.skin, true) then n += 1 end
                task.wait(0.3)
            end
            if type(data.acc) == "table" then
                for _, id in ipairs(data.acc) do go(id, "acc") end
            end
            avNotice("Loaded " .. n .. " of " .. total .. " items", (total > 0 and n == total) and "good" or "bad", 2.5)
        end)
    end

    addHubTab("Avatar", "Palette", function(tab)
        local fr = feature(tab, "Palette", "Remove Accessories & Hair", "Takes off every accessory and hair on your character")
        button(fr.Right, "Remove", UDim2.fromOffset(74, 28), function()
            local char = LP.Character
            if not char then avNotice("No character yet", "bad", 2) return end
            local n = avStrip(char)
            avNotice("Removed " .. n .. " item(s) on your screen", "good", 1.5)
        end, true)
        button(fr.Right, "Restore", UDim2.fromOffset(74, 28), function()
            local n = avRestore(LP.Character)
            avNotice("Restored (" .. n .. " item(s))", "good", 1.5)
        end)

        local fs = feature(tab, "Palette", "Shirt by Roblox ID", "Paste a shirt ID or catalog link, then Apply")
        local sBox = textbox(fs.Body(), "", UDim2.new(1, -10, 0, 26), {PlaceholderText = "Shirt ID or link"})
        button(fs.Right, "Apply", UDim2.fromOffset(74, 28), function()
            avApply(avId(sBox.Text), "shirt")
        end, true)

        local fp = feature(tab, "Palette", "Pants by Roblox ID", "Paste a pants ID or catalog link, then Apply")
        local pBox = textbox(fp.Body(), "", UDim2.new(1, -10, 0, 26), {PlaceholderText = "Pants ID or link"})
        button(fp.Right, "Apply", UDim2.fromOffset(74, 28), function()
            avApply(avId(pBox.Text), "pants")
        end, true)

        local fa = feature(tab, "Palette", "Accessories / Hair (4 slots)", "Fill up to 4 accessory or hair IDs, then Apply All")
        local slots = {}
        for i = 1, 4 do
            slots[i] = textbox(fa.Body(), "", UDim2.new(1, -10, 0, 26), {PlaceholderText = "Slot " .. i .. ": accessory or hair ID or link"})
        end
        button(fa.Right, "Apply All", UDim2.fromOffset(80, 28), function()
            if AV.busy then avNotice("Still applying, one moment...", "bad", 1.5) return end
            local ids, seen = {}, {}
            for i, b in ipairs(slots) do
                local txt = tostring(b.Text or "")
                local id = avId(txt)
                if txt:match("%S") and not id then
                    avNotice("Slot " .. i .. ": enter a valid ID or link", "bad", 2.5)
                    return
                end
                if id and not seen[id] then
                    seen[id] = true
                    table.insert(ids, id)
                end
            end
            if #ids == 0 then avNotice("Enter at least one ID", "bad", 2) return end
            AV.busy = true
            task.spawn(function()
                local okN, failed, shared, mine = 0, {}, 0, 0
                pcall(function()
                    for _, id in ipairs(ids) do
                        if avApply(id, "acc", true) then
                            okN += 1
                            if AV.lastHow == "server" then shared += 1 else mine += 1 end
                        else
                            table.insert(failed, tostring(id))
                        end
                        task.wait(0.25)
                    end
                end)
                AV.busy = false
                if #failed == 0 then
                    local vis = (mine == 0 and "EVERYONE can see them")
                        or (shared == 0 and "only YOU can see them")
                        or (shared .. " visible to everyone, " .. mine .. " only to you")
                    avNotice("Applied " .. okN .. " of " .. #ids .. " - " .. vis, "good", 4)
                else
                    avNotice("Applied " .. okN .. " of " .. #ids .. " (failed: " .. table.concat(failed, ", ") .. ")", "bad", 4)
                end
            end)
        end, true)
        button(fa.Right, "Clear", UDim2.fromOffset(60, 28), function()
            for _, b in ipairs(slots) do b.Text = "" end
        end)

        local fc = feature(tab, "Palette", "Save / Load Avatar", "Saves your current shirt, pants and accessories/hair to a named config")
        local cBox = textbox(fc.Body(), "", UDim2.new(1, -10, 0, 26), {PlaceholderText = "Config name (blank = default)"})
        button(fc.Right, "Save", UDim2.fromOffset(60, 28), function()
            avSaveConfig(avName(cBox))
        end, true)
        button(fc.Right, "Load", UDim2.fromOffset(60, 28), function()
            avLoadConfig(avName(cBox))
        end)

        local fsk = feature(tab, "Palette", "Skin Color", "Paste a hex color like #C68642, then Apply (Restore undoes it)")
        local kBox = textbox(fsk.Body(), "", UDim2.new(1, -10, 0, 26), {PlaceholderText = "#RRGGBB"})
        button(fsk.Right, "Apply", UDim2.fromOffset(74, 28), function()
            avApplySkin(kBox.Text, false)
        end, true)

        local fk = feature(tab, "Palette", "Keep Look on Respawn", "Re-applies your items after you respawn")
        featToggle(fk, "av_keep", function()
            AV.conn = LP.CharacterAdded:Connect(function(c) task.spawn(avReapply, c) end)
        end, function()
            if AV.conn then AV.conn:Disconnect(); AV.conn = nil end
        end)
    end, "avatar editor")
end

addHubTab("Server", "Server", function(tab)
    -- 29. Rejoin
    local f29 = feature(tab, "Rejoin", "Rejoin Server", "Rejoin this exact server (new one if you are alone)")
    button(f29.Right, "Rejoin", UDim2.fromOffset(70, 28), function()
        toast("Rejoining...")
        if #Players:GetPlayers() <= 1 then
            LP:Kick("\nSILO: Rejoining...")
            task.wait()
            TeleportService:Teleport(game.PlaceId, LP)
        else
            TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
        end
    end, true)

    -- 30. Server Hop
    local f30 = feature(tab, "Hop", "Server Hop", "Random or lowest-population server")
    local function hop(lowest)
        toast("Searching servers...")
        local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&limit=100"):format(game.PlaceId, lowest and "Asc" or "Desc")
        local body = httpGet(url)
        if not body then toast("Server list request failed", "bad") return end
        local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
        if not ok or type(data) ~= "table" or not data.data then toast("Unexpected server response", "bad") return end
        local c = {}
        for _, s in ipairs(data.data) do
            if s.id ~= game.JobId and s.playing and s.maxPlayers and s.playing < s.maxPlayers then table.insert(c, s) end
        end
        if #c == 0 then toast("No suitable server found", "bad") return end
        local pick
        if lowest then
            table.sort(c, function(a, b) return a.playing < b.playing end)
            pick = c[1]
        else
            pick = c[math.random(#c)]
        end
        toast("Joining server (" .. pick.playing .. " players)", "good")
        TeleportService:TeleportToPlaceInstance(game.PlaceId, pick.id, LP)
    end
    local b30 = f30.Body()
    button(b30, "Hop Random", UDim2.fromOffset(110, 28), function() hop(false) end, true)
    button(b30, "Lowest Server", UDim2.fromOffset(110, 28), function() hop(true) end)

    -- NEW: Server Finder (filters: low population / best ping / random)
    local function fetchServers(order, pages)
        local out, cursor = {}, nil
        for _ = 1, pages do
            local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&limit=100"):format(game.PlaceId, order)
            if cursor then url = url .. "&cursor=" .. HttpService:UrlEncode(cursor) end
            local body = httpGet(url)
            if not body then break end
            local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
            if not ok or type(data) ~= "table" or not data.data then break end
            for _, s in ipairs(data.data) do table.insert(out, s) end
            cursor = data.nextPageCursor
            if not cursor then break end
        end
        return out
    end
    local function joinServer(s)
        toast("Joining server (" .. s.playing .. " players)", "good", 2)
        TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LP)
    end

    local fsf = feature(tab, "Hop", "Server Finder", "Filter by players or ping, then pick a server")
    local sfb = fsf.Body()
    local sfState = {mode = "Low pop", minP = 1, maxP = 100}
    local modePills = {}
    for _, m in ipairs({"Low pop", "Best ping", "Random"}) do
        local _, setP = pill(sfb, m, function()
            sfState.mode = m
            for k, st in pairs(modePills) do st(k == m) end
        end)
        modePills[m] = setP
    end
    modePills["Low pop"](true)
    label(sfb, "Players", 11, "sub", false, {Size = UDim2.fromOffset(48, 26)})
    stepper(sfb, 1, 0, 100, 1, function(v) sfState.minP = v end)
    label(sfb, "to", 11, "sub", false, {Size = UDim2.fromOffset(16, 26), TextXAlignment = Enum.TextXAlignment.Center})
    stepper(sfb, 100, 1, 200, 1, function(v) sfState.maxP = v end)

    local sfResults = New("Frame", {Parent = sfb, BackgroundTransparency = 1, Size = UDim2.new(1, -10, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 100})
    list(sfResults, 3)
    local function findServers()
        local pool = fetchServers(sfState.mode == "Low pop" and "Asc" or "Desc", 3)
        if #pool == 0 then toast("Server list request failed", "bad") return nil end
        local c = {}
        for _, s in ipairs(pool) do
            if s.id ~= game.JobId and s.playing and s.maxPlayers and s.playing < s.maxPlayers
                and s.playing >= sfState.minP and s.playing <= sfState.maxP then
                table.insert(c, s)
            end
        end
        if sfState.mode == "Low pop" then
            table.sort(c, function(a, b) return a.playing < b.playing end)
        elseif sfState.mode == "Best ping" then
            table.sort(c, function(a, b) return (a.ping or 1e9) < (b.ping or 1e9) end)
        else
            for i = #c, 2, -1 do local j = math.random(i); c[i], c[j] = c[j], c[i] end
        end
        return c
    end
    local function showResults(c)
        for _, ch in ipairs(sfResults:GetChildren()) do if ch:IsA("GuiObject") then ch:Destroy() end end
        if #c == 0 then toast("No server matches those filters", "bad") return end
        for i = 1, math.min(8, #c) do
            local s = c[i]
            local row = New("Frame", {Parent = sfResults, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 26), LayoutOrder = i})
            local pingTxt = s.ping and (math.floor(s.ping) .. " ms") or "ping n/a"
            label(row, ("%d/%d players  |  %s"):format(s.playing, s.maxPlayers, pingTxt), 11, "text", false,
                {Size = UDim2.new(1, -64, 1, 0), Position = UDim2.fromOffset(2, 0)})
            local jb = button(row, "Join", UDim2.fromOffset(56, 24), function() joinServer(s) end, true)
            jb.AnchorPoint = Vector2.new(1, 0.5); jb.Position = UDim2.fromScale(1, 0.5)
        end
        toast(#c .. " servers found", "good", 1.5)
    end
    button(sfb, "Find Servers", UDim2.fromOffset(110, 28), function()
        toast("Searching servers...")
        local c = findServers()
        if c then showResults(c) end
    end, true)
    button(sfb, "Join Best Match", UDim2.fromOffset(120, 28), function()
        toast("Searching servers...")
        local c = findServers()
        if c and #c > 0 then joinServer(c[1]) elseif c then toast("No server matches those filters", "bad") end
    end)

    -- NEW: Private-Server Finder
    -- Roblox only lists PUBLIC servers without a login cookie, so this finds near-empty public servers
    -- (the closest thing to a private one) and can also join any server by Job ID.
    local fpv = feature(tab, "Key", "Private-Server Finder", "Near-empty servers + join by Job ID")
    local pvb = fpv.Body()
    local pvMax = 3
    label(pvb, "Max players", 11, "sub", false, {Size = UDim2.fromOffset(72, 26)})
    stepper(pvb, 3, 1, 15, 1, function(v) pvMax = v end)
    button(pvb, "Find Quiet Server", UDim2.fromOffset(130, 28), function()
        toast("Searching quiet servers...")
        local pool = fetchServers("Asc", 5)
        if #pool == 0 then toast("Server list request failed", "bad") return end
        local best
        for _, s in ipairs(pool) do
            if s.id ~= game.JobId and s.playing and s.maxPlayers and s.playing >= 1 and s.playing <= pvMax and s.playing < s.maxPlayers then
                if not best or s.playing < best.playing then best = s end
            end
        end
        if best then joinServer(best) else toast("No server with " .. pvMax .. " or fewer players", "bad") end
    end, true)
    local jobBox = textbox(pvb, "", UDim2.new(1, -10, 0, 26), {PlaceholderText = "Paste a server Job ID"})
    button(pvb, "Join Job ID", UDim2.fromOffset(100, 28), function()
        local id = jobBox.Text:gsub("%s", "")
        if #id < 10 then toast("Enter a valid Job ID", "bad") return end
        toast("Joining server...", "good", 1.5)
        TeleportService:TeleportToPlaceInstance(game.PlaceId, id, LP)
    end, true)
    button(pvb, "Copy My Job ID", UDim2.fromOffset(120, 28), function()
        if clipboardSet(game.JobId) then toast("Job ID copied", "good", 1.5) else toast("Clipboard not supported", "bad") end
    end)

    -- 31. FPS Booster
    local f31 = feature(tab, "Potato", "FPS Booster (Potato Mode)", "One-way: strips effects and textures")
    button(f31.Right, "Boost", UDim2.fromOffset(70, 28), function()
        toast("Optimizing...")
        pcall(function() Lighting.GlobalShadows = false end)
        pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
        local chars = {}
        for _, p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(chars, p.Character) end end
        local function inChar(d) for _, c in ipairs(chars) do if d:IsDescendantOf(c) then return true end end return false end
        local n = 0
        for i, d in ipairs(Workspace:GetDescendants()) do
            if d:IsA("ParticleEmitter") or d:IsA("Trail") then
                d:Destroy(); n += 1
            elseif (d:IsA("Decal") or d:IsA("Texture")) and not inChar(d) then
                d:Destroy(); n += 1
            elseif d:IsA("BasePart") and not d:IsA("Terrain") then
                d.Material = Enum.Material.SmoothPlastic
            end
            if i % 400 == 0 then task.wait() end
        end
        toast("FPS Booster done (" .. n .. " effects removed)", "good")
    end, true)

    -- 32. Anti-Staff / Mod Detector
    local f32 = feature(tab, "Shield", "Anti-Staff / Mod Detector", "Alerts when group rank >= 200 joins")
    local stopSt, alerted = nil, {}
    local function checkStaff(p)
        if alerted[p] then return end
        task.spawn(function()
            local ok, rank = pcall(function() return p:GetRankInGroup(game.CreatorId) end)
            if ok and rank and rank >= 200 then
                alerted[p] = true
                toast("STAFF DETECTED: " .. p.DisplayName .. " (@" .. p.Name .. ") - rank " .. rank, "bad", 8)
            end
        end)
    end
    featToggle(f32, "antistaff", function()
        stopSt = perPlayer("antistaff", checkStaff, function(p) alerted[p] = nil end)
        loops.antistaff_join = Players.PlayerAdded:Connect(checkStaff)
        for _, p in ipairs(Players:GetPlayers()) do if p ~= LP then checkStaff(p) end end
    end, function()
        unloop("antistaff_join")
        if stopSt then stopSt() stopSt = nil end
        table.clear(alerted)
    end)

    -- NEW: Join / Leave Alerts
    local fja = feature(tab, "Bell", "Join / Leave Alerts", "Popup when players join or leave")
    featToggle(fja, "joinalerts", function()
        loops.ja_add = Players.PlayerAdded:Connect(function(p) toast(p.DisplayName .. " joined", "good", 3) end)
        loops.ja_rem = Players.PlayerRemoving:Connect(function(p) toast(p.DisplayName .. " left", nil, 3) end)
    end, function() unloop("ja_add"); unloop("ja_rem") end)

    -- NEW: Auto-Rejoin
    local far = feature(tab, "Rejoin", "Auto-Rejoin", "Rejoin automatically if you get disconnected")
    featToggle(far, "autorejoin", function()
        loops.autorejoin = game:GetService("GuiService").ErrorMessageChanged:Connect(function(msg)
            if msg and msg ~= "" then
                task.wait(2)
                pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) end)
                task.wait(5)
                pcall(function() TeleportService:Teleport(game.PlaceId, LP) end)
            end
        end)
    end, function() unloop("autorejoin") end)

    -- NEW: Copy Join Script
    local fjs = feature(tab, "Copy", "Copy Join Script", "Copies a snippet that rejoins this exact server")
    button(fjs.Right, "Copy", UDim2.fromOffset(60, 28), function()
        local code = string.format('game:GetService("TeleportService"):TeleportToPlaceInstance(%d, "%s", game.Players.LocalPlayer)', game.PlaceId, game.JobId)
        if clipboardSet(code) then toast("Join script copied", "good", 1.5) else toast("Clipboard not supported", "bad") end
    end, true)
end, "rejoin, hop & alerts")

------------------------------------------------------------------------
-- TAB F: Utility (new)
------------------------------------------------------------------------
addHubTab("Utility", "Tools", function(tab)
    local function clip(txt)
        local c = setclipboard or toclipboard or (Clipboard and Clipboard.set)
        if c and txt then pcall(c, txt) toast("Copied to clipboard", "good", 1.5) else toast("Clipboard not supported", "bad") end
    end

    -- Keybinds: floating squircle panel with the features you pick, plus a "+" to customize them
    local fkb = feature(tab, "Keyboard", "Keybinds", "Floating quick panel - tap + to pick features and keys")
    local kbd = {on = false, shown = {fly = true, noclip = true, infjump = true, fullbright = true}, keys = {}, last = 0, paints = {}, min = false}
    local KBFILE = "SILO_keybinds.json"
    if isfile and readfile and isfile(KBFILE) then
        pcall(function()
            local d = HttpService:JSONDecode(readfile(KBFILE))
            if type(d.shown) == "table" then
                kbd.shown = {}
                for _, k in ipairs(d.shown) do kbd.shown[k] = true end
            end
            if type(d.keys) == "table" then
                for k, n in pairs(d.keys) do
                    local ok, kc = pcall(function() return Enum.KeyCode[n] end)
                    if ok and kc then kbd.keys[k] = kc end
                end
            end
        end)
    end
    local function kbSave()
        if not writefile then return end
        local sh, ks = {}, {}
        for k in pairs(kbd.shown) do table.insert(sh, k) end
        for k, kc in pairs(kbd.keys) do ks[k] = kc.Name end
        pcall(function() writefile(KBFILE, HttpService:JSONEncode({shown = sh, keys = ks})) end)
    end
    local function kbTitle(k) local t = featureToggles[k] return (t and t.Title) or k end
    local function kbSorted(src)
        local out = {}
        for k in pairs(src) do if featureToggles[k] and k ~= "keybinds" then table.insert(out, k) end end
        table.sort(out, function(a, b) return kbTitle(a):lower() < kbTitle(b):lower() end)
        return out
    end

    local NSK = NumberSequenceKeypoint.new
    local KBW = 178
    local function styled(f, r, strokeThk)
        New("UICorner", {Parent = f, CornerRadius = UDim.new(0, r)})
        local st = New("UIStroke", {Parent = f, Thickness = strokeThk or 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
        style(st, function() st.Color = T.stroke; st.Transparency = 0.4 end)
        return st
    end

    -- soft accent glow that sits behind the panels
    local function makeGlow()
        return New("ImageLabel", {Parent = gui, BackgroundTransparency = 1, Image = "rbxassetid://6014261993", ScaleType = Enum.ScaleType.Slice,
            SliceCenter = Rect.new(49, 49, 450, 450), AnchorPoint = Vector2.new(0.5, 0.5), ImageTransparency = 0.6, Visible = false, ZIndex = 15})
    end
    local pGlow, kGlow = makeGlow(), makeGlow()
    style(pGlow, function() pGlow.ImageColor3 = Accent end)
    style(kGlow, function() kGlow.ImageColor3 = Accent end)

    local panel = New("Frame", {Name = "SiloKeybinds", Parent = gui, Position = UDim2.new(0, 84, 0.3, 0), Size = UDim2.fromOffset(KBW, 0),
        AutomaticSize = Enum.AutomaticSize.Y, BorderSizePixel = 0, Visible = false, ZIndex = 16})
    local pGrad = New("UIGradient", {Parent = panel, Rotation = 60})
    style(panel, function()
        panel.BackgroundColor3 = WHITE
        pGrad.Color = ColorSequence.new(T.card:Lerp(Accent, 0.07), T.panel:Lerp(T.bg, 0.5))
        panel.BackgroundTransparency = 0.04
    end)
    local pStroke = styled(panel, 22, 1.6)
    pad(panel, 8); list(panel, 6, nil, Enum.HorizontalAlignment.Center)

    -- header: icon, title, live count, minimise + close, animated shine, drag handle
    local kh = New("Frame", {Parent = panel, Size = UDim2.new(1, 0, 0, 32), BorderSizePixel = 0, ClipsDescendants = true, LayoutOrder = 0})
    New("UICorner", {Parent = kh, CornerRadius = UDim.new(0, 16)})
    style(kh, function() kh.BackgroundColor3 = Accent; kh.BackgroundTransparency = 0.78 end)
    local shine = New("Frame", {Parent = kh, BackgroundColor3 = WHITE, BackgroundTransparency = 0, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.new(0, 36, 1.8, 0), Rotation = 20, Position = UDim2.new(-0.3, 0, 0.5, 0)})
    New("UIGradient", {Parent = shine, Transparency = NumberSequence.new({NSK(0, 1), NSK(0.5, 0.82), NSK(1, 1)})})
    drawIcon(kh, "Keyboard", 15, "accent", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0)})
    label(kh, "Keybinds", 12, "text", true, {Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -92, 1, 0), TextYAlignment = Enum.TextYAlignment.Center})
    local cntL = label(kh, "", 9, "sub", false, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -56, 0.5, 0), Size = UDim2.fromOffset(18, 14), TextXAlignment = Enum.TextXAlignment.Right})
    draggable(kh, panel)
    local minBtn = iconButton(kh, "Minus", UDim2.fromOffset(22, 22), nil, false, 12, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -30, 0.5, 0)})
    local maxBtn = iconButton(kh, "Resize", UDim2.fromOffset(22, 22), nil, false, 11, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -30, 0.5, 0), Visible = false})
    local closeBtn = iconButton(kh, "Close", UDim2.fromOffset(22, 22), nil, false, 12, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -5, 0.5, 0)})

    local rowsF = New("Frame", {Parent = panel, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1})
    list(rowsF, 4)

    local function kbRebuild()
        for _, c in ipairs(rowsF:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
        kbd.paints = {}
        local ks = kbSorted(kbd.shown)
        cntL.Text = tostring(#ks)
        if #ks == 0 then
            label(rowsF, "Tap + to add features", 10, "sub", false, {Size = UDim2.new(1, 0, 0, 20), TextXAlignment = Enum.TextXAlignment.Center, LayoutOrder = 1})
        end
        for i, k in ipairs(ks) do
            local tg = featureToggles[k]
            local r = New("TextButton", {Parent = rowsF, Size = UDim2.new(1, 0, 0, 28), Text = "", AutoButtonColor = false, BorderSizePixel = 0, LayoutOrder = i, ClipsDescendants = true})
            New("UICorner", {Parent = r, CornerRadius = UDim.new(0, 12)})
            local rs = New("UIStroke", {Parent = r, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
            local bar = New("Frame", {Parent = r, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 6), Size = UDim2.fromOffset(3, 16)})
            New("UICorner", {Parent = bar, CornerRadius = UDim.new(1, 0)})
            local nameL = New("TextLabel", {Parent = r, BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -56, 1, 0), Text = kbTitle(k),
                TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd})
            local cap = New("Frame", {Parent = r, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(40, 18), BorderSizePixel = 0})
            New("UICorner", {Parent = cap, CornerRadius = UDim.new(0, 7)})
            local cs = New("UIStroke", {Parent = cap, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
            local keyL = New("TextLabel", {Parent = cap, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = kbd.keys[k] and kbd.keys[k].Name or "-", TextSize = 9,
                TextTruncate = Enum.TextTruncate.AtEnd})
            local hover = false
            local function paint()
                local on = tg.Get()
                tw(r, {BackgroundColor3 = on and Accent or T.input, BackgroundTransparency = on and 0.12 or (hover and 0.05 or 0.25)}, 0.15)
                rs.Color = on and Accent or T.stroke; rs.Transparency = on and 0.1 or 0.55
                bar.BackgroundColor3 = on and WHITE or Accent; bar.BackgroundTransparency = on and 0.1 or 0.5
                nameL.TextColor3 = on and WHITE or T.text
                cap.BackgroundColor3 = on and WHITE or T.bg; cap.BackgroundTransparency = on and 0.8 or 0.2
                cs.Color = on and WHITE or T.stroke; cs.Transparency = on and 0.5 or 0.4
                keyL.TextColor3 = on and WHITE or T.sub
                nameL.Font = fontB(); keyL.Font = fontB()
            end
            style(r, paint)
            kbd.paints[k] = paint
            r.MouseEnter:Connect(function() hover = true; paint() end)
            r.MouseLeave:Connect(function() hover = false; paint() end)
            r.MouseButton1Click:Connect(function() tg.Set(not tg.Get()); paint() end)
        end
    end

    -- "+" button (customize)
    local addB = New("TextButton", {Parent = panel, Size = UDim2.new(1, 0, 0, 28), Text = "+", TextSize = 20, BorderSizePixel = 0, AutoButtonColor = false, LayoutOrder = 2})
    New("UICorner", {Parent = addB, CornerRadius = UDim.new(0, 14)})
    style(addB, function() addB.BackgroundColor3 = Accent; addB.TextColor3 = WHITE; addB.Font = fontB() end)
    addB.MouseEnter:Connect(function() tw(addB, {BackgroundTransparency = 0.25}, 0.12) end)
    addB.MouseLeave:Connect(function() tw(addB, {BackgroundTransparency = 0}, 0.12) end)

    -- customize window (same look, close button)
    local picker, pickBuild
    picker = New("Frame", {Name = "SiloKeybindPicker", Parent = gui, Position = UDim2.new(0, 84 + KBW + 10, 0.3, 0), Size = UDim2.fromOffset(272, 284), BorderSizePixel = 0, Visible = false, ZIndex = 17})
    local kGrad = New("UIGradient", {Parent = picker, Rotation = 60})
    style(picker, function()
        picker.BackgroundColor3 = WHITE
        kGrad.Color = ColorSequence.new(T.card:Lerp(Accent, 0.07), T.panel:Lerp(T.bg, 0.5))
        picker.BackgroundTransparency = 0.03
    end)
    local kStroke = styled(picker, 20, 1.6)
    pad(picker, 8)
    local pHead = New("Frame", {Parent = picker, Size = UDim2.new(1, 0, 0, 36), BorderSizePixel = 0})
    New("UICorner", {Parent = pHead, CornerRadius = UDim.new(0, 14)})
    style(pHead, function() pHead.BackgroundColor3 = Accent; pHead.BackgroundTransparency = 0.78 end)
    label(pHead, "Customize Keybinds", 12, "text", true, {Position = UDim2.fromOffset(12, 3), Size = UDim2.new(1, -44, 0, 16)})
    label(pHead, "Toggle = show on panel  |  tap a key to bind (Esc clears)", 8, "sub", false, {Position = UDim2.fromOffset(12, 20), Size = UDim2.new(1, -44, 0, 12)})
    iconButton(pHead, "Close", UDim2.fromOffset(22, 22), function() picker.Visible = false; kGlow.Visible = false end, false, 12, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0)})
    draggable(pHead, picker)
    local pScroll = New("ScrollingFrame", {Parent = picker, BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 42), Size = UDim2.new(1, 0, 1, -42),
        ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y})
    list(pScroll, 4)
    pickBuild = function()
        for _, c in ipairs(pScroll:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
        for i, k in ipairs(kbSorted(featureToggles)) do
            local r = New("Frame", {Parent = pScroll, Size = UDim2.new(1, -6, 0, 30), BorderSizePixel = 0, LayoutOrder = i})
            New("UICorner", {Parent = r, CornerRadius = UDim.new(0, 10)})
            paintBG(r, "input")
            list(r, 6, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center); pad(r, 4)
            local tg = toggle(r, kbd.shown[k] == true, function(v)
                kbd.shown[k] = v or nil
                kbSave(); kbRebuild()
            end)
            tg.Frame.LayoutOrder = 1
            label(r, kbTitle(k), 11, "text", true, {Size = UDim2.fromOffset(102, 22), LayoutOrder = 2})
            local kb2
            kb2 = button(r, kbd.keys[k] and kbd.keys[k].Name or "none", UDim2.fromOffset(70, 22), function()
                kb2.Text = "Press key..."
                S.binding = function(kc)
                    kbd.last = os.clock()
                    if kc == Enum.KeyCode.Escape then kbd.keys[k] = nil
                    elseif kc ~= Enum.KeyCode.Unknown then kbd.keys[k] = kc end
                    kb2.Text = kbd.keys[k] and kbd.keys[k].Name or "none"
                    kbSave(); kbRebuild()
                end
            end, false, {LayoutOrder = 3})
            kb2.TextSize = 10
        end
    end
    addB.MouseButton1Click:Connect(function()
        local pp = panel.Position
        picker.Position = UDim2.new(pp.X.Scale, pp.X.Offset + KBW + 10, pp.Y.Scale, pp.Y.Offset)
        picker.Visible = not picker.Visible
        if picker.Visible then pickBuild() end
    end)

    -- minimise / restore / close
    local function setMin(v)
        kbd.min = v
        rowsF.Visible = not v; addB.Visible = not v
        minBtn.Visible = not v; maxBtn.Visible = v
        if v then picker.Visible = false; kGlow.Visible = false end
    end
    minBtn.MouseButton1Click:Connect(function() setMin(true) end)
    maxBtn.MouseButton1Click:Connect(function() setMin(false) end)
    closeBtn.MouseButton1Click:Connect(function()
        if offs.keybinds then offs.keybinds() end
        toast("Keybinds panel closed", "good", 1.2)
    end)

    connect(UIS.InputBegan, function(i, gp)
        if gp or not kbd.on or i.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if S.binding or os.clock() - kbd.last < 0.2 then return end
        for k, kc in pairs(kbd.keys) do
            local tg = featureToggles[k]
            if kc == i.KeyCode and tg then tg.Set(not tg.Get()) end
        end
    end)

    featToggle(fkb, "keybinds", function()
        kbd.on = true
        setMin(false)
        panel.Visible = true; pGlow.Visible = true
        kbRebuild()
        local acc = 0
        loop("kbpaint", RunService.Heartbeat, function(dt)
            acc += dt
            if acc < 0.25 then return end
            acc = 0
            for _, fn in pairs(kbd.paints) do fn() end
        end)
        loop("kbfx", RunService.Heartbeat, function()
            local t = os.clock()
            local a = 0.5 + 0.5 * math.sin(t * 1.8)
            if S.anim then
                pStroke.Color = T.stroke:Lerp(Accent, 0.35 + 0.65 * a); pStroke.Transparency = 0.45 - 0.35 * a
                pGrad.Rotation = 60 + math.sin(t * 0.6) * 25
                shine.Position = UDim2.new(((t * 0.45) % 2.2) - 0.5, 0, 0.5, 0)
            end
            local function follow(g, f, show)
                g.Visible = show and f.Visible
                if g.Visible then
                    local p = f.Position
                    g.Position = UDim2.new(p.X.Scale, p.X.Offset + f.AbsoluteSize.X / 2, p.Y.Scale, p.Y.Offset + f.AbsoluteSize.Y / 2)
                    g.Size = UDim2.fromOffset(f.AbsoluteSize.X + 44, f.AbsoluteSize.Y + 44)
                    g.ImageTransparency = 0.72 - 0.3 * a
                end
            end
            follow(pGlow, panel, not S.low)
            if picker.Visible then
                if S.anim then kStroke.Color = T.stroke:Lerp(Accent, 0.35 + 0.65 * a); kStroke.Transparency = 0.45 - 0.35 * a end
                follow(kGlow, picker, not S.low)
            else
                kGlow.Visible = false
            end
        end)
    end, function()
        kbd.on = false
        unloop("kbpaint"); unloop("kbfx")
        panel.Visible = false; picker.Visible = false
        pGlow.Visible = false; kGlow.Visible = false
    end)

    -- Real Time Shaders: RTX-style look built from Future lighting + live post effects
    local frt = feature(tab, "Sun", "Real Time Shaders", "RTX-style glossy lighting, bloom, light shafts, auto-focus")
    local rt = {on = false, preset = "RTX Ultra", bloom = 45, rays = 40, gloss = 60, con = 14, sat = 24, exp = 0, dof = 30, haze = 25, soft = 45, surf = 0, tint = C3(255, 250, 244)}
    local PRESET_ORDER = {"RTX Ultra", "Cinematic", "Glossy Chrome", "Vivid HDR", "Neon Night", "Golden Hour", "Photoreal", "Noir"}
    local PRESETS = {
        ["RTX Ultra"]     = {bloom = 45, rays = 40, gloss = 60,  con = 14, sat = 24,  exp = 0,   dof = 30, haze = 25, soft = 45, surf = 0,  tint = C3(255, 250, 244)},
        ["Cinematic"]     = {bloom = 35, rays = 30, gloss = 35,  con = 28, sat = -8,  exp = -10, dof = 55, haze = 40, soft = 60, surf = 0,  tint = C3(255, 236, 214)},
        ["Glossy Chrome"] = {bloom = 60, rays = 25, gloss = 100, con = 22, sat = 18,  exp = 4,   dof = 15, haze = 15, soft = 30, surf = 18, tint = C3(238, 246, 255)},
        ["Vivid HDR"]     = {bloom = 50, rays = 45, gloss = 55,  con = 32, sat = 55,  exp = 6,   dof = 20, haze = 20, soft = 40, surf = 0,  tint = C3(255, 255, 255)},
        ["Neon Night"]    = {bloom = 85, rays = 20, gloss = 75,  con = 22, sat = 42,  exp = -18, dof = 35, haze = 30, soft = 35, surf = 10, tint = C3(222, 205, 255)},
        ["Golden Hour"]   = {bloom = 48, rays = 70, gloss = 50,  con = 18, sat = 30,  exp = 2,   dof = 25, haze = 45, soft = 55, surf = 0,  tint = C3(255, 212, 160)},
        ["Photoreal"]     = {bloom = 22, rays = 28, gloss = 45,  con = 10, sat = 8,   exp = -4,  dof = 40, haze = 30, soft = 65, surf = 0,  tint = C3(250, 252, 255)},
        ["Noir"]          = {bloom = 30, rays = 25, gloss = 65,  con = 40, sat = -100, exp = -8, dof = 45, haze = 25, soft = 50, surf = 8,  tint = C3(255, 255, 255)},
    }
    local fx, orig, adapt, focusD, frameN = {}, nil, 0, 120, 0
    local gl = {cache = {}, tok = 0}

    local function glossApply(v)
        gl.tok += 1
        local my = gl.tok
        task.spawn(function()
            local n = 0
            for _, d in ipairs(Workspace:GetDescendants()) do
                if gl.tok ~= my then return end
                if d:IsA("BasePart") and not d:IsA("Terrain") and d.Transparency < 0.9 then
                    local m = d:FindFirstAncestorOfClass("Model")
                    if not (m and m:FindFirstChildOfClass("Humanoid")) then
                        if gl.cache[d] == nil then gl.cache[d] = d.Reflectance end
                        d.Reflectance = (v == 0) and gl.cache[d] or math.max(gl.cache[d], v / 100 * 0.35)
                    end
                end
                n += 1
                if n % 400 == 0 then task.wait() end
            end
            if v == 0 and gl.tok == my then table.clear(gl.cache) end
        end)
    end

    local function rtApply()
        if not rt.on then return end
        pcall(function()
            local b = rt.bloom / 100
            fx.bloom.Intensity = b * 1.6; fx.bloom.Size = 20 + b * 36; fx.bloom.Threshold = 1.1 - b * 0.5
            fx.cc.Contrast = rt.con / 100; fx.cc.Saturation = rt.sat / 100; fx.cc.TintColor = rt.tint
            fx.dof.Enabled = rt.dof > 0
            fx.dof.NearIntensity = rt.dof / 100 * 0.35; fx.dof.FarIntensity = rt.dof / 100 * 0.4
            fx.dof.InFocusRadius = 14 + (100 - rt.dof) * 0.5
            local h = rt.haze / 100
            fx.at.Density = 0.1 + h * 0.3; fx.at.Offset = 0.25; fx.at.Haze = h * 1.6; fx.at.Glare = rt.rays / 100 * 0.8
            fx.at.Color = C3(199, 214, 235):Lerp(rt.tint, 0.35)
            Lighting.EnvironmentSpecularScale = rt.gloss / 100
            Lighting.EnvironmentDiffuseScale = 0.45 + 0.55 * rt.gloss / 100
            Lighting.ShadowSoftness = rt.soft / 100 * 0.6
        end)
    end

    local sl = {}
    local ddPreset
    local function applyPreset(name)
        local p = PRESETS[name]
        if not p then return end
        rt.preset = name
        for k, v in pairs(p) do rt[k] = v end
        for k, s in pairs(sl) do if rt[k] ~= nil then s.Set(rt[k]) end end
        rtApply()
        if rt.on then glossApply(rt.surf) end
        if ddPreset then ddPreset.Set(name) end
    end

    featToggle(frt, "rtshaders", function()
        rt.on = true
        orig = {Tech = nil, Exposure = Lighting.ExposureCompensation, Spec = Lighting.EnvironmentSpecularScale, Diff = Lighting.EnvironmentDiffuseScale,
            Soft = Lighting.ShadowSoftness, Shadows = Lighting.GlobalShadows}
        pcall(function() orig.Tech = gethiddenproperty(Lighting, "Technology") end)
        pcall(function() sethiddenproperty(Lighting, "Technology", Enum.Technology.Future) end)
        pcall(function() Lighting.GlobalShadows = true end)
        fx.bloom = Instance.new("BloomEffect"); fx.bloom.Name = "SiloRTXBloom"; fx.bloom.Parent = Lighting
        fx.rays = Instance.new("SunRaysEffect"); fx.rays.Name = "SiloRTXRays"; fx.rays.Spread = 0.65; fx.rays.Parent = Lighting
        fx.cc = Instance.new("ColorCorrectionEffect"); fx.cc.Name = "SiloRTXGrade"; fx.cc.Parent = Lighting
        fx.dof = Instance.new("DepthOfFieldEffect"); fx.dof.Name = "SiloRTXDof"; fx.dof.FocusDistance = focusD; fx.dof.Parent = Lighting
        local at = Lighting:FindFirstChildOfClass("Atmosphere")
        fx.atOwn = at == nil
        if at then
            fx.atOrig = {Density = at.Density, Offset = at.Offset, Haze = at.Haze, Glare = at.Glare, Color = at.Color}
        else
            at = Instance.new("Atmosphere"); at.Name = "SiloRTXAtmo"; at.Decay = C3(106, 112, 125); at.Parent = Lighting
        end
        fx.at = at
        adapt = rt.exp / 50
        rtApply()
        if rt.surf > 0 then glossApply(rt.surf) end
        local rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Exclude
        loop("rtx", RunService.RenderStepped, function(dt)
            local c = cam()
            if not c then return end
            frameN += 1
            local sd = Lighting:GetSunDirection()
            local facing = math.clamp(c.CFrame.LookVector:Dot(sd), -1, 1)
            local up = sd.Y > 0
            -- light shafts swell when you look toward the sun
            fx.rays.Intensity = (rt.rays / 100) * 0.4 * (up and (0.2 + 0.8 * math.max(0, facing)) or 0.1)
            -- eye adaptation: exposure eases down when facing a bright sun, then recovers
            local target = rt.exp / 50 - (up and 0.4 * math.max(0, facing) or 0)
            adapt += (target - adapt) * math.clamp(dt * 1.6, 0, 1)
            Lighting.ExposureCompensation = adapt
            -- bloom breathing
            fx.bloom.Intensity = (rt.bloom / 100) * 1.6 * (0.92 + 0.08 * math.sin(os.clock() * 0.8))
            -- auto focus on whatever is under the screen center
            if fx.dof.Enabled and frameN % 4 == 0 then
                rp.FilterDescendantsInstances = {LP.Character}
                local r = Workspace:Raycast(c.CFrame.Position, c.CFrame.LookVector * 400, rp)
                local d = r and (r.Position - c.CFrame.Position).Magnitude or 400
                focusD += (d - focusD) * 0.35
                fx.dof.FocusDistance = focusD
            end
        end)
        toast("Real Time Shaders: " .. rt.preset, "good", 1.6)
    end, function()
        rt.on = false
        unloop("rtx")
        glossApply(0)
        for k, v in pairs(fx) do
            if typeof(v) == "Instance" and k ~= "at" then pcall(function() v:Destroy() end) end
        end
        if fx.at then
            if fx.atOwn then pcall(function() fx.at:Destroy() end)
            elseif fx.atOrig then pcall(function() for k, v in pairs(fx.atOrig) do fx.at[k] = v end end) end
        end
        table.clear(fx)
        if orig then
            pcall(function()
                Lighting.ExposureCompensation = orig.Exposure
                Lighting.EnvironmentSpecularScale = orig.Spec
                Lighting.EnvironmentDiffuseScale = orig.Diff
                Lighting.ShadowSoftness = orig.Soft
                Lighting.GlobalShadows = orig.Shadows
            end)
            if orig.Tech then pcall(function() sethiddenproperty(Lighting, "Technology", orig.Tech) end) end
        end
    end)

    local function rtSlider(key, title, min, max)
        label(frt.Body(), title, 10, "sub", false, {Size = UDim2.new(1, -10, 0, 12)})
        sl[key] = slider(frt.Body(), min, max, rt[key], function(v) rt[key] = v; rtApply() end, UDim2.new(1, -10, 0, 6))
    end
    label(frt.Body(), "Preset", 10, "sub", false, {Size = UDim2.new(1, -10, 0, 12)})
    ddPreset = dropdown(frt.Body(), function() return PRESET_ORDER end, applyPreset, rt.preset, 220)
    rtSlider("bloom", "Bloom / Glow", 0, 100)
    rtSlider("rays", "Sun Rays (light shafts)", 0, 100)
    rtSlider("gloss", "Glossy Reflections", 0, 100)
    rtSlider("con", "Contrast", -30, 60)
    rtSlider("sat", "Saturation", -100, 100)
    rtSlider("exp", "Exposure", -100, 100)
    rtSlider("dof", "Depth of Field (auto-focus)", 0, 100)
    rtSlider("haze", "Atmosphere Haze", 0, 100)
    rtSlider("soft", "Soft Shadows", 0, 100)
    label(frt.Body(), "Surface Gloss (shiny parts)", 10, "sub", false, {Size = UDim2.new(1, -10, 0, 12)})
    sl.surf = slider(frt.Body(), 0, 100, rt.surf, function(v)
        rt.surf = v
        task.delay(0.35, function() if rt.on and rt.surf == v then glossApply(v) end end)
    end, UDim2.new(1, -10, 0, 6))

    ------------------------------------------------------------------
    -- Arcade: offline mini games to play while you wait for the round
    ------------------------------------------------------------------
    local fa = feature(tab, "Game", "Arcade", "9 offline games for when you're dead - Snake, Flappy, 2048, Runner...")
    do
        math.randomseed(math.floor(os.clock() * 1000) % 100000)
        local AFILE = "SILO_arcade.json"
        local arc = {open = false, min = false, hi = {}, conns = {}, hintTok = 0, ctlUsed = false}
        if isfile and readfile and isfile(AFILE) then
            pcall(function() local d = HttpService:JSONDecode(readfile(AFILE)); if type(d) == "table" then arc.hi = d end end)
        end
        local function saveHi() if writefile then pcall(function() writefile(AFILE, HttpService:JSONEncode(arc.hi)) end) end end

        local function box(parent, x, y, w, h, col, tr, r)
            local f = New("Frame", {Parent = parent, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = col, BackgroundTransparency = tr or 0, BorderSizePixel = 0})
            if r and r > 0 then New("UICorner", {Parent = f, CornerRadius = UDim.new(0, r)}) end
            return f
        end
        local function tbtn(parent, x, y, w, h, r, ts)
            local b = New("TextButton", {Parent = parent, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), AutoButtonColor = false, BorderSizePixel = 0,
                Text = "", TextSize = ts or 20, Font = Enum.Font.GothamBold, BackgroundColor3 = T.card, TextColor3 = T.text})
            New("UICorner", {Parent = b, CornerRadius = UDim.new(0, r or 10)})
            return b
        end

        ---------------------------------------------------------- window
        local AW = 296
        local win = New("Frame", {Name = "SiloArcade", Parent = gui, Position = UDim2.new(0.5, -AW / 2, 0.06, 0), Size = UDim2.fromOffset(AW, 0),
            AutomaticSize = Enum.AutomaticSize.Y, BorderSizePixel = 0, Visible = false, ZIndex = 18})
        local wGrad = New("UIGradient", {Parent = win, Rotation = 60})
        style(win, function()
            win.BackgroundColor3 = WHITE
            wGrad.Color = ColorSequence.new(T.card:Lerp(Accent, 0.07), T.panel:Lerp(T.bg, 0.5))
            win.BackgroundTransparency = 0.03
        end)
        local wStroke = styled(win, 22, 1.6)
        pad(win, 8); list(win, 6, nil, Enum.HorizontalAlignment.Center)

        local kh = New("Frame", {Parent = win, Size = UDim2.new(1, 0, 0, 32), BorderSizePixel = 0, ClipsDescendants = true, LayoutOrder = 0})
        New("UICorner", {Parent = kh, CornerRadius = UDim.new(0, 16)})
        style(kh, function() kh.BackgroundColor3 = Accent; kh.BackgroundTransparency = 0.78 end)
        local gameIcon = drawIcon(kh, "Game", 16, "accent", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 9, 0.5, 0)})
        local titleL = label(kh, "Arcade", 12, "text", true, {Position = UDim2.fromOffset(34, 0), Size = UDim2.new(1, -96, 1, 0), TextYAlignment = Enum.TextYAlignment.Center})
        draggable(kh, win)
        local doRestart, showMenu
        local backBtn = iconButton(kh, "Back", UDim2.fromOffset(22, 22), function() showMenu() end, false, 12, {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 5, 0.5, 0), Visible = false})
        local minBtn = iconButton(kh, "Minus", UDim2.fromOffset(22, 22), nil, false, 12, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -30, 0.5, 0)})
        local maxBtn = iconButton(kh, "Resize", UDim2.fromOffset(22, 22), nil, false, 11, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -30, 0.5, 0), Visible = false})
        local closeBtn = iconButton(kh, "Close", UDim2.fromOffset(22, 22), nil, false, 12, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -5, 0.5, 0)})

        local sRow = New("Frame", {Parent = win, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 24), LayoutOrder = 1})
        local scoreL = label(sRow, "Score  0", 12, "text", true, {Size = UDim2.fromOffset(92, 24), TextYAlignment = Enum.TextYAlignment.Center})
        local bestL = label(sRow, "Pick a game", 11, "sub", false, {Position = UDim2.fromOffset(94, 0), Size = UDim2.fromOffset(110, 24), TextYAlignment = Enum.TextYAlignment.Center})
        local restartBtn = button(sRow, "Restart", UDim2.fromOffset(72, 24), function() doRestart() end, true, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Visible = false})
        restartBtn.TextSize = 11

        local stage = New("Frame", {Parent = win, Size = UDim2.fromOffset(280, 280), BorderSizePixel = 0, ClipsDescendants = true, LayoutOrder = 2})
        New("UICorner", {Parent = stage, CornerRadius = UDim.new(0, 16)})
        style(stage, function() stage.BackgroundColor3 = T.bg:Lerp(Color3.new(0, 0, 0), T.bg.R > 0.7 and 0.05 or 0.3); stage.BackgroundTransparency = 0 end)
        local stStroke = New("UIStroke", {Parent = stage, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
        style(stStroke, function() stStroke.Color = T.stroke; stStroke.Transparency = 0.5 end)

        local menu = New("Frame", {Parent = stage, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1)})
        pad(menu, 4)
        New("UIGridLayout", {Parent = menu, CellSize = UDim2.fromOffset(129, 48), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder})

        local overlay = New("TextButton", {Parent = stage, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45,
            BorderSizePixel = 0, Text = "", AutoButtonColor = false, Visible = false, ZIndex = 10})
        local bigL = New("TextLabel", {Parent = overlay, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.45), Size = UDim2.new(1, -20, 0, 34),
            Font = Enum.Font.GothamBold, TextSize = 24, TextColor3 = WHITE, Text = "", ZIndex = 11})
        New("TextLabel", {Parent = overlay, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.58), Size = UDim2.new(1, -20, 0, 18),
            Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C3(220, 224, 235), Text = "Tap to play again", ZIndex = 11})
        local hintL = New("TextLabel", {Parent = stage, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 4), Size = UDim2.new(1, 0, 0, 16), Font = Enum.Font.GothamMedium,
            TextSize = 10, Text = "", ZIndex = 9})
        style(hintL, function() hintL.TextColor3 = T.sub end)

        local ctl = New("Frame", {Parent = win, BackgroundTransparency = 1, Size = UDim2.fromOffset(280, 64), LayoutOrder = 3, Visible = false})

        ---------------------------------------------------------- engine
        local function ctlClear()
            for _, c in ipairs(ctl:GetChildren()) do c:Destroy() end
            arc.ctlUsed = false; ctl.Visible = false
        end
        local function stopGame()
            arc.tickFn, arc.keyFn, arc.restart = nil, nil, nil
            for _, c in ipairs(arc.conns) do pcall(function() c:Disconnect() end) end
            arc.conns = {}
            if arc.play then arc.play:Destroy(); arc.play = nil end
            ctlClear()
            overlay.Visible = false; hintL.Text = ""; arc.name = nil
        end

        local GAMES = {}
        local G = {}
        local function refreshBest()
            local v = arc.name and arc.hi[arc.name]
            bestL.Text = "Best  " .. (v ~= nil and tostring(v) or "-")
        end
        function G.score(n) scoreL.Text = "Score  " .. tostring(n) end
        function G.hint(t)
            hintL.Text = t; arc.hintTok += 1
            local my = arc.hintTok
            task.delay(2.6, function() if arc.hintTok == my then hintL.Text = "" end end)
        end
        function G.over(t) bigL.Text = t; overlay.Visible = true end
        function G.finish(n)
            local g = GAMES[arc.name]
            if not g then return end
            local cur = arc.hi[arc.name]
            if cur == nil or (g.lower and n > 0 and n < cur) or (not g.lower and n > cur) then arc.hi[arc.name] = n; saveHi() end
            refreshBest()
        end
        function G.tick(fn) arc.tickFn = fn end
        function G.keys(fn) arc.keyFn = fn end
        function G.onRestart(fn) arc.restart = fn end
        function G.tap(fn)
            arc.play.InputBegan:Connect(function(i)
                if i.UserInputType == TOUCH or i.UserInputType == MB1 then fn(i.Position.X - arc.play.AbsolutePosition.X) end
            end)
        end
        function G.drag(fn)
            local down = false
            arc.play.InputBegan:Connect(function(i)
                if i.UserInputType == TOUCH or i.UserInputType == MB1 then down = true; fn(i.Position.X - arc.play.AbsolutePosition.X) end
            end)
            arc.play.InputChanged:Connect(function(i)
                if (i.UserInputType == TOUCH and down) or i.UserInputType == MMOVE then fn(i.Position.X - arc.play.AbsolutePosition.X) end
            end)
            arc.play.InputEnded:Connect(function(i) if i.UserInputType == TOUCH or i.UserInputType == MB1 then down = false end end)
        end
        function G.swipe(fn)
            local sx, sy
            arc.play.InputBegan:Connect(function(i)
                if i.UserInputType == TOUCH or i.UserInputType == MB1 then sx, sy = i.Position.X, i.Position.Y end
            end)
            arc.play.InputEnded:Connect(function(i)
                if sx and (i.UserInputType == TOUCH or i.UserInputType == MB1) then
                    local dx, dy = i.Position.X - sx, i.Position.Y - sy
                    sx = nil
                    if math.max(math.abs(dx), math.abs(dy)) < 22 then return end
                    if math.abs(dx) > math.abs(dy) then fn(dx > 0 and "right" or "left") else fn(dy > 0 and "down" or "up") end
                end
            end)
        end
        function G.dpad(fn)
            ctl.Visible = not arc.min; arc.ctlUsed = true
            local function mk(t, x, y, d) button(ctl, t, UDim2.fromOffset(44, 28), function() fn(d) end, false, {Position = UDim2.fromOffset(x, y)}).TextSize = 14 end
            mk("^", 118, 0, "up"); mk("<", 72, 32, "left"); mk("v", 118, 32, "down"); mk(">", 164, 32, "right")
        end
        function G.wide(text, fn)
            ctl.Visible = not arc.min; arc.ctlUsed = true
            local b = button(ctl, text, UDim2.fromOffset(280, 50), fn, true, {Position = UDim2.fromOffset(0, 8)})
            b.TextSize = 16
            return b
        end
        function G.btn(text, fn)
            ctl.Visible = not arc.min; arc.ctlUsed = true
            local b = button(ctl, text, UDim2.fromOffset(180, 34), fn, false, {Position = UDim2.fromOffset(50, 14)})
            b.TextSize = 12
            return b
        end

        ---------------------------------------------------------- games
        local DIRS = {up = {x = 0, y = -1}, down = {x = 0, y = 1}, left = {x = -1, y = 0}, right = {x = 1, y = 0}}

        GAMES["Snake"] = {desc = "swipe or arrows", run = function(play)
            local N, C = 14, 20
            local cells = {}
            for y = 1, N do
                cells[y] = {}
                for x = 1, N do cells[y][x] = box(play, (x - 1) * C, (y - 1) * C, C - 2, C - 2, T.card, 0.4, 5) end
            end
            local snake, dir, nd, food, acc, alive, score
            local function place()
                local occ, free = {}, {}
                for _, s in ipairs(snake) do occ[s.y * 100 + s.x] = true end
                for y = 1, N do for x = 1, N do if not occ[y * 100 + x] then free[#free + 1] = {x = x, y = y} end end end
                if #free == 0 then alive = false; G.finish(score); G.over("You win!") return end
                food = free[math.random(#free)]
            end
            local function draw()
                for y = 1, N do for x = 1, N do local c = cells[y][x]; c.BackgroundColor3 = T.card; c.BackgroundTransparency = 0.4 end end
                if food then local c = cells[food.y][food.x]; c.BackgroundColor3 = BAD; c.BackgroundTransparency = 0 end
                for i, s in ipairs(snake) do
                    local c = cells[s.y][s.x]
                    c.BackgroundColor3 = i == 1 and Accent:Lerp(WHITE, 0.4) or Accent; c.BackgroundTransparency = 0
                end
            end
            local function step()
                dir = nd
                local h = snake[1]
                local nx, ny = (h.x - 1 + dir.x) % N + 1, (h.y - 1 + dir.y) % N + 1
                local eat = food ~= nil and nx == food.x and ny == food.y
                local len = #snake
                for i = 1, eat and len or len - 1 do
                    local s = snake[i]
                    if s.x == nx and s.y == ny then alive = false; draw(); G.finish(score); G.over("Game over") return end
                end
                table.insert(snake, 1, {x = nx, y = ny})
                if eat then score += 1; G.score(score); place() else table.remove(snake) end
                draw()
            end
            local function turn(d)
                local m = DIRS[d]
                if not m or not alive then return end
                if m.x == -dir.x and m.y == -dir.y then return end
                nd = m
            end
            local function reset()
                snake = {{x = 7, y = 7}, {x = 6, y = 7}, {x = 5, y = 7}}
                dir = DIRS.right; nd = dir; score = 0; acc = 0; alive = true
                G.score(0); place(); draw()
            end
            G.onRestart(reset); G.dpad(turn); G.swipe(turn); G.keys(turn)
            G.tick(function(dt)
                if not alive then return end
                acc += dt
                local sp = math.max(0.07, 0.16 - score * 0.003)
                if acc >= sp then acc -= sp; step() end
            end)
            reset(); G.hint("Eat the red dots")
        end}

        GAMES["Flappy"] = {desc = "tap to flap", run = function(play)
            local GAP = 94
            local bird = box(play, 70, 130, 20, 20, C3(250, 204, 21), 0, 10)
            local pipes = {}
            for i = 1, 3 do pipes[i] = {top = box(play, 0, 0, 46, 10, GOOD, 0, 4), bot = box(play, 0, 0, 46, 10, GOOD, 0, 4), x = 0, gy = 0, passed = false} end
            local by, vy, state, score
            local function layout(p)
                p.top.Position = UDim2.fromOffset(p.x, p.gy - 280); p.top.Size = UDim2.fromOffset(46, 280)
                p.bot.Position = UDim2.fromOffset(p.x, p.gy + GAP); p.bot.Size = UDim2.fromOffset(46, 280)
            end
            local function reset()
                by, vy, state, score = 130, 0, "wait", 0
                for i, p in ipairs(pipes) do p.x = 320 + (i - 1) * 150; p.gy = math.random(40, 280 - 40 - GAP); p.passed = false; layout(p) end
                bird.Position = UDim2.fromOffset(70, by); bird.Rotation = 0
                G.score(0); G.hint("Tap to start")
            end
            local function die() state = "dead"; G.finish(score); G.over("Crashed - " .. score) end
            local function flap()
                if state == "wait" then state = "play" end
                if state == "play" then vy = -300 end
            end
            G.onRestart(reset); G.tap(flap); G.wide("FLAP", flap)
            G.keys(function(d) if d == "up" or d == "action" then flap() end end)
            G.tick(function(dt)
                if state == "dead" then return end
                if state == "wait" then
                    bird.Position = UDim2.fromOffset(70, 130 + math.sin(os.clock() * 4) * 6)
                    return
                end
                vy += 900 * dt; by += vy * dt
                for _, p in ipairs(pipes) do
                    p.x -= 110 * dt
                    if p.x < -50 then p.x += 450; p.gy = math.random(40, 280 - 40 - GAP); p.passed = false end
                    if not p.passed and p.x + 46 < 70 then p.passed = true; score += 1; G.score(score) end
                    if p.x < 88 and p.x + 46 > 72 and (by < p.gy or by + 20 > p.gy + GAP) then die() end
                    layout(p)
                end
                if by > 260 or by < -10 then die() end
                bird.Position = UDim2.fromOffset(70, by); bird.Rotation = math.clamp(vy * 0.1, -25, 70)
            end)
            reset()
        end}

        GAMES["2048"] = {desc = "swipe tiles", run = function(play)
            local g, tiles, score = {}, {}, 0
            for r = 1, 4 do
                g[r], tiles[r] = {}, {}
                for c = 1, 4 do
                    g[r][c] = 0
                    local t = New("TextLabel", {Parent = play, Position = UDim2.fromOffset(6 + (c - 1) * 68, 6 + (r - 1) * 68), Size = UDim2.fromOffset(62, 62), BorderSizePixel = 0,
                        Text = "", Font = Enum.Font.GothamBold, TextSize = 26, BackgroundColor3 = T.card})
                    New("UICorner", {Parent = t, CornerRadius = UDim.new(0, 12)})
                    tiles[r][c] = t
                end
            end
            local over = false
            local function draw()
                for r = 1, 4 do for c = 1, 4 do
                    local v, t = g[r][c], tiles[r][c]
                    if v == 0 then t.Text = ""; t.BackgroundColor3 = T.card; t.BackgroundTransparency = 0.4
                    else
                        local k = math.min(1, 0.15 + 0.85 * (math.log(v, 2) - 1) / 10)
                        t.Text = tostring(v); t.BackgroundTransparency = 0
                        t.BackgroundColor3 = T.card:Lerp(Accent, k)
                        t.TextColor3 = k < 0.4 and T.text or WHITE
                        t.TextSize = v >= 1024 and 18 or (v >= 128 and 22 or 26)
                    end
                end end
            end
            local function spawn()
                local free = {}
                for r = 1, 4 do for c = 1, 4 do if g[r][c] == 0 then free[#free + 1] = {r, c} end end end
                if #free == 0 then return end
                local p = free[math.random(#free)]
                g[p[1]][p[2]] = math.random() < 0.9 and 2 or 4
            end
            local function slide(line)
                local t, out, gain = {}, {}, 0
                for _, v in ipairs(line) do if v ~= 0 then t[#t + 1] = v end end
                local i = 1
                while i <= #t do
                    if t[i + 1] == t[i] then out[#out + 1] = t[i] * 2; gain += t[i] * 2; i += 2
                    else out[#out + 1] = t[i]; i += 1 end
                end
                while #out < 4 do out[#out + 1] = 0 end
                return out, gain
            end
            local function pos(d, k, j)
                if d == "left" then return k, j elseif d == "right" then return k, 5 - j elseif d == "up" then return j, k end
                return 5 - j, k
            end
            local function canMove()
                for r = 1, 4 do for c = 1, 4 do
                    if g[r][c] == 0 then return true end
                    if c < 4 and g[r][c] == g[r][c + 1] then return true end
                    if r < 4 and g[r][c] == g[r + 1][c] then return true end
                end end
                return false
            end
            local function move(d)
                if over or not DIRS[d] then return end
                local changed = false
                for k = 1, 4 do
                    local line = {}
                    for j = 1, 4 do local r, c = pos(d, k, j); line[j] = g[r][c] end
                    local out, gain = slide(line)
                    score += gain
                    for j = 1, 4 do
                        local r, c = pos(d, k, j)
                        if g[r][c] ~= out[j] then changed = true end
                        g[r][c] = out[j]
                    end
                end
                if changed then
                    spawn(); draw(); G.score(score)
                    if not canMove() then over = true; G.finish(score); G.over("No moves left") end
                end
            end
            local function reset()
                for r = 1, 4 do for c = 1, 4 do g[r][c] = 0 end end
                score = 0; over = false; spawn(); spawn(); draw(); G.score(0)
            end
            G.onRestart(reset); G.dpad(move); G.swipe(move); G.keys(move)
            reset(); G.hint("Merge tiles to reach 2048")
        end}

        GAMES["Runner"] = {desc = "tap to jump", run = function(play)
            local GY = 230
            box(play, 0, GY, 280, 2, T.sub, 0.3, 0)
            local pl = box(play, 40, GY - 26, 22, 26, Accent, 0, 5)
            local obs = {}
            for i = 1, 3 do obs[i] = {f = box(play, -100, GY - 30, 16, 30, BAD, 0, 3), x = -100, w = 16, h = 30} end
            local y, vy, alive, score, speed, spawnT
            local function reset()
                y, vy, alive, score, speed, spawnT = GY - 26, 0, true, 0, 150, 0.8
                for _, o in ipairs(obs) do o.x = -100; o.f.Position = UDim2.fromOffset(-100, GY - 30) end
                pl.Position = UDim2.fromOffset(40, y); G.score(0)
            end
            local function jump() if alive and y >= GY - 26 - 0.5 then vy = -430 end end
            G.onRestart(reset); G.tap(jump); G.wide("JUMP", jump)
            G.keys(function(d) if d == "up" or d == "action" then jump() end end)
            G.tick(function(dt)
                if not alive then return end
                score += dt * 10; G.score(math.floor(score)); speed = math.min(380, 150 + score * 0.6)
                vy += 1400 * dt; y += vy * dt
                if y >= GY - 26 then y = GY - 26; vy = 0 end
                pl.Position = UDim2.fromOffset(40, y)
                spawnT -= dt
                if spawnT <= 0 then
                    for _, o in ipairs(obs) do
                        if o.x < -50 then
                            o.w, o.h = math.random(12, 24), math.random(22, 42); o.x = 290
                            o.f.Size = UDim2.fromOffset(o.w, o.h)
                            spawnT = math.random(8, 14) / 10 * (200 / speed) + 0.35
                            break
                        end
                    end
                end
                for _, o in ipairs(obs) do
                    if o.x > -60 then
                        o.x -= speed * dt
                        o.f.Position = UDim2.fromOffset(o.x, GY - o.h)
                        if o.x < 58 and o.x + o.w > 44 and y + 26 > GY - o.h + 3 then
                            alive = false; G.finish(math.floor(score)); G.over("Crashed - " .. math.floor(score))
                        end
                    end
                end
            end)
            reset(); G.hint("Jump over the red blocks")
        end}

        GAMES["Breakout"] = {desc = "drag the paddle", run = function(play)
            local COLS, ROWS, BW, BH, PW = 6, 5, 42, 14, 64
            local bricks = {}
            local paddle = box(play, 108, 262, PW, 8, Accent, 0, 4)
            local ball = box(play, 136, 250, 8, 8, WHITE, 0, 4)
            local px, bx, by, vx, vy, state, score, lives, speed, left
            local function build()
                for _, b in ipairs(bricks) do b.f:Destroy() end
                bricks = {}
                for r = 1, ROWS do for c = 1, COLS do
                    local x, y = 4 + (c - 1) * (BW + 4), 34 + (r - 1) * (BH + 4)
                    bricks[#bricks + 1] = {f = box(play, x, y, BW, BH, Color3.fromHSV(((r - 1) / ROWS * 0.75 + 0.02) % 1, 0.65, 1), 0, 3), x = x, y = y, alive = true}
                end end
                left = #bricks
            end
            local function serve() state = "wait"; vx, vy = 0, 0; bx = px + PW / 2 - 4; by = 250 end
            local function reset()
                px, score, lives, speed = 108, 0, 3, 210
                build(); serve(); G.score(0); G.hint("Drag to move - tap to launch")
            end
            local function launch()
                if state == "wait" then
                    state = "play"
                    local a = math.rad(math.random(-25, 25))
                    vx, vy = math.sin(a) * speed, -math.cos(a) * speed
                end
            end
            G.onRestart(reset)
            G.drag(function(x) px = math.clamp(x - PW / 2, 0, 280 - PW) end)
            G.tap(launch)
            G.keys(function(d) if d == "action" or d == "up" then launch() end end)
            G.tick(function(dt)
                if state == "dead" then return end
                local mv = 0
                if UIS:IsKeyDown(Enum.KeyCode.Left) or UIS:IsKeyDown(Enum.KeyCode.A) then mv -= 1 end
                if UIS:IsKeyDown(Enum.KeyCode.Right) or UIS:IsKeyDown(Enum.KeyCode.D) then mv += 1 end
                px = math.clamp(px + mv * 300 * dt, 0, 280 - PW)
                if state == "wait" then
                    bx = px + PW / 2 - 4; by = 250
                else
                    for _ = 1, 2 do
                        local sdt = dt / 2
                        bx += vx * sdt; by += vy * sdt
                        if bx < 0 then bx = 0; vx = math.abs(vx) elseif bx > 272 then bx = 272; vx = -math.abs(vx) end
                        if by < 0 then by = 0; vy = math.abs(vy) end
                        if vy > 0 and by + 8 >= 262 and by + 8 <= 272 and bx + 8 >= px and bx <= px + PW then
                            local a = math.rad(math.clamp(((bx + 4) - (px + PW / 2)) / (PW / 2), -1, 1) * 60)
                            vx, vy = math.sin(a) * speed, -math.cos(a) * speed; by = 254
                        end
                        for _, b in ipairs(bricks) do
                            if b.alive and bx + 8 > b.x and bx < b.x + BW and by + 8 > b.y and by < b.y + BH then
                                b.alive = false; b.f.Visible = false; left -= 1; score += 10; G.score(score)
                                local ox = math.min(bx + 8 - b.x, b.x + BW - bx)
                                local oy = math.min(by + 8 - b.y, b.y + BH - by)
                                if ox < oy then vx = -vx else vy = -vy end
                                break
                            end
                        end
                        if left == 0 then speed = math.min(380, speed + 30); build(); serve(); G.hint("Level up!") break end
                        if by > 284 then
                            lives -= 1
                            if lives <= 0 then state = "dead"; G.finish(score); G.over("Game over - " .. score)
                            else serve(); G.hint("Lives left: " .. lives) end
                            break
                        end
                    end
                end
                paddle.Position = UDim2.fromOffset(px, 262)
                ball.Position = UDim2.fromOffset(bx, by)
            end)
            reset()
        end}

        GAMES["Tic-Tac-Toe"] = {desc = "you are X vs AI", run = function(play)
            local LINES = {{1, 2, 3}, {4, 5, 6}, {7, 8, 9}, {1, 4, 7}, {2, 5, 8}, {3, 6, 9}, {1, 5, 9}, {3, 5, 7}}
            local b, btns, wins, over = {}, {}, 0, false
            local function winner(bd)
                for _, l in ipairs(LINES) do
                    local a = bd[l[1]]
                    if a ~= "" and a == bd[l[2]] and a == bd[l[3]] then return a end
                end
                for i = 1, 9 do if bd[i] == "" then return nil end end
                return "draw"
            end
            local function minimax(bd, turn)
                local w = winner(bd)
                if w == "O" then return 1 elseif w == "X" then return -1 elseif w == "draw" then return 0 end
                local best = turn == "O" and -2 or 2
                for i = 1, 9 do
                    if bd[i] == "" then
                        bd[i] = turn
                        local v = minimax(bd, turn == "O" and "X" or "O")
                        bd[i] = ""
                        if turn == "O" then best = math.max(best, v) else best = math.min(best, v) end
                    end
                end
                return best
            end
            local function refresh()
                for i = 1, 9 do btns[i].Text = b[i]; btns[i].TextColor3 = b[i] == "X" and Accent or BAD end
            end
            local function check()
                local w = winner(b)
                if not w then return false end
                over = true
                if w == "X" then wins += 1; G.score(wins); G.finish(wins); G.over("You win!")
                elseif w == "O" then G.over("AI wins") else G.over("Draw") end
                return true
            end
            local function aiMove()
                local empt = {}
                for i = 1, 9 do if b[i] == "" then empt[#empt + 1] = i end end
                if #empt == 0 then return end
                local pick
                if math.random() < 0.2 then pick = empt[math.random(#empt)]
                else
                    local best, bestv = {}, -2
                    for _, i in ipairs(empt) do
                        b[i] = "O"
                        local v = minimax(b, "X")
                        b[i] = ""
                        if v > bestv then bestv = v; best = {i} elseif v == bestv then best[#best + 1] = i end
                    end
                    pick = best[math.random(#best)]
                end
                b[pick] = "O"
            end
            for i = 1, 9 do
                local r, c = math.floor((i - 1) / 3), (i - 1) % 3
                local bt = tbtn(play, 3 + c * 93, 3 + r * 93, 88, 88, 16, 44)
                bt.BackgroundTransparency = 0.2
                btns[i] = bt
                b[i] = ""
                bt.MouseButton1Click:Connect(function()
                    if over or b[i] ~= "" then return end
                    b[i] = "X"; refresh()
                    if check() then return end
                    aiMove(); refresh(); check()
                end)
            end
            local function reset() for i = 1, 9 do b[i] = "" end over = false; refresh(); G.hint("Your move") end
            G.onRestart(reset); G.score(0); reset()
        end}

        GAMES["Minesweeper"] = {desc = "8x8, 10 mines", run = function(play)
            local N, M, CS = 8, 10, 34
            local cells, mines, nums, shown, flagged = {}, {}, {}, {}, {}
            local started, alive, flagMode, count = false, true, false, 0
            local NUMC = {C3(80, 140, 255), C3(70, 200, 120), C3(235, 80, 90), C3(160, 100, 255), C3(255, 150, 60), C3(60, 210, 210), WHITE, C3(160, 168, 190)}
            local function nbrs(x, y, fn)
                for dy = -1, 1 do for dx = -1, 1 do
                    local nx, ny = x + dx, y + dy
                    if (dx ~= 0 or dy ~= 0) and nx >= 1 and nx <= N and ny >= 1 and ny <= N then fn(nx, ny) end
                end end
            end
            local function paint(x, y)
                local b = cells[x][y]
                if shown[x][y] then
                    b.BackgroundTransparency = 0
                    if mines[x][y] then b.BackgroundColor3 = BAD; b.Text = "*"; b.TextColor3 = WHITE
                    else
                        b.BackgroundColor3 = T.bg:Lerp(T.card, 0.5)
                        if nums[x][y] > 0 then b.Text = tostring(nums[x][y]); b.TextColor3 = NUMC[nums[x][y]] else b.Text = "" end
                    end
                else
                    b.BackgroundColor3 = T.card; b.BackgroundTransparency = 0.15
                    b.Text = flagged[x][y] and "F" or ""; b.TextColor3 = Accent
                end
            end
            local function reveal(x, y)
                local stack = {{x, y}}
                while #stack > 0 do
                    local p = table.remove(stack)
                    local cx, cy = p[1], p[2]
                    if not shown[cx][cy] and not flagged[cx][cy] then
                        shown[cx][cy] = true; count += 1; paint(cx, cy)
                        if nums[cx][cy] == 0 then
                            nbrs(cx, cy, function(nx, ny) if not shown[nx][ny] then stack[#stack + 1] = {nx, ny} end end)
                        end
                    end
                end
            end
            local function placeMines(sx, sy)
                local n = 0
                while n < M do
                    local x, y = math.random(N), math.random(N)
                    if not mines[x][y] and not (math.abs(x - sx) <= 1 and math.abs(y - sy) <= 1) then mines[x][y] = true; n += 1 end
                end
                for x = 1, N do for y = 1, N do
                    local k = 0
                    nbrs(x, y, function(nx, ny) if mines[nx][ny] then k += 1 end end)
                    nums[x][y] = k
                end end
            end
            local function click(x, y)
                if not alive or shown[x][y] then return end
                if flagMode then flagged[x][y] = not flagged[x][y]; paint(x, y) return end
                if flagged[x][y] then return end
                if not started then placeMines(x, y); started = true end
                if mines[x][y] then
                    alive = false
                    for ax = 1, N do for ay = 1, N do if mines[ax][ay] then shown[ax][ay] = true; paint(ax, ay) end end end
                    G.finish(count); G.over("Boom!") return
                end
                reveal(x, y); G.score(count)
                if count >= N * N - M then alive = false; G.finish(count); G.over("You win!") end
            end
            for x = 1, N do
                cells[x] = {}
                for y = 1, N do
                    local b = tbtn(play, 4 + (x - 1) * CS, 4 + (y - 1) * CS, CS - 2, CS - 2, 6, 16)
                    cells[x][y] = b
                    b.MouseButton1Click:Connect(function() click(x, y) end)
                end
            end
            local modeBtn
            local function reset()
                started, alive, flagMode, count = false, true, false, 0
                for x = 1, N do
                    mines[x], nums[x], shown[x], flagged[x] = {}, {}, {}, {}
                    for y = 1, N do mines[x][y] = false; nums[x][y] = 0; shown[x][y] = false; flagged[x][y] = false; paint(x, y) end
                end
                G.score(0)
                if modeBtn then modeBtn.Text = "Mode: Dig (tap to switch)" end
            end
            modeBtn = G.btn("Mode: Dig (tap to switch)", function()
                flagMode = not flagMode
                modeBtn.Text = flagMode and "Mode: Flag (tap to switch)" or "Mode: Dig (tap to switch)"
            end)
            modeBtn.Size = UDim2.fromOffset(220, 34); modeBtn.Position = UDim2.fromOffset(30, 14)
            G.onRestart(reset); reset(); G.hint("Clear the field without hitting a mine")
        end}

        GAMES["Memory"] = {desc = "fewest moves wins", lower = true, run = function(play)
            local SYM = {"A", "B", "C", "D", "E", "F", "G", "H"}
            local cards, first, lock, moves, matched, tok = {}, nil, false, 0, 0, 0
            local function show(i)
                local c = cards[i]
                if c.up or c.done then
                    c.b.Text = SYM[c.v]; c.b.BackgroundColor3 = Color3.fromHSV((c.v - 1) / 8, 0.6, 1); c.b.TextColor3 = WHITE; c.b.BackgroundTransparency = 0
                else
                    c.b.Text = ""; c.b.BackgroundColor3 = T.card; c.b.BackgroundTransparency = 0.15
                end
            end
            local function flip(i)
                local c = cards[i]
                if lock or c.up or c.done then return end
                c.up = true; show(i)
                if not first then first = i return end
                moves += 1; G.score(moves)
                local a = cards[first]
                if a.v == c.v then
                    a.done = true; c.done = true; matched += 1; first = nil
                    if matched == 8 then G.finish(moves); G.over("Cleared in " .. moves .. " moves") end
                else
                    lock = true
                    local my, f = tok, first
                    task.delay(0.7, function()
                        if tok ~= my then return end
                        cards[f].up = false; c.up = false; show(f); show(i); first = nil; lock = false
                    end)
                end
            end
            for i = 1, 16 do
                local r, c = math.floor((i - 1) / 4), (i - 1) % 4
                local b = tbtn(play, 6 + c * 68, 6 + r * 68, 62, 62, 12, 28)
                cards[i] = {b = b, v = 1, up = false, done = false}
                b.MouseButton1Click:Connect(function() flip(i) end)
            end
            local function reset()
                tok += 1; first = nil; lock = false; moves = 0; matched = 0
                local deck = {}
                for v = 1, 8 do deck[#deck + 1] = v; deck[#deck + 1] = v end
                for i = #deck, 2, -1 do local j = math.random(i); deck[i], deck[j] = deck[j], deck[i] end
                for i = 1, 16 do cards[i].v = deck[i]; cards[i].up = false; cards[i].done = false; show(i) end
                G.score(0)
            end
            G.onRestart(reset); reset(); G.hint("Find all 8 pairs")
        end}

        GAMES["Simon"] = {desc = "repeat the pattern", run = function(play)
            local COLS = {C3(235, 80, 90), C3(70, 200, 120), C3(80, 140, 255), C3(250, 204, 21)}
            local pads, seq, pos, listening, tok = {}, {}, 0, false, 0
            local function flash(i, t)
                pads[i].BackgroundTransparency = 0
                task.wait(t or 0.35)
                pads[i].BackgroundTransparency = 0.6
            end
            local nextRound
            local function playSeq()
                listening = false
                local my = tok
                task.spawn(function()
                    task.wait(0.6)
                    for _, i in ipairs(seq) do
                        if tok ~= my then return end
                        flash(i, math.max(0.15, 0.4 - #seq * 0.015)); task.wait(0.15)
                    end
                    if tok == my then pos = 0; listening = true; G.hint("Your turn") end
                end)
            end
            nextRound = function() seq[#seq + 1] = math.random(4); G.score(#seq - 1); playSeq() end
            local function press(i)
                if not listening then return end
                task.spawn(flash, i, 0.18)
                pos += 1
                if seq[pos] ~= i then listening = false; G.finish(#seq - 1); G.over("Wrong! Score " .. (#seq - 1)) return end
                if pos == #seq then
                    listening = false; G.score(#seq)
                    local my = tok
                    task.delay(0.6, function() if tok == my then nextRound() end end)
                end
            end
            for i = 1, 4 do
                local r, c = math.floor((i - 1) / 2), (i - 1) % 2
                local b = tbtn(play, 6 + c * 138, 6 + r * 138, 130, 130, 22)
                b.BackgroundColor3 = COLS[i]; b.BackgroundTransparency = 0.6
                pads[i] = b
                b.MouseButton1Click:Connect(function() press(i) end)
            end
            local function reset() tok += 1; seq = {}; pos = 0; G.score(0); G.hint("Watch the pattern..."); nextRound() end
            G.onRestart(reset); reset()
        end}

        ---------------------------------------------------------- menu + flow
        local ORDER = {"Snake", "Flappy", "2048", "Runner", "Breakout", "Tic-Tac-Toe", "Minesweeper", "Memory", "Simon"}
        local menuBest = {}
        local function refreshMenu()
            for name, l in pairs(menuBest) do
                local v = arc.hi[name]
                l.Text = v ~= nil and ("Best " .. v) or ""
            end
        end
        showMenu = function()
            stopGame()
            menu.Visible = true; titleL.Text = "Arcade"
            backBtn.Visible = false; gameIcon.Visible = true; restartBtn.Visible = false
            scoreL.Text = "Score  0"; bestL.Text = "Pick a game"
            refreshMenu()
        end
        local function startGame(name)
            stopGame()
            arc.name = name
            menu.Visible = false; titleL.Text = name
            backBtn.Visible = true; gameIcon.Visible = false; restartBtn.Visible = true
            arc.play = New("Frame", {Parent = stage, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true})
            G.score(0); refreshBest()
            local ok, err = pcall(GAMES[name].run, arc.play)
            if not ok then
                toast("Game error: " .. tostring(err):sub(1, 70), "bad", 3)
                showMenu()
            end
        end
        doRestart = function()
            overlay.Visible = false
            if arc.restart then arc.restart() end
        end
        overlay.MouseButton1Click:Connect(doRestart)

        for i, name in ipairs(ORDER) do
            local b = New("TextButton", {Parent = menu, BorderSizePixel = 0, AutoButtonColor = false, Text = "", LayoutOrder = i})
            New("UICorner", {Parent = b, CornerRadius = UDim.new(0, 12)})
            local bs = New("UIStroke", {Parent = b, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
            local nl = label(b, name, 13, "text", true, {Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -16, 0, 16)})
            label(b, GAMES[name].desc, 9, "sub", false, {Position = UDim2.fromOffset(10, 22), Size = UDim2.new(1, -16, 0, 12)})
            menuBest[name] = label(b, "", 9, "accent", true, {Position = UDim2.fromOffset(10, 33), Size = UDim2.new(1, -16, 0, 11)})
            local hover = false
            local function paintM()
                b.BackgroundColor3 = hover and Accent or T.card
                b.BackgroundTransparency = hover and 0.82 or 0.1
                bs.Color = hover and Accent or T.stroke; bs.Transparency = hover and 0.1 or 0.5
            end
            style(b, paintM)
            b.MouseEnter:Connect(function() hover = true; paintM() end)
            b.MouseLeave:Connect(function() hover = false; paintM() end)
            b.MouseButton1Click:Connect(function() startGame(name) end)
        end

        -- keyboard
        connect(UIS.InputBegan, function(i, gp)
            if gp or not arc.open or arc.min or not arc.keyFn or i.UserInputType ~= Enum.UserInputType.Keyboard then return end
            local K = Enum.KeyCode
            local map = {[K.Up] = "up", [K.W] = "up", [K.Down] = "down", [K.S] = "down", [K.Left] = "left", [K.A] = "left", [K.Right] = "right", [K.D] = "right", [K.Space] = "action"}
            local d = map[i.KeyCode]
            if d then arc.keyFn(d) end
        end)

        -- minimise / close
        local function setMin(v)
            arc.min = v
            sRow.Visible = not v; stage.Visible = not v; ctl.Visible = (not v) and arc.ctlUsed
            minBtn.Visible = not v; maxBtn.Visible = v
        end
        minBtn.MouseButton1Click:Connect(function() setMin(true) end)
        maxBtn.MouseButton1Click:Connect(function() setMin(false) end)
        closeBtn.MouseButton1Click:Connect(function() if offs.arcade then offs.arcade() end end)

        featToggle(fa, "arcade", function()
            arc.open = true; setMin(false); win.Visible = true
            showMenu()
            loop("arcade", RunService.Heartbeat, function(dt)
                if S.anim then
                    local a = 0.5 + 0.5 * math.sin(os.clock() * 1.8)
                    wStroke.Color = T.stroke:Lerp(Accent, 0.35 + 0.65 * a); wStroke.Transparency = 0.45 - 0.35 * a
                end
                if arc.tickFn and not arc.min then
                    local ok, e = pcall(arc.tickFn, math.min(dt, 0.05))
                    if not ok then arc.tickFn = nil; toast("Game error: " .. tostring(e):sub(1, 70), "bad", 3) end
                end
            end)
        end, function()
            arc.open = false
            unloop("arcade"); stopGame(); win.Visible = false
        end)
    end

    -- 33. Anti-AFK
    local f33 = feature(tab, "AFK", "Anti-AFK", "Prevents the idle kick (virtual input)")
    featToggle(f33, "antiafk", function()
        loops.antiafk = LP.Idled:Connect(function()
            pcall(function()
                local VU = game:GetService("VirtualUser")
                VU:CaptureController()
                VU:ClickButton2(Vector2.new())
            end)
        end)
    end, function() unloop("antiafk") end)

    -- 34. Auto-Clicker
    local f34 = feature(tab, "AutoClick", "Auto-Clicker", "Clicks at your cursor, 1 - 30 per second")
    local ac = {on = false, cps = 10}
    stepper(f34.Right, 10, 1, 30, 1, function(v) ac.cps = v end)
    featToggle(f34, "autoclick", function()
        ac.on = true
        task.spawn(function()
            while ac.on do
                pcall(function()
                    if mouse1click then
                        mouse1click()
                    else
                        local VIM = game:GetService("VirtualInputManager")
                        local pos = UIS:GetMouseLocation()
                        VIM:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 0)
                        VIM:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 0)
                    end
                end)
                task.wait(1 / ac.cps)
            end
        end)
    end, function() ac.on = false end)

    -- 35. Click Delete (local only)
    local f35 = feature(tab, "Trash", "Click Delete", "Click a part to remove it locally (Undo restores)")
    local deleted = {}
    button(f35.Right, "Undo", UDim2.fromOffset(52, 26), function()
        local last = table.remove(deleted)
        if last and last.part then last.part.Parent = last.parent toast("Restored", "good", 1.2) end
    end)
    featToggle(f35, "clickdelete", function()
        loops.clickdelete = UIS.InputBegan:Connect(function(i, gp)
            if gp then return end
            if i.UserInputType == MB1 or i.UserInputType == TOUCH then
                if not (UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS.TouchEnabled) then return end
                local c = cam()
                if not c then return end
                local ray = c:ViewportPointToRay(i.Position.X, i.Position.Y)
                local params = RaycastParams.new()
                if LP.Character then params.FilterDescendantsInstances = {LP.Character} end
                local res = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
                if res and res.Instance and res.Instance:IsA("BasePart") and not res.Instance:IsA("Terrain") then
                    table.insert(deleted, {part = res.Instance, parent = res.Instance.Parent})
                    res.Instance.Parent = nil
                end
            end
        end)
    end, function() unloop("clickdelete") end)

    -- 36. Time of Day
    local f36 = feature(tab, "Sun", "Time of Day", "Set the clock time, optionally lock it")
    local tod = {v = math.floor(Lighting.ClockTime)}
    slider(f36.Body(), 0, 24, tod.v, function(v) tod.v = v; Lighting.ClockTime = v end, UDim2.new(1, -10, 0, 6))
    featToggle(f36, "timelock", function()
        loop("timelock", RunService.RenderStepped, function() if Lighting.ClockTime ~= tod.v then Lighting.ClockTime = tod.v end end)
    end, function() unloop("timelock") end)

    -- 37. Coordinates HUD
    local f37 = feature(tab, "Map", "Coordinates HUD", "Live X / Y / Z readout, tap Copy to grab it")
    local hud
    button(f37.Right, "Copy", UDim2.fromOffset(52, 26), function()
        local r = hrp()
        if r then clip(string.format("%.1f, %.1f, %.1f", r.Position.X, r.Position.Y, r.Position.Z)) end
    end)
    featToggle(f37, "coords", function()
        if not hud then
            hud = New("TextLabel", {Parent = gui, BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.3, AnchorPoint = Vector2.new(0.5, 1),
                Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.fromOffset(220, 24), TextSize = 12, Font = Enum.Font.GothamBold, TextColor3 = WHITE, BorderSizePixel = 0, ZIndex = 30})
            New("UICorner", {Parent = hud, CornerRadius = UDim.new(0, 8)})
        end
        hud.Visible = true
        loop("coords", RunService.RenderStepped, function()
            local r = hrp()
            if r then local q = r.Position; hud.Text = string.format("X %.1f   Y %.1f   Z %.1f", q.X, q.Y, q.Z) end
        end)
    end, function() unloop("coords"); if hud then hud.Visible = false end end)

    -- 38. Server Info
    local f38 = feature(tab, "Info", "Server Info", "Place, players and job id")
    local info = label(f38.Body(), "", 11, "sub", false, {Size = UDim2.new(1, -4, 0, 30), TextWrapped = true, TextTruncate = Enum.TextTruncate.None})
    local function refreshInfo()
        info.Text = string.format("PlaceId %d   |   Players %d/%d   |   Job %s", game.PlaceId, #Players:GetPlayers(), Players.MaxPlayers, string.sub(game.JobId, 1, 8))
    end
    refreshInfo()
    button(f38.Right, "JobId", UDim2.fromOffset(52, 26), function() refreshInfo(); clip(game.JobId) end)
    button(f38.Right, "PlaceId", UDim2.fromOffset(60, 26), function() refreshInfo(); clip(tostring(game.PlaceId)) end)

    -- 39. Freeze Character
    local f39 = feature(tab, "Snow", "Freeze Character", "Anchors your root part in place")
    featToggle(f39, "freeze", function() local r = hrp() if r then r.Anchored = true end end,
        function() local r = hrp() if r then r.Anchored = false end end)

    -- 40. Mute Game Audio
    local f40 = feature(tab, "Mute", "Mute Game Audio", "Silences all Sound objects (restored when off)")
    local muted = {}
    featToggle(f40, "mute", function()
        local function mute(d)
            if d:IsA("Sound") then
                if muted[d] == nil then muted[d] = d.Volume end
                d.Volume = 0
            end
        end
        for _, d in ipairs(game:GetDescendants()) do mute(d) end
        loops.mute = game.DescendantAdded:Connect(mute)
    end, function()
        unloop("mute")
        for snd, v in pairs(muted) do if snd.Parent then snd.Volume = v end end
        table.clear(muted)
    end)

    -- NEW: Quick Notes
    local fnote = feature(tab, "Notes", "Quick Notes", "Scratchpad, saved to SILO_notes.txt")
    local nb = New("TextBox", {Parent = fnote.Body(), Size = UDim2.new(1, -10, 0, 70), Text = "", TextSize = 12, MultiLine = true, TextWrapped = true, ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, BorderSizePixel = 0, PlaceholderText = "Type notes here..."})
    corner(nb, "s"); paintBG(nb, "input")
    New("UIPadding", {Parent = nb, PaddingLeft = UDim.new(0, 6), PaddingTop = UDim.new(0, 5), PaddingRight = UDim.new(0, 6)})
    style(nb, function() nb.TextColor3 = T.text; nb.PlaceholderColor3 = T.sub; nb.Font = fontR() end)
    if isfile and readfile and isfile("SILO_notes.txt") then pcall(function() nb.Text = readfile("SILO_notes.txt") end) end
    button(fnote.Right, "Save", UDim2.fromOffset(52, 26), function()
        if writefile then pcall(writefile, "SILO_notes.txt", nb.Text) toast("Notes saved", "good", 1.2) else toast("File saving not supported", "bad") end
    end, true)
    button(fnote.Right, "Copy", UDim2.fromOffset(52, 26), function() clip(nb.Text) end)

    -- NEW: Mini Executor
    local fex = feature(tab, "Code", "Mini Executor", "Run a Lua snippet in this session")
    local eb = New("TextBox", {Parent = fex.Body(), Size = UDim2.new(1, -10, 0, 70), Text = "", TextSize = 12, MultiLine = true, TextWrapped = true, ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, BorderSizePixel = 0, PlaceholderText = "print('hello')"})
    corner(eb, "s"); paintBG(eb, "input")
    New("UIPadding", {Parent = eb, PaddingLeft = UDim.new(0, 6), PaddingTop = UDim.new(0, 5), PaddingRight = UDim.new(0, 6)})
    style(eb, function() eb.TextColor3 = T.text; eb.PlaceholderColor3 = T.sub; eb.Font = Enum.Font.Code end)
    button(fex.Right, "Run", UDim2.fromOffset(52, 26), function()
        if eb.Text == "" then toast("Nothing to run", "bad") return end
        if not loadstring then toast("loadstring is not supported by your executor", "bad") return end
        local fn, err = loadstring(eb.Text)
        if not fn then toast("Compile error: " .. toastErr(err), "bad") return end
        local ok, e = pcall(fn)
        if ok then toast("Executed", "good", 1.5) else toast("Runtime error: " .. toastErr(e), "bad") end
    end, true)
    button(fex.Right, "Clear", UDim2.fromOffset(52, 26), function() eb.Text = "" end)
end, "tools & helpers")

-- Sidebar footer: active count + All Off
do
    local foot = New("Frame", {Parent = sidebar, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 50), LayoutOrder = 100})
    list(foot, 4)
    local al = label(foot, "0 active", 10, "sub", true, {Size = UDim2.new(1, 0, 0, 14), TextXAlignment = Enum.TextXAlignment.Center})
    textIconButton(foot, "Close", "All Off", UDim2.new(1, 0, 0, 28), function()
        for _, f in pairs(offs) do pcall(f) end
        toast("All features off", "good", 1.5)
    end, false)
    updateActive = function()
        local n = 0
        for _, t in pairs(featureToggles) do if t.Get() then n += 1 end end
        al.Text = n .. " active"
    end
    updateActive()
end

selectHub("Movement")

------------------------------------------------------------------------
-- TAB: ANTI (protection features). Client-side: server-enforced effects can only be hidden or corrected locally.
------------------------------------------------------------------------
addHubTab("ANTI", "Verified", function(tab)
    local ord = 0
    local lastT = {}
    local function due(k, secs)
        if os.clock() - (lastT[k] or 0) < secs then return false end
        lastT[k] = os.clock()
        return true
    end
    local function head(text)
        ord += 1
        label(tab, string.upper(text), 11, "sub", true, {Size = UDim2.new(1, 0, 0, 20), LayoutOrder = ord})
    end
    local function anti(key, icon, title, desc, onFn, offFn)
        local f = feature(tab, icon, title, desc)
        ord += 1
        f.Frame.LayoutOrder = ord
        featToggle(f, key, onFn, offFn)
        return f
    end
    local DEBUFFS = {"poison", "debuff", "burn", "stun", "slow", "freeze", "blind", "curse", "bleed", "weak"}
    local function isDebuff(name)
        name = string.lower(name)
        for _, w in ipairs(DEBUFFS) do
            if string.find(name, w, 1, true) then return true end
        end
        return false
    end
    local prevKB, prevPush, safeCF, safeHP, fallingSeen = nil, nil, nil, nil, false
    local pushHit, touchRoot, touchConn = nil, nil, nil
    local COLL = "SILO_Players"
    local collT = 0
    local function setGroupFor(char, group)
        if not char then return end
        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("BasePart") then pcall(function() d.CollisionGroup = group end) end
        end
    end
    local function collApply()
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr.Character then setGroupFor(plr.Character, COLL) end
        end
    end
    local function ensureHook()
        local S = ENV.SILO_ANTI
        if S then return S end
        S = {kick = false, log = false, hooked = false}
        ENV.SILO_ANTI = S
        if hookmetamethod and getnamecallmethod and newcclosure then
            local old
            old = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
                local m = getnamecallmethod()
                if not (checkcaller and checkcaller()) then
                    if S.kick and m == "Kick" and self == LP then return nil end
                    if S.log and (m == "FireServer" or m == "InvokeServer") and typeof(self) == "Instance"
                        and (self:IsA("RemoteEvent") or self:IsA("RemoteFunction")) then
                        local n = string.lower(self.Name)
                        if string.find(n, "log", 1, true) or string.find(n, "analytic", 1, true)
                            or string.find(n, "telemetry", 1, true) or string.find(n, "report", 1, true) then
                            return nil
                        end
                    end
                end
                return old(self, ...)
            end))
            S.hooked = true
        end
        return S
    end

    --------------------------------------------------------------------
    head("Movement & Physics")
    local afkConn
    anti("anti_afk", "Eye", "Anti-AFK / Anti-Idle", "Stops the Roblox idle disconnect", function()
        local vu = game:GetService("VirtualUser")
        afkConn = LP.Idled:Connect(function()
            pcall(function() vu:CaptureController(); vu:ClickButton2(Vector2.zero) end)
        end)
    end, function()
        if afkConn then afkConn:Disconnect(); afkConn = nil end
    end)

    anti("anti_void", "Feather", "Anti-Void", "Returns you to the last solid ground if you fall off the map", function()
        loop("anti_void", RunService.Heartbeat, function()
            local r, h = hrp(), hum()
            if not r or not h then return end
            if h.FloorMaterial ~= Enum.Material.Air then safeCF = r.CFrame end
            local lowY = (Workspace.FallenPartsDestroyHeight or -500) + 80
            if safeCF and (r.Position.Y < lowY or (safeCF.Position.Y - r.Position.Y) > 150) then
                r.CFrame = safeCF + Vector3.new(0, 4, 0)
                r.AssemblyLinearVelocity = Vector3.zero
            end
        end)
    end, function() unloop("anti_void") end)

    anti("anti_ragdoll", "Feather", "Anti-Ragdoll", "Stops the ragdoll and fall-down states", function()
        loop("anti_ragdoll", RunService.Heartbeat, function()
            local h = hum()
            if not h then return end
            h:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
            h:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
            h.PlatformStand = false
            local st = h:GetState()
            if st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.FallingDown then
                h:ChangeState(Enum.HumanoidStateType.GettingUp)
            end
        end)
    end, function()
        unloop("anti_ragdoll")
        local h = hum()
        if h then
            h:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
            h:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
        end
    end)

    anti("anti_knockback", "Gravity", "Anti-Knockback / Anti-Velocity", "Cancels sudden sideways shoves", function()
        loop("anti_kb", RunService.Heartbeat, function()
            local r = hrp()
            if not r then return end
            local v = r.AssemblyLinearVelocity
            local prev = prevKB or v
            local dh = Vector3.new(v.X - prev.X, 0, v.Z - prev.Z)
            if dh.Magnitude > 120 then r.AssemblyLinearVelocity = Vector3.new(prev.X, v.Y, prev.Z) end
            prevKB = r.AssemblyLinearVelocity
        end)
    end, function() unloop("anti_kb"); prevKB = nil end)

    do
        local afParts = setmetatable({}, {__mode = "k"}) -- parts whose collision we switched off (restored when turned off)
        local afPrevV, afPrevW = nil, nil
        local function afStep(skipSpikes)
            -- 1) other players' bodies stop colliding with yours, so their pushes can't reach you
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP and p.Character then
                    for _, part in ipairs(p.Character:GetDescendants()) do
                        if part:IsA("BasePart") and part.CanCollide then
                            pcall(function() part.CanCollide = false end)
                            afParts[part] = true
                        end
                    end
                end
            end
            -- 2) cancel velocity or spin you didn't produce yourself, before physics moves you this step
            local char = LP.Character
            local r = char and char:FindFirstChild("HumanoidRootPart")
            if not r then afPrevV, afPrevW = nil, nil return end
            if not skipSpikes then
                local v, w = r.AssemblyLinearVelocity, r.AssemblyAngularVelocity
                local pv = afPrevV and afPrevV.Magnitude or 0
                local pw = afPrevW and afPrevW.Magnitude or 0
                -- a fling is a sudden jump in speed within one physics step; gravity/jumps/landings are gentler
                if v.Magnitude - pv > 120 or (v.Magnitude > 300 and v.Magnitude > pv) then
                    r.AssemblyLinearVelocity = afPrevV or Vector3.zero
                end
                if w.Magnitude - pw > 40 then
                    r.AssemblyAngularVelocity = afPrevW or Vector3.zero
                end
            end
            afPrevV, afPrevW = r.AssemblyLinearVelocity, r.AssemblyAngularVelocity
        end
        local function afRestore()
            for part in pairs(afParts) do
                pcall(function() part.CanCollide = true end)
            end
            afParts = {}
            afPrevV, afPrevW = nil, nil
        end
        anti("anti_fling", "Rocket", "Anti-Fling", "Stops spin and launch velocity applied to your body", function()
            loop("anti_fling", RunService.Stepped, function() afStep(false) end)
        end, function() unloop("anti_fling"); afRestore() end)
    end

    anti("anti_push", "Gravity", "Anti-Slap / Anti-Push", "Cancels sideways pushes from another player touching you", function()
        loop("anti_push", RunService.Heartbeat, function()
            local r = hrp()
            if not r then return end
            if touchRoot ~= r then
                if touchConn then touchConn:Disconnect() end
                touchRoot = r
                touchConn = r.Touched:Connect(function(other)
                    local m = other:FindFirstAncestorOfClass("Model")
                    if m and m ~= LP.Character and Players:GetPlayerFromCharacter(m) then pushHit = os.clock() end
                end)
            end
            local v = r.AssemblyLinearVelocity
            if pushHit and prevPush and os.clock() - pushHit < 0.15 then
                r.AssemblyLinearVelocity = Vector3.new(prevPush.X, v.Y, prevPush.Z)
            end
            prevPush = r.AssemblyLinearVelocity
        end)
    end, function()
        unloop("anti_push")
        if touchConn then touchConn:Disconnect(); touchConn = nil end
        touchRoot, prevPush, pushHit = nil, nil, nil
    end)

    anti("anti_sit", "Feather", "Anti-Sit", "Stops seats from holding you and makes you jump off", function()
        loop("anti_sit", RunService.Heartbeat, function()
            local h = hum()
            if not h then return end
            h:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
            if h.SeatPart then h.Sit = false; h.Jump = true end
        end)
    end, function()
        unloop("anti_sit")
        local h = hum()
        if h then h:SetStateEnabled(Enum.HumanoidStateType.Seated, true) end
    end)

    anti("anti_stun", "Tools", "Anti-Stun / Anti-Freeze", "Clears PlatformStand and physics-state freezes (your root is not unanchored)", function()
        loop("anti_stun", RunService.Heartbeat, function()
            local h = hum()
            if not h then return end
            local flyOn = featureToggles.fly and featureToggles.fly.Get()
            if h.PlatformStand and not flyOn then h.PlatformStand = false end
            if h:GetState() == Enum.HumanoidStateType.Physics and not flyOn then h:ChangeState(Enum.HumanoidStateType.GettingUp) end
        end)
    end, function() unloop("anti_stun") end)

    anti("anti_slow", "Speed", "Anti-Slow", "Keeps walk speed and jump power from dropping below the default", function()
        loop("anti_slow", RunService.Heartbeat, function()
            local h = hum()
            if not h then return end
            if h.WalkSpeed < 16 then h.WalkSpeed = 16 end
            if h.UseJumpPower and h.JumpPower < 50 then h.JumpPower = 50 end
        end)
    end, function() unloop("anti_slow") end)

    anti("anti_fall", "Gravity", "Anti-Fall Damage", "Restores your health after a landing (display-side; the server may still apply damage)", function()
        loop("anti_fall", RunService.Heartbeat, function()
            local h = hum()
            if not h then return end
            if h:GetState() == Enum.HumanoidStateType.Freefall then
                fallingSeen = true
            else
                if fallingSeen and safeHP and h.Health < safeHP then
                    pcall(function() h.Health = safeHP end)
                else
                    safeHP = h.Health
                end
                fallingSeen = false
            end
        end)
    end, function() unloop("anti_fall"); safeHP = nil; fallingSeen = false end)

    local grav = {val = 196.2, orig = nil}
    local fg = feature(tab, "Gravity", "Anti-Gravity (override)", "Forces your gravity to the slider value, ignoring game changes")
    ord += 1
    fg.Frame.LayoutOrder = ord
    local gravRow = New("Frame", {Parent = fg.Body(), BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 24)})
    slider(gravRow, 0, 400, grav.val, function(v) grav.val = v end, UDim2.new(1, -20, 0, 8), UDim2.new(0, 10, 0.5, -4))
    featToggle(fg, "anti_grav", function()
        grav.orig = Workspace.Gravity
        loop("anti_grav", RunService.Heartbeat, function() Workspace.Gravity = grav.val end)
    end, function()
        unloop("anti_grav")
        if grav.orig then Workspace.Gravity = grav.orig; grav.orig = nil end
    end)

    anti("anti_coll", "Compass", "Anti-Clip / Anti-Collision", "Players pass through each other (client-side, your view only)", function()
        local PS = game:GetService("PhysicsService")
        pcall(function() PS:RegisterCollisionGroup(COLL) end)
        pcall(function() PS:CollisionGroupSetCollidable(COLL, COLL, false) end)
        collApply()
        loop("anti_coll", RunService.Heartbeat, function()
            if os.clock() - collT < 1 then return end
            collT = os.clock()
            collApply()
        end)
    end, function()
        unloop("anti_coll")
        for _, plr in ipairs(Players:GetPlayers()) do setGroupFor(plr.Character, "Default") end
    end)

    --------------------------------------------------------------------
    head("Combat & Status")
    anti("anti_god", "Verified", "Anti-Damage / Godmode", "Keeps your health topped up to max (local view)", function()
        loop("anti_god", RunService.Heartbeat, function()
            local h = hum()
            if h and h.Health > 0 and h.Health < h.MaxHealth then h.Health = h.MaxHealth end
        end)
    end, function() unloop("anti_god") end)

    anti("anti_death", "Verified", "Anti-Death / Anti-Kill", "Pulls your health back up when it reaches zero", function()
        loop("anti_death", RunService.Heartbeat, function()
            local h = hum()
            if h and h.Health <= 0 then h.Health = h.MaxHealth end
        end)
    end, function() unloop("anti_death") end)

    anti("anti_fire", "Tools", "Anti-Fire / Anti-Burn", "Removes fire and smoke effects attached to your character", function()
        loop("anti_fire", RunService.Heartbeat, function()
            if not due("fire", 0.5) then return end
            local c = LP.Character
            if not c then return end
            for _, d in ipairs(c:GetDescendants()) do
                if d:IsA("Fire") or d:IsA("Smoke") then d:Destroy() end
            end
        end)
    end, function() unloop("anti_fire") end)

    anti("anti_drown", "Feather", "Anti-Drown", "Turns off the built-in swimming state (games with custom drowning timers still apply)", function()
        loop("anti_drown", RunService.Heartbeat, function()
            local h = hum()
            if not h then return end
            h:SetStateEnabled(Enum.HumanoidStateType.Swimming, false)
            if h:GetState() == Enum.HumanoidStateType.Swimming then h:ChangeState(Enum.HumanoidStateType.Running) end
        end)
    end, function()
        unloop("anti_drown")
        local h = hum()
        if h then h:SetStateEnabled(Enum.HumanoidStateType.Swimming, true) end
    end)

    anti("anti_debuff", "Tools", "Anti-Poison / Anti-Debuff", "Removes poison, burn, slow, stun, blind and similar debuff values", function()
        loop("anti_debuff", RunService.Heartbeat, function()
            if not due("debuff", 0.5) then return end
            local c = LP.Character
            if not c then return end
            for name in pairs(c:GetAttributes()) do
                if isDebuff(name) then c:SetAttribute(name, nil) end
            end
            for _, d in ipairs(c:GetChildren()) do
                if (d:IsA("BoolValue") or d:IsA("NumberValue") or d:IsA("IntValue") or d:IsA("StringValue")) and isDebuff(d.Name) then
                    d:Destroy()
                end
            end
        end)
    end, function() unloop("anti_debuff") end)

    anti("anti_grab", "Key", "Anti-Grab / Anti-Carry", "Breaks welds and constraints that link your body to another player", function()
        loop("anti_grab", RunService.Heartbeat, function()
            if not due("grab", 0.2) then return end
            local mine = LP.Character
            if not mine then return end
            local function otherPlayerPart(p)
                if not p then return false end
                local m = p:FindFirstAncestorOfClass("Model")
                return m ~= nil and m ~= mine and Players:GetPlayerFromCharacter(m) ~= nil
            end
            local chars = {mine}
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LP and plr.Character then table.insert(chars, plr.Character) end
            end
            for _, c in ipairs(chars) do
                for _, d in ipairs(c:GetDescendants()) do
                    if d:IsA("WeldConstraint") or d:IsA("Weld") or d:IsA("RopeConstraint") or d:IsA("BallSocketConstraint") then
                        local p0, p1 = d.Part0, d.Part1
                        local mine0, mine1 = p0 and p0:IsDescendantOf(mine), p1 and p1:IsDescendantOf(mine)
                        if (mine0 and otherPlayerPart(p1)) or (mine1 and otherPlayerPart(p0)) then d:Destroy() end
                    end
                end
            end
        end)
    end, function() unloop("anti_grab") end)

    anti("anti_aim", "Compass", "Anti-Aim / Anti-Lock", "Turns your body to random angles so aim prediction misses (visual)", function()
        loop("anti_aim", RunService.Heartbeat, function()
            if not due("aim", 0.12) then return end
            local r = hrp()
            if not r then return end
            r.CFrame = CFrame.new(r.Position) * CFrame.Angles(0, math.rad(math.random(0, 359)), 0)
        end)
    end, function() unloop("anti_aim") end)

    --------------------------------------------------------------------
    head("Visual & Camera")
    anti("anti_blind", "Eye", "Anti-Blind / Anti-Flash", "Hides full-screen white flash overlays and resets flash brightness", function()
        loop("anti_blind", RunService.Heartbeat, function()
            if not due("blind", 0.3) then return end
            local pg = LP:FindFirstChildOfClass("PlayerGui")
            if pg then
                for _, g in ipairs(pg:GetDescendants()) do
                    if (g:IsA("Frame") or g:IsA("ImageLabel")) and g.Visible and g.Size.X.Scale >= 0.95 and g.Size.Y.Scale >= 0.95
                        and g.BackgroundTransparency < 0.5 and (g.BackgroundColor3.R + g.BackgroundColor3.G + g.BackgroundColor3.B) > 2.6
                        and g:FindFirstAncestorOfClass("ScreenGui") ~= gui then
                        g.BackgroundTransparency = 1
                        if g:IsA("ImageLabel") then g.ImageTransparency = 1 end
                    end
                end
            end
            for _, e in ipairs(Lighting:GetChildren()) do
                if e:IsA("ColorCorrectionEffect") and e.Brightness > 0.3 then e.Brightness = 0 end
            end
        end)
    end, function() unloop("anti_blind") end)

    local blurOff = {}
    anti("anti_blur", "Zoom", "Anti-Blur", "Turns off blur and depth-of-field effects", function()
        loop("anti_blur", RunService.Heartbeat, function()
            if not due("blur", 0.5) then return end
            for _, parent in ipairs({Lighting, cam()}) do
                if parent then
                    for _, e in ipairs(parent:GetChildren()) do
                        if (e:IsA("BlurEffect") or e:IsA("DepthOfFieldEffect")) and e.Enabled then
                            e.Enabled = false
                            blurOff[e] = true
                        end
                    end
                end
            end
        end)
    end, function()
        unloop("anti_blur")
        for e in pairs(blurOff) do pcall(function() e.Enabled = true end) end
        table.clear(blurOff)
    end)

    local fogSaved = nil
    anti("anti_fog", "Eye", "Anti-Fog", "Removes fog and atmosphere haze", function()
        fogSaved = {s = Lighting.FogStart, e = Lighting.FogEnd, atm = {}}
        loop("anti_fog", RunService.Heartbeat, function()
            if not due("fog", 0.5) then return end
            Lighting.FogStart, Lighting.FogEnd = 100000, 100000
            for _, a in ipairs(Lighting:GetChildren()) do
                if a:IsA("Atmosphere") then
                    if fogSaved.atm[a] == nil then fogSaved.atm[a] = a.Density end
                    a.Density = 0
                end
            end
        end)
    end, function()
        unloop("anti_fog")
        if fogSaved then
            Lighting.FogStart, Lighting.FogEnd = fogSaved.s, fogSaved.e
            for a, d in pairs(fogSaved.atm) do pcall(function() a.Density = d end) end
            fogSaved = nil
        end
    end)

    anti("anti_shake", "Freecam", "Anti-Shake / Anti-Recoil", "Removes camera roll and shake (game-scripted recoil may still show)", function()
        pcall(function()
            RunService:BindToRenderStep("SILO_AntiShake", Enum.RenderPriority.Camera.Value + 2, function()
                local c = cam()
                if not c then return end
                local p = c.CFrame.Position
                c.CFrame = CFrame.lookAt(p, p + c.CFrame.LookVector)
            end)
        end)
    end, function() pcall(function() RunService:UnbindFromRenderStep("SILO_AntiShake") end) end)

    anti("anti_camlock", "Eye", "Anti-Camera Lock", "Keeps the camera on your character in Custom mode (turn off while spectating)", function()
        loop("anti_camlock", RunService.Heartbeat, function()
            local c, h = cam(), hum()
            if not c then return end
            if c.CameraType ~= Enum.CameraType.Custom then c.CameraType = Enum.CameraType.Custom end
            if h and c.CameraSubject ~= h then c.CameraSubject = h end
        end)
    end, function() unloop("anti_camlock") end)

    --------------------------------------------------------------------
    head("Security & Session")
    anti("anti_kick", "Server", "Anti-Kick", "Blocks Kick calls the game makes from its own client scripts (server kicks cannot be blocked)", function()
        local S = ensureHook()
        S.kick = true
        if not S.hooked then toast("Your executor does not support hooks", "bad") end
    end, function() if ENV.SILO_ANTI then ENV.SILO_ANTI.kick = false end end)

    anti("anti_log", "Keyless", "Anti-Log / Anti-Chat Log", "Blocks game remotes that send logs, reports or analytics (chat history is not hidden)", function()
        local S = ensureHook()
        S.log = true
        if not S.hooked then toast("Your executor does not support hooks", "bad") end
    end, function() if ENV.SILO_ANTI then ENV.SILO_ANTI.log = false end end)

    local staffConn
    local staffGroup, staffMin = 0, 1
    local fs = feature(tab, "User", "Anti-Staff / Anti-Admin", "Enter a staff group ID. If someone at or above the rank joins, you get an alert and rejoin a new server")
    ord += 1
    fs.Frame.LayoutOrder = ord
    local staffRow = New("Frame", {Parent = fs.Body(), BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 28)})
    list(staffRow, 6, Enum.FillDirection.Horizontal)
    local gBox = textbox(staffRow, "", UDim2.new(0.5, -3, 1, 0), {PlaceholderText = "Group ID"})
    local rBox = textbox(staffRow, "1", UDim2.new(0.5, -3, 1, 0), {PlaceholderText = "Min rank"})
    local function checkPlayer(plr)
        if plr == LP or staffGroup == 0 then return end
        task.spawn(function()
            local ok, rank = pcall(function() return plr:GetRankInGroup(staffGroup) end)
            if ok and rank and rank >= staffMin then
                toast("Staff detected: " .. plr.Name .. " (rank " .. rank .. ") - rejoining", "bad", 4)
                task.wait(0.5)
                pcall(function() TeleportService:Teleport(game.PlaceId, LP) end)
            end
        end)
    end
    local tgStaff
    tgStaff = featToggle(fs, "anti_staff", function()
        staffGroup = tonumber(gBox.Text) or 0
        staffMin = tonumber(rBox.Text) or 1
        if staffGroup == 0 then
            toast("Enter a staff group ID first", "bad")
            tgStaff.Off()
            return
        end
        for _, p in ipairs(Players:GetPlayers()) do checkPlayer(p) end
        staffConn = Players.PlayerAdded:Connect(checkPlayer)
    end, function()
        if staffConn then staffConn:Disconnect(); staffConn = nil end
    end)

    local crashConn
    anti("anti_crash", "Trash", "Anti-Crash", "Caps new particle and sound spam in the workspace (partial protection)", function()
        crashConn = Workspace.DescendantAdded:Connect(function(d)
            if d:IsA("ParticleEmitter") and d.Rate > 300 then d.Rate = 300 end
            if d:IsA("Sound") and d.Volume > 10 then d.Volume = 1 end
        end)
    end, function()
        if crashConn then crashConn:Disconnect(); crashConn = nil end
    end)
end, "Protection and anti-features")

------------------------------------------------------------------------
-- TAB: FLING (pick a player, fling them, tune power) - ported from the sources script
------------------------------------------------------------------------
addHubTab("Fling", "Rocket", function(tab)
    local ord = 0
    local function place(f) ord += 1; f.Frame.LayoutOrder = ord; return f end

    local CONFIG = {
        Power = 3000,          -- linear speed applied to your root while flinging
        Spin = 5000,           -- angular speed applied to your root
        Lift = 250,            -- small upward component
        Lead = 0.12,           -- seconds of target-velocity prediction
        Direction = 1,         -- 1 = away from your start position, -1 = toward
        MaxTime = 5,           -- auto-stop one target after this many seconds
        SwitchTime = 0.6,      -- seconds per target when several are active
        TargetLostGrace = 2,   -- seconds to wait for a target's character
        SuccessSpeed = 400,    -- target speed that counts as "flung"
        OwnershipFailFrames = 20,
        Mode = "Classic",      -- see MODE_LIST below
        DashDist = 14,         -- Dash: run-up distance behind the target (studs)
        BounceHeight = 4,      -- Bounce: vertical amplitude (studs)
        ImpulseGap = 0.18,     -- Impulse: seconds between bursts
        AimRadius = 70,        -- Click/Aim: screen radius (px) for aim-assist snapping
    }
    local lockOn = false       -- Target / Lock Fling
    local lockedPlr = nil
    local lockT = 0
    local GuiService = game:GetService("GuiService")
    local rng = Random.new()

    local Rows = {}            -- [Player] = {frame, stroke, dot, paint}
    local Selected = nil
    local ActiveList = {}      -- ordered array of flung players
    local ActiveData = {}      -- [Player] = {t0, lostSince}
    local originCF = nil
    local hbConn, rsConn = nil, nil
    local rotateIdx, lastSwitch, failCount = 1, 0, 0
    local targetLabel, statusLabel, listEmpty

    local function flingToast(content, kind)
        pcall(toast, content, kind, 2.5)
    end
    local function setStatus(msg)
        if statusLabel and statusLabel.Parent then
            statusLabel.Text = "Status: " .. tostring(msg)
        end
    end

    -- safe character / physics helpers
    local function getLocal()
        local char = LP and LP.Character
        if not char or not char.Parent then return nil, nil, nil, "No character" end
        local h = char:FindFirstChildOfClass("Humanoid")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not h or not hrp or not hrp:IsA("BasePart") then return nil, nil, nil, "Character not ready" end
        if h.Health <= 0 then return nil, nil, nil, "You are dead" end
        if hrp.Anchored then return nil, nil, nil, "Root part is anchored" end
        return char, h, hrp, nil
    end

    -- ReceiveAge ~ 0 means this client simulates the part
    local function ownsPhysics(part)
        local okA, age = pcall(function() return part.ReceiveAge end)
        if not okA or type(age) ~= "number" then return true end
        return age <= 0.1
    end

    local function getTargetParts(plr)
        local char = plr and plr.Character
        if not char then return nil, nil end
        local troot = char:FindFirstChild("HumanoidRootPart")
        local thum = char:FindFirstChildOfClass("Humanoid")
        if troot and troot:IsA("BasePart") and thum then return troot, thum end
        return nil, nil
    end

    -- row visuals
    local function refreshRow(plr)
        local r = Rows[plr]
        if not r or not r.frame.Parent then return end
        r.paint()
        r.dot.Visible = ActiveData[plr] ~= nil
    end

    local function selectPlayer(plr)
        local prev = Selected
        Selected = plr
        if prev then refreshRow(prev) end
        if plr then refreshRow(plr) end
        if targetLabel then
            targetLabel.Text = plr and ("Target: " .. plr.DisplayName .. "  (@" .. plr.Name .. ")") or "Target: none"
        end
    end

    -- fling engine
    local function endSession()
        if hbConn then hbConn:Disconnect(); hbConn = nil end
        if rsConn then rsConn:Disconnect(); rsConn = nil end
        local _, h, hrp = getLocal()
        if hrp then
            pcall(function()
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
                if originCF then hrp.CFrame = originCF end
            end)
        end
        if h then pcall(function() h:ChangeState(Enum.HumanoidStateType.GettingUp) end) end
        originCF = nil
        failCount = 0
        rotateIdx = 1
    end

    local function stopFling(plr)
        if not plr or not ActiveData[plr] then return end
        ActiveData[plr] = nil
        local idx = table.find(ActiveList, plr)
        if idx then table.remove(ActiveList, idx) end
        refreshRow(plr)
        if #ActiveList == 0 then endSession() end
    end

    local function stopAll()
        local copy = table.clone(ActiveList)
        for _, plr in ipairs(copy) do
            ActiveData[plr] = nil
            refreshRow(plr)
        end
        table.clear(ActiveList)
        endSession()
    end

    -- fling modes ----------------------------------------------------------
    local MODE_LIST = {"Classic", "Spin", "Impulse", "Magnet", "Bounce", "Dash", "Jump", "Teleport", "Void"}
    local MODE_DESC = {
        Classic  = "Sit inside the target and launch them away (or toward you) with spin.",
        Spin     = "Angular fling: heavy spin on every axis, light push. Best for tanky avatars.",
        Impulse  = "Short, strong bursts with a pause between them instead of constant force.",
        Magnet   = "Pull fling: drags the target toward where you started.",
        Bounce   = "Trampoline fling: bounces up and down through the target while pushing.",
        Dash     = "Runs up from behind the target, then dashes through them.",
        Jump     = "Super-jump fling: launches you straight up from under the target.",
        Teleport = "Flickers to random points around the target, hitting from every side.",
        Void     = "Drives the target downward and outward to push them out of bounds.",
    }

    -- applies one frame of the chosen mode to our root part
    local function applyMode(hrp, tRoot, pos, dir, from, now)
        local P, S, L, d = CONFIG.Power, CONFIG.Spin, CONFIG.Lift, CONFIG.Direction
        local m = CONFIG.Mode
        local up = Vector3.new(0, L, 0)

        if m == "Spin" then
            hrp.CFrame = CFrame.new(pos)
            hrp.AssemblyAngularVelocity = Vector3.new(S, S, S)
            hrp.AssemblyLinearVelocity = dir * P * 0.15 * d + up

        elseif m == "Impulse" then
            local burst = (math.floor(now / math.max(CONFIG.ImpulseGap, 0.05)) % 2) == 0
            hrp.CFrame = CFrame.new(pos)
            hrp.AssemblyAngularVelocity = burst and Vector3.new(0, S, 0) or Vector3.zero
            hrp.AssemblyLinearVelocity = burst and (dir * P * 2 * d + up) or Vector3.zero

        elseif m == "Magnet" then
            -- stand just behind the target and push it back toward where we started
            hrp.CFrame = CFrame.new(pos + dir * 2)
            hrp.AssemblyAngularVelocity = Vector3.new(0, S * 0.5, 0)
            hrp.AssemblyLinearVelocity = -dir * P * 0.6 + up

        elseif m == "Bounce" then
            local y = math.sin(now * 14)
            hrp.CFrame = CFrame.new(pos + Vector3.new(0, y * CONFIG.BounceHeight, 0))
            hrp.AssemblyAngularVelocity = Vector3.new(0, S * 0.6, 0)
            hrp.AssemblyLinearVelocity = Vector3.new(0, (y >= 0 and 1 or -1) * P * 0.5, 0) + dir * P * 0.3 * d + up

        elseif m == "Dash" then
            if (math.floor(now / 0.12) % 2) == 0 then
                -- run-up: back off behind the target, already moving forward
                hrp.CFrame = CFrame.new(pos - dir * CONFIG.DashDist)
                hrp.AssemblyAngularVelocity = Vector3.zero
                hrp.AssemblyLinearVelocity = dir * P * 0.5
            else
                hrp.CFrame = CFrame.new(pos)
                hrp.AssemblyAngularVelocity = Vector3.new(0, S, 0)
                hrp.AssemblyLinearVelocity = dir * P * 1.5 * d + up
            end

        elseif m == "Jump" then
            hrp.CFrame = CFrame.new(pos - Vector3.new(0, 2.5, 0))
            hrp.AssemblyAngularVelocity = Vector3.new(0, S, 0)
            hrp.AssemblyLinearVelocity = Vector3.new(dir.X * P * 0.1 * d, P + L, dir.Z * P * 0.1 * d)

        elseif m == "Teleport" then
            local off = rng:NextUnitVector() * 3
            hrp.CFrame = CFrame.new(pos + off)
            hrp.AssemblyAngularVelocity = Vector3.new(rng:NextNumber(-S, S), S, rng:NextNumber(-S, S))
            hrp.AssemblyLinearVelocity = -off.Unit * P * d + up

        elseif m == "Void" then
            hrp.CFrame = CFrame.new(pos - Vector3.new(0, 2.8, 0))
            hrp.AssemblyAngularVelocity = Vector3.new(0, S, 0)
            hrp.AssemblyLinearVelocity = Vector3.new(dir.X * P * 0.4 * d, -P, dir.Z * P * 0.4 * d)

        else -- Classic
            hrp.CFrame = CFrame.new(pos)
            hrp.AssemblyAngularVelocity = Vector3.new(0, S, 0)
            hrp.AssemblyLinearVelocity = dir * P * d + up
        end
    end

    -- runs on Heartbeat (after physics) so this state is what replicates
    local function step()
        local _, _, hrp, err = getLocal()
        if not hrp then
            setStatus((err or "Character missing") .. " - stopped")
            stopAll()
            return
        end

        if not ownsPhysics(hrp) then
            failCount = failCount + 1
            if failCount > CONFIG.OwnershipFailFrames then
                setStatus("No physics ownership - stopped")
                flingToast("Fling stopped: no physics ownership of your character", "bad")
                stopAll()
                return
            end
        else
            failCount = 0
        end

        if #ActiveList == 0 then return end

        local now = os.clock()
        if now - lastSwitch >= CONFIG.SwitchTime then
            rotateIdx = (rotateIdx % #ActiveList) + 1
            lastSwitch = now
        end
        if rotateIdx > #ActiveList then rotateIdx = 1 end

        local target = ActiveList[rotateIdx]
        local data = target and ActiveData[target]
        if not target or not data then return end

        if now - data.t0 > CONFIG.MaxTime then
            if lockOn and target == lockedPlr then
                data.t0 = now -- locked target: keep going instead of timing out
            else
                setStatus("Timed out: " .. target.DisplayName)
                stopFling(target)
                return
            end
        end

        local tRoot, tHum = getTargetParts(target)
        if not tRoot or tHum.Health <= 0 then
            data.lostSince = data.lostSince or now
            if now - data.lostSince > CONFIG.TargetLostGrace then
                setStatus("Target unavailable: " .. target.DisplayName)
                stopFling(target)
            end
            return
        end
        data.lostSince = nil

        local tVel = tRoot.AssemblyLinearVelocity
        if tVel.Magnitude > CONFIG.SuccessSpeed then
            setStatus("Flung " .. target.DisplayName)
            flingToast("Flung " .. target.DisplayName, "good")
            stopFling(target)
            return
        end

        local pos = tRoot.Position + tVel * CONFIG.Lead
        local from = originCF and originCF.Position or hrp.Position
        local flat = tRoot.Position - from
        flat = Vector3.new(flat.X, 0, flat.Z)
        local dir = flat.Magnitude > 0.1 and flat.Unit or tRoot.CFrame.LookVector

        applyMode(hrp, tRoot, pos, dir, from, now)
    end

    local function startFling(plr)
        if not plr or plr == LP or not plr.Parent then
            setStatus("Select a player first")
            return
        end
        if ActiveData[plr] then
            setStatus("Already flinging " .. plr.DisplayName)
            return
        end

        local _, _, hrp, err = getLocal()
        if not hrp then
            setStatus(err or "Character not ready")
            return
        end
        if not getTargetParts(plr) then
            setStatus(plr.DisplayName .. " has no loaded character")
            return
        end

        if #ActiveList == 0 then
            originCF = hrp.CFrame
            failCount = 0
            lastSwitch = os.clock()
            hbConn = RunService.Heartbeat:Connect(function()
                local okS, e = pcall(step)
                if not okS then
                    warn("[SILO] fling step error: " .. tostring(e))
                    stopAll()
                    setStatus("Error - stopped")
                end
            end)
            -- zero local velocity before the next physics step so you don't fling yourself
            rsConn = RunService.RenderStepped:Connect(function()
                local char = LP.Character
                local rt = char and char:FindFirstChild("HumanoidRootPart")
                if rt and rt:IsA("BasePart") then
                    rt.AssemblyLinearVelocity = Vector3.zero
                    rt.AssemblyAngularVelocity = Vector3.zero
                end
            end)
        end

        ActiveData[plr] = {t0 = os.clock(), lostSince = nil}
        table.insert(ActiveList, plr)
        refreshRow(plr)
        setStatus("Flinging " .. plr.DisplayName .. "  [" .. CONFIG.Mode .. "]")
    end

    -- "All off" and unload both release the forces
    offs["fling_all"] = function() pcall(stopAll) end
    -- shared with the Players window (uses the hub's fling engine and its current mode / power settings)
    UI.fling = {
        start = startFling,
        stop = stopFling,
        active = function(plr) return ActiveData[plr] ~= nil end,
    }
    if curTabKeys then table.insert(curTabKeys, "fling_all") end

    ---------------------------------------------------------------- Target + live player list
    local ftar = place(feature(tab, "Selector", "Target Player", "Tap a player in the live list to select them"))
    local tb = ftar.Body()
    targetLabel = label(tb, "Target: none", 11, "sub", false, {Size = UDim2.new(1, -10, 0, 16)})
    local listHolder = frame(tb, "input", UDim2.new(1, -10, 0, 210))
    corner(listHolder, "s")
    local plist = New("ScrollingFrame", {Parent = listHolder, Size = UDim2.new(1, -8, 1, -8), Position = UDim2.fromOffset(4, 4),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y})
    New("UIListLayout", {Parent = plist, Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.Name})
    New("UIPadding", {Parent = plist, PaddingRight = UDim.new(0, 4)})
    listEmpty = label(listHolder, "No other players in this server", 12, "sub", false,
        {Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, Visible = false})

    local function updateEmpty()
        local n = 0
        for _ in pairs(Rows) do n += 1 end
        listEmpty.Visible = n == 0
    end

    local function removeRow(plr)
        local r = Rows[plr]
        if r then
            r.frame:Destroy()
            Rows[plr] = nil
        end
        updateEmpty()
    end

    local function addRow(plr)
        if plr == LP or Rows[plr] then return end
        local rf = frame(plist, "card", UDim2.new(1, 0, 0, 46), {Name = string.lower(plr.DisplayName) .. "_" .. plr.UserId})
        corner(rf, "s")
        local rowStroke = New("UIStroke", {Parent = rf, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
        local function paint()
            local isSel = Selected == plr
            rowStroke.Color = isSel and Accent or T.stroke
            rowStroke.Thickness = isSel and 2 or 1
        end
        style(rowStroke, paint)

        local thumb = New("ImageLabel", {Parent = rf, Size = UDim2.fromOffset(32, 32), Position = UDim2.new(0, 8, 0.5, -16),
            BorderSizePixel = 0, Image = ""})
        paintBG(thumb, "off")
        New("UICorner", {Parent = thumb, CornerRadius = UDim.new(1, 0)})
        label(rf, plr.DisplayName, 13, "text", true, {Position = UDim2.fromOffset(48, 6), Size = UDim2.new(1, -78, 0, 18)})
        label(rf, "@" .. plr.Name, 10, "sub", false, {Position = UDim2.fromOffset(48, 25), Size = UDim2.new(1, -78, 0, 14)})
        local dot = New("Frame", {Parent = rf, Size = UDim2.fromOffset(8, 8), Position = UDim2.new(1, -18, 0.5, -4),
            BackgroundColor3 = GOOD, BorderSizePixel = 0, Visible = false})
        New("UICorner", {Parent = dot, CornerRadius = UDim.new(1, 0)})
        local hit = New("TextButton", {Parent = rf, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 3})
        hit.MouseButton1Click:Connect(function() selectPlayer(plr) end)

        Rows[plr] = {frame = rf, stroke = rowStroke, dot = dot, paint = paint}

        -- avatar thumbnail (async, guarded)
        task.spawn(function()
            local okT, content = pcall(function()
                return (Players:GetUserThumbnailAsync(plr.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48))
            end)
            if okT and content and thumb.Parent then thumb.Image = content end
        end)

        refreshRow(plr)
        updateEmpty()
    end

    ---------------------------------------------------------------- Controls
    local fact = place(feature(tab, "Rocket", "Fling Controls", "Fling the selected player. Stop returns you to where you started"))
    local ab = fact.Body()
    button(ab, "Fling Selected", UDim2.fromOffset(112, 28), function()
        if not Selected then setStatus("Select a player first") return end
        startFling(Selected)
    end, true)
    button(ab, "Stop (Selected)", UDim2.fromOffset(112, 28), function()
        if not Selected then setStatus("Select a player first") return end
        if ActiveData[Selected] then
            stopFling(Selected)
            setStatus("Stopped " .. Selected.DisplayName)
        else
            setStatus("Not flinging " .. Selected.DisplayName)
        end
    end)
    button(ab, "Stop All", UDim2.fromOffset(84, 28), function()
        stopAll()
        setStatus("Stopped all")
    end)
    statusLabel = label(ab, "Status: ready", 11, "sub", false, {Size = UDim2.new(1, -10, 0, 16)})

    ---------------------------------------------------------------- Power settings
    local fpow = place(feature(tab, "Dash", "Fling Power", "Power, spin, lift, prediction and time limit"))
    local pb = fpow.Body()
    local function addSl(text, min, max, val, show, apply)
        local lb = label(pb, text .. ": " .. show(val), 11, "sub", false, {Size = UDim2.new(1, -10, 0, 16)})
        slider(pb, min, max, val, function(v)
            apply(v)
            lb.Text = text .. ": " .. show(v)
        end, UDim2.new(1, -10, 0, 6))
    end
    local function plain(v) return tostring(v) end
    addSl("Power", 500, 9000, CONFIG.Power, plain, function(v) CONFIG.Power = v end)
    addSl("Spin", 1000, 9999, CONFIG.Spin, plain, function(v) CONFIG.Spin = v end)
    addSl("Lift", 0, 1000, CONFIG.Lift, plain, function(v) CONFIG.Lift = v end)
    addSl("Prediction", 0, 40, math.floor(CONFIG.Lead * 100 + 0.5), function(v) return string.format("%.2fs", v / 100) end,
        function(v) CONFIG.Lead = v / 100 end)
    addSl("Max time per target", 1, 15, CONFIG.MaxTime, function(v) return v .. "s" end, function(v) CONFIG.MaxTime = v end)
    addSl("Dash run-up", 4, 40, CONFIG.DashDist, function(v) return v .. " studs" end, function(v) CONFIG.DashDist = v end)
    addSl("Bounce height", 1, 12, CONFIG.BounceHeight, function(v) return v .. " studs" end, function(v) CONFIG.BounceHeight = v end)
    addSl("Impulse gap", 5, 60, math.floor(CONFIG.ImpulseGap * 100 + 0.5), function(v) return string.format("%.2fs", v / 100) end,
        function(v) CONFIG.ImpulseGap = v / 100 end)
    addSl("Aim assist radius", 20, 200, CONFIG.AimRadius, function(v) return v .. " px" end, function(v) CONFIG.AimRadius = v end)

    ---------------------------------------------------------------- Behaviour
    local fdir = place(feature(tab, "Follow", "Direction: Toward", "Off = launch the target away from you, on = toward you"))
    featToggle(fdir, "fling_dir", function() CONFIG.Direction = -1 end, function() CONFIG.Direction = 1 end)

    local fnc = place(feature(tab, "Shield", "Anti-Fling (No Collide)", "Other players stop colliding with you; huge velocity is zeroed"))
    do
        local afParts = setmetatable({}, {__mode = "k"}) -- parts whose collision we switched off (restored when turned off)
        local afPrevV, afPrevW = nil, nil
        local function afStep(skipSpikes)
            -- 1) other players' bodies stop colliding with yours, so their pushes can't reach you
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP and p.Character then
                    for _, part in ipairs(p.Character:GetDescendants()) do
                        if part:IsA("BasePart") and part.CanCollide then
                            pcall(function() part.CanCollide = false end)
                            afParts[part] = true
                        end
                    end
                end
            end
            -- 2) cancel velocity or spin you didn't produce yourself, before physics moves you this step
            local char = LP.Character
            local r = char and char:FindFirstChild("HumanoidRootPart")
            if not r then afPrevV, afPrevW = nil, nil return end
            if not skipSpikes then
                local v, w = r.AssemblyLinearVelocity, r.AssemblyAngularVelocity
                local pv = afPrevV and afPrevV.Magnitude or 0
                local pw = afPrevW and afPrevW.Magnitude or 0
                -- a fling is a sudden jump in speed within one physics step; gravity/jumps/landings are gentler
                if v.Magnitude - pv > 120 or (v.Magnitude > 300 and v.Magnitude > pv) then
                    r.AssemblyLinearVelocity = afPrevV or Vector3.zero
                end
                if w.Magnitude - pw > 40 then
                    r.AssemblyAngularVelocity = afPrevW or Vector3.zero
                end
            end
            afPrevV, afPrevW = r.AssemblyLinearVelocity, r.AssemblyAngularVelocity
        end
        local function afRestore()
            for part in pairs(afParts) do
                pcall(function() part.CanCollide = true end)
            end
            afParts = {}
            afPrevV, afPrevW = nil, nil
        end
        featToggle(fnc, "fling_nocollide", function()
            loop("fling_nocollide", RunService.Stepped, function() afStep(false) end)
        end, function() unloop("fling_nocollide"); afRestore() end)
    end

    ---------------------------------------------------------------- Fling mode picker
    local fmode = place(feature(tab, "Rocket", "Fling Mode", "Classic, Spin, Impulse, Magnet, Bounce, Dash, Jump, Teleport, Void"))
    local mb = fmode.Body()
    local modeDesc = label(mb, MODE_DESC.Classic, 11, "sub", false, {Size = UDim2.new(1, -10, 0, 30), TextWrapped = true})
    dropdown(mb, function() return MODE_LIST end, function(m)
        CONFIG.Mode = m
        modeDesc.Text = MODE_DESC[m] or ""
        -- switching mode mid-fling just changes the motion on the next frame
        if #ActiveList > 0 then setStatus("Mode: " .. m) end
    end, "Classic", 200)

    ---------------------------------------------------------------- Click / Aim fling
    -- tap or click a player (aim assist snaps to the nearest one on screen) to select + fling them
    local function pickPlayer(vp)
        local cam = Workspace.CurrentCamera
        if not cam then return nil end
        local ray = cam:ViewportPointToRay(vp.X, vp.Y)
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = {LP.Character}
        local hit = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
        if hit then
            local model = hit.Instance:FindFirstAncestorOfClass("Model")
            local p = model and Players:GetPlayerFromCharacter(model)
            if p and p ~= LP then return p end
        end
        local best, bestD = nil, CONFIG.AimRadius
        for _, p in ipairs(Players:GetPlayers()) do
            local r = p ~= LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            if r then
                local sp, onScreen = cam:WorldToViewportPoint(r.Position)
                if onScreen then
                    local dd = (Vector2.new(sp.X, sp.Y) - vp).Magnitude
                    if dd < bestD then best, bestD = p, dd end
                end
            end
        end
        return best
    end
    local function clickFling(vp)
        local p = pickPlayer(vp)
        if p then
            selectPlayer(p)
            startFling(p)
        end
    end

    local fclick = place(feature(tab, "Selector", "Click / Aim Fling", "Click (or tap) a player to fling them. Aim assist snaps to the nearest player"))
    featToggle(fclick, "fling_click", function()
        loop("fling_click", UIS.InputBegan, function(input, processed)
            if processed then return end
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                clickFling(UIS:GetMouseLocation())
            end
        end)
        loop("fling_tap", UIS.TouchTap, function(positions, processed)
            if processed or not positions[1] then return end
            clickFling(positions[1] + GuiService:GetGuiInset())
        end)
        flingToast("Click / Aim Fling on - click a player", "good")
    end, function()
        unloop("fling_click")
        unloop("fling_tap")
    end)

    ---------------------------------------------------------------- Target / Lock fling
    local flock = place(feature(tab, "Follow", "Target Lock Fling", "Stays locked on the selected player: no timeout, re-engages after respawn or a successful fling"))
    featToggle(flock, "fling_lock", function()
        if not Selected then
            setStatus("Select a player first")
            flingToast("Select a player first", "bad")
            featureToggles["fling_lock"].Off()
            return
        end
        lockOn = true
        lockedPlr = Selected
        lockT = 0
        loop("fling_lock", RunService.Heartbeat, function()
            local now = os.clock()
            if now - lockT < 0.8 then return end
            lockT = now
            if Selected ~= lockedPlr then
                if lockedPlr then stopFling(lockedPlr) end
                lockedPlr = Selected
            end
            if lockedPlr and lockedPlr.Parent and not ActiveData[lockedPlr] then
                startFling(lockedPlr)
            end
        end)
    end, function()
        lockOn = false
        unloop("fling_lock")
        if lockedPlr then stopFling(lockedPlr) end
        lockedPlr = nil
    end)

    ---------------------------------------------------------------- players + lifecycle
    for _, plr in ipairs(Players:GetPlayers()) do addRow(plr) end
    updateEmpty()

    connect(Players.PlayerAdded, addRow)
    connect(Players.PlayerRemoving, function(plr)
        stopFling(plr)
        if Selected == plr then selectPlayer(nil) end
        removeRow(plr)
    end)
    -- your own respawn resets everything
    connect(LP.CharacterRemoving, function()
        if #ActiveList > 0 then
            stopAll()
            setStatus("Character reset - stopped")
        end
    end)
end, "player fling modes & anti-fling")

------------------------------------------------------------------------
-- TAB: ANIMATIONS (Roblox built-in R15 animation packs, mix-and-match per movement state, 3 config slots)
-- IDs: Roblox catalog animation packs (create.roblox.com/docs/animation/using)
------------------------------------------------------------------------
addHubTab("Animations", "Dash", function(tab)
    local PACKS = {
        Astronaut  = {idle = {891621366, 891633237}, walk = 891636393,  run = 891636393,  jump = 891627522,  fall = 891617961,  climb = 891609353,  swim = 891639666,  swimidle = 891663592},
        Bubbly     = {idle = {910004836, 910009958}, walk = 910034870,  run = 910025107,  jump = 910016857,  fall = 910001910,  climb = 909997997,  swim = 910028158,  swimidle = 910030921},
        Cartoony   = {idle = {742637544, 742638445}, walk = 742640026,  run = 742638842,  jump = 742637942,  fall = 742637151,  climb = 742636889,  swim = 742639220,  swimidle = 742639812},
        Elder      = {idle = {845397899, 845400520}, walk = 845403856,  run = 845386501,  jump = 845398858,  fall = 845396048,  climb = 845392038,  swim = 845401742,  swimidle = 845403127},
        Knight     = {idle = {657595757, 657568135}, walk = 657552124,  run = 657564596,  jump = 658409194,  fall = 657600338,  climb = 658360781,  swim = 657560551,  swimidle = 657557095},
        Levitation = {idle = {616006778, 616008087}, walk = 616013216,  run = 616010382,  jump = 616008936,  fall = 616005863,  climb = 616003713,  swim = 616011509,  swimidle = 616012453},
        Mage       = {idle = {707742142, 707855907}, walk = 707897309,  run = 707861613,  jump = 707853694,  fall = 707829716,  climb = 707826056,  swim = 707876443,  swimidle = 707894699},
        Ninja      = {idle = {656117400, 656118341}, walk = 656121766,  run = 656118852,  jump = 656117878,  fall = 656115606,  climb = 656114359,  swim = 656119721,  swimidle = 656121397},
        Oldschool  = {idle = {5319828216, 5319831086}, walk = 5319847204, run = 5319844329, jump = 5319841935, fall = 5319839762, climb = 5319816685, swim = 5319850266, swimidle = 5319852613},
        Pirate     = {idle = {750781874, 750782770}, walk = 750785693,  run = 750783738,  jump = 750782230,  fall = 750780242,  climb = 750779899,  swim = 750784579,  swimidle = 750785176},
        Robot      = {idle = {616088211, 616089559}, walk = 616095330,  run = 616091570,  jump = 616090535,  fall = 616087089,  climb = 616086039,  swim = 616092998,  swimidle = 616094091},
        Rthro      = {idle = {2510197257, 2510196951}, walk = 2510202577, run = 2510198475, jump = 2510197830, fall = 2510195892, climb = 2510192778, swim = 2510199791, swimidle = 2510201162},
        Stylish    = {idle = {616136790, 616138447}, walk = 616146177,  run = 616140816,  jump = 616139451,  fall = 616134815,  climb = 616133594,  swim = 616143378,  swimidle = 616144772},
        Superhero  = {idle = {616111295, 616113536}, walk = 616122287,  run = 616117076,  jump = 616115533,  fall = 616108001,  climb = 616104706,  swim = 616119360,  swimidle = 616120861},
        Toy        = {idle = {782841498, 782845736}, walk = 782843345,  run = 782842708,  jump = 782847020,  fall = 782846423,  climb = 782843869,  swim = 782844582,  swimidle = 782845186},
        Vampire    = {idle = {1083445855, 1083450166}, walk = 1083473930, run = 1083462077, jump = 1083455352, fall = 1083443587, climb = 1083439238, swim = 1083464683, swimidle = 1083467779},
        Werewolf   = {idle = {1083195517, 1083214717}, walk = 1083178339, run = 1083216690, jump = 1083218792, fall = 1083189019, climb = 1083182000, swim = 1083222527, swimidle = 1083225406},
        Zombie     = {idle = {616158929, 616160636}, walk = 616168032,  run = 616163682,  jump = 616161997,  fall = 616157476,  climb = 616156119,  swim = 616165109,  swimidle = 616166655},
    }
    local PACK_LIST = {"Default"}
    do
        local names = {}
        for n in pairs(PACKS) do table.insert(names, n) end
        table.sort(names)
        for _, n in ipairs(names) do table.insert(PACK_LIST, n) end
    end

    -- movement states: key, title, icon, Animate folder, Animation children inside it
    local STATES = {
        {"idle",     "Idle",          "User",    "idle",     {"Animation1", "Animation2"}},
        {"walk",     "Walk",          "Feather", "walk",     {"WalkAnim"}},
        {"run",      "Run",           "Dash",    "run",      {"RunAnim"}},
        {"jump",     "Jump",          "Jump",    "jump",     {"JumpAnim"}},
        {"fall",     "Fall",          "Spin",    "fall",     {"FallAnim"}},
        {"climb",    "Climb",         "Tools",   "climb",    {"ClimbAnim"}},
        {"swim",     "Swim",          "Compass", "swim",     {"Swim"}},
        {"swimidle", "Swim Idle",     "Eye",     "swimidle", {"SwimIdle"}},
    }
    local choice = {}
    for _, st in ipairs(STATES) do choice[st[1]] = "Default" end
    local stateDD = {}
    local warnedRig = false
    local statusL, lastReport = nil, nil
    local function setStatus(t)
        if statusL and statusL.Parent then statusL.Text = t end
    end
    local function report(msg) -- shows problems on screen instead of failing silently
        setStatus(msg)
        if msg ~= lastReport then
            lastReport = msg
            toast(msg:sub(1, 90), "bad", 3.5)
        end
    end
    local prioMode = "Normal"
    local RUN_AT = 14 -- studs/s: slower movement plays Walk, normal / fast movement plays Run

    local function anyCustom()
        for _, st in ipairs(STATES) do if choice[st[1]] ~= "Default" then return true end end
        return false
    end

    ---------------------------------------------------------------- animation driver
    -- Instead of editing the game's Animate script (many games ignore or rebuild it), the default Animate is
    -- switched off and the chosen animations are played straight on the character's Animator. Animator tracks
    -- played by the local client replicate, so other players see them too.
    local D = {conn = nil, char = nil, seen = nil, seenT = 0, tracks = {}, orig = {}, cur = nil, curId = nil, acc = 0}
    local SIT = {"sit", "SitAnim"}

    local function readOrig(animate)
        D.orig = {}
        if not animate then return end
        for _, st in ipairs(STATES) do
            local folder = animate:FindFirstChild(st[4])
            local list = {}
            for i, nm in ipairs(st[5]) do
                local a = folder and folder:FindFirstChild(nm)
                if a and a:IsA("Animation") and a.AnimationId ~= "" then list[i] = a.AnimationId end
            end
            D.orig[st[1]] = list
        end
        local sf = animate:FindFirstChild(SIT[1])
        local sa = sf and sf:FindFirstChild(SIT[2])
        if sa and sa:IsA("Animation") and sa.AnimationId ~= "" then D.orig.sit = {sa.AnimationId} end
    end

    local function resolveId(key)
        local pack = PACKS[choice[key] or "Default"]
        if pack then
            local id = (key == "idle") and pack.idle[1] or pack[key]
            if id then return "rbxassetid://" .. id end
        end
        local o = D.orig[key]
        return o and o[1] or nil
    end

    local function getTrack(key)
        local id = resolveId(key)
        if not id then return nil end
        local ck = key .. "|" .. id
        local tr = D.tracks[ck]
        if tr == nil then
            local ok, res = pcall(function()
                local a = Instance.new("Animation")
                a.AnimationId = id
                return D.animator:LoadAnimation(a)
            end)
            if ok and res then
                local prio = Enum.AnimationPriority.Movement
                if prioMode == "Override game" then prio = Enum.AnimationPriority.Action
                elseif key == "idle" then prio = Enum.AnimationPriority.Idle end
                pcall(function() res.Priority = prio end)
                pcall(function() res.Looped = (key ~= "jump") end)
                tr = res
            else
                tr = false
                report("Could not load animation: " .. tostring(res))
            end
            D.tracks[ck] = tr
        end
        return tr or nil, ck
    end

    local function stopCur(fade)
        if D.curTrack then pcall(function() D.curTrack:Stop(fade or 0.2) end) end
        D.curTrack, D.cur, D.curId = nil, nil, nil
    end

    local function setAnimate(char, disabled)
        local an = char and char:FindFirstChild("Animate")
        if an and an:IsA("LocalScript") then pcall(function() an.Disabled = disabled end) end
    end

    local function bind(char)
        local hum = char:FindFirstChildOfClass("Humanoid")
        local root = char:FindFirstChild("HumanoidRootPart")
        local animator = hum and hum:FindFirstChildOfClass("Animator")
        if not (hum and root and animator) then return false end
        local animate = char:FindFirstChild("Animate")
        if not animate and os.clock() - D.seenT < 2 then return false end -- give the Animate script a moment to appear
        if hum.RigType ~= Enum.HumanoidRigType.R15 then
            report("Your character is R6 - these packs only work on R15")
            D.char = char; D.hum = nil
            return false
        end
        stopCur(0)
        D.tracks = {}
        D.char, D.hum, D.root, D.animator, D.animate = char, hum, root, animator, animate
        readOrig(animate)
        if animate then
            pcall(function() animate.Disabled = true end)
            for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do pcall(function() tr:Stop(0) end) end
        end
        return true
    end

    local function wantedState()
        local hum, root = D.hum, D.root
        local ST = Enum.HumanoidStateType
        local st = hum:GetState()
        local v = root.AssemblyLinearVelocity
        local hs = Vector3.new(v.X, 0, v.Z).Magnitude
        if st == ST.Dead or st == ST.PlatformStanding or st == ST.Ragdoll or st == ST.FallingDown or st == ST.GettingUp or st == ST.Physics then
            return nil, 1
        elseif st == ST.Seated then
            return "sit", 1
        elseif st == ST.Climbing then
            return "climb", math.abs(v.Y) / 5
        elseif st == ST.Swimming then
            if hs > 1 then return "swim", 1 end
            return "swimidle", 1
        elseif st == ST.Jumping then
            return "jump", 1
        elseif st == ST.Freefall then
            return "fall", 1
        end
        if hs > 0.75 then
            return (hs >= RUN_AT) and "run" or "walk", math.clamp(hs / 16, 0.25, 3)
        end
        return "idle", 1
    end

    local function step()
        local char = LP.Character
        if char ~= D.seen then D.seen = char; D.seenT = os.clock(); D.char = nil; D.curTrack = nil; D.cur = nil end
        if not char then return end
        if D.char ~= char then
            if not bind(char) then return end
        end
        if not D.hum or not D.hum.Parent or not D.animator or not D.animator.Parent then D.char = nil return end
        if D.animate and D.animate.Parent and not D.animate.Disabled then D.animate.Disabled = true end -- the game turned it back on
        if D.hum.Health <= 0 then stopCur(0.1) return end
        local key, speed = wantedState()
        if not key then stopCur(0.1) return end
        local tr, ck = getTrack(key)
        if not tr then stopCur(0.1) return end
        if D.curTrack ~= tr then
            stopCur(0.2)
            D.curTrack, D.cur, D.curId = tr, key, ck
            D.zeroT = nil
            local okp, errp = pcall(function() tr:Play(0.2); tr:AdjustSpeed(speed) end)
            if not okp then report("Play failed: " .. tostring(errp)) end
        else
            if not tr.IsPlaying then pcall(function() tr:Play(0.2) end) end
            pcall(function() tr:AdjustSpeed(speed) end)
        end
        local len = 0
        pcall(function() len = tr.Length end)
        if len == 0 then
            D.zeroT = D.zeroT or os.clock()
            if os.clock() - D.zeroT > 3 then report("Animation did not load (" .. key .. ") - the game may block this asset") end
        else
            D.zeroT = nil
            lastReport = nil
            setStatus(string.format("Active  |  %s: %s  |  %s", key, tostring(choice[key] or "Default"), (tostring(D.hum.RigType):gsub("Enum%.HumanoidRigType%.", ""))))
        end
    end

    local function deactivate()
        if D.conn then D.conn:Disconnect(); D.conn = nil end
        stopCur(0.1)
        for _, tr in pairs(D.tracks) do if tr then pcall(function() tr:Stop(0); tr:Destroy() end) end end
        D.tracks = {}
        setAnimate(LP.Character, false) -- hand control back to the game's own Animate script
        D.char, D.seen, D.hum, D.animator, D.animate = nil, nil, nil, nil, nil
        setStatus("Off - all Default")
    end

    -- turns the driver on while any state uses a pack, off again when everything is Default
    local function refresh()
        if anyCustom() then
            if not D.conn then
                setStatus("Starting...")
                D.char, D.seen, D.curTrack = nil, nil, nil
                D.conn = RunService.Heartbeat:Connect(function(dt)
                    D.acc += dt
                    if D.acc < 0.04 then return end
                    D.acc = 0
                    local ok, err = pcall(step)
                    if not ok then report("Animation error: " .. tostring(err)) end
                end)
            end
        elseif D.conn then
            deactivate()
        end
    end
    local function applyNow() refresh() end

    local function setChoice(key, pack, silent)
        if pack ~= "Default" and not PACKS[pack] then return end
        choice[key] = pack
        if stateDD[key] then stateDD[key].Set(pack) end
        if not silent then applyNow() end
    end

    ---------------------------------------------------------------- all states at once
    local fst = feature(tab, "Eye", "Animation Status", "Live state of the animation engine")
    statusL = label(fst.Body(), "Off - all Default", 11, "sub", false, {Size = UDim2.new(1, 0, 0, 30), TextWrapped = true, TextTruncate = Enum.TextTruncate.None})
    local fpr = feature(tab, "Shield", "Override Mode", "Use Action priority if the game keeps overriding your animations")
    dropdown(fpr.Body(), function() return {"Normal", "Override game"} end, function(m)
        prioMode = m
        for _, tr in pairs(D.tracks) do if tr then pcall(function() tr:Stop(0); tr:Destroy() end) end end
        D.tracks = {}
        D.curTrack, D.cur = nil, nil
        toast("Override mode: " .. m, "good", 1.2)
    end, "Normal", 150)
    local fall = feature(tab, "Game", "Animation Pack", "Apply one built-in pack to every movement state")
    local allDD
    allDD = dropdown(fall.Body(), function() return PACK_LIST end, function(pack)
        for _, st in ipairs(STATES) do setChoice(st[1], pack, true) end
        applyNow()
        toast("Animations: " .. pack, "good", 1.4)
    end, "Default", 150)
    button(fall.Right, "Reset", UDim2.fromOffset(60, 28), function()
        for _, st in ipairs(STATES) do setChoice(st[1], "Default", true) end
        allDD.Set("Default")
        applyNow()
        toast("Animations reset to default", "good", 1.4)
    end)

    ---------------------------------------------------------------- one picker per movement state
    for _, st in ipairs(STATES) do
        local key = st[1]
        local f = feature(tab, st[3], st[2] .. " Animation", ({walk = "Slow movement (under 14 studs/s)", run = "Normal and fast movement"})[key] or ("Pick a pack just for " .. st[2]:lower()))
        stateDD[key] = dropdown(f.Body(), function() return PACK_LIST end, function(pack)
            choice[key] = pack
            applyNow()
            toast(st[2] .. ": " .. pack, "good", 1.2)
        end, "Default", 150)
    end

    ---------------------------------------------------------------- config: 3 slots
    local SLOT_FILE = "SILO_anim_slot%d.json"
    local slot = 1
    local function slotUsed(n)
        return isfile and select(2, pcall(isfile, string.format(SLOT_FILE, n))) == true
    end
    local fcfg = feature(tab, "Save", "Animation Config", "3 slots - save your animation picks and load them later")
    local slotDD
    slotDD = dropdown(fcfg.Body(), function()
        local t = {}
        for i = 1, 3 do t[i] = "Slot " .. i .. (slotUsed(i) and " *" or "") end
        return t
    end, function(o) slot = tonumber(o:match("%d")) or 1 end, "Slot 1", 110)
    button(fcfg.Right, "Save", UDim2.fromOffset(60, 28), function()
        if not writefile then toast("File saving not supported", "bad") return end
        local ok = pcall(function() writefile(string.format(SLOT_FILE, slot), HttpService:JSONEncode(choice)) end)
        if ok then
            slotDD.Set("Slot " .. slot .. " *")
            toast("Animations saved to slot " .. slot, "good", 1.6)
        else
            toast("Could not save", "bad")
        end
    end)
    button(fcfg.Right, "Load", UDim2.fromOffset(60, 28), function()
        local file = string.format(SLOT_FILE, slot)
        if not (readfile and slotUsed(slot)) then toast("Slot " .. slot .. " is empty", "bad") return end
        local ok, d = pcall(function() return HttpService:JSONDecode(readfile(file)) end)
        if not ok or type(d) ~= "table" then toast("Slot " .. slot .. " is corrupted", "bad") return end
        for _, st in ipairs(STATES) do setChoice(st[1], tostring(d[st[1]] or "Default"), true) end
        allDD.Set("Default")
        applyNow()
        toast("Animations loaded from slot " .. slot, "good", 1.6)
    end, true)

    -- "All off" / unload: put the original animations back
    local function resetAll()
        for _, st in ipairs(STATES) do setChoice(st[1], "Default", true) end
        allDD.Set("Default")
        refresh()
    end
    offs["anim_reset"] = resetAll
    if curTabKeys then table.insert(curTabKeys, "anim_reset") end
    table.insert(unloadHooks, function() pcall(resetAll) end)
end, "built-in packs per movement state")

------------------------------------------------------------------------
-- 5. CLOUD SCRIPTS (ScriptBlox)
------------------------------------------------------------------------
local BASE = "https://scriptblox.com"

local MOCK = {
    {title = "Universal Fly GUI (Sample)", game = "Universal", verified = true, key = false, code = 'print("SILO sample: Fly")', views = 12400},
    {title = "Infinite Yield (Sample)", game = "Universal", verified = true, key = false, code = 'print("SILO sample: Admin")', views = 98000},
    {title = "Auto Farm Hub (Sample)", game = "Blox Game", verified = false, key = true, code = 'print("SILO sample: Auto Farm")', views = 5300},
    {title = "ESP + Aimbot Lite (Sample)", game = "Shooter Game", verified = false, key = false, code = 'print("SILO sample: ESP")', views = 8100},
    {title = "Simulator Gems (Sample)", game = "Simulator X", verified = true, key = true, code = 'print("SILO sample: Gems")', views = 2900},
    {title = "Teleport Menu (Sample)", game = "Universal", verified = false, key = false, code = 'print("SILO sample: TP")', views = 1700},
}

local function normalize(item)
    local g = item.game
    return {
        title = item.title or "Untitled",
        game = (type(g) == "table" and g.name) or "Universal",
        img = type(g) == "table" and g.imageUrl or nil,
        verified = item.verified == true,
        key = item.key == true,
        code = item.script,
        views = item.views or 0,
        likes = item.likeCount or 0,
    }
end

local function decodeScripts(body)
    if not body then return nil end
    local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
    if not ok or type(data) ~= "table" or type(data.result) ~= "table" then return nil end
    local arr = data.result.scripts or data.result.script or data.result
    if type(arr) ~= "table" then return nil end
    local out = {}
    for _, it in ipairs(arr) do if type(it) == "table" then table.insert(out, normalize(it)) end end
    return out
end

local function fetchScripts(mode, query)
    local res
    if query and query ~= "" then
        res = decodeScripts(httpGet(BASE .. "/api/script/search?q=" .. HttpService:UrlEncode(query) .. "&max=20"))
    elseif mode == "Trending" then
        res = decodeScripts(httpGet(BASE .. "/api/script/trending"))
    elseif mode == "Best" then
        res = {}
        for page = 1, 2 do
            local part = decodeScripts(httpGet(BASE .. "/api/script/fetch?page=" .. page .. "&max=20"))
            if part then for _, s in ipairs(part) do table.insert(res, s) end end
        end
        table.sort(res, function(a, b) return (a.views + a.likes * 10) > (b.views + b.likes * 10) end)
        if #res > 20 then for i = #res, 21, -1 do res[i] = nil end end
        if #res == 0 then res = nil end
    else
        res = decodeScripts(httpGet(BASE .. "/api/script/fetch?page=1&max=20"))
    end
    if not res or #res == 0 then return MOCK, true end
    return res, false
end

-- Thumbnail download (needs executor file functions; otherwise a symbol placeholder stays visible)
local function loadThumb(img, placeholder, rel)
    if not rel or not (writefile and getcustomasset) then return end
    task.spawn(function()
        pcall(function()
            local url = rel:sub(1, 4) == "http" and rel or (BASE .. rel)
            local name = "silo_" .. (url:sub(-18):gsub("%W", "_")) .. ".png"
            local body = httpGet(url)
            if not body then return end
            writefile(name, body)
            img.ImageTransparency = 0; img.ImageColor3 = Color3.new(1, 1, 1)
            img.Image = getcustomasset(name)
            placeholder.Visible = false
        end)
    end)
end

local function runScript(code)
    if not code or code == "" then toast("This entry has no script body", "bad") return end
    local fn, err = loadstring(code)
    if not fn then toast("Compile error: " .. toastErr(err), "bad") return end
    local ok, e = pcall(fn)
    if ok then toast("Script executed", "good") else toast("Runtime error: " .. toastErr(e), "bad") end
end
local function copyText(txt)
    local c = setclipboard or toclipboard or (Clipboard and Clipboard.set)
    if c and txt then pcall(c, txt) toast("Copied to clipboard", "good") else toast("Clipboard not supported", "bad") end
end

local function badge(parent, text, col, order, iconName)
    local f = New("Frame", {Parent = parent, Size = UDim2.fromOffset(0, 20), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = col,
        BackgroundTransparency = 0.8, BorderSizePixel = 0, LayoutOrder = order})
    New("UICorner", {Parent = f, CornerRadius = UDim.new(0, 8)})
    New("UIStroke", {Parent = f, Color = col, Thickness = 1, Transparency = 0.4})
    New("UIPadding", {Parent = f, PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 8)})
    list(f, 4, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center)
    local ic = drawIcon(f, iconName or "Verified", 12, col)
    ic.LayoutOrder = 1
    New("TextLabel", {Parent = f, BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 20), AutomaticSize = Enum.AutomaticSize.X, Text = text,
        TextSize = 10, Font = Enum.Font.GothamBold, TextColor3 = col, LayoutOrder = 2})
    return f
end

local function thumbFrame(parent, size, pos)
    local bg = New("Frame", {Parent = parent, Size = size, Position = pos, BorderSizePixel = 0, BackgroundColor3 = WHITE})
    corner(bg, "s")
    local g = New("UIGradient", {Parent = bg, Rotation = 45})
    style(bg, function() g.Color = ColorSequence.new(Accent:Lerp(T.card, 0.6), T.card:Lerp(T.bg, 0.35)) end)
    local th = New("ImageLabel", {Parent = parent, Size = size, Position = pos, BackgroundTransparency = 1, BorderSizePixel = 0, ScaleType = Enum.ScaleType.Crop,
        ImageColor3 = WHITE, ImageTransparency = 0, ZIndex = 3})
    corner(th, "s")
    th.Changed:Connect(function(prop)
        if prop == "Image" and th.Image ~= "" then
            bg.Visible = false -- hide the tinted backing so nothing darkens the picture
            th.ImageColor3 = WHITE; th.ImageTransparency = 0; th.BackgroundTransparency = 1
        end
    end)
    return th
end

local function scriptCard(parent, d, compact)
    local c = card(parent, UDim2.new(1, 0, 0, compact and 50 or 78))
    c.Active = false
    local x = 8
    if not compact then
        local th = thumbFrame(c, UDim2.fromOffset(62, 62), UDim2.fromOffset(8, 8))
        local ph = drawIcon(th, "Game", 28, "sub", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5)})
        loadThumb(th, ph, d.img)
        x = 78
    end
    local nameW = compact and -(x + 84) or -(x + 8)
    label(c, d.title, compact and 12 or 13, "text", true, {Position = UDim2.fromOffset(x, compact and 5 or 7), Size = UDim2.new(1, nameW, 0, 18)})
    local row = New("Frame", {Parent = c, BackgroundTransparency = 1, Position = UDim2.fromOffset(x, compact and 27 or 29), Size = UDim2.new(1, nameW, 0, 18)})
    list(row, 5, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center)
    if d.verified then
        badge(row, "Verified", C3(29, 161, 242), 1, "Verified")
    end
    if d.key then badge(row, "Key System", BAD, 2, "Key") else badge(row, "Keyless", GOOD, 2, "Keyless") end
    if not compact then
        local meta = New("Frame", {Parent = c, BackgroundTransparency = 1, Position = UDim2.fromOffset(x, 56), Size = UDim2.new(1, -(x + 170), 0, 14)})
        list(meta, 4, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center)
        local mi = drawIcon(meta, "Game", 12, "sub"); mi.LayoutOrder = 1
        local gl = label(meta, d.game, 10, "sub", false, {Size = UDim2.fromOffset(0, 14), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2})
        New("UISizeConstraint", {Parent = gl, MaxSize = Vector2.new(150, 14)})
        local vi = drawIcon(meta, "Eye", 12, "sub"); vi.LayoutOrder = 3
        label(meta, tostring(d.views), 10, "sub", false, {Size = UDim2.fromOffset(0, 14), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 4})
        textIconButton(c, "Play", "Execute", UDim2.fromOffset(84, 26), function() runScript(d.code) end, true, {AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -84, 1, -7)})
        textIconButton(c, "Copy", "Copy", UDim2.fromOffset(68, 26), function() copyText(d.code) end, false, {AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -8, 1, -7)})
    else
        iconButton(c, "Play", UDim2.fromOffset(34, 28), function() runScript(d.code) end, true, 14, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -46, 0.5, 0)})
        iconButton(c, "Copy", UDim2.fromOffset(34, 28), function() copyText(d.code) end, false, 14, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0)})
    end
    return c
end

local function scriptTile(parent, d, w, h)
    local c = card(parent, UDim2.fromOffset(w, h))
    c.Active = false
    local thH = math.floor(h * 0.42)
    local th = thumbFrame(c, UDim2.fromOffset(w - 12, thH), UDim2.fromOffset(6, 6))
    local ph = drawIcon(th, "Game", 26, "sub", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5)})
    loadThumb(th, ph, d.img)
    label(c, d.title, 12, "text", true, {Position = UDim2.fromOffset(8, thH + 10), Size = UDim2.new(1, -16, 0, 16)})
    local row = New("Frame", {Parent = c, BackgroundTransparency = 1, Position = UDim2.fromOffset(8, thH + 30), Size = UDim2.new(1, -16, 0, 20)})
    list(row, 4, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center)
    if d.verified then badge(row, "Verified", C3(29, 161, 242), 1, "Verified") end
    if d.key then badge(row, "Key System", BAD, 2, "Key") else badge(row, "Keyless", GOOD, 2, "Keyless") end
    textIconButton(c, "Play", "Execute", UDim2.new(1, -54, 0, 26), function() runScript(d.code) end, true, {AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 6, 1, -6)})
    iconButton(c, "Copy", UDim2.fromOffset(34, 26), function() copyText(d.code) end, false, 14, {AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -6, 1, -6)})
    return c
end

local function fillScripts(scroll, status, mode, query, compact)
    local token = {}
    scroll:SetAttribute("tok", (scroll:GetAttribute("tok") or 0) + 1)
    local mine = scroll:GetAttribute("tok")
    for _, c in ipairs(scroll:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
    status.Text = "Loading..."
    task.spawn(function()
        local items, mocked = fetchScripts(mode, query)
        if scroll:GetAttribute("tok") ~= mine then return end
        status.Text = mocked and "HTTP unavailable - showing sample entries" or ""
        for i, d in ipairs(items) do
            local c = scriptCard(scroll, d, compact)
            c.LayoutOrder = i
            if i % 5 == 0 then task.wait() end
        end
    end)
end

-- Cloud page (Arceus-style: header, filters, featured carousel, category strip, list)
do
    local cloud = pages.Cloud
    local sc = New("ScrollingFrame", {Parent = cloud, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ScrollBarThickness = 3,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y})
    list(sc, 8); pad(sc, 12)
    local function row(h, order) return New("Frame", {Parent = sc, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, h), LayoutOrder = order}) end

    -- header
    local sub = row(26, 1)
    drawIcon(sub, "Cloud", 22, "text", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0)})
    label(sub, "Cloud Scripts", 15, "text", true, {Position = UDim2.fromOffset(30, 0), Size = UDim2.new(0.5, 0, 0, 26), TextYAlignment = Enum.TextYAlignment.Center})
    local pw = New("Frame", {Parent = sub, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X})
    list(pw, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)
    label(pw, "Powered by ScriptBlox", 11, "sub", false, {Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 1})
    local sbLogo = New("Frame", {Parent = pw, Size = UDim2.fromOffset(26, 26), BorderSizePixel = 0, LayoutOrder = 2})
    accentBG(sbLogo); corner(sbLogo, "s")
    drawIcon(sbLogo, "ScriptBlox", 18, WHITE, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5)})

    -- filter + search row
    local bar = row(28, 2)
    list(bar, 6, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center)
    local mode, chip = "Best", "All"
    local items, mocked = nil, false
    local loadTok, renderTok = 0, 0
    local filterBtns, chipBtns = {}, {}
    local search, status, featScroll, listHolder, catLabel
    local render, reload

    for _, m in ipairs({"Best", "Trending", "Latest"}) do
        local b, setA = pill(bar, m, function()
            mode = m
            for n, f in pairs(filterBtns) do f(n == m) end
            reload()
        end)
        b.Size = UDim2.fromOffset(78, 26)
        filterBtns[m] = setA
    end
    filterBtns.Best(true)
    search = textbox(bar, "", UDim2.new(1, -250, 0, 26), {PlaceholderText = "Search scripts...", TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 10})
    New("UIPadding", {Parent = search, PaddingLeft = UDim.new(0, 28)})
    drawIcon(search, "Search", 14, "sub", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -20, 0.5, 0)})
    search.FocusLost:Connect(function(enter) if enter then reload() end end)

    status = label(sc, "", 11, "sub", false, {Size = UDim2.new(1, 0, 0, 14), LayoutOrder = 3})

    -- featured horizontal carousel
    local featWrap = row(164, 4)
    featScroll = New("ScrollingFrame", {Parent = featWrap, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ScrollBarThickness = 3,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X})
    list(featScroll, 8, Enum.FillDirection.Horizontal)

    -- category label + chips
    local strip = row(28, 5)
    catLabel = label(strip, "All", 15, "text", true, {Size = UDim2.new(0, 120, 1, 0), TextYAlignment = Enum.TextYAlignment.Center})
    local chips = New("Frame", {Parent = strip, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X})
    list(chips, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)
    for _, cn in ipairs({"All", "Verified", "Keyless", "Universal"}) do
        local b, setA = pill(chips, cn, function()
            chip = cn
            for n, f in pairs(chipBtns) do f(n == cn) end
            render()
        end)
        b.Size = UDim2.fromOffset(76, 26)
        chipBtns[cn] = setA
    end
    chipBtns.All(true)

    -- matching scripts list
    listHolder = New("Frame", {Parent = sc, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 6})
    listHolder:SetAttribute("NoI18N", true)
    featScroll:SetAttribute("NoI18N", true)
    list(listHolder, 6)

    local function matches(d)
        if chip == "Verified" then return d.verified end
        if chip == "Keyless" then return not d.key end
        if chip == "Universal" then return tostring(d.game):lower():find("universal") ~= nil end
        return true
    end
    render = function()
        renderTok += 1
        local rt = renderTok
        for _, ch in ipairs(featScroll:GetChildren()) do if ch:IsA("GuiObject") then ch:Destroy() end end
        for _, ch in ipairs(listHolder:GetChildren()) do if ch:IsA("GuiObject") then ch:Destroy() end end
        catLabel.Text = chip
        if not items then return end
        local shown = {}
        for _, d in ipairs(items) do if matches(d) then shown[#shown + 1] = d end end
        status.Text = (#shown == 0) and "No scripts match this filter" or (mocked and "HTTP unavailable - showing sample entries" or "")
        for i, d in ipairs(shown) do
            if i <= 8 then scriptTile(featScroll, d, 250, 156).LayoutOrder = i end
        end
        for i, d in ipairs(shown) do
            if renderTok ~= rt then return end
            scriptCard(listHolder, d, false).LayoutOrder = i
            if i % 4 == 0 then task.wait() end
        end
    end
    reload = function()
        loadTok += 1
        local mine = loadTok
        status.Text = "Loading..."
        task.spawn(function()
            local res, m = fetchScripts(mode, search.Text)
            if mine ~= loadTok then return end
            items, mocked = res, m
            render()
        end)
    end

    local loaded = false
    local oldShow = showPage
    showPage = function(n)
        oldShow(n)
        if n == "Cloud" and not loaded then loaded = true; reload() end
    end
end

------------------------------------------------------------------------
-- 6. HOME
------------------------------------------------------------------------
local profileThumb
local function buildHome()
    local home = pages.Home
    pad(home, 12)
    local left = New("Frame", {Parent = home, BackgroundTransparency = 1, Size = UDim2.new(0, 262, 1, 0)})
    local right = New("ScrollingFrame", {Parent = home, BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(272, 0), Size = UDim2.new(1, -272, 1, 0),
        ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y})
    list(right, 8)
    local function sec(h, order) return New("Frame", {Parent = right, BackgroundTransparency = 1, Size = UDim2.new(1, -8, 0, h), LayoutOrder = order}) end

    ---------------- Left: Gravity / Jump / Speed columns ----------------
    local cols = New("Frame", {Parent = left, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -38)})
    New("UIGridLayout", {Parent = cols, CellSize = UDim2.new(1 / 3, -7, 1, 0), CellPadding = UDim2.fromOffset(10, 0), SortOrder = Enum.SortOrder.LayoutOrder})

    local touched, resetters, statObj = {}, {}, {}
    local lockOn = false

    local function applyStat(name, v)
        if name == "Jump" then
            local h = hum()
            if h then
                if h.UseJumpPower then h.JumpPower = v
                else h.JumpHeight = (v * v) / (2 * math.max(Workspace.Gravity, 1)) end
            end
        elseif name == "Gravity" then
            Workspace.Gravity = v
            -- keep the same take-off velocity when gravity changes (only matters for JumpHeight games)
            if touched.Jump then applyStat("Jump", touched.Jump) end
        else
            local h = hum()
            if h then h.WalkSpeed = v end
        end
    end

    local STATS = {
        {key = "Gravity", icon = "Gravity", title = "Gravity", unit = "studs/s^2", min = 0, max = 500, curve = 1, step = 10},
        {key = "Jump", icon = "Jump", title = "Jump", unit = "power", min = 0, max = 300, curve = 2, step = 5},
        {key = "Speed", icon = "Speed", title = "Speed", unit = "studs/s", min = 0, max = 300, curve = 2, step = 2},
    }

    local function statColumn(def, initial, order)
        local key, min, max, curve = def.key, def.min, def.max, def.curve
        local c = card(cols, nil, {LayoutOrder = order})
        local cur = initial

        -- non-linear mapping: low values get finer control (Speed 16 and Jump 50 are easy to hit)
        local function toFrac(v) return math.clamp((v - min) / math.max(max - min, 1), 0, 1) ^ (1 / curve) end
        local function fromFrac(f) return min + (max - min) * (math.clamp(f, 0, 1) ^ curve) end

        -- icon badge + title
        local badge = New("Frame", {Parent = c, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(30, 30), BorderSizePixel = 0})
        New("UICorner", {Parent = badge, CornerRadius = UDim.new(1, 0)})
        local bst = New("UIStroke", {Parent = badge, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
        style(badge, function() badge.BackgroundColor3 = Accent; badge.BackgroundTransparency = 0.8; bst.Color = Accent; bst.Transparency = 0.3 end)
        drawIcon(badge, def.icon, 18, "accent", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5)})
        label(c, string.upper(def.title), 10, "sub", true, {Position = UDim2.fromOffset(0, 42), Size = UDim2.new(1, 0, 0, 14), TextXAlignment = Enum.TextXAlignment.Center})

        -- big value box + unit
        local box = New("TextBox", {Parent = c, Position = UDim2.fromOffset(7, 58), Size = UDim2.new(1, -14, 0, 26), Text = tostring(initial), TextSize = 15,
            ClearTextOnFocus = false, BorderSizePixel = 0, PlaceholderText = "", TextXAlignment = Enum.TextXAlignment.Center})
        corner(box, "s"); paintBG(box, "input")
        style(box, function() box.TextColor3 = T.text; box.Font = fontB() end)
        local unitL = New("TextLabel", {Parent = c, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 87), Size = UDim2.new(1, 0, 0, 12), Text = def.unit, TextSize = 9})
        style(unitL, function() unitL.Font = fontR(); unitL.TextColor3 = (cur ~= initial) and Accent or T.sub end)

        -- track area
        local wrap = New("Frame", {Parent = c, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 106), Size = UDim2.new(1, 0, 1, -178)})
        local track = New("Frame", {Parent = wrap, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(0, 20, 1, 0), BorderSizePixel = 0, ClipsDescendants = true})
        paintBG(track, "input"); corner(track, "p"); stroke(track)
        local fill = New("Frame", {Parent = track, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0), BorderSizePixel = 0})
        local fg = New("UIGradient", {Parent = fill, Rotation = 90})
        corner(fill, "p")
        style(fill, function()
            fill.BackgroundColor3 = WHITE
            fg.Color = ColorSequence.new(Accent:Lerp(WHITE, 0.45), Accent)
        end)

        -- ruler ticks on both sides of the track
        for t = 0, 4 do
            for side = -1, 1, 2 do
                local tk = New("Frame", {Parent = wrap, BorderSizePixel = 0, AnchorPoint = Vector2.new(side < 0 and 1 or 0, 0.5),
                    Position = UDim2.new(0.5, side * 16, t / 4, 0), Size = UDim2.fromOffset((t % 2 == 0) and 8 or 5, 1)})
                style(tk, function() tk.BackgroundColor3 = T.sub; tk.BackgroundTransparency = 0.45 end)
            end
        end

        -- default marker + handle
        local mark = New("Frame", {Parent = wrap, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 1 - toFrac(initial), 0), Size = UDim2.fromOffset(30, 2), ZIndex = 2})
        style(mark, function() mark.BackgroundColor3 = T.text; mark.BackgroundTransparency = 0.55 end)
        local knob = New("Frame", {Parent = wrap, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(34, 14), BackgroundColor3 = WHITE, ZIndex = 4})
        New("UICorner", {Parent = knob, CornerRadius = UDim.new(1, 0)})
        local ks = New("UIStroke", {Parent = knob, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
        style(ks, function() ks.Color = Accent end)
        local grip = New("Frame", {Parent = knob, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(12, 2), BorderSizePixel = 0, ZIndex = 5})
        New("UICorner", {Parent = grip, CornerRadius = UDim.new(1, 0)})
        style(grip, function() grip.BackgroundColor3 = Accent end)
        local hit = New("TextButton", {Parent = wrap, BackgroundTransparency = 1, Text = "", Position = UDim2.fromOffset(0, -10), Size = UDim2.new(1, 0, 1, 20), ZIndex = 6})

        local function render(instant)
            local f = toFrac(cur)
            if instant then
                fill.Size = UDim2.fromScale(1, f)
                knob.Position = UDim2.new(0.5, 0, 1 - f, 0)
            else
                tw(fill, {Size = UDim2.fromScale(1, f)}, 0.08)
                tw(knob, {Position = UDim2.new(0.5, 0, 1 - f, 0)}, 0.08)
            end
            box.Text = tostring(cur)
            unitL.TextColor3 = (cur ~= initial) and Accent or T.sub
        end
        local function setValue(v, instant)
            cur = math.clamp(math.floor(v + 0.5), 0, 10000)
            touched[key] = cur
            render(instant)
            applyStat(key, cur)
        end

        -- fine-tune + reset
        local br = New("Frame", {Parent = c, BackgroundTransparency = 1, Position = UDim2.new(0, 7, 1, -66), Size = UDim2.new(1, -14, 0, 24)})
        list(br, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
        local minus = button(br, "-", UDim2.new(0.5, -3, 1, 0), function() setValue(cur - def.step) end)
        local plus = button(br, "+", UDim2.new(0.5, -3, 1, 0), function() setValue(cur + def.step) end)
        minus.TextSize = 16; plus.TextSize = 16
        local rb = button(c, "Reset", UDim2.new(1, -14, 0, 22), function() setValue(initial) end, false, {Position = UDim2.new(0, 7, 1, -32)})
        rb.TextSize = 11

        local dragging = false
        local function fromY(y)
            local top, sz = track.AbsolutePosition.Y, track.AbsoluteSize.Y
            setValue(fromFrac(1 - math.clamp((y - top) / math.max(sz, 1), 0, 1)), true)
        end
        connect(hit.InputBegan, function(i)
            if i.UserInputType == MB1 or i.UserInputType == TOUCH then dragging = true; fromY(i.Position.Y) end
        end)
        connect(UIS.InputChanged, function(i)
            if dragging and (i.UserInputType == MMOVE or i.UserInputType == TOUCH) then fromY(i.Position.Y) end
        end)
        connect(UIS.InputEnded, function(i)
            if i.UserInputType == MB1 or i.UserInputType == TOUCH then dragging = false end
        end)
        box.FocusLost:Connect(function()
            local n = tonumber(box.Text)
            if n then setValue(n) else box.Text = tostring(cur) end
        end)

        render(true)
        statObj[key] = {Set = function(v) setValue(v) end, Get = function() return cur end}
        table.insert(resetters, function() setValue(initial) end)
    end

    local h0 = hum()
    statColumn(STATS[1], math.floor(Workspace.Gravity + 0.5), 1)
    statColumn(STATS[2], math.floor(h0 and h0.JumpPower or 50), 2)
    statColumn(STATS[3], math.floor(h0 and h0.WalkSpeed or 16), 3)
    table.insert(charHooks, function() for k, v in pairs(touched) do if k ~= "Gravity" then applyStat(k, v) end end end)
    table.insert(unloadHooks, function() for _, r in ipairs(resetters) do pcall(r) end end)

    -- Lock: re-applies your values every frame so games can't reset them
    local function lockStep()
        local h = hum()
        if touched.Gravity and Workspace.Gravity ~= touched.Gravity then Workspace.Gravity = touched.Gravity end
        if not h then return end
        if touched.Speed and h.WalkSpeed ~= touched.Speed then h.WalkSpeed = touched.Speed end
        if touched.Jump then
            if h.UseJumpPower then
                if h.JumpPower ~= touched.Jump then h.JumpPower = touched.Jump end
            else
                local jh = (touched.Jump * touched.Jump) / (2 * math.max(Workspace.Gravity, 1))
                if math.abs(h.JumpHeight - jh) > 0.01 then h.JumpHeight = jh end
            end
        end
    end
    local lockBtn, setLockVis
    local function setLock(v)
        lockOn = v
        setLockVis(v)
        if v then loop("statlock", RunService.Heartbeat, lockStep) else unloop("statlock") end
        toast(v and "Stats locked - games can't reset them" or "Stats unlocked", v and "good" or nil, 1.4)
    end
    lockBtn, setLockVis = pill(left, "Lock", function() setLock(not lockOn) end)
    lockBtn.AnchorPoint = Vector2.new(0, 1); lockBtn.Position = UDim2.new(0, 0, 1, 0); lockBtn.Size = UDim2.new(0.5, -4, 0, 28)
    textIconButton(left, "Respawn", "Reset all", UDim2.new(0.5, -4, 0, 28), function()
        for _, r in ipairs(resetters) do r() end
        toast("Stats reset", "good", 1.2)
    end, false, {AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 0, 1, 0)})

    ---------------- Right 1: profile + SILO Hub ----------------
    local topRow = sec(92, 1)
    local prof = card(topRow, UDim2.new(0.62, -4, 1, 0))
    profileThumb = New("ImageLabel", {Parent = prof, Size = UDim2.fromOffset(62, 62), Position = UDim2.fromOffset(12, 15), BorderSizePixel = 0, BackgroundTransparency = 0})
    paintBG(profileThumb, "input")
    New("UICorner", {Parent = profileThumb, CornerRadius = UDim.new(1, 0)})
    local pst = New("UIStroke", {Parent = profileThumb, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
    style(pst, function() pst.Color = Accent; pst.Transparency = 0.1 end)
    do -- avatar frames (tap the avatar to cycle, or pick one in Settings) + time-of-day greeting
        local AVATAR_FRAMES = {
            {"None"}, {"Theme"},
            {"Gold", c1 = Color3.fromRGB(255, 215, 0), c2 = Color3.fromRGB(255, 140, 0)},
            {"Silver", c1 = Color3.fromRGB(235, 235, 245), c2 = Color3.fromRGB(125, 125, 135)},
            {"Neon Cyan", c1 = Color3.fromRGB(0, 229, 255), c2 = Color3.fromRGB(150, 90, 255)},
            {"Fire", c1 = Color3.fromRGB(255, 210, 60), c2 = Color3.fromRGB(255, 60, 20)},
            {"Ice", c1 = Color3.fromRGB(210, 242, 255), c2 = Color3.fromRGB(60, 140, 255)},
            {"Matrix", c1 = Color3.fromRGB(0, 255, 95), c2 = Color3.fromRGB(0, 110, 50)},
            {"Blood Red", c1 = Color3.fromRGB(255, 70, 70), c2 = Color3.fromRGB(120, 0, 20)},
            {"Galaxy", c1 = Color3.fromRGB(165, 95, 255), c2 = Color3.fromRGB(40, 80, 255)},
            {"Sakura", c1 = Color3.fromRGB(255, 175, 215), c2 = Color3.fromRGB(230, 70, 140)},
            {"Emerald", c1 = Color3.fromRGB(120, 255, 180), c2 = Color3.fromRGB(0, 140, 90)},
            {"Spin Gold", c1 = Color3.fromRGB(255, 230, 120), c2 = Color3.fromRGB(190, 120, 0), spin = true},
            {"Spin Neon", c1 = Color3.fromRGB(0, 229, 255), c2 = Color3.fromRGB(255, 45, 110), spin = true},
            {"Rainbow", rainbow = true},
            {"Pulse", c1 = Color3.fromRGB(245, 245, 245), c2 = Color3.fromRGB(110, 110, 118), pulse = true},
            {"Dual Ring", c1 = Color3.fromRGB(245, 245, 245), c2 = Color3.fromRGB(110, 110, 118), dual = true},
        }
        Config.AVATAR_FRAMES = AVATAR_FRAMES
        local RAINBOW_SEQ = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 60, 60)),
            ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 220, 60)),
            ColorSequenceKeypoint.new(0.66, Color3.fromRGB(60, 200, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 60, 60)),
        })
        local frameRing = New("Frame", {Parent = prof, BackgroundTransparency = 1, Position = UDim2.fromOffset(7, 10), Size = UDim2.fromOffset(72, 72), ZIndex = 2})
        New("UICorner", {Parent = frameRing, CornerRadius = UDim.new(1, 0)})
        local frameStroke = New("UIStroke", {Parent = frameRing, Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
        local frameGrad = New("UIGradient", {Parent = frameStroke, Rotation = 0})
        local frameRing2 = New("Frame", {Parent = prof, BackgroundTransparency = 1, Position = UDim2.fromOffset(3, 6), Size = UDim2.fromOffset(80, 80), ZIndex = 2, Visible = false})
        New("UICorner", {Parent = frameRing2, CornerRadius = UDim.new(1, 0)})
        New("UIStroke", {Parent = frameRing2, Thickness = 1.5, Color = WHITE, Transparency = 0.2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})

        local curFrame, frameTween
        local function applyFrame(f)
            curFrame = f
            if frameTween then frameTween:Cancel(); frameTween = nil end
            frameRing.Visible = f[1] ~= "None"
            frameRing2.Visible = f.dual == true
            frameStroke.Thickness = 3
            frameStroke.Transparency = 0
            frameGrad.Rotation = 0
            if f.rainbow then frameGrad.Color = RAINBOW_SEQ
            elseif f.c1 then frameGrad.Color = ColorSequence.new(f.c1, f.c2)
            else frameGrad.Color = ColorSequence.new(Accent, T.accent2 or Accent) end
            if f.spin or f.rainbow then
                frameTween = TweenService:Create(frameGrad, TweenInfo.new(3, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1), {Rotation = 360})
            elseif f.pulse then
                frameTween = TweenService:Create(frameStroke, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {Transparency = 0.75})
            end
            if frameTween then frameTween:Play() end
        end
        style(frameStroke, function()
            if curFrame and curFrame[1] == "Theme" then frameGrad.Color = ColorSequence.new(Accent, T.accent2 or Accent) end
        end)
        local function frameNamed(n)
            for _, f in ipairs(AVATAR_FRAMES) do if f[1] == n then return f end end
            return AVATAR_FRAMES[1]
        end
        Config.setAvatarFrame = function(n)
            local f = frameNamed(n)
            Config.AvatarFrame = f[1]
            applyFrame(f)
        end
        Config.setAvatarFrame(Config.AvatarFrame or "None")

        local avBtn = New("TextButton", {Parent = prof, BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
            Position = UDim2.fromOffset(7, 10), Size = UDim2.fromOffset(72, 72), ZIndex = 3})
        avBtn.MouseButton1Click:Connect(function()
            local idx = 1
            for i, f in ipairs(AVATAR_FRAMES) do if f[1] == Config.AvatarFrame then idx = i end end
            local nxt = AVATAR_FRAMES[idx % #AVATAR_FRAMES + 1]
            Config.setAvatarFrame(nxt[1])
            toast("Avatar frame: " .. nxt[1], "good", 1.2)
        end)

        local function greetingNow()
            local hr = tonumber(os.date("%H")) or 12
            local key = "Night"
            if hr >= 5 and hr < 12 then key = "Morning"
            elseif hr >= 12 and hr < 18 then key = "Afternoon"
            elseif hr >= 18 and hr < 22 then key = "Evening" end
            local g = Config.Greeting[key] or ""
            return (g:gsub("{name}", function() return LP.DisplayName end))
        end
        local greetL = label(prof, greetingNow(), 11, "sub", false, {Position = UDim2.fromOffset(86, 12), Size = UDim2.new(1, -94, 0, 14)})
        Config.refreshGreeting = function() greetL.Text = T.xmas and "Merry Christmas" or greetingNow() end
        style(greetL, function() Config.refreshGreeting() end)
        task.spawn(function()
            while greetL.Parent do
                task.wait(60)
                if greetL.Parent then Config.refreshGreeting() end
            end
        end)
    end
    label(prof, LP.DisplayName, 17, "text", true, {Position = UDim2.fromOffset(86, 26), Size = UDim2.new(1, -94, 0, 22)})
    label(prof, "@" .. LP.Name .. "  |  " .. LP.AccountAge .. " days", 10, "sub", false, {Position = UDim2.fromOffset(86, 49), Size = UDim2.new(1, -94, 0, 14)})
    local gameL = label(prof, "", 10, "sub", false, {Position = UDim2.fromOffset(86, 65), Size = UDim2.new(1, -94, 0, 14)})
    task.spawn(function()
        local ok, img = pcall(function() return Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100) end)
        if ok and img then profileThumb.Image = img end
        pcall(function()
            local info = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
            if info and info.Name then gameL.Text = "Playing: " .. info.Name end
        end)
    end)

    local hubCard = New("TextButton", {Parent = topRow, Position = UDim2.new(0.62, 4, 0, 0), Size = UDim2.new(0.38, -4, 1, 0), Text = "", AutoButtonColor = false, BorderSizePixel = 0, BackgroundColor3 = WHITE})
    corner(hubCard)
    local hg = New("UIGradient", {Parent = hubCard, Rotation = 35})
    local hs = New("UIStroke", {Parent = hubCard, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
    style(hubCard, function()
        hubCard.BackgroundColor3 = WHITE; hubCard.BackgroundTransparency = 0
        hg.Color = ColorSequence.new(Accent, T.accent2 or Accent:Lerp(Color3.new(0, 0, 0), 0.5))
        hs.Color = Accent:Lerp(WHITE, 0.4); hs.Transparency = 0.3
    end)
    local hcLogo = New("ImageLabel", {Parent = hubCard, BackgroundTransparency = 1, BorderSizePixel = 0, Image = LOGO, Size = UDim2.fromOffset(40, 40),
        AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 9), ScaleType = Enum.ScaleType.Fit})
    table.insert(logoLabels, hcLogo)
    if logoContent then pcall(function() hcLogo.ImageContent = logoContent end) end
    style(hcLogo, function() hcLogo.ImageColor3 = WHITE end)
    New("TextLabel", {Parent = hubCard, BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, 52), Size = UDim2.new(1, 0, 0, 18), Text = "SILO Hub", TextSize = 14,
        Font = Enum.Font.GothamBold, TextColor3 = WHITE})
    New("TextLabel", {Parent = hubCard, BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, 70), Size = UDim2.new(1, 0, 0, 14), Text = string.format("%d features  >", featureCount), TextSize = 10,
        Font = Enum.Font.GothamMedium, TextColor3 = WHITE, TextTransparency = 0.15})
    hubCard.MouseEnter:Connect(function() tw(hs, {Thickness = 2.5}, 0.12) end)
    hubCard.MouseLeave:Connect(function() tw(hs, {Thickness = 1}, 0.12) end)
    hubCard.MouseButton1Click:Connect(function() showPage("Hub") end)

    ---------------- Right 0: SILO GAMES card (opens the Games page), styled like the SILO Hub card ----------------
    do
        local gHolder = sec(84, 0)
        local gCard = New("TextButton", {Parent = gHolder, Size = UDim2.fromScale(1, 1), Text = "", AutoButtonColor = false,
            BorderSizePixel = 0, BackgroundColor3 = WHITE})
        corner(gCard)
        local gGrad = New("UIGradient", {Parent = gCard, Rotation = 35})
        local gStroke = New("UIStroke", {Parent = gCard, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
        style(gCard, function()
            gCard.BackgroundColor3 = WHITE; gCard.BackgroundTransparency = 0
            gGrad.Color = ColorSequence.new(Accent, T.accent2 or Accent:Lerp(Color3.new(0, 0, 0), 0.5))
            gStroke.Color = Accent:Lerp(WHITE, 0.4); gStroke.Transparency = 0.3
        end)
        local gLogo = New("ImageLabel", {Parent = gCard, BackgroundTransparency = 1, BorderSizePixel = 0, Image = LOGO,
            Size = UDim2.fromOffset(48, 48), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 16, 0.5, 0), ScaleType = Enum.ScaleType.Fit})
        table.insert(logoLabels, gLogo)
        if logoContent then pcall(function() gLogo.ImageContent = logoContent end) end
        style(gLogo, function() gLogo.ImageColor3 = WHITE end)
        New("TextLabel", {Parent = gCard, BackgroundTransparency = 1, Position = UDim2.new(0, 76, 0.5, -15), Size = UDim2.new(1, -90, 0, 30),
            Text = "SILO GAMES", TextSize = 20, Font = Enum.Font.GothamBold, TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Left})
        local gBtn = New("TextButton", {Parent = gCard, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = "", AutoButtonColor = false, ZIndex = 3})
        gBtn.MouseButton1Click:Connect(function() showPage("Games") end)
    end

    ---------------- Right 2: live stats strip ----------------
    local strip = sec(34, 2)
    New("UIGridLayout", {Parent = strip, CellSize = UDim2.new(0.25, -6, 1, 0), CellPadding = UDim2.fromOffset(8, 0), SortOrder = Enum.SortOrder.LayoutOrder})
    local function chip(iconName, order)
        local c = card(strip, nil, {LayoutOrder = order})
        drawIcon(c, iconName, 14, "accent", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 7, 0.5, 0)})
        return label(c, "--", 11, "text", true, {Position = UDim2.fromOffset(26, 0), Size = UDim2.new(1, -30, 1, 0), TextYAlignment = Enum.TextYAlignment.Center})
    end
    local fpsL, pingL, plrL, timeL = chip("Speed", 1), chip("Server", 2), chip("User", 3), chip("AFK", 4)

    ---------------- Right 3: movement presets ----------------
    local prow = sec(28, 3)
    New("UIGridLayout", {Parent = prow, CellSize = UDim2.new(0.2, -5, 1, 0), CellPadding = UDim2.fromOffset(6, 0), SortOrder = Enum.SortOrder.LayoutOrder})
    local PRE = {
        {"Default", nil},
        {"Moon", {Gravity = 60, Jump = 60, Speed = 20}},
        {"Sprint", {Speed = 50}},
        {"Ninja", {Gravity = 120, Jump = 90, Speed = 40}},
        {"Super", {Gravity = 100, Jump = 120, Speed = 80}},
    }
    for idx, p in ipairs(PRE) do
        local pb = pill(prow, p[1], function()
            for _, r in ipairs(resetters) do r() end
            if p[2] then for k, v in pairs(p[2]) do statObj[k].Set(v) end end
            toast("Preset: " .. p[1], "good", 1.2)
        end)
        pb.LayoutOrder = idx
    end

    ---------------- Right 4: quick toggles (12) ----------------
    local qrow = sec(124, 4)
    New("UIGridLayout", {Parent = qrow, CellSize = UDim2.new(1 / 6, -8, 0, 58), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder})
    local QUICK = {
        {"fly", "Fly", "Fly"}, {"noclip", "Noclip", "Noclip"}, {"infjump", "InfJump", "Inf Jump"}, {"bhop", "Sprint", "Bhop"}, {"glide", "Feather", "Glide"}, {"antifling", "Shield", "NoFling"},
        {"fullbright", "Fullbright", "Bright"}, {"chams", "Chams", "Chams"}, {"boxesp", "Box", "Box ESP"}, {"tags", "Tags", "Tags"}, {"clicktp", "ClickTP", "Click TP"}, {"antiafk", "AFK", "Anti-AFK"},
    }
    local qstate, qpaint = {}, {}
    for idx, q in ipairs(QUICK) do
        local key, ic, name = q[1], q[2], q[3]
        local tile = New("TextButton", {Parent = qrow, Text = "", AutoButtonColor = false, BorderSizePixel = 0, LayoutOrder = idx})
        corner(tile); stroke(tile)
        local _, ip = drawIcon(tile, ic, 20, function() return qstate[key] and WHITE or T.text end, {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 9)})
        local nl = New("TextLabel", {Parent = tile, BackgroundTransparency = 1, Position = UDim2.new(0, 0, 1, -19), Size = UDim2.new(1, 0, 0, 14), Text = name, TextSize = 9})
        local function paint()
            local on = qstate[key]
            tile.BackgroundColor3 = on and Accent or T.card
            tile.BackgroundTransparency = on and 0.05 or math.min(1, T.cardT * S.mult)
            nl.Font = fontB()
            nl.TextColor3 = on and WHITE or T.sub
            ip()
        end
        qpaint[key] = paint
        style(tile, paint)
        tile.MouseButton1Click:Connect(function()
            local tg = featureToggles[key]
            if tg then tg.Set(not tg.Get()) else toast(name .. " is unavailable", "bad", 1.5) end
        end)
    end

    ---------------- Right 5: festive banner ----------------
    local fb = card(sec(34, 5), UDim2.fromScale(1, 1))
    drawIcon(fb, "Snow", 18, "accent", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0)})
    local fbl = label(fb, "", 12, "text", true, {Position = UDim2.fromOffset(38, 0), Size = UDim2.new(1, -48, 1, 0), TextYAlignment = Enum.TextYAlignment.Center})
    style(fbl, function()
        local d = os.date("*t")
        local target = os.time({year = d.year, month = 12, day = 25, hour = 12})
        if os.time() > target + 43200 then target = os.time({year = d.year + 1, month = 12, day = 25, hour = 12}) end
        local days = math.floor((target - os.time()) / 86400 + 0.5)
        if d.month == 12 and d.day == 25 then fbl.Text = "Merry Christmas!"
        elseif T.xmas then fbl.Text = "Merry Christmas  -  " .. days .. " days until Christmas"
        else fbl.Text = days .. " days until Christmas" end
    end)

    ---------------- Right 6: Best Scripts carousel ----------------
    local best = card(sec(206, 6), UDim2.fromScale(1, 1))
    drawIcon(best, "Trophy", 16, "accent", {Position = UDim2.fromOffset(10, 7)})
    label(best, "Best Scripts", 12, "text", true, {Position = UDim2.fromOffset(32, 6), Size = UDim2.new(0.5, -22, 0, 18)})
    local bst = label(best, "", 10, "sub", false, {Position = UDim2.new(0.4, 0, 0, 8), Size = UDim2.new(0.6, -10, 0, 14), TextXAlignment = Enum.TextXAlignment.Right})
    local bscroll = New("ScrollingFrame", {Parent = best, BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(8, 28), Size = UDim2.new(1, -16, 1, -34),
        ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X})
    list(bscroll, 8, Enum.FillDirection.Horizontal)
    task.spawn(function()
        pcall(function()
            local list_, mocked = fetchScripts("Best", "")
            bst.Text = mocked and "sample entries" or ""
            for i = 1, math.min(8, #list_) do
                scriptTile(bscroll, list_[i], 190, 150).LayoutOrder = i
                if i % 3 == 0 then task.wait() end
            end
        end)
    end)

    ---------------- live updates ----------------
    local YELLOW = C3(240, 190, 60)
    local t0, frames, lastT = os.clock(), 0, os.clock()
    loop("homestats", RunService.RenderStepped, function()
        frames += 1
        local now = os.clock()
        if now - lastT < 0.5 then return end
        local fps = math.floor(frames / (now - lastT) + 0.5)
        frames, lastT = 0, now
        local ping = 0
        pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
        fpsL.Text = fps .. " FPS"
        fpsL.TextColor3 = fps >= 50 and GOOD or (fps >= 30 and YELLOW or BAD)
        pingL.Text = ping .. " ms"
        pingL.TextColor3 = ping <= 100 and GOOD or (ping <= 220 and YELLOW or BAD)
        plrL.Text = #Players:GetPlayers() .. "/" .. Players.MaxPlayers
        local el = math.floor(now - t0)
        timeL.Text = string.format("%d:%02d", math.floor(el / 60), el % 60)
        for key, paint in pairs(qpaint) do
            local tg = featureToggles[key]
            local on = tg and tg.Get() or false
            if qstate[key] ~= on then qstate[key] = on; paint() end
        end
    end)
end
buildHome()

------------------------------------------------------------------------
-- 7. SETTINGS
------------------------------------------------------------------------
local fpsLabel
local loadConfigFn
local function buildSettings()
    local sc = New("ScrollingFrame", {Parent = pages.Settings, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1),
        ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y})
    list(sc, 8); pad(sc, 12)

    local function section(icon, title, desc)
        local c = card(sc, UDim2.new(1, 0, 0, 0), {AutomaticSize = Enum.AutomaticSize.Y})
        pad(c, 10); list(c, 8)
        local hd = New("Frame", {Parent = c, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 22), LayoutOrder = 0})
        drawIcon(hd, icon, 18, "accent", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0)})
        label(hd, title, 14, "text", true, {Position = UDim2.fromOffset(26, 0), Size = UDim2.new(0.6, -26, 1, 0), TextYAlignment = Enum.TextYAlignment.Center})
        if desc then label(hd, desc, 10, "sub", false, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0.4, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Right, TextYAlignment = Enum.TextYAlignment.Center}) end
        return c
    end
    local function row(parent, text, order, subText)
        local r = New("Frame", {Parent = parent, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, subText and 36 or 28), LayoutOrder = order})
        label(r, text, 12, "text", false, {Size = UDim2.new(1, -130, 0, subText and 18 or 28), TextYAlignment = subText and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center})
        if subText then label(r, subText, 10, "sub", false, {Position = UDim2.fromOffset(0, 19), Size = UDim2.new(1, -130, 0, 14)}) end
        local rt = New("Frame", {Parent = r, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X})
        list(rt, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)
        return rt
    end
    local function sliderRow(parent, text, min, max, val, order, fmt, cb)
        local r = New("Frame", {Parent = parent, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40), LayoutOrder = order})
        label(r, text, 12, "text", false, {Size = UDim2.new(1, -70, 0, 18)})
        local vl = label(r, fmt(val), 11, "sub", true, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(64, 18), TextXAlignment = Enum.TextXAlignment.Right})
        local sl = slider(r, min, max, val, function(v) vl.Text = fmt(v); cb(v) end, UDim2.new(1, 0, 0, 6), UDim2.fromOffset(0, 28))
        return sl, vl
    end

    -- the HSV sliders can fire dozens of times per second; re-style at most ~16x/s
    local applyQueued = false
    local function requestApply()
        if applyQueued then return end
        applyQueued = true
        task.delay(0.06, function() applyQueued = false; applyAll() end)
    end
    local syncHSV
    local function setAccent(c) Accent = c; if syncHSV then syncHSV() end; applyAll() end
    local saveConfig -- forward
    local LANGS, LANG_BY, I18N = nil, {}, nil

    ------------------------------------------------ Language engine (online auto-translate)
    LANGS = {
        {"en", "English", "English"}, {"af", "Afrikaans", "Afrikaans"}, {"sq", "Shqip", "Albanian"}, {"am", "አማርኛ", "Amharic"},
        {"ar", "العربية", "Arabic"}, {"hy", "Հայերեն", "Armenian"}, {"az", "Azərbaycan", "Azerbaijani"}, {"eu", "Euskara", "Basque"},
        {"be", "Беларуская", "Belarusian"}, {"bn", "বাংলা", "Bengali"}, {"bs", "Bosanski", "Bosnian"}, {"bg", "Български", "Bulgarian"},
        {"ca", "Català", "Catalan"}, {"ceb", "Cebuano", "Cebuano"}, {"zh-CN", "简体中文", "Chinese (Simplified)"},
        {"zh-TW", "繁體中文", "Chinese (Traditional)"}, {"co", "Corsu", "Corsican"}, {"hr", "Hrvatski", "Croatian"},
        {"cs", "Čeština", "Czech"}, {"da", "Dansk", "Danish"}, {"nl", "Nederlands", "Dutch"}, {"eo", "Esperanto", "Esperanto"},
        {"et", "Eesti", "Estonian"}, {"tl", "Filipino", "Filipino"}, {"fi", "Suomi", "Finnish"}, {"fr", "Français", "French"},
        {"fy", "Frysk", "Frisian"}, {"gl", "Galego", "Galician"}, {"ka", "ქართული", "Georgian"}, {"de", "Deutsch", "German"},
        {"el", "Ελληνικά", "Greek"}, {"gu", "ગુજરાતી", "Gujarati"}, {"ht", "Kreyòl ayisyen", "Haitian Creole"}, {"ha", "Hausa", "Hausa"},
        {"haw", "ʻŌlelo Hawaiʻi", "Hawaiian"}, {"iw", "עברית", "Hebrew"}, {"hi", "हिन्दी", "Hindi"}, {"hmn", "Hmoob", "Hmong"},
        {"hu", "Magyar", "Hungarian"}, {"is", "Íslenska", "Icelandic"}, {"ig", "Igbo", "Igbo"}, {"id", "Bahasa Indonesia", "Indonesian"},
        {"ga", "Gaeilge", "Irish"}, {"it", "Italiano", "Italian"}, {"ja", "日本語", "Japanese"}, {"jw", "Basa Jawa", "Javanese"},
        {"kn", "ಕನ್ನಡ", "Kannada"}, {"kk", "Қазақ тілі", "Kazakh"}, {"km", "ខ្មែរ", "Khmer"}, {"rw", "Kinyarwanda", "Kinyarwanda"},
        {"ko", "한국어", "Korean"}, {"ku", "Kurdî", "Kurdish"}, {"ky", "Кыргызча", "Kyrgyz"}, {"lo", "ລາວ", "Lao"},
        {"la", "Latina", "Latin"}, {"lv", "Latviešu", "Latvian"}, {"lt", "Lietuvių", "Lithuanian"}, {"lb", "Lëtzebuergesch", "Luxembourgish"},
        {"mk", "Македонски", "Macedonian"}, {"mg", "Malagasy", "Malagasy"}, {"ms", "Bahasa Melayu", "Malay"}, {"ml", "മലയാളം", "Malayalam"},
        {"mt", "Malti", "Maltese"}, {"mi", "Māori", "Maori"}, {"mr", "मराठी", "Marathi"}, {"mn", "Монгол", "Mongolian"},
        {"my", "မြန်မာ", "Myanmar (Burmese)"}, {"ne", "नेपाली", "Nepali"}, {"no", "Norsk", "Norwegian"}, {"ny", "Chichewa", "Chichewa"},
        {"or", "ଓଡ଼ିଆ", "Odia"}, {"ps", "پښتو", "Pashto"}, {"fa", "فارسی", "Persian"}, {"pl", "Polski", "Polish"},
        {"pt", "Português", "Portuguese"}, {"pa", "ਪੰਜਾਬੀ", "Punjabi"}, {"ro", "Română", "Romanian"}, {"ru", "Русский", "Russian"},
        {"sm", "Gagana Samoa", "Samoan"}, {"gd", "Gàidhlig", "Scots Gaelic"}, {"sr", "Српски", "Serbian"}, {"st", "Sesotho", "Sesotho"},
        {"sn", "Shona", "Shona"}, {"sd", "سنڌي", "Sindhi"}, {"si", "සිංහල", "Sinhala"}, {"sk", "Slovenčina", "Slovak"},
        {"sl", "Slovenščina", "Slovenian"}, {"so", "Soomaali", "Somali"}, {"es", "Español", "Spanish"}, {"su", "Basa Sunda", "Sundanese"},
        {"sw", "Kiswahili", "Swahili"}, {"sv", "Svenska", "Swedish"}, {"tg", "Тоҷикӣ", "Tajik"}, {"ta", "தமிழ்", "Tamil"},
        {"tt", "Татарча", "Tatar"}, {"te", "తెలుగు", "Telugu"}, {"th", "ไทย", "Thai"}, {"tr", "Türkçe", "Turkish"},
        {"tk", "Türkmen", "Turkmen"}, {"uk", "Українська", "Ukrainian"}, {"ur", "اردو", "Urdu"}, {"ug", "ئۇيغۇرچە", "Uyghur"},
        {"uz", "Oʻzbek", "Uzbek"}, {"vi", "Tiếng Việt", "Vietnamese"}, {"cy", "Cymraeg", "Welsh"}, {"xh", "isiXhosa", "Xhosa"},
        {"yi", "ייִדיש", "Yiddish"}, {"yo", "Yorùbá", "Yoruba"}, {"zu", "isiZulu", "Zulu"},
    }
    for _, l in ipairs(LANGS) do LANG_BY[l[1]] = l end
    I18N = {code = "en", cache = {}, tracked = setmetatable({}, {__mode = "k"}), queue = {}, queued = {}, running = false,
        hooked = false, dead = false, fails = 0, announce = false, dirty = false}
    table.insert(unloadHooks, function() I18N.dead = true end)

    do
        local refresh, enqueue, worker

        local function isProtected(s)
            local low = s:lower()
            for _, p in ipairs(Players:GetPlayers()) do
                local n, d = p.Name:lower(), p.DisplayName:lower()
                if low == n or low == d or (#n >= 4 and low:find(n, 1, true)) or (#d >= 4 and low:find(d, 1, true)) then return true end
            end
            return false
        end
        local function excluded(inst)
            local cur = inst
            while cur and cur ~= gui do
                if cur:GetAttribute("NoI18N") then return true end
                cur = cur.Parent
            end
            return false
        end
        local function shouldTranslate(s)
            if type(s) ~= "string" or #s < 2 or #s > 180 then return false end
            if s:find("%d") or s:find("@") or s:find("\n") then return false end
            if not s:find("%a%a") then return false end
            if s:find("^%u%l+%u") then return false end
            if s:upper() == "SILO" then return false end
            return not isProtected(s)
        end

        local function cacheFile(code) return "SILO_lang_" .. code .. ".json" end
        local function loadCache(code)
            if I18N.cache[code] then return end
            local c = {}
            if isfile and readfile and isfile(cacheFile(code)) then
                pcall(function()
                    local d = HttpService:JSONDecode(readfile(cacheFile(code)))
                    if type(d) == "table" then c = d end
                end)
            end
            I18N.cache[code] = c
        end
        local function saveCache(code)
            if not (writefile and I18N.dirty and I18N.cache[code]) then return end
            I18N.dirty = false
            pcall(function() writefile(cacheFile(code), HttpService:JSONEncode(I18N.cache[code])) end)
        end
        I18N.cacheFile = cacheFile

        local lastErr = ""
        local function urlenc(s)
            return (s:gsub("[^%w%-_%.~]", function(c) return string.format("%%%02X", c:byte()) end))
        end
        local function httpRaw(url)
            local req = request or http_request or (syn and syn.request) or (http and http.request)
            if req then
                local ok, res = pcall(req, {Url = url, Method = "GET", Headers = {["User-Agent"] = "Mozilla/5.0"}})
                if ok and res then
                    if res.Body and res.Body ~= "" and (res.StatusCode == 200 or res.Success) then return res.Body end
                    lastErr = "HTTP " .. tostring(res.StatusCode)
                else
                    lastErr = ok and "no response" or tostring(res):sub(1, 50)
                end
            end
            local ok, body = pcall(function() return game:HttpGet(url) end)
            if ok and type(body) == "string" and body ~= "" then return body end
            if not req then lastErr = "no HTTP function in this executor" end
            return nil
        end
        local function gtx(code, text)
            local body = httpRaw("https://translate.googleapis.com/translate_a/single?client=gtx&sl=en&tl=" .. urlenc(code) .. "&dt=t&q=" .. urlenc(text))
            if not body then return nil end
            local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
            if not ok or type(data) ~= "table" or type(data[1]) ~= "table" then lastErr = "bad reply"; return nil end
            local parts = {}
            for _, seg in ipairs(data[1]) do
                if type(seg) == "table" and type(seg[1]) == "string" then table.insert(parts, seg[1]) end
            end
            if #parts == 0 then return nil end
            return table.concat(parts)
        end
        local MM_CODE = {iw = "he", jw = "jv", ["zh-CN"] = "zh-CN", ["zh-TW"] = "zh-TW"}
        local function mymemory(code, text)
            if #text > 450 then return nil end
            local body = httpRaw("https://api.mymemory.translated.net/get?langpair=en%7C" .. urlenc(MM_CODE[code] or code) .. "&q=" .. urlenc(text))
            if not body then return nil end
            local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
            local tr = ok and type(data) == "table" and type(data.responseData) == "table" and data.responseData.translatedText
            if type(tr) ~= "string" or tr == "" or tr:find("MYMEMORY WARNING", 1, true) then return nil end
            return tr
        end
        local function translateOne(code, text)
            local r = gtx(code, text)
            if r and r ~= "" then return r end
            return mymemory(code, text)
        end
        local function translateBatch(code, batch)
            local cores, edges = {}, {}
            for i, s in ipairs(batch) do
                local l, c, t = s:match("^(%s*)(.-)(%s*)$")
                cores[i] = c; edges[i] = {l, t}
            end
            I18N.cache[code] = I18N.cache[code] or {}
            local cache, got = I18N.cache[code], 0
            local out = gtx(code, table.concat(cores, "\n"))
            local lines
            if out then
                lines = {}
                for ln in (out .. "\n"):gmatch("(.-)\n") do table.insert(lines, (ln:gsub("\r", ""))) end
                while #lines > #cores and lines[#lines] == "" do table.remove(lines) end
                -- every line identical to the English source = the service ignored us; retry one by one
                local same = (#lines == #cores)
                if same and #cores >= 3 then
                    same = false
                    for i = 1, #cores do if lines[i] ~= cores[i] then same = true break end end
                end
                if not same then lines = nil end
            end
            if lines and #lines == #cores then
                for i, s in ipairs(batch) do
                    if lines[i] ~= "" then cache[s] = edges[i][1] .. lines[i] .. edges[i][2]; got += 1 end
                end
            else
                for i, s in ipairs(batch) do
                    if I18N.code ~= code or I18N.dead then break end
                    local one = translateOne(code, cores[i])
                    if one and one ~= "" then cache[s] = edges[i][1] .. one .. edges[i][2]; got += 1 end
                    task.wait(0.08)
                end
            end
            return got
        end

        local function setProp(inst, rec, p, v)
            rec.shown[p] = v
            if inst[p] ~= v then inst[p] = v end
        end
        refresh = function(inst, p)
            local rec = I18N.tracked[inst]
            if not rec then return end
            local src = rec.src[p]
            if I18N.code == "en" or excluded(inst) or not shouldTranslate(src) then
                setProp(inst, rec, p, src)
                return
            end
            local tr = I18N.cache[I18N.code] and I18N.cache[I18N.code][src]
            if tr then
                setProp(inst, rec, p, tr)
            else
                setProp(inst, rec, p, src)
                enqueue(src)
            end
        end
        local function applyBatch(batch)
            local set = {}
            for _, s in ipairs(batch) do set[s] = true end
            for inst, rec in pairs(I18N.tracked) do
                if inst.Parent then
                    for p, src in pairs(rec.src) do
                        if set[src] then refresh(inst, p) end
                    end
                end
            end
        end
        enqueue = function(src)
            if I18N.queued[src] then return end
            I18N.queued[src] = true
            table.insert(I18N.queue, src)
            worker()
        end
        worker = function()
            if I18N.running then return end
            I18N.running = true
            task.spawn(function()
                task.wait(0.1)
                local code = I18N.code
                local okRun, err = pcall(function()
                    while #I18N.queue > 0 and I18N.code == code and not I18N.dead do
                        local batch, chars = {}, 0
                        while #I18N.queue > 0 and #batch < 20 and chars < 700 do
                            local s = table.remove(I18N.queue, 1)
                            I18N.queued[s] = nil
                            if not (I18N.cache[code] and I18N.cache[code][s]) then table.insert(batch, s); chars += #s end
                        end
                        if #batch > 0 then
                            local got = translateBatch(code, batch)
                            if got > 0 then
                                I18N.dirty = true; I18N.fails = 0
                                applyBatch(batch)
                            elseif I18N.code == code and not I18N.dead then
                                I18N.fails += 1
                                if I18N.fails >= 3 then
                                    table.clear(I18N.queue); table.clear(I18N.queued)
                                    I18N.announce = false
                                    toast("Translation failed (" .. tostring(lastErr) .. ") - check HTTP access, then tap the language again", "bad", 5)
                                end
                            end
                            task.wait(0.1)
                        end
                    end
                end)
                I18N.running = false
                if not okRun then
                    table.clear(I18N.queue); table.clear(I18N.queued)
                    I18N.announce = false
                    toast("Translation error: " .. tostring(err):sub(1, 60), "bad", 4)
                end
                saveCache(code)
                if I18N.code ~= code and #I18N.queue > 0 and not I18N.dead then worker() end
                if I18N.announce and I18N.code == code and #I18N.queue == 0 and I18N.fails == 0 then
                    I18N.announce = false
                    toast("Language ready: " .. LANG_BY[code][3], "good", 2)
                end
            end)
        end

        local function track(inst)
            if I18N.dead or I18N.tracked[inst] then return end
            local props
            if inst:IsA("TextLabel") or inst:IsA("TextButton") then props = {"Text"}
            elseif inst:IsA("TextBox") then props = {"PlaceholderText"}
            else return end
            local rec = {src = {}, shown = {}}
            I18N.tracked[inst] = rec
            for _, p in ipairs(props) do
                rec.src[p] = inst[p]
                inst:GetPropertyChangedSignal(p):Connect(function()
                    if inst[p] == rec.shown[p] then return end
                    rec.src[p] = inst[p]
                    refresh(inst, p)
                end)
                refresh(inst, p)
            end
        end
        local function ensureHooked()
            if I18N.hooked then return end
            I18N.hooked = true
            connect(gui.DescendantAdded, function(d) task.defer(track, d) end)
            local n = 0
            local cp = pages[currentPage]
            if cp then for _, d in ipairs(cp:GetDescendants()) do track(d) end end
            for _, d in ipairs(gui:GetDescendants()) do
                track(d)
                n += 1
                if n % 300 == 0 then task.wait() end
            end
        end

        function I18N.set(code, silent)
            local L = LANG_BY[code]
            if not L then return end
            I18N.code = code
            table.clear(I18N.queue); table.clear(I18N.queued)
            I18N.fails = 0
            local NONLATIN = {}
            for c in ("am ar hy bn bg be ka el gu iw hi kn kk km ko ky lo mk ml mr mn my ne or ps fa pa ru sd si sr ta tt te th tg uk ur ug yi zh-CN zh-TW ja"):gmatch("%S+") do NONLATIN[c] = true end
            local wasNL = Config.NonLatin
            Config.NonLatin = NONLATIN[code] or false
            if wasNL ~= Config.NonLatin then applyAll() end
            if code == "en" then
                I18N.announce = false
                for inst, rec in pairs(I18N.tracked) do
                    for p in pairs(rec.src) do refresh(inst, p) end
                end
            else
                loadCache(code)
                I18N.announce = not silent
                task.spawn(function()
                    ensureHooked()
                    for inst, rec in pairs(I18N.tracked) do
                        for p in pairs(rec.src) do refresh(inst, p) end
                    end
                    if not silent then
                        if #I18N.queue == 0 and not I18N.running then
                            I18N.announce = false
                            toast("Language: " .. L[3], "good", 1.5)
                        else
                            toast("Translating to " .. L[3] .. "...", "good", 1.6)
                        end
                    end
                end)
            end
            if I18N.updateUI then I18N.updateUI() end
        end
        function I18N.clearCache()
            local code = I18N.code
            if code == "en" then return end
            I18N.cache[code] = {}
            if delfile and isfile and isfile(cacheFile(code)) then pcall(delfile, cacheFile(code)) end
            I18N.set(code)
        end
    end

    ------------------------------------------------ Quick actions
    local qa = section("Rocket", "Quick Actions")
    local qr = New("Frame", {Parent = qa, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 28), LayoutOrder = 1})
    New("UIGridLayout", {Parent = qr, CellSize = UDim2.new(0.25, -6, 1, 0), CellPadding = UDim2.fromOffset(8, 0), SortOrder = Enum.SortOrder.LayoutOrder})
    textIconButton(qr, "Shield", "Panic", UDim2.new(), function() UI.panic() end, true, {LayoutOrder = 1})
    textIconButton(qr, "Save", "Save", UDim2.new(), function() if saveConfig then saveConfig() end end, false, {LayoutOrder = 2})
    textIconButton(qr, "Respawn", "Recenter", UDim2.new(), function()
        main.Position = UDim2.fromScale(0.5, 0.5)
        float.Position = UDim2.new(0, 16, 0.5, -22)
        toast("Window and button recentered", "good", 1.3)
    end, false, {LayoutOrder = 3})
    textIconButton(qr, "Close", "Unload", UDim2.new(), function() if ENV.SILO_UNLOAD then ENV.SILO_UNLOAD() end end, false, {LayoutOrder = 4})

    ------------------------------------------------ Accent color
    local col = section("Palette", "GUI Color Changer", "accent, tabs, bars, Chams")
    local sw = New("Frame", {Parent = col, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1})
    New("UIGridLayout", {Parent = sw, CellSize = UDim2.fromOffset(30, 30), CellPadding = UDim2.fromOffset(8, 8)})
    local PRESETS = {C3(99,102,241), C3(59,130,246), C3(14,165,233), C3(16,185,129), C3(132,204,22), C3(245,158,11), C3(239,68,68), C3(236,72,153), C3(168,85,247), C3(255,255,255)}
    for _, c in ipairs(PRESETS) do
        local b = New("TextButton", {Parent = sw, Text = "", BackgroundColor3 = c, BorderSizePixel = 0, AutoButtonColor = true})
        New("UICorner", {Parent = b, CornerRadius = UDim.new(0, 9)})
        b.MouseButton1Click:Connect(function() setAccent(c) end)
    end

    local hsvBox = New("Frame", {Parent = col, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2})
    list(hsvBox, 2)
    local hsv = {h = 0, s = 0, v = 1}
    local function fromHSV() Accent = Color3.fromHSV(math.min(hsv.h, 0.999), hsv.s, hsv.v); requestApply() end
    local hueSl, hueL = sliderRow(hsvBox, "Hue", 0, 360, 0, 1, function(v) return v .. " deg" end, function(v) hsv.h = v / 360; fromHSV() end)
    local satSl, satL = sliderRow(hsvBox, "Saturation", 0, 100, 0, 2, function(v) return v .. "%" end, function(v) hsv.s = v / 100; fromHSV() end)
    local valSl, valL = sliderRow(hsvBox, "Brightness", 20, 100, 100, 3, function(v) return v .. "%" end, function(v) hsv.v = v / 100; fromHSV() end)
    syncHSV = function()
        local h, s, v = Accent:ToHSV()
        hsv.h, hsv.s, hsv.v = h, s, v
        hueSl.Set(h * 360); hueL.Text = math.floor(h * 360 + 0.5) .. " deg"
        satSl.Set(s * 100); satL.Text = math.floor(s * 100 + 0.5) .. "%"
        valSl.Set(math.max(v * 100, 20)); valL.Text = math.floor(math.max(v * 100, 20) + 0.5) .. "%"
    end
    syncHSV()

    local hexRow = New("Frame", {Parent = col, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 28), LayoutOrder = 4})
    list(hexRow, 8, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center)
    local hex = textbox(hexRow, "", UDim2.new(1, -90, 0, 28), {PlaceholderText = "#RRGGBB   or   R, G, B"})
    button(hexRow, "Apply", UDim2.fromOffset(78, 28), function()
        local str = hex.Text:gsub("%s", "")
        local r, g, b
        local h = str:match("^#?(%x%x%x%x%x%x)$")
        if h then
            r, g, b = tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16)
        else
            local a1, b1, c1 = str:match("^(%d+),(%d+),(%d+)$")
            if a1 then r, g, b = tonumber(a1), tonumber(b1), tonumber(c1) end
        end
        if r and g and b and r <= 255 and g <= 255 and b <= 255 then setAccent(C3(r, g, b)) else toast("Invalid color. Use #RRGGBB or R,G,B", "bad") end
    end, true)

    local rainbow = {hue = 0, speed = 30, acc = 0}
    toggle(row(col, "Rainbow Accent", 5, "Slowly cycles the accent color (uses more CPU)"), false, function(v)
        if v then
            rainbow.hue = Accent:ToHSV()
            rainbow.acc = 0
            loop("rainbow", RunService.Heartbeat, function(dt)
                rainbow.acc += dt
                if rainbow.acc < 0.14 then return end
                rainbow.hue = (rainbow.hue + rainbow.acc * rainbow.speed / 100) % 1
                rainbow.acc = 0
                Accent = Color3.fromHSV(rainbow.hue, 0.7, 1)
                applyAll()
            end)
        else
            unloop("rainbow")
            syncHSV()
        end
    end)
    sliderRow(col, "Rainbow Speed", 5, 100, 30, 6, function(v) return v .. "%" end, function(v) rainbow.speed = v end)

    ------------------------------------------------ Themes (with previews)
    local des = section("Brush", "Design Changer", #THEMES .. " themes")
    local ddHolder = New("Frame", {Parent = des, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1})
    local themeDD
    local function setTheme(i, silent)
        themeIndex = i
        T = THEMES[i]
        Accent = T.accent
        if themeDD then themeDD.Set(T.name) end
        syncHSV()
        applyAll()
        if not silent then toast("Theme: " .. T.name, "good", 1.8) end
    end
    themeDD = dropdown(ddHolder, function()
        local t = {}
        for i, th in ipairs(THEMES) do t[i] = th.name end
        return t
    end, function(name)
        for i, th in ipairs(THEMES) do if th.name == name then setTheme(i) break end end
    end, T.name, 260)

    ------------------------------------------------ AI Design Builder v2 (describe it -> get a full design)
    local BUILTIN = #THEMES
    local TM_FILE, KEY_FILE = "SILO_custom_themes.json", "SILO_ai.key"
    local customSpecs = {}
    local KIND_LIST = {"snow", "stars", "sparkle", "bokeh", "embers", "shapes", "rain", "neon", "crt", "sweep", "comet", "lights",
        "petals", "bubbles", "fireflies", "aurora", "pixels", "scan", "glitch", "ripples", "confetti", "orbits", "waves", "dust", "mist", "grid", "eq", "lightning"}
    local KINDS = {}
    for _, k in ipairs(KIND_LIST) do KINDS[k] = true end
    local FONT_LIST = {"Nunito", "Jura", "Ubuntu", "Oswald", "Michroma", "Arcade", "SciFi", "Merriweather", "FredokaOne", "TitilliumWeb", "JosefinSans", "Sarpanch", "SpecialElite", "Roboto", "Kalam"}
    local TRANS_LIST = {"slide", "rise", "drop", "zoom", "swing"}
    local EASE_LIST = {"Quad", "Sine", "Back", "Quint", "Quart", "Elastic", "Linear", "Exponential", "Cubic", "Circular"}
    local function setOf(l) local s = {} for _, v in ipairs(l) do s[v] = true end return s end
    local FONT_OK, TRANS_OK, EASE_OK = setOf(FONT_LIST), setOf(TRANS_LIST), setOf(EASE_LIST)
    local rngAI = Random.new()

    local function H(hx)
        if type(hx) ~= "string" then return nil end
        local ok, c = pcall(function() return Color3.fromHex(hx) end)
        return ok and c or nil
    end
    local function lum(x) return 0.299 * x.R + 0.587 * x.G + 0.114 * x.B end
    local function hexOf(c) return c:ToHex() end
    local function shiftHex(hx, d)
        local c = H(hx)
        if not c then return hx end
        local h, s, v = c:ToHSV()
        return Color3.fromHSV((h + d) % 1, s, v):ToHex()
    end

    -- colour words -> {hue, saturation, value}
    local COLORS = {
        red = {0.99, 0.85, 0.95}, crimson = {0.97, 0.85, 0.85}, ruby = {0.97, 0.8, 0.85}, scarlet = {0.0, 0.9, 1}, blood = {0.99, 0.9, 0.7},
        orange = {0.07, 0.9, 1}, sunset = {0.04, 0.85, 1}, coral = {0.02, 0.6, 1}, peach = {0.06, 0.4, 1}, lava = {0.03, 0.95, 1}, fire = {0.05, 0.95, 1},
        gold = {0.12, 0.8, 0.95}, golden = {0.12, 0.8, 0.95}, amber = {0.1, 0.9, 1}, yellow = {0.15, 0.85, 1}, lime = {0.25, 0.9, 0.95}, sand = {0.1, 0.45, 0.95},
        green = {0.36, 0.8, 0.9}, emerald = {0.40, 0.85, 0.85}, mint = {0.45, 0.55, 0.95}, forest = {0.35, 0.7, 0.6}, toxic = {0.24, 0.95, 1},
        teal = {0.5, 0.8, 0.85}, cyan = {0.52, 0.85, 1}, aqua = {0.52, 0.75, 1}, ocean = {0.56, 0.8, 0.95}, ice = {0.55, 0.4, 1},
        blue = {0.6, 0.75, 1}, navy = {0.62, 0.8, 0.6}, indigo = {0.68, 0.7, 0.95},
        purple = {0.75, 0.65, 0.95}, violet = {0.76, 0.6, 0.98}, lavender = {0.73, 0.35, 1}, galaxy = {0.75, 0.6, 0.95},
        pink = {0.92, 0.5, 1}, magenta = {0.86, 0.9, 1}, rose = {0.95, 0.55, 0.95}, sakura = {0.94, 0.35, 1}, candy = {0.92, 0.7, 1},
        silver = {0.6, 0.08, 0.78}, gray = {0.6, 0.08, 0.7}, grey = {0.6, 0.08, 0.7}, steel = {0.6, 0.15, 0.75},
        white = {0.6, 0.04, 1}, brown = {0.08, 0.6, 0.6}, chocolate = {0.07, 0.65, 0.5}, spotify = {0.4, 0.86, 0.84}, youtube = {0.0, 0.85, 1},
    }
    -- mood words -> look (fx, font, transition, ease, corner ...)
    local MOODS = {
        {{"neon", "cyber", "cyberpunk"}, fx = {"neon", "eq"}, corner = 4, pulse = 3, font = "Jura", trans = "swing", ease = "Quart", accent = {0.88, 1, 1}},
        {{"matrix", "hacker", "terminal", "hacking"}, fx = {"rain", "scan"}, corner = 0, code = true, pulse = 1.6, trans = "swing", ease = "Linear", accent = {0.36, 0.9, 1}},
        {{"fire", "lava", "ember", "hell", "volcano", "inferno", "magma"}, fx = {"embers", "sweep"}, pulse = 1.4, font = "Oswald", trans = "rise", ease = "Quint", spin = 10, accent = {0.04, 0.95, 1}},
        {{"space", "galaxy", "cosmic", "universe", "nebula", "astro"}, fx = {"stars", "orbits", "comet"}, pulse = 0.9, font = "Ubuntu", trans = "zoom", ease = "Quint", spin = 7, accent = {0.72, 0.6, 1}},
        {{"snow", "winter", "frost", "frozen", "christmas", "xmas", "blizzard"}, fx = {"snow", "sparkle"}, pulse = 0.8, trans = "drop", ease = "Sine", accent = {0.55, 0.5, 1}},
        {{"gold", "royal", "luxury", "premium", "rich", "luxurious"}, fx = {"sparkle", "sweep"}, pulse = 1, font = "Merriweather", trans = "rise", ease = "Sine", accent = {0.12, 0.8, 0.95}},
        {{"retro", "vaporwave", "synthwave", "80s", "outrun"}, fx = {"grid", "sweep"}, pulse = 2, font = "Michroma", corner = 2, trans = "swing", ease = "Quart", accent = {0.9, 0.85, 1}},
        {{"ocean", "sea", "water", "underwater", "bubble", "bubbles", "deep"}, fx = {"bubbles", "mist"}, pulse = 0.8, font = "Jura", trans = "rise", ease = "Sine", spin = 6, accent = {0.56, 0.8, 0.95}},
        {{"forest", "nature", "jungle", "fairy", "firefly", "fireflies", "magic"}, fx = {"fireflies", "dust"}, pulse = 0.8, font = "Merriweather", trans = "rise", ease = "Sine", accent = {0.3, 0.75, 0.9}},
        {{"sakura", "blossom", "spring", "petal", "petals", "cherry"}, fx = {"petals", "sparkle"}, pulse = 0.7, font = "Nunito", corner = 18, trans = "rise", ease = "Back", accent = {0.94, 0.6, 0.95}},
        {{"cute", "kawaii", "candy", "party", "confetti", "fun", "bubbly"}, fx = {"confetti", "bubbles"}, pulse = 1.4, font = "FredokaOne", corner = 20, trans = "zoom", ease = "Elastic", accent = {0.92, 0.7, 1}},
        {{"glass", "frosted", "crystal", "transparent", "blur"}, fx = {"bokeh", "aurora"}, glass = true, pulse = 0.7, trans = "zoom", ease = "Quint"},
        {{"crt", "old tv", "scanline", "scanlines"}, fx = {"crt", "scan"}, code = true, pulse = 2.4, trans = "swing", ease = "Linear"},
        {{"disco", "rainbow", "festive", "lights"}, fx = {"lights", "confetti"}, pulse = 1.5, trans = "zoom", ease = "Back"},
        {{"shiny", "glow", "gleam"}, fx = {"sweep", "sparkle"}, pulse = 1.2},
        {{"dream", "cloud", "calm", "soft", "misty", "fog", "mist", "pastel"}, fx = {"mist", "petals"}, pulse = 0.7, font = "Nunito", corner = 20, trans = "zoom", ease = "Back", spin = 6, accent = {0.75, 0.45, 1}},
        {{"arcade", "pixel", "8bit", "8-bit", "gameboy", "pixels"}, fx = {"pixels", "scan"}, corner = 0, pulse = 3, font = "Arcade", bw = 2, trans = "swing", ease = "Linear", accent = {0.14, 0.95, 1}},
        {{"glitch", "error", "broken", "corrupt", "corrupted"}, fx = {"glitch", "neon"}, corner = 0, pulse = 3, font = "SciFi", bw = 1.5, trans = "swing", ease = "Exponential", accent = {0.98, 0.85, 1}},
        {{"storm", "thunder", "lightning", "stormy"}, fx = {"lightning", "dust"}, pulse = 2.2, font = "Oswald", corner = 6, trans = "drop", ease = "Back", accent = {0.13, 0.75, 1}},
        {{"aurora", "northern"}, fx = {"aurora", "stars"}, pulse = 1, font = "Ubuntu", trans = "zoom", ease = "Quint", spin = 8, accent = {0.42, 0.75, 1}},
        {{"music", "spotify", "audio", "beat", "equalizer", "dj", "song"}, fx = {"eq", "dust"}, pulse = 1, trans = "rise", ease = "Quint", accent = {0.4, 0.86, 0.84}},
        {{"ripple", "ripples", "zen", "pond"}, fx = {"ripples", "sparkle"}, pulse = 0.8, font = "TitilliumWeb", trans = "drop", ease = "Sine", accent = {0.54, 0.8, 0.95}},
        {{"ghost", "haunted", "spooky", "halloween", "horror"}, fx = {"mist", "lightning", "fireflies"}, pulse = 1.3, font = "SpecialElite", corner = 8, trans = "drop", ease = "Sine", accent = {0.07, 0.9, 1}},
        {{"desert", "dune", "mirage"}, fx = {"dust", "sweep"}, pulse = 0.6, font = "JosefinSans", corner = 6, trans = "swing", ease = "Sine", accent = {0.05, 0.75, 0.85}},
        {{"steel", "carbon", "metal", "industrial", "chrome"}, fx = {"sweep", "scan"}, pulse = 1, font = "Oswald", corner = 4, bw = 1.5, trans = "swing", ease = "Quart", accent = {0.08, 1, 1}},
        {{"solar", "sun", "flare"}, fx = {"orbits", "sparkle"}, pulse = 1.2, font = "Michroma", trans = "zoom", ease = "Back", accent = {0.11, 1, 1}},
        {{"toxic", "acid", "radioactive", "slime"}, fx = {"bubbles", "glitch"}, pulse = 1.8, font = "Sarpanch", corner = 6, trans = "drop", ease = "Back", accent = {0.24, 1, 1}},
        {{"wave", "waves", "liquid"}, fx = {"waves", "bubbles"}, pulse = 1, trans = "rise", ease = "Sine"},
        {{"minimal", "clean", "paper", "simple"}, fx = {"dust"}, pulse = 0.4, font = "Roboto", corner = 6, trans = "slide", ease = "Quad"},
    }
    local function has(str, words)
        for _, w in ipairs(words) do if str:find("%f[%w]" .. w) then return true end end
        return false
    end
    local function findBase(d)
        local best, bl = nil, 0
        for _, th in ipairs(THEMES) do
            local nm = th.name:lower()
            if #nm > bl and d:find(nm, 1, true) then best, bl = th, #nm end
        end
        return best
    end
    local function specFromTheme(th)
        local fxd = Config.ThemeFX[th.name] or {}
        local sp = {name = th.name, dark = lum(th.bg) < 0.55, accent = hexOf(th.accent), accent2 = th.accent2 and hexOf(th.accent2) or nil,
            corner = th.corner, pulse = fxd.pulse or 1.1, spin = fxd.spin, fx = {}, code = th.code, font = th.fontR, trans = th.trans, ease = th.ease, bw = th.bw,
            bgT = th.bgT, cardT = th.cardT, strokeT = th.strokeT, gflag = th.glass,
            c = {bg = hexOf(th.bg), panel = hexOf(th.panel), card = hexOf(th.card), input = hexOf(th.input), off = hexOf(th.off), text = hexOf(th.text), sub = hexOf(th.sub), stroke = hexOf(th.stroke)}}
        for _, k in ipairs(fxd) do if KINDS[k] and #sp.fx < 3 then table.insert(sp.fx, k) end end
        if th.grad then sp.grad = {hexOf(th.grad[1]), hexOf(th.grad[2]), th.grad[3]} end
        return sp
    end
    local function dropPalette(sp) sp.c, sp.grad, sp.bgT, sp.cardT, sp.strokeT, sp.gflag = nil, nil, nil, nil, nil, nil end

    -- offline generator: colours, moods, fonts, motion and shape words, optionally "like <existing design>"
    local function keywordSpec(desc)
        local d = desc:lower()
        local base = findBase(d)
        local sp = base and specFromTheme(base) or {dark = true, fx = {}, pulse = 1.1, corner = 12}
        local found = {}
        for name, hsv in pairs(COLORS) do
            local pos = d:find("%f[%w]" .. name)
            if pos then table.insert(found, {pos = pos, hsv = hsv}) end
        end
        table.sort(found, function(a, b) return a.pos < b.pos end)
        local fx, moodAccent = {}, nil
        for _, m in ipairs(MOODS) do
            if has(d, m[1]) then
                for _, k in ipairs(m.fx or {}) do if #fx < 3 and not table.find(fx, k) then table.insert(fx, k) end end
                sp.corner = m.corner or sp.corner
                sp.code = sp.code or m.code
                if m.glass then sp.glass = true end
                sp.font = m.font or sp.font; sp.trans = m.trans or sp.trans; sp.ease = m.ease or sp.ease
                sp.bw = m.bw or sp.bw; sp.spin = m.spin or sp.spin
                if m.pulse then sp.pulse = base and m.pulse or math.max(sp.pulse, m.pulse) end
                moodAccent = moodAccent or m.accent
            end
        end
        if base then for _, k in ipairs(sp.fx) do if #fx < 3 and not table.find(fx, k) then table.insert(fx, k) end end end
        sp.fx = fx
        local light = has(d, {"light", "bright", "pastel", "paper", "clean", "daylight", "white"}) and not has(d, {"dark", "black", "night", "amoled", "midnight"})
        local dark = has(d, {"dark", "black", "night", "amoled", "midnight"})
        if light and sp.dark then sp.dark = false; dropPalette(sp) elseif dark and not sp.dark then sp.dark = true; dropPalette(sp) end
        if found[1] or not base then
            local a = found[1] and found[1].hsv or moodAccent or {0.62, 0.7, 1}
            sp.accent = Color3.fromHSV(a[1], a[2], a[3]):ToHex()
            if found[1] and base then dropPalette(sp) end
        end
        if found[2] then sp.accent2 = Color3.fromHSV(found[2].hsv[1], found[2].hsv[2], found[2].hsv[3]):ToHex() end
        if has(d, {"round", "pill", "bubbly", "soft"}) then sp.corner = 20 end
        if has(d, {"sharp", "square", "boxy", "brutal"}) then sp.corner = 0 end
        if has(d, {"thick", "bold", "outline", "outlined"}) then sp.bw = 2 end
        if has(d, {"animated", "flowing", "shifting", "moving"}) then sp.spin = 8 end
        if has(d, {"bouncy", "bounce", "springy", "elastic"}) then sp.ease = "Elastic"; sp.trans = "zoom" end
        if has(d, {"snappy", "fast", "quick"}) then sp.ease = "Quart" end
        if has(d, {"slow", "smooth", "gentle"}) then sp.ease = "Sine" end
        if has(d, {"wild", "crazy", "intense", "extreme"}) then sp.pulse = 3 end
        if has(d, {"serif", "elegant", "classic"}) then sp.font = "Merriweather" end
        if has(d, {"handwritten", "hand"}) then sp.font = "Kalam" end
        if has(d, {"futuristic", "scifi", "sci-fi", "tech"}) then sp.font = "Michroma" end
        if has(d, {"typewriter", "vintage"}) then sp.font = "SpecialElite" end
        if has(d, {"condensed", "athletic"}) then sp.font = "Oswald" end
        if has(d, {"friendly", "rounded"}) then sp.font = "Nunito" end
        if #sp.fx == 0 then sp.fx = {"sparkle"} end
        local words = {}
        for w in desc:gmatch("%a+") do if #words < 3 then table.insert(words, w:sub(1, 1):upper() .. w:sub(2):lower()) end end
        sp.name = ("AI " .. table.concat(words, " ")):sub(1, 22)
        sp.rot = 30 + (#desc * 17) % 60
        return sp
    end

    local function surpriseSpec()
        local r = rngAI
        local h = r:NextNumber()
        local sp = {dark = r:NextNumber() < 0.8, fx = {}, corner = r:NextInteger(0, 20), pulse = r:NextNumber(0.6, 3), rot = r:NextInteger(20, 160),
            accent = Color3.fromHSV(h, r:NextNumber(0.5, 0.95), 1):ToHex(),
            accent2 = Color3.fromHSV((h + r:NextNumber(0.1, 0.5)) % 1, r:NextNumber(0.5, 0.95), 1):ToHex(),
            trans = TRANS_LIST[r:NextInteger(1, #TRANS_LIST)], ease = EASE_LIST[r:NextInteger(1, #EASE_LIST)],
            bw = ({1, 1.5, 2})[r:NextInteger(1, 3)]}
        local fi = r:NextInteger(1, #FONT_LIST + 1)
        sp.font = FONT_LIST[fi]
        if r:NextNumber() < 0.4 then sp.spin = r:NextInteger(5, 12) end
        local pool = table.clone(KIND_LIST)
        for _ = 1, r:NextInteger(2, 3) do
            local i = r:NextInteger(1, #pool)
            table.insert(sp.fx, table.remove(pool, i))
        end
        sp.name = ("Surprise " .. r:NextInteger(100, 999))
        return sp
    end

    local function remixSpec(th)
        local sp = specFromTheme(th)
        local d = rngAI:NextNumber(0.08, 0.9)
        sp.accent = shiftHex(sp.accent, d)
        if sp.accent2 then sp.accent2 = shiftHex(sp.accent2, d) end
        for k, v in pairs(sp.c) do sp.c[k] = shiftHex(v, d) end
        if sp.grad then sp.grad = {shiftHex(sp.grad[1], d), shiftHex(sp.grad[2], d), sp.grad[3]} end
        sp.fx[math.max(1, math.min(#sp.fx, rngAI:NextInteger(1, math.max(1, #sp.fx))))] = KIND_LIST[rngAI:NextInteger(1, #KIND_LIST)]
        sp.name = ("Remix " .. th.name):sub(1, 22)
        return sp
    end

    -- optional smarter generator: your own Anthropic API key (stored only in your executor workspace)
    local function readKey()
        if isfile and readfile and isfile(KEY_FILE) then
            local ok, k = pcall(readfile, KEY_FILE)
            if ok and type(k) == "string" and #k > 10 then return (k:gsub("%s", "")) end
        end
    end
    local function aiSpec(desc, key)
        local req = request or http_request or (syn and syn.request)
        if not req then return nil, "no request()" end
        local names = {}
        for _, th in ipairs(THEMES) do table.insert(names, th.name) end
        local sys = 'You design complete themes for a Roblox GUI. Reply with ONLY one JSON object, no prose, no code fences: '
            .. '{"name":str max 20 chars,"dark":bool,"bg":"#hex","panel":"#hex","card":"#hex","input":"#hex","off":"#hex","text":"#hex","sub":"#hex","stroke":"#hex",'
            .. '"accent":"#hex","accent2":"#hex","gradient":["#hex","#hex",rotationDegrees],"corner":0-20,"glass":bool,"code":bool,"pulse":0.5-3,'
            .. '"effects":[1 to 3 of ' .. table.concat(KIND_LIST, ",") .. '],"font":one of ' .. table.concat(FONT_LIST, ",") .. ' or null,'
            .. '"transition":one of ' .. table.concat(TRANS_LIST, ",") .. ',"ease":one of ' .. table.concat(EASE_LIST, ",") .. ',"border":0.5-3,"gradientSpin":0-12}. '
            .. 'Choose effects, font and transition that match the mood. Keep text strongly readable on bg. Existing designs for style reference: ' .. table.concat(names, ", ") .. '.'
        local ok, res = pcall(req, {Url = "https://api.anthropic.com/v1/messages", Method = "POST",
            Headers = {["Content-Type"] = "application/json", ["x-api-key"] = key, ["anthropic-version"] = "2023-06-01"},
            Body = HttpService:JSONEncode({model = "claude-haiku-5-5", max_tokens = 900, system = sys, messages = {{role = "user", content = desc}}})})
        if not ok or not res then return nil, "request failed" end
        if res.StatusCode ~= 200 then return nil, "HTTP " .. tostring(res.StatusCode) end
        local ok2, j = pcall(function()
            local d = HttpService:JSONDecode(res.Body)
            local txt = (d.content and d.content[1] and d.content[1].text) or ""
            txt = txt:gsub("```json", ""):gsub("```", "")
            return HttpService:JSONDecode(txt)
        end)
        if not ok2 or type(j) ~= "table" or not H(j.accent) then return nil, "bad reply" end
        local sp = {name = tostring(j.name or "AI Theme"):sub(1, 22), dark = j.dark ~= false, accent = j.accent, accent2 = j.accent2, glass = j.glass == true, code = j.code == true,
            corner = math.clamp(tonumber(j.corner) or 12, 0, 20), pulse = math.clamp(tonumber(j.pulse) or 1.1, 0.5, 3), grad = j.gradient, fx = {}, c = {},
            bw = j.border and math.clamp(tonumber(j.border) or 1, 0.5, 3) or nil, spin = j.gradientSpin and math.clamp(tonumber(j.gradientSpin) or 0, 0, 12) or nil}
        if FONT_OK[j.font] then sp.font = j.font end
        if TRANS_OK[j.transition] then sp.trans = j.transition end
        if EASE_OK[j.ease] then sp.ease = j.ease end
        for _, k in ipairs(type(j.effects) == "table" and j.effects or {}) do if KINDS[k] and #sp.fx < 3 and not table.find(sp.fx, k) then table.insert(sp.fx, k) end end
        if #sp.fx == 0 then sp.fx = {"sparkle"} end
        for _, k in ipairs({"bg", "panel", "card", "input", "off", "text", "sub", "stroke"}) do if H(j[k]) then sp.c[k] = j[k] end end
        return sp
    end

    local function themeFromSpec(sp)
        local fromHSV = Color3.fromHSV
        local ac = H(sp.accent) or C3(99, 102, 241)
        local h, s = ac:ToHSV()
        local ac2 = sp.accent2 and H(sp.accent2) or nil
        local h2 = ac2 and select(1, ac2:ToHSV()) or (h + 0.07) % 1
        local sa = math.clamp(s, 0.35, 0.7)
        local dark = sp.dark ~= false
        local c = {}
        if dark then
            c.bg = fromHSV(h, sa * 0.55, 0.07); c.panel = fromHSV(h, sa * 0.5, 0.115); c.card = fromHSV(h, sa * 0.45, 0.165); c.input = fromHSV(h, sa * 0.5, 0.095)
            c.off = fromHSV(h, sa * 0.3, 0.3); c.text = fromHSV(h, 0.05, 0.96); c.sub = fromHSV(h, 0.18, 0.7); c.stroke = fromHSV(h, sa * 0.6, 0.4)
        else
            c.bg = fromHSV(h, 0.05, 0.97); c.panel = fromHSV(h, 0.07, 0.93); c.card = fromHSV(h, 0.02, 1); c.input = fromHSV(h, 0.06, 0.95)
            c.off = fromHSV(h, 0.1, 0.82); c.text = fromHSV(h, 0.55, 0.16); c.sub = fromHSV(h, 0.3, 0.42); c.stroke = fromHSV(h, 0.12, 0.86)
        end
        for k, hx in pairs(sp.c or {}) do local col = H(hx); if col then c[k] = col end end
        -- readability guard
        if math.abs(lum(c.text) - lum(c.bg)) < 0.4 then c.text = lum(c.bg) > 0.5 and C3(20, 24, 34) or C3(240, 244, 252) end
        if math.abs(lum(c.sub) - lum(c.bg)) < 0.25 then c.sub = lum(c.bg) > 0.5 and C3(90, 98, 115) or C3(160, 168, 190) end
        local g1, g2, rot
        if type(sp.grad) == "table" and H(sp.grad[1]) and H(sp.grad[2]) then
            g1, g2, rot = H(sp.grad[1]), H(sp.grad[2]), tonumber(sp.grad[3]) or 45
        else
            g1 = c.bg; g2 = dark and fromHSV(h2, sa * 0.6, 0.15) or fromHSV(h2, 0.1, 0.92); rot = sp.rot or 45
        end
        local glassy = sp.glass and not sp.gflag
        return {bg = c.bg, panel = c.panel, card = c.card, input = c.input, off = c.off, text = c.text, sub = c.sub, stroke = c.stroke,
            accent = ac, accent2 = ac2, corner = sp.corner or 12,
            bgT = sp.bgT or (glassy and 0.25 or 0), cardT = sp.cardT or (glassy and 0.55 or 0), strokeT = sp.strokeT or (glassy and 0.55 or nil),
            grad = {g1, g2, rot}, code = sp.code or nil, glass = sp.gflag or nil,
            fontR = FONT_OK[sp.font] and sp.font or nil, trans = TRANS_OK[sp.trans] and sp.trans or nil, ease = EASE_OK[sp.ease] and sp.ease or nil, bw = sp.bw}
    end

    local function saveCustom()
        if not writefile then return end
        pcall(function() writefile(TM_FILE, HttpService:JSONEncode(customSpecs)) end)
    end
    local function registerTheme(sp, apply)
        local th = themeFromSpec(sp)
        local nm, n = sp.name, 1
        local function taken(x) for _, t in ipairs(THEMES) do if t.name == x then return true end end end
        while taken(nm) do n += 1; nm = sp.name:sub(1, 19) .. " " .. n end
        sp.name = nm; th.name = nm
        table.insert(THEMES, th)
        local def = {pulse = sp.pulse or 1.1, spin = sp.spin}
        for _, k in ipairs(sp.fx or {}) do if KINDS[k] and #def < 3 then table.insert(def, k) end end
        Config.ThemeFX[nm] = def
        if apply then setTheme(#THEMES) end
        return th
    end
    if isfile and readfile and isfile(TM_FILE) then
        pcall(function()
            for _, sp in ipairs(HttpService:JSONDecode(readfile(TM_FILE))) do
                if type(sp) == "table" and sp.name then table.insert(customSpecs, sp); registerTheme(sp, false) end
            end
        end)
    end

    local mk = New("Frame", {Parent = des, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 4})
    list(mk, 6)
    label(mk, "AI Design Builder - describe the look you want (" .. #KIND_LIST .. " effects, " .. #FONT_LIST .. " fonts)", 11, "text", true, {Size = UDim2.new(1, 0, 0, 16), LayoutOrder = 1})
    local descBox = textbox(mk, "", UDim2.new(1, 0, 0, 30), {PlaceholderText = "e.g. dark sunset with glowing embers, rounded  -  or  'synthwave but light'", TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2})

    local modeSel, motionSel = "Auto", "Normal"
    local function pillRow(order, title, opts, default, onPick)
        local r = New("Frame", {Parent = mk, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 26), LayoutOrder = order})
        list(r, 6, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center)
        label(r, title, 11, "sub", false, {Size = UDim2.fromOffset(52, 26), LayoutOrder = 0, TextYAlignment = Enum.TextYAlignment.Center})
        local setters = {}
        for i, o in ipairs(opts) do
            local b, set = pill(r, o, function()
                for k, s in pairs(setters) do s(k == o) end
                onPick(o)
            end)
            b.LayoutOrder = i; b.Size = UDim2.fromOffset(74, 24)
            setters[o] = set
            set(o == default)
        end
    end
    pillRow(3, "Mode", {"Auto", "Dark", "Light"}, "Auto", function(o) modeSel = o end)
    pillRow(4, "Motion", {"Calm", "Normal", "Wild"}, "Normal", function(o) motionSel = o end)

    local tmStatus = label(mk, "", 10, "sub", false, {Size = UDim2.new(1, 0, 0, 14), LayoutOrder = 7})
    local busy = false
    local function finish(sp, used)
        if modeSel == "Dark" and not sp.dark then sp.dark = true; dropPalette(sp) elseif modeSel == "Light" and sp.dark then sp.dark = false; dropPalette(sp) end
        if motionSel == "Calm" then
            sp.pulse = (sp.pulse or 1) * 0.6
            while #sp.fx > 1 do table.remove(sp.fx) end
        elseif motionSel == "Wild" then
            sp.pulse = math.min(3, (sp.pulse or 1) * 1.6); sp.spin = sp.spin or 10
        end
        registerTheme(sp, true)
        table.insert(customSpecs, sp); saveCustom()
        tmStatus.Text = "Made \"" .. sp.name .. "\" with " .. used .. " - fx: " .. table.concat(sp.fx, ", ") .. (sp.font and (" - font " .. sp.font) or "") .. " - saved"
        busy = false
    end
    local function generate()
        local desc = descBox.Text
        if #(desc:gsub("%s", "")) < 3 then toast("Describe the theme first", "bad", 1.6) return end
        if busy then return end
        busy = true; tmStatus.Text = "Designing your theme..."
        task.spawn(function()
            local sp, why
            local key = readKey()
            if key then sp, why = aiSpec(desc .. "\n[mode: " .. modeSel .. ", motion: " .. motionSel .. "]", key) end
            local used = "AI"
            if not sp then
                sp = keywordSpec(desc); used = "built-in generator"
                if key then tmStatus.Text = "AI unavailable (" .. tostring(why) .. ") - using built-in generator" end
            end
            finish(sp, used)
        end)
    end
    local btnRow = New("Frame", {Parent = mk, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 28), LayoutOrder = 5})
    list(btnRow, 6, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center)
    button(btnRow, "Generate", UDim2.fromOffset(92, 28), generate, true, {LayoutOrder = 1})
    button(btnRow, "Surprise me", UDim2.fromOffset(92, 28), function()
        if busy then return end
        busy = true; finish(surpriseSpec(), "random mix")
    end, false, {LayoutOrder = 2})
    button(btnRow, "Remix current", UDim2.fromOffset(100, 28), function()
        if busy then return end
        busy = true; finish(remixSpec(T), "remix")
    end, false, {LayoutOrder = 3})
    button(btnRow, "Delete custom", UDim2.fromOffset(104, 28), function()
        if themeIndex <= BUILTIN then toast("Only custom themes can be deleted", "bad", 1.6) return end
        local nm = T.name
        table.remove(THEMES, themeIndex)
        Config.ThemeFX[nm] = nil
        for i = #customSpecs, 1, -1 do if customSpecs[i].name == nm then table.remove(customSpecs, i) end end
        saveCustom(); setTheme(XMAS)
    end, false, {LayoutOrder = 4})
    local exRow = New("Frame", {Parent = mk, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 6})
    local exLay = list(exRow, 5, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center)
    exLay.Wraps = true
    for i, ex in ipairs({"deep ocean bubbles", "thunder storm", "sakura petals light", "retro arcade pixel", "music equalizer green", "synthwave but light", "haunted fog", "aurora glass"}) do
        local b = button(exRow, ex, UDim2.fromOffset(#ex * 6 + 18, 22), function() descBox.Text = ex end, false, {LayoutOrder = i})
        b.TextSize = 10
    end
    local keyBox = textbox(mk, "", UDim2.new(1, 0, 0, 26), {PlaceholderText = "Optional: paste your Anthropic API key + Enter (smarter AI mode)", TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 8})
    keyBox.TextSize = 10
    keyBox.FocusLost:Connect(function(enter)
        if not enter then return end
        local k = keyBox.Text:gsub("%s", "")
        keyBox.Text = ""
        if k == "" then
            if writefile then pcall(writefile, KEY_FILE, "") end
            toast("API key removed - using built-in generator", "good", 1.8)
        elseif writefile then
            pcall(writefile, KEY_FILE, k)
            toast("Key saved locally - AI mode on", "good", 1.8)
        else
            toast("File saving not supported by this executor", "bad", 2)
        end
    end)

    ------------------------------------------------ Font, avatar frame, greetings
    do
        local function applyFontTo(obj)
            if not (obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox")) then return end
            if obj:GetAttribute("SiloBaseFont") == nil then obj:SetAttribute("SiloBaseFont", obj.Font.Name) end
            local f = resolveFont(Config.CustomFont, nil) or resolveFont(obj:GetAttribute("SiloBaseFont"), nil)
            if f then obj.Font = f end
        end
        local fontConn
        local function applyCustomFont()
            for _, d in ipairs(gui:GetDescendants()) do applyFontTo(d) end
            if Config.CustomFont and not fontConn then
                fontConn = gui.DescendantAdded:Connect(applyFontTo)
            elseif not Config.CustomFont and fontConn then
                fontConn:Disconnect(); fontConn = nil
            end
        end
        Config.applyFont = applyCustomFont

        local fontSec = section("Brush", "Font", "every Roblox font")
        local fontNames, all = {"Default (theme)"}, {}
        for _, f in ipairs(Enum.Font:GetEnumItems()) do all[#all + 1] = f.Name end
        table.sort(all)
        for _, n in ipairs(all) do fontNames[#fontNames + 1] = n end
        Config.fontDD = dropdown(fontSec, function() return fontNames end, function(name)
            Config.CustomFont = (name ~= "Default (theme)") and name or nil
            applyCustomFont()
            applyAll()
            toast("Font: " .. name, "good", 1.5)
        end, Config.CustomFont or "Default (theme)", 260)

        local frSec = section("Palette", "Avatar Frame", "shown on the Home profile card")
        dropdown(frSec, function()
            local n = {}
            for i, f in ipairs(Config.AVATAR_FRAMES) do n[i] = f[1] end
            return n
        end, function(name)
            Config.setAvatarFrame(name)
            toast("Avatar frame: " .. name, "good", 1.2)
        end, Config.AvatarFrame, 220)

        local GREET_DEFAULT = {Morning = "Good morning", Afternoon = "Good afternoon", Evening = "Good evening", Night = "Good night"}
        local gsec = section("Settings", "Greetings", "by time of day - {name} inserts your name")
        local GREET_PERIODS = {
            {"Morning", "5:00 am - 11:59 am"}, {"Afternoon", "12:00 pm - 5:59 pm"},
            {"Evening", "6:00 pm - 9:59 pm"}, {"Night", "10:00 pm - 4:59 am"},
        }
        for i, pr in ipairs(GREET_PERIODS) do
            local key = pr[1]
            local rt = row(gsec, key, i, pr[2])
            local box = textbox(rt, Config.Greeting[key], UDim2.fromOffset(170, 26), {})
            box.FocusLost:Connect(function()
                local v = (box.Text:gsub("^%s+", ""):gsub("%s+$", ""))
                if v == "" then v = GREET_DEFAULT[key] end
                box.Text = v
                Config.Greeting[key] = v
                if Config.refreshGreeting then Config.refreshGreeting() end
            end)
        end
    end

    ------------------------------------------------ Interface
    local ui = section("Settings", "Interface")
    local scaleSl = sliderRow(ui, "UI Scale", 70, 130, 100, 1, function(v) return v .. "%" end, function(v)
        S.uiScale = v / 100
        tw(mainScale, {Scale = targetScale()}, 0.12)
    end)
    local opacSl = sliderRow(ui, "Window Opacity", 40, 100, 100, 2, function(v) return v .. "%" end, function(v)
        S.opac = v / 100
        requestApply()
    end)
    local roundSl = sliderRow(ui, "Corner Roundness", -8, 12, 0, 3, function(v) return (v > 0 and "+" or "") .. v end, function(v)
        S.round = v
        requestApply()
    end)
    local tgAnim = toggle(row(ui, "UI Tween Animations", 4, "Smooth opening, sliders and toggles"), true, function(v) S.anim = v end)
    local tgToast = toggle(row(ui, "Toast Notifications", 5, "Status popups on screen"), true, function(v) S.toasts = v end)
    local tgSnow = toggle(row(ui, "Theme Effects", 11, "Animated ambience and border glow for every theme"), true, function(v) S.snow = v; applyAll() end)

    local function setToastPos(p)
        S.toastPos = p
        local lay = toastHolder:FindFirstChildOfClass("UIListLayout")
        if p == "Bottom" then
            toastHolder.AnchorPoint = Vector2.new(0.5, 1)
            toastHolder.Position = UDim2.new(0.5, 0, 1, -44)
            if lay then lay.VerticalAlignment = Enum.VerticalAlignment.Bottom end
        else
            toastHolder.AnchorPoint = Vector2.new(0.5, 0)
            toastHolder.Position = UDim2.new(0.5, 0, 0, 10)
            if lay then lay.VerticalAlignment = Enum.VerticalAlignment.Top end
        end
    end
    local tpBtn
    tpBtn = button(row(ui, "Notification Position", 6), "Top", UDim2.fromOffset(80, 26), function()
        setToastPos(S.toastPos == "Top" and "Bottom" or "Top")
        tpBtn.Text = S.toastPos
        toast("Notifications appear here", "good", 1.4)
    end)

    local qBtn = button(row(ui, "Acrylic / Transparency Quality", 7), "High", UDim2.fromOffset(80, 26), function()
        local order = {High = "Medium", Medium = "Low", Low = "High"}
        S.quality = order[S.quality]
        S.mult = ({High = 1, Medium = 0.5, Low = 0})[S.quality]
        applyAll()
    end)
    style(qBtn, function() qBtn.Text = S.quality end)

    local szRow = row(ui, "Window Size", 8, "Same as the resize button")
    local szSet = {}
    for _, n in ipairs(SIZE_ORDER) do
        local b, setA = pill(szRow, n, function()
            sizeName = n
            for k, f in pairs(szSet) do f(k == n) end
            tw(mainScale, {Scale = targetScale()}, 0.3)
        end)
        b.Size = UDim2.fromOffset(56, 24)
        szSet[n] = setA
    end
    UI.sizeSync = function() for k, f in pairs(szSet) do f(k == sizeName) end end
    UI.sizeSync()

    toggle(row(ui, "Floating Button", 9, "The round SILO button on your screen"), true, function(v) float.Visible = v end)
    sliderRow(ui, "Floating Button Size", 36, 72, 45, 10, function(v) return v .. " px" end, function(v)
        float.Size = UDim2.fromOffset(v, v)
        local il = float:FindFirstChildOfClass("ImageLabel")
        if il then il.Size = UDim2.fromOffset(math.floor(v * 0.65), math.floor(v * 0.65)) end
    end)

    ------------------------------------------------ Language
    do
        local lg = section("Globe", "Language", #LANGS .. " languages")
        local lgCur = label(lg, "", 11, "sub", true, {LayoutOrder = 1})
        lgCur:SetAttribute("NoI18N", true)
        local lgSearch = textbox(lg, "", UDim2.new(1, 0, 0, 28), {PlaceholderText = "Search languages...", TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2})
        New("UIPadding", {Parent = lgSearch, PaddingLeft = UDim.new(0, 10)})
        local lgList = New("ScrollingFrame", {Parent = lg, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 190),
            ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, LayoutOrder = 3, ScrollingDirection = Enum.ScrollingDirection.Y})
        lgList:SetAttribute("NoI18N", true)
        list(lgList, 3)
        local lgSet, lgBtns = {}, {}
        for i, L in ipairs(LANGS) do
            local txt = (L[2] == L[3]) and L[2] or (L[2] .. "  -  " .. L[3])
            local b, setA = pill(lgList, txt, function() I18N.set(L[1]) end)
            b.Size = UDim2.new(1, -8, 0, 28); b.TextXAlignment = Enum.TextXAlignment.Left; b.LayoutOrder = i
            New("UIPadding", {Parent = b, PaddingLeft = UDim.new(0, 10)})
            lgSet[L[1]] = setA; lgBtns[i] = b
        end
        lgSearch:GetPropertyChangedSignal("Text"):Connect(function()
            local q = lgSearch.Text:lower()
            for i, L in ipairs(LANGS) do
                local hit = q == "" or L[2]:lower():find(q, 1, true) or L[3]:lower():find(q, 1, true) or L[1]:lower() == q
                lgBtns[i].Visible = hit and true or false
            end
        end)
        I18N.updateUI = function()
            local L = LANG_BY[I18N.code]
            lgCur.Text = "Current:  " .. L[2] .. ((L[2] ~= L[3]) and ("  (" .. L[3] .. ")") or "")
            for c, st in pairs(lgSet) do st(c == I18N.code) end
        end
        I18N.updateUI()
        local lgr = New("Frame", {Parent = lg, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 28), LayoutOrder = 4})
        list(lgr, 8, Enum.FillDirection.Horizontal)
        textIconButton(lgr, "Respawn", "English", UDim2.fromOffset(100, 28), function() I18N.set("en") end, false)
        textIconButton(lgr, "Trash", "Clear cache", UDim2.fromOffset(120, 28), function() I18N.clearCache() end, false)
        label(lg, "Auto-translated online (needs HTTP access) and cached on your device after the first use.", 10, "sub", false,
            {LayoutOrder = 5, TextWrapped = true, TextTruncate = Enum.TextTruncate.None, Size = UDim2.new(1, 0, 0, 28), TextYAlignment = Enum.TextYAlignment.Top})
    end

    ------------------------------------------------ Performance
    local perf = section("Rocket", "Performance")
    local tgLow = toggle(row(perf, "Low-Graphics UI Mode", 1, "No shadows or gradients"), false, function(v) S.low = v; applyAll() end)

    fpsLabel = New("TextLabel", {Parent = gui, BackgroundTransparency = 0.25, BackgroundColor3 = Color3.new(0, 0, 0), AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 10, 1, -10), Size = UDim2.fromOffset(130, 24), Text = "", TextSize = 12, Font = Enum.Font.GothamBold, TextColor3 = WHITE, Visible = false, BorderSizePixel = 0, ZIndex = 30})
    New("UICorner", {Parent = fpsLabel, CornerRadius = UDim.new(0, 8)})
    toggle(row(perf, "Live FPS / Ping Overlay", 2, "Small counter in the bottom-left"), false, function(v)
        fpsLabel.Visible = v
        if v then
            local frames, t0 = 0, os.clock()
            loop("fps", RunService.RenderStepped, function()
                frames += 1
                local now = os.clock()
                if now - t0 >= 0.5 then
                    local ping = 0
                    pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
                    fpsLabel.Text = string.format("FPS %d  |  Ping %dms", frames / (now - t0), ping)
                    frames, t0 = 0, now
                end
            end)
        else
            unloop("fps")
        end
    end)
    if setfpscap then
        local r = row(perf, "FPS Cap", 3, "0 = unlimited")
        stepper(r, 60, 0, 360, 15, function(v) pcall(setfpscap, v) end)
    else
        label(perf, "FPS cap is not supported by this executor", 10, "sub", false, {LayoutOrder = 3})
    end

    ------------------------------------------------ Keybinds
    local kb = section("Keyboard", "Keybinds", "click a button, then press a key")
    local function keyRow(text, sub, order, getKey, setKey)
        local btn
        btn = button(row(kb, text, order, sub), getKey().Name, UDim2.fromOffset(120, 26), function()
            btn.Text = "Press a key..."
            S.binding = function(kc)
                if kc == Enum.KeyCode.Escape or kc == Enum.KeyCode.Unknown then btn.Text = getKey().Name return end
                setKey(kc)
                btn.Text = kc.Name
                toast(text .. ": " .. kc.Name, "good", 1.5)
            end
        end)
        return btn
    end
    local keyBtn = keyRow("Toggle window key", "Mobile: tap the floating SILO button", 1, function() return S.toggleKey end, function(k) S.toggleKey = k end)
    local panicBtn = keyRow("Panic key", "Turns every feature off and hides the window", 2, function() return S.panicKey end, function(k) S.panicKey = k end)
    local dashBtn = keyRow("Dash key", "Used by the Dash feature when it is switched on", 3, function() return S.dashKey end, function(k) S.dashKey = k end)

    ------------------------------------------------ Config
    local cf = section("Save", "Configuration", "theme, accent, interface")
    local slot = 1
    local function cfgName() return slot == 1 and "SILO_config.json" or ("SILO_config_" .. slot .. ".json") end
    local slotRow = New("Frame", {Parent = cf, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 26), LayoutOrder = 1})
    list(slotRow, 6, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center)
    local slotSet = {}
    for n = 1, 3 do
        local _, setA = pill(slotRow, "Slot " .. n, function()
            slot = n
            for k, f in pairs(slotSet) do f(k == n) end
        end)
        slotSet[n] = setA
    end
    slotSet[1](true)
    local tgRemember = toggle(row(cf, "Remember Enabled Features", 3, "Re-enable hub features when this config loads"), false, function(v) S.remember = v end)

    local function applyCfg(d)
        local function P(f) pcall(f) end
        P(function()
            local idx
            if d.themeName then for i, th in ipairs(THEMES) do if th.name == d.themeName then idx = i break end end end
            idx = idx or d.theme
            if idx and THEMES[idx] then setTheme(idx, true) end
        end)
        P(function() if d.accent then setAccent(C3(d.accent[1], d.accent[2], d.accent[3])) end end)
        P(function()
            if d.font then
                Config.CustomFont = (d.font ~= "Default (theme)") and d.font or nil
                if Config.fontDD then Config.fontDD.Set(d.font) end
                if Config.applyFont then Config.applyFont() end
                applyAll()
            end
        end)
        P(function() if d.frame and Config.setAvatarFrame then Config.setAvatarFrame(d.frame) end end)
        P(function()
            if type(d.greet) == "table" then
                for k, v in pairs(d.greet) do Config.Greeting[k] = v end
                if Config.refreshGreeting then Config.refreshGreeting() end
            end
        end)
        P(function() if d.anim ~= nil then tgAnim.Set(d.anim) end end)
        P(function() if d.toasts ~= nil then tgToast.Set(d.toasts) end end)
        P(function() if d.snow ~= nil then tgSnow.Set(d.snow) end end)
        P(function() if d.low ~= nil then tgLow.Set(d.low) end end)
        P(function()
            if d.quality and ({High = 1, Medium = 0.5, Low = 0})[d.quality] then
                S.quality = d.quality; S.mult = ({High = 1, Medium = 0.5, Low = 0})[d.quality]; applyAll()
            end
        end)
        P(function() if d.opac then S.opac = math.clamp(d.opac, 0.4, 1); opacSl.Set(S.opac * 100); applyAll() end end)
        P(function() if d.round then S.round = math.clamp(d.round, -8, 12); roundSl.Set(S.round); applyAll() end end)
        P(function() if d.scale then S.uiScale = math.clamp(d.scale, 0.7, 1.3); scaleSl.Set(S.uiScale * 100); tw(mainScale, {Scale = targetScale()}, 0.12) end end)
        P(function() if d.toastPos then setToastPos(d.toastPos); tpBtn.Text = S.toastPos end end)
        P(function() if d.key and Enum.KeyCode[d.key] then S.toggleKey = Enum.KeyCode[d.key]; keyBtn.Text = d.key end end)
        P(function() if d.panic and Enum.KeyCode[d.panic] then S.panicKey = Enum.KeyCode[d.panic]; panicBtn.Text = d.panic end end)
        P(function() if d.dash and Enum.KeyCode[d.dash] then S.dashKey = Enum.KeyCode[d.dash]; dashBtn.Text = d.dash end end)
        P(function() if d.lang and LANG_BY[d.lang] then I18N.set(d.lang, true) end end)
        P(function() if d.remember ~= nil then tgRemember.Set(d.remember) end end)
        P(function()
            if d.remember and type(d.features) == "table" then
                for _, k in ipairs(d.features) do
                    local tg = featureToggles[k]
                    if tg and not tg.Get() then tg.Set(true) end
                end
            end
        end)
    end
    saveConfig = function()
        if not writefile then toast("File saving is not supported by this executor", "bad") return end
        local feats = {}
        if S.remember then
            for k, t in pairs(featureToggles) do if t.Get() then table.insert(feats, k) end end
        end
        local d = {theme = themeIndex, themeName = T.name, accent = {math.floor(Accent.R * 255 + 0.5), math.floor(Accent.G * 255 + 0.5), math.floor(Accent.B * 255 + 0.5)},
            anim = S.anim, toasts = S.toasts, snow = S.snow, low = S.low, quality = S.quality, opac = S.opac, scale = S.uiScale, key = S.toggleKey.Name,
            panic = S.panicKey.Name, dash = S.dashKey.Name, round = S.round, toastPos = S.toastPos, remember = S.remember, features = feats, lang = I18N.code, font = Config.CustomFont or "Default (theme)", frame = Config.AvatarFrame, greet = Config.Greeting}
        local ok = pcall(function() writefile(cfgName(), HttpService:JSONEncode(d)) end)
        toast(ok and ("Config saved (slot " .. slot .. ")") or "Could not save config", ok and "good" or "bad", 1.8)
    end
    loadConfigFn = function(silent)
        local name = cfgName()
        if not (isfile and readfile and isfile(name)) then
            if not silent then toast("No saved config in slot " .. slot, "bad") end
            return
        end
        local ok, d = pcall(function() return HttpService:JSONDecode(readfile(name)) end)
        if ok and type(d) == "table" then
            applyCfg(d)
            if not silent then toast("Config loaded (slot " .. slot .. ")", "good", 1.8) end
        elseif not silent then
            toast("Config file is corrupted", "bad")
        end
    end
    local cr = New("Frame", {Parent = cf, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 28), LayoutOrder = 2})
    list(cr, 8, Enum.FillDirection.Horizontal)
    textIconButton(cr, "Save", "Save", UDim2.fromOffset(90, 28), saveConfig, true)
    textIconButton(cr, "Folder", "Load", UDim2.fromOffset(90, 28), function() loadConfigFn(false) end, false)
    textIconButton(cr, "Respawn", "Reset", UDim2.fromOffset(90, 28), function()
        applyCfg({theme = XMAS, snow = true, anim = true, toasts = true, low = false, quality = "High", opac = 1, round = 0, scale = 1, toastPos = "Top",
            key = "RightShift", panic = "End", dash = "X", lang = "en"})
        toast("Settings reset", "good", 1.5)
    end, false)

    ------------------------------------------------ About / utilities
    local nTabs = 0
    for _ in pairs(hubTabs) do nTabs += 1 end
    local misc = section("Info", "About SILO", "v2")
    label(misc, string.format("%d universal features across %d hub categories", featureCount, nTabs), 11, "sub", false, {LayoutOrder = 1})
    local mr = New("Frame", {Parent = misc, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 28), LayoutOrder = 2})
    list(mr, 8, Enum.FillDirection.Horizontal)
    textIconButton(mr, "Close", "Unload", UDim2.fromOffset(100, 28), function() if ENV.SILO_UNLOAD then ENV.SILO_UNLOAD() end end, true)
    textIconButton(mr, "Copy", "Debug info", UDim2.fromOffset(110, 28), function()
        local exec = "unknown"
        pcall(function() if identifyexecutor then exec = tostring(identifyexecutor()) end end)
        local ok = clipboardSet(string.format("SILO v2 | executor %s | place %d | features %d | theme %s", exec, game.PlaceId, featureCount, T.name))
        if ok then toast("Debug info copied", "good", 1.5) else toast("Clipboard not supported", "bad") end
    end, false)
end
buildSettings()

------------------------------------------------------------------------
-- 7b. SILO GAMES SUPPORTED  (Home > SILO games supported > game > features by category)
-- A game script runs in embedded mode (its own window stays hidden) and lists its features here.
------------------------------------------------------------------------
do
    local gameState = {} -- Key -> {features, view, refreshers}

    local function gameSource(g)
        if g.Source and g.Source ~= "" then return g.Source end
        local src
        if g.File and readfile and isfile then
            local okH, has = pcall(isfile, g.File)
            if okH and has then
                local okR, body = pcall(readfile, g.File)
                if okR then src = body end
            end
        end
        if (not src or src == "") and g.Url then src = httpGet(g.Url) end
        return src
    end

    local function loadGame(g)
        local st = gameState[g.Key]
        if st then return st end
        if not loadstring then toast("loadstring is not supported by your executor", "bad") return nil end
        local src = gameSource(g)
        if not src or src == "" then
            toast(g.Name .. " script could not be loaded", "bad", 3)
            return nil
        end
        local fn, err = loadstring(src)
        if not fn then toast("Compile error: " .. toastErr(err), "bad") return nil end
        ENV.SILO_EMBED = true
        ENV.SILO_GAME_API = nil
        ENV.SILO_NOTIFY = function(msg) toast(msg, nil, 2.5) end
        local ok, e = pcall(fn)
        ENV.SILO_EMBED = nil
        if not ok then toast("Runtime error: " .. toastErr(e), "bad") return nil end
        -- scripts that don't use ForgeMM2 hand their feature list over through SILO_GAME_API
        local api = ENV.SILO_GAME_API or ENV.ForgeMM2
        ENV.SILO_GAME_API = nil
        if not api or type(api.Features) ~= "table" then toast(g.Name .. " did not expose its features", "bad") return nil end
        if api ~= ENV.ForgeMM2 and type(api.Unload) == "function" then
            table.insert(unloadHooks, function() pcall(api.Unload) end)
        end
        st = {features = api.Features, refreshers = {}}
        gameState[g.Key] = st
        return st
    end

    local function featureGroups(list)
        local groups, byName = {}, {}
        for _, f in ipairs(list) do
            local grp = byName[f.page]
            if not grp then
                grp = {name = f.page, items = {}}
                byName[f.page] = grp
                table.insert(groups, grp)
            end
            table.insert(grp.items, f)
        end
        return groups
    end

    local function featureRow(parent, f, order, st)
        if f.kind == "info" then
            local lines = math.max(1, math.ceil(#f.label / 44))
            local nc = card(parent, UDim2.new(1, 0, 0, lines * 15 + 14), {LayoutOrder = order})
            label(nc, f.label, 11, "sub", false, {Position = UDim2.fromOffset(12, 7), Size = UDim2.new(1, -24, 1, -14),
                TextWrapped = true, TextTruncate = Enum.TextTruncate.None, TextYAlignment = Enum.TextYAlignment.Top})
            return
        end
        if f.kind == "grid" then
            local cols = f.cols or 3
            local holder = New("Frame", {Parent = parent, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = order})
            New("UIGridLayout", {Parent = holder, CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder,
                CellSize = UDim2.new(1 / cols, -math.ceil(6 * (cols - 1) / cols), 0, 30)})
            local sel, selT
            for i, it in ipairs(f.items) do
                local gb = button(holder, it[1], nil, nil, false, {LayoutOrder = i, TextSize = 11, TextWrapped = true,
                    TextTruncate = Enum.TextTruncate.AtEnd})
                local baseT = gb.BackgroundTransparency
                gb.MouseButton1Click:Connect(function()
                    if f.toggleable then
                        if sel and sel ~= gb then
                            sel.BackgroundColor3 = T.input; sel.BackgroundTransparency = selT; sel.TextColor3 = T.text
                        end
                        sel, selT = gb, baseT
                        gb.BackgroundColor3 = Accent; gb.BackgroundTransparency = 0; gb.TextColor3 = WHITE
                    end
                    if it[2] then task.spawn(it[2]) end
                end)
            end
            return
        end
        local isSlider = f.kind == "slider"
        local row = card(parent, UDim2.new(1, 0, 0, isSlider and 52 or 36), {LayoutOrder = order})
        label(row, f.label, 12, "text", false, {Position = UDim2.fromOffset(12, isSlider and 6 or 0),
            Size = UDim2.new(1, -150, 0, isSlider and 20 or 36), TextYAlignment = Enum.TextYAlignment.Center})

        if f.kind == "toggle" then
            local tg = toggle(row, f.get() and true or false, function(v) f.set(v) end)
            tg.Frame.AnchorPoint = Vector2.new(1, 0.5)
            tg.Frame.Position = UDim2.new(1, -12, 0.5, 0)
            if f.bind then f.bind(function(v) tg.Set(v and true or false, true) end) end
            table.insert(st.refreshers, function() tg.Set(f.get() and true or false, true) end)

        elseif f.kind == "button" then
            button(row, "Run", UDim2.fromOffset(64, 24), function()
                f.set()
                for _, r in ipairs(st.refreshers) do pcall(r) end
            end, true,
                {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0)})

        elseif f.kind == "cycle" then
            local opts = f.opts.options
            local cb = button(row, tostring(f.get()), UDim2.fromOffset(104, 24), function()
                local i = table.find(opts, f.get()) or 1
                f.set(opts[i % #opts + 1])
                for _, r in ipairs(st.refreshers) do pcall(r) end
            end, false, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0)})
            table.insert(st.refreshers, function() cb.Text = tostring(f.get()) end)

        elseif f.kind == "input" then
            local box = textbox(row, tostring(f.get() or ""), UDim2.fromOffset(120, 24),
                {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0)})
            if f.placeholder then box.PlaceholderText = f.placeholder; box.TextSize = 11 end
            box.FocusLost:Connect(function(enter) if enter or (f.opts and f.opts.commitOnBlur) then f.set(box.Text) end end)
            table.insert(st.refreshers, function() box.Text = tostring(f.get() or "") end)

        elseif isSlider then
            local fmt = (f.opts.step or 1) < 1 and "%.2f" or "%d"
            local valueLbl = label(row, "", 11, "sub", false, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 6),
                Size = UDim2.fromOffset(80, 20), TextXAlignment = Enum.TextXAlignment.Right})
            local sl = slider(row, f.opts.min, f.opts.max, f.get(), function(v)
                f.set(v)
                valueLbl.Text = string.format(fmt, f.get())
            end, UDim2.new(1, -24, 0, 6), UDim2.new(0, 12, 0, 34))
            valueLbl.Text = string.format(fmt, f.get())
            table.insert(st.refreshers, function() sl.Set(f.get()); valueLbl.Text = string.format(fmt, f.get()) end)
        end
    end

    local function buildGameView(g, st)
        local sc = New("ScrollingFrame", {Parent = pages.GameDetail, BackgroundTransparency = 1, BorderSizePixel = 0,
            Size = UDim2.fromScale(1, 1), ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingDirection = Enum.ScrollingDirection.Y, Visible = false})
        list(sc, 8); pad(sc, 12)
        st.view = sc

        -- header: back button, game logo beside the name
        local head = New("Frame", {Parent = sc, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 34), LayoutOrder = 0})
        textIconButton(head, "Back", "Back", UDim2.fromOffset(78, 28), function() showPage("Games") end, false, {Position = UDim2.fromOffset(0, 3)})
        local nameX = 92
        if g.LogoId and g.LogoId ~= "" then
            New("ImageLabel", {Parent = head, BackgroundTransparency = 1, Image = "rbxassetid://" .. g.LogoId,
                Size = UDim2.fromOffset(28, 28), Position = UDim2.fromOffset(92, 3), ScaleType = Enum.ScaleType.Fit})
            nameX = 128
        end
        label(head, g.Name, 16, "text", true, {Position = UDim2.fromOffset(nameX, 0), Size = UDim2.new(1, -(nameX + 12), 1, 0),
            TextYAlignment = Enum.TextYAlignment.Center})


        local hidden = {}
        for _, n in ipairs(g.HideCategories or {}) do hidden[n] = true end
        local groups = {}
        for _, grp in ipairs(featureGroups(st.features)) do
            if not hidden[grp.name] then table.insert(groups, grp) end
        end

        -- one collapsible block per category (page)
        for gi, grp in ipairs(groups) do
            local wrap = New("Frame", {Parent = sc, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = gi + 1})
            list(wrap, 6)
            local hdr = card(wrap, UDim2.new(1, 0, 0, 34), {LayoutOrder = 1})
            local hb = New("TextButton", {Parent = hdr, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = "",
                AutoButtonColor = false, ZIndex = 3})
            label(hdr, string.upper(grp.name), 12, "text", true, {Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -110, 1, 0),
                TextYAlignment = Enum.TextYAlignment.Center})
            label(hdr, #grp.items .. " features", 11, "sub", false, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -34, 0.5, 0),
                Size = UDim2.fromOffset(90, 16), TextXAlignment = Enum.TextXAlignment.Right, TextYAlignment = Enum.TextYAlignment.Center})
            local arrow = label(hdr, "+", 16, "text", true, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
                Size = UDim2.fromOffset(16, 20), TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center})

            local body = New("Frame", {Parent = wrap, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2, Visible = false})
            list(body, 6)
            for fi, f in ipairs(grp.items) do featureRow(body, f, fi, st) end

            local open = false
            hb.MouseButton1Click:Connect(function()
                open = not open
                body.Visible = open
                arrow.Text = open and "-" or "+"
            end)
        end
    end

    local function showGame(g)
        local st = loadGame(g)
        if not st then return end
        if not st.view then buildGameView(g, st) end
        for _, other in pairs(gameState) do
            if other.view then other.view.Visible = (other == st) end
        end
        for _, r in ipairs(st.refreshers) do pcall(r) end
        showPage("GameDetail")
    end

    local function buildGamesPage()
        local sc = New("ScrollingFrame", {Parent = pages.Games, BackgroundTransparency = 1, BorderSizePixel = 0,
            Size = UDim2.fromScale(1, 1), ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingDirection = Enum.ScrollingDirection.Y})
        list(sc, 8); pad(sc, 12)

        local hd = New("Frame", {Parent = sc, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30), LayoutOrder = 0})
        textIconButton(hd, "Back", "Home", UDim2.fromOffset(84, 28), function() showPage("Home") end, false, {Position = UDim2.fromOffset(0, 1)})
        local hlogo = New("ImageLabel", {Parent = hd, BackgroundTransparency = 1, Image = LOGO, Size = UDim2.fromOffset(24, 24),
            Position = UDim2.fromOffset(98, 3), ScaleType = Enum.ScaleType.Fit})
        applyLogo(hlogo)
        label(hd, "SILO GAMES", 16, "text", true, {Position = UDim2.fromOffset(132, 0), Size = UDim2.new(1, -140, 1, 0),
            TextYAlignment = Enum.TextYAlignment.Center})
        label(sc, "Pick a game to open its features. Each game's script runs inside SILO.", 11, "sub", false,
            {LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 16)})

        for i, g in ipairs(Config.Games) do
            local c = card(sc, UDim2.new(1, 0, 0, 72), {LayoutOrder = i + 1})
            local textX = 16
            if g.LogoId and g.LogoId ~= "" then
                New("ImageLabel", {Parent = c, BackgroundTransparency = 1, Image = "rbxassetid://" .. g.LogoId, Size = UDim2.fromOffset(40, 40),
                    AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, 0), ScaleType = Enum.ScaleType.Fit})
                textX = 66
            end
            label(c, g.Name, 16, "text", true, {Position = UDim2.new(0, textX, 0.5, -11), Size = UDim2.new(1, -(textX + 104), 0, 22)})
            button(c, "Open", UDim2.fromOffset(84, 30), function() showGame(g) end, true,
                {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0)})
        end
    end

    buildGamesPage()
end


------------------------------------------------------------------------
-- PLAYERS WINDOW  (4th orb of the hold-menu): avatar, display name, username, TP + Fling
------------------------------------------------------------------------
do
    local PW = 304
    local win = New("Frame", {Name = "SiloPlayers", Parent = gui, Position = UDim2.new(0.5, -PW / 2, 0.12, 0), Size = UDim2.fromOffset(PW, 0),
        AutomaticSize = Enum.AutomaticSize.Y, BorderSizePixel = 0, Visible = false, ZIndex = 18})
    New("UICorner", {Parent = win, CornerRadius = UDim.new(0, 22)})
    local wGrad = New("UIGradient", {Parent = win, Rotation = 60})
    local wStroke = New("UIStroke", {Parent = win, Thickness = 1.6, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
    style(win, function()
        win.BackgroundColor3 = WHITE
        wGrad.Color = ColorSequence.new(T.card:Lerp(Accent, 0.07), T.panel:Lerp(T.bg, 0.5))
        win.BackgroundTransparency = 0.03
        wStroke.Color = T.stroke; wStroke.Transparency = 0.4
    end)
    pad(win, 8); list(win, 6, nil, Enum.HorizontalAlignment.Center)

    -- title bar: drag handle + minimize + close
    local kh = New("Frame", {Parent = win, Size = UDim2.new(1, 0, 0, 32), BorderSizePixel = 0, ClipsDescendants = true, LayoutOrder = 0})
    New("UICorner", {Parent = kh, CornerRadius = UDim.new(0, 16)})
    style(kh, function() kh.BackgroundColor3 = Accent; kh.BackgroundTransparency = 0.78 end)
    drawIcon(kh, "Players", 16, "accent", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 9, 0.5, 0)})
    local titleL = label(kh, "Players", 12, "text", true, {Position = UDim2.fromOffset(34, 0), Size = UDim2.new(1, -96, 1, 0), TextYAlignment = Enum.TextYAlignment.Center})
    draggable(kh, win)
    local minBtn = iconButton(kh, "Minus", UDim2.fromOffset(22, 22), nil, false, 12, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -30, 0.5, 0)})
    local maxBtn = iconButton(kh, "Resize", UDim2.fromOffset(22, 22), nil, false, 11, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -30, 0.5, 0), Visible = false})
    local closeBtn = iconButton(kh, "Close", UDim2.fromOffset(22, 22), nil, false, 12, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -5, 0.5, 0)})

    local scroll = New("ScrollingFrame", {Parent = win, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 300), LayoutOrder = 1,
        ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y})
    list(scroll, 6)
    local emptyL = label(scroll, "No other players in this server", 11, "sub", false, {Size = UDim2.new(1, 0, 0, 24), Visible = false,
        TextXAlignment = Enum.TextXAlignment.Center})

    local rows = {} -- [Player] = {frame, flingBtn}
    local function updateTitle()
        local n = 0
        for _ in pairs(rows) do n += 1 end
        titleL.Text = "Players  (" .. n .. ")"
        emptyL.Visible = (n == 0)
    end

    local function refreshFling(plr)
        local r = rows[plr]
        if not r then return end
        local on = UI.fling and UI.fling.active(plr) or false
        r.fling.Text = on and "Stop" or "Fling"
    end

    local function addRow(plr)
        if plr == LP or rows[plr] then return end
        local c = card(scroll, UDim2.new(1, -4, 0, 56), {LayoutOrder = plr.UserId % 100000})
        local av = New("ImageLabel", {Parent = c, BackgroundTransparency = 0, BorderSizePixel = 0, Size = UDim2.fromOffset(40, 40),
            AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0), Image = ""})
        New("UICorner", {Parent = av, CornerRadius = UDim.new(1, 0)})
        style(av, function() av.BackgroundColor3 = T.input end)
        task.spawn(function()
            local ok, img = pcall(function()
                return Players:GetUserThumbnailAsync(plr.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
            end)
            if ok and av.Parent then av.Image = img end
        end)
        label(c, plr.DisplayName, 12, "text", true, {Position = UDim2.fromOffset(56, 9), Size = UDim2.new(1, -176, 0, 18),
            TextTruncate = Enum.TextTruncate.AtEnd, TextYAlignment = Enum.TextYAlignment.Center})
        label(c, "@" .. plr.Name, 10, "sub", false, {Position = UDim2.fromOffset(56, 28), Size = UDim2.new(1, -176, 0, 16),
            TextTruncate = Enum.TextTruncate.AtEnd, TextYAlignment = Enum.TextYAlignment.Center})
        local tpB = button(c, "TP", UDim2.fromOffset(46, 26), function()
            if UI.tpTo then UI.tpTo(plr) else toast("Teleport feature not ready", "bad") end
        end, true, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -62, 0.5, 0)})
        local flB
        flB = button(c, "Fling", UDim2.fromOffset(46, 26), function()
            local F = UI.fling
            if not F then toast("Fling feature not ready", "bad") return end
            if F.active(plr) then
                F.stop(plr)
            else
                F.start(plr)
                if not F.active(plr) then toast("Could not start fling on " .. plr.DisplayName, "bad", 2) end
            end
            refreshFling(plr)
        end, false, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0)})
        tpB.TextSize = 11; flB.TextSize = 11
        rows[plr] = {frame = c, fling = flB}
        updateTitle()
    end
    local function removeRow(plr)
        local r = rows[plr]
        if not r then return end
        if UI.fling and UI.fling.active(plr) then pcall(UI.fling.stop, plr) end
        r.frame:Destroy()
        rows[plr] = nil
        updateTitle()
    end

    for _, p in ipairs(Players:GetPlayers()) do addRow(p) end
    updateTitle()
    connect(Players.PlayerAdded, addRow)
    connect(Players.PlayerRemoving, removeRow)

    -- keep Fling / Stop labels in sync (the fling also stops by itself after its time limit)
    local acc = 0
    connect(RunService.Heartbeat, function(dt)
        if not win.Visible then return end
        acc += dt
        if acc < 0.3 then return end
        acc = 0
        for plr in pairs(rows) do refreshFling(plr) end
    end)

    -- minimize / close
    local function setMin(v)
        scroll.Visible = not v
        minBtn.Visible = not v; maxBtn.Visible = v
    end
    minBtn.MouseButton1Click:Connect(function() setMin(true) end)
    maxBtn.MouseButton1Click:Connect(function() setMin(false) end)
    closeBtn.MouseButton1Click:Connect(function() win.Visible = false end)

    UI.openPlayers = function()
        if win.Visible then
            win.Visible = false
        else
            setMin(false)
            for plr in pairs(rows) do refreshFling(plr) end
            win.Visible = true
        end
    end
end

------------------------------------------------------------------------
-- 8. BOOT / UNLOAD
------------------------------------------------------------------------
local function unload()
    if ENV.ForgeMM2 and ENV.ForgeMM2.Unload then pcall(ENV.ForgeMM2.Unload) end
    for _, f in pairs(offs) do pcall(f) end
    for _, f in ipairs(unloadHooks) do pcall(f) end
    for k in pairs(loops) do unloop(k) end
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    table.clear(conns)
    pcall(function() shadow:Destroy() end)
    pcall(function() gui:Destroy() end)
    ENV.SILO_UNLOAD = nil
end
ENV.SILO_UNLOAD = unload

applyAll()
if loadConfigFn then pcall(loadConfigFn, true) end
showPage("Home")

------------------------------------------------------------------------
-- LOADING SCREEN: full-screen solid cover, bunny logo beside the SILO name, status text and progress bar (10 seconds)
------------------------------------------------------------------------
local function finishBoot()
    setOpen(true)
    toast("SILO v2 loaded  -  " .. S.toggleKey.Name .. " or the logo toggles the window", "good", 3.5)
end

task.spawn(function()
    -- bunny logo (transparent PNG, white-grey), written to the executor workspace and loaded with getcustomasset
    local BUNNY_B64 = "iVBORw0KGgoAAAANSUhEUgAAAMkAAAEsCAYAAABpOJeAAABuuklEQVR42u29eZhdWVku/n5rrb3PXHMl6QydhCbdDWnGbgQRMM0s2Chw0zJ4L8gFLyoqXvWKXqXTKqI4wEWu1x8iKAJ6U3KVSUGQREARuiNTp6E73ZnHSo1n3MNa6/v9cfau7JycsYakqnLW89RTVefsvc8+a693ffP7Af2xqgYzEzM7ADA1NfVKZn6EmXefOXMmy8yiP0P9cd2PAwdYRWB5yvnzF8tHj55k3w8OMLMLgJiZ+rN0dUd/Z1plY3z8sGDmJ509e+73Z2fncxcvXvSrVX+Ptfg4M4uzZ89mmNllZtmfrT5Irruxf/9+edtttwXlcvW5xuB5xeK8Vkqljh8/HhLhhz3P/+jmzZsDAAzA9mfs6oy+6F5FtggRIQj4+8+cOXVgampaEJEUQpAxBoODQ+GuXTucMAzf5rru7zGzJCLTn7m+JLleACKi34ULF869t1gsucwsmJmstRBCoFQqqgsXprW19M4wDO8iItNXufoguW4kCABBRDwzM/8qz/Nv9zzPEJEgovgYGGOoVCrJSqUGY3g/M98RAaX/DPsgWf/PYGJigpl529zc/Dvm5+dZCEEJEIGIIIRAsVgk3/csQGnfD/4XM+eTkqg/+iBZl+PQoUNi7969cmpq9ves5TFr7WVSRAgBay2krGtW8/Pzslgs6VTKfabvh++JjPj+6Bvu607FkpGq5BBRyMzPePjhR/9tdnaOlVIilh4AFn4n/960aRMcxwlHR4cca4P/IqX71/W3KezPbl+SrJfhAEC1Wt3IzOOnTp3901rNIyklmJsLhhgg1lqUy2UIIWSxWLHGiHcAeBaATBSt7298fZCsA/FN5N1zzz0im81OGYNXMuNJnudpIhJtpM+CbVIulxEEgQiCAERiW6Xi/Q6AYGJiov88++rWulG34nl3Tp48863p6ZlbjDGc3LQa1a3kb2ZGLpfD+Pg4wjDUGzaMqFrN/9VsNv27zKyISPdnuS9J1vQ4eBASAAVB8Bpm3BoEgUHdDdytJEKlUkG1WoVSSk1Pz4fpdOqdYRi+iIg0MzvMnO3PdF+SrGnDHcCGU6fOfmF6euZxYRhyDJJGoLSSKMyMdDqNjRs3IgxDTqfTyGRSJ11XPRXAPABFRH5/tvuSZC0CRBCRKZVKPxIEweNjKdLzgxMCnuehVqvBdV3yfd86jtoeBPq3o3SVvsrVB8matUWYmceLxfL/mJ8vMrC01JJisRjHUeT09Jx2XfVTzPrVkYtZ9We9D5I1NvYRETGAZzJjZxAEhqgeXW+maiVVrmbvx9LE9/34fVEsVmwQ2Hcy840RIPvPuA+StaFiAcChQ3dJZnZPnz73mrm5eZZSLskmjF3CpVIpjq8I3w+s6zrbw1D/XqR29Z9xHyRrwDtCZJmZjh693QJ4UrVae2WlUmEAsluPVrtRq9UQhmEsXdTk5IwNAvMqZr4r8nb1n3MfJKt/HDlyxN27Fzw1NfVmZkiOtv5WEfYuJRSEqD/CUqm08LeUElpr1Gr+hyJXMPcj8X2QrHp165vf/KYGMFQqVV5cLM5zHF1P2hrM3DVo4uNioPi+D9/3Fz4vCAIjhBwNAv2OyA7q1570QbJ6x6FDh+Tdd99tarXgBczYHIZhvQxx6Wrcwt9xTlcMOiGEqFRqFsBbmPlZSduoP/ogWXVjy5YtLjPLmZmZV1erHiulbKeF387b1Xh8nKpSrVYXpAkAYrastZWe5/0R6in1fZWrD5LVOaanp0MAuyuV6g8Xi/MEYMnxCyKCtXZB7YqBUqlUFv5mZlmtVo3rpp/m+/rl/ZLfxY1+sGnl7RFJREGpVLkzQd4gG22RbiVHo7RJggQAPM+DMWbBiAcgisUKZzKpP2bmfwEwHZFO9Iu1+pJkdYyDBw8SM9OFC5PPD0MNKeWKLc4YNElPFwARhqF1HLWpVgvfQUS2b8T3OK/9KVhRKSKiGMlTH3740UOTkxeRSqWukBzNJEnj363ea/X++Pg4HMeBtRYAg0iYQiEnXFftIaIv9SmJ+pJkVYxDhw5JAKhUaj8kpcNKOSteXhvXxHuet6CKCSEjVzFRpeL9LjOPAHD7T6gPkms+BgYGRJ1L6+L2IPBJCKJmcZBu8rbaqVjNcruq1SqMqQuKiLtLzs4WbSrlfj+AHyGiWt+I76tb11rViud2y0MPPfKt+fniCAAWQpC1tisVqhVI2qlisTQxxmBoaAiFQgHx5zGzdV2HlBLnMpn0rQAqALhvxPclybVStRQRca0WPFcpZ9gYq1FnhV9UhL0bKZOMmUgpUa1WobVe+BwiEp7n21QqtdnzglcRkY2qJPujD5KrP26//XbLzGJ+fu4HgiCgmG8uCYpe3L7NJEzj9RJSDACgtUYQBBBCJIACqtV8a4z5eWbedPFiP6+rD5JrpccSGSGE9TzvpVG6iGimVq3QZy+ApVarNQBTiGrVM7lcZrfnBb9w991kEFEc9UcfJFfTHhGRwbytWvVcay232/lX7OFGiY9JaVIHCtTsbMkAeDMz30REQf+p9UFy1QUJM5Mx5kWFQn7cGHPNajrinK56vGQBpKS1hhBqwPf1nzNzvk9s1wfJ1VyUFAfpJiennz47OwcpZdfzvBg7pRU44usFQbAAkljCEJEolyvWGP00AI+NP77/BPsguRr2AN9zzz0CwKDve882xoCuhiHSRuWKg4sx6XbkEiZmy6lUOlupVH8xcgP3QdLsmfanYPntkSgV5cVHjhz96MzM7FAEEmo0rJvFSbpJOen23Dh/i5mhlMLo6OiCizg6lokEp9MustnUswD8e/0y1G81lxhqBRZH6siRIzhz5kxXeUEXL168zJLdu3cvGprTiDVG20kAoLXOZTLZEWOmtFJKXUPQLpTzep6HbDa7AKi6HWKtlEpWq7V35HLZ5+7fv7+vXawUSCKACAC5W265eWaxThxmpmPHjqWJyLt48WIhCAJzzz332LvuukvefvvtjTucjaPFsdF5raPHExMTqNsjM7uKxSILIS4LIC5iXptKiVavNUqfZDq953lIp9ONKfYiIrZ7PDPvAnA03vD68Fh+SZIFkJ6env3xU6fO3mmttUQQrTwm9cXMRCRhLX9hdnb+/jAMUS57+R07dgww8zkAh4moysw3ENG5Fp9M99yzb9WoCIcPH2YAkJJeEYaaOqWfXE3bJAgCaK3hOJeFRSgMQ1soZDdWKt478vnM3f2crhWwSZiZzp8/n920adPGb33rgXfPzs6/rFarLujEjTtb4+4ohISUdT++4zhQSiKdTsPzvG/5fjC3detmSClZKXXQcdyjY2PD0wBCAPcR0Vx0D/LgwYN055136nvuuUfs27dPoN7GmZPAXOmCo/j63/3uI1/3fe9pUf9D2cre6Nau6GSrNF6jVbpKJpPBwMDAFZF/a63N57MinXafR0Rf7KfSrwBIoj/zp06d+e8PPfTIr8/OzhghhGx8ePX0DEouAIqvEQe8rLUkhOBsNiuUUgskbFIquK6DbDaDup9ffLdQyHsAffnGG7ccBvCgEOIrzQJ2EXBoJR98wi57/Pe+d+Rrs7NzucjdSp3UpVYGebcGfSeQxPPNzBgZGVnwdCWGHh0dVGGoP+y6zuviLlx9iCyjdyvui3HmzPnXHjt2/CNnz54NhRBO40Nt9tP4fuLBLtgcTZICRS6XIykllHKQz2fheV51eHj4NIAjGzdu/KdsNvV1APc7jtJhqJ35+fm8EEKdPHlyfvfu3WFSuiyHPRPvvmHILzhz5vQ/nT177rKNolP2bjeFVo2t4jqBqxE81loMDAwgm802lv6yEIKUktP5fOZxRHSxX+a7zDbJJbXrYqpV6kWjAdtYn914XmPnJyKClHJhEYRhaI0xHAQ+isUiKyWznuffLKW6OQjClxaL83p0dOTCsWMn7qtUat8cHBz8AAB92223BY3gjsil9XLMwcMPP+oEgV4RG2Sx9k0SKJ7nIZVKNYKJtDZ6aCg/6nnBW5n57dEmet2z0y+7JDl9+sLrjx07+qFz586FUkqnmYrQaids9X+712IVIlLdONoROTI+lJQSmUwG6XQaQlBJKefBwcHCZ8fGRv4RwENENHfy5MlMsVg0u3fvNqh7E+wi50AQkb1w4cKnz5+femmtVlsgfei023crDdqpZr2cWygUkEqlLrN7ALBSiqy1M0ND+fGYnvV6lybL7r8Xgt1GSdH4oNq5RBfjLk0sGsLlNRvMzFyr1bhWqzERFVKp1NPDMHz6zMzsr2UymfPT09MfGRkZ+TSA+2N75f7773duv/123eviOHz4sGLmgRMnzjhxyWy3O/5iv3M3xzU71vd9pNPpxpoW0lqbTCZVMMbczcz7o43U9EGyDOPgwfrvoaGBIsAm1vOXEiNop6YlPTaN6lrCI7TgJYhBEwQBB0FgicgplcrbBgYGfvXChelf3bx540Gt9UeklF8D8N3JyckcM1cBpAB4nQDDzDQ5OekCGKlUqjlj9ILBvhxzsNwqWxiG0Foj7vib6O5LzOR4XvCefD77N/2kxxVIS2HmoU984jNHrOUxY/QCnWc3hnqz9yLvUFPvTaPa1U6ta3YeM7OU0lhrVT5fVz8cR84XCvmPDw8PfpKIPgEADzzwgHvx4kW7Z88e0wosicW059Sps188ceKkdV1XNOPG6qQSdaMydauqtTrWWotcLodcLregriY2GZ3LpbXrOv+JiD7DzDkiqvQlydLB4UZ1Cbfk8/nC9PQ0N3EzLkqKNC6yZosgeUwMrqTEaXZu1B9E1Zvh1EylUoYQcjAM9Rvm50tvOH9+8nMbN47/aaSKnWZmEV2TW8ylATDo+8ECuK9m/Uiv0sT3/YU0leR91gEv05WKdw8zfxnAdd17cTltkniWXWvtZa2We10oScb0xeysyb+Thn0SQMkfpRSYWdZjMuD5+XlrrRWFwsCLwlC/yHWd72it30VEH4kN9OhzFgz8Q4cO4Y477rDT0/N+vb966wKrVurhYu2PxXq5jDEIggCu6yJJTsHMslQqmcHB/FMAPB3AF67n4OJygiR2FZ4gopqUciABnBVzg/Yqjay1C1Q78QKNfyIXMwkhZJ1IoWIqlTIymcwThFB/NTtbfNHQUOH3ABwjokrS8xPnlWkdPjmqa1oTHiHf9xcI8y7fpIiFkKpaDZ6fy6U+f+DAgevWNhHLuHAZABzHOZnN5mZiQzlZ7HOtR6NKljBWobWG1hq+78PzPFSrVVQqFen7viwWi/bo0aN6enrmx48fP/31Wi34MDP/QORJE0n7znXV9wtBcZBydRukkQEf8XI1bBwkyuUaM9s3MvOmPXv2mOvViBfLuAAFAIRhmBJCpKxdXR6dZmpOKxUtljzMDK01wjAUQRCo8+fPm5MnT6YnJ6deMTk5tY+I7OHDh1Xdu1d371Wrnr8YaXct5yLRruGytRGGvs3l0iO+r58VbYKiD5LluZYYGMjVmunkK7GzNrNHkp8T69rx5zdy8Lazbxpdt0QklVJmcvKCqdV8w8zju3fvDpM77OzsnEyqc83usVGitZuXbnK2ku8lvYGNNkiruQvDEM35wIiq1ZCZ8WvMXOirW0tfrLr+i2phGD7iui6iqDdWu9rRjYoW/22tpVQqJfP5LFDPMgYAceeddxpm3pLJpJ9XLpeBVc7cngRqrHI1OkyISFSrFVZKPgXAsycmJnA9qlzLKj4PHDgg63q5e18ul4O1lteC6rGYEYbh/UQ0PTExISIHBQMoCEEDYaivaV17ryqXtTbZb7HR2WGZiT3Pf+3dd99tAKjrDSjLCpJCoRAZr5kpKRWEEKvKcF+WCRMEgDE/X/x2k7eN1ibi2OIlL96r953q/FzNaFeFEKJarZK19AJmHo9eln2QLHLcfvvtDABjY8M+EaC1pl76/rV7r9vy1Wap5IthbG92bhypTqXS2LJl62zycAAolXzH9+uUpsm11iS7uevP7UZVvdJ929wZ0U7lYmaEYdgsZiPCMDDZrDsO4GVEFMZOij5IljAcR9qFZJR1pmpZy2AG8vm0DwB79+6tBxWYRblcrYRhuCbVyxgksfqVHFJK1tpyrRa8/Ho03Jc7C9gCQDabPWQte0RIxfWya32ikl/BdR0AGIjXVzSPVCikv29uLoVqtWqxBt2lYRg29ltcWCfFYhmu676AmXcR0ZHriSxiuR9kLNO/RYSK4zjULj0juYs1UxM6YatVQ5zF6vWdzjXGsBBC1Gq1EoDj8WmHDx+2AKwx+i6lFIQQtvE63aiNzVSsTi2rO/FyNbqbG49Lvh9nIyQ9kpFHD9Zak8mk3DAMX0ZEmJiYuG6M95Xig3JzuRxfuDAJpdRl4nu1pY33aOCylEr4vjcH4HT8lTzPYyIK5ubmap1sjrUgTWJegYZNiDzPBxG/yVr7JwC866Uga6VUAg/gUxFA1sUkJvp7xJKCrjxm7S6YGNha64VNrSF7mmo1H8bgsQC2XE+0qGKZJ5r3798vichI6Xwxn8/DNliBa9k8uZSCD4tE7XeCNK+gtVmzm0DcRi7OGGhMn2e2ulDICGMQG/CyD5JFjL179wIAdu7czplMpl4/24Ubs1tbolUBVTcqTif9vh2Qo3NYSol8vjAFoBoZr3zw4EECgJmZed3qet1mHXSjjnZTxNWtE6LZ0FpfUfkZbRCiUvGoVqu9gZkdAPp6CCwuO0himk/HkV8NgsAQkVgvbuB4wSilgmRtRRxE9X2/Frd9W8sqZaPKlQCX8LzApNOpWwE8/3pJelwJSRK7gb8gpTQRZea6Mu7aULeK9bAJGGMWYiZXRuHZEgnW2t7JzBRL0T5IFjdSAwMDlfVij1wvI84ijrv2NhnS8wKq1bwfIiK+8847dR8kizDe77//fgfAlDH2Y0NDw2Bms4TrNWVIT+5w3cRhmgG1lY3SmFJ/5XGXf2CpVIpIsgU11tF0ios0+4wubKMrbJN2x3ZjfzXei9b6sphJYr4pCDxWSu1k5idG9yH6IFkkWLZu3ei4rrOsqfLXmqHdWotG0r24xwozxHrRLKMAYrPNhrQ2JpNxc0Fgnh6pnusaJCsSTIxdokqpTwdB8JMrJLGuKkhiF6mUEum0+73ISRE344wyf+26sr201mjsPxTNA/m+YWv1K4nUnzHzuk5PWakdwDI/4I6NjZ2WUprFfM5SGEJWAjyxQVvfZc1l9a4TExNkrVVEIlfffXndgCRWPS9XWUGe55Hvh09l5pGYDrUPkh7X1L59ExpAdWRkmGO/e69SoptzWqWht4qhtLI3liC9KPLojRPhh4vFEoiEXCwQu7UtFitJuz0vzuVKVixemnOIMAxNPp8dB/CCq+AEWn/qVqI13IlsNndgcHDoBbVaVRORWg8erijifpn9FUWkswBf83Ll5ZzjmAq1cWOqgwjw/fAlAP5vX91aJFAA2MHBwlcdR62XjPkFdbIZdgDS9Z362oFjKVnQza4Xx0uafA7VKZiCp0SxMNsHSW9GbpqZtxJRsGnThs8UCgUyxohm6lEzj1WzMtJ2lXzNVLBe0kB6WYB19hUx1OQQqZR0jWma+9iSn7hbqdCM7rWX89uxrnSa2yTjTOIZiWq1ah1H7QLwuEiayj5IepDSAIqRMXdMKXlMSrX62do6LMCEPZN0AfM999wjAMxobQ/l87lVkfm8XFPNzAvxkgUxausbgbWWM5lU2pgFu6QvSXpYaJqIigcPHpREdHF0dPTBwcFC5PVa/Z6fzp4zW0naI3fddZckoqox9msRAfWaVz1iqdmYy5XwcEFKiSCwCAL/pUSEw4cPr0tJolby4jE15tTU7D8QyZcyM8VG4Gq0T7qJTtfzmuwtQL2+PZKWJkrnyNbVrbU/GjuJNRJsxIFF3w9grd5mrd0G4HxfkixqronHxoa/MTQ0gDDU3EwdaPX3Ynf+xbpHO9lC8d+e59mkJDl48GDcksEQ9ebC7sYW6fY7tbPFlsLsn4y+N6QFCc/zWAh5E4BNRBSux3jJSoMk1tcfIhKHc7msWA/R2WZ9V6LFsy5LWWOgNKc5YpvNZqTvhy8GgIMHD647lWtF1S0i4mPHjqUAVAuF3JddN7XbGGOTXZX6Y22MRn7j5DMmAqytJzvu2bOnr271Onbs2CEABDfeuGP/wEAhNMbwWgZIog3jdTNiI17rpm23Ra3mIwz1LVHbuHVXrSiuwgRXiYjTafUlpcRx13WVtdZ2MpDbpWd06gzVi0Hea6pHs2BhXJmYdP32shH0OhdJO6Wxp2Q7BshmMZfG85LHJV+PPV1N2uyJWq0GKcUTAIzFl+yDpDd9Np6w4aGhkc+l02msVRqaBEib2lXpdEo068vSS/39ah7N8rhilctaRq0WbgeAiYk+SHq2SyKgVHfu3PnFfD6vW+m3a0DlIK01qtXqADOr+h5wSbUYHh6yjqOaxBR6l5pryS5hZlMoZCAlvwwA9u5dX8mOV0WSEJEtlUpZpfC9dNr9biqVWnO5PpeS+hiVSiULIN0oEa0Nr0jh6FW1Wu0gaUG8TUGg4fvhLmZOY515+a6WJBGHDh2aI6Lvjo1t+PTQ0BBMFHXrZpdtp5O3y01qdc5i7JgYJJENEAAIsMAmX4oWheBO+VDtbJVOeW29Xq/VHDYrie50X/HxSU6uZLOfYrECZr4LwNB6M96vllikPXv2MABs23bD/2W2HhHJSF256jbF4r1agDEajqNyALKoVyTynj170syshCC5Hskurszban6MMawB5Nfb9xdXaZINAHvs2LE0gG+Pjo5M9+qhWu6HvbjFzCIIAlMo5LcC2B3tqCKSKlYp+eUotVysR2KYZHVm41vGaD0wkHfC0NwdvSb7IFnEGBkZyQGgLVu2/PXIyCglVa5OzCfJY1o1uGnVtKYVK2LvjI4UZcVCag3n0tsUEJFVSn0tCIIIONSycWgnFvlWqlC7istmqmGzeeikkrWah3hTa+fhkpJgjCksTFYfJL3bJoODg9MAeHCw8G7XdS5KKWWyx8VKq15LyRG7fAExlLq0CGJKnUqlIpMJgWtVpeo0mnUJICJZqfhg5hcxs4t1RIF6VSUJM9PExIQgorMbN27884GBAU4Saq92fT658LXGJcTUO125+fyIu5jCqLXi3etgl5DneTDG3AIgs55aMlxVkBAR33333YaZafv2Lf+QTqcoDMPLaFBX8+KKd03P83Du3NnHJJrZMIDQdVEuFPK8HvPS2pECxr+FkAgC7QPw+ob7Ese+ffsIwLdGRoY+NzAwCCSKsZq5cuPUi2auzHb6fCc9e7HlsFEhkmDmBRb9aOeUIsGY3S2bfju3cS9p963mqLnKeOVctJrL5HWaqZPRe2SM1oVCtmAM9q4n4/1agYT37dtXvvnmXe/P5bIUhqGQUrZsUbDaVBgpJQYG8k9M3mJUEmCCIJiTUoLXcZpzKzcwM7PjKAVgx3oy3q9Z+sDu3bsJwEMDAwNH0uk0xbZJsyDgagJJzJMbBPrWyMYCEfHevXsVgEe01v88MDAAAGa9gqSxviQ5PcYAWusNMZ76IFnCiAjdTu3addP/zuVyplM6x2oyXOtAMV48f8xMuVxO1FWu9V8r09qVXC/nDcPgSVFuWx8kSzHgiYgPHTpUS6WcP8nns/+SyWSFMcY0E+Wxj7455Wbz1PB2C7XVOfHndIqp1Pmm/DEAw1Efd+zYscMAwNjYiBVCdrQneo3+N4uXdONkaHdcMs2+2XftXeWqc3ER4XEAVCK5tQ+SxY477rgjFILCJz7xye8pFPKm28683bYSWDmdnFEqFTMA4mQ+OnjwIAOA6yp1PbRhaRZzqm9gQBgag3WU5Ciu8UTT299+j1AKnx8czH8+l8vLbnqZLKbn4TLeswjDEOl0eiPqyXwgIhuXrVprL6x3dSvJE3zl3ATsOO4ogB9YL8a7usaTzXXKoSnncY+79c8qFe+51WpFdPOQrtVCJCIKw4CVcjYC2M7MjxJRLd45PU9/gJnfzMziWuSnrQIJY3K5lAPgCQC+GG3Ea9o2WRVPcWxsrALgyNjY6AOpVEoxs23n0eqU37RY6dMqVb3xPCEEW2s5CHAKgLnnnntE3FA1l8uqZlxV3doS7VLbu/1u3cSGGtWkVnGRbq91+cYHhKFZNwHFaw6SKHdLAji6Y8e2t+XzuXlmpmghdkzKWw7VYTHnBEFApdLcTUQU7Nu3b+G9gYEsp1JuBwP32qpKK/0RzIAxfAMzq0OHDtFaN95Xiz5gUU9l+PrOnds/Njo6Slpr00pdafRGLXXBLGLhsFIKRHhsfKm9e/fG9fxjMcBXm7q1nABp6KN42Zqqs6d4P0pE+o477giJiA8cOKDWKqG2WCUPzwCwc3NztGnTxj8ZGBg4lkqlFojs2mXVLpUtcTEM7UJQ1CPRPgkAojbNHNl4X6xWK18dGBgQ1tpVGVBcTrA0UVPJ83x2HGcbM7+GmYeZOX3nnXdqIjLMLJhZPfDAA278dwJ4cjVKHbWKHhwDmAcw53nhzwVB8KkzZ84Yx3GueLjJeEmzCH2nUt52x3azuJgRJTrWeaj27NkTNy4iIgqPHDk6b61uWgPT7Hs0k5KdbIFrGXhN0gw1uSfSOkQQyBFAflTrsCIEnQ6C4EvM4gCAIwBO33bbbeej81JRqYEB4ALwscrcx6tKH2BmPPzww6lUSn1heHjoY4VCQfZSC38114nv+/C86o1xZDm5A46NjWSFkFjtWQRLfVatjHfHceD7AZfLZau1yTHTLY7jvMla/li5XP1yGOrPhWH4TmZ+AhHVoqI1E3kJV50No1bTzUQuYZw/f15u3771dyuVysvL5XIqitBTr56pFbxP0tpAa70J9dqJUvLBep53gtm2lHbrBSSxY6Xx+0WbA0XdsJiZ2fd9C0BIKdNa8xPTaeeJ1ar/tjDU/6aU/ByATwA4TEQ6Vr1Q5xC45p6P1ejIDyMmxMottzz2F3fu3CnCMFwRabLYlAwAFAQ+hJBbAWyJX4vdwJWK95fdqizNnAi9uHvb2Wzt3LiLSZfplNbfmAoTt7NmZkFESgghrLXwPM/Oz5dNEITMLJ4J4F7PC78ZhuYfmPlHmDkbSRYb2y3X0uhfdSAhIrtly5bq2bNnz0sp/2xwcODDAwODUsdEtFh63cUy7KIUdYDKJOcwri3ZsmWLSKVSHNOCrrThvVg39koY/+1iVgkQCSKSRETVatXMzBRNreazEPIFAP4+CMJvMvNvMPPjiMhG0kVdKzVs1YaEt2zZUiUis2XLptdt2DD+nYGBAdXJW3S16ETjQrBqtYozZ86kmFlFsRICgHRayXQ6RUlmkZVSB69GrtpS7ZZGG6bhRyqlpBBEpVLZzM9XjLViF4Df9Dz/q8zm48z8TAAyUsevOlhWdd4EM6sLFy7kb775Mb9QKAycYwYj4upqJ01aZcAunVLoMhvIZLNZFAqFVwCwEUhi/fmo53mTruvS1eifuJoA0iwbu10hXTIzgYikEEKGYWCLxZrRmgetFa8IAv0lAH/FzHuiVoOcdB1f1yABoDds2BAA+Nr27dvetmPHdhUHGdvFTRrTQlrR67Rztzaj7ImPjwKFXP8c3EBE9tChQzLWoYnoSLlcfTidTi/kLfUC0F7YJxcLkG6phlpJ6cZzmqXgdCsBk88q7qBFBGmt5XK5ajwvEABe4XnhPzHzO5l5MGKJjGMtqZWULqsaJFHsxBw8eNAbGMh9rFDIf6BQKChdd5m0XExxKfCKTVodhBSGIebmynlmdm6//XbDzLRv3z4wM42PjxZWY9R9uaVqIz9ws1YPSwj0UiRdqC5ZjAPgbcbYrzDzzwDQkfdrRaX1WkhTdfbs2ZMlIn3DDRt+fvv2G78xNDSkrLW6Uw+TlQJKtBBEtVoFs94DIBe7Knfv3k31VgT6K0qpVV+luJQ5it3AYRgu/GitYYy5gsRuqU4VIUgyM5fLnrZW3AbgfdbiU8z8rCjOsmJ95NcESACkAODw4cN669Ybfn3z5k1n0+m0staaZlH42Ku0Urt4fP36wtBjqPMCAwDGx8cJAMLQfE0pB1ilxUfL2ec9/olrTGKgaK0XfowxWGrLDSIiIYTyfc+WSp4RAi+xlr8cqWBDUdqLuh5BUiaii9EubYjoH7Zu3fzCzZtvuCCllNZakyzvTQ6l1GVAaRWL6JZxMSmlIqBwEIQAsCk+JC6+2r59a5jPZ2GM6Zh23g3taasuVJ0oUlt9h8Wm7XejsjVTg2OQtJI0zQz6NhuUkFLIctkztVrAAN4G4KvM/KTIVsksp42y6kGSZAKMdgq3VCpduOmmHT8xNDRUVEpJa61pZodYa5t2yl2m+yIAbIyRlUplc/xyQnKcqVQqFaUU8TovVezF9rDWXgaWJGAWkUsnhRBULntGa9wK4N+Z+S1ResuyGfNrqnQu+tJUKBTKAP7pxhs33zU0NDTpOI40rejOiVYEKPV1T6ZOHySeCwCHDl1WhfdgEITzUdBs3YOk174vsaSLVbRGwLQDXVLyR5Ja+r5va7UwBeCPmXkfABP3xrmuQBKNkIg8ItiRkZEvbdmy5a58Pj/luinJfCnYmLRRhBCICOOWTZePu/AaY3D27Pn5+ruHAAARUV2lUCiE11sJb7dgaQaEpFrWKb6StA0jFVhYa1GtBhrAPVrbDzFzOnLLq+sGJFGiY7RTEz/wwAPu2NjQ11OpzHMzmfT5OlC4aZ5X0j5Zam3KpaIvyHK5AinFi5k59alPfcoAkK9//etdAEyEh5Op/t3swJ3yo5Zzh+9Eu9TNdRvbZrSLTXXrSGgES7NEykZHTfQ/EUFVq4FWSrw2Ur9uB2CW4vla8+mp0ZcvnD8/ffPk5Pm/LxZLG2J9tZm+rLW+otVyp0XbamHUKxCZNmwY83buvHFDIhvYAZA5d27qTeVy6fdLpZJGnYeqrQ7fice31bndvtbpMzoZ9p0+p6F19aLvpRUfdNLubBW8TLyvs1lXGWO+K6V8HhGdiwK9dl1LkhY2ynYAwQ03jH19584bf2zLli2SGdIYs+D1SsZM4r+XUnt+uSpHqFSqBsBw0j4lovkNG4ZNoVCA1nZ9cwxdBdd0bLfEz60Lz5yqVAItpXycMfYAM49Hqpe8rkASjZNEVL3nnntEoVC4b+fOba/btGn8XD6fl1pr3QgIpdTCjtSLStHqMGutcV03E4bhi6PmNYg9XFLKA/PzxZJSQnF99MR13I7NpJNLeTGvd2uAt+sA0Iua1QsRYbKxaexWb9ftqz7/QlWrgZZS3GItvsTMj4k8pPK6AUlko2gAuPfee+2hQ4cMEX14166bXr5586aHBwYGL4vMxxMqpVzweC2djJus4ziiVvO3E1Fw6NAhFT0IIhLfJMK8UorWu4erV8N9KefHUqUNGcXCs5VSqFot1ELgVgD/yMxb41r760mSLKheUf7UJgD5TZs2/Kdt27Z8aHx8gzLG2GSsIgbK8qTNQ87PF1Gr1V7IzPL222/X8QNgtjKbTRc7Bfj6o3dvWOw67jSfzIAQQnme1gBuBvApZh4GILqNo4h1tIMx6u2RHQBfP3z48EMjI4M/t3Xrpg9t2rRJGGPJWmuSaSuO4ywHLRGFYYggCHcm7JK47Z2pVr2PZrO5mBGmD5JlkDCNmRJdqnYxUJ5sLd4XaSDyugJJNBFFIjpFRKXdu3eH5TKy2WzmVx772B3P2b5921yhUJBhGIZExHHsMXbRtproTomSkUhHuVwJUQ8kStR5uBQAbNq0MUylUk07BzdL1e/EltKqTmOp3by66bjVjQeukx21FLWs8Ts35oy1un79uLpEqdUCTcSv0ZrfHKWwqOsKJI2SpVCgyX379k0D+Pq2bZtfsm3bts/ccMMNTt2eJxu7Fl3XvcJz1a3OHEkS4zhqk9b6udEOxZFEQy6XPhsEdRKEVl6ype6o16st0ywNqZWXjCiuA5LS9w1Lif/NzLdHQJHXJUhiO+Xee++10Vr+6tBQ/hc3bhz9haGhoUoqlRbWWm2t5Vj1ardbtdtpmWEzmSyYeQQADh06JABUIg/X3wdBUIziNtwuQbHXBbIeVLfl4iWIpUmbVnULawIAG8PCGPv3zLwBdUoocV2CJFFjoJlZTkxMPFIoFN7z+Mff/GPbtm1+aHR0VAkhKE6QrFOX9v7AhCBRLldw8eLsLcxMR48etbgUqOVCIeevJg/SevaMtQNKApQiDK2WUmwF8FuRPXt9giSaFBPVRZu9e/dGoJn47Ojo8NN27Nj6B2Njo9NDQ8My2vVtXCjVKmbRwm6harUKgF8OAHfffbfBpWajntbmM4VCAWjoo9ipDr/bhdSJAqhdCn5r9aQzq3wzQ7qTxGg3r93cX7uofLf3EnslPS80YWjeGBFNtHQLX1fZd5EdYojuNkRUUkr9xo4d2160YcPYXw4MDJhUKiUAGCml7bVASEqBYrEUJuMhe/bsEURkh4eHLriuC+67tq6mqt2pdp+YAceRwlr8ZvTc6LoHSaO9AiAEcHh0dPD1N9/8mFdv3nzD4S1btsh8Pi+EEBrobl0zs/A8z2QymZ3M/LI4pT8uwMpkMsettRyRFvRX8CoASt0rKWUQWMvMzwvD8OWtgozXLUiiaL0hIs8Y6x4+jE+Mjg69auvWTb+0deuWb+3cuVM5jkPd5ApFqgEzszM/X84ldiQLAI4jPxtFiK9pbclatWWWg4yvuePDRoV5xETq3RFAuA+S5hMW3HYbBQC+R0R/ODRUeNamTWM/v3Hjxu+lUmmOF3szvT1R0kue56FWq/5gYl7jE6aVUo9GrmZuPLfRc9YLlc9iFluvXX+79UR1U2LQjBOt3We0s42axZTa2TxXXqNuxHueNlJiG4DXRZtdpg+SFuoXEekDBw4oIqoQ0Xu3bbvhHSMjI2SM5m7qMrTWCEP9rDhWQkR8//33O0RUcRz1uch4t/3ZXtqw1lqATdSEtmOn3061/gAEM0QYml9h5jSAoA+SFupXZGwbAHzhwoU8gH9h1l/OZLIduwIzs9Bac63mDTDzDY09zAcGCtV2pHr90R04jDE2m82JXC4n8/m8zOWykpmpGQVut0QfQggRhsY4jrwFwA81Zgr3QdICLP/yLxtqRHTqhhs2/vXIyAiSfVJapIuQ53m2UChsA3Br7PSKEh6V66qP+b6Phs5OTZkQ26WbdMMUv5impJ1cq4u1G7p1Dyfvpdmx1lqTzWbF8PCAsDb4jtbB14zRX/c8/z4hCAMD2ZZVqZ3AkvzMMDSvjwOOfZB0GHv31hvzZLPZTyklJoUQCgC3ClbFmcWlUhlzc8WnAMDBgwdBRDwxMcGu6yoppXcVQL6WN6hm4IC11oyMDEgh6CAR7kynU09Lp1PPSKedp+fz6e/L5zMv1Np+KZ1Oi2Tn5m5VryjhVYahtUqJlwF4Zv3lujTpg6S9RFFEdNp13Q+Mjo4SM3Sc79XqIVtrEQThjyZff+ELXzgI4KyU4tODg0PopLr15/4yKWSHhwckgN92HPFCIjqIKPAX/ThE9HmlxEuk5D/N59OCGab3zYLAbLn+DPGWpBeyD5L2wwBMGzaMvV8IqhBBtXPhxjbH3Ny8YWZx8eJFBoDBwcEaEZ0dHh4qOo6KNq++bdLZBmEzMJAXRPgjIvqNaOJklEFho59wYccX4n9ai++k0460PdZn11U9AWaAGbcx8yCiNn99kLSfOMsMQUQnhoYG/7+RkRGKGSOb67ksS6WizWTSzwTw+Lvvvjum3fTqD1F9KAiC+EG31OW7YWHsRZ1YiZ2+lR3TaFc0kkM0KwlovPdoTk0+n5G+H94H4JeZ2UGdS6uZFLZEVAGQFgJvrNsmV05SsitA8/dIhqG1UmI3gB+Ic7r6IOliQ2NmGh0d/l1rzTwRSWMMN1+gdTUtDI07N1e6OX4ZUXCxUMjMpFLuQsPR9ZqouEzqFjuOguPIL8bM8a2YThLSfRbAfQC+kMulaJFqrQVAWtsfiy/fB0l3tokgooujoyN/MTY2RsxsWnmZ6jRDBsz2NZHxTriU7HjCGPsf+XyemNn2y3mbS8JoXoQxDNdVE5G3qRv1ya8z+vP/IVq0E4Pqmx1uYeYUANsHSZfPDgDGxkY+aK0pA/UGM60egjEGc3PzWWaWFy9eZCLiqCVDZXBwYEoptXDN/ug4Up1S2RNDAkAY2kciwPWMEiKSYciQUjwdwE4i6oOkF5AAeHBoaHAin88T4sDvlZOs5ueLTETPBbArskvE3r17LTNLIegBa+vio1Of92TKfidG+haeoZb2Trv32tkaneygXpjq2x+bjIbXF3sXi56YmaTE45rdTyfSvcQ3MgDY88wL+t6tHlSuOPltbGzk/el0qsrMQkrJzek3wdYi5fv+LgCYmABFKpsZHCz8v8HBAiVbMvTHlaATgqyUQBDoV8Q2RxfJoZKIWCn147HjZbF3AIBcVz6xD5LexuD09HQOwOHx8bE/HhkZIa21bUaXKoSwAOD74UsAYO/eOkAiT9ec7wdnlFIC/TyudpJRlMs1ttb+GDOP7Nu3r22JLTMrIqox8+1SiufUamFMyrGYu4jUZk19kPQ2qqOjo6JWqw0PDOTf67rqYdd1FwzwxgetdYhSqbyRmWliYsLWJcoECyEOp1LusWw2R/1gSXOVJ263FwQhS6k2W2vft2/fPgeA29iimpkpCihqZlZBoN8jBIYilXaxolrU1WE8lZlzfZB0/xB9IprLZrMniejsDTds/s3x8XER53Q16L2qWCxC6/AlAG6I7BIaHx+niILok67rxDUtPedNNSt5bdYaut15neyMbuyKdrZMO+LsdnZKUioLIUS5XDFCiFcD+BDq8ZC4RbWMMrc5CigOWotPOY56VqnkGaJLUqR3+lVBxgBCiCcCGO6DpHd9WTAzua78ErP921wuq1r447lW890wDG+K537Pnj2xl+w+x3G4GwbCvm0i5NxcOQTwamPMZ5n5jTFVKQDJzFu11q8zxn5bCLy4Wg2MlGKJXZuYrOU4HHlLHyS976Kx5Di3bdvmd+ZyuVK00LnBK6VzuRyFYfhSAIj6vJtIVTikdXjUdV3Vt0vaD2MMpJTO3FzZMMs7mfFn1ar3aBDoCc8LDnpecIxI/gUz3VguXy5BlgZQa5USMgzNk1X/MSza22WJ6D/m5+c/7Lruz5w+fTZUSjoJlYF8P8DcXHlLZLCLyPAkIipNTk5NVqveTa0IJ7ptQtqNGtPu3AZgd3XtpZLqdXO9pApWJ5UTslwumyjb2nUc+Z+klKhUPGjt2Ug9k81YJJewGQoi2tKXJEtUvQYGBt4lpXrEcRwZ9b+IH7osFosIAu+VAIaIyEciRSWVcv7vwEABjTZNfzS3o+I5Jar3cy+VarpSqZnIXSuISHRrc/Rgu0OIfu7WUtUuIqJTY2NjbxkbGxXGGI6N8foxYN8PCcBNCd+ijcD1hVqtWhJCSPSj7z1PPwCFiHd5pT+sD5LF73BERGZmZmZAKXzeceTbBwYGpdbaXuJ1sjqfz6dnZ0svAoDDhw+rOFkPwPdSKfeC4zjUB0lvKls3nrulP18TSSbc1gfJEuwSABgZGZk/fPiwuuGGjZ/PZFIXhRDSWsP14iwpSqUS5ufnniOEwMTEhE74+B0i+clsNou47LRZKW+jft5pEXXDiNKM27jTeb0wOnb6/HbXa8ei0un7tiqHXhxI6r+tFaYPkmWQKLt379YAHrzxxi0vKxQKtXp8i5mZRa1WAzM/0xizJSbvRj19whseHvqG6zomQUvU00Lrj5XcBBe8a34fJMsjUZiIigBO33jjjX8a2SeW6m6w0HXTaWPMS6NTJCJO4EzG/USlUikJIdT10i5ujdmcUIrO9kGyTLYdM7tTU5hPp9UHCoXswdHRUWnq/l3heR7NzMw9MXIFWwDpSO2q5nLZ40opRDSo/ZlcNRpC/bdSotoHyfLsOgZAODaGChE9ODo68qZcLnNSKSWFEKhUyghD/WoAA9GxHuokEyadzv7d8PBwS3KIVp2xulAD2+r9vQKyXRlxO5upUzpIL2n23dxfp07F3aT+NNyq6oNkGdWuuE+4EOKRkZGx142Pj3mRXmuq1WoBwONjyROrXMPDhX8ul8s6Stzri5JVYo8kHkVfkqyEVJmdtSNK4YHNmzf+z+HhETLGmGw251Sr3hNixnlccvt+QylRIRJ9K311PUdpLWCM+UYfJCswBgdRnZqa8gF8dHR09BfGx8fdSqWCubn5J0QGuk0UcgXZbOZf8/mcZUYIwAohOAJR7CVb+B8JOqJ26SGrrX6+F1XqWnv1mBlKCTLGBlLK7/Rzt1ZmQXiR3VEC8N5azS+ePn3ug57nv4iZc0RUiSUKEekgCL5orXhJtVp1HcdJkiEAAKSUl9klxhgtpWQslLYyiAQxM8VFYI3XWEw33G5KhhvjGo18x+36TbZjiY/ytVreazsqpm66GrdnqBeMejCYATHTB8nK7kh05MgRN512P1oo5F6ycePYXgDPAPDPkV1iIz6pDwmBVw4NDRSkFFkpVV4IAa21CgJthCAGBILATzHz4Pj4uGIGfN+D53kLoAhDraPFJeKoPyVWw2ISE6/PYVkIQUKIrwGY6c/YCoOEiLhYLI4VCoXbjMGtUuKTRHQ2fi8CiQsgj3rH3gCX8pEy0f+x52vI87zdjuPcUi77olarPtl1nedZa9jzglw+n98YhiE8zwMRwfN8MFsthIillui0CzfzWnVzbDyalTN3I0kayp+vkCSdSCl6fa2dJGFm7bpCaa3f7zjOf+tLkhX2eAFAoVCYjjhsDzLzQMMxITNrANmIhTBpSDR27b0Q/XwxfkHKOjWnMWYMwAvK5epGKcV/McZIa83jBweHlOd50FqjVqvF9g6irFlazi5S3dhBja7pVnlYvfSrT6pU3TLCdPoq9evRWeAqZFD2xyWpgkvRdgnUWecLhQKVSiW+88479f79+yWwd+GcvXvr5HZRRWPsFRPHjx+nHTt22ImJCRN1+m31mXsAPKZUqr5C6/BGZjzBWoYxBtVqFVGzIUlE1EkCdCNJ2v3d7L2k/dLN8d3eQzsJ1Y09xMxwXQEATyGib/ZB0qPq1M0xkddKTEyA7757Ieu36ZBSYKklJQcOHFB79uyh48ePy+npaXPHHbfr++8/pO64444wcW8FALeXSpWXE+GpxWLl+4aGhtypqSlYa20U55F9kFCUt8U1pcQtRHSqD5KlSwccPHhQ7tmzJ96ZrxhCCBhjCMAdAMZqtWDIGMAYPRgEtR+qSwgOUW8pEBAJywzBbLW19igRDWezuW+n02nfdSWhznn7kBDi0eQDbrivFKKai8OHD9d2796dA1CMCaeZ+Q6t7c8Wi6UXS6k2hGGISqWCiGhBxqrY9QYSANp1hbTWfkYI8SNoxrzdH03BIAAMA5iJvFJxNZxuOK4QGeFPCMPwcVNTczuI+E5mHqnVfArDcEcmkxaumwIRwRgTGdliYQcjSj7IuvvXWgvXdUFEcBwF3/fheX4xlUpfVIpMGJqPj42NnHIc6QH4FOopL+cb7i0FwBw+fFjkcjmxc+dOj5nzAJ4A4GlBELxybq70nEwmi7m5OTCzkVKKpFu52SJslrkcu4KbOQJa2Q6tGFfalfZ262jo7EBA1HKhzmafSklpjHmTUuoDzCz7IOkSJGfPnk1v3rw5SAIjSlgsBEHww75vbpybm72bCOPz88VNw8Mj5HkefN9f8NQEQQDUA4k2im0sWM6NLQviB1dXg0BAXdWLFo1QSgkpJaSUyGQySKVSMEajWq3NpFJOJZPJfdR1xfdc1/0EgDKA/OHDh6u7d++2kYQxpVJpsFAoZInoJDNnATwrCPSPzs7OvTadzgzMzc2xlNJGkqXpArvaIGkHhMWCJBGcZSklhEBJCDyViB5l5n4qRCdVKpIYJvH6IIBnl0ql51+8OPuDgL1Ja1tIpVKYny+C2UJrDSFEGBkoItHPhKLRlYcmrjFp5hHi+oU5WpBxCjEppRQRYXBwEMYYGKOL6XT6oXQ6dSCddvcDeBRAlYhiVzMzs0hSgjLzk2u14LeCIPhhaxnz8/PsOA7HLuRGVfJqgaQbcozFgkQIgjHWpFJShqH9Z9eVz4/6yJg+SJob3dQAjBsBPGt6evYHi8XSS5h5q7WMSqWCMAzBzFYIYYQgGauwjRKilSuz00JptYO3Oi/Bdm8AkBBCxpJG69BmMpl/y2YzX1RKfJCITgDA/v375d69e+N8MgHAjbICnhME5pd9P/jhSCpqKaVaDSBpzCZYCkguPWdrXFdKY/AmpegD1z1IoiAeiCjpAVrYUSNJ8vzp6Zn/UiyWX1apVAccx0W5XILv++w4jhH1lUCNRm6rB94OIIsxSJsd2yQNJM79sgBULpdDJpOB53ll13X+cXh44P8IQQdiu5WZMxGnroiymtMAfrZcrvwEkfO4mZlpFkJw9N1bVlO2W7Dx4m5lSMevd5sqk3QEtLqXdq/V7wkgYus4ggE8g4ju74PkUp9uPnz4sNq4cWNqbGwsNrz3nj8/eXelUrujVquhUqnAGMOO45goFZ5aLeJuF/lKgKTdzppYoJG7V8jBwQFYa5BOu/+ay2XfD+DTRDTDzO7BgwdtFJ9RROQz84jW9hd8P/j1Ws1DEARaKaWaUaeuRZAQkVEKQmt7WClxB+qZDnWb8DrXshZS1pn5KbVa+NPT09Mvr1aro6VSCdVq1aZSKWa2IkogXEg27N5z0lmduhogqcdk5EK/wMghYI2xolAYoFwuA631qVwu/QdSyr+IypEJAD/88MOpdDottm3bpgD8YK0WvMtx3MdduHBBSyll0shaqyCx1tpUSgoAv0xEfxBLkXiRXI8ShCKJYQA8fna2+OtTU1PPCUM9Njs7CwBGKUWRft5VU5ulgqSbc7uJSbSTJM3shWgYZobjuHJoaBAAP5jLpX8bwN9cuiTZiL09jFJr3uF5+i3z8/NgZiOEkO0yfru1Sa4FSJjZKkWCmb8upXhmpJoupBWp6wgcYmJigmLeK2Z+9vnzU/suXpx6htbarVYrAGCiDFrZiq29V7rODvfU1mbpBqDNyl9b/W6VPo96agqM0XZqaspmMpnHSyk/ppT4GaXk/yaiv4433MhWKQL4WWb+N6KB9waBHqtUyoZIdMXk3kvqfK/p/W3VhtZGuxWCBGD/PO4jk3T1r3tJEnl8nNhAZ+YdU1Mzb71wYfKnK5Wq4/s+hBAmcm9SN2rUYiO+7XbYZrUTndpANwJzMV6xy+8lTsmAtdZyLpeTmUwqzGQyvysE3hkZ9G4khf1IqtxUqwXvU8p58fT0tCEiGbu8GxMYu5WcvcRFOnnaWkmaS/NGVkqQMWbSceQTAEwlpQiwzhkcowYvFD3M7fPz5V/63veOHD5/fvLnp6amHc/z4grBrukyW5G6rYfN5HKNR0jf983MzLxTLld/Iwj0t5n5lVF8pQogfeAAKyJ6NJNxf1ZK+vORkSHJjDAunVytlZENz8wKARJC/iERXYykKjcarusNGAqAAwCVSmUwl8vNGmNeNjk5/QeTkxdvnJ2dgxCkIx2akgu+mS7c2JCm0662HNHglZIkve7e8bWNMTadTovBwUGkUvJ3APz+/Pw8DQ4OlgDYYrE4PDAw4Ftrf0sI8dYLF2ZABG4MnHb6u136S/J+Wm1OrWyZZs/PWgaztamUpDA05x1H7orAj3UNkjhKPjU1lR8bGwsBPPHixZnfunhx6oVTU1OxgSkaQ96N4riVEdlrSsRaB8nlXjO2zOANG8alEPQtpcRLiehMbMwnNqi3Vqv+r/t+MBiG4WVAWS0giTMWiIQlslIpexeR8+lWmd7rTd2iycnJ3NjYGAHYe/z46c8+8sijL7xw4YKpi1VxhVrVTl1qZvhex95yIYSQk5NTYbXqPcnzgi8y855IlXWiDYqJ6A+y2dQrstm0F+WbrcpJI4J1HEhm/ngEENGqFGLdgOT+++93AOQ3bNjw2FOnzrzrG9/4zl8eP3582Pc9E/nyRQ966rqyNxYplZt67IQgp1QqGc8Lbg5D/Vlm/gkiCg8ePBh38nKI6IuplPOfx8aGRRe916/Fd2NmJmtx2nHk25k51w7Mao0/yByAgZMnT3rbt2+fZeaXnjp19g/OnZu8qVwuQQjBUiqZCKB1XPiJZMSe3IyNlW3dlpx2AmujROs2wt2MxaTbDaLZeQ22m/Q8z3qelxobG/tgEOhhx5EfZGYfgBe5UP+Wme/K5bJ/V63WqLFcuFWdebvcqk4ewHY2YfQJyXR4BeCDRPQgMw+0K6hb65LEzs/PezfeeCM8L/il++//1vtPnTp9U7lcjil3qLtuq9RnEel9CCLiqalpA4g/rNX8NxFRLXKamChi/elcTr16fHxYam301Z7jK13EBGOsdV2pjLEPAvjjY8c4HcV9sO5AEmXr+oODgwNTUzP3njx5+vfn5+fGa7WalVIoa23XLt1YejRKkf7oqIoRwGJmZsYC9K5KxXsrALlv3764o5cicv4WwO9u2jTqGGPNtbDrLnm0iOvpZtZKKd5ARFM7dkB33A3Wogdr//79MoqcFx599MRfHT9+8mePHj2qiYillKIdsVl/LO/CE0KQtZaKxbJJpdx3+755y7333msPHTqkAJj9+1kKIX4VwLsGB/OSma+qRLncE2i0UpBCiLcT0dcaI+str7EWn09UJnvz0aMn/+zcufNPrlTKJpVKySRzYStDPNazk1HhXnTcdnXS3erHnZIVG1/rRj9fTElrM4aUbuycFin6LKU0+XxOKEVvS6Xc37eWHQAxI4v2/fBfpVTPnJsraiKoXvLaFlsnknhPu65QAD5ERG9IJjCuG0kSRc9l5It/6ve+d+Rz586df3K1WjGO40hjzEKGa6tdrxEg12LnXa/qXCRRZKlUBjPeZS2/LoqfyGhjU66rXm9McNJxpKgXqtFKrpfEc4dxXaGstfcD+Jk6dRO6pqhZc0+sUvFeeezYsXdPTU1v09poIUjFEkRK2Tbg1Cg9rpYk6T2HanVLksb7iBkXL+VCCcpmMyaTcZ8VqTUOAB2lAN2htbmvVKoagEWiknNZJUmcZsMM4zhSAvYhIcRzI/bMy8qV17wkYWYRSZAhZr756NHj7714cWpbGIYGYJWUHu1cr0njfLm8JSt1bhu6m1VplyRtQCFIWGut1kaFof4LZh5HvSQhz8yj9Yo//PrQUEEaw3a5pWtyDRhjrZRCCoFACPGTEUBULwBZK+pWxvO8nQCe893vHvnC9PTU5jAMTczgkXxgl4tYvqy4pzEfqd2u2wvDerfvL9bY7Oa9xQKwUeo2evgaM3ibSeEkUBLHylqtZqRUtwaB+Vi0KA2AKjNnHEf+nu+H34wMeUOEpipw4722szfrvy95K61lm0o5gtnOAXj2kSNHvhZJEN3r81iVIImzdyM3r5dOpzc9+ODDf3z+/Pltvu+bKL2k6eJIBg6TLt617knqBqTd2j8rFRe6vF2EkDMzcxqg5wdB8KtEVI2AogGYdNq5SwiadhxXGmNDay0vduO4tBnW902tjc1klLDWzjiOfDYRfX3Xrl26VwmyqkESUW5y9KVufuiho399/vz5G8MwuKwCrtOQUrarxltTrtbkYmjO9FHPTo8WomVma+s7hkE9uGejfvGGmQ1zcy/Hcqh29TmvJzwWi/PGcZzfYeaXRmn2FnU2ltMA/0o2mw6GhgYcAGStNVhCrle9jyuM60phLY4rJV5GRA/04slaE4Z7vahnLlurpQYymUz+299+8JNzc3M3eZ63IEGaGWvJBdToweomm7YbN2cvWby9FF8txtiPjG5zaWETE5HKZrMAGELI2CQGERYM63izYGZUq1UrhLCI0kWiOZOdmpJ2clw0PBebSqVIKflIJuO+EJicAjb4ABwiqjLzEwG8oVbz/1sqlUqXy1VYa01E4i2S142/Q6sMYmutcV1XKgUfwEuI6IvdxkLWGkjylUoln8vlfuT06TO/8eCDD21htiylolbdihptDaXUkuITqw0k8feLiBxsnKCXz+eFUgpCSLiug2Jx3rhu6ttSStd1ZUQ+t8D8qIjIEsHWaiEAm4rKdKG1gdY6Bg4DsBHhheilJqTZvUe2hB4fH1a1WvhnmYzz33CpZj5J4fQkAG/x/WCv67qDQWBQrVZN1ExHtPPG1V+HzmYdZYydlNK+isg5kEzjXzcgYWaKyKeHTp06+5vHj5/8qXK5tECI1spobAwSxq7g9QCSxOtGa02ZTEZkMpm4Q+x/ZDLp6TDUfz4+PlIEMEtE/96qLiKmTo3mOgXg+QBssVgZI8J/CUMzyGyflk5noLVBqVREBBgbqSzUC5le4tkwEdl0OiVdN/1016WvJ0glLiMDZOZdAF4VBOGrXdd5nNZAuVxhKQXHmdxNPsdks660Fl8WAv+ZiE706uZdEyCJxCnVk+Zmfu3YsRPvuHjxopFSNhX/zUASc+M2U8HWsCTR1lpVKBSglEI6nTrhuuoLqVTm81Lic0Q0l7yne+65RwDAXXfdJW+//XYd5VHh3nvvtcn39+3bx41AitLanxcEwdYw1K/x/fC56XRGMgOlUhHWWp2syemGhC/x7Ewul5XM9lvZbPoHIgM+iGInKrZFEmDJAnh9EJjXSymfZi3D83wAvEAKWD8XNpdzJYCvAXgBEZWWQ8VadSCJUt5jNsTvv+++b3x4dnZ2BGBpbZ3VvB0RXKxPJwHSygBuFWBsFmfpdqF3Ak8vuvyle6mb3cPDw8IYjUIh/6mhocIHAPwrEU3H50YUpQtT2cvumSTo27dvH/bs2SPuvPPOJCH4LgBPrdW8V5bL1ecPDQ0PT01NA2Aba0CN99+OAYYZZmRkUDKbX1FKvavZbt9EsggAd/h++DtE4nmuK1GpBLDWhlIKJ5t1AeCdAPbFjovlkiCrDSSbvve971VuvfXWHQ899OjfnTt37ibf9w0A2a4DU3IBKqW64txdzSCJvisbY3Q+n3ccx0Eul/3I0FDh/yOiryQXd1Tg1LGx0CKfh2wEHDM/w1q8plqt/jgghq21qFQqNpo/kXQItHHZ2lQqBSH4Yjab2UFEXqvvEEk1kQCLArBba/u2MAx/LJNJkTFmWkr5C0T0V3Fx10rMB60CgFC0Az3u7NkLP/3II4/+VDT5ql3wL/lTp8sXbYNrqxkkicIma4wVmzffANd1/j2fz7wLwCciI1dF7lNeiYXQ4tkIADQ/Pz9Qq9WCG264ocLMmwG8wvf167XWtzMDlUrFRt4oageS6HmaQiEvrTXvTqfdX5yYmBAdWtrFXMtJwD4VwF0APkpEj0T3uWLzshpAEu+K//U73/nuB44ePWrT6fQCCXU7kMSGeiNA1iZI2DiOKzOZtLd58w3/Swh8hoi+/PDDnNq1C3opfv5lkixpAKmIK3gEwBCAp2htfrVWC27X2iAIgohZv+1zYCJhC4WMVEo+BcC3GkHQDiyoZxSHSRCj3vNlxTaOa1q+S0SYmJgAM9/y0EOPvG5ycpLr3LssmhGKNS60Vtm8rYKNrRnFueWxnTrBNnMOtAsIJq8b21DWWjsyMiodRxwfHx99LRH9GzOryAD1V4FTxaDePrsSSf4ZZi4R0VEAH2fmt4Shebsx6fFisRjHXaiF3UXWWpZSwveDN6fTqTdHi73TPcSkErZZe4yVHOIa7k5krRV33323KZfLLyyVys/2PM8i6kzb9qYbpMdaGldmqbLJZrNieHjw78bHR18B4EjsnVlOD80yqsacIPyT0Yb2PseRT0un1YcGBweE4zhkjDFtsiJkpeKxtfxyZh6KFj71MIf2akpWcQ0XC0cTPvbII8ffODc3Z0WXBQZruSY9mXQZhsYMDw/LkZHhT2cy7k/Pz88fBzC/2sDRsJsnf5s4KAjgFBG9IZVSd6ZS7vENG0bjKsRGNzOklOT7vk2nUxt83/+5qLf8qn2g4hotFHHu3LkcM8vTp8//vOd5T/R93zaj/WnGDtKqqvBaSIVu7qGZOmeMCcfHx6SU8veGhgp75+bmvMHBwfkov2mtSUcbOxeI6GA2m3o6Ef730NCgQj0nyzZRYUWxWGFm8T+stRsSYOuDJG6fvGnTphDAHZOTk6+dnp5mKaXopO+3SpVuRbPTjT3SzTGd0ufb9wRv+p4eGxt3Mpn0ZzZtGnsbEXnDw8Nzy+3fvwZg0ZEjZpKI3gLg1ZlMupLL5YQxxhpjktkRVKdPdXIAXn6tNZtVBRIi4kOHDmkiCmZn5+8Mw3BnbIx1yu5da7ZIM6PeGGNzuZxKp90/HRoqvKZarW6Pvvu6qOuN4zfM7ChFf5PJuM9Op93juVxW1LOPL5HeCSHYGHCtFvwnZqaJiQnugyRStQYGBgQzq+9+9+FXz8/Pc7J7VDPVpDHDt9Vxq30YY2w2mxUDA/lHhocH3lapVHKZTGY2Uld4kfNJEcjiCs7LfvbvZ7l//36ZOIauEiA1M8uDBw9+Rwg8P5Vy7h8ZGZLW2sjeIgBQpVKFrLV7ADz27rvvNqtR5boWLmDatWuXvnBh+i3WmicEQWAjGtK2ak9SinTT27uV+tWOYLqVqtVOUvSg2lnXdSmfL1wcHR1+KRHNM3OlVyM9dn8ePAjaswcceXl6Btj997Nz++2I3aq8zKpezAtsmDlXqVQquVzuOVrb946ODr5xamouVEo59e9jTTqdVb4f3gXgj6KN217XIIkm7sbz5y+8a3Z2lh1HUVIotOt21Izmc60May0PDAzYkZHCvUT08IEDB7pOwouBMTExgUbXJzNvADAAIO953iZjDJilRtSimjk0gDKO46h0WsVMhSERfafZZywHYJLnE1EF9RgLALwpDEMeGxt60+xsOSRiBwAFQQAi+jlmfn/i2OsTJJH3w5TLted4Xi2KtHe+h7Xq8k04HEw2mxWZjPv5dDr90QMHDqhkImGsNsUxiNh2i1JRZDKgyMw7Adxaq9V+AqDszEzxMcbox6ZSKafec4NxueZGAAyMMQhDASEIWptapVL9V8dRxx3H+TCAs0T0aOIz0qizm+jlyg9L5GL9ZBiGGB7Ov2l2tqSJSPp+yK7rbAfwZCL6ylIrCde6JDEA+Ny5c2+oVCoy+r8rgKxhvipmZnIcWRsZGf6Tqakps2fPHtPMoZH8nfAWGWZ+GoA3z88XH3Px4uxTUyl3wNqY29agVvNRq3kshODG3iVxcV+DAySTTg89n5ng+/qNvu+XKhXvm9ls6pMAPktEDySBu1wOm6iEWNaBYvTwcOGnZmfLWgjibDaltNZ3M/O/YpXFTMRVXCkimqidc3Pzz6hUqhzXirTT8zuBpFf3bOM53ZzbTVPRVh4tZraDg4Pihhs2/g2Ab73vfe+rJBcBM6eYOcvMBWaWZ86cySaIMF5TqXj/fu7cxa8Vi5U3BIHZU61WB2Zn50ypVDRzc3PG930rBLGUkqIGRQs/if8pTkCMOkrz/Py8mZubM3NzRau1KQghn20tfr9Uqt4XhubLzLwXgBunx0Q/tFSgRJ5M5TjypwF8cHg4r6y1XKuFFNklTizBriuQRPquw8w0O1u8i5kzzEZ3s/AaDfbVrFolEy9jgDiOQ7lcZjKVSv0yER1v1NkBhAACRLlImzdv3mWt/ePZ2eLDMzPFj1arte+rVqs0NTVtqtWqiWwGiXoZgcSlOpxe3NJERLLeBJSEMYbL5bKZmZkzQRCmrcWzjMH+atW7H8AvAchGaTKcqEFZClBi1vn/CuDPh4cLruf5lkhsBrA9oSdePyAhInvw4EGjlOJTp07/17m5OSjlXMbd22rRrUWm9wTnF+fzeTEwkP/JKClw6N57713IU2JmcerUqVRkwIeeF/z3YrHy5ampuZ8plyuPnZmZMeVy2UgpWQghI3DQCjwfioEHgEulkpmbmzdE8jYA79TafomZ/xszpyLHi7uUnT4hUQjAz1iLf3IcRel0yrXWvvZqazmrwiaJScGY+c777vvm43zft1JKEevMrag2GyPta0Wi1CUgmXQ6I6QU96VSqQPRgjBRw5hinMTIzBuZ+VXT07M/Zgw/uVQqgZl1xH8gk+UCK/29L3XoJklEqNVqtlqtcjabe5JS4k+txU8y828Q0T8s1WZJOCkCIfDqVMq5XwjsqFbDH4yk1aox3MVVAMhCrUCpVPkBY7QT8T8l2TSu0PmbSZl2kqdbT1hjxL5V8LLVfXWyReLjtTbI5XI0Pj72IdS7uqroNzHzUASQ5wWB/svZ2dI7K5Xak2dnZy0zsxBCMUPENDqtvlcr0CRB1YyFsUHatQQ6EQkppfS8qp2ZKWmtzVO15s8w87uYeSMAEdlT6SVIFAFgznHkq8NQw1rcAiCT8Iitf5DUJ6JefXj+/IUfLZfLEG1yS5I75lpNh2dmrreCsGcdR3784MGDiAqFiIjmI4P4rRcvzn58ZmbuOZOTkyYIAquUEkh052q1ITAzrLWw1sIYs/AThiGCIEAQBPB9H2EYIgxDaK1hjFn4Hc9zJ9LtS/cghJRCVas1Wy5XLIBf1tp+FcDTI2ZGZ7ELOg6GEtHXhFCvyudTN/i+/9wEgNa/uhV7tazlH/jWtx7YVa3WrJTNU+Ibo+FrBSRNFrPJ5/NqaKjwXiKajDxYI9HfO2s17/dqtWDvzMwsiGCUurKvY7zTx4ztWus496ttImazJNBGdS1JHt6s9LkZHVP0miAC5ubK2nXdnUK4X9Ra/yoRvTv2yC1G/YpUrxQR7Wfm10npvBzAJ68LmyRuW8zMzuxs8aYgCAcANri2xV7L7ghosvtKZhvmcrn9zCyOHz9OO3bsmGfm5xeL5b8tlaqDxeK8iTKfZWNnriT5dBiGVzQtbSZlO7WUaPzeSUkU8wTEP81sv0vnEwBWQRBYa21KKfkuY3gIwG/HPFqLjNgHkRf0DUqJG5ebFmjVgiTaVUgICk6cOL13dnaOO7GHJ22HbvKiWqXPdwuSdvGXdr/bnGsymYxIp90vA7gQBMHuHTt21ILA/MD09Mz/qVQqGa21cRwl6xSkdJn61AiGVizw3dpk3fRMiSVUDBop5WXsMzGIG5j7hTGGjTEinXbebgzuYOafBXBiMRHzRHnuhehn1YwV39HvueceYgbOnbswLsQVpc8tF9ty7vZX04WstUahUKB8PveRyclJ4brued8P3loqlf9ibm4uY4yx9SDqpeNjuyFWsRqZ8a/KQkiAwBiDIAgW7qmD61jMz1cCKfES3w/+FEAmchMvam0lugmsmrHS6paIKs6eev/933hKuVyxruuITgt5ORMa2/VAX/7vazmdTosgCL6Xy42fzuVym8rl6v8MQ/P6ycnJmP1QWGvbetCuRUJnox3CzAjDENZaOI7T9l6IyJ2bK+mhocILjLFfZuZXEtHRJUqU60aSEABMT88rY6wrBHGydXQn1aEdE0mzqsV2tSjN9PZOKlbv0olsKpWmXC47B+DbtZr3R5VK7fXnz18IiUhF5BfQWiMGSjOivU733q2kXEzOW6OqZ61d8JK1+ywhpCoWq1pK8WSt9T8x89alSJTrBiQRXRBVq8WXVyqVrhqxNBqly6VyrOSOnMgMIGaLwcH8Z6vV6rur1eCu6elpzWydGBztvFON93stg6aNMSmt9WUqYaMUjOZAlUo1zSxustZ+iZm3r+ba9VUBkvHxcSIinp0tPblXl+5azPy11gqlJIyxPzo5OfPqs2fPWGOMio3ytZzNXA+Q6sskSguHi6rVfC2E2GmM/TNmzgCQa7k8WazgTkR79uwxzDzqed5W3/frnWa62B2TBuxaK7LS2uDixZknz8zMWNQj0qtGOizTRrBgq7SS0kJAzc9XQinFCwDsS7Sq7oMkOfbt2xcHlp6QyaRvq1ariFK3rzBOm+nisUuyWSp9q/O7afPcrGlmOwdCK7Wo8d7iwF+lUsH09LR1HCWataFbjCRZrPTpdF63KTyNc55UHRvnsT4vdYlSqXgawM9prX8sSsPJrkWJsmI3HHu2isXird/5zncfnJqaQlTL0PQBNVvg8UOKg1ytANLN4l5sj5FW12l1zAo071l0v/hm6m0v/dGb2YbN2PxjIo8m/AEspSSlhO848lm4xPu7prjFVtQmISKEYfgsrXXP6QpJ1STOS1ptOvoarpZcNtWrnUpMRGSMMUKIlO8HvwvAiVRQ6oMEwJEjRxxrrQhDuzfaYWy3i6+xMWgMmDg5rw+WazuSnq9Y9UoSgDfMj6xWPZ1Kuc8zBr9IRN5aM+RXDCTDw8MugMyJE6eOx+yli40/JBdi0lZJZss269/e7WcttlS3p4luQc3aqotwrwBt1SKv0/dt9n43nYt7lCiyXPY0s3k7M+9BvVZEXdcgiYJmXNdJaXS5JUDjQ1lPu3k3eWWrcYRheFkMqAHIBICEkCoIzDsaKhOvW0lCGzduLAMYVUq+fG5uDkIItcxAvCwpcL2NtQSQZJJkK2+kEEL6fqhdVz6Tmd8UpauI6xkkLjM7AAr1z2ifp7TYh5KM/F6NRXW1F+5aAUocKI2Lv5KqXhI01loRBMZqbX8rqq8xa0GarBRITPQzUiyWQiFEXH12RWyhmYToVpI0AqWX8xdjiC+F3qiZfbCUDaKb79rJBmkFxl7nMJlCn1SDk5tX3G4hCLRVSmzU2v5STL53vYKEAeSq1TBMpTJOOp2WWuu4T4VG1CAzJoFYLvWrP1aH5yuuSWmWYSAESd/Xltn+DICdqJNj0PUIElWr1YayWaeYyWTeNTY2+i/btm0rDQwMiJGREUVEIgxDMsZoTsziYnfWRmnSH9d2JNWuJlKKwlCz46iBINBvJCKemFjdtgmt0G6SQZ2U2QBgx3EQBMForVb7oWKx+qSpqakfKZfLjyEScmZmGsYYo5RCLHrbpZx0+h3XbbdTU1pFnVt1+m2nIvVaBdhsM+glqt7N8d18Xjf33E12QavrSinhOE7T95mZlRKslDMtJZ4C4ByuYuvtnnf8lbLlAKj9+/fz+Pi48yd/8ichEU0D+Agz//PGjaPvAfCkWi14wYkTJ36sVCrfUK1WUa1WWSnFydTqTtKlmdG+Uob81XIQrAfPXGybNKrUkeQnra1NpTBurf1lKeVbI0dPuG5BEjOGT0xMxBPhNxjxyUk6BwBTU1Ol8fHxf7DWvr9W83/o2LFjL6hUsi+eny+StdpEVXyLWpgrFRDsj97mv5HgIvmaMUb4vmYp6Q3M/IcATi8nQfc1B0lsaE1MTIjDh/fG/SxM4v3NAJ48NTU7ev78hTnf92eVkrlt27ZhZGTQA+AR0dcA4OzZsyfy+fxf7t79uD8KguBnz5w5/z/On7+wdX5+3kZkBKJbW6MVgUJ/XANjtw6EptRQEVAoDLVJpdIFAHcT0R9G9KnhagMK9QqMaAE2th3eAWD38eOnXz4zM3PL/Hxx+/Dw4LZKpbrAF8UMpNMpZDJphKFGKpX699HR4YsbNoz9jZTyGBF9NbrWrtnZ4m8+8sijryqVyrDWLFCiJlPPO+nSSS7hRhqebm2SViwurVTBbvX7xdgkjZ+/GFuoWxusk83RKcu58T6TzCuJxqJgZp3NutIY+/dKyVdEKpde6yCRp06dcqSUtH37jdUw1M86efL0T01OTn2ftfaxpVIZxtTLPD3PN0LU+ZySDyXaRUShUCAhBPL5PFKpFA8PD/3t5s0b/xTAcQCFUqm66+GHj/y+53k7PM8zRCQba8J7AcliDPc+SLq7z3YgAbBAJNHsWvUfeKmU2klE55fA27W6vFvM/EPnz0/956NHj76qVCqT73vQWuuoR0ZENQPB3NbDY2LRa62Vg4ODyOdzGBgY+vhNN934KSL6S2Z+7YkTp/7g0UePbbLWWqWUMMY0TRZslegXP6xWi7sPkpUHSVwP1OJaJpNxpDHm15RS71xtXa66Bsn999/v3HrrraO5XG7g/PmpN586dfLnZmfn5NzcHLuua2P+paQ3ozGTtIkb8LLeI0RktNY0PDwshJDzu3bt+Ovh4eEPA7jt2LETv3Pq1JkxresGfTtXbSv3cR8k1wYkcQp95OJvCRLP87+VTqfuWM4WdFcFJMxMR44ccW+++WafmV989OiJ9z/yyKPb5ubmWCllk52qGm2Fdgu53YMWgoy1Vg4Pj2DjxvFHt23b8isAzh49euKTZ8+eGwuCgIWocwkn7Y1WIImPa5VS0qm8dqkLvdVndPs5vS78Vsc2eybdbDaLifkkbcf4MxzHgZTyCkIMZmYpJQEmSKXcpxLR4dWmcok2AJHT09OFXbt2Gc8Lfu2++/7jA9/5zgPbisWidhyHWu3oSRdgL371BX+xsZJI8PT0tD558vRNhw596z0Atj/mMdt/Mp1OT0YT3Q+tr1G3cJNnT8aYMJVyXWPwilhDW1WeulZvHDp0SIyOjlK5XPu5I0cefcfx4ye2RO0B1FLZ3jtQZ8JaS47jqFqtZovF0tbvfvfIX8/MzI/fcsvNbx4bGyNmmLXaluF6G12SB4r63/Z5USB5VfVMVEnJgbifcb0WeVOlUnnrN7/57Z85c+Zs6LqujCPhS+GqbdVvo1G0RyJbWGvsmTNnKAj89z7pSbc9L5vN/Fsul32m7/u2Gci7uX5/rCpJAmYWYciw1n6/UmIjEZ1bzY1FY4PpVgDP/cY3vv1fz5077zqOoyI9setgXTu6n247R0VgFFIKLhZLqe9857t/u3Pnje9OpVJzcVuHRpdvK5C0eUBd3X8337PVub0EQ5vtut12Eu50zXYbSrffdzEbYZI5v7EDV7SBkdZaO450jTF3NW7gqwYkkdst7gcRPPzw0XsnJy8ORLUgtBhbY7mGtSzCMDTlcnnTsWMnf2vTpg2fS6XSIIJFf6yZ0amKtN6Xnh4XBRVXp00yPT1dEELgxImTP3v27NkbwzDUqDNbXDOAJDwlslarmZMnT91aKOS3u67y6kZ+X41aK+pWhz6NwlqA2bwi2qx5/35eFawqkcFUb+WVy+XGjTGveeSRY6+empqyjuPI5RLBixXbyeaa9TppH+fPTz5j69atmdVIMbScuvtqq49ZyhroooMAhaFmKcUwgM1EpO++m0zcO56ZFTOLa0G+vfCB+/aB0un0iZMnT7/a9/1h1KsLqVeKm+U8tlEXt9bCdV0cP37CBoGPfD5/GRdXK/2/G7tgOXXybr5Lt3ZDL4ut1y5YrT67XS3PYuamWVu5JvdBWhsAVLDW/gUz/xIz38LMm4jIEJEmIhux1Mvo56oAhhKeLWsMXnPo0H985OjRY8ZxpEzGGrspeurGEGy1WJqd3yoIZ4zB4OAglFKYnZ1diOZ2KlJqbDHXS6Cw1fW7fa1d0LIbWtRuouDdzGk3EfNWWQWNAcLFzFVcFNcqoGmM5VzOJQDwvBBSyqIQ+JyU4lEAfwvgPBGdafDKJu3qlZEkExMTICI+evToj09NTbOUAitIE7wkUR+nOZRKJczPz0MptS7LdtcTj1gv/SwdR1GtFhrP06ZOakgDUoq9AN5mLe4PQ/NAGJqPMPMeZt4cSRkTNwxKgmZZJcmZM2eymzdvfspXvvLVT5w7d35UCMGxwdRsZ0juNN3kRHXaEVu91oqwOf7cZgTazdIv4t9xkl0vRNvtpEGr3boxLtOYhtOuOWonN28v89eLhOlGOnV7XrO4V3IOW7FZNl4jxg7qsTsiIiGEpLgqOAjMpJTyASnxNwAOE9G/JQCnAJjlyAFTkV5XK5ertxtjR621VtZFyardoRcTe+hLgdXlBm5MPG3VBi8Ch7rU9FSztWSZQa4rNwiB5wJ4bnTe5wH8MRF9Km5vzcxO1B9lSeqWICK+ePHiHt/3WUppmzHx9UcfMMu5wSUZOHsJMUQZ51IIElpbDgJjPE8b37cWwAsAfFJr83VmfiMzj0e95WkpapiIUpM3XLgw+X3FYpHqWonsP9yrrI9fz5KlV6AkASOEkFIKKQREEBjj+8ZIKZ4G4M8A3M/MP05EHNksiwJKrGSPptPpLUEQQAhBrbretmub3E0Hq269Nq1coq1Y1Dulfze6HxezmLtlYVyMBG68/8Ymq81UkXadibtJz+mUZNqrFGy8z1YeysbPT7r3rbULLv1WHskrrxOb1gSAJBHJILDW901oLW4E8FfG8L8y8w8ljHuxGJCYarXG7TJr1yrbeV8arL3v0qzDby/fry5ghBOGhj3PWCHwTAD/wMx/DEDFsZaeQHLxYpHL5Qp1Qzt6vQCkE+/verCPVqvd2aiCLTbrXAhBUgoRBNaEobUA3mKM/SozPzWSKqprkExPnx3QOsRqZdDrG9DX11w0I0BfLKAjFVsyswgCo6UUTwVwIAzD50f2eEeJIphZDg0NKaWcpjrxcu9c3dgz3erVvdxHJ922nchv992apbV3I5m6ZabstVtVt9+t1TV6YZ9vZ68th42WBMhi+dQuzZcAkVBBYI0xGBBC/SMz/3w3Br2oi6XMVNRDhFZyl+l7e/pjqRJmGdagNMZara0E8B5mfl0n1UsQkQ3DsuI6QlZET12P+n1/XBsVbDk6m0XMPlzvYGc/xMxtVS/BfEBu2bJFjo2Nkdb6igb360W37Y++zdRg1AtrLTELttb+PTM/AfU+jqKJJLlTA9DW2iqR6LoevFvJ0KGGoKe4RbfA7cZOaKdfL/bhdbpmN6BtloPWak56vV67+e2mi1ez8xu1j25aNnRaP50YOpcLSEKQMMZaIUTOGPvbkfmRieZ24QPEgQMHFIBHHEd9YWRkGMysk7xJa3kkye/6HrD+aP7MIetdz/mFALYDCCM+hwXki4MHD1oA2LBh9DvW1i33lbJN1orY7oPlulLtSGvDjiPTWuMdRBRccQwzR+qZ/b6vfOWrXzt16rRNpVIi2VuiVxbGbkRkpy5W3Z7TeC9JNaUdZ/BS7rlbtaIXlsZe0t27YZ9pxb7f7fmdiugamRob1cpu5rLb+etUKrAMtqt1XSGMwWkp8Vgi8pNUq6J+DBOAR9Lp9PFUKgVmtlertn2lvGl9Q3Xp99POrktGxBvjGa0Cga16vDeCu9sNbvm+r6AwBFtrNwJ4YnwrCcOdONLBZkZGhj8wMDAgVppGdDkCYp2cAavN5dzNPa2G+20lVdtxgTU+z5hFXkq5UK4b/47Jsxvfj/9ubJtxNeaE2YLZkpTCAeA2vq8urS0mAJ+am5v/5bm5uTwiIoi1uouuJsdDt1nGqwUgzSopOzVP6kUlbOYZu8bMmwTAEEECyCdeuyRSiMju27ePAEyl05kPDgwMSmutiYM3yxTp7Dip3bgduyWL6GYRdrJHroYkTcalkgtmMbtofF7jnLTh4L2MnCG5o8c/8f9LnZdmKSbdpJq0K31Y3k0MIAID+so4SfKfU6dOzT7+8Tf/XaGQm6N6FT6v5kh5M525H9nvDMpGFehqqTWrd7BVimQYmlOA+pdorvQVILn33nttsVg0AL6+ceOG9w4PDwuAzVqIqvei1lzPQEkCpDHAycxxc9j4x/J1kq5gLWxkS32CiKqN6SmXJXXddtttwcMPP5zatWvXH87Nzb+8VCrfxmwX+hWuNm9MIzPK9QySxurFpMoWqUsMwERkCnXlAnFlHyOXy4o6PVP9f60NjNGwC8lSBKIFG4Ejh89CSaAQ7Sd+tT4Xa9k6jpDGWE9K8Z7oO9mWIAGAXbt2aSLyPc97u5Tq7x5++GGrlBJxkLFb47RTTGC5KDPjXTEuGEuCZrGUoZ1KlLuxubr5jq1SwJulsnfjCo0pYaM54YiPCsYYKYSkgYGCumQD2ctAVK3WHvR9fy7qWSiVkmNCqPFMJpOL2eCtjVv4AUIA1gJBoBGGIZiZmS2iDlUc3aOM1g1HZAyXNXptVQawEhty8+dvjeMoWZ8S8dNEdLRZly3VZKJNdODfnzt34ddmZmZ+Z2ZmxsSt31bLbt2Y19RrQuZqdA8vpkNYgyHMERUoE5EaHBxSRIAxIXw/KHpe7UAul2Vme9x11T8opUqRaoXBwdy3ichPzO8QgBEAoxHDlABooFYLhgH+QSlpI0B5ZmyTUuxSSjlCCChFC6qK52lE0QSKYm8m0bRH1DU8omYAWW7PVkN9CgNsUimlAJQAvJ6I/l+rpqaq9RpkAvAu3w+eEIbhq0ulUrhQmbUKRoMqseq5uFbqvqJdOgKHUIODA9JxHFSr1Zox4f9zXWc6m819MHLGnOiw8VBCnZoDMAfgaJND9yfOyQPYFK2lDVrb5zHbbcycZ+Y9UtIIM9h1XeU4JGIVz/cNpFQwxjAz67iZT5yFu9yFTfU5EpbZIpWSMrrfB4Hw9UTufQcOHFBJY70jSKKJz5bL5cds3771J4LAl+fPT959/vz5MJVKOatl512sy7YXguprZU+0ctcCgDGGpZSWma0xRuXzBVEo5ITve1oI+qTrivszmcGPEtHJy1b2/v1yfHycgD3YsweNX97GaRiJDNjY5ohtGgCggwcP0p49e+JzygAeid77HoAvJe57FPWsWtYa36e1fla9vQI9AzBPAkg4jso4jlhYU8YAxlhYa3XsOKi3ZbCIG8pG0rMVjriezW5BBMsMBiAcR8h6HETAWpwSAu8BTv0fohtrUT8U3fL5tNtVAMiDBw+qPXv27Dh27OTHHnnk0acUiyXjuo5oRoPaTVyjk/3STAVJXiu2QboJYnXTY7zd+e2A2UmVWyyxdWOArX6vbKOXLBFBKUelUg7y+QK0DqCUOuy67kccR/4jEX0rvu6BAwdUvJij6y1706OE8X4FqFoRWEe204Zok95tjHm6tVJqHe6Wkn4QwKDrqlQXXqnEfdQVt1Yx5CDQU0qpbwqBj8/P4/8ODdFsdP8dO/1SN5NQLpfH8/l89cSJM//9/Pnz9546ddq4rgMiku0M98WCpFkf+GYcsr1w+i4FJN2e227Rd8P1m7ApErozIZVylZQSqVQa6XQKvl+74Lrud9Jp95OO43wXwBfjBx33vty3D/bee69tm+cmAIpVqbDNOWkAjzHGPEdKqQAgDPUzmSkN8O1CCFuXOJxn5nRCRRJETELQfKS+GSHo80KIwwCmAPwrgDOJeeqaK1h1oQowgMkHHnggf9ttt/1muVzW2Wz2HadPn4bv+zYioV62HJD6AmETe1SSYKkvtljcXrkgOxG2dWvQNyPA7tUL1soYb+M1I8dxRSaTlsyAUhKu60IpiWKxeC6XS08ZY/fn8+lT+Xz600Q03XBdFUmaVdPZKFo7yS9sGtS5BSMeAO/bt88SkVe3FfBg4pj3RedliKgW/T0OYLBWqwWZTCZeywTgNICg2eKPmwFF4NBdf49edoRDhw6l77jjjiozP/uhhx79rTNnzv5guVyGtUY7jpLM9et1w94ep+JfMrzBzGTCMJCjo6Pkui6EkIg8K13t8nVffvy1Yt0+BkwzNUcg+VJ7iUINx3Z/7qW/49yoy20QpSSstajVvGnXdb+XTjvETIeVUp8tFLIhgK8R0WQzdThahHa90EElpE9y443dyj19x/37We7du7DG465Z1Ot1aBFfQkQMeE+anp7/4WPHjv5UGOotFy5cAACWUhqllLy0PqgZQDghIUzk21cDAwPYunUL0unUO63FFyKNw8RNerTWCw17Gke791qKUaWWskteJj2lZNtKQLdwCkbdg5FRCj6AAPUGNUdbLZ6JiQmxd+9erCdQ9AqgBucCNTfcl3duFgMSOnjwoHza0542nsvlHACDlYr3+tOnz/znmZmZcWMMZmZmIQRBKQVrrW6ip6v4/+HhEWQyaSglz42Njf396OjQh4joPlyng5ldAHpiYoIiQBCWqc9Gf1wlkLR4sBkAWwE88ezZCy+Znp5+uef56WKx6BYKBRmG4YIKBgCVSiUYHh426bQ7n8lk/t/27dtnhcDfENEDsbRazvtbiTExcenv+lpelmEj6dtvvb0eQNLgS4/TEGJRuAmAmJ6e3iqlem2xWBZSSm0tk+M41vP8D+/YsWUyMrCmEu5KJ1I7bH/n7I/VMv5/biPO2OctnA8AAAAASUVORK5CYII="

    local function bunnyAsset()
        local wf = writefile
        local ga = getcustomasset or getsynasset
        if not (wf and ga) then return nil end
        local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
        local lut = {}
        for i = 1, 64 do lut[chars:byte(i)] = i - 1 end
        local pad = (BUNNY_B64:sub(-2) == "==") and 2 or ((BUNNY_B64:sub(-1) == "=") and 1 or 0)
        local parts, n = {}, 0
        for i = 1, #BUNNY_B64, 4 do
            local a, b, c, d = BUNNY_B64:byte(i, i + 3)
            local x = (lut[a] or 0) * 262144 + (lut[b] or 0) * 4096 + (lut[c] or 0) * 64 + (lut[d] or 0)
            n = n + 1
            parts[n] = string.char(math.floor(x / 65536) % 256, math.floor(x / 256) % 256, x % 256)
        end
        local bytes = table.concat(parts)
        if pad > 0 then bytes = bytes:sub(1, #bytes - pad) end
        local ok, asset = pcall(function()
            wf("silo_bunny_logo.png", bytes)
            return ga("silo_bunny_logo.png")
        end)
        if ok and asset and asset ~= "" then return asset end
        return nil
    end

    local conn, sg
    local ok = pcall(function()
        local function tween(o, t, props, sty, dir, ...)
            local x = TweenService:Create(o, TweenInfo.new(t, sty or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out, ...), props)
            x:Play()
            return x
        end

        -- palette (white / grey on deep charcoal, clearly visible)
        local BAR_W    = 320
        local GREY_HI  = Color3.fromRGB(250, 250, 252)
        local GREY_MID = Color3.fromRGB(176, 176, 184)
        local GREY_LO  = Color3.fromRGB(64, 64, 70)

        -- own ScreenGui: covers the WHOLE screen (status bar, notch, safe areas) and sits above everything
        sg = New("ScreenGui", {Name = "SiloLoader", ResetOnSpawn = false, IgnoreGuiInset = true,
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999999999})
        pcall(function() sg.ScreenInsets = Enum.ScreenInsets.None end)
        local parent = gui.Parent
        if not parent then
            local okh, h = pcall(function() return gethui and gethui() end)
            parent = (okh and typeof(h) == "Instance") and h or game:GetService("CoreGui")
        end
        sg.Parent = parent
        table.insert(unloadHooks, function() pcall(function() sg:Destroy() end) end)

        -- fade registry: plain transparency tweens (no CanvasGroup, so nothing renders washed-out or black)
        local fades = {}
        local function reg(obj, prop, target)
            fades[#fades + 1] = {obj, prop, target}
            obj[prop] = 1
            return obj
        end
        local function fadeAll(t, out)
            for _, f in ipairs(fades) do
                tween(f[1], t, {[f[2]] = out and 1 or f[3]})
            end
        end

        -- solid, fully opaque full-screen background (visible instantly, blocks clicks underneath)
        local bg = New("Frame", {Name = "Cover", Parent = sg, Size = UDim2.new(1, 0, 1, 0), Position = UDim2.new(0, 0, 0, 0),
            BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(20, 20, 24), BackgroundTransparency = 0,
            ZIndex = 1, Active = true})
        New("UIGradient", {Parent = bg, Rotation = 90,
            Color = ColorSequence.new(Color3.fromRGB(34, 34, 39), Color3.fromRGB(12, 12, 15))})

        -- scale the whole composition to the screen
        local vp = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
        local ui = math.clamp(math.min(vp.X / 720, vp.Y / 420), 0.75, 1.35)

        local center = New("Frame", {Parent = bg, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(BAR_W + 40, 190), ZIndex = 2})
        New("UIScale", {Parent = center, Scale = ui})

        -- brand row: LOGO on the left, NAME on the right (side by side)
        local brand = New("Frame", {Parent = center, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, 16), Size = UDim2.fromOffset(0, 92), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 3})
        New("UIListLayout", {Parent = brand, FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder,
            HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 16)})

        -- logo (bunny aspect ratio 201:300)
        local logoHolder = New("Frame", {Parent = brand, BackgroundTransparency = 1, Size = UDim2.fromOffset(62, 92), LayoutOrder = 1, ZIndex = 3})
        local logoImg = New("ImageLabel", {Parent = logoHolder, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Fit,
            ImageColor3 = Color3.new(1, 1, 1), ZIndex = 4})
        local logoScale = New("UIScale", {Parent = logoImg, Scale = 0.8})
        local asset = bunnyAsset()
        if asset then
            logoImg.Image = asset
        else
            applyLogo(logoImg)          -- fallback: the normal SILO logo if the executor has no file functions
            logoImg.ImageColor3 = GREY_HI
        end
        reg(logoImg, "ImageTransparency", 0)

        -- name block: SILO + small GAMES tag
        local nameCol = New("Frame", {Parent = brand, BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 92),
            AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2, ZIndex = 3})
        New("UIListLayout", {Parent = nameCol, FillDirection = Enum.FillDirection.Vertical, SortOrder = Enum.SortOrder.LayoutOrder,
            HorizontalAlignment = Enum.HorizontalAlignment.Left, VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 0)})
        local nameL = New("TextLabel", {Parent = nameCol, BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 56),
            AutomaticSize = Enum.AutomaticSize.X, Text = "SILO", TextSize = 54, Font = Enum.Font.GothamBlack,
            TextColor3 = GREY_HI, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 1, ZIndex = 4})
        reg(nameL, "TextTransparency", 0)
        local tagL = New("TextLabel", {Parent = nameCol, BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 18),
            AutomaticSize = Enum.AutomaticSize.X, Text = "G  A  M  E  S", TextSize = 13, Font = Enum.Font.GothamMedium,
            TextColor3 = GREY_MID, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2, ZIndex = 4})
        reg(tagL, "TextTransparency", 0.1)

        -- status (left) + percent (right)
        local statusL = New("TextLabel", {Parent = center, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0),
            Position = UDim2.new(0.5, -BAR_W / 2, 0, 124), Size = UDim2.fromOffset(BAR_W - 60, 18), Text = "Fetching Roblox Server...",
            TextSize = 13, Font = Enum.Font.GothamMedium, TextColor3 = GREY_MID, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4})
        reg(statusL, "TextTransparency", 0)
        local pctL = New("TextLabel", {Parent = center, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(0.5, BAR_W / 2, 0, 124), Size = UDim2.fromOffset(56, 18), Text = "0%",
            TextSize = 13, Font = Enum.Font.GothamBold, TextColor3 = GREY_HI, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 4})
        reg(pctL, "TextTransparency", 0)

        -- progress bar with moving shine
        local bar = New("Frame", {Parent = center, BackgroundColor3 = GREY_LO, BorderSizePixel = 0, ClipsDescendants = true,
            AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 150), Size = UDim2.fromOffset(BAR_W, 6), ZIndex = 4})
        New("UICorner", {Parent = bar, CornerRadius = UDim.new(1, 0)})
        reg(bar, "BackgroundTransparency", 0)
        local fill = New("Frame", {Parent = bar, BackgroundColor3 = GREY_HI, BorderSizePixel = 0, ClipsDescendants = true,
            Size = UDim2.fromScale(0, 1), ZIndex = 5})
        New("UICorner", {Parent = fill, CornerRadius = UDim.new(1, 0)})
        reg(fill, "BackgroundTransparency", 0)
        local shine = New("Frame", {Parent = fill, BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
            Size = UDim2.new(0, 70, 1, 0), Position = UDim2.new(0, -70, 0, 0), ZIndex = 6})
        New("UIGradient", {Parent = shine, Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.35), NumberSequenceKeypoint.new(1, 1)})})
        reg(shine, "BackgroundTransparency", 0)

        -- intro: content fades in (the cover is already solid), brand glides up, logo pops
        local brandBase = brand.Position
        brand.Position = brandBase + UDim2.fromOffset(0, 14)
        fadeAll(0.6, false)
        tween(brand, 0.7, {Position = brandBase}, Enum.EasingStyle.Quart)
        tween(logoScale, 0.7, {Scale = 1}, Enum.EasingStyle.Back)
        task.wait(0.75)

        -- idle loops are tweens (smooth, no per-frame flicker)
        local breathe = tween(logoScale, 1.2, {Scale = 1.06}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
        local sweep = tween(shine, 1.3, {Position = UDim2.new(1, 0, 0, 0)}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1)

        -- percent text follows the real bar size every frame
        conn = RunService.Heartbeat:Connect(function()
            pctL.Text = string.format("%d%%", math.floor(math.clamp(fill.Size.X.Scale, 0, 1) * 100 + 0.5))
        end)

        -- status text cross-fades when it changes
        local statusToken = 0
        local function setStatus(txt)
            if statusL.Text == txt then return end
            statusToken += 1
            local mine = statusToken
            tween(statusL, 0.15, {TextTransparency = 1})
            task.delay(0.16, function()
                if mine ~= statusToken or not statusL.Parent then return end
                statusL.Text = txt
                tween(statusL, 0.25, {TextTransparency = 0})
            end)
        end

        -- 10 second timeline: {bar target, seconds to get there, status shown on arrival}
        local stages = {
            {0.18, 2.0, nil},
            {0.42, 2.4, "Connecting to SILO..."},
            {0.64, 2.0, "Loading modules..."},
            {0.86, 2.2, "Preparing games..."},
            {1.00, 1.4, "Almost ready..."},
        }
        for _, st in ipairs(stages) do
            if st[3] then setStatus(st[3]) end
            tween(fill, st[2], {Size = UDim2.fromScale(st[1], 1)}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
            task.wait(st[2])
        end
        fill.Size = UDim2.fromScale(1, 1)
        setStatus("Ready!")
        task.wait(0.5)

        -- exit: everything fades out smoothly, then the cover is removed
        breathe:Cancel(); sweep:Cancel()
        fadeAll(0.5, true)
        tween(bg, 0.5, {BackgroundTransparency = 1})
        tween(logoScale, 0.5, {Scale = 1.15}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        task.wait(0.55)
        if conn then conn:Disconnect(); conn = nil end
        sg:Destroy()
    end)
    if conn then pcall(function() conn:Disconnect() end) end
    if not ok then pcall(function() if sg then sg:Destroy() end end) end
    pcall(finishBoot)
end)
