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
