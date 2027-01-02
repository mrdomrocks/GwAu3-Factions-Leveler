#include-once

; Step dispatcher and per-step runners, grouped by campaign.

#Region Dispatcher
; Run one step: wait for the map, travel to its outpost, dispatch, then advance on success.
Func Leveler_ExecuteStep($a_i_Step)
	If $g_b_LevelerPaused Then Return False
	If Not Leveler_WaitUntilMapReady() Then Return False
	Local $l_i_Map = Map_GetMapID()
	; Pool work stays in the Hall. Gunnar, Kilroy, and the Punch-Out farm leave Eye of the North.
	If $a_i_Step < $LEVELER_STEP_TO_GUNNAR And Leveler_HasIncompleteQuest($QUEST_AGAINST_DESTROYERS) And Not Leveler_HomHeroesTalked() And (Leveler_IsEotnMap($l_i_Map) Or $l_i_Map = $MAP_HOM) And $a_i_Step <> $LEVELER_STEP_EOTN_POOL Then
		Out("[Step] Against the Destroyers is in the log. Not traveling for '" & $g_as_StepNames[$a_i_Step] & "'. Switching to Hall of Monuments.")
		$g_i_Step = $LEVELER_STEP_EOTN_POOL
		Leveler_UpdateStepCombo()
		$a_i_Step = $LEVELER_STEP_EOTN_POOL
		Leveler_RecordCurrentStep($a_i_Step)
	EndIf
	If $a_i_Step < $LEVELER_STEP_CURE And ($g_b_CureStepLocked Or Leveler_Quest336Seen()) And Not Leveler_CureStepComplete() Then
		Out("[Step] The Search For A Cure is still open. Not going back to '" & $g_as_StepNames[$a_i_Step] & "'.")
		$g_b_CureStepLocked = True
		$g_ab_StepDone[$LEVELER_STEP_CURE] = False
		$g_i_Step = $LEVELER_STEP_CURE
		Leveler_UpdateStepCombo()
		$a_i_Step = $LEVELER_STEP_CURE
		Leveler_RecordCurrentStep($a_i_Step)
	EndIf
	; Level 20 ends Kilroy, the farm, and every earlier step.
	If Leveler_PlayerLevel() >= 20 And $a_i_Step <= $LEVELER_STEP_FARM_20 Then
		$g_i_Step = Leveler_SkipStepsBeforeLevel20($a_i_Step)
		Leveler_UpdateStepCombo()
		Return False
	EndIf
	Leveler_RecordCurrentStep($a_i_Step)
	If Not Leveler_MaybeClaimInfiniteKits() Then Return False
	If Map_GetMapID() = $MAP_SEITUNG And Leveler_IsOutpost() Then Leveler_LeaveSeitungSpawn()
	Leveler_MaybeSellWhiteDrops()
	; Forming A Party runs before Mesmer skills exist. Do not spend points into a build on that step.
	If Leveler_IsOutpost() And $a_i_Step <> $LEVELER_STEP_PARTY Then Leveler_SpendAttributePoints()
	If Not Leveler_EnsureStepOutpost($a_i_Step) Then Return False
	If Map_GetMapID() = $MAP_SEITUNG And Leveler_IsOutpost() Then
		Leveler_LeaveSeitungSpawn()
		Leveler_MaybeSellWhiteDrops()
	EndIf
	If Leveler_IsWiped() Then
		Out("[Step] Wipe detected before '" & $g_as_StepNames[$a_i_Step] & "'. Recovering.")
		Leveler_RecoverWipe()
		Return False
	EndIf

	Local $l_b_Ok = False
	Switch $a_i_Step
		Case $LEVELER_STEP_OVERLOOK
			$l_b_Ok = Leveler_Step_ExitOverlook()
		Case $LEVELER_STEP_PARTY
			$l_b_Ok = Leveler_Step_FormingAParty()
		Case $LEVELER_STEP_SECONDARY
			$l_b_Ok = Leveler_Step_UnlockSecondary()
		Case $LEVELER_STEP_XUNLAI
			$l_b_Ok = Leveler_Step_UnlockXunlai()
		Case $LEVELER_STEP_WEAPON
			$l_b_Ok = Leveler_Step_CraftWeapon()
		Case $LEVELER_STEP_ARMOR
			$l_b_Ok = Leveler_Step_CraftMonasteryArmor()
		Case $LEVELER_STEP_DESTROY
			$l_b_Ok = Leveler_Step_DestroyStarter()
		Case $LEVELER_STEP_BAGS
			$l_b_Ok = Leveler_Step_ExtendInventory()
		Case $LEVELER_STEP_TO_CHO
			$l_b_Ok = Leveler_Step_ToChosEstate()
		Case $LEVELER_STEP_SKILLS
			$l_b_Ok = Leveler_Step_UnlockSkills()
		Case $LEVELER_STEP_CHO_MISSION
			$l_b_Ok = Leveler_Step_ChosMission()
		Case $LEVELER_STEP_ATTR_1
			$l_b_Ok = Leveler_Step_LostTreasure()
		Case $LEVELER_STEP_TENGU
			$l_b_Ok = Leveler_Step_WarningTheTengu()
		Case $LEVELER_STEP_THREAT
			$l_b_Ok = Leveler_Step_TheThreatGrows()
		Case $LEVELER_STEP_ROAD
			$l_b_Ok = Leveler_Step_TheRoadLessTraveled()
		Case $LEVELER_STEP_SEITUNG
			$l_b_Ok = Leveler_Step_CraftSeitungArmor()
		Case $LEVELER_STEP_DESTROY_MON
			$l_b_Ok = Leveler_Step_DestroyMonastery()
		Case $LEVELER_STEP_TO_ZEN
			$l_b_Ok = Leveler_Step_ToZenDaijun()
		Case $LEVELER_STEP_SKILLS2
			$l_b_Ok = Leveler_Step_CompleteSkillsTraining()
		Case $LEVELER_STEP_ZEN_MISSION
			$l_b_Ok = Leveler_Step_ZenDaijunMission()
		Case $LEVELER_STEP_TO_MARKET
			$l_b_Ok = Leveler_Step_ToMarketplace()
		Case $LEVELER_STEP_TO_KC
			$l_b_Ok = Leveler_Step_ToKainengCenter()
		Case $LEVELER_STEP_MAX_ARMOR
			$l_b_Ok = Leveler_Step_CraftMaxArmor()
		Case $LEVELER_STEP_DESTROY_SEITUNG
			$l_b_Ok = Leveler_Step_DestroySeitung()
		Case $LEVELER_STEP_CURE
			$l_b_Ok = Leveler_Step_SearchForACure()
		Case $LEVELER_STEP_BURDEN
			$l_b_Ok = Leveler_Step_AMastersBurden()
		Case $LEVELER_STEP_UNLOCK_MOX
			$l_b_Ok = Leveler_Step_UnlockMox()
		Case $LEVELER_STEP_TO_BOREAL
			$l_b_Ok = Leveler_Step_ToBorealStation()
		Case $LEVELER_STEP_TO_EOTN
			$l_b_Ok = Leveler_Step_ToEyeOfTheNorth()
		Case $LEVELER_STEP_EOTN_POOL
			$l_b_Ok = Leveler_Step_UnlockEotnPool()
		Case $LEVELER_STEP_TO_GUNNAR
			$l_b_Ok = Leveler_Step_ToGunnarsHold()
		Case $LEVELER_STEP_KILROY
			$l_b_Ok = Leveler_Step_UnlockKilroy()
		Case $LEVELER_STEP_FARM_20
			$l_b_Ok = Leveler_Step_FarmUntil20()
		Case $LEVELER_STEP_ATTR_2
			$l_b_Ok = Leveler_Step_AnUnwelcomeGuest()
		Case $LEVELER_STEP_TO_LA
			$l_b_Ok = Leveler_Step_ToLionsArch()
		Case $LEVELER_STEP_TO_KAMADAN
			$l_b_Ok = Leveler_Step_ToKamadan()
		Case $LEVELER_STEP_TO_DOCKS
			$l_b_Ok = Leveler_Step_ToConsulateDocks()
		Case $LEVELER_STEP_UNLOCK_OLIAS
			$l_b_Ok = Leveler_Step_UnlockOlias()
		Case $LEVELER_STEP_UNLOCK_PROFS
			$l_b_Ok = Leveler_Step_UnlockSecondaryProfs()
		Case Else
			Return True
	EndSwitch

	If Leveler_IsWiped() Then
		Leveler_RecoverWipe()
		Return False
	EndIf

	If $l_b_Ok Then
		If $a_i_Step = $LEVELER_STEP_SECONDARY And Not Leveler_SecondaryStepReadyToLeave() Then
			Out("[Step] #317 reward or Formal Introduction still missing. Staying on '" & $g_as_StepNames[$a_i_Step] & "'.")
			Return False
		EndIf
		If $a_i_Step = $LEVELER_STEP_SKILLS2 And Not Leveler_Skills2Unlocked() Then
			Out("[Step] Leech Signet is still missing. Staying on the Shing Jea trainer.")
			Return False
		EndIf
		If $a_i_Step = $LEVELER_STEP_BURDEN And Not Leveler_MastersBurdenDone() Then
			Out("[Step] A Master's Burden is not finished. Staying on this step.")
			Return False
		EndIf
		If $a_i_Step = $LEVELER_STEP_CURE And Not Leveler_CureStepComplete() Then
			Out("[Step] Search for a Cure or Seek out Brother Tosai still open. Staying on this step.")
			Return False
		EndIf
		If $a_i_Step = $LEVELER_STEP_MAX_ARMOR And Not Leveler_ArmorSetEquipped(Leveler_GetMaxArmorPieces()) Then
			Out("[Step] Max armor is not equipped. Staying on the crafter.")
			Return False
		EndIf
		If $a_i_Step = $LEVELER_STEP_DESTROY_SEITUNG And Not Leveler_ArmorSetEquipped(Leveler_GetMaxArmorPieces()) Then
			Out("[Step] Max armor is not equipped after destroying Seitung. Staying on this step.")
			Return False
		EndIf
		If $a_i_Step = $LEVELER_STEP_UNLOCK_MOX And Not Leveler_HasMoxUnlocked() Then
			Out("[Step] Mox is not on the hero list. Staying on Unlock Mox.")
			Return False
		EndIf
		If $a_i_Step = $LEVELER_STEP_UNLOCK_OLIAS And Not Leveler_HasOliasUnlocked() Then
			Out("[Step] Olias is not on the hero list. Staying on Unlock Olias.")
			Return False
		EndIf
		If $a_i_Step = $LEVELER_STEP_UNLOCK_PROFS And Not Leveler_RemainingSecondariesUnlocked() Then
			Out("[Step] Not every profession (including Paragon and Dervish) is selectable yet. Staying on this step.")
			Return False
		EndIf
		If $a_i_Step = $LEVELER_STEP_TO_BOREAL And Not Leveler_HasMoxUnlocked() Then
			Out("[Step] Mox is not unlocked. Not leaving Kaineng for Boreal.")
			Return False
		EndIf
		If $a_i_Step = $LEVELER_STEP_EOTN_POOL And Not Leveler_HomHeroesTalked() And Not Leveler_EotnPoolReady() Then
			Out("[Step] Hall of Monuments hero dialogs are not finished. Staying on this step.")
			Return False
		EndIf
		If $a_i_Step = $LEVELER_STEP_ATTR_2 And Not Leveler_UnwelcomeGuestDone() Then
			Out("[Step] An Unwelcome Guest is not finished. Staying on this step.")
			Return False
		EndIf
		If $a_i_Step = $LEVELER_STEP_TO_GUNNAR Then
			If Not Leveler_ReachedGunnarsHold() Then
				Out("[Step] Need Gunnar's Hold. Staying on this step.")
				Return False
			EndIf
		EndIf
		Local $l_i_Tracked = Leveler_TrackedQuestBlockingStep($a_i_Step)
		If $l_i_Tracked <> 0 Then
			Leveler_LogTrackedQuestBlock($a_i_Step, $l_i_Tracked)
			Return False
		EndIf
		Local $l_i_QuestID = Leveler_StepQuestID($a_i_Step)
		If $l_i_QuestID <> 0 And Leveler_QuestNeedsHandIn($l_i_QuestID) Then
			If $l_i_QuestID = $QUEST_FORMING_A_PARTY Then
				Out("[Step] Forming A Party still needs Ludo's reward in Sunqua Vale. Staying on this step.")
				Return False
			ElseIf Leveler_IsQuestDone($l_i_QuestID) Then
				Out("[Step] Quest #" & $l_i_QuestID & " complete dialog was not available. Moving on.")
			ElseIf $a_i_Step = $LEVELER_STEP_UNLOCK_OLIAS And Leveler_HasOliasUnlocked() Then
				; Hero unlock is enough even if the quest is still in the log.
			ElseIf $a_i_Step = $LEVELER_STEP_EOTN_POOL And (Leveler_HomHeroesTalked() Or Leveler_HasNornbearTracking()) Then
				; Hall dialogs, or Tracking the Nornbear in the log, finish Unlock Eye of the North.
			ElseIf Not (Leveler_ReachedGunnarsHold() And ($a_i_Step = $LEVELER_STEP_EOTN_POOL Or $a_i_Step = $LEVELER_STEP_TO_GUNNAR)) Then
				Out("[Step] Quest #" & $l_i_QuestID & " still needs its complete dialog. Staying on '" & $g_as_StepNames[$a_i_Step] & "'.")
				Return False
			EndIf
		EndIf
		Local $l_i_DoneThrough = $a_i_Step
		If $a_i_Step = $LEVELER_STEP_ATTR_1 And Leveler_WarningTheTenguDone() Then
			Out("[Step] Warning the Tengu already completed. Moving to The Threat Grows.")
			$l_i_DoneThrough = $LEVELER_STEP_TENGU
		EndIf
		Leveler_RecordCompletedRange($a_i_Step, $l_i_DoneThrough)
		$g_i_Step = $l_i_DoneThrough + 1
		If $g_i_Step >= $LEVELER_STEP_DONE Then $g_ab_StepDone[$LEVELER_STEP_DONE] = True
		$g_b_ExplorableResume = False
		Leveler_UpdateStepCombo()
		Return True
	EndIf
	Return False
EndFunc

; Empty backpack, belt pouch, and bag slots.
Func Leveler_EmptyBagSlots()
	Local $l_ai_Bags[4] = [$GC_I_INVENTORY_BACKPACK, $GC_I_INVENTORY_BELT_POUCH, $GC_I_INVENTORY_BAG1, $GC_I_INVENTORY_BAG2]
	Local $l_i_Empty = 0
	Local $b, $s
	For $b = 0 To 3
		If Item_GetBagPtr($l_ai_Bags[$b]) = 0 Then ContinueLoop
		For $s = 1 To Item_GetBagInfo($l_ai_Bags[$b], "Slots")
			If Item_GetItemBySlot($l_ai_Bags[$b], $s) = 0 Then $l_i_Empty += 1
		Next
	Next
	Return $l_i_Empty
EndFunc

; True when both infinite salvage and identification kits are in the bags.
Func Leveler_HasInfiniteKits()
	Return Leveler_CountModel($GC_I_MODELID_INFINITE_SALVAGE_KIT, False) > 0 And Leveler_CountModel($GC_I_MODELID_INFINITE_IDENTIFICATION_KIT, False) > 0
EndFunc

; One Purveyor trip after the Great Temple of Balthazar can be traveled to.
Func Leveler_MaybeClaimInfiniteKits()
	If $g_b_InfKitsClaimed Then Return True
	If $g_h_InfKitCheckbox = 0 Or Not GetChecked($g_h_InfKitCheckbox) Then Return True
	If Leveler_HasInfiniteKits() Then
		$g_b_InfKitsClaimed = True
		Out("[Kits] Infinite identification and salvage kits are already in the bags.")
		Return True
	EndIf
	If Not Map_IsMapUnlocked($MAP_GTOB) Then Return True
	If Map_GetInstanceInfo("IsLoading") Then Return True
	If Not Map_GetInstanceInfo("IsOutpost") Then Return True
	If Leveler_IsPunchoutMap() Then Return True
	If Leveler_EmptyBagSlots() < 2 Then
		If Not $g_b_InfKitsNoSpace Then
			Out("[Kits] Need two empty bag slots before picking up the infinite kits.")
			$g_b_InfKitsNoSpace = True
		EndIf
		Return True
	EndIf
	$g_b_InfKitsNoSpace = False

	Out("[Kits] Great Temple of Balthazar is unlocked. Picking up infinite kits from The Purveyor.")
	If Map_GetMapID() <> $MAP_GTOB Then
		If Not Leveler_Travel($MAP_GTOB) Then
			$g_i_InfKitTravelFails += 1
			Out("[Kits] Could not travel to the Great Temple of Balthazar.")
			If $g_i_InfKitTravelFails >= 3 Then
				$g_b_InfKitsClaimed = True
				Out("[Kits] Stopping infinite-kit pickup after repeated travel failures.")
			EndIf
			Return True
		EndIf
	EndIf

	If Not Leveler_MoveTo($PURVEYOR_X, $PURVEYOR_Y, False) Then Return False
	Local $l_i_Npc = Leveler_GetAgentByName("Purveyor")
	If $l_i_Npc = 0 Then $l_i_Npc = Leveler_GetNearestNPCAt($PURVEYOR_X, $PURVEYOR_Y, 600)
	If $l_i_Npc = 0 Then
		Out("[Kits] The Purveyor was not found.")
		Return False
	EndIf
	Agent_ChangeTarget($l_i_Npc)
	Sleep(150)
	Agent_GoNPC($l_i_Npc)
	Sleep(800)
	Out("[Kits] Sending dialog 0x8D to The Purveyor.")
	Game_Dialog($DIALOG_PURVEYOR_KITS)
	Sleep(800)

	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < 4000
		If Leveler_HasInfiniteKits() Then ExitLoop
		Sleep(250)
	WEnd
	$g_b_InfKitsClaimed = True
	If Leveler_HasInfiniteKits() Then
		Out("[Kits] Infinite Superior Salvage Kit (38621) and Infinite Identification Kit (38620) are in the bags.")
	Else
		Out("[Kits] Dialog 0x8D was sent. The infinite kits did not both appear. Not repeating the pickup.")
	EndIf
	Return True
EndFunc

#EndRegion Dispatcher

#Region Shing Jea Monastery
; Overlook through Zhao Di skills.

; Leave Monastery Overlook into Shing Jea Monastery.
Func Leveler_Step_ExitOverlook()
	$g_s_CurrentHeader = "Exit Monastery Overlook"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Map_GetMapID() = $MAP_SHING_JEA Then
		Out("[Step] Already in Shing Jea Monastery")
		Return True
	EndIf
	Leveler_SetPacifist()
	If Map_GetMapID() = $MAP_MONASTERY_OVERLOOK Then
		If Not Leveler_WalkRouteTo($g_af_OverlookRoute, -7048, 5817, False, "Monastery exit") Then Return False
	EndIf
	If Not Leveler_MoveAndDialog(-7048, 5817, $DIALOG_EXIT_OVERLOOK, False) Then
		If Map_GetMapID() <> $MAP_SHING_JEA Then Map_Move(-7048, 5817, 10)
	EndIf
	Return Map_WaitMapLoading($MAP_SHING_JEA)
EndFunc

; Forming A Party: Travel Shing Jea → invite henchmen 2/5/1 without loading a character build
; → accept #440 from Ludo → exit Sunqua Vale → complete #440.
; Mesmer skills are not available until this quest is done, so the player bar is left as it is.
; Do not pass TogoModel; the accept NPC is Ludo.
; Accept and complete Forming A Party (#440).
Func Leveler_Step_FormingAParty()
	$g_s_CurrentHeader = "Quest: Forming A Party"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Leveler_SkipIfQuestDone($QUEST_FORMING_A_PARTY, "Forming A Party") Then Return True
	If Leveler_ShouldResumeExplorable($QUEST_FORMING_A_PARTY) Then
		Out("[Step] Forming A Party is in the log and map " & Map_GetMapID() & " is not an outpost. Resuming from here.")
		If Map_GetMapID() = $MAP_SUNQUA_VALE Then
			; Henchmen can only be invited in outposts. If the party is already full, hand in;
			; otherwise return to Shing Jea, form the party, and re-enter Sunqua.
			If Leveler_HasFormingPartyHenchmen() Then
				Out("[Step] In Sunqua Vale at " & Round(Agent_GetAgentInfo(-2, "X")) & ", " & Round(Agent_GetAgentInfo(-2, "Y")) & ". Handing Forming A Party in to Ludo.")
				If Not Leveler_WaitForQuestInLog($QUEST_FORMING_A_PARTY, 5000) And Not Leveler_FormingPartyAlreadyHandedIn() Then
					Out("[Step] Forming A Party is not in the log yet. Staying on this step.")
					Return False
				EndIf
				If Not Leveler_QuestLoop($QUEST_FORMING_A_PARTY, 19673.00, -6982.00, $DIALOG_FORMING_COMPLETE, "complete") Then Return False
				If Leveler_QuestNeedsHandIn($QUEST_FORMING_A_PARTY) Then
					Out("[Step] Forming A Party is still in the log after Ludo. Staying on this step.")
					Return False
				EndIf
				Return True
			EndIf
			Out("[Step] Party is incomplete in Sunqua. Returning to Shing Jea to invite henchmen 2, 5, 1.")
			If Not Leveler_Travel($MAP_SHING_JEA) Then Return False
		Else
			; Wrong explorable with #440 in the log: get back to Shing Jea and run the full path.
			If Not Leveler_Travel($MAP_SHING_JEA) Then Return False
		EndIf
	Else
		If Not Leveler_Travel($MAP_SHING_JEA) Then Return False
	EndIf
	; Party_LeaveGroup + Leveler_AddHenchmanList before accept. Forming A Party requires a full party of 4.
	; Do not apply a character build here. Mesmer skills are not available until Forming A Party is done.
	Out("[Step] Forming A Party leaves the character build alone. Mesmer skills are not available yet.")
	Leveler_PrepareForBattle(False)
	If Not Leveler_EnsureFormingPartyHenchmen() Then Return False
	If Not Leveler_HasQuest($QUEST_FORMING_A_PARTY) Then
		; Town walk. Shing Jea Monastery is an outpost, so this does not call FindPath.
		If Not Leveler_MoveTo(-14063.00, 10044.00, False) Then Return False
		If Leveler_FormingPartyNotOffered() Then
			Leveler_MarkQuestDone($QUEST_FORMING_A_PARTY, True)
			Out("[Step] Ludo is not offering Forming A Party. Moving on.")
			Return True
		EndIf
		If Not Leveler_QuestLoop($QUEST_FORMING_A_PARTY, -14063.00, 10044.00, $DIALOG_FORMING_ACCEPT, "accept") Then Return False
	Else
		Out("[Step] Forming A Party already in the log")
	EndIf
	If Leveler_SkipIfQuestDone($QUEST_FORMING_A_PARTY, "Forming A Party") Then Return True
	If Not Leveler_LeaveShingForSunqua(True) Then Return False
	Out("[Step] In Sunqua Vale at " & Round(Agent_GetAgentInfo(-2, "X")) & ", " & Round(Agent_GetAgentInfo(-2, "Y")) & ". Handing Forming A Party in to Ludo.")
	If Not Leveler_WaitForQuestInLog($QUEST_FORMING_A_PARTY, 5000) And Not Leveler_FormingPartyAlreadyHandedIn() Then
		Out("[Step] Forming A Party is not in the log yet after entering Sunqua Vale. Staying on this step.")
		Return False
	EndIf
	If Not Leveler_QuestLoop($QUEST_FORMING_A_PARTY, 19673.00, -6982.00, $DIALOG_FORMING_COMPLETE, "complete") Then Return False
	If Leveler_QuestNeedsHandIn($QUEST_FORMING_A_PARTY) Then
		Out("[Step] Forming A Party is still in the log after Ludo. Staying on this step.")
		Return False
	EndIf
	Return True
EndFunc

; Choose the secondary at Togo, take the #317 gold, and accept Formal Introduction.
Func Leveler_Step_UnlockSecondary()
	$g_s_CurrentHeader = "Unlock Secondary Profession"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Leveler_SecondaryStepReadyToLeave() Then
		Out("[Step] #317 turned in and Formal Introduction is ready")
		Return True
	EndIf
	Out("[Step] Talking to Togo in Linnok for #317 complete and #318 accept.")
	If Not Leveler_Travel($MAP_SHING_JEA) Then Return False
	Leveler_SetPacifist()
	If Map_GetMapID() <> $MAP_LINNOK Then
		If Not Leveler_MoveAndExit(-3480, 9460, $MAP_LINNOK, False) Then Return False
	EndIf
	Leveler_MoveTo(-159, 9174, False)

	Local $l_i_AcceptDialog = $DIALOG_SECONDARY_OTHER
	If Leveler_IsMesmer() Then $l_i_AcceptDialog = $DIALOG_SECONDARY_MESMER
	Local $l_i_Togo = Leveler_TogoModel()
	If Not Leveler_HasQuest($QUEST_SECONDARY) And Not Leveler_SecondaryRewardTaken() Then
		If Not Leveler_QuestLoop($QUEST_SECONDARY, -92, 9217, $l_i_AcceptDialog, "accept", $l_i_Togo) Then Return False
	EndIf
	If Leveler_QuestInLog($QUEST_SECONDARY) Or Not Leveler_SecondaryRewardTaken() Then
		Out("[Step] Sending Togo complete dialog 0x813D07 for the #317 gold reward.")
		If Not Leveler_QuestLoop($QUEST_SECONDARY, -92, 9217, $DIALOG_SECONDARY_COMPLETE, "complete", $l_i_Togo) Then Return False
	EndIf
	Sleep(1500)
	If Leveler_QuestInLog($QUEST_SECONDARY) Then
		Out("[Step] Quest #317 is still in the log after Togo. Staying on this step.")
		Return False
	EndIf
	If Not Leveler_HasSecondaryProfession() Then
		Out("[Step] Togo dialog sent but secondary is still unset. Retrying.")
		Return False
	EndIf
	If Not Leveler_SecondaryRewardTaken() Then
		Out("[Step] #317 reward not taken yet (gold " & Leveler_CharacterGold() & "). Retrying Togo complete.")
		Return False
	EndIf
	Leveler_MarkQuestDone($QUEST_SECONDARY)
	Sleep(1500)
	If Not Leveler_HasQuest($QUEST_FORMAL_INTRO) And Not Leveler_QuestFinished($QUEST_FORMAL_INTRO) Then
		If Not Leveler_QuestLoop($QUEST_FORMAL_INTRO, -92, 9217, $DIALOG_FORMAL_ACCEPT, "accept", $l_i_Togo) Then Return False
	EndIf
	If Not Leveler_HasFormalOrLater() Then
		Out("[Step] Formal Introduction #318 is not in the log. Staying on this step.")
		Return False
	EndIf
	If Not Leveler_MoveAndExit(-3762, 9471, $MAP_SHING_JEA, False) Then Return False
	Return True
EndFunc

; Open the Xunlai chest so storage is available.
Func Leveler_Step_UnlockXunlai()
	$g_s_CurrentHeader = "Unlock Xunlai Storage"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Leveler_XunlaiUnlocked() Then
		Out("[Step] Xunlai storage already unlocked on this character")
		Return True
	EndIf
	; Account storage pointers stay populated from other characters. Log them; do not skip.
	If Leveler_HasStorageAccess() Then
		Out("[Step] Account storage bags are present (Storage1Ptr set). Still need this character's 50g unlock.")
	EndIf
	Local $l_i_Gold = Leveler_CharacterGold()
	If Not Leveler_SecondaryStepReadyToLeave() Then
		Out("[Step] Need Togo's #317 reward before Xunlai (gold " & $l_i_Gold & "). Returning to Unlock Secondary.")
		$g_i_Step = $LEVELER_STEP_SECONDARY
		Leveler_RecordCurrentStep($g_i_Step)
		Return False
	EndIf
	If $l_i_Gold < $XUNLAI_GOLD_COST Then
		Out("[Step] Xunlai needs " & $XUNLAI_GOLD_COST & " gold. Not advancing.")
		Return False
	EndIf
	If Map_GetMapID() <> $MAP_SHING_JEA Then
		If Not Leveler_Travel($MAP_SHING_JEA) Then Return False
	EndIf
	Leveler_SetPacifist()
	Out("[Step] Character gold: " & $l_i_Gold)
	If Not Leveler_MoveTo(-4958, 9472, False) Then Return False
	If Not Leveler_MoveTo(-5465, 9727, False) Then Return False
	If Not Leveler_MoveTo(-4791, 10140, False) Then Return False
	If Not Leveler_MoveTo(-3945, 10328, False) Then Return False
	If Not Leveler_MoveAndDialog($XUNLAI_X, $XUNLAI_Y, $DIALOG_GENERIC_TALK, False, $MODEL_XUNLAI) Then Return False
	Local $l_i_Xunlai = Leveler_GetAgentByModel($MODEL_XUNLAI)
	If $l_i_Xunlai <> 0 Then Agent_GoNPC($l_i_Xunlai)
	Sleep(600)
	Ui_Dialog($DIALOG_XUNLAI_1)
	Sleep(800)
	Ui_Dialog($DIALOG_XUNLAI_2)
	Sleep(800)
	; Proof this character paid: gold must drop by ~50. Do not trust Storage1Ptr.
	Local $l_i_GoldAfter = Item_GetInventoryInfo("GoldCharacter")
	If $l_i_GoldAfter > $l_i_Gold - $XUNLAI_GOLD_COST + 5 Then
		Out("[Step] Xunlai unlock did not take " & $XUNLAI_GOLD_COST & " gold (now " & $l_i_GoldAfter & "). Not advancing.")
		Return False
	EndIf
	Leveler_MarkXunlaiUnlocked()
	Out("[Step] Xunlai storage unlocked (gold " & $l_i_Gold & " -> " & $l_i_GoldAfter & ")")
	Return True
EndFunc

; Buy mats and craft the Clairvoyant Staff.
Func Leveler_Step_CraftWeapon()
	$g_s_CurrentHeader = "Craft Weapon"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Leveler_HasCraftedWeapon() Then
		Out("[Step] Staff already crafted. Equipping it.")
		Return Leveler_EquipModel($MODEL_CLAIRVOYANT_STAFF)
	EndIf
	If Not Leveler_Travel($MAP_SHING_JEA) Then Return False
	Leveler_SetPacifist()
	If Not Leveler_PrepareCraftWeaponFunds() Then Return False
	If Not Leveler_MoveTo(-10896.94, 10807.54, False) Then Return False
	If Not Leveler_MoveTo(-10942.73, 10783.19, False) Then Return False
	If Not Leveler_InteractNpcAt(-10614.00, 10996.00, False) Then Return False
	If Not Leveler_BuyWeaponMaterials() Then Return False
	If Not Leveler_BuyEarlyArmorMaterials() Then Return False
	If Not Leveler_MoveTo(-10896.94, 10807.54, False) Then Return False
	If Not Leveler_InteractNpcAt(-6519.00, 12335.00, False) Then Return False
	Sleep(1000)
	If Not Leveler_CraftWeapon() Then Return False
	Return True
EndFunc

; Buy mats and craft the monastery armor set.
Func Leveler_Step_CraftMonasteryArmor()
	$g_s_CurrentHeader = "Craft Monastery Armor"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Leveler_HasMonasteryArmor() Then
		Out("[Step] Monastery armor already crafted. Equipping it.")
		Return Leveler_EquipArmorPieces(Leveler_GetMonasteryPieces())
	EndIf
	If Not Leveler_Travel($MAP_SHING_JEA) Then Return False
	Leveler_SetPacifist()
	If Not Leveler_InteractNpcAt(-7115.00, 12636.00, False) Then Return False
	If Not Leveler_CraftMonasteryArmor() Then Return False
	Return True
EndFunc

; Destroy leftover starter armor.
Func Leveler_Step_DestroyStarter()
	$g_s_CurrentHeader = "Destroy Starter Armor"
	Out("=== " & $g_s_CurrentHeader & " ===")
	Return Leveler_DestroyStarterArmorAndJunk()
EndFunc

; Buy a bag, belt pouch, and Small Equipment Pack.
Func Leveler_Step_ExtendInventory()
	$g_s_CurrentHeader = "Extend Inventory"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Leveler_HasExtendedBags() Then
		Out("[Step] Belt Pouch and equipment pack are equipped; inventory already extended")
		Return True
	EndIf
	If Not Leveler_Travel($MAP_SHING_JEA) Then Return False
	Leveler_SetPacifist()
	Return Leveler_ExtendInventory()
EndFunc

; Buy Zhao Di skills in Shing Jea and put them on the bar.
Func Leveler_Step_UnlockSkills()
	$g_s_CurrentHeader = "Unlock Skills Trainer"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Leveler_ZhaoDiSkillsUnlocked() Then
		Out("[Step] Signet of Disruption and Leech Signet already acquired; skipping trainer")
		Leveler_EquipTrainerSkills()
		Return True
	EndIf
	; Rezone so we do not path from the bag merchant around courtyard objects.
	If Not Leveler_Travel($MAP_SHING_JEA, True) Then Return False
	Leveler_SetPacifist()
	If Agent_GetDistanceToXY(-11866, 11444) < 1200 Then
		Out("[Step] Still near the bag merchant; taking the courtyard around the obstacle")
		If Not Leveler_MoveTo(-10896.94, 10807.54, False) Then Return False
	EndIf
	If Not Leveler_MoveAndDialog(-8790.00, 10366.00, $DIALOG_GENERIC_TALK, False) Then Return False
	Sleep(3000)
	Leveler_BuySkillIfNeeded($SKILL_SIGNET_OF_DISRUPTION)
	Sleep(400)
	Leveler_BuySkillIfNeeded($SKILL_LEECH_SIGNET)
	Sleep(400)
	Leveler_BuySkillIfNeeded($SKILL_ENERGY_BURN)
	Sleep(400)
	Leveler_CloseTrainerWindow()
	Out("[Step] Zhao Di buy done. Learnt 860=" & World_IsSkillLearnt($SKILL_SIGNET_OF_DISRUPTION) & " 61=" & World_IsSkillLearnt($SKILL_LEECH_SIGNET) & " 42=" & World_IsSkillLearnt($SKILL_ENERGY_BURN))
	If Not World_IsSkillLearnt($SKILL_SIGNET_OF_DISRUPTION) Then
		Out("[Step] Signet of Disruption was not learnt. Staying on the trainer.")
		Return False
	EndIf
	If Not World_IsSkillLearnt($SKILL_LEECH_SIGNET) Then
		Out("[Step] Leech Signet was not learnt. Staying on the trainer.")
		Return False
	EndIf
	If Not Leveler_EquipTrainerSkills() Then Return False
	Return True
EndFunc

; Michiko's agent id, matched by model then by name.
Func Leveler_GetMichiko()
	Local $l_i_Npc = Leveler_GetAgentByModel($MODEL_MICHIKO)
	If $l_i_Npc = 0 Then $l_i_Npc = Leveler_GetAgentByName("Michiko")
	Return $l_i_Npc
EndFunc

; Walk Kaineng Center to Michiko via the open streets.
Func Leveler_PathToMichiko()
	Local $l_i_Npc = Leveler_GetMichiko()
	If $l_i_Npc <> 0 And Agent_GetDistance($l_i_Npc) < 600 Then
		Out("[Step] Already near Michiko")
		Return True
	EndIf

	Out("[Step] Pathing to Michiko (model " & $MODEL_MICHIKO & ")")
	Local $l_af_Path[7][2] = [ _
			[2492.00, -3991.00], _
			[2941.00, -2362.00], _
			[2959.00, -734.00], _
			[2375.00, 597.00], _
			[1169.00, 611.00], _
			[374.00, 926.00], _
			[$MICHIKO_KAINENG_X, $MICHIKO_KAINENG_Y] _
			]
	If Not Leveler_FollowCoords($l_af_Path, False) Then Return False
	Return True
EndFunc

; Michiko in Kaineng sells Cry of Frustration and Power Drain.
Func Leveler_BuyKainengInterrupts()
	If Leveler_Skills2Unlocked() Then
		Return Leveler_EquipTrainerSkills()
	EndIf
	If Map_GetMapID() <> $MAP_KAINENG Then Return False
	If Not Leveler_PathToMichiko() Then Return False

	Local $l_i_Npc = Leveler_GetMichiko()
	If $l_i_Npc = 0 Then
		Out("[Step] Michiko (model " & $MODEL_MICHIKO & ") not found in Kaineng")
		Return False
	EndIf
	Local $l_f_X = Agent_GetAgentInfo($l_i_Npc, "X")
	Local $l_f_Y = Agent_GetAgentInfo($l_i_Npc, "Y")
	Out("[Step] Talking to Michiko at " & Round($l_f_X) & ", " & Round($l_f_Y))
	If Not Leveler_MoveAndDialog($l_f_X, $l_f_Y, $DIALOG_GENERIC_TALK, False, $MODEL_MICHIKO) Then Return False
	Sleep(3000)
	If Not Leveler_BuySkillIfNeeded($SKILL_CRY_OF_FRUSTRATION) Then Return False
	Sleep(400)
	If Not Leveler_BuySkillIfNeeded($SKILL_POWER_DRAIN) Then Return False
	Sleep(400)
	Leveler_CloseTrainerWindow()
	Out("[Step] Bought Cry of Frustration and Power Drain from Michiko")
	Return Leveler_EquipTrainerSkills()
EndFunc

; Speak to Master Togo and wait until he starts the escort.
Func Leveler_SpeakToMasterTogo()
	If Leveler_FormalEscortStarted() Then
		$g_b_FormalTogoSpoken = True
		$g_b_FormalTogoRetry = False
		Return True
	EndIf

	Local $l_i_Togo = Leveler_FindMasterTogo()
	If $l_i_Togo = 0 Then
		Out("[Step] Walking to Master Togo at " & Round($TOGO_SUNQUA_X) & ", " & Round($TOGO_SUNQUA_Y))
		If Not Leveler_MoveTo($TOGO_SUNQUA_X, $TOGO_SUNQUA_Y, False) Then Return False
		$l_i_Togo = Leveler_FindMasterTogo($TOGO_SUNQUA_X, $TOGO_SUNQUA_Y)
	EndIf
	If $l_i_Togo = 0 Then
		Sleep(500)
		$l_i_Togo = Leveler_FindMasterTogo()
	EndIf
	If $l_i_Togo = 0 Then
		Out("[Step] Master Togo not found in Sunqua Vale")
		Leveler_LogAgentsNear($TOGO_SUNQUA_X, $TOGO_SUNQUA_Y, 2500)
		Return False
	EndIf

	Local $l_f_TogoX = Agent_GetAgentInfo($l_i_Togo, "X")
	Local $l_f_TogoY = Agent_GetAgentInfo($l_i_Togo, "Y")
	Out("[Step] Master Togo is " & Agent_GetAgentInfo($l_i_Togo, "Name") & " model " & Agent_GetAgentInfo($l_i_Togo, "PlayerNumber") & " at " & Round($l_f_TogoX) & ", " & Round($l_f_TogoY))
	If Agent_GetDistance($l_i_Togo) > 250 Then
		If Not Leveler_MoveTo($l_f_TogoX, $l_f_TogoY, False) Then Return False
	EndIf

	$l_i_Togo = Leveler_FindMasterTogo($l_f_TogoX, $l_f_TogoY)
	If $l_i_Togo = 0 Then
		If Leveler_FormalEscortStarted() Then Return True
		Out("[Step] Master Togo left before the dialog finished")
		Return False
	EndIf
	If Leveler_FormalEscortStarted() Then Return True

	Out("[Step] Talking to Master Togo. Formal Introduction: " & Leveler_FormalObjectiveText())
	If Not Leveler_TalkAndDialog($l_i_Togo, $DIALOG_FORMAL_TOGO_TALK) Then Return False
	If Leveler_WaitFormalTogoDialogDone($l_f_TogoX, $l_f_TogoY, 4000) Then
		$g_b_FormalTogoSpoken = True
		$g_b_FormalTogoRetry = False
		Out("[Step] Master Togo started the escort. Formal Introduction: " & Leveler_FormalObjectiveText())
		Return True
	EndIf

	; 0x15 opens the talk. The escort starts on the quest update.
	Out("[Step] Master Togo is still waiting. Sending the Formal Introduction update.")
	$l_i_Togo = Leveler_FindMasterTogo($l_f_TogoX, $l_f_TogoY)
	If $l_i_Togo = 0 Then Return False
	If Agent_GetDistance($l_i_Togo) >= $LEVELER_ARRIVE_RANGE Then
		If Not Leveler_TalkAndDialog($l_i_Togo, $DIALOG_FORMAL_STEP) Then Return False
	Else
		Game_Dialog($DIALOG_FORMAL_STEP)
		Sleep(600)
	EndIf
	If Not Leveler_WaitFormalTogoDialogDone($l_f_TogoX, $l_f_TogoY, 8000) Then
		Out("[Step] Master Togo did not start the escort. Formal Introduction: " & Leveler_FormalObjectiveText())
		$g_b_FormalTogoSpoken = False
		Return False
	EndIf
	$g_b_FormalTogoSpoken = True
	$g_b_FormalTogoRetry = False
	Out("[Step] Master Togo started the escort. Formal Introduction: " & Leveler_FormalObjectiveText())
	Return True
EndFunc

; Restart the Sunqua Vale escort from Shing Jea Monastery.
Func Leveler_RestartFormalEscort($a_s_Reason)
	Out("[Step] " & $a_s_Reason & " Restarting the Master Togo escort from Shing Jea Monastery.")
	$g_b_FormalTogoSpoken = False
	$g_b_FormalTogoRetry = True
	Leveler_Travel($MAP_SHING_JEA)
	Return False
EndFunc

; True when Master Togo is close enough for Guardsman Zui to let the party in.
Func Leveler_FormalTogoNearZui($a_f_Range = 1800)
	Local $l_i_Togo = Leveler_FindMasterTogo($ZUI_SUNQUA_X, $ZUI_SUNQUA_Y)
	If $l_i_Togo = 0 Then Return False
	Return Agent_GetDistanceToXY($ZUI_SUNQUA_X, $ZUI_SUNQUA_Y, $l_i_Togo) < $a_f_Range
EndFunc

; Talk to Zui in Sunqua Vale for Formal Introduction.
Func Leveler_TalkToGuardsmanZui()
	Local $l_i_Attempt
	For $l_i_Attempt = 1 To 3
		If $g_b_LevelerPaused Then Return False
		If Map_GetMapID() <> $MAP_SUNQUA_VALE Then Return Leveler_HandInFormalAtKayao()

		; Zui will not open the gate until Master Togo is with the party.
		If Not Leveler_FormalTogoNearZui() Then
			Out("[Step] Waiting for Master Togo at Guardsman Zui.")
			Local $l_h_Wait = TimerInit()
			While TimerDiff($l_h_Wait) < 20000 And Not Leveler_FormalTogoNearZui()
				If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
				If Map_GetMapID() <> $MAP_SUNQUA_VALE Then Return Leveler_HandInFormalAtKayao()
				Local $l_i_WaitingTogo = Leveler_FindMasterTogo($ZUI_SUNQUA_X, $ZUI_SUNQUA_Y)
				If $l_i_WaitingTogo <> 0 And Agent_GetDistance($l_i_WaitingTogo) > 250 Then Leveler_StepTowardAgent($l_i_WaitingTogo)
				Sleep(300)
			WEnd
			If Not Leveler_FormalTogoNearZui() And Leveler_FindMasterTogo() <> 0 Then
				Out("[Step] Master Togo is not at Guardsman Zui yet. Following him again.")
				Return False
			EndIf
		EndIf

		Local $l_i_Zui = Leveler_GetZui()
		Local $l_f_X = $ZUI_SUNQUA_X
		Local $l_f_Y = $ZUI_SUNQUA_Y
		If $l_i_Zui <> 0 Then
			$l_f_X = Agent_GetAgentInfo($l_i_Zui, "X")
			$l_f_Y = Agent_GetAgentInfo($l_i_Zui, "Y")
		EndIf
		If Agent_GetDistanceToXY($l_f_X, $l_f_Y) >= $LEVELER_ARRIVE_RANGE Then Leveler_MoveTo($l_f_X, $l_f_Y, False)
		If Map_GetMapID() <> $MAP_SUNQUA_VALE Then Return Leveler_HandInFormalAtKayao()

		$l_i_Zui = Leveler_GetZui()
		If $l_i_Zui = 0 Then
			Out("[Step] Guardsman Zui not found, attempt " & $l_i_Attempt)
			Leveler_LogAgentsNear($ZUI_SUNQUA_X, $ZUI_SUNQUA_Y, 1500)
			Sleep(1000)
			ContinueLoop
		EndIf
		If Agent_GetDistance($l_i_Zui) >= 150 Then Leveler_MeshStepTowardAgent($l_i_Zui, 5000)
		Agent_CancelAction()
		Sleep(300)

		Out("[Step] Guardsman Zui is " & Agent_GetAgentInfo($l_i_Zui, "Name") & " model " & Agent_GetAgentInfo($l_i_Zui, "PlayerNumber") & ", attempt " & $l_i_Attempt)
		If Leveler_SendZuiDialogs($l_i_Zui) Then Return True
		If Map_GetMapID() <> $MAP_SUNQUA_VALE Then Return False
		Sleep(2000)
	Next
	If $g_b_LevelerPaused Then Return False
	If Not Leveler_FormalTogoNearZui(1800) And Leveler_FindMasterTogo() <> 0 Then
		Out("[Step] Guardsman Zui is waiting for Master Togo. Following him again.")
		Return False
	EndIf
	Return Leveler_RestartFormalEscort("Guardsman Zui did not let the party in.")
EndFunc

; Open Guardsman Zui's dialog and send the Formal Introduction entrance dialogs.
Func Leveler_SendZuiDialogs($a_i_Zui)
	Out("[Step] Guardsman Zui: 0x15+0x813E04, 0x18+0x800008, 0x800009+0x19, 0x80000B+0x19")
	If Not Leveler_TalkAndDialog($a_i_Zui, $DIALOG_FORMAL_TOGO_TALK) Then Return False
	If Map_GetMapID() <> $MAP_SUNQUA_VALE Then Return Leveler_HandInFormalAtKayao()
	Sleep(500)
	Game_Dialog($DIALOG_FORMAL_STEP)
	Sleep(800)
	If Map_GetMapID() <> $MAP_SUNQUA_VALE Then Return Leveler_HandInFormalAtKayao()
	Game_Dialog($DIALOG_FORMAL_TOGO_DONE)
	Sleep(500)
	Game_Dialog($DIALOG_FORMAL_ZUI)
	Sleep(800)
	If Map_GetMapID() <> $MAP_SUNQUA_VALE Then Return Leveler_HandInFormalAtKayao()
	Game_Dialog($DIALOG_FORMAL_ZUI_2)
	Sleep(500)
	Game_Dialog($DIALOG_FORMAL_ZUI_2_TALK)
	Sleep(800)
	If Map_GetMapID() <> $MAP_SUNQUA_VALE Then Return Leveler_HandInFormalAtKayao()
	Game_Dialog($DIALOG_FORMAL_SKIP)
	Sleep(500)
	Game_Dialog($DIALOG_FORMAL_ZUI_2_TALK)
	Sleep(1500)
	If Map_GetMapID() <> $MAP_CHO_OUTPOST Then
		If Not Map_WaitMapLoading($MAP_CHO_OUTPOST, -1, 20000) Then
			If Map_GetInstanceInfo("IsLoading") Or Leveler_PlayingCinematic() Then
				If Not Map_WaitMapLoading($MAP_CHO_OUTPOST) Then Return False
			Else
				Return False
			EndIf
		EndIf
	EndIf
	Return Leveler_HandInFormalAtKayao()
EndFunc

; Speak to Master Togo in Sunqua Vale, then follow him to Guardsman Zui.
Func Leveler_TalkToSunquaTogo()
	; The quest log can be blank for a moment after zoning in. That is not a finished meeting.
	Leveler_WaitForQuestInLog($QUEST_FORMAL_INTRO, 6000)
	If Leveler_FindMasterTogo() = 0 And Not Leveler_FormalEscortStarted() Then
		Local $l_h_Togo = TimerInit()
		While TimerDiff($l_h_Togo) < 5000 And Leveler_FindMasterTogo() = 0
			If $g_b_LevelerPaused Then Return False
			Sleep(250)
		WEnd
	EndIf
	If Leveler_FormalNeedsTogoTalk() Then
		Out("[Step] Formal Introduction still needs Master Togo. Speaking to him before following.")
		If Not Leveler_SpeakToMasterTogo() Then Return False
	Else
		$g_b_FormalTogoSpoken = True
	EndIf
	If Leveler_FormalNeedsTogoTalk() Then
		Out("[Step] Master Togo has not started the escort. Not pathing on.")
		$g_b_FormalTogoSpoken = False
		Return False
	EndIf

	If Map_GetMapID() = $MAP_SUNQUA_VALE Then
		If Leveler_FindMasterTogo() <> 0 Then
			Out("[Step] Following Master Togo to Guardsman Zui.")
			If Not Leveler_FollowTogo() Then
				If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
				If Leveler_FormalNeedsTogoTalk() Then
					Out("[Step] Master Togo is still at the monastery gate. Talking to him again.")
					$g_b_FormalTogoSpoken = False
					Return False
				EndIf
				Return Leveler_RestartFormalEscort("Master Togo did not reach Guardsman Zui.")
			EndIf
		ElseIf Leveler_FormalEscortStarted() Then
			; Togo is gone after the escort started. Walk the Sunqua points, then talk to Guardsman Zui.
			If Not Leveler_WalkRouteTo($g_af_SunquaZuiRoute, 16182.62, -7841.86, False, "Sunqua escort road") Then Return False
			If Not Leveler_WalkRouteTo($g_af_SunquaZuiRoute, 6611.58, 15847.51, False, "Guardsman Zui") Then Return False
		Else
			Out("[Step] Master Togo is not at the Sunqua Vale gate yet.")
			Return False
		EndIf
	EndIf
	If Map_GetMapID() = $MAP_SUNQUA_VALE Then
		If Not Leveler_TalkToGuardsmanZui() Then Return False
	EndIf
	If Map_GetMapID() <> $MAP_CHO_OUTPOST Then
		If Not Map_WaitMapLoading($MAP_CHO_OUTPOST) Then Return False
	EndIf
	Return Leveler_HandInFormalAtKayao()
EndFunc

; Final Formal Introduction hand-in. Kayao Accept is 0x17, not the 0x813E07 reward packet.
Func Leveler_HandInFormalAtKayao($a_b_LoadSkills = True)
	If Not Leveler_WaitUntilMapReady() Then Return False
	If Leveler_FormalIntroductionTurnedIn() Then
		Out("[Step] Formal Introduction already turned in at Guardsman Kayao")
		Leveler_MarkQuestDone($QUEST_FORMAL_INTRO)
		If $a_b_LoadSkills Then Return Leveler_ReapplyZhaoDiSkillBar()
		Return True
	EndIf
	If Map_GetMapID() <> $MAP_CHO_OUTPOST Or Not Leveler_IsOutpost() Then
		If Not Leveler_Travel($MAP_CHO_OUTPOST) Then Return False
	EndIf
	If Not Leveler_WaitUntilMapReady() Then Return False
	Leveler_SetPacifist()
	Out("[Step] Guardsman Kayao at " & Round($KAYAO_CHO_X) & ", " & Round($KAYAO_CHO_Y) & ": send 0x17 to Accept")
	If Not Leveler_MoveTo($KAYAO_CHO_X, $KAYAO_CHO_Y, False) Then Return False
	Local $l_i_Kayao = Leveler_GetAgentByName("Kayao")
	If $l_i_Kayao = 0 Then $l_i_Kayao = Leveler_GetNearestNPCAt($KAYAO_CHO_X, $KAYAO_CHO_Y, 400)
	If $l_i_Kayao = 0 Then
		Out("[Step] Guardsman Kayao not found")
		Return False
	EndIf
	If Not Leveler_TalkAndDialog($l_i_Kayao, $DIALOG_FORMAL_KAYAO_ACCEPT) Then Return False
	Sleep(600)
	If Leveler_QuestInLog($QUEST_FORMAL_INTRO) Then
		Ui_Dialog($DIALOG_FORMAL_COMPLETE)
		Sleep(500)
		Ui_Dialog($DIALOG_FORMAL_KAYAO_ACCEPT)
		Sleep(800)
	EndIf
	If Leveler_QuestInLog($QUEST_FORMAL_INTRO) Then
		Out("[Step] Formal Introduction is still in the log after Kayao Accept. Retrying step.")
		Return False
	EndIf
	Leveler_MarkQuestDone($QUEST_FORMAL_INTRO)
	Out("[Step] Formal Introduction handed in at Guardsman Kayao")
	; Skills are bought after this hand-in on the Py4GW route.
	If $a_b_LoadSkills And Leveler_ZhaoDiSkillsUnlocked() Then Return Leveler_ReapplyZhaoDiSkillBar()
	; No Agent_CancelAction here. ACTION_CANCEL just before Enter Challenge disconnects.
	Sleep(800)
	Return True
EndFunc

; Put Zhao Di skills back on the bar after a trainer or map load.
Func Leveler_ReapplyZhaoDiSkillBar()
	Out("[Step] Loading the monastery trainer skill bar")
	If Not Leveler_EquipTrainerSkills(False) Then
		Out("[Step] Monastery skill bar was not applied")
		Return False
	EndIf
	Return True
EndFunc

#EndRegion Shing Jea Monastery

#Region Shing Jea Island
; Formal Introduction through Zen Daijun.

; Finish Formal Introduction and travel to Minister Cho's Estate.
Func Leveler_Step_ToChosEstate()
	$g_s_CurrentHeader = "To Minister Cho's Estate"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Not Leveler_WaitUntilMapReady() Then Return False
	; Map travel is only safe after the Sunqua escort. An unlocked Cho map must not skip Master Togo.
	If Leveler_QuestReadyForReward($QUEST_FORMAL_INTRO) Or Leveler_FormalIntroductionTurnedIn() Then
		If Map_IsMapUnlocked($MAP_CHO_OUTPOST) Then
			If Map_GetMapID() <> $MAP_CHO_OUTPOST Or Not Map_GetInstanceInfo("IsOutpost") Then
				Out("[Step] Formal Introduction is ready for Kayao. Map-traveling to Minister Cho's Estate.")
				If Not Leveler_Travel($MAP_CHO_OUTPOST) Then Return False
			EndIf
			Return Leveler_HandInFormalAtKayao(False)
		EndIf
	EndIf
	If Map_GetMapID() = $MAP_CHO_OUTPOST And Map_GetInstanceInfo("IsOutpost") Then
		If Leveler_FormalMeetTogoPending() Then
			Out("[Step] Formal Introduction still needs Master Togo. Returning to Shing Jea Monastery.")
			If Not Leveler_Travel($MAP_SHING_JEA) Then Return False
		Else
			Return Leveler_HandInFormalAtKayao(False)
		EndIf
	EndIf
	If Map_GetMapID() = $MAP_SUNQUA_VALE Then
		Leveler_SetPacifist()
		Return Leveler_TalkToSunquaTogo()
	EndIf

	If Map_GetMapID() <> $MAP_SHING_JEA Then
		If Not Leveler_Travel($MAP_SHING_JEA) Then Return False
	EndIf
	Leveler_SetPacifist()
	If Not Leveler_EnsureFormingPartyHenchmen() Then Return False
	If Not Leveler_LeaveShingForSunqua(False) Then Return False
	Leveler_SetPacifist()
	Return Leveler_TalkToSunquaTogo()
EndFunc

; Mark the Cho mission step done after the instance.
Func Leveler_MarkChoMissionComplete()
	$g_ab_StepDone[$LEVELER_STEP_CHO_MISSION] = True
	$g_i_ChoLeg = 0
	Out("[Step] Minister Cho's Estate complete. Arrived in Ran Musu Gardens.")
	Return True
EndFunc

; Enter and complete Minister Cho's Estate, then exit to Ran Musu.
Func Leveler_Step_ChosMission()
	$g_s_CurrentHeader = "Minister Cho's Estate Mission"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Not Leveler_WaitUntilMapReady() Then Return False
	If Map_GetMapID() = $MAP_RAN_MUSU Then Return Leveler_MarkChoMissionComplete()
	; The mission area can report 214 or 257. Missing 257 sent a retry out to travel or /resign.
	If Leveler_InMissionInstance($MAP_CHO_OUTPOST) Then
		Out("[Step] Already inside Minister Cho's Estate")
	Else
		$g_i_ChoLeg = 0
		If Map_GetMapID() <> $MAP_CHO_OUTPOST Or Not Leveler_IsOutpost() Then
			If Leveler_MissionPortalMap($MAP_CHO_OUTPOST, Map_GetMapID()) Then
				If Not Leveler_ReturnToMissionOutpost($MAP_CHO_OUTPOST) Then Return False
			Else
				If Not Leveler_Travel($MAP_CHO_OUTPOST) Then Return False
			EndIf
		EndIf
		If Not Leveler_WaitUntilMapReady() Then Return False
		If Not Leveler_FormalIntroductionTurnedIn() Then
			Out("[Step] Formal Introduction must be handed in at Kayao before the mission")
			If Not Leveler_HandInFormalAtKayao(False) Then Return False
			Sleep(1200)
		EndIf
		; Stage 1: spend points and put the trainer bar on before the portal trip.
		; Do not reload the bar immediately before Enter Challenge.
		Leveler_SpendAttributePoints()
		If Leveler_ZhaoDiSkillsUnlocked() And Not Leveler_EquipTrainerSkills(False) Then Return False
		Out("[Step] Add henchmen, then zone out and back before the mission")
		If Not Leveler_EnsureFormingPartyHenchmen(False) Then Return False
		; Stage 2: portal round-trip. Party packets plus Enter Challenge in this instance 007.
		If Not Leveler_SettlePartyForMission($MAP_CHO_OUTPOST) Then Return False
		; Stage 3: native Ui_EnterChallenge. Do not add or remove henchmen after the portal.
		If Not Leveler_EnterMission("Minister Cho's Estate", $MAP_CHO_OUTPOST) Then Return False
	EndIf
	If Not Leveler_WaitUntilMapReady() Then Return False
	Leveler_EnsurePathfinder()
	; Cho keeps the outpost map id. Cache the live bar after the mission instance loads.
	If Not Leveler_CacheUtilityAIForMap(Map_GetMapID()) Then Return False
	If Leveler_IsWiped() Then Return False

	; A failed waypoint is retried from that waypoint, not from the mission start.
	; After a script restart inside the mission, join the route at the nearest point.
	Local $l_i_Points = UBound($g_af_ChoRoute)
	If $g_i_ChoLeg < 0 Or $g_i_ChoLeg >= $l_i_Points Then $g_i_ChoLeg = 0
	If Not Leveler_WaitForLivePosition() Then Return False
	If $g_i_ChoLeg = 0 Then $g_i_ChoLeg = Leveler_NearestRoutePoint($g_af_ChoRoute)
	If $g_i_ChoLeg > 0 Then Out("[Step] Continuing Minister Cho's Estate from waypoint " & ($g_i_ChoLeg + 1) & " of " & $l_i_Points)
	Local $l_i_Map = Map_GetMapID()
	Local $l_i_Missed = 0
	While $g_i_ChoLeg < $l_i_Points
		If Leveler_IsWiped() Then Return False
		If Map_GetMapID() <> $l_i_Map Then ExitLoop
		If Leveler_ChoEscortDead() Then Return False
		If Not Leveler_PrepareCombatAI() Then Return False
		Local $l_f_X = $g_af_ChoRoute[$g_i_ChoLeg][0]
		Local $l_f_Y = $g_af_ChoRoute[$g_i_ChoLeg][1]
		If $g_af_ChoRoute[$g_i_ChoLeg][2] > 0 Then
			If Not Leveler_ChoDoor($l_f_X, $l_f_Y, $g_af_ChoRoute[$g_i_ChoLeg][2]) Then Return False
		EndIf
		If Not Leveler_MoveTo($l_f_X, $l_f_Y, True) Then
			If Leveler_IsWiped() Or $g_b_LevelerPaused Then Return False
			$l_i_Missed += 1
			If $l_i_Missed >= 3 Then Return False
			Out("[Step] Could not reach Cho waypoint " & ($g_i_ChoLeg + 1) & "; on to the next one")
		Else
			$l_i_Missed = 0
		EndIf
		If Not Leveler_ChoCoverTogo() Then Return False
		$g_i_ChoLeg += 1
	WEnd
	If Map_GetMapID() <> $MAP_RAN_MUSU And Leveler_ChoEscortDead() Then Return False
	If Map_GetMapID() <> $MAP_RAN_MUSU And Not Leveler_ChoKillMinister() Then Return False
	If Map_GetMapID() <> $MAP_RAN_MUSU Then
		If Not Leveler_WaitMissionOutpost(120000) Then Return False
	EndIf
	If Map_GetMapID() <> $MAP_RAN_MUSU Then Return False
	Return Leveler_MarkChoMissionComplete()
EndFunc

; Index of the route point nearest the player.
Func Leveler_NearestRoutePoint(Const ByRef $a_af_Route)
	; The nearest point is chosen from XY. After a portal that XY can still be the previous map.
	Leveler_WaitForLivePosition()
	Local $l_i_Best = 0
	Local $l_f_Best = 999999
	For $i = 0 To UBound($a_af_Route) - 1
		Local $l_f_Dist = Agent_GetDistanceToXY($a_af_Route[$i][0], $a_af_Route[$i][1])
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $i
		EndIf
	Next
	Return $l_i_Best
EndFunc

; Living enemies within range of a point.
Func Leveler_FoesNearXY($a_f_X, $a_f_Y, $a_f_Range)
	Local $l_i_Count = 0
	Local $l_i_Max = Agent_GetMaxAgents()
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		If Agent_GetAgentInfo($i, "IsDead") Then ContinueLoop
		If Agent_GetAgentInfo($i, "Allegiance") <> $GC_I_ALLEGIANCE_ENEMY Then ContinueLoop
		If Leveler_IsDestroyer($i) Then ContinueLoop
		If Agent_GetDistanceToXY($a_f_X, $a_f_Y, $i) < $a_f_Range Then $l_i_Count += 1
	Next
	Return $l_i_Count
EndFunc

; Fight in place until no enemy is in aggro range, or the timeout. False if wiped or paused.
Func Leveler_FightWhileInDanger($a_i_Timeout = 60000)
	Local $l_h_Timer = TimerInit()
	While Leveler_InDanger($LEVELER_AGGRO) And TimerDiff($l_h_Timer) < $a_i_Timeout
		If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
		Leveler_CombatTick()
		Sleep(50)
	WEnd
	Return Not ($g_b_LevelerPaused Or Leveler_IsWiped())
EndFunc

; Foes on Togo while we are away: back to him. Well ahead of him: wait (fighting) up to a minute.
Func Leveler_ChoCoverTogo()
	Local $l_i_Togo = Leveler_GetTogo()
	If $l_i_Togo = 0 Then Return True
	Local $l_f_TX = Agent_GetAgentInfo($l_i_Togo, "X")
	Local $l_f_TY = Agent_GetAgentInfo($l_i_Togo, "Y")
	If Leveler_FoesNearXY($l_f_TX, $l_f_TY, $CHO_TOGO_FOES) > 0 And Agent_GetDistanceToXY($l_f_TX, $l_f_TY) > $CHO_TOGO_FOES Then
		Out("[Step] Foes on Master Togo; going back to him")
		If Not Leveler_MoveTo($l_f_TX, $l_f_TY, True) And Leveler_IsWiped() Then Return False
		If Not Leveler_FightWhileInDanger() Then Return False
	EndIf
	If Agent_GetDistance($l_i_Togo) <= $CHO_AHEAD Then Return True
	Out("[Step] Well ahead of Master Togo; waiting for him")
	Local $l_h_Wait = TimerInit()
	While TimerDiff($l_h_Wait) < 60000
		If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
		$l_i_Togo = Leveler_GetTogo()
		If $l_i_Togo = 0 Or Agent_GetDistance($l_i_Togo) <= $CHO_CAUGHT_UP Then Return True
		Leveler_CombatTick()
		Sleep(250)
	WEnd
	Return True
EndFunc

; A locked door before this point. Try to walk on; blocked, wait (fighting) for Togo to arrive
; and open it, then try again. Gives up after $CHO_DOOR_MS and carries on along the route.
Func Leveler_ChoDoor($a_f_X, $a_f_Y, $a_i_Door)
	Local $l_i_Map = Map_GetMapID()
	Local $l_h_Door = TimerInit()
	Local $l_b_Said = False
	While TimerDiff($l_h_Door) < $CHO_DOOR_MS
		If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
		If Map_GetMapID() <> $l_i_Map Then Return True
		If Leveler_InDanger($LEVELER_AGGRO) Then
			If Not Leveler_FightWhileInDanger() Then Return False
			ContinueLoop
		EndIf
		Local $l_f_Before = Agent_GetDistanceToXY($a_f_X, $a_f_Y)
		If $l_f_Before <= $LEVELER_ARRIVE_RANGE Then Return True
		Local $l_h_Try = TimerInit()
		While TimerDiff($l_h_Try) < 4000 And Agent_GetDistanceToXY($a_f_X, $a_f_Y) > $LEVELER_ARRIVE_RANGE
			Map_Move($a_f_X, $a_f_Y, 0)
			Sleep(250)
		WEnd
		Local $l_f_After = Agent_GetDistanceToXY($a_f_X, $a_f_Y)
		If $l_f_Before - $l_f_After >= $CHO_DOOR_GAIN Or $l_f_After <= $LEVELER_ARRIVE_RANGE Then
			If $l_b_Said Then Out("[Step] Door " & $a_i_Door & " is open (" & Round(TimerDiff($l_h_Door) / 1000) & " s)")
			Return True
		EndIf
		If Not $l_b_Said Then Out("[Step] Door " & $a_i_Door & " is shut; waiting for Master Togo to open it")
		$l_b_Said = True
		Local $l_h_Togo = TimerInit()
		While TimerDiff($l_h_Togo) < 20000
			If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
			Local $l_i_Togo = Leveler_GetTogo()
			If $l_i_Togo = 0 Or Agent_GetDistance($l_i_Togo) <= $CHO_CAUGHT_UP Then ExitLoop
			Leveler_CombatTick()
			Sleep(500)
		WEnd
		Sleep(3000)
	WEnd
	Out("[Step] Door " & $a_i_Door & " still shut after " & Round($CHO_DOOR_MS / 60000) & " min; carrying on")
	Return True
EndFunc

; Dead living agent of this model within range of the player.
Func Leveler_DeadModelNear($a_i_Model, $a_f_Range = 20000)
	Local $l_f_X = Agent_GetAgentInfo(-2, "X")
	Local $l_f_Y = Agent_GetAgentInfo(-2, "Y")
	Local $l_i_Max = Agent_GetMaxAgents()
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		If Agent_GetAgentInfo($i, "PlayerNumber") <> $a_i_Model Then ContinueLoop
		If Not Agent_GetAgentInfo($i, "IsDead") Then ContinueLoop
		If Agent_GetDistanceToXY($l_f_X, $l_f_Y, $i) <= $a_f_Range Then Return True
	Next
	Return False
EndFunc

; ZaishenRunner fails Minister Cho's Estate when Master Togo or Yijo Tahn is dead.
; Leave the mission so the step can enter again.
Func Leveler_ChoEscortDead()
	If Not Leveler_DeadModelNear($MODEL_TOGO_CHO) And Not Leveler_DeadModelNear($MODEL_CHO_YIJO) Then Return False
	Out("[Step] Master Togo or Yijo Tahn died; Minister Cho's Estate failed")
	If Leveler_InFightInstance() Then Leveler_RecoverWipe(True)
	Return True
EndFunc

; True once mission objective 408 is on the mission log. ZaishenRunner treats that
; as the talk with Minister Cho having started the Diseased Minister fight.
Func Leveler_ChoMinisterObjUp()
	Return Leveler_ChoMinisterObjState() >= 0
EndFunc

; True once objective 408 has ZaishenRunner's completed bit.
Func Leveler_ChoMinisterObjDone()
	Local $l_i_State = Leveler_ChoMinisterObjState()
	If $l_i_State < 0 Then Return False
	Return BitAND($l_i_State, $CHO_OBJ_DONE) <> 0
EndFunc

; State of objective 408, or -1 when that objective is not up.
Func Leveler_ChoMinisterObjState()
	Local $l_i_Count = Mission_GetObjectiveCount()
	For $i = 0 To $l_i_Count - 1
		If Mission_GetObjectiveInfo($i, "ObjectiveID") = $CHO_OBJ_MINISTER Then Return Mission_GetObjectiveInfo($i, "State")
	Next
	Return -1
EndFunc

; Talk to Minister Cho (up to 4 tries), skip the cinematic, then kill the Diseased Minister.
; The talk has started once the cinematic plays, the Diseased Minister is alive, or objective 408 is up.
; His death ends the mission. True once he has died or the mission instance is left.
Func Leveler_ChoKillMinister()
	Local $l_i_Map = Map_GetMapID()
	For $l_i_Try = 1 To 4
		If Map_GetMapID() <> $l_i_Map Then Return True
		If Leveler_ChoMinisterObjUp() Or Leveler_GetAgentByModel($MODEL_DISEASED_MINISTER) <> 0 Or Leveler_InCinematic() Then ExitLoop
		If Not Leveler_FightWhileInDanger() Then Return False
		Out("[Step] Talking to Minister Cho" & ($l_i_Try > 1 ? " (try " & $l_i_Try & " of 4)" : ""))
		Local $l_i_Npc = Leveler_ResolveTalkNpc($CHO_MINISTER_X, $CHO_MINISTER_Y, $MODEL_MINISTER_CHO)
		If $l_i_Npc = 0 Then
			Leveler_MoveTo($CHO_MINISTER_X, $CHO_MINISTER_Y, True)
			$l_i_Npc = Leveler_ResolveTalkNpc($CHO_MINISTER_X, $CHO_MINISTER_Y, $MODEL_MINISTER_CHO)
		EndIf
		If $l_i_Npc <> 0 Then
			Agent_ChangeTarget($l_i_Npc)
			Sleep(150)
			Agent_GoNPC($l_i_Npc)
		EndIf
		Local $l_h_Talk = TimerInit()
		While TimerDiff($l_h_Talk) < 10000
			If Map_GetMapID() <> $l_i_Map Or Leveler_InCinematic() Then ExitLoop 2
			If Leveler_ChoMinisterObjUp() Or Leveler_GetAgentByModel($MODEL_DISEASED_MINISTER) <> 0 Then ExitLoop 2
			Sleep(250)
		WEnd
	Next
	If Not Leveler_WaitCinematic() Then Return False

	Out("[Step] Killing the Diseased Minister")
	Local $l_h_Kill = TimerInit()
	Local $l_b_Seen = False
	While TimerDiff($l_h_Kill) < 300000
		If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
		If Map_GetMapID() <> $l_i_Map Or Map_GetInstanceInfo("IsLoading") Then Return True
		If Not Leveler_InFightInstance() Then
			If Leveler_ChoMinisterObjDone() Or $l_b_Seen Then Return Leveler_SkipEndCinematic($l_i_Map)
			Return True
		EndIf
		If Leveler_ChoEscortDead() Then Return False
		If Leveler_ChoMinisterObjDone() Then
			Out("[Step] The Diseased Minister fight is complete")
			Return Leveler_SkipEndCinematic($l_i_Map)
		EndIf
		If Leveler_SkipCinematic() Then
			Sleep(250)
			ContinueLoop
		EndIf
		If Leveler_InDanger($LEVELER_AGGRO) Then
			Leveler_CombatTick()
			Sleep(50)
			ContinueLoop
		EndIf
		Local $l_i_Boss = Leveler_GetAgentByModel($MODEL_DISEASED_MINISTER)
		If $l_i_Boss <> 0 Then
			$l_b_Seen = True
			Map_Move(Agent_GetAgentInfo($l_i_Boss, "X"), Agent_GetAgentInfo($l_i_Boss, "Y"), 0)
		ElseIf $l_b_Seen Then
			Out("[Step] The Diseased Minister is dead")
			Return Leveler_SkipEndCinematic($l_i_Map)
		ElseIf Agent_GetDistanceToXY($CHO_MINISTER_X, $CHO_MINISTER_Y) > 400 Then
			Map_Move($CHO_MINISTER_X, $CHO_MINISTER_Y, 0)
		EndIf
		Sleep(300)
	WEnd
	Out("[Step] The Diseased Minister fight timed out")
	If Leveler_ChoMinisterObjDone() Or $l_b_Seen Then Return Leveler_SkipEndCinematic($l_i_Map)
	Return Map_GetMapID() <> $l_i_Map
EndFunc

; Wait until Raitahn Nem is present for Lost Treasure.
Func Leveler_WaitForRaitahnNem($a_i_Timeout = 20000)
	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < $a_i_Timeout
		If $g_b_LevelerPaused Then Return 0
		Local $l_i_Npc = Leveler_GetAgentByModel($MODEL_RAITAHN_NEM)
		If $l_i_Npc = 0 Then $l_i_Npc = Leveler_GetNearestNPCAt(14363.00, 19499.00, 600)
		If $l_i_Npc <> 0 Then Return $l_i_Npc
		Sleep(250)
	WEnd
	Return 0
EndFunc

; Walk to Raitahn Nem, accept #346 in his dialog, then wait until it is in the log.
; Do not send ActiveQuest / RequestInfos / leave the outpost until that happens.
Func Leveler_PickupLostTreasure()
	If Leveler_HasQuest($QUEST_LOST_TREASURE) Then Return True
	If Leveler_LostTreasureAlreadyDone() Then
		Leveler_MarkQuestDone($QUEST_LOST_TREASURE, True)
		Return True
	EndIf
	If Map_GetMapID() <> $MAP_RAN_MUSU Then
		If Not Leveler_Travel($MAP_RAN_MUSU) Then Return False
	EndIf
	If Not Leveler_WaitUntilMapReady() Then Return False
	If Not Map_GetInstanceInfo("IsOutpost") Then Return False
	Sleep(1500)

	Leveler_SetPacifist()
	Out("[Step] Walk to Raitahn Nem in Ran Musu Gardens")
	Local $l_i_Npc = Leveler_WaitForRaitahnNem()
	If $l_i_Npc = 0 Then
		Out("[Step] Raitahn Nem is not in Ran Musu yet")
		Return False
	EndIf

	Local $l_f_X = Agent_GetAgentInfo($l_i_Npc, "X")
	Local $l_f_Y = Agent_GetAgentInfo($l_i_Npc, "Y")
	If Not Leveler_MoveDirect($l_f_X, $l_f_Y) Then Return False

	Local $l_i_Attempt
	For $l_i_Attempt = 1 To 2
		If $g_b_LevelerPaused Then Return False
		If Leveler_HasQuest($QUEST_LOST_TREASURE) Then ExitLoop

		$l_i_Npc = Leveler_WaitForRaitahnNem(8000)
		If $l_i_Npc = 0 Then ContinueLoop
		Out("[Step] Talk to Raitahn Nem and accept Lost Treasure")
		If Not Leveler_TalkAndDialog($l_i_Npc, $DIALOG_LOST_TREASURE_ACCEPT) Then
			Sleep(500)
			ContinueLoop
		EndIf

		Local $l_h_Wait = TimerInit()
		While TimerDiff($l_h_Wait) < 2500
			If Leveler_HasQuest($QUEST_LOST_TREASURE) Then ExitLoop 2
			Sleep(200)
		WEnd

		; Accept is not in his dialog. Lost Treasure is already finished.
		Leveler_MarkQuestDone($QUEST_LOST_TREASURE, True)
		Out("[Step] Raitahn Nem has no Lost Treasure accept. Treating as completed.")
		Return True
	Next

	If Not Leveler_HasQuest($QUEST_LOST_TREASURE) Then
		Out("[Step] Lost Treasure was not offered yet. Will retry pickup.")
		Return False
	EndIf

	Agent_CancelAction()
	Sleep(400)
	Ui_ActiveQuest($QUEST_LOST_TREASURE)
	Out("[Step] Lost Treasure is active in the quest log")
	Return True
EndFunc

; Select Lost Treasure in the Progress list after a restart.
Func Leveler_ShowLostTreasureStepOnGui()
	$g_s_CurrentHeader = "Quest: Lost Treasure"
	$g_i_Step = $LEVELER_STEP_ATTR_1
	$g_ab_StepDone[$LEVELER_STEP_ATTR_1] = False
	$g_ab_StepDone[$LEVELER_STEP_TENGU] = Leveler_WarningTheTenguDone()
	Leveler_RefreshStepList($LEVELER_STEP_ATTR_1)
EndFunc

; Select Warning the Tengu in the Progress list.
Func Leveler_ShowTenguStepOnGui()
	$g_s_CurrentHeader = "Quest: Warning the Tengu"
	$g_i_Step = $LEVELER_STEP_TENGU
	$g_ab_StepDone[$LEVELER_STEP_ATTR_1] = True
	$g_ab_StepDone[$LEVELER_STEP_TENGU] = False
	Leveler_RefreshStepList($LEVELER_STEP_TENGU)
EndFunc

; Walk to one coordinate, logging an optional label.
Func Leveler_WalkPoint($a_f_X, $a_f_Y, $a_b_Combat = False, $a_s_Label = "")
	If $a_s_Label <> "" Then Out("[Path] " & $a_s_Label & " " & Round($a_f_X) & ", " & Round($a_f_Y))
	If Not Leveler_MoveTo($a_f_X, $a_f_Y, $a_b_Combat) Then
		Out("[Path] Failed to reach " & Round($a_f_X) & ", " & Round($a_f_Y))
		Return False
	EndIf
	Return True
EndFunc

; Index of the route point nearest a coordinate.
Func Leveler_NearestRouteIndexXY(Const ByRef $a_af_Route, $a_f_X, $a_f_Y)
	Local $l_i_Best = 0
	Local $l_f_Best = 999999
	For $i = 0 To UBound($a_af_Route) - 1
		Local $l_f_Dx = $a_af_Route[$i][0] - $a_f_X
		Local $l_f_Dy = $a_af_Route[$i][1] - $a_f_Y
		Local $l_f_Dist = Sqrt($l_f_Dx * $l_f_Dx + $l_f_Dy * $l_f_Dy)
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $i
		EndIf
	Next
	Return $l_i_Best
EndFunc

; Walk one route hop and stop close to it. A 200-unit arrival leaves the next hop starting off the road.
Func Leveler_WalkRouteHop($a_f_X, $a_f_Y, $a_b_Combat)
	Local $l_i_StartMap = Map_GetMapID()
	Local $l_i_Timeout = 20000
	If Leveler_IsOutpost() Then
		$l_i_Timeout = 90000
		$g_i_OutpostUnstickTries = 0
		Leveler_OutpostStuckReset()
	EndIf
	Local $l_h_Leg = TimerInit()
	Local $l_h_Stuck = TimerInit()
	Local $l_f_StuckX = Agent_GetAgentInfo(-2, "X")
	Local $l_f_StuckY = Agent_GetAgentInfo(-2, "Y")
	Local $l_b_Retried = False

	While TimerDiff($l_h_Leg) < $l_i_Timeout
		If $g_b_LevelerPaused Or Leveler_IsWiped() Or Leveler_FarmWalkBroken() Then Return False
		If Map_GetMapID() <> $l_i_StartMap Or Map_GetInstanceInfo("IsLoading") Then
			If Leveler_FarmWalkBroken() Or (($g_b_FarmMode Or $g_b_KilroyMode) And $l_i_StartMap = $MAP_GUNNAR) Then Return False
			Return True
		EndIf
		Leveler_RememberLivePosition()
		If Leveler_IsDownOnWalk() Then
			If Not Leveler_WaitWalkRevive() Then Return False
			$l_h_Leg = TimerInit()
			$l_h_Stuck = TimerInit()
			ContinueLoop
		EndIf
		If Agent_GetDistanceToXY($a_f_X, $a_f_Y) < 90 Then Return True
		If Leveler_SkipCinematic() Then
			Sleep(200)
			ContinueLoop
		EndIf
		Leveler_ConsumableTick()
		Leveler_SummonTick()
		If Leveler_OutpostUnstickIfNeeded() Then Return Leveler_MoveTo($a_f_X, $a_f_Y, $a_b_Combat)
		If ($a_b_Combat Or Leveler_ShouldFightHere()) And Leveler_InDanger($LEVELER_AGGRO) Then
			Leveler_CombatTick()
			If Leveler_FarmWalkBroken() Then Return False
			$l_h_Stuck = TimerInit()
			$l_f_StuckX = Agent_GetAgentInfo(-2, "X")
			$l_f_StuckY = Agent_GetAgentInfo(-2, "Y")
			ContinueLoop
		EndIf
		If TimerDiff($l_h_Stuck) > 2000 Then
			Local $l_f_MyX = Agent_GetAgentInfo(-2, "X")
			Local $l_f_MyY = Agent_GetAgentInfo(-2, "Y")
			If Sqrt(($l_f_MyX - $l_f_StuckX) ^ 2 + ($l_f_MyY - $l_f_StuckY) ^ 2) < 50 Then
				; Keep the hop walking until the 20-second outpost stall changes district.
				If Not Leveler_IsOutpost() Then
					If $l_b_Retried Then Return Agent_GetDistanceToXY($a_f_X, $a_f_Y) < 120
					$l_b_Retried = True
					Leveler_MoveTo($a_f_X, $a_f_Y, $a_b_Combat)
					If Map_GetMapID() <> $l_i_StartMap Then Return True
				EndIf
			EndIf
			$l_f_StuckX = Agent_GetAgentInfo(-2, "X")
			$l_f_StuckY = Agent_GetAgentInfo(-2, "Y")
			$l_h_Stuck = TimerInit()
		EndIf
		Map_MoveLayer($a_f_X, $a_f_Y, Agent_GetAgentInfo(-2, "Plane"))
		Sleep(50)
	WEnd

	If Leveler_FarmWalkBroken() Then Return False
	If Map_GetMapID() <> $l_i_StartMap Then Return True
	If Agent_GetDistanceToXY($a_f_X, $a_f_Y) < 90 Then Return True
	If Not Leveler_MoveTo($a_f_X, $a_f_Y, $a_b_Combat) Then Return Agent_GetDistanceToXY($a_f_X, $a_f_Y) < 120
	Local $l_h_Close = TimerInit()
	While TimerDiff($l_h_Close) < 4000 And Agent_GetDistanceToXY($a_f_X, $a_f_Y) >= 90
		If $g_b_LevelerPaused Or Leveler_IsWiped() Or Leveler_FarmWalkBroken() Then Return False
		If Map_GetMapID() <> $l_i_StartMap Then Return True
		If Leveler_OutpostUnstickIfNeeded() Then Return Leveler_MoveTo($a_f_X, $a_f_Y, $a_b_Combat)
		Map_MoveLayer($a_f_X, $a_f_Y, Agent_GetAgentInfo(-2, "Plane"))
		Sleep(50)
	WEnd
	Return Agent_GetDistanceToXY($a_f_X, $a_f_Y) < 120
EndFunc

; Distance from a coordinate to the nearest point on a road route.
Func Leveler_RouteDistanceToXY(Const ByRef $a_af_Route, $a_f_X, $a_f_Y)
	Local $l_i_Index = Leveler_NearestRouteIndexXY($a_af_Route, $a_f_X, $a_f_Y)
	Local $l_f_Dx = $a_af_Route[$l_i_Index][0] - $a_f_X
	Local $l_f_Dy = $a_af_Route[$l_i_Index][1] - $a_f_Y
	Return Sqrt($l_f_Dx * $l_f_Dx + $l_f_Dy * $l_f_Dy)
EndFunc

; Distance from a point to one road segment.
Func Leveler_PointToSegment($a_f_PX, $a_f_PY, $a_f_AX, $a_f_AY, $a_f_BX, $a_f_BY)
	Local $l_f_VX = $a_f_BX - $a_f_AX
	Local $l_f_VY = $a_f_BY - $a_f_AY
	Local $l_f_WX = $a_f_PX - $a_f_AX
	Local $l_f_WY = $a_f_PY - $a_f_AY
	Local $l_f_L2 = $l_f_VX * $l_f_VX + $l_f_VY * $l_f_VY
	If $l_f_L2 <= 0 Then Return Sqrt(($a_f_PX - $a_f_AX) ^ 2 + ($a_f_PY - $a_f_AY) ^ 2)
	Local $l_f_T = ($l_f_WX * $l_f_VX + $l_f_WY * $l_f_VY) / $l_f_L2
	If $l_f_T < 0 Then $l_f_T = 0
	If $l_f_T > 1 Then $l_f_T = 1
	Return Sqrt(($a_f_PX - ($a_f_AX + $l_f_T * $l_f_VX)) ^ 2 + ($a_f_PY - ($a_f_AY + $l_f_T * $l_f_VY)) ^ 2)
EndFunc

; Distance from a coordinate to the road polyline between two route indexes.
Func Leveler_RoutePolylineDistance(Const ByRef $a_af_Route, $a_f_X, $a_f_Y, $a_i_From, $a_i_To)
	Local $l_i_Last = UBound($a_af_Route) - 1
	If $a_i_From < 0 Then $a_i_From = 0
	If $a_i_To > $l_i_Last Then $a_i_To = $l_i_Last
	If $a_i_To < $a_i_From Then $a_i_To = $a_i_From
	Local $l_f_Best = Sqrt(($a_af_Route[$a_i_From][0] - $a_f_X) ^ 2 + ($a_af_Route[$a_i_From][1] - $a_f_Y) ^ 2)
	Local $i
	For $i = $a_i_From To $a_i_To - 1
		Local $l_f_Dist = Leveler_PointToSegment($a_f_X, $a_f_Y, $a_af_Route[$i][0], $a_af_Route[$i][1], $a_af_Route[$i + 1][0], $a_af_Route[$i + 1][1])
		If $l_f_Dist < $l_f_Best Then $l_f_Best = $l_f_Dist
	Next
	Return $l_f_Best
EndFunc

; Walk a road when this destination sits on one. Returns 1 if the road walk arrived,
; -1 if a road was chosen and the walk failed, and 0 when this map has no road for the destination.
Func Leveler_TryWalkRoad($a_f_X, $a_f_Y, $a_b_Combat)
	Local $l_i_Map = Map_GetMapID()
	Local $l_f_BestDest = 401
	Local $l_f_BestHere = 999999
	Local $l_i_Best = 0

	; Mission routes are walked one waypoint at a time so doors and shrines stay in order.
	; The Unwelcome Guest tour revisits a point, so that road is walked forward by the quest step.
	Switch $l_i_Map
		Case $MAP_SHING_JEA
			Leveler_ConsiderRoad($g_af_ShingSunquaRoute, 1, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
			Leveler_ConsiderRoad($g_af_ShingXunlaiRoute, 2, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
			Leveler_ConsiderRoad($g_af_ShingCrafterRoute, 3, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
			Leveler_ConsiderRoad($g_af_ShingArmorRoute, 4, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
			Leveler_ConsiderRoad($g_af_ShingMonasteryArmorRoute, 5, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
			Leveler_ConsiderRoad($g_af_ShingTrainerRoute, 6, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
			Leveler_ConsiderRoad($g_af_ShingLinnokRoute, 7, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
		Case $MAP_LINNOK, $MAP_MONASTERY_OVERLOOK, $MAP_SAOSHANG, $MAP_SEITUNG
			If $l_i_Map = $MAP_LINNOK Then Leveler_ConsiderRoad($g_af_LinnokTogoRoute, 8, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
			If $l_i_Map = $MAP_MONASTERY_OVERLOOK Then Leveler_ConsiderRoad($g_af_OverlookRoute, 9, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
			If $l_i_Map = $MAP_SAOSHANG Then Leveler_ConsiderRoad($g_af_SaoshangRoute, 10, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
			If $l_i_Map = $MAP_SEITUNG Then
				Leveler_ConsiderRoad($g_af_SeitungJayaRoute, 11, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
				Leveler_ConsiderRoad($g_af_SeitungBurdenRoute, 12, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
			EndIf
		Case $MAP_SUNQUA_VALE
			Leveler_ConsiderRoad($g_af_SunquaTsumeiRoute, 13, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
			Leveler_ConsiderRoad($g_af_SunquaZuiRoute, 14, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
		Case $MAP_TSUMEI
			Leveler_ConsiderRoad($g_af_TsumeiPanjiangRoute, 15, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
		Case $MAP_PANJIANG
			Leveler_ConsiderRoad($g_af_PanjiangTaiRoute, 16, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
		Case $MAP_RAN_MUSU
			Leveler_ConsiderRoad($g_af_RanMusuSouthRoute, 17, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
			Leveler_ConsiderRoad($g_af_RanMusuNorthRoute, 18, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
		Case $MAP_KINYA
			Leveler_ConsiderRoad($g_af_KinyaTenguRoute, 19, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
		Case $MAP_JAYA
			Leveler_ConsiderRoad($g_af_JayaRoute, 20, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
			Leveler_ConsiderRoad($g_af_JayaSizhouRoute, 21, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
		Case $MAP_HAIJU
			Leveler_ConsiderRoad($g_af_HaijuRoute, 22, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
		Case $MAP_ZEN_EXP
			; The Unwelcome Guest tour walks its own mesh and road legs.
			If Not $g_b_ZenGuestActive Then Leveler_ConsiderRoad($g_af_ZenGuestRoute, 23, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
		Case $MAP_KAINENG_DOCKS
			Leveler_ConsiderRoad($g_af_DocksBurdenRoute, 24, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
		Case $MAP_MARKETPLACE
			Leveler_ConsiderRoad($g_af_MarketplaceBukdekRoute, 25, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
			Leveler_ConsiderRoad($g_af_MarketplaceDocksRoute, 26, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
			Leveler_ConsiderRoad($g_af_MarketplaceWajjunRoute, 27, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
			Leveler_ConsiderRoad($g_af_MarketplaceBukdekDocksRoute, 28, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
			Leveler_ConsiderRoad($g_af_MarketplaceDocksBukdekRoute, 29, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
		Case $MAP_BUKDEK
			Leveler_ConsiderRoad($g_af_BukdekRoute, 30, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
			Leveler_ConsiderRoad($g_af_BukdekMoxRoute, 31, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
			Leveler_ConsiderRoad($g_af_BukdekFarmRoute, 32, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
		Case $MAP_WAJJUN
			Leveler_ConsiderRoad($g_af_WajjunBurdenRoute, 33, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
			Leveler_ConsiderRoad($g_af_WajjunTogoRoute, 34, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
		Case $MAP_KAINENG, $MAP_KC_SUNSPEARS
			Leveler_ConsiderRoad($g_af_KainengChaosRoute, 35, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
			Leveler_ConsiderRoad($g_af_KainengCrafterRoute, 36, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
			Leveler_ConsiderRoad($g_af_KainengMichikoRoute, 37, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
			Leveler_ConsiderRoad($g_af_KainengSunspearsRoute, 38, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
		Case $MAP_TUNNELS
			Leveler_ConsiderRoad($g_af_TunnelsRoute, 39, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
		Case $MAP_BOREAL
			Leveler_ConsiderRoad($g_af_BorealIceRoute, 40, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
		Case $MAP_ICE_CLIFF
			Leveler_ConsiderRoad($g_af_IceCliffRoute, 41, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
			Leveler_ConsiderRoad($g_af_IceNorthRoute, 42, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
			Leveler_ConsiderRoad($g_af_IceJoraRoute, 43, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
		Case $MAP_EOTN, $MAP_EOTN_EVENT
			Leveler_ConsiderRoad($g_af_EotnIceRoute, 44, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
		Case $MAP_GUNNAR
			Leveler_ConsiderRoad($g_af_GunnarKilroyRoute, 45, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
		Case $MAP_BEJUNKAN
			Leveler_ConsiderRoad($g_af_BejunkanRoute, 46, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
			Leveler_ConsiderRoad($g_af_BejunkanSunspearsRoute, 47, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
		Case $MAP_LIONS_GATE
			Leveler_ConsiderRoad($g_af_LionsGateRoute, 48, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
		Case $MAP_LIONS_ARCH, $MAP_LIONS_ARCH_WINTERSDAY
			Leveler_ConsiderRoad($g_af_LionsArchFigoRoute, 49, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
			Leveler_ConsiderRoad($g_af_LionsArchEastFigoRoute, 50, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
		Case $MAP_BLOODSTONE_FEN
			Leveler_ConsiderRoad($g_af_BloodstoneRoute, 51, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
		Case $MAP_GTOB
			Leveler_ConsiderRoad($g_af_GtobPurveyorRoute, 52, $a_f_X, $a_f_Y, $l_f_BestDest, $l_f_BestHere, $l_i_Best)
	EndSwitch

	If $l_i_Best = 0 Then Return 0
	$g_b_LevelerRoadWalk = True
	Local $l_b_Ok = Leveler_WalkChosenRoad($l_i_Best, $a_f_X, $a_f_Y, $a_b_Combat)
	$g_b_LevelerRoadWalk = False
	If $l_b_Ok Then Return 1
	Return -1
EndFunc

; Keep the road whose point is nearest the destination. A tie goes to the road the character is already on.
Func Leveler_ConsiderRoad(Const ByRef $a_af_Route, $a_i_Id, $a_f_X, $a_f_Y, ByRef $a_f_BestDest, ByRef $a_f_BestHere, ByRef $a_i_Best)
	Local $l_f_Dest = Leveler_RouteDistanceToXY($a_af_Route, $a_f_X, $a_f_Y)
	If $l_f_Dest > 400 Then Return
	Local $l_f_Here = Leveler_RouteDistanceToXY($a_af_Route, Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
	If $l_f_Dest + 40 < $a_f_BestDest Or ($l_f_Dest <= $a_f_BestDest + 40 And $l_f_Here < $a_f_BestHere) Then
		$a_f_BestDest = $l_f_Dest
		$a_f_BestHere = $l_f_Here
		$a_i_Best = $a_i_Id
	EndIf
EndFunc

Func Leveler_WalkChosenRoad($a_i_Id, $a_f_X, $a_f_Y, $a_b_Combat)
	Switch $a_i_Id
		Case 1
			Return Leveler_WalkRouteTo($g_af_ShingSunquaRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Shing Jea road")
		Case 2
			Return Leveler_WalkRouteTo($g_af_ShingXunlaiRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Xunlai road")
		Case 3
			Return Leveler_WalkRouteTo($g_af_ShingCrafterRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Weapon crafter road")
		Case 4
			Return Leveler_WalkRouteTo($g_af_ShingArmorRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Armor crafter road")
		Case 5
			Return Leveler_WalkRouteTo($g_af_ShingMonasteryArmorRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Monastery armor road")
		Case 6
			Return Leveler_WalkRouteTo($g_af_ShingTrainerRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Trainer road")
		Case 7
			Return Leveler_WalkRouteTo($g_af_ShingLinnokRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Linnok gate road")
		Case 8
			Return Leveler_WalkRouteTo($g_af_LinnokTogoRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Linnok road")
		Case 9
			Return Leveler_WalkRouteTo($g_af_OverlookRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Overlook road")
		Case 10
			Return Leveler_WalkRouteTo($g_af_SaoshangRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Saoshang road")
		Case 11
			Return Leveler_WalkRouteTo($g_af_SeitungJayaRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Jaya Bluffs gate road")
		Case 12
			Return Leveler_WalkRouteTo($g_af_SeitungBurdenRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Seitung road")
		Case 13
			Return Leveler_WalkRouteTo($g_af_SunquaTsumeiRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Tsumei road")
		Case 14
			Return Leveler_WalkRouteTo($g_af_SunquaZuiRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Sunqua road")
		Case 15
			Return Leveler_WalkRouteTo($g_af_TsumeiPanjiangRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Panjiang gate road")
		Case 16
			Return Leveler_WalkRouteTo($g_af_PanjiangTaiRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Panjiang road")
		Case 17
			Return Leveler_WalkRouteTo($g_af_RanMusuSouthRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Ran Musu south road")
		Case 18
			Return Leveler_WalkRouteTo($g_af_RanMusuNorthRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Ran Musu north road")
		Case 19
			Return Leveler_WalkRouteTo($g_af_KinyaTenguRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Kinya road")
		Case 20
			Return Leveler_WalkRouteTo($g_af_JayaRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Jaya Bluffs road")
		Case 21
			Return Leveler_WalkRouteTo($g_af_JayaSizhouRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Sizhou Hall road")
		Case 22
			Return Leveler_WalkRouteTo($g_af_HaijuRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Haiju Lagoon road")
		Case 23
			Return Leveler_WalkRouteTo($g_af_ZenGuestRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Zen Daijun shrine road")
		Case 24
			Return Leveler_WalkRouteTo($g_af_DocksBurdenRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Kaineng Docks road")
		Case 25
			Return Leveler_WalkRouteTo($g_af_MarketplaceBukdekRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Marketplace road")
		Case 26
			Return Leveler_WalkRouteTo($g_af_MarketplaceDocksRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Marketplace road")
		Case 27
			Return Leveler_WalkRouteTo($g_af_MarketplaceWajjunRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Marketplace road")
		Case 28
			Return Leveler_WalkRouteTo($g_af_MarketplaceBukdekDocksRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Marketplace road")
		Case 29
			Return Leveler_WalkRouteTo($g_af_MarketplaceDocksBukdekRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Marketplace road")
		Case 30
			Return Leveler_WalkRouteTo($g_af_BukdekRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Bukdek road")
		Case 31
			Return Leveler_WalkRouteTo($g_af_BukdekMoxRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Bukdek road")
		Case 32
			Return Leveler_WalkRouteTo($g_af_BukdekFarmRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Bukdek road")
		Case 33
			Return Leveler_WalkRouteTo($g_af_WajjunBurdenRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Wajjun road")
		Case 34
			Return Leveler_WalkRouteTo($g_af_WajjunTogoRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Wajjun road")
		Case 35
			Return Leveler_WalkRouteTo($g_af_KainengChaosRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Kaineng Center road")
		Case 36
			Return Leveler_WalkRouteTo($g_af_KainengCrafterRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Kaineng Center road")
		Case 37
			Return Leveler_WalkRouteTo($g_af_KainengMichikoRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Kaineng Center road")
		Case 38
			Return Leveler_WalkRouteTo($g_af_KainengSunspearsRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Kaineng Center road")
		Case 39
			Return Leveler_WalkRouteTo($g_af_TunnelsRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Tunnels road")
		Case 40
			Return Leveler_WalkRouteTo($g_af_BorealIceRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Boreal Station road")
		Case 41
			Return Leveler_WalkRouteTo($g_af_IceCliffRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Ice Cliff road")
		Case 42
			Return Leveler_WalkRouteTo($g_af_IceNorthRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Ice Cliff north road")
		Case 43
			Return Leveler_WalkRouteTo($g_af_IceJoraRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Ice Cliff road")
		Case 44
			Return Leveler_WalkRouteTo($g_af_EotnIceRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Eye of the North road")
		Case 45
			Return Leveler_WalkRouteTo($g_af_GunnarKilroyRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Gunnar's Hold road")
		Case 46
			Return Leveler_WalkRouteTo($g_af_BejunkanRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Bejunkan Pier road")
		Case 47
			Return Leveler_WalkRouteTo($g_af_BejunkanSunspearsRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Bejunkan Pier road")
		Case 48
			Return Leveler_WalkRouteTo($g_af_LionsGateRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Lion's Gate road")
		Case 49
			Return Leveler_WalkRouteTo($g_af_LionsArchFigoRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Lion's Arch road")
		Case 50
			Return Leveler_WalkRouteTo($g_af_LionsArchEastFigoRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Lion's Arch road")
		Case 51
			Return Leveler_WalkRouteTo($g_af_BloodstoneRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Bloodstone Fen road")
		Case 52
			Return Leveler_WalkRouteTo($g_af_GtobPurveyorRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Great Temple road")
	EndSwitch
	Return False
EndFunc

; Follow a fixed route toward a destination. Used where one straight walk leaves the road.
Func Leveler_WalkRouteTo(Const ByRef $a_af_Route, $a_f_X, $a_f_Y, $a_b_Combat = False, $a_s_Label = "")
	; A missing quest marker is FLT_MAX. Nearest-point search then picks the first road point and walks backward.
	If Not Leveler_MapXYOk($a_f_X, $a_f_Y) Then Return False
	Local $l_b_PrevRoad = $g_b_LevelerRoadWalk
	Local $l_i_StartMap = Map_GetMapID()
	$g_b_LevelerRoadWalk = True
	Local $l_b_Ok = Leveler_WalkRouteBody($a_af_Route, $a_f_X, $a_f_Y, $a_b_Combat, $a_s_Label)
	$g_b_LevelerRoadWalk = $l_b_PrevRoad
	; The Gunnar's Hold road stays inside the outpost. Leaving it, or coming back downed, stops the old path.
	If $l_i_StartMap = $MAP_GUNNAR And Map_GetMapID() <> $MAP_GUNNAR Then Return False
	If $l_i_StartMap = $MAP_GUNNAR And $g_b_LevelerWalkLeft And ($g_b_FarmMode Or $g_b_KilroyMode) Then Return False
	; A road that ends at a portal can zone during the last stretch. That is an arrival.
	If Not $l_b_Ok And Not $g_b_LevelerPaused And Map_GetMapID() <> $l_i_StartMap Then Return True
	Return $l_b_Ok
EndFunc

; True when this Haiju point is in Linkei Township: close to the spur and well off the main road.
Func Leveler_HaijuInLinkei($a_f_X = Default, $a_f_Y = Default)
	If $a_f_X = Default Then
		$a_f_X = Agent_GetAgentInfo(-2, "X")
		$a_f_Y = Agent_GetAgentInfo(-2, "Y")
	EndIf
	Local $l_f_Spur = Leveler_RouteDistanceToXY($g_af_HaijuLinkeiSpur, $a_f_X, $a_f_Y)
	Local $l_f_Road = Leveler_RouteDistanceToXY($g_af_HaijuRoute, $a_f_X, $a_f_Y)
	Return $l_f_Spur < 700 And $l_f_Road > 500
EndFunc

; Walk the Linkei spur. A straight walk from the Haiju road to the township crosses a hole in the mesh.
Func Leveler_WalkHaijuLinkeiTo($a_f_X, $a_f_Y, $a_b_Combat = False)
	If Agent_GetDistanceToXY($a_f_X, $a_f_Y) < 90 Then Return True
	Local $l_b_Prev = $g_b_LevelerHaijuSpur
	$g_b_LevelerHaijuSpur = True
	Local $l_b_Ok = Leveler_WalkRouteTo($g_af_HaijuLinkeiSpur, $a_f_X, $a_f_Y, $a_b_Combat, "Linkei Township path")
	$g_b_LevelerHaijuSpur = $l_b_Prev
	Return $l_b_Ok
EndFunc

Func Leveler_WalkRouteBody(Const ByRef $a_af_Route, $a_f_X, $a_f_Y, $a_b_Combat, $a_s_Label)
	If $a_s_Label <> "" Then Out("[Path] " & $a_s_Label & " " & Round($a_f_X) & ", " & Round($a_f_Y))
	; Nearest-point picks use XY. After a portal that XY can still be the previous map.
	If Not Leveler_WaitForLivePosition() Then Return False
	If Agent_GetDistanceToXY($a_f_X, $a_f_Y) < 500 Then Return Leveler_WalkPoint($a_f_X, $a_f_Y, $a_b_Combat)

	; Linkei sits off the Haiju road. Leave or enter on the spur before the main-road hops.
	If Map_GetMapID() = $MAP_HAIJU And Not $g_b_LevelerHaijuSpur Then
		Local $l_b_DestLinkei = Leveler_HaijuInLinkei($a_f_X, $a_f_Y)
		If Leveler_HaijuInLinkei() Then
			If $l_b_DestLinkei Then Return Leveler_WalkHaijuLinkeiTo($a_f_X, $a_f_Y, $a_b_Combat)
			If Not Leveler_WalkHaijuLinkeiTo($g_af_HaijuLinkeiSpur[0][0], $g_af_HaijuLinkeiSpur[0][1], $a_b_Combat) Then Return False
			If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
			If Map_GetMapID() <> $MAP_HAIJU Or Map_GetInstanceInfo("IsLoading") Then Return True
		EndIf
	EndIf

	Local $l_i_StartMap = Map_GetMapID()
	Local $l_i_To = Leveler_NearestRouteIndexXY($a_af_Route, $a_f_X, $a_f_Y)
	Local $l_i_Index = Leveler_NearestRoutePoint($a_af_Route)
	Local $l_i_Fails = 0

	; Step onto the route before following it. Far from it, a straight hop runs into the first wall.
	If Agent_GetDistanceToXY($a_af_Route[$l_i_Index][0], $a_af_Route[$l_i_Index][1]) > 800 Then
		Leveler_MoveTo($a_af_Route[$l_i_Index][0], $a_af_Route[$l_i_Index][1], $a_b_Combat)
		If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
		If Map_GetMapID() <> $l_i_StartMap Or Map_GetInstanceInfo("IsLoading") Then Return True
		$l_i_Index = Leveler_NearestRoutePoint($a_af_Route)
	EndIf
	If Agent_GetDistanceToXY($a_af_Route[$l_i_Index][0], $a_af_Route[$l_i_Index][1]) > 250 Then
		If Not Leveler_WalkRouteHop($a_af_Route[$l_i_Index][0], $a_af_Route[$l_i_Index][1], $a_b_Combat) Then
			If Not Leveler_MoveTo($a_af_Route[$l_i_Index][0], $a_af_Route[$l_i_Index][1], $a_b_Combat) Then
				Out("[Path] Failed to reach the route at " & Round($a_af_Route[$l_i_Index][0]) & ", " & Round($a_af_Route[$l_i_Index][1]))
				Return False
			EndIf
		EndIf
		$l_i_Index = Leveler_NearestRoutePoint($a_af_Route)
	EndIf

	Local $l_i_Step = 1
	If $l_i_To < $l_i_Index Then $l_i_Step = -1
	While True
		If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
		If Leveler_FarmWalkBroken() Then Return False
		If Map_GetMapID() <> $l_i_StartMap Or Map_GetInstanceInfo("IsLoading") Then Return True
		Local $l_f_PX = $a_af_Route[$l_i_Index][0]
		Local $l_f_PY = $a_af_Route[$l_i_Index][1]
		If Agent_GetDistanceToXY($l_f_PX, $l_f_PY) >= 90 Then
			If Not Leveler_WalkRouteHop($l_f_PX, $l_f_PY, $a_b_Combat) Then
				If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
				If Map_GetMapID() <> $l_i_StartMap Then Return True
				If Leveler_IsDownOnWalk() Then Return False
				$l_i_Fails += 1
				Out("[Path] Route hop " & Round($l_f_PX) & ", " & Round($l_f_PY) & " missed, try " & $l_i_Fails)
				If $l_i_Fails > 3 Then
					Out("[Path] Failed to reach " & Round($a_f_X) & ", " & Round($a_f_Y) & " at hop " & Round($l_f_PX) & ", " & Round($l_f_PY))
					Return False
				EndIf
				; A fight can pull the character off the road. Rejoin at the nearest point.
				$l_i_Index = Leveler_NearestRoutePoint($a_af_Route)
				If $l_i_To < $l_i_Index Then
					$l_i_Step = -1
				Else
					$l_i_Step = 1
				EndIf
				; Something stands on this point. Aim past it.
				If $l_i_Fails > 1 And $l_i_Index <> $l_i_To Then $l_i_Index += $l_i_Step
				ContinueLoop
			EndIf
		EndIf
		$l_i_Fails = 0
		If $l_i_Index = $l_i_To Then ExitLoop
		$l_i_Index += $l_i_Step
	WEnd

	If Map_GetMapID() <> $l_i_StartMap Or Map_GetInstanceInfo("IsLoading") Then Return True
	If Agent_GetDistanceToXY($a_f_X, $a_f_Y) < 90 Then Return True
	; The last stretch into Linkei follows the spur. A straight walk from the road hits the mesh gap.
	If Map_GetMapID() = $MAP_HAIJU And Not $g_b_LevelerHaijuSpur And Leveler_HaijuInLinkei($a_f_X, $a_f_Y) Then
		Return Leveler_WalkHaijuLinkeiTo($a_f_X, $a_f_Y, $a_b_Combat)
	EndIf
	Return Leveler_WalkPoint($a_f_X, $a_f_Y, $a_b_Combat)
EndFunc

; Walk the Unwelcome Guest road forward. The tour visits one point twice, so the nearest index can point backward.
Func Leveler_WalkZenGuestTo($a_f_X, $a_f_Y, $a_b_Combat)
	If Not Leveler_WaitForLivePosition() Then Return False
	If $g_i_ZenGuestLeg < 0 Or $g_i_ZenGuestLeg >= UBound($g_af_ZenGuestRestRoute) Then
		$g_i_ZenGuestLeg = Leveler_NearestRoutePoint($g_af_ZenGuestRestRoute)
	EndIf

	Local $l_i_To = -1
	Local $l_f_Best = 999999
	Local $i
	For $i = $g_i_ZenGuestLeg To UBound($g_af_ZenGuestRestRoute) - 1
		Local $l_f_Dx = $g_af_ZenGuestRestRoute[$i][0] - $a_f_X
		Local $l_f_Dy = $g_af_ZenGuestRestRoute[$i][1] - $a_f_Y
		Local $l_f_Dist = Sqrt($l_f_Dx * $l_f_Dx + $l_f_Dy * $l_f_Dy)
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_To = $i
		EndIf
		; The first close point ahead is the visit this leg is walking to.
		If $l_f_Dist < 180 And $l_i_To = $i Then ExitLoop
	Next
	If $l_i_To < 0 Then Return Leveler_MoveTo($a_f_X, $a_f_Y, $a_b_Combat)

	Local $l_b_PrevRoad = $g_b_LevelerRoadWalk
	$g_b_LevelerRoadWalk = True
	Local $l_i_StartMap = Map_GetMapID()
	Local $l_i_Index = $g_i_ZenGuestLeg
	If $l_i_Index > $l_i_To Then $l_i_Index = $l_i_To
	Out("[Path] Zen Daijun road " & Round($a_f_X) & ", " & Round($a_f_Y))
	While $l_i_Index <= $l_i_To
		If $g_b_LevelerPaused Or Leveler_IsWiped() Then
			$g_b_LevelerRoadWalk = $l_b_PrevRoad
			Return False
		EndIf
		If Map_GetMapID() <> $l_i_StartMap Or Map_GetInstanceInfo("IsLoading") Then
			$g_b_LevelerRoadWalk = $l_b_PrevRoad
			Return True
		EndIf
		If Agent_GetDistanceToXY($g_af_ZenGuestRestRoute[$l_i_Index][0], $g_af_ZenGuestRestRoute[$l_i_Index][1]) >= 90 Then
			If Not Leveler_WalkRouteHop($g_af_ZenGuestRestRoute[$l_i_Index][0], $g_af_ZenGuestRestRoute[$l_i_Index][1], $a_b_Combat) Then
				$g_b_LevelerRoadWalk = $l_b_PrevRoad
				Return False
			EndIf
		EndIf
		$l_i_Index += 1
	WEnd
	$g_i_ZenGuestLeg = $l_i_To
	$g_b_LevelerRoadWalk = $l_b_PrevRoad
	If Agent_GetDistanceToXY($a_f_X, $a_f_Y) < 120 Then Return True
	Return Leveler_WalkPoint($a_f_X, $a_f_Y, $a_b_Combat)
EndFunc

; Forward rest-road index for a destination. The tour visits one point twice.
Func Leveler_ZenGuestRestTarget($a_f_X, $a_f_Y)
	If $g_i_ZenGuestLeg < 0 Or $g_i_ZenGuestLeg >= UBound($g_af_ZenGuestRestRoute) Then
		$g_i_ZenGuestLeg = Leveler_NearestRoutePoint($g_af_ZenGuestRestRoute)
	EndIf
	Local $l_i_To = $g_i_ZenGuestLeg
	Local $l_f_Best = 999999
	Local $i
	For $i = $g_i_ZenGuestLeg To UBound($g_af_ZenGuestRestRoute) - 1
		Local $l_f_Dx = $g_af_ZenGuestRestRoute[$i][0] - $a_f_X
		Local $l_f_Dy = $g_af_ZenGuestRestRoute[$i][1] - $a_f_Y
		Local $l_f_Dist = Sqrt($l_f_Dx * $l_f_Dx + $l_f_Dy * $l_f_Dy)
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_To = $i
		EndIf
		If $l_f_Dist < 180 And $l_i_To = $i Then ExitLoop
	Next
	Return $l_i_To
EndFunc

; Remember the rest-road index after a mesh or direct walk arrives.
Func Leveler_ZenGuestNoteArrival($a_f_X, $a_f_Y)
	$g_i_ZenGuestLeg = Leveler_ZenGuestRestTarget($a_f_X, $a_f_Y)
EndFunc

; True when the mesh path to this point stays on the recorded road corridor.
Func Leveler_ZenMeshFollowsRoad(Const ByRef $a_af_Route, $a_i_From, $a_i_To, $a_f_X, $a_f_Y)
	If Not Leveler_PathMeshReady() Then Return False
	Local $l_a_Path = Leveler_BuildMeshPath($a_f_X, $a_f_Y, 0)
	If UBound($l_a_Path) = 0 Then Return False
	Local $l_f_SX = Agent_GetAgentInfo(-2, "X")
	Local $l_f_SY = Agent_GetAgentInfo(-2, "Y")
	Local $i
	For $i = 0 To UBound($l_a_Path) - 1
		Local $l_f_PX = $l_a_Path[$i][0]
		Local $l_f_PY = $l_a_Path[$i][1]
		; The start can sit off the road after a fight. The destination is the listed point.
		If Sqrt(($l_f_PX - $l_f_SX) ^ 2 + ($l_f_PY - $l_f_SY) ^ 2) < 800 Then ContinueLoop
		If Sqrt(($l_f_PX - $a_f_X) ^ 2 + ($l_f_PY - $a_f_Y) ^ 2) < 400 Then ContinueLoop
		If Leveler_RoutePolylineDistance($a_af_Route, $l_f_PX, $l_f_PY, $a_i_From, $a_i_To) > $ZEN_GUEST_ROAD_SLACK Then Return False
	Next
	Return True
EndFunc

; Mesh-walk one Unwelcome Guest point, the way Py4GW FollowAutoPath does.
; The recorded road is walked when the mesh path leaves that corridor or the mesh walk fails.
Func Leveler_WalkZenGuestAuto($a_f_X, $a_f_Y, $a_b_Combat, $a_b_Rest)
	If Not Leveler_WaitForLivePosition() Then Return False
	If Agent_GetDistanceToXY($a_f_X, $a_f_Y) < 120 Then
		If $a_b_Rest Then Leveler_ZenGuestNoteArrival($a_f_X, $a_f_Y)
		Return True
	EndIf

	Local $l_i_From = 0
	Local $l_i_To = UBound($g_af_ZenGuestRoute) - 1
	If $a_b_Rest Then
		$l_i_From = $g_i_ZenGuestLeg
		If $l_i_From < 0 Then $l_i_From = Leveler_NearestRoutePoint($g_af_ZenGuestRestRoute)
		$l_i_To = Leveler_ZenGuestRestTarget($a_f_X, $a_f_Y)
	EndIf

	Local $l_b_Mesh = False
	If $a_b_Rest Then
		$l_b_Mesh = Leveler_ZenMeshFollowsRoad($g_af_ZenGuestRestRoute, $l_i_From, $l_i_To, $a_f_X, $a_f_Y)
	Else
		$l_b_Mesh = Leveler_ZenMeshFollowsRoad($g_af_ZenGuestRoute, $l_i_From, $l_i_To, $a_f_X, $a_f_Y)
	EndIf

	If $l_b_Mesh Then
		Local $l_i_StartMap = Map_GetMapID()
		Local $l_v_Obs = 0
		If $a_b_Combat Or Leveler_ShouldFightHere() Then
			Leveler_PrepareCombatAI()
			$l_v_Obs = "Leveler_GetObstacles"
		EndIf
		Out("[Path] Zen Daijun mesh " & Round($a_f_X) & ", " & Round($a_f_Y))
		If Leveler_TryMeshWalk($a_f_X, $a_f_Y, $l_v_Obs, True, $l_i_StartMap) Then
			If $a_b_Rest Then Leveler_ZenGuestNoteArrival($a_f_X, $a_f_Y)
			Return True
		EndIf
		If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
		If Map_GetMapID() <> $l_i_StartMap Or Map_GetInstanceInfo("IsLoading") Then Return True
		Out("[Path] Zen Daijun mesh walk missed. Using the recorded road.")
	ElseIf Not Leveler_PathMeshReady() Then
		Out("[Path] No Zen Daijun mesh. Using the recorded road.")
	Else
		Out("[Path] Zen Daijun mesh path leaves the road. Using the recorded road.")
	EndIf

	If $a_b_Rest Then Return Leveler_WalkZenGuestTo($a_f_X, $a_f_Y, $a_b_Combat)
	Return Leveler_WalkRouteTo($g_af_ZenGuestRoute, $a_f_X, $a_f_Y, $a_b_Combat, "Zen Daijun shrine road")
EndFunc

; Walk a short miasma point directly, the way Py4GW FollowPath does.
; A missed hop falls back to the mesh and road walk.
Func Leveler_WalkZenGuestSpot($a_f_X, $a_f_Y, $a_b_Combat)
	If Not Leveler_WaitForLivePosition() Then Return False
	If Agent_GetDistanceToXY($a_f_X, $a_f_Y) < 120 Then
		Leveler_ZenGuestNoteArrival($a_f_X, $a_f_Y)
		Return True
	EndIf
	Local $l_b_PrevRoad = $g_b_LevelerRoadWalk
	$g_b_LevelerRoadWalk = True
	Out("[Path] Zen Daijun spot " & Round($a_f_X) & ", " & Round($a_f_Y))
	Local $l_b_Ok = Leveler_WalkRouteHop($a_f_X, $a_f_Y, $a_b_Combat)
	$g_b_LevelerRoadWalk = $l_b_PrevRoad
	If $l_b_Ok And Agent_GetDistanceToXY($a_f_X, $a_f_Y) < 150 Then
		Leveler_ZenGuestNoteArrival($a_f_X, $a_f_Y)
		Return True
	EndIf
	If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
	Return Leveler_WalkZenGuestAuto($a_f_X, $a_f_Y, $a_b_Combat, True)
EndFunc

; Shing Jea Monastery road to the Sunqua Vale gate, then through it.
Func Leveler_LeaveShingForSunqua($a_b_Combat = False)
	If Map_GetMapID() = $MAP_SUNQUA_VALE Then Return True
	If Map_GetMapID() = $MAP_SHING_JEA Then
		If Not Leveler_WalkRouteTo($g_af_ShingSunquaRoute, -14961, 11453, $a_b_Combat, "Sunqua Vale gate") Then Return False
	EndIf
	Return Leveler_MoveAndExit(-14961, 11453, $MAP_SUNQUA_VALE, $a_b_Combat)
EndFunc

; Sunqua Vale road to the Tsumei Village portal, then through the gate.
Func Leveler_WalkSunquaToTsumei()
	If Map_GetMapID() = $MAP_TSUMEI Then Return True
	If Map_GetMapID() <> $MAP_SUNQUA_VALE Then Return False
	Leveler_SetPacifist()
	If Not Leveler_WalkRouteTo($g_af_SunquaTsumeiRoute, -4842, -13267, True, "Tsumei Village") Then Return False
	Return Leveler_MoveAndExit(-4842, -13267, $MAP_TSUMEI, False)
EndFunc

; Tsumei Village road to the Panjiang Peninsula gate.
Func Leveler_LeaveTsumeiForPanjiang()
	If Map_GetMapID() = $MAP_PANJIANG Then Return True
	If Map_GetMapID() <> $MAP_TSUMEI Then Return False
	Leveler_PrepareForBattle()
	If Agent_GetDistanceToXY(-11600, -17400) >= 500 Then
		If Not Leveler_WalkRouteTo($g_af_TsumeiPanjiangRoute, -11600, -17400, False, "Panjiang gate") Then Return False
	EndIf
	Return Leveler_MoveAndExit(-11600, -17400, $MAP_PANJIANG, True)
EndFunc

; Kinya road from the Ran Musu gate to Soar Honorclaw and the Afflicted.
Func Leveler_WalkKinyaTo($a_f_X, $a_f_Y, $a_s_Label = "")
	If Map_GetMapID() <> $MAP_KINYA Then Return Leveler_WalkPoint($a_f_X, $a_f_Y, True, $a_s_Label)
	Return Leveler_WalkRouteTo($g_af_KinyaTenguRoute, $a_f_X, $a_f_Y, True, $a_s_Label)
EndFunc

; Leave Ran Musu by the south gate and wait until Kinya position has updated.
Func Leveler_LeaveRanMusuForKinya()
	Local $l_i_FromMap = Map_GetMapID()
	If $l_i_FromMap = $MAP_RAN_MUSU Then
		If Agent_GetDistanceToXY($TENGU_PORTAL_X, $TENGU_PORTAL_Y) >= 500 Then
			If Not Leveler_WalkRouteTo($g_af_RanMusuSouthRoute, $TENGU_PORTAL_X, $TENGU_PORTAL_Y, False, "Ran Musu south gate") Then Return False
		EndIf
	EndIf
	Local $l_f_FromX = Agent_GetAgentInfo(-2, "X")
	Local $l_f_FromY = Agent_GetAgentInfo(-2, "Y")
	$l_i_FromMap = Map_GetMapID()
	If Not Leveler_MoveAndExit($TENGU_PORTAL_X, $TENGU_PORTAL_Y, $MAP_KINYA, True) Then Return False
	If Not Leveler_WaitUntilMapReady() Then Return False
	If Map_GetMapID() <> $MAP_KINYA Then Return False
	If Not Leveler_WaitTravelPosition($l_i_FromMap, $l_f_FromX, $l_f_FromY) Then Return False
	Return Map_GetMapID() = $MAP_KINYA
EndFunc

; Keep talking until the quest leaves the log. Do not skip because IsCompleted is set.
Func Leveler_ForceCompleteDialog($a_i_QuestID, $a_f_X, $a_f_Y, $a_i_Dialog, $a_i_NpcModel = 0, $a_s_NpcName = "")
	Out("[Quest] Complete #" & $a_i_QuestID & " dialog 0x" & Hex($a_i_Dialog, 6))
	Local $l_b_Talked = False
	Local $l_i_Attempt
	For $l_i_Attempt = 1 To 10
		If $g_b_LevelerPaused Then Return False
		If Not Leveler_HasQuest($a_i_QuestID) And Not Leveler_QuestReadyForReward($a_i_QuestID) Then
			Leveler_MarkQuestDone($a_i_QuestID)
			Out("[Quest] #" & $a_i_QuestID & " is out of the log")
			Return True
		EndIf
		If $a_f_X <> 0 Or $a_f_Y <> 0 Then
			If Not Leveler_MoveTo($a_f_X, $a_f_Y, Leveler_ShouldFightHere()) Then Sleep(300)
		EndIf
		Local $l_i_Npc = 0
		If $a_s_NpcName <> "" Then $l_i_Npc = Leveler_GetAgentByName($a_s_NpcName)
		If $l_i_Npc = 0 Then $l_i_Npc = Leveler_ResolveTalkNpc($a_f_X, $a_f_Y, $a_i_NpcModel)
		If $l_i_Npc = 0 Then
			Out("[Quest] No NPC for complete #" & $a_i_QuestID & " attempt " & $l_i_Attempt)
			Sleep(500)
			ContinueLoop
		EndIf
		Out("[Quest] Talk to model " & Agent_GetAgentInfo($l_i_Npc, "PlayerNumber") & " for #" & $a_i_QuestID)
		Agent_ChangeTarget($l_i_Npc)
		Sleep(200)
		Agent_GoNPC($l_i_Npc)
		Local $l_h_Reach = TimerInit()
		While TimerDiff($l_h_Reach) < 5000
			If Agent_GetDistance($l_i_Npc) < $LEVELER_ARRIVE_RANGE Then ExitLoop
			Sleep(100)
		WEnd
		Sleep(800)
		If $a_i_Dialog <> 0 Then Ui_Dialog($a_i_Dialog)
		Sleep(400)
		Ui_RewardQuest($a_i_QuestID)
		Sleep(400)
		If $a_i_Dialog <> 0 Then Ui_Dialog($a_i_Dialog)
		Sleep(900)
		$l_b_Talked = True
		If Not Leveler_HasQuest($a_i_QuestID) Then
			Leveler_MarkQuestDone($a_i_QuestID)
			Out("[Quest] #" & $a_i_QuestID & " handed in")
			Return True
		EndIf
		If Leveler_FinishIfCompleteUnavailable($a_i_QuestID, $a_i_NpcModel) Then Return True
	Next
	If $l_b_Talked And Leveler_FinishIfCompleteUnavailable($a_i_QuestID, $a_i_NpcModel) Then Return True
	Out("[Quest] #" & $a_i_QuestID & " is still in the log after complete dialogs")
	Return False
EndFunc

; Hand in Lost Treasure to Raitahn Nem with dialog 0x815A07. Used after the escort or after a disconnect.
Func Leveler_HandInLostTreasureAtNem()
	If Not Leveler_QuestNeedsHandIn($QUEST_LOST_TREASURE) Then
		Leveler_MarkQuestDone($QUEST_LOST_TREASURE)
		Return True
	EndIf
	If Not Leveler_WaitUntilMapReady() Then Return False
	If Map_GetMapID() <> $MAP_CHO_EXPLORABLE Then Return False

	; Stay with Raitahn Nem while he and Jaje Niya finish talking.
	Local $l_h_Wait = TimerInit()
	Local $l_i_Nem = 0
	While TimerDiff($l_h_Wait) < 30000
		If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
		$l_i_Nem = Leveler_GetAgentByModel($MODEL_LOST_TREASURE_GUARD)
		If $l_i_Nem = 0 Then Return Leveler_RestartLostTreasure("Raitahn Nem is gone before the reward.")
		If Leveler_EnemyNearAgent($l_i_Nem, $LOST_ESCORT_ENEMY_RANGE) <> 0 Then
			Leveler_EscortFight($l_i_Nem, $LOST_ESCORT_ENEMY_RANGE)
		ElseIf Leveler_LostTreasureAtRouteEnd($l_i_Nem) Then
			ExitLoop
		EndIf
		If Agent_GetDistance($l_i_Nem) > $LEVELER_AREA_RANGE Then Leveler_MeshStepTowardAgent($l_i_Nem, 1500)
		Sleep(400)
	WEnd
	$l_i_Nem = Leveler_GetAgentByModel($MODEL_LOST_TREASURE_GUARD)
	If $l_i_Nem = 0 Then Return Leveler_RestartLostTreasure("Raitahn Nem is gone before the reward.")

	Local $l_f_X = Agent_GetAgentInfo($l_i_Nem, "X")
	Local $l_f_Y = Agent_GetAgentInfo($l_i_Nem, "Y")
	Out("[Path] Lost Treasure complete at " & Round($l_f_X) & ", " & Round($l_f_Y) & " with dialog 0x815A07")
	If Not Leveler_ForceCompleteDialog($QUEST_LOST_TREASURE, $l_f_X, $l_f_Y, $DIALOG_LOST_TREASURE_COMPLETE, $MODEL_LOST_TREASURE_GUARD, "Nem") Then
		If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
		If Not Leveler_LostTreasureAtRouteEnd() Then Return Leveler_RestartLostTreasure("Raitahn Nem never offered the Lost Treasure reward.")
		Return False
	EndIf
	If Leveler_QuestNeedsHandIn($QUEST_LOST_TREASURE) Then
		Out("[Path] Lost Treasure is still in the log. Not leaving Minister Cho's Estate.")
		Return False
	EndIf
	If Map_GetMapID() = $MAP_CHO_EXPLORABLE Then
		If Not Leveler_Travel($MAP_RAN_MUSU) Then Leveler_LeaveChoExplorableToRanMusu()
	EndIf
	Out("[Path] Lost Treasure reward taken at the end of the route")
	Return True
EndFunc

; Finish Lost Treasure at Raitahn Nem, including a late hand-in.
Func Leveler_CompleteLostTreasureAtNem()
	If Not Leveler_QuestNeedsHandIn($QUEST_LOST_TREASURE) Then
		Leveler_MarkQuestDone($QUEST_LOST_TREASURE)
		Return True
	EndIf
	Leveler_ShowLostTreasureStepOnGui()
	If Not Leveler_WaitUntilMapReady() Then Return False

	If Leveler_NearLostTreasureHandIn() Then
		Out("[Path] Already at Raitahn Nem's final location after an interrupt. Handing in Lost Treasure with 0x815A07.")
		Return Leveler_HandInLostTreasureAtNem()
	EndIf

	Out("[Path] Lost Treasure pickup and complete. Final dialog is at the end of Raitahn Nem's path.")

	If Map_GetMapID() <> $MAP_CHO_EXPLORABLE Then
		If Map_GetMapID() <> $MAP_RAN_MUSU Then
			If Not Leveler_Travel($MAP_RAN_MUSU) Then Return False
		EndIf
		If Not Leveler_WaitUntilMapReady() Then Return False
		Leveler_SetPacifist()
		If Not Leveler_WalkPoint($LOST_TOWN_APPROACH_X, $LOST_TOWN_APPROACH_Y, False, "Ran Musu approach") Then Return False
		Leveler_PrepareForBattle()
		Leveler_SetPacifist()
		If Not Leveler_WalkRouteTo($g_af_RanMusuNorthRoute, $LOST_TOWN_PORTAL_X, $LOST_TOWN_PORTAL_Y, False, "Ran Musu north gate") Then Return False
		Out("[Path] Exit Ran Musu into Minister Cho's Estate")
		If Not Leveler_MoveAndExit($LOST_TOWN_PORTAL_X, $LOST_TOWN_PORTAL_Y, $MAP_CHO_EXPLORABLE, False) Then Return False
	EndIf

	If Not Leveler_WaitUntilMapReady() Then Return False
	If Not Leveler_EquipTrainerSkills(False) Then Return False
	Sleep(2000)
	; The trainer bar just changed. The cache from map entry is for the previous bar.
	If Not Leveler_CacheUtilityAIForMap(Map_GetMapID()) Then Return False

	Local $l_b_PastStart = Agent_GetDistanceToXY($LOST_CHO_START_X, $LOST_CHO_START_Y) > 3500
	Local $l_i_Nem = Leveler_GetAgentByModel($MODEL_LOST_TREASURE_GUARD)
	If $l_i_Nem <> 0 Then
		Local $l_f_NemX = Agent_GetAgentInfo($l_i_Nem, "X")
		Local $l_f_NemY = Agent_GetAgentInfo($l_i_Nem, "Y")
		If Sqrt(($l_f_NemX - $LOST_CHO_START_X) ^ 2 + ($l_f_NemY - $LOST_CHO_START_Y) ^ 2) > 3500 Then $l_b_PastStart = True
	EndIf

	If Not $l_b_PastStart And Not Leveler_QuestReadyForReward($QUEST_LOST_TREASURE) Then
		If Not Leveler_WalkPoint($LOST_CHO_START_X, $LOST_CHO_START_Y, True, "Lost Treasure start") Then Return False
		Out("[Path] Minister Cho's Estate dialog on Raitahn Nem")
		Leveler_QuestLoop($QUEST_LOST_TREASURE, 0, 0, $DIALOG_LOST_TREASURE_STEP, "step", $MODEL_LOST_TREASURE_GUARD)
		Sleep(5000)
	Else
		Out("[Path] Cho start dialog already done. Following Raitahn Nem to the end.")
	EndIf

	If Leveler_GetAgentByModel($MODEL_LOST_TREASURE_GUARD) = 0 Then
		Out("[Path] Waiting for Raitahn Nem")
		Local $l_h_WaitNem = TimerInit()
		While TimerDiff($l_h_WaitNem) < 30000
			If Leveler_GetAgentByModel($MODEL_LOST_TREASURE_GUARD) <> 0 Then ExitLoop
			Leveler_CombatTick()
			Sleep(400)
		WEnd
	EndIf

	If Not Leveler_FollowLostTreasurePath() Then Return False
	Return Leveler_HandInLostTreasureAtNem()
EndFunc

; Accept #339 from Ang the Tengu in Ran Musu. Dialog 0x815301.
Func Leveler_AcceptTenguAtAng()
	If Leveler_HasQuest($QUEST_WARNING_TENGU) Then Return True
	If Leveler_WarningTheTenguDone() Then
		Leveler_MarkQuestDone($QUEST_WARNING_TENGU, True)
		Return True
	EndIf
	Out("[Path] Talk to Ang the Tengu and accept Warning the Tengu (0x815301)")
	If Not Leveler_WalkPoint($TENGU_ANG_X, $TENGU_ANG_Y, False, "Ang in Ran Musu") Then Return False
	Local $l_i_Npc = Leveler_GetAgentByName("Ang")
	If $l_i_Npc = 0 Then $l_i_Npc = Leveler_GetNearestNPCAt($TENGU_ANG_X, $TENGU_ANG_Y, 400)
	If $l_i_Npc = 0 Then
		Out("[Path] Ang the Tengu was not found")
		Return False
	EndIf
	If Not Leveler_TalkAndDialog($l_i_Npc, $DIALOG_TENGU_ACCEPT) Then Return False
	Local $l_h_Wait = TimerInit()
	While TimerDiff($l_h_Wait) < 4000
		If Leveler_HasQuest($QUEST_WARNING_TENGU) Then
			Ui_ActiveQuest($QUEST_WARNING_TENGU)
			Out("[Path] Warning the Tengu accepted at Ang")
			Return True
		EndIf
		Sleep(200)
	WEnd
	Leveler_MarkQuestDone($QUEST_WARNING_TENGU, True)
	Out("[Path] Ang has no Warning the Tengu accept. Treating as completed.")
	Return True
EndFunc

; First Soar talk updates #339 (0x815304) so the Afflicted spawn / complete is offered.
Func Leveler_UpdateTenguAtSoar()
	If Not Leveler_HasQuest($QUEST_WARNING_TENGU) Then Return True
	If Leveler_QuestReadyForReward($QUEST_WARNING_TENGU) Then Return True
	Out("[Path] Update Warning the Tengu at Soar Honorclaw (0x815304)")
	If Not Leveler_WalkKinyaTo($TENGU_SOAR_X, $TENGU_SOAR_Y, "Soar Honorclaw") Then Return False
	If Not Leveler_WaitOutOfCombat() Then Return False
	If Not Leveler_QuestLoop($QUEST_WARNING_TENGU, $TENGU_SOAR_X, $TENGU_SOAR_Y, $DIALOG_TENGU_STEP, "step", 0) Then
		Out("[Path] Soar update dialog did not apply. Continuing to the Afflicted.")
	EndIf
	Return True
EndFunc

; Reward #339 at Soar. Dialog 0x815307.
Func Leveler_HandInTenguAtSoar()
	Out("[Path] Hand in Warning the Tengu at Soar Honorclaw (0x815307)")
	Leveler_ShowTenguStepOnGui()
	If Not Leveler_WalkKinyaTo($TENGU_SOAR_X, $TENGU_SOAR_Y, "Soar Honorclaw") Then Return False
	If Not Leveler_WaitOutOfCombat() Then Return False
	If Not Leveler_HasQuest($QUEST_WARNING_TENGU) And Not Leveler_QuestReadyForReward($QUEST_WARNING_TENGU) Then
		If Leveler_WarningTheTenguDone() Then Return True
		Out("[Path] Warning the Tengu is not in the log. Need the accept at Ang first.")
		Return False
	EndIf
	If Not Leveler_ForceCompleteDialog($QUEST_WARNING_TENGU, $TENGU_SOAR_X, $TENGU_SOAR_Y, $DIALOG_TENGU_COMPLETE, 0, "Soar") Then Return False
	Return True
EndFunc

; If already at Soar, stay and hand in. Otherwise run Ran Musu -> Kinya -> Soar.
Func Leveler_RunRanMusuToTenguHandIn()
	Leveler_ShowTenguStepOnGui()
	If Not Leveler_WaitUntilMapReady() Then Return False

	If Map_GetMapID() = $MAP_KINYA And Agent_GetDistanceToXY($TENGU_SOAR_X, $TENGU_SOAR_Y) < 2500 Then
		Out("[Path] Already at Soar Honorclaw.")
		If Leveler_QuestReadyForReward($QUEST_WARNING_TENGU) Then
			If Not Leveler_HandInTenguAtSoar() Then Return False
		Else
			If Not Leveler_UpdateTenguAtSoar() Then Return False
			If Not Leveler_WalkKinyaTo($TENGU_AFFLICTED_X, $TENGU_AFFLICTED_Y, "Afflicted") Then Return False
			If Not Leveler_WaitOutOfCombat() Then Return False
			If Not Leveler_HandInTenguAtSoar() Then Return False
		EndIf
		If Leveler_HasQuest($QUEST_LOST_TREASURE) Or Leveler_QuestReadyForReward($QUEST_LOST_TREASURE) Then
			If Not Leveler_CompleteLostTreasureAtNem() Then Return False
		EndIf
		Return True
	EndIf

	If Leveler_ShouldResumeExplorable($QUEST_WARNING_TENGU) Then
		Out("[Path] Warning the Tengu is in the log and map " & Map_GetMapID() & " is not an outpost. Resuming from here.")
		If Map_GetMapID() = $MAP_KINYA Then
			If Not Leveler_CacheUtilityAIForMap($MAP_KINYA) Then Return False
			If Not Leveler_UpdateTenguAtSoar() Then Return False
			If Not Leveler_WalkKinyaTo($TENGU_AFFLICTED_X, $TENGU_AFFLICTED_Y, "Afflicted") Then Return False
			If Not Leveler_WaitOutOfCombat() Then Return False
			If Not Leveler_HandInTenguAtSoar() Then Return False
			Return True
		EndIf
	EndIf

	If Leveler_HasQuest($QUEST_LOST_TREASURE) Or Leveler_QuestReadyForReward($QUEST_LOST_TREASURE) Then
		If Not Leveler_CompleteLostTreasureAtNem() Then Return False
	EndIf

	Out("[Path] Running Warning the Tengu: Ran Musu Gardens to Soar Honorclaw")
	If Map_GetMapID() = $MAP_CHO_EXPLORABLE Then
		Out("[Path] Leaving Cho explorable for Ran Musu Gardens")
		If Not Leveler_Travel($MAP_RAN_MUSU) Then
			If Not Leveler_LeaveChoExplorableToRanMusu() Then Return False
		EndIf
	EndIf
	If Map_GetMapID() <> $MAP_RAN_MUSU Then
		If Not Leveler_Travel($MAP_RAN_MUSU) Then Return False
	EndIf
	If Not Leveler_WaitUntilMapReady() Then Return False

	Leveler_SetPacifist()
	If Not Leveler_AcceptTenguAtAng() Then Return False
	If Not Leveler_HasQuest($QUEST_WARNING_TENGU) Then Return True
	Leveler_PrepareForBattle()
	Out("[Path] Leave Ran Musu for Kinya Province")
	If Not Leveler_LeaveRanMusuForKinya() Then Return False
	If Not Leveler_EquipTrainerSkills(False) Then Return False
	Sleep(1500)
	If Not Leveler_CacheUtilityAIForMap($MAP_KINYA) Then Return False

	If Not Leveler_UpdateTenguAtSoar() Then Return False
	If Not Leveler_WalkKinyaTo($TENGU_AFFLICTED_X, $TENGU_AFFLICTED_Y, "Afflicted") Then Return False
	If Not Leveler_WaitOutOfCombat() Then Return False
	If Not Leveler_HandInTenguAtSoar() Then Return False
	Return True
EndFunc

; Run Lost Treasure: pickup, escort, and 0x815A07 hand-in at Raitahn Nem.
Func Leveler_Step_LostTreasure()
	Leveler_ShowLostTreasureStepOnGui()
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Not Leveler_WaitUntilMapReady() Then Return False
	If Leveler_NearLostTreasureHandIn() And Leveler_QuestNeedsHandIn($QUEST_LOST_TREASURE) Then
		Out("[Step] Already at Raitahn Nem's final location. Skipping the escort and handing in with 0x815A07.")
		Return Leveler_HandInLostTreasureAtNem()
	EndIf
	If Leveler_LostTreasureAlreadyDone() Then
		Leveler_MarkQuestDone($QUEST_LOST_TREASURE, True)
		Out("[Step] Lost Treasure already completed. Moving on.")
		Return True
	EndIf
	If Not Leveler_QuestNeedsHandIn($QUEST_LOST_TREASURE) Then
		If Not Leveler_PickupLostTreasure() Then Return False
		If Not Leveler_QuestNeedsHandIn($QUEST_LOST_TREASURE) Then
			Leveler_MarkQuestDone($QUEST_LOST_TREASURE, True)
			Out("[Step] Lost Treasure accept is not available. Moving on.")
			Return True
		EndIf
	EndIf
	If Not Leveler_QuestNeedsHandIn($QUEST_LOST_TREASURE) Then Return False
	Return Leveler_CompleteLostTreasureAtNem()
EndFunc

; Run Warning the Tengu from Ran Musu through Kinya to Soar.
Func Leveler_Step_WarningTheTengu()
	$g_s_CurrentHeader = "Quest: Warning the Tengu"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Leveler_WarningTheTenguDone() Then
		Leveler_MarkQuestDone($QUEST_WARNING_TENGU)
		Out("[Step] Warning the Tengu already completed. Skipping to The Threat Grows.")
		Return True
	EndIf
	Return Leveler_RunRanMusuToTenguHandIn()
EndFunc

; Accept, complete, and chain Threat Grows into Journey of the Master.
Func Leveler_Step_TheThreatGrows()
	$g_s_CurrentHeader = "Quest: The Threat Grows"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Not Leveler_QuestNeedsHandIn($QUEST_THREAT_GROWS) And (Leveler_HasQuest($QUEST_JOURNEY_MASTER) Or Leveler_QuestNeedsHandIn($QUEST_JOURNEY_MASTER) Or Leveler_QuestNeedsHandIn($QUEST_ROAD_LESS)) Then
		Leveler_MarkQuestDone($QUEST_THREAT_GROWS)
		Out("[Step] The Threat Grows already handed in. Continuing to The Road Less Traveled.")
		Return True
	EndIf
	If Leveler_IsQuestDone($QUEST_THREAT_GROWS) And (Leveler_IsQuestDone($QUEST_JOURNEY_MASTER) Or Leveler_HasQuest($QUEST_JOURNEY_MASTER)) Then
		Out("[Step] The Threat Grows already completed")
		Return True
	EndIf

	Local $l_b_Resume = Leveler_ShouldResumeExplorable($QUEST_THREAT_GROWS) Or Leveler_ShouldResumeExplorable($QUEST_JOURNEY_MASTER)
	If $l_b_Resume Then
		Out("[Step] The Threat Grows is in the log and map " & Map_GetMapID() & " is not an outpost. Resuming from here.")
	EndIf

	If Not $l_b_Resume And Not Leveler_HasQuest($QUEST_THREAT_GROWS) And Not Leveler_HasQuest($QUEST_JOURNEY_MASTER) Then
		If Map_GetMapID() <> $MAP_KINYA Then
			If Not Leveler_Travel($MAP_RAN_MUSU) Then Return False
			Leveler_PrepareForBattle()
			If Not Leveler_LeaveRanMusuForKinya() Then Return False
		EndIf
		If Map_GetMapID() = $MAP_KINYA And Agent_GetDistanceToXY($TENGU_SOAR_X, $TENGU_SOAR_Y) >= 500 Then
			If Not Leveler_WalkKinyaTo($TENGU_SOAR_X, $TENGU_SOAR_Y, "Soar Honorclaw") Then Return False
		EndIf
		If Not Leveler_QuestLoop($QUEST_THREAT_GROWS, $TENGU_SOAR_X, $TENGU_SOAR_Y, $DIALOG_THREAT_ACCEPT, "accept") Then Return False
	EndIf

	Local $l_i_Map = Map_GetMapID()
	If $l_i_Map = $MAP_PANJIANG Then
		Out("[Step] Already in Panjiang Peninsula. Going to Sister Tai.")
	ElseIf $l_i_Map = $MAP_TSUMEI Then
		If Not Leveler_LeaveTsumeiForPanjiang() Then Return False
	ElseIf $l_i_Map = $MAP_SUNQUA_VALE Then
		Out("[Step] Resuming in Sunqua Vale. Continuing to Tsumei Village.")
		If Not Leveler_WalkSunquaToTsumei() Then Return False
		If Not Leveler_LeaveTsumeiForPanjiang() Then Return False
	ElseIf $l_i_Map = $MAP_KINYA Then
		Out("[Step] The Threat Grows is in the log in Kinya. Continuing to Tsumei via Shing Jea.")
		If Not Leveler_Travel($MAP_SHING_JEA) Then Return False
		Leveler_PrepareForBattle()
		If Not Leveler_LeaveShingForSunqua(True) Then Return False
		If Not Leveler_WalkSunquaToTsumei() Then Return False
		If Not Leveler_LeaveTsumeiForPanjiang() Then Return False
	ElseIf $l_b_Resume Then
		Out("[Step] Staying on explorable map " & $l_i_Map & " to finish The Threat Grows")
	Else
		If Not Leveler_Travel($MAP_SHING_JEA) Then Return False
		Leveler_PrepareForBattle()
		If Not Leveler_LeaveShingForSunqua(True) Then Return False
		If Not Leveler_WalkSunquaToTsumei() Then Return False
		If Not Leveler_LeaveTsumeiForPanjiang() Then Return False
	EndIf

	If Map_GetMapID() = $MAP_PANJIANG Then
		If Not Leveler_WalkRouteTo($g_af_PanjiangTaiRoute, 10077.84, 8047.69, True, "Sister Tai") Then Return False
	ElseIf Not Leveler_MoveTo(10077.84, 8047.69, True) Then
		Return False
	EndIf
	If Not Leveler_WaitUntilModelHasQuest($MODEL_SISTER_TAI) Then Return False
	Leveler_SetPacifist()
	If Not Leveler_QuestLoop($QUEST_THREAT_GROWS, 0, 0, $DIALOG_THREAT_COMPLETE, "complete", $MODEL_SISTER_TAI) Then Return False
	If Not Leveler_QuestLoop($QUEST_JOURNEY_MASTER, 0, 0, $DIALOG_JOURNEY_ACCEPT, "accept", $MODEL_SISTER_TAI) Then Return False
	Out("[Step] The Threat Grows complete. Accepted Journey of the Master.")
	Return True
EndFunc

; Guard Tsukaro at the Linnok gate. The Road Less Traveled (0x815604),
; "We have been trained well..." (0x800008), "Let's Go!" (0x800009), then "Yes." (0x80000B).
; QuestLoop skips this when #342 is already IsCompleted. Send the IDs after arriving and stopping.
Func Leveler_TalkToGuardTsukaro()
	If Map_GetMapID() = $MAP_SAOSHANG Then Return True
	Leveler_SetPacifist()
	If Leveler_HasQuest($QUEST_ROAD_LESS) Then Ui_ActiveQuest($QUEST_ROAD_LESS)
	Out("[Step] Walking to Guard Tsukaro at " & Round($TSUKARO_LINNOK_X) & ", " & Round($TSUKARO_LINNOK_Y))
	Leveler_MoveTo($TSUKARO_LINNOK_X, $TSUKARO_LINNOK_Y, False)
	If Map_GetMapID() = $MAP_SAOSHANG Then Return True

	Local $l_i_Attempt
	For $l_i_Attempt = 1 To 5
		If $g_b_LevelerPaused Then Return False
		If Map_GetMapID() = $MAP_SAOSHANG Then Return True
		If Map_GetMapID() <> $MAP_LINNOK And Map_GetMapID() <> $MAP_SHING_JEA Then
			Out("[Step] Left Linnok after Tsukaro, map " & Map_GetMapID())
			Return Map_WaitMapLoading($MAP_SAOSHANG)
		EndIf

		Local $l_i_Npc = Leveler_GetTsukaro()
		If $l_i_Npc = 0 Then
			Out("[Step] Guard Tsukaro not found, attempt " & $l_i_Attempt)
			Leveler_MoveTo($TSUKARO_LINNOK_X, $TSUKARO_LINNOK_Y, False)
			Sleep(400)
			ContinueLoop
		EndIf

		If Agent_GetDistance($l_i_Npc) >= 150 Then
			Local $l_h_Reach = TimerInit()
			While TimerDiff($l_h_Reach) < 5000 And Agent_GetDistance($l_i_Npc) >= 150
				If $g_b_LevelerPaused Then Return False
				Map_Move(Agent_GetAgentInfo($l_i_Npc, "X"), Agent_GetAgentInfo($l_i_Npc, "Y"), 10)
				Sleep(150)
			WEnd
		EndIf
		Agent_CancelAction()
		Sleep(400)

		Out("[Step] Guard Tsukaro: 0x815604, 0x800008, Let's Go! 0x800009, Yes. 0x80000B")
		Agent_ChangeTarget($l_i_Npc)
		Sleep(150)
		Agent_GoNPC($l_i_Npc)
		Sleep(1000)
		Ui_Dialog($DIALOG_ROAD_TSUKARO_TALK)
		Sleep(350)
		Ui_Dialog($DIALOG_ROAD_TSUKARO_GO)
		Sleep(350)
		Ui_Dialog($DIALOG_ROAD_TSUKARO_LETS_GO)
		Sleep(350)
		Ui_Dialog($DIALOG_ROAD_TSUKARO_YES)

		Local $l_h_Wait = TimerInit()
		While TimerDiff($l_h_Wait) < 20000
			If Map_GetMapID() = $MAP_SAOSHANG Then Return True
			If Map_GetInstanceInfo("IsLoading") Then Return Map_WaitMapLoading($MAP_SAOSHANG)
			If Leveler_SkipCinematic() Then
				Sleep(200)
				ContinueLoop
			EndIf
			Sleep(200)
		WEnd
		If Map_GetMapID() = $MAP_SAOSHANG Then Return True
	Next

	If Map_GetMapID() = $MAP_SAOSHANG Then Return True
	Out("[Step] Waiting for Saoshang Trail after Tsukaro dialogs")
	Return Map_WaitMapLoading($MAP_SAOSHANG)
EndFunc

; Run Road Less Traveled through Linnok / Tsukaro and hand in at Seitung.
Func Leveler_Step_TheRoadLessTraveled()
	$g_s_CurrentHeader = "Quest: The Road Less Traveled"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Leveler_RoadLessTraveledDone() Then
		Out("[Step] The Road Less Traveled already handed in at Seitung Harbor")
		Return True
	EndIf
	; Journey of the Master (#341) hands in at Togo in Linnok, then pick up The Road Less Traveled (#342).
	; Henchmen can only be added in town. Form the party in Shing Jea, walk into Linnok with it, then Tsukaro.
	If Map_GetMapID() <> $MAP_SAOSHANG And Map_GetMapID() <> $MAP_SEITUNG Then
		If Map_GetMapID() <> $MAP_SHING_JEA Or Not Map_GetInstanceInfo("IsOutpost") Then
			Out("[Step] Traveling to Shing Jea Monastery to form a party")
			If Not Leveler_Travel($MAP_SHING_JEA) Then Return False
		EndIf
		If Not Map_GetInstanceInfo("IsOutpost") Then Return False
		Out("[Step] Forming the party in Shing Jea, then entering Linnok Courtyard")
		Ui_SetDifficulty(False)
		Local $l_ai_Hench = Leveler_FormingPartyHenchIDs()
		Leveler_AddHenchmanList($l_ai_Hench)
		Out("[Step] Walking to Linnok Courtyard with the party")
		If Not Leveler_MoveAndExit(-3480, 9460, $MAP_LINNOK, False) Then Return False
	EndIf

	If Map_GetMapID() = $MAP_LINNOK Then
		Local $l_i_Togo = Leveler_TogoModel()
		If Leveler_HasQuest($QUEST_JOURNEY_MASTER) Then
			Out("[Step] Handing in Journey of the Master at Master Togo")
			If Not Leveler_QuestLoop($QUEST_JOURNEY_MASTER, -92, 9217, $DIALOG_JOURNEY_COMPLETE, "complete", $l_i_Togo) Then Return False
		Else
			Out("[Step] Journey of the Master is already handed in")
		EndIf
		If Not Leveler_HasQuest($QUEST_ROAD_LESS) Then
			Out("[Step] Picking up The Road Less Traveled from Master Togo")
			If Not Leveler_QuestLoop($QUEST_ROAD_LESS, -92, 9217, $DIALOG_ROAD_ACCEPT, "accept", $l_i_Togo) Then Return False
		Else
			Out("[Step] The Road Less Traveled is already in the log")
		EndIf
		Out("[Step] Speaking to Guard Tsukaro to enter Saoshang Trail")
		If Not Leveler_TalkToGuardTsukaro() Then Return False
		If Map_GetMapID() <> $MAP_SAOSHANG Then
			If Not Map_WaitMapLoading($MAP_SAOSHANG) Then Return False
		EndIf
	EndIf

	If Map_GetMapID() = $MAP_SAOSHANG Then
		If Not Leveler_WaitUntilMapReady() Then Return False
		Out("[Step] Saoshang Trail. Caching UtilityAI, then fighting to Seitung Harbor.")
		If Not Leveler_CacheUtilityAIForMap($MAP_SAOSHANG) Then Return False
		If Not Leveler_QuestLoop($QUEST_ROAD_LESS, 1254, 10875, $DIALOG_ROAD_STEP2, "step") Then Return False
		If Not Leveler_WalkRouteTo($g_af_SaoshangRoute, 16600, 13150, True, "Seitung gate") Then Return False
		If Not Leveler_MoveAndExit(16600, 13150, $MAP_SEITUNG, True) Then Return False
	EndIf

	If Map_GetMapID() <> $MAP_SEITUNG Then
		If Not Leveler_Travel($MAP_SEITUNG) Then Return False
	EndIf
	Leveler_SetPacifist()
	If Not Leveler_LeaveSeitungSpawn() Then Return False
	Leveler_MoveTo(16852, 12812, False)
	If Leveler_HasQuest($QUEST_ROAD_LESS) Or Leveler_QuestReadyForReward($QUEST_ROAD_LESS) Then
		Out("[Step] Handing in The Road Less Traveled to Brother Pe Wan")
		If Not Leveler_QuestFromNamedNpc($QUEST_ROAD_LESS, "Pe Wan", $DIALOG_ROAD_COMPLETE, "complete") Then Return False
	EndIf
	If Leveler_QuestNeedsHandIn($QUEST_ROAD_LESS) Or Leveler_HasQuest($QUEST_JOURNEY_MASTER) Then
		Out("[Step] The Road Less Traveled is not handed in yet")
		Return False
	EndIf
	Leveler_MarkQuestDone($QUEST_ROAD_LESS)
	Out("[Step] The Road Less Traveled complete. Arrived in Seitung Harbor.")
	Return True
EndFunc

; Buy mats and craft Seitung Harbor armor.
Func Leveler_Step_CraftSeitungArmor()
	$g_s_CurrentHeader = "Craft Seitung Armor"
	Out("=== " & $g_s_CurrentHeader & " ===")
	Local $l_ai_Pieces = Leveler_GetSeitungPieces()
	Out("[Craft] Profession " & Leveler_PrimaryProfession() & "  Gold " & Item_GetInventoryInfo("GoldCharacter") & "  First piece " & $l_ai_Pieces[0][0])
	If Leveler_ArmorSetEquipped($l_ai_Pieces) Then
		Out("[Step] Seitung armor is already equipped")
		Return True
	EndIf
	If Leveler_ArmorSetOwned($l_ai_Pieces) Then
		Out("[Step] Seitung armor already crafted. Equipping it.")
		Return Leveler_EquipArmorPieces($l_ai_Pieces)
	EndIf

	; Buy Seitung mats at the Shing Jea common-material trader, then craft in Seitung.
	If Not Leveler_SeitungMaterialsReady() Then
		If Not Leveler_Travel($MAP_SHING_JEA) Then Return False
		Leveler_SetPacifist()
		Item_WithdrawGold(15000)
		Sleep(400)
		Out("[Craft] Gold after withdraw: " & Item_GetInventoryInfo("GoldCharacter"))
		If Not Leveler_MoveTo(-10896.94, 10807.54, False) Then Return False
		If Not Leveler_InteractNpcAt(-10614.00, 10996.00, False) Then Return False
		Sleep(800)
		If Not Leveler_BuySeitungMaterials() Then Return False
		If Not Leveler_SeitungMaterialsReady() Then
			Out("[Craft] Materials still short after buying. Staying in Shing Jea.")
			Return False
		EndIf
	Else
		Out("[Craft] Seitung materials already in inventory")
	EndIf

	If Not Leveler_Travel($MAP_SEITUNG) Then Return False
	Leveler_SetPacifist()
	If Not Leveler_LeaveSeitungSpawn() Then Return False
	If Not Leveler_OpenSeitungCrafter($l_ai_Pieces[0][0]) Then Return False
	Local $l_b_Crafted = Leveler_CraftSeitungArmor()
	Leveler_LeaveSeitungCrafter()
	If Not $l_b_Crafted Then Return False
	If Not Leveler_ArmorSetEquipped($l_ai_Pieces) Then
		Out("[Step] Seitung armor was not equipped after crafting")
		Return False
	EndIf
	Return True
EndFunc

; Walk a short straight stretch on the current plane. True on arrival.
Func Leveler_StraightTo($a_f_X, $a_f_Y, $a_f_Range = 100, $a_i_Timeout = 6000)
	If Leveler_IsOutpost() Then
		If $a_i_Timeout < 25000 Then $a_i_Timeout = 25000
		$g_i_OutpostUnstickTries = 0
		Leveler_OutpostStuckReset()
	EndIf
	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < $a_i_Timeout
		If $g_b_LevelerPaused Then Return False
		If Agent_GetDistanceToXY($a_f_X, $a_f_Y) < $a_f_Range Then Return True
		; A district change respawns the character, so this short hop is left for the caller to retry.
		If Leveler_OutpostUnstickIfNeeded() Then Return False
		Map_MoveLayer($a_f_X, $a_f_Y, Agent_GetAgentInfo(-2, "Plane"))
		Sleep(200)
	WEnd
	Return Agent_GetDistanceToXY($a_f_X, $a_f_Y) < $a_f_Range
EndFunc

; Open the Seitung crafter from the front. Walking onto the crafter's own tile wedges the character behind them.
Func Leveler_OpenSeitungCrafter($a_i_Model)
	Local $l_i_Attempt
	For $l_i_Attempt = 1 To 3
		If $g_b_LevelerPaused Then Return False
		Local $l_b_Behind = Agent_GetAgentInfo(-2, "X") > $SEITUNG_CRAFTER_FRONT_X + 100 And Agent_GetDistanceToXY($SEITUNG_CRAFTER_X, $SEITUNG_CRAFTER_Y) < 800
		If $l_i_Attempt > 1 Or $l_b_Behind Then
			Out("[Craft] Resetting position in Seitung Harbor before the crafter")
			Agent_CancelAction()
			If Not Leveler_Travel($MAP_SEITUNG, True) Then Return False
			If Not Leveler_WaitUntilMapReady() Then Return False
		EndIf

		If Not Leveler_MoveTo($SEITUNG_CRAFTER_APPROACH_X, $SEITUNG_CRAFTER_APPROACH_Y, False) Then ContinueLoop
		Leveler_StraightTo($SEITUNG_CRAFTER_FRONT_X, $SEITUNG_CRAFTER_FRONT_Y)
		Agent_CancelAction()
		Sleep(300)

		Local $l_i_Npc = Leveler_GetNearestNPCAt($SEITUNG_CRAFTER_X, $SEITUNG_CRAFTER_Y, 300)
		If $l_i_Npc = 0 Then $l_i_Npc = Leveler_ResolveTalkNpc($SEITUNG_CRAFTER_X, $SEITUNG_CRAFTER_Y)
		If $l_i_Npc = 0 Then
			Out("[Craft] Seitung crafter not found")
			ContinueLoop
		EndIf
		Out("[Craft] Talking to Seitung crafter " & Agent_GetAgentInfo($l_i_Npc, "Name"))
		Agent_ChangeTarget($l_i_Npc)
		Sleep(150)
		Agent_GoNPC($l_i_Npc)
		Local $l_h_Reach = TimerInit()
		While TimerDiff($l_h_Reach) < 5000 And Agent_GetDistance($l_i_Npc) >= $LEVELER_ARRIVE_RANGE
			If $g_b_LevelerPaused Then Return False
			Sleep(100)
		WEnd
		Sleep(800)
		If Agent_GetDistance($l_i_Npc) < 300 And Leveler_WaitForCrafterOffer($a_i_Model, 5000) Then Return True
	Next
	Return False
EndFunc

; Back away from the Seitung crafter to the open ground west of them.
Func Leveler_LeaveSeitungCrafter()
	If $g_b_LevelerPaused Or Map_GetMapID() <> $MAP_SEITUNG Then Return
	Agent_CancelAction()
	Sleep(300)
	If Leveler_StraightTo($SEITUNG_CRAFTER_FRONT_X, $SEITUNG_CRAFTER_FRONT_Y, 120, 4000) Then
		If Leveler_StraightTo($SEITUNG_CRAFTER_APPROACH_X, $SEITUNG_CRAFTER_APPROACH_Y, 150, 5000) Then Return
	EndIf
	If $g_b_LevelerPaused Then Return
	Out("[Craft] Stuck beside the Seitung crafter. Resetting position in Seitung Harbor.")
	Leveler_Travel($MAP_SEITUNG, True)
	Leveler_WaitUntilMapReady()
EndFunc

; Destroy leftover monastery armor after Seitung is equipped.
Func Leveler_Step_DestroyMonastery()
	$g_s_CurrentHeader = "Destroy Monastery Armor"
	Out("=== " & $g_s_CurrentHeader & " ===")
	Return Leveler_DestroyMonasteryArmor()
EndFunc

; Walk the fixed Jaya Bluffs route into Haiju Lagoon.
; The shortest mesh path hugs the walls of the narrow passes, and one long walk times out while fighting.
; Seitung Harbor's gate XY is 16777, 17540. Left stale on Jaya Bluffs, that point is nearest 23100, 1550,
; so the walk starts at the Haiju end and never follows the route from the entrance.
Func Leveler_JayaToHaiju()
	If Not Leveler_WaitForLivePosition() Then Return False
	Leveler_PrepareCombatAI()
	$g_b_LevelerPathCombat = True
	; Looking For Trouble ends at Sizhou Hall. The nearest Haiju-road point is then the
	; Seitung entrance, and a shortest mesh walk back cuts the passes.
	Local $l_i_HaijuNear = Leveler_NearestRoutePoint($g_af_JayaRoute)
	Local $l_f_HaijuDist = Agent_GetDistanceToXY($g_af_JayaRoute[$l_i_HaijuNear][0], $g_af_JayaRoute[$l_i_HaijuNear][1])
	If $l_f_HaijuDist > 1500 Then
		Local $l_i_SizhouNear = Leveler_NearestRoutePoint($g_af_JayaSizhouRoute)
		Local $l_f_SizhouDist = Agent_GetDistanceToXY($g_af_JayaSizhouRoute[$l_i_SizhouNear][0], $g_af_JayaSizhouRoute[$l_i_SizhouNear][1])
		If $l_f_SizhouDist + 400 < $l_f_HaijuDist Then
			Out("[Path] Walking the Jaya Bluffs road back from Sizhou Hall")
			If Not Leveler_WalkRouteTo($g_af_JayaSizhouRoute, $g_af_JayaRoute[0][0], $g_af_JayaRoute[0][1], True, "Jaya Bluffs road") Then
				If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
				If Map_GetMapID() <> $MAP_JAYA Then Return Map_GetMapID() = $MAP_HAIJU
				If Agent_GetDistanceToXY($g_af_JayaRoute[0][0], $g_af_JayaRoute[0][1]) > 1500 Then Return False
			EndIf
		EndIf
	EndIf
	Local $l_i_Count = UBound($g_af_JayaRoute)
	Local $l_i_Index = Leveler_NearestRoutePoint($g_af_JayaRoute)
	Local $l_i_Fails = 0
	Local $l_i_Fights = 0
	Local $l_i_Furthest = $l_i_Index
	Local $l_h_Leg = TimerInit()
	Local $l_h_Stuck = TimerInit()
	Local $l_f_StuckX = Agent_GetAgentInfo(-2, "X")
	Local $l_f_StuckY = Agent_GetAgentInfo(-2, "Y")

	If Agent_GetDistanceToXY($g_af_JayaRoute[$l_i_Index][0], $g_af_JayaRoute[$l_i_Index][1]) > 1000 Then
		Leveler_MoveTo($g_af_JayaRoute[$l_i_Index][0], $g_af_JayaRoute[$l_i_Index][1], True)
		$l_h_Leg = TimerInit()
	EndIf

	While $l_i_Index < $l_i_Count
		If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
		If Map_GetMapID() <> $MAP_JAYA Or Map_GetInstanceInfo("IsLoading") Then ExitLoop
		Leveler_RememberLivePosition()
		If Agent_GetAgentInfo(-2, "IsDead") Then
			Sleep(500)
			$l_h_Leg = TimerInit()
			$l_h_Stuck = TimerInit()
			ContinueLoop
		EndIf

		If $l_i_Fights < 6 And Leveler_InDanger($LEVELER_AGGRO) Then
			Local $l_h_Fight = TimerInit()
			Leveler_PathCombat()
			If Map_GetMapID() <> $MAP_JAYA Then ExitLoop
			; A fight that did nothing falls through and keeps walking.
			If TimerDiff($l_h_Fight) >= 300 Then
				$l_i_Fights += 1
				Leveler_LootNearby(0, 1800, 7000)
				If Map_GetMapID() <> $MAP_JAYA Then ExitLoop
				; Rejoin the route where the fight left the character.
				$l_i_Index = Leveler_NearestRoutePoint($g_af_JayaRoute)
				If Agent_GetDistanceToXY($g_af_JayaRoute[$l_i_Index][0], $g_af_JayaRoute[$l_i_Index][1]) > 500 Then
					Leveler_MoveTo($g_af_JayaRoute[$l_i_Index][0], $g_af_JayaRoute[$l_i_Index][1], True)
				EndIf
				$l_h_Leg = TimerInit()
				$l_h_Stuck = TimerInit()
				$l_f_StuckX = Agent_GetAgentInfo(-2, "X")
				$l_f_StuckY = Agent_GetAgentInfo(-2, "Y")
				ContinueLoop
			EndIf
		EndIf

		Local $l_f_X = $g_af_JayaRoute[$l_i_Index][0]
		Local $l_f_Y = $g_af_JayaRoute[$l_i_Index][1]
		If Agent_GetDistanceToXY($l_f_X, $l_f_Y) < 90 Then
			$l_i_Index += 1
			$l_i_Fails = 0
			If $l_i_Index > $l_i_Furthest Then
				$l_i_Furthest = $l_i_Index
				$l_i_Fights = 0
			EndIf
			$l_h_Leg = TimerInit()
			ContinueLoop
		EndIf

		Local $l_b_Stuck = TimerDiff($l_h_Leg) > 20000
		If TimerDiff($l_h_Stuck) > 2500 Then
			Local $l_f_MyX = Agent_GetAgentInfo(-2, "X")
			Local $l_f_MyY = Agent_GetAgentInfo(-2, "Y")
			If Sqrt(($l_f_MyX - $l_f_StuckX) ^ 2 + ($l_f_MyY - $l_f_StuckY) ^ 2) < 60 Then $l_b_Stuck = True
			$l_f_StuckX = $l_f_MyX
			$l_f_StuckY = $l_f_MyY
			$l_h_Stuck = TimerInit()
		EndIf
		If $l_b_Stuck Then
			$l_i_Fails += 1
			Out("[Path] Stuck on the Jaya Bluffs route before " & $l_f_X & ", " & $l_f_Y)
			If $l_i_Fails > 3 Then ExitLoop
			If $l_i_Fails = 1 Then
				Leveler_MoveTo($l_f_X, $l_f_Y, True)
			ElseIf $l_i_Index + 1 < $l_i_Count Then
				$l_i_Index += 1
				Leveler_MoveTo($g_af_JayaRoute[$l_i_Index][0], $g_af_JayaRoute[$l_i_Index][1], True)
			EndIf
			$l_h_Leg = TimerInit()
			$l_h_Stuck = TimerInit()
			$l_f_StuckX = Agent_GetAgentInfo(-2, "X")
			$l_f_StuckY = Agent_GetAgentInfo(-2, "Y")
			ContinueLoop
		EndIf

		; A long click cuts the corner of a narrow pass. Step along the line on the plane we are on.
		Local $l_f_GoX = $l_f_X
		Local $l_f_GoY = $l_f_Y
		Local $l_f_FromX = Agent_GetAgentInfo(-2, "X")
		Local $l_f_FromY = Agent_GetAgentInfo(-2, "Y")
		Local $l_f_Hop = Sqrt(($l_f_X - $l_f_FromX) ^ 2 + ($l_f_Y - $l_f_FromY) ^ 2)
		If $l_f_Hop > 240 Then
			$l_f_GoX = $l_f_FromX + ($l_f_X - $l_f_FromX) / $l_f_Hop * 240
			$l_f_GoY = $l_f_FromY + ($l_f_Y - $l_f_FromY) / $l_f_Hop * 240
		EndIf
		Map_MoveLayer($l_f_GoX, $l_f_GoY, Agent_GetAgentInfo(-2, "Plane"))
		Sleep(50)
	WEnd

	If Map_GetMapID() = $MAP_HAIJU Or Map_GetInstanceInfo("IsLoading") Then
		If Not Map_WaitMapLoading($MAP_HAIJU) Then Return False
		Return Leveler_WaitUntilMapReady()
	EndIf
	If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
	Out("[Path] Jaya Bluffs route ended on map " & Map_GetMapID() & ". Trying the pathfinder.")
	Return Leveler_PathToExit($JAYA_HAIJU_X, $JAYA_HAIJU_Y, $MAP_HAIJU, True)
EndFunc

; True once this primary quest has been handed in. A quest still in the log is not done.
; A later quest in the Zen gate chain means the earlier one was already handed in.
Func Leveler_PrimaryQuestHandedIn($a_i_QuestID)
	If Leveler_QuestNeedsHandIn($a_i_QuestID) Then Return False
	If Leveler_QuestFinished($a_i_QuestID) Then Return True
	If $a_i_QuestID = $QUEST_LOOKING_TROUBLE Then
		If Leveler_HasQuest($QUEST_TO_RESCUE) Or Leveler_QuestReadyForReward($QUEST_TO_RESCUE) Or Leveler_QuestFinished($QUEST_TO_RESCUE) Then Return True
		If Leveler_HasQuest($QUEST_TO_ZEN) Or Leveler_QuestReadyForReward($QUEST_TO_ZEN) Or Leveler_QuestFinished($QUEST_TO_ZEN) Then Return True
		If Map_IsMapUnlocked($MAP_ZEN_OP) Then Return True
	EndIf
	If $a_i_QuestID = $QUEST_TO_RESCUE Then
		If Leveler_HasQuest($QUEST_TO_ZEN) Or Leveler_QuestReadyForReward($QUEST_TO_ZEN) Or Leveler_QuestFinished($QUEST_TO_ZEN) Then Return True
		If Map_IsMapUnlocked($MAP_ZEN_OP) Then Return True
	EndIf
	If $a_i_QuestID = $QUEST_TO_ZEN And Map_IsMapUnlocked($MAP_ZEN_OP) Then Return True
	Return False
EndFunc

; False when walking by the road is a detour: both ends are nearest the same road point, or
; joining the road from here, or leaving it at the far end, is longer than going straight.
Func Leveler_RoadHelps(Const ByRef $a_af_Route, $a_f_X, $a_f_Y)
	Local $l_i_Here = Leveler_NearestRoutePoint($a_af_Route)
	If $l_i_Here = Leveler_NearestRouteIndexXY($a_af_Route, $a_f_X, $a_f_Y) Then Return False
	Local $l_f_Direct = Agent_GetDistanceToXY($a_f_X, $a_f_Y)
	If Agent_GetDistanceToXY($a_af_Route[$l_i_Here][0], $a_af_Route[$l_i_Here][1]) >= $l_f_Direct Then Return False
	Return Leveler_RouteDistanceToXY($a_af_Route, $a_f_X, $a_f_Y) < $l_f_Direct
EndFunc

; Quest markers on Jaya Bluffs and Haiju Lagoon sit off a straight walk.
; Follow the road toward the marker. Other maps walk the marker coordinate, then the mesh if that stalls.
Func Leveler_WalkQuestMarker($a_f_X, $a_f_Y)
	If Not Leveler_MapXYOk($a_f_X, $a_f_Y) Then Return False
	Local $l_i_Map = Map_GetMapID()
	If $l_i_Map = $MAP_JAYA Then
		If Not Leveler_RoadHelps($g_af_JayaSizhouRoute, $a_f_X, $a_f_Y) Then Return Leveler_MoveTo($a_f_X, $a_f_Y, True)
		If Leveler_WalkRouteTo($g_af_JayaSizhouRoute, $a_f_X, $a_f_Y, True, "Sizhou Hall road") Then Return True
		If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
		If Map_GetMapID() <> $MAP_JAYA Then Return True
		Return Leveler_MoveTo($a_f_X, $a_f_Y, True)
	ElseIf $l_i_Map = $MAP_HAIJU Then
		If Leveler_WalkRouteTo($g_af_HaijuRoute, $a_f_X, $a_f_Y, True, "Haiju Lagoon road") Then Return True
		If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
		If Map_GetMapID() <> $MAP_HAIJU Then Return True
		; The marker can sit in Linkei Township, off the road and across a mesh gap.
		If Leveler_HaijuInLinkei($a_f_X, $a_f_Y) Then Return Leveler_WalkHaijuLinkeiTo($a_f_X, $a_f_Y, True)
		Return Leveler_MoveTo($a_f_X, $a_f_Y, True)
	EndIf
	Return Leveler_MoveTo($a_f_X, $a_f_Y, True)
EndFunc

; After Linkei is defended the compass marker is often FLT_MAX. Stay with Su instead of walking the road backward.
Func Leveler_RescueAfterMarkerGone()
	Local $l_i_Su = Leveler_FindNamedNpc("Su")
	If $l_i_Su <> 0 Then
		Local $l_f_SuX = Agent_GetAgentInfo($l_i_Su, "X")
		Local $l_f_SuY = Agent_GetAgentInfo($l_i_Su, "Y")
		If Agent_GetDistanceToXY($l_f_SuX, $l_f_SuY) > 250 Then
			If Map_GetMapID() = $MAP_HAIJU And Leveler_HaijuInLinkei() Then
				Leveler_WalkHaijuLinkeiTo($l_f_SuX, $l_f_SuY, True)
			Else
				Leveler_MoveTo($l_f_SuX, $l_f_SuY, True)
			EndIf
		EndIf
		Return True
	EndIf
	If Map_GetMapID() = $MAP_HAIJU And Not Leveler_HaijuInLinkei() Then
		Out("[Step] To the Rescue has no marker. Walking back to Linkei Township.")
		Leveler_WalkRouteTo($g_af_HaijuRoute, $g_af_HaijuLinkeiSpur[0][0], $g_af_HaijuLinkeiSpur[0][1], True, "Haiju Lagoon road")
		If Map_GetMapID() = $MAP_HAIJU Then
			Leveler_WalkHaijuLinkeiTo($g_af_HaijuLinkeiSpur[UBound($g_af_HaijuLinkeiSpur) - 1][0], $g_af_HaijuLinkeiSpur[UBound($g_af_HaijuLinkeiSpur) - 1][1], True)
		EndIf
	EndIf
	Return Leveler_FindNamedNpc("Su") <> 0
EndFunc

; Walk the compass marker and fight until the reward is ready.
; The quest moves its marker at each stage, so the limit is per marker, with a cap on the whole quest.
Func Leveler_FinishMarkedQuest($a_i_QuestID, $a_s_Name)
	If Leveler_QuestReadyForReward($a_i_QuestID) Then Return True
	If Not Leveler_HasQuest($a_i_QuestID) Then Return False
	Out("[Step] " & $a_s_Name & ": following the quest marker")
	Ui_ActiveQuest($a_i_QuestID)
	Quest_RequestInfos($a_i_QuestID)
	$g_b_LevelerPathCombat = True
	Local $l_h_Total = TimerInit()
	Local $l_h_Timer = TimerInit()
	Local $l_i_Misses = 0
	Local $l_f_LastX = 0
	Local $l_f_LastY = 0
	While TimerDiff($l_h_Timer) < 600000 And TimerDiff($l_h_Total) < 2400000
		If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
		If Leveler_QuestReadyForReward($a_i_QuestID) Then Return True
		If Not Leveler_HasQuest($a_i_QuestID) Then Return Leveler_QuestFinished($a_i_QuestID)
		Local $l_f_X = 0
		Local $l_f_Y = 0
		Leveler_FillQuestMarker($a_i_QuestID, $l_f_X, $l_f_Y)
		If $l_f_X = 0 And $l_f_Y = 0 Then
			If $a_i_QuestID = $QUEST_TO_RESCUE And Map_GetMapID() = $MAP_HAIJU Then
				Leveler_RescueAfterMarkerGone()
				If Leveler_QuestReadyForReward($a_i_QuestID) Then Return True
				If Leveler_FindNamedNpc("Su") <> 0 Then $l_i_Misses = 0
			EndIf
			$l_i_Misses += 1
			If $l_i_Misses > 8 Then
				Out("[Step] " & $a_s_Name & " has no quest marker")
				Return False
			EndIf
			Ui_ActiveQuest($a_i_QuestID)
			Quest_RequestInfos($a_i_QuestID)
			Leveler_PathCombat()
			Sleep(500)
			ContinueLoop
		EndIf
		$l_i_Misses = 0
		If Abs($l_f_X - $l_f_LastX) > 250 Or Abs($l_f_Y - $l_f_LastY) > 250 Then
			Out("[Step] " & $a_s_Name & " marker is at " & Round($l_f_X) & ", " & Round($l_f_Y))
			$l_f_LastX = $l_f_X
			$l_f_LastY = $l_f_Y
			$l_h_Timer = TimerInit()
		EndIf
		If Agent_GetDistanceToXY($l_f_X, $l_f_Y) > 250 Then
			If Not Leveler_WalkQuestMarker($l_f_X, $l_f_Y) Then
				If Leveler_IsWiped() Or $g_b_LevelerPaused Then Return False
				If Leveler_IsDownOnWalk() Then
					; The quest stays in the log, so the step walks back in from town.
					Out("[Step] " & $a_s_Name & ": returning to Seitung Harbor to revive")
					Leveler_Travel($MAP_SEITUNG)
					Return False
				EndIf
				Sleep(500)
			EndIf
		EndIf
		Local $l_h_Fight = TimerInit()
		While TimerDiff($l_h_Fight) < 8000 And Leveler_CountFightEnemies($LEVELER_AGGRO) > 0
			If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
			If Leveler_QuestReadyForReward($a_i_QuestID) Then Return True
			Leveler_PathCombat()
			Sleep(200)
		WEnd
	WEnd
	Out("[Step] " & $a_s_Name & " did not become ready for the reward")
	Return Leveler_QuestReadyForReward($a_i_QuestID)
EndFunc

; Su's name is two letters. Match it exactly so another NPC is not selected.
Func Leveler_FindNamedNpc($a_s_Name)
	If $a_s_Name = "Su" Then Return Leveler_GetQuestNpcByName("Su", True)
	Return Leveler_GetQuestNpcByName($a_s_Name)
EndFunc

; Take or finish a named NPC's quest dialog. Walk the marker if the NPC is not loaded yet.
Func Leveler_QuestFromNamedNpc($a_i_QuestID, $a_s_Name, $a_i_Dialog, $a_s_Mode)
	Local $l_i_Attempt
	For $l_i_Attempt = 1 To 6
		If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
		Local $l_i_Npc = Leveler_FindNamedNpc($a_s_Name)
		If $l_i_Npc <> 0 Then
			Local $l_f_NpcX = Agent_GetAgentInfo($l_i_Npc, "X")
			Local $l_f_NpcY = Agent_GetAgentInfo($l_i_Npc, "Y")
			; A loaded NPC can still be across a pass. Walk the road before the talk.
			If (Map_GetMapID() = $MAP_JAYA Or Map_GetMapID() = $MAP_HAIJU) And Agent_GetDistanceToXY($l_f_NpcX, $l_f_NpcY) > 500 Then
				Leveler_WalkQuestMarker($l_f_NpcX, $l_f_NpcY)
			EndIf
			Return Leveler_QuestLoop($a_i_QuestID, $l_f_NpcX, $l_f_NpcY, $a_i_Dialog, $a_s_Mode)
		EndIf
		If Leveler_HasQuest($a_i_QuestID) Then
			Local $l_f_X = 0
			Local $l_f_Y = 0
			Leveler_FillQuestMarker($a_i_QuestID, $l_f_X, $l_f_Y)
			If Leveler_MapXYOk($l_f_X, $l_f_Y) And ($l_f_X <> 0 Or $l_f_Y <> 0) Then Leveler_WalkQuestMarker($l_f_X, $l_f_Y)
		EndIf
		Sleep(400)
	Next
	Out("[Step] " & $a_s_Name & " is not in range")
	Return False
EndFunc

; Do the part of the gate quest chain that belongs on the current map.
Func Leveler_AdvanceZenGateQuests()
	If Leveler_PrimaryQuestHandedIn($QUEST_TO_ZEN) Or Map_IsMapUnlocked($MAP_ZEN_OP) Then Return True

	If Map_GetMapID() = $MAP_SEITUNG And Not Leveler_PrimaryQuestHandedIn($QUEST_LOOKING_TROUBLE) Then
		; Looking For Trouble is offered only after Brother Pe Wan takes The Road Less Traveled.
		If Leveler_HasQuest($QUEST_ROAD_LESS) Or Leveler_QuestReadyForReward($QUEST_ROAD_LESS) Then
			Out("[Step] Handing in The Road Less Traveled to Brother Pe Wan")
			If Not Leveler_QuestFromNamedNpc($QUEST_ROAD_LESS, "Pe Wan", $DIALOG_ROAD_COMPLETE, "complete") Then Return False
		EndIf
		If Not Leveler_HasQuest($QUEST_LOOKING_TROUBLE) And Not Leveler_QuestReadyForReward($QUEST_LOOKING_TROUBLE) Then
			Out("[Step] Taking Looking For Trouble from Brother Pe Wan")
			If Not Leveler_QuestFromNamedNpc($QUEST_LOOKING_TROUBLE, "Pe Wan", $DIALOG_LOOKING_ACCEPT, "accept") Then
				If Leveler_HasQuest($QUEST_ROAD_LESS) Or Leveler_QuestReadyForReward($QUEST_ROAD_LESS) Then
					Out("[Step] Brother Pe Wan still has The Road Less Traveled. Looking For Trouble is not offered yet.")
				EndIf
				Return False
			EndIf
		EndIf
		If Not Leveler_HasQuest($QUEST_LOOKING_TROUBLE) And Not Leveler_QuestReadyForReward($QUEST_LOOKING_TROUBLE) And Not Leveler_PrimaryQuestHandedIn($QUEST_LOOKING_TROUBLE) Then
			Out("[Step] Looking For Trouble is not in the log. Brother Hanjui will not open the gate.")
			Return False
		EndIf
	EndIf

	If Map_GetMapID() = $MAP_JAYA And Leveler_HasQuest($QUEST_LOOKING_TROUBLE) And Not Leveler_QuestReadyForReward($QUEST_LOOKING_TROUBLE) Then
		If Not Leveler_FinishMarkedQuest($QUEST_LOOKING_TROUBLE, "Looking For Trouble") Then Return False
	EndIf
	If Map_GetMapID() = $MAP_JAYA And Leveler_QuestReadyForReward($QUEST_LOOKING_TROUBLE) Then
		Out("[Step] Handing in Looking For Trouble to Zho")
		If Not Leveler_QuestFromNamedNpc($QUEST_LOOKING_TROUBLE, "Zho", $DIALOG_LOOKING_COMPLETE, "complete") Then Return False
	EndIf
	If Map_GetMapID() = $MAP_JAYA And Leveler_PrimaryQuestHandedIn($QUEST_LOOKING_TROUBLE) And Not Leveler_PrimaryQuestHandedIn($QUEST_TO_RESCUE) Then
		If Not Leveler_HasQuest($QUEST_TO_RESCUE) And Not Leveler_QuestReadyForReward($QUEST_TO_RESCUE) Then
			Out("[Step] Taking To the Rescue from Zho")
			If Not Leveler_QuestFromNamedNpc($QUEST_TO_RESCUE, "Zho", $DIALOG_RESCUE_ACCEPT, "accept") Then Return False
		EndIf
	EndIf

	If Map_GetMapID() = $MAP_HAIJU And Leveler_HasQuest($QUEST_TO_RESCUE) And Not Leveler_QuestReadyForReward($QUEST_TO_RESCUE) Then
		If Not Leveler_FinishMarkedQuest($QUEST_TO_RESCUE, "To the Rescue") Then Return False
	EndIf
	If Map_GetMapID() = $MAP_HAIJU And Leveler_QuestReadyForReward($QUEST_TO_RESCUE) Then
		Out("[Step] Handing in To the Rescue to Su")
		If Not Leveler_QuestFromNamedNpc($QUEST_TO_RESCUE, "Su", $DIALOG_RESCUE_COMPLETE, "complete") Then Return False
	EndIf
	If Map_GetMapID() = $MAP_HAIJU And Leveler_PrimaryQuestHandedIn($QUEST_TO_RESCUE) And Not Leveler_HasQuest($QUEST_TO_ZEN) And Not Leveler_QuestReadyForReward($QUEST_TO_ZEN) Then
		Out("[Step] Taking To Zen Daijun from Su")
		If Not Leveler_QuestFromNamedNpc($QUEST_TO_ZEN, "Su", $DIALOG_TO_ZEN_ACCEPT, "accept") Then Return False
	EndIf

	; Leaving this map early skips the quest that opens the Haiju gate.
	If Map_GetMapID() = $MAP_JAYA And Not Leveler_PrimaryQuestHandedIn($QUEST_LOOKING_TROUBLE) And Not Map_IsMapUnlocked($MAP_ZEN_OP) Then
		Out("[Step] Looking For Trouble is not finished. Staying in Jaya Bluffs.")
		Return False
	EndIf
	If Map_GetMapID() = $MAP_HAIJU And Not Leveler_HasQuest($QUEST_TO_ZEN) And Not Leveler_QuestReadyForReward($QUEST_TO_ZEN) And Not Leveler_PrimaryQuestHandedIn($QUEST_TO_ZEN) And Not Map_IsMapUnlocked($MAP_ZEN_OP) Then
		Out("[Step] To Zen Daijun is not in the log. Brother Hanjui will not open the gate.")
		Return False
	EndIf
	Return True
EndFunc

; Su must be alive at the gate or Master Togo will not let the party in.
Func Leveler_WaitForSu($a_i_Timeout = 20000)
	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < $a_i_Timeout
		If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
		If Map_GetMapID() <> $MAP_HAIJU Then Return False
		Local $l_i_Su = Leveler_GetQuestNpcByName("Su", True)
		If $l_i_Su <> 0 And Not Agent_GetAgentInfo($l_i_Su, "IsDead") And Agent_GetDistance($l_i_Su) < 1400 Then Return True
		Sleep(300)
	WEnd
	Local $l_i_Late = Leveler_GetQuestNpcByName("Su", True)
	If $l_i_Late <> 0 And Not Agent_GetAgentInfo($l_i_Late, "IsDead") Then Return True
	Out("[Step] Su is not at the Zen Daijun gate")
	Return False
EndFunc

; Speak to Master Togo, then Brother Hanjui. Hanjui moves the party into Zen Daijun.
Func Leveler_EnterZenByHanjui()
	If Map_GetMapID() = $MAP_ZEN_OP Then Return True
	If Map_GetMapID() <> $MAP_HAIJU Then Return False
	If Not Leveler_WalkRouteTo($g_af_HaijuRoute, $HANJUI_GATE_X, $HANJUI_GATE_Y, True, "Zen Daijun gate") Then
		If Map_GetMapID() = $MAP_ZEN_OP Then Return True
		Out("[Step] Could not reach Brother Hanjui at the Zen Daijun gate")
		Return False
	EndIf
	If Map_GetMapID() = $MAP_ZEN_OP Then Return True

	Local $l_b_QuestEntry = Leveler_HasQuest($QUEST_TO_ZEN) And Not Leveler_QuestReadyForReward($QUEST_TO_ZEN)
	If $l_b_QuestEntry Then
		If Not Leveler_WaitForSu() Then Return False
		Local $l_i_Togo = Leveler_FindMasterTogo($HANJUI_GATE_X, $HANJUI_GATE_Y)
		If $l_i_Togo = 0 Then
			Out("[Step] Master Togo is not at the Zen Daijun gate")
			Leveler_LogAgentsNear($HANJUI_GATE_X, $HANJUI_GATE_Y, 1500)
			Return False
		EndIf
		Out("[Step] Speaking to Master Togo at the Zen Daijun gate")
		If Not Leveler_TalkAndDialog($l_i_Togo, $DIALOG_TO_ZEN_STEP) Then Return False
		Sleep(600)
		If Leveler_QuestReadyForReward($QUEST_TO_ZEN) Then Leveler_HandInToZenAtHanjui()
	EndIf

	Local $l_i_Attempt
	For $l_i_Attempt = 1 To 5
		If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
		If Map_GetMapID() = $MAP_ZEN_OP Then ExitLoop
		If Map_GetInstanceInfo("IsLoading") Then ExitLoop

		Local $l_i_Hanjui = Leveler_GetQuestNpcByName("Hanjui")
		If $l_i_Hanjui = 0 Then $l_i_Hanjui = Leveler_GetNearestNPCAt($HANJUI_GATE_X, $HANJUI_GATE_Y, 600)
		If $l_i_Hanjui = 0 Then
			Out("[Step] Brother Hanjui is not at the gate, attempt " & $l_i_Attempt)
			Leveler_WalkRouteTo($g_af_HaijuRoute, $HANJUI_GATE_X, $HANJUI_GATE_Y, True, "Zen Daijun gate")
			Sleep(400)
			ContinueLoop
		EndIf

		Out("[Step] Speaking to Brother Hanjui to enter Zen Daijun, attempt " & $l_i_Attempt)
		Agent_CancelAction()
		Sleep(300)
		If $l_b_QuestEntry Then
			; Let's Go, then the party-move confirmation.
			If Not Leveler_TalkAndDialog($l_i_Hanjui, $DIALOG_HANJUI_LETS_GO) Then
				If Map_GetMapID() = $MAP_ZEN_OP Or Map_GetInstanceInfo("IsLoading") Then ExitLoop
				ContinueLoop
			EndIf
			Sleep(400)
			Ui_Dialog($DIALOG_HANJUI_YES)
		Else
			; After the quest, and in the Py4GW entry, Yes is the dialog sent to Hanjui.
			If Not Leveler_TalkAndDialog($l_i_Hanjui, $DIALOG_HANJUI_YES) Then
				If Map_GetMapID() = $MAP_ZEN_OP Or Map_GetInstanceInfo("IsLoading") Then ExitLoop
				ContinueLoop
			EndIf
		EndIf

		Local $l_h_Wait = TimerInit()
		While TimerDiff($l_h_Wait) < 20000
			If Map_GetMapID() = $MAP_ZEN_OP Then ExitLoop 2
			If Map_GetInstanceInfo("IsLoading") Then ExitLoop 2
			If Leveler_SkipCinematic() Then
				Sleep(200)
				ContinueLoop
			EndIf
			Sleep(200)
		WEnd
	Next

	If Map_GetMapID() <> $MAP_ZEN_OP And Not Map_GetInstanceInfo("IsLoading") Then
		; After the quest the gate is open, and Hanjui only says to hurry.
		If Not $l_b_QuestEntry And (Leveler_PrimaryQuestHandedIn($QUEST_TO_ZEN) Or Map_IsMapUnlocked($MAP_ZEN_OP)) Then
			Out("[Step] Brother Hanjui did not move the party. Walking the open gate.")
			If Not Leveler_MoveAndExit($HAIJU_ZEN_PORTAL_X, $HAIJU_ZEN_PORTAL_Y, $MAP_ZEN_OP, True) Then Return False
		Else
			Out("[Step] Brother Hanjui did not open the Zen Daijun gate")
			Return False
		EndIf
	EndIf
	If Not Leveler_WaitForMap($MAP_ZEN_OP, 45000) Then Return False
	If Leveler_QuestReadyForReward($QUEST_TO_ZEN) Then
		Out("[Step] Taking the To Zen Daijun reward from Brother Hanjui")
		Leveler_QuestFromNamedNpc($QUEST_TO_ZEN, "Hanjui", $DIALOG_TO_ZEN_COMPLETE, "complete")
	EndIf
	Return Map_GetMapID() = $MAP_ZEN_OP
EndFunc

; Hand in To Zen Daijun while Brother Hanjui is still in Haiju Lagoon.
Func Leveler_HandInToZenAtHanjui()
	If Map_GetMapID() <> $MAP_HAIJU Then Return False
	If Not Leveler_QuestNeedsHandIn($QUEST_TO_ZEN) Then Return True
	If Not Leveler_QuestReadyForReward($QUEST_TO_ZEN) Then Return False
	Out("[Step] Taking the To Zen Daijun reward from Brother Hanjui")
	If Not Leveler_QuestFromNamedNpc($QUEST_TO_ZEN, "Hanjui", $DIALOG_TO_ZEN_COMPLETE, "complete") Then Return False
	Return Not Leveler_QuestNeedsHandIn($QUEST_TO_ZEN)
EndFunc

; Leave Zen Daijun for Haiju Lagoon when a gate quest still needs its hand-in.
Func Leveler_ReturnToHaijuForZenReward()
	If Map_GetMapID() = $MAP_HAIJU Then Return True
	If Map_GetMapID() <> $MAP_ZEN_OP Then Return False
	Out("[Step] A Zen Daijun gate quest is still open. Returning to Haiju Lagoon.")
	Return Leveler_MoveAndExit(19354, 14378, $MAP_HAIJU, False)
EndFunc

; Walk Jaya Bluffs / Haiju Lagoon to Zen Daijun.
; The Haiju gate stays closed until To Zen Daijun is done. Brother Hanjui lets the party through.
Func Leveler_Step_ToZenDaijun()
	$g_s_CurrentHeader = "To Zen Daijun"
	Out("=== " & $g_s_CurrentHeader & " ===")
	Local $l_i_Map = Map_GetMapID()
	If $l_i_Map = $MAP_ZEN_OP And Map_GetInstanceInfo("IsOutpost") Then
		If Leveler_QuestReadyForReward($QUEST_TO_ZEN) Then
			Out("[Step] Taking the To Zen Daijun reward from Brother Hanjui")
			Leveler_QuestFromNamedNpc($QUEST_TO_ZEN, "Hanjui", $DIALOG_TO_ZEN_COMPLETE, "complete")
		EndIf
		If Leveler_QuestNeedsHandIn($QUEST_LOOKING_TROUBLE) Or Leveler_QuestNeedsHandIn($QUEST_TO_RESCUE) Or Leveler_QuestNeedsHandIn($QUEST_TO_ZEN) Then
			If Not Leveler_ReturnToHaijuForZenReward() Then Return False
			Return False
		EndIf
		Out("[Step] Already at Zen Daijun")
		Return True
	EndIf

	If Not Leveler_PrimaryQuestHandedIn($QUEST_TO_ZEN) And Not Map_IsMapUnlocked($MAP_ZEN_OP) Then
		If Map_GetMapID() <> $MAP_SEITUNG And Map_GetMapID() <> $MAP_JAYA And Map_GetMapID() <> $MAP_HAIJU Then
			If Not Leveler_Travel($MAP_SEITUNG) Then Return False
		EndIf
		If Not Leveler_AdvanceZenGateQuests() Then Return False
	EndIf

	$l_i_Map = Map_GetMapID()
	If $l_i_Map <> $MAP_JAYA And $l_i_Map <> $MAP_HAIJU And $l_i_Map <> $MAP_ZEN_OP Then
		If Not Leveler_Travel($MAP_SEITUNG) Then Return False
		If Not Leveler_LeaveSeitungSpawn() Then Return False
		If Not Leveler_AdvanceZenGateQuests() Then Return False
		If Agent_GetDistanceToXY($SEITUNG_CRAFTER_X, $SEITUNG_CRAFTER_Y) < 600 Then Leveler_LeaveSeitungCrafter()
		Leveler_PrepareForBattle()
		Agent_CancelAction()
		If Not Leveler_WaitUntilMapReady() Then Return False
		Sleep(800)
		Out("[Step] Walking the Seitung Harbor path to Jaya Bluffs")
		If Not Leveler_WalkRouteTo($g_af_SeitungJayaRoute, 16777, 17540, False, "Jaya Bluffs gate") Then Return False
		If Not Leveler_PathToExit(16777, 17540, $MAP_JAYA, False) Then Return False
	EndIf

	If Map_GetMapID() = $MAP_JAYA Then
		If Not Leveler_WaitForLivePosition() Then Return False
		If Not Leveler_CacheUtilityAIForMap($MAP_JAYA) Then Return False
		If Not Leveler_AdvanceZenGateQuests() Then Return False
		Out("[Step] Walking the Jaya Bluffs route to Haiju Lagoon")
		If Not Leveler_JayaToHaiju() Then Return False
	EndIf

	If Map_GetMapID() = $MAP_HAIJU Then
		If Not Leveler_WaitForLivePosition() Then Return False
		If Not Leveler_CacheUtilityAIForMap($MAP_HAIJU) Then Return False
		If Not Leveler_AdvanceZenGateQuests() Then Return False
		Out("[Step] Speaking to Brother Hanjui at the Zen Daijun gate")
		If Leveler_QuestReadyForReward($QUEST_TO_ZEN) Then Leveler_HandInToZenAtHanjui()
		If Leveler_QuestNeedsHandIn($QUEST_TO_ZEN) And Leveler_QuestReadyForReward($QUEST_TO_ZEN) Then Return False
		If Not Leveler_EnterZenByHanjui() Then Return False
	EndIf

	If Map_GetMapID() <> $MAP_ZEN_OP Then Return False
	If Leveler_QuestReadyForReward($QUEST_TO_ZEN) Then
		Out("[Step] Taking the To Zen Daijun reward from Brother Hanjui")
		Leveler_QuestFromNamedNpc($QUEST_TO_ZEN, "Hanjui", $DIALOG_TO_ZEN_COMPLETE, "complete")
	EndIf
	If Leveler_QuestNeedsHandIn($QUEST_LOOKING_TROUBLE) Or Leveler_QuestNeedsHandIn($QUEST_TO_RESCUE) Or Leveler_QuestNeedsHandIn($QUEST_TO_ZEN) Then
		If Map_GetMapID() = $MAP_ZEN_OP Then Leveler_ReturnToHaijuForZenReward()
		Out("[Step] A Zen Daijun gate quest is still in the log. Staying on this step.")
		Return False
	EndIf
	Out("[Step] Arrived at Zen Daijun")
	Return True
EndFunc

; Enter and complete Zen Daijun, then leave toward the docks.
Func Leveler_Step_ZenDaijunMission()
	$g_s_CurrentHeader = "Zen Daijun Mission"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Not Leveler_WaitUntilMapReady() Then Return False
	If Leveler_InMissionInstance($MAP_ZEN_EXP) Then
		Out("[Step] Already inside Zen Daijun")
	Else
		$g_i_ZenLeg = 0
		If Map_GetMapID() <> $MAP_ZEN_OP Or Not Leveler_IsOutpost() Then
			If Leveler_MissionPortalMap($MAP_ZEN_OP, Map_GetMapID()) Then
				If Not Leveler_ReturnToMissionOutpost($MAP_ZEN_OP) Then Return False
			Else
				If Not Leveler_Travel($MAP_ZEN_OP) Then Return False
			EndIf
		EndIf
		If Not Leveler_WaitUntilMapReady() Then Return False
		; Stage 1: spend points. Do not reload the bar immediately before Enter Challenge.
		Leveler_SpendAttributePoints()
		Out("[Step] Add henchmen, then leave Zen Daijun and map travel back")
		If Not Leveler_PrepareMissionParty() Then Return False
		; Stage 2: walk out, map travel back, wait 30 seconds.
		; Party packets plus Enter Challenge in the same instance crashes the client with 007.
		If Not Leveler_SettleZenPartyForMission() Then Return False
		; Stage 3: native Ui_EnterChallenge. Do not add or remove henchmen after the map travel.
		If Not Leveler_EnterMission("Zen Daijun", $MAP_ZEN_OP) Then Return False
	EndIf
	If Not Leveler_WaitUntilMapReady() Then Return False
	Leveler_EnsurePathfinder()
	; Zen can load as 213, 246, or 258. Cache whichever instance is actually explorable.
	If Not Leveler_CacheUtilityAIForMap(Map_GetMapID()) Then Return False
	If Leveler_IsWiped() Then Return False

	$g_b_SpiritRiftWatch = True
	$g_h_RiftCooldown = TimerInit()

	Local $l_b_Ok = Leveler_ZenDaijunRoute()
	$g_b_SpiritRiftWatch = False
	If Not $l_b_Ok Then Return False
	$g_i_ZenLeg = 0
	Out("[Step] Zen Daijun complete. Skipping cinematic and waiting for the next outpost")
	If Not Leveler_WaitMissionOutpost(180000) Then Return False
	Out("[Step] Zen Daijun complete. Arrived on map " & Map_GetMapID())
	Return True
EndFunc

; Walk ZaishenRunner's route to the temple, ringing the Shrines of Zunraa on the way, then kill
; the temple bosses. A failed waypoint is retried from that waypoint. True once the mission ends.
Func Leveler_ZenDaijunRoute()
	Local $l_i_Points = UBound($g_af_ZenRoute)
	If $g_i_ZenLeg < 0 Or $g_i_ZenLeg >= $l_i_Points Then $g_i_ZenLeg = 0
	If Not Leveler_WaitForLivePosition() Then Return False
	If $g_i_ZenLeg = 0 Then $g_i_ZenLeg = Leveler_NearestRoutePoint($g_af_ZenRoute)
	If $g_i_ZenLeg > 0 Then Out("[Step] Continuing Zen Daijun from waypoint " & ($g_i_ZenLeg + 1) & " of " & $l_i_Points)
	Local $l_i_Map = Map_GetMapID()
	Local $l_i_Missed = 0
	While $g_i_ZenLeg < $l_i_Points
		If Leveler_ZenMissionOver($l_i_Map) Then Return True
		If Leveler_IsWiped() Then Return False
		If Not Leveler_PrepareCombatAI() Then Return False
		If Not Leveler_MoveTo($g_af_ZenRoute[$g_i_ZenLeg][0], $g_af_ZenRoute[$g_i_ZenLeg][1], True) Then
			If Leveler_IsWiped() Or $g_b_LevelerPaused Then Return False
			If Leveler_ZenMissionOver($l_i_Map) Then Return True
			$l_i_Missed += 1
			If $l_i_Missed >= 3 Then Return False
			Out("[Step] Could not reach Zen waypoint " & ($g_i_ZenLeg + 1) & "; on to the next one")
		Else
			$l_i_Missed = 0
		EndIf
		If $g_af_ZenRoute[$g_i_ZenLeg][2] > 0 Then
			If Not Leveler_ZenRingShrine($g_af_ZenRoute[$g_i_ZenLeg][2] - 1) Then Return False
		EndIf
		$g_i_ZenLeg += 1
	WEnd
	For $i = 0 To UBound($g_av_ZenBosses) - 1
		If Leveler_ZenMissionOver($l_i_Map, True) Then Return True
		If Not Leveler_ZenKillBoss($g_av_ZenBosses[$i][0], $g_av_ZenBosses[$i][1], $g_av_ZenBosses[$i][2], $g_av_ZenBosses[$i][3], $ZEN_BOSS_MS) Then Return False
	Next
	Return True
EndFunc

; The Zen mission has ended: map change or no longer explorable. At the temple, Kana's death
; also starts the closing cinematic, which is skipped like the earlier ones.
Func Leveler_ZenMissionOver($a_i_Map, $a_b_CinematicEnds = False)
	If Leveler_PlayingCinematic() Then
		Leveler_SkipCinematic()
		If $a_b_CinematicEnds Then Return True
		Sleep(250)
	EndIf
	If Map_GetMapID() <> $a_i_Map Then Return True
	Return Not Leveler_InFightInstance()
EndFunc

; Ring a Shrine of Zunraa (0-2) until Zunraa appears, up to 4 tries. The first shrine is always
; rung; later ones only when Zunraa has died. The shrine is gadget 2890. A shrine not in sight
; is skipped. Each retry fights, walks up to the shrine, and rings the same gadget again.
Func Leveler_ZenRingShrine($a_i_Shrine)
	If $a_i_Shrine > 0 And Leveler_GetAgentByModel($MODEL_ZUNRAA) <> 0 Then Return True
	If $a_i_Shrine > 0 Then Out("[Step] Zunraa is dead; calling him again")
	Local $l_f_X = $g_af_ZenShrines[$a_i_Shrine][0]
	Local $l_f_Y = $g_af_ZenShrines[$a_i_Shrine][1]
	If Not Leveler_FightWhileInDanger() Then Return False
	Local $l_i_Shrine = Leveler_GetNearestGadgetAt($l_f_X, $l_f_Y, 1000, $ZEN_SHRINE_GADGET)
	If $l_i_Shrine = 0 Then
		Out("[Step] Can't see Shrine of Zunraa " & ($a_i_Shrine + 1) & "; carrying on")
		Return True
	EndIf
	For $l_i_Try = 1 To 4
		If $l_i_Try = 1 Then
			Out("[Step] Ringing Shrine of Zunraa " & ($a_i_Shrine + 1))
		Else
			Out("[Step] No Zunraa yet; up to Shrine of Zunraa " & ($a_i_Shrine + 1) & " and ringing it again (try " & $l_i_Try & " of 4)")
			If Not Leveler_FightWhileInDanger() Then Return False
			If Not Leveler_MoveTo($l_f_X, $l_f_Y, True) Then
				If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
			EndIf
		EndIf
		Agent_GoSignpost($l_i_Shrine)
		Local $l_h_Wait = TimerInit()
		While Agent_GetDistanceToXY($l_f_X, $l_f_Y) > 250 And TimerDiff($l_h_Wait) < 15000
			If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
			Sleep(250)
		WEnd
		$l_h_Wait = TimerInit()
		While TimerDiff($l_h_Wait) < 10000
			If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
			If Leveler_GetAgentByModel($MODEL_ZUNRAA) <> 0 Then
				Out("[Step] Zunraa is here")
				Return True
			EndIf
			Sleep(500)
		WEnd
	Next
	Out("[Step] Rang Shrine of Zunraa " & ($a_i_Shrine + 1) & " 4 times and Zunraa did not come; carrying on")
	Return True
EndFunc

; Kill a boss by model near where it is expected. True once it dies, its spot is empty for 20 s,
; or the map changes. False if wiped, paused, or it is still alive after the timeout.
Func Leveler_ZenKillBoss($a_i_Model, $a_f_X, $a_f_Y, $a_s_Name, $a_i_MaxMs)
	Out("[Step] Going for " & $a_s_Name)
	Local $l_i_Map = Map_GetMapID()
	Local $l_h_Wait = TimerInit()
	Local $l_h_AtSpot = 0
	Local $l_b_Seen = False
	While TimerDiff($l_h_Wait) < $a_i_MaxMs
		If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
		If Leveler_ZenMissionOver($l_i_Map, True) Then Return True
		Local $l_i_Boss = Leveler_GetAgentByModel($a_i_Model)
		If $l_i_Boss <> 0 Then
			$l_b_Seen = True
		ElseIf $l_b_Seen Then
			Out("[Step] " & $a_s_Name & " is dead")
			Return True
		EndIf
		If Leveler_InDanger($LEVELER_AGGRO) Then
			Leveler_CombatTick()
			Sleep(50)
		ElseIf $l_i_Boss <> 0 Then
			Map_Move(Agent_GetAgentInfo($l_i_Boss, "X"), Agent_GetAgentInfo($l_i_Boss, "Y"), 0)
			Sleep(300)
		ElseIf Agent_GetDistanceToXY($a_f_X, $a_f_Y) > 300 Then
			Map_Move($a_f_X, $a_f_Y, 0)
			Sleep(300)
		Else
			If $l_h_AtSpot = 0 Then $l_h_AtSpot = TimerInit()
			If TimerDiff($l_h_AtSpot) > 20000 Then
				Out("[Step] No sign of " & $a_s_Name & "; taken as dead already")
				Return True
			EndIf
			Sleep(300)
		EndIf
	WEnd
	Out("[Step] " & $a_s_Name & " fight timed out")
	Return Leveler_ZenMissionOver($l_i_Map, True)
EndFunc

#EndRegion Shing Jea Island

#Region Kaineng
; Marketplace through Mox.

; Travel from Zen Daijun to The Marketplace.
Func Leveler_Step_ToMarketplace()
	$g_s_CurrentHeader = "To Marketplace"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Map_GetMapID() = $MAP_MARKETPLACE And Map_GetInstanceInfo("IsOutpost") And Not Leveler_MastersBurdenGreicoPending() Then
		Out("[Step] Already at The Marketplace")
		Return True
	EndIf

	If Not Leveler_MastersBurdenReachDocks() Then Return False
	If Not Leveler_MastersBurdenSpeakGreico() Then Return False
	If Not Leveler_MoveAndExit($DOCKS_MARKET_X, $DOCKS_MARKET_Y, $MAP_MARKETPLACE, False) Then Return False
	Out("[Step] Arrived at The Marketplace")
	Return True
EndFunc

; Get onto Kaineng Docks. Seitung needs the ferry. The Marketplace needs the docks portal.
Func Leveler_MastersBurdenReachDocks()
	If Map_GetMapID() = $MAP_KAINENG_DOCKS Then Return Leveler_WaitUntilMapReady()
	If Map_GetMapID() = $MAP_MARKETPLACE Then Return Leveler_MastersBurdenEnterDocks()
	Return Leveler_MastersBurdenSail()
EndFunc

; Walk from The Marketplace back onto Kaineng Docks.
Func Leveler_MastersBurdenEnterDocks()
	If Map_GetMapID() = $MAP_KAINENG_DOCKS Then Return Leveler_WaitUntilMapReady()
	If Map_GetMapID() <> $MAP_MARKETPLACE Then
		If Not Leveler_Travel($MAP_MARKETPLACE) Then Return False
	EndIf
	If Not Leveler_MoveTo(12250, 18236, False) Then Return False
	If Not Leveler_MoveTo(10343, 20329, False) Then Return False
	If Not Leveler_WaitForMap($MAP_KAINENG_DOCKS, 45000) Then Return False
	Return Leveler_WaitUntilMapReady()
EndFunc

; Accept A Master's Burden if needed, then book passage with First Mate Xiang.
; The quest marker leaves Xiang as soon as the quest is accepted, so a missing marker is not a sail.
; Accepting only puts the quest in the log. Passage is 0x84, then "I am sure" 0x85.
Func Leveler_MastersBurdenSail()
	If Map_GetMapID() = $MAP_KAINENG_DOCKS Then Return Leveler_WaitUntilMapReady()
	If Map_GetInstanceInfo("IsLoading") Then
		If Not Leveler_WaitForMap($MAP_KAINENG_DOCKS, 45000) Then Return False
		Return Leveler_WaitUntilMapReady()
	EndIf
	If Map_GetMapID() <> $MAP_SEITUNG Or Not Leveler_IsOutpost() Then
		If Not Leveler_Travel($MAP_SEITUNG) Then Return False
	EndIf
	If Not Leveler_HasQuest($QUEST_MASTERS_BURDEN) Then
		If Not Leveler_QuestLoop($QUEST_MASTERS_BURDEN, $XIANG_SEITUNG_X, $XIANG_SEITUNG_Y, $DIALOG_BURDEN_ACCEPT, "accept") Then Return False
	EndIf
	If Map_GetMapID() = $MAP_KAINENG_DOCKS Or Map_GetInstanceInfo("IsLoading") Then
		If Not Leveler_WaitForMap($MAP_KAINENG_DOCKS, 45000) Then Return False
		Return Leveler_WaitUntilMapReady()
	EndIf

	Local $l_i_Attempt
	For $l_i_Attempt = 1 To 6
		If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
		If Map_GetMapID() = $MAP_KAINENG_DOCKS Then ExitLoop
		If Map_GetInstanceInfo("IsLoading") Then
			If Not Leveler_WaitForMap($MAP_KAINENG_DOCKS, 45000) Then Return False
			ExitLoop
		EndIf
		If Map_GetMapID() <> $MAP_SEITUNG Then
			Out("[Step] Left Seitung Harbor for map " & Map_GetMapID() & " before Kaineng Docks")
			Return False
		EndIf
		If Not Leveler_MoveTo($XIANG_SEITUNG_X, $XIANG_SEITUNG_Y, False) Then
			Sleep(400)
			ContinueLoop
		EndIf
		Local $l_i_Xiang = Leveler_GetAgentByName("Xiang")
		If $l_i_Xiang = 0 Then
			Out("[Quest] First Mate Xiang is not in Seitung Harbor")
			Sleep(500)
			ContinueLoop
		EndIf
		Out("[Quest] Booking passage with First Mate Xiang")
		Agent_ChangeTarget($l_i_Xiang)
		Sleep(150)
		Agent_GoNPC($l_i_Xiang)
		Local $l_h_Reach = TimerInit()
		While TimerDiff($l_h_Reach) < 5000
			If Agent_GetDistance($l_i_Xiang) < $LEVELER_ARRIVE_RANGE Then ExitLoop
			Sleep(100)
		WEnd
		If Agent_GetDistance($l_i_Xiang) >= $LEVELER_ARRIVE_RANGE Then
			Out("[Quest] Could not reach First Mate Xiang")
			Sleep(400)
			ContinueLoop
		EndIf
		Sleep(700)
		Game_Dialog($DIALOG_XIANG_PASSAGE)
		Sleep(600)
		If Map_GetMapID() = $MAP_SEITUNG And Not Map_GetInstanceInfo("IsLoading") Then Game_Dialog($DIALOG_XIANG_CONFIRM)
		If Leveler_WaitForMap($MAP_KAINENG_DOCKS, 45000) Then ExitLoop
		Out("[Quest] First Mate Xiang did not sail to Kaineng Docks")
	Next

	If Map_GetMapID() <> $MAP_KAINENG_DOCKS Then
		Out("[Step] Still on map " & Map_GetMapID() & " after booking passage to Kaineng Docks")
		Return False
	EndIf
	Return Leveler_WaitUntilMapReady()
EndFunc

; Speak with Headmaster Greico on Kaineng Docks. Walk past him only after that dialog.
Func Leveler_MastersBurdenSpeakGreico()
	If Leveler_QuestReadyForReward($QUEST_MASTERS_BURDEN) Then Return True
	If Not Leveler_MastersBurdenGreicoPending() Then
		Out("[Step] Headmaster Greico has already been spoken to")
		Return True
	EndIf
	If Map_GetMapID() <> $MAP_KAINENG_DOCKS Then
		Out("[Step] Headmaster Greico is on Kaineng Docks, not map " & Map_GetMapID())
		Return False
	EndIf
	If Not Leveler_WaitUntilMapReady() Then Return False

	Local $l_i_Attempt
	For $l_i_Attempt = 1 To 8
		If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
		If Map_GetMapID() <> $MAP_KAINENG_DOCKS Then Return False
		If Not Leveler_WaitUntilMapReady() Then Return False
		If Not Leveler_MastersBurdenGreicoPending() Then
			Out("[Step] Spoke with Headmaster Greico")
			Return True
		EndIf
		If Not Leveler_MoveTo($GREICO_DOCKS_X, $GREICO_DOCKS_Y, False) Then
			Sleep(400)
			ContinueLoop
		EndIf
		; Names can decode a moment after the walk. Greico is also skipped by town-NPC lookup.
		Local $l_i_Greico = 0
		Local $l_i_Find
		For $l_i_Find = 1 To 8
			$l_i_Greico = Leveler_GetGreico()
			If $l_i_Greico <> 0 Then ExitLoop
			Sleep(250)
		Next
		If $l_i_Greico = 0 Then
			Out("[Step] Headmaster Greico is not at " & $GREICO_DOCKS_X & ", " & $GREICO_DOCKS_Y)
			Sleep(500)
			ContinueLoop
		EndIf
		Out("[Step] Headmaster Greico allegiance " & Agent_GetAgentInfo($l_i_Greico, "Allegiance") & " at " & Round(Agent_GetAgentInfo($l_i_Greico, "X")) & ", " & Round(Agent_GetAgentInfo($l_i_Greico, "Y")))
		If Not Leveler_TalkAgentQuest($l_i_Greico, $QUEST_MASTERS_BURDEN, $DIALOG_BURDEN_STEP2, "step") Then
			Sleep(500)
			ContinueLoop
		EndIf
		If Leveler_HasQuest($QUEST_MASTERS_BURDEN) Then Quest_RequestInfos($QUEST_MASTERS_BURDEN)
		Sleep(500)
		If Not Leveler_MastersBurdenGreicoPending() Then
			Out("[Step] Spoke with Headmaster Greico")
			Return True
		EndIf
	Next
	Out("[Step] Headmaster Greico has not updated A Master's Burden")
	Return False
EndFunc

; Walk Bukdek / Wajjun to Kaineng Center.
Func Leveler_Step_ToKainengCenter()
	$g_s_CurrentHeader = "To Kaineng Center"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Map_GetMapID() = $MAP_KAINENG And Map_GetInstanceInfo("IsOutpost") Then
		Out("[Step] Already in Kaineng Center")
		Return True
	EndIf

	If Map_GetMapID() <> $MAP_BUKDEK Then
		If Not Leveler_Travel($MAP_MARKETPLACE) Then Return False
		Leveler_PrepareForBattle()
		If Not Leveler_MoveAndExit(16640, 19882, $MAP_BUKDEK, True) Then Return False
	Else
		Leveler_PrepareForBattle()
	EndIf

	If Not Leveler_WalkRouteTo($g_af_BukdekRoute, -6706, 20388, True, "Kaineng Center gate") Then Return False
	If Not Leveler_MoveAndExit(-6706, 20388, $MAP_KAINENG, True) Then Return False
	Out("[Step] Arrived in Kaineng Center")
	Return True
EndFunc

; Py4GW buys the second trainer set from Zhao Di in Shing Jea before Zen Daijun.
; Cry of Frustration and Power Drain are sold later by Michiko in Kaineng.
Func Leveler_Step_CompleteSkillsTraining()
	$g_s_CurrentHeader = "Complete Skills Training"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Leveler_Skills2Unlocked() Then
		Out("[Step] Leech Signet already acquired")
		Return Leveler_EquipTrainerSkills()
	EndIf
	Party_LeaveGroup(True)
	Sleep(300)
	If Map_GetMapID() <> $MAP_SHING_JEA Or Not Map_GetInstanceInfo("IsOutpost") Then
		If Not Leveler_Travel($MAP_SHING_JEA) Then Return False
	EndIf
	Leveler_SetPacifist()
	If Not Leveler_MoveAndDialog(-8790.00, 10366.00, $DIALOG_GENERIC_TALK, False) Then Return False
	Sleep(3000)
	Leveler_BuySkillIfNeeded($SKILL_LEECH_SIGNET)
	Sleep(400)
	If Leveler_IsMesmer() Then
		Leveler_BuySkillIfNeeded($SKILL_BACKFIRE)
		Sleep(400)
	EndIf
	Leveler_CloseTrainerWindow()
	Out("[Step] Zhao Di buy done. Learnt Leech=" & World_IsSkillLearnt($SKILL_LEECH_SIGNET) & " Backfire=" & World_IsSkillLearnt($SKILL_BACKFIRE))
	If Not World_IsSkillLearnt($SKILL_LEECH_SIGNET) Then
		Out("[Step] Leech Signet was not learnt. Staying on the trainer.")
		Return False
	EndIf
	If Leveler_IsMesmer() And Not World_IsSkillLearnt($SKILL_BACKFIRE) Then
		Out("[Step] Backfire was not learnt. Staying on the trainer.")
		Return False
	EndIf
	Return Leveler_EquipTrainerSkills()
EndFunc

; Buy mats and craft Kaineng max armor.
Func Leveler_Step_CraftMaxArmor()
	$g_s_CurrentHeader = "Craft Max Armor"
	Out("=== " & $g_s_CurrentHeader & " ===")
	Local $l_ai_Pieces = Leveler_GetMaxArmorPieces()
	If Leveler_ArmorSetEquipped($l_ai_Pieces) Then
		Out("[Step] Max armor is already equipped")
		Return True
	EndIf
	If Leveler_ArmorSetOwned($l_ai_Pieces) Then
		Out("[Step] Max armor already crafted. Equipping it.")
		Return Leveler_EquipArmorPieces($l_ai_Pieces)
	EndIf

	If Not Leveler_Travel($MAP_KAINENG) Then Return False
	Leveler_SetPacifist()
	If Not Leveler_InterruptSkillsUnlocked() Then Leveler_BuyKainengInterrupts()
	; Open the Kaineng chest before the merchant. Storage pointers stay empty until then.
	If Not Leveler_TakeMaxArmorMatsFromStorage() Then Return False
	If Not Leveler_MoveTo(1592.00, -796.00, False) Then Return False
	If Not Leveler_InteractNpcAt(1592.00, -796.00, False) Then Return False
	If Not Leveler_BuyMaxArmorMaterials(True) Then Return False
	Sleep(1500)

	Local $l_ai_RareM, $l_ai_RareC
	Leveler_GetMaxArmorMatNeeds(False, $l_ai_RareM, $l_ai_RareC)
	If UBound($l_ai_RareM) > 0 Then
		If Not Leveler_InteractNpcAt(1495.00, -1315.00, False) Then Return False
		If Not Leveler_BuyMaxArmorMaterials(False) Then Return False
		Sleep(2000)
	EndIf

	Local $l_f_X, $l_f_Y
	Leveler_GetMaxArmorCrafter($l_f_X, $l_f_Y)
	If Not Leveler_MoveTo($l_f_X, $l_f_Y, False) Then Return False
	If Not Leveler_InteractNpcAt($l_f_X, $l_f_Y, False) Then Return False
	Sleep(1000)
	If Not Leveler_CraftMaxArmor() Then Return False
	If Not Leveler_ArmorSetEquipped($l_ai_Pieces) Then
		Out("[Step] Max armor was not equipped after crafting")
		Return False
	EndIf
	Out("[Step] Max armor crafted and equipped")
	Return True
EndFunc

; Destroy leftover Seitung armor after max armor is on.
Func Leveler_Step_DestroySeitung()
	$g_s_CurrentHeader = "Destroy Seitung Armor"
	Out("=== " & $g_s_CurrentHeader & " ===")
	Return Leveler_DestroySeitungArmor()
EndFunc

; Run The Search For A Cure.
Func Leveler_Step_SearchForACure()
	$g_s_CurrentHeader = "Quest: The Search For A Cure"
	$g_b_CureStepLocked = True
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Leveler_SearchCureDone() Then
		Out("[Step] The Search For A Cure already completed")
		Return Leveler_AcceptBrotherTosai()
	EndIf

	; Mox unlock is after this chain. If Mox can join, Cure / Tosai are past / unavailable.
	If Leveler_MoxOrOliasAvailable() Then
		Out("[Step] Mox/Olias available — ignoring The Search For A Cure pickup")
		Leveler_MarkQuestDone($QUEST_SEARCH_CURE)
		$g_ab_StepDone[$LEVELER_STEP_CURE] = True
		Return True
	EndIf

	If Not Leveler_HasQuest($QUEST_SEARCH_CURE) Then
		If Not Leveler_Travel($MAP_KAINENG) Then Return False
		; Re-check in outpost: AddHero only works here.
		If Leveler_MoxOrOliasAvailable() Then
			Out("[Step] Mox/Olias available — ignoring The Search For A Cure pickup")
			Leveler_MarkQuestDone($QUEST_SEARCH_CURE)
			$g_ab_StepDone[$LEVELER_STEP_CURE] = True
			Return True
		EndIf
		; Imperial Agent Hanjo gives #336 — required before Seek out Brother Tosai.
		Out("[Step] Speaking to Imperial Agent Hanjo for The Search for a Cure")
		If Not Leveler_QuestLoop($QUEST_SEARCH_CURE, $HANJO_KAINENG_X, $HANJO_KAINENG_Y, $DIALOG_CURE_ACCEPT, "accept") Then
			; Mid-game: quest unavailable. Fresh characters must keep retrying Hanjo.
			If Leveler_MoxOrOliasAvailable() Or Leveler_QuestFinished($QUEST_SEARCH_CURE) Or Leveler_HasQuest($QUEST_BROTHER_TOSAI) Then
				Out("[Step] The Search For A Cure unavailable — treating as past and moving on")
				Leveler_MarkQuestDone($QUEST_SEARCH_CURE)
				$g_ab_StepDone[$LEVELER_STEP_CURE] = True
				Return Leveler_AcceptBrotherTosai()
			EndIf
			Out("[Step] Could not accept The Search For A Cure from Hanjo")
			Return False
		EndIf
		If Not Leveler_HasQuest($QUEST_SEARCH_CURE) Then
			If Leveler_MoxOrOliasAvailable() Or Leveler_QuestFinished($QUEST_SEARCH_CURE) Or Leveler_HasQuest($QUEST_BROTHER_TOSAI) Then
				Out("[Step] The Search For A Cure was not picked up — treating as past")
				Leveler_MarkQuestDone($QUEST_SEARCH_CURE)
				$g_ab_StepDone[$LEVELER_STEP_CURE] = True
				Return Leveler_AcceptBrotherTosai()
			EndIf
			Out("[Step] The Search For A Cure did not enter the log after talking to Hanjo")
			Return False
		EndIf
	EndIf

	If Leveler_ShouldResumeExplorable($QUEST_SEARCH_CURE) Then
		Out("[Step] The Search For A Cure is in the log and map " & Map_GetMapID() & " is not an outpost. Resuming from here.")
	EndIf

	If Leveler_QuestReadyForReward($QUEST_SEARCH_CURE) Then
		If Not Leveler_Travel($MAP_KAINENG) Then Return False
		If Not Leveler_QuestLoop($QUEST_SEARCH_CURE, $BUJO_KAINENG_X, $BUJO_KAINENG_Y, $DIALOG_CURE_COMPLETE, "complete") Then Return False
		If Leveler_HasIncompleteQuest($QUEST_SEARCH_CURE) Then
			Out("[Step] The Search For A Cure is still in the log after the complete dialog")
			Return False
		EndIf
		Out("[Step] The Search For A Cure complete")
		Return Leveler_AcceptBrotherTosai()
	EndIf

	If Map_GetMapID() = $MAP_KAINENG Then
		; Bujo advances #336 after Hanjo sends you to him.
		If Not Leveler_QuestLoop($QUEST_SEARCH_CURE, $BUJO_KAINENG_X, $BUJO_KAINENG_Y, $DIALOG_CURE_STEP, "step") Then Return False
	EndIf

	If Map_GetMapID() <> $MAP_WAJJUN Then
		If Leveler_ShouldResumeExplorable($QUEST_SEARCH_CURE) Then
			Out("[Step] Staying on map " & Map_GetMapID() & " to finish The Search For A Cure")
		Else
			If Not Leveler_GoToWajjun() Then Return False
		EndIf
	EndIf

	If Not Leveler_MoveTo(10350.00, 14100.00, True) Then Return False
	If Not Leveler_MoveTo(8300.00, 14100.00, True) Then Return False
	Leveler_LootNearby($MODEL_CURE_LOOT, 2000, 8000)
	Sleep(5000)

	If Not Leveler_Travel($MAP_KAINENG) Then Return False
	If Not Leveler_QuestLoop($QUEST_SEARCH_CURE, $BUJO_KAINENG_X, $BUJO_KAINENG_Y, $DIALOG_CURE_COMPLETE, "complete") Then
		If Not Leveler_HasIncompleteQuest($QUEST_SEARCH_CURE) Then
			Out("[Step] The Search For A Cure is no longer in the log. Treating the hand-in as done.")
			Leveler_MarkQuestDone($QUEST_SEARCH_CURE)
			Return Leveler_AcceptBrotherTosai()
		EndIf
		Return False
	EndIf
	If Leveler_QuestNeedsHandIn($QUEST_SEARCH_CURE) Or Leveler_HasIncompleteQuest($QUEST_SEARCH_CURE) Then
		Out("[Step] The Search For A Cure is still in the log")
		Return False
	EndIf
	Out("[Step] The Search For A Cure complete")
	Return Leveler_AcceptBrotherTosai()
EndFunc

; Run A Master's Burden and abandon leftover Brother Tosai.
Func Leveler_Step_AMastersBurden()
	$g_s_CurrentHeader = "Quest: A Master's Burden"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Leveler_MastersBurdenDone() Then
		Out("[Step] A Master's Burden already completed")
		Return True
	EndIf

	; Previous steps end in Kaineng Center. The quest route starts at The Marketplace.
	If Map_GetMapID() = $MAP_KAINENG And Leveler_IsOutpost() Then
		If Not Leveler_Travel($MAP_MARKETPLACE) Then Return False
	EndIf

	; To Marketplace accepts #349 in Seitung. Recover here if that was skipped.
	If Not Leveler_HasQuest($QUEST_MASTERS_BURDEN) Then
		If Not Leveler_Travel($MAP_SEITUNG) Then Return False
		If Not Leveler_QuestLoop($QUEST_MASTERS_BURDEN, $XIANG_SEITUNG_X, $XIANG_SEITUNG_Y, $DIALOG_BURDEN_ACCEPT, "accept") Then Return False
	EndIf
	; Speak with Greico before the Wajjun walk. A missing quest marker is not that talk.
	If Leveler_MastersBurdenGreicoPending() Then
		If Not Leveler_MastersBurdenReachDocks() Then Return False
		If Not Leveler_MastersBurdenSpeakGreico() Then Return False
		If Map_GetMapID() = $MAP_KAINENG_DOCKS Then
			If Not Leveler_MoveAndExit($DOCKS_MARKET_X, $DOCKS_MARKET_Y, $MAP_MARKETPLACE, False) Then Return False
		EndIf
	EndIf

	; Reward-ready: hand in at Kaineng Docks.
	If Leveler_QuestReadyForReward($QUEST_MASTERS_BURDEN) Then
		Return Leveler_MastersBurdenHandIn()
	EndIf

	; Marketplace → Wajjun path → docks hand-in.
	; Seek out Brother Tosai comes later after Imperial Agent Hanjo / Search for a Cure.
	Ui_ActiveQuest($QUEST_MASTERS_BURDEN)
	Sleep(300)

	If Map_GetMapID() <> $MAP_WAJJUN Then
		If Not Leveler_GoToWajjun() Then Return False
	Else
		Leveler_PrepareForBattle()
	EndIf

	If Not Leveler_WaitUntilMapReady() Then Return False
	If Not Leveler_CacheUtilityAIForMap($MAP_WAJJUN) Then Return False

	If Not Leveler_WalkRouteTo($g_af_WajjunBurdenRoute, $TOGO_WAJJUN_X, $TOGO_WAJJUN_Y, True, "Master Togo") Then Return False
	If Not Leveler_MastersBurdenSpeakTogo() Then Return False
	If Not Leveler_WalkRouteTo($g_af_WajjunBurdenRoute, $JIA_WAJJUN_X, $JIA_WAJJUN_Y, True, "Jia") Then Return False
	If Not Leveler_MastersBurdenSpeakJia() Then Return False
	If Not Leveler_QuestReadyForReward($QUEST_MASTERS_BURDEN) Then
		Out("[Step] A Master's Burden is not ready for reward. Jia has not been spoken to.")
		Return False
	EndIf

	Return Leveler_MastersBurdenHandIn()
EndFunc

; Speak with Master Togo in Wajjun. Brother Tosai is a later quest.
Func Leveler_MastersBurdenSpeakTogo()
	If Leveler_QuestReadyForReward($QUEST_MASTERS_BURDEN) Then Return True
	Local $l_i_Attempt
	For $l_i_Attempt = 1 To 8
		If $g_b_LevelerPaused Then Return False
		If Leveler_IsWiped() Then Return False
		If Leveler_QuestReadyForReward($QUEST_MASTERS_BURDEN) Then Return True
		If Leveler_HasQuest($QUEST_MASTERS_BURDEN) Then
			Quest_RequestInfos($QUEST_MASTERS_BURDEN)
			Sleep(200)
		EndIf
		Local $l_i_Togo = Leveler_GetBurdenTogo()
		If $l_i_Togo = 0 Then
			Out("[Step] Master Togo is not at " & Round($TOGO_WAJJUN_X) & ", " & Round($TOGO_WAJJUN_Y))
			If Not Leveler_MoveTo($TOGO_WAJJUN_X, $TOGO_WAJJUN_Y, True) Then Return False
			Sleep(400)
			ContinueLoop
		EndIf
		If Not Agent_GetAgentInfo($l_i_Togo, "HasQuest") Then
			Out("[Step] Master Togo has no quest marker for A Master's Burden")
			Return True
		EndIf
		If Not Leveler_TalkAgentQuest($l_i_Togo, $QUEST_MASTERS_BURDEN, $DIALOG_BURDEN_STEP2, "step") Then
			Sleep(500)
			ContinueLoop
		EndIf
		If Leveler_HasQuest($QUEST_MASTERS_BURDEN) Then Quest_RequestInfos($QUEST_MASTERS_BURDEN)
		Sleep(400)
		$l_i_Togo = Leveler_GetBurdenTogo()
		If $l_i_Togo = 0 Or Not Agent_GetAgentInfo($l_i_Togo, "HasQuest") Then Return True
	Next
	Out("[Step] Master Togo still has the A Master's Burden marker")
	Return False
EndFunc

; Speak with Jia. A Canthan Peasant with the same model is not her.
Func Leveler_MastersBurdenSpeakJia()
	If Leveler_QuestReadyForReward($QUEST_MASTERS_BURDEN) Then Return True
	Local $l_i_Attempt
	For $l_i_Attempt = 1 To 8
		If $g_b_LevelerPaused Then Return False
		If Leveler_IsWiped() Then Return False
		If Leveler_QuestReadyForReward($QUEST_MASTERS_BURDEN) Then Return True
		Local $l_i_Jia = Leveler_GetJia()
		If $l_i_Jia = 0 Then
			Out("[Step] Jia is not near " & Round($JIA_WAJJUN_X) & ", " & Round($JIA_WAJJUN_Y))
			Local $l_f_X = $JIA_WAJJUN_X
			Local $l_f_Y = $JIA_WAJJUN_Y
			Leveler_FillQuestMarker($QUEST_MASTERS_BURDEN, $l_f_X, $l_f_Y)
			If Not Leveler_MoveTo($l_f_X, $l_f_Y, True) Then Return False
			Sleep(400)
			ContinueLoop
		EndIf
		If Not Leveler_TalkAgentQuest($l_i_Jia, $QUEST_MASTERS_BURDEN, $DIALOG_BURDEN_STEP2, "step") Then
			Sleep(500)
			ContinueLoop
		EndIf
		If Leveler_HasQuest($QUEST_MASTERS_BURDEN) Then Quest_RequestInfos($QUEST_MASTERS_BURDEN)
		Sleep(600)
		If Leveler_QuestReadyForReward($QUEST_MASTERS_BURDEN) Then
			Out("[Step] Spoke with Jia. A Master's Burden is ready for reward.")
			Return True
		EndIf
	Next
	Out("[Step] Jia did not finish A Master's Burden")
	Return False
EndFunc

; Marketplace → Kaineng Docks hand-in for #349.
Func Leveler_MastersBurdenHandIn()
	If Not Leveler_QuestReadyForReward($QUEST_MASTERS_BURDEN) And Leveler_QuestNeedsHandIn($QUEST_MASTERS_BURDEN) Then
		Out("[Step] A Master's Burden is not ready for reward. Speak with Jia before Headmaster Greico.")
		Return False
	EndIf
	If Map_GetMapID() <> $MAP_KAINENG_DOCKS Then
		If Not Leveler_Travel($MAP_MARKETPLACE) Then Return False
		If Not Leveler_MoveTo(12250, 18236, False) Then Return False
		If Not Leveler_MoveTo(10343, 20329, False) Then Return False
		If Not Map_WaitMapLoading($MAP_KAINENG_DOCKS) Then Return False
	EndIf
	If Not Leveler_QuestLoop($QUEST_MASTERS_BURDEN, 9950.00, 20033.00, $DIALOG_BURDEN_COMPLETE, "complete") Then Return False
	If Leveler_QuestNeedsHandIn($QUEST_MASTERS_BURDEN) Or Leveler_HasIncompleteQuest($QUEST_MASTERS_BURDEN) Then
		Out("[Step] A Master's Burden is still in the log")
		Return False
	EndIf
	Leveler_MarkQuestDone($QUEST_MASTERS_BURDEN)
	Out("[Step] A Master's Burden complete")
	Return True
EndFunc

; After The Search for a Cure (Hanjo → Bujo): accept Seek out Brother Tosai (#337) from Bujo.
Func Leveler_AcceptBrotherTosai()
	If Leveler_HasQuest($QUEST_BROTHER_TOSAI) Or Leveler_IsQuestDone($QUEST_BROTHER_TOSAI) Then
		Out("[Step] Seek out Brother Tosai already accepted or done")
		Return True
	EndIf
	Out("[Step] Accepting Seek out Brother Tosai from Bujo (after Hanjo / Search for a Cure)")
	If Map_GetMapID() <> $MAP_KAINENG Or Not Map_GetInstanceInfo("IsOutpost") Then
		If Not Leveler_Travel($MAP_KAINENG) Then Return False
	EndIf
	If Not Leveler_QuestLoop($QUEST_BROTHER_TOSAI, $BUJO_KAINENG_X, $BUJO_KAINENG_Y, $DIALOG_TOSAI_ACCEPT, "accept") Then Return False
	If Not Leveler_HasQuest($QUEST_BROTHER_TOSAI) And Not Leveler_IsQuestDone($QUEST_BROTHER_TOSAI) Then
		Out("[Step] Seek out Brother Tosai did not enter the log")
		Return False
	EndIf
	Out("[Step] Seek out Brother Tosai accepted")
	Return True
EndFunc

; Unlock Mox in Bukdek Byway and return to Kaineng.
Func Leveler_Step_UnlockMox()
	$g_s_CurrentHeader = "Unlock Mox"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Leveler_HasMoxUnlocked() Then
		Out("[Step] Mox is already unlocked")
		Return True
	EndIf
	If Leveler_ConfirmMoxInHeroList() Then
		Out("[Step] Mox is already on the hero list")
		Return True
	EndIf
	If Not Leveler_Travel($MAP_KAINENG) Then Return False
	Leveler_PrepareForBattle()
	If Not Leveler_MoveAndExit(3243, -4911, $MAP_BUKDEK, True) Then Return False
	If Not Leveler_MoveAndDialog(-5803.48, 18951.70, $DIALOG_UNLOCK_MOX, True) Then Return False
	Sleep(1000)
	If Not Leveler_Travel($MAP_KAINENG) Then Return False
	If Not Leveler_ConfirmMoxInHeroList() Then Return False
	Out("[Step] Mox unlocked and verified in the hero list")
	Return True
EndFunc

#EndRegion Kaineng

#Region Eye Of The North
; Boreal Station through the Punch-Out farm.

; I Feel the Earth Move needs level 10. Shing Jea usually gets there. If Kaineng
; is reached short of 10, fight in Bukdek Byway until the quest can be taken.
; Welcome to Cantha is for Tyrian and Elonian characters, so a Factions character
; uses this Kaineng fallback instead.
Func Leveler_EnsureLevel10()
	If Leveler_PlayerLevel() >= 10 Then Return True
	Out("[Step] Level " & Leveler_PlayerLevel() & " is short of 10. Fighting in Bukdek Byway for the rest.")
	If Map_GetMapID() <> $MAP_BUKDEK Then
		If Map_GetMapID() <> $MAP_KAINENG Or Not Map_GetInstanceInfo("IsOutpost") Then
			If Not Leveler_Travel($MAP_KAINENG) Then Return False
		EndIf
		Leveler_PrepareForBattle()
		If Not Leveler_MoveAndExit(3243, -4911, $MAP_BUKDEK, True) Then Return False
	Else
		Leveler_PrepareForBattle()
	EndIf
	Local $l_h_Limit = TimerInit()
	Local $l_af_Farm[2][2] = [[-5803.48, 18951.70], [-10103.00, 16493.00]]
	Local $l_i_Leg = 0
	While Leveler_PlayerLevel() < 10 And TimerDiff($l_h_Limit) < 25 * 60000
		If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
		If Map_GetMapID() <> $MAP_BUKDEK Then Return False
		Leveler_MoveTo($l_af_Farm[$l_i_Leg][0], $l_af_Farm[$l_i_Leg][1], True)
		$l_i_Leg = 1 - $l_i_Leg
	WEnd
	If Leveler_PlayerLevel() < 10 Then
		Out("[Step] Still level " & Leveler_PlayerLevel() & " after the Bukdek Byway fallback.")
		Return False
	EndIf
	Out("[Step] Level " & Leveler_PlayerLevel() & ". Eye of the North can be unlocked.")
	If Not Leveler_Travel($MAP_KAINENG) Then Return False
	Return True
EndFunc

; Take I Feel the Earth Move and walk the Tunnels to Boreal Station.
Func Leveler_Step_ToBorealStation()
	$g_s_CurrentHeader = "To Boreal Station"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Not Leveler_EnsureLevel10() Then Return False
	If Not Leveler_HasMoxUnlocked() Then
		Out("[Step] Mox is not unlocked. Finish Unlock Mox before Boreal.")
		Return False
	EndIf
	If Map_GetMapID() = $MAP_BOREAL And Map_GetInstanceInfo("IsOutpost") Then
		Out("[Step] Already at Boreal Station")
		Return True
	EndIf

	If Map_GetMapID() <> $MAP_TUNNELS Then
		If Not Leveler_Travel($MAP_KAINENG) Then Return False
		Leveler_MoveTo(3444.90, -1728.31, False)
		If Not Leveler_HasQuest($QUEST_EARTH_MOVE) Then
			If Not Leveler_QuestLoop($QUEST_EARTH_MOVE, 3747.00, -2174.00, $DIALOG_EARTH_ACCEPT, "accept") Then Return False
		EndIf
		Leveler_MoveTo(3444.90, -1728.31, False)
		Leveler_PrepareForBattle()
		If Not Leveler_MoveAndExit(3243, -4911, $MAP_BUKDEK, True) Then Return False
		If Not Leveler_QuestLoop($QUEST_EARTH_MOVE, -10103.00, 16493.00, $DIALOG_GENERIC_TALK, "step") Then
			If Map_GetMapID() <> $MAP_TUNNELS Then Map_WaitMapLoading($MAP_TUNNELS, -1, 45000)
		EndIf
		If Map_GetMapID() <> $MAP_TUNNELS Then
			If Not Map_WaitMapLoading($MAP_TUNNELS, -1, 45000) Then Return False
		EndIf
	EndIf

	If Map_GetMapID() = $MAP_TUNNELS Then
		If Not Leveler_WaitUntilMapReady() Then Return False
	EndIf

	If Not Leveler_WalkRouteTo($g_af_TunnelsRoute, 10134, 16742, True, "Tunnels road") Then Return False
	Sleep(3000)
	Leveler_SetPacifist()
	Leveler_SetHeroesBehavior(2)
	Out("[Step] Avoiding Destroyers. Running to the Boreal portal.")
	; Short runs stay on the tunnel road. A long run's simplified path leaves it.
	Local $i
	Local $l_i_Run = Leveler_NearestRouteIndexXY($g_af_TunnelsRunRoute, Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"))
	For $i = $l_i_Run To UBound($g_af_TunnelsRunRoute) - 1
		If Map_GetMapID() = $MAP_BOREAL Then ExitLoop
		If Not Leveler_RunTo($g_af_TunnelsRunRoute[$i][0], $g_af_TunnelsRunRoute[$i][1]) Then
			Leveler_SetHeroesBehavior(0)
			Return False
		EndIf
	Next
	If Map_GetMapID() <> $MAP_BOREAL Then
		If Not Leveler_RunTo(-18775, 19097) Then
			Leveler_SetHeroesBehavior(0)
			Return False
		EndIf
		Local $l_i_StartMap = Map_GetMapID()
		For $i = 1 To 10
			If Map_GetMapID() <> $l_i_StartMap Then ExitLoop
			Map_MoveLayer(-18775, 19097, Agent_GetAgentInfo(-2, "Plane"))
			Sleep(400)
		Next
		If Map_GetMapID() <> $MAP_BOREAL Then
			Sleep(8000)
			If Not Map_WaitMapLoading($MAP_BOREAL, -1, 20000) Then
				Leveler_SetHeroesBehavior(0)
				Return False
			EndIf
		EndIf
	EndIf
	Leveler_SetHeroesBehavior(0)
	Out("[Step] Arrived at Boreal Station")
	Return True
EndFunc

; Walk Ice Cliff Chasms from Boreal into Eye of the North.
Func Leveler_Step_ToEyeOfTheNorth()
	$g_s_CurrentHeader = "To Eye of the North"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Map_GetMapID() = $MAP_HOM Then
		Out("[Step] Already in the Hall of Monuments")
		Return True
	EndIf
	If Leveler_IsEotnMap() And Map_GetInstanceInfo("IsOutpost") Then
		Out("[Step] At Eye of the North. Walking into the Hall of Monuments.")
		Return Leveler_EnterHallOfMonuments()
	EndIf

	Local $l_b_JustEntered = False
	If Map_GetMapID() <> $MAP_ICE_CLIFF Then
		If Not Leveler_Travel($MAP_BOREAL) Then Return False
		; Leave and refill the party in Boreal Station. Doing that inside Ice Cliff sends party packets the client drops.
		If Not Leveler_IsOutpost() Then Return False
		Leveler_PrepareForBattle()
		If Not Leveler_MoveAndExit(4684, -27869, $MAP_ICE_CLIFF, True) Then Return False
		$l_b_JustEntered = True
	Else
		; A retry is still in the explorable. Keep the party that left Boreal.
		If Not Leveler_WaitUntilMapReady() Then Return False
	EndIf

	If Leveler_HasQuest($QUEST_AGAINST_DESTROYERS) Then
		Quest_RequestInfos($QUEST_AGAINST_DESTROYERS)
		Sleep(400)
	EndIf
	If Not Leveler_JoraSpeakDone() Then
		If Map_GetMapID() = $MAP_ICE_CLIFF Then
			If Not Leveler_WalkRouteTo($g_af_IceCliffRoute, $JORA_DESTROYERS_X, $JORA_DESTROYERS_Y, True, "Jora") Then Return False
		ElseIf Not Leveler_MoveTo($JORA_DESTROYERS_X, $JORA_DESTROYERS_Y, True) Then
			Return False
		EndIf
		If Leveler_IsEotnMap() Then Return Leveler_EnterHallOfMonuments()
		If Not Leveler_WaitIceCliffIntro($l_b_JustEntered) Then Return False
		If Not Leveler_TalkJoraAgainstDestroyers() Then Return False
	Else
		Out("[Step] Against the Destroyers is already past Jora. Continuing north.")
	EndIf
	If Leveler_IsEotnMap() Then Return Leveler_EnterHallOfMonuments()
	If Map_GetMapID() = $MAP_ICE_CLIFF Then
		If Not Leveler_WalkRouteTo($g_af_IceCliffRoute, -641.25, 2069.27, True, "Eye of the North gate") Then Return False
	EndIf
	If Leveler_IsEotnMap() Then Return Leveler_EnterHallOfMonuments()
	If Not Leveler_MoveAndExit(-641.25, 2069.27, $MAP_EOTN, True) Then Return False
	Out("[Step] Arrived at Eye of the North. Entering the Hall of Monuments.")
	Return Leveler_EnterHallOfMonuments()
EndFunc

; Eye of the North outpost. Python walks (-4416.39, 4932.36) then the portal (-5198, 5595).
Func Leveler_EnterHallOfMonuments()
	If Map_GetMapID() = $MAP_HOM Then Return True
	If Not Leveler_IsEotnMap() Then
		If Not Leveler_Travel($MAP_EOTN) Then Return False
	EndIf
	Leveler_SetPacifist()
	Out("[Step] Pathing to the Hall of Monuments portal")
	If Map_GetMapID() <> $MAP_HOM Then Leveler_OutpostMove(-4416.39, 4932.36, $MAP_HOM)
	If Map_GetMapID() = $MAP_HOM Then Return True

	Local $l_i_Attempt
	For $l_i_Attempt = 1 To 8
		If Map_GetMapID() = $MAP_HOM Then Return True
		Map_Move(-5198.00, 5595.00, 0)
		If Map_WaitMapLoading($MAP_HOM, -1, 4000) Then Return True
	Next
	If Map_GetMapID() = $MAP_HOM Then Return True
	Out("[Step] Failed to enter the Hall of Monuments from Eye of the North")
	Return False
EndFunc

; Unlock the Hall of Monuments pool.
Func Leveler_Step_UnlockEotnPool()
	$g_s_CurrentHeader = "Unlock Eye of the North Pool"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Leveler_ReachedGunnarsHold() Then
		Out("[Step] Character has entered Gunnar's Hold. Eye of the North pool is complete.")
		Return True
	EndIf
	If Leveler_HomHeroesTalked() Or Leveler_EotnPoolReady() Then
		Out("[Step] Hall of Monuments hero dialogs are done. Unlock Eye of the North Pool is complete.")
		Return True
	EndIf
	If Leveler_HasQuest($QUEST_AGAINST_DESTROYERS) Then
		Out("[Step] Against the Destroyers is in the log. Going to the Hall of Monuments.")
	Else
		Out("[Step] Against the Destroyers is not in the log yet. Pathing to the Hall of Monuments.")
	EndIf

	If Not Leveler_EnterHallOfMonuments() Then Return False

	Leveler_SetPacifist()
	; Py4GW walks to the pool before the Hall of Monuments dialogs.
	If Not Leveler_MoveTo(-6572.70, 6588.83, False) Then Return False
	; Gwen 6021 at -6583, 6672. Pool gadget 5959 is next to her — 0x64C then 0x64E.
	Out("[Step] Talking to Gwen")
	Leveler_MoveTo($GWEN_HOM_X, $GWEN_HOM_Y, False)
	If Not Leveler_TalkModel($MODEL_GWEN, $DIALOG_POOL_CINEMATIC) Then
		Leveler_MoveAndDialog($GWEN_HOM_X, $GWEN_HOM_Y, $DIALOG_POOL_CINEMATIC, False, $MODEL_GWEN)
	EndIf

	Out("[Step] Looking deep into the scrying pool")
	If Not Leveler_UseScryingPool() Then
		Out("[Step] Eye of the North pool dialog failed")
		Return False
	EndIf
	; Cinematic starts after 0x64E. Skip it, then talk to Gwen, Ogden, and Vekk.
	Leveler_WaitCinematic()
	If Map_GetMapID() <> $MAP_HOM Then Map_WaitMapLoading($MAP_HOM, -1, 30000)
	Sleep(500)

	Leveler_TalkHomHero($MODEL_GWEN, $GWEN_HOM_X, $GWEN_HOM_Y, $DIALOG_GWEN_TAPESTRY, "Gwen")
	Leveler_TalkHomHero($MODEL_GWEN, $GWEN_HOM_X, $GWEN_HOM_Y, $DIALOG_VANGUARD_STEP, "Gwen")
	Leveler_TalkHomHero($MODEL_OGDEN, $OGDEN_HOM_X, $OGDEN_HOM_Y, $DIALOG_OGDEN_ALLIES, "Ogden Stonehealer")
	Leveler_TalkHomHero($MODEL_VEKK, $VEKK_HOM_X, $VEKK_HOM_Y, $DIALOG_VEKK_ASURA, "Vekk")

	If Not Leveler_HomHeroesTalked() Then
		Out("[Step] HoM hero quests are not all in the log yet. Retrying hero dialogs next pass.")
		Return False
	EndIf
	Leveler_MarkQuestDone($QUEST_AGAINST_DESTROYERS)

	Out("[Step] Leaving the Hall of Monuments")
	If Map_GetMapID() = $MAP_HOM Then
		If Not Leveler_Travel($MAP_EOTN) Then Return False
	EndIf
	If Not Leveler_IsEotnMap() Then
		Out("[Step] Failed to reach Eye of the North from the Hall of Monuments")
		Return False
	EndIf
	If Not Leveler_TalkJoraOnIceCliff() Then Return False
	If Not Leveler_Step_ToGunnarsHold() Then Return False
	Out("[Step] Eye of the North pool unlocked. Tracking the Nornbear is in the log.")
	Return True
EndFunc

; Repeat Kilroy Punch-Out Extravaganza in Gunnar's Hold until the character is level 20.
Func Leveler_Step_FarmUntil20()
	$g_s_CurrentHeader = "Farm Until Level 20"
	Local $l_i_Level = Leveler_PlayerLevel()
	If $l_i_Level >= 20 Then
		$g_b_FarmMode = False
		$g_b_KilroyMode = False
		If Leveler_IsPunchoutMap() And Not Leveler_LeaveFarmAtLevel20() Then Return False
		Out("[Farm] Already level " & $l_i_Level)
		Return True
	EndIf

	$g_b_FarmMode = True
	$g_b_KilroyMode = True
	Out("=== " & $g_s_CurrentHeader & " (level " & $l_i_Level & ") via Punch-Out Extravaganza ===")

	If Map_GetMapID() = $MAP_NORRHART Then
		Out("[Farm] In Norrhart Domains during Punch-Out. Returning to Gunnar's Hold.")
		If Not Leveler_Travel($MAP_GUNNAR) Then
			$g_b_KilroyMode = False
			Return False
		EndIf
	EndIf

	If Map_GetMapID() <> $MAP_FRONIS Then
		If Not Leveler_HandleFronisOutpost() Then
			$g_b_KilroyMode = False
			Return False
		EndIf
	EndIf
	If Map_GetMapID() = $MAP_FRONIS Then
		If Not Leveler_RunFronisInstance() Then
			$g_b_KilroyMode = False
			Return False
		EndIf
	EndIf

	$l_i_Level = Leveler_PlayerLevel()
	Out("[Farm] End-of-run level: " & $l_i_Level)
	If $l_i_Level >= 20 Then
		$g_b_FarmMode = False
		$g_b_KilroyMode = False
		If Leveler_IsPunchoutMap() And Not Leveler_LeaveFarmAtLevel20() Then Return False
		Out("[Farm] Reached level 20")
		Return True
	EndIf
	$g_b_KilroyMode = False
	Return False
EndFunc

; Level 20 ends the farm. Leave Fronis or Kilroy, then the dispatcher advances.
Func Leveler_LeaveFarmAtLevel20()
	If Leveler_PlayerLevel() < 20 Then Return False
	If $g_b_KilroyRecovery Or (Leveler_IsPunchoutMap() And Agent_GetAgentInfo(-2, "CurrentEnergy") <= 0) Then Return False
	Local $l_i_Level = Leveler_PlayerLevel()
	Out("[Farm] Level " & $l_i_Level & ". Leaving the punch-out instance for the next step.")
	$g_b_FarmMode = False
	$g_b_KilroyMode = False
	If Map_GetMapID() = $MAP_FRONIS Or Map_GetMapID() = $MAP_KILROY Then
		If Map_GetInstanceInfo("IsLoading") Then
			If Not Leveler_WaitUntilMapReady() Then Return False
		EndIf
		If Map_GetMapID() = $MAP_FRONIS Or Map_GetMapID() = $MAP_KILROY Then
			If Not Leveler_Travel($MAP_GUNNAR) Then Return False
		EndIf
	EndIf
	Return True
EndFunc

; Walk to Kilroy Stonekin and open his dialog. Returns the agent id, or 0.
Func Leveler_OpenKilroy()
	If Map_GetInstanceInfo("IsLoading") Then Return 0
	If Map_GetMapID() <> $MAP_GUNNAR Or $g_b_LevelerWalkLeft Or (Agent_GetAgentPtr(-2) <> 0 And Agent_GetAgentInfo(-2, "IsDead")) Then
		Out("[Farm] Kilroy walk needs a settled Gunnar's Hold position before it continues.")
		If Not Leveler_SettleGunnarFarm() Then Return 0
	EndIf
	If Map_GetMapID() <> $MAP_GUNNAR Then
		Out("[Farm] Kilroy Stonekin is in Gunnar's Hold, but the current map is " & Map_GetMapID())
		Return 0
	EndIf
	Leveler_MoveTo($KILROY_NPC_X, $KILROY_NPC_Y, False)
	If Map_GetMapID() <> $MAP_GUNNAR Or $g_b_LevelerWalkLeft Then
		Out("[Farm] Walk to Kilroy Stonekin left Gunnar's Hold for map " & Map_GetMapID())
		Return 0
	EndIf
	Local $l_i_Npc = Leveler_GetAgentByModel($MODEL_KILROY)
	If $l_i_Npc = 0 Then $l_i_Npc = Leveler_GetNearestNPCAt($KILROY_NPC_X, $KILROY_NPC_Y, 500)
	If $l_i_Npc = 0 Then $l_i_Npc = Leveler_GetAgentByName("Kilroy")
	If $l_i_Npc = 0 Then
		Out("[Farm] Kilroy Stonekin not found")
		Return 0
	EndIf
	Agent_ChangeTarget($l_i_Npc)
	Sleep(150)
	Agent_GoNPC($l_i_Npc)
	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < 5000
		If Agent_GetDistance($l_i_Npc) < $LEVELER_ARRIVE_RANGE Then ExitLoop
		Sleep(100)
	WEnd
	If Agent_GetDistance($l_i_Npc) >= $LEVELER_ARRIVE_RANGE Then
		Out("[Farm] Could not reach Kilroy Stonekin")
		Return 0
	EndIf
	Sleep(700)
	Return $l_i_Npc
EndFunc

; Game_Dialog sends the packet immediately. Up to three IDs, one open conversation.
Func Leveler_SendKilroyDialogs($a_s_Label, $a_i_Dialog1, $a_i_Dialog2 = 0, $a_i_Dialog3 = 0)
	If Leveler_OpenKilroy() = 0 Then Return False
	Out($a_s_Label)
	Game_Dialog($a_i_Dialog1)
	Sleep(500)
	If $a_i_Dialog2 <> 0 Then
		Game_Dialog($a_i_Dialog2)
		Sleep(500)
	EndIf
	If $a_i_Dialog3 <> 0 Then
		Game_Dialog($a_i_Dialog3)
		Sleep(500)
	EndIf
	Return True
EndFunc

; Punch-Out Extravaganza: intro 0x835803, accept 0x835801, enter 0x85, while Kilroy's dialog is open.
Func Leveler_HandleFronisOutpost()
	If Map_GetMapID() = $MAP_NORRHART Then
		Out("[Farm] In Norrhart Domains. Returning to Gunnar's Hold before Kilroy.")
	EndIf
	If Map_GetMapID() <> $MAP_GUNNAR Then
		If Not Leveler_Travel($MAP_GUNNAR) Then Return False
	EndIf
	If Not Leveler_SettleGunnarFarm() Then Return False
	Ui_SetDifficulty(False)
	Party_LeaveGroup(True)
	Sleep(400)
	Leveler_MoveTo($KILROY_NPC_X, $KILROY_NPC_Y, False)
	If Map_GetMapID() <> $MAP_GUNNAR Or $g_b_LevelerWalkLeft Or (Agent_GetAgentPtr(-2) <> 0 And Agent_GetAgentInfo(-2, "IsDead")) Then
		Out("[Farm] Walk to Kilroy Stonekin left Gunnar's Hold or the character came back down. Waiting, then walking again.")
		If Not Leveler_SettleGunnarFarm() Then Return False
		Leveler_MoveTo($KILROY_NPC_X, $KILROY_NPC_Y, False)
		If Map_GetMapID() <> $MAP_GUNNAR Or $g_b_LevelerWalkLeft Then
			Out("[Farm] Walk to Kilroy Stonekin left Gunnar's Hold again for map " & Map_GetMapID())
			Return False
		EndIf
	EndIf
	If Leveler_QuestReadyForReward($QUEST_PUNCH_EXTRAVAGANZA) Or Quest_GetQuestInfo($QUEST_PUNCH_EXTRAVAGANZA, "IsCompleted") Then
		Out("[Farm] Claiming Punch-Out Extravaganza reward")
		If Not Leveler_SendKilroyDialogs("[Farm] Reward dialogs 0x835803 then 0x835807", $DIALOG_FRONIS_INTRO, $DIALOG_FRONIS_REWARD) Then Return False
		Sleep(800)
		; The quest is offered again only after a district change.
		Out("[Farm] Punch-Out handed in. Swapping district so the quest is available again.")
		If Map_GetInstanceInfo("IsLoading") Then
			If Not Leveler_WaitOutpostSettled($MAP_GUNNAR) Then Return False
		EndIf
		If Not Leveler_Travel($MAP_GUNNAR, True) Then Return False
		If Not Leveler_SettleGunnarFarm() Then Return False
		Leveler_MoveTo($KILROY_NPC_X, $KILROY_NPC_Y, False)
		If Map_GetMapID() <> $MAP_GUNNAR Or $g_b_LevelerWalkLeft Then
			Out("[Farm] Walk to Kilroy Stonekin left Gunnar's Hold for map " & Map_GetMapID())
			Return False
		EndIf
	EndIf

	Local $l_i_Try
	For $l_i_Try = 1 To 3
		If $g_b_LevelerPaused Then Return False
		If Map_GetMapID() = $MAP_FRONIS Or Map_GetInstanceInfo("IsLoading") Then ExitLoop
		If Not Leveler_SendKilroyDialogs("[Farm] Pickup 0x835801 and enter 0x85", $DIALOG_FRONIS_INTRO, $DIALOG_FRONIS_ACCEPT, $DIALOG_FRONIS_ENTER) Then
			Sleep(500)
			ContinueLoop
		EndIf
		Local $l_h_Wait = TimerInit()
		While Map_GetMapID() = $MAP_GUNNAR And Not Map_GetInstanceInfo("IsLoading") And TimerDiff($l_h_Wait) < 5000
			If $g_b_LevelerPaused Then Return False
			Sleep(200)
		WEnd
		If Map_GetMapID() <> $MAP_GUNNAR Or Map_GetInstanceInfo("IsLoading") Then ExitLoop
		Out("[Farm] Still in Gunnar's Hold. Sending the Fronis enter dialog again.")
		If Not Leveler_SendKilroyDialogs("[Farm] Enter dialog 0x85", $DIALOG_FRONIS_INTRO, $DIALOG_FRONIS_ENTER) Then
			Sleep(500)
			ContinueLoop
		EndIf
		$l_h_Wait = TimerInit()
		While Map_GetMapID() = $MAP_GUNNAR And Not Map_GetInstanceInfo("IsLoading") And TimerDiff($l_h_Wait) < 5000
			If $g_b_LevelerPaused Then Return False
			Sleep(200)
		WEnd
		If Map_GetMapID() <> $MAP_GUNNAR Or Map_GetInstanceInfo("IsLoading") Then ExitLoop
	Next

	If Not Leveler_WaitPunchoutInstance($MAP_FRONIS, 20000) Then
		Out("[Farm] Fronis Irontoe's Lair did not load")
		Return False
	EndIf
	Return True
EndFunc

; Clear Fronis Irontoe's Lair, take the chest, and return the Punch-Out reward.
Func Leveler_RunFronisInstance()
	If Map_GetMapID() <> $MAP_FRONIS Then Return False
	$g_b_KilroyMode = True
	If Not Leveler_WaitPunchoutInstance($MAP_FRONIS) Then Return False
	Out("[Farm] Fronis loaded. Equipping brass knuckles.")
	If Not Leveler_EquipBrassKnuckles() Then Return False
	If Not Leveler_MoveTo($FRONIS_START_X, $FRONIS_START_Y, True) Then Return False
	If Not Leveler_PrepareKilroyCombat() Then Return False
	Leveler_WaitOutOfCombat(30000)
	Leveler_LootNearby(0, 1500, 4000)

	Local $l_af_Path[10][2] = [ _
			[-15115.72, -15375.61], _
			[-11299.54, -16402.40], _
			[-7284.53, -16235.58], _
			[-4397.42, -16123.15], _
			[-1385.20, -14400.23], _
			[505.33, -14073.99], _
			[2959.12, -15991.76], _
			[5740.82, -15543.48], _
			[7157.02, -15755.44], _
			[12249.79, -16291.74] _
			]
	Local $i
	For $i = 0 To UBound($l_af_Path) - 1
		If $g_b_LevelerPaused Then Return False
		If Leveler_LeaveFarmAtLevel20() Then Return True
		If Leveler_IsWiped() And Not $g_b_KilroyMode Then Return False
		If $g_b_KilroyMode Then Leveler_HandleKilroyDeath()
		Out("[Farm] Fronis waypoint " & ($i + 1) & "/10")
		If Not Leveler_MoveTo($l_af_Path[$i][0], $l_af_Path[$i][1], True) Then
			If Leveler_PlayerLevel() >= 20 Then Return Leveler_LeaveFarmAtLevel20()
			If Map_GetMapID() <> $MAP_FRONIS Then Return True
		EndIf
		If Leveler_LeaveFarmAtLevel20() Then Return True
		Leveler_WaitOutOfCombat(30000)
		If Leveler_LeaveFarmAtLevel20() Then Return True
		Leveler_LootNearby(0, 1200, 3000)
		Local $l_h_Rest = TimerInit()
		While Agent_GetAgentInfo(-2, "HP") < 0.95 And TimerDiff($l_h_Rest) < 20000
			If $g_b_LevelerPaused Then Return False
			If $g_b_KilroyMode Then Leveler_HandleKilroyDeath()
			Sleep(400)
		WEnd
	Next

	If Leveler_LeaveFarmAtLevel20() Then Return True
	Out("[Farm] Opening the Fronis chest")
	Local $l_i_Chest = Leveler_GetNearestGadgetAt($FRONIS_CHEST_X, $FRONIS_CHEST_Y, 800)
	If $l_i_Chest <> 0 Then
		Leveler_MoveTo(Agent_GetAgentInfo($l_i_Chest, "X"), Agent_GetAgentInfo($l_i_Chest, "Y"), True)
		Local $l_h_Chest = TimerInit()
		While TimerDiff($l_h_Chest) < 5000
			If $g_b_KilroyMode Then Leveler_HandleKilroyDeath()
			Agent_GoSignpost($l_i_Chest)
			Sleep(800)
		WEnd
	EndIf
	Leveler_LootNearby(0, 2000, 10000)
	Out("[Farm] Fronis run finished. Returning to Gunnar's Hold.")
	If Not Leveler_Travel($MAP_GUNNAR) Then Return False
	Return True
EndFunc

#EndRegion Eye Of The North

#Region Post 20
; Gunnar's Hold, Kilroy, the level 20 farm, An Unwelcome Guest, and the later unlocks.

; True when bags 1-4 have no empty slot.
Func Leveler_InventoryIsFull()
	Local $l_i_Bag = 0
	Local $l_i_Slot = 0
	Return Not Leveler_FindEmptyInventorySlot($l_i_Bag, $l_i_Slot)
EndFunc

; Xunlai chest gadget in the current outpost.
Func Leveler_FindXunlaiChest()
	Local $l_i_Best = 0
	Local $l_f_Best = 20000
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $i
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		If Not Agent_GetAgentInfo($i, "IsGadgetType") Then ContinueLoop
		Local $l_s_Name = Agent_GetAgentInfo($i, "Name")
		If Not StringInStr($l_s_Name, "Xunlai") Then ContinueLoop
		If Not StringInStr($l_s_Name, "Chest") Then ContinueLoop
		Local $l_f_Dist = Agent_GetDistance($i)
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $i
		EndIf
	Next
	Return $l_i_Best
EndFunc

; Step away from Mei Ling when she is standing on the spawn.
Func Leveler_StepOffMeiLing()
	Local $l_i_Mei = Leveler_GetAgentByName("Mei Ling")
	If $l_i_Mei = 0 Then Return True
	If Agent_GetDistance($l_i_Mei) >= 280 Then Return True
	Local $l_f_MyX = Agent_GetAgentInfo(-2, "X")
	Local $l_f_MyY = Agent_GetAgentInfo(-2, "Y")
	Local $l_f_Dx = $l_f_MyX - Agent_GetAgentInfo($l_i_Mei, "X")
	Local $l_f_Dy = $l_f_MyY - Agent_GetAgentInfo($l_i_Mei, "Y")
	Local $l_f_Len = Sqrt($l_f_Dx * $l_f_Dx + $l_f_Dy * $l_f_Dy)
	If $l_f_Len < 20 Then
		$l_f_Dx = $SEITUNG_MERCHANT_X - $l_f_MyX
		$l_f_Dy = $SEITUNG_MERCHANT_Y - $l_f_MyY
		$l_f_Len = Sqrt($l_f_Dx * $l_f_Dx + $l_f_Dy * $l_f_Dy)
	EndIf
	If $l_f_Len < 1 Then Return True
	Out("[Move] Mei Ling is blocking the Seitung spawn. Stepping clear.")
	Agent_CancelAction()
	Return Leveler_StraightTo($l_f_MyX + ($l_f_Dx / $l_f_Len) * 450, $l_f_MyY + ($l_f_Dy / $l_f_Len) * 450, 140, 8000)
EndFunc

; Walk Seitung Harbor to the Xunlai chest so the character is clear of Mei Ling.
Func Leveler_LeaveSeitungSpawn()
	If $g_b_SeitungLeavingSpawn Then Return True
	If $g_b_LevelerPaused Then Return False
	If Map_GetMapID() <> $MAP_SEITUNG Or Not Leveler_IsOutpost() Then Return True
	If Not Leveler_WaitForLivePosition() Then Return False

	Local $l_i_Chest = Leveler_FindXunlaiChest()
	If $l_i_Chest <> 0 And Agent_GetDistance($l_i_Chest) < 350 Then Return True

	Local $l_b_NearSpawn = Agent_GetDistanceToXY($SEITUNG_SPAWN_X, $SEITUNG_SPAWN_Y) < $SEITUNG_SPAWN_RANGE
	Local $l_i_Mei = Leveler_GetAgentByName("Mei Ling")
	Local $l_b_NearMei = $l_i_Mei <> 0 And Agent_GetDistance($l_i_Mei) < 500
	If Not $l_b_NearSpawn And Not $l_b_NearMei And Not Leveler_InventoryIsFull() Then Return True

	$g_b_SeitungLeavingSpawn = True
	Leveler_SetPacifist()
	Leveler_StepOffMeiLing()

	$l_i_Chest = Leveler_FindXunlaiChest()
	If $l_i_Chest = 0 Then
		Out("[Move] Walking toward the Seitung Harbor merchant so the Xunlai chest comes into range")
		If Not Leveler_MoveTo($SEITUNG_MERCHANT_X, $SEITUNG_MERCHANT_Y, False) Then
			$g_b_SeitungLeavingSpawn = False
			Return False
		EndIf
		$l_i_Chest = Leveler_FindXunlaiChest()
	EndIf
	If $l_i_Chest = 0 Then
		Out("[Move] Xunlai chest not found in Seitung Harbor")
		$g_b_SeitungLeavingSpawn = False
		Return Agent_GetDistanceToXY($SEITUNG_MERCHANT_X, $SEITUNG_MERCHANT_Y) < 400
	EndIf

	Out("[Move] Walking to the Seitung Harbor Xunlai chest")
	Local $l_b_Ok = Leveler_MoveTo(Agent_GetAgentInfo($l_i_Chest, "X"), Agent_GetAgentInfo($l_i_Chest, "Y"), False)
	$g_b_SeitungLeavingSpawn = False
	Return $l_b_Ok
EndFunc

; Walk Seitung Harbor to Zunraa's shrine.
; The bell coordinate sits on a separate pathing layer, so the last stretch stops on the harbor mesh beside it.
Func Leveler_SeitungZunraaPath()
	Local $l_af_Path[9][2] = [ _
			[16602.23, 11612.10], _
			[16886.80, 9577.24], _
			[16940.28, 9860.90], _
			[19243.22, 9093.26], _
			[19840.55, 7956.64], _
			[19746.00, 7824.00], _
			[19646.00, 7651.00], _
			[19696.00, 7565.00], _
			[19721.00, 7464.00] _
			]
	Local $i
	For $i = 0 To UBound($l_af_Path) - 1
		If Not Leveler_MoveTo($l_af_Path[$i][0], $l_af_Path[$i][1], False) Then Return False
	Next
	Local $l_i_Shrine = Leveler_GetNearestGadgetAt(19642.00, 7386.00, 400, $ZEN_SHRINE_GADGET)
	If $l_i_Shrine = 0 Then
		Out("[Move] Shrine of Zunraa is not beside 19642, 7386")
		Return False
	EndIf
	Out("[Move] Ringing the Seitung Harbor Shrine of Zunraa")
	Agent_GoSignpost($l_i_Shrine)
	Sleep(800)
	Return Leveler_WaitMs(5000)
EndFunc

; Run An Unwelcome Guest (attribute quest 2) in Zen Daijun explorable.
Func Leveler_Step_AnUnwelcomeGuest()
	$g_s_CurrentHeader = "Quest: An Unwelcome Guest"
	Out("=== " & $g_s_CurrentHeader & " ===")
	$g_b_FarmMode = False
	$g_b_KilroyMode = False
	If Leveler_PlayerLevel() < 20 And Not Leveler_UnwelcomeGuestDone() Then
		Out("[Step] An Unwelcome Guest waits until level 20.")
		Return False
	EndIf
	If Leveler_HasIncompleteQuest($QUEST_OLIAS) Or Leveler_OliasReadyToTurnIn() Then
		Out("[Step] Olias is in the log. Not returning to Seitung Harbor for An Unwelcome Guest.")
		Return True
	EndIf

	If Leveler_SkipIfQuestDone($QUEST_UNWELCOME, "An Unwelcome Guest") Then Return True
	If Leveler_ShouldResumeExplorable($QUEST_UNWELCOME) Then
		Out("[Step] An Unwelcome Guest is in the log and map " & Map_GetMapID() & " is not an outpost. Resuming from here.")
	EndIf

	If Map_GetMapID() <> $MAP_ZEN_EXP Then
		If Not Leveler_Travel($MAP_SEITUNG) Then Return False
		Party_LeaveGroup(True)
		Sleep(400)
		If Not Leveler_SeitungZunraaPath() Then Return False
		If Not Leveler_HasQuest($QUEST_UNWELCOME) Then
			If Not Leveler_QuestLoop($QUEST_UNWELCOME, 0, 0, $DIALOG_UNWELCOME_ACCEPT, "accept", $MODEL_ZUNRAA) Then Return False
		EndIf
		; Heroes are not unlocked yet. Seitung fills the party with henchmen only.
		Leveler_PrepareForBattle()
		If Not Leveler_MoveAndDialog(20350.00, 9087.00, $DIALOG_ZEN_SKIP, False) Then Return False
		If Not Leveler_WaitForMap($MAP_ZEN_EXP, 30000) Then Return False
	EndIf

	; PrepareForBattle caches in Seitung Harbor. Cache_SkillBar refuses an outpost, so that
	; call returns without binding CanUse. The new Zen Daijun instance has to be cached
	; after it is explorable, or the fight walks in with an empty skill cache.
	If Not Leveler_WaitUntilMapReady() Then Return False
	Out("[Step] Zen Daijun explorable. Caching UtilityAI for An Unwelcome Guest.")
	If Not Leveler_CacheUtilityAIForMap($MAP_ZEN_EXP) Then Return False
	$g_b_ZenGuestActive = True
	Local $l_b_Tour = Leveler_UnwelcomeGuestTour()
	$g_b_ZenGuestActive = False
	If Not $l_b_Tour Then Return False
	If Not Leveler_WaitOutOfCombat(120000) Then Return False

	If Not Leveler_Travel($MAP_SEITUNG) Then Return False
	Leveler_SetPacifist()
	If Not Leveler_SeitungZunraaPath() Then Return False
	Leveler_TalkModel($MODEL_ZUNRAA, $DIALOG_UNWELCOME_COMPLETE)
	If Not Leveler_QuestLoop($QUEST_UNWELCOME, 0, 0, $DIALOG_UNWELCOME_COMPLETE, "complete", $MODEL_ZUNRAA) Then Return False
	Out("[Step] An Unwelcome Guest complete")
	Return True
EndFunc

; Walk the Py4GW Unwelcome Guest tour. Long legs mesh-walk each listed point.
; The recorded road is used when that mesh path leaves the corridor. Short miasma points are walked directly.
Func Leveler_UnwelcomeGuestTour()
	Local $l_af_Out[11][2] = [ _
			[-13959.50, 6375.26], _
			[-14567.47, 1775.31], _
			[-12310.05, 2417.60], _
			[-12071.83, 294.29], _
			[-9972.85, 4141.29], _
			[-9331.86, 7932.66], _
			[-6353.09, 9385.63], _
			[247.80, 12070.21], _
			[-8180.59, 12189.97], _
			[-9540.45, 7760.86], _
			[-5038.08, 2977.42] _
			]
	Local $i
	For $i = 0 To 10
		If Not Leveler_WalkZenGuestAuto($l_af_Out[$i][0], $l_af_Out[$i][1], True, False) Then Return False
	Next
	If Not Leveler_InteractGadgetAt(-4862.00, 3005.00, True) Then Return False
	$g_i_ZenGuestLeg = -1
	If Not Leveler_WalkZenGuestAuto(-9643.93, 7759.69, True, True) Then Return False
	If Not Leveler_WaitMs(5000) Then Return False

	If Not Leveler_WalkZenGuestSpot(-8294.21, 10061.62, False) Then Return False
	If Not Leveler_CombatBurst(5000) Then Return False
	If Not Leveler_WalkZenGuestSpot(-6473.26, 8771.21, False) Then Return False
	If Not Leveler_CombatBurst(5000) Then Return False
	If Not Leveler_WalkZenGuestSpot(-6365.32, 10234.20, False) Then Return False
	If Not Leveler_CombatBurst(5000) Then Return False
	If Not Leveler_WalkZenGuestAuto(-8655.04, -769.98, True, True) Then Return False
	If Not Leveler_WaitMs(5000) Then Return False

	If Not Leveler_WalkZenGuestSpot(-6744.75, -1842.97, False) Then Return False
	If Not Leveler_CombatBurst(10000) Then Return False
	If Not Leveler_WalkZenGuestSpot(-7720.80, -905.19, False) Then Return False
	If Not Leveler_CombatBurst(5000) Then Return False

	Local $l_af_Return[13][2] = [ _
			[-5016.76, -8800.93], _
			[3268.68, -6118.96], _
			[3808.16, -830.31], _
			[536.95, 2452.17], _
			[599.18, 12088.79], _
			[3605.82, 2336.79], _
			[5509.49, 1978.54], _
			[11313.49, 3755.03], _
			[12442.71, 8301.94], _
			[8133.23, 7540.54], _
			[15029.96, 10187.60], _
			[14062.33, 13088.72], _
			[11775.22, 11310.60] _
			]
	For $i = 0 To 12
		If Not Leveler_WalkZenGuestAuto($l_af_Return[$i][0], $l_af_Return[$i][1], True, True) Then Return False
	Next
	If Not Leveler_InteractGadgetAt(11665, 11386, True) Then Return False

	If Not Leveler_WalkZenGuestSpot(12954.96, 9288.47, False) Then Return False
	If Not Leveler_CombatBurst(5000) Then Return False
	If Not Leveler_WalkZenGuestSpot(12507.05, 11450.91, False) Then Return False
	If Not Leveler_CombatBurst(5000) Then Return False
	If Not Leveler_WalkZenGuestAuto(7709.06, 4550.47, True, True) Then Return False
	If Not Leveler_WaitMs(5000) Then Return False

	If Not Leveler_WalkZenGuestSpot(9334.25, 5746.98, False) Then Return False
	If Not Leveler_CombatBurst(5000) Then Return False
	If Not Leveler_WalkZenGuestSpot(7554.94, 6159.84, False) Then Return False
	If Not Leveler_CombatBurst(5000) Then Return False
	If Not Leveler_WalkZenGuestSpot(9242.30, 6127.45, False) Then Return False
	If Not Leveler_CombatBurst(5000) Then Return False
	If Not Leveler_WalkZenGuestAuto(4855.66, 1521.21, True, True) Then Return False
	If Not Leveler_InteractGadgetAt(4754, 1451, True) Then Return False
	If Not Leveler_WalkZenGuestAuto(2958.13, 6410.57, True, True) Then Return False

	If Not Leveler_WalkZenGuestSpot(2683.69, 8036.28, False) Then Return False
	If Not Leveler_CombatBurst(8000) Then Return False
	If Not Leveler_WalkZenGuestAuto(3366.55, -5996.11, False, True) Then Return False
	If Not Leveler_CombatBurst(10000) Then Return False
	If Not Leveler_WalkZenGuestSpot(1866.87, -5454.60, False) Then Return False
	If Not Leveler_CombatBurst(5000) Then Return False
	If Not Leveler_WalkZenGuestSpot(3322.93, -5703.29, False) Then Return False
	If Not Leveler_CombatBurst(5000) Then Return False
	If Not Leveler_WalkZenGuestSpot(1855.78, -5376.80, False) Then Return False
	If Not Leveler_CombatBurst(5000) Then Return False
	If Not Leveler_WalkZenGuestAuto(-8655.04, -769.98, True, True) Then Return False
	If Not Leveler_WalkZenGuestAuto(-7453.22, -1483.71, True, True) Then Return False
	Return True
EndFunc

; Walk Eye of the North -> Ice Cliff -> Norrhart into Gunnar's Hold.
Func Leveler_Step_ToGunnarsHold()
	$g_s_CurrentHeader = "To Gunnar's Hold"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Leveler_ReachedGunnarsHold() Then
		Out("[Step] Already at Gunnar's Hold")
		Return True
	EndIf
	If Map_GetMapID() = $MAP_GUNNAR And Map_GetInstanceInfo("IsOutpost") Then
		If Leveler_HasNornbearTracking() Then
			Out("[Step] Already at Gunnar's Hold with Tracking the Nornbear")
			Return True
		EndIf
		Out("[Step] At Gunnar's Hold but Tracking the Nornbear is missing. Returning to Ice Cliff Chasms for Jora.")
		If Not Leveler_ExitEotnToIceCliff() Then Return False
	EndIf

	If Map_GetMapID() <> $MAP_ICE_CLIFF And Map_GetMapID() <> $MAP_NORRHART Then
		If Not Leveler_ExitEotnToIceCliff() Then Return False
	EndIf

	If Map_GetMapID() = $MAP_ICE_CLIFF Then
		If Not Leveler_TalkJoraOnIceCliff() Then Return False
		Out("[Step] Tracking the Nornbear is in the quest log. Continuing to Gunnar's Hold.")
		Local $l_af_Ice[4][2] = [ _
				[2548.84, 7266.08], _
				[1233.76, 13803.42], _
				[978.88, 21837.26], _
				[-4031.0, 27872.0] _
				]
		Leveler_FollowCoords($l_af_Ice, True)
		If Not Leveler_WaitForMap($MAP_NORRHART, 45000) Then Return False
	EndIf

	If Not Leveler_MoveTo(14546.0, -6043.0, True) Then Return False
	If Not Leveler_MoveAndExit(15578, -6548, $MAP_GUNNAR, True) Then Return False
	If Not Leveler_HasNornbearTracking() Then
		Out("[Step] Arrived at Gunnar's Hold without Tracking the Nornbear")
		Return False
	EndIf
	Out("[Step] Arrived at Gunnar's Hold with Tracking the Nornbear")
	Return True
EndFunc

; AU3 Module_34: MoveAndFight to arena, then wait until map 703 ends.
Func Leveler_FinishPunchClownFight()
	Local Const $l_f_ArenaX = 19290.50
	Local Const $l_f_ArenaY = -11552.23

	Out("[Step] Fighting Punch the Clown. Staying in the instance until it ends.")
	If Not Leveler_PrepareKilroyCombat() Then Return False

	; One walk to the arena — do not restart MoveAndFight every half-second.
	Leveler_MoveAndFight($l_f_ArenaX, $l_f_ArenaY)

	Local $l_h_Timer = TimerInit()
	While Map_GetMapID() = $MAP_KILROY And Not Map_GetInstanceInfo("IsLoading") And TimerDiff($l_h_Timer) < 120000
		If $g_b_LevelerPaused Then Return False
		; The instance unloads as soon as the clown dies. A move or skill during that load crashes the client.
		If Leveler_KilroyFoeCount(1500) > 0 Then
			Leveler_HandleKilroyDeath()
			Leveler_KilroyCombatTick(1500, True)
		EndIf
		Sleep(100)
	WEnd

	If Map_GetInstanceInfo("IsLoading") Or Map_GetMapID() <> $MAP_KILROY Then
		Out("[Step] Punch the Clown ended. Waiting for Gunnar's Hold to finish loading.")
		Return Leveler_WaitOutpostSettled($MAP_GUNNAR)
	EndIf
	If Leveler_QuestReadyForReward($QUEST_PUNCH_CLOWN) Then Return Leveler_WaitOutpostSettled($MAP_GUNNAR)
	Out("[Step] Punch the Clown fight timed out.")
	Return False
EndFunc

; Punch the Clown returns to Gunnar on its own. Do not Map_TravelTo while that load is in progress.
Func Leveler_WaitOutpostSettled($a_i_MapID, $a_i_Timeout = 60000)
	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < $a_i_Timeout
		If $g_b_LevelerPaused Then Return False
		If Leveler_SettledMapMatches($a_i_MapID) And Map_GetInstanceInfo("IsOutpost") And Leveler_ClientIsReady() Then
			Sleep(1500)
			If Leveler_SettledMapMatches($a_i_MapID) And Leveler_ClientIsReady() And Not Map_GetInstanceInfo("IsLoading") Then Return True
		EndIf
		Sleep(200)
	WEnd
	Return Leveler_SettledMapMatches($a_i_MapID) And Map_GetInstanceInfo("IsOutpost") And Leveler_ClientIsReady()
EndFunc

Func Leveler_SettledMapMatches($a_i_MapID)
	If Leveler_IsKamadanMap($a_i_MapID) Then Return Leveler_IsKamadanMap()
	If Leveler_IsLionsArchMap($a_i_MapID) Then Return Leveler_IsLionsArchMap()
	Return Map_GetMapID() = $a_i_MapID
EndFunc

; One Punch the Clown dialog. A map change runs the clown fight. Staying in Gunnar's Hold means it is already done.
Func Leveler_Step_UnlockKilroy()
	$g_s_CurrentHeader = "Unlock Kilroy Stonekin"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Leveler_PlayerLevel() >= 20 Then
		Out("[Step] Already level " & Leveler_PlayerLevel() & ". Not unlocking Kilroy.")
		Return True
	EndIf
	If $g_b_PunchClownSettled Or Leveler_SkipIfQuestDone($QUEST_PUNCH_CLOWN, "Punch the Clown") Then Return True

	$g_b_KilroyMode = True

	If Map_GetMapID() = $MAP_NORRHART Then
		Out("[Step] In Norrhart Domains while unlocking Kilroy. Returning to Gunnar's Hold.")
		If Not Leveler_Travel($MAP_GUNNAR) Then
			$g_b_KilroyMode = False
			Return False
		EndIf
	EndIf

	If Map_GetMapID() = $MAP_KILROY Or (Map_GetInstanceInfo("IsLoading") And Map_GetMapID() <> $MAP_GUNNAR And Map_GetMapID() <> $MAP_FRONIS And Map_GetMapID() <> $MAP_NORRHART) Then
		Out("[Step] Already in Punch the Clown. Finishing the fight.")
		If Not Leveler_RunPunchClownInstance() Then
			$g_b_KilroyMode = False
			Return False
		EndIf
		Leveler_SettlePunchClown()
		$g_b_KilroyMode = False
		Out("[Step] Punch the Clown finished. It will not be started again.")
		Return True
	EndIf

	If Not Leveler_Travel($MAP_GUNNAR) Then
		$g_b_KilroyMode = False
		Return False
	EndIf

	Local $l_i_Before = Map_GetMapID()
	Local $l_b_Sent = False
	If Not Leveler_HasQuest($QUEST_PUNCH_CLOWN) Then
		$l_b_Sent = Leveler_SendKilroyDialogs("[Step] Punch the Clown dialog once (0x835A01, 0x84)", $DIALOG_PUNCH_ACCEPT, $DIALOG_GENERIC_TALK)
	Else
		$l_b_Sent = Leveler_SendKilroyDialogs("[Step] Punch the Clown dialog once (0x84)", $DIALOG_GENERIC_TALK)
	EndIf
	If Not $l_b_Sent Then
		$g_b_KilroyMode = False
		Return False
	EndIf

	Local $l_h_Wait = TimerInit()
	While Map_GetMapID() = $l_i_Before And Not Map_GetInstanceInfo("IsLoading") And TimerDiff($l_h_Wait) < 8000
		If $g_b_LevelerPaused Then
			$g_b_KilroyMode = False
			Return False
		EndIf
		Sleep(200)
	WEnd

	If Map_GetMapID() <> $l_i_Before Or Map_GetInstanceInfo("IsLoading") Then
		Out("[Step] Punch the Clown instance changed. Running the clown fight.")
		If Not Leveler_RunPunchClownInstance() Then
			$g_b_KilroyMode = False
			Return False
		EndIf
		Leveler_SettlePunchClown()
		$g_b_KilroyMode = False
		Out("[Step] Punch the Clown finished. It will not be started again.")
		Return True
	EndIf

	Out("[Step] Still in Gunnar's Hold. Punch the Clown is already complete. Starting Punch-Out.")
	Leveler_SettlePunchClown()
	$g_b_FarmMode = True
	If Not Leveler_HandleFronisOutpost() Then
		$g_b_KilroyMode = False
		Return False
	EndIf
	If Map_GetMapID() = $MAP_FRONIS Then
		If Not Leveler_RunFronisInstance() Then
			$g_b_KilroyMode = False
			Return False
		EndIf
	EndIf
	$g_b_KilroyMode = False
	Out("[Step] Punch-Out run finished. Punch the Clown will not be started again.")
	Return True
EndFunc

; Fight Punch the Clown, then hand the quest back in Gunnar's Hold.
Func Leveler_RunPunchClownInstance()
	If Not Leveler_WaitKilroyInstance() And Map_GetMapID() <> $MAP_KILROY Then
		Out("[Step] Punch the Clown map did not load")
		Return False
	EndIf
	Out("[Step] Equipping brass knuckles (24897)")
	If Not Leveler_EquipBrassKnuckles() Then Return False
	Sleep(3000)
	If Not Leveler_PrepareKilroyCombat() Then
		Out("[Step] Brawling skill cache failed after equipping knuckles")
		Return False
	EndIf
	If Not Leveler_FinishPunchClownFight() Then Return False
	If Not Leveler_WaitOutpostSettled($MAP_GUNNAR) Then
		If Not Leveler_ClientIsReady() Or Map_GetInstanceInfo("IsLoading") Then
			Out("[Step] Gunnar's Hold did not finish loading after Punch the Clown")
			Return False
		EndIf
		If Map_GetMapID() <> $MAP_GUNNAR Then
			If Not Leveler_Travel($MAP_GUNNAR) Then Return False
		EndIf
	EndIf
	If Leveler_HasQuest($QUEST_PUNCH_CLOWN) Then
		Leveler_QuestLoop($QUEST_PUNCH_CLOWN, 17341.00, -4796.00, $DIALOG_PUNCH_COMPLETE, "complete")
	EndIf
	Return True
EndFunc

; Take Chaos in Kryta from Kaineng and travel to Lion's Arch.
Func Leveler_Step_ToLionsArch()
	$g_s_CurrentHeader = "To Lion's Arch"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Leveler_IsLionsArchMap() And Map_GetInstanceInfo("IsOutpost") And Leveler_IsQuestDone($QUEST_CHAOS_KRYTA) Then
		Out("[Step] Already in Lion's Arch")
		Return True
	EndIf

	If Map_GetMapID() <> $MAP_BEJUNKAN And Map_GetMapID() <> $MAP_LIONS_GATE And Not Leveler_IsLionsArchMap() Then
		If Not Leveler_Travel($MAP_KAINENG) Then Return False
		Leveler_SetPacifist()
		Local $l_af_Kc[4][2] = [ _
				[3049.35, -2020.75], _
				[2739.30, -3710.67], _
				[-648.30, -3493.72], _
				[-1661.91, -636.09] _
				]
		If Not Leveler_FollowCoords($l_af_Kc, False) Then Return False
		If Not Leveler_HasQuest($QUEST_CHAOS_KRYTA) Then
			If Not Leveler_QuestLoop($QUEST_CHAOS_KRYTA, -1006.97, -817.63, $DIALOG_CHAOS_ACCEPT, "accept") Then Return False
		EndIf
		If Not Leveler_MoveAndExit(-2439, 1732, $MAP_BEJUNKAN, False) Then Return False
	EndIf

	If Map_GetMapID() = $MAP_BEJUNKAN Then
		Local $l_af_Pier[5][2] = [ _
				[-2995.68, 2077.20], _
				[-6938.10, 4286.61], _
				[-6064.40, 5300.26], _
				[-2396.20, 5260.67], _
				[-5031.77, 6001.52] _
				]
		If Not Leveler_FollowCoords($l_af_Pier, False) Then Return False
		If Not Leveler_MoveTo(-5626.17, 7017.33, False) Then Return False
		If Not Leveler_QuestLoop($QUEST_CHAOS_KRYTA, 0, 0, $DIALOG_CHAOS_STEP1, "step", $MODEL_CHAOS_STEP1) Then
			If Map_GetMapID() = $MAP_BEJUNKAN Then Return False
		EndIf
		If Map_GetMapID() = $MAP_BEJUNKAN Then
			If Not Leveler_MoveTo(-4661.13, 7479.86, False) Then Return False
			If Not Leveler_QuestLoop($QUEST_CHAOS_KRYTA, 0, 0, $DIALOG_GENERIC_TALK, "step", $MODEL_CHAOS_STEP2) Then
				If Map_GetMapID() = $MAP_BEJUNKAN Then Return False
			EndIf
		EndIf
		If Not Leveler_WaitForMap($MAP_LIONS_GATE, 45000) And Not Leveler_IsLionsArchMap() Then Return False
	EndIf

	If Map_GetMapID() = $MAP_LIONS_GATE Then
		If Not Leveler_MoveTo(-1181, 1038, False) Then Return False
		If Not Leveler_QuestLoop($QUEST_CHAOS_KRYTA, 0, 0, $DIALOG_CHAOS_STEP3, "step", $MODEL_CHAOS_STEP3) Then
			If Map_GetMapID() = $MAP_LIONS_GATE Then Return False
		EndIf
	EndIf

	If Not Leveler_Travel($MAP_LIONS_ARCH) Then Return False
	If Leveler_HasQuest($QUEST_CHAOS_KRYTA) Then
		If Not Leveler_QuestLoop($QUEST_CHAOS_KRYTA, 328.00, 9594.00, $DIALOG_CHAOS_COMPLETE, "complete") Then Return False
	EndIf
	Out("[Step] Arrived at Lion's Arch")
	Return True
EndFunc

; Take Sunspears in Cantha and travel to Kamadan.
Func Leveler_Step_ToKamadan()
	$g_s_CurrentHeader = "To Kamadan"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Leveler_IsQuestDone($QUEST_SUNSPEARS_CANTHA) Or (Not Leveler_HasQuest($QUEST_SUNSPEARS_CANTHA) And (Map_GetMapID() = $MAP_SUN_DOCKS Or Leveler_IsKamadanMap()) And Leveler_KamadanUnlocked()) Then
		If Leveler_IsKamadanMap() And Map_GetInstanceInfo("IsOutpost") Then
			Out("[Step] Sunspears in Cantha already complete")
			Return True
		EndIf
		Out("[Step] Sunspears in Cantha is complete. Traveling to Kamadan.")
		If Not Leveler_Travel($MAP_KAMADAN) Then Return False
		Return Leveler_IsKamadanMap()
	EndIf

	If Map_GetMapID() <> $MAP_BEJUNKAN And Map_GetMapID() <> $MAP_KC_SUNSPEARS And Map_GetMapID() <> $MAP_SUN_DOCKS Then
		If Not Leveler_Travel($MAP_KAINENG) Then Return False
		Local $l_ai_Hench[3] = [2, 12, 9]
		Leveler_PrepareHeroTeam($l_ai_Hench)
		Local $l_af_Kc[4][2] = [ _
				[3049.35, -2020.75], _
				[2739.30, -3710.67], _
				[-648.30, -3493.72], _
				[-1661.91, -636.09] _
				]
		If Not Leveler_FollowCoords($l_af_Kc, False) Then Return False
		If Not Leveler_HasQuest($QUEST_SUNSPEARS_CANTHA) Then
			If Not Leveler_QuestLoop($QUEST_SUNSPEARS_CANTHA, -1131.99, 818.35, $DIALOG_SUNSPEARS_ACCEPT, "accept") Then Return False
		EndIf
		If Not Leveler_MoveAndExit(-2439, 1732, $MAP_BEJUNKAN, False) Then Return False
	EndIf

	If Map_GetMapID() = $MAP_BEJUNKAN Then
		Local $l_af_Pier[5][2] = [ _
				[-2995.68, 2077.20], _
				[-6938.10, 4286.61], _
				[-6064.40, 5300.26], _
				[-2396.20, 5260.67], _
				[-5031.77, 6001.52] _
				]
		If Not Leveler_FollowCoords($l_af_Pier, False) Then Return False
		If Not Leveler_MoveTo(-5899.57, 7240.19, False) Then Return False
		If Not Leveler_QuestLoop($QUEST_SUNSPEARS_CANTHA, 0, 0, $DIALOG_SUNSPEARS_STEP1, "step", $MODEL_SUNSPEARS_NPC, $DIALOG_SUNSPEARS_MULTI) Then
			If Map_GetMapID() = $MAP_BEJUNKAN Then Return False
		EndIf
		If Not Leveler_WaitForMap($MAP_KC_SUNSPEARS, 45000) And Map_GetMapID() <> $MAP_KC_SUNSPEARS Then Return False
	EndIf

	If Map_GetMapID() = $MAP_KC_SUNSPEARS Then
		Local $l_af_A[3][2] = [[-1712.16, -700.23], [-907.97, -2862.29], [742.42, -4167.73]]
		If Not Leveler_FollowCoords($l_af_A, True) Then Return False
		If Not Leveler_WaitMs(10000) Then Return False
		Local $l_af_B[3][2] = [[1352.94, -3694.75], [2547.49, -3667.82], [2541.67, -2582.88]]
		If Not Leveler_FollowCoords($l_af_B, True) Then Return False
		If Not Leveler_WaitMs(10000) Then Return False
		If Not Leveler_MoveTo(1990.27, -1636.21, True) Then Return False
		If Not Leveler_WaitMs(15000) Then Return False
		Local $l_af_C[2][2] = [[2651.48, -3750.63], [3355.63, -2151.82]]
		If Not Leveler_FollowCoords($l_af_C, True) Then Return False
		If Not Leveler_WaitMs(10000) Then Return False
		If Not Leveler_MoveTo(4565.37, -1630.73, True) Then Return False
		If Not Leveler_WaitMs(15000) Then Return False
		Local $l_af_D[3][2] = [[2951.07, -723.50], [2875.84, 488.42], [1354.73, 583.06]]
		If Not Leveler_FollowCoords($l_af_D, True) Then Return False
		If Not Leveler_WaitForMap($MAP_BEJUNKAN, 45000) Then Return False
	EndIf

	If Map_GetMapID() = $MAP_BEJUNKAN Then
		If Not Leveler_WaitMs(2000) Then Return False
		If Not Leveler_QuestLoop($QUEST_SUNSPEARS_CANTHA, 0, 0, $DIALOG_GENERIC_TALK, "step", $MODEL_SUNSPEARS_NPC) Then
			If Map_GetMapID() = $MAP_BEJUNKAN Then Return False
		EndIf
		If Not Leveler_WaitForMap($MAP_SUN_DOCKS, 45000) Then Return False
	EndIf

	If Map_GetMapID() = $MAP_SUN_DOCKS Then
		If Not Leveler_WaitMs(2000) Then Return False
		If Not Leveler_QuestLoop($QUEST_SUNSPEARS_CANTHA, 0, 0, $DIALOG_SUNSPEARS_COMPLETE, "complete", $MODEL_SUNSPEARS_COMPLETE) Then Return False
	EndIf
	Out("[Step] Arrived toward Kamadan")
	Return True
EndFunc

; Unlock Consulate Docks from Kamadan.
Func Leveler_Step_ToConsulateDocks()
	$g_s_CurrentHeader = "To Consulate Docks"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Map_GetMapID() = $MAP_DOCKS And Map_GetInstanceInfo("IsOutpost") Then
		Out("[Step] Already at Consulate Docks")
		Return True
	EndIf

	If Map_GetMapID() <> $MAP_CONSULATE Then
		; Sunspears already ends in Elona. Continue from Sun Docks or Kamadan.
		If Not Leveler_IsKamadanMap() Then
			If Map_GetMapID() = $MAP_SUN_DOCKS Or Leveler_KamadanUnlocked() Or Leveler_IsQuestDone($QUEST_SUNSPEARS_CANTHA) Then
				If Not Leveler_Travel($MAP_KAMADAN) Then Return False
			Else
				If Not Leveler_Travel($MAP_KAINENG) Then Return False
				Party_LeaveGroup(True)
				Sleep(300)
				If Not Leveler_Travel($MAP_KAMADAN) Then Return False
			EndIf
		EndIf
		If Not Leveler_IsKamadanMap() Then Return False
		If Not Leveler_MoveTo(-8075.89, 14592.47, False) Then Return False
		If Not Leveler_MoveTo(-6743.29, 16663.21, False) Then Return False
		If Not Leveler_MoveAndExit(-5271.00, 16740.00, $MAP_CONSULATE, False) Then Return False
	EndIf

	If Not Leveler_MoveAndDialog(-4631.86, 16711.79, $DIALOG_UNLOCK_DOCKS, False) Then Return False
	If Not Leveler_WaitForMap($MAP_DOCKS, 30000) Then Return False
	Out("[Step] Arrived at Consulate Docks")
	Return True
EndFunc

; Already in Lion's Arch with the quest in the log: walk to Figo and continue. Do not go to the docks or Kamadan.
Func Leveler_OliasContinueAtFigo()
	If Leveler_IsLionsArchMap() And Leveler_IsOutpost() And Leveler_HasQuest($QUEST_OLIAS) And Not Leveler_QuestReadyForReward($QUEST_OLIAS) Then
		Return True
	EndIf
	Return False
EndFunc

; Open Figo and send 0x84 while that window is open. Same ID as the Python leveler step.
; Ui_Dialog only queues the packet, so the window was already closed when the ID went out.
Func Leveler_SendLionguardFigoDialogs($a_f_X, $a_f_Y)
	Local $l_i_Figo = Leveler_GetAgentByName("Figo")
	If $l_i_Figo = 0 Then $l_i_Figo = Leveler_ResolveTalkNpc($a_f_X, $a_f_Y)
	If $l_i_Figo = 0 Then
		Out("[Step] Lionguard Figo not found")
		Return False
	EndIf
	Agent_ChangeTarget($l_i_Figo)
	Sleep(150)
	Agent_GoNPC($l_i_Figo)
	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < 5000
		If Agent_GetDistance($l_i_Figo) < $LEVELER_ARRIVE_RANGE Then ExitLoop
		Sleep(100)
	WEnd
	If Agent_GetDistance($l_i_Figo) >= $LEVELER_ARRIVE_RANGE Then
		Out("[Step] Could not reach Lionguard Figo")
		Return False
	EndIf
	Sleep(400)
	Out("[Step] Lionguard Figo dialog 0x84")
	Game_Dialog($DIALOG_OLIAS_FIGO)
	Sleep(400)
	Return True
EndFunc

; Walk to Lionguard Figo and send 0x84.
Func Leveler_TalkToLionguardFigo()
	Local $l_f_FigoX = -1137.00
	Local $l_f_FigoY = 2501.00
	Out("[Step] Walking to Lionguard Figo to continue All for One and One for Justice.")
	If Not Leveler_IsLionsArchMap() Then
		Party_LeaveGroup(True)
		Sleep(300)
		If Not Leveler_Travel($MAP_LIONS_ARCH) Then Return False
	EndIf
	Local $l_ai_Hench[1] = [1]
	Leveler_PrepareHeroTeam($l_ai_Hench)
	If Leveler_IsLionsArchMap() And Agent_GetDistanceToXY($l_f_FigoX, $l_f_FigoY) < 600 Then
		Out("[Step] Already near Lionguard Figo. Skipping the walk.")
	Else
		If Not Leveler_MoveTo(1413.11, 9255.51, False) Then Return False
		If Not Leveler_MoveTo(242.96, 6130.82, False) Then Return False
		If Not Leveler_MoveTo($l_f_FigoX, $l_f_FigoY, False) Then Return False
	EndIf
	If Not Leveler_SendLionguardFigoDialogs($l_f_FigoX, $l_f_FigoY) Then
		If Leveler_IsLionsArchMap() Then Return False
	EndIf
	If Not Leveler_WaitForMap($MAP_BLOODSTONE_FEN, 45000) And Map_GetMapID() <> $MAP_BLOODSTONE_FEN Then Return False
	Return True
EndFunc

; Run the Olias unlock quest from Consulate Docks.
Func Leveler_Step_UnlockOlias()
	$g_s_CurrentHeader = "Unlock Olias"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If Leveler_HasOliasUnlocked() Then
		Out("[Step] Olias is already on the hero list")
		Return True
	EndIf
	If Leveler_SkipIfQuestDone($QUEST_OLIAS, "All for One and One for Justice") Then
		If Leveler_ConfirmOliasInHeroList() Then Return True
	EndIf

	If Leveler_OliasContinueAtFigo() Then
		Out("[Step] Already in Lion's Arch. All for One and One for Justice is in the quest log.")
		If Not Leveler_TalkToLionguardFigo() Then Return False
	Else
		If Leveler_OliasReadyToTurnIn() Or Leveler_IsKamadanMap() Then
			Return Leveler_OliasReturnToKamadan()
		EndIf

		If Not Leveler_HasQuest($QUEST_OLIAS) Then
			If Not Leveler_Travel($MAP_DOCKS) Then Return False
			If Not Leveler_QuestLoop($QUEST_OLIAS, -2367.00, 16796.00, $DIALOG_OLIAS_ACCEPT, "accept") Then Return False
		EndIf

		If Map_GetMapID() <> $MAP_BLOODSTONE_FEN Then
			If Not Leveler_TalkToLionguardFigo() Then Return False
		EndIf
	EndIf

	If Map_GetMapID() = $MAP_BLOODSTONE_FEN Then
		If Not Leveler_WaitMs(3000) Then Return False
		If Not Leveler_QuestLoop($QUEST_OLIAS, 5117.00, 10515.00, $DIALOG_OLIAS_STEP2, "step") Then
			Out("[Step] Olias step 2 dialog failed; continuing the path")
		EndIf
		If Not Leveler_MoveTo(8518.10, 9309.66, True) Then Return False
		If Not Leveler_MoveTo(8067.40, 5703.23, True) Then Return False
		If Not Leveler_MoveTo(5657.20, 4485.55, True) Then Return False
		If Not Leveler_MoveTo(4461.65, -710.88, True) Then Return False
		If Not Leveler_MoveTo(10750, 2100, True) Then Return False
		Leveler_WaitMs(20000)
		$g_b_OliasFenDone = True
		If Map_GetMapID() = $MAP_BLOODSTONE_FEN Then
			If Not Leveler_WaitForMap($MAP_LIONS_ARCH, 60000) Then
				Out("[Step] Bloodstone Fen did not dump to Lion's Arch. Traveling to Kamadan anyway.")
			EndIf
		EndIf
	EndIf

	Return Leveler_OliasReturnToKamadan()
EndFunc

; Travel to Kamadan and hand in All for One and One for Justice.
Func Leveler_OliasReturnToKamadan()
	$g_b_OliasFenDone = True
	Out("[Step] Quest updated. Returning to Kamadan.")
	If Map_GetMapID() = $MAP_BLOODSTONE_FEN Then
		If Not Leveler_WaitForMap($MAP_LIONS_ARCH, 30000) Then
			Out("[Step] Leaving Bloodstone Fen to travel to Kamadan")
		EndIf
	EndIf
	Party_LeaveGroup(True)
	Sleep(300)
	If Not Leveler_Travel($MAP_KAMADAN) Then Return False
	If Not Leveler_MoveTo(-8149.02, 14900.65, False) Then Return False
	If Not Leveler_QuestLoop($QUEST_OLIAS, -6480.00, 16331.00, $DIALOG_OLIAS_COMPLETE, "complete") Then Return False
	; The reward can still be closing. Party packets during that window 007.
	Leveler_WaitOutpostSettled($MAP_KAMADAN, 20000)
	If Not Leveler_ConfirmOliasInHeroList() Then Return False
	Out("[Step] Olias unlocked")
	Return True
EndFunc

; HelpTools MoveTo: Map_Move with a random offset, then wait until close or blocked.
Func Leveler_HelpToolsMoveTo($a_f_X, $a_f_Y, $a_i_Random = 50)
	If Leveler_IsOutpost() Then
		$g_i_OutpostUnstickTries = 0
		Leveler_OutpostStuckReset()
	EndIf
	Local $l_i_Blocked = 0
	Local $l_i_MapLoading = Map_GetInstanceInfo("Type")
	Local $l_i_MapLoadingOld
	Local $l_f_DestX = $a_f_X + Random(-$a_i_Random, $a_i_Random)
	Local $l_f_DestY = $a_f_Y + Random(-$a_i_Random, $a_i_Random)
	Map_Move($l_f_DestX, $l_f_DestY, 0)
	Do
		Sleep(100)
		If Agent_GetAgentInfo(-2, "IsDead") Then ExitLoop
		$l_i_MapLoadingOld = $l_i_MapLoading
		$l_i_MapLoading = Map_GetInstanceInfo("Type")
		If $l_i_MapLoading <> $l_i_MapLoadingOld Then ExitLoop
		If Leveler_OutpostUnstickIfNeeded() Then
			$l_i_Blocked = 0
			$l_f_DestX = $a_f_X + Random(-$a_i_Random, $a_i_Random)
			$l_f_DestY = $a_f_Y + Random(-$a_i_Random, $a_i_Random)
			Map_Move($l_f_DestX, $l_f_DestY, 0)
			ContinueLoop
		EndIf
		If Agent_GetAgentInfo(-2, "MoveX") = 0 And Agent_GetAgentInfo(-2, "MoveY") = 0 Then
			$l_i_Blocked += 1
			$l_f_DestX = $a_f_X + Random(-$a_i_Random, $a_i_Random)
			$l_f_DestY = $a_f_Y + Random(-$a_i_Random, $a_i_Random)
			Map_Move($l_f_DestX, $l_f_DestY, 0)
		EndIf
	Until Agent_GetDistanceToXY($l_f_DestX, $l_f_DestY) < 25 Or $l_i_Blocked > 14
EndFunc

; Nearest living NPC to a coordinate. HelpTools uses this at the Profession Changer.
Func Leveler_HelpToolsNearestNpc($a_f_X, $a_f_Y)
	Local $l_i_Best = 0
	Local $l_f_Best = -1
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $i
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		If Not Agent_GetAgentInfo($i, "IsNPC") Then ContinueLoop
		If Agent_GetAgentInfo($i, "IsDead") Then ContinueLoop
		Local $l_f_Dx = Agent_GetAgentInfo($i, "X") - $a_f_X
		Local $l_f_Dy = Agent_GetAgentInfo($i, "Y") - $a_f_Y
		Local $l_f_Dist = $l_f_Dx * $l_f_Dx + $l_f_Dy * $l_f_Dy
		If $l_f_Best < 0 Or $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $i
		EndIf
	Next
	Return $l_i_Best
EndFunc

; HelpTools SendProfessionDialog travel. Map_TravelTo, then confirm the Great Temple map.
Func Leveler_HelpToolsTravelGtob()
	If Map_GetMapID() = $MAP_GTOB Then Return True
	Out("Dialog: traveling to Great Temple of Balthazar...")
	If Not Map_TravelTo($MAP_GTOB) Then
		Out("Dialog: travel failed")
		Return False
	EndIf
	If Not Leveler_WaitUntilMapReady() Then Return False
	If Map_GetMapID() <> $MAP_GTOB Then
		Out("Dialog: travel failed")
		Return False
	EndIf
	Return True
EndFunc

; HelpTools Profession Changer dialog: walk to (-3071, -7258), nearest NPC, GoNPC, then Ui_Dialog.
Func Leveler_SendProfessionChangerDialog($a_i_Dialog)
	If Not Leveler_HelpToolsTravelGtob() Then Return False
	Leveler_HelpToolsMoveTo($GTOB_CHANGER_X, $GTOB_CHANGER_Y, $GTOB_CHANGER_RANDOM)
	Local $l_i_Npc = Leveler_HelpToolsNearestNpc($GTOB_CHANGER_X, $GTOB_CHANGER_Y)
	If $l_i_Npc = 0 Then
		Out("Dialog: NPC not found")
		Return False
	EndIf
	Agent_GoNPC($l_i_Npc)
	Other_PingSleep(200)
	Ui_Dialog($a_i_Dialog)
	Out("Dialog sent : 0x" & Hex($a_i_Dialog, 3))
	Return True
EndFunc

; Send the Profession Changer dialog for every profession except the primary.
Func Leveler_SendProfessionChangerDialogs()
	Local $l_i_Prof = Leveler_PrimaryProfession()
	Local $l_ai_All[10] = [ _
			$DIALOG_PROF_WARRIOR, _
			$DIALOG_PROF_RANGER, _
			$DIALOG_PROF_MONK, _
			$DIALOG_PROF_NECRO, _
			$DIALOG_PROF_MESMER, _
			$DIALOG_PROF_ELE, _
			$DIALOG_PROF_ASSASSIN, _
			$DIALOG_PROF_RIT, _
			$DIALOG_PROF_PARA, _
			$DIALOG_PROF_DERV _
			]
	Local $l_ai_Skip[10] = [ _
			$GC_I_PROFESSION_WARRIOR, _
			$GC_I_PROFESSION_RANGER, _
			$GC_I_PROFESSION_MONK, _
			$GC_I_PROFESSION_NECROMANCER, _
			$GC_I_PROFESSION_MESMER, _
			$GC_I_PROFESSION_ELEMENTALIST, _
			$GC_I_PROFESSION_ASSASSIN, _
			$GC_I_PROFESSION_RITUALIST, _
			$GC_I_PROFESSION_PARAGON, _
			$GC_I_PROFESSION_DERVISH _
			]
	Local $i
	For $i = 0 To 9
		If $l_ai_Skip[$i] = $l_i_Prof Then ContinueLoop
		If Not Leveler_SendProfessionChangerDialog($l_ai_All[$i]) Then Return False
	Next
	Return True
EndFunc

; Unlock leftover secondary professions at the Great Temple Profession Changer.
Func Leveler_Step_UnlockSecondaryProfs()
	$g_s_CurrentHeader = "Unlock Remaining Secondary Professions"
	Out("=== " & $g_s_CurrentHeader & " ===")
	If $g_b_SecondaryProfsTalked Then
		Out("[Step] Profession Changer dialogs were already sent.")
		Leveler_MarkProfessionUnlockDone()
		Return True
	EndIf
	Out("[Step] Traveling to the Great Temple of Balthazar for the Profession Changer.")
	If Not Leveler_HelpToolsTravelGtob() Then Return False
	Item_WithdrawGold(5000)
	Sleep(400)
	If Not Leveler_SendProfessionChangerDialogs() Then Return False
	$g_b_SecondaryProfsTalked = True
	Out("[Step] Profession Changer dialogs sent at the Great Temple of Balthazar.")
	Leveler_MarkProfessionUnlockDone()
	Return True
EndFunc

#EndRegion Post 20
