#include-once

; Nahpui Quarter (Zaishen Mission 963). Steps:
; - Enter Mission (outpost and mission are both map 216, told apart by being explorable). No bonus: Master's is by time.
; - South to the portal at (-15423, 1548), which takes the party to (-14557, -1702).
; - "Defeat the celestial creatures": four bosses with their Essences, in order Hai Jii (south-west), Tahmu (south),
;   Kuonghsang (east), Kaijun Don (north). The last dead ends it (cinematic, out to Senji's Corner).
; Path is the recorded walk; boss spots are where each died.

Global Const $MSN_NQ_MAP = 216 ; the outpost's and the mission's
Global Const $MSN_NQ_ATTEMPTS = 2
Global Const $MSN_NQ_PORTAL_X = -15423, $MSN_NQ_PORTAL_Y = 1548 ; walked into heading south
Global Const $MSN_NQ_OUT_X = -14557, $MSN_NQ_OUT_Y = -1702 ; where it puts us
; The portal takes ~a minute to open, so up to 2 min: held 30 s 500 short of it, then in 100 at a time up to 800
; (300 past the spot) till it takes us.
Global Const $MSN_NQ_PORTAL_SHORT = 5, $MSN_NQ_PORTAL_PUSHES = 8 ; in 100s
Global Const $MSN_NQ_PORTAL_MS = 120000, $MSN_NQ_PORTAL_HOLD_MS = 30000
Global Const $MSN_NQ_BOSS_NEAR = 1500 ; a waypoint this near a boss's spot: he's gone for there
Global Const $MSN_NQ_BOSS_MS = 4 * 60000
; [model, x, y, name]
Global Const $g_a_MsnNqBosses[4][4] = [[4198, -17498, -9482, "Hai Jii, the Celestial Phoenix"], _
        [4197, -7363, -6894, "Tahmu, the Celestial Dragon"], _
        [4200, 865, 3704, "Kuonghsang, the Celestial Turtle Dragon"], _
        [4199, -6310, 9117, "Kaijun Don, the Celestial Kirin"]]
Global $g_a_MsnNqKilled[4]

; From the start to the portal
; (to the third point only: the fourth is past where the portal's waited on)
Global Const $g_a_MsnNqToPortal[4][2] = [[-15938, 2905], [-15619, 2556], [-15437, 2132], [-15420, 1673]]
; From the portal past the four bosses
Global Const $g_a_MsnNqWalk[135][2] = [ _
        [-14557, -1702], [-14943, -1943], [-15386, -2028], [-15811, -2201], [-16086, -2568], [-16220, -3020], _
        [-16359, -3492], [-16485, -3932], [-16642, -4366], [-16779, -4799], [-16948, -5225], [-17218, -5607], _
        [-17283, -6053], [-17300, -6515], [-17340, -6991], [-17367, -7442], [-17409, -7912], [-17435, -8368], _
        [-17175, -8758], [-16704, -8894], [-16238, -8896], [-15759, -8950], [-15308, -8918], [-14862, -8824], _
        [-14433, -8596], [-14065, -8337], [-13857, -7933], [-13762, -7484], [-13657, -7040], [-13468, -6623], _
        [-13238, -6195], [-13032, -5764], [-12811, -5347], [-12707, -4882], [-12626, -4429], [-12568, -3973], _
        [-12538, -3513], [-12541, -3042], [-12437, -2600], [-12189, -2209], [-11746, -2126], [-11319, -2342], _
        [-10861, -2363], [-10390, -2300], [-9932, -2245], [-9453, -2246], [-9002, -2333], [-8522, -2343], _
        [-8033, -2339], [-7573, -2224], [-7289, -2607], [-7227, -3066], [-7254, -3544], [-7266, -4001], _
        [-7212, -4467], [-7065, -4914], [-6908, -5353], [-7135, -5766], [-7336, -6170], [-7420, -6614], _
        [-7139, -7010], [-6716, -7219], [-6282, -7339], [-5831, -7256], [-5368, -7235], [-4973, -6971], _
        [-4515, -6942], [-4165, -6632], [-3857, -6276], [-3540, -5931], [-3222, -5571], [-3067, -5106], _
        [-2823, -4722], [-2431, -4427], [-2046, -4129], [-1743, -3784], [-1472, -3391], [-1344, -2953], _
        [-1268, -2500], [-1186, -2046], [-1020, -1614], [-967, -1146], [-836, -714], [-822, -247], [-1023, 182], _
        [-913, 506], [-454, 574], [-2, 717], [303, 1057], [391, 1537], [639, 1918], [777, 2357], [790, 2813], _
        [768, 3285], [685, 3745], [995, 4080], [1352, 4365], [1618, 4744], [1790, 5200], [1813, 5666], [1749, 6124], _
        [2016, 6501], [2298, 6860], [2675, 7109], [2831, 7535], [2968, 7980], [3152, 8419], [3259, 8891], _
        [2981, 9257], [2580, 9483], [2208, 9756], [1762, 9879], [1305, 9915], [846, 9931], [380, 9989], [-77, 10051], _
        [-542, 9973], [-859, 9614], [-938, 9164], [-1220, 8806], [-1595, 8525], [-1935, 8184], [-2271, 7881], _
        [-2591, 7530], [-2995, 7324], [-3443, 7244], [-3894, 7163], [-4342, 7118], [-4803, 7124], [-5257, 7110], _
        [-5718, 7108], [-5524, 7596], [-5628, 8070], [-5932, 8418], [-6203, 8803]]

; True once completed; False when out of attempts or stopped
Func Msn_RunNahpuiQuarter()
    ; Reconnected: carry on from the saved step (Msn_CarryOn); failed: retry from the outpost
    If Msn_CarryingOn($MSN_NQ_MAP) Then
        If Msn_NqMission() Then Return True
        If Msn_ShouldStop() Then Return False
        Msn_LeaveMission($MSN_NQ_MAP)
    EndIf
    If Not Msn_TravelInto($MSN_NQ_MAP, "Nahpui Quarter") Then Return False
    If Not Msn_SetMissionMode() Then Return False

    For $l_i_Attempt = 1 To Msn_Attempts($MSN_NQ_ATTEMPTS)
        Msn_NowAttempt($l_i_Attempt, Msn_Attempts($MSN_NQ_ATTEMPTS))
        If Msn_ShouldStop() Then Return False
        Msn_Log("Entering Nahpui Quarter (go " & $l_i_Attempt & " of " & Msn_Attempts($MSN_NQ_ATTEMPTS) & ").")
        Msn_Log("Waiting 3 s for the outpost to settle.")
        Sleep(3000)
        If Not Msn_EnterMission() Then
            Msn_Log("Didn't get into the mission.")
            Return False
        EndIf
        Sleep(2000)
        If Msn_NqMission() Then Return True
        If Msn_ShouldStop() Then Return False
        Msn_LeaveMission($MSN_NQ_MAP)
    Next
    Return False
EndFunc

; The mission. True once it has ended.
Func Msn_NqMission()
    Msn_MissionStart()
    $g_b_MsnFormations = True ; big Essence fights: heroes spread
    $g_i_MsnFormRange = 800 ; flagged once we're nearer the group
    For $l_i_Boss = 0 To UBound($g_a_MsnNqKilled) - 1
        $g_a_MsnNqKilled[$l_i_Boss] = False
    Next
    Local $l_b_Done = Msn_NqSteps()
    $g_b_Vanquisher_TransitOnly = False
    If Not $l_b_Done And Msn_PartyWiped() Then Msn_Log("The party died — the mission failed.")
    Return $l_b_Done
EndFunc

; Steps, numbered for reconnects (Msn_Step)
Func Msn_NqSteps()
    If Msn_Step(1, "south to the portal and through it") Then
        Msn_Log("South to the portal.")
        If Not Msn_MissionWalk($g_a_MsnNqToPortal, 0, 2, "Portal route") Then Return Msn_NqDone()
        If Not Msn_NqPortal() Then Return Msn_NqDone()
    EndIf
    If Msn_Step(2, "on past the four celestial creatures") Then
        If $g_b_MsnJoinNearest Then Msn_NqPassedBosses()
        Msn_Log("On past the four celestial creatures.")
        If Not Msn_MissionWalk($g_a_MsnNqWalk, 0, UBound($g_a_MsnNqWalk) - 1, "Celestial route", $MSN_M_FIGHT_RANGE, "Msn_NqAtPoint") Then Return Msn_NqDone()
    EndIf
    If Msn_Step(3, "any celestial creature the way missed") Then
        ; Not passed near enough on the way: gone for now
        For $l_i_Boss = 0 To UBound($g_a_MsnNqBosses) - 1
            If $g_a_MsnNqKilled[$l_i_Boss] Then ContinueLoop
            $g_a_MsnNqKilled[$l_i_Boss] = True
            If Not Msn_NqKill($l_i_Boss) Then Return Msn_NqDone()
        Next
    EndIf
    Msn_MissionAwaitEnd($MSN_NQ_MAP, 60000)
    Return Msn_NqDone()
EndFunc

; Resuming the celestial route: bosses whose spots come before the joining point were already done
Func Msn_NqPassedBosses()
    Local $l_i_Join = Msn_NearestPoint($g_a_MsnNqWalk, 0, UBound($g_a_MsnNqWalk) - 1)
    For $l_i_Boss = 0 To UBound($g_a_MsnNqBosses) - 1
        Local $l_i_Best = 0, $l_f_Best = -1
        For $l_i_Idx = 0 To UBound($g_a_MsnNqWalk) - 1
            Local $l_f_Dist = ComputeDistance($g_a_MsnNqWalk[$l_i_Idx][0], $g_a_MsnNqWalk[$l_i_Idx][1], $g_a_MsnNqBosses[$l_i_Boss][1], $g_a_MsnNqBosses[$l_i_Boss][2])
            If $l_f_Best < 0 Or $l_f_Dist < $l_f_Best Then
                $l_f_Best = $l_f_Dist
                $l_i_Best = $l_i_Idx
            EndIf
        Next
        If $l_i_Best >= $l_i_Join Then ContinueLoop
        $g_a_MsnNqKilled[$l_i_Boss] = True
        Msn_Log($g_a_MsnNqBosses[$l_i_Boss][3] & " was passed before the reconnect — not going back for it.")
    Next
EndFunc

; Out of the mission: done unless back in the outpost (done goes to Senji's Corner). Waits out the cinematic and load, up to 30 s.
Func Msn_NqDone()
    If Msn_PartyWiped() Then Return False
    If Map_GetMapID() = $MSN_NQ_MAP And Map_GetInstanceInfo("IsExplorable") And Not Map_GetInstanceInfo("IsLoading") And Not Game_GetGameInfo("IsCinematic") Then Return False
    Local $l_h_Wait = TimerInit()
    While (Map_GetInstanceInfo("IsLoading") Or Map_GetMapID() = $MSN_NQ_MAP) And TimerDiff($l_h_Wait) < 30000
        If Game_GetGameInfo("IsCinematic") Then Cinematic_SkipCinematic()
        If Map_GetMapID() = $MSN_NQ_MAP And Map_GetInstanceInfo("IsOutpost") And Not Map_GetInstanceInfo("IsLoading") Then ExitLoop
        Sleep(500)
    WEnd
    If Map_GetMapID() = $MSN_NQ_MAP And Map_GetInstanceInfo("IsOutpost") Then Msn_Log("Back in the outpost — the mission failed.")
    Return Map_GetMapID() <> $MSN_NQ_MAP
EndFunc

; Into the portal, then south a step at a time till it takes us across. False if dead or stopped.
Func Msn_NqPortal()
    $g_s_MsnMAt = "the portal"
    Local $l_h_Wait = TimerInit(), $l_h_Push = 0, $l_i_Push = -$MSN_NQ_PORTAL_SHORT, $l_i_In = 0
    While TimerDiff($l_h_Wait) < $MSN_NQ_PORTAL_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Agent_GetDistanceToXY($MSN_NQ_OUT_X, $MSN_NQ_OUT_Y) < 800 Then
            Msn_Log("Through the portal.")
            Return True
        EndIf
        If GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
            ContinueLoop
        EndIf
        If Agent_GetDistanceToXY($MSN_NQ_PORTAL_X, $MSN_NQ_PORTAL_Y - $l_i_Push * 100) < 100 Then
            If $l_h_Push = 0 Then
                $l_h_Push = TimerInit() ; 500 short of the portal: the hold starts
                Msn_Log("500 short of the portal — holding " & Round($MSN_NQ_PORTAL_HOLD_MS / 1000) & " s for it to open.")
            ElseIf $l_i_In < $MSN_NQ_PORTAL_PUSHES And TimerDiff($l_h_Push) > ($l_i_In = 0 ? $MSN_NQ_PORTAL_HOLD_MS : 2000) Then
                $l_i_Push += 1
                $l_i_In += 1
                $l_h_Push = TimerInit()
                Msn_Log("The portal hasn't taken us — " & ($l_i_In * 100) & " further in.")
            EndIf
        EndIf
        Move($MSN_NQ_PORTAL_X, $MSN_NQ_PORTAL_Y - $l_i_Push * 100, 0)
        Sleep(300)
    WEnd
    Msn_Log("The portal didn't take us across in " & Round($MSN_NQ_PORTAL_MS / 1000) & " s, standing at (" &Round(Agent_GetAgentInfo(-2, "X")) & ", " & _
            Round(Agent_GetAgentInfo(-2, "Y")) & ").")
    Return False
EndFunc

; At each waypoint: a nearby boss not yet gone for is killed. False if dead or stopped.
Func Msn_NqAtPoint()
    For $l_i_Boss = 0 To UBound($g_a_MsnNqBosses) - 1
        If $g_a_MsnNqKilled[$l_i_Boss] Then ContinueLoop
        If Agent_GetDistanceToXY($g_a_MsnNqBosses[$l_i_Boss][1], $g_a_MsnNqBosses[$l_i_Boss][2]) > $MSN_NQ_BOSS_NEAR Then ContinueLoop
        $g_a_MsnNqKilled[$l_i_Boss] = True
        If Not Msn_NqKill($l_i_Boss) Then Return False
    Next
    Return True
EndFunc

; The boss killed (Msn_KillBoss). False if we died or were stopped.
Func Msn_NqKill($a_i_Boss)
    Return Msn_KillBoss($g_a_MsnNqBosses[$a_i_Boss][0], $g_a_MsnNqBosses[$a_i_Boss][1], $g_a_MsnNqBosses[$a_i_Boss][2], _
            $g_a_MsnNqBosses[$a_i_Boss][3], $MSN_NQ_MAP, $MSN_NQ_BOSS_MS)
EndFunc
