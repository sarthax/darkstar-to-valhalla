-----------------------------------
-- Area: Qu'Bia Arena
--  MOB: Anansi
-- KSNM: Come Into My Parlor
-- Mirrors LandSandBoat scripts/zones/QuBia_Arena/mobs/Anansi.lua
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/msg");
-----------------------------------

function onMobInitialize(mob)
    mob:setMobMod(MOBMOD_ADD_EFFECT, 1);
    mob:setMobMod(MOBMOD_MAGIC_COOL, 25);
    mob:setMod(MOD_SILENCERES, 100);
    mob:setMod(MOD_PETRIFYRES, 100);
    mob:setMod(MOD_SLEEPRES, 100);
    mob:setMod(MOD_LULLABYRES, 100);
end;

function onMobSpawn(mob)
    mob:setBehaviour(BEHAVIOUR_NO_DESPAWN);
end;

function onAdditionalEffect(mob, target, damage)
    if (math.random(1, 100) <= 20) then
        if (not target:hasStatusEffect(EFFECT_POISON)) then
            target:addStatusEffect(EFFECT_POISON, 50, 3, 40);
        end
        return SUBEFFECT_POISON, msgBasic.ADD_EFFECT_STATUS, EFFECT_POISON;
    end
    return 0, 0, 0;
end;

-- When Anansi dies, its 8 sons (+2..+9, skipping Armoury Crate at +1)
-- spawn one every 5 seconds after an initial 10-second delay.
function onMobDeath(mob, player, isKiller)
    if (isKiller) then
        local offset = mob:getID() + 1;
        local posX = mob:getXPos();
        local posY = mob:getYPos();
        local posZ = mob:getZPos();

        mob:timer(10000, function(mobArg)
            for i = 1, 8 do
                mobArg:timer((i - 1) * 5000, function(mobArg2)
                    SpawnMob(offset + i);
                    local son = GetMobByID(offset + i);
                    if (son ~= nil) then
                        if (i == 1) then
                            son:setPos(posX, posY, posZ);
                        else
                            son:setPos(posX + math.random(-1, 1) * 0.5, posY, posZ + math.random(-1, 1) * 0.5);
                        end
                        if (player ~= nil) then
                            son:updateEnmity(player);
                        end
                    end
                    if (i == 8) then
                        mobArg2:timer(5000, function(mobArg3)
                            mobArg3:setBehaviour(BEHAVIOUR_NONE);
                        end);
                    end
                end);
            end
        end);
    end
end;
