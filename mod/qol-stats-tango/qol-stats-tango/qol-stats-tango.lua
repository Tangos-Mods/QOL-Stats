-- Copyright (c) 2026 Pankraz01 (Tango_CGN). GPL-3.0, see LICENSE.txt. Source: https://github.com/Tangos-Mods/QOL-Stats
if WBF == nil then
  local function try(f) local ok, v = pcall(f) if ok then return v end return nil end
  local function add(t, k, v) t[k] = (t[k] or 0) + v end

  local houses = table.pack()
  for house, pop, list in string.gmatch("3087:1499:2088=0.01785,2136=0.01388,2137=-0.016185,2141=0.01785,2142=0.01666,2154=0.01428/71188;3141:1496:2088=0.01376,2136=0.01136,2141=0.01376,2142=0.01303,2154=0.01154/71188,2137=0.016185,2139=0.0087,2138=-0.015385,2144=0.006504,2143=0.01425,31700=0.012,2149=0.007353,145220=-0.004285;3142:1497:2088=0.0112,2136=0.00962,2141=0.01119,2142=0.01072,2154=0.00968/71188,2137=0.013725,2139=0.00714,2144=0.005343,2143=0.01151,31700=0.00994,2149=0.006215,2138=0.012902,2153=0.005725,151680=0.0112,31768=-0.00519,2145=0.01,2156=0.005669,151694=0.0061,2150=0.005001,2151=0.004922,2075=-0.00515,145220=0.003529/145223,151702=0.004023;3145:1498:2088=0.00943,2136=0.00833,2141=0.009433,2142=0.00909,2154=0.00833/71188,2137=0.011907,2139=0.00606,2144=0.004535,2143=0.00966,31700=0.00848,2149=0.005375,2138=0.01111,2153=0.004808,151680=0.00944,31768=-0.004425,2145=0.0085,2156=0.004768,151694=0.00529,2150=0.004288,2151=0.004228,2075=-0.004395,145220=0.003/145223,151702=0.003545,2140=0.007528,2155=0.006012,151691=0.005594,2146=0.0054645,2161=0.008658,151698=0.004162,31708=-0.005495,2147=0.0043745,2162=0.004474,151703=0.005102,2166=0.006814,2163=0.004596,145221=0.005333/145225,151701=0.00373;6475:1503:2097=0.0158,2108=0.013756,2159=0.006601,2141=0.01376,2139=0.0087/71187,2137=0.016185,8405=0.0105,2156=0.006543,2143=0.01425,31700=0.012,2149=0.00893,145220=0.003529/145224,151702=0.004641;6514:1504:2097=0.0132,2108=0.0112,2159=0.00542,2141=0.01119,2139=0.00606/71187,2137=0.013725,8405=0.0089,2156=0.00537,2143=0.01151,31700=0.00994,2149=0.0073,145220=0.003/145224,151702=0.004022,2155=0.00669,2138=0.012902,151692=0.005083,31708=0.00637,2145=0.01,151697=0.00643,2162=0.00468,2151=0.005303,2147=-0.0043745;6414:1500:2097=0.02,2108=0.01785,2159=0.00847,2141=0.01785,2139=0.01111/71187;6471:1501:2097=0.0158,2108=0.013756,2159=0.006601,2141=0.01376,2139=0.0087/71187,2153=0.00635,2154=0.01153,2158=0.00905,2157=0.00909,151694=0.00719,55954=0.006,31706=0.00695,151699=0.00615;6472:1502:2097=0.0132,2108=0.0112,2159=0.00542,2141=0.01119,2139=0.00606/71187,2153=0.005245,2154=0.00968,2158=0.00738,2157=0.007405,151694=0.0061,55954=0.005,31706=0.0059,151699=0.005333,31768=0.00519,2138=0.012902,151690=0.007033,2161=0.008745,31707=0.00532,2146=-0.0054645,2163=0.005102,2151=0.005303,145221=0.005333/145226;149684:149681:151680=0.01785,2136=0.01388,151693=0.00925333,2141=0.01785;150584:150510:151680=0.01376,2136=0.01136,151693=0.00757333,2141=0.01376,151689=0.00644,2154=0.01154,151695=0.00662,151694=0.00719,151699=0.00615,151700=0.0065,55954=0.006,145220=0.003529/151753;150585:150511:151680=0.0112,2136=0.00962,151693=0.00641333,2141=0.01119,151689=0.0053,2154=0.00968,151695=0.005685,151694=0.0061,151699=0.005333,151700=0.0056,55954=0.006,145220=0.003529/151753,151691=0.006503,151690=0.007035,151696=0.006166,151697=0.00643,2161=0.008745,151701=0.004261,2151=0.005303,2162=0.005259;150586:150534:151680=0.01376,2136=0.01136,151693=0.00757333,2141=0.01376,2137=0.016185,2153=0.00679,2144=0.00644,2143=0.01425,2156=0.006545,151702=0.004642,2149=0.008475;150587:150542:151680=0.0112,2136=0.00962,151693=0.00641333,2141=0.01119,2137=0.013725,2153=0.005535,2144=0.0053,2143=0.01151,2156=0.00537,151702=0.004022,2149=0.00699,151692=0.005083,2138=0.01356,2155=0.00669,2146=0.006536,151698=0.004833,31708=0.00637,151703=0.005848,2147=0.005121,145221=0.005333/151737", "(%d+):(%d+):([^;]+)") do
    local h = table.pack()
    h.pop = tonumber(pop)
    h.rates = table.pack()
    h.locks = table.pack()
    for p, r, need in string.gmatch(list, "(%d+)=([%d.-]+)/?(%d*)") do
      h.rates[tonumber(p)] = tonumber(r)
      h.locks[tonumber(p)] = tonumber(need)
    end
    houses[tonumber(house)] = h
  end
  local factors = table.pack(1, 1.25, 1.5, 1.75)
  local burners = table.pack()
  for g in string.gmatch("31756,3074,3070,31755,3174,3192,3199,3202,3091,3203,3170,13808,5475,5969,5472,5960,5959,5605,55962,5615,5947,5954,55945,31772,5470,5570,31767,5606,152332,152359,152730,152731,152333,152353,152358,152383,152686,152795,152797,152793,152794", "%d+") do burners[tonumber(g)] = true end
  local services = table.pack()
  for g in string.gmatch("2671,2677,2679,2680,2683,31757,2684,2678,30724,2681,2685,2686,6706,16201,6710,37133,37132,16200,16202,30733,6709,6707,6708,55955,55956,152719,151674,151675,151676,151677,155933", "%d+") do services[tonumber(g)] = true end
  local events = table.pack()
  for g, v in string.gmatch("23870=100,24200=50,24207=50,24161=100,30988=100,30989=100,87503=100,87504=50,87505=50,95030=100,30811=25,144989=100,145098=75,144996=100,145114=100,179435=100", "(%d+)=(%d+)") do events[tonumber(g)] = 1 - tonumber(v) / 100 end
  local cache = table.pack()

  local function service(g)
    if services[g] == nil then services[g] = try(function() return GetProductAssetData(g).IsAbstract end) == true end
    return services[g]
  end

  -- Houses and workshops of other mods: the patch in assets.xml runs after those mods and lists all needs, all burners and
  -- what is derived from what in assets nobody can build (see build.py). It replaces the tables above, which stay in use where it has nothing to say.
  local learned = false
  local function learn()
    local owners, found, left = Static.Factory.GetOutputs(1980117010), table.pack(), 0
    for _ in pairs(owners) do left = left + 1 end
    for _ in pairs(Static.Factory.GetInputs(1980117010)) do left = left - 1 end
    if not (left == 0) then return false end
    for i, p in pairs(Static.Factory.GetInputs(1980117010)) do
      local house, need, code = owners[i].Product.Guid, p.Product.Guid, p.Amount
      local h = found[house]
      if h == nil then
        h = table.pack()
        h.pop = owners[i].Amount
        h.rates = table.pack()
        h.locks = table.pack()
        found[house] = h
      end
      -- last digit: 1 only with a boost, 2 the list refers to that of the house it is derived from; which entries it means is not told,
      -- so all of them stay as they are and the new ones are added
      if code % 10 > 1 then h.part = true end
      local product = try(function() return GetProductFromNeed(need) end) or 0
      if product == 0 then h.gaps = true else
        local rate = math.floor(code / 10) / 10000000
        if code % 2 == 1 then rate = -rate end
        h.rates[product] = rate
        h.locks[product] = need
      end
    end
    try(function()
      local list, any = table.pack(), false
      for _, p in pairs(Static.Factory.GetOutputs(1980117011)) do list[p.Product.Guid] = true any = true end
      if any then burners = list end
    end)
    local any = false
    for house, h in pairs(found) do
      if type(house) == "number" and not (h.gaps and houses[house]) then houses[house] = h any = true end
    end
    -- a derived house or workshop is like its base in everything the mod has not written down for it
    try(function()
      local from, level, own, settle = table.pack(), table.pack(), table.pack(), nil
      for _, p in pairs(Static.Factory.GetInputs(1980117012)) do from[p.Product.Guid] = p.Amount end
      for _, p in pairs(Static.Factory.GetOutputs(1980117012)) do
        local g = p.Product.Guid
        -- 0: the house has a list of needs of its own, even if there are no goods in it
        if p.Amount > 0 then level[g] = p.Amount else own[g] = true end
        any = true
        -- a house of the game without any needs left: another mod has taken them away
        if houses[g] and not found[g] then houses[g].rates = table.pack() end
      end
      -- the base first, it may be derived itself
      settle = function(g)
        local base, h = from[g], houses[g]
        from[g] = nil
        if base == nil then return h end
        -- what the tables above say about the house does not count if it is derived
        if not found[g] then h = nil end
        local b = settle(base)
        level[g] = level[g] or level[base]
        if burners[base] then burners[g] = true end
        if b == nil then
          if h then h.pop = level[g] or h.pop end
          return h
        end
        local new = table.pack()
        new.pop = level[g] or b.pop
        new.rates = (h or b).rates
        new.locks = (h or b).locks
        if own[g] and not h then new.rates = table.pack() end
        if h and h.part then
          for p, r in pairs(b.rates) do
            if type(p) == "number" and h.rates[p] == nil then h.rates[p] = r h.locks[p] = b.locks[p] end
          end
        end
        houses[g] = new
        return new
      end
      for _, p in pairs(Static.Factory.GetInputs(1980117012)) do settle(p.Product.Guid) end
    end)
    return any
  end

  -- full rate including boosts, but without what an incident takes away for a while: illness, unrest, fire, danger nearby
  local function percent(e) return (try(function() return tonumber((string.match(e.ProductivityIncrease, "%d+"))) end) or 0) / 100 end
  local function boost(f)
    local up, part, rest = 1 + (try(function() return f.ProductivityUpgrade end) or 0), 1, 1
    for _, e in pairs(try(function() return f:GetProductivityUpgradeList(true) end) or table.pack()) do
      local left = try(function() return events[e.Guid] end)
      if left then part = part * left else rest = rest * (1 - percent(e)) end
    end
    if part > 0 then return up / part end
    -- nothing is left of the boosts, so add them up the way the game's own tooltip lists them; lasting losses stay in
    up = 1 + (try(function() return f.BoostedModuleProductivity end) or 0)
    for _, e in pairs(try(function() return f:GetProductivityUpgradeList(false) end) or table.pack()) do up = up + percent(e) end
    return up * rest
  end

  -- missing trees or fields stay missing until the player adds some, so they lower what is possible
  local function land(f)
    local part = 1
    for _, k in ipairs(table.pack("FreeAreaProductivityFactor", "FarmfieldProductivityFactor")) do
      local v = try(function() return f[k] end)
      if v and v > 0 and v < 1 then part = part * v end
    end
    return part
  end

  -- factories: only those of the area, count: houses per type; both are looked up if they are not given
  WBC = function(area, factories, count)
    local id = tostring(area.ID)
    local c = table.pack()
    for _, k in ipairs(table.pack("gen", "genMax", "con", "conMax", "flow")) do c[k] = table.pack() end
    local owner = Participants.GetCurrentParticipantGUID
    if not learned then learned = try(learn) == true end

    for _, o in pairs(factories or Scripts:GetObjectGroupByProperty(Properties.Factory7, owner)) do
      pcall(function()
        if o.IsBlueprint or not (factories or tostring(o.Area.ID) == id) then return end
        if try(function() return o.Pausable.IsPausedByRuin end) == true then return end
        local f = o.Factory
        local base = 60000 / f.CycleTime
        local cur, avg, max = base * f.CurrentProductivity, base * f.Productivity, 0
        -- "possible" is the full rate including boosts, also for paused, understaffed or ill buildings
        max = base * boost(f) * land(f)
        if f.RelativeCycleTime > 0 then max = math.max(max, 60000 / f.RelativeCycleTime) end
        if try(function() return o.Pausable.IsPaused end) == true then cur = 0 avg = 0 end
        for _, p in pairs(Static.Factory.GetOutputs(o.GUID)) do
          local k, n = p.Product.Guid, p.Amount
          add(c.gen, k, cur * n) add(c.genMax, k, max * n) add(c.flow, k, avg * n)
        end
        for _, p in pairs(f.Inputs) do
          local k, n = p.Product.Guid, p.Amount
          add(c.con, k, cur * n) add(c.conMax, k, max * n) add(c.flow, k, -avg * n)
        end
        local fuel = burners[o.GUID] and try(function() return f.FuelDurationPerTon end) or 0
        if fuel > 0 then
          -- coal burns by time, not by output: compare with the rate that is possible right now, incidents included
          local burn, rate = 60000 / fuel, base * (1 + (try(function() return f.ProductivityUpgrade end) or 0))
          add(c.conMax, 2085, burn)
          if rate > 0 then add(c.con, 2085, burn * math.min(1, cur / rate)) add(c.flow, 2085, -burn * math.min(1, avg / rate)) end
        end
      end)
    end

    if count == nil then
      count = table.pack()
      for _, o in pairs(Scripts:GetObjectGroupByProperty(Properties.Residence7, owner)) do
        pcall(function()
          if tostring(o.Area.ID) == id and not o.IsBlueprint and not o.Residence.IsAbandoned
            and not (try(function() return o.Health.IsRuinStateActive end) == true) then add(count, o.GUID, 1) end
        end)
      end
    end
    local level = try(function()
      return GameSetup.CurrentGameSetup:GetDifficultyCategoryValue(datasets.DifficultyCategory.NeedConsumption)
    end)
    local factor = factors[(tonumber(level) or 0) + 1] or 1
    for house, n in pairs(count) do
      local h = type(house) == "number" and houses[house]
      if h then
        for p, r in pairs(h.rates) do
          if type(p) == "number" then
            local sat = tonumber(try(function() return area.Economy:GetSatisfaction(h.pop, p) end))
            local need = h.locks[p]
            local off = (need and try(function() return Unlock:IsUnlocked(need) end) == false)
              or try(function() return Unlock:IsUnlocked(p) end) == false
              or try(function() return area.Economy:GetIsDistributionPaused(p, h.pop) end) == true
              or (r < 0 and (sat or 0) <= 0)
            if not off then
              local v = n * math.abs(r) * factor
              add(c.con, p, v) add(c.conMax, p, v) add(c.flow, p, -v * math.max(0, math.min(1, sat or 1)))
            end
          end
        end
      end
    end
    return c
  end

  local function num(v)
    local s = string.gsub(string.format("%.1f", v), "%.0$", "")
    local lang = tonumber(try(function() return Language.TextLanguage end)) or 0
    local point = lang == 0 or lang == 5 or lang == 6 or lang == 10 or lang == 11
    if not point then s = string.gsub(s, "%.", ",") end
    return s
  end

  -- mode 1: island of the selected building, mode 2: island in view (build menu),
  -- mode 3: island a ship exchanges goods with; nothing outside the goods transfer window or on the ship's side of it
  -- result: 1 kind (0 nothing, 1 all rows, 2 import only), 2 production, 3 consumption, 4 balance, 5 import, 6 good,
  -- 7 raw material of the building (set by the caller), 8 sold or built something, 9 tons sold, 10 tons built,
  -- 11 stock known (cleared by the caller where the game shows it anyway), 12 stock and room of the island
  local function none(g) return table.pack(0, "", "", "", "", g, 0, 0, "", "", 0, "") end
  WBF = function(mode, g)
    if service(g) then return none(g) end
    local area, aboard = nil, false
    if mode == 1 then area = try(function() local a = Selection.Object.Area if a.ID then return a end end) end
    if mode == 3 then
      if not (try(function() return InfoTip:CheckInfoTipSource("TransferGoods") end) == true) then return none(g) end
      -- the ship's side of the window: its cargo slot is the one under the mouse (or in focus with a gamepad)
      local cargo = try(function() return ui.Scenes.TransferGoods.SceneData.ShipInventoryData.Cargo end)
      aboard = cargo and (cargo.HoveredIndex >= 0 or cargo.FocusedIndex >= 0)
      -- a ship has no island of its own; the window opens next to a trading post, so take the nearest one
      local ship, best = Selection.Object, nil
      for _, a in pairs(Participants.ControlledAreaList) do
        pcall(function()
          local post = Scripts:GetObject(a.KontorID)
          if not (post.SessionGuid == ship.SessionGuid) then return end
          local x, y = post.Position2D.x - ship.Position2D.x, post.Position2D.y - ship.Position2D.y
          local d = x * x + y * y
          if best == nil or d < best then best = d area = a end
        end)
      end
      if area == nil then error("no trading post near the ship") end
    end
    area = area or Area.Current
    if not area.IsOwnedByCurrentParticipant then return none(g) end
    local id, now = tostring(area.ID), GameClock.PlayTime
    local c = cache[id]
    if c == nil or now < c.time or now - c.time > 3000 then
      c = WBC(area)
      c.time = now
      cache[id] = c
    end

    local gen, con = c.gen[g] or 0, c.con[g] or 0
    local genMax, conMax = math.max(gen, c.genMax[g] or 0), math.max(con, c.conMax[g] or 0)
    -- with a full storage producers stop and the stock cannot show what was delivered
    local full = try(function() return area.Economy:GetStorageAmount(g) >= 0.95 * area.Economy:GetStorageCapacity(g) end) == true

    -- What ships brought or took per minute, unknown until the record is long enough, for instance after loading.
    -- Sales and building costs are tons and not in the balance: a sale only takes what is left over.
    local ok, ship, built, sold = pcall(function() return require("qol-stats-tango").rate(id, g) end)
    if not ok then ship, built, sold = nil, nil, nil end
    local import = "–"
    if ship then
      import = num(ship)
      if math.abs(ship) < 0.05 then import = "0" elseif ship > 0 then import = "+" .. import end
    end

    local bal = gen - con + (ship or 0)
    local text = num(bal)
    if bal >= 0.05 then text = "<font color='#6FCF5F'>+" .. text .. "</font>"
    elseif bal <= -0.05 and not full then text = "<font color='#E05A4A'>" .. text .. "</font>"
    elseif bal > -0.05 then text = "0" end
    local kind = 1
    if genMax + conMax < 0.001 then kind = 2 end
    -- the game refreshes the texts before it hides the rows, so hidden rows keep their texts
    if aboard then kind = 0 end
    local extra = 0
    if kind > 0 and math.max(built or 0, sold or 0) >= 0.5 then extra = 1 end
    local stock = try(function()
      return string.format("%.0f/%.0f", tonumber(area.Economy:GetStorageAmount(g)), tonumber(area.Economy:GetStorageCapacity(g)))
    end)
    local known = 0
    if kind > 0 and stock then known = 1 end
    return table.pack(kind, num(gen) .. "/" .. num(genMax), num(con) .. "/" .. num(conMax), text, import, g, 0,
      extra, num(sold or 0) .. " t", num(built or 0) .. " t", known, stock or "")
  end
end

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
for g in string.gmatch("2088,2089,2090,3158,2091,2112,2068,31694,2069,2071,2072,2070,2063,8561,2077,2085,31695,2076,2080,2078,2084,8563,2073,2074,2075,2086,2087,31697,2110,2180,2132,2121,2123,8562,2135,2115,2117,2124,31698,2119,8558,2136,2137,2139,2138,2140,2141,2142,2143,2144,2145,2146,2150,2151,2147,2149,31700,2166,2174,2176,2178,2179,2152,2171,2172,2173,13810,8420,2097,2106,2079,31701,31704,2129,2133,8405,2155,2156,31708,2162,7985,2093,2094,2103,2102,2105,2108,31702,2100,2099,2101,8404,2126,31703,2128,2127,2131,2153,2154,31768,2159,2158,2161,2157,31707,55954,31706,2163,2169,31709,145102,145220,145221,151678,151679,151680,151683,151684,151706,151712,151713,151714,151685,151687,151688,151686,151689,151690,151691,151692,151693,151695,151694,151696,151697,151698,151699,151700,151701,151702,151703,151704,151705", "%d+") do goods[#goods + 1] = tonumber(g) listed[tonumber(g)] = true end

local costs = {}
for guid, list in string.gmatch("149792:151704=0.5,2176=0.5,2178=0.5;153389:2174=1.5;153396:2176=1,2178=1.5;157051:2103=30,2171=20,2172=20,2173=5;19723:2174=0.5,2176=0.5,2178=0.5;23996:2178=0.25;24357:2178=0.25;27888:2174=5,2176=5,2178=20,2173=8;27889:2176=1,2178=1.5;27890:2174=5,2178=15,2173=5;28602:2178=2;29525:2174=0.5,2176=0.5,2178=0.5;30449:2174=0.5;30456:2173=10,13810=10;31032:2174=25,2176=5;31647:2174=5,2171=10,2172=10;31648:2174=10;31649:13810=15;31651:2174=10,2173=3;31652:2174=5,2171=5,2173=8;31653:2174=10,2171=5,2173=5;31818:2171=10;31821:2171=10,2174=20,2173=5;3403:2174=25,2176=5;3406:2174=75,2176=20,2178=5;37222:2174=15,2171=10,2172=10;37223:2174=25,2171=15,2172=15;37224:2174=40,2171=20,2172=20;37475:2173=10;37481:2171=10,2174=10,2173=10;37483:2173=10,2075=10;37485:2173=12,13810=12,2075=10;37500:2127=10;37501:2171=10,2127=10,2163=10;50972:2174=10,2178=15,2173=5;5473:2174=30,2171=20,2172=10;54989:2174=15,2173=4;54990:2174=15,2173=3;68556:2174=15,2171=10,2172=10;71446:2176=1,2178=1.5;71448:2174=1.5;71452:2174=1;71453:2176=1,2178=1.5;80171:2178=0.25;80172:2179=0.166667;92904:2173=10;150441:2174=15,2171=10,2172=10;150443:2174=40,2171=20,2172=20;153418:2127=5;37552:2171=10;37553:2173=10;37556:2173=10,2075=10;39570:2174=40,2171=20,2172=20;39571:2174=25,2171=15,2172=15;39572:2174=15,2171=10,2172=10;44024:2174=25,2171=15,2172=15;44380:2174=40,2171=20,2172=20;64552:2174=15,2171=10,2172=10;90562:2174=40,2171=20,2172=20;91321:2174=15,2171=10,2172=10;92911:2173=10;90706:2173=10;4115:2174=10;6054:2174=15,2176=5;31608:2174=20,2176=15;38383:2174=20,2176=15;3310:2174=3;3311:2174=25,2176=5;3312:2174=75,2176=20,2178=5;3313:2174=50,2176=25,2178=15,2179=5;2955:2174=2;2956:2174=2,2176=1;2957:2174=2,2176=2;8580:2174=3,2176=3,2178=1;2958:2174=3,2176=2;8586:2174=4,2176=3,2178=2;2200:2174=3;31750:2174=2;2693:2174=3,2176=1;2694:2174=2,2176=3,2178=1;2698:2174=2,2176=2;2699:2174=1,2176=3;2669:2174=1,2176=2,2178=2;8579:2174=2,2176=3,2178=1;2880:2174=3;31752:2174=2,2176=2;2795:2174=1,2176=2,2178=2;2918:2174=2,2176=2;2916:2174=2,2176=1;2954:2174=2,2176=1,2178=2;2920:2174=2,2176=1,2178=1;50280:2174=2,2176=1,2178=1;2787:2174=1;2788:2174=1;2789:2174=1;2786:2174=2;2793:2174=1,2176=2;2794:2174=1,2176=3,2178=2;2970:2174=2;2971:2174=2,2176=2,2178=1;31753:2174=2,2176=2,2178=2;2994:2174=2,2176=2;2999:2174=1,2176=4,2178=2;31756:2174=1,2176=2;3079:2174=1,2176=4,2178=2;3081:2174=1,2176=2,2178=3,2179=2,2152=3;8887:2174=1,2176=1,2178=2,2179=3,2152=2;5481:2174=2,2176=2,2178=1,2152=1;3074:2174=2,2176=2,2178=1;3070:2174=1,2176=4;3082:2174=1,2176=3,2178=2,2179=2;31755:2174=1,2176=3,2178=3,2179=2;3075:2174=2,2176=2;8893:2174=2,2176=2,2178=1,2179=1;3171:2174=2;3174:2174=1,2176=3;3185:2174=2,2176=2;3177:2174=2,2176=5,2178=2;3186:2174=2,2176=2,2178=1,2179=2,2152=1;3187:2174=2;3188:2174=2;3189:2174=2,2176=1;3190:2174=2,2176=2;3191:2174=1,2176=3,2178=3;3192:2174=1,2178=3,2179=3,2152=3;3199:2174=2,2176=2;4831:2174=2,2176=3;3201:2174=2,2176=3,2178=1,2179=1;3202:2174=3,2176=4,2178=3,2179=2;3198:2174=2,2176=3,2178=2,2179=4,2152=3;4832:2174=2,2176=3,2178=3,2179=3,2152=3;3091:2174=3;3129:2174=1,2176=4;3138:2174=2,2176=3,2178=2;3203:2174=1,2176=4,2178=3,2179=4;3168:2174=2,2176=3;3169:2174=2,2176=4;3170:2174=1,2176=3;13808:2174=4,2176=5;77954:2174=20,2176=10;30754:2174=5,2176=5;30762:2174=5,2176=5;30765:2174=10,2176=5;71264:2174=2,2176=2;71265:2174=2,2176=2;71266:2174=4,2176=2;80710:2178=5;81021:2178=5;81068:2178=5;81070:2178=5;81071:2178=5;81072:2178=5;81069:2178=5;3527:2174=5;3528:2174=5;3615:2174=10,2176=5;3616:2174=5,2176=10;3618:2174=10,2176=20,2178=10;31367:2174=5,2176=15,2178=5;3619:2174=5,2176=20,2178=25,2179=30,2152=15;31368:2174=15,2176=15,2178=20,2179=20,2152=5;3087:2174=1;3141:2174=1;3142:2174=1,2176=1;3145:2174=1,2176=1,2178=1,2179=1;36908:2174=100,2178=60;36911:2174=250,2176=200,2178=160,2179=150,2152=150;36912:2174=250,2176=500,2178=310,2179=150,2152=300;3617:2174=5,2176=25,2178=25,2179=5;3621:2174=250,2176=500,2178=310,2179=450,2152=300;3620:2174=5,2176=25,2178=25,2179=5;87351:2174=20,2176=3;54986:2174=1;54988:2174=1;114713:2174=1;184548:2174=1;42550:2176=1,2178=1.5;114714:2176=1,2178=1.5;184549:2176=1,2178=1.5;15519:2174=3,2176=6;15833:2174=1,2176=5,2178=5;15834:2174=5,2176=5,2178=5;19691:2174=10,2176=10,2178=10;81354:2174=0.5,2176=0.5,2178=0.5;19753:2174=5,2176=5,2178=5;27499:2174=1;7038:2174=25,2176=5;7039:2174=75,2176=20,2178=5;29663:2174=10;29340:2174=15,2176=5;31611:2174=20,2176=15;41581:2174=20,2176=15;7055:2174=3;7056:2174=25,2176=5;7057:2174=75,2176=25;8431:2174=2,2176=2,2178=3;10929:2174=3,2176=2;23723:2174=2,2176=3,2178=1;5971:2174=1,2176=2,2178=2;5972:2174=3,2176=1;31762:2174=2;31764:2174=1,2176=2;5977:2174=3;31761:2174=2,2176=2;5299:2174=2;5851:2174=2,2176=1,2178=1;8427:2174=1,2176=2,2178=2;5978:2174=2,2176=1;5980:2174=2,2176=2;5982:2174=2,2176=2;8426:2174=1;15515:2174=1;5974:2174=1,2176=2;15514:2174=1,2176=3,2178=2;5475:2174=1,2176=2;80612:2174=2,2176=2;31766:2174=1,2176=2,2178=2;5969:2174=1,2176=4;5472:2174=1,2176=3;5967:2174=1,2176=3;5477:2174=3,2176=2,2178=1;5960:2174=1,2176=3;5959:2174=1,2176=2;5604:2174=2,2176=2,2178=2;23753:2174=2,2176=4,2178=2;5958:2174=2;5605:2174=3,2176=2;31769:2174=2,2176=2,2178=2;55962:2174=2,2176=2;5615:2174=1,2176=2,2178=3;5947:2174=3;5946:2174=1,2176=4;5955:2174=2,2176=4;5956:2174=2,2176=3;5954:2174=1,2176=3;55945:2174=4,2176=5;77955:2174=20,2176=10;30769:2174=5,2176=5;30770:2174=5,2176=5;30771:2174=10,2176=5;71267:2174=2,2176=2;71268:2174=2,2176=2;71269:2174=4,2176=2;82486:2178=5;82487:2178=5;82488:2178=5;82490:2178=5;82491:2178=5;82492:2178=5;82489:2178=5;6724:2174=5;6730:2174=5,2176=10;6728:2174=10,2176=5;37177:2174=5,2176=15,2178=5;37178:2174=10,2176=20,2178=10;6475:2174=1;6514:2174=1,2176=1;6729:2174=10,2176=50,2178=50;8062:2174=5,2176=25,2178=25;31050:2174=25,2176=5;87350:2174=20,2176=3;54997:2174=1.5;55000:2174=15,2173=4;54999:2174=1.5;113960:2174=1.5;184550:2174=1.5;29543:2176=1,2178=1.5;29545:2174=5,2176=5,2178=20,2173=8;42551:2176=1,2178=1.5;114712:2176=1,2178=1.5;184552:2176=1,2178=1.5;55002:2174=15,2173=3;29546:2174=5,2178=15,2173=5;50974:2174=10,2178=15,2173=5;15946:2174=3,2176=6;15947:2174=1,2176=10;15948:2174=5,2176=5,2178=5;9035:2174=10,2176=10;31120:2174=0.333333,2176=0.333333;83638:2174=0.333333,2176=0.333333;77948:2179=0.166667;23997:2174=0.5;77926:2174=1;77927:2178=2;80167:2179=1;29524:2174=10,2176=10,2178=10;82038:2174=0.5,2176=0.5,2178=0.5;29526:2174=5,2176=5,2178=5;2796:2174=1,2169=1,31709=1;5278:2174=3;2799:2174=2,2169=1;2800:2174=1,2169=1;5861:2174=1;5849:2174=2;5848:2174=3;5847:2174=3,2169=2;31759:2174=3,2169=1;5975:2174=1,2169=1,31709=1;5291:2174=2,2169=2;5290:2174=2,2169=2;5295:2174=2,2169=2;8168:2174=1;5973:2174=2;5469:2174=1,2169=2,31709=1;31772:2174=1,2169=2,31709=1;5611:2174=3,2169=1,31709=1;5470:2174=3,2169=2;5474:2174=3,2169=1;6586:2174=2,2169=2;5570:2174=2,2169=2;31767:2174=2,2169=2,31709=1;5609:2174=3;5608:2174=2,2169=2;5606:2174=2,2169=3;5614:2174=2,2169=2,31709=1;31770:2174=2,2169=2,31709=1;55963:2174=3,2169=4;31773:2174=2,2169=3;5616:2174=3,2169=1,31709=2;5935:2174=5;41811:2174=5,2169=3;6727:2174=5;6725:2174=10,2169=5;6726:2174=15,2169=10,31709=5;6414:2174=1;6471:2174=1;6472:2174=1,2169=1;55980:2174=5,2169=25,31709=25;55981:2174=5,2169=25,31709=25;54955:2174=15,2173=3;79917:2174=15,2173=4;126485:2174=15,2171=10,2172=10;93092:2174=40,2171=20,2172=20;93116:2174=15,2171=10,2172=10;94498:2174=40,2171=20,2172=20;127590:2174=40,2171=20,2172=20;54969:2174=100,2178=60,2171=20;141377:2174=100,2178=60,2171=20;40589:2171=20,2075=40;40588:2075=25,2171=50;40585:2171=20,2075=40;40584:2171=20;40586:2171=20;40591:2171=20;68114:2174=40,2171=20,2172=20;69732:2174=15,2171=10,2172=10;69736:2174=40,2171=20,2172=20;69737:2174=40,2171=20,2172=20;69738:2174=40,2171=20,2172=20;69739:2174=40,2171=20,2172=20;69740:2174=40,2171=20,2172=20;69741:2174=25,2171=15,2172=15;69742:2174=25,2171=15,2172=15;81261:2174=15,2173=3;81262:2174=15,2173=3;81263:2174=15,2173=3;38509:2174=30,2171=20,2172=10;38510:2174=30,2171=20,2172=10;97848:2174=250,2176=200,2178=160,2179=150,2152=150;97850:2174=250,2176=200,2178=160,2179=150,2152=150;97849:2174=250,2176=500,2178=310,2179=150,2152=300;43664:2173=12,13810=3;37554:2171=10,2174=20,2173=5;37555:2171=10,2174=10,2173=10;91252:2173=10;91251:2173=10;55050:2127=10;55052:2127=10;55053:2127=10;55120:2171=10,2127=10,2163=10;44463:2127=10;113341:2127=10;113342:2171=10,2127=10,2163=10;138388:2171=10,2174=20,2173=5;68188:2171=10;94993:2173=10;94994:2173=10,2075=10;94995:2173=10;68190:2171=10;94990:2173=10;94991:2173=10;94992:2173=10,2075=10;90955:2173=10;113055:2173=10,2075=10;144343:2173=10,13810=10;91242:2174=25,2171=15,2172=15;91245:2174=15,2171=10,2172=10;91246:2174=40,2171=20,2172=20;43094:2174=15,2171=10,2172=10;44483:2174=25,2171=15,2172=15;144607:2174=40,2171=20,2172=20;90561:2174=40,2171=20,2172=20;52121:2174=25,2171=15,2172=15;139441:2174=40,2171=20,2172=20;137376:2174=25,2171=15,2172=15;144780:2174=15,2171=10,2172=10;184508:2174=25,2171=15,2172=15;39574:2174=5,2171=10,2172=10;39575:2174=10;39576:13810=15;39577:2174=10,2173=3;39578:2174=5,2171=5,2173=8;39579:2174=10,2171=5,2173=5;87393:2174=10,2173=3;64553:2174=15,2171=10,2172=10;44028:2174=25,2171=15,2172=15;44029:2174=40,2171=20,2172=20;121342:2174=15,2171=10,2172=10;121343:2174=25,2171=15,2172=15;121344:2174=40,2171=20,2172=20;68535:2174=15,2171=10,2172=10;68536:2174=15,2171=10,2172=10;91320:2174=15,2171=10,2172=10;140508:2174=15,2171=10,2172=10;140509:2174=25,2171=15,2172=15;140510:2174=40,2171=20,2172=20;52122:2174=25,2171=15,2172=15;39573:2174=30,2171=20,2172=10;173294:2174=40,2171=20,2172=20;77570:2174=25,2171=15,2172=15;77568:2174=40,2171=20,2172=20;144810:2174=2,2176=2;145229:2174=3,2176=4,2178=3,2179=2;145230:2174=2,2176=3,2178=3,2179=3,2152=3;144812:2178=5;144811:2174=2,2176=2;144813:2178=5;153790:2174=170,2178=95;153791:2174=350,2176=150,2178=95,2171=150,2121=120;153792:2174=510,2176=310,2178=295,2171=150,2121=120,2115=120,31709=160;153793:2174=510,2176=610,2178=545,2179=300,2152=300,2171=150,2121=120,2115=320,31709=360;152714:2174=510,2176=610,2178=725,2179=540,2152=420,2171=150,2121=120,2115=320,31709=360,2127=240,8562=300,2123=300;154720:151704=15,151705=5;152969:151704=3;153059:151704=25,2176=5;153060:151704=75,2176=25;151993:151704=2,151705=1;152142:151704=2,151705=3;151994:151704=2,151705=2;152064:151704=3;151999:151704=3;155404:151704=2,151705=1;155405:151704=2,151705=3;155406:151704=2,151705=2;152005:151704=2,151705=2;152006:151704=2,151705=2;152007:151704=2,151705=2;152210:151704=2;152013:151705=1;152108:31709=1;152012:151704=1,151705=3;152107:151704=2,151705=2,31709=2;152272:151704=3;152332:151704=1,151705=2;152361:151704=1,151705=4;152370:151704=2,151705=3;152359:151704=3,151705=2,31709=2;152352:151704=3,151705=1;152389:151704=2,151705=2;152390:151704=3,151705=1;152400:151704=2,151705=2,31709=2;152437:151704=1,151705=1,31709=4;152647:151704=3;152648:151704=3,151705=2;152649:151704=2,151705=3;152650:151704=2,151705=1,31709=3;152651:151704=2,151705=2,31709=2;152730:151704=3,151705=2;152731:151704=2,151705=3;152732:151704=3,151705=1,31709=2;152789:151704=4;152790:151704=3,151705=3;150573:151704=5;151967:151704=5;152065:151704=10,151705=5;152068:151704=15,151705=15,31709=20;152069:151704=15,151705=25,31709=15;149684:151704=1;150584:151704=2;150585:151704=2,151705=1;153010:151704=5,151705=5;153008:151704=0.333333,151705=0.333333;153009:151704=0.333333,151705=0.333333;182854:151704=5,151705=5;150642:151704=25,2176=5;150645:151704=75,2176=20,2178=5;153332:151704=15,2176=5;159123:151704=10;179570:151704=20,2176=15;179571:151704=20,2176=15;152990:151704=5,2176=5;152991:151704=5,2176=5;152992:151704=10,2176=5;152993:151704=2,2176=2;152994:151704=2,2176=2;152995:151704=4,2176=2;149842:151704=3;149848:151704=25,2176=5;149849:151704=75,2176=25;182646:151704=3;182647:151704=25,2176=5;182648:151704=75,2176=25;152070:151704=10,2176=50,31709=50;152072:151704=5,2176=25,2178=25,2152=5;152071:151704=15,2176=15,2178=20,2152=20;153383:2174=1.5;153386:2174=15;153387:2174=1.5;153388:2174=1.5;184553:2174=1.5;153390:2176=1,2178=1.5;153393:2174=5,2176=5,2178=20,2173=8;153394:2176=1,2178=1.5;153395:2176=1,2178=1.5;184554:2176=1,2178=1.5;153397:2174=15,2173=3;153398:2174=5,2178=15,2173=5;153399:2174=10,2178=15,2173=5;153380:151704=3,2176=6;153381:151704=1,2176=10;153382:151704=5,2176=5,2178=5;152141:151704=2,2176=3,2178=1;152143:151704=4;152144:151704=2;152151:151704=3;152152:151704=2,2176=2;152153:151704=1,2176=3;152145:151704=2,2176=3,2178=1;152000:151704=3,2176=1,2178=1;155409:151704=3;155408:151704=2;155407:151704=4;152203:151704=3,2176=2;152204:151704=4,2176=3,2178=2;152260:151704=1;152261:151704=1;152262:151704=1;152256:151704=2;152257:151704=3,2176=2;152259:151704=1,2176=3,2178=2;152243:151704=2,2176=2;152245:151704=2,2176=1;152247:151704=2,2176=1;152249:151704=2,2176=1,2178=1;152271:151704=3;152279:151704=3,2176=2;152333:151704=1,2176=2;152334:151704=2,2176=2;152338:151704=1,2176=4,2178=2;152351:151704=2,2176=2;152353:151704=1,2176=4;152356:151704=3,2176=3;152358:151704=1,2176=3,2178=3,2152=2;152371:151704=2,2176=5;152375:151704=2;152383:151704=1,2176=3;152388:151704=2,2176=2;152391:151704=2,2176=2,2178=1,2152=1;152387:151704=2,2176=5,2178=2,2152=2;152671:151704=2;152685:151704=2,2176=2;152683:151704=2,2176=1;152686:151704=1,2178=3,2152=3;152688:151704=2,2176=2,2178=2,2152=2;152733:151704=2,2176=2;152729:151704=2,2176=3;152734:151704=1,2176=2,2178=3,2152=3;152795:151704=3;152796:151704=1,2176=4;152797:151704=1,2176=4,2178=3;152791:151704=2,2176=4;152792:151704=2,2176=3;152793:151704=1,2176=3;152794:151704=4,2176=5;152268:151704=20,2176=10;153816:151704=20,2176=10;153591:2178=5;153776:2178=5;153777:2178=5;153592:151705=10,31709=5;152067:151704=5,2176=10;152066:151704=10,2176=5;179636:151704=10,2176=20,2178=10;185598:151704=5,2176=15,2178=5;150586:151704=2;150587:151704=2,2176=1;149838:151704=25,2176=5;149839:151704=20,2176=3;149791:151704=10,2176=10,2178=10;149793:151704=0.5,2176=0.5,2178=0.5;149794:151704=5,2176=5,2178=5;153325:2178=0.25;153326:2179=0.166667;153328:151704=0.5;153329:2178=2;153330:2152=1;157318:2174=5,2171=10,2172=10;157319:2174=10;157320:13810=15;157321:2174=10,2173=3;157322:2174=5,2171=5,2173=8;157323:2174=10,2171=5,2173=5;166548:2173=5;150440:2174=30,2171=20,2172=10;150442:2174=25,2171=15,2172=15;154038:2103=15,2171=10,2172=10;178639:2103=30,2171=20,2172=20,2173=5;156290:2174=15,2171=10,2172=10;185255:2174=40,2171=20,2172=20;184948:2103=15,2171=10,2172=10;184949:2103=15,2171=10,2172=10;184950:2103=15,2171=10,2172=10;153410:2173=10;153411:2171=10,2174=20,2173=5;153412:2171=10,2174=10,2173=10;153413:2173=10,2075=10;153414:2171=10;153416:2173=10;172237:2173=10,13810=10;174563:2173=10;174566:2127=5;172234:2173=10,13810=10;156001:2174=15,2173=3;156008:2174=15,2173=3;156009:2174=15,2173=3;156010:2174=15,2173=3", "(%d+):([^;]+)") do
    local c = {}
    for g, n in string.gmatch(list, "(%d+)=([%d.]+)") do c[tonumber(g)] = tonumber(n) end
    costs[tonumber(guid)] = c
end

-- goods of other mods, listed by the patch in assets.xml, and what the buildings of other mods cost
local learned = false
local function learn()
    for _, p in pairs(Static.Factory.GetInputs(1980117011)) do
        local g = p.Product.Guid
        learned = true
        if not listed[g] then goods[#goods + 1] = g listed[g] = true end
    end
    local again = true
    while again do                  -- goods derived from others
        again = false
        for _, p in pairs(Static.Factory.GetInputs(1980117012)) do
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
