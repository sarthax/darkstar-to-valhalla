-- Map-server wiring: the durable repository over the native racing connection, then the service.
local dir = debug.getinfo(1, 'S').source:sub(2):match('^(.*[/\\])') or './'
local codec = dofile(dir .. 'codec.lua')
local repository = dofile(dir .. 'repository.lua')
local service = dofile(dir .. 'service.lua')
local circuit = dofile(dir .. 'circuit.lua')

local M = {}

function M.new(config)
    local repo = repository.new({ query = chocoboRacingQuery, codec = codec, sign = chocoboRacingSign })
    repo.init()
    local instance = service.new(config, repo, os.time)
    local tick = instance.tick
    local api = circuit.new((service.validate(config)), instance, os.time, { query = chocoboRacingQuery, spectator = config.spectator == true, simulatorSeed = config.simulatorSeed })
    chocoboRacingCircuit = api
    local close = instance.close
    instance.close = function()
        chocoboRacingCircuit = nil
        close()
    end
    instance.tick = function()
        local events = tick()
        for _, event in ipairs(events) do
            print(('Chocobo racing: race %.0f %s%s'):format(event.raceNo, event.kind, event.recovered and ' (recovered)' or ''))
        end
        local ok, problem = pcall(api.announce, events)
        if not ok then print('Chocobo racing announcement failed: ' .. tostring(problem)) end
        return events
    end
    return instance
end

return M
