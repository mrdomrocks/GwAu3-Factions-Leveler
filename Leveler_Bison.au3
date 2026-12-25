#include-once

; Bison Cup after the level 20 farm.
; Magni the Bison stands at 17763, -11467 in Gunnar's Hold.
; Round 1 is accepted with 0x834A01, then 0x834A05.
; Gellir Frostshield stands at 17944, -11846. Dialog 0x84 enters the tournament.
; Each round starts in the side room. Walk the arena path, then fight.
; Six solo rounds, then the Final Round reward from Magni.

#Region Bison Progress

; First cup is done when this character has learned the three reward skills.
; Those skills stay on the character. A championship quest means the first cup is already won.
Func Leveler_BisonCupDone()
	If World_IsSkillLearnt($SKILL_FINISH_HIM) And World_IsSkillLearnt($SKILL_DODGE_THIS) And World_IsSkillLearnt($SKILL_TOUCH_OF_GUILE) Then Return True
	If Leveler_HasQuest($QUEST_BISON_CHAMP) Or Leveler_QuestNeedsHandIn($QUEST_BISON_CHAMP) Then Return True
	Return False
EndFunc

; Any tournament quest still in the log, including a reward that is ready.
Func Leveler_BisonQuestInLog()
	Local $l_i_Quest
	For $l_i_Quest = $QUEST_BISON_ROUND1 To $QUEST_BISON_FINAL
		If Leveler_QuestNeedsHandIn($l_i_Quest) Then Return True
	Next
	If Leveler_QuestNeedsHandIn($QUEST_BISON_CHAMP) Then Return True
	Return False
EndFunc

; Highest tournament quest currently in the log, or 0.
Func Leveler_BisonActiveQuest()
	Local $l_i_Quest
	For $l_i_Quest = $QUEST_BISON_FINAL To $QUEST_BISON_ROUND1 Step -1
		If Leveler_QuestNeedsHandIn($l_i_Quest) Then Return $l_i_Quest
	Next
	If Leveler_QuestNeedsHandIn($QUEST_BISON_CHAMP) Then Return $QUEST_BISON_CHAMP
	Return 0
EndFunc

; Final Round is ready to hand in.
Func Leveler_BisonRewardReady()
	If Leveler_QuestReadyForReward($QUEST_BISON_FINAL) Then Return True
	If Quest_GetQuestInfo($QUEST_BISON_FINAL, "IsCompleted") Then Return True
	Return False
EndFunc

#EndRegion Bison Progress

#Region Bison Step

; After level 20: take Round 1 from Magni, win the tournament, take the cup.
Func Leveler_Step_BisonCup()
	$g_s_CurrentHeader = "Bison Cup"
	$g_b_FarmMode = False
	$g_b_KilroyMode = False
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Leveler_BisonCupDone() Then
		Out("[Bison] Bison Cup skills are already learned")
		Return True
	EndIf
	If Leveler_PlayerLevel() < 20 Then
		Out("[Bison] Level " & Leveler_PlayerLevel() & ". Waiting until level 20.")
		Return False
	EndIf

	If Map_GetMapID() = $MAP_BISON_TOURNEY Then
		If Not Leveler_BisonFightRound() Then Return False
	EndIf

	If Map_GetInstanceInfo("IsLoading") Then
		If Not Leveler_WaitUntilMapReady() Then Return False
	EndIf

	If Map_GetMapID() <> $MAP_GUNNAR And Map_GetMapID() <> $MAP_BISON_TOURNEY Then
		If Not Leveler_Travel($MAP_GUNNAR) Then Return False
	EndIf

	If Map_GetMapID() = $MAP_BISON_TOURNEY Then
		If Not Leveler_BisonFightRound() Then Return False
	EndIf

	If Leveler_BisonCupDone() Then Return True

	If Map_GetMapID() <> $MAP_GUNNAR Then
		If Map_GetMapID() = $MAP_BISON_TOURNEY Then Return False
		If Not Leveler_Travel($MAP_GUNNAR) Then Return False
	EndIf

	If Leveler_BisonRewardReady() Then Return Leveler_BisonTakeReward()

	If Not Leveler_BisonQuestInLog() Then
		If Not Leveler_BisonAcceptRound1() Then Return False
	EndIf

	If Leveler_BisonRewardReady() Then Return Leveler_BisonTakeReward()
	If Leveler_BisonCupDone() Then Return True

	If Not Leveler_BisonEnterTournament() Then Return False
	If Map_GetMapID() = $MAP_BISON_TOURNEY Then
		If Not Leveler_BisonFightRound() Then Return False
	EndIf

	If Map_GetMapID() = $MAP_GUNNAR And Leveler_BisonRewardReady() Then Return Leveler_BisonTakeReward()
	Return Leveler_BisonCupDone()
EndFunc

#EndRegion Bison Step

#Region Bison Dialog

; Walk to Magni and send 0x834A01, then 0x834A05.
Func Leveler_BisonAcceptRound1()
	If Map_GetMapID() <> $MAP_GUNNAR Then Return False
	Out("[Bison] Walking to Magni the Bison at " & $MAGNI_X & ", " & $MAGNI_Y)
	If Leveler_BisonTalkNamed("Magni", $MAGNI_X, $MAGNI_Y) = 0 Then Return False
	Out("[Bison] Magni dialog 0x834A01")
	Game_Dialog($DIALOG_BISON_OPEN)
	Sleep(700)
	Out("[Bison] Magni dialog 0x834A05 Round 1: Fight!")
	Game_Dialog($DIALOG_BISON_ACCEPT)
	Sleep(800)
	If Leveler_HasQuest($QUEST_BISON_ROUND1) Or Leveler_BisonQuestInLog() Then
		Out("[Bison] Round 1: Fight! is in the log")
		Return True
	EndIf
	Out("[Bison] Round 1: Fight! was not accepted")
	Return False
EndFunc

; Hand in Final Round: Fight! to Magni.
Func Leveler_BisonTakeReward()
	If Map_GetMapID() <> $MAP_GUNNAR Then
		If Not Leveler_Travel($MAP_GUNNAR) Then Return False
	EndIf
	Out("[Bison] Taking the Final Round reward from Magni the Bison")
	If Leveler_BisonTalkNamed("Magni", $MAGNI_X, $MAGNI_Y) = 0 Then Return False
	Out("[Bison] Magni reward dialog 0x834F01")
	Game_Dialog($DIALOG_BISON_REWARD_OPEN)
	Sleep(700)
	Out("[Bison] Magni reward dialog 0x834F07")
	Game_Dialog($DIALOG_BISON_REWARD)
	Sleep(1000)
	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < 5000
		If Leveler_BisonCupDone() Then
			Out("[Bison] Bison Cup reward taken")
			Return True
		EndIf
		Sleep(250)
	WEnd
	If Leveler_BisonCupDone() Then Return True
	Out("[Bison] Final Round reward is not finished yet")
	Return False
EndFunc

; Leave the party, pay Gellir, and enter the tournament.
Func Leveler_BisonEnterTournament()
	If Map_GetMapID() = $MAP_BISON_TOURNEY Then Return True
	If Map_GetMapID() <> $MAP_GUNNAR Then
		If Not Leveler_Travel($MAP_GUNNAR) Then Return False
	EndIf
	Ui_SetDifficulty(False)
	Leveler_EquipSkillBar()
	Party_LeaveGroup(True)
	Sleep(400)
	If Item_GetInventoryInfo("GoldCharacter") < $BISON_GOLD Then
		Out("[Bison] Opening Xunlai so the tournament fee can be withdrawn")
		Ui_Xunlai()
		Sleep(800)
	EndIf
	If Not Leveler_EnsureCharacterGold($BISON_GOLD) Then
		Out("[Bison] Need " & $BISON_GOLD & " gold to enter the tournament")
		Return False
	EndIf

	Local $l_i_Quest = Leveler_BisonActiveQuest()
	If $l_i_Quest = 0 Then
		Out("[Bison] No tournament quest is in the log")
		Return False
	EndIf

	; Gellir stands beside Magni. Walk to Gellir's recorded position.
	Leveler_MoveTo($GELLIR_X, $GELLIR_Y, False)
	If Map_GetMapID() <> $MAP_GUNNAR Then Return Map_GetMapID() = $MAP_BISON_TOURNEY

	Local $l_i_Try
	For $l_i_Try = 1 To 3
		If $g_b_LevelerPaused Then Return False
		If Map_GetMapID() = $MAP_BISON_TOURNEY Or Map_GetInstanceInfo("IsLoading") Then ExitLoop
		If Not Leveler_BisonTalkGellir($l_i_Quest) Then
			Sleep(500)
			ContinueLoop
		EndIf
		Local $l_h_Wait = TimerInit()
		While Map_GetMapID() = $MAP_GUNNAR And Not Map_GetInstanceInfo("IsLoading") And TimerDiff($l_h_Wait) < 12000
			If $g_b_LevelerPaused Then Return False
			Sleep(200)
		WEnd
		If Map_GetMapID() <> $MAP_GUNNAR Or Map_GetInstanceInfo("IsLoading") Then ExitLoop
		Out("[Bison] Still in Gunnar's Hold. Talking to Gellir Frostshield again.")
	Next

	If Map_GetInstanceInfo("IsLoading") Then
		If Not Leveler_WaitUntilMapReady() Then Return False
	EndIf
	If Map_GetMapID() = $MAP_BISON_TOURNEY Then
		Out("[Bison] Entered the Norn Fighting Tournament")
		Return True
	EndIf
	Out("[Bison] Gellir Frostshield did not send the character to the tournament")
	Return False
EndFunc

; Walk to Gellir at 17944, -11846 and send 0x84 to enter the tournament.
Func Leveler_BisonTalkGellir($a_i_Quest)
	Out("[Bison] Entering the tournament for quest #" & $a_i_Quest)
	Out("[Bison] Walking to Gellir Frostshield at " & $GELLIR_X & ", " & $GELLIR_Y)
	If Leveler_BisonTalkNamed("Gellir", $GELLIR_X, $GELLIR_Y) = 0 Then Return False
	Out("[Bison] Gellir dialog 0x84")
	Game_Dialog($DIALOG_BISON_ENTER)
	Sleep(700)
	Return True
EndFunc

; Walk to the named NPC and open the dialog. Returns the agent id, or 0.
Func Leveler_BisonTalkNamed($a_s_Name, $a_f_X, $a_f_Y)
	If Not Leveler_MoveTo($a_f_X, $a_f_Y, False) And Map_GetMapID() = $MAP_GUNNAR Then
		Out("[Bison] Could not reach " & $a_s_Name & " at " & $a_f_X & ", " & $a_f_Y)
		Return 0
	EndIf
	If Map_GetMapID() <> $MAP_GUNNAR Then Return 0
	Local $l_i_Npc = Leveler_BisonFindNamed($a_s_Name)
	If $l_i_Npc = 0 Then $l_i_Npc = Leveler_GetNamedAgentNear($a_s_Name, $a_f_X, $a_f_Y, 1200)
	; Gellir stands about 420 units from Magni. Use the NPC at the recorded spot if the name has not loaded.
	If $l_i_Npc = 0 Then $l_i_Npc = Leveler_BisonNearestNpc($a_f_X, $a_f_Y, 250)
	If $l_i_Npc = 0 Then
		Out("[Bison] " & $a_s_Name & " not found")
		Return 0
	EndIf
	Return Leveler_BisonTalkAgent($l_i_Npc)
EndFunc

; Target the agent, walk into talk range, and open the dialog.
Func Leveler_BisonTalkAgent($a_i_Npc)
	If $a_i_Npc = 0 Or Agent_GetAgentPtr($a_i_Npc) = 0 Then Return 0
	Local $l_f_X = Agent_GetAgentInfo($a_i_Npc, "X")
	Local $l_f_Y = Agent_GetAgentInfo($a_i_Npc, "Y")
	Leveler_MoveTo($l_f_X, $l_f_Y, False)
	If Agent_GetAgentPtr($a_i_Npc) = 0 Then Return 0
	Agent_ChangeTarget($a_i_Npc)
	Sleep(150)
	Agent_GoNPC($a_i_Npc)
	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < 6000
		If Agent_GetDistance($a_i_Npc) < $LEVELER_ARRIVE_RANGE Then ExitLoop
		Sleep(100)
	WEnd
	If Agent_GetDistance($a_i_Npc) >= $LEVELER_ARRIVE_RANGE Then
		Out("[Bison] Could not reach " & Agent_GetAgentInfo($a_i_Npc, "Name"))
		Return 0
	EndIf
	Sleep(700)
	Return $a_i_Npc
EndFunc

; Nearest living town NPC within range of the given point.
Func Leveler_BisonNearestNpc($a_f_X, $a_f_Y, $a_f_Range)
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
		Local $l_f_Dist = Agent_GetDistanceToXY($a_f_X, $a_f_Y, $i)
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $i
		EndIf
	Next
	Return $l_i_Best
EndFunc

; Living NPC or ally whose name contains the string.
Func Leveler_BisonFindNamed($a_s_Name)
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $i
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		If Agent_GetAgentInfo($i, "IsDead") Then ContinueLoop
		If Not Agent_GetAgentInfo($i, "IsNPC") Then ContinueLoop
		Local $l_i_Allegiance = Agent_GetAgentInfo($i, "Allegiance")
		If $l_i_Allegiance <> $GC_I_ALLEGIANCE_NPC And $l_i_Allegiance <> $GC_I_ALLEGIANCE_ALLY Then ContinueLoop
		If StringInStr(Agent_GetAgentInfo($i, "Name"), $a_s_Name) Then Return $i
	Next
	Return 0
EndFunc

#EndRegion Bison Dialog

#Region Bison Fight

; Fight the current tournament round. A loss returns to Gunnar's Hold with the quest still open.
Func Leveler_BisonFightRound()
	If Map_GetInstanceInfo("IsLoading") Then
		If Not Leveler_WaitUntilMapReady() Then Return False
	EndIf
	If Map_GetMapID() <> $MAP_BISON_TOURNEY Then Return Map_GetMapID() = $MAP_GUNNAR

	Out("[Bison] Tournament round on map " & Map_GetMapID() & ". Waiting for the arena door.")
	Local $l_h_Door = TimerInit()
	While TimerDiff($l_h_Door) < 12000
		If $g_b_LevelerPaused Then Return False
		If Map_GetMapID() <> $MAP_BISON_TOURNEY Then Return Leveler_BisonAfterRound()
		If Agent_GetAgentInfo(-2, "IsDead") Then Return Leveler_BisonWaitReturn()
		Sleep(200)
	WEnd
	If Map_GetMapID() <> $MAP_BISON_TOURNEY Then Return Leveler_BisonAfterRound()
	; Py4GW tournament path out of the side room and into the ring.
	Leveler_MoveTo(18597.83, -10787.19, True)
	If Map_GetMapID() <> $MAP_BISON_TOURNEY Then Return Leveler_BisonAfterRound()
	Leveler_MoveTo(18715.88, -10922.83, True)
	If Map_GetMapID() <> $MAP_BISON_TOURNEY Then Return Leveler_BisonAfterRound()
	Leveler_MoveTo(18790.54, -11002.89, True)
	If Map_GetMapID() <> $MAP_BISON_TOURNEY Then Return Leveler_BisonAfterRound()
	Leveler_MoveTo(18816.43, -11083.93, True)

	Local $l_h_Fight = TimerInit()
	Local $l_b_SawFoe = False
	Local $l_h_Clear = 0
	While TimerDiff($l_h_Fight) < 180000
		If $g_b_LevelerPaused Then Return False
		If Map_GetInstanceInfo("IsLoading") Then
			If Not Leveler_WaitUntilMapReady() Then Return False
			Return Leveler_BisonAfterRound()
		EndIf
		If Map_GetMapID() <> $MAP_BISON_TOURNEY Then Return Leveler_BisonAfterRound()
		If Agent_GetAgentInfo(-2, "IsDead") Then Return Leveler_BisonWaitReturn()

		Local $l_i_Foe = Leveler_BisonFindOpponent()
		If $l_i_Foe <> 0 Then
			$l_b_SawFoe = True
			$l_h_Clear = 0
			Local $l_f_X = Agent_GetAgentInfo($l_i_Foe, "X")
			Local $l_f_Y = Agent_GetAgentInfo($l_i_Foe, "Y")
			If Agent_GetDistance($l_i_Foe) > 250 Then
				Leveler_MoveTo($l_f_X, $l_f_Y, True)
			Else
				Leveler_CombatTick()
			EndIf
		Else
			Leveler_CombatTick()
			If $l_b_SawFoe Then
				If $l_h_Clear = 0 Then $l_h_Clear = TimerInit()
				If TimerDiff($l_h_Clear) > 4000 Then Return Leveler_BisonAfterRound()
			EndIf
		EndIf
		Sleep(100)
	WEnd

	Out("[Bison] Tournament round timed out")
	Return False
EndFunc

; After a round, either the next instance is loading or the character is back in Gunnar's Hold.
Func Leveler_BisonAfterRound()
	If Map_GetInstanceInfo("IsLoading") Then
		If Not Leveler_WaitUntilMapReady() Then Return False
	EndIf
	If Map_GetMapID() = $MAP_BISON_TOURNEY Then Return Leveler_BisonFightRound()
	If Map_GetMapID() = $MAP_GUNNAR Then
		Out("[Bison] Back in Gunnar's Hold")
		Return True
	EndIf
	Return False
EndFunc

; Death ends the round. Wait until Gunnar's Hold is loaded again.
Func Leveler_BisonWaitReturn()
	Out("[Bison] Lost the round. Waiting to return to Gunnar's Hold.")
	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < 30000
		If $g_b_LevelerPaused Then Return False
		If Map_GetInstanceInfo("IsLoading") Then
			Sleep(200)
			ContinueLoop
		EndIf
		If Map_GetMapID() = $MAP_GUNNAR Then Return True
		If Map_GetMapID() <> $MAP_BISON_TOURNEY And Not Agent_GetAgentInfo(-2, "IsDead") Then Return False
		Sleep(250)
	WEnd
	Return Map_GetMapID() = $MAP_GUNNAR
EndFunc

; Opponent is hostile once the door opens. Spectators stay non-hostile around the ring.
Func Leveler_BisonFindOpponent()
	Local $l_i_Enemy = Leveler_CountFightEnemies(5000)
	If $l_i_Enemy <> 0 Then Return $l_i_Enemy

	Local $l_i_Best = 0
	Local $l_f_Best = 5000
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $i
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		If Agent_GetAgentInfo($i, "IsDead") Then ContinueLoop
		If Number(Agent_GetAgentInfo($i, "ID")) = Agent_GetMyID() Then ContinueLoop
		If Leveler_BisonIsSpectator(Agent_GetAgentInfo($i, "Name")) Then ContinueLoop
		Local $l_i_Allegiance = Agent_GetAgentInfo($i, "Allegiance")
		If $l_i_Allegiance <> $GC_I_ALLEGIANCE_ENEMY And $l_i_Allegiance <> $GC_I_ALLEGIANCE_NPC Then ContinueLoop
		Local $l_f_Dist = Agent_GetDistance($i)
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $i
		EndIf
	Next
	Return $l_i_Best
EndFunc

; Arena spectators named on the tournament map.
Func Leveler_BisonIsSpectator($a_s_Name)
	If StringInStr($a_s_Name, "Spectator") Then Return True
	Switch $a_s_Name
		Case "Anton", "Egil Fireteller", "Gunnar Poundfist", "Herta", "Jora", "Ogden Stonehealer", "Olaf Olafson", "Olrun Olafdottir", "Pyre Fierceshot", "Sif Shadowhunter", "Volsung Irongut"
			Return True
	EndSwitch
	Return False
EndFunc

#EndRegion Bison Fight
