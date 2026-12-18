# GwAu3 Factions Leveler

AutoIt3 conversion of the Py4GW **Factions Character Leveler**. The original widget was developed by **Apo** and **Wick** (Divinus) for [Py4GW](https://github.com/apoguita/Py4GW_Reforged). This script is a complete conversion of that route into GwAu3: Shing Jea through the post-20 unlocks, ending at the optional Great Temple secondary-profession trainers.

Quest coordinates, dialog ids, and step order follow `Widgets/Automation/Bots/Levelers/Factions/Factions Character Leveler.py`.

The main script is `Factions_Character_Leveler.au3`. It includes `../../API/_GwAu3.au3` and the Pathfinder plugin.

## Credit

- Original bot: Factions Character Leveler
- Developed by Apo and Wick (Divinus)
- Framework: Py4GW / Py4GW Reforged, by Apo (apoguita)

## Run

1. Launch Guild Wars and log the Factions character in.
2. Run `Factions_Character_Leveler.au3` with AutoIt3 x86.
   On Windows the script asks for administrator rights so it can read the client. On Linux under Wine it stays in the current process; launch it inside the same Wine prefix as Guild Wars.
   The first walk loads `API\Plugins\Pathfinder\GWPathfinder.dll`. GWPathfinder v1.1.0 (GwAu3 from 2026-11-09) only loads map files named `<id>_<Name>_<Explorable|Outpost>.json`, so the leveler unpacks `maps.rar` into `maps\` next to the DLL, renames the files per `API\Plugins\Pathfinder\maps-rename.txt`, and deletes `maps.rar`. This runs once, takes about 14 GB, and downloads `maps.rar` first if it is missing. Windows uses tar, 7-Zip, or WinRAR. Wine uses the host's `bsdtar` or `unar`. v1.0.0 reads `maps.rar` as it is.
3. Pick the character, click Start. The script binds the Guild Wars or Guild Wars Reforged window so key presses reach the client. Refresh reloads the logged-in character list.

Completed steps are written to `Progress\<Character Name>.txt` next to the script, one line per step. On a restart the script reads that file and continues after the last completed step, and says so in the log. Click a row in the Progress list to set a different resume point. That records every step before the one you picked as completed.

A character with no progress file is checked from the quest log, map, and gear. The first unfinished step is written into the file and the run starts there. A character still on the first step is not written until that step finishes, so a quest log that has not loaded yet can be checked again on the next start.

**Unlock All Secondary Professions** is off by default. Leave it off when gold is short. Tick it to pay the Great Temple trainers, including Paragon and Dervish.

**Inf Ident/Salvage Pick Up** claims the infinite kits from the Purveyor after the Great Temple can be traveled to.

**Auto Sell** is off by default. Tick it to sell merchant-sellable drops in town. Materials and equipped armor and weapons stay in the bags. Kits, bags, and quest items stay as well.

**Complete Factions Story** is on by default. After level 20, and before Lion's Arch, a native character walks the primary chain Zaishen Runner's missions assume is already open: Mayhem in the Market (Local Quarter, not Welcome to Cantha), then Vizunah Square through Imperial Sanctum. The mission routes are Zaishen Runner's, run in Normal Mode with henchmen. Connecting quests follow the quest marker. Untick it to go to Lion's Arch after level 20. A progress file is matched by step name, so an older log that already reached Lion's Arch stays there.

## Scope

1. Shing Jea start: secondary, Xunlai, weapon, monastery armor, bags, skills.
2. Island story: Minister Cho, Lost Treasure, Tengu quests, Seitung armor, Zen Daijun.
3. Kaineng: Marketplace, max armor, Search for a Cure, Master's Burden, Mox.
4. Eye of the North unlock, then Punch-Out Extravaganza to level 20. At level 20 the character leaves the instance and continues.
5. Native Factions story, when Complete Factions Story is on: Mayhem in the Market through Imperial Sanctum.
6. Then Lion's Arch, Kamadan, Consulate Docks, Olias, and the optional remaining secondaries. An Unwelcome Guest and Gunnar's Hold are done on the way to level 20.
