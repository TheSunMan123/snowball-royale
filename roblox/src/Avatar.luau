-- one character on the snow: six or more pieces from Blender, moved by the same pose numbers as the web game.
-- p holds the pose: aR aL (arms), lean, sq (squash), hop, turn, sink, sway, owl (head turning right round)
local RS = game:GetService("ReplicatedStorage")
local World = require(script.Parent.World)
local Models = require(script.Parent.Models)
local Cast = require(script.Parent.Cast)
local Goals = require(script.Parent.Goals)
local S = require(script.Parent.Stage)
local U = World.U
local V, sin, cos, lerp = Vector3.new, math.sin, math.cos, S.lerp
local meshes, paints = RS:WaitForChild("Meshes"), RS:WaitForChild("Paints")
local FLIP = CFrame.Angles(0, math.pi, 0)
local A = {}
A.__index = A
-- some characters stand a little taller than the rest
A.TALL = { [8] = 1.12, [4] = 1.09, [22] = 1.1, [24] = 1.13, [23] = 1.05, [12] = 1.06, [19] = 1.06 }
A.SEAT = { "e5344b", "1d9bf0", "ffb400", "22b573", "a94fe0", "ff7a1a", "14b8b0", "ec5aa8" }

local function lerpA(a, b, t)
	local d = (b - a) % (math.pi * 2)
	if d > math.pi then
		d -= math.pi * 2
	end
	return a + d * t
end
A.lerpA = lerpA
function A.yawTo(a, b)
	return math.atan2(b.X - a.X, b.Z - a.Z)
end

-- a loose model: hammer, sleigh, snowball. put(cf, scale) moves it, cf in game units
function A.prop(name, scale, tint)
	if not Models[name] then
		name, tint = "snowball", "3a2f2c"
	end
	local m, p = Models[name], meshes[name]:Clone()
	p.CastShadow = true
	if tint then
		p.TextureID, p.Color = "", Color3.fromHex(tint)
	end
	p.Parent = S.tmp
	local o = { part = p, s = scale or 1 }
	function o.put(cf, sc)
		local z = sc or o.s
		o.s = z
		p.Size = m.size * math.max(0.01, z) * U
		p.CFrame = CFrame.new(cf.Position * U) * cf.Rotation * CFrame.new(m.at * z * U) * FLIP
	end
	-- the same, but turning around its own middle
	function o.spin(cf, sc)
		o.put(cf * CFrame.new(-m.at * (sc or o.s)), sc)
	end
	function o.hide(v)
		p.Transparency = if v then 1 else 0
	end
	function o.at(q)
		return (p.CFrame * FLIP * CFrame.new((q - m.at) * o.s * U)).Position / U
	end
	function o.kill()
		p:Destroy()
	end
	return o
end

-- something that runs: a few poses of the same model, and only one of them is showing
function A.runner(name, n, scale)
	if not Models[name .. "_0"] then
		return A.prop(name, scale)
	end
	local L, o, cur = {}, {}, nil
	for i = 0, n - 1 do
		L[i] = A.prop(name .. "_" .. i, scale)
		L[i].put(CFrame.new(0, -400, 0))
	end
	if Models[name .. "R"] then
		L.rear = A.prop(name .. "R", scale)
		L.rear.put(CFrame.new(0, -400, 0))
	end
	-- t: how far through the stride, in radians. "rear" for standing on the hind legs
	function o.put(cf, s, t)
		local k = if t == "rear" and L.rear then "rear" elseif type(t) == "number" then math.floor(t / (math.pi * 2) * n + 0.5) % n else 0
		if cur ~= nil and cur ~= k then
			L[cur].put(CFrame.new(0, -400, 0))
		end
		cur = k
		L[k].put(cf, s)
	end
	function o.kill()
		for _, x in L do
			x.kill()
		end
	end
	return o
end

function A.new(ci, seat, home, parent, isMe)
	local name = Cast.names[ci]
	local c = Cast.cast[name]
	local self = setmetatable({ ci = ci, name = name, c = c, seat = seat, home = home, pos = home, yaw = 0, s = 1, grow = 1, drop = 0, fort = 0.16, ammo = -1, dead = false, look = nil, ph = math.random() * 9, hy = 0, hx = 0, lh = 0, sp = { x = 0, vx = 0, y = 0, vy = 0 }, parts = {}, frozen = false, bow = 0, aimK = 0, aimP = 0, rec = 0, p = { aR = 0, aL = 0, lean = 0, sq = 0, hop = 0, turn = 0, sink = 0, sway = 0, owl = 0 }, k = { x = 0, y = 0, z = 0 } }, A)
	local model = Instance.new("Model")
	model.Name = name
	self.model = model
	local paint = paints:FindFirstChild(tostring((seat - 1) % 8))
	for _, x in c.pieces do
		local key, group = x[1], x[2]
		local m, part = Models[key], meshes[key]:Clone()
		if m.glow then
			part.TextureID, part.Material, part.Color, part.CastShadow = "", Enum.Material.Neon, Color3.fromHex(m.glow), false
		elseif paint and not (ci == 8 or ci == 37) then
			part.TextureID = paint.Value
		end
		if group == "eyes" then
			part.CastShadow = false
		end
		part.Parent = model
		table.insert(self.parts, { part = part, g = group, at = m.at, size = m.size, last = nil })
	end
	if c.rest then
		self.kr = CFrame.new(unpack(c.rest))
		local x, y, z = self.kr:ToEulerAnglesXYZ()
		self.k0 = { x = x, y = y, z = z }
		self.k = { x = x, y = y, z = z }
	end
	self.katOn, self.headless = true, false
	self.T3 = self.kr
	local h = Instance.new("Highlight")
	h.FillTransparency, h.OutlineColor, h.OutlineTransparency = 1, Color3.fromRGB(20, 27, 61), 0
	h.DepthMode, h.Adornee, h.Parent = Enum.HighlightDepthMode.Occluded, model, model
	model.Parent = parent
	self.folder = parent
	-- somewhere to click, and to hang the name on
	local function plain(props)
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
		for k, v in props do
			p[k] = v
		end
		p.Parent = parent
		return p
	end
	self.hit = plain({ Name = "Hit", CanQuery = true, Transparency = 1, Size = V(1.9, 2.7, 1.7) * U })
	local function piece(n)
		local p = meshes[n]:Clone()
		p.Transparency, p.Parent = 1, parent
		return p
	end
	self.w, self.mound = piece("fort"), piece("mound")
	self.am = {}
	for i, o in { { 0, 0, 0 }, { 0.27, 0, 0.05 }, { 0.13, 0, 0.27 }, { 0.13, 0.21, 0.1 }, { 0.4, 0, 0.27 }, { 0.29, 0.21, 0.2 } } do
		self.am[i] = { part = piece("snowball"), o = V(0.72 + o[1], o[2] + 0.13, 0.1 + o[3]), k = 0 }
	end
	self.moundK = 0
	self.ring = plain({ Shape = Enum.PartType.Cylinder, Color = Color3.fromHex(A.SEAT[(seat - 1) % 8 + 1]), Transparency = if isMe then 0.25 else 0.62, Material = Enum.Material.SmoothPlastic })
	self.icebox = plain({ Material = Enum.Material.Glass, Color = Color3.fromHex("8fe0ff"), Transparency = 1, Size = V(1, 1, 1) })
	self.iceK = 0
	self.shield = plain({ Material = Enum.Material.Glass, Color = Color3.fromHex("aee9ff"), Transparency = 1, Shape = Enum.PartType.Cylinder })
	self.shK = 0
	-- snow on the face after a hit
	self.splat = plain({ Material = Enum.Material.SmoothPlastic, Color = Color3.new(1, 1, 1), Transparency = 1 })
	Instance.new("SpecialMesh", self.splat).MeshType = Enum.MeshType.Sphere
	self.splatK = 0
	self.extra = true
	return self
end

function A:head()
	return V(self.pos.X, (1.25 + self.p.sink) * self.s + self.drop + self.p.hop * self.s, self.pos.Z)
end
-- how Krampus holds his scythe: where the right hand grips, which way the shaft points, which way the blade faces,
-- how firmly each hand is on it, and how far down the shaft the left hand sits
local function st(p, y, z, R, L, l)
	return { p = V(unpack(p)), y = V(unpack(y)), z = V(unpack(z)), R = R, L = L, l = l }
end
local ST = {
	ready = st({ 0.44, 0.84, 0.56 }, { 0.93, 0.35, 0.1 }, { 0.05, -0.25, 1 }, 1, 1, -0.9),
	plant = st({ 0.7, 0.96, 0.44 }, { 0.1, 1, 0.03 }, { 0.95, 0, 0.45 }, 1, 0, -0.4),
	lift = st({ 0.68, 1.16, 0.44 }, { 0.16, 1, -0.12 }, { 0.95, 0, 0.45 }, 1, 0, -0.4),
	raise = st({ 0.74, 1.3, 0.12 }, { 0.22, 0.96, -0.15 }, { 0.3, 0.1, 0.95 }, 1, 0, -0.4),
	back = st({ 0.66, 1.18, 0.02 }, { 0.18, 0.62, -0.76 }, { 0.1, 0.8, 0.6 }, 1, 0, -0.4),
	swing = st({ 0.22, 0.78, 0.62 }, { -0.5, 0.08, 0.86 }, { -0.8, -0.45, -0.35 }, 1, 1, -0.1),
	smash = st({ 0.14, 0.76, 0.54 }, { 0.04, -0.26, 0.96 }, { 0, -1, -0.25 }, 1, 1, -0.12),
	guard = st({ 0.5, 0.96, 0.56 }, { 1, 0.04, 0.03 }, { 0.02, 0.85, 0.5 }, 1, 1, -0.98),
	sling = st({ 0.05, 0.98, -0.62 }, { 0.55, 0.83, -0.05 }, { -0.8, 0.5, -0.2 }, 0, 0, -0.4),
}
function A:style(n, sp)
	if self.ci == 8 then
		self.st, self.ss = n, sp or 10
	end
end
function A:grip(dt, now)
	local n = self.st or (if self.hero then "plant" elseif self.party then "raise" elseif self.dead then "plant" else "ready")
	local t, k = ST[n], 1 - math.exp(-dt * (if self.st then self.ss else 7))
	local g = self.sN
	if not g then
		g = table.clone(t)
		self.sN = g
	end
	g.p, g.y, g.z = g.p:Lerp(t.p, k), g.y:Lerp(t.y, k), g.z:Lerp(t.z, k)
	g.R, g.L, g.l = lerp(g.R, t.R, k), lerp(g.L, t.L, k), lerp(g.l, t.l, k)
	local y = g.y.Unit
	local z = (g.z - y * g.z:Dot(y)).Unit
	local p = g.p
	if not self.st and not self.dead then
		p += V(0, if self.party then sin(now * 12) * 0.12 else sin(now * 2.4 + self.ph) * 0.025, 0)
	end
	return CFrame.fromMatrix(p, y:Cross(z), y, z), g
end
-- the direction to somebody, as a turn of the body
function A:turnTo(b)
	return lerpA(0, A.yawTo(self.pos, b) - self.yaw, 1)
end
-- the colour of their snowballs
function A:setSkin(n)
	local b = Goals.BALLS[n or 1]
	self.skin = if b and n and n > 1 then b else nil
	if self.skin then
		for _, c in self.am do
			c.part.TextureID, c.part.Color = "", Color3.fromHex(b.c)
			c.part.Material = if b.glow then Enum.Material.Neon else Enum.Material.SmoothPlastic
		end
	end
end
function A:setAmmo(n, now)
	n = math.clamp(n, 0, 6)
	if self.ammo == n then
		return
	end
	for i, c in self.am do
		if i <= n and not (i <= self.ammo) and not now then
			S.tw(0.3, function(t)
				c.k = math.max(0.01, t)
			end, S.ez.back)
		else
			c.k = if i <= n then 1 else 0
		end
	end
	self.ammo = n
end
function A:bury(now)
	self.dead = true
	self.fort, self.iceK, self.shK = -0.5, 0, 0
	local function f(t)
		self.p.sink = -1.02 * t
		self.moundK = math.max(0, t)
	end
	if now then
		f(1)
	else
		S.tw(0.5, f, S.ez.back)
	end
end
-- out of the picture, or back in it
function A:show(on)
	self.gone = not on
	self.model.Parent = if on then self.folder else nil
end
-- where a point beside him is: u forward, w to his right, y up
function A:spot(u, w, y)
	local yaw = self.yaw + self.p.turn
	local f, r = V(sin(yaw), 0, cos(yaw)), V(cos(yaw), 0, -sin(yaw))
	return self.pos + (f * u + r * w + V(0, y, 0)) * self.s + V(0, self.drop, 0)
end

local TWI, GUN = 0.62, V(0.3, 1.3, 0.36)
local DN = V(0, -1, 0)
-- the turn that carries the arm, hanging straight down, onto a direction
local function aimArm(d)
	d = d.Unit
	local ax, c = DN:Cross(d), DN:Dot(d)
	return if ax.Magnitude < 0.001 then CFrame.new() else CFrame.fromAxisAngle(ax.Unit, math.acos(math.clamp(c, -1, 1)))
end
A.aimArm = aimArm

local function put(L, cf, size, x)
	local P = x.part
	if x.last ~= size then
		P.Size = size
		x.last = size
	end
	table.insert(L[1], P)
	table.insert(L[2], cf)
end
function A:step(dt, now, L)
	local p, s, c = self.p, self.s * self.grow, self.c
	local i = sin(now * 2.4 + self.ph)
	local hop, ar, al = p.hop, p.aR, p.aL
	local zR, zL = 0.24 + i * 0.05, -0.24 - i * 0.05
	if self.party then
		hop = math.abs(sin(now * 6)) * 0.45
		ar = -2.9 + sin(now * 12) * 0.3
		al = ar
	end
	-- the head and the squash lag behind the body on small springs
	local o, sdt = self.sp, math.min(math.max(dt, 0), 0.033)
	local dy = (hop - self.lh) / math.max(sdt, 0.004)
	self.lh = hop
	o.vx += (-170 * (o.x + p.lean * 0.75) - 11 * o.vx) * sdt
	o.x += o.vx * sdt
	o.vy += (-170 * (o.y + math.clamp(dy * 0.02, -0.12, 0.12)) - 11 * o.vy) * sdt
	o.y += o.vy * sdt
	local q = p.sq + o.y * 0.6 - (if self.dead then 0 else i * 0.022)
	local bx, by = 1 + q * 0.6, 1 - q
	local K = s * U
	local B = V(bx, by, bx) * K
	local bow = if self.dead then 0 else self.bow
	local root
	if self.seat3 then
		-- riding in something that tilts
		root = CFrame.new(self.seat3.Position * U) * self.seat3.Rotation
	else
		root = CFrame.new((self.pos + V(0, self.drop, 0)) * U) * CFrame.Angles(0, self.yaw + p.turn + (if self.hero then 0.12 + sin(now * 0.6) * 0.16 else 0), 0)
	end
	local body = root * CFrame.new(self.shimmy or 0, (hop + p.sink - 0.3 * bow) * K, 0) * CFrame.Angles(p.lean + 0.3 * bow, 0, sin(now * 34) * 0.13 * p.sway)
	local k = self.aimK
	local torso = if k > 0.002 then body * CFrame.Angles(0, TWI * k, 0) else body
	local rot = if self.dead then CFrame.Angles(0, 0, sin(now * 2) * 0.12) else nil
	if not rot then
		self.hy = lerp(self.hy, self.look or sin(now * 0.7 + self.ph) * 0.16, 0.12)
		local rx, ry, rz = math.clamp(o.x * 0.8, -0.6, 0.6) + 0.3 * bow, self.hy * (1 - bow) + p.owl, i * 0.035
		if k > 0.002 then
			rx, ry, rz = lerp(rx, 0.07 - (self.aimP + p.lean) * 0.6 - 0.12 * self.rec, k), lerp(ry, 0.04, k), lerp(rz, -0.2, k)
		end
		rot = CFrame.Angles(rx, ry, rz)
	end
	local head = body * CFrame.new(V(0.1 * k, c.head.Y - 0.05 * k, c.head.Z - 0.04 * k) * B) * rot
	local rR, rL = CFrame.Angles(ar, 0, zR), CFrame.Angles(al, 0, zL)
	local kat
	local sR, sL = 1, 1 -- arms stretch a little to reach a long weapon
	if self.ci == 8 then
		local h, g = self:grip(dt, now)
		kat = torso * CFrame.new(h.Position * B) * h.Rotation
		local a, b = h.Position - c.armR, h.Position + h.UpVector * g.l - c.armL
		rR, sR = rR:Lerp(aimArm(a), math.min(1, g.R)), lerp(1, math.clamp(a.Magnitude / 0.45, 0.85, 1.65), g.R)
		rL, sL = rL:Lerp(aimArm(b), math.min(1, g.L)), lerp(1, math.clamp(b.Magnitude / 0.45, 0.85, 1.65), g.L)
	elseif self.ci == 37 then
		-- the trident stands on its own and his hand finds it, unless he's lunging with it
		local m = self.stab
		if ar > -1.7 and not self.dead and not self.party and not m then
			rR = CFrame.Angles(lerp(ar, -0.75, 0.85), 0, 0.55)
		end
		local hand = c.armR + rR * V(0.1, -0.7, 0.04)
		if m and m.w then
			local x = m.w - p.lean
			local dir = V(-hand.X / 3.1, cos(x), sin(x)).Unit
			local ax = Vector3.yAxis:Cross(dir)
			self.T3 = CFrame.new(hand - dir * m.g) * (if ax.Magnitude < 0.001 then CFrame.new() else CFrame.fromAxisAngle(ax.Unit, math.acos(math.clamp(dir.Y, -1, 1))))
		elseif m and m.up then
			self.T3 = CFrame.new(hand - V(0, m.dn or 0, 0)) * CFrame.Angles(-0.03, 0, m.tilt or 0)
		elseif not m and (ar > -1.7 or self.party) then
			self.T3 = CFrame.new(self.T3.Position:Lerp(hand, 1 - 0.4 ^ (sdt * 60))) * self.T3.Rotation:Lerp(CFrame.Angles(-0.03, 0, 0.05), 1 - 0.7 ^ (sdt * 60))
		end
		kat = torso * CFrame.new(self.T3.Position * B) * self.T3.Rotation
	end
	if k > 0.002 then
		-- the shotgun, level at the shoulder with both hands on it
		local pit = self.aimP + p.lean + 0.3 * self.rec
		local function un(v)
			return CFrame.Angles(0, -TWI * k, 0):VectorToWorldSpace(v)
		end
		local cp, sp = cos(pit), sin(pit)
		local function at(x, y, z)
			return un(V(GUN.X + x, GUN.Y + y * cp + z * sp, GUN.Z - 0.2 * self.rec + z * cp - y * sp))
		end
		rR, rL = rR:Lerp(aimArm(at(0.05, -0.15, -0.06) - c.armR), k), rL:Lerp(aimArm(at(-0.02, -0.16, 0.44) - c.armL), k)
		local rest = CFrame.new(c.armR) * rR * self.kr
		local level = CFrame.new(at(0, 0, 0)) * CFrame.Angles(0, -TWI * k, 0) * CFrame.Angles(-pit, 0, 0)
		local g = rest:Lerp(level, k)
		kat = torso * CFrame.new(g.Position * B) * g.Rotation
	end
	local armR = torso * CFrame.new(c.armR * B) * rR
	local armL = torso * CFrame.new(c.armL * B) * rL
	if self.kr and not kat and c.kp == "armR" then
		local e = self.k
		if self.ci == 22 then
			e = { x = -1.32 - ar, y = 0.1, z = self.kz or 2.86 }
		end
		kat = armR * CFrame.new(self.kr.Position * B) * CFrame.Angles(e.x, e.y, e.z)
	end
	self.katCF, self.headCF = kat, head
	local blink = not self.dead and ((now + self.ph) % 3.7 < 0.12 or self.shutT and now < self.shutT)
	local feet = root * CFrame.new(0, (hop * 0.94 + p.sink * 0.5 - 0.15 * bow) * K, 0) * CFrame.Angles(hop * 0.5, 0, 0)
	local flat = V(K, K, K)
	if self.nofeet then
		feet = CFrame.new(0, -900, 0)
	end
	if not self.gone then
		for _, x in self.parts do
			local g, cf, z = x.g, nil, B
			if g == "body" then
				cf = torso * CFrame.new(x.at * B)
			elseif g == "head" or g == "eyes" or g == "pum" or g == "nk" then
				cf = head * CFrame.new((x.at - c.head) * B)
				if g == "eyes" and blink then
					z = B * V(1, 0.12, 1)
				end
				local off = if g == "nk" then not self.headless elseif g == "pum" or g == "eyes" and c.pum then self.headless else false
				if off or g == "nk" and self.dead then
					cf = CFrame.new(0, -900, 0)
				end
			elseif g == "armR" then
				local e = V(1, sR, 1)
				cf, z = armR * CFrame.new((x.at - c.armR) * B * e), B * e
			elseif g == "armL" then
				local e = V(1, sL, 1)
				cf, z = armL * CFrame.new((x.at - c.armL) * B * e), B * e
			elseif g == "feet" then
				cf, z = feet * CFrame.new(x.at * K), flat
			else
				cf, z = if kat and self.katOn then kat * CFrame.new(x.at * K) else CFrame.new(0, -900, 0), flat
			end
			put(L, cf * FLIP, x.size * z, x)
		end
	end
	local sp = self.splatK > 0.02 and not self.gone and not self.headless and not self.dead
	self.splat.Transparency = if sp then 0 else 1
	if sp then
		put(L, head * CFrame.new(V(0.04, 0.02, 0.4) * B) * CFrame.Angles(0, 0, 0.4), V(0.5, 0.42, 0.24) * K * self.splatK, self:own("splat"))
	end
	-- fort, snowballs, ring, mound, ice
	local still = CFrame.new(self.home * U) * CFrame.Angles(0, self.yaw, 0)
	local on = self.extra and not self.gone
	local F = Models.fort
	local up = on and self.fort > -0.3 and self.drop < 0.02
	self.w.Transparency = if up then 0 else 1
	if up then
		put(L, still * CFrame.new(V(F.at.X, F.at.Y + (self.fort - 1) * 1.12, F.at.Z) * K) * FLIP, F.size * K, self:own("w"))
	end
	local M = Models.snowball
	for n, b in self.am do
		local vis = on and not self.dead and b.k > 0.01
		b.part.Transparency = if vis then 0 else 1
		if vis then
			put(L, still * CFrame.new(b.o * K) * CFrame.Angles(n, n * 2, 0), M.size * 0.29 * K * b.k, b)
		end
	end
	local m = Models.mound
	local mv = self.moundK > 0.02 and not self.gone
	self.mound.Transparency = if mv then 0 else 1
	if mv then
		local z = 0.95 * K * self.moundK
		put(L, still * CFrame.new(m.at * z) * FLIP, m.size * z, self:own("mound"))
	end
	local rv = on and not self.dead
	self.ring.Transparency = if rv then (if self.mine then 0.6 else 0.76) else 1
	put(L, still * CFrame.new(0, 0.03 * U, 0) * CFrame.Angles(0, 0, math.pi / 2), V(0.08, 1.5 * K, 1.5 * K), self:own("ring"))
	put(L, still * CFrame.new(0, 1.3 * K, 0), V(1.9, 2.7, 1.7) * K, self:own("hit"))
	self.icebox.Transparency = if self.iceK > 0.02 then 0.45 else 1
	if self.iceK > 0.02 then
		put(L, root * CFrame.new(0, 0.98 * K, 0.02 * K), V(1.5, 2, 1.35) * K * self.iceK, self:own("icebox"))
	end
	self.shield.Transparency = if self.shK > 0.02 then 0.35 else 1
	if self.shK > 0.02 then
		put(L, root * CFrame.new(0, 0.95 * K, 1.0 * K) * CFrame.Angles(0, math.pi / 2, 0), V(0.1, 1.7 * self.shK, 1.7 * self.shK) * K, self:own("shield"))
	end
end
-- remembers the size of a single piece, so it's only set when it changes
function A:own(n)
	self.mem = self.mem or {}
	self.mem[n] = self.mem[n] or { part = self[n] }
	return self.mem[n]
end
-- a weapon pose: where it's held, which way the shaft points, which way the blade faces
function A.hold(px, py, pz, ux, uy, uz, zx, zy, zz)
	local up, z = V(ux, uy, uz).Unit, V(zx, zy, zz)
	z = (z - up * up:Dot(z)).Unit
	return CFrame.fromMatrix(V(px, py, pz), up:Cross(z), up, z)
end
function A:tip(q)
	local cf = self.katCF
	return if cf then (cf * CFrame.new(q * self.s * U)).Position / U else self:head()
end
return A
