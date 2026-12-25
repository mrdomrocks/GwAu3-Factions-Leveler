# GwAu3 Factions Leveler

AutoIt3 conversion of the Py4GW **Factions Character Leveler**. The original widget was developed by **Apo** and **Wick** (Divinus) for [Py4GW](https://github.com/apoguita/Py4GW_Reforged). This script follows the Py4GW Factions Character Leveler route through Eye of the North, Olias, and the Vaettir NPC unlock. It does not complete the Factions campaign.

Step order follows `Widgets/Automation/Bots/Levelers/Factions/Factions Character Leveler.py` through the Eye of the North pool. After the pool the route is Gunnar's Hold, Kilroy Stonekin, the level 20 farm, then An Unwelcome Guest. Minister Cho's Estate and Zen Daijun use the mission routes from ZaishenRunner.

The main script is `Factions_Character_Leveler.au3`. It includes `../../API/_GwAu3.au3` and the Pathfinder plugin.

## Credit

- Original bot: Factions Character Leveler
- Developed by Apo and Wick (Divinus)
- Framework: Py4GW / Py4GW Reforged, by Apo (apoguita)

## Run

1. Launch Guild Wars and log the Factions character in.
2. Run `Factions_Character_Leveler.au3` with AutoIt3 x86.
   On Windows the script asks for administrator rights so it can read the client. On Linux under Wine it stays in the current process; launch it inside the same Wine prefix as Guild Wars.
   Start loads `API\Plugins\Pathfinder\GWPathfinder.dll`. If the Pathfinder maps are missing, the leveler downloads `maps.rar` into that plugin folder. GWPathfinder v1.1.0 only loads map files named `<id>_<Name>_<Explorable|Outpost>.json`, so the archive is unpacked into `maps\`, renamed per `API\Plugins\Pathfinder\maps-rename.txt`, and then deleted. The newest maps release with a `maps.rar` is used. Release 2.0.3 has none, so the download falls back to 2.0.1. The download is about 1.7 GB and the unpacked maps take about 14 GB. Windows uses tar, 7-Zip, or WinRAR. Wine uses the host's `bsdtar` or `unar`. v1.0.0 reads `maps.rar` as it is.
3. Pick the character, click Start. The script binds the Guild Wars or Guild Wars Reforged window so key presses reach the client. Refresh reloads the logged-in character list.

Completed steps are written to `Progress\<Character Name>.txt` next to the script, one line per step. The same file stores `# Current step: N` for the step that is running. If the script stops during step 5, that step stays current and the steps before it stay completed, so the next start continues at step 5. Click a row in the Progress list to set a different resume point. That records every step before the one you picked as completed.

A character with no progress file is checked from the quest log, map, and gear. The first unfinished step is written into the file and the run starts there. A character still on the first step is not written until that step finishes, so a quest log that has not loaded yet can be checked again on the next start.

**Unlock All Secondary Professions** is off by default. Leave it off when gold is short. Tick it to pay the Great Temple trainers, including Paragon and Dervish.

**Inf Ident/Salvage Pick Up** claims the infinite kits from the Purveyor after the Great Temple can be traveled to.

**Auto Sell** is off by default. Tick it to sell merchant-sellable drops in town. Materials and equipped armor and weapons stay in the bags. Kits, bags, and quest items stay as well.

## Scope

1. Shing Jea start: secondary, Xunlai, weapon, monastery armor, starter armor, bags.
2. Minister Cho's Estate, then the Shing Jea skill trainer, then the Zaishen Minister Cho mission.
3. Island story: Lost Treasure, Tengu quests, Seitung armor, Zen Daijun, the second trainer visit, then the Zaishen Zen Daijun mission.
4. Kaineng: Marketplace, max armor, Search for a Cure, Master's Burden, Mox.
5. Eye of the North pool and heroes, then Gunnar's Hold, Kilroy Stonekin, and Punch-Out Extravaganza until level 20.
6. An Unwelcome Guest after level 20, then Lion's Arch, Kamadan, Consulate Docks, and Olias. Lion's Arch is map 55, or map 809 during Wintersday. Kamadan is map 449, or map 819 during Wintersday.
7. Remaining secondaries stay optional. Assassin and Mesmer characters also unlock Longeye's Edge and the Vaettir NPC. Longeye's Ledge is reached from Gunnar's Hold through Embark Beach: pathfinder follows 17189, -8973, then 16769, -9693, 15581, -9317, and 14461, -8603 to the Zaishen Scout at 14419, -8545 and sends dialog 0x84, then pathfinder walks from the Embark Beach spawn to Nagi at 1419, -2156 and sends 0x184 and 0x28A85. That scout walk stays inside Gunnar's Hold. The Longeye step does not use the old explorable route through Norrhart Domains and Bjora Marches.
8. Mainland Factions missions after Kaineng are left undone.
