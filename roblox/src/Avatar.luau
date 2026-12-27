-- one character: our own shapes, a head and arms that move, a snow fort, a snow mound, and poses
local Shapes = require(script.Parent.Shapes)
local U = 3
local A = {}
A.__index = A

local function ball(parent, size, colour, mat)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
	p.Size, p.Color, p.Material = size, Color3.fromHex(colour), mat or Enum.Material.SmoothPlastic
	local m = Instance.new("SpecialMesh")
	m.MeshType = Enum.MeshType.Sphere
	m.Parent = p
	p.Parent = parent
	return p
end

function A.new(char, home, parent)
	local s = Shapes[char]
	local self = setmetatable({ char = char, home = home, parts = {}, pose = { lean = 0, hop = 0, aR = 0, aL = 0, turn = 0, sink = 0, dx = 0, dz = 0, spin = 0, fort = 0, look = 0 }, dead = false, seed = math.random() * 6 }, A)
	local model = Instance.new("Model")
	model.Name = char
	self.model = model
	for _, x in s.list do
		local cf = CFrame.new(x[3] * U, x[4] * U, x[5] * U, x[6], x[7], x[8], x[9])
		local size = Vector3.new(math.max(x[10], 0.02), math.max(x[11], 0.02), math.max(x[12], 0.02)) * U
		local part = ball(model, size, x[13])
		if x[2] == "Cylinder" then
			-- hats: a real cylinder, lying on its side like Roblox wants it
			part:ClearAllChildren()
			part.Shape, part.Size, cf = Enum.PartType.Cylinder, Vector3.new(size.Y, size.X, size.Z), cf * CFrame.Angles(0, 0, math.rad(90))
		elseif x[2] == "Torus" and x[1] == "body" then
			-- the scarf: a soft band around the neck
			part.Size = Vector3.new(size.X, size.Z * 1.15, size.Y)
			cf = CFrame.new(cf.Position)
		end
		table.insert(self.parts, { part, cf, x[1], x[14] == 1 })
		if x[14] == 1 then
			part.CastShadow = false
		end
	end
	self.piv = { head = Vector3.new(unpack(s.head)) * U, armR = Vector3.new(unpack(s.armR)) * U, armL = Vector3.new(unpack(s.armL)) * U }
	local h = Instance.new("Highlight")
	h.FillTransparency, h.OutlineColor, h.OutlineTransparency = 1, Color3.fromRGB(20, 27, 61), 0
	h.DepthMode = Enum.HighlightDepthMode.Occluded
	h.Adornee = model
	h.Parent = model
	self.line = h
	-- somewhere to click, and to hang the name on
	local hit = Instance.new("Part")
	hit.Name, hit.Anchored, hit.CanCollide, hit.CanTouch, hit.Transparency, hit.Size = "Hit", true, false, false, 1, Vector3.new(1.9, 2.6, 1.7) * U
	hit.CFrame = home * CFrame.new(0, 1.2 * U, 0)
	hit.Parent = parent
	self.hit = hit
	-- the fort: three rows of snowballs in front
	self.fort = {}
	local fort = Instance.new("Model")
	fort.Name = "Fort"
	for r = 0, 2 do
		for c = -2, 2 do
			local a = c * 0.36 + (if r % 2 == 1 then 0.18 else 0)
			local b = ball(fort, Vector3.new(0.5, 0.42, 0.5) * U, "ffffff", Enum.Material.Snow)
			table.insert(self.fort, { b, CFrame.new(math.sin(a) * 1.15 * U, (0.18 + r * 0.33) * U, math.cos(a) * 1.05 * U) })
		end
	end
	fort.Parent = parent
	self.fortModel = fort
	-- the mound left when somebody is buried
	self.mound = {}
	for i = 0, 6 do
		local a = i * 0.9
		local b = ball(parent, Vector3.new(0.95, 0.6, 0.95) * U * (if i == 0 then 1.4 else 1), "ffffff", Enum.Material.Snow)
		b.Transparency = 1
		b.CFrame = home * CFrame.new(if i == 0 then 0 else math.sin(a) * 0.55 * U, (if i == 0 then 0.25 else 0.12) * U, if i == 0 then 0 else math.cos(a) * 0.5 * U)
		table.insert(self.mound, b)
	end
	-- the snowballs they hold, stacked beside them
	self.ammo = {}
	for i, o in { { 0, 0, 0 }, { 0.34, 0, 0.06 }, { 0.17, 0, 0.3 }, { 0.12, 0.26, 0.1 }, { 0.32, 0.26, 0.2 }, { 0.2, 0.5, 0.14 } } do
		local b = ball(parent, Vector3.new(0.34, 0.34, 0.34) * U, "ffffff", Enum.Material.Snow)
		b.CFrame = home * CFrame.new((0.85 + o[1]) * U, (0.16 + o[2]) * U, (0.15 + o[3]) * U)
		b.Transparency = 1
		self.ammo[i] = b
	end
	local ring = Instance.new("Part")
	ring.Shape, ring.Anchored, ring.CanCollide, ring.CanQuery, ring.Material = Enum.PartType.Cylinder, true, false, false, Enum.Material.SmoothPlastic
	ring.Size, ring.CFrame, ring.Transparency = Vector3.new(0.1, 1.75 * U, 1.75 * U), home * CFrame.new(0, 0.03, 0) * CFrame.Angles(0, 0, math.rad(90)), 0
	ring.Color = Color3.fromRGB(232, 74, 92)
	ring.Parent = parent
	self.ring = ring
	model.Parent = parent
	self:step(0, 0)
	return self
end

function A:setAmmo(n)
	for i, b in self.ammo do
		b.Transparency = if i <= n and not self.dead then 0 else 1
	end
end

function A:head()
	return self.root * CFrame.new(0, 1.45 * U, 0).Position
end

-- puts every piece where the pose says. Called once a frame
function A:step(now)
	local p = self.pose
	local breath = if self.dead then 0 else math.sin(now * 2.4 + self.seed) * 0.035
	local root = self.home * CFrame.new(p.dx * U, (p.hop + p.sink) * U, p.dz * U) * CFrame.Angles(0, p.turn + p.spin, 0)
	self.root = root
	local body = root * CFrame.Angles(p.lean + breath * 0.5, 0, 0)
	local head = body * CFrame.new(self.piv.head) * CFrame.Angles(p.lean * -0.35 + breath, math.sin(now * 0.7 + self.seed) * 0.14 + p.look, 0) * CFrame.new(-self.piv.head)
	local aR = body * CFrame.new(self.piv.armR) * CFrame.Angles(p.aR, 0, 0.12 + breath) * CFrame.new(-self.piv.armR)
	local aL = body * CFrame.new(self.piv.armL) * CFrame.Angles(p.aL, 0, -0.12 - breath) * CFrame.new(-self.piv.armL)
	local at = { head = head, body = body, armR = aR, armL = aL, feet = root }
	local blink = not self.dead and (now * 0.31 + self.seed) % 1 < 0.03
	local parts, cfs = {}, {}
	for i, x in self.parts do
		parts[i], cfs[i] = x[1], at[x[3]] * x[2]
		if x[4] then
			x[1].Transparency = if blink then 1 else 0
		end
	end
	local n = #parts
	local up = p.fort
	for i, x in self.fort do
		parts[n + i], cfs[n + i] = x[1], self.home * CFrame.new(0, (up - 1) * 1.5 * U, 0) * x[2]
		x[1].Transparency = if up < 0.03 then 1 else 0
	end
	workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
end

return A
