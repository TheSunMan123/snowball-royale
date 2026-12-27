-- the parts of the menu about you: level, wins, today's goals, snowball colours, and the results after a match
local SG = game:GetService("SocialService")
local me = game:GetService("Players").LocalPlayer
local G = require(script.Parent.UI)
local Goals = require(script.Parent.Goals)
local make, round, outline, text, icon = G.make, G.round, G.outline, G.text, G.icon
local INK, WHITE, BODY, hex = G.INK, G.WHITE, G.BODY, Color3.fromHex
local LEFT = Enum.TextXAlignment.Left
local GOLD, GREEN, SOFT = hex("ffc62e"), hex("22b573"), hex("6b7fae")
local M = { page = nil }

-- a gold star with your level in it
local function star(parent, size, props)
	local s = G.fx(parent, "star", { Size = UDim2.fromOffset(size, size), ImageColor3 = GOLD })
	for k, v in props do
		s[k] = v
	end
	local t = outline(text(s, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromScale(0.5, 0.4), Text = "1", ZIndex = s.ZIndex + 1 }), hex("8a4b00"), 2.5)
	return s, t
end
local function bar(parent, props)
	local b = round(make("Frame", { BackgroundColor3 = hex("33406e"), BorderSizePixel = 0 }, parent), 1)
	for k, v in props do
		b[k] = v
	end
	local f = round(make("Frame", { Size = UDim2.fromScale(0, 1), BorderSizePixel = 0 }, b), 1)
	G.grad(f, "ffe27a", "ffae1f")
	return b, f
end
-- a little snowball in its colour
local function ball(parent, B, props)
	local o = round(make("Frame", { BorderSizePixel = 0, BackgroundColor3 = WHITE }, parent), 1)
	for k, v in props do
		o[k] = v
	end
	local g = make("UIGradient", { Rotation = 60 }, o)
	if B.spin then
		g.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, hex("ff5b6c")), ColorSequenceKeypoint.new(0.25, hex("ffd34d")), ColorSequenceKeypoint.new(0.5, hex("5fe08a")), ColorSequenceKeypoint.new(0.75, hex("4f9dff")), ColorSequenceKeypoint.new(1, hex("b46bff")) })
	else
		g.Color = ColorSequence.new(hex(B.c):Lerp(WHITE, 0.35), hex(if B.glow then B.t else B.c):Lerp(INK, if B.glow then 0 else 0.22))
	end
	make("UIStroke", { Color = INK, Thickness = 2, Transparency = 0.25 }, o)
	round(make("Frame", { Position = UDim2.fromScale(0.2, 0.14), Size = UDim2.fromScale(0.3, 0.2), BackgroundColor3 = WHITE, BackgroundTransparency = 0.25, BorderSizePixel = 0, Rotation = -25, ZIndex = o.ZIndex + 1 }, o), 1)
	return o
end

function M.build(gui, lobby, card, all, ctx)
	local sfx, ui, send = ctx.sfx, ctx.ui, ctx.send
	local you
	-- ---- the strip over the cards
	local row = make("Frame", { BackgroundTransparency = 1 }, lobby)
	local lv = round(make("Frame", { Position = UDim2.fromOffset(20, 4), BackgroundColor3 = INK, BackgroundTransparency = 0.08 }, row), 1)
	local badge, badgeN = star(row, 54, { Position = UDim2.fromOffset(-6, -5), ZIndex = 3 })
	local xpT = text(lv, { Position = UDim2.new(0, 30, 0.1, 0), Size = UDim2.new(1, -44, 0.42, 0), TextXAlignment = LEFT, Text = "Level 1" })
	local _, xpF = bar(lv, { Position = UDim2.new(0, 30, 0.62, 0), Size = UDim2.new(1, -46, 0, 8) })
	local won = round(make("Frame", { AnchorPoint = Vector2.new(1, 0), BackgroundColor3 = INK, BackgroundTransparency = 0.08 }, row), 1)
	icon(won, "crown", { Position = UDim2.new(0, 6, 0.1, 0), Size = UDim2.new(0, 30, 0.8, 0) })
	local wonT = text(won, { Position = UDim2.new(0, 38, 0.24, 0), Size = UDim2.new(1, -50, 0.52, 0), Text = "0", TextXAlignment = LEFT })
	local tabs = {}
	for i, k in { "goals", "balls" } do
		local x = G.button(row, { AnchorPoint = Vector2.new(1, 0), Size = UDim2.fromOffset(52, 42) }, G.TINT.white, 15)
		x.line.Color = GOLD
		if i == 1 then
			icon(x.face, "grab", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.8, 0.8) })
			x.dot = round(text(x.face, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -4, 0, 4), Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 0, BackgroundColor3 = hex("e5344b"), Text = "3", ZIndex = 4 }), 1)
			make("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2) }, x.dot)
		end
		tabs[k] = x
	end
	local mineBall
	-- ---- today's goals
	local goals = make("Frame", { BackgroundTransparency = 1, Visible = false }, card)
	text(goals, { Position = UDim2.new(0, 8, 0, 0), Size = UDim2.new(0.7, 0, 0.12, 0), Text = "Today's goals", TextColor3 = INK, TextXAlignment = LEFT })
	local rows = {}
	for i = 1, 3 do
		local f = round(make("Frame", { Position = UDim2.new(0, 2, 0.15 + (i - 1) * 0.285, 0), Size = UDim2.new(1, -4, 0.255, 0), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, goals), 16)
		make("UIStroke", { Color = hex("b9c7ea"), Thickness = 2 }, f)
		local c = round(make("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0), Size = UDim2.fromScale(0.76, 0.76), SizeConstraint = Enum.SizeConstraint.RelativeYY, BorderSizePixel = 0 }, f), 1)
		local ic = icon(c, "throw", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.8, 0.8) })
		local d = text(f, { Position = UDim2.new(0, 74, 0.14, 0), Size = UDim2.new(1, -150, 0.36, 0), TextColor3 = INK, TextXAlignment = LEFT })
		local _, b = bar(f, { Position = UDim2.new(0, 74, 0.6, 0), Size = UDim2.new(1, -150, 0.2, 0), BackgroundColor3 = hex("d5def5") })
		local n = text(f, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.new(0, 56, 0.42, 0), TextColor3 = SOFT })
		local ok = icon(f, "check", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -18, 0.5, 0), Size = UDim2.fromScale(0.62, 0.62), SizeConstraint = Enum.SizeConstraint.RelativeYY, ImageColor3 = GREEN, Visible = false })
		rows[i] = { c = c, ic = ic, d = d, b = b, n = n, ok = ok }
	end
	-- ---- snowball colours
	local shelf = make("Frame", { BackgroundTransparency = 1, Visible = false }, card)
	text(shelf, { Position = UDim2.new(0, 8, 0, 0), Size = UDim2.new(0.7, 0, 0.12, 0), Text = "Your snowball", TextColor3 = INK, TextXAlignment = LEFT })
	local grid = make("Frame", { Position = UDim2.fromScale(0, 0.15), Size = UDim2.fromScale(1, 0.85), BackgroundTransparency = 1 }, shelf)
	make("UIGridLayout", { CellSize = UDim2.new(0.25, -9, 0.5, -10), CellPadding = UDim2.fromOffset(12, 14), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center }, grid)
	local cells = {}
	for i, B in Goals.BALLS do
		local x = G.button(grid, { LayoutOrder = i }, G.TINT.white, 16)
		x.line.Color = GOLD
		x.pic = ball(x.face, B, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.38), Size = UDim2.fromScale(0.52, 0.52), SizeConstraint = Enum.SizeConstraint.RelativeYY, ZIndex = 2 })
		x.name = text(x.face, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 0.95), Size = UDim2.fromScale(0.9, 0.2), TextColor3 = INK, ZIndex = 3 })
		x.b.Activated:Connect(function()
			if not you or Goals.level(you.xp) < B.at then
				return sfx("no")
			end
			sfx("pick")
			you.ball = i
			M.set(you)
			send({ k = "ball", n = i })
		end)
		cells[i] = x
	end
	function M.show(k)
		M.page = k
		all.Visible, goals.Visible, shelf.Visible = k == nil, k == "goals", k == "balls"
		for n, x in tabs do
			x.line.Thickness = if n == k then 4 else 0
		end
	end
	for k, x in tabs do
		x.b.Activated:Connect(function()
			sfx("tap")
			M.show(if M.page == k then nil else k)
		end)
	end
	local function levelTo(xp)
		local n, a, b = Goals.level(xp)
		return n, a / b
	end
	function M.set(d)
		you = d
		local n, k = levelTo(d.xp)
		badgeN.Text, xpT.Text, wonT.Text = tostring(n), "Level " .. n, tostring(d.wins)
		xpF.Size = UDim2.fromScale(math.max(0.06, k), 1)
		local left = 0
		for i, q in d.quests do
			local Q, r = Goals.QUESTS[q.k], rows[i]
			local ok = q.n >= Q.n
			left += if ok then 0 else 1
			local t = G.TINT[Q.i] or G.TINT[if q.k == "win" or q.k == "power" then "power" else "load"]
			G.grad(r.c, t[1], t[2])
			G.setIcon(r.ic, Q.i)
			r.d.Text, r.n.Text = Q.d, q.n .. "/" .. Q.n
			r.n.Visible, r.ok.Visible = not ok, ok
			r.b.Size = UDim2.fromScale(math.max(0.04, q.n / Q.n), 1)
		end
		tabs.goals.dot.Visible, tabs.goals.dot.Text = left > 0, tostring(left)
		for i, x in cells do
			local B = Goals.BALLS[i]
			local open = n >= B.at
			x.tint(if open then G.TINT.white else G.TINT.off)
			x.name.Text = if open then B.n else "Level " .. B.at
			x.pic.BackgroundTransparency = if open then 0 else 0.55
			x.line.Thickness = if i == d.ball then 4 else 0
		end
		if mineBall then
			mineBall:Destroy()
		end
		mineBall = ball(tabs.balls.face, Goals.BALLS[d.ball] or Goals.BALLS[1], { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(27, 27), ZIndex = 2 })
	end
	function M.lay(x, y, w, btn, wide)
		M.ask.AnchorPoint = Vector2.new(if wide then 0 else 1, if wide then 1 else 0)
		M.ask.Position = if wide then UDim2.new(0, 10, 1, -62) else UDim2.new(1, -62, 0, 13)
		row.Position, row.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, 48)
		tabs.balls.b.Position, tabs.goals.b.Position = UDim2.new(1, -2, 0, 0), UDim2.new(1, -62, 0, 0)
		won.Position, won.Size = UDim2.new(1, -124, 0, 4), UDim2.fromOffset(76, 38)
		lv.Size = UDim2.fromOffset(math.min(230, w - 226), 38)
		for _, p in { goals, shelf } do
			p.Position, p.Size = UDim2.fromOffset(16, 12), UDim2.new(1, -32, 1, -(btn + 48))
		end
	end

	-- ---- ask a friend, when Roblox allows it
	local ask = G.button(lobby, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 62, 1, -13), Size = UDim2.fromOffset(98, 36), Visible = false }, G.TINT.grab, 14)
	M.ask = ask.b
	text(ask.face, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.84, 0.56), Text = "+ Friend" })
	task.spawn(function()
		local ok, can = pcall(SG.CanSendGameInviteAsync, SG, me)
		ask.b.Visible = ok and can
	end)
	ask.b.Activated:Connect(function()
		sfx("tap")
		pcall(SG.PromptGameInvite, SG, me)
	end)

	-- ---- after a match
	local res = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 6 }, gui)
	local title = outline(text(res, { AnchorPoint = Vector2.new(0.5, 0), ZIndex = 7 }), INK, 5)
	local who = round(text(res, { AnchorPoint = Vector2.new(0.5, 0), BackgroundTransparency = 0.05, BackgroundColor3 = INK, ZIndex = 7 }), 12)
	make("UIPadding", { PaddingTop = UDim.new(0.16, 0), PaddingBottom = UDim.new(0.16, 0), PaddingLeft = UDim.new(0.06, 0), PaddingRight = UDim.new(0.06, 0) }, who)
	local boxE = round(make("Frame", { BackgroundColor3 = hex("8e9fcf"), BorderSizePixel = 0, ZIndex = 7 }, res), 26)
	local box = round(make("Frame", { Size = UDim2.new(1, 0, 1, -7), BorderSizePixel = 0, ZIndex = 7 }, boxE), 26)
	G.grad(box, "ffffff", "dfeaff")
	local rs, rsN = star(box, 74, { Position = UDim2.fromOffset(12, 8), ZIndex = 8 })
	local rT = text(box, { Position = UDim2.fromOffset(94, 16), Size = UDim2.new(1, -190, 0, 24), TextColor3 = INK, TextXAlignment = LEFT, ZIndex = 8 })
	local rP = text(box, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18, 0, 12), Size = UDim2.fromOffset(86, 30), TextColor3 = hex("f39a12"), TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 8 })
	local rB, rF = bar(box, { Position = UDim2.fromOffset(94, 48), Size = UDim2.new(1, -112, 0, 18), BackgroundColor3 = hex("d5def5"), ZIndex = 8 })
	rF.ZIndex = 9
	local pills = make("Frame", { Position = UDim2.fromOffset(16, 88), BackgroundTransparency = 1, ZIndex = 8 }, box)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Wraps = true, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center }, pills)
	local again = G.button(box, { AnchorPoint = Vector2.new(1, 1), ZIndex = 8 }, G.TINT.red, 20)
	local againT = outline(text(again.face, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.84, 0.54), Text = "Play again", ZIndex = 9 }), hex("99162a"), 2.5)
	local home = G.button(box, { AnchorPoint = Vector2.new(0, 1), ZIndex = 8 }, G.TINT.load, 20)
	outline(text(home.face, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.8, 0.48), Text = "Menu", ZIndex = 9 }), INK, 2)
	local run, chosen = 0, false
	local function choose(k)
		if chosen or not res.Visible then
			return
		end
		chosen = true
		sfx(if k == "again" then "go" else "tap")
		againT.Text = if k == "again" then "Waiting for the others" else "Play again"
		;(if k == "again" then again else home).lift(-3)
		send({ k = k })
	end
	M.choose = choose
	again.b.Activated:Connect(function()
		choose("again")
	end)
	home.b.Activated:Connect(function()
		choose("menu")
	end)
	local PIC = { Won = "crown", Hits = "throw", Knockouts = "giant", Played = "check", ["First today"] = "grab" }
	-- where the winner stands on screen: left of the panel, or over it. Returns middle x, top and bottom in pixels
	function M.layResults(W, H, wide)
		local pw = if wide then math.clamp(W * 0.44, 320, 520) else W - 20
		local ph = math.min(H - 90, 256)
		local short = H < 480
		boxE.AnchorPoint, boxE.Position = Vector2.new(1, 1), UDim2.new(1, -10, if wide and not short then 0.5 else 1, if wide and not short then ph / 2 else -10)
		boxE.Size = UDim2.fromOffset(pw, ph)
		local b = if short then 50 else 58
		again.b.Position, again.b.Size = UDim2.new(1, -18, 1, -16), UDim2.new(0.66, -24, 0, b)
		home.b.Position, home.b.Size = UDim2.new(0, 18, 1, -16), UDim2.new(0.34, -20, 0, b)
		pills.Size = UDim2.new(1, -32, 1, -(b + 112))
		local cw = if wide then W - pw - 14 else W
		title.Position, title.Size = UDim2.fromOffset(cw / 2, if wide then 52 else 64), UDim2.fromOffset(cw * 0.86, math.clamp(H * 0.13, 46, 92))
		who.Position, who.Size = UDim2.fromOffset(cw / 2, title.Position.Y.Offset + title.Size.Y.Offset + 2), UDim2.fromOffset(math.min(cw * 0.6, 300), 32)
		return cw / 2, who.Position.Y.Offset + 38, if wide then H - 24 else H - ph - 22
	end
	function M.results(words, sub, tone, gain, d)
		run += 1
		local r = run
		chosen = false
		title.Text, title.TextColor3, who.Text = words, hex(tone), sub
		againT.Text = "Play again"
		again.lift(0)
		home.lift(0)
		for _, o in pills:GetChildren() do
			if o:IsA("Frame") then
				o:Destroy()
			end
		end
		res.Visible = true
		local z = title:FindFirstChildOfClass("UIScale") or make("UIScale", {}, title)
		ui(0.3, function(t)
			z.Scale = 1.6 - 0.6 * t
		end, ctx.back)
		if not d then
			return
		end
		local list = if gain then gain.list else {}
		local at = if gain then gain.from else d.xp
		local sum = 0
		local function draw(xp)
			local n, k = levelTo(xp)
			rsN.Text, rT.Text = tostring(n), "Level " .. n
			rF.Size = UDim2.fromScale(math.max(0.05, k), 1)
			return n
		end
		local level = draw(at)
		rP.Text = ""
		task.spawn(function()
			task.wait(0.7)
			for i, x in list do
				if r ~= run then
					return
				end
				local goal = x[3]
				local p = round(make("Frame", { LayoutOrder = i, Size = UDim2.fromOffset(if goal then 124 else 104, 34), BackgroundColor3 = if goal then GREEN elseif x[1] == "Won" then hex("f39a12") else hex("4a68a8"), BorderSizePixel = 0, ZIndex = 9 }, pills), 1)
				icon(p, if goal then Goals.QUESTS[goal].i else PIC[x[1]] or "throw", { Position = UDim2.new(0, 5, 0.1, 0), Size = UDim2.new(0, 28, 0.8, 0), ZIndex = 10 })
				text(p, { Position = UDim2.new(0, 36, 0.22, 0), Size = UDim2.new(1, -46, 0.56, 0), Text = if goal then "Goal +" .. x[2] elseif x[1] == "First today" then "Daily +" .. x[2] else "+" .. x[2], ZIndex = 10 })
				local s = make("UIScale", {}, p)
				ui(0.25, function(t)
					s.Scale = 0.3 + 0.7 * t
				end, ctx.back)
				sfx(if goal then "gift" else "ready", 1 + i * 0.07, 0.8)
				sum += x[2]
				rP.Text = "+" .. sum
				local a, b = at, at + x[2]
				at = b
				ui(0.4, function(t)
					if r ~= run then
						return
					end
					local n = draw(a + (b - a) * t)
					if n > level then
						level = n
						sfx("miracle")
						ui(0.5, function(u)
							rs.Rotation = 360 * u
							rs.Size = UDim2.fromOffset(74 + 26 * math.sin(u * math.pi), 74 + 26 * math.sin(u * math.pi))
						end)
						for _, B in Goals.BALLS do
							if B.at == n then
								local q = round(make("Frame", { LayoutOrder = 50, Size = UDim2.fromOffset(196, 38), BackgroundColor3 = INK, BorderSizePixel = 0, ZIndex = 9 }, pills), 1)
								ball(q, B, { Position = UDim2.new(0, 6, 0.12, 0), Size = UDim2.fromOffset(28, 28), ZIndex = 10 })
								text(q, { Position = UDim2.new(0, 42, 0.24, 0), Size = UDim2.new(1, -54, 0.52, 0), Text = "New: " .. B.n .. " snowball", TextColor3 = GOLD, ZIndex = 10 })
							end
						end
					end
				end)
				task.wait(0.45)
			end
		end)
		M.set(d)
	end
	function M.hide()
		run += 1
		res.Visible = false
	end
	return M
end
return M
