-- everything you hear: effects and announcer lines cut out of two files, and two pieces of music
local RS = game:GetService("ReplicatedStorage")
local Tween = game:GetService("TweenService")
local Bits = require(script.Parent.Sounds)
local ids = RS:WaitForChild("SoundIds")
local A = { on = { music = true, voice = true } }
local box = Instance.new("Folder")
box.Name = "SnowballSounds"
box.Parent = game:GetService("SoundService")

local function piece(id, span, volume, speed)
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume, s.PlaybackSpeed = volume, speed or 1
	s.PlaybackRegionsEnabled, s.PlaybackRegion = true, NumberRange.new(span[1], span[2])
	s.Parent = box
	s:Play()
	task.delay((span[2] - span[1]) / (speed or 1) + 1.5, function()
		s:Destroy()
	end)
	return s
end

-- sounds you hear often have three takes, so they never repeat exactly
local MANY = { whoosh = true, splat = true, crunch = true }
function A.fx(name, speed, volume)
	local key = if MANY[name] then name .. math.random(3) else name
	local two = not Bits.fx[key]
	local span = Bits.fx[key] or Bits.fx2[key]
	if not span then
		return warn("no sound called " .. tostring(name))
	end
	piece(if two then ids.fx2.Value else ids.fx.Value, span, 0.75 * (volume or 1), (speed or 1) * (0.97 + math.random() * 0.06))
end

-- music fades from one piece to the next, and steps back while the announcer talks
local LEVEL = { menu = 0.34, battle = 0.3 }
local tunes, playing, busy = {}, nil, 0
for k in LEVEL do
	local s = Instance.new("Sound")
	s.Name, s.SoundId, s.Looped, s.Volume = k, ids[k].Value, true, 0
	s.Parent = box
	tunes[k] = s
end
local function level(secs)
	for k, s in tunes do
		local v = if k == playing and A.on.music then LEVEL[k] * (if os.clock() < busy then 0.4 else 1) else 0
		Tween:Create(s, TweenInfo.new(secs), { Volume = v }):Play()
	end
end
function A.music(k)
	if playing ~= k then
		playing = k
		tunes[k].TimePosition = 0
		tunes[k]:Play()
		level(0.8)
	end
end
function A.toggle()
	A.on.music = not A.on.music
	level(0.3)
	return A.on.music
end

-- the announcer: one line at a time. A new line waits a moment for the last one, or is skipped
function A.say(name, patience)
	local now, span, file = os.clock(), nil, nil
	for _, k in { "voice", "voice2", "voice3" } do
		if Bits[k][name] and ids:FindFirstChild(k) then
			span, file = Bits[k][name], ids[k].Value
		end
	end
	if not span then
		return
	end
	local wait_ = math.max(0, busy - now)
	if wait_ > (patience or 0.7) or not A.on.voice then
		return
	end
	busy = now + wait_ + span[2] - span[1] + 0.12
	local mine = busy
	task.delay(wait_, function()
		piece(file, span, 1)
		level(0.12)
		task.wait(span[2] - span[1] + 0.15)
		if busy == mine then
			level(0.5)
		end
	end)
end
-- waits until the announcer has finished
function A.done()
	while os.clock() < busy do
		task.wait(0.05)
	end
end
return A
