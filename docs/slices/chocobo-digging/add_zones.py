"""One-off: switch digging on in the zones of bgwiki_regular.json and fix the
dig message ids of the zones that already had it.

usage: py add_zones.py <dsp_root> <client_root> <dat_extractor_exe> <work_dir>
Message ids are read from the client's dialog DATs (entry index = server id).
"""
import glob
import json
import os
import re
import subprocess
import sys

repo, client, exe, work = sys.argv[1:5]
here = os.path.join(repo, "docs/slices/chocobo-digging")


def read(path):
    with open(path, "rb") as f:
        return f.read().decode("latin-1")


def write(path, text):
    with open(path, "wb") as f:
        f.write(text.encode("latin-1"))


def key(s):
    return re.sub(r"[^A-Z0-9]", "", s.upper())


settings = read(os.path.join(repo, "sql/zone_settings.sql"))
zones = {n: (int(i), int(m)) for i, n, m in re.findall(
    r"INSERT INTO `zone_settings` VALUES \((\d+),\d+,'[^']*',\d+,'((?:[^'\\]|\\.)*)'[^)]*,(\d+)\);", settings)}
names = {key(n): n for n in zones}


def message_ids(zid):
    fileno = 6420 + zid if zid < 256 else 85591 + zid - 256
    out = os.path.join(work, "%d.json" % fileno)
    if not os.path.exists(out):
        subprocess.run([exe, "--extract-id", client, str(fileno), out], check=True, capture_output=True)
    with open(out, encoding="utf-8-sig") as f:
        entries = json.load(f)
    nothing = [e["Index"] for e in entries if "You dig and you dig" in e["Text"]]
    full = [e["Index"] for e in entries
            if e["Text"].startswith("You dig up") and "inventory is full" in e["Text"]]
    assert len(nothing) == 1 and len(full) == 1, (zid, nothing, full)
    return full[0], nothing[0]


def set_ids(zone, full, nothing):
    path = os.path.join(repo, "scripts/zones", zone, "TextIDs.lua")
    text = read(path)
    nl = "\r\n" if "\r\n" in text else "\n"
    lines = [("DIG_THROW_AWAY", full, "You dig up <item>, but your inventory is full."),
             ("FIND_NOTHING", nothing, "You dig and you dig, but find nothing.")]
    added = []
    for name, value, comment in lines:
        line = "%s = %d; -- %s" % (name, value, comment)
        found = list(re.finditer(r"^([ \t]*)%s[ \t]*=[^\r\n]*" % name, text, flags=re.M))
        n = len(found)
        if n:  # defined twice in places: the last one is the one Lua keeps
            m = found[-1]
            text = text[:m.start()] + m.group(1) + line + text[m.end():]
        if not n:
            added.append(line)
    if added:
        text = text.rstrip("\r\n") + nl + nl + "-- chocobo digging (client DAT)" + nl + nl.join(added) + nl
    write(path, text)


HOOK = """-----------------------------------
-- onChocoboDig
-----------------------------------
local messageArray = { DIG_THROW_AWAY, FIND_NOTHING, ITEM_OBTAINED };

function onChocoboDig(player, precheck)
    return chocoboDig(player, precheck, messageArray);
end;

"""


def add_hook(zone):
    path = os.path.join(repo, "scripts/zones", zone, "Zone.lua")
    text = read(path)
    if "chocoboDig(" in text:
        return
    nl = "\r\n" if "\r\n" in text else "\n"

    # reload TextIDs so the globals captured below are this zone's
    require = re.search(r"^[ \t]*require\s*\(\s*[\"']scripts/zones/%s/TextIDs[\"']\s*\)[^\r\n]*" % re.escape(zone),
                        text, flags=re.M)
    reload = 'package.loaded["scripts/zones/%s/TextIDs"] = nil;' % zone
    block = [] if reload in text else [reload]
    if require:
        block.append(require.group(0))
        start, end = require.start(), require.end()
    else:
        start = end = list(re.finditer(r"^require[^\r\n]*", text, flags=re.M))[-1].end()
        block = [""] + block + ['require("scripts/zones/%s/TextIDs");' % zone]
    block.append('require("scripts/globals/chocobo_digging");')
    text = text[:start] + nl.join(block) + text[end:]

    init = re.search(r"(?:^-{5,}\r?\n--[ \t]*onInitialize[^\r\n]*\r?\n-{5,}\r?\n(?:\r?\n)?)?"
                     r"^function onInitialize", text, flags=re.M)
    assert init, (zone, "no onInitialize")
    text = text[:init.start()] + HOOK.replace("\n", nl) + text[init.start():]

    text, n = re.subn(r"^((?:function onZoneIn|\w+\.onZoneIn\s*=\s*function)\s*\([^)]*\)[^\r\n]*\r?\n)",
                      lambda m: m.group(1) + "    chocoboDigZoneIn(player);" + nl, text, flags=re.M)
    assert n == 1, (zone, "onZoneIn", n)
    write(path, text)


with open(os.path.join(here, "bgwiki_regular.json"), encoding="utf-8") as f:
    wanted = [names[key(z)] for z in json.load(f)]

existing = [os.path.basename(os.path.dirname(p))
            for p in glob.glob(os.path.join(repo, "scripts/zones/*/Zone.lua"))
            if "chocoboDig(" in read(p)]

sql = []
for zone in sorted(set(existing + wanted)):
    zid, misc = zones[zone]
    set_ids(zone, *message_ids(zid))
    add_hook(zone)
    if not misc & 4:  # MISC_CHOCOBO
        pattern = r"(INSERT INTO `zone_settings` VALUES \(%d,[^\r\n]*,)%d\);" % (zid, misc)
        settings, n = re.subn(pattern, lambda m: "%s%d);" % (m.group(1), misc | 4), settings)
        assert n == 1, (zone, "zone_settings")
        sql.append("UPDATE zone_settings SET misc = misc | 4 WHERE zoneid = %d; -- %s" % (zid, zone))

write(os.path.join(repo, "sql/zone_settings.sql"), settings)
if sql:
    write(os.path.join(here, "zone_flags.sql"), "\n".join(sorted(sql)) + "\n")
print("zones", len(set(existing + wanted)), "new", len(set(wanted) - set(existing)), "flags changed", len(sql))
