-- Keeps a record for every own island: what is in stock beyond the production and consumption the mod knows about.
-- What this changes by came in or went out by ship, trade or construction. The game itself only offers a whole number per minute.
-- Read-only: nothing in the game is changed.
local T = {}
local STEP, SPAN, LEAST = 30000, 30 * 60000, 10 * 60000     -- game time between two entries, longest and shortest time to compare
local SLICE = 250                   -- buildings looked at per tick; all at once would be a visible hitch in a large game
local goods, listed = {}, {}
for g in string.gmatch("@GOODS@", "%d+") do goods[#goods + 1] = tonumber(g) listed[tonumber(g)] = true end

local records, lists, houses, scan, due, queue = {}, {}, {}, nil, 0, {}

local function try(f) local ok, v = pcall(f) if ok then return v end return nil end
local function clock() return try(function() return tonumber(tostring(GameClock.CorporationTime)) end) or tonumber(tostring(GameClock.PlayTime)) end

-- one part of the way through all buildings: which island has which factories and houses
local function look()
    if scan == nil then
        local owner = Participants.GetCurrentParticipantGUID
        scan = { at = 1, lists = {}, houses = {}, all = {} }
        for _, o in pairs(Scripts:GetObjectGroupByProperty(Properties.Factory7, owner)) do scan.all[#scan.all + 1] = o end
        scan.factories = #scan.all
        for _, o in pairs(Scripts:GetObjectGroupByProperty(Properties.Residence7, owner)) do scan.all[#scan.all + 1] = o end
    end
    local last = math.min(scan.at + SLICE - 1, #scan.all)
    for i = scan.at, last do
        pcall(function()            -- it may have been torn down since
            local o = scan.all[i]
            local id = tostring(o.Area.ID)
            if i <= scan.factories then
                scan.lists[id] = scan.lists[id] or {}
                table.insert(scan.lists[id], o)
            elseif not o.IsBlueprint and not o.Residence.IsAbandoned and not (try(function() return o.Health.IsRuinStateActive end) == true) then
                scan.houses[id] = scan.houses[id] or {}
                scan.houses[id][o.GUID] = (scan.houses[id][o.GUID] or 0) + 1
            end
        end)
    end
    scan.at = last + 1
    if scan.at <= #scan.all then return false end
    lists, houses, scan = scan.lists, scan.houses, nil
    return true
end

local function note(area)
    local id, now = tostring(area.ID), clock()
    if lists[id] == nil and houses[id] == nil then return end       -- nothing known about what is made and used there
    local r = records[id]
    if r == nil or now < r.time or now - r.time > 10 * STEP then r = { known = {} } records[id] = r end       -- another save, or a long gap
    local c = WBC(area, lists[id] or {}, houses[id] or {})
    for _, g in ipairs(goods) do
        local stock, flow = tonumber(try(function() return area.Economy:GetStorageAmount(g) end)) or 0, c.flow[g] or 0
        if stock > 0 or r.known[g] or flow ~= 0 then
            local k = r.known[g] or { stock = r.time and 0 or stock, flow = 0, extra = 0 }     -- not known so far means: there was none
            -- with a full storage producers stop some time before their figures say so
            local full = (c.genMax[g] or 0) > 0 and stock >= 0.95 * (tonumber(try(function() return area.Economy:GetStorageCapacity(g) end)) or 0)
            if r.time and not (full and k.full) then
                k.extra = k.extra + stock - k.stock - (k.flow + flow) / 2 * (now - r.time) / 60000
            end
            k.stock, k.flow, k.full, k.con, k.turnover = stock, flow, full, c.con[g] or 0, (c.gen[g] or 0) + (c.con[g] or 0)
            r.known[g] = k
        end
    end
    r.time = now
    local entry = { time = now }
    for g, k in pairs(r.known) do entry[g] = k.extra end
    r[#r + 1] = entry
    while now - r[1].time > SPAN + STEP / 2 do table.remove(r, 1) end
end

-- tons per minute that came in from outside (negative: went out), 0 if that is within what the record can be off by,
-- nil as long as the record is too short; then the same before that check, and how far off it may be
function T.rate(id, g)
    local r = records[id]
    if r == nil or #r < 2 or not listed[g] then return nil end
    local minutes, k = (r[#r].time - r[1].time) / 60000, r.known[g]
    if minutes * 60000 < LEAST or clock() - r.time > 4 * STEP or clock() < r.time then return nil end
    if k == nil then return 0, 0, 0 end
    local v, slack = ((r[#r][g] or 0) - (r[1][g] or 0)) / minutes, math.max(0.2, 5 / minutes, 0.03 * k.turnover)
    if k.stock < 10 and k.con > 0 then slack = math.max(slack, 0.5) end       -- when a good runs out, nobody knows how much was really used
    return math.abs(v) >= slack and v or 0, v, slack
end

local function step()
    if #queue > 0 then note(table.remove(queue)) return end
    local now = clock()
    if scan == nil and now >= due - STEP and now < due then return end
    if look() then
        due = now + STEP
        for _, a in pairs(Participants.ControlledAreaList) do if a.IsOwnedByCurrentParticipant then queue[#queue + 1] = a end end
    end
end

function T.Load() records, lists, houses, scan, due, queue = {}, {}, {}, nil, 0, {} end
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
