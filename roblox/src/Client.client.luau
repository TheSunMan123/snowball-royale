-- everything a player sees: camera, characters, buttons, and the show after every round
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local Tween = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local Rules = require(RS:WaitForChild("Shared"):WaitForChild("Rules"))
local World = require(RS.Shared.World)
local Avatar = require(RS.Shared.Avatar)
local Audio = require(RS.Shared.Audio)

local U = World.U
local me = Players.LocalPlayer
local myId = "u" .. me.UserId
local remote = RS:WaitForChild("Snowball")
local cam = workspace.CurrentCamera
local arena = World.build()
local stage = Instance.new("Folder")
stage.Name = "Stage"
stage.Parent = workspace

pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
end)

-- ---- colours and small helpers for the screens
local INK, WHITE = Color3.fromRGB(28, 35, 71), Color3.new(1, 1, 1)
local RED, ORANGE, BLUE, SKY, GOLD, GREEN = Color3.fromRGB(229, 52, 75), Color3.fromRGB(255, 150, 40), Color3.fromRGB(35, 120, 224), Color3.fromRGB(110, 150, 235), Color3.fromRGB(255, 190, 46), Color3.fromRGB(34, 181, 115)
local FONT = Enum.Font.FredokaOne
local function make(class, props, parent)
	local o = Instance.new(class)
	for k, v in props do
		o[k] = v
	end
	o.Parent = parent
	return o
end
local function round(o, r)
	make("UICorner", { CornerRadius = UDim.new(0, r) }, o)
	return o
end
local function outline(o, colour, w)
	make("UIStroke", { Color = colour, Thickness = w, ApplyStrokeMode = if o:IsA("TextLabel") or o:IsA("TextButton") and o.BackgroundTransparency == 1 then Enum.ApplyStrokeMode.Contextual else Enum.ApplyStrokeMode.Border }, o)
	return o
end
local function text(parent, props)
	local d = { BackgroundTransparency = 1, Font = FONT, TextColor3 = WHITE, TextScaled = true, Text = "" }
	for k, v in props do
		d[k] = v
	end
	return make("TextLabel", d, parent)
end
local sfx, voice = Audio.fx, Audio.say

local gui = make("ScreenGui", { Name = "Snowball", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, me:WaitForChild("PlayerGui"))

-- ---- state
local match, avatars, tags, phase, choice, target, ends = nil, {}, {}, "lobby", nil, nil, 0
local myChar = "pip"
local hero

-- ---- camera: a goal it eases to, plus a shake
local goal, shake = { pos = Vector3.new(0, 2, 5) * U, look = Vector3.new(0, 1, 0) * U, fov = 45 }, 0
local view = { pos = goal.pos, look = goal.look, fov = goal.fov }
local function shot(pos, look, fov, snap)
	goal = { pos = pos * U, look = look * U, fov = fov }
	if snap then
		view = { pos = goal.pos, look = goal.look, fov = goal.fov }
	end
end
local function wideScreen()
	return cam.ViewportSize.X > cam.ViewportSize.Y
end
local function arenaShot(snap)
	if wideScreen() then
		shot(Vector3.new(0, 7.2, 9.4), Vector3.new(0, 0.7, 0.2), 48, snap)
	else
		shot(Vector3.new(0, 11.5, 12.8), Vector3.new(0, 0.4, 0.5), 52, snap)
	end
end
local function shortScreen()
	return cam.ViewportSize.Y < 520 and wideScreen()
end
local function heroShot(snap)
	if shortScreen() then
		shot(Vector3.new(1.75, 1.6, 5.6), Vector3.new(1.75, 1.2, 0), 36, snap)
		return
	end
	if wideScreen() then
		shot(Vector3.new(1.1, 1.7, 5.6), Vector3.new(1.1, 1.15, 0), 42, snap)
	else
		shot(Vector3.new(0, 1.7, 6.6), Vector3.new(0, 0.55, 0), 46, snap)
	end
end

-- a tween over any pose value
local running = {}
local function tw(secs, fn, style, dir)
	local t0, done = os.clock(), false
	local job
	job = function()
		local t = math.clamp((os.clock() - t0) / secs, 0, 1)
		if t >= 1 then
			done = true
			running[job] = nil
		end
		-- easing can round up to exactly 1 a frame early, and 1 means "last frame, tidy up"
		local v = Tween:GetValue(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out)
		fn(if t >= 1 then 1 elseif v == 1 then 0.9999 else v)
	end
	running[job] = true
	return function()
		while not done and running[job] do
			task.wait()
		end
	end
end
local function to(a, vals, secs, style, dir)
	local from = {}
	for k in vals do
		from[k] = a.pose[k]
	end
	return tw(secs, function(t)
		for k, v in vals do
			a.pose[k] = from[k] + (v - from[k]) * t
		end
	end, style, dir)
end

Run.RenderStepped:Connect(function(dt)
	for job in table.clone(running) do
		job()
	end
	local now = os.clock()
	if hero then
		hero:step(now)
	end
	for _, a in avatars do
		a:step(now)
	end
	local k = 1 - math.exp(-dt * 5)
	view.pos, view.look, view.fov = view.pos:Lerp(goal.pos, k), view.look:Lerp(goal.look, k), view.fov + (goal.fov - view.fov) * k
	shake = math.max(0, shake - dt * 2.6)
	local s = shake * shake * 0.9
	cam.CameraType = Enum.CameraType.Scriptable
	cam.FieldOfView = view.fov
	cam.CFrame = CFrame.lookAt(view.pos, view.look) * CFrame.new((math.random() - 0.5) * s, (math.random() - 0.5) * s, 0)
end)

-- ---- effects
local function burst(pos, n, size, speed, colour)
	local a = make("Part", { Anchored = true, CanCollide = false, CanQuery = false, Transparency = 1, Size = Vector3.new(0.4, 0.4, 0.4), Position = pos }, stage)
	local e = make("ParticleEmitter", { Texture = "rbxasset://textures/particles/smoke_main.dds", Rate = 0, Lifetime = NumberRange.new(0.35, 0.8), Speed = NumberRange.new(speed * 0.4, speed), SpreadAngle = Vector2.new(180, 180), Acceleration = Vector3.new(0, -30, 0), Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, size), NumberSequenceKeypoint.new(1, 0) }), Color = ColorSequence.new(colour or WHITE), Transparency = NumberSequence.new(0), LightInfluence = 0.2 }, a)
	e:Emit(n)
	task.delay(1.5, function()
		a:Destroy()
	end)
end
local function ringOut(pos, r, colour)
	local p = make("Part", { Shape = Enum.PartType.Cylinder, Anchored = true, CanCollide = false, CanQuery = false, Material = Enum.Material.Neon, Color = colour or WHITE, Transparency = 0.35, Size = Vector3.new(0.12, 1, 1), CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90)) }, stage)
	tw(0.4, function(t)
		local d = 1 + r * 2 * U * t
		p.Size = Vector3.new(0.12, d, d)
		p.Transparency = 0.35 + 0.65 * t
		if t >= 1 then
			p:Destroy()
		end
	end)
end
local function pop(a, words, colour)
	local b = make("BillboardGui", { Adornee = a.hit, Size = UDim2.fromScale(7, 2), StudsOffsetWorldSpace = Vector3.new(0, 1.2 * U, 0), AlwaysOnTop = true, LightInfluence = 0 }, gui)
	local l = outline(text(b, { Size = UDim2.fromScale(1, 1), Text = words, TextColor3 = colour }), INK, 3)
	tw(0.18, function(t)
		b.Size = UDim2.fromScale(7 * (0.4 + 0.6 * t), 2 * (0.4 + 0.6 * t))
	end, Enum.EasingStyle.Back)
	task.delay(0.65, function()
		tw(0.35, function(t)
			b.StudsOffsetWorldSpace = Vector3.new(0, (1.2 + 0.5 * t) * U, 0)
			l.TextTransparency = t
			l:FindFirstChildOfClass("UIStroke").Transparency = t
			if t >= 1 then
				b:Destroy()
			end
		end)
	end)
end

-- ---- big words in the middle
local banner = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.3), Size = UDim2.fromScale(0.9, 0.17), BackgroundTransparency = 1, Visible = false, ZIndex = 5 }, gui)
local bannerA = outline(text(banner, { Size = UDim2.fromScale(1, 0.68), ZIndex = 5 }), INK, 5)
local bannerB = round(text(banner, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.7), Size = UDim2.fromScale(0.5, 0.28), BackgroundTransparency = 0.05, BackgroundColor3 = INK, ZIndex = 5 }), 10)
make("UIPadding", { PaddingTop = UDim.new(0.12, 0), PaddingBottom = UDim.new(0.12, 0) }, bannerB)
make("UISizeConstraint", { MaxSize = Vector2.new(420, 60) }, bannerB)
local bannerId = 0
local function say(big, small, colour, secs)
	bannerId += 1
	local id = bannerId
	bannerA.Text, bannerA.TextColor3, bannerB.Text, bannerB.Visible = big, colour or WHITE, small or "", small ~= nil
	banner.Visible = true
	tw(0.25, function(t)
		banner.Size = UDim2.fromScale(0.9 * (1.5 - 0.5 * t), 0.17 * (1.5 - 0.5 * t))
	end, Enum.EasingStyle.Back)
	task.delay(secs or 1.4, function()
		if bannerId == id then
			banner.Visible = false
		end
	end)
end

-- ---- round number and clock
local top = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(190, 46), BackgroundColor3 = INK, BackgroundTransparency = 0.1, Visible = false }, gui)
round(top, 23)
local roundText = text(top, { Position = UDim2.new(0, 18, 0.18, 0), Size = UDim2.new(0.58, -10, 0.64, 0), TextXAlignment = Enum.TextXAlignment.Left })
local clock = round(text(top, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -5, 0.5, 0), Size = UDim2.fromOffset(38, 38), BackgroundTransparency = 0, BackgroundColor3 = WHITE, TextColor3 = INK }), 19)
make("UIPadding", { PaddingTop = UDim.new(0.18, 0), PaddingBottom = UDim.new(0.18, 0) }, clock)

-- ---- the move buttons
local dock = make("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -14), Size = UDim2.new(1, -20, 0, 88), BackgroundTransparency = 1, Visible = false }, gui)
make("UISizeConstraint", { MaxSize = Vector2.new(680, 88) }, dock)
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, dock)
local hint = outline(text(gui, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -110), Size = UDim2.new(0.94, 0, 0, 24), Visible = false }), INK, 2.5)
local mineBox = make("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0.5, -330, 1, -112), Size = UDim2.fromOffset(150, 54), BackgroundTransparency = 1 }, gui)
local MOVES, buttons, choose = { { "throw", "Throw", RED }, { "giant", "Giant", ORANGE }, { "block", "Block", BLUE }, { "load", "Reload", SKY }, { "power", "", GOLD } }, {}, nil
for i, mv in MOVES do
	local b = round(make("TextButton", { Name = mv[1], LayoutOrder = i, Size = UDim2.new(0.2, -7, 1, -6), BackgroundColor3 = mv[3], AutoButtonColor = true, Text = "" }, dock), 16)
	local line = make("UIStroke", { Color = WHITE, Thickness = 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
	make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(205, 205, 215)) }, b)
	local a = outline(text(b, { Position = UDim2.fromScale(0.05, 0.14), Size = UDim2.fromScale(0.9, 0.42), Text = mv[2] }), INK, 2)
	local s = text(b, { Position = UDim2.fromScale(0.06, 0.6), Size = UDim2.fromScale(0.88, 0.26), Font = Enum.Font.GothamBold })
	buttons[mv[1]] = { b = b, title = a, sub = s, line = line, colour = mv[3] }
	b.Activated:Connect(function()
		choose(mv[1])
	end)
end

local function mine()
	return match and Rules.find(match, myId)
end
local function firstTarget()
	local t = target and Rules.find(match, target)
	if t and t.alive then
		return target
	end
	for _, p in match.players do
		if p.alive and p.id ~= myId then
			return p.id
		end
	end
	return nil
end
local function paint()
	mineBox.Position = if cam.ViewportSize.X > 700 then UDim2.new(0.5, -340, 1, -112) else UDim2.new(0, 10, 1, -140)
	local p = mine()
	local on = phase == "pick" and p and p.alive
	dock.Visible, hint.Visible = p ~= nil and p.alive, p ~= nil and phase == "pick"
	if not p then
		return
	end
	local c = Rules.CHARS[p.char]
	buttons.throw.sub.Text = p.ammo .. " left"
	buttons.giant.sub.Text = if p.ammo >= Rules.GIANT then "2 damage" else "Needs 3"
	buttons.block.sub.Text = if match.storm then "Melted" elseif p.fort > 0 then p.fort .. (if p.fort == 1 then " use" else " uses") else "Resting"
	buttons.load.sub.Text = if p.ammo >= Rules.MAX_AMMO then "Full" else "+1 ball"
	buttons.power.title.Text = c.title
	buttons.power.sub.Text = if p.pow <= 0 then "Used" elseif match.round < Rules.POWER then "Round " .. Rules.POWER elseif p.char == "frosty" and p.hp >= Rules.LIVES then "Full lives" else "Power"
	for k, x in buttons do
		local ok = on and Rules.legal(match, p, { t = k, to = firstTarget() })
		x.b.BackgroundColor3 = if ok then x.colour else x.colour:Lerp(Color3.fromRGB(125, 130, 150), 0.75)
		x.b.Active, x.b.AutoButtonColor = ok, ok
		x.title.TextTransparency, x.sub.TextTransparency = if ok then 0 else 0.35, if ok then 0 else 0.35
		x.line.Thickness = if choice and choice.t == k then 4 else 0
	end
	if not p.alive then
		hint.Text = "You are buried. Enjoy the show"
	elseif not choice then
		hint.Text = "Tap a rival to throw, or pick a move"
	else
		local n = choice.to and Rules.find(match, choice.to).name
		hint.Text = ({ throw = "Snowball at " .. (n or ""), giant = "Giant snowball at " .. (n or ""), block = "Hiding behind your fort", load = "Packing a snowball", power = c.title .. (if n and c.aim then " at " .. n else "") })[choice.t]
	end
	for id, t in tags do
		t.line.Thickness = if choice and choice.to == id then 4 else 0
	end
end
choose = function(t, to_)
	local p = mine()
	if phase ~= "pick" or not p or not p.alive then
		return
	end
	target = to_ or firstTarget()
	local aimed = t == "throw" or t == "giant" or (t == "power" and Rules.CHARS[p.char].aim)
	local a = { t = t, to = if aimed then target else nil }
	if not Rules.legal(match, p, a) then
		return
	end
	choice = a
	sfx("pick")
	remote:FireServer({ k = "act", a = a })
	paint()
end
-- tap a rival: aim whatever is picked at them, or throw
UIS.InputBegan:Connect(function(input, used)
	if used or phase ~= "pick" or (input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch) then
		return
	end
	local ray = cam:ScreenPointToRay(input.Position.X, input.Position.Y)
	local q = RaycastParams.new()
	q.FilterDescendantsInstances, q.FilterType = { stage }, Enum.RaycastFilterType.Include
	local hit = workspace:Raycast(ray.Origin, ray.Direction * 300, q)
	for id, a in avatars do
		if hit and hit.Instance == a.hit and id ~= myId and match and Rules.find(match, id).alive then
			local t = if choice and (choice.t == "giant" or choice.t == "power") and choice.to then choice.t else "throw"
			choose(t, id)
			return
		end
	end
end)

-- ---- names and lives over their heads
local function heart(n)
	return string.rep("❤", math.max(0, n)) .. string.rep("🤍", math.max(0, Rules.LIVES - n))
end
local shownHp = {}
local function tag(id)
	local t, p = tags[id], Rules.find(match, id)
	if t and p then
		t.hp.Text = heart(shownHp[id])
		t.f.BackgroundTransparency = if shownHp[id] > 0 then 0.08 else 0.6
	end
end
local function clearStage()
	for _, a in avatars do
		a.model:Destroy()
	end
	stage:ClearAllChildren()
	for _, t in tags do
		t.f:Destroy()
		t.ok:Destroy()
		t.g:Destroy()
	end
	avatars, tags, hero = {}, {}, nil
	running = {}
end
local function setup()
	clearStage()
	shownHp = {}
	local n, mySeat = #match.players, 1
	for i, p in match.players do
		if p.id == myId then
			mySeat = i
		end
	end
	for i, p in match.players do
		-- your own seat is always the one nearest the camera
		local ang = math.pi / 2 + (i - mySeat) / n * math.pi * 2
		local pos = Vector3.new(math.cos(ang) * 3.5, 0, math.sin(ang) * 3.0 + 0.2)
		local home = CFrame.lookAt(pos * U, Vector3.new(0, 0, 0)) * CFrame.Angles(0, math.pi, 0)
		local a = Avatar.new(p.char, home, stage)
		a.id = p.id
		avatars[p.id] = a
		a:setAmmo(p.ammo)
		a.ring.Transparency = if p.id == myId then 0 else 1
		shownHp[p.id] = p.hp
		if not p.alive then
			a.dead = true
			a.pose.sink = -1.45
			a.mound.Transparency = 0
		end
		local g = make("BillboardGui", { Adornee = a.hit, Size = UDim2.new(4.6, 34, 1.5, 12), StudsOffsetWorldSpace = Vector3.new(0, 1.75 * U, 0), AlwaysOnTop = true, LightInfluence = 0, MaxDistance = 400, Enabled = p.id ~= myId }, gui)
		local f = round(make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = INK, BackgroundTransparency = 0.08 }, g), 10)
		local line = make("UIStroke", { Color = GOLD, Thickness = 0 }, f)
		text(f, { Position = UDim2.fromScale(0.06, 0.06), Size = UDim2.fromScale(0.88, 0.46), Text = p.name, TextColor3 = if p.id == myId then GOLD else WHITE })
		local hp = text(f, { Position = UDim2.fromScale(0.06, 0.52), Size = UDim2.fromScale(0.88, 0.42) })
		local ok = round(text(g, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(1, 0), Size = UDim2.fromOffset(22, 22), BackgroundTransparency = 0, BackgroundColor3 = GREEN, Text = "✓", Visible = false }), 11)
		-- your own name and lives sit above your buttons instead, where they cover nobody
		if p.id == myId then
			f.Parent, ok.Parent = mineBox, mineBox
		end
		tags[p.id] = { g = g, f = f, hp = hp, ok = ok, line = line }
		tag(p.id)
	end
	arenaShot()
end

-- ---- the show: every event, one kind after another, so you can follow it
local function face(a, b)
	local d = b.home.Position - a.home.Position
	local want = math.atan2(d.X, d.Z)
	local z = a.home:VectorToWorldSpace(Vector3.zAxis)
	return (want - math.atan2(z.X, z.Z) + math.pi) % (math.pi * 2) - math.pi
end
local function hurt(id, n)
	if n <= 0 then
		return
	end
	local a = avatars[id]
	shownHp[id] = math.max(0, shownHp[id] - n)
	tag(id)
	pop(a, "-" .. n, Color3.fromRGB(255, 90, 100))
	sfx(if n > 1 then "big" else "splat")
	burst(a:head(), if n > 1 then 46 else 24, 1.5, 26)
	ringOut(a.home.Position + Vector3.new(0, 0.3, 0), 1 + n * 0.5)
	shake = math.max(shake, if n > 1 then 1.1 else 0.7)
	to(a, { lean = -0.55, dz = -0.18 }, 0.08)
	task.delay(0.1, function()
		to(a, { lean = 0, dz = 0 }, 0.4, Enum.EasingStyle.Back)
	end)
end
local function throwBall(e)
	local a, b = avatars[e.by], avatars[e.to]
	if e.g then
		sfx("heave")
	end
	to(a, { turn = face(a, b), aR = -2.9, lean = -0.22 }, 0.18)()
	to(a, { aR = -0.5, lean = 0.3 }, 0.1)
	sfx("whoosh", if e.g then 0.72 else 1)
	local ball = World.model("snowball", CFrame.new(), if e.g then 1.1 else 0.42, stage)
	local p0 = a:head() + Vector3.new(0, 0.4 * U, 0)
	local p1 = if e.res == "block" then b.home * Vector3.new(0, 0.7 * U, 1.05 * U) else b:head()
	if e.res == "dodge" then
		p1 += (p1 - p0).Unit * 4 * U - Vector3.new(0, 1.4 * U, 0)
	end
	local h = (if e.g then 1.5 else 0.9) * U
	tw(if e.g then 0.5 else 0.38, function(t)
		ball.CFrame = CFrame.new(p0:Lerp(p1, t) + Vector3.new(0, math.sin(t * math.pi) * h, 0)) * CFrame.Angles(t * 9, t * 4, 0)
	end, Enum.EasingStyle.Linear)()
	ball:Destroy()
	if e.res == "hit" then
		hurt(e.to, e.n)
	elseif e.res == "block" then
		burst(p1, 18, 1, 16)
		pop(b, "Blocked", Color3.fromRGB(150, 200, 255))
		sfx("block")
	elseif e.res == "smash" then
		burst(b.home * Vector3.new(0, 0.7 * U, U), 40, 1.6, 26)
		sfx("smash")
		to(b, { fort = 0 }, 0.12)
		hurt(e.to, e.n)
	else
		sfx("dodge")
		pop(b, "Dodged", Color3.fromRGB(160, 255, 200))
	end
	to(a, { turn = 0, aR = 0, lean = 0 }, 0.3)
end
local function power(e)
	local a = avatars[e.by]
	local c = Rules.CHARS[a.char]
	say(c.title, Rules.find(match, e.by).name, GOLD, 1.1)
	sfx("go", 1.15, 0.7)
	to(a, { aR = -2.9, aL = -2.9, hop = 0.35 }, 0.2)()
	to(a, { aR = 0, aL = 0, hop = 0 }, 0.2)()
	if e.k == "slide" then
		sfx("slide")
		to(a, { lean = 1.15, dx = 1 }, 0.25)
		tw(0.5, function(t)
			a.pose.spin = t * math.pi * 2
		end)()
		a.pose.spin = 0
		burst(a.home.Position, 24, 1, 12)
	elseif e.k == "patch" then
		shownHp[e.by] = math.min(Rules.LIVES, shownHp[e.by] + 1)
		tag(e.by)
		sfx("patch")
		pop(a, "+1", Color3.fromRGB(130, 255, 170))
		for i = 0, 2 do
			burst(a.home.Position + Vector3.new(0, i * 1.6 + 0.6, 0), 12, 1.1, 8, Color3.fromRGB(182, 255, 214))
		end
		task.wait(0.4)
	elseif e.k == "rush" then
		local b = avatars[e.to]
		local turn = face(a, b)
		to(a, { turn = turn, lean = 0.75 }, 0.18)()
		local v = a.home:PointToObjectSpace(b.home.Position) / U
		local dist = Vector3.new(v.X, 0, v.Z)
		local stop = dist * (1 - 1.1 / dist.Magnitude)
		sfx("rush")
		to(a, { dx = stop.X, dz = stop.Z }, 0.26, Enum.EasingStyle.Quad, Enum.EasingDirection.In)()
		if e.ok then
			sfx("ram")
			hurt(e.to, e.n)
		else
			sfx("dodge")
			pop(b, "Dodged", Color3.fromRGB(160, 255, 200))
		end
		task.wait(0.18)
		to(a, { lean = 0 }, 0.15)
		to(a, { dx = 0, dz = 0 }, 0.4)()
		to(a, { turn = 0 }, 0.2)
	elseif e.k == "boulder" then
		sfx("boulder")
		task.wait(0.3)
	end
end
local function fall(id)
	local a = avatars[id]
	a.dead = true
	sfx("ko")
	shake = 1.2
	burst(a:head(), 50, 1.8, 24)
	a.mound.Transparency = 0
	a:setAmmo(0)
	to(a, { sink = -1.45, lean = 0.15 }, 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
end
-- which moment of the round the announcer talks about: at most one, like the web game
local POWERLINE = { slide = "p0", patch = "p1", rush = "p2", boulder = "p5" }
local anyHit = false
local function headline(res, before, after)
	local ko, pow, hit, block, ball, up = nil, nil, false, false, false, 0
	for _, e in res.events do
		ko, pow = if e.e == "ko" then e else ko, if e.e == "power" then e else pow
		ball = ball or e.e == "ball"
		hit = hit or (e.n or 0) > 0
		block = block or e.res == "block"
	end
	for _, p in after.players do
		up += if p.alive then 1 else 0
	end
	local first = hit and not anyHit
	anyHit = anyHit or hit
	if after.over then
		return nil, nil
	elseif ko then
		return "ko", if up == 2 and before > 2 then "final2" elseif #ko.ids > 1 then "dko" else "ko" .. math.random(0, 2)
	elseif pow then
		return "power", POWERLINE[pow.k]
	elseif first then
		return "hit", "first"
	elseif block and not hit and math.random() < 0.6 then
		return "hit", "block"
	elseif not hit and not ball and after.round > 2 and math.random() < 0.4 then
		return "end", "quiet"
	end
	return nil, nil
end
local function show(res, after)
	local before = 0
	for _, a in avatars do
		before += if a.dead then 0 else 1
	end
	local when, line = headline(res, before, after)
	local forts, packs = false, false
	for _, t in tags do
		t.ok.Visible = false
	end
	for id, x in res.acts do
		local a = avatars[id]
		if x.t == "block" then
			forts = true
			to(a, { fort = 1, lean = 0.12 }, 0.25, Enum.EasingStyle.Back)
		elseif x.t == "load" then
			packs = true
			to(a, { lean = 0.75, aR = -1.2, aL = -1.2 }, 0.25)
			task.delay(0.55, function()
				to(a, { lean = 0, aR = 0, aL = 0 }, 0.25)
			end)
		end
	end
	if forts then
		sfx("fort")
	end
	if packs then
		sfx("crunch")
	end
	task.wait(0.45)
	if when == "power" then
		voice(line)
	end
	local balls = 0
	for _, e in res.events do
		if e.e == "power" then
			power(e)
		end
	end
	for _, e in res.events do
		if e.e == "ball" then
			task.delay(balls * 0.09, throwBall, e)
			balls += 1
		end
	end
	if balls > 0 then
		task.wait(1.15)
	end
	if when == "hit" or when == "end" then
		voice(line)
	end
	for _, e in res.events do
		if e.e == "ko" then
			local names = {}
			if when == "ko" then
				voice(line)
			end
			for _, id in e.ids do
				fall(id)
				table.insert(names, Rules.find(after, id).name)
			end
			say("Knockout", table.concat(names, " and ") .. (if #names > 1 then " are" else " is") .. " buried", Color3.fromRGB(255, 96, 120), 1.4)
			task.wait(1.2)
		end
	end
	for _, p in after.players do
		local a = avatars[p.id]
		shownHp[p.id] = p.hp
		tag(p.id)
		a:setAmmo(p.ammo)
		if not a.dead then
			to(a, { fort = 0, lean = 0, dx = 0, dz = 0, aR = 0, aL = 0, turn = 0 }, 0.3)
		end
	end
end

-- ---- the lobby: pick a character
local lobby = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, gui)
local title = outline(text(lobby, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 46), Size = UDim2.new(0.9, 0, 0.13, 0), Text = "Snowball Royale" }), INK, 6)
make("UISizeConstraint", { MaxSize = Vector2.new(720, 120) }, title)
make("UIGradient", { Rotation = 90, Color = ColorSequence.new(WHITE, Color3.fromRGB(170, 215, 255)) }, title)
local card = round(make("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -18), Size = UDim2.new(1, -24, 0, 214), BackgroundColor3 = INK, BackgroundTransparency = 0.08 }, lobby), 22)
make("UISizeConstraint", { MaxSize = Vector2.new(560, 214) }, card)
local cname = text(card, { Position = UDim2.new(0, 18, 0, 10), Size = UDim2.new(0.5, 0, 0, 34), TextXAlignment = Enum.TextXAlignment.Left })
local cwait = text(card, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18, 0, 15), Size = UDim2.new(0.42, 0, 0, 24), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = GOLD })
local cpow = text(card, { Position = UDim2.new(0, 18, 0, 48), Size = UDim2.new(1, -36, 0, 22), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = GOLD })
local ctext = make("TextLabel", { Position = UDim2.new(0, 18, 0, 72), Size = UDim2.new(1, -36, 0, 40), BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 16, TextColor3 = WHITE, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Text = "" }, card)
local row = make("Frame", { Position = UDim2.new(0, 14, 1, -92), Size = UDim2.new(1, -28, 0, 78), BackgroundTransparency = 1 }, card)
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, row)
local picks = {}
local function showHero(c)
	myChar = c
	local d = Rules.CHARS[c]
	cname.Text, cpow.Text, ctext.Text = d.name, d.title, d.text .. ". Once per match, from round " .. Rules.POWER .. "."
	for k, b in picks do
		b.line.Thickness = if k == c then 4 else 0
	end
	clearStage()
	hero = Avatar.new(c, CFrame.new(0, 0, 0), stage)
	hero:setAmmo(3)
	hero.ring.Transparency = 1
	to(hero, { hop = 0.35, aR = -2.7 }, 0.2)
	task.delay(0.25, function()
		if hero then
			to(hero, { hop = 0, aR = 0 }, 0.35, Enum.EasingStyle.Back)
		end
	end)
end
for i, c in Rules.ORDER do
	local b = round(make("TextButton", { LayoutOrder = i, Size = UDim2.new(0.25, -6, 1, 0), BackgroundColor3 = Color3.fromRGB(86, 104, 160), Text = "" }, row), 14)
	local line = make("UIStroke", { Color = GOLD, Thickness = 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
	outline(text(b, { Position = UDim2.fromScale(0.06, 0.3), Size = UDim2.fromScale(0.88, 0.4), Text = Rules.CHARS[c].name }), INK, 2)
	picks[c] = { b = b, line = line }
	b.Activated:Connect(function()
		sfx("tap")
		showHero(c)
		remote:FireServer({ k = "char", char = c })
	end)
end
local function layLobby()
	local short = shortScreen()
	card.AnchorPoint, card.Position = Vector2.new(if short then 1 else 0.5, 1), if short then UDim2.new(1, -14, 1, -12) else UDim2.new(0.5, 0, 1, -18)
	card.Size = if short then UDim2.new(0.54, 0, 0, 212) else UDim2.new(1, -24, 0, 214)
	title.AnchorPoint, title.Position = Vector2.new(if short then 1 else 0.5, 0), if short then UDim2.new(1, -70, 0, 14) else UDim2.new(0.5, 0, 0, 46)
	title.Size = if short then UDim2.new(0.46, 0, 0.14, 0) else UDim2.new(0.9, 0, 0.13, 0)
	if phase == "lobby" then
		heroShot()
	end
end
cam:GetPropertyChangedSignal("ViewportSize"):Connect(layLobby)
local function openLobby(left)
	phase, match, choice = "lobby", nil, nil
	Audio.music("menu")
	ends = os.clock() + left
	lobby.Visible, top.Visible, dock.Visible, hint.Visible = true, false, false, false
	showHero(myChar)
	layLobby()
	remote:FireServer({ k = "char", char = myChar })
end

-- ---- messages from the server
local function onMessage(msg)
	if msg.k == "lobby" then
		openLobby(msg.left)
	elseif msg.k == "start" or msg.k == "sync" and msg.match then
		match, phase, choice, target = msg.match, "intro", nil, nil
		lobby.Visible, top.Visible = false, true
		roundText.Text, clock.Text = "Get ready", ""
		Audio.music("battle")
		anyHit = false
		setup()
		paint()
		if msg.k == "start" then
			say("Snowball Royale", if mine() then "Last one standing wins" else "You're in the next match", WHITE, 2.2)
			sfx("go")
			voice("welcome")
		end
	elseif msg.k == "sync" then
		openLobby(msg.left)
	elseif msg.k == "pick" and next(avatars) then
		match, phase, choice = msg.match, "pick", nil
		ends = os.clock() + msg.left
		roundText.Text = "Round " .. match.round
		for _, p in match.players do
			avatars[p.id]:setAmmo(p.ammo)
		end
		for _, e in msg.ev do
			if e.e == "storm" then
				say("Sudden death", "The forts are melting", Color3.fromRGB(160, 215, 255), 2)
				sfx("wind")
				voice("storm")
			end
		end
		paint()
		sfx("round")
		if match.round == 1 then
			voice("r1", 2)
		end
	elseif msg.k == "ready" then
		for _, id in msg.ids do
			if tags[id] and phase == "pick" then
				if id ~= myId and not tags[id].ok.Visible then
					sfx("ready")
				end
				tags[id].ok.Visible = true
			end
		end
	elseif msg.k == "show" and next(avatars) then
		phase = "show"
		clock.Text = ""
		paint()
		task.spawn(function()
			show(msg.res, msg.match)
			match = msg.match
			paint()
		end)
	elseif msg.k == "over" and next(avatars) then
		phase, match = "over", msg.match
		paint()
		local names = {}
		for _, w in match.winners do
			table.insert(names, Rules.find(match, w).name)
			local a = avatars[w]
			if a and not a.dead then
				task.spawn(function()
					for _ = 1, 6 do
						to(a, { hop = 0.5, aR = -2.9, aL = -2.9 }, 0.2)()
						to(a, { hop = 0 }, 0.2)()
						burst(a:head(), 16, 1, 20, Color3.fromHSV(math.random(), 0.7, 1))
					end
				end)
			end
		end
		local won = table.find(match.winners, myId) ~= nil
		say(if match.tie then "It's a tie" elseif won then "Victory" else "Match over", table.concat(names, " and ") .. (if #names > 1 then " win" else " wins"), if won then GOLD else WHITE, 5.5)
		sfx(if won or not mine() then "win" else "lose")
		voice(if match.tie then "draw" elseif won then "win" elseif mine() then "lose" else "winner", 2)
	end
end
remote.OnClientEvent:Connect(onMessage)

-- music on or off
local note = round(make("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 12), Size = UDim2.fromOffset(44, 44), BackgroundColor3 = INK, BackgroundTransparency = 0.1, Font = FONT, Text = "♪", TextColor3 = WHITE, TextSize = 26 }, gui), 22)
note.Activated:Connect(function()
	note.TextTransparency = if Audio.toggle() then 0 else 0.6
	sfx("tap")
end)

local ticked = 0
task.spawn(function()
	while true do
		task.wait(0.1)
		local left = math.max(0, math.ceil(ends - os.clock()))
		if phase == "pick" and left ~= ticked then
			ticked = left
			if left <= 5 and left > 0 and mine() and mine().alive and not choice then
				sfx("tick")
			end
		end
		if phase == "pick" then
			clock.Text = tostring(left)
			clock.TextColor3 = if left <= 5 then RED else INK
		elseif phase == "lobby" then
			cwait.Text = "Starts in " .. left
		end
	end
end)
heroShot(true)
openLobby(12)
remote:FireServer({ k = "hello" })
