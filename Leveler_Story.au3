#include-once

; Zaishen Factions completion, from Mayhem in the Market through Imperial Sanctum.
; A Canthan character enters Vizunah Square from the Local Quarter. Mission routes
; are the Zaishen Runner scripts, run in Normal Mode. Connecting quests follow the
; quest marker. Dialogs use 0x800000 + quest id * 256 + button.
; Both alliance paths run: Eternal Grove and Unwaking Waters, then Cavalon through
; Gyala Hatchery. Befriending either alliance needs 10,000 unspent faction, earned
; by repeating Arborstone or Boreas Seabed.
; These steps sit after Farm Until Level 20 and before To Lion's Arch.

; Accept 1, update 4, reward 7. 340 -> 0x815401, matching the recorded Threat Grows dialog.
Func Leveler_QuestDialogID($a_i_QuestID, $a_i_Button)
	Return 0x800000 + $a_i_QuestID * 256 + $a_i_Button
EndFunc

Func Leveler_KurzickFaction()
	Return World_GetWorldInfo("CurrentKurzick")
EndFunc

Func Leveler_LuxonFaction()
	Return World_GetWorldInfo("CurrentLuxon")
EndFunc

Func Leveler_MissionDone($a_i_Map)
	If $a_i_Map = 0 Then Return False
	Return World_MissionIsCompleted($a_i_Map)
EndFunc

; A later unlock means this step is finished. Imperial Sanctum has no later story map,
; so that step reads the mission completion bit.
Func Leveler_MarkStoryProgress()
	Local $i
	If Leveler_PlayerLevel() < 20 Then Return
	If Leveler_MissionDone($MAP_SANCTUM) Then
		For $i = $LEVELER_STEP_STORY_FIRST To $LEVELER_STEP_STORY_LAST
			$g_ab_StepDone[$i] = True
		Next
		Return
	EndIf
	For $i = $LEVELER_STEP_STORY_FIRST To $LEVELER_STEP_STORY_LAST
		Local $l_s_Kind = "", $l_i_Quest = 0, $l_i_Map = 0, $l_s_Npc = "", $l_i_Unlock = 0, $l_s_Run = "", $l_i_Mission = 0
		If Not Leveler_StorySpec($i, $l_s_Kind, $l_i_Quest, $l_i_Map, $l_s_Npc, $l_i_Unlock, $l_s_Run, $l_i_Mission) Then ContinueLoop
		If $l_i_Unlock <> 0 And Map_IsMapUnlocked($l_i_Unlock) Then $g_ab_StepDone[$i] = True
		If $l_i_Mission <> 0 And Leveler_MissionDone($l_i_Mission) Then $g_ab_StepDone[$i] = True
		If $l_i_Quest = $QUEST_BEFRIEND Or $l_i_Quest = $QUEST_BEFRIEND_LUXON Then
			If Leveler_StoryBefriendDone($l_i_Quest) Then $g_ab_StepDone[$i] = True
		ElseIf $l_i_Quest <> 0 And Leveler_QuestFinished($l_i_Quest) Then
			$g_ab_StepDone[$i] = True
		EndIf
	Next
	Local $l_b_Later = False
	For $i = $LEVELER_STEP_STORY_LAST To $LEVELER_STEP_STORY_FIRST Step -1
		If $g_ab_StepDone[$i] Then
			$l_b_Later = True
		ElseIf $l_b_Later Then
			$g_ab_StepDone[$i] = True
		EndIf
	Next
EndFunc

Func Leveler_Step_FactionsStory($a_i_Step)
	Local $l_s_Kind = "", $l_i_Quest = 0, $l_i_Map = 0, $l_s_Npc = "", $l_i_Unlock = 0, $l_s_Run = "", $l_i_Mission = 0
	If Not Leveler_StorySpec($a_i_Step, $l_s_Kind, $l_i_Quest, $l_i_Map, $l_s_Npc, $l_i_Unlock, $l_s_Run, $l_i_Mission) Then Return True
	$g_s_CurrentHeader = $g_as_StepNames[$a_i_Step]
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Leveler_StoryStepDone($l_i_Quest, $l_i_Unlock, $l_i_Mission) Then
		Out("[Story] " & $g_s_CurrentHeader & " is already finished.")
		Return True
	EndIf
	If $l_s_Kind = "mission" Then Return Leveler_StoryMission($l_s_Run, $l_i_Unlock, $l_i_Mission)
	If $l_s_Kind = "faction" Then Return Leveler_StoryFaction($l_i_Quest, $l_i_Map, $l_s_Npc, $l_s_Run)
	Return Leveler_StoryQuest($l_i_Quest, $l_i_Map, $l_s_Npc, $l_i_Unlock)
EndFunc

Func Leveler_StoryStepDone($a_i_Quest, $a_i_Unlock, $a_i_Mission)
	If $a_i_Unlock <> 0 And Map_IsMapUnlocked($a_i_Unlock) Then Return True
	If $a_i_Mission <> 0 And Leveler_MissionDone($a_i_Mission) Then Return True
	If $a_i_Quest = $QUEST_BEFRIEND Or $a_i_Quest = $QUEST_BEFRIEND_LUXON Then Return Leveler_StoryBefriendDone($a_i_Quest)
	If $a_i_Quest <> 0 And $a_i_Unlock = 0 And $a_i_Mission = 0 And Leveler_QuestFinished($a_i_Quest) Then Return True
	Return False
EndFunc

; Befriending has no unlock map of its own. The next quest, or the map that quest opens, means it was handed in.
Func Leveler_StoryBefriendDone($a_i_Quest)
	If Leveler_QuestFinished($a_i_Quest) Then Return True
	If Leveler_HasQuest($a_i_Quest) Or Leveler_QuestNeedsHandIn($a_i_Quest) Then Return False
	If $a_i_Quest = $QUEST_BEFRIEND_LUXON Then
		If Leveler_HasQuest($QUEST_STOLEN_EGGS) Or Leveler_QuestFinished($QUEST_STOLEN_EGGS) Then Return True
		If Map_IsMapUnlocked($MAP_GYALA) Then Return True
		Return False
	EndIf
	If Leveler_HasQuest($QUEST_DEFENDERS) Or Leveler_QuestFinished($QUEST_DEFENDERS) Then Return True
	If Map_IsMapUnlocked($MAP_ETERNAL) Then Return True
	Return False
EndFunc

; Mayhem, or a mainland mission unlock, means Search for a Cure is already behind this character.
Func Leveler_StoryStarted()
	If Leveler_HasQuest($QUEST_MAYHEM) Or Leveler_QuestNeedsHandIn($QUEST_MAYHEM) Then Return True
	If Map_IsMapUnlocked($MAP_VIZUNAH_LOCAL) Or Map_IsMapUnlocked($MAP_VIZUNAH_FOREIGN) Then Return True
	If Leveler_MissionDone($MAP_SANCTUM) Then Return True
	Return False
EndFunc

; One row of the Zaishen completion chain.
; Unlock map 0 and mission 0 means the quest leaving the log is enough.
Func Leveler_StorySpec($a_i_Step, ByRef $a_s_Kind, ByRef $a_i_Quest, ByRef $a_i_Map, ByRef $a_s_Npc, ByRef $a_i_Unlock, ByRef $a_s_Run, ByRef $a_i_Mission)
	$a_s_Kind = ""
	$a_i_Quest = 0
	$a_i_Map = 0
	$a_s_Npc = ""
	$a_i_Unlock = 0
	$a_s_Run = ""
	$a_i_Mission = 0
	Switch $a_i_Step
		Case $LEVELER_STEP_MAYHEM
			$a_s_Kind = "quest"
			$a_i_Quest = $QUEST_MAYHEM
			$a_i_Map = $MAP_KAINENG_DOCKS
			$a_s_Npc = "Greico"
			$a_i_Unlock = $MAP_VIZUNAH_LOCAL
		Case $LEVELER_STEP_VIZUNAH
			$a_s_Kind = "mission"
			$a_s_Run = "Msn_RunVizunahSquare"
			$a_i_Unlock = $MAP_DRAGONS_THROAT
			$a_i_Mission = $MAP_VIZUNAH_MISSION
		Case $LEVELER_STEP_ORACLE
			$a_s_Kind = "quest"
			$a_i_Quest = $QUEST_ORACLE
			$a_i_Map = $MAP_DRAGONS_THROAT
			$a_s_Npc = "Gosuh"
		Case $LEVELER_STEP_CLOSER
			$a_s_Kind = "quest"
			$a_i_Quest = $QUEST_CLOSER
			$a_i_Map = $MAP_BUKDEK
			$a_s_Npc = "Nika"
			$a_i_Unlock = $MAP_NAHPUI
		Case $LEVELER_STEP_NAHPUI
			$a_s_Kind = "mission"
			$a_s_Run = "Msn_RunNahpuiQuarter"
			$a_i_Unlock = $MAP_SENJI
			$a_i_Mission = $MAP_NAHPUI
		Case $LEVELER_STEP_TO_TAHNNAKAI
			$a_s_Kind = "quest"
			$a_i_Quest = $QUEST_TO_TAHNNAKAI
			$a_i_Map = $MAP_SENJI
			$a_s_Npc = "Adept Kai"
			$a_i_Unlock = $MAP_TAHNNAKAI
		Case $LEVELER_STEP_TAHNNAKAI
			$a_s_Kind = "mission"
			$a_s_Run = "Msn_RunTahnnakaiTemple"
			$a_i_Unlock = $MAP_ZIN_KU
			$a_i_Mission = $MAP_TAHNNAKAI
		Case $LEVELER_STEP_EMPEROR
			$a_s_Kind = "quest"
			$a_i_Quest = $QUEST_EMPEROR
			$a_i_Map = $MAP_ZIN_KU
			$a_s_Npc = "Voice"
		Case $LEVELER_STEP_DAUGHTER
			$a_s_Kind = "quest"
			$a_i_Quest = $QUEST_DAUGHTER
			$a_i_Map = $MAP_ZIN_KU
			$a_s_Npc = "Voice"
			$a_i_Unlock = $MAP_ARBORSTONE
		Case $LEVELER_STEP_ARBORSTONE
			$a_s_Kind = "mission"
			$a_s_Run = "Msn_RunArborstone"
			$a_i_Unlock = $MAP_ALTRUMM
			$a_i_Mission = $MAP_ARBORSTONE
		Case $LEVELER_STEP_CONVOCATION
			$a_s_Kind = "quest"
			$a_i_Quest = $QUEST_CONVOCATION
			$a_i_Map = $MAP_ALTRUMM
			$a_s_Npc = "Amara"
			$a_i_Unlock = $MAP_BOREAS
		Case $LEVELER_STEP_BOREAS
			$a_s_Kind = "mission"
			$a_s_Run = "Msn_RunBoreasSeabed"
			$a_i_Unlock = $MAP_ZOS_SHIVROS
			$a_i_Mission = $MAP_BOREAS
		Case $LEVELER_STEP_CITY
			$a_s_Kind = "quest"
			$a_i_Quest = $QUEST_CITY
			$a_i_Map = $MAP_ZOS_SHIVROS
			$a_s_Npc = "Herald"
		Case $LEVELER_STEP_SEWERS
			$a_s_Kind = "quest"
			$a_i_Quest = $QUEST_SEWERS
			$a_i_Map = $MAP_RAISU_PAVILION
			$a_s_Npc = "Hand"
			$a_i_Unlock = $MAP_SUNJIANG
		Case $LEVELER_STEP_SUNJIANG
			$a_s_Kind = "mission"
			$a_s_Run = "Msn_RunSunjiangDistrict"
			$a_i_Unlock = $MAP_MAATU
			$a_i_Mission = $MAP_SUNJIANG
		Case $LEVELER_STEP_HELTZER
			$a_s_Kind = "quest"
			$a_i_Quest = $QUEST_HELTZER
			$a_i_Map = $MAP_MAATU
			$a_s_Npc = "Jamei"
			$a_i_Unlock = $MAP_HELTZER
		Case $LEVELER_STEP_BEFRIEND
			$a_s_Kind = "faction"
			$a_i_Quest = $QUEST_BEFRIEND
			$a_i_Map = $MAP_HELTZER
			$a_s_Npc = "zu Heltzer"
			$a_s_Run = "Msn_RunArborstone"
		Case $LEVELER_STEP_DEFENDERS
			$a_s_Kind = "quest"
			$a_i_Quest = $QUEST_DEFENDERS
			$a_i_Map = $MAP_HELTZER
			$a_s_Npc = "zu Heltzer"
			$a_i_Unlock = $MAP_ETERNAL
		Case $LEVELER_STEP_ETERNAL
			$a_s_Kind = "mission"
			$a_s_Run = "Msn_RunEternalGrove"
			$a_i_Unlock = $MAP_VASBURG
			$a_i_Mission = $MAP_ETERNAL
		Case $LEVELER_STEP_WHIRLPOOL
			$a_s_Kind = "quest"
			$a_i_Quest = $QUEST_WHIRLPOOL
			$a_i_Map = $MAP_VASBURG
			$a_s_Npc = "Durheim"
			$a_i_Unlock = $MAP_UNWAKING_KURZICK
		Case $LEVELER_STEP_UNWAKING
			$a_s_Kind = "mission"
			$a_s_Run = "Msn_RunUnwakingWaters"
			$a_i_Unlock = $MAP_HARVEST
			$a_i_Mission = $MAP_UNWAKING_MISSION
		Case $LEVELER_STEP_CAVALON
			$a_s_Kind = "quest"
			$a_i_Quest = $QUEST_CAVALON
			$a_i_Map = $MAP_MAATU
			$a_s_Npc = "Jamei"
			$a_i_Unlock = $MAP_CAVALON
		Case $LEVELER_STEP_BEFRIEND_LUXON
			$a_s_Kind = "faction"
			$a_i_Quest = $QUEST_BEFRIEND_LUXON
			$a_i_Map = $MAP_CAVALON
			$a_s_Npc = "Rhea"
			$a_s_Run = "Msn_RunBoreasSeabed"
		Case $LEVELER_STEP_STOLEN_EGGS
			$a_s_Kind = "quest"
			$a_i_Quest = $QUEST_STOLEN_EGGS
			$a_i_Map = $MAP_CAVALON
			$a_s_Npc = "Rhea"
			$a_i_Unlock = $MAP_GYALA
		Case $LEVELER_STEP_GYALA
			$a_s_Kind = "mission"
			$a_s_Run = "Msn_RunGyalaHatchery"
			$a_i_Unlock = $MAP_LEVIATHAN
			$a_i_Mission = $MAP_GYALA
		Case $LEVELER_STEP_PALACE_QUEST
			$a_s_Kind = "quest"
			$a_i_Quest = $QUEST_PALACE
			$a_i_Map = $MAP_HARVEST
			$a_s_Npc = "Kuunavang"
			$a_i_Unlock = $MAP_RAISU
		Case $LEVELER_STEP_RAISU
			$a_s_Kind = "mission"
			$a_s_Run = "Msn_RunRaisuPalace"
			$a_i_Unlock = $MAP_SANCTUM
			$a_i_Mission = $MAP_RAISU
		Case $LEVELER_STEP_SANCTUM
			$a_s_Kind = "mission"
			$a_s_Run = "Msn_RunImperialSanctum"
			$a_i_Mission = $MAP_SANCTUM
		Case Else
			Return False
	EndSwitch
	Return True
EndFunc

Func Leveler_StoryMission($a_s_Run, $a_i_Unlock, $a_i_Mission)
	If Leveler_StoryStepDone(0, $a_i_Unlock, $a_i_Mission) Then Return True
	$g_b_MsnHardMode = False
	$g_b_TeamShiroRunner = False
	; Shiro teleports henchmen and that spawns more foes. Leave them in the outpost,
	; then rezone so Enter Challenge is not sent in the same instance as the kick.
	If $a_s_Run = "Msn_RunImperialSanctum" Then
		If Not Leveler_StoryDropHenchmen($MAP_SANCTUM) Then Return False
	EndIf
	Local $l_b_Ok = Call($a_s_Run)
	If @error Then
		Out("[Story] " & $a_s_Run & " could not be called.")
		Return False
	EndIf
	If $l_b_Ok Then Return True
	If Leveler_StoryStepDone(0, $a_i_Unlock, $a_i_Mission) Then Return True
	Return False
EndFunc

Func Leveler_StoryDropHenchmen($a_i_Outpost)
	If Not Map_IsMapUnlocked($a_i_Outpost) Then Return False
	If Map_GetMapID() <> $a_i_Outpost Or Not Map_GetInstanceInfo("IsOutpost") Then
		If Not Leveler_Travel($a_i_Outpost) Then Return False
	EndIf
	If Leveler_HenchmanCount() > 0 Then
		Out("[Story] Leaving henchmen in Imperial Sanctum. Shiro teleports them.")
		Party_LeaveGroup(True)
		Sleep(800)
		If Not Leveler_Travel($a_i_Outpost, True) Then Return False
	EndIf
	Return Map_GetMapID() = $a_i_Outpost And Map_GetInstanceInfo("IsOutpost")
EndFunc

; Befriending needs 10,000 unspent faction. Repeat the alliance mission until that
; is in hand, then take the reward. The faction is not spent by the hand-in.
Func Leveler_StoryFaction($a_i_Quest, $a_i_Map, $a_s_Npc, $a_s_Run)
	If Leveler_StoryBefriendDone($a_i_Quest) Then Return True
	If Not Leveler_HasQuest($a_i_Quest) And Not Leveler_QuestNeedsHandIn($a_i_Quest) Then
		If Not Leveler_StoryAccept($a_i_Quest, $a_i_Map, $a_s_Npc) Then Return False
		If Leveler_StoryBefriendDone($a_i_Quest) Then Return True
		If Not Leveler_HasQuest($a_i_Quest) And Not Leveler_QuestNeedsHandIn($a_i_Quest) Then Return False
	EndIf
	Local $l_i_Have = Leveler_StoryFactionHave($a_i_Quest)
	Local $l_i_Runs = 0
	While $l_i_Have < $FACTION_BEFRIEND And $l_i_Runs < 16
		If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
		Out("[Story] " & Leveler_StoryFactionName($a_i_Quest) & " faction " & $l_i_Have & "/" & $FACTION_BEFRIEND & ". Repeating the alliance mission.")
		$g_b_MsnHardMode = False
		Local $l_i_Before = $l_i_Have
		Local $l_b_Ok = Call($a_s_Run)
		If @error Or Not $l_b_Ok Then
			Out("[Story] Faction mission " & $a_s_Run & " did not finish.")
			Return False
		EndIf
		$l_i_Runs += 1
		Sleep(1500)
		$l_i_Have = Leveler_StoryFactionHave($a_i_Quest)
		If $l_i_Have <= $l_i_Before Then
			Out("[Story] " & Leveler_StoryFactionName($a_i_Quest) & " faction did not rise after that mission.")
			Return False
		EndIf
	WEnd
	If $l_i_Have < $FACTION_BEFRIEND Then
		Out("[Story] Still short of " & $FACTION_BEFRIEND & " " & Leveler_StoryFactionName($a_i_Quest) & " faction.")
		Return False
	EndIf
	Return Leveler_StoryHandIn($a_i_Quest, $a_i_Map, $a_s_Npc)
EndFunc

Func Leveler_StoryFactionHave($a_i_Quest)
	If $a_i_Quest = $QUEST_BEFRIEND_LUXON Then Return Leveler_LuxonFaction()
	Return Leveler_KurzickFaction()
EndFunc

Func Leveler_StoryFactionName($a_i_Quest)
	If $a_i_Quest = $QUEST_BEFRIEND_LUXON Then Return "Luxon"
	Return "Kurzick"
EndFunc

Func Leveler_StoryHandIn($a_i_Quest, $a_i_Map, $a_s_Npc)
	If Leveler_QuestFinished($a_i_Quest) Then Return True
	If $a_i_Map <> 0 And Map_GetMapID() <> $a_i_Map Then
		If Not Leveler_Travel($a_i_Map) Then Return False
	EndIf
	Local $l_i_Npc = Leveler_GetAgentByName($a_s_Npc)
	If $l_i_Npc = 0 Then
		Out("[Story] Could not find " & $a_s_Npc & " to hand in quest #" & $a_i_Quest & ".")
		Return False
	EndIf
	If Not Leveler_StoryTalk($a_i_Quest, $l_i_Npc) Then Return False
	Sleep(800)
	Return Leveler_QuestFinished($a_i_Quest) Or Not Leveler_HasQuest($a_i_Quest)
EndFunc

; Follow the marker until the unlock map is open, or the quest leaves the log when no map is required.
Func Leveler_StoryQuest($a_i_Quest, $a_i_GiverMap, $a_s_Npc, $a_i_Unlock)
	If $a_i_Unlock <> 0 And Map_IsMapUnlocked($a_i_Unlock) Then Return True
	Local $l_b_Seen = Leveler_HasQuest($a_i_Quest) Or Leveler_QuestNeedsHandIn($a_i_Quest)
	If Not $l_b_Seen Then
		If Not Leveler_StoryAccept($a_i_Quest, $a_i_GiverMap, $a_s_Npc) Then Return False
		$l_b_Seen = True
	EndIf
	If Map_GetInstanceInfo("IsOutpost") Then Leveler_StoryHenchmen()
	Local $l_h_Limit = TimerInit()
	Local $l_f_LastX = Agent_GetAgentInfo(-2, "X"), $l_f_LastY = Agent_GetAgentInfo(-2, "Y")
	Local $l_h_Stuck = TimerInit()
	While TimerDiff($l_h_Limit) < 25 * 60000
		If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
		If $a_i_Unlock <> 0 And (Map_IsMapUnlocked($a_i_Unlock) Or Map_GetMapID() = $a_i_Unlock) Then Return True
		If Game_GetGameInfo("IsCinematic") Or Leveler_InCinematic() Then
			Cinematic_SkipCinematic()
			Sleep(500)
			ContinueLoop
		EndIf
		If Map_GetInstanceInfo("IsLoading") Then
			Sleep(250)
			ContinueLoop
		EndIf
		If $l_b_Seen And Not Leveler_HasQuest($a_i_Quest) And Not Leveler_QuestNeedsHandIn($a_i_Quest) Then
			If $a_i_Unlock = 0 Or Map_IsMapUnlocked($a_i_Unlock) Then Return True
		EndIf
		If Not Leveler_HasQuest($a_i_Quest) And Not Leveler_QuestNeedsHandIn($a_i_Quest) Then Return False
		Ui_ActiveQuest($a_i_Quest)
		Quest_RequestInfos($a_i_Quest)
		Sleep(150)
		If Map_GetInstanceInfo("IsOutpost") And Leveler_HenchmanCount() < 3 Then Leveler_StoryHenchmen()
		If $a_i_Quest = $QUEST_STOLEN_EGGS Then Leveler_StoryPickBundle()
		Local $l_i_MapTo = Quest_GetQuestInfo($a_i_Quest, "MapTo")
		If $l_i_MapTo <> 0 And $l_i_MapTo <> Map_GetMapID() And Map_IsMapUnlocked($l_i_MapTo) Then
			Out("[Story] Quest #" & $a_i_Quest & " marker is on map " & $l_i_MapTo & ".")
			If Not Leveler_Travel($l_i_MapTo) Then Return False
			ContinueLoop
		EndIf
		Local $l_f_X = Number(Quest_GetQuestInfo($a_i_Quest, "MarkerX"))
		Local $l_f_Y = Number(Quest_GetQuestInfo($a_i_Quest, "MarkerY"))
		; The marker stays put while the character walks to it. Stuck means the character has not moved.
		Local $l_f_Px = Agent_GetAgentInfo(-2, "X")
		Local $l_f_Py = Agent_GetAgentInfo(-2, "Y")
		If Abs($l_f_Px - $l_f_LastX) < 40 And Abs($l_f_Py - $l_f_LastY) < 40 Then
			If TimerDiff($l_h_Stuck) > 120000 Then
				Out("[Story] Quest #" & $a_i_Quest & " has not moved the character.")
				Return False
			EndIf
		Else
			$l_f_LastX = $l_f_Px
			$l_f_LastY = $l_f_Py
			$l_h_Stuck = TimerInit()
		EndIf
		Local $l_i_Npc = Leveler_NearestQuestNpc(500)
		If $l_i_Npc = 0 Then $l_i_Npc = Leveler_StoryTravelNpc()
		If $l_i_Npc <> 0 And Agent_GetDistance($l_i_Npc) < 350 Then
			If Not Leveler_StoryTalk($a_i_Quest, $l_i_Npc) Then Return False
			ContinueLoop
		EndIf
		If $l_f_X = 0 And $l_f_Y = 0 Then
			Sleep(500)
			ContinueLoop
		EndIf
		If Not Leveler_MoveTo($l_f_X, $l_f_Y, True) And Map_GetMapID() <> 0 Then
			If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
		EndIf
	WEnd
	Out("[Story] Quest #" & $a_i_Quest & " is still open.")
	Return False
EndFunc

Func Leveler_StoryAccept($a_i_Quest, $a_i_Map, $a_s_Npc)
	; Nika (Closer to the Stars) stands in Bukdek Byway, an explorable. Accept there
	; when Finding The Oracle just ended on her. Town givers are map-traveled to.
	Local $l_i_Npc = Leveler_GetAgentByName($a_s_Npc)
	If $l_i_Npc = 0 And $a_i_Map <> 0 And Map_GetMapID() <> $a_i_Map Then
		Out("[Story] Travelling to map " & $a_i_Map & " for quest #" & $a_i_Quest & ".")
		If Not Leveler_Travel($a_i_Map) Then
			Sleep(1500)
			Return False
		EndIf
		$l_i_Npc = Leveler_GetAgentByName($a_s_Npc)
	EndIf
	If Map_GetInstanceInfo("IsOutpost") Then Leveler_StoryHenchmen()
	If $l_i_Npc = 0 Then $l_i_Npc = Leveler_GetAgentByName($a_s_Npc)
	If $l_i_Npc = 0 Then
		Out("[Story] Could not find " & $a_s_Npc & " for quest #" & $a_i_Quest & ".")
		Sleep(1500)
		Return False
	EndIf
	Out("[Story] Accepting quest #" & $a_i_Quest & " from " & $a_s_Npc & ".")
	Agent_ChangeTarget($l_i_Npc)
	Sleep(150)
	If Agent_GetDistance($l_i_Npc) > 200 Then
		If Not Leveler_MoveTo(Agent_GetAgentInfo($l_i_Npc, "X"), Agent_GetAgentInfo($l_i_Npc, "Y"), False) Then Return False
	EndIf
	Agent_GoNPC($l_i_Npc)
	Sleep(800)
	Ui_Dialog(Leveler_QuestDialogID($a_i_Quest, 1))
	Local $l_h_Wait = TimerInit()
	While TimerDiff($l_h_Wait) < 5000
		If Leveler_HasQuest($a_i_Quest) Then
			Ui_ActiveQuest($a_i_Quest)
			Return True
		EndIf
		Sleep(200)
	WEnd
	; The giver is no longer offering it. The previous step already finished, so this one is done.
	If Not Agent_GetAgentInfo($l_i_Npc, "HasQuest") Then
		Out("[Story] " & $a_s_Npc & " is not offering quest #" & $a_i_Quest & ". Moving on.")
		Return True
	EndIf
	Out("[Story] Quest #" & $a_i_Quest & " did not enter the log.")
	Sleep(1500)
	Return False
EndFunc

Func Leveler_StoryHenchmen()
	If Not Map_GetInstanceInfo("IsOutpost") Then Return
	$g_b_CombatMode = True
	Ui_SetDifficulty(False)
	Leveler_PrepareMissionParty()
EndFunc

Func Leveler_NearestQuestNpc($a_f_Range = 400)
	Local $l_i_Best = 0
	Local $l_f_Best = $a_f_Range
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $i
	For $i = 1 To $l_i_Max - 1
		If Not Leveler_IsTalkNpc($i) Then ContinueLoop
		If Not Agent_GetAgentInfo($i, "HasQuest") Then ContinueLoop
		Local $l_f_Dist = Agent_GetDistance($i)
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $i
		EndIf
	Next
	Return $l_i_Best
EndFunc

; Travel guards do not always carry the quest icon. Talk when one is close.
Func Leveler_StoryTravelNpc()
	Local $l_as_Name[6] = ["Oldrich", "Bencis", "Jorg", "Attis", "Gratian", "Pei"]
	Local $i
	For $i = 0 To 5
		Local $l_i_Npc = Leveler_GetAgentByName($l_as_Name[$i])
		If $l_i_Npc <> 0 And Agent_GetDistance($l_i_Npc) < 400 Then Return $l_i_Npc
	Next
	Return 0
EndFunc

Func Leveler_StoryTalk($a_i_Quest, $a_i_Npc)
	Local $l_s_Name = Agent_GetAgentInfo($a_i_Npc, "Name")
	Local $l_b_Reward = Quest_GetQuestInfo($a_i_Quest, "IsCompleted")
	Local $l_i_Dialog = Leveler_QuestDialogID($a_i_Quest, $l_b_Reward ? 7 : 4)
	Out("[Story] Talking to " & $l_s_Name & " for quest #" & $a_i_Quest & ".")
	Agent_ChangeTarget($a_i_Npc)
	Sleep(150)
	If Agent_GetDistance($a_i_Npc) > 200 Then
		If Not Leveler_MoveTo(Agent_GetAgentInfo($a_i_Npc, "X"), Agent_GetAgentInfo($a_i_Npc, "Y"), False) Then Return False
	EndIf
	Agent_GoNPC($a_i_Npc)
	Sleep(800)
	Ui_Dialog($l_i_Dialog)
	Sleep(400)
	; Gate guards and Guardsman Pei use the same travel replies as Guard Tsukaro.
	If Leveler_StoryIsTravelNpc($l_s_Name) Then
		Ui_Dialog(0x800008)
		Sleep(300)
		Ui_Dialog(0x800009)
		Sleep(300)
		Ui_Dialog(0x80000B)
		Sleep(400)
	EndIf
	Return Not Leveler_IsWiped()
EndFunc

Func Leveler_StoryIsTravelNpc($a_s_Name)
	If StringInStr($a_s_Name, "Pei") Then Return True
	If StringInStr($a_s_Name, "Oldrich") Then Return True
	If StringInStr($a_s_Name, "Bencis") Then Return True
	If StringInStr($a_s_Name, "Jorg") Then Return True
	If StringInStr($a_s_Name, "Attis") Then Return True
	If StringInStr($a_s_Name, "Gratian") Then Return True
	Return False
EndFunc

; Stolen Eggs: pick up the chest once the bandits are down.
Func Leveler_StoryPickBundle()
	If Item_GetInventoryInfo("BundlePtr") <> 0 Then Return
	Local $l_a_Items = Item_GetItemArray()
	If Not IsArray($l_a_Items) Then Return
	Local $l_i_Best = 0
	Local $l_f_Best = 1200
	Local $i
	For $i = 1 To $l_a_Items[0]
		Local $l_i_Agent = Item_GetItemInfoByPtr($l_a_Items[$i], "AgentID")
		If $l_i_Agent = 0 Then ContinueLoop
		Local $l_f_Dist = Agent_GetDistance($l_i_Agent)
		If $l_f_Dist >= $l_f_Best Then ContinueLoop
		$l_f_Best = $l_f_Dist
		$l_i_Best = $l_i_Agent
	Next
	If $l_i_Best = 0 Then Return
	Out("[Story] Picking up the Stolen Eggs chest.")
	If Agent_GetDistance($l_i_Best) > 150 Then
		Leveler_MoveTo(Agent_GetAgentInfo($l_i_Best, "X"), Agent_GetAgentInfo($l_i_Best, "Y"), True)
	EndIf
	Item_PickUpItem($l_i_Best)
	Sleep(600)
EndFunc
