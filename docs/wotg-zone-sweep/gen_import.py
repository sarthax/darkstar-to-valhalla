"""Write sql/slices/wotg-zone-sweep/ from the dry run (sweep.py).
Run from the repo root: python docs/wotg-zone-sweep/gen_import.py
Reads the database only; the generated SQL is test-applied to sweep.py's TEMPORARY tables, nothing persists.
Run it against a database that does NOT yet contain this slice."""
import collections as C, contextlib, csv, io, os, re, runpy, struct
import yaml

with contextlib.redirect_stdout(io.StringIO()):
    g = runpy.run_path('docs/wotg-zone-sweep/sweep.py')
q, cur, zones, zone, L, N, txt, agree, BLANK, dat = (g[k] for k in ('q', 'cur', 'zones', 'zone', 'L', 'N', 'txt', 'agree', 'BLANK', 'dat'))
OUT = 'sql/slices/wotg-zone-sweep'
POOL0, GROUP0 = 7300, 19000
RESPAWN_DEFAULT = 330                         # most common timed respawn in DSP's [S] zones

raw = {'npc': {}, 'mob': {}}
slot_member = {}                              # lsb mob id -> chance (lottery / shared slot member with a chance)
for z, name in zones.items():
    base = g['LSB'] + '/data/zones/' + name.lower().replace('_[s]', '_s').replace("'", '').replace('-', '_')
    y = yaml.load(open(base + '/npcs.yaml', encoding='utf-8'), Loader=L) or {}
    for v in y.values():
        if isinstance(v, dict):
            raw['npc'].update({i: m for i, m in v.items() if isinstance(i, int)})
    y = yaml.load(open(base + '/mobs.yaml', encoding='utf-8'), Loader=L)
    for i, m in y['spawns'].items():
        raw['mob'][i] = (m, y['templates'].get(m.get('template')) or {})
    for s in y.get('slots') or []:
        slot_member.update({i: v['chance'] for i, v in s['members'].items() if v and v.get('chance')})

attention = []                                # rows that need a person
def note(kind, i, name, issue):
    attention.append(dict(zone_id=zone(i), zone=zones[zone(i)], kind=kind, id=i, name=name, issue=issue))

def s(v): return "'" + str(v).replace('\\', '\\\\').replace("'", "''") + "'"
def h(b): return '0x' + bytes(b or b'').hex().upper().ljust(40, '0')
def uname(n): return re.sub(r'\s+', '_', n.strip())

def enc(l):
    t = l['type']
    if t == 'equipped':
        b = struct.pack('<HBB8H', 1, l.get('face', 0), l.get('race', 0),
                        *[l.get(k, 0) for k in ('head', 'body', 'hands', 'legs', 'feet', 'main', 'sub', 'ranged')])
    elif t == 'door':
        b = struct.pack('<H', 2)
    else:
        b = struct.pack('<HH', {'standard': 0, 'chocobo': 7}.get(t, 0), l.get('model', 0))
    return b.ljust(20, b'\0')

def names_ok(i, l):
    """Client slot name agrees with LSB, or the client leaves the slot unnamed."""
    return BLANK(dat.get(i)) or agree(dat[i], l['names'])

def position(l):
    at = l['at']
    return (at[0], at[1], at[2], at[3] if len(at) > 3 else 0)

# ---------------------------------------------------------------- mobs
JOB = dict(none=0, war=1, mnk=2, whm=3, blm=4, rdm=5, thf=6, pld=7, drk=8, bst=9, brd=10, rng=11, sam=12, nin=13,
           drg=14, smn=15, blu=16, cor=17, pup=18, dnc=19, sch=20, geo=21, run=22)
SKILL = dict(hand_to_hand=1, dagger=2, sword=3, great_sword=4, axe=5, great_axe=6, scythe=7, polearm=8,
             katana=9, great_katana=10, club=11, staff=12)
SPAWNTYPE = dict(normal=0, at_night=1, at_evening=2, weather=4, fog=8, scripted=128, lottery=128)

cols = [r[0] for r in q('show columns from mob_pools')]
pools = {r[0]: dict(zip(cols, r)) for r in q('select * from tmp_mob_pools')}
byname = C.defaultdict(list)
for p in pools.values():
    if N(txt(p['name'])):                      # unnamed pools must not match blank names
        byname[N(txt(p['name']))].append(p)
famid = {N(txt(n)): i for i, n in q('select familyid,family from mob_family_system')}
used = C.Counter(p for p, in q('select poolid from tmp_mob_groups'))

todo = []
for r in g['mobs']:
    a = r['action']
    if not (a in ('ADD', 'ADD_POSITION') or (a == 'NOT_SPAWNABLE' and r['lsb_pos'])):
        continue
    l = dict(g['lmob'][r['id']])
    if not names_ok(r['id'], l):
        note('mob', r['id'], r['dsp_name'] or r['lsb_name'], 'skipped: LSB name "%s" does not match client "%s"' % (l['name'], dat.get(r['id'])))
        continue
    if a == 'ADD' and r['id'] in g['dnpc']:
        note('mob', r['id'], l['name'], 'skipped: DSP already has an NPC on this id')
        continue
    m, t = raw['mob'][l['lsb_id']]
    l['at'] = m['at']
    todo.append((r, l, m, t))

# family evidence: LSB species -> DSP familyid, from mobs whose name already has a DSP pool
evidence = C.defaultdict(C.Counter)
for i, (m, t) in raw['mob'].items():
    for n in (t.get('display_name'), m.get('template')):
        for p in byname.get(N(n), [])[:1]:
            evidence[t.get('species')][p['familyid']] += 1

def family_of(species):
    plain = famid.get(N(re.sub(r'_s$', '', str(species))))
    if plain:                                          # a family of the same name beats name-match evidence
        return plain
    if evidence.get(species):
        return evidence[species].most_common(1)[0][0]
    sp = N(species)
    return famid.get(sp) or famid.get(N(str(species).split('_')[-1]))

def base_pool(fam, job):
    """The most typical ordinary pool of a family, preferring the same main job."""
    c = [p for p in pools.values() if p['familyid'] == fam and not p['mobType'] & 2 and p['poolid'] < POOL0]
    if not c:
        c = [p for p in pools.values() if p['familyid'] == fam and p['poolid'] < POOL0]
    c = [p for p in c if p['mJob'] == job] or c
    if not c:
        return None
    sk = C.Counter(p['skill_list_id'] for p in c).most_common(1)[0][0]
    return max((p for p in c if p['skill_list_id'] == sk), key=lambda p: (used[p['poolid']], -p['poolid']))

newpools, newkeys = [], {}
def pool_for(r, l, m, t):
    a = t['attributes']
    look = enc(a['render']['look'])
    notorious = 'notorious' in (t.get('type') or [])
    jobs = (a.get('jobs') or []) + ['none', 'none']
    named = []
    for n in [dat.get(r['id'])] + l['names']:
        named += [p for p in byname.get(N(n), []) if p not in named]
    same = [p for p in named if bytes(p['modelid'] or b'').ljust(20, b'\0') == look]
    if same:
        return max(same, key=lambda p: (used[p['poolid']], -p['poolid']))['poolid'], 'existing'
    name = uname(dat[r['id']] if not BLANK(dat.get(r['id'])) else l['name'])
    key = (name, look, JOB[jobs[0]], JOB[jobs[1]], notorious)
    if key in newkeys:
        return newkeys[key], 'new'
    if named:
        src, how = max(named, key=lambda p: (used[p['poolid']], -p['poolid'])), 'copy of same-named pool, LSB model'
    else:
        fam = family_of(t.get('species'))
        src = base_pool(fam, JOB[jobs[0]]) if fam else None
        how = 'copy of a family pool'
    if not src:
        return None, 'no DSP pool or family for species "%s"' % t.get('species')
    p = dict(src)
    p.update(poolid=POOL0 + len(newpools), name=name, packet_name=name, modelid=look, hasSpellScript=0,
             mobType=2 if notorious else 0, immunity=0)
    if a.get('jobs'):
        p.update(mJob=JOB[jobs[0]], sJob=JOB[jobs[1]])
    combat = a.get('combat') or {}
    if combat.get('skill') in SKILL:
        p['cmbSkill'] = SKILL[combat['skill']]
    if combat.get('delay'):
        p['cmbDelay'] = combat['delay']
    if combat.get('dmg_mult'):
        p['cmbDmgMult'] = combat['dmg_mult']
    b = a.get('behaviors') or {}
    p.update(aggro=int(bool(b.get('aggressive'))), links=int(bool(b.get('links'))), true_detection=int(bool(b.get('true_detection'))))
    render = a['render']
    for col, k in (('name_prefix', 'name_prefix'), ('entityFlags', 'entity_flags'), ('animationsub', 'animation_sub'), ('namevis', 'name_vis')):
        if k in render:
            p[col] = render[k]
    p['_how'] = how
    newpools.append(p)
    newkeys[key] = p['poolid']
    return p['poolid'], 'new'

groups, adds, updates = {}, [], []
for r, l, m, t in todo:
    i, a = r['id'], r['action']
    pos = position(l)
    have_group = a == 'ADD_POSITION'
    if have_group:                                     # DSP already has a working group: position only
        updates.append((i, pos, None))
        continue
    why, pid, gid = None, None, None
    if not l['lv'][1]:
        why = 'positioned only: LSB gives no level'
    elif not t.get('attributes'):
        why = 'positioned only: LSB has no template'
    else:
        pid, how = pool_for(r, l, m, t)
        if pid is None:
            why = 'positioned only: ' + how
    if pid is not None:
        a_ = t['attributes']
        types = (a_.get('spawn') or {}).get('type') or ['normal']
        st = 0
        for x in types:
            st |= SPAWNTYPE[x]
        lottery = l['lsb_id'] in slot_member
        if lottery:
            st = 128
            note('mob', i, l['name'], 'lottery NM (LSB chance %s): needs placeholder Lua, set to scripted' % slot_member[l['lsb_id']])
        elif l['nm'] and not st & 128:
            note('mob', i, l['name'], 'NM with a timed spawn in LSB: check respawn and conditions')
        respawn = 0 if st & 128 else (a_.get('spawn') or {}).get('respawn') or RESPAWN_DEFAULT
        stats = a_.get('stats') or {}
        key = (zone(i), pid, l['lv'][0], l['lv'][1], respawn, st, stats.get('hp', 0), stats.get('mp', 0),
               1 if t.get('allegiance') == 'player' else 0)
        gid = groups.setdefault(key, GROUP0 + len(groups))
    else:
        note('mob', i, l['name'], why)
    if a == 'ADD':
        display = dat[i] if not BLANK(dat.get(i)) else l['name'].replace('_', ' ')
        adds.append((i, uname(display), display, gid or 0, pos))
    else:
        updates.append((i, pos, gid))

# ---------------------------------------------------------------- NPCs
ncols = ('npcid name polutils_name pos_rot pos_x pos_y pos_z flag speed speedsub animation animationsub namevis status '
         'entityFlags look name_prefix content_tag widescan').split()
existing = {x[0]: dict(zip(ncols, x)) for x in q('select %s from tmp_npc_list' % ','.join(ncols))}
STATUS = {'normal': 0, 'cutscene_only': 6, None: 2}
ANIM = {None: 0, 'open_door': 8, 'close_door': 9}
FIELDS = dict(flag=('render', 'moving'), speed=(None, 'speed'), speedsub=(None, 'animation_speed'),
              animationsub=('render', 'animation_sub'), namevis=('render', 'name_vis'),
              entityFlags=('render', 'entity_flags'), name_prefix=('render', 'name_prefix'))
def lsb_value(m, sec, key):
    return (m.get('render') or {}).get(key) if sec else m.get(key)
def kind_of(m):
    return (((m.get('render') or {}).get('look') or {}).get('type'), m.get('status'))

# where LSB omits a field, use what DSP most often has on the same sort of NPC
omitted = C.defaultdict(C.Counter)
for i, l in g['lnpc'].items():
    if i in existing and agree(dat.get(i, ''), l['names']):
        m = raw['npc'][l['lsb_id']]
        for f, (sec, key) in FIELDS.items():
            if lsb_value(m, sec, key) is None:
                omitted[(f, kind_of(m))][existing[i][f]] += 1
                omitted[(f, None)][existing[i][f]] += 1

npc_add, npc_upd = [], []
for r in g['npcs']:
    i, a = r['id'], r['action']
    if a not in ('ADD', 'ADD_POSITION'):
        continue
    l = dict(g['lnpc'][i])
    m = raw['npc'][l['lsb_id']]
    l['at'] = m['at']
    if not names_ok(i, l):
        note('npc', i, r['dsp_name'] or r['lsb_name'], 'skipped: LSB name "%s" does not match client "%s"' % (l['name'], dat.get(i)))
        continue
    pos = position(l)
    if a == 'ADD_POSITION':
        npc_upd.append((i, pos))
        continue
    look = (m.get('render') or {}).get('look')
    if not look:
        note('npc', i, l['name'], 'skipped: LSB has no look')
        continue
    display = dat.get(i) or ''
    row = dict(npcid=i, name=m.get('script') or uname(display) or uname(l['name']), polutils_name=display,
               pos_rot=pos[3], pos_x=pos[0], pos_y=pos[1], pos_z=pos[2], look=enc(look), content_tag='WOTG',
               widescan=int(bool(m.get('widescan'))))
    for f, (sec, key) in FIELDS.items():
        v = lsb_value(m, sec, key)
        if v is None:
            c = omitted.get((f, kind_of(m))) or omitted[(f, None)]
            v = c.most_common(1)[0][0]
        row[f] = int(v)
    st = m.get('status')
    row['status'] = STATUS.get(st, 2)
    if st not in STATUS:
        note('npc', i, row['name'], 'LSB status "%s" has no DSP equivalent confirmed: imported hidden (status 2)' % st)
    an = (m.get('render') or {}).get('animation')
    mm = re.fullmatch(r'animation_(\d+)', str(an))
    row['animation'] = int(mm.group(1)) if mm else ANIM.get(an, 0)
    if an not in ANIM and not mm:
        note('npc', i, row['name'], 'LSB animation "%s" not mapped: set to 0' % an)
    npc_add.append(row)

clash = [i for i, *_ in adds if i in existing] + [r['npcid'] for r in npc_add if r['npcid'] in g['dmob']]
assert not clash, clash

# ---------------------------------------------------------------- SQL
def ids(xs):
    xs = sorted(xs)
    return ',\n  '.join(', '.join(map(str, xs[k:k + 10])) for k in range(0, len(xs), 10))

def num(v):
    return ('%.3f' % v) if isinstance(v, float) else str(int(v))

out = ['-- WotG [S] zone sweep: mob and NPC positions, pools and groups. Generated by docs/wotg-zone-sweep/gen_import.py.',
       '-- Import AFTER sql/slices/wotg-hunt-nms. Safe to run again. See README.md.', '']
def section(t): out.extend(['', '-- ' + '-' * 70, '-- ' + t, '-- ' + '-' * 70])

section('New mob pools (%d)' % len(newpools))
out.append('DELETE FROM `mob_pools` WHERE poolid IN (\n  %s);' % ids(p['poolid'] for p in newpools))
for p in newpools:
    v = [h(p[c]) if c == 'modelid' else 'NULL' if p[c] is None else s(txt(p[c])) if c in ('name', 'packet_name') or isinstance(p[c], (str, bytes, bytearray)) else str(p[c]) for c in cols]
    out.append('INSERT INTO `mob_pools` VALUES (%s); -- %s' % (','.join(v), p['_how']))

section('New mob groups (%d)' % len(groups))
out.append('DELETE FROM `mob_groups` WHERE groupid IN (\n  %s);' % ids(groups.values()))
for (z, pid, lo, hi, respawn, st, hp, mp, al), gid in sorted(groups.items(), key=lambda kv: kv[1]):
    out.append('INSERT INTO `mob_groups` VALUES (%d,%d,%d,%d,%d,0,%d,%d,%d,%d,%d);' % (gid, pid, z, respawn, st, hp, mp, lo, hi, al))

section('New mob spawn points (%d)' % len(adds))
out.append('DELETE FROM `mob_spawn_points` WHERE mobid IN (\n  %s);' % ids(x[0] for x in adds))
for i, name, display, gid, p in sorted(adds):
    out.append('INSERT INTO `mob_spawn_points` VALUES (%d,%s,%s,%d,%s,%s,%s,%d);' % (i, s(name), s(display), gid, num(p[0]), num(p[1]), num(p[2]), p[3]))

section('Existing mob spawn points: position, and group where DSP had none (%d)' % len(updates))
for i, p, gid in sorted(updates, key=lambda x: x[0]):
    out.append('UPDATE `mob_spawn_points` SET pos_x=%s, pos_y=%s, pos_z=%s, pos_rot=%d%s WHERE mobid=%d;'
               % (num(p[0]), num(p[1]), num(p[2]), p[3], '' if gid is None else ', groupid=%d' % gid, i))

section('New NPCs (%d)' % len(npc_add))
out.append('DELETE FROM `npc_list` WHERE npcid IN (\n  %s);' % ids(r['npcid'] for r in npc_add))
for r in sorted(npc_add, key=lambda r: r['npcid']):
    v = [h(r[c]) if c == 'look' else s(r[c]) if c in ('name', 'polutils_name', 'content_tag') else num(r[c]) for c in ncols]
    out.append('INSERT INTO `npc_list` (%s) VALUES (%s);' % (','.join(ncols), ','.join(v)))

section('Existing NPCs: position only (%d)' % len(npc_upd))
for i, p in sorted(npc_upd):
    out.append('UPDATE `npc_list` SET pos_x=%s, pos_y=%s, pos_z=%s, pos_rot=%d WHERE npcid=%d;' % (num(p[0]), num(p[1]), num(p[2]), p[3], i))

os.makedirs(OUT, exist_ok=True)
text = '\n'.join(out) + '\n'
open(OUT + '/wotg_zone_sweep.sql', 'w', encoding='utf-8', newline='\n').write(text)
attention.sort(key=lambda r: (r['zone_id'], r['kind'], r['id']))
with open(OUT + '/needs_attention.csv', 'w', newline='', encoding='utf-8') as f:
    w = csv.DictWriter(f, fieldnames=list(attention[0])); w.writeheader(); w.writerows(attention)

# ---------------------------------------------------------------- test-apply to the temporary tables, twice
count = lambda t: q('select count(*) from tmp_' + t)[0][0]
spawnable = lambda: q('select count(*) from tmp_mob_spawn_points s join tmp_mob_groups g on g.groupid=s.groupid and g.zoneid=((s.mobid>>12)&4095) '
                      'where ((s.mobid>>12)&4095) in (%s) and not (s.pos_x=0 and s.pos_y=0 and s.pos_z=0)' % ','.join(map(str, zones)))[0][0]
auto = lambda: q('select count(*) from tmp_mob_spawn_points s join tmp_mob_groups g on g.groupid=s.groupid and g.zoneid=((s.mobid>>12)&4095) '
                 'where ((s.mobid>>12)&4095) in (%s) and g.spawntype<>128 and not (s.pos_x=0 and s.pos_y=0 and s.pos_z=0)' % ','.join(map(str, zones)))[0][0]
before = {t: count(t) for t in ('mob_pools', 'mob_groups', 'mob_spawn_points', 'npc_list')}
sp0, au0 = spawnable(), auto()
body = '\n'.join(x for x in text.splitlines() if not x.startswith('--'))
stmts = [x.strip() for x in re.split(r";[ \t]*(?:--[^\n]*)?\n", body + '\n') if x.strip()]
for run in (1, 2):
    for x in stmts:
        cur.execute(re.sub(r'^(DELETE FROM|INSERT INTO|UPDATE) `(\w+)`', r'\1 `tmp_\2`', x))
    after = {t: count(t) - before[t] for t in before}
    print('run', run, 'rows added', after, 'spawnable [S] mobs %d -> %d' % (sp0, spawnable()), 'not script-only %d -> %d' % (au0, auto()))
orphans = q('select count(*) from tmp_mob_groups g left join tmp_mob_pools p using(poolid) where g.groupid>=%d and p.poolid is null' % GROUP0)[0][0]
print('pools', len(newpools), C.Counter(p['_how'] for p in newpools), 'groups', len(groups), 'spawn inserts', len(adds), 'spawn updates', len(updates))
print('spawntype', C.Counter(k[5] for k in groups), 'orphan groups', orphans)
print('npc inserts', len(npc_add), 'npc updates', len(npc_upd))
print('attention', len(attention), C.Counter(re.sub(r'"[^"]*"|\(.*?\)', '', r['issue']) for r in attention))
