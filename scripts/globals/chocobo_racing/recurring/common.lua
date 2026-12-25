local dir = debug.getinfo(1, 'S').source:sub(2):match('^(.*[/\\])') or './'
local env = {}
setfenv(assert(loadfile(dir .. '../upstream/chocobo_racing.lua')), env)()

local common = { racing = env.xi.chocoboRacing, seedMax = 2147483646 }

function common.integer(value, low, high, label)
    assert(type(value) == 'number' and value >= low and value <= high and value % 1 == 0,
        ('%s must be an integer in [%d, %d]'):format(label, low, high))
    return value
end

-- Repository snapshots contain only plain, acyclic Lua data.
function common.copy(value)
    if type(value) ~= 'table' then
        return value
    end

    local snapshot = {}
    for key, entry in pairs(value) do
        snapshot[key] = common.copy(entry)
    end
    return snapshot
end

return common
