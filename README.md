# GwAu3 Factions Leveler

Factions character leveler whose steps follow **Zaishen Factions completion**: Minister Cho's Estate and Zen Daijun, then the mainland missions through Imperial Sanctum, including both alliance paths and Gyala Hatchery. The early character setup is still the Py4GW **Factions Character Leveler** by **Apo** and **Wick** (Divinus) for [Py4GW](https://github.com/apoguita/Py4GW_Reforged). Cho and Zen, and the later missions, use Zaishen Runner routes in Normal Mode.

The early setup coordinates follow `Widgets/Automation/Bots/Levelers/Factions/Factions Character Leveler.py`. The completion chain follows the Zaishen mission list and the native primary quests that open each mission.

The main script is `Factions_Character_Leveler.au3`. It includes `../../API/_GwAu3.au3` and the Pathfinder plugin.

## Credit

- Original bot: Factions Character Leveler
- Developed by Apo and Wick (Divinus)
- Framework: Py4GW / Py4GW Reforged, by Apo (apoguita)
- Mission routes: Zaishen Runner Factions completion, Normal Mode

## Run

1. Launch Guild Wars and log the Factions character in.
2. Run `Factions_Character_Leveler.au3` with AutoIt3 x86.
   On Windows the script asks for administrator rights so it can read the client. On Linux under Wine it stays in the current process; launch it inside the same Wine prefix as Guild Wars.
   The first walk loads `API\Plugins\Pathfinder\GWPathfinder.dll`. GWPathfinder v1.1.0 (GwAu3 from 2026-11-09) only loads map files named `<id>_<Name>_<Explorable|Outpost>.json`, so the leveler unpacks `maps.rar` into `maps\` next to the DLL, renames the files per `API\Plugins\Pathfinder\maps-rename.txt`, and deletes `maps.rar`. This runs once, takes about 14 GB, and downloads `maps.rar` first if it is missing. Windows uses tar, 7-Zip, or WinRAR. Wine uses the host's `bsdtar` or `unar`. v1.0.0 reads `maps.rar` as it is.
3. Pick the character, click Start. The script binds the Guild Wars or Guild Wars Reforged window so key presses reach the client. Refresh reloads the logged-in character list.

Completed steps are written to `Progress\<Character Name>.txt` next to the script, one line per step. The same file stores `# Current step: N` for the step that is running. If the script stops during step 5, that step stays current and the steps before it stay completed, so the next start continues at step 5. Click a row in the Progress list to set a different resume point. That records every step before the one you picked as completed.

A character with no progress file is checked from the quest log, map, and gear. The first unfinished step is written into the file and the run starts there. A character still on the first step is not written until that step finishes, so a quest log that has not loaded yet can be checked again on the next start.

**Unlock All Secondary Professions** is off by default. Leave it off when gold is short. Tick it to pay the Great Temple trainers, including Paragon and Dervish.

**Inf Ident/Salvage Pick Up** claims the infinite kits from the Purveyor after the Great Temple can be traveled to.

**Auto Sell** is off by default. Tick it to sell merchant-sellable drops in town. Materials and equipped armor and weapons stay in the bags. Kits, bags, and quest items stay as well.

## Scope

1. Shing Jea start: secondary, Xunlai, weapon, monastery armor, bags, skills.
2. Island story: Minister Cho, Lost Treasure, Tengu quests, Seitung armor, Zen Daijun.
3. Kaineng: Marketplace, max armor, Search for a Cure, Master's Burden, Mox.
4. Hit level 10. Shing Jea missions and the island quests usually get there. If the character reaches Kaineng short of 10, the leveler fights in Bukdek Byway until level 10. Welcome to Cantha is for Tyrian and Elonian characters, so a Factions character uses that Kaineng fallback.
5. At level 10, take I Feel the Earth Move Under Cantha's Feet in Kaineng Center and unlock Eye of the North. The Hall of Monuments pickup adds Gwen, Ogden, and Vekk, and those heroes join the trek north.
6. Gunnar's Hold, then Kilroy Stonekin's Punch-Out Extravaganza until level 20. An Unwelcome Guest and Punch the Clown are done on the way. Zaishen missions are level-20 content, so the mainland campaign waits until then.
7. Zaishen Factions completion: Mayhem in the Market (Local Quarter, not Welcome to Cantha), Vizunah Square, Nahpui Quarter, Tahnnakai Temple, Arborstone, Boreas Seabed, Sunjiang District, the Kurzick path through The Eternal Grove and Unwaking Waters, then the Luxon path through Cavalon and Gyala Hatchery, then Raisu Palace and Imperial Sanctum. Befriending the Kurzicks and Befriending the Luxons each need 10,000 unspent faction; the leveler repeats Arborstone or Boreas Seabed until that is in hand.
8. Then Lion's Arch, Kamadan, Consulate Docks, Olias, and the optional remaining secondaries.

A progress file is matched by step name. An older log that stopped at To Lion's Arch continues at Mayhem in the Market, because the completion chain now sits between level 20 and Lion's Arch.
