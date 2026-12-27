-- runs the match: picks a room of players, fills it with bots, collects moves, works out the round and tells everybody
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Rules = require(RS.Shared.Rules)

Players.CharacterAutoLoads = false
local remote = Instance.new("RemoteEvent")
remote.Name = "Snowball"
remote.Parent = RS

local SEATS, FILL = 8, 4
local NAMES = { "Holly", "Mittens", "Tinsel", "Blitz", "Clover", "Noel", "Dash", "Pepper" }
local wish, wins, acts, match, phase, ends = {}, {}, {}, nil, "lobby", 0

local function id(player)
	return "u" .. player.UserId
end
local function everyone(msg)
	remote:FireAllClients(msg)
end
local function people()
	local n = 0
	for _, p in match.players do
		if not p.bot and p.alive then
			n += 1
		end
	end
	return n
end
-- moves are secret until everybody has picked: only who is ready goes out
local function ready()
	local t = {}
	for k in acts do
		table.insert(t, k)
	end
	return t
end

remote.OnServerEvent:Connect(function(player, msg)
	if type(msg) ~= "table" then
		return
	end
	if msg.k == "char" and type(msg.char) == "string" and Rules.CHARS[msg.char] then
		wish[id(player)] = msg.char
	elseif msg.k == "hello" then
		remote:FireClient(player, { k = "sync", match = match, phase = phase, left = math.max(0, ends - os.clock()), wins = wins })
	elseif msg.k == "act" and phase == "pick" and match and type(msg.a) == "table" then
		local p = Rules.find(match, id(player))
		local a = { t = msg.a.t, to = if type(msg.a.to) == "string" then msg.a.to else nil }
		if p and Rules.legal(match, p, a) then
			acts[p.id] = a
			everyone({ k = "ready", ids = ready() })
		end
	end
end)
-- somebody who leaves becomes a bot, so the match goes on
Players.PlayerRemoving:Connect(function(player)
	wish[id(player)] = nil
	wins[id(player)] = nil
	if match then
		local p = Rules.find(match, id(player))
		if p then
			p.bot = true
			p.name = p.name .. " (bot)"
		end
	end
end)

local function waitUntil(secs, done)
	ends = os.clock() + secs
	while os.clock() < ends and not (done and done()) do
		task.wait(0.1)
	end
end

while true do
	repeat
		task.wait(0.2)
	until #Players:GetPlayers() > 0
	phase = "lobby"
	match = nil
	everyone({ k = "lobby", left = 12, wins = wins })
	waitUntil(12)

	local list, used = {}, {}
	for _, p in Players:GetPlayers() do
		if #list < SEATS then
			table.insert(list, { id = id(p), name = p.DisplayName, char = wish[id(p)] or Rules.ORDER[math.random(#Rules.ORDER)] })
		end
	end
	if #list == 0 then
		continue
	end
	while #list < FILL do
		local n
		repeat
			n = NAMES[math.random(#NAMES)]
		until not used[n]
		used[n] = true
		table.insert(list, { id = "b" .. #list, name = n, char = Rules.ORDER[math.random(#Rules.ORDER)], bot = true })
	end
	match = Rules.newMatch(list)
	phase = "intro"
	everyone({ k = "start", match = match })
	task.wait(3)

	while not match.over do
		local ev = Rules.startRound(match)
		acts = {}
		phase = "pick"
		everyone({ k = "pick", match = match, ev = ev, left = Rules.SECS })
		task.delay(0.8 + math.random(), function()
			if phase == "pick" then
				for _, p in match.players do
					if p.bot and p.alive and not acts[p.id] then
						acts[p.id] = Rules.botMove(match, p.id)
					end
				end
				everyone({ k = "ready", ids = ready() })
			end
		end)
		local t0 = os.clock()
		waitUntil(Rules.SECS, function()
			if os.clock() - t0 < 2 then
				return false
			end
			for _, p in match.players do
				if p.alive and not p.bot and not acts[p.id] then
					return false
				end
			end
			-- nobody real is left in the fight, so don't keep them waiting
			return people() > 0 or os.clock() - t0 > 2.5
		end)
		for _, p in match.players do
			if p.bot and p.alive and not acts[p.id] then
				acts[p.id] = Rules.botMove(match, p.id)
			end
		end
		phase = "show"
		local before = {}
		for _, p in match.players do
			before[p.id] = p.hp
		end
		local res = Rules.resolve(match, acts)
		-- long enough for everything to play on every device
		local secs = 1.6
		local balls, kos = 0, 0
		for _, e in res.events do
			if e.e == "power" then
				secs += 1.3
			elseif e.e == "ball" then
				balls += 1
			elseif e.e == "ko" then
				kos += 1
			end
		end
		secs += (if balls > 0 then 1.5 else 0) + kos * 1.5
		everyone({ k = "show", res = res, match = match, secs = secs })
		task.wait(secs)
	end
	phase = "over"
	for _, w in match.winners do
		wins[w] = (wins[w] or 0) + 1
	end
	everyone({ k = "over", match = match, wins = wins })
	task.wait(6)
end
