#include-once

; The Eternal Grove (Zaishen Mission), map 222.
; - Twelve Tree Singers (npc 3429) round three Forever Trees; Master's = all twelve alive.
; - Party split at the two gates (us + heroes 1-2 south, heroes 4-7 north); Ritualist (slot 3) in the middle of the
;   trees so its spirits (range 2500) reach all twelve singers. From the south gate they don't.
; - Ritualist: skills 1-2 always up, spirits 3/4/6/7 up, skill 8 (energy) after laying spirits; skill 5 unused.
; - Dunkoro heals the south tree's singers, Ogden the north's, either the west's; singers first, then the party.
; - Luxons: six Siege Turtles (npc 3619) come in turn to west/south/north spots; go out for each, then back.
;   The cinematic doesn't always come on its own: once all should have come, hunt the rest down.
; - Afflicted waves at both gates: groups help each other back and forth (never one-shot); last wave (bosses
;   Xenxo and Senku north) fought all together, unflagged.

Global Const $MSN_EG_MAP = 222 ; the outpost's and the mission's
Global Const $MSN_EG_ATTEMPTS = 2
Global Const $MSN_EG_SINGER = 3429, $MSN_EG_TURTLE = 3619
Global Const $MSN_EG_SINGERS = 12
; The Forever Trees: 0 south, 1 west, 2 north
Global Const $g_a_MsnEgTrees[3][2] = [[8879, 6251], [7073, 7688], [8999, 9557]]
Global Const $g_a_MsnEgTreeName[3] = ["south", "west", "north"]
; Our south-gate spot and each hero's (hero n in row n - 1); hero 3's is for when the Ritualist isn't hero 3
Global Const $MSN_EG_HOME_X = 7509, $MSN_EG_HOME_Y = 6397
Global Const $g_a_MsnEgSpots[7][2] = [[7456, 5970], [7127, 6391], [7402, 6176], [7194, 8931], [7383, 8981], [7482, 9224], [7580, 9408]]
Global Const $MSN_EG_SOUTH_Y = 7700 ; a spot south of this is the south gate's group
; The Ritualist's spot (middle of the trees) and how near it must be before laying spirits
Global Const $MSN_EG_MID_X = 8317, $MSN_EG_MID_Y = 7832, $MSN_EG_MID_NEAR = 300
Global Const $MSN_EG_SPIRIT_NEAR = 600 ; a new spirit this near after the cast is that cast's
; Tree healing: singer health threshold, flag distance, and back-to-spot delay
Global Const $MSN_EG_HURT = 0.9, $MSN_EG_HEAL_NEAR = 900, $MSN_EG_HEAL_STAND = 700, $MSN_EG_BACK_MS = 2000
Global Const $MSN_EG_TICK_MS = 1000
; Luxons: foes this near the south gate are gone for; after $MSN_EG_SWEEP_MS any foe in sight, else sweep the turtles' spots
Global Const $MSN_EG_GATE = 2000
Global Const $MSN_EG_SWEEP_MS = 13 * 60000, $MSN_EG_LUXON_MS = 35 * 60000
Global Const $MSN_EG_STAGE_MIN = 120000 ; a cinematic before this is the opening one, not the Luxons beaten
Global Const $g_a_MsnEgSweep[4][2] = [[4480, 7470], [7720, 3460], [7890, 11880], [2900, 7550]]
; The Afflicted: fought within this of the south gate
Global Const $MSN_EG_HOLD = 1500, $MSN_EG_LEASH = 1800, $MSN_EG_AFFLICTED_MS = 30 * 60000
; Msn_EgGates: north foes counted within $MSN_EG_HOLD of the north spots; a gate clear after $MSN_EG_CLEAR_MS empty;
; helper offsets round us at the other gate (north group heroes 4-7, south group heroes 1-3)
Global Const $MSN_EG_NORTH_X = 7410, $MSN_EG_NORTH_Y = 9136, $MSN_EG_NORTH_LEFT = 1, $MSN_EG_CLEAR_MS = 3000
Global Const $g_a_MsnEgHelpAt[4][2] = [[-250, -200], [250, -200], [-250, 100], [250, 100]]
Global Const $g_a_MsnEgNorthAt[3][2] = [[-250, -250], [250, -250], [0, -450]]
Global Const $MSN_EG_LAST_BOSSES = 2 ; this many bosses in sight = last wave (wave 2's Maaka comes alone)

; Msn_EgRoles: the Ritualist's hero number; the monks' (0 south, 1 north) and their heal slots
Global $g_i_MsnEgRit = 0
Global $g_a_MsnEgMonk[2] = [0, 0], $g_a_MsnEgHeals[2] = ["", ""]
Global $g_a_MsnEgHealing[2] = [False, False], $g_a_MsnEgQuiet[2] = [0, 0], $g_a_MsnEgHealAt[2][2]
Global $g_b_MsnEgOut = False ; out hunting: the south group follows us
; Msn_EgGates state: -1 not Afflicted yet, 0 each at its own, 1 north helping south, 2 south helping north;
; since when each gate's been clear (0: not)
Global $g_i_MsnEgAt = -1, $g_h_MsnEgClearS = 0, $g_h_MsnEgClearN = 0
Global $g_b_MsnEgLast = False ; last wave at one gate: all together, unflagged
; Ritualist spirits by slot [agent id, model]; the slot whose cast is awaited, since when, spirits there before ("|" sep)
Global $g_a_MsnEgSpirit[9][2], $g_i_MsnEgPending = 0, $g_h_MsnEgPending = 0, $g_s_MsnEgBefore = ""
Global $g_h_MsnEgTick = 0, $g_i_MsnEgSingers = $MSN_EG_SINGERS

Func Msn_RunEternalGrove()
    If Not Msn_TravelInto($MSN_EG_MAP, "The Eternal Grove") Then Return False
    If Not Msn_SetMissionMode() Then Return False

    For $l_i_Attempt = 1 To Msn_Attempts($MSN_EG_ATTEMPTS)
        Msn_NowAttempt($l_i_Attempt, Msn_Attempts($MSN_EG_ATTEMPTS))
        If Msn_ShouldStop() Then Return False
        Msn_Log("Entering The Eternal Grove (go " & $l_i_Attempt & " of " & Msn_Attempts($MSN_EG_ATTEMPTS) & ").")
        Msn_Log("Waiting 3 s for the outpost to settle.")
        Sleep(3000)
        If Not Msn_EnterMission() Then
            Msn_Log("Didn't get into the mission.")
            Return False
        EndIf
        Sleep(2000)
        If Msn_EgMission() Then Return True
        If Msn_ShouldStop() Then Return False
        ; Failed: back to the outpost for another go
        Msn_LeaveMission($MSN_EG_MAP)
    Next
    Return False
EndFunc

; The mission. True once it's ended with a singer alive.
Func Msn_EgMission()
    Msn_MissionStart()
    $g_s_MsnFightTick = "Msn_EgTick" ; Ritualist and monks handled during fights too
    Local $l_b_Done = Msn_EgSteps()
    $g_s_MsnFightTick = ""
    $g_i_MsnLeashR = 0
    If Not $l_b_Done And Msn_PartyWiped() Then Msn_Log("The party died — the mission failed.")
    Return $l_b_Done
EndFunc

Func Msn_EgSteps()
    Msn_EgRoles()
    $g_b_MsnEgOut = False
    $g_i_MsnEgAt = -1
    $g_b_MsnEgLast = False
    Msn_EgFlagAll()
    If Not Msn_EgLuxons() Then Return Msn_EgDone()
    Msn_EgAfflicted()
    Return Msn_EgDone()
EndFunc

; Out of the mission: done unless wiped or all singers dead. Waits out the cinematic and load, up to 30 s.
Func Msn_EgDone()
    If Msn_PartyWiped() Then Return False
    If Not Msn_EgOut() And Not Game_GetGameInfo("IsCinematic") Then Return False
    Local $l_h_Wait = TimerInit()
    While (Map_GetInstanceInfo("IsLoading") Or Not Msn_EgOut()) And TimerDiff($l_h_Wait) < 30000
        If Game_GetGameInfo("IsCinematic") Then Cinematic_SkipCinematic()
        Sleep(500)
    WEnd
    If $g_i_MsnEgSingers = 0 Then
        Msn_Log("Every Tree Singer died — the mission failed.")
        Return False
    EndIf
    Return True
EndFunc

; Out of the mission's explorable map (done, or failed)
Func Msn_EgOut()
    Return Map_GetMapID() <> $MSN_EG_MAP Or Not Map_GetInstanceInfo("IsExplorable")
EndFunc

; ---- Who does what ----

; Ritualist: hero 3, else whichever hero has Recuperation or Shelter. Monks: Dunkoro south, Ogden north, else a
; Monk of that group. Heal slots: an ally heal on its bar (not Cure Hex, which only heals on a hex).
Func Msn_EgRoles()
    Local $l_i_Heroes = Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
    $g_i_MsnEgRit = 0
    If $l_i_Heroes >= 3 And Agent_GetAgentInfo(Party_GetMyPartyHeroInfo(3, "AgentID"), "Primary") = $GC_I_PROFESSION_RITUALIST Then $g_i_MsnEgRit = 3
    For $l_i_Hero = 1 To $l_i_Heroes
        If $g_i_MsnEgRit <> 0 Then ExitLoop
        If Msn_IsSlotOf($l_i_Hero, $GC_I_SKILL_ID_RECUPERATION) > 0 Or Msn_IsSlotOf($l_i_Hero, $GC_I_SKILL_ID_SHELTER) > 0 Then $g_i_MsnEgRit = $l_i_Hero
    Next
    $g_a_MsnEgMonk[0] = 0
    $g_a_MsnEgMonk[1] = 0
    For $l_i_Hero = 1 To $l_i_Heroes
        Local $l_i_ID = Party_GetMyPartyHeroInfo($l_i_Hero, "HeroID")
        If $l_i_ID = $GC_I_HERO_ID_DUNKORO Then $g_a_MsnEgMonk[0] = $l_i_Hero
        If $l_i_ID = $GC_I_HERO_ID_OGDEN_STONEHEALER Then $g_a_MsnEgMonk[1] = $l_i_Hero
    Next
    For $l_i_Hero = 1 To $l_i_Heroes
        If $l_i_Hero = $g_i_MsnEgRit Or $l_i_Hero = $g_a_MsnEgMonk[0] Or $l_i_Hero = $g_a_MsnEgMonk[1] Then ContinueLoop
        If Agent_GetAgentInfo(Party_GetMyPartyHeroInfo($l_i_Hero, "AgentID"), "Primary") <> $GC_I_PROFESSION_MONK Then ContinueLoop
        Local $l_i_Side = Msn_EgSouth($l_i_Hero) ? 0 : 1
        If $g_a_MsnEgMonk[$l_i_Side] = 0 Then $g_a_MsnEgMonk[$l_i_Side] = $l_i_Hero
    Next
    For $l_i_Side = 0 To 1
        $g_a_MsnEgHeals[$l_i_Side] = ""
        $g_a_MsnEgHealing[$l_i_Side] = False
        $g_a_MsnEgQuiet[$l_i_Side] = 0
        Local $l_s_Tree = $l_i_Side = 0 ? "south" : "north"
        If $g_a_MsnEgMonk[$l_i_Side] = 0 Then
            Msn_Log("No Monk for the " & $l_s_Tree & " tree — its Tree Singers won't be healed on purpose.")
            ContinueLoop
        EndIf
        Local $l_s_Names = ""
        For $l_i_Slot = 1 To 8
            Local $l_i_Skill = Skill_GetSkillbarInfo($l_i_Slot, "SkillID", $g_a_MsnEgMonk[$l_i_Side])
            If $l_i_Skill = 0 Or Not Skill_CanHealOtherEffect2($l_i_Skill) Then ContinueLoop
            If Skill_HasEffect2Flag($l_i_Skill, $GC_I_SKILL_EFFECT2_HEX_REMOVAL) Then ContinueLoop
            Local $l_i_Target = Skill_GetSkillInfo($l_i_Skill, "Target")
            If $l_i_Target <> $GC_I_SKILL_TARGET_ALLY And $l_i_Target <> $GC_I_SKILL_TARGET_OTHER_ALLY Then ContinueLoop
            $g_a_MsnEgHeals[$l_i_Side] &= "|" & $l_i_Slot
            $l_s_Names &= ($l_s_Names = "" ? "" : ", ") & Msn_EgSkillName($l_i_Skill)
        Next
        If $l_s_Names = "" Then
            Msn_Log("Hero " & $g_a_MsnEgMonk[$l_i_Side] & " (the " & $l_s_Tree & " tree's Monk) has no heal for another ally on its bar — it can't heal the Tree Singers.")
        Else
            Msn_Log("Hero " & $g_a_MsnEgMonk[$l_i_Side] & " heals the " & $l_s_Tree & " and west Tree Singers with " & $l_s_Names & ".")
        EndIf
    Next
    If $g_i_MsnEgRit = 0 Then
        Msn_Log("No Ritualist with Recuperation or Shelter — no spirits in the middle of the trees.")
    Else
        Msn_Log("Hero " & $g_i_MsnEgRit & " (the Ritualist) to the middle of the trees, its spirits kept up there.")
    EndIf
    For $l_i_Slot = 0 To 8
        $g_a_MsnEgSpirit[$l_i_Slot][0] = 0
        $g_a_MsnEgSpirit[$l_i_Slot][1] = 0
    Next
    $g_i_MsnEgPending = 0
    $g_h_MsnEgTick = 0
    $g_i_MsnEgSingers = $MSN_EG_SINGERS
EndFunc

; Hero n's spot is the south gate's (the Ritualist isn't in either group)
Func Msn_EgSouth($a_i_Hero)
    If $a_i_Hero < 1 Or $a_i_Hero > UBound($g_a_MsnEgSpots) Then Return False
    Return $g_a_MsnEgSpots[$a_i_Hero - 1][1] < $MSN_EG_SOUTH_Y
EndFunc

; Hero to its place: Ritualist the middle; south group follows us out hunting; helpers round us at the other gate.
; A monk off healing a singer stays put.
Func Msn_EgFlagHome($a_i_Hero)
    If $g_b_MsnEgLast Then
        Party_CancelHero($a_i_Hero)
        Sleep(100)
        Return
    EndIf
    If $a_i_Hero = $g_a_MsnEgMonk[0] And $g_a_MsnEgHealing[0] Then Return
    If $a_i_Hero = $g_a_MsnEgMonk[1] And $g_a_MsnEgHealing[1] Then Return
    If $a_i_Hero = $g_i_MsnEgRit Then
        Party_CommandHero($a_i_Hero, $MSN_EG_MID_X, $MSN_EG_MID_Y)
    ElseIf $g_b_MsnEgOut And Msn_EgSouth($a_i_Hero) Then
        Party_CancelHero($a_i_Hero)
    ElseIf $g_i_MsnEgAt = 1 And Not Msn_EgSouth($a_i_Hero) And $a_i_Hero - 4 >= 0 And $a_i_Hero - 4 < UBound($g_a_MsnEgHelpAt) Then
        Party_CommandHero($a_i_Hero, $MSN_EG_HOME_X + $g_a_MsnEgHelpAt[$a_i_Hero - 4][0], $MSN_EG_HOME_Y + $g_a_MsnEgHelpAt[$a_i_Hero - 4][1])
    ElseIf $g_i_MsnEgAt = 2 And Msn_EgSouth($a_i_Hero) And $a_i_Hero <= UBound($g_a_MsnEgNorthAt) Then
        Party_CommandHero($a_i_Hero, $MSN_EG_NORTH_X + $g_a_MsnEgNorthAt[$a_i_Hero - 1][0], $MSN_EG_NORTH_Y + $g_a_MsnEgNorthAt[$a_i_Hero - 1][1])
    ElseIf $a_i_Hero <= UBound($g_a_MsnEgSpots) Then
        Party_CommandHero($a_i_Hero, $g_a_MsnEgSpots[$a_i_Hero - 1][0], $g_a_MsnEgSpots[$a_i_Hero - 1][1])
    EndIf
    Sleep(100)
EndFunc

Func Msn_EgFlagAll()
    For $l_i_Hero = 1 To Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
        Msn_EgFlagHome($l_i_Hero)
    Next
EndFunc

; Out hunting (True: south heroes follow us) or back at the south gate (False)
Func Msn_EgSetOut($a_b_Out)
    If $g_b_MsnEgOut = $a_b_Out Then Return
    $g_b_MsnEgOut = $a_b_Out
    For $l_i_Hero = 1 To Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
        If $l_i_Hero <> $g_i_MsnEgRit And Msn_EgSouth($l_i_Hero) Then Msn_EgFlagHome($l_i_Hero)
    Next
    If Not $a_b_Out Then Msn_Log("Back at the south gate — its heroes to their spots.")
EndFunc

Func Msn_EgSkillName($a_i_Skill)
    If $a_i_Skill > 0 And $a_i_Skill < $GC_I_SKILL_DATA_ROWS And $GC_AMX2_SKILL_DATA[$a_i_Skill][0] = $a_i_Skill Then Return $GC_AMX2_SKILL_DATA[$a_i_Skill][1]
    Return "skill " & $a_i_Skill
EndFunc

; ---- The Ritualist and the monks, about once a second (fights too, via $g_s_MsnFightTick) ----

Func Msn_EgTick()
    If $g_h_MsnEgTick <> 0 And TimerDiff($g_h_MsnEgTick) < $MSN_EG_TICK_MS Then Return False
    $g_h_MsnEgTick = TimerInit()
    Msn_EgRit()
    Msn_EgMonk(0)
    Msn_EgMonk(1)
    Msn_EgCountSingers()
    Msn_EgGates()
    Return False
EndFunc

; Singer losses logged, only near the grove (far trees' singers are out of sight when out hunting)
Func Msn_EgCountSingers()
    If Agent_GetDistanceToXY($MSN_EG_MID_X, $MSN_EG_MID_Y) > 3000 Then Return
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return
    Local $l_i_Alive = 0
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "PlayerNumber") <> $MSN_EG_SINGER Then ContinueLoop
        If Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "IsDead") Or Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "HP") <= 0 Then ContinueLoop
        $l_i_Alive += 1
    Next
    If $l_i_Alive = 0 And $g_i_MsnEgSingers > 2 Then Return ; a bad read, not three dying at once
    If $l_i_Alive < $g_i_MsnEgSingers Then Msn_Log("A Tree Singer died — " & $l_i_Alive & " of " & $MSN_EG_SINGERS & " left.")
    $g_i_MsnEgSingers = $l_i_Alive
EndFunc

; The tree (0 south, 1 west, 2 north) nearest the spot
Func Msn_EgTreeOf($a_f_X, $a_f_Y)
    Local $l_i_Best = 0, $l_f_Best = 1e12
    For $l_i_Tree = 0 To 2
        Local $l_f_Dist = ComputeDistance($a_f_X, $a_f_Y, $g_a_MsnEgTrees[$l_i_Tree][0], $g_a_MsnEgTrees[$l_i_Tree][1])
        If $l_f_Dist < $l_f_Best Then
            $l_f_Best = $l_f_Dist
            $l_i_Best = $l_i_Tree
        EndIf
    Next
    Return $l_i_Best
EndFunc

; Agent id of the most hurt living singer of this tree at $MSN_EG_HURT or less, or 0
Func Msn_EgHurtSinger($a_i_Tree)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return 0
    Local $l_i_Best = 0, $l_f_Best = $MSN_EG_HURT
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "PlayerNumber") <> $MSN_EG_SINGER Or Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "IsDead") Then ContinueLoop
        Local $l_f_HP = Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "HP")
        If $l_f_HP <= 0 Or $l_f_HP > $l_f_Best Then ContinueLoop
        If Msn_EgTreeOf(Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "X"), Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Y")) <> $a_i_Tree Then ContinueLoop
        $l_f_Best = $l_f_HP
        $l_i_Best = Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "ID")
    Next
    Return $l_i_Best
EndFunc

; A monk (0 south, 1 north): heals its tree's most hurt singer, else the west's; flagged over when out of reach
Func Msn_EgMonk($a_i_Side)
    If $g_b_MsnEgLast Then Return ; last wave: with us, unflagged
    Local $l_i_Hero = $g_a_MsnEgMonk[$a_i_Side]
    If $l_i_Hero = 0 Or $g_a_MsnEgHeals[$a_i_Side] = "" Then Return
    Local $l_i_Me = Party_GetMyPartyHeroInfo($l_i_Hero, "AgentID")
    If $l_i_Me = 0 Or Agent_GetAgentInfo($l_i_Me, "IsDead") Then Return
    Local $l_i_Tree = $a_i_Side = 0 ? 0 : 2
    Local $l_i_Singer = Msn_EgHurtSinger($l_i_Tree)
    If $l_i_Singer = 0 Then
        $l_i_Tree = 1
        $l_i_Singer = Msn_EgHurtSinger($l_i_Tree)
    EndIf
    If $l_i_Singer = 0 Then
        If Not $g_a_MsnEgHealing[$a_i_Side] Then Return
        If $g_a_MsnEgQuiet[$a_i_Side] = 0 Then $g_a_MsnEgQuiet[$a_i_Side] = TimerInit()
        If TimerDiff($g_a_MsnEgQuiet[$a_i_Side]) < $MSN_EG_BACK_MS Then Return
        $g_a_MsnEgHealing[$a_i_Side] = False
        Msn_EgFlagHome($l_i_Hero)
        Return
    EndIf
    $g_a_MsnEgQuiet[$a_i_Side] = 0
    Local $l_f_SX = Agent_GetAgentInfo($l_i_Singer, "X"), $l_f_SY = Agent_GetAgentInfo($l_i_Singer, "Y")
    If Not $g_a_MsnEgHealing[$a_i_Side] Then
        Msn_Log("Hero " & $l_i_Hero & " healing the " & $g_a_MsnEgTreeName[$l_i_Tree] & " tree's Tree Singers (one at " & Round(Agent_GetAgentInfo($l_i_Singer, "HP") * 100) & "%).")
        $g_a_MsnEgHealing[$a_i_Side] = True
        $g_a_MsnEgHealAt[$a_i_Side][0] = 0
        $g_a_MsnEgHealAt[$a_i_Side][1] = 0
    EndIf
    Local $l_f_MX = Agent_GetAgentInfo($l_i_Me, "X"), $l_f_MY = Agent_GetAgentInfo($l_i_Me, "Y")
    Local $l_f_Dist = ComputeDistance($l_f_MX, $l_f_MY, $l_f_SX, $l_f_SY)
    If $l_f_Dist > $MSN_EG_HEAL_NEAR Then
        ; Flagged to its side of the singer, in reach
        Local $l_f_X = $l_f_SX + ($l_f_MX - $l_f_SX) / $l_f_Dist * $MSN_EG_HEAL_STAND
        Local $l_f_Y = $l_f_SY + ($l_f_MY - $l_f_SY) / $l_f_Dist * $MSN_EG_HEAL_STAND
        If ComputeDistance($l_f_X, $l_f_Y, $g_a_MsnEgHealAt[$a_i_Side][0], $g_a_MsnEgHealAt[$a_i_Side][1]) > 300 Then
            Party_CommandHero($l_i_Hero, $l_f_X, $l_f_Y)
            $g_a_MsnEgHealAt[$a_i_Side][0] = $l_f_X
            $g_a_MsnEgHealAt[$a_i_Side][1] = $l_f_Y
        EndIf
        Return
    EndIf
    If Agent_GetAgentInfo($l_i_Me, "IsCasting") Then Return
    Local $l_a_Slots = StringSplit(StringTrimLeft($g_a_MsnEgHeals[$a_i_Side], 1), "|")
    For $l_i_Idx = 1 To $l_a_Slots[0]
        Local $l_i_Slot = Number($l_a_Slots[$l_i_Idx])
        If Not Skill_GetSkillbarInfo($l_i_Slot, "IsRecharged", $l_i_Hero) Then ContinueLoop
        Skill_UseHeroSkill($l_i_Hero, $l_i_Slot, $l_i_Singer)
        Return
    Next
EndFunc

; The Ritualist: skills 1-2 on itself; in the middle, spirits 3/4/6/7 kept up and skill 8 after each. One cast a turn;
; a spirit cast is waited on till its spirit shows (up to 6 s, else retried later).
Func Msn_EgRit()
    Local $l_i_Hero = $g_i_MsnEgRit
    If $l_i_Hero = 0 Then Return
    Local $l_i_Me = Party_GetMyPartyHeroInfo($l_i_Hero, "AgentID")
    If $l_i_Me = 0 Or Agent_GetAgentInfo($l_i_Me, "IsDead") Then
        $g_i_MsnEgPending = 0
        Return
    EndIf
    If Agent_GetAgentInfo($l_i_Me, "IsCasting") Then Return
    Local $l_f_X = Agent_GetAgentInfo($l_i_Me, "X"), $l_f_Y = Agent_GetAgentInfo($l_i_Me, "Y")
    If $g_i_MsnEgPending > 0 Then
        Local $l_i_New = Msn_EgNewSpirit($l_f_X, $l_f_Y)
        If $l_i_New <> 0 Then
            If $g_a_MsnEgSpirit[$g_i_MsnEgPending][1] = 0 Then Msn_Log("The Ritualist's spirit from skill " & $g_i_MsnEgPending & " is up in the middle.")
            $g_a_MsnEgSpirit[$g_i_MsnEgPending][0] = $l_i_New
            $g_a_MsnEgSpirit[$g_i_MsnEgPending][1] = Agent_GetAgentInfo($l_i_New, "PlayerNumber")
            $g_i_MsnEgPending = 0
            If Msn_EgRitReady(8) Then
                Skill_UseHeroSkill($l_i_Hero, 8, $l_i_Me)
                Return
            EndIf
        ElseIf TimerDiff($g_h_MsnEgPending) > 6000 Then
            $g_i_MsnEgPending = 0
        Else
            Return
        EndIf
    EndIf
    For $l_i_Slot = 1 To 2
        Local $l_i_Skill = Skill_GetSkillbarInfo($l_i_Slot, "SkillID", $l_i_Hero)
        If Not Msn_EgRitReady($l_i_Slot) Or Agent_GetAgentEffectInfo($l_i_Me, $l_i_Skill) <> 0 Then ContinueLoop
        Skill_UseHeroSkill($l_i_Hero, $l_i_Slot, $l_i_Me)
        Return
    Next
    If ComputeDistance($l_f_X, $l_f_Y, $MSN_EG_MID_X, $MSN_EG_MID_Y) > $MSN_EG_MID_NEAR Then Return
    Local $l_a_Spirits[4] = [3, 4, 6, 7]
    For $l_i_Idx = 0 To 3
        Local $l_i_Slot = $l_a_Spirits[$l_i_Idx]
        If Msn_EgSpiritUp($l_i_Slot) Or Not Msn_EgRitReady($l_i_Slot) Then ContinueLoop
        $g_s_MsnEgBefore = Msn_EgSpiritsBy($l_f_X, $l_f_Y)
        Skill_UseHeroSkill($l_i_Hero, $l_i_Slot, $l_i_Me)
        $g_i_MsnEgPending = $l_i_Slot
        $g_h_MsnEgPending = TimerInit()
        Return
    Next
EndFunc

; The Ritualist's skill in this slot is there and recharged
Func Msn_EgRitReady($a_i_Slot)
    If Skill_GetSkillbarInfo($a_i_Slot, "SkillID", $g_i_MsnEgRit) = 0 Then Return False
    Return Skill_GetSkillbarInfo($a_i_Slot, "IsRecharged", $g_i_MsnEgRit)
EndFunc

; Our living spirits (allegiance 4) within $MSN_EG_SPIRIT_NEAR of the spot, as "|id|" list
Func Msn_EgSpiritsBy($a_f_X, $a_f_Y)
    Local $l_s_Out = "|"
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return $l_s_Out
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Not Msn_EgIsSpirit($l_a_Agents[$l_i_Idx]) Then ContinueLoop
        If ComputeDistance($a_f_X, $a_f_Y, Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "X"), Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Y")) > $MSN_EG_SPIRIT_NEAR Then ContinueLoop
        $l_s_Out &= Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "ID") & "|"
    Next
    Return $l_s_Out
EndFunc

; Agent id of a spirit by the spot that wasn't there before the cast, or 0
Func Msn_EgNewSpirit($a_f_X, $a_f_Y)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return 0
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Not Msn_EgIsSpirit($l_a_Agents[$l_i_Idx]) Then ContinueLoop
        Local $l_i_ID = Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "ID")
        If StringInStr($g_s_MsnEgBefore, "|" & $l_i_ID & "|") Then ContinueLoop
        If ComputeDistance($a_f_X, $a_f_Y, Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "X"), Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Y")) > $MSN_EG_SPIRIT_NEAR Then ContinueLoop
        Return $l_i_ID
    Next
    Return 0
EndFunc

Func Msn_EgIsSpirit($a_p_Agent)
    If Agent_GetAgentInfo($a_p_Agent, "Allegiance") <> 4 Then Return False
    Return Not Agent_GetAgentInfo($a_p_Agent, "IsDead") And Agent_GetAgentInfo($a_p_Agent, "HP") > 0
EndFunc

; The slot's spirit is up: the one it laid still alive, or one of its kind in the middle. Never laid: not up.
Func Msn_EgSpiritUp($a_i_Slot)
    Local $l_i_Model = $g_a_MsnEgSpirit[$a_i_Slot][1]
    If $l_i_Model = 0 Then Return False
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return True
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "PlayerNumber") <> $l_i_Model Or Not Msn_EgIsSpirit($l_a_Agents[$l_i_Idx]) Then ContinueLoop
        If ComputeDistance($MSN_EG_MID_X, $MSN_EG_MID_Y, Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "X"), Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Y")) <= 1500 Then Return True
    Next
    Return False
EndFunc

; ---- The Luxons ----

; Nearest living foe to the spot within range (of a model, if given), or 0
Func Msn_EgNearestFoe($a_f_X, $a_f_Y, $a_i_Model, $a_f_Range)
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return 0
    Local $l_p_Best = 0, $l_f_Best = $a_f_Range
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If Not EnemyFilter($l_a_Agents[$l_i_Idx]) Then ContinueLoop
        If $a_i_Model <> 0 And Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "PlayerNumber") <> $a_i_Model Then ContinueLoop
        Local $l_f_Dist = ComputeDistance($a_f_X, $a_f_Y, Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "X"), Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "Y"))
        If $l_f_Dist > $l_f_Best Then ContinueLoop
        $l_f_Best = $l_f_Dist
        $l_p_Best = $l_a_Agents[$l_i_Idx]
    Next
    Return $l_p_Best
EndFunc

; Out toward the spot, the south group following
Func Msn_EgGoTo($a_f_X, $a_f_Y, $a_s_What)
    Msn_EgSetOut(True)
    $g_s_MsnMAt = $a_s_What
    Move($a_f_X, $a_f_Y, 0)
    Sleep(300)
EndFunc

; Back to the south gate; there, its heroes to their spots
Func Msn_EgGoHome()
    If Agent_GetDistanceToXY($MSN_EG_HOME_X, $MSN_EG_HOME_Y) > 250 Then
        $g_s_MsnMAt = "the south gate"
        Move($MSN_EG_HOME_X, $MSN_EG_HOME_Y, 0)
        Sleep(300)
        Return
    EndIf
    Msn_EgSetOut(False)
    Sleep(300)
EndFunc

; Hold the south gate through the Luxons: go for each turtle and any foe near the gate; later any foe, else sweep.
; True once the Luxons are beaten (cinematic) or out of time; False if dead, stopped or the mission ended.
Func Msn_EgLuxons()
    Msn_Log("The Luxons: holding the south gate, out for each Siege Turtle as it shows.")
    Local $l_h_Stage = TimerInit(), $l_i_Sweep = 0, $l_b_Sweeping = False, $l_i_Turtle = 0
    While TimerDiff($l_h_Stage) < $MSN_EG_LUXON_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Or Msn_EgOut() Then Return False
        If Game_GetGameInfo("IsCinematic") Then
            Msn_MissionSkipCinematic()
            If Msn_EgOut() Then Return False
            If TimerDiff($l_h_Stage) >= $MSN_EG_STAGE_MIN Then
                Msn_Log("The Luxons are beaten (" & Round(TimerDiff($l_h_Stage) / 60000, 1) & " min) — the Afflicted are coming.")
                Return True
            EndIf
            ContinueLoop
        EndIf
        Msn_EgTick()
        Local $l_f_X = Agent_GetAgentInfo(-2, "X"), $l_f_Y = Agent_GetAgentInfo(-2, "Y")
        If GetNumberOfFoesInRangeOfAgent(-2, $MSN_M_FIGHT_RANGE) > 0 Then
            Msn_MissionFight($l_f_X, $l_f_Y)
            ContinueLoop
        EndIf
        Local $l_p_Foe = Msn_EgNearestFoe($l_f_X, $l_f_Y, $MSN_EG_TURTLE, 1e9)
        If $l_p_Foe <> 0 Then
            Local $l_i_ID = Agent_GetAgentInfo($l_p_Foe, "ID")
            If $l_i_ID <> $l_i_Turtle Then Msn_Log("A Siege Turtle at " & Round(Agent_GetAgentInfo($l_p_Foe, "X")) & "," & Round(Agent_GetAgentInfo($l_p_Foe, "Y")) & " — going for it.")
            $l_i_Turtle = $l_i_ID
            Msn_EgGoTo(Agent_GetAgentInfo($l_p_Foe, "X"), Agent_GetAgentInfo($l_p_Foe, "Y"), "a Siege Turtle")
            ContinueLoop
        EndIf
        Local $l_b_Late = TimerDiff($l_h_Stage) > $MSN_EG_SWEEP_MS
        $l_p_Foe = Msn_EgNearestFoe($MSN_EG_HOME_X, $MSN_EG_HOME_Y, 0, $MSN_EG_GATE)
        If $l_p_Foe = 0 And $l_b_Late Then $l_p_Foe = Msn_EgNearestFoe($l_f_X, $l_f_Y, 0, 1e9)
        If $l_p_Foe <> 0 Then
            Msn_EgGoTo(Agent_GetAgentInfo($l_p_Foe, "X"), Agent_GetAgentInfo($l_p_Foe, "Y"), "the Luxons")
            ContinueLoop
        EndIf
        If $l_b_Late Then
            If Not $l_b_Sweeping Then Msn_Log("Nothing in sight and no cinematic yet — sweeping the turtles' spots for what's left.")
            $l_b_Sweeping = True
            If ComputeDistance($l_f_X, $l_f_Y, $g_a_MsnEgSweep[$l_i_Sweep][0], $g_a_MsnEgSweep[$l_i_Sweep][1]) < 300 Then $l_i_Sweep = Mod($l_i_Sweep + 1, UBound($g_a_MsnEgSweep))
            Msn_EgGoTo($g_a_MsnEgSweep[$l_i_Sweep][0], $g_a_MsnEgSweep[$l_i_Sweep][1], "the turtles' spots")
            ContinueLoop
        EndIf
        Msn_EgGoHome()
    WEnd
    Msn_Log("No cinematic in " & Round($MSN_EG_LUXON_MS / 60000) & " min — holding the gates anyway.")
    Return True
EndFunc

; ---- The Afflicted ----

; Everyone to their spots, each group holding its gate and helping the other (Msn_EgGates), till the end or timeout
Func Msn_EgAfflicted()
    Msn_Log("The Afflicted: everyone to their spots, each group holding its gate.")
    Msn_EgSetOut(False)
    $g_i_MsnEgAt = 0
    $g_h_MsnEgClearS = 0
    $g_h_MsnEgClearN = 0
    $g_f_MsnLeashX = $MSN_EG_HOME_X
    $g_f_MsnLeashY = $MSN_EG_HOME_Y
    $g_i_MsnLeashR = $MSN_EG_LEASH
    Msn_EgFlagAll()
    Local $l_h_Stage = TimerInit()
    While TimerDiff($l_h_Stage) < $MSN_EG_AFFLICTED_MS
        If Msn_ShouldStop() Or Msn_MissionDown() Then ExitLoop
        If Msn_EgOut() Or Game_GetGameInfo("IsCinematic") Then ExitLoop
        Msn_EgTick()
        ; The leash moves with the gate (Msn_EgSetAt), so a fight at the other one is broken off
        Local $l_b_North = $g_i_MsnEgAt = 2
        Local $l_f_X = $l_b_North ? $MSN_EG_NORTH_X : $MSN_EG_HOME_X
        Local $l_f_Y = $l_b_North ? $MSN_EG_NORTH_Y : $MSN_EG_HOME_Y
        If Msn_FoesNear($l_f_X, $l_f_Y, $MSN_EG_HOLD) > 0 Then
            $g_s_MsnMAt = $l_b_North ? "the north gate" : "the south gate"
            Msn_MissionFight($l_f_X, $l_f_Y, $MSN_EG_HOLD)
            ContinueLoop
        EndIf
        If Not $l_b_North Then
            Msn_EgGoHome()
            ContinueLoop
        EndIf
        If Agent_GetDistanceToXY($l_f_X, $l_f_Y) > 250 Then Move($l_f_X, $l_f_Y, 0)
        Sleep(300)
    WEnd
    $g_b_MsnEgLast = False
    Msn_EgSetAt(0)
    $g_i_MsnEgAt = -1
    $g_i_MsnLeashR = 0
EndFunc

; The groups helping each other through the Afflicted, each tick: north group to the south gate when its own is down
; to its last foe; south group to the north gate when ours is clear. Back once the other's clear or foes come at its own.
Func Msn_EgGates()
    If $g_i_MsnEgAt < 0 Then Return
    Local $l_i_North = Msn_FoesNear($MSN_EG_NORTH_X, $MSN_EG_NORTH_Y, $MSN_EG_HOLD)
    Local $l_i_South = Msn_FoesNear($MSN_EG_HOME_X, $MSN_EG_HOME_Y, $MSN_EG_HOLD)
    If $l_i_South > 0 Then
        $g_h_MsnEgClearS = 0
    ElseIf $g_h_MsnEgClearS = 0 Then
        $g_h_MsnEgClearS = TimerInit()
    EndIf
    If $l_i_North > 0 Then
        $g_h_MsnEgClearN = 0
    ElseIf $g_h_MsnEgClearN = 0 Then
        $g_h_MsnEgClearN = TimerInit()
    EndIf
    Local $l_b_SouthClear = $g_h_MsnEgClearS <> 0 And TimerDiff($g_h_MsnEgClearS) >= $MSN_EG_CLEAR_MS
    Local $l_b_NorthClear = $g_h_MsnEgClearN <> 0 And TimerDiff($g_h_MsnEgClearN) >= $MSN_EG_CLEAR_MS
    If $g_b_MsnEgLast Then Return
    ; Last wave with foes at one gate only: everyone there together
    If Msn_EgBosses() >= $MSN_EG_LAST_BOSSES Then
        If $l_i_North > 0 And $l_b_SouthClear Then Return Msn_EgLastWave(True)
        If $l_i_South > 0 And $l_b_NorthClear Then Return Msn_EgLastWave(False)
    EndIf
    Switch $g_i_MsnEgAt
        Case 0
            If $l_i_North <= $MSN_EG_NORTH_LEFT And $l_i_South > 0 Then
                Msn_Log("The north gate's down to " & $l_i_North & ", the south gate has " & $l_i_South & " — the north group to help at the south gate.")
                Msn_EgSetAt(1)
            ElseIf $l_b_SouthClear And $l_i_North > $MSN_EG_NORTH_LEFT Then
                Msn_Log("The south gate's clear, the north gate has " & $l_i_North & " — us and the south group to help at the north gate.")
                Msn_EgSetAt(2)
            EndIf
        Case 1
            If $l_i_North > $MSN_EG_NORTH_LEFT Then
                Msn_Log("Foes at the north gate — the north group back to it.")
                Msn_EgSetAt(0)
            ElseIf $l_b_SouthClear Then
                Msn_Log("The south gate's clear — the north group back to its gate.")
                Msn_EgSetAt(0)
            EndIf
        Case 2
            If $l_i_South > 0 Then
                Msn_Log("Foes at the south gate — us and the south group back to it.")
                Msn_EgSetAt(0)
            ElseIf $l_b_NorthClear Then
                Msn_Log("The north gate's clear — us and the south group back to ours.")
                Msn_EgSetAt(0)
            EndIf
    EndSwitch
EndFunc

; Living foe bosses in sight
Func Msn_EgBosses()
    Local $l_a_Agents = Agent_GetAgentArray($GC_I_AGENT_TYPE_LIVING)
    If Not IsArray($l_a_Agents) Then Return 0
    Local $l_i_Count = 0
    For $l_i_Idx = 1 To $l_a_Agents[0]
        If EnemyFilter($l_a_Agents[$l_i_Idx]) And Agent_GetAgentInfo($l_a_Agents[$l_i_Idx], "HasBossGlow") Then $l_i_Count += 1
    Next
    Return $l_i_Count
EndFunc

; Last wave at the north (True) or south (False) gate only: we go there, every hero unflagged; healing/gates over
Func Msn_EgLastWave($a_b_North)
    Msn_Log("The last wave, its bosses and the rest only at the " & ($a_b_North ? "north" : "south") & " gate — everyone there together, no one flagged.")
    $g_i_MsnEgAt = $a_b_North ? 2 : 0
    $g_f_MsnLeashX = $a_b_North ? $MSN_EG_NORTH_X : $MSN_EG_HOME_X
    $g_f_MsnLeashY = $a_b_North ? $MSN_EG_NORTH_Y : $MSN_EG_HOME_Y
    $g_b_MsnEgLast = True
    $g_a_MsnEgHealing[0] = False
    $g_a_MsnEgHealing[1] = False
    Msn_EgFlagAll()
EndFunc

; Who's where (0/1/2 as $g_i_MsnEgAt): the moving group flagged, our leash to our gate. Ritualist stays in the middle.
Func Msn_EgSetAt($a_i_At)
    If $g_i_MsnEgAt = $a_i_At Then Return
    Local $l_i_Was = $g_i_MsnEgAt
    $g_i_MsnEgAt = $a_i_At
    Local $l_b_North = $a_i_At = 2
    $g_f_MsnLeashX = $l_b_North ? $MSN_EG_NORTH_X : $MSN_EG_HOME_X
    $g_f_MsnLeashY = $l_b_North ? $MSN_EG_NORTH_Y : $MSN_EG_HOME_Y
    ; The north group moves in or out of 1, the south one in or out of 2
    Local $l_b_NorthGroup = ($l_i_Was = 1 Or $a_i_At = 1)
    Local $l_b_SouthGroup = ($l_i_Was = 2 Or $a_i_At = 2)
    For $l_i_Hero = 1 To Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
        If $l_i_Hero = $g_i_MsnEgRit Then ContinueLoop
        If Msn_EgSouth($l_i_Hero) ? $l_b_SouthGroup : $l_b_NorthGroup Then Msn_EgFlagHome($l_i_Hero)
    Next
EndFunc
