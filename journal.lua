addon.name = 'Journal'
addon.author = 'AndreWesleyPS'
addon.version = '1.1.0'
addon.desc = 'Missions, quests and more in one journal, made to be used with a controller.'
addon.link = 'https://github.com/AndreWesleyPS/ffxi-journal'

--[[
FFXI Journal
Copyright (c) 2026 AndreWesleyPS: the original addon (journal, covers, tracker, controller) and pad.lua.
Copyright (c) 2026 Kxteel: the extended version 0.4.7 this one is built on (home page, compass, alerts,
arrows, fame, notes, Vana'dex, item catalog, chat and Spanish texts).

References: Mission and XiQlog (Lexia), Chronicle (Jintawk), BG-Wiki. Data: LandSandBoat (GPL-3.0).
3D view (viewer/): port of vekien/xi-model-viewer (GPL-3.0). See LICENSE and NOTICE.md.
AI tools were used during development.
]]

require('common')

local ui = require('ui')
local logic = require('logic')
local pinned = require('pinned')
local announce = require('announce')
local zonebanner = require('zonebanner')
local worldmark = require('worldmark')
local mapmarks = require('mapmarks')
local minimap = require('map.minimap')
local monsterview = require('monsterview')

-- The items that a step asks for are checked against the inventory.
require('richtext').items_api = require('inventory')

-- Research of the fame (reputation): /journal fame debug.
require('fame')
require('rank')

--------------------------------- INITIALIZATION

if logic.Initialize ~= nil then logic.Initialize() end

-- The defeats of the monsters (the Defeated mark of the monster search).
if logic.monsters ~= nil and logic.monsters.Register ~= nil then logic.monsters.Register() end

if ui.SetController ~= nil then ui.SetController(logic) end

-- The minimap goes away with the interface of the game, as the other windows do: cutscenes, talks.
minimap.CanDraw = ui.CanDrawUI
minimap.Tracker = pinned

---------------------------------- COMMANDS

ashita.events.register('command', 'journal_command', function(e)
    if logic.HandleCommand ~= nil then logic.HandleCommand(e) end
end)

ashita.events.register('d3d_present', 'journal_present', function()
    if logic.Update ~= nil then logic.Update() end

    mapmarks.Update(logic)
    worldmark.Draw(logic, ui.CanDrawUI)

    ui.Draw()
    pinned.Draw(logic, ui.CanDrawUI)
    -- The banner of the zone first: it tells the alerts to wait.
    zonebanner.Draw(
        logic,
        ui.CanDrawUI,
        (ui.GetBannerFont and ui.GetBannerFont()) or (ui.GetTitleFont and ui.GetTitleFont()) or nil,
        ui.GetBannerProfile and ui.GetBannerProfile() or nil
    )
    announce.Draw(logic, ui.CanDrawUI, ui.GetAlertFont and ui.GetAlertFont() or nil)
end)

-- The 3D view of a monster (Vana'dex): the model is drawn when the game ends
-- a scene, and the mouse over its picture is not given to the game.
ashita.events.register('d3d_endscene', 'journal_monsterview_render', function(is_back_buffer)
    if is_back_buffer then monsterview.Render() end
end)

ashita.events.register('mouse', 'journal_monsterview_mouse', function(e)
    monsterview.OnMouse(e)
end)

ashita.events.register('unload', 'journal_monsterview_unload', function()
    monsterview.Dispose()
end)

ashita.events.register('load', 'journal_load', function()
    if logic.Load ~= nil then logic.Load() end
end)

ashita.events.register('unload', 'journal_unload', function()
    if logic.Unload ~= nil then logic.Unload() end
end)

return true
