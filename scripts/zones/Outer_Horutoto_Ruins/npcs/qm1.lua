-----------------------------------
-- Area: Outer Horutoto Ruins (194)
--  NPC: ??? (qm1, ID 17572302)
-- Mission: AMK 6 - An Errand! The Professor's Price
-- Source: LSB ee1f794 scripts/missions/amk/06_An_Errand_The_Professors_Price.lua
-----------------------------------
require("scripts/globals/confrontation");
require("scripts/globals/keyitems");
require("scripts/globals/missions");
require("scripts/globals/status");
require("scripts/zones/Outer_Horutoto_Ruins/TextIDs");
-----------------------------------

local CUSTOM_CARDIAN_OFFSET = 17572204;

local orbKeyItems =
{
    -- { keyItemId, modId, vulnerableVal, immuneVal }
    { ORB_OF_SWORDS, MOD_SLASHRES,  1000, 0 },
    { ORB_OF_CUPS,   MOD_IMPACTRES, 1000, 0 },
    { ORB_OF_BATONS, MOD_PIERCERES, 1000, 0 },
    { ORB_OF_COINS,  MOD_UDMGMAGIC,    0, -100 },
};

local function beginCardianFight(player, npc)
    if (xi.confrontation.lookup[xi.confrontation.getKey(npc:getID())] ~= nil) then
        return;
    end

    local numToSpawn = 15;
    local modsToAdd = {};
    local removedKIs = 0;

    for _, entry in ipairs(orbKeyItems) do
        local keyItemId = entry[1];
        local modId     = entry[2];
        if (player:hasKeyItem(keyItemId)) then
            table.insert(modsToAdd, { modId, entry[3] });
            player:delKeyItem(keyItemId);
            removedKIs = removedKIs + 1;
        else
            table.insert(modsToAdd, { modId, entry[4] });
        end
    end

    if (removedKIs == 3) then
        numToSpawn = 10;
    elseif (removedKIs == 4) then
        numToSpawn = 5;
    end

    local cardianIds = {};
    for cardianId = CUSTOM_CARDIAN_OFFSET, CUSTOM_CARDIAN_OFFSET + numToSpawn - 1 do
        table.insert(cardianIds, cardianId);
    end

    xi.confrontation.start(player, npc, cardianIds, {
        distanceLimit = 35,
        onWin = function(wPlayer)
            if (not wPlayer:hasKeyItem(RIPE_STARFRUIT)) then
                wPlayer:addKeyItem(RIPE_STARFRUIT);
                wPlayer:messageSpecial(KEYITEM_OBTAINED, RIPE_STARFRUIT);
            end
            if (not wPlayer:hasKeyItem(PEACH_CORAL_KEY)) then
                wPlayer:addKeyItem(PEACH_CORAL_KEY);
                wPlayer:messageSpecial(KEYITEM_OBTAINED, PEACH_CORAL_KEY);
            end
        end,
    });

    for _, mobId in ipairs(cardianIds) do
        local mob = GetMobByID(mobId);
        if (mob ~= nil) then
            for _, m in ipairs(modsToAdd) do
                mob:setMod(m[1], m[2]);
            end
        end
    end
end

function onTrade(player, npc, trade)
end;

function onTrigger(player, npc)
    if (player:getCurrentMission(AMK) >= AN_ERRAND_THE_PROFESSORS_PRICE and not player:hasKeyItem(RIPE_STARFRUIT)) then
        if (player:hasKeyItem(ORB_OF_SWORDS) or player:hasKeyItem(ORB_OF_CUPS) or
            player:hasKeyItem(ORB_OF_BATONS) or player:hasKeyItem(ORB_OF_COINS)) then
            player:startEvent(100);
        else
            player:messageSpecial(NOTHING_OUT_OF_ORDINARY);
        end
    else
        player:messageSpecial(NOTHING_OUT_OF_ORDINARY);
    end
end;

function onEventUpdate(player, csid, option)
end;

function onEventFinish(player, csid, option, npc)
    if (csid == 100 and option == 1) then
        beginCardianFight(player, npc);
    end
end;
