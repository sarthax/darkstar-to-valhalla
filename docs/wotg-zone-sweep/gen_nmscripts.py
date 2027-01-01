"""Write DSP behaviour scripts for [S] NMs that had none, from LandSandBoat's scripts.

Run from the repository root. Existing script files are never overwritten.
Lottery pairs are also listed in scripts/globals/wotg_lottery.lua and need
sql/slices/wotg-zone-sweep/wotg_zone_sweep_lottery.sql (spawntype 32).
"""
import os

CO, LV, BD = "Castle_Oztroja_[S]", "La_Vaule_[S]", "Beadeaux_[S]"


def despawn(lo, hi):
    return "    mob:setRespawnTime(math.random(%d, %d));" % (lo, hi)


# (zone, mob, job special, initialize lines, fight lines, despawn lines, notes)
NMS = [
    (CO, "Asterion", True, [], [], [despawn(7200, 14400)],
     ["Not ported: attack delay ramp and the skill list change at 50% HP."]),
    (CO, "Dee_Zelko_the_Esoteric", True,
     ["    mob:setMobMod(MOBMOD_MAGIC_COOL, 14);", "    mob:setMod(MOD_UFASTCAST, 100);"], [],
     [despawn(7200, 14400)], ["Not ported: spell lists that change with HP."]),
    (CO, "Duu_Masa_the_Onecut", True, [], [], [despawn(7200, 14400)], []),
    (CO, "Duu_Nazo_the_Spryfooted", False,
     ["    mob:setMobMod(MOBMOD_EXP_BONUS, -100);", "    mob:setMobMod(MOBMOD_GIL_MAX, -1);",
      "    mob:setMod(MOD_REGEN, 100);"], [], [], []),
    (CO, "Fleshgnasher", True, [], [], [despawn(7200, 14400)], []),
    (CO, "Loo_Kutto_the_Pensive", True, [],
     ["    -- Store TP rises as HP falls: 20 at full HP, 200 from 25% down",
      "    local lost = math.max(0, math.min(100 - mob:getHPP(), 75));",
      "    mob:setMod(MOD_STORETP, 20 + math.floor(lost * 2.4));"],
     [despawn(7200, 14400)], []),
    (CO, "Maa_Illmu_the_Bestower", True,
     ["    mob:setMobMod(MOBMOD_MAGIC_COOL, 6);", "    mob:setMod(MOD_SILENCERES, 100);"], [],
     [despawn(7200, 14400)], []),
    (CO, "Marquis_Forneus", True, [], [], [despawn(18000, 21600)], []),
    (CO, "Suu_Xicu_the_Cantabile", True, [], [], [despawn(14400, 18000)],
     ["Not ported: the pets called at 50% and 25% HP."]),
    (CO, "Vee_Ladu_the_Titterer", True, [], [], [despawn(7200, 14400)], []),
    (LV, "Agrios", False, [], [], [despawn(7200, 14400)], []),
    (LV, "All-seeingOnyx", False, [], [], [despawn(7200, 14400)], []),
    (LV, "CogtoothSkagno", True, [], [], [despawn(7200, 14400)], []),
    (LV, "CoinbiterCjakn", True, [], [], [despawn(7200, 14400)], []),
    (LV, "FalsespinnerBh", True, [], [], [despawn(7200, 14400)], []),
    (LV, "FeebleschemeBh", True, [], [], [despawn(7200, 14400)], []),
    (LV, "DraketraderZlo", False,
     ["    mob:setMod(MOD_REGAIN, 400);"],
     ["    -- Attack rises once at half HP",
      "    if (mob:getHPP() <= 50 and mob:getLocalVar(\"rage\") == 0) then",
      "        mob:setLocalVar(\"rage\", 1);",
      "        mob:addMod(MOD_ATT, 100);",
      "    end;"],
     [despawn(7200, 18000)], ["Not ported: the repeated Jump pattern."]),
]

# lottery NMs: cooldown and spawn handling come from wotg_lottery
LOTTERY = [(BD, "Ea_Tho_Cruelheart"), (BD, "Ba_Tho_Mercifulheart"), (CO, "Zhuu_Buxu_the_Silent"),
           (CO, "Aa_Xalmo_the_Savage"), (LV, "HawkeyedDnatba"), (LV, "AshmakerGotblu")]

PLACEHOLDERS = [(BD, "Adaman_Quadav", "Ea_Tho_Cruelheart and Ba_Tho_Mercifulheart"),
                (CO, "Yagudo_Sentinel", "Zhuu_Buxu_the_Silent and Aa_Xalmo_the_Savage"),
                (LV, "OrcishBowshoot", "HawkeyedDnatba"),
                (LV, "OrcishAugur", "AshmakerGotblu")]


def func(name, args, body):
    return ["", "function %s(%s)" % (name, args)] + body + ["end;"]


def write(zone, mob, lines):
    path = os.path.join("scripts", "zones", zone, "mobs", mob + ".lua")
    if os.path.exists(path):
        print("skip (exists)", path)
        return 0
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines) + "\n")
    return 1


def nm_script(zone, mob, special, init, fight, gone, notes, lottery=False):
    out = ["-----------------------------------",
           "-- Area: " + zone.replace("_", " "),
           "--   NM: " + mob]
    out += ["-- " + n for n in notes]
    out += ["-----------------------------------"]
    if init:
        out.append('require("scripts/globals/status");')
    if lottery:
        out.append('require("scripts/globals/wotg_lottery");')
    if special:
        out.append('require("scripts/mixins/job_special");')
    # mob mods and mods are set on spawn so they are re-applied on every pop
    spawn = (["    JobSpecialMix.onSpawn(mob);"] if special else []) + init
    if spawn:
        out += func("onMobSpawn", "mob", spawn)
    if special:
        out += func("onMobEngaged", "mob, target", ["    JobSpecialMix.onEngage(mob);"])
        out += func("onMobFight", "mob, target", ["    JobSpecialMix.onFight(mob, target);"] + fight)
    elif fight:
        out += func("onMobFight", "mob, target", fight)
    out += func("onMobDeath", "mob, player, isKiller", [])
    if lottery:
        gone = ["    wotgLotteryNmDespawn(mob);"]
    if gone:
        out += func("onMobDespawn", "mob", gone)
    return write(zone, mob, out)


made = sum(nm_script(*n) for n in NMS)
made += sum(nm_script(z, m, True, [], [], [], [], lottery=True) for z, m in LOTTERY)
for zone, mob, nms in PLACEHOLDERS:
    lines = ["-----------------------------------",
             "-- Area: " + zone.replace("_", " "),
             "--   Mob: %s (placeholder for %s)" % (mob, nms),
             "-----------------------------------",
             'require("scripts/globals/wotg_lottery");']
    lines += func("onMobDeath", "mob, player, isKiller", [])
    lines += func("onMobDespawn", "mob", ["    wotgPlaceholderDespawn(mob);"])
    made += write(zone, mob, lines)
print("written", made)
