#include-once

; Raisu Palace (Zaishen Mission 971). Steps:
; - Talk to Danika and Talon Silverwing and take both along (0x84, then 0x85). Togo and Mhenlo must survive.
; - East through the palace grounds.
; - In the acid-trap corridor, spinning the right vase turns the acid off: the odd one out, gadget 3691 at (18009, -8);
;   the plain vases (3700) do nothing. Chat confirms it, which the bot can't read.
; - On east and south: the last group by (23219, -3524) ends the mission.

Global Const $MSN_RP_MAP = 225 ; outpost and mission both
Global Const $MSN_RP_DANIKA = 3157, $MSN_RP_DANIKA_X = -15350, $MSN_RP_DANIKA_Y = -5200
Global Const $MSN_RP_TALON = 3163, $MSN_RP_TALON_X = -15050, $MSN_RP_TALON_Y = -5200
Global Const $MSN_RP_VASE = 3691, $MSN_RP_VASE_X = 18009, $MSN_RP_VASE_Y = -8
Global Const $MSN_RP_ATTEMPTS = 2
; "Choose two allies ... to accompany the party" (Msn_RpTakeAllies), and its state's completed bit
Global Const $MSN_RP_OBJ_ALLIES = 460, $MSN_RP_DONE = 2
; The recorded route, fight backtracks cut, a point every ~600: to the vase, then on to the end
Global Const $g_a_MsnRpToPortals[34][2] = [ _
    [-14972, -4969], [-13266, -4887], [-12936, -5668], [-12794, -6794], [-12452, -7626], [-11819, -7894], _
    [-10791, -7744], [-10400, -6975], [-10412, -6043], [-10248, -4993], [-9298, -4731], [-8629, -4707], _
    [-8162, -3929], [-8023, -3009], [-6275, -4735], [-5339, -4851], [-3922, -4667], [-2606, -4761], _
    [-1744, -5350], [-1674, -6028], [-1242, -5291], [-425, -4576], [721, -4581], [2206, -4460], _
    [2855, -6767], [3370, -7457], [4565, -7044], [5083, -6209], [5053, -5145], [5268, -4057], _
    [6160, -4433], [7077, -6590], [8410, -6693], [8513, -6050] _
]
; Between two portals that spawn foes while anyone stays: walked through, fighting only what is right on us
Global Const $g_a_MsnRpPortals[4][2] = [[8330, -4473], [10936, -4502], [12447, -5361], [14728, -4443]]
Global Const $MSN_RP_PORTALS_AGGRO = 200
Global Const $g_a_MsnRpToVase[7][2] = [ _
    [14941, -3942], [14968, -3085], [15033, -2137], [15255, 122], [16307, 123], [17236, 197], _
    [17630, 566] _
]
Global Const $g_a_MsnRpToEnd[11][2] = [ _
    [17938, 96], [18723, 541], [19670, 352], [20510, 709], [21385, 354], [22330, 338], _
    [23008, 423], [24196, -666], [24139, -1505], [23214, -1883], [23102, -3190] _
]

; True once completed; False when out of attempts or stopped
Func Msn_RunRaisuPalace()
    ; Reconnected: carry on from the saved step (Msn_CarryOn); failed: retry from the outpost
    If Msn_CarryingOn($MSN_RP_MAP) Then
        If Msn_RpMission() Then Return True
        If Msn_ShouldStop() Then Return False
        Msn_LeaveMission($MSN_RP_MAP)
    EndIf
    If Not Msn_TravelInto($MSN_RP_MAP, "Raisu Palace") Then Return False
    If Not Msn_SetMissionMode() Then Return False

    For $l_i_Attempt = 1 To Msn_Attempts($MSN_RP_ATTEMPTS)
        Msn_NowAttempt($l_i_Attempt, Msn_Attempts($MSN_RP_ATTEMPTS))
        If Msn_ShouldStop() Then Return False
        Msn_Log("Entering Raisu Palace (go " & $l_i_Attempt & " of " & Msn_Attempts($MSN_RP_ATTEMPTS) & ").")
        Msn_Log("Waiting 3 s for the outpost to settle.")
        Sleep(3000)
        If Not Msn_EnterMission() Then
            Msn_Log("Didn't get into the mission.")
            Return False
        EndIf
        Sleep(2000)
        If Msn_RpMission() Then Return True
        If Msn_ShouldStop() Then Return False
        Msn_LeaveMission($MSN_RP_MAP)
    Next
    Return False
EndFunc

; The mission. True once it has ended.
Func Msn_RpMission()
    Msn_MissionStart()
    Local $l_b_Done = Msn_RpSteps()
    $g_b_Vanquisher_TransitOnly = False
    If Not $l_b_Done Then
        If Msn_PartyWiped() Then Msn_Log("The party died — the mission failed.")
        Return False
    EndIf
    Local $l_h_End = TimerInit()
    While Map_GetMapID() = $MSN_RP_MAP And Map_GetInstanceInfo("IsExplorable") And TimerDiff($l_h_End) < 60000
        If Game_GetGameInfo("IsCinematic") Then Cinematic_SkipCinematic()
        Sleep(1000)
    WEnd
    Return True
EndFunc

; Steps, numbered for reconnects (Msn_Step)
Func Msn_RpSteps()
    If Msn_Step(1, "Danika and Talon Silverwing come along") Then
        ; Reconnected with both already along (objective done): not asked again
        If Msn_RpObjective($MSN_RP_OBJ_ALLIES) = 1 Then
            Msn_Log("Danika and Talon Silverwing are already with us.")
        ElseIf Not Msn_RpTakeAllies() Then
            Return False
        EndIf
    EndIf
    If Msn_Step(2, "through the palace") Then
        Msn_Log("Through the palace.")
        If Not Msn_MissionWalk($g_a_MsnRpToPortals, 0, UBound($g_a_MsnRpToPortals) - 1, "Palace route") Then Return Msn_RpEnded()
    EndIf
    If Msn_Step(3, "past the spawning portals") Then
        Msn_Log("Past the spawning portals without stopping (fighting only what's within " & $MSN_RP_PORTALS_AGGRO & ").")
        If Not Msn_MissionWalk($g_a_MsnRpPortals, 0, UBound($g_a_MsnRpPortals) - 1, "Portal route", $MSN_RP_PORTALS_AGGRO) Then Return Msn_RpEnded()
    EndIf
    If Msn_Step(4, "on to the vases") Then
        Msn_Log("On to the vases.")
        If Not Msn_MissionWalk($g_a_MsnRpToVase, 0, UBound($g_a_MsnRpToVase) - 1, "Vase route") Then Return Msn_RpEnded()
    EndIf
    If Msn_Step(5, "spinning the vase that turns the acid off") Then
        ; Dropped at the vase: the spin can't be confirmed and a second may turn the acid back on, so restart the mission
        If $g_b_MsnJoinNearest Then
            Msn_Log("The reconnect came at the vase — can't tell whether it was spun, so starting the mission over.")
            Return False
        EndIf
        If Not Msn_RpSpinVase() Then Return False
    EndIf
    If Msn_Step(6, "on to the emperor") Then
        Msn_Log("On to the emperor.")
        If Not Msn_MissionWalk($g_a_MsnRpToEnd, 0, UBound($g_a_MsnRpToEnd) - 1, "End route") Then Return Msn_RpEnded()
        If Not Msn_MissionAwaitEnd($MSN_RP_MAP, 180000) Then Return Msn_RpEnded()
    EndIf
    Return True
EndFunc

; A stopped walk: fine if the mission ended
Func Msn_RpEnded()
    Return Game_GetGameInfo("IsCinematic") Or Not Map_GetInstanceInfo("IsExplorable") Or Map_GetMapID() <> $MSN_RP_MAP
EndFunc

; Talk to an ally and take them along (0x84, then 0x85)
Func Msn_RpTakeAlong($a_i_Npc, $a_f_X, $a_f_Y, $a_s_Who)
    Msn_Log("Taking " & $a_s_Who & " along.")
    If Not Msn_TalkToNpc($a_i_Npc, $a_f_X, $a_f_Y, $a_s_Who) Then Return False
    Ui_Dialog(0x84)
    Sleep(1000)
    Ui_Dialog(0x85)
    Sleep(1000)
    Return True
EndFunc

; Both allies taken along: done once objective 460 is (it completes on Talon's 0x85). A talk can silently fail, so both
; are asked again till then. False if it never is, or dead or stopped.
Func Msn_RpTakeAllies()
    Local Const $l_i_Tries = 4
    For $l_i_Try = 1 To $l_i_Tries
        If $l_i_Try > 1 Then Msn_Log("Danika and Talon Silverwing aren't both with us yet (objective not done) — asking them again (try " & $l_i_Try & " of " & $l_i_Tries & ").")
        If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        Msn_RpTakeAlong($MSN_RP_DANIKA, $MSN_RP_DANIKA_X, $MSN_RP_DANIKA_Y, "Danika")
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        Msn_RpTakeAlong($MSN_RP_TALON, $MSN_RP_TALON_X, $MSN_RP_TALON_Y, "Talon Silverwing")
        Local $l_h_Wait = TimerInit()
        While Msn_RpObjective($MSN_RP_OBJ_ALLIES) <> 1 And TimerDiff($l_h_Wait) < 3000
            If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
            Sleep(250)
        WEnd
        If Msn_RpObjective($MSN_RP_OBJ_ALLIES) = 1 Then Return True
    Next
    ; Not in the log (-1): nothing to check, carry on
    If Msn_RpObjective($MSN_RP_OBJ_ALLIES) = -1 Then Return Not (Msn_ShouldStop() Or Msn_MissionDown())
    Msn_Log("Danika and Talon Silverwing never both came along after " & $l_i_Tries & " tries.")
    Return False
EndFunc

; 1 done, 0 not yet, -1 not in the log
Func Msn_RpObjective($a_i_ID)
    For $l_i_Idx = 0 To Mission_GetObjectiveCount() - 1
        If Mission_GetObjectiveInfo($l_i_Idx, "ObjectiveID") = $a_i_ID Then Return BitAND(Mission_GetObjectiveInfo($l_i_Idx, "State"), $MSN_RP_DONE) <> 0 ? 1 : 0
    Next
    Return -1
EndFunc

; The vase that turns the acid off, spun once (no confirmation readable). Vases may be shuffled between runs: the
; nearest gadget 3691 to the recorded spot is used; if none, every vase in sight is logged.
Func Msn_RpSpinVase()
    Local $l_i_Vase = Msn_MissionGadget($MSN_RP_VASE, $MSN_RP_VASE_X, $MSN_RP_VASE_Y)
    If $l_i_Vase = 0 Then
        Msn_Log("Can't see the vase that turns the acid off (gadget " & $MSN_RP_VASE & ") — carrying on. Vases in sight: " & Msn_RpVases() & ".")
        Return Not (Msn_ShouldStop() Or Msn_MissionDown())
    EndIf
    Local $l_f_VX = Agent_GetAgentInfo($l_i_Vase, "X"), $l_f_VY = Agent_GetAgentInfo($l_i_Vase, "Y")
    Msn_Log("Spinning the vase at (" & Round($l_f_VX) & ", " & Round($l_f_VY) & ") to turn the acid off" & _
            (ComputeDistance($l_f_VX, $l_f_VY, $MSN_RP_VASE_X, $MSN_RP_VASE_Y) > 100 ? " — not where it was recorded (" & $MSN_RP_VASE_X & ", " & $MSN_RP_VASE_Y & ")." : "."))
    ; Reaching it is retried; the spin isn't (a second may turn the acid back on)
    Local Const $l_i_Tries = 4
    For $l_i_Try = 1 To $l_i_Tries
        If $l_i_Try > 1 Then
            Msn_Log("Didn't get to the vase (try " & $l_i_Try & " of " & $l_i_Tries & ") — walking up to it and using it again.")
            If Msn_FoesToFight($MSN_M_FIGHT_RANGE) > 0 Then Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
            If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
            Msn_WalkUpTo($l_f_VX, $l_f_VY, $l_i_Try)
        EndIf
        Agent_GoSignpost($l_i_Vase)
        Local $l_h_Wait = TimerInit()
        While Agent_GetDistanceToXY($l_f_VX, $l_f_VY) > 200 And TimerDiff($l_h_Wait) < 15000
            If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
            Sleep(250)
        WEnd
        If Agent_GetDistanceToXY($l_f_VX, $l_f_VY) <= 200 Then ExitLoop
    Next
    If Agent_GetDistanceToXY($l_f_VX, $l_f_VY) > 200 Then Msn_Log("Never got to the vase after " & $l_i_Tries & " tries — on anyway; the acid may still be on.")
    Msn_Log("Waiting 3 s after spinning the vase.")
    Sleep(3000)
    Return Not (Msn_ShouldStop() Or Msn_MissionDown())
EndFunc

; Every vase in sight as "gadget at (x, y)", for the log
Func Msn_RpVases()
    Local $l_s_Out = "", $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_GADGET)
    If Not IsArray($l_a_Agents) Then Return "none"
    For $l_i_Idx = 1 To $l_a_Agents[0]
        Local $l_i_Gadget = Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "GadgetID")
        If $l_i_Gadget <> 3691 And $l_i_Gadget <> 3700 And $l_i_Gadget <> 3701 And $l_i_Gadget <> 4261 Then ContinueLoop ; the recorded run's vases
        $l_s_Out &= ($l_s_Out = "" ? "" : ", ") & $l_i_Gadget & " at (" & Round(Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "X")) & ", " & Round(Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Y")) & ")"
    Next
    Return $l_s_Out = "" ? "none" : $l_s_Out
EndFunc
