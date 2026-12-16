-- Map-server wiring: the durable repository over the native racing connection, then the service.
local dir = debug.getinfo(1, 'S').source:sub(2):match('^(.*[/\\])') or './'
local codec = dofile(dir .. 'codec.lua')
local repository = dofile(dir .. 'repository.lua')
local service = dofile(dir .. 'service.lua')

local M = {}

function M.new(config)
    local repo = repository.new({ query = chocoboRacingQuery, codec = codec, sign = chocoboRacingSign })
    repo.init()
    local instance = service.new(config, repo, os.time)
    local tick = instance.tick
    instance.tick = function()
        local events = tick()
        for _, event in ipairs(events) do
            print(('Chocobo racing: race %.0f %s%s'):format(event.raceNo, event.kind, event.recovered and ' (recovered)' or ''))
        end
        return events
    end
    return instance
end

return M
