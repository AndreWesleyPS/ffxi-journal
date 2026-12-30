-- The steps of the missions and quests in progress advance by themselves.
--
-- The steps are free text, so each one is read once to know what finishes it:
--   talk   the event or the words of an NPC that the step names
--   look   the same for a door, a ??? or another thing to examine
--   trade  a trade with an NPC that the step names
--   kill   the defeat of a monster that the step names (as many as it says)
--   have   the items and key items it names are with you
--   go     you are in the zone it names
-- What happens in the game is read from its packets (layouts of LandSandBoat). A step that cannot be read
-- is passed when one after it is done.

local richtext = require('richtext')
local zonematch = require('zonematch')

local M = {}

local VERBS = {}

for act, words in pairs({
    talk = 'speak talk meet',
    look = 'examine check touch click inspect investigate interact',
    trade = 'trade deliver give bring hand',
    kill = 'defeat kill slay fight',
    have = 'obtain get collect receive acquire buy purchase farm gather',
    go = 'travel enter go zone head proceed reach return',
}) do
    for word in words:gmatch('%a+') do
        VERBS[word] = act
    end
end

-- Sentences that tell something and ask for nothing.
local TELLS = {}

for word in ('you your he she they his her this that it its there note like doing the a an'):gmatch('%a+') do
    TELLS[word] = true
end

local NUMBERS = {
    two = 2,
    three = 3,
    four = 4,
    five = 5,
    six = 6,
    seven = 7,
    eight = 8,
    nine = 9,
    ten = 10,
    eleven = 11,
    twelve = 12,
}
local LOOK_AHEAD = 4

local host = nil -- from logic.lua: { items, finish, zone, zone_index, styles, givers, inventory, say }
local read = {} -- [text] = what finishes it
local read_styles = nil
local signals = {}
local kills = {} -- [text] = { [monster] = times }
local talked, event, trade, words = nil, nil, nil, nil
local next_look = 0
local waiting_since = nil

-- Reading a step ---------------------------------------------------------------------------------

local function text_of(step)
    return tostring(type(step) == 'table' and step.text or step or '')
end

-- The number written right before a place of the text: "3 Giant Scales", "the four Ix'zdei".
local function number_before(text, at)
    local before = text:sub(math.max(1, at - 24), at - 1):lower()
    local word = before:match('(%w+)%s+$')
    local other = before:match('(%w+)%s+%w+%s+$')

    for _, one in ipairs({ word or '', other or '' }) do
        local count = tonumber(one) or NUMBERS[one]

        if count ~= nil and count < 100 then return count end
    end
    return 1
end

-- { act, items = { { name, count } }, any, zone, count, optional }; act is nil when the step cannot be read.
function M.Read(text)
    local styles = host.styles()

    if styles ~= read_styles then
        read, read_styles = {}, styles
    end

    if read[text] ~= nil then return read[text] end

    local result = { plain = zonematch.normalize(text) }
    local acts, start, first = {}, 1, true

    for sentence in (text .. ' '):gmatch('.-[%.%!%?:]%s') do
        local lead = sentence:match('^%W*(%a+)')

        lead = lead and lead:lower() or ''

        if first and (lead == 'if' or lead == 'optional') then result.optional = true end

        if not TELLS[lead] or (first and lead ~= 'you') then
            for at, word in sentence:gmatch('()(%a+)') do
                local act = VERBS[word:lower()]

                if act ~= nil then acts[#acts + 1] = { act = act, at = start + at - 1, to = start + #sentence } end
            end
        end

        start, first = start + #sentence, false
    end

    local things, people = {}, {}

    for _, mark in ipairs(richtext.marks(text, styles)) do
        if mark.kind == 'item' then things[#things + 1] = mark end

        if mark.kind == 'npc' then people[#people + 1] = mark end

        if mark.kind == 'monster' then result.monsters = true end
    end

    local plain = ' ' .. text:lower():gsub('[^%w%s]', ' ') .. ' '

    -- "Wait a day, then return": being there already is not enough.
    for _, word in ipairs({ 'wait', 'after', 'once', 'until', 'leave', 'midnight' }) do
        if plain:find(' ' .. word .. ' ', 1, true) then result.moment = true end
    end

    -- The last thing asked is the one that finishes the step.
    for index = #acts, 1, -1 do
        local one = acts[index]
        local rest = text:sub(one.at)

        if one.act == 'have' then
            local items = {}

            for _, mark in ipairs(things) do
                if mark.s > one.at and mark.s < one.to then
                    local after = tonumber(text:match('^s?%s+x(%d+)', mark.e + 1))

                    items[#items + 1] =
                        { name = text:sub(mark.s, mark.e), count = after or number_before(text, mark.s) }
                end
            end

            if #items > 0 then
                result.act, result.items = 'have', items
                result.any = rest:lower():find(' or ', 1, true) ~= nil
                break
            end
        elseif one.act == 'go' then
            local before = false

            for other = 1, index - 1 do
                before = before or acts[other].act ~= 'go'
            end

            -- "Return to Cid in the Metalworks" is to speak with him.
            for _, mark in ipairs(people) do
                if mark.s > one.at and mark.s < one.to and not before then result.act = 'talk' end
            end

            if result.act ~= nil then break end

            local zone = not before and zonematch.find_destination(rest, host.zone_index()) or nil

            if zone ~= nil then
                result.act, result.zone = 'go', zone
                break
            end
        else
            result.act = one.act

            if one.act == 'kill' then
                local digits, noun = rest:match('^%a+%s+(%w+)%s'), nil

                if digits == 'the' then noun = rest:match('^%a+%s+the%s+(%w+)%s') end
                result.count = tonumber(noun or digits) or NUMBERS[(noun or digits or ''):lower()] or 1
            end
            break
        end
    end

    -- "Check the tester to confirm that it has changed to the Red acidity tester": having it is enough.
    local to = text:lower():find('changed to ', 1, true)

    for _, mark in ipairs(to and things or {}) do
        if mark.s >= to + 11 and mark.s <= to + 15 then
            result.act, result.items, result.changed = 'have', { { name = text:sub(mark.s, mark.e), count = 1 } }, true
        end
    end

    read[text] = result
    return result
end

-- What happened ----------------------------------------------------------------------------------

local function names(step, name)
    local wanted = zonematch.normalize(name)

    if wanted == '???' or wanted == '' then
        -- Things without a name of their own: only in the zone of the step, when it says one.
        local here = step.plain:find('???', 1, true) or step.plain:find('blank target', 1, true)

        if not here then return false end

        local zone = zonematch.find_destination(step.plain, host.zone_index())

        return zone == nil or zone == host.zone()
    end

    if #wanted < 3 then return false end

    if step.plain:find('gate guard', 1, true) and host.giver(name) then return true end

    local from = 1

    while true do
        local s, e = step.plain:find(wanted, from, true)

        if s == nil then return false end

        if not step.plain:sub(s - 1, s - 1):find('%w') and not step.plain:sub(e + 1, e + 1):find('^%w') then
            return true
        end

        from = s + 1

        if s == 1 then from = 2 end
    end
end

-- true: enough; false: not enough; nil: the game does not know the names.
local function have(step)
    local known, all = false, true

    for _, item in ipairs(step.items) do
        local status = host.inventory.Status(item.name, item.count)

        if status == 'ok' then
            known = true

            if step.any then return true end
        elseif status ~= nil then
            known, all = true, false
        end
    end

    if not known then return nil end
    return all
end

-- What is true now, with nothing happening.
local function holds(step)
    if step.act == 'have' then return have(step) == true end

    if step.act == 'go' then return not step.moment and step.zone == host.zone() end
    return false
end

local function done_by(step, signal, text)
    if signal.what == 'kill' then
        if step.act ~= 'kill' or not names(step, signal.name) then return false end

        local times = kills[text] or {}

        kills[text] = times
        times[signal.name] = (times[signal.name] or 0) + 1
        return times[signal.name] >= step.count
    end

    if signal.what == 'zone' then return step.act == 'go' and step.zone == signal.zone end

    if signal.what == 'trade' and (step.act == 'trade' or step.act == 'talk') then return names(step, signal.name) end

    if signal.what == 'talk' and (step.act == 'talk' or step.act == 'look') then return names(step, signal.name) end
    return false
end

-- A step that can be left behind when one after it is done.
local function passes(step, signal)
    if step.act == nil or step.optional or step.act == 'go' then return true end

    -- A fight whose monster cannot be told from its text.
    if step.act == 'kill' then return not step.monsters end

    if step.act == 'have' then
        local enough = have(step)

        return enough ~= false or signal.what == 'trade'
    end
    return false
end

-- The step an item is on after a signal (or after nothing, with nil): the number of steps done.
local function advance(item, signal)
    local at = item.at

    if signal ~= nil then
        for index = at, math.min(#item.steps, at + LOOK_AHEAD) do
            local text = text_of(item.steps[index])
            local step = M.Read(text)

            if done_by(step, signal, text) then
                at = index + 1
                break
            end

            if not passes(step, signal) then break end
        end
    end

    -- The game says that it began: the step of the NPC who gives it is done.
    if at == 1 and item.status == 'active' and #item.steps > 0 then
        local step = M.Read(text_of(item.steps[1]))

        if step.act == 'talk' or step.act == 'trade' or step.act == 'look' then
            for _, name in ipairs(item.starters) do
                if names(step, name) then
                    at = 2
                    break
                end
            end
        end
    end

    while at <= #item.steps do
        local step = M.Read(text_of(item.steps[at]))

        if not holds(step) then
            -- A step that asks for nothing the game tells, before an item that has already changed.
            local after = step.act == nil and item.steps[at + 1] and M.Read(text_of(item.steps[at + 1]))

            if not (after and after.changed and holds(after)) then break end
        end

        at = at + 1
    end
    return at - 1
end

local function apply(signal)
    for _, item in ipairs(host.items()) do
        local done = advance(item, signal)

        if done >= item.at then
            for index = item.at, done do
                kills[text_of(item.steps[index])] = nil
            end

            host.finish(item, done)
        end
    end
end

-- The game ---------------------------------------------------------------------------------------

local function u16(data, offset)
    local a, b = data:byte(offset + 1, offset + 2)

    return b and a + b * 256 or nil
end

local function name_of(index)
    if index == nil or index <= 0 or index >= 0x900 then return nil end
    return AshitaCore:GetMemoryManager():GetEntity():GetName(index)
end

-- A moment later: first the game says what changed in the quests and in the bags.
local function signal(what, name, zone)
    if #signals < 16 and (name ~= nil or zone ~= nil) then
        signals[#signals + 1] = { what = what, name = name, zone = zone, at = os.clock() + 1.0 }
    end
end

function M.Kill(name)
    signal('kill', name)
end

function M.Zone(zone)
    signal('zone', nil, zone)
end

function M.OnPacketOut(id, data)
    local now = os.clock()

    if id == 0x01A and u16(data, 0x0A) == 0 then
        local index = u16(data, 0x08)

        talked, words = { index = index, name = name_of(index), at = now }, nil
    elseif id == 0x036 then
        local index = u16(data, 0x3A)

        trade, words = { index = index, name = name_of(index), at = now }, nil
    elseif id == 0x05B or id == 0x05C then
        -- The end of an event, and not one of its choices.
        local index = u16(data, id == 0x05B and 0x0C or 0x1C)
        local mode = id == 0x05B and u16(data, 0x0E) or data:byte(0x1F)

        if mode ~= 0 then return end

        event = nil

        if trade ~= nil and trade.index == index and now - trade.at < 300 then
            signal('trade', trade.name)
        else
            signal('talk', name_of(index) or (talked and talked.index == index and talked.name) or nil)
        end

        trade, talked, words = nil, nil, nil
    end
end

local EVENTS = { [0x032] = 0x08, [0x033] = 0x08, [0x034] = 0x28 }
local WORDS = { [0x036] = 0x08, [0x02A] = 0x18 }

function M.OnPacketIn(id, data)
    if EVENTS[id] ~= nil then
        event, words = u16(data, EVENTS[id]), nil
    elseif WORDS[id] ~= nil and event == nil then
        -- An NPC that answers with words and no event.
        local index, now = u16(data, WORDS[id]), os.clock()

        for what, one in pairs({ trade = trade, talk = talked }) do
            if one.index == index and now - one.at < 5 and (words == nil or what == 'trade') then
                words = { what = what, name = one.name, at = now + 0.8 }
            end
        end
    end
end

function M.Update()
    local now = os.clock()

    if host == nil then return end

    host.inventory.Tick()

    if words ~= nil and now >= words.at then
        signal(words.what, words.name)
        words, talked, trade = nil, nil, nil
    end

    -- The names of the items take some seconds to be read when the addon loads.
    if not host.inventory.Ready() then
        waiting_since = waiting_since or now

        if now - waiting_since < 40 then return end
    end

    if not host.on() then
        signals = {}
        return
    end

    while signals[1] ~= nil and now >= signals[1].at do
        apply(table.remove(signals, 1))
        next_look = 0
    end

    if now >= next_look then
        next_look = now + 2
        apply(nil)
    end
end

-- Another character: what the one before was doing does not count.
function M.Reset()
    signals, kills = {}, {}
    talked, event, trade, words = nil, nil, nil, nil
end

function M.Init(functions)
    host = functions

    if ashita == nil or ashita.events == nil then return end

    ashita.events.register('packet_out', 'journal_autosteps_out', function(e)
        if type(e.data) == 'string' then pcall(M.OnPacketOut, e.id, e.data) end
    end)
    ashita.events.register('packet_in', 'journal_autosteps_in', function(e)
        if type(e.data) == 'string' then pcall(M.OnPacketIn, e.id, e.data) end
    end)
end

return M
