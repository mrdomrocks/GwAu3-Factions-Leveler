#include-once

; Native Factions primary chain, from Mayhem in the Market through Imperial Sanctum.
; A Canthan character unlocks Vizunah Square from the Local Quarter. Zaishen Runner
; enters that quarter when the Foreign Quarter is still locked, then runs the
; story missions. The connecting quests are not in Zaishen Runner; this follows
; the quest marker and uses the same dialog encoding as the rest of the leveler
; (0x800000 + quest id * 256 + button).
; These steps sit after Farm Until Level 20 and before To Lion's Arch.

Global $g_h_StoryCheckbox = 0

; A character who already reached Lion's Arch has left this chain. Otherwise a step is
; done when the map it unlocks can be traveled to, and every step before that is done too.
Func Leveler_MarkStoryProgress($a_b_LionsArch)
	Local $i
	If Not Leveler_WantsFactionsStory() Or $a_b_LionsArch Then
		For $i = $LEVELER_STEP_STORY_FIRST To $LEVELER_STEP_STORY_LAST
			$g_ab_StepDone[$i] = True
		Next
		Return
	EndIf
	For $i = $LEVELER_STEP_STORY_FIRST To $LEVELER_STEP_STORY_LAST
		Local $l_s_Kind = "", $l_i_Quest = 0, $l_i_Map = 0, $l_s_Npc = "", $l_i_Unlock = 0, $l_s_Run = ""
		If Not Leveler_StorySpec($i, $l_s_Kind, $l_i_Quest, $l_i_Map, $l_s_Npc, $l_i_Unlock, $l_s_Run) Then ContinueLoop
		If $l_i_Unlock <> 0 And Map_IsMapUnlocked($l_i_Unlock) Then $g_ab_StepDone[$i] = True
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

Func Leveler_WantsFactionsStory()
	If $g_h_StoryCheckbox = 0 Then Return True
	Return GetChecked($g_h_StoryCheckbox)
EndFunc

; Accept 1, update 4, reward 7. 340 -> 0x815401, matching the recorded Threat Grows dialog.
Func Leveler_QuestDialogID($a_i_QuestID, $a_i_Button)
	Return 0x800000 + $a_i_QuestID * 256 + $a_i_Button
EndFunc

Func Leveler_Step_FactionsStory($a_i_Step)
	If Not Leveler_WantsFactionsStory() Then
		Out("[Story] Complete Factions Story is off. Skipping " & $g_as_StepNames[$a_i_Step] & ".")
		Return True
	EndIf
	Local $l_s_Kind = "", $l_i_Quest = 0, $l_i_Map = 0, $l_s_Npc = "", $l_i_Unlock = 0, $l_s_Run = ""
	If Not Leveler_StorySpec($a_i_Step, $l_s_Kind, $l_i_Quest, $l_i_Map, $l_s_Npc, $l_i_Unlock, $l_s_Run) Then Return True
	$g_s_CurrentHeader = $g_as_StepNames[$a_i_Step]
	Out("=== " & $g_s_CurrentHeader & " ===")
	If $l_i_Unlock <> 0 And Map_IsMapUnlocked($l_i_Unlock) Then
		Out("[Story] Map " & $l_i_Unlock & " is already unlocked.")
		Return True
	EndIf
	If $l_s_Kind = "mission" Then Return Leveler_StoryMission($l_s_Run, $l_i_Map, $l_i_Unlock)
	Return Leveler_StoryQuest($l_i_Quest, $l_i_Map, $l_s_Npc, $l_i_Unlock)
EndFunc

; One row of the native chain. Unlock map 0 means the quest leaving the log is enough.
Func Leveler_StorySpec($a_i_Step, ByRef $a_s_Kind, ByRef $a_i_Quest, ByRef $a_i_Map, ByRef $a_s_Npc, ByRef $a_i_Unlock, ByRef $a_s_Run)
	$a_s_Kind = ""
	$a_i_Quest = 0
	$a_i_Map = 0
	$a_s_Npc = ""
	$a_i_Unlock = 0
	$a_s_Run = ""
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
		Case $LEVELER_STEP_ORACLE
			$a_s_Kind = "quest"
			$a_i_Quest = $QUEST_ORACLE
			$a_i_Map = $MAP_DRAGONS_THROAT
			$a_s_Npc = "Gosuh"
			$a_i_Unlock = 0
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
		Case $LEVELER_STEP_EMPEROR
			$a_s_Kind = "quest"
			$a_i_Quest = $QUEST_EMPEROR
			$a_i_Map = $MAP_ZIN_KU
			$a_s_Npc = "Voice"
			$a_i_Unlock = 0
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
		Case $LEVELER_STEP_CITY
			$a_s_Kind = "quest"
			$a_i_Quest = $QUEST_CITY
			$a_i_Map = $MAP_ZOS_SHIVROS
			$a_s_Npc = "Herald"
			$a_i_Unlock = 0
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
		Case $LEVELER_STEP_HELTZER
			$a_s_Kind = "quest"
			$a_i_Quest = $QUEST_HELTZER
			$a_i_Map = $MAP_MAATU
			$a_s_Npc = "Jamei"
			$a_i_Unlock = $MAP_HELTZER
		Case $LEVELER_STEP_BEFRIEND
			$a_s_Kind = "quest"
			$a_i_Quest = $QUEST_BEFRIEND
			$a_i_Map = $MAP_HELTZER
			$a_s_Npc = "zu Heltzer"
			$a_i_Unlock = 0
		Case $LEVELER_STEP_DEFENDERS
			$a_s_Kind = "quest"
			$a_i_Quest = $QUEST_DEFENDERS
			$a_i_Map = $MAP_HELTZER
			$a_s_Npc = "zu Heltzer"
			$a_i_Unlock = $MAP_ETERNAL
		Case $LEVELER_STEP_ETERNAL
			$a_s_Kind = "mission"
			$a_s_Run = "Msn_RunEternalGrove"
			$a_i_Unlock = $MAP_UNWAKING_KURZICK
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
		Case $LEVELER_STEP_SANCTUM
			$a_s_Kind = "mission"
			$a_s_Run = "Msn_RunImperialSanctum"
			$a_i_Unlock = 0
		Case Else
			Return False
	EndSwitch
	Return True
EndFunc

Func Leveler_StoryMission($a_s_Run, $a_i_Outpost, $a_i_Unlock)
	If $a_i_Unlock <> 0 And Map_IsMapUnlocked($a_i_Unlock) Then Return True
	$g_b_MsnHardMode = False
	$g_b_TeamShiroRunner = False
	Local $l_b_Ok = Call($a_s_Run)
	If @error Then
		Out("[Story] " & $a_s_Run & " could not be called.")
		Return False
	EndIf
	If $l_b_Ok Then Return True
	If $a_i_Unlock <> 0 And Map_IsMapUnlocked($a_i_Unlock) Then Return True
	Return False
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
	Local $l_f_LastX = 0, $l_f_LastY = 0
	Local $l_h_Stuck = TimerInit()
	While TimerDiff($l_h_Limit) < 20 * 60000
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
		Local $l_f_X = Number(Quest_GetQuestInfo($a_i_Quest, "MarkerX"))
		Local $l_f_Y = Number(Quest_GetQuestInfo($a_i_Quest, "MarkerY"))
		If $l_f_X = $l_f_LastX And $l_f_Y = $l_f_LastY Then
			If TimerDiff($l_h_Stuck) > 90000 Then
				Out("[Story] Quest #" & $a_i_Quest & " marker has not moved.")
				Return False
			EndIf
		Else
			$l_f_LastX = $l_f_X
			$l_f_LastY = $l_f_Y
			$l_h_Stuck = TimerInit()
		EndIf
		Local $l_i_Npc = Leveler_NearestQuestNpc(500)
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

Func Leveler_StoryTalk($a_i_Quest, $a_i_Npc)
	Local $l_s_Name = Agent_GetAgentInfo($a_i_Npc, "Name")
	Local $l_b_Reward = Quest_GetQuestInfo($a_i_Quest, "IsCompleted")
	Local $l_i_Dialog = Leveler_QuestDialogID($a_i_Quest, $l_b_Reward ? 7 : 4)
	Out("[Story] Talking to " & $l_s_Name & " for quest #" & $a_i_Quest & ".")
	Agent_ChangeTarget($a_i_Npc)
	Sleep(150)
	Agent_GoNPC($a_i_Npc)
	Sleep(800)
	Ui_Dialog($l_i_Dialog)
	Sleep(400)
	; Guardsman Pei sends a native party into the Vizunah cinematic after the quest lines.
	If $a_i_Quest = $QUEST_MAYHEM And StringInStr($l_s_Name, "Pei") Then
		Ui_Dialog(0x800008)
		Sleep(300)
		Ui_Dialog(0x800009)
		Sleep(300)
		Ui_Dialog(0x80000B)
		Sleep(400)
	EndIf
	Return Not Leveler_IsWiped()
EndFunc
