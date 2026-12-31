"""Read-only dry run: WotG [S] zones, DSP vs client DAT (names) vs LandSandBoat (positions, levels).
Run from the repo root: python docs/wotg-zone-sweep/sweep.py
DSP = the local database plus sql/slices/wotg-hunt-nms applied to TEMPORARY tables only; nothing persists."""
import bisect, collections as C, csv, glob, os, re, runpy, sys, tempfile, pickle, io, contextlib
import yaml, mysql.connector
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment
from openpyxl.utils import get_column_letter

LSB = os.environ.get('LSB_DIR', 'D:/Claude/landsandboat-latest')
PULLS = [os.environ.get('DAT_PULLS', 'D:/Claude/scratchpad') + '/' + p for p in ('cz_pull', 'cz_pull2', 'cz_pull3')]
CONF = os.environ.get('DSP_CONF', 'D:/Claude/dsp-branches/conf/map_darkstar.conf')
OUT = 'docs/wotg-zone-sweep'
TOL = 2.0
L = getattr(yaml, 'CSafeLoader', yaml.SafeLoader)
zone = lambda i: (i >> 12) & 0xfff
txt = lambda v: v.decode('utf-8', 'replace') if isinstance(v, (bytes, bytearray)) else (v or '')
N = lambda s: re.sub(r'[^a-z0-9]', '', str(s or '').lower())

cfg = {k.strip(): v.strip() for k, v in (l.split(':', 1) for l in open(CONF) if l.startswith('mysql_'))}
db = mysql.connector.connect(host=cfg['mysql_host'], port=int(cfg.get('mysql_port', 3306)), user=cfg['mysql_login'],
                             password=cfg['mysql_password'], database=cfg['mysql_database'])
cur = db.cursor()
def q(s):
    cur.execute(s); return cur.fetchall()

zones = {int(z): txt(n) for z, n in q("select zoneid,name from zone_settings where name like '%\\_[S]'")}

# ---- DSP baseline: temporary copies with the hunt NM slice applied
sql = open('sql/slices/wotg-hunt-nms/wotg_hunt_nms.sql', encoding='utf-8').read()
body = '\n'.join(l for l in sql.splitlines() if not l.lstrip().startswith('--'))
sts = [s.strip() for s in re.split(r";[ \t]*(?:--[^\n]*)?\n", body + '\n') if s.strip()]
need = {'npc_list', 'mob_spawn_points', 'mob_groups', 'mob_pools'}
tabs = sorted({t for s in sts for t in re.findall(r'(?:DELETE FROM|INSERT INTO|UPDATE)\s+`?(\w+)', s)} | need)
for t in tabs:
    cur.execute('create temporary table tmp_%s like %s' % (t, t)); cur.execute('insert into tmp_%s select * from %s' % (t, t))
for s in sts:
    cur.execute(re.sub(r'\b(DELETE FROM|INSERT INTO|UPDATE|FROM|JOIN)(\s+)`?(%s)`?(?!\w)' % '|'.join(tabs), r'\1\2tmp_\3', s))

dnpc = {}
for i, n, p, x, y, z, st in q('select npcid,name,polutils_name,pos_x,pos_y,pos_z,status from tmp_npc_list'):
    if zone(i) in zones: dnpc[i] = dict(names=[txt(p), txt(n)], name=txt(n), pos=(x, y, z), status=st)
dmob = {}
for i, n, p, x, y, z, g in q('select mobid,mobname,polutils_name,pos_x,pos_y,pos_z,groupid from tmp_mob_spawn_points'):
    if zone(i) in zones: dmob[i] = dict(names=[txt(p), txt(n)], name=txt(n), pos=(x, y, z), group=g)
for g, z, lo, hi, pool in q('select groupid,zoneid,minLevel,maxLevel,poolid from tmp_mob_groups'):
    for m in dmob.values():
        pass
    break
groups = {(z, g): (lo, hi, pool) for g, z, lo, hi, pool in q('select groupid,zoneid,minLevel,maxLevel,poolid from tmp_mob_groups')}
pools = {N(txt(n)) for n, in q('select name from tmp_mob_pools')}

BLANK = lambda s: not N(s) or N(s) in ('blank', 'npc') or re.fullmatch(r'npc[0-9a-f]{1,4}', N(s))

# ---- client DAT
dat = {}
for pd in PULLS:
    for f in glob.glob(pd + '/**/entities.yml', recursive=True):
        for e in yaml.load(open(f, encoding='utf-8'), Loader=L)['names']:
            if zone(e['id']) in zones: dat[e['id']] = e['name'] or ''
datslots = C.defaultdict(list)
for i, n in dat.items():
    if N(n): datslots[(zone(i), N(n))].append(i)

# ---- LandSandBoat
SUFFIX = re.compile(r'(_campaign|_past|_[sS]|_\d+|_(Large|Small)|_[A-Za-z]+_S)$')
def variants(*names):
    out = []
    for n in names:
        if not n or re.match(r'NPC\[', n): continue
        out.append(n)
        s = SUFFIX.sub('', n)
        if s != n: out.append(s)
    return out

def agree(a, bs):
    """Name match tolerant of the client's shortened names."""
    a = N(a)
    for b in map(N, bs):
        if not a or not b: continue
        if a == b: return True
        s, l = sorted((a, b), key=len)
        if len(s) >= 9 and l.startswith(s): return True
        if len(s) >= 11:                      # shortened forms drop vowels / spaces: ordered subsequence
            it = iter(l)
            if s[0] == l[0] and all(ch in it for ch in s): return True
    return False

def pos_of(at):
    if not at: return None
    p = tuple(float(v) for v in at[:3])
    return None if all(v in (0.0, 1.0) for v in p) else p

def haspos(p): return p is not None and not all(abs(v) < 0.001 or abs(v - 1) < 0.001 for v in p)

lmob, lnpc, lsbscripts = {}, {}, {}
for z, name in zones.items():
    d = name.lower().replace('_[s]', '_s').replace("'", '').replace('-', '_')
    base = '%s/data/zones/%s' % (LSB, d)
    scripts = {N(os.path.basename(p)[:-4]) for p in glob.glob('%s/scripts/zones/%s/mobs/*.lua' % (LSB, glob.escape(name)))}
    y = yaml.load(open(base + '/mobs.yaml', encoding='utf-8'), Loader=L)
    tpl = y.get('templates') or {}
    for sec, v in y.items():
        if sec == 'templates' or not isinstance(v, dict): continue
        for i, m in v.items():
            if not isinstance(i, int) or i in lmob: continue
            t = m.get('template') or ''
            td = tpl.get(t) or {}
            names = variants(m.get('script'), m.get('display_name'), td.get('display_name'), t)
            lv = m.get('level') or [0, 0]
            lmob[i] = dict(name=t, names=names, pos=pos_of(m.get('at')), lv=(lv[0], lv[-1]),
                           nm='notorious' in (td.get('type') or []), script=any(N(n) in scripts for n in names))
    y = yaml.load(open(base + '/npcs.yaml', encoding='utf-8'), Loader=L) or {}
    for sec, v in y.items():
        if sec == 'templates' or not isinstance(v, dict): continue
        for i, m in v.items():
            if not isinstance(i, int): continue
            names = variants(m.get('display_name'), m.get('script'))
            names = [n for n in names if n != '???'] or names
            lnpc[i] = dict(name=m.get('display_name') or m.get('script') or '', names=names, pos=pos_of(m.get('at')))

# ---- LSB follows a newer client: translate its ids onto this client's slots, by name
def realign(lsb):
    out, extra = {}, {}
    for z in zones:
        ids = sorted(i for i in lsb if zone(i) == z)
        anchor = {}
        for i in ids:
            names = [n for n in lsb[i]['names'] if not BLANK(n) and not n.startswith('_') and n != '???']
            o = [k for k in (0, -1, -2, -3, -4, 1) if names and dat.get(i + k) and agree(dat[i + k], names)]
            if len(o) == 1: anchor[i] = o[0]
        # keep only anchors whose neighbours agree with them, so a chance name match cannot set the offset
        keys = sorted(anchor)
        solid = [k for n, k in enumerate(keys) if sum(anchor[j] == anchor[k] for j in keys[max(0, n - 2):n + 3]) >= 3]
        def place(i):
            n = bisect.bisect_right(solid, i)
            cands = [anchor[solid[j]] for j in (n - 1, n) if 0 <= j < len(solid)] or [0]
            nm = lsb[i]['names']
            for k in cands:
                if dat.get(i + k) and not BLANK(dat[i + k]) and agree(dat[i + k], nm): return k
            return cands[0]
        ranked = sorted(ids, key=lambda i: not (dat.get(i + place(i)) and agree(dat[i + place(i)], lsb[i]['names'])))
        for i in ranked:
            t = i + place(i)
            if t in out: extra[i] = lsb[i]
            else: out[t] = dict(lsb[i], lsb_id=i)
    return out, extra
lmob_raw, lnpc_raw = lmob, lnpc
lmob, xmob = realign(lmob)
lnpc, xnpc = realign(lnpc)

# ---- literal id references in Lua (matters when an id has to move)
luarefs = C.Counter()
for f in glob.glob('scripts/**/*.lua', recursive=True):
    for m in re.findall(r'(?<!\d)1[67]\d{6}(?!\d)', open(f, encoding='utf-8', errors='replace').read()):
        luarefs[int(m)] += 1

def far(a, b): return max(abs(a[k] - b[k]) for k in (0, 2)) > TOL
def fmt(p): return '' if not haspos(p) else '%.1f %.1f %.1f' % tuple(p)
def move_target(i, names, z):
    hits = sorted({j for n in names for j in datslots.get((z, N(n)), [])})
    if not hits:
        hits = sorted({j for (zz, dn), ids in datslots.items() if zz == z and agree(dn, names) for j in ids})
    return hits

def compare(kind, dsp, lsb):
    out = []
    for i in sorted(set(dsp) | set(lsb)):
        z = zone(i)
        if z not in zones: continue
        d, l, dn = dsp.get(i), lsb.get(i), dat.get(i)
        notes, action = [], None
        d_dat = d and not BLANK(dn) and agree(dn, d['names'])
        l_dat = l and not BLANK(dn) and agree(dn, l['names'])
        d_l = d and l and agree(l['name'], d['names']) or (d and l and any(agree(n, d['names']) for n in l['names']))
        cand = []
        if d and not BLANK(dn) and not d_dat and not all(BLANK(n) for n in d['names']):
            cand = move_target(i, d['names'], z)
            if l_dat: action = 'FIX_WRONG_NAME_AT_SLOT'
            elif cand: action = 'MOVE_TO_DAT_SLOT'
            else: action = 'CONFLICT_DSP_VS_CLIENT'
        elif not d:
            if BLANK(dn) and (not l or not l['names']): continue          # unnamed prop on both sides
            if dn is None: action = 'CONFLICT_SLOT_NOT_IN_CLIENT'
            elif l_dat or (BLANK(dn) and l): action = 'ADD' if haspos(l['pos']) else 'ADD_NO_POSITION'
            else: action = 'CONFLICT_LSB_VS_CLIENT'
        elif not l:
            action = 'DSP_ONLY'
        else:
            if haspos(l['pos']):
                if not haspos(d['pos']): action = 'ADD_POSITION'
                elif far(l['pos'], d['pos']): action = 'POSITION_DIFFERS'
            if BLANK(dn) and not d_l and not all(BLANK(n) for n in d['names']) and l['names']:
                notes.append('client slot is blank; DSP and LSB names differ')
        lv_d = ''
        if kind == 'mob' and d:
            g = groups.get((z, d['group']))
            if g:
                lv_d = '%d-%d' % (g[0], g[1])
                if l and l['lv'][1] and (g[0], g[1]) != l['lv']:
                    notes.append('level differs')
                    action = action or 'LEVEL_DIFFERS'
            else:
                if action: notes.append(action.lower().replace('_', ' '))
                action = 'NOT_SPAWNABLE'
        if not action: continue
        row = dict(zone_id=z, zone=zones[z], id=i, action=action, lsb_id=l['lsb_id'] if l else '', client_name=dn if dn is not None else '(no slot)',
                   dsp_name=d['name'] if d else '', lsb_name=l['name'] if l else '',
                   dsp_pos=fmt(d['pos']) if d else '', lsb_pos=fmt(l['pos']) if l else '',
                   suggested_id='', lua_refs_to_id=luarefs.get(i, 0) if d else '', notes='')
        if action == 'MOVE_TO_DAT_SLOT' or (action == 'FIX_WRONG_NAME_AT_SLOT' and cand):
            free = [j for j in cand if j not in dsp]
            if len(cand) == 1: row['suggested_id'] = cand[0]; notes.append('target free' if cand[0] not in dsp else 'target occupied by ' + dsp[cand[0]]['name'])
            elif len(free) == 1: row['suggested_id'] = free[0]; notes.append('only free slot of %d with this name' % len(cand))
            else: notes.append('%d client slots share this name' % len(cand))
        if kind == 'mob':
            row.update(dsp_level=lv_d, lsb_level='%d-%d' % l['lv'] if l else '', lsb_nm='Y' if l and l['nm'] else '',
                       lsb_script='Y' if l and l['script'] else '',
                       dsp_pool_exists='' if not l else ('Y' if any(N(n) in pools for n in l['names']) else 'N'))
        row['notes'] = '; '.join(notes)
        out.append(row)
    return out

mobs, npcs = compare('mob', dmob, lmob), compare('npc', dnpc, lnpc)
for rows, extra in ((mobs, xmob), (npcs, xnpc)):          # LSB entries with no slot left in this client
    for i, l in extra.items():
        r = dict.fromkeys(rows[0], '')
        r.update(zone_id=zone(i), zone=zones[zone(i)], action='CONFLICT_SLOT_NOT_IN_CLIENT', client_name='(no slot)',
                 lsb_id=i, lsb_name=l['name'], lsb_pos=fmt(l['pos']), notes='no client slot; id column left empty')
        rows.append(r)

# how far the two outside sources agree with the client, per zone
def rate(lsb, z):
    ids = [i for i in lsb if zone(i) == z and not BLANK(dat.get(i)) and lsb[i]['names']]
    return (sum(agree(dat[i], lsb[i]['names']) for i in ids), len(ids))

# ---- outputs
def write_csv(name, rows):
    with open(os.path.join(OUT, name), 'w', newline='', encoding='utf-8') as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0])); w.writeheader(); w.writerows(rows)
write_csv('mob_changes.csv', mobs); write_csv('npc_changes.csv', npcs)

ACTIONS = ['ADD', 'ADD_NO_POSITION', 'ADD_POSITION', 'POSITION_DIFFERS', 'MOVE_TO_DAT_SLOT', 'FIX_WRONG_NAME_AT_SLOT',
           'LEVEL_DIFFERS', 'NOT_SPAWNABLE', 'DSP_ONLY', 'CONFLICT_LSB_VS_CLIENT', 'CONFLICT_DSP_VS_CLIENT', 'CONFLICT_SLOT_NOT_IN_CLIENT']
MEANING = {
    'ADD': 'Not in DSP. LSB name matches the client and LSB has a position. Ready to import.',
    'ADD_NO_POSITION': 'Not in DSP. Name matches the client but LSB has no position (likely placed by a script).',
    'ADD_POSITION': 'In DSP with no position. LSB has one.',
    'POSITION_DIFFERS': 'Positions differ by more than 2 units. Needs a judgement or !checknav.',
    'MOVE_TO_DAT_SLOT': 'DSP name does not match the client at this id, and the name exists at another client slot.',
    'FIX_WRONG_NAME_AT_SLOT': 'DSP name does not match the client at this id and the LSB name does.',
    'LEVEL_DIFFERS': 'Only the level range differs.',
    'NOT_SPAWNABLE': 'DSP has a row for this id but no mob_groups entry, so it never spawns. Importing means filling it in (group, pool, level, position).',
    'DSP_ONLY': 'DSP has it, LSB does not. Leave alone.',
    'CONFLICT_LSB_VS_CLIENT': 'Not in DSP, and the LSB name does not match the client. Do not import as is.',
    'CONFLICT_DSP_VS_CLIENT': 'DSP name matches neither the client slot nor any other slot.',
    'CONFLICT_SLOT_NOT_IN_CLIENT': 'LSB id does not exist in the extracted client files.'}

wb = Workbook(); bold = Font(name='Arial', bold=True); base = Font(name='Arial')
head = PatternFill('solid', fgColor='D9E1F2')
def sheet(ws, rows, widths=None):
    cols = list(rows[0]); ws.append(cols)
    for r in rows: ws.append([r[c] for c in cols])
    for c in ws[1]: c.font = bold; c.fill = head
    for row in ws.iter_rows(min_row=2):
        for c in row: c.font = base
    for k, c in enumerate(cols, 1):
        ws.column_dimensions[get_column_letter(k)].width = min(48, max(9, max(len(str(r[c])) for r in rows) + 2, len(c) + 3))
    ws.freeze_panes = 'D2'; ws.auto_filter.ref = ws.dimensions

s = wb.active; s.title = 'Summary'
ms, ns = wb.create_sheet('Mobs'), wb.create_sheet('NPCs')
sheet(ms, mobs); sheet(ns, npcs)
r = 1
for label, src, rows in (('Mobs', 'Mobs', mobs), ('NPCs', 'NPCs', npcs)):
    s.cell(r, 1, label).font = Font(name='Arial', bold=True, size=13); r += 1
    used = [a for a in ACTIONS if any(x['action'] == a for x in rows)]
    for k, h in enumerate(['zone_id', 'zone'] + used + ['total'], 1):
        c = s.cell(r, k, h); c.font = bold; c.fill = head; c.alignment = Alignment(wrap_text=True, vertical='top')
    hr = r; r += 1; first = r
    for z in sorted(zones):
        s.cell(r, 1, z); s.cell(r, 2, zones[z])
        for k in range(len(used)):
            col = get_column_letter(k + 3)
            s.cell(r, k + 3, "=COUNTIFS(%s!$A:$A,$A%d,%s!$D:$D,%s$%d)" % (src, r, src, col, hr))
        s.cell(r, len(used) + 3, '=SUM(C%d:%s%d)' % (r, get_column_letter(len(used) + 2), r)); r += 1
    s.cell(r, 2, 'Total').font = bold
    for k in range(3, len(used) + 4):
        col = get_column_letter(k); s.cell(r, k, '=SUM(%s%d:%s%d)' % (col, first, col, r - 1)).font = bold
    r += 3
s.cell(r, 1, 'Action').font = bold; s.cell(r, 2, 'Meaning').font = bold; r += 1
for a in ACTIONS: s.cell(r, 1, a); s.cell(r, 2, MEANING[a]); r += 1
s.column_dimensions['A'].width = 30; s.column_dimensions['B'].width = 30
for k in range(3, 16): s.column_dimensions[get_column_letter(k)].width = 17
wb.save(os.path.join(OUT, 'wotg_zone_sweep.xlsx'))

for label, rows in (('MOBS', mobs), ('NPCS', npcs)):
    c = C.Counter(x['action'] for x in rows)
    print(label, len(rows), {a: c[a] for a in ACTIONS if c[a]})
    mv = [x for x in rows if x['action'] in ('MOVE_TO_DAT_SLOT', 'FIX_WRONG_NAME_AT_SLOT')]
    print(' move/fix by zone', C.Counter(x['zone_id'] for x in mv).most_common(8))
    print(' offsets', C.Counter(x['suggested_id'] - x['id'] for x in mv if x['suggested_id']).most_common(6), 'with lua refs', sum(1 for x in mv if x['lua_refs_to_id']))
    print(' adds by zone', C.Counter(x['zone_id'] for x in rows if x['action'].startswith('ADD')).most_common(12))
for label, lsb in (('mob', lmob), ('npc', lnpc)):
    rs = {z: rate(lsb, z) for z in zones}
    print('LSB', label, 'agrees with client: %d/%d' % tuple(map(sum, zip(*rs.values()))), 'worst', sorted((round(a / b, 3), z) for z, (a, b) in rs.items() if b)[:4])
for label, a in (('mob', mobs), ('npc', npcs)):
    for k in ('MOVE_TO_DAT_SLOT', 'FIX_WRONG_NAME_AT_SLOT', 'CONFLICT_DSP_VS_CLIENT', 'CONFLICT_LSB_VS_CLIENT', 'CONFLICT_SLOT_NOT_IN_CLIENT'):
        x = [r for r in a if r['action'] == k]
        print(label, k, [(r['zone_id'], r['client_name'], r['dsp_name'], r['lsb_name']) for r in x[::max(1, len(x) // 6)]][:6])

# ---- per-zone summary
def n(rows, z, action, pos=None):
    return sum(r['zone_id'] == z and r['action'] == action and (pos is None or bool(r['lsb_pos']) == pos) for r in rows)
head_ = ['Zone', 'DSP mobs that can spawn', 'Mobs to add, with position', 'Mobs to add, no position',
         'Empty rows, LSB has position', 'Empty rows, no position', 'NPCs to add, with position', 'NPCs to add, no position',
         'NPC positions differ', 'Conflicts (mob + NPC)']
table = []
for z in sorted(zones):
    table.append([zones[z] + ' (%d)' % z, sum(zone(i) == z and (z, m['group']) in groups for i, m in dmob.items()),
                  n(mobs, z, 'ADD'), n(mobs, z, 'ADD_NO_POSITION'), n(mobs, z, 'NOT_SPAWNABLE', True), n(mobs, z, 'NOT_SPAWNABLE', False),
                  n(npcs, z, 'ADD'), n(npcs, z, 'ADD_NO_POSITION'), n(npcs, z, 'POSITION_DIFFERS'),
                  sum(r['zone_id'] == z and r['action'].startswith('CONFLICT') for r in mobs + npcs)])
total = ['**Total**'] + [sum(r[k] for r in table) for k in range(1, len(head_))]
md = ['| ' + ' | '.join(head_) + ' |', '|' + '---|' * len(head_)] + ['| ' + ' | '.join(map(str, r)) + ' |' for r in table + [total]]
open(os.path.join(OUT, 'BY_ZONE.md'), 'w', encoding='utf-8').write('# WotG [S] zones: dry run by zone\n\nGenerated by `sweep.py`.\n\n' + '\n'.join(md) + '\n')
