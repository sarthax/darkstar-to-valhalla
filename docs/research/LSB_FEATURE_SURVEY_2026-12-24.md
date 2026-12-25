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

## Update: compared with upstream `7d61e2cbd9` (2026-12-23)

The local checkout `D:\Claude\landsandboat-latest` was fast-forwarded from `5f77448970` (kept as tag
`snapshot-2026-10-17`). 3,292 files changed; 312 pull requests merged since 2026-10-17. Much of it is not features:
spells, abilities, mob skills, weapon skills, weather and more moved from SQL to `data/*.yaml`, and upstream now
targets client `30261204_0`. Port data from the YAML files and check all IDs and text offsets against our client.

### New or reworked features (finish judged from size, TODOs and tests; not run)

| Feature | Upstream now | DSP now | Verdict |
|---|---|---|---|
| Gold World Pass | ~490 lines, no TODOs | basic world pass packet with fixed values | Complete-looking; check login server needs and client support |
| ASA missions | 15 mission files with a test each | mission IDs and a few zone hooks | Complete-looking and the best content candidate |
| A.M.A.N. Trove | ~1,100 lines, Mars and Venus battlefields, tests, 11 TODOs | none | Mostly complete; check the client has it |
| Get the Picture, Bait and Switch, A Moral Manifest, It's Not Your Vault | full quest files (300 to 840 lines, no TODOs in the three checked); tests for two | no script found for the first three | Complete-looking; rewrite from the interaction framework |
| ZNM soul plate scoring and payout | `znm.lua` ~680 lines, 2 TODOs | stub | Now the better half of the Soultrapper work |
| Besieged | Al Zahbi cutscenes and Imperial defense donations | ~420 line script | Partial; take pieces only |
| Fishing | 3,570 lines C++, reworked | 450 lines | "Starts the implementation"; still disabled by default |

Also many fixes worth mining individually: weapon skill audits for every weapon type, Expeditionary Force pet
confrontation flag, Einherjar lamp ejection, transport and level sync fixes.

Garrison, Hunt registry, Linkshell concierge and Gobbie Mystery Box are unchanged since our copy; the ratings above
stand. The Pankration verdict also stands (no Pankration file changed).
