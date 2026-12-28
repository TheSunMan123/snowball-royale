-- the little shows behind the power cards: what each power does, played live with the real rules and animations.
-- Three stand on the snow: 1 = close to us, 2 = the character you're looking at, 3 = across from them.
-- i = picture on the button, m = small mark on it ("ok" and "no" are a tick and a cross), t = the only words, r = rounds of moves for 1, 2 and 3.
-- hp / ammo = how they start, rnd = the dice (0.1 makes a one-in-two chance happen, otherwise it doesn't), pas = belongs to the passive
local L, P = { "load" }, { "power", 3 }
local B, S = { "block" }, { "power" }
local function T(n)
	return { "throw", n }
end
local C = {}
C[0] = { { i = "p0", m = "ok", t = "Dodge and grab a snowball", r = { { T(2), S, T(2) } } } }
C[1] = { { i = "heart", m = "+1", t = "Get a heart back", hp = { 3, 2, 3 }, r = { { L, S, L } } } }
C[2] = {
	{ i = "p2", m = "-1", t = "Run into a rival", r = { { L, P, L } } },
	{ i = "block", m = "no", t = "Forts can't stop him", r = { { L, P, B } } },
}
C[3] = { { i = "load", m = "+3", t = "Steal their snowballs", ammo = { 1, 0, 3 }, r = { { L, P, L } } } }
C[5] = {
	{ i = "giant", m = "-2", t = "Throw a giant snowball", r = { { L, P, L } } },
	{ i = "block", m = "-1", t = "Forts only stop half", r = { { L, P, B } } },
}
C[6] = {
	{ i = "p6", m = "x2", t = "Throw two at once", r = { { L, P, L } } },
	{ i = "block", m = "ok", t = "Forts stop her snowballs", r = { { L, P, B } } },
}
C[7] = {
	{ i = "frozen", m = "-1", t = "Freeze them before they move", r = { { L, P, T(1) } } },
	{ i = "block", m = "ok", t = "A fort saves you, then breaks", r = { { L, P, B } } },
}
C[9] = { { i = "p9", m = "ok", t = "Hide. Someone else gets hit", r = { { T(2), S, L } } } }
C[11] = { { i = "p11", m = "ok", t = "See every move, then pick yours", r = { { L, S, B } } } }
C[13] = {
	{ i = "p13", m = "x2", t = "Bite two rivals", r = { { L, P, L } } },
	{ i = "block", m = "ok", t = "Forts stop the bite", r = { { B, P, B } } },
}
C[25] = {
	{ i = "p25", m = "-1", t = "Jump on a rival", r = { { L, P, T(1) } } },
	{ i = "load", m = "-2", t = "Reloading? It hurts more", r = { { L, P, L } } },
	{ i = "block", m = "ok", t = "Forts stop the jump", r = { { L, P, B } } },
}
C[26] = { { i = "p26", m = "ok", t = "Catch every snowball", r = { { T(2), S, T(2) } } } }
C[23] = {
	{ i = "p23", m = "-1", t = "Shoot a fast snowball", r = { { L, P, L } } },
	{ i = "throw", m = "ok", t = "It smashes through theirs", r = { { L, P, T(2) } } },
	{ i = "bleed", m = "?", t = "Sometimes it hurts again later", rnd = 0.1, r = { { L, P, L }, { L, L, L } } },
	{ i = "block", m = "ok", t = "Forts stop it", r = { { L, P, B } } },
}
C[24] = {
	{ i = "p24", m = "-2", t = "Get mad and hit harder", r = { { L, S, L }, { L, T(3), L } } },
	{ i = "block", m = "ok", t = "Forts still stop him", r = { { L, S, L }, { L, T(3), B } } },
}
C[12] = {
	{ i = "p12", m = "-2", t = "One big sword slash", r = { { L, P, L } } },
	{ i = "block", m = "-1", t = "A fort stops half, then breaks", r = { { L, P, B } } },
	{ i = "stand", m = "-2", t = "Last heart? He hits harder", pas = true, hp = { 3, 2, 3 }, r = { { T(2), L, L }, { L, T(3), L } } },
}
C[19] = {
	{ i = "p19", m = "-1", t = "Ride them down, take their snowballs", ammo = { 1, 1, 3 }, r = { { L, P, L } } },
	{ i = "block", m = "ok", t = "Forts stop the horse", r = { { L, P, B } } },
	{ i = "head", m = "ok", t = "First big hit only takes his head", pas = true, ammo = { 3, 1, 1 }, r = { { { "giant", 2 }, L, L } } },
}
C[4] = {
	{ i = "p4", m = "-2", t = "Fly up and drop coal", r = { { L, P, L } } },
	{ i = "block", m = "-1", t = "Forts only stop half", r = { { L, P, B } } },
	{ i = "miracle", m = "+1", t = "Knocked out? He gets back up once", pas = true, hp = { 3, 1, 3 }, r = { { T(2), L, L } } },
}
C[22] = {
	{ i = "p22", m = "x2", t = "His axe hits now, and next round", r = { { L, P, L }, { L, L, L } } },
	{ i = "block", m = "ok", t = "A fort stops each hit", r = { { L, P, B }, { L, L, B } } },
	{ i = "storm", m = "-2", t = "Block a hit, then throw lightning", pas = true, ammo = { 1, 1, 1 }, r = { { T(2), B, L }, { L, T(1), L } } },
}
C[37] = {
	{ i = "p37", m = "-2", t = "Stab a rival and make them kneel", r = { { L, P, L } } },
	{ i = "knee", m = "ok", t = "Whoever kneels takes his next hit", hp = { 3, 3, 4 }, r = { { L, P, L }, { T(2), L, L } } },
	{ i = "block", m = "ok", t = "A fort saves you, then breaks", r = { { L, P, B } } },
	{ i = "crown", m = "ok", t = "Lose a heart, use it again", pas = true, used = true, r = { { T(2), L, L } } },
}
C[8] = {
	{ i = "p8", m = "-1", t = "Hit everyone and heal", hp = { 3, 2, 3 }, r = { { L, S, L } } },
	{ i = "block", m = "ok", t = "Forts keep you safe", r = { { L, S, B } } },
	{ i = "payback", m = "+1", t = "Hit him and he gets a snowball", pas = true, r = { { T(2), L, L } } },
}
return C
