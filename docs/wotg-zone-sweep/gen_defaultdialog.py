"""Write npcs/ scripts for LandSandBoat DefaultActions entries that DSP has no script for.

Usage: python gen_defaultdialog.py <lsb clone> <mission_toolkit export dir> <darkstar map conf>
The export dir holds <zone>/dialog.yml and events.yml from mission_toolkit.py for this client.
Text ids are found by exact string in the client dialog; event ids must exist on that npc in the
client event DAT. Anything that cannot be confirmed is printed and skipped. Read-only on the DB.
"""
import collections, glob, os, re, sys, yaml, mysql.connector

LSB, EXPORT, CONF = sys.argv[1:4]
norm = lambda s: re.sub('[^a-z0-9]', '', s.lower())
T = lambda v: v.decode('latin1') if isinstance(v, (bytes, bytearray)) else v
Loader = getattr(yaml, 'CSafeLoader', yaml.SafeLoader)

c = dict(re.findall(r'^(mysql_\w+):\s*(\S+)', open(CONF).read(), re.M))
db = mysql.connector.connect(host=c['mysql_host'], port=int(c['mysql_port']), user=c['mysql_login'],
                             password=c['mysql_password'], database=c['mysql_database'])
q = db.cursor()
q.execute('select npcid, name, polutils_name from npc_list')
npcs = collections.defaultdict(list)
display = collections.defaultdict(list)   # by client display name, for rows DSP suffixes (Areuhat1)
for i, n, p in q.fetchall():
    npcs[((i >> 12) & 0xFFF, norm(T(n)))].append((i, T(n)))
    if p and T(n) != 'blank':
        display[((i >> 12) & 0xFFF, norm(T(p)))].append((i, T(n)))

# rows the zone sweep slice adds
have_ids = {i for v in npcs.values() for i, _ in v}
for i, n in re.findall(r"INSERT INTO `npc_list` VALUES \((\d+),'((?:[^'\\]|\\.)*)'",
                       open('sql/slices/wotg-zone-sweep/wotg_zone_sweep.sql', encoding='utf-8').read()):
    i, n = int(i), n.replace("\\'", "'")
    if i not in have_ids:
        npcs[((i >> 12) & 0xFFF, norm(n))].append((i, n))

dsp_dirs = {norm(d): d for d in os.listdir('scripts/zones')}
export_dirs = {norm(d): d for d in os.listdir(EXPORT)}
written, skipped = [], []
ZONEIDS = {'southernsandorias': 80, 'eastronfaures': 81, 'jugnerforests': 82, 'vunkerlinlets': 83, 'batalliadownss': 84, 'lavaules': 85, 'bastokmarketss': 87, 'graubergs': 89, 'pashhowmarshlandss': 90, 'rolanberryfieldss': 91, 'westsarutabarutas': 95, 'fortkarugonarugos': 96, 'meriphataudmountainss': 97, 'sauromuguechampaigns': 98, 'beaucedineglaciers': 136, 'xarcabards': 137, 'castlezvahlbaileyss': 138, 'castlezvahlkeeps': 155, 'thronerooms': 156, 'garlaigecitadels': 164, 'theeldiemenecropoliss': 175}

def plain(s):
    return norm(re.sub(r'\$\{[^}]*\}', '', s))

for path in sorted(glob.glob(LSB + '/scripts/zones/*_[[]S]/DefaultActions.lua')):
    zdir = path.replace('\\', '/').split('/')[-2]
    zone = dsp_dirs[norm(zdir)]
    npcdir = 'scripts/zones/%s/npcs' % zone
    have = {norm(f[:-4]) for f in os.listdir(npcdir)} if os.path.isdir(npcdir) else set()
    entries = re.findall(r"\[\s*'([^']+)'\s*\]\s*=\s*\{\s*(\w+)\s*=\s*([\w.]+)[^}]*\}", open(path, encoding='utf-8').read())
    entries = [e for e in entries if norm(e[0]) not in have and not any(
        norm(n) in have for _, n in display.get((ZONEIDS.get(norm(zdir)), norm(e[0])), []))]
    if not entries:
        continue
    lsb_text = {m[0]: m[1] for m in re.findall(
        r'^\s*(\w+)\s*=\s*\d+,\s*--\s*(.*?)\s*$', open(os.path.join(os.path.dirname(path), 'IDs.lua'), encoding='utf-8').read(), re.M)}
    exp = os.path.join(EXPORT, export_dirs[norm(zdir)])
    dialog = yaml.load(open(exp + '/dialog.yml', encoding='utf-8'), Loader)['entries']
    by_text = collections.defaultdict(list)
    for idx, s in dialog.items():
        by_text[plain(str(s))].append(int(idx))
    events = None
    # DSP keeps one name where LandSandBoat numbers copies (Toppled_Cresset_1, _2)
    z = ZONEIDS.get(norm(zdir))
    bases = collections.defaultdict(set)
    for name, kind, value in entries:
        bases[re.sub(r'_\d+$', '', name)].add((kind, value))
    merged = {}
    for name, kind, value in entries:
        base = re.sub(r'_\d+$', '', name)
        if (z, norm(name)) not in npcs and len(bases[base]) == 1 and norm(base) not in have:
            name = base
        merged[name] = (name, kind, value)
    for name, kind, value in merged.values():
        where = '%s/%s' % (zone, name)
        rows = npcs.get((ZONEIDS.get(norm(zdir)), norm(name)), [])
        if not rows:
            alt = display.get((ZONEIDS.get(norm(zdir)), norm(name)), [])
            if len({n for _, n in alt}) == 1:
                rows = alt
        if not rows:
            skipped.append((where, 'no npc_list row')); continue
        dbname = rows[0][1]
        if kind == 'event':
            if events is None:
                events = collections.defaultdict(set)
                for b in yaml.load(open(exp + '/events.yml', encoding='utf-8'), Loader)['blocks']:
                    events[b.get('entity_id')].update(e['id'] for e in b.get('events', []))
            csid = int(value)
            missing = [i for i, _ in rows if csid not in events.get(i, ())]
            if missing:
                skipped.append((where, 'event %d not on npc %s in client' % (csid, missing[0]))); continue
            const, body = '', '    player:startEvent(%d);' % csid
        else:
            key = value.split('.')[-1]
            text = lsb_text.get(key, '')
            hits = by_text.get(plain(text), []) if len(plain(text)) >= 8 else []
            if not hits:
                skipped.append((where, 'text %s not found exactly: %r' % (key, text))); continue
            real = str(dialog[hits[0]]).replace('\n', ' ')
            const = 'local %s = %d; -- %s\n' % (key, hits[0], re.sub(r'\$\{[^}]*\}', '', real)[:80])
            body = ('    player:showText(npc, %s);' if kind == 'text' else '    player:messageSpecial(%s);') % key
        f = '%s/%s.lua' % (npcdir, dbname)
        os.makedirs(npcdir, exist_ok=True)
        with open(f, 'x', encoding='utf-8', newline='\n') as out:
            out.write('''-----------------------------------
-- Area: %s
--  NPC: %s
-- Default action, as in LandSandBoat
-----------------------------------
%s
function onTrade(player,npc,trade)
end;

function onTrigger(player,npc)
%s
end;

function onEventUpdate(player,csid,option)
end;

function onEventFinish(player,csid,option)
end;
''' % (zone.replace('_', ' '), dbname, ('\n' + const) if const else '', body))
        written.append((where, kind, value))

print('written', len(written), collections.Counter(k for _, k, _ in written))
print('skipped', len(skipped))
for s in skipped:
    print(' ', *s)
