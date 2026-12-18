---------------------------------------------------------------------------------------------------
-- func: chocorace [entrants <race number> | results | recover | unresolved | resolve <serial> <state> <note>]
-- desc: Upcoming chocobo races, a race's entrants, or recent results (issue #87).
---------------------------------------------------------------------------------------------------

cmdprops =
{
    permission = 0,
    parameters = "sissssssss"
};

function onTrigger(player, what, raceNo, ...)
    local circuit = chocoboRacingCircuit;
    if (not circuit) then
        player:PrintToPlayer("Chocobo racing is not available.");
        return;
    end

    local lines;
    if (what == "recover") then
        if (not circuit.betting) then
            player:PrintToPlayer("Chocobo betting is not available.");
            return;
        end
        local ok, paid, refunded, unresolved = pcall(circuit.betting.recover, player);
        if (not ok) then
            player:PrintToPlayer("Could not check your chocobets right now. Try again shortly.");
        else
            player:PrintToPlayer(("Finished payouts: %d gil. Refunds: %d gil. Uncertain operations: %d."):format(paid, refunded, unresolved));
        end
        return;
    elseif (what == "unresolved" or what == "resolve") then
        if (not circuit.betting or player:getGMLevel() < 4) then
            player:PrintToPlayer("This command is for administrators.");
            return;
        end
        if (what == "unresolved") then
            local list = circuit.betting.unresolved(20);
            player:PrintToPlayer(("%d uncertain wager(s) listed."):format(#list));
            for _, line in ipairs(list) do player:PrintToPlayer(line); end
        else
            -- resolve <serial> <new state> <note...>; the new state arrives as the word after the serial
            local words = { ... };
            local state = table.remove(words, 1);
            local ok, message = circuit.betting.resolve({ id = player:getID(), name = player:getName() }, raceNo, state, table.concat(words, " "));
            player:PrintToPlayer(message);
        end
        return;
    elseif (what == "results") then
        lines = circuit.results(5);
    elseif (what == "entrants" and raceNo) then
        lines = circuit.entrants(raceNo);
    else
        lines = circuit.upcoming();
    end

    if (#lines == 0) then
        player:PrintToPlayer("No chocobo race information yet.");
    end
    for _, line in ipairs(lines) do
        player:PrintToPlayer(line);
    end
end;
