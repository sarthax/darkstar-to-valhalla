-----------------------------------
-- Confrontation
-- Ported from LandSandBoat ee1f794 (scripts/globals/confrontation.lua)
-- Backed by DSP's existing C++ EFFECT_CONFRONTATION / EFFECTFLAG_CONFRONTATION enforcement
-- (charentity.cpp:837, mobentity.cpp:537, mob_controller.cpp:74, pet_controller.cpp:119,
--  targetfind.cpp:336, petutils.cpp:779/837).
-----------------------------------
require("scripts/globals/status");
-----------------------------------
xi = xi or {};
xi.confrontation = xi.confrontation or {};

xi.confrontation.lookup = xi.confrontation.lookup or {};

-- One confrontation per zone: key is the upper half of the starting NPC's ID.
xi.confrontation.getKey = function(npcId)
    return bit.rshift(npcId, 16);
end;

local memberKeyVar = "[Confrontation]Key";

xi.confrontation.despawnMobs = function(mobs)
    for _, mob in ipairs(mobs) do
        if (mob ~= nil and mob:isSpawned()) then
            DespawnMob(mob:getID());
        end
    end
end;

local function msgIfExists(player, msgID, offset)
    if (player == nil or msgID == nil) then
        return;
    end
    player:messageSpecial(msgID + (offset or 0));
end

local function confrontationDistCheck(player, npc, distanceLimit, distanceWarnLimit, endMsg)
    if (player == nil or npc == nil or distanceLimit == nil or distanceLimit <= 0) then
        return false;
    end

    local prevOutOfRange = player:getLocalVar("Confrontation_Dist");
    if (player:checkDistance(npc) < distanceLimit) then
        player:setLocalVar("Confrontation_Dist", 0);
        if (prevOutOfRange > 0) then
            msgIfExists(player, endMsg, 1);
        end
    else
        player:setLocalVar("Confrontation_Dist", prevOutOfRange + 1);
        if (prevOutOfRange >= (distanceWarnLimit or 5)) then
            msgIfExists(player, endMsg, 0);
            return true;
        else
            msgIfExists(player, endMsg, -1);
        end
    end

    return false;
end

local function checkPlayers(lookup, lookupKey, players, currentTime)
    local didLose = false;
    local validPlayerCount = 0;

    for _, member in ipairs(players) do
        if (member:isAlive() and member:getZoneID() == lookup.npc:getZoneID()) then
            if (lookup.retagRaised and member:getLocalVar(memberKeyVar) == lookupKey and not member:hasStatusEffect(EFFECT_CONFRONTATION)) then
                member:addStatusEffect(EFFECT_CONFRONTATION, lookupKey, 0, lookup.duration or 1800);
            end

            local eff = member:getStatusEffect(EFFECT_CONFRONTATION);
            if (eff ~= nil and eff:getPower() == lookupKey) then
                validPlayerCount = validPlayerCount + 1;
                if (confrontationDistCheck(member, lookup.npc, lookup.distanceLimit, lookup.distanceWarnLimit, lookup.distanceMsg)) then
                    didLose = true;
                end
            end
        end
    end

    if (validPlayerCount > 0) then
        lookup.wipeAt = nil;
        return didLose;
    end

    if (not lookup.wipeGrace) then
        return true;
    end

    if (not lookup.wipeAt) then
        lookup.wipeAt = currentTime + lookup.wipeGrace;
        return false;
    end

    return currentTime >= lookup.wipeAt;
end

xi.confrontation.check = function(lookupKey, setupTimer)
    local lookup = xi.confrontation.lookup[lookupKey];
    if (lookup == nil) then
        return;
    end

    local didWin = false;
    local didLose = false;

    local players = {};
    for _, id in ipairs(lookup.registeredPlayerIds) do
        local player = GetPlayerByID(id);
        if (player ~= nil) then
            table.insert(players, player);
        end
    end

    local mobs = {};
    for _, id in ipairs(lookup.mobIds) do
        local mob = GetMobByID(id);
        if (mob ~= nil) then
            table.insert(mobs, mob);
        end
    end

    local currentTime = os.time();
    if (checkPlayers(lookup, lookupKey, players, currentTime)) then
        didLose = true;
    end

    if (lookup.warnAt and currentTime >= lookup.warnAt) then
        lookup.warnAt = nil;
        if (type(lookup.onWarn) == "function") then
            for _, member in ipairs(players) do
                if (member:getZoneID() == lookup.npc:getZoneID()) then
                    lookup.onWarn(member);
                end
            end
        end
    end

    if (lookup.timeLimit and currentTime > lookup.timeLimit) then
        didLose = true;
    end

    local validMobCount = 0;
    for _, mob in ipairs(mobs) do
        local eff = mob:getStatusEffect(EFFECT_CONFRONTATION);
        if (mob:isAlive() and mob:getZoneID() == lookup.npc:getZoneID() and eff ~= nil and eff:getPower() == lookupKey) then
            validMobCount = validMobCount + 1;
        end
    end

    if (validMobCount == 0) then
        didWin = true;
    end

    if (didWin or didLose) then
        for _, member in ipairs(players) do
            member:delStatusEffect(EFFECT_CONFRONTATION);
            member:setLocalVar(memberKeyVar, 0);
            member:setLocalVar("Confrontation_Dist", 0);

            if (didWin and type(lookup.onWin) == "function") then
                lookup.onWin(member);
            elseif (didLose and type(lookup.onLose) == "function") then
                lookup.onLose(member);
            end
        end

        if (didLose) then
            xi.confrontation.despawnMobs(mobs);
        end

        if (type(lookup.cleanUp) == "function") then
            lookup.cleanUp();
        end

        xi.confrontation.lookup[lookupKey] = nil;
    elseif (setupTimer and lookup.npc ~= nil) then
        lookup.npc:timer(2400, function(npcArg)
            xi.confrontation.check(xi.confrontation.getKey(npcArg:getID()), true);
        end);
    end
end;

xi.confrontation.start = function(player, npc, mobIds, params)
    local lookupKey = xi.confrontation.getKey(npc:getID());
    params = params or {};

    local mobs = {};
    if (type(mobIds) == "number") then
        table.insert(mobs, mobIds);
    elseif (type(mobIds) == "table") then
        for _, v in pairs(mobIds) do
            if (type(v) == "number") then
                table.insert(mobs, v);
            end
        end
    end
    mobIds = mobs;

    local alliance = {};
    if (type(params.playerList) == "table") then
        alliance = params.playerList;
    else
        alliance = player:getAlliance();
    end

    local duration = params.timeLimit or 1800;
    local registeredPlayerIds = {};
    for _, member in ipairs(alliance) do
        if (member ~= nil and member:getZoneID() == npc:getZoneID()) then
            member:addStatusEffect(EFFECT_CONFRONTATION, lookupKey, 0, duration);
            member:setLocalVar(memberKeyVar, lookupKey);
            member:setLocalVar("Confrontation_Dist", 0);
            table.insert(registeredPlayerIds, member:getID());
        end
    end

    local lookup = {
        npc                 = npc,
        registeredPlayerIds = registeredPlayerIds,
        mobIds              = mobIds,
        onWin               = params.onWin,
        onLose              = params.onLose,
        cleanUp             = params.cleanUp,
        distanceLimit       = params.distanceLimit,
        distanceWarnLimit   = params.distanceWarnLimit,
        distanceMsg         = params.distanceMsg,
        wipeGrace           = params.wipeGrace,
        retagRaised         = params.retagRaised,
        onWarn              = params.onWarn,
        duration            = duration,
    };

    if (params.timeLimit) then
        lookup.timeLimit = os.time() + params.timeLimit;
    end
    if (params.warnAt) then
        lookup.warnAt = os.time() + params.warnAt;
    end

    xi.confrontation.lookup[lookupKey] = lookup;

    for _, mobId in ipairs(mobIds) do
        if (not params.skipSpawn) then
            SpawnMob(mobId);
        end
        local mob = GetMobByID(mobId);
        if (mob ~= nil) then
            mob:addStatusEffect(EFFECT_CONFRONTATION, lookupKey, 0, duration);
            mob:addListener("DEATH", "CONFRONTATION_DEATH", function(mobArg)
                mobArg:removeListener("CONFRONTATION_DEATH");
                xi.confrontation.check(lookupKey, false);
            end);
            if (not params.skipSpawn) then
                if (params.allRegPlayerEnmity) then
                    for _, member in ipairs(alliance) do
                        if (member ~= nil and member:getZoneID() == npc:getZoneID()) then
                            mob:updateEnmity(member);
                        end
                    end
                else
                    mob:updateClaim(player);
                end
            end
        end
    end

    xi.confrontation.check(lookupKey, true);
end;
