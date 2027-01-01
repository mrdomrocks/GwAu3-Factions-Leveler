#include-once

; Character profession flags, hero unlocks, and UtilityAI cache.

#Region Profession

; Return the character primary profession ID (1-10).
Func Leveler_PrimaryProfession()
	Local $l_i_Prof = Agent_GetAgentInfo(-2, "Primary")
	If $l_i_Prof >= 1 And $l_i_Prof <= 10 Then Return $l_i_Prof
	Return Party_GetPartyProfessionInfo(-2, "Primary")
EndFunc

; Return the assigned secondary profession ID, or 0 if unset.
Func Leveler_SecondaryProfession()
	Local $l_i_Prof = Agent_GetAgentInfo(-2, "Secondary")
	If $l_i_Prof >= 1 And $l_i_Prof <= 10 Then Return $l_i_Prof
	$l_i_Prof = Party_GetPartyProfessionInfo(-2, "Secondary")
	If $l_i_Prof >= 1 And $l_i_Prof <= 10 Then Return $l_i_Prof
	Return 0
EndFunc

; Profession ID 1-10 means it is assigned. #317 may still be in the log.
Func Leveler_HasSecondaryProfession()
	Local $l_i_Prof = Leveler_SecondaryProfession()
	Return $l_i_Prof >= 1 And $l_i_Prof <= 10
EndFunc

; True when primary profession is Mesmer.
Func Leveler_IsMesmer()
	Return Leveler_PrimaryProfession() = $GC_I_PROFESSION_MESMER
EndFunc

; The temple trip is done only after the Profession Changer dialogs have been sent.
; Unlock flags are not used to skip the trip. A shifted bitfield can look complete.
Func Leveler_RemainingSecondariesUnlocked()
	Return $g_b_SecondaryProfsTalked
EndFunc

#EndRegion Profession

#Region Heroes

; How many heroes are in the current party.
Func Leveler_HeroCount()
	Local $l_i_Count = Party_GetPartyContextInfo("HeroCount")
	If $l_i_Count > 0 Then Return $l_i_Count
	Return Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
EndFunc

; True when this hero id is already in the party.
Func Leveler_PartyHasHero($a_i_HeroID)
	If $a_i_HeroID <= 0 Then Return False
	Local $l_i_Count = Leveler_HeroCount()
	Local $i
	For $i = 1 To $l_i_Count
		If Party_GetMyPartyHeroInfo($i, "HeroID") = $a_i_HeroID Then Return True
	Next
	Return False
EndFunc

; True if Mox is in the party, can be added, or this character already reached EotN.
Func Leveler_HasMoxUnlocked()
	If $g_b_MoxUnlocked Then Return True
	If Leveler_PartyHasHero($GC_I_HERO_ID_MOX) Then
		$g_b_MoxUnlocked = True
		Return True
	EndIf
	If Leveler_IsOutpost() Then
		Party_AddHero($GC_I_HERO_ID_MOX)
		Sleep(800)
		If Leveler_PartyHasHero($GC_I_HERO_ID_MOX) Then
			$g_b_MoxUnlocked = True
			Return True
		EndIf
	EndIf
	Local $l_i_Map = Map_GetMapID()
	If Leveler_EotnUnlocked() Or Leveler_IsEotnMap($l_i_Map) Or $l_i_Map = $MAP_HOM Or $l_i_Map = $MAP_BOREAL Or $l_i_Map = $MAP_ICE_CLIFF Then
		$g_b_MoxUnlocked = True
		Return True
	EndIf
	If Leveler_HasIncompleteQuest($QUEST_AGAINST_DESTROYERS) Then
		$g_b_MoxUnlocked = True
		Return True
	EndIf
	Return False
EndFunc

; Add Mox. Stay False if the Bukdek dialog did not unlock him.
Func Leveler_ConfirmMoxInHeroList()
	If Leveler_HasMoxUnlocked() Then
		Out("[Step] Mox is already on the hero list")
		Return True
	EndIf
	Party_LeaveGroup(True)
	Sleep(500)
	Party_AddHero($GC_I_HERO_ID_MOX)
	Sleep(1500)
	If Leveler_PartyHasHero($GC_I_HERO_ID_MOX) Then
		$g_b_MoxUnlocked = True
		Out("[Step] Mox is in the hero list")
		Return True
	EndIf
	Out("[Step] Mox is not in the hero list after the unlock dialog")
	Return False
EndFunc

; Cure / Burden stay open until Mox or Olias can actually join the party.
Func Leveler_MoxOrOliasAvailable()
	If Leveler_PartyHasHero($GC_I_HERO_ID_MOX) Then
		$g_b_MoxUnlocked = True
		Return True
	EndIf
	If Leveler_PartyHasHero($GC_I_HERO_ID_OLIAS) Then
		$g_b_OliasUnlocked = True
		Return True
	EndIf
	If Not Leveler_IsOutpost() Then Return False
	Party_AddHero($GC_I_HERO_ID_MOX)
	Sleep(800)
	If Leveler_PartyHasHero($GC_I_HERO_ID_MOX) Then
		$g_b_MoxUnlocked = True
		Return True
	EndIf
	Party_AddHero($GC_I_HERO_ID_OLIAS)
	Sleep(800)
	If Leveler_PartyHasHero($GC_I_HERO_ID_OLIAS) Then
		$g_b_OliasUnlocked = True
		Return True
	EndIf
	Return False
EndFunc

; True if Olias is already in the party or can be added in this outpost.
Func Leveler_HasOliasUnlocked()
	If $g_b_OliasUnlocked Then Return True
	If Leveler_PartyHasHero($GC_I_HERO_ID_OLIAS) Then
		$g_b_OliasUnlocked = True
		Return True
	EndIf
	If Not Leveler_IsOutpost() Then Return False
	Party_AddHero($GC_I_HERO_ID_OLIAS)
	Sleep(800)
	If Leveler_PartyHasHero($GC_I_HERO_ID_OLIAS) Then
		$g_b_OliasUnlocked = True
		Return True
	EndIf
	Return False
EndFunc

; Add Olias. Stay False if the Kamadan reward did not unlock him.
Func Leveler_ConfirmOliasInHeroList()
	If Leveler_HasOliasUnlocked() Then
		Out("[Step] Olias is already on the hero list")
		Return True
	EndIf
	If Not Leveler_IsOutpost() Then Return False
	Party_LeaveGroup(True)
	Sleep(500)
	Party_AddHero($GC_I_HERO_ID_OLIAS)
	Sleep(1500)
	If Leveler_PartyHasHero($GC_I_HERO_ID_OLIAS) Then
		$g_b_OliasUnlocked = True
		Out("[Step] Olias is in the hero list")
		Return True
	EndIf
	Out("[Step] Olias is not in the hero list after the unlock dialog")
	Return False
EndFunc

; Gwen, Vekk, Ogden, and Mox or Olias.
Func Leveler_FillHeroTeam($a_b_Olias, ByRef $a_ai_Heroes, ByRef $a_as_Bars)
	Local $l_i_Fourth = $GC_I_HERO_ID_MOX
	Local $l_s_FourthBar = "OgCikys8wchuD4xb5VAAAAAA"
	If $a_b_Olias Then
		$l_i_Fourth = $GC_I_HERO_ID_OLIAS
		$l_s_FourthBar = "OABBYJ8YmVhmZCAAAA"
	EndIf
	Local $l_ai_Heroes[4] = [$GC_I_HERO_ID_GWEN, $GC_I_HERO_ID_VEKK, $GC_I_HERO_ID_OGDEN_STONEHEALER, $l_i_Fourth]
	Local $l_as_Bars[4] = [ _
			"OQhkAsC8gFKgGckjHFRUGCA", _
			"OgVDI8gsCawROeUEtZIA", _
			"OwUUMsG/E4GgMnZskzkIZQAA", _
			$l_s_FourthBar _
			]
	$a_ai_Heroes = $l_ai_Heroes
	$a_as_Bars = $l_as_Bars
EndFunc

; Party slot of this hero, or 0 when the hero is not in the party.
Func Leveler_PartyHeroIndex($a_i_HeroID)
	If $a_i_HeroID <= 0 Then Return 0
	Local $l_i_Count = Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
	If Leveler_HeroCount() > $l_i_Count Then $l_i_Count = Leveler_HeroCount()
	Local $i
	For $i = 1 To $l_i_Count
		If Party_GetMyPartyHeroInfo($i, "HeroID") = $a_i_HeroID Then Return $i
	Next
	Return 0
EndFunc

; True when this hero id belongs on the requested team.
Func Leveler_HeroIsWanted($a_i_HeroID, $a_b_Olias)
	If $a_i_HeroID = $GC_I_HERO_ID_GWEN Then Return True
	If $a_i_HeroID = $GC_I_HERO_ID_VEKK Then Return True
	If $a_i_HeroID = $GC_I_HERO_ID_OGDEN_STONEHEALER Then Return True
	If $a_b_Olias Then Return $a_i_HeroID = $GC_I_HERO_ID_OLIAS
	Return $a_i_HeroID = $GC_I_HERO_ID_MOX
EndFunc

; True when any skill slot on this hero bar is filled.
Func Leveler_HeroBarEquipped($a_i_HeroNumber)
	If $a_i_HeroNumber < 1 Then Return False
	Local $i
	For $i = 1 To 8
		If Skill_GetSkillbarInfo($i, "SkillID", $a_i_HeroNumber) <> 0 Then Return True
	Next
	Return False
EndFunc

; True when the player bar can stay as it is.
Func Leveler_PlayerBuildReady()
	If Not Leveler_IsOutpost() Then Return True
	If Leveler_LiveSkillBarEmpty() Then Return False
	If Leveler_InterruptSkillsUnlocked() And Not Leveler_TrainerSkillsOnBar() Then Return False
	Return True
EndFunc

; True when every wanted hero is in the party and no other hero is.
Func Leveler_HeroTeamInParty($a_b_Olias)
	Local $l_ai_Heroes[4]
	Local $l_as_Bars[4]
	Leveler_FillHeroTeam($a_b_Olias, $l_ai_Heroes, $l_as_Bars)
	Local $i
	For $i = 0 To 3
		If Leveler_PartyHeroIndex($l_ai_Heroes[$i]) = 0 Then Return False
	Next
	Local $l_i_Count = Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
	If Leveler_HeroCount() > $l_i_Count Then $l_i_Count = Leveler_HeroCount()
	For $i = 1 To $l_i_Count
		Local $l_i_HeroID = Party_GetMyPartyHeroInfo($i, "HeroID")
		If $l_i_HeroID = 0 Then ContinueLoop
		If Not Leveler_HeroIsWanted($l_i_HeroID, $a_b_Olias) Then Return False
	Next
	Return True
EndFunc

; True when every wanted hero already has a build on the bar.
Func Leveler_HeroTeamBuildsEquipped($a_b_Olias)
	Local $l_ai_Heroes[4]
	Local $l_as_Bars[4]
	Leveler_FillHeroTeam($a_b_Olias, $l_ai_Heroes, $l_as_Bars)
	Local $i
	For $i = 0 To 3
		Local $l_i_Index = Leveler_PartyHeroIndex($l_ai_Heroes[$i])
		If $l_i_Index = 0 Then Return False
		If Not Leveler_HeroBarEquipped($l_i_Index) Then Return False
	Next
	Return True
EndFunc

; Open party slots on this map.
Func Leveler_PartyRoom()
	Local $l_i_Max = Map_GetCurrentAreaInfo("MaxPartySize")
	If $l_i_Max < 1 Then $l_i_Max = 8
	Local $l_i_Room = $l_i_Max - 1 - Leveler_HeroCount() - Leveler_HenchmanCount()
	If $l_i_Room < 0 Then Return 0
	Return $l_i_Room
EndFunc

; Name used in the party check log.
Func Leveler_HeroLogName($a_i_HeroID)
	If $a_i_HeroID = $GC_I_HERO_ID_GWEN Then Return "Gwen"
	If $a_i_HeroID = $GC_I_HERO_ID_VEKK Then Return "Vekk"
	If $a_i_HeroID = $GC_I_HERO_ID_OGDEN_STONEHEALER Then Return "Ogden"
	If $a_i_HeroID = $GC_I_HERO_ID_OLIAS Then Return "Olias"
	If $a_i_HeroID = $GC_I_HERO_ID_MOX Then Return "Mox"
	Return "Hero " & $a_i_HeroID
EndFunc

; Combat status name. 0 = Fight, 1 = Guard, 2 = Avoid.
Func Leveler_HeroCombatName($a_i_Behavior)
	If $a_i_Behavior = 1 Then Return "Guard"
	If $a_i_Behavior = 2 Then Return "Avoid"
	Return "Fight"
EndFunc

; Log whether each wanted hero is present, has a build, and what combat status is set.
; This does not change the party, the bars, or combat status.
Func Leveler_LogHeroTeamCheck($a_b_Olias, $a_i_WantHench)
	Local $l_ai_Heroes[4]
	Local $l_as_Bars[4]
	Leveler_FillHeroTeam($a_b_Olias, $l_ai_Heroes, $l_as_Bars)
	Local $i
	For $i = 0 To 3
		Local $l_s_Name = Leveler_HeroLogName($l_ai_Heroes[$i])
		Local $l_i_Index = Leveler_PartyHeroIndex($l_ai_Heroes[$i])
		If $l_i_Index = 0 Then
			Out("[Party] Check: " & $l_s_Name & " is not in the party")
			ContinueLoop
		EndIf
		Local $l_s_Build = "build missing"
		If Leveler_HeroBarEquipped($l_i_Index) Then $l_s_Build = "build equipped"
		Local $l_i_Behavior = Party_GetHeroFlagInfo($l_i_Index, "Behavior")
		Out("[Party] Check: " & $l_s_Name & " in party, " & $l_s_Build & ", combat " & Leveler_HeroCombatName($l_i_Behavior))
	Next
	If $a_i_WantHench > 0 Then Out("[Party] Check: henchmen " & Leveler_HenchmanCount() & "/" & $a_i_WantHench)
EndFunc

; Kick a hero who is not on the requested team. Wanted heroes stay.
Func Leveler_KickUnwantedHeroes($a_b_Olias)
	Local $l_i_Count = Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
	If Leveler_HeroCount() > $l_i_Count Then $l_i_Count = Leveler_HeroCount()
	Local $i
	For $i = $l_i_Count To 1 Step -1
		Local $l_i_HeroID = Party_GetMyPartyHeroInfo($i, "HeroID")
		If $l_i_HeroID = 0 Then ContinueLoop
		If Leveler_HeroIsWanted($l_i_HeroID, $a_b_Olias) Then ContinueLoop
		Out("[Party] Removing " & Leveler_HeroLogName($l_i_HeroID) & " from the party")
		Party_KickHero($l_i_HeroID)
		Sleep(300)
	Next
EndFunc

; Add only the wanted heroes who are not already in the party.
Func Leveler_AddMissingHeroes($a_b_Olias)
	Local $l_ai_Heroes[4]
	Local $l_as_Bars[4]
	Leveler_FillHeroTeam($a_b_Olias, $l_ai_Heroes, $l_as_Bars)
	Local $i
	For $i = 0 To 3
		If Leveler_PartyHeroIndex($l_ai_Heroes[$i]) <> 0 Then ContinueLoop
		Party_AddHero($l_ai_Heroes[$i])
		Sleep(300)
	Next
	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < 4000
		If Leveler_HeroTeamInParty($a_b_Olias) Then Return True
		Sleep(200)
	WEnd
	Return Leveler_HeroTeamInParty($a_b_Olias)
EndFunc

; Load the leveler bar only for a wanted hero whose bar is empty.
Func Leveler_LoadMissingHeroBuilds($a_b_Olias)
	Local $l_ai_Heroes[4]
	Local $l_as_Bars[4]
	Leveler_FillHeroTeam($a_b_Olias, $l_ai_Heroes, $l_as_Bars)
	Local $i
	For $i = 0 To 3
		Local $l_i_Index = Leveler_PartyHeroIndex($l_ai_Heroes[$i])
		If $l_i_Index = 0 Then ContinueLoop
		If Leveler_HeroBarEquipped($l_i_Index) Then ContinueLoop
		Out("[Party] Loading " & Leveler_HeroLogName($l_ai_Heroes[$i]) & " build")
		Attribute_LoadSkillTemplate($l_as_Bars[$i], $l_i_Index)
		Sleep(400)
	Next
EndFunc

; Ogden guards. Gwen, Vekk, and the fourth hero fight. 0 = Fight, 1 = Guard.
Func Leveler_ApplyHeroTeamBehavior()
	Local $l_i_Count = Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
	If $l_i_Count < 1 Then Return
	Local $i
	For $i = 1 To $l_i_Count
		If Party_GetMyPartyHeroInfo($i, "AgentID") = 0 Then ContinueLoop
		If Party_GetMyPartyHeroInfo($i, "HeroID") = $GC_I_HERO_ID_OGDEN_STONEHEALER Then
			Party_SetHeroAggression($i, 1)
		Else
			Party_SetHeroAggression($i, 0)
		EndIf
		Sleep(150)
	Next
EndFunc

; True when Ogden is on Guard and the other wanted heroes are on Fight.
Func Leveler_HeroTeamCombatMatches($a_b_Olias)
	Local $l_ai_Heroes[4]
	Local $l_as_Bars[4]
	Leveler_FillHeroTeam($a_b_Olias, $l_ai_Heroes, $l_as_Bars)
	Local $i
	For $i = 0 To 3
		Local $l_i_Index = Leveler_PartyHeroIndex($l_ai_Heroes[$i])
		If $l_i_Index = 0 Then Return False
		Local $l_i_Want = 0
		If $l_ai_Heroes[$i] = $GC_I_HERO_ID_OGDEN_STONEHEALER Then $l_i_Want = 1
		If Party_GetHeroFlagInfo($l_i_Index, "Behavior") <> $l_i_Want Then Return False
	Next
	Return True
EndFunc

; Invite henchmen only when the party is short of the requested count.
Func Leveler_AddMissingHenchmen(ByRef $a_ai_Hench)
	Local $l_i_Want = UBound($a_ai_Hench)
	If Leveler_HenchmanCount() >= $l_i_Want Then Return True
	Leveler_AddHenchmanList($a_ai_Hench)
	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < 5000
		If Leveler_HenchmanCount() >= $l_i_Want Then ExitLoop
		Sleep(250)
	WEnd
	Return Leveler_HenchmanCount() >= $l_i_Want
EndFunc

; Keep heroes and henchmen who are already in the party with builds equipped.
; In that case only check the party, builds, and combat status.
; Add anyone missing, then check builds and combat status.
Func Leveler_PrepareHeroTeam($a_ai_Hench = 0, $a_b_Olias = False, $a_b_EquipPlayer = True)
	Local $l_i_WantHench = 0
	If IsArray($a_ai_Hench) Then $l_i_WantHench = UBound($a_ai_Hench)

	Local $l_b_Heroes = Leveler_HeroTeamInParty($a_b_Olias)
	Local $l_b_Builds = $l_b_Heroes And Leveler_HeroTeamBuildsEquipped($a_b_Olias)
	Local $l_b_Hench = True
	If $l_i_WantHench > 0 Then $l_b_Hench = Leveler_HenchmanCount() >= $l_i_WantHench
	Local $l_b_Player = True
	If $a_b_EquipPlayer Then $l_b_Player = Leveler_PlayerBuildReady()

	If $l_b_Heroes And $l_b_Builds And $l_b_Hench And $l_b_Player Then
		Leveler_LogHeroTeamCheck($a_b_Olias, $l_i_WantHench)
		Out("[Party] Heroes and henchmen are already in the party with builds equipped")
		Return True
	EndIf

	If Not $l_b_Player Then
		$g_b_UAIReady = False
		Leveler_EquipSkillBar()
	EndIf

	Leveler_KickUnwantedHeroes($a_b_Olias)

	Local $l_i_MissingHeroes = 0
	Local $l_ai_Heroes[4]
	Local $l_as_Bars[4]
	Leveler_FillHeroTeam($a_b_Olias, $l_ai_Heroes, $l_as_Bars)
	Local $i
	For $i = 0 To 3
		If Leveler_PartyHeroIndex($l_ai_Heroes[$i]) = 0 Then $l_i_MissingHeroes += 1
	Next

	Local $l_b_HeroAdded = False
	If $l_i_MissingHeroes > 0 And Leveler_PartyRoom() < $l_i_MissingHeroes Then
		Out("[Party] Party has no room for the missing heroes. Leaving and adding them.")
		Party_LeaveGroup(True)
		Sleep(400)
		$l_b_HeroAdded = True
	EndIf

	If Not Leveler_HeroTeamInParty($a_b_Olias) Then
		Leveler_AddMissingHeroes($a_b_Olias)
		$l_b_HeroAdded = True
	EndIf

	If Not Leveler_HeroTeamInParty($a_b_Olias) Then
		Out("[Party] Wanted heroes are still missing. Leaving and adding the hero team.")
		Party_LeaveGroup(True)
		Sleep(400)
		Leveler_AddMissingHeroes($a_b_Olias)
		$l_b_HeroAdded = True
	EndIf

	Leveler_LoadMissingHeroBuilds($a_b_Olias)

	If $l_i_WantHench > 0 And Leveler_HenchmanCount() < $l_i_WantHench Then
		Local $l_i_Need = $l_i_WantHench - Leveler_HenchmanCount()
		If Leveler_PartyRoom() < $l_i_Need Then
			Out("[Party] Party has no room for the missing henchmen. Leaving and adding the party.")
			Party_LeaveGroup(True)
			Sleep(400)
			Leveler_AddMissingHeroes($a_b_Olias)
			Leveler_LoadMissingHeroBuilds($a_b_Olias)
			$l_b_HeroAdded = True
		EndIf
		Leveler_AddMissingHenchmen($a_ai_Hench)
	EndIf

	Leveler_LoadMissingHeroBuilds($a_b_Olias)
	Leveler_LogHeroTeamCheck($a_b_Olias, $l_i_WantHench)

	; Heroes who were already in the party keep their combat status. After a hero add, set it if the check finds it off.
	If $l_b_HeroAdded And Not Leveler_HeroTeamCombatMatches($a_b_Olias) Then Leveler_ApplyHeroTeamBehavior()
	Return True
EndFunc

#EndRegion Heroes

#Region UtilityAI

; Cache the UtilityAI skill bar for this fight instance.
Func Leveler_PrepareCombatAI()
	Local $l_i_Map = Map_GetMapID()
	If $l_i_Map <> $g_i_LastUAIMap Then $g_b_UAIReady = False
	If Not Leveler_ShouldFightHere() Then
		$g_b_UAIReady = False
		Return True
	EndIf
	If $g_b_UAIReady And $g_i_LastUAIMap = $l_i_Map And Leveler_SkillCacheMatchesBar() Then Return True
	If Not Leveler_CacheSkillBarNow() Then
		Out("[Combat] Skill bar cache failed on map " & $l_i_Map & " type " & Map_GetInstanceInfo("Type"))
		Return False
	EndIf
	$g_i_LastUAIMap = $l_i_Map
	$g_b_UAIReady = True
	Return True
EndFunc

; Cache when this instance can fight. Outposts skip. Punch-out caches after the brawling bar arrives.
; A town or mission lobby clears the flag even when it keeps the explorable's map id,
; so the next visit to that id is cached again.
Func Leveler_CacheIfFightMap()
	If Leveler_IsPunchoutMap() Then Return True
	Local $l_i_Map = Map_GetMapID()
	If $l_i_Map <> $g_i_LastUAIMap Then $g_b_UAIReady = False
	If Not Leveler_ShouldFightHere() Then
		$g_b_UAIReady = False
		Return True
	EndIf
	If $g_b_UAIReady And $g_i_LastUAIMap = $l_i_Map And Leveler_SkillCacheMatchesBar() Then Return True
	Return Leveler_CacheUtilityAIForMap($l_i_Map)
EndFunc

; After a map load the old instance cache is invalid. Wait until this map can fight, then recache.
Func Leveler_CacheUtilityAIForMap($a_i_MapID)
	$g_b_UAIReady = False
	$g_i_LastUAIMap = 0
	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < 15000
		If $g_b_LevelerPaused Then Return False
		If Map_GetMapID() = $a_i_MapID And Not Map_GetInstanceInfo("IsLoading") And Leveler_ShouldFightHere() Then ExitLoop
		Sleep(200)
	WEnd
	If Map_GetMapID() <> $a_i_MapID Then
		Out("[Combat] Wanted map " & $a_i_MapID & " for UtilityAI, now " & Map_GetMapID())
		Return False
	EndIf
	If Not Leveler_ShouldFightHere() Then
		Out("[Combat] Map " & $a_i_MapID & " is not ready for UtilityAI yet")
		Return False
	EndIf
	If Not Leveler_CacheSkillBarNow() Then
		Out("[Combat] Skill bar cache failed on map " & $a_i_MapID & " type " & Map_GetInstanceInfo("Type"))
		Return False
	EndIf
	$g_i_LastUAIMap = $a_i_MapID
	$g_b_UAIReady = True
	Return True
EndFunc

; Comma-separated live skill ids, for a cache failure log.
Func Leveler_LiveSkillIds()
	Local $l_s_Ids = ""
	Local $i
	For $i = 1 To 8
		If $i > 1 Then $l_s_Ids &= ","
		$l_s_Ids &= Skill_GetSkillbarInfo($i, "SkillID")
	Next
	Return $l_s_Ids
EndFunc

; True when the skillbar pointer is readable and every slot is empty.
; A new Factions character has no skills on Monastery Overlook.
Func Leveler_LiveSkillBarEmpty()
	If Not Leveler_RebindSkillbarPtr() Then Return False
	Local $i
	For $i = 1 To 8
		If Skill_GetSkillbarInfo($i, "SkillID") <> 0 Then Return False
	Next
	Return True
EndFunc

; An empty bar is expected on Monastery Overlook, and during Forming A Party.
; Mesmer skills are not available until that quest is done, so Sunqua Vale can still cache an empty bar.
Func Leveler_EmptySkillBarAllowed()
	If Map_GetMapID() = $MAP_MONASTERY_OVERLOOK Then Return True
	If $g_i_Step = $LEVELER_STEP_PARTY Then Return True
	Return False
EndFunc

; True when the static cache still holds at least one skill id.
Func Leveler_StaticSkillCacheHasSkills()
	Local $i
	For $i = 1 To 8
		If UAI_GetStaticSkillInfo($i, $GC_UAI_STATIC_SKILL_SkillID) <> 0 Then Return True
	Next
	Return False
EndFunc

; Dead or knocked down. The live bar can read empty in that state.
Func Leveler_SkillBarBlankFromDown()
	If Agent_GetAgentInfo(-2, "IsDead") Then Return True
	If Agent_GetAgentInfo(-2, "IsKnockedDown") Then Return True
	Return False
EndFunc

; True when every live skill id is in the static cache and has a BestTarget name.
Func Leveler_SkillCacheMatchesBar()
	If Not Leveler_RebindSkillbarPtr() Then Return False
	If Leveler_LiveSkillBarEmpty() Then
		; A knockdown can clear the live ids. Keep the last good cache until a skill returns.
		If Leveler_SkillBarBlankFromDown() Then Return Leveler_StaticSkillCacheHasSkills() Or Leveler_EmptySkillBarAllowed()
		; Sunqua can report an empty bar for a moment after the load. That is not a match.
		If Not Leveler_EmptySkillBarAllowed() Then Return False
		Return Not Leveler_StaticSkillCacheHasSkills()
	EndIf
	Local $i
	For $i = 1 To 8
		Local $l_i_Live = Skill_GetSkillbarInfo($i, "SkillID")
		If $l_i_Live = 0 Then ContinueLoop
		If UAI_GetStaticSkillInfo($i, $GC_UAI_STATIC_SKILL_SkillID) <> $l_i_Live Then Return False
		If $g_as_BestTargetCache[$i] = "" Or $g_as_CanUseCache[$i] = "" Then
			; An unmapped skill has no handler. The two signets are bound by the leveler.
			If $l_i_Live = $SKILL_SIGNET_OF_DISRUPTION Or $l_i_Live = $SKILL_LEECH_SIGNET Then Return False
		EndIf
	Next
	Return True
EndFunc

; Bind BestTarget and CanUse for the live bar. Cache_SkillBar() is not used:
; it returns without caching unless instance Type is explorable, and a mission can keep Type 0.
Func Leveler_CacheSkillBarNow()
	If Map_GetInstanceInfo("IsLoading") Then Return False
	If Not Leveler_ShouldFightHere() Then Return False

	; Do not wipe a good cache while the character is down and the bar reads empty.
	If Leveler_SkillBarBlankFromDown() And Leveler_LiveSkillBarEmpty() Then
		If Leveler_StaticSkillCacheHasSkills() Or Leveler_EmptySkillBarAllowed() Then Return True
	EndIf

	; Entering Sunqua used to cache ,,,,,,, and continue. Wait until the live skills are readable.
	If Not Leveler_EmptySkillBarAllowed() Then
		Local $l_h_Bar = TimerInit()
		Local $l_b_LoggedWait = False
		While Leveler_LiveSkillBarEmpty() Or Not Leveler_RebindSkillbarPtr()
			If $g_b_LevelerPaused Then Return False
			If Map_GetInstanceInfo("IsLoading") Then Return False
			If Not Leveler_ShouldFightHere() Then Return False
			If Leveler_SkillBarBlankFromDown() And Leveler_StaticSkillCacheHasSkills() Then Return True
			If Not $l_b_LoggedWait Then
				Out("[Combat] Skill bar is not readable yet on map " & Map_GetMapID() & ". Waiting to cache the live skills.")
				$l_b_LoggedWait = True
			EndIf
			If TimerDiff($l_h_Bar) > 8000 Then
				Out("[Combat] Skill bar stayed empty on map " & Map_GetMapID() & ". Not treating that as a finished cache.")
				Return False
			EndIf
			Sleep(250)
		WEnd
	EndIf

	Local $l_i_Try
	For $l_i_Try = 1 To 8
		UAI_CacheSkillBar()
		Local $i
		For $i = 1 To 8
			$g_as_BestTargetCache[$i] = UAI_GetBestTargetFunc($i)
			$g_as_CanUseCache[$i] = UAI_GetCanUseFunc($i)
		Next
		Leveler_BindLevelerSkillTargets()
		If $g_b_CacheWeaponSet Then UAI_DetermineWeaponSets()
		If Leveler_SkillCacheMatchesBar() Then
			Leveler_LogSkillCache()
			Return True
		EndIf
		Sleep(250)
	Next
	Local $l_s_Bar = "skillbar missing"
	If Leveler_RebindSkillbarPtr() Then $l_s_Bar = Leveler_LiveSkillIds()
	Out("[Combat] Live skill bar was not cached. Type " & Map_GetInstanceInfo("Type") & " charExplorable " & Map_GetCharacterInfo("IsExplorable") & " mapType " & Map_GetCharacterInfo("CurrentMapType") & " bar " & $l_s_Bar)
	Return False
EndFunc

; Log the skill ids UtilityAI just bound, so a mission cache can be checked in the log.
Func Leveler_LogSkillCache()
	Local $l_s_Ids = ""
	Local $i
	For $i = 1 To 8
		If $i > 1 Then $l_s_Ids &= ","
		$l_s_Ids &= UAI_GetStaticSkillInfo($i, $GC_UAI_STATIC_SKILL_SkillID)
	Next
	Out("[Combat] Cached skill bar on map " & Map_GetMapID() & " type " & Map_GetInstanceInfo("Type") & ": " & $l_s_Ids)
	If Leveler_LiveSkillBarEmpty() Then Out("[Combat] Skill bar is empty. Continuing until skills are equipped.")
EndFunc

; Turn combat mode off so pathing does not fight.
Func Leveler_SetPacifist()
	Return True
EndFunc

#EndRegion UtilityAI
