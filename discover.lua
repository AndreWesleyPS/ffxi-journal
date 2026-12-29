-- Alerts of a discovery: the first time the player enters a zone, and a
-- teleport unlocked (the key item of its gate crystal obtained).
--
-- logic.lua tells this module the zone the player is in (OnZone), reads the
-- list of teleports when the alerts are asked for (Take) and keeps what has
-- been seen in the settings file (Import and Export), so an alert is shown
-- only once for each zone and each teleport. announce.lua draws the banner.
--
-- The first time the module runs there is no list of the zones the player
-- has already visited: it starts with the zone he is in, and the teleports
-- he already has. Only what comes later is announced. A zone visited before
-- the module existed is announced once, the first time he comes back to it.

local M = {}

local i18n = require('i18n')

-- Seconds between two readings of the key items, and how many equal
-- readings in a row are needed before one is believed (right after the
-- login the game has not sent the key items yet, and all look missing).
local POLL_EVERY = 2
local POLL_STABLE = 2
-- The list of the teleports of a player who has none yet begins only this
-- long after the first reading, for the game to have sent the key items.
local BASELINE_WAIT = 30

local PENDING_MAX = 6

local seen = {}
local zones_known = false
local owned = {}
local teleports_known = false

local pending = {}
local last_zone = nil
local saver = nil

local on = { zones = true, teleports = true }
local poll = { next = 0, signature = nil, stable = 0, first = nil }

local function changed()
    if saver ~= nil then saver() end
end

local function push(entry)
    if #pending < PENDING_MAX then pending[#pending + 1] = entry end
end

-- Called by logic.lua when the settings are applied: it gives the function
-- that asks for the settings to be saved.
function M.SetSaver(fn)
    saver = fn
end

-- Reads what was saved (config is the table of the settings).
function M.Import(config)
    seen = {}
    owned = {}
    zones_known = false
    teleports_known = false
    pending = {}
    last_zone = nil
    poll = { next = 0, signature = nil, stable = 0, first = nil }

    if type(config) ~= 'table' then return end

    on.zones = config.announce_new_zone ~= false
    on.teleports = config.announce_new_teleport ~= false

    if type(config.discover_zones) == 'table' then
        zones_known = true

        for _, id in ipairs(config.discover_zones) do
            if tonumber(id) ~= nil then seen[math.floor(tonumber(id))] = true end
        end
    end

    if type(config.discover_teleports) == 'table' then
        teleports_known = true

        for _, key in ipairs(config.discover_teleports) do
            if type(key) == 'string' then owned[key] = true end
        end
    end
end

-- Writes what is known into the table of the settings.
function M.Export(config)
    config.announce_new_zone = on.zones
    config.announce_new_teleport = on.teleports

    if zones_known then
        local list = {}

        for id in pairs(seen) do
            list[#list + 1] = id
        end

        table.sort(list)
        config.discover_zones = list
    end

    if teleports_known then
        local list = {}

        for key in pairs(owned) do
            list[#list + 1] = key
        end

        table.sort(list)
        config.discover_teleports = list
    end
end

function M.GetZonesEnabled()
    return on.zones
end

function M.SetZonesEnabled(value)
    on.zones = value == true

    if not on.zones then
        for index = #pending, 1, -1 do
            if pending[index].zone ~= nil then table.remove(pending, index) end
        end
    end

    changed()
end

function M.GetTeleportsEnabled()
    return on.teleports
end

function M.SetTeleportsEnabled(value)
    on.teleports = value == true

    if not on.teleports then
        for index = #pending, 1, -1 do
            if pending[index].teleport ~= nil then table.remove(pending, index) end
        end
    end

    changed()
end

-- True when the player has entered the zone (since this list began).
function M.IsSeen(zone)
    return seen[zone] == true
end

-- The zone the player is in (nil while zoning). Called every time logic.lua
-- looks at the zone.
function M.OnZone(zone)
    if type(zone) ~= 'number' or zone <= 0 or zone == last_zone then return end

    last_zone = zone

    if not zones_known then
        -- No list yet: this zone is where the list begins, with no alert.
        zones_known = true
        seen[zone] = true
        changed()
        return
    end

    if seen[zone] then return end

    seen[zone] = true
    changed()

    if on.zones then push({ zone = zone }) end
end

-- Looks at the teleports (a list of { name, key, owned }, owned being nil
-- while the key items are not read).
local function poll_teleports(get_teleports)
    if get_teleports == nil then return end

    local now = os.clock()

    if now < poll.next then return end

    poll.next = now + POLL_EVERY
    poll.first = poll.first or now

    local ok, list = pcall(get_teleports)

    if not ok or type(list) ~= 'table' then return end

    local have = {}

    for _, entry in ipairs(list) do
        if entry.owned == nil then
            poll.stable = 0
            return
        end

        if entry.owned then have[#have + 1] = entry.key end
    end

    local signature = table.concat(have, '|')

    if signature == poll.signature then
        poll.stable = poll.stable + 1
    else
        poll.signature = signature
        poll.stable = 0
    end

    if poll.stable < POLL_STABLE then return end

    if not teleports_known then
        if now - poll.first < BASELINE_WAIT then return end

        -- No list yet: what the player has now is where the list begins.
        teleports_known = true

        for _, key in ipairs(have) do
            owned[key] = true
        end

        changed()
        return
    end

    for _, entry in ipairs(list) do
        if entry.owned and not owned[entry.key] then
            owned[entry.key] = true
            changed()

            if on.teleports then push({ teleport = entry }) end
        end
    end
end

-- The next alert, or nil. get_teleports and zone_name are functions of
-- logic.lua (the teleports, and the name of a zone from its id).
function M.Take(get_teleports, zone_name)
    poll_teleports(get_teleports)

    local entry = table.remove(pending, 1)

    if entry == nil then return nil end

    local tx = i18n.t

    if entry.zone ~= nil then
        local name = zone_name ~= nil and zone_name(entry.zone) or nil
        return {
            kind = 'quest',
            monster_info = true,
            discover = true,
            sound = 'new_zone',
            title = tx('New Zone!'),
            line1 = name or string.format(tx('Zone #%d'), entry.zone),
            line2 = tx('First visit'),
            ask = false,
        }
    end
    return {
        kind = 'quest',
        monster_info = true,
        discover = true,
        sound = 'new_teleport',
        title = tx('Teleport Unlocked!'),
        line1 = entry.teleport.name,
        line2 = tx('Key item: ') .. entry.teleport.key,
        ask = false,
    }
end

return M
