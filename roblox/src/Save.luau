-- each player's progress. Kept by Roblox between visits. In Studio, before the game is published, it only lasts for the test
local DS = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local Goals = require(game:GetService("ReplicatedStorage").Shared.Goals)
local M = {}
local all, store = {}, nil
pcall(function()
	store = DS:GetDataStore("SnowballRoyale")
end)
local function today()
	return os.time() // 86400
end
local function try(fn)
	for i = 1, 3 do
		local ok, v = pcall(fn)
		if ok then
			return true, v
		end
		task.wait(i)
	end
	return false, nil
end
-- fills in anything that's missing, and brings new goals on a new day
local function fresh(d, player)
	for k, v in { xp = 0, wins = 0, games = 0, streak = 0, best = 0, ball = 1, day = 0, last = 0 } do
		if type(d[k]) ~= "number" then
			d[k] = v
		end
	end
	if d.day ~= today() or type(d.quests) ~= "table" then
		d.day, d.quests = today(), Goals.daily(player.UserId, today())
	end
	return d
end
function M.get(player)
	local p = all[player]
	if not p then
		p = { ready = false, keep = false, d = fresh({}, player) }
		all[player] = p
		task.spawn(function()
			local ok, v = false, nil
			if store then
				ok, v = try(function()
					return store:GetAsync("p" .. player.UserId)
				end)
			end
			-- if it couldn't be read, never write over it
			p.keep = ok
			if type(v) == "table" then
				p.d = v
			end
			p.ready = true
		end)
	end
	local t0 = os.clock()
	while not p.ready and os.clock() - t0 < 8 do
		task.wait(0.05)
	end
	return fresh(p.d, player)
end
function M.save(player)
	local p = all[player]
	if p and p.keep and p.ready then
		try(function()
			store:SetAsync("p" .. player.UserId, p.d, { player.UserId })
		end)
	end
end
function M.first(d)
	local yes = d.last ~= today()
	d.last = today()
	return yes
end
Players.PlayerRemoving:Connect(function(player)
	M.save(player)
	all[player] = nil
end)
game:BindToClose(function()
	local n = 0
	for player in all do
		n += 1
		task.spawn(function()
			M.save(player)
			n -= 1
		end)
	end
	local t0 = os.clock()
	while n > 0 and os.clock() - t0 < 20 do
		task.wait(0.1)
	end
end)
return M
