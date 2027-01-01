"""Write sql/slices/wotg-zone-sweep/wotg_zone_sweep_dropfix.sql: base-data repair for [S] zone mob groups that
point at drop lists 1, 2 or 4 (Dynamis currency, Absolute Virtue and similar lists of other mobs).
Run from the repo root: python docs/wotg-zone-sweep/gen_dropfix.py
The database is only read; the earlier slices and the output are applied to TEMPORARY tables.
Run it against a database that does NOT yet contain these slices.

A group is changed only when its current list shares no item with LandSandBoat's drops for that mob. It gets
a new list with LandSandBoat's loot, or no list when LandSandBoat has none. The old lists are not touched."""
import os, re
import yaml, mysql.connector

LSB = os.environ.get('LSB_DIR', 'D:/Claude/landsandboat-latest')
CONF = os.environ.get('DSP_CONF', 'D:/Claude/dsp-branches/conf/map_darkstar.conf')
EARLIER = ['sql/slices/wotg-hunt-nms/wotg_hunt_nms.sql', 'sql/slices/wotg-zone-sweep/wotg_zone_sweep.sql',
           'sql/slices/wotg-zone-sweep/wotg_zone_sweep_drops.sql']
OUT = 'sql/slices/wotg-zone-sweep/wotg_zone_sweep_dropfix.sql'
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
rates = yaml.load(open(LSB + '/data/enums/drop_rate.yaml', encoding='utf-8'), Loader=L)['values']
lsbitem = {k: v['id'] for k, v in yaml.load(open(LSB + '/data/items.yaml', encoding='utf-8'), Loader=L)['items'].items()}
renamed = {}                                   # LSB key whose id has another name here (reported)


def item(key):
    i = lsbitem[key]
    assert i in items, ('item missing from item_basic', key, i)
    if N(items[i]) != N(key):
        renamed[key] = (i, items[i])
    return i


def rows_of(loot):
    """(droptype, groupid, grouprate, itemid, itemrate) rows for one LSB loot block."""
    out = []
    for d in loot.get('drops') or []:
        chance = d['chance']
        rate = rates[chance] if isinstance(chance, str) else int(chance)
        if 'item' in d:
            out.append((0, 0, 1000, item(d['item']), rate))
        else:
            total = float(sum(d['one_of'].values()))
            for key, weight in d['one_of'].items():
                out.append((0, 0, 1000, item(key), max(1, round(rate * weight / total))))
    for droptype, k in ((2, 'steal'), (4, 'despoil')):
        v = loot.get(k) or []
        for key in [v] if isinstance(v, str) else v:
            out.append((droptype, 0, 1000, item(key), 0))
    assert all(0 <= r[4] <= 1000 for r in out), loot
    return tuple(out)


templates = {}
for z, name in zones.items():
    d = name.lower().replace('_[s]', '_s').replace("'", '').replace('-', '_')
    y = yaml.load(open('%s/data/zones/%s/mobs.yaml' % (LSB, d), encoding='utf-8'), Loader=L)
    for k, v in (y.get('templates') or {}).items():
        templates[(z, N(k))] = v or {}

BAD = (1, 2, 4)
groups = q("""select distinct g.zoneid,g.groupid,p.name,g.dropid
    from tmp_mob_spawn_points s
    join tmp_mob_groups g on g.groupid=s.groupid and g.zoneid=((s.mobid>>12)&4095)
    join tmp_mob_pools p on p.poolid=g.poolid
    where g.zoneid in (%s) and g.dropid in (%s) order by g.zoneid,p.name,g.groupid""" %
           (','.join(map(str, zones)), ','.join(map(str, BAD))))
current = {d: {r[0] for r in q('select itemid from tmp_mob_droplist where dropid=%d and droptype in (0,1)' % d)} for d in BAD}
used = {r[0] for r in q('select distinct dropid from tmp_mob_droplist')} | {r[0] for r in q('select distinct dropid from tmp_mob_groups')}
free = iter(range(max(used & set(range(MAX_DROPID))) + 1, MAX_DROPID))

lists, updates, kept = {}, [], []
for z, gid, pool, dropid in groups:
    t = templates.get((z, N(txt(pool))))
    if t is None:                              # LandSandBoat does not know the mob
        if dropid in (1, 4):                   # currency and Absolute Virtue lists are never right here
            updates.append((z, gid, txt(pool), dropid, 0))
        else:
            kept.append((z, txt(pool), dropid, 'no LSB template'))
        continue
    rows = rows_of(t.get('loot') or {})
    if current[dropid] & {r[3] for r in rows if r[0] == 0}:
        kept.append((z, txt(pool), dropid, 'shares items with LSB'))
        continue
    did = 0
    if rows:
        if rows not in lists:
            lists[rows] = (next(free), [])
        did = lists[rows][0]
        lists[rows][1].append(txt(pool))
    updates.append((z, gid, txt(pool), dropid, did))

assert updates, 'nothing to do'
out = ['-- Wings of the Goddess [S] zones: mob groups that pointed at another mob\'s drop list (1, 2 or 4).',
       '-- Generated by docs/wotg-zone-sweep/gen_dropfix.py. Import AFTER wotg_zone_sweep_drops.sql and BEFORE',
       '-- wotg_zone_sweep_steal.sql, with the map server stopped. New rates are LandSandBoat\'s; not verified in game.',
       '']
if lists:
    out.append('DELETE FROM `mob_droplist` WHERE dropid IN (%s);' % ','.join(str(i) for i, _ in lists.values()))
for rows, (did, names) in lists.items():
    out.append('-- %d: %s' % (did, ', '.join(sorted(set(names)))))
    for r in rows:
        out.append('INSERT INTO `mob_droplist` VALUES (%d,%d,%d,%d,%d,%d); -- %s' % ((did,) + r + (items[r[3]],)))
out.append('')
for z, gid, pool, old, did in updates:
    out.append('UPDATE `mob_groups` SET dropid=%d WHERE groupid=%d AND zoneid=%d; -- %s (was %d)' % (did, gid, z, pool, old))
sql = '\n'.join(out) + '\n'
open(OUT, 'w', encoding='utf-8', newline='\n').write(sql)

for _ in range(2):
    apply(statements(sql))
for z, gid, _, _, did in updates:
    assert q('select dropid from tmp_mob_groups where groupid=%d and zoneid=%d' % (gid, z))[0][0] == did
assert all(q('select count(*) from tmp_mob_droplist where dropid=%d' % did)[0][0] == len(rows) for rows, (did, _) in lists.items())
print('groups fixed %d  new lists %d  rows %d' % (len(updates), len(lists), sum(map(len, lists))))
for u in updates:
    print('  ', u)
print('left alone', kept)
