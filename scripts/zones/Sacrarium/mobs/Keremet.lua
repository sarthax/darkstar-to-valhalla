-----------------------------------
-- Area: Sacrarium
--  MOB: Keremet
-----------------------------------

-----------------------------------
-- onMobSpawn
-----------------------------------

function onMobSpawn(mob)
end;

-----------------------------------
-- onMobFight
-----------------------------------

function onMobFight(mob,target)

    local Keremet = mob:getID();

    -- Send spawned skeleton "pets" to Keremet's target

    for i = Keremet+1, Keremet+12 do
        if (GetMobAction(i) == 16) then
            GetMobByID(i):updateEnmity(target);
        end
    end

end;

-----------------------------------
-- onMobDeath
-----------------------------------

function onMobDeath(mob, player, isKiller)
    -- Keremet is not part of Secrets of Worship (LSB: Mariselle only).
end;