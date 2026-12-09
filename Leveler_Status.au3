#include-once

; Progress flags, skip rules, and the per-character log of completed steps.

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

; True when the sticky run flag (or QuestFinished) says this quest is done.
Func Leveler_IsQuestDone($a_i_QuestID)
	Local $l_i_Flag = Leveler_QuestFlagIndex($a_i_QuestID)
	If $l_i_Flag < 0 Then Return Leveler_QuestFinished($a_i_QuestID)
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

; A Master's Burden (#349). Max armor equipped means this character is already past it.
Func Leveler_MastersBurdenDone()
	If Leveler_ArmorSetEquipped(Leveler_GetMaxArmorPieces()) Then Return True
	If Leveler_HasIncompleteQuest($QUEST_MASTERS_BURDEN) Then Return False
	; Quest log bit only. Leveler_QuestFinished(#349) calls this function.
	If Quest_GetQuestInfo($QUEST_MASTERS_BURDEN, "IsCompleted") Then Return True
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

; True once this character has reached Gunnar's Hold or a later outpost.
Func Leveler_ReachedGunnarsHold()
	If $g_b_ReachedGunnar Then Return True
	Local $l_i_Map = Map_GetMapID()
	If $l_i_Map = $MAP_GUNNAR Or $l_i_Map = $MAP_KILROY Or $l_i_Map = $MAP_FRONIS Then
		$g_b_ReachedGunnar = True
		Return True
	EndIf
	; After leaving Gunnar (Lion's Arch / Kamadan / Olias), keep the sticky so
	; An Unwelcome Guest does not rewind to Seitung Harbor on Refresh.
	If $l_i_Map = $MAP_LIONS_ARCH Or $l_i_Map = $MAP_LIONS_GATE Or $l_i_Map = $MAP_BEJUNKAN Then
		$g_b_ReachedGunnar = True
		Return True
	EndIf
	If $l_i_Map = $MAP_KAMADAN Or $l_i_Map = $MAP_SUN_DOCKS Or $l_i_Map = $MAP_CONSULATE Or $l_i_Map = $MAP_DOCKS Or $l_i_Map = $MAP_BLOODSTONE_FEN Then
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
	If Map_IsMapUnlocked($MAP_GUNNAR) And (Map_IsMapUnlocked($MAP_LIONS_ARCH) Or Map_IsMapUnlocked($MAP_KAMADAN) Or Map_IsMapUnlocked($MAP_DOCKS)) Then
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

; An Unwelcome Guest is handed in, or the character is already past Seitung.
Func Leveler_UnwelcomeGuestDone()
	If Leveler_HasIncompleteQuest($QUEST_UNWELCOME) Then Return False
	If Leveler_ReachedGunnarsHold() Then Return True
	If Leveler_HasNornbearTracking() Then Return True
	If Leveler_IsQuestDone($QUEST_UNWELCOME) Then Return True
	If Leveler_QuestFinished($QUEST_UNWELCOME) Then Return True
	; Already past Gunnar / Kryta. Do not rewind to Seitung Harbor for Zunraa.
	If Map_IsMapUnlocked($MAP_GUNNAR) Or Map_IsMapUnlocked($MAP_LIONS_ARCH) Or Map_IsMapUnlocked($MAP_KAMADAN) Then Return True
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

; True when Kaineng interrupt skills (and Backfire, if Mesmer) are learnt.
Func Leveler_Skills2Unlocked()
	Return Leveler_InterruptSkillsUnlocked()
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
	If $l_i_Map = $MAP_KAINENG Or $l_i_Map = $MAP_MARKETPLACE Or $l_i_Map = $MAP_EOTN Or $l_i_Map = $MAP_HOM Or $l_i_Map = $MAP_BOREAL Then Return True
	If Map_IsMapUnlocked($MAP_KAINENG) Or Map_IsMapUnlocked($MAP_EOTN) Or Map_IsMapUnlocked($MAP_MARKETPLACE) Then Return True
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

#EndRegion Progress

#Region Progress Log
; One text file per character. Each completed step is a line. A restart reads the last line.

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

; Load stamps for steps already in the file. Returns the last line's step index, or -1.
Func Leveler_ReadProgress($a_s_Name, ByRef $a_as_Stamp)
	Local $i
	ReDim $a_as_Stamp[$LEVELER_STEP_COUNT]
	For $i = 0 To $LEVELER_STEP_COUNT - 1
		$a_as_Stamp[$i] = ""
	Next
	Local $l_i_Last = -1
	If $a_s_Name = "" Then Return -1
	Local $l_s_Path = Leveler_ProgressFile($a_s_Name)
	If Not FileExists($l_s_Path) Then Return -1
	Local $l_h_File = FileOpen($l_s_Path, 256)
	If $l_h_File = -1 Then Return -1
	While True
		Local $l_s_Line = FileReadLine($l_h_File)
		If @error Then ExitLoop
		Local $l_i_Step = Leveler_ProgressLineStep($l_s_Line)
		If $l_i_Step < 0 Then ContinueLoop
		Local $l_as_Part = StringSplit(StringStripWS($l_s_Line, 3), @TAB)
		If $l_as_Part[0] >= 3 Then $a_as_Stamp[$l_i_Step] = $l_as_Part[3]
		$l_i_Last = $l_i_Step
	WEnd
	FileClose($l_h_File)
	Return $l_i_Last
EndFunc

Func Leveler_ReadLastCompletedStep($a_s_Name)
	Local $l_as_Stamp[1]
	Return Leveler_ReadProgress($a_s_Name, $l_as_Stamp)
EndFunc

; Rewrite the log so it contains steps 0 through $a_i_LastDone and nothing after.
Func Leveler_WriteProgressThrough($a_s_Name, $a_i_LastDone)
	If $a_s_Name = "" Then Return False
	Local $l_as_Stamp[1]
	Leveler_ReadProgress($a_s_Name, $l_as_Stamp)
	If $a_i_LastDone > $LEVELER_STEP_COUNT - 1 Then $a_i_LastDone = $LEVELER_STEP_COUNT - 1
	DirCreate(@ScriptDir & "\Progress")
	Local $l_s_Path = Leveler_ProgressFile($a_s_Name)
	Local $l_s_Tmp = $l_s_Path & ".tmp"
	Local $l_h_File = FileOpen($l_s_Tmp, 2 + 256)
	If $l_h_File = -1 Then
		Out("Could not write the progress log for " & $a_s_Name & ".")
		Return False
	EndIf
	FileWriteLine($l_h_File, "# Factions leveler progress")
	FileWriteLine($l_h_File, "# Character: " & $a_s_Name)
	FileWriteLine($l_h_File, "# The last line is the last step this script completed.")
	Local $i
	For $i = 0 To $a_i_LastDone
		Local $l_s_Stamp = $l_as_Stamp[$i]
		If $l_s_Stamp = "" Then $l_s_Stamp = Leveler_ProgressStamp()
		FileWriteLine($l_h_File, $i & @TAB & $g_as_StepNames[$i] & @TAB & $l_s_Stamp)
	Next
	FileClose($l_h_File)
	If Not FileMove($l_s_Tmp, $l_s_Path, 1) Then
		FileCopy($l_s_Tmp, $l_s_Path, 1)
		FileDelete($l_s_Tmp)
	EndIf
	Return True
EndFunc

; Append newly finished steps. Does not rewrite earlier lines.
Func Leveler_RecordCompletedRange($a_i_First, $a_i_Last)
	If $a_i_First < 0 Or $a_i_Last < 0 Then Return
	If $a_i_Last >= $LEVELER_STEP_COUNT Then $a_i_Last = $LEVELER_STEP_COUNT - 1
	Local $l_s_Name = Leveler_ProgressCharName()
	If $l_s_Name = "" Then
		Out("Completed step " & $a_i_Last & " but no character is selected, so it was not logged.")
		Return
	EndIf
	Local $l_i_Have = Leveler_ReadLastCompletedStep($l_s_Name)
	Local $l_i_From = $l_i_Have + 1
	If $l_i_From < $a_i_First Then $l_i_From = $a_i_First
	If $l_i_From > $a_i_Last Then Return
	Local $l_s_Path = Leveler_ProgressFile($l_s_Name)
	Local $l_b_New = Not FileExists($l_s_Path)
	DirCreate(@ScriptDir & "\Progress")
	Local $l_i_Mode = 1
	If $l_b_New Then $l_i_Mode = 2 + 256
	Local $l_h_File = FileOpen($l_s_Path, $l_i_Mode)
	If $l_h_File = -1 Then
		Out("Could not write the progress log for " & $l_s_Name & ".")
		Return
	EndIf
	If $l_b_New Then
		FileWriteLine($l_h_File, "# Factions leveler progress")
		FileWriteLine($l_h_File, "# Character: " & $l_s_Name)
		FileWriteLine($l_h_File, "# The last line is the last step this script completed.")
	EndIf
	Local $i
	For $i = $l_i_From To $a_i_Last
		FileWriteLine($l_h_File, $i & @TAB & $g_as_StepNames[$i] & @TAB & Leveler_ProgressStamp())
		Out("Logged completed step " & $i & " - " & $g_as_StepNames[$i] & ".")
	Next
	FileClose($l_h_File)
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

; Read the character log and resume on the step after the last completed one.
Func Leveler_ResumeFromProgress()
	Local $l_s_Name = Leveler_ProgressCharName()
	Local $l_i_Last = Leveler_ReadLastCompletedStep($l_s_Name)
	Local $l_i_Next = $l_i_Last + 1
	If $l_i_Next < 0 Then $l_i_Next = 0
	Leveler_ApplyLoggedProgress($l_i_Last, $l_i_Next)
	Leveler_ConfirmLoggedStep($l_s_Name, $l_i_Last, $g_i_Step)
	Return $g_i_Step
EndFunc

; The list selection is the next step. Log every step before it as completed.
Func Leveler_SyncProgressToSelection($a_i_Step)
	If $a_i_Step < 0 Then $a_i_Step = 0
	If $a_i_Step >= $LEVELER_STEP_COUNT Then $a_i_Step = $LEVELER_STEP_DONE
	Local $l_s_Name = Leveler_ProgressCharName()
	Local $l_i_Have = -2
	If $l_s_Name <> "" Then $l_i_Have = Leveler_ReadLastCompletedStep($l_s_Name)
	If $l_i_Have = $a_i_Step - 1 And $g_i_Step = $a_i_Step Then Return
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
