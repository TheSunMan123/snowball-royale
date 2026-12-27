-- The rules of Snowball Royale. The server runs these. Every device animates the events they return.
-- Same numbers as the web game (source/src/engine.js). tests/parity.py checks the two against each other.
local R = {}
R.LIVES, R.MAX_AMMO, R.GIANT, R.FORT, R.STORM, R.SECS, R.POWER = 3, 6, 3, 2, 11, 15, 3

R.CHARS = {
	pip = { name = "Pip", power = "slide", title = "Belly slide", text = "Dodge everything this round and scoop up a snowball" },
	frosty = { name = "Frosty", power = "patch", title = "Patch up", text = "Get a life back" },
	rudy = { name = "Rudy", power = "rush", title = "Antler rush", text = "Charge a rival. Takes a life, even through a fort", aim = true },
	bjorn = { name = "Bjorn", power = "boulder", title = "Boulder", text = "Throw a free giant snowball", aim = true },
}
R.ORDER = { "pip", "frosty", "rudy", "bjorn" }

function R.newMatch(list)
	local m = { round = 0, storm = false, over = false, tie = false, winners = {}, players = {} }
	for _, p in list do
		table.insert(m.players, { id = p.id, name = p.name, char = p.char, bot = p.bot or false, hp = R.LIVES, ammo = 1, fort = R.FORT, pow = 1, alive = true, hits = 0, kos = 0, grudge = {} })
	end
	return m
end

function R.find(m, id)
	for _, p in m.players do
		if p.id == id then
			return p
		end
	end
	return nil
end

local function duel(m)
	return #m.players == 2
end

-- Bjorn's free giant was as strong as a Legendary in 1v1, so there it costs a snowball
function R.price(m, p)
	return if duel(m) and p.char == "bjorn" then 1 else 0
end

function R.startRound(m)
	m.round += 1
	local ev = {}
	if m.round == R.STORM then
		m.storm = true
		table.insert(ev, { e = "storm" })
	end
	if m.storm then
		for _, p in m.players do
			if p.alive then
				p.ammo = math.min(R.MAX_AMMO, p.ammo + 1)
			end
		end
	end
	return ev
end

function R.legal(m, p, a)
	if not p or not p.alive or type(a) ~= "table" then
		return false
	end
	local foe = if a.to then R.find(m, a.to) else nil
	local aimed = foe ~= nil and foe.alive and foe ~= p
	if a.t == "throw" then
		return p.ammo >= 1 and aimed
	elseif a.t == "giant" then
		return p.ammo >= R.GIANT and aimed
	elseif a.t == "block" then
		return p.fort > 0 and not m.storm
	elseif a.t == "load" then
		return p.ammo < R.MAX_AMMO
	elseif a.t == "power" then
		if p.pow <= 0 or m.round < R.POWER or p.ammo < R.price(m, p) then
			return false
		end
		if p.char == "frosty" and p.hp >= R.LIVES then
			return false
		end
		return not R.CHARS[p.char].aim or aimed
	end
	return false
end

-- everybody's moves happen at once. Returns what to show, in order
function R.resolve(m, acts)
	local live, A, dmg, from, ev, shots = {}, {}, {}, {}, {}, {}
	for _, p in m.players do
		if p.alive then
			table.insert(live, p)
			local a = acts[p.id]
			A[p.id] = if R.legal(m, p, a) then { t = a.t, to = a.to } else { t = if p.ammo < R.MAX_AMMO then "load" else "idle" }
			dmg[p.id], from[p.id] = 0, {}
		end
	end
	local function hurt(v, n, b)
		dmg[v.id] += n
		if b and b ~= v then
			table.insert(from[v.id], { b, n })
		end
	end
	for _, p in live do
		local a = A[p.id]
		if a.t == "block" then
			p.fort -= 1
		else
			p.fort = math.min(R.FORT, p.fort + 1)
		end
		if a.t == "load" then
			p.ammo += 1
		elseif a.t == "throw" then
			p.ammo -= 1
		elseif a.t == "giant" then
			p.ammo -= R.GIANT
		end
		if a.t == "throw" or a.t == "giant" then
			table.insert(shots, { p, R.find(m, a.to), a.t == "giant" })
		end
	end
	local function safe(q)
		return A[q.id].t == "power" and q.char == "pip"
	end
	for _, p in live do
		local a = A[p.id]
		if a.t == "power" then
			p.pow -= 1
			p.ammo -= R.price(m, p)
			local k = R.CHARS[p.char].power
			local e = { e = "power", by = p.id, k = k, to = if R.CHARS[p.char].aim then a.to else nil }
			table.insert(ev, e)
			if k == "slide" then
				p.ammo = math.min(R.MAX_AMMO, p.ammo + 1)
			elseif k == "patch" then
				p.hp = math.min(R.LIVES, p.hp + 1)
			elseif k == "rush" then
				local q = R.find(m, a.to)
				e.ok = not safe(q)
				if e.ok then
					e.n = 1
					hurt(q, 1, p)
				end
			elseif k == "boulder" then
				table.insert(shots, { p, R.find(m, a.to), true })
			end
		end
	end
	for _, s in shots do
		local p, q, g = s[1], s[2], s[3]
		local res, n = "hit", if g then 2 else 1
		if safe(q) then
			res, n = "dodge", 0
		elseif A[q.id].t == "block" then
			-- a fort stops a snowball, and takes one life off a giant
			res, n = if g then "smash" else "block", if g then 1 else 0
		end
		if n > 0 then
			hurt(q, n, p)
		end
		q.grudge[p.id] = (q.grudge[p.id] or 0) + 1
		table.insert(ev, { e = "ball", by = p.id, to = q.id, g = g, res = res, n = n })
	end
	local down = {}
	for _, p in live do
		if dmg[p.id] > 0 then
			p.hp -= math.min(p.hp, dmg[p.id])
			local seen = {}
			for _, f in from[p.id] do
				f[1].hits += f[2]
				if p.hp <= 0 and not seen[f[1]] then
					seen[f[1]] = true
					f[1].kos += 1
				end
			end
			if p.hp <= 0 then
				p.alive = false
				table.insert(down, p.id)
			end
		end
	end
	if #down > 0 then
		table.insert(ev, { e = "ko", ids = down })
	end
	local left = {}
	for _, p in m.players do
		if p.alive then
			table.insert(left, p)
		end
	end
	if #left <= 1 then
		m.over = true
		if #left == 1 then
			m.winners = { left[1].id }
		else
			-- the last ones buried each other: whoever landed the most hits wins, or they share it
			local best = 0
			for _, id in down do
				best = math.max(best, R.find(m, id).hits)
			end
			m.winners = {}
			for _, id in down do
				if R.find(m, id).hits == best then
					table.insert(m.winners, id)
				end
			end
			m.tie = #m.winners > 1
		end
	end
	return { acts = A, events = ev }
end

function R.botMove(m, id, rnd)
	rnd = rnd or math.random
	local p, foes, armed = R.find(m, id), {}, 0
	for _, q in m.players do
		if q.alive and q ~= p then
			table.insert(foes, q)
			armed += if q.ammo > 0 then 1 else 0
		end
	end
	local w, total = {}, 0
	local function add(a, n)
		if n > 0 and R.legal(m, p, a) then
			table.insert(w, { a, n })
			total += n
		end
	end
	local heat, k = armed / math.max(1, #foes) * (if p.hp == 1 then 1.5 else 1), R.CHARS[p.char].power
	for _, q in foes do
		local s = 1 + (p.grudge[q.id] or 0) * 0.35 + (3 - q.hp) * 0.45 + (if q.ammo > 0 then 0.35 else 0) + (if q.fort == 0 then 1 else 0)
		add({ t = "throw", to = q.id }, s * 2.4 / #foes)
		add({ t = "giant", to = q.id }, s * (if q.hp <= 2 then 3.4 else 2) / #foes)
		if k == "rush" or k == "boulder" then
			add({ t = "power", to = q.id }, s * 0.8 / #foes)
		end
	end
	if k == "slide" then
		add({ t = "power" }, heat * (if p.hp < 3 then 0.9 else 0.35))
	elseif k == "patch" then
		add({ t = "power" }, if p.hp == 1 then 2.6 else 0.8)
	end
	add({ t = "load" }, if p.ammo == 0 then 3.2 elseif p.ammo < 3 then 1.5 else 0.3)
	add({ t = "block" }, heat * 2.1 * (if p.fort == R.FORT then 1 else 0.5))
	local r = rnd() * total
	for _, x in w do
		r -= x[2]
		if r <= 0 then
			return x[1]
		end
	end
	return if w[1] then w[1][1] else { t = "load" }
end

return R
