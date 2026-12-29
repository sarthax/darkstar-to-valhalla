-----------------------------------
-- Area: Bibiki Bay
--   NM: Dalham
-- Ported from LSB ee1f794; CoP kill flag retained
-- Skipped: addImmunity Lua, injectActionPacket 2hr anim, SLEEP_MEVA
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/missions");
require("scripts/globals/magic");
require("scripts/globals/msg");

-----------------------------------
-- onMobInitialize
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 180);
end;

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, mob:getShortID());
    mob:setMod(MOD_WATER_ABSORB, 100);
    mob:setLocalVar("multihitControl", 0);
end;

-----------------------------------
-- onAdditionalEffect
-----------------------------------

function onAdditionalEffect(mob, target, damage)
    local dmg = math.floor(damage / 2);
    local params = {};
    params.bonusmab = 0;
    params.includemab = false;
    dmg = addBonusesAbility(mob, ELE_WATER, target, dmg, params);
    dmg = dmg * applyResistanceAddEffect(mob, target, ELE_WATER, 0);
    dmg = adjustForTarget(target, dmg, ELE_WATER);
    dmg = finalMagicNonSpellAdjustments(mob, target, ELE_WATER, dmg);
    return SUBEFFECT_WATER_DAMAGE, msgBasic.ADD_EFFECT_DMG, dmg;
end;

-----------------------------------
-- onMobFight
-----------------------------------

function onMobFight(mob, target)
    local mobHPP = mob:getHPP();
    local ctrl = mob:getLocalVar("multihitControl");

    if (mobHPP < 75 and ctrl == 0) then
        mob:setLocalVar("multihitControl", 1);
        mob:setMod(MOD_DOUBLE_ATTACK, 100);
    elseif (mobHPP < 50 and ctrl == 1) then
        mob:setLocalVar("multihitControl", 2);
        mob:setMod(MOD_DOUBLE_ATTACK, 0);
        mob:setMod(MOD_TRIPLE_ATTACK, 100);
    elseif (mobHPP < 25 and ctrl == 2) then
        mob:setLocalVar("multihitControl", 3);
        mob:setMod(MOD_TRIPLE_ATTACK, 0);
        mob:setMod(MOD_QUAD_ATTACK, 100);
    end
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    if (player:getCurrentMission(COP) == CALM_BEFORE_THE_STORM and player:getVar("COP_Dalham_KILL") == 0) then
        player:setVar("COP_Dalham_KILL", 1);
    end
end;
