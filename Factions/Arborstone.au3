#include-once

; Arborstone (Zaishen Mission). Enter Mission from the outpost (same map). No bonus; reward by time.
; - Escort Danika (she lags) to the cathedral doors; she opens them.
; - Kill the five guardian groups in the hall, take the Urn of Saint Viktor (a bundle) up on the platform.
; - Out with the Urn to the Stone Judge. Danika now follows only the Urn's bearer; the Urn is dropped each fight
;   (its shield) and picked up after.
; - Kill the Stone Judge and Stone Souls; guard Danika at the door till she opens it (mission ends).

Global Const $MSN_AB_MAP = 218 ; outpost and mission both
Global Const $MSN_AB_ATTEMPTS = 2
Global Const $MSN_AB_URN = 6104 ; item model
Global Const $MSN_AB_DANIKA = 3091, $MSN_AB_DANIKA_X = -7730, $MSN_AB_DANIKA_Y = 6386
Global Const $MSN_AB_GATE = 382 ; "Escort Danika to the door of the cathedral so she can open it."
Global Const $MSN_AB_GUARDIANS = 383 ; "Clear the cathedral of the guardians binding the Urn..."
Global Const $MSN_AB_SOULS = 385 ; "Make your way out of the cathedral! Defeat the guardian Stone Souls."
Global Const $MSN_AB_DONE = 2 ; objective state's completed bit (states seen: 5, 7, 3)
Global Const $MSN_AB_URN_X = -3688, $MSN_AB_URN_Y = -1910 ; on the platform
Global Const $MSN_AB_JUDGE_X = 10964, $MSN_AB_JUDGE_Y = -16737 ; fight spot
Global Const $MSN_AB_JUDGE_LEASH = 1500
Global Const $MSN_AB_STONE_JUDGE_X = 11922, $MSN_AB_STONE_JUDGE_Y = -17580 ; the Judge's spot
Global Const $MSN_AB_GATE_MS = 3 * 60000
Global Const $MSN_AB_HALL_MS = 8 * 60000
Global Const $MSN_AB_JUDGE_MS = 8 * 60000
Global Const $MSN_AB_DOOR_MS = 5 * 60000
Global Const $MSN_AB_FIGHT_MS = 3 * 60000 ; then pick the Urn up anyway
Global Const $MSN_AB_DANIKA_NEAR = 1200
Global Const $MSN_AB_DANIKA_LAG = 1800
Global Const $MSN_AB_DANIKA_WAIT_MS = 30000 ; then go back for her
Global Const $MSN_AB_FETCHES = 6 ; then another go at the mission
Global $g_b_MsnAbCarry = False ; carrying the Urn (from the platform on)
Global Const $MSN_AB_DANIKA_REACH = 600 ; close enough for her to follow the Urn again
Global $g_i_MsnAbFetches = 0
Global $g_f_MsnAbBackDist = 1e12 ; her distance at the last waypoint while going back
Global $g_a_MsnAbPath[1][2] ; path being walked, for going back for Danika

Global Const $g_a_MsnAbToGate[30][2] = [ _
        [-7618, 6747], [-7695, 6190], [-7717, 5612], [-7715, 5045], [-7839, 4492], [-8353, 4157], [-8863, 3867], [-9336, 3524], _
        [-9849, 3253], [-10359, 2887], [-10771, 2481], [-11077, 1986], [-11336, 1459], [-11603, 916], [-11639, 353], [-11677, -223], _
        [-11488, -819], [-11600, -1393], [-11023, -1291], [-10512, -1002], [-10475, -432], [-10672, 153], [-10823, 735], [-10427, 1215], _
        [-9937, 1514], [-9377, 1678], [-8795, 1756], [-8210, 1817], [-7642, 1774], [-7107, 1480]]
Global Const $g_a_MsnAbToHall[16][2] = [ _
        [-6895, 1266], [-6628, 693], [-6201, 310], [-5856, -147], [-5427, -519], [-5428, -1047], [-5737, -1546], [-5966, -2083], _
        [-5750, -2679], [-5390, -3123], [-5007, -3580], [-4508, -3925], [-3998, -3768], [-3553, -3389], [-3156, -2964], [-2727, -2570]]
Global Const $g_a_MsnAbToUrn[12][2] = [ _
        [-2682, -2504], [-2393, -2027], [-2014, -1602], [-1752, -1066], [-2123, -638], [-2501, -221], [-2905, 220], [-3420, 219], _
        [-3555, -338], [-3752, -888], [-3936, -1441], [-3745, -1869]]
Global Const $g_a_MsnAbToJudge[63][2] = [ _
        [-5979, 420], [-5544, 44], [-5043, -262], [-4685, -737], [-4912, -1288], [-5308, -1696], [-5613, -2167], [-5584, -2721], _
        [-5192, -3159], [-4759, -3553], [-4244, -3788], [-3772, -3540], [-3333, -3189], [-2797, -3048], [-2254, -3302], [-1861, -3685], _
        [-1477, -4092], [-1054, -4510], [-647, -4928], [-260, -5346], [-75, -5911], [-230, -6463], [-491, -6986], [-756, -7490], _
        [-1037, -8004], [-1042, -8539], [-721, -9005], [-398, -9519], [34, -9968], [445, -10357], [857, -10786], [1248, -11240], _
        [1644, -11693], [2049, -12115], [2477, -12510], [2927, -12889], [3471, -12892], [3554, -12375], [3159, -11964], [2769, -11558], _
        [2389, -11127], [2082, -10650], [2235, -10117], [2641, -9740], [3197, -9726], [3623, -10087], [4121, -10372], [4603, -10705], _
        [5068, -11041], [5515, -11363], [5999, -11697], [6487, -12104], [6878, -12536], [7282, -12962], [7678, -13381], [8076, -13813], _
        [8524, -14182], [8951, -14585], [9392, -15008], [9804, -15403], [10228, -15808], [10660, -16219], [10964, -16737]]
Global Const $g_a_MsnAbToExit[4][2] = [ _
        [10958, -16712], [11044, -17261], [11070, -17770], [10751, -18251]]

; True once the mission is completed
Func Msn_RunArborstone()
    If Msn_CarryingOn($MSN_AB_MAP) Then
        If Msn_AbMission() Then Return True
        If Msn_ShouldStop() Then Return False
        Msn_LeaveMission($MSN_AB_MAP)
    EndIf
    If Not Msn_TravelInto($MSN_AB_MAP, "Arborstone") Then Return False
    If Not Msn_SetMissionMode() Then Return False

    For $l_i_Attempt = 1 To Msn_Attempts($MSN_AB_ATTEMPTS)
        Msn_NowAttempt($l_i_Attempt, Msn_Attempts($MSN_AB_ATTEMPTS))
        If Msn_ShouldStop() Then Return False
        Msn_Log("Entering Arborstone (go " & $l_i_Attempt & " of " & Msn_Attempts($MSN_AB_ATTEMPTS) & ").")
        Msn_Log("Waiting 3 s for the outpost to settle.")
        Sleep(3000)
        If Not Msn_EnterMission() Then
            Msn_Log("Didn't get into the mission.")
            Return False
        EndIf
        Sleep(2000)
        If Msn_AbMission() Then Return True
        If Msn_ShouldStop() Then Return False
        Msn_LeaveMission($MSN_AB_MAP)
    Next
    Return False
EndFunc

; True once the mission has ended (out of the map).
Func Msn_AbMission()
    Msn_MissionStart()
    $g_s_MsnFightHook = "Msn_AbFight" ; drops/picks up the Urn round every fight
    $g_b_MsnAbCarry = False
    $g_i_MsnAbFetches = 0
    Local $l_b_Done = Msn_AbSteps()
    $g_s_MsnFightHook = ""
    $g_b_MsnAbCarry = False
    $g_i_MsnLeashR = 0
    $g_b_MsnFormations = False
    $g_b_Vanquisher_TransitOnly = False
    If Not $l_b_Done Then
        If Msn_PartyWiped() Then Msn_Log("The party died — the mission failed.")
        Return False
    EndIf
    Local $l_h_End = TimerInit()
    While Not Msn_AbEnded() And TimerDiff($l_h_End) < 90000
        If Game_GetGameInfo("IsCinematic") Then Cinematic_SkipCinematic()
        Sleep(1000)
    WEnd
    If Not Msn_AbEnded() Then
        Msn_Log("Still in the mission 90 s after it should have ended — it didn't.")
        Return False
    EndIf
    Return True
EndFunc

; Steps (for reconnect carry-on); waits end at once if their objective is already done.
Func Msn_AbSteps()
    If Msn_Step(1, "Danika down to the cathedral doors") Then
        Msn_Log("Taking Danika down to the cathedral doors.")
        If Not Msn_AbWalk($g_a_MsnAbToGate, 0, "the cathedral doors") Then Return Msn_AbEnded()
    EndIf
    If Msn_Step(2, "Danika opening the doors") Then
        If Not Msn_AbGate() Then Return False
    EndIf
    If Msn_Step(3, "into the cathedral hall") Then
        Msn_Log("Clearing the guardians in the cathedral.")
        If Not Msn_AbWalk($g_a_MsnAbToHall, 0, "the cathedral hall") Then Return Msn_AbEnded()
    EndIf
    If Msn_Step(4, "the guardians in the hall") Then
        If Not Msn_AbHall() Then Return False
    EndIf
    If Msn_Step(5, "up to the Urn of Saint Viktor") Then
        Msn_Log("Up to the Urn of Saint Viktor.")
        ; Danika isn't waited for: she makes her own way, and taking the Urn puts everyone back by the doors.
        ; Start from the hall's end, not the nearest Urn point (that skips the loop round the stairs); nearest only
        ; after a reconnect.
        Local $l_i_UrnFrom = 0
        If $g_b_MsnJoinNearest Then
            $l_i_UrnFrom = Msn_AbNearestPoint($g_a_MsnAbToUrn, UBound($g_a_MsnAbToUrn) - 1)
        ElseIf Not Msn_AbHallTo(UBound($g_a_MsnAbToHall) - 1, UBound($g_a_MsnAbToHall) - 1) Then
            Return Msn_AbEnded()
        EndIf
        If Not Msn_AbWalk($g_a_MsnAbToUrn, $l_i_UrnFrom, "the Urn", "Msn_AbAtPointNoDanika") Then Return Msn_AbEnded()
    EndIf
    If Msn_Step(6, "taking the Urn") Then
        If Not Msn_AbTakeUrn() Then Return False
    EndIf
    If Msn_Step(7, "out with the Urn to the Stone Judge") Then
        ; Danika follows only the Urn from here
        If $g_b_MsnJoinNearest And Not Msn_AbRetakeUrn(True) Then Return False
        Msn_Log("Out through the cathedral with the Urn, to the Stone Judge.")
        If Not Msn_AbWalk($g_a_MsnAbToJudge, Msn_AbNearestPoint($g_a_MsnAbToJudge, 10), "the Stone Judge") Then Return Msn_AbEnded()
    EndIf
    If Msn_Step(8, "the Stone Judge and the Stone Souls") Then
        If $g_b_MsnJoinNearest And Not Msn_AbRetakeUrn(True) Then Return False
        If Not Msn_AbJudge() Then Return Msn_AbEnded()
    EndIf
    If Msn_Step(9, "Danika opening the door") Then
        ; She runs to the door herself; the Urn is only a shield now, optional
        If $g_b_MsnJoinNearest Then Msn_AbRetakeUrn(False)
        Msn_Log("To the door with Danika.")
        $g_a_MsnAbPath = $g_a_MsnAbToExit
        Msn_MissionWalk($g_a_MsnAbToExit, 0, UBound($g_a_MsnAbToExit) - 1, "the door", $MSN_M_FIGHT_RANGE, "Msn_AbAtPointNoDanika")
    EndIf
    Return Msn_AbDoor()
EndFunc

; After a reconnect: retake the Urn from nearby. Not found and $a_b_Needed (Danika must follow it): False (start over).
Func Msn_AbRetakeUrn($a_b_Needed)
    $g_b_MsnAbCarry = True
    If Msn_AbHolding() Then Return True
    Msn_Log("Not holding the Urn after the reconnect — looking for it about us.")
    If Msn_AbPickUpUrn() Then Return True
    If Not $a_b_Needed Then
        Msn_Log("The Urn isn't anywhere near after the reconnect — on to the door without it.")
        $g_b_MsnAbCarry = False
        Return True
    EndIf
    Msn_Log("The Urn isn't anywhere near after the reconnect — Danika won't follow without it, so starting the mission over.")
    Return False
EndFunc

Func Msn_AbWalk(Const ByRef $a_a_Path, $a_i_From, $a_s_Name, $a_s_AtPoint = "Msn_AbAtPoint")
    $g_a_MsnAbPath = $a_a_Path
    Return Msn_MissionWalk($a_a_Path, $a_i_From, UBound($a_a_Path) - 1, $a_s_Name, $MSN_M_FIGHT_RANGE, $a_s_AtPoint)
EndFunc

; Waypoint hook: Urn back in hand (a death drops it too), Danika with us
Func Msn_AbAtPoint()
    If $g_b_MsnAbCarry And Not Msn_AbHolding() Then Msn_AbPickUpUrn()
    Return Msn_AbKeepDanika()
EndFunc

; Waypoint hook where she makes her own way: only the Urn
Func Msn_AbAtPointNoDanika()
    If $g_b_MsnAbCarry And Not Msn_AbHolding() Then Msn_AbPickUpUrn()
    Return True
EndFunc

; Fight hook: drop the Urn (Shield of Saint Viktor), fight till clear (the walk mustn't move on without it), pick it up.
Func Msn_AbFight($a_f_X, $a_f_Y, $a_i_Range)
    If Msn_MissionDown() Then Return
    Local $l_b_Had = Msn_AbHolding()
    If $l_b_Had Then
        Msn_Log("Dropping the Urn for its shield.")
        Msn_AbDropUrn()
    EndIf
    $g_s_MsnFightHook = ""
    Local $l_h_Fight = TimerInit()
    Do
        If Msn_ShouldStop() Or Msn_MissionDown() Then ExitLoop
        If Map_GetMapID() <> $MSN_AB_MAP Or Not Map_GetInstanceInfo("IsExplorable") Then ExitLoop
        Msn_MissionFight($a_f_X, $a_f_Y, $a_i_Range)
    Until Not ($l_b_Had Or $g_b_MsnAbCarry) Or GetNumberOfFoesInRangeOfAgent(-2, $a_i_Range) = 0 Or TimerDiff($l_h_Fight) > $MSN_AB_FIGHT_MS
    $g_s_MsnFightHook = "Msn_AbFight"
    If $g_b_MsnAbCarry And Not Msn_AbHolding() And Not Msn_MissionDown() And Not Msn_ShouldStop() Then Msn_AbPickUpUrn()
EndFunc

; Waits at the doors till Danika opens them.
Func Msn_AbGate()
    $g_s_MsnMAt = "the cathedral doors"
    Local $l_i_Last = UBound($g_a_MsnAbToGate) - 1
    Local $l_f_X = $g_a_MsnAbToGate[$l_i_Last][0], $l_f_Y = $g_a_MsnAbToGate[$l_i_Last][1]
    Msn_Log("At the cathedral doors, for Danika to open them.")
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < $MSN_AB_GATE_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_AbObjectiveDone($MSN_AB_GATE) Then
            Msn_Log("Danika's opened the doors.")
            Return True
        EndIf
        If Game_GetGameInfo("IsCinematic") Then
            Msn_MissionSkipCinematic()
        ElseIf GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        ElseIf Not Msn_AbDanikaNear($MSN_AB_DANIKA_LAG) Then
            If Not Msn_AbKeepDanika() Then Return False
        ElseIf Agent_GetDistanceToXY($l_f_X, $l_f_Y) > 150 Then
            Move($l_f_X, $l_f_Y, 0)
        EndIf
        Sleep(500)
    WEnd
    Msn_Log("The doors weren't open in " & Round($MSN_AB_GATE_MS / 60000) & " min.")
    Return False
EndFunc

; Kills the five guardian groups: goes for the nearest one in sight, else searches the hall and the loop round the
; stairs (the last group can stand on that loop, ~1900 past the hall's end, out of sight from the hall).
Global Const $MSN_AB_SEEK_RANGE = 4000
Global Const $MSN_AB_URN_FOOT = 7 ; last Urn-path point of the loop round the stairs (it climbs after)
Func Msn_AbHall()
    Local $l_h_Wait = TimerInit(), $l_b_Back = True, $l_i_Last = UBound($g_a_MsnAbToHall) - 1
    Local $l_s_Tried = "|" ; "id|" tried once, "!id|" twice
    While TimerDiff($l_h_Wait) < $MSN_AB_HALL_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_AbObjectiveDone($MSN_AB_GUARDIANS) Then
            Msn_Log("The guardians are all down.")
            Return True
        EndIf
        If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
            ContinueLoop
        EndIf
        Local $l_i_Foe = Msn_AbNearestFoe($MSN_AB_SEEK_RANGE, $l_s_Tried)
        If $l_i_Foe <> 0 Then
            ; Twice at most: one behind a wall is left for the search
            If StringInStr($l_s_Tried, "|" & $l_i_Foe & "|") Then $l_s_Tried &= "!" & $l_i_Foe & "|"
            $l_s_Tried &= $l_i_Foe & "|"
            Msn_AbGoFor($l_i_Foe, $l_i_Last)
            ContinueLoop
        EndIf
        Msn_Log("Guardians still left and none in sight — searching the hall and round the stairs.")
        If $l_b_Back Then
            Msn_AbHallTo(0, $l_i_Last)
        Else
            Msn_AbHallTo($l_i_Last, $l_i_Last)
            If Not Msn_AbObjectiveDone($MSN_AB_GUARDIANS) And Msn_FoesToFight($MSN_M_FIGHT_RANGE) = 0 Then _
                    Msn_MissionWalk($g_a_MsnAbToUrn, 0, $MSN_AB_URN_FOOT, "round the stairs", $MSN_M_FIGHT_RANGE)
        EndIf
        $l_b_Back = Not $l_b_Back
        Sleep(500)
    WEnd
    Msn_Log("The guardians weren't all down in " & Round($MSN_AB_HALL_MS / 60000) & " min.")
    Return False
EndFunc

; Walks the hall to point $a_i_To (back down the stairs loop first if we're on it)
Func Msn_AbHallTo($a_i_To, $a_i_Last)
    Local $l_i_Urn = Msn_AbNearestPoint($g_a_MsnAbToUrn, $MSN_AB_URN_FOOT), $l_i_Hall = Msn_AbNearestPoint($g_a_MsnAbToHall, $a_i_Last)
    If $l_i_Urn > 0 And Agent_GetDistanceToXY($g_a_MsnAbToUrn[$l_i_Urn][0], $g_a_MsnAbToUrn[$l_i_Urn][1]) < _
            Agent_GetDistanceToXY($g_a_MsnAbToHall[$l_i_Hall][0], $g_a_MsnAbToHall[$l_i_Hall][1]) Then
        If Not Msn_MissionWalk($g_a_MsnAbToUrn, $l_i_Urn, 0, "round the stairs", $MSN_M_FIGHT_RANGE) Then Return False
        $l_i_Hall = $a_i_Last
    EndIf
    Return Msn_MissionWalk($g_a_MsnAbToHall, $l_i_Hall, $a_i_To, "the cathedral hall", $MSN_M_FIGHT_RANGE)
EndFunc

; Goes for a guardian out of fighting range: along the hall or stairs loop to the nearest point, then a few steps at it
Func Msn_AbGoFor($a_i_Foe, $a_i_Last)
    Local $l_f_X = Agent_GetAgentInfo($a_i_Foe, "X"), $l_f_Y = Agent_GetAgentInfo($a_i_Foe, "Y")
    Msn_Log("A guardian's still up at (" & Round($l_f_X) & ", " & Round($l_f_Y) & "), " & Round(Agent_GetDistance($a_i_Foe)) & " away — going for it.")
    Local $l_i_Hall = Msn_AbPointNear($g_a_MsnAbToHall, $a_i_Last, $l_f_X, $l_f_Y)
    Local $l_i_Urn = Msn_AbPointNear($g_a_MsnAbToUrn, $MSN_AB_URN_FOOT, $l_f_X, $l_f_Y)
    If ComputeDistance($g_a_MsnAbToUrn[$l_i_Urn][0], $g_a_MsnAbToUrn[$l_i_Urn][1], $l_f_X, $l_f_Y) < _
            ComputeDistance($g_a_MsnAbToHall[$l_i_Hall][0], $g_a_MsnAbToHall[$l_i_Hall][1], $l_f_X, $l_f_Y) Then
        ; To the hall's end first, unless already on the loop
        Local $l_i_From = Msn_AbNearestPoint($g_a_MsnAbToUrn, $MSN_AB_URN_FOOT), $l_i_HallNow = Msn_AbNearestPoint($g_a_MsnAbToHall, $a_i_Last)
        If Agent_GetDistanceToXY($g_a_MsnAbToHall[$l_i_HallNow][0], $g_a_MsnAbToHall[$l_i_HallNow][1]) < _
                Agent_GetDistanceToXY($g_a_MsnAbToUrn[$l_i_From][0], $g_a_MsnAbToUrn[$l_i_From][1]) Then
            If Not Msn_MissionWalk($g_a_MsnAbToHall, $l_i_HallNow, $a_i_Last, "the cathedral hall", $MSN_M_FIGHT_RANGE) Then Return
            $l_i_From = 0
        EndIf
        If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then Return
        If Not Msn_MissionWalk($g_a_MsnAbToUrn, $l_i_From, $l_i_Urn, "round the stairs", $MSN_M_FIGHT_RANGE) Then Return
    Else
        If Not Msn_AbHallTo($l_i_Hall, $a_i_Last) Then Return
    EndIf
    For $l_i_Step = 1 To 5
        If Msn_ShouldStop() Or Msn_MissionDown() Or Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then Return
        If Agent_GetAgentInfo($a_i_Foe, "IsDead") Or Agent_GetAgentPtr($a_i_Foe) = 0 Then Return
        Msn_MissionStepTo(Agent_GetAgentInfo($a_i_Foe, "X"), Agent_GetAgentInfo($a_i_Foe, "Y"))
    Next
EndFunc

; Nearest living foe in range, not given up on and not tried twice ($a_s_Tried "!id|"), or 0
Func Msn_AbNearestFoe($a_i_Range, $a_s_Tried)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return 0
    Local $l_i_Best = 0, $l_f_Best = $a_i_Range
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Not EnemyFilter($l_a_Agents[$l_i_Idx]) Then ContinueLoop
        Local $l_i_ID = Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "ID")
        If $g_s_MsnGaveUpFoes <> "|" And StringInStr($g_s_MsnGaveUpFoes, "|" & $l_i_ID & "|") Then ContinueLoop
        If StringInStr($a_s_Tried, "!" & $l_i_ID & "|") Then ContinueLoop
        Local $l_f_Dist = Agent_GetDistance($l_a_Agents[$l_i_Idx])
        If $l_f_Dist > $l_f_Best Then ContinueLoop
        $l_f_Best = $l_f_Dist
        $l_i_Best = $l_i_ID
    Next
    Return $l_i_Best
EndFunc

; Path point (up to $a_i_To) nearest the spot
Func Msn_AbPointNear(Const ByRef $a_a_Path, $a_i_To, $a_f_X, $a_f_Y)
    Local $l_i_Best = 0, $l_f_Best = 1e12
    For $l_i_Idx = 0 To $a_i_To
        Local $l_f_Dist = ComputeDistance($a_a_Path[$l_i_Idx][0], $a_a_Path[$l_i_Idx][1], $a_f_X, $a_f_Y)
        If $l_f_Dist >= $l_f_Best Then ContinueLoop
        $l_f_Best = $l_f_Dist
        $l_i_Best = $l_i_Idx
    Next
    Return $l_i_Best
EndFunc

; Takes the Urn and skips its cinematic. True once held.
Func Msn_AbTakeUrn()
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < 60000
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_AbHolding() Then
            Msn_Log("Got the Urn of Saint Viktor.")
            $g_b_MsnAbCarry = True
            Sleep(1000)
            If Game_GetGameInfo("IsCinematic") Then Msn_MissionSkipCinematic()
            Return True
        EndIf
        If Game_GetGameInfo("IsCinematic") Then
            Msn_MissionSkipCinematic()
        ElseIf GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        ElseIf Msn_AbUrnOnGround() <> 0 Then
            Msn_AbPickUpUrn()
        ElseIf Agent_GetDistanceToXY($MSN_AB_URN_X, $MSN_AB_URN_Y) > 300 Then
            Move($MSN_AB_URN_X, $MSN_AB_URN_Y, 0)
        EndIf
        Sleep(500)
    WEnd
    Msn_Log("Couldn't get the Urn of Saint Viktor.")
    Return False
EndFunc

; Kills the Stone Judge and Stone Souls, heroes spread. True once the Souls objective is done.
Func Msn_AbJudge()
    $g_s_MsnMAt = "the Stone Judge"
    Msn_Log("At the Stone Judge: fighting till the Stone Souls are down.")
    $g_f_MsnLeashX = $MSN_AB_JUDGE_X
    $g_f_MsnLeashY = $MSN_AB_JUDGE_Y
    $g_i_MsnLeashR = $MSN_AB_JUDGE_LEASH
    $g_b_MsnFormations = True
    Local $l_h_Wait = TimerInit(), $l_b_Won = False
    While TimerDiff($l_h_Wait) < $MSN_AB_JUDGE_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then ExitLoop
        If Map_GetMapID() <> $MSN_AB_MAP Or Not Map_GetInstanceInfo("IsExplorable") Then ExitLoop
        If Msn_AbObjectiveDone($MSN_AB_SOULS) Then
            $l_b_Won = True
            ExitLoop
        EndIf
        If Game_GetGameInfo("IsCinematic") Then
            Msn_MissionSkipCinematic()
        ElseIf GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        ElseIf $g_b_MsnAbCarry And Not Msn_AbHolding() Then
            Msn_AbPickUpUrn()
        ElseIf Not Msn_AbDanikaNear($MSN_AB_DANIKA_LAG) Then
            ; The Judge's group doesn't wake till she's here
            $g_i_MsnLeashR = 0
            If Not Msn_AbKeepDanika() Then ExitLoop
            $g_i_MsnLeashR = $MSN_AB_JUDGE_LEASH
        ElseIf Agent_GetDistanceToXY($MSN_AB_STONE_JUDGE_X, $MSN_AB_STONE_JUDGE_Y) > 600 Then
            ; Nothing awake: approach the Judge to wake his group
            Move($MSN_AB_STONE_JUDGE_X, $MSN_AB_STONE_JUDGE_Y, 0)
        EndIf
        Sleep(500)
    WEnd
    $g_i_MsnLeashR = 0
    $g_b_MsnFormations = False
    If Not $l_b_Won Then
        If Not (Msn_ShouldStop() Or Msn_MissionDown()) Then Msn_Log("The Stone Souls weren't down in " & Round($MSN_AB_JUDGE_MS / 60000) & " min.")
        Return False
    EndIf
    Msn_Log("The Stone Souls are down — Danika's off to the door.")
    Return True
EndFunc

; Guards Danika at the door (Urn dropped for its shield) till she opens it. True once the mission ends.
Func Msn_AbDoor()
    $g_s_MsnMAt = "the door"
    Local $l_i_Last = UBound($g_a_MsnAbToExit) - 1
    Local $l_f_X = $g_a_MsnAbToExit[$l_i_Last][0], $l_f_Y = $g_a_MsnAbToExit[$l_i_Last][1]
    Msn_Log("At the door, guarding Danika while she opens it.")
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < $MSN_AB_DOOR_MS
        If Msn_AbEnded() Then Return True
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Not Map_GetInstanceInfo("IsExplorable") Then
            Sleep(1000)
            ContinueLoop
        EndIf
        If Game_GetGameInfo("IsCinematic") Then
            Msn_MissionSkipCinematic()
        ElseIf GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        ElseIf Agent_GetDistanceToXY($l_f_X, $l_f_Y) > 150 Then
            Move($l_f_X, $l_f_Y, 0)
        ElseIf Msn_AbHolding() Then
            Item_DropBundle() ; its shield
        EndIf
        Sleep(500)
    WEnd
    Msn_Log("The door wasn't open in " & Round($MSN_AB_DOOR_MS / 60000) & " min.")
    Return Msn_AbEnded()
EndFunc

Func Msn_AbDanikaNear($a_f_Range = $MSN_AB_DANIKA_NEAR)
    Local $l_i_Danika = Msn_FindNpc($MSN_AB_DANIKA, Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
    If $l_i_Danika = 0 Then Return False
    Return Agent_GetDistance($l_i_Danika) <= $a_f_Range
EndFunc

; Waits for Danika if she lags, else goes back for her. False after $MSN_AB_FETCHES fetches or if we died/stopped.
Func Msn_AbKeepDanika()
    If Msn_AbDanikaNear($MSN_AB_DANIKA_LAG) Then Return True
    Msn_Log("Waiting for Danika to catch up.")
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < $MSN_AB_DANIKA_WAIT_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_AbDanikaNear() Then Return True
        If GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        ElseIf $g_b_MsnAbCarry And Not Msn_AbHolding() Then
            Msn_AbPickUpUrn()
        EndIf
        Sleep(500)
    WEnd
    $g_i_MsnAbFetches += 1
    If $g_i_MsnAbFetches > $MSN_AB_FETCHES Then
        Msn_Log("Danika's been left behind " & $MSN_AB_FETCHES & " times — out to try the mission again.")
        Return False
    EndIf
    Msn_Log("Danika hasn't caught up — going back for her.")
    Local $l_a_Path = $g_a_MsnAbPath
    $g_f_MsnAbBackDist = 1e12
    Msn_MissionWalk($l_a_Path, Msn_AbNearestPoint($l_a_Path, UBound($l_a_Path) - 1), 0, "back for Danika", $MSN_M_FIGHT_RANGE, "Msn_AbBackForDanika")
    If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
    If Not Msn_AbGoToDanika() Then
        Msn_Log("Couldn't get to Danika on the way back.")
        Return False
    EndIf
    Msn_Log("Back with Danika.")
    Return True
EndFunc

; Walk-back hook: stops once she's within reach, or once we're getting further from her (she's off the path)
Func Msn_AbBackForDanika()
    If $g_b_MsnAbCarry And Not Msn_AbHolding() Then Msn_AbPickUpUrn()
    Local $l_i_Danika = Msn_FindNpc($MSN_AB_DANIKA, Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
    If $l_i_Danika = 0 Then Return True ; not in sight yet
    Local $l_f_Dist = Agent_GetDistance($l_i_Danika)
    If $l_f_Dist <= $MSN_AB_DANIKA_REACH Then Return False
    If $l_f_Dist > $g_f_MsnAbBackDist + 100 Then Return False
    $g_f_MsnAbBackDist = $l_f_Dist
    Return True
EndFunc

; Straight to Danika, fighting on the way. True once within $MSN_AB_DANIKA_REACH.
Func Msn_AbGoToDanika()
    Local $l_h_Go = TimerInit()
    While TimerDiff($l_h_Go) < 60000
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        Local $l_i_Danika = Msn_FindNpc($MSN_AB_DANIKA, Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        If $l_i_Danika = 0 Then Return False
        If Agent_GetDistance($l_i_Danika) <= $MSN_AB_DANIKA_REACH Then Return True
        If GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        ElseIf $g_b_MsnAbCarry And Not Msn_AbHolding() Then
            Msn_AbPickUpUrn()
        Else
            Move(Agent_GetAgentInfo($l_i_Danika, "X"), Agent_GetAgentInfo($l_i_Danika, "Y"), 0)
        EndIf
        Sleep(300)
    WEnd
    Return False
EndFunc

Func Msn_AbNearestPoint(Const ByRef $a_a_Path, $a_i_To)
    Local $l_i_Best = 0, $l_f_Best = 1e12
    For $l_i_Idx = 0 To $a_i_To
        Local $l_f_Dist = Agent_GetDistanceToXY($a_a_Path[$l_i_Idx][0], $a_a_Path[$l_i_Idx][1])
        If $l_f_Dist >= $l_f_Best Then ContinueLoop
        $l_f_Best = $l_f_Dist
        $l_i_Best = $l_i_Idx
    Next
    Return $l_i_Best
EndFunc

; Drops the Urn, verified (3 tries): a drop that doesn't take leaves no shield and no skills for the fight
Func Msn_AbDropUrn()
    For $l_i_Try = 1 To 3
        If Not Msn_AbHolding() Then Return True
        If $l_i_Try > 1 Then Msn_Log("Still holding the Urn — dropping it again (try " & $l_i_Try & " of 3).")
        Item_DropBundle()
        Local $l_h_Drop = TimerInit()
        While Msn_AbHolding() And TimerDiff($l_h_Drop) < 2000
            Sleep(100)
        WEnd
    Next
    Return Not Msn_AbHolding()
EndFunc

Func Msn_AbHolding()
    Return Item_GetInventoryInfo("BundlePtr") <> 0 And Item_GetInventoryInfo("BundleModelID") = $MSN_AB_URN
EndFunc

; Urn's agent id on the ground within 3000, or 0
Func Msn_AbUrnOnGround()
    Local $l_a_Items = Item_GetItemArray()
    If Not IsArray($l_a_Items) Then Return 0
    Local $l_i_Best = 0, $l_f_Best = 3000
    For $l_i_Idx = 1 To $l_a_Items[0]
        If Item_GetItemInfoByPtr($l_a_Items[$l_i_Idx], "ModelID") <> $MSN_AB_URN Then ContinueLoop
        Local $l_i_Agent = Item_GetItemInfoByPtr($l_a_Items[$l_i_Idx], "AgentID")
        If $l_i_Agent = 0 Then ContinueLoop ; not on the ground
        If Agent_GetDistance($l_i_Agent) >= $l_f_Best Then ContinueLoop
        $l_f_Best = Agent_GetDistance($l_i_Agent)
        $l_i_Best = $l_i_Agent
    Next
    Return $l_i_Best
EndFunc

; Picks the Urn back up. True once held.
Func Msn_AbPickUpUrn()
    If Msn_AbHolding() Then Return True
    For $l_i_Try = 1 To 3
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        Local $l_i_Urn = Msn_AbUrnOnGround()
        If $l_i_Urn = 0 Then
            Msn_Log("Can't see the Urn on the ground.")
            Return False
        EndIf
        If $l_i_Try > 1 Then Msn_Log("The Urn isn't in hand yet — picking it up again (try " & $l_i_Try & " of 3).")
        Item_PickUpItem($l_i_Urn)
        Local $l_h_Wait = TimerInit(), $l_i_Limit = 10000 + Agent_GetDistance($l_i_Urn) * 7
        While TimerDiff($l_h_Wait) < $l_i_Limit
            If Msn_AbHolding() Then Return True
            If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
            If Game_GetGameInfo("IsCinematic") Then Msn_MissionSkipCinematic()
            Sleep(250)
        WEnd
    Next
    Msn_Log("Couldn't pick the Urn back up.")
    Return False
EndFunc

Func Msn_AbObjectiveDone($a_i_ID)
    For $l_i_Idx = 0 To Mission_GetObjectiveCount() - 1
        If Mission_GetObjectiveInfo($l_i_Idx, "ObjectiveID") = $a_i_ID Then Return BitAnd(Mission_GetObjectiveInfo($l_i_Idx, "State"), $MSN_AB_DONE) <> 0
    Next
    Return False
EndFunc

; Mission over: off map 218 (a defeat returns to the outpost, same map)
Func Msn_AbEnded()
    Return Map_GetMapID() <> $MSN_AB_MAP And Map_GetMapID() <> 0
EndFunc
