-- Data of the home page of the Journal: what the player is doing now.
--
-- Only data, no drawing (ui.lua draws it). Everything is read through the
-- controller (logic.lua) and protected: a value that cannot be read is nil
-- and the page leaves that line out.

local M = {}

local function safe(fn, ...)
    local ok, a = pcall(fn, ...)

    if ok then return a end
    return nil
end

-- The name of the character, or nil.
local function player_name()
    local name = safe(function()
        return AshitaCore:GetMemoryManager():GetParty():GetMemberName(0)
    end)

    if type(name) == 'string' and name ~= '' then return name end
    return nil
end

-- The name of the main job (for example "Ranger"), or nil. It is the name
-- the game resources give for the job of the character.
local function player_job()
    local id = safe(function()
        return AshitaCore:GetMemoryManager():GetPlayer():GetMainJob()
    end)

    if type(id) ~= 'number' or id < 1 then return nil end

    local name = safe(function()
        return AshitaCore:GetResourceManager():GetString('jobs.names', id)
    end)

    if type(name) == 'string' and name ~= '' then return name end
    return nil
end

-- The monsters of the zone that were never defeated: missing, total. Nil
-- when the zone has no sheets.
local function undiscovered(c, zone_id)
    local monsters = c.monsters

    if zone_id == nil or monsters == nil or monsters.ByZone == nil or monsters.Defeated == nil then
        return nil, nil, nil
    end

    local list = (monsters.ByZone('name') or {})[zone_id]

    if list == nil or #list == 0 then return nil, nil, nil end

    local missing = 0
    local first = {}

    for _, member in ipairs(list) do
        local count = monsters.Defeated(member.name)

        if (tonumber(count) or 0) == 0 then
            missing = missing + 1

            -- Only the first few are kept: the page shows three.
            if #first < 3 then
                first[#first + 1] = {
                    name = tostring(member.name or ''),
                    low = tonumber(member.low) or 0,
                    high = tonumber(member.high) or 0,
                }
            end
        end
    end
    return missing, #list, first
end

-- The camps that suit the level of the character: the standard ones first and
-- then the alternate ones, up to `limit`. Returns level, list; nil when the
-- game gives no level or the table is missing.
local function camps_for_level(c, limit)
    if c.GetPlayerLevel == nil or c.GetCamps == nil then return nil, nil end

    local level = c.GetPlayerLevel()
    local data = c.GetCamps()

    if type(level) ~= 'number' or type(data) ~= 'table' or type(data.brackets) ~= 'table' then return nil, nil end

    level = math.min(level, 75)

    local hide = c.GetCampsHideShadow ~= nil and c.GetCampsHideShadow() == true
    local list = {}

    for _, kind in ipairs({ 'standard', 'alternate' }) do
        for _, bracket in ipairs(data.brackets) do
            for _, camp in ipairs(bracket[kind] or {}) do
                local shadow = tostring(camp.area or ''):find('%(S%)') ~= nil

                if
                    #list < limit
                    and (tonumber(camp.from) or 0) <= level
                    and level <= (tonumber(camp.to) or 0)
                    and not (hide and shadow)
                then
                    list[#list + 1] = camp
                end
            end
        end
    end
    return level, list
end

-- The fame of each nation read so far: { name, level or nil }.
local function fame_rows(c)
    local rows = {}

    if c.GetFameAreas == nil or c.GetFameLevels == nil then return rows end

    local levels = c.GetFameLevels() or {}

    for _, area in ipairs(c.GetFameAreas() or {}) do
        local entry = levels[area.key]
        local level = type(entry) == 'table' and tonumber(entry.level) or nil

        rows[#rows + 1] = { name = area.name, level = level }
    end
    return rows
end

-- Everything the page shows. c is the controller (logic.lua). Each part is
-- read on its own: one that fails leaves its lines out and its message goes
-- to out.errors (the page shows it), instead of emptying the whole page.
function M.Build(c)
    local out = { errors = {} }

    local function try(label, fn)
        local ok, err = pcall(fn)

        if not ok then out.errors[#out.errors + 1] = label .. ': ' .. tostring(err) end
    end

    out.missions_done, out.missions_total = 0, 0
    out.quests_done, out.quests_total = 0, 0
    out.missions, out.quests = {}, {}
    out.fame, out.near, out.pin_names = {}, {}, {}
    out.pin_count = 0

    try('player', function()
        out.name = player_name()
        out.level = c.GetPlayerLevel and c.GetPlayerLevel() or nil
        out.job = player_job()
    end)

    local zone_id

    try('zone', function()
        zone_id = c.GetCurrentZoneId and c.GetCurrentZoneId() or nil
        out.zone = zone_id and c.GetCompassZoneName and c.GetCompassZoneName(zone_id) or nil
    end)

    try('progress', function()
        if c.GetMissionProgress then
            out.missions_done, out.missions_total = c.GetMissionProgress('all')
        end

        if c.GetQuestProgress then
            out.quests_done, out.quests_total = c.GetQuestProgress('all')
        end
    end)

    try('active', function()
        local nation, other = {}, {}

        for _, row in ipairs(c.GetActiveNow and c.GetActiveNow() or {}) do
            if row.kind == 'mission' then
                -- The missions of the three main nations go first: the page
                -- shows two, and one of them is always one of these.
                if row.area == 'sandoria' or row.area == 'bastok' or row.area == 'windurst' then
                    nation[#nation + 1] = row
                else
                    other[#other + 1] = row
                end
            else
                out.quests[#out.quests + 1] = row
            end
        end

        -- First a nation mission, then one of the others; what is left
        -- follows (nations first).
        local first, second = table.remove(nation, 1), table.remove(other, 1)

        for _, row in ipairs({ first or false, second or false }) do
            if row then out.missions[#out.missions + 1] = row end
        end

        for _, list in ipairs({ nation, other }) do
            for _, row in ipairs(list) do
                out.missions[#out.missions + 1] = row
            end
        end
    end)

    -- The quest of the chocobo license, for the section "My Chocobo".
    try('chocobo', function()
        if c.GetQuestByName ~= nil then
            out.chocobo = c.GetQuestByName("Chocobo's Wounds")
            out.chocobo2 = c.GetQuestByName('Chocobo on the Loose!')
        end
    end)

    try('zone_quests', function()
        if c.GetZoneQuests == nil or c.GetCurrentZoneId == nil then return end

        out.zone_quests, out.zone_quests_name = c.GetZoneQuests(c.GetCurrentZoneId())
    end)

    try('fame', function()
        out.fame = fame_rows(c)
    end)
    try('monsters', function()
        out.missing, out.monsters_total, out.missing_list = undiscovered(
            c,
            safe(function()
                return c.monsters.CurrentZone()
            end)
        )
    end)

    try('session', function()
        local kills = c.monsters and c.monsters.session or {}
        local done = c.session or {}

        out.session = {
            kills = kills.kills or 0,
            new_monsters = kills.new or 0,
            missions = done.missions or 0,
            quests = done.quests or 0,
        }
    end)

    try('camps', function()
        out.camps_level, out.camps = camps_for_level(c, 3)
    end)
    return out
end

return M
