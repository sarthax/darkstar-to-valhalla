"""One-off: drop per-zone digging tables and record zone-in time. Run from the repo root."""
import glob
import re

done = []
for path in sorted(glob.glob("scripts/zones/*/Zone.lua")):
    with open(path, "rb") as f:
        text = f.read().decode("latin-1")
    if "chocoboDig(player, itemMap" not in text:
        continue
    nl = "\r\n" if "\r\n" in text else "\n"
    text, a = re.subn(r"local itemMap\s*=\s*\{.*?\}[ \t]*;[ \t]*\r?\n(?:\r?\n)?", "", text, flags=re.S)
    text, b = re.subn(r"[ \t]*--[ \t]*itemid, abundance, requirement[^\r\n]*\r?\n", "", text), 0
    text, b = text
    text = text.replace("chocoboDig(player, itemMap, precheck, messageArray)",
                        "chocoboDig(player, precheck, messageArray)")
    text, c = re.subn(r"(function onZoneIn\s*\([^)]*\)[^\r\n]*\r?\n)",
                      lambda m: m.group(1) + "    chocoboDigZoneIn(player);" + nl, text)
    assert a == 1 and c == 1 and "itemMap" not in text and "DIGREQ" not in text, (path, a, c)
    with open(path, "wb") as f:
        f.write(text.encode("latin-1"))
    done.append(path)
print(len(done), "zones converted")
