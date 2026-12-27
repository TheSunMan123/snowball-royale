-- the snowy clearing: ground, frozen pond, pines, cabin, string lights, falling snow
local Lighting = game:GetService("Lighting")
local W = {}
local U = 3 -- studs per unit of the web game
W.U = U
local rng = Random.new(7)

function W.build()
	local f = Instance.new("Folder")
	f.Name = "Arena"
	f.Parent = workspace
	local function part(size, cf, colour, material, shape)
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p.Size, p.CFrame = size * U, CFrame.new(cf.Position * U) * cf.Rotation
		p.Color, p.Material = Color3.fromHex(colour), material or Enum.Material.SmoothPlastic
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		if shape == "ball" then
			local m = Instance.new("SpecialMesh")
			m.MeshType = Enum.MeshType.Sphere
			m.Parent = p
		elseif shape == "tube" then
			p.Shape = Enum.PartType.Cylinder
		end
		p.Parent = f
		return p
	end
	local at = CFrame.new
	part(Vector3.new(160, 2, 160), at(0, -1, 0), "eef4ff", Enum.Material.Snow)
	-- pond with a rim of snow
	part(Vector3.new(0.06, 4.3, 4.3), at(0, 0.02, 0) * CFrame.Angles(0, 0, math.rad(90)), "a9dcee", Enum.Material.Ice, "tube")
	for i = 0, 21 do
		local a = i / 22 * math.pi * 2
		local s = rng:NextNumber(0.42, 0.62)
		part(Vector3.new(s * 1.5, s * 0.75, s * 1.1), at(math.cos(a) * 2.2, 0.04, math.sin(a) * 2.2) * CFrame.Angles(0, -a, 0), "ffffff", nil, "ball")
	end
	-- pines: three smooth cones, each with a cap of snow
	local function cone(d, h, cf, colour)
		local p = part(Vector3.new(d, h, d), cf, colour)
		local m = Instance.new("SpecialMesh")
		m.MeshType, m.MeshId = Enum.MeshType.FileMesh, "rbxassetid://1033714"
		m.Scale = Vector3.new(d * 0.46, h * 0.85, d * 0.46) * U
		m.Parent = p
		return p
	end
	local function pine(x, z, s, dark)
		part(Vector3.new(0.9, 0.34, 0.34) * s, at(x, 0.4 * s, z) * CFrame.Angles(0, 0, math.rad(90)), "6d4a3a", nil, "tube")
		for k = 0, 2 do
			local w, y = (1.9 - k * 0.45) * s, (1.25 + k * 0.8) * s
			cone(w, 1.3 * s, at(x, y, z), dark)
			cone(w * 0.62, 0.84 * s, at(x, y + 0.26 * s, z), "ffffff")
		end
	end
	local greens = { "2f6b5a", "28604f", "3a7a62" }
	for i = 1, 34 do
		local a = math.rad(rng:NextNumber(178, 362))
		local d = rng:NextNumber(9.5, 21)
		pine(math.cos(a) * d * 1.15, math.sin(a) * d * 0.8 - 1.5, rng:NextNumber(1.3, 2.3), greens[i % 3 + 1])
	end
	-- cabin
	local C = at(-7.4, 0, -8.6) * CFrame.Angles(0, math.rad(24), 0)
	part(Vector3.new(4, 2.6, 3.3), C * at(0, 1.3, 0), "6b4434", nil)
	for k = 0, 5 do
		part(Vector3.new(4.25, 0.42, 0.42), C * at(0, 0.25 + k * 0.45, 1.68), "7d5240", nil, "tube")
	end
	for k = 0, 6 do
		part(Vector3.new(4.4 - k * 0.62, 0.3, 3.4), C * at(0, 2.75 + k * 0.27, 0), "6d4128", Enum.Material.Wood)
	end
	for _, s in { -1, 1 } do
		part(Vector3.new(3.3, 0.36, 4.5), C * at(s * 1.25, 3.62, 0) * CFrame.Angles(0, 0, -s * 0.69), "ffffff", Enum.Material.Snow)
	end
	part(Vector3.new(0.95, 1.95, 0.16), C * at(0, 1.05, 1.9), "8f2834")
	for _, x in { -1.35, 1.35 } do
		local w = part(Vector3.new(0.85, 0.85, 0.1), C * at(x, 1.6, 1.93), "ffc25a", Enum.Material.Neon)
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness = w.Color, 12, 0.5
		l.Parent = w
	end
	-- string lights between posts
	local posts, colours = { { -6.2, -4.6 }, { -2.3, -6.2 }, { 2.3, -6.2 }, { 6.2, -4.6 } }, { "ffd98a", "ff6b78", "7fd0ff", "8dffbb" }
	for i, p in posts do
		part(Vector3.new(3.4, 0.17, 0.17), at(p[1], 1.7, p[2]) * CFrame.Angles(0, 0, math.rad(90)), "7b452b", Enum.Material.Wood, "tube")
		part(Vector3.new(0.34, 0.24, 0.34), at(p[1], 3.45, p[2]), "ffffff", nil, "ball")
		local q = posts[i + 1]
		if q then
			for k = 1, 8 do
				local t = k / 9
				part(Vector3.new(0.19, 0.19, 0.19), at(p[1] + (q[1] - p[1]) * t, 3.25 - math.sin(t * math.pi) * 0.75, p[2] + (q[2] - p[2]) * t), colours[k % 4 + 1], Enum.Material.Neon, "ball")
			end
		end
	end
	-- the big tree with lights
	pine(7.6, -8.6, 2.7, "2f8a66")
	for i = 0, 40 do
		local t = i / 40
		local a = i * 2.4
		local r = (1 - t) * 2.35
		part(Vector3.new(0.24, 0.24, 0.24), at(7.6 + math.cos(a) * r, 2.2 + t * 5.6, -8.6 + math.sin(a) * r), colours[i % 4 + 1], Enum.Material.Neon, "ball")
	end
	part(Vector3.new(0.75, 0.75, 0.75), at(7.6, 9.1, -8.6), "ffd24a", Enum.Material.Neon, "ball")
	-- hills on the horizon
	for i = 0, 8 do
		part(Vector3.new(22, rng:NextNumber(8, 15), 12), at(-40 + i * 10, -1, -34 - (i % 2) * 5), if i % 2 == 0 then "cfcfe6" else "dcd8ea", nil, "ball")
	end
	-- falling snow
	local sky = part(Vector3.new(34, 0.2, 26), at(0, 14, -3), "ffffff")
	sky.Transparency = 1
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	e.Rate, e.Lifetime, e.Speed = 90, NumberRange.new(7, 9), NumberRange.new(5, 7)
	e.EmissionDirection = Enum.NormalId.Bottom
	e.Size, e.Transparency, e.LightInfluence = NumberSequence.new(0.35), NumberSequence.new(0.15), 0
	e.SpreadAngle = Vector2.new(12, 12)
	e.Parent = sky

	Lighting.ClockTime, Lighting.Brightness = 16.6, 2.2
	Lighting.Ambient, Lighting.OutdoorAmbient = Color3.fromRGB(165, 158, 172), Color3.fromRGB(178, 174, 196)
	Lighting.GlobalShadows, Lighting.ExposureCompensation = true, 0.05
	for _, c in Lighting:GetChildren() do
		c:Destroy()
	end
	local a = Instance.new("Atmosphere")
	a.Density, a.Offset, a.Color, a.Decay, a.Glare, a.Haze = 0.3, 0.1, Color3.fromRGB(255, 196, 200), Color3.fromRGB(214, 150, 190), 0.2, 1.6
	a.Parent = Lighting
	local b = Instance.new("BloomEffect")
	b.Intensity, b.Size, b.Threshold = 0.5, 22, 1.6
	b.Parent = Lighting
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Saturation, cc.Contrast = 0.12, 0.06
	cc.Parent = Lighting
	return f
end

return W
