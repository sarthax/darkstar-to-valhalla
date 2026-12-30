-----------------------------------
-- Area: Riverne - Site B01
--   NM: Chemical Cook Chemachiq
-- Ported from LSB ee1f794
-- WHM; standback until low MP/silence
-- Skipped: modern stun-hold, EFFECT_LOSE listener, roam face-portal pathing
-- SUPERLINK id 16896152 (Spell_Spitter_Spilospok mobid from mob_spawn_points)
-----------------------------------
require("scripts/globals/status");

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
    mob:setMobMod(MOBMOD_IDLE_DESPAWN, 180);
    mob:setMobMod(MOBMOD_ALWAYS_AGGRO, 1);
    mob:setMobMod(MOBMOD_SOUND_RANGE, 20);
    mob:setMobMod(MOBMOD_SUPERLINK, 16896152);
    mob:setMod(MOD_REFRESH, 5);
    mob:setBehaviour(bit.bor(mob:getBehaviour(), BEHAVIOUR_STANDBACK));
end;

-----------------------------------
-- onMobEngaged
-----------------------------------

function onMobEngaged(mob, target)
    mob:setBehaviour(bit.bor(mob:getBehaviour(), BEHAVIOUR_STANDBACK));
end;

-----------------------------------
-- onMobFight
-----------------------------------

function onMobFight(mob, target)
    if ((mob:getMaxMP() > 0 and math.ceil(mob:getMP() / mob:getMaxMP() * 100) or 0) < 30 or mob:hasStatusEffect(EFFECT_SILENCE) == true) then
        mob:setBehaviour(bit.band(mob:getBehaviour(), bit.bnot(BEHAVIOUR_STANDBACK)));
    end
end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
end;
