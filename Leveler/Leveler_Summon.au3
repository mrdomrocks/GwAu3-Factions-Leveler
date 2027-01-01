#include-once

; Consumables tab. Fire Imp is the only summon offered. It is used in an explorable or mission while it is not already out.
; Fire Imp comes from the Igneous Summoning Stone. That stone is only usable below level 20.
; /bonus is posted in chat in town. A newer account receives the stone. An older account receives the bonus weapons
; listed at https://wiki.guildwars.com/wiki/Bonus_item, and the stone only when that account unlocked it.
; Weapons added by that /bonus are destroyed. The Igneous Summoning Stone stays.

Global Const $LEVELER_FIRE_IMP_MODEL = 513
Global Const $LEVELER_SUMMON_POLL_MS = 4000
Global Const $LEVELER_SUMMON_RETRY_MS = 20000
Global Const $LEVELER_SUMMON_BONUS_MS = 8000
Global Const $LEVELER_SUMMON_SETTINGS = @ScriptDir & "\Settings.ini"

Global $g_h_FireImpCheckbox = 0
Global $g_b_FireImpOn = False
Global $g_h_SummonPoll = 0
Global $g_h_SummonRetry = 0
Global $g_h_SummonBonus = 0
Global $g_b_SummonBonusPosted = False
Global $g_i_SummonBonusTries = 0
Global $g_b_SummonBonusSettled = False
Global $g_s_SummonBagIdsBefore = "|"
Global $g_i_SummonMap = 0
Global $g_s_SummonNoted = "|"
Global $g_b_SummonBusy = False
Global $g_ai_SummonOurs[0]
Global $g_i_SummonOursMap = 0

Func Leveler_SummonCreateGui()
	GUICtrlCreateLabel("Tick Fire Imp to use that summon in explorables and missions while no Fire Imp of yours is out.", 24, 168, 580, 32)
	$g_h_FireImpCheckbox = GUICtrlCreateCheckbox("Fire Imp", 24, 204, 160, 22)
	GUICtrlSetOnEvent($g_h_FireImpCheckbox, "GuiButtonHandler")
	GUICtrlSetTip($g_h_FireImpCheckbox, "Uses the Igneous Summoning Stone. The stone works only below level 20.")
	If IniRead($LEVELER_SUMMON_SETTINGS, "Run", "Summon", "None") = "Fire Imp" Then
		GUICtrlSetState($g_h_FireImpCheckbox, $GUI_CHECKED)
	EndIf
	GUICtrlCreateLabel("Fire Imp uses the Igneous Summoning Stone. That stone only works below level 20. " & _
			"If it is missing, /bonus is posted in chat while in town. A newer account receives the stone. " & _
			"An older account receives bonus weapons, and the stone only when that account unlocked it. " & _
			"Bonus weapons added by that /bonus are destroyed, and the Igneous Summoning Stone stays.", 24, 236, 580, 72)
	Leveler_SummonRead()
EndFunc

Func Leveler_SummonRead()
	If $g_h_FireImpCheckbox = 0 Then Return
	$g_b_FireImpOn = GetChecked($g_h_FireImpCheckbox)
EndFunc

Func Leveler_SummonSave()
	Leveler_SummonRead()
	Local $l_s_Saved = "None"
	If $g_b_FireImpOn Then $l_s_Saved = "Fire Imp"
	IniWrite($LEVELER_SUMMON_SETTINGS, "Run", "Summon", $l_s_Saved)
	$g_h_SummonPoll = 0
	$g_h_SummonRetry = 0
	$g_h_SummonBonus = 0
	$g_b_SummonBonusPosted = False
	$g_i_SummonBonusTries = 0
	$g_b_SummonBonusSettled = False
	$g_s_SummonBagIdsBefore = "|"
	If $g_b_FireImpOn Then
		Out("Fire Imp is on.")
	Else
		Out("Fire Imp is off.")
	EndIf
EndFunc

Func Leveler_SummonNote($a_s_Key)
	If StringInStr($g_s_SummonNoted, "|" & $a_s_Key & "|") Then Return False
	$g_s_SummonNoted &= $a_s_Key & "|"
	Return True
EndFunc

Func Leveler_SummonCheckMap()
	Local $l_i_Map = Map_GetMapID()
	If $l_i_Map = $g_i_SummonMap Then Return
	$g_i_SummonMap = $l_i_Map
	$g_s_SummonNoted = "|"
	$g_h_SummonRetry = 0
	Local $l_a_None[0]
	$g_ai_SummonOurs = $l_a_None
	$g_i_SummonOursMap = $l_i_Map
EndFunc

; Living party others that belong to us. Mission escorts are in the same list and have no owner.
Func Leveler_SummonPartyIds()
	Local $l_a_Out[0]
	Local $l_p_Others = Party_GetMyPartyInfo("ArrayOthersPartyMember")
	Local $l_i_Count = Party_GetMyPartyInfo("ArrayOthersPartyMemberSize")
	If $l_p_Others = 0 Or $l_i_Count <= 0 Then Return $l_a_Out
	Local $l_i_Me = Agent_GetMyID()
	Local $i
	For $i = 0 To $l_i_Count - 1
		Local $l_i_Agent = Memory_Read($l_p_Others + ($i * 4), "long")
		If $l_i_Agent <= 0 Then ContinueLoop
		If Agent_GetAgentPtr($l_i_Agent) = 0 Then ContinueLoop
		If Agent_GetAgentInfo($l_i_Agent, "Allegiance") <> $GC_I_ALLEGIANCE_NPC Then ContinueLoop
		If Agent_GetAgentInfo($l_i_Agent, "IsDead") Or Agent_GetAgentInfo($l_i_Agent, "HP") <= 0 Then ContinueLoop
		If Agent_GetAgentInfo($l_i_Agent, "Owner") <> $l_i_Me Then ContinueLoop
		ReDim $l_a_Out[UBound($l_a_Out) + 1]
		$l_a_Out[UBound($l_a_Out) - 1] = $l_i_Agent
	Next
	Return $l_a_Out
EndFunc

Func Leveler_SummonHasFireImp()
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $i
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		If Agent_GetAgentInfo($i, "PlayerNumber") <> $LEVELER_FIRE_IMP_MODEL Then ContinueLoop
		If Agent_GetAgentInfo($i, "Allegiance") <> $GC_I_ALLEGIANCE_NPC Then ContinueLoop
		If Agent_GetAgentInfo($i, "IsDead") Or Agent_GetAgentInfo($i, "HP") <= 0 Then ContinueLoop
		Local $l_i_Owner = Agent_GetAgentInfo($i, "Owner")
		If $l_i_Owner <> 0 And $l_i_Owner <> Agent_GetMyID() Then ContinueLoop
		Return True
	Next
	Return False
EndFunc

Func Leveler_SummonHasLiving()
	If Map_GetMapID() <> $g_i_SummonOursMap Then
		Local $l_a_None[0]
		$g_ai_SummonOurs = $l_a_None
		$g_i_SummonOursMap = Map_GetMapID()
	EndIf
	If Leveler_SummonHasFireImp() Then Return True
	Local $l_a_Now = Leveler_SummonPartyIds()
	If UBound($l_a_Now) > 0 Then Return True
	Local $i, $j
	For $i = 0 To UBound($g_ai_SummonOurs) - 1
		For $j = 0 To UBound($l_a_Now) - 1
			If $g_ai_SummonOurs[$i] = $l_a_Now[$j] Then Return True
		Next
		If Agent_GetAgentPtr($g_ai_SummonOurs[$i]) = 0 Then ContinueLoop
		If Agent_GetAgentInfo($g_ai_SummonOurs[$i], "IsDead") Then ContinueLoop
		If Agent_GetAgentInfo($g_ai_SummonOurs[$i], "HP") <= 0 Then ContinueLoop
		Return True
	Next
	Return False
EndFunc

Func Leveler_SummonNoteNew($a_a_Before)
	Local $l_a_Now = Leveler_SummonPartyIds()
	Local $i, $j
	For $i = 0 To UBound($l_a_Now) - 1
		Local $l_b_Was = False
		For $j = 0 To UBound($a_a_Before) - 1
			If $a_a_Before[$j] = $l_a_Now[$i] Then $l_b_Was = True
		Next
		If $l_b_Was Then ContinueLoop
		ReDim $g_ai_SummonOurs[UBound($g_ai_SummonOurs) + 1]
		$g_ai_SummonOurs[UBound($g_ai_SummonOurs) - 1] = $l_a_Now[$i]
	Next
	$g_i_SummonOursMap = Map_GetMapID()
EndFunc

Func Leveler_SummonCanFight()
	If Not $g_b_BotCoreInitialized Or $g_b_LevelerPaused Then Return False
	If Map_GetInstanceInfo("IsLoading") Then Return False
	If Not Leveler_InFightInstance() Then Return False
	If Agent_GetAgentPtr(-2) = 0 Or Agent_GetAgentInfo(-2, "IsDead") Then Return False
	If Leveler_IsWiped() Then Return False
	Return True
EndFunc

Func Leveler_SummonHasFireImpStone()
	Return Item_GetBagsItembyModelID($GC_I_MODELID_IGNEOUS_SUMMONING_STONE) <> 0
EndFunc

; Bonus items are customized and cannot be sold. The wiki list is weapons, apart from the Igneous Summoning Stone.
Func Leveler_SummonIsBonusWeapon($a_p_Item)
	If $a_p_Item = 0 Then Return False
	If Item_GetItemInfoByPtr($a_p_Item, "Value") <> 0 Then Return False
	If Item_GetItemInfoByPtr($a_p_Item, "Customized") = 0 Then Return False
	Switch Item_GetItemInfoByPtr($a_p_Item, "ItemType")
		Case $GC_I_TYPE_AXE, $GC_I_TYPE_BOW, $GC_I_TYPE_OFFHAND, $GC_I_TYPE_HAMMER, $GC_I_TYPE_WAND, _
				$GC_I_TYPE_SHIELD, $GC_I_TYPE_STAFF, $GC_I_TYPE_SWORD, $GC_I_TYPE_DAGGERS, _
				$GC_I_TYPE_SCYTHE, $GC_I_TYPE_SPEAR
			Return True
	EndSwitch
	Return False
EndFunc

Func Leveler_SummonBagIdSnapshot()
	Local $l_s_Ids = "|"
	Local $l_ai_Bags[4] = [$GC_I_INVENTORY_BACKPACK, $GC_I_INVENTORY_BELT_POUCH, $GC_I_INVENTORY_BAG1, $GC_I_INVENTORY_BAG2]
	Local $b, $i
	For $b = 0 To 3
		Local $l_ap_Items = Item_GetBagItemArray($l_ai_Bags[$b])
		If Not IsArray($l_ap_Items) Then ContinueLoop
		For $i = 1 To $l_ap_Items[0]
			$l_s_Ids &= Item_GetItemInfoByPtr($l_ap_Items[$i], "ItemID") & "|"
		Next
	Next
	Return $l_s_Ids
EndFunc

; Destroy bonus weapons that were not in the bags before /bonus. The Igneous Summoning Stone is left in place.
; Weapons already in the bags stay, because starter weapons are also customized and cannot be sold.
Func Leveler_SummonDestroyNewBonusWeapons()
	Local $l_ai_Destroy[1] = [0]
	Local $l_ai_Bags[4] = [$GC_I_INVENTORY_BACKPACK, $GC_I_INVENTORY_BELT_POUCH, $GC_I_INVENTORY_BAG1, $GC_I_INVENTORY_BAG2]
	Local $b, $i
	For $b = 0 To 3
		Local $l_ap_Items = Item_GetBagItemArray($l_ai_Bags[$b])
		If Not IsArray($l_ap_Items) Then ContinueLoop
		For $i = 1 To $l_ap_Items[0]
			Local $l_p_Item = $l_ap_Items[$i]
			If Item_GetItemInfoByPtr($l_p_Item, "ModelID") = $GC_I_MODELID_IGNEOUS_SUMMONING_STONE Then ContinueLoop
			If Item_GetItemInfoByPtr($l_p_Item, "Equipped") <> 0 Then ContinueLoop
			If Not Leveler_SummonIsBonusWeapon($l_p_Item) Then ContinueLoop
			Local $l_i_Item = Item_GetItemInfoByPtr($l_p_Item, "ItemID")
			If $l_i_Item = 0 Then ContinueLoop
			If StringInStr($g_s_SummonBagIdsBefore, "|" & $l_i_Item & "|") Then ContinueLoop
			$l_ai_Destroy[0] += 1
			ReDim $l_ai_Destroy[$l_ai_Destroy[0] + 1]
			$l_ai_Destroy[$l_ai_Destroy[0]] = $l_i_Item
		Next
	Next
	For $i = 1 To $l_ai_Destroy[0]
		Item_DestroyItem($l_ai_Destroy[$i])
		Sleep(200)
	Next
	Return $l_ai_Destroy[0]
EndFunc

; In town, post /bonus when Fire Imp is selected and the Igneous Summoning Stone is missing.
; New accounts receive the stone. Older accounts receive bonus weapons, and the stone only if it was unlocked.
; Bonus weapons added by that command are destroyed. The stone stays.
Func Leveler_SummonEnsureFireImpStone()
	If Not $g_b_FireImpOn Then Return
	Local $l_i_Level = Leveler_PlayerLevel()
	If $l_i_Level < 1 Or $l_i_Level >= 20 Then Return
	If Leveler_SummonHasFireImpStone() And Not $g_b_SummonBonusPosted Then Return
	If $g_b_SummonBonusSettled Then Return
	If Not Leveler_IsOutpost() Then Return
	If $g_b_SummonBonusPosted And TimerDiff($g_h_SummonBonus) < $LEVELER_SUMMON_BONUS_MS Then Return

	If $g_b_SummonBonusPosted Then
		Local $l_b_Stone = Leveler_SummonHasFireImpStone()
		Local $l_i_Destroyed = Leveler_SummonDestroyNewBonusWeapons()
		If $l_b_Stone Then
			$g_b_SummonBonusSettled = True
			Out("[Summon] /bonus added the Igneous Summoning Stone.")
			If $l_i_Destroyed > 0 Then Out("[Summon] Destroyed " & $l_i_Destroyed & " bonus weapon(s). The Igneous Summoning Stone stays.")
			Return
		EndIf
		If $l_i_Destroyed > 0 Then
			$g_b_SummonBonusSettled = True
			Out("[Summon] Destroyed " & $l_i_Destroyed & " bonus weapon(s) from /bonus. This account did not receive the Igneous Summoning Stone.")
			Return
		EndIf
		If $g_i_SummonBonusTries >= 3 Then
			$g_b_SummonBonusSettled = True
			Out("[Summon] /bonus did not add the Igneous Summoning Stone.")
			Return
		EndIf
	EndIf

	If Not $g_b_SummonBonusPosted Then $g_s_SummonBagIdsBefore = Leveler_SummonBagIdSnapshot()
	$g_i_SummonBonusTries += 1
	$g_b_SummonBonusPosted = True
	$g_h_SummonBonus = TimerInit()
	Chat_SendChat("bonus", "/")
	Out("[Summon] Posted /bonus in chat.")
EndFunc

Func Leveler_SummonUse()
	If Leveler_PlayerLevel() >= 20 Then
		If Leveler_SummonNote("level") Then Out("[Summon] The Fire Imp can only be summoned below level 20.")
		Return
	EndIf
	If Agent_GetAgentEffectInfo(-2, $GC_I_SKILL_ID_SUMMONING_SICKNESS, "HasEffect") = True Then Return
	If Leveler_SummonHasLiving() Then Return
	If $g_h_SummonRetry <> 0 And TimerDiff($g_h_SummonRetry) < $LEVELER_SUMMON_RETRY_MS Then Return

	Local $l_i_Item = Item_GetBagsItembyModelID($GC_I_MODELID_IGNEOUS_SUMMONING_STONE)
	If $l_i_Item = 0 Then
		If Leveler_SummonNote("missing") Then Out("[Summon] No Igneous Summoning Stone in bags 1-4. Fire Imp comes from /bonus in town.")
		Return
	EndIf

	Local $l_a_Before = Leveler_SummonPartyIds()
	$g_h_SummonRetry = TimerInit()
	Item_UseItem($l_i_Item)
	Sleep(1500)
	If Map_GetInstanceInfo("IsLoading") Or Not Leveler_InFightInstance() Then Return
	Leveler_SummonNoteNew($l_a_Before)
	; The Igneous Summoning Stone stays in the bag, so success is sickness or the summon itself.
	Local $l_b_Used = False
	If Agent_GetAgentEffectInfo(-2, $GC_I_SKILL_ID_SUMMONING_SICKNESS, "HasEffect") = True Then $l_b_Used = True
	If Leveler_SummonHasLiving() Then $l_b_Used = True
	If $l_b_Used Then
		Out("[Summon] Summoned Fire Imp.")
	ElseIf Leveler_SummonNote("refused") Then
		Out("[Summon] The Fire Imp stone did not take. Trying again shortly.")
	EndIf
EndFunc

; Cheap to call from the run loop, walks, and fights.
Func Leveler_SummonTick()
	If Not $g_b_FireImpOn Or $g_b_SummonBusy Then Return
	If Not $g_b_BotCoreInitialized Or $g_b_LevelerPaused Then Return
	If $g_h_SummonPoll <> 0 And TimerDiff($g_h_SummonPoll) < $LEVELER_SUMMON_POLL_MS Then Return
	$g_h_SummonPoll = TimerInit()
	$g_b_SummonBusy = True
	Leveler_SummonCheckMap()
	If Leveler_IsOutpost() Then
		Leveler_SummonEnsureFireImpStone()
	ElseIf Leveler_SummonCanFight() Then
		Leveler_SummonUse()
	EndIf
	$g_b_SummonBusy = False
EndFunc
