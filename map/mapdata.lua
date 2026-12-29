--[[
Where you are on the zone map, and the picture of that map.

Follows the minimap mod and xi_game_map of XI on Anything (MIT, (c) 2026 Joshua Tyree,
https://github.com/rubymatrix/xi-on-anything): the table of maps of the game, the file of each one and
the routine that says the floor.

East is +x and north is +y. On a picture of 512 pixels:
    column = x * scale * 0.2 - ox        row = -y * scale * 0.2 - oy
]]

local ffi = require('ffi')
local bit = require('bit')

local M = {}

ffi.cdef([[
    typedef int32_t (__thiscall* journal_map_floor_f)(uint32_t self, float x, float height, float y);
]])

local MODULE = 'FFXiMain.dll'
local PATTERNS = {
    rows = '8A0D????????5333C05684C95774??8A5424188B7424148B7C2410B9????????84D274078A5903',
    file = '83E10F83E90074??4974??4974??B8????????C30FBF80????????05????????C30FBF80????????05????????C30FBF80????????05????????C3',
    floor = '8B542408568D4424108BF18B4C2410508B44240C68000020415152508BCEE8????????84C0750633C05EC20C008D8E????????E8',
    place = '8B0D????????565057E8????????568D4C240C578D542412515250A1????????8B88????????51E8',
    scene = 'A1????????8A480984C97514',
    stick = 'A0????????84C0740889??242089??241C8B',
}
local ROW, ROWS_MAX = 14, 4096

local at = {} -- where each pattern is; 0: not found
local rows = nil -- [zone] = { [floor] = map }
local floor_call = nil

local function u32(address)
    return address ~= 0 and ashita.memory.read_uint32(address) or 0
end

local function find(name)
    if at[name] == nil then at[name] = ashita.memory.find(MODULE, 0, PATTERNS[name], 0, 0) or 0 end
    return at[name]
end

local function signed(value, bits)
    local limit = 2 ^ (bits - 1)
    return value >= limit and value - limit * 2 or value
end

-- Every map of the game, read once.
local function read_rows()
    local code, files = find('rows'), find('file')

    if code == 0 or files == 0 then return nil end

    local start = u32(code + 28)

    if start == 0 then return nil end

    local read8, read16 = ashita.memory.read_uint8, ashita.memory.read_uint16
    local base = { [0] = u32(files + 54), u32(files + 41), u32(files + 28) }
    local list = {}

    for i = 0, ROWS_MAX - 1 do
        local row = start + i * ROW
        local scale = signed(read8(row + 5), 8)

        if scale == 0 then break end

        local zone, floor = signed(read16(row), 16), signed(read8(row + 2), 8)
        local group = bit.band(read8(row + 4), 0x0F)

        list[zone] = list[zone] or {}
        list[zone][floor] = list[zone][floor]
            or {
                zone = zone,
                floor = floor,
                scale = math.abs(scale) * 0.2,
                file = base[group] and base[group] + signed(read16(row + 8), 16) or u32(files + 15),
                placed = read8(row + 6) ~= 0,
                ox = signed(read16(row + 10), 16),
                oy = signed(read16(row + 12), 16),
            }
    end
    return list
end

function M.zone()
    local place = find('place')
    local object = place ~= 0 and u32(u32(place + 28)) or 0

    if object ~= 0 then
        local zone = u32(object + u32(place + 34))

        if zone > 0 and zone < 1024 then return zone end
    end
    return AshitaCore:GetMemoryManager():GetParty():GetMemberZone(0)
end

-- The floor, from the ground under a point; nil when the game does not say.
local function floor_of(x, y, height)
    local code, place = find('floor'), find('place')

    if code == 0 or place == 0 then return nil end

    local manager = u32(u32(place + 2))

    if manager == 0 then return nil end

    floor_call = floor_call or ffi.cast('journal_map_floor_f', code)

    local ok, floor = pcall(floor_call, manager, x, height, y)

    if not ok or floor == nil or floor < 0 then return nil end
    return floor
end

-- The map of a place. `last`: the map shown until now, kept when the floor is not known (on a ledge).
function M.map_at(zone, x, y, height, last)
    rows = rows or read_rows()

    local floors = rows and rows[zone]

    if floors == nil then return nil end

    local floor = floor_of(x, y, height)

    if floor == nil and last ~= nil and last.zone == zone then return last end
    return floors[floor or 0] or floors[0]
end

-- The maps of a zone, the lowest floor number first.
function M.maps(zone)
    rows = rows or read_rows()

    local list = {}

    for _, map in pairs(rows and rows[zone] or {}) do
        list[#list + 1] = map
    end

    table.sort(list, function(a, b)
        return a.floor < b.floor
    end)
    return list
end

-- On the picture, from 0 to 512.
function M.to_picture(map, x, y)
    return x * map.scale - map.ox, -y * map.scale - map.oy
end

-- The square of the grid, like the compass of the game: G-6.
function M.square(map, x, y)
    local column, row = M.to_picture(map, x, y)

    column, row = math.floor((column - 16) / 32), math.floor((row - 16) / 32)

    if column < 0 or column > 25 or row < 0 or row > 25 then return nil end
    return ('%s-%d'):format(string.char(65 + column), row + 1)
end

-- Clockwise from north, in radians; nil when the camera cannot be read.
function M.camera()
    local code = find('scene')
    local scene = code ~= 0 and u32(u32(code + 1)) or 0
    local camera = scene ~= 0 and u32(scene + 0x50) or 0

    if camera == 0 then return nil end

    local float = ashita.memory.read_float
    local east = float(camera + 0x50) - float(camera + 0x44)
    local north = float(camera + 0x58) - float(camera + 0x4C)

    if east ~= east or north ~= north or (east == 0 and north == 0) then return nil end
    return math.atan2(east, north)
end

-- The pad code of the game has a switch that takes the right stick as centred, for pads without one.
-- Only the game sees it so: the addons read the pad itself.
local held_stick = nil -- { address, what it had }

function M.hold_camera(on)
    if on == (held_stick ~= nil) then return end

    if not on then
        ashita.memory.write_uint8(held_stick[1], held_stick[2])
        held_stick = nil
        return
    end

    local code = find('stick')
    local address = code ~= 0 and u32(code + 1) or 0

    if address == 0 then return end

    local had = ashita.memory.read_uint8(address)

    if had > 1 then return end

    held_stick = { address, had }
    ashita.memory.write_uint8(address, 1)
end

-- The picture ------------------------------------------------------------------------------------

local function le(data, offset, bytes)
    local value = 0

    for i = bytes - 1, 0, -1 do
        value = value * 256 + data:byte(offset + i + 1)
    end
    return value
end

local function read_file(id)
    local path = AshitaCore:GetResourceManager():GetFilePath(id)

    if path == nil or path == '' then return nil end

    local file = io.open(path, 'rb')

    if file == nil then return nil end

    local data = file:read('*a')

    file:close()
    return data
end

local function color565(value)
    local r, g, b = bit.rshift(value, 11), bit.band(bit.rshift(value, 5), 63), bit.band(value, 31)
    return math.floor(r * 255 / 31), math.floor(g * 255 / 63), math.floor(b * 255 / 31)
end

local function pack(r, g, b)
    return bit.bor(0xFF000000, bit.lshift(r, 16), bit.lshift(g, 8), b)
end

local function unpack_dxt3(source, width, height, out, stride)
    local colors = ffi.new('int32_t[4]')

    for by = 0, height - 1, 4 do
        for bx = 0, width - 1, 4 do
            local r0, g0, b0 = color565(source[8] + source[9] * 256)
            local r1, g1, b1 = color565(source[10] + source[11] * 256)

            colors[0], colors[1] = pack(r0, g0, b0), pack(r1, g1, b1)
            colors[2] = pack((2 * r0 + r1) / 3, (2 * g0 + g1) / 3, (2 * b0 + b1) / 3)
            colors[3] = pack((r0 + 2 * r1) / 3, (g0 + 2 * g1) / 3, (b0 + 2 * b1) / 3)

            for y = 0, 3 do
                local line, bits = (by + y) * stride + bx, source[12 + y]

                for x = 0, 3 do
                    out[line + x] = colors[bit.band(bit.rshift(bits, x * 2), 3)]
                end
            end

            source = source + 16
        end
    end
end

local function unpack_palette(palette, pixels, width, height, out, stride)
    for y = 0, height - 1 do
        local line, from = y * stride, (height - 1 - y) * width

        for x = 0, width - 1 do
            local c = palette + pixels[from + x] * 4

            out[line + x] = pack(c[2], c[1], c[0])
        end
    end
end

-- The picture of a file with `margin` empty pixels around it (for each 512), as 32 bit colors:
-- { pixels, width, height, margin } in pixels, or nil and why.
function M.decode(data, margin)
    local offset, size = 0, 0

    while offset + 16 <= #data do
        local packed = le(data, offset + 4, 4)

        size = bit.band(bit.rshift(packed, 7), 0x7FFFF) * 16

        if bit.band(packed, 0x7F) == 0x20 then break end
        if size == 0 then return nil, 'no picture' end

        offset, size = offset + size, 0
    end

    if size == 0 or offset + size > #data then return nil, 'no picture' end

    local head = offset + 16

    if le(data, head + 0x11, 4) ~= 40 then return nil, 'unknown header' end

    local width, height, kind = le(data, head + 0x15, 4), le(data, head + 0x19, 4), data:byte(head + 1)

    if width < 4 or height < 4 or width > 4096 or height > 4096 then return nil, 'unknown size' end

    local body, left = head + 0x11 + 40, size - 16 - 0x11 - 40
    local pad = math.floor(margin * width / 512)
    local full_w, full_h = width + pad * 2, height + pad * 2
    local pixels = ffi.new('int32_t[?]', full_w * full_h)
    local out = pixels + pad * full_w + pad
    local bytes = ffi.cast('const uint8_t*', data) + body

    if kind == 0xA1 and data:sub(body + 1, body + 4) == '3TXD' and left >= 12 + width * height then
        unpack_dxt3(bytes + 12, width, height, out, full_w)
    elseif kind == 0xB1 and left >= 4 + 1024 + width * height then
        unpack_palette(bytes + 4, bytes + 4 + 1024, width, height, out, full_w)
    else
        return nil, ('unknown kind %02X'):format(kind)
    end
    return { pixels = pixels, width = full_w, height = full_h, margin = pad, inner = width }
end

function M.picture(map, margin)
    local data = read_file(map.file)

    if data == nil then return nil, 'file ' .. tostring(map.file) .. ' not found' end
    return M.decode(data, margin)
end

function M.status()
    local missing = {}

    for name in pairs(PATTERNS) do
        if find(name) == 0 then missing[#missing + 1] = name end
    end
    table.sort(missing)
    return missing
end

-- The mouse cursor of the game ---------------------------------------------------------------------

local cursor = nil -- { size =, time =, frames }, or false when it was not found

-- The folder of the game: the one of a file that no mod replaced.
local function game_file(name)
    for _, id in ipairs({ 5312, 5313, 5320, 5409, 53416, 53569, 1, 100, 1000 }) do
        local path = tostring(AshitaCore:GetResourceManager():GetFilePath(id) or '')
        local folder = path:match('^(.*[\\/])[Rr][Oo][Mm]%d*[\\/]')
        local file = folder ~= nil and io.open(folder .. name, 'rb') or nil

        if file ~= nil then
            local data = file:read('*a')

            file:close()
            return data
        end
    end
    return nil
end

-- One picture of 256 colors: runs of pixels of one color, { x, y, length, red, green, blue }.
local function read_icon(data, at)
    local start = at + le(data, at + 18, 4)
    local width, height = le(data, start + 4, 4), le(data, start + 8, 4) / 2

    if le(data, start + 14, 2) ~= 8 or width > 64 or height > 64 then return nil end

    local colors = le(data, start + 32, 4)

    if colors == 0 then colors = 256 end

    local palette = start + le(data, start, 4)
    local pixels = palette + colors * 4
    local row_bytes, mask_bytes = math.ceil(width / 4) * 4, math.ceil(width / 32) * 4
    local mask = pixels + row_bytes * height
    local runs, left, top, right, bottom = {}, width, height, 0, 0

    for y = 0, height - 1 do
        local from_end = height - 1 - y
        local last = nil

        for x = 0, width - 1 do
            local clear = bit.band(
                data:byte(mask + from_end * mask_bytes + math.floor(x / 8) + 1),
                bit.rshift(128, x % 8)
            ) ~= 0

            if clear then
                last = nil
            else
                local color = palette + data:byte(pixels + from_end * row_bytes + x + 1) * 4

                if last ~= nil and last.color == color then
                    last[3] = last[3] + 1
                else
                    last =
                        { x, y, 1, data:byte(color + 3) / 255, data:byte(color + 2) / 255, data:byte(color + 1) / 255 }
                    last.color = color
                    runs[#runs + 1] = last
                end
                left, top, right, bottom = math.min(left, x), math.min(top, y), math.max(right, x), math.max(bottom, y)
            end
        end
    end

    -- The point of the arrow is its first pixel.
    for _, run in ipairs(runs) do
        run[1], run[2] = run[1] - left, run[2] - top
    end
    return runs, math.max(right - left, bottom - top) + 1
end

-- mousenor.ani, the golden arrow of the game. Nothing of it is kept in the addon.
function M.cursor()
    if cursor ~= nil then return cursor end

    cursor = false

    pcall(function()
        local data = game_file('mousenor.ani')

        if data == nil or data:sub(1, 4) ~= 'RIFF' then return end

        local header = data:find('anih', 1, true)
        local found = { size = 0, time = header and le(data, header + 35, 4) / 60 or 0.15 }
        local at = data:find('icon', 1, true)

        while at ~= nil do
            local runs, size = read_icon(data, at + 7)

            if runs ~= nil then
                found[#found + 1], found.size = runs, math.max(found.size, size)
            end
            at = data:find('icon', at + 8 + le(data, at + 3, 4), true)
        end

        if #found > 0 then cursor = found end
    end)
    return cursor
end

return M
