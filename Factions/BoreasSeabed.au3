#include-once

; Boreas Seabed (Zaishen Mission 966). Steps (with the wiki):
; - Enter Mission (map 219 for both). No bonus: Master's is by time (under 20 min).
; - Convocation: into the middle of the arena (opens the first gate), fight the three Luxon clans as they come: Crab
;   (Daeman) south-east, Serpent (Aurora) south-west, Turtle (Argo, big AoE) north-west. Fights are kept off the Spear,
;   which strikes the party if too much dies near it.
; - Pick up the Spear of Archemorus and carry it east to Zhu Hanuku; dropped at each fight (it strikes nearby foes).
; - At Zhu Hanuku: drop and re-pick the Spear every ~6 s till he's dead (Kraken Spawn deaths charge it). His death ends it.
; Paths are the recorded walk, fight backtracks cut.

Global Const $MSN_BS_MAP = 219 ; outpost and mission both
Global Const $MSN_BS_ATTEMPTS = 2
Global Const $MSN_BS_SPEAR = 6102 ; the Spear of Archemorus' item model
Global Const $MSN_BS_SPEAR_UP = 431 ; "Retrieve the Spear of Archemorus." (after the Convocation)
Global Const $MSN_BS_ARENA_X = -16669, $MSN_BS_ARENA_Y = 4257 ; where the recorded run held in the Convocation
Global Const $MSN_BS_ARENA_LEASH = 1500 ; the clans fought this near it
Global Const $MSN_BS_CONVOCATION_MS = 15 * 60000 ; the clans take ~3:20
Global Const $MSN_BS_KRAKEN = 3148, $MSN_BS_KRAKEN_X = 5617, $MSN_BS_KRAKEN_Y = -3070 ; Zhu Hanuku
Global Const $MSN_BS_TO_KRAKEN_STOP = 48 ; the ToKraken point the walk ends at, ~2400 short of him
Global Const $MSN_BS_KRAKEN_NEAR = 200 ; stood this near him to drop the Spear
Global Const $MSN_BS_REDROP_MS = 4000 ; the Spear on the ground this long before it's picked up to drop again
Global Const $MSN_BS_KRAKEN_MS = 8 * 60000 ; he takes under a minute
Global Const $MSN_BS_FIGHT_MS = 3 * 60000 ; a fight still going after this: the Spear's picked up anyway
Global $g_b_MsnBsCarry = False ; the Spear's ours to carry (from the Convocation on)
Global $g_i_MsnBsHeldModel = $MSN_BS_SPEAR ; the item model the Spear last read as in hand (it varies)
Global $g_f_MsnBsDropX = 0, $g_f_MsnBsDropY = 0 ; where the Spear was last dropped, to look for it again there

Global Const $g_a_MsnBsToArena[9][2] = [ _
        [-14543, 7194], [-14967, 6790], [-15396, 6378], [-15777, 5965], [-16326, 5840], [-16688, 5416], _
        [-16641, 4833], [-16669, 4257], [-16661, 4134]]
Global Const $g_a_MsnBsToKraken[53][2] = [ _
        [-17147, 4358], [-16564, 4273], [-15979, 4242], [-15376, 4199], [-14820, 4201], [-14237, 4224], _
        [-13651, 4149], [-13104, 3955], [-12525, 3782], [-11985, 3884], [-11438, 4155], [-10912, 4416], _
        [-10370, 4685], [-9828, 4954], [-9326, 5203], [-9014, 4802], [-9067, 4218], [-9129, 3632], [-9267, 3035], _
        [-9345, 2384], [-9258, 1882], [-9057, 1144], [-8830, 604], [-8555, 89], [-8305, -442], [-8055, -974], _
        [-7656, -1353], [-7105, -1419], [-6528, -1384], [-5986, -1167], [-5492, -849], [-5053, -468], [-4693, -25], _
        [-4423, 466], [-3861, 549], [-3300, 385], [-2736, 220], [-2178, 57], [-1615, -149], [-1056, -225], _
        [-428, -239], [87, -422], [686, -539], [1254, -494], [1806, -470], [2366, -648], [2802, -1033], _
        [3167, -1496], [3534, -1949], [3965, -2330], [4498, -2560], [5031, -2806], [5254, -3020]]

; True once completed; False when out of attempts or stopped
Func Msn_RunBoreasSeabed()
    ; Reconnected: carry on from the saved step (Msn_CarryOn); failed: retry from the outpost
    If Msn_CarryingOn($MSN_BS_MAP) Then
        If Msn_BsMission() Then Return True
        If Msn_ShouldStop() Then Return False
        Msn_LeaveMission($MSN_BS_MAP)
    EndIf
    If Not Msn_TravelInto($MSN_BS_MAP, "Boreas Seabed") Then Return False
    If Not Msn_SetMissionMode() Then Return False

    For $l_i_Attempt = 1 To Msn_Attempts($MSN_BS_ATTEMPTS)
        Msn_NowAttempt($l_i_Attempt, Msn_Attempts($MSN_BS_ATTEMPTS))
        If Msn_ShouldStop() Then Return False
        Msn_Log("Entering Boreas Seabed (go " & $l_i_Attempt & " of " & Msn_Attempts($MSN_BS_ATTEMPTS) & ").")
        Msn_Log("Waiting 3 s for the outpost to settle.")
        Sleep(3000)
        If Not Msn_EnterMission() Then
            Msn_Log("Didn't get into the mission.")
            Return False
        EndIf
        Sleep(2000)
        If Msn_BsMission() Then Return True
        If Msn_ShouldStop() Then Return False
        Msn_LeaveMission($MSN_BS_MAP)
    Next
    Return False
EndFunc

; The mission. True once it has ended.
Func Msn_BsMission()
    Msn_MissionStart()
    $g_s_MsnFightHook = "Msn_BsFight" ; the Spear is dropped at every fight's start (it strikes) and picked up after
    $g_b_MsnBsCarry = False
    $g_f_MsnBsDropX = 0
    $g_f_MsnBsDropY = 0
    Local $l_b_Done = Msn_BsSteps()
    $g_s_MsnFightHook = ""
    $g_b_MsnBsCarry = False
    $g_i_MsnLeashR = 0
    $g_b_MsnFormations = False
    $g_b_Vanquisher_TransitOnly = False
    If Not $l_b_Done Then
        If Msn_PartyWiped() Then Msn_Log("The party died — the mission failed.")
        Return False
    EndIf
    Local $l_h_End = TimerInit()
    While Not Msn_BsEnded() And TimerDiff($l_h_End) < 90000
        If Game_GetGameInfo("IsCinematic") Then Cinematic_SkipCinematic()
        Sleep(1000)
    WEnd
    If Not Msn_BsEnded() Then
        Msn_Log("Still in the mission 90 s after it should have ended — it didn't.")
        Return False
    EndIf
    Return True
EndFunc

; Steps, numbered for reconnects (Msn_Step)
Func Msn_BsSteps()
    If Msn_Step(1, "into the middle of the arena") Then
        Msn_Log("Into the middle of the arena for the Convocation.")
        If Not Msn_BsWalk($g_a_MsnBsToArena, "the arena") Then Return False
    EndIf
    If Msn_Step(2, "the Convocation") Then
        If Not Msn_BsConvocation() Then Return False
    EndIf
    If Msn_Step(3, "the Spear of Archemorus") Then
        If Not Msn_BsTakeSpear() Then Return False
    EndIf
    If Msn_Step(4, "east with the Spear to Zhu Hanuku") Then
        If $g_b_MsnJoinNearest And Not Msn_BsRetakeSpear() Then Return False
        Msn_Log("East with the Spear to Zhu Hanuku.")
        ; Stop short (his spawns are fought with the Spear, not the normal fight), then in at him
        If Not Msn_MissionWalk($g_a_MsnBsToKraken, 0, $MSN_BS_TO_KRAKEN_STOP, "Zhu Hanuku", $MSN_M_FIGHT_RANGE, "Msn_BsAtPoint") Then Return Msn_BsEnded()
    EndIf
    If Msn_Step(5, "Zhu Hanuku") Then
        If $g_b_MsnJoinNearest And Not Msn_BsRetakeSpear() Then Return False
        If Not Msn_BsKraken() Then Return Msn_BsEnded()
    EndIf
    If Not Msn_MissionAwaitEnd($MSN_BS_MAP, 120000) Then Return Msn_BsEnded()
    Return True
EndFunc

; Reconnected with the Spear: in hand, or picked up nearby. Not found: False, and the mission restarts.
Func Msn_BsRetakeSpear()
    $g_b_MsnBsCarry = True
    $g_f_MsnBsDropX = Agent_GetAgentInfo(-2, "X")
    $g_f_MsnBsDropY = Agent_GetAgentInfo(-2, "Y")
    If Msn_BsHolding() Then Return True
    Msn_Log("Not holding the Spear after the reconnect — looking for it about us.")
    If Msn_BsPickUpSpear() Then Return True
    Msn_Log("The Spear isn't anywhere near after the reconnect — starting the mission over.")
    Return False
EndFunc

Func Msn_BsWalk(Const ByRef $a_a_Path, $a_s_Name)
    Return Msn_MissionWalk($a_a_Path, 0, UBound($a_a_Path) - 1, $a_s_Name, $MSN_M_FIGHT_RANGE, "Msn_BsAtPoint")
EndFunc

; At each waypoint: the Spear back in hand if it isn't (a death drops it too)
Func Msn_BsAtPoint()
    If $g_b_MsnBsCarry And Not Msn_BsHolding() Then Msn_BsPickUpSpear()
    Return True
EndFunc

; The mission's fight (replaces Msn_MissionFight): drop the Spear first (it strikes nearby foes), pick it up once
; nothing's in range. The walk mustn't leave it behind, so the fight runs till clear.
Func Msn_BsFight($a_f_X, $a_f_Y, $a_i_Range)
    If Msn_MissionDown() Then Return
    Local $l_b_Had = Msn_BsHolding()
    If $l_b_Had Then
        Msn_Log("Dropping the Spear on them.")
        $g_f_MsnBsDropX = Agent_GetAgentInfo(-2, "X")
        $g_f_MsnBsDropY = Agent_GetAgentInfo(-2, "Y")
        ; Dropped again if still in hand 2 s on (drops aren't trusted)
        For $l_i_Drop = 1 To 3
            Item_DropBundle()
            Local $l_h_Drop = TimerInit()
            While Msn_BsHolding() And TimerDiff($l_h_Drop) < 2000
                Sleep(100)
            WEnd
            If Not Msn_BsHolding() Then ExitLoop
        Next
    EndIf
    $g_s_MsnFightHook = ""
    Local $l_h_Fight = TimerInit()
    Do
        If Msn_ShouldStop() Or Msn_MissionDown() Then ExitLoop
        If Map_GetMapID() <> $MSN_BS_MAP Or Not Map_GetInstanceInfo("IsExplorable") Then ExitLoop
        Msn_MissionFight($a_f_X, $a_f_Y, $a_i_Range)
    Until Not ($l_b_Had Or $g_b_MsnBsCarry) Or GetNumberOfFoesInRangeOfAgent(-2, $a_i_Range) = 0 Or TimerDiff($l_h_Fight) > $MSN_BS_FIGHT_MS
    $g_s_MsnFightHook = "Msn_BsFight"
    If $g_b_MsnBsCarry And Not Msn_BsHolding() And Not Msn_MissionDown() And Not Msn_ShouldStop() Then Msn_BsPickUpSpear()
EndFunc

; The three clans, fought in the middle of the arena till the Convocation's won (the Spear's up). Heroes spread: Argo's Cry.
Func Msn_BsConvocation()
    $g_s_MsnMAt = "the arena"
    Msn_Log("Holding the middle of the arena for the three clans.")
    $g_f_MsnLeashX = $MSN_BS_ARENA_X
    $g_f_MsnLeashY = $MSN_BS_ARENA_Y
    $g_i_MsnLeashR = $MSN_BS_ARENA_LEASH
    $g_b_MsnFormations = True
    Local $l_h_Wait = TimerInit(), $l_b_Won = False
    While TimerDiff($l_h_Wait) < $MSN_BS_CONVOCATION_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then ExitLoop
        If Map_GetMapID() <> $MSN_BS_MAP Or Not Map_GetInstanceInfo("IsExplorable") Then ExitLoop
        If Msn_BsHasObjective($MSN_BS_SPEAR_UP) Then
            $l_b_Won = True
            ExitLoop
        EndIf
        If Game_GetGameInfo("IsCinematic") Then
            Msn_MissionSkipCinematic()
        ElseIf GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        ElseIf Agent_GetDistanceToXY($MSN_BS_ARENA_X, $MSN_BS_ARENA_Y) > 300 Then
            Move($MSN_BS_ARENA_X, $MSN_BS_ARENA_Y, 0)
        EndIf
        Sleep(500)
    WEnd
    $g_i_MsnLeashR = 0
    $g_b_MsnFormations = False
    If Not $l_b_Won Then
        If Not (Msn_ShouldStop() Or Msn_MissionDown()) Then Msn_Log("The Convocation wasn't won in " & Round($MSN_BS_CONVOCATION_MS / 60000) & " min.")
        Return False
    EndIf
    Msn_Log("The Convocation's won, after " & Round(TimerDiff($l_h_Wait) / 1000) & " s.")
    Return True
EndFunc

; The Spear of Archemorus off the ground. True once it's held.
Func Msn_BsTakeSpear()
    If Game_GetGameInfo("IsCinematic") Then Msn_MissionSkipCinematic()
    Local $l_h_Wait = TimerInit()
    While TimerDiff($l_h_Wait) < 60000
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_BsHolding() Then
            Msn_Log("Got the Spear of Archemorus.")
            $g_b_MsnBsCarry = True
            Return True
        EndIf
        If Game_GetGameInfo("IsCinematic") Then
            Msn_MissionSkipCinematic()
        ElseIf GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
        ElseIf Msn_BsSpearOnGround() <> 0 Then
            Msn_BsPickUpSpear()
        ElseIf Agent_GetDistanceToXY($MSN_BS_ARENA_X, $MSN_BS_ARENA_Y) > 300 Then
            ; Not in sight: back to the middle of the arena, where it stands
            Move($MSN_BS_ARENA_X, $MSN_BS_ARENA_Y, 0)
        EndIf
        Sleep(500)
    WEnd
    Msn_Log("Couldn't get the Spear of Archemorus in 60 s.")
    Return False
EndFunc

; Zhu Hanuku: drop the Spear on him, pick up and redrop till he's dead. True once he is.
Func Msn_BsKraken()
    $g_s_MsnMAt = "Zhu Hanuku"
    Msn_Log("At Zhu Hanuku: dropping the Spear on him till he's dead.")
    Local $l_h_Wait = TimerInit(), $l_h_Down = 0, $l_i_Drops = 0
    While TimerDiff($l_h_Wait) < $MSN_BS_KRAKEN_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Msn_BsEnded() Or Not Map_GetInstanceInfo("IsExplorable") Then Return Msn_BsEnded()
        If Game_GetGameInfo("IsCinematic") Then
            Msn_MissionSkipCinematic()
            ContinueLoop
        EndIf
        Local $l_i_Kraken = Msn_FindNpc($MSN_BS_KRAKEN, $MSN_BS_KRAKEN_X, $MSN_BS_KRAKEN_Y)
        If $l_i_Kraken <> 0 And Agent_GetAgentInfo($l_i_Kraken, "IsDead") Then
            Msn_Log("Zhu Hanuku's dead (" & $l_i_Drops & " Spear drops, " & Round(TimerDiff($l_h_Wait) / 1000) & " s).")
            $g_b_MsnBsCarry = False
            Return True
        EndIf
        Local $l_f_X = $MSN_BS_KRAKEN_X, $l_f_Y = $MSN_BS_KRAKEN_Y
        If $l_i_Kraken <> 0 Then
            $l_f_X = Agent_GetAgentInfo($l_i_Kraken, "X")
            $l_f_Y = Agent_GetAgentInfo($l_i_Kraken, "Y")
        EndIf
        If Msn_BsHolding() Then
            If $l_i_Kraken <> 0 And Agent_GetDistanceToXY($l_f_X, $l_f_Y) <= $MSN_BS_KRAKEN_NEAR Then
                Item_DropBundle()
                $g_f_MsnBsDropX = Agent_GetAgentInfo(-2, "X")
                $g_f_MsnBsDropY = Agent_GetAgentInfo(-2, "Y")
                $l_h_Down = TimerInit()
                $l_i_Drops += 1
            Else
                Move($l_f_X, $l_f_Y, 0)
            EndIf
        ElseIf $l_h_Down = 0 Or TimerDiff($l_h_Down) > $MSN_BS_REDROP_MS Then
            ; Up again (or not yet had: a death or the cinematic dropped it)
            If Msn_BsSpearOnGround() <> 0 Then
                Msn_BsPickUpSpear()
            ElseIf GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then
                $g_s_MsnFightHook = ""
                Msn_MissionFight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
                $g_s_MsnFightHook = "Msn_BsFight"
            EndIf
        EndIf
        Sleep(250)
    WEnd
    Msn_Log("Zhu Hanuku wasn't dead in " & Round($MSN_BS_KRAKEN_MS / 60000) & " min.")
    Return False
EndFunc

Func Msn_BsHolding()
    ; Any bundle: the Spear's the only one here, and in hand it may not read as model 6102 (the read model is logged)
    If Item_GetInventoryInfo("BundlePtr") = 0 Then Return False
    Local $l_i_Model = Item_GetInventoryInfo("BundleModelID")
    If $l_i_Model <> $g_i_MsnBsHeldModel Then
        If $l_i_Model <> $MSN_BS_SPEAR Then Msn_Log("Holding the Spear as item model " & $l_i_Model & " (not " & $MSN_BS_SPEAR & ").")
        $g_i_MsnBsHeldModel = $l_i_Model
    EndIf
    Return True
EndFunc

; Agent id of the Spear on the ground within 3000 of us, or 0
Func Msn_BsSpearOnGround()
    Local $l_a_Items = Item_GetItemArray()
    If Not IsArray($l_a_Items) Then Return 0
    Local $l_i_Best = 0, $l_f_Best = 3000
    For $l_i_Idx = 1 To $l_a_Items[0]
        Local $l_i_Model = Item_GetItemInfoByPtr($l_a_Items[$l_i_Idx], "ModelID")
        If $l_i_Model <> $MSN_BS_SPEAR And $l_i_Model <> $g_i_MsnBsHeldModel Then ContinueLoop
        Local $l_i_Agent = Item_GetItemInfoByPtr($l_a_Items[$l_i_Idx], "AgentID")
        If $l_i_Agent = 0 Then ContinueLoop ; not on the ground
        If Agent_GetDistance($l_i_Agent) >= $l_f_Best Then ContinueLoop
        $l_f_Best = Agent_GetDistance($l_i_Agent)
        $l_i_Best = $l_i_Agent
    Next
    Return $l_i_Best
EndFunc

; The Spear back in hand. True once held. Not seen: searched again where last dropped (a fight can take us 3000 off), a
; few times before giving up.
Func Msn_BsPickUpSpear()
    If Msn_BsHolding() Then Return True
    Local Const $l_i_Tries = 5
    For $l_i_Try = 1 To $l_i_Tries
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        Local $l_i_Spear = Msn_BsSpearOnGround()
        If $l_i_Spear = 0 And ($g_f_MsnBsDropX <> 0 Or $g_f_MsnBsDropY <> 0) Then
            Msn_Log("Can't see the Spear — back to where it was dropped to look (try " & $l_i_Try & " of " & $l_i_Tries & ").")
            Msn_WalkUpTo($g_f_MsnBsDropX, $g_f_MsnBsDropY, $l_i_Try)
            $l_i_Spear = Msn_BsSpearOnGround()
        EndIf
        If $l_i_Spear = 0 Then
            Msn_Log("Can't see the Spear on the ground (try " & $l_i_Try & " of " & $l_i_Tries & ").")
            Sleep(2000)
            ContinueLoop
        EndIf
        If $l_i_Try > 1 Then Msn_Log("Picking the Spear up again (try " & $l_i_Try & " of " & $l_i_Tries & ").")
        Item_PickUpItem($l_i_Spear)
        Local $l_h_Wait = TimerInit(), $l_i_Limit = 10000 + Agent_GetDistance($l_i_Spear) * 7
        While TimerDiff($l_h_Wait) < $l_i_Limit
            If Msn_BsHolding() Then Return True
            If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
            Sleep(250)
        WEnd
    Next
    Msn_Log("Couldn't pick the Spear back up.")
    Return False
EndFunc

Func Msn_BsHasObjective($a_i_ID)
    For $l_i_Idx = 0 To Mission_GetObjectiveCount() - 1
        If Mission_GetObjectiveInfo($l_i_Idx, "ObjectiveID") = $a_i_ID Then Return True
    Next
    Return False
EndFunc

; Out of the mission (the outpost is the same map, where a defeat puts us)
Func Msn_BsEnded()
    Return Map_GetMapID() <> $MSN_BS_MAP And Map_GetMapID() <> 0
EndFunc
