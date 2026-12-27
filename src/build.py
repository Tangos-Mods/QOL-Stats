"""Builds the mod files from the game's own data. Usage: build.py <assets.xml> [--debug] [--live <Live-Stats-Dashboard>]

assets.xml: data/base/config/export/assets.xml out of the game's .rda archives, not part of this repository.
--debug shows Lua errors in the tooltips.
--live also brings the calculation of the live mod up to date; its repository is given."""
import json, pathlib, re, sys
from xml.sax.saxutils import escape

ROOT = pathlib.Path(__file__).resolve().parent.parent
DEBUG = '--debug' in sys.argv
LABEL, ROWS = 1980117000, 1980117001          # text "Bilanz" in every language, shared rows; own range 1980117000-1980117999
NEEDS, MORE, HEIRS = 1980117010, 1980117011, 1980117012          # never built: they carry lists from assets.xml to the scripts, see carriers()
GEAR, SHOP, SHIP, BALANCE_TEXT, IN_STOCK = 80233, 29310, 42764, '-6910768626546451500', '-6916792298682888435'
MONEY, BUILD = 1010017, 29309                 # assets whose icons mark what was sold and what went into buildings

def house_table(path):
    """house:population:product=rate[/need],... per house type; a negative rate marks needs that only a boost unlocks,
    the need is given where it has to be unlocked first."""
    assets = {}
    for m in re.finditer(r'<Asset>(.*?)</Asset>', open(path, encoding='utf-8').read(), re.S):
        g = re.search(r'<GUID>(\d+)</GUID>', m.group(1))
        if g: assets[g.group(1)] = m.group(1)
    out = []
    for guid, a in assets.items():
        r = re.search(r'<Residence7>(.*?)</Residence7>', a, re.S)
        if not r: continue
        needs = []
        for item in re.findall(r'<Item>(.*?)</Item>', re.search(r'<NeedsList>(.*?)</NeedsList>', r.group(1), re.S).group(1), re.S):
            rate = re.search(r'<NeedConsumptionRate>([\d.]+)', item)
            if not rate: continue
            need = re.search(r'<Need>(\d+)', item).group(1)
            product = re.search(r'<NeedProduct>(\d+)', assets[need]).group(1)
            needs.append(f'{product}={"-" if "IsOnlyAvailableThroughBuff" in item else ""}{rate.group(1)}'
                         + (f'/{need}' if '<DefaultLockedState>1' in assets[need] else ''))
        out.append(f'{guid}:{re.search(r"<PopulationLevel>(\d+)", r.group(1)).group(1)}:{",".join(needs)}')
    return ';'.join(out)

def fuel_users(path):
    """Production buildings that burn coal; the game reports a burning time for all others too."""
    text = open(path, encoding='utf-8').read()
    return ','.join(re.search(r'<GUID>(\d+)', a).group(1) for a in re.findall(r'<Asset>(.*?)</Asset>', text, re.S) if '<NeedsFuelInput>1' in a)

def services(path):
    """Products no storage ever holds, such as the market or the tavern a house needs."""
    text = open(path, encoding='utf-8').read()
    return ','.join(re.search(r'<GUID>(\d+)', a).group(1) for a in re.findall(r'<Asset>(.*?)</Asset>', text, re.S)
                    if re.search(r'<Product>(?:(?!</Product>).)*<IsAbstract>1', a, re.S))

def goods(path):
    """Everything an island can have in stock."""
    text = open(path, encoding='utf-8').read()
    return ','.join(re.search(r'<GUID>(\d+)', a).group(1) for a in re.findall(r'<Asset>(.*?)</Asset>', text, re.S)
                    if '<Template>Product<' in a and '<StorageLevel>Building<' in a and '<IsAbstract>1' not in a)

def costs(path):
    """building:good=tons,... what placing a building takes out of the storages."""
    assets = {}
    for a in re.findall(r'<Asset>(.*?)</Asset>', open(path, encoding='utf-8').read(), re.S):
        g = re.search(r'<GUID>(\d+)', a)
        if g: assets[g.group(1)] = a
    stored = set(goods(path).split(','))
    out = []
    for guid, a in assets.items():
        cost = None
        while a and not cost:                               # variants of a building inherit its costs
            cost = re.search(r'<Cost>(.*?)</Cost>', a, re.S)
            base = re.search(r'<BaseAssetGUID>(\d+)', a)
            a = assets.get(base.group(1)) if base else None
        if not cost: continue
        per = re.search(r'<ItemsPerCost>(\d+)', cost.group(1))
        items = [f'{g}={int(n) / int(per.group(1) if per else 1):g}'
                 for g, n in re.findall(r'<Ingredient>(\d+)</Ingredient>\s*<Amount>(\d+)</Amount>', cost.group(1)) if g in stored]
        if items: out.append(guid + ':' + ','.join(items))
    return ';'.join(out)

def events(path):
    """buff=loss in percent: what incidents take from production buildings for a while."""
    assets = {}
    for a in re.findall(r'<Asset>(.*?)</Asset>', open(path, encoding='utf-8').read(), re.S):
        g = re.search(r'<GUID>(\d+)', a)
        if g: assets[g.group(1)] = a
    out = []
    for guid, a in assets.items():
        base = re.search(r'<BaseAssetGUID>(\d+)', a)          # infections that spread inherit their loss
        if base: a += assets.get(base.group(1), '')
        loss = re.search(r'<ProductivityUpgrade>\s*<Value>-(\d+)</Value>\s*<Percental>1', a)
        if loss and re.search(r'<Template>IncidentInfection<|<SourceCategory>(Threat|MajorIncident|Volcano)<', a): out.append(guid + '=' + loss.group(1))
    return ','.join(out)

def carriers(needs, more, heirs, anchor, name, rows):
    """Patch that collects what the scripts cannot look up in the game, after all other mods have changed assets.xml.

    Scripts read whole numbers from the recipe of a building, so three buildings nobody can build carry the lists:
    needs  input i: need = rate in units of 10^-7 with one more digit: 1 if only a boost unlocks the need, 2 more if the list refers to
           entries of the house it is derived from; output i: house = population
    more   inputs: everything an island can have in stock; outputs: production buildings that burn coal
    heirs  inputs: asset = the one it is derived from, unless it says itself that it is none of the above; outputs: house = its population,
           and once more = 0 if it has a list of needs that does not refer to its base"""
    item = lambda good, amount: f'<Item><Product>{good}</Product><Amount>{amount}</Amount></Item>'
    value = lambda path: f'<ModValue Insert="{path}" />'
    asset = lambda guid, name: (f'<Asset><Template>Production</Template><Values><Standard><GUID>{guid}</GUID><Name>{name}</Name></Standard>'
                                '<FactoryBase><FactoryInputs /><FactoryOutputs /></FactoryBase></Values></Asset>')
    # Content and not a ModValue: the loader inside the game (3.0.2) lets a ModValue insert only its first match
    collect = lambda guid, side, found: f'<ModOp Add="//Values[Standard/GUID=\'{guid}\']/FactoryBase/Factory{side}" Content="{found}" />'
    return '\n'.join([
        f'<ModOp Append="//Asset[Values/Standard/GUID=\'{anchor}\']">{asset(needs, name + " Needs")}{asset(more, name + " Goods")}{asset(heirs, name + " Heirs")}</ModOp>',
        '<ModOp Add="//Values/Residence7/NeedsList/Item[Need and NeedConsumptionRate]"><' + rows + '>'
        + item(value('../../../Need/text()'), value("round(../../../NeedConsumptionRate * 10000000) * 10 + count(../../../IsOnlyAvailableThroughBuff[.='1']) + 2 * count(../../../../Item[VectorElement/InheritedIndex][1])"))
        + item(value('../../../../../../Standard/GUID/text()'), value('../../../../../PopulationLevel/text()')) + '</' + rows + '></ModOp>',
        '<ModOp Add="//Values[Product/StorageLevel=\'Building\' and not(Product/IsAbstract=\'1\')]"><' + rows + '>'
        + item(value('../../../Standard/GUID/text()'), 1) + '</' + rows + '></ModOp>',
        '<ModOp Add="//Values[FactoryBase/NeedsFuelInput=\'1\']"><' + rows + '>' + item(value('../../../Standard/GUID/text()'), 1) + '</' + rows + '></ModOp>',
        '<ModOp Add="//Asset[BaseAssetGUID]/Values[not(FactoryBase/NeedsFuelInput=\'0\') and not(Product/IsAbstract=\'1\') and not(Product/StorageLevel!=\'Building\')]"><' + rows + 'Base>'
        + item(value('../../../Standard/GUID/text()'), value('../../../../BaseAssetGUID/text()')) + '</' + rows + 'Base></ModOp>',
        '<ModOp Add="//Values[Residence7/PopulationLevel]"><' + rows + 'Level>'
        + item(value('../../../Standard/GUID/text()'), value('../../../Residence7/PopulationLevel/text()')) + '</' + rows + 'Level></ModOp>',
        '<ModOp Add="//Values[Residence7/NeedsList and not(Residence7/NeedsList/Item/VectorElement/InheritedIndex)]"><' + rows + 'Level>'
        + item(value('../../../Standard/GUID/text()'), 0) + '</' + rows + 'Level></ModOp>',
        collect(needs, 'Inputs', '//NeedsList/Item/' + rows + '/Item[1]'), collect(needs, 'Outputs', '//NeedsList/Item/' + rows + '/Item[2]'),
        collect(more, 'Inputs', '//Values[Product]/' + rows + '/Item'), collect(more, 'Outputs', '//Values[FactoryBase]/' + rows + '/Item'),
        collect(heirs, 'Inputs', '//Values/' + rows + 'Base/Item'), collect(heirs, 'Outputs', '//Values/' + rows + 'Level/Item'),
        *(f'<ModOp Remove="//{rows}{end}" />' for end in ('', 'Base', 'Level'))])

calc = ((ROOT / 'src/calc.lua').read_text(encoding='utf-8')
        .replace('@HOUSES@', house_table(sys.argv[1])).replace('@FUEL@', fuel_users(sys.argv[1])).replace('@SERVICES@', services(sys.argv[1])).replace('@EVENTS@', events(sys.argv[1])))
inside = lambda text, needs, more, heirs: text.replace('@NEEDS@', str(needs)).replace('@MORE@', str(more)).replace('@HEIRS@', str(heirs))
shared_calc, calc = calc, inside(calc, NEEDS, MORE, HEIRS)
inline = ' '.join(l.strip() for l in calc.splitlines() if l.strip() and not l.strip().startswith('--'))
assert not re.search(r'[{}~]', inline), 'braces and tildes have a meaning in tooltip expressions'

STYLE = '<Style />'
def group(*conditions):
    c = ''.join('<VisibilityElement Type="Condition"><CompareOperator /><ResultType>Int</ResultType>'
                f'<ExpectedValueInt>{v}</ExpectedValueInt><Condition>{escape(e)}</Condition></VisibilityElement>' for e, v in conditions)
    return f'<VisibilityElement Type="Group">{c}<OperatorType /></VisibilityElement>'

def row(vis, text='', value='', icon='', ricon=''):
    return (f'<InfoElement Type="TextValue">{vis}<LeftIcon>{icon}{STYLE}</LeftIcon>'
            f'<Text><TextId>0</TextId><Text>{escape(text)}</Text>{STYLE}</Text><RightIcon>{ricon}{STYLE}</RightIcon>'
            f'<Value><TextId>0</TextId><Text>{escape(value)}</Text>{STYLE}</Value><Warning /><BackgroundType /></InfoElement>')

guid = lambda g: f'<IconGUID>{g}</IconGUID>'
line = lambda vis: f'<InfoElement Type="SeparatorLine">{vis}<Text><TextId>0</TextId>{STYLE}</Text></InfoElement>'

full, only = ('{WBT[1]}', 1), ('{WBT[1]}', 2)
stock = ('{WBT[11]}', 1)
main, raw = ('{WBT[7]}', 0), ('{WBT[7]}', 1)     # raw materials show their own icon instead of the gear
own = '<IconText>{AssetData(WBT[6]).Icon}</IconText>'
shared = ''.join([
    line(group(full)), line(group(only)),
    row(group(full, main), '{WBT[2]}', '{WBT[3]}', guid(GEAR), guid(SHOP)),
    row(group(full, raw), '{WBT[2]}', '{WBT[3]}', own, guid(SHOP)),
    row(group(full), f'{{AssetData({LABEL}).Text}} {{WBT[4]}}', '{WBT[5]}', '', guid(SHIP)),
    row(group(only, main), '', '{WBT[5]}', '', guid(SHIP)),
    row(group(only, raw), '', '{WBT[5]}', own, guid(SHIP)),
    row(group(('{WBT[8]}', 1)), '{WBT[9]}', '{WBT[10]}', guid(MONEY), guid(BUILD)),
    # the island's stock, in the words and the look of the game's own rows
    line(group(stock)), f'<InfoElement Type="Subheader">{group(stock)}<Icon>{STYLE}</Icon><Text><TextId>{IN_STOCK}</TextId>{STYLE}</Text></InfoElement>',
    row(group(stock), '{AssetData(WBT[6]).Text}', '{WBT[12]}', own),
    row(group(('{WBT[1]}', 9)), 'Warenbilanz: {WBT[2]}') if DEBUG else '',
])
template = (f'<ModOp Type="add" Path="//InfoTips"><InfoTipData><Guid>{ROWS}</Guid><IsTemplate>True</IsTemplate><Owner />{shared}'
            f'<Variables><None><ID>{ROWS}</ID><Name>WBT</Name></None></Variables></InfoTipData></ModOp>')

def use(source):
    return (f'<InfoElement Type="Template">{group()}<TemplateGUID>{ROWS}</TemplateGUID><Variables><None><ID>{ROWS}</ID>'
            f'<Name>WBT</Name><Source>{escape(source)}</Source></None></Variables></InfoElement>')

FAIL = f'return table.pack({9 if DEBUG else 0}, {"tostring(r)" if DEBUG else chr(34) * 2}, "", "", "", 0, 0, 0, "", "", 0, "")'
def good(mode, var, stock=False):
    """stock: also show the island's stock, for tooltips where the game does not show it itself."""
    return use(f'(function(g) local ok, r = pcall(function() {inline} return WBF({mode}, g) end) '
               f'if ok then r[7] = 0 {"" if stock else "r[11] = 0 "}return r end {FAIL} end)({var})')

def material(i):
    """Row block for the i-th raw material of the selected building; relies on the function the first block defined."""
    return use('(function(i) local ok, r = pcall(function() local n = 0 '
               'for _, p in pairs(Selection.Object.Factory.Inputs) do n = n + 1 '
               'if n == i then local t = WBF(1, p.Product.Guid) t[7] = 1 t[11] = 0 return t end end '
               'return table.pack(0, "", "", "", "", 0, 0, 0, "", "", 0, "") end) '
               f'if ok then return r end return table.pack(0, "", "", "", "", 0, 0, 0, "", "", 0, "") end)({i})')

TREND = '{Selection.Object.Area.Economy:GetStorageTrend(RefGuid) ~SignedRounded}'
CYCLE = '{Static.Factory.GetCycleTime(RefGuid) ~Time}'
targets = [
    ("//InfoTipData[Guid='25000208']/InfoElement[last()]", good(1, 'RefGuid') + ''.join(material(i) for i in range(1, 7))),  # product in a building
    ("//InfoTipData[Guid='25000206']/InfoElement[last()]", good(1, 'RefGuid')),      # raw material in a building
    ("//InfoTipData[Guid='25000205']/InfoElement[last()]", good(1, 'ProductGuid', True)),  # need in a house
    (f"//InfoTipData[Guid='25000151']//InfoElement[Value/Text='{TREND}']", good(1, 'RefGuid')),  # good in the trading post
    ("//InfoTipData[Guid='25000151']/InfoElement[2]", good(3, 'RefGuid', True)),           # good in the transfer window, a ship is selected
    (f"//InfoTipData[Guid='25000020']//InfoElement[Value/Text='{CYCLE}']", good(2, 'Static.Factory.GetOutputs(RefGuid)[1].Product.Guid', True)),  # build menu
]
ops = [template] + [f'<ModOp Type="addNextSibling" Path="{p}">{b}</ModOp>' for p, b in targets]
def write(p, s):
    (ROOT / p).parent.mkdir(parents=True, exist_ok=True)
    (ROOT / p).write_text(s, encoding='utf-8', newline='\n')
write('mod/qol-stats-tango/data/infotips/export.bin.xml', '<ModOps>\n' + '\n'.join(ops) + '\n</ModOps>\n')
write('mod/qol-stats-tango/data/base/config/export/assets.xml',
      f'<ModOps>\n<ModOp Type="addNextSibling" GUID="115266">\n<Asset><Template>Text</Template><Values><Standard><GUID>{LABEL}</GUID>'
      f'<Name>QOL Stats Label</Name></Standard><Text><OasisId>{BALANCE_TEXT}</OasisId></Text></Values></Asset>\n</ModOp>\n{carriers(NEEDS, MORE, HEIRS, LABEL, "QOL Stats", "QolRow")}\n</ModOps>\n')
write('mod/qol-stats-tango/LICENSE.txt', 'QOL Stats (Tango). Copyright (c) 2026 Pankraz01 (Tango_CGN). Source: https://github.com/Tangos-Mods/QOL-Stats\n\n' + (ROOT / 'LICENSE').read_text(encoding='utf-8'))
# the record of what ships bring and take away; the tooltips ask it by its module name
write('mod/qol-stats-tango/qol-stats-tango/qol-stats-tango.lua', '-- Copyright (c) 2026 Pankraz01 (Tango_CGN). GPL-3.0, see LICENSE.txt. Source: https://github.com/Tangos-Mods/QOL-Stats\n' + calc + '\n'
      + (ROOT / 'src/trade.lua').read_text(encoding='utf-8').replace('@GOODS@', goods(sys.argv[1])).replace('@COSTS@', costs(sys.argv[1])).replace('@MORE@', str(MORE)).replace('@HEIRS@', str(HEIRS)))
setup = {'RequiresNewGame': False, 'SafeToRemove': True, 'Multiplayer': True, 'Campaign': True}
write('mod/qol-stats-tango/modinfo.json', json.dumps({
    'Anno': 8, 'Version': '1.2.0', 'ModID': 'qol-stats-tango', 'Difficulty': 'unchanged',
    'Dependencies': {'LoadAfter': ['*']},           # the lists for the scripts need what other mods add
    'Category': {'English': 'UI', 'German': 'Oberfläche'},
    'ModName': {'English': 'QOL Stats (Tango)', 'German': 'QOL Stats (Tango)'},
    'Description': {
        'English': 'Shows production, consumption, balance and imports per minute for the current island when you hover a good.',
        'German': 'Zeigt beim Überfahren einer Ware Produktion, Verbrauch, Bilanz und Importe pro Minute für die aktuelle Insel.'},
    'GameSetup': setup,
    'Scripts': {'Modules': ['qol-stats-tango/qol-stats-tango.lua'], 'Init': 'QolStats = require("qol-stats-tango")',
                'Load': 'QolStats.Load()', 'Tick': 'QolStats.Tick()'}}, ensure_ascii=False, indent=2) + '\n')
print('tooltip expression', len(inline), 'chars; patch', (ROOT / 'mod/qol-stats-tango/data/infotips/export.bin.xml').stat().st_size, 'bytes; debug', DEBUG)

if '--live' in sys.argv:
    # the live mod takes the calculation without the tooltip part and carries its own lists, so that it works on its own
    LIVE = pathlib.Path(sys.argv[sys.argv.index('--live') + 1]) / 'mod/live-stats-dashboard-tango'
    needs, more, heirs = 1980117020, 1980117021, 1980117022
    part = inside(shared_calc, needs, more, heirs)
    part = part[:part.index('  local function num(v)')].rstrip() + '\n\n  DBB = function(guid)          -- does it burn coal?\n    if not learned then learned = try(learn) == true end\n    return burners[guid] == true\n  end\nend\n'
    part = re.sub(r'  local services = .*?\n(?=  local events)', '', part, flags=re.S)
    part = re.sub(r'  local cache = .*?\n(?=  -- Houses and workshops)', '\n', part, flags=re.S)
    part = part.replace('WBF == nil', 'DBC == nil').replace('WBC', 'DBC')
    assert 'WB' not in part and 'service' not in part
    file = LIVE / 'live-stats-dashboard/live-stats-dashboard.lua'
    text = file.read_text(encoding='utf-8')
    file.write_text(text[:text.index('if DB')] + part + '\n' + text[text.index('-- Only reads values and writes them'):], encoding='utf-8', newline='\n')
    assets = LIVE / 'data/base/config/export/assets.xml'
    assets.parent.mkdir(parents=True, exist_ok=True)
    assets.write_text(f'<ModOps>\n{carriers(needs, more, heirs, 115266, "Live Stats Dashboard", "DashRow")}\n</ModOps>\n', encoding='utf-8', newline='\n')
