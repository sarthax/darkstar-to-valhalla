-----------------------------------
-- Area: Nashmau
--  NPC: Rararoon
-- Type: Standard Merchant NPC (High-Tier Automaton Attachments)
-- !pos -13.985 -6.000 72.034 53
-- TODO(client-id): Rararoon has no live npc_list row in DSP (sql/npc_list.sql has only the
-- commented 'NC' placeholder 16994374 'NOT_CAPTURED', position 0,0,0). This script is kept
-- but never runs until the NPC's real ID and position are confirmed from the client/server.
-----------------------------------
package.loaded["scripts/zones/Nashmau/TextIDs"] = nil;
-----------------------------------

require("scripts/zones/Nashmau/TextIDs");
require("scripts/globals/shop");
require("scripts/globals/status");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    -- DSP has no getJobLevel(); only the current main/sub job levels are readable.
    -- PUP level counts only while PUP is the player's main or sub job.
    local pupLvl = 0;
    if (player:getMainJob() == JOBS.PUP) then
        pupLvl = player:getMainLvl();
    elseif (player:getSubJob() == JOBS.PUP) then
        pupLvl = player:getSubLvl();
    end
    if (pupLvl < 30) then
        player:showText(npc,YOYOROON_SHOP_DIALOG);
        return;
    end

    local stock = {};
    if (pupLvl >= 80) then
        table.insert(stock, 0x092B); table.insert(stock, 222300); -- reactive_shield
        table.insert(stock, 0x092C); table.insert(stock, 222300); -- tranquilizer
        table.insert(stock, 0x092D); table.insert(stock, 222300); -- turbo_charger
        table.insert(stock, 0x092E); table.insert(stock, 222300); -- schurzen
        table.insert(stock, 0x092F); table.insert(stock, 222300); -- dynamo
        table.insert(stock, 0x096D); table.insert(stock, 185250); -- coiler
        table.insert(stock, 0x0930); table.insert(stock, 222300); -- condenser
        table.insert(stock, 0x096E); table.insert(stock, 185250); -- steam_jacket
        table.insert(stock, 0x236F); table.insert(stock, 88920); -- resister_ii
        table.insert(stock, 0x0931); table.insert(stock, 222300); -- optic_fiber
        table.insert(stock, 0x2354); table.insert(stock, 88920); -- auto-repair_kit_iii
        table.insert(stock, 0x2371); table.insert(stock, 88920); -- arcanic_cell_ii
        table.insert(stock, 0x0932); table.insert(stock, 222300); -- economizer
        table.insert(stock, 0x2355); table.insert(stock, 88920); -- mana_tank_iii
    end
    if (pupLvl >= 90) then
        table.insert(stock, 0x234E); table.insert(stock, 100776); -- shock_absorber_ii
        table.insert(stock, 0x236D); table.insert(stock, 100776); -- dynamo_ii
        table.insert(stock, 0x2411); table.insert(stock, 185250); -- mana_channeler_ii
        table.insert(stock, 0x2412); table.insert(stock, 321100); -- optic_fiber_ii
    end

    if (#stock == 0) then
        player:showText(npc,YOYOROON_SHOP_DIALOG);
        return;
    end

    player:showText(npc,YOYOROON_SHOP_DIALOG);
    showShop(player, STATIC, stock);
end;

-----------------------------------
-- onEventUpdate
-----------------------------------

function onEventUpdate(player,csid,option)
end;

-----------------------------------
-- onEventFinish
-----------------------------------

function onEventFinish(player,csid,option)
end;
