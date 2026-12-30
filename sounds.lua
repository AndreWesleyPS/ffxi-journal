-- The sounds of the Journal, with their volume (the bar "Sound volume" of the settings).
--
-- The game's own player of .wav files (ashita.misc.play_sound) has no volume, and the one of Windows would
-- also change the sound of the game. So a quieter copy of the file is written in
-- config/addons/journal/sounds the first time a sound plays at a volume, and that copy is played. Only the
-- last copy of each sound is kept. The files of assets/sounds are never changed.
--
-- A sound with no file is silent, with nothing in the chat.

local ffi = require('ffi')

local M = {}

M.STEP = 0.05 -- of the volume, from 0 to 1
M.PREVIEW_WAIT = 0.25 -- seconds after the last change until the sample plays

local volume = 1.0
local copies = {} -- [path .. percent] = the file to play
local preview_at = nil

local function exists(path)
    if ashita.fs ~= nil and ashita.fs.exists ~= nil then return ashita.fs.exists(path) == true end

    local file = io.open(path, 'rb')

    if file ~= nil then file:close() end
    return file ~= nil
end

-- A file of assets/sounds.
function M.Path(name)
    local base = tostring(addon and addon.path or '')

    if base ~= '' and not base:match('[\\/]$') then base = base .. '/' end
    return base .. 'assets/sounds/' .. name
end

function M.Has(name)
    return exists(M.Path(name))
end

function M.Clean(value)
    value = tonumber(value)

    if value == nil or value ~= value then return 1.0 end
    return math.floor(math.max(0, math.min(1, value)) / M.STEP + 0.5) * M.STEP
end

function M.GetVolume()
    return volume
end

function M.SetVolume(value)
    volume = M.Clean(value)
end

local function percent()
    return math.floor(volume * 100 + 0.5)
end

-- The text of a .wav with its samples multiplied by gain, or nil when it is not a kind that is known here
-- (PCM of 8, 16, 24 or 32 bits, and floats of 32).
function M.Scale(data, gain)
    if #data < 12 or data:sub(1, 4) ~= 'RIFF' or data:sub(9, 12) ~= 'WAVE' then return nil end

    local function u16(at)
        local a, b = data:byte(at, at + 1)
        return a + b * 256
    end

    local at, kind, bits = 13, nil, nil

    while at + 7 <= #data do
        local id = data:sub(at, at + 3)
        local size = u16(at + 4) + u16(at + 6) * 65536
        local from = at + 8

        if id == 'fmt ' and size >= 16 and from + size - 1 <= #data then
            kind, bits = u16(from), u16(from + 14)

            -- WAVE_FORMAT_EXTENSIBLE: the kind is at the start of its GUID.
            if kind == 0xFFFE and size >= 40 then kind = u16(from + 24) end
        elseif id == 'data' then
            local known = kind == 1 and (bits == 8 or bits == 16 or bits == 24 or bits == 32)
                or kind == 3 and bits == 32

            if not known then return nil end

            size = math.min(size, #data - from + 1)

            local bytes = ffi.new('uint8_t[?]', size + 4)
            local count = math.floor(size / (bits / 8))

            ffi.copy(bytes, data:sub(from, from + size - 1), size)

            if bits == 8 then
                for i = 0, count - 1 do
                    bytes[i] = 128 + (bytes[i] - 128) * gain
                end
            elseif bits == 24 then
                for i = 0, count * 3 - 1, 3 do
                    local v = bytes[i] + bytes[i + 1] * 256 + bytes[i + 2] * 65536

                    if v >= 8388608 then v = v - 16777216 end

                    v = math.floor(v * gain) % 16777216
                    bytes[i] = v % 256
                    bytes[i + 1] = math.floor(v / 256) % 256
                    bytes[i + 2] = math.floor(v / 65536)
                end
            else
                local samples = ffi.cast(kind == 3 and 'float*' or bits == 16 and 'int16_t*' or 'int32_t*', bytes)

                for i = 0, count - 1 do
                    samples[i] = samples[i] * gain
                end
            end
            return data:sub(1, from - 1) .. ffi.string(bytes, size) .. data:sub(from + size)
        end

        at = from + size + size % 2
    end
    return nil
end

local function read(path)
    local file = io.open(path, 'rb')

    if file == nil then return nil end

    local data = file:read('*a')

    file:close()
    return data
end

local function folder()
    local ok, install = pcall(function()
        return AshitaCore:GetInstallPath()
    end)

    if not ok or type(install) ~= 'string' or install == '' then return nil end

    install = install:gsub('/', '\\')

    if install:sub(-1) ~= '\\' then install = install .. '\\' end

    local path = install .. 'config\\addons\\journal\\sounds\\'

    if not exists(path) then
        local make = ashita.fs ~= nil and (ashita.fs.create_directory or ashita.fs.create_dir)

        if make then pcall(make, path) end
    end
    return path
end

-- The copy of the file at the volume of now. The file itself when it cannot be made.
local function at_volume(path)
    local level = percent()

    if level >= 100 then return path end

    local key = path .. '|' .. level

    if copies[key] ~= nil then return copies[key] end

    local result = path
    local data, dir = read(path), folder()

    -- Half of the bar has to sound like half: the ear is not linear.
    local quiet = data ~= nil and dir ~= nil and M.Scale(data, volume * volume) or nil

    if quiet ~= nil then
        local name = dir .. (path:match('([^\\/]+)%.%w+$') or 'sound') .. '_'
        local file = io.open(name .. level .. '.wav', 'wb')

        if file ~= nil then
            local written = file:write(quiet)

            file:close()

            if written then result = name .. level .. '.wav' end
        else
            -- Still playing from before: the one that is there is the same.
            local there = read(name .. level .. '.wav')

            if there ~= nil and #there == #quiet then result = name .. level .. '.wav' end
        end

        for other = 0, 95, 5 do
            if other ~= level then
                copies[path .. '|' .. other] = nil
                pcall(os.remove, name .. other .. '.wav')
            end
        end
    end

    copies[key] = result
    return result
end

-- Plays a .wav, by its whole path. True when there was something to play.
function M.PlayFile(path)
    if path == nil or ashita == nil or ashita.misc == nil or ashita.misc.play_sound == nil then return false end
    if not exists(path) then return false end
    if percent() <= 0 then return true end

    local ok, file = pcall(at_volume, path)

    pcall(ashita.misc.play_sound, ok and file or path)
    return true
end

-- Plays a file of assets/sounds, by its name.
function M.Play(name)
    return M.PlayFile(M.Path(name))
end

-- The sample heard while the bar is moved: it waits for the last change.
function M.Preview(now)
    preview_at = os.clock() + (now and 0 or M.PREVIEW_WAIT)
end

function M.Update()
    if preview_at == nil or os.clock() < preview_at then return end

    preview_at = nil

    for _, name in ipairs({ 'new_quest.wav', 'new_mission.wav', 'complete_quest.wav', 'private_message.wav' }) do
        if M.Has(name) then
            M.Play(name)
            return
        end
    end
end

return M
