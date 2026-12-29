-----------------------------------
-- Area: The_Garden_of_RuHmet
-- NPC:  ??? (Jailer of Fortitude Spawn)
-- Allows players to spawn the Jailer of Fortitude by trading 12 Ghrah M Chips to a ???.
-- Random positions:
-- !pos -420 0 755
-- !pos -43 0 460
-- !pos -260 0 44.821
-- !pos -580 0 43
-- !pos -796 0 460
-----------------------------------
package.loaded["scripts/zones/The_Garden_of_RuHmet/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/The_Garden_of_RuHmet/TextIDs");
require("scripts/zones/The_Garden_of_RuHmet/MobIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
    -- Trade 12 Ghrah M Chips
    if (GetMobAction(Jailer_of_Fortitude) == 0 and trade:hasItemQty(1872,12) and trade:getItemCount() == 12) then
        local qm1 = GetNPCByID(Jailer_of_Fortitude_QM);
        if (qm1 == nil) then
            return;
        end
        -- Complete the trade
        player:tradeComplete();
        -- Hide the NPC, will become unhidden after Jailer of Fortitude despawns
        qm1:setStatus(STATUS_DISAPPEAR);
        -- Change MobSpawn to ???'s pos.
        do
            local fort = GetMobByID(Jailer_of_Fortitude);
            if (fort == nil) then
                return
            end
            fort:setSpawn(qm1:getXPos(),qm1:getYPos(),qm1:getZPos());
            local whm = GetMobByID(Kf_Ghrah_WHM);
            if (whm == nil) then
                return
            end
            whm:setSpawn(qm1:getXPos(),qm1:getYPos(),qm1:getZPos());
            local blm = GetMobByID(Kf_Ghrah_BLM);
            if (blm == nil) then
                return
            end
            blm:setSpawn(qm1:getXPos(),qm1:getYPos(),qm1:getZPos());
        end
        -- Spawn Jailer of Fortitude
        SpawnMob(Jailer_of_Fortitude):updateClaim(player);
        SpawnMob(Kf_Ghrah_WHM):updateClaim(player);
        SpawnMob(Kf_Ghrah_BLM):updateClaim(player);
    end
end;
-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)

end;

-----------------------------------
-- onEventUpdate
-----------------------------------

function onEventUpdate(player,csid,option)
    -- printf("onUpdate CSID: %u",csid);
    -- printf("onUpdate RESULT: %u",option);
end;

-----------------------------------
-- onEventFinish Action
-----------------------------------

function onEventFinish(player,csid,option)
    -- printf("onFinish CSID: %u",csid);
    -- printf("onFinish RESULT: %u",option);
end;
