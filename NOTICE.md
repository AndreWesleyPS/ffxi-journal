# Credits and licenses

**FFXI Journal**, copyright (c) 2026 AndreWesleyPS: the original addon (journal, covers, tracker, controller support) and `pad.lua`.
The original is under the MIT license (`LICENSES/MIT-AndreWesleyPS.txt`).

**Extended version**, copyright (c) 2026 [Kxteel](https://github.com/Kxteel/ffxi-journal): version 0.4.7, which this one is built on.
It added the home page, compass, alerts, arrows over the NPCs, fame, notes, camps, artifact armor, Vana'dex, item catalog, chat and the
Spanish texts. Its history is in `docs/CHANGELOG-Kxteel.md`.

| Part | Source | License |
|---|---|---|
| `viewer/` (3D view of the monsters) and `monsterview.lua` | Port of [vekien/xi-model-viewer](https://github.com/vekien/xi-model-viewer) | GPL-3.0-only |
| The places of `data/actors.lua` and `data/mission_places.lua`, `zone_links.lua`, `monster_info.lua`, `monster_drops.lua` and the item data | [LandSandBoat](https://github.com/LandSandBoat/server) | GPL-3.0 |
| `map/mapdata.lua` (how the zone map of the game is found and read) | The minimap mod of [XI on Anything](https://github.com/rubymatrix/xi-on-anything), copyright (c) 2026 Joshua Tyree | MIT (`LICENSES/MIT-xi-on-anything.txt`) |
| `gamelog.lua` (where and how the game keeps the texts of its quest and mission logs) | [XI:HQ](https://github.com/NaturalGhast/xihq) by NaturalGhast | GPL-3.0-or-later |
| `worlddepth.lua` (drawing against the depth of the world) | [ZoneLines](https://github.com/SQLCommit/ZoneLines), copyright (c) 2026 SQLCommit | MIT (`LICENSES/MIT-ZoneLines.txt`) |
| Fira Sans, Carrois Gothic SC, Hexenkotel, Uncial Antiqua | See `assets/fonts/README-fonts.txt` | SIL OFL 1.1 |

Because of the GPL parts, the addon as a whole is distributed under the **GNU GPL v3** (`LICENSE`).

References: Mission and XiQlog (Lexia), [Chronicle](https://github.com/jintawk/ffxi-chronicle) (Jintawk), BG-Wiki and the Phoenix Wiki.
The lists of `expansions.lua` come from XI: Forever Offline.

FINAL FANTASY XI and its images belong to Square Enix. This is an independent fan project, not affiliated with Square Enix.
AI tools were used during development.

## Attribution that must be kept (forks and copies)

Additional term for the parts by AndreWesleyPS, under section 7(b) of the GNU General Public License, version 3:
every copy and every modified version, in source or in use, must keep, legible to the person who uses it:

- the author attributions of this file, and the copyright notices of `LICENSE`, `LICENSES/` and `journal.lua`;
- the credits at the bottom of the Settings window: "Original addon and design by AndreWesleyPS" and
  "Extended version by Kxteel", with their links.

A fork may add its own name next to them. It may not remove, hide or replace them. Section 5(a) of the license
also asks a modified version to say that it was changed, and when.

A copy that does not keep them breaks the license, and the right to distribute it ends (section 8). Its author will
be asked to restore them; if that does not happen, removal will be requested from the site that hosts it, on GitHub
through a [DMCA notice](https://docs.github.com/en/site-policy/content-removal-policies/dmca-takedown-policy).

These terms apply to this version and the ones made from it. What was published before under the MIT license stays
under it, and that license also requires its copyright notice to be kept.
