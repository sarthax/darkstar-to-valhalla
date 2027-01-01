"""Write sql/slices/wotg-zone-sweep/wotg_zone_sweep_drops.sql: LandSandBoat loot for [S] zone mob groups
that have no drop list. Run from the repo root: python docs/wotg-zone-sweep/gen_drops.py
The database is only read; the two earlier slices and the output are applied to TEMPORARY tables.
Run it against a database that does NOT yet contain these slices.

DSP rolls every mob_droplist row on its own (groupId is ignored), so an LSB "one_of" entry is split:
each item gets its share of the group's chance. Steal and despoil rows follow DSP's convention
(droptype 2 / 4, rate 0 so they never drop on death)."""
import os, re
import yaml, mysql.connector

LSB = os.environ.get('LSB_DIR', 'D:/Claude/landsandboat-latest')
CONF = os.environ.get('DSP_CONF', 'D:/Claude/dsp-branches/conf/map_darkstar.conf')
EARLIER = ['sql/slices/wotg-hunt-nms/wotg_hunt_nms.sql', 'sql/slices/wotg-zone-sweep/wotg_zone_sweep.sql']
OUT = 'sql/slices/wotg-zone-sweep/wotg_zone_sweep_drops.sql'
FLOOR = 4814                                   # test servers use lists up to 4768; hunt NMs take 4769-4813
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

# groups that spawn something and have no drop rows at all
groups = q("""select distinct g.zoneid,g.groupid,p.name,p.mobType,g.dropid
    from tmp_mob_spawn_points s
    join tmp_mob_groups g on g.groupid=s.groupid and g.zoneid=((s.mobid>>12)&4095)
    join tmp_mob_pools p on p.poolid=g.poolid
    where g.zoneid in (%s) and not exists (select 1 from tmp_mob_droplist d where d.dropid=g.dropid)
    order by g.zoneid,p.name,g.groupid""" % ','.join(map(str, zones)))

lists, updates, dangling = {}, [], []
used = {r[0] for r in q('select distinct dropid from tmp_mob_droplist')} | {r[0] for r in q('select distinct dropid from tmp_mob_groups')}
free = (i for i in range(max(FLOOR, max(used & set(range(MAX_DROPID))) + 1), MAX_DROPID))
for z, gid, pool, mobtype, dropid in groups:
    loot = templates.get((z, N(txt(pool))), {}).get('loot')
    rows = rows_of(loot) if loot else ()
    if not rows:
        continue
    if dropid:                                 # points at a list with no rows: leave for a person
        dangling.append((z, gid, txt(pool), dropid))
        continue
    if rows not in lists:
        lists[rows] = (next(free), [])
    lists[rows][1].append(txt(pool))
    updates.append((z, gid, txt(pool), (mobtype or 0) & 2, lists[rows][0]))

assert lists, 'nothing to do'
out = ['-- Wings of the Goddess [S] zones: LandSandBoat loot for mob groups that had no drop list.',
       '-- Generated by docs/wotg-zone-sweep/gen_drops.py. Import AFTER wotg_hunt_nms.sql and wotg_zone_sweep.sql,',
       '-- with the map server stopped. Re-run it after a base mob_groups or mob_droplist reimport.',
       '-- Rates are LandSandBoat\'s; none are verified in game.',
       '',
       'DELETE FROM `mob_droplist` WHERE dropid IN (%s);' % ','.join(str(i) for i, _ in lists.values())]
for rows, (did, names) in lists.items():
    out.append('-- %d: %s' % (did, ', '.join(sorted(set(names)))))
    for r in rows:
        out.append('INSERT INTO `mob_droplist` VALUES (%d,%d,%d,%d,%d,%d); -- %s' % ((did,) + r + (items[r[3]],)))
out.append('')
for z, gid, pool, _, did in updates:
    out.append('UPDATE `mob_groups` SET dropid=%d WHERE groupid=%d AND zoneid=%d; -- %s' % (did, gid, z, pool))
sql = '\n'.join(out) + '\n'
open(OUT, 'w', encoding='utf-8', newline='\n').write(sql)

# dry run on the temporary copies, twice (the file must be safe to re-import)
for _ in range(2):
    apply(statements(sql))
ids = ','.join(str(i) for i, _ in lists.values())
nrows = sum(len(r) for r in lists)
assert q('select count(*) from tmp_mob_droplist where dropid in (%s)' % ids)[0][0] == nrows
linked = q('select count(*) from tmp_mob_groups where dropid in (%s)' % ids)[0][0]
assert linked == len(updates), (linked, len(updates))

print('groups %d  nm groups %d  mob names %d  nm names %d' % (
    len(updates), sum(1 for u in updates if u[3]), len({u[2] for u in updates}), len({u[2] for u in updates if u[3]})))
print('lists %d (%d-%d)  rows %d' % (len(lists), min(i for i, _ in lists.values()), max(i for i, _ in lists.values()), nrows))
print('zone/name pairs', len({(u[0], u[2]) for u in updates}), ' empty-list groups skipped', dangling)
rest = 'select count(*) from tmp_mob_spawn_points s join tmp_mob_groups g on g.groupid=s.groupid and g.zoneid=((s.mobid>>12)&4095) where g.zoneid in (%s) and not exists (select 1 from tmp_mob_droplist d where d.dropid=g.dropid)' % ','.join(map(str, zones))
print('spawn rows in [S] zones still without drops', q(rest)[0][0])
print('item names that differ from LSB:', renamed)
