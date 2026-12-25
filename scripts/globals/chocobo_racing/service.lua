-- Process-local service wrapper. Persistence operations are supplied by the map
-- server; notifications are deliberately best-effort and never drive state.
local dir = debug.getinfo(1, 'S').source:sub(2):match('^(.*[/\\])') or './'
local scheduleModule = dofile(dir .. 'recurring/schedule.lua')
local lifecycle = dofile(dir .. 'recurring/lifecycle.lua')

local service = {}
local repositoryMethods = {
    'load', 'publish', 'claim', 'commit', 'finish', 'due',
    'watermark', 'observe', 'checkpoint',
}

local function integer(value, minimum, maximum, name)
    assert(type(value) == 'number' and value % 1 == 0
        and value >= minimum and value <= maximum, name .. ' out of range')
    return value
end

function service.validate(config)
    assert(type(config) == 'table', 'chocobo racing configuration required')
    assert(config.enabled == true or config.enabled == false, 'enabled must be boolean')
    local scheduleConfig = {}
    for key, value in pairs(config) do
        if key ~= 'enabled' and key ~= 'spectator' and key ~= 'fieldSeed' and key ~= 'simulatorSeed' then
            scheduleConfig[key] = value
        end
    end
    scheduleConfig.period = integer(config.period, 6, 2147483647, 'period')
    scheduleConfig.epochOffset = integer(config.epochOffset, -2147483648, 2147483647, 'epochOffset')
    local schedule = scheduleModule.new(scheduleConfig)
    local fieldSeed = integer(config.fieldSeed, 1, 2147483646, 'fieldSeed')
    local simulatorSeed = integer(config.simulatorSeed, 1, 2147483646, 'simulatorSeed')
    assert(fieldSeed ~= simulatorSeed, 'field and simulator seed roots must differ')
    return schedule, fieldSeed, simulatorSeed
end

function service.hasRepositoryCapabilities(repository)
    if type(repository) ~= 'table' then return false end
    for _, name in ipairs(repositoryMethods) do
        if type(repository[name]) ~= 'function' then return false end
    end
    return true
end

function service.new(config, repository, clock, simulate)
    local schedule, fieldSeed, simulatorSeed = service.validate(config)
    if not config.enabled then
        return {
            enabled = false,
            tick = function() return {} end,
            getRace = function() return nil end,
            getResult = function() return nil end,
            getPlayback = function() return nil end,
            close = function() end,
        }
    end
    assert(type(clock) == 'function', 'clock function required')
    assert(service.hasRepositoryCapabilities(repository),
        'durable racing repository capabilities are incomplete')
    local engine = lifecycle.new({
        schedule = schedule,
        repository = repository,
        clock = clock,
        fieldSeed = fieldSeed,
        simulatorSeed = simulatorSeed,
        simulate = simulate,
    })
    local closed = false
    return {
        enabled = true,
        tick = function()
            if closed then return {} end
            return engine.tick()
        end,
        getRace = function(raceNo)
            if closed then return nil end
            return engine.getRace(integer(raceNo, 0, 2147483647, 'race number'))
        end,
        getResult = function(raceNo)
            if closed then return nil end
            return engine.getResult(integer(raceNo, 0, 2147483647, 'race number'))
        end,
        getPlayback = function(raceNo)
            if closed then return nil end
            return engine.getPlayback(integer(raceNo, 0, 2147483647, 'race number'))
        end,
        close = function()
            closed = true
        end,
    }
end

return service
