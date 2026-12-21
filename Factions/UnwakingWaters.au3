#include-once

; Unwaking Waters (Zaishen Mission 969). Steps:
; - Enter Mission from the Kurzick outpost (298; mission map 204, ends in Harvest Temple), or the Luxon one (297) if
;   the Kurzick one isn't reachable. Same mission and map; only the start and the walk to the door differ.
; - The door west of the start stays shut up to a minute while the other team is found: retried every few seconds.
; - Kill the Afflicted team (Spirit of Life) in the way west.
; - West to Kuunavang (5100, -2450): attacking her drops her three barriers. Out of melee reach; Pain Inverter helps.
; - Cinematic into the tower with Enraged Kuunavang: beating her ends it.

Global Const $MSN_UW_KURZICK = 298, $MSN_UW_LUXON = 297, $MSN_UW_MISSION = 204 ; the outposts, and the mission
Global $g_i_MsnUwOutpost = $MSN_UW_KURZICK ; the one this run went in from
Global Const $g_a_MsnUwKuunavang[1] = [4016]
Global Const $MSN_UW_KUUNAVANG_X = 5133, $MSN_UW_KUUNAVANG_Y = -2458
Global Const $MSN_UW_DEFEAT_OBJECTIVE = 458 ; "Defeat Kuunavang": the barriers are down
Global Const $MSN_UW_DOOR_X = 11400 ; west of this, we're through the door
Global Const $MSN_UW_DOOR_MS = 120000 ; the longest to wait (usually up to a minute)
Global Const $MSN_UW_BARRIER_MS = 5 * 60000 ; the barriers not down by then: given up
Global Const $MSN_UW_TOWER_MS = 5 * 60000 ; Kuunavang in the tower not beaten by then: given up
Global Const $MSN_UW_ATTEMPTS = 2
Global Const $MSN_UW_ENTER_MS = 90000 ; Enter Mission to loaded, at most: two-party countdown (up to 60 s) plus load
; From each side's start up to the door, then (both) through it and west to the recorded spot to fight Kuunavang from
Global Const $g_a_MsnUwToDoor[2][2] = [[12269, -4062], [11608, -3970]]
Global Const $g_a_MsnUwLuxonToDoor[3][2] = [[12249, -4720], [11817, -4208], [11593, -3973]]
Global Const $g_a_MsnUwToKuunavang[7][2] = [[11290, -3984], [10663, -4174], [9711, -4347], [8745, -4090], _
        [7855, -4050], [7029, -3595], [6000, -3212]]

; True once completed; False when out of attempts or stopped
Func Msn_RunUnwakingWaters()
    $g_i_MsnUwOutpost = $MSN_UW_KURZICK
    ; Reconnected: carry on from the saved step (Msn_CarryOn); failed: retry from the outpost
    ; (side unknown then: the walk to the door starts from where we stand, Msn_UwSteps)
    If Msn_CarryingOn($MSN_UW_MISSION) Then
        If Msn_UwMission() Then Return True
        If Msn_ShouldStop() Then Return False
        Msn_LeaveMission($g_i_MsnUwOutpost)
    EndIf
    If Not Msn_TravelInto($MSN_UW_KURZICK, "Unwaking Waters (Kurzick)") Then
        Msn_Log("Trying the Luxon side instead.")
        $g_i_MsnUwOutpost = $MSN_UW_LUXON
        If Not Msn_TravelInto($MSN_UW_LUXON, "Unwaking Waters (Luxon)") Then Return False
    EndIf
    If Not Msn_SetMissionMode() Then Return False

    For $l_i_Attempt = 1 To Msn_Attempts($MSN_UW_ATTEMPTS)
        Msn_NowAttempt($l_i_Attempt, Msn_Attempts($MSN_UW_ATTEMPTS))
        If Msn_ShouldStop() Then Return False
        Msn_Log("Entering Unwaking Waters (go " & $l_i_Attempt & " of " & Msn_Attempts($MSN_UW_ATTEMPTS) & ").")
        Msn_Log("Waiting 3 s for the outpost to settle.")
        Sleep(3000)
        ; Two-party mission: the countdown for the other side can outrun Msn_EnterMission's 30 s; giving up early
        ; let the mission start mid-travel
        Msn_Log("Waiting up to " & Round($MSN_UW_ENTER_MS / 1000) & " s for the countdown (a party from the other side may join).")
        If Not Msn_EnterMission($MSN_UW_ENTER_MS) Then
            Msn_Log("Didn't get into the mission.")
            Return False
        EndIf
        Sleep(2000)
        If Msn_UwMission() Then Return True
        If Msn_ShouldStop() Then Return False
        Msn_LeaveMission($g_i_MsnUwOutpost)
    Next
    Return False
EndFunc

; The mission. True once it has ended.
Func Msn_UwMission()
    Msn_MissionStart()
    Local $l_b_Done = Msn_UwSteps()
    $g_b_Vanquisher_TransitOnly = False
    If Not $l_b_Done Then
        If Msn_PartyWiped() Then Msn_Log("The party died — the mission failed.")
        Return False
    EndIf
    Local $l_h_End = TimerInit()
    While Map_GetMapID() = $MSN_UW_MISSION And Map_GetInstanceInfo("IsExplorable") And TimerDiff($l_h_End) < 60000
        If Game_GetGameInfo("IsCinematic") Then Cinematic_SkipCinematic()
        Sleep(1000)
    WEnd
    Return True
EndFunc

; Steps, numbered for reconnects (Msn_Step)
Func Msn_UwSteps()
    If Msn_Step(1, "up to the door") Then
        ; Carrying on, the side we came in from isn't known: the way to the door that's nearer us
        If $g_b_MsnJoinNearest Then $g_i_MsnUwOutpost = Msn_UwNearerSide()
        If $g_i_MsnUwOutpost = $MSN_UW_LUXON Then
            If Not Msn_MissionWalk($g_a_MsnUwLuxonToDoor, 0, UBound($g_a_MsnUwLuxonToDoor) - 1, "Door route") Then Return Msn_UwEnded()
        ElseIf Not Msn_MissionWalk($g_a_MsnUwToDoor, 0, UBound($g_a_MsnUwToDoor) - 1, "Door route") Then
            Return Msn_UwEnded()
        EndIf
    EndIf
    ; (through already, it's passed at once)
    If Msn_Step(2, "through the door") Then
        If Not Msn_UwThroughDoor() Then Return False
    EndIf
    If Msn_Step(3, "west through the Afflicted to Kuunavang") Then
        Msn_Log("West through the Afflicted to Kuunavang.")
        If Not Msn_MissionWalk($g_a_MsnUwToKuunavang, 0, UBound($g_a_MsnUwToKuunavang) - 1, "Kuunavang route") Then Return Msn_UwEnded()
    EndIf
    ; (down already, "Defeat Kuunavang" is up and it's passed at once)
    If Msn_Step(4, "Kuunavang's barriers") Then
        If Not Msn_UwBarriers() Then Return Msn_UwEnded()
    EndIf
    If Msn_Step(5, "Enraged Kuunavang in the tower") Then
        If Not Msn_UwTower() Then Return Msn_UwEnded()
    EndIf
    Return True
EndFunc

; Carrying on up to the door: the side whose way there passes nearer us
Func Msn_UwNearerSide()
    Local $l_i_K = Msn_NearestPoint($g_a_MsnUwToDoor, 0, UBound($g_a_MsnUwToDoor) - 1)
    Local $l_i_L = Msn_NearestPoint($g_a_MsnUwLuxonToDoor, 0, UBound($g_a_MsnUwLuxonToDoor) - 1)
    If Agent_GetDistanceToXY($g_a_MsnUwLuxonToDoor[$l_i_L][0], $g_a_MsnUwLuxonToDoor[$l_i_L][1]) < _
            Agent_GetDistanceToXY($g_a_MsnUwToDoor[$l_i_K][0], $g_a_MsnUwToDoor[$l_i_K][1]) Then Return $MSN_UW_LUXON
    Return $MSN_UW_KURZICK
EndFunc

; A stopped walk/fight: fine if the mission ended
Func Msn_UwEnded()
    Return Map_GetMapID() <> $MSN_UW_MISSION Or Not Map_GetInstanceInfo("IsExplorable")
EndFunc

; The door west of the start, shut till the other team's found: try to walk through every couple of seconds. False if
; it never opens or we were stopped.
Func Msn_UwThroughDoor()
    Msn_Log("Waiting for the door to open (up to " & Round($MSN_UW_DOOR_MS / 1000) & " s).")
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < $MSN_UW_DOOR_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Agent_GetAgentInfo(-2, "X") < $MSN_UW_DOOR_X Then
            Msn_Log("Through the door after " & Round(TimerDiff($l_h_Wait) / 1000) & " s.")
            Return True
        EndIf
        If GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
            ContinueLoop
        EndIf
        Move($g_a_MsnUwToKuunavang[1][0], $g_a_MsnUwToKuunavang[1][1], 0)
        Sleep(2000)
    WEnd
    Msn_Log("The door didn't open in " & Round($MSN_UW_DOOR_MS / 1000) & " s.")
    Return False
EndFunc

; Attack Kuunavang from the shore till her barriers are down (cinematic, or "Defeat Kuunavang" up), fighting what
; comes first. False if dead, stopped or timed out.
Func Msn_UwBarriers()
    Msn_Log("Wearing down Kuunavang's barriers.")
    $g_s_MsnMAt = "Kuunavang"
    Local $l_h_Fight = TimerInit()
    While TimerDiff($l_h_Fight) < $MSN_UW_BARRIER_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Or Msn_UwEnded() Then Return False
        If Game_GetGameInfo("IsCinematic") Or Msn_UwHasObjective($MSN_UW_DEFEAT_OBJECTIVE) Then
            Msn_Log("Kuunavang's barriers are down (" & Round(TimerDiff($l_h_Fight) / 1000) & " s).")
            If Game_GetGameInfo("IsCinematic") Then Msn_MissionSkipCinematic()
            Return True
        EndIf
        Local $l_i_Kuunavang = Msn_HpLiving($g_a_MsnUwKuunavang, $MSN_UW_KUUNAVANG_X, $MSN_UW_KUUNAVANG_Y, 5000)
        If Msn_UwOthersNear(1000) > 0 Or $l_i_Kuunavang = 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
            If $l_i_Kuunavang = 0 Then Sleep(500)
            ContinueLoop
        EndIf
        Msn_HpFightOnly($g_a_MsnUwKuunavang)
        Sleep(100)
    WEnd
    Msn_Log("Kuunavang's barriers still up after " & Round($MSN_UW_BARRIER_MS / 60000) & " min.")
    Return False
EndFunc

; In the tower with Enraged Kuunavang: her only, till the mission ends. False if dead, stopped or timed out.
Func Msn_UwTower()
    Sleep(1500)
    If Game_GetGameInfo("IsCinematic") Then Msn_MissionSkipCinematic()
    Msn_Log("In the tower — Enraged Kuunavang.")
    $g_s_MsnMAt = "Enraged Kuunavang"
    Local $l_h_Fight = TimerInit()
    While TimerDiff($l_h_Fight) < $MSN_UW_TOWER_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_UwEnded() Or Game_GetGameInfo("IsCinematic") Then Return True
        If Msn_HpLiving($g_a_MsnUwKuunavang, Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), 5000) = 0 Then
            Sleep(500)
            ContinueLoop
        EndIf
        Msn_HpFightOnly($g_a_MsnUwKuunavang)
        Sleep(100)
    WEnd
    Msn_Log("Kuunavang still not beaten after " & Round($MSN_UW_TOWER_MS / 60000) & " min.")
    Return False
EndFunc

; Living foes other than Kuunavang within range of us
Func Msn_UwOthersNear($a_f_Range)
    Local $l_a_Agents = Agent_GetAgentArray(0xDB)
    If Not IsArray($l_a_Agents) Then Return 0
    Local $l_i_Count = 0
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Not EnemyFilter($l_a_Agents[$l_i_Idx]) Then ContinueLoop
        If Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "PlayerNumber") = $g_a_MsnUwKuunavang[0] Then ContinueLoop
        If Agent_GetDistance($l_a_Agents[$l_i_Idx]) <= $a_f_Range Then $l_i_Count += 1
    Next
    Return $l_i_Count
EndFunc

Func Msn_UwHasObjective($a_i_ID)
    For $l_i_Idx = 0 To Mission_GetObjectiveCount() - 1
        If Mission_GetObjectiveInfo($l_i_Idx, "ObjectiveID") = $a_i_ID Then Return True
    Next
    Return False
EndFunc
