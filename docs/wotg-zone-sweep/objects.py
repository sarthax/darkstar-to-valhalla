"""Dry run: containers, points and other objects in the WotG [S] zones, and LandSandBoat NPC scripts DSP lacks.
Run from the repo root: python docs/wotg-zone-sweep/objects.py   (reads only; writes objects.csv and lsb_scripts.csv)"""
import collections as C, contextlib, csv, glob, io, os, re, runpy
with contextlib.redirect_stdout(io.StringIO()):
    g = runpy.run_path('docs/wotg-zone-sweep/sweep.py')
zones, zone, N, BLANK, dat, dnpc, dmob, npcs, haspos, LSB = (g[k] for k in ('zones', 'zone', 'N', 'BLANK', 'dat', 'dnpc', 'dmob', 'npcs', 'haspos', 'LSB'))
sql = open('sql/slices/wotg-zone-sweep/wotg_zone_sweep.sql', encoding='utf-8').read()
added = {int(i) for i in re.findall(r'INSERT INTO `(?:npc_list|mob_spawn_points)` VALUES \((\d+),', sql)}
moved = {r['id'] for r in npcs if r['action'] == 'ADD_POSITION'}

KINDS = [('named coffer', r'^(adder|bison|coyote|dhole|eland) coffer$'), ('treasure chest or coffer', r'^treasure (chest|coffer)$'),
         ('armoury crate', r'armoury crate'), ('casket', r'casket'), ('??? point', r'^\?\?\?$'),
         ('system object', r'planar rift|riftworn pyxis|survival guide|home point|waypoint|cavernous maw|field manual|grounds tome')]
def kind(n): return next((k for k, p in KINDS if re.search(p, n.strip().lower())), None)
def scripts(root, z): return {N(os.path.basename(p)[:-4]) for p in glob.glob('%s/scripts/zones/%s/npcs/*.lua' % (root, glob.escape(zones[z])))}

rows, missing = [], []
for z in zones:
    ds, ls = scripts('.', z), scripts(LSB, z)
    groups = C.defaultdict(list)
    for i, n in dat.items():
        if zone(i) == z and kind(n):
            groups[n.strip()].append(i)
    for n, ids in sorted(groups.items()):
        have = [i for i in ids if i in dnpc or i in dmob or i in added]
        rows.append(dict(zone_id=z, zone=zones[z], kind=kind(n), name=n, client=len(ids), dsp_or_slice=len(have),
                         positioned=sum(i in added or i in moved or (i in dnpc and haspos(dnpc[i]['pos'])) or (i in dmob and haspos(dmob[i]['pos'])) for i in have),
                         dsp_script='Y' if N(n) in ds else '', lsb_script='Y' if N(n) in ls else ''))
    for p in sorted(glob.glob('%s/scripts/zones/%s/npcs/*.lua' % (LSB, glob.escape(zones[z])))):
        name = os.path.basename(p)[:-4]
        if N(name) in ds: continue
        text = open(p, encoding='utf-8', errors='replace').read()
        missing.append(dict(zone_id=z, zone=zones[z], script=name, lines=len(text.splitlines()),
                            in_client='Y' if any(zone(i) == z and N(v) == N(name) for i, v in dat.items()) else ''))
for f, r in (('objects.csv', rows), ('lsb_scripts.csv', missing)):
    with open('docs/wotg-zone-sweep/' + f, 'w', newline='', encoding='utf-8') as h:
        w = csv.DictWriter(h, fieldnames=list(r[0])); w.writeheader(); w.writerows(r)
T = C.defaultdict(C.Counter)
for r in rows:
    for k in ('client', 'dsp_or_slice', 'positioned'): T[r['kind']][k] += r[k]
    T[r['kind']]['zones_scripted_dsp'] += bool(r['dsp_script']); T[r['kind']]['zones_scripted_lsb'] += bool(r['lsb_script']); T[r['kind']]['zonerows'] += 1
for k, v in T.items(): print(k, dict(v))
print('LSB npc scripts DSP lacks', len(missing), 'in client', sum(bool(m['in_client']) for m in missing), 'over 15 lines', sum(m['lines'] > 15 for m in missing))
print(C.Counter(m['script'] for m in missing).most_common(15))
left = [n for i, n in dat.items() if zone(i) in zones and not BLANK(n) and i not in dnpc and i not in dmob and i not in added]
print('client-named entities (mobs included) with no row in DSP or the slice', len(left), dict(C.Counter(kind(n) or 'other (mostly mobs and NPCs)' for n in left)))
