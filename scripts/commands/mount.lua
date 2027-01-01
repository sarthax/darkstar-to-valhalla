---------------------------------------------------------------------------------------------------
-- func: mount <mount id> {player}
-- desc: Mounts the player (or target). Id 0 is the chocobo, otherwise (key item - 3072) + 1.
---------------------------------------------------------------------------------------------------

require("scripts/globals/status");

cmdprops =
{
    permission = 1,
    parameters = "is"
};

function error(player, msg)
    player:PrintToPlayer(msg);
    player:PrintToPlayer("!mount <0, 2-26> {player}");
end;

function onTrigger(player, mountId, target)
    if (mountId == nil or mountId == 1 or mountId < 0 or mountId > MOUNTS.MOUNT_DHALMEL) then
        error(player, "Invalid mount id.");
        return;
    end

    local targ = player;
    if (target ~= nil) then
        targ = GetPlayerByName(target);
        if (targ == nil) then
            error(player, string.format("Player named '%s' not found!", target));
            return;
        end
    end

    targ:delStatusEffectSilent(EFFECT_MOUNTED);
    targ:addStatusEffectEx(EFFECT_MOUNTED, EFFECT_MOUNTED, mountId, 0, 1800, true);
end;
