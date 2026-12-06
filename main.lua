--[[
    SILO v2  -  Universal Roblox GUI (Luau)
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
local function fontR() return T.code and Enum.Font.Code or Enum.Font.GothamMedium end
local function fontB() return T.code and Enum.Font.Code or Enum.Font.GothamBold end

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

local function tw(inst, props, t)
    if not S.anim then
        for k, v in pairs(props) do inst[k] = v end
        return
    end
    TweenService:Create(inst, TweenInfo.new(t or 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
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
        elseif role == "panel" then inst.BackgroundTransparency = (T.bgT * 0.5 + (T.name == "Frosted Glass" and 0.85 or 0)) * S.mult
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
    style(s, function() s.Color = T.stroke; s.Transparency = T.strokeT or 0.25 end)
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
for _, n in ipairs({"Home", "Cloud", "Settings", "Hub"}) do
    pages[n] = New("Frame", {Name = n, Parent = content, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false})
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
    local KIND = {snow = {40, "back"}, stars = {28, "back"}, sparkle = {22, "back"}, bokeh = {12, "back"}, embers = {26, "back"},
        shapes = {14, "back"}, rain = {26, "back"}, neon = {9, "top"}, comet = {2, "back"}, lights = {9, "top"}, crt = {2, "top"}, sweep = {1, "top"}}
    local LIGHTS = {C3(239, 68, 68), C3(250, 204, 21), C3(74, 222, 128), C3(56, 189, 248)}
    local SHAPE = {C3(255, 110, 199), C3(90, 220, 255), C3(170, 100, 255)}
    local CH = "01ABCDEF<>/+*"
    local function rc() local n = rng:NextInteger(1, #CH) return CH:sub(n, n) end

    local back = New("Frame", {Name = "ThemeFXBack", Parent = main, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 0, ClipsDescendants = true})
    local top = New("Frame", {Name = "ThemeFXTop", Parent = main, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 20, ClipsDescendants = true})

    local pool = {}
    for i = 1, 64 do
        local f = New("TextLabel", {Parent = back, BackgroundColor3 = WHITE, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Text = "", TextSize = 12,
            Font = Enum.Font.Code, TextColor3 = WHITE, ZIndex = 1, Visible = false})
        local cr = New("UICorner", {Parent = f, CornerRadius = UDim.new(1, 0)})
        pool[i] = {f = f, cr = cr, g = New("UIGradient", {Parent = f, Enabled = false})}
    end

    local function init(p, kind, idx)
        local f, g = p.f, p.g
        p.kind, p.idx = kind, idx
        p.x, p.y = rng:NextNumber(0, W), rng:NextNumber(0, H)
        p.ph, p.sw, p.ice, p.rot = rng:NextNumber(0, 6.28), rng:NextNumber(6, 16), rng:NextNumber() < 0.4, 0
        f.Parent = (KIND[kind][2] == "top") and top or back
        f.Rotation = 0; f.Text = ""; f.TextTransparency = 0; f.BackgroundTransparency = 0
        g.Enabled = false; g.Rotation = 0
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
                elseif k == "sweep" then c = light and Accent or WHITE end
                if k == "rain" then p.f.TextColor3 = c else p.f.BackgroundColor3 = c end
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
            end
        end
    end)
end

-- Tabs
local TABS = {{"Home", "Home"}, {"Cloud", "Cloud"}, {"Settings", "Settings"}}
local tabBtns, tabIconPaint, currentPage = {}, {}, "Home"
local function refreshTabs()
    local hl = (currentPage == "Hub") and "Home" or currentPage
    for n, b in pairs(tabBtns) do
        local a = (n == hl)
        b.BackgroundColor3 = Accent
        b.BackgroundTransparency = a and 0 or 1
        b.TextColor3 = a and WHITE or T.sub
        b.Font = fontB()
        if tabIconPaint[n] then tabIconPaint[n]() end
    end
end
local function showPage(name)
    currentPage = name
    for n, p in pairs(pages) do
        if n == name then
            p.Visible = true
            p.Position = UDim2.fromOffset(18, 0)
            tw(p, {Position = UDim2.fromOffset(0, 0)}, 0.22)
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
    local _, ipaint = drawIcon(b, t[2], 16, function() return (((currentPage == "Hub") and "Home" or currentPage) == t[1]) and WHITE or T.sub end,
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
    local items = {{"Home", "Home"}, {"Cloud", "Cloud Scripts"}, {"Settings", "Settings"}}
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
            showPage(it[1])
            if not isOpen then setOpen(true) end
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
local hubTabs, hubBtns = {}, {}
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

local function selectHub(name)
    if searchBox.Text ~= "" then searchBox.Text = "" end
    for n, t in pairs(hubTabs) do t.Visible = (n == name) end
    for n, b in pairs(hubBtns) do
        local a = (n == name)
        b.BackgroundTransparency = a and 0 or 1
    end
    hubCurrent = name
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
    local b = New("TextButton", {Parent = sidebar, Size = UDim2.new(1, 0, 0, 32), Text = name, TextSize = 12, BorderSizePixel = 0, AutoButtonColor = false, TextXAlignment = Enum.TextXAlignment.Left})
    corner(b, "s")
    New("UIPadding", {Parent = b, PaddingLeft = UDim.new(0, 30)})
    drawIcon(b, icon, 16, function() return (hubCurrent == name) and WHITE or T.text end, {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -22, 0.5, 0)})
    local cnt = New("TextLabel", {Parent = b, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(16, 14),
        TextSize = 10, Text = "", TextXAlignment = Enum.TextXAlignment.Right})
    style(b, function()
        local a = (hubCurrent == name)
        b.BackgroundColor3 = Accent
        b.TextColor3 = a and WHITE or T.text
        b.Font = fontB()
        cnt.Font = fontB()
        cnt.TextColor3 = a and WHITE or T.sub
    end)
    b.MouseButton1Click:Connect(function() selectHub(name); applyAll() end)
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
    local function paintF()
        ind.BackgroundColor3 = fon and Accent or T.off
        ind.BackgroundTransparency = fon and 0 or 0.55
        cs.Color = fon and Accent or T.stroke
        cs.Transparency = fon and 0.2 or (T.strokeT or 0.25)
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
        paintF()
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

    -- NEW: Anti-Fling
    local faf = feature(tab, "Shield", "Anti-Fling", "Cancels huge velocity spikes from other players")
    featToggle(faf, "antifling", function()
        loop("antifling", RunService.Heartbeat, function()
            local r = hrp()
            if not r then return end
            local fl = featureToggles.fly
            if fl and fl.Get() then return end
            if r.AssemblyLinearVelocity.Magnitude > 350 or r.AssemblyAngularVelocity.Magnitude > 120 then
                r.AssemblyLinearVelocity = Vector3.zero
                r.AssemblyAngularVelocity = Vector3.zero
            end
        end)
    end, function() unloop("antifling") end)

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
    local hr = tonumber(os.date("%H")) or 12
    local greet = hr < 12 and "Good morning" or (hr < 18 and "Good afternoon" or "Good evening")
    local greetL = label(prof, greet, 11, "sub", false, {Position = UDim2.fromOffset(86, 12), Size = UDim2.new(1, -94, 0, 14)})
    style(greetL, function() greetL.Text = T.xmas and "Merry Christmas" or greet end)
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

        local function urlenc(s)
            return (s:gsub("[^%w%-_%.~]", function(c) return string.format("%%%02X", c:byte()) end))
        end
        local function gtx(code, text)
            local url = "https://translate.googleapis.com/translate_a/single?client=gtx&sl=en&tl=" .. urlenc(code) .. "&dt=t&q=" .. urlenc(text)
            local body = httpGet(url)
            if not body then return nil end
            local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
            if not ok or type(data) ~= "table" or type(data[1]) ~= "table" then return nil end
            local parts = {}
            for _, seg in ipairs(data[1]) do
                if type(seg) == "table" and type(seg[1]) == "string" then table.insert(parts, seg[1]) end
            end
            if #parts == 0 then return nil end
            return table.concat(parts)
        end
        local function translateBatch(code, batch)
            local cores, edges = {}, {}
            for i, s in ipairs(batch) do
                local l, c, t = s:match("^(%s*)(.-)(%s*)$")
                cores[i] = c; edges[i] = {l, t}
            end
            local out = gtx(code, table.concat(cores, "\n"))
            local lines
            if out then
                lines = {}
                for ln in (out .. "\n"):gmatch("(.-)\n") do table.insert(lines, (ln:gsub("\r", ""))) end
                while #lines > #cores and lines[#lines] == "" do table.remove(lines) end
            end
            local cache, got = I18N.cache[code], 0
            if lines and #lines == #cores then
                for i, s in ipairs(batch) do
                    if lines[i] ~= "" then cache[s] = edges[i][1] .. lines[i] .. edges[i][2]; got += 1 end
                end
            else
                for i, s in ipairs(batch) do
                    if I18N.code ~= code or I18N.dead then break end
                    local one = gtx(code, cores[i])
                    if one and one ~= "" then cache[s] = edges[i][1] .. one .. edges[i][2]; got += 1 end
                    task.wait(0.1)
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
                while #I18N.queue > 0 and I18N.code == code and not I18N.dead do
                    local batch, chars = {}, 0
                    while #I18N.queue > 0 and #batch < 30 and chars < 1400 do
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
                                toast("Translation service unreachable - check HTTP access", "bad", 4)
                            end
                        end
                        task.wait(0.15)
                    end
                end
                I18N.running = false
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
                    if not silent and #I18N.queue == 0 and not I18N.running then
                        I18N.announce = false
                        toast("Language: " .. L[3], "good", 1.5)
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

    ------------------------------------------------ AI Theme Maker (describe it -> get a theme)
    local BUILTIN = #THEMES
    local TM_FILE, KEY_FILE = "SILO_custom_themes.json", "SILO_ai.key"
    local customSpecs = {}
    local KINDS = {snow = 1, stars = 1, sparkle = 1, bokeh = 1, embers = 1, shapes = 1, rain = 1, neon = 1, crt = 1, sweep = 1, comet = 1, lights = 1}
    local function H(hx)
        if type(hx) ~= "string" then return nil end
        local ok, c = pcall(function() return Color3.fromHex(hx) end)
        return ok and c or nil
    end
    local function lum(x) return 0.299 * x.R + 0.587 * x.G + 0.114 * x.B end

    -- colour words -> {hue, saturation, value}
    local COLORS = {
        red = {0.99, 0.85, 0.95}, crimson = {0.97, 0.85, 0.85}, ruby = {0.97, 0.8, 0.85}, scarlet = {0.0, 0.9, 1}, blood = {0.99, 0.9, 0.7},
        orange = {0.07, 0.9, 1}, sunset = {0.04, 0.85, 1}, coral = {0.02, 0.6, 1}, peach = {0.06, 0.4, 1}, lava = {0.03, 0.95, 1}, fire = {0.05, 0.95, 1},
        gold = {0.12, 0.8, 0.95}, golden = {0.12, 0.8, 0.95}, amber = {0.1, 0.9, 1}, yellow = {0.15, 0.85, 1}, lime = {0.25, 0.9, 0.95},
        green = {0.36, 0.8, 0.9}, emerald = {0.40, 0.85, 0.85}, mint = {0.45, 0.55, 0.95}, forest = {0.35, 0.7, 0.6},
        teal = {0.5, 0.8, 0.85}, cyan = {0.52, 0.85, 1}, aqua = {0.52, 0.75, 1}, ocean = {0.56, 0.8, 0.95}, ice = {0.55, 0.4, 1},
        blue = {0.6, 0.75, 1}, navy = {0.62, 0.8, 0.6}, indigo = {0.68, 0.7, 0.95},
        purple = {0.75, 0.65, 0.95}, violet = {0.76, 0.6, 0.98}, lavender = {0.73, 0.35, 1}, galaxy = {0.75, 0.6, 0.95},
        pink = {0.92, 0.5, 1}, magenta = {0.86, 0.9, 1}, rose = {0.95, 0.55, 0.95}, sakura = {0.94, 0.35, 1},
        silver = {0.6, 0.08, 0.78}, gray = {0.6, 0.08, 0.7}, grey = {0.6, 0.08, 0.7}, steel = {0.6, 0.15, 0.75},
        white = {0.6, 0.04, 1}, brown = {0.08, 0.6, 0.6}, chocolate = {0.07, 0.65, 0.5},
    }
    -- mood words -> look
    local MOODS = {
        {{"neon", "cyber", "cyberpunk"}, fx = {"neon"}, corner = 4, pulse = 3, accent = {0.88, 1, 1}},
        {{"matrix", "hacker", "terminal", "hacking"}, fx = {"rain"}, corner = 0, code = true, pulse = 1.6, accent = {0.36, 0.9, 1}},
        {{"fire", "lava", "ember", "hell", "volcano", "inferno", "magma"}, fx = {"embers"}, pulse = 1.3, accent = {0.04, 0.95, 1}},
        {{"space", "galaxy", "cosmic", "star", "universe", "nebula", "astro"}, fx = {"stars", "comet"}, pulse = 0.9, accent = {0.72, 0.6, 1}},
        {{"snow", "winter", "frost", "frozen", "christmas", "xmas", "blizzard"}, fx = {"snow"}, pulse = 0.8, accent = {0.55, 0.5, 1}},
        {{"gold", "royal", "luxury", "premium", "rich"}, fx = {"sparkle", "sweep"}, pulse = 1, accent = {0.12, 0.8, 0.95}},
        {{"retro", "vaporwave", "synthwave", "80s", "outrun", "sunset"}, fx = {"shapes"}, pulse = 1.8, accent = {0.9, 0.55, 1}},
        {{"ocean", "sea", "water", "underwater", "bubble"}, fx = {"bokeh"}, pulse = 0.8, accent = {0.56, 0.8, 0.95}},
        {{"forest", "nature", "jungle", "fairy", "firefly", "magic"}, fx = {"sparkle", "bokeh"}, pulse = 0.9, accent = {0.38, 0.75, 0.85}},
        {{"sakura", "blossom", "spring", "pastel", "cute"}, fx = {"sparkle", "bokeh"}, pulse = 0.8, accent = {0.94, 0.4, 1}},
        {{"glass", "frosted", "crystal", "transparent", "blur"}, fx = {"bokeh"}, glass = true, pulse = 0.7},
        {{"crt", "old tv", "scanline"}, fx = {"crt"}, code = true, pulse = 2.4},
        {{"party", "disco", "rainbow", "festive", "lights"}, fx = {"lights"}, pulse = 1.5},
        {{"shiny", "glow", "gleam", "luxurious"}, fx = {"sweep", "sparkle"}, pulse = 1.2},
        {{"dream", "cloud", "calm", "soft"}, fx = {"bokeh"}, pulse = 0.7},
    }
    local function has(str, words)
        for _, w in ipairs(words) do if str:find("%f[%w]" .. w) then return true end end
        return false
    end

    -- offline generator: reads colours, mood and shape words from the description
    local function keywordSpec(desc)
        local d = desc:lower()
        local found = {}
        for name, hsv in pairs(COLORS) do
            local pos = d:find("%f[%w]" .. name)
            if pos then table.insert(found, {pos = pos, name = name, hsv = hsv}) end
        end
        table.sort(found, function(a, b) return a.pos < b.pos end)
        local sp = {dark = true, fx = {}, pulse = 1.1, corner = 12}
        local moodAccent
        for _, m in ipairs(MOODS) do
            if has(d, m[1]) then
                for _, k in ipairs(m.fx or {}) do if #sp.fx < 2 and not table.find(sp.fx, k) then table.insert(sp.fx, k) end end
                sp.corner = m.corner or sp.corner
                sp.code = sp.code or m.code; sp.glass = sp.glass or m.glass
                if m.pulse then sp.pulse = math.max(sp.pulse, m.pulse) end
                moodAccent = moodAccent or m.accent
            end
        end
        local a = found[1] and found[1].hsv or moodAccent or {0.62, 0.7, 1}
        sp.accent = Color3.fromHSV(a[1], a[2], a[3]):ToHex()
        if found[2] then sp.accent2 = Color3.fromHSV(found[2].hsv[1], found[2].hsv[2], found[2].hsv[3]):ToHex() end
        if has(d, {"light", "bright", "pastel", "paper", "clean", "daylight"}) and not has(d, {"dark", "black", "night", "amoled", "midnight"}) then sp.dark = false end
        if has(d, {"round", "pill", "bubbly", "soft"}) then sp.corner = 20 end
        if has(d, {"sharp", "square", "boxy", "brutal"}) then sp.corner = 0 end
        if #sp.fx == 0 then sp.fx = {"sparkle"} end
        local words = {}
        for w in desc:gmatch("%a+") do if #words < 3 then table.insert(words, w:sub(1, 1):upper() .. w:sub(2):lower()) end end
        sp.name = ("AI " .. table.concat(words, " ")):sub(1, 22)
        sp.rot = 30 + (#desc * 17) % 60
        return sp
    end

    -- optional smarter generator: your own Anthropic API key (stored only in your executor workspace)
    local AI_SYS = 'You design colour themes for a Roblox GUI. Reply with ONLY one JSON object, no prose, no code fences: {"name":str max 20 chars,"dark":bool,"bg":"#hex","panel":"#hex","card":"#hex","input":"#hex","off":"#hex","text":"#hex","sub":"#hex","stroke":"#hex","accent":"#hex","accent2":"#hex","gradient":["#hex","#hex",rotationDegrees],"corner":0-20,"glass":bool,"code":bool,"pulse":0.5-3,"effects":[up to 2 of snow,stars,sparkle,bokeh,embers,shapes,rain,neon,crt,sweep,comet,lights]}. Keep text strongly readable on bg.'
    local function readKey()
        if isfile and readfile and isfile(KEY_FILE) then
            local ok, k = pcall(readfile, KEY_FILE)
            if ok and type(k) == "string" and #k > 10 then return (k:gsub("%s", "")) end
        end
    end
    local function aiSpec(desc, key)
        local req = request or http_request or (syn and syn.request)
        if not req then return nil, "no request()" end
        local ok, res = pcall(req, {Url = "https://api.anthropic.com/v1/messages", Method = "POST",
            Headers = {["Content-Type"] = "application/json", ["x-api-key"] = key, ["anthropic-version"] = "2023-06-01"},
            Body = HttpService:JSONEncode({model = "claude-haiku-5-5", max_tokens = 700, system = AI_SYS, messages = {{role = "user", content = desc}}})})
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
            corner = math.clamp(tonumber(j.corner) or 12, 0, 20), pulse = math.clamp(tonumber(j.pulse) or 1.1, 0.5, 3), grad = j.gradient, fx = {}, c = {}}
        for _, k in ipairs(type(j.effects) == "table" and j.effects or {}) do if KINDS[k] and #sp.fx < 2 then table.insert(sp.fx, k) end end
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
        return {bg = c.bg, panel = c.panel, card = c.card, input = c.input, off = c.off, text = c.text, sub = c.sub, stroke = c.stroke,
            accent = ac, accent2 = ac2, corner = sp.corner or 12, bgT = sp.glass and 0.25 or 0, cardT = sp.glass and 0.55 or 0,
            strokeT = sp.glass and 0.55 or nil, grad = {g1, g2, rot}, code = sp.code or nil}
    end

    local function saveCustom()
        if not writefile then return end
        pcall(function() writefile(TM_FILE, HttpService:JSONEncode(customSpecs)) end)
    end
    local function registerTheme(sp, apply)
        local th = themeFromSpec(sp)
        local nm, n = sp.name, 1
        local function taken(x) for _, t in ipairs(THEMES) do if t.name == x then return true end end end
        while taken(nm) do n += 1; nm = sp.name .. " " .. n end
        sp.name = nm; th.name = nm
        table.insert(THEMES, th)
        local def = {pulse = sp.pulse or 1.1}
        for _, k in ipairs(sp.fx or {}) do if KINDS[k] then table.insert(def, k) end end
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

    local mk = New("Frame", {Parent = des, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2})
    list(mk, 6)
    label(mk, "AI Theme Maker - describe the look you want", 11, "text", true, {Size = UDim2.new(1, 0, 0, 16), LayoutOrder = 1})
    local descBox = textbox(mk, "", UDim2.new(1, 0, 0, 30), {PlaceholderText = "e.g. dark sunset with glowing embers, rounded", TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2})
    local tmStatus = label(mk, "", 10, "sub", false, {Size = UDim2.new(1, 0, 0, 14), LayoutOrder = 5})
    local busy = false
    local function generate()
        local desc = descBox.Text
        if #(desc:gsub("%s", "")) < 3 then toast("Describe the theme first", "bad", 1.6) return end
        if busy then return end
        busy = true; tmStatus.Text = "Designing your theme..."
        task.spawn(function()
            local sp, why
            local key = readKey()
            if key then sp, why = aiSpec(desc, key) end
            local used = "AI"
            if not sp then
                sp = keywordSpec(desc); used = "built-in generator"
                if key then tmStatus.Text = "AI unavailable (" .. tostring(why) .. ") - used built-in generator" end
            end
            registerTheme(sp, true)
            table.insert(customSpecs, sp); saveCustom()
            if used == "AI" or not key then tmStatus.Text = "Made \"" .. sp.name .. "\" with " .. used .. " - saved to the theme list" end
            busy = false
        end)
    end
    local btnRow = New("Frame", {Parent = mk, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 28), LayoutOrder = 3})
    list(btnRow, 6, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center)
    button(btnRow, "Generate", UDim2.fromOffset(100, 28), generate, true, {LayoutOrder = 1})
    button(btnRow, "Delete custom", UDim2.fromOffset(110, 28), function()
        if themeIndex <= BUILTIN then toast("Only custom themes can be deleted", "bad", 1.6) return end
        local nm = T.name
        table.remove(THEMES, themeIndex)
        Config.ThemeFX[nm] = nil
        for i = #customSpecs, 1, -1 do if customSpecs[i].name == nm then table.remove(customSpecs, i) end end
        saveCustom(); setTheme(XMAS)
    end, false, {LayoutOrder = 2})
    local exRow = New("Frame", {Parent = mk, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 24), LayoutOrder = 4})
    list(exRow, 5, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center)
    for i, ex in ipairs({"ocean glass", "lava dark rounded", "sakura light", "matrix hacker"}) do
        local b = button(exRow, ex, UDim2.fromOffset(#ex * 6 + 18, 22), function() descBox.Text = ex end, false, {LayoutOrder = i})
        b.TextSize = 10
    end
    local keyBox = textbox(mk, "", UDim2.new(1, 0, 0, 26), {PlaceholderText = "Optional: paste your Anthropic API key + Enter (smarter AI mode)", TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 6})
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
        P(function() if d.theme and THEMES[d.theme] then setTheme(d.theme, true) end end)
        P(function() if d.accent then setAccent(C3(d.accent[1], d.accent[2], d.accent[3])) end end)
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
        local d = {theme = themeIndex, accent = {math.floor(Accent.R * 255 + 0.5), math.floor(Accent.G * 255 + 0.5), math.floor(Accent.B * 255 + 0.5)},
            anim = S.anim, toasts = S.toasts, snow = S.snow, low = S.low, quality = S.quality, opac = S.opac, scale = S.uiScale, key = S.toggleKey.Name,
            panic = S.panicKey.Name, dash = S.dashKey.Name, round = S.round, toastPos = S.toastPos, remember = S.remember, features = feats, lang = I18N.code}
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
-- 8. BOOT / UNLOAD
------------------------------------------------------------------------
local function unload()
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
setOpen(true)
toast("SILO v2 loaded  -  " .. S.toggleKey.Name .. " or the logo toggles the window", "good", 3.5)
