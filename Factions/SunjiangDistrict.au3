#include-once

; Sunjiang District (Zaishen Mission 970). Steps:
; - Enter Mission (outpost is the same map, 220). Togo and Mhenlo must live; not watched.
; - East through the sewers to the four spirit rifts shielding Shiro, each a Spirit of Portals with a Shiro'ken:
;   south (-120, -3449), east (6606, -446), north (2091, 7722), west (-4727, 3666). Kill all, pulling small.
; - Shiro (143, 1721) is left alone.
; - Last rift down: cinematic, then a random set of Shiro's Constructs round him; kill every foe but Shiro (ends in map 283).
; Paths are the recorded walk, fight backtracks cut.

Global Const $MSN_SJ_MAP = 220 ; outpost and mission both
Global Const $g_a_MsnSjRift[1] = [4184] ; a spirit rift (Spirit of Portals)
Global Const $g_a_MsnSjRifts[4][3] = [["south", -120, -3449], ["east", 6606, -446], ["north", 2091, 7722], ["west", -4727, 3666]]
Global Const $MSN_SJ_RIFT_RANGE = 1500 ; a rift this near its spot is that one
Global Const $MSN_SJ_RIFT_MS = 4 * 60000 ; a rift not down by then: given up
Global Const $MSN_SJ_SHIRO_X = 143, $MSN_SJ_SHIRO_Y = 1721
Global Const $MSN_SJ_MIDDLE_X = 160, $MSN_SJ_MIDDLE_Y = 1330 ; by Shiro, among the Constructs (they spawn ~400 round him)
Global Const $g_a_MsnSjShiro[4] = [4171, 4172, 4173, 4174] ; Shiro Tagachi's npc ids
Global Const $MSN_SJ_CONSTRUCT_RANGE = 3000 ; foes this near Shiro are his Constructs
Global Const $MSN_SJ_CONSTRUCT_MS = 5 * 60000 ; the Constructs not all dead by then: given up
Global Const $MSN_SJ_ATTEMPTS = 2
; The shield's cinematic has played. It can come mid-fight at the west rift, where the walk's check misses it (Msn_SjFightTick).
Global $g_b_MsnSjShieldDown = False, $g_i_MsnSjLeg = 0, $g_i_MsnSjCinAtLeg4 = 0

; The recorded route, a point every ~900, each leg ending in sight of its rift
Global Const $g_a_MsnSjToRift1[22][2] = [ _
    [-9084, -6835], [-8584, -6793], [-8260, -7092], [-8266, -7580], [-7768, -7625], [-7263, -7032], [-6383, -7012], _
    [-5502, -6992], [-4622, -6973], [-3742, -6953], [-2941, -6677], [-2140, -6401], [-1904, -6465], [-1719, -6920], _
    [-1534, -7375], [-1059, -7530], [-480, -7017], [-462, -6543], [-445, -6069], [31, -5805], [70, -5039], [109, -4274]]
Global Const $g_a_MsnSjToRift2[25][2] = [ _
    [103, -4182], [110, -3696], [116, -3210], [597, -3062], [1077, -2914], [1739, -2550], [2401, -2186], [2342, -1696], _
    [2282, -1207], [1823, -1041], [1363, -875], [1033, -505], [1172, -315], [1783, -248], [2393, -182], [2493, 646], _
    [2592, 1474], [2692, 2302], [3529, 2389], [4366, 2476], [4678, 1717], [4990, 957], [5302, 198], [5830, 163], [6378, 501]]
Global Const $g_a_MsnSjToRift3[16][2] = [ _
    [6358, 130], [5598, 92], [4837, 54], [4780, 703], [4724, 1353], [4667, 2002], [4079, 2462], [3821, 3168], _
    [3563, 3873], [2827, 4033], [2090, 4193], [1996, 4802], [1902, 5410], [2117, 5911], [2107, 6386], [2096, 6861]]
Global Const $g_a_MsnSjToRift4[12][2] = [ _
    [1670, 6271], [830, 6389], [-10, 6506], [-850, 6624], [-1674, 6549], [-2498, 6473], [-3322, 6398], [-3561, 6221], _
    [-3673, 5564], [-4031, 5192], [-3781, 4442], [-3836, 3998]]

; True once completed; False when out of attempts or stopped
Func Msn_RunSunjiangDistrict()
    ; Reconnected: carry on from the saved step (Msn_CarryOn); failed: retry from the outpost
    If Msn_CarryingOn($MSN_SJ_MAP) Then
        If Msn_SjMission() Then Return True
        If Msn_ShouldStop() Then Return False
        Msn_LeaveMission($MSN_SJ_MAP)
    EndIf
    If Not Msn_TravelInto($MSN_SJ_MAP, "Sunjiang District") Then Return False
    If Not Msn_SetMissionMode() Then Return False

    For $l_i_Attempt = 1 To Msn_Attempts($MSN_SJ_ATTEMPTS)
        Msn_NowAttempt($l_i_Attempt, Msn_Attempts($MSN_SJ_ATTEMPTS))
        If Msn_ShouldStop() Then Return False
        Msn_Log("Entering Sunjiang District (go " & $l_i_Attempt & " of " & Msn_Attempts($MSN_SJ_ATTEMPTS) & ").")
        Msn_Log("Waiting 3 s for the outpost to settle.")
        Sleep(3000)
        If Not Msn_EnterMission() Then
            Msn_Log("Didn't get into the mission.")
            Return False
        EndIf
        Sleep(2000)
        If Msn_SjMission() Then Return True
        If Msn_ShouldStop() Then Return False
        Msn_LeaveMission($MSN_SJ_MAP)
    Next
    Return False
EndFunc

; The mission. True once it has ended.
Func Msn_SjMission()
    Msn_MissionStart()
    ; Afflicted AoE and death bursts: heroes spread
    $g_b_MsnFormations = True
    $g_s_MsnFormShape = "Narrow" ; the sewers' hallways; Wide for the Constructs
    $g_b_MsnSjShieldDown = False
    $g_i_MsnSjLeg = 0
    $g_s_MsnFightTick = "Msn_SjFightTick"
    Local $l_b_Done = Msn_SjSteps()
    $g_s_MsnFightTick = ""
    Msn_FormHold(False)
    $g_b_Vanquisher_TransitOnly = False
    If Not $l_b_Done Then
        If Msn_PartyWiped() Then Msn_Log("The party died — the mission failed.")
        Return False
    EndIf
    Local $l_h_End = TimerInit()
    While Map_GetMapID() = $MSN_SJ_MAP And Map_GetInstanceInfo("IsExplorable") And TimerDiff($l_h_End) < 60000
        If Game_GetGameInfo("IsCinematic") Then Cinematic_SkipCinematic()
        Sleep(1000)
    WEnd
    If Map_GetMapID() = $MSN_SJ_MAP And Map_GetInstanceInfo("IsExplorable") Then
        Msn_Log("Still in the mission a minute after it should have ended — it didn't.")
        Return False
    EndIf
    Return True
EndFunc

; Steps, numbered for reconnects (Msn_Step). A rift already down passes straight on; the Constructs' step starts anywhere.
Func Msn_SjSteps()
    $g_i_MsnSjLeg = 1
    If Msn_Step(1, "the south spirit rift") Then
        Msn_Log("East through the sewers to the first spirit rift.")
        If Not Msn_SjWalk($g_a_MsnSjToRift1, "First rift route") Or Not Msn_SjRift(0) Then Return Msn_SjEnded()
    EndIf
    $g_i_MsnSjLeg = 2
    If Msn_Step(2, "the east spirit rift") Then
        If Not Msn_SjWalk($g_a_MsnSjToRift2, "Second rift route") Or Not Msn_SjRift(1) Then Return Msn_SjEnded()
    EndIf
    $g_i_MsnSjLeg = 3
    If Msn_Step(3, "the north spirit rift") Then
        If Not Msn_SjWalk($g_a_MsnSjToRift3, "Third rift route") Or Not Msn_SjRift(2) Then Return Msn_SjEnded()
    EndIf
    $g_i_MsnSjLeg = 4
    $g_i_MsnSjCinAtLeg4 = $g_i_MsnCinematics
    If Msn_Step(4, "the west spirit rift") Then
        If Not Msn_SjWalk($g_a_MsnSjToRift4, "Fourth rift route") Or Not Msn_SjRift(3) Then Return Msn_SjEnded()
    EndIf
    If Msn_Step(5, "Shiro's Constructs") Then
        ; Shield down: cinematic, then the Constructs, fought to the end
        $g_s_MsnFightTick = ""
        If Not $g_b_MsnSjShieldDown Then Sleep(2000)
        If Game_GetGameInfo("IsCinematic") Then Msn_MissionSkipCinematic()
        If Not Msn_SjConstructs() Then Return Msn_SjEnded()
        If Not Msn_MissionAwaitEnd($MSN_SJ_MAP, 60000) Then Return Msn_SjEnded()
    EndIf
    Return True
EndFunc

; A stopped walk/fight: fine if the mission ended
Func Msn_SjEnded()
    Return Map_GetMapID() <> $MSN_SJ_MAP Or Not Map_GetInstanceInfo("IsExplorable")
EndFunc

Func Msn_SjWalk(Const ByRef $a_a_Path, $a_s_Name)
    If $g_b_MsnSjShieldDown Then Return True
    Return Msn_MissionWalk($a_a_Path, 0, UBound($a_a_Path) - 1, $a_s_Name)
EndFunc

; Fight tick before the Constructs: from the west rift's leg on, a cinematic is the shield coming down and the fight is
; given up; before that it's skipped.
Func Msn_SjFightTick()
    ; (one the walk skipped between fights on the west rift's leg counts too)
    If $g_i_MsnSjLeg >= 4 And $g_i_MsnCinematics > $g_i_MsnSjCinAtLeg4 And Not $g_b_MsnSjShieldDown Then
        Msn_Log("The shield's down — on to Shiro's Constructs.")
        $g_b_MsnSjShieldDown = True
    EndIf
    If $g_b_MsnSjShieldDown Then
        $g_b_MsnFightGaveUp = True
        Return True
    EndIf
    If Not Game_GetGameInfo("IsCinematic") Then Return False
    Msn_MissionSkipCinematic()
    If $g_i_MsnSjLeg >= 4 Then
        Msn_Log("The shield's down — on to Shiro's Constructs.")
        $g_b_MsnSjShieldDown = True
        $g_b_MsnFightGaveUp = True
    EndIf
    Return True
EndFunc

; Shiro's Constructs: every foe near him but Shiro, till the mission ends. False if dead, stopped or timed out.
Func Msn_SjConstructs()
    Msn_Log("Shiro's Constructs.")
    $g_s_MsnMAt = "Shiro's Constructs"
    ; Heroes were left flagged at the last rift: unflag, into the middle, flag Wide round it
    Msn_FormHold(False)
    $g_s_MsnFormShape = "Wide"
    Local $l_h_Go = TimerInit()
    While Agent_GetDistanceToXY($MSN_SJ_MIDDLE_X, $MSN_SJ_MIDDLE_Y) > 250 And TimerDiff($l_h_Go) < 30000
        If Msn_ShouldStop() Or Msn_MissionDown() Or Msn_SjEnded() Then ExitLoop
        If Game_GetGameInfo("IsCinematic") Then Msn_MissionSkipCinematic()
        Move($MSN_SJ_MIDDLE_X, $MSN_SJ_MIDDLE_Y, 0)
        Sleep(300)
    WEnd
    If $g_b_MsnFormations Then
        Msn_FormSet($MSN_SJ_SHIRO_X, $MSN_SJ_SHIRO_Y, 4, $MSN_SJ_MIDDLE_X, $MSN_SJ_MIDDLE_Y)
        Msn_FormHold(True)
    EndIf
    Local $l_h_Fight = TimerInit()
    While TimerDiff($l_h_Fight) < $MSN_SJ_CONSTRUCT_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_SjEnded() Then Return True
            ; The shield's cinematic can come 20+ s after the last rift: skip it, it's not the mission ending
        If Game_GetGameInfo("IsCinematic") Then
            Msn_MissionSkipCinematic()
            ContinueLoop
        EndIf
        Local $l_a_Targets = Msn_SjConstructIds()
        If UBound($l_a_Targets) = 0 Then
            Sleep(500) ; not up yet, or the mission's ending
            ContinueLoop
        EndIf
        Local $l_i_Nearest = Msn_HpLiving($l_a_Targets, Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), 6000)
        If $l_i_Nearest <> 0 And Agent_GetDistance($l_i_Nearest) > $MSN_M_FIGHT_RANGE - 100 Then
            Move(Agent_GetAgentInfo($l_i_Nearest, "X"), Agent_GetAgentInfo($l_i_Nearest, "Y"), 0)
            Sleep(250)
            ContinueLoop
        EndIf
        If $g_b_MsnFormations Then Msn_FormFight($MSN_M_FIGHT_RANGE)
        Msn_HpFightOnly($l_a_Targets)
    WEnd
    Msn_Log("Shiro's Constructs still not all dead after " & Round($MSN_SJ_CONSTRUCT_MS / 60000) & " min.")
    Return False
EndFunc

; The npc ids of the living foes near Shiro, Shiro left out
Func Msn_SjConstructIds()
    Local $l_a_Ids[0]
    Local $l_a_Agents = Agent_GetAgentArray(0xDB)
    If Not IsArray($l_a_Agents) Then Return $l_a_Ids
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Not EnemyFilter($l_a_Agents[$l_i_Idx]) Then ContinueLoop
        Local $l_i_Npc = Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "PlayerNumber")
        If _ArraySearch($g_a_MsnSjShiro, $l_i_Npc) >= 0 Or _ArraySearch($l_a_Ids, $l_i_Npc) >= 0 Then ContinueLoop
        If ComputeDistance($MSN_SJ_SHIRO_X, $MSN_SJ_SHIRO_Y, Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "X"), Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Y")) > $MSN_SJ_CONSTRUCT_RANGE Then ContinueLoop
        _ArrayAdd($l_a_Ids, $l_i_Npc)
    Next
    Return $l_a_Ids
EndFunc

; One rift and its guards: step in only with nothing in range, so they come a few at a time. True once down.
Func Msn_SjRift($a_i_Rift)
    Local $l_s_Name = $g_a_MsnSjRifts[$a_i_Rift][0]
    Local $l_f_X = $g_a_MsnSjRifts[$a_i_Rift][1], $l_f_Y = $g_a_MsnSjRifts[$a_i_Rift][2]
    Msn_Log("The " & $l_s_Name & " spirit rift.")
    $g_s_MsnMAt = "the " & $l_s_Name & " spirit rift"
    Local $l_h_Rift = TimerInit()
    While TimerDiff($l_h_Rift) < $MSN_SJ_RIFT_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Or Msn_SjEnded() Then Return False
        If $g_b_MsnSjShieldDown Then Return True
        If Game_GetGameInfo("IsCinematic") Then
            Msn_MissionSkipCinematic()
            If $a_i_Rift = 3 Then $g_b_MsnSjShieldDown = True
            ContinueLoop
        EndIf
        If GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
            ContinueLoop
        EndIf
        Local $l_i_Rift = Msn_HpLiving($g_a_MsnSjRift, $l_f_X, $l_f_Y, $MSN_SJ_RIFT_RANGE)
        If $l_i_Rift = 0 And Agent_GetDistanceToXY($l_f_X, $l_f_Y) < 1500 Then
            Msn_Log("The " & $l_s_Name & " spirit rift is down (" & Round(TimerDiff($l_h_Rift) / 1000) & " s).")
            Return True
        EndIf
        Local $l_f_DX = $l_f_X - Agent_GetAgentInfo(-2, "X"), $l_f_DY = $l_f_Y - Agent_GetAgentInfo(-2, "Y")
        Local $l_f_Len = Sqrt($l_f_DX ^ 2 + $l_f_DY ^ 2)
        If $l_f_Len > 400 Then
            Move(Agent_GetAgentInfo(-2, "X") + $l_f_DX / $l_f_Len * 400, Agent_GetAgentInfo(-2, "Y") + $l_f_DY / $l_f_Len * 400, 0)
        Else
            Move($l_f_X, $l_f_Y, 0)
        EndIf
        Sleep(750)
    WEnd
    Msn_Log("The " & $l_s_Name & " spirit rift still isn't down after " & Round($MSN_SJ_RIFT_MS / 60000) & " min.")
    Return False
EndFunc
