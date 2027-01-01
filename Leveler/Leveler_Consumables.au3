#include-once

; Consumables tab sweets. Each ticked item is used in an explorable or mission while its effect is missing.
; Golden Egg, Birthday Cupcake, and War Supplies cannot be used in town.

Global Const $LEVELER_SWEET_COUNT = 3
Global Const $LEVELER_SWEET_POLL_MS = 4000
Global Const $LEVELER_SWEET_RETRY_MS = 20000
Global Const $LEVELER_SWEET_SETTINGS = @ScriptDir & "\Settings.ini"

Global Const $g_as_SweetName[$LEVELER_SWEET_COUNT] = ["Golden Egg", "Birthday Cupcake", "War Supplies"]
Global Const $g_as_SweetKey[$LEVELER_SWEET_COUNT] = ["GoldenEgg", "Cupcake", "WarSupplies"]
Global Const $g_ai_SweetModel[$LEVELER_SWEET_COUNT] = [$GC_I_MODELID_GOLDEN_EGG, $GC_I_MODELID_CUPCAKE, $GC_I_MODELID_WAR_SUPPLIES]
Global Const $g_ai_SweetEffect[$LEVELER_SWEET_COUNT] = [$GC_I_SKILL_ID_GOLDEN_EGG_SKILL, $GC_I_SKILL_ID_BIRTHDAY_CUPCAKE_SKILL, $GC_I_SKILL_ID_WELL_SUPPLIED]
Global Const $g_as_SweetAbout[$LEVELER_SWEET_COUNT] = [ _
		"Easter egg. Raises attributes by 1 for 30 minutes.", _
		"+100 health, +10 energy, and 25% faster movement for 30 minutes.", _
		"+5 armor and +1 health regeneration for 30 minutes."]

Global $g_ah_SweetBox[$LEVELER_SWEET_COUNT]
Global $g_ab_SweetOn[$LEVELER_SWEET_COUNT]
Global $g_ah_SweetRetry[$LEVELER_SWEET_COUNT]
Global $g_h_SweetPoll = 0
Global $g_i_SweetMap = 0
Global $g_s_SweetNoted = "|"
Global $g_b_SweetBusy = False
Global $g_b_SweetAny = False

Func Leveler_ConsumableCreateGui()
	GUICtrlCreateLabel("Tick the sweets to use from bags 1-4 in explorables and missions. Each one is used again when its effect runs out.", 24, 40, 580, 32)
	Local $i
	For $i = 0 To $LEVELER_SWEET_COUNT - 1
		$g_ah_SweetBox[$i] = GUICtrlCreateCheckbox($g_as_SweetName[$i], 24, 76 + ($i * 24), 160, 22)
		GUICtrlSetOnEvent($g_ah_SweetBox[$i], "GuiButtonHandler")
		GUICtrlSetTip($g_ah_SweetBox[$i], $g_as_SweetAbout[$i])
		GUICtrlCreateLabel($g_as_SweetAbout[$i], 190, 79 + ($i * 24), 400, 18)
		If IniRead($LEVELER_SWEET_SETTINGS, "Consumables", $g_as_SweetKey[$i], "0") = "1" Then
			GUICtrlSetState($g_ah_SweetBox[$i], $GUI_CHECKED)
		EndIf
	Next
	Leveler_ConsumableRead()
EndFunc

Func Leveler_ConsumableRead()
	Local $i
	$g_b_SweetAny = False
	For $i = 0 To $LEVELER_SWEET_COUNT - 1
		$g_ab_SweetOn[$i] = False
		If $g_ah_SweetBox[$i] <> 0 And GetChecked($g_ah_SweetBox[$i]) Then $g_ab_SweetOn[$i] = True
		If $g_ab_SweetOn[$i] Then $g_b_SweetAny = True
	Next
EndFunc

Func Leveler_ConsumableSave()
	Leveler_ConsumableRead()
	Local $i, $l_s_On = "", $l_s_Flag
	For $i = 0 To $LEVELER_SWEET_COUNT - 1
		$l_s_Flag = "0"
		If $g_ab_SweetOn[$i] Then $l_s_Flag = "1"
		IniWrite($LEVELER_SWEET_SETTINGS, "Consumables", $g_as_SweetKey[$i], $l_s_Flag)
		$g_ah_SweetRetry[$i] = 0
		If $g_ab_SweetOn[$i] Then
			If $l_s_On <> "" Then $l_s_On &= ", "
			$l_s_On &= $g_as_SweetName[$i]
		EndIf
	Next
	$g_h_SweetPoll = 0
	If $l_s_On = "" Then
		Out("Sweets are off.")
	Else
		Out("Sweets: " & $l_s_On & ".")
	EndIf
EndFunc

Func Leveler_ConsumableNote($a_s_Key)
	If StringInStr($g_s_SweetNoted, "|" & $a_s_Key & "|") Then Return False
	$g_s_SweetNoted &= $a_s_Key & "|"
	Return True
EndFunc

Func Leveler_ConsumableCheckMap()
	Local $l_i_Map = Map_GetMapID()
	If $l_i_Map = $g_i_SweetMap Then Return
	$g_i_SweetMap = $l_i_Map
	$g_s_SweetNoted = "|"
	Local $i
	For $i = 0 To $LEVELER_SWEET_COUNT - 1
		$g_ah_SweetRetry[$i] = 0
	Next
EndFunc

Func Leveler_ConsumableCanUse()
	If Not $g_b_BotCoreInitialized Or $g_b_LevelerPaused Then Return False
	If Map_GetInstanceInfo("IsLoading") Then Return False
	If Not Leveler_InFightInstance() Then Return False
	If Agent_GetAgentPtr(-2) = 0 Or Agent_GetAgentInfo(-2, "IsDead") Then Return False
	If Leveler_IsWiped() Then Return False
	Return True
EndFunc

; One sweet per tick, so a walk is not held for every effect.
Func Leveler_ConsumableUse()
	Local $i
	For $i = 0 To $LEVELER_SWEET_COUNT - 1
		If Not $g_ab_SweetOn[$i] Then ContinueLoop
		If Agent_GetAgentEffectInfo(-2, $g_ai_SweetEffect[$i], "HasEffect") = True Then ContinueLoop
		If $g_ah_SweetRetry[$i] <> 0 And TimerDiff($g_ah_SweetRetry[$i]) < $LEVELER_SWEET_RETRY_MS Then ContinueLoop
		Local $l_i_Item = Item_GetBagsItembyModelID($g_ai_SweetModel[$i])
		If $l_i_Item = 0 Then
			If Leveler_ConsumableNote("missing" & $i) Then Out("[Consumables] No " & $g_as_SweetName[$i] & " in bags 1-4.")
			ContinueLoop
		EndIf
		$g_ah_SweetRetry[$i] = TimerInit()
		Item_UseItem($l_i_Item)
		Sleep(1500)
		If Map_GetInstanceInfo("IsLoading") Or Not Leveler_InFightInstance() Then Return
		If Agent_GetAgentEffectInfo(-2, $g_ai_SweetEffect[$i], "HasEffect") = True Then
			Out("[Consumables] Used " & $g_as_SweetName[$i] & ".")
		ElseIf Leveler_ConsumableNote("refused" & $i) Then
			Out("[Consumables] " & $g_as_SweetName[$i] & " did not take. Trying again shortly.")
		EndIf
		Return
	Next
EndFunc

Func Leveler_ConsumableTick()
	If Not $g_b_SweetAny Or $g_b_SweetBusy Then Return
	If $g_h_SweetPoll <> 0 And TimerDiff($g_h_SweetPoll) < $LEVELER_SWEET_POLL_MS Then Return
	If Not Leveler_ConsumableCanUse() Then Return
	$g_h_SweetPoll = TimerInit()
	$g_b_SweetBusy = True
	Leveler_ConsumableCheckMap()
	Leveler_ConsumableUse()
	$g_b_SweetBusy = False
EndFunc
