# Changelog

The history of the extended version by Kxteel is in [docs/CHANGELOG-Kxteel.md](docs/CHANGELOG-Kxteel.md).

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
