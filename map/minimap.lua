--[[
The minimap: the disc shows the map of the zone around you. The arrow is you, and the cone is where the
camera looks. The full map is in worldmap.lua, and mapmarks.lua tells both where the missions and quests are.
The way the map is read follows the mod minimap of XI on Anything (MIT, (c) 2026 Joshua Tyree): mapdata.lua.
]]

require('common')

local ffi = require('ffi')
local imgui = require('imgui')
local settings = require('settings')
local d3d8 = require('d3d8')
local mapdata = require('map.mapdata')
local worldmap = require('map.worldmap')
local tx = require('i18n').t

local M = {}

-- False in a cutscene and while the game hides its interface (journal.lua puts the one of the Journal).
function M.CanDraw()
    return true
end

local C = ffi.C
local PI = math.pi
local sin, cos, floor, max, min, sqrt = math.sin, math.cos, math.floor, math.max, math.min, math.sqrt

local RANGE = 75 -- yalms from you to the edge, at zoom 1, on the map of a city
local CITY_SCALE = 0.8 -- the scale of that map: the ones of caves have half of it and the ones of fields a quarter
local MARGIN = 256 -- empty pixels around the picture, for each 512
local WEDGES = 32
local ENTITIES = 2303
local DRAWN, SPAWN_PC, SPAWN_MOB = 0x200, 0x01, 0x10
local STATUS_DEAD, STATUS_DEAD_ENGAGED, STATUS_EVENT = 2, 3, 4
local SCALE_MIN, SCALE_MAX = 0.5, 3
local ZOOM_MIN, ZOOM_MAX, SIZE_MIN, SIZE_MAX = 0.4, 4, 0.10, 0.50

local defaults = T {
    shown = true,
    x = 0.930, -- the middle of the disc, in parts of the screen
    y = 0.215,
    size = 0.225, -- across, in parts of the height of the screen
    zoom = 1.0,
    opacity = 1.0,
    turn = false, -- the map turns with the camera
    others = true, -- dots of the NPCs, players and monsters
    marks = true, -- the missions and quests of the Journal
    locked = false, -- the ones you cannot start yet too
    icon_size = 1.0, -- of the missions and quests
    dot_size = 1.0,
    arrow_size = 1.0,
    square = true, -- the square of the grid, under the disc
    select = true, -- the Select button opens the full map
    menus = true, -- hides while a menu of the game is open
}

local config = settings.load(defaults, 'minimap') -- in minimap.lua, next to the settings.lua of the Journal
local window = { false }
local state = { map = nil, zone = nil, x = 0, y = 0, height = 0, yaw = 0, camera = 0, dots = {}, count = 0 }
local picture = { file = nil, texture = nil, handle = nil, width = 1, height = 1, margin = 0, inner = 512, why = nil }
local next_dots, next_map, save_at, dragging = 0, 0, nil, nil
local disc = nil -- as last drawn, for the mouse: { x, y, r }

local function say(text)
    print(('[Journal] %s'):format(text))
end

local function clamp(value, low, high)
    return max(low, min(high, value))
end

local function screen()
    local size = imgui.GetIO().DisplaySize

    return size.x or size[1], size.y or size[2]
end

local function save_soon()
    save_at = os.clock() + 1.5
end

-- The picture ------------------------------------------------------------------------------------

local function drop_picture()
    if picture.texture ~= nil then d3d8.gc_safe_release(picture.texture) end

    picture.texture, picture.handle, picture.file, picture.why = nil, nil, nil, nil
end

local function load_picture(map)
    if picture.file == map.file then return end

    drop_picture()
    picture.file = map.file

    local image, why = mapdata.picture(map, MARGIN)

    if image == nil then
        picture.why = why
        return
    end

    local device = d3d8.get_device()
    local result, texture = device:CreateTexture(image.width, image.height, 1, 0, C.D3DFMT_A8R8G8B8, C.D3DPOOL_MANAGED)

    if result ~= C.S_OK or texture == nil then
        picture.why = 'texture'
        return
    end

    local locked, rect = texture:LockRect(0, nil, 0)

    if locked ~= C.S_OK then
        d3d8.gc_safe_release(texture)
        picture.why = 'lock'
        return
    end

    local to, line = ffi.cast('uint8_t*', rect.pBits), image.width * 4

    for y = 0, image.height - 1 do
        ffi.copy(to + y * rect.Pitch, image.pixels + y * image.width, line)
    end

    texture:UnlockRect(0)
    picture.texture = texture
    picture.handle = tonumber(ffi.cast('uint32_t', texture))
    picture.width, picture.height = image.width, image.height
    picture.margin, picture.inner = image.margin, image.inner
end

-- The game ---------------------------------------------------------------------------------------

local menu_at = nil

-- The name of the menu of the game that is open, or nil.
local function menu()
    if menu_at == nil then
        menu_at = ashita.memory.find('FFXiMain.dll', 0, '8B480C85C974??8B510885D274??3B05', 16, 0) or 0
    end

    if menu_at == 0 then return nil end

    local slot = ashita.memory.read_uint32(menu_at)
    local open = slot ~= 0 and ashita.memory.read_uint32(slot) or 0

    if open == 0 then return nil end

    local head = ashita.memory.read_uint32(open + 4)

    if head == 0 then return nil end
    return (tostring(ashita.memory.read_string(head + 0x46, 16) or ''):gsub('%z.*', ''))
end

-- Menus that stay open while you play: the minimap stays with them.
local QUIET = { 'playermo', 'inline', 'targetin', 'partywin', 'logwindo', 'compass', 'fulllog' }

local function menu_hides()
    if not config.menus then return false end

    local ok, name = pcall(menu)

    if not ok or name == nil then return false end

    for _, quiet in ipairs(QUIET) do
        if name:find(quiet, 1, true) then return false end
    end
    return true
end

-- The zoom is of the picture, the same in every zone: a field shows more ground than a city.
local function reach()
    local scale = state.map ~= nil and state.map.placed and state.map.scale or CITY_SCALE

    return RANGE / config.zoom * CITY_SCALE / scale
end

local COLORS = {
    npc = { 0.50, 0.90, 0.50, 1 },
    player = { 1, 1, 1, 1 },
    monster = { 0.98, 0.76, 0.22, 1 },
    claimed = { 0.96, 0.28, 0.22, 1 },
    party = { 0.38, 0.74, 1, 1 },
}

local function read_dots(entity, party, me)
    local limit, count = (reach() + 5) ^ 2, 0
    local members, ids = {}, {}

    for i = 0, 17 do
        if party:GetMemberIsActive(i) == 1 then
            members[party:GetMemberTargetIndex(i)] = true
            ids[party:GetMemberServerId(i)] = true
        end
    end

    for i = 0, ENTITIES do
        if i ~= me and entity:GetRawEntity(i) ~= nil and bit.band(entity:GetRenderFlags0(i), DRAWN) ~= 0 then
            local dx = entity:GetLocalPositionX(i) - state.x
            local dy = entity:GetLocalPositionY(i) - state.y
            local status = entity:GetStatus(i)
            local kind = nil

            if dx * dx + dy * dy > limit or status == STATUS_DEAD or status == STATUS_DEAD_ENGAGED then
                kind = nil
            elseif members[i] then
                kind = 'party'
            elseif config.others then
                local spawn = entity:GetSpawnFlags(i)

                if bit.band(spawn, SPAWN_PC) ~= 0 then
                    kind = 'player'
                elseif bit.band(spawn, SPAWN_MOB) == 0 then
                    kind = 'npc'
                elseif entity:GetHPPercent(i) > 0 then
                    kind = ids[entity:GetClaimStatus(i)] and 'claimed' or 'monster'
                end
            end

            if kind ~= nil then
                count = count + 1
                state.dots[count] = state.dots[count] or {}
                state.dots[count].index, state.dots[count].kind = i, kind
            end
        end
    end
    state.count = count
end

-- Reads where you are; false when there is nothing to show.
local function read_game()
    local memory = AshitaCore:GetMemoryManager()
    local entity, party, player = memory:GetEntity(), memory:GetParty(), memory:GetPlayer()
    local me = party:GetMemberTargetIndex(0)

    if me == 0 or player:GetIsZoning() ~= 0 or entity:GetRawEntity(me) == nil then return false end
    if entity:GetStatus(me) == STATUS_EVENT then return false end

    local now = os.clock()
    local x, y, height = entity:GetLocalPositionX(me), entity:GetLocalPositionY(me), entity:GetLocalPositionZ(me)
    local zone = mapdata.zone()

    state.party_zone = party:GetMemberZone(0)

    local moved = x ~= state.x or y ~= state.y or height ~= state.height

    state.x, state.y, state.height = x, y, height
    state.yaw = entity:GetLocalPositionYaw(me) + PI / 2
    state.camera = mapdata.camera() or state.camera

    if zone ~= state.zone or moved and now >= next_map or state.map == nil and now >= next_map then
        next_map = now + 0.15
        state.map = mapdata.map_at(zone, x, y, height, zone == state.zone and state.map or nil)
        state.zone = zone
    end

    if now >= next_dots then
        next_dots = now + 0.15
        read_dots(entity, party, me)
    end
    return true, entity
end

-- The Journal ------------------------------------------------------------------------------------

local MARKS_LAST = 12 -- seconds without news of the Journal
local marks = { zone = nil, at = -1000, list = {} }
local icons = {}

local function read_marks(data)
    local list, zone = {}, nil

    for line in data:gmatch('[^\n]+') do
        if zone == nil then
            zone = tonumber(line)
        else
            local kind, x, y, goal, name, title = line:match('^(%S+)\t(%S+)\t(%S+)\t(%d)\t([^\t]*)\t?(.*)$')

            if kind ~= nil and tonumber(x) and tonumber(y) then
                list[#list + 1] = {
                    kind = kind,
                    x = tonumber(x),
                    y = tonumber(y),
                    goal = goal == '1',
                    name = name,
                    title = title,
                }
            end
        end
    end

    -- The step you are on goes over the others.
    table.sort(list, function(a, b)
        return (a.goal and 1 or 0) < (b.goal and 1 or 0)
    end)

    marks.zone, marks.at, marks.list = zone, os.clock(), list
end

-- An icon of the Journal; false when its file is not there.
local function icon(kind)
    if icons[kind] ~= nil then return icons[kind] end

    icons[kind] = false

    if not kind:match('^[%l_]+$') then return false end

    pcall(function()
        local path = tostring(addon.path):gsub('[\\/]+$', '') .. '\\assets\\arrows\\' .. kind .. '.png'

        if not ashita.fs.exists(path) then return end

        local pointer = ffi.new('IDirect3DTexture8*[1]')

        if C.D3DXCreateTextureFromFileA(d3d8.get_device(), path, pointer) ~= C.S_OK then return end

        local texture = d3d8.gc_safe_release(ffi.cast('IDirect3DTexture8*', pointer[0]))

        icons[kind] = { texture = texture, handle = tonumber(ffi.cast('uint32_t', texture)) }
    end)
    return icons[kind]
end

local FALLBACK = {
    progress = { 0.35, 0.90, 0.45 },
    mission_progress = { 0.35, 0.90, 0.45 },
    repeatable = { 0.45, 0.75, 1 },
    locked = { 0.62, 0.62, 0.66 },
    mission_locked = { 0.62, 0.62, 0.66 },
}

-- Drawing ----------------------------------------------------------------------------------------

local function color(r, g, b, a)
    return imgui.GetColorU32({ r, g, b, a * config.opacity })
end

-- Four corners and their place on the picture, used again for every wedge.
local P = { { 0, 0 }, { 0, 0 }, { 0, 0 }, { 0, 0 } }
local U = { { 0, 0 }, { 0, 0 }, { 0, 0 }, { 0, 0 } }

local function draw_map(draw, cx, cy, r, pixels, up)
    local map = state.map
    local column, row = mapdata.to_picture(map, state.x, state.y)
    local grow = picture.inner / 512
    local mx = picture.margin + column * grow
    local my = picture.margin + row * grow
    local k = map.scale * grow / pixels -- pixels of the picture in one of the screen
    local c, s = cos(up), sin(up)
    local white = color(1, 1, 1, 1)

    local function corner(i, dx, dy)
        P[i][1], P[i][2] = cx + dx, cy + dy
        U[i][1] = (mx + (dx * c - dy * s) * k) / picture.width
        U[i][2] = (my + (dx * s + dy * c) * k) / picture.height
    end

    corner(1, 0, 0)

    for i = 0, WEDGES - 1 do
        for j = 0, 2 do
            local a = (i * 2 + j) * PI / WEDGES

            corner(j + 2, r * cos(a), r * sin(a))
        end
        draw:AddImageQuad(picture.handle, P[1], P[2], P[3], P[4], U[1], U[2], U[3], U[4], white)
    end
end

local function draw_cone(draw, cx, cy, r, turn)
    local steps, spread = 6, PI / 3

    -- Three layers, one over the other: brighter near you.
    for layer = 1, 3 do
        local reach, tint = r * 0.22 * layer, color(1, 1, 1, 0.13)

        for i = 0, steps - 1 do
            local a, b = turn + spread * (i / steps - 0.5), turn + spread * ((i + 1) / steps - 0.5)

            draw:AddTriangleFilled(
                { cx, cy },
                { cx + reach * sin(a), cy - reach * cos(a) },
                { cx + reach * sin(b), cy - reach * cos(b) },
                tint
            )
        end
    end
end

local function draw_arrow(draw, cx, cy, size, turn, tint)
    local c, s = cos(turn) * size, sin(turn) * size

    local function at(x, y)
        return { cx + x * c - y * s, cy + x * s + y * c }
    end

    draw:AddTriangleFilled(at(0, -1), at(0.75, 0.85), at(0, 0.4), tint)
    draw:AddTriangleFilled(at(0, -1), at(0, 0.4), at(-0.75, 0.85), tint)
end

local function draw_text(draw, cx, y, text, tint)
    local width = imgui.CalcTextSize(text)
    local x, shadow = floor(clamp(cx - width / 2, 4, max(4, screen() - width - 4))), color(0, 0, 0, 0.9)

    draw:AddText({ x + 1, y + 1 }, shadow, text)
    draw:AddText({ x - 1, y + 1 }, shadow, text)
    draw:AddText({ x, y }, tint, text)
end

-- The missions and quests. Returns the one under the mouse.
local function draw_marks(draw, cx, cy, r, pixels, up, unit)
    if not config.marks or os.clock() - marks.at > MARKS_LAST then return nil end
    if marks.zone ~= state.zone and marks.zone ~= state.party_zone then return nil end

    local c, s = cos(up), sin(up)
    local mouse_x, mouse_y = imgui.GetMousePos()

    if type(mouse_x) == 'table' then
        mouse_x, mouse_y = mouse_x[1] or mouse_x.x, mouse_x[2] or mouse_x.y
    end

    local hovered = nil

    for _, mark in ipairs(marks.list) do
        local waits = mark.kind == 'locked' or mark.kind == 'mission_locked'

        if mark.goal or config.locked or not waits then
            local half = (mark.goal and 15 or 11.5) * unit * config.icon_size
            local east, south = (mark.x - state.x) * pixels, (state.y - mark.y) * pixels
            local dx, dy = east * c + south * s, south * c - east * s
            local far, edge = sqrt(dx * dx + dy * dy), r - half * 0.7
            local outside = far > edge

            -- The step you are on stays on the edge, to say which way to go.
            if outside and mark.goal then
                dx, dy = dx * edge / far, dy * edge / far
            end

            if mark.goal or not outside then
                local x, y = cx + dx, cy + dy
                local art = icon(mark.kind)

                if mark.goal then
                    local beat = 0.5 + 0.5 * sin(os.clock() * 4)

                    draw:AddCircleFilled({ x, y }, half * (1.05 + 0.15 * beat), color(1, 0.86, 0.42, 0.45), 24)
                    draw:AddCircle({ x, y }, half * (1.05 + 0.15 * beat), color(1, 0.92, 0.60, 0.95), 24, 1.5 * unit)
                end

                if art then
                    draw:AddImage(
                        art.handle,
                        { x - half, y - half },
                        { x + half, y + half },
                        { 0, 0 },
                        { 1, 1 },
                        color(1, 1, 1, 1)
                    )
                else
                    local tint = FALLBACK[mark.kind] or { 1, 0.82, 0.30 }

                    draw:AddCircleFilled({ x, y }, half * 0.6, color(0.05, 0.04, 0.10, 1), 16)
                    draw:AddCircleFilled({ x, y }, half * 0.45, color(tint[1], tint[2], tint[3], 1), 16)
                end

                if (mouse_x - x) ^ 2 + (mouse_y - y) ^ 2 <= half * half then hovered = mark end
            end
        end
    end
    return hovered
end

local function draw_disc(entity)
    local width, height = screen()
    local r = config.size * height / 2
    local cx, cy = clamp(config.x * width, r + 6, width - r - 6), clamp(config.y * height, r + 6, height - r - 6)
    local draw = imgui.GetBackgroundDrawList()
    local up = config.turn and state.camera or 0
    local pixels = r / reach() -- of the screen in a yalm
    local unit = max(1, height / 1080)

    disc = { x = cx, y = cy, r = r }
    draw:AddCircleFilled({ cx, cy }, r, color(0.08, 0.07, 0.17, 0.85), 64)

    if state.map ~= nil then load_picture(state.map) end

    if state.map ~= nil and state.map.placed and picture.handle ~= nil then
        draw_map(draw, cx, cy, r, pixels, up)
    else
        draw_text(draw, cx, cy + r * 0.45, tx('No map'), color(0.8, 0.8, 0.9, 1))
    end

    draw_cone(draw, cx, cy, r, state.camera - up)

    local c, s = cos(up), sin(up)
    local dot = max(1.5, 3.6 * unit * config.dot_size)
    local edge = r - dot - unit
    local arrow = unit * config.arrow_size

    for i = 1, state.count do
        local one = state.dots[i]

        if entity:GetRawEntity(one.index) ~= nil then
            local east = (entity:GetLocalPositionX(one.index) - state.x) * pixels
            local south = (state.y - entity:GetLocalPositionY(one.index)) * pixels
            local dx, dy = east * c + south * s, south * c - east * s
            local far = sqrt(dx * dx + dy * dy)
            local tint = COLORS[one.kind]

            -- Your party stays on the edge when it is out of the disc.
            if far > edge and one.kind == 'party' then
                dx, dy, far = dx * edge / far, dy * edge / far, edge
            end

            if far <= edge then
                draw:AddCircleFilled({ cx + dx, cy + dy }, dot + unit, color(0.05, 0.04, 0.10, 0.9), 12)
                draw:AddCircleFilled({ cx + dx, cy + dy }, dot, color(tint[1], tint[2], tint[3], 1), 12)
            end
        end
    end

    local hovered = draw_marks(draw, cx, cy, r, pixels, up, unit)

    draw_arrow(draw, cx, cy, 10.5 * arrow, state.yaw - up, color(0.05, 0.04, 0.10, 0.95))
    draw_arrow(draw, cx, cy, 8 * arrow, state.yaw - up, color(1, 0.86, 0.42, 1))

    -- The frame, in the colors of the windows of the game, and the north.
    draw:AddCircle({ cx, cy }, r + 1.5 * unit, color(0.10, 0.08, 0.22, 1), 96, 5 * unit)
    draw:AddCircle({ cx, cy }, r + 3 * unit, color(0.70, 0.70, 0.90, 0.9), 96, 1.5 * unit)
    draw:AddCircle({ cx, cy }, r - 1 * unit, color(0.79, 0.66, 0.36, 0.9), 96, 1.2 * unit)

    local line = imgui.GetTextLineHeight()
    local nx, ny = cx + r * sin(-up), cy - r * cos(-up)

    draw:AddCircleFilled({ nx, ny }, line * 0.62, color(0.10, 0.08, 0.22, 1), 24)
    draw:AddCircle({ nx, ny }, line * 0.62, color(0.79, 0.66, 0.36, 1), 24, 1.2 * unit)
    draw_text(draw, nx, ny - line / 2, 'N', color(1, 0.86, 0.42, 1))

    if hovered ~= nil then
        -- What is under the mouse, in the place of the square.
        draw_text(draw, cx, cy + r + 8 * unit, hovered.name, color(1, 0.86, 0.42, 1))

        if hovered.title ~= nil and hovered.title ~= '' then
            draw_text(draw, cx, cy + r + 8 * unit + line, hovered.title, color(1, 1, 1, 1))
        end
    elseif config.square and state.map ~= nil then
        local square = mapdata.square(state.map, state.x, state.y)

        if square ~= nil then draw_text(draw, cx, cy + r + 8 * unit, '(' .. square .. ')', color(1, 1, 1, 1)) end
    end
end

-- The settings -----------------------------------------------------------------------------------

-- With the controller: up and down choose the row, left and right change it, Cross ticks or presses it,
-- and Circle closes. act: -1, 1 (left, right) or 0 (Cross), for the chosen row in the next frame.
local choose = { row = 1, rows = 0, act = nil }

local function settings_button(button, pressed)
    if button ~= 12 and button ~= 13 and button > 3 then return false end
    if not pressed then return true end

    local rows = math.max(1, choose.rows)

    if button == 0 then
        choose.row = (choose.row - 2) % rows + 1
    elseif button == 1 then
        choose.row = choose.row % rows + 1
    elseif button == 2 then
        choose.act = -1
    elseif button == 3 then
        choose.act = 1
    elseif button == 12 then
        choose.act = 0
    else
        window[1] = false
    end
    return true
end

local function draw_settings()
    if not window[1] then return end

    local act = choose.act

    choose.act, choose.rows = nil, 0

    -- One row: gold when the controller is on it. Returns what was pressed on it.
    local function row(draw)
        choose.rows = choose.rows + 1

        local mine = choose.rows == choose.row

        if mine then imgui.PushStyleColor(ImGuiCol_Text, { 1.0, 0.82, 0.30, 1.0 }) end

        draw()

        if mine then imgui.PopStyleColor() end

        if mine then return act end
    end

    imgui.SetNextWindowSize({ 380, 0 }, ImGuiCond_FirstUseEver)

    if imgui.Begin(tx('Minimap##minimapa_config'), window, ImGuiWindowFlags_AlwaysAutoResize) then
        local function check(label, key)
            local value = { config[key] }

            local clicked = false
            local pressed = row(function() clicked = imgui.Checkbox(tx(label) .. '##' .. key, value) end)

            if pressed == 0 then clicked, value[1] = true, not config[key] end

            if clicked then
                config[key] = value[1]
                next_dots = 0
                save_soon()
            end
        end

        local function slide(label, key, low, high, shape)
            local value = { config[key] }

            local moved = false
            local pressed = row(function() moved = imgui.SliderFloat(tx(label) .. '##' .. key, value, low, high, shape) end)

            if pressed == -1 or pressed == 1 then moved, value[1] = true, config[key] + pressed * (high - low) / 40 end

            if moved then
                config[key] = clamp(value[1], low, high)
                save_soon()
            end
        end

        check('Show the minimap', 'shown')
        check('Turn with the camera', 'turn')
        check('Show NPCs, players and monsters', 'others')
        check('Show missions and quests (Journal)', 'marks')
        check('Show the locked ones too', 'locked')
        check('Show the grid position', 'square')
        check('The Select button opens the world map', 'select')
        check('Hide while a menu of the game is open', 'menus')
        imgui.Separator()
        slide('Zoom', 'zoom', ZOOM_MIN, ZOOM_MAX, '%.2f')
        slide('Size', 'size', SIZE_MIN, SIZE_MAX, '%.3f')
        slide('Quest icons', 'icon_size', SCALE_MIN, SCALE_MAX, '%.2fx')
        slide('Dots', 'dot_size', SCALE_MIN, SCALE_MAX, '%.2fx')
        slide('Your arrow', 'arrow_size', SCALE_MIN, SCALE_MAX, '%.2fx')
        slide('Opacity', 'opacity', 0.2, 1, '%.2f')
        slide('Horizontal', 'x', 0, 1, '%.3f')
        slide('Vertical', 'y', 0, 1, '%.3f')

        local reset = false

        if row(function() reset = imgui.Button(tx('Back to the defaults')) end) == 0 then reset = true end

        if reset then
            for key, value in pairs(defaults) do
                config[key] = value
            end
            save_soon()
        end

        imgui.TextDisabled(tx('Controller: D-pad chooses and changes, Cross ticks, Circle closes'))
        imgui.TextDisabled(tx('Mouse on the map: wheel = zoom, Shift+drag = move, Shift+wheel = size'))
    end
    imgui.End()
end

-- The full map -----------------------------------------------------------------------------------

ashita.events.register('load', 'journal_map_load', function()
    worldmap.Init({
        icon = icon,
        -- Where you are, or nil.
        place = function()
            if state.zone == nil then return nil end
            return { zone = state.zone, map = state.map, x = state.x, y = state.y, yaw = state.yaw }
        end,
    })
end)

-- From mapmarks.lua, that has the list of what comes.
function M.OnMessage(name, data)
    if name == 'marks' then
        read_marks(data)
    else
        worldmap.OnMessage(name, data)
    end
end

function M.OpenWorldMap()
    read_game()
    worldmap.Open()
end

-- The place of a step (stepmap.lua). `returns`: going back opens the Journal again.
function M.ShowPlace(place, returns)
    read_game()
    worldmap.ShowPlace(place, returns)
end

-- L2 or R2 with Select is a shortcut of another addon (the satchel of XIUI), and so is Select while a window of
-- it is open. The order the addons were loaded in says who gets a button first, so e.blocked alone is not enough.
local triggers = false
local others_open = 0 -- until when, by os.clock()

ashita.events.register('plugin_event', 'journal_map_others', function(e)
    if e.name == 'xiui_menu_open' then
        others_open = tostring(e.data):sub(1, 1) == '1' and os.clock() + 1 or 0

        -- Just '1': a window took the pad (the menu of Start), and the Tracker lets it go.
        if tostring(e.data) == '1' and M.Tracker ~= nil and M.Tracker.Leave ~= nil then M.Tracker.Leave() end
    end
end)

ashita.events.register('xinput_state', 'journal_map_stick', function(e)
    if e.state ~= nil then
        local raw = ffi.cast('uint8_t*', e.state)

        triggers = raw[6] > 30 or raw[7] > 30
    end

    if e.state == nil or not worldmap.IsOpen() then
        worldmap.OnStick(0, 0)
        return
    end

    local pad = ffi.cast('int16_t*', ffi.cast('uint8_t*', e.state) + 12)

    worldmap.OnStick(pad[0], pad[1])

    -- The stick is the cursor of the map: the camera of softcam waits.
    if math.abs(pad[0]) > 6000 or math.abs(pad[1]) > 6000 then
        pcall(function() AshitaCore:GetPluginManager():RaiseEvent('camera_hold', '1', 1) end)
    end
end)

local start_mine = false -- Start closed the map, and its release is of the map too

ashita.events.register('xinput_button', 'journal_map_button', function(e)
    -- Start with the map open only closes it: neither the game nor the menu of Start get it.
    if e.button == 4 then
        if e.state ~= 0 and worldmap.IsOpen() then
            worldmap.Close()
            start_mine, e.blocked = true, true
            return
        elseif e.state == 0 and start_mine then
            start_mine, e.blocked = false, true
            return
        end
    end

    -- Start is of the Journal, that may have used it already: the map only closes.
    if e.blocked then
        if e.button == 4 and e.state ~= 0 then worldmap.Close() end
        return
    end

    -- Select with the D-pad: the Tracker takes the pad (pinned.lua).
    if M.Tracker ~= nil and not worldmap.IsOpen() then
        if M.Tracker.OnButton(e) then
            e.blocked = true
            return
        end

        if e.button <= 3 and e.state ~= 0 and M.CanDraw() and worldmap.TakeBack() then
            M.Tracker.Enter()
            e.blocked = true
            return
        end
    end

    if window[1] and not triggers and not worldmap.IsOpen() and M.CanDraw() and settings_button(e.button, e.state ~= 0) then
        e.blocked = true
        return
    end

    if worldmap.OnButton(e, config.select, triggers or os.clock() < others_open) then e.blocked = true end
end)

-- Events -----------------------------------------------------------------------------------------

local failed = false

ashita.events.register('d3d_present', 'journal_map_present', function()
    if save_at ~= nil and os.clock() > save_at then
        save_at = nil
        settings.save('minimap')
    end

    draw_settings()
    worldmap.Tick()

    -- With the map open the right stick is its cursor, and not the camera.
    mapdata.hold_camera(worldmap.IsOpen() and not failed)

    if failed then return end

    local ok, why = pcall(function()
        disc = nil

        if not config.shown and not worldmap.IsOpen() then return end

        local live, entity = read_game()

        if worldmap.IsOpen() then
            if live and M.CanDraw() then
                worldmap.Draw()
            else
                worldmap.Close()
            end
        elseif live and M.CanDraw() and not menu_hides() then
            draw_disc(entity)
        end
    end)

    if not ok then
        failed = true
        say('Stopped by an error: ' .. tostring(why) .. '. Use /addon reload journal')
    end
end)

local function shift()
    return imgui.GetIO().KeyShift == true
end

ashita.events.register('mouse', 'journal_map_mouse', function(e)
    if dragging ~= nil then
        if e.message == 0x200 then
            local width, height = screen()

            config.x = clamp((e.x - dragging.x) / width, 0, 1)
            config.y = clamp((e.y - dragging.y) / height, 0, 1)
            return
        elseif e.message == 0x202 then
            dragging = nil
            save_soon()
            e.blocked = true
            return
        end
    end

    if disc == nil or e.blocked then return end

    local dx, dy = e.x - disc.x, e.y - disc.y

    if dx * dx + dy * dy > disc.r * disc.r then return end

    if e.message == 0x20A and e.delta ~= 0 then
        local step = 1.12 ^ clamp(e.delta / 120, -3, 3)

        if shift() then
            config.size = clamp(config.size * step, SIZE_MIN, SIZE_MAX)
        else
            config.zoom = clamp(config.zoom * step, ZOOM_MIN, ZOOM_MAX)
        end
        e.blocked = true
        save_soon()
    elseif e.message == 0x201 and shift() then
        dragging = { x = dx, y = dy }
        e.blocked = true
    end
end)

ashita.events.register('command', 'journal_map_command', function(e)
    local args = e.command:args()

    local name = #args > 0 and args[1]:lower() or ''

    -- /mapa and /minimapa are the first names of these commands; they still work.
    if name == '/worldmap' or name == '/mapa' then
        e.blocked = true
        read_game()
        worldmap.Toggle()
        return
    end

    if name ~= '/jminimap' and name ~= '/minimapa' then return end

    e.blocked = true

    local what, value = (args[2] or ''):lower(), tonumber(args[3])

    if what == '' then
        window[1] = not window[1]
    elseif what == 'on' or what == 'off' then
        config.shown = what == 'on'
        save_soon()
    elseif what == 'zoom' and value ~= nil then
        config.zoom = clamp(value, ZOOM_MIN, ZOOM_MAX)
        save_soon()
    elseif (what == 'icons' or what == 'icones') and value ~= nil then
        config.icon_size = clamp(value, SCALE_MIN, SCALE_MAX)
        save_soon()
    elseif what == 'turn' or what == 'girar' then
        config.turn = not config.turn
        save_soon()
    elseif what == 'status' then
        local missing, map = mapdata.status(), state.map

        say('Missing: ' .. (#missing == 0 and 'nothing' or table.concat(missing, ', ')))
        say(
            ('Zone %s, floor %s, file %s, picture %s, dots %d, menu %s'):format(
                tostring(state.zone),
                map and map.floor or '-',
                map and map.file or '-',
                picture.handle and ('%dx%d'):format(picture.inner, picture.inner) or tostring(picture.why),
                state.count,
                tostring(menu())
            )
        )
        say(
            ('Journal: %d marks of zone %s, %.0f seconds ago'):format(
                #marks.list,
                tostring(marks.zone),
                min(9999, os.clock() - marks.at)
            )
        )
    else
        say('/worldmap opens the world map. /jminimap | on | off | zoom <0.4 to 4> | icons <0.5 to 3> | turn | status')
    end
end)

settings.register('minimap', 'journal_map_settings', function(loaded)
    if loaded ~= nil then config = loaded end
end)

ashita.events.register('unload', 'journal_map_unload', function()
    if save_at ~= nil then settings.save('minimap') end

    worldmap.Dispose()
    mapdata.hold_camera(false)
    drop_picture()
    icons = {}
end)

return M
