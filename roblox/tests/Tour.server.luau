-- a test, not part of the game: plays every character's power, one after another, with the outcomes listed in PLAN
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local E = require(RS.Shared.Engine)
Players.CharacterAutoLoads = false
local remote = Instance.new("RemoteEvent")
remote.Name = "Snowball"
remote.Parent = RS
local shown, go = 0, false
remote.OnServerEvent:Connect(function(_, m)
	if m.k == "done" then
		shown += 1
	elseif m.k == "play" then
		go = true
	end
end)
local PLAN = --PLAN
repeat task.wait(0.2) until #Players:GetPlayers() > 0
task.wait(4)
local me = Players:GetPlayers()[1]
for _, q in PLAN do
	local c, n = q.c, q.n or 4
	local list = { { id = if q.me then "b0" else "u" .. me.UserId, name = if q.me then "Holly" else me.DisplayName, char = if c == 0 then 5 else 0 } }
	list[2] = { id = if q.me then "u" .. me.UserId else "b1", name = "Star", char = c, bot = true }
	for i = 3, n do
		list[i] = { id = "b" .. i, name = "Rival " .. i, char = ({ 2, 7, 25, 1, 9, 6, 26 })[i - 2], bot = true }
	end
	for _, x in q.with or {} do
		list[x[1]].char = x[2]
	end
	local m = E.newMatch(list, false, false)
	for i, p in m.players do
		p.ball = (q.ball or {})[i]
	end
	remote:FireAllClients({ k = "start", match = m })
	task.wait(2.2)
	for r, set in q.r do
		E.startRound(m)
		m.round = math.max(m.round, 2 + r)
		if set.storm then m.storm = true end
		for i, h in set.hp or {} do m.players[i].hp = h end
		for i, h in set.ammo or {} do m.players[i].ammo = h end
		if set.f then set.f(m) end
		local acts = {}
		for i, p in m.players do
			local a = set[i] or { t = "load" }
			acts[p.id] = { t = a[1] or a.t, to = if a[2] then m.players[a[2]].id else nil }
			if p.frozen == true or p.frozen == 1 then acts[p.id] = { t = "frozen" } end
		end
		local pick = { k = "pick", match = m, ev = if set.storm then { { e = "storm" } } else {}, left = 1 }
		remote:FireAllClients(pick)
		task.wait(if set.storm then 2.5 else 0.8)
		local ok, res = pcall(E.resolve, m, acts)
		if not ok then
			warn("RULES", c, res)
			break
		end
		local s, t0 = shown, os.clock()
		print("TOUR", c, r, "start")
		remote:FireAllClients({ k = "show", res = res, match = m })
		repeat task.wait(0.05) until shown > s or os.clock() - t0 > 40
		print("TOUR", c, r, string.format("%.1f s", os.clock() - t0))
		if m.over == true then break end
	end
	task.wait(0.4)
end
print("TOUR finished")
