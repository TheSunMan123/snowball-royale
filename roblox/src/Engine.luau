-- MADE FROM source/src/engine.js by convert/convert.js. Don't edit this file: change the web rules and convert again
--!nolint
-- ---- small helpers that give Luau the JavaScript behaviour the rules rely on
local Math = { random = math.random }
local j_ORD = setmetatable({}, { __mode = "k" })
local function j_T(v) return v ~= nil and v ~= false and v ~= 0 and v ~= "" and v == v end
local function j_K(k) return if type(k) == "number" then k + 1 else k end
local function j_LT(a, b) return a ~= nil and b ~= nil and a < b end
local function j_LE(a, b) return a ~= nil and b ~= nil and a <= b end
local function j_AND(a, f) if j_T(a) then return f() end return a end
local function j_OR(a, f) if j_T(a) then return a end return f() end
local function j_BN(b) return if b == true then 1 elseif b == false then 0 else b end
local function j_NUM(v) return if type(v) == "boolean" then j_BN(v) else tonumber(v) end
local function j_STR(v) return if type(v) == "number" and v % 1 == 0 then string.format("%d", v) else tostring(v) end
local function j_ROUND(x) return math.floor(x + 0.5) end
local function j_OBJ(t, ks) j_ORD[t] = ks return t end
local function j_MERGE(...)
	local o, ks, seen = {}, {}, {}
	for i = 1, select("#", ...) do
		local t = select(i, ...)
		if t then
			local L = j_ORD[t]
			if L then
				for _, k in L do
					if t[k] ~= nil or seen[k] == nil then o[k] = t[k] if not seen[k] then seen[k] = true ks[#ks + 1] = k end end
				end
			end
			for k, v in t do if not seen[k] then seen[k] = true ks[#ks + 1] = k end o[k] = v end
		end
	end
	j_ORD[o] = ks
	return o
end
local function j_CAT(...)
	local o = {}
	for i = 1, select("#", ...) do
		local t = select(i, ...)
		if t.set then t = t.list end
		table.move(t, 1, #t, #o + 1, o)
	end
	return o
end
local function j_COPY(t)
	if type(t) ~= "table" then return t end
	local o = {}
	for k, v in t do o[k] = j_COPY(v) end
	j_ORD[o] = j_ORD[t]
	return o
end
local function j_PUSH(t, v) t[#t + 1] = v return #t end
local function j_ITER(t) return if t.set then t.list else t end
local function j_KEEP(n, ...) local o = {} for i = 1, n do local v = select(i, ...) if j_T(v) then o[#o + 1] = v end end return o end
local j_M = {}
-- a set that remembers the order things were added
local function newSet(L) local s = { set = true, n = 0, h = {}, list = {} } if L then for _, v in j_ITER(L) do j_M.add(s, v) end end return s end
local function newMap(L) local s = { map = true, n = 0, h = {} } if L then for _, e in L do s.h[e[1]] = e[2] s.n += 1 end end return s end
function j_M.add(s, v) if not s.h[v] then s.h[v] = true s.n += 1 s.list[s.n] = v end return s end
function j_M.has(s, v) return v ~= nil and s.h[v] ~= nil end
function j_M.get(s, k) return s.h[k] end
function j_M.set(s, k, v) if s.h[k] == nil then s.n += 1 end s.h[k] = v return s end
function j_M.map(t, f) local o = table.create(#t) for i, v in t do o[i] = f(v, i - 1, t) end return o end
function j_M.filter(t, f) local o = {} for i, v in t do if j_T(f(v, i - 1, t)) then o[#o + 1] = v end end return o end
function j_M.find(t, f) for i, v in t do if j_T(f(v, i - 1, t)) then return v end end return nil end
function j_M.some(t, f) for i, v in t do if j_T(f(v, i - 1, t)) then return true end end return false end
function j_M.every(t, f) for i, v in t do if not j_T(f(v, i - 1, t)) then return false end end return true end
function j_M.forEach(t, f) for i, v in j_ITER(t) do f(v, i - 1, t) end end
function j_M.reduce(t, f, a) local s = 1 if a == nil then a = t[1] s = 2 end for i = s, #t do a = f(a, t[i], i - 1) end return a end
function j_M.includes(t, v) if type(t) == "string" then return string.find(t, v, 1, true) ~= nil end return table.find(t, v) ~= nil end
function j_M.indexOf(t, v) return (table.find(t, v) or 0) - 1 end
function j_M.slice(t, a, b) local n = #t a = a or 0 b = b or n if a < 0 then a = math.max(0, n + a) end if b < 0 then b = n + b end if type(t) == "string" then return string.sub(t, a + 1, b) end local o = {} for i = a + 1, math.min(b, n) do o[#o + 1] = t[i] end return o end
function j_M.splice(t, a, c) local o = {} for _ = 1, c or #t - a do if t[a + 1] == nil then break end o[#o + 1] = table.remove(t, a + 1) end return o end
function j_M.pop(t) return table.remove(t) end
function j_M.push(t, ...) for i = 1, select("#", ...) do t[#t + 1] = (select(i, ...)) end return #t end
function j_M.keys(t)
	local L, o, seen = j_ORD[t], {}, {}
	if L then for _, k in L do if t[k] ~= nil then seen[k] = true o[#o + 1] = if type(k) == "number" then k - 1 else k end end end
	local rest = {}
	for k in t do if not seen[k] then rest[#rest + 1] = if type(k) == "number" then k - 1 else k end end
	table.sort(rest, function(a, b) return tostring(a) < tostring(b) end)
	table.move(rest, 1, #rest, #o + 1, o)
	return o
end
function j_M.values(t) local o = {} for i, k in j_M.keys(t) do o[i] = t[j_K(k)] end return o end
function j_M.from(a, f) local o = {} if a.length then for i = 1, a.length do o[i] = f(nil, i - 1) end else for i, v in j_ITER(a) do o[i] = if f then f(v, i - 1) else v end end return o end
-- the same steps as the browser's sort (a run, then binary insertion), so chance falls the same way
function j_M.sort(t, f)
	local n = #t
	if n < 2 then return t end
	local run = 2
	local down = f(t[2], t[1]) < 0
	while run < n do
		local c = f(t[run + 1], t[run])
		if down and c >= 0 or not down and c < 0 then break end
		run += 1
	end
	if down then for i = 1, math.floor(run / 2) do t[i], t[run + 1 - i] = t[run + 1 - i], t[i] end end
	for i = run + 1, n do
		local p, l, r = t[i], 1, i
		while l < r do
			local mid = l + math.floor((r - l) / 2)
			if f(p, t[mid]) < 0 then r = mid else l = mid + 1 end
		end
		table.move(t, l, i - 1, l + 1)
		t[l] = p
	end
	return t
end
-- ---- the rules

local RULES, ITEMS, POWERS, USES, uses, PASSIVE, duel, DUEL, RAIDK, FREE, ORDER, BOTC, TEAMS, DIFF, newPlayer, PARTY, BHP, DHP, RAID, newMatch, isFoe, canDig, bossOf, openB, plan, planD, DCLUE, CLUE, startRound, price, AXE_REST, RAGE_N, GUN_CUT, ROAR, raging, powerOk, legal, openGift, resolve, COAL, EDGE, hasHead, fierce, usesEyes, peekMove, RQ, crew, scout, raidMove, AXE_W, botMove, FOES, LIVES3, WORLDS, roadWaves, stageOf, addFoe, newStory, BOONS, boonOk, nextWave, EVN, AT, planS, foeMoves, foeAfter, storyMove
function newMatch(ps, teams, boss, dif, raid) if dif == nil then dif = 1 end; if raid == nil then raid = "krampus" end
local m
if (not j_T(RAID[j_K(raid)])) then
raid = "krampus";
end
m = j_OBJ({ raid = (if j_T(boss) then raid else ""), teams = (not (not (j_T(teams) or j_T(boss)))), boss = (not (not j_T(boss))), dif = dif, tie = false, round = 0, gift = false, giftWait = 1, storm = false, over = false, winners = {  }, intent = nil, run = 0, angry = false, players = j_M.map(ps, function(p)  return newPlayer(p.id, p.name, p.char, p.bot, (if j_T(boss) then 0 else p.team)) end) }, { "raid", "teams", "boss", "dif", "tie", "round", "gift", "giftWait", "storm", "over", "winners", "intent", "run", "angry", "players" })
if j_T(boss) then
local hp = RAID[j_K(raid)].hp[j_K(dif)]
j_PUSH(m.players, j_MERGE(newPlayer("boss", RAID[j_K(raid)].n, (if (raid == "dragon") then 10 else 8), true, 1), j_OBJ({ boss = true, hp = hp, max = hp, pow = 0, ammo = 0 }, { "boss", "hp", "max", "pow", "ammo" })));
end
if j_T(duel(m)) then
j_M.forEach(m.players, function(p)  p.pow = math.min(1, p.pow) return p.pow end);
end
return m end
function plan(m, ev, rnd)  local b, up, n, D, lk, big, w, r, k, pick, more
b = bossOf(m)
up = j_M.filter(m.players, function(p)  return (if j_T(p.alive) then (not j_T(p.boss)) else p.alive) end)
n = #up
if ((not j_T(m.angry)) and j_LE(b.hp, (b.max / 2))) then
m.angry = true;
j_PUSH(ev, j_OBJ({ e = "angry" }, { "e" }));
end
if (m.round == RULES.rage) then
j_PUSH(ev, j_OBJ({ e = "rage" }, { "e" }));
end
if (m.raid == "dragon") then
return planD(m, ev, rnd, b, up)
end
if j_T(b.frozen) then
b.frozen = false;
m.run = 0;
m.intent = j_OBJ({ k = "stun", to = {  } }, { "k", "to" });
return
end
D = m.dif
lk = (if j_T(m.intent) then m.intent.k else m.intent)
big = j_LT(1, n)
w = (if ((m.round == 1) or j_LE(((if j_LT(n, 3) then { 3, 4, 5 } else { 3, 4, 7 }))[j_K(D)], m.run)) then j_OBJ({ rest = 1 }, { "rest" }) else j_OBJ({ swipe = 3.4, boulder = (if (lk == "boulder") then 0.6 else ({ 1, 1.8, 2.2 })[j_K(D)]), slam = (if (lk == "slam") then ({ 0.6, 1, 1.6 })[j_K(D)] else ({ 2.6, 2.8, 3 })[j_K(D)]), frost = (if (lk == "frost") then 0 else (if j_T(big) then ({ 1, 1.5, 1.8 })[j_K(D)] else 0.4)), guard = (if (j_T(D) and (lk ~= "guard")) then ({ 0, 1.5, 2.2 })[j_K(D)] else 0), feast = (if ((j_T(D) and j_LT(b.hp, (b.max * 0.8))) and (lk ~= "feast")) then ({ 0, 1.1, 1.5 })[j_K(D)] else 0), rest = (if j_T(m.run) then (({ 1.7, 1.2, 0.8 })[j_K(D)] * (if (j_LT(1, D) and j_LT(2, n)) then 0.45 else 1)) else 0) }, { "swipe", "boulder", "slam", "frost", "guard", "feast", "rest" }))
r = (rnd() * j_M.reduce(j_M.values(w), function(a, c)  return (a + c) end))
k = nil
for _, k_ in j_M.keys(w) do
k = k_
r -= w[j_K(k)];
if j_LT(r, 0) then
break
end
end
pick = function(c)  local L = j_CAT(up)
local o = {  }
while (j_LT(#o, c) and j_T(#L)) do
j_PUSH(o, j_M.splice(L, math.floor((rnd() * #L)), 1)[1].id);
end
return o end
more = (if (j_T(m.angry) and j_LT(2, n)) then 1 else 0)
m.run = (if (k == "rest") then 0 else (m.run + 1));
m.intent = j_OBJ({ k = k, to = (if (k == "swipe") then pick(((math.ceil((n / ({ 3, 2.1, 1.4 })[j_K(D)])) + more) + (if (j_T(D) and j_LT(5, n)) then 1 else 0))) else (if (k == "boulder") then pick(math.max(1, j_ROUND((n / ({ 8, 4, 2.2 })[j_K(D)])))) else (if (k == "frost") then pick(math.max(1, j_ROUND((n / ({ 5, 3.5, 2.3 })[j_K(D)])))) else (if (k == "slam") then j_M.map(up, function(p)  return p.id end) else {  })))) }, { "k", "to" });
if (k == "feast") then
m.intent.need = math.max(1, j_ROUND((n * ({ 0.5, 0.6, 0.75 })[j_K(D)])));
m.intent.heal = math.max(2, j_ROUND((b.max * ({ 0.06, 0.08, 0.1 })[j_K(D)])));
end
if (((j_LT(D, 2) and ((((k == "slam") or (k == "rest")) or (k == "guard")) or (k == "feast"))) and j_LT(1, m.round)) and (not j_T(m[(j_STR("s_") .. j_STR(k))]))) then
m[(j_STR("s_") .. j_STR(k))] = 1;
j_PUSH(ev, j_OBJ({ e = "tip", k = k }, { "e", "k" }));
end end
function planD(m, ev, rnd, b, up)  local n, D, lk, k, pick
n = #up
D = m.dif
lk = (if j_T(m.intent) then m.intent.k else m.intent)
k = m.next
m.next = nil;
m.shell = 0;
m.down = false;
if j_T(b.frozen) then
b.frozen = false;
m.run = 0;
m.intent = j_OBJ({ k = "stun", to = {  } }, { "k", "to" });
return
end
if (not j_T(k)) then
local w, r
w = (if ((m.round == 1) or j_LE(({ 3, 4, 5 })[j_K(D)], m.run)) then j_OBJ({ rest = 1 }, { "rest" }) else j_OBJ({ icicle = (if (lk == "icicle") then 0.4 else 2.6), beam = (if (lk == "beam") then 0.4 else ({ 1.6, 2.2, 2.6 })[j_K(D)]), tail = (if (lk == "tail") then 0.3 else 2), fly = (if (j_LT(m.round, 3) or (lk == "dive")) then 0 else ((if j_T(m.angry) then 2.4 else 1.4) * (if j_LT(n, 3) then 0.6 else 1))), armor = (if (j_LT(b.hp, (b.max * 0.8)) and (lk ~= "armor")) then ({ 0.7, 1.2, 1.5 })[j_K(D)] else 0), rest = (if j_T(m.run) then ({ 1.7, 1.2, 0.8 })[j_K(D)] else 0) }, { "icicle", "beam", "tail", "fly", "armor", "rest" }))
r = (rnd() * j_M.reduce(j_M.values(w), function(a, c)  return (a + c) end))
for _, k_ in j_M.keys(w) do
k = k_
r -= w[j_K(k)];
if j_LT(r, 0) then
break
end
end
end
pick = function(c)  local L = j_CAT(up)
local o = {  }
while (j_LT(#o, c) and j_T(#L)) do
j_PUSH(o, j_M.splice(L, math.floor((rnd() * #L)), 1)[1].id);
end
return o end
m.run = (if ((k == "rest") or (k == "crash")) then 0 else (m.run + 1));
m.intent = j_OBJ({ k = k, to = (if (k == "icicle") then pick((math.ceil((n / ({ 2.6, 1.9, 1.5 })[j_K(D)])) + (if (j_T(m.angry) and j_LT(2, n)) then 1 else 0))) else (if (k == "dive") then pick(math.max(1, j_ROUND((n / ({ 5, 3.4, 2.8 })[j_K(D)])))) else {  })) }, { "k", "to" });
if (k == "beam") then
m.intent.need = math.ceil((n * ({ 0.4, 0.5, 0.6 })[j_K(D)]));
end
if (k == "armor") then
m.intent.need = math.max(1, j_ROUND((n * ({ 0.4, 0.55, 0.7 })[j_K(D)])));
end
if ((j_LT(D, 2) and j_M.includes({ "icicle", "beam", "tail", "fly", "armor" }, k)) and (not j_T(m[(j_STR("s_") .. j_STR(k))]))) then
m[(j_STR("s_") .. j_STR(k))] = 1;
j_PUSH(ev, j_OBJ({ e = "tip", k = k }, { "e", "k" }));
end end
function startRound(m, rnd) if rnd == nil then rnd = Math.random end
local ev
m.round += 1;
ev = {  }
for _, p in j_ITER(m.players) do

if (j_T(p.rest) and j_LE(p.rest, m.round)) then
p.rest = 0;
p.pow = 1;
end
end
if (((m.round == RULES.storm) and (not j_T(m.boss))) and (not j_T(m.story))) then
m.storm = true;
j_PUSH(ev, j_OBJ({ e = "storm" }, { "e" }));
end
if j_T(m.storm) then
j_M.forEach(m.players, function(p)  if j_T(p.alive) then
p.ammo = math.min(RULES.maxAmmo, (p.ammo + 1));
end end);
end
if j_T(m.boss) then
plan(m, ev, rnd);
end
if j_T(m.story) then
planS(m, ev, rnd);
end
if ((((not j_T(m.gift)) and j_LT(1, m.round)) and j_LE((function() m.giftWait -= 1 return m.giftWait end)(), 0)) and j_LT(rnd(), 0.7)) then
m.gift = true;
j_PUSH(ev, j_OBJ({ e = "gift" }, { "e" }));
end
return ev end
function legal(m, p, a)  local foe
if (((((not j_T(p)) or (not j_T(p.alive))) or j_T(p.frozen)) or j_T(p.boss)) or (not j_T(a))) then
return false
end
foe = j_M.find(m.players, function(q)  return (q.id == a.to) end)
if ((j_T(p.knee) and (a.to == p.knee)) and j_M.includes({ "throw", "giant", "power" }, a.t)) then
return false
end
if a.t == "throw" then
return (if j_T(((j_LE(1, p.ammo) and (not (not j_T(foe)))) and foe.alive)) then isFoe(m, p, foe) else ((j_LE(1, p.ammo) and (not (not j_T(foe)))) and foe.alive))
elseif a.t == "giant" then
return (if j_T(((j_LE(RULES.giant, p.ammo) and (not (not j_T(foe)))) and foe.alive)) then isFoe(m, p, foe) else ((j_LE(RULES.giant, p.ammo) and (not (not j_T(foe)))) and foe.alive))
elseif a.t == "power" then
return j_AND(j_AND(powerOk(m, p), function() return j_LE(price(m, p), p.ammo) end), function() return ((not j_T(POWERS[j_K(p.char)].aim)) or (if j_T(((not (not j_T(foe))) and foe.alive)) then isFoe(m, p, foe) else ((not (not j_T(foe))) and foe.alive))) end)
elseif a.t == "pass" then
return (if j_T((if j_T((if j_T((if j_T((if j_T((if j_T(m.teams) then (not (not j_T(foe))) else m.teams)) then foe.alive else (if j_T(m.teams) then (not (not j_T(foe))) else m.teams))) then (foe ~= p) else (if j_T((if j_T(m.teams) then (not (not j_T(foe))) else m.teams)) then foe.alive else (if j_T(m.teams) then (not (not j_T(foe))) else m.teams)))) then (foe.team == p.team) else (if j_T((if j_T((if j_T(m.teams) then (not (not j_T(foe))) else m.teams)) then foe.alive else (if j_T(m.teams) then (not (not j_T(foe))) else m.teams))) then (foe ~= p) else (if j_T((if j_T(m.teams) then (not (not j_T(foe))) else m.teams)) then foe.alive else (if j_T(m.teams) then (not (not j_T(foe))) else m.teams))))) then j_LE(1, p.ammo) else (if j_T((if j_T((if j_T((if j_T(m.teams) then (not (not j_T(foe))) else m.teams)) then foe.alive else (if j_T(m.teams) then (not (not j_T(foe))) else m.teams))) then (foe ~= p) else (if j_T((if j_T(m.teams) then (not (not j_T(foe))) else m.teams)) then foe.alive else (if j_T(m.teams) then (not (not j_T(foe))) else m.teams)))) then (foe.team == p.team) else (if j_T((if j_T((if j_T(m.teams) then (not (not j_T(foe))) else m.teams)) then foe.alive else (if j_T(m.teams) then (not (not j_T(foe))) else m.teams))) then (foe ~= p) else (if j_T((if j_T(m.teams) then (not (not j_T(foe))) else m.teams)) then foe.alive else (if j_T(m.teams) then (not (not j_T(foe))) else m.teams)))))) then j_LT(foe.ammo, RULES.maxAmmo) else (if j_T((if j_T((if j_T((if j_T((if j_T(m.teams) then (not (not j_T(foe))) else m.teams)) then foe.alive else (if j_T(m.teams) then (not (not j_T(foe))) else m.teams))) then (foe ~= p) else (if j_T((if j_T(m.teams) then (not (not j_T(foe))) else m.teams)) then foe.alive else (if j_T(m.teams) then (not (not j_T(foe))) else m.teams)))) then (foe.team == p.team) else (if j_T((if j_T((if j_T(m.teams) then (not (not j_T(foe))) else m.teams)) then foe.alive else (if j_T(m.teams) then (not (not j_T(foe))) else m.teams))) then (foe ~= p) else (if j_T((if j_T(m.teams) then (not (not j_T(foe))) else m.teams)) then foe.alive else (if j_T(m.teams) then (not (not j_T(foe))) else m.teams))))) then j_LE(1, p.ammo) else (if j_T((if j_T((if j_T((if j_T(m.teams) then (not (not j_T(foe))) else m.teams)) then foe.alive else (if j_T(m.teams) then (not (not j_T(foe))) else m.teams))) then (foe ~= p) else (if j_T((if j_T(m.teams) then (not (not j_T(foe))) else m.teams)) then foe.alive else (if j_T(m.teams) then (not (not j_T(foe))) else m.teams)))) then (foe.team == p.team) else (if j_T((if j_T((if j_T(m.teams) then (not (not j_T(foe))) else m.teams)) then foe.alive else (if j_T(m.teams) then (not (not j_T(foe))) else m.teams))) then (foe ~= p) else (if j_T((if j_T(m.teams) then (not (not j_T(foe))) else m.teams)) then foe.alive else (if j_T(m.teams) then (not (not j_T(foe))) else m.teams))))))
elseif a.t == "dig" then
return ((not (not j_T(foe))) and canDig(m, p, foe))
elseif a.t == "block" then
return (((not j_T(m.storm)) and j_LT(0, p.fort)) and (if j_T((if j_T(m.boss) then m.boss else m.story)) then (if j_T(m.boss) then m.boss else m.story) else (not j_T(raging(m, p)))))
elseif a.t == "mirror" then
return ((not j_T(m.storm)) and (p.item == "mirror"))
elseif a.t == "blizzard" then
return (p.item == "blizzard")
elseif a.t == "grab" then
return m.gift
elseif a.t == "bandage" then
return (not (not j_T(p.bleed)))
elseif a.t == "load" then
return j_LT(p.ammo, RULES.maxAmmo)
end
return false end
function openGift(p, rnd)  local r = (rnd() * 100)
local k
for _, k_ in j_M.keys(ITEMS) do
k = k_
r -= ITEMS[j_K(k)].w;
if j_LT(r, 0) then
break
end
end
if ((k == "cocoa") and j_LE(RULES.lives, p.hp)) then
k = "pile";
end
if (k == "cocoa") then
p.hp += 1;
else
if (k == "pile") then
p.ammo = math.min(RULES.maxAmmo, (p.ammo + 3));
else
p.item = k;
end
end
return k end
function resolve(m, acts, rnd) if rnd == nil then rnd = Math.random end
local P, by, live, A, ev, dmg, from, shots, boss, dbl, seen, given, rivals, hitBack, shd, air, struck, spare, hurt, st, gone, lists, ward, guarded, axes, shot, bag, kneel, full, chill, cuts, guard, was, zap, heal, grab, down, one, late, left
P = m.players
by = function(id)  return j_M.find(P, function(p)  return (p.id == id) end) end
live = j_M.filter(P, function(p)  return p.alive end)
A = {}
ev = {  }
dmg = {}
from = {}
shots = {  }
boss = bossOf(m)
dbl = (if j_T(openB(m)) then 2 else 1)
acts = scout(m, acts, rnd);
seen = {  }
given = acts
for _, p in j_ITER(live) do

if j_T(usesEyes(m, p, acts[j_K(p.id)])) then
local a = (if j_T(acts[j_K(p.id)].eyes) then acts[j_K(p.id)] else peekMove(m, p.id, given, rnd))
acts = j_MERGE(acts, j_OBJ({ [j_K(p.id)] = (if (a.t == "power") then j_OBJ({ t = "load" }, { "t" }) else j_OBJ({ t = a.t, to = a.to }, { "t", "to" })) }, { j_K(p.id) }));
p.pow -= 1;
j_PUSH(seen, p.id);
j_PUSH(ev, j_MERGE(j_OBJ({ e = "power", by = p.id, c = p.char, k = "eyes" }, { "e", "by", "c", "k" }), (if (j_T(given[j_K(p.id)].eyes) or j_T(given[j_K(p.id)].pre)) then j_OBJ({ pre = 1 }, { "pre" }) else {})));
end
end
for _, p in j_ITER(live) do

A[j_K(p.id)] = (if j_T(p.boss) then j_OBJ({ t = "boss", k = m.intent.k }, { "t", "k" }) else (if j_T(p.foe) then (if j_T(p.frozen) then j_OBJ({ t = "frozen" }, { "t" }) else j_MERGE(p.act)) else (if j_T(p.frozen) then j_OBJ({ t = "frozen" }, { "t" }) else (if j_T(legal(m, p, acts[j_K(p.id)])) then j_OBJ({ t = acts[j_K(p.id)].t, to = acts[j_K(p.id)].to }, { "t", "to" }) else (if j_LT(p.ammo, RULES.maxAmmo) then j_OBJ({ t = "load" }, { "t" }) else j_OBJ({ t = "idle" }, { "t" }))))));
p.frozen = false;
dmg[j_K(p.id)] = 0;
from[j_K(p.id)] = {  };
end
rivals = function(a, b)  return (((((not (not j_T(a))) and (not (not j_T(b)))) and (not j_T(a.boss))) and (not j_T(b.boss))) and (((a.char == 23) and (b.char == 24)) or ((a.char == 24) and (b.char == 23)))) end
hitBack = 0
shd = 0
air = (if j_T(boss) then (m.intent.k == "fly") else boss)
struck = newSet()
spare = function(v, n, b)  local q, z, e
q = (if j_T((if j_T((if j_T((j_LT(0, n) and v.subj)) then (not j_T(v.boss)) else (j_LT(0, n) and v.subj))) then ((not j_T(b)) or (b.id ~= v.subj)) else (if j_T((j_LT(0, n) and v.subj)) then (not j_T(v.boss)) else (j_LT(0, n) and v.subj)))) then j_M.find(live, function(q)  return (q.id == v.subj) end) else (if j_T((if j_T((j_LT(0, n) and v.subj)) then (not j_T(v.boss)) else (j_LT(0, n) and v.subj))) then ((not j_T(b)) or (b.id ~= v.subj)) else (if j_T((j_LT(0, n) and v.subj)) then (not j_T(v.boss)) else (j_LT(0, n) and v.subj))))
if (not j_T(q)) then
return false
end
v.subj = "";
z = st(q)
e = j_OBJ({ e = "shield", id = v.id, to = q.id, by = (if j_T(b) then b.id else ""), r = (if (z == "dodge") then "dodge" else (if ((z == "block") or (z == "mirror")) then "block" else "hit")), n = 0 }, { "e", "id", "to", "by", "r", "n" })
j_PUSH(ev, e);
if (e.r == "hit") then
e.n = hurt(q, n, b);
end
shd = 1;
return true end
hurt = function(v, n, b)  shd = 0;
if j_T(spare(v, n, b)) then
return 0
end
if (j_LT(0, v.pk) and j_LT(0, n)) then
v.pk = math.max(0, (v.pk - math.ceil(n)));
j_M.add(struck, v.id);
j_PUSH(ev, j_OBJ({ e = "crack", id = v.id, left = v.pk }, { "e", "id", "left" }));
if (not j_T(v.pk)) then
v.bare = 3;
end
return 0
end
if ((((((j_T(b) and (b.fd == 1)) and (n == 1)) and j_T(rivals(v, b))) and j_T(A[j_K(v.id)])) and (A[j_K(v.id)].t ~= "block")) and ((b.char == 24) or (j_T(A[j_K(b.id)]) and (A[j_K(b.id)].t == "power")))) then
b.fd = 2;
n = 2;
hitBack = 1;
end
if j_T(v.wall) then
v.wall = 0;
if (not j_T((function() n -= 1 return n end)())) then
return 0
end
end
if (((j_LT(1, n) and (not j_T(v.foe))) and j_T(hasHead(v))) and (not j_T(duel(m)))) then
v.headless = true;
j_PUSH(ev, j_OBJ({ e = "head", id = v.id }, { "e", "id" }));
return 0
end
if j_T(v.boss) then
if (m.intent.k == "armor") then
m.shell += n;
if (j_T(b) and (b ~= v)) then
b.hits += n;
end
return n
end
if j_T(air) then
m.down = true;
end
n *= dbl;
end
if ((j_T(v.foe) and (A[j_K(v.id)].t == "rest")) and (not j_T(A[j_K(v.id)].calm))) then
n *= 2;
end
dmg[j_K(v.id)] += n;
if (j_T(b) and (b ~= v)) then
j_PUSH(from[j_K(v.id)], { b, n });
end
return n end
st = function(q)  local a = A[j_K(q.id)]
return (if (((((a.t == "power") and (((((q.char == 0) or (q.char == 9)) or (q.char == 4)) or (j_T(m.story) and (q.char == 11))) or ((q.char == 26) and (j_T(m.boss) or j_T(m.story))))) or (a.t == "fade")) or (a.t == "circle")) or (a.t == "stone")) then "dodge" else (if (a.t == "shield") then "block" else (if (a.t == "mock") then "mirror" else a.t))) end
gone = newSet()
lists = j_M.filter(live, function(p)  return ((A[j_K(p.id)].t == "power") and (POWERS[j_K(p.char)].k == "wrath")) end)
for _, p in j_ITER(lists) do

local e
p.pow -= 1;
e = j_OBJ({ e = "power", by = p.id, c = p.char, k = "wrath", out = {  } }, { "e", "by", "c", "k", "out" })
j_PUSH(ev, e);
for _, x in j_ITER(live) do

if j_T(isFoe(m, p, x)) then
local s = st(x)
if ((x.char == 4) and (not j_T(duel(m)))) then
j_PUSH(e.out, { x.id, "nice", 0 });
else
if (s == "dodge") then
j_PUSH(e.out, { x.id, "dodge", 0 });
else
if ((s == "block") or (s == "mirror")) then
x.blocks += 1;
j_PUSH(e.out, { x.id, "block", 0 });
else
j_PUSH(e.out, { x.id, "hit", hurt(x, (if j_T(x.boss) then 2 else 1), p) });
end
end
end
end
end
e.heal = (if (((not j_T(duel(m))) and j_LT(p.hp, RULES.lives)) and j_M.some(e.out, function(o)  return (o[2] == "hit") end)) then 1 else 0);
p.hp += e.heal;
end
if j_T(#lists) then
local up, done
for _, p in j_ITER(live) do

if j_LE(p.hp, dmg[j_K(p.id)]) then
j_M.add(gone, p.id);
end
end
up = j_M.filter(live, function(p)  return (not j_M.has(gone, p.id)) end)
done = (if j_T(boss) then (j_M.has(gone, "boss") or (#up < 2)) else (if j_T(m.teams) then (newSet(j_M.map(up, function(p)  return p.team end)).n < 2) else (#up < 2)))
if j_T(gone.n) then
j_M.pop(j_M.filter(ev, function(e)  return (e.k == "wrath") end)).ko = j_CAT(gone);
end
for _, p in j_ITER(live) do

local a = A[j_K(p.id)]
if (j_M.includes(lists, p) or j_T(p.boss)) then
continue
end
if j_M.has(gone, p.id) then
A[j_K(p.id)] = j_OBJ({ t = "gone", was = a }, { "t", "was" });
else
if (j_T(done) or (j_T(a.to) and j_M.has(gone, a.to))) then
A[j_K(p.id)] = j_OBJ({ t = "hold", was = a }, { "t", "was" });
end
end
end
end
for _, i in j_ITER(seen) do

A[j_K(i)].eyes = 1;
end
for _, p in j_ITER(live) do

if ((A[j_K(p.id)].t == "power") and (POWERS[j_K(p.char)].k == "hammer")) then
local q, a
q = by(A[j_K(p.id)].to)
a = (if j_T(q) then A[j_K(q.id)] else q)
if ((((((j_T(a) and (not j_T(q.boss))) and (not j_T(q.foe))) and (not (j_T(q.subj) and j_M.some(live, function(x)  return (x.id == q.subj) end)))) and (not j_M.includes({ "dodge", "block", "mirror" }, st(q)))) and j_M.includes({ "throw", "giant", "load", "power", "grab", "pass", "dig", "blizzard" }, a.t)) and (not ((a.t == "power") and j_M.includes({ "hammer", "wrath" }, POWERS[j_K(q.char)].k)))) then
A[j_K(q.id)] = j_OBJ({ t = "iced", was = a }, { "t", "was" });
end
end
end
for _, p in j_ITER(live) do

local t = A[j_K(p.id)].t
if j_T(p.foe) then
if ((t == "throw") or (t == "giant")) then
j_PUSH(shots, { p, by(A[j_K(p.id)].to), (t == "giant") });
end
if ((t == "throw") and j_T(A[j_K(p.id)].two)) then
j_PUSH(shots, { p, by(A[j_K(p.id)].to), false });
end
continue
end
if (t == "block") then
p.fort -= 1;
else
p.fort = math.min(RULES.fort, (p.fort + 1));
end
if (t == "load") then
p.ammo += 1;
end
if ((t == "throw") or (t == "pass")) then
p.ammo -= 1;
end
if (t == "giant") then
p.ammo -= RULES.giant;
end
if ((t == "mirror") or (t == "blizzard")) then
p.item = nil;
end
if ((t == "throw") or (t == "giant")) then
j_PUSH(shots, { p, by(A[j_K(p.id)].to), (t == "giant") });
end
end
ward = function(q)  local z = st(q)
return (if (z == "dodge") then "dodge" else (if ((z == "mirror") or (j_T(q.boss) and (m.intent.k == "guard"))) then "mirror" else (if (z == "block") then "fort" else "hit"))) end
guarded = function(q, r)  if ((r == "fort") or ((r == "mirror") and (not j_T(q.boss)))) then
q.blocks += 1;
j_M.add(guard, q.id);
end end
axes = {  }
shot = {  }
bag = {  }
kneel = {  }
full = function(q, n)  q.ammo = math.min(RULES.maxAmmo, (q.ammo + n)); end
chill = {  }
cuts = {  }
guard = newSet()
was = newMap(j_M.map(live, function(p)  return { p.id, p.blocks } end))
for _, p in j_ITER(live) do

local a, w, q, e
a = A[j_K(p.id)]
if ((a.t ~= "power") or j_M.includes(lists, p)) then
continue
end
p.pow -= 1;
p.ammo -= price(m, p);
w = POWERS[j_K(p.char)].k
q = (if j_T(a.to) then by(a.to) else a.to)
e = j_MERGE(j_OBJ({ e = "power", by = p.id, c = p.char, k = w, to = (if j_T(POWERS[j_K(p.char)].aim) then a.to else nil) }, { "e", "by", "c", "k", "to" }), (if j_T(price(m, p)) then j_OBJ({ cost = price(m, p) }, { "cost" }) else {}))
j_PUSH(ev, e);
if (w == "slide") then
p.ammo = math.min(RULES.maxAmmo, (p.ammo + 1));
end
if (w == "eyes") then
p.ammo = math.min(RULES.maxAmmo, (p.ammo + 2));
end
if (w == "patch") then
p.hp = math.min(RULES.lives, (p.hp + 1));
end
if (w == "steal") then
local deep = (if j_T(q.boss) then q.boss else q.foe)
local n = math.min(3, (if j_T(deep) then 3 else q.ammo), (RULES.maxAmmo - p.ammo))
if (not j_T(deep)) then
q.ammo -= n;
end
p.ammo += n;
e.n = n;
end
if (w == "sleigh") then
local z
z = st(q)
e.r = (if (z == "dodge") then "dodge" else (if ((z == "mirror") or (j_T(q.boss) and (m.intent.k == "guard"))) then "mirror" else (if (z == "block") then "fort" else "hit")));
if ((e.r == "mirror") and (not j_T(q.boss))) then
q.blocks += 1;
end
if (e.r == "fort") then
j_M.add(guard, q.id);
if j_LT(1, COAL(m, q)) then
e.n = hurt(q, 1, p);
else
q.blocks += 1;
end
end
if (e.r == "hit") then
e.n = hurt(q, COAL(m, q), p);
end
if j_T(m.boss) then
e.gave = j_M.map(j_M.slice(j_M.sort(j_M.filter(live, function(x)  return (((not j_T(x.boss)) and (x ~= p)) and j_LT(x.ammo, RULES.maxAmmo)) end), function(a, b)  return (a.ammo - b.ammo) end), 0, 1), function(x)  x.ammo += 1;
return x.id end);
end
end
if (w == "frenzy") then
local o, two
o = j_M.filter(live, function(x)  return j_AND(j_AND(isFoe(m, p, x), function() return (x ~= q) end), function() return (not j_M.has(gone, x.id)) end) end)
two = (if j_T(#o) then o[j_K(math.floor((rnd() * #o)))] else nil)
e.out = {  };
for _, x in j_ITER((if j_T(two) then { q, two } else (if j_T(q.boss) then { q, q } else { q }))) do

local z = st(x)
if (z == "dodge") then
j_PUSH(e.out, { x.id, "dodge", 0 });
else
if ((z == "mirror") or (j_T(x.boss) and (m.intent.k == "guard"))) then
if (not j_T(x.boss)) then
x.blocks += 1;
end
j_PUSH(e.out, { x.id, "mirror", 0 });
else
if (z == "block") then
x.blocks += 1;
j_M.add(guard, x.id);
j_PUSH(e.out, { x.id, "block", 0 });
else
j_PUSH(e.out, { x.id, "hit", hurt(x, 1, p) });
end
end
end
end
end
if (w == "ride") then
local z = st(q)
e.r = (if (z == "dodge") then "dodge" else (if ((z == "mirror") or (j_T(q.boss) and (m.intent.k == "guard"))) then "mirror" else (if (z == "block") then "fort" else "hit")));
if (((e.r == "mirror") and (not j_T(q.boss))) or (e.r == "fort")) then
q.blocks += 1;
j_M.add(guard, q.id);
end
if (e.r == "hit") then
local deep = (if j_T(q.boss) then q.boss else q.foe)
local had = (if j_T(deep) then 2 else q.ammo)
e.n = hurt(q, 1, p);
e.took = (if j_T(shd) then 0 else had);
if (not j_T(shd)) then
if (not j_T(deep)) then
q.ammo = 0;
end
p.ammo = math.min(RULES.maxAmmo, (p.ammo + had));
end
end
end
if (w == "thunder") then
e.r = ward(q);
if (e.r == "hit") then
e.n = hurt(q, 1, p);
else
guarded(q, e.r);
end
j_PUSH(axes, { q, p.id });
end
if (w == "blast") then
p.cool = (m.round + 1);
local b = A[j_K(q.id)]
local mad2 = ((q.char == 24) and raging(m, q))
e.r = (if (((q.char == 26) and (b.t == "power")) and (not j_T(m.story))) then "catch" else ward(q));
if ((((not j_T(mad2)) and (not j_T(q.boss))) and ((b.t == "throw") or (b.t == "giant"))) and (b.to == p.id)) then
e.pierce = (if (b.t == "giant") then 2 else 1);
j_PUSH(shot, { q, p });
end
if (e.r == "hit") then
hitBack = 0;
e.n = hurt(q, 1, p);
if j_T(hitBack) then
e.gd = 1;
end
if (not j_T(shd)) then
j_PUSH(bag, { p, q });
end
if ((((not j_T(shd)) and (not j_T(duel(m)))) and (not j_T(q.boss))) and j_LT(rnd(), GUN_CUT)) then
e.bleed = 1;
j_PUSH(cuts, { q, p.id });
end
else
if (e.r == "catch") then
full(q, 1);
else
guarded(q, e.r);
end
end
end
if (w == "rage") then
local h = p.ammo
full(p, ROAR(m));
e.n = (p.ammo - h);
p.rgS = m.round;
end
if (w == "pounce") then
local b = A[j_K(q.id)].t
e.r = ward(q);
if (e.r == "hit") then
e.soft = (if ((not j_T(q.boss)) and j_M.includes({ "load", "grab", "dig", "idle" }, b)) then 1 else 0);
e.n = hurt(q, (1 + e.soft), p);
else
guarded(q, e.r);
end
end
if (w == "antler") then
local h = p.ammo
full(p, (if (j_T(m.boss) or j_T(m.story)) then 2 else 1));
e.n = (p.ammo - h);
end
if (w == "boulder") then
j_PUSH(shots, { p, q, true });
end
if (w == "double") then
local o
o = j_M.filter(live, function(x)  return j_AND(j_AND(isFoe(m, p, x), function() return (x ~= q) end), function() return (not j_M.has(gone, x.id)) end) end)
j_M.push(shots, { p, q, false }, { p, (if j_T(#o) then o[j_K(math.floor((rnd() * #o)))] else q), false });
end
if (w == "impale") then
e.r = ward(q);
if (e.r == "hit") then
e.n = hurt(q, (if j_T(duel(m)) then 1 else 2), p);
if (not j_T(q.boss)) then
j_PUSH(kneel, { q, p.id });
end
if (((not j_T(q.boss)) and (not j_T(q.foe))) and (not j_T(duel(m)))) then
p.subj = q.id;
end
if (((not j_T(q.boss)) and (not j_T(q.foe))) and j_LT(dmg[j_K(q.id)], q.hp)) then
e.knee = 1;
end
else
if (e.r == "fort") then
q.fort = 0;
end
guarded(q, e.r);
end
end
if (w == "rush") then
e.ok = ((st(q) ~= "dodge") and (not (j_T(q.boss) and (m.intent.k == "guard"))));
if j_T(e.ok) then
e.n = hurt(q, 1, p);
end
end
if (w == "edge") then
local z = st(q)
e.r = (if (z == "dodge") then "dodge" else (if ((z == "mirror") or (j_T(q.boss) and (m.intent.k == "guard"))) then "mirror" else (if (z == "block") then "fort" else "hit")));
if ((e.r == "mirror") and (not j_T(q.boss))) then
q.blocks += 1;
end
if (e.r == "fort") then
q.fort = 0;
j_M.add(guard, q.id);
e.n = (if j_LT(1, EDGE(m)) then hurt(q, 1, p) else 0);
end
if (e.r == "hit") then
local last = (p.hp == 1)
e.n = hurt(q, (EDGE(m) + (if (j_T(last) and j_T(q.boss)) then (1 / dbl) else 0)), p);
if ((j_T(last) and (not j_T(q.boss))) and (not j_T(shd))) then
e.bleed = 1;
j_PUSH(cuts, { q, p.id });
end
end
end
if (w == "hammer") then
local z = st(q)
e.r = (if (z == "dodge") then "dodge" else (if (z == "block") then "fort" else (if (z == "mirror") then "mirror" else "hit")));
if (e.r == "fort") then
q.fort = 0;
q.blocks += 1;
end
if (e.r == "mirror") then
q.blocks += 1;
end
if (e.r == "hit") then
e.n = hurt(q, 1, p);
if j_T(shd) then
e.sh = 1;
else
if (j_T(q.boss) or j_T(q.foe)) then
j_PUSH(chill, q);
e.cx = 1;
else
if (A[j_K(q.id)].t == "iced") then
e.cx = 1;
end
end
end
end
end
end
for _, p in j_ITER(live) do

local a = A[j_K(p.id)]
if (a.t == "blizzard") then
local e = j_OBJ({ e = "blizzard", by = p.id, hit = {  } }, { "e", "by", "hit" })
j_PUSH(ev, e);
for _, q in j_ITER(live) do

if ((j_T(isFoe(m, p, q)) and (not j_M.has(gone, q.id))) and (not j_M.includes({ "block", "mirror", "dodge" }, st(q)))) then
j_PUSH(e.hit, { q.id, hurt(q, (if j_T(q.boss) then 2 else 1), p) });
end
end
end
if (a.t == "pass") then
local q = by(a.to)
q.ammo = math.min(RULES.maxAmmo, (q.ammo + 1));
j_PUSH(ev, j_OBJ({ e = "pass", by = p.id, to = q.id }, { "e", "by", "to" }));
end
end
zap = newSet(j_M.map(j_M.filter(live, function(p)  return (if j_T(p.charged) then (A[j_K(p.id)].t == "throw") else p.charged) end), function(p)  return p.id end))
for _, p in j_ITER(live) do

if j_M.has(zap, p.id) then
p.charged = false;
end
end
for _, e1 in j_ITER(shots) do
local p = e1[1]
local q0 = e1[2]
local g0 = e1[3]
local q, by2, via, rg, g, s, res, n, fury
q = q0
by2 = p
via = nil
rg = ((A[j_K(p.id)].t == "throw") and raging(m, p))
g = (if j_T(g0) then g0 else rg)
if ((A[j_K(p.id)].t ~= "power") and j_M.some(shot, function(a2) local a = a2[1]; local b = a2[2]
return ((a == p) and (b == q0)) end)) then
j_PUSH(ev, j_OBJ({ e = "ball", by = p.id, to = q0.id, g = g, res = "pierced", n = 0 }, { "e", "by", "to", "g", "res", "n" }));
continue
end
if ((q0.char == 9) and (A[j_K(q0.id)].t == "power")) then
local o
via = q0.id;
q0.grudge[j_K(p.id)] = ((if j_T(q0.grudge[j_K(p.id)]) then q0.grudge[j_K(p.id)] else 0) + 1);
o = j_M.filter(live, function(x)  return j_AND(j_AND(((x ~= p) and isFoe(m, q0, x)), function() return (not j_M.has(gone, x.id)) end), function() return (not ((x.char == 9) and (A[j_K(x.id)].t == "power"))) end) end)
if (not j_T(#o)) then
j_PUSH(ev, j_OBJ({ e = "ball", by = p.id, to = via, via = via, g = g, res = "decoy", n = 0 }, { "e", "by", "to", "via", "g", "res", "n" }));
continue
end
q = o[j_K(math.floor((rnd() * #o)))];
by2 = q0;
end
hitBack = 0;
s = st(q)
res = "hit"
n = (if j_T(g) then 2 else 1)
fury = 0
if (s == "dodge") then
res = "dodge";
n = 0;
else
if ((q.char == 26) and (s == "power")) then
res = "catch";
n = 0;
full(q, (if j_T(g) then 2 else 1));
else
if ((j_T(air) and j_T(q.boss)) and (not j_T(g))) then
res = "dodge";
n = 0;
else
if ((s == "mirror") or (j_T(q.boss) and (m.intent.k == "guard"))) then
res = "mirror";
n = hurt(p, n, q);
else
if (s == "block") then
j_M.add(guard, q.id);
local lob = (if j_T(p.foe) then A[j_K(p.id)].lob else p.foe)
local thru = (if j_T((if j_T(g) then (not j_T(rg)) else g)) then (not j_T(lob)) else (if j_T(g) then (not j_T(rg)) else g))
res = (if j_T(thru) then "smash" else "block");
n = (if j_T(thru) then 1 else 0);
if (not j_T(thru)) then
q.blocks += 1;
end
if j_T(lob) then
q.fort = 0;
end
if j_T(n) then
n = hurt(q, n, by2);
end
else
if (((not j_T(g)) and j_M.has(zap, p.id)) and (A[j_K(p.id)].t == "throw")) then
n += 1;
fury = 2;
else
if (((not j_T(g)) and j_T(fierce(m, p))) and ((not j_T(duel(m))) or j_LT(0, p.ammo))) then
if j_T(duel(m)) then
p.ammo -= 1;
end
n += 1;
fury = 1;
end
end
n = hurt(q, (if ((j_T(fury) and j_T(q.boss)) and j_LT(1, dbl)) then (n - 0.5) else n), by2);
end
end
end
end
end
q.grudge[j_K(by2.id)] = ((if j_T(q.grudge[j_K(by2.id)]) then q.grudge[j_K(by2.id)] else 0) + (if (res == "mirror") then 0 else 1));
j_PUSH(ev, j_MERGE(j_OBJ({ e = "ball", by = p.id, to = q.id, g = g, res = res, n = n }, { "e", "by", "to", "g", "res", "n" }), (if j_T(via) then j_OBJ({ via = via }, { "via" }) else {}), (if j_T(fury) then j_OBJ({ fury = fury }, { "fury" }) else {}), (if j_T(rg) then j_OBJ({ rg = 1 }, { "rg" }) else {}), (if j_T(hitBack) then j_OBJ({ gd = 1 }, { "gd" }) else {}), (if (((not j_T(g)) and j_M.has(zap, p.id)) and (A[j_K(p.id)].t == "throw")) then j_OBJ({ zp = 1 }, { "zp" }) else {})));
end
heal = 0
if (((j_T(boss) and (m.raid == "dragon")) and j_LT(dmg.boss, boss.hp)) and (not j_T(openB(m)))) then
local I, e, n, T, safe, out, strike
I = m.intent
e = j_OBJ({ e = "boss", k = I.k, out = {  } }, { "e", "k", "out" })
n = (1 + (if j_LE(RULES.rage, m.round) then 1 else 0))
T = j_M.filter(live, function(q)  return (((not j_T(q.boss)) and (not j_M.has(gone, q.id))) and j_LT(dmg[j_K(q.id)], q.hp)) end)
safe = function(q)  return j_M.includes({ "block", "mirror", "dodge" }, st(q)) end
out = function(q, r, n)  return j_PUSH(e.out, { q.id, r, n }) end
strike = function(q, n, brk, soft)  local s = st(q)
if (s == "dodge") then
out(q, "dodge", 0);
else
if (s == "mirror") then
out(q, "mirror", hurt(boss, 2, q));
else
if (s == "block") then
q.blocks += 1;
if j_T(brk) then
q.fort = 0;
end
if j_T(soft) then
out(q, "smash", hurt(q, (n - 1), boss));
else
out(q, (if j_T(brk) then "break" else "block"), 0);
end
else
out(q, "hit", hurt(q, n, boss));
end
end
end end
if (I.k == "icicle") then
j_M.forEach(j_M.filter(T, function(q)  return j_M.includes(I.to, q.id) end), function(q)  return strike(q, n, true) end);
end
if (I.k == "dive") then
j_M.forEach(j_M.filter(T, function(q)  return j_M.includes(I.to, q.id) end), function(q)  return strike(q, (n + 1), false, true) end);
end
if (I.k == "beam") then
e.need = math.min(I.need, #T);
e.n = #(j_M.filter(T, safe));
e.ok = j_LE(e.need, e.n);
j_M.forEach(T, function(q)  if (not j_T(e.ok)) then
strike(q, n, true);
else
if j_T(safe(q)) then
strike(q, n, false);
end
end end);
end
if (I.k == "tail") then
j_M.forEach(T, function(q)  if j_M.includes({ "load", "grab", "dig", "idle" }, st(q)) then
strike(q, n);
q.ammo = math.max(0, (q.ammo - 1));
else
out(q, (if j_T(safe(q)) then "block" else "jump"), 0);
end end);
end
if (I.k == "armor") then
e.need = I.need;
e.n = m.shell;
e.ok = j_LE(I.need, m.shell);
if j_T(e.ok) then
m.next = "crash";
else
j_M.forEach(T, function(q)  return strike(q, n, false) end);
end
end
if (I.k == "fly") then
e.down = m.down;
m.next = (if j_T(m.down) then "crash" else "dive");
end
j_PUSH(ev, e);
else
if (((((j_T(boss) and (m.raid ~= "dragon")) and j_T(boss.alive)) and j_LT(dmg.boss, boss.hp)) and (not j_T(openB(m)))) and (m.intent.k ~= "guard")) then
local I = m.intent
local e = j_OBJ({ e = "boss", k = I.k, out = {  } }, { "e", "k", "out" })
local n = ((1 + (if j_LE(RULES.rage, m.round) then 1 else 0)) + (if (I.k == "boulder") then 1 else 0))
if (I.k == "feast") then
e.ok = j_LT(dmg.boss, I.need);
e.need = I.need;
if j_T(e.ok) then
e.n = math.min(I.heal, ((boss.max - boss.hp) + dmg.boss));
heal = e.n;
end
end
for _, id in j_ITER(I.to) do

local q = by(id)
if (((not j_T(q)) or (not j_T(q.alive))) or j_M.has(gone, id)) then
continue
end
local s = st(q)
if (s == "dodge") then
j_PUSH(e.out, { id, "dodge", 0 });
else
if (s == "mirror") then
j_PUSH(e.out, { id, "mirror", hurt(boss, 2, q) });
else
if (s == "block") then
q.blocks += 1;
if (I.k == "boulder") then
j_PUSH(e.out, { id, "smash", hurt(q, (n - 1), boss) });
else
j_PUSH(e.out, { id, "block", 0 });
end
else
if (I.k == "frost") then
j_PUSH(chill, q);
j_PUSH(e.out, { id, "frost", 0 });
else
j_PUSH(e.out, { id, "hit", hurt(q, n, boss) });
end
end
end
end
end
j_PUSH(ev, e);
end
end
if j_T(m.story) then
foeMoves(m, A, ev, j_OBJ({ live = live, dmg = dmg, gone = gone, hurt = hurt, st = st, by = by, chill = chill, struck = struck, kneel = kneel }, { "live", "dmg", "gone", "hurt", "st", "by", "chill", "struck", "kneel" }));
end
grab = j_M.filter(live, function(p)  return (A[j_K(p.id)].t == "grab") end)
if (#grab > 1) then
j_PUSH(ev, j_OBJ({ e = "bump", ids = j_M.map(grab, function(p)  return p.id end) }, { "e", "ids" }));
end
if (#grab == 1) then
local p = grab[1]
if j_T(dmg[j_K(p.id)]) then
j_PUSH(ev, j_OBJ({ e = "drop", id = p.id }, { "e", "id" }));
else
m.gift = false;
m.giftWait = 2;
j_PUSH(ev, j_OBJ({ e = "item", id = p.id, k = openGift(p, rnd) }, { "e", "id", "k" }));
end
end
for _, q in j_ITER(live) do

if (j_T(q.bleed) and (A[j_K(q.id)].t == "bandage")) then
q.bleed = "";
j_PUSH(ev, j_OBJ({ e = "bandage", id = q.id }, { "e", "id" }));
end
end
for _, q in j_ITER(live) do

if j_T(q.bleed) then
local b = by(q.bleed)
q.bleed = "";
if (not j_M.has(gone, q.id)) then
j_PUSH(ev, j_OBJ({ e = "bleed", id = q.id, by = b.id, n = hurt(q, 1, b) }, { "e", "id", "by", "n" }));
end
end
end
for _, e3 in j_ITER(cuts) do
local q = e3[1]
local b = e3[2]
q.bleed = b;
end
for _, b in j_ITER(live) do

if j_T(b.axe) then
local q = by(b.axe)
local up = j_AND(j_AND(((not j_T(duel(m))) and q), function() return q.alive end), function() return (not j_M.has(gone, q.id)) end)
local r = (if j_T(up) then ward(q) else "none")
local e = j_OBJ({ e = "axe", id = b.axe, by = b.id, r = r, n = 0 }, { "e", "id", "by", "r", "n" })
b.axe = "";
if (r == "hit") then
e.n = hurt(q, 1, b);
else
if j_T(up) then
guarded(q, r);
end
end
j_PUSH(ev, e);
if ((not j_T(duel(m))) and (not j_T(m.boss))) then
b.rest = ((m.round + AXE_REST) + 1);
end
end
end
for _, e4 in j_ITER(axes) do
local q = e4[1]
local b = e4[2]
by(b).axe = q.id;
end
down = {  }
one = newSet(j_M.map(j_M.filter(live, function(p)  return (p.hp == 1) end), function(p)  return p.id end))
for _, p in j_ITER(live) do

local lost
if (not j_T(dmg[j_K(p.id)])) then
continue
end
lost = math.min(p.hp, dmg[j_K(p.id)])
p.hp -= lost;
p.taken += lost;
if ((((j_LE(p.hp, 0) and (p.char == 4)) and (not j_T(p.boss))) and (not j_T(p.saved))) and (not j_T(duel(m)))) then
if j_M.some(from[j_K(p.id)], function(a5) local b = a5[1]
return ((b.char == 8) and (not j_T(b.boss))) end) then
j_PUSH(ev, j_OBJ({ e = "grudge", id = p.id }, { "e", "id" }));
else
p.saved = true;
p.hp = 1;
j_PUSH(ev, j_OBJ({ e = "miracle", id = p.id }, { "e", "id" }));
end
end
if (((j_LE(p.hp, 0) and (p.foe == "armor")) and (not j_T(p.pile))) and (not j_T(p.risen))) then
p.pile = 1;
p.hp = 1;
j_PUSH(ev, j_OBJ({ e = "crumble", id = p.id }, { "e", "id" }));
end
j_M.forEach(from[j_K(p.id)], function(a6) local b = a6[1]; local n = a6[2]
b.hits += n return b.hits end);
if j_LE(p.hp, 0) then
p.alive = false;
p.bleed = "";
p.axe = "";
p.out = m.round;
j_PUSH(down, p.id);
j_M.forEach(newSet(j_M.map(from[j_K(p.id)], function(x)  return x[1] end)), function(b)  b.kos += 1 return b.kos end);
else
if (((((j_T(PASSIVE[j_K(p.char)]) and (PASSIVE[j_K(p.char)].k == "payback")) and (not j_T(p.boss))) and j_T(lost)) and (not j_T(p.paid))) and j_LT(p.ammo, RULES.maxAmmo)) then
local n = (if j_T(duel(m)) then 1 else math.min(lost, (RULES.maxAmmo - p.ammo)))
if j_T(duel(m)) then
p.paid = true;
end
p.ammo += n;
j_PUSH(ev, j_OBJ({ e = "payback", id = p.id, n = n }, { "e", "id", "n" }));
end
end
end
for _, p in j_ITER(live) do

if (((((j_T(p.alive) and (not j_T(p.boss))) and (not j_T(p.charged))) and j_T(PASSIVE[j_K(p.char)])) and (PASSIVE[j_K(p.char)].k == "storm")) and j_LT(j_M.get(was, p.id), p.blocks)) then
p.charged = true;
j_PUSH(ev, j_OBJ({ e = "charge", id = p.id }, { "e", "id" }));
end
end
for _, p in j_ITER(live) do

if (((((j_T(p.alive) and (p.hp == 1)) and (not j_M.has(one, p.id))) and (not j_T(p.boss))) and j_T(PASSIVE[j_K(p.char)])) and (PASSIVE[j_K(p.char)].k == "stand")) then
j_PUSH(ev, j_OBJ({ e = "stand", id = p.id }, { "e", "id" }));
end
end
for _, p in j_ITER(live) do

if (((((((j_T(p.alive) and (not j_T(p.boss))) and (not j_T(p.foe))) and j_T(PASSIVE[j_K(p.char)])) and (PASSIVE[j_K(p.char)].k == "crown")) and j_LT(0, dmg[j_K(p.id)])) and (not j_T(p.pow))) and ((not j_T(duel(m))) or ((p.hp == 1) and (not j_T(p.crown))))) then
p.crown = 1;
p.pow = 1;
j_PUSH(ev, j_OBJ({ e = "crown", id = p.id }, { "e", "id" }));
end
end
if j_T(m.boss) then
for _, p in j_ITER(live) do

if (((((j_T(p.alive) and (not j_T(p.boss))) and j_T(PASSIVE[j_K(p.char)])) and (PASSIVE[j_K(p.char)].k == "crown")) and j_LT(0, dmg[j_K(p.id)])) and j_LT(p.ammo, RULES.maxAmmo)) then
p.ammo += 1;
j_PUSH(ev, j_OBJ({ e = "payback", id = p.id, n = 1, cr = 1 }, { "e", "id", "n", "cr" }));
end
end
end
for _, p in j_ITER(live) do

if (j_T(p.subj) and ((not j_T(p.alive)) or (not j_M.some(m.players, function(q)  return ((q.id == p.subj) and q.alive) end)))) then
p.subj = "";
end
end
if (((not j_T(duel(m))) and (not j_T(m.boss))) and (not j_T(m.story))) then
for _, p in j_ITER(live) do

if ((j_T(p.alive) and j_LT(p.ammo, RULES.maxAmmo)) and (((p.char == 23) and j_M.some(bag, function(a7) local a = a7[1]; local q = a7[2]
return ((a == p) and (not j_T(q.alive))) end)) or (((p.char == 24) and j_T(raging(m, p))) and j_M.some(live, function(q)  return ((not j_T(q.alive)) and j_M.some(from[j_K(q.id)], function(a8) local b = a8[1]
return (b == p) end)) end)))) then
p.ammo += 1;
j_PUSH(ev, j_OBJ({ e = "trophy", id = p.id, n = 1 }, { "e", "id", "n" }));
end
end
end
for _, p in j_ITER(live) do

p.knee = "";
end
for _, e9 in j_ITER(kneel) do
local q = e9[1]
local b = e9[2]
if j_T(q.alive) then
q.knee = b;
end
end
if j_T(m.story) then
foeAfter(m, A, ev, j_OBJ({ live = live, dmg = dmg, by = by }, { "live", "dmg", "by" }));
end
if (j_T(heal) and j_T(boss.alive)) then
boss.hp = math.min(boss.max, (boss.hp + heal));
end
j_M.forEach(chill, function(q)  if j_T(q.alive) then
q.frozen = true;
end end);
for _, p in j_ITER(live) do

if (((j_T(p.alive) and (not j_T(p.fd))) and j_M.some(from[j_K(p.id)], function(a10) local b = a10[1]
return j_AND(rivals(p, b), function() return b.alive end) end)) and ((p.char == 24) or j_LT(0, p.pow))) then
p.fd = 1;
j_PUSH(ev, j_OBJ({ e = "feud", id = p.id }, { "e", "id" }));
end
end
for _, e in j_ITER(ev) do

if (j_T(e.bleed) and (not j_T(by(e.to).alive))) then
e.bleed = nil;
end
end
late = j_M.filter(down, function(i)  return (not j_M.has(gone, i)) end)
if j_T(#late) then
j_PUSH(ev, j_OBJ({ e = "ko", ids = late }, { "e", "ids" }));
end
for _, p in j_ITER(live) do

if (A[j_K(p.id)].t == "dig") then
local q = by(A[j_K(p.id)].to)
local ok = ((not j_T(dmg[j_K(p.id)])) and (not j_T(q.alive)))
if j_T(ok) then
q.alive = true;
q.dug = true;
q.hp = 1;
q.ammo = 0;
q.fort = RULES.fort;
q.item = nil;
q.frozen = false;
q.out = 0;
end
j_PUSH(ev, j_OBJ({ e = "dig", by = p.id, to = q.id, ok = ok }, { "e", "by", "to", "ok" }));
end
end
left = j_M.filter(P, function(p)  return p.alive end)
if j_T(m.boss) then
if ((not j_T(boss.alive)) or (#left < 2)) then
m.over = true;
m.winners = (if j_T(boss.alive) then { "boss" } else j_M.map(j_M.sort(j_M.filter(P, function(p)  return (not j_T(p.boss)) end), function(a, b)  return (if j_T((j_BN(b.alive) - j_BN(a.alive))) then (j_BN(b.alive) - j_BN(a.alive)) else (b.hits - a.hits)) end), function(p)  return p.id end));
end
else
if j_T(m.story) then
local h
h = j_M.find(P, function(p)  return (not j_T(p.foe)) end)
if (not j_T(h.alive)) then
m.over = true;
m.winners = j_M.map(left, function(p)  return p.id end);
else
if (#left == 1) then
if j_LT(m.wave, (#m.waves - 1)) then
m.clear = true;
else
m.over = true;
m.winners = { h.id };
end
end
end
else
if j_T(m.teams) then
local on
on = j_CAT(newSet(j_M.map(left, function(p)  return p.team end)))
if (#on < 2) then
local w
m.over = true;
w = on
if (not j_T(#w)) then
local fell, h, b
fell = j_CAT(newSet(j_M.map(j_M.filter(P, function(p)  return j_M.includes(down, p.id) end), function(p)  return p.team end)))
h = function(t)  return j_M.reduce(j_M.filter(P, function(p)  return (p.team == t) end), function(s, p)  return (s + p.hits) end, 0) end
b = math.max(table.unpack(j_CAT(j_M.map(fell, h))))
w = j_M.filter(fell, function(t)  return (h(t) == b) end);
end
m.tie = (#w > 1);
m.winners = j_M.map(j_M.sort(j_M.filter(P, function(p)  return j_M.includes(w, p.team) end), function(a, b)  return (if j_T((j_BN(b.alive) - j_BN(a.alive))) then (j_BN(b.alive) - j_BN(a.alive)) else (b.hits - a.hits)) end), function(p)  return p.id end);
end
else
if (#left <= 1) then
m.over = true;
if j_T(#left) then
m.winners = { left[1].id };
else
local c, b
c = j_M.filter(P, function(p)  return j_M.includes(down, p.id) end)
b = math.max(table.unpack(j_CAT(j_M.map(c, function(p)  return p.hits end))))
m.winners = j_M.map(j_M.filter(c, function(p)  return (p.hits == b) end), function(p)  return p.id end);
m.tie = (#m.winners > 1);
end
end
end
end
end
return j_OBJ({ acts = A, events = ev, dmg = dmg }, { "acts", "events", "dmg" }) end
function peekMove(m, id, acts, rnd) if rnd == nil then rnd = Math.random end
local me, T, o, sum, ours, val, best, bv
me = j_M.find(m.players, function(p)  return (p.id == id) end)
T = j_M.map({ "block", "load", "grab", "mirror", "blizzard" }, function(t)  return j_OBJ({ t = t }, { "t" }) end)
o = {}
for _, q in j_ITER(m.players) do

if (q ~= me) then
j_M.push(T, j_OBJ({ t = "throw", to = q.id }, { "t", "to" }), j_OBJ({ t = "giant", to = q.id }, { "t", "to" }), j_OBJ({ t = "pass", to = q.id }, { "t", "to" }), j_OBJ({ t = "dig", to = q.id }, { "t", "to" }));
end
end
for _, q in j_ITER(m.players) do

if j_T(acts[j_K(q.id)]) then
o[j_K(q.id)] = (if ((q ~= me) and j_T(usesEyes(m, q, acts[j_K(q.id)]))) then j_OBJ({ t = "load" }, { "t" }) else acts[j_K(q.id)]);
end
end
sum = function(M, f)  return j_M.reduce(M.players, function(s, q)  return (s + f(q)) end, 0) end
ours = function(q)  return (if j_T(((not j_T(q.boss)) and m.teams)) then (q.team == me.team) else ((not j_T(q.boss)) and m.teams)) end
val = function(M)  local p, b, v
p = j_M.find(M.players, function(q)  return (q.id == id) end)
b = bossOf(M)
v = (((((((((p.hp * 2.4) + (if j_T(hasHead(p)) then 2.4 else 0)) + (if j_T(p.alive) then 3 else 0)) + (p.hits * 1.5)) + (p.kos * 1.5)) + (math.min(4, p.ammo) * 0.4)) + (p.fort * 0.15)) + (if j_T(p.item) then 1 else 0)) + (if (j_T(M.over) and j_M.includes(M.winners, id)) then 9 else 0))
if j_T(M.teams) then
v += sum(M, function(q)  return (if (j_T(ours(q)) and (q ~= p)) then (((q.hp * 1.8) + (if j_T(q.alive) then 2.5 else 0)) + (q.ammo * 0.3)) else 0) end);
end
if j_T(b) then
v += ((if (M.next == "crash") then 4 else (if (M.next == "dive") then -1.5 else 0)) - (b.hp * 0.3));
end
return v end
best = j_OBJ({ t = "load" }, { "t" })
bv = -1000000000
for _, a in j_ITER(T) do

if (not j_T(legal(m, me, a))) then
continue
end
local M = j_COPY(m)
resolve(M, j_MERGE(o, j_OBJ({ [j_K(id)] = a }, { j_K(id) })), rnd);
local v = (val(M) + (rnd() * 0.2))
if j_LT(bv, v) then
bv = v;
best = a;
end
end
return best end
function scout(m, acts, rnd) if rnd == nil then rnd = Math.random end
local o
if (((not j_T(m.boss)) and j_T(m.teams)) and (not j_T(m.story))) then
local L, o
L = j_M.filter(m.players, function(p)  return (if j_T(p.alive) then usesEyes(m, p, acts[j_K(p.id)]) else p.alive) end)
o = j_MERGE(acts)
if j_T(#L) then
for _, p in j_ITER(m.players) do

if (((j_T(p.bot) and j_T(crew(m, p, L))) and (not j_T(usesEyes(m, p, acts[j_K(p.id)])))) and (not (j_T(acts[j_K(p.id)]) and j_T(acts[j_K(p.id)].re)))) then
o[j_K(p.id)] = j_MERGE(peekMove(m, p.id, o, rnd), j_OBJ({ re = 1 }, { "re" }));
end
end
end
return o
end
if ((not j_T(m.boss)) or (not j_M.some(m.players, function(p)  return (if j_T(p.alive) then usesEyes(m, p, acts[j_K(p.id)]) else p.alive) end))) then
return acts
end
o = j_MERGE(acts)
for _, p in j_ITER(m.players) do

if (((((j_T(p.bot) and j_T(p.alive)) and (not j_T(p.boss))) and (not j_T(p.frozen))) and (not j_T(usesEyes(m, p, acts[j_K(p.id)])))) and (not (j_T(acts[j_K(p.id)]) and j_T(acts[j_K(p.id)].re)))) then
o[j_K(p.id)] = j_MERGE(raidMove(m, p.id, rnd, true), j_OBJ({ re = 1 }, { "re" }));
end
end
return o end
function raidMove(m, id, rnd, told)  local p, I, k, up, bots, L, K, B, th, gi, bl, ld, pw, bz, dead, dg, gr, hit, save, me, any, hid
p = j_M.find(m.players, function(q)  return (q.id == id) end)
I = m.intent
k = I.k
up = j_M.filter(m.players, function(q)  return (if j_T(q.alive) then (not j_T(q.boss)) else q.alive) end)
bots = j_M.filter(up, function(q)  return q.bot end)
L = function(a)  return (if j_T(legal(m, p, a)) then a else nil) end
K = POWERS[j_K(p.char)].k
B = "boss"
th = L(j_OBJ({ t = "throw", to = B }, { "t", "to" }))
gi = L(j_OBJ({ t = "giant", to = B }, { "t", "to" }))
bl = j_OR(L(j_OBJ({ t = "mirror" }, { "t" })), function() return L(j_OBJ({ t = "block" }, { "t" })) end)
ld = L(j_OBJ({ t = "load" }, { "t" }))
pw = L(j_OBJ({ t = "power", to = B }, { "t", "to" }))
bz = L(j_OBJ({ t = "blizzard" }, { "t" }))
dead = j_M.find(m.players, function(q)  return canDig(m, p, q) end)
dg = (if j_T(dead) then j_OBJ({ t = "dig", to = dead.id }, { "t", "to" }) else nil)
gr = (if (bots[1] == p) then L(j_OBJ({ t = "grab" }, { "t" })) else nil)
if ((not j_T(told)) and j_LT(RQ[j_K((if j_T(m.raid) then m.raid else "krampus"))][j_K(m.dif)], rnd())) then
local o = j_KEEP(9, th, th, gi, bl, ld, ld, L(j_OBJ({ t = "grab" }, { "t" })), pw, bz)
return (if j_T(#o) then o[j_K(math.floor((rnd() * #o)))] else j_OBJ({ t = "load" }, { "t" }))
end
hit = (if j_M.includes({ "rush", "boulder", "steal", "double", "hammer", "wrath", "edge", "sleigh", "frenzy", "ride", "thunder", "blast", "rage", "pounce" }, K) then pw else nil)
save = (if j_M.includes({ "slide", "decoy", "sleigh", "antler" }, K) then pw else nil)
me = j_M.includes(I.to, id)
any = function(a)  return (if j_T((if j_T((if j_T((if j_T(a) then a else ld)) then (if j_T(a) then a else ld) else bl)) then (if j_T((if j_T(a) then a else ld)) then (if j_T(a) then a else ld) else bl) else th)) then (if j_T((if j_T((if j_T(a) then a else ld)) then (if j_T(a) then a else ld) else bl)) then (if j_T((if j_T(a) then a else ld)) then (if j_T(a) then a else ld) else bl) else th) else j_OBJ({ t = "load" }, { "t" })) end
hid = (((not j_T(told)) and j_LT(0, m.dif)) and j_M.includes({ "icicle", "dive", "swipe", "boulder", "frost" }, k))
if ((((not j_T(told)) and (K == "eyes")) and j_T(pw)) and (j_T(hid) or ((not j_T(m.dif)) and (not j_T(openB(m)))))) then
return pw
end
if (((K == "patch") and (p.hp == 1)) and j_T(pw)) then
return pw
end
if j_T(openB(m)) then
return (if j_T((if j_T((if j_T((if j_T(((K ~= "hammer") and hit)) then ((K ~= "hammer") and hit) else bz)) then (if j_T(((K ~= "hammer") and hit)) then ((K ~= "hammer") and hit) else bz) else gi)) then (if j_T((if j_T(((K ~= "hammer") and hit)) then ((K ~= "hammer") and hit) else bz)) then (if j_T(((K ~= "hammer") and hit)) then ((K ~= "hammer") and hit) else bz) else gi) else th)) then (if j_T((if j_T((if j_T(((K ~= "hammer") and hit)) then ((K ~= "hammer") and hit) else bz)) then (if j_T(((K ~= "hammer") and hit)) then ((K ~= "hammer") and hit) else bz) else gi)) then (if j_T((if j_T(((K ~= "hammer") and hit)) then ((K ~= "hammer") and hit) else bz)) then (if j_T(((K ~= "hammer") and hit)) then ((K ~= "hammer") and hit) else bz) else gi) else th) else any())
end
if (k == "guard") then
return (if j_T((if j_T(dg) then dg else gr)) then (if j_T(dg) then dg else gr) else any(ld))
end
if (k == "feast") then
return (if j_T((if j_T((if j_T(gi) then gi else hit)) then (if j_T(gi) then gi else hit) else th)) then (if j_T((if j_T(gi) then gi else hit)) then (if j_T(gi) then gi else hit) else th) else any())
end
if (k == "fly") then
return (if j_T((if j_T((if j_T((if j_T(gi) then gi else ((K ~= "double") and hit))) then (if j_T(gi) then gi else ((K ~= "double") and hit)) else dg)) then (if j_T((if j_T(gi) then gi else ((K ~= "double") and hit))) then (if j_T(gi) then gi else ((K ~= "double") and hit)) else dg) else gr)) then (if j_T((if j_T((if j_T(gi) then gi else ((K ~= "double") and hit))) then (if j_T(gi) then gi else ((K ~= "double") and hit)) else dg)) then (if j_T((if j_T(gi) then gi else ((K ~= "double") and hit))) then (if j_T(gi) then gi else ((K ~= "double") and hit)) else dg) else gr) else any(ld))
end
if (k == "armor") then
return (if j_T((if j_T((if j_T((if j_T(gi) then gi else th)) then (if j_T(gi) then gi else th) else hit)) then (if j_T((if j_T(gi) then gi else th)) then (if j_T(gi) then gi else th) else hit) else bl)) then (if j_T((if j_T((if j_T(gi) then gi else th)) then (if j_T(gi) then gi else th) else hit)) then (if j_T((if j_T(gi) then gi else th)) then (if j_T(gi) then gi else th) else hit) else bl) else any())
end
if (k == "tail") then
return (if j_T((if j_T((if j_T(gi) then gi else th)) then (if j_T(gi) then gi else th) else bl)) then (if j_T((if j_T(gi) then gi else th)) then (if j_T(gi) then gi else th) else bl) else any())
end
if (k == "beam") then
local n
n = j_M.indexOf(j_M.filter(bots, function(q)  return j_LT(0, q.fort) end), p)
return (if ((j_LE(0, n) and j_LT(n, I.need)) and j_T(bl)) then bl else (if j_T((if j_T(dg) then dg else th)) then (if j_T(dg) then dg else th) else any()))
end
if (((not j_T(hid)) and j_T(me)) or (j_T(hid) and j_LE(p.hp, (if ((k == "dive") or (k == "boulder")) then 2 else 1)))) then
return (if j_T((if j_T((if j_T(bl) then bl else save)) then (if j_T(bl) then bl else save) else th)) then (if j_T((if j_T(bl) then bl else save)) then (if j_T(bl) then bl else save) else th) else any())
end
return j_OR(j_OR(j_OR(j_OR((if j_T(dg) then dg else ((j_LT(p.ammo, 3) and j_LT(rnd(), 0.5)) and ld)), function() return gi end), function() return th end), function() return gr end), function() return any() end) end
function botMove(m, id, rnd) if rnd == nil then rnd = Math.random end
local p, foes, mates, armed, w, add, K, I, nA, knows, grp, dg, ik, sure, risk, aimed, open, thr, low, bv, heat, r
if j_T(m.boss) then
return raidMove(m, id, rnd)
end
p = j_M.find(m.players, function(q)  return (q.id == id) end)
foes = j_M.filter(m.players, function(q)  return (if j_T(q.alive) then isFoe(m, p, q) else q.alive) end)
mates = (if j_T(m.teams) then j_M.filter(m.players, function(q)  return ((q ~= p) and (q.team == p.team)) end) else {  })
armed = #(j_M.filter(foes, function(q)  return j_LT(0, q.ammo) end))
if ((j_T(p.bleed) and (p.hp == 1)) and j_T(legal(m, p, j_OBJ({ t = "bandage" }, { "t" })))) then
return j_OBJ({ t = "bandage" }, { "t" })
end
w = {  }
add = function(a, n)  if (j_LT(0, n) and j_T(legal(m, p, a))) then
j_PUSH(w, { a, n });
end end
K = (if j_T(POWERS[j_K(p.char)]) then POWERS[j_K(p.char)].k else POWERS[j_K(p.char)])
I = m.intent
nA = #(j_M.filter(m.players, function(q)  return (if j_T(q.alive) then (not j_T(q.boss)) else q.alive) end))
knows = (if j_T(m.boss) then ((j_LT(m.dif, 2) or (I.k == "stun")) or j_LT(rnd(), 0.65)) else m.boss)
grp = (if j_T(m.boss) then CLUE[j_K(I.k)] else 0)
dg = (m.raid == "dragon")
ik = (if j_T(dg) then I.k else dg)
sure = (if j_T(dg) then (j_LT(2, DCLUE[j_K(ik)]) or knows) else dg)
risk = (if (not j_T(m.boss)) then 0 else (if j_T(dg) then (if ((ik == "icicle") or (ik == "dive")) then (if (m.dif == 0) then j_NUM(j_M.includes(I.to, id)) else (if j_T(sure) then (#I.to / nA) else 0.45)) else (if (ik == "beam") then (if j_T(sure) then 0.62 else 0.45) else (if (ik == "tail") then 0.05 else (if (ik == "armor") then 0.2 else 0)))) else (if (m.dif == 0) then j_NUM(j_M.includes(I.to, id)) else (if j_T(knows) then (#I.to / nA) else ({ 0.45, 0.7, 0, 0 })[j_K(grp)]))))
aimed = j_LT(0.4, risk)
open = (if j_T((if j_T(m.boss) then (if j_T(knows) then knows else sure) else m.boss)) then openB(m) else (if j_T(m.boss) then (if j_T(knows) then knows else sure) else m.boss))
thr = (if (ik == "fly") then 0.03 else 1)
low = (if ((ik == "tail") and j_T(sure)) then 0.06 else 1)
bv = (if j_T(dg) then (if (j_T(open) or ((ik == "armor") and j_T(sure))) then 4 else (if (ik == "fly") then 2 else (if j_T(aimed) then 1 else 2))) else (if j_T(open) then 4 else (if (j_T(knows) and (I.k == "guard")) then 0.05 else (if (j_T(knows) and (I.k == "feast")) then 4 else (if (grp == 2) then 1.5 else (if j_T(aimed) then 1 else 2))))))
heat = (if j_T(m.boss) then (risk * (if (p.hp == 1) then 4.2 else 3)) else ((armed / math.max(1, #foes)) * (if (p.hp == 1) then 1.5 else 1)))
for _, q in j_ITER(foes) do

local s = (if j_T(q.boss) then bv else ((((1 + ((if j_T(p.grudge[j_K(q.id)]) then p.grudge[j_K(q.id)] else 0) * 0.35)) + ((3 - q.hp) * 0.45)) + (if j_T(q.ammo) then 0.35 else 0)) + (if j_T(q.item) then 0.6 else 0)))
if (((not j_T(q.boss)) and (q.fort == 0)) or j_T(q.frozen)) then
s += 1;
end
add(j_OBJ({ t = "throw", to = q.id }, { "t", "to" }), (((s * (if j_T(raging(m, p)) then 5 else 2.4)) * thr) / #foes));
add(j_OBJ({ t = "giant", to = q.id }, { "t", "to" }), ((s * (if (j_LE(q.hp, 2) or j_T(q.boss)) then (if (ik == "fly") then 9 else 3.4) else 2)) / #foes));
if (K == "sleigh") then
add(j_OBJ({ t = "power", to = q.id }, { "t", "to" }), ((s * (if j_T(open) then 1.6 else (0.8 + heat))) / #foes));
end
if j_M.includes({ "rush", "boulder", "double", "hammer", "edge", "frenzy", "thunder", "impale", "blast", "pounce" }, K) then
add(j_OBJ({ t = "power", to = q.id }, { "t", "to" }), ((((if ((K == "thunder") and (not j_T(m.boss))) then AXE_W else (if (K == "blast") then ((1 + (q.ammo * 0.35)) + (if ((p.fd == 1) and (q.char == 24)) then 0.8 else 0)) else 1)) * s) * (if j_T(open) then (if (K == "hammer") then 0.1 else 1.6) else (if (K == "double") then (0.8 * thr) else (if (ik == "fly") then 2 else 0.8)))) / #foes));
end
if (K == "ride") then
add(j_OBJ({ t = "power", to = q.id }, { "t", "to" }), ((s * (if j_T(open) then 1.6 else (0.45 + (q.ammo * 0.3)))) / #foes));
end
if (K == "steal") then
add(j_OBJ({ t = "power", to = q.id }, { "t", "to" }), (((if j_T(q.boss) then 3 else q.ammo) * (if j_LT(p.ammo, 3) then 0.45 else 0.1)) / #foes));
end
end
if (K == "rage") then
add(j_OBJ({ t = "power" }, { "t" }), (1.6 + (if j_LT(1, p.ammo) then 1 else 0)));
end
if (K == "antler") then
add(j_OBJ({ t = "power" }, { "t" }), (heat * 1.2));
end
if ((K == "slide") or (K == "decoy")) then
add(j_OBJ({ t = "power" }, { "t" }), (heat * (if j_LT(p.hp, 3) then 0.9 else 0.35)));
end
if (K == "patch") then
add(j_OBJ({ t = "power" }, { "t" }), (if (p.hp == 1) then 2.6 else 0.8));
end
if (K == "eyes") then
add(j_OBJ({ t = "power" }, { "t" }), (0.5 + (heat * 1.4)));
end
if (K == "wrath") then
add(j_OBJ({ t = "power" }, { "t" }), 4);
end
for _, q in j_ITER(mates) do

add(j_OBJ({ t = "dig", to = q.id }, { "t", "to" }), ((if j_T(aimed) then 0.8 else (if j_T(m.boss) then 3.4 else 2.4)) * low));
add(j_OBJ({ t = "pass", to = q.id }, { "t", "to" }), (if (j_LT(1, p.ammo) and (q.ammo == 0)) then 0.7 else 0));
end
add(j_OBJ({ t = "load" }, { "t" }), ((((if (p.ammo == 0) then 3.2 else (if j_LT(p.ammo, 3) then 1.5 else 0.3)) * (if j_T(aimed) then 0.5 else 1)) * low) * (if (ik == "fly") then 2 else 1)));
if (j_LT(low, 1) and (not j_T(p.ammo))) then
add(j_OBJ({ t = "block" }, { "t" }), 2);
end
add(j_OBJ({ t = "block" }, { "t" }), ((heat * 2.1) * (if ((p.fort == RULES.fort) or j_T(m.boss)) then 1 else 0.5)));
add(j_OBJ({ t = "mirror" }, { "t" }), (heat * 2.2));
add(j_OBJ({ t = "blizzard" }, { "t" }), ((#foes * 0.9) + (if j_M.some(foes, function(q)  return (q.hp == 1) end) then 2 else 0)));
add(j_OBJ({ t = "grab" }, { "t" }), ((((1.7 + (if j_LT(p.hp, 3) then 0.5 else 0)) * (if j_T(aimed) then 0.3 else 1)) * (if j_T(m.boss) then 0.7 else 1)) * low));
r = (rnd() * j_M.reduce(w, function(s, x)  return (s + x[2]) end, 0))
for _, e11 in j_ITER(w) do
local a = e11[1]
local n = e11[2]
r -= n;
if j_LE(r, 0) then
return a
end
end
return (if j_T(#w) then w[1][1] else j_OBJ({ t = "load" }, { "t" })) end
function roadWaves(R, rnd) if rnd == nil then rnd = Math.random end
local K
K = j_M.keys(R.pool)
return j_M.map(R.budget, function(b)  local w, left
w = {  }
left = b
while (#w < 3) do
local o, k
o = j_M.filter(K, function(k)  return (j_LE(R.pool[j_K(k)], left) and (#(j_M.filter(w, function(x)  return (x == k) end)) < 2)) end)
if (not j_T(#o)) then
break
end
k = o[j_K(math.floor((rnd() * #o)))]
j_PUSH(w, k);
left -= R.pool[j_K(k)];
if (j_LT(left, 1) or ((#w == 2) and j_LT(left, 2))) then
break
end
end
return w end) end
function addFoe(m, k, i) if i == nil then i = 0 end
local f = FOES[j_K(k)]
local p = j_MERGE(newPlayer((j_STR("f") .. j_STR((function() m.fid += 1 return m.fid end)())), f.n, f.c, true, 1), j_OBJ({ foe = k, hp = f.hp, max = f.hp, ammo = 0, fort = 0, pow = 0, c = (if j_T(f.big) then 0 else (i % 2)) }, { "foe", "hp", "max", "ammo", "fort", "pow", "c" }), (if j_T(f.pk) then j_OBJ({ pk = f.pk, tier = 0 }, { "pk", "tier" }) else {}), j_OBJ({ act = nil, loot = 0 }, { "act", "loot" }), (if j_T(f.wall) then j_OBJ({ wall = 1 }, { "wall" }) else {}))
if (j_T(f.brk) and (not j_T(f.big))) then
p.c = 0;
end
j_PUSH(m.players, p);
return p end
function newStory(p, world, stage, rnd) if rnd == nil then rnd = Math.random end
local S0, S, m
S0 = stageOf(world, stage)
S = (if (stage == "road") then j_MERGE(S0, j_OBJ({ w = roadWaves(S0, rnd) }, { "w" })) else S0)
m = j_MERGE(newMatch({ p }, true), j_OBJ({ story = j_OBJ({ w = world, s = stage }, { "w", "s" }), wave = 0, waves = S.w, fid = 0, clear = false, giftWait = 2 }, { "story", "wave", "waves", "fid", "clear", "giftWait" }))
m.players[1].team = 0;
j_M.forEach(S.w[1], function(k, i)  return addFoe(m, k, i) end);
return m end
function nextWave(m, boon)  local p
p = j_M.find(m.players, function(p)  return (not j_T(p.foe)) end)
if (j_T(boon) and j_T(boonOk(m, boon))) then
if (boon == "heal") then
p.hp += 1;
end
if (boon == "balls") then
p.ammo = math.min(RULES.maxAmmo, (p.ammo + 3));
end
if (boon == "power") then
p.pow = uses(p.char);
p.cool = 0; p.rest = p.cool;
end
end
p.frozen = false;
p.bleed = "";
if j_T(p.axe) then
p.axe = "";
if (not j_T(p.pow)) then
p.rest = ((m.round + AXE_REST) + 1);
end
end
p.fort = RULES.fort;
m.clear = false;
m.wave += 1;
m.players = { p };
j_M.forEach(m.waves[j_K(m.wave)], function(k, i)  return addFoe(m, k, i) end); end
function planS(m, ev, rnd)  local me
me = j_M.find(m.players, function(p)  return (not j_T(p.foe)) end).id
for _, p in j_ITER(j_M.slice(m.players)) do

local f, q, t
if ((not j_T(p.foe)) or (not j_T(p.alive))) then
continue
end
f = FOES[j_K(p.foe)]
if ((j_T(f.mad) and (not j_T(p.mad))) and j_LE(p.hp, (p.max / 2))) then
p.mad = true;
p.c = 0;
j_PUSH(ev, j_OBJ({ e = "angry", id = p.id }, { "e", "id" }));
end
if j_T(p.pile) then
if (p.pile == 1) then
p.pile = 2;
p.act = j_OBJ({ t = "pile" }, { "t" });
continue
end
p.pile = 0;
p.risen = 1;
p.hp = math.max(1, f.hp);
p.c = 0;
j_PUSH(ev, j_OBJ({ e = "rise", id = p.id }, { "e", "id" }));
end
if j_T(p.bare) then
if j_T(p.frozen) then
p.act = j_OBJ({ t = "frozen" }, { "t" });
else
if j_LT(1, p.bare) then
p.bare -= 1;
p.act = j_OBJ({ t = "grope" }, { "t" });
else
p.bare = 0;
p.tier = math.min(2, (p.tier + 1));
p.c = 0;
p.act = j_OBJ({ t = "light" }, { "t" });
end
end
continue
end
if j_T(p.frozen) then
if (j_T(p.act) and (p.act.t == "wind")) then
p.c = (if (p.foe == "pump") then 0 else (p.c + 1));
end
p.act = j_OBJ({ t = "frozen" }, { "t" });
continue
end
q = (if j_T(f.seqs) then f.seqs[j_K(p.tier)] else (if j_T(p.mad) then f.mad else f.seq))
t = q[j_K((p.c % #q))]
p.c += 1;
if ((t == "call") and j_LE((if (j_T(p.mad) and (not j_T(f.call))) then 2 else 1), #(j_M.filter(m.players, function(x)  return ((x.foe == (if j_T(f.call) then f.call else "crow")) and x.alive) end)))) then
t = q[j_K((p.c % #q))];
p.c += 1;
end
if ((t == "build") and j_T(p.wall)) then
t = q[j_K((p.c % #q))];
p.c += 1;
end
if (t == "spit") then
local n = (if j_T(p.belly) then p.belly else 0)
p.belly = 0;
p.act = (if j_T(n) then j_OBJ({ t = "giant", to = me, spit = n }, { "t", "to", "spit" }) else j_OBJ({ t = "rest", choke = 1 }, { "t", "choke" }));
continue
end
if (t == "rest0") then
p.act = j_OBJ({ t = "rest", calm = 1 }, { "t", "calm" });
continue
end
if (t == "lob") then
p.act = j_OBJ({ t = "giant", to = me, lob = 1 }, { "t", "to", "lob" });
continue
end
p.act = (if (t == "two") then j_OBJ({ t = "throw", to = me, two = 1 }, { "t", "to", "two" }) else (if j_M.includes(AT, t) then j_OBJ({ t = t, to = me }, { "t", "to" }) else j_OBJ({ t = t }, { "t" })));
end end
function foeMoves(m, A, ev, a12) local live = a12.live; local dmg = a12.dmg; local gone = a12.gone; local hurt = a12.hurt; local st = a12.st; local by = a12.by; local chill = a12.chill; local struck = a12.struck; local kneel = a12.kneel
for _, p in j_ITER(live) do

local a = A[j_K(p.id)]
if ((((not j_T(p.foe)) or (not j_M.includes(j_M.slice(AT, 2), a.t))) or j_M.has(gone, p.id)) or j_LE(p.hp, dmg[j_K(p.id)])) then
continue
end
local q = by(a.to)
local s = st(q)
local e = j_OBJ({ e = (if j_T(EVN[j_K(a.t)]) then EVN[j_K(a.t)] else a.t), by = p.id, to = q.id, res = "hit", n = 0 }, { "e", "by", "to", "res", "n" })
if (a.t == "decree") then
if (s == "dodge") then
e.res = "dodge";
else
if j_T(dmg[j_K(p.id)]) then
e.res = "let";
else
j_PUSH(kneel, { q, p.id });
end
end
j_PUSH(ev, e);
continue
end
if (a.t == "bolt") then
if (s == "dodge") then
e.res = "dodge";
else
if (s == "mirror") then
q.blocks += 1;
e.res = "mirror";
e.n = hurt(p, 1, q);
else
e.n = hurt(q, 1, p);
end
end
j_PUSH(ev, e);
continue
end
if ((a.t == "dive") or (a.t == "impale")) then
if (s == "dodge") then
e.res = "dodge";
else
if (s == "mirror") then
q.blocks += 1;
e.res = "mirror";
else
if (s == "block") then
q.blocks += 1;
q.fort = 0;
e.res = "broke";
else
e.n = hurt(q, (if (a.t == "impale") then 2 else 1), p);
end
end
end
j_PUSH(ev, e);
continue
end
if ((a.t == "roots") or (a.t == "chain")) then
if (s == "dodge") then
e.res = "dodge";
else
if j_T(dmg[j_K(p.id)]) then
e.res = "let";
else
e.n = hurt(q, 1, p);
end
end
j_PUSH(ev, e);
continue
end
if (a.t == "bite") then
if (s == "dodge") then
e.res = "dodge";
else
if ((s == "mirror") or (s == "block")) then
q.blocks += 1;
e.res = "block";
else
e.deep = (if j_M.includes({ "load", "grab", "idle", "dig" }, s) then 1 else 0);
e.n = hurt(q, (if j_T(e.deep) then 2 else 1), p);
end
end
j_PUSH(ev, e);
continue
end
if (a.t == "frost") then
if (s == "dodge") then
e.res = "dodge";
else
if j_T(dmg[j_K(p.id)]) then
e.res = "let";
else
if ((s == "mirror") or (s == "block")) then
q.blocks += 1;
e.res = "block";
else
j_PUSH(chill, q);
e.res = "froze";
end
end
end
j_PUSH(ev, e);
continue
end
if (a.t == "charge") then
if (j_M.has(struck, p.id) and (not j_T(p.pk))) then
e.res = "off";
j_PUSH(ev, e);
continue
end
if (s == "dodge") then
e.res = "dodge";
else
if ((s == "mirror") or (s == "block")) then
q.blocks += 1;
e.res = "block";
else
e.took = q.ammo;
q.ammo = 0;
e.n = hurt(q, 1, p);
end
end
j_PUSH(ev, e);
continue
end
if (a.t == "gulp") then
if (s == "dodge") then
e.res = "dodge";
else
if ((s == "mirror") or (s == "block")) then
q.blocks += 1;
e.res = "block";
else
e.took = math.min(3, q.ammo);
q.ammo -= e.took;
p.belly = e.took;
e.res = (if j_T(e.took) then "steal" else "empty");
end
end
j_PUSH(ev, e);
continue
end
if (s == "dodge") then
e.res = "dodge";
else
if (s == "mirror") then
q.blocks += 1;
e.res = "mirror";
if ((a.t == "fork") or (a.t == "lash")) then
e.n = hurt(p, 1, q);
end
else
if (s == "block") then
q.blocks += 1;
e.res = "block";
else
if ((a.t == "swoop") and j_LT(0, q.ammo)) then
q.ammo -= 1;
p.loot += 1;
e.res = "steal";
else
e.n = hurt(q, 1, p);
end
end
end
end
j_PUSH(ev, e);
end end
function foeAfter(m, A, ev, a13) local live = a13.live; local dmg = a13.dmg; local by = a13.by
local h
h = j_M.find(m.players, function(p)  return (not j_T(p.foe)) end)
for _, p in j_ITER(live) do

local f, a
if (not j_T(p.foe)) then
continue
end
f = FOES[j_K(p.foe)]
a = A[j_K(p.id)]
if ((j_T(p.alive) and ((a.t == "pray") or (a.t == "bloom"))) and (not j_T(dmg[j_K(p.id)]))) then
local q, n
q = (if (a.t == "bloom") then p else j_M.sort(j_M.filter(live, function(x)  return (if j_T((if j_T((if j_T((if j_T(x.foe) then (x ~= p) else x.foe)) then x.alive else (if j_T(x.foe) then (x ~= p) else x.foe))) then (not j_T(x.pile)) else (if j_T((if j_T(x.foe) then (x ~= p) else x.foe)) then x.alive else (if j_T(x.foe) then (x ~= p) else x.foe)))) then j_LT(x.hp, x.max) else (if j_T((if j_T((if j_T(x.foe) then (x ~= p) else x.foe)) then x.alive else (if j_T(x.foe) then (x ~= p) else x.foe))) then (not j_T(x.pile)) else (if j_T((if j_T(x.foe) then (x ~= p) else x.foe)) then x.alive else (if j_T(x.foe) then (x ~= p) else x.foe)))) end), function(a, b)  return ((b.max - b.hp) - (a.max - a.hp)) end)[1])
n = (if j_T(q) then math.min((if (a.t == "bloom") then 2 else 1), (q.max - q.hp)) else 0)
if j_T(n) then
q.hp += n;
j_PUSH(ev, j_OBJ({ e = "mend", id = q.id, by = p.id, n = n }, { "e", "id", "by", "n" }));
end
end
if ((j_T(p.alive) and ((a.t == "wind") or (a.t == "draw"))) and j_LE(f.brk, dmg[j_K(p.id)])) then
p.c = (if j_T(f.big) then (p.c + 1) else 0);
j_PUSH(ev, j_OBJ({ e = "fizz", id = p.id }, { "e", "id" }));
end
if ((j_T(p.alive) and (p.bare == 3)) and j_T(h.alive)) then
local n = math.min(2, (RULES.maxAmmo - h.ammo))
if j_T(n) then
h.ammo += n;
j_PUSH(ev, j_OBJ({ e = "loot", id = h.id, from = p.id, n = n }, { "e", "id", "from", "n" }));
end
end
if (j_T(p.alive) and (a.t == "light")) then
p.pk = f.pk;
j_PUSH(ev, j_OBJ({ e = "relight", id = p.id, tier = p.tier }, { "e", "id", "tier" }));
end
if (j_T(p.alive) and (a.t == "build")) then
p.wall = 1;
j_PUSH(ev, j_OBJ({ e = "wall", id = p.id }, { "e", "id" }));
end
if (j_T(p.alive) and (a.t == "call")) then
local c
m.players = j_M.filter(m.players, function(x)  return ((not j_T(x.foe)) or x.alive) end);
c = addFoe(m, (if j_T(f.call) then f.call else "crow"), 0)
j_PUSH(ev, j_OBJ({ e = "spawn", by = p.id, id = c.id, p = j_MERGE(c) }, { "e", "by", "id", "p" }));
end
if (((not j_T(p.alive)) and j_T(p.loot)) and j_T(h.alive)) then
local n = math.min(p.loot, (RULES.maxAmmo - h.ammo))
p.loot = 0;
if j_T(n) then
h.ammo += n;
j_PUSH(ev, j_OBJ({ e = "loot", id = h.id, from = p.id, n = n }, { "e", "id", "from", "n" }));
end
end
end end
function storyMove(m, skill, rnd) if skill == nil then skill = 0.85 end; if rnd == nil then rnd = Math.random end
local p, F, L, K, at, open, big, fr, bt, hd, rt, gu, tough, inc, steal, w, r, bl, T, pw, def, bz, pu
p = j_M.find(m.players, function(p)  return (not j_T(p.foe)) end)
F = j_M.filter(m.players, function(q)  return (if j_T(q.foe) then q.alive else q.foe) end)
L = function(a)  return (if j_T(legal(m, p, a)) then a else nil) end
K = POWERS[j_K(p.char)].k
at = function(t)  return j_M.filter(F, function(q)  return (if j_T(q.act) then (q.act.t == t) else q.act) end) end
open = j_M.sort(j_M.filter(F, function(q)  return ((not j_T(q.act)) or ((q.act.t ~= "fade") and (q.act.t ~= "circle"))) end), function(a, b)  return (((a.hp + (if j_T(a.wall) then 1 else 0)) - b.hp) - (if j_T(b.wall) then 1 else 0)) end)
big = open[j_K((#open - 1))]
if j_LT(skill, rnd()) then
local o
o = j_M.filter(j_CAT({ j_OBJ({ t = "load" }, { "t" }), j_OBJ({ t = "block" }, { "t" }) }, j_M.map(F, function(q)  return j_OBJ({ t = "throw", to = q.id }, { "t", "to" }) end), { j_OBJ({ t = "grab" }, { "t" }) }, j_M.map(F, function(q)  return j_OBJ({ t = "power", to = q.id }, { "t", "to" }) end)), L)
return j_OR(o[j_K(math.floor((rnd() * #o)))], function() return j_OBJ({ t = "load" }, { "t" }) end)
end
fr = at("frost")[1]
bt = #(at("bite"))
hd = j_M.find(F, function(q)  return (if j_T(FOES[j_K(q.foe)].pk) then (not j_T(q.pk)) else FOES[j_K(q.foe)].pk) end)
rt = at("roots")[1]
gu = at("gulp")[1]
tough = function(q)  return (q.hp + (if j_T(q.wall) then 1 else 0)) end
inc = ((((((#(at("bite")) + #(at("charge"))) + #(at("throw"))) + #(at("fork"))) + #(at("shake"))) + (2 * #(at("giant")))) + (if j_T(p.ammo) then 0 else #(at("swoop"))))
steal = at("swoop")[1]
w = at("wind")[1]
r = at("rest")[1]
bl = j_OR(L(j_OBJ({ t = "mirror" }, { "t" })), function() return L(j_OBJ({ t = "block" }, { "t" })) end)
T = function(q, k) if k == nil then k = "throw" end
return (if j_T(q) then L(j_OBJ({ t = k, to = q.id }, { "t", "to" })) else q) end
pw = (if j_T(POWERS[j_K(p.char)].aim) then T(big, "power") else L(j_OBJ({ t = "power" }, { "t" })))
def = j_M.includes({ "slide", "decoy", "sleigh", "eyes", "antler" }, K)
bz = L(j_OBJ({ t = "blizzard" }, { "t" }))
if (((K == "patch") and j_LE(p.hp, 2)) and j_T(pw)) then
return pw
end
if (j_LE(p.hp, inc) and ((j_T(def) and j_T(pw)) or j_T(bl))) then
return (if j_T((if j_T(def) then pw else def)) then (if j_T(def) then pw else def) else bl)
end
if (j_T(hd) and (not (j_LE(p.hp, inc) and j_T(bl)))) then
return j_OR(j_OR(j_OR(j_OR(T(hd, "giant"), function() return ((((not j_T(def)) and (K ~= "patch")) and (K ~= "wrath")) and T(hd, "power")) end), function() return T(hd) end), function() return (if j_T(bt) then bl else bt) end), function() return j_OBJ({ t = "load" }, { "t" }) end)
end
if (j_T(fr) and ((#F > 1) or j_LT(p.hp, 3))) then
return j_OR(j_OR(T(fr), function() return bl end), function() return j_OBJ({ t = "load" }, { "t" }) end)
end
if j_T(bt) then
local b = at("bite")[1]
return j_OR(j_OR(j_OR(j_OR(j_OR(T(b), function() return bl end), function() return (if (j_T(pw) and (not j_T(def))) then pw else nil) end), function() return (if j_T(def) then pw else def) end), function() return L(j_OBJ({ t = "grab" }, { "t" })) end), function() return j_OBJ({ t = "load" }, { "t" }) end)
end
pu = j_M.find(F, function(q)  return j_LT(0, q.pk) end)
if (((j_T(pu) and (not j_T(def))) and (#open == 1)) and (not j_T(inc))) then
return (if j_LE(4, p.ammo) then T(pu) else j_OR(j_OR(L(j_OBJ({ t = "grab" }, { "t" })), function() return L(j_OBJ({ t = "load" }, { "t" })) end), function() return T(pu) end))
end
if (((j_T(pu) and j_T(def)) and (#open == 1)) and (not j_T(inc))) then
return (if j_LE(4, p.ammo) then T(pu) else j_OR(L(j_OBJ({ t = "grab" }, { "t" })), function() return j_OBJ({ t = "load" }, { "t" }) end))
end
if ((j_T(pu) and j_T(inc)) and (#open == 1)) then
return (if j_T((if j_T(bl) then bl else (if j_T(def) then pw else def))) then (if j_T(bl) then bl else (if j_T(def) then pw else def)) else j_OBJ({ t = "load" }, { "t" }))
end
if j_T(rt) then
return j_OR(j_OR(j_OR(j_OR(T(rt, "giant"), function() return T(rt) end), function() return ((((not j_T(def)) and (K ~= "patch")) and (K ~= "wrath")) and T(rt, "power")) end), function() return (if j_T(def) then pw else def) end), function() return j_OBJ({ t = "load" }, { "t" }) end)
end
if j_T(gu) then
return j_OR(j_OR(j_OR((if j_T((if j_T(bl) then bl else (if j_T(def) then pw else def))) then (if j_T(bl) then bl else (if j_T(def) then pw else def)) else (j_LT(2, p.ammo) and T(gu, "giant"))), function() return T(gu) end), function() return L(j_OBJ({ t = "grab" }, { "t" })) end), function() return j_OBJ({ t = "load" }, { "t" }) end)
end
if j_T(r) then
return j_OR(j_OR(j_OR(T(r, "giant"), function() return ((((not j_T(def)) and (K ~= "patch")) and (K ~= "wrath")) and T(r, "power")) end), function() return T(r) end), function() return j_OBJ({ t = "load" }, { "t" }) end)
end
if (j_T(w) and j_T((if j_LT(FOES[j_K(w.foe)].brk, 2) then T(w) else T(w, "giant")))) then
return (if j_LT(FOES[j_K(w.foe)].brk, 2) then T(w) else T(w, "giant"))
end
if (j_LE(2, inc) and ((j_T(def) and j_T(pw)) or j_T(bl))) then
return (if j_T((if j_T(def) then pw else def)) then (if j_T(def) then pw else def) else bl)
end
if (j_T(bz) and j_T(#open)) then
return bz
end
if ((((not j_T(def)) and (K ~= "patch")) and j_T(pw)) and j_T((if (K == "wrath") then (#open > 1) else (if j_T(big) then (j_LT(1, tough(big)) or (#open > 1)) else big)))) then
return pw
end
if (j_T(steal) and j_T(T(steal))) then
return T(steal)
end
if ((j_T(inc) and j_LT(p.ammo, 1)) and j_T(bl)) then
return bl
end
if (((j_T(inc) and j_T(bl)) and (not (((j_T(open[1]) and (tough(open[1]) == 1)) and j_LT(1, p.hp)) and j_T(p.ammo)))) and j_LT(rnd(), 0.6)) then
return bl
end
return j_OR(j_OR(j_OR(j_OR(j_OR(j_OR(j_AND(j_AND((if j_T(big) then j_LT(1, tough(big)) else big), function() return (not (j_T(FOES[j_K(big.foe)].big) and j_LT(p.ammo, 5))) end), function() return T(big, "giant") end), function() return (if j_T(inc) then nil else L(j_OBJ({ t = "grab" }, { "t" }))) end), function() return (if (((j_T(big) and j_T(FOES[j_K(big.foe)].big)) and (#open == 1)) and j_LT(p.ammo, 3)) then L(j_OBJ({ t = "load" }, { "t" })) else nil) end), function() return T(open[1]) end), function() return L(j_OBJ({ t = "load" }, { "t" })) end), function() return bl end), function() return j_OBJ({ t = "load" }, { "t" }) end) end
RULES = j_OBJ({ lives = 3, maxAmmo = 6, giant = 3, fort = 2, storm = 11, secs = 15, power = 3, rage = 15 }, { "lives", "maxAmmo", "giant", "fort", "storm", "secs", "power", "rage" })
ITEMS = j_OBJ({ cocoa = j_OBJ({ name = "Hot cocoa", rar = "Common", w = 34 }, { "name", "rar", "w" }), pile = j_OBJ({ name = "Snowball pile", rar = "Common", w = 32 }, { "name", "rar", "w" }), mirror = j_OBJ({ name = "Ice mirror", rar = "Epic", w = 22 }, { "name", "rar", "w" }), blizzard = j_OBJ({ name = "Blizzard", rar = "Legendary", w = 12 }, { "name", "rar", "w" }) }, { "cocoa", "pile", "mirror", "blizzard" })
POWERS = j_CAT({ j_OBJ({ k = "slide", n = "Belly slide", s = "Slide", d = "Dodge everything this round and scoop up a snowball" }, { "k", "n", "s", "d" }), j_OBJ({ k = "patch", n = "Patch up", s = "Patch", d = "Get a life back" }, { "k", "n", "s", "d" }), j_OBJ({ k = "rush", n = "Antler rush", s = "Rush", d = "Charge a rival. Takes a life, even through a fort", aim = 1 }, { "k", "n", "s", "d", "aim" }), j_OBJ({ k = "steal", n = "Sticky fingers", s = "Steal", d = "Steal up to 3 snowballs from a rival", aim = 1 }, { "k", "n", "s", "d", "aim" }), j_OBJ({ k = "sleigh", n = "Sleigh Ride", s = "Sleigh", d = "Fly out of reach and drop coal on a rival for 2 lives. A fort takes one", aim = 1 }, { "k", "n", "s", "d", "aim" }), j_OBJ({ k = "boulder", n = "Boulder", s = "Boulder", d = "Throw a free giant snowball", aim = 1 }, { "k", "n", "s", "d", "aim" }), j_OBJ({ k = "double", n = "Sugar rush", s = "Double", d = "Throw two free snowballs at once", aim = 1 }, { "k", "n", "s", "d", "aim" }), j_OBJ({ k = "hammer", n = "Ice hammer", s = "Hammer", d = "Slam a rival for a life and freeze their move this round. A fort takes the hit, but breaks", aim = 1 }, { "k", "n", "s", "d", "aim" }), j_OBJ({ k = "wrath", n = "Naughty list", s = "List", d = "Hits every rival for a life. Blocking stops it. Heals you if it lands" }, { "k", "n", "s", "d" }), j_OBJ({ k = "decoy", n = "Decoy", s = "Decoy", d = "Nothing hits you this round. Throws at you hit another rival instead" }, { "k", "n", "s", "d" }), j_OBJ({ k = "none", n = "", s = "", d = "" }, { "k", "n", "s", "d" }), j_OBJ({ k = "eyes", n = "Night eyes", s = "Eyes", d = "See everyone's picks, then choose" }, { "k", "n", "s", "d" }), j_OBJ({ k = "edge", n = "Winter's Edge", s = "Edge", d = "Slash a rival for 2 lives. A fort takes one of them, but breaks", aim = 1 }, { "k", "n", "s", "d", "aim" }), j_OBJ({ k = "frenzy", n = "Feeding frenzy", s = "Frenzy", d = "Dive under the ice and bite a rival, then one more. A life each. Forts stop it", aim = 1 }, { "k", "n", "s", "d", "aim" }) }, j_M.from(j_OBJ({ length = 5 }, { "length" }), function()  return j_OBJ({ k = "none", n = "", s = "", d = "" }, { "k", "n", "s", "d" }) end), { j_OBJ({ k = "ride", n = "Midnight Ride", s = "Ride", d = "Ride down a rival for a life and take all their snowballs. A fort stops it", aim = 1 }, { "k", "n", "s", "d", "aim" }) }, j_M.from(j_OBJ({ length = 2 }, { "length" }), function()  return j_OBJ({ k = "none", n = "", s = "", d = "" }, { "k", "n", "s", "d" }) end), { j_OBJ({ k = "thunder", n = "Thunder Throw", s = "Thunder", d = "Hurl your axe at a rival for a life. Next round it strikes them again, then you catch it. It rests for 2 rounds before you can throw it again. A fort stops each hit", aim = 1 }, { "k", "n", "s", "d", "aim" }), j_OBJ({ k = "blast", n = "Double Barrel", s = "Shoot", d = "Fire a snowball for a life. If your target threw at you, it goes right through their snowball. Half the time the hit makes them bleed. Works twice, with a round of rest in between. Knock a rival out with it and you find a snowball", aim = 1 }, { "k", "n", "s", "d", "aim" }), j_OBJ({ k = "rage", n = "Rage", s = "Rage", d = "Roar and shake loose 2 snowballs. For the next 3 rounds every throw takes 2 lives, but a fort stops it and you can't block. Knock a rival out while you rage and you find a snowball" }, { "k", "n", "s", "d" }), j_OBJ({ k = "pounce", n = "Pounce", s = "Pounce", d = "Leap on a rival for a life. It takes 2 if they're reloading or going for the present. A fort stops it", aim = 1 }, { "k", "n", "s", "d", "aim" }), j_OBJ({ k = "antler", n = "Antler catch", s = "Catch", d = "Every snowball thrown at you this round lands in your antlers, and you keep it. You find one more on the way" }, { "k", "n", "s", "d" }) }, j_M.from(j_OBJ({ length = 10 }, { "length" }), function()  return j_OBJ({ k = "none", n = "", s = "", d = "" }, { "k", "n", "s", "d" }) end), { j_OBJ({ k = "impale", n = "Impale", s = "Impale", d = "Lunge at a rival with your trident for 2 lives. They kneel, so they can't attack you next round, and they take the next hit meant for you. A fort stops it, but breaks", aim = 1 }, { "k", "n", "s", "d", "aim" }) })
USES = j_OBJ({ [24] = 2 }, { 24 })
uses = function(c)  return (if j_T(USES[j_K(c)]) then USES[j_K(c)] else 1) end
PASSIVE = j_OBJ({ [5] = j_OBJ({ k = "miracle", n = "Christmas Miracle", d = "The first time you'd be buried, you survive with 1 life" }, { "k", "n", "d" }), [9] = j_OBJ({ k = "payback", n = "Payback", d = "Every life you lose gives you a snowball" }, { "k", "n", "d" }), [13] = j_OBJ({ k = "stand", n = "Last Stand", d = "At 1 life, your throws take 2 lives and Winter's Edge makes your rival bleed" }, { "k", "n", "d" }), [20] = j_OBJ({ k = "head", n = "Lose Your Head", d = "The first hit that would take 2 lives knocks your pumpkin off instead" }, { "k", "n", "d" }), [38] = j_OBJ({ k = "crown", n = "Broken Crown", d = "Each time you lose a life, your trident recharges and you can use Impale again" }, { "k", "n", "d" }), [23] = j_OBJ({ k = "storm", n = "Storm Charge", d = "Block a hit and your next snowball is charged with lightning. It takes 2 lives" }, { "k", "n", "d" }) }, { 5, 9, 13, 20, 38, 23 })
duel = function(m)  return (((not j_T(m.boss)) and (not j_T(m.story))) and (#m.players == 2)) end
DUEL = j_OBJ({ [24] = j_OBJ({ note = "He gets one shot, not two, and it never makes a rival bleed", pow = "Fire a snowball for a life. If your rival threw at you, it goes right through their snowball" }, { "note", "pow" }), [25] = j_OBJ({ note = "His roar finds 1 snowball, not 2. He rages for 2 rounds, not 3", pow = "Roar and shake loose a snowball. For the next 2 rounds every throw takes 2 lives, but a fort stops it and you can't block" }, { "note", "pow" }), [38] = j_OBJ({ note = "Impale takes 1 life, nobody takes hits for him, and his crown only gives it back once, at 1 life", pow = "Lunge at your rival with your trident for a life. They kneel, so they can't attack you next round. A fort stops it, but breaks", pas = "Once in 1v1: when you drop to 1 life, you can use Impale again" }, { "note", "pow", "pas" }), [23] = j_OBJ({ note = "He throws the axe once, and it only strikes once", pow = "Hurl your axe at your rival for a life. It comes home next round without striking again. A fort stops it", pas = "Block a hit and your next snowball takes 2 lives" }, { "note", "pow", "pas" }), [20] = j_OBJ({ note = "Lose Your Head doesn't work", pow = "Ride down your rival for a life and take all their snowballs. A fort stops it", pas = "Doesn't work in 1v1" }, { "note", "pow", "pas" }), [6] = j_OBJ({ note = "Boulder costs 1 snowball", pow = "Throw a giant snowball for 1 snowball" }, { "note", "pow" }), [7] = j_OBJ({ note = "Sugar rush costs 1 snowball", pow = "Throw two snowballs at once for the price of one" }, { "note", "pow" }), [5] = j_OBJ({ note = "Coal takes 1 life, and there's no Miracle", pow = "Fly out of reach and drop coal on your rival for a life. A fort stops it", pas = "Doesn't work in 1v1" }, { "note", "pow", "pas" }), [9] = j_OBJ({ note = "No heal, and Payback works once", pow = "Hits your rival for a life. Blocking stops it. No heal in 1v1", pas = "The first time you lose a life, you get a snowball. Works once in 1v1" }, { "note", "pow", "pas" }), [13] = j_OBJ({ note = "Winter's Edge takes 1 life, and the stronger throws cost 2 snowballs", pow = "Slash your rival for a life. A fort stops it, but breaks", pas = "At 1 life, throws that land take 2 lives and cost 2 snowballs, and Winter's Edge makes your rival bleed" }, { "note", "pow", "pas" }) }, { 24, 25, 38, 23, 20, 6, 7, 5, 9, 13 })
RAIDK = j_OBJ({ [13] = j_OBJ({ note = "Winter's Edge does 2 damage, or 3 while he's at 1 life. Bosses don't bleed", pow = "Slash the boss for 2 damage, or 3 if you're at 1 life", pas = "At 1 life, your throws do 2 damage and Winter's Edge does 3" }, { "note", "pow", "pas" }), [24] = j_OBJ({ note = "Each shot does 1 damage. He gets both, but bosses don't bleed", pow = "Fire a snowball at the boss for 1 damage. Works twice, with a round of rest in between" }, { "note", "pow" }), [25] = j_OBJ({ note = "His throws do 2 damage while he rages, and he can still block", pow = "Roar and shake loose 2 snowballs. For the next 3 rounds your throws do 2 damage" }, { "note", "pow" }), [26] = j_OBJ({ note = "Pounce does 1 damage", pow = "Leap on the boss for 1 damage" }, { "note", "pow" }), [27] = j_OBJ({ note = "Nothing the boss does can hit him that round, and he finds 2 snowballs", pow = "Nothing hits you this round, and you find 2 snowballs" }, { "note", "pow" }), [38] = j_OBJ({ note = "Impale does 2 damage. Bosses kneel to nobody, but every time you lose a life you also find a snowball", pow = "Lunge at the boss with your trident for 2 damage", pas = "Each time you lose a life, you can use Impale again and you find a snowball" }, { "note", "pow", "pas" }), [23] = j_OBJ({ note = "He throws the axe once. It does 1 damage, then 1 more next round", pow = "Hurl your axe at the boss for 1 damage. Next round it strikes for 1 more" }, { "note", "pow" }), [20] = j_OBJ({ note = "Midnight Ride does 1 damage and finds you 2 snowballs, since a boss has none to take", pow = "Ride down the boss for 1 damage and pick up 2 snowballs" }, { "note", "pow" }), [5] = j_OBJ({ note = "Coal does 1 damage, and the teammate with the fewest snowballs gets one", pow = "Fly out of reach, drop coal on the boss, and a snowball for whoever needs it most", pas = "The first time you'd be buried, you survive with 1 life. Works once" }, { "note", "pow", "pas" }), [12] = j_OBJ({ tip = "Your team sees the boss's move", note = "The whole team sees his move and who he's after, then everyone can change their pick. In team battles your teammates see every pick too" }, { "tip", "note" }) }, { 13, 24, 25, 26, 27, 38, 23, 20, 5, 12 })
FREE = { 0, 1, 2, 3, 4, 5, 6, 7, 9, 11, 13, 25, 26, 23, 24 }
ORDER = { 0, 1, 2, 3, 7, 9, 11, 25, 26, 5, 6, 13, 23, 24, 12, 19, 4, 22, 37, 8 }
BOTC = j_M.filter(FREE, function(c)  return (c ~= 4) end)
TEAMS = { "Red", "Blue", "Gold", "Green" }
DIFF = { "Easy", "Normal", "Nightmare" }
newPlayer = function(id, name, char, bot, team)  return j_OBJ({ id = id, name = name, char = char, team = (if j_T(team) then team else 0), dug = false, bot = (not (not j_T(bot))), hp = RULES.lives, ammo = 1, fort = RULES.fort, item = nil, pow = uses(char), frozen = false, alive = true, hits = 0, kos = 0, blocks = 0, taken = 0, out = 0, grudge = {} }, { "id", "name", "char", "team", "dug", "bot", "hp", "ammo", "fort", "item", "pow", "frozen", "alive", "hits", "kos", "blocks", "taken", "out", "grudge" }) end
PARTY = 5
BHP = { 43, 44, 37 }
DHP = { 44, 42, 40 }
RAID = j_OBJ({ krampus = j_OBJ({ n = "Krampus", hp = BHP }, { "n", "hp" }), dragon = j_OBJ({ n = "Frostfang", hp = DHP }, { "n", "hp" }) }, { "krampus", "dragon" })
isFoe = function(m, p, q)  return ((p ~= q) and ((not j_T(m.teams)) or (p.team ~= q.team))) end
canDig = function(m, p, q)  return (if j_T((if j_T((if j_T((if j_T((if j_T(m.teams) then (not j_T(m.storm)) else m.teams)) then (q ~= p) else (if j_T(m.teams) then (not j_T(m.storm)) else m.teams))) then (q.team == p.team) else (if j_T((if j_T(m.teams) then (not j_T(m.storm)) else m.teams)) then (q ~= p) else (if j_T(m.teams) then (not j_T(m.storm)) else m.teams)))) then (not j_T(q.alive)) else (if j_T((if j_T((if j_T(m.teams) then (not j_T(m.storm)) else m.teams)) then (q ~= p) else (if j_T(m.teams) then (not j_T(m.storm)) else m.teams))) then (q.team == p.team) else (if j_T((if j_T(m.teams) then (not j_T(m.storm)) else m.teams)) then (q ~= p) else (if j_T(m.teams) then (not j_T(m.storm)) else m.teams))))) then (not j_T(q.dug)) else (if j_T((if j_T((if j_T((if j_T(m.teams) then (not j_T(m.storm)) else m.teams)) then (q ~= p) else (if j_T(m.teams) then (not j_T(m.storm)) else m.teams))) then (q.team == p.team) else (if j_T((if j_T(m.teams) then (not j_T(m.storm)) else m.teams)) then (q ~= p) else (if j_T(m.teams) then (not j_T(m.storm)) else m.teams)))) then (not j_T(q.alive)) else (if j_T((if j_T((if j_T(m.teams) then (not j_T(m.storm)) else m.teams)) then (q ~= p) else (if j_T(m.teams) then (not j_T(m.storm)) else m.teams))) then (q.team == p.team) else (if j_T((if j_T(m.teams) then (not j_T(m.storm)) else m.teams)) then (q ~= p) else (if j_T(m.teams) then (not j_T(m.storm)) else m.teams))))) end
bossOf = function(m)  return (if j_T(m.boss) then j_M.find(m.players, function(p)  return p.boss end) else nil) end
openB = function(m)  return (if j_T(m.intent) then j_M.includes({ "rest", "stun", "crash" }, m.intent.k) else m.intent) end
DCLUE = j_OBJ({ icicle = 0, beam = 0, tail = 1, armor = 2, rest = 2, fly = 3, dive = 3, crash = 3, stun = 3 }, { "icicle", "beam", "tail", "armor", "rest", "fly", "dive", "crash", "stun" })
CLUE = j_OBJ({ swipe = 0, boulder = 0, slam = 1, frost = 1, rest = 2, guard = 2, feast = 2, stun = 3 }, { "swipe", "boulder", "slam", "frost", "rest", "guard", "feast", "stun" })
price = function(m, p)  return (if (j_T(duel(m)) and ((p.char == 5) or (p.char == 6))) then 1 else 0) end
AXE_REST = 2
RAGE_N = function(m)  return (if j_T(duel(m)) then 2 else 3) end
GUN_CUT = 0.5
ROAR = function(m)  return (if j_T(duel(m)) then 1 else 2) end
raging = function(m, p)  return (((((not (not j_T(p))) and (not j_T(p.boss))) and (not j_T(p.foe))) and j_LT(p.rgS, m.round)) and j_LE(m.round, (p.rgS + RAGE_N(m)))) end
powerOk = function(m, p)  return j_AND((((j_LT(0, p.pow) and (not j_LE(m.round, p.cool))) and (not j_T(raging(m, p)))) and (if j_T(m.story) then m.story else j_LE((RULES.power - (if (p.char == 8) then 1 else 0)), m.round))), function() return (not ((p.char == 1) and j_LE(RULES.lives, p.hp))) end) end
COAL = function(m, q)  return (if ((j_T(duel(m)) or j_T(m.boss)) or (j_T(q) and (q.char == 8))) then 1 else 2) end
EDGE = function(m)  return (if j_T(duel(m)) then 1 else 2) end
hasHead = function(p)  return ((((not j_T(p.boss)) and (not j_T(p.headless))) and (not (not j_T(PASSIVE[j_K(p.char)])))) and (PASSIVE[j_K(p.char)].k == "head")) end
fierce = function(m, p)  return ((((not j_T(p.boss)) and (not (not j_T(PASSIVE[j_K(p.char)])))) and (PASSIVE[j_K(p.char)].k == "stand")) and (p.hp == 1)) end
usesEyes = function(m, p, a)  return (((((((not j_T(m.story)) and (not (not j_T(a)))) and (not (not j_T(POWERS[j_K(p.char)])))) and (POWERS[j_K(p.char)].k == "eyes")) and ((a.t == "power") or (not (not j_T(a.eyes))))) and (not j_T(p.frozen))) and powerOk(m, p)) end
RQ = j_OBJ({ krampus = { 0.59, 0.86, 0.9 }, dragon = { 0.53, 0.85, 0.91 } }, { "krampus", "dragon" })
crew = function(m, p, L)  return j_AND((if j_T((if j_T((if j_T((if j_T(p.alive) then (not j_T(p.boss)) else p.alive)) then (not j_T(p.foe)) else (if j_T(p.alive) then (not j_T(p.boss)) else p.alive))) then (not j_T(p.frozen)) else (if j_T((if j_T(p.alive) then (not j_T(p.boss)) else p.alive)) then (not j_T(p.foe)) else (if j_T(p.alive) then (not j_T(p.boss)) else p.alive)))) then (not j_M.includes(L, p)) else (if j_T((if j_T((if j_T(p.alive) then (not j_T(p.boss)) else p.alive)) then (not j_T(p.foe)) else (if j_T(p.alive) then (not j_T(p.boss)) else p.alive))) then (not j_T(p.frozen)) else (if j_T((if j_T(p.alive) then (not j_T(p.boss)) else p.alive)) then (not j_T(p.foe)) else (if j_T(p.alive) then (not j_T(p.boss)) else p.alive)))), function() return (if j_T(m.boss) then m.boss else (if j_T((if j_T(m.teams) then (not j_T(m.story)) else m.teams)) then j_M.some(L, function(o)  return (o.team == p.team) end) else (if j_T(m.teams) then (not j_T(m.story)) else m.teams))) end) end
AXE_W = 3
FOES = j_OBJ({ twig = j_OBJ({ c = 14, n = "Twig", hp = 1, seq = { "load", "throw" }, d = "Packs a snowball, then throws it", tip = "Knock him over before he throws" }, { "c", "n", "hp", "seq", "d", "tip" }), crow = j_OBJ({ c = 15, n = "Crow", hp = 1, seq = { "circle", "swoop" }, d = "Circles too high to hit, then dives and steals a snowball. If you have none, it pecks you for a life", tip = "Reload while it circles. Hit it or block when it dives" }, { "c", "n", "hp", "seq", "d", "tip" }), ghost = j_OBJ({ c = 16, n = "Ghost", hp = 2, seq = { "load", "fade", "throw" }, d = "Fades out every third round, and nothing can touch it", tip = "Hit it when it's solid" }, { "c", "n", "hp", "seq", "d", "tip" }), pump = j_OBJ({ c = 17, n = "Pumpkin", hp = 3, seq = { "nap", "wind", "giant" }, brk = 1, d = "Winds up, then throws a giant snowball for 2 lives", tip = "Hit him while he winds up and he drops it" }, { "c", "n", "hp", "seq", "brk", "d", "tip" }), straw = j_OBJ({ c = 18, n = "Strawjack", hp = 7, seq = { "fork", "rest", "call", "wind", "giant", "rest" }, mad = { "fork", "call", "rest", "fork", "wind", "giant", "rest" }, brk = 2, big = true, d = "Swings his pitchfork, calls crows and throws giants", tip = "Save your giants for when he's worn out" }, { "c", "n", "hp", "seq", "mad", "brk", "big", "d", "tip" }), stump = j_OBJ({ c = 20, n = "Stump", hp = 1, wall = 1, seq = { "load", "throw", "build" }, d = "Hides behind a wall. The first hit only breaks it", tip = "Break the wall, then hit him before he builds it again" }, { "c", "n", "hp", "wall", "seq", "d", "tip" }), hound = j_OBJ({ c = 27, n = "Hound", hp = 1, seq = { "prowl", "prowl", "bite" }, d = "Prowls around you, then bites. It takes 2 lives if you're reloading or going for the present", tip = "Never reload while it bites" }, { "c", "n", "hp", "seq", "d", "tip" }), wisp = j_OBJ({ c = 28, n = "Frost Wisp", hp = 2, seq = { "load", "frost", "throw" }, d = "Breathes frost and freezes you, so you lose your next turn", tip = "Hit her while she breathes in, or block it" }, { "c", "n", "hp", "seq", "d", "tip" }), rider = j_OBJ({ c = 19, n = "Headless Horseman", hp = 6, pk = 2, call = "hound", seqs = { { "charge", "rest0", "lob", "rest0" }, { "charge", "lob", "rest0", "call" }, { "charge", "lob", "charge", "rest0" } }, seq = { "charge" }, big = true, d = "His burning pumpkin takes every hit until you knock it off. Then he can be hurt, until he finds a new one", tip = "Knock the pumpkin off, then hit him with everything you have" }, { "c", "n", "hp", "pk", "call", "seqs", "seq", "big", "d", "tip" }), serv = j_OBJ({ c = 29, n = "Servant", hp = 1, seq = { "pray", "load", "throw" }, d = "Kneels and prays. If nobody hits him, another enemy gets a life back", tip = "Knock him out before you fight the rest" }, { "c", "n", "hp", "seq", "d", "tip" }), guard = j_OBJ({ c = 30, n = "Shieldbearer", hp = 2, seq = { "shield", "load", "throw" }, d = "Hides behind his shield. Snowballs bounce off it", tip = "Wait until the shield is down, or use a giant" }, { "c", "n", "hp", "seq", "d", "tip" }), bow = j_OBJ({ c = 31, n = "Crossbow", hp = 1, seq = { "load", "draw", "bolt" }, brk = 1, d = "Takes aim, then fires a bolt that goes right through a fort", tip = "Hit him while he aims and he misses" }, { "c", "n", "hp", "seq", "brk", "d", "tip" }), garg = j_OBJ({ c = 32, n = "Gargoyle", hp = 2, seq = { "stone", "dive" }, d = "Turns to stone, and nothing can hurt it. Then it dives, takes a life and breaks your fort", tip = "Reload while it's stone. Hit it as it dives" }, { "c", "n", "hp", "seq", "d", "tip" }), armor = j_OBJ({ c = 33, n = "Empty Armor", hp = 2, seq = { "load", "throw" }, d = "Falls to pieces when you beat it, then puts itself back together", tip = "Hit the pile before it gets up" }, { "c", "n", "hp", "seq", "d", "tip" }), jest = j_OBJ({ c = 34, n = "Jester", hp = 2, seq = { "load", "mock", "two" }, d = "Mocks you, and anything you throw at him comes right back. Then he throws two snowballs", tip = "Leave him alone while he mocks you" }, { "c", "n", "hp", "seq", "d", "tip" }), gate = j_OBJ({ c = 35, n = "The Gatekeeper", hp = 8, seq = { "shield", "lash", "chain", "rest" }, mad = { "lash", "chain", "shield", "lash", "rest" }, big = true, d = "Hides behind his gate, swings his halberd and drags you in with a chain", tip = "A fort won't stop the chain. Hit him and he lets go" }, { "c", "n", "hp", "seq", "mad", "big", "d", "tip" }), thorn = j_OBJ({ c = 36, n = "The Thorn Queen", hp = 6, seq = { "lash", "roots", "bloom", "call", "rest" }, mad = { "roots", "lash", "bloom", "lash", "rest" }, big = true, call = "serv", d = "Whips you with vines, sends up roots and heals when she blooms", tip = "Never let her bloom in peace" }, { "c", "n", "hp", "seq", "mad", "big", "call", "d", "tip" }), king = j_OBJ({ c = 37, n = "The Corrupt King", hp = 8, seq = { "storm", "decree", "impale", "rest", "call" }, mad = { "decree", "impale", "storm", "impale", "rest" }, big = true, call = "guard", d = "Calls red lightning, makes you kneel and lunges at you with his trident", tip = "Hit him during his decree and you won't have to kneel. Block when he lunges" }, { "c", "n", "hp", "seq", "mad", "big", "call", "d", "tip" }), hollow = j_OBJ({ c = 21, n = "Old Hollow", hp = 8, seq = { "shake", "roots", "gulp", "spit", "rest" }, mad = { "roots", "shake", "gulp", "spit", "rest" }, big = true, d = "Shakes down snow, sends up roots and swallows your snowballs", tip = "Block when he breathes in, and he chokes" }, { "c", "n", "hp", "seq", "mad", "big", "d", "tip" }) }, { "twig", "crow", "ghost", "pump", "straw", "stump", "hound", "wisp", "rider", "serv", "guard", "bow", "garg", "armor", "jest", "gate", "thorn", "king", "hollow" })
LIVES3 = RULES.lives
WORLDS = { j_OBJ({ k = "woods", n = "The Hollow Woods", s = 15, stages = { j_OBJ({ n = "Lights out", w = { { "twig" }, { "twig", "twig" } } }, { "n", "w" }), j_OBJ({ n = "Black feathers", w = { { "crow", "twig" }, { "crow", "twig" } } }, { "n", "w" }), j_OBJ({ n = "A cold spot", w = { { "ghost" }, { "ghost", "twig" } } }, { "n", "w" }), j_OBJ({ n = "The pumpkin patch", w = { { "pump" }, { "crow", "pump" } } }, { "n", "w" }), j_OBJ({ n = "Strawjack", w = { { "twig" }, { "straw" } }, mini = "straw" }, { "n", "w", "mini" }), j_OBJ({ n = "No way back", w = { { "stump" }, { "stump", "twig" } } }, { "n", "w" }), j_OBJ({ n = "Cold company", w = { { "crow", "stump" }, { "ghost", "twig" } } }, { "n", "w" }), j_OBJ({ n = "Something rotten", w = { { "twig", "pump" }, { "stump", "crow" } } }, { "n", "w" }), j_OBJ({ n = "Eyes everywhere", w = { { "crow", "crow" }, { "twig", "stump" }, { "ghost", "pump" } } }, { "n", "w" }), j_OBJ({ n = "Old Hollow", w = { { "twig" }, { "hollow" } }, mini = "hollow" }, { "n", "w", "mini" }), j_OBJ({ n = "The heart of the woods", w = { { "hound", "twig" }, { "hound", "ghost" } } }, { "n", "w" }), j_OBJ({ n = "Cold breath", w = { { "wisp", "twig" }, { "wisp", "crow" } } }, { "n", "w" }), j_OBJ({ n = "The pack", w = { { "hound", "crow" }, { "hound", "hound" }, { "stump", "wisp" } } }, { "n", "w" }), j_OBJ({ n = "Hoofprints", w = { { "ghost", "hound" }, { "wisp", "twig" }, { "pump", "hound" } } }, { "n", "w" }), j_OBJ({ n = "The Headless Horseman", w = { { "hound" }, { "rider" } }, mini = "rider", boss = 1 }, { "n", "w", "mini", "boss" }) }, road = j_OBJ({ n = "The Hollow Road", pool = j_OBJ({ twig = 1, crow = 2, stump = 2, ghost = 2.5, hound = 2, wisp = 2.5, pump = 3 }, { "twig", "crow", "stump", "ghost", "hound", "wisp", "pump" }), budget = { 2.5, 4.5, 5.5 } }, { "n", "pool", "budget" }) }, { "k", "n", "s", "stages", "road" }), j_OBJ({ k = "kingdom", n = "The Fallen Kingdom", s = 15, need = 15, stages = { j_OBJ({ n = "The broken gate", w = { { "serv", "serv" }, { "guard", "serv" } } }, { "n", "w" }), j_OBJ({ n = "Shields up", w = { { "guard", "serv" }, { "guard", "guard" } } }, { "n", "w" }), j_OBJ({ n = "Arrow slits", w = { { "bow", "serv" }, { "bow", "guard" } } }, { "n", "w" }), j_OBJ({ n = "Hold the line", w = { { "serv", "guard" }, { "bow", "guard" }, { "serv", "bow" } } }, { "n", "w" }), j_OBJ({ n = "The Gatekeeper", w = { { "bow" }, { "gate" } }, mini = "gate" }, { "n", "w", "mini" }), j_OBJ({ n = "Stone faces", w = { { "garg", "serv" }, { "garg", "bow" } } }, { "n", "w" }), j_OBJ({ n = "Nobody home", w = { { "armor", "serv" }, { "armor", "bow" } } }, { "n", "w" }), j_OBJ({ n = "The last laugh", w = { { "jest" }, { "jest", "guard" } } }, { "n", "w" }), j_OBJ({ n = "The great hall", w = { { "garg", "serv" }, { "armor", "guard" }, { "jest" } } }, { "n", "w" }), j_OBJ({ n = "The Thorn Queen", w = { { "serv" }, { "thorn" } }, mini = "thorn" }, { "n", "w", "mini" }), j_OBJ({ n = "Up the stairs", w = { { "garg", "bow" }, { "armor", "guard" } } }, { "n", "w" }), j_OBJ({ n = "Fools and knights", w = { { "jest", "serv" }, { "armor", "bow" } } }, { "n", "w" }), j_OBJ({ n = "The royal guard", w = { { "guard", "bow" }, { "garg", "jest" }, { "armor" } } }, { "n", "w" }), j_OBJ({ n = "Kneel", w = { { "serv", "armor" }, { "garg", "bow" }, { "jest", "guard" } } }, { "n", "w" }), j_OBJ({ n = "The Corrupt King", w = { { "guard" }, { "king" } }, mini = "king", boss = 1 }, { "n", "w", "mini", "boss" }) } }, { "k", "n", "s", "need", "stages" }) }
stageOf = function(w, s)  return (if (s == "road") then WORLDS[j_K(w)].road else WORLDS[j_K(w)].stages[j_K(s)]) end
BOONS = j_OBJ({ heal = j_OBJ({ n = "Warm up", d = "Get a life back" }, { "n", "d" }), balls = j_OBJ({ n = "Stock up", d = "3 more snowballs" }, { "n", "d" }), power = j_OBJ({ n = "Recharge", d = "Use your power again" }, { "n", "d" }) }, { "heal", "balls", "power" })
boonOk = function(m, k)  local p
p = j_M.find(m.players, function(p)  return (not j_T(p.foe)) end)
return (if (k == "heal") then j_LT(p.hp, LIVES3) else (if (k == "balls") then j_LT(p.ammo, RULES.maxAmmo) else (not j_T(p.pow)))) end
EVN = j_OBJ({ charge = "ride", storm = "doom" }, { "charge", "storm" })
AT = { "throw", "giant", "swoop", "fork", "shake", "roots", "gulp", "bite", "frost", "charge", "bolt", "dive", "chain", "lash", "storm", "impale", "decree" }
return { roadWaves = roadWaves, stageOf = stageOf, uses = uses, USES = USES, raging = raging, RAGE_N = RAGE_N, hasHead = hasHead, crew = crew, FOES = FOES, WORLDS = WORLDS, BOONS = BOONS, boonOk = boonOk, newStory = newStory, nextWave = nextWave, storyMove = storyMove, fierce = fierce, price = price, BOTC = BOTC, COAL = COAL, scout = scout, PARTY = PARTY, RQ = RQ, raidMove = raidMove, peekMove = peekMove, usesEyes = usesEyes, CLUE = CLUE, DCLUE = DCLUE, BHP = BHP, DHP = DHP, RAID = RAID, RULES = RULES, ITEMS = ITEMS, POWERS = POWERS, PASSIVE = PASSIVE, DUEL = DUEL, RAIDK = RAIDK, duel = duel, FREE = FREE, ORDER = ORDER, TEAMS = TEAMS, newMatch = newMatch, startRound = startRound, resolve = resolve, botMove = botMove, legal = legal }
