-----------------------------------
-- Boreas Mantle
-- Description: Spawns 4 clones of Phantom Puk that despawn after 30s
-- Mirrors LandSandBoat scripts/actions/mobskills/boreas_mantle.lua
-----------------------------------
require("scripts/globals/status");
require("scripts/globals/msg");
-----------------------------------

function onMobSkillCheck(target, mob, skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local mobId = mob:getID();
    if (mobId == 17051655 or mobId == 17051661 or mobId == 17051667) then
        local player = mob:getTarget();
        local clonehp = 500;
        local hpp = mob:getHPP() / 100;
        if (hpp <= 0) then
            hpp = 0.01;
        end
        local maxhp = math.ceil(clonehp / hpp);

        for cloneId = mobId + 1, mobId + 4 do
            local clone = SpawnMob(cloneId);
            if (clone ~= nil) then
                -- DSP has no setMaxHP(); MOD_HP is flat HP added in UpdateHealth().
                clone:addMod(MOD_HP, maxhp - clone:getMaxHP());
                clone:updateHealth();
                clone:setHP(clonehp);
                clone:setPos(mob:getXPos(), mob:getYPos(), mob:getZPos());
                if (player ~= nil) then
                    clone:updateEnmity(player);
                end
            end
        end

        mob:timer(30000, function(mobArg)
            for cloneId = mobId + 1, mobId + 4 do
                local clone = GetMobByID(cloneId);
                if (clone ~= nil and clone:isSpawned()) then
                    DespawnMob(cloneId);
                end
            end
        end);
    end

    skill:setMsg(msgBasic.NONE);
    return 0;
end;
