"""Write sql/slices/wotg-zone-sweep/wotg_zone_sweep_spawnfix.sql: spawn type, respawn time and level fixes for
[S] zone mob groups, from LandSandBoat. Run from the repo root, against a database that does NOT have the zone
sweep slices yet: python docs/wotg-zone-sweep/gen_spawnfix.py
The database is only read; the slices and the output are applied to TEMPORARY tables.

DSP behaviour this relies on: spawntype 0 spawns at server start; respawntime 0 means the mob never comes back
after it dies; level 0 really is level 0.

1. Groups the sweep gives a position to for the first time, which LandSandBoat spawns by script only, but DSP
   would spawn at start: made scripted (spawntype 128). They did not load before the sweep.
2. respawntime 0 or 1 on a start-up group, where LandSandBoat has a plain timed respawn: use that time.
3. Level 0 (or 1 on a newly placed group): use the level range of LandSandBoat's spawns in that zone."""
import os, re
import yaml, mysql.connector

LSB = os.environ.get('LSB_DIR', 'D:/Claude/landsandboat-latest')
CONF = os.environ.get('DSP_CONF', 'D:/Claude/dsp-branches/conf/map_darkstar.conf')
S = 'sql/slices/wotg-zone-sweep/'
EARLIER = ['sql/slices/wotg-hunt-nms/wotg_hunt_nms.sql'] + [
    S + 'wotg_zone_sweep%s.sql' % x for x in ('', '_drops', '_dropfix', '_immunity', '_family')]
OUT = S + 'wotg_zone_sweep_spawnfix.sql'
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
lsb = {}                                  # (zone, name) -> {'scripted', 'respawn', 'level'}
for z, zname in zones.items():
    path = '%s/data/zones/%s/mobs.yaml' % (LSB, zname.lower().replace('_[s]', '_s').replace("'", '').replace('-', '_'))
    if not os.path.exists(path):
        print('no LSB file', path)
        continue
    y = yaml.load(open(path, encoding='utf-8'), Loader=L)
    levels = {}
    for s in (y.get('spawns') or {}).values():
        if s.get('level'):
            levels.setdefault(N(s.get('template')), []).extend(s['level'])
    for n, t in (y.get('templates') or {}).items():
        spawn = ((t or {}).get('attributes') or {}).get('spawn') or {}
        lv = levels.get(N(n))
        lsb[(z, N(n))] = {'scripted': 'scripted' in (spawn.get('type') or []),
                          'respawn': None if spawn.get('type') else spawn.get('respawn'),
                          'level': (min(lv), max(lv)) if lv else None}


def placed(prefix):
    return {(int(z), int(g)) for z, g in q(
        "select distinct (mobid>>12)&0xFFF, groupid from %smob_spawn_points "
        "where pos_x<>0 or pos_y<>0 or pos_z<>0" % prefix)}


before, after = placed(''), placed('tmp_')
rows = q("select g.zoneid,g.groupid,p.name,g.spawntype,g.respawntime,g.minLevel,g.maxLevel "
         "from tmp_mob_groups g join tmp_mob_pools p on p.poolid=g.poolid order by g.zoneid,g.groupid")

fixes, missing = [], []
for z, g, name, st, resp, mn, mx in rows:
    z, g, name = int(z), int(g), txt(name)
    if z not in zones or (z, g) not in after or st != 0:
        continue
    new = (z, g) not in before
    bad_level = (mn == 0 and mx == 0) or (new and mx == 1)
    if not (bad_level or resp == 0 or (new and resp == 1)):
        continue
    e = lsb.get((z, N(name)))
    if not e:
        missing.append((zones[z], name, g, resp, mn, mx))
        continue
    set_, where, why = [], [], []
    # Duu_Masa is 'scripted' in LSB only to delay its first spawn; DSP has no equivalent, so it stays normal
    if new and e['scripted'] and name != 'Duu_Masa_the_Onecut':
        set_.append('spawntype=128'); where.append('spawntype=0'); why.append('scripted spawn')
    elif e['respawn'] and (resp == 0 or (new and resp == 1)):
        set_.append('respawntime=%d' % e['respawn']); where.append('respawntime=%d' % resp)
        why.append('respawn %d' % e['respawn'])
    if bad_level and e['level'] and e['level'][1] > 1:
        set_.append('minLevel=%d, maxLevel=%d' % e['level']); where.append('minLevel=%d AND maxLevel=%d' % (mn, mx))
        why.append('level %d-%d' % e['level'])
    if set_:
        fixes.append((z, g, name, ', '.join(set_), ' AND '.join(where), ', '.join(why), new))
    else:
        missing.append((zones[z], name, g, resp, mn, mx))

out = ['-- Wings of the Goddess [S] zones: spawn type, respawn time and level fixes from LandSandBoat.',
       '-- Generated by docs/wotg-zone-sweep/gen_spawnfix.py. Import after wotg_zone_sweep.sql and the hunt NM',
       '-- slice (with _family.sql), map server stopped. Safe to run again. Not verified in game.']
last = None
for z, g, name, set_, where, why, new in fixes:
    if z != last:
        out.append('\n-- %s' % zones[z])
        last = z
    out.append('UPDATE `mob_groups` SET %s WHERE groupid=%d AND zoneid=%d AND %s; -- %s: %s%s' %
               (set_, g, z, where, name, why, ' (newly placed)' if new else ''))
sql = '\n'.join(out) + '\n'
open(OUT, 'w', encoding='utf-8', newline='\n').write(sql)

snap = lambda: q("select zoneid,groupid,spawntype,respawntime,minLevel,maxLevel from tmp_mob_groups order by 1,2")
apply(statements(sql))
once = snap()
apply(statements(sql))
assert once == snap()
changed = {(int(a[0]), int(a[1])) for a in once if int(a[0]) in zones} & {(f[0], f[1]) for f in fixes}
assert len(changed) == len(fixes)
print('groups fixed', len(fixes), 'newly placed', sum(f[6] for f in fixes))
for kind in ('scripted', 'respawn', 'level'):
    print(' ', kind, sum(kind in f[5] for f in fixes))
print('not fixable from LSB', len(missing))
for m in missing:
    print('  ', m)
