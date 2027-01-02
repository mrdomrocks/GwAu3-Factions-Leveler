#include-once

; Walk to an NPC and send GwAu3 quest dialogs (accept / update / reward).

#Region Quest Dialogs
; GwAu3 quest helper. Walk to the NPC, Agent_GoNPC, then send
; Ui_AcceptQuest / Ui_UpdateQuest / Ui_RewardQuest (or a custom Ui_Dialog).
; $a_s_Mode: "accept" | "complete" | "step" | "skip"
Func Leveler_QuestLoop($a_i_QuestID, $a_f_X, $a_f_Y, $a_i_Dialog, $a_s_Mode = "accept", $a_i_NpcModel = 0, $a_i_Multi = 0)
	Local $l_i_StartMap = Map_GetMapID()
	Local $l_f_X = $a_f_X
	Local $l_f_Y = $a_f_Y
	; For complete: distinguish "never started" from "just handed in and left the log".
	Local $l_b_HadQuest = Leveler_HasQuest($a_i_QuestID) Or Leveler_QuestReadyForReward($a_i_QuestID)

	; A map load can hide the quest log for a moment. Do not treat that gap as a hand-in.
	If $a_s_Mode = "complete" And $a_i_QuestID <> 0 And Not $l_b_HadQuest Then
		Leveler_WaitForQuestInLog($a_i_QuestID, 4000)
		$l_b_HadQuest = Leveler_HasQuest($a_i_QuestID) Or Leveler_QuestReadyForReward($a_i_QuestID)
	EndIf

	If Leveler_QuestAlreadyDone($a_i_QuestID, $a_s_Mode) Then
		If $a_s_Mode = "accept" And $a_i_QuestID <> 0 Then Ui_ActiveQuest($a_i_QuestID)
		If $a_s_Mode = "complete" And $a_i_QuestID <> 0 Then Leveler_MarkQuestDone($a_i_QuestID)
		Out("[Quest] #" & $a_i_QuestID & " " & $a_s_Mode & " already done")
		Return True
	EndIf

	If $a_s_Mode = "complete" And $a_i_QuestID <> 0 And Not Leveler_HasQuest($a_i_QuestID) And $a_i_QuestID <> $QUEST_SECONDARY Then
		; #440 is still open until Ludo takes it. A blank log on the Sunqua load is not a hand-in.
		If $a_i_QuestID = $QUEST_FORMING_A_PARTY And Not Leveler_FormingPartyAlreadyHandedIn() Then
			Leveler_WaitForQuestInLog($a_i_QuestID, 4000)
			If Leveler_HasQuest($a_i_QuestID) Then
				$l_b_HadQuest = True
			ElseIf Not Leveler_FormingPartyAlreadyHandedIn() Then
				Out("[Quest] Forming A Party is not in the log yet. Not treating #440 as handed in.")
				Return False
			EndIf
		EndIf
		If Not Leveler_HasQuest($a_i_QuestID) Then
			If Leveler_FinishIfCompleteUnavailable($a_i_QuestID, $a_i_NpcModel) Then Return True
			; The quest came back while the log was settling. Talk it through.
			If Not Leveler_HasQuest($a_i_QuestID) Then Return False
			$l_b_HadQuest = True
		EndIf
	EndIf

	; Do not set a quest active or request its info until it is in the log.
	; Doing that on accept (before pickup) crashes the client.
	If $a_i_QuestID <> 0 And Leveler_HasQuest($a_i_QuestID) Then
		Ui_ActiveQuest($a_i_QuestID)
		Quest_RequestInfos($a_i_QuestID)
		Sleep(200)
	EndIf

	Local $l_b_Talked = False
	Local $l_i_Attempt
	For $l_i_Attempt = 1 To 8
		If $g_b_LevelerPaused Then Return False
		If Leveler_IsWiped() Then Return False
		If Leveler_SkipCinematic() Then
			Sleep(250)
			ContinueLoop
		EndIf
		; Step dialogs must actually be sent. "No marker on the nearest NPC" is not success
		; before we have walked to the quest NPC.
		; A complete still in the log has to be talked through. A quest-log flicker is not a hand-in.
		If $a_s_Mode = "complete" And $l_b_HadQuest And Not $l_b_Talked Then
			; Walk and talk below.
		ElseIf $a_s_Mode <> "step" And Leveler_QuestActionSucceeded($a_i_QuestID, $a_s_Mode, $a_i_NpcModel, $l_i_StartMap, $l_b_HadQuest) Then
			ExitLoop
		EndIf
		If $a_s_Mode = "step" And $l_i_Attempt > 1 And Leveler_QuestActionSucceeded($a_i_QuestID, $a_s_Mode, $a_i_NpcModel, $l_i_StartMap, $l_b_HadQuest) Then ExitLoop
		If $a_s_Mode = "step" And $a_i_QuestID <> 0 And Quest_GetQuestInfo($a_i_QuestID, "IsCompleted") Then ExitLoop

		Leveler_ResolveQuestXY($a_i_NpcModel, $l_f_X, $l_f_Y)
		If $l_f_X = 0 And $l_f_Y = 0 And $a_i_QuestID <> 0 Then Leveler_FillQuestMarker($a_i_QuestID, $l_f_X, $l_f_Y)

		If Not Leveler_QuestTalk($l_f_X, $l_f_Y, $a_i_QuestID, $a_s_Mode, $a_i_Dialog, $a_i_NpcModel, $a_i_Multi) Then
			Sleep(500)
			ContinueLoop
		EndIf
		$l_b_Talked = True

		; RequestInfos on a quest that just left the log crashes the client.
		If $a_i_QuestID <> 0 And Leveler_HasQuest($a_i_QuestID) Then Quest_RequestInfos($a_i_QuestID)
		If Leveler_WaitQuestResult($a_i_QuestID, $a_s_Mode, $a_i_NpcModel, $l_i_StartMap, 4000, $l_b_HadQuest) Then ExitLoop
		; Spoke to Ludo with a full party and he is not offering #440.
		If $a_s_Mode = "accept" And $a_i_QuestID = $QUEST_FORMING_A_PARTY And Leveler_FormingPartyNotOffered() Then
			Leveler_MarkQuestDone($QUEST_FORMING_A_PARTY, True)
			Out("[Step] Ludo is not offering Forming A Party. Moving on.")
			Return True
		EndIf
	Next

	If Not Leveler_QuestActionSucceeded($a_i_QuestID, $a_s_Mode, $a_i_NpcModel, $l_i_StartMap, $l_b_HadQuest) Then
		If $a_s_Mode = "complete" And $l_b_Talked And Leveler_FinishIfCompleteUnavailable($a_i_QuestID, $a_i_NpcModel) Then Return True
		; Full party, dialog sent, and #440 still never entered the log.
		If $a_s_Mode = "accept" And $a_i_QuestID = $QUEST_FORMING_A_PARTY And $l_b_Talked And Leveler_HasFormingPartyHenchmen() And Not Leveler_HasQuest($QUEST_FORMING_A_PARTY) And Not Leveler_QuestNeedsHandIn($QUEST_FORMING_A_PARTY) Then
			Leveler_MarkQuestDone($QUEST_FORMING_A_PARTY, True)
			Out("[Step] Forming A Party accept is not available. Moving on.")
			Return True
		EndIf
		Out("[Quest] Failed to " & $a_s_Mode & " #" & $a_i_QuestID)
		Return False
	EndIf

	If $a_s_Mode = "accept" And $a_i_QuestID <> 0 Then Ui_ActiveQuest($a_i_QuestID)
	If $a_s_Mode = "complete" And $a_i_QuestID <> 0 Then Leveler_MarkQuestDone($a_i_QuestID)
	Out("[Quest] " & $a_s_Mode & " #" & $a_i_QuestID & " finished")
	Return True
EndFunc

; Walk into talk range, open the NPC, then send the GwAu3 quest dialog.
Func Leveler_QuestTalk($a_f_X, $a_f_Y, $a_i_QuestID, $a_s_Mode, $a_i_Dialog, $a_i_NpcModel = 0, $a_i_Multi = 0)
	Local $l_i_StartMap = Map_GetMapID()
	If $a_f_X <> 0 Or $a_f_Y <> 0 Then
		If Not Leveler_MoveTo($a_f_X, $a_f_Y, Leveler_ShouldFightHere()) And Map_GetMapID() = $l_i_StartMap Then Return False
	EndIf
	If Map_GetMapID() <> $l_i_StartMap Then Return True

	Local $l_i_Npc = 0
	; Forming A Party is handed in to Ludo. Togo is not the reward NPC for #440.
	If $a_i_QuestID = $QUEST_FORMING_A_PARTY Then $l_i_Npc = Leveler_GetAgentByName("Ludo")
	; Road Less Traveled and Looking For Trouble both talk to Brother Pe Wan in Seitung Harbor.
	If $l_i_Npc = 0 And ($a_i_QuestID = $QUEST_ROAD_LESS Or $a_i_QuestID = $QUEST_LOOKING_TROUBLE) And Map_GetMapID() = $MAP_SEITUNG Then
		$l_i_Npc = Leveler_GetQuestNpcByName("Pe Wan")
	EndIf
	; A Master's Burden talks to First Mate Xiang in Seitung and Headmaster Greico on the docks.
	If $l_i_Npc = 0 And $a_i_QuestID = $QUEST_MASTERS_BURDEN Then
		If Map_GetMapID() = $MAP_SEITUNG Then $l_i_Npc = Leveler_GetAgentByName("Xiang")
		If Map_GetMapID() = $MAP_KAINENG_DOCKS Then $l_i_Npc = Leveler_GetGreico()
	EndIf
	If $l_i_Npc = 0 Then $l_i_Npc = Leveler_ResolveTalkNpc($a_f_X, $a_f_Y, $a_i_NpcModel)
	If $l_i_Npc = 0 Then
		Out("[Quest] No NPC near " & Round($a_f_X) & ", " & Round($a_f_Y))
		Return False
	EndIf
	Out("[Quest] Talking to " & Agent_GetAgentInfo($l_i_Npc, "Name") & " for #" & $a_i_QuestID & " " & $a_s_Mode)

	Agent_ChangeTarget($l_i_Npc)
	Sleep(150)
	Agent_GoNPC($l_i_Npc)

	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < 5000
		If Agent_GetDistance($l_i_Npc) < $LEVELER_ARRIVE_RANGE Then ExitLoop
		Sleep(100)
	WEnd
	If Agent_GetDistance($l_i_Npc) >= $LEVELER_ARRIVE_RANGE Then
		Out("[Quest] Could not reach NPC model " & Agent_GetAgentInfo($l_i_Npc, "PlayerNumber"))
		Return False
	EndIf

	Sleep(700)
	Leveler_SendQuestAction($a_i_QuestID, $a_s_Mode, $a_i_Dialog)
	Leveler_ConfirmQuestAccept($a_i_QuestID, $a_s_Mode, $a_i_Dialog)
	Sleep(500)
	If $a_i_Multi <> 0 Then
		Game_Dialog($a_i_Multi)
		Sleep(400)
	EndIf
	Return True
EndFunc

; Walk to this agent and send the quest dialog. The caller picks the agent.
Func Leveler_TalkAgentQuest($a_i_Npc, $a_i_QuestID, $a_i_Dialog, $a_s_Mode)
	If $a_i_Npc = 0 Or Agent_GetAgentPtr($a_i_Npc) = 0 Then Return False
	Local $l_i_StartMap = Map_GetMapID()
	Local $l_f_X = Agent_GetAgentInfo($a_i_Npc, "X")
	Local $l_f_Y = Agent_GetAgentInfo($a_i_Npc, "Y")
	If Not Leveler_MoveTo($l_f_X, $l_f_Y, Leveler_ShouldFightHere()) And Map_GetMapID() = $l_i_StartMap Then Return False
	If Map_GetMapID() <> $l_i_StartMap Then Return False
	If Agent_GetAgentPtr($a_i_Npc) = 0 Then Return False

	Out("[Quest] Talking to " & Agent_GetAgentInfo($a_i_Npc, "Name") & " for #" & $a_i_QuestID & " " & $a_s_Mode)
	Agent_ChangeTarget($a_i_Npc)
	Sleep(150)
	Agent_GoNPC($a_i_Npc)

	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < 5000
		If Agent_GetDistance($a_i_Npc) < $LEVELER_ARRIVE_RANGE Then ExitLoop
		Sleep(100)
	WEnd
	If Agent_GetDistance($a_i_Npc) >= $LEVELER_ARRIVE_RANGE Then
		Out("[Quest] Could not reach " & Agent_GetAgentInfo($a_i_Npc, "Name"))
		Return False
	EndIf

	Sleep(700)
	Leveler_SendQuestAction($a_i_QuestID, $a_s_Mode, $a_i_Dialog)
	Leveler_ConfirmQuestAccept($a_i_QuestID, $a_s_Mode, $a_i_Dialog)
	Sleep(500)
	Return True
EndFunc

; Always send the numeric dialog ID. Do not rely on Ui_AcceptQuest string hex.
; Game_Dialog sends immediately. Ui_Dialog only queues, and the NPC window can close first.
Func Leveler_SendQuestAction($a_i_QuestID, $a_s_Mode, $a_i_Dialog)
	; Complete IDs are the reward button. The Python leveler sends it once.
	; Extra copies go out after the window closes and the client errors 007.
	If $a_s_Mode = "complete" Then
		If $a_i_Dialog <> 0 Then
			Game_Dialog($a_i_Dialog)
		ElseIf $a_i_QuestID <> 0 Then
			Game_Dialog(Leveler_QuestDialogId($a_i_QuestID, "07"))
		EndIf
		Return
	EndIf
	If $a_i_Dialog <> 0 Then
		Game_Dialog($a_i_Dialog)
	ElseIf $a_s_Mode = "accept" And $a_i_QuestID <> 0 Then
		Game_Dialog(Leveler_QuestDialogId($a_i_QuestID, "01"))
	ElseIf $a_s_Mode = "step" And $a_i_QuestID <> 0 Then
		Game_Dialog(Leveler_QuestDialogId($a_i_QuestID, "04"))
	EndIf
EndFunc

; 0x8 + quest id + action. Same packet Ui_AcceptQuest builds, as a number Game_Dialog can send.
Func Leveler_QuestDialogId($a_i_QuestID, $a_s_Action)
	Return Number("0x8" & Hex($a_i_QuestID, 3) & $a_s_Action)
EndFunc

; Brother Pe Wan opens with flavor text. The first accept selects the quest; send it again if the log is still empty.
Func Leveler_ConfirmQuestAccept($a_i_QuestID, $a_s_Mode, $a_i_Dialog)
	If $a_s_Mode <> "accept" Or $a_i_QuestID = 0 Then Return
	Local $l_h_Wait = TimerInit()
	While TimerDiff($l_h_Wait) < 1500
		If Leveler_HasQuest($a_i_QuestID) Or Leveler_QuestFinished($a_i_QuestID) Then Return
		Sleep(150)
	WEnd
	If Leveler_HasQuest($a_i_QuestID) Or Leveler_QuestFinished($a_i_QuestID) Then Return
	Leveler_SendQuestAction($a_i_QuestID, $a_s_Mode, $a_i_Dialog)
EndFunc

#EndRegion Quest Dialogs

#Region Quest State

; True when X/Y is a real map point. Guild Wars writes FLT_MAX when a quest has no compass marker.
; Round() prints that sentinel as 9223372036854775807.
Func Leveler_MapXYOk($a_f_X, $a_f_Y)
	If $a_f_X <> $a_f_X Or $a_f_Y <> $a_f_Y Then Return False
	If Abs($a_f_X) > 100000 Or Abs($a_f_Y) > 100000 Then Return False
	Return True
EndFunc

; Copy the quest compass marker into X/Y when the quest is in the log.
Func Leveler_FillQuestMarker($a_i_QuestID, ByRef $a_f_X, ByRef $a_f_Y)
	If Not Leveler_HasQuest($a_i_QuestID) Then Return
	Local $l_f_MX = Quest_GetQuestInfo($a_i_QuestID, "MarkerX")
	Local $l_f_MY = Quest_GetQuestInfo($a_i_QuestID, "MarkerY")
	If Not Leveler_MapXYOk($l_f_MX, $l_f_MY) Then Return
	If $l_f_MX = 0 And $l_f_MY = 0 Then Return
	$a_f_X = $l_f_MX
	$a_f_Y = $l_f_MY
EndFunc

; Replace X/Y with the live NPC position when that model (or nearest NPC) is found.
Func Leveler_ResolveQuestXY($a_i_NpcModel, ByRef $a_f_X, ByRef $a_f_Y)
	Local $l_i_Npc = 0
	If $a_i_NpcModel <> 0 Then $l_i_Npc = Leveler_GetAgentByModel($a_i_NpcModel)
	If $l_i_Npc = 0 And $a_f_X = 0 And $a_f_Y = 0 Then Return
	If $l_i_Npc = 0 Then $l_i_Npc = Leveler_GetNearestNPCAt($a_f_X, $a_f_Y, 400)
	If $l_i_Npc = 0 Then Return
	$a_f_X = Agent_GetAgentInfo($l_i_Npc, "X")
	$a_f_Y = Agent_GetAgentInfo($l_i_Npc, "Y")
EndFunc

; Poll until accept/complete/step succeeds or the timeout elapses.
Func Leveler_WaitQuestResult($a_i_QuestID, $a_s_Mode, $a_i_NpcModel, $a_i_StartMap, $a_i_Timeout = 4000, $a_b_HadQuest = True)
	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < $a_i_Timeout
		If $g_b_LevelerPaused Then Return False
		If Leveler_IsWiped() Then Return False
		If Leveler_SkipCinematic() Then
			Sleep(250)
			ContinueLoop
		EndIf
		If Leveler_QuestActionSucceeded($a_i_QuestID, $a_s_Mode, $a_i_NpcModel, $a_i_StartMap, $a_b_HadQuest) Then Return True
		Sleep(200)
	WEnd
	Return Leveler_QuestActionSucceeded($a_i_QuestID, $a_s_Mode, $a_i_NpcModel, $a_i_StartMap, $a_b_HadQuest)
EndFunc

; True when this accept/complete action does not need to be sent again.
Func Leveler_QuestAlreadyDone($a_i_QuestID, $a_s_Mode)
	Switch $a_s_Mode
		Case "accept"
			If $a_i_QuestID = 0 Then Return False
			If Leveler_HasQuest($a_i_QuestID) Then Return True
			Return Leveler_QuestFinished($a_i_QuestID)
		Case "complete"
			If $a_i_QuestID = $QUEST_SECONDARY Then Return Leveler_SecondaryRewardTaken()
			If $a_i_QuestID = $QUEST_FORMAL_INTRO Then Return Leveler_FormalIntroductionTurnedIn()
			If $a_i_QuestID = 0 Then Return False
			If Leveler_QuestNeedsHandIn($a_i_QuestID) Then Return False
			; Never-started must not look "already done" (NeedsHandIn is also false then).
			If Leveler_IsQuestDone($a_i_QuestID) Then Return True
			If Leveler_QuestFinished($a_i_QuestID) Then Return True
			Return False
		Case Else
			Return False
	EndSwitch
EndFunc

; True when the accept, complete, or step dialog already took effect.
Func Leveler_QuestActionSucceeded($a_i_QuestID, $a_s_Mode, $a_i_NpcModel, $a_i_StartMap, $a_b_HadQuest = True)
	Switch $a_s_Mode
		Case "accept"
			Return Leveler_HasQuest($a_i_QuestID) Or Leveler_QuestFinished($a_i_QuestID)
		Case "complete"
			If $a_i_QuestID = $QUEST_SECONDARY Then Return Leveler_SecondaryRewardTaken()
			If $a_i_QuestID = $QUEST_FORMAL_INTRO Then Return Leveler_FormalIntroductionTurnedIn()
			If Leveler_QuestNeedsHandIn($a_i_QuestID) Then Return False
			; One missing read after a map load is not a hand-in.
			If Not Leveler_QuestLeftLog($a_i_QuestID) Then Return False
			If Leveler_IsQuestDone($a_i_QuestID) Or Leveler_QuestFinished($a_i_QuestID) Then Return True
			; Hand-in removed it from the log during this QuestLoop.
			Return $a_b_HadQuest
		Case "step", "skip"
			If Map_GetMapID() <> $a_i_StartMap Then Return True
			If $a_s_Mode = "step" And $a_i_QuestID <> 0 And Quest_GetQuestInfo($a_i_QuestID, "IsCompleted") Then Return True
			; A Master's Burden leaves Xiang as soon as it is accepted. His missing marker is not the ferry,
			; and Greico's missing marker on another map is not the docks talk.
			If $a_i_QuestID = $QUEST_MASTERS_BURDEN Then
				If Not Leveler_QuestInLog($QUEST_MASTERS_BURDEN) Then Return False
				Return Not Leveler_MastersBurdenGreicoPending()
			EndIf
			; A missing NPC after a map load is not a finished step.
			If Not Leveler_StepNpcPresent($a_i_NpcModel) Then Return False
			Return Not Leveler_NpcHasQuestMarker($a_i_NpcModel)
		Case Else
			Return Leveler_HasQuest($a_i_QuestID)
	EndSwitch
EndFunc

; 0 = not in log, 1 = in log (objectives open), 2 = in log (reward ready).
; Bit 0x2 is Quest_GetQuestInfo "IsCompleted": the reward can be taken. It is not finished for #317 or #318.
Func Leveler_QuestLogMatch($a_i_QuestID)
	If $a_i_QuestID = 0 Then Return 0
	If Quest_GetQuestInfo($a_i_QuestID, "HasQuest") Then
		If Quest_GetQuestInfo($a_i_QuestID, "IsCompleted") Then Return 2
		If BitAND(Quest_GetQuestInfo($a_i_QuestID, "LogState"), 0x2) <> 0 Then Return 2
		Return 1
	EndIf
	Local $l_p_Log = World_GetWorldInfo("QuestLog")
	Local $l_i_Size = World_GetWorldInfo("QuestLogSize")
	If $l_p_Log = 0 Or $l_i_Size <= 0 Then Return 0
	Local $i
	For $i = 0 To $l_i_Size - 1
		Local $l_p_Entry = $l_p_Log + ($i * 0x34)
		If Memory_Read($l_p_Entry, "long") <> $a_i_QuestID Then ContinueLoop
		If BitAND(Memory_Read($l_p_Entry + 0x4, "long"), 0x2) <> 0 Then Return 2
		Return 1
	Next
	Return 0
EndFunc

; True when the quest is in this character's log (objectives or reward-ready).
Func Leveler_QuestInLog($a_i_QuestID)
	If $a_i_QuestID = 0 Then Return False
	If Quest_GetQuestInfo($a_i_QuestID, "HasQuest") Then Return True
	Return Leveler_QuestLogMatch($a_i_QuestID) <> 0
EndFunc

; True when the quest is in the log and IsCompleted / LogState bit 2 is set.
Func Leveler_QuestReadyForReward($a_i_QuestID)
	If Quest_GetQuestInfo($a_i_QuestID, "IsCompleted") Then Return True
	Return Leveler_QuestLogMatch($a_i_QuestID) = 2
EndFunc

; True when the reward is ready, or #317/#318 have been handed in.
Func Leveler_QuestLogCompleted($a_i_QuestID)
	If $a_i_QuestID = $QUEST_SECONDARY Then Return Leveler_SecondaryRewardTaken()
	If $a_i_QuestID = $QUEST_FORMAL_INTRO Then Return Leveler_FormalIntroductionTurnedIn()
	Return Leveler_QuestReadyForReward($a_i_QuestID)
EndFunc

; Primary quest ID this step must hand in before leaving, or 0.
Func Leveler_StepQuestID($a_i_Step)
	Switch $a_i_Step
		Case $LEVELER_STEP_PARTY
			Return $QUEST_FORMING_A_PARTY
		Case $LEVELER_STEP_SECONDARY
			Return $QUEST_SECONDARY
		Case $LEVELER_STEP_TO_CHO
			Return $QUEST_FORMAL_INTRO
		Case $LEVELER_STEP_ATTR_1
			Return $QUEST_LOST_TREASURE
		Case $LEVELER_STEP_TENGU
			Return $QUEST_WARNING_TENGU
		Case $LEVELER_STEP_THREAT
			Return $QUEST_THREAT_GROWS
		Case $LEVELER_STEP_ROAD
			Return $QUEST_ROAD_LESS
		Case $LEVELER_STEP_CURE
			Return $QUEST_SEARCH_CURE
		Case $LEVELER_STEP_BURDEN
			Return $QUEST_MASTERS_BURDEN
		Case $LEVELER_STEP_EOTN_POOL
			Return $QUEST_AGAINST_DESTROYERS
		Case $LEVELER_STEP_ATTR_2
			Return $QUEST_UNWELCOME
		Case $LEVELER_STEP_KILROY
			Return $QUEST_PUNCH_CLOWN
		Case $LEVELER_STEP_TO_LA
			Return $QUEST_CHAOS_KRYTA
		Case $LEVELER_STEP_TO_KAMADAN
			Return $QUEST_SUNSPEARS_CANTHA
		Case $LEVELER_STEP_UNLOCK_OLIAS
			Return $QUEST_OLIAS
	EndSwitch
	Return 0
EndFunc

; True when HasQuest or the quest-log scan finds this ID.
Func Leveler_HasQuest($a_i_QuestID)
	If $a_i_QuestID = 0 Then Return False
	If Quest_GetQuestInfo($a_i_QuestID, "HasQuest") Then Return True
	Return Leveler_QuestInLog($a_i_QuestID)
EndFunc

; Still in the quest log, including reward-ready. IsCompleted is not a hand-in.
Func Leveler_QuestNeedsHandIn($a_i_QuestID)
	If $a_i_QuestID = 0 Then Return False
	If Leveler_QuestInLog($a_i_QuestID) Then Return True
	If Leveler_QuestReadyForReward($a_i_QuestID) Then Return True
	If Quest_GetQuestInfo($a_i_QuestID, "HasQuest") Then Return True
	Return False
EndFunc

; Alias for Leveler_QuestNeedsHandIn.
Func Leveler_HasIncompleteQuest($a_i_QuestID)
	Return Leveler_QuestNeedsHandIn($a_i_QuestID)
EndFunc

; Reward-ready or Fen already finished: go to Kamadan instead of re-entering Bloodstone Fen.
Func Leveler_OliasReadyToTurnIn()
	If $g_b_OliasFenDone Then Return True
	If Leveler_QuestReadyForReward($QUEST_OLIAS) Then Return True
	If Quest_GetQuestInfo($QUEST_OLIAS, "IsCompleted") Then Return True
	If Leveler_QuestLogCompleted($QUEST_OLIAS) Then Return True
	Return False
EndFunc

#EndRegion Quest State

#Region Resume
; Sunqua Vale and the other route explorables can keep instance Type 0.
; Those map ids are never outposts, so a Type 0 read must still cache and fight.
Func Leveler_MapKeepsFightWhenTypeZero($a_i_Map = 0)
	If $a_i_Map = 0 Then $a_i_Map = Map_GetMapID()
	Switch $a_i_Map
		Case $MAP_MONASTERY_OVERLOOK, $MAP_SUNQUA_VALE, $MAP_LINNOK, $MAP_CHO_EXPLORABLE, $MAP_CHO_MISSION, $MAP_KINYA, $MAP_PANJIANG, $MAP_SAOSHANG, $MAP_JAYA, $MAP_HAIJU, $MAP_ZEN_EXP, $MAP_ZEN_MISSION, $MAP_BUKDEK, $MAP_TUNNELS, $MAP_ICE_CLIFF, $MAP_BLOODSTONE_FEN, $MAP_BJORA, $MAP_JAGA
			Return True
	EndSwitch
	Return False
EndFunc

; Instance Type can stay 0 inside a mission. Character context still marks the zone.
Func Leveler_InFightInstance()
	If Map_GetInstanceInfo("IsLoading") Then Return False
	If Map_GetInstanceInfo("IsExplorable") Then Return True
	If Leveler_IsPunchoutMap() Then Return True
	If Number(Map_GetCharacterInfo("IsExplorable")) <> 0 Then Return True
	If Number(Map_GetCharacterInfo("CurrentMapType")) = 1 Then Return True
	If Leveler_MapKeepsFightWhenTypeZero() Then Return True
	Return False
EndFunc

; True in an explorable / mission. False in towns and while loading.
Func Leveler_IsOutpost()
	If Map_GetInstanceInfo("IsLoading") Then Return False
	If Leveler_InFightInstance() Then Return False
	Return Map_GetInstanceInfo("IsOutpost") = True
EndFunc

; After a Start/restart only: quest in the log, not in town, and this map belongs to that step.
Func Leveler_ShouldResumeExplorable($a_i_QuestID = 0, $a_i_Step = -1)
	If Not $g_b_ExplorableResume Then Return False
	If Leveler_IsOutpost() Then Return False
	If Map_GetInstanceInfo("IsLoading") Then Return False
	If Not Leveler_InFightInstance() Then Return False
	If $a_i_Step < 0 Then $a_i_Step = $g_i_Step
	If $a_i_Step >= 0 And Not Leveler_StepAllowsMap($a_i_Step, Map_GetMapID()) Then Return False
	If $a_i_QuestID = 0 Then Return Leveler_StepHasActiveQuest($a_i_Step)
	Return Leveler_QuestNeedsHandIn($a_i_QuestID)
EndFunc

; Any quest this step is running. Used to stay in explorables after a disconnect.
Func Leveler_StepHasActiveQuest($a_i_Step)
	Switch $a_i_Step
		Case $LEVELER_STEP_PARTY
			Return Leveler_QuestNeedsHandIn($QUEST_FORMING_A_PARTY)
		Case $LEVELER_STEP_SECONDARY, $LEVELER_STEP_TO_CHO
			Return Leveler_QuestNeedsHandIn($QUEST_SECONDARY) Or Leveler_QuestNeedsHandIn($QUEST_FORMAL_INTRO)
		Case $LEVELER_STEP_ATTR_1
			Return Leveler_QuestNeedsHandIn($QUEST_LOST_TREASURE)
		Case $LEVELER_STEP_TENGU
			Return Leveler_QuestNeedsHandIn($QUEST_WARNING_TENGU)
		Case $LEVELER_STEP_THREAT
			Return Leveler_QuestNeedsHandIn($QUEST_THREAT_GROWS) Or Leveler_QuestNeedsHandIn($QUEST_JOURNEY_MASTER)
		Case $LEVELER_STEP_ROAD
			Return Leveler_QuestNeedsHandIn($QUEST_JOURNEY_MASTER) Or Leveler_QuestNeedsHandIn($QUEST_ROAD_LESS)
		Case $LEVELER_STEP_TO_ZEN
			Return Leveler_QuestNeedsHandIn($QUEST_LOOKING_TROUBLE) Or Leveler_QuestNeedsHandIn($QUEST_TO_RESCUE) Or Leveler_QuestNeedsHandIn($QUEST_TO_ZEN)
		Case $LEVELER_STEP_TO_MARKET, $LEVELER_STEP_BURDEN
			Return Leveler_QuestNeedsHandIn($QUEST_MASTERS_BURDEN)
		Case $LEVELER_STEP_CURE
			Return Leveler_QuestNeedsHandIn($QUEST_SEARCH_CURE)
		Case $LEVELER_STEP_TO_BOREAL
			Return Leveler_QuestNeedsHandIn($QUEST_EARTH_MOVE)
		Case $LEVELER_STEP_TO_EOTN, $LEVELER_STEP_EOTN_POOL
			Return Leveler_QuestNeedsHandIn($QUEST_AGAINST_DESTROYERS)
		Case $LEVELER_STEP_ATTR_2
			Return Leveler_QuestNeedsHandIn($QUEST_UNWELCOME)
		Case $LEVELER_STEP_TO_GUNNAR
			Return Leveler_QuestNeedsHandIn($QUEST_NORNBEAR)
		Case $LEVELER_STEP_KILROY
			Return Leveler_QuestNeedsHandIn($QUEST_PUNCH_CLOWN)
		Case $LEVELER_STEP_TO_LA
			Return Leveler_QuestNeedsHandIn($QUEST_CHAOS_KRYTA)
		Case $LEVELER_STEP_TO_KAMADAN
			Return Leveler_QuestNeedsHandIn($QUEST_SUNSPEARS_CANTHA)
		Case $LEVELER_STEP_UNLOCK_OLIAS
			Return Leveler_QuestNeedsHandIn($QUEST_OLIAS)
	EndSwitch
	Return False
EndFunc

; True when the step NPC is loaded. Model 0 uses the nearest talk NPC.
Func Leveler_StepNpcPresent($a_i_NpcModel)
	Local $l_i_Npc = 0
	If $a_i_NpcModel <> 0 Then $l_i_Npc = Leveler_GetAgentByModel($a_i_NpcModel)
	If $l_i_Npc = 0 Then $l_i_Npc = Leveler_GetNearestNPC(400)
	If $l_i_Npc = 0 Then Return False
	Return Leveler_IsTalkNpc($l_i_Npc)
EndFunc

; True when the nearest talk NPC still shows a quest marker.
Func Leveler_NpcHasQuestMarker($a_i_NpcModel)
	Local $l_i_Npc = 0
	If $a_i_NpcModel <> 0 Then $l_i_Npc = Leveler_GetAgentByModel($a_i_NpcModel)
	If $l_i_Npc = 0 Then $l_i_Npc = Leveler_GetNearestNPC(400)
	If $l_i_Npc = 0 Then Return False
	If Not Leveler_IsTalkNpc($l_i_Npc) Then Return False
	Return Agent_GetAgentInfo($l_i_Npc, "HasQuest")
EndFunc

; Ludo's accept is gone. The party is full, #440 is not in the log, and he has no quest marker.
; A missing NPC is not proof, and a short party cannot accept this quest yet.
Func Leveler_FormingPartyNotOffered()
	If Not Leveler_HasFormingPartyHenchmen() Then Return False
	If Leveler_HasQuest($QUEST_FORMING_A_PARTY) Then Return False
	If Leveler_QuestNeedsHandIn($QUEST_FORMING_A_PARTY) Then Return False
	Local $l_i_Npc = Leveler_GetNearestNPCAt(-14063.00, 10044.00, 300)
	If $l_i_Npc = 0 Then Return False
	If Agent_GetDistance($l_i_Npc) >= $LEVELER_ARRIVE_RANGE Then Return False
	If Agent_GetAgentInfo($l_i_Npc, "HasQuest") Then Return False
	Return True
EndFunc

; True when Forming A Party is actually finished, not merely missing from a loading log.
Func Leveler_FormingPartyAlreadyHandedIn()
	If Leveler_QuestNeedsHandIn($QUEST_FORMING_A_PARTY) Then Return False
	If Leveler_IsQuestDone($QUEST_FORMING_A_PARTY) Then Return True
	If Leveler_QuestFinished($QUEST_FORMING_A_PARTY) Then Return True
	If Leveler_HasFormalOrLater() Then Return True
	Return False
EndFunc

; True when this quest stays out of the log across a short recheck.
Func Leveler_QuestLeftLog($a_i_QuestID)
	If $a_i_QuestID = 0 Then Return False
	If Leveler_QuestNeedsHandIn($a_i_QuestID) Then Return False
	Sleep(400)
	If Leveler_QuestNeedsHandIn($a_i_QuestID) Then Return False
	Return True
EndFunc

; Wait until this quest is readable in the log, or the timeout ends.
Func Leveler_WaitForQuestInLog($a_i_QuestID, $a_i_Timeout = 4000)
	If $a_i_QuestID = 0 Then Return False
	If Leveler_HasQuest($a_i_QuestID) Or Leveler_QuestReadyForReward($a_i_QuestID) Then Return True
	Local $l_h_Wait = TimerInit()
	While TimerDiff($l_h_Wait) < $a_i_Timeout
		If $g_b_LevelerPaused Then Return False
		Sleep(200)
		If Leveler_HasQuest($a_i_QuestID) Or Leveler_QuestReadyForReward($a_i_QuestID) Then Return True
	WEnd
	Return Leveler_HasQuest($a_i_QuestID) Or Leveler_QuestReadyForReward($a_i_QuestID)
EndFunc

; After talking and sending complete: no reward dialog means the quest is already handed in.
; A quest still in the log is not handed in, even when the NPC has no marker.
; Recheck first: the log can be blank for a moment after zoning into Sunqua Vale.
Func Leveler_FinishIfCompleteUnavailable($a_i_QuestID, $a_i_NpcModel = 0)
	If $a_i_QuestID = $QUEST_SECONDARY Then Return Leveler_SecondaryRewardTaken()
	If $a_i_QuestID = $QUEST_FORMAL_INTRO Then Return Leveler_FormalIntroductionTurnedIn()
	Local $i
	For $i = 1 To 8
		If Leveler_QuestReadyForReward($a_i_QuestID) Then Return False
		If Leveler_QuestNeedsHandIn($a_i_QuestID) Then Return False
		Sleep(250)
	Next
	If Leveler_QuestReadyForReward($a_i_QuestID) Then Return False
	If Leveler_QuestNeedsHandIn($a_i_QuestID) Then Return False
	Leveler_MarkQuestDone($a_i_QuestID, True)
	Out("[Quest] #" & $a_i_QuestID & " complete dialog is not available. Treating as already handed in.")
	Return True
EndFunc

; A Master's Burden objective text. Decode can come back empty on the first read.
Func Leveler_MastersBurdenObjectiveText()
	If Not Leveler_QuestInLog($QUEST_MASTERS_BURDEN) Then Return ""
	Quest_RequestInfos($QUEST_MASTERS_BURDEN)
	Local $l_s_Text = ""
	Local $i
	For $i = 1 To 6
		$l_s_Text = Quest_GetQuestInfo($QUEST_MASTERS_BURDEN, "Objectives")
		If $l_s_Text <> "" And $l_s_Text <> "0" Then Return $l_s_Text
		Sleep(200)
	Next
	Return ""
EndFunc

; True while A Master's Burden still says to speak with Headmaster Greico on the docks.
; The finished Speak line can stay, so Find Master Togo or Jia means that talk is done.
; An empty read stays pending. The reward step also names Greico, and that is not this talk.
Func Leveler_MastersBurdenGreicoPending()
	If Leveler_QuestReadyForReward($QUEST_MASTERS_BURDEN) Then Return False
	If Not Leveler_QuestInLog($QUEST_MASTERS_BURDEN) Then Return False
	Local $l_s_Text = Leveler_MastersBurdenObjectiveText()
	If $l_s_Text = "" Then Return True
	If StringInStr($l_s_Text, "Find Master Togo") Then Return False
	If StringInStr($l_s_Text, "Yijo") Then Return False
	If StringInStr($l_s_Text, "See Headmaster Greico") Then Return False
	If StringInStr($l_s_Text, "Headmaster Greico") Then Return True
	Return True
EndFunc

; Formal Introduction objective text. Decode can come back empty on the first read.
; RequestInfos only while the quest is in the log. Doing it after a hand-in crashes the client.
Func Leveler_FormalObjectiveText()
	If Not Leveler_QuestInLog($QUEST_FORMAL_INTRO) Then Return ""
	Quest_RequestInfos($QUEST_FORMAL_INTRO)
	Local $l_s_Text = ""
	Local $i
	For $i = 1 To 6
		$l_s_Text = Quest_GetQuestInfo($QUEST_FORMAL_INTRO, "Objectives")
		If $l_s_Text <> "" And $l_s_Text <> "0" Then Return $l_s_Text
		Sleep(200)
	Next
	Return ""
EndFunc

; True while A Formal Introduction still says to meet Master Togo.
; The finished Meet line can stay after the dialog, so a later objective means the
; meeting is finished. An empty read stays pending. A missing quest stays false so a
; blank log at Minister Cho's Estate does not send the character back to the monastery.
; The Sunqua Vale talk uses Master Togo's position, not this missing-log result.
Func Leveler_FormalMeetTogoPending()
	If Leveler_QuestReadyForReward($QUEST_FORMAL_INTRO) Then Return False
	If Not Leveler_QuestInLog($QUEST_FORMAL_INTRO) Then Return False
	Local $l_s_Text = Leveler_FormalObjectiveText()
	If $l_s_Text = "" Then Return True
	If StringInStr($l_s_Text, "Accompany Master Togo") Then Return False
	If StringInStr($l_s_Text, "Guardsman Zui") Then Return False
	If StringInStr($l_s_Text, "Guardsman Kayao") Then Return False
	If StringInStr($l_s_Text, "Meet Master Togo") Then Return True
	Return True
EndFunc

; True once Master Togo has left the Sunqua Vale gate and the escort is underway.
; Objective text alone is not enough: later lines can already be in the log while he is still waiting.
Func Leveler_FormalEscortStarted()
	If Leveler_QuestReadyForReward($QUEST_FORMAL_INTRO) Then Return True
	If Leveler_FormalIntroductionTurnedIn() Then Return True
	If Map_GetMapID() <> $MAP_SUNQUA_VALE Then Return False
	Local $l_i_Togo = Leveler_FindMasterTogo()
	If $l_i_Togo <> 0 Then
		If Agent_GetDistanceToXY($TOGO_SUNQUA_X, $TOGO_SUNQUA_Y, $l_i_Togo) > 300 Then Return True
		Return False
	EndIf
	; Togo is not visible. The monastery exit is far from his gate, so player distance
	; from the start is not proof the escort began.
	If Agent_GetDistanceToXY($ZUI_SUNQUA_X, $ZUI_SUNQUA_Y) < 2000 Then Return True
	If Leveler_QuestInLog($QUEST_FORMAL_INTRO) And Agent_GetDistanceToXY($TOGO_SUNQUA_X, $TOGO_SUNQUA_Y) > 1500 Then
		Local $l_s_Text = Leveler_FormalObjectiveText()
		If StringInStr($l_s_Text, "Accompany Master Togo") Then Return True
		If StringInStr($l_s_Text, "Guardsman Zui") Then Return True
		If StringInStr($l_s_Text, "Guardsman Kayao") Then Return True
	EndIf
	Return False
EndFunc

; True while Master Togo still has to be spoken to outside the monastery.
Func Leveler_FormalNeedsTogoTalk()
	If Leveler_QuestReadyForReward($QUEST_FORMAL_INTRO) Then Return False
	If Leveler_FormalIntroductionTurnedIn() Then Return False
	If Map_GetMapID() = $MAP_SUNQUA_VALE Then Return Not Leveler_FormalEscortStarted()
	Return Leveler_FormalMeetTogoPending()
EndFunc

; Wait until the Master Togo dialog has advanced A Formal Introduction.
Func Leveler_WaitFormalMeetTogoDone($a_i_Timeout = 8000)
	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < $a_i_Timeout
		If $g_b_LevelerPaused Then Return False
		If Leveler_FormalEscortStarted() Then Return True
		Sleep(250)
	WEnd
	Return Leveler_FormalEscortStarted()
EndFunc

; After the dialog, wait until Master Togo starts walking. A sent dialog is not enough.
Func Leveler_WaitFormalTogoDialogDone($a_f_StartX, $a_f_StartY, $a_i_Timeout = 8000)
	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < $a_i_Timeout
		If $g_b_LevelerPaused Then Return False
		If Leveler_FormalEscortStarted() Then Return True
		Local $l_i_Togo = Leveler_FindMasterTogo($a_f_StartX, $a_f_StartY)
		If $l_i_Togo <> 0 Then
			Local $l_f_Moved = Sqrt((Agent_GetAgentInfo($l_i_Togo, "X") - $a_f_StartX) ^ 2 + (Agent_GetAgentInfo($l_i_Togo, "Y") - $a_f_StartY) ^ 2)
			If $l_f_Moved > 150 Then Return True
		EndIf
		Sleep(250)
	WEnd
	Return Leveler_FormalEscortStarted()
EndFunc

#EndRegion Resume
