-- Where the step of a mission or quest is, for "Show on map".
--
-- A step is only text. In this order: the first NPC it names that has a fixed position; the map square
-- it writes, such as "(D-7)", in the zone written before it; the first zone it names. A step with none of
-- them gets the place of the closest step that has one.

local richtext = require('richtext')
local zonematch = require('zonematch')
local places = require('data.mission_places')
local era = require('data.actors').era

local M = {}

-- Every zone named in the text, { id, s, e }, in the order they are written.
local function zones_in(text, index)
    local low, found, taken = zonematch.normalize(text), {}, {}

    -- The index has the longest names first: "Windurst Waters (S)" before "Windurst Waters".
    for _, zone in ipairs(index or {}) do
        local s, e = low:find(zone.name, 1, true)

        while s ~= nil do
            local free = not taken[s] and not taken[e]

            if
                free
                and not low:sub(s - 1, s - 1):match('%w')
                and not low:sub(e + 1, e + 1):match('%w')
            then
                for at = s, e do
                    taken[at] = true
                end
                found[#found + 1] = { id = zone.id, s = s, e = e }
            end
            s, e = low:find(zone.name, e + 1, true)
        end
    end

    table.sort(found, function(a, b)
        return a.s < b.s
    end)
    return found, low
end

local function has(list, id)
    for _, zone in ipairs(list) do
        if zone.id == id then return true end
    end
    return false
end

-- The zones where people live, of the three eras.
local TOWN = {}

for _, id in ipairs({ 26, 48, 50, 53, 80, 87, 94, 252, 256, 257 }) do
    TOWN[id] = true
end

for id = 230, 250 do
    TOWN[id] = true
end

-- The zones that a text writes, of the ones where a person it names stands: { [zone id] = true }, or nil.
local function written(low, zones, name, entries)
    if low:find(zonematch.normalize(name), 1, true) == nil then return nil end

    local found = nil

    for _, entry in ipairs(entries) do
        if has(zones, entry[1]) then
            found = found or {}
            found[entry[1]] = true
        end
    end
    return found
end

-- Which place of a person the step means. Many people stand in several zones, and some in several eras: the
-- present, the past of Wings of the Goddess and Abyssea. The first of these that decides:
--   1. the zone that the step writes; of several, the one you are in, then the first written
--   2. the zone that another step of the same guide writes for the same person, the ones before it first
--   3. the era of the mission or quest; inside it, the zone you are in, then the one of the quest, then a town
--      (the copies of a person in the wild are there for one scene)
-- Returns the place, and the zones that are as good as it, { [zone id] = true }.
local function choose(name, entries, low, zones, here, home, index, item, step)
    if #entries == 1 then return entries[1], { [entries[1][1]] = true } end

    local sure = written(low, zones, name, entries)
    local first = nil

    if sure ~= nil then
        for _, zone in ipairs(zones) do
            if first == nil and sure[zone.id] then first = zone.id end
        end
        if sure[here] then first = here end
    end

    if sure == nil and item ~= nil then
        for away = 1, #item.steps do
            for _, number in ipairs({ step - away, step + away }) do
                local one = item.steps[number]
                local text = type(one) == 'table' and one.text or one

                if sure == nil and type(text) == 'string' then
                    local there, words = zones_in(text, index)

                    sure = written(words, there, name, entries)
                end
            end

            if sure ~= nil then break end
        end
    end

    local wanted = item ~= nil and item.era or home ~= nil and era(home) or 'present'
    local best, points, only = nil, -1, {}

    local function worth(id)
        return (id == first and 64 or 0)
            + (sure ~= nil and sure[id] and 32 or 0)
            + (era(id) == wanted and 16 or 0)
            + (id == here and 8 or 0)
            + (id == home and 4 or 0)
            + (TOWN[id] and 1 or 0)
    end

    for _, entry in ipairs(entries) do
        local value = worth(entry[1])

        if value > points then
            best, points = entry, value
        end
    end

    for _, entry in ipairs(entries) do
        if worth(entry[1]) == points then only[entry[1]] = true end
    end
    return best, only
end

-- { zone, x, y, height, name } for an NPC, { zone, square } for a map square, { zone } for a zone; or nil.
-- `here`: the zone you are in. `home`: the zone written in the quest. `item`, `step`: where the text is from.
function M.Find(text, here, home, index, styles, compass, item, step)
    text = tostring(text or '')

    if text == '' then return nil end

    local zones, low = zones_in(text, index)
    local people = {}

    for _, mark in ipairs(richtext.marks(text, styles or {})) do
        if mark.kind == 'npc' then
            local name = text:sub(mark.s, mark.e)
            local entries = compass.Positions(name) or {}

            if #entries > 0 then
                local best, only = choose(name, entries, low, zones, here, home, index, item, step)

                people[#people + 1] = {
                    zone = best[1],
                    x = best[2],
                    y = best[3],
                    height = best[4],
                    name = name,
                    only = only,
                }
            end
        end
    end

    local first = people[1]

    -- "any Gate Guard: A, B or C": the one of the zone you are in, or the closest one.
    if #people > 1 and (low:find('%f[%w]any%f[%W]') or low:find(' or ', 1, true)) then
        local targets = {}

        for _, one in ipairs(people) do
            if one.zone == here then return one end
            targets[#targets + 1] = one.zone
        end

        local route = here ~= nil and compass.Route(here, targets) or nil
        local last = route ~= nil and route.path ~= nil and route.path[#route.path] or nil

        for _, one in ipairs(people) do
            if one.zone == last then return one end
        end
    end

    if first ~= nil then return first end

    local at, _, letter, number = low:find('%(([a-p])%-(%d%d?)%)')

    if at ~= nil then
        local zone = nil

        for _, one in ipairs(zones) do
            if zone == nil or one.s < at then zone = one.id end
        end

        zone = zone or home

        if zone ~= nil then return { zone = zone, square = letter:upper() .. '-' .. number } end
    end

    if zones[1] ~= nil then return { zone = zones[1].id } end
    return nil
end

local function point(one)
    return { zone = one[1], x = one[2], y = one[3], height = one[4], name = one[5], square = one.square, via = one.via and point(one.via) }
end

-- Steps with a map square where the zone of the step before is in doubt: left to the zone of the quest.
local DOUBT = {
    ['Dark Puppet'] = { [6] = true, [7] = true },
    ["A Squire's Test II"] = { [4] = true },
    ['The Setting Sun'] = { [3] = true },
    ['Appointment to Jeuno'] = { [9] = true },
    ['The Circle of Time'] = { [8] = true },
    ['Storms of Fate'] = { [3] = true },
    ['One Good Deed?'] = { [3] = true },
    ['Gatherer of Light (I)'] = { [10] = true },
}

-- What data/mission_places.lua has of a step, or nil.
local function known(item, kind, step, here)
    local entry = kind ~= 'quest' and places[item.name] or nil

    if entry == nil then return nil end

    for _, one in ipairs(entry.any or {}) do
        if one[1] == here then return point(one) end
    end

    local text = item.steps[step]
    local one = entry.any and entry.any[1]
        or entry.texts and entry.texts[type(text) == 'table' and text.text or text]
        or entry.steps and entry.steps[step]
        or entry

    -- An entry with only `steps` says nothing of the other steps.
    return one[1] ~= nil and point(one) or nil
end

-- What a pin of the Tracker does not carry: the zone and the NPC of a quest, the era of a mission.
local PAST_AREAS, facts = { wotg = 'past', campaign = 'past', abyssea = 'abyssea' }, nil

local function complete(kind, item)
    if facts == nil then
        facts = { quest = {}, mission = {} }

        for _, list in pairs(require('data.quests').QUESTS or {}) do
            for _, quest in pairs(list) do
                if type(quest) == 'table' and quest.id ~= nil then facts.quest[tostring(quest.id)] = quest end
            end
        end

        for area, list in pairs(require('data.missions').MISSIONS or {}) do
            for _, mission in pairs(list) do
                -- Two names are in more than one line of missions (Magicite, The Last Verse), always of the present.
                local fact = facts.mission[tostring(mission.name)] or { era = PAST_AREAS[area] or 'present', guides = {} }

                fact.guides[#fact.guides + 1] = mission.steps
                facts.mission[tostring(mission.name)] = fact
            end
        end
    end

    local fact = kind == 'quest' and facts.quest[tostring(item.id)] or facts.mission[tostring(item.name)] or {}
    local zone = item.zone or fact.zone

    return {
        id = item.id,
        name = item.name,
        steps = item.steps,
        zone = zone,
        npc = item.npc or fact.npc,
        era = type(zone) == 'string' and era(zone) or fact.era,
    }
end

-- The place of a step. One that does not say where (such as "Return to him for your reward") gets the one of
-- the closest step that does, the ones before it first, and then the NPC of the quest: `near` is true then.
function M.Place(item, step, here, index, styles, compass, kind)
    item = complete(kind, item)

    local given = known(item, kind, step, here)

    if given ~= nil then item.era = era(given.zone) end

    local home = given and given.zone or type(item.zone) == 'string' and zonematch.find_destination(item.zone, index) or nil

    local function at(number)
        local one = item.steps[number]

        if one == nil then return nil end
        return M.Find(type(one) == 'table' and one.text or one, here, home, index, styles, compass, item, number)
    end

    -- The map square of a step that writes one and nothing else, such as "Reach (H-8)", or nil.
    local function bare(number)
        local one = item.steps[number]
        local text = tostring(type(one) == 'table' and one.text or one or '')
        local zones, low = zones_in(text, index)
        local letter, digits = low:match('%(([a-p])%-(%d%d?)%)')

        if letter == nil or #zones > 0 then return nil end

        for _, mark in ipairs(richtext.marks(text, styles or {})) do
            if mark.kind == 'npc' and #(compass.Positions(text:sub(mark.s, mark.e)) or {}) > 0 then return nil end
        end
        return letter:upper() .. '-' .. digits
    end

    local place = at(step)
    local square = given == nil
        and item.steps[step] ~= nil
        and not (DOUBT[item.name] or {})[step]
        and bare(step)
        or nil

    -- It is in the zone where the steps before it took you, which is not always the one of the quest.
    local start = step - 1

    -- "Examine it (I-9) again": where an earlier step had the same square.
    local mine = item.steps[step]

    mine = tostring(type(mine) == 'table' and mine.text or mine)

    for number = square and mine:find('again', 1, true) and step - 1 or 0, 1, -1 do
        local one = item.steps[number]

        if tostring(type(one) == 'table' and one.text or one):find('(' .. square .. ')', 1, true) then
            start = bare(number) and number - 1 or number
            break
        end
    end

    for before = start, square and 1 or start + 1, -1 do
        if not bare(before) then
            local last = known(item, kind, before, here) or at(before)

            if last ~= nil then
                local one = item.steps[before]
                local text = tostring(type(one) == 'table' and one.text or one)
                local zones, low = zones_in(text, index)

                -- "Enter Quicksand Caves from Western Altepa Desert": you are in the first one.
                local into = (low:find('%f[%a]from%f[%A]') or low:find('%f[%a]through%f[%A]')) and #zones > 1

                place = { zone = into and zones[1].id or last.zone, square = square }
                break
            end
        end
    end

    if place ~= nil and place.zone == home and place.x == nil and given ~= nil and given.x ~= nil then place = given end

    if place ~= nil or given ~= nil then return place or given end

    for away = 1, #item.steps do
        place = at(step - away) or at(step + away)

        if place ~= nil then break end
    end

    if place == nil and type(item.npc) == 'string' then
        for name in item.npc:gmatch('[^/]+') do
            name = name:match('^%s*(.-)%s*$')

            local only = compass.InEra(name, item.zone)

            for _, entry in ipairs(compass.Positions(name) or {}) do
                if only ~= nil and not only[entry[1]] then
                    -- The same person in another era.
                elseif place == nil or entry[1] == home and place.zone ~= home then
                    place = { zone = entry[1], x = entry[2], y = entry[3], height = entry[4], name = name }
                end
            end
        end
    end

    if place == nil and home ~= nil then place = { zone = home } end
    if place ~= nil then place.near = true end
    return place
end

-- For compass.StepZones: the zones where `npc` stands that the step with this text means, or nil.
local meant, meant_count = {}, 0

function M.Zones(logic, kind, id, name, text, npc)
    local entries = logic.compass.Positions(npc)

    if entries == nil or #entries < 2 or type(text) ~= 'string' then return nil end

    local index = logic.GetZoneIndex()

    if #index == 0 then return nil end

    local here = logic.GetCurrentZoneId()
    local key = table.concat({ kind, tostring(id), tostring(name), text, npc, tostring(here) }, '|')

    if meant[key] == nil then
        if meant_count > 200 then
            meant, meant_count = {}, 0
        end

        local item = complete(kind, { id = id, name = name, steps = {} })
        local quest, mission = facts.quest[tostring(id)], facts.mission[tostring(name)]
        local step = 1

        for _, steps in ipairs(kind == 'quest' and { quest and quest.steps } or mission and mission.guides or {}) do
            for number, one in ipairs(steps) do
                if (type(one) == 'table' and one.text or one) == text then
                    item.steps, step = steps, number
                end
            end
        end

        local zones, low = zones_in(text, index)
        local given = known(item, kind, step, here)
        local home = given and given.zone
            or type(item.zone) == 'string' and zonematch.find_destination(item.zone, index)
            or nil

        if given ~= nil then item.era = era(given.zone) end

        local _, only = choose(npc, entries, low, zones, here, home, index, item, step)

        meant[key], meant_count = only, meant_count + 1
    end
    return meant[key]
end

-- The place of the step a mission or quest is on, or nil. Asked in every frame, so it is kept.
local kept, count = {}, 0

function M.Of(logic, kind, item)
    if item == nil or type(item.steps) ~= 'table' or #item.steps == 0 then return nil end

    local index = logic.GetZoneIndex()

    if #index == 0 then return nil end

    local step, here = logic.GetCurrentStep(kind, item), logic.GetCurrentZoneId()
    local text = item.steps[step]

    text = type(text) == 'table' and text.text or text
    kind = tostring(kind):lower()

    local key = table.concat({ tostring(here), kind, tostring(item.id), tostring(item.name), step, tostring(text) }, '|')

    if kept[key] == nil then
        if count > 200 then
            kept, count = {}, 0
        end

        local place = M.Place(item, step, here, index, logic.GetStyles(), logic.compass, kind)

        -- A zone without a map: the way to it.
        if place ~= nil and #require('map.mapdata').maps(place.zone) == 0 then place = place.via or place end

        if place ~= nil then
            place.text, place.what, place.id, place.title = text, kind, item.id, item.name
        end

        kept[key], count = place or false, count + 1
    end
    return kept[key] or nil
end

return M
