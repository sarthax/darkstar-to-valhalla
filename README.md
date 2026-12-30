# Valhalla DSP backport

This repository backports gameplay and compatibility features to DSP for Valhalla. `main` is the integrated development line; `master` is historical upstream DSP, and `master-dsp` is the historical packaging base. Retained feature branches and immutable `slice/<name>-vN` tags are intentional distribution records; do not delete or rewrite them merely because their commits are integrated.

- [Restart roadmap and board reconciliation](docs/ROADMAP.md) — current priorities, untagged work, and outstanding qualification.
- [Valhalla Roadmap (Project #1)](https://github.com/users/sarthax/projects/1) — owner planning board; separate from the [Unified Agent Work Board (Project #2)](https://github.com/users/sarthax/projects/2).
- [Slice manifest](docs/slices/STATUS.json) — tagged slice catalog; regenerate the table when it changes.
- [Contributor/worker rules](AGENTS.md) — branch, review, ID and testing requirements.

### Reading the slice table

**Status** describes work disposition: `active` = ongoing; `review` = requires reconciliation or qualification, whether integrated or not; `final` = historically closed, not proof of full testing or deployment. **In main** describes integration of slice functionality, not necessarily exact retained-head ancestry. **Latest tag** is a frozen historical snapshot, not a guarantee of standalone portability or current acceptance. See the roadmap for exceptions and current evidence. Last remote audit: 2026-12-11, main `f1b568a`.

| Slice | Status | Retained branch | Latest tag | In main |
|---|---|---|---|---|
| abyssea-lights-pyxis | active | `feature/abyssea-lights-pyxis` | `slice/abyssea-lights-pyxis-v2` | yes |
| ah-charges-fix | final | `feature/ah-charges-fix` | `slice/ah-charges-fix-v3` | yes |
| assault-gm-debug-tools | final | `feature/assault-gm-debug-tools` | `slice/assault-gm-debug-tools-v1` | yes |
| assault-ilrusi-atoll-missions-1-4 | active | `feature/assault-ilrusi-atoll-missions-1-4` | `slice/assault-ilrusi-atoll-missions-1-4-v1` | yes |
| assault-lebros-cavern-missions-1-4 | active | `feature/assault-lebros-cavern-missions-1-4` | `slice/assault-lebros-cavern-missions-1-4-v1` | yes |
| assault-leujaoam-sanctum-missions-1-4 | active | `feature/assault-leujaoam-sanctum-missions-1-4` | `slice/assault-leujaoam-sanctum-missions-1-4-v1` | yes |
| assault-lockbox-appraisal | active | `feature/assault-lockbox-appraisal` | `slice/assault-lockbox-appraisal-v1` | yes |
| assault-mamool-ja-missions-1-4 | active | `feature/assault-mamool-ja-missions-1-4` | `slice/assault-mamool-ja-missions-1-4-v1` | yes |
| assault-mercenary-ranks | active | `feature/assault-mercenary-ranks` | `slice/assault-mercenary-ranks-v1` | yes |
| assault-periqia-missions-1-4 | active | `feature/assault-periqia-missions-1-4` | `slice/assault-periqia-missions-1-4-v1` | yes |
| assault-sql-fixes | final | `feature/assault-sql-fixes` | `slice/assault-sql-fixes-v1` | yes |
| assault-timeout-blackscreen-fix | final | `feature/assault-timeout-blackscreen-fix` | `slice/assault-timeout-blackscreen-fix-v1` | yes |
| base-debug-print | final | `base/debug-print` | `slice/base-debug-print-v1` | yes |
| campaign-ops | active | `feature/campaign-ops`, `feature/WotG-campaign-ops` | `slice/campaign-ops-v1` | yes |
| dev-tools-sqlcheck | final | `feature/dev-tools-sqlcheck` | `slice/dev-tools-sqlcheck-v1` | yes |
| ephemeral-moogle | final | `feature/ephemeral-moogle` | `slice/ephemeral-moogle-v5` | yes |
| event-storage | active | `feature/event-storage-npcs` | `slice/event-storage-v1` | yes |
| ferry-deck-mobs | active | `feature/ferry-deck-mobs` | `slice/ferry-deck-mobs-v2` | yes |
| gardening | final | `feature/mog-house-gardening` | `slice/gardening-v3` | yes |
| geo-run-stat-grades | active | `feature/geo-run-stat-grades` | `slice/geo-run-stat-grades-v1` | yes |
| heroines-holdfast | active | `feature/heroines-holdfast`, `feature/mumor-heroines-holdfast` | `slice/heroines-holdfast-v2` | yes |
| homepoint-audit-fixes | review | `feature/homepoint-audit-fixes` | `slice/homepoint-audit-fixes-v2` | yes |
| mog-house-2f-patio | final | `feature/mog-house-2f-patio` | `slice/mog-house-2f-patio-v1` | yes |
| mog-tablets-jugner-fix | active | `feature/mog-tablets-jugner-fix` | `slice/mog-tablets-jugner-fix-v1` | yes |
| mog-tablets-super-kupowers | active | `feature/mog-tablets-super-kupowers-v3` | `slice/mog-tablets-super-kupowers-v3` | yes |
| moghancement | final | `feature/mog-house-moghancement`, `feature/moghancement` | `slice/moghancement-v1` | yes |
| npc-id-realign | final | `feature/npc-id-realign-v3` | `slice/npc-id-realign-v3` | yes |
| nyzul-alzadaal | final | `feature/nyzul-alzadaal` | `slice/nyzul-alzadaal-v1` | yes |
| nyzul-investigation | final | `feature/nyzul-investigation` | `slice/nyzul-investigation-v1` | yes |
| nyzul-uncharted-survey | final | `feature/nyzul-uncharted-survey` | `slice/nyzul-uncharted-survey-v1` | yes |
| run-geo-jobs | active | `feature/run-geo-jobs` | `slice/run-geo-jobs-v1` | yes |
| run-geo-spell-acquisition | active | `feature/run-geo-spell-acquisition` | `slice/run-geo-spell-acquisition-v1` | yes |
| run-geo-unlock-quests | active | `feature/run-geo-unlock-quests` | `slice/run-geo-unlock-quests-v1` | yes |
| salvage-arrapago | review | `feature/salvage-arrapago-v4` | `slice/salvage-arrapago-v4` | yes |
| salvage-base | review | `feature/salvage-base-v2` | `slice/salvage-base-v2` | yes |
| salvage-bhaflau | review | `feature/salvage-bhaflau-v4` | `slice/salvage-bhaflau-v4` | yes |
| salvage-silversea | review | `feature/salvage-silversea-v4` | `slice/salvage-silversea-v4` | yes |
| salvage-zhayolm | review | `feature/salvage-zhayolm-v4` | `slice/salvage-zhayolm-v4` | yes |
| sunbreeze-event | review | `feature/sunbreeze-event-v2`, `feature/mumor-sunbreeze-festival` | `slice/sunbreeze-event-v1` | yes |
| survival-guides | review | `feature/survival-guides-v5` | `slice/survival-guides-v5` | yes (core; see roadmap) |
| symphonic-curator | final | `feature/mog-house-symphonic-curator`, `feature/symphonic-curator` | `slice/symphonic-curator-v1` | yes |
| textids-256plus-survival-guides | final | `feature/textids-256plus-survival-guides` | `slice/textids-256plus-survival-guides-v1` | yes |
| textids-sweep | final | `feature/textids-sweep` | `slice/textids-sweep-v1` | yes |
| treasure-caskets | final | `feature/treasure-caskets-v3` | `slice/treasure-caskets-v14` | yes |
| voidwalker | active | `feature/voidwalker` | `slice/voidwalker-v1` | yes |
| voidwatch-officers | review | `feature/voidwatch-officers-v2` | `slice/voidwatch-officers-v6` | yes |
| voidwatch-vwnm | review | `feature/voidwatch-vwnm-v5` | `slice/voidwatch-vwnm-v5` | yes |
| vs2019-toolset | final | `feature/vs2019-toolset` | `slice/vs2019-toolset-v1` | yes |
| weapon-additional-effect-fixes | final | `feature/weapon-additional-effect-fixes` | `slice/weapon-additional-effect-fixes-v1` | yes |
| whitegate-set-fix | final | `feature/whitegate-set-fix` | `slice/whitegate-set-fix-v1` | yes |
| chocobo-raising-core | review | `feature/chocobo-raising-core` | `slice/chocobo-raising-core-v1` | yes |

The catalog covers tagged slices; untagged branches such as Chocobo Mounts, Furnishing Acquisition and Wardrobes 5–8 are tracked in the roadmap. The previous upstream Darkstar README remains in Git history.
