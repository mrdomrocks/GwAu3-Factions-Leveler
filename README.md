# GwAu3 Factions Leveler

AutoIt3 conversion of the Py4GW **Factions Character Leveler**. The original widget was developed by **Apo** and **Wick** (Divinus) for [Py4GW](https://github.com/apoguita/Py4GW_Reforged). This script follows that route through Eye of the North and Olias, then unlocks the remaining secondary professions at the Great Temple of Balthazar.

Step order follows `Widgets/Automation/Bots/Levelers/Factions/Factions Character Leveler.py` through the Eye of the North pool. After the pool the route is Gunnar's Hold, Kilroy Stonekin, the level 20 farm, An Unwelcome Guest, Lion's Arch, Kamadan, Consulate Docks, and Olias. Minister Cho's Estate and Zen Daijun use the mission routes from ZaishenRunner.

The main script is `Factions_Character_Leveler.au3`. The step modules live in `Leveler/`. The main script includes `../../API/_GwAu3.au3` and the Pathfinder plugin.

## Credit

- Original bot: Factions Character Leveler
- Developed by Apo and Wick (Divinus)
- Framework: Py4GW / Py4GW Reforged, by Apo (apoguita)

## Run

1. Launch Guild Wars and log the Factions character in.
2. Run `Factions_Character_Leveler.au3` with AutoIt3 x86.
   On Windows the script asks for administrator rights so it can read the client. On Linux under Wine it stays in the current process; launch it inside the same Wine prefix as Guild Wars.
   On launch the leveler checks GitHub for a newer copy of these scripts. If one is there, it downloads it, keeps the `Progress` folder, and restarts. Start with `-noupdate` to skip that check. A folder that is a git checkout is left as it is. The first copy that includes this check has to be placed by hand; launches after that can update themselves.
   Start loads `API\Plugins\Pathfinder\GWPathfinder.dll` from the GwAu3 folder two levels above the script. If the Pathfinder maps are missing, the leveler downloads `maps.rar` into that plugin folder and unpacks it into `maps\` there. GWPathfinder v1.1.0 only loads map files named `<id>_<Name>_<Explorable|Outpost>.json`. The GwAu3 plugin does not ship the rename list, so the leveler copies its `maps-rename.txt` into the plugin folder, renames the unpacked files, and then deletes the archive. The newest maps release with a `maps.rar` is used. Release 2.0.3 has none, so the download falls back to 2.0.1. The download is about 1.7 GB and the unpacked maps take about 14 GB. Windows uses tar, 7-Zip, or WinRAR. Wine uses the host's `bsdtar` or `unar`. v1.0.0 reads `maps.rar` as it is. A folder that is already unpacked is renamed on the next start, and the archive is not downloaded again.
3. Pick the character, click Start. The script binds the Guild Wars or Guild Wars Reforged window so key presses reach the client. Refresh reloads the logged-in character list.

The Quests list on the Leveler tab reads the live quest log. It sits under the log, lined up with the console. A quest appears there when it is picked up, shows Reward ready when the reward can be taken, and stays as Handed in after it leaves the log. The leveler stays on the current step while a quest that step must hand in is still in the log. A quest the route carries forward, such as A Formal Introduction after the secondary profession, stays listed and holds the later step that hands it in.

Completed steps are written to `Progress\<Character Name>.txt` next to the script, one line per step. The same file stores `# Current step: N` for the step that is running. If the script stops during step 5, that step stays current and the steps before it stay completed, so the next start continues at step 5. Click a row in the Progress list to set a different resume point. That records every step before the one you picked as completed.

A character with no progress file is checked from the quest log, map, and gear. The first unfinished step is written into the file and the run starts there. A character still on the first step is not written until that step finishes, so a quest log that has not loaded yet can be checked again on the next start.

**Inf Ident/Salvage Pick Up** is on the Consumables tab. Tick it to claim the infinite kits from the Purveyor after the Great Temple can be traveled to.

**Auto Sell** is off by default. Tick it to sell merchant-sellable drops in town. Materials and equipped armor and weapons stay in the bags. Kits, bags, and quest items stay as well. Full bags sell again on the same town visit so later loot can still be picked up.

The **Consumables** tab offers **Golden Egg**, **Birthday Cupcake**, **War Supplies**, **Fire Imp**, and **Inf Ident/Salvage Pick Up**. Each is off by default. A ticked sweet is used from bags 1-4 in explorables and missions, and used again when its effect runs out. Tick Fire Imp to use the Igneous Summoning Stone while no Fire Imp of yours is out. That stone only works below level 20. If it is missing, the leveler posts `/bonus` in chat while in town. A newer account receives the stone. An older account receives the [bonus weapons](https://wiki.guildwars.com/wiki/Bonus_item), and the stone only when that account unlocked it. Bonus weapons added by that `/bonus` are destroyed, and the Igneous Summoning Stone stays. The choices are saved in `Settings.ini`.

## Scope

1. Shing Jea start: secondary, Xunlai, weapon, monastery armor, starter armor, bags, and a Small Equipment Pack.
2. Minister Cho's Estate, then the Shing Jea skill trainer, then the Zaishen Minister Cho mission.
3. Island story: Lost Treasure, Tengu quests, Seitung armor, Zen Daijun, the second trainer visit, then the Zaishen Zen Daijun mission.
4. Kaineng: Marketplace, max armor, Search for a Cure, Master's Burden, Mox.
5. Eye of the North pool and heroes, then Gunnar's Hold, Kilroy Stonekin, and Punch-Out Extravaganza until level 20.
6. An Unwelcome Guest after level 20, then Lion's Arch, Kamadan, Consulate Docks, and Olias. Lion's Arch is map 55, or map 809 during Wintersday. Kamadan is map 449, or map 819 during Wintersday.
7. After Olias, unlock the remaining secondary professions at the Great Temple of Balthazar. The route ends after that step.
