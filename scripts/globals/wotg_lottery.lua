-----------------------------------
-- WotG [S] lottery NMs: placeholder handling
-- Placeholder ids, chance (%) and cooldown (s) taken from LandSandBoat
-----------------------------------

local WOTG_LOTTERY =
{
    [17109296] = { chance =  5, cooldown = 3600, ph = { 17109295 } }, -- Goblintrap <- Battrap
    [17109338] = { chance =  5, cooldown = 3600, ph = { 17109268, 17109306, 17109307, 17109308 } }, -- Skogs_Fru <- Ladybug
    [17113381] = { chance = 10, cooldown = 3600, ph = { 17113380 } }, -- Drumskull <- OrcishVeteran
    [17121576] = { chance = 10, cooldown = 3600, ph = { 17121554 } }, -- LaVelue <- Smilodon
    [17137821] = { chance = 10, cooldown = 3600, ph = { 17137820 } }, -- Gloomanita <- Coppercap
    [17141962] = { chance =  5, cooldown = 10800, ph = { 17141958, 17141959, 17141960, 17141963, 17141964, 17141965, 17141966, 17141967 } }, -- Kotan-kor_Kamuy <- Grauberg_Hippogryph
    [17141979] = { chance = 10, cooldown = 3600, ph = { 17141978 } }, -- Scitalis <- Ajattara
    [17166543] = { chance = 10, cooldown = 3600, ph = { 17166542 } }, -- Jeduah <- Tiny_Lycopodium
    [17170499] = { chance =  5, cooldown = 3600, ph = { 17170491, 17170492, 17170493, 17170494, 17170495, 17170496, 17170498 } }, -- Kirtimukha <- Rafflesia
    [17178803] = { chance = 10, cooldown = 3600, ph = { 17178798 } }, -- Balam-Quitz <- Lynx
    [17338386] = { chance = 10, cooldown = 3600, ph = { 17338384 } }, -- Graoully <- Dire_Gargouille
    [17117250] = { chance =  5, cooldown = { 3600, 18000 }, ph = { 17117241, 17117246 } }, -- Pallas <- Gigas_Helmsman
    [17146012] = { chance = 10, cooldown = 3600, ph = { 17146007 } }, -- Nommo <- Lou_Carcolh
    [17145867] = { chance =  5, cooldown = 3600, ph = { 17145862, 17145863, 17145864, 17145865, 17145866 } }, -- Sugaar <- Virulent_Peiste
    [17150280] = { chance = 10, cooldown = 5400, ph = { 17150279 } }, -- Delicieuse_Delphine <- Ochu
    [17170475] = { chance = 10, cooldown = 5400, ph = { 17170472 } }, -- Ratatoskr <- Vorpal_Bunny
    [17121603] = { chance = 10, cooldown = 5400, ph = { 17121602 } }, -- Habergoass <- Ba
    [17121399] = { chance = 10, cooldown = 10800, ph = { 17121398, 17121402 } }, -- Burlibix_Brawnback <- Goblin_Blastmaster
    [17334482] = { chance = 10, cooldown = 3600, ph = { 17334475, 17334476, 17334477 } }, -- Grand_Goule <- Gargouille
    [17170569] = { chance =  5, cooldown = 3600, ph = { 17170577 } }, -- Demoiselle_Desolee <- Dragonfly
    [17141885] = { chance = 10, cooldown = 5400, ph = { 17141882, 17141818 } }, -- Vasiliceratops <- Wivre
    [17113175] = { chance = 10, cooldown = 7200, ph = { 17113174 } }, -- Voirloup <- DecrepitGnole
    [17174709] = { chance = 10, cooldown = 3600, ph = { 17174708 } }, -- Centipedal_Centruroides <- Mountain_Scolopendrid
    [17137705] = { chance = 10, cooldown = 3600, ph = { 17137701 } }, -- Ankabut <- Huge_Spider
    [17150047] = { chance = 10, cooldown = 3600, ph = { 17150046 } }, -- Dyinyinga <- Scabrous_Slug
    [17150081] = { chance = 10, cooldown = 5400, ph = { 17150075 } }, -- Erle <- Death_Jacket
    [17117349] = { chance = 10, cooldown = 3600, ph = { 17117347, 17117348 } }, -- Big_Bang <- Ignis_Djinn
    [17334356] = { chance = 10, cooldown = 3600, ph = { 17334352, 17334353 } }, -- Becut <- Gigas_Pelter
    [17154069] = { chance = 15, cooldown = 7200, ph = { 17154068 } }, -- Ea_Tho_Cruelheart <- Adaman_Quadav
    [17154148] = { chance = 15, cooldown = 7200, ph = { 17154147 } }, -- Ba_Tho_Mercifulheart <- Adaman_Quadav
    [17182813] = { chance = 15, cooldown = 7200, ph = { 17182812 } }, -- Zhuu_Buxu_the_Silent <- Yagudo_Sentinel
    [17182843] = { chance = 15, cooldown = 7200, ph = { 17182838 } }, -- Aa_Xalmo_the_Savage <- Yagudo_Sentinel
    [17125433] = { chance = 15, cooldown = 3600, ph = { 17125431 } }, -- HawkeyedDnatba <- OrcishBowshoot
    [17125452] = { chance = 15, cooldown = 3600, ph = { 17125450 } }, -- AshmakerGotblu <- OrcishAugur
};

local WOTG_PH_TO_NM = {};

for nmId, nmData in pairs(WOTG_LOTTERY) do
    for _, phId in ipairs(nmData.ph) do
        WOTG_PH_TO_NM[phId] = nmId;
    end
end

-- call from the placeholder mob's onMobDespawn
function wotgPlaceholderDespawn(mob)
    local phId = mob:getID();
    local nmId = WOTG_PH_TO_NM[phId];
    if (nmId == nil) then
        return;
    end

    local nm = GetMobByID(nmId);
    -- getRespawnTime is 0 while respawn is disallowed, so non-zero means already queued
    if (nm == nil or nm:isSpawned() or nm:getRespawnTime() ~= 0) then
        return;
    end

    if (os.time() < GetServerVariable("[POP]" .. nmId) or math.random(1, 100) > WOTG_LOTTERY[nmId].chance) then
        return;
    end

    DisallowRespawn(phId, true);
    nm:setRespawnTime(GetMobRespawnTime(phId));
end;

-- call from the NM's onMobDespawn
function wotgLotteryNmDespawn(mob)
    local nmId = mob:getID();
    local nmData = WOTG_LOTTERY[nmId];
    if (nmData == nil) then
        return;
    end

    local cooldown = nmData.cooldown;
    if (type(cooldown) == "table") then
        cooldown = math.random(cooldown[1], cooldown[2]);
    end
    SetServerVariable("[POP]" .. nmId, os.time() + cooldown);
    DisallowRespawn(nmId, true);

    for _, phId in ipairs(nmData.ph) do
        local ph = GetMobByID(phId);
        if (ph ~= nil and ph:getRespawnTime() == 0) then
            ph:setRespawnTime(GetMobRespawnTime(phId));
        end
    end
end;
