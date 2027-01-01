---------------------------------------------------------------------------------------------------
-- func: addallmounts {player}
-- desc: Grants every mount key item this client has.
---------------------------------------------------------------------------------------------------

require("scripts/globals/keyitems");

cmdprops =
{
    permission = 1,
    parameters = "s"
};

function onTrigger(player, target)
    local targ = player;
    if (target ~= nil) then
        targ = GetPlayerByName(target);
        if (targ == nil) then
            player:PrintToPlayer(string.format("Player named '%s' not found!", target));
            return;
        end
    end

    for keyItem = CHOCOBO_COMPANION, DHALMEL_COMPANION do
        targ:addKeyItem(keyItem);
    end
    player:PrintToPlayer(string.format("%s now has every mount.", targ:getName()));
end;
