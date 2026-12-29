-- Tells the minimap and the full map (map/) where the missions and quests are, as lines with tabs:
--   marks  this zone, every second: the zone; then kind, x, y, goal, name, title
--   all    zone, available, in progress, locked, repeatable, steps you are on
--   zone   the zone and its exits; then what, kind, id, x, y, goal, name, npc, requirements
--
-- The map asks with Ask: `all`, `zone <id>`, `quest <id>` or `mission <id> <name>` (to open), and `step` or
-- `step next`: the place of the step you are on.

local minimap = require('map.minimap')
local stepmap = require('stepmap')
local i18n = require('i18n')

local M = {}

local EVERY = 1.0

local api = nil
local next_look = 0

local function clean(text)
    return (tostring(text or ''):gsub('[%c]', ' '))
end

-- What the full map asked, answered in the next frame.
local asked = {}

function M.Ask(question)
    if #asked < 8 then asked[#asked + 1] = question end
end

-- The one chosen in the Tracker, or the next one there; without any, a mission or quest in progress.
local function show_step(logic, following)
    local pins, active = logic.GetPins(), logic.GetPinState().active
    local place = nil

    for away = 0, #pins - 1 do
        local index = (active - 1 + away + (following and 1 or 0)) % #pins + 1

        place = stepmap.Of(logic, pins[index].kind, pins[index])

        if place ~= nil then
            logic.SetPinActive(index)
            break
        end
    end

    if place == nil then
        for _, kind in ipairs({ 'mission', 'quest' }) do
            for _, item in ipairs(logic.GetStepWork()) do
                if place == nil and item.kind == kind then place = stepmap.Of(logic, kind, item) end
            end
        end
    end

    if place == nil then
        print('[Journal] ' .. i18n.t('No step in progress has a place on the map.'))
        return
    end

    local open = logic.GetJournalWindowState().visible == true

    if open then logic.SetJournalVisible(false) end

    minimap.ShowPlace(place, open)
end

local function answer(logic, question)
    local what, rest = question:match('^(%a+)%s*(.*)$')

    if what == 'all' then
        local lines = {}

        for _, row in ipairs(logic.GetWorldBoard()) do
            lines[#lines + 1] = table.concat(row, '\t')
        end
        minimap.OnMessage('all', table.concat(lines, '\n'))
    elseif what == 'zone' and tonumber(rest) then
        local zone = tonumber(rest)
        local lines = { zone .. '\t' .. table.concat(logic.compass.GetExits(zone), ' ') }

        for _, item in ipairs(logic.GetZoneBoard(zone)) do
            lines[#lines + 1] = table.concat({
                item.what,
                item.kind,
                clean(item.id),
                item.x and ('%.2f'):format(item.x) or '-',
                item.y and ('%.2f'):format(item.y) or '-',
                item.goal and '1' or '0',
                clean(item.name),
                clean(item.npc),
                clean(item.req),
            }, '\t')
        end
        minimap.OnMessage('zone', table.concat(lines, '\n'))
    elseif what == 'step' then
        show_step(logic, rest == 'next')
    elseif what == 'quest' then
        logic.OpenQuestSheet(rest)
    elseif what == 'mission' then
        local id, name = rest:match('^(%S+)%s(.+)$')

        if id ~= nil then logic.OpenMissionInJournal(tonumber(id) or id, name) end
    end
end

function M.Update(logic)
    local now = os.clock()

    while #asked > 0 do
        pcall(answer, logic, table.remove(asked, 1))
    end

    if now < next_look then return end

    next_look = now + EVERY

    -- A map without marks is better than a Journal that stops.
    pcall(function()
        api = api or logic.compass.AshitaApi()

        if api == nil then return end

        local marks, zone = logic.GetMapMarks(api)
        local lines = { tostring(zone) }

        for _, mark in ipairs(marks) do
            lines[#lines + 1] = ('%s\t%.2f\t%.2f\t%d\t%s\t%s'):format(
                mark.kind,
                mark.x,
                mark.y,
                mark.goal and 1 or 0,
                clean(mark.name),
                clean(mark.title)
            )
        end

        minimap.OnMessage('marks', table.concat(lines, '\n'))
    end)
end

return M
