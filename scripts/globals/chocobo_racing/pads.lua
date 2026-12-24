-----------------------------------
-- Chocobo Circuit teleport pads, ported from LandSandBoat pads.lua
-----------------------------------
local GATE_VAR = "[ChocoboCircuit]Gate"

-- each section: the city zone its gate leads to and the pad down to the inner circuit
local sections =
{
    {zone = 230, pad = {-509, -357}},
    {zone = 234, pad = {-485, -533}},
    {zone = 241, pad = {-150, -548}},
    {zone = 246, pad = {-326, -288}},
    {zone = 50,  pad = {-164, -368}},
}

-- pads in the inner circuit, which send the player back up to their section
local inner = { {-318, -440}, {-361, -458}, {-361, -501}, {-280, -501}, {-280, -457} }

local pads = {}

function pads.register(zone)
    -- zero second corner makes a circular region: (id, x, radius, z)
    for i, section in ipairs(sections) do
        zone:registerRegion(i, section.pad[1], 3, section.pad[2], 0, 0, 0)
    end
    for i, pad in ipairs(inner) do
        zone:registerRegion(#sections + i, pad[1], 3, pad[2], 0, 0, 0)
    end
end

function pads.zoneIn(player, prevZone)
    for i, section in ipairs(sections) do
        if section.zone == prevZone then
            player:setVar(GATE_VAR, i)
        end
    end
end

function pads.enter(player, regionId)
    if regionId <= #sections then
        -- standing on an outer pad means the player is in that section
        player:setVar(GATE_VAR, regionId)
        player:startEvent(247 + regionId * 2)
    else
        local gate = player:getVar(GATE_VAR)
        if gate == 0 then
            gate = 4 -- Jeuno when unknown
        end
        player:startEvent(248 + gate * 2)
    end
end

-- the city pad events only send an update once the player confirms
function pads.eventUpdate(player, csid)
    if csid >= 249 and csid <= 257 and csid % 2 == 1 then
        player:setVar(GATE_VAR, (csid - 247) / 2)
    end
end

return pads
