"""Write sql/slices/wotg-zone-sweep/wotg_zone_sweep_steal.sql: LandSandBoat steal items for [S] zone mob
groups whose drop list has no steal row. Run from the repo root: python docs/wotg-zone-sweep/gen_steal.py
The database is only read; the earlier slices and the output are applied to TEMPORARY tables.
Run it against a database that does NOT yet contain these slices.

A steal row is droptype 2 with rate 0, so it never drops on death. A list that other mobs also use is not
changed: the [S] groups get their own copy of it with the steal row added."""
import os, re, collections
import yaml, mysql.connector

LSB = os.environ.get('LSB_DIR', 'D:/Claude/landsandboat-latest')
CONF = os.environ.get('DSP_CONF', 'D:/Claude/dsp-branches/conf/map_darkstar.conf')
EARLIER = ['sql/slices/wotg-hunt-nms/wotg_hunt_nms.sql', 'sql/slices/wotg-zone-sweep/wotg_zone_sweep.sql',
           'sql/slices/wotg-zone-sweep/wotg_zone_sweep_drops.sql', 'sql/slices/wotg-zone-sweep/wotg_zone_sweep_dropfix.sql',
           'sql/slices/wotg-zone-sweep/wotg_zone_sweep_dropnames.sql']
OUT = 'sql/slices/wotg-zone-sweep/wotg_zone_sweep_steal.sql'
MAX_DROPID = 5000                              # itemutils.h: lists at or above this never load
L = getattr(yaml, 'CSafeLoader', yaml.SafeLoader)
txt = lambda v: v.decode('utf-8', 'replace') if isinstance(v, (bytes, bytearray)) else (v or '')
N = lambda s: re.sub(r'[^a-z0-9]', '', str(s or '').lower())

cfg = {k.strip(): v.strip() for k, v in (l.split(':', 1) for l in open(CONF) if l.startswith('mysql_'))}
db = mysql.connector.connect(host=cfg['mysql_host'], port=int(cfg.get('mysql_port', 3306)), user=cfg['mysql_login'],
                             password=cfg['mysql_password'], database=cfg['mysql_database'])
cur = db.cursor()


def q(s):
    cur.execute(s)
    return cur.fetchall()


def statements(sql):
    body = '\n'.join(l for l in sql.splitlines() if not l.lstrip().startswith('--'))
    return [s.strip() for s in re.split(r";[ \t]*(?:--[^\n]*)?\n", body + '\n') if s.strip()]


earlier = [s for f in EARLIER for s in statements(open(f, encoding='utf-8').read())]
tabs = sorted({t for s in earlier for t in re.findall(r'(?:DELETE FROM|INSERT INTO|UPDATE)\s+`?(\w+)', s)}
              | {'mob_droplist', 'mob_groups', 'mob_pools', 'mob_spawn_points'})
for t in tabs:
    cur.execute('create temporary table tmp_%s like %s' % (t, t))
    cur.execute('insert into tmp_%s select * from %s' % (t, t))
TAB = re.compile(r'\b(DELETE FROM|INSERT INTO|UPDATE|FROM|JOIN)(\s+)`?(%s)`?(?!\w)' % '|'.join(tabs))


def apply(sts):
    for s in sts:
        cur.execute(TAB.sub(r'\1\2tmp_\3', s))


apply(earlier)

zones = {int(z): txt(n) for z, n in q("select zoneid,name from zone_settings where name like '%\\_[S]'")}
items = {int(i): txt(n) for i, n in q('select itemid,name from item_basic')}
lsbitem = {k: v['id'] for k, v in yaml.load(open(LSB + '/data/items.yaml', encoding='utf-8'), Loader=L)['items'].items()}

steal = {}                                     # (zone, name) -> tuple of item ids
missing = set()
for z, name in zones.items():
    d = name.lower().replace('_[s]', '_s').replace("'", '').replace('-', '_')
    y = yaml.load(open('%s/data/zones/%s/mobs.yaml' % (LSB, d), encoding='utf-8'), Loader=L)
    for k, v in (y.get('templates') or {}).items():
        s = ((v or {}).get('loot') or {}).get('steal') or []
        ids = []
        for key in [s] if isinstance(s, str) else s:
            if lsbitem.get(key) in items:
                ids.append(lsbitem[key])
            else:
                missing.add(key)
        if ids:
            steal[(z, N(k))] = tuple(ids)
    # a mob LSB files under another template name (Wivre -> Wivre_past): follow the spawn entries
    alias = collections.defaultdict(set)
    for sp in (y.get('spawns') or {}).values():
        if sp.get('script') and sp.get('template'):
            alias[N(sp['script'])].add(N(sp['template']))
    templates = {N(k) for k in (y.get('templates') or {})}
    for script, found in alias.items():
        sets = {steal.get((z, t), ()) for t in found}
        if script not in templates and len(sets) == 1 and () not in sets:
            steal[(z, script)] = sets.pop()

groups = q("""select distinct g.zoneid,g.groupid,p.name,g.dropid
    from tmp_mob_spawn_points s
    join tmp_mob_groups g on g.groupid=s.groupid and g.zoneid=((s.mobid>>12)&4095)
    join tmp_mob_pools p on p.poolid=g.poolid
    where g.zoneid in (%s) order by g.zoneid,p.name,g.groupid""" % ','.join(map(str, zones)))
rows = collections.defaultdict(list)
for r in q('select dropid,itemid,droptype,itemrate,groupid,grouprate from tmp_mob_droplist'):
    rows[r[0]].append(tuple(r[1:]))
users = collections.defaultdict(set)
for z, g, d in q('select zoneid,groupid,dropid from tmp_mob_groups'):
    users[d].add((z, g))

want, names, no_list, other_steal = {}, {}, [], []
for z, gid, pool, dropid in groups:
    ids = steal.get((z, N(txt(pool))))
    if not ids:
        continue
    names[(z, gid)] = txt(pool)
    have = tuple(r[0] for r in rows.get(dropid, []) if r[1] == 2)
    if not dropid or not rows.get(dropid):
        no_list.append((z, gid, txt(pool)))
    elif have:
        if set(have) != set(ids):
            other_steal.append((z, txt(pool), have, ids))
    else:
        want[(z, gid)] = (dropid, ids)

# lists that can take the row in place: every group using them wants the same item
inplace, clones = {}, collections.defaultdict(list)
for key, (dropid, ids) in want.items():
    if all(u in want and want[u][1] == ids for u in users[dropid]):
        inplace[dropid] = ids
    else:
        clones[(dropid, ids)].append(key)

used = set(rows) | set(users)
free = iter(range(max(used & set(range(MAX_DROPID))) + 1, MAX_DROPID))
clone_id = {k: next(free) for k in sorted(clones)}

out = ['-- Wings of the Goddess [S] zones: LandSandBoat steal items for drop lists that had none.',
       '-- Generated by docs/wotg-zone-sweep/gen_steal.py. Import AFTER wotg_zone_sweep_dropnames.sql, with the map',
       '-- server stopped. Re-run it after a base mob_groups or mob_droplist reimport. Not verified in game.',
       '']
for did, ids in sorted(inplace.items()):
    who = ', '.join(sorted({names[u] for u in users[did]}))
    out.append('-- %d: %s' % (did, who))
    for i in ids:
        out.append('DELETE FROM `mob_droplist` WHERE dropid=%d AND dropType=2 AND itemId=%d;' % (did, i))
        out.append('INSERT INTO `mob_droplist` VALUES (%d,2,0,1000,%d,0); -- %s' % (did, i, items[i]))
if clone_id:
    out.append('')
    out.append('-- Copies of shared lists, for the [S] groups only.')
    out.append('DELETE FROM `mob_droplist` WHERE dropid IN (%s);' % ','.join(map(str, clone_id.values())))
    for (src, ids), did in sorted(clone_id.items(), key=lambda kv: kv[1]):
        out.append('-- %d: copy of %d for %s' % (did, src, ', '.join(sorted({names[u] for u in clones[(src, ids)]}))))
        for r in rows[src]:
            out.append('INSERT INTO `mob_droplist` VALUES (%d,%d,%d,%d,%d,%d); -- %s'
                       % (did, r[1], r[3], r[4], r[0], r[2], items.get(r[0], '?')))
        for i in ids:
            out.append('INSERT INTO `mob_droplist` VALUES (%d,2,0,1000,%d,0); -- %s' % (did, i, items[i]))
    out.append('')
    for k, did in clone_id.items():
        for z, gid in clones[k]:
            out.append('UPDATE `mob_groups` SET dropid=%d WHERE groupid=%d AND zoneid=%d; -- %s' % (did, gid, z, names[(z, gid)]))
sql = '\n'.join(out) + '\n'
assert want, 'nothing to do'
open(OUT, 'w', encoding='utf-8', newline='\n').write(sql)

# dry run on the temporary copies, twice (the file must be safe to re-import)
TABLE_ROWS = 'select count(*) from tmp_mob_droplist'
before = q(TABLE_ROWS)[0][0]
for _ in range(2):
    apply(statements(sql))
added = len([l for l in out if l.startswith('INSERT')])
assert q(TABLE_ROWS)[0][0] == before + added, (before, added, q(TABLE_ROWS)[0][0])
after = collections.defaultdict(set)
for d, i in q('select dropid,itemid from tmp_mob_droplist where droptype=2'):
    after[d].add(i)
for (z, gid), (_, ids) in want.items():
    d = q('select dropid from tmp_mob_groups where groupid=%d and zoneid=%d' % (gid, z))[0][0]
    assert set(ids) <= after[d], (z, gid, d, ids)

print('groups %d  mob names %d  lists changed in place %d  copied %d  rows inserted %d' % (
    len(want), len({names[k] for k in want}), len(inplace), len(clone_id), added))
if clone_id:
    print('copied list ids %d-%d' % (min(clone_id.values()), max(clone_id.values())))
print('groups with no list (left alone)', len(no_list), sorted({n for _, _, n in no_list}))
print('lists with a different steal item (left alone)', sorted(set(other_steal)))
print('steal items missing from item_basic', missing)
