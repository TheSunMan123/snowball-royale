-- the show after every round, in the same order and with the same timing as the web game (world.js, rider.js, storm.js, taiga.js, crown.js).
-- cb(kind, data) lets the screens react at the right moment
local S = require(script.Parent.Stage)
local Avatar = require(script.Parent.Avatar)
local World = require(script.Parent.World)
local Goals = require(script.Parent.Goals)
local U = World.U
local V, rnd, sin, cos, pi = Vector3.new, math.random, math.sin, math.cos, math.pi
local ez, rr, lerp, go, wait, after, tw, to = S.ez, S.rr, S.lerp, S.go, S.wait, S.after, S.tw, S.to
local burst, shock, star, glow, bolt, kick, flash, look = S.burst, S.shock, S.star, S.glow, S.bolt, S.kick, S.flash, S.cut
local lerpA, yawTo = Avatar.lerpA, Avatar.yawTo
local W = { busy = 0, gift = nil }
local avs = S.avs
local stage

local GOLD, ICE, PURP = { "ffd76a", "ffffff", "ffb03a" }, { "bdf1ff", "ffffff", "6fd8ff" }, { "b46bff", "ffffff", "9fe4ff" }
local FIRE, STORM, RED = { "ff7a16", "ffd65a", "c2290f" }, { "6f92ff", "ffffff", "2446d8" }, { "ff2438", "ff7a3a", "ffffff" }

-- the rules come from JavaScript, where 0 and "" mean no
local function T(v)
	return v ~= nil and v ~= false and v ~= 0 and v ~= ""
end
local function by(id)
	for _, a in avs do
		if a.id == id then
			return a
		end
	end
	return nil
end
W.by = by
local function flat(v, y)
	return V(v.X, y or 0, v.Z)
end
local function head(a)
	return a:head()
end
local function ground(a)
	return V(a.home.X, 0.1, a.home.Z)
end
local function dirTo(a, b)
	return flat(b.home - a.home).Unit
end
-- how far to turn to face somebody
local function face(a, v)
	return lerpA(0, yawTo(a.home, v.home) - a.yaw, 1)
end
local function full(a)
	return math.min(6, a.ammo + 1)
end
local function times(n, gap, fn)
	for i = 0, n - 1 do
		after(i * gap, function()
			fn(i)
		end)
	end
end
-- keeps doing something small until told to stop
local function keep(gap, fn)
	local on = true
	go(function()
		while on do
			fn()
			wait(gap)
		end
	end)
	return function()
		on = false
	end
end
local function crackle(a, r)
	r = r or 0.7
	local s = a.s
	local c = V(a.pos.X, 1.15 * s + a.drop, a.pos.Z)
	local function q()
		return c + V(rr(-r, r), rr(-0.35, 0.5), rr(0.1, 0.5)) * s
	end
	bolt(q(), q(), { w = 0.026 * s, j = 0.2, n = 3, br = 1, t = 0.04 })
end
local function redBolt(p, q, w, d, forks)
	bolt(p, q, { c = "ff2438", w = w, j = 0.13, n = math.max(2, math.floor((d or 0.32) / 0.045)), t = 0.045, br = math.min(5, forks or 3) })
end
local function redArcs(v, n)
	times(n or 5, 0.05, function()
		local t, h, r = rr(0, 6.28), rr(0.2, 1.7) * v.s, 0.55 * v.s
		redBolt(V(v.pos.X + cos(t) * r, h, v.pos.Z + 0.35 * v.s), V(v.pos.X + cos(t + 2) * r, h + rr(-0.6, 0.6) * v.s, v.pos.Z + 0.4 * v.s), 0.018, 0.16, 1)
	end)
end
-- one big thing on screen at a time: calm waits until the last pop-up is gone
local function calm()
	while S.now < W.busy do
		wait(0.05)
	end
end
local function arena()
	S.arena(true)
end
-- only these characters on stage. nil brings everybody back
local function only(L)
	for _, x in avs do
		x:show(L == nil or table.find(L, x) ~= nil)
		x.extra = L == nil and not x.away
	end
	if W.gift then
		W.gift.hide(L ~= nil)
	end
	if W.beam then
		W.beam.op(if L then 0 else 0.28)
	end
	World.town(L == nil)
end
W.only = only
local function away(p)
	-- toward the camera from a point, so a flash sits in front of whatever it hits
	return (S.view.p - p).Unit
end
local fire

-- ---- a snowball in the air
local function fly(from, goal, g, d, zp, who)
	local rad = if g then 0.55 elseif zp then 0.27 else 0.2
	local b = Avatar.prop("snowball", rad * 2, if zp then "9fb6ff" else nil)
	local skin = if zp or not who then nil else who.skin
	if skin then
		b.part.TextureID = ""
		b.part.Material = if skin.glow then Enum.Material.Neon else Enum.Material.SmoothPlastic
		b.part.Color = Goals.ballColour(skin, S.now)
	end
	local t0, t1 = Instance.new("Attachment"), Instance.new("Attachment")
	t0.Position, t1.Position, t0.Parent, t1.Parent = V(0, rad * 0.8 * U, 0), V(0, -rad * 0.8 * U, 0), b.part, b.part
	local tr = Instance.new("Trail")
	tr.Attachment0, tr.Attachment1, tr.Lifetime, tr.FaceCamera, tr.LightInfluence, tr.MinLength = t0, t1, 0.17, true, 0, 0.05
	tr.Color, tr.Transparency = ColorSequence.new(if zp then Color3.fromHex("4a6cff") elseif skin then Color3.fromHex(skin.t) else Color3.new(1, 1, 1)), NumberSequence.new(if skin then 0.1 else 0.35, 1)
	tr.WidthScale = NumberSequence.new(1, 0.1)
	tr.Parent = b.part
	local lz = if zp then glow("2f55ff", 1.5, from, 0.8) else nil
	local h = (if g then 1.3 else 0.85) + (from - goal).Magnitude * 0.12
	local function at(t)
		return from:Lerp(goal, t) + V(0, sin(t * pi) * h, 0)
	end
	local last, zl = 0, -1
	tw(d, function(t)
		local p = at(t)
		b.put(CFrame.lookAt(p, at(math.min(1.02, t + 0.03)) + V(0, 0.0001, 0)) * CFrame.Angles(0, 0, t * 9))
		if skin and skin.spin then
			b.part.Color = Goals.ballColour(skin, S.now)
			tr.Color = ColorSequence.new(b.part.Color)
		end
		if lz then
			lz.pos(p)
			lz.size(1.35 + sin(S.now * 46) * 0.3)
			if S.now - zl > 0.035 then
				zl = S.now
				local a = rnd() * 6.28
				for i = 0, 1 do
					local k = a + i * 3
					bolt(p, p + V(cos(k), sin(k), rr(-0.4, 0.4)) * rr(0.4, 0.62), { w = 0.045, j = 0.3, n = 1, t = 0.035 })
				end
			end
		end
		if t - last > 0.13 then
			last = t
			burst(p, if g then 4 else 1, 0.5, if g then 0.1 else 0.05, if skin then { skin.c, skin.t } else nil, 0.3, 3)
		end
	end, ez.lin)()
	b.hide(true)
	if lz then
		lz.kill()
	end
	after(0.2, b.kill)
end

-- somebody gets hit: snow, a star, a jolt of the camera, and they rock back
local shieldFx
local function hitFx(a, g, h, c, z)
	if (a.hsh or 0) > 0 then
		a.hsh -= 1
		kick(0.2)
		S.stop(60)
		return h()
	end
	local p = head(a) + V(0, 0, 0.2)
	burst(p, if g then 54 else 26, if g then 6 else 4, if g then 0.2 else 0.13)
	shock(p, if g then 2.8 else 1.7)
	star(p + away(p) * 0.8, (if g then 1.5 else 0.95) * (z or 1), c or (if g then "ff8a3c" else "ffd24a"))
	kick(if g then 0.3 else 0.12)
	S.stop(if g then 95 else 55)
	S.punch(if g then 1 else 0.5)
	a.splatK, a.shutT = 1, S.now + 1
	a.p.sway = 1
	go(function()
		to(a.p, { lean = if g then -0.8 else -0.55, sq = 0.3 }, 0.07, ez.out)()
		to(a.p, { lean = 0.12, sq = -0.12 }, 0.16)()
		to(a.p, { lean = 0, sq = 0 }, 0.34, ez.back)
	end)
	tw(0.7, function(t)
		a.p.sway = 1 - t
	end)
	after(1, function()
		tw(0.15, function(t)
			a.splatK = 1 - t
		end)
	end)
	h()
end
local function freezeFx(a, cb)
	tw(0.3, function(t)
		a.iceK = math.max(0.01, t)
	end, ez.back)
	burst(head(a), 34, 4, 0.13, { "bdeeff", "ffffff" })
	shock(head(a), 2, "7fdcff")
	kick(0.12)
	cb("froze", { to = a.id })
end
local function fortHolds(v, low)
	go(function()
		to(v, { fort = low or 0.72 }, 0.06)()
		to(v, { fort = 1 }, 0.22)
	end)
end
local function mirrorOff(v)
	if v.shK > 0.02 then
		tw(0.12, function(t)
			v.shK = 1 - t
		end)
	end
end

-- ---- Night eyes: his head turns all the way round, sweeping a beam over everyone
local function gaze(a, cb)
	if not a or a.dead then
		return
	end
	cb("sfx", "hoot")
	S.focus(head(a), 0.18, 1.3)
	to(a.p, { sq = 0.13, lean = 0.08, aR = -0.5, aL = -0.5 }, 0.2, ez.back)
	wait(0.18)
	local e = head(a) + V(0, 0.1 * a.s, 0)
	burst(e, 16, 2.4, 0.08, { "ffb21c", "fff3c4" })
	shock(e, 1.5, "ffc23a")
	local A, B = S.bit("ffb21c", V(0.1, 0.1, 0.1), CFrame.new(e), true), S.bit("ffb21c", V(0.1, 0.1, 0.1), CFrame.new(e), true)
	A.Transparency, B.Transparency = 1, 1
	local b = Instance.new("Beam")
	local a0, a1 = Instance.new("Attachment", A), Instance.new("Attachment", B)
	b.Attachment0, b.Attachment1, b.FaceCamera, b.LightInfluence, b.LightEmission = a0, a1, true, 0, 0.6
	b.Color, b.Transparency, b.Segments = ColorSequence.new(Color3.fromHex("ffb21c")), NumberSequence.new(0.35, 1), 4
	b.Parent = A
	local far, others, hit = 0, {}, {}
	for _, v in avs do
		if v ~= a then
			far = math.max(far, (v.home - a.home).Magnitude)
			if not v.dead then
				table.insert(others, { v, (yawTo(a.home, v.home) - a.yaw) % (pi * 2) })
			end
		end
	end
	far += 0.8
	tw(1.35, function(t)
		local q = t * pi * 2
		local y = a.yaw + q
		a.p.owl = q
		local D = V(sin(y), -0.16, cos(y)).Unit
		local k = math.min(1, t * 8, (1 - t) * 8)
		A.CFrame, B.CFrame = CFrame.new((e + D * 0.3 * a.s) * U), CFrame.new((e + D * (0.3 + far * k)) * U)
		b.Width0, b.Width1 = 0.15 * U, 1.6 * k * U
		for _, o in others do
			if q >= o[2] and not hit[o[1]] then
				hit[o[1]] = true
				shock(flat(o[1].home, 0.09), 1.7 * o[1].s, "ffc23a", true)
				cb("sfx", "tick")
			end
		end
	end, function(t)
		return if t < 0.5 then 2 * t * t else 1 - (-2 * t + 2) ^ 2 / 2
	end)()
	a.p.owl = 0
	A:Destroy()
	B:Destroy()
	to(a.p, { sq = 0, lean = 0, aR = 0, aL = 0 }, 0.25, ez.back)
end
function W.gaze(id, cb)
	go(gaze, by(id), cb)
end

-- ---- presents
local function giftOff()
	if W.gift then
		W.gift.kill()
		W.beam.kill()
		W.gift, W.beam = nil, nil
	end
end
W.giftOff = giftOff
function W.dropGift()
	giftOff()
	local g = Avatar.prop("gift", 1)
	W.gift, W.beam = g, glow("ffd98a", 4.2, V(0, 1, 0), 0)
	g.y, g.r, g.q, g.k = 9, 0, V(1, 1, 1), 1
	go(function()
		tw(0.75, function(t)
			g.y, g.r = 9 * (1 - t), t * 5
			if W.beam then
				W.beam.op(0.28 * t)
			end
		end, ez["in"])()
		burst(V(0, 0.2, 0), 26, 3.2, 0.13)
		shock(V(0, 0.1, 0), 2.4, "ffe9b8", true)
		kick(0.12)
	end)
end
-- a small present that belongs to one power
local function present(c)
	return Avatar.prop("gift", 0.8, c)
end

-- ---- the Naughty list: a close-up, the list, a leap, then chains out of the ground
local function chain(s, e)
	local d = (e - s).Magnitude
	local n, L = math.clamp(math.floor(d / 0.24 + 0.5), 4, 26), {}
	for i = 0, n - 1 do
		local u = (i + 0.5) / n
		local p = s:Lerp(e, u) + V(0, sin(u * pi) * 0.55, 0)
		local u2 = math.min(1, u + 0.03)
		local q = s:Lerp(e, u2) + V(0, sin(u2 * pi) * 0.55, 0)
		local x = S.bit(if i % 2 == 0 then "6d7488" else "565c70", V(0.17, 0.07, 0.27), CFrame.lookAt(p, q + V(0, 0, 0.0001)) * CFrame.Angles(0, 0, if i % 2 == 0 then 0 else pi / 2))
		x.Transparency = 1
		L[i + 1] = x
	end
	local g = {}
	function g.grow(t)
		for i, x in L do
			x.Transparency = if (i - 1) / n < t then 0 else 1
		end
	end
	function g.shake(k)
		for i, x in L do
			x.CFrame += V(0, sin(S.now * 60 + i) * k * U, 0)
		end
	end
	function g.kill()
		for _, x in L do
			x:Destroy()
		end
	end
	return g
end
local function cracks(p)
	local L = {}
	local N = 11
	for i = 0, N - 1 do
		local a, x, z = i / N * 6.283 + rr(-0.15, 0.15), 0, 0
		local len = rr(3.4, 6.4) / 5
		for j = 0, 4 do
			local b = a + rr(-0.4, 0.4)
			local w = 0.16 * (1 - j / 5)
			local o = V(p.X + x + cos(b) * len / 2, 0, p.Z + z + sin(b) * len / 2)
			for k = 1, 2 do
				local q = S.bit(if k == 1 then "050307" else "ff3a1a", V(w * (if k == 1 then 2.3 else 1), 0.02, len * 1.05), CFrame.lookAt(flat(o, if k == 1 then 0.04 else 0.055), flat(o, if k == 1 then 0.04 else 0.055) + V(cos(b), 0, sin(b))), k == 2)
				table.insert(L, { q, j / 5 })
				q.Transparency = 1
			end
			x += cos(b) * len
			z += sin(b) * len
		end
	end
	tw(0.3, function(t)
		for _, q in L do
			q[1].Transparency = if t > q[2] then 0 else 1
		end
	end, ez.out)
	after(1.7, function()
		tw(0.6, function(t)
			for _, q in L do
				q[1].Transparency = t
				if t >= 1 then
					q[1]:Destroy()
				end
			end
		end)
	end)
end
local function wrath(e, cb, short, slide)
	local a = by(e.by)
	local s, yaw, H, wide = a.s, a.yaw + a.p.turn, a.home, S.wide
	local f = V(sin(yaw), 0, cos(yaw))
	local r = V(f.Z, 0, -f.X)
	local function at(u, v, y)
		return V(H.X, 0, H.Z) + (f * u + r * v + V(0, y, 0)) * s
	end
	local function cut(p, l, k, snap)
		look(p, l, k, snap, if wide then 0 else S.H * 0.1)
	end
	local light = S.dusk("120a18", 0.1, 0.25)
	only({ a })
	cb("film", { t = "Naughty list", list = if short then nil else e.out, k = "wrath" })
	cb("sfx", "bell")
	light(1)
	fire.Part.CFrame = CFrame.new(at(1.3, 0.2, 0.5) * U)
	tw(0.6, function(t)
		fire.Brightness = 3 * t
	end)
	local far = if wide then 1 else 1.45
	cut(at(5.4 * far, 1.5, 0.7), at(0, 0, 1.25), 3, true)
	cut(at(3.3 * far, -0.5, 0.75), at(0, 0, 1.42), 1.5)
	local eyes = {}
	for _, x in { -1, 1 } do
		local g = glow("ff3a1a", 0.1, at(0.52, x * 0.175, 1.38), 1)
		tw(0.5, function(t)
			g.size(0.1 + 0.6 * s * t)
		end)
		table.insert(eyes, g)
	end
	a:style("plant", 9)
	to(a.p, { lean = 0.12, aR = -1.15, aL = -0.5, sq = -0.05 }, 0.5, ez.back)
	local stop = keep(0.05, function()
		burst(at(rr(-0.6, 1), rr(-1, 1), 0.05), 2, 0.5, 0.075, { "ff7a1a", "ffc62e" }, 5, -0.8)
	end)
	wait(if short then 0.35 else 0.95)
	if not short then
		local gap = math.min(0.24, 1.3 / #e.out)
		for i in e.out do
			cb("strike", i)
			a:style("lift", 24)
			after(0.09, function()
				if a.st == "lift" then
					a:style("plant", 34)
				end
			end)
			cb("sfx", "slash")
			kick(0.1)
			wait(gap)
		end
	end
	cb("sfx", "roar")
	a:style("raise", 14)
	to(a.p, { lean = -0.35, aR = -2.7, aL = -2.6, sq = -0.12 }, 0.22, ez.back)
	a.p.sway = 0.5
	kick(0.3)
	wait(if short then 0.35 else 0.6)
	a.p.sway = 0
	cb("listoff")
	stop()
	for _, g in eyes do
		g.kill()
	end
	cut(at(4.3 * far, 1.1, 0.4), at(0, 0, 1.7), 7, true)
	S.goal.l = at(0, 0, 2.8)
	to(a.p, { sq = 0.3, lean = 0.2, aR = 0.4, aL = 0.4 }, 0.16)
	wait(0.18)
	cb("sfx", "whoosh")
	to(a.p, { sq = -0.22, lean = -0.25, aR = -3, aL = -3 }, 0.16)
	a:style("back", 16)
	burst(at(0, 0, 0.1), 40, 5, 0.18)
	tw(0.4, function(t)
		a.drop = 5 * t
	end, ez.out)()
	fire.Part.CFrame = CFrame.new(at(1.4, 1.3, 1.2) * U)
	cut(at(3.1 * far, 3.6 * far, 0.75), at(0.75, 0, 1.05), 6, true)
	wait(0.24)
	a:style("smash", 22)
	to(a.p, { aR = -1.25, aL = -1.25, lean = 0.42 }, 0.17, ez["in"])
	tw(0.15, function(t)
		a.drop = 5 * (1 - t)
	end, ez["in"])()
	a.drop = 0
	a:style("smash", 60)
	S.goal.p, S.goal.l = at(2.6 * far, 3 * far, 0.6), at(1, 0, 0.75)
	go(function()
		to(a.p, { sq = 0.34 }, 0.05)()
		to(a.p, { sq = 0.06 }, 0.3, ez.back)
	end)
	cb("sfx", "ko")
	cb("sfx", "big")
	kick(1)
	S.stop(130)
	local g0 = flat(at(1.75, 0.08, 0), 0.12)
	cracks(g0)
	star(flat(g0, 0.5), 1.5, "ff3a1a")
	burst(g0, 46, 8, 0.2, { "3a0a14", "1c0a12" })
	burst(g0, 110, 9, 0.22)
	burst(g0, 50, 7, 0.15, { "ff7a1a", "ffc62e" })
	times(4, 0.07, function(i)
		shock(g0, 4 + i * 3, ({ "ffc62e", "ff5a1a", "ffffff", "ff5a1a" })[i + 1], true)
	end)
	fire.Part.CFrame = CFrame.new(flat(g0, 1.3) * U)
	fire.Brightness = 4
	wait(0.55)
	only(nil)
	arena()
	S.cineK = 5
	cb("filmoff")
	kick(0.4)
	wait(0.22)
	for _, o in e.out do
		if o[2] == "dodge" then
			after(0.25, slide)
			break
		end
	end
	cb("sfx", "chain")
	local cs = {}
	for _, o in e.out do
		local v, res = by(o[1]), o[2]
		local d = flat(v.home - H).Unit
		local p0, p1 = flat(g0, 0.1), V(v.pos.X, 0.85 * v.s, v.pos.Z)
		if res == "block" then
			p1 = flat(p1 - d * 1.05 * v.s, 0.6)
		end
		local c = chain(p0, p1)
		local q = { v = v, c = c, res = res, d = d, n = o[3] }
		table.insert(cs, q)
		go(function()
			tw(0.3, c.grow, ez["in"])()
			if res == "dodge" then
				return
			elseif res == "nice" then
				burst(p1, 34, 4, 0.12, GOLD)
				times(2, 0.1, function(i)
					shock(p1, 1.8 + i, "ffe08a")
				end)
				cb("nice", { to = v.id })
			elseif res == "block" then
				burst(p1, 22, 4, 0.11, { "ffc62e", "ffffff", "cfe0ff" })
				shock(p1, 1.5, "cfe0ff")
				fortHolds(v)
				cb("block", { to = v.id })
			else
				q.w = S.hoop(0.6, 0.16, 0.14, "6d7488", false, 14)
				q.w.put(CFrame.new(p1.X, 0.72 * v.s, p1.Z) * CFrame.Angles(0.07, 0, 0.12), v.s)
				burst(p1, 10, 2.5, 0.09, { "ffc62e", "ffffff" })
			end
		end)
	end
	wait(0.42)
	tw(0.34, function()
		for _, o in cs do
			o.c.shake(0.02)
		end
	end)
	wait(0.36)
	S.scale = 0.45
	to(a.p, { aR = -2.7, aL = -2.2, lean = -0.35, sq = -0.1 }, 0.13, ez.out)
	a:style("back", 22)
	cb("sfx", "chain")
	for _, o in cs do
		if o.res == "dodge" then
			cb("dodge", { to = o.v.id })
		elseif o.res ~= "block" and o.res ~= "nice" then
			local P = o.v.pos
			local Q = P - o.d * 0.75
			go(function()
				tw(0.12, function(t)
					o.v.pos = P:Lerp(Q, t)
				end, ez.out)()
				wait(0.25)
				tw(0.35, function(t)
					o.v.pos = Q:Lerp(P, t)
				end)
			end)
			hitFx(o.v, true, function()
				cb("hit", { id = o.v.id, n = o.n, by = a.id })
			end)
		end
	end
	wait(0.3)
	S.scale = 1
	for _, o in cs do
		o.c.kill()
		if o.w then
			burst(V(o.v.pos.X, 0.72 * o.v.s, o.v.pos.Z), 14, 3.5, 0.1, { "8a92a8", "ffc62e" })
			o.w.kill()
		end
	end
	if T(e.heal) then
		times(3, 0.1, function(i)
			shock(g0, 1.8 + i * 0.7, "ffc62e", true)
		end)
		cb("heal", e)
	end
	local f0 = fire.Brightness
	tw(0.7, function(t)
		light(1 - t)
		fire.Brightness = f0 * (1 - t)
	end)
	a:style(nil)
	to(a.p, { lean = 0, aR = 0, aL = 0, sq = 0 }, 0.4)
	wait(0.75)
	S.cineK = 0
end

-- ---- Feeding frenzy: under the ice, a wake across the snow, and up jaws first. Then again for the next one
local function frenzy(e, cb)
	local a = by(e.by)
	local P0, s, ice = a.home, a.s, { "bfe9ff", "ffffff", "8fd4f5" }
	local from = P0
	to(a.p, { turn = face(a, by(e.to)), sq = 0.2, lean = 0.12 }, 0.2)
	wait(0.24)
	cb("sfx", "whoosh")
	to(a.p, { hop = 0.55, lean = 0.9, sq = -0.12, aR = 0.7, aL = 0.7 }, 0.16, ez.out)
	wait(0.17)
	to(a.p, { hop = 0, sink = -1.35, lean = 1.1 }, 0.16, ez["in"])
	wait(0.15)
	local function hole(p)
		local g = flat(p, 0.12)
		burst(g, 44, 5, 0.18)
		burst(g, 20, 4, 0.12, ice)
		shock(g, 2.3, "bfe9ff", true)
		cb("sfx", "shatter")
	end
	hole(P0)
	kick(0.16)
	a.extra = false
	wait(0.16)
	a:show(false)
	for i, o in e.out do
		local v, res, n = by(o[1]), o[2], o[3]
		local T0 = v.home
		local UU = flat(workspace.CurrentCamera.CFrame.RightVector).Unit
		local N0 = V(-UU.Z, 0, UU.X)
		local near = if N0:Dot(S.view.p - T0) > 0 then 1 else -1
		local function at3(q)
			return T0 + UU * q * 1.06 * v.s + N0 * near * 0.62
		end
		local function room(q)
			local m = 9
			for _, x in avs do
				if x ~= a and x ~= v and not x.dead then
					m = math.min(m, (x.home - at3(q)).Magnitude)
				end
			end
			return m
		end
		local tx = T0:Dot(UU)
		local sg = if math.abs(tx) > 0.5 then -math.sign(tx) elseif room(1) > room(-1) + 0.2 then 1 else -1
		local spot = at3(sg)
		-- the wake: humps of snow rise and fall along the line
		local A, D = from, (spot - from).Magnitude
		local n2, t2 = math.max(4, math.floor(D / 0.36 + 0.5)), math.min(0.55, 0.2 + D * 0.05)
		cb("sfx", "crunch")
		for k = 0, n2 - 1 do
			local q = (k + 0.5) / n2
			local p = A:Lerp(spot, q)
			after(t2 * q, function()
				local m = Avatar.prop("mound", 0.01)
				burst(flat(p, 0.15), 3, 2, 0.09, if k % 2 == 1 then ice else nil)
				tw(0.5, function(t)
					local h = sin(math.min(1, t * 1.25) * pi)
					m.put(CFrame.new(p.X, -0.1, p.Z), 0.42 * s * h + 0.01)
					if t >= 1 then
						m.kill()
					end
				end, ez.lin)
			end)
		end
		if i == 1 then
			S.focus(head(v), 0.2, 0.9)
		end
		wait(t2 + 0.05)
		-- up through the ice, jaws wide, then shut
		a:show(true)
		a.run, a.pos = spot, spot
		a.p.turn = lerpA(0, yawTo(spot, T0 + UU * sg * 0.2 + N0 * near * 0.55) - a.yaw, 1)
		a.p.sink, a.p.lean = -1.35, -0.35
		hole(spot)
		to(a.p, { sink = 0, hop = 0.42, sq = -0.2, aR = -1.9, aL = -1.9 }, 0.13, ez.out)
		wait(0.13)
		to(a.p, { lean = 0.55, sq = 0.06, aR = -1, aL = -1 }, 0.08, ez["in"])
		wait(0.07)
		cb("sfx", "bite")
		kick(0.3)
		local m = head(v) + UU * sg * 0.4 * v.s
		if res == "hit" then
			to(v, { fort = -0.4 }, 0.1)
			burst(m, 30, 4.5, 0.12, ice)
			hitFx(v, true, function()
				cb("hit", { id = v.id, n = n, by = a.id })
			end, "7fd0ff", 0.55)
		elseif res == "block" then
			burst(m, 24, 4, 0.14)
			fortHolds(v)
			cb("block", { to = v.id })
		elseif res == "mirror" then
			shock(m, 2, "bff0ff")
			cb("sfx", "clang")
			cb("block", { to = v.id })
		else
			cb("dodge", { to = v.id })
		end
		wait(0.3)
		from = spot
		if i < #e.out then
			to(a.p, { hop = 0.5, lean = 0.9, sq = -0.1, aR = 0.7, aL = 0.7 }, 0.11, ez.out)
			wait(0.11)
			to(a.p, { hop = 0, sink = -1.35, lean = 1.1 }, 0.13, ez["in"])
			wait(0.12)
			hole(from)
			a:show(false)
		end
	end
	wait(0.12)
	to(a.p, { hop = 0.4, lean = 0.9, aR = 0.7, aL = 0.7 }, 0.12, ez.out)
	wait(0.12)
	to(a.p, { hop = 0, sink = -1.35, lean = 1.1 }, 0.13, ez["in"])
	wait(0.13)
	hole(from)
	a:show(false)
	wait(0.26)
	a:show(true)
	a.pos, a.run, a.extra = P0, nil, true
	a.p.turn, a.p.lean = 0, 0
	hole(P0)
	to(a.p, { sink = 0, hop = 0.35, sq = -0.15, aR = -1.5, aL = -1.5 }, 0.15, ez.out)
	wait(0.15)
	go(function()
		to(a.p, { hop = 0, sq = 0.18, aR = 0, aL = 0 }, 0.12, ez["in"])()
		to(a.p, { sq = 0 }, 0.25, ez.back)
	end)
	wait(0.32)
end

-- ---- Sleigh Ride: a whistle, a gallop across the moon, and a sack of coal over the side
local DEER = { { 0, 6.25, true }, { -0.52, 4.55 }, { 0.52, 4.55 }, { -0.52, 2.95 }, { 0.52, 2.95 } }
local function sleigh(a)
	local z = { cf = CFrame.new(), s = 1, t = 0 }
	local body, D = Avatar.prop("prop_sleigh", 1), {}
	for i, d in DEER do
		D[i] = { p = Avatar.runner("prop_deer", 8, 1), x = d[1], z = d[2], o = i * 1.3 }
	end
	local nose, tip = glow("ff3044", 0.8, V(0, 0, 0), 0.9), S.bit("ff2a3c", V(0.17, 0.17, 0.17), CFrame.new(), true, Enum.PartType.Ball)
	function z.put(cf, s)
		z.cf, z.s = cf or z.cf, s or z.s
		local function on(q)
			return CFrame.new(z.cf.Position) * z.cf.Rotation * CFrame.new(q * z.s)
		end
		body.put(on(V(0, 0, 0)) * CFrame.Angles(sin(z.t * 6) * 0.025, 0, 0), z.s)
		for _, d in D do
			local p = z.t * 13 + d.o
			d.p.put(on(V(d.x, 0.09 * math.abs(sin(p * 0.5)), d.z)), z.s, p)
		end
		local np = on(V(0, 1.6 + sin(z.t * 13 + 0.6) * 0.03, 6.25 + 1.1)).Position
		nose.pos(np)
		tip.CFrame, tip.Size = CFrame.new(np * U), V(0.18, 0.18, 0.18) * z.s * U
		nose.size(0.8 * z.s)
		a.seat3 = on(V(0, 0.62, 0.05)) * CFrame.Angles(sin(z.t * 6) * 0.025, 0, 0)
		a.grow = 0.9 * z.s / a.s
	end
	function z.point(q)
		return (z.cf * CFrame.new(q * z.s)).Position
	end
	function z.kill()
		body.kill()
		nose.kill()
		tip:Destroy()
		for _, d in D do
			d.p.kill()
		end
		a.seat3, a.grow = nil, 1
	end
	return z
end
local function coalSack()
	return Avatar.prop("prop_coal", 1)
end
local function sleighRide(e, cb, short)
	local a, v = by(e.by), by(e.to)
	local s, H, yaw, wide = a.s, a.home, a.yaw + a.p.turn, S.wide
	local f = V(sin(yaw), 0, cos(yaw))
	local r = V(f.Z, 0, -f.X)
	local far = if wide then 1.1 else 1.72
	local light = S.dusk("0c1a46", 0.42, 0.5)
	local function at(u, w, y)
		return flat(H) + (f * u + r * w + V(0, y, 0)) * s
	end
	local function cut(p, l, k, snap)
		look(p, l, k, snap, if wide then 0 else S.H * 0.04)
	end
	-- 1. he looks up, raises a hand and calls them in
	cb("dip")
	cb("sfx", "bells")
	to(a.p, { lean = -0.08, sq = 0.06 }, 0.2)
	wait(0.2)
	only({ a })
	light(1)
	cb("film", { t = "Sleigh Ride", k = "nick" })
	cut(at(3.9 * far, 1.5, 1.05), at(0, 0, 1.3), 3, true)
	cut(at(3.2 * far, 1, 0.95), at(0, 0, 1.42), 1.2)
	to(a.p, { aR = -2.75, aL = 0.25, lean = -0.16, sq = -0.06 }, 0.38, ez.back)
	local stop = keep(0.045, function()
		burst(at(rr(-1, 1), rr(-1.2, 1.2), 0.05), 2, 0.5, 0.07, GOLD, 5.5, -1.2)
	end)
	wait(0.42)
	star(at(0.1, 0.55, 2.35), 0.42 * s, "ffe08a")
	shock(at(0.1, 0.55, 2.35), 1.2 * s, "ffe08a")
	wait(if short then 0.2 else 0.36)
	to(a.p, { sq = 0.26, lean = 0.15, aR = 0.3, aL = 0.3 }, 0.14)
	wait(0.16)
	stop()
	cb("sfx", "whoosh")
	burst(at(0, 0, 0.1), 46, 5, 0.17)
	burst(at(0, 0, 0.4), 40, 5, 0.12, GOLD)
	to(a.p, { sq = -0.25, aR = -3, aL = -3 }, 0.1)
	tw(0.26, function(t)
		a.p.hop = 7 * t
	end, ez["in"])()
	a.away, a.p.hop = true, 0
	for _, k in { "sq", "aR", "aL", "lean", "turn" } do
		a.p[k] = 0
	end
	local O = V(0, 42, 0)
	local Z = sleigh(a)
	local trail = keep(0.0166, function()
		Z.t += 0.0166
		for _ = 1, 2 do
			burst(Z.point(V(rr(-0.6, 0.6), rr(0, 0.5), rr(-1.9, -1.2))), 1, 0.25, 0.1, GOLD, 0.4, 0.9)
		end
	end)
	-- 2. across the moon
	if not short then
		World.arena.Parent = nil
		local MR = if wide then 10 else 9.2
		local mp = O + V(0, 2.2, -30)
		local hal, mo = glow("ffe2a0", MR * 4.6, mp - V(0, 0, 1), 0.6), glow("ffffff", MR * 2, mp, 1, "moon")
		Z.put(CFrame.new(O) * CFrame.Angles(0, pi / 2, 0), 1)
		a.p.aR = -2.5
		S.goal.off, S.view.off = 0, 0
		look(O + V(-1.6, 0.6, if wide then 19 else 33), O + V(-0.5, 2.6, 0), 1.6, true)
		S.goal.p += V(2.6, 0, 0)
		S.goal.l += V(1, 0, 0)
		cb("sfx", "gallop")
		tw(1.5, function(t)
			Z.put(CFrame.new(O.X - (if wide then 13 else 10.5) + (if wide then 24 else 18.5) * t, O.Y + 0.4 + 3.1 * sin(t * 2.5) + sin(t * 9) * 0.12, O.Z) * CFrame.Angles(0, pi / 2, 0) * CFrame.Angles(-0.2 * cos(t * 2.5), 0, 0))
		end, ez.lin)()
		-- 3. beside him in the air: he lifts the sack over his head and lets it go
		a.p.aR = 0
		hal.kill()
		mo.kill()
		local cs = coalSack()
		local nk = O + V(0, 2.2, 0)
		look(O + V(if wide then 4.4 else 4.9, 2.7, if wide then 4.6 else 6.6), nk, 2.5, true)
		look(O + V(if wide then 3.9 else 4.5, 2.2, if wide then 3.9 else 5.6), nk + V(0, 0.15, 0), 1.6, false, if wide then 0 else S.H * 0.03)
		local function bob()
			Z.put(CFrame.new(O.X, O.Y + sin(Z.t * 5) * 0.1, O.Z) * CFrame.Angles(-0.08, 0, sin(Z.t * 2.5) * 0.03))
		end
		cb("sfx", "hoist")
		local function hold(t)
			a.p.aL = lerp(-1.15, -1.95, t)
			a.p.aR = a.p.aL
			a.p.lean = -0.2 * t
			cs.put(CFrame.new(Z.point(V(0, lerp(1.5, 2.15, t), lerp(0.98, 0.95, t)))) * Z.cf.Rotation, 0.8)
		end
		bob()
		hold(0)
		tw(0.24, function()
			bob()
			hold(0)
		end)()
		tw(0.38, function(t)
			bob()
			hold(t)
		end, ez.back)()
		tw(0.16, function()
			bob()
			hold(1)
		end)()
		cb("sfx", "whoosh")
		tw(0.42, function(t)
			bob()
			local q = math.min(1, t * 2.2)
			a.p.aR = lerp(-1.95, -1.1, q)
			a.p.aL, a.p.lean = a.p.aR, lerp(-0.2, 0.28, q)
			cs.put(CFrame.new(Z.point(V(3.7 * t, 2.15 + 2.6 * t - 5 * t * t, 0.95 + 2.6 * t))) * CFrame.Angles(0, 0, -t * 2.4), 0.8 + 0.3 * t)
		end, ez.lin)()
		cs.kill()
		World.arena.Parent = workspace
	end
	-- 4. back on the ground: his shadow sweeps over, the sack comes down
	only(nil)
	a:show(true)
	a.extra = false
	cb("sfx", "bells")
	a.p.aR, a.p.aL, a.p.lean = -2.6, 0, 0
	local G0 = flat(v.pos)
	local D0 = -G0
	D0 = if D0.Magnitude < 0.5 then V(0, 0, 1) else D0.Unit
	local U0 = V(D0.Z, 0, -D0.X)
	local top, k = 1.35 * v.s, 1.05 * v.s
	local cd = 9.4 * (if wide then 0.72 else 1.12)
	local function low(q, y, ly, snap)
		look(flat(G0 + D0 * cd * q + U0 * 0.9, y), flat(G0, ly), 1.1, snap, 0)
	end
	low(1, 1.2, 3.25, true)
	low(0.94, 1.1, 2.8)
	-- nobody stands right in front of the camera
	local side = {}
	for _, x in avs do
		if x ~= v and x ~= a and (flat(x.home) - flat(S.goal.p)).Magnitude < 2.3 then
			table.insert(side, x)
			x:show(false)
		end
	end
	local SK, sy = 0.66, 4.35
	go(function()
		tw(1.35, function(t)
			local q = t * 2 - 1
			Z.put(CFrame.new(flat(G0 + U0 * q * 10.5 - D0 * 0.9, sy + 0.9 * q * q)) * CFrame.Angles(0, math.atan2(U0.X, U0.Z), 0) * CFrame.Angles(-q * 0.1, 0, 0), SK)
		end, ez.lin)()
		trail()
		Z.kill()
		a:show(false)
	end)
	wait(0.56)
	cb("sfx", "fall")
	local cs = coalSack()
	local sd = S.bit("0a1130", V(0.02, 2, 2), CFrame.new(flat(G0, 0.05)) * CFrame.Angles(0, 0, pi / 2), false, Enum.PartType.Cylinder)
	tw(0.42, function(t)
		cs.put(CFrame.new(G0.X, lerp(sy + 0.2, top, t * t), G0.Z + 0.1) * CFrame.Angles(sin(t * 5) * 0.25, t * 1.4, 0), k * (0.6 + 0.4 * t))
		sd.Transparency = 1 - 0.45 * t
		local z = 2.5 * (1.5 - 0.5 * t) * U
		sd.Size = V(0.06, z, z)
	end, ez.lin)()
	cs.kill()
	sd:Destroy()
	local m, g0 = V(G0.X, top, G0.Z + 0.2), flat(G0, 0.1)
	for _, x in side do
		x:show(true)
	end
	local backed = false
	go(function()
		wait(0.36)
		cb("filmoff")
		arena()
		S.cineK = 3.2
		backed = true
		wait(0.7)
		S.cineK = 0
	end)
	kick(0.6)
	S.stop(110)
	S.punch(1)
	cb("sfx", "coal")
	burst(m, 64, 6.5, 0.2, { "2c2735", "3d3648", "17141d" }, 1.1)
	burst(m, 26, 5, 0.13, GOLD)
	times(3, 0.06, function(i)
		shock(g0, 2.6 + i * 1.8, ({ "ffffff", "ffd76a", "ff5a5a" })[i + 1], true)
	end)
	local function hurt()
		hitFx(v, true, function()
			cb("hit", { id = v.id, n = e.n, by = a.id })
		end, "ffb52e", 0.55)
	end
	if e.r == "hit" then
		to(v, { fort = -0.4 }, 0.1)
		hurt()
	elseif e.r == "fort" then
		if T(e.n) then
			to(v, { fort = -0.4 }, 0.1)
			burst(m, 46, 5.5, 0.22)
			cb("smash", { to = v.id })
			hurt()
		else
			burst(m, 34, 5, 0.2)
			fortHolds(v, 0.7)
			cb("block", { to = v.id })
		end
	elseif e.r == "mirror" then
		shock(m, 2.2, "bff0ff")
		cb("sfx", "clang")
		cb("block", { to = v.id })
	else
		cb("dodge", { to = v.id })
	end
	for _, id in e.gave or {} do
		local w = by(id)
		go(function()
			local b, q = Avatar.prop("snowball", 0.4), glow("ffd76a", 1, w.home + V(0, 6, 0), 0.8)
			tw(0.75, function(t)
				local p = V(w.home.X + sin(t * 6) * 0.18 * (1 - t), lerp(6, 1.5 * w.s, t), w.home.Z + 0.35)
				b.put(CFrame.new(p))
				q.pos(p)
				if rnd() < 0.5 then
					burst(p, 1, 0.3, 0.08, GOLD, 0.3, 1)
				end
			end, ez.out)()
			b.kill()
			q.kill()
			burst(head(w), 20, 2.6, 0.1, GOLD)
			shock(head(w), 1.5, "ffd76a")
			w:setAmmo(full(w))
			cb("gave", { to = id })
			to(w.p, { aR = -2.6, hop = 0.25 }, 0.12, ez.out)()
			to(w.p, { aR = 0, hop = 0 }, 0.25)
		end)
	end
	while a.seat3 or not backed do
		wait(0.02)
	end
	wait(0.3)
	tw(0.55, function(t)
		light(1 - t)
	end)
	wait(if e.gave and #e.gave > 0 then 0.5 else 0.3)
end
-- he drops back out of the sky at the end of the round
local function dropIn(a, cb)
	a.away, a.p.hop = false, 8
	a:show(true)
	a.extra = true
	cb("sfx", "bells")
	to(a.p, { aR = -2.6, aL = -2.6, sq = -0.18 }, 0.05)
	tw(0.38, function(t)
		a.p.hop = 8 * (1 - t)
		if rnd() < 0.6 then
			burst(V(a.home.X + rr(-0.3, 0.3), 8 * (1 - t) * a.s + 1.5, a.home.Z), 1, 0.4, 0.1, { "ffd76a", "ffffff" }, 0.3, 1)
		end
	end, ez["in"])()
	a.p.hop = 0
	local g = ground(a)
	burst(g, 40, 4, 0.16)
	shock(g, 2.6, "ffd76a", true)
	kick(0.12)
	cb("sfx", "crunch")
	go(function()
		to(a.p, { sq = 0.26, aR = -0.3, aL = -0.3 }, 0.07, ez.out)()
		to(a.p, { sq = 0, aR = 0, aL = 0 }, 0.32, ez.back)
	end)
	wait(0.25)
end
-- Christmas Miracle: light pours down and he stands back up
local function miracle(a, cb)
	local g, col = ground(a), { "ffe08a", "ffffff", "ffb52e" }
	local rays = {}
	for i, w in { 2.1, 1.3 } do
		local x = S.bit("ffe28f", V(7, w, w), CFrame.new(g.X, 3.55, g.Z) * CFrame.Angles(0, 0, pi / 2), true, Enum.PartType.Cylinder)
		x.Transparency = 1
		rays[i] = { x, w }
	end
	local dim = S.dusk("6a5a90", 0.6, 0.75)
	local function ray(t, wide_)
		for _, q in rays do
			q[1].Transparency = 1 - 0.32 * t
			q[1].Size = V(7, q[2] * wide_, q[2] * wide_) * U
		end
	end
	a.splatK, a.shutT = 1, S.now + 0.65
	to(a.p, { sq = 0.34, lean = 0.4, aR = 0.5, aL = 0.5 }, 0.25)
	wait(0.4)
	cb("sfx", "miracle")
	S.focus(head(a), 0.26, 1)
	tw(0.35, function(t)
		dim(t)
		ray(t, t + 0.01)
	end, ez.out)
	local gl = glow("ffe08a", 0.1, V(g.X, 1.2 * a.s, g.Z + 0.5), 0.9)
	wait(0.25)
	a.splatK = 0
	times(3, 0.12, function(i)
		shock(g, 2 + i * 1.1, if i % 2 == 1 then "ffffff" else "ffd24a", true)
	end)
	times(16, 0.05, function()
		burst(V(g.X + rr(-0.8, 0.8), 0.2, g.Z + rr(-0.6, 0.6)), 3, 0.6, 0.1, col, 5, -1.5)
	end)
	cb("miracle", { id = a.id })
	tw(0.8, function(t)
		gl.size(0.5 + 3.6 * sin(t * 3.14))
	end, ez.lin)
	to(a.p, { hop = 0.75, sq = -0.14, lean = -0.12, aR = -2.8, aL = -2.8 }, 0.4, ez.out)()
	wait(0.25)
	go(function()
		to(a.p, { hop = 0 }, 0.2, ez["in"])()
		burst(g, 22, 3, 0.13)
		to(a.p, { sq = 0.14, aR = 0, aL = 0, lean = 0 }, 0.08)()
		to(a.p, { sq = 0 }, 0.25, ez.back)
	end)
	tw(0.4, function(t)
		dim(1 - t)
		ray(1 - t, 1)
	end)()
	for _, q in rays do
		q[1]:Destroy()
	end
	gl.kill()
	wait(0.15)
end

-- ---- Winter's Edge: the world goes dark, his eyes light up, and he's already past you when the cut lands
local function edge(e, cb)
	local a, v = by(e.by), by(e.to)
	local s, P0, wide = a.s, a.home, S.wide
	local d = dirTo(a, v)
	local R = V(d.Z, 0, -d.X)
	local far = if wide then 1.15 else 1.85
	local light = S.dusk("1a0c3a", 0.28, 0.32)
	-- the camera always sits on his sword side, so the blade is in the picture
	local function spot(u, w, y)
		return flat(P0) + (d * u + R * w + V(0, y, 0)) * s
	end
	local function cam1(u, w, y, ly, k, snap)
		look(spot(u * far, w * far, y), spot(0.15, 0.3, ly), k, snap, if wide then 0 else S.H * 0.05)
	end
	only({ a })
	local K, k0 = a.k, a.k0
	local function tip(q)
		return a:tip(V(0, 0.1, q or 1.3))
	end
	-- 1. he raises the blade beside his face. A glint runs up the steel and his eyes light
	cb("film", { t = "Winter's Edge", k = "edge" })
	cb("sfx", "draw")
	light(1)
	a.p.turn = face(a, v)
	cam1(3.3, 1.6, 1.2, 1.42, 3, true)
	cam1(2.95, 1.2, 1.1, 1.42, 1.1)
	to(a.p, { aR = -1.62, aL = -0.35, lean = -0.06, sq = -0.04 }, 0.34, ez.back)
	to(K, { x = -0.02, y = -0.34, z = 1.25 }, 0.34, ez.back)
	local stop = keep(0.05, function()
		burst(spot(rr(-1, 1), rr(-1.3, 1.3), rr(0.05, 0.5)), 2, 0.5, 0.065, PURP, 2.6, -1)
	end)
	wait(0.42)
	local eye = {}
	for _, q in { -1, 1 } do
		local g = glow("c58bff", 0.1, spot(0.58, q * 0.165, 1.38), 1)
		tw(0.28, function(t)
			g.size(0.1 + 0.42 * s * t)
		end)
		table.insert(eye, g)
	end
	cb("sfx", "ice")
	local gl = glow("ffffff", 0.5 * s, tip(), 1)
	tw(0.26, function(t)
		gl.pos(tip(0.2 + 1.15 * t))
		gl.size((0.3 + 0.4 * sin(t * 3.14)) * s)
	end)()
	gl.kill()
	star(tip(), 0.42 * s, "e3c8ff")
	shock(tip(), 0.7 * s, "ffffff")
	cb("sfx", "slash")
	-- 2. he drops low with the blade drawn back
	wait(0.2)
	cb("sfx", "whoosh")
	to(a.p, { aR = 0.55, aL = -1.1, lean = 0.36, sq = 0.17 }, 0.26, ez.io)
	to(K, { x = 2.2, y = 0, z = 1.25 }, 0.26, ez.io)
	cam1(2.5, 2.1, 0.75, 0.95, 3.4)
	wait(0.46)
	stop()
	-- 3. out in the dark, only his rival is left. A streak goes clean through them, and he's already standing with his back turned
	for _, g in eye do
		g.kill()
	end
	light(1)
	only({ v })
	cb("nametitle")
	local vz = math.max(1, v.s * 0.8)
	local m = head(v) - V(0, 0.22 * v.s, 0)
	local camR = V(-d.Z, 0, d.X)
	local E = v.home - d * 1.55 * vz - camR * (if wide then 1.35 else 1.14) * vz
	local near = if wide then 4.6 else 8
	local function see(u, x, y, k, snap)
		look(flat(v.home - d * u + camR * x, y), flat(v.home - d * 0.7 * vz + camR * (x * 0.4 - (if wide then 0.35 else 0.18) * vz), 1.08 * v.s), k, snap, if wide then 0 else S.H * 0.03)
	end
	see(1.55 * vz + near + 1, 0.5, 1.5, 3, true)
	see(1.55 * vz + near, 0.25, 1.15, 1.6)
	wait(0.3)
	local A, B = flat(v.home - d * 4.6, 0.6 * s), flat(v.home + d * 3.4 * vz, 0.95 * s)
	local L = (B - A).Magnitude
	local st = { S.bit("ffffff", V(0.1, 0.1, 0.1), CFrame.new(A), true), S.bit("9a4dff", V(0.1, 0.1, 0.1), CFrame.new(A), true) }
	local dirAB = CFrame.lookAt(V(0, 0, 0), B - A)
	local function lay(p, len, o)
		for n, q in st do
			q.Size = V(if n == 1 then 0.035 else 0.13, if n == 1 then 0.05 else 0.3, math.max(0.02, len)) * V(s, s, 1) * U
			q.CFrame = CFrame.new(p * U) * dirAB
			q.Transparency = 1 - (if n == 1 then 0.95 else 0.5) * o
		end
	end
	cb("sfx", "whoosh")
	tw(0.09, function(t)
		lay(A:Lerp(B, t * 0.5), L * t, 1)
	end, ez["in"])()
	a.run, a.pos, a.p.hop = E, E, 0
	a.p.turn = lerpA(0, math.atan2(-d.X, -d.Z) + 0.12 - a.yaw, 1)
	a.p.aR, a.p.aL, a.p.lean, a.p.sq = -1.15, 0.75, 0.3, 0.24
	K.x, K.y, K.z = 0.75, -0.95, 1.2
	a:show(true)
	burst(flat(E, 0.12), 34, 4.2, 0.15)
	kick(0.14)
	to(v.p, { turn = 0.5, lean = -0.12 }, 0.3)
	tw(0.22, function(t)
		lay(A:Lerp(B, 0.5 + 0.5 * t), L * (1 - t), 1 - t * 0.7)
		if t >= 1 then
			st[1]:Destroy()
			st[2]:Destroy()
		end
	end, ez.out)
	-- 4. one still moment. A single line of light hangs across his rival, and frost drifts down
	local cz = 1.05 * v.s
	local lw, th = cz * 3.4, { 0.2 * cz, 0.075 * cz }
	local mf = m + away(m) * 0.5
	local ln = { S.streak("8b3dff", mf, -24), S.streak("ffffff", mf, -24, true) }
	cb("sfx", "slash")
	tw(0.08, function(t)
		for n, q in ln do
			q.size(math.max(0.01, lw * t), th[n])
		end
	end, ez.out)()
	local still = keep(0.045, function()
		burst(v.home + camR * rr(-2, 2) * vz + d * rr(-3, 1) + V(0, rr(1.4, 3.4), 0), 1, 0.35, 0.07, PURP, -0.3, 0.7)
	end)
	tw(0.55, function(t)
		for n, q in ln do
			q.size(lw, th[n] * (1 - 0.55 * t))
		end
	end)
	see(1.55 * vz + near - 0.7, 0.12, 1.05, 1.3)
	wait(0.42)
	-- 5. he slides the blade home, and at the click the cut opens
	to(a.p, { aR = 0.15, aL = -0.5, lean = 0.12, sq = 0.06 }, 0.34, ez.io)
	to(K, { x = k0.x, y = 0, z = k0.z }, 0.34, ez.io)
	wait(0.18)
	cb("sfx", "sheath")
	wait(0.19)
	still()
	local hilt = tip(0.1)
	star(hilt, 0.2 * s, "e3c8ff")
	shock(hilt, 0.45 * s, "ffffff")
	cb("filmoff")
	cb("slit", { id = v.id })
	S.scale = 0.35
	kick(0.45)
	local front = m + away(m) * 0.9
	local cr = { { S.crescent("a35cff", front, 2.5), 1.05, 0.7 }, { S.crescent("f6ecff", front, 2.5), 0.9, 1 } }
	for _, q in cr do
		tw(0.12, function(t)
			q[1].set(cz * q[2] * (0.35 + 0.65 * t), cz * q[2] * (0.25 + 0.75 * t), q[3])
		end, ez.out)
	end
	local ax = workspace.CurrentCamera.CFrame.RightVector * cos(0.42) + workspace.CurrentCamera.CFrame.UpVector * sin(0.42)
	for i = -3, 3 do
		burst(m + ax * i * lw * 0.14, 9, 5.4, 0.15, PURP, 1.1)
	end
	tw(0.4, function(t)
		for n, q in ln do
			q.size(lw, th[n] * (1 + (if n == 1 then 6 else 3) * t) * 0.45)
			q.op((if n == 1 then 0.75 else 1) * (1 - t))
			if t >= 1 then
				q.kill()
			end
		end
	end, ez.out)
	flash(1.4)
	wait(0.05)
	S.scale = 1
	local function hurt(z)
		hitFx(v, true, function()
			cb("hit", { id = v.id, n = e.n, by = a.id })
		end, "b46bff", z)
	end
	if e.r == "hit" then
		to(v, { fort = -0.4 }, 0.1)
		burst(m, 64, 7, 0.17, PURP)
		hurt(0.6)
		if T(e.bleed) then
			after(0.3, function()
				burst(m, 26, 2.6, 0.12, { "ff2f55", "b46bff", "ffc2d2" }, 0.8, 7)
				cb("bleeding", { id = v.id })
			end)
		end
	elseif e.r == "fort" then
		to(v, { fort = -0.5 }, 0.1)
		burst(m, 70, 6.5, 0.22)
		burst(m, 26, 5, 0.14, PURP)
		kick(0.35)
		S.stop(70)
		cb("broke", { to = v.id })
		if T(e.n) then
			hurt()
		end
	elseif e.r == "mirror" then
		burst(m, 44, 6, 0.12, { "ffffff", "ffd24a", "bff0ff" })
		shock(m, 2.2, "bff0ff")
		kick(0.2)
		cb("sfx", "clang")
		mirrorOff(v)
		cb("block", { to = v.id })
	else
		cb("dodge", { to = v.id })
	end
	times(3, 0.06, function(i)
		shock(ground(v), 2.2 + i * 1.3, if i % 2 == 1 then "ffffff" else "b46bff", true)
	end)
	tw(0.34, function(t)
		for _, q in cr do
			q[1].set(cz * q[2], cz * q[2] * (1 - t * 0.6), q[3] * (1 - t))
			if t >= 1 then
				q[1].kill()
			end
		end
	end)
	wait(0.62)
	-- 6. back to the arena, and he hops home
	only(nil)
	arena()
	if not v.dead then
		to(v.p, { turn = 0 }, 0.25)
	end
	tw(0.5, function(t)
		light(0.8 * (1 - t))
	end)
	wait(0.18)
	to(a.p, { turn = 0, aR = -0.5, aL = -0.35 }, 0.3)
	tw(0.36, function(t)
		a.pos = E:Lerp(P0, t)
		a.p.hop = sin(t * pi) * 0.8
	end, ez.io)()
	a.run, a.p.hop = nil, 0
	burst(ground(a), 14, 2.4, 0.12)
	go(function()
		to(a.p, { turn = 0, aR = 0, aL = 0, sq = 0.12, lean = 0 }, 0.07)()
		to(a.p, { sq = 0 }, 0.25, ez.back)
	end)
	wait(0.15)
end

-- ---- Midnight Ride: the ground splits, the horse comes up rearing, and the two of them go straight through somebody
local function bare(a, now)
	if a.headless then
		return
	end
	local c = head(a) + V(0, 0.2 * a.s, 0)
	a.headless = true
	if now then
		return
	end
	local s = a.s
	local g = Avatar.prop("horseman_pum", s)
	local sd, bounced = if c.X > 0.6 then -1 else 1, false
	burst(c, 34, 5, 0.13, { "ff7a16", "ffd65a", "9a4dff" }, 1, 3)
	shock(c, 2.2, "ff8a1e")
	go(function()
		tw(1.5, function(t)
			local u = t * 1.5
			local q = if u < 0.72 then u / 0.72 elseif u < 1.05 then (u - 0.72) / 0.33 else math.min(1, (u - 1.05) / 0.45)
			local y = if u < 0.72 then lerp(c.Y, 0.36 * s, q) + sin(q * 3.14) * 1.25 elseif u < 1.05 then 0.36 * s + sin(q * 3.14) * 0.32 else 0.36 * s
			local k = if u < 1.05 then u else 1.05 + (u - 1.05) * 0.55
			g.spin(CFrame.new(c.X + sd * 2.1 * k * 0.8, y, c.Z + 0.9 * k * 0.8) * CFrame.Angles(u * 7.5 * (if u < 1.05 then 1 else 0.9), 0, -sd * u * 4), s)
			if u >= 0.72 and not bounced then
				bounced = true
				burst(V(c.X + sd * 2.1 * k * 0.8, 0.1, c.Z + 0.6), 16, 2.6, 0.11)
				kick(0.1)
			end
		end, ez.lin)()
		local p = g.part.Position / U
		tw(0.35, function(t)
			g.spin(CFrame.new(p), s * math.max(0.01, 1 - t))
		end, ez["in"])()
		burst(p, 26, 2.6, 0.1, { "ff7a16", "ffd65a", "9a4dff" }, 1.2, -1)
		g.kill()
	end)
	go(function()
		to(a.p, { sway = 0.7 }, 0.05)()
		to(a.p, { sway = 0 }, 0.5)
	end)
end
local function ride(e, cb)
	local a, v = by(e.by), by(e.to)
	local s, P0, wide = a.s, a.home, S.wide
	local d = dirTo(a, v)
	local R, far, SZ = V(d.Z, 0, -d.X), if wide then 1.25 else 2.3, 1.12 * a.s
	local SEATY = 1.1 * SZ
	local light = S.dusk("131a3a", 0.42, 0.42)
	-- the opening always faces the open snow at the front, so nothing can get between him and the camera
	local D0 = V(if P0.X > 0 then 0.34 else -0.34, 0, 0.94).Unit
	local R0 = V(D0.Z, 0, -D0.X) * (if P0.X > 0 then -1 else 1)
	local dir = D0
	local function spot(u, w, y)
		return flat(P0) + (D0 * u + R0 * w + V(0, y, 0)) * s
	end
	local function shotAt(u, w, y, lu, ly, k, snap)
		look(spot(u * far, w * far, y), spot(lu, 0, ly), k, snap, if wide then 0 else S.H * 0.045)
	end
	only({ a })
	local yaw = math.atan2(D0.X, D0.Z)
	local H = Avatar.runner("prop_steed", 6, SZ)
	local K, kr = a.k, a.k0
	local ph, sp, hyaw = 0, 0, yaw
	local live = keep(0.001, function()
		ph += sp * 0.016
	end)
	a.p.turn = lerpA(0, yaw - a.yaw, 1)
	local hp = P0
	local function sit(p, y, rx)
		hp = p
		local k = math.min(1, sp / 14)
		H.put(CFrame.new(p.X, y + math.abs(sin(ph * 0.5)) * 0.06 * k, p.Z) * CFrame.Angles(0, hyaw, 0) * CFrame.Angles(rx, 0, 0), SZ, if rx < -0.3 and sp == 0 then "rear" else ph)
		local q, b = SEATY * cos(rx) + y, -sin(rx) * SEATY * 1.02 + 0.06 * SZ
		a.pos = V(p.X - dir.X * b, 0, p.Z - dir.Z * b)
		a.drop = q
	end
	-- 1. he raises the sabre and calls. The snow splits open under him
	cb("film", { t = "Midnight Ride", k = "ride" })
	light(1)
	shotAt(3.1, 2.3, 1.3, 0, 1.45, 3, true)
	shotAt(2.75, 2.0, 1.1, 0, 1.45, 1.2)
	cb("sfx", "draw")
	H.put(CFrame.new(P0.X, -2.6 * SZ, P0.Z), SZ)
	to(a.p, { aR = -2.75, aL = 0.25, lean = -0.1, sq = -0.05 }, 0.3, ez.back)
	to(K, { x = 1.2, y = 0, z = 0 }, 0.3, ez.back)
	wait(0.42)
	local gr = flat(P0, 0.08)
	times(3, 0.07, function(i)
		shock(gr, 2.4 + i * 1.7, FIRE[i + 1], true)
	end)
	local pit = glow("ff6a16", 0.2, flat(P0, 0.3), 0.8)
	tw(0.3, function(t)
		pit.size(2.6 * t * s + 0.01)
	end)
	cb("sfx", "big")
	kick(0.45)
	times(8, 0.045, function(i)
		burst(gr, 12, 6, 0.17, if i % 2 == 1 then FIRE else nil, 1.5, 8)
	end)
	-- 2. up they come together, rearing against cold mist
	local sky = {}
	for _, q in { { -0.9, 2.3, 6.4, "2c8596", 0.62 }, { 1.3, 1.5, 5.2, "3d4fae", 0.55 }, { 0.1, 0.5, 4.6, "2c8596", 0.4 } } do
		table.insert(sky, { glow(q[4], q[3] * s, spot(-0.47 * 2.6 + 0.88 * q[1], -0.88 * 2.6 - 0.47 * q[1], q[2]), 0), q[5] })
	end
	tw(0.3, function(t)
		for _, q in sky do
			q[1].op(q[2] * t)
		end
	end)
	after(0.3, function()
		flash(0.7)
		wait(0.48)
		flash(0.45)
	end)
	a.nofeet = true
	a.p.lean = -0.1
	cb("sfx", "neigh")
	shotAt(2.05, 3.8, 0.75, 0.1, 1.98, 3.4)
	tw(0.42, function(t)
		sit(P0, lerp(-2.6 * SZ, 0.35 * SZ, t), -0.62 * t)
	end, ez.back)()
	to(a.p, { lean = -0.06, aR = -2.95, aL = -1.15 }, 0.2)
	tw(0.62, function(t)
		sit(P0, 0.35 * SZ, -0.62 + sin(t * 6.3) * 0.05)
		if rnd() < 0.6 then
			burst(V(P0.X + rr(-0.9, 0.9), 0.2, P0.Z + rr(-0.9, 0.9)), 2, 0.8, 0.09, FIRE, 4, -1.5)
		end
	end, ez.lin)()
	tw(0.4, function(t)
		pit.op(0.8 * (1 - t))
	end)
	tw(0.2, function(t)
		sit(P0, 0.35 * SZ * (1 - t), -0.62 * (1 - t))
	end, ez["in"])()
	cb("sfx", "hooves")
	kick(0.4)
	burst(gr, 30, 5, 0.2)
	-- 3. back to the arena, and he's already moving
	dir = d
	only(nil)
	for _, q in sky do
		q[1].kill()
	end
	a.extra = false
	arena()
	light(0.55)
	cb("filmoff")
	sp = 21
	local function pass(q)
		return v.home + R * q * math.max(1, v.s * 0.8)
	end
	local function room(q)
		local m = if math.abs(pass(q).X) > 2.6 and not wide then 0.2 else 9
		for _, x in avs do
			if x ~= a and x ~= v and not x.dead then
				m = math.min(m, (x.home - pass(q)).Magnitude)
			end
		end
		return m
	end
	local sd = if room(1) > room(-1) + 0.35 then 1 else -1
	local M1 = pass(sd)
	local B = M1 + d * 2.1
	local L1, L2 = (M1 - P0).Magnitude, (B - M1).Magnitude
	-- the blade is in his right hand, and he leans it out toward them
	to(a.p, { lean = 0.5, aR = -1.55, aL = -1.1, sq = 0 }, 0.16)
	to(K, { x = 1.35, y = -sd * 0.75, z = 0 }, 0.16)
	hyaw = yawTo(P0, M1)
	a.p.turn = lerpA(0, hyaw - a.yaw, 1)
	local function trail()
		burst(V(hp.X + rr(-0.25, 0.25), 0.12, hp.Z + rr(-0.25, 0.25)), 3, 1.6, 0.12)
		burst(V(hp.X + rr(-0.2, 0.2), 0.7 * SZ, hp.Z + rr(-0.2, 0.2)), 2, 0.5, 0.11, FIRE, 1.5, -1)
	end
	tw(math.max(0.34, L1 * 0.075), function(t)
		sit(P0:Lerp(M1, t), math.abs(sin(ph * 0.5)) * 0.12 * SZ, 0)
		trail()
	end, ez["in"])()
	-- 4. the hit lands as he goes by, and their snowballs come with him
	local m = head(v)
	local cr = S.crescent("ffd9a0", m + away(m) * 0.9, if sd > 0 then 0.35 else 2.8)
	cb("sfx", "slash")
	to(a.p, { aR = -0.55, lean = 0.35 }, 0.12, ez.out)
	to(K, { y = -sd * 1.75 }, 0.12, ez.out)
	S.scale = 0.42
	go(function()
		tw(0.16, function(t)
			cr.set(v.s * (0.35 + 0.65 * t), v.s * (0.25 + 0.75 * t), 1)
		end, ez.out)()
		tw(0.26, function(t)
			cr.set(v.s, v.s, 1 - t)
		end)()
		cr.kill()
	end)
	after(0.03, function()
		if e.r == "hit" then
			to(v, { fort = -0.4 }, 0.1)
			burst(m, 46, 6, 0.15, FIRE)
			hitFx(v, true, function()
				cb("hit", { id = v.id, n = e.n, by = a.id })
			end, "ff7a1e", 0.7)
			for i = 0, (e.took or 0) - 1 do
				after(0.05 + i * 0.07, function()
					v:setAmmo(v.ammo - 1)
					local q, up = Avatar.prop("snowball", 0.34), rr(0.6, 1.3)
					tw(0.42, function(t)
						q.put(CFrame.new(m:Lerp(V(a.pos.X, 1.3 * s + a.drop, a.pos.Z), t) + V(0, sin(t * 3.14) * up, 0)))
					end, ez["in"])()
					q.kill()
					cb("sfx", "pick")
				end)
			end
		elseif e.r == "fort" then
			burst(flat(v.home, 0.9 * v.s), 46, 5.5, 0.19)
			kick(0.3)
			fortHolds(v, 0.62)
			cb("block", { to = v.id })
		elseif e.r == "mirror" then
			shock(m, 2.2, "bff0ff")
			burst(m, 30, 5, 0.12, { "ffffff", "ffd24a", "bff0ff" })
			cb("sfx", "clang")
			cb("block", { to = v.id })
		else
			cb("dodge", { to = v.id })
		end
	end)
	tw(0.09, function(t)
		sit(M1:Lerp(B, t * 0.16), 0.05 * SZ, 0)
	end, ez.lin)()
	S.scale = 1
	tw(math.max(0.26, L2 * 0.1), function(t)
		sit(M1:Lerp(B, 0.16 + 0.84 * t), sin(t * 3.14) * 0.55 * SZ, -0.28 * sin(t * 3.14))
		trail()
	end, ez.out)()
	-- 5. the horse goes back to smoke and embers, and he somersaults home
	local E, y0 = a.pos, a.drop
	cb("sfx", "pop")
	live()
	local hc = flat(hp, SZ)
	for i = 0, 2 do
		burst(hc, 34, 4.2, 0.17, if i % 2 == 1 then FIRE else { "221a40", "34285e", "9a4dff" }, 1, if i > 0 then 0 else 3)
	end
	shock(hc, 3, "ff7a1e")
	tw(0.16, function(t)
		H.put(CFrame.new(hp) * CFrame.Angles(0, hyaw, 0), SZ * math.max(0.01, 1 - t))
		if t >= 1 then
			H.kill()
		end
	end, ez["in"])
	pit.kill()
	a.nofeet = false
	tw(0.5, function(t)
		light(0.55 * (1 - t))
	end)
	to(K, { x = kr.x, y = kr.y, z = kr.z }, 0.35)
	to(a.p, { aR = -0.3, aL = -0.3, lean = 0 }, 0.2)
	local y1 = a.p.turn
	tw(0.62, function(t)
		a.pos = E:Lerp(P0, t)
		a.drop = y0 * (1 - t) + sin(t * 3.14) * 1.5
		a.p.turn = y1 + (lerpA(y1, 0, 1) - y1) * t
		a.p.lean = -sin(t * 3.14) * 0.5
		if rnd() < 0.4 then
			burst(V(a.pos.X, a.drop + 0.5, a.pos.Z), 1, 0.4, 0.09, FIRE, 1, 1)
		end
	end, ez.io)()
	a.drop, a.p.turn, a.run, a.extra = 0, 0, nil, true
	burst(ground(a), 20, 2.8, 0.13)
	kick(0.1)
	if T(e.took) then
		a:setAmmo(math.min(6, a.ammo + e.took))
	end
	if e.r == "hit" then
		cb("took", e)
	end
	go(function()
		to(a.p, { sq = 0.16, aR = 0, aL = 0, lean = 0 }, 0.07)()
		to(a.p, { sq = 0 }, 0.25, ez.back)
	end)
	wait(0.2)
end

-- ---- Thunder Throw. The first one gets the whole storm, later ones are quick, so a long match doesn't drag
local function zapLand(e, v, a, m, cb)
	shock(ground(v), 3.2, "6f92ff", true)
	if e.r == "hit" then
		to(v, { fort = -0.4 }, 0.1)
		burst(m, 48, 6.2, 0.14, STORM)
		hitFx(v, true, function()
			cb("hit", { id = v.id, n = e.n, by = a.id })
		end, "3d66ff", 0.8)
	elseif e.r == "fort" then
		burst(flat(v.home, 0.9 * v.s), 44, 5, 0.19)
		burst(m, 20, 4, 0.12, STORM)
		fortHolds(v, 0.62)
		cb("block", { to = v.id })
	elseif e.r == "mirror" then
		shock(m, 2.2, "bff0ff")
		cb("sfx", "clang")
		cb("block", { to = v.id })
	elseif e.r == "dodge" then
		cb("dodge", { to = v.id })
	end
end
-- the axe while it's out of his hand, turning around its middle
local function loose(a)
	local o = Avatar.prop("mjolnir_kat", a.s)
	local g = {}
	function g.put(p, x, y)
		o.spin(CFrame.new(p) * CFrame.Angles(0, y, 0) * CFrame.Angles(x, 0, 0), a.s)
	end
	g.kill = o.kill
	return g
end
local function thunder(e, cb)
	local a, v = by(e.by), by(e.to)
	local s, P0, wide = a.s, a.home, S.wide
	local far, first = if wide then 1.75 else 2.2, not a.thrown
	local function tip()
		return a:tip(V(0, 0.5, 1.35))
	end
	a.thrown = true
	local light = S.dusk("1a2140", 0.36, 0.42)
	if first then
		local D0 = V(if P0.X > 0 then 0.34 else -0.34, 0, 0.94).Unit
		local R0 = V(D0.Z, 0, -D0.X) * (if P0.X > 0 then -1 else 1)
		local function at(u, w, y, ly, k, snap)
			look(flat(P0) + (D0 * u * far + R0 * w * far + V(0, y, 0)) * s, flat(P0, ly * s), k, snap, if wide then 0 else S.H * 0.045)
		end
		only({ a })
		cb("film", { t = "Thunder Throw", k = "storm" })
		light(1)
		a.p.turn = lerpA(0, math.atan2(D0.X, D0.Z) - a.yaw, 1)
		at(4.3, 1.9, 0.7, 2.05, 3, true)
		at(4.0, 1.7, 0.5, 2.4, 1.3)
		-- 1. he lifts it to the sky, and the sky answers
		cb("sfx", "rumble")
		to(a.p, { aR = -2.75, aL = 0.35, lean = -0.12, sq = -0.05 }, 0.4, ez.back)
		a.kz = 1.5
		wait(0.55)
		local stop = keep(0.07, function()
			crackle(a, 0.75)
		end)
		for i = 0, 1 do
			local X, big = V(P0.X + rr(-2, 2), 11, P0.Z - 2), i == 1
			cb("sfx", if big then "thunder2" else "thunder")
			flash(1)
			kick(if big then 0.6 else 0.35)
			local p = tip()
			star(p, if big then 0.9 else 0.65, "3d66ff")
			shock(p, if big then 3 else 2, "6f92ff")
			burst(p, if big then 44 else 22, 6, 0.11, STORM, 1, 5)
			if big then
				burst(ground(a), 40, 5, 0.18)
				shock(ground(a), 4, "6f92ff", true)
			end
			bolt(X, tip, { w = if big then 0.13 else 0.07, j = 0.09, n = if big then 8 else 5, br = if big then 6 else 4 })
			wait(if big then 0.5 else 0.36)
		end
		stop()
		only(nil)
		a.kz, a.p.turn = nil, 0
		arena()
		light(0.5)
	else
		cb("sfx", "thunder")
		light(0.35)
		to(a.p, { aR = -2.75, lean = -0.12 }, 0.22, ez.back)
		wait(0.2)
		flash(0.8)
		bolt(V(P0.X, 11, P0.Z - 1), tip, { w = 0.12, j = 0.09, n = 6, br = 5 })
		wait(0.26)
	end
	-- 2. the throw: end over end, dragging lightning behind it
	cb("filmoff")
	to(a.p, { turn = face(a, v), lean = -0.35, sq = 0.14 }, 0.16, ez.out)
	wait(0.18)
	local o, A, m = loose(a), tip(), head(v)
	a.katOn = false
	local d = flat(m - A).Unit
	if e.r == "fort" or e.r == "mirror" then
		m = flat(m - d, 0.95)
	elseif e.r == "dodge" then
		m = flat(m + d * 2, 0.4)
	end
	cb("sfx", "whoosh")
	go(function()
		to(a.p, { aR = -0.2, lean = 0.5, sq = -0.12 }, 0.1, ez.out)()
		to(a.p, { aR = 0, aL = 0, lean = 0, sq = 0, turn = 0 }, 0.45, ez.back)
	end)
	local yw, lp, pos = math.atan2(d.X, d.Z), 0, A
	tw(0.3 + (m - A).Magnitude * 0.022, function(t)
		pos = A:Lerp(m, t) + V(0, sin(t * 3.14) * 0.7, 0)
		o.put(pos, -1.57 + t * 13.17, yw)
		if S.now - lp > 0.05 then
			lp = S.now
			local q = pos
			bolt(q, function()
				return pos
			end, { w = 0.05, j = 0.3, n = 3, br = 1, t = 0.035 })
			burst(q, 2, 1, 0.09, STORM, 1, 0)
		end
	end, ez.lin)()
	-- 3. it lands with a strike of its own, then climbs back into the clouds
	cb("sfx", "thunder2")
	flash(1)
	kick(0.45)
	bolt(V(m.X + rr(-1.5, 1.5), 11, m.Z - 1.5), m, { w = 0.17, j = 0.09, n = 7, br = 6 })
	zapLand(e, v, a, m, cb)
	wait(0.14)
	tw(0.42, function(t)
		o.put(m:Lerp(flat(m, 12), t), 11.6 + t * 14, yw)
		if t >= 1 then
			o.kill()
		end
	end, ez["in"])
	tw(0.5, function(t)
		light((if first then 0.5 else 0.35) * (1 - t))
	end)
	wait(0.5)
end
-- a round later it falls out of the sky, blade first, and he calls it home
local function axeHome(e, cb)
	local a, v = by(e.by), if e.id then by(e.id) else nil
	local o, hit = loose(a), e.r ~= "none" and v ~= nil
	local P = if hit then v.home else a.home
	local m = if hit then head(v) else nil
	local pos, rx = V(P.X, 11, P.Z), 2.3
	if hit then
		if e.r == "fort" or e.r == "mirror" then
			m = flat(m, 1.7 * v.s)
		elseif e.r == "dodge" then
			m += V(0.9, -0.8, 0.3)
		end
		o.put(V(0, 60, 0), 0, 0)
		cb("axe", { s = "in", e = e })
		cb("sfx", "rumble")
		local w = S.hoop(1, 0.12, 0.02, "3d66ff", true, 26)
		tw(0.45, function(t)
			w.put(CFrame.new(flat(P, 0.07)), (2.1 - 1.0 * t) * v.s * 0.9)
			w.op(0.35 + 0.6 * t)
		end, ez["in"])()
		w.kill()
		local X = V(m.X + 0.8, 12, m.Z - 1)
		tw(0.15, function(t)
			o.put(X:Lerp(m, t), 1.2 + t * 1.1, 0.5)
		end, ez["in"])()
		cb("sfx", "thunder2")
		flash(1)
		kick(0.5)
		bolt(X, m, { w = 0.2, j = 0.09, n = 8, br = 6 })
		zapLand(e, v, a, m, cb)
		wait(0.34)
		pos = m
	end
	local S0, lp = pos, 0
	local function hand()
		return a:tip(V(0, 0, 0))
	end
	to(a.p, { aR = -2.6, lean = -0.1 }, 0.2, ez.back)
	tw(0.42, function(t)
		pos = S0:Lerp(hand(), t) + V(0, sin(t * 3.14) * 1.3, 0)
		o.put(pos, rx + t * 12.5, 0.5)
		if S.now - lp > 0.06 then
			lp = S.now
			bolt(pos, hand, { w = 0.06, j = 0.1, n = 2, br = 1, t = 0.04 })
		end
	end, ez["in"])()
	o.kill()
	a.katOn = true
	local h = hand()
	star(h, 1.1, "3d66ff")
	shock(h, 2.2, "6f92ff")
	burst(h, 30, 4, 0.12, STORM, 1, 3)
	kick(0.2)
	cb("sfx", "clang")
	cb("axe", { s = "home", e = e })
	times(4, 0.06, function()
		crackle(a)
	end)
	wait(0.3)
	to(a.p, { aR = 0, lean = 0 }, 0.3, ez.back)
	wait(0.2)
end

-- ---- the Taiga crew
-- Double Barrel. The first shot of a match shows the gun coming level, the second skips that
local function blast(e, cb)
	local a, v = by(e.by), by(e.to)
	local s, first, wide, P0 = a.s, not a.fired, S.wide, a.home
	local d = dirTo(a, v)
	local R = V(-d.Z, 0, d.X)
	local far, light = if wide then 1.75 else 1.8, S.dusk("24346e", 0.4, 0.5)
	local q = if (a.fired or 0) % 2 == 1 then 1 else -1
	a.fired = (a.fired or 0) + 1
	local turn, B = face(a, v), head(v)
	local fin = B
	if e.r == "fort" then
		fin = flat(B - d * 1.05, 0.95)
	elseif e.r == "mirror" then
		fin = B - d * 1.05
	elseif e.r == "dodge" then
		fin = flat(B + d * 3, B.Y + 0.2)
	elseif e.r == "catch" then
		fin = flat(B, 2.45 * v.s)
	end
	a.aimP = math.clamp(math.atan2(fin.Y - 1.35 * s, math.max(1, (fin - P0).Magnitude - s)), -0.3, 0.4)
	if first then
		cb("film", { t = "Double Barrel", k = "blast" })
		only({ a })
		light(1)
		a.p.turn = turn
		-- 1. he snaps the barrels shut and brings them level
		local function spot(u, w, y)
			return flat(P0) + (d * u + R * w + V(0, y, 0)) * s
		end
		local off = if wide then 0 else S.H * 0.03
		look(spot(2.6 * far, -1.75 * far, 2.15), spot(if wide then 0.1 else 0.35, 0.1, if wide then 1.02 else 1.32), 3, true, off)
		look(spot(2.05 * far, -1.5 * far, 2.1), spot(if wide then 0.35 else 0.62, 0.05, if wide then 1 else 1.36), 1.3, false, off)
		wait(0.16)
		cb("sfx", "cock")
		to(a, { aimK = 1 }, 0.3, ez.io)
		to(a.p, { lean = 0.05 }, 0.3, ez.io)
		wait(0.36)
		cb("sfx", "tick")
		wait(0.34)
		-- 2. straight back to the fight, gun already level
		only(nil)
		arena()
		cb("filmoff")
		tw(0.3, function(t)
			light(1 - t)
		end)
		wait(0.12)
	else
		to(a.p, { turn = turn, lean = 0.05 }, 0.24, ez.io)
		to(a, { aimK = 1 }, 0.24, ez.io)
		cb("sfx", "cock")
		wait(0.34)
	end
	-- they threw at him: the shot goes through their snowball
	local his, vs, giant = nil, nil, e.pierce == 2
	if T(e.pierce) then
		to(v.p, { turn = face(v, a), aR = if giant then -2.95 else -3.6, aL = -2.2, lean = -0.28, sq = 0.12 }, 0.2, ez.back)
		wait(0.26)
		go(function()
			to(v.p, { aR = -0.3, aL = 0.4, lean = 0.4, sq = -0.14 }, 0.09, ez.out)()
			to(v.p, { aR = 0, aL = 0, lean = 0, sq = 0, turn = 0 }, 0.5, ez.back)
		end)
		v:setAmmo(math.max(0, v.ammo - (if giant then 3 else 1)))
		his, vs = Avatar.prop("snowball", if giant then 1.1 else 0.48), head(v)
		his.put(CFrame.new(vs))
		cb("sfx", "whoosh")
	end
	local M0 = a:tip(V(q * 0.075, 0, 1.24))
	local gd = (M0 - a:tip(V(q * 0.075, 0, 0.4))).Unit
	cb("sfx", "blast")
	star(M0, 0.8 * s, "8fc4ff")
	shock(M0, 1.5 * s, "cfe6ff")
	for i = 0, 3 do
		burst(M0 + gd * 0.25 * i, 9, 2.6, 0.13 - 0.015 * i, { "ffffff", "dcecff", "8fb8ff" }, 0.5, 1.5)
	end
	kick(0.32)
	go(function()
		to(a, { rec = 1 }, 0.045, ez.out)()
		to(a, { rec = 0 }, 0.34, ez.io)
	end)
	go(function()
		to(a.p, { lean = -0.16, sq = 0.07 }, 0.05, ez.out)()
		to(a.p, { lean = 0.05, sq = 0 }, 0.34, ez.io)
	end)
	local ball, gl = S.bit("cfdcff", V(0.34, 0.34, 0.68), CFrame.lookAt(M0, fin), true, Enum.PartType.Ball), glow("5f8dff", 1.1, M0, 0.7)
	local t0, t1, tr = Instance.new("Attachment", ball), Instance.new("Attachment", ball), Instance.new("Trail")
	t0.Position, t1.Position = V(0, 0.4, 0), V(0, -0.4, 0)
	tr.Attachment0, tr.Attachment1, tr.Lifetime, tr.FaceCamera, tr.LightInfluence = t0, t1, 0.28, true, 0
	tr.Color, tr.Transparency, tr.WidthScale, tr.Parent = ColorSequence.new(Color3.fromHex("bcd4ff")), NumberSequence.new(0.3, 1), NumberSequence.new(1, 0.2), ball
	local dist, meet, broke = (fin - M0).Magnitude, 0.46, false
	tw(0.26 + dist * 0.024, function(t)
		local p = M0:Lerp(fin, t)
		ball.CFrame = CFrame.new(p * U)
		gl.pos(p)
		if his and not broke then
			local u = math.min(1, t / meet)
			his.put(CFrame.new(vs:Lerp(M0:Lerp(fin, meet), u) + V(0, sin(u * 3.14) * 0.25, 0)) * CFrame.Angles(u * 6, 0, 0))
			if t >= meet then
				broke = true
				his.kill()
				cb("sfx", "shatter")
				burst(p, if giant then 80 else 52, if giant then 7 else 5.4, if giant then 0.2 else 0.15, { "ffffff", "dcecff", "a9c6f5" }, 0.8, 4)
				times(3, 0.03, function(i)
					shock(p, 1.6 + i * 1.1, if i % 2 == 1 then "8fb8ff" else "ffffff")
				end)
				star(p, if giant then 1.1 else 0.8, "8fc4ff")
				kick(0.2)
				S.scale = 0.2
				after(0.075, function()
					S.scale = 1
				end)
				cb("pierce", e)
			end
		end
	end, ez.lin)()
	S.scale = 1
	ball.Transparency = 1
	gl.kill()
	after(0.3, function()
		ball:Destroy()
	end)
	-- 3. it lands
	if e.r == "hit" then
		to(v, { fort = -0.4 }, 0.1)
		burst(fin, if T(e.gd) then 74 else 46, if T(e.gd) then 7.5 else 6, 0.16, { "ffffff", "cfe0ff", "7ea6ff" })
		hitFx(v, true, function()
			cb("hit", { id = v.id, n = e.n, by = a.id, gd = T(e.gd) })
		end, if T(e.gd) then "ff4a2a" else "5f8dff", 0.95)
		if T(e.bleed) then
			after(0.3, function()
				burst(head(v), 26, 2.6, 0.12, { "ff2f55", "b46bff", "ffc2d2" }, 0.8, 7)
				cb("bleeding", { id = v.id })
			end)
		end
	elseif e.r == "fort" then
		burst(fin, 22, 3.6, 0.13)
		shock(fin, 1.2)
		fortHolds(v)
		cb("block", { to = v.id })
	elseif e.r == "mirror" then
		shock(fin, 2.2, "7fdcff")
		burst(fin, 26, 4, 0.12, { "bff0ff", "ffffff" })
		cb("sfx", "clang")
		cb("block", { to = v.id })
	elseif e.r == "catch" then
		W.caught(v, fin, 1, cb)
	else
		cb("dodge", { to = v.id })
	end
	wait(if e.r == "hit" and T(e.bleed) then 1.5 else 0.3)
	to(a, { aimK = 0 }, 0.3, ez.io)
	to(a.p, { lean = 0, turn = 0 }, 0.32, ez.back)
	wait(0.15)
end
-- Rage: he gathers himself, rears up and lets it out
local function rage(e, cb)
	local a = by(e.by)
	local s, P0, wide = a.s, a.home, S.wide
	local far = if wide then 1.15 else 1.85
	local D0 = V(if P0.X > 0 then -0.3 else 0.3, 0, 0.95).Unit
	local R, light = V(D0.Z, 0, -D0.X), S.dusk("3a1220", 0.34, 0.36)
	local function spot(u, w, y)
		return flat(P0) + (D0 * u + R * w + V(0, y, 0)) * s
	end
	local off, red, white = if wide then 0 else S.H * 0.04, { "ff3b1f", "ff8a3a", "ffffff" }, { "ffffff", "dfe6f5" }
	cb("film", { t = "Rage", k = "rage" })
	only({ a })
	light(1)
	a.p.turn = lerpA(0, math.atan2(D0.X, D0.Z) - a.yaw, 1)
	look(spot(3.5 * far, -0.9 * far, 0.75), spot(0, 0, 1.25), 3, true, off)
	look(spot(2.5 * far, -0.45 * far, 0.95), spot(0, 0.02, 1.5), 2.4, false, off)
	cb("sfx", "bgrowl")
	to(a.p, { lean = 0.5, aR = 0.35, aL = 0.35, sq = 0.14 }, 0.2, ez.io)
	local stop = keep(0.05, function()
		burst(spot(rr(-0.6, 0.6), rr(-1.2, 1.2), 0.08), 2, 0.6, 0.07, red, 4.5, -1.2)
	end)
	wait(0.16)
	a.rage = true
	local eye = {}
	for _, q in { -1, 1 } do
		local g = glow("ff2a12", 0.1, head(a) + D0 * 0.5 * s + R * q * 0.19 * s, 1)
		tw(0.18, function(t)
			g.size(0.1 + 0.6 * s * t)
		end)
		table.insert(eye, g)
	end
	wait(0.28)
	-- the roar
	for _, g in eye do
		g.kill()
	end
	look(spot(3.1 * far, 0.3 * far, 0.6), spot(0, 0, 1.62), 2, true, off)
	look(spot(2.75 * far, 0.3 * far, 0.6), spot(0, 0, 1.62), 2, false, off)
	to(a.p, { lean = -0.34, aR = -2.5, aL = -2.5, sq = -0.2, hop = 0.12 }, 0.16, ez.back)
	cb("sfx", "bear")
	kick(0.6)
	for i = 0, 5 do
		after(0.03 + i * 0.11, function()
			local m = head(a) + D0 * 0.75 * s - V(0, 0.12 * s, 0)
			shock(m, 2 + i * 0.35, if i % 2 == 1 then "ff8a6a" else "ffffff")
			burst(m, 9, 5.5, 0.1, white, 0.35, 1)
			if i % 2 == 1 then
				kick(0.42)
			end
			for _ = 1, 5 do
				burst(spot(rr(-2.4, 1.2), rr(-2.6, 2.6), rr(2.6, 4)), 2, 0.8, 0.13, white, -0.2, 7)
			end
		end)
	end
	a.p.sway = 0.3
	wait(0.8)
	a.p.sway = 0
	stop()
	only(nil)
	arena()
	cb("filmoff")
	wait(0.07)
	to(a.p, { turn = 0, lean = 0, aR = 0, aL = 0, sq = 0, hop = 0 }, 0.3, ez.back)
	kick(0.3)
	times(3, 0.06, function(i)
		shock(ground(a), 2.6 + i * 1.3, if i % 2 == 1 then "ffffff" else "ff3b1f", true)
	end)
	cb("raging", e)
	tw(0.4, function(t)
		light(1 - t)
	end)
	for _ = 1, e.n or 0 do
		local p = P0 + V(rr(-0.4, 0.4), 5.4, 0.3)
		go(function()
			fly(p, P0 + V(0.8, 0.2, 0.3), false, 0.4)
			a:setAmmo(full(a))
			cb("sfx", "crunch")
		end)
		wait(0.16)
	end
	wait(0.42)
end
-- hurt by his rival: he glares back across the ice and shakes a fist. His next hit on him takes 2 lives
local function grudge(e, cb)
	local a, o = by(e.id), nil
	for _, x in avs do
		if x ~= a and not x.dead and x.ci == (if a.ci == 24 then 23 else 24) then
			o = x
		end
	end
	S.focus(head(a), 0.24, 1.1)
	wait(0.12)
	cb("sfx", "bgrowl")
	cb("feud", e)
	to(a.p, { turn = if o then face(a, o) else 0, lean = 0.22, sq = 0.08 }, 0.18, ez.back)
	for i = 0, 2 do
		shock(head(a), 1.5 + i * 0.5, if i % 2 == 1 then "ffffff" else "ff5a3a")
		burst(head(a), 10, 2.6, 0.11, { "ff5a3a", "ffb08a", "ffffff" }, 1, 2)
		to(a.p, { aL = -2.5 }, 0.12, ez.out)()
		to(a.p, { aL = -1.8 }, 0.1)()
	end
	wait(0.3)
	to(a.p, { turn = 0, lean = 0, sq = 0, aL = 0 }, 0.3, ez.io)
	wait(0.25)
end
-- Pounce: a wiggle, a very high leap, and three quick swipes
local function pounce(e, cb)
	local a, v = by(e.by), by(e.to)
	local s, P0 = a.s, a.home
	local d = dirTo(a, v)
	local top = if e.r == "fort" then 1.05 else 1.75 * v.s
	local F = v.home - d * (if e.r == "fort" then 1.0 else 0.42) * v.s
	if e.r == "dodge" then
		F += d * 1.7
	end
	to(a.p, { turn = face(a, v), lean = 0.7, sq = 0.3, aR = -1.1, aL = -1.1 }, 0.2, ez.io)
	cb("sfx", "crunch")
	for i = 0, 5 do
		a.shimmy = (if i % 2 == 1 then 0.07 else -0.07) * U
		wait(0.055)
	end
	a.shimmy = nil
	S.focus(head(v), 0.24, 0.75)
	cb("sfx", "whoosh")
	burst(flat(P0, 0.15), 26, 3.6, 0.14)
	to(a.p, { sq = -0.32, aR = -2.7, aL = -2.7, lean = 0.95 }, 0.1, ez.out)
	a.run = F
	local T0, hi = if e.r == "dodge" then 0 else top, math.max(2.6, top + 1.1)
	tw(0.4, function(t)
		a.pos = P0:Lerp(F, t)
		a.p.hop = (T0 * t + sin(t * 3.14) * hi) / s * 0.72
		if rnd() < 0.5 then
			burst(V(a.pos.X, a.p.hop * s + 0.5, a.pos.Z), 1, 0.5, 0.08, nil, 0.2, 2)
		end
	end, ez.lin)()
	if e.r == "hit" then
		to(v, { fort = -0.4 }, 0.1)
		to(a.p, { lean = 0.6, sq = 0.15 }, 0.06)
		local m = head(v)
		local right = workspace.CurrentCamera.CFrame.RightVector
		for i = 0, 2 do
			local c = S.crescent(if i == 1 then "8fdcf5" else "ffffff", m + away(m) * 0.9 + right * (i - 1) * 0.26 * v.s, 0.5 + (i - 1) * 0.12)
			tw(0.3, function(t)
				c.set(0.55 * v.s * (0.4 + 0.6 * math.min(1, t * 4)), 0.62 * v.s * (0.3 + 0.7 * math.min(1, t * 4)), 1 - t * t)
				if t >= 1 then
					c.kill()
				end
			end)
			cb("sfx", "slash")
			to(a.p, { aR = if i % 2 == 1 then -2.6 else -0.6, aL = if i % 2 == 1 then -0.6 else -2.6 }, 0.06)
			wait(0.07)
		end
		local soft = T(e.soft)
		burst(m, if soft then 60 else 36, if soft then 6.5 else 5, 0.14, { "ffffff", "cfeefa", "8fdcf5" })
		if soft then
			cb("soft", e)
		end
		hitFx(v, soft, function()
			cb("hit", { id = v.id, n = e.n, by = a.id })
		end, "7fd4ee")
	elseif e.r == "fort" then
		burst(flat(F, 1), 30, 3.6, 0.15)
		fortHolds(v)
		cb("block", { to = v.id })
	elseif e.r == "mirror" then
		shock(head(v), 2.2, "7fdcff")
		cb("sfx", "clang")
		cb("block", { to = v.id })
	else
		cb("dodge", { to = v.id })
	end
	wait(0.22)
	local h0 = a.p.hop
	to(a.p, { turn = a.p.turn + (if a.p.turn > 0 then -6.283 else 6.283), lean = 0.2, aR = -0.6, aL = -0.6, sq = -0.1 }, 0.45, ez.io)
	tw(0.45, function(t)
		a.pos = F:Lerp(P0, t)
		a.p.hop = h0 * (1 - t) + sin(t * 3.14) * 1.1
	end, ez.lin)()
	a.run, a.p.hop, a.p.turn = nil, 0, lerpA(0, a.p.turn, 1)
	burst(flat(P0, 0.12), 18, 2.6, 0.12)
	cb("sfx", "crunch")
	go(function()
		to(a.p, { turn = 0, lean = 0, aR = 0, aL = 0, sq = 0.18 }, 0.08)()
		to(a.p, { sq = 0 }, 0.25, ez.back)
	end)
	wait(0.25)
end
-- Antler catch: head down, antlers out. Snowballs thud in and roll down onto his pile
local function antler(e, cb)
	local a = by(e.by)
	local h = head(a)
	cb("sfx", "fort")
	to(a.p, { lean = 0.3, sq = 0.2, aR = -0.4, aL = -0.4 }, 0.16, ez.out)
	for i = 0, 3 do
		a.p.sway = 0.6
		burst(V(a.home.X + (if i % 2 == 1 then 0.5 else -0.5) * a.s, 0.12, a.home.Z + 0.2), 9, 2.2, 0.11)
		wait(0.09)
	end
	a.p.sway = 0
	local tp = V(h.X, 2.4 * a.s, h.Z)
	shock(tp, 1.9, "ffe2a6")
	star(tp + V(0, 0, 0.3), 0.5, "ffd98a")
	cb("sfx", "tick")
	for _ = 1, e.n or 0 do
		go(function()
			fly(V(h.X, 3.6, h.Z), V(a.home.X + 0.8, 0.2, a.home.Z + 0.3), false, 0.32)
			a:setAmmo(full(a))
		end)
		wait(0.1)
	end
	wait(0.25)
end
function W.caught(a, p, n, cb)
	burst(p, 16, 2.4, 0.11)
	shock(p, 1.2, "ffe2a6")
	cb("sfx", "block")
	go(function()
		to(a.p, { sq = 0.26 }, 0.05, ez.out)()
		to(a.p, { sq = 0.1 }, 0.2, ez.back)
	end)
	local g, e = Avatar.prop("snowball", if n > 1 then 0.68 else 0.38), V(a.home.X + 0.75 * a.s, 0.25, a.home.Z + 0.35)
	g.put(CFrame.new(p))
	after(0.22, function()
		tw(0.4, function(t)
			g.put(CFrame.new(p:Lerp(e, t) + V(0, sin(t * 3.14) * 0.35, 0)))
		end, ez.io)()
		g.kill()
		a:setAmmo(math.min(6, a.ammo + n))
	end)
	cb("catch", { id = a.id, n = n })
end
-- a strip of cloth goes round and round until the bleeding stops
local function bandage(a, cb, e)
	local L = {}
	for i = 1, 3 do
		L[i] = S.hoop(0.62, 0.1, 0.14, "fff3e2", false, 22)
	end
	local cf = CFrame.new(a.home) * CFrame.Angles(0, 0, 0.16)
	go(function()
		for _ = 1, 3 do
			cb("sfx", "whoosh")
			to(a.p, { aR = -1.5, aL = -0.5, lean = 0.14 }, 0.11)()
			to(a.p, { aR = -0.5, aL = -1.5, lean = 0.2 }, 0.11)()
		end
		to(a.p, { aR = 0, aL = 0, lean = 0 }, 0.22)
	end)
	go(function()
		tw(0.66, function(t)
			for i, o in L do
				o.put(cf * CFrame.new(0, (0.52 + (i - 1) * 0.15) * a.s, 0), a.s, math.clamp(t * 3 - i + 1, 0, 1), 0.9)
			end
		end, ez.lin)()
		if e then
			cb("bandage", e)
		end
		burst(flat(a.home, 0.9 * a.s), 16, 2, 0.1, { "ffffff", "7dffb0", "fff3e2" }, 1, 1.5)
		shock(flat(a.home, 0.9 * a.s), 1.4, "7dffb0")
		wait(0.7)
		tw(0.35, function(t)
			for _, o in L do
				o.op(1 - t)
				if t >= 1 then
					o.kill()
				end
			end
		end)
	end)
end

-- ---- the King
-- kneeling: they crouch with their head down, and two red bands hold them there
local function kneel(ids)
	for _, a in avs do
		local on = not a.dead and table.find(ids, a.id) ~= nil
		if on and not a.kn then
			a.kn = true
			local b = { S.hoop(0.78, 0.05, 0.05, "ff2a3c", true, 26), S.hoop(0.7, 0.05, 0.05, "ff2a3c", true, 26) }
			a.bands, a.bandK = b, 2.2
			tw(0.35, function(t)
				a.bandK = 2.2 - 1.2 * t
			end, ez.out)
			to(a, { bow = 1 }, 0.24, ez.back)
			burst(ground(a), 18, 2.6, 0.12)
		elseif not on and a.kn then
			a.kn = false
			local b = a.bands
			a.bands = nil
			tw(0.3, function(t)
				for i, o in b do
					o.put(CFrame.new(flat(a.home, (0.15 + i * 0.4) * a.s)), a.s * (1 + t * 0.8))
					o.op(0.85 * (1 - t))
					if t >= 1 then
						o.kill()
					end
				end
			end)
			to(a, { bow = 0 }, 0.32, ez.io)
		end
	end
end
function W.kneeling(players)
	local L = {}
	for _, p in players do
		if T(p.knee) and T(p.alive) then
			table.insert(L, p.id)
		end
	end
	kneel(L)
end
local function kneelAdd(id)
	local L = { id }
	for _, x in avs do
		if x.kn then
			table.insert(L, x.id)
		end
	end
	kneel(L)
end
-- the cutscene, on his first Impale of a match: he calls the red storm, looks up, and is gone. Then the sky lights up with him in it
local function impaleFilm(a, v, e, cb, o)
	local P0, d, tl, trail, back0 = o.P0, o.d, o.tl, o.trail, o.back0
	local s, wide = a.s, S.wide
	local far = if wide then 1.35 else 2.15
	local light = S.dusk("2a0a18", 0.42, 0.4)
	local D0 = V(if P0.X > 0 then 0.34 else -0.34, 0, 0.94).Unit
	local R0 = V(D0.Z, 0, -D0.X) * (if P0.X > 0 then -1 else 1)
	local function spot(u, w, y)
		return flat(P0) + (D0 * u + R0 * w + V(0, y, 0)) * s
	end
	local function see(u, w, y, ly, k, snap)
		look(spot(u * far, w * far, y), spot(0, 0, ly), k, snap, if wide then 0 else S.H * 0.03)
	end
	-- red mist behind whatever the camera looks at, so he stands out against it
	local function fogs(l, c, k)
		local bk = flat(l - c).Unit
		local L = {}
		for i, q in { { 0, 1.6, 8.5, "c2182f", 0.5 }, { -2.1, 3, 5.6, "7a1040", 0.45 }, { 2, 0.9, 5.4, "ff3a2a", 0.3 } } do
			L[i] = { glow(q[4], q[3] * k, flat(l) + bk * 3.4 * k + V(-bk.Z * q[1] * k, q[2] * k, bk.X * q[1] * k), q[5]), flat(l) + bk * 3.4 * k + V(-bk.Z * q[1] * k, q[2] * k, bk.X * q[1] * k) }
		end
		return {
			off = function()
				for _, q in L do
					q[1].kill()
				end
			end,
			move = function(by_)
				for _, q in L do
					q[1].pos(q[2] + by_)
				end
			end,
		}
	end
	only({ a })
	cb("film", { t = "Impale", k = "king" })
	light(1)
	local gr = ground(a)
	local M1 = fogs(spot(0, 0, 1.6), spot(4, 1.7, 1), s)
	-- 1. the trident goes up, and the storm answers twice
	a.p.turn = lerpA(0, math.atan2(D0.X, D0.Z) - a.yaw, 1)
	see(4.0, 1.7, 0.55, 1.95, 3, true)
	see(3.5, 1.35, 0.45, 2.05, 1.1)
	cb("sfx", "rumble")
	a.stab = { up = true, dn = 0, tilt = 0.05 }
	to(a.p, { aR = -2.5, aL = 0.3, lean = -0.1, sq = -0.05 }, 0.4, ez.back)
	to(a.stab, { dn = 0.62, tilt = 0 }, 0.4)
	wait(0.5)
	for i = 0, 1 do
		local X, big = V(P0.X + rr(-1.6, 1.6), 11, P0.Z - 2.4), i == 1
		cb("sfx", if big then "thunder2" else "thunder")
		flash(if big then 1 else 0.7)
		kick(if big then 0.55 else 0.3)
		redBolt(X, tl, if big then 0.16 else 0.09, if big then 0.5 else 0.32, 5)
		if big then
			redBolt(X + V(1.8, 0, 0), tl, 0.08, 0.36, 4)
			redArcs(a, 8)
		end
		shock(tl(), if big then 2.6 else 1.8, "ff2438")
		burst(tl(), if big then 40 else 18, 5, 0.12, RED, 1, 5)
		wait(if big then 0.42 else 0.34)
	end
	-- 2. he drives the butt of it into the ground
	to(a.stab, { dn = 0, tilt = 0.05 }, 0.13, ez["in"])
	to(a.p, { aR = -0.75, lean = 0.12, sq = 0.12 }, 0.13, ez["in"])
	wait(0.13)
	cb("sfx", "big")
	kick(0.6)
	times(3, 0.06, function(i)
		shock(gr, 2.6 + i * 1.8, if i % 2 == 1 then "ffffff" else "ff2438", true)
	end)
	burst(gr, 40, 5, 0.18)
	for i = 0, 5 do
		local t = i * 1.05 + rr(0, 0.4)
		redBolt(gr, V(gr.X + cos(t) * rr(1.4, 2.4) * s, 0.08, gr.Z + sin(t) * rr(1.2, 2) * s), 0.05, rr(0.26, 0.42), 2)
	end
	wait(0.3)
	-- 3. his face. The eyes catch fire
	to(a.p, { lean = 0.04, sq = 0, aR = 0 }, 0.15)
	see(if wide then 1.75 else 1.55, 0.42, 1.95, if wide then 1.84 else 2.02, 3, true)
	see(if wide then 1.5 else 1.3, 0.3, 1.98, if wide then 1.88 else 2.04, 1.4)
	local ey = {}
	for _, q in { -1, 1 } do
		local g = glow("ffcf2a", 0.02, spot(0.36, q * 0.1, 1.8), 0.95)
		tw(0.3, function(t)
			g.size(0.02 + 0.42 * s * t)
		end, ez.back)
		table.insert(ey, g)
	end
	cb("sfx", "charge")
	wait(0.6)
	for _, g in ey do
		g.kill()
	end
	M1.off()
	-- film from the trident's side
	local side = V(d.Z, 0, -d.X)
	local function pt(u, w, y)
		return flat(a.pos) + (d * u + side * w + V(0, y, 0)) * s
	end
	-- 4. he sinks back like a spring and levels the points at them
	a.p.turn = face(a, v)
	local c4, l4 = pt(3.0 * far * 0.8, 1.75 * far * 0.8, 0.75), pt(0.55, 0, 1.15)
	local M = fogs(l4, c4, s)
	look(c4, l4, 3, true)
	look(pt(2.6 * far * 0.8, 1.5 * far * 0.8, 0.6), l4, 1.2)
	to(a.p, { sq = 0.26, lean = 0.45, aR = 0.4, aL = -1.15 }, 0.3, ez.out)
	a.stab = { w = 0.1, g = 0.8 }
	tw(0.36, function(t)
		a.pos = P0:Lerp(back0, t)
		a.stab.w = lerp(0.1, 1.6, ez.io(t))
	end, ez.out)()
	times(5, 0.05, function()
		redBolt(tl, gr + d * rr(-0.6, 1.6) + side * rr(-1.2, 1.2), 0.035, 0.2, 2)
	end)
	kick(0.2)
	wait(0.24)
	-- and he's gone: straight past the camera
	cb("sfx", "whoosh")
	cb("sfx", "thunder2")
	flash(0.6)
	kick(0.6)
	burst(gr, 60, 6, 0.2)
	shock(gr, 3.8, "ff2438", true)
	to(a.p, { sq = -0.18, aR = -1.0, aL = 0.95, lean = 0.72 }, 0.1, ez.out)
	a.stab.w = 1.62
	tw(0.2, function(t)
		a.pos = back0:Lerp(P0 + d * 5.2 * s, t)
		a.p.hop = 0.3 * t
		trail()
	end, ez["in"])()
	M.off()
	-- 5. flat out across the snow, the camera racing backwards ahead of him
	local run0, run1, st = P0 + d * 1.2, v.home - d * (4.4 * s + 1), {}
	for i = 1, 18 do
		st[i] = { p = S.bit(if i % 3 == 0 then "ffffff" else "ff4a55", V(0.025, 0.025, rr(1.2, 2.6)), CFrame.new(0, -50, 0), true), u = rr(-3, 4), w = (if i % 2 == 1 then 1 else -1) * rr(0.75, 2.2), y = rr(0.2, 3) }
		st[i].p.Transparency = 0.25
	end
	a.pos = run0
	M = fogs(pt(0, 0, 0), pt(3.2, 1.7, 0), s * 1.1)
	redArcs(a, 5)
	local lb, along = 0, CFrame.Angles(0, math.atan2(d.X, d.Z), 0)
	tw(0.62, function(t)
		a.pos = run0:Lerp(run1, t)
		a.p.hop = 0.32 + sin(t * 6) * 0.05
		a.stab.w = 1.66
		M.move(a.pos - run0)
		local z = lerp(1, 0.84, t) * far * 0.98
		look(pt(3.1 * z, 1.75 * z, 0.62), pt(0.7, 0, if wide then 1.62 else 1.4), 3, true)
		for _, m in st do
			m.u -= 0.55
			if m.u < -3.5 then
				m.u = 4.5
			end
			m.p.CFrame = CFrame.new(pt(m.u, m.w, m.y) * U) * along
		end
		if t > lb then
			lb += 0.2
			redBolt(tl(), pt(rr(-1, 1.5), rr(-1.4, 1.4), 0), 0.05, 0.2, 2)
			cb("sfx", "whoosh")
		end
		trail()
	end, ez.lin)()
	for _, m in st do
		m.p:Destroy()
	end
	M.off()
	-- 6. from beyond the rival: they see it coming. The camera is off to the side, so nothing hides the points going in
	only({ v, a })
	local top, B = v.home - d * 6.4 * s, v.home - d * 0.9 * s
	local w2 = if wide then 7.2 else 12.5
	local cB, lB, off = flat(B + side * w2 * 0.84 + d * w2 * 0.54, if wide then 1.3 else 1.5), flat(B, if wide then 1.5 else 1.75), if wide then 0 else S.H * 0.02
	look(cB, lB, 3, true, off)
	look(cB:Lerp(lB, 0.08), lB, 1.5, false, off)
	local M2 = fogs(lB, cB, 1.25)
	to(v.p, { lean = -0.22 }, 0.15)
	a.pos, a.p.hop, a.p.aR = top, 0.3, -0.7
	a.stab.w = 1.62
	shock(ground(v), 1.8, "ff2438", true)
	wait(0.2)
	local film = { mid = top, h0 = 0.3 }
	-- 7. he pulls it out, stands over them, and gives the order
	local function shout()
		local st0, q = a.pos, v.home - d * 1.75 * s
		local wd2 = if wide then 1.5 else 2.35
		to(a.p, { lean = -0.12, aR = -2.45, aL = -0.5, sq = -0.06 }, 0.16)
		a.stab = { up = true, dn = 0.62, tilt = -0.12 }
		tw(0.16, function(t)
			a.pos = st0:Lerp(q, t)
			a.p.hop = lerp(a.p.hop, 0, t)
		end, ez.lin)
		-- low, over the rival's shoulder, looking up at him
		local function sp(u, w, y)
			return flat(v.home + d * u + side * w, y)
		end
		local lk = flat(q:Lerp(v.home, 0.27), 1.8 * s)
		look(sp(1.4 * wd2, 1.9 * wd2, 0.6), lk, 3, true, off)
		look(sp(1.25 * wd2, 1.7 * wd2, 0.65), lk, 1.1, false, off)
		M2.off()
		local M3 = fogs(q, sp(1.4 * wd2, 1.9 * wd2, 0.6), s)
		wait(0.34)
		-- the word itself: the sky splits, the ground jumps, and down they go
		cb("KNEEL")
		cb("sfx", "kneelyell")
		flash(1)
		kick(0.9)
		to(a.p, { lean = 0.3, sq = -0.12, aL = -1.5 }, 0.09, ez.out)
		times(4, 0.11, function(i)
			shock(head(a) + d * 0.3, 2.2 + i * 1.5, if i % 2 == 1 then "ffd9d0" else "ff2438")
		end)
		local back = flat(lk - sp(1.4 * wd2, 1.9 * wd2, 0.6)).Unit
		local sr = V(-back.Z, 0, back.X)
		times(5, 0.13, function()
			redBolt(flat(q + back * 2 + sr * rr(-3.4, 3.4), 8 * s), flat(q + back * 2 + sr * rr(-3.4, 3.4), 0.1), 0.13, 0.36, 4)
			kick(0.45)
		end)
		wait(0.52)
		-- cut wide and side on as the order lands: him standing over them, and them going down
		local w3 = if wide then 7.6 else 12.6
		local kl = flat(v.home - d * 0.85 * s, if wide then 1.75 else 1.6)
		local kp = flat(kl + side * w3 * 0.76 + d * w3 * 0.62, 0.9)
		M3.off()
		local M5 = fogs(kl, kp, 1.3)
		look(kp, kl, 3, true, -off)
		look(kp:Lerp(kl, 0.12), kl, 1.3, false, -off)
		flash(0.6)
		kneelAdd(v.id)
		cb("sfx", "big")
		kick(0.8)
		shock(ground(v), 3.4, "ff2438", true)
		burst(ground(v), 46, 5, 0.2)
		redArcs(v, 8)
		wait(1.0)
		M5.off()
	end
	function film.land()
		S.scale = 0.35
		wait(0.2)
		S.scale = 1
		wait(0.42)
		if (e.res or e.r) == "hit" and not v.dead then
			shout()
		else
			M2.off()
		end
		only(nil)
		if not v.dead then
			to(v.p, { lean = 0 }, 0.2)
		end
		cb("filmoff")
		arena()
		light(0.55)
	end
	function film.done()
		tw(0.4, function(t)
			light(0.55 * (1 - t))
		end)()
	end
	return film
end
-- the lunge: he sinks back, then throws himself forward, low and flat out, with the trident levelled at them
local function impale(e, cb)
	local a, v = by(e.by), by(e.to)
	local P0, sz, r = a.home, a.s, e.res or e.r
	local d = dirTo(a, v)
	local f = v.home - d * ((if r == "broke" or r == "fort" then 2.95 else 2.4) * sz + math.max(0, v.s - 1) * 0.8)
	local function tl()
		return a:tip(V(0, 2.46, 0))
	end
	local back0 = P0 - d * 0.45
	local mid, h0, film = back0, 0, nil
	local function trail()
		burst(tl(), 2, 0.6, 0.1, RED, 0.2, -0.5)
		burst(V(a.pos.X, 0.12, a.pos.Z), 2, 2.2, 0.14)
	end
	if not a.leapt then
		a.leapt = true
		film = impaleFilm(a, v, e, cb, { P0 = P0, d = d, tl = tl, trail = trail, back0 = back0 })
		mid, h0 = film.mid, film.h0
	else
		to(a.p, { turn = face(a, v) }, 0.14)
		a.stab = { w = 0.2, g = 0.8 }
		to(a.p, { sq = 0.24, lean = 0.42, aR = 0.35, aL = -1.1 }, 0.22, ez.out)
		cb("sfx", "charge")
		times(4, 0.05, function()
			redBolt(tl, V(a.home.X + rr(-1.2, 1.2), 0.05, a.home.Z + rr(-0.6, 0.6)), 0.025, 0.16, 2)
		end)
		shock(ground(a), 2.6, "ff2438", true)
		tw(0.3, function(t)
			a.pos = P0:Lerp(back0, ez.out(t))
			a.stab.w = lerp(0.2, 1.62, ez.io(t))
		end, ez.lin)()
		S.focus(head(v), 0.24, 0.4)
		cb("sfx", "whoosh")
		kick(0.3)
		burst(ground(a), 40, 5, 0.18)
		to(a.p, { sq = -0.16, aR = -1.1, aL = 0.9, lean = 0.62 }, 0.12, ez.out)
	end
	cb("sfx", "slash")
	if film then
		to(a.p, { aR = -1.6 }, 0.2, ez["in"])
	end
	tw(if film then 0.2 else 0.26, function(t)
		a.pos = mid:Lerp(f, t)
		a.p.hop = lerp(h0, 0.05, t) + (if film then 0 else sin(t * 3.14) * 0.35)
		trail()
	end, ez["in"])()
	to(a.p, { aR = -1.75, lean = 0.7 }, 0.05, ez.out)
	S.stop(if film then 150 else 90)
	kick(0.7)
	cb("sfx", "hammer")
	cb("sfx", "zap")
	flash(0.45)
	local g, c = ground(v), head(v)
	if r == "broke" or r == "fort" then
		c = flat(v.home - d, 0.8)
	end
	times(3, 0.05, function(i)
		shock(g, 2.4 + i * 1.5, if i % 2 == 1 then "ffffff" else "ff2438", true)
	end)
	burst(c, 44, 5.6, 0.17, RED, 1, 4)
	for i = 0, 5 do
		local t = i / 6 * 6.28 + rr(0, 0.6)
		redBolt(c, V(g.X + cos(t) * rr(1.3, 2.1), 0.08, g.Z + sin(t) * rr(1, 1.7)), 0.045, rr(0.24, 0.42), 2)
	end
	if r == "hit" then
		to(v, { fort = -0.4 }, 0.1)
		hitFx(v, true, function()
			cb("hit", { id = v.id, n = e.n, by = a.id })
		end, "ff2438")
		redArcs(v, 8)
	elseif r == "broke" or r == "fort" then
		to(v, { fort = -0.5 }, 0.1)
		burst(flat(v.home, 0.8), 60, 6, 0.24)
		cb("broke", { to = v.id })
	elseif r == "mirror" then
		shock(head(v), 2.2, "bff0ff")
		cb("sfx", "clang")
		cb("block", { to = v.id })
	else
		cb("dodge", { to = v.id })
	end
	if film then
		film.land()
		wait(0.05)
	else
		wait(0.34)
	end
	if T(e.knee) then
		if not film then
			cb("sfx", "kneelyell")
		end
		kneelAdd(v.id)
		cb("knee", { to = v.id, by = a.id })
	end
	-- he pulls it free and springs back
	local h1, p1 = a.p.hop, a.pos
	to(a.p, { lean = -0.2, aR = -1.2, aL = -0.4, sq = 0.1 }, 0.14)
	wait(0.12)
	a.stab = nil
	cb("sfx", "whoosh")
	tw(0.4, function(t)
		a.pos = p1:Lerp(P0, t)
		a.p.hop = lerp(h1, 0, t) + sin(t * 3.14) * 0.6
	end, ez.io)()
	a.p.hop = 0
	burst(ground(a), 20, 3, 0.14)
	kick(0.12)
	to(a.p, { turn = 0, aR = 0, aL = 0, lean = 0, sq = 0 }, 0.25)()
	if film then
		film.done()
	end
end
-- Human Shield: the blow stops on a wall of red lightning in front of him, and jumps to whoever he impaled
shieldFx = function(e, cb)
	local a, v = by(e.id), by(e.to)
	local c = flat(head(a), 1.15 * a.s)
	cb("sfx", "zap")
	flash(0.3)
	times(3, 0.05, function(i)
		shock(c, 1.6 + i * 0.8, if i % 2 == 1 then "ffd9d0" else "ff2438")
	end)
	redArcs(a, 5)
	local function Q()
		return head(v)
	end
	redBolt(c, Q, 0.11, 0.34, 4)
	redBolt(c, Q, 0.05, 0.42, 3)
	after(0.12, function()
		redArcs(v, 6)
		if e.r == "hit" then
			hitFx(v, (e.n or 0) > 1, function()
				cb("hit", { id = v.id, n = e.n, by = e.by })
			end, "ff2438")
		elseif e.r == "block" then
			burst(flat(v.home, 0.9), 24, 4, 0.16)
			cb("block", { to = v.id })
		else
			cb("dodge", { to = v.id })
		end
	end)
end
-- Broken Crown: a point snaps off, and the trident wakes up again
local function crownFx(e, cb)
	local a = by(e.id)
	local c = head(a) + V(0, 0.4 * a.s, 0)
	wait(0.3)
	cb("sfx", "shatter")
	burst(c, 26, 4.4, 0.13, { "c39a4a", "ffe2a0", "7a5f30" }, 1, 7)
	to(a.p, { lean = 0.35, sq = 0.14 }, 0.12)
	wait(0.3)
	cb("crown", e)
	times(3, 0.09, function(i)
		shock(ground(a), 2.2 + i * 1.3, if i % 2 == 1 then "ffffff" else "ff2438", true)
	end)
	cb("sfx", "thunder2")
	flash(0.5)
	times(4, 0.07, function()
		redBolt(V(a.home.X + rr(-1.5, 1.5), 9, a.home.Z - 1), function()
			return a:tip(V(0, 2.46, 0))
		end, 0.07, 0.24, 3)
	end)
	redArcs(a, 8)
	to(a.p, { lean = -0.15, sq = -0.1, aL = -2.2 }, 0.2, ez.back)
	kick(0.35)
	wait(0.65)
	to(a.p, { lean = 0, sq = 0, aL = 0 }, 0.3)()
end

-- ---- the round
local function bury(a, now)
	a:bury(now)
	a.rage = false
	if a.kn then
		kneel({})
	end
end
local function unbury(a)
	a.dead, a.fort = false, 0.16
	local s = a.p.sink
	tw(0.45, function(t)
		a.p.sink = s * (1 - t)
		a.moundK = math.max(0, 1 - t)
	end, ez.back)
	go(function()
		to(a.p, { aR = -2.8, aL = -2.8 }, 0.2)()
		wait(0.5)
		to(a.p, { aR = 0, aL = 0 }, 0.3)
	end)
end
local AIMED = { steal = 1, rush = 1, hammer = 1, edge = 1, sleigh = 1, frenzy = 1, ride = 1, thunder = 1, impale = 1, blast = 1, rage = 1, pounce = 1, antler = 1, gift = 1 }
local FILM = { sleigh = 1, ride = 1, thunder = 1, impale = 1, rage = 1 }
local POWER = { blast = blast, rage = rage, pounce = pounce, antler = antler, thunder = thunder, impale = impale, ride = ride, frenzy = frenzy, edge = edge }

function W.play(res, fin, cb0)
	local A, E = res.acts, res.events
	local function all(k)
		local L = {}
		for _, e in E do
			if e.e == k then
				table.insert(L, e)
			end
		end
		return L
	end
	local function one(k)
		return all(k)[1]
	end
	local function st(id)
		for _, p in fin.players do
			if p.id == id then
				return p
			end
		end
		return nil
	end
	local balls = {}
	for _, b in all("ball") do
		if b.res ~= "pierced" then
			table.insert(balls, b)
		end
	end
	local ko, blz, item, bump, drop, digs, toss, pows = one("ko"), all("blizzard"), one("item"), one("bump"), one("drop"), all("dig"), all("pass"), all("power")
	local over = T(fin.over)
	local function powk(k)
		local L = {}
		for _, e in pows do
			if e.k == k then
				table.insert(L, e)
			end
		end
		return L
	end
	local shs = all("shield")
	for _, a in avs do
		a.look, a.hsh = 0, 0
		for _, e in shs do
			if e.id == a.id then
				a.hsh += 1
			end
		end
	end
	local seen = {}
	-- a hit that costs nothing knocked the Horseman's pumpkin off, or was passed on to somebody kneeling
	local function cb(k, d)
		if k == "hit" and not T(d.n) then
			local h = by(d.id)
			if h and h.ci == 19 and h.c.pum then
				bare(h)
				return cb0("head", d)
			end
			for _, s in shs do
				if s.id == d.id and not seen[s] then
					seen[s] = true
					shieldFx(s, cb0)
					return cb0("shield", s)
				end
			end
		end
		cb0(k, d)
	end
	cb("reveal", res)
	local function done(ids)
		cb("done", ids)
	end
	local function cut(L, t)
		cb("cut", L)
		S.focus(head(by(L[1].by)), 0.3, 0.5)
		for _, e in L do
			local a = by(e.by)
			go(function()
				to(a.p, { aR = -2.9, aL = -2.9, hop = 0.35 }, 0.18, ez.out)()
				to(a.p, { aR = 0, aL = 0, hop = 0 }, 0.25)
			end)
			shock(V(a.pos.X, 0.1, a.pos.Z), 2.4, "ffd24a", true)
			burst(head(a), 16, 3.5, 0.09, { "ffd24a", "ffffff" })
		end
		wait(t)
	end
	-- the owl looks before anyone moves, unless a person already did it while picking
	local ey = {}
	for _, e in powk("eyes") do
		if not T(e.pre) then
			table.insert(ey, e)
		end
	end
	if #ey > 0 then
		cut(ey, 0.75)
		cb("night", true)
		local left = #ey
		for _, e in ey do
			go(function()
				gaze(by(e.by), cb)
				left -= 1
			end)
		end
		while left > 0 do
			wait(0.02)
		end
		wait(0.2)
		cb("night", false)
	end
	-- 1. guards go up
	local up = 0
	for _, a in avs do
		local x = A[a.id]
		if x then
			if x.was and x.was.t ~= "power" then
				x = x.was
			end
			if x.t == "block" then
				up = 2
				a:style("guard", 11)
				to(a, { fort = 1 }, 0.28, ez.back)
				to(a.p, { sq = 0.24, lean = 0.12 }, 0.25)
				burst(flat(a.home, 0.2), 10, 2, 0.1)
			elseif x.t == "mirror" then
				up = math.max(up, 1)
				a:style("guard", 11)
				tw(0.35, function(t)
					a.shK = math.max(0.01, t)
				end, ez.back)
				to(a.p, { aR = -1.5, aL = -1.5 }, 0.25)
				cb("sfx", "ice")
			end
		end
	end
	if up > 1 then
		cb("sfx", "fort")
	end
	wait(if up > 0 then 0.4 else 0.2)
	-- the snow bunny leaves a stand-in and ducks into the snow behind it, ears showing
	local dcy, dec, wr = powk("decoy"), {}, powk("wrath")
	if #dcy > 0 then
		if #wr == 0 then
			cut(dcy, 0.8)
		end
		for _, e in dcy do
			local a = by(e.by)
			local h = a.home
			local o = flat(h).Unit
			local d = Avatar.prop("prop_decoy", 0.01)
			local side = V(o.Z, 0, -o.X) * (if h.X > 0.4 then -0.95 else 0.95) * a.s
			a.dec = { prop = d, cf = CFrame.new(h) * CFrame.Angles(0, a.yaw, 0), pos = h }
			table.insert(dec, a)
			cb("sfx", "whoosh")
			burst(flat(h, 0.7), 44, 4, 0.17)
			a.run = h + side + o * 0.25
			a.extra = false
			go(function()
				tw(0.32, function(t)
					a.pos = h:Lerp(a.run, t)
					a.p.hop = sin(t * pi) * 0.7
					d.put(a.dec.cf, a.s * math.max(0.01, ez.back(t)))
				end)()
				burst(flat(a.run, 0.1), 18, 2.6, 0.12)
				to(a.p, { sink = -0.74 }, 0.2)
			end)
		end
		wait(0.6)
	end
	-- sliders dodge at the moment the first attack reaches them
	local sl = {}
	for _, e in powk("slide") do
		table.insert(sl, by(e.by))
	end
	local function slide()
		local L = sl
		sl = {}
		if #L > 0 then
			cb("sfx", "whoosh")
		end
		for _, a in L do
			local P0 = a.home
			local dir = if P0.X > 0.5 then -1 else 1
			go(function()
				tw(1.15, function(t)
					local q = sin(t * pi)
					a.pos = P0 + V(dir * q * 1.15, 0, 0)
					a.p.turn = t * pi * 2 * dir
					a.p.lean = q * 1.15
					if rnd() < 0.5 then
						burst(V(a.pos.X, 0.15, a.pos.Z), 2, 1.6, 0.09)
					end
				end, ez.io)()
				a.p.turn, a.p.lean = 0, 0
				a:setAmmo(full(a))
			end)
		end
	end
	local function fall(k)
		cb("ko", k)
		for _, id in k.ids do
			local a = by(id)
			bury(a)
			burst(flat(a.pos, 0.4), 50, 5, 0.2)
			shock(flat(a.home, 0.08), 2.6, "ffffff", true)
		end
		kick(0.3)
		wait(0.7)
	end
	-- 2. the legendary move, alone on stage. Its knockouts land before anyone else moves
	for i, e in wr do
		wrath(e, cb, i > 1, slide)
	end
	if #wr > 0 then
		local ids = {}
		for _, e in wr do
			table.insert(ids, e.by)
		end
		done(ids)
		local g = wr[#wr].ko
		if g and #g > 0 then
			fall({ ids = g, list = true })
			wait(0.35)
		end
		local h = {}
		for _, a in avs do
			local x = A[a.id]
			if x and x.t == "hold" and x.was and x.was.to then
				table.insert(h, a.id)
			end
		end
		if #h > 0 and not over then
			cb("hold", h)
			wait(0.55)
		end
	end
	-- 3. the other powers. Self-help together, then each one with a target takes its turn
	local sleighs = 0
	local function run(e)
		local a, v = by(e.by), if e.to then by(e.to) else nil
		local P0 = a.home
		local function hi(c)
			return V(a.pos.X, c, a.pos.Z)
		end
		if e.k == "patch" then
			for i = 0, 2 do
				burst(hi(0.3 + i * 0.5), 12, 1.6, 0.12, { "ffffff", "b6ffd6" })
				shock(hi(0.1), 1.6 + i * 0.5, "8dffbb", true)
				wait(0.13)
			end
			go(function()
				to(a.p, { sq = -0.25 }, 0.12)()
				to(a.p, { sq = 0 }, 0.4, ez.back)
			end)
			cb("heal", e)
		elseif e.k == "gift" then
			local g = present()
			tw(0.5, function(t)
				g.put(CFrame.new(P0.X, 7 * (1 - t) + 1.2, P0.Z + 0.9 * a.s))
			end, ez["in"])()
			g.kill()
			local p = V(P0.X, 1.2, P0.Z + 0.9 * a.s)
			burst(p, 44, 5, 0.13, { "ffd24a", "ffffff", "22b573" })
			shock(p, 2.2, "ffd24a")
			kick(0.12)
			cb("item", { id = e.by, k = e.item })
			wait(0.5)
		elseif e.k == "steal" then
			to(a.p, { turn = face(a, v), aR = -1.5, aL = -1.5 }, 0.2)
			for _ = 1, e.n or 0 do
				v:setAmmo(math.max(0, v.ammo - 1))
				cb("sfx", "pick")
				go(function()
					fly(head(v), head(a), false, 0.5)
					a:setAmmo(full(a))
				end)
				wait(0.13)
			end
			wait(0.45)
			to(a.p, { turn = 0, aR = 0, aL = 0 }, 0.25)
			cb("stole", e)
		elseif e.k == "rush" then
			local f = v.home:Lerp(P0, (1.1 * v.s * 0.8) / math.max(1.2, (P0 - v.home).Magnitude))
			a.run = f
			to(a.p, { turn = face(a, v), lean = 0.75 }, 0.14)
			cb("sfx", "whoosh")
			tw(0.42, function(t)
				a.pos = P0:Lerp(f, t)
				if rnd() < 0.7 then
					burst(hi(0.15), 3, 2, 0.12)
				end
			end, ez["in"])()
			if T(e.ok) then
				to(v, { fort = -0.4 }, 0.1)
				kick(0.25)
				hitFx(v, true, function()
					cb("hit", { id = v.id, n = e.n, by = a.id })
				end)
			else
				cb("dodge", { to = v.id })
			end
			wait(0.4)
			to(a.p, { lean = 0, turn = 0 }, 0.25)
			tw(0.32, function(t)
				a.pos = f:Lerp(P0, t)
				a.p.hop = math.abs(sin(t * 9)) * 0.15
			end, ez.io)()
			a.run, a.p.hop = nil, 0
		elseif e.k == "hammer" then
			W.hammer(a, v, e, cb, done)
		elseif e.k == "sleigh" then
			sleighs += 1
			sleighRide(e, cb, sleighs > 1)
		elseif POWER[e.k] then
			POWER[e.k](e, cb)
		end
	end
	local self, aimed, free = {}, {}, {}
	for _, e in pows do
		if e.k == "patch" or e.k == "slide" and #sl > 0 then
			table.insert(self, e)
		elseif AIMED[e.k] then
			table.insert(aimed, e)
		elseif e.k == "boulder" or e.k == "double" then
			table.insert(free, e)
		end
	end
	local T1 = if #aimed + #self > 3 then 0.65 else 0.85
	for i = 1, #self, 3 do
		local L = { table.unpack(self, i, math.min(#self, i + 2)) }
		cut(L, T1)
		local slid = false
		for _, e in L do
			slid = slid or e.k == "slide"
		end
		if #balls == 0 and #blz == 0 and slid and #sl > 0 then
			slide()
			wait(1)
		end
		local left, ids = #L, {}
		for _, e in L do
			table.insert(ids, e.by)
			go(function()
				run(e)
				left -= 1
			end)
		end
		while left > 0 do
			wait(0.02)
		end
		done(ids)
		wait(0.15)
	end
	for _, e in aimed do
		if FILM[e.k] or e.k == "blast" and not by(e.by).fired then
			cb("cue", { e })
			if e.k ~= "sleigh" then
				wait(0.26)
			end
		else
			cut({ e }, T1)
		end
		run(e)
		done({ e.by })
		wait(0.1)
	end
	-- 4. quiet moves: packing, passing, walking to the present or to a buried friend
	local grabs, q, load = {}, false, false
	for _, a in avs do
		local x = A[a.id]
		if x then
			local t = x.t
			if t == "frozen" then
				q = true
				a.p.sway = 0.35
				after(0.35, function()
					a.p.sway, a.iceK = 0, 0
					burst(head(a), 26, 4, 0.14, { "bdeeff", "ffffff" })
					cb("sfx", "ice")
				end)
			elseif t == "bandage" then
				local b
				for _, e in all("bandage") do
					if e.id == a.id then
						b = e
					end
				end
				bandage(a, cb, b)
			elseif t == "load" then
				load = true
				a:style("plant", 11)
				go(function()
					to(a.p, { lean = 0.75, aR = -0.5, aL = -0.5 }, 0.25)()
					burst(flat(a.home, 0.15), 8, 1.6, 0.09)
					wait(0.15)
					to(a.p, { lean = 0, aR = 0, aL = 0 }, 0.3)()
					a:setAmmo(full(a))
				end)
			elseif t == "dig" then
				a:style("sling", 11)
				local v, s = by(x.to), a.home
				local e = v.home:Lerp(s, 1.35 / math.max(1.4, (s - v.home).Magnitude))
				a.run = e
				to(a.p, { turn = face(a, v) }, 0.15)
				go(function()
					tw(0.55, function(u)
						a.pos = s:Lerp(e, u)
						a.p.hop = math.abs(sin(u * 12)) * 0.2
					end, ez.io)()
					for _ = 1, 4 do
						cb("sfx", "crunch")
						go(function()
							to(a.p, { lean = 0.7, aR = -1.6, aL = -0.4 }, 0.1)()
							to(a.p, { lean = 0.35, aR = -0.4, aL = -1.6 }, 0.1)
						end)
						burst(flat(v.home, 0.4), 7, 2.4, 0.1)
						wait(0.22)
					end
					to(a.p, { lean = 0, aR = 0, aL = 0 }, 0.2)
				end)
			elseif t == "grab" then
				a:style("sling", 11)
				table.insert(grabs, a)
			elseif t == "pass" then
				a:style("plant", 11)
				to(a.p, { turn = face(a, by(x.to)), aR = -1 }, 0.25)
			end
			q = q or t == "load" or t == "grab" or t == "dig" or t == "bandage"
		end
	end
	if load then
		cb("sfx", "crunch")
	end
	for _, a in grabs do
		local s = a.home
		local e = s * ((if #grabs > 1 then 1.02 else 0.95) / math.max(1, s.Magnitude))
		a.run = e
		to(a.p, { turn = lerpA(0, yawTo(s, V(0, 0, 0)) - a.yaw, 1) }, 0.15)
		tw(0.6, function(t)
			a.pos = s:Lerp(e, t)
			a.p.hop = math.abs(sin(t * 12)) * 0.2
		end, ez.io)
	end
	if q then
		wait(0.66)
	end
	if bump then
		cb("bump", bump)
		burst(V(0, 1, 0), 24, 4, 0.12, { "ffffff", "ffd24a" })
		shock(V(0, 1, 0), 1.8, "ffd24a")
		kick(0.2)
		for _, a in grabs do
			a.p.sway = 1
			tw(0.7, function(t)
				a.p.sway = 1 - t
			end)
			go(function()
				to(a.p, { lean = -0.4 }, 0.1)()
				to(a.p, { lean = 0 }, 0.4)
			end)
		end
		wait(0.45)
	end
	if #toss > 0 then
		for _, b in toss do
			local a, v = by(b.by), by(b.to)
			go(function()
				go(function()
					to(a.p, { aR = -2.4 }, 0.12)()
					to(a.p, { aR = 0 }, 0.3)
				end)
				to(v.p, { aR = -2.2, aL = -2.2 }, 0.25)
				a:setAmmo(math.max(0, a.ammo - 1))
				cb("sfx", "whoosh")
				fly(head(a), head(v), false, 0.55)
				to(v.p, { aR = 0, aL = 0 }, 0.25)
				v:setAmmo(full(v))
				cb("pass", b)
			end)
		end
		wait(0.6)
	end
	for _, b in blz do
		cb("blizzard", b)
		after(0.2, slide)
		local t0 = by(b.by)
		to(t0.p, { aR = -3, aL = -3 }, 0.2)
		tw(1.1, function()
			for _ = 1, 4 do
				burst(V(rr(-6, 5), rr(0.5, 3.4), rr(-5, 5)), 2, 5, 0.12, nil, 0.2, 2)
			end
			kick(0.12)
		end, ez.lin)()
		to(t0.p, { aR = 0, aL = 0 }, 0.3)
		for _, a in avs do
			local x, hh = A[a.id], nil
			for _, z in b.hit do
				if z[1] == a.id then
					hh = z
				end
			end
			if hh then
				hitFx(a, false, function()
					cb("hit", { id = a.id, n = hh[2], by = b.by })
				end)
			elseif x and (x.t == "block" or x.t == "mirror") then
				burst(head(a), 10, 2, 0.1)
			end
		end
		wait(0.5)
	end
	do
		local ids = {}
		for _, a in avs do
			local x = A[a.id]
			if x and (x.t == "load" or x.t == "pass" or x.t == "frozen") then
				table.insert(ids, a.id)
			end
		end
		done(ids)
	end
	-- 5. everyone winds up, then all the throws leave together
	if #balls > 0 then
		if #free > 0 then
			cb("cut", free)
		end
		for _, a in avs do
			local b
			for _, z in balls do
				if z.by == a.id then
					b = z
					break
				end
			end
			if b then
				local x = A[a.id]
				a:style("back", 11)
				to(a.p, { turn = face(a, by(if T(b.via) then b.via else b.to)) }, 0.3)
				to(a.p, { aR = if x.t == "giant" or T(b.rg) or a.ci == 5 and x.t == "power" then -2.95 else -3.9, aL = if x.t ~= "throw" or T(b.rg) then -2.95 else -1.1, lean = -0.3, sq = 0.14 }, 0.42, ez.back)
			end
		end
		wait(if #free > 0 then 0.8 else 0.52)
		slide()
		cb("throw", balls)
		local left, slowed, count = #balls, false, {}
		for i, b in balls do
			local second = (count[b.by] or 0) > 0
			count[b.by] = (count[b.by] or 0) + 1
			local x = A[b.by]
			local function toss1()
				local a, v = by(b.by), by(b.to)
				local g, zp, fury = T(b.g), T(b.zp), T(b.fury)
				wait((i - 1) * 0.05 + (if second then 0.22 else 0))
				if a.ci == 8 then
					a:style("swing", 26)
					after(0.45, function()
						if a.st == "swing" then
							a:style(nil)
						end
					end)
				end
				go(function()
					to(a.p, { aR = -0.35, aL = if g then -0.35 else 0.7, lean = 0.42, sq = -0.16 }, 0.1, ez.out)()
					to(a.p, { aR = 0, aL = 0, lean = 0, sq = 0 }, 0.42, ez.back)()
					to(a.p, { turn = 0 }, 0.25)
				end)
				if T(b.rg) then
					burst(head(a), 22, 3.4, 0.12, { "ff3b1f", "ffffff" }, 1, 3)
					cb("sfx", "bgrowl")
				end
				if zp then
					a.charged = false
					cb("spent", b)
					cb("sfx", "zap")
					crackle(a, 0.6)
					burst(head(a), 18, 3, 0.1, STORM, 1, 3)
				elseif fury then
					burst(head(a), 16, 2.6, 0.1, { "b46bff", "ffffff" }, 1, 3)
				end
				if x.t ~= "power" then
					a:setAmmo(math.max(0, a.ammo - (if g and not T(b.rg) then 3 else 1)))
				elseif not second then
					for _, e in pows do
						if e.by == b.by and T(e.cost) then
							a:setAmmo(math.max(0, a.ammo - e.cost))
						end
					end
				end
				local s = head(a) + V(0, 0.35, 0)
				if T(b.via) then
					local w = by(b.via)
					local d = w.dec
					local m = flat(d.pos, 1.05 * w.s)
					fly(s, m, g, (if g then 0.5 else 0.34) + (s - m).Magnitude * 0.028, zp, a)
					burst(m, 24, 4, 0.14)
					shock(m, 1.6, "ffd24a")
					star(m, 0.9)
					cb("decoy", b)
					tw(0.6, function(t)
						if w.dec then
							d.prop.put(d.cf * CFrame.Angles(0, 0, sin(t * 16) * 0.32 * (1 - t)), w.s)
						end
					end, ez.lin)
					if b.to == b.via then
						return
					end
					s = m
					wait(0.16)
					cb("sfx", "whoosh")
				end
				local e = head(v)
				local dist, dir = (e - s).Magnitude, flat(e - s).Unit
				if b.res == "block" or b.res == "mirror" then
					e = flat(e - dir * 1.05, 0.85)
				elseif b.res == "dodge" then
					e = flat(e + dir * 2.6, 0.1)
				elseif b.res == "catch" then
					e = flat(e, 2.42 * v.s) + V(dir.Z, 0, -dir.X) * (if i % 2 == 0 then 1 else -1) * 0.5 * v.s
				end
				if ko and table.find(ko.ids, b.to) and not slowed then
					slowed = true
					after(0.12, function()
						S.scale = 0.38
						S.focus(head(v), 0.42, 0.7)
					end)
				end
				local mineSlow = slowed
				fly(s, e, g, (if g then 0.56 else 0.38) + dist * (if zp then 0.034 else 0.028), zp, a)
				if b.res == "catch" then
					W.caught(v, e, if g then 2 else 1, cb)
				elseif b.res == "dodge" then
					burst(e, 14, 2.5, 0.1)
					cb("dodge", b)
				elseif b.res == "block" then
					burst(e, 18, 3, 0.11)
					shock(e, 1)
					go(function()
						to(v, { fort = 0.8 }, 0.06)()
						to(v, { fort = 1 }, 0.2)
					end)
					cb("block", b)
				elseif b.res == "mirror" then
					shock(e, 2.2, "7fdcff")
					burst(e, 16, 3, 0.09, { "bff0ff", "ffffff" })
					cb("mirror", b)
					fly(e, head(a), g, 0.42, zp, a)
					hitFx(a, g, function()
						cb("hit", { id = a.id, n = b.n, by = v.id })
					end)
				else
					if b.res == "smash" then
						burst(e, 40, 5, 0.2)
						to(v, { fort = -0.4 }, 0.1)
						cb("smash", b)
					end
					if b.fury == 2 then
						cb("sfx", "thunder2")
						flash(0.7)
						bolt(s, head(v), { w = 0.11, j = 0.11, n = 6, br = 5 })
						for k = 0, 6 do
							after(0.05 + k * 0.07, function()
								crackle(v, 0.7)
							end)
						end
					end
					hitFx(v, g or fury, function()
						if fury then
							cb("fury", b)
						end
						if T(b.gd) then
							cb("getback", b.by)
						end
						cb("hit", { id = v.id, n = b.n, by = a.id, gd = T(b.gd) })
					end, if b.fury == 2 then "3d66ff" elseif fury then "b46bff" else nil)
				end
				if mineSlow then
					S.scale = 1
				end
			end
			go(function()
				toss1()
				left -= 1
			end)
		end
		while left > 0 do
			wait(0.02)
		end
		S.scale = 1
	end
	if #balls > 0 or #blz > 0 then
		local ids = {}
		for _, b in balls do
			table.insert(ids, b.by)
		end
		for _, b in blz do
			table.insert(ids, b.by)
		end
		for _, a in dec do
			table.insert(ids, a.id)
		end
		done(ids)
		wait(0.3)
	end
	slide()
	-- a cut from the round before opens up again
	local bl = all("bleed")
	if #bl > 0 then
		for _, e in bl do
			local v = by(e.id)
			local m = head(v) - V(0, 0.25 * v.s, 0)
			local cr = S.crescent("c79bff", m + away(m) * 0.9, 0.6)
			tw(0.42, function(t)
				cr.set(0.8 * v.s * (0.5 + 0.5 * math.min(1, t * 3)), 0.8 * v.s * (0.4 + 0.6 * math.min(1, t * 3)), if t < 0.4 then 1 else 1 - (t - 0.4) / 0.6)
				if t >= 1 then
					cr.kill()
				end
			end, ez.lin)
			cb("bleed", e)
			hitFx(v, false, function()
				cb("hit", { id = v.id, n = e.n, by = e.by, bleed = true })
			end, "b46bff")
			burst(m, 22, 2.6, 0.1, { "b46bff", "7a2dff", "e3c8ff" }, 0.8, 7)
		end
		wait(0.6)
	end
	for _, e in all("axe") do
		calm()
		axeHome(e, cb)
	end
	-- Payback: the lives he lost come back to his hand as snowballs, in a flare of red
	local pay = all("payback")
	local function flare(a, c)
		local gl = glow(c, 0.1, V(a.home.X, 1.1 * a.s, a.home.Z + 0.4), 0.8)
		tw(0.65, function(t)
			gl.size(0.4 + 3 * t)
			gl.op(0.8 * (1 - t))
			if t >= 1 then
				gl.kill()
			end
		end)
	end
	if #pay > 0 and not over then
		calm()
		for _, e in pay do
			local a = by(e.id)
			times(2, 0.1, function(i)
				shock(ground(a), 2.2 + i * 1.1, "ff2438", true)
			end)
			burst(head(a), 30, 3.4, 0.12, RED, 1.1, 5)
			flare(a, "ff2438")
			go(function()
				to(a.p, { aR = -2.5, hop = 0.25 }, 0.14, ez.out)()
				to(a.p, { aR = 0, hop = 0 }, 0.25)
			end)
			a:setAmmo(math.min(6, a.ammo + e.n))
		end
		cb("payback", pay)
		wait(0.55)
	end
	for _, e in all("grudge") do
		calm()
		cb("grudge", e)
	end
	if #all("grudge") > 0 or #pay > 0 then
		calm()
	end
	if ko then
		fall(ko)
	end
	-- Trophy: he hops and scoops up a snowball
	if not over then
		for _, e in all("trophy") do
			calm()
			local a = by(e.id)
			shock(ground(a), 2.2, "ffd24a", true)
			burst(head(a), 18, 2.8, 0.1, { "ffd24a", "ffffff" })
			go(function()
				to(a.p, { hop = 0.4, aR = -2.6 }, 0.16, ez.out)()
				to(a.p, { hop = 0, aR = 0 }, 0.24)
			end)
			a:setAmmo(math.min(6, a.ammo + e.n))
			cb("trophy", e)
			wait(0.5)
		end
	end
	for _, e in all("miracle") do
		calm()
		miracle(by(e.id), cb)
	end
	if not over then
		for _, e in all("feud") do
			calm()
			grudge(e, cb)
		end
		for _, e in all("crown") do
			calm()
			crownFx(e, cb)
		end
		-- Storm Charge: the hit he blocked runs up his arms and into the fleece
		for _, e in all("charge") do
			calm()
			local a = by(e.id)
			a.charged = true
			cb("charge", e)
			cb("sfx", "zap")
			flash(0.4)
			shock(ground(a), 2.6, "6f92ff", true)
			burst(head(a), 26, 3.6, 0.11, STORM, 1.1, 3)
			go(function()
				to(a.p, { aL = -2.3, sq = -0.08, hop = 0.2 }, 0.16, ez.out)()
				to(a.p, { aL = 0, sq = 0, hop = 0 }, 0.3, ez.back)
			end)
			for _ = 1, 6 do
				crackle(a, 0.8)
				wait(0.06)
			end
			wait(0.3)
		end
		-- Last Stand: down to one life, he plants his feet and the fight changes
		for _, e in all("stand") do
			calm()
			local a = by(e.id)
			a.low = true
			wait(0.55)
			to(a.p, { lean = 0.3, sq = 0.16, aR = -1.1, aL = 0.4 }, 0.16, ez.out)
			wait(0.2)
			cb("stand", e)
			times(3, 0.09, function(i)
				shock(ground(a), 2 + i * 1.2, if i % 2 == 1 then "ffffff" else "b46bff", true)
			end)
			burst(head(a), 40, 4, 0.13, { "b46bff", "7a2dff", "ffffff" }, 1.3, 2)
			flare(a, "9a4dff")
			kick(0.18)
			to(a.p, { lean = -0.1, sq = -0.1, aR = -2.6, aL = -0.4 }, 0.18, ez.back)
			wait(0.5)
			to(a.p, { lean = 0, sq = 0, aR = 0, aL = 0 }, 0.3)
			wait(0.15)
		end
	end
	for _, e in all("loot") do
		local a, v = by(e.id), by(e.from)
		for _ = 1, e.n do
			go(function()
				fly(head(v), head(a), false, 0.45)
				a:setAmmo(full(a))
			end)
			wait(0.12)
		end
		wait(0.4)
	end
	if drop or item and not over or #digs > 0 then
		calm()
	end
	if drop then
		cb("drop", drop)
	end
	if item and not over then
		local a = by(item.id)
		local cs = ({ cocoa = { "ffb27a", "ffffff" }, pile = { "ffffff", "cfe9ff" }, mirror = { "7fdcff", "ffffff" }, blizzard = { "ffd24a", "ffffff", "ff6b78" } })[item.k]
		local g = W.gift
		if g then
			tw(0.25, function(t)
				g.y, g.k = t * 0.9, 1 + t * 0.2
				g.r += 0.2
			end)()
		end
		giftOff()
		burst(V(0, 1.1, 0), 40, 5, 0.13, cs)
		shock(V(0, 1.1, 0), 2.4, cs[1])
		cb("item", item)
		go(function()
			to(a.p, { hop = 0.6 }, 0.2, ez.out)()
			to(a.p, { hop = 0 }, 0.2, ez["in"])
		end)
		to(a.p, { aR = -3, aL = -3 }, 0.2)
		wait(0.75)
		to(a.p, { aR = 0, aL = 0 }, 0.2)
	end
	if #digs > 0 then
		calm()
		for _, d in digs do
			local v = by(d.to)
			if T(d.ok) and v.dead then
				unbury(v)
				burst(flat(v.home, 0.5), 46, 5, 0.17)
				shock(ground(v), 2.6, "8dffbb", true)
				kick(0.15)
			end
			cb("dig", d)
		end
		wait(0.6)
	end
	for _, a in dec do
		a.dec.prop.kill()
		a.dec = nil
		burst(flat(a.home, 0.8), 46, 4.5, 0.18)
		a.extra = true
		if not a.dead then
			to(a.p, { sink = 0 }, 0.18)
		end
	end
	if #dec > 0 then
		cb("sfx", "crunch")
	end
	local any = false
	for _, a in avs do
		if a.away then
			any = true
			go(dropIn, a, cb)
		end
	end
	if any then
		wait(0.95)
	end
	-- everybody back to their place, and set to exactly what the rules say
	for _, a in avs do
		if a.run then
			local s, e = a.pos, a.home
			a.run = nil
			if not a.dead then
				to(a.p, { turn = lerpA(0, yawTo(s, e) - a.yaw, 1) }, 0.1)
			end
			go(function()
				tw(0.5, function(t)
					a.pos = s:Lerp(e, t)
					a.p.hop = if a.dead then 0 else math.abs(sin(t * 10)) * 0.18
				end)()
				to(a.p, { turn = 0 }, 0.2)
			end)
		end
		a:style(nil)
		if not a.dead then
			to(a.p, { turn = 0, sq = 0, lean = 0, aR = 0, aL = 0 }, 0.3)
		end
		to(a, { fort = if a.dead or T(fin.storm) then -0.5 else 0.16 }, 0.3)
		mirrorOff(a)
		local s = st(a.id)
		if s then
			if not T(s.frozen) then
				a.iceK = 0
			end
			if a.c.pum and T(s.headless) then
				bare(a, true)
			end
			a:setAmmo(s.ammo)
			a.low = a.ci == 12 and T(s.alive) and s.hp == 1
			a.rage = a.rage and T(s.alive) and T(s.rage)
			if a.ci == 22 then
				a.charged, a.katOn = T(s.charged), not T(s.axe)
			end
		end
	end
	wait(0.5)
	if not over then
		calm()
	end
end

-- Ice hammer: up over his head, down on somebody, and it shatters
function W.hammer(a, v, e, cb, done)
	local P0 = a.home
	local f, sz = dirTo(a, v), 1.12 * math.max(a.s, 1)
	local L, R0 = 1.95 * sz, Avatar.prop("prop_hammer", 0.01)
	local T1, hy = flat(v.pos), if e.r == "fort" then 0.75 else 1.15 * v.s
	local gp = flat(P0 + f * 0.15, 1.95 * a.s)
	local ax, side = V(0, 1, 0):Cross(f).Unit, if v.home.X > P0.X + 0.3 then 1 else -1
	local size, base = 0.01, CFrame.Angles(0, math.atan2(f.X, f.Z), 0)
	-- th points the handle: 0 is straight up, 1.6 is level and coming down on the target
	local last
	local function aim(p, th, roll)
		last = CFrame.new(p) * CFrame.fromAxisAngle(f, (roll or 0) * side) * CFrame.fromAxisAngle(ax, th) * base
		R0.put(last, size)
	end
	local function headAt()
		return (last * CFrame.new(0, 1.75 * size, 0)).Position
	end
	to(a.p, { turn = face(a, v), aR = -3, aL = -3, lean = -0.22, sq = -0.08 }, 0.28, ez.back)
	cb("sfx", "charge")
	aim(gp, 0.1, 0.95)
	times(10, 0.05, function()
		burst(gp + V(rr(-0.9, 0.9), rr(0.9, 2.6), rr(-0.9, 0.9)), 3, 0.5, 0.12, ICE, 0.3, -1.5)
	end)
	tw(0.52, function(t)
		size = math.max(0.01, t * sz)
		aim(gp, 0.1 - 0.3 * t, 1.15 - 0.35 * t)
	end, ez.back)()
	shock(headAt(), 2.6, "9ff0ff")
	cb("sfx", "ice")
	tw(0.26, function(t)
		aim(gp, -0.2 - 0.3 * t, 0.8 + 0.12 * t)
	end)()
	S.focus(head(v), 0.22, 0.45)
	to(a.p, { lean = 0.5, aR = -1.3, aL = -1.3, sq = 0.06 }, 0.2, ez["in"])
	cb("sfx", "whoosh")
	local g1 = flat(T1 - f * L * sin(1.62), hy - L * cos(1.62))
	local mid = flat(gp:Lerp(g1, 0.5), math.max(gp.Y, g1.Y) + 1.1)
	tw(0.3, function(t)
		aim(gp:Lerp(mid, t):Lerp(mid:Lerp(g1, t), t), -0.5 + 2.12 * t * t, 0.92 * (1 - t) ^ 1.5)
	end, ez["in"])()
	local im, c = flat(T1, 0.12), flat(T1, hy)
	cb("sfx", "hammer")
	kick(0.75)
	S.stop(110)
	S.punch(1)
	times(4, 0.05, function(i)
		shock(im, 3 + i * 2.1, if i % 2 == 1 then "ffffff" else "7fe2ff", true)
	end)
	burst(c, 54, 6.5, 0.2, ICE)
	burst(im, 46, 6, 0.2)
	if e.r == "hit" then
		to(v, { fort = -0.4 }, 0.1)
		hitFx(v, true, function()
			cb("hit", { id = v.id, n = e.n, by = a.id })
		end)
		if T(e.cx) then
			after(0.2, function()
				freezeFx(v, cb)
				wait(0.7)
				done({ v.id })
			end)
		end
	elseif e.r == "fort" then
		to(v, { fort = -0.5 }, 0.1)
		burst(c, 50, 6, 0.24)
		cb("broke", { to = v.id })
	elseif e.r == "mirror" then
		mirrorOff(v)
		burst(c, 40, 5, 0.14, { "bff0ff", "ffffff" })
		cb("block", { to = v.id })
	else
		cb("dodge", { to = v.id })
	end
	wait(0.34)
	local hd = headAt()
	R0.kill()
	burst(hd, 60, 5.5, 0.2, { "bdf1ff", "ffffff", "8fe4ff" })
	burst(last.Position, 14, 3, 0.12, { "bdf1ff", "c98a5a" })
	cb("sfx", "shatter")
	to(a.p, { turn = 0, lean = 0, sq = 0, aR = 0, aL = 0 }, 0.3)
	wait(0.45)
end

-- ---- setting the table
function W.clear()
	S.clear()
	W.gift, W.beam, W.busy = nil, nil, 0
	if fire then
		fire.Brightness = 0
	end
	for _, a in avs do
		a.model:Destroy()
	end
	table.clear(avs)
	if stage then
		stage:ClearAllChildren()
	end
	World.town(true)
	World.arena.Parent = workspace
end
function W.setup(match, mine, folder)
	stage = folder
	W.clear()
	S.storm(T(match.storm), true)
	S.size()
	local ps = match.players
	local n, mi, wide = #ps, 0, S.wide
	for i, p in ps do
		if p.id == mine then
			mi = i - 1
		end
	end
	local k = (n - 2) * 0.17
	local rx, rz = (if wide then 4.1 else 2.2) + k * (if wide then 1.5 else 1), (if wide then 2.9 else 3.5) + k * (if wide then 1 else 1.7)
	for i, p in ps do
		local near = i - 1 == mi
		local t = pi / 2 + (i - 1 - mi) % n / n * pi * 2
		local home = V(cos(t) * rx, 0, sin(t) * rz)
		if n == 2 and not wide then
			home = V(if near then -0.9 else 0.9, 0, home.Z)
		end
		local a = Avatar.new(p.char, i, home, folder, near)
		a.id, a.mine = p.id, near and p.id == mine
		a.s = ((if wide then 1.12 else 1.3) - math.max(0, n - 5) * 0.05) * (Avatar.TALL[p.char] or 1)
		a.yaw = math.atan2(-home.X, -home.Z)
		-- rivals near the far side turn a little toward the camera so faces read
		a.yaw = if near then lerpA(a.yaw, 0.9, 0.3) else lerpA(a.yaw, 0, 0.35)
		a:setSkin(p.ball)
		a:setAmmo(p.ammo or 1, true)
		table.insert(avs, a)
		if not T(p.alive) then
			a:bury(true)
		else
			a.grow, a.extra = 0.01, false
			after(0.12 * (i - 1), function()
				a.extra = true
				tw(0.5, function(u)
					a.grow = math.max(0.01, u)
				end, ez.back)
			end)
		end
		if T(p.frozen) then
			a.iceK = 1
		end
		if T(p.headless) and a.c.pum then
			a.headless = true
		end
		a.rage = T(p.rage) and T(p.alive)
		if p.char == 22 then
			a.charged, a.katOn = T(p.charged), not T(p.axe)
		end
		if T(match.storm) then
			a.fort = -0.5
		end
	end
	if T(match.gift) then
		W.dropGift()
	end
	S.fit()
end
function W.storm(on)
	S.storm(on)
	for _, a in avs do
		if on then
			to(a, { fort = -0.5 }, 0.6)
		end
	end
end

-- everything that moves by itself, every frame
local hero
function W.hero(ci, folder, tint)
	W.clear()
	stage = folder
	hero = Avatar.new(ci, 1, V(0, 0, 0), folder, false)
	hero.hero, hero.extra = true, false
	hero.yaw = if ci == 22 then 0.5 else 0
	tw(0.5, function(t)
		if hero then
			hero.grow = 0.6 + 0.4 * t
		end
	end, ez.back)
	local h = hero
	h.id = "hero"
	-- light behind them, in the colour of their rarity
	if tint then
		h.back = { c = tint, glow(tint, 5.4, V(0, 1.25, -1.2), 0.75), glow(tint, 7.2, V(0, 1.3, -1.6), 0.5, "rays") }
		times(2, 0.12, function(i)
			shock(V(0, 0.1, 0), 2.4 + i * 1.4, if i == 1 then "ffffff" else tint, true)
		end)
		burst(V(0, 1.1, 0.2), 34, 4.6, 0.12, { tint, "ffffff" })
	end
	table.insert(avs, h)
	go(function()
		to(h.p, { aR = -2.7 }, 0.25)()
		wait(0.5)
		to(h.p, { aR = 0 }, 0.4)
	end)
	return h
end
do
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.Transparency, p.Size, p.Parent = true, false, false, 1, V(0.1, 0.1, 0.1), S.box
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Parent = Color3.fromHex("ff4a1a"), 26, 0, p
	fire = setmetatable({ Part = p }, { __index = l, __newindex = function(_, k, v)
		l[k] = v
	end })
end
S.onStep = function(dt)
	local now = S.now
	local L = { {}, {} }
	for _, a in avs do
		local s = a.s
		-- the things that never stop: embers, sparks and red eyes
		if not a.dead and not a.gone and not a.hero then
			local function near(r)
				return V(a.pos.X + rr(-0.6, 0.6), r, a.pos.Z + rr(-0.5, 0.5))
			end
			if a.ci == 8 and rnd() < dt * 2.5 then
				burst(near(0.1), 1, 0.3, 0.07, { "ffc62e" }, 5, -0.4)
			elseif a.ci == 12 and rnd() < dt * (if a.low then 16 else 2) then
				burst(near(0.2), 1, 0.3, 0.07, { "b46bff", "dff0ff" }, 5, -0.3)
			elseif a.ci == 19 and rnd() < dt * 2.4 then
				burst(near(1.7 * s + a.drop), 1, 0.4, 0.07, { "ff7a16", "a55cff" }, 2, -0.8)
			elseif a.ci == 22 and rnd() < dt * (if a.charged then 7 else 0.7) then
				crackle(a, if a.charged then 0.75 else 0.55)
			elseif a.ci == 37 and rnd() < dt * 2 then
				local t = a:tip(V(rr(-0.2, 0.2), rr(1.9, 2.4), 0))
				redBolt(t, t + V(rr(-0.4, 0.4), rr(-0.5, 0.3), rr(-0.2, 0.2)), 0.015, 0.1, 0)
			end
			if a.rage then
				if rnd() < dt * 16 then
					burst(near(0.12), 1, 0.5, 0.15, { "ff2a12", "ff7a1a" }, 5, -0.9)
				end
				if now - (a.rgp or 0) > 0.75 then
					a.rgp = now
					shock(flat(a.pos, 0.1), 1.9 * s, "ff3b1f", true)
				end
			end
		end
		if a.ci == 24 then
			a.rk = lerp(a.rk or 0, if a.rage and not a.dead then 1 else 0, math.min(1, dt * 5))
			a.grow = if a.rk > 0.002 and a.grow > 0.95 then 1 + 0.07 * a.rk else a.grow
			if a.rk > 0.3 and not a.eyeR then
				a.eyeR = { glow("ff2a12", 0.4, V(0, -50, 0), 1), glow("ff2a12", 0.4, V(0, -50, 0), 1) }
			elseif a.rk < 0.3 and a.eyeR then
				a.eyeR[1].kill()
				a.eyeR[2].kill()
				a.eyeR = nil
			end
		end
		a:step(dt, now, L)
		if a.back then
			a.back[2].turn(now * 9)
			a.back[1].size(5.4 + sin(now * 2.1) * 0.35)
			if rnd() < dt * 9 then
				burst(V(rr(-1.2, 1.2), 0.1, rr(-0.9, 0.6)), 1, 0.35, 0.08, { a.back.c or "ffffff" }, 6, -0.6)
			end
		end
		if a.eyeR and a.headCF then
			for i, g in a.eyeR do
				g.pos(if a.gone then V(0, -50, 0) else (a.headCF * CFrame.new(V((i - 1.5) * 0.356, 0.052, 0.44) * s * U)).Position / U)
			end
		end
		if a.bands then
			local k = a.bandK * s
			for i, o in a.bands do
				o.put(CFrame.new(if a.gone then V(0, -50, 0) else V(a.pos.X, (0.15 + i * 0.4) * s, a.pos.Z)) * CFrame.Angles(0, now * (if i == 1 then 1 else -1), 0), k)
			end
		end
	end
	local g = W.gift
	if g and g.y then
		g.r += dt * 0.8
		g.put(CFrame.new(0, g.y, 0) * CFrame.Angles(0, g.r, 0), g.k)
	end
	if #L[1] > 0 then
		workspace:BulkMoveTo(L[1], L[2], Enum.BulkMoveMode.FireCFrameChanged)
	end
end
return W
