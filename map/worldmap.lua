--[[
The full map: the world, the zones of a region and the map of each zone, with what the Journal has to do there.

Everything on the screen that can be chosen is an "item" with a place. The mouse and the controller go
through the same items: the D-pad walks the list in its order.
]]

local ffi = require('ffi')
local bit = require('bit')
local imgui = require('imgui')
local d3d8 = require('d3d8')
local mapdata = require('map.mapdata')
local TABS = require('map.regions')
local tx = require('i18n').t

local C = ffi.C
local M = {}

local floor, max, min, sin, cos = math.floor, math.max, math.min, math.sin, math.cos
local BUTTON =
    { UP = 0, DOWN = 1, LEFT = 2, RIGHT = 3, START = 4, BACK = 5, LB = 8, RB = 9, A = 12, B = 13, X = 14, Y = 15 }
local PICTURES_MAX = 26
local ZOOMS = { 1, 1.7, 2.8 }

local host = nil -- from minimap.lua: { icon =, place = }
local font, small_font = nil, nil -- of the Journal: small capitals, and the one of its steps

local view = { open = false, page = 'world', tab = 1, region = nil, zone = nil, floor = 1, zoom = 1, back = {} }
local focus, focus_by_pad = nil, false -- the key of the item chosen
local items, last_items = {}, {}
local want_focus = nil
local scrolls = {} -- [name] = pixels
local center = { x = 256, y = 256 }
local drag = nil
local pointer = { on = false, x = 0, y = 0, sx = 0, sy = 0, at = 0, passed = 0 } -- the cursor of the right stick
local held = nil -- the D-pad button that repeats
local told_at = 0
local back_at = nil -- when Select went down
local target = nil -- the step shown by "Show on map": { zone, x, y, height, name, square, text, what, id, title }

local world = { at = -1000, asked = -1000, zones = {} }
local board = { zone = nil, at = -1000, asked = -1000, list = {}, exits = {} }

-- The colors of the FFXI theme of the Journal, taken from the menus of the game.
local COLOR = {
    shade = { 0.02, 0.01, 0.05, 0.60 },
    panel = { 20 / 255, 17 / 255, 48 / 255, 1 },
    stripe = { 0.26, 0.24, 0.42, 0.20 },
    stripe_dark = { 0.02, 0.02, 0.08, 0.28 },
    inner = { 0.055, 0.045, 0.135, 1 },
    button = { 0.125, 0.110, 0.260, 1 },
    button_on = { 0.245, 0.210, 0.440, 1 },
    line = { 0.66, 0.66, 0.84, 0.55 },
    line_inner = { 0.35, 0.35, 0.55, 0.40 },
    gold = { 0.850, 0.700, 0.400, 1 },
    cursor = { 0.95, 0.80, 0.48, 1 },
    dark = { 0.05, 0.04, 0.14, 0.9 },
    white = { 0.930, 0.930, 0.940, 1 },
    dim = { 0.680, 0.690, 0.780, 1 },
    pink = { 1.00, 0.48, 0.68, 1 },
    dot = { 0.30, 0.68, 0.94, 1 },
    grab = { 0.90, 0.72, 0.82, 0.90 },
    ink = { 0.23, 0.13, 0.06, 1 },
}

local KINDS = {
    { key = 'goal', name = 'Your goal', icon = 'mission_progress' },
    { key = 'mission', name = 'Missions', icon = 'mission_available' },
    { key = 'progress', name = 'In progress', icon = 'progress' },
    { key = 'available', name = 'Available quests', icon = 'available' },
    { key = 'repeatable', name = 'Repeatable', icon = 'repeatable' },
    { key = 'locked', name = 'Still locked', icon = 'locked' },
}

-- Small things -----------------------------------------------------------------------------------

-- Half clear while the character moves, so that the way ahead is seen.
local walk = { fade = 1, x = nil, y = nil, moved = -1, at = 0 }

local function u32(c, alpha)
    return imgui.GetColorU32({ c[1], c[2], c[3], (c[4] or 1) * (alpha or 1) * walk.fade })
end

local function screen()
    local size = imgui.GetIO().DisplaySize

    return size.x or size[1], size.y or size[2]
end

local function mouse()
    if pointer.on then return pointer.x, pointer.y end

    local x, y = imgui.GetMousePos()

    if type(x) == 'table' then return x.x or x[1], x.y or x[2] end
    return x, y
end

local names = {}

local function zone_name(id)
    if names[id] == nil then
        local ok, name = pcall(function()
            return AshitaCore:GetResourceManager():GetString('zones.names', id)
        end)

        names[id] = ok and type(name) == 'string' and name ~= '' and name or ('Zone ' .. id)
    end
    return names[id]
end

local function ask(question)
    require('mapmarks').Ask(question)
end

local function counts(zone)
    return world.zones[zone] or { available = 0, progress = 0, locked = 0, repeatable = 0, goal = 0 }
end

local function region_counts(region)
    local sum = { available = 0, progress = 0, goal = 0 }

    for _, zone in ipairs(region.zones) do
        local one = counts(zone)

        sum.available = sum.available + one.available
        sum.progress = sum.progress + one.progress
        sum.goal = sum.goal + one.goal
    end
    return sum
end

local function find_region(zone)
    for tab_index, tab in ipairs(TABS) do
        for _, region in ipairs(tab.regions) do
            for _, id in ipairs(region.zones) do
                if id == zone then return tab_index, region end
            end
        end
    end
    return nil
end

-- Pictures ---------------------------------------------------------------------------------------

local pictures, clock = {}, 0 -- [file] = { handle, texture, used } or { failed = true }
local loaded_now = false

local function make_texture(image)
    local device = d3d8.get_device()
    local result, texture = device:CreateTexture(image.width, image.height, 1, 0, C.D3DFMT_A8R8G8B8, C.D3DPOOL_MANAGED)

    if result ~= C.S_OK or texture == nil then return nil end

    local locked, rect = texture:LockRect(0, nil, 0)

    if locked ~= C.S_OK then return nil end

    local to = ffi.cast('uint8_t*', rect.pBits)

    for y = 0, image.height - 1 do
        ffi.copy(to + y * rect.Pitch, image.pixels + y * image.width, image.width * 4)
    end

    texture:UnlockRect(0)
    return texture
end

-- The picture of a file, or nil while it is not ready: one is read in each frame.
local function picture(file)
    local one = pictures[file]

    if one ~= nil then
        one.used = clock
        return not one.failed and one.handle or nil
    end

    if loaded_now then return nil end

    loaded_now = true

    local count, oldest = 0, nil

    for key, other in pairs(pictures) do
        count = count + 1

        if oldest == nil or other.used < pictures[oldest].used then oldest = key end
    end

    if count >= PICTURES_MAX and pictures[oldest].used < clock - 1 then
        if pictures[oldest].texture ~= nil then d3d8.gc_safe_release(pictures[oldest].texture) end

        pictures[oldest] = nil
    end

    local ok, texture = pcall(function()
        local image = mapdata.picture({ file = file }, 0)

        return image and make_texture(image) or nil
    end)

    if not ok or texture == nil then
        pictures[file] = { failed = true, used = clock }
        return nil
    end

    pictures[file] = { texture = texture, handle = tonumber(ffi.cast('uint32_t', texture)), used = clock }
    return pictures[file].handle
end

local function drop_pictures()
    for _, one in pairs(pictures) do
        if one.texture ~= nil then d3d8.gc_safe_release(one.texture) end
    end
    pictures = {}
end

-- Where to go ------------------------------------------------------------------------------------

local function go(page, change)
    view.back[#view.back + 1] =
        { page = view.page, tab = view.tab, region = view.region, zone = view.zone, focus = focus }
    view.page = page

    for key, value in pairs(change or {}) do
        view[key] = value
    end

    want_focus, focus = nil, nil
end

local function open_zone(zone)
    go('zone', { zone = zone, floor = 1, zoom = 1 })

    local tab, region = find_region(zone)

    if tab ~= nil then
        view.tab, view.region = tab, region
    end

    scrolls.zone = 0
    center.x, center.y = 256, 256
    board = { zone = nil, at = -1000, asked = -1000, list = {}, exits = {} }

    -- On the zone you are in: your floor.
    local here = host.place()

    if here ~= nil and here.zone == zone and here.map ~= nil then
        for index, map in ipairs(mapdata.maps(zone)) do
            if map.floor == here.map.floor then view.floor = index end
        end
    end
end

local function open_region(region)
    go('region', { region = region })
    scrolls.region = 0
end

function M.Close()
    if not view.open then return end

    view.open, held, drag, target = false, nil, nil, nil
    pointer.on = false
    walk.fade, walk.x = 1, nil
    told_at = 0
    pcall(function()
        AshitaCore:GetPluginManager():RaiseEvent('ffxi_journal_open', '0', 1)
    end)
end

function M.Open()
    if view.open then return end

    view.open, view.back = true, {}
    world.asked = -1000

    -- It opens on the zone you are in. Back goes to its region and then to the world.
    local here = host.place()
    local tab, region = find_region(here and here.zone)

    view.page, view.tab, view.region, view.zone = 'world', tab or 1, region, nil

    if region ~= nil then
        open_region(region)
        view.back[1].focus = 'region:' .. region.name
        open_zone(here.zone)
        view.back[2].focus = 'zone:' .. here.zone
    elseif here ~= nil and here.zone ~= nil and #mapdata.maps(here.zone) > 0 then
        open_zone(here.zone)
    end
end

local function open_target()
    ask(target.what == 'mission' and ('mission ' .. target.id .. ' ' .. target.title) or ('quest ' .. target.id))
    M.Close()
end

-- Where the target is on a map, from 0 to 512; nil when it only has a zone.
local function target_spot(map)
    if target == nil or target.zone ~= view.zone or map == nil or not map.placed then return nil end

    if target.x ~= nil then return mapdata.to_picture(map, target.x, target.y) end

    local letter, number = tostring(target.square or ''):match('^(%a)%-(%d+)$')

    if letter == nil then return nil end
    return (letter:byte() - 65) * 32 + 32, (tonumber(number) - 1) * 32 + 32
end

function M.ShowPlace(place, returns)
    view.open, view.back = true, {}
    world.asked = -1000
    open_zone(place.zone)
    view.back = {}
    target, view.returns = place, returns == true

    local maps = mapdata.maps(place.zone)
    local here = host.place()

    view.floor = 1

    -- The ground is only known for the zone you are in.
    if place.x ~= nil and here ~= nil and here.zone == place.zone then
        local on = mapdata.map_at(place.zone, place.x, place.y, place.height or 0, nil)

        for index, map in ipairs(maps) do
            if on ~= nil and map.floor == on.floor then view.floor = index end
        end
    end

    local column, row = target_spot(maps[view.floor])

    if column ~= nil then
        center.x, center.y, view.zoom = column, row, ZOOMS[2]
    end
    focus, focus_by_pad = 'step', true
end

function M.IsOpen()
    return view.open
end

function M.Toggle()
    if view.open then
        M.Close()
    else
        M.Open()
    end
end

local function back()
    local last = table.remove(view.back)

    -- "Show on map" goes back to where it was asked.
    if last == nil and target ~= nil and view.page == 'zone' and view.zone == target.zone then
        if view.returns then
            open_target()
        else
            M.Close()
        end
        return
    end

    if last == nil then
        if view.page == 'world' then
            M.Close()
            return
        end
        last =
            { page = view.page == 'zone' and view.region and 'region' or 'world', tab = view.tab, region = view.region }
    end

    view.page, view.tab, view.region, view.zone = last.page, last.tab, last.region, last.zone
    view.floor, view.zoom = 1, 1
    want_focus, focus = last.focus, nil
end

-- Items ------------------------------------------------------------------------------------------

-- list: the name of the list it is in; it scrolls to show the item chosen.
local function item(key, x, y, w, h, run, list, clip)
    items[#items + 1] = { key = key, x = x, y = y, w = w, h = h, run = run, list = list, clip = clip }
    return focus == key
end

local function find_item(key)
    for _, one in ipairs(last_items) do
        if one.key == key then return one end
    end
    return nil
end

-- The D-pad walks the list in its order, whatever the places on the map: up and down a row, left and right
-- a page. Past the end it goes around, but not while the button is held.
local PAGE_ROWS = 8

local function move(button, repeated)
    local rows, at = {}, nil

    for _, one in ipairs(last_items) do
        if one.list ~= nil then
            rows[#rows + 1] = one.key

            if one.key == focus then at = #rows end
        end
    end

    if #rows == 0 then return end

    if at == nil then
        focus = rows[1]
        return
    end

    if button == BUTTON.LEFT or button == BUTTON.RIGHT then
        at = max(1, min(#rows, at + (button == BUTTON.LEFT and -PAGE_ROWS or PAGE_ROWS)))
    else
        at = at + (button == BUTTON.UP and -1 or 1)

        if at < 1 then
            at = repeated and 1 or #rows
        elseif at > #rows then
            at = repeated and #rows or 1
        end
    end

    focus = rows[at]
end

local function turn_page(step)
    if view.page == 'zone' then
        local count = #mapdata.maps(view.zone)

        if count > 1 then view.floor = (view.floor - 1 + step) % count + 1 end
    else
        view.back = {}
        view.tab = (view.tab - 1 + step) % #TABS + 1
        view.page, view.region, view.zone, focus = 'world', nil, nil, nil
        scrolls.world = 0
    end
end

local function next_zoom()
    if view.page ~= 'zone' then return end

    local now = 1

    for index, zoom in ipairs(ZOOMS) do
        if view.zoom >= zoom - 0.01 then now = index end
    end
    view.zoom = ZOOMS[now % #ZOOMS + 1]

    -- Towards the cursor.
    if pointer.on and view.spot ~= nil and view.zoom > 1 then
        center.x, center.y = view.spot.x, view.spot.y
    end
end

-- Drawing ----------------------------------------------------------------------------------------

local draw, unit = nil, 1

local function text(x, y, words, tint, size, which)
    draw:AddText(which or font, size or unit, { floor(x), floor(y) }, tint, words)
end

local function measure(words, size, which)
    imgui.PushFont(which or font, size or unit)

    local w, h = imgui.CalcTextSize(words)

    imgui.PopFont()
    return w, h
end

-- Words cut to a width, with dots.
local function fit(words, width, size, which)
    if measure(words, size, which) <= width then return words end

    while #words > 1 and measure(words .. '...', size, which) > width do
        words = words:gsub('[%z\1-\127\194-\244][\128-\191]*$', '')
    end
    return words .. '...'
end

local function outlined(x, y, words, tint, size, edge)
    local step = max(1, unit * 0.07)

    for _, offset in ipairs({ { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 }, { 1, 1 }, { -1, 1 } }) do
        text(x + offset[1] * step, y + offset[2] * step, words, edge, size)
    end
    text(x, y, words, tint, size)
end

local function box(x, y, w, h, tint, inside)
    local line = max(1, floor(unit * 0.05 + 0.5))

    draw:AddRect({ x, y }, { x + w, y + h }, u32(tint or COLOR.line), 0, 0, line)

    if inside then
        draw:AddRect(
            { x + line * 2, y + line * 2 },
            { x + w - line * 2, y + h - line * 2 },
            u32(COLOR.line_inner),
            0,
            0,
            line
        )
    end
end

-- The striped panel of the Journal. While the window is half clear nothing goes under the map, that would
-- make it darker than the rest: `hole` is its place.
local function panel(x, y, w, h, hole)
    if hole ~= nil and walk.fade < 1 then
        local hx, hy, side = hole[1], hole[2], hole[3]

        for _, one in ipairs({
            { x, y, x + w, hy },
            { x, hy + side, x + w, y + h },
            { x, hy, hx, hy + side },
            { hx + side, hy, x + w, hy + side },
        }) do
            draw:PushClipRect({ one[1], one[2] }, { one[3], one[4] }, true)
            panel(x, y, w, h)
            draw:PopClipRect()
        end
        return
    end

    draw:AddRectFilled({ x, y }, { x + w, y + h }, u32(COLOR.panel, 0.97))

    local light, dark = u32(COLOR.stripe), u32(COLOR.stripe_dark)
    local step = max(4, floor(unit * 0.24))
    local even = true

    for at = y, y + h - 1, step do
        draw:AddRectFilled({ x, at }, { x + w, at + max(1, step * 0.4) }, even and light or dark)
        even = not even
    end
    box(x, y, w, h, COLOR.line, true)
end

-- What is chosen: the golden frame and the arrow of the Journal.
local function chosen_frame(x, y, w, h)
    local thick = max(2, unit * 0.09)
    local cy, shift = y + h / 2, floor(sin(os.clock() * 6) * unit * 0.08 + 0.5)

    draw:AddRect({ x, y }, { x + w, y + h }, u32(COLOR.dark), 2, 0, thick * 2)
    draw:AddRect({ x, y }, { x + w, y + h }, u32(COLOR.cursor), 2, 0, thick)

    for _, one in ipairs({ { 0.95, 0.50, COLOR.dark }, { 0.80, 0.33, COLOR.cursor } }) do
        draw:AddTriangleFilled(
            { x - unit * one[1] + shift, cy - unit * one[2] },
            { x - unit * 0.12 + shift, cy },
            { x - unit * one[1] + shift, cy + unit * one[2] },
            u32(one[3])
        )
    end
end

-- The dot before a line, as in the lists of the Journal.
local function dot(x, y)
    draw:AddCircleFilled({ x, y }, unit * 0.20, u32({ 0.75, 0.90, 1, 1 }), 12)
    draw:AddCircleFilled({ x, y }, unit * 0.15, u32(COLOR.dot), 12)
end

local function put_icon(kind, cx, cy, size, alpha)
    local art = host.icon(kind)
    local half = size / 2

    if art then
        draw:AddImage(
            art.handle,
            { cx - half, cy - half },
            { cx + half, cy + half },
            { 0, 0 },
            { 1, 1 },
            u32({ 1, 1, 1, alpha or 1 })
        )
    else
        draw:AddCircleFilled({ cx, cy }, half * 0.6, u32(COLOR.gold, alpha), 16)
    end
end

-- The numbers of a zone or region, from the right. Returns where they begin.
local function badges(count, right, cy, size)
    for _, one in ipairs({ { 'available', 'available' }, { 'progress', 'progress' }, { 'goal', 'mission_progress' } }) do
        local number = count[one[1]] or 0

        if number > 0 then
            local words = one[1] == 'goal' and '' or tostring(number)
            local w = words ~= '' and measure(words, unit * 0.9) or 0

            right = right - w
            if words ~= '' then text(right, cy - unit * 0.45, words, u32(COLOR.white), unit * 0.9) end

            right = right - size * 0.62
            put_icon(one[2], right, cy, size)
            right = right - size * 0.75
        end
    end
    return right
end

-- A list with a scroll. `rows`: { key, h, draw(x, y, w, on), run }; one without key is only words.
local function draw_list(name, x, y, w, h, rows)
    local total, chosen_y, chosen_h = 0, nil, 0

    for _, row in ipairs(rows) do
        if row.key ~= nil and row.key == focus then
            chosen_y, chosen_h = total, row.h
        end
        total = total + row.h
    end

    local scroll = scrolls[name] or 0
    local mx, my = mouse()

    if mx >= x and mx <= x + w and my >= y and my <= y + h then
        local wheel = imgui.GetIO().MouseWheel or 0

        if wheel ~= 0 then
            scroll = scroll - wheel * unit * 5
            focus_by_pad = false
        end
    end

    if chosen_y ~= nil and (focus_by_pad or board.hover) then
        scroll = min(scroll, chosen_y - unit * 1.6)
        scroll = max(scroll, chosen_y + chosen_h - h + unit * 1.6)
    end

    scroll = max(0, min(scroll, total - h))
    scrolls[name] = scroll
    draw:PushClipRect({ x, y }, { x + w, y + h }, true)

    local marked = nil
    local at = y - scroll
    local clip = { x, y, x + w, y + h }

    for _, row in ipairs(rows) do
        local on = row.key ~= nil and item(row.key, x, at, w, row.h, row.run, name, clip)

        if at + row.h >= y and at <= y + h then
            if on then marked = { x, at + unit * 0.06, w - unit * 0.7, row.h - unit * 0.12 } end
            row.draw(x, at, w - unit * 0.5, on)
        end
        at = at + row.h
    end

    draw:PopClipRect()

    -- Out of the clip of the list, so that its arrow is seen.
    if marked ~= nil and marked[2] + marked[4] > y and marked[2] < y + h then
        draw:PushClipRect({ x - unit * 1.2, y - unit * 0.1 }, { x + w, y + h + unit * 0.1 }, false)
        chosen_frame(marked[1], marked[2], marked[3], marked[4])
        draw:PopClipRect()
    end

    if total > h then
        local size = max(unit, h * h / total)
        local from = y + (h - size) * scroll / (total - h)

        draw:AddRectFilled({ x + w - unit * 0.25, y }, { x + w - unit * 0.1, y + h }, u32(COLOR.stripe_dark))
        draw:AddRectFilled(
            { x + w - unit * 0.3, from },
            { x + w - unit * 0.08, from + size },
            u32(COLOR.grab),
            unit * 0.1
        )
    end
end

local function heading(words, icon_kind)
    return {
        h = unit * 2,
        draw = function(x, y, w)
            local at = x

            if icon_kind then
                put_icon(icon_kind, x + unit * 0.7, y + unit * 1.1, unit * 1.4)
                at = x + unit * 1.7
            end
            text(at, y + unit * 0.6, words, u32(COLOR.gold))
            draw:AddLine({ x, y + unit * 1.85 }, { x + w, y + unit * 1.85 }, u32(COLOR.line, 0.5))
        end,
    }
end

local function note(words)
    return {
        h = unit * 1.6,
        draw = function(x, y, w)
            text(x, y + unit * 0.3, fit(words, w, unit * 0.9, small_font), u32(COLOR.dim), unit * 0.9, small_font)
        end,
    }
end

-- The world.
local function draw_world(x, y, size, list_x, list_w)
    local tab = TABS[view.tab]
    local rows = {}

    if walk.fade == 1 then draw:AddRectFilled({ x, y }, { x + size, y + size }, u32(COLOR.inner)) end

    if tab.file ~= nil then
        local handle = picture(tab.file)

        if handle ~= nil then
            draw:AddImage(handle, { x, y }, { x + size, y + size }, { 0, 0 }, { 1, 1 }, u32({ 1, 1, 1, 1 }))
        end
    end

    local here = host.place()
    local here_tab, here_region = find_region(here and here.zone)

    for _, region in ipairs(tab.regions) do
        local key, count = 'region:' .. region.name, region_counts(region)

        local function run()
            open_region(region)
        end

        rows[#rows + 1] = {
            key = key,
            h = unit * 1.9,
            run = run,
            draw = function(rx, ry, rw, on)
                local free = badges(count, rx + rw - unit * 0.6, ry + unit * 0.95, unit * 1.4)

                dot(rx + unit * 0.55, ry + unit * 0.95)
                text(
                    rx + unit * 1.1,
                    ry + unit * 0.42,
                    fit(region.name, free - rx - unit * 1.5, unit),
                    u32(on and COLOR.pink or COLOR.white)
                )
            end,
        }

        if region.x ~= nil and tab.file ~= nil then
            local px, py = x + region.x * size / 512, y + region.y * size / 512
            local on = focus == key
            local label = unit * (on and 1.12 or 0.92)
            local w, h = measure(region.name, label)
            local total = count.available + count.progress
            local quiet = total == 0 and count.goal == 0

            if here_tab == view.tab and here_region == region then
                local beat = 0.5 + 0.5 * sin(os.clock() * 4)

                draw:AddCircle({ px, py }, unit * (1.1 + 0.35 * beat), u32({ 0.85, 0.20, 0.12, 0.9 }), 32, unit * 0.14)
            end

            if on then
                draw:AddCircleFilled({ px, py }, unit * 2.6, u32({ 1, 0.80, 0.30, 0.35 }), 40)
                draw:AddCircle({ px, py }, unit * 2.6, u32({ 0.55, 0.30, 0.08, 0.9 }), 40, unit * 0.12)
            end

            if count.goal > 0 or count.progress > 0 or count.available > 0 then
                local kind = count.goal > 0 and 'mission_progress' or count.progress > 0 and 'progress' or 'available'

                put_icon(kind, px, py, unit * (on and 2.3 or 1.8))
            else
                draw:AddCircleFilled({ px, py }, unit * 0.32, u32(COLOR.ink), 16)
                draw:AddCircleFilled({ px, py }, unit * 0.18, u32(COLOR.cursor), 16)
            end

            outlined(
                px - w / 2,
                py + unit * (quiet and 0.5 or 1.05),
                region.name,
                u32(COLOR.ink),
                label,
                u32({ 1, 0.95, 0.80, 0.85 })
            )

            item(key, px - max(w, unit * 2.4) / 2, py - unit * 1.2, max(w, unit * 2.4), unit * 2.4 + h, run, nil, nil)
        end
    end

    if tab.file == nil then
        -- These lands are not on any map of the world: the first map of the region chosen.
        local chosen = tab.regions[1]

        for _, region in ipairs(tab.regions) do
            if focus == 'region:' .. region.name then chosen = region end
        end

        for _, zone in ipairs(chosen.zones) do
            local map = mapdata.maps(zone)[1]

            if map ~= nil then
                local handle = picture(map.file)

                if handle ~= nil then
                    draw:AddImage(handle, { x, y }, { x + size, y + size }, { 0, 0 }, { 1, 1 }, u32({ 1, 1, 1, 1 }))
                end
                break
            end
        end
    end

    return rows
end

-- The zones of a region, with the map of the one chosen.
local function draw_region(x, y, size)
    local region, rows = view.region, {}
    local shown = nil

    for index, zone in ipairs(region.zones) do
        local maps = mapdata.maps(zone)
        local key, count = 'zone:' .. zone, counts(zone)
        local here = host.place()

        if #maps > 0 or count.available + count.progress + count.locked + count.repeatable + count.goal > 0 then
            if shown == nil or focus == key then shown = { zone = zone, index = index, map = maps[1] } end

            rows[#rows + 1] = {
                key = key,
                h = unit * 4.4,
                run = function()
                    open_zone(zone)
                end,
                draw = function(rx, ry, rw, on)
                    local side = unit * 3.7
                    local ix, iy = rx + unit * 0.35, ry + unit * 0.35
                    local handle = maps[1] and picture(maps[1].file)

                    draw:AddRectFilled({ ix, iy }, { ix + side, iy + side }, u32(COLOR.inner))

                    if handle then
                        draw:AddImage(
                            handle,
                            { ix, iy },
                            { ix + side, iy + side },
                            { 0.08, 0.08 },
                            { 0.92, 0.92 },
                            u32({ 1, 1, 1, 1 })
                        )
                    end

                    box(ix, iy, side, side)

                    local left = ix + side + unit * 0.7

                    text(
                        left,
                        ry + unit * 0.60,
                        fit(zone_name(zone), rx + rw - left - unit * 0.4, unit * 1.05),
                        u32(on and COLOR.pink or COLOR.white),
                        unit * 1.05
                    )

                    if here ~= nil and here.zone == zone then
                        text(left, ry + unit * 2.5, tx('You are here'), u32(COLOR.gold), unit * 0.9)
                    elseif count.available + count.progress + count.goal == 0 then
                        text(
                            left,
                            ry + unit * 2.5,
                            count.locked > 0 and tx('Only locked ones') or tx('Nothing here'),
                            u32(COLOR.dim),
                            unit * 0.9
                        )
                    end
                    badges(count, rx + rw - unit * 0.5, ry + unit * 2.95, unit * 1.6)
                end,
            }
        end
    end

    if walk.fade == 1 then draw:AddRectFilled({ x, y }, { x + size, y + size }, u32(COLOR.inner)) end

    if shown ~= nil then
        local file = region.plan and region.plan[min(shown.index, #region.plan)] or shown.map and shown.map.file
        local handle = file and picture(file)

        if handle then
            draw:AddImage(handle, { x, y }, { x + size, y + size }, { 0, 0 }, { 1, 1 }, u32({ 1, 1, 1, 1 }))
        end
    end
    return rows
end

local function kind_of(one)
    if one.goal then return 'goal' end

    if one.what == 'mission' then return one.kind == 'mission_locked' and 'locked' or 'mission' end
    return one.kind
end

-- One zone.
local function draw_zone(x, y, size, list_x, list_w)
    local maps, rows = mapdata.maps(view.zone), {}
    local map = maps[min(view.floor, #maps)]
    local here = host.place()
    local inside = here ~= nil and here.zone == view.zone
    local mx, my = mouse()
    local over = mx >= x and mx <= x + size and my >= y and my <= y + size
    local zoom = view.zoom

    if walk.fade == 1 then draw:AddRectFilled({ x, y }, { x + size, y + size }, u32(COLOR.inner)) end

    -- The mark of the list that is chosen stays in sight.
    local chosen = nil

    for index, one in ipairs(board.list) do
        if focus == 'quest:' .. index then chosen = one end
    end

    if focus_by_pad and zoom > 1 and map ~= nil then
        if focus == 'step' then
            local column, row = target_spot(map)

            if column ~= nil then
                center.x, center.y = column, row
            end
        elseif chosen ~= nil and chosen.x ~= nil then
            center.x, center.y = mapdata.to_picture(map, chosen.x, chosen.y)
        elseif inside then
            center.x, center.y = mapdata.to_picture(map, here.x, here.y)
        end
    end

    if over and map ~= nil then
        local wheel = imgui.GetIO().MouseWheel or 0

        if wheel ~= 0 then
            -- The place under the mouse stays under it.
            local half = 256 / zoom
            local wx, wy = center.x - half + (mx - x) / size * half * 2, center.y - half + (my - y) / size * half * 2

            zoom = max(1, min(5, zoom * 1.18 ^ wheel))
            view.zoom = zoom
            half = 256 / zoom
            center.x, center.y = wx + half - (mx - x) / size * half * 2, wy + half - (my - y) / size * half * 2
            focus_by_pad = false
        end

        if imgui.IsMouseClicked(1) then drag = { x = mx, y = my, cx = center.x, cy = center.y } end
    end

    -- The cursor of the stick near an edge pulls the map.
    if pointer.on and over and zoom > 1 then
        local pull = 512 / zoom * 0.55 * pointer.passed
        local fx, fy = (mx - x) / size, (my - y) / size

        center.x = center.x + (fx < 0.08 and -pull or fx > 0.92 and pull or 0)
        center.y = center.y + (fy < 0.08 and -pull or fy > 0.92 and pull or 0)
    end

    if drag ~= nil then
        if imgui.IsMouseDown(1) then
            center.x = drag.cx - (mx - drag.x) / size * 512 / zoom
            center.y = drag.cy - (my - drag.y) / size * 512 / zoom
            focus_by_pad = false
        else
            drag = nil
        end
    end

    local half = 256 / zoom

    center.x, center.y = max(half, min(512 - half, center.x)), max(half, min(512 - half, center.y))

    local left, top, scale = center.x - half, center.y - half, size / (half * 2)

    view.spot = over and { x = left + (mx - x) / scale, y = top + (my - y) / scale } or nil
    local handle = map ~= nil and picture(map.file) or nil

    if handle ~= nil then
        draw:AddImage(
            handle,
            { x, y },
            { x + size, y + size },
            { left / 512, top / 512 },
            { (left + half * 2) / 512, (top + half * 2) / 512 },
            u32({ 1, 1, 1, 1 })
        )
    elseif map == nil then
        local words = tx('The game has no map of this zone')

        text(x + (size - measure(words)) / 2, y + size / 2, words, u32(COLOR.dim))
    end

    board.hover = false
    draw:PushClipRect({ x, y }, { x + size, y + size }, true)

    -- The marks. Several things of one NPC share one, with the most important icon.
    local hovered = nil

    if map ~= nil and map.placed and view.floor == 1 then
        local spots, order = {}, {}

        for index, one in ipairs(board.list) do
            if one.x ~= nil then
                local key = one.npc .. floor(one.x) .. floor(one.y)

                if spots[key] == nil then
                    spots[key] = { list = {}, x = one.x, y = one.y, npc = one.npc, rank = 99 }
                    order[#order + 1] = spots[key]
                end

                local spot = spots[key]

                spot.list[#spot.list + 1] = index

                for rank, kind in ipairs(KINDS) do
                    if kind.key == kind_of(one) and rank < spot.rank then
                        spot.rank, spot.kind, spot.goal = rank, one.kind, one.goal
                    end
                end
            end
        end

        table.sort(order, function(a, b)
            if a.rank ~= b.rank then return a.rank > b.rank end
            return a.y > b.y
        end)

        for _, spot in ipairs(order) do
            local column, row = mapdata.to_picture(map, spot.x, spot.y)
            local px, py = x + (column - left) * scale, y + (row - top) * scale
            local on = false

            for _, index in ipairs(spot.list) do
                on = on or focus == 'quest:' .. index
            end

            local mark = unit * (spot.goal and 2.4 or 1.9) * (on and 1.35 or 1)

            if on or spot.goal then
                local beat = 0.5 + 0.5 * sin(os.clock() * 4)

                draw:AddCircleFilled({ px, py }, mark * (0.62 + 0.08 * beat), u32({ 1, 0.86, 0.42, 0.45 }), 28)
                draw:AddCircle(
                    { px, py },
                    mark * (0.62 + 0.08 * beat),
                    u32({ 0.62, 0.32, 0.06, 0.95 }),
                    28,
                    unit * 0.12
                )
            end

            put_icon(spot.kind, px, py, mark, spot.kind:find('locked') and 0.65 or 1)

            if over and (mx - px) ^ 2 + (my - py) ^ 2 < (mark * 0.55) ^ 2 then
                hovered = { spot = spot, x = px, y = py }
                board.hover = true
            end

            if on and hovered == nil then hovered = { spot = spot, x = px, y = py } end
        end
    end

    -- The step of "Show on map": the square, or a ring around the place.
    local column, row = target_spot(map)

    if column ~= nil then
        local px, py = x + (column - left) * scale, y + (row - top) * scale
        local beat = 0.5 + 0.5 * sin(os.clock() * 4)

        if target.x == nil then
            local side = 16 * scale

            draw:AddRectFilled({ px - side, py - side }, { px + side, py + side }, u32({ 1, 0.80, 0.30, 0.22 }))
            draw:AddRect(
                { px - side, py - side },
                { px + side, py + side },
                u32({ 0.75, 0.30, 0.06, 0.65 + 0.35 * beat }),
                0,
                0,
                unit * 0.18
            )
        else
            local wide = unit * (1.7 + 0.35 * beat)

            draw:AddCircle({ px, py }, wide, u32(COLOR.dark), 36, unit * 0.34)
            draw:AddCircle({ px, py }, wide, u32({ 1, 0.80, 0.30, 1 }), 36, unit * 0.18)
            put_icon(target.what == 'mission' and 'mission_progress' or 'progress', px, py, unit * 2.4)

            if hovered == nil then
                hovered = { spot = { npc = target.name, list = {} }, x = px, y = py }
            end
        end
    end

    -- You.
    if inside and map ~= nil and map.placed and (here.map == nil or here.map.floor == map.floor) then
        local column, row = mapdata.to_picture(map, here.x, here.y)
        local px, py = x + (column - left) * scale, y + (row - top) * scale

        for _, grow in ipairs({ { 1.15, { 0.05, 0.04, 0.10, 0.95 } }, { 0.88, { 1, 0.35, 0.22, 1 } } }) do
            local c, s = cos(here.yaw) * unit * grow[1], sin(here.yaw) * unit * grow[1]

            local function at(dx, dy)
                return { px + dx * c - dy * s, py + dx * s + dy * c }
            end

            draw:AddTriangleFilled(at(0, -1), at(0.75, 0.85), at(0, 0.4), u32(grow[2]))
            draw:AddTriangleFilled(at(0, -1), at(0, 0.4), at(-0.75, 0.85), u32(grow[2]))
        end
    end

    -- The name of the NPC of the mark chosen.
    if hovered ~= nil then
        local words = hovered.spot.npc
        local w, h = measure(words)
        local bx = max(x + unit * 0.3, min(x + size - w - unit * 1.3, hovered.x - w / 2 - unit * 0.5))
        local by = hovered.y + unit * 1.5

        if by + h + unit * 0.8 > y + size then by = hovered.y - unit * 2.9 end

        draw:AddRectFilled({ bx, by }, { bx + w + unit, by + h + unit * 0.5 }, u32(COLOR.panel))
        box(bx, by, w + unit, h + unit * 0.5)
        text(bx + unit * 0.5, by + unit * 0.25, words, u32(COLOR.white))

        if board.hover and not focus_by_pad and hovered.spot.list[1] ~= nil then
            focus = 'quest:' .. hovered.spot.list[1]
            board.reveal = true
        end
    end

    draw:PopClipRect()

    -- The floors.
    if #maps > 1 then
        local at = x + unit * 0.6

        for index in ipairs(maps) do
            local words = tostring(index)
            local side = unit * 1.9
            local on = item('floor:' .. index, at, y + size - unit * 2.5, side, side, function()
                view.floor = index
            end)

            draw:AddRectFilled(
                { at, y + size - unit * 2.5 },
                { at + side, y + size - unit * 0.6 },
                u32(index == view.floor and COLOR.button_on or COLOR.button)
            )
            box(at, y + size - unit * 2.5, side, unit * 1.9, on and COLOR.cursor or COLOR.line)
            text(
                at + (side - measure(words)) / 2,
                y + size - unit * 2.05,
                words,
                u32(index == view.floor and COLOR.gold or COLOR.white)
            )
            at = at + side + unit * 0.3
        end
    end

    -- The list at the right. The step asked for goes first.
    if target ~= nil and target.zone == view.zone then
        local lines, line = {}, ''
        local width = list_w - unit * 1.6

        for word in tostring(target.text or ''):gmatch('%S+') do
            local longer = line == '' and word or line .. ' ' .. word

            if line ~= '' and measure(longer, unit * 0.9, small_font) > width then
                lines[#lines + 1] = line
                longer = word
            end
            line = longer
        end
        lines[#lines + 1] = line

        rows[#rows + 1] = heading(target.near and tx('Current step  (approximate place)') or tx('Current step'), target.what == 'mission' and 'mission_progress' or 'progress')
        rows[#rows + 1] = {
            key = 'step',
            h = unit * (1.9 + #lines * 1.08),
            run = open_target,
            draw = function(rx, ry, rw, on)
                text(
                    rx + unit * 0.5,
                    ry + unit * 0.35,
                    fit(target.title, rw - unit, unit),
                    u32(on and COLOR.pink or COLOR.white)
                )

                for index, words in ipairs(lines) do
                    text(
                        rx + unit * 0.5,
                        ry + unit * (0.45 + index * 1.08),
                        words,
                        u32(COLOR.dim),
                        unit * 0.9,
                        small_font
                    )
                end
            end,
        }
    end

    if board.at < 0 then
        rows[#rows + 1] = note(tx('Waiting for the Journal... (/addon load journal)'))
    else
        for _, kind in ipairs(KINDS) do
            local first = true

            for index, one in ipairs(board.list) do
                if kind_of(one) == kind.key then
                    if first then
                        rows[#rows + 1] = heading(tx(kind.name), kind.icon)
                        first = false
                    end

                    rows[#rows + 1] = {
                        key = 'quest:' .. index,
                        h = unit * 2.6,
                        run = function()
                            if one.id == nil or one.id == '' then return end

                            ask(
                                one.what == 'mission' and ('mission ' .. one.id .. ' ' .. one.name)
                                    or ('quest ' .. one.id)
                            )
                            M.Close()
                        end,
                        draw = function(rx, ry, rw, on)
                            local under = one.npc
                            local tint = on and COLOR.pink or kind.key == 'locked' and COLOR.dim or COLOR.white

                            if one.req ~= '' then under = under .. '   ' .. one.req end

                            put_icon(one.kind, rx + unit * 1.15, ry + unit * 1.3, unit * 1.6)
                            text(rx + unit * 2.3, ry + unit * 0.22, fit(one.name, rw - unit * 2.8, unit), u32(tint))
                            text(
                                rx + unit * 2.3,
                                ry + unit * 1.38,
                                fit(under, rw - unit * 2.8, unit * 0.82, small_font),
                                u32(COLOR.dim),
                                unit * 0.82,
                                small_font
                            )
                        end,
                    }
                end
            end
        end

        if #board.list == 0 then rows[#rows + 1] = note(tx('No mission or quest starts here.')) end
    end

    if #board.exits > 0 then
        rows[#rows + 1] = heading(tx('Exits on foot'))

        for _, zone in ipairs(board.exits) do
            local count = counts(zone)

            rows[#rows + 1] = {
                key = 'exit:' .. zone,
                h = unit * 1.9,
                run = function()
                    open_zone(zone)
                end,
                draw = function(rx, ry, rw, on)
                    local free = badges(count, rx + rw - unit * 0.6, ry + unit * 0.95, unit * 1.4)

                    dot(rx + unit * 0.55, ry + unit * 0.95)
                    text(
                        rx + unit * 1.1,
                        ry + unit * 0.42,
                        fit(zone_name(zone), free - rx - unit * 1.5, unit),
                        u32(on and COLOR.pink or COLOR.white)
                    )
                end,
            }
        end
    end
    return rows
end

-- The buttons, drawn as in the strip of the Journal. Returns its width.
local function glyph(name, x, y, size)
    local cx, cy, r = x + size / 2, y + size / 2, size / 2
    local base, edge, line = u32({ 0.16, 0.15, 0.27, 1 }), u32({ 0.66, 0.66, 0.84, 0.7 }), max(1.5, size * 0.09)
    local a = r * 0.45

    if name == 'cross' or name == 'circle' or name == 'triangle' or name == 'stick' then
        draw:AddCircleFilled({ cx, cy }, r, base, 24)
        draw:AddCircle({ cx, cy }, r, edge, 24, line * 0.6)

        if name == 'cross' then
            draw:AddLine({ cx - a, cy - a }, { cx + a, cy + a }, u32({ 0.55, 0.72, 1.0, 1 }), line)
            draw:AddLine({ cx - a, cy + a }, { cx + a, cy - a }, u32({ 0.55, 0.72, 1.0, 1 }), line)
        elseif name == 'circle' then
            draw:AddCircle({ cx, cy }, a * 1.15, u32({ 1.0, 0.45, 0.45, 1 }), 20, line)
        elseif name == 'stick' then
            local tw = measure('R', size * 0.8)

            text(cx - tw / 2, y + size * 0.08, 'R', u32(COLOR.white), size * 0.8)
        else
            draw:AddTriangle(
                { cx, cy - a * 1.2 },
                { cx + a * 1.15, cy + a * 0.8 },
                { cx - a * 1.15, cy + a * 0.8 },
                u32({ 0.45, 0.90, 0.75, 1 }),
                line
            )
        end
        return size
    end

    if name == 'dpad' then
        local w = r * 0.36

        draw:AddRectFilled({ cx - w, cy - r }, { cx + w, cy + r }, u32(COLOR.white), 2)
        draw:AddRectFilled({ cx - r, cy - w }, { cx + r, cy + w }, u32(COLOR.white), 2)
        return size
    end

    local w = measure(name, size * 0.86)

    draw:AddRectFilled({ x, y + 1 }, { x + w + size * 0.5, y + size - 1 }, base, size * 0.18)
    draw:AddRect({ x, y + 1 }, { x + w + size * 0.5, y + size - 1 }, edge, size * 0.18, 0, line * 0.6)
    text(x + size * 0.25, y + size * 0.05, name, u32(COLOR.white), size * 0.86)
    return w + size * 0.5
end

-- What each button does, in a strip under the window.
local function draw_help(x, y, w, h)
    local list = {
        { 'stick', tx('Cursor') },
        { 'dpad', tx('List') },
        { 'cross', view.page == 'zone' and tx('Open in the Journal') or tx('Open') },
        { 'circle', tx('Back') },
    }

    if view.page == 'zone' then list[#list + 1] = { 'triangle', 'Zoom' } end

    if view.page ~= 'zone' or #mapdata.maps(view.zone) > 1 then
        list[#list + 1] = { 'L1', '' }
        list[#list + 1] = { 'R1', view.page == 'zone' and tx('Floor') or tx('World') }
    end

    list[#list + 1] = { 'Select', tx('Close') }
    panel(x, y, w, h)

    local size = unit * 1.15
    local total = -unit * 1.3

    for _, one in ipairs(list) do
        local bw = one[1]:match('^%u') and measure(one[1], size * 0.86) + size * 0.5 or size

        one.w = bw
        total = total + bw + (one[2] ~= '' and unit * 0.4 + measure(one[2]) + unit * 1.3 or unit * 0.3)
    end

    local at = x + (w - total) / 2

    for _, one in ipairs(list) do
        glyph(one[1], at, y + (h - size) / 2, size)
        at = at + one.w

        if one[2] ~= '' then
            text(at + unit * 0.4, y + (h - unit) / 2 - unit * 0.05, one[2], u32(COLOR.white))
            at = at + unit * 0.4 + measure(one[2]) + unit * 1.3
        else
            at = at + unit * 0.3
        end
    end
end

-- While you walk ----------------------------------------------------------------------------------

local WALK_FADE = 0.5

local function see_walk()
    local now, here = os.clock(), host.place()
    local passed = min(0.05, now - walk.at)

    walk.at = now

    if here ~= nil and here.x ~= nil then
        if walk.x ~= nil and (here.x - walk.x) ^ 2 + (here.y - walk.y) ^ 2 > 1e-6 then walk.moved = now end

        walk.x, walk.y = here.x, here.y
    end

    -- A moment more after each step: the position does not change in every frame.
    local goal = now - walk.moved < 0.2 and WALK_FADE or 1
    local step = passed * 3

    walk.fade = goal < walk.fade and max(goal, walk.fade - step) or min(goal, walk.fade + step)
end

-- The cursor of the right stick --------------------------------------------------------------------

local STICK_DEAD, STICK_FULL = 7000, 32767
local POINTER_PIXELS = 15 -- the arrow of the game and its shadow

-- Whole pixels, as it was drawn: 2 for each one at 1080 lines.
local function pointer_scale()
    return max(1, floor(select(2, screen()) / 600 + 0.5))
end

local function move_pointer(sw, sh)
    local now = os.clock()
    local passed = min(0.05, now - pointer.at)

    pointer.at, pointer.passed = now, passed

    local sx, sy = pointer.sx, pointer.sy
    local far = math.sqrt(sx * sx + sy * sy)

    if far <= STICK_DEAD then return end

    if not pointer.on then
        pointer.on = true

        -- It begins in the middle of the map.
        pointer.x, pointer.y = (view.area[1] + view.area[3]) / 2, (view.area[2] + view.area[4]) / 2
    end

    -- Slow with a light touch, fast to cross the screen.
    local push = min(1, (far - STICK_DEAD) / (STICK_FULL - STICK_DEAD))
    local speed = sh * (0.12 + 1.05 * push * push) * passed

    -- It slows down over something, so that it is easy to stop on it.
    if pointer.over then speed = speed * 0.62 end

    -- All of it stays in the window of the map: what is outside is for the D-pad.
    local area, across = view.area, pointer_scale() * POINTER_PIXELS

    pointer.x = max(area[1] + 1, min(area[3] - across, pointer.x + sx / far * speed))
    pointer.y = max(area[2] + 1, min(area[4] - across, pointer.y - sy / far * speed))
    focus_by_pad = false
end

local function draw_pointer()
    if not pointer.on then return end

    -- Always solid.
    local fade = walk.fade

    walk.fade = 1

    local x, y, scale, art = floor(pointer.x), floor(pointer.y), pointer_scale(), mapdata.cursor()

    if art then
        local frame = art[floor(os.clock() / max(0.05, art.time)) % #art + 1]

        -- A thin shadow, so that the gold does not get lost over the paper of the maps.
        for pass = 1, 2 do
            local off = pass == 1 and scale or 0

            for _, run in ipairs(frame) do
                local rx, ry = x + run[1] * scale + off, y + run[2] * scale + off
                local tint = pass == 1 and u32({ 0.10, 0.05, 0.02, 0.45 }) or u32({ run[4], run[5], run[6], 1 })

                draw:AddRectFilled({ rx, ry }, { rx + run[3] * scale, ry + scale }, tint)
            end
        end
    else
        local s = scale * POINTER_PIXELS

        draw:AddTriangleFilled({ x, y }, { x + s * 0.4, y + s }, { x + s, y + s * 0.4 }, u32(COLOR.ink))
        draw:AddTriangleFilled(
            { x + s * 0.12, y + s * 0.12 },
            { x + s * 0.42, y + s * 0.82 },
            { x + s * 0.82, y + s * 0.42 },
            u32(COLOR.cursor)
        )
    end

    walk.fade = fade
end

-- RX and RY of the pad.
function M.OnStick(x, y)
    pointer.sx, pointer.sy = x, y
end

function M.Draw()
    if not view.open then return end

    local now = os.clock()

    -- XIUI paints over every window: it goes under while the map is open, as it does for the Journal.
    if now - told_at > 0.5 then
        told_at = now
        pcall(function()
            AshitaCore:GetPluginManager():RaiseEvent('ffxi_journal_open', '1', 1)
        end)
    end

    if now - world.asked > 5 then
        world.asked = now
        ask('all')
    end

    if view.page == 'zone' and now - board.asked > 3 then
        board.asked = now
        ask('zone ' .. view.zone)
    end

    if held ~= nil and now >= held.at then
        move(held.button, true)
        held.at = now + 0.10
    end

    clock, loaded_now = clock + 1, false
    last_items, items = items, {}

    local sw, sh = screen()

    imgui.SetNextWindowPos({ 0, 0 })
    imgui.SetNextWindowSize({ sw, sh })
    imgui.PushStyleVar(ImGuiStyleVar_WindowPadding, { 0, 0 })

    local flags = bit.bor(
        ImGuiWindowFlags_NoDecoration,
        ImGuiWindowFlags_NoBackground,
        ImGuiWindowFlags_NoMove,
        ImGuiWindowFlags_NoSavedSettings,
        ImGuiWindowFlags_NoNav
    )

    if imgui.Begin('##journal_world_map', true, flags) then
        draw, unit = imgui.GetWindowDrawList(), sh * 0.0195

        local strip = unit * 1.9
        local h = sh * 0.88
        local w = min(sw * 0.96, h * 1.56)
        local x, y = floor((sw - w) / 2), floor((sh - h - strip) / 2)
        local pad = unit * 0.75
        local head = unit * 5.0
        local size = floor(h - head - pad)

        view.area = { x + pad, y + head, x + pad + size, y + head + size }
        board.hover = false
        see_walk()
        move_pointer(sw, sh)

        draw:AddRectFilled({ 0, 0 }, { sw, sh }, u32(COLOR.shade, walk.fade * 2 - 1))
        panel(x, y, w, h, { x + pad, y + head, size })
        box(x + pad * 0.7, y + pad * 0.7, w - pad * 1.4, head - pad * 1.4)

        -- Where you are looking at.
        local tab = TABS[view.tab]
        local title = view.page == 'zone' and zone_name(view.zone)
            or view.page == 'region' and view.region.name
            or tx(tab.name)
        local path = tx(tab.name)

        if view.page == 'zone' and view.region ~= nil then path = path .. '  >  ' .. view.region.name end

        if view.page == 'world' then path = "Vana'diel" end

        local note_line = view.page == 'zone' and tx('Choose a mission or quest to open it in the Journal.')
            or view.page == 'region' and tx('Choose an area to open its map.')
            or tx('Choose a region.')

        text(x + pad * 1.5, y + pad * 1.15, tx('WORLD MAP'), u32(COLOR.gold))
        text(
            x + pad * 1.5,
            y + pad * 1.15 + unit * 1.12,
            view.page == 'world' and title or path .. '  >  ' .. title,
            u32(COLOR.white)
        )
        text(x + pad * 1.5, y + pad * 1.15 + unit * 2.24, note_line, u32(COLOR.dim))

        -- The tabs.
        if view.page ~= 'zone' then
            local at = x + w - pad * 1.6

            for index = #TABS, 1, -1 do
                local words = tx(TABS[index].name)
                local tw = measure(words, unit * 0.95) + unit * 1.2
                local on = index == view.tab

                at = at - tw

                local ty, th = y + head / 2 - unit * 0.95, unit * 1.9
                local chosen = item('tab:' .. index, at, ty, tw, th, function()
                    turn_page(index - view.tab)
                end)

                draw:AddRectFilled({ at, ty }, { at + tw, ty + th }, u32(on and COLOR.button_on or COLOR.button))
                box(at, ty, tw, th)
                text(at + unit * 0.6, ty + unit * 0.42, words, u32(on and COLOR.gold or COLOR.white), unit * 0.95)

                if chosen then chosen_frame(at, ty, tw, th) end

                at = at - unit * 0.4
            end
        end

        local mx, my = x + pad, y + head
        local lx = mx + size + pad * 2.4
        local lw = x + w - pad * 1.4 - lx
        local rows

        if view.page == 'zone' then
            rows = draw_zone(mx, my, size, lx, lw)
        elseif view.page == 'region' then
            rows = draw_region(mx, my, size)
        else
            rows = draw_world(mx, my, size, lx, lw)
        end

        box(mx, my, size, size, COLOR.line, true)
        box(lx - pad * 1.4, my, lw + pad * 2.1, size)
        draw_list(view.page, lx, my + pad * 0.6, lw, size - pad * 1.2, rows)
        draw_help(x, y + h + unit * 0.12, w, strip)

        draw_pointer()

        -- The first thing chosen on a page.
        if want_focus ~= nil then
            focus, want_focus = want_focus, nil
        elseif focus == nil and #rows > 0 then
            for _, row in ipairs(rows) do
                if row.key ~= nil then
                    focus = row.key
                    break
                end
            end
        end

        -- The mouse, or the cursor of the stick. Moving the mouse takes it back.
        local rx, ry = imgui.GetMousePos()

        if pointer.on and M.real_x ~= nil and (rx ~= M.real_x or ry ~= M.real_y) then pointer.on = false end

        M.real_x, M.real_y = rx, ry

        local px, py = mouse()

        if M.mouse_x ~= px or M.mouse_y ~= py then
            focus_by_pad = false
            M.mouse_x, M.mouse_y = px, py
        end

        if not focus_by_pad or imgui.IsMouseClicked(0) then
            local under = nil

            for _, one in ipairs(items) do
                local clip = one.clip

                if
                    px >= one.x
                    and px <= one.x + one.w
                    and py >= one.y
                    and py <= one.y + one.h
                    and (clip == nil or py >= clip[2] and py <= clip[4])
                then
                    under = one
                end
            end

            pointer.over = under ~= nil or board.hover

            if under ~= nil then focus = under.key end

            local press = pointer.press

            pointer.press = nil

            if press or imgui.IsMouseClicked(0) then
                if under ~= nil then
                    under.run()
                elseif press and board.hover and find_item(focus) ~= nil then
                    find_item(focus).run()
                elseif px < x or px > x + w or py < y or py > y + h then
                    M.Close()
                end
            end
        end
    end

    imgui.End()
    imgui.PopStyleVar()
end

-- Events -----------------------------------------------------------------------------------------

local function split(line)
    local parts = {}

    for part in (line .. '\t'):gmatch('([^\t]*)\t') do
        parts[#parts + 1] = part
    end
    return parts
end

function M.OnMessage(name, data)
    if name == 'all' then
        local zones = {}

        for line in data:gmatch('[^\n]+') do
            local p = split(line)

            if tonumber(p[1]) then
                zones[tonumber(p[1])] = {
                    available = tonumber(p[2]) or 0,
                    progress = tonumber(p[3]) or 0,
                    locked = tonumber(p[4]) or 0,
                    repeatable = tonumber(p[5]) or 0,
                    goal = tonumber(p[6]) or 0,
                }
            end
        end

        world.zones, world.at = zones, os.clock()
    elseif name == 'zone' then
        local zone, exits, list = nil, {}, {}

        for line in data:gmatch('[^\n]+') do
            local p = split(line)

            if zone == nil then
                zone = tonumber(p[1])

                for id in (p[2] or ''):gmatch('%d+') do
                    exits[#exits + 1] = tonumber(id)
                end
            else
                list[#list + 1] = {
                    what = p[1],
                    kind = p[2],
                    id = p[3],
                    x = tonumber(p[4]),
                    y = tonumber(p[5]),
                    goal = p[6] == '1',
                    name = p[7] or '',
                    npc = p[8] or '',
                    req = p[9] or '',
                }
            end
        end

        if zone == view.zone then
            board.zone, board.at, board.list, board.exits = zone, os.clock(), list, exits
        end
    end
end

local HOLD = 0.45

function M.Tick()
    if back_at == nil or os.clock() - back_at < HOLD then return end

    back_at = nil

    -- Held again with a step on the map: the next one of the Tracker.
    ask(view.open and target ~= nil and 'step next' or 'step')
end

-- Select is down and did nothing yet: another button with it cancels the map.
function M.TakeBack()
    local down = back_at ~= nil and not view.open

    if down then back_at = nil end
    return down
end

local back_mine = false -- Select went down here, so its release is ours too

-- True when the button was used here. `taken`: Select belongs to someone else now.
function M.OnButton(e, opens, taken)
    -- Select: a tap opens and closes the map, and held (Tick) it goes to the step you are on.
    if e.button == BUTTON.BACK and opens then
        if e.state ~= 0 then
            back_mine = not taken
            back_at = back_mine and os.clock() or nil
            return back_mine
        end

        local mine = back_mine

        back_mine = false

        if back_at ~= nil then
            back_at = nil
            M.Toggle()
        end
        return mine
    end

    if not view.open then return false end

    -- Start goes to the Journal.
    if e.button == BUTTON.START then
        if e.state ~= 0 then M.Close() end
        return false
    end

    if e.button <= BUTTON.RIGHT then
        if e.state ~= 0 then
            pointer.on = false
            focus_by_pad = true
            move(e.button)
            held = { button = e.button, at = os.clock() + 0.35 }
        elseif held ~= nil and held.button == e.button then
            held = nil
        end
        return true
    end

    if e.state ~= 0 then
        focus_by_pad = not pointer.on

        if e.button == BUTTON.A and pointer.on then
            pointer.press = true
        elseif e.button == BUTTON.A then
            local one = find_item(focus)

            if one ~= nil then one.run() end
        elseif e.button == BUTTON.B then
            back()
        elseif e.button == BUTTON.LB or e.button == BUTTON.RB then
            turn_page(e.button == BUTTON.LB and -1 or 1)
        elseif e.button == BUTTON.Y then
            next_zoom()
        end
    end
    return true
end

function M.Init(functions)
    host = functions

    local folder = tostring(addon.path):gsub('[\\/]+$', '') .. '\\assets\\fonts\\'

    local function load_font(file)
        if not ashita.fs.exists(folder .. file) then return nil end

        local ok, loaded = pcall(imgui.AddFontFromFileTTF, folder .. file, 32)

        return ok and loaded or nil
    end

    font = load_font('CarroisGothicSC-Regular.ttf') or imgui.GetFont()
    small_font = load_font('FiraSans-Regular.ttf') or font
end

function M.Dispose()
    M.Close()
    drop_pictures()
end

return M
