# Changelog

The history of the extended version by Kxteel is in [docs/CHANGELOG-Kxteel.md](docs/CHANGELOG-Kxteel.md).

## 1.2.0 (2026-12-29)

- The alerts and the zone banner use Hexenkotel; fonts with no free license are not part of the addon any more.
- Cutscenes and talks: a Journal left open no longer takes the D-pad, Cross, Circle, the arrows and Enter.
- The settings of the minimap (`/jminimap`) work with the controller.
- The 3D view of a monster turns with the right stick (to the sides).
- Chat: a % in a message is shown as it is.
- Start with the world map open only closes the map.

- No more markers on hidden copies of NPCs (for example Marin and Ken in Dangruf Wadi).

- A Geological Survey: the steps advance with the acidity testers.
- Missions and quests of every expansion: a step with only a map square is in the zone of the step before, and
  many more key items are recognized.
- The mission in progress is pinned by itself, like the quests; unpinning it keeps it out.
- Bastok missions: the map places more steps in the right zone, and seven more key items are recognized.
- XI on Anything: walls hide the icons at any Render Scale, upscaling or resolution.
- The icons over the NPCs sit closer to their names and keep their size on any resolution.

### Added

- With the addon **mainmenu** loaded, Start opens its main menu instead of the Journal; Start still closes the
  Journal. Without it nothing changes (`pad.lua`).
- **Sound volume** in the settings, under Alerts: a bar for every sound of the Journal, that does not touch the
  sound of the game. With the controller, left and right change it and Cross plays a sample (`sounds.lua`).

### Changed

- A sound with no file is just silent: the chat no longer says that it was not found.

### Fixed

- **Controller:** the cursor never stopped on the texts and pictures that answer to a click (pieces and quests of the
  Artifact Armor, items of a sheet, the card of the rank), and right did not always go from a list to the pane
  beside it.
- The next mission of each area is always in the list, also with "Show not started" off. Only the very first mission of
  the area was kept, so once it was completed the next one did not appear until it was taken.

## 1.1.0 (2026-12-29)

### Added

- **The game's own summary** of each mission and quest, in the details and in the sheet, under "Summary",
  "Mission Orders" or "Objective". It is read from the files of the game (`gamelog.lua`); no text of the game is
  included in the addon. The way to read it comes from XI:HQ by NaturalGhast.
- **A command for each window**, to open and close it without the Journal, for example from a macro:
  `/vanadex`, `/compass`, `/journalchat` (or `/jchat`), `/notes` and `/catalogue` (or `/catalog`).
- **Icons behind walls** (XI on Anything only): the icons over the NPCs are hidden by the walls and scenery in front
  of them, and a pillar covers only the part behind it (`worlddepth.lua`). On Ashita they are drawn as before.
  This is its first version: if something looks wrong, `/journal mark walls` goes back to the icons over everything.
- Spanish texts for the new summary and commands, and for the world map and the minimap.

### Changed

- **The world map and the minimap are in English** (and in Spanish with `/journal lang es`): some of their texts,
  and the settings of the minimap, were still in Portuguese. Their commands are now `/worldmap` and `/jminimap`;
  the first ones, `/mapa` and `/minimapa`, still work.
- Select opens the map only when it is pressed alone: with L2 or R2 it is left to the shortcuts of other addons, in
  whatever order the addons were loaded.
- `/journal mark debug` also says how the icons are being drawn against the walls.
- `/journal help` and the list of commands in the settings show the new window commands.

### Fixed

- A character with no mission of its nation taken saw the mission of Rank 2 (The Emissary and the like) as completed.
- A mission saved with a wrong status is corrected by what the server says (it could stay wrong for ever).
- **Another character without closing the game:** the progress of the one before (missions, quests, steps) no longer goes to
  the next one, nor to the settings a new character starts from.
- The defeated monsters, the achievements and the rank are kept for each character, also when two have the same name.

### Credits

- `NOTICE.md` now lists XI:HQ (GPL-3.0-or-later) and ZoneLines by SQLCommit (MIT).

### Files

- New: `gamelog.lua`, `worlddepth.lua`, `CHANGELOG.md`, `LICENSES/MIT-ZoneLines.txt`
- Changed: `journal.lua`, `logic.lua`, `tracker.lua`, `autosteps.lua`, `monsters.lua`, `ui.lua`, `worldmark.lua`, `map/minimap.lua`,
  `map/worldmap.lua`, `map/regions.lua`, `data/ui_es.lua`, `README.md`, `NOTICE.md`

## 1.0.0 (2026-12-29)

The original Journal joined with the extended version 0.4.7 by Kxteel. What it added is in the
[README](README.md#what-is-new-in-100).
