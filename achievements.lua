-- The achievements of the Journal: families with steps (bronze to mythril),
-- achievement points, the ones closest to be won, and the alerts.
--
-- Nothing about the progress is saved: it is worked out from the kills
-- (monsterrank.lua) and from the missions and quests the game reports (the
-- source that logic.lua gives with SetSource). What is saved, in
-- ach_<name>.lua next to the kills file, is the achievements already seen
-- (with the time they were seen), so each alert comes once.
--
-- The ids of the monster achievements are the ones monsterrank.lua used
-- (d10, nm50, z1...), so what a character already had is not lost: the
-- first time the file is read, the ids of rank_<name>.lua are imported.

local i18n = require('i18n')
local store = require('monsters')
local rank = require('monsterrank')

local M = {}

local tx = i18n.t

-- ------------------------------------------------------------ the numbers
-- The points of an achievement are POINTS_PER_STEP times its place in its
-- family (the first step 10, the second 20...), or `points` when the
-- family has that field.
M.POINTS_PER_STEP = 10

-- The families. stat is a number of the score (see stats) and needs the
-- steps. text has %d for the number; first is the text of a step of 1.
-- single = true: one achievement with the id of the family.
M.FAMILIES = {
    {
        id = 'd',
        cat = 'Monsters',
        stat = 'discovered',
        text = '%d Monsters Discovered',
        first = 'First Monster Discovered',
        needs = { 1, 10, 50, 100, 250, 500, 1000, 2500 },
    },
    {
        id = 'all',
        cat = 'Monsters',
        stat = 'everything',
        single = true,
        text = 'All Monsters Discovered',
        needs = { 1 },
        points = 500,
    },
    {
        id = 'nm',
        cat = 'Monsters',
        stat = 'notorious',
        text = '%d Notorious Monsters',
        first = 'First Notorious Monster',
        needs = { 1, 10, 50, 100, 500 },
    },
    {
        id = 'z',
        cat = 'Monsters',
        stat = 'zones_done',
        text = '%d Zones Completed',
        first = 'First Zone Completed',
        needs = { 1, 10, 50, 100 },
    },
    {
        id = 'r',
        cat = 'Monsters',
        stat = 'regions_done',
        text = '%d Regions Completed',
        first = 'First Region Completed',
        needs = { 1, 5, 10 },
    },
    {
        id = 'k',
        cat = 'Monsters',
        stat = 'kills',
        text = '%d Defeats',
        needs = { 100, 500, 1000, 5000, 10000, 50000 },
    },
    {
        id = 'mb',
        cat = 'Monsters',
        stat = 'medals',
        text = '%d Medals Won',
        first = 'First Medal Won',
        needs = { 1, 10, 50, 100, 500, 1000, 5000 },
    },
    {
        id = 'mp',
        cat = 'Monsters',
        stat = 'platinum_monsters',
        text = '%d Monsters with a Platinum Medal',
        first = 'First Platinum Medal',
        needs = { 1, 10, 50 },
    },
    {
        id = 'my',
        cat = 'Monsters',
        stat = 'mythril_monsters',
        secret = true,
        text = '%d Monsters with a Mythril Medal',
        first = 'First Mythril Medal',
        needs = { 1, 5, 25 },
    },
    {
        id = 'st',
        cat = 'Monsters',
        stat = 'streak_best',
        text = '%d Days in a Row Hunting',
        needs = { 2, 3, 7, 14, 30 },
    },
    { id = 'f', cat = 'Fame', stat = 'fame_best', text = 'Fame Level %d Reached', needs = { 3, 5, 7, 9 } },
    {
        id = 'fa',
        cat = 'Fame',
        stat = 'fame_areas',
        text = '%d Fame Levels Read',
        first = 'First Fame Level Read',
        needs = { 1, 3, 6 },
    },
    {
        id = 'm',
        cat = 'Missions',
        stat = 'missions',
        text = '%d Missions Completed',
        first = 'First Mission Completed',
        needs = { 1, 5, 10, 25, 50, 100, 200 },
    },
    {
        id = 'q',
        cat = 'Quests',
        stat = 'quests',
        text = '%d Quests Completed',
        first = 'First Quest Completed',
        needs = { 1, 5, 10, 25, 50, 100, 200 },
    },
}

M.CATEGORIES = { 'Monsters', 'Missions', 'Quests', 'Fame' }

-- The global rank is the sum of the points of the achievements won (the
-- monsters, the missions, the quests and the fame together). The points
-- each rank needs are here; about 2650 points come from the fixed
-- achievements above and 100 more for each area of missions and each
-- category of quests completed, so Legend asks for roughly three quarters
-- of everything. The names are the Journal's own (not names of the game).
M.RANKS = {
    { name = 'Rookie', points = 0 },
    { name = 'Apprentice', points = 50 },
    { name = 'Scout', points = 150 },
    { name = 'Hunter', points = 300 },
    { name = 'Pathfinder', points = 550 },
    { name = 'Veteran', points = 900 },
    { name = 'Expert', points = 1350 },
    { name = 'Champion', points = 1900 },
    { name = 'Master', points = 2500 },
    { name = 'Grand Master', points = 3100 },
    { name = 'Legend', points = 3800 },
}

-- ----------------------------------------------------------------- source

local source = nil
local extras_cache = nil
local extras_time = -1000

-- source() returns { stats = { missions = n, quests = n },
-- extras = { { id =, cat =, text =, value =, need =, points = } } }.
-- The extras are the achievements that depend on the data of the game, such
-- as every mission of an area completed.
function M.SetSource(fn)
    source = type(fn) == 'function' and fn or nil
    extras_cache = nil
end

local function read_source()
    if source == nil then return {}, {} end

    local now = os.clock()

    if extras_cache == nil or now - extras_time > 2 then
        local ok, result = pcall(source)

        extras_cache = ok and type(result) == 'table' and result or {}
        extras_time = now
    end
    return extras_cache.stats or {}, extras_cache.extras or {}
end

-- ------------------------------------------------------------------- list

local function step_text(family, need)
    if need == 1 and family.first ~= nil then return tx(family.first) end

    if family.text:find('%%d') then return string.format(tx(family.text), need) end
    return tx(family.text)
end

local function medal_of(position, count)
    if count <= 1 then return 3 end
    return math.max(1, math.min(5, math.ceil(position * 5 / count)))
end

-- Every achievement, in order: { id, family, cat, text, done, value, need,
-- points, step, steps, medal, at }.
local function build_list()
    local counts = {}

    for key, value in pairs(rank.Score().counts) do
        counts[key] = value
    end

    counts.streak_best = M.streak_best or 0

    local stats, extras = read_source()

    for key, value in pairs(stats) do
        counts[key] = value
    end

    local list = {}

    for _, family in ipairs(M.FAMILIES) do
        local value = counts[family.stat] or 0

        for position, need in ipairs(family.needs) do
            local done = value >= need
            local hidden = family.secret and not done

            list[#list + 1] = {
                id = family.single and family.id or (family.id .. need),
                family = family.id,
                cat = family.cat,
                text = hidden and tx('Secret achievement') or step_text(family, need),
                secret = hidden or nil,
                done = done,
                value = math.min(value, need),
                need = need,
                points = family.points or (M.POINTS_PER_STEP * position),
                step = position,
                steps = #family.needs,
                medal = medal_of(position, #family.needs),
            }
        end
    end

    for _, item in ipairs(extras) do
        if type(item) == 'table' and item.id ~= nil and (item.need or 0) > 0 then
            local value = item.value or 0

            list[#list + 1] = {
                id = tostring(item.id),
                family = 'x',
                cat = item.cat or 'Missions',
                text = item.text or tostring(item.id),
                done = value >= item.need,
                value = math.min(value, item.need),
                need = item.need,
                points = item.points or 100,
                step = 1,
                steps = 1,
                medal = 4,
            }
        end
    end

    for _, item in ipairs(list) do
        item.at = M.seen_at and M.seen_at[item.id] or nil
    end
    return list
end

local list_cache = nil
local list_cache_time = -1000

-- The list is worked out again at most twice a second (the widget and the
-- profile ask for it every frame); Poll drops it when something is won.
function M.List()
    local now = os.clock()

    if list_cache == nil or now - list_cache_time > 0.5 then
        list_cache = build_list()
        list_cache_time = now
    end
    return list_cache
end

function M.DropCache()
    list_cache = nil
end

-- { points, total, done, count } of a list from List().
function M.Summary(list)
    list = list or M.List()

    local out = { points = 0, total = 0, done = 0, count = #list, by_cat = {} }

    for _, item in ipairs(list) do
        local cat = out.by_cat[item.cat]

        if cat == nil then
            cat = { points = 0, total = 0, done = 0, count = 0 }
            out.by_cat[item.cat] = cat
        end

        out.total = out.total + item.points
        cat.total = cat.total + item.points
        cat.count = cat.count + 1

        if item.done then
            out.points = out.points + item.points
            out.done = out.done + 1
            cat.points = cat.points + item.points
            cat.done = cat.done + 1
        end
    end
    return out
end

-- The global rank: { points, rank, rank_name, base, next_points, next_name,
-- progress, counts (the monster numbers), summary }.
function M.Score(list)
    list = list or M.List()

    local summary = M.Summary(list)
    local points = summary.points
    local index = 1

    for position, entry in ipairs(M.RANKS) do
        if points >= entry.points then index = position end
    end

    local current = M.RANKS[index]
    local following = M.RANKS[index + 1]
    return {
        points = points,
        rank = index,
        rank_name = current.name,
        base = current.points,
        next_points = following and following.points or nil,
        next_name = following and following.name or nil,
        progress = following and (points - current.points) / (following.points - current.points) or 1,
        counts = rank.Score().counts,
        summary = summary,
    }
end

-- The next step of each family, the ones closest first: { item, ... } up to
-- n. The ratio is value / need, so "99 of 100" is first.
function M.Closest(n, list)
    list = list or M.List()

    local best = {}
    local seen = {}

    for _, item in ipairs(list) do
        if not item.done and not item.secret and not seen[item.family .. (item.family == 'x' and item.id or '')] then
            seen[item.family .. (item.family == 'x' and item.id or '')] = true
            best[#best + 1] = item
        end
    end

    table.sort(best, function(a, b)
        local ra, rb = a.value / a.need, b.value / b.need

        if ra ~= rb then return ra > rb end
        return a.id < b.id
    end)

    while #best > (n or 3) do
        best[#best] = nil
    end
    return best
end

-- ------------------------------------------------------- alerts and memory

local alerts = {}
local seen_owner = nil
local seen_version = -1
local last_check = -1000
local rank_seen = nil
M.seen_at = {}
M.streak_best = 0
local streak = { last = nil, count = 0 }

local function ach_file(owner)
    return 'ach_' .. owner .. '.lua'
end

local function save_seen(owner)
    local ids = {}

    for id in pairs(M.seen_at) do
        ids[#ids + 1] = id
    end

    table.sort(ids)

    local parts = { 'return {\n' }

    for _, id in ipairs(ids) do
        parts[#parts + 1] = string.format('  [%q] = %d,\n', id, math.floor(M.seen_at[id] or 0))
    end

    parts[#parts + 1] = string.format(
        '  _last = %q,\n  _count = %d,\n  _best = %d,\n  _rank = %d,\n',
        streak.last or '',
        streak.count or 0,
        M.streak_best or 0,
        rank_seen or 1
    )
    parts[#parts + 1] = '}\n'

    store.WriteData(ach_file(owner), table.concat(parts))
end

-- Called now and then (the alerts of the Journal call it). The first time a
-- character is seen it only learns what is already won (no alerts); after
-- that every new achievement makes one.
function M.Poll()
    local owner = store.KillsOwner()

    if owner == nil then return end

    local version = store.KillsVersion()
    local now = os.clock()

    if owner == seen_owner and version == seen_version and now - last_check < 3 then return end

    last_check = now

    M.DropCache()

    local list = M.List()
    local summary = M.Summary(list)

    if owner ~= seen_owner then
        local saved = store.ReadData(ach_file(owner))

        M.seen_at = {}

        if type(saved) == 'table' then
            for id, time in pairs(saved) do
                if type(id) == 'string' and id:sub(1, 1) ~= '_' then M.seen_at[id] = tonumber(time) or 0 end
            end

            streak.last = type(saved._last) == 'string' and saved._last ~= '' and saved._last or nil
            streak.count = tonumber(saved._count) or 0
            M.streak_best = tonumber(saved._best) or 0
        else
            streak = { last = nil, count = 0 }
            M.streak_best = 0

            -- The first time: the ones the rank file already knew.
            local old = store.ReadData('rank_' .. owner .. '.lua')

            if type(old) == 'table' and type(old.ach) == 'table' then
                for _, id in ipairs(old.ach) do
                    if type(id) == 'string' then M.seen_at[id] = 0 end
                end
            end
        end

        for _, item in ipairs(list) do
            if item.done and M.seen_at[item.id] == nil then M.seen_at[item.id] = 0 end
        end

        seen_owner = owner
        seen_version = version
        alerts = {}
        rank_seen = M.Score(list).rank
        save_seen(owner)
        return
    end

    local kills_changed = version ~= seen_version

    seen_version = version

    local changed = false

    -- A day with a defeat: the streak goes up when it is the day after the
    -- last one, and starts again when more days passed.
    local today = os.date('%Y-%m-%d')

    if kills_changed and streak.last ~= today then
        if streak.last == os.date('%Y-%m-%d', os.time() - 86400) then
            streak.count = streak.count + 1
        else
            streak.count = 1
        end

        streak.last = today
        M.streak_best = math.max(M.streak_best or 0, streak.count)
        changed = true
        list = M.List()
        summary = M.Summary(list)
    end

    for _, item in ipairs(list) do
        if item.done and M.seen_at[item.id] == nil then
            M.seen_at[item.id] = os.time()
            changed = true

            if #alerts < 10 then
                alerts[#alerts + 1] = {
                    kind = 'quest',
                    monster_info = true,
                    title = tx('Achievement Unlocked'),
                    line1 = item.text,
                    line2 = string.format(tx('+%d achievement points (%d total)'), item.points, summary.points),
                    medal = item.medal,
                    points = item.points,
                }
            end
        end
    end

    if changed then
        M.DropCache()
        list = M.List()
    end

    local info = M.Score(list)

    if rank_seen ~= nil and info.rank > rank_seen then
        if #alerts < 10 then
            alerts[#alerts + 1] = {
                kind = 'quest',
                monster_info = true,
                title = tx('Rank Up!'),
                line1 = tx(info.rank_name),
                line2 = string.format(tx('%d points'), info.points),
            }
        end

        changed = true
    end

    if rank_seen ~= info.rank then
        rank_seen = info.rank
        changed = true
    end

    if changed then save_seen(owner) end
end

function M.TakeAlert()
    return table.remove(alerts, 1)
end

return M
