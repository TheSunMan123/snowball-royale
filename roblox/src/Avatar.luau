-- one character: our own shapes, a head and arms that move, a snow fort, a snow mound, and poses
local Shapes = require(script.Parent.Shapes)
local World = require(script.Parent.World)
local U = World.U
local A = {}
A.__index = A

function A.new(char, home, parent)
	local s = Shapes[char]
	local self = setmetatable({ char = char, home = home, parts = {}, pose = { lean = 0, hop = 0, aR = 0, aL = 0, turn = 0, sink = 0, dx = 0, dz = 0, spin = 0, fort = 0, look = 0 }, dead = false, seed = math.random() * 6 }, A)
	local model = Instance.new("Model")
	model.Name = char
	self.model = model
	-- six pieces from Blender. The eyes ride on the head
	for _, k in { "body", "head", "armL", "armR", "eyes", "feet" } do
		local part = World.model(char .. "_" .. k, CFrame.new(), 1, model)
		table.insert(self.parts, { part, World.middle(char .. "_" .. k), if k == "eyes" then "head" else k, k == "eyes" and part.Size })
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
	self.fort = World.model("fort", CFrame.new(), 1, parent)
	self.fortAt = World.middle("fort")
	-- the mound left when somebody is buried
	self.mound = World.model("mound", CFrame.new(), 0.95, parent)
	self.mound.CFrame, self.mound.Transparency = home * World.middle("mound", 0.95), 1
	-- the snowballs they hold, stacked beside them
	self.ammo = {}
	for i, o in { { 0, 0, 0 }, { 0.34, 0, 0.06 }, { 0.17, 0, 0.3 }, { 0.12, 0.26, 0.1 }, { 0.32, 0.26, 0.2 }, { 0.2, 0.5, 0.14 } } do
		local b = World.model("snowball", CFrame.new(), 0.34, parent)
		b.CFrame = home * CFrame.new((0.85 + o[1]) * U, (0.16 + o[2]) * U, (0.15 + o[3]) * U) * CFrame.Angles(i, i * 2, 0)
		b.Transparency = 1
		self.ammo[i] = b
	end
	local ring = Instance.new("Part")
	ring.Shape, ring.Anchored, ring.CanCollide, ring.CanQuery, ring.Material = Enum.PartType.Cylinder, true, false, false, Enum.Material.SmoothPlastic
	ring.Size, ring.CFrame, ring.Transparency = Vector3.new(0.1, 1.5 * U, 1.5 * U), home * CFrame.new(0, 0.03, 0) * CFrame.Angles(0, 0, math.rad(90)), 0
	ring.Color = Color3.fromRGB(140, 178, 235)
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
			x[1].Size = if blink then x[4] * Vector3.new(1, 0.14, 1) else x[4]
		end
	end
	local n = #parts
	local up = p.fort
	parts[n + 1], cfs[n + 1] = self.fort, self.home * CFrame.new(0, (up - 1) * 1.5 * U, 0) * self.fortAt
	self.fort.Transparency = if up < 0.03 then 1 else 0
	workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
end

return A
