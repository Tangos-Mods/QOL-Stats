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
            local off = (need and not (try(function() return Unlock:IsUnlocked(need) end) == true))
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
  -- 7 raw material of the building (set by the caller), 8 sold or built something, 9 tons sold, 10 tons built
  local function none(g) return table.pack(0, "", "", "", "", g, 0, 0, "", "") end
  WBF = function(mode, g)
    if services[g] then return none(g) end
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
    return table.pack(kind, num(gen) .. "/" .. num(genMax), num(con) .. "/" .. num(conMax), text, import, g, 0,
      extra, num(sold or 0) .. " t", num(built or 0) .. " t")
  end
end
