-- Grandstand admission (50 gil, or one Grandstand Pass). Ported from LandSandBoat stands.lua.
local stands = {}

local PAID = '[ChocoboCircuit]StandsPaid'
local FEE = 50

function stands.onTrigger(player, index)
    player:setLocalVar(PAID, 0)
    player:startEvent(261 + index, player:hasKeyItem(CHOCOBO_CIRCUIT_GRANDSTAND_PASS) and 1 or 0, index, 0)
end

function stands.onEventUpdate(player, option)
    if option == 16 then
        if player:hasKeyItem(CHOCOBO_CIRCUIT_GRANDSTAND_PASS) then
            player:delKeyItem(CHOCOBO_CIRCUIT_GRANDSTAND_PASS)
            player:setLocalVar(PAID, 1)
        end
        player:updateEvent(0)
    elseif option == 17 then
        if player:getGil() >= FEE then
            player:delGil(FEE) -- its return value is not a success flag here
            player:setLocalVar(PAID, 1)
            player:updateEvent(0)
        else
            player:updateEvent(1)
        end
    end
end

function stands.onEventFinish(player)
    player:setLocalVar(PAID, 0)
end

return stands
