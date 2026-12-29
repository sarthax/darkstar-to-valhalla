-----------------------------------
-- Area: Ilrusi Atoll (Extermination)
--  Mob: Undead Slime
-----------------------------------
function onMobDeath(mob, player, isKiller)
end

function onMobDespawn(mob)
    local instance = mob:getInstance()
    if (instance == nil) then
        return
    end

    instance:setProgress(instance:getProgress() + 1)
    -- print(string.format("[EXTERMINATION DEBUG] Undead_Slime %u despawned -> progress + 1 = %d", mob:getID(), instance:getProgress()))
end

