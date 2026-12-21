#include-once

; Imperial Sanctum (Zaishen Mission 972).
; - Kuunavang's temporary powers (npc 4015, dialog 0x1) left out for now; Mhenlo needn't be talked to.
; - No henchmen: Shiro teleports henchmen, which spawns more foes.
; - East along y -1500; Shiro's entrance cinematic by 4419,-1557, fought round 5250,-1500. His death ends the mission.
; - Shiro runner option (PvXwiki "Team - 2 Hero Any/A Imperial Sanctum Shiro Runner", $g_b_TeamShiroRunner): runner
;   build plus two Monk bonders with all but the signets off; bond after the entrance cinematic (it strips bonds),
;   bonders to the south corner, Shiro solo. Bonder 2 has no code on the page: made Mo/R from its attributes; bonder
;   1's code is 204 points, Divine Favor 4 -> 3. Wild Strike / Pain Inverter timing isn't scripted.
; - Seen working (HM) only with the runner on a Dervish and a dagger / TaO Ranger team; others untested.

Global Const $MSN_IS_MAP = 226 ; outpost and mission both
Global Const $MSN_IS_SHIRO = 4174, $MSN_IS_SHIRO_X = 5254, $MSN_IS_SHIRO_Y = -1463
Global Const $MSN_IS_ATTEMPTS = 2
; East to Shiro: recorded positions, straight-line gaps filled in
Global Const $g_a_MsnIsRoute[11][2] = [ _
    [-3823, -1392], [-2900, -1430], [-2131, -1474], [-1100, -1500], [-33, -1526], [758, -1535], _
    [1667, -1567], [2540, -1555], [3413, -1542], [4419, -1557], [5302, -1568] _
]

; ---- the Shiro runner ----
; Runner builds by primary profession ($g_a_MsnProfessionNames order; none for Elementalist)
Global Const $g_a_MsnIsRunnerTemplates[11] = ["", "OQcTEx++XyuQV0hx/5gRuMX8ACA", "OgcTc1u+XasWVMX0hx/5gRA6ACA", _
        "OwcS05PTOM+PDfGQylqi5iHQ", "OAdUQUT01/SOM+PCQqi5iylqQHQA", "OQdTAmO/ZSAy/Z/RuMXUV0A6ACA", "", _
        "OwBT0Z/8ZSAy/Z/RuMXUV0A6AC", "OAek0lfLIRqkcZuoq48EymDj/zBE", "OQeS05PTCQ+P7Pyl5iqiGQHQ", "Ogek0pq2KzakDDDzBjqY4G5F313F"]
; [hero, build]: 1 the Order of the Vampire bonder (Mo/N), 2 the Life Barrier one (Mo/R)
Global Const $g_a_MsnIsBonders[2][2] = [[$GC_I_HERO_ID_TAHLKORA, "OwQTQ4HDn4g6TexrkpcOUC"], [$GC_I_HERO_ID_DUNKORO, "OwIU44nCPMF67gOceyLll85A"]]
; [step, bonder (1, 2), skill, target (0: us, 1: bonder 1)]; a step's bonds are cast together. Bonder 1's Protective
; Bond must be first; Balthazar's Spirit on bonder 1 so Life Bond's damage gives it energy.
Global Const $g_a_MsnIsBonds[9][4] = [[1, 1, $GC_I_SKILL_ID_PROTECTIVE_BOND, 0], _
        [2, 1, $GC_I_SKILL_ID_ESSENCE_BOND, 0], [2, 2, $GC_I_SKILL_ID_ESSENCE_BOND, 0], _
        [3, 1, $GC_I_SKILL_ID_BALTHAZARS_SPIRIT, 0], [3, 2, $GC_I_SKILL_ID_PROTECTIVE_BOND, 0], _
        [4, 2, $GC_I_SKILL_ID_LIFE_BARRIER, 0], _
        [5, 1, $GC_I_SKILL_ID_LIFE_BOND, 0], [5, 2, $GC_I_SKILL_ID_STRENGTH_OF_HONOR, 0], _
        [6, 2, $GC_I_SKILL_ID_BALTHAZARS_SPIRIT, 1]]
; Bonders' spots for the fight, south of Shiro's arena
Global Const $g_a_MsnIsCorner[2][2] = [[4797, -3582], [4950, -3650]]
Global $g_a_MsnIsOff[0][2] ; [hero number, slot] of skills switched off, to switch back on

; True once the mission is completed. The runner's bonder skills, switched off in Team_Apply (not in the outpost: that
; breaks entry), are switched back on at the end.
Func Msn_RunImperialSanctum()
    Local $l_b_Done = Msn_IsRun()
    Msn_IsHeroesBack()
    Return $l_b_Done
EndFunc

Func Msn_IsRun()
    If Msn_CarryingOn($MSN_IS_MAP) Then
        If Msn_IsMission() Then Return True
        If Msn_ShouldStop() Then Return False
        Msn_LeaveMission($MSN_IS_MAP)
    EndIf
    If Not Msn_TravelInto($MSN_IS_MAP, "Imperial Sanctum") Then Return False
    If Not Msn_SetMissionMode() Then Return False

    For $l_i_Attempt = 1 To Msn_Attempts($MSN_IS_ATTEMPTS)
        Msn_NowAttempt($l_i_Attempt, Msn_Attempts($MSN_IS_ATTEMPTS))
        If Msn_ShouldStop() Then Return False
        Msn_Log("Entering Imperial Sanctum (go " & $l_i_Attempt & " of " & Msn_Attempts($MSN_IS_ATTEMPTS) & ").")
        Msn_Log("Waiting 3 s for the outpost to settle.")
        Sleep(3000)
        If Not Msn_EnterMission() Then
            Msn_Log("Didn't get into the mission.")
            Return False
        EndIf
        Sleep(2000)
        If Msn_IsMission() Then Return True
        If Msn_ShouldStop() Then Return False
        Msn_LeaveMission($MSN_IS_MAP)
    Next
    Return False
EndFunc

; True once the mission has ended (closing cinematic or out of the map).
Func Msn_IsMission()
    Msn_MissionStart()
    Local $l_b_Done = $g_b_TeamShiroRunner ? Msn_IsRunnerSteps() : Msn_IsSteps()
    $g_b_Vanquisher_TransitOnly = False
    If Not $l_b_Done And Msn_PartyWiped() Then Msn_Log("The party died — the mission failed.")
    Return $l_b_Done
EndFunc

Func Msn_IsSteps()
    If Msn_Step(1, "east to Shiro") Then
        Msn_Log("East to Shiro.")
        If Not Msn_MissionWalk($g_a_MsnIsRoute, 0, UBound($g_a_MsnIsRoute) - 1, "Sanctum route") Then Return Msn_IsEnded()
    EndIf
    If Msn_Step(2, "Shiro Tagachi") Then
        ; He hits hard: full strength first
        If Not Msn_PartyReady(60000) And (Msn_ShouldStop() Or Msn_MissionDown()) Then Return False
        If Not Msn_KillBoss($MSN_IS_SHIRO, $MSN_IS_SHIRO_X, $MSN_IS_SHIRO_Y, "Shiro Tagachi", $MSN_IS_MAP, 600000) Then Return Msn_IsEnded()
        If Not Msn_MissionAwaitEnd($MSN_IS_MAP, 120000) Then Return Msn_IsEnded()
    EndIf
    Return True
EndFunc

; The Shiro runner (Team tab's "Shiro runner team")
Func Msn_IsRunnerSteps()
    Local $l_i_B1 = Msn_IsHeroWith($GC_I_SKILL_ID_LIFE_BOND), $l_i_B2 = Msn_IsHeroWith($GC_I_SKILL_ID_LIFE_BARRIER)
    If $l_i_B1 = 0 Or $l_i_B2 = 0 Then
        Msn_Log("Shiro runner: no hero with Life Bond and one with Life Barrier on their bars — playing it the usual way.")
        Return Msn_IsSteps()
    EndIf
    Msn_IsQuietHeroes() ; catch any toggle that didn't take in Team_Apply
    If Msn_Step(1, "the run to the gate, past Shiro's entrance") Then
        ; Reconnected with Shiro in sight: entrance already past, don't run at him unbonded
        If $g_b_MsnJoinNearest And Msn_LivingModel($MSN_IS_SHIRO) <> 0 Then
            Msn_Log("Shiro's in sight already — past his entrance.")
        Else
            ; Drunken Master (faster when drunk) for the run; Master's Reward is tight
            Local $l_i_Master = Msn_IsMySlotOf($GC_I_SKILL_ID_DRUNKEN_MASTER)
            If $l_i_Master > 0 Then
                Msn_IsDrink()
                Skill_UseSkill($l_i_Master)
                Sleep(300)
            EndIf
            Msn_Log("Running to the gate (Shiro's cinematic), the bonders following.")
            Local $l_i_Cinematics = $g_i_MsnCinematics
            If Not Msn_MissionWalk($g_a_MsnIsRoute, 0, UBound($g_a_MsnIsRoute) - 2, "Sanctum run", 0) Then Return Msn_IsEnded()
            If Not Msn_IsPastEntrance($l_i_Cinematics) Then Return False
        EndIf
    EndIf
    If Msn_Step(2, "bonded, the bonders to the corner, Shiro alone") Then
        ; Reconnected with a bond gone: unflag the bonders so they come back in range
        If $g_b_MsnJoinNearest And Not Msn_IsBondsUp($l_i_B1, $l_i_B2) Then
            Msn_Log("A bond's gone after the reconnect — the bonders back in to put it up again.")
            Msn_GcUnflagHeroes()
        EndIf
        Return Msn_IsShiroAlone($l_i_B1, $l_i_B2)
    EndIf
    Return True
EndFunc

; Every listed bond that's on a bonder's bar is up
Func Msn_IsBondsUp($a_i_B1, $a_i_B2)
    Local $l_a_Bonder[2] = [$a_i_B1, $a_i_B2]
    For $l_i_Idx = 0 To UBound($g_a_MsnIsBonds) - 1
        Local $l_i_Hero = $l_a_Bonder[$g_a_MsnIsBonds[$l_i_Idx][1] - 1], $l_i_Skill = $g_a_MsnIsBonds[$l_i_Idx][2]
        If Msn_IsSlotOf($l_i_Hero, $l_i_Skill) = 0 Then ContinueLoop
        Local $l_i_On = $g_a_MsnIsBonds[$l_i_Idx][3] = 0 ? World_GetWorldInfo("MyID") : Party_GetMyPartyHeroInfo($a_i_B1, "AgentID")
        If Not Agent_GetAgentBondInfo(Party_GetMyPartyHeroInfo($l_i_Hero, "AgentID"), $l_i_Skill, $l_i_On, "HasBond") Then Return False
    Next
    Return True
EndFunc

; Bond, send the bonders to the corner, solo Shiro. False if the fight stopped short (unless the mission ended).
Func Msn_IsShiroAlone($a_i_B1, $a_i_B2)
    Msn_Log("Bonding you.")
    Msn_IsBond($a_i_B1, $a_i_B2)
    If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
    Msn_Log("Bonders off to the south corner — taking Shiro on alone.")
    Party_CommandHero($a_i_B1, $g_a_MsnIsCorner[0][0], $g_a_MsnIsCorner[0][1])
    Party_CommandHero($a_i_B2, $g_a_MsnIsCorner[1][0], $g_a_MsnIsCorner[1][1])
    Msn_IsDrink()
    $g_i_MsnIsB1 = $a_i_B1
    $g_i_MsnIsB2 = $a_i_B2
    $g_s_MsnFightTick = "Msn_IsBonderTick"
    Local $l_b_Killed = Msn_KillBoss($MSN_IS_SHIRO, $MSN_IS_SHIRO_X, $MSN_IS_SHIRO_Y, "Shiro Tagachi", $MSN_IS_MAP, 600000)
    $g_s_MsnFightTick = ""
    If Not $l_b_Killed Then Return Msn_IsEnded()
    If Not Msn_MissionAwaitEnd($MSN_IS_MAP, 120000) Then Return Msn_IsEnded()
    Return True
EndFunc

; Gets past Shiro's entrance cinematic ($a_i_Cinematics: count before the walk, which may have skipped it already).
; Commands sent during it are lost, and a late one would read as the mission's end.
Func Msn_IsPastEntrance($a_i_Cinematics)
    Local $l_i_Last = UBound($g_a_MsnIsRoute) - 1
    Local $l_h_Wait = TimerInit()
    While $g_i_MsnCinematics = $a_i_Cinematics And TimerDiff($l_h_Wait) < 20000
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Game_GetGameInfo("IsCinematic") Then
            Msn_MissionSkipCinematic()
            ExitLoop
        EndIf
        Move($g_a_MsnIsRoute[$l_i_Last][0], $g_a_MsnIsRoute[$l_i_Last][1], 0)
        Sleep(250)
    WEnd
    If $g_i_MsnCinematics = $a_i_Cinematics Then Msn_Log("No entrance cinematic seen in 20 s — going on.")
    $l_h_Wait = TimerInit()
    While Msn_LivingModel($MSN_IS_SHIRO) = 0 And TimerDiff($l_h_Wait) < 15000
        If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
        If Game_GetGameInfo("IsCinematic") Then Msn_MissionSkipCinematic()
        Sleep(250)
    WEnd
    Return True
EndFunc

; Fight tick (1/s): the bonders' manual skills, since their AI skills are off. Bonder 1: Blood Renewal, and Order of
; the Vampire while above half health (costs 17%). Bonder 2: Winnowing from the corner (spirit range reaches).
Global $g_i_MsnIsB1 = 0, $g_i_MsnIsB2 = 0, $g_h_MsnIsTick = 0
Func Msn_IsBonderTick()
    If $g_h_MsnIsTick <> 0 And TimerDiff($g_h_MsnIsTick) < 1000 Then Return
    $g_h_MsnIsTick = TimerInit()
    Local $l_i_B1 = Party_GetMyPartyHeroInfo($g_i_MsnIsB1, "AgentID")
    If $l_i_B1 <> 0 And Not Agent_GetAgentInfo($l_i_B1, "IsDead") Then
        Msn_IsHeroCast($g_i_MsnIsB1, $GC_I_SKILL_ID_BLOOD_RENEWAL, $l_i_B1)
        If Agent_GetAgentInfo($l_i_B1, "HP") > 0.5 Then Msn_IsHeroCast($g_i_MsnIsB1, $GC_I_SKILL_ID_ORDER_OF_THE_VAMPIRE, $l_i_B1)
    EndIf
    Local $l_i_B2 = Party_GetMyPartyHeroInfo($g_i_MsnIsB2, "AgentID")
    If $l_i_B2 <> 0 And Not Agent_GetAgentInfo($l_i_B2, "IsDead") Then Msn_IsHeroCast($g_i_MsnIsB2, $GC_I_SKILL_ID_WINNOWING, $l_i_B2, False)
EndFunc

; Casts a hero skill if on the bar and recharged; with $a_b_Effect, only if not already on the target
Func Msn_IsHeroCast($a_i_Hero, $a_i_Skill, $a_i_On, $a_b_Effect = True)
    Local $l_i_Slot = Msn_IsSlotOf($a_i_Hero, $a_i_Skill)
    If $l_i_Slot = 0 Or Not Skill_GetSkillbarInfo($l_i_Slot, "IsRecharged", $a_i_Hero) Then Return
    If Skill_GetSkillbarInfo($l_i_Slot, "Casting", $a_i_Hero) Then Return
    If $a_b_Effect And Agent_GetAgentEffectInfo($a_i_On, $a_i_Skill) <> 0 Then Return
    Skill_UseHeroSkill($a_i_Hero, $l_i_Slot, $a_i_On)
EndFunc

; Hero number with this skill on its bar, or 0
Func Msn_IsHeroWith($a_i_Skill)
    For $l_i_Hero = 1 To Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
        If Msn_IsSlotOf($l_i_Hero, $a_i_Skill) > 0 Then Return $l_i_Hero
    Next
    Return 0
EndFunc

Func Msn_IsSlotOf($a_i_Hero, $a_i_Skill)
    For $l_i_Slot = 1 To 8
        If Skill_GetSkillbarInfo($l_i_Slot, "SkillID", $a_i_Hero) = $a_i_Skill Then Return $l_i_Slot
    Next
    Return 0
EndFunc

; Switches off every hero skill but Blessed Signet and Signet of Devotion, noting them for later
Func Msn_IsQuietHeroes()
    For $l_i_Hero = 1 To Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
        For $l_i_Slot = 1 To 8
            Local $l_i_Skill = Skill_GetSkillbarInfo($l_i_Slot, "SkillID", $l_i_Hero)
            If $l_i_Skill = 0 Or $l_i_Skill = $GC_I_SKILL_ID_BLESSED_SIGNET Or $l_i_Skill = $GC_I_SKILL_ID_SIGNET_OF_DEVOTION Then ContinueLoop
            If Party_GetIsHeroSkillDisabled($l_i_Hero, $l_i_Slot) Then ContinueLoop
            Party_ToggleHeroSkillState($l_i_Hero, $l_i_Slot)
            Utils_ArrayAdd2D($g_a_MsnIsOff, $l_i_Hero, $l_i_Slot)
            Sleep(150)
        Next
    Next
EndFunc

; Re-enables the switched-off hero skills and unflags the bonders
Func Msn_IsHeroesBack()
    If UBound($g_a_MsnIsOff) = 0 Then Return
    Msn_GcUnflagHeroes()
    For $l_i_Idx = 0 To UBound($g_a_MsnIsOff) - 1
        Party_EnableHeroSkill($g_a_MsnIsOff[$l_i_Idx][0], $g_a_MsnIsOff[$l_i_Idx][1])
        Sleep(150)
    Next
    Local $l_a_None[0][2]
    $g_a_MsnIsOff = $l_a_None
    Msn_Log("The heroes' skills are back on.")
EndFunc

; Casts the bonds step by step, re-sending every 2.5 s till up; 12 s per step (low energy recovers via Blessed
; Signet). True once all are up.
Func Msn_IsBond($a_i_B1, $a_i_B2)
    Local $l_a_Bonder[2] = [$a_i_B1, $a_i_B2], $l_b_All = True, $l_h_Took = TimerInit()
    Local $l_i_Steps = $g_a_MsnIsBonds[UBound($g_a_MsnIsBonds) - 1][0]
    For $l_i_Step = 1 To $l_i_Steps
        ; This step's bonds: [hero number, slot, caster agent, skill, on agent, last cast timer]
        Local $l_a_Now[0][6]
        For $l_i_Idx = 0 To UBound($g_a_MsnIsBonds) - 1
            If $g_a_MsnIsBonds[$l_i_Idx][0] <> $l_i_Step Then ContinueLoop
            Local $l_i_Hero = $l_a_Bonder[$g_a_MsnIsBonds[$l_i_Idx][1] - 1], $l_i_Skill = $g_a_MsnIsBonds[$l_i_Idx][2]
            Local $l_i_Slot = Msn_IsSlotOf($l_i_Hero, $l_i_Skill)
            If $l_i_Slot = 0 Then ContinueLoop ; not on this bonder's bar
            Local $l_i_On = $g_a_MsnIsBonds[$l_i_Idx][3] = 0 ? World_GetWorldInfo("MyID") : Party_GetMyPartyHeroInfo($a_i_B1, "AgentID")
            ReDim $l_a_Now[UBound($l_a_Now) + 1][6]
            Local $l_i_Row = UBound($l_a_Now) - 1
            $l_a_Now[$l_i_Row][0] = $l_i_Hero
            $l_a_Now[$l_i_Row][1] = $l_i_Slot
            $l_a_Now[$l_i_Row][2] = Party_GetMyPartyHeroInfo($l_i_Hero, "AgentID")
            $l_a_Now[$l_i_Row][3] = $l_i_Skill
            $l_a_Now[$l_i_Row][4] = $l_i_On
            $l_a_Now[$l_i_Row][5] = 0
        Next
        Local $l_h_Wait = TimerInit(), $l_b_Up = False
        While Not $l_b_Up And TimerDiff($l_h_Wait) < 12000
            If Msn_ShouldStop() Or Msn_MissionDown() Then Return False
            $l_b_Up = True
            For $l_i_Row = 0 To UBound($l_a_Now) - 1
                If Agent_GetAgentBondInfo($l_a_Now[$l_i_Row][2], $l_a_Now[$l_i_Row][3], $l_a_Now[$l_i_Row][4], "HasBond") Then ContinueLoop
                $l_b_Up = False
                If $l_a_Now[$l_i_Row][5] = 0 Or TimerDiff($l_a_Now[$l_i_Row][5]) > 2500 Then
                    Skill_UseHeroSkill($l_a_Now[$l_i_Row][0], $l_a_Now[$l_i_Row][1], $l_a_Now[$l_i_Row][4])
                    $l_a_Now[$l_i_Row][5] = TimerInit()
                EndIf
            Next
            If Not $l_b_Up Then Sleep(200)
        WEnd
        For $l_i_Row = 0 To UBound($l_a_Now) - 1
            If Agent_GetAgentBondInfo($l_a_Now[$l_i_Row][2], $l_a_Now[$l_i_Row][3], $l_a_Now[$l_i_Row][4], "HasBond") Then ContinueLoop
            Msn_Log("Hero " & $l_a_Now[$l_i_Row][0] & "'s bond in slot " & $l_a_Now[$l_i_Row][1] & " didn't go up — going on without it.")
            $l_b_All = False
        Next
    Next
    Msn_Log(($l_b_All ? "Bonded" : "Bonding done") & " in " & Round(TimerDiff($l_h_Took) / 1000, 1) & " s.")
    Return $l_b_All
EndFunc

; Drinks alcohol if the bar has Drunken Master (full speed only when drunk)
Func Msn_IsDrink()
    If Msn_IsMySlotOf($GC_I_SKILL_ID_DRUNKEN_MASTER) = 0 Then Return
    For $l_i_Bag = 1 To 4
        For $l_i_Slot = 1 To Item_GetBagInfo($l_i_Bag, "Slots")
            Local $l_p_Item = Item_GetItemBySlot($l_i_Bag, $l_i_Slot)
            If $l_p_Item = 0 Then ContinueLoop
            Local $l_i_Model = Item_GetItemInfoByPtr($l_p_Item, "ModelID")
            For $l_i_Idx = 1 To $GC_AI_ALL_ALCOHOL[0]
                If $l_i_Model <> $GC_AI_ALL_ALCOHOL[$l_i_Idx] Then ContinueLoop
                Msn_Log("A drink for Drunken Master.")
                Item_UseItem($l_p_Item)
                Sleep(750)
                Return
            Next
        Next
    Next
    Msn_Log("No alcohol in the bags — Drunken Master without the drink.")
EndFunc

Func Msn_IsMySlotOf($a_i_Skill)
    For $l_i_Slot = 1 To 8
        If Skill_GetSkillbarInfo($l_i_Slot, "SkillID") = $a_i_Skill Then Return $l_i_Slot
    Next
    Return 0
EndFunc

; A step stopped: True if the mission is ending
Func Msn_IsEnded()
    If Msn_PartyWiped() Then Return False
    Return Game_GetGameInfo("IsCinematic") Or Map_GetMapID() <> $MSN_IS_MAP Or Map_GetInstanceInfo("IsOutpost")
EndFunc
