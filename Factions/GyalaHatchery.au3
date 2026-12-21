#include-once

; Gyala Hatchery (Zaishen Mission). Played the wiki's "back way" (Master's: all five Young Turtles alive):
; - Enter Mission (outpost and mission are both map 224); done, it's out to the Leviathan Pits (279).
; - Straight off away from the turtles (west along the north edge, south down the west side) and out of compass range so
;   the caravan doesn't start; then north up the caravan's road, killing the ten Kurzick groups, to the turtles.
; - Talk to Argo, hold off a Kurzick wave, then escort the caravan south to the Leviathan Pits gate. A cinematic, then
;   "Destroy the attacking plague force": fight the Afflicted north of the gate till the mission ends.
; Key: leave the other way at once, and once back keep the heroes flagged Wide on top of the turtles. No Smoke Canisters.

Global Const $MSN_GH_MAP = 224 ; the outpost's and the mission's
Global Const $MSN_GH_ATTEMPTS = 2
Global Const $MSN_GH_YOUNG = 3638 ; Young Turtle
Global Const $MSN_GH_ARGO = 3697
Global Const $MSN_GH_ESCORT = 417 ; "Escort the young turtles to the Leviathan Pits."
; Guarding the turtles: foes this near them (or us) is a fight; heroes flagged Wide with the shape's point this far
; toward the foes so they stand on the turtles, not behind; we're kept this near them
Global Const $MSN_GH_THREAT = 2000
Global Const $MSN_GH_FORWARD = 250
Global Const $MSN_GH_LEASH = 600
Global Const $MSN_GH_FOLLOW = 300 ; walking with the caravan: kept this near the turtles
Global Const $MSN_GH_REFLAG = 400 ; the turtles moved this far, or foes from elsewhere: heroes re-set
Global Const $MSN_GH_ESCORT_MS = 25 * 60000
; The Afflicted at the end: fought from the recorded stand spot, north of the gate, facing the way they come
Global Const $MSN_GH_END_X = 3047, $MSN_GH_END_Y = -13091, $MSN_GH_END_FACE_X = 2864, $MSN_GH_END_FACE_Y = -12351
Global Const $MSN_GH_END_MS = 6 * 60000
Global $g_f_MsnGhFormX = 0, $g_f_MsnGhFormY = 0, $g_f_MsnGhFaceX = 0, $g_f_MsnGhFaceY = 0

; From the start, the other way round and back up the road to the turtles (recorded walk)
Global Const $g_a_MsnGhLoop[287][2] = [ _
        [3884, 18894], [3410, 18978], [2959, 19081], [2537, 18887], [2216, 18558], [1801, 18378], [1359, 18232], _
        [902, 18105], [442, 18006], [-21, 17971], [-453, 18159], [-868, 18386], [-1276, 18621], [-1687, 18858], _
        [-2095, 19094], [-2509, 19335], [-2908, 19570], [-3309, 19807], [-3707, 20042], [-4139, 20188], _
        [-4601, 20244], [-5060, 20244], [-5546, 20204], [-5991, 20059], [-6421, 19868], [-6835, 19639], _
        [-7183, 19326], [-7489, 18968], [-7793, 18605], [-8093, 18238], [-8272, 17813], [-8397, 17356], _
        [-8440, 16902], [-8345, 16447], [-8237, 15997], [-8129, 15544], [-7993, 15102], [-7849, 14660], _
        [-7720, 14219], [-7590, 13771], [-7446, 13331], [-7291, 12892], [-7125, 12459], [-6861, 12080], _
        [-6530, 11758], [-6150, 11461], [-5776, 11170], [-5392, 10895], [-4984, 10632], [-4604, 10388], _
        [-4225, 10118], [-3781, 9938], [-3369, 9725], [-3015, 9399], [-2895, 8950], [-3013, 8499], [-3130, 8053], _
        [-3249, 7603], [-3367, 7155], [-3486, 6705], [-3550, 6249], [-3580, 5788], [-3520, 5325], [-3772, 4941], _
        [-3953, 4518], [-4111, 4085], [-4267, 3626], [-4232, 3162], [-4175, 2703], [-4115, 2243], [-3931, 1831], _
        [-4136, 1403], [-4467, 1080], [-4785, 749], [-5082, 399], [-5381, 42], [-5651, -329], [-5780, -776], _
        [-5891, -1226], [-5970, -1683], [-5960, -2133], [-6091, -2575], [-6229, -3020], [-6344, -3467], _
        [-6459, -3918], [-6574, -4366], [-6690, -4817], [-6777, -5271], [-6843, -5732], [-6910, -6190], _
        [-6820, -6643], [-6583, -7035], [-6376, -7448], [-6084, -7807], [-5736, -8112], [-5363, -8388], _
        [-4978, -8637], [-4621, -8919], [-4167, -8991], [-3706, -9059], [-3248, -9129], [-2795, -9212], _
        [-2339, -9289], [-2335, -9278], [-1867, -9140], [-1472, -8891], [-1389, -8437], [-1459, -7990], _
        [-1308, -7968], [-921, -8263], [-576, -8564], [-574, -8588], [-229, -8889], [31, -9273], [97, -9199], _
        [-194, -8838], [-483, -8472], [-766, -8121], [-1218, -8082], [-1128, -7605], [-852, -7975], [-1298, -7896], _
        [-1168, -7454], [-885, -7090], [-510, -6813], [-126, -6564], [-8, -6112], [-78, -5655], [374, -5809], _
        [355, -6025], [180, -5599], [239, -5139], [297, -4678], [345, -4207], [334, -3743], [357, -3285], _
        [362, -2824], [340, -2359], [276, -1889], [696, -2087], [660, -2554], [330, -2883], [405, -3339], _
        [260, -3766], [64, -4189], [-133, -4610], [-330, -5030], [-526, -5448], [-724, -5871], [-921, -6290], _
        [-1118, -6711], [-1315, -7131], [-1511, -7550], [-1510, -8010], [-1485, -8475], [-1459, -8939], _
        [-1434, -9403], [-1409, -9864], [-958, -9882], [-501, -9778], [-49, -9661], [398, -9544], [851, -9444], _
        [1313, -9419], [1761, -9464], [2162, -9708], [2554, -9959], [2716, -10382], [2920, -10787], [2967, -11241], _
        [2950, -11703], [2823, -12143], [2662, -12605], [2509, -13044], [2872, -12767], [2878, -12300], _
        [3028, -11855], [3139, -11406], [3226, -10950], [3333, -10496], [3362, -10010], [3633, -9633], [3968, -9314], _
        [4312, -9001], [4631, -8666], [4953, -8329], [5273, -7994], [5600, -7663], [5984, -7361], [6270, -6993], _
        [6553, -6627], [6814, -6244], [7069, -5861], [7239, -5438], [7184, -4980], [7232, -5042], [7565, -4724], _
        [7280, -4370], [6922, -4076], [6561, -3782], [6168, -3537], [5777, -3290], [5434, -2976], [5086, -2667], _
        [4725, -2340], [4453, -1964], [4543, -1836], [4528, -2315], [4212, -2661], [4664, -2693], [4945, -2310], _
        [5067, -1858], [5019, -1854], [4747, -2224], [4380, -2541], [4347, -2081], [4127, -1671], [3821, -1337], _
        [3603, -926], [3385, -515], [2990, -268], [3195, 149], [2742, 196], [2480, 562], [2208, 936], [1826, 1235], _
        [1561, 1608], [1262, 1948], [946, 2289], [577, 2556], [331, 2952], [418, 3418], [448, 3874], [298, 3906], _
        [54, 4303], [-185, 4703], [276, 4720], [348, 4275], [777, 4073], [658, 4525], [570, 4983], [783, 5390], _
        [1016, 5791], [1170, 6234], [1473, 6586], [1837, 6885], [2228, 7133], [2029, 7550], [2470, 7398], _
        [2199, 6999], [1870, 6677], [1942, 7152], [2227, 7515], [2515, 7881], [2853, 8200], [3315, 8345], _
        [3704, 8591], [3659, 8726], [3280, 8432], [3381, 8316], [3735, 8613], [4082, 8904], [4400, 9241], _
        [4534, 9381], [4179, 9102], [4302, 9026], [4749, 9215], [5151, 9439], [5467, 9764], [5686, 10177], _
        [5781, 10620], [5901, 11068], [6117, 11474], [6349, 11871], [6551, 12284], [6375, 12710], [6120, 13100], _
        [5867, 13487], [5601, 13893], [5342, 14278], [5023, 14609], [4719, 14962], [4417, 15312], [4150, 15701], _
        [3852, 16070], [3831, 16104], [4111, 15741]]

; True once completed; False when out of attempts or stopped
Func Msn_RunGyalaHatchery()
    If Not Msn_TravelInto($MSN_GH_MAP, "Gyala Hatchery") Then Return False
    If Not Msn_SetMissionMode() Then Return False

    For $l_i_Attempt = 1 To Msn_Attempts($MSN_GH_ATTEMPTS)
        Msn_NowAttempt($l_i_Attempt, Msn_Attempts($MSN_GH_ATTEMPTS))
        If Msn_ShouldStop() Then Return False
        Msn_Log("Entering Gyala Hatchery (go " & $l_i_Attempt & " of " & Msn_Attempts($MSN_GH_ATTEMPTS) & ").")
        Msn_Log("Waiting 3 s for the outpost to settle.")
        Sleep(3000)
        If Not Msn_EnterMission() Then
            Msn_Log("Didn't get into the mission.")
            Return False
        EndIf
        Sleep(2000)
        If Msn_GhMission() Then Return True
        If Msn_ShouldStop() Then Return False
        Msn_LeaveMission($MSN_GH_MAP)
    Next
    Return False
EndFunc

; The mission. True once it has ended.
Func Msn_GhMission()
    Msn_MissionStart()
    $g_b_MsnFormations = True ; Kurzick Juggernauts and casters: heroes spread
    Local $l_b_Done = Msn_GhSteps()
    Msn_FormHold(False)
    $g_i_MsnLeashR = 0
    $g_s_MsnFormShape = ""
    If Not $l_b_Done And Msn_PartyWiped() Then Msn_Log("The party died — the mission failed.")
    Return $l_b_Done
EndFunc

Func Msn_GhSteps()
    Msn_Log("Off the other way at once, out of the turtles' sight, then back up their road clearing the Kurzicks.")
    If Not Msn_MissionWalk($g_a_MsnGhLoop, 0, UBound($g_a_MsnGhLoop) - 1, "Loop") Then Return Msn_GhDone()
    Local $l_a_At = Msn_GhTurtles()
    If $l_a_At[2] = 0 Then Msn_Log("No Young Turtle in sight back at the caravan.")
    Msn_TalkToNpc($MSN_GH_ARGO, $l_a_At[0], $l_a_At[1], "Argo")
    If Not Msn_GhEscort($l_a_At) Then Return Msn_GhDone()
    Msn_GhEnd()
    Return Msn_GhDone()
EndFunc

; Out of the mission: done unless back in the outpost. Waits out the cinematic and load, up to 30 s.
Func Msn_GhDone()
    If Msn_PartyWiped() Then Return False
    If Map_GetMapID() = $MSN_GH_MAP And Map_GetInstanceInfo("IsExplorable") And Not Map_GetInstanceInfo("IsLoading") And Not Game_GetGameInfo("IsCinematic") Then Return False
    Local $l_h_Wait = TimerInit()
    While (Map_GetInstanceInfo("IsLoading") Or Map_GetMapID() = $MSN_GH_MAP) And TimerDiff($l_h_Wait) < 30000
        If Game_GetGameInfo("IsCinematic") Then Cinematic_SkipCinematic()
        If Map_GetMapID() = $MSN_GH_MAP And Map_GetInstanceInfo("IsOutpost") And Not Map_GetInstanceInfo("IsLoading") Then ExitLoop
        Sleep(500)
    WEnd
    If Map_GetMapID() = $MSN_GH_MAP And Map_GetInstanceInfo("IsOutpost") Then Msn_Log("Back in the outpost — the mission failed.")
    Return Map_GetMapID() <> $MSN_GH_MAP
EndFunc

; Out of the mission's explorable map (done, or failed)
Func Msn_GhOut()
    Return Map_GetMapID() <> $MSN_GH_MAP Or Not Map_GetInstanceInfo("IsExplorable")
EndFunc

; The living Young Turtles: [x, y, count], their middle; none in sight, where we stand and 0
Func Msn_GhTurtles()
    Local $l_a_At[3] = [Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), 0]
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return $l_a_At
    Local $l_f_SumX = 0, $l_f_SumY = 0, $l_i_Count = 0
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "PlayerNumber") <> $MSN_GH_YOUNG Then ContinueLoop
        If Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "IsDead") Or Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "HP") <= 0 Then ContinueLoop
        $l_f_SumX += Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "X")
        $l_f_SumY += Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Y")
        $l_i_Count += 1
    Next
    If $l_i_Count = 0 Then Return $l_a_At
    $l_a_At[0] = $l_f_SumX / $l_i_Count
    $l_a_At[1] = $l_f_SumY / $l_i_Count
    $l_a_At[2] = $l_i_Count
    Return $l_a_At
EndFunc

; The middle of the living foes within $a_f_Range of (x, y): [x, y, count]
Func Msn_GhFoesAt($a_f_X, $a_f_Y, $a_f_Range)
    Local $l_a_At[3] = [$a_f_X, $a_f_Y, 0]
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return $l_a_At
    Local $l_f_SumX = 0, $l_f_SumY = 0, $l_i_Count = 0
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Not EnemyFilter($l_a_Agents[$l_i_Idx]) Then ContinueLoop
        Local $l_f_X = Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "X"), $l_f_Y = Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Y")
        If ComputeDistance($a_f_X, $a_f_Y, $l_f_X, $l_f_Y) > $a_f_Range Then ContinueLoop
        $l_f_SumX += $l_f_X
        $l_f_SumY += $l_f_Y
        $l_i_Count += 1
    Next
    If $l_i_Count = 0 Then Return $l_a_At
    $l_a_At[0] = $l_f_SumX / $l_i_Count
    $l_a_At[1] = $l_f_SumY / $l_i_Count
    $l_a_At[2] = $l_i_Count
    Return $l_a_At
EndFunc

; Heroes flagged Wide on top of the turtles ($a_a_At) facing the foes ($a_a_Foes), us near them; re-set only when the
; turtles move or foes come from another side.
Func Msn_GhGuardFlags(Const ByRef $a_a_At, Const ByRef $a_a_Foes)
    If $g_b_MsnFormed And $g_b_MsnFormHeld And ComputeDistance($g_f_MsnGhFormX, $g_f_MsnGhFormY, $a_a_At[0], $a_a_At[1]) < $MSN_GH_REFLAG _
            And ComputeDistance($g_f_MsnGhFaceX, $g_f_MsnGhFaceY, $a_a_Foes[0], $a_a_Foes[1]) < $MSN_GH_REFLAG * 3 Then Return
    Local $l_f_DX = $a_a_Foes[0] - $a_a_At[0], $l_f_DY = $a_a_Foes[1] - $a_a_At[1], $l_f_Len = Sqrt($l_f_DX ^ 2 + $l_f_DY ^ 2)
    Local $l_f_X = $a_a_At[0], $l_f_Y = $a_a_At[1]
    If $l_f_Len > 1 Then
        $l_f_X += $l_f_DX / $l_f_Len * $MSN_GH_FORWARD
        $l_f_Y += $l_f_DY / $l_f_Len * $MSN_GH_FORWARD
    EndIf
    Local $l_b_First = Not $g_b_MsnFormed
    $g_s_MsnFormShape = "Wide"
    $g_s_MsnMAt = "the Young Turtles"
    Msn_FormSet($a_a_Foes[0], $a_a_Foes[1], $a_a_Foes[2], $l_f_X, $l_f_Y, $l_b_First)
    Msn_FormHold(True)
    $g_f_MsnGhFormX = $a_a_At[0]
    $g_f_MsnGhFormY = $a_a_At[1]
    $g_f_MsnGhFaceX = $a_a_Foes[0]
    $g_f_MsnGhFaceY = $a_a_Foes[1]
    $g_f_MsnLeashX = $a_a_At[0]
    $g_f_MsnLeashY = $a_a_At[1]
    $g_i_MsnLeashR = $MSN_GH_LEASH
EndFunc

; With the caravan to the gate: foes near, the heroes on the turtles and fought from there; nothing near, flags down and
; walk with them. Over once the escort's done (gate cinematic). False if dead, stopped, or the turtles are gone.
; $a_a_Start: where the turtles stood at Argo's talk. The caravan sets off ~100 s after it (a Kurzick wave first), so
; still at its start $MSN_GH_ARGO_MS with nothing near means the talk failed: Argo is asked again, up to
; $MSN_GH_ARGO_TRIES times, only before the caravan's first move. The quiet wait is a generous 3 min.
Global Const $MSN_GH_ARGO_MS = 180000, $MSN_GH_ARGO_TRIES = 4, $MSN_GH_STARTED = 600
Func Msn_GhEscort(Const ByRef $a_a_Start)
    Msn_Log("At the turtles — guarding them: the heroes on top of the Young Turtles, us close by, the caravan followed to the gate.")
    Local $l_h_Wait = TimerInit(), $l_i_Seen = 5
    Local $l_b_Started = False, $l_h_Argo = TimerInit(), $l_i_Argo = 1
    While TimerDiff($l_h_Wait) < $MSN_GH_ESCORT_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_GhOut() Then Return True
        If Msn_GmObjectiveDone($MSN_GH_ESCORT) Then
            Msn_Log("The turtles are at the gate.")
            Return True
        EndIf
        If Game_GetGameInfo("IsCinematic") Then
            Cinematic_SkipCinematic()
            Sleep(1000)
            ContinueLoop
        EndIf
        Local $l_a_At = Msn_GhTurtles()
        If $l_a_At[2] = 0 Then
            Msn_Log("No Young Turtle left in sight.")
            Return False
        EndIf
        If $l_a_At[2] < $l_i_Seen Then
            Msn_Log("A Young Turtle's down — " & $l_a_At[2] & " left.")
            $l_i_Seen = $l_a_At[2]
        EndIf
        Local $l_a_Foes = Msn_GhFoesAt($l_a_At[0], $l_a_At[1], $MSN_GH_THREAT)
        If $l_a_Foes[2] = 0 And GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then
            $l_a_Foes = Msn_GhFoesAt(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $MSN_M_FIGHT_RANGE)
        EndIf
        If $l_a_Foes[2] > 0 Then
            $l_h_Argo = TimerInit() ; foes about: the caravan wait restarts once they're gone
            Msn_GhGuardFlags($l_a_At, $l_a_Foes)
            If Agent_GetDistanceToXY($l_a_At[0], $l_a_At[1]) > $MSN_GH_LEASH Then
                Move($l_a_At[0], $l_a_At[1], 0)
                Sleep(300)
                ContinueLoop
            EndIf
            Msn_MissionFight($l_a_At[0], $l_a_At[1], $MSN_GH_THREAT)
            ContinueLoop
        EndIf
        If Not $l_b_Started And ComputeDistance($l_a_At[0], $l_a_At[1], $a_a_Start[0], $a_a_Start[1]) > $MSN_GH_STARTED Then $l_b_Started = True
        If Not $l_b_Started And TimerDiff($l_h_Argo) > $MSN_GH_ARGO_MS And $l_i_Argo < $MSN_GH_ARGO_TRIES Then
            $l_i_Argo += 1
            Msn_Log("The caravan hasn't set off in " & Round($MSN_GH_ARGO_MS / 1000) & " s with nothing about — talking to Argo again (try " & $l_i_Argo & " of " & $MSN_GH_ARGO_TRIES & ").")
            Msn_TalkToNpc($MSN_GH_ARGO, $l_a_At[0], $l_a_At[1], "Argo")
            $l_h_Argo = TimerInit()
            ContinueLoop
        EndIf
        ; Nothing near: the heroes let go to follow, us walking with the turtles
        If $g_b_MsnFormed Or $g_b_MsnFormHeld Then Msn_FormHold(False)
        $g_i_MsnLeashR = 0
        If Agent_GetDistanceToXY($l_a_At[0], $l_a_At[1]) > $MSN_GH_FOLLOW Then Move($l_a_At[0], $l_a_At[1], 0)
        Sleep(300)
    WEnd
    Msn_Log("The turtles aren't at the gate after " & Round($MSN_GH_ESCORT_MS / 60000) & " min.")
    Return False
EndFunc

; The Afflicted after the cinematic, fought from north of the gate at the recorded stand spot, till the mission's over
Func Msn_GhEnd()
    Msn_Log("The Afflicted — fighting them north of the gate till the mission's over.")
    Msn_FormHold(False)
    $g_i_MsnLeashR = 0
    $g_s_MsnFormShape = ""
    $g_s_MsnMAt = "the gate"
    Local $l_h_Wait = TimerInit(), $l_b_Set = False
    While TimerDiff($l_h_Wait) < $MSN_GH_END_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_GhOut() Then Return True
        If Game_GetGameInfo("IsCinematic") Then
            Cinematic_SkipCinematic()
            Sleep(1000)
            ContinueLoop
        EndIf
        If Not $l_b_Set And Agent_GetDistanceToXY($MSN_GH_END_X, $MSN_GH_END_Y) > 200 And GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) = 0 Then
            Move($MSN_GH_END_X, $MSN_GH_END_Y, 0)
            Sleep(300)
            ContinueLoop
        EndIf
        If Not $l_b_Set Then
            Msn_FormSet($MSN_GH_END_FACE_X, $MSN_GH_END_FACE_Y, 0, $MSN_GH_END_X, $MSN_GH_END_Y)
            Msn_FormHold(True)
            $g_f_MsnLeashX = $MSN_GH_END_X
            $g_f_MsnLeashY = $MSN_GH_END_Y
            $g_i_MsnLeashR = $MSN_GH_LEASH
            $l_b_Set = True
        EndIf
        If GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight($MSN_GH_END_X, $MSN_GH_END_Y)
        Else
            If Agent_GetDistanceToXY($MSN_GH_END_X, $MSN_GH_END_Y) > 200 Then Move($MSN_GH_END_X, $MSN_GH_END_Y, 0)
            Sleep(500)
        EndIf
    WEnd
    Msn_Log("The mission hasn't ended " & Round($MSN_GH_END_MS / 60000) & " min after the turtles reached the gate.")
    Return False
EndFunc
