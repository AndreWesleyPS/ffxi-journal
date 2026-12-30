<div align="center">

# FFXI Journal

**Every mission and quest of Final Fantasy XI in one window, in the style of the game and made for a controller.**

![Version](https://img.shields.io/badge/version-1.2.0-c9a24b)
![Ashita v4](https://img.shields.io/badge/Ashita-v4-2b2560)
![License](https://img.shields.io/badge/license-GPL--3.0-2b2560)
![Languages](https://img.shields.io/badge/languages-English%20%7C%20Spanish-2b2560)

<img src="docs/screenshots/missions.jpg" alt="The Journal with a mission open: list, cover, reward and objectives" width="820">

<img src="docs/screenshots/worldmap.jpg" alt="The world map of Vana'diel with the missions and quests of each region" width="820">

[Install](#install) · [What is new](#what-is-new-in-120) · [Features](#features) · [Controller](#controller) · [Credits](#credits) · [Forks](#forks-keep-the-credits)

</div>

## What is new in 1.2.0

- **Sound volume** in the settings, for every sound of the Journal.
- **More with the controller:** the minimap settings, the 3D view of the monsters and the texts that answer to a click.
- **Better map places and key items** in many missions and quests, and the next mission of each area is always listed.
- **Fixes:** cutscenes no longer lose the D-pad to a hidden Journal, and markers on hidden NPCs are gone.

## What is new in 1.1.0

- **The game's own summary** of each mission and quest, read from the files of the game. The way to read it comes from XI:HQ.
- **A command for each window**, made for macros: `/vanadex`, `/compass`, `/jchat`, `/notes` and `/catalogue`.
- **Icons behind walls** (XI on Anything): walls and scenery hide the icons over the NPCs. `/journal mark walls` turns it on and off.

Everything that changed is in the [changelog](CHANGELOG.md).

## What is new in 1.0.0

This version joins the original Journal with the work of the extended version by Kxteel, and adds:

- **FFXI theme:** windows, colors and frames in the style of the game's own menus.
- **Covers and banners:** each mission shows its cover, and each expansion its banner or its name, always in the same space.
- **Everything with the controller:** every window can be opened, used and closed without a mouse. A strip shows what each button does.
- **Scroll with the right stick** in the objectives and in every window.
- **Cleaner windows:** they open centered over the Journal, solid, with a title bar.
- **Minimap and world map** (Ashita 4.30 and XI on Anything): `/jminimap` sets up the round map, and `/worldmap` or **Select** opens Vana'diel, its regions and zones, with the missions and quests of each one. The right stick is the cursor.
- **Show on map:** opens the map at the place of the step you are on.
- **No spoilers:** a mission or quest shows only the steps done and the current one. An option in the settings shows them all.
- **Steps that advance by themselves** when you talk, trade, defeat, find or travel as the step asks.
- **Expansions setting:** show every expansion, or only up to Treasures of Aht Urhgan.
- **Quit** in the menu: log out or leave the game from the Journal.
- **Fixed:** Rise of the Zilart no longer shows all its missions as active.
- **One list of people:** names, colors and places are all in `data/actors.lua`, so the compass, the minimap and the map agree, also for those who live in several zones or eras.
- **Lighter code:** about 8,000 lines less, with unused code removed.

## Features

| | |
|---|---|
| **Missions and quests** | By questline and region, with status, requirements, reward and a checklist of objectives |
| **Tracker** | Pin missions and quests and see your current step on the screen |
| **Compass** | Points to the NPC of the current step, and shows the route between zones |
| **Alerts** | New and completed quests, and quests that start near you |
| **Characters** | Fame, artifact armor, achievements and camps for your level |
| **Vana'dex** (beta) | Monsters, where they live, what they drop and a 3D view |
| **Item catalog** (beta) | Search any item and see its details |
| **Notes and search** | Your own notes, favorites, and a search by name, NPC, zone or reward |
| **Three themes** | FFXI, Original and Legacy |

<details>
<summary><b>Who made what</b></summary>

- **AndreWesleyPS:** the original addon, with the journal, mission and quest lists, covers, tracker and controller navigation, and everything in [What is new](#what-is-new-in-100).
- **Kxteel:** home page, compass, alerts, arrows over the NPCs, fame, notes, camps, artifact armor, achievements, Vana'dex, item catalog, chat, Legacy theme and Spanish texts. See [its changelog](docs/CHANGELOG-Kxteel.md).

</details>

## Install

1. Open the **[latest release](https://github.com/AndreWesleyPS/ffxi-journal/releases/latest)** and, under **Assets**, download the **Journal** zip.
2. Unzip it and put the `journal` folder in the `addons` folder of Ashita.
3. In the game, type `/addon load journal`.
4. Change zones once, so that the game sends your missions and quests.

> [!WARNING]
> Do not use **Code > Download ZIP**, nor the **Source code** files of the release. They come without the icons of the items (the `assets/items` folder), which are only in the **Journal** zip of the release.

Open it with **Start** or `/journal`. `/journal help` lists all the commands.

The other windows open and close on their own, for example from a macro: `/vanadex`, `/compass`,
`/journalchat` (or `/jchat`), `/notes` and `/catalogue`.

> [!NOTE]
> If you already have another version of the Journal, remove its folder first. Only one can be loaded.

## Controller

| Button | In the list | In the other windows |
|---|---|---|
| **Start** | Opens and closes the Journal | Closes everything |
| **D-pad** | Mission or quest / region | Moves the cursor |
| **Right stick** | Scrolls the objectives | Scrolls the text |
| **Cross (A)** | Opens | Selects |
| **Circle (B)** | Closes | Goes back |
| **Square (X)** | Pins to the Tracker | |
| **Triangle (Y)** | Menu | Menu |
| **L1 / R1** | Switches between Missions and Quests | One page up or down |

> [!IMPORTANT]
> While the addon is loaded, Start opens the Journal and not the game's logout menu. Use **Quit**, in the Triangle menu.

## Good to know

- The chat uses a public IRC network. It is off until you press Connect, and nothing in it is encrypted.
- Some fonts are not included because of their licenses. The addon uses others in their place.
- Monster and drop data come from LandSandBoat and may differ from your server.

## Credits

| | |
|---|---|
| **[AndreWesleyPS](https://github.com/AndreWesleyPS)** | Original addon and design, and this version |
| **[Kxteel](https://github.com/Kxteel/ffxi-journal)** | Extended version 0.4.7, which this one is built on |
| **[vekien](https://github.com/vekien/xi-model-viewer)** | xi-model-viewer, the base of the 3D view (GPL-3.0) |
| **[NaturalGhast](https://github.com/NaturalGhast/xihq)** | XI:HQ, how the summaries of the game are read (GPL-3.0) |
| **[SQLCommit](https://github.com/SQLCommit/ZoneLines)** | ZoneLines, how the icons are drawn behind walls (MIT) |
| **[LandSandBoat](https://github.com/LandSandBoat/server)** | NPC, zone, monster and item data (GPL-3.0) |
| **Lexia** | Mission and XiQlog, references for the organization of missions and quests |
| **[Jintawk](https://github.com/jintawk/ffxi-chronicle)** | Chronicle, reference for the tracker |
| **BG-Wiki** and the **Phoenix Wiki** | Reference for missions, quests and guides |

Fonts and the full list of licenses are in [NOTICE.md](NOTICE.md). AI tools were used during development.

## Forks: keep the credits

Forks are welcome, and you may add your own name. In return, **every fork, copy or modified version must keep the credits**:

- the credits at the bottom of the Settings window;
- [NOTICE.md](NOTICE.md), [LICENSE](LICENSE) and the notices in `journal.lua`.

> [!WARNING]
> Removing, hiding or replacing the credits breaks the license, and with it the right to share the addon. The author of the copy will be asked to restore them. If that does not happen, **its removal will be requested from GitHub with a DMCA notice**.

The full terms are in [NOTICE.md](NOTICE.md#attribution-that-must-be-kept-forks-and-copies).

## License

[GNU GPL v3](LICENSE), with the attribution term of [NOTICE.md](NOTICE.md). The first versions of the original addon were published under the [MIT license](LICENSES/MIT-AndreWesleyPS.txt).

<sub>FINAL FANTASY XI and its images belong to Square Enix. This is an independent fan project, not affiliated with Square Enix.</sub>
