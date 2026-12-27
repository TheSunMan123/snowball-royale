-- the snowy clearing: ground, frozen pond, pines, cabin, string lights, falling snow
local Lighting = game:GetService("Lighting")
local W = {}
local U = 3 -- studs per unit of the web game
W.U = U
local Models = require(script.Parent.Models)
-- Studio turns models half way round when it imports them, so this turns them back
function W.middle(name, scale)
	return CFrame.new(Models[name].at * (scale or 1) * U) * CFrame.Angles(0, math.pi, 0)
end
local meshes = game:GetService("ReplicatedStorage"):WaitForChild("Meshes")
-- a copy of one of our Blender models, standing at a spot measured in game units
function W.model(name, cf, scale, parent)
	local m, p = Models[name], meshes[name]:Clone()
	scale = scale or 1
	p.Size = m.size * scale * U
	p.CFrame = CFrame.new(cf.Position * U) * cf.Rotation * W.middle(name, scale)
	p.Parent = parent
	return p
end
local rng = Random.new(7)

function W.build()
	local f = Instance.new("Folder")
	f.Name = "Arena"
	f.Parent = workspace
	-- trees, cabin and lights can step aside while the camera is down low in a cutscene
	local town = Instance.new("Folder")
	town.Name = "Town"
	town.Parent = f
	W.townFolder, W.arena = town, f
	local function part(size, cf, colour, material, shape, into)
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
		p.Parent = into or f
		return p
	end
	local at = CFrame.new
	part(Vector3.new(160, 2, 160), at(0, -1, 0), "eef4ff", Enum.Material.Snow)
	-- pond with a rim of snow
	part(Vector3.new(0.06, 4.3, 4.3), at(0, 0.02, 0) * CFrame.Angles(0, 0, math.rad(90)), "a9dcee", Enum.Material.Ice, "tube")
	W.model("rim", at(0, 0, 0), 0.94, f)
	-- pines, the far ones without shadows so phones keep up
	for i = 1, 38 do
		local a = math.rad(rng:NextNumber(178, 362))
		local d = rng:NextNumber(9.5, 21)
		local p = W.model(if i % 2 == 0 then "pineA" else "pineB", at(math.cos(a) * d * 1.15, 0, math.sin(a) * d * 0.8 - 1.5) * CFrame.Angles(0, rng:NextNumber(0, 6.2), 0), rng:NextNumber(0.85, 1.5), town)
		p.CastShadow = d < 15
	end
	-- cabin, with warm light in the windows
	local C = at(-7.6, 0, -8.8) * CFrame.Angles(0, math.rad(26), 0)
	W.model("cabin", C, 1, town)
	local glow = W.model("cabin_glow", C, 1, town)
	glow.TextureID, glow.Color, glow.Material, glow.CastShadow = "", Color3.fromHex("f08a24"), Enum.Material.Neon, false
	local warm = part(Vector3.new(0.2, 0.2, 0.2), C * at(0, 1.5, 2.6), "ffffff", nil, nil, town)
	warm.Transparency = 1
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness = Color3.fromHex("ffb648"), 16, 0.9
	l.Parent = warm
	-- soft drifts here and there
	for _, d in { { -5.2, -5.6, 1.1 }, { 4.4, -7.4, 1.3 }, { -10.8, -5.4, 1.5 }, { 10.6, -5.2, 1.4 }, { 0.4, -8.6, 1.2 } } do
		W.model("mound", at(d[1], -0.1, d[2]) * CFrame.Angles(0, d[1], 0), d[3], town)
	end
	-- string lights between posts
	local posts, colours = { { -6.2, -4.6 }, { -2.3, -6.2 }, { 2.3, -6.2 }, { 6.2, -4.6 } }, { "ffd98a", "ff6b78", "7fd0ff", "8dffbb" }
	for i, p in posts do
		W.model("post", at(p[1], 0, p[2]), 1, town)
		local q = posts[i + 1]
		if q then
			for k = 1, 8 do
				local t = k / 9
				part(Vector3.new(0.19, 0.19, 0.19), at(p[1] + (q[1] - p[1]) * t, 3.25 - math.sin(t * math.pi) * 0.75, p[2] + (q[2] - p[2]) * t), colours[k % 4 + 1], Enum.Material.Neon, "ball", town)
			end
		end
	end
	-- the big tree with lights
	W.model("pineA", at(7.6, 0, -8.6), 2.1, town)
	for i = 0, 54 do
		local t = i / 54
		local tier = math.floor(t * 4.999)
		local a = i * 2.4
		local r = (1.25 - tier * 0.21) * 1.03 * 2.1
		part(Vector3.new(0.22, 0.22, 0.22), at(7.6 + math.cos(a) * r, (0.47 + tier * 0.62) * 2.1, -8.6 + math.sin(a) * r), colours[i % 4 + 1], Enum.Material.Neon, "ball", town)
	end
	local star = W.model("star", at(7.6, 9.1, -8.6) * CFrame.Angles(0, -0.5, 0), 1.25, town)
	star.TextureID, star.Color, star.Material = "", Color3.fromHex("ffd24a"), Enum.Material.Neon
	W.model("gift", at(5.9, 0, -6.6) * CFrame.Angles(0, -0.4, 0), 0.95, town)
	W.model("gift", at(9.1, 0, -6.3) * CFrame.Angles(0, 0.5, 0), 0.8, town)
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

	Lighting.ClockTime, Lighting.Brightness = 16.6, 2.5
	Lighting.Ambient, Lighting.OutdoorAmbient = Color3.fromRGB(186, 176, 186), Color3.fromRGB(196, 190, 208)
	Lighting.GlobalShadows, Lighting.ExposureCompensation = true, 0.18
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
	cc.Name = "ColorCorrection"
	cc.Saturation, cc.Contrast = 0.02, 0.04
	cc.Parent = Lighting
	return f
end

function W.town(on)
	W.townFolder.Parent = if on then W.arena else nil
end

return W
