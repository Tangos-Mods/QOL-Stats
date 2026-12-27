"""Runs every tooltip expression of the built mod against a mock of the game. Needs a lua51.dll: the one of OBS Studio is used,
or the file named in the environment variable LUA_DLL."""
import ctypes, os, pathlib, re, sys
import xml.etree.ElementTree as ET
ROOT = pathlib.Path(__file__).resolve().parent.parent
L = ctypes.CDLL(os.environ.get('LUA_DLL', r'C:\Program Files\obs-studio\bin\64bit\lua51.dll'))
L.luaL_newstate.restype = ctypes.c_void_p
L.lua_tolstring.restype = ctypes.c_char_p
L.lua_tolstring.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_void_p]
for f in ('luaL_openlibs',): getattr(L, f).argtypes = [ctypes.c_void_p]
L.luaL_loadstring.argtypes = [ctypes.c_void_p, ctypes.c_char_p]
L.lua_pcall.argtypes = [ctypes.c_void_p] + [ctypes.c_int] * 3
L.lua_settop.argtypes = [ctypes.c_void_p, ctypes.c_int]
st = L.luaL_newstate(); L.luaL_openlibs(st)
def run(code):
    bad = L.luaL_loadstring(st, code.encode()) or L.lua_pcall(st, 0, 1, 0)
    r = L.lua_tolstring(st, -1, None); L.lua_settop(st, 0)
    if bad: raise SystemExit('Lua error: ' + (r or b'?').decode()[:400])
    return (r or b'').decode()

# island, building, count, Productivity sum, CurrentProductivity sum, CycleTime, RelativeCycleTime, output, input, uses fuel  (log 23:32:22)
FAC = [(8451,5976,6,6.9367,8.4,30000,21428,2077,0,0),(8451,5945,6,6,6,30000,30000,2174,2077,0),(8451,5278,4,4,4,45000,45000,2097,0,0),
       (8451,5947,6,3.74,3,60000,60000,2176,2102,1),(8451,5605,4,.34,4,120000,120000,2156,2129,1),(8451,5977,4,3.385,2.52,30000,21428,2085,0,0),
       (8515,5976,3,3,3,30000,30000,2077,0,0),(8515,5472,3,3,3,60000,60000,2129,2079,1)]
HOUSE = [(8451,6475,52,10),(8451,6414,226,2),(8515,6414,59,0),(8515,6475,18,0)]
mock = '''
table.pack = function(...) return {n = select('#', ...), ...} end
objs, houses = {}, {}
local stock = {[2077] = {200, 200, 0}, [2174] = {150, 200, 0}, [2097] = {0, 200, -1}, [2088] = {10, 200, 3}, [2085] = {149, 150, 0}, [2097] = {0, 200, -1}}
areas = {}
for _, id in ipairs({8451, 8515, 1}) do areas[id] = {ID = id, IsOwnedByCurrentParticipant = id > 1, HasAreaEconomy = true, Economy = {
  GetStorageTrend = function(_, g) return (stock[g] or {0, 0, 0})[3] end,
  GetStorageAmount = function(_, g) return (stock[g] or {0, 0, 0})[1] end,
  GetStorageCapacity = function(_, g) return (stock[g] or {0, 200, 0})[2] end,
  GetSatisfaction = function(_, pop, g) return g == 2097 and 0.8 or 1 end,
  GetIsDistributionPaused = function() return false end}} end
researched = false Unlock = {IsUnlocked = function(_, g) if g == 71187 then return researched end return true end} posts = {[11] = {SessionGuid = 1, Position2D = {x = 0, y = 0}}, [12] = {SessionGuid = 1, Position2D = {x = 500, y = 0}}, [13] = {SessionGuid = 2, Position2D = {x = 100, y = 0}}}
Area = {Current = areas[8451]} Selection = {Object = nil}
Properties = {Factory7 = 1, Residence7 = 2} areas[8451].KontorID = 11 areas[8515].KontorID = 12 areas[1].KontorID = 13 Participants = {GetCurrentParticipantGUID = 41, ControlledAreaList = {areas[8451], areas[8515], areas[1]}}
ToolOneHelper = {IsShip = function(_, g) return g == 1 end}
GameClock = {PlayTime = 1000} scene = '' InfoTip = {CheckInfoTipSource = function(_, n) return n == scene end} Language = {TextLanguage = 1}
datasets = {DifficultyCategory = {NeedConsumption = 8}}
GameSetup = {CurrentGameSetup = {GetDifficultyCategoryValue = function() return 1 end}}
outputs = {}
Static = {Factory = {GetOutputs = function(g) return outputs[g] end}}
calls = 0
Scripts = {GetObjectGroupByProperty = function(_, p) calls = calls + 1 return p == 1 and objs or houses end, GetObject = function(_, id) return posts[id] end}
'''
for a, g, n, avg, cur, cyc, rel, out, inp, fuel in FAC:
    mock += (f'outputs[{g}] = {{{{Product = {{Guid = {out}}}, Amount = 1}}}} for i = 1, {n} do objs[#objs+1] = {{GUID = {g}, IsBlueprint = false, Area = areas[{a}], Pausable = {{IsPaused = false}},'
             f'Factory = {{CycleTime = {cyc}, RelativeCycleTime = {rel}, Productivity = {avg / n}, CurrentProductivity = {cur / n}, FuelDurationPerTon = 120000,'
             f'Inputs = {{{f"{{Product = {{Guid = {inp}}}, Amount = 1}}" if inp else ""}}}}}}} end\n')
for a, g, n, empty in HOUSE:
    mock += f'for i = 1, {n} do houses[#houses+1] = {{GUID = {g}, IsBlueprint = false, Area = areas[{a}], Residence = {{IsAbandoned = i <= {empty}}}, Health = {{IsRuinStateActive = false}}}} end\n'
run(mock)

root = ET.parse(ROOT / 'mod/qol-stats-tango/data/infotips/export.bin.xml').getroot()
src = {}
for op in root.findall('ModOp')[1:]:
    tip = re.search(r"Guid='(\d+)'", op.get('Path')).group(1)
    src.setdefault(tip, []).extend(s.text for s in op.iter('Source'))
def show(tip, setup, nth=0):
    return run(setup + f' local r = {src[tip][nth]} local t = {{}} for i = 1, 7 do t[i] = tostring(r[i]) end return table.concat(t, " | ")')
fails = 0
def check(name, got, want):
    global fails
    ok = got == want; fails += not ok
    print('ok  ' if ok else 'FAIL', name, '->', got, '' if ok else f'(expected {want})')
G, R = "<font color='#6FCF5F'>", "<font color='#E05A4A'>"
sel = lambda i, o=1: f'Selection.Object = objs[{i}]; Selection.Object.Area = areas[{o}] ' if o == 1 else f'Selection.Object = objs[{i}] '
check('materials before first block', show('25000208', sel(7, 0), 1), '0 |  |  |  |  | 0 | 0')
check('planks in sawmill', show('25000208', 'RefGuid = 2174 '), f'1 | 12/12 | 0/0 | {G}+12</font> | – | 2174 | 0')
check('  raw material 1', show('25000208', '', 1), f'1 | 16,8/16,8 | 12/12 | {G}+4,8</font> | – | 2077 | 1')
check('  raw material 2', show('25000208', '', 2), '0 |  |  |  |  | 0 | 0')
check('wood in sawmill', show('25000206', 'RefGuid = 2077 '), f'1 | 16,8/16,8 | 12/12 | {G}+4,8</font> | – | 2077 | 0')
check('cockles in house', show('25000205', 'Selection.Object = houses[1] ProductGuid = 2097 '), f'1 | 5,3/5,3 | 6,4/6,4 | {R}-1,1</font> | – | 2097 | 0')
check('garum, need not researched', show('25000205', 'ProductGuid = 2139 '), '2 | 0/0 | 0/0 | 0 | – | 2139 | 0')
garum = show('25000205', 'researched = true GameClock.PlayTime = GameClock.PlayTime + 9000 ProductGuid = 2139 ')
check('garum, need researched', str(garum.startswith('1 | 0/0 | ') and '0/0 | 0/0' not in garum), 'True')
run('researched = false GameClock.PlayTime = GameClock.PlayTime + 9000')
check('trade good', show('25000151', 'RefGuid = 2088 '), '2 | 0/0 | 0/0 | 0 | – | 2088 | 0')
check('market in a house: a service, no rows', show('25000205', 'Selection.Object = houses[1] ProductGuid = 2671 '), '0 |  |  |  |  | 2671 | 0')
check('coal', show('25000151', 'RefGuid = 2085 '), f'1 | 5/11,2 | 3,5/5 | {G}+1,5</font> | – | 2085 | 0')
run('economy8515 = areas[8515].Economy')
storage = 'areas[8515].Economy = setmetatable({GetStorageTrend = function() return %s end, GetStorageAmount = function() return %s end, GetStorageCapacity = function() return 150 end}, {__index = areas[8451].Economy}) Selection.Object = {GUID = 5976, Area = areas[8515]} RefGuid = 2077 '
row = lambda trend, amount: show('25000151', storage % (trend, amount)).split(' | ')[4]
# the game's own trend is too coarse to tell trade from production, so it is not guessed from
check('no record yet: no guess', row(2, 80), '–')
check('no record yet: the balance is production and consumption', show('25000151', storage % (2, 80)).split(' | ')[3], f'{G}+6</font>')
# with the record of the script part
run('rec, built, sold = {}, 0, 0 require = function(n) assert(n == "qol-stats-tango") return {rate = function(id, g) return rec[id .. ":" .. g], built, sold end} end')
rate = lambda v, amount=80: (run(f'rec["8515:2077"] = {v}'), row(6, amount))[1]
check('record: small export', rate(-0.97), '-1')
check('record: small import with one decimal', rate(0.37), '+0,4')
check('record: large export', rate(-11.7), '-11,7')
check('record: nothing came or went', rate(0), '0')
check('record: export out of a full storage', rate(-3.2, 150), '-3,2')
check('record too short', rate('nil'), '–')
# sales and construction are tons in their own row, not a rate
extra = lambda b, so: (run(f'built, sold = {b}, {so}'), ' | '.join(show('25000151', storage % (0, 80)).split(' | ')[3:5]) + ' ' +
                       run(f'local r = {src["25000151"][0]} return r[8] .. " " .. r[9] .. " " .. r[10]'))[1]
run('rec["8515:2077"] = 0')
check('nothing sold or built: no row', extra(0, 0), f'{G}+6</font> | 0 0 0 t 0 t')
check('sales and construction leave the balance alone', extra(10, 42), f'{G}+6</font> | 0 1 42 t 10 t')
run('rec["8515:2077"] = nil')
check('a sale shows before the record is long enough for a rate', extra(0, 42), f'{G}+6</font> | – 1 42 t 0 t')
run('built, sold = 0, 0')
balance = lambda v, amount=80, good=2077: (run(f'rec["8515:{good}"] = {v}'), show('25000151', storage % (0, amount) + f'RefGuid = {good} ').split(' | ')[3])[1]
check('balance: the ship takes a part', balance(-5.5), f'{G}+0,5</font>'); check('balance: the ship takes too much', balance(-6.1), f'{R}-0,1</font>')
check('balance: the ship takes it all', balance(-6.03), '0'); check('balance: no ship', balance(0), f'{G}+6</font>')
check('balance: imports cover the shortage', balance(3, 80, 2079), '0'); check('balance: imports cover a part', balance(1, 80, 2079), f'{R}-2</font>')
run('rec["8515:2077"] = nil rec["8515:2079"] = 0')
run('areas[8515].Economy = economy8515')
check('build menu, other island', show('25000020', 'Selection.Object = objs[1] Area.Current = areas[8515] RefGuid = 5976 '), f'1 | 6/6 | 0/0 | {G}+6</font> | – | 2077 | 0')
check('shortage with a full storage is not red', show('25000151', storage % (0, 150) + 'RefGuid = 2079 ').split(' | ')[3], '-3')
check('shortage with room left is red', show('25000151', storage % (0, 80) + 'RefGuid = 2079 ').split(' | ')[3], f'{R}-3</font>')
run('rec = {}')
run('areas[8515].Economy = economy8515')
check('foreign island', show('25000151', 'Selection.Object = {Area = areas[1]} RefGuid = 2077 '), '0 |  |  |  |  | 2077 | 0')
check('English decimals', show('25000151', 'Language.TextLanguage = 0 GameClock.PlayTime = 9000 Selection.Object = houses[1] RefGuid = 2097 '), f'1 | 5.3/5.3 | 6.4/6.4 | {R}-1.1</font> | – | 2097 | 0')
# the stock of the island, only where the game's own tooltip does not show it already
stock = lambda tip, setup, nth=0: run(setup + f' local r = {src[tip][nth]} return r[11] .. " " .. r[12]')
check('stock: need in a house', stock('25000205', 'Selection.Object = houses[1] ProductGuid = 2097 '), '1 0/200')
check('stock: a service has none', stock('25000205', 'ProductGuid = 2671 '), '0 ')
check('stock: product of a building, the game shows it', stock('25000208', sel(7, 0) + 'RefGuid = 2174 ')[0], '0')
check('stock: raw material below the product, it has its own tooltip', stock('25000208', '', 1)[0], '0')
check('stock: raw material that does not exist', stock('25000208', '', 2), '0 ')
check('stock: raw material on its own, the game shows it', stock('25000206', 'RefGuid = 2077 ')[0], '0')
check('stock: trading post, the game shows it', stock('25000151', 'RefGuid = 2085 ')[0], '0')
check('stock: build menu', stock('25000020', 'Area.Current = areas[8515] RefGuid = 5977 '), '1 149/150')
check('stock: foreign island', stock('25000020', 'Area.Current = areas[1] RefGuid = 5977 '), '0 ')
run('Area.Current = areas[8451] amount77 = areas[8451].Economy.GetStorageAmount areas[8451].Economy.GetStorageAmount = function() return 41.6 end')
check('stock: whole tons', stock('25000205', 'ProductGuid = 2097 '), '1 42/200')
run('areas[8451].Economy.GetStorageAmount = function() error("no storage") end')
check('stock: unknown, no row', stock('25000205', 'ProductGuid = 2097 '), '0 ')
run('areas[8451].Economy.GetStorageAmount = amount77')
look = [(e.get('Type'), e.findtext('Text/TextId'), e.findtext('Text/Text'), e.findtext('LeftIcon/IconText'), e.findtext('Value/Text')) for e in root[0].iter('InfoElement') if e.findtext('.//Condition') == '{WBT[11]}']
check('stock: looks like the rows of the game', str(look), str([('SeparatorLine', '0', None, None, None), ('Subheader', '-6916792298682888435', None, None, None),
      ('TextValue', '0', '{AssetData(WBT[6]).Text}', '{AssetData(WBT[6]).Icon}', '{WBT[12]}')]))
def ship(x, scene='TransferGoods', session=1):
    return (f'scene = "{scene}" Area.Current = areas[8451] RefGuid = 2077 Selection.Object = setmetatable({{GUID = 1, SessionGuid = {session}, Position2D = {{x = {x}, y = 0}}}}, '
            '{__index = function() error("Weak reference to CConstructionArea was null.") end}) ')
run('Language.TextLanguage = 1')
GONE = '0 |  |  |  |  | 2077 | 0'
check('transfer: nearest trading post is 8515, not the island in view', show('25000151', ship(400), 1), f'1 | 6/6 | 0/0 | {G}+6</font> | – | 2077 | 0')
check('transfer: nearest trading post is 8451', show('25000151', ship(90), 1), f'1 | 16,8/16,8 | 12/12 | {G}+4,8</font> | – | 2077 | 0')
run('cargo = {HoveredIndex = -1, FocusedIndex = -1} ui = {Scenes = {TransferGoods = {SceneData = {ShipInventoryData = {Cargo = cargo}}}}}')
check('transfer: mouse on the island side', show('25000151', ship(400), 1), f'1 | 6/6 | 0/0 | {G}+6</font> | – | 2077 | 0')
check('transfer: mouse on the ship side, no rows', show('25000151', 'cargo.HoveredIndex = 0 ' + ship(400), 1)[:2], '0 ')
check('transfer: gamepad on the ship side, no rows', show('25000151', 'cargo.HoveredIndex = -1 cargo.FocusedIndex = 2 ' + ship(400), 1)[:2], '0 ')
run('cargo.FocusedIndex = -1')
check('transfer: post in another province is ignored', show('25000151', ship(100), 1), f'1 | 16,8/16,8 | 12/12 | {G}+4,8</font> | – | 2077 | 0')
check('ship cargo window: no rows', show('25000151', ship(90, 'OMShipUnit'), 1), GONE)
check('stock: goods transfer, island side', stock('25000151', ship(400), 1), '1 200/200')
check('stock: goods transfer, ship side', stock('25000151', 'cargo.HoveredIndex = 0 ' + ship(400), 1)[0], '0')
run('cargo.HoveredIndex = -1')
check('trading post window: no second block', show('25000151', 'scene = "OMKontorWarehouse" Selection.Object = objs[1] ', 1), GONE)
pause = 'for i, o in ipairs(objs) do if o.GUID == 5945 then o.Pausable.IsPaused = %s o.Factory.RelativeCycleTime = %d end end GameClock.PlayTime = GameClock.PlayTime + 9000 RefGuid = 2174 '
check('paused sawmills', show('25000151', pause % ('i % 2 == 0', 30000)), f'1 | 6/12 | 0/0 | {G}+6</font> | – | 2174 | 0')
run('for i, o in ipairs(objs) do if o.GUID == 5945 then o.Factory.CurrentProductivity = 0 o.Factory.Productivity = 0 end end')
check('no workers', show('25000151', pause % ('false', 0)), '1 | 0/12 | 0/0 | 0 | – | 2174 | 0')
run('for i, o in ipairs(objs) do if o.GUID == 5976 then o.Factory.RelativeCycleTime = 25210 o.Factory.ProductivityUpgrade = 0.4 o.Factory.CurrentProductivity = 1 end end Language.TextLanguage = 1 GameClock.PlayTime = GameClock.PlayTime + 9000')
check('boosted lumberjacks with a thinned forest keep their full rate', show('25000151', 'Selection.Object = objs[1] RefGuid = 2077 '), f'1 | 12/16,8 | 0/12 | {G}+12</font> | – | 2077 | 0')
# incidents: "possible" keeps the full rate, other losses still count
def event(guid, up, lasting='', boosts='', now=0.5):
    listed = lambda s: ', '.join(f'{{Guid = {g}, ProductivityIncrease = "{t}"}}' for g, t in (x.split('=') for x in s.split(',') if x))
    run(f'for i, o in ipairs(objs) do if o.GUID == 5976 and o.Area == areas[8515] then o.Factory.RelativeCycleTime = 60000 o.Factory.CurrentProductivity = {now} o.Factory.ProductivityUpgrade = {up} '
        f'o.Factory.GetProductivityUpgradeList = function(_, m) if m then return {{{listed(guid)}}} end return {{{listed(boosts)}}} end end end GameClock.PlayTime = GameClock.PlayTime + 9000')
    return show('25000020', 'Area.Current = areas[8515] RefGuid = 5976 ').split(' | ')[1]
check('illness', event('24207=-50 %', -0.5), '3/6')
check('boost of 20 % and danger nearby', event('30811=-25 %', -0.1, now=0.9), '5,4/7,2')
check('illness and danger nearby', event('24207=-50 %,30811=-25 %', -0.625, now=0.375), '2,3/6')
check('fire, boost of 20 and 40 %', event('23870=-100 %', -1, boosts='1=+20 %,2=+40 %', now=0), '0/9,6')
check('plague, a spreading illness', event('87505=-50 %', -0.5), '3/6')
check('inferno, a spreading fire', event('87503=-100 %', -1, now=0), '0/6')
check('fire under an edict', event('87473=-20 %,23870=-100 %', -1, now=0), '0/4,8')
run('for i, o in ipairs(objs) do o.Factory.BoostedModuleProductivity = 0.5 end')
check('fire, boosted fields', event('23870=-100 %', -1, now=0), '0/9')
run('for i, o in ipairs(objs) do o.Factory.BoostedModuleProductivity = nil end')
check('an edict is no incident', event('87473=-20 %', -0.2, now=0.8), '4,8/4,8')
check('illness under an edict', event('87473=-20 %,24207=-50 %', -0.6, now=0.4), '2,4/4,8')
def burner(guid, up, now):
    return run(f'for i, o in ipairs(objs) do if o.GUID == 5472 then o.Factory.ProductivityUpgrade = {up} o.Factory.CurrentProductivity = {now} o.Factory.GetProductivityUpgradeList = function(_, m) return m and {{{{Guid = {guid}, ProductivityIncrease = "x"}}}} or {{}} end end end '
               'local c = WBC(areas[8515]) return string.format("%.2f/%.2f", c.con[2085] or 0, c.conMax[2085])')
check('coal: an ill burner still burns all the time', burner(24207, -0.5, 0.5), '1.50/1.50')
check('coal: an ill burner with half its workers', burner(24207, -0.5, 0.25), '0.75/1.50')
check('coal: a burning one uses none', burner(23870, -1, 0), '0.00/1.50')
run('for i, o in ipairs(objs) do if o.GUID == 5472 then o.Factory.GetProductivityUpgradeList = nil o.Factory.ProductivityUpgrade = 0 o.Factory.CurrentProductivity = 1 end end')
run('for i, o in ipairs(objs) do if o.GUID == 5976 then o.Factory.GetProductivityUpgradeList = nil o.Factory.ProductivityUpgrade = 0.4 o.Factory.RelativeCycleTime = 25210 o.Factory.CurrentProductivity = 1 end end Area.Current = areas[8451] Selection.Object = objs[1] GameClock.PlayTime = GameClock.PlayTime + 9000')
check('cached between frames', run('WBF(1, 2077) local n = calls for i = 1, 50 do WBF(1, 2077) end return tostring(calls - n)'), '0')
print(run('local t = os.clock() for i = 1, 200 do GameClock.PlayTime = GameClock.PlayTime + 5000 WBF(1, 2077) end return string.format("%.2f ms per refresh", (os.clock() - t) * 5)'))

# missing trees lower what is possible
coal = lambda: run('return string.format("%.2f", WBC(areas[8451]).genMax[2085])')
burners = lambda what: run(f'for i, o in ipairs(objs) do if o.GUID == 5977 and o.Area == areas[8451] then {what} end end')
burners('o.Factory.ProductivityUpgrade = 0.4'); check('possible: full forest', coal(), '11.20')
burners('o.Factory.RelativeCycleTime = 25210 o.Factory.FreeAreaProductivityFactor = 0.85 break'); check('possible: a burner with 68 of 80 trees counts 85 %', coal(), '10.78')
burners('o.Factory.RelativeCycleTime = 21428 o.Factory.FreeAreaProductivityFactor = nil o.Factory.ProductivityUpgrade = nil')

# houses, burners, services and goods of other mods: the patch in assets.xml lists them in two assets for the scripts
run('''inputs, products, abstract, before = {}, {[900101] = 900201, [900102] = 900202, [900103] = 900203, [900104] = 900204, [2665] = 2097}, {[900205] = true}, #houses
Static.Factory.GetInputs = function(g) return inputs[g] end
GetProductFromNeed = function(need) return products[need] or 0 end GetProductAssetData = function(g) return {IsAbstract = abstract[g] or false} end
satisfied = 1 areas[8451].Economy.GetSatisfaction = function(_, pop, g) assert(pop) return g == 900202 and satisfied or 1 end
Unlock.IsUnlocked = function(_, g) if g == 900103 then return unlocked end return true end unlocked = false
for i = 1, 10 do houses[#houses+1] = {GUID = 900001, IsBlueprint = false, Area = areas[8451], Residence = {IsAbandoned = false}, Health = {IsRuinStateActive = false}} end
lists = function(rows) inputs[1980117010], outputs[1980117010] = {}, {} for i, r in ipairs(rows) do
  inputs[1980117010][i] = {Product = {Guid = r[2]}, Amount = r[3]} outputs[1980117010][i] = {Product = {Guid = r[1]}, Amount = r[4] or 900009} end end
again = function() WBF = nil WBC = nil end''')
eats = lambda g: (show('25000151', 'Selection.Object = objs[1] RefGuid = 1 GameClock.PlayTime = GameClock.PlayTime + 9000 '), run(f'return string.format("%.3f", WBC(areas[8451]).con[{g}] or 0)'))[1]
vanilla = eats(2097)
check('other mods: without the lists an unknown house eats nothing', eats(900201), '0.000')
# house, need, rate in units of 10 to the -7 with one more digit for needs that only a boost unlocks; difficulty 1.25
run('lists({{900001, 900101, 2000000}, {900001, 900102, 1000001}, {900001, 900103, 1000000}, {900001, 900199, 1000000}}) again()')
check('other mods: a new house eats', eats(900201), '0.250')
check('other mods: a need behind a boost', eats(900202), '0.125')
run('satisfied = 0'); check('other mods: the same without the boost', eats(900202), '0.000')
check('other mods: a need still locked', eats(900203), '0.000')
run('unlocked = true'); check('other mods: the same need unlocked', eats(900203), '0.125')
check('other mods: houses the lists do not name keep their needs', eats(2097), vanilla)
run('lists({{6475, 2665, 100000}, {6475, 900104, 1000000}}) again()')
check('other mods: a changed vanilla house, new need', eats(900204), run('return string.format("%.3f", 42 * 0.01 * 1.25)'))
check('other mods: a changed vanilla house, new rate', str(eats(2097) != vanilla), 'True')
run('lists({{6475, 900199, 100000}}) again()')
check('other mods: a vanilla house with a need nobody knows stays as it was', eats(2097), vanilla)
run('lists({{6475, 900104, 100000}}) outputs[1980117010] = nil again()')
check('other mods: half a list changes nothing', eats(2097), vanilla)
run('lists({{6475, 900104, 100000}, {6475, 900104, 100000}}) table.remove(inputs[1980117010], 1) again()')
check('other mods: lists that do not belong together change nothing', eats(2097), vanilla)
run('lists({}) again()'); check('other mods: an empty list changes nothing', eats(2097), vanilla)
# a house without needs of its own has those of the house it is derived from; it may be derived over several steps, in any order
heirs = lambda pairs, own='': run('inputs[1980117012] = {' + ','.join('{Product = {Guid = %s}, Amount = %s}' % p for p in pairs) + '} outputs[1980117012] = {' + own + '} again()')
run('for i = before + 1, #houses do houses[i].GUID = 900003 end lists({{900001, 900101, 2000000}})')
heirs([(900003, 900002), (900002, 900001), (900055, 900054)]); check('other mods: a house derived from a new one', eats(900201), '0.250')
heirs([(900002, 900001)]); check('other mods: derived from something unknown', eats(900201), '0.000')
run('levels = {} GetSatisfaction, areas[8451].Economy.GetSatisfaction = areas[8451].Economy.GetSatisfaction, function(_, pop, g) if g == 900201 then levels[pop] = true end return 1 end')
heirs([(900003, 900001)]); eats(1); check('other mods: population of a derived house', run('return tostring(next(levels))'), '900009')
run('levels = {}'); heirs([(900003, 900001)], '{Product = {Guid = 900003}, Amount = 900010}'); eats(1); check('other mods: a derived house with its own population', run('return tostring(next(levels)) .. tostring(next(levels, next(levels)))'), '900010nil')
run('lists({{900001, 900101, 2000000}, {900003, 900101, 1000000}})'); heirs([(900003, 900001)]); check('other mods: a derived house with its own needs', eats(900201), '0.125')
run('levels = {} lists({{900001, 900101, 2000000}, {900002, 900101, 1000000, 0}})')          # 900002 says nothing about its population
heirs([(900003, 900002), (900002, 900001)]); eats(1); check('other mods: population over several steps, the last one listed first', run('return tostring(next(levels)) .. tostring(next(levels, next(levels)))'), '900009nil')
check('other mods: needs over several steps, the last one listed first', eats(900201), '0.125')
heirs([(900003, 900002), (900002, 900003)]); check('other mods: derived in a circle, which does not hang', eats(900201), '0.125')
# a list of needs that refers to entries of the base only adds to them: 2 more in the last digit
run('lists({{900001, 900101, 2000000}, {900003, 900102, 1000002}, {900003, 900103, 1000003}})'); heirs([(900003, 900001)])
check('other mods: a derived house with one more need keeps those of its base', eats(900201) + ' ' + eats(900202) + ' ' + eats(900203), '0.250 0.125 0.125')
run('satisfied = 0 lists({{900001, 900101, 2000000}, {900003, 900102, 1000003}}) areas[8451].Economy.GetSatisfaction = GetSatisfaction'); heirs([(900003, 900001)])
check('other mods: the additional need may depend on a boost', eats(900201) + ' ' + eats(900202), '0.250 0.000'); run('satisfied = 1')
# 0 in the last list: the house has a list of its own, even if there are no goods in it
run('lists({{900001, 900101, 2000000}})'); heirs([(900003, 900001)], '{Product = {Guid = 900003}, Amount = 0}')
check('other mods: a derived house that only needs services', eats(900201), '0.000')
heirs([(900003, 900001)], '{Product = {Guid = 900001}, Amount = 0}'); check('other mods: derived from a house with its own list', eats(900201), '0.250')
run('levels = {} lists({{900003, 900101, 1000000, 0}}) areas[8451].Economy.GetSatisfaction = function(_, pop, g) if g == 900201 then levels[pop] = true end return 1 end')
heirs([(900003, 900002)], '{Product = {Guid = 900002}, Amount = 900010}'); eats(1)
check('other mods: population of a base that needs no goods', run('return tostring(next(levels)) .. tostring(next(levels, next(levels)))'), '900010nil'); run('areas[8451].Economy.GetSatisfaction = GetSatisfaction')
run('lists({{900001, 900101, 2000000}})'); heirs([(6475, 900001)]); check('other mods: a vanilla house made to derive from a new one', eats(900201), run('return string.format("%.3f", 42 * 0.02 * 1.25)'))
# houses of the game that another mod has freed from all needs are missing in the first list but not in the last one
freed = ','.join('{Product = {Guid = %s}, Amount = 1}' % h for h in (6475, 6414))
run('lists({{900001, 900101, 2000000}})'); heirs([], freed); check('other mods: vanilla houses without needs eat nothing', eats(2097) + ' ' + eats(900201), '0.000 0.000')
run('lists({})'); heirs([], freed); check('other mods: no house needs anything any more', eats(2097), '0.000')
run('for i = before + 1, #houses do houses[i].GUID = 900001 end areas[8451].Economy.GetSatisfaction = GetSatisfaction inputs[1980117012], outputs[1980117012] = nil, nil lists({}) again()')
check('other mods: a service, no rows', show('25000205', 'Selection.Object = houses[1] ProductGuid = 900205 '), '0 |  |  |  |  | 900205 | 0')
check('other mods: a new good has rows', show('25000205', 'ProductGuid = 900201 ')[:2], '2 ')
coal = lambda: run('return string.format("%.2f", WBC(areas[8451]).conMax[2085])')
run('objs[#objs+1] = {GUID = 900301, IsBlueprint = false, Area = areas[8451], Pausable = {IsPaused = false}, Factory = {CycleTime = 60000, RelativeCycleTime = 60000, Productivity = 1, CurrentProductivity = 1, FuelDurationPerTon = 120000, Inputs = {}}} outputs[900301] = {{Product = {Guid = 900201}, Amount = 1}}')
plain = re.search(r'gmatch\("([\d,]+)", "%d\+"\) do burners', (ROOT / 'mod/qol-stats-tango/qol-stats-tango/qol-stats-tango.lua').read_text(encoding='utf-8')).group(1).split(',')
burn = lambda *guids: (run('outputs[1980117011] = {' + ','.join('{Product = {Guid = %s}, Amount = 1}' % g for g in guids) + '} again()'), eats(1), float(coal()))[2]
known = burn(*plain)
check('other mods: a workshop that burns coal', f'{burn(*plain, 900301) - known:.2f}', '0.50')
heirs([(900301, 900302), (900302, 5947)]); check('other mods: a workshop derived from one that burns coal', f'{burn(*plain) - known:.2f}', '0.50'); run('inputs[1980117012] = nil')
check('other mods: workshops that no longer need coal', f'{burn(*(g for g in plain if g != "5947")) - known:.2f}', '-3.00')
check('other mods: without the list the known burners stay', f'{burn():.2f}', f'{known:.2f}')
run('objs[#objs] = nil for i = #houses, before + 1, -1 do houses[i] = nil end inputs, outputs[1980117010], outputs[1980117011] = {}, nil, nil Unlock.IsUnlocked = function() return true end again()'); eats(1)

# the record of what ships bring and take away: an island that makes 2, uses 1.05 and has a ship take the rest every 3 minutes
trade = (ROOT / 'mod/qol-stats-tango/qol-stats-tango/qol-stats-tango.lua').read_text(encoding='utf-8')
run('''GameSession = {SessionGUID = 1} GameClock = {CorporationTime = 1000000, PlayTime = 1}
A = {ID = 77, KontorID = 11, IsOwnedByCurrentParticipant = true} F, amount, room = {gen = {}, genMax = {}, con = {}, conMax = {}, flow = {}}, {}, 200
A.Economy = {GetStorageAmount = function(_, g) return math.floor(amount[g] or 0) end, GetStorageCapacity = function() return room end}
Participants = {GetCurrentParticipantGUID = 41, ControlledAreaList = {A}}
-- one own ship at the island's trading post; what it takes on leaves the storage, what a trader takes just leaves
slots, hold = {}, {} boat = {ID = 5, SessionGuid = 1, Position2D = {x = 10, y = 0}, ItemContainer = {
  GetStackGUID = function(_, i) return slots[i + 1] or 0 end, GetStackSize = function(_, i) return hold[slots[i + 1]] or 0 end}}
load = function(g, t) amount[g] = amount[g] - t if not hold[g] then slots[#slots + 1] = g end hold[g] = (hold[g] or 0) + t end
Properties.TradeRouteVehicle = 4
Scripts = {GetObject = function(_, id) return posts[id] end, GetObjectGroupByProperty = function(_, p) return p == 1 and {{Area = A}} or p == 4 and {boat} or {} end}
sent = {} system = {log = function(s) sent[#sent + 1] = s end}
good = function(g, gen, genMax, con, stock) F.gen[g] = gen F.genMax[g] = genMax F.con[g] = con F.conMax[g] = con F.flow[g] = gen - con amount[g] = stock end
-- half a second per tick; ship(minute) may change the amounts once a minute
play = function(minutes, ship) for t = 1, minutes * 120 do GameClock.CorporationTime = GameClock.CorporationTime + 500
  for g, v in pairs(F.flow) do local full = v > 0 and amount[g] >= room if not full then amount[g] = math.max(0, amount[g] + v / 120) end end
  if t % 120 == 0 and ship then ship(t / 120) end REC.Tick() end end''')
run('FAKE = function() return F end REC = (function() ' + trade.replace('WBC(area,', 'FAKE(area,') + '\nend)() REC.Load()')
rec = lambda g: run(f'local v = REC.rate("77", {g}) return v and string.format("%.1f", v) or "nil"')
run('good(2137, 2, 2, 1.05, 30) good(2156, 2, 2, 0.4, 10) good(2174, 12, 12, 0, 200) good(2141, 0, 0, 0.5, 90) good(2077, 6, 6, 0, 200) good(2112, 0, 0, 1.8, 200)')
SHIP = 'function(m) if m % 6 == 0 then amount[2137] = 30 end if m % 3 == 0 then load(2174, 36) amount[2112] = 200 end if m % 6 == 3 then load(2137, amount[2137] - 1) end end'
run(f'play(8, {SHIP})'); check('record: too short', rec(2137), 'nil')
run(f'play(32, {SHIP})')
near = lambda g, want: str(abs(float(rec(g)) - want) < 0.16)
check('record: bread export below 1', near(2137, -0.95), 'True'); check('record: goods without a ship', rec(2156) + ' ' + rec(2141), '0.0 0.0')
check('record: export out of a storage that is full most of the time', str(-13 < float(rec(2174)) < -10), 'True')
check('record: full storage, producers stopped', rec(2077), '0.0'); check('record: import into a full storage', near(2112, 1.8), 'True')
check('record: good the mod does not know', rec(999001), 'nil')
check('record: good nobody has', rec(2085), '0.0'); check('record: unknown island', run('return tostring(REC.rate("78", 2137))'), 'nil')
run('GameClock.CorporationTime = GameClock.CorporationTime - 900000'); check('record: an older save is loaded', rec(2137), 'nil')
run('play(12)'); check('record: starts anew', rec(2137), '0.0')
run('GameClock.CorporationTime = GameClock.CorporationTime + 600000'); check('record: long gap', rec(2137), 'nil')
# figures that are a little off are not trade: a new building delivers late, stores inside buildings fill up
run('GameClock.CorporationTime = GameClock.CorporationTime + 600000 F = {gen = {}, genMax = {}, con = {}, conMax = {}, flow = {}} amount = {}')
run('good(31695, 3, 3, 1, 20) good(2102, 5, 5, 4, 100) good(2088, 0, 0, 0, 50)')
run('play(15, function() amount[31695] = amount[31695] - 1.5 amount[2102] = amount[2102] - 1.2 end)')
check('record: deliveries behind the figures are no export', rec(31695) + ' ' + rec(2102), '0.0 0.0')
sold = lambda g: run(f'local s, b, so = REC.rate("77", {g}) return string.format("%.1f sold %.0f", s, so)')
run('play(1, function() amount[2102] = amount[2102] - 42 end) play(14)')
check('record: a trader takes 42 t: a sale, no export', sold(2102), '0.0 sold 42')
run('play(1, function() amount[2102] = 90 end) play(1) play(1, function() load(2102, 30) amount[2102] = amount[2102] - 12 end) play(2)')
check('record: what the ship takes on is export, the rest sold', str(abs(float(sold(2102).split()[2]) - 54) <= 1.5), 'True')
run('boat.SessionGuid = 2 play(1, function() load(2102, 20) end) play(2) boat.SessionGuid = 1')
check('record: a ship in another province took nothing here', str(abs(float(sold(2102).split()[2]) - 74) <= 1.5), 'True')
run('play(1, function() amount[2088] = amount[2088] + 3 end) play(2)')
check('record: a few tons of a good nobody makes', str(float(rec(2088)) > 0), 'True')
# building costs are told apart from what ships carry off
house, cost, n = re.search(r'[";](\d+):(2\d{3})=([1-9]\d*)[,;"]', trade[trade.index('local costs'):]).groups()
run(f'''Properties.Building = 3 buildings = {{}}
Scripts.GetObjectGroupByProperty = function(_, p) return p == 1 and {{{{Area = A}}}} or p == 3 and buildings or p == 4 and {{boat}} or {{}} end
F = {{gen = {{}}, genMax = {{}}, con = {{}}, conMax = {{}}, flow = {{}}}} amount = {{}} good({cost}, 0, 0, 0, 1000)
build = function(k, blueprint) for i = 1, k do buildings[#buildings+1] = {{GUID = {house}, Area = A, IsBlueprint = blueprint or false}} end end
take = function(g, t) amount[g] = amount[g] - t end
REC.Load() play(32)''')
parts = lambda g: run(f'local s, b, so = REC.rate("77", {g}) return string.format("%.1f built %.0f sold %.0f", s * 30, b, so)')
k = 20; t = k * int(n)
run(f'build({k}) take({cost}, {t}) play(2)'); check('building: its cost is no export', parts(cost), f'0.0 built {t} sold 0')
run(f'build({k}, true) take({cost}, {t}) play(2)'); check('building: a blueprint costs nothing', parts(cost), f'0.0 built {t} sold {t}')
run(f'build({k}) take({cost}, {t}) load({cost}, 30) play(2)'); check('building: a ship loads at the same time', parts(cost), f'-30.0 built {2 * t} sold {t}')
run(f'take({cost}, {t}) play(0.5) build({k}) play(2)'); check('building: seen a moment after the goods left', parts(cost), f'-30.0 built {3 * t} sold {t}')
run(f'buildings = {{}} play(2)'); check('building: demolished', parts(cost), f'-30.0 built {3 * t} sold {t}')
# a good and a building of another mod: the good is listed by the patch, the costs come from the game
run('''inputs[1980117011] = {{Product = {Guid = 900201}, Amount = 1}} asked = 0
inputs[1980117012] = {{Product = {Guid = 900207}, Amount = 900206}, {Product = {Guid = 900206}, Amount = 900201}}
ToolOneHelper.GetBuildCost = function(_, g) asked = asked + 1 return {Costs = g == 900401 and {{ProductGUID = 1010017, Amount = 500}, {ProductGUID = 900201, Amount = 7}} or {}} end
good(900201, 0, 0, 0, 500) good(900207, 0, 0, 0, 500) buildings = {} REC.Load() play(32)''')
run('play(1, function() load(900201, 60) end) play(2)'); check('other mods: a ship takes a new good', parts(900201), '-60.0 built 0 sold 0')
run('for i = 1, 10 do buildings[i] = {GUID = 900401, Area = A, IsBlueprint = false} end take(900201, 70) play(2)')
check('other mods: a new building costs a new good', parts(900201), '-60.0 built 70 sold 0')
run('play(1, function() load(900207, 60) end) play(2)'); check('other mods: a ship takes a derived good', parts(900207), '-60.0 built 0 sold 0')
check('other mods: the game is asked once per kind of building', run('return tostring(asked)'), '1')
check('record: no errors', run('return table.concat(sent, " / ")'), '')
import time; t = time.perf_counter()
for _ in range(100): show('25000208', 'RefGuid = 2174 ')
print(f'{(time.perf_counter() - t) * 10:.2f} ms to compile and evaluate a tooltip expression')
sys.exit(fails)
