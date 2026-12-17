---------------------------------------------------------------------------------------------------
-- func: chocorace [entrants <race number> | results]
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
    if (what == "results") then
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
