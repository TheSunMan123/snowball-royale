-- everything a player sees and presses: the character menu, the buttons, the captions and the announcer. The show itself is in Show
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local Shared = RS:WaitForChild("Shared")
local E = require(Shared:WaitForChild("Engine"))
local World = require(Shared:WaitForChild("World"))
local Audio = require(Shared:WaitForChild("Audio"))
World.build()
local S = require(Shared:WaitForChild("Stage"))
local Avatar = require(Shared:WaitForChild("Avatar"))
local Show = require(Shared:WaitForChild("Show"))
local Cast = require(Shared:WaitForChild("Cast"))
local Models = require(Shared:WaitForChild("Models"))

local U = World.U
local me = Players.LocalPlayer
local myId = "u" .. me.UserId
local remote = RS:WaitForChild("Snowball")
local cam = workspace.CurrentCamera
local stage = Instance.new("Folder")
stage.Name = "Stage"
stage.Parent = workspace
pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
end)
local function T(v)
	return v ~= nil and v ~= false and v ~= 0 and v ~= ""
end

-- ---- who is who
local WHO = {
	[0] = { "Pip", "Penguin", "Common" }, [1] = { "Frosty", "Snowman", "Common" }, [2] = { "Rudy", "Reindeer", "Common" }, [3] = { "Jingle", "Elf", "Common" },
	[7] = { "Yuki", "Yeti", "Common" }, [9] = { "Mochi", "Snow bunny", "Common" }, [11] = { "Hoot", "Snowy owl", "Common" }, [25] = { "Lumi", "Snow lynx", "Common" }, [26] = { "Murray", "Moose", "Common" },
	[5] = { "Bjorn", "Polar bear", "Uncommon" }, [6] = { "Ginger", "Gingerbread", "Uncommon" }, [13] = { "Sammy", "Leopard seal", "Uncommon" },
	[23] = { "The Hunter", "Taiga trapper", "Rare" }, [24] = { "Greg", "Grizzly", "Rare" },
	[12] = { "The Shogun", "Wandering Shogun", "Epic" }, [19] = { "The Horseman", "Headless Horseman", "Epic" },
	[4] = { "Nick", "Santa", "Legendary" }, [22] = { "Mjolnir", "Storm Ram", "Legendary" }, [37] = { "The Corrupt King", "Fallen ruler", "Legendary" }, [8] = { "Krampus", "Krampus", "Legendary" },
}
local LOCK = { [8] = "Beat him in the Krampus raid on the web version", [12] = "Break him free in ice dragon raids on the web version", [19] = "He rides in the web version's Adventure", [22] = "Watch for him in matches", [37] = "Watch for him in matches" }
local owner = false

-- ---- colours and small helpers for the screens
local G = require(Shared:WaitForChild("UI"))
local INK, WHITE, FONT, BODY = G.INK, G.WHITE, G.FONT, G.BODY
local make, round, outline, text, icon = G.make, G.round, G.outline, G.text, G.icon
local RED, BLUE, GOLD, GREEN, ORANGE = Color3.fromRGB(229, 52, 75), Color3.fromRGB(35, 120, 224), Color3.fromRGB(255, 190, 46), Color3.fromRGB(34, 181, 115), Color3.fromRGB(255, 150, 40)
local TONE = { good = Color3.fromHex("7dffb0"), bad = Color3.fromHex("ff6b7d"), ice = Color3.fromHex("9fe4ff"), gold = Color3.fromHex("ffd24a"), pur = Color3.fromHex("c79bff"), rag = Color3.fromHex("ff6a4a"), blu = Color3.fromHex("8fb8ff"), [""] = WHITE }
local LEFT, TOP = Enum.TextXAlignment.Left, Enum.TextYAlignment.Top
local sfx, voice = Audio.fx, Audio.say
-- the game draws its own names and chat isn't used, so Roblox's own player list and chat stay out of the way
local function quietUI()
	for _, k in { Enum.CoreGuiType.Chat, Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.Backpack, Enum.CoreGuiType.Health, Enum.CoreGuiType.EmotesMenu } do
		pcall(StarterGui.SetCoreGuiEnabled, StarterGui, k, false)
	end
end
local gui = make("ScreenGui", { Name = "Snowball", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, me:WaitForChild("PlayerGui"))
local tagGui = make("ScreenGui", { Name = "SnowballTags", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = -1 }, me.PlayerGui)

local tags, newbie = {}, false
-- screen animations run on their own clock, so slow motion never touches them
local uiT = {}
local function ui(secs, fn, e)
	table.insert(uiT, { t0 = os.clock(), d = secs, f = fn, e = e or S.ez.out })
	fn(0)
end
game:GetService("RunService").RenderStepped:Connect(function()
	for i = #uiT, 1, -1 do
		local w = uiT[i]
		local t = math.min(1, (os.clock() - w.t0) / w.d)
		if t >= 1 then
			table.remove(uiT, i)
		end
		w.f(if t >= 1 then 1 else math.min(0.9999, w.e(t)))
	end
	for _, g in tags do
		if g.ag.Enabled then
			g.aim.Position = UDim2.new(0.5, 0, 0.5, math.sin(os.clock() * 7) * 5)
		end
	end
end)

-- ---- state
local match, disp, phase, choice, arm, ends, anyHit = nil, {}, "lobby", nil, nil, 0, false
local seen, looking = nil, false
local myChar, run = 0, 0
local function find(id)
	if match then
		for i, p in match.players do
			if p.id == id then
				return p, i
			end
		end
	end
	return nil, 0
end
local function nameOf(id)
	local p = find(id)
	return if p then p.name else ""
end
local function mine()
	return find(myId)
end

-- ---- pop-ups over somebody, and big words in the middle. One at a time each
local popped = {}
local function pop(id, words, tone, long)
	local a = Show.by(id)
	if not a or not tags[id] then
		return
	end
	-- a word and a number at the same time: the number goes above, the word below
	local now, num = os.clock(), words:match("%-%d") ~= nil
	local q = popped[id]
	-- two throws can earn the same word at once: say it once
	if q and q.last == words and now - q.t < 0.5 and not num then
		return
	end
	if not q or now - q.t > 0.8 then
		q = { t = now, w = 0 }
		popped[id] = q
	end
	local low = if num then -0.62 else q.w * 0.6
	if not num then
		q.t, q.w, q.last = now, q.w + 1, words
	end
	local at = make("Part", { Anchored = true, CanCollide = false, CanQuery = false, Transparency = 1, Size = Vector3.new(0.1, 0.1, 0.1), Position = (a.home + Vector3.new(0, 1.7 * a.s - low * 0.75, 0)) * U }, stage)
	local px = math.clamp(S.H * 0.075, 30, 58)
	local b = make("BillboardGui", { Adornee = at, Size = UDim2.fromOffset(px * 6, px), AlwaysOnTop = true, LightInfluence = 0 }, tagGui)
	local l = outline(text(b, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), Text = words, TextColor3 = TONE[tone or ""] or WHITE }), INK, 3)
	local st = l:FindFirstChildOfClass("UIStroke")
	local life = if long then 1.7 else 1.1
	Show.busy = math.max(Show.busy, S.now + (if long then 1.5 else 0.95))
	ui(0.2, function(t)
		l.Size = UDim2.fromScale(0.4 + 0.6 * t, 0.4 + 0.6 * t)
	end, S.ez.back)
	task.delay(life - 0.35, function()
		ui(0.35, function(t)
			b.StudsOffsetWorldSpace = Vector3.new(0, 0.5 * t * U, 0)
			l.TextTransparency, st.Transparency = t, t
			if t >= 1 then
				b:Destroy()
				at:Destroy()
			end
		end)
	end)
end
local ban = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.3), Size = UDim2.fromScale(0.86, 0.17), BackgroundTransparency = 1, Visible = false, ZIndex = 5 }, gui)
make("UISizeConstraint", { MaxSize = Vector2.new(900, 170) }, ban)
local banS = make("UIScale", {}, ban)
local banA = outline(text(ban, { Size = UDim2.fromScale(1, 0.66), ZIndex = 5 }), INK, 5)
local banB = round(text(ban, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.7), Size = UDim2.fromScale(0.6, 0.29), BackgroundTransparency = 0.05, BackgroundColor3 = INK, ZIndex = 5 }), 12)
make("UIPadding", { PaddingTop = UDim.new(0.14, 0), PaddingBottom = UDim.new(0.14, 0), PaddingLeft = UDim.new(0.04, 0), PaddingRight = UDim.new(0.04, 0) }, banB)
local banId = 0
local function banner(big, small, tone, secs)
	banId += 1
	local id = banId
	banA.Text, banA.TextColor3, banB.Text, banB.Visible = big, TONE[tone or ""] or WHITE, small or "", small ~= nil
	ban.Visible = true
	Show.busy = math.max(Show.busy, S.now + 1.7)
	ui(0.25, function(t)
		banS.Scale = 1.5 - 0.5 * t
	end, S.ez.back)
	task.delay(secs or 1.9, function()
		if banId == id then
			ban.Visible = false
		end
	end)
end

-- ---- cutscene dressing: black bars, the name of the move, the list, a dip to black
local bars = {}
for i = 0, 1 do
	bars[i + 1] = make("Frame", { AnchorPoint = Vector2.new(0, i), Position = UDim2.fromScale(0, i), Size = UDim2.fromScale(1, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 8 }, gui)
end
local ftitle = outline(text(gui, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.947), Size = UDim2.fromScale(0.8, 0.078), ZIndex = 9, Visible = false }), Color3.fromRGB(12, 10, 24), 4)
make("UISizeConstraint", { MaxSize = Vector2.new(900, 78) }, ftitle)
local FTONE = { wrath = "ff6a3a", nick = "ffd76a", edge = "c79bff", ride = "ff9a3a", storm = "8fb0ff", blast = "bcd4ff", rage = "ff5a3a", king = "ff3a50" }
local dark = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 7 }, gui)
local hurt = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(255, 40, 60), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 1 }, gui)
local scroll = round(make("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0.05, 0.5), Size = UDim2.fromScale(0.26, 0.6), BackgroundColor3 = Color3.fromHex("f3e2bd"), ZIndex = 9, Visible = false }, gui), 10)
make("UISizeConstraint", { MinSize = Vector2.new(170, 200), MaxSize = Vector2.new(330, 460) }, scroll)
outline(scroll, Color3.fromHex("7a4a24"), 4)
text(scroll, { Position = UDim2.fromScale(0.08, 0.04), Size = UDim2.fromScale(0.84, 0.13), Text = "Naughty list", TextColor3 = Color3.fromHex("8c1c22"), ZIndex = 10 })
local lines = {}
local inFilm = false
local hud -- set further down: shows or hides the buttons and names
local function film(d)
	inFilm = d ~= nil
	local h0 = bars[1].Size.Y.Scale
	local h1 = if d then 0.105 else 0
	ui(0.25, function(t)
		for _, b in bars do
			b.Size = UDim2.fromScale(1, h0 + (h1 - h0) * t)
		end
	end)
	ftitle.Visible, scroll.Visible = d ~= nil and not d.list, d ~= nil and d.list ~= nil
	if d then
		ftitle.Text, ftitle.TextColor3 = d.t, Color3.fromHex(FTONE[d.k] or "ffffff")
		ui(0.4, function(t)
			ftitle.TextTransparency = 1 - t
			ftitle.Position = UDim2.fromScale(0.5, 0.96 - 0.013 * t)
		end)
		for _, l in lines do
			l.t:Destroy()
		end
		lines = {}
		if d.list then
			local n = math.max(5, #d.list)
			for i, o in d.list do
				local l = text(scroll, { Position = UDim2.fromScale(0.1, 0.2 + (i - 1) * 0.76 / n), Size = UDim2.fromScale(0.8, 0.6 / n), Text = nameOf(o[1]), TextColor3 = Color3.fromHex("3a2a22"), TextXAlignment = LEFT, ZIndex = 10 })
				lines[i] = { t = l, s = make("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(-0.04, 0.5), Size = UDim2.new(0, 0, 0, 4), BackgroundColor3 = Color3.fromHex("d3203a"), BorderSizePixel = 0, Rotation = -2, ZIndex = 11 }, l) }
			end
		end
	end
	hud()
end

-- ---- round number and clock
local top = round(make("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -62, 0, 9), Size = UDim2.fromOffset(166, 44), BackgroundColor3 = INK, BackgroundTransparency = 0.1, Visible = false }, gui), 23)
local roundText = text(top, { Position = UDim2.new(0, 18, 0.18, 0), Size = UDim2.new(0.58, -10, 0.64, 0), TextXAlignment = LEFT })
local clock = round(text(top, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -5, 0.5, 0), Size = UDim2.fromOffset(38, 38), BackgroundTransparency = 0, BackgroundColor3 = WHITE, TextColor3 = INK }), 19)
make("UIPadding", { PaddingTop = UDim.new(0.18, 0), PaddingBottom = UDim.new(0.18, 0) }, clock)

-- ---- the move buttons
local dock = make("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -12), Size = UDim2.new(1, -20, 0, 84), BackgroundTransparency = 1, Visible = false }, gui)
local dockMax = make("UISizeConstraint", { MaxSize = Vector2.new(720, 200) }, dock)
local grid = make("UIGridLayout", { CellPadding = UDim2.fromOffset(8, 8), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, dock)
local hint = outline(text(gui, { AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.new(0.94, 0, 0, 24), Visible = false }), INK, 2.5)
local mineBox = make("Frame", { AnchorPoint = Vector2.new(0, 1), Size = UDim2.fromOffset(176, 54), BackgroundTransparency = 1, Visible = false }, gui)
local MOVES = { "throw", "giant", "block", "load", "power", "mirror", "blizzard", "bandage", "grab" }
local NAMES = { throw = "Throw", giant = "Giant", block = "Block", load = "Reload", mirror = "Mirror", blizzard = "Blizzard", bandage = "Bandage", grab = "Grab" }
local buttons, choose = {}, nil
local keys, spot = UIS.KeyboardEnabled and not UIS.TouchEnabled, 0
for i, k in MOVES do
	local x = G.button(dock, { Name = k, LayoutOrder = i }, G.TINT[k], 18)
	x.icon = icon(x.face, k, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.05, 0), Size = UDim2.fromScale(0.9, 0.5) })
	x.title = outline(text(x.face, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromScale(0.92, 0.25), Text = NAMES[k] or "" }), G.INK, 1.6)
	x.sub = text(x.face, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.76), Size = UDim2.fromScale(0.92, 0.21), Font = BODY })
	x.sub.FontFace = Font.fromEnum(BODY)
	x.sub.FontFace.Weight = Enum.FontWeight.ExtraBold
	x.key = round(text(x.face, { Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 0.25, BackgroundColor3 = INK, Visible = false, ZIndex = 4 }), 6)
	make("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2) }, x.key)
	buttons[k] = x
	x.b.Activated:Connect(function()
		choose(k)
	end)
end
local function rivals()
	local L = {}
	for _, p in match.players do
		if T(p.alive) and p.id ~= myId then
			table.insert(L, p)
		end
	end
	return L
end
local function powerText(p)
	local w = E.POWERS[p.char + 1]
	local early = match.round < E.RULES.power - (if p.char == 8 then 1 else 0)
	local cost = E.price(match, p)
	if not T(p.pow) then
		if T(p.axe) then
			return "In the air", false
		elseif T(p.rest) then
			local n = p.rest - match.round
			return if n > 1 then "In " .. n .. " rounds" else "Next round", false
		end
		return "Used", false
	elseif looking then
		return "Watching", false
	elseif early then
		return "Round " .. E.RULES.power - (if p.char == 8 then 1 else 0), false
	elseif p.char == 1 and p.hp >= 3 then
		return "Full lives", false
	elseif cost > p.ammo then
		return "Needs 1", false
	elseif cost > 0 then
		return "1 ball", true
	elseif (p.cool or 0) >= match.round then
		return "Next round", false
	end
	return if p.pow > 1 then p.pow .. " uses" else "Power", true
end
local function hintText(p)
	if not choice then
		if looking then
			return "You see every pick. Now choose your move"
		elseif arm then
			return if arm == "giant" then "Who gets the giant snowball?" elseif arm == "power" then E.POWERS[p.char + 1].n .. ": tap a rival" else "Tap who to hit"
		elseif p.ammo == 0 then
			return if T(match.gift) then "Out of snowballs. Pick another move" else "Out of snowballs. Reload or block"
		end
		return if T(match.gift) then "Tap a rival, or go for the present" else "Tap a rival to throw, or pick a move"
	end
	local n = nameOf(choice.to)
	return ({ throw = "Snowball at " .. n, giant = "Giant snowball at " .. n, block = "Hiding behind your fort", load = "Packing a snowball", bandage = "Bandaging the cut. You can still be hit", grab = "Going for the present", mirror = "Ice mirror up. Throws bounce back", blizzard = "Calling the blizzard", power = E.POWERS[p.char + 1].n .. (if n ~= "" then " on " .. n else "") .. (if E.POWERS[p.char + 1].k == "eyes" then ". You see every pick once everyone locks in" else "") })[choice.t] or ""
end
local function paint()
	if not match then
		return
	end
	local p = mine()
	local on = (phase == "pick" or phase == "peek" and looking) and p and T(p.alive) and not T(p.frozen)
	if not p then
		return
	end
	local kneels = false
	if T(p.knee) then
		kneels = true
		for _, q in rivals() do
			if q.id ~= p.knee then
				kneels = false
			end
		end
	end
	local w = E.POWERS[p.char + 1]
	local raging = T(E.raging(match, p))
	local ptxt, pok = powerText(p)
	local fierce = T(E.fierce(match, p)) and (not T(E.duel(match)) or p.ammo > 1)
	local info = {
		throw = { if kneels then "Kneeling" elseif raging then p.ammo .. (if p.ammo == 1 then " giant" else " giants") elseif fierce then "2 damage" else p.ammo .. " left", p.ammo > 0 and not kneels },
		giant = { if kneels then "Kneeling" elseif p.ammo >= 3 then "2 damage" else "Needs 3", p.ammo >= 3 and not kneels },
		block = { if T(match.storm) then "Melted" elseif raging then "Raging" elseif p.fort > 0 then p.fort .. (if p.fort == 1 then " use" else " uses") else "Resting", not T(match.storm) and p.fort > 0 and not raging },
		load = { if p.ammo >= 6 then "Full" else "+1 ball", p.ammo < 6 },
		power = { if kneels and T(w.aim) then "Kneeling" else ptxt, pok and not (kneels and T(w.aim)) },
		mirror = { if T(match.storm) then "Melted" else "Use it", not T(match.storm), p.item == "mirror" },
		blizzard = { "Use it", true, p.item == "blizzard" },
		bandage = { "Stop bleed", true, T(p.bleed) },
		grab = { "Present", true, T(match.gift) },
	}
	buttons.power.title.Text = w.s
	G.setIcon(buttons.power.icon, "p" .. p.char)
	local n = 0
	local t = if choice then choice.t else arm
	for _, k in MOVES do
		local x, q = buttons[k], info[k]
		x.b.Visible = q[3] ~= false
		n += if x.b.Visible then 1 else 0
		x.key.Text = tostring(n)
		x.key.Visible = keys and S.H >= 420
		local ok = on and q[2]
		x.sub.Text = q[1]
		x.tint(if ok then G.TINT[k] else G.TINT.off)
		x.b.Active = ok
		x.icon.ImageTransparency = if ok then 0 else 0.45
		x.title.TextTransparency, x.sub.TextTransparency = if ok then 0 else 0.2, if ok then 0 else 0.2
		x.line.Thickness = if t == k then 4 else 0
		x.lift(if t == k then 8 else 0)
	end
	local wide = S.W > 640
	local cols = if wide or n <= 5 then math.min(n, if wide then 9 else 5) else math.ceil(n / 2)
	local rows = math.ceil(n / cols)
	local h = if S.H < 480 then 66 elseif rows > 1 then 72 else 96
	dockMax.MaxSize = Vector2.new(if n > 5 then 940 else 720, 300)
	dock.Size = UDim2.new(1, -20, 0, rows * h + (rows - 1) * 8)
	grid.CellSize = UDim2.new(1 / cols, -8, 0, h)
	local up = rows * h + (rows - 1) * 8 + 18
	hint.Position = UDim2.new(0.5, 0, 1, -up)
	mineBox.Position = UDim2.new(0, 14, 1, -up - 26)
	S.top, S.bottom = (if S.H < 480 then 62 else 92), up + 30
	hint.Text = if T(p.frozen) then "Frozen. You miss this round" elseif phase == "peek" and not looking then "Somebody is reading everyone's picks" else hintText(p)
	for id, g in tags do
		local q = find(id)
		g.line.Thickness = if choice and choice.to == id then 4 else 0
		-- in your very first match the arrows show who you can hit
		g.ag.Enabled = on and id ~= myId and T(q.alive) and (if choice then choice.to == id else arm ~= nil or newbie and p.ammo > 0)
	end
end
hud = function()
	local p = match and mine()
	local open = match ~= nil and not inFilm and phase ~= "lobby"
	top.Visible = open and phase ~= "over" and phase ~= "demo"
	dock.Visible = open and p ~= nil and T(p.alive) and phase ~= "over"
	hint.Visible = open and p ~= nil and T(p.alive) and (phase == "pick" or phase == "peek")
	mineBox.Visible = open and p ~= nil and phase ~= "over"
	for id, g in tags do
		g.g.Enabled = open and id ~= myId and phase ~= "over"
	end
end
choose = function(t, to)
	local p = mine()
	if not (phase == "pick" or phase == "peek" and looking) or not p or not T(p.alive) then
		return
	end
	local aimed = t == "throw" or t == "giant" or t == "power" and T(E.POWERS[p.char + 1].aim)
	if aimed and not to then
		local f = rivals()
		if #f == 1 then
			to = f[1].id
		elseif choice and choice.to then
			to = choice.to
		else
			arm, choice = t, nil
			sfx("tap")
			paint()
			return
		end
	end
	if T(p.knee) and to == p.knee then
		sfx("no")
		hint.Text = "You're kneeling to " .. nameOf(to) .. ". Pick somebody else"
		return
	end
	local a = { t = t, to = if aimed then to else nil }
	if looking and t == "power" or not T(E.legal(match, p, a)) then
		sfx("no")
		return
	end
	choice, arm = a, nil
	sfx("pick")
	remote:FireServer({ k = "act", a = a })
	paint()
end
-- keyboard and controller. 1 to 9 pick a move, left and right change who it's for
local function nextRival(step)
	local L = rivals()
	if #L == 0 then
		return
	end
	local at = {}
	for _, p in L do
		local a = Show.by(p.id)
		at[p.id] = if a then cam:WorldToViewportPoint(a.home * U).X else 0
	end
	table.sort(L, function(a, b)
		return at[a.id] < at[b.id]
	end)
	local k = 0
	for i, p in L do
		if choice and choice.to == p.id then
			k = i
		end
	end
	k = if k == 0 then (if step > 0 then 1 else #L) else (k - 1 + step) % #L + 1
	choose(arm or (if choice and choice.to then choice.t else "throw"), L[k].id)
end
local DIGIT = { One = 1, Two = 2, Three = 3, Four = 4, Five = 5, Six = 6, Seven = 7, Eight = 8, Nine = 9 }
local menuKey, overKey, endKey, demoKey
UIS.InputBegan:Connect(function(input, used)
	local k = input.KeyCode.Name
	if used or k == "Unknown" then
		return
	end
	if phase == "lobby" then
		return menuKey(k)
	elseif phase == "demo" then
		return demoKey(k)
	elseif phase == "over" then
		if k == "Return" or k == "Space" or k == "ButtonA" then
			overKey("again")
		elseif k == "Escape" or k == "Backspace" or k == "ButtonB" then
			overKey("menu")
		end
		return
	elseif k == "Return" or k == "Space" or k == "ButtonA" then
		return endKey()
	end
	if not (phase == "pick" or phase == "peek" and looking) or not mine() then
		return
	end
	local L = {}
	for _, m in MOVES do
		if buttons[m].b.Visible then
			table.insert(L, m)
		end
	end
	if DIGIT[k] and L[DIGIT[k]] then
		if buttons[L[DIGIT[k]]].b.Active then
			choose(L[DIGIT[k]])
		else
			sfx("no")
		end
	elseif k == "Left" or k == "A" or k == "ButtonL1" then
		nextRival(-1)
	elseif k == "Right" or k == "D" or k == "ButtonR1" then
		nextRival(1)
	elseif k == "DPadLeft" or k == "DPadRight" then
		-- the controller steps along the moves, skipping the ones you can't use
		local step = if k == "DPadLeft" then -1 else 1
		for _ = 1, #L do
			spot = (spot - 1 + step) % #L + 1
			if buttons[L[spot]].b.Active then
				choose(L[spot])
				break
			end
		end
	end
end)
UIS.LastInputTypeChanged:Connect(function(t)
	local now = t == Enum.UserInputType.Keyboard or keys and t ~= Enum.UserInputType.Touch and not t.Name:find("Gamepad")
	if now ~= keys then
		keys = now
		if match then
			paint()
		end
	end
end)
-- tap a rival: aim whatever is picked at them, or throw. Tap the present to go for it
UIS.InputBegan:Connect(function(input, used)
	if used or not (phase == "pick" or phase == "peek" and looking) or input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
		return
	end
	local ray = cam:ScreenPointToRay(input.Position.X, input.Position.Y)
	local q = RaycastParams.new()
	q.FilterDescendantsInstances, q.FilterType = { stage }, Enum.RaycastFilterType.Include
	local hit = workspace:Raycast(ray.Origin, ray.Direction * 300, q)
	if hit then
		for _, a in S.avs do
			if hit.Instance == a.hit and a.id ~= myId and T(find(a.id).alive) then
				local t = arm or (if choice and choice.to and (choice.t == "giant" or choice.t == "power") then choice.t else "throw")
				choose(t, a.id)
				return
			end
		end
	elseif T(match.gift) then
		local v = cam:WorldToViewportPoint(Vector3.new(0, 0.6 * U, 0))
		if (Vector2.new(v.X, v.Y) - Vector2.new(input.Position.X, input.Position.Y + game:GetService("GuiService"):GetGuiInset().Y)).Magnitude < 60 then
			choose("grab")
		end
	end
end)

-- ---- names and lives over their heads
local function actIcon(p, a)
	return if a.t == "power" then "p" .. p.char elseif a.t == "idle" then nil else a.t
end
local CHIP = { throw = "red", giant = "giant", block = "block", load = "load", power = "power", mirror = "mirror", blizzard = "blizzard", bandage = "bandage", grab = "grab", frozen = "mirror", dig = "grab" }
-- the move somebody made, as a badge over their name
local function chip(id, what, kind, note)
	local g = tags[id]
	if not g then
		return
	end
	if what and not (g.act.Visible and g.what == what) then
		G.setIcon(g.actI, what)
		local t = G.TINT[CHIP[kind] or "block"]
		G.grad(g.act, t[1], t[2])
		local z = g.act:FindFirstChildOfClass("UIScale")
		ui(0.25, function(k)
			z.Scale = 0.3 + 0.7 * k
		end, S.ez.back)
	end
	g.what, g.act.Visible = what, what ~= nil
	g.note.Visible, g.note.Text = note ~= nil, note or ""
end
local function tag(id)
	local g, p = tags[id], find(id)
	if not g or not p then
		return
	end
	local hp = math.max(0, disp[id])
	local L = {}
	for i = 1, E.RULES.lives do
		table.insert(L, if i <= hp then "heart" else "off")
	end
	if hp > 0 then
		local v = E.PASSIVE[p.char + 1]
		for _, q in { { p.pow, "p" .. p.char }, { p.item, p.item }, { p.bleed, "bleed" }, { p.charged, "storm" }, { p.fd == 1, "feud" }, { p.char == 24 and E.raging(match, p), "p24" }, { p.subj, "shd" }, { p.knee, "knee" }, { v and p.char == 4 and not T(p.saved), "miracle" } } do
			if T(q[1]) and #L < 7 then
				table.insert(L, q[2])
			end
		end
	end
	local key = table.concat(L, ",")
	if g.key ~= key then
		-- a heart that goes, jumps
		local lost = g.hp_ and hp < g.hp_
		g.key, g.hp_ = key, hp
		for i, im in g.L do
			local n = L[i]
			im.Visible = n ~= nil
			if n then
				G.setIcon(im, n)
				im.Size = UDim2.fromOffset(if i > 3 then 19 else 21, if i > 3 then 19 else 21)
				if lost and i == hp + 1 then
					ui(0.4, function(t)
						im.Rotation = math.sin(t * 25) * 25 * (1 - t)
					end)
				end
			end
		end
	end
	g.f.BackgroundTransparency = if hp > 0 then 0.1 else 0.6
end
local function buildTags()
	for _, g in tags do
		g.g:Destroy()
		g.ag:Destroy()
		g.f:Destroy()
	end
	tags = {}
	local many = #match.players > 5
	for i, p in match.players do
		local a = Show.by(p.id)
		local isMe = p.id == myId
		local g = make("BillboardGui", { Adornee = a.hit, Size = UDim2.fromOffset(if many then 112 else 132, 92), ClipsDescendants = false, StudsOffsetWorldSpace = Vector3.new(0, 1.62 * a.s * U, 0), SizeOffset = Vector2.new(0, 0.5), AlwaysOnTop = true, LightInfluence = 0, Enabled = false }, tagGui)
		local f = round(make("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = if isMe then UDim2.fromScale(1, 1) else UDim2.new(1, 0, 0, 50), BackgroundColor3 = INK, BackgroundTransparency = 0.1 }, if isMe then mineBox else g), 14)
		local line = make("UIStroke", { Color = GOLD, Thickness = 0 }, f)
		round(make("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 9, 0.27, 0), Size = UDim2.fromOffset(10, 10), BackgroundColor3 = Color3.fromHex(Avatar.SEAT[(i - 1) % 8 + 1]) }, f), 5)
		text(f, { Position = UDim2.new(0, 23, 0.06, 0), Size = UDim2.new(1, -31, 0.42, 0), Text = p.name, TextColor3 = if isMe then GOLD else WHITE, TextXAlignment = LEFT })
		local row = make("Frame", { Position = UDim2.new(0, 6, 1, -26), Size = UDim2.new(1, -12, 0, 23), BackgroundTransparency = 1 }, f)
		make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = if isMe then Enum.HorizontalAlignment.Left else Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 0) }, row)
		local L = {}
		for k = 1, 7 do
			L[k] = icon(row, "heart", { LayoutOrder = k, Size = UDim2.fromOffset(21, 21) })
		end
		local ok = round(make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -3, 0, 3), Size = UDim2.fromOffset(24, 24), BackgroundColor3 = GREEN, Visible = false, ZIndex = 3 }, f), 1)
		outline(ok, WHITE, 2)
		icon(ok, "check", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.8, 0.8), ZIndex = 4 })
		local act = round(make("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = if isMe then UDim2.new(1, 30, 1, -4) elseif a.home.X > 0.5 then UDim2.new(0, -26, 1, -4) else UDim2.new(1, 26, 1, -4), Size = UDim2.fromOffset(42, 42), Visible = false, ZIndex = 2 }, if isMe then f else g), 1)
		outline(act, WHITE, 2.5)
		make("UIScale", {}, act)
		local actI = icon(act, "throw", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.86, 0.86), ZIndex = 3 })
		local note = round(text(act, { AnchorPoint = Vector2.new(0.5, 1), Position = if isMe then UDim2.new(0.5, 0, 0, 2) else UDim2.new(0.5, 0, 1, 19), Size = UDim2.fromOffset(92, 17), BackgroundTransparency = 0, BackgroundColor3 = RED, Visible = false, ZIndex = 4 }), 8)
		-- a bobbing arrow over whoever you aim at
		local ag = make("BillboardGui", { Adornee = a.hit, Size = UDim2.fromOffset(44, 60), StudsOffsetWorldSpace = Vector3.new(0, 1.42 * a.s * U, 0), AlwaysOnTop = true, LightInfluence = 0, Enabled = false }, tagGui)
		local aim = round(make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(32, 32), BackgroundColor3 = Color3.fromHex("ff4256"), BorderSizePixel = 0 }, ag), 1)
		outline(aim, WHITE, 2.5)
		icon(aim, "right", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.54), Size = UDim2.fromScale(0.82, 0.82), Rotation = 90 })
		tags[p.id] = { ag = ag, aim = aim, g = g, f = f, L = L, ok = ok, line = line, act = act, actI = actI, note = note }
		tag(p.id)
	end
end

-- ---- which moment of the round the announcer talks about: at most one, picked the way the web game picks it
local function headline(res, alive0, fin)
	local V = res.events
	local function one(k)
		for _, e in V do
			if e.e == k then
				return e
			end
		end
		return nil
	end
	local function any(f)
		for _, e in V do
			if f(e) then
				return true
			end
		end
		return false
	end
	local up, R = 0, math.random()
	for _, p in fin.players do
		up += if T(p.alive) then 1 else 0
	end
	if any(function(e)
		return e.k == "wrath"
	end) then
		return "film", "p8"
	elseif T(fin.over) then
		return nil
	end
	local ko = one("ko")
	if ko then
		return "ko", if up == 2 and alive0 > 2 then "final2" elseif #ko.ids > 2 then "tko" elseif #ko.ids > 1 then "dko" else "ko" .. math.random(0, 2)
	elseif one("miracle") then
		return "miracle", "miracle"
	end
	for _, e in V do
		if e.e == "power" and not T(e.pre) then
			return "pw" .. e.c, "p" .. e.c
		end
	end
	if one("head") then
		return "head", "headoff"
	elseif one("blizzard") then
		return "blizzard", "blizzard"
	elseif any(function(e)
		return e.res == "mirror"
	end) then
		return "mirror", "mirror"
	end
	local it = one("item")
	if it then
		return "item", ({ cocoa = "cocoa", pile = "pile", mirror = "getmirror", blizzard = "getblizzard" })[it.k]
	elseif any(function(e)
		return T(e.g)
	end) then
		return "throw", "giant"
	elseif one("bump") then
		return "bump", "bump"
	end
	local hit = false
	for _, n in res.dmg do
		hit = hit or n > 0
	end
	if hit and not anyHit then
		return "hit", "first"
	elseif not hit and any(function(e)
		return e.res == "block"
	end) and R < 0.6 then
		return "block", "block"
	elseif not hit and match.round > 2 and not one("ball") and R < 0.4 then
		return "end", "quiet"
	end
	return nil
end

-- ---- the show, and what the screens do at each moment of it
local cutBox = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 64), Size = UDim2.fromOffset(300, 190), BackgroundTransparency = 1 }, gui)
make("UIListLayout", { Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, cutBox)
local cutId = 0
local function cutIn(L)
	sfx("gift")
	cutBox:ClearAllChildren()
	make("UIListLayout", { Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, cutBox)
	cutId += 1
	local id = cutId
	for i, e in L do
		if i <= 3 then
			local _, seat = find(e.by)
			local r = G.RAR[WHO[e.c][3]]
			local f = round(make("Frame", { LayoutOrder = i, Size = UDim2.fromOffset(300, 64) }, cutBox), 18)
			G.grad(f, r.a, r.b)
			outline(f, WHITE, 3)
			icon(f, "p" .. e.c, { Position = UDim2.fromOffset(8, 5), Size = UDim2.fromOffset(54, 54) })
			outline(text(f, { Position = UDim2.fromOffset(70, 7), Size = UDim2.new(1, -82, 0, 29), Text = E.POWERS[e.c + 1].n, TextXAlignment = LEFT }), INK, 2)
			round(make("Frame", { Position = UDim2.fromOffset(71, 43), Size = UDim2.fromOffset(10, 10), BackgroundColor3 = Color3.fromHex(Avatar.SEAT[(seat - 1) % 8 + 1]) }, f), 5)
			outline(text(f, { Position = UDim2.fromOffset(86, 38), Size = UDim2.new(1, -98, 0, 19), Text = nameOf(e.by), TextXAlignment = LEFT }), INK, 1.5)
			local z = make("UIScale", {}, f)
			ui(0.25, function(t)
				z.Scale = 0.5 + 0.5 * t
			end, S.ez.back)
		end
	end
	task.delay(1.5, function()
		if cutId == id then
			cutBox:ClearAllChildren()
		end
	end)
end
local caught = {}
local function react(res, fin)
	local when, line
	local alive0 = 0
	for _, p in match.players do
		alive0 += if disp[p.id] > 0 then 1 else 0
	end
	when, line = headline(res, alive0, fin)
	local function cue(k)
		if line and when == k then
			voice(line)
			line = nil
		end
	end
	local function gain(id, n)
		disp[id] = math.min(3, disp[id] + n)
		tag(id)
	end
	return function(k, d)
		cue(k)
		if k == "sfx" then
			sfx(d)
		elseif k == "reveal" then
			sfx("tick")
		elseif k == "throw" then
			sfx("whoosh")
		elseif k == "film" then
			cutBox:ClearAllChildren()
			film(d)
		elseif k == "filmoff" then
			film(nil)
		elseif k == "nametitle" then
			ftitle.Visible = false
		elseif k == "listoff" then
			scroll.Visible = false
		elseif k == "strike" then
			local l = lines[d]
			if l then
				ui(0.12, function(t)
					l.s.Size = UDim2.new(1.08 * t, 0, 0, 4)
				end)
			end
		elseif k == "dip" then
			ui(0.2, function(t)
				dark.BackgroundTransparency = 1 - t
				if t >= 1 then
					ui(0.3, function(u)
						dark.BackgroundTransparency = u
					end)
				end
			end)
		elseif k == "KNEEL" then
			local l = outline(text(gui, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.36), Size = UDim2.fromScale(0.9, 0.3), Text = "KNEEL!", TextColor3 = Color3.fromHex("ff2438"), ZIndex = 10 }), Color3.fromHex("1a0308"), 8)
			local z = make("UIScale", {}, l)
			ui(0.12, function(t)
				z.Scale = 2.2 - 1.2 * t
			end)
			task.delay(1, function()
				ui(0.3, function(t)
					l.TextTransparency = t
					l:FindFirstChildOfClass("UIStroke").Transparency = t
					if t >= 1 then
						l:Destroy()
					end
				end)
			end)
		elseif k == "night" then
			ui(0.3, function(t)
				dark.BackgroundTransparency = if d then 1 - 0.3 * t else 0.7 + 0.3 * t
			end)
		elseif k == "cue" then
			cue("pw" .. d[1].c)
		elseif k == "cut" then
			for _, e in d do
				cue("pw" .. e.c)
			end
			cutIn(d)
		elseif k == "done" then
			for _, id in d do
				chip(id, nil)
			end
		elseif k == "hold" then
			for _, id in d do
				chip(id, nil)
				pop(id, "Move saved", "good")
			end
		elseif k == "hit" then
			disp[d.id] -= d.n or 0
			tag(d.id)
			pop(d.id, (if d.bleed then "Bleed " elseif d.gd then "Grudge " else "") .. "-" .. d.n, if d.bleed then "pur" elseif d.gd then "rag" else "bad")
			sfx(if d.n > 1 then "big" else "splat")
			if d.id == myId then
				ui(0.5, function(t)
					hurt.BackgroundTransparency = 0.72 + 0.28 * t
				end)
			end
		elseif k == "head" then
			pop(d.id, "Lost his head", "pur")
			sfx("headoff")
		elseif k == "dodge" then
			sfx("whoosh")
			local q = find(d.to)
			pop(d.to, if q and q.char == 9 then "Not her" else "Dodged", "ice")
		elseif k == "block" then
			sfx("block")
			pop(d.to, "Blocked")
		elseif k == "smash" then
			sfx("big")
			pop(d.to, "Smashed", "bad")
		elseif k == "broke" then
			sfx("shatter")
			pop(d.to, "Fort broken", "bad")
		elseif k == "mirror" then
			sfx("ice")
			pop(d.to, "Reflected", "ice")
		elseif k == "decoy" then
			sfx("block")
			pop(d.via, "Decoy", "gold")
		elseif k == "froze" then
			pop(d.to, "Frozen!", "ice")
			sfx("ice")
		elseif k == "soft" then
			pop(d.to, "Caught off guard", "blu")
		elseif k == "pierce" then
			pop(d.to, "Shot through!", "blu")
		elseif k == "bleeding" then
			sfx("splat")
			pop(d.id, "Bleeding", "bad", true)
			if d.id == myId then
				banner("You're bleeding", "Bandage it, or lose a life next round", "bad")
			end
		elseif k == "bleed" then
			sfx("slash")
			local p = find(d.id)
			p.bleed = nil
		elseif k == "bandage" then
			find(d.id).bleed = nil
			tag(d.id)
			pop(d.id, "Bleeding stopped", "good")
		elseif k == "took" then
			local c = d.took or 0
			pop(d.by, if c > 0 then "Stole " .. c .. (if c == 1 then " snowball" else " snowballs") else "No snowballs to steal", if c > 0 then "good" else "", true)
		elseif k == "fury" then
			if d.fury ~= 2 then
				sfx("slash")
			end
		elseif k == "spent" then
			find(d.by).charged = nil
			tag(d.by)
		elseif k == "charge" then
			find(d.id).charged = true
			tag(d.id)
			pop(d.id, "Charged up", "blu")
		elseif k == "stand" then
			sfx("draw")
			pop(d.id, "Last Stand", "pur")
		elseif k == "raging" then
			pop(d.by, "Raging", "rag")
		elseif k == "feud" then
			pop(d.id, "Holds a grudge", "rag", true)
		elseif k == "catch" then
			local n = (caught[d.id] or 0) + d.n
			caught[d.id] = n
			if n == d.n then
				task.delay(0.26, function()
					pop(d.id, if caught[d.id] > 1 then "Caught " .. caught[d.id] .. "!" else "Caught it!", "good")
					caught[d.id] = nil
				end)
			end
		elseif k == "axe" then
			if d.s == "in" then
				pop(d.e.id, "Look up!", "blu")
			elseif disp[d.e.by] > 0 then
				find(d.e.by).axe = nil
				pop(d.e.by, "Caught it!", "good", true)
			end
		elseif k == "knee" then
			pop(d.to, if d.to == myId then "You kneel" else "Kneels", "rag")
		elseif k == "shield" then
			find(d.id).subj = nil
			tag(d.id)
			pop(d.id, "Human shield", "rag")
			sfx("block")
		elseif k == "crown" then
			banner("Broken Crown", (if d.id == myId then "You get" else nameOf(d.id) .. " gets") .. " Impale back", "bad")
			voice("crown")
		elseif k == "nice" then
			sfx("bells")
			pop(d.to, "On the nice list", "gold")
		elseif k == "grudge" then
			pop(d.id, "No miracle from Krampus", "bad", true)
		elseif k == "gave" then
			sfx("pick")
			pop(d.to, "+1 ball", "good")
		elseif k == "miracle" then
			disp[d.id] = 1
			tag(d.id)
			pop(d.id, "Miracle!", "gold")
		elseif k == "payback" then
			sfx("pay")
			for _, e in d do
				pop(e.id, if T(e.cr) then "+" .. e.n .. " ball" else "Payback +" .. e.n, "rag")
			end
		elseif k == "trophy" then
			sfx("gift")
			pop(d.id, "Trophy +1", "good")
		elseif k == "heal" then
			sfx("gift")
			gain(d.by, 1)
			pop(d.by, "+1", "good")
		elseif k == "stole" then
			pop(d.by, if T(d.n) then "+" .. d.n .. " balls" else "Nothing to steal", if T(d.n) then "good" else "")
		elseif k == "blizzard" then
			sfx("wind")
			banner("Blizzard", nameOf(d.by) .. " froze the arena", "ice")
		elseif k == "bump" then
			sfx("block")
			banner("Bonk", "Nobody gets the present")
		elseif k == "drop" then
			pop(d.id, "Dropped it", "bad")
		elseif k == "item" then
			sfx("gift")
			local it = E.ITEMS[d.k]
			banner(it.name, it.rar .. " for " .. nameOf(d.id), if it.rar == "Common" then "" else "gold")
			if d.k == "cocoa" then
				gain(d.id, 1)
			end
		elseif k == "ko" then
			local L = {}
			for _, id in d.ids do
				disp[id] = 0
				tag(id)
				chip(id, nil)
				table.insert(L, nameOf(id))
			end
			sfx("ko")
			banner(if #L > 2 then "Triple knockout" elseif #L > 1 then "Double knockout" else "Knockout", table.concat(L, " and ") .. (if #L > 1 then " are" else " is") .. " buried", "bad")
		end
	end, function()
		cue("end")
		line = nil
	end
end

local function begin(msg, fresh)
	run += 1
	match, phase, choice, arm, seen, looking, anyHit = msg.match, "intro", nil, nil, nil, false, false
	film(nil)
	disp = {}
	for _, p in match.players do
		disp[p.id] = p.hp
		anyHit = anyHit or (p.taken or 0) > 0
	end
	Audio.music("battle")
	S.size()
	paint()
	Show.setup(match, myId, stage)
	S.arena(true)
	buildTags()
	roundText.Text, clock.Text = "Get ready", ""
	hud()
	if not fresh then
		return
	end
	local function has(c)
		for _, p in match.players do
			if p.char == c then
				return p
			end
		end
		return nil
	end
	-- somebody famous turned up
	if has(23) and has(24) then
		banner("Rivals", "The Hunter vs Greg", "rag", 2.6)
		sfx("bgrowl")
		task.delay(0.45, voice, "feud")
		return
	elseif has(4) and has(8) then
		banner("Old rivals", "Saint Nick vs Krampus", "gold", 2.6)
		sfx("roar")
		task.delay(1.1, voice, "rival")
		return
	end
	for _, x in { { 4, "Santa showed up", "is Saint Nick", "gold", "bells", "nickin" }, { 8, "Krampus showed up", "is Krampus", "bad", "roar", "boss" }, { 12, "The Shogun is here", "is the Wandering Shogun", "ice", "draw", "shogunin" }, { 19, "Hoofbeats", "is the Headless Horseman", "pur", "neigh", "horsein" }, { 22, "Thunder rolls", "is Mjolnir, the Storm Ram", "gold", "thunder2", "stormin" }, { 37, "Kneel", "is the Corrupt King", "bad", "bell", "kingin" } } do
		local p = has(x[1])
		if p and p.bot then
			banner(x[2], p.name .. " " .. x[3] .. ". Look out", x[4], 2.6)
			sfx(x[5])
			task.delay(if x[1] == 8 then 1.2 else 0.5, voice, x[6])
			return
		end
	end
	banner("Snowball Royale", if mine() then "Last one standing wins" else "You're in the next match", "", 2.6)
	sfx("go")
	voice("welcome")
end

-- ---- the menu: click through everybody
local lobby = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, gui)
local logo = icon(lobby, "logo", { AnchorPoint = Vector2.new(0.5, 0) })
local badge = round(make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(150, 30) }, lobby), 1)
outline(badge, WHITE, 2.5)
local badgeT = text(badge, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.84, 0.62) })
local cname = outline(text(lobby, { AnchorPoint = Vector2.new(0.5, 0) }), INK, 4)
-- the power and the passive, as two cards you can tap to read
local chips, single = {}, false
for i = 1, 2 do
	local x = G.button(lobby, { ZIndex = 2 }, G.TINT.white, 18)
	x.icon = icon(x.face, "p0", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 6, 0.5, 0), Size = UDim2.new(0, 46, 0, 46) })
	x.kind = text(x.face, { Position = UDim2.new(0, 56, 0.12, 0), Size = UDim2.new(1, -66, 0.27, 0), Font = BODY, Text = if i == 1 then "POWER" else "PASSIVE", TextColor3 = Color3.fromHex("6b7fae"), TextXAlignment = LEFT })
	x.name = text(x.face, { Position = UDim2.new(0, 56, 0.4, 0), Size = UDim2.new(1, -102, 0.44, 0), TextColor3 = INK, TextXAlignment = LEFT })
	-- a play button, because tapping it plays the clip
	local go = round(make("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(28, 28), BackgroundColor3 = Color3.fromHex("22b573"), BorderSizePixel = 0, ZIndex = 3 }, x.b), 1)
	icon(go, "right", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.54, 0.5), Size = UDim2.fromScale(0.8, 0.8), ZIndex = 4 })
	chips[i] = x
end
local tip = round(make("Frame", { AnchorPoint = Vector2.new(0.5, 1), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = INK, Visible = false, ZIndex = 6 }, lobby), 18)
outline(tip, WHITE, 3)
make("UIPadding", { PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 14), PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16) }, tip)
make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, tip)
local tipA = make("TextLabel", { LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, Font = FONT, TextSize = 21, TextColor3 = GOLD, TextXAlignment = LEFT, ZIndex = 7 }, tip)
local tipB = make("TextLabel", { LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Font = BODY, TextSize = 17, TextColor3 = WHITE, TextWrapped = true, TextXAlignment = LEFT, ZIndex = 7 }, tip)
local tipC = make("TextLabel", { LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Font = BODY, TextSize = 14, TextColor3 = Color3.fromHex("a9bbe8"), TextWrapped = true, TextXAlignment = LEFT, ZIndex = 7 }, tip)
-- everybody's picture
local cardE = round(make("Frame", { BackgroundColor3 = Color3.fromHex("8e9fcf"), BorderSizePixel = 0 }, lobby), 26)
local card = round(make("Frame", { Size = UDim2.new(1, 0, 1, -7), BorderSizePixel = 0 }, cardE), 26)
G.grad(card, "ffffff", "dfeaff")
local all = make("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 6, ScrollBarImageColor3 = Color3.fromHex("8e9fcf"), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y }, card)
make("UIPadding", { PaddingLeft = UDim.new(0, 5), PaddingTop = UDim.new(0, 6), PaddingRight = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10) }, all)
local agrid = make("UIGridLayout", { CellPadding = UDim2.fromOffset(9, 13), SortOrder = Enum.SortOrder.LayoutOrder }, all)
local play = G.button(card, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -17) }, G.TINT.red, 20)
local playT = outline(text(play.face, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.86, 0.58), Text = "Play" }), Color3.fromHex("99162a"), 2.5)
local arrows = {}
for i = 1, 2 do
	arrows[i] = G.button(lobby, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(56, 56) }, { "4d5f97", "2b3a6b", "161f42" }, 18)
	icon(arrows[i].face, if i == 1 then "left" else "right", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.72, 0.72) })
end
local ORDER = { 0, 1, 2, 3, 7, 9, 11, 25, 26, 5, 6, 13, 23, 24, 12, 19, 4, 22, 37, 8 }
local cells, waitingFor = {}, 0
local pressed = false
local function locked(c)
	return LOCK[c] ~= nil and not owner
end
-- a small picture of each character: the real model, seen from the front
local function portrait(c, parent)
	local name = Cast.names[c]
	local v = make("ViewportFrame", { Position = UDim2.fromOffset(0, 2), Size = UDim2.new(1, 0, 1, -17), BackgroundTransparency = 1, Ambient = Color3.fromRGB(200, 200, 215), LightColor = Color3.fromRGB(255, 244, 230), LightDirection = Vector3.new(-0.5, -1, -0.9), ZIndex = 2 }, parent)
	local k = make("Camera", { FieldOfView = 26 }, v)
	v.CurrentCamera = k
	local y = Cast.cast[name].head.Y
	k.CFrame = CFrame.lookAt(Vector3.new(0.75, y + 0.2, 3.7), Vector3.new(0, y + 0.02, 0))
	for _, x in Cast.cast[name].pieces do
		if x[2] == "head" or x[2] == "eyes" or x[2] == "body" or x[2] == "pum" then
			local m, p = Models[x[1]], RS.Meshes[x[1]]:Clone()
			p.Size, p.CFrame = m.size, CFrame.new(m.at) * CFrame.Angles(0, math.pi, 0)
			if m.glow then
				p.TextureID, p.Color, p.Material = "", Color3.fromHex(m.glow), Enum.Material.Neon
			end
			p.Parent = v
		end
	end
end
local stripAt = function(...) end
local function layLobby()
	S.size()
	local W, H, wide = S.W, S.H, S.W > S.H * 1.1
	local short = H < 480
	local pw = if wide then math.clamp(W * 0.44, 320, 640) else W - 20
	local ph = if wide then H - 74 else H * 0.4
	local cw = if wide then W - pw - 14 else W
	cardE.AnchorPoint = Vector2.new(1, 1)
	stripAt(W - 10 - pw, H - 10 - ph - 54, pw, if short then 46 else 62, wide)
	cardE.Position, cardE.Size = UDim2.new(1, -10, 1, -10), UDim2.fromOffset(pw, ph)
	local btn = if short then 46 else 62
	all.Position, all.Size = UDim2.fromOffset(12, 10), UDim2.new(1, -20, 1, -(btn + 40))
	play.b.Size = UDim2.new(1, -40, 0, btn)
	local cols = math.max(4, math.floor(pw / (if short then 88 else 108)))
	agrid.CellSize = UDim2.new(1 / cols, -10, 0, if short then 78 else 104)
	local lw = math.min(cw * 0.62, if short then 190 else 330, H * 0.4)
	logo.Position, logo.Size = UDim2.fromOffset(cw / 2, if short then 2 else 8), UDim2.fromOffset(lw, lw * 0.476)
	-- under the character: rarity, name, power and passive
	local bottom = if wide then H - 12 else H - ph - 66
	local ch = if short then 50 else 60
	local pair = math.min(cw - (if wide then 124 else 24), 500)
	for i, x in chips do
		x.b.Size = UDim2.fromOffset(if single then math.min(pair, 260) else pair / 2 - 5, ch)
		x.b.AnchorPoint = Vector2.new(0.5, 1)
		x.b.Position = UDim2.fromOffset(cw / 2 + (if single then 0 elseif i == 1 then -pair / 4 - 2 else pair / 4 + 2), bottom - 6)
	end
	local nh = if short then 34 else 46
	cname.Position, cname.Size = UDim2.fromOffset(cw / 2, bottom - ch - nh - 14), UDim2.fromOffset(cw * 0.8, nh)
	badge.Position = UDim2.fromOffset(cw / 2, bottom - ch - nh - 14 - 32)
	tip.Position, tip.Size = UDim2.fromOffset(cw / 2, bottom - ch - 18), UDim2.fromOffset(math.min(cw - 24, 440), 0)
	-- the hero stands in the middle of whatever is left, as big as fits
	local t0 = logo.Position.Y.Offset + lw * 0.476 - (if short then 4 else 0)
	local b0 = bottom - ch - nh - 48
	local h = math.max(90, b0 - t0)
	local big = ({ [8] = 2.95, [12] = 2.95, [4] = 2.95, [19] = 2.95, [22] = 2.95, [24] = 2.95, [23] = 2.75, [26] = 2.95, [37] = 3.35, [11] = 2.8, [9] = 2.9 })[myChar] or 2.62
	local d = big * H / (2 * math.tan(math.rad(S.fov) / 2) * h)
	local dx = if wide then (W / 2 - cw / 2) / H * 2 * math.tan(math.rad(S.fov) / 2) * d else 0
	S.cut(Vector3.new(dx, 1.9, d), Vector3.new(dx, 1.2, 0), 0, false, H / 2 - (t0 + b0) / 2)
	for i, a in arrows do
		a.b.Position = UDim2.fromOffset(if i == 1 then math.max(40, cw / 2 - 210) else math.min(cw - 40, cw / 2 + 210), (t0 + b0) / 2)
	end
end
local demo = { on = false, n = 0 }
local tipFor
local function showTip(i)
	if tipFor == i or i == nil then
		tipFor, tip.Visible = nil, false
		return
	end
	tipFor = i
	local q, du = if i == 1 then E.POWERS[myChar + 1] else E.PASSIVE[myChar + 1], E.DUEL[myChar + 1]
	tipA.Text, tipB.Text = q.n, q.d .. "."
	tipC.Visible = i == 1 and (du ~= nil or locked(myChar))
	tipC.Text = if locked(myChar) then LOCK[myChar] .. "." elseif du then "In 1v1: " .. du.note .. "." else ""
	tip.Visible = true
end
for i, x in chips do
	x.b.Activated:Connect(function()
		sfx("tap")
		demo.start(i)
	end)
end
-- ---- tap a power and see it happen: a short show on the snow with one line of words. The pictures switch between the cases
do
	local CLIPS = require(RS.Shared.Clips)
	local box = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 4 }, gui)
	local panelE = round(make("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), BackgroundColor3 = Color3.fromHex("8e9fcf"), BorderSizePixel = 0, ZIndex = 4 }, box), 24)
	local panel = round(make("Frame", { Size = UDim2.new(1, 0, 1, -6), BorderSizePixel = 0, ZIndex = 4 }, panelE), 24)
	G.grad(panel, "ffffff", "dfeaff")
	local pic = icon(panel, "p0", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(62, 62), ZIndex = 5 })
	local name = text(panel, { Position = UDim2.new(0, 84, 0.13, 0), TextColor3 = Color3.fromHex("6b7fae"), TextXAlignment = LEFT, ZIndex = 5 })
	local words = make("TextLabel", { Position = UDim2.new(0, 84, 0.36, 0), BackgroundTransparency = 1, Font = FONT, TextColor3 = INK, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Center, TextWrapped = true, TextScaled = true, ZIndex = 5 }, panel)
	make("UITextSizeConstraint", { MaxTextSize = 25, MinTextSize = 12 }, words)
	local row = make("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, -2), BackgroundTransparency = 1, ZIndex = 5 }, panel)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, row)
	local close = G.button(box, { AnchorPoint = Vector2.new(0, 0), Size = UDim2.fromOffset(52, 44), ZIndex = 6 }, G.TINT.red, 15)
	outline(text(close.face, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.7, 0.62), Text = "X", ZIndex = 7 }), Color3.fromHex("99162a"), 2)
	local info = G.button(box, { AnchorPoint = Vector2.new(0, 0), Size = UDim2.fromOffset(44, 44), ZIndex = 6 }, G.TINT.load, 22)
	text(info.face, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.7, 0.62), Text = "i", ZIndex = 7 })
	local cases, bs, at = {}, {}, 1
	local function lay()
		S.size()
		local W, h = math.min(S.W - 20, 680), if S.H < 480 then 88 else 100
		local n = #cases
		panelE.Size = UDim2.fromOffset(W, h)
		row.Size = UDim2.new(0, if n > 1 then n * 64 else 0, 1, -16)
		local w = W - 84 - 20 - (if n > 1 then n * 64 else 0)
		name.Size, words.Size = UDim2.new(0, w, 0.2, 0), UDim2.new(0, w, 0.52, 0)
		close.b.Position, info.b.Position = UDim2.fromOffset(14, 66), UDim2.fromOffset(74, 66)
		S.top, S.bottom = 70, h + 22
		if S.cineK == 0 then
			S.fit()
		end
		if tip.Parent == box then
			tip.Position, tip.Size = UDim2.new(0.5, 0, 1, -(h + 20)), UDim2.fromOffset(math.min(S.W - 24, 520), 0)
		end
	end
	demo.lay = lay
	local function show(i)
		local k = cases[i]
		at = i
		words.Text = k.t
		name.Text = if k.pas then E.PASSIVE[myChar + 1].n else E.POWERS[myChar + 1].n .. "  -  from round " .. (E.RULES.power - (if myChar == 8 then 1 else 0))
		G.setIcon(pic, if k.pas then E.PASSIVE[myChar + 1].k else "p" .. myChar)
		for j, b in bs do
			b.line.Thickness = if j == i then 4 else 0
			b.lift(if j == i then 3 else 0)
		end
	end
	-- what goes to a screen in a real match is a copy too
	local function copy(o)
		if type(o) ~= "table" then
			return if type(o) == "function" then nil else o
		end
		local c = {}
		for k, v in o do
			c[k] = copy(v)
		end
		return c
	end
	local function play(k, me)
		local a, b = if myChar == 0 then 2 else 0, if myChar == 1 then 2 else 1
		local m = E.newMatch({ { id = "d1", name = WHO[a][1], char = a, bot = true }, { id = "d2", name = WHO[myChar][1], char = myChar, bot = true }, { id = "d3", name = WHO[b][1], char = b, bot = true } }, false, false)
		m.round = 3
		for i, p in m.players do
			p.hp = if k.hp then k.hp[i] else p.hp
			p.ammo = if k.ammo then k.ammo[i] else p.ammo
		end
		if k.used then
			m.players[2].pow = 0
		end
		film(nil)
		panelE.Visible = true
		match, disp = copy(m), {}
		for _, p in match.players do
			disp[p.id] = p.hp
		end
		Show.setup(match, "d1", stage)
		lay()
		S.arena(true)
		buildTags()
		for _, p in match.players do
			tag(p.id)
		end
		tags.d2.line.Thickness = 3
		hud()
		S.wait(0.9)
		for n, set in k.r do
			local acts = {}
			for i, p in m.players do
				acts[p.id] = if T(p.frozen) then { t = "frozen" } else { t = set[i][1], to = if set[i][2] then m.players[set[i][2]].id else nil }
			end
			local res = copy(E.resolve(m, acts, function()
				return k.rnd or 0.9
			end))
			local fin = copy(m)
			for id, a0 in res.acts do
				local x = if a0.was then a0.was else a0
				-- reloading isn't the point, so only the other moves get a picture
				if x.t ~= "load" and x.t ~= "rest" and x.t ~= "frozen" or k.i == "load" and id == "d3" then
					chip(id, actIcon(find(id), x), x.t)
				end
			end
			local on, finish = react(res, fin)
			Show.play(res, fin, function(what, d)
				-- the big scenes run at double speed here, so the full one stays special
				if what == "film" then
					S.rate = 2
					panelE.Visible = false
				elseif what == "filmoff" then
					S.rate = 1
					panelE.Visible = true
				elseif what == "cut" then
					-- the panel already says which power this is
					for _, e in d do
						on("cue", { e })
					end
					return
				end
				on(what, d)
			end)
			S.rate = 1
			finish()
			match = fin
			for _, p in match.players do
				disp[p.id] = p.hp
				tag(p.id)
				chip(p.id, nil)
				local a1 = Show.by(p.id)
				if a1 then
					a1:setAmmo(p.ammo)
					a1.rage = p.char == 24 and T(E.raging(match, p))
				end
			end
			tags.d2.line.Thickness = 3
			Show.kneeling(match.players)
			m.round += 1
			S.wait(if n < #k.r then 0.5 else 1.1)
		end
	end
	function demo.start(which)
		cases = CLIPS[myChar]
		if not cases then
			return
		end
		demo.on, phase = true, "demo"
		demo.n += 1
		local me = demo.n
		lobby.Visible, box.Visible = false, true
		tip.Visible, tip.Parent = false, box
		for _, b in bs do
			b.b:Destroy()
		end
		bs = {}
		local first = 1
		for i, k in cases do
			if which == 2 and k.pas and first == 1 then
				first = i
			end
			if #cases > 1 then
				local b = G.button(row, { LayoutOrder = i, Size = UDim2.fromOffset(56, 56), ZIndex = 5 }, if k.pas then G.TINT.power else G.TINT.white, 16)
				b.line.Color = Color3.fromHex("f39a12")
				icon(b.face, k.i, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.84, 0.84), ZIndex = 6 })
				local good = k.m == "ok"
				local w = round(text(b.face, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -6, 1, -6), Size = UDim2.fromOffset(if good or k.m == "no" then 22 else 28, 22), BackgroundTransparency = 0, BackgroundColor3 = Color3.fromHex(if good then "22b573" elseif k.m:sub(1, 1) == "+" then "22b573" elseif k.m == "x2" or k.m == "?" then "4a68a8" else "e5344b"), Text = if good then "" elseif k.m == "no" then "X" else k.m, ZIndex = 7 }), 11)
				make("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2), PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 3) }, w)
				if good then
					icon(w, "check", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.95, 0.95), ZIndex = 8 })
				end
				b.b.Activated:Connect(function()
					sfx("tap")
					demo.go(i)
				end)
				bs[i] = b
			end
		end
		demo.go(first)
	end
	-- plays one case, then the next, round and round
	function demo.go(i)
		demo.n += 1
		local me = demo.n
		show(i)
		S.go(function()
			while demo.on and me == demo.n do
				local ok, err = pcall(play, cases[at], me)
				if not ok and me == demo.n then
					warn("The clip stopped: " .. tostring(err))
					S.wait(1)
				end
				if me ~= demo.n then
					return
				end
				show(at % #cases + 1)
			end
		end)
	end
	-- puts the screen back without touching the menu, for when a match starts in the middle of a clip
	function demo.stop()
		if not demo.on then
			return
		end
		demo.on = false
		demo.n += 1
		box.Visible = false
		tip.Visible, tip.Parent = false, lobby
		tipFor = nil
		banId += 1
		ban.Visible = false
		cutBox:ClearAllChildren()
		dark.BackgroundTransparency = 1
		film(nil)
		for _, g in tags do
			g.g:Destroy()
			g.ag:Destroy()
			g.f:Destroy()
		end
		tags = {}
		match, phase = nil, "lobby"
	end
	function demo.has(i)
		return cases[i] ~= nil
	end
	function demo.flip()
		sfx("tap")
		showTip(if cases[at].pas then 2 else 1)
		lay()
	end
	info.b.Activated:Connect(demo.flip)
	close.b.Activated:Connect(function()
		sfx("tap")
		demo.close()
	end)
end
-- level, wins, goals and snowball colours
local Menu = require(RS.Shared.Menu).build(gui, lobby, card, all, { sfx = sfx, ui = ui, back = S.ez.back, send = function(m)
	remote:FireServer(m)
end })
stripAt = Menu.lay
local function pick(c, quiet)
	myChar = c
	local w, p, who = E.POWERS[c + 1], E.PASSIVE[c + 1], WHO[c]
	local r = G.RAR[who[3]]
	cname.Text, badgeT.Text = who[1], who[3]
	cname.TextColor3 = Color3.fromHex(if who[3] == "Common" then "ffffff" else r.a)
	badgeT.TextColor3 = Color3.fromHex(r.text)
	G.grad(badge, r.a, r.b)
	G.setIcon(chips[1].icon, "p" .. c)
	chips[1].name.Text = w.n
	single = p == nil
	chips[2].b.Visible = p ~= nil
	if p then
		G.setIcon(chips[2].icon, p.k)
		chips[2].name.Text = p.n
	end
	showTip(nil)
	for k, x in cells do
		x.line.Thickness = if k == c then 5 else 0
		x.lift(if k == c then 4 else 0)
	end
	play.tint(if locked(c) then G.TINT.off else G.TINT.red)
	playT.Text = if locked(c) then "Locked" elseif pressed then "Waiting for the others" else "Play"
	Show.hero(c, stage, r.glow)
	layLobby()
	if not quiet then
		sfx("tap")
		if who[3] == "Legendary" or who[3] == "Epic" then
			sfx("gift", 1, 0.5)
		end
	end
	if not locked(c) then
		remote:FireServer({ k = "char", char = c })
	end
end
for i, c in ORDER do
	local r = G.RAR[WHO[c][3]]
	local x = G.button(all, { LayoutOrder = i }, { r.a, r.b, r.edge }, 18)
	x.line.Color = GOLD
	x.lock = icon(x.face, "stand", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -3, 0, 3), Size = UDim2.fromOffset(20, 20), ZIndex = 4, Visible = false })
	x.lock.Image = ""
	text(x.lock, { Size = UDim2.fromScale(1, 1), Text = "🔒", ZIndex = 5 })
	G.fx(x.face, "glow", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.45), Size = UDim2.fromScale(1.1, 1.1), ImageTransparency = 0.45 })
	outline(text(x.face, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -3), Size = UDim2.new(0.94, 0, 0, 18), Text = WHO[c][1], ZIndex = 3 }), INK, 2)
	cells[c] = x
	x.b.Activated:Connect(function()
		pick(c)
	end)
end
task.spawn(function()
	-- one at a time, so opening the menu never stutters
	for _, c in ORDER do
		portrait(c, cells[c].face)
		task.wait(0.06)
	end
end)
for i, a in arrows do
	a.b.Activated:Connect(function()
		local k = table.find(ORDER, myChar)
		pick(ORDER[(k - 1 + (if i == 1 then -1 else 1)) % #ORDER + 1])
	end)
end
local function go()
	if locked(myChar) or pressed then
		return sfx("no")
	end
	pressed = true
	sfx("go")
	playT.Text = "Waiting for the others"
	remote:FireServer({ k = "play" })
end
play.b.Activated:Connect(go)
demoKey = function(k)
	if k == "Escape" or k == "Backspace" or k == "Return" or k == "Space" or k == "ButtonA" or k == "ButtonB" then
		sfx("tap")
		demo.close()
	elseif k == "E" or k == "ButtonY" then
		demo.flip()
	elseif k == "Left" or k == "Right" or k == "A" or k == "D" or k == "ButtonL1" or k == "ButtonR1" then
		myChar = ORDER[(table.find(ORDER, myChar) - 1 + (if k == "Left" or k == "A" or k == "ButtonL1" then -1 else 1)) % #ORDER + 1]
		demo.start(1)
	elseif DIGIT[k] and demo.has(DIGIT[k]) then
		demo.go(DIGIT[k])
	end
end
menuKey = function(k)
	local step = ({ Left = -1, A = -1, DPadLeft = -1, ButtonL1 = -1, Right = 1, D = 1, DPadRight = 1, ButtonR1 = 1 })[k]
	if step then
		pick(ORDER[(table.find(ORDER, myChar) - 1 + step) % #ORDER + 1])
	elseif k == "Return" or k == "Space" or k == "ButtonA" then
		go()
	elseif k == "One" or k == "Two" then
		sfx("tap")
		Menu.show(if Menu.page then nil elseif k == "One" then "goals" else "balls")
	elseif k == "E" or k == "ButtonY" then
		sfx("tap")
		demo.start(1)
	end
end
local relay = function() end
cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
	if phase == "lobby" then
		layLobby()
	elseif phase == "over" then
		relay()
	elseif phase == "demo" then
		demo.lay()
	elseif match then
		local was = S.wide
		S.size()
		-- turned on its side, or the window only just got its size: seat everybody for the new shape
		if S.wide ~= was and phase == "pick" then
			Show.setup(match, myId, stage)
			buildTags()
			for _, p in match.players do
				tag(p.id)
			end
			hud()
		end
		paint()
		if S.cineK == 0 then
			S.fit()
		end
	end
end)
function demo.close()
	demo.stop()
	lobby.Visible = true
	hud()
	pick(myChar, true)
	S.view.p, S.view.l, S.view.off = S.goal.p, S.goal.l, S.goal.off
end
local function openLobby()
	demo.stop()
	run += 1
	phase, match, choice, pressed, ends = "lobby", nil, nil, false, 0
	film(nil)
	Menu.hide()
	Menu.show(nil)
	for _, g in tags do
		g.g:Destroy()
		g.ag:Destroy()
		g.f:Destroy()
	end
	tags = {}
	Audio.music("menu")
	lobby.Visible = true
	quietUI()
	hud()
	S.size()
	for c, x in cells do
		x.lock.Visible = locked(c)
	end
	pick(myChar, true)
	S.view.p, S.view.l, S.view.off = S.goal.p, S.goal.l, S.goal.off
end

-- ---- messages from the server
-- out of the match with only bots left: jump to the end
local skipB = G.button(gui, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -18), Size = UDim2.fromOffset(190, 50), Visible = false }, G.TINT.power, 18)
local skipT = outline(text(skipB.face, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.84, 0.54), Text = "Skip to the end" }), Color3.fromHex("8a4b00"), 2)
local function skipNow()
	if skipB.b.Visible then
		sfx("tap")
		skipT.Text = "Skipping"
		remote:FireServer({ k = "skip" })
	end
end
skipB.b.Activated:Connect(skipNow)
-- the winner, up close, next to the results
local champ
local function layOver()
	S.size()
	local W, H, wide = S.W, S.H, S.W > S.H * 1.1
	local cx, t0, b0 = Menu.layResults(W, H, wide)
	if not champ then
		return
	end
	local tan = math.tan(math.rad(S.fov) / 2)
	local d = 3.1 * champ.s * H / (2 * tan * math.max(90, b0 - t0))
	local at, dir = champ.home, Vector3.new(math.sin(champ.yaw), 0, math.cos(champ.yaw))
	local right = Vector3.new(dir.Z, 0, -dir.X)
	local side = right * ((W / 2 - cx) / H * 2 * tan * d)
	S.cut(at + dir * d + side + Vector3.new(0, 1.9 * champ.s, 0), at + side + Vector3.new(0, 1.25 * champ.s, 0), 0, false, H / 2 - (t0 + b0) / 2)
end
relay, overKey, endKey = layOver, Menu.choose, skipNow
local known = false
local function onMessage(msg)
	if msg.owner ~= nil then
		owner = msg.owner
	end
	if msg.me then
		Menu.set(msg.me)
		newbie = msg.me.games == 0
		if msg.me.char and not known and not locked(msg.me.char) and Cast.names[msg.me.char] then
			myChar = msg.me.char
		end
		known = true
	end
	if msg.k == "lobby" or msg.k == "sync" and not msg.match then
		openLobby()
		-- somebody pressed Play again: the countdown is already running
		if msg.set and next(msg.set) then
			ends, waitingFor = os.clock() + msg.left, msg.n
			if msg.set[myId] then
				pressed = true
				playT.Text = "Waiting for the others"
			end
		end
	elseif msg.k == "count" then
		ends = os.clock() + msg.left
		waitingFor = msg.n
	elseif msg.k == "start" or msg.k == "sync" then
		Menu.hide()
		lobby.Visible = false
		quietUI()
		demo.stop()
		begin(msg, msg.k == "start")
	elseif not match or demo.on then
		return
	elseif msg.k == "pick" then
		match, phase, choice, arm, seen, looking = msg.match, "pick", nil, nil, nil, false
		ends = os.clock() + msg.left
		roundText.Text = "Round " .. match.round
		local real = false
		for _, p in match.players do
			real = real or not p.bot and T(p.alive)
		end
		if not skipB.b.Visible then
			skipT.Text = "Skip to the end"
		end
		skipB.b.Visible = not real and mine() ~= nil
		film(nil)
		for _, p in match.players do
			disp[p.id] = p.hp
			tag(p.id)
			chip(p.id, nil)
			local a = Show.by(p.id)
			if a then
				a:setAmmo(p.ammo)
				a.rage = p.char == 24 and T(E.raging(match, p))
			end
			if tags[p.id] then
				tags[p.id].ok.Visible = false
			end
		end
		Show.kneeling(match.players)
		local has = {}
		for _, e in msg.ev do
			has[e.e] = true
		end
		sfx("round")
		if has.storm then
			Show.storm(true)
			banner("Sudden death", "The forts are melting", "bad")
			sfx("wind")
			voice("storm")
		elseif has.gift then
			banner("Present drop", "Grab it, if you dare", "gold")
			sfx("drop")
			voice("gift")
		elseif match.round == 1 then
			voice("r1", 2)
		end
		if has.gift then
			Show.dropGift()
		end
		hud()
		paint()
		S.fit()
	elseif msg.k == "ready" then
		for _, id in msg.ids do
			if tags[id] and (phase == "pick" or phase == "peek") then
				if id ~= myId and not tags[id].ok.Visible then
					sfx("ready")
				end
				tags[id].ok.Visible = true
			end
		end
	elseif msg.k == "peek" then
		phase, looking = "peek", table.find(msg.ids, myId) ~= nil
		ends = os.clock() + msg.left
		choice, arm = if looking then nil else choice, nil
		local L = {}
		for _, id in msg.ids do
			table.insert(L, { by = id, c = find(id).char })
			Show.gaze(id, function(k, d)
				if k == "sfx" then
					sfx(d)
				end
			end)
		end
		cutIn(L)
		voice("p11")
		dark.BackgroundTransparency = 0.72
		if msg.picks then
			for id, a in msg.picks do
				local p = find(id)
				if p and id ~= myId then
					local at = if a.to == myId then " at you" elseif T(a.to) then " at " .. nameOf(a.to) else ""
					chip(id, actIcon(p, a), a.t, if at ~= "" then at:sub(2) else nil)
				end
			end
		end
		hud()
		paint()
	elseif msg.k == "show" then
		phase = "show"
		clock.Text = ""
		dark.BackgroundTransparency = 1
		local r, res, fin = run, msg.res, msg.match
		for id, a0 in res.acts do
			local a, p = if a0.was then a0.was else a0, find(id)
			if p and tags[id] then
				tags[id].ok.Visible = false
				chip(id, nil)
				chip(id, actIcon(p, a), a.t)
			end
		end
		hud()
		paint()
		S.go(function()
			Audio.done()
			local on, finish = react(res, fin)
			local ok, err = pcall(Show.play, res, fin, on)
			if not ok then
				warn("The show stopped: " .. tostring(err))
				-- put everything right, so the match goes on
				film(nil)
				Show.setup(fin, myId, stage)
				S.arena(true)
				buildTags()
				hud()
			end
			finish()
			if r ~= run then
				return
			end
			for _, n in res.dmg do
				anyHit = anyHit or n > 0
			end
			match = fin
			for _, p in match.players do
				disp[p.id] = p.hp
				tag(p.id)
				chip(p.id, nil)
			end
			remote:FireServer({ k = "done", r = match.round })
		end)
	elseif msg.k == "over" then
		phase, match = "over", msg.match
		skipB.b.Visible = false
		if msg.rushed then
			-- the end was skipped: put everybody where they finished
			Show.setup(match, myId, stage)
			S.arena(true)
			buildTags()
		end
		hud()
		local names, star = {}, nil
		for _, w in match.winners do
			table.insert(names, nameOf(w))
			local a = Show.by(w)
			if a and not a.dead then
				star = if w == myId then a else star or a
				a.party = true
				S.go(function()
					for _ = 1, 24 do
						if phase ~= "over" then
							return
						end
						S.burst(a:head() + Vector3.new(0, 0.6, 0), 16, 4, 0.13, { "ffd24a", "ff6b78", "7fd0ff", "8dffbb" })
						S.wait(0.6)
					end
				end)
			end
		end
		local won = table.find(match.winners, myId) ~= nil
		champ = star
		Show.giftOff()
		layOver()
		Menu.results(if T(match.tie) then "It's a tie" elseif won then "Victory" else "Match over", table.concat(names, " and ") .. (if #names > 1 then " win" else " wins"), if won or T(match.tie) then "ffd24a" else "ffffff", msg.gain, msg.me)
		sfx(if won or not mine() then "win" else "lose")
		voice(if T(match.tie) then "draw" elseif won then "win" elseif mine() then "lose" else "winner", 2)
	end
end
remote.OnClientEvent:Connect(onMessage)

-- music on or off
local note = round(make("TextButton", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 10, 1, -10), Size = UDim2.fromOffset(42, 42), BackgroundColor3 = INK, BackgroundTransparency = 0.1, Font = FONT, Text = "♪", TextColor3 = WHITE, TextSize = 26, ZIndex = 6 }, gui), 21)
note.Activated:Connect(function()
	note.TextTransparency = if Audio.toggle() then 0 else 0.6
	sfx("tap")
end)
local ticked = 0
task.spawn(function()
	while true do
		task.wait(0.1)
		local low = phase == "lobby" and S.W > S.H * 1.1
		note.AnchorPoint, note.Position = Vector2.new(if low then 0 else 1, if low then 1 else 0), if low then UDim2.new(0, 10, 1, -10) else UDim2.new(1, -10, 0, 10)
		local left = math.max(0, math.ceil(ends - os.clock()))
		if phase == "pick" or phase == "peek" then
			local p = mine()
			if left ~= ticked and left <= 5 and left > 0 and p and T(p.alive) and not choice then
				sfx("tick")
			end
			ticked = left
			clock.Text = tostring(left)
			clock.TextColor3 = if left <= 5 then RED else INK
		elseif phase == "lobby" and ends > 0 and waitingFor > 1 and not locked(myChar) then
			playT.Text = if pressed then "Starting in " .. left else "Play (" .. left .. ")"
		end
	end
end)
openLobby()
remote:FireServer({ k = "hello" })
