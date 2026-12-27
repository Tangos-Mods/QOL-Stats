"""Builds the mod files from the game's own data. Usage: build.py <assets.xml> [--debug]

assets.xml: data/base/config/export/assets.xml out of the game's .rda archives, not part of this repository.
--debug shows Lua errors in the tooltips."""
import json, pathlib, re, sys
from xml.sax.saxutils import escape

ROOT = pathlib.Path(__file__).resolve().parent.parent
DEBUG = '--debug' in sys.argv
LABEL, ROWS = 1980117000, 1980117001          # text "Bilanz" in every language, shared rows; own range 1980117000-1980117999
GEAR, SHOP, SHIP, BALANCE_TEXT = 80233, 29310, 42764, '-6910768626546451500'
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

calc = ((ROOT / 'src/calc.lua').read_text(encoding='utf-8')
        .replace('@HOUSES@', house_table(sys.argv[1])).replace('@FUEL@', fuel_users(sys.argv[1])).replace('@SERVICES@', services(sys.argv[1])).replace('@EVENTS@', events(sys.argv[1])))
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
    row(group(('{WBT[1]}', 9)), 'Warenbilanz: {WBT[2]}') if DEBUG else '',
])
template = (f'<ModOp Type="add" Path="//InfoTips"><InfoTipData><Guid>{ROWS}</Guid><IsTemplate>True</IsTemplate><Owner />{shared}'
            f'<Variables><None><ID>{ROWS}</ID><Name>WBT</Name></None></Variables></InfoTipData></ModOp>')

def use(source):
    return (f'<InfoElement Type="Template">{group()}<TemplateGUID>{ROWS}</TemplateGUID><Variables><None><ID>{ROWS}</ID>'
            f'<Name>WBT</Name><Source>{escape(source)}</Source></None></Variables></InfoElement>')

FAIL = f'return table.pack({9 if DEBUG else 0}, {"tostring(r)" if DEBUG else chr(34) * 2}, "", "", "", 0, 0, 0, "", "")'
def good(mode, var):
    return use(f'(function(g) local ok, r = pcall(function() {inline} return WBF({mode}, g) end) '
               f'if ok then r[7] = 0 return r end {FAIL} end)({var})')

def material(i):
    """Row block for the i-th raw material of the selected building; relies on the function the first block defined."""
    return use('(function(i) local ok, r = pcall(function() local n = 0 '
               'for _, p in pairs(Selection.Object.Factory.Inputs) do n = n + 1 '
               'if n == i then local t = WBF(1, p.Product.Guid) t[7] = 1 return t end end '
               'return table.pack(0, "", "", "", "", 0, 0, 0, "", "") end) '
               f'if ok then return r end return table.pack(0, "", "", "", "", 0, 0, 0, "", "") end)({i})')

TREND = '{Selection.Object.Area.Economy:GetStorageTrend(RefGuid) ~SignedRounded}'
CYCLE = '{Static.Factory.GetCycleTime(RefGuid) ~Time}'
targets = [
    ("//InfoTipData[Guid='25000208']/InfoElement[last()]", good(1, 'RefGuid') + ''.join(material(i) for i in range(1, 7))),  # product in a building
    ("//InfoTipData[Guid='25000206']/InfoElement[last()]", good(1, 'RefGuid')),      # raw material in a building
    ("//InfoTipData[Guid='25000205']/InfoElement[last()]", good(1, 'ProductGuid')),  # need in a house
    (f"//InfoTipData[Guid='25000151']//InfoElement[Value/Text='{TREND}']", good(1, 'RefGuid')),  # good in the trading post
    ("//InfoTipData[Guid='25000151']/InfoElement[2]", good(3, 'RefGuid')),           # good in the transfer window, a ship is selected
    (f"//InfoTipData[Guid='25000020']//InfoElement[Value/Text='{CYCLE}']", good(2, 'Static.Factory.GetOutputs(RefGuid)[1].Product.Guid')),  # build menu
]
ops = [template] + [f'<ModOp Type="addNextSibling" Path="{p}">{b}</ModOp>' for p, b in targets]
def write(p, s):
    (ROOT / p).parent.mkdir(parents=True, exist_ok=True)
    (ROOT / p).write_text(s, encoding='utf-8', newline='\n')
write('mod/qol-stats-tango/data/infotips/export.bin.xml', '<ModOps>\n' + '\n'.join(ops) + '\n</ModOps>\n')
write('mod/qol-stats-tango/data/base/config/export/assets.xml',
      f'<ModOps>\n<ModOp Type="addNextSibling" GUID="115266">\n<Asset><Template>Text</Template><Values><Standard><GUID>{LABEL}</GUID>'
      f'<Name>QOL Stats Label</Name></Standard><Text><OasisId>{BALANCE_TEXT}</OasisId></Text></Values></Asset>\n</ModOp>\n</ModOps>\n')
write('mod/qol-stats-tango/LICENSE.txt', 'QOL Stats (Tango). Copyright (c) 2026 Pankraz01 (Tango_CGN). Source: https://github.com/Tangos-Mods/QOL-Stats\n\n' + (ROOT / 'LICENSE').read_text(encoding='utf-8'))
# the record of what ships bring and take away; the tooltips ask it by its module name
write('mod/qol-stats-tango/qol-stats-tango/qol-stats-tango.lua', '-- Copyright (c) 2026 Pankraz01 (Tango_CGN). GPL-3.0, see LICENSE.txt. Source: https://github.com/Tangos-Mods/QOL-Stats\n' + calc + '\n'
      + (ROOT / 'src/trade.lua').read_text(encoding='utf-8').replace('@GOODS@', goods(sys.argv[1])).replace('@COSTS@', costs(sys.argv[1])))
setup = {'RequiresNewGame': False, 'SafeToRemove': True, 'Multiplayer': True, 'Campaign': True}
write('mod/qol-stats-tango/modinfo.json', json.dumps({
    'Anno': 8, 'Version': '1.1.0', 'ModID': 'qol-stats-tango', 'Difficulty': 'unchanged',
    'Category': {'English': 'UI', 'German': 'Oberfläche'},
    'ModName': {'English': 'QOL Stats (Tango)', 'German': 'QOL Stats (Tango)'},
    'Description': {
        'English': 'Shows production, consumption, balance and imports per minute for the current island when you hover a good.',
        'German': 'Zeigt beim Überfahren einer Ware Produktion, Verbrauch, Bilanz und Importe pro Minute für die aktuelle Insel.'},
    'GameSetup': setup,
    'Scripts': {'Modules': ['qol-stats-tango/qol-stats-tango.lua'], 'Init': 'QolStats = require("qol-stats-tango")',
                'Load': 'QolStats.Load()', 'Tick': 'QolStats.Tick()'}}, ensure_ascii=False, indent=2) + '\n')
print('tooltip expression', len(inline), 'chars; patch', (ROOT / 'mod/qol-stats-tango/data/infotips/export.bin.xml').stat().st_size, 'bytes; debug', DEBUG)
