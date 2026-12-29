-- What the game's own quest and mission logs say of a quest or mission: the client, the summary, the orders.
--
-- Nothing of the text is kept in the addon: it is read from the files of the game, the first time it is needed.
-- How those files are laid out (one "d_msg" table for each log, with the id, the name and the text of each entry)
-- and which file is which come from XI:HQ by NaturalGhast (https://github.com/NaturalGhast/xihq, GPL-3.0-or-later).

local bit = require('bit')

local M = {}

-- The files of the logs, by the areas of the Journal.
local FILES = {
    quest = {
        sandoria = { 55706 },
        bastok = { 55707 },
        windurst = { 55708 },
        jeuno = { 55709 },
        other = { 55710 },
        outlands = { 55711 },
        whitegate = { 55712 },
        crystal_war = { 55722 },
        abyssea = { 55713 },
        adoulin = { 55739, 55740 },
    },
    mission = {
        sandoria = { 55715 },
        bastok = { 55716 },
        windurst = { 55717 },
        zilart = { 55718 },
        toau = { 55721 },
        wotg = { 55723 },
        cop = { 55719 },
        assault = { 55720 },
        campaign = { 55724 },
        acp = { 55735 },
        mkd = { 55736 },
        asa = { 55737 },
        adoulin = { 55738 },
        rov = { 55741 },
        tvr = { 55742 },
        abyssea = { 55713 }, -- in the log of the quests
    },
}

-- Signs of the game (two bytes) that the fonts do not have, in plain letters. Any other is left out.
local SIGNS = {
    [0x87B0] = "'", [0x87B1] = "'", [0x87B2] = "'", [0x87B3] = '"', [0x87B4] = '"', [0x87B5] = '-',
    [0x87B6] = '-', [0x87B7] = '-', [0x8145] = '-', [0x815C] = '-', [0x8163] = '...', [0x8165] = "'",
    [0x8166] = "'", [0x8167] = '"', [0x8168] = '"', [0x8140] = ' ', [0x817B] = '+', [0x8160] = '~',
    [0x818B] = ' degrees', [0x8193] = '%', [0x8194] = '#',
}

local function plain(text)
    if not text:find('[\128-\255]') then return text end

    return (text:gsub('([\129-\159\224-\252])(.)', function(high, low)
        return SIGNS[high:byte() * 256 + low:byte()] or ''
    end):gsub('[\128-\255]', ''))
end

local function normal(name)
    return (plain(tostring(name or '')):lower():gsub("^[_+%s]+", ''):gsub('[^%w]', ''))
end

M.ReadFile = function(id)
    local path = AshitaCore:GetResourceManager():GetFilePath(id)
    local file = type(path) == 'string' and path ~= '' and io.open(path, 'rb') or nil

    if file == nil then return nil end

    local data = file:read('*a')

    file:close()
    return data
end

-- The entries of a file: { { name =, text = }, ... }, or an empty table when it cannot be read.
local function read(id)
    local data = M.ReadFile(id)

    if data == nil or data:sub(1, 5) ~= 'd_msg' or #data < 0x40 then return {} end

    local mask = data:byte(0x0B) == 1 and 0xFF or 0

    local function u32(at, hidden)
        local a, b, c, d = data:byte(at, at + 3)

        if d == nil then return nil end

        if hidden and mask ~= 0 then
            a, b, c, d = bit.bxor(a, mask), bit.bxor(b, mask), bit.bxor(c, mask), bit.bxor(d, mask)
        end
        return a + b * 0x100 + c * 0x10000 + d * 0x1000000
    end

    local head, index, size, count = u32(0x19), u32(0x1D), u32(0x21), u32(0x29)
    local list = {}

    local function text_at(at, stop)
        local out = {}

        for position = at, stop do
            local byte = bit.bxor(data:byte(position), mask)

            if byte == 0 then break end

            out[#out + 1] = string.char(byte)
        end
        return plain(table.concat(out))
    end

    for number = 0, math.min(count, 4096) - 1 do
        local at, length

        if size > 0 then
            at, length = 1 + head + number * size, size
        else
            local offset

            offset, length = u32(1 + head + 8 * number, true), u32(5 + head + 8 * number, true)
            at = offset and 1 + head + index + offset
        end

        if at == nil or length == nil or at + length - 1 > #data then break end

        local stop, texts = at + length - 1, {}

        for field = 1, math.min(u32(at, true) or 0, 32) do
            local offset, kind = u32(at + 8 * field - 4, true), u32(at + 8 * field, true)

            if offset == nil or at + offset > stop then break end
            if kind == 0 then texts[#texts + 1] = text_at(at + offset + 28, stop) end
        end

        if texts[1] ~= nil then list[#list + 1] = { name = texts[1], text = texts[2] or '' } end
    end
    return list
end

-- The text in blocks, { { label = 'Summary' }, { text = '...' }, ... }. The game breaks its lines for a window of
-- its own: one that starts with a space goes on the one before. A word with ":" alone in a line is a label.
local function blocks(text)
    local list, current = {}, nil

    local function close()
        if current == nil then return end

        local label = #current <= 24 and current:match('^(%a[%w ]*):$') or nil

        list[#list + 1] = label and { label = label } or { text = current }
        current = nil
    end

    for line in (text .. '\n'):gmatch('([^\n]*)\n') do
        line = line:gsub('%s+$', '')

        local rest = line:match('^%s+(.*)$')

        if line == '' then
            close()
        elseif rest ~= nil and current ~= nil and not current:match('^%a[%w ]*:$') then
            current = current .. (current:match('%a%-$') and '' or ' ') .. rest
        else
            close()
            current = rest or line
        end
    end
    close()
    return list
end

local indexes = {} -- [file] = { [normal name] = entry }

local function index_of(id)
    if indexes[id] == nil then
        local index = {}

        for _, entry in ipairs(read(id)) do
            local key = normal(entry.name)

            -- A name can come twice: the one with a text is the one to show.
            if key ~= '' and (index[key] == nil or index[key].text == '') then index[key] = entry end
        end
        indexes[id] = index
    end
    return indexes[id]
end

local found = {}

-- kind: 'Quest' or 'Mission'. item: as the Journal has it (name, area). The blocks, or nil when the game has no text.
function M.Get(kind, item)
    local group = FILES[tostring(kind):lower()]

    if group == nil or item == nil or item.name == nil then return nil end

    local area = tostring(group[item.category] and item.category or item.area or '')
    local key = kind .. '|' .. area .. '|' .. item.name

    if found[key] == nil then
        local ok, result = pcall(function()
            -- The Journal adds to some names: "Eco-Warrior (Bastok)", "The Rivalry/The Competition".
            local short = item.name:gsub('%s*%b()%s*$', '')

            for _, name in ipairs({ item.name, short, short:match('^[^/]+') }) do
                for _, id in ipairs(group[area] or {}) do
                    local entry = index_of(id)[normal(name)]

                    if entry ~= nil and entry.text:match('%S') then return blocks(entry.text) end
                end
            end
        end)

        found[key] = ok and result or false
    end
    return found[key] or nil
end

return M
