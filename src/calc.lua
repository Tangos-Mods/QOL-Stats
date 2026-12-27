if WBF == nil then
  local function try(f) local ok, v = pcall(f) if ok then return v end return nil end
  local function add(t, k, v) t[k] = (t[k] or 0) + v end

  local houses = table.pack()
  for house, pop, list in string.gmatch("@HOUSES@", "(%d+):(%d+):([^;]+)") do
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
  for g in string.gmatch("@FUEL@", "%d+") do burners[tonumber(g)] = true end
  local services = table.pack()
  for g in string.gmatch("@SERVICES@", "%d+") do services[tonumber(g)] = true end
  local events = table.pack()
  for g, v in string.gmatch("@EVENTS@", "(%d+)=(%d+)") do events[tonumber(g)] = 1 - tonumber(v) / 100 end
  local cache = table.pack()

  local function service(g)
    if services[g] == nil then services[g] = try(function() return GetProductAssetData(g).IsAbstract end) == true end
    return services[g]
  end

  -- Houses and workshops of other mods: the patch in assets.xml runs after those mods and lists all needs, all burners and
  -- what is derived from what in assets nobody can build (see build.py). It replaces the tables above, which stay in use where it has nothing to say.
  local learned = false
  local function learn()
    local owners, found, left = Static.Factory.GetOutputs(@NEEDS@), table.pack(), 0
    for _ in pairs(owners) do left = left + 1 end
    for _ in pairs(Static.Factory.GetInputs(@NEEDS@)) do left = left - 1 end
    if not (left == 0) then return false end
    for i, p in pairs(Static.Factory.GetInputs(@NEEDS@)) do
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
      for _, p in pairs(Static.Factory.GetOutputs(@MORE@)) do list[p.Product.Guid] = true any = true end
      if any then burners = list end
    end)
    local any = false
    for house, h in pairs(found) do
      if type(house) == "number" and not (h.gaps and houses[house]) then houses[house] = h any = true end
    end
    -- a derived house or workshop is like its base in everything the mod has not written down for it
    try(function()
      local from, level, own, settle = table.pack(), table.pack(), table.pack(), nil
      for _, p in pairs(Static.Factory.GetInputs(@HEIRS@)) do from[p.Product.Guid] = p.Amount end
      for _, p in pairs(Static.Factory.GetOutputs(@HEIRS@)) do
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
      for _, p in pairs(Static.Factory.GetInputs(@HEIRS@)) do settle(p.Product.Guid) end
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
