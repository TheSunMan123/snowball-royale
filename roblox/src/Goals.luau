-- everything you earn between matches: levels, the three goals of the day and the snowball colours. None of it changes who wins
local G = {}

-- how many points the next level takes
function G.need(level)
	return 40 + 15 * level
end
-- points so far -> level, points into it, points it takes
function G.level(xp)
	local n = 1
	while xp >= G.need(n) do
		xp -= G.need(n)
		n += 1
	end
	return n, xp, G.need(n)
end

-- colours you throw. c is the ball, t is its trail
G.BALLS = {
	{ n = "Snow", at = 1, c = "ffffff", t = "ffffff" },
	{ n = "Mint", at = 2, c = "7dffb8", t = "b8ffd9" },
	{ n = "Bubblegum", at = 3, c = "ff8ad0", t = "ffc2e8" },
	{ n = "Blueberry", at = 5, c = "4f9dff", t = "a5ccff" },
	{ n = "Gold", at = 7, c = "ffc62e", t = "ffe88a" },
	{ n = "Lava", at = 10, c = "ff5a1f", t = "ffb02e", glow = true },
	{ n = "Galaxy", at = 13, c = "8a4dff", t = "ff7af0", glow = true },
	{ n = "Rainbow", at = 17, c = "ff5b6c", t = "ffd34d", glow = true, spin = true },
}
-- the colour right now: Rainbow keeps turning
function G.ballColour(b, now)
	return if b.spin then Color3.fromHSV(now * 0.8 % 1, 0.7, 1) else Color3.fromHex(b.c)
end

G.QUESTS = {
	play = { n = 3, d = "Play 3 matches", i = "pass" },
	win = { n = 1, d = "Win a match", i = "crown" },
	hits = { n = 8, d = "Land 8 hits", i = "throw" },
	kos = { n = 2, d = "Knock out 2 rivals", i = "giant" },
	blocks = { n = 3, d = "Block 3 throws", i = "block" },
	power = { n = 3, d = "Use your power 3 times", i = "charge" },
	grab = { n = 2, d = "Go for 2 presents", i = "grab" },
}
local KEYS = { "play", "win", "hits", "kos", "blocks", "power", "grab" }
G.PRIZE = 40
-- three different goals a day, not the same for everybody
function G.daily(user, day)
	local r, pool, L = Random.new(user % 1000003 + day * 31), table.clone(KEYS), {}
	for i = 1, 3 do
		L[i] = { k = table.remove(pool, r:NextInteger(1, #pool)), n = 0 }
	end
	return L
end

-- what one match earned. did = { won, hits, kos, blocks, power, grab }. Changes the profile, returns the list to show
function G.earn(me, did, first)
	local L = { { "Played", 20 } }
	if did.won then
		table.insert(L, { "Won", 40 })
	end
	if did.hits > 0 then
		table.insert(L, { "Hits", math.min(40, did.hits * 4) })
	end
	if did.kos > 0 then
		table.insert(L, { "Knockouts", did.kos * 10 })
	end
	if first then
		table.insert(L, { "First today", 30 })
	end
	me.games += 1
	me.wins += if did.won then 1 else 0
	me.streak = if did.won then me.streak + 1 else 0
	me.best = math.max(me.best, me.streak)
	local got = { play = 1, win = if did.won then 1 else 0, hits = did.hits, kos = did.kos, blocks = did.blocks, power = did.power, grab = did.grab }
	for _, q in me.quests do
		local Q = G.QUESTS[q.k]
		local was = q.n
		q.n = math.min(Q.n, q.n + (got[q.k] or 0))
		if q.n >= Q.n and was < Q.n then
			table.insert(L, { "Goal", G.PRIZE, q.k })
		end
	end
	local xp0 = me.xp
	for _, x in L do
		me.xp += x[2]
	end
	return L, xp0
end
return G
