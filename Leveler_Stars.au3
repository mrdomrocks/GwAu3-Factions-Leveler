#include-once

; Mayhem in the Market through Nahpui Quarter.
; Portal exits use the Pathfinder travel portals. NPC walks follow the Py4GW We no Su route.
; These steps run after Unlock Olias and before the optional secondary unlock.

#Region Stars Progress

; Maps that only open once the Canthan story has left The Marketplace.
Func Leveler_IsStarsChainMap($a_i_Map = -1)
	If $a_i_Map < 0 Then $a_i_Map = Map_GetMapID()
	Switch $a_i_Map
		Case $MAP_UNDERCITY, $MAP_VIZUNAH, $MAP_VIZUNAH_MISSION, $MAP_DRAGONS_THROAT, $MAP_SHADOWS_PASSAGE, $MAP_NAHPUI, $MAP_NAHPUI_MISSION, $MAP_SENJI
			Return True
	EndSwitch
	Return False
EndFunc

Func Leveler_MayhemDone()
	If Leveler_HasIncompleteQuest($QUEST_MAYHEM) Then Return False
	If Leveler_VizunahDone() Then Return True
	If Leveler_IsQuestDone($QUEST_MAYHEM) Or Leveler_QuestFinished($QUEST_MAYHEM) Then Return True
	If Map_IsMapUnlocked($MAP_VIZUNAH) And Not Leveler_QuestNeedsHandIn($QUEST_MAYHEM) Then Return True
	Return False
EndFunc

Func Leveler_VizunahDone()
	If Leveler_OracleDone() Then Return True
	If Map_IsMapUnlocked($MAP_DRAGONS_THROAT) Then Return True
	Local $l_i_Map = Map_GetMapID()
	If $l_i_Map = $MAP_DRAGONS_THROAT Or $l_i_Map = $MAP_SHADOWS_PASSAGE Then Return True
	Return False
EndFunc

Func Leveler_OracleDone()
	If Leveler_HasIncompleteQuest($QUEST_FINDING_ORACLE) Then Return False
	If Leveler_CloserStarsDone() Then Return True
	If Leveler_HasQuest($QUEST_CLOSER_STARS) Or Leveler_QuestNeedsHandIn($QUEST_CLOSER_STARS) Then Return True
	If Leveler_IsQuestDone($QUEST_FINDING_ORACLE) Or Leveler_QuestFinished($QUEST_FINDING_ORACLE) Then Return True
	Return False
EndFunc

Func Leveler_CloserStarsDone()
	If Leveler_HasIncompleteQuest($QUEST_CLOSER_STARS) Then Return False
	If Leveler_NahpuiDone() Then Return True
	If Leveler_IsQuestDone($QUEST_CLOSER_STARS) Or Leveler_QuestFinished($QUEST_CLOSER_STARS) Then Return True
	If Map_IsMapUnlocked($MAP_NAHPUI) And Not Leveler_QuestNeedsHandIn($QUEST_CLOSER_STARS) Then Return True
	Return False
EndFunc

Func Leveler_NahpuiDone()
	If Map_IsMapUnlocked($MAP_SENJI) Then Return True
	If Map_GetMapID() = $MAP_SENJI Then Return True
	Return False
EndFunc

#EndRegion Stars Progress

#Region Stars Helpers

; Three henchmen beside the hero team. Party size on these maps is 8.
Func Leveler_StarsHenchThree()
	Local $l_ai_All = Leveler_HenchmenForMap()
	Local $l_ai_Three[3]
	Local $i
	For $i = 0 To 2
		If $i < UBound($l_ai_All) Then
			$l_ai_Three[$i] = $l_ai_All[$i]
		Else
			$l_ai_Three[$i] = $i + 1
		EndIf
	Next
	Return $l_ai_Three
EndFunc

; In an outpost, check the hero team and three henchmen. Add only who is missing.
; In an explorable, keep the party and cache the bar.
Func Leveler_StarsPrepareParty()
	If Leveler_IsOutpost() Then
		Local $l_ai_Hench = Leveler_StarsHenchThree()
		Leveler_PrepareHeroTeam($l_ai_Hench, True)
		Return True
	EndIf
	If Leveler_InFightInstance() Then Return Leveler_CacheUtilityAIForMap(Map_GetMapID())
	Return True
EndFunc

; Leave the mission outpost and travel back so Enter Challenge is not sent in the instance that just changed the party.
Func Leveler_StarsSettleMission($a_i_Outpost)
	If Leveler_InMissionInstance($a_i_Outpost) Then Return True
	If Map_GetMapID() <> $a_i_Outpost Or Not Leveler_IsOutpost() Then
		If Not Leveler_Travel($a_i_Outpost) Then Return False
	EndIf
	Out("[Step] Party stays as it is. Traveling out and back before the mission")
	If Not Leveler_Travel($MAP_MARKETPLACE) Then Return False
	If Not Leveler_WaitMissionSettle(5000) Then Return False
	If Not Leveler_Travel($a_i_Outpost) Then Return False
	If Map_GetMapID() <> $a_i_Outpost Or Not Leveler_IsOutpost() Then
		Out("[Step] Map travel did not return to outpost " & $a_i_Outpost & " (map " & Map_GetMapID() & ")")
		Return False
	EndIf
	If Not Leveler_WaitMissionSettle(15000) Then Return False
	Return True
EndFunc

; Walk to X/Y and send one dialog. Used for quest steps and zone confirms.
Func Leveler_StarsDialog($a_f_X, $a_f_Y, $a_i_Dialog, $a_b_Combat = True)
	Local $l_i_Start = Map_GetMapID()
	If Not Leveler_MoveTo($a_f_X, $a_f_Y, $a_b_Combat) Then
		If Map_GetMapID() <> $l_i_Start Then Return True
		Out("[Step] Could not reach " & Round($a_f_X) & ", " & Round($a_f_Y))
		Return False
	EndIf
	If Map_GetMapID() <> $l_i_Start Then Return True
	If Not Leveler_InteractNpcAt($a_f_X, $a_f_Y, $a_b_Combat) Then Return False
	Ui_Dialog($a_i_Dialog)
	Sleep(800)
	Return True
EndFunc

; Nearest living NPC or ally whose name contains the string.
; Quest allies such as Jinzo can use ally allegiance, so the town-NPC filter is skipped.
Func Leveler_GetNamedAgentNear($a_s_Name, $a_f_X, $a_f_Y, $a_f_Range = 1200)
	Local $l_i_Best = 0
	Local $l_f_Best = $a_f_Range
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $i
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		If Agent_GetAgentInfo($i, "IsDead") Then ContinueLoop
		If Not Agent_GetAgentInfo($i, "IsNPC") Then ContinueLoop
		Local $l_i_Allegiance = Agent_GetAgentInfo($i, "Allegiance")
		If $l_i_Allegiance <> $GC_I_ALLEGIANCE_NPC And $l_i_Allegiance <> $GC_I_ALLEGIANCE_ALLY Then ContinueLoop
		If StringInStr(Agent_GetAgentInfo($i, "Name"), $a_s_Name) = 0 Then ContinueLoop
		Local $l_f_Dist = Agent_GetDistanceToXY($a_f_X, $a_f_Y, $i)
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $i
		EndIf
	Next
	Return $l_i_Best
EndFunc

; Walk to the NPC and send one dialog to that named character.
Func Leveler_StarsNamedDialog($a_s_Name, $a_f_X, $a_f_Y, $a_i_Dialog)
	Local $l_i_Start = Map_GetMapID()
	If Not Leveler_MoveTo($a_f_X, $a_f_Y, True) Then
		If Map_GetMapID() <> $l_i_Start Then Return True
		Out("[Step] Could not reach " & $a_s_Name & " at " & Round($a_f_X) & ", " & Round($a_f_Y))
		Return False
	EndIf
	If Map_GetMapID() <> $l_i_Start Then Return True
	Local $l_i_Npc = Leveler_GetNamedAgentNear($a_s_Name, $a_f_X, $a_f_Y)
	If $l_i_Npc = 0 Then
		Out("[Step] " & $a_s_Name & " was not found at " & Round($a_f_X) & ", " & Round($a_f_Y))
		Return False
	EndIf
	Out("[Step] Speaking with " & $a_s_Name)
	Agent_ChangeTarget($l_i_Npc)
	Sleep(150)
	Agent_GoNPC($l_i_Npc)
	Sleep(800)
	Ui_Dialog($a_i_Dialog)
	Sleep(800)
	Return True
EndFunc

; Use the quest marker only when it is beside the NPC we came to talk to.
; A marker on a portal, or on the next map, would send the walk off the route.
Func Leveler_StarsQuestDialog($a_i_Quest, $a_f_X, $a_f_Y, $a_i_Dialog)
	Local $l_f_X = $a_f_X
	Local $l_f_Y = $a_f_Y
	If Leveler_HasQuest($a_i_Quest) Then
		Quest_RequestInfos($a_i_Quest)
		Sleep(200)
		Leveler_FillQuestMarker($a_i_Quest, $l_f_X, $l_f_Y)
		Local $l_f_Dx = $l_f_X - $a_f_X
		Local $l_f_Dy = $l_f_Y - $a_f_Y
		If Sqrt($l_f_Dx * $l_f_Dx + $l_f_Dy * $l_f_Dy) > 900 Then
			$l_f_X = $a_f_X
			$l_f_Y = $a_f_Y
		EndIf
	EndIf
	Return Leveler_StarsDialog($l_f_X, $l_f_Y, $a_i_Dialog, True)
EndFunc

Func Leveler_StarsGoToDocks()
	If Map_GetMapID() = $MAP_KAINENG_DOCKS Then Return Leveler_WaitUntilMapReady()
	If Not Leveler_Travel($MAP_MARKETPLACE) Then Return False
	If Not Leveler_WaitUntilMapReady() Then Return False
	If Not Leveler_StarsPrepareParty() Then Return False
	Out("[Step] Exiting The Marketplace to Kaineng Docks")
	If Not Leveler_MoveTo(12250, 18236, False) Then Return False
	If Not Leveler_PathToExit($MARKET_DOCKS_X, $MARKET_DOCKS_Y, $MAP_KAINENG_DOCKS, False) Then Return False
	Return Leveler_WaitUntilMapReady()
EndFunc

Func Leveler_StarsLeaveDocks()
	If Map_GetMapID() <> $MAP_KAINENG_DOCKS Then Return True
	If Not Leveler_MoveAndExit($DOCKS_MARKET_X, $DOCKS_MARKET_Y, $MAP_MARKETPLACE, True) Then Return False
	Return Leveler_WaitUntilMapReady()
EndFunc

Func Leveler_StarsGoToWajjun()
	If Map_GetMapID() = $MAP_WAJJUN Then Return Leveler_StarsPrepareParty()
	If Map_GetMapID() = $MAP_KAINENG_DOCKS Then
		If Not Leveler_StarsLeaveDocks() Then Return False
	EndIf
	If Map_GetMapID() <> $MAP_MARKETPLACE Or Not Leveler_IsOutpost() Then
		If Not Leveler_Travel($MAP_MARKETPLACE) Then Return False
	EndIf
	If Not Leveler_StarsPrepareParty() Then Return False
	Out("[Step] Exiting The Marketplace to Wajjun Bazaar")
	If Not Leveler_PathToExit($MARKET_WAJJUN_X, $MARKET_WAJJUN_Y, $MAP_WAJJUN, True) Then Return False
	Return Leveler_StarsPrepareParty()
EndFunc

; Distance from the party to a map coordinate.
Func Leveler_StarsDist($a_f_X, $a_f_Y)
	Return Agent_GetDistanceToXY($a_f_X, $a_f_Y)
EndFunc

; True when the script started on this map and the party is within range of X/Y.
Func Leveler_StarsStartedNear($a_f_X, $a_f_Y, $a_f_Range = $LEVELER_PATH_RESUME_RANGE)
	If Not $g_b_StartResume Then Return False
	If Map_GetMapID() <> $g_i_StartResumeMap Then Return False
	Return Leveler_StarsDist($a_f_X, $a_f_Y) <= $a_f_Range
EndFunc

; Nearest point on a path, or -1 when the party is not near any of those coordinates.
Func Leveler_StarsNearestPathPoint(ByRef $a_af_Path, $a_f_Range = $LEVELER_PATH_RESUME_RANGE)
	Local $l_i_Best = -1
	Local $l_f_Best = $a_f_Range
	Local $i
	For $i = 0 To UBound($a_af_Path) - 1
		Local $l_f_Dist = Leveler_StarsDist($a_af_Path[$i][0], $a_af_Path[$i][1])
		If $l_f_Dist <= $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $i
		EndIf
	Next
	Return $l_i_Best
EndFunc

; Quest compass marker, after a fresh request. False when the quest has no marker.
Func Leveler_StarsQuestMarker($a_i_Quest, ByRef $a_f_X, ByRef $a_f_Y)
	If Not Leveler_HasQuest($a_i_Quest) Then Return False
	Quest_RequestInfos($a_i_Quest)
	Sleep(200)
	$a_f_X = 0
	$a_f_Y = 0
	Leveler_FillQuestMarker($a_i_Quest, $a_f_X, $a_f_Y)
	If $a_f_X = 0 And $a_f_Y = 0 Then Return False
	Return True
EndFunc

; True when the quest marker is within range of X/Y.
Func Leveler_StarsMarkerNear($a_i_Quest, $a_f_X, $a_f_Y, $a_f_Range = 2000)
	Local $l_f_MX = 0
	Local $l_f_MY = 0
	If Not Leveler_StarsQuestMarker($a_i_Quest, $l_f_MX, $l_f_MY) Then Return False
	Local $l_f_Dx = $l_f_MX - $a_f_X
	Local $l_f_Dy = $l_f_MY - $a_f_Y
	Return Sqrt($l_f_Dx * $l_f_Dx + $l_f_Dy * $l_f_Dy) <= $a_f_Range
EndFunc

; Walk a list of X/Y points with combat.
; After a script start, begin at the nearest coordinate when the party is already beside the path.
Func Leveler_StarsWalkPath(ByRef $a_af_Path)
	Local $i
	Local $l_i_From = 0
	If $g_b_StartResume And Map_GetMapID() = $g_i_StartResumeMap Then
		Local $l_i_Near = Leveler_StarsNearestPathPoint($a_af_Path)
		If $l_i_Near > 0 Then
			$l_i_From = $l_i_Near
			If Leveler_StarsDist($a_af_Path[$l_i_From][0], $a_af_Path[$l_i_From][1]) <= $LEVELER_ARRIVE_RANGE And $l_i_From < UBound($a_af_Path) - 1 Then
				$l_i_From += 1
			EndIf
			Out("[Step] Party is near " & Round($a_af_Path[$l_i_Near][0]) & ", " & Round($a_af_Path[$l_i_Near][1]) & ". Resuming the path from there.")
		EndIf
	EndIf
	For $i = $l_i_From To UBound($a_af_Path) - 1
		If $g_b_LevelerPaused Then Return False
		If Leveler_IsWiped() Then Return False
		If Map_GetMapID() = $MAP_SENJI Then Return True
		If Not Leveler_MoveTo($a_af_Path[$i][0], $a_af_Path[$i][1], True) Then
			If Map_GetMapID() = $MAP_SENJI Then Return True
			Out("[Step] Path stopped at " & Round($a_af_Path[$i][0]) & ", " & Round($a_af_Path[$i][1]))
			Return False
		EndIf
	Next
	Return True
EndFunc

#EndRegion Stars Helpers

#Region Mayhem in the Market

Func Leveler_Step_Mayhem()
	$g_s_CurrentHeader = "Quest: Mayhem in the Market"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Leveler_MayhemDone() Then
		Out("[Step] Mayhem in the Market is already complete")
		Return True
	EndIf

	If Leveler_QuestReadyForReward($QUEST_MAYHEM) Then Return Leveler_MayhemHandIn()

	If Not Leveler_HasQuest($QUEST_MAYHEM) Then
		If Not Leveler_StarsGoToDocks() Then Return False
		If Not Leveler_QuestLoop($QUEST_MAYHEM, $GREICO_DOCKS_X, $GREICO_DOCKS_Y, $DIALOG_MAYHEM_ACCEPT, "accept") Then Return False
		If Not Leveler_StarsLeaveDocks() Then Return False
	EndIf

	If Leveler_QuestReadyForReward($QUEST_MAYHEM) Then Return Leveler_MayhemHandIn()

	If Map_GetMapID() <> $MAP_UNDERCITY And Map_GetMapID() <> $MAP_VIZUNAH Then
		If Not Leveler_MayhemWajjun() Then Return False
	EndIf

	If Leveler_QuestReadyForReward($QUEST_MAYHEM) Then Return Leveler_MayhemHandIn()

	If Map_GetMapID() <> $MAP_VIZUNAH Then
		If Not Leveler_MayhemUndercity() Then Return False
	EndIf

	If Leveler_QuestReadyForReward($QUEST_MAYHEM) Or Map_GetMapID() = $MAP_VIZUNAH Then Return Leveler_MayhemHandIn()
	Out("[Step] Mayhem in the Market is still open")
	Return False
EndFunc

Func Leveler_MayhemWajjun()
	If Map_GetMapID() <> $MAP_WAJJUN Then
		If Not Leveler_StarsGoToWajjun() Then Return False
	Else
		If Not Leveler_StarsPrepareParty() Then Return False
	EndIf

	; Kisai, the student beside Kisai, then the three students further south.
	Local $l_af_Kisai[4][2] = [[8728, 13952], [3160, 12596], [-4562, 12037], [-7724, 10410]]
	Local $l_af_Undercity[2][2] = [[-2078, -3217], [14892, -9447]]
	Local $l_i_Stage = Leveler_MayhemWajjunStage($l_af_Undercity)
	If $l_i_Stage <= 0 Then
		If Not Leveler_StarsWalkPath($l_af_Kisai) Then Return False
	EndIf
	If $l_i_Stage <= 1 Then
		If Not Leveler_StarsQuestDialog($QUEST_MAYHEM, -8459, 10312, $DIALOG_MAYHEM_STEP) Then Return False
		If Not Leveler_StarsQuestDialog($QUEST_MAYHEM, -8142, 10104, $DIALOG_MAYHEM_STEP) Then Return False
	EndIf
	If $l_i_Stage <= 2 Then
		If $l_i_Stage < 2 Then
			If Not Leveler_MoveTo(-3691, -1477, True) Then Return False
		EndIf
		If Not Leveler_StarsQuestDialog($QUEST_MAYHEM, -3909, -2172, $DIALOG_MAYHEM_STEP) Then Return False
		If Not Leveler_StarsQuestDialog($QUEST_MAYHEM, -3809, -1779, $DIALOG_MAYHEM_STEP) Then Return False
		If Not Leveler_StarsQuestDialog($QUEST_MAYHEM, -4446, -1166, $DIALOG_MAYHEM_STEP) Then Return False
	EndIf

	Out("[Step] Leaving Wajjun Bazaar for The Undercity")
	If Not Leveler_StarsWalkPath($l_af_Undercity) Then Return False
	If Not Leveler_MoveAndExit($WAJJUN_UNDERCITY_X, $WAJJUN_UNDERCITY_Y, $MAP_UNDERCITY, True) Then Return False
	Return Leveler_StarsPrepareParty()
EndFunc

; 0 from the Kisai path, 1 at Kisai and Mai, 2 at the southern students, 3 on the Undercity path.
Func Leveler_MayhemWajjunStage(ByRef $a_af_Undercity)
	If Map_GetMapID() <> $MAP_WAJJUN Then Return 0
	If Not $g_b_StartResume Or Map_GetMapID() <> $g_i_StartResumeMap Then Return 0
	Local $l_i_Stage = 0
	If Leveler_StarsMarkerNear($QUEST_MAYHEM, $WAJJUN_UNDERCITY_X, $WAJJUN_UNDERCITY_Y, 2500) Then
		$l_i_Stage = 3
	ElseIf Leveler_StarsMarkerNear($QUEST_MAYHEM, -3909, -2172, 1800) Or Leveler_StarsMarkerNear($QUEST_MAYHEM, -3809, -1779, 1800) Or Leveler_StarsMarkerNear($QUEST_MAYHEM, -4446, -1166, 1800) Then
		$l_i_Stage = 2
	ElseIf Leveler_StarsMarkerNear($QUEST_MAYHEM, -8459, 10312, 1800) Or Leveler_StarsMarkerNear($QUEST_MAYHEM, -8142, 10104, 1800) Then
		$l_i_Stage = 1
	ElseIf Leveler_StarsStartedNear($WAJJUN_UNDERCITY_X, $WAJJUN_UNDERCITY_Y, 2500) Or Leveler_StarsStartedNear(14892, -9447, 2500) Then
		$l_i_Stage = 3
	ElseIf Leveler_StarsStartedNear(-3909, -2172, 2200) Or Leveler_StarsStartedNear(-3809, -1779, 2200) Or Leveler_StarsStartedNear(-4446, -1166, 2200) Then
		$l_i_Stage = 2
	ElseIf Leveler_StarsStartedNear(-8459, 10312, 2200) Or Leveler_StarsStartedNear(-8142, 10104, 2200) Then
		$l_i_Stage = 1
	ElseIf Leveler_StarsNearestPathPoint($a_af_Undercity) >= 0 Then
		$l_i_Stage = 3
	EndIf
	If $l_i_Stage > 0 Then Out("[Step] Wajjun Bazaar resumes at stage " & $l_i_Stage & " from " & Round(Agent_GetAgentInfo(-2, "X")) & ", " & Round(Agent_GetAgentInfo(-2, "Y")))
	Return $l_i_Stage
EndFunc

Func Leveler_MayhemUndercity()
	If Map_GetMapID() = $MAP_VIZUNAH Then Return True
	If Map_GetMapID() <> $MAP_UNDERCITY Then
		If Map_GetMapID() <> $MAP_WAJJUN Then
			If Not Leveler_StarsGoToWajjun() Then Return False
		EndIf
		If Not Leveler_MoveAndExit($WAJJUN_UNDERCITY_X, $WAJJUN_UNDERCITY_Y, $MAP_UNDERCITY, True) Then Return False
	EndIf
	If Not Leveler_StarsPrepareParty() Then Return False

	Local $l_af_Sewers[7][2] = [[-14284, -5899], [-14272, 960], [-10521, 2585], [-10318, 10272], [-6000, 5087], [-1943, 7392], [283, 5556]]
	Local $l_af_Pei[4][2] = [[2728, 5888], [11567, 6911], [17882, 10144], [17799, 14667]]
	Local $l_b_PastJinzo = Leveler_MayhemPastJinzo($l_af_Pei)
	If Not $l_b_PastJinzo Then
		If Not Leveler_StarsStartedNear($JINZO_X, $JINZO_Y, 1800) Then
			If Not Leveler_StarsWalkPath($l_af_Sewers) Then Return False
		Else
			Out("[Step] Party is near Jinzo at " & Round($JINZO_X) & ", " & Round($JINZO_Y) & ". Speaking from here.")
		EndIf
		; Jinzo stands with Master Togo. Speak to Jinzo, then give Togo the market report.
		If Not Leveler_StarsNamedDialog("Jinzo", $JINZO_X, $JINZO_Y, $DIALOG_MAYHEM_STEP) Then Return False
		If Not Leveler_StarsNamedDialog("Togo", $JINZO_X, $JINZO_Y, $DIALOG_MAYHEM_STEP) Then Return False
	Else
		Out("[Step] Party is already past Jinzo. Continuing to Guardsman Pei.")
	EndIf

	If Not Leveler_StarsWalkPath($l_af_Pei) Then Return False
	If Not Leveler_StarsDialog(18081, 15275, $DIALOG_MAYHEM_STEP, True) Then Return False
	If Map_GetMapID() = $MAP_VIZUNAH Then Return True
	If Not Leveler_StarsDialog(18081, 15275, $DIALOG_ZONE_GO, True) Then Return False
	If Map_GetMapID() = $MAP_VIZUNAH Then Return True
	If Not Leveler_StarsDialog(18081, 15275, $DIALOG_ZONE_LETS_GO, True) Then Return False
	If Map_GetMapID() = $MAP_VIZUNAH Then Return True
	If Not Leveler_StarsDialog(18081, 15275, $DIALOG_ZONE_YES, True) Then Return False
	If Not Leveler_WaitForMap($MAP_VIZUNAH, 90000) Then Return False
	Return True
EndFunc

; True when Jinzo and Master Togo are already spoken to and the route is heading for Guardsman Pei.
Func Leveler_MayhemPastJinzo(ByRef $a_af_Pei)
	If Map_GetMapID() <> $MAP_UNDERCITY Then Return False
	If Not $g_b_StartResume Or Map_GetMapID() <> $g_i_StartResumeMap Then Return False
	If Leveler_StarsMarkerNear($QUEST_MAYHEM, $JINZO_X, $JINZO_Y, 1800) Then Return False
	If Leveler_StarsMarkerNear($QUEST_MAYHEM, 18081, 15275, 2500) Then Return True
	Local $i
	For $i = 0 To UBound($a_af_Pei) - 1
		If Leveler_StarsMarkerNear($QUEST_MAYHEM, $a_af_Pei[$i][0], $a_af_Pei[$i][1], 1800) Then Return True
	Next
	If Leveler_StarsDist($JINZO_X, $JINZO_Y) <= 1000 Then Return False
	If Leveler_StarsStartedNear(18081, 15275, 2500) Then Return True
	Local $l_i_Pei = Leveler_StarsNearestPathPoint($a_af_Pei)
	If $l_i_Pei < 0 Then Return False
	Return Leveler_StarsDist($a_af_Pei[$l_i_Pei][0], $a_af_Pei[$l_i_Pei][1]) < Leveler_StarsDist($JINZO_X, $JINZO_Y)
EndFunc

Func Leveler_MayhemHandIn()
	If Map_GetMapID() <> $MAP_VIZUNAH Or Not Leveler_IsOutpost() Then
		If Not Map_IsMapUnlocked($MAP_VIZUNAH) Then
			Out("[Step] Vizunah Square is not open yet")
			Return False
		EndIf
		If Not Leveler_Travel($MAP_VIZUNAH) Then Return False
	EndIf
	If Not Leveler_QuestLoop($QUEST_MAYHEM, $PEI_VIZUNAH_X, $PEI_VIZUNAH_Y, $DIALOG_MAYHEM_COMPLETE, "complete") Then Return False
	If Leveler_QuestNeedsHandIn($QUEST_MAYHEM) Then
		Out("[Step] Mayhem in the Market is still in the log")
		Return False
	EndIf
	Leveler_MarkQuestDone($QUEST_MAYHEM)
	Out("[Step] Mayhem in the Market complete")
	Return True
EndFunc

#EndRegion Mayhem in the Market

#Region Vizunah Square

Func Leveler_Step_Vizunah()
	$g_s_CurrentHeader = "Vizunah Square Mission"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Leveler_VizunahDone() Then
		Out("[Step] Vizunah Square is already complete")
		Return True
	EndIf
	If Not Leveler_MayhemDone() And Not Map_IsMapUnlocked($MAP_VIZUNAH) Then
		Out("[Step] Mayhem in the Market must open Vizunah Square first")
		Return False
	EndIf

	If Leveler_InMissionInstance($MAP_VIZUNAH) Then
		Out("[Step] Already inside Vizunah Square")
	Else
		If Map_GetMapID() <> $MAP_VIZUNAH Or Not Leveler_IsOutpost() Then
			If Not Leveler_Travel($MAP_VIZUNAH) Then Return False
		EndIf
		If Not Leveler_WaitUntilMapReady() Then Return False
		Leveler_SpendAttributePoints()
		If Not Leveler_StarsPrepareParty() Then Return False
		If Not Leveler_StarsSettleMission($MAP_VIZUNAH) Then Return False
		If Not Leveler_EnterMission("Vizunah Square", $MAP_VIZUNAH) Then Return False
	EndIf

	If Not Leveler_WaitUntilMapReady() Then Return False
	If Not Leveler_CacheUtilityAIForMap(Map_GetMapID()) Then Return False
	If Not Leveler_VizunahFollowTogo() Then Return False
	Out("[Step] Vizunah Square complete. Waiting for Dragon's Throat")
	If Not Leveler_WaitMissionOutpost(180000) Then Return False
	If Map_GetMapID() <> $MAP_DRAGONS_THROAT And Not Map_IsMapUnlocked($MAP_DRAGONS_THROAT) Then
		Out("[Step] Dragon's Throat did not load (map " & Map_GetMapID() & ")")
		Return False
	EndIf
	Out("[Step] Arrived on map " & Map_GetMapID())
	Return True
EndFunc

; Local Quarter holds with Master Togo, then follows him to Shiro's Construct.
Func Leveler_VizunahFollowTogo()
	Local $l_h_Timer = TimerInit()
	Local $l_i_Start = Map_GetMapID()
	Out("[Step] Following Master Togo through Vizunah Square")
	If Not Leveler_MoveTo(-3921, -6560, True) Then
		If Map_GetMapID() <> $l_i_Start Then Return True
	EndIf

	While TimerDiff($l_h_Timer) < 720000
		If $g_b_LevelerPaused Then Return False
		If Leveler_IsWiped() Then Return False
		If Leveler_SkipCinematic() Then
			Sleep(250)
			ContinueLoop
		EndIf
		If Map_GetMapID() = $MAP_DRAGONS_THROAT Then Return True
		If Leveler_IsOutpost() And Map_GetMapID() <> $l_i_Start Then Return True
		If Map_GetInstanceInfo("IsLoading") Then
			Sleep(250)
			ContinueLoop
		EndIf

		Local $l_i_Togo = Leveler_GetAgentByModel($MODEL_TOGO_3)
		If $l_i_Togo = 0 Then $l_i_Togo = Leveler_GetAgentByModel($MODEL_TOGO_1)
		If $l_i_Togo = 0 Then $l_i_Togo = Leveler_GetAgentByModel($MODEL_TOGO_2)
		Local $l_f_X = 3131
		Local $l_f_Y = -16893
		If $l_i_Togo <> 0 Then
			$l_f_X = Agent_GetAgentInfo($l_i_Togo, "X")
			$l_f_Y = Agent_GetAgentInfo($l_i_Togo, "Y")
		EndIf
		Local $l_f_Dx = Agent_GetAgentInfo(-2, "X") - $l_f_X
		Local $l_f_Dy = Agent_GetAgentInfo(-2, "Y") - $l_f_Y
		If Sqrt($l_f_Dx * $l_f_Dx + $l_f_Dy * $l_f_Dy) > 350 Then
			If Not Leveler_MoveTo($l_f_X, $l_f_Y, True) Then
				If Map_GetMapID() <> $l_i_Start Then Return True
			EndIf
		Else
			Leveler_CombatTick()
			Sleep(250)
		EndIf

		Local $l_f_EndX = Agent_GetAgentInfo(-2, "X") - 3131
		Local $l_f_EndY = Agent_GetAgentInfo(-2, "Y") + 16893
		If Sqrt($l_f_EndX * $l_f_EndX + $l_f_EndY * $l_f_EndY) < 1000 Then
			Leveler_MoveTo(377, -17383, True)
			Leveler_WaitOutOfCombat(60000)
		EndIf
	WEnd

	If Map_GetMapID() = $MAP_DRAGONS_THROAT Then Return True
	If Leveler_IsOutpost() Then Return True
	Out("[Step] Vizunah Square did not finish")
	Return False
EndFunc

#EndRegion Vizunah Square

#Region Finding the Oracle

Func Leveler_Step_FindingOracle()
	$g_s_CurrentHeader = "Quest: Finding the Oracle"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Leveler_OracleDone() Then
		Out("[Step] Finding the Oracle is already complete")
		Return True
	EndIf
	If Not Map_IsMapUnlocked($MAP_DRAGONS_THROAT) And Map_GetMapID() <> $MAP_DRAGONS_THROAT And Map_GetMapID() <> $MAP_SHADOWS_PASSAGE And Map_GetMapID() <> $MAP_BUKDEK Then
		Out("[Step] Dragon's Throat is not open yet")
		Return False
	EndIf

	If Not Leveler_HasQuest($QUEST_FINDING_ORACLE) And Not Leveler_QuestReadyForReward($QUEST_FINDING_ORACLE) Then
		If Map_GetMapID() <> $MAP_DRAGONS_THROAT Or Not Leveler_IsOutpost() Then
			If Not Leveler_Travel($MAP_DRAGONS_THROAT) Then Return False
		EndIf
		If Not Leveler_StarsPrepareParty() Then Return False
		If Not Leveler_QuestLoop($QUEST_FINDING_ORACLE, $GOSUH_X, $GOSUH_Y, $DIALOG_ORACLE_ACCEPT, "accept") Then Return False
	EndIf

	If Leveler_QuestReadyForReward($QUEST_FINDING_ORACLE) And Map_GetMapID() = $MAP_BUKDEK Then
		Return Leveler_OracleHandIn()
	EndIf

	If Map_GetMapID() = $MAP_DRAGONS_THROAT And Leveler_IsOutpost() Then
		If Not Leveler_StarsPrepareParty() Then Return False
		Out("[Step] Exiting Dragon's Throat to Shadow's Passage")
		If Not Leveler_MoveAndExit($THROAT_PASSAGE_X, $THROAT_PASSAGE_Y, $MAP_SHADOWS_PASSAGE, True) Then Return False
	EndIf

	If Map_GetMapID() = $MAP_SHADOWS_PASSAGE Then
		If Not Leveler_StarsPrepareParty() Then Return False
		Local $l_af_Shadow[7][2] = [[3306, 14156], [3243, 18509], [-932, 13805], [-4580, 16829], [-8219, 18340], [-12197, 17652], [-12916, 15574]]
		Local $l_b_PastOracleTalk = False
		If $g_b_StartResume And Map_GetMapID() = $g_i_StartResumeMap Then
			If Leveler_StarsNearestPathPoint($l_af_Shadow) > 0 Then $l_b_PastOracleTalk = True
			If Leveler_StarsMarkerNear($QUEST_FINDING_ORACLE, $PASSAGE_BUKDEK_X, $PASSAGE_BUKDEK_Y, 2500) Then $l_b_PastOracleTalk = True
		EndIf
		If Not $l_b_PastOracleTalk Then
			If Not Leveler_StarsQuestDialog($QUEST_FINDING_ORACLE, 3477, 14804, $DIALOG_ORACLE_STEP) Then Return False
		EndIf
		If Not Leveler_StarsWalkPath($l_af_Shadow) Then Return False
		If Not Leveler_MoveAndExit($PASSAGE_BUKDEK_X, $PASSAGE_BUKDEK_Y, $MAP_BUKDEK, True) Then Return False
	EndIf

	If Map_GetMapID() <> $MAP_BUKDEK Then
		If Not Leveler_StarsReachBukdek() Then Return False
	EndIf
	Return Leveler_OracleHandIn()
EndFunc

Func Leveler_StarsReachBukdek()
	If Map_GetMapID() = $MAP_BUKDEK Then Return True
	If Map_GetMapID() = $MAP_SHADOWS_PASSAGE Then
		If Not Leveler_MoveAndExit($PASSAGE_BUKDEK_X, $PASSAGE_BUKDEK_Y, $MAP_BUKDEK, True) Then Return False
		Return Map_GetMapID() = $MAP_BUKDEK
	EndIf
	If Not Leveler_Travel($MAP_MARKETPLACE) Then Return False
	If Not Leveler_StarsPrepareParty() Then Return False
	; Marketplace northeast exit opens Bukdek Byway.
	If Not Leveler_PathToExit($MARKET_BUKDEK_X, $MARKET_BUKDEK_Y, $MAP_BUKDEK, True) Then
		Out("[Step] Could not leave The Marketplace for Bukdek Byway")
		Return False
	EndIf
	Return Map_GetMapID() = $MAP_BUKDEK
EndFunc

Func Leveler_OracleHandIn()
	If Map_GetMapID() <> $MAP_BUKDEK Then
		If Not Leveler_StarsReachBukdek() Then Return False
	EndIf
	If Not Leveler_StarsPrepareParty() Then Return False
	; Shadow's Passage arrives on the northeast portal. The recorded path starts further south.
	Local $l_af_Nika[7][2] = [[10726, 12554], [5503, 9252], [7524, 6065], [7620, 1889], [5196, -2510], [7264, -4200], [$NIKA_X, $NIKA_Y]]
	If Map_GetMapID() = $MAP_BUKDEK Then
		Local $l_f_Dx = Agent_GetAgentInfo(-2, "X") - $NIKA_X
		Local $l_f_Dy = Agent_GetAgentInfo(-2, "Y") - $NIKA_Y
		If Sqrt($l_f_Dx * $l_f_Dx + $l_f_Dy * $l_f_Dy) > 2500 Then
			If Not Leveler_MoveTo($NIKA_X, $NIKA_Y, True) Then
				If Map_GetMapID() <> $MAP_BUKDEK Then Return False
				If Not Leveler_StarsWalkPath($l_af_Nika) Then Return False
			EndIf
		EndIf
	EndIf
	If Not Leveler_QuestLoop($QUEST_FINDING_ORACLE, $NIKA_X, $NIKA_Y, $DIALOG_ORACLE_COMPLETE, "complete") Then Return False
	If Leveler_QuestNeedsHandIn($QUEST_FINDING_ORACLE) Then
		Out("[Step] Finding the Oracle is still in the log")
		Return False
	EndIf
	Leveler_MarkQuestDone($QUEST_FINDING_ORACLE)
	Out("[Step] Finding the Oracle complete")
	Return True
EndFunc

#EndRegion Finding the Oracle

#Region Closer to the Stars

Func Leveler_Step_CloserToTheStars()
	$g_s_CurrentHeader = "Quest: Closer to the Stars"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Leveler_CloserStarsDone() Then
		Out("[Step] Closer to the Stars is already complete")
		Return True
	EndIf

	If Not Leveler_HasQuest($QUEST_CLOSER_STARS) And Not Leveler_QuestReadyForReward($QUEST_CLOSER_STARS) Then
		If Not Leveler_StarsReachBukdek() Then Return False
		If Not Leveler_StarsPrepareParty() Then Return False
		If Not Leveler_QuestLoop($QUEST_CLOSER_STARS, $NIKA_X, $NIKA_Y, $DIALOG_STARS_ACCEPT, "accept") Then Return False
	EndIf

	If Leveler_QuestReadyForReward($QUEST_CLOSER_STARS) Then Return Leveler_StarsHandIn()

	If Map_GetMapID() <> $MAP_WAJJUN Then
		If Not Leveler_StarsGoToWajjun() Then Return False
	Else
		If Not Leveler_StarsPrepareParty() Then Return False
	EndIf

	Local $l_af_Fish[4][2] = [[10263, 13994], [3794, 12941], [199, 12616], [199, 11128]]
	Local $l_af_Kou[12][2] = [[-250, 12360], [-5665, 12360], [-7470, 10133], [-7424, 6603], [-9003, 3753], [-8844, -969], [-12948, -4148], [-6635, -6166], [-827, -8374], [2405, -13958], [4181, -16694], [8261, -18470]]
	Local $l_b_PastBihzun = False
	If $g_b_StartResume And Map_GetMapID() = $g_i_StartResumeMap Then
		If Leveler_StarsNearestPathPoint($l_af_Kou) > 0 Then $l_b_PastBihzun = True
		If Leveler_StarsMarkerNear($QUEST_CLOSER_STARS, $KOU_X, $KOU_Y, 2500) Then $l_b_PastBihzun = True
	EndIf
	If Not $l_b_PastBihzun Then
		If Not Leveler_StarsWalkPath($l_af_Fish) Then Return False
		If Not Leveler_StarsDialog($BIHZUN_X, $BIHZUN_Y, $DIALOG_STARS_STEP, True) Then Return False
		; The Jade Brotherhood must finish arriving. Killing them too fast leaves the quest stuck.
		If Not Leveler_MoveTo(-153, 11496, True) Then Return False
		Out("[Step] Defending Fishmonger Bihzun")
		If Not Leveler_WaitCombat(90000) Then Return False
		If Not Leveler_WaitOutOfCombat(60000) Then Return False
		If Not Leveler_StarsDialog($BIHZUN_X, $BIHZUN_Y, $DIALOG_STARS_STEP, True) Then Return False
	Else
		Out("[Step] Party is already past Fishmonger Bihzun. Continuing to Loud Kou.")
	EndIf

	If Not Leveler_StarsWalkPath($l_af_Kou) Then Return False
	If Not Leveler_StarsDialog($KOU_X, $KOU_Y, $DIALOG_STARS_STEP, True) Then Return False
	If Map_GetMapID() <> $MAP_NAHPUI Then
		Leveler_StarsDialog($KOU_X, $KOU_Y, $DIALOG_ZONE_GO, True)
	EndIf
	If Map_GetMapID() <> $MAP_NAHPUI Then
		Leveler_StarsDialog($KOU_X, $KOU_Y, $DIALOG_ZONE_LETS_GO, True)
	EndIf
	If Map_GetMapID() <> $MAP_NAHPUI Then
		Leveler_StarsDialog($KOU_X, $KOU_Y, $DIALOG_ZONE_YES, True)
	EndIf
	If Map_GetMapID() <> $MAP_NAHPUI Then
		If Not Leveler_WaitForMap($MAP_NAHPUI, 90000) Then Return False
	EndIf
	Return Leveler_StarsHandIn()
EndFunc

Func Leveler_StarsHandIn()
	If Map_GetMapID() <> $MAP_NAHPUI Or Not Leveler_IsOutpost() Then
		If Not Map_IsMapUnlocked($MAP_NAHPUI) And Map_GetMapID() <> $MAP_NAHPUI Then
			Out("[Step] Nahpui Quarter is not open yet")
			Return False
		EndIf
		If Not Leveler_Travel($MAP_NAHPUI) Then Return False
	EndIf
	If Not Leveler_QuestLoop($QUEST_CLOSER_STARS, $ADEPT_NAI_X, $ADEPT_NAI_Y, $DIALOG_STARS_COMPLETE, "complete") Then Return False
	If Leveler_QuestNeedsHandIn($QUEST_CLOSER_STARS) Then
		Out("[Step] Closer to the Stars is still in the log")
		Return False
	EndIf
	Leveler_MarkQuestDone($QUEST_CLOSER_STARS)
	Out("[Step] Closer to the Stars complete")
	Return True
EndFunc

#EndRegion Closer to the Stars

#Region Nahpui Quarter

Func Leveler_Step_Nahpui()
	$g_s_CurrentHeader = "Nahpui Quarter Mission"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Leveler_NahpuiDone() Then
		Out("[Step] Nahpui Quarter is already complete")
		Return True
	EndIf
	If Not Leveler_CloserStarsDone() And Not Map_IsMapUnlocked($MAP_NAHPUI) Then
		Out("[Step] Closer to the Stars must be handed in before Nahpui Quarter")
		Return False
	EndIf

	If Leveler_InMissionInstance($MAP_NAHPUI) Then
		Out("[Step] Already inside Nahpui Quarter")
	Else
		If Map_GetMapID() <> $MAP_NAHPUI Or Not Leveler_IsOutpost() Then
			If Not Leveler_Travel($MAP_NAHPUI) Then Return False
		EndIf
		If Not Leveler_WaitUntilMapReady() Then Return False
		Leveler_SpendAttributePoints()
		If Not Leveler_StarsPrepareParty() Then Return False
		If Not Leveler_StarsSettleMission($MAP_NAHPUI) Then Return False
		If Not Leveler_EnterMission("Nahpui Quarter", $MAP_NAHPUI) Then Return False
	EndIf

	If Not Leveler_WaitUntilMapReady() Then Return False
	If Not Leveler_CacheUtilityAIForMap(Map_GetMapID()) Then Return False
	If Not Leveler_NahpuiRoute() Then Return False
	Out("[Step] Nahpui Quarter complete. Waiting for Senji's Corner")
	If Not Leveler_WaitMissionOutpost(180000) Then Return False
	If Not Leveler_NahpuiDone() Then
		Out("[Step] Senji's Corner did not open (map " & Map_GetMapID() & ")")
		Return False
	EndIf
	Out("[Step] Weh no Su. Arrived on map " & Map_GetMapID())
	Return True
EndFunc

Func Leveler_NahpuiRoute()
	Local $l_i_Start = Map_GetMapID()
	If Not Leveler_MoveTo(-15279, 2433, True) Then
		If Map_GetMapID() <> $l_i_Start Then Return True
	EndIf
	If Not Leveler_WaitCombat(30000) Then Return False
	If Not Leveler_MoveTo(-14221, 3156, True) Then
		If Map_GetMapID() <> $l_i_Start And Map_GetMapID() <> $MAP_SENJI Then Return True
	EndIf
	Sleep(2600)

	Local $l_af_Mission[19][2] = [[-8566, 4177], [-7872, 5528], [-8804, 7997], [-7597, 9889], [-6391, 9834], [-4282, 7208], [-1067, 8828], [2636, 8892], [1612, 6076], [564, 5372], [1524, 4412], [564, 1580], [-1115, -3075], [-4571, -7299], [-6687, -7390], [-6971, -4891], [-7353, -2042], [-12105, -2138], [-12968, -6362]]
	If Not Leveler_StarsWalkPath($l_af_Mission) Then
		If Map_GetMapID() = $MAP_SENJI Or Leveler_IsOutpost() Then Return True
	EndIf
	If Map_GetMapID() = $MAP_SENJI Or (Leveler_IsOutpost() And Map_GetMapID() <> $l_i_Start) Then Return True

	; The mission ends when Kaijun Don, Kuonghsang, Hai Jii, and Tahmu are dead.
	; Sweep the recorded Nahpui path if the first route left a celestial alive.
	Local $l_af_Sweep[12][2] = [[-17768, -8853], [10479, 12811], [15752, 10208], [19168, 6476], [14424, 2980], [7828, 6949], [9120, 1898], [5559, -3803], [10203, 850], [15544, -1093], [20091, 1796], [18762, -11101]]
	Leveler_StarsWalkPath($l_af_Sweep)
	If Map_GetMapID() = $MAP_SENJI Or Leveler_IsOutpost() Then Return True

	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < 180000
		If $g_b_LevelerPaused Then Return False
		If Leveler_IsWiped() Then Return False
		If Map_GetMapID() = $MAP_SENJI Or Leveler_IsOutpost() Then Return True
		Leveler_CombatTick()
		Sleep(250)
	WEnd
	If Map_GetMapID() = $MAP_SENJI Or Leveler_IsOutpost() Then Return True
	Out("[Step] Nahpui Quarter celestials are still alive")
	Return False
EndFunc

#EndRegion Nahpui Quarter
