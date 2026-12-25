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

; Py4GW runs Longeye and the Vaettir NPC only for Assassin or Mesmer.
Func Leveler_NeedsVaettirPath()
	Local $l_i_Prof = Leveler_PrimaryProfession()
	Return $l_i_Prof = $GC_I_PROFESSION_ASSASSIN Or $l_i_Prof = $GC_I_PROFESSION_MESMER
EndFunc

; Bitmask of professions this character can select (PartyProfession.unlocked_professions).
Func Leveler_UnlockedProfessionFlags()
	Local $l_i_MyID = Agent_GetMyID()
	Local $l_i_Primary = Agent_GetAgentInfo(-2, "Primary")
	Local $l_i_Secondary = Agent_GetAgentInfo(-2, "Secondary")
	Local $l_p_Ptr = World_GetWorldInfo("PartyProfessionArray")
	Local $l_i_Size = World_GetWorldInfo("PartyProfessionArraySize")
	If $l_p_Ptr = 0 Then Return 0
	If $l_i_Size <= 0 Then $l_i_Size = 1
	Local $l_i_Fallback = 0
	Local $i
	For $i = 0 To $l_i_Size - 1
		Local $l_p_Entry = $l_p_Ptr + ($i * 0x14)
		Local $l_i_Agent = Memory_Read($l_p_Entry, "dword")
		Local $l_i_Flags = Memory_Read($l_p_Entry + 0xC, "dword")
		If $l_i_Agent = $l_i_MyID Then Return $l_i_Flags
		If Memory_Read($l_p_Entry + 0x4, "dword") = $l_i_Primary And Memory_Read($l_p_Entry + 0x8, "dword") = $l_i_Secondary And $l_i_Flags <> 0 Then $l_i_Fallback = $l_i_Flags
	Next
	Return $l_i_Fallback
EndFunc

; Accept both 1<<profession and 1<<(profession-1) bit layouts.
Func Leveler_ProfessionBitOn($a_i_Flags, $a_i_Prof)
	If $a_i_Prof < $GC_I_PROFESSION_WARRIOR Or $a_i_Prof > $GC_I_PROFESSION_DERVISH Then Return False
	If BitAND($a_i_Flags, BitShift(1, -$a_i_Prof)) <> 0 Then Return True
	If BitAND($a_i_Flags, BitShift(1, -($a_i_Prof - 1))) <> 0 Then Return True
	Return False
EndFunc

; How many of the ten professions are set in the unlock bitfield.
Func Leveler_ProfessionUnlockCount($a_i_Flags)
	Local $l_i_Count = 0
	Local $i
	For $i = $GC_I_PROFESSION_WARRIOR To $GC_I_PROFESSION_DERVISH
		If Leveler_ProfessionBitOn($a_i_Flags, $i) Then $l_i_Count += 1
	Next
	Return $l_i_Count
EndFunc

; True only when the GUI tick box for buying every remaining secondary is checked.
Func Leveler_WantsAllSecondaries()
	If $g_h_UnlockProfsCheckbox = 0 Then Return False
	Return GetChecked($g_h_UnlockProfsCheckbox)
EndFunc

; GToB trainers unlock every secondary, including Paragon and Dervish.
Func Leveler_RemainingSecondariesUnlocked()
	If $g_b_SecondaryProfsTalked Then Return True
	Local $l_i_Flags = Leveler_UnlockedProfessionFlags()
	If $l_i_Flags = 0 Then Return False
	Local $i
	For $i = $GC_I_PROFESSION_WARRIOR To $GC_I_PROFESSION_DERVISH
		If Not Leveler_ProfessionBitOn($l_i_Flags, $i) Then Return False
	Next
	$g_b_SecondaryProfsTalked = True
	Return True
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
	If Map_IsMapUnlocked($MAP_EOTN) Or $l_i_Map = $MAP_EOTN Or $l_i_Map = $MAP_HOM Or $l_i_Map = $MAP_BOREAL Or $l_i_Map = $MAP_ICE_CLIFF Then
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

; Add Gwen, Vekk, Ogden, and Mox and load their bars.
Func Leveler_AddHeroTeam($a_b_Olias = False)
	Local $l_i_Fourth = $GC_I_HERO_ID_MOX
	Local $l_s_FourthBar = "OgCikys8wchuD4xb5VAAAAAA"
	Local $l_s_FourthName = "MOX"
	If $a_b_Olias Then
		$l_i_Fourth = $GC_I_HERO_ID_OLIAS
		$l_s_FourthBar = "OAhjQoGYIP3hhWVVaO5EeDTqNA"
		$l_s_FourthName = "Olias"
	EndIf
	Local $l_ai_Heroes[4] = [$GC_I_HERO_ID_GWEN, $GC_I_HERO_ID_VEKK, $GC_I_HERO_ID_OGDEN_STONEHEALER, $l_i_Fourth]
	Local $l_as_Bars[4] = [ _
			"OQhkAsC8gFKgGckjHFRUGCA", _
			"OgVDI8gsCawROeUEtZIA", _
			"OwUUMsG/E4GgMnZskzkIZQAA", _
			$l_s_FourthBar _
			]
	Local $i
	For $i = 0 To 3
		Party_AddHero($l_ai_Heroes[$i])
		Sleep(250)
	Next
	Sleep(800)
	For $i = 0 To 3
		Attribute_LoadSkillTemplate($l_as_Bars[$i], $i + 1)
		Sleep(400)
		Party_SetHeroAggression($i + 1, 1)
	Next
	Out("[Party] Added Gwen, Vekk, Ogden, " & $l_s_FourthName)
	Return True
EndFunc

; Leave the group, equip the player bar, add the hero team, then optional henchmen.
Func Leveler_PrepareHeroTeam($a_ai_Hench = 0, $a_b_Olias = False)
	$g_b_CombatMode = True
	$g_b_UAIReady = False
	Leveler_EquipSkillBar()
	Party_LeaveGroup(True)
	Sleep(400)
	Leveler_AddHeroTeam($a_b_Olias)
	If IsArray($a_ai_Hench) Then Leveler_AddHenchmanList($a_ai_Hench)
	Return True
EndFunc

#EndRegion Heroes

#Region UtilityAI

; Cache the UtilityAI skill bar for this fight instance.
Func Leveler_PrepareCombatAI()
	$g_b_CombatMode = True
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
	$g_b_CombatMode = True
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

; An empty bar is expected only on Monastery Overlook, before the starter skills exist.
Func Leveler_EmptySkillBarAllowed()
	Return Map_GetMapID() = $MAP_MONASTERY_OVERLOOK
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

; True when every live skill id is in the static cache and has BestTarget and CanUse names.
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
		If $g_as_BestTargetCache[$i] = "" Or $g_as_CanUseCache[$i] = "" Then Return False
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
	$g_b_CombatMode = False
	Return True
EndFunc

#EndRegion UtilityAI
