"""Checks the lists the patch of assets.xml collects for the scripts. Usage: test_patch.py <assets.xml>; needs Windows PowerShell.

On the plain game they have to match the tables build.py has put into the script; a made-up other mod has to show up as well."""
import pathlib, re, subprocess, sys, tempfile
import xml.etree.ElementTree as ET
ROOT = pathlib.Path(__file__).resolve().parent.parent
MOD = ROOT / 'mod/qol-stats-tango'
def lists(*loader):
    with tempfile.TemporaryDirectory() as d:
        out = pathlib.Path(d) / 'lists.xml'
        log = subprocess.run(['powershell', '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', str(ROOT / 'src/test_patch.ps1'), sys.argv[1],
                              str(MOD / 'data/base/config/export/assets.xml'), str(out), *loader], capture_output=True, text=True, check=True).stdout
        return log, out.read_text(encoding='utf-8')
log, text = lists()
needs, more, heirs = ET.fromstring(text)
print(log)
rows = lambda e, side: [(i.findtext('Product'), int(i.findtext('Amount'))) for i in e.iterfind(f'FactoryBase/Factory{side}/Item')]
script = (MOD / 'qol-stats-tango/qol-stats-tango.lua').read_text(encoding='utf-8')
assets = pathlib.Path(sys.argv[1]).read_text(encoding='utf-8')
product = {re.search(r'<GUID>(\d+)', a).group(1): re.search(r'<NeedProduct>(\d+)', a).group(1) for a in re.findall(r'<Asset>(.*?)</Asset>', assets, re.S) if '<NeedProduct>' in a}
fails = 0
def check(name, ok, detail=''):
    global fails
    fails += not ok
    print('ok  ' if ok else 'FAIL', name, '' if ok else detail)

listed, adding = {}, set()                          # last digit: 1 only with a boost, 2 the list refers to that of the base
for (need, code), (house, pop) in zip(rows(needs, 'Inputs'), rows(needs, 'Outputs'), strict=True):
    listed.setdefault((house, pop), {})[product.get(need, need)] = (-1 if code % 2 else 1) * (code // 10)
    if code % 10 > 1: adding.add(house)
baked = {(h, int(pop)): {p: round(float(r) * 1e7) for p, r in re.findall(r'(\d+)=([\d.-]+)', l)} for h, pop, l in re.findall(r'(\d+):(\d+):([^;"]+)', re.search(r'"(\d+:\d+:\d+=[^"]+)"', script).group(1))}
check('the new house of another mod', listed.pop(('1500000100', 1500000200), None) == {'1500000001': 125000, '1500000003': -200000})
check('a need without a name is left out', listed.pop(('1500000101', 1500000200), None) == {'1500000001': 100000})
check('a list that adds to the one of its base', adding == {'1500000101'}, adding)
check('a new need in a vanilla house', next(v for (h, _), v in listed.items() if h == '3087').pop('1500000001', None) == 43745)
check('all vanilla houses', listed.keys() == baked.keys(), listed.keys() ^ baked.keys())
wrong = [(h, p, r, listed[h].get(p)) for h in baked for p, r in baked[h].items() if abs(r - listed[h].get(p, 0)) > 1] + [h for h in baked if listed[h].keys() != baked[h].keys()]
check('their needs and rates', not wrong, wrong)
goods, burners = [{g for g, _ in rows(more, side)} for side in ('Inputs', 'Outputs')]
check('goods', goods == set(re.search(r'gmatch\("([\d,]+)", "%d\+"\) do goods', script).group(1).split(',')) | {'1500000300', '1500000301'})
check('burners', burners == set(re.search(r'gmatch\("([\d,]+)", "%d\+"\) do burners', script).group(1).split(',')) | {'1500000400'})
pairs = dict(rows(heirs, 'Inputs'))
check('derived houses, goods and workshops', {g: b for g, b in pairs.items() if g.startswith('15000')} == {
    '1500000102': 1500000100, '1500000104': 1500000100, '1500000103': 3087, '1500000302': 1500000300, '1500000401': 1500000400}, pairs)
check('all derived assets of the game', {g: b for g, b in pairs.items() if not g.startswith('15000')} == {
    g: int(b) for b, g in re.findall(r'<Asset>\s*<BaseAssetGUID>(\d+)</BaseAssetGUID>(?:(?!</Asset>).)*?<Standard>\s*<GUID>(\d+)', assets, re.S)})
level = {h: p for h, p in rows(heirs, 'Outputs') if p}
check('population of all houses', level == {**{h: p for h, p in baked}, **{f'150000010{i}': 1500000200 for i in (0, 1, 3)}}, level)
own = {h for h, p in rows(heirs, 'Outputs') if not p}
check('houses with a list of their own', own == {h for h, _ in baked} | {'1500000100', '1500000104'}, own)
check('every step finds something in the plain game, else the loader writes warnings', not re.search(r'^0 //', lists('-plain')[0], re.M))
check('nothing left over', '\n0 left over' in log)
check('the same lists with a newer mod loader', lists('-newer')[1] == text)
check('numbers fit into 32 bits', max(n for e in (needs, more, heirs) for s in ('Inputs', 'Outputs') for _, n in rows(e, s)) < 2 ** 31)
sys.exit(fails)
