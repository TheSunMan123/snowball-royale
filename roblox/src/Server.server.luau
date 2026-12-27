-- runs the match: picks a room of players, fills it with bots, collects moves, works out the round and tells everybody
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local E = require(RS.Shared.Engine)
local Goals = require(RS.Shared.Goals)
local Save = require(script.Parent.Save)

Players.CharacterAutoLoads = false
local remote = Instance.new("RemoteEvent")
remote.Name = "Snowball"
remote.Parent = RS

local SEATS, FILL, LOOK = 8, 4, 9
local NAMES = { "Holly", "Mittens", "Tinsel", "Blitz", "Clover", "Noel", "Dash", "Pepper" }
-- these come from raids, Adventure and accounts on the web, so for now only the owner can play them here
local LOCKED = { [8] = true, [12] = true, [19] = true, [22] = true, [37] = true }
-- sometimes a legend turns up as a bot: one in seven, and one in five for the epics
local LURK = { { 1 / 7, { 8, 4, 22, 37 } }, { 1 / 5, { 12, 19 } } }
local wish, acts, match, phase, ends, shown = {}, {}, nil, "lobby", 0, {}
local lookers, set = {}, {}
-- next: who pressed a button on the results, skip: who has seen enough, did: powers and presents used this match
local nextUp, skip, did = {}, {}, {}

local function T(v)
	return v ~= nil and v ~= false and v ~= 0 and v ~= ""
end
local function id(player)
	return "u" .. player.UserId
end
local function everyone(msg)
	remote:FireAllClients(msg)
end
local function find(k)
	for _, p in match.players do
		if p.id == k then
			return p
		end
	end
	return nil
end
local function owner(player)
	return Run:IsStudio() or game.CreatorType == Enum.CreatorType.User and player.UserId == game.CreatorId
end
local function may(player, c)
	return E.POWERS[c + 1] ~= nil and table.find(E.ORDER, c) ~= nil and (not LOCKED[c] or owner(player))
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
	local me = id(player)
	if msg.k == "char" and type(msg.char) == "number" and msg.char % 1 == 0 and may(player, msg.char) then
		wish[me] = msg.char
	elseif msg.k == "hello" then
		local d = Save.get(player)
		remote:FireClient(player, { k = "sync", match = match, phase = phase, left = math.max(0, ends - os.clock()), owner = owner(player), me = d })
	elseif msg.k == "ball" and type(msg.n) == "number" and Goals.BALLS[msg.n] then
		local d = Save.get(player)
		if Goals.level(d.xp) >= Goals.BALLS[msg.n].at then
			d.ball = msg.n
			remote:FireClient(player, { k = "me", me = d })
		end
	elseif (msg.k == "again" or msg.k == "menu") and phase == "over" then
		nextUp[me] = msg.k
	elseif msg.k == "skip" and match and phase ~= "over" and phase ~= "lobby" then
		skip[me] = true
	elseif msg.k == "play" and phase == "lobby" then
		-- the menu stays open until somebody presses Play. Then everyone else gets a few seconds
		if not next(set) then
			ends = os.clock() + 12
		end
		set[me] = true
		everyone({ k = "count", left = math.max(0, ends - os.clock()), n = #Players:GetPlayers() })
	elseif msg.k == "done" and match and msg.r == match.round then
		shown[me] = true
	elseif msg.k == "act" and (phase == "pick" or phase == "peek" and lookers[me]) and match and type(msg.a) == "table" then
		local p = find(me)
		local a = { t = msg.a.t, to = if type(msg.a.to) == "string" then msg.a.to else nil }
		if p and T(p.alive) and not T(p.frozen) and type(a.t) == "string" and not (phase == "peek" and a.t == "power") and T(E.legal(match, p, a)) then
			acts[me] = a
			everyone({ k = "ready", ids = ready() })
		end
	end
end)
-- somebody who leaves becomes a bot, so the match goes on
Players.PlayerRemoving:Connect(function(player)
	local me = id(player)
	wish[me], set[me], nextUp[me], skip[me] = nil, nil, nil, nil
	if match then
		local p = find(me)
		if p then
			p.bot = true
			p.name = p.name .. " (bot)"
		end
	end
end)

local function waitUntil(secs, done)
	ends = os.clock() + secs
	while os.clock() < ends and not (done and done()) do
		task.wait(0.05)
	end
end
local function bots()
	for _, p in match.players do
		if p.bot and T(p.alive) and not T(p.frozen) and not acts[p.id] then
			acts[p.id] = E.botMove(match, p.id)
		end
	end
end
-- somebody real who is still in the fight and hasn't picked
local function waiting()
	local n, left = 0, 0
	for _, p in match.players do
		if not p.bot and T(p.alive) then
			n += 1
			left += if acts[p.id] then 0 else 1
		end
	end
	return n, left
end

local function table_()
	local list, used, cast = {}, {}, {}
	for _, p in Players:GetPlayers() do
		if #list < SEATS then
			local c = wish[id(p)] or E.FREE[math.random(#E.FREE)]
			cast[c] = true
			table.insert(list, { id = id(p), name = p.DisplayName, char = c, ball = Save.get(p).ball })
		end
	end
	if #list == 0 then
		return nil
	end
	while #list < FILL do
		local n, c
		repeat
			n = NAMES[math.random(#NAMES)]
		until not used[n]
		repeat
			c = E.BOTC[math.random(#E.BOTC)]
		until not cast[c]
		used[n], cast[c] = true, true
		table.insert(list, { id = "b" .. #list, name = n, char = c, bot = true })
	end
	for _, L in LURK do
		if math.random() < L[1] then
			local b, who = {}, {}
			for _, s in list do
				if s.bot and not s.guest then
					table.insert(b, s)
				end
			end
			for _, c in L[2] do
				if not cast[c] then
					table.insert(who, c)
				end
			end
			if #b > 0 and #who > 0 then
				local s, c = b[math.random(#b)], who[math.random(#who)]
				s.char, s.guest, cast[c] = c, true, true
			end
		end
	end
	return list
end

-- when everybody real is out and has pressed Skip, the bots finish the match on their own
local function allSkip()
	local n = 0
	for _, p in match.players do
		if not p.bot then
			n += 1
			if T(p.alive) or not skip[p.id] then
				return false
			end
		end
	end
	return n > 0
end
local function rush()
	local g = 0
	while not T(match.over) and g < 80 do
		g += 1
		E.startRound(match)
		acts = {}
		for _, p in match.players do
			if T(p.alive) then
				acts[p.id] = if T(p.frozen) then { t = "frozen" } else E.botMove(match, p.id)
			end
		end
		E.resolve(match, acts)
	end
end

while true do
	repeat
		task.wait(0.2)
	until #Players:GetPlayers() > 0
	phase, match = "lobby", nil
	set = {}
	local quick = true
	for _, p in Players:GetPlayers() do
		if nextUp[id(p)] == "again" then
			set[id(p)] = true
		else
			quick = false
		end
	end
	if not quick then
		if next(set) then
			ends = os.clock() + 12
		end
		everyone({ k = "lobby", left = math.max(0, ends - os.clock()), set = set, n = #Players:GetPlayers() })
	end
	nextUp = {}
	repeat
		task.wait(0.05)
		local all, any = true, next(set) ~= nil
		for _, p in Players:GetPlayers() do
			all = all and set[id(p)] == true
		end
	until any and (all or os.clock() > ends) or #Players:GetPlayers() == 0
	local list = table_()
	if not list then
		continue
	end
	match = E.newMatch(list, false, false)
	for i, s in list do
		match.players[i].ball = s.ball or if math.random() < 0.6 then 1 else math.random(#Goals.BALLS)
	end
	phase, skip, did = "intro", {}, {}
	everyone({ k = "start", match = match })
	task.wait(3.4)

	while not T(match.over) do
		if allSkip() then
			rush()
			break
		end
		local ev = E.startRound(match)
		acts, lookers = {}, {}
		for _, p in match.players do
			if T(p.alive) and T(p.frozen) then
				acts[p.id] = { t = "frozen" }
			end
		end
		phase = "pick"
		local secs = E.RULES.secs
		everyone({ k = "pick", match = match, ev = ev, left = secs })
		task.delay(0.8 + math.random(), function()
			if phase == "pick" then
				bots()
				everyone({ k = "ready", ids = ready() })
			end
		end)
		local t0 = os.clock()
		waitUntil(secs + 0.3, function()
			if allSkip() then
				return true
			end
			if os.clock() - t0 < 2.3 then
				return false
			end
			local n, left = waiting()
			-- when nobody real is left in the fight, don't keep them waiting
			return left == 0 and (n > 0 or os.clock() - t0 > 2.6)
		end)
		bots()
		for _, p in match.players do
			if T(p.alive) and not acts[p.id] then
				acts[p.id] = { t = if p.ammo < E.RULES.maxAmmo then "load" else "idle" }
			end
		end
		-- Night eyes: when everyone has locked in, anyone who used it sees all the picks and gets a few seconds to make a real move
		local L = {}
		for _, p in match.players do
			if not p.bot and T(p.alive) and T(E.usesEyes(match, p, acts[p.id])) then
				table.insert(L, p.id)
			end
		end
		if #L > 0 then
			local picks = table.clone(acts)
			for _, k in L do
				lookers[k] = true
				acts[k] = nil
			end
			phase = "peek"
			for _, p in Players:GetPlayers() do
				remote:FireClient(p, { k = "peek", ids = L, left = LOOK, picks = if lookers[id(p)] then picks else nil })
			end
			waitUntil(LOOK + 0.3, function()
				local _, left = waiting()
				return left == 0
			end)
			for _, k in L do
				local a = acts[k]
				acts[k] = if a then { t = a.t, to = a.to, eyes = 1 } else { t = "power", pre = 1 }
			end
		end
		phase = "show"
		shown = {}
		for _, p in match.players do
			local a = acts[p.id]
			if not p.bot and a and (a.t == "power" or a.t == "grab") then
				local d = did[p.id] or { power = 0, grab = 0 }
				d[a.t] += 1
				did[p.id] = d
			end
		end
		local res = E.resolve(match, acts)
		everyone({ k = "show", res = res, match = match })
		-- the next round starts when it has finished playing on every device
		local cap = os.clock() + 45
		repeat
			task.wait(0.05)
			local all = true
			for _, p in Players:GetPlayers() do
				all = all and shown[id(p)] == true
			end
		until all or os.clock() > cap
	end
	phase, nextUp = "over", {}
	local rushed = allSkip()
	for _, player in Players:GetPlayers() do
		local p, gain = find(id(player)), nil
		local d = Save.get(player)
		if p then
			local u = did[p.id] or { power = 0, grab = 0 }
			local won = table.find(match.winners, p.id) ~= nil and not T(match.tie)
			local list, xp0 = Goals.earn(d, { won = won, hits = p.hits, kos = p.kos, blocks = p.blocks, power = u.power, grab = u.grab }, Save.first(d))
			gain = { list = list, from = xp0 }
			d.char = p.char
			task.spawn(Save.save, player)
		end
		remote:FireClient(player, { k = "over", match = match, me = d, gain = gain, rushed = rushed })
	end
	-- the results stay up until everybody has pressed something, or for 20 seconds
	waitUntil(20, function()
		for _, player in Players:GetPlayers() do
			if not nextUp[id(player)] then
				return false
			end
		end
		return true
	end)
end
