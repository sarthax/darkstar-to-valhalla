---------------------------------------------------------------------------------------------------
-- func: chocorace [entrants <race number> | results | recover]
-- desc: Upcoming chocobo races, a race's entrants, or recent results (issue #87).
---------------------------------------------------------------------------------------------------

cmdprops =
{
    permission = 0,
    parameters = "si"
};

function onTrigger(player, what, raceNo)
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
