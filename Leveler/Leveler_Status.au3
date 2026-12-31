#include-once

; Progress flags, skip rules, the character step check, and the per-character log.

#Region Progress
; Gold on the character, not storage.
Func Leveler_CharacterGold()
	Return Item_GetInventoryInfo("GoldCharacter")
EndFunc

; Lost Treasure or later means this character already passed the monastery tutorial.
Func Leveler_HasPostXunlaiProgress()
	If Leveler_QuestProgress($QUEST_LOST_TREASURE) Then Return True
	If Leveler_HasLaterQuest() Then Return True
	Return False
EndFunc

; True after Formal Introduction is accepted or later tutorial progress exists.
Func Leveler_HasFormalOrLater()
	If Leveler_HasQuest($QUEST_FORMAL_INTRO) Then Return True
	If Leveler_QuestFinished($QUEST_FORMAL_INTRO) Then Return True
	If Leveler_HasPostXunlaiProgress() Then Return True
	; Skills / Cho happen after #318 is accepted. Do not send them back to Togo.
	If Leveler_HasSecondaryProfession() And Not Leveler_QuestInLog($QUEST_SECONDARY) And Leveler_ZhaoDiSkillsUnlocked() Then Return True
	Return False
EndFunc

; #317 gold is granted on Togo's complete dialog, not when the secondary is assigned.
; Once #317 has left the log the gold may already be spent on Xunlai / crafts.
Func Leveler_SecondaryRewardTaken()
	If Leveler_QuestInLog($QUEST_SECONDARY) Then Return False
	If Not Leveler_HasSecondaryProfession() Then Return False
	Return True
EndFunc

; Leave Unlock Secondary only after #317 is turned in and #318 is accepted or later.
Func Leveler_SecondaryStepReadyToLeave()
	If Not Leveler_HasSecondaryProfession() Then Return False
	If Leveler_QuestInLog($QUEST_SECONDARY) Then Return False
	If Not Leveler_HasFormalOrLater() Then Return False
	Return True
EndFunc

; Formal Introduction is finished only after Kayao's Accept removes it from the log.
Func Leveler_FormalIntroductionTurnedIn()
	If Leveler_QuestInLog($QUEST_FORMAL_INTRO) Then Return False
	If Leveler_HasPostXunlaiProgress() Then Return True
	If Quest_GetQuestInfo($QUEST_FORMAL_INTRO, "IsCompleted") Then Return True
	Local $l_i_Map = Map_GetMapID()
	If Leveler_HasSecondaryProfession() And ($l_i_Map = $MAP_CHO_OUTPOST Or $l_i_Map = $MAP_RAN_MUSU Or $l_i_Map = $MAP_CHO_EXPLORABLE) Then Return True
	Return False
EndFunc

; True when this quest is handed in (or its special-case finish check passes).
Func Leveler_QuestFinished($a_i_QuestID)
	If $a_i_QuestID = $QUEST_SECONDARY Then Return Leveler_SecondaryRewardTaken()
	If $a_i_QuestID = $QUEST_FORMAL_INTRO Then Return Leveler_FormalIntroductionTurnedIn()
	If $a_i_QuestID = $QUEST_ROAD_LESS Then Return Leveler_RoadLessTraveledDone()
	If $a_i_QuestID = $QUEST_SEARCH_CURE Then Return Leveler_SearchCureDone()
	If $a_i_QuestID = $QUEST_MASTERS_BURDEN Then Return Leveler_MastersBurdenDone()
	If Leveler_QuestNeedsHandIn($a_i_QuestID) Then Return False
	If Quest_GetQuestInfo($a_i_QuestID, "IsCompleted") Then Return True
	If Leveler_IsQuestDone($a_i_QuestID) Then Return True
	Return False
EndFunc

; Map a quest ID to its $LEVELER_Q_* flag index, or -1.
Func Leveler_QuestFlagIndex($a_i_QuestID)
	Switch $a_i_QuestID
		Case $QUEST_FORMING_A_PARTY
			Return $LEVELER_Q_FORMING
		Case $QUEST_SECONDARY
			Return $LEVELER_Q_SECONDARY
		Case $QUEST_FORMAL_INTRO
			Return $LEVELER_Q_FORMAL
		Case $QUEST_LOST_TREASURE
			Return $LEVELER_Q_LOST
		Case $QUEST_WARNING_TENGU
			Return $LEVELER_Q_TENGU
		Case $QUEST_THREAT_GROWS
			Return $LEVELER_Q_THREAT
		Case $QUEST_JOURNEY_MASTER
			Return $LEVELER_Q_JOURNEY
		Case $QUEST_ROAD_LESS
			Return $LEVELER_Q_ROAD
		Case $QUEST_LOOKING_TROUBLE
			Return $LEVELER_Q_LOOKING
		Case $QUEST_TO_RESCUE
			Return $LEVELER_Q_RESCUE
		Case $QUEST_TO_ZEN
			Return $LEVELER_Q_TO_ZEN
		Case $QUEST_SEARCH_CURE
			Return $LEVELER_Q_CURE
		Case $QUEST_BROTHER_TOSAI
			Return $LEVELER_Q_TOSAI
		Case $QUEST_MASTERS_BURDEN
			Return $LEVELER_Q_BURDEN
		Case $QUEST_EARTH_MOVE
			Return $LEVELER_Q_EARTH
		Case $QUEST_AGAINST_DESTROYERS
			Return $LEVELER_Q_DESTROYERS
		Case $QUEST_MISSING_VANGUARD
			Return $LEVELER_Q_VANGUARD
		Case $QUEST_NORTHERN_ALLIES
			Return $LEVELER_Q_ALLIES
		Case $QUEST_KNOWLEDGEABLE_ASURA
			Return $LEVELER_Q_ASURA
		Case $QUEST_UNWELCOME
			Return $LEVELER_Q_UNWELCOME
		Case $QUEST_NORNBEAR
			Return $LEVELER_Q_NORNBEAR
		Case $QUEST_PUNCH_CLOWN
			Return $LEVELER_Q_PUNCH
		Case $QUEST_CHAOS_KRYTA
			Return $LEVELER_Q_CHAOS
		Case $QUEST_SUNSPEARS_CANTHA
			Return $LEVELER_Q_SUNSPEARS
		Case $QUEST_OLIAS
			Return $LEVELER_Q_OLIAS
	EndSwitch
	Return -1
EndFunc

; Map a $LEVELER_Q_* flag index back to its quest ID.
Func Leveler_QuestIDFromFlag($a_i_Flag)
	Switch $a_i_Flag
		Case $LEVELER_Q_FORMING
			Return $QUEST_FORMING_A_PARTY
		Case $LEVELER_Q_SECONDARY
			Return $QUEST_SECONDARY
		Case $LEVELER_Q_FORMAL
			Return $QUEST_FORMAL_INTRO
		Case $LEVELER_Q_LOST
			Return $QUEST_LOST_TREASURE
		Case $LEVELER_Q_TENGU
			Return $QUEST_WARNING_TENGU
		Case $LEVELER_Q_THREAT
			Return $QUEST_THREAT_GROWS
		Case $LEVELER_Q_JOURNEY
			Return $QUEST_JOURNEY_MASTER
		Case $LEVELER_Q_ROAD
			Return $QUEST_ROAD_LESS
		Case $LEVELER_Q_LOOKING
			Return $QUEST_LOOKING_TROUBLE
		Case $LEVELER_Q_RESCUE
			Return $QUEST_TO_RESCUE
		Case $LEVELER_Q_TO_ZEN
			Return $QUEST_TO_ZEN
		Case $LEVELER_Q_CURE
			Return $QUEST_SEARCH_CURE
		Case $LEVELER_Q_TOSAI
			Return $QUEST_BROTHER_TOSAI
		Case $LEVELER_Q_BURDEN
			Return $QUEST_MASTERS_BURDEN
		Case $LEVELER_Q_EARTH
			Return $QUEST_EARTH_MOVE
		Case $LEVELER_Q_DESTROYERS
			Return $QUEST_AGAINST_DESTROYERS
		Case $LEVELER_Q_VANGUARD
			Return $QUEST_MISSING_VANGUARD
		Case $LEVELER_Q_ALLIES
			Return $QUEST_NORTHERN_ALLIES
		Case $LEVELER_Q_ASURA
			Return $QUEST_KNOWLEDGEABLE_ASURA
		Case $LEVELER_Q_UNWELCOME
			Return $QUEST_UNWELCOME
		Case $LEVELER_Q_NORNBEAR
			Return $QUEST_NORNBEAR
		Case $LEVELER_Q_PUNCH
			Return $QUEST_PUNCH_CLOWN
		Case $LEVELER_Q_CHAOS
			Return $QUEST_CHAOS_KRYTA
		Case $LEVELER_Q_SUNSPEARS
			Return $QUEST_SUNSPEARS_CANTHA
		Case $LEVELER_Q_OLIAS
			Return $QUEST_OLIAS
	EndSwitch
	Return 0
EndFunc

; True when the sticky run flag says this quest is done.
; A quest with no flag is not done here. QuestFinished already checks the log, and calling it from here recurses until AutoIt exits.
Func Leveler_IsQuestDone($a_i_QuestID)
	Local $l_i_Flag = Leveler_QuestFlagIndex($a_i_QuestID)
	If $l_i_Flag < 0 Then Return False
	Return $g_ab_QuestDone[$l_i_Flag] = True
EndFunc

; Set the sticky flag if the quest is not still in the log.
Func Leveler_MarkQuestDone($a_i_QuestID, $a_b_Force = False)
	If Not $a_b_Force And Leveler_HasIncompleteQuest($a_i_QuestID) Then Return
	Local $l_i_Flag = Leveler_QuestFlagIndex($a_i_QuestID)
	If $l_i_Flag < 0 Then Return
	$g_ab_QuestDone[$l_i_Flag] = True
EndFunc

; Active or turned-in on THIS character. Do not use bare HasQuest leftovers.
Func Leveler_QuestProgress($a_i_QuestID)
	If Leveler_HasIncompleteQuest($a_i_QuestID) Then Return True
	If Leveler_QuestFinished($a_i_QuestID) Then Return True
	Return False
EndFunc

; Rebuild completion flags from the quest log. Only infer earlier quests from
; later quests that are still in progress or actually finished.
Func Leveler_RefreshQuestFlags($a_b_Reset = False)
	Local $i
	If $a_b_Reset Then
		For $i = 0 To $LEVELER_Q_COUNT - 1
			$g_ab_QuestDone[$i] = False
		Next
	EndIf

	For $i = 0 To $LEVELER_Q_COUNT - 1
		Local $l_i_QuestID = Leveler_QuestIDFromFlag($i)
		If $l_i_QuestID = 0 Then ContinueLoop
		If Leveler_HasIncompleteQuest($l_i_QuestID) Then
			$g_ab_QuestDone[$i] = False
		ElseIf Leveler_QuestFinished($l_i_QuestID) Then
			$g_ab_QuestDone[$i] = True
		EndIf
	Next

	If Leveler_SecondaryRewardTaken() Then
		Leveler_MarkQuestDone($QUEST_SECONDARY)
		Leveler_MarkQuestDone($QUEST_FORMING_A_PARTY)
	EndIf
	If Leveler_QuestProgress($QUEST_SECONDARY) Or Leveler_QuestProgress($QUEST_FORMAL_INTRO) Then
		Leveler_MarkQuestDone($QUEST_FORMING_A_PARTY)
	EndIf
	If Leveler_QuestProgress($QUEST_LOST_TREASURE) Or Leveler_HasLaterQuest() Then
		Leveler_MarkQuestDone($QUEST_FORMAL_INTRO)
		Leveler_MarkQuestDone($QUEST_SECONDARY)
		Leveler_MarkQuestDone($QUEST_FORMING_A_PARTY)
	EndIf
	If Not Leveler_QuestNeedsHandIn($QUEST_LOST_TREASURE) Then
		If Leveler_QuestProgress($QUEST_WARNING_TENGU) Or Leveler_QuestFinished($QUEST_WARNING_TENGU) Or Leveler_QuestProgress($QUEST_THREAT_GROWS) Or Leveler_QuestProgress($QUEST_JOURNEY_MASTER) Or Leveler_QuestProgress($QUEST_ROAD_LESS) Then
			Leveler_MarkQuestDone($QUEST_LOST_TREASURE)
		EndIf
	EndIf
	If Not Leveler_QuestNeedsHandIn($QUEST_WARNING_TENGU) Then
		If Leveler_QuestFinished($QUEST_WARNING_TENGU) Or Leveler_QuestProgress($QUEST_THREAT_GROWS) Or Leveler_QuestProgress($QUEST_JOURNEY_MASTER) Or Leveler_QuestProgress($QUEST_ROAD_LESS) Then
			Leveler_MarkQuestDone($QUEST_WARNING_TENGU)
		EndIf
	EndIf
	If Leveler_QuestProgress($QUEST_JOURNEY_MASTER) Or Leveler_QuestProgress($QUEST_ROAD_LESS) Then
		Leveler_MarkQuestDone($QUEST_THREAT_GROWS)
	EndIf
	If Leveler_QuestProgress($QUEST_ROAD_LESS) Then
		Leveler_MarkQuestDone($QUEST_JOURNEY_MASTER)
	EndIf
	; A later Shing Jea quest, or the Zen Daijun unlock, means the earlier gate quest was handed in.
	If Leveler_QuestProgress($QUEST_TO_RESCUE) Or Leveler_QuestProgress($QUEST_TO_ZEN) Or Map_IsMapUnlocked($MAP_ZEN_OP) Then
		Leveler_MarkQuestDone($QUEST_LOOKING_TROUBLE)
	EndIf
	If Leveler_QuestProgress($QUEST_TO_ZEN) Or Map_IsMapUnlocked($MAP_ZEN_OP) Then
		Leveler_MarkQuestDone($QUEST_TO_RESCUE)
	EndIf
	If Map_IsMapUnlocked($MAP_ZEN_OP) Then
		Leveler_MarkQuestDone($QUEST_TO_ZEN)
	EndIf
	If Leveler_HasIncompleteQuest($QUEST_BROTHER_TOSAI) Then
		; Seek out Brother Tosai is only offered after The Search for a Cure.
		Leveler_MarkQuestDone($QUEST_SEARCH_CURE)
	EndIf
	If Leveler_SearchCureDone() Then Leveler_MarkQuestDone($QUEST_SEARCH_CURE)
	If Leveler_MastersBurdenDone() Then
		Leveler_MarkQuestDone($QUEST_MASTERS_BURDEN)
	EndIf
	If Leveler_QuestFinished($QUEST_AGAINST_DESTROYERS) Then
		Leveler_MarkQuestDone($QUEST_EARTH_MOVE)
		Leveler_MarkQuestDone($QUEST_AGAINST_DESTROYERS)
	EndIf
	If Leveler_QuestProgress($QUEST_NORTHERN_ALLIES) Or Leveler_QuestProgress($QUEST_KNOWLEDGEABLE_ASURA) Then
		Leveler_MarkQuestDone($QUEST_MISSING_VANGUARD)
	EndIf
	If Leveler_QuestProgress($QUEST_KNOWLEDGEABLE_ASURA) Then
		Leveler_MarkQuestDone($QUEST_NORTHERN_ALLIES)
	EndIf
EndFunc

; Log a skip and return True when the named quest is already finished.
Func Leveler_SkipIfQuestDone($a_i_QuestID, $a_s_Name)
	If $a_i_QuestID = $QUEST_SEARCH_CURE And Leveler_SearchCureDone() Then
		Leveler_MarkQuestDone($QUEST_SEARCH_CURE)
		Out("[Step] " & $a_s_Name & " already completed")
		Return True
	EndIf
	If $a_i_QuestID = $QUEST_MASTERS_BURDEN And Leveler_MastersBurdenDone() Then
		Leveler_MarkQuestDone($QUEST_MASTERS_BURDEN)
		Out("[Step] " & $a_s_Name & " already completed")
		Return True
	EndIf
	If $a_i_QuestID = $QUEST_PUNCH_CLOWN And Leveler_PunchClownDone() Then
		Leveler_MarkQuestDone($QUEST_PUNCH_CLOWN)
		Out("[Step] " & $a_s_Name & " already completed")
		Return True
	EndIf
	If Leveler_HasIncompleteQuest($a_i_QuestID) Then Return False
	If Not Leveler_IsQuestDone($a_i_QuestID) And Not Leveler_QuestFinished($a_i_QuestID) Then Return False
	Leveler_MarkQuestDone($a_i_QuestID)
	Out("[Step] " & $a_s_Name & " already completed")
	Return True
EndFunc

; Search for a Cure (#336) from Imperial Agent Hanjo. Sticky flag or later proof only.
Func Leveler_SearchCureDone()
	If Leveler_HasIncompleteQuest($QUEST_SEARCH_CURE) Then Return False
	; Tosai (#337) is only offered after Cure — having it means Hanjo's quest is past.
	If Leveler_HasIncompleteQuest($QUEST_BROTHER_TOSAI) Then Return True
	If Leveler_IsQuestDone($QUEST_BROTHER_TOSAI) Then Return True
	; Quest log bit only. Leveler_QuestFinished(#336) calls this function.
	If Quest_GetQuestInfo($QUEST_SEARCH_CURE, "IsCompleted") Then Return True
	If Leveler_MoxOrOliasAvailable() Then Return True
	If $g_ab_QuestDone[$LEVELER_Q_CURE] Then Return True
	Return False
EndFunc

; Cure step requires Cure finished and Seek out Brother Tosai accepted (or mid-game skip).
Func Leveler_CureStepComplete()
	If Leveler_HasIncompleteQuest($QUEST_SEARCH_CURE) Then Return False
	If Leveler_HasQuest($QUEST_BROTHER_TOSAI) Then Return True
	If Leveler_IsQuestDone($QUEST_BROTHER_TOSAI) Then Return True
	If Leveler_MoxOrOliasAvailable() Then Return True
	Return False
EndFunc

; A Master's Burden (#349). This step runs after max armor, so armor on the
; character does not mean the quest is finished. An open quest still needs the
; Marketplace trip and the Kaineng Docks hand-in.
Func Leveler_MastersBurdenDone()
	If Leveler_HasIncompleteQuest($QUEST_MASTERS_BURDEN) Then Return False
	; Quest log bit only. Leveler_QuestFinished(#349) calls this function.
	If Quest_GetQuestInfo($QUEST_MASTERS_BURDEN, "IsCompleted") Then Return True
	If Leveler_ArmorSetEquipped(Leveler_GetMaxArmorPieces()) Then Return True
	If Leveler_MoxOrOliasAvailable() Then Return True
	If $g_ab_QuestDone[$LEVELER_Q_BURDEN] Then Return True
	Return False
EndFunc

; Punch the Clown (#858). Settled means the one dialog already decided: instance entered and fought, or the map stayed and Punch-Out took over.
; Punch-Out Extravaganza (#856) is only in the log after Kilroy is unlocked.
Func Leveler_PunchClownDone()
	If $g_b_PunchClownSettled Then Return True
	If Leveler_HasQuest($QUEST_PUNCH_EXTRAVAGANZA) Then Return True
	If Leveler_HasIncompleteQuest($QUEST_PUNCH_CLOWN) Then Return False
	If Leveler_HasQuest($QUEST_PUNCH_CLOWN) Then Return False
	If Leveler_IsQuestDone($QUEST_PUNCH_CLOWN) Then Return True
	If Leveler_QuestFinished($QUEST_PUNCH_CLOWN) Then Return True
	Return False
EndFunc

; Mark Punch the Clown finished so it is not offered again this run.
Func Leveler_SettlePunchClown()
	$g_b_PunchClownSettled = True
	Leveler_MarkQuestDone($QUEST_PUNCH_CLOWN, True)
EndFunc

; Against the Destroyers is out of the log and Keiran's Bow is owned. HoM map unlock is not enough.
; Missing Vanguard + Northern Allies + Knowledgeable Asura in the log means HoM heroes are done.
Func Leveler_HomHeroQuestReady($a_i_QuestID)
	If Leveler_HasQuest($a_i_QuestID) Then Return True
	If Leveler_IsQuestDone($a_i_QuestID) Then Return True
	If Leveler_QuestFinished($a_i_QuestID) Then Return True
	Return False
EndFunc

; True when Missing Vanguard, Northern Allies, and Knowledgeable Asura are done.
Func Leveler_HomHeroesTalked()
	If Not Leveler_HomHeroQuestReady($QUEST_MISSING_VANGUARD) Then Return False
	If Not Leveler_HomHeroQuestReady($QUEST_NORTHERN_ALLIES) Then Return False
	If Not Leveler_HomHeroQuestReady($QUEST_KNOWLEDGEABLE_ASURA) Then Return False
	Return True
EndFunc

; Maps on the Weh no Su chain. A character standing there has already reached The Marketplace.
Func Leveler_IsStarsChainMap($a_i_Map = -1)
	If $a_i_Map < 0 Then $a_i_Map = Map_GetMapID()
	Switch $a_i_Map
		Case $MAP_UNDERCITY, $MAP_VIZUNAH, $MAP_VIZUNAH_MISSION, $MAP_DRAGONS_THROAT, $MAP_SHADOWS_PASSAGE, $MAP_NAHPUI, $MAP_NAHPUI_MISSION, $MAP_SENJI
			Return True
	EndSwitch
	Return False
EndFunc

; True once this character has reached Gunnar's Hold or a later outpost.
Func Leveler_ReachedGunnarsHold()
	If $g_b_ReachedGunnar Then Return True
	Local $l_i_Map = Map_GetMapID()
	If $l_i_Map = $MAP_GUNNAR Or $l_i_Map = $MAP_KILROY Or $l_i_Map = $MAP_FRONIS Then
		$g_b_ReachedGunnar = True
		Return True
	EndIf
	; After leaving Gunnar (Lion's Arch / Kamadan / Olias), keep the sticky so
	; the Gunnar and pool steps stay closed on Refresh.
	If Leveler_IsLionsArchMap($l_i_Map) Or $l_i_Map = $MAP_LIONS_GATE Or $l_i_Map = $MAP_BEJUNKAN Then
		$g_b_ReachedGunnar = True
		Return True
	EndIf
	If Leveler_IsKamadanMap($l_i_Map) Or $l_i_Map = $MAP_SUN_DOCKS Or $l_i_Map = $MAP_CONSULATE Or $l_i_Map = $MAP_DOCKS Or $l_i_Map = $MAP_BLOODSTONE_FEN Then
		$g_b_ReachedGunnar = True
		Return True
	EndIf
	If Leveler_HasIncompleteQuest($QUEST_OLIAS) Or Leveler_HasQuest($QUEST_OLIAS) Then
		$g_b_ReachedGunnar = True
		Return True
	EndIf
	If Leveler_HasIncompleteQuest($QUEST_CHAOS_KRYTA) Or Leveler_HasIncompleteQuest($QUEST_SUNSPEARS_CANTHA) Then
		$g_b_ReachedGunnar = True
		Return True
	EndIf
	If Map_IsMapUnlocked($MAP_GUNNAR) And (Leveler_LionsArchUnlocked() Or Leveler_KamadanUnlocked() Or Map_IsMapUnlocked($MAP_DOCKS)) Then
		$g_b_ReachedGunnar = True
		Return True
	EndIf
	Return False
EndFunc

; Unlock Eye of the North Pool is complete once the Hall dialogs are done, or Tracking the Nornbear is in the log.
Func Leveler_EotnPoolReady()
	If Leveler_ReachedGunnarsHold() Then Return True
	If Leveler_HomHeroesTalked() Then Return True
	If Leveler_HasNornbearTracking() Then Return True
	Return False
EndFunc

; An Unwelcome Guest is handed in, or the character is already past Lion's Arch.
; Gunnar's Hold and Tracking the Nornbear come before this quest, so they do not close it.
Func Leveler_UnwelcomeGuestDone()
	If Leveler_HasIncompleteQuest($QUEST_UNWELCOME) Then Return False
	If Leveler_IsQuestDone($QUEST_UNWELCOME) Then Return True
	If Leveler_QuestFinished($QUEST_UNWELCOME) Then Return True
	; Already in Kryta or Cantha after Lion's Arch. Do not rewind to Seitung Harbor for Zunraa.
	If Leveler_LionsArchUnlocked() Or Leveler_KamadanUnlocked() Then Return True
	Return False
EndFunc

; Tracking the Nornbear must be in the log (or already finished) before Gunnar's Hold counts as done.
Func Leveler_HasNornbearTracking()
	If Leveler_HasQuest($QUEST_NORNBEAR) Then Return True
	If Leveler_IsQuestDone($QUEST_NORNBEAR) Then Return True
	If Leveler_QuestFinished($QUEST_NORNBEAR) Then Return True
	Return False
EndFunc

; True when the character is still on Monastery Overlook (or its variants).
Func Leveler_OnOverlook()
	Local $l_i_Map = Map_GetMapID()
	Return $l_i_Map = 212 Or $l_i_Map = 285 Or $l_i_Map = 416
EndFunc

; True when a Xunlai storage bag pointer is already valid.
Func Leveler_HasStorageAccess()
	If Item_GetBagPtr($GC_I_INVENTORY_STORAGE1) <> 0 Then Return True
	If Item_GetInventoryInfo("Storage1Ptr") <> 0 Then Return True
	Return False
EndFunc

; Character-specific Xunlai unlock. Storage bag pointers are ACCOUNT-wide once any
; character on the account has paid; they must not skip this step on a fresh char.
Func Leveler_XunlaiUnlocked()
	If $g_b_XunlaiUnlocked Then Return True
	; Past monastery crafts / later quests means this character already paid.
	If Leveler_HasCraftedWeapon() Then Return True
	If Leveler_HasMonasteryArmor() Then Return True
	If Leveler_HasSeitungArmor() Then Return True
	If Leveler_HasPostXunlaiProgress() Then Return True
	Return False
EndFunc

; Remember that this character has already paid for Xunlai storage.
Func Leveler_MarkXunlaiUnlocked()
	$g_b_XunlaiUnlocked = True
EndFunc

; Zhao Di in Shing Jea. Energy Burn is optional if a skill point was already spent.
Func Leveler_ZhaoDiSkillsUnlocked()
	If Not World_IsSkillLearnt($SKILL_SIGNET_OF_DISRUPTION) Then Return False
	If Not World_IsSkillLearnt($SKILL_LEECH_SIGNET) Then Return False
	Return True
EndFunc

; Cry of Frustration + Power Drain are sold at Xu Fengxia / Michiko, not Zhao Di.
Func Leveler_InterruptSkillsUnlocked()
	If Not World_IsSkillLearnt($SKILL_CRY_OF_FRUSTRATION) Then Return False
	If Not World_IsSkillLearnt($SKILL_POWER_DRAIN) Then Return False
	If Not World_IsSkillLearnt($SKILL_SIGNET_OF_DISRUPTION) Then Return False
	Return True
EndFunc

; Py4GW Complete Skills Training buys Leech Signet, and Backfire for a Mesmer.
Func Leveler_Skills2Unlocked()
	If Not World_IsSkillLearnt($SKILL_LEECH_SIGNET) Then Return False
	If Leveler_IsMesmer() And Not World_IsSkillLearnt($SKILL_BACKFIRE) Then Return False
	Return True
EndFunc

; True when Tengu / Threat / Journey / Road is in progress.
Func Leveler_HasLaterQuest()
	If Leveler_HasQuest($QUEST_WARNING_TENGU) Or Leveler_HasIncompleteQuest($QUEST_WARNING_TENGU) Then Return True
	If Leveler_HasQuest($QUEST_THREAT_GROWS) Or Leveler_HasIncompleteQuest($QUEST_THREAT_GROWS) Then Return True
	If Leveler_HasQuest($QUEST_JOURNEY_MASTER) Or Leveler_HasIncompleteQuest($QUEST_JOURNEY_MASTER) Then Return True
	If Leveler_HasQuest($QUEST_ROAD_LESS) Or Leveler_HasIncompleteQuest($QUEST_ROAD_LESS) Then Return True
	Return False
EndFunc

; This character already left the Shing Jea armor crafter. Do not rerun monastery crafts.
Func Leveler_PastMonasteryArmor()
	If Leveler_HasMonasteryArmor() Then Return True
	If Leveler_HasSeitungArmor() Then Return True
	If Leveler_HasMaxArmor() Then Return True
	If Leveler_QuestProgress($QUEST_LOST_TREASURE) Then Return True
	If Leveler_HasLaterQuest() Then Return True
	If Leveler_IsQuestDone($QUEST_ROAD_LESS) Then Return True
	Local $l_i_Map = Map_GetMapID()
	If $l_i_Map = $MAP_SEITUNG Or $l_i_Map = $MAP_SAOSHANG Or $l_i_Map = $MAP_JAYA Or $l_i_Map = $MAP_HAIJU Or $l_i_Map = $MAP_ZEN_OP Then Return True
	If $l_i_Map = $MAP_KAINENG Or $l_i_Map = $MAP_MARKETPLACE Or Leveler_IsEotnMap($l_i_Map) Or $l_i_Map = $MAP_HOM Or $l_i_Map = $MAP_BOREAL Then Return True
	If Map_IsMapUnlocked($MAP_KAINENG) Or Leveler_EotnUnlocked() Or Map_IsMapUnlocked($MAP_MARKETPLACE) Then Return True
	Return False
EndFunc

; The Road Less Traveled is done only after the Seitung Harbor hand-in. Journey still in the log is not enough.
Func Leveler_RoadLessTraveledDone()
	If Leveler_QuestNeedsHandIn($QUEST_ROAD_LESS) Then Return False
	If Leveler_HasQuest($QUEST_JOURNEY_MASTER) Then Return False
	If Leveler_QuestNeedsHandIn($QUEST_JOURNEY_MASTER) Then Return False
	If Map_GetMapID() = $MAP_PANJIANG Or Map_GetMapID() = $MAP_TSUMEI Or Map_GetMapID() = $MAP_SUNQUA_VALE Or Map_GetMapID() = $MAP_KINYA Then Return False
	If Map_IsMapUnlocked($MAP_SEITUNG) Then Return True
	If Map_GetMapID() = $MAP_SEITUNG And Map_GetInstanceInfo("IsOutpost") Then Return True
	Return False
EndFunc

; True when Lost Treasure is handed in or a later island quest is active.
Func Leveler_LostTreasureAlreadyDone()
	If Leveler_QuestNeedsHandIn($QUEST_LOST_TREASURE) Then Return False
	If Quest_GetQuestInfo($QUEST_LOST_TREASURE, "IsCompleted") Then Return True
	If Leveler_IsQuestDone($QUEST_LOST_TREASURE) Then Return True
	If Leveler_HasQuest($QUEST_WARNING_TENGU) Or Leveler_QuestFinished($QUEST_WARNING_TENGU) Then Return True
	If Leveler_QuestFinished($QUEST_THREAT_GROWS) Or Leveler_HasQuest($QUEST_THREAT_GROWS) Then Return True
	If Leveler_HasQuest($QUEST_JOURNEY_MASTER) Or Leveler_HasQuest($QUEST_ROAD_LESS) Then Return True
	Return False
EndFunc

; Empty log means not started. Do not treat that as handed in.
Func Leveler_WarningTheTenguDone()
	If Leveler_QuestNeedsHandIn($QUEST_WARNING_TENGU) Then Return False
	If Leveler_HasIncompleteQuest($QUEST_THREAT_GROWS) Then Return True
	If Leveler_HasIncompleteQuest($QUEST_JOURNEY_MASTER) Then Return True
	If Leveler_HasIncompleteQuest($QUEST_ROAD_LESS) Then Return True
	If Leveler_QuestFinished($QUEST_THREAT_GROWS) Then Return True
	If Map_IsMapUnlocked($MAP_SEITUNG) Then Return True
	Local $l_i_Map = Map_GetMapID()
	If $l_i_Map = $MAP_SEITUNG Or $l_i_Map = $MAP_TSUMEI Or $l_i_Map = $MAP_PANJIANG Then Return True
	If $l_i_Map = $MAP_SAOSHANG Or $l_i_Map = $MAP_JAYA Or $l_i_Map = $MAP_HAIJU Or $l_i_Map = $MAP_ZEN_OP Then Return True
	Return False
EndFunc

; #336 is in the log, including reward-ready.
Func Leveler_Quest336Seen()
	If Leveler_HasIncompleteQuest($QUEST_SEARCH_CURE) Then Return True
	If Leveler_HasQuest($QUEST_SEARCH_CURE) Then Return True
	Return False
EndFunc

; Kaineng / Wajjun maps where The Search for a Cure is played.
Func Leveler_IsCureAreaMap($a_i_Map = -1)
	If $a_i_Map < 0 Then $a_i_Map = Map_GetMapID()
	Switch $a_i_Map
		Case $MAP_KAINENG, $MAP_WAJJUN, $MAP_BUKDEK, $MAP_KAINENG_DOCKS, $MAP_MARKETPLACE
			Return True
	EndSwitch
	Return False
EndFunc

; Towns that only exist after The Search for a Cure has been left behind.
Func Leveler_IsPastCureMap($a_i_Map = -1)
	If $a_i_Map < 0 Then $a_i_Map = Map_GetMapID()
	Switch $a_i_Map
		Case $MAP_BOREAL, $MAP_TUNNELS, $MAP_ICE_CLIFF, $MAP_EOTN, $MAP_EOTN_EVENT, $MAP_HOM, $MAP_AB, $MAP_NORRHART, _
				$MAP_GUNNAR, $MAP_KILROY, $MAP_FRONIS, $MAP_LIONS_ARCH, $MAP_LIONS_ARCH_WINTERSDAY, $MAP_LIONS_GATE, $MAP_BEJUNKAN, _
				$MAP_KAMADAN, $MAP_KAMADAN_WINTERSDAY, $MAP_SUN_DOCKS, $MAP_CONSULATE, $MAP_DOCKS, $MAP_KC_SUNSPEARS, $MAP_BLOODSTONE_FEN, _
				$MAP_LONGEYE, $MAP_BJORA, $MAP_JAGA, $MAP_EMBARK
			Return True
	EndSwitch
	Return False
EndFunc

; Max armor is on and the Seitung set is gone, so Destroy Seitung is finished.
Func Leveler_MaxArmorPastSeitung()
	If Leveler_HasSeitungArmor() Then Return False
	If Leveler_ArmorSetEquipped(Leveler_GetMaxArmorPieces()) Then Return True
	If Leveler_HasMaxArmor() Then Return True
	Return False
EndFunc

; True when this character is already beyond The Search for a Cure.
Func Leveler_IsPastSearchCure($a_i_IncomingStep)
	If Leveler_Quest336Seen() Then Return False
	If $g_ab_StepDone[$LEVELER_STEP_CURE] Then Return True
	If Leveler_HasQuest($QUEST_BROTHER_TOSAI) Or Leveler_IsQuestDone($QUEST_BROTHER_TOSAI) Then Return True
	If $g_b_MoxUnlocked Or $g_b_OliasUnlocked Then Return True
	If $a_i_IncomingStep > $LEVELER_STEP_CURE And $a_i_IncomingStep < $LEVELER_STEP_COUNT Then Return True
	If Leveler_IsPastCureMap() Then Return True
	Return False
EndFunc

; True when a restart must stay on The Search for a Cure.
Func Leveler_IsAtSearchCure($a_i_IncomingStep)
	If Leveler_Quest336Seen() Then Return True
	If $g_b_CureStepLocked Then Return True
	If $a_i_IncomingStep = $LEVELER_STEP_CURE Then Return True
	If Leveler_IsCureAreaMap() And Leveler_MaxArmorPastSeitung() Then Return True
	Return False
EndFunc

; Last word in the status check. Earlier steps, including An Unwelcome Guest, stay closed.
Func Leveler_PinSearchForACure($a_i_IncomingStep)
	Local $l_i_Before
	If Leveler_IsPastSearchCure($a_i_IncomingStep) Then
		$g_b_CureStepLocked = False
		For $l_i_Before = 0 To $LEVELER_STEP_CURE
			$g_ab_StepDone[$l_i_Before] = True
		Next
		Return
	EndIf
	If Not Leveler_IsAtSearchCure($a_i_IncomingStep) Then Return
	$g_b_CureStepLocked = True
	For $l_i_Before = 0 To $LEVELER_STEP_CURE - 1
		$g_ab_StepDone[$l_i_Before] = True
	Next
	$g_ab_StepDone[$LEVELER_STEP_CURE] = False
	Out("Staying on The Search For A Cure. Earlier steps stay closed.")
EndFunc

; Quest log can still be empty on the first tick after attach.
Func Leveler_WaitForQuestLog()
	If World_GetWorldInfo("QuestLogSize") > 0 Then Return True
	Out("Quest log is empty. Waiting for it to load.")
	Local $l_h_Wait = TimerInit()
	While TimerDiff($l_h_Wait) < 2500
		Sleep(200)
		If World_GetWorldInfo("QuestLogSize") > 0 Then Return True
	WEnd
	Return False
EndFunc

#EndRegion Progress

#Region Status Check
; Inventory, quest, and map check. Returns the first incomplete step.
; Used when this character has no progress file yet.
Func Leveler_StatusCheck()
	Leveler_WaitForQuestLog()
	Local $l_i_IncomingStep = $g_i_Step
	Local $l_i_Map = Map_GetMapID()
	Local $l_b_Cho = Map_IsMapUnlocked($MAP_CHO_OUTPOST) Or $l_i_Map = $MAP_CHO_OUTPOST Or $l_i_Map = $MAP_CHO_MISSION
	Local $l_b_RanMusu = Map_IsMapUnlocked($MAP_RAN_MUSU) Or $l_i_Map = $MAP_RAN_MUSU Or $l_i_Map = $MAP_CHO_EXPLORABLE Or $l_i_Map = $MAP_KINYA
	Local $l_b_Seitung = Map_IsMapUnlocked($MAP_SEITUNG) Or $l_i_Map = $MAP_SEITUNG Or $l_i_Map = $MAP_SAOSHANG Or $l_i_Map = $MAP_JAYA Or $l_i_Map = $MAP_HAIJU Or $l_i_Map = $MAP_ZEN_OP
	Local $l_b_TsumeiPath = $l_i_Map = $MAP_TSUMEI Or $l_i_Map = $MAP_PANJIANG
	Local $l_b_ZenOp = Map_IsMapUnlocked($MAP_ZEN_OP) Or $l_i_Map = $MAP_ZEN_OP
	Local $l_b_ToZenPath = $l_i_Map = $MAP_JAYA Or $l_i_Map = $MAP_HAIJU
	Local $l_b_ShingJea = Map_IsMapUnlocked($MAP_SHING_JEA) Or $l_i_Map = $MAP_SHING_JEA Or $l_b_Cho Or $l_b_RanMusu Or $l_b_Seitung
	Local $l_b_SeitungArmor = Leveler_HasSeitungArmor()
	Local $l_b_Marketplace = Map_IsMapUnlocked($MAP_MARKETPLACE) Or $l_i_Map = $MAP_MARKETPLACE Or $l_i_Map = $MAP_KAINENG_DOCKS Or $l_i_Map = $MAP_BUKDEK Or $l_i_Map = $MAP_WAJJUN Or $l_i_Map = $MAP_KAINENG Or Leveler_IsStarsChainMap($l_i_Map)
	Local $l_b_Kaineng = Map_IsMapUnlocked($MAP_KAINENG) Or $l_i_Map = $MAP_KAINENG
	Local $l_b_MaxArmor = Leveler_HasMaxArmor()
	Local $l_b_Eotn = Leveler_EotnUnlocked() Or Leveler_IsEotnMap($l_i_Map) Or $l_i_Map = $MAP_HOM Or $l_i_Map = $MAP_AB
	Local $l_i_Level = Leveler_PlayerLevel()
	Local $l_b_Gunnar = Map_IsMapUnlocked($MAP_GUNNAR) Or $l_i_Map = $MAP_GUNNAR Or $l_i_Map = $MAP_NORRHART
	Local $l_b_Lions = Leveler_LionsArchUnlocked() Or Leveler_IsLionsArchMap($l_i_Map) Or $l_i_Map = $MAP_LIONS_GATE
	Local $l_b_Kamadan = Leveler_KamadanUnlocked() Or Leveler_IsKamadanMap($l_i_Map) Or $l_i_Map = $MAP_SUN_DOCKS Or $l_i_Map = $MAP_CONSULATE Or $l_i_Map = $MAP_DOCKS
	Local $l_b_Docks = Map_IsMapUnlocked($MAP_DOCKS) Or $l_i_Map = $MAP_DOCKS
	Local $i

	For $i = 0 To $LEVELER_STEP_COUNT - 1
		$g_ab_StepDone[$i] = False
	Next

	Leveler_RefreshQuestFlags(False)

	; Monastery tutorial is character-specific. Account map unlocks, storage
	; pointers, and account skill unlocks must not skip Secondary / Xunlai / craft.
	$g_ab_StepDone[$LEVELER_STEP_OVERLOOK] = $l_b_ShingJea And Not Leveler_OnOverlook()
	; Do not treat reward-ready (#440 still in the log) as done. QuestLogCompleted is IsCompleted,
	; which skipped Forming A Party and jumped to Secondary on a fresh character mid-hand-in.
	$g_ab_StepDone[$LEVELER_STEP_PARTY] = (Not Leveler_QuestNeedsHandIn($QUEST_FORMING_A_PARTY)) And (Leveler_IsQuestDone($QUEST_FORMING_A_PARTY) Or Leveler_QuestFinished($QUEST_FORMING_A_PARTY) Or Leveler_HasSecondaryProfession() Or Leveler_HasQuest($QUEST_SECONDARY) Or Leveler_HasQuest($QUEST_FORMAL_INTRO))
	$g_ab_StepDone[$LEVELER_STEP_SECONDARY] = Leveler_SecondaryStepReadyToLeave()
	$g_ab_StepDone[$LEVELER_STEP_XUNLAI] = Leveler_XunlaiUnlocked()
	; After Road / Seitung, do not send this character back to the monastery weapon/armor crafts.
	Local $l_b_PastMonArmor = Leveler_PastMonasteryArmor()
	$g_ab_StepDone[$LEVELER_STEP_WEAPON] = (Leveler_HasCraftedWeapon() And Leveler_IsModelEquipped($MODEL_CLAIRVOYANT_STAFF)) Or $l_b_PastMonArmor
	$g_ab_StepDone[$LEVELER_STEP_ARMOR] = Leveler_ArmorSetEquipped(Leveler_GetMonasteryPieces()) Or $l_b_PastMonArmor
	$g_ab_StepDone[$LEVELER_STEP_DESTROY] = (Not Leveler_HasStarterArmor() And (Leveler_HasMonasteryArmor() Or $l_b_SeitungArmor)) Or $l_b_PastMonArmor
	$g_ab_StepDone[$LEVELER_STEP_BAGS] = Leveler_HasExtendedBags()
	$g_ab_StepDone[$LEVELER_STEP_TO_CHO] = $l_b_RanMusu Or $l_b_Seitung Or ($l_b_Cho And Not Leveler_HasIncompleteQuest($QUEST_FORMAL_INTRO) And Leveler_FormalIntroductionTurnedIn())
	$g_ab_StepDone[$LEVELER_STEP_SKILLS] = Leveler_ZhaoDiSkillsUnlocked() Or Leveler_QuestProgress($QUEST_LOST_TREASURE) Or Leveler_HasLaterQuest()
	$g_ab_StepDone[$LEVELER_STEP_CHO_MISSION] = $l_b_RanMusu Or $l_b_Seitung Or $l_b_TsumeiPath

	$g_ab_StepDone[$LEVELER_STEP_ATTR_1] = Leveler_LostTreasureAlreadyDone()
	If Leveler_QuestNeedsHandIn($QUEST_WARNING_TENGU) Or Not Leveler_WarningTheTenguDone() Then
		$g_ab_StepDone[$LEVELER_STEP_TENGU] = False
	Else
		$g_ab_StepDone[$LEVELER_STEP_TENGU] = True
		Leveler_MarkQuestDone($QUEST_WARNING_TENGU)
	EndIf
	If Leveler_QuestNeedsHandIn($QUEST_THREAT_GROWS) Then
		$g_ab_StepDone[$LEVELER_STEP_THREAT] = False
	ElseIf Leveler_HasQuest($QUEST_JOURNEY_MASTER) Or Leveler_QuestNeedsHandIn($QUEST_JOURNEY_MASTER) Or Leveler_QuestNeedsHandIn($QUEST_ROAD_LESS) Or $l_b_Seitung Then
		$g_ab_StepDone[$LEVELER_STEP_THREAT] = True
		Leveler_MarkQuestDone($QUEST_THREAT_GROWS)
	Else
		$g_ab_StepDone[$LEVELER_STEP_THREAT] = Leveler_IsQuestDone($QUEST_THREAT_GROWS) Or Leveler_QuestFinished($QUEST_THREAT_GROWS)
	EndIf
	If Leveler_QuestNeedsHandIn($QUEST_ROAD_LESS) Or Leveler_HasQuest($QUEST_JOURNEY_MASTER) Then
		$g_ab_StepDone[$LEVELER_STEP_ROAD] = False
	Else
		$g_ab_StepDone[$LEVELER_STEP_ROAD] = Leveler_RoadLessTraveledDone()
	EndIf
	$g_ab_StepDone[$LEVELER_STEP_SEITUNG] = Leveler_ArmorSetEquipped(Leveler_GetSeitungPieces()) Or $l_b_MaxArmor Or $l_b_Kaineng Or $l_b_Eotn Or $l_b_Gunnar Or $l_b_Lions Or $l_b_Kamadan
	; Owning Seitung pieces is not required. After max armor / Destroy Seitung those models are gone.
	If $l_b_MaxArmor Or $l_b_Kaineng Or $l_b_Eotn Or $l_b_Marketplace Then
		$g_ab_StepDone[$LEVELER_STEP_DESTROY_MON] = True
	Else
		$g_ab_StepDone[$LEVELER_STEP_DESTROY_MON] = (Not Leveler_HasMonasteryArmor()) And ($l_b_SeitungArmor Or $l_b_ZenOp Or $l_b_ToZenPath)
	EndIf
	; Jaya Bluffs and Haiju Lagoon are the walk to the gate, not the end of the step.
	$g_ab_StepDone[$LEVELER_STEP_TO_ZEN] = $l_b_ZenOp
	; A character already past Zen does not go back to Shing Jea for the second trainer visit.
	$g_ab_StepDone[$LEVELER_STEP_SKILLS2] = Leveler_Skills2Unlocked() Or $l_b_Marketplace Or $l_b_Kaineng Or $l_b_Eotn
	$g_ab_StepDone[$LEVELER_STEP_ZEN_MISSION] = $l_b_Marketplace Or ($l_b_ZenOp And $l_i_Map = $MAP_SEITUNG And Map_GetInstanceInfo("IsOutpost") And Not $l_b_ToZenPath)
	$g_ab_StepDone[$LEVELER_STEP_TO_MARKET] = (Map_IsMapUnlocked($MAP_MARKETPLACE) Or $l_i_Map = $MAP_MARKETPLACE Or $l_b_Kaineng Or $l_i_Map = $MAP_BUKDEK Or $l_i_Map = $MAP_WAJJUN Or Leveler_IsStarsChainMap($l_i_Map)) And ($l_i_Map <> $MAP_KAINENG_DOCKS Or Map_IsMapUnlocked($MAP_MARKETPLACE))
	$g_ab_StepDone[$LEVELER_STEP_TO_KC] = $l_b_Kaineng
	$g_ab_StepDone[$LEVELER_STEP_MAX_ARMOR] = Leveler_ArmorSetEquipped(Leveler_GetMaxArmorPieces())
	$g_ab_StepDone[$LEVELER_STEP_DESTROY_SEITUNG] = $g_ab_StepDone[$LEVELER_STEP_MAX_ARMOR] And Not $l_b_SeitungArmor
	$g_ab_StepDone[$LEVELER_STEP_CURE] = Leveler_CureStepComplete()
	$g_ab_StepDone[$LEVELER_STEP_BURDEN] = Leveler_MastersBurdenDone()
	; Mox: in the party, AddHero works, or this character already reached EotN.
	$g_ab_StepDone[$LEVELER_STEP_UNLOCK_MOX] = Leveler_HasMoxUnlocked()
	$g_ab_StepDone[$LEVELER_STEP_TO_BOREAL] = Leveler_HasMoxUnlocked() And (Map_IsMapUnlocked($MAP_BOREAL) Or $l_i_Map = $MAP_BOREAL Or $l_i_Map = $MAP_ICE_CLIFF Or $l_b_Eotn) And $l_i_Map <> $MAP_TUNNELS
	$g_ab_StepDone[$LEVELER_STEP_TO_EOTN] = $l_b_Eotn And $l_i_Map <> $MAP_ICE_CLIFF
	$g_ab_StepDone[$LEVELER_STEP_EOTN_POOL] = Leveler_EotnPoolReady()
	; Live EotN: Against the Destroyers in the log means Hall of Monuments next.
	If Leveler_HasIncompleteQuest($QUEST_AGAINST_DESTROYERS) And Not Leveler_HomHeroesTalked() And Not Leveler_HasNornbearTracking() And (Leveler_IsEotnMap($l_i_Map) Or $l_i_Map = $MAP_HOM) Then
		$g_ab_StepDone[$LEVELER_STEP_TO_EOTN] = True
		$g_ab_StepDone[$LEVELER_STEP_EOTN_POOL] = False
		Out("Against the Destroyers is in the log. Next is Hall of Monuments.")
	EndIf
	If Leveler_ReachedGunnarsHold() Then
		$g_ab_StepDone[$LEVELER_STEP_EOTN_POOL] = True
		$g_ab_StepDone[$LEVELER_STEP_TO_GUNNAR] = True
	ElseIf Leveler_HomHeroesTalked() Then
		$g_ab_StepDone[$LEVELER_STEP_EOTN_POOL] = True
	EndIf
	If Leveler_HasNornbearTracking() Then
		$g_ab_StepDone[$LEVELER_STEP_TO_EOTN] = True
		$g_ab_StepDone[$LEVELER_STEP_EOTN_POOL] = True
	EndIf
	$g_ab_StepDone[$LEVELER_STEP_FARM_20] = $g_ab_StepDone[$LEVELER_STEP_FARM_20] Or $l_i_Level >= 20
	If Not $g_ab_StepDone[$LEVELER_STEP_ATTR_2] Then $g_ab_StepDone[$LEVELER_STEP_ATTR_2] = Leveler_UnwelcomeGuestDone()
	If Not $g_ab_StepDone[$LEVELER_STEP_TO_GUNNAR] Then $g_ab_StepDone[$LEVELER_STEP_TO_GUNNAR] = Leveler_HasNornbearTracking() And Map_IsMapUnlocked($MAP_GUNNAR) And $l_i_Map <> $MAP_ICE_CLIFF And $l_i_Map <> $MAP_NORRHART And Not Leveler_IsEotnMap($l_i_Map) And $l_i_Map <> $MAP_HOM
	$g_ab_StepDone[$LEVELER_STEP_KILROY] = Leveler_PunchClownDone()
	$g_ab_StepDone[$LEVELER_STEP_TO_LA] = $l_b_Lions And $l_i_Map <> $MAP_BEJUNKAN
	$g_ab_StepDone[$LEVELER_STEP_TO_KAMADAN] = $l_b_Kamadan
	$g_ab_StepDone[$LEVELER_STEP_TO_DOCKS] = $l_b_Docks
	$g_ab_StepDone[$LEVELER_STEP_UNLOCK_OLIAS] = Leveler_HasOliasUnlocked() Or (Leveler_IsQuestDone($QUEST_OLIAS) And Not Leveler_HasIncompleteQuest($QUEST_OLIAS))
	; Olias in the log / reward-ready means this character is past Unwelcome/Seitung.
	If Not Leveler_HasOliasUnlocked() And (Leveler_HasIncompleteQuest($QUEST_OLIAS) Or Leveler_OliasReadyToTurnIn()) Then
		Local $l_i_BeforeOlias
		For $l_i_BeforeOlias = 0 To $LEVELER_STEP_UNLOCK_OLIAS - 1
			$g_ab_StepDone[$l_i_BeforeOlias] = True
		Next
		$g_ab_StepDone[$LEVELER_STEP_UNLOCK_OLIAS] = False
		Out("All for One and One for Justice needs Kamadan. Staying on Unlock Olias.")
	EndIf
	; Step 38 always unlocks secondary professions at the Great Temple.
	$g_ab_StepDone[$LEVELER_STEP_UNLOCK_PROFS] = $g_b_SecondaryProfsTalked
	$g_ab_StepDone[$LEVELER_STEP_DONE] = $g_ab_StepDone[$LEVELER_STEP_UNLOCK_PROFS] And $g_ab_StepDone[$LEVELER_STEP_UNLOCK_OLIAS]

	; No fill-forward. Account skills, storage pointers, and courtyard unlocks
	; must not mark the tutorial quests complete on a fresh character.
	; Cure pin is last so An Unwelcome Guest cannot reopen after the other rules.
	Leveler_PinSearchForACure($l_i_IncomingStep)
	; Later map unlocks must not skip the Small Equipment Pack.
	If Not Leveler_HasExtendedBags() Then $g_ab_StepDone[$LEVELER_STEP_BAGS] = False
	; Level 20 finishes Gunnar, Kilroy, and the farm. Do not reopen those steps.
	Leveler_MarkStepsDoneThroughLevel20()
	Return Leveler_FirstIncompleteStep()
EndFunc

; Level 20 means every step through Farm Until Level 20 is finished.
Func Leveler_MarkStepsDoneThroughLevel20()
	If Leveler_PlayerLevel() < 20 Then Return
	Local $l_i_Before
	For $l_i_Before = 0 To $LEVELER_STEP_FARM_20
		$g_ab_StepDone[$l_i_Before] = True
	Next
EndFunc

; A level 20 character does not go back to Kilroy or any earlier step.
; Returns the step to run, and writes that resume point when the step moves forward.
Func Leveler_SkipStepsBeforeLevel20($a_i_Step)
	If $a_i_Step < 0 Then $a_i_Step = 0
	If Leveler_PlayerLevel() < 20 Then Return $a_i_Step
	If $a_i_Step > $LEVELER_STEP_FARM_20 Then Return $a_i_Step
	Local $l_i_Next = Leveler_StatusCheck()
	If $l_i_Next <= $LEVELER_STEP_FARM_20 Then $l_i_Next = $LEVELER_STEP_ATTR_2
	If $l_i_Next > $LEVELER_STEP_DONE Then $l_i_Next = $LEVELER_STEP_DONE
	Out("Level " & Leveler_PlayerLevel() & " reached. Skipping steps before " & $g_as_StepNames[$l_i_Next] & ".")
	Local $l_s_Name = Leveler_ProgressCharName()
	Local $l_i_Last = $l_i_Next - 1
	If $l_s_Name <> "" Then
		If Leveler_WriteProgressThrough($l_s_Name, $l_i_Last, False, $l_i_Next) Then
			$l_i_Last = Leveler_ReadLastCompletedStep($l_s_Name)
		EndIf
	EndIf
	Leveler_ApplyLoggedProgress($l_i_Last, $l_i_Next)
	Return $l_i_Next
EndFunc

; Lowest unfinished step index.
Func Leveler_FirstIncompleteStep()
	Local $i
	For $i = 0 To $LEVELER_STEP_COUNT - 1
		If $g_ab_StepDone[$i] Then ContinueLoop
		Return $i
	Next
	Return $LEVELER_STEP_DONE
EndFunc

#EndRegion Status Check

#Region Progress Log
; One text file per character. Each completed step is a line.
; "# Current step: N" is the step that was running. A restart continues at that step
; when the script stopped before the step could be marked completed.
; When the file does not exist yet, Leveler_StatusCheck finds the step and the file is created from that.

Func Leveler_ProgressCharName()
	Local $l_s_Name = ""
	If $g_b_BotCoreInitialized Then $l_s_Name = Leveler_NormCharName(Player_GetCharName())
	If $l_s_Name = "" Then $l_s_Name = Leveler_NormCharName(GUICtrlRead($g_h_NameCombo))
	Return $l_s_Name
EndFunc

Func Leveler_ProgressSafeName($a_s_Name)
	Local $l_s_Safe = StringRegExpReplace($a_s_Name, '[\\/:*?"<>|]', "_")
	$l_s_Safe = StringRegExpReplace($l_s_Safe, '[. ]+$', "")
	$l_s_Safe = StringStripWS($l_s_Safe, 3)
	If $l_s_Safe = "" Then $l_s_Safe = "character"
	Return $l_s_Safe
EndFunc

Func Leveler_ProgressFile($a_s_Name)
	Return @ScriptDir & "\Progress\" & Leveler_ProgressSafeName($a_s_Name) & ".txt"
EndFunc

Func Leveler_ProgressStamp()
	Return @YEAR & "-" & @MON & "-" & @MDAY & " " & @HOUR & ":" & @MIN & ":" & @SEC
EndFunc

; Step index from a log line, or -1 for a comment, blank, or unreadable line.
Func Leveler_ProgressLineStep($a_s_Line)
	$a_s_Line = StringStripWS($a_s_Line, 3)
	If $a_s_Line = "" Or StringLeft($a_s_Line, 1) = "#" Then Return -1
	Local $l_s_Index = $a_s_Line
	Local $l_i_Tab = StringInStr($a_s_Line, @TAB)
	If $l_i_Tab > 1 Then $l_s_Index = StringLeft($a_s_Line, $l_i_Tab - 1)
	$l_s_Index = StringStripWS($l_s_Index, 3)
	If Not StringIsInt($l_s_Index) Then Return -1
	Local $l_i_Step = Int($l_s_Index)
	If $l_i_Step < 0 Or $l_i_Step >= $LEVELER_STEP_COUNT Then Return -1
	Return $l_i_Step
EndFunc

; Step index from a "# Current step: N" line, or -1.
Func Leveler_ProgressLineCurrent($a_s_Line)
	$a_s_Line = StringStripWS($a_s_Line, 3)
	Local $l_s_Prefix = "# Current step:"
	If StringLeft($a_s_Line, StringLen($l_s_Prefix)) <> $l_s_Prefix Then Return -1
	Local $l_s_Index = StringStripWS(StringTrimLeft($a_s_Line, StringLen($l_s_Prefix)), 3)
	Local $l_i_Tab = StringInStr($l_s_Index, @TAB)
	If $l_i_Tab > 1 Then $l_s_Index = StringLeft($l_s_Index, $l_i_Tab - 1)
	$l_s_Index = StringStripWS($l_s_Index, 3)
	If Not StringIsInt($l_s_Index) Then Return -1
	Local $l_i_Step = Int($l_s_Index)
	If $l_i_Step < 0 Or $l_i_Step >= $LEVELER_STEP_COUNT Then Return -1
	Return $l_i_Step
EndFunc

; False when the log was written for an earlier step order.
Func Leveler_ProgressMatchesRoute($a_s_Name)
	If $a_s_Name = "" Then Return False
	Local $l_s_Path = Leveler_ProgressFile($a_s_Name)
	If Not FileExists($l_s_Path) Then Return False
	Local $l_h_File = FileOpen($l_s_Path, 256)
	If $l_h_File = -1 Then Return False
	Local $l_b_Route = False
	While True
		Local $l_s_Line = FileReadLine($l_h_File)
		If @error Then ExitLoop
		$l_s_Line = StringStripWS($l_s_Line, 3)
		If $l_s_Line = "# Route: " & $LEVELER_ROUTE_ID Then $l_b_Route = True
		Local $l_i_Current = Leveler_ProgressLineCurrent($l_s_Line)
		If $l_i_Current >= 0 Then
			Local $l_as_Current = StringSplit($l_s_Line, @TAB)
			If $l_as_Current[0] >= 2 And $l_as_Current[2] <> $g_as_StepNames[$l_i_Current] Then
				FileClose($l_h_File)
				Return False
			EndIf
			ContinueLoop
		EndIf
		Local $l_i_Step = Leveler_ProgressLineStep($l_s_Line)
		If $l_i_Step < 0 Then ContinueLoop
		Local $l_as_Part = StringSplit($l_s_Line, @TAB)
		If $l_as_Part[0] >= 2 And $l_as_Part[2] <> $g_as_StepNames[$l_i_Step] Then
			FileClose($l_h_File)
			Return False
		EndIf
	WEnd
	FileClose($l_h_File)
	Return $l_b_Route
EndFunc

; Load stamps for steps already in the file. Returns the last completed step index, or -1.
; $a_i_Current is the step that was running, or -1 when the file has no current-step line.
Func Leveler_ReadProgress($a_s_Name, ByRef $a_as_Stamp, ByRef $a_i_Current)
	Local $i
	ReDim $a_as_Stamp[$LEVELER_STEP_COUNT]
	For $i = 0 To $LEVELER_STEP_COUNT - 1
		$a_as_Stamp[$i] = ""
	Next
	$a_i_Current = -1
	Local $l_i_Last = -1
	If $a_s_Name = "" Then Return -1
	Local $l_s_Path = Leveler_ProgressFile($a_s_Name)
	If Not FileExists($l_s_Path) Then Return -1
	Local $l_h_File = FileOpen($l_s_Path, 256)
	If $l_h_File = -1 Then Return -1
	While True
		Local $l_s_Line = FileReadLine($l_h_File)
		If @error Then ExitLoop
		Local $l_i_Current = Leveler_ProgressLineCurrent($l_s_Line)
		If $l_i_Current >= 0 Then
			$a_i_Current = $l_i_Current
			ContinueLoop
		EndIf
		Local $l_i_Step = Leveler_ProgressLineStep($l_s_Line)
		If $l_i_Step < 0 Then ContinueLoop
		Local $l_as_Part = StringSplit(StringStripWS($l_s_Line, 3), @TAB)
		If $l_as_Part[0] >= 3 Then $a_as_Stamp[$l_i_Step] = $l_as_Part[3]
		$l_i_Last = $l_i_Step
	WEnd
	FileClose($l_h_File)
	Return $l_i_Last
EndFunc

; Step that was running when the script last wrote the progress file, or -1.
Func Leveler_ReadCurrentStep($a_s_Name)
	Local $l_as_Stamp[1]
	Local $l_i_Current = -1
	Leveler_ReadProgress($a_s_Name, $l_as_Stamp, $l_i_Current)
	Return $l_i_Current
EndFunc

Func Leveler_ReadLastCompletedStep($a_s_Name)
	Local $l_as_Stamp[1]
	Local $l_i_Current = -1
	Return Leveler_ReadProgress($a_s_Name, $l_as_Stamp, $l_i_Current)
EndFunc

; Rewrite the log so it contains steps 0 through $a_i_LastDone, then the step to run next.
Func Leveler_WriteProgressThrough($a_s_Name, $a_i_LastDone, $a_b_FromCheck = False, $a_i_Current = -1)
	If $a_s_Name = "" Then Return False
	Local $l_as_Stamp[1]
	Local $l_i_HaveCurrent = -1
	Leveler_ReadProgress($a_s_Name, $l_as_Stamp, $l_i_HaveCurrent)
	If $a_i_LastDone > $LEVELER_STEP_COUNT - 1 Then $a_i_LastDone = $LEVELER_STEP_COUNT - 1
	If $a_i_Current < 0 Then $a_i_Current = $a_i_LastDone + 1
	If $a_i_Current < 0 Then $a_i_Current = 0
	If $a_i_Current > $LEVELER_STEP_DONE Then $a_i_Current = $LEVELER_STEP_DONE
	DirCreate(@ScriptDir & "\Progress")
	Local $l_s_Path = Leveler_ProgressFile($a_s_Name)
	Local $l_s_Tmp = $l_s_Path & ".tmp"
	Local $l_h_File = FileOpen($l_s_Tmp, 2 + 256)
	If $l_h_File = -1 Then
		Out("Could not write the progress log for " & $a_s_Name & ".")
		Return False
	EndIf
	FileWriteLine($l_h_File, "# Factions leveler progress")
	FileWriteLine($l_h_File, "# Route: " & $LEVELER_ROUTE_ID)
	FileWriteLine($l_h_File, "# Character: " & $a_s_Name)
	FileWriteLine($l_h_File, "# Each numbered line is a step this script completed.")
	FileWriteLine($l_h_File, "# Current step is the step that was running. A restart continues there.")
	If $a_b_FromCheck Then FileWriteLine($l_h_File, "# Seeded from a character check because no progress log existed.")
	Local $i
	For $i = 0 To $a_i_LastDone
		Local $l_s_Stamp = $l_as_Stamp[$i]
		If $l_s_Stamp = "" Then $l_s_Stamp = Leveler_ProgressStamp()
		FileWriteLine($l_h_File, $i & @TAB & $g_as_StepNames[$i] & @TAB & $l_s_Stamp)
	Next
	FileWriteLine($l_h_File, "# Current step: " & $a_i_Current & @TAB & $g_as_StepNames[$a_i_Current])
	FileClose($l_h_File)
	If Not FileMove($l_s_Tmp, $l_s_Path, 1) Then
		FileCopy($l_s_Tmp, $l_s_Path, 1)
		FileDelete($l_s_Tmp)
	EndIf
	Return True
EndFunc

; Remember the step that is running. Steps before it are stored as completed,
; so a stop during this step resumes here instead of at the first step.
Func Leveler_RecordCurrentStep($a_i_Step)
	If $a_i_Step < 0 Then Return
	If $a_i_Step >= $LEVELER_STEP_COUNT Then $a_i_Step = $LEVELER_STEP_DONE
	Local $l_s_Name = Leveler_ProgressCharName()
	If $l_s_Name = "" Then Return
	; Leave a brand-new character unwritten while it is still on the first step.
	If $a_i_Step = 0 And Not FileExists(Leveler_ProgressFile($l_s_Name)) Then Return
	Local $l_i_Have = Leveler_ReadCurrentStep($l_s_Name)
	If $l_i_Have = $a_i_Step And Leveler_ReadLastCompletedStep($l_s_Name) = $a_i_Step - 1 Then Return
	If Not Leveler_WriteProgressThrough($l_s_Name, $a_i_Step - 1, False, $a_i_Step) Then Return
	If $l_i_Have <> $a_i_Step Then
		Out("Saved current step " & $a_i_Step & " - " & $g_as_StepNames[$a_i_Step] & ". A restart continues here.")
	EndIf
EndFunc

; Mark finished steps completed and point the current step at the one after them.
Func Leveler_RecordCompletedRange($a_i_First, $a_i_Last)
	If $a_i_First < 0 Or $a_i_Last < 0 Then Return
	If $a_i_Last >= $LEVELER_STEP_COUNT Then $a_i_Last = $LEVELER_STEP_COUNT - 1
	Local $l_s_Name = Leveler_ProgressCharName()
	If $l_s_Name = "" Then
		Out("Completed step " & $a_i_Last & " but no character is selected, so it was not logged.")
		Return
	EndIf
	Local $l_i_Have = Leveler_ReadLastCompletedStep($l_s_Name)
	Local $l_i_LastDone = $a_i_Last
	If $l_i_Have > $l_i_LastDone Then $l_i_LastDone = $l_i_Have
	Local $l_i_Next = $l_i_LastDone + 1
	If $l_i_Next > $LEVELER_STEP_DONE Then $l_i_Next = $LEVELER_STEP_DONE
	If Not Leveler_WriteProgressThrough($l_s_Name, $l_i_LastDone, False, $l_i_Next) Then Return
	Local $i
	Local $l_i_From = $l_i_Have + 1
	If $l_i_From < $a_i_First Then $l_i_From = $a_i_First
	For $i = $l_i_From To $a_i_Last
		Out("Logged completed step " & $i & " - " & $g_as_StepNames[$i] & ".")
	Next
EndFunc

; Profession Changer dialogs are finished. Mark step 38 done on the GUI step list.
Func Leveler_MarkProfessionUnlockDone()
	$g_ab_StepDone[$LEVELER_STEP_UNLOCK_PROFS] = True
	Leveler_RefreshStepList($LEVELER_STEP_UNLOCK_PROFS)
EndFunc

Func Leveler_ApplyLoggedProgress($a_i_Last, $a_i_Next)
	Local $i
	For $i = 0 To $LEVELER_STEP_COUNT - 1
		$g_ab_StepDone[$i] = False
	Next
	If $a_i_Last >= 0 Then
		For $i = 0 To $a_i_Last
			If $i < $LEVELER_STEP_COUNT Then $g_ab_StepDone[$i] = True
		Next
	EndIf
	If $a_i_Next < 0 Then $a_i_Next = 0
	If $a_i_Next > $LEVELER_STEP_DONE Then $a_i_Next = $LEVELER_STEP_DONE
	$g_i_Step = $a_i_Next
	Leveler_RefreshStepList($a_i_Next)
EndFunc

; Say what the progress file shows, then where the run will continue.
Func Leveler_ConfirmLoggedStep($a_s_Name, $a_i_Last, $a_i_Next)
	If $a_i_Next < 0 Then $a_i_Next = 0
	If $a_i_Next >= $LEVELER_STEP_COUNT Then $a_i_Next = $LEVELER_STEP_DONE
	If $a_s_Name = "" Then
		Out("Selected step " & $a_i_Next & " - " & $g_as_StepNames[$a_i_Next] & ". Choose a character so the progress log can be saved.")
		Return
	EndIf
	Local $l_s_File = "Progress\" & Leveler_ProgressSafeName($a_s_Name) & ".txt"
	If $a_i_Last < 0 Then
		Out($l_s_File & " has no completed steps. Starting at step " & $a_i_Next & " - " & $g_as_StepNames[$a_i_Next] & ".")
		Return
	EndIf
	Out($l_s_File & " confirms the last completed step was " & $a_i_Last & " - " & $g_as_StepNames[$a_i_Last] & ".")
	If $a_i_Next < $LEVELER_STEP_DONE Then
		Out("Continuing at step " & $a_i_Next & " - " & $g_as_StepNames[$a_i_Next] & ".")
	EndIf
EndFunc

; Remember where the party is standing so the current step can continue from that coordinate.
Func Leveler_CaptureStartPosition()
	If Not Leveler_ClientIsReady() Then Leveler_WaitUntilMapReady()
	If Not Leveler_ClientIsReady() Then Return
	$g_i_StartResumeMap = Map_GetMapID()
	$g_f_StartResumeX = Agent_GetAgentInfo(-2, "X")
	$g_f_StartResumeY = Agent_GetAgentInfo(-2, "Y")
	Out("[Step] Start position map " & $g_i_StartResumeMap & " at " & Round($g_f_StartResumeX) & ", " & Round($g_f_StartResumeY) & ".")
EndFunc

; Resume after the last logged step. With no file, check the character and write that result.
Func Leveler_ResumeFromProgress()
	Leveler_CaptureStartPosition()
	Local $l_s_Name = Leveler_ProgressCharName()
	Local $l_b_HaveFile = $l_s_Name <> "" And FileExists(Leveler_ProgressFile($l_s_Name))
	Local $l_i_Last = -1
	Local $l_i_Next = 0
	If $l_b_HaveFile And Not Leveler_ProgressMatchesRoute($l_s_Name) Then
		Out("The progress log uses an earlier step order. Checking the character against the current route.")
		$l_i_Next = Leveler_StatusCheck()
		If $l_i_Next < 0 Then $l_i_Next = 0
		If $l_i_Next > 0 Then
			If Leveler_WriteProgressThrough($l_s_Name, $l_i_Next - 1, True) Then
				$l_i_Last = Leveler_ReadLastCompletedStep($l_s_Name)
			EndIf
		EndIf
	ElseIf $l_b_HaveFile Then
		$l_i_Last = Leveler_ReadLastCompletedStep($l_s_Name)
		$l_i_Next = $l_i_Last + 1
		If $l_i_Next < 0 Then $l_i_Next = 0
		If $l_i_Next > $LEVELER_STEP_DONE Then $l_i_Next = $LEVELER_STEP_DONE
		; A stop during a step leaves that step as current. Completed lines can lag behind it.
		Local $l_i_Current = Leveler_ReadCurrentStep($l_s_Name)
		If $l_i_Current > $l_i_Next And $l_i_Current < $LEVELER_STEP_COUNT Then
			Out("The last run stopped during step " & $l_i_Current & " - " & $g_as_StepNames[$l_i_Current] & ". Earlier steps stay completed.")
			If Leveler_WriteProgressThrough($l_s_Name, $l_i_Current - 1, False, $l_i_Current) Then
				$l_i_Last = Leveler_ReadLastCompletedStep($l_s_Name)
			EndIf
			$l_i_Next = $l_i_Current
		ElseIf $l_i_Current >= 0 And $l_i_Current < $l_i_Next Then
			; The run went back to an earlier step. Do not skip it because later lines are still in the file.
			Out("The last run went back to step " & $l_i_Current & " - " & $g_as_StepNames[$l_i_Current] & ".")
			If Leveler_WriteProgressThrough($l_s_Name, $l_i_Current - 1, False, $l_i_Current) Then
				$l_i_Last = Leveler_ReadLastCompletedStep($l_s_Name)
			EndIf
			$l_i_Next = $l_i_Current
		EndIf
		; A character that already bought the belt pouch still needs the Small Equipment Pack.
		If $l_i_Next > $LEVELER_STEP_BAGS And Not Leveler_HasExtendedBags() Then
			Out("Extend Inventory is not finished. The Small Equipment Pack is not equipped.")
			If Leveler_WriteProgressThrough($l_s_Name, $LEVELER_STEP_BAGS - 1, False, $LEVELER_STEP_BAGS) Then
				$l_i_Last = Leveler_ReadLastCompletedStep($l_s_Name)
			EndIf
			$l_i_Next = $LEVELER_STEP_BAGS
		EndIf
	Else
		If $l_s_Name = "" Then
			Out("No character is selected. Checking progress from the client.")
		Else
			Out("No progress log for " & $l_s_Name & ". Checking the character.")
		EndIf
		$l_i_Next = Leveler_StatusCheck()
		If $l_i_Next < 0 Then $l_i_Next = 0
		; A real find is saved. Step 0 is left unwritten so a late quest log can be checked again.
		If $l_s_Name <> "" And $l_i_Next > 0 Then
			If Leveler_WriteProgressThrough($l_s_Name, $l_i_Next - 1, True) Then
				$l_i_Last = Leveler_ReadLastCompletedStep($l_s_Name)
			EndIf
		EndIf
	EndIf
	; A skipped trainer visit can resume as complete. Reopen it until the changer dialogs are sent.
	If $l_i_Next >= $LEVELER_STEP_DONE And Not Leveler_RemainingSecondariesUnlocked() Then
		Out("Going to the Great Temple of Balthazar to unlock secondary professions.")
		$l_i_Next = $LEVELER_STEP_UNLOCK_PROFS
		$l_i_Last = $LEVELER_STEP_UNLOCK_OLIAS
		If $l_s_Name <> "" Then
			If Leveler_WriteProgressThrough($l_s_Name, $l_i_Last, False, $l_i_Next) Then
				$l_i_Last = Leveler_ReadLastCompletedStep($l_s_Name)
			EndIf
		EndIf
	EndIf
	Leveler_ApplyLoggedProgress($l_i_Last, $l_i_Next)
	; A progress log can still point at Kilroy after the character is already level 20.
	If Leveler_PlayerLevel() >= 20 And $g_i_Step <= $LEVELER_STEP_FARM_20 Then
		$l_i_Next = Leveler_SkipStepsBeforeLevel20($g_i_Step)
		$l_i_Last = $l_i_Next - 1
	EndIf
	Leveler_ConfirmLoggedStep($l_s_Name, $l_i_Last, $g_i_Step)
	If Not $l_b_HaveFile And $g_i_Step = 0 Then
		Out("Pick a step in the list if this character is already further along.")
	EndIf
	Return $g_i_Step
EndFunc

; Apply a list pick on the main loop. Doing it inside the list notification closes AutoIt.
Func Leveler_ApplyPendingStepPick()
	Local $l_i_Pick = $g_i_PendingStepPick
	$g_i_PendingStepPick = -1
	If $l_i_Pick < 0 Then Return
	Leveler_SyncProgressToSelection($l_i_Pick)
EndFunc

; The list selection is the next step. Log every step before it as completed.
Func Leveler_SyncProgressToSelection($a_i_Step)
	If $a_i_Step < 0 Then $a_i_Step = 0
	If $a_i_Step >= $LEVELER_STEP_COUNT Then $a_i_Step = $LEVELER_STEP_DONE
	Local $l_s_Name = Leveler_ProgressCharName()
	Local $l_i_Have = -2
	If $l_s_Name <> "" Then $l_i_Have = Leveler_ReadLastCompletedStep($l_s_Name)
	Local $l_i_Current = -1
	If $l_s_Name <> "" Then $l_i_Current = Leveler_ReadCurrentStep($l_s_Name)
	If $l_i_Have = $a_i_Step - 1 And $g_i_Step = $a_i_Step And $l_i_Current = $a_i_Step Then Return
	Local $l_i_Last = -1
	If $l_s_Name <> "" Then
		If Leveler_WriteProgressThrough($l_s_Name, $a_i_Step - 1) Then
			$l_i_Last = Leveler_ReadLastCompletedStep($l_s_Name)
		EndIf
	EndIf
	Leveler_ApplyLoggedProgress($l_i_Last, $a_i_Step)
	Leveler_ConfirmLoggedStep($l_s_Name, $l_i_Last, $a_i_Step)
EndFunc

; Mark every step up to $a_i_LastDone complete and refresh the list.
Func Leveler_MarkStepsThrough($a_i_LastDone)
	If $a_i_LastDone < 0 Then Return
	Local $i
	For $i = 0 To $a_i_LastDone
		If $i < $LEVELER_STEP_COUNT Then $g_ab_StepDone[$i] = True
	Next
	Leveler_RefreshStepList($g_i_Step)
EndFunc

#EndRegion Progress Log
