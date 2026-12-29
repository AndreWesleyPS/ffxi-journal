-- Styled place names in step text.
--
--   bold    : zones of the game (names read from the game resources)
--   italic  : other places such as rooms and buildings (data/places.lua)
--   olive   : characters and NPCs (data/actors.lua), same font, new color
--   red     : monsters (data/monsters.lua), same font, light red
--   yellow  : objects and items (data/items.lua), same font, soft yellow
--
-- The text fonts (Fira Sans Regular, Bold and Italic) are loaded by ui.lua
-- and handed over with set_fonts. A bold or italic font is wider or
-- narrower than the regular one, so every piece of a line is measured
-- with its own font before wrapping.
--
-- If a font is missing there is a fallback: bold is faked by drawing the
-- name a second time one pixel to the right, and italic becomes a tinted
-- color.
--
-- The first half of this file is pure (find the names, wrap the text) so
-- it can be tested outside the game. The second half draws.

local M = {}

local BOLD_OFFSET = 1.0

local function is_word_char(ch)
    return ch ~= '' and ch:match('%w') ~= nil
end

-- Lowercased copy of the text without apostrophes, with [S] written as
-- (S) and whitespace collapsed (the same rules zonematch uses), plus a
-- map from each position back to the original text.
local function normalize_with_map(text)
    local out = {}
    local map = {}
    local n = 0
    local last_space = false
    local i = 1
    local length = #text

    while i <= length do
        local c = text:sub(i, i)
        local skip = 0

        if c == "'" or c == '`' then
            skip = 1
        elseif c == '\226' and text:sub(i, i + 2) == '\226\128\153' then
            skip = 3
        end

        if skip > 0 then
            i = i + skip
        else
            if c == '[' then
                c = '('
            elseif c == ']' then
                c = ')'
            end

            if c:match('%s') then
                if not last_space and n > 0 then
                    n = n + 1
                    out[n] = ' '
                    map[n] = i
                end

                last_space = true
            else
                n = n + 1
                out[n] = c:lower()
                map[n] = i
                last_space = false
            end

            i = i + 1
        end
    end
    return table.concat(out), map
end

-- Names from index found in the text, as { s = first, e = last } in the
-- original text. Where two names start at the same place the longer one
-- wins, so "Windurst Waters (S)" is not cut down to "Windurst Waters".
function M.spans(text, index)
    text = tostring(text or '')

    if text == '' or index == nil or #index == 0 then return {} end

    local haystack, map = normalize_with_map(text)
    local found = {}

    for _, zone in ipairs(index) do
        local from = 1

        while true do
            local s, e = haystack:find(zone.name, from, true)

            if s == nil then break end

            local before = s > 1 and haystack:sub(s - 1, s - 1) or ''
            local after = haystack:sub(e + 1, e + 1)

            -- Names start with a capital letter in the text, so an
            -- ordinary word is never taken for one.
            local first = text:sub(map[s], map[s])

            if not is_word_char(before) and not is_word_char(after) and first:match('%u') ~= nil then
                found[#found + 1] = { s = s, e = e, length = e - s + 1 }
            end

            from = s + 1
        end
    end

    table.sort(found, function(a, b)
        if a.s ~= b.s then return a.s < b.s end
        return a.length > b.length
    end)

    local result = {}
    local last_end = 0

    for _, item in ipairs(found) do
        if item.s > last_end then
            result[#result + 1] = { s = map[item.s], e = map[item.e] }
            last_end = item.e
        end
    end
    return result
end

-- All styled ranges in the text. styles is a list in priority order,
-- each { index = <name index>, kind = 'bold' | 'italic' | 'monster' |
-- 'npc' | 'item' }. Where two names overlap the one that starts first
-- wins, then the longer one, then the one earlier in the list, so
-- "Cid's Lab" (a place) beats "Cid" (a person) and "Cipher: Balamor" (an
-- item) beats "Balamor" (a monster).
function M.marks(text, styles)
    local candidates = {}

    for priority, style in ipairs(styles or {}) do
        for _, span in ipairs(M.spans(text, style.index)) do
            candidates[#candidates + 1] =
                { s = span.s, e = span.e, kind = style.kind, length = span.e - span.s + 1, priority = priority }
        end
    end

    table.sort(candidates, function(a, b)
        if a.s ~= b.s then return a.s < b.s end

        if a.length ~= b.length then return a.length > b.length end
        return a.priority < b.priority
    end)

    local marks = {}
    local last_end = 0

    for _, item in ipairs(candidates) do
        if item.s > last_end then
            marks[#marks + 1] = { s = item.s, e = item.e, kind = item.kind }
            last_end = item.e
        end
    end
    return marks
end

-- Adds ranges that the caller marks by position, { s, e, kind }, to the marks
-- found by name. A forced range wins over a name that overlaps it. It is used
-- when the text is built from pieces whose kind is already known (the
-- monsters of a camp).
function M.merge_forced(marks, forced)
    local result = {}

    for _, range in ipairs(forced or {}) do
        result[#result + 1] = { s = range.s, e = range.e, kind = range.kind }
    end

    for _, mark in ipairs(marks) do
        local overlaps = false

        for _, range in ipairs(forced or {}) do
            if mark.s <= range.e and mark.e >= range.s then
                overlaps = true
                break
            end
        end

        if not overlaps then result[#result + 1] = mark end
    end

    table.sort(result, function(a, b)
        return a.s < b.s
    end)
    return result
end

-- Splits the text into words, each with the styled ranges inside it
-- (positions relative to the word).
function M.words(text, styles, forced)
    text = tostring(text or '')

    local marks = M.marks(text, styles)

    if forced ~= nil then marks = M.merge_forced(marks, forced) end
    local words = {}
    local position = 1

    while true do
        local s, e = text:find('%S+', position)

        if s == nil then break end

        local word = { text = text:sub(s, e), marks = {} }

        for _, mark in ipairs(marks) do
            local from = math.max(s, mark.s)
            local to = math.min(e, mark.e)

            if from <= to then
                word.marks[#word.marks + 1] = {
                    s = from - s + 1,
                    e = to - s + 1,
                    kind = mark.kind,
                    -- The whole name, whichever line this piece ends up on
                    -- (a name that wraps is clicked as the full name).
                    id = mark.s,
                    full = text:sub(mark.s, mark.e),
                }
            end
        end

        words[#words + 1] = word
        position = e + 1
    end
    return words
end

function M.has_marks(words)
    for _, word in ipairs(words) do
        if #word.marks > 0 then return true end
    end
    return false
end

-- Wraps the words into lines no wider than max_width. measure(text,
-- marks) returns the width of a line with those styled ranges. Every line
-- is { text = '...', marks = { ... } } with positions relative to the
-- line text. Neighbouring words of the same style are joined into one
-- range, covering the space between them.
local function copy_marks(marks)
    local result = {}

    for index, mark in ipairs(marks) do
        result[index] = { s = mark.s, e = mark.e, kind = mark.kind, id = mark.id, full = mark.full }
    end
    return result
end

-- The kinds of name that are links.
M.CLICKABLE = { monster = true, npc = true, bold = true, item = true }

local function extend_line(line, word)
    local shift = #line.text + 1
    local marks = copy_marks(line.marks)

    for _, mark in ipairs(word.marks) do
        local last = marks[#marks]
        local s = mark.s + shift
        local e = mark.e + shift

        -- Neighbouring ranges of one style are joined, but two different
        -- names that can be clicked stay apart ("Goblin Digger" next to
        -- "Forest Hare" are two links).
        local same_name = last ~= nil and last.id == mark.id

        if
            last ~= nil
            and last.kind == mark.kind
            and last.e + 1 == s - 1
            and (same_name or not M.CLICKABLE[mark.kind])
        then
            last.e = e
        else
            marks[#marks + 1] = { s = s, e = e, kind = mark.kind, id = mark.id, full = mark.full }
        end
    end
    return { text = line.text .. ' ' .. word.text, marks = marks }
end

local function start_line(word)
    return { text = word.text, marks = copy_marks(word.marks) }
end

function M.layout(words, max_width, measure)
    local lines = {}
    local current = nil

    for _, word in ipairs(words) do
        local added = false

        if current ~= nil then
            local candidate = extend_line(current, word)

            if measure(candidate.text, candidate.marks) <= max_width then
                current = candidate
                added = true
            end
        end

        if not added then
            if current ~= nil then lines[#lines + 1] = current end

            current = start_line(word)
        end
    end

    if current ~= nil then lines[#lines + 1] = current end

    if #lines == 0 then lines[1] = { text = '', marks = {} } end
    return lines
end

-- The line cut into consecutive pieces, each with a kind ('bold',
-- 'italic' or nil for plain text), so every piece can be drawn in its
-- own style.
function M.segments(line)
    local segments = {}
    local position = 1

    local function push(s, e, kind, full)
        if s <= e then
            segments[#segments + 1] = { s = s, e = e, kind = kind, text = line.text:sub(s, e), full = full }
        end
    end

    for _, mark in ipairs(line.marks) do
        push(position, mark.s - 1, nil)
        push(mark.s, mark.e, mark.kind, mark.full)
        position = mark.e + 1
    end

    push(position, #line.text, nil)
    return segments
end

-- Pieces of a line with the width of each and the offset where it
-- starts. measure_kind(text, kind) measures one piece in its own font.
function M.positions(line, measure_kind)
    local result = {}
    local x = 0

    for _, segment in ipairs(M.segments(line)) do
        local width = measure_kind(segment.text, segment.kind)

        result[#result + 1] = { text = segment.text, full = segment.full, kind = segment.kind, x = x, width = width }

        x = x + width
    end
    return result, x
end

function M.styled_width(text, marks, measure_kind)
    local _, total = M.positions({ text = text, marks = marks }, measure_kind)
    return total
end

M.BOLD_OFFSET = BOLD_OFFSET

-- Colors of the styles that only change color: olive green for
-- characters and NPCs, light red for monsters, soft yellow for objects
-- and items (r, g, b, a).
M.COLORS = {
    npc = { 0.64, 0.75, 0.26, 1.0 },
    monster = { 1.00, 0.55, 0.55, 1.0 },
    item = { 0.96, 0.88, 0.52, 1.0 },
    -- The green check mark after an item the player has, and the counter
    -- (have/needed) while there are not enough.
    tick = { 0.35, 0.85, 0.45, 1.0 },
    count = { 0.62, 0.80, 0.66, 1.0 },
}

---------------------------------------------------------------- fonts

M.fonts = {}

-- fonts = { regular = <font>, bold = <font>, italic = <font> }. Any of
-- them may be missing.
function M.set_fonts(fonts)
    M.fonts = fonts or {}
end

function M.font_for(kind)
    local fonts = M.fonts

    if kind == 'bold' then
        return fonts.bold or fonts.regular
    elseif kind == 'italic' then
        return fonts.italic or fonts.regular
    end
    return fonts.regular
end

-- true when this kind has to be faked because its font is missing
function M.fake_bold(kind)
    return kind == 'bold' and M.fonts.bold == nil
end

function M.tint_italic(kind)
    return kind == 'italic' and M.fonts.italic == nil
end

-- Items the player has. M.items_api is set by journal.lua (inventory.lua):
-- Tick(), Version() and Status(name, quantity). After the name of an item
-- that the text asks for ("Honey x5") a green check mark is put when the
-- player has enough of it, or a counter "(2/5)" when he has some. The
-- check mark is a word of two letters ("VV") that is drawn as a V, so the
-- text wraps around it as around any other word. An item that appears as
-- a reward ("... and receive Mythril Sword") is skipped: the sentence
-- before the name says receive or reward.
local REWARD_WORDS = { 'receive', 'reward', 'earn', 'recib', 'recompensa' }

local function is_reward(text, position)
    local before = text:sub(1, position - 1):lower()
    local clause = before:match('.*%.%s+(.*)$') or before

    for _, word in ipairs(REWARD_WORDS) do
        if clause:find(word, 1, true) then return true end
    end
    return false
end

-- The name at this position follows a word of reward ("receive", ...).
M.is_reward = is_reward

-- Returns the text with the marks inserted and the forced ranges
-- { s, e, kind = 'tick' | 'count' } that style them (nil without marks).
function M.annotate(text, styles, status)
    local inserts = {}

    for _, mark in ipairs(M.marks(text, styles)) do
        if mark.kind == 'item' and not is_reward(text, mark.s) then
            local name = text:sub(mark.s, mark.e)
            local at = mark.e
            local quantity = 1
            local q_start, q_end, digits = text:find('^%s*[xX](%d[%d,]*)', mark.e + 1)

            if q_start ~= nil then
                local trimmed = digits:gsub(',+$', '')

                at = q_end - (#digits - #trimmed)
                quantity = tonumber((trimmed:gsub(',', ''))) or 1
            end

            local state, have = status(name, quantity)

            if state == 'ok' then
                inserts[#inserts + 1] = { at = at, text = ' VV', kind = 'tick' }
            elseif state == 'partial' and quantity > 1 and (have or 0) > 0 then
                inserts[#inserts + 1] =
                    { at = at, text = ' (' .. tostring(have) .. '/' .. tostring(quantity) .. ')', kind = 'count' }
            end
        end
    end

    if #inserts == 0 then return text, nil end

    table.sort(inserts, function(a, b)
        return a.at < b.at
    end)

    local out = {}
    local forced = {}
    local shift = 0
    local last = 0

    for _, insert in ipairs(inserts) do
        out[#out + 1] = text:sub(last + 1, insert.at)
        out[#out + 1] = insert.text
        forced[#forced + 1] = { s = insert.at + shift + 2, e = insert.at + shift + #insert.text, kind = insert.kind }
        shift = shift + #insert.text
        last = insert.at
    end

    out[#out + 1] = text:sub(last + 1)
    return table.concat(out), forced
end

local annotated_cache = { styles = nil, version = nil, map = {}, count = 0 }

-- The annotated text of a step, kept until the inventory or the styles
-- change.
local function annotated(text, styles)
    local api = M.items_api

    if api == nil then return text, nil end

    local ok, new_text, forced = pcall(function()
        api.Tick()

        local version = api.Version()

        if annotated_cache.styles ~= styles or annotated_cache.version ~= version or annotated_cache.count > 400 then
            annotated_cache = { styles = styles, version = version, map = {}, count = 0 }
        end

        local hit = annotated_cache.map[text]

        if hit == nil then
            local result, ranges = M.annotate(text, styles, api.Status)

            hit = { result, ranges or false }
            annotated_cache.map[text] = hit
            annotated_cache.count = annotated_cache.count + 1
        end
        return hit[1], hit[2] or nil
    end)

    if not ok then return text, nil end
    return new_text, forced
end

---------------------------------------------------------------- drawing

local cache = { styles = nil, words = {}, count = 0, lines = {}, line_count = 0 }

local function reset_cache(styles)
    cache = { styles = styles, words = {}, count = 0, lines = {}, line_count = 0 }
end

local function cached_words(text, styles, forced)
    if cache.styles ~= styles then reset_cache(styles) end

    -- The forced ranges come from the text itself, so the same text always
    -- has the same ones; they only need their own place in the cache.
    local key = forced ~= nil and (text .. '\1forced') or text
    local words = cache.words[key]

    if words == nil then
        if cache.count > 400 then reset_cache(styles) end

        words = M.words(text, styles, forced)
        cache.words[key] = words
        cache.count = cache.count + 1
    end
    return words
end

local TRANSPARENT = { 0, 0, 0, 0 }
local WHITE = { 1, 1, 1, 1 }

-- Drop shadow for windows without a background (0xAABBGGRR).
local SHADOW_OFFSET = 1.0
local SHADOW_COLOR = 0xCC000000

-- Draws wrapped text. Without any styled name in the text this is just
-- TextWrapped in the regular text font.
--
-- opts.styles        list for M.marks (zones, places, monsters, NPCs, items)
-- opts.forced        ranges { s, e, kind } marked by position (see merge_forced)
-- opts.align         'right' to set the text flush right
-- opts.shadow        true to draw a drop shadow (for transparent windows)
-- opts.color         { r, g, b, a } for the text
-- opts.size          font size
-- opts.italic_color  tint used when there is no italic font
-- opts.on_npc        function(name) called when an NPC name is clicked
-- opts.on_zone       function(name) called when a zone name is clicked
-- opts.on_monster    function(name) called when a monster name is clicked
-- opts.id            prefix of the ids of the clickable NPC names
-- opts.npc_tooltip   tooltip of a clickable NPC name
-- opts.zone_tooltip  tooltip of a clickable zone name
-- opts.monster_tooltip  tooltip of a clickable monster name
-- opts.on_item       function(name) called when an item name is clicked
-- opts.item_known    function(name) true when that item has a sheet; only
--                    those names are links
-- opts.item_tooltip  tooltip of a clickable item name
-- opts.items         true to mark the items the player has (steps only)
function M.draw_wrapped(text, opts)
    local imgui = require('imgui')

    opts = opts or {}
    text = tostring(text or '')

    -- shown is the text with the item marks; text stays the plain one for
    -- the fallback below.
    local shown = text
    local forced = opts.forced

    if opts.items == true and forced == nil then
        shown, forced = annotated(text, opts.styles)
    end

    local size = opts.size or 16
    local regular = M.fonts.regular
    local right = opts.align == 'right'
    local shadow = opts.shadow == true
    local available = 0

    if regular ~= nil then imgui.PushFont(regular, size) end

    if opts.color ~= nil then imgui.PushStyleColor(ImGuiCol_Text, opts.color) end

    -- Width of a piece in its own font. The "|" avoids depending on how
    -- trailing spaces are measured.
    local function measure_kind(value, kind)
        local font = M.font_for(kind)

        if font ~= nil then imgui.PushFont(font, size) end

        local width = (imgui.CalcTextSize(value .. '|')) - (imgui.CalcTextSize('|'))

        if font ~= nil then imgui.PopFont() end
        return width
    end

    local lines
    local ok = pcall(function()
        local words = cached_words(shown, opts.styles, forced)

        -- Right-aligned text and text with a shadow always need their own
        -- layout.
        if not right and not shadow and not M.has_marks(words) then return end

        local width = (imgui.GetContentRegionAvail())

        available = width

        local usable = math.max(40, width - 6)
        local key = shown .. '\0' .. math.floor(usable) .. '\0' .. size

        lines = cache.lines[key]

        if lines == nil then
            lines = M.layout(words, usable, function(value, marks)
                return M.styled_width(value, marks, measure_kind)
            end)

            if cache.line_count > 400 then
                cache.lines = {}
                cache.line_count = 0
            end

            cache.lines[key] = lines
            cache.line_count = cache.line_count + 1
        end
    end)

    if not ok or lines == nil then
        imgui.TextWrapped(text)
    else
        for line_index, line in ipairs(lines) do
            if #line.marks == 0 and not right and not shadow then
                imgui.Text(line.text)
            else
                -- The line is reserved with invisible text and then
                -- drawn piece by piece, each in its own font.
                local line_x, line_y = 0, 0

                if opts.on_npc ~= nil or opts.on_zone ~= nil or opts.on_monster ~= nil or opts.on_item ~= nil then
                    line_x, line_y = imgui.GetCursorPos()
                end

                imgui.PushStyleColor(ImGuiCol_Text, TRANSPARENT)
                imgui.Text(line.text)
                imgui.PopStyleColor()

                pcall(function()
                    local draw = imgui.GetWindowDrawList()
                    local min_x, min_y = imgui.GetItemRectMin()
                    local col = imgui.GetColorU32(opts.color or WHITE)
                    local tint = imgui.GetColorU32(opts.italic_color or opts.color or WHITE)
                    local palette = {}

                    for kind, value in pairs(M.COLORS) do
                        palette[kind] = imgui.GetColorU32(value)
                    end

                    local pieces, line_width = M.positions(line, measure_kind)
                    local shift = 0

                    if right then shift = math.max(0, available - line_width) end

                    local function put(piece, offset_x, offset_y, color)
                        local font = M.font_for(piece.kind)
                        local pos = { min_x + shift + piece.x + offset_x, min_y + offset_y }

                        if font ~= nil then
                            draw:AddText(font, size, pos, color, piece.text)
                        else
                            draw:AddText(pos, color, piece.text)
                        end
                    end

                    -- Shadows first, so no shadow lands on a neighbour.
                    if shadow then
                        for _, piece in ipairs(pieces) do
                            if piece.kind ~= 'tick' then put(piece, SHADOW_OFFSET, SHADOW_OFFSET, SHADOW_COLOR) end
                        end
                    end

                    local _, rect_max_y = imgui.GetItemRectMax()
                    local line_height = rect_max_y - min_y

                    for _, piece in ipairs(pieces) do
                        local color = col

                        if piece.kind == 'tick' then
                            -- The two letters only reserve the room: a green
                            -- V is drawn in their place.
                            local mark = line_height * 0.80

                            require('icons').draw_check(
                                draw,
                                min_x + shift + piece.x + (piece.width - mark) * 0.5,
                                min_y + (line_height - mark) * 0.5,
                                mark,
                                palette.tick,
                                1,
                                math.max(1.6, mark * 0.16)
                            )
                        elseif M.tint_italic(piece.kind) then
                            color = tint
                        elseif palette[piece.kind] ~= nil then
                            color = palette[piece.kind]
                        end

                        if piece.kind ~= 'tick' then
                            put(piece, 0, 0, color)

                            if M.fake_bold(piece.kind) then put(piece, BOLD_OFFSET, 0, color) end
                        end
                    end

                    -- Clickable NPC and zone names: an invisible button over
                    -- each one, with an underline while the mouse is on it.
                    if opts.on_npc ~= nil or opts.on_zone ~= nil or opts.on_monster ~= nil or opts.on_item ~= nil then
                        local _, max_y = imgui.GetItemRectMax()
                        local height = max_y - min_y
                        local after_x, after_y = imgui.GetCursorPos()

                        for piece_index, piece in ipairs(pieces) do
                            local click = nil
                            local hint = nil
                            local line_color = nil
                            local prefix = '##NpcLink'

                            if piece.kind == 'npc' then
                                click = opts.on_npc
                                hint = opts.npc_tooltip
                                line_color = palette.npc
                            elseif piece.kind == 'bold' then
                                -- The zones of the game.
                                click = opts.on_zone
                                hint = opts.zone_tooltip
                                line_color = col
                                prefix = '##ZoneLink'
                            elseif piece.kind == 'monster' then
                                -- The monsters: their sheet.
                                click = opts.on_monster
                                hint = opts.monster_tooltip
                                line_color = palette.monster
                                prefix = '##MonLink'
                            elseif
                                piece.kind == 'item'
                                and opts.on_item ~= nil
                                and (opts.item_known == nil or opts.item_known(piece.full or piece.text))
                            then
                                -- The items that have a sheet in the catalogue.
                                click = opts.on_item
                                hint = opts.item_tooltip
                                line_color = palette.item
                                prefix = '##ItemLink'
                            end

                            if click ~= nil and piece.width > 0 then
                                imgui.SetCursorPos({ line_x + shift + piece.x, line_y })

                                local clicked = imgui.InvisibleButton(
                                    prefix .. tostring(opts.id or '') .. '_' .. line_index .. '_' .. piece_index,
                                    { piece.width, height }
                                )

                                if imgui.IsItemHovered() then
                                    local from = min_x + shift + piece.x

                                    draw:AddLine(
                                        { from, min_y + height - 1 },
                                        { from + piece.width, min_y + height - 1 },
                                        line_color,
                                        1.0
                                    )

                                    if hint ~= nil and imgui.SetTooltip then imgui.SetTooltip(hint) end
                                end

                                if clicked then click(piece.full or piece.text) end
                            end
                        end

                        imgui.SetCursorPos({ after_x, after_y })
                    end
                end)
            end
        end
    end

    if opts.color ~= nil then imgui.PopStyleColor() end

    if regular ~= nil then imgui.PopFont() end
end

return M
