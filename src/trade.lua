-- Keeps a record for every own island: what came into stock or left it beyond production and consumption, by ship, trade
-- or construction. Those move many tons at once. The figures of production and consumption are never exact (goods still on
-- the way from a new building, stores inside buildings filling up), so what only creeps away from them is not counted.
-- Of what left, the costs of new buildings are construction, and what no own ship took on board is a sale: both happen
-- once and are kept apart from the ships. Do not read an island's PassiveTrade for sales: that crashed the game.
-- Read-only: nothing in the game is changed.
local T = {}
local STEP, SPAN, LEAST = 30000, 30 * 60000, 10 * 60000     -- game time between two entries, longest and shortest time to compare
local SLICE = 250                   -- buildings looked at per tick; all at once would be a visible hitch in a large game
local WATCH, HOLD = 10, 12          -- ticks between two looks at the ships, cargo slots of a ship
local goods, listed = {}, {}
for g in string.gmatch("@GOODS@", "%d+") do goods[#goods + 1] = tonumber(g) listed[tonumber(g)] = true end

local costs = {}
for guid, list in string.gmatch("@COSTS@", "(%d+):([^;]+)") do
    local c = {}
    for g, n in string.gmatch(list, "(%d+)=([%d.]+)") do c[tonumber(g)] = tonumber(n) end
    costs[tonumber(guid)] = c
end

-- goods of other mods, listed by the patch in assets.xml, and what the buildings of other mods cost
local learned = false
local function learn()
    for _, p in pairs(Static.Factory.GetInputs(@MORE@)) do
        local g = p.Product.Guid
        learned = true
        if not listed[g] then goods[#goods + 1] = g listed[g] = true end
    end
    local again = true
    while again do                  -- goods derived from others
        again = false
        for _, p in pairs(Static.Factory.GetInputs(@HEIRS@)) do
            local g = p.Product.Guid
            if listed[p.Amount] and not listed[g] then goods[#goods + 1] = g listed[g] = true again = true end
        end
    end
end
local function price(guid)
    if costs[guid] == nil then
        local c = {}
        pcall(function()
            for _, p in pairs(ToolOneHelper:GetBuildCost(guid).Costs) do
                if listed[p.ProductGUID] and p.Amount > 0 then c[p.ProductGUID] = p.Amount end
            end
        end)
        costs[guid] = next(c) and c or false
    end
    return costs[guid]
end

local records, lists, houses, built, scan, due, queue = {}, {}, {}, {}, nil, 0, {}
local cargo, loaded, ticks = {}, {}, 0   -- what each own ship carries; what they took on at each island since its last entry

local function try(f) local ok, v = pcall(f) if ok then return v end return nil end
local function clock() return try(function() return tonumber(tostring(GameClock.CorporationTime)) end) or tonumber(tostring(GameClock.PlayTime)) end

local function count(t, id, guid)
    t[id] = t[id] or {}
    t[id][guid] = (t[id][guid] or 0) + 1
end

-- one part of the way through all buildings: which island has which factories, houses and buildings that cost goods
local function look()
    if scan == nil then
        if not learned then pcall(learn) end
        local owner = Participants.GetCurrentParticipantGUID
        scan = { at = 1, lists = {}, houses = {}, built = {}, all = {} }
        for _, o in pairs(Scripts:GetObjectGroupByProperty(Properties.Factory7, owner)) do scan.all[#scan.all + 1] = o end
        scan.factories = #scan.all
        for _, o in pairs(Scripts:GetObjectGroupByProperty(Properties.Residence7, owner)) do scan.all[#scan.all + 1] = o end
        scan.dwellings = #scan.all
        for _, o in pairs(Scripts:GetObjectGroupByProperty(Properties.Building, owner)) do scan.all[#scan.all + 1] = o end
    end
    local last = math.min(scan.at + SLICE - 1, #scan.all)
    for i = scan.at, last do
        pcall(function()            -- it may have been torn down since
            local o = scan.all[i]
            local id = tostring(o.Area.ID)
            if i <= scan.factories then
                scan.lists[id] = scan.lists[id] or {}
                table.insert(scan.lists[id], o)
            elseif i <= scan.dwellings then
                if not o.IsBlueprint and not o.Residence.IsAbandoned and not (try(function() return o.Health.IsRuinStateActive end) == true) then
                    count(scan.houses, id, o.GUID)
                end
            elseif not o.IsBlueprint and price(o.GUID) then
                count(scan.built, id, o.GUID)
            end
        end)
    end
    scan.at = last + 1
    if scan.at <= #scan.all then return false end
    lists, houses, built, scan = scan.lists, scan.houses, scan.built, nil
    return true
end

-- goods that the buildings cost which are there now and were not before
local function placed(before, now)
    local goods = {}
    for guid, n in pairs(now) do
        local more = n - (before[guid] or 0)
        if more > 0 then
            for g, amount in pairs(costs[guid]) do goods[g] = (goods[g] or 0) + amount * more end
        end
    end
    return goods
end

local function posts()
    local found = {}
    for _, a in pairs(Participants.ControlledAreaList) do
        pcall(function()
            if not a.IsOwnedByCurrentParticipant then return end
            local post = Scripts:GetObject(a.KontorID)
            found[#found + 1] = { id = tostring(a.ID), session = post.SessionGuid, x = post.Position2D.x, y = post.Position2D.y }
        end)
    end
    return found
end

-- the island of the trading post nearest to a ship: a ship has no island of its own
local function harbour(ship, all)
    local found, best
    for _, p in ipairs(all) do
        if p.session == ship.SessionGuid then
            local x, y = ship.Position2D.x - p.x, ship.Position2D.y - p.y
            if best == nil or x * x + y * y < best then found, best = p.id, x * x + y * y end
        end
    end
    return found
end

-- what own ships have taken on board since the last look, credited to the island they are at
local function board()
    local all = posts()
    for _, o in pairs(Scripts:GetObjectGroupByProperty(Properties.TradeRouteVehicle, Participants.GetCurrentParticipantGUID)) do
        pcall(function()
            local key, now = tostring(o.ID), {}
            for i = 0, HOLD - 1 do
                local g = try(function() return o.ItemContainer:GetStackGUID(i) end)
                if g and listed[g] then now[g] = (now[g] or 0) + (try(function() return o.ItemContainer:GetStackSize(i) end) or 0) end
            end
            local before, island = cargo[key], harbour(o, all)
            cargo[key] = now
            if before == nil or island == nil then return end
            for g, n in pairs(now) do
                local more = n - (before[g] or 0)
                if more > 0 then
                    loaded[island] = loaded[island] or {}
                    loaded[island][g] = (loaded[island][g] or 0) + more
                end
            end
        end)
    end
end

local function note(area)
    local id, now = tostring(area.ID), clock()
    if lists[id] == nil and houses[id] == nil and built[id] == nil then return end     -- nothing known about that island
    local r = records[id]
    if r == nil or now < r.time or now - r.time > 10 * STEP then r = { known = {} } records[id] = r end       -- another save, or a long gap
    local c = WBC(area, lists[id] or {}, houses[id] or {})
    local new = r.buildings and placed(r.buildings, built[id] or {}) or {}
    r.buildings = built[id] or {}
    for _, g in ipairs(goods) do
        local stock, flow = tonumber(try(function() return area.Economy:GetStorageAmount(g) end)) or 0, c.flow[g] or 0
        if stock > 0 or r.known[g] or flow ~= 0 then
            local k = r.known[g] or { stock = r.time and 0 or stock, flow = 0, extra = 0, built = 0, sold = 0 }  -- not known so far: there was none
            -- with a full storage producers stop some time before their figures say so
            local full = (c.genMax[g] or 0) > 0 and stock >= 0.95 * (tonumber(try(function() return area.Economy:GetStorageCapacity(g) end)) or 0)
            if r.time and not (full and k.full) then
                local minutes = (now - r.time) / 60000
                local moved = stock - k.stock - (k.flow + flow) / 2 * minutes
                -- more than rounding and everything the buildings here make or use in that time
                local out = 0
                if math.abs(moved) >= 2 + ((c.gen[g] or 0) + (c.con[g] or 0)) * minutes then
                    k.extra, out = k.extra + moved, math.max(0, -moved)
                end
                -- building costs first; a building may also be seen a moment after its goods left
                local cost = new[g] or 0
                local open = cost + (k.owed or 0)
                local used = math.min(out, open)
                local late = math.min(k.loose or 0, open - used)
                k.built, k.owed = k.built + used + late, math.min(cost, open - used - late)
                -- the rest went to own ships as far as they took it on, else to a trader
                local free = out - used
                local sale = free - math.min(free, loaded[id] and loaded[id][g] or 0)
                k.sold = k.sold + sale - math.min(late, k.unshipped or 0)     -- a late building was no sale after all
                k.loose, k.unshipped = free, sale
            end
            k.stock, k.flow, k.full = stock, flow, full
            r.known[g] = k
        end
    end
    r.time, loaded[id] = now, nil
    local entry = { time = now, ship = {}, built = {}, sold = {} }
    for g, k in pairs(r.known) do
        entry.ship[g], entry.built[g], entry.sold[g] = k.extra + k.built + k.sold, k.built, k.sold
    end
    r[#r + 1] = entry
    while now - r[1].time > SPAN + STEP / 2 do table.remove(r, 1) end
end

-- tons per minute that ships brought (negative: took), nil as long as the record is too short;
-- then the tons that went into new buildings and the tons sold, both within the record
function T.rate(id, g)
    local r = records[id]
    if r == nil or #r < 2 or not listed[g] or clock() - r.time > 4 * STEP or clock() < r.time then return nil end
    local first, last = r[1], r[#r]
    local span = last.time - first.time
    local function over(kind) return (last[kind][g] or 0) - (first[kind][g] or 0) end
    local ship = span >= LEAST and over("ship") / span * 60000 or nil
    return ship, over("built"), over("sold")
end

local function step()
    ticks = ticks + 1
    if #queue > 0 then board() note(table.remove(queue)) return end   -- the ships first: what left, they may hold by now
    if ticks % WATCH == 0 then board() end
    local now = clock()
    if scan == nil and now >= due - STEP and now < due then return end
    if look() then
        due = now + STEP
        for _, a in pairs(Participants.ControlledAreaList) do if a.IsOwnedByCurrentParticipant then queue[#queue + 1] = a end end
    end
end

function T.Load()
    records, lists, houses, built, scan, due, queue, cargo, loaded = {}, {}, {}, {}, nil, 0, {}, {}, {}
end
local failed = 0
function T.Tick()
    if try(function() return GameSession.SessionGUID end) == nil then return end
    local ok, err = pcall(step)
    if not ok then
        scan, queue = nil, {}
        if failed < 5 then failed = failed + 1 system.log("QOLSTATS error " .. tostring(err)) end
    end
end
return T
