#include-once

; Vizunah Square (Zaishen Mission 962), map 215. Mhenlo and Togo must both survive; no bonus, rewards by time.
; From the Foreign Quarter (292):
; - At the gate Mhenlo has the guard open it ("Find Togo" comes up); he leads round the west to the square.
; - Square: cinematic with Togo, Afflicted waves; "Travel with Mhenlo and Togo" ~3 min in, then Togo leads on.
; - A stopped Togo is waited for, foes round him killed, and he's talked to.
; - West end: "Defeat Shiro's Construct" (Shiro'ken Assassin and Afflicted); the last one dead ends the mission.
; From the Local Quarter (291), when the Foreign Quarter isn't unlocked:
; - Start by Togo in the south behind a gate (~85 s shut, can't be pushed); Togo sets off north, we go to the square,
;   hold till Mhenlo's party arrives, then as above.

Global Const $MSN_VS_OUTPOST = 292 ; the Foreign Quarter
Global Const $MSN_VS_LOCAL = 291 ; the Local Quarter
Global $g_i_MsnVsOutpost = $MSN_VS_OUTPOST ; the one this run went in from
Global Const $MSN_VS_LOCAL_GATE_X = -3507, $MSN_VS_LOCAL_GATE_Y = -11272 ; the Local party's gate, by the Canthan Guards
Global Const $MSN_VS_TOGO_START_X = -3469, $MSN_VS_TOGO_START_Y = -11675 ; where Togo stands till it opens
Global Const $MSN_VS_LOCAL_GATE_MS = 180000 ; at the Local gate for Togo to set off, at most (recorded: ~85 s)
Global Const $MSN_VS_MAP = 215 ; the mission
Global Const $MSN_VS_ATTEMPTS = 2
Global Const $MSN_VS_ENTER_MS = 90000 ; two-party countdown (up to 60 s) plus the load
Global Const $MSN_VS_MHENLO = 3172, $MSN_VS_TOGO = 3171 ; their npc ids
Global Const $MSN_VS_FIND_TOGO = 483 ; "Find Togo in Vizunah Square": up once the gate's open
Global Const $MSN_VS_TRAVEL = 484 ; "Travel with Mhenlo and Togo": up once the square's held
Global Const $MSN_VS_GATE_X = -4434, $MSN_VS_GATE_Y = 3195
Global Const $MSN_VS_GATE_MS = 180000 ; at the gate till it's open, at most
Global Const $MSN_VS_SQUARE_X = -4203, $MSN_VS_SQUARE_Y = -6677 ; where the square was held
; Where the heroes' arch faces at the square: the waves' average origin (~1000 SSW of the hold)
Global Const $MSN_VS_FACE_X = -4607, $MSN_VS_FACE_Y = -7639
Global Const $MSN_VS_SQUARE_MS = 6 * 60000 ; held this long without the next goal: on anyway
Global Const $MSN_VS_END_X = 162, $MSN_VS_END_Y = -17307 ; Shiro's Construct and the Afflicted with it
Global Const $MSN_VS_END_MS = 5 * 60000
; Escorts kept close: at 1200/600 Mhenlo fell 1300-1700 behind and died alone (HM)
Global Const $MSN_VS_LEAD = 700 ; an escort this far behind (and behind on the way): waited for
Global Const $MSN_VS_CLOSE = 350 ; till this near
Global Const $MSN_VS_GUARD_RANGE = 1200 ; foes this near an escort: gone back to and fought by them
Global Const $MSN_VS_GUARD_MS = 180000 ; by an escort under attack this long at most
Global Const $MSN_VS_WAIT_MS = 120000 ; waited for this long at most, then on
Global Const $MSN_VS_STILL_MS = 8000 ; Togo stood this long: the foes round him killed, then talked to
Global Const $MSN_VS_TOGO_TALKS = 4 ; talks to a stopped Togo, at most, while waiting for him

; The way to the gate, then Mhenlo's to the square
Global Const $g_a_MsnVsToGate[3][2] = [[-4737, 3903], [-4598, 3281], [-4434, 3195]]
Global Const $g_a_MsnVsToSquare[39][2] = [ _
    [-4262, 2846], [-3912, 2330], [-3631, 1916], [-3280, 1399], [-2930, 883], [-2530, 465], [-2291, -131], _
    [-2509, -767], [-2782, -1375], [-3027, -1919], [-3232, -2376], [-3472, -2909], [-4005, -2908], [-4651, -2906], _
    [-5151, -2905], [-5771, -2904], [-6339, -3224], [-6882, -3608], [-7269, -3980], [-7681, -4501], [-8095, -5023], _
    [-8508, -5545], [-8919, -6065], [-9300, -6559], [-9636, -7118], [-9824, -7729], [-9675, -8309], [-9512, -8947], _
    [-9346, -9592], [-8973, -10116], [-8437, -10298], [-7825, -10209], [-7225, -10046], [-6742, -9915], [-6192, -9767], _
    [-5693, -9452], [-5393, -8910], [-5132, -8343], [-4583, -7322]]
; From the Local Quarter: the recorded path from the gate to the square, its last bit (past the hold and back) cut to the hold
Global Const $g_a_MsnVsLocalToSquare[11][2] = [ _
    [-3504, -11165], [-3451, -10647], [-3400, -10149], [-3412, -9646], [-3432, -9142], [-3458, -8642], [-3537, -8144], _
    [-3619, -7644], [-3731, -7156], [-3860, -6669], [-4203, -6677]]
; Togo's from the square to the west end
Global Const $g_a_MsnVsWithTogo[95][2] = [ _
    [-3894, -6476], [-3493, -6049], [-3068, -5523], [-2620, -5234], [-2047, -5109], [-1460, -4815], [-937, -4500], _
    [-376, -4329], [277, -4265], [934, -4198], [1596, -4140], [2227, -3940], [2710, -3798], [3199, -3693], [3688, -3587], _
    [4108, -3648], [4681, -3945], [5205, -4236], [5714, -4659], [6210, -5100], [6588, -5644], [6929, -6182], [7499, -6018], _
    [7575, -5523], [7652, -5028], [7733, -4414], [7635, -3805], [7598, -3305], [7561, -2806], [7481, -2196], [7299, -1599], _
    [7152, -1121], [7004, -643], [6914, -102], [7008, 391], [7351, 881], [7396, 1551], [7442, 2209], [7892, 2502], _
    [8393, 2846], [9017, 2855], [9591, 2863], [10112, 2634], [10424, 2197], [10618, 1622], [10651, 998], [10684, 377], _
    [10717, -247], [10744, -747], [10777, -1368], [10810, -1992], [10843, -2616], [10878, -3284], [11066, -3877], _
    [11245, -4444], [11334, -5053], [11332, -5554], [11329, -6178], [11327, -6802], [11325, -7303], [11323, -7924], _
    [11321, -8424], [11319, -8924], [11183, -9429], [10579, -9485], [9982, -9665], [9713, -10093], [9843, -10684], _
    [10248, -11061], [10661, -11504], [10681, -12128], [10552, -12702], [10155, -13180], [9764, -13630], [9318, -14059], _
    [9088, -14604], [9006, -15222], [8925, -15841], [8859, -16337], [8774, -16838], [8475, -17386], [8076, -17847], _
    [7508, -18104], [6913, -18238], [6348, -18023], [5808, -17710], [5375, -17459], [4830, -17160], [4240, -16969], _
    [3754, -16850], [3194, -16705], [2605, -16527], [2089, -16179], [1526, -15920], [999, -15879]]

Global $g_i_MsnVsLeg = 0 ; 1 to the square (Mhenlo), 2 with Togo (both), 3 holding the square, 0 none
; Fights kept by the escorts and the heroes, foes let come (not chased)
Global Const $MSN_VS_ESCORT_LEASH = 900 ; on the walks: a fight no further than this from Mhenlo (then Togo)
Global Const $MSN_VS_HOLD_LEASH = 700 ; at the square: no further than this from the hold, where the heroes are pinned
Global Const $MSN_VS_GATE_FOES = 2500 ; at the gate: foes this near gone after (else left behind the party)
Global Const $MSN_VS_REPIN_MS = 20000 ; at the square: heroes reflagged this often (and after a cinematic)
Global Const $MSN_VS_STRAGGLER_MS = 20000 ; at the square: foes about it this long without coming: gone after
; Stragglers gone after only once at most this many foes are about the square and none came in this long
Global Const $MSN_VS_STRAGGLERS = 3, $MSN_VS_WAVES_OVER_MS = 30000
Global Const $MSN_VS_PIN_MOVED = 300 ; Togo and Mhenlo this far from the pin spot: pinned again
Global $g_f_MsnVsPinX = $MSN_VS_SQUARE_X, $g_f_MsnVsPinY = $MSN_VS_SQUARE_Y ; where the heroes are pinned, and we hold
Global Const $MSN_VS_STRAGGLER_FIGHT_MS = 90000 ; out after them this long at most, then back
Global $g_h_MsnVsTick = 0

; True once the mission is completed (out of attempts or stopped: False)
Func Msn_RunVizunahSquare()
    ; The Foreign Quarter's way is the tested one; the Local Quarter's for characters without it
    $g_i_MsnVsOutpost = $MSN_VS_OUTPOST
    If Not Map_IsMapUnlocked($MSN_VS_OUTPOST) And Map_IsMapUnlocked($MSN_VS_LOCAL) Then $g_i_MsnVsOutpost = $MSN_VS_LOCAL
    ; Back in the mission after a reconnect: on from its step (Msn_CarryOn); failed, a go from the outpost.
    If Msn_CarryingOn($MSN_VS_MAP) Then
        If Msn_VsMission() Then Return True
        If Msn_ShouldStop() Then Return False
        Msn_LeaveMission($g_i_MsnVsOutpost)
    EndIf
    If Not Msn_TravelInto($g_i_MsnVsOutpost, "Vizunah Square (" & Msn_VsQuarter() & " Quarter)") Then Return False
    If Not Msn_SetMissionMode() Then Return False

    For $l_i_Attempt = 1 To Msn_Attempts($MSN_VS_ATTEMPTS)
        Msn_NowAttempt($l_i_Attempt, Msn_Attempts($MSN_VS_ATTEMPTS))
        If Msn_ShouldStop() Then Return False
        Msn_Log("Entering Vizunah Square (go " & $l_i_Attempt & " of " & Msn_Attempts($MSN_VS_ATTEMPTS) & ").")
        Msn_Log("Waiting 3 s for the outpost to settle.")
        Sleep(3000)
        ; Two-party mission: the Local Quarter countdown can run past Msn_EnterMission's 30 s; giving up early
        ; travelled off mid-start and crashed the client
        Msn_Log("Waiting up to " & Round($MSN_VS_ENTER_MS / 1000) & " s for the countdown (a party from the other quarter may join).")
        If Not Msn_EnterMission($MSN_VS_ENTER_MS) Then
            Msn_Log("Didn't get into the mission.")
            Return False
        EndIf
        Sleep(2000)
        If Msn_VsMission() Then Return True
        If Msn_ShouldStop() Then Return False
        ; Failed: back to the outpost for another go
        Msn_LeaveMission($g_i_MsnVsOutpost)
    Next
    Return False
EndFunc

Func Msn_VsQuarter()
    Return $g_i_MsnVsOutpost = $MSN_VS_LOCAL ? "Local" : "Foreign"
EndFunc

; The mission. True once it's ended (out of the map).
Func Msn_VsMission()
    Msn_MissionStart()
    $g_i_MsnVsLeg = 0
    $g_b_MsnFormations = True ; the Afflicted burst on death: heroes spread
    $g_s_MsnFightTick = "Msn_VsFightTick"
    Local $l_b_Done = Msn_VsSteps()
    $g_s_MsnFightTick = ""
    $g_i_MsnLeashR = 0
    $g_i_MsnVsLeg = 0
    $g_b_Vanquisher_TransitOnly = False
    If Not $l_b_Done Then
        If Msn_PartyWiped() Then
            Msn_Log("The party died — the mission failed.")
        ElseIf Msn_VsEnded() And Map_GetMapID() = $g_i_MsnVsOutpost Then
            Msn_Log("Back in the outpost — Mhenlo or Togo died, or the mission failed.")
        EndIf
    EndIf
    Return $l_b_Done
EndFunc

; Steps numbered for carrying on after a reconnect (Msn_Step). Steps 1-2 are each quarter's way to the square, 3 on shared.
Func Msn_VsSteps()
    If $g_i_MsnVsOutpost = $MSN_VS_LOCAL Then
        ; Togo set off already: over at once
        If Msn_Step(1, "the Local Quarter's gate") Then
            If Not Msn_VsLocalGate() Then Return Msn_VsDone()
        EndIf
        If Msn_Step(2, "ahead of Togo to the square") Then
            Msn_Log("Ahead of Togo to the square.")
            If Not Msn_MissionWalk($g_a_MsnVsLocalToSquare, 0, UBound($g_a_MsnVsLocalToSquare) - 1, "Square route") Then Return Msn_VsDone()
        EndIf
    Else
        ; Open already ("Find Togo" up): over as soon as we're there
        If Msn_Step(1, "the gate, for Mhenlo to have it opened") Then
            Msn_Log("To the gate, for Brother Mhenlo to have it opened.")
            If Not Msn_MissionWalk($g_a_MsnVsToGate, 0, UBound($g_a_MsnVsToGate) - 1, "Gate route") Then Return Msn_VsDone()
            If Not Msn_VsGate() Then Return Msn_VsDone()
        EndIf
        If Msn_Step(2, "through the Am Fah streets to the square") Then
            Msn_Log("Through the Am Fah streets to the square, Mhenlo along.")
            $g_i_MsnVsLeg = 1
            If Not Msn_MissionWalk($g_a_MsnVsToSquare, 0, UBound($g_a_MsnVsToSquare) - 1, "Square route", $MSN_M_FIGHT_RANGE, "Msn_VsEscorts") Then Return Msn_VsDone()
        EndIf
    EndIf
    ; Held already ("Travel with Mhenlo and Togo" up): over at once
    If Msn_Step(3, "holding the square") Then
        $g_i_MsnVsLeg = 3
        Msn_FormHold(True)
        Local $l_b_Held = Msn_VsSquare()
        Msn_FormHold(False)
        If Not $l_b_Held Then Return Msn_VsDone()
    EndIf
    If Msn_Step(4, "with Togo and Mhenlo to the west end") Then
        Msn_Log("With Master Togo and Mhenlo to the west end.")
        $g_i_MsnVsLeg = 2
        If Not Msn_MissionWalk($g_a_MsnVsWithTogo, 0, UBound($g_a_MsnVsWithTogo) - 1, "Togo route", $MSN_M_FIGHT_RANGE, "Msn_VsEscorts") Then Return Msn_VsDone()
    EndIf
    Msn_Step(5, "Shiro's Construct")
    $g_i_MsnVsLeg = 0
    Msn_FormHold(True)
    Return Msn_VsEnd()
EndFunc

; Out of the mission's map
Func Msn_VsEnded()
    Return Map_GetMapID() <> $MSN_VS_MAP Or Not Map_GetInstanceInfo("IsExplorable")
EndFunc

; A walk or fight that stopped: done if the mission ended with us alive and not back in the outpost
Func Msn_VsDone()
    If Not Msn_VsEnded() Or Msn_PartyWiped() Then Return False
    ; The destination map isn't known till loaded (up to 30 s)
    Local $l_h_Wait = TimerInit()
    While (Map_GetInstanceInfo("IsLoading") Or Map_GetMapID() = $MSN_VS_MAP) And TimerDiff($l_h_Wait) < 30000
        If Game_GetGameInfo("IsCinematic") Then Cinematic_SkipCinematic()
        Sleep(500)
    WEnd
    Return Map_GetMapID() <> $g_i_MsnVsOutpost And Map_GetMapID() <> $MSN_VS_MAP
EndFunc

; Local Quarter: at the gate till it opens (seen as Togo setting off; the gate can't be read), fighting, up to
; $MSN_VS_LOCAL_GATE_MS, then on (the walk keeps at it)
Func Msn_VsLocalGate()
    $g_s_MsnMAt = "the gate"
    Msn_Log("At the Local Quarter's gate till it opens and Togo sets off.")
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < $MSN_VS_LOCAL_GATE_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Or Msn_VsEnded() Then Return False
        Local $l_i_Togo = Msn_FindNpc($MSN_VS_TOGO, $MSN_VS_TOGO_START_X, $MSN_VS_TOGO_START_Y)
        If $l_i_Togo <> 0 And ComputeDistance(Agent_GetAgentInfo($l_i_Togo, "X"), Agent_GetAgentInfo($l_i_Togo, "Y"), $MSN_VS_TOGO_START_X, $MSN_VS_TOGO_START_Y) > 200 Then
            Msn_Log("Togo's set off — the gate's open (" & Round(TimerDiff($l_h_Wait) / 1000) & " s).")
            Return True
        EndIf
        If Game_GetGameInfo("IsCinematic") Then
            Msn_MissionSkipCinematic()
        ElseIf GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        ElseIf Agent_GetDistanceToXY($MSN_VS_LOCAL_GATE_X, $MSN_VS_LOCAL_GATE_Y) > 200 Then
            Move($MSN_VS_LOCAL_GATE_X, $MSN_VS_LOCAL_GATE_Y, 0)
        EndIf
        Sleep(500)
    WEnd
    Msn_Log("Togo hadn't set off in " & Round($MSN_VS_LOCAL_GATE_MS / 60000) & " min — going on.")
    Return True
EndFunc

; At the gate till "Find Togo" is up, fighting, up to $MSN_VS_GATE_MS, then on. It opens only after Mhenlo walks
; up (~90 s in); a 1 min wait was too short.
Func Msn_VsGate()
    $g_s_MsnMAt = "the gate"
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < $MSN_VS_GATE_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Or Msn_VsEnded() Then Return False
        If Msn_AmHasObjective($MSN_VS_FIND_TOGO) Then
            Msn_Log("The gate's open (" & Round(TimerDiff($l_h_Wait) / 1000) & " s).")
            Return True
        EndIf
        If GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        Else
            ; Foes standing off round the gate (behind the party) gone after while we wait
            Local $l_i_Foe = Msn_VsNearestFoe($MSN_VS_GATE_X, $MSN_VS_GATE_Y, $MSN_VS_GATE_FOES)
            If $l_i_Foe <> 0 Then
                Move(Agent_GetAgentInfo($l_i_Foe, "X"), Agent_GetAgentInfo($l_i_Foe, "Y"), 0)
            ElseIf Agent_GetDistanceToXY($MSN_VS_GATE_X, $MSN_VS_GATE_Y) > 400 Then
                Move($MSN_VS_GATE_X, $MSN_VS_GATE_Y, 0)
            EndIf
        EndIf
        Sleep(500)
    WEnd
    Msn_Log("No word of the gate in " & Round($MSN_VS_GATE_MS / 60000) & " min — going on.")
    Return True
EndFunc

; Square: cinematic skipped, then held against the Afflicted till "Travel with Mhenlo and Togo" is up, up to
; $MSN_VS_SQUARE_MS. False if we died or were stopped.
Func Msn_VsSquare()
    Msn_Log("Holding the square against the Afflicted till Togo's ready to go on.")
    $g_s_MsnMAt = "the square"
    ; Heroes pinned round the hold facing the waves before any come; set during the first fight, they stood in the
    ; 12-foe wave and the party died (HM)
    Msn_VsPin()
    Local $l_h_Wait = TimerInit(), $l_h_Pinned = TimerInit(), $l_h_Off = 0 ; $l_h_Off: since foes have stood off, not coming
    Local $l_i_Foes = 0, $l_h_Calm = TimerInit() ; foes about the square last time, and since none came in
    While TimerDiff($l_h_Wait) < $MSN_VS_SQUARE_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Or Msn_VsEnded() Then Return False
        If Game_GetGameInfo("IsCinematic") Then
            Msn_MissionSkipCinematic()
            ; The cinematic drops the flags; bunched heroes died to the Afflicted Monks' Ray of Judgment
            Sleep(1000)
            Msn_VsPin()
            $l_h_Pinned = TimerInit()
            ContinueLoop
        EndIf
        If TimerDiff($l_h_Pinned) > $MSN_VS_REPIN_MS Or Msn_VsEscortsMoved() Then
            Msn_VsPin()
            $l_h_Pinned = TimerInit()
        EndIf
        ; The waves: over once only a few are about and none have come in a while
        Local $l_i_Now = Msn_FoesNear($MSN_VS_SQUARE_X, $MSN_VS_SQUARE_Y, $MSN_VS_GATE_FOES)
        If $l_i_Now > $l_i_Foes Or $l_i_Now > $MSN_VS_STRAGGLERS Then $l_h_Calm = TimerInit()
        $l_i_Foes = $l_i_Now
        If Msn_AmHasObjective($MSN_VS_TRAVEL) Then
            Msn_Log("Togo's ready to go on (" & Round(TimerDiff($l_h_Wait) / 1000) & " s at the square).")
            Return True
        EndIf
        Msn_DodgeStorm()
        If GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
            $l_h_Off = 0
            ContinueLoop
        EndIf
        ; Foes about the square that won't come, once the waves are over: heroes let go to kill them, then reflagged
        If Msn_VsNearestFoe($MSN_VS_SQUARE_X, $MSN_VS_SQUARE_Y, $MSN_VS_GATE_FOES) = 0 Or TimerDiff($l_h_Calm) < $MSN_VS_WAVES_OVER_MS Then
            $l_h_Off = 0
        ElseIf $l_h_Off = 0 Then
            $l_h_Off = TimerInit()
        ElseIf TimerDiff($l_h_Off) > $MSN_VS_STRAGGLER_MS Then
            If Not Msn_VsClearStragglers() Then Return False
            $l_h_Off = 0
            $l_h_Pinned = TimerInit()
            ContinueLoop
        EndIf
        If Agent_GetDistanceToXY($g_f_MsnVsPinX, $g_f_MsnVsPinY) > 300 Then Move($g_f_MsnVsPinX, $g_f_MsnVsPinY, 0)
        Sleep(500)
    WEnd
    Msn_Log("No word from Togo after " & Round($MSN_VS_SQUARE_MS / 60000) & " min at the square — going on.")
    Return True
EndFunc

; Foes standing off: heroes unflagged and leash off, foes killed, then back to the hold and reflagged.
; False if we died or were stopped.
Func Msn_VsClearStragglers()
    Msn_Log("The waves are over; the last foes are standing off — letting the heroes go to kill them.")
    Msn_FormHold(False)
    $g_i_MsnVsLeg = 0 ; leash off
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < $MSN_VS_STRAGGLER_FIGHT_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Or Msn_VsEnded() Then Return False
        If Game_GetGameInfo("IsCinematic") Then
            Msn_MissionSkipCinematic()
            ContinueLoop
        EndIf
        If GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
            ContinueLoop
        EndIf
        Local $l_i_Foe = Msn_VsNearestFoe($MSN_VS_SQUARE_X, $MSN_VS_SQUARE_Y, $MSN_VS_GATE_FOES)
        If $l_i_Foe = 0 Then ExitLoop
        Move(Agent_GetAgentInfo($l_i_Foe, "X"), Agent_GetAgentInfo($l_i_Foe, "Y"), 0)
        Sleep(400)
    WEnd
    Msn_Log("Back to the square — the heroes flagged into their spots again.")
    $g_i_MsnVsLeg = 3
    Local $l_h_Back = TimerInit()
    Msn_VsPinSpot()
    While Agent_GetDistanceToXY($g_f_MsnVsPinX, $g_f_MsnVsPinY) > 300 And TimerDiff($l_h_Back) < 20000
        If Msn_ShouldStop() Or Msn_MissionDown() Or Msn_VsEnded() Then Return False
        Move($g_f_MsnVsPinX, $g_f_MsnVsPinY, 0)
        Sleep(500)
    WEnd
    Msn_FormHold(True)
    Msn_VsPin()
    Return True
EndFunc

; The heroes flagged round Togo and Mhenlo, facing where the waves come from
Func Msn_VsPin()
    Msn_VsPinSpot()
    Msn_FormSet($MSN_VS_FACE_X, $MSN_VS_FACE_Y, Msn_FoesNear($MSN_VS_SQUARE_X, $MSN_VS_SQUARE_Y, 2500), $g_f_MsnVsPinX, $g_f_MsnVsPinY)
EndFunc

; Pin and hold spot: between Togo and Mhenlo, or by whichever is alive at the square, else the square's hold
Func Msn_VsPinSpot()
    Local $l_a_At = Msn_VsEscortsAt()
    $g_f_MsnVsPinX = $l_a_At[0]
    $g_f_MsnVsPinY = $l_a_At[1]
EndFunc

; [x, y] between Togo and Mhenlo (those alive within 2500 of the square), the square's hold if neither
Func Msn_VsEscortsAt()
    Local $l_a_At[2] = [0, 0], $l_i_Count = 0, $l_a_Npcs[2] = [$MSN_VS_TOGO, $MSN_VS_MHENLO]
    For $l_i_Npc In $l_a_Npcs
        Local $l_i_Agent = Msn_FindNpc($l_i_Npc, $MSN_VS_SQUARE_X, $MSN_VS_SQUARE_Y)
        If $l_i_Agent = 0 Or Agent_GetAgentInfo($l_i_Agent, "IsDead") Then ContinueLoop
        Local $l_f_X = Agent_GetAgentInfo($l_i_Agent, "X"), $l_f_Y = Agent_GetAgentInfo($l_i_Agent, "Y")
        If ComputeDistance($l_f_X, $l_f_Y, $MSN_VS_SQUARE_X, $MSN_VS_SQUARE_Y) > 2500 Then ContinueLoop
        $l_a_At[0] += $l_f_X
        $l_a_At[1] += $l_f_Y
        $l_i_Count += 1
    Next
    If $l_i_Count = 0 Then
        $l_a_At[0] = $MSN_VS_SQUARE_X
        $l_a_At[1] = $MSN_VS_SQUARE_Y
    Else
        $l_a_At[0] /= $l_i_Count
        $l_a_At[1] /= $l_i_Count
    EndIf
    Return $l_a_At
EndFunc

; Togo and Mhenlo moved off from where the heroes were pinned round them
Func Msn_VsEscortsMoved()
    Local $l_a_At = Msn_VsEscortsAt()
    Return ComputeDistance($l_a_At[0], $l_a_At[1], $g_f_MsnVsPinX, $g_f_MsnVsPinY) > $MSN_VS_PIN_MOVED
EndFunc

; Each fight turn: leash moved to Mhenlo (to the square), Togo (with him), or the hold; at most once a second
Func Msn_VsFightTick()
    If $g_h_MsnVsTick <> 0 And TimerDiff($g_h_MsnVsTick) < 1000 Then Return
    $g_h_MsnVsTick = TimerInit()
    $g_i_MsnLeashR = 0
    Switch $g_i_MsnVsLeg
        Case 1, 2
            Local $l_i_Escort = Msn_FindNpc($g_i_MsnVsLeg = 1 ? $MSN_VS_MHENLO : $MSN_VS_TOGO, Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
            If $l_i_Escort = 0 Or Agent_GetAgentInfo($l_i_Escort, "IsDead") Then Return
            $g_f_MsnLeashX = Agent_GetAgentInfo($l_i_Escort, "X")
            $g_f_MsnLeashY = Agent_GetAgentInfo($l_i_Escort, "Y")
            $g_i_MsnLeashR = $MSN_VS_ESCORT_LEASH
        Case 3
            $g_f_MsnLeashX = $g_f_MsnVsPinX
            $g_f_MsnLeashY = $g_f_MsnVsPinY
            $g_i_MsnLeashR = $MSN_VS_HOLD_LEASH
    EndSwitch
EndFunc

; The living foe nearest the spot within range of it, or 0
Func Msn_VsNearestFoe($a_f_X, $a_f_Y, $a_f_Range)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return 0
    Local $l_i_Best = 0, $l_f_Best = $a_f_Range
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Not EnemyFilter($l_a_Agents[$l_i_Idx]) Then ContinueLoop
        Local $l_f_D = ComputeDistance($a_f_X, $a_f_Y, Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "X"), Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Y"))
        If $l_f_D > $l_f_Best Then ContinueLoop
        $l_f_Best = $l_f_D
        $l_i_Best = $l_a_Agents[$l_i_Idx]
    Next
    Return $l_i_Best
EndFunc

; Each walk point: an escort under attack defended (Msn_VsGuard), one fallen behind waited for (Msn_VsWaitFor).
; Never go on with foes near either. False if we died or were stopped.
Func Msn_VsEscorts()
    If $g_i_MsnVsLeg = 1 Then
        If Not Msn_VsGuard($MSN_VS_MHENLO, "Brother Mhenlo") Then Return False
        Return Msn_VsWaitFor($MSN_VS_MHENLO, "Brother Mhenlo", $g_a_MsnVsToSquare)
    EndIf
    ; Only Togo is waited for: Mhenlo stops to heal minions endlessly. Foes on Mhenlo still bring us back to him.
    If $g_i_MsnVsLeg = 2 Then
        If Not Msn_VsGuard($MSN_VS_TOGO, "Master Togo") Then Return False
        If Not Msn_VsGuard($MSN_VS_MHENLO, "Brother Mhenlo") Then Return False
        Return Msn_VsWaitFor($MSN_VS_TOGO, "Master Togo", $g_a_MsnVsWithTogo)
    EndIf
    Return True
EndFunc

; Foes within $MSN_VS_GUARD_RANGE of the escort: fight by them till none, up to $MSN_VS_GUARD_MS. False if dead/stopped.
Func Msn_VsGuard($a_i_Npc, $a_s_Who)
    Local $l_h_Wait = TimerInit(), $l_b_Said = False
    While TimerDiff($l_h_Wait) < $MSN_VS_GUARD_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Or Msn_VsEnded() Then Return False
        If Game_GetGameInfo("IsCinematic") Then
            Msn_MissionSkipCinematic()
            ContinueLoop
        EndIf
        Local $l_i_Agent = Msn_FindNpc($a_i_Npc, Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        If $l_i_Agent = 0 Or Agent_GetAgentInfo($l_i_Agent, "IsDead") Then Return True
        Local $l_f_X = Agent_GetAgentInfo($l_i_Agent, "X"), $l_f_Y = Agent_GetAgentInfo($l_i_Agent, "Y")
        If Msn_FoesNear($l_f_X, $l_f_Y, $MSN_VS_GUARD_RANGE) = 0 Then Return True
        If Not $l_b_Said Then
            Msn_Log("Foes on " & $a_s_Who & " (" & Round(Agent_GetDistance($l_i_Agent)) & " away) — fighting by them.")
            $l_b_Said = True
        EndIf
        If GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight($l_f_X, $l_f_Y)
        Else
            Move($l_f_X, $l_f_Y, 0)
            Sleep(300)
        EndIf
    WEnd
    Msn_Log("Still foes on " & $a_s_Who & " after " & Round($MSN_VS_GUARD_MS / 60000) & " min — going on.")
    Return True
EndFunc

; Escort over $MSN_VS_LEAD away and behind: waited for, fighting, till within $MSN_VS_CLOSE, up to $MSN_VS_WAIT_MS.
; A stood-still Togo: foes round him killed, then talked to; still still $MSN_VS_STILL_MS later, asked again, up to
; $MSN_VS_TOGO_TALKS times. False if we died or were stopped.
Func Msn_VsWaitFor($a_i_Npc, $a_s_Who, Const ByRef $a_a_Path)
    Local $l_i_Agent = Msn_FindNpc($a_i_Npc, Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
    If Not Msn_VsBehind($l_i_Agent, $a_a_Path) Then Return True
    Msn_Log($a_s_Who & " is " & Round(Agent_GetDistance($l_i_Agent)) & " behind — waiting for them.")
    Local $l_h_Wait = TimerInit(), $l_h_Still = TimerInit(), $l_i_Talks = 0
    Local $l_f_LastX = Agent_GetAgentInfo($l_i_Agent, "X"), $l_f_LastY = Agent_GetAgentInfo($l_i_Agent, "Y")
    While TimerDiff($l_h_Wait) < $MSN_VS_WAIT_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Or Msn_VsEnded() Then Return False
        If Game_GetGameInfo("IsCinematic") Then
            Msn_MissionSkipCinematic()
            ContinueLoop
        EndIf
        $l_i_Agent = Msn_FindNpc($a_i_Npc, Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        If $l_i_Agent = 0 Or Agent_GetAgentInfo($l_i_Agent, "IsDead") Or Agent_GetDistance($l_i_Agent) <= $MSN_VS_CLOSE Then Return True
        Local $l_f_X = Agent_GetAgentInfo($l_i_Agent, "X"), $l_f_Y = Agent_GetAgentInfo($l_i_Agent, "Y")
        If ComputeDistance($l_f_X, $l_f_Y, $l_f_LastX, $l_f_LastY) > 100 Then
            $l_f_LastX = $l_f_X
            $l_f_LastY = $l_f_Y
            $l_h_Still = TimerInit()
        EndIf
        If GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        ElseIf TimerDiff($l_h_Still) > $MSN_VS_STILL_MS Then
            ; Stood still: go to them (fighting foes on the way), Togo talked to once nothing's near him
            If $a_i_Npc = $MSN_VS_TOGO And $l_i_Talks < $MSN_VS_TOGO_TALKS And Msn_FoesNear($l_f_X, $l_f_Y, 1500) = 0 Then
                $l_i_Talks += 1
                Msn_Log("Master Togo has stopped — talking to him" & ($l_i_Talks > 1 ? " again; the last talk didn't get him going (try " & $l_i_Talks & " of " & $MSN_VS_TOGO_TALKS & ")" : "") & ".")
                Msn_TalkToNpc($MSN_VS_TOGO, $l_f_X, $l_f_Y, "Master Togo")
                $l_h_Still = TimerInit()
            Else
                Move($l_f_X, $l_f_Y, 0)
                Sleep(500)
            EndIf
        Else
            Sleep(500)
        EndIf
    WEnd
    Msn_Log($a_s_Who & " hasn't caught up in " & Round($MSN_VS_WAIT_MS / 1000) & " s — going on.")
    Return True
EndFunc

; True when the escort is over $MSN_VS_LEAD from us and nearer the way's start than we are
Func Msn_VsBehind($a_i_Agent, Const ByRef $a_a_Path)
    If $a_i_Agent = 0 Or Agent_GetAgentInfo($a_i_Agent, "IsDead") Or Agent_GetDistance($a_i_Agent) <= $MSN_VS_LEAD Then Return False
    Return Msn_VsNearestPoint($a_a_Path, Agent_GetAgentInfo($a_i_Agent, "X"), Agent_GetAgentInfo($a_i_Agent, "Y")) < _
            Msn_VsNearestPoint($a_a_Path, Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
EndFunc

; The index of the way's point nearest the spot
Func Msn_VsNearestPoint(Const ByRef $a_a_Path, $a_f_X, $a_f_Y)
    Local $l_i_Best = 0, $l_f_Best = 1e12
    For $l_i_Idx = 0 To UBound($a_a_Path) - 1
        Local $l_f_D = ComputeDistance($a_f_X, $a_f_Y, $a_a_Path[$l_i_Idx][0], $a_a_Path[$l_i_Idx][1])
        If $l_f_D < $l_f_Best Then
            $l_f_Best = $l_f_D
            $l_i_Best = $l_i_Idx
        EndIf
    Next
    Return $l_i_Best
EndFunc

; West end: Shiro's Construct and its Afflicted killed; the last dead ends the mission. True once ended.
Func Msn_VsEnd()
    Msn_Log("Shiro's Construct and the Afflicted at the west end.")
    $g_s_MsnMAt = "Shiro's Construct"
    Local $l_h_Fight = TimerInit()
    While TimerDiff($l_h_Fight) < $MSN_VS_END_MS
        If Msn_VsEnded() Or Game_GetGameInfo("IsCinematic") Then ExitLoop
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        ElseIf Msn_FoesNear($MSN_VS_END_X, $MSN_VS_END_Y, 2000) > 0 Or Agent_GetDistanceToXY($MSN_VS_END_X, $MSN_VS_END_Y) > 600 Then
            Move($MSN_VS_END_X, $MSN_VS_END_Y, 0)
            Sleep(500)
        Else
            Sleep(500) ; all dead: the mission's ending
        EndIf
    WEnd
    If Msn_VsEnded() Or Game_GetGameInfo("IsCinematic") Then Return True
    Return Msn_MissionAwaitEnd($MSN_VS_MAP, 60000)
EndFunc
