#include-once
#include <Array.au3>

; Shim so Zaishen Runner's Factions mission scripts can run on the leveler's
; travel, native Enter Challenge, and UtilityAI fight tick.
; Normal Mode only. A Factions character enters with Foreign = False.
; Henchmen are not flagged; hero flagging runs only when heroes are in the party.

Global Const $MSN_M_FIGHT_RANGE = 1200
Global Const $MSN_TALK_RANGE = 180
Global Const $MSN_TALK_NEAR = 400
Global Const $MSN_TALK_TRIES = 5
Global Const $MSN_WALKUP_NEAR = 200
Global Const $MSN_BOSS_BODY_RANGE = 2500
Global Const $MSN_FORM_FOES = 1
Global Const $MSN_MAP_EMBARK_BEACH = 857

Global $g_b_MsnHardMode = False
Global $g_i_MsnAttempts = 0
Global $g_s_MsnRunning = ""
Global $g_s_MsnCarryOn = ""
Global $g_i_MsnCarryStep = 0
Global $g_b_MsnJoinNearest = False
Global $g_i_MsnCinematics = 0
Global $g_s_MsnMAt = ""
Global $g_s_MsnMFought = ""
Global $g_s_MsnFightHook = ""
Global $g_s_MsnFightTick = ""
Global $g_b_MsnNoLoot = False
Global $g_a_MsnPriorityModels[0]
Global $g_b_MsnFightGaveUp = False
Global $g_s_MsnGaveUpFoes = "|"
Global $g_b_MsnFormations = False
Global $g_b_MsnFormed = False
Global $g_b_MsnFormHeld = False
Global $g_b_MsnFormFollow = True
Global $g_b_MsnFormOnUs = False
Global $g_f_MsnFormX = 0
Global $g_f_MsnFormY = 0
Global $g_i_MsnFormRange = 0
Global $g_i_MsnFormFoes = 1
Global $g_s_MsnFormShape = ""
Global $g_f_MsnLeashX = 0
Global $g_f_MsnLeashY = 0
Global $g_i_MsnLeashR = 0
Global $g_a_MsnFormSpots[1][2]
Global $g_i_MsnPartyReady = 0
Global $g_b_TeamShiroRunner = False
Global $g_b_Vanquisher_TransitOnly = True
Global $g_i_Vanquisher_FightRange = 1200
Global $g_a_Vanquisher_IgnoreModels[0]
Global $g_b_MsnDodgeStorms = False
Global $g_h_MsnFormFollow = 0

Func Msn_Log($a_s_Text)
	Out("[Mission] " & $a_s_Text)
EndFunc

Func Msn_ShouldStop()
	If $g_b_LevelerPaused Then Return True
	If Not Core_IsIngame() Then Return True
	Return False
EndFunc

Func Msn_Attempts($a_i_Own)
	If $g_i_MsnAttempts > 0 Then Return $g_i_MsnAttempts
	Return $a_i_Own
EndFunc

Func Msn_NowAttempt($a_i_Attempt, $a_i_Of)
	Msn_Log("Go " & $a_i_Attempt & " of " & $a_i_Of & ".")
EndFunc

Func Msn_CarryingOn($a_i_Map)
	If $g_s_MsnCarryOn = "" Or $g_s_MsnCarryOn <> $g_s_MsnRunning Then Return False
	If Map_GetMapID() = $a_i_Map And Map_GetInstanceInfo("IsExplorable") Then Return True
	$g_s_MsnCarryOn = ""
	Return False
EndFunc

Func Msn_Step($a_i_Step, $a_s_What)
	$g_b_MsnJoinNearest = False
	Msn_Log("Step " & $a_i_Step & ": " & $a_s_What)
	Return True
EndFunc

Func Msn_MissionStart()
	$g_s_MsnFightHook = ""
	$g_s_MsnFightTick = ""
	$g_b_MsnNoLoot = False
	$g_i_MsnLeashR = 0
	$g_b_MsnFightGaveUp = False
	$g_s_MsnGaveUpFoes = "|"
	$g_b_MsnFormations = False
	$g_i_MsnFormFoes = $MSN_FORM_FOES
	$g_s_MsnFormShape = ""
	$g_i_MsnFormRange = 0
	$g_b_MsnFormFollow = True
	$g_b_MsnFormed = False
	$g_b_MsnFormHeld = False
	$g_b_Vanquisher_TransitOnly = True
	Local $l_a_None[0]
	$g_a_Vanquisher_IgnoreModels = $l_a_None
	$g_a_MsnPriorityModels = $l_a_None
	Leveler_PrepareCombatAI()
EndFunc

; Native Enter Challenge. Do not pass Foreign = True.
Func Msn_EnterMission($a_i_WaitMs = 30000)
	If Map_GetInstanceInfo("IsExplorable") And Not Map_GetInstanceInfo("IsOutpost") And Not Map_GetInstanceInfo("IsLoading") Then Return True
	If Not Map_GetInstanceInfo("IsOutpost") Then
		Msn_Log("Cannot enter from map " & Map_GetMapID() & ".")
		Return False
	EndIf
	Msn_Log("Enter Challenge (native).")
	Ui_EnterChallenge(False, False)
	Local $l_h_Wait = TimerInit()
	While TimerDiff($l_h_Wait) < $a_i_WaitMs
		If Msn_ShouldStop() Then Return False
		If Map_GetInstanceInfo("IsLoading") Then
			Sleep(250)
			ContinueLoop
		EndIf
		If Game_GetGameInfo("IsCinematic") Then
			Sleep(250)
			ContinueLoop
		EndIf
		If Map_GetInstanceInfo("IsExplorable") And Not Map_GetInstanceInfo("IsOutpost") Then
			Sleep(1500)
			Msn_Log("Mission instance loaded on map " & Map_GetMapID() & ".")
			Return True
		EndIf
		Sleep(250)
	WEnd
	Msn_Log("The mission did not load.")
	Return False
EndFunc

Func Msn_LeaveMission($a_i_Outpost)
	$g_s_MsnCarryOn = ""
	$g_b_MsnJoinNearest = False
	Local $l_h_Wait = TimerInit()
	While Map_GetInstanceInfo("IsLoading") And TimerDiff($l_h_Wait) < 15000
		Sleep(500)
	WEnd
	If Map_GetInstanceInfo("IsExplorable") And Not Msn_PartyWiped() Then
		Msn_Log("Resigning to leave the mission.")
		Chat_SendChat("resign", "/")
		$l_h_Wait = TimerInit()
		While Map_GetInstanceInfo("IsExplorable") And Not Msn_PartyWiped() And TimerDiff($l_h_Wait) < 30000
			Sleep(500)
		WEnd
	EndIf
	If Map_GetInstanceInfo("IsExplorable") And Msn_PartyWiped() Then Map_ReturnToOutpost(False)
	$l_h_Wait = TimerInit()
	While Not (Map_GetInstanceInfo("IsOutpost") And Not Map_GetInstanceInfo("IsLoading")) And TimerDiff($l_h_Wait) < 30000
		Sleep(500)
	WEnd
	If Map_GetInstanceInfo("IsExplorable") Then
		Msn_Log("Still in the mission. Travelling to map " & $a_i_Outpost & ".")
		Leveler_Travel($a_i_Outpost)
	EndIf
	Sleep(1500)
EndFunc

Func Msn_SetMissionMode()
	$g_b_MsnHardMode = False
	If Not Map_GetInstanceInfo("IsOutpost") Then Return False
	Ui_SetDifficulty(False)
	Return True
EndFunc

; Travel in, add henchmen, then rezone. Enter Challenge in the same instance that changed the party is 007.
Func Msn_TravelInto($a_i_Outpost, $a_s_Name)
	$g_s_MsnRunning = $a_s_Name
	If Not Map_IsMapUnlocked($a_i_Outpost) Then
		Msn_Log($a_s_Name & " (map " & $a_i_Outpost & ") is not unlocked.")
		Return False
	EndIf
	If Map_GetMapID() <> $a_i_Outpost Or Not Map_GetInstanceInfo("IsOutpost") Then
		Msn_Log("Travelling to " & $a_s_Name & ".")
		If Not Leveler_Travel($a_i_Outpost) Then Return False
	EndIf
	If Not Map_GetInstanceInfo("IsOutpost") Then Return False
	; Imperial Sanctum is run without henchmen. The story step leaves them before this call.
	If $a_i_Outpost <> 226 Then Leveler_PrepareMissionParty()
	Msn_Log("Rezoning so the party is settled before Enter Challenge.")
	If Not Leveler_Travel($a_i_Outpost, True) Then Return False
	Ui_SetDifficulty(False)
	$g_i_MsnPartyReady = Map_GetMapID()
	Return Map_GetMapID() = $a_i_Outpost And Map_GetInstanceInfo("IsOutpost")
EndFunc

Func Msn_PartyWiped()
	Return Party_GetPartyContextInfo("IsDefeated") Or Party_IsWiped()
EndFunc

Func Msn_MissionDown()
	If Msn_PartyWiped() Then Return True
	If Not GetIsDead(-2) Then Return False
	Local $l_h_Dead = TimerInit()
	While GetIsDead(-2) And Not Msn_PartyWiped() And TimerDiff($l_h_Dead) < 120000
		If Msn_ShouldStop() Then Return True
		Sleep(500)
	WEnd
	If GetIsDead(-2) Then Return True
	Msn_Log("Resurrected. Carrying on.")
	Return False
EndFunc

Func Msn_PartyReady($a_i_WaitMs = 0)
	Local $l_h_Wait = TimerInit()
	While 1
		Local $l_b_Ready = Agent_GetAgentInfo(-2, "HPPercent") >= 0.6 And Not GetIsDead(-2)
		If $l_b_Ready Then Return True
		If TimerDiff($l_h_Wait) >= $a_i_WaitMs Or Msn_ShouldStop() Or Msn_MissionDown() Then Return False
		If GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
		Sleep(500)
	WEnd
EndFunc

Func Msn_MissionConsumables($a_b_Force = False)
	Return True
EndFunc

Func Msn_MissionSkipCinematic()
	If Not Game_GetGameInfo("IsCinematic") And Not Leveler_InCinematic() Then Return
	Local $l_h_Skip = TimerInit()
	While (Game_GetGameInfo("IsCinematic") Or Leveler_InCinematic()) And TimerDiff($l_h_Skip) < 8000
		If Map_GetInstanceInfo("IsLoading") Then Return
		Cinematic_SkipCinematic()
		Sleep(250)
	WEnd
EndFunc

Func Msn_MissionAwaitEnd($a_i_Map, $a_i_WaitMs)
	Msn_Log("Waiting for the mission to end.")
	Local $l_h_Wait = TimerInit()
	While TimerDiff($l_h_Wait) < $a_i_WaitMs
		If Game_GetGameInfo("IsCinematic") Or Not Map_GetInstanceInfo("IsExplorable") Or Map_GetMapID() <> $a_i_Map Then Return True
		If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
		If GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
		Sleep(400)
	WEnd
	Return False
EndFunc

Func Msn_MissionGadget($a_i_GadgetID, $a_f_X, $a_f_Y)
	Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_GADGET)
	If Not IsArray($l_a_Agents) Then Return 0
	Local $l_i_Best = 0, $l_f_Best = 1000000000
	For $l_i_Idx = 1 To $l_a_Agents[0]
		If Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "GadgetID") <> $a_i_GadgetID Then ContinueLoop
		Local $l_f_Dist = ComputeDistance($a_f_X, $a_f_Y, Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "X"), Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Y"))
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "ID")
		EndIf
	Next
	Return $l_i_Best
EndFunc

Func Msn_NearestPoint(Const ByRef $a_a_Path, $a_i_From, $a_i_To)
	Local $l_i_Step = $a_i_To >= $a_i_From ? 1 : -1
	Local $l_i_Best = $a_i_From, $l_f_Best = 1000000000
	Local $l_i_Idx = $a_i_From
	While 1
		If ($l_i_Step = 1 And $l_i_Idx > $a_i_To) Or ($l_i_Step = -1 And $l_i_Idx < $a_i_To) Then ExitLoop
		Local $l_f_Dist = Agent_GetDistanceToXY($a_a_Path[$l_i_Idx][0], $a_a_Path[$l_i_Idx][1])
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $l_i_Idx
		EndIf
		$l_i_Idx += $l_i_Step
	WEnd
	Return $l_i_Best
EndFunc

Func Msn_MissionWalk(Const ByRef $a_a_Path, $a_i_From, $a_i_To, $a_s_Name, $a_i_Aggro = $MSN_M_FIGHT_RANGE, $a_s_AtPoint = "")
	Local $l_i_Step = $a_i_To >= $a_i_From ? 1 : -1
	Local $l_i_Idx = $a_i_From
	If $g_b_MsnJoinNearest Then
		$g_b_MsnJoinNearest = False
		$l_i_Idx = Msn_NearestPoint($a_a_Path, $a_i_From, $a_i_To)
	EndIf
	Msn_Log("Walking " & $a_s_Name & ".")
	Local $l_h_Progress = TimerInit()
	While 1
		If ($l_i_Step = 1 And $l_i_Idx > $a_i_To) Or ($l_i_Step = -1 And $l_i_Idx < $a_i_To) Then Return True
		If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
		If Not Map_GetInstanceInfo("IsExplorable") Then Return False
		If TimerDiff($l_h_Progress) > 5 * 60000 Then
			Msn_Log("No progress on " & $a_s_Name & ".")
			Return False
		EndIf
		Local $l_f_X = $a_a_Path[$l_i_Idx][0], $l_f_Y = $a_a_Path[$l_i_Idx][1]
		$g_s_MsnMAt = $a_s_Name
		If $a_i_Aggro > 0 And GetNumberOfFoesInRangeOfAgent(-2, $a_i_Aggro) > 0 Then
			Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $a_i_Aggro)
			$l_h_Progress = TimerInit()
			ContinueLoop
		EndIf
		If Agent_GetDistanceToXY($l_f_X, $l_f_Y) <= 200 Then
			If $a_s_AtPoint <> "" Then
				Local $l_v_At = Call($a_s_AtPoint)
				If Not @error And $l_v_At = False Then Return False
			EndIf
			$l_i_Idx += $l_i_Step
			$l_h_Progress = TimerInit()
			ContinueLoop
		EndIf
		Move($l_f_X, $l_f_Y, 0)
		Sleep(200)
	WEnd
	Return False
EndFunc

Func Msn_MissionStepTo($a_f_X, $a_f_Y)
	Local $l_h_Step = TimerInit()
	While TimerDiff($l_h_Step) < 4000
		If Msn_ShouldStop() Or Msn_MissionDown() Then Return
		If Agent_GetDistanceToXY($a_f_X, $a_f_Y) < 100 Then Return
		Move($a_f_X, $a_f_Y, 0)
		Sleep(300)
	WEnd
EndFunc

Func Msn_MissionFight($a_f_X, $a_f_Y, $a_i_Range = $MSN_M_FIGHT_RANGE)
	If $g_s_MsnFightHook <> "" Then Return Call($g_s_MsnFightHook, $a_f_X, $a_f_Y, $a_i_Range)
	If Msn_MissionDown() Then Return
	If $g_s_MsnFightTick <> "" Then
		Local $l_v_Tick = Call($g_s_MsnFightTick)
		If Not @error And $l_v_Tick = True Then Return
	EndIf
	$g_i_Vanquisher_FightRange = $a_i_Range
	If $g_b_MsnFormations Then Msn_FormFight($a_i_Range, False)
	Local $l_h_Fight = TimerInit()
	While GetNumberOfFoesInRangeOfAgent(-2, $a_i_Range) > 0 And TimerDiff($l_h_Fight) < 90000
		If Msn_ShouldStop() Or Msn_MissionDown() Then Return
		If Not Map_GetInstanceInfo("IsExplorable") Then Return
		If $g_s_MsnFightTick <> "" Then Call($g_s_MsnFightTick)
		Leveler_CombatTick()
		Sleep(80)
	WEnd
EndFunc

Func Msn_KillBoss($a_i_Model, $a_f_X, $a_f_Y, $a_s_Name, $a_i_Map, $a_i_MaxMs)
	Msn_Log("Going for " & $a_s_Name & ".")
	$g_s_MsnMAt = $a_s_Name
	Local $l_h_Wait = TimerInit(), $l_b_Seen = False
	While TimerDiff($l_h_Wait) < $a_i_MaxMs
		If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
		If Map_GetMapID() <> $a_i_Map Or Not Map_GetInstanceInfo("IsExplorable") Or Game_GetGameInfo("IsCinematic") Then Return True
		Local $l_i_Agent = Msn_LivingModel($a_i_Model)
		If $l_i_Agent <> 0 Then
			$l_b_Seen = True
		ElseIf $l_b_Seen Or Msn_DeadModelNear($a_i_Model, $a_f_X, $a_f_Y, $MSN_BOSS_BODY_RANGE) Then
			Msn_Log($a_s_Name & " is dead.")
			Return True
		EndIf
		If GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then
			Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
		ElseIf $l_i_Agent <> 0 Then
			Move(Agent_GetAgentInfo($l_i_Agent, "X"), Agent_GetAgentInfo($l_i_Agent, "Y"), 0)
		Else
			Move($a_f_X, $a_f_Y, 0)
		EndIf
		Sleep(200)
	WEnd
	Msn_Log($a_s_Name & " was not dead in time.")
	Return False
EndFunc

Func Msn_FindNpc($a_i_Npc, $a_f_X, $a_f_Y)
	Local $l_a_Agents = Agent_GetAgentArray(0xDB)
	If Not IsArray($l_a_Agents) Then Return 0
	Local $l_i_Best = 0, $l_f_Best = 1000000000
	For $l_i_Idx = 1 To $l_a_Agents[0]
		If Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "PlayerNumber") <> $a_i_Npc Then ContinueLoop
		Local $l_f_Dist = ComputeDistance($a_f_X, $a_f_Y, Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "X"), Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Y"))
		If $l_f_Dist >= $l_f_Best Then ContinueLoop
		$l_f_Best = $l_f_Dist
		$l_i_Best = Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "ID")
	Next
	Return $l_i_Best
EndFunc

Func Msn_WalkUpTo($a_f_X, $a_f_Y, $a_i_Try = 1)
	Local $l_h_Walk = TimerInit()
	While TimerDiff($l_h_Walk) < 20000
		If Agent_GetDistanceToXY($a_f_X, $a_f_Y) <= $MSN_WALKUP_NEAR Then Return
		If Msn_ShouldStop() Or Msn_MissionDown() Then Return
		Move($a_f_X, $a_f_Y, 0)
		Sleep(250)
	WEnd
EndFunc

Func Msn_TalkToNpcOnce($a_i_Npc, $a_f_X, $a_f_Y, $a_s_Who)
	Local $l_i_Agent = Msn_FindNpc($a_i_Npc, $a_f_X, $a_f_Y)
	If $l_i_Agent = 0 Then
		If Agent_GetDistanceToXY($a_f_X, $a_f_Y) > 200 Then Map_Move($a_f_X, $a_f_Y)
		Return False
	EndIf
	If Agent_GetDistance($l_i_Agent) > $MSN_TALK_RANGE Then
		Map_Move(Agent_GetAgentInfo($l_i_Agent, "X"), Agent_GetAgentInfo($l_i_Agent, "Y"))
		Sleep(400)
	EndIf
	If Agent_GetDistance($l_i_Agent) > $MSN_TALK_NEAR Then Return False
	Agent_ChangeTarget($l_i_Agent)
	Agent_GoNPC($l_i_Agent)
	Sleep(700)
	Return Agent_GetDistance($l_i_Agent) < $MSN_TALK_NEAR
EndFunc

Func Msn_TalkToNpc($a_i_Npc, $a_f_X, $a_f_Y, $a_s_Who)
	For $l_i_Try = 1 To $MSN_TALK_TRIES
		If Msn_TalkToNpcOnce($a_i_Npc, $a_f_X, $a_f_Y, $a_s_Who) Then Return True
		If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
		Msn_WalkUpTo($a_f_X, $a_f_Y, $l_i_Try)
	Next
	Msn_Log("Could not talk to " & $a_s_Who & ".")
	Return False
EndFunc

Func Msn_FoesNear($a_f_X, $a_f_Y, $a_f_Range)
	Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
	If Not IsArray($l_a_Agents) Then Return 0
	Local $l_i_Count = 0
	For $l_i_Idx = 1 To $l_a_Agents[0]
		If Not EnemyFilter($l_a_Agents[$l_i_Idx]) Then ContinueLoop
		If ComputeDistance($a_f_X, $a_f_Y, Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "X"), Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Y")) <= $a_f_Range Then $l_i_Count += 1
	Next
	Return $l_i_Count
EndFunc

Func Msn_FoesToFight($a_i_Range)
	Return GetNumberOfFoesInRangeOfAgent(-2, $a_i_Range)
EndFunc

Func Msn_LivingModel($a_i_Model)
	Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
	If Not IsArray($l_a_Agents) Then Return 0
	For $l_i_Idx = 1 To $l_a_Agents[0]
		If Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "PlayerNumber") <> $a_i_Model Or Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "IsDead") Then ContinueLoop
		Return $l_a_Agents[$l_i_Idx]
	Next
	Return 0
EndFunc

Func Msn_DeadModelNear($a_i_Model, $a_f_X, $a_f_Y, $a_f_Range)
	Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
	If Not IsArray($l_a_Agents) Then Return False
	For $l_i_Idx = 1 To $l_a_Agents[0]
		If Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "PlayerNumber") <> $a_i_Model Or Not Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "IsDead") Then ContinueLoop
		If ComputeDistance($a_f_X, $a_f_Y, Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "X"), Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Y")) <= $a_f_Range Then Return True
	Next
	Return False
EndFunc

Func Msn_AmHasObjective($a_i_ID)
	For $l_i_Idx = 0 To Mission_GetObjectiveCount() - 1
		If Mission_GetObjectiveInfo($l_i_Idx, "ObjectiveID") = $a_i_ID Then Return True
	Next
	Return False
EndFunc

Func Msn_GmObjectiveDone($a_i_ID)
	For $l_i_Idx = 0 To Mission_GetObjectiveCount() - 1
		If Mission_GetObjectiveInfo($l_i_Idx, "ObjectiveID") = $a_i_ID Then Return BitAND(Mission_GetObjectiveInfo($l_i_Idx, "State"), 2) <> 0
	Next
	Return False
EndFunc

Func Msn_GcUnflagHeroes()
	Local $l_i_Heroes = Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
	For $l_i_Hero = 1 To $l_i_Heroes
		Party_CancelHero($l_i_Hero)
	Next
	Party_CancelAll()
	$g_b_MsnFormed = False
EndFunc

Func Msn_HpLiving(Const ByRef $a_a_Npcs, $a_f_X, $a_f_Y, $a_f_Range)
	Local $l_a_Agents = Agent_GetAgentArray(0xDB)
	If Not IsArray($l_a_Agents) Then Return 0
	Local $l_i_Best = 0, $l_f_Best = $a_f_Range
	For $l_i_Idx = 1 To $l_a_Agents[0]
		Local $l_i_Npc = Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "PlayerNumber"), $l_b_Match = False
		For $l_i_N = 0 To UBound($a_a_Npcs) - 1
			If $l_i_Npc = $a_a_Npcs[$l_i_N] Then $l_b_Match = True
		Next
		If Not $l_b_Match Or Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "IsDead") Then ContinueLoop
		Local $l_f_Dist = ComputeDistance($a_f_X, $a_f_Y, Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "X"), Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Y"))
		If $l_f_Dist > $l_f_Best Then ContinueLoop
		$l_f_Best = $l_f_Dist
		$l_i_Best = Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "ID")
	Next
	Return $l_i_Best
EndFunc

Func Msn_HpFightOnly(Const ByRef $a_a_Npcs)
	If Msn_HpLiving($a_a_Npcs, Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), 6000) = 0 And GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) = 0 Then Return
	Leveler_CombatTick()
EndFunc

Func Msn_FormFight($a_i_Range, $a_b_Log = True)
	If Party_GetMyPartyInfo("ArrayHeroPartyMemberSize") < 1 Then Return
	If $g_b_MsnFormed And ($g_b_MsnFormHeld Or Agent_GetDistanceToXY($g_f_MsnFormX, $g_f_MsnFormY) <= 600) Then Return
	Msn_FormSet(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), 1)
EndFunc

Func Msn_FormSet($a_f_ToX, $a_f_ToY, $a_i_Foes, $a_f_AtX = Default, $a_f_AtY = Default, $a_b_Log = True)
	Local $l_i_Heroes = Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
	If $l_i_Heroes < 1 Then Return
	Local $l_f_X = Agent_GetAgentInfo(-2, "X"), $l_f_Y = Agent_GetAgentInfo(-2, "Y")
	If Not IsKeyword($a_f_AtX) Then
		$l_f_X = $a_f_AtX
		$l_f_Y = $a_f_AtY
	EndIf
	Local $l_i_Hero
	For $l_i_Hero = 1 To $l_i_Heroes
		Party_CommandHero($l_i_Hero, $l_f_X + ($l_i_Hero - ($l_i_Heroes + 1) / 2) * 140, $l_f_Y)
	Next
	$g_b_MsnFormed = True
	$g_f_MsnFormX = $l_f_X
	$g_f_MsnFormY = $l_f_Y
EndFunc

Func Msn_FormFits($a_f_X, $a_f_Y, $a_f_FromX, $a_f_FromY)
	Return ComputeDistance($a_f_FromX, $a_f_FromY, $a_f_X, $a_f_Y) < 2500
EndFunc

Func Msn_FormHold($a_b_Hold)
	$g_b_MsnFormHeld = $a_b_Hold
EndFunc

Func Msn_DodgeStorm()
	If Not $g_b_MsnDodgeStorms Then Return
EndFunc

Func Move($aX, $aY, $aRandom = 50)
	If Agent_GetAgentPtr(-2) = 0 Then Return False
	Return Map_Move($aX, $aY, $aRandom)
EndFunc

Func ComputeDistance($aX1, $aY1, $aX2, $aY2)
	Return Sqrt(($aX1 - $aX2) ^ 2 + ($aY1 - $aY2) ^ 2)
EndFunc

Func GetIsDead($aAgent = -2)
	Return Agent_GetAgentInfo($aAgent, "IsDead")
EndFunc

Func EnemyFilter($aAgent)
	If Agent_GetAgentPtr($aAgent) = 0 Then Return False
	If Agent_GetAgentInfo($aAgent, "Allegiance") <> $GC_I_ALLEGIANCE_ENEMY Then Return False
	If Agent_GetAgentInfo($aAgent, "IsDead") Then Return False
	Return True
EndFunc

Func GetNumberOfFoesInRangeOfAgent($aAgentID = -2, $aRange = 1320, $aType = 0, $aReturnMode = 0, $aCustomFilter = "")
	Local $l_i_Count = 0
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $i
	For $i = 1 To $l_i_Max - 1
		If Not EnemyFilter($i) Then ContinueLoop
		If Agent_GetDistance($i, $aAgentID) <= $aRange Then $l_i_Count += 1
	Next
	Return $l_i_Count
EndFunc

Func _Vanquisher_PathfinderReady()
	Return Leveler_PathMeshReady()
EndFunc

; Point list [n][2]. Leveler_FindPath starts at the player; otherwise a straight segment.
Func _Vanquisher_FindWalkPath($a_f_ToX, $a_f_ToY, $a_i_ToLayer = -1, $a_f_FromX = 0, $a_f_FromY = 0, $a_b_Smooth = True)
	Local $l_f_MeX = Agent_GetAgentInfo(-2, "X"), $l_f_MeY = Agent_GetAgentInfo(-2, "Y")
	If ComputeDistance($l_f_MeX, $l_f_MeY, $a_f_FromX, $a_f_FromY) < 600 And Leveler_PathMeshReady() Then
		Local $l_a_Found = Leveler_FindPath($a_f_ToX, $a_f_ToY)
		If Not @error And IsArray($l_a_Found) And UBound($l_a_Found) > 0 Then
			Local $l_a_Path[UBound($l_a_Found)][2]
			Local $i
			For $i = 0 To UBound($l_a_Found) - 1
				$l_a_Path[$i][0] = $l_a_Found[$i][0]
				$l_a_Path[$i][1] = $l_a_Found[$i][1]
			Next
			Return $l_a_Path
		EndIf
	EndIf
	Local $l_a_Straight[1][2] = [[$a_f_ToX, $a_f_ToY]]
	Return $l_a_Straight
EndFunc
