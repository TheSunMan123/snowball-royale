-- the look of every screen: chunky buttons with an edge, little drawn icons, bright gradients. The same style as the web game
local RS = game:GetService("ReplicatedStorage")
local sheets = RS:WaitForChild("Sheets")
local Icons = require(script.Parent.Icons)
local G = { INK = Color3.fromHex("1f2a50"), WHITE = Color3.new(1, 1, 1), FONT = Enum.Font.FredokaOne, BODY = Enum.Font.Nunito }
local hex = Color3.fromHex
G.RAR = {
	Common = { a = "a9b6cf", b = "6f7d9c", edge = "4c5876", glow = "c8d6f2", text = "ffffff" },
	Uncommon = { a = "4fdc8f", b = "189a5c", edge = "0c6139", glow = "6dffb0", text = "ffffff" },
	Rare = { a = "5cb0ff", b = "1f6ee0", edge = "11428b", glow = "6bb8ff", text = "ffffff" },
	Epic = { a = "b98aff", b = "6f35d6", edge = "43188c", glow = "b46bff", text = "ffffff" },
	Legendary = { a = "ffd95c", b = "f39a12", edge = "a35c00", glow = "ffc62e", text = "4a2a00" },
}
G.TINT = {
	throw = { "ff6474", "d92c44", "99162a" }, giant = { "ff9d3b", "e06a0b", "9c4705" }, block = { "4b9bff", "1f66cc", "11428b" }, load = { "7d9bd6", "4a68a8", "2f4678" }, power = { "ffd34d", "f0a010", "a86a00" },
	mirror = { "5fd0f5", "1f98cc", "0f6288" }, blizzard = { "5fd0f5", "1f98cc", "0f6288" }, bandage = { "ff8fb0", "d64a78", "912c4e" }, grab = { "35c489", "158a5a", "0b5b3a" }, red = { "ff5b6c", "d92c44", "99162a" }, off = { "b7bfd2", "8c96b0", "626c88" }, white = { "ffffff", "dfe9ff", "8e9fcf" },
}
function G.make(class, props, parent)
	local o = Instance.new(class)
	for k, v in props do
		o[k] = v
	end
	o.Parent = parent
	return o
end
local make = G.make
function G.round(o, r)
	make("UICorner", { CornerRadius = if r == 1 then UDim.new(0.5, 0) else UDim.new(0, r) }, o)
	return o
end
function G.outline(o, colour, w)
	make("UIStroke", { Color = colour, Thickness = w, ApplyStrokeMode = if o:IsA("TextLabel") then Enum.ApplyStrokeMode.Contextual else Enum.ApplyStrokeMode.Border }, o)
	return o
end
function G.text(parent, props)
	local d = { BackgroundTransparency = 1, Font = G.FONT, TextColor3 = G.WHITE, TextScaled = true, Text = "" }
	for k, v in props do
		d[k] = v
	end
	return make("TextLabel", d, parent)
end
-- a gradient from top to bottom
function G.grad(o, a, b)
	local g = o:FindFirstChildOfClass("UIGradient") or make("UIGradient", { Rotation = 90 }, o)
	o.BackgroundColor3 = G.WHITE
	g.Color = ColorSequence.new(hex(a), hex(b))
	return g
end
function G.setIcon(o, name)
	local r = Icons[name]
	o.Visible = r ~= nil
	if r then
		o.ImageRectOffset, o.ImageRectSize = Vector2.new(r[1], r[2]), Vector2.new(r[3], r[4])
	end
end
function G.icon(parent, name, props)
	local d = { BackgroundTransparency = 1, Image = sheets.icons.Value, ScaleType = Enum.ScaleType.Fit }
	for k, v in props do
		d[k] = v
	end
	local o = make("ImageLabel", d, parent)
	G.setIcon(o, name)
	return o
end
-- glow, rays, moon or star, from the effects sheet
local FX = { glow = { 0, 0 }, rays = { 1, 0 }, moon = { 0, 1 }, star = { 1, 1 } }
function G.fx(parent, name, props)
	local d = { BackgroundTransparency = 1, Image = sheets.fx.Value, ImageRectOffset = Vector2.new(FX[name][1] * 512 + 1, FX[name][2] * 512 + 1), ImageRectSize = Vector2.new(510, 510) }
	for k, v in props do
		d[k] = v
	end
	return make("ImageLabel", d, parent)
end
-- a chunky button: a darker edge underneath, a shiny face on top that sinks when you press it
function G.button(parent, props, tint, r)
	r = r or 16
	local b = make("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1 }, nil)
	for k, v in props do
		b[k] = v
	end
	local edge = G.round(make("Frame", { Position = UDim2.fromOffset(0, 5), Size = UDim2.fromScale(1, 1), BorderSizePixel = 0 }, b), r)
	local face = G.round(make("Frame", { Size = UDim2.fromScale(1, 1), BorderSizePixel = 0 }, b), r)
	local line = make("UIStroke", { Color = G.WHITE, Thickness = 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, face)
	G.round(make("Frame", { Position = UDim2.new(0, 7, 0, 3), Size = UDim2.new(1, -14, 0, 3), BackgroundColor3 = G.WHITE, BackgroundTransparency = 0.55, BorderSizePixel = 0 }, face), 2)
	b.Parent = parent
	local o = { b = b, face = face, line = line, up = 0 }
	function o.tint(t)
		if o.t ~= t then
			o.t = t
			G.grad(face, t[1], t[2])
			edge.BackgroundColor3 = hex(t[3])
		end
	end
	-- raised while it's the move you picked
	function o.lift(n)
		o.up = n
		face.Position = UDim2.fromOffset(0, -n)
	end
	b.InputBegan:Connect(function(i)
		if b.Active and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
			face.Position = UDim2.fromOffset(0, 4)
		end
	end)
	b.InputEnded:Connect(function()
		face.Position = UDim2.fromOffset(0, -o.up)
	end)
	b.MouseLeave:Connect(function()
		face.Position = UDim2.fromOffset(0, -o.up)
	end)
	o.tint(tint)
	return o
end
return G
