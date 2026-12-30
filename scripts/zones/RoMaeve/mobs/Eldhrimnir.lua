-----------------------------------
-- Area: Ro'Maeve
--  Mob: Eldhrimnir
-- Ported from LSB ee1f794 (Orastery Woes)
-- Annals of Truth (WS trials) death hook retained from feat/quests-ws-1
-- SQL: pool 1194 cmbDmgMult 150 (exclusive)
-- Skipped: addImmunity Lua, SILENCE_RES_RANK, xi.hunts
-- Mob id 17277126 from sql/mob_spawn_points.sql
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/magic");
require("scripts/globals/msg");
require("scripts/globals/keyitems");
require("scripts/globals/ws_quest");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
    mob:setMobMod(MOBMOD_EXP_BONUS, -100);
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 180);
end;

-----------------------------------
-- onAdditionalEffect
-----------------------------------

function onAdditionalEffect(mob, target, damage)
    local chance = 100;
    if (math.random(0, 99) >= chance) then
        return 0, 0, 0;
    end
    local power = math.random(1, math.max(1, math.floor(damage / 2)));
    local params = {};
    params.bonusmab = 0;
    params.includemab = false;
    power = addBonusesAbility(mob, ELE_DARK, target, power, params);
    power = power * applyResistanceAddEffect(mob, target, ELE_DARK, 0);
    power = adjustForTarget(target, power, ELE_DARK);
    power = finalMagicNonSpellAdjustments(mob, target, ELE_DARK, power);
    if (power < 0) then
        power = 0;
    end
    return SUBEFFECT_HP_DRAIN, msgBasic.ADD_EFFECT_HP_DRAIN, mob:addHP(power);
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    wsQuest.onAnnalsNmDeath(mob, player);
end;
