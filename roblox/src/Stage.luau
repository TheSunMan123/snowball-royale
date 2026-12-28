-- the clock, tweens, camera, light and effects. The same parts and the same numbers as the web game (world.js), so timings match.
-- Everything here is in game units. U turns them into studs at the last moment
local Lighting = game:GetService("Lighting")
local Run = game:GetService("RunService")
local World = require(script.Parent.World)
local UI = require(script.Parent.UI)
local U = World.U
local V, rnd = Vector3.new, math.random
local S = { now = 0, scale = 1, freeze = 0, avs = {}, wide = true, W = 1000, H = 600, top = 70, bottom = 130 }
local function rr(a, b)
	return a + rnd() * (b - a)
end
local function lerp(a, b, t)
	return a + (b - a) * t
end
local function hex(c)
	return if type(c) == "string" then Color3.fromHex(c) else c
end
S.rr, S.lerp, S.hex = rr, lerp, hex
local ez = {
	out = function(t) return 1 - (1 - t) ^ 3 end,
	["in"] = function(t) return t * t * t end,
	io = function(t) return if t < 0.5 then 4 * t * t * t else 1 - (-2 * t + 2) ^ 3 / 2 end,
	back = function(t) return 1 + 2.7 * (t - 1) ^ 3 + 1.7 * (t - 1) ^ 2 end,
	lin = function(t) return t end,
}
S.ez = ez

-- ---- threads and tweens on the game clock. clear() stops them all
local threads, tws = {}, {}
function S.go(fn, ...)
	local th
	th = task.spawn(function(...)
		threads[coroutine.running()] = true
		fn(...)
		threads[coroutine.running()] = nil
	end, ...)
	return th
end
function S.wait(d)
	local t = S.now + d
	repeat
		Run.RenderStepped:Wait()
	until S.now >= t
end
function S.after(d, fn)
	S.go(function()
		S.wait(d)
		fn()
	end)
end
-- runs f(0..1) for d seconds. Calling what it returns waits for the end
function S.tw(d, f, e)
	local w = { t = 0, d = d, f = f, e = e or ez.io, done = false }
	table.insert(tws, w)
	f(0)
	return function()
		while not w.done do
			Run.RenderStepped:Wait()
		end
	end
end
function S.to(o, vals, d, e)
	local from = {}
	for k in vals do
		from[k] = o[k] or 0
	end
	return S.tw(d, function(t)
		for k, v in vals do
			o[k] = from[k] + (v - from[k]) * t
		end
	end, e)
end

-- ---- pools of things that fly about
local box = Instance.new("Folder")
box.Name = "SnowballFx"
box.Parent = workspace
S.box = box
-- things made for one moment go in here, and are swept away between matches
local tmp = Instance.new("Folder")
tmp.Name = "Loose"
tmp.Parent = box
S.tmp = tmp
local function thing(class, props, parent)
	local o = Instance.new(class)
	for k, v in props do
		o[k] = v
	end
	o.Parent = parent or box
	return o
end
S.thing = thing
local AWAY = CFrame.new(0, -500, 0)
local PART = { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Material = Enum.Material.SmoothPlastic }
local function part(props, into)
	local p = Instance.new("Part")
	for k, v in PART do
		p[k] = v
	end
	p.CFrame = AWAY
	for k, v in props do
		p[k] = v
	end
	p.Parent = into or box
	return p
end
-- bits of snow and sparks: little solid pieces, like the web game's
local PN, bits, bi = 170, {}, 0
for i = 1, PN do
	bits[i] = { l = 0, part = part({ Shape = if i % 3 == 0 then Enum.PartType.Block else Enum.PartType.Ball, Size = V(0.3, 0.3, 0.3) }) }
end
local WHITE = Color3.new(1, 1, 1)
function S.burst(p, n, sp, sz, cols, up, grav)
	n = math.ceil(n * 0.62)
	up, grav = up or 1, grav or 9
	for i = 1, n do
		bi = bi % PN + 1
		local q, a, u = bits[bi], rnd() * 6.283, rnd()
		q.x, q.y, q.z = p.X, p.Y, p.Z
		q.vx, q.vz, q.vy = math.cos(a) * sp * u, math.sin(a) * sp * u, rr(0.2, 1.1) * sp * up
		q.s, q.l, q.t, q.g, q.r = sz * rr(0.6, 1.4) * 1.5, rr(0.5, 1.1), 0, grav, rnd() * 6
		q.part.Color = if cols then hex(cols[(i - 1) % #cols + 1]) else WHITE
		q.part.Material = if cols then Enum.Material.Neon else Enum.Material.SmoothPlastic
	end
end
-- rings: flat ones lie on the snow, the others face the camera
local function circle(parent, px)
	local f = thing("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.86, 0.86), BackgroundTransparency = 1 }, parent)
	thing("UICorner", { CornerRadius = UDim.new(0.5, 0) }, f)
	return thing("UIStroke", { Thickness = px, Color = WHITE, Transparency = 1 }, f)
end
local flats, faces, fi, ci = {}, {}, 0, 0
for i = 1, 12 do
	local p = part({ Transparency = 1, Size = V(1, 0.05, 1) })
	local g = thing("SurfaceGui", { Face = Enum.NormalId.Top, CanvasSize = Vector2.new(256, 256), LightInfluence = 0, Adornee = p }, box)
	flats[i] = { p = p, s = circle(g, 17), id = 0 }
	local q = part({ Transparency = 1, Size = V(0.1, 0.1, 0.1) })
	local b = thing("BillboardGui", { Adornee = q, Size = UDim2.fromScale(1, 1), LightInfluence = 0, Enabled = false }, box)
	faces[i] = { p = q, b = b, s = circle(b, 7), id = 0 }
end
function S.shock(p, s, c, flat)
	local r
	if flat then
		fi = fi % 12 + 1
		r = flats[fi]
		r.p.CFrame = CFrame.new(V(p.X, math.max(p.Y, 0.06), p.Z) * U)
	else
		ci = ci % 12 + 1
		r = faces[ci]
		r.p.CFrame = CFrame.new(p * U)
		r.b.Enabled = true
	end
	r.id += 1
	local id = r.id
	r.s.Color = hex(c or WHITE)
	S.tw(0.45, function(t)
		if r.id ~= id then
			return
		end
		local d = (0.1 + s * t) * 2.2 * U
		if flat then
			r.p.Size = V(d, 0.05, d)
		else
			r.b.Size = UDim2.fromScale(d, d)
			r.s.Thickness = 3 + 7 * (1 - t)
		end
		r.s.Transparency = 0.1 + 0.9 * t
		if t >= 1 and not flat then
			r.b.Enabled = false
		end
	end, ez.out)
end
-- the comic star when something lands
local stars, si = {}, 0
for i = 1, 8 do
	local q = part({ Transparency = 1, Size = V(0.1, 0.1, 0.1) })
	local b = thing("BillboardGui", { Adornee = q, AlwaysOnTop = true, LightInfluence = 0, Enabled = false, Size = UDim2.fromScale(1, 1) }, box)
	local im = UI.fx(b, "star", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1) })
	stars[i] = { p = q, b = b, im = im, id = 0 }
end
function S.star(p, s, c)
	si = si % 8 + 1
	local g = stars[si]
	g.id += 1
	local id, r0 = g.id, rnd() * 90
	g.p.CFrame = CFrame.new(p * U)
	g.b.Enabled = true
	g.im.ImageColor3 = hex(c or "ffd24a")
	S.tw(0.26, function(t)
		if g.id ~= id then
			return
		end
		local d = s * 2.4 * U * (if t < 0.35 then ez.out(t / 0.35) else 1 - (t - 0.35) / 0.65 * 0.9)
		g.b.Size = UDim2.fromScale(d, d)
		g.im.Rotation = r0 + t * 28
		if t >= 1 then
			g.b.Enabled = false
		end
	end, ez.lin)
end
-- soft glows. kind can also be "rays" or "moon"
function S.glow(c, s, p, o, kind)
	local q = part({ Transparency = 1, Size = V(0.1, 0.1, 0.1), CFrame = CFrame.new(p * U) }, tmp)
	local b = thing("BillboardGui", { Adornee = q, LightInfluence = 0, Size = UDim2.fromScale(s * U, s * U) }, q)
	local im = UI.fx(b, kind or "glow", { Size = UDim2.fromScale(1, 1), ImageColor3 = hex(c) })
	local g = {}
	function g.pos(v)
		q.CFrame = CFrame.new(v * U)
	end
	function g.size(z)
		b.Size = UDim2.fromScale(math.max(0.01, z * U), math.max(0.01, z * U))
	end
	function g.op(z)
		im.ImageTransparency = 1 - math.clamp(z, 0, 1)
	end
	function g.turn(a)
		im.Rotation = a
	end
	function g.kill()
		q:Destroy()
	end
	g.op(o or 0.8)
	return g
end
-- a line of light across the picture, thin at both ends: slashes and cuts
function S.streak(c, p, rot, front)
	local q = part({ Transparency = 1, Size = V(0.1, 0.1, 0.1), CFrame = CFrame.new(p * U) }, tmp)
	local b = thing("BillboardGui", { Adornee = q, AlwaysOnTop = true, LightInfluence = 0, Size = UDim2.fromScale(1, 1), ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, q)
	local f = thing("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Rotation = rot, BackgroundColor3 = hex(c), BorderSizePixel = 0, ZIndex = if front then 2 else 1 }, b)
	thing("UICorner", { CornerRadius = UDim.new(0.5, 0) }, f)
	thing("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.1), NumberSequenceKeypoint.new(0.7, 0.1), NumberSequenceKeypoint.new(1, 1) }) }, f)
	local g = {}
	function g.size(l, w)
		b.Size = UDim2.fromScale(l * U, l * U)
		f.Size = UDim2.fromScale(1, math.max(0.002, w / math.max(l, 0.01)))
	end
	function g.op(o)
		f.BackgroundTransparency = 1 - o
	end
	function g.kill()
		q:Destroy()
	end
	g.size(0.01, 0.01)
	return g
end
-- a crescent cut: thick in the middle, a point at each end
function S.crescent(c, p, rot)
	local q = part({ Transparency = 1, Size = V(0.1, 0.1, 0.1), CFrame = CFrame.new(p * U) }, tmp)
	local b = thing("BillboardGui", { Adornee = q, AlwaysOnTop = true, LightInfluence = 0, Size = UDim2.fromScale(4 * U, 4 * U) }, q)
	local N, L, P = 22, {}, {}
	for i = 0, N do
		local t = i / N * 2 - 1
		local a = t * 1.25
		P[i] = { math.cos(a) * 1.5 - 1.5, math.sin(a) * 1.5, 0.23 * math.max(0, math.cos(t * math.pi / 2)) ^ 0.8 }
	end
	for i = 1, N do
		L[i] = thing("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = hex(c), BorderSizePixel = 0 }, b)
	end
	local g, cr, sr = {}, math.cos(rot), math.sin(rot)
	function g.set(sx, sy, o)
		-- four units across, so everything is a fraction of that
		local z = math.max(sx, sy, 0.05) * 4
		b.Size = UDim2.fromScale(z * U, z * U)
		for i, f in L do
			local A, B = P[i - 1], P[i]
			local x0, y0, x1, y1 = A[1] * sx, A[2] * sy, B[1] * sx, B[2] * sy
			local X0, Y0, X1, Y1 = x0 * cr - y0 * sr, x0 * sr + y0 * cr, x1 * cr - y1 * sr, x1 * sr + y1 * cr
			local d = math.sqrt((X1 - X0) ^ 2 + (Y1 - Y0) ^ 2)
			f.Position = UDim2.fromScale(0.5 + (X0 + X1) / 2 / z, 0.5 - (Y0 + Y1) / 2 / z)
			f.Size = UDim2.fromScale(d * 1.3 / z, math.max(0.002, (A[3] + B[3]) / 2 * sx / z))
			f.Rotation = -math.deg(math.atan2(Y1 - Y0, X1 - X0))
			f.BackgroundTransparency = 1 - o
		end
	end
	function g.kill()
		q:Destroy()
	end
	g.set(0.01, 0.01, 0)
	return g
end
-- a hoop of small pieces, for bandages and for the bands that hold somebody down
function S.hoop(r, thick, tall, c, neon, n)
	n = n or 20
	local L, g = {}, { k = 1 }
	for i = 1, n do
		L[i] = part({ Color = hex(c), Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic }, tmp)
	end
	-- k: how much of the ring is there yet
	function g.put(cf, s, k, zz)
		for i, x in L do
			local a = (i - 0.5) / n * math.pi * 2
			if (i - 0.5) / n <= (k or 1) then
				x.Size = V(r * 6.4 / n * 1.06, tall, thick) * s * U
				x.CFrame = CFrame.new(cf.Position * U) * cf.Rotation * CFrame.new(math.sin(a) * r * s * U, 0, math.cos(a) * r * s * U * (zz or 1)) * CFrame.Angles(0, a, 0)
			else
				x.CFrame = AWAY
			end
		end
	end
	function g.op(o)
		for _, x in L do
			x.Transparency = 1 - o
		end
	end
	function g.kill()
		for _, x in L do
			x:Destroy()
		end
	end
	return g
end
-- a plain block, for chains, cracks and streaks
function S.bit(c, size, cf, neon, shape)
	return part({ Color = hex(c), Size = size * U, CFrame = CFrame.new(cf.Position * U) * cf.Rotation, Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic, Shape = shape or Enum.PartType.Block }, tmp)
end
-- lightning: a jagged line that jumps to a new shape a few times and goes out
local segs, gi = {}, 0
for i = 1, 150 do
	segs[i] = part({ Material = Enum.Material.Neon, Size = V(0.1, 0.1, 0.1) })
end
local function jag(A, B, j, n)
	local P, k = { A, B }, (A - B).Magnitude * j
	for _ = 1, n do
		local Q = { P[1] }
		for q = 2, #P do
			local m = P[q - 1]:Lerp(P[q], 0.5 + rr(-0.12, 0.12)) + V(rr(-k, k), rr(-k, k), rr(-k, k)) * 0.6
			table.insert(Q, m)
			table.insert(Q, P[q])
		end
		P = Q
		k *= 0.55
	end
	return P
end
local function trace(P, w, col, used, tr)
	for i = 2, #P do
		gi = gi % #segs + 1
		local s, a, b = segs[gi], P[i - 1] * U, P[i] * U
		local d = (b - a).Magnitude
		if d > 0.01 then
			s.Color, s.Transparency, s.Size, s.CFrame = col, tr, V(w * U, w * U, d + w * U * 0.5), CFrame.lookAt((a + b) / 2, b)
			table.insert(used, s)
		end
	end
end
function S.bolt(A, B, o)
	o = o or {}
	local fA, fB = if type(A) == "function" then A else function() return A end, if type(B) == "function" then B else function() return B end
	local col, w = hex(o.c or "5b83ff"), o.w or 0.08
	S.go(function()
		for i = 1, o.n or 3 do
			local used, P = {}, jag(fA(), fB(), o.j or 0.1, 3)
			trace(P, w * 0.55, WHITE, used, 0)
			trace(P, w * 1.7, col, used, 0.45)
			for _ = 1, o.br or 0 do
				local k = rnd(2, math.max(2, #P - 2))
				local e = P[k] + (P[k] - P[k - 1]).Unit * rr(0.3, 1.1) + V(rr(-0.6, 0.6), rr(-0.7, 0.2), rr(-0.5, 0.5))
				trace(jag(P[k], e, 0.2, 1), w * 0.4, col, used, 0.15)
			end
			S.wait(o.t or 0.055)
			for _, s in used do
				s.CFrame = AWAY
			end
		end
	end)
end

-- ---- light. dusk() gives a function that fades the whole scene to a colour and back
local cc = Lighting:WaitForChild("ColorCorrection", 5) or Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
local air = Lighting:FindFirstChildOfClass("Atmosphere")
local L0, stormy = nil, 0
local STORM = { c = Color3.fromHex("5a6fae"), a = 0.62 }
local function base()
	L0 = L0 or { b = Lighting.Brightness, a = Lighting.Ambient, o = Lighting.OutdoorAmbient, c = air.Color, d = air.Decay, n = air.Density, h = air.Haze, g = air.Glare }
	local k, C = stormy * STORM.a, STORM.c
	if k == 0 then
		return L0
	end
	return { b = L0.b * (1 - 0.5 * k), a = L0.a:Lerp(C, k), o = L0.o:Lerp(C, k), c = L0.c:Lerp(C, k), d = L0.d:Lerp(C, k), n = lerp(L0.n, 0.42, k), h = lerp(L0.h, 2.6, k), g = 0 }
end
-- sudden death: the evening turns cold and blue
function S.storm(on, now)
	local a = stormy
	if now then
		stormy = if on then 1 else 0
		return S.day()
	end
	if a ~= (if on then 1 else 0) then
		S.tw(1.6, function(t)
			stormy = lerp(a, if on then 1 else 0, t)
			S.day()
		end)
	end
end
-- the night sky of a cutscene: big flat walls far away, and one soft light beside the camera so faces never go black
local walls = {}
for i, q in { { 0, 40, -150, 0 }, { 0, 40, 150, 0 }, { -150, 40, 0, 1 }, { 150, 40, 0, 1 } } do
	walls[i] = part({ Transparency = 1, Material = Enum.Material.Neon, Size = if q[4] == 0 then V(320, 420, 1) else V(1, 420, 320), CFrame = CFrame.new(q[1], q[2], q[3]) })
end
walls[5] = part({ Transparency = 1, Material = Enum.Material.Neon, Size = V(320, 1, 320), CFrame = CFrame.new(0, 249, 0) })
local key = part({ Transparency = 1, Size = V(0.1, 0.1, 0.1) })
local lamp = thing("PointLight", { Range = 34, Brightness = 0, Color = Color3.fromRGB(255, 236, 214), Shadows = false }, key)
S.key = key
function S.dusk(col, sun, amb)
	local C = hex(col)
	local z = base()
	return function(t)
		Lighting.Brightness = lerp(z.b, z.b * sun, t)
		Lighting.Ambient, Lighting.OutdoorAmbient = z.a:Lerp(C:Lerp(z.a, amb), t), z.o:Lerp(C:Lerp(z.o, amb), t)
		air.Color, air.Decay, air.Density, air.Haze, air.Glare = z.c:Lerp(C, t), z.d:Lerp(C, t), lerp(z.n, 0.2, t), lerp(z.h, 1, t), lerp(z.g, 0, t)
		cc.TintColor = WHITE:Lerp(C:Lerp(WHITE, 0.86), t)
		lamp.Brightness = 1.5 * t
		for _, w in walls do
			w.Color = Color3.new(math.min(1, C.R * 1.5 + 0.02), math.min(1, C.G * 1.5 + 0.02), math.min(1, C.B * 1.5 + 0.03))
			-- only once it's properly dark, so a half dark arena keeps its sky
			w.Transparency = if t < 0.6 then 1 else 1 - math.min(1, (t - 0.6) / 0.3)
		end
	end
end
function S.day()
	-- the light as it should be when nothing special is going on
	S.dusk("000000", 1, 1)(0)
	cc.Brightness = 0
end
function S.flash(k)
	S.tw(0.2, function(t)
		cc.Brightness = if t >= 1 then 0 else 0.34 * k * (1 - t)
	end, ez.lin)
end

-- ---- camera
local cam = workspace.CurrentCamera
S.fov = 34
S.goal = { p = V(0, 2, 9), l = V(0, 1, 0), off = 0 }
S.view = { p = V(0, 2, 9), l = V(0, 1, 0), off = 0 }
S.cineK = 0
local shake, punch, foc = 0, 0, { p = V(0, 0, 0), k = 0 }
function S.kick(k)
	shake = math.max(shake, k * 0.62)
end
function S.stop(ms)
	S.freeze = math.max(S.freeze, ms / 1000)
end
function S.punch(k)
	punch = math.max(punch, k)
end
function S.focus(p, k, d)
	foc.p = p
	local a = foc.k
	S.tw(0.22, function(t)
		foc.k = lerp(a, k, t)
	end, ez.out)
	S.after(0.22 + d, function()
		local b = foc.k
		S.tw(0.55, function(t)
			foc.k = lerp(b, 0, t)
		end)
	end)
end
function S.cut(p, l, k, snap, off)
	S.cineK = k or 0
	S.goal.p, S.goal.l, S.goal.off = p, l, off or 0
	if snap then
		S.view.p, S.view.l, S.view.off = p, l, off or 0
	end
end
function S.size()
	local v = cam.ViewportSize
	S.W, S.H, S.wide = v.X, v.Y, v.X > v.Y
end
-- the arena shot: as close as it can be with everybody in the picture
function S.fit()
	local a = S.W / S.H
	local pit = if a < 0.8 then 0.72 elseif a < 1.4 then 0.6 else 0.5
	local pts = {}
	for _, v in S.avs do
		for _, x in { -0.95, 0.95 } do
			for _, y in { 0, 2.75 } do
				table.insert(pts, V(v.home.X + x * v.s, y * v.s, v.home.Z))
			end
		end
	end
	local H, f = S.H - S.top - S.bottom, 1 / math.tan(math.rad(S.fov) / 2)
	local d, mid, pos = 9, S.H / 2, V(0, 5, 9)
	while d < 48 do
		pos = V(0, math.sin(pit) * d + 0.7, math.cos(pit) * d)
		local cf = CFrame.lookAt(pos, V(0, 0.7, 0))
		local x0, x1, y0, y1 = 1e9, -1e9, 1e9, -1e9
		for _, p in pts do
			local q = cf:PointToObjectSpace(p)
			local x, y = (q.X / -q.Z * f / a + 1) / 2 * S.W, (1 - q.Y / -q.Z * f) / 2 * S.H
			x0, x1, y0, y1 = math.min(x0, x), math.max(x1, x), math.min(y0, y), math.max(y1, y)
		end
		mid = (y0 + y1) / 2
		if x0 >= 4 and x1 <= S.W - 4 and y1 - y0 <= H then
			break
		end
		d += 0.25
	end
	S.goal.p, S.goal.l, S.goal.off = pos, V(0, 0.7, 0), mid - (S.top + H / 2)
end
-- back to the arena, at once
function S.arena(snap)
	S.fit()
	S.cineK = 0
	if snap then
		S.view.p, S.view.l, S.view.off = S.goal.p, S.goal.l, S.goal.off
	end
end

S.rate = 1
S.onStep = function() end
local function step(raw)
	raw = math.min(raw, 0.05)
	local dt = raw * S.scale * S.rate
	if S.freeze > 0 then
		S.freeze -= raw
		dt = 0
	end
	S.now += dt
	if dt > 0 then
		for _, w in table.clone(tws) do
			w.t += dt
			local t = math.min(1, w.t / w.d)
			if t >= 1 then
				local k = table.find(tws, w)
				if k then
					table.remove(tws, k)
				end
				w.done = true
				w.f(1)
			else
				local v = w.e(t)
				w.f(if v == 1 then 0.9999 else v)
			end
		end
	end
	S.onStep(dt)
	local ps, cs = {}, {}
	for _, q in bits do
		if q.l > 0 then
			q.t += dt
			q.vy -= q.g * dt
			q.x += q.vx * dt
			q.y += q.vy * dt
			q.z += q.vz * dt
			if q.y < 0.03 then
				q.y, q.vy, q.vx, q.vz = 0.03, 0, q.vx * 0.8, q.vz * 0.8
			end
			local s = q.s * math.max(0, 1 - q.t / q.l) * U
			table.insert(ps, q.part)
			if q.t >= q.l then
				q.l = 0
				table.insert(cs, AWAY)
			else
				q.part.Size = V(s, s, s)
				table.insert(cs, CFrame.new(q.x * U, q.y * U, q.z * U) * CFrame.Angles(q.r + q.t * 6, q.r, q.t * 4))
			end
		end
	end
	if #ps > 0 then
		workspace:BulkMoveTo(ps, cs, Enum.BulkMoveMode.FireCFrameChanged)
	end
	-- the camera eases to its goal, leans in on whatever matters, and shakes
	local k, g, v = 1 - math.exp(-raw * (if S.cineK > 0 then S.cineK else 3.6)), S.goal, S.view
	v.p, v.l, v.off = v.p:Lerp(g.p, k), v.l:Lerp(g.l, k), lerp(v.off, g.off, k)
	shake *= math.exp(-raw * 7)
	punch *= math.exp(-raw * 8)
	local z, pos, look = foc.k + punch * 0.035, v.p, v.l
	if z > 0.001 then
		local c = if foc.k > 0.02 then foc.p else v.l
		pos = pos:Lerp(c, z)
		look = c:Lerp(v.l, 1 - math.min(1, foc.k * 1.7))
	end
	cam.CameraType, cam.FieldOfView = Enum.CameraType.Scriptable, S.fov
	local cf = CFrame.lookAt(pos * U, look * U) * CFrame.new(rr(-1, 1) * shake * U, rr(-1, 1) * shake * U, 0)
	key.CFrame = cf * CFrame.new(-4, 5, 1)
	cam.CFrame = cf * CFrame.Angles(-math.atan(v.off * 2 * math.tan(math.rad(S.fov) / 2) / S.H), 0, 0)
end
Run:BindToRenderStep("Snowball", Enum.RenderPriority.Camera.Value, step)

function S.clear()
	local me = coroutine.running()
	local mine = threads[me]
	for th in threads do
		if th ~= me and coroutine.status(th) ~= "dead" then
			pcall(task.cancel, th)
		end
	end
	threads, tws = { [me] = mine }, {}
	S.scale, S.freeze, S.cineK, S.rate = 1, 0, 0, 1
	shake, punch, foc.k = 0, 0, 0
	S.day()
	for _, q in bits do
		q.l = 0
		q.part.CFrame = AWAY
	end
	for _, s in segs do
		s.CFrame = AWAY
	end
	for _, r in faces do
		r.b.Enabled = false
	end
	for _, r in flats do
		r.s.Transparency = 1
	end
	for _, g in stars do
		g.b.Enabled = false
	end
	tmp:ClearAllChildren()
end
return S
