-- Artifact Armor (AF) by job: the state of its window (open, the job that
-- is selected) and the data (data/artifact_armor.lua).

local M = {}

local window_open = false
local jobs = nil
local selected = 1

-- { { job =, rows = { { slot =, piece =, quest | coffer | trade | unknown } } } }
function M.Jobs()
    if jobs == nil then
        local ok, list = pcall(require, 'data.artifact_armor')

        jobs = ok and type(list) == 'table' and list or {}
    end
    return jobs
end

-- A name without case, punctuation or accents, to find a quest by name.
function M.Fold(name)
    return (tostring(name or ''):lower():gsub('[^%w]+', ' '):gsub('^%s+', ''):gsub('%s+$', ''))
end

function M.GetSelected()
    local list = M.Jobs()

    if selected < 1 or selected > #list then selected = 1 end
    return selected
end

function M.Select(index)
    selected = tonumber(index) or 1
end

function M.GetOpen()
    return window_open
end

function M.SetOpen(value)
    window_open = value == true
end

function M.Toggle()
    window_open = not window_open
end

-- The size of the window --------------------------------------------------
-- Saved in shared_afarmor.lua (the same folder as the other shared files)
-- a moment after the last change.

local FILE_NAME = 'shared_afarmor.lua'
local SAVE_DELAY = 1.5

local win_size = nil
local win_pos = nil
local size_read = false
local dirty = false
local dirty_time = 0

local function read_size()
    if size_read then return end

    size_read = true

    local ok, monsters = pcall(require, 'monsters')

    if not ok or monsters == nil or monsters.ReadData == nil then return end

    local got, list = pcall(monsters.ReadData, FILE_NAME)

    if got and type(list) == 'table' and type(list.window) == 'table' then
        local w, h = tonumber(list.window.w), tonumber(list.window.h)

        if w ~= nil and h ~= nil and w >= 100 and h >= 100 then win_size = { w = math.floor(w), h = math.floor(h) } end
    end

    if got and type(list) == 'table' and type(list.pos) == 'table' then
        local x, y = tonumber(list.pos.x), tonumber(list.pos.y)

        if x ~= nil and y ~= nil then win_pos = { x = math.floor(x), y = math.floor(y) } end
    end
end

-- { w =, h = } or nil when it was never changed.
function M.GetSize()
    read_size()
    return win_size
end

function M.SetSize(w, h)
    read_size()

    w, h = math.floor(tonumber(w) or 0), math.floor(tonumber(h) or 0)

    if w < 100 or h < 100 then return end

    if win_size == nil or math.abs(win_size.w - w) > 2 or math.abs(win_size.h - h) > 2 then
        win_size = { w = w, h = h }
        dirty = true
        dirty_time = os.clock()
    end
end

-- { x =, y = } or nil when it was never moved.
function M.GetPos()
    read_size()
    return win_pos
end

function M.SetPos(x, y)
    read_size()

    x, y = tonumber(x), tonumber(y)

    if x == nil or y == nil then return end

    x, y = math.floor(x), math.floor(y)

    if win_pos == nil or math.abs(win_pos.x - x) > 2 or math.abs(win_pos.y - y) > 2 then
        win_pos = { x = x, y = y }
        dirty = true
        dirty_time = os.clock()
    end
end

function M.Save()
    if win_size == nil and win_pos == nil then return false end

    local ok, monsters = pcall(require, 'monsters')

    if not ok or monsters == nil or monsters.WriteData == nil then return false end

    local written = pcall(
        monsters.WriteData,
        FILE_NAME,
        'return {\n'
            .. (win_size ~= nil and string.format('  window = { w = %d, h = %d },\n', win_size.w, win_size.h) or '')
            .. (win_pos ~= nil and string.format('  pos = { x = %d, y = %d },\n', win_pos.x, win_pos.y) or '')
            .. '}\n'
    )

    if written then dirty = false end
    return written
end

-- Called while the window is drawn.
function M.Tick()
    if dirty and os.clock() - dirty_time >= SAVE_DELAY then M.Save() end
end

function M.Flush()
    if dirty then M.Save() end
end

return M
