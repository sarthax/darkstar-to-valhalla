-- Bounded, non-executable tagged codec for race payload BLOBs.
local M = {}
local MAX_DEPTH = 32
local MAX_ITEMS = 4096
local MAX_BYTES = 1048576

local function u32(value)
    assert(value >= 0 and value <= 4294967295 and value % 1 == 0, 'codec length out of range')
    return string.char(
        math.floor(value / 16777216) % 256,
        math.floor(value / 65536) % 256,
        math.floor(value / 256) % 256,
        value % 256)
end

local function readU32(data, cursor)
    assert(cursor + 3 <= #data, 'truncated codec length')
    local a, b, c, d = data:byte(cursor, cursor + 3)
    return ((a * 256 + b) * 256 + c) * 256 + d, cursor + 4
end

local function keyLess(a, b)
    if type(a) ~= type(b) then
        return type(a) < type(b)
    end
    return a < b
end

local function encodeValue(value, seen, depth)
    assert(depth <= MAX_DEPTH, 'codec nesting limit exceeded')
    local kind = type(value)
    if kind == 'nil' then
        return 'N'
    elseif kind == 'boolean' then
        return value and 'T' or 'F'
    elseif kind == 'number' then
        assert(value == value and value ~= math.huge and value ~= -math.huge, 'non-finite codec number')
        local text = ('%.17g'):format(value)
        return 'D' .. u32(#text) .. text
    elseif kind == 'string' then
        return 'S' .. u32(#value) .. value
    elseif kind == 'table' then
        assert(not seen[value], 'cyclic codec table')
        seen[value] = true
        local keys = {}
        for key in pairs(value) do
            assert(type(key) == 'string' or (type(key) == 'number' and key % 1 == 0),
                'unsupported codec key')
            keys[#keys + 1] = key
        end
        assert(#keys <= MAX_ITEMS, 'codec item limit exceeded')
        table.sort(keys, keyLess)
        local out = { 'M', u32(#keys) }
        for _, key in ipairs(keys) do
            out[#out + 1] = encodeValue(key, seen, depth + 1)
            out[#out + 1] = encodeValue(value[key], seen, depth + 1)
        end
        seen[value] = nil
        return table.concat(out)
    end
    error('unsupported codec value: ' .. kind)
end

function M.encode(value)
    local encoded = 'CQR1' .. encodeValue(value, {}, 0)
    assert(#encoded <= MAX_BYTES, 'codec payload limit exceeded')
    assert(type(chocoboRacingSign) == 'function', 'native racing signer unavailable')
    local signature = chocoboRacingSign(encoded)
    assert(type(signature) == 'string' and #signature == 32, 'invalid native racing signature')
    return encoded .. signature
end

local function decodeValue(data, cursor, depth)
    assert(depth <= MAX_DEPTH and cursor <= #data, 'invalid codec nesting or cursor')
    local tag = data:sub(cursor, cursor)
    cursor = cursor + 1
    if tag == 'N' then
        return nil, cursor
    elseif tag == 'T' then
        return true, cursor
    elseif tag == 'F' then
        return false, cursor
    elseif tag == 'D' or tag == 'S' then
        local length
        length, cursor = readU32(data, cursor)
        assert(cursor + length - 1 <= #data, 'truncated codec value')
        local text = data:sub(cursor, cursor + length - 1)
        if tag == 'D' then
            local number = tonumber(text)
            assert(number and number == number and number ~= math.huge and number ~= -math.huge,
                'invalid codec number')
            return number, cursor + length
        end
        return text, cursor + length
    elseif tag == 'M' then
        local count
        count, cursor = readU32(data, cursor)
        assert(count <= MAX_ITEMS, 'codec item limit exceeded')
        local result = {}
        for _ = 1, count do
            local key, value
            key, cursor = decodeValue(data, cursor, depth + 1)
            value, cursor = decodeValue(data, cursor, depth + 1)
            assert(type(key) == 'string' or (type(key) == 'number' and key % 1 == 0),
                'invalid codec key')
            assert(result[key] == nil, 'duplicate codec key')
            result[key] = value
        end
        return result, cursor
    end
    error('unknown codec tag')
end

function M.decode(data)
    assert(type(data) == 'string' and #data > 32 and #data <= MAX_BYTES + 32,
        'invalid racing payload length')
    local payload = data:sub(1, -33)
    local signature = data:sub(-32)
    assert(type(chocoboRacingVerify) == 'function' and chocoboRacingVerify(payload, signature),
        'racing payload authentication failed')
    data = payload
    assert(#data <= MAX_BYTES and data:sub(1, 4) == 'CQR1',
        'invalid racing payload header')
    local value, cursor = decodeValue(data, 5, 0)
    assert(cursor == #data + 1, 'trailing racing payload bytes')
    return value
end

return M
