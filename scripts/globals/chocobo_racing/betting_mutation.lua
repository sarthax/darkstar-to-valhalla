-- A durable intent must be recorded before any nontransactional mutation.
-- A failed acknowledgement is not proof that a statement or effect failed.
-- The caller must never automatically replay an intent state.
local M = {}

function M.run(enter, effect, verify, finish)
    local ok, value = pcall(enter)
    if not ok or value ~= true then return false, 'intent' end
    ok, value = pcall(effect)
    if not ok then return false, 'effect' end
    local checked, confirmed = pcall(verify, value)
    if not checked or confirmed ~= true then return false, 'verify' end
    ok, value = pcall(finish)
    if not ok or value ~= true then return false, 'finalize' end
    return true
end

return M
