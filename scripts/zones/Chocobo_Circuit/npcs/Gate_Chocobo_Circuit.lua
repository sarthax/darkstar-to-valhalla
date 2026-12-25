-----------------------------------
-- Area: Chocobo Circuit
--  NPC: Gate: Chocobo Circuit
-- Ported from LandSandBoat; not yet checked against retail.
-----------------------------------
require("scripts/globals/zone")

local FIRST_GATE = 17064133 -- San d'Oria; the client lists the five gates in order

local destinations =
{
    [244] = { [1] = {-25.518, 1.999, -83.857, 0, 230} },    -- Southern San d'Oria
    [245] = { [1] = {63.579, 0.000, -84.056, 160, 234} },   -- Bastok Mines
    [246] = { [1] = {115.045, -5.000, -135.125, 192, 241} },-- Windurst Woods
    [247] =
    {
        [1] = {0.000, 0.000, -95.901, 192, 243},            -- Ru'Lude Gardens
        [2] = {-92.091, 0.000, 165.495, 40, 244},           -- Upper Jeuno
        [3] = {-109.163, 0.000, -176.367, 215, 245},        -- Lower Jeuno
        [4] = {22.968, 0.000, 8.138, 64, 246},              -- Port Jeuno
    },
    [248] = { [1] = {-79.968, 0.000, 102.975, 64, 50} },    -- Aht Urhgan Whitegate
}

function onTrade(player, npc, trade)
end

function onTrigger(player, npc)
    player:startEvent(244 + npc:getID() - FIRST_GATE)
end

function onEventUpdate(player, csid, option)
end

function onEventFinish(player, csid, option)
    local destination = destinations[csid] and destinations[csid][option]
    if destination then
        player:setPos(unpack(destination))
    end
end
