# LandSandBoat feature survey (2026-12-24)

Source: local LandSandBoat checkout `5f77448970` (2026-10-17). Upstream head `7d61e2cbd9` is 859 commits newer; only the
Pankration, Colosseum, soul and Monstrosity file names were compared against it (one Monstrosity data file changed).
Sizes and TODO counts indicate effort and finish, not that a feature works. Nothing here was built or run.

## Pankration: not ready to port

Present upstream: feral skill data table (`scripts/data/pankration.lua`, levelling flags all off), prohibited family list,
soul plate and soul reflector item data in C++, Soultrapper items, the jetton exchange and shop NPC (Zandjarl) and the
gate. Not found: monster registration in a reflector, training or growth, matches, arena battle logic, ranking or rewards.
The one global random-skill function is marked in its own TODO as made up. DSP already has the items in SQL and a
Zandjarl script.

The part that does stand alone is soul plate capture (Soultrapper), which feeds the ZNM Zeni system.

## Candidates DSP has little or none of

| Feature | Upstream size | DSP now | Notes |
|---|---:|---|---|
| Garrison | ~1,500 lines, no TODOs | none | Enabled by default; 5 open issues mention it; needs level restriction and confrontation support checked |
| Hunt registry | ~1,400 lines, no TODOs | none | Script only on the surface; check bindings and currency |
| Linkshell concierge | ~360 lines, no TODOs | none | Small |
| Gobbie Mystery Box and daily points | ~370 lines | none | Small; check item tables against the client date |
| Chocobo digging | ~2,500 lines, 5 TODOs | ~220 lines | Rewrite; pairs with the raising digging silks |
| Einherjar | ~2,100 lines, 12 TODOs | none | Shared treasure pool not implemented |
| Soultrapper and ZNM Zeni | ~1,200 lines | stub | Needs soul plate item data support in C++ |
| Expeditionary Force | ~1,100 lines | none | Upstream notes uncaptured rules |
| Monstrosity | ~4,000 lines, 16 TODOs | none | Large C++ and packet work |
| Records of Eminence | ~11,500 lines | ~100 lines | Very large; client-version risk |

Fishing is larger upstream (3,400 lines of C++ against 450 here) but ships disabled with "ENABLE AT YOUR OWN RISK".

Suggested order: a small one first to measure porting cost (Linkshell concierge or Gobbie box), then Garrison or Hunt
registry, then chocobo digging.
