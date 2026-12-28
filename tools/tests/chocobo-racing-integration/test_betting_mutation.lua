-- Run from repository root: lua tools/tests/chocobo-racing-integration/test_betting_mutation.lua
-- Standalone use: lua test_betting_mutation.lua path/to/betting_mutation.lua
local mutation = dofile(arg[1] or 'scripts/globals/chocobo_racing/betting_mutation.lua')
local checks = 0
local function check(value, label)
    assert(value, label)
    checks = checks + 1
end

local function exercise(operation, edge)
    local state, calls, amount = 'ready', 0, 0
    local function cas(from, to, fault)
        if state ~= from then return false end
        if edge == fault .. '_before' then error('statement failed') end
        state = to
        if edge == fault .. '_after' then error('acknowledgement lost') end
        return true
    end
    local function run()
        return mutation.run(function() return cas('ready', 'attempting', 'enter') end,
            function()
                calls = calls + 1
                if edge == 'effect_before' then error('before mutation') end
                amount = amount + operation
                if edge == 'effect_after' then error('after mutation') end
                return edge ~= 'effect_refused'
            end,
            function(value)
                if edge == 'verify_error' then error('readback unavailable') end
                return value == true and amount == operation and edge ~= 'verify_mismatch'
            end,
            function() return cas('attempting', 'complete', 'finish') end)
    end
    local ok, phase = run()
    local label = tostring(operation) .. ':' .. edge
    if edge == 'none' then
        check(ok and state == 'complete' and amount == operation, label)
    elseif edge == 'enter_before' then
        check(not ok and phase == 'intent' and state == 'ready' and calls == 0, label)
    elseif edge == 'enter_after' then
        check(not ok and phase == 'intent' and state == 'attempting' and calls == 0, label)
    elseif edge == 'finish_after' then
        check(not ok and phase == 'finalize' and state == 'complete' and amount == operation, label)
    else
        check(not ok and state == 'attempting' and calls == 1, label)
    end
    if state ~= 'ready' then
        local before, count = amount, calls
        check(not run() and amount == before and calls == count, label .. ': no replay')
    end
end

for _, operation in ipairs({-100, 1, 2100, 100, -1}) do
    for _, edge in ipairs({'none', 'enter_before', 'enter_after', 'effect_before', 'effect_after',
        'effect_refused', 'verify_error', 'verify_mismatch', 'finish_before', 'finish_after'}) do
        exercise(operation, edge)
    end
end
print(('%d/%d focused mutation assertions passed'):format(checks, checks))
