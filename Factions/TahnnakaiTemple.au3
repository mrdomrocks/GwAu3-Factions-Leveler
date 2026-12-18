#include-once

; Tahnnakai Temple (Zaishen Mission 964). No bonus (rewards by time); Togo and Mhenlo must survive.
; - Map 217 for outpost and mission (told apart by being explorable).
; - Free eight souls (Bound bosses) in the fixed gate order: Kitah, Naku, Teinai, Karei, Jaizhanju, Zojun, Kaolai,
;   then Vizu in the centre (4539, -9440). The eighth counts only once every foe in the centre is dead.
; - Togo and Mhenlo wait north of the start, then follow us.
; The way is the recorded path; boss spots are where each died.

Global Const $MSN_TT_MAP = 217 ; outpost and mission
Global Const $MSN_TT_ATTEMPTS = 2
Global Const $MSN_TT_TOGO = 3168, $MSN_TT_MHENLO = 3172 ; npc ids
Global Const $MSN_TT_FAR = 1200 ; an escort this far behind is waited for
Global Const $MSN_TT_CLOSE = 600 ; till this near (and must have been this near once first)
Global Const $MSN_TT_WAIT_MS = 60000
Global Const $MSN_TT_BOSS_NEAR = 1500 ; a waypoint this near a boss's spot: go for him there
Global Const $MSN_TT_BOSS_MS = 6 * 60000
Global Const $MSN_TT_CENTRE_X = 4000, $MSN_TT_CENTRE_Y = -9600, $MSN_TT_CENTRE_R = 2000 ; where the last fights are
Global Const $MSN_TT_CENTRE_MS = 5 * 60000
; The centre is too hard to walk into: its foes are pulled out one at a time to the heroes held at waypoint 112, the
; last on the plaza before the bridge, 1100 from the centre. Waypoint 110 (2300 off) was too far for pulls to come.
Global Const $MSN_TT_HOLD_IDX = 111
Global Const $MSN_TT_REAR = 500 ; we (and Togo, Mhenlo) stand this far behind the heroes
Global Const $MSN_TT_PULL_STEP = 100 ; pulling hero's flag step toward the foe
Global Const $MSN_TT_PULL_PAUSE = 700 ; ms between steps
Global Const $MSN_TT_PULL_NEAR = 500 ; hero this near with no reaction: foe won't come (e.g. a spirit), skip it
Global Const $MSN_TT_PULLS_MS = 20 * 60000 ; give up pulling after this long
Global Const $MSN_TT_PULL_FEW = 4 ; this few left (no spirits/skipped model) with nothing else in aggro range: engage instead of pulling
Global Const $MSN_TT_VIZU = 4133
; Every fight: heroes flagged facing the foes, us behind with Togo and Mhenlo; kill order Monks, Elementalists,
; Temple Guardians
Global Const $MSN_TT_BEHIND = 100 ; behind the rearmost hero (550 was too far)
Global Const $MSN_TT_BEHIND_LEASH = 300 ; fight leash from our spot
Global Const $g_a_MsnTtFirst[3] = [3898, 3891, 4221] ; Afflicted Monk, Afflicted Elementalist, Temple Guardian
Global Const $g_a_MsnTtFirstProf[3] = [3, 6, 0] ; or that primary (Monk, Elementalist)
Global $g_i_MsnTtTier = 3 ; which tier the current fight targets first (0-2; 3 none)
Global $g_h_MsnTtTick = 0
Global $g_b_MsnTtOwnForm = False ; heroes flagged by our fight (not a pull's hold)
Global $g_f_MsnTtBehindX = 0, $g_f_MsnTtBehindY = 0
Global Const $g_a_MsnTtSpirits[4] = [4269, 4271, 4277, 4289] ; never pulled: they don't come, the hero walks in after them
; Kaolai's corridor: pulled a foe at a time like the centre, heroes held Narrow at waypoint 96 (~2500 from him;
; fighting from ~1500 wiped the party in HM).
Global Const $MSN_TT_DEAD_FAR = 1000 ; a dead hero further than this is gone back for
Global Const $MSN_TT_DEAD_MS = 45000 ; longest by it
Global Const $MSN_TT_DEAD_EVERY_MS = 120000
Global $g_h_MsnTtDead = 0
; Jaizhanju's hall has two groups, NE (11000, -4400) and S (9900, -6500); walking in pulls both. Held at the top of
; the stairs (waypoint 71) instead and pulled from there like Kaolai's corridor.
Global Const $MSN_TT_JAI = 4 ; row in $g_a_MsnTtBosses
Global Const $MSN_TT_JAI_IDX = 71
Global Const $MSN_TT_JAI_X = 10200, $MSN_TT_JAI_Y = -5400, $MSN_TT_JAI_R = 1800
; Dead heroes with no fight on: wait for a res before moving on, but not within $MSN_TT_RAISE_EVERY_MS of a wait
; that timed out (nobody left to res).
Global Const $MSN_TT_RAISE_MS = 45000
Global Const $MSN_TT_RAISE_EVERY_MS = 120000
Global $g_h_MsnTtRaise = 0
Global Const $MSN_TT_KAOLAI = 6 ; row in $g_a_MsnTtBosses
Global Const $MSN_TT_KAOLAI_IDX = 95
Global Const $MSN_TT_KAOLAI_R = 1500
; [model, x, y, name]; Vizu last
Global Const $g_a_MsnTtBosses[8][4] = [[4134, -4822, -2474, "Bound Kitah"], [4135, -1790, -5493, "Bound Naku"], _
        [4136, 1679, -2232, "Bound Teinai"], [4137, 7569, -984, "Bound Karei"], [4138, 10355, -4636, "Bound Jaizhanju"], _
        [4139, 9952, -9262, "Bound Zojun"], [4140, 8263, -15708, "Bound Kaolai"], [4133, 4539, -9440, "Bound Vizu"]]
Global $g_a_MsnTtKilled[8]
Global $g_b_MsnTtTogoJoined = False, $g_b_MsnTtMhenloJoined = False

; From the start past the eight souls
Global Const $g_a_MsnTtWalk[114][2] = [ _
        [-7045, -6944], [-7070, -6478], [-7068, -6016], [-7094, -5558], [-7153, -5099], [-7206, -4642], _
        [-7314, -4200], [-7359, -3744], [-7247, -3278], [-7070, -2851], [-6792, -2477], [-6345, -2373], _
        [-5931, -2157], [-5462, -2082], [-5065, -2295], [-4748, -2670], [-4347, -2878], [-3955, -3130], _
        [-3623, -3481], [-3311, -3833], [-3046, -4239], [-2801, -4598], [-2354, -4661], [-2014, -4358], _
        [-1528, -4366], [-1097, -4520], [-681, -4713], [-265, -4910], [119, -5166], [586, -5179], [970, -4893], _
        [1314, -4543], [1597, -4184], [1905, -3823], [2090, -3378], [1918, -2960], [1709, -2546], [1692, -2079], _
        [1974, -1717], [2400, -1545], [2873, -1529], [3282, -1770], [3685, -2013], [4127, -2100], [4585, -2026], _
        [5037, -1934], [5495, -1965], [5973, -2013], [6008, -1530], [6038, -1069], [6057, -610], [6355, -955], _
        [6360, -1407], [6385, -1865], [6415, -2327], [6428, -2786], [6431, -3249], [6404, -3734], [6172, -4130], _
        [5938, -4529], [5707, -4923], [5474, -5321], [5550, -5779], [5824, -6163], [6174, -6473], [6633, -6416], _
        [7058, -6225], [7459, -5991], [7867, -5762], [8281, -5523], [8746, -5420], [9141, -5171], [9563, -5006], _
        [10010, -4868], [10438, -4658], [10325, -5133], [10131, -5551], [9949, -5966], [9894, -6426], [9865, -6900], _
        [9867, -7357], [9885, -7844], [9980, -8318], [10070, -8771], [9832, -9159], [9701, -9598], [9729, -10083], _
        [9829, -10562], [10148, -10888], [10574, -11074], [10681, -11522], [10504, -11974], [10319, -12387], _
        [10097, -12788], [9865, -13188], [9604, -13565], [9346, -13983], [9080, -14391], [8845, -14803], _
        [8483, -15064], [8020, -14815], [7605, -14488], [7387, -14037], [7069, -13646], [6729, -13277], _
        [6326, -12955], [5996, -12570], [5662, -12193], [5701, -11668], [5687, -11164], [5668, -10664], _
        [5547, -10169], [5054, -9981], [4846, -9524]]

; True once the mission is completed (out of its attempts or stopped: False)
Func Msn_RunTahnnakaiTemple()
    If Not Msn_TravelInto($MSN_TT_MAP, "Tahnnakai Temple") Then Return False
    If Not Msn_SetMissionMode() Then Return False

    For $l_i_Attempt = 1 To Msn_Attempts($MSN_TT_ATTEMPTS)
        Msn_NowAttempt($l_i_Attempt, Msn_Attempts($MSN_TT_ATTEMPTS))
        If Msn_ShouldStop() Then Return False
        Msn_Log("Entering Tahnnakai Temple (go " & $l_i_Attempt & " of " & Msn_Attempts($MSN_TT_ATTEMPTS) & ").")
        Msn_Log("Waiting 3 s for the outpost to settle.")
        Sleep(3000)
        If Not Msn_EnterMission() Then
            Msn_Log("Didn't get into the mission.")
            Return False
        EndIf
        Sleep(2000)
        If Msn_TtMission() Then Return True
        If Msn_ShouldStop() Then Return False
        Msn_LeaveMission($MSN_TT_MAP)
    Next
    Return False
EndFunc

; The mission itself. True once it's ended (off the map).
Func Msn_TtMission()
    Msn_MissionStart()
    $g_b_MsnFormations = True ; Afflicted burst on death: heroes kept apart
    For $l_i_Boss = 0 To UBound($g_a_MsnTtKilled) - 1
        $g_a_MsnTtKilled[$l_i_Boss] = False
    Next
    $g_b_MsnTtTogoJoined = False
    $g_b_MsnTtMhenloJoined = False
    $g_b_MsnTtOwnForm = False
    $g_h_MsnTtDead = 0
    $g_h_MsnTtRaise = 0
    $g_s_MsnFightHook = "Msn_TtFight"
    $g_s_MsnFightTick = "Msn_TtFightTick"
    $g_b_MsnFormFollow = False ; our own fight keeps us behind the heroes
    Local $l_b_Done = Msn_TtSteps()
    $g_b_MsnFormFollow = True
    $g_s_MsnFightHook = ""
    $g_s_MsnFightTick = ""
    $g_i_MsnLeashR = 0
    $g_s_MsnFormShape = ""
    Local $l_a_None[0]
    $g_a_MsnPriorityModels = $l_a_None
    $g_b_Vanquisher_TransitOnly = False
    If Not $l_b_Done Then
        If Msn_PartyWiped() Then
            Msn_Log("The party died — the mission failed.")
        ElseIf Map_GetMapID() = $MSN_TT_MAP And Map_GetInstanceInfo("IsOutpost") Then
            Msn_Log("Back in the outpost — Togo or Mhenlo died, or the mission failed.")
        EndIf
    EndIf
    Return $l_b_Done
EndFunc

Func Msn_TtSteps()
    Msn_Log("To Togo and Mhenlo, then on to free the eight souls.")
    ; Round the temple to the holds for Jaizhanju's hall and Kaolai's corridor (pulled from there), then to the hold
    ; outside the centre
    If Not Msn_MissionWalk($g_a_MsnTtWalk, 0, $MSN_TT_JAI_IDX, "Temple route", $MSN_M_FIGHT_RANGE, "Msn_TtAtPoint") Then Return Msn_TtDone()
    If Not $g_a_MsnTtKilled[$MSN_TT_JAI] Then
        Msn_FormHold(True)
        Local $l_b_Hall = Msn_TtPullArea($MSN_TT_JAI_IDX, $MSN_TT_JAI_X, $MSN_TT_JAI_Y, $MSN_TT_JAI_R, "Jaizhanju's hall", 0)
        Msn_FormHold(False)
        If Not $l_b_Hall Then Return Msn_TtDone()
    EndIf
    If Not Msn_MissionWalk($g_a_MsnTtWalk, $MSN_TT_JAI_IDX, $MSN_TT_KAOLAI_IDX, "Temple route", $MSN_M_FIGHT_RANGE, "Msn_TtAtPoint") Then Return Msn_TtDone()
    If Not $g_a_MsnTtKilled[$MSN_TT_KAOLAI] Then
        $g_s_MsnFormShape = "Narrow" ; the corridor
        Msn_FormHold(True)
        Local $l_b_Corridor = Msn_TtPullArea($MSN_TT_KAOLAI_IDX, $g_a_MsnTtBosses[$MSN_TT_KAOLAI][1], $g_a_MsnTtBosses[$MSN_TT_KAOLAI][2], _
                $MSN_TT_KAOLAI_R, "Kaolai's corridor", 0, True)
        Msn_FormHold(False)
        $g_s_MsnFormShape = ""
        If Not $l_b_Corridor Then Return Msn_TtDone()
    EndIf
    If Not Msn_MissionWalk($g_a_MsnTtWalk, $MSN_TT_KAOLAI_IDX, $MSN_TT_HOLD_IDX, "Temple route", $MSN_M_FIGHT_RANGE, "Msn_TtAtPoint") Then Return Msn_TtDone()
    ; Any of the seven the way didn't pass close enough to
    For $l_i_Boss = 0 To UBound($g_a_MsnTtBosses) - 2
        If $g_a_MsnTtKilled[$l_i_Boss] Then ContinueLoop
        $g_a_MsnTtKilled[$l_i_Boss] = True
        If Not Msn_TtKill($l_i_Boss) Then Return Msn_TtDone()
    Next
    ; Centre: pull it out, then Vizu, then hunt down the rest
    Msn_FormHold(True)
    Local $l_b_Pulled = Msn_TtPullArea($MSN_TT_HOLD_IDX, $MSN_TT_CENTRE_X, $MSN_TT_CENTRE_Y, $MSN_TT_CENTRE_R, "the centre", $MSN_TT_VIZU)
    Msn_FormHold(False)
    If Not $l_b_Pulled Then Return Msn_TtDone()
    $g_a_MsnTtKilled[UBound($g_a_MsnTtBosses) - 1] = True
    If Not Msn_TtKill(UBound($g_a_MsnTtBosses) - 1) Then Return Msn_TtDone()
    Msn_TtClearCentre()
    Msn_MissionAwaitEnd($MSN_TT_MAP, 60000)
    Return Msn_TtDone()
EndFunc

; Pulls an area's foes (centre, Kaolai's corridor) one at a time to the heroes held at waypoint $a_i_Idx. We stand
; $MSN_TT_REAR back along the way (not straight back: that's a wall at the centre) with Togo and Mhenlo, who die
; easily. The last hero pulls, the rest fight what comes. Non-comers (spirits, model $a_i_Skip = Vizu) are left.
; $a_b_Left: puller goes up the left side (Msn_TtPull). False if we died or were stopped.
Func Msn_TtPullArea($a_i_Idx, $a_f_AreaX, $a_f_AreaY, $a_f_AreaR, $a_s_Where, $a_i_Skip, $a_b_Left = False)
    Local $l_f_HoldX = $g_a_MsnTtWalk[$a_i_Idx][0], $l_f_HoldY = $g_a_MsnTtWalk[$a_i_Idx][1]
    Local $l_a_Rear = Msn_TtRouteBack($a_i_Idx, $MSN_TT_REAR)
    Local $l_f_RearX = $l_a_Rear[0], $l_f_RearY = $l_a_Rear[1]
    Local $l_i_Puller = Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
    If $l_i_Puller > 7 Then $l_i_Puller = 7
    If $l_i_Puller < 1 Then
        Msn_Log("No heroes to pull with — going on into " & $a_s_Where & ".")
        Return True
    EndIf
    Msn_Log("Outside " & $a_s_Where & " — the heroes held there, us behind them with Togo and Mhenlo; hero " & $l_i_Puller & _
            " pulls its foes out one at a time.")
    $g_s_MsnMAt = $a_s_Where
    $g_b_MsnTtOwnForm = False
    Msn_FormSet($a_f_AreaX, $a_f_AreaY, Msn_FoesNear($a_f_AreaX, $a_f_AreaY, $a_f_AreaR), $l_f_HoldX, $l_f_HoldY)
    Msn_TtBackTo($l_f_RearX, $l_f_RearY)
    ; Fights stay back here with Togo and Mhenlo
    $g_f_MsnLeashX = $l_f_RearX
    $g_f_MsnLeashY = $l_f_RearY
    $g_i_MsnLeashR = $MSN_TT_BEHIND_LEASH
    Local $l_a_Left[0], $l_h_Wait = TimerInit(), $l_i_Pulls = 0, $l_b_Ok = True
    While TimerDiff($l_h_Wait) < $MSN_TT_PULLS_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Or Map_GetMapID() <> $MSN_TT_MAP Or Not Map_GetInstanceInfo("IsExplorable") Then
            $l_b_Ok = False
            ExitLoop
        EndIf
        ; Whatever came: fought from behind the heroes
        If Msn_FoesNear($l_f_HoldX, $l_f_HoldY, $MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight($l_f_RearX, $l_f_RearY)
            ContinueLoop
        EndIf
        If Agent_GetDistanceToXY($l_f_RearX, $l_f_RearY) > 200 Then
            ; Not back in 10 s: stay put (never run at a wall)
            If Not Msn_TtBackTo($l_f_RearX, $l_f_RearY) Then
                Msn_Log("Can't get back behind the heroes — standing here instead.")
                $l_f_RearX = Agent_GetAgentInfo(-2, "X")
                $l_f_RearY = Agent_GetAgentInfo(-2, "Y")
                $g_f_MsnLeashX = $l_f_RearX
                $g_f_MsnLeashY = $l_f_RearY
            EndIf
            ContinueLoop
        EndIf
        ; A hero left dead back the way: go back, then reset the line
        If Msn_TtFetchDead() Then
            Msn_FormHold(True)
            Msn_FormSet($a_f_AreaX, $a_f_AreaY, Msn_FoesNear($a_f_AreaX, $a_f_AreaY, $a_f_AreaR), $l_f_HoldX, $l_f_HoldY)
            Msn_TtBackTo($l_f_RearX, $l_f_RearY)
            $g_f_MsnLeashX = $l_f_RearX
            $g_f_MsnLeashY = $l_f_RearY
            $g_i_MsnLeashR = $MSN_TT_BEHIND_LEASH
            ContinueLoop
        EndIf
        ; Consets back on; a res scroll if half the party's down with nobody to raise (Msn_ResScroll)
        Msn_MissionConsumables()
        ; Dead heroes up again before the next pull
        If Not Msn_TtWaitRaised($a_s_Where) Then
            $l_b_Ok = False
            ExitLoop
        EndIf
        If Msn_FoesNear($l_f_HoldX, $l_f_HoldY, $MSN_M_FIGHT_RANGE) > 0 Then ContinueLoop
        ; Down to the last few (<= $MSN_TT_PULL_FEW, nothing else in aggro range): engage, don't pull (far ones made the
        ; puller creep for minutes)
        Local $l_i_Few = Msn_TtAreaLeft($a_f_AreaX, $a_f_AreaY, $a_f_AreaR, $a_i_Skip)
        If $l_i_Few > 0 And $l_i_Few <= $MSN_TT_PULL_FEW And Msn_TtAreaAlone($a_f_AreaX, $a_f_AreaY, $a_f_AreaR, $a_i_Skip) Then
            Msn_Log("Only " & $l_i_Few & " left in " & $a_s_Where & ", nothing else in aggro range of them — going in instead of pulling (" & $l_i_Pulls & " pulls, " & _
                    Round(TimerDiff($l_h_Wait) / 60000, 1) & " min).")
            ExitLoop
        EndIf
        Local $l_i_Foe = Msn_TtPullTarget($l_f_HoldX, $l_f_HoldY, $a_f_AreaX, $a_f_AreaY, $a_f_AreaR, $a_i_Skip, $l_a_Left)
        If $l_i_Foe = 0 Then
            Msn_Log("Nothing more to pull from " & $a_s_Where & " (" & $l_i_Pulls & " pulls, " & Round(TimerDiff($l_h_Wait) / 60000, 1) & " min).")
            ExitLoop
        EndIf
        ; Puller: the last hero alive (a dead hero 7 stalled the pulls)
        $l_i_Puller = Msn_TtPuller()
        If $l_i_Puller = 0 Then
            Msn_Log("No hero standing to pull with — going on into " & $a_s_Where & ".")
            ExitLoop
        EndIf
        ; Energy and health back between pulls
        Sleep(3000)
        $l_i_Pulls += 1
        If Not Msn_TtPull($l_i_Puller, $l_i_Foe, $l_f_HoldX, $l_f_HoldY, $a_b_Left) Then _ArrayAdd($l_a_Left, $l_i_Foe)
    WEnd
    If $l_b_Ok And TimerDiff($l_h_Wait) >= $MSN_TT_PULLS_MS Then Msn_Log("Still pulling from " & $a_s_Where & " after " & Round($MSN_TT_PULLS_MS / 60000) & " min — going in.")
    $g_i_MsnLeashR = 0
    Return $l_b_Ok
EndFunc

; The point $a_f_Dist back along the way from waypoint $a_i_Idx ([x, y])
Func Msn_TtRouteBack($a_i_Idx, $a_f_Dist)
    Local $l_a_At[2] = [$g_a_MsnTtWalk[$a_i_Idx][0], $g_a_MsnTtWalk[$a_i_Idx][1]]
    Local $l_f_Left = $a_f_Dist
    For $l_i_Idx = $a_i_Idx - 1 To 0 Step -1
        Local $l_f_Leg = ComputeDistance($l_a_At[0], $l_a_At[1], $g_a_MsnTtWalk[$l_i_Idx][0], $g_a_MsnTtWalk[$l_i_Idx][1])
        If $l_f_Leg >= $l_f_Left Then
            $l_a_At[0] += ($g_a_MsnTtWalk[$l_i_Idx][0] - $l_a_At[0]) * $l_f_Left / $l_f_Leg
            $l_a_At[1] += ($g_a_MsnTtWalk[$l_i_Idx][1] - $l_a_At[1]) * $l_f_Left / $l_f_Leg
            ExitLoop
        EndIf
        $l_f_Left -= $l_f_Leg
        $l_a_At[0] = $g_a_MsnTtWalk[$l_i_Idx][0]
        $l_a_At[1] = $g_a_MsnTtWalk[$l_i_Idx][1]
    Next
    Return $l_a_At
EndFunc

; Hero $a_i_Hero flagged toward the foe step by step till it reacts or the hero's hit, then flagged back. Reacting =
; attacking, casting, or 200 nearer the hold ($a_f_HoldX, $a_f_HoldY) (just moving isn't: patrols). False if the
; foe didn't react with the hero $MSN_TT_PULL_NEAR from it. $a_b_Left: steps hug the left of the way (Msn_TtLeftOf).
Func Msn_TtPull($a_i_Hero, $a_i_Foe, $a_f_HoldX, $a_f_HoldY, $a_b_Left = False)
    Local $l_i_Agent = Party_GetMyPartyHeroInfo($a_i_Hero, "AgentID")
    Local $l_f_HomeX = $g_a_MsnFormSpots[$a_i_Hero - 1][0], $l_f_HomeY = $g_a_MsnFormSpots[$a_i_Hero - 1][1]
    If $l_i_Agent = 0 Or Agent_GetAgentInfo($l_i_Agent, "IsDead") Then
        Msn_Log("The pulling hero is down — waiting.")
        Sleep(5000)
        Return True
    EndIf
    Msn_Log("Hero " & $a_i_Hero & " pulling a " & Agent_GetAgentInfo($a_i_Foe, "Name") & ", " & _
            Round(ComputeDistance($l_f_HomeX, $l_f_HomeY, Agent_GetAgentInfo($a_i_Foe, "X"), Agent_GetAgentInfo($a_i_Foe, "Y"))) & " from the heroes.")
    Local $l_f_Hp = Agent_GetAgentInfo($l_i_Agent, "HP"), $l_h_Creep = TimerInit(), $l_b_Came = False, $l_b_Reacted = False
    Local $l_f_FlagX = Agent_GetAgentInfo($l_i_Agent, "X"), $l_f_FlagY = Agent_GetAgentInfo($l_i_Agent, "Y")
    Local $l_f_Was = ComputeDistance($a_f_HoldX, $a_f_HoldY, Agent_GetAgentInfo($a_i_Foe, "X"), Agent_GetAgentInfo($a_i_Foe, "Y"))
    ; Flag follows the walkable way, not straight: straight stuck the hero on the wall at Kaolai's bend
    Local $l_a_Way = Msn_TtWayTo($l_f_FlagX, $l_f_FlagY, Agent_GetAgentInfo($a_i_Foe, "X"), Agent_GetAgentInfo($a_i_Foe, "Y"))
    Local $l_f_Along = 0
    While TimerDiff($l_h_Creep) < 90000
        If Msn_ShouldStop() Or Msn_MissionDown() Or Agent_GetAgentInfo($a_i_Foe, "IsDead") Or Agent_GetAgentInfo($l_i_Agent, "IsDead") Then
            $l_b_Came = True
            ExitLoop
        EndIf
        Local $l_f_Now = ComputeDistance($a_f_HoldX, $a_f_HoldY, Agent_GetAgentInfo($a_i_Foe, "X"), Agent_GetAgentInfo($a_i_Foe, "Y"))
        If Agent_GetAgentInfo($a_i_Foe, "IsAttacking") Or Agent_GetAgentInfo($a_i_Foe, "IsCasting") Or $l_f_Now < $l_f_Was - 200 _
                Or Agent_GetAgentInfo($l_i_Agent, "HP") < $l_f_Hp - 0.05 Or Msn_TtPullerFought($l_i_Agent) Then
            Msn_Log("It's coming — hero " & $a_i_Hero & " back to the others.")
            $l_b_Came = True
            $l_b_Reacted = True
            ExitLoop
        EndIf
        Local $l_f_FX = Agent_GetAgentInfo($a_i_Foe, "X"), $l_f_FY = Agent_GetAgentInfo($a_i_Foe, "Y")
        Local $l_f_Dist = ComputeDistance($l_f_FlagX, $l_f_FlagY, $l_f_FX, $l_f_FY)
        If $l_f_Dist <= $MSN_TT_PULL_NEAR Then
            Msn_Log("It isn't coming — leaving it for later.")
            ExitLoop
        EndIf
        ; Next step once the hero's caught up
        If ComputeDistance(Agent_GetAgentInfo($l_i_Agent, "X"), Agent_GetAgentInfo($l_i_Agent, "Y"), $l_f_FlagX, $l_f_FlagY) < 80 Then
            $l_f_Along += $MSN_TT_PULL_STEP
            Local $l_a_At = Msn_TtAlong($l_a_Way, $l_f_Along)
            If $a_b_Left Then $l_a_At = Msn_TtLeftOf($l_a_Way, $l_f_Along, $l_a_At, $l_f_FlagX, $l_f_FlagY)
            $l_f_FlagX = $l_a_At[0]
            $l_f_FlagY = $l_a_At[1]
            Party_CommandHero($a_i_Hero, $l_f_FlagX, $l_f_FlagY)
        EndIf
        Sleep($MSN_TT_PULL_PAUSE)
    WEnd
    Party_CommandHero($a_i_Hero, $l_f_HomeX, $l_f_HomeY)
    ; It must actually come: Bound Kaolai casts at his spirits in place and would count as reacting forever
    If $l_b_Reacted And Not Msn_TtComes($a_i_Foe, $a_f_HoldX, $a_f_HoldY, $l_f_Was) Then
        Msn_Log("It didn't come after all — leaving it for later.")
        Return False
    EndIf
    Return $l_b_Came
EndFunc

; Any foe near the puller attacking or casting: a different foe went for it
Global Const $MSN_TT_PULLER_NEAR = 1000
Func Msn_TtPullerFought($a_i_Puller)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return False
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Not EnemyFilter($l_a_Agents[$l_i_Idx]) Then ContinueLoop
        If Agent_GetDistance($l_a_Agents[$l_i_Idx], $a_i_Puller) > $MSN_TT_PULLER_NEAR Then ContinueLoop
        If Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "IsAttacking") Or Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "IsCasting") Then Return True
    Next
    Return False
EndFunc

; After a pull: True once the foe's dead, fighting the heroes, or $MSN_TT_COME_BY nearer the hold than $a_f_Was
; within $MSN_TT_COME_MS; False if it stayed put
Global Const $MSN_TT_COME_MS = 10000
Global Const $MSN_TT_COME_BY = 300
Func Msn_TtComes($a_i_Foe, $a_f_HoldX, $a_f_HoldY, $a_f_Was)
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < $MSN_TT_COME_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Or Agent_GetAgentInfo($a_i_Foe, "IsDead") Then Return True
        If ComputeDistance($a_f_HoldX, $a_f_HoldY, Agent_GetAgentInfo($a_i_Foe, "X"), Agent_GetAgentInfo($a_i_Foe, "Y")) < $a_f_Was - $MSN_TT_COME_BY Then Return True
        If Msn_FoesNear($a_f_HoldX, $a_f_HoldY, $MSN_M_FIGHT_RANGE) > 0 Then Return True
        Sleep(500)
    WEnd
    Return False
EndFunc

; Walkable way from (x, y) to the foe ([n][2], start included) via Pathfinder; straight if none
Func Msn_TtWayTo($a_f_X, $a_f_Y, $a_f_ToX, $a_f_ToY)
    Local $l_a_Straight[2][2] = [[$a_f_X, $a_f_Y], [$a_f_ToX, $a_f_ToY]]
    If Not _Vanquisher_PathfinderReady() Then Return $l_a_Straight
    Local $l_a_Path = _Vanquisher_FindWalkPath($a_f_ToX, $a_f_ToY, -1, $a_f_X, $a_f_Y, True)
    If @error Or Not IsArray($l_a_Path) Or UBound($l_a_Path) = 0 Then Return $l_a_Straight
    Local $l_a_Way[UBound($l_a_Path) + 1][2]
    $l_a_Way[0][0] = $a_f_X
    $l_a_Way[0][1] = $a_f_Y
    For $l_i_Idx = 0 To UBound($l_a_Path) - 1
        $l_a_Way[$l_i_Idx + 1][0] = $l_a_Path[$l_i_Idx][0]
        $l_a_Way[$l_i_Idx + 1][1] = $l_a_Path[$l_i_Idx][1]
    Next
    Return $l_a_Way
EndFunc

; The point $a_a_At ($a_f_Dist along the way) shifted to its left as far as $g_a_MsnTtLeftBy allows with a
; near-straight way from the last flag ($a_f_FromX, $a_f_FromY); else unchanged. In Kaolai's corridor the way hugs
; the inside of the bend, where the puller stuck.
Global Const $g_a_MsnTtLeftBy[4] = [400, 300, 200, 100]
Func Msn_TtLeftOf(Const ByRef $a_a_Way, $a_f_Dist, $a_a_At, $a_f_FromX, $a_f_FromY)
    Local $l_a_Ahead = Msn_TtAlong($a_a_Way, $a_f_Dist + 150)
    Local $l_f_DX = $l_a_Ahead[0] - $a_a_At[0], $l_f_DY = $l_a_Ahead[1] - $a_a_At[1]
    Local $l_f_Len = Sqrt($l_f_DX ^ 2 + $l_f_DY ^ 2)
    If $l_f_Len < 1 Or Not _Vanquisher_PathfinderReady() Then Return $a_a_At
    ; Left of facing (dx, dy), with y north: (-dy, dx)
    Local $l_f_LX = -$l_f_DY / $l_f_Len, $l_f_LY = $l_f_DX / $l_f_Len
    For $l_i_Try = 0 To UBound($g_a_MsnTtLeftBy) - 1
        Local $l_f_X = $a_a_At[0] + $l_f_LX * $g_a_MsnTtLeftBy[$l_i_Try], $l_f_Y = $a_a_At[1] + $l_f_LY * $g_a_MsnTtLeftBy[$l_i_Try]
        If Not Msn_FormFits($l_f_X, $l_f_Y, $a_f_FromX, $a_f_FromY) Then ContinueLoop
        Local $l_a_Left[2] = [$l_f_X, $l_f_Y]
        Return $l_a_Left
    Next
    Return $a_a_At
EndFunc

; The point $a_f_Dist along the way ([x, y]); past its end, its end
Func Msn_TtAlong(Const ByRef $a_a_Way, $a_f_Dist)
    Local $l_a_At[2] = [$a_a_Way[0][0], $a_a_Way[0][1]]
    Local $l_f_Left = $a_f_Dist
    For $l_i_Idx = 1 To UBound($a_a_Way) - 1
        Local $l_f_Leg = ComputeDistance($l_a_At[0], $l_a_At[1], $a_a_Way[$l_i_Idx][0], $a_a_Way[$l_i_Idx][1])
        If $l_f_Leg >= $l_f_Left And $l_f_Leg > 0 Then
            $l_a_At[0] += ($a_a_Way[$l_i_Idx][0] - $l_a_At[0]) * $l_f_Left / $l_f_Leg
            $l_a_At[1] += ($a_a_Way[$l_i_Idx][1] - $l_a_At[1]) * $l_f_Left / $l_f_Leg
            Return $l_a_At
        EndIf
        $l_f_Left -= $l_f_Leg
        $l_a_At[0] = $a_a_Way[$l_i_Idx][0]
        $l_a_At[1] = $a_a_Way[$l_i_Idx][1]
    Next
    Return $l_a_At
EndFunc

; A dead hero more than $MSN_TT_DEAD_FAR behind: go back (flags down, escorts following) and wait up to
; $MSN_TT_DEAD_MS for a res. At most once per $MSN_TT_DEAD_EVERY_MS. True if gone back (caller resets its line);
; False if none, or we died or were stopped.
Func Msn_TtFetchDead()
    If $g_h_MsnTtDead <> 0 And TimerDiff($g_h_MsnTtDead) < $MSN_TT_DEAD_EVERY_MS Then Return False
    Local $l_i_Heroes = Party_GetMyPartyInfo("ArrayHeroPartyMemberSize"), $l_i_Dead = 0
    For $l_i_Hero = 1 To $l_i_Heroes
        Local $l_i_Agent = Party_GetMyPartyHeroInfo($l_i_Hero, "AgentID")
        If $l_i_Agent = 0 Or Not Agent_GetAgentInfo($l_i_Agent, "IsDead") Then ContinueLoop
        If Agent_GetDistance($l_i_Agent) <= $MSN_TT_DEAD_FAR Then ContinueLoop
        $l_i_Dead = $l_i_Agent
        ExitLoop
    Next
    If $l_i_Dead = 0 Then Return False
    $g_h_MsnTtDead = TimerInit()
    Local $l_f_X = Agent_GetAgentInfo($l_i_Dead, "X"), $l_f_Y = Agent_GetAgentInfo($l_i_Dead, "Y")
    Msn_Log("A hero's dead " & Round(Agent_GetDistance($l_i_Dead)) & " back — going back for the others to resurrect it.")
    Msn_FormHold(False)
    $g_b_MsnTtOwnForm = False
    $g_i_MsnLeashR = 0
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < $MSN_TT_DEAD_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Or Map_GetMapID() <> $MSN_TT_MAP Or Not Map_GetInstanceInfo("IsExplorable") Then Return False
        If Not Agent_GetAgentInfo($l_i_Dead, "IsDead") Then
            Msn_Log("It's back up (" & Round(TimerDiff($l_h_Wait) / 1000) & " s).")
            Return True
        EndIf
        If GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        ElseIf Agent_GetDistanceToXY($l_f_X, $l_f_Y) > 300 Then
            Move($l_f_X, $l_f_Y, 0)
        EndIf
        Sleep(500)
    WEnd
    Msn_Log("Not resurrected in " & Round($MSN_TT_DEAD_MS / 1000) & " s — going on without it.")
    Return True
EndFunc

; Highest-numbered living hero (rear of the shape), or 0
Func Msn_TtPuller()
    For $l_i_Hero = Party_GetMyPartyInfo("ArrayHeroPartyMemberSize") To 1 Step -1
        Local $l_i_Agent = Party_GetMyPartyHeroInfo($l_i_Hero, "AgentID")
        If $l_i_Agent <> 0 And Not Agent_GetAgentInfo($l_i_Agent, "IsDead") Then Return $l_i_Hero
    Next
    Return 0
EndFunc

; Number of dead heroes
Func Msn_TtDeadHeroes()
    Local $l_i_Heroes = Party_GetMyPartyInfo("ArrayHeroPartyMemberSize"), $l_i_Dead = 0
    For $l_i_Hero = 1 To $l_i_Heroes
        Local $l_i_Agent = Party_GetMyPartyHeroInfo($l_i_Hero, "AgentID")
        If $l_i_Agent <> 0 And Agent_GetAgentInfo($l_i_Agent, "IsDead") Then $l_i_Dead += 1
    Next
    Return $l_i_Dead
EndFunc

; Dead heroes, no fight on: stand, fighting what comes, until raised, up to $MSN_TT_RAISE_MS; not again within
; $MSN_TT_RAISE_EVERY_MS of a timed-out wait. False if we died or were stopped.
Func Msn_TtWaitRaised($a_s_Where)
    If Msn_TtDeadHeroes() = 0 Then Return True
    If $g_h_MsnTtRaise <> 0 And TimerDiff($g_h_MsnTtRaise) < $MSN_TT_RAISE_EVERY_MS Then Return True
    Msn_Log(Msn_TtDeadHeroes() & " hero(es) dead at " & $a_s_Where & " — waiting for them to be resurrected before going on.")
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < $MSN_TT_RAISE_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Or Map_GetMapID() <> $MSN_TT_MAP Or Not Map_GetInstanceInfo("IsExplorable") Then Return False
        If Msn_TtDeadHeroes() = 0 Then
            Msn_Log("All heroes up (" & Round(TimerDiff($l_h_Wait) / 1000) & " s).")
            Return True
        EndIf
        If GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        Msn_MissionConsumables() ; a scroll, if half are down and nobody can raise
        Sleep(500)
    WEnd
    $g_h_MsnTtRaise = TimerInit()
    Msn_Log("Still " & Msn_TtDeadHeroes() & " dead after " & Round($MSN_TT_RAISE_MS / 1000) & " s — going on.")
    Return True
EndFunc

; To the spot (up to 10 s). True once there.
Func Msn_TtBackTo($a_f_X, $a_f_Y)
    Local $l_h_Back = TimerInit()
    While Agent_GetDistanceToXY($a_f_X, $a_f_Y) > 150 And TimerDiff($l_h_Back) < 10000
        If Msn_MissionDown() Then Return False
        Move($a_f_X, $a_f_Y, 0)
        Sleep(250)
    WEnd
    Return Agent_GetDistanceToXY($a_f_X, $a_f_Y) <= 200
EndFunc

; No other foe within aggro range of the area's remaining ones (spirits and model $a_i_Skip aside)
Func Msn_TtAreaAlone($a_f_AreaX, $a_f_AreaY, $a_f_AreaR, $a_i_Skip)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return False
    Local $l_a_In[0], $l_a_Out[0]
    For $l_i_Idx = 1 To $l_a_Agents[0]
        Local $l_i_Agent = $l_a_Agents[$l_i_Idx]
        If Not EnemyFilter($l_i_Agent) Then ContinueLoop
        Local $l_i_Model = Agent_GetAgentInfo($l_i_Agent, "PlayerNumber")
        If $l_i_Model = $a_i_Skip Or _ArraySearch($g_a_MsnTtSpirits, $l_i_Model) >= 0 Then ContinueLoop
        If ComputeDistance($a_f_AreaX, $a_f_AreaY, Agent_GetAgentInfo($l_i_Agent, "X"), Agent_GetAgentInfo($l_i_Agent, "Y")) <= $a_f_AreaR Then
            _ArrayAdd($l_a_In, $l_i_Agent)
        Else
            _ArrayAdd($l_a_Out, $l_i_Agent)
        EndIf
    Next
    For $l_i_In In $l_a_In
        For $l_i_Out In $l_a_Out
            If Agent_GetDistance($l_i_In, $l_i_Out) <= $GC_I_RANGE_EARSHOT Then Return False
        Next
    Next
    Return True
EndFunc

; Living foes in the area, not spirits and not model $a_i_Skip
Func Msn_TtAreaLeft($a_f_AreaX, $a_f_AreaY, $a_f_AreaR, $a_i_Skip)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return 0
    Local $l_i_Count = 0
    For $l_i_Idx = 1 To $l_a_Agents[0]
        Local $l_i_Agent = $l_a_Agents[$l_i_Idx]
        If Not EnemyFilter($l_i_Agent) Then ContinueLoop
        Local $l_i_Model = Agent_GetAgentInfo($l_i_Agent, "PlayerNumber")
        If $l_i_Model = $a_i_Skip Or _ArraySearch($g_a_MsnTtSpirits, $l_i_Model) >= 0 Then ContinueLoop
        If ComputeDistance($a_f_AreaX, $a_f_AreaY, Agent_GetAgentInfo($l_i_Agent, "X"), Agent_GetAgentInfo($l_i_Agent, "Y")) > $a_f_AreaR Then ContinueLoop
        $l_i_Count += 1
    Next
    Return $l_i_Count
EndFunc

; Living foe in the area nearest the hold, not a spirit, not $a_i_Skip, not in $a_a_Left; or 0
Func Msn_TtPullTarget($a_f_X, $a_f_Y, $a_f_AreaX, $a_f_AreaY, $a_f_AreaR, $a_i_Skip, Const ByRef $a_a_Left)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return 0
    Local $l_i_Best = 0, $l_f_Best = 1e12
    For $l_i_Idx = 1 To $l_a_Agents[0]
        Local $l_i_Agent = $l_a_Agents[$l_i_Idx]
        If Not EnemyFilter($l_i_Agent) Then ContinueLoop
        Local $l_i_Model = Agent_GetAgentInfo($l_i_Agent, "PlayerNumber")
        If $l_i_Model = $a_i_Skip Or _ArraySearch($g_a_MsnTtSpirits, $l_i_Model) >= 0 Then ContinueLoop
        If _ArraySearch($a_a_Left, $l_i_Agent) >= 0 Then ContinueLoop
        Local $l_f_AX = Agent_GetAgentInfo($l_i_Agent, "X"), $l_f_AY = Agent_GetAgentInfo($l_i_Agent, "Y")
        If ComputeDistance($a_f_AreaX, $a_f_AreaY, $l_f_AX, $l_f_AY) > $a_f_AreaR Then ContinueLoop
        Local $l_f_Dist = ComputeDistance($a_f_X, $a_f_Y, $l_f_AX, $l_f_AY)
        If $l_f_Dist < $l_f_Best Then
            $l_f_Best = $l_f_Dist
            $l_i_Best = $l_i_Agent
        EndIf
    Next
    Return $l_i_Best
EndFunc

; Mission fight hook ($g_s_MsnFightHook): heroes flagged facing the foes, us behind (a pull's hold has its own
; spot), Monks/Elementalists/Temple Guardians first. When nothing's left in range the flags come down.
Func Msn_TtFight($a_f_X, $a_f_Y, $a_i_Range)
    If Msn_MissionDown() Then Return
    ; The walk took our flags down: reset our spot and leash
    If $g_b_MsnTtOwnForm And Not $g_b_MsnFormed Then
        $g_b_MsnTtOwnForm = False
        $g_i_MsnLeashR = 0
    EndIf
    If Not $g_b_MsnFormed And GetNumberOfFoesInRangeOfAgent(-2, $a_i_Range) > 0 Then Msn_TtFormBehind($a_i_Range)
    Local $l_f_X = $a_f_X, $l_f_Y = $a_f_Y
    If $g_b_MsnTtOwnForm Then
        $l_f_X = $g_f_MsnTtBehindX
        $l_f_Y = $g_f_MsnTtBehindY
    EndIf
    Local $l_a_Models[0]
    $g_i_MsnTtTier = Msn_TtTier($a_i_Range, $l_a_Models)
    $g_a_MsnPriorityModels = $l_a_Models
    $g_s_MsnFightHook = ""
    Msn_MissionFight($l_f_X, $l_f_Y, $a_i_Range)
    $g_s_MsnFightHook = "Msn_TtFight"
    Local $l_a_None[0]
    $g_a_MsnPriorityModels = $l_a_None
    ; Over only once nothing's left round the heroes too: judging from us alone made the line back off each fight
    If $g_b_MsnTtOwnForm And GetNumberOfFoesInRangeOfAgent(-2, $a_i_Range) = 0 And Msn_FoesNear($g_f_MsnFormX, $g_f_MsnFormY, $a_i_Range) = 0 Then
        $g_b_MsnTtOwnForm = False
        $g_i_MsnLeashR = 0
        Msn_FormHold(False)
    EndIf
EndFunc

; Heroes flagged round us facing the foes once per fight; then we step back $MSN_TT_BEHIND behind the rearmost hero
; (half or none without a near-straight way), held by the leash
Func Msn_TtFormBehind($a_i_Range)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return
    Local $l_f_SumX = 0, $l_f_SumY = 0, $l_i_Count = 0
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Not EnemyFilter($l_a_Agents[$l_i_Idx]) Or Agent_GetDistance($l_a_Agents[$l_i_Idx]) > $a_i_Range Then ContinueLoop
        $l_f_SumX += Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "X")
        $l_f_SumY += Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Y")
        $l_i_Count += 1
    Next
    If $l_i_Count = 0 Then Return
    Local $l_f_FoeX = $l_f_SumX / $l_i_Count, $l_f_FoeY = $l_f_SumY / $l_i_Count
    Local $l_f_X = Agent_GetAgentInfo(-2, "X"), $l_f_Y = Agent_GetAgentInfo(-2, "Y")
    Msn_FormSet($l_f_FoeX, $l_f_FoeY, $l_i_Count)
    Msn_FormHold(True) ; not re-aimed as we step back
    $g_b_MsnTtOwnForm = True
    Local $l_f_Away = ComputeDistance($l_f_X, $l_f_Y, $l_f_FoeX, $l_f_FoeY)
    $g_f_MsnTtBehindX = $l_f_X
    $g_f_MsnTtBehindY = $l_f_Y
    If $l_f_Away > 1 Then
        ; Just past the rearmost hero, away from the foes
        Local $l_f_UX = ($l_f_X - $l_f_FoeX) / $l_f_Away, $l_f_UY = ($l_f_Y - $l_f_FoeY) / $l_f_Away, $l_f_Deep = 0
        For $l_i_Hero = 0 To UBound($g_a_MsnFormSpots) - 1
            Local $l_f_Back = ($g_a_MsnFormSpots[$l_i_Hero][0] - $l_f_X) * $l_f_UX + ($g_a_MsnFormSpots[$l_i_Hero][1] - $l_f_Y) * $l_f_UY
            If $l_f_Back > $l_f_Deep Then $l_f_Deep = $l_f_Back
        Next
        Local $l_f_Behind = $l_f_Deep + $MSN_TT_BEHIND
        Local $l_a_Back[2] = [$l_f_Behind, $l_f_Behind / 2]
        For $l_i_Try = 0 To 1
            Local $l_f_BX = $l_f_X + ($l_f_X - $l_f_FoeX) * $l_a_Back[$l_i_Try] / $l_f_Away
            Local $l_f_BY = $l_f_Y + ($l_f_Y - $l_f_FoeY) * $l_a_Back[$l_i_Try] / $l_f_Away
            If _Vanquisher_PathfinderReady() And Not Msn_FormFits($l_f_BX, $l_f_BY, $l_f_X, $l_f_Y) Then ContinueLoop
            $g_f_MsnTtBehindX = $l_f_BX
            $g_f_MsnTtBehindY = $l_f_BY
            ExitLoop
        Next
    EndIf
    $g_f_MsnLeashX = $g_f_MsnTtBehindX
    $g_f_MsnLeashY = $g_f_MsnTtBehindY
    $g_i_MsnLeashR = $MSN_TT_BEHIND_LEASH
    Msn_TtBackTo($g_f_MsnTtBehindX, $g_f_MsnTtBehindY)
EndFunc

; First tier (0-2) of $a_a_Models with a living foe in range of us; 3 if none
Func Msn_TtTier($a_i_Range, ByRef $a_a_Models)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return 3
    For $l_i_Tier = 0 To 2
        For $l_i_Idx = 1 To $l_a_Agents[0]
            Local $l_i_Agent = $l_a_Agents[$l_i_Idx]
            If Not EnemyFilter($l_i_Agent) Or Agent_GetDistance($l_i_Agent) > $a_i_Range Then ContinueLoop
            Local $l_i_Model = Agent_GetAgentInfo($l_i_Agent, "PlayerNumber")
            If $l_i_Model <> $g_a_MsnTtFirst[$l_i_Tier] And ($g_a_MsnTtFirstProf[$l_i_Tier] = 0 Or _
                    Agent_GetAgentInfo($l_i_Agent, "Primary") <> $g_a_MsnTtFirstProf[$l_i_Tier]) Then ContinueLoop
            If _ArraySearch($a_a_Models, $l_i_Model) < 0 Then _ArrayAdd($a_a_Models, $l_i_Model)
        Next
        If UBound($a_a_Models) > 0 Then Return $l_i_Tier
    Next
    Return 3
EndFunc

; Fight tick ($g_s_MsnFightTick, max once a second): True (restart the fight) once a higher-priority foe is in range
Func Msn_TtFightTick()
    If $g_h_MsnTtTick <> 0 And TimerDiff($g_h_MsnTtTick) < 1000 Then Return False
    $g_h_MsnTtTick = TimerInit()
    Local $l_a_Models[0]
    Return Msn_TtTier($g_i_Vanquisher_FightRange, $l_a_Models) < $g_i_MsnTtTier
EndFunc

; The eighth soul counts only when every centre foe is dead: hunt each till none within $MSN_TT_CENTRE_R, or the
; mission ends, up to $MSN_TT_CENTRE_MS
Func Msn_TtClearCentre()
    Msn_Log("Clearing the centre for the last soul.")
    $g_s_MsnMAt = "the centre"
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < $MSN_TT_CENTRE_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return
        If Map_GetMapID() <> $MSN_TT_MAP Or Not Map_GetInstanceInfo("IsExplorable") Or Game_GetGameInfo("IsCinematic") Then Return
        If GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
            ContinueLoop
        EndIf
        Local $l_i_Foe = Msn_TtCentreFoe()
        If $l_i_Foe = 0 Then
            Msn_Log("The centre's clear (" & Round(TimerDiff($l_h_Wait) / 1000) & " s).")
            Return
        EndIf
        Move(Agent_GetAgentInfo($l_i_Foe, "X"), Agent_GetAgentInfo($l_i_Foe, "Y"), 0)
        Sleep(300)
    WEnd
    Msn_Log("The centre isn't clear after " & Round($MSN_TT_CENTRE_MS / 60000) & " min.")
EndFunc

; Agent id of the living foe within $MSN_TT_CENTRE_R of the centre nearest us, or 0
Func Msn_TtCentreFoe()
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return 0
    Local $l_i_Best = 0, $l_f_Best = 1e12
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Not EnemyFilter($l_a_Agents[$l_i_Idx]) Then ContinueLoop
        If ComputeDistance($MSN_TT_CENTRE_X, $MSN_TT_CENTRE_Y, Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "X"), Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Y")) > $MSN_TT_CENTRE_R Then ContinueLoop
        Local $l_f_Dist = Agent_GetDistance($l_a_Agents[$l_i_Idx])
        If $l_f_Dist < $l_f_Best Then
            $l_f_Best = $l_f_Dist
            $l_i_Best = $l_a_Agents[$l_i_Idx]
        EndIf
    Next
    Return $l_i_Best
EndFunc

; Out of the mission: done unless it put us back in the outpost (a failure). Waits up to 30 s.
Func Msn_TtDone()
    If Msn_PartyWiped() Then Return False
    If Map_GetMapID() = $MSN_TT_MAP And Map_GetInstanceInfo("IsExplorable") And Not Map_GetInstanceInfo("IsLoading") And Not Game_GetGameInfo("IsCinematic") Then Return False
    Local $l_h_Wait = TimerInit()
    While (Map_GetInstanceInfo("IsLoading") Or Map_GetMapID() = $MSN_TT_MAP) And TimerDiff($l_h_Wait) < 30000
        If Game_GetGameInfo("IsCinematic") Then Cinematic_SkipCinematic()
        If Map_GetMapID() = $MSN_TT_MAP And Map_GetInstanceInfo("IsOutpost") And Not Map_GetInstanceInfo("IsLoading") Then ExitLoop
        Sleep(500)
    WEnd
    Return Map_GetMapID() <> $MSN_TT_MAP
EndFunc

; At each waypoint: wait for lagging escorts, then kill a nearby soul not yet done (never Vizu: he's after the
; centre pulls). False if we died or were stopped.
Func Msn_TtAtPoint()
    If Not Msn_TtWaitFor($MSN_TT_TOGO, "Master Togo", $g_b_MsnTtTogoJoined) Then Return False
    If Not Msn_TtWaitFor($MSN_TT_MHENLO, "Brother Mhenlo", $g_b_MsnTtMhenloJoined) Then Return False
    Msn_TtFetchDead()
    If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
    If Not Msn_TtWaitRaised($g_s_MsnMAt) Then Return False
    For $l_i_Boss = 0 To UBound($g_a_MsnTtBosses) - 1
        If $g_a_MsnTtKilled[$l_i_Boss] Then ContinueLoop
        ; Never Vizu here: the bridge spot is 1240 from him and going for him pulls the whole centre
        If $l_i_Boss = UBound($g_a_MsnTtBosses) - 1 Then ContinueLoop
        If Agent_GetDistanceToXY($g_a_MsnTtBosses[$l_i_Boss][1], $g_a_MsnTtBosses[$l_i_Boss][2]) > $MSN_TT_BOSS_NEAR Then ContinueLoop
        $g_a_MsnTtKilled[$l_i_Boss] = True
        If Not Msn_TtKill($l_i_Boss) Then Return False
    Next
    Return True
EndFunc

; The souls not yet gone for
Func Msn_TtLeft()
    Local $l_i_Left = 0
    For $l_i_Boss = 0 To UBound($g_a_MsnTtKilled) - 1
        If Not $g_a_MsnTtKilled[$l_i_Boss] Then $l_i_Left += 1
    Next
    Return $l_i_Left
EndFunc

; The soul killed (Msn_KillBoss). False if we died or were stopped.
Func Msn_TtKill($a_i_Boss)
    Return Msn_KillBoss($g_a_MsnTtBosses[$a_i_Boss][0], $g_a_MsnTtBosses[$a_i_Boss][1], $g_a_MsnTtBosses[$a_i_Boss][2], _
            $g_a_MsnTtBosses[$a_i_Boss][3], $MSN_TT_MAP, $MSN_TT_BOSS_MS)
EndFunc

; An escort further than $MSN_TT_FAR: wait, fighting, till within $MSN_TT_CLOSE, up to $MSN_TT_WAIT_MS. Only after
; they've first been that near ($a_b_Joined): they wait north of the start. False if we died or were stopped.
Func Msn_TtWaitFor($a_i_Npc, $a_s_Who, ByRef $a_b_Joined)
    Local $l_i_Agent = Msn_FindNpc($a_i_Npc, Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
    If $l_i_Agent = 0 Or Agent_GetAgentInfo($l_i_Agent, "IsDead") Then Return True
    If Not $a_b_Joined Then
        If Agent_GetDistance($l_i_Agent) <= $MSN_TT_CLOSE Then $a_b_Joined = True
        Return True
    EndIf
    If Agent_GetDistance($l_i_Agent) <= $MSN_TT_FAR Then Return True
    Msn_Log($a_s_Who & " is " & Round(Agent_GetDistance($l_i_Agent)) & " behind — waiting for them.")
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < $MSN_TT_WAIT_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Map_GetMapID() <> $MSN_TT_MAP Or Not Map_GetInstanceInfo("IsExplorable") Then Return False
        $l_i_Agent = Msn_FindNpc($a_i_Npc, Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        If $l_i_Agent = 0 Or Agent_GetAgentInfo($l_i_Agent, "IsDead") Or Agent_GetDistance($l_i_Agent) <= $MSN_TT_CLOSE Then Return True
        If GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        Sleep(500)
    WEnd
    Msn_Log($a_s_Who & " hasn't caught up in " & Round($MSN_TT_WAIT_MS / 1000) & " s — going on.")
    Return True
EndFunc
