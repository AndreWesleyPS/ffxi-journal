-- The controller in every window of the Journal (AndreWesleyPS, 2026-12).
--
-- The list of the Journal keeps the controls that the original addon gave it (ui.lua). This file
-- adds the rest: the home page, the bar, the menus and all the other windows, with the gamepad
-- navigation of ImGui. The Journal has to be open; closed, every button is the game's.
--
--   Start     opens and closes the Journal (with the addon mainmenu loaded, it only closes it)
--   D-pad     moves                      A (Cross)      selects
--   B (Circle) goes back                 Y (Triangle)   the menu of actions, in any window
--   LB / RB   list: Missions / Quests; other windows: a page up or down
--   Right stick  scrolls the text (the camera of the game waits meanwhile)
--
-- A strip under the window on top says what each button does there.
--
-- ui.lua calls Init, OnButton, BeginFrame and EndFrame; see the lines marked "pad".

require('common')
local imgui = require('imgui')
local ffi = require('ffi')

local M = {}

local MAIN = 'JournalWindow'

-- Windows that float over the game while it is played, and the Tracker and alerts: not for the pad.
local SKIP = {
    JournalMini = true,
    JournalCompass = true,
    JournalPinned = true,
    JournalAlert = true,
    JournalZoneBanner = true,
}

local BUTTON = { UP = 0, DOWN = 1, LEFT = 2, RIGHT = 3, START = 4, LB = 8, RB = 9, A = 12, B = 13, X = 14, Y = 15 }

local KEYS = {
    [BUTTON.UP] = ImGuiKey_GamepadDpadUp,
    [BUTTON.DOWN] = ImGuiKey_GamepadDpadDown,
    [BUTTON.LEFT] = ImGuiKey_GamepadDpadLeft,
    [BUTTON.RIGHT] = ImGuiKey_GamepadDpadRight,
    [BUTTON.A] = ImGuiKey_GamepadFaceDown,
}

local CANCEL = ImGuiKey_GamepadFaceRight
local ANY_POPUP = bit.bor(ImGuiPopupFlags_AnyPopupId or 0, ImGuiPopupFlags_AnyPopupLevel or 0)

local api = nil -- functions of ui.lua
local stack = {} -- open windows, the one on top last
local seen, last_seen = {}, {}
local begun = {} -- Begin / End pairs of this frame
local want_focus, want_close = nil, nil
local buttons_mode = false
local used = false -- the pad was the last thing used
local down_keys = {}
local popup_open, was_visible = false, false
local scroll, panes, last_panes = 0, 0, 0
local stick, stick_time = 0, nil -- the right stick up and down, -1 to 1
local glide = 0 -- pixels to scroll in this frame because of it
local steps_scroll, last_steps_scroll = false, false
local real_begin_child = nil
local held = nil -- where the camera was when the scroll began
local turn, turned = 0, false -- the right stick to the sides (M.Turn)
local cursor = nil
local rects = {} -- where each window is
local menu = nil -- { title =, items =, index =, parent = }
local menu_repeat = nil -- { direction =, at = }
local pressed = false -- A went down since the last frame
local want_step = 0 -- frames left to put the cursor on the first objective
local close_all = false
local focus_lost = false -- no window of the Journal had the focus in the last frame
local told, told_at = nil, 0 -- what the other addons were told about the Journal
local virtual = 0 -- texts of this frame that were made reachable
local nav_flag_set = false
local waiting = 0 -- frames with the pad in a window and no cursor yet

-- The home page has two pages side by side, and much of them is only read. There the D-pad does not use the
-- navigation of ImGui, that jumps from one page to the other by the places of the items: it walks the page
-- it is on and scrolls it where there is nothing to choose, and left and right change the page.
local HOME_PAGES = { ['##JournalHomeLeft'] = 1, ['##JournalHomeRight'] = 2 }
local home = {
    on = false,
    active = 2, -- the page the pad is on; 0: the bar over them
    side = 2, -- the last page, for the right stick
    page = nil, -- the one being drawn, and the panes open inside it
    depth = 0,
    count = 0, -- things that can be chosen, in the order they are drawn
    items = {}, -- the ones of this frame, and of the last one
    last = {},
    at = nil, -- which of them has the cursor
    fire = false, -- A was pressed on it: it answers as if clicked in the next frame
    hit = false, -- the item just drawn is the one that answers
    focus = 0, -- frames until A goes to ImGui (the search box, a list of the bar)
    views = {}, -- [page] = { x, y, w, h, scroll, most }
    push = {}, -- [page] = pixels to scroll
    held = nil, -- { button, at }
}

-- A bar of the settings with the cursor on it: left and right change its value.
local bar = {
    now = nil, -- the function of the one drawn in this frame
    step = nil, -- and in the last one: gets -1 or 1
    held = nil, -- { direction, at }
}

-- Left and right between the panes of a window. ImGui stays where it is when nothing is right beside the item,
-- or when the item goes under the scroll bar of its pane: then the nearest one of that side is taken here.
local side = {
    count = 0, -- items of the window on top, in the order they are drawn
    spots = {}, -- the ones seen in this frame, and in the last one: { n, x0, y0, x1, y1, pane x, pane y }
    last = {},
    from = nil, -- { sign, id, x, y, wait }: where left or right was pressed
    jump = nil, -- the item that gets the cursor
}

local function top()
    return stack[#stack]
end

local function remove(id)
    for i = #stack, 1, -1 do
        if stack[i] == id then table.remove(stack, i) end
    end
end

local function raise(id)
    if top() ~= id then
        remove(id)
        stack[#stack + 1] = id
    end
end

local function visible()
    return api ~= nil and api.visible() == true
end

-- The original controls: the list of the main window, with nothing over it.
local function in_list()
    return (top() == nil or top() == MAIN) and menu == nil and not buttons_mode and not popup_open and not api.home()
end

local function send(key, down)
    imgui.GetIO():AddKeyEvent(key, down)
    down_keys[key] = down or nil
end

local function release_all()
    for key in pairs(down_keys) do
        imgui.GetIO():AddKeyEvent(key, false)
    end

    down_keys = {}
end

local function set_nav(on)
    if on == nav_flag_set then return end

    local io = imgui.GetIO()

    if on then
        io.ConfigFlags = bit.bor(io.ConfigFlags, ImGuiConfigFlags_NavEnableGamepad)
        io.BackendFlags = bit.bor(io.BackendFlags, ImGuiBackendFlags_HasGamepad)
    else
        release_all()
        io.ConfigFlags = bit.band(io.ConfigFlags, bit.bnot(ImGuiConfigFlags_NavEnableGamepad))
    end

    nav_flag_set = on
end

-- The menu of actions --------------------------------------------------------------------------

local function open_menu(title, items, parent)
    if #items > 0 then
        release_all()
        menu = { title = title, items = items, index = 1, parent = parent }
        menu_repeat = nil
    end
end

local function menu_move(direction)
    menu.index = (menu.index - 1 + direction) % #menu.items + 1
end

local function menu_run()
    local item = menu.items[menu.index]

    if item.items ~= nil then
        local items = item.items()

        for index, entry in ipairs(items) do
            if entry.on then items.start = index end
        end

        open_menu(item.label, items, menu)

        if menu.items == items then menu.index = items.start or 1 end
        return
    end

    if item.stay then
        item.run()
        item.on = not item.on
        return
    end

    menu = nil
    item.run()
end

local function main_items()
    local items = {}

    if (top() == nil or top() == MAIN) and not api.home() then
        items = api.list_actions({
            objectives = function()
                buttons_mode, waiting, want_step, want_focus = true, 0, 10, MAIN
            end,
        })
    end

    for _, entry in ipairs(api.windows()) do
        items[#items + 1] = entry
    end

    items[#items + 1] = {
        label = api.text('World map'),
        run = function()
            api.close()
            require('map.minimap').OpenWorldMap()
        end,
    }

    items[#items + 1] = {
        label = api.text('Quit'),
        items = function()
            local function command(text)
                return function()
                    AshitaCore:GetChatManager():QueueCommand(1, text)
                end
            end
            return {
                { label = api.text('Cancel'), run = function() end },
                { label = api.text('Log out'), run = command('/logout') },
                { label = api.text('Exit the game'), run = command('/shutdown') },
            }
        end,
    }
    return items
end

-- XIUI paints over every window of ImGui, but it can go under them (libs/drawing.lua): it is told when
-- the Journal opens and closes, and again every second in case it was reloaded.
local function tell(open)
    local now = os.clock()

    if open == told and (not open or now - told_at < 1) then return end

    told, told_at = open, now

    pcall(function()
        AshitaCore:GetPluginManager():RaiseEvent('ffxi_journal_open', open and '1' or '0', 1)
    end)
end

-- The home page ----------------------------------------------------------------------------------

local function home_visible(item)
    local view = home.views[item.page]

    return view == nil or item.y1 > view.y + 2 and item.y0 < view.y + view.h - 2
end

-- The thing with the cursor, when it is seen and on the page of the pad.
local function home_current()
    local item = home.at ~= nil and home.last[home.at] or nil

    return item ~= nil and item.page == home.active and home_visible(item) and item or nil
end

local function home_go(item)
    -- The cursor of this page is kept here and not by ImGui, that in the game does not always give the
    -- focus to what it is told.
    home.at, home.active = item.n, item.page

    if item.page == 0 then return end

    home.side = item.page

    -- Whole on the page, with a little of what is around it.
    local view, room = home.views[item.page], 24

    if view == nil then return end

    if item.y1 + room > view.y + view.h then
        home.push[item.page] = math.min(item.y1 + room - view.y - view.h, item.y0 - view.y)
    elseif item.y0 - room < view.y then
        home.push[item.page] = item.y0 - room - view.y
    end
end

-- The best of the last frame: the lowest number that `score` gives (nil: not that one).
local function home_best(score)
    local best, least = nil, nil

    for _, item in pairs(home.last) do
        local value = item.x1 - item.x0 > 2 and item.y1 - item.y0 > 2 and score(item) or nil

        if value and (least == nil or value < least) then
            best, least = item, value
        end
    end
    return best
end

local function home_enter(page, y)
    home.active, home.side = page, page

    local item = home_best(function(one)
        return one.page == page and home_visible(one) and math.abs((one.y0 + one.y1) / 2 - y)
    end)

    if item ~= nil then home_go(item) end
end

local function home_sideways(button)
    local sign = button == BUTTON.RIGHT and 1 or -1
    local now = home_current()

    if now ~= nil then
        local item = home_best(function(one)
            local away = sign > 0 and one.x0 - now.x1 or now.x0 - one.x1
            local shared = math.min(one.y1, now.y1) - math.max(one.y0, now.y0)

            if one.page ~= now.page or away < -2 or shared < 0.3 * math.min(one.y1 - one.y0, now.y1 - now.y0) then
                return nil
            end
            return away
        end)

        if item ~= nil then
            home_go(item)
            return
        end
    end

    local other = sign > 0 and 2 or 1

    if home.active ~= 0 and home.active ~= other then
        home_enter(other, now ~= nil and (now.y0 + now.y1) / 2 or home.views[other] and home.views[other].y or 0)
    end
end

local function home_vertical(button)
    local sign = button == BUTTON.DOWN and 1 or -1
    local now, view = home_current(), home.views[home.active]
    local item = home_best(function(one)
        if one.page ~= home.active then return nil end

        local middle = (one.y0 + one.y1) / 2

        if now ~= nil then
            if sign > 0 and middle <= now.y1 - 2 or sign < 0 and middle >= now.y0 + 2 then return nil end
            return math.abs(middle - (now.y0 + now.y1) / 2)
                + 0.2 * math.abs((one.x0 + one.x1) - (now.x0 + now.x1)) / 2
        end

        -- After reading: what is seen first from this side.
        return home_visible(one) and sign * middle + 0.001 * one.x0 or nil
    end)

    if view == nil then
        -- From the bar down to the page under it.
        if item ~= nil then
            home_go(item)
        elseif sign > 0 then
            local right = home.views[2]
            local page = now ~= nil and right ~= nil and now.x0 < right.x and 1 or 2

            home_enter(page, home.views[page] and home.views[page].y or 0)
        end
        return
    end

    if item ~= nil then
        local beyond = sign > 0 and item.y1 - (view.y + view.h) or view.y - item.y0

        if beyond < view.h * 0.35 then
            home_go(item)
            return
        end
    end

    -- Only text ahead.
    if sign > 0 and view.scroll < view.most - 1 or sign < 0 and view.scroll > 1 then
        home.push[home.active] = sign * view.h * 0.3
    elseif sign < 0 then
        local x = now ~= nil and now.x0 or view.x
        local bar = home_best(function(one)
            return one.page == 0 and math.abs(one.x0 - x)
        end)

        if bar ~= nil then home_go(bar) end
    end
end

local function home_move(button)
    -- The first press only shows where the cursor is.
    if next(home.last) == nil then
        home.start = true
        return
    end

    if button == BUTTON.LEFT or button == BUTTON.RIGHT then
        home_sideways(button)
    else
        home_vertical(button)
    end
end

-- Input ---------------------------------------------------------------------------------------

-- The addon "mainmenu" opens its menu with Start and says it is there once a second: while it does, Start is
-- only of the Journal when the Journal is open, to close it.
local main_menu_until = 0

ashita.events.register('plugin_event', 'journal_pad_mainmenu', function(e)
    if e.name == 'mainmenu_present' then main_menu_until = os.clock() + 3 end
end)

-- True: the button was used here. False: the original code of ui.lua gets it.
function M.OnButton(e)
    if e.button == BUTTON.START and not visible() and os.clock() < main_menu_until then return false end

    if e.button == BUTTON.START and api ~= nil and api.can_open() then
        if e.state ~= 0 then
            used = true

            if visible() then
                close_all = true
                api.close()
            else
                api.open()
            end

            e.blocked = true
        end
        return true
    end

    if not visible() then return false end

    local key = KEYS[e.button]

    if e.state == 0 then
        if key ~= nil and down_keys[key] then send(key, false) end

        if e.button == BUTTON.B and down_keys[CANCEL] then send(CANCEL, false) end

        menu_repeat = nil
        home.held = nil
        bar.held = nil
        return false
    end

    used = true

    if menu ~= nil then
        if e.button == BUTTON.UP or e.button == BUTTON.DOWN then
            local direction = e.button == BUTTON.UP and -1 or 1
            menu_move(direction)
            menu_repeat = { direction = direction, at = os.clock() + 0.40 }
        elseif e.button == BUTTON.A then
            menu_run()
        elseif e.button == BUTTON.B then
            menu = menu.parent
        elseif e.button == BUTTON.Y then
            menu = nil
        end

        e.blocked = true
        return true
    end

    if e.button == BUTTON.Y and not popup_open then
        open_menu(api.text('Menu'), main_items())
        e.blocked = true
        return true
    end

    if e.button == BUTTON.LB or e.button == BUTTON.RB then
        if top() == nil or top() == MAIN then
            if not popup_open then api.next_mode() end
        else
            scroll = scroll + (e.button == BUTTON.LB and -1 or 1)
        end

        e.blocked = true
        return true
    end

    if in_list() then return false end

    if home.on and not popup_open and e.button <= BUTTON.RIGHT then
        home_move(e.button)
        home.held = { button = e.button, at = os.clock() + 0.40 }
        e.blocked = true
        return true
    end

    -- Nothing when what has the cursor went out of sight while reading.
    if home.on and not popup_open and e.button == BUTTON.A then
        home.fire = home_current() ~= nil
        e.blocked = true
        return true
    end

    if bar.step ~= nil and not popup_open and (e.button == BUTTON.LEFT or e.button == BUTTON.RIGHT) then
        local direction = e.button == BUTTON.LEFT and -1 or 1

        bar.step(direction)
        bar.held = { direction = direction, at = os.clock() + 0.40 }
        e.blocked = true
        return true
    end

    if e.button == BUTTON.A then pressed = true end

    if key ~= nil then
        if (e.button == BUTTON.LEFT or e.button == BUTTON.RIGHT) and cursor ~= nil and not popup_open then
            side.from = {
                sign = e.button == BUTTON.LEFT and -1 or 1,
                id = cursor[5],
                x = cursor[1],
                y = cursor[2],
                pane_x = cursor[7],
                pane_y = cursor[8],
                wait = 4,
            }
        else
            side.from = nil
        end

        send(key, true)
        e.blocked = true
        return true
    end

    if e.button == BUTTON.B then
        if popup_open or imgui.GetIO().WantTextInput then
            send(CANCEL, true)
        elseif top() ~= nil and top() ~= MAIN then
            want_close = top()
        elseif buttons_mode then
            buttons_mode = false
        else
            return false -- the home page: ui.lua closes the Journal
        end

        e.blocked = true
        return true
    end

    if e.button == BUTTON.X then
        e.blocked = true -- X pins the row of the list: not from another window
        return true
    end
    return false
end

-- Drawing -------------------------------------------------------------------------------------

-- The game turns the camera with the same stick: while the text scrolls, the camera keeps its place
-- beside the character. The camera is at +0x50 of the scene; its place at +0x44, what it looks at at +0x50.
local scene = nil

local function hold_camera(on)
    if not on then
        held = nil
        return
    end

    -- The camera of softcam waits too.
    pcall(function() AshitaCore:GetPluginManager():RaiseEvent('camera_hold', '1', 1) end)

    pcall(function()
        local memory = ashita.memory

        if scene == nil then
            local site = memory.find('FFXiMain.dll', 0, 'A1????????8A480984C97514', 0, 0)
            scene = site ~= 0 and memory.read_uint32(site + 1) or 0
        end

        local game = scene ~= 0 and memory.read_uint32(scene) or 0
        local camera = game ~= 0 and memory.read_uint32(game + 0x50) or 0

        if camera == 0 then return end

        local offset = {}

        for i = 0, 2 do
            offset[i] = memory.read_float(camera + 0x44 + i * 4) - memory.read_float(camera + 0x50 + i * 4)

            if offset[i] ~= offset[i] or math.abs(offset[i]) > 60 then return end
        end

        if held == nil then
            held = offset
            return
        end

        for i = 0, 2 do
            memory.write_float(camera + 0x44 + i * 4, memory.read_float(camera + 0x50 + i * 4) + held[i])
        end
    end)
end

function M.OnStick(e)
    local state = e.state

    if state == nil or not visible() then
        stick, turn = 0, 0
        return
    end

    local side_value = ffi.cast('int16_t*', ffi.cast('uint8_t*', state) + 12)[0]

    turn = math.abs(side_value) > 8000 and (side_value - (side_value > 0 and 8000 or -8000)) / 24767 or 0
    turn = math.max(-1, math.min(1, turn))

    local value = ffi.cast('int16_t*', ffi.cast('uint8_t*', state) + 14)[0]

    stick = math.abs(value) > 8000 and (value - (value > 0 and 8000 or -8000)) / 24767 or 0
    stick = math.max(-1, math.min(1, stick))
end

-- The right stick to the sides, for a picture that turns (the 3D model). Asked in every frame it is shown:
-- while it turns, the camera of the game waits.
function M.Turn()
    turned = true
    return turn
end

-- A few frames after left or right: is the cursor still on the same item?
local function side_update()
    side.last, side.spots, side.count, side.jump = side.spots, {}, 0, nil

    local from = side.from

    if from == nil then return end

    from.wait = from.wait - 1

    if from.wait > 0 then return end

    side.from = nil

    if cursor == nil or cursor[5] ~= from.id or cursor[1] ~= from.x or cursor[2] ~= from.y then return end

    local x0, y0, x1, y1 = cursor[1], cursor[2], cursor[3], cursor[4]
    local best, least = nil, nil

    for _, spot in ipairs(side.last) do
        -- Beside it, a little of it may be under the edge of the pane.
        local away = from.sign > 0 and spot[2] - x1 or x0 - spot[4]

        if away > -4 and (spot[6] ~= from.pane_x or spot[7] ~= from.pane_y) then
            local score = away + 3 * math.abs((spot[3] + spot[5]) - (y0 + y1)) / 2

            if least == nil or score < least then
                best, least = spot[1], score
            end
        end
    end

    side.jump = best
end

function M.BeginFrame()
    local now = visible()

    if now and menu == nil and not popup_open then
        side_update()
    else
        side.from, side.jump, side.spots, side.count = nil, nil, {}, 0
    end

    if not now and was_visible then
        buttons_mode, want_focus, want_close, scroll, menu = false, nil, nil, 0, nil
        release_all()
    end

    was_visible = now
    cursor = nil
    tell(now)

    -- A window of another addon came to the front while the pad is in the Journal: back over it.
    if
        now
        and used
        and focus_lost
        and menu == nil
        and not popup_open
        and want_focus == nil
        and not imgui.GetIO().WantTextInput
    then
        want_focus = top()
    end

    focus_lost = now and #stack > 0
    panes = 0
    last_steps_scroll, steps_scroll = steps_scroll, false

    -- The right stick: slow near the middle, fast at the end.
    local clock = os.clock()
    local passed = math.min(0.1, clock - (stick_time or clock))
    stick_time = clock
    glide = 0

    if now and menu == nil and stick ~= 0 then
        used = true
        glide = -stick * math.abs(stick) * api.scaled(1500) * passed
    end

    hold_camera(now and (stick ~= 0 or (turned and turn ~= 0)))
    turned = false
    virtual = 0

    if menu ~= nil and menu_repeat ~= nil and os.clock() >= menu_repeat.at then
        menu_move(menu_repeat.direction)
        menu_repeat.at = os.clock() + 0.09
    end

    home.on = now and menu == nil and (top() == nil or top() == MAIN) and api.home() == true
    home.items, home.count, home.page, home.depth = {}, 0, nil, 0
    home.hit = false

    if home.focus > 0 then
        home.focus = home.focus - 1

        if home.focus == 2 then send(ImGuiKey_GamepadFaceDown, true) end
        if home.focus == 0 then send(ImGuiKey_GamepadFaceDown, false) end
    end

    if home.on and home.held ~= nil and os.clock() >= home.held.at then
        home_move(home.held.button)
        home.held.at = os.clock() + 0.11
    end

    bar.step, bar.now = bar.now, nil

    if not now or menu ~= nil or bar.step == nil then
        bar.step, bar.held = nil, nil
    elseif bar.held ~= nil and os.clock() >= bar.held.at then
        bar.step(bar.held.direction)
        bar.held.at = os.clock() + 0.09
    end

    set_nav(now and used and menu == nil and not in_list())

    -- The mouse takes over: no cursor of the pad until a button is pressed.
    if used and imgui.IsMouseClicked ~= nil and imgui.IsMouseClicked(0) then used = false end
end

local function draw_cursor()
    if not nav_flag_set then return end

    local draw = imgui.GetForegroundDrawList()
    local view = home.on and home.views[home.active] or nil

    -- The page of the home page the pad is on.
    if view ~= nil then
        draw:AddRect(
            { view.x, view.y },
            { view.x + view.w, view.y + view.h },
            imgui.GetColorU32({ 0.95, 0.80, 0.48, 0.75 }),
            2,
            0,
            2
        )
    end

    if cursor == nil or not cursor[6] or home.on and not popup_open and home_current() == nil then return end

    local x0, y0, x1, y1 = cursor[1], cursor[2], cursor[3], cursor[4]
    local gold = imgui.GetColorU32({ 0.95, 0.80, 0.48, 1.0 })
    local dark = imgui.GetColorU32({ 0.05, 0.04, 0.14, 0.9 })
    local cy = (y0 + y1) * 0.5
    local shift = math.floor(math.sin(os.clock() * 6) * 2 + 0.5)

    draw:AddRect({ x0 - 2, y0 - 2 }, { x1 + 2, y1 + 2 }, dark, 2, 0, 4)
    draw:AddRect({ x0 - 2, y0 - 2 }, { x1 + 2, y1 + 2 }, gold, 2, 0, 2)
    draw:AddTriangleFilled({ x0 - 21 + shift, cy - 11 }, { x0 - 3 + shift, cy }, { x0 - 21 + shift, cy + 11 }, dark)
    draw:AddTriangleFilled({ x0 - 18 + shift, cy - 7 }, { x0 - 6 + shift, cy }, { x0 - 18 + shift, cy + 7 }, gold)
end

-- The buttons, drawn: a circle with the sign of the button, a cross for the D-pad, a box for the rest.
local WHITE, DIM, GOLD = { 0.93, 0.93, 0.94, 1 }, { 0.68, 0.69, 0.78, 1 }, { 0.85, 0.70, 0.40, 1 }

local function glyph(draw, name, x, y, size)
    local cx, cy, r = x + size * 0.5, y + size * 0.5, size * 0.5
    local function color(red, green, blue)
        return imgui.GetColorU32({ red, green, blue, 1 })
    end
    local white, base = imgui.GetColorU32(WHITE), color(0.16, 0.15, 0.27)
    local a = r * 0.45

    if name == 'cross' or name == 'circle' or name == 'square' or name == 'triangle' then
        draw:AddCircleFilled({ cx, cy }, r, base, 24)
        draw:AddCircle({ cx, cy }, r, imgui.GetColorU32({ 0.66, 0.66, 0.84, 0.7 }), 24, 1.5)

        if name == 'cross' then
            local c = color(0.55, 0.72, 1.0)
            draw:AddLine({ cx - a, cy - a }, { cx + a, cy + a }, c, 2.5)
            draw:AddLine({ cx - a, cy + a }, { cx + a, cy - a }, c, 2.5)
        elseif name == 'circle' then
            draw:AddCircle({ cx, cy }, a * 1.15, color(1.0, 0.45, 0.45), 20, 2.5)
        elseif name == 'square' then
            draw:AddRect({ cx - a, cy - a }, { cx + a, cy + a }, color(1.0, 0.60, 0.85), 0, 0, 2.5)
        else
            draw:AddTriangle(
                { cx, cy - a * 1.2 },
                { cx + a * 1.15, cy + a * 0.8 },
                { cx - a * 1.15, cy + a * 0.8 },
                color(0.45, 0.90, 0.75),
                2.5
            )
        end
        return size
    end

    if name == 'dpad' or name == 'updown' or name == 'leftright' then
        local w = r * 0.36
        local lit, off = white, color(0.36, 0.35, 0.50)
        draw:AddRectFilled({ cx - w, cy - r }, { cx + w, cy + r }, name == 'leftright' and off or lit, 2)
        draw:AddRectFilled({ cx - r, cy - w }, { cx + r, cy + w }, name == 'updown' and off or lit, 2)

        if name ~= 'leftright' then draw:AddRectFilled({ cx - w, cy - r }, { cx + w, cy + r }, lit, 2) end
        return size
    end

    -- The right stick: a circle with an arrow up and another down.
    if name == 'RS' then
        draw:AddCircleFilled({ cx, cy }, r, base, 24)
        draw:AddCircle({ cx, cy }, r, imgui.GetColorU32({ 0.66, 0.66, 0.84, 0.7 }), 24, 1.5)
        draw:AddCircleFilled({ cx, cy }, r * 0.24, white, 12)

        for _, side in ipairs({ -1, 1 }) do
            draw:AddTriangleFilled(
                { cx - r * 0.3, cy + side * r * 0.42 },
                { cx, cy + side * r * 0.82 },
                { cx + r * 0.3, cy + side * r * 0.42 },
                white
            )
        end
        return size
    end

    -- A box with its name: L1, R1, Start.
    local tw = (imgui.CalcTextSize(name))
    draw:AddRectFilled({ x, y + 1 }, { x + tw + 12, y + size - 1 }, base, 4)
    draw:AddRect({ x, y + 1 }, { x + tw + 12, y + size - 1 }, imgui.GetColorU32({ 0.66, 0.66, 0.84, 0.7 }), 4, 0, 1.5)
    draw:AddText({ x + 6, cy - imgui.GetTextLineHeight() * 0.5 }, white, name)
    return tw + 12
end

local function guide()
    local t = api.text

    if menu ~= nil then
        return { { 'updown', t('Move') }, { 'cross', t('Select') }, { 'circle', t('Back') } }
    elseif in_list() then
        return {
            { 'updown', api.is_mission() and t('Mission') or t('Quest') },
            { 'leftright', t('Region') },
            { 'cross', t('Open') },
            { 'square', t('Pin') },
            { 'triangle', t('Menu') },
            { 'L1', '' },
            { 'R1', t('Missions / Quests') },
            { 'RS', t('Scroll') },
            { 'circle', t('Close') },
        }
    end

    local list = { { 'dpad', t('Move') }, { 'cross', t('Select') }, { 'triangle', t('Menu') } }

    if bar.now ~= nil then table.insert(list, 2, { 'leftright', t('Change') }) end

    if top() ~= nil and top() ~= MAIN or home.on then list[#list + 1] = { 'RS', t('Scroll') } end

    list[#list + 1] = { 'circle', t('Back') }
    return list
end

-- A strip under a window ({ x, y, w, h }) with what each button does: { { button, text } }.
local function draw_strip(rect, entries)
    local draw = imgui.GetForegroundDrawList()
    local line = imgui.GetTextLineHeight()
    local size, gap, pad = line, 7, 12
    local total = 0

    local function width_of(entry)
        local w = entry[1]:match('^%u%d$') and (imgui.CalcTextSize(entry[1])) + 12 or size
        return w + (entry[2] ~= '' and gap + (imgui.CalcTextSize(entry[2])) + 20 or 6)
    end

    for _, entry in ipairs(entries) do
        total = total + width_of(entry)
    end

    total = total - 20 + pad * 2

    local screen = imgui.GetIO().DisplaySize
    local screen_w, screen_h = screen.x or screen[1], screen.y or screen[2]
    local w, h = math.max(total, rect[3]), line + 16
    local x, y = rect[1], rect[2] + rect[4] + 3

    if y + h > screen_h then
        y = rect[2] - h - 3 >= 0 and rect[2] - h - 3 or screen_h - h -- no room under it
    end

    x = math.max(0, math.min(x, screen_w - w))
    api.panel(draw, x, y, w, h)

    local at = x + math.max(pad, (w - total) * 0.5 + pad)

    for _, entry in ipairs(entries) do
        local used_w = glyph(draw, entry[1], at, y + (h - size) * 0.5, size)

        if entry[2] ~= '' then
            draw:AddText({ at + used_w + gap, y + (h - line) * 0.5 }, imgui.GetColorU32(WHITE), entry[2])
        end

        at = at + width_of(entry)
    end
end

local function draw_guide()
    local rect = rects[top() or MAIN]

    if rect ~= nil then draw_strip(rect, guide()) end
end

-- The same strip for the Tracker (pinned.lua).
function M.Strip(rect, entries)
    if api == nil then return end

    local pushed = api.push_font()

    draw_strip(rect, entries)

    if pushed then imgui.PopFont() end
end

local function draw_menu()
    local rect = rects[top() or MAIN]

    if menu == nil or rect == nil then return end

    local draw = imgui.GetForegroundDrawList()
    local line = imgui.GetTextLineHeight()
    local row, pad = line + 8, 14
    local items = menu.items
    local width = (imgui.CalcTextSize(menu.title))

    for _, item in ipairs(items) do
        width =
            math.max(width, (imgui.CalcTextSize(item.label)) + (item.on ~= nil and 70 or 0) + (item.items and 24 or 0))
    end

    local screen = imgui.GetIO().DisplaySize
    local screen_w, screen_h = screen.x or screen[1], screen.y or screen[2]
    local shown = math.max(3, math.min(#items, math.floor((screen_h * 0.86 - pad * 2) / row) - 1))
    local first = math.max(1, math.min(menu.index - math.floor(shown / 2), #items - shown + 1))
    local w, h = width + pad * 2 + 30, (shown + 1) * row + pad * 2
    local x = math.max(0, math.min(rect[1] + 24, screen_w - w))
    local y = math.max(0, math.min(rect[2] + 24, screen_h - h))

    draw:AddRectFilled({ x, y }, { x + w, y + h }, imgui.GetColorU32({ 0.06, 0.05, 0.16, 1 }))
    api.panel(draw, x, y, w, h)
    draw:AddText(
        { x + pad, y + pad },
        imgui.GetColorU32(GOLD),
        menu.title .. (shown < #items and ('  (%d/%d)'):format(menu.index, #items) or '')
    )

    for index = first, math.min(#items, first + shown - 1) do
        local item, ry = items[index], y + pad + row * (index - first + 1)
        local here = index == menu.index

        if here then
            draw:AddRectFilled({ x + 5, ry }, { x + w - 5, ry + row }, imgui.GetColorU32({ 0.24, 0.21, 0.44, 1 }), 2)
            draw:AddTriangleFilled(
                { x + 10, ry + row * 0.5 - 7 },
                { x + 21, ry + row * 0.5 },
                { x + 10, ry + row * 0.5 + 7 },
                imgui.GetColorU32({ 0.80, 0.30, 0.24, 1 })
            )
        end

        draw:AddText({ x + pad + 16, ry + 4 }, imgui.GetColorU32(here and { 1.0, 0.48, 0.68, 1 } or WHITE), item.label)

        local mark = item.items and '>' or item.on ~= nil and (item.on and api.text('On') or api.text('Off')) or nil

        if mark ~= nil then
            draw:AddText(
                { x + w - pad - (imgui.CalcTextSize(mark)), ry + 4 },
                imgui.GetColorU32(item.on and GOLD or DIM),
                mark
            )
        end
    end
end

function M.EndFrame()
    -- Windows that closed leave the stack; the one under them takes the pad.
    local before = top()

    for i = #stack, 1, -1 do
        if not seen[stack[i]] then table.remove(stack, i) end
    end

    if before ~= top() and top() ~= nil and used then want_focus = top() end

    last_seen, seen = seen, {}
    begun = {}
    home.last = home.items
    home.fire, home.hit = false, false

    if home.start and next(home.last) ~= nil then
        home.start = nil
        home_enter(home.side, 0)
    end
    want_close = nil
    close_all = false
    pressed = false
    scroll = 0
    want_step = math.max(0, want_step - 1)
    last_panes = panes

    if ANY_POPUP ~= 0 then popup_open = visible() and imgui.IsPopupOpen('', ANY_POPUP) == true end

    -- A window that just took the pad gets its cursor without a first press.
    if nav_flag_set and cursor == nil and want_step == 0 and next(down_keys) == nil then
        waiting = waiting + 1

        if waiting == 3 then
            if home.on then
                home_enter(home.side, 0)
            else
                send(ImGuiKey_GamepadDpadDown, true)
            end
        end
    elseif waiting >= 3 and waiting < 100 then
        send(ImGuiKey_GamepadDpadDown, false)
        waiting = cursor == nil and 100 or 0
    elseif cursor ~= nil then
        waiting = 0
    end

    if visible() then
        local pushed = api.push_font()

        draw_cursor()
        draw_guide()
        draw_menu()

        if pushed then imgui.PopFont() end
    end
end

-- Wrappers of ImGui (this addon only: each addon has its own Lua) --------------------------------

local function scroll_by(pixels)
    if pixels == 0 or imgui.GetScrollMaxY() <= 0 then return end

    imgui.SetScrollY(math.max(0, math.min(imgui.GetScrollMaxY(), imgui.GetScrollY() + pixels)))
end

-- A window that opens over the Journal goes to its middle, inside it, with room for the strip below.
local ROOMY = {
    JournalGuide = true,
    JournalMonsters = true,
    JournalItems = true,
    JournalNotes = true,
    JournalArtifactArmor = true,
    JournalChat = true,
    JournalZones = true,
}

local function settle(id)
    local main = rects[MAIN]

    if main == nil or not visible() then return end

    local w, h = imgui.GetWindowSize()
    local margin, strip = api.scaled(36), api.scaled(56)
    local screen = imgui.GetIO().DisplaySize
    local main_h = math.min(main[4], (screen.y or screen[2]) - main[2])
    local main_w = math.min(main[3], (screen.x or screen[1]) - main[1])
    local most_w, most_h = main_w - margin * 2, main_h - margin * 2 - strip

    w = math.min(math.max(w, api.scaled(720), most_w * (ROOMY[id] and 0.85 or 0.55)), most_w)
    h = id == 'JournalSettings' and most_h or math.min(h, most_h)

    imgui.SetWindowSize({ w, h })
    imgui.SetWindowPos({
        math.floor(main[1] + (main_w - w) * 0.5),
        math.floor(main[2] + (main_h - strip - h) * 0.5),
    })
end

local function wrap_begin()
    local real_begin, real_end, real_child = imgui.Begin, imgui.End, imgui.BeginChild

    real_begin_child = real_child

    imgui.Begin = function(name, open, ...)
        local id = type(name) == 'string' and name:match('###(%w+)$') or nil

        if id == nil or SKIP[id] then
            begun[#begun + 1] = false
            return real_begin(name, open, ...)
        end

        seen[id] = true
        begun[#begun + 1] = id

        if not last_seen[id] then
            raise(id)
            waiting = 0

            if used then want_focus = id end
        end

        if want_focus == id then
            want_focus = nil
            imgui.SetNextWindowFocus()
        end

        local over = id ~= MAIN and id ~= 'JournalChat' and api.ffxi()
        local result

        if over then
            -- The other windows get a title bar: their name and the X stay put while the text scrolls.
            -- Solid everywhere, the strip of the scroll bar too.
            local base, title = api.solid()

            imgui.PushStyleColor(ImGuiCol_WindowBg, base)
            imgui.PushStyleColor(ImGuiCol_ScrollbarBg, base)
            imgui.PushStyleColor(ImGuiCol_TitleBg, title)
            imgui.PushStyleColor(ImGuiCol_TitleBgActive, title)
            result = real_begin(name, open, bit.band((...) or 0, bit.bnot(ImGuiWindowFlags_NoTitleBar)))
            imgui.PopStyleColor(4)
        else
            result = real_begin(name, open, ...)
        end

        if id ~= MAIN and not last_seen[id] and api.ffxi() then settle(id) end

        if imgui.IsWindowFocused(ImGuiFocusedFlags_RootAndChildWindows) then
            focus_lost = false
            raise(id)
        end

        local x, y = imgui.GetWindowPos()
        local w, h = imgui.GetWindowSize()
        rects[id] = { x, y, w, h }

        if id == top() and id ~= MAIN then scroll_by(scroll * h * 0.6 + glide) end

        -- Every window looks at open[1] after its End to know that it was closed.
        if (want_close == id or close_all and id ~= MAIN) and type(open) == 'table' then
            want_close = nil
            open[1] = false
        end
        return result
    end

    imgui.End = function(...)
        begun[#begun] = nil
        return real_end(...)
    end

    -- LB / RB scroll the text: the pane that has no cursor, or the only pane.
    -- The panes share the cursor of the window (NavFlattened): without it each one would be a box
    -- to enter and leave.
    imgui.BeginChild = function(name, size, child_flags, window_flags)
        local id = begun[#begun]

        if id and ImGuiChildFlags_NavFlattened ~= nil then
            if child_flags == true then
                child_flags = ImGuiChildFlags_Borders
            elseif type(child_flags) ~= 'number' then
                child_flags = 0
            end

            child_flags = bit.bor(child_flags, ImGuiChildFlags_NavFlattened)
        end

        local result = window_flags == nil and real_child(name, size, child_flags)
            or window_flags ~= nil and real_child(name, size, child_flags, window_flags)

        if id and id == top() and id ~= MAIN and imgui.GetScrollMaxY() > 0 then
            panes = panes + 1

            if last_panes < 2 or not imgui.IsWindowFocused(ImGuiFocusedFlags_ChildWindows) then
                scroll_by(scroll * select(2, imgui.GetWindowSize()) * 0.6 + glide)
            end
        elseif id == MAIN and top() == MAIN and glide ~= 0 then
            -- The main window: the objectives, or the details when the objectives fit.
            local text = tostring(name)

            if text:find('Steps') then
                steps_scroll = imgui.GetScrollMaxY() > 0
                scroll_by(glide)
            elseif text:find('Details') and not last_steps_scroll then
                scroll_by(glide)
            end
        end

        local page = id == MAIN and HOME_PAGES[tostring(name)] or nil

        if home.page ~= nil then
            home.depth = home.depth + 1
        elseif page ~= nil then
            home.page = page

            local x, y = imgui.GetWindowPos()
            local w, h = imgui.GetWindowSize()

            home.views[page] =
                { x = x, y = y, w = w, h = h, scroll = imgui.GetScrollY(), most = imgui.GetScrollMaxY() }

            if page == home.side and glide ~= 0 then
                home.active = page
                scroll_by(glide)
            end

            if home.push[page] ~= nil then
                scroll_by(home.push[page])
                home.push[page] = nil
            end
        end
        return result
    end

    local real_end_child = imgui.EndChild

    imgui.EndChild = function(...)
        if home.page ~= nil then
            if home.depth > 0 then
                home.depth = home.depth - 1
            else
                home.page = nil
            end
        end
        return real_end_child(...)
    end
end

-- What answers true to a click.
local CLICKS = { Button = true, SmallButton = true, InvisibleButton = true, ImageButton = true, Selectable = true }

-- ImGui keeps its cursor away from the invisible buttons unless it is told otherwise. Not these two: Circle
-- closes a window already, and the 3D view is only for the mouse.
local NO_STOP = { ['##WindowClose'] = true, ['##MonView3DPick'] = true }

-- Remembers where the item with the cursor is, to draw the cursor over everything.
local function wrap_item(name)
    local real = imgui[name]

    if real == nil then return end

    imgui[name] = function(...)
        if not nav_flag_set then return real(...) end

        -- "Objectives" of the menu: the cursor starts on the first box.
        if want_step > 0 and name == 'Checkbox' and tostring((...)):find('^##step_done_') then
            want_step = 0
            imgui.SetKeyboardFocusHere(0)
        end

        local number = nil

        if home.on and begun[#begun] == MAIN then
            home.count = home.count + 1
            number = home.count

            if home.fire and home.at == number and not CLICKS[name] then
                imgui.SetKeyboardFocusHere(0)
                home.focus = 5
            end
        end

        local a, b, c, d
        local place = nil

        if not home.on and begun[#begun] == top() and not popup_open then
            side.count = side.count + 1
            place = side.count

            if side.jump == place then
                side.jump = nil
                imgui.SetKeyboardFocusHere(0)
            end
        end

        if name == 'InvisibleButton' then
            local id, size, flags = ...

            if not NO_STOP[id] then flags = bit.bor(flags or 0, ImGuiButtonFlags_EnableNav or 0) end

            a = real(id, size, flags or 0)
        else
            a, b, c, d = real(...)
        end

        -- The text boxes would take the keyboard.
        if place ~= nil and not name:find('^Input') and not NO_STOP[(...)] and imgui.IsItemVisible() then
            local x0, y0 = imgui.GetItemRectMin()
            local x1, y1 = imgui.GetItemRectMax()

            local px, py = imgui.GetWindowPos()

            side.spots[#side.spots + 1] = { place, x0, y0, x1, y1, px, py }
        end

        if number ~= nil then
            local x0, y0 = imgui.GetItemRectMin()
            local x1, y1 = imgui.GetItemRectMax()

            home.items[number] = { n = number, page = home.page or 0, x0 = x0, y0 = y0, x1 = x1, y1 = y1 }

            home.hit = home.fire and home.at == number and CLICKS[name] == true

            if home.at == number and (home.page or 0) == home.active and not popup_open then
                cursor = { x0, y0, x1, y1, tostring((...)), imgui.IsItemVisible() }
            end

            if home.hit then a = true end
        end

        if imgui.IsItemFocused() and (number == nil or popup_open) then
            local x0, y0 = imgui.GetItemRectMin()
            local x1, y1 = imgui.GetItemRectMax()
            local px, py = imgui.GetWindowPos()

            cursor = { x0, y0, x1, y1, tostring((...)), imgui.IsItemVisible(), px, py }
        end
        return a, b, c, d
    end
end

-- Many texts of the Journal answer to a click and are no buttons (the items and quests of a sheet, the
-- steps of an armor, the names of the fame...). While the pad is in use each gets an invisible button of
-- its own size over it, so the cursor can go there.
local function wrap_clicks()
    local real_clicked, real_double = imgui.IsItemClicked, imgui.IsMouseDoubleClicked

    imgui.IsItemClicked = function(button)
        if not nav_flag_set or (button ~= nil and button ~= 0) then return real_clicked(button or 0) end

        if imgui.GetItemID() ~= 0 then return real_clicked(0) or home.hit or (pressed and imgui.IsItemFocused()) end

        local x0, y0 = imgui.GetItemRectMin()
        local x1, y1 = imgui.GetItemRectMax()

        if x1 - x0 < 2 or y1 - y0 < 2 then return real_clicked(0) end

        local mouse = real_clicked(0)
        local cx, cy = imgui.GetCursorScreenPos()

        virtual = virtual + 1
        imgui.SetCursorScreenPos({ x0, y0 })
        local hit = imgui.InvisibleButton('##pad_text_' .. virtual, { x1 - x0, y1 - y0 })
        imgui.SetCursorScreenPos({ cx, cy })
        return mouse or (hit and used)
    end

    -- A row that opens with a double click opens with A.
    imgui.IsMouseDoubleClicked = function(button)
        return real_double(button)
            or (button == 0 and nav_flag_set and (home.hit or pressed and imgui.IsItemFocused()))
    end
end

-- Right after a bar is drawn: step gets -1 or 1 when left or right is pressed with the cursor on it.
function M.Bar(step)
    if nav_flag_set and imgui.IsItemFocused() then bar.now = step end
end

-- True between the Begin and the End of a window that is not the main one.
function M.IsSub()
    local id = begun[#begun]

    return id ~= nil and id ~= false and id ~= MAIN
end

-- At the end of the main window: a shade over it while another window has the pad or the mouse.
function M.Dim()
    if top() == nil or top() == MAIN then return end

    local x, y = imgui.GetWindowPos()
    local w, h = imgui.GetWindowSize()

    imgui.SetCursorPos({ 0, 0 })
    imgui.PushStyleColor(ImGuiCol_ChildBg, { 0, 0, 0, 0 })

    if
        real_begin_child('##JournalShade', { w, h }, 0, bit.bor(ImGuiWindowFlags_NoInputs, ImGuiWindowFlags_NoNav or 0))
    then
        imgui
            .GetWindowDrawList()
            :AddRectFilled({ x, y }, { x + w, y + h }, imgui.GetColorU32({ 0.02, 0.01, 0.06, 0.60 }))
    end

    imgui.EndChild()
    imgui.PopStyleColor()
end

function M.Init(functions)
    api = functions
    wrap_begin()
    wrap_clicks()

    for _, name in ipairs({
        'Button',
        'SmallButton',
        'InvisibleButton',
        'ImageButton',
        'Selectable',
        'Checkbox',
        'BeginCombo',
        'InputText',
        'InputTextWithHint',
        'InputTextMultiline',
        'SliderFloat',
        'SliderInt',
        'ColorEdit3',
        'ColorEdit4',
        'CollapsingHeader',
        'TreeNode',
        'TreeNodeEx',
    }) do
        wrap_item(name)
    end
end

function M.Release()
    tell(false)
    set_nav(false)
end

return M
