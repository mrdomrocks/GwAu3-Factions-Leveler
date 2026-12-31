#include-once

; Hench invite lists and party prep for missions / Forming A Party.
; Preferred IDs are per-outpost party-window slots (1-based).
; Ui_AddNPC takes the henchman's agent id. The slot only selects which name to invite.

#Region Henchmen

; Prefer PartyContext HenchmenCount; fall back when the array size is stale.
Func Leveler_HenchmanCount()
	Local $l_i_Count = Party_GetPartyContextInfo("HenchmenCount")
	If $l_i_Count > 0 Then Return $l_i_Count
	$l_i_Count = Party_GetMyPartyInfo("ArrayHenchmanPartyMemberSize")
	If $l_i_Count > 0 Then Return $l_i_Count
	If Party_GetMyPartyHenchmanInfo(1, "AgentID") <> 0 Then Return 1
	Return 0
EndFunc

; Shing Jea Monastery / Seitung roster: 1 Lukas, 2 Yuun, 3 Taya, 4 Kisai, 5 Mai, 6 Aeson
Func Leveler_FormingPartyHenchIDs()
	; Yuun, Mai, Lukas — party of 4 for Forming A Party
	Local $l_ai_Hench[3] = [2, 5, 1]
	Return $l_ai_Hench
EndFunc

; Preferred henchman slot list for this map. Slots are 1-based party-window ids.
Func Leveler_HenchmenForMap($a_i_Map = 0)
	If $a_i_Map = 0 Then $a_i_Map = Map_GetMapID()
	Local $l_i_Max = Map_GetCurrentAreaInfo("MaxPartySize")

	; Shing Jea Monastery / Seitung: 1 Lukas, 2 Yuun, 3 Taya, 4 Kisai, 5 Mai, 6 Aeson
	If $a_i_Map = $MAP_SEITUNG Then
		; Yuun, Taya, Lukas, Aeson, Mai
		Local $l_ai_Seitung[5] = [2, 3, 1, 6, 5]
		Return $l_ai_Seitung
	EndIf

	; Zen Daijun: 1 Talon, 2 Zho, 3 Sister Tai, 4 Su, 5 Lo Sha, 6 Kai Ying, 7 Panaku, 8 Professor Gai
	If $a_i_Map = $MAP_ZEN_OP Then
		; Lo Sha, Sister Tai, Professor Gai, Su, Kai Ying
		Local $l_ai_Zen[5] = [5, 3, 8, 4, 6]
		Return $l_ai_Zen
	EndIf

	; Vizunah Square: 1 Talon, 2 Zho, 3 Sister Tai, 4 Su, 5 Lo Sha, 6 Kai Ying, 7 Panaku, 8 Professor Gai
	If $a_i_Map = $MAP_VIZUNAH Then
		; Sister Tai, Lo Sha, Professor Gai
		Local $l_ai_Vizunah[3] = [3, 5, 8]
		Return $l_ai_Vizunah
	EndIf

	; Dragon's Throat / Nahpui Quarter: 1 Devona, 2 Talon, 3 Aidan, 4 Zho, 5 Jamei, 6 Sister Tai,
	; 7 Eve, 8 Su, 9 Lo Sha, 10 Cynn, 11 Vhang, 12 Kai Ying, 13 Emi, 14 Panaku, 15 Chiyo, 16 Professor Gai
	If $a_i_Map = $MAP_DRAGONS_THROAT Or $a_i_Map = $MAP_NAHPUI Then
		; Sister Tai, Lo Sha, Professor Gai
		Local $l_ai_Throat[3] = [6, 9, 16]
		Return $l_ai_Throat
	EndIf

	; Marketplace: 1 Talon, 2 Zho, 3 Sister Tai, 4 Su, 5 Lo Sha, 6 Vhang, 7 Kai Ying, 8 Panaku, 9 Professor Gai
	If $a_i_Map = $MAP_MARKETPLACE Then
		; Vhang, Professor Gai, Lo Sha, Talon, Su, Kai Ying, Sister Tai
		Local $l_ai_Market[7] = [6, 9, 5, 1, 4, 7, 3]
		Return $l_ai_Market
	EndIf

	; Kaineng Center: 1 Devona, 2 Talon, 3 Aidan, 4 Zho, 5 Sister Tai, 6 Eve, 7 Su, 8 Lo Sha, 9 Vhang, 10 Kai Ying, 11 Panaku, 12 Professor Gai
	If $a_i_Map = $MAP_KAINENG Then
		; Talon, Kai Ying, Zho, Lo Sha, Su, Vhang, Professor Gai
		Local $l_ai_Kc[7] = [2, 10, 4, 8, 7, 9, 12]
		Return $l_ai_Kc
	EndIf

	; EotN hench order: 1 Devona, 2 Talon, 3 Aidan, 4 Zho, 5 Lina, 6 Mhenlo, 7 Eve, 8 Lo Sha, 9 Cynn, 10 Herta
	If $a_i_Map = $MAP_BOREAL Then
		; Eve, Cynn, Talon, Aidan, Zho, Mhenlo, Lina
		Local $l_ai_Boreal[7] = [7, 9, 2, 3, 4, 6, 5]
		Return $l_ai_Boreal
	EndIf
	If Leveler_IsEotnMap($a_i_Map) Or $a_i_Map = $MAP_HOM Then
		; Talon, Aidan, Lina, Mhenlo, Eve, Cynn, Herta
		Local $l_ai_Eotn[7] = [2, 3, 5, 6, 7, 9, 10]
		Return $l_ai_Eotn
	EndIf
	If $a_i_Map = $MAP_GUNNAR Then
		; Zho, Lina, Mhenlo
		Local $l_ai_Gunnar[3] = [4, 5, 6]
		Return $l_ai_Gunnar
	EndIf
	If $a_i_Map = $MAP_LONGEYE Then
		; Mhenlo, Zho, Lo Sha
		Local $l_ai_Longeye[3] = [6, 4, 8]
		Return $l_ai_Longeye
	EndIf

	If Leveler_IsLionsArchMap($a_i_Map) Then
		; Single invite slot for the short LA travel
		Local $l_ai_La[1] = [1]
		Return $l_ai_La
	EndIf
	If Leveler_IsKamadanMap($a_i_Map) Then
		; Party-window invite slots used for Kamadan travel
		Local $l_ai_Kamadan[3] = [2, 12, 9]
		Return $l_ai_Kamadan
	EndIf
	If $l_i_Max > 4 Then
		; Default large-party EotN-style fill
		Local $l_ai_Large[7] = [2, 3, 5, 6, 7, 9, 10]
		Return $l_ai_Large
	EndIf

	; Default small party: same as Forming A Party (Yuun, Mai, Lukas)
	Local $l_ai_Small[3] = [2, 5, 1]
	Return $l_ai_Small
EndFunc

; Name for a 1-based party-window slot on this outpost. Empty when that slot is not on the roster.
Func Leveler_HenchmanNameForSlot($a_i_Slot, $a_i_Map = 0)
	If $a_i_Map = 0 Then $a_i_Map = Map_GetMapID()
	If $a_i_Slot < 1 Then Return ""

	; Shing Jea, Seitung, Tsumei, Cho: 1 Lukas, 2 Yuun, 3 Taya, 4 Kisai, 5 Mai, 6 Aeson
	If $a_i_Map = $MAP_SHING_JEA Or $a_i_Map = $MAP_SEITUNG Or $a_i_Map = $MAP_TSUMEI Or $a_i_Map = $MAP_CHO_OUTPOST Then
		Local $l_as_Island[6] = ["Lukas", "Yuun", "Taya", "Kisai", "Mai", "Aeson"]
		If $a_i_Slot > 6 Then Return ""
		Return $l_as_Island[$a_i_Slot - 1]
	EndIf

	; Ran Musu: 1 Lukas, 2 Taya, 3 Yuun, 4 Kisai, 5 Mai, 6 Aeson
	If $a_i_Map = $MAP_RAN_MUSU Then
		Local $l_as_Ran[6] = ["Lukas", "Taya", "Yuun", "Kisai", "Mai", "Aeson"]
		If $a_i_Slot > 6 Then Return ""
		Return $l_as_Ran[$a_i_Slot - 1]
	EndIf

	; Zen Daijun, Vizunah: 1 Talon, 2 Zho, 3 Sister Tai, 4 Su, 5 Lo Sha, 6 Kai Ying, 7 Panaku, 8 Professor Gai
	If $a_i_Map = $MAP_ZEN_OP Or $a_i_Map = $MAP_VIZUNAH Then
		Local $l_as_Zen[8] = ["Talon", "Zho", "Sister Tai", "Su", "Lo Sha", "Kai Ying", "Panaku", "Professor Gai"]
		If $a_i_Slot > 8 Then Return ""
		Return $l_as_Zen[$a_i_Slot - 1]
	EndIf

	; Marketplace: 1 Talon, 2 Zho, 3 Sister Tai, 4 Su, 5 Lo Sha, 6 Vhang, 7 Kai Ying, 8 Panaku, 9 Professor Gai
	If $a_i_Map = $MAP_MARKETPLACE Then
		Local $l_as_Market[9] = ["Talon", "Zho", "Sister Tai", "Su", "Lo Sha", "Vhang", "Kai Ying", "Panaku", "Professor Gai"]
		If $a_i_Slot > 9 Then Return ""
		Return $l_as_Market[$a_i_Slot - 1]
	EndIf

	; Dragon's Throat / Nahpui: 1 Devona, 2 Talon, 3 Aidan, 4 Zho, 5 Jamei, 6 Sister Tai,
	; 7 Eve, 8 Su, 9 Lo Sha, 10 Cynn, 11 Vhang, 12 Kai Ying, 13 Emi, 14 Panaku, 15 Chiyo, 16 Professor Gai
	If $a_i_Map = $MAP_DRAGONS_THROAT Or $a_i_Map = $MAP_NAHPUI Then
		Local $l_as_Throat[16] = ["Devona", "Talon", "Aidan", "Zho", "Jamei", "Sister Tai", "Eve", "Su", "Lo Sha", "Cynn", "Vhang", "Kai Ying", "Emi", "Panaku", "Chiyo", "Professor Gai"]
		If $a_i_Slot > 16 Then Return ""
		Return $l_as_Throat[$a_i_Slot - 1]
	EndIf

	; Kaineng Center: 1 Devona, 2 Talon, 3 Aidan, 4 Zho, 5 Sister Tai, 6 Eve, 7 Su, 8 Lo Sha, 9 Vhang, 10 Kai Ying, 11 Panaku, 12 Professor Gai
	If $a_i_Map = $MAP_KAINENG Then
		Local $l_as_Kc[12] = ["Devona", "Talon", "Aidan", "Zho", "Sister Tai", "Eve", "Su", "Lo Sha", "Vhang", "Kai Ying", "Panaku", "Professor Gai"]
		If $a_i_Slot > 12 Then Return ""
		Return $l_as_Kc[$a_i_Slot - 1]
	EndIf

	; Boreal, Eye of the North, Gunnar, Longeye: 1 Devona, 2 Talon, 3 Aidan, 4 Zho, 5 Lina, 6 Mhenlo, 7 Eve, 8 Lo Sha, 9 Cynn, 10 Herta
	If $a_i_Map = $MAP_BOREAL Or Leveler_IsEotnMap($a_i_Map) Or $a_i_Map = $MAP_GUNNAR Or $a_i_Map = $MAP_LONGEYE Then
		Local $l_as_Eotn[10] = ["Devona", "Talon", "Aidan", "Zho", "Lina", "Mhenlo", "Eve", "Lo Sha", "Cynn", "Herta"]
		If $a_i_Slot > 10 Then Return ""
		Return $l_as_Eotn[$a_i_Slot - 1]
	EndIf

	; Lion's Arch: 1 Little Thom, 2 Stefan, 3 Reyna, 4 Alesia, 5 Claude, 6 Dunham, 7 Orion
	If Leveler_IsLionsArchMap($a_i_Map) Then
		Local $l_as_La[7] = ["Little Thom", "Stefan", "Reyna", "Alesia", "Claude", "Dunham", "Orion"]
		If $a_i_Slot > 7 Then Return ""
		Return $l_as_La[$a_i_Slot - 1]
	EndIf

	; Kamadan: 1 Kihm, 2 Herta, 3 Sogolon, 4 Gehraz
	If Leveler_IsKamadanMap($a_i_Map) Then
		Local $l_as_Kamadan[4] = ["Kihm", "Herta", "Sogolon", "Gehraz"]
		If $a_i_Slot > 4 Then Return ""
		Return $l_as_Kamadan[$a_i_Slot - 1]
	EndIf

	Return ""
EndFunc

; Agent name. The first decode can come back empty.
Func Leveler_AgentDisplayName($a_i_Agent)
	Local $l_s_Name = Agent_GetAgentInfo($a_i_Agent, "Name")
	If $l_s_Name <> "" And $l_s_Name <> "0" Then Return $l_s_Name
	Sleep(40)
	$l_s_Name = Agent_GetAgentInfo($a_i_Agent, "Name")
	If $l_s_Name = "0" Then Return ""
	Return $l_s_Name
EndFunc

; True when this agent is a henchman standing in the outpost.
Func Leveler_AgentIsHenchman($a_i_Agent)
	If $a_i_Agent = 0 Then Return False
	If Agent_GetAgentPtr($a_i_Agent) = 0 Then Return False
	If Agent_GetAgentInfo($a_i_Agent, "IsDead") Then Return False
	If Not Agent_GetAgentInfo($a_i_Agent, "IsNPC") Then Return False
	If Agent_GetNpcInfoByAgentID($a_i_Agent, "IsHenchman") Then Return True
	Return False
EndFunc

; True when this agent id is already one of the party henchmen.
Func Leveler_PartyHasHenchmanAgent($a_i_Agent)
	Local $l_i_Count = Party_GetMyPartyInfo("ArrayHenchmanPartyMemberSize")
	If Leveler_HenchmanCount() > $l_i_Count Then $l_i_Count = Leveler_HenchmanCount()
	Local $i
	For $i = 1 To $l_i_Count
		If Party_GetMyPartyHenchmanInfo($i, "AgentID") = $a_i_Agent Then Return True
	Next
	Return False
EndFunc

; Outpost agent whose name contains this henchman name. Prefer the henchman flag.
Func Leveler_FindHenchmanAgent($a_s_Name)
	If $a_s_Name = "" Then Return 0
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $l_i_Fallback = 0
	Local $i
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		If Agent_GetAgentInfo($i, "IsDead") Then ContinueLoop
		If Not Agent_GetAgentInfo($i, "IsNPC") Then ContinueLoop
		Local $l_s_Name = Leveler_AgentDisplayName($i)
		If $l_s_Name = "" Then ContinueLoop
		If StringInStr($l_s_Name, $a_s_Name) = 0 Then ContinueLoop
		If Leveler_AgentIsHenchman($i) Then Return $i
		If $l_i_Fallback = 0 Then $l_i_Fallback = $i
	Next
	Return $l_i_Fallback
EndFunc

; Wait until at least one henchman agent is in the outpost.
Func Leveler_WaitForHenchmanAgents($a_i_TimeoutMs = 6000)
	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < $a_i_TimeoutMs
		If $g_b_LevelerPaused Then Return False
		Local $l_i_Max = Agent_GetMaxAgents()
		Local $i
		For $i = 1 To $l_i_Max - 1
			If Leveler_AgentIsHenchman($i) Then Return True
		Next
		Sleep(200)
	WEnd
	Return False
EndFunc

; Invite one henchman by agent id and wait for the party count to rise.
Func Leveler_InviteHenchmanAgent($a_i_Agent, $a_s_Name)
	If $a_i_Agent = 0 Then Return False
	If Leveler_PartyHasHenchmanAgent($a_i_Agent) Then Return True
	Local $l_i_Before = Leveler_HenchmanCount()
	Ui_AddNPC($a_i_Agent)
	Out("[Party] Invited " & $a_s_Name & " agent " & $a_i_Agent)
	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < 2000
		If Leveler_HenchmanCount() > $l_i_Before Then Return True
		If Leveler_PartyHasHenchmanAgent($a_i_Agent) Then Return True
		Sleep(150)
	WEnd
	Return Leveler_HenchmanCount() > $l_i_Before
EndFunc

; Invite any henchman not already tried, until the party reaches the wanted count.
Func Leveler_FillHenchmenFromOutpost($a_i_Want, ByRef $a_ai_Tried)
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $i
	For $i = 1 To $l_i_Max - 1
		If Leveler_HenchmanCount() >= $a_i_Want Then Return True
		If Not Leveler_AgentIsHenchman($i) Then ContinueLoop
		Local $l_s_Name = Leveler_AgentDisplayName($i)
		If StringInStr($l_s_Name, "Headmaster") Then ContinueLoop
		Local $l_b_Tried = False
		Local $t
		For $t = 0 To UBound($a_ai_Tried) - 1
			If $a_ai_Tried[$t] = $i Then $l_b_Tried = True
		Next
		If $l_b_Tried Then ContinueLoop
		Local $l_i_Tried = UBound($a_ai_Tried)
		ReDim $a_ai_Tried[$l_i_Tried + 1]
		$a_ai_Tried[$l_i_Tried] = $i
		Leveler_InviteHenchmanAgent($i, $l_s_Name)
	Next
	Return Leveler_HenchmanCount() >= $a_i_Want
EndFunc

; Invite the map's preferred henchmen by agent id. Slot numbers are not agent ids.
; Ui_AddNPC does not need the Party Search Henchmen tab once the agent id is known.
Func Leveler_AddHenchmanList(ByRef $a_ai_Hench)
	If Not Leveler_IsOutpost() Then
		Out("[Party] Henchmen can only be invited in an outpost. Map " & Map_GetMapID() & " is not one.")
		Return False
	EndIf

	Local $l_i_Want = UBound($a_ai_Hench)

	If Not Leveler_WaitForHenchmanAgents() Then
		Out("[Party] No henchman agents found in this outpost. The Party Search tab was not used.")
	EndIf

	Local $l_ai_Tried[1] = [0]
	Local $l_i_Pass
	For $l_i_Pass = 1 To 2
		; The first pass invites every preferred henchman. The count can still read
		; full for a moment after Party_LeaveGroup, so it is not used to skip that pass.
		If $l_i_Pass > 1 And Leveler_HenchmanCount() >= $l_i_Want Then ExitLoop
		Local $i
		For $i = 0 To $l_i_Want - 1
			Local $l_s_Name = Leveler_HenchmanNameForSlot($a_ai_Hench[$i])
			If $l_s_Name = "" Then ContinueLoop
			Local $l_i_Agent = Leveler_FindHenchmanAgent($l_s_Name)
			If $l_i_Agent = 0 Then
				If $l_i_Pass = 1 Then Out("[Party] " & $l_s_Name & " is not in this outpost")
				ContinueLoop
			EndIf
			Local $l_i_Tried = UBound($l_ai_Tried)
			ReDim $l_ai_Tried[$l_i_Tried + 1]
			$l_ai_Tried[$l_i_Tried] = $l_i_Agent
			Leveler_InviteHenchmanAgent($l_i_Agent, $l_s_Name)
		Next
		If $l_i_Pass = 1 Or Leveler_HenchmanCount() < $l_i_Want Then
			Leveler_FillHenchmenFromOutpost($l_i_Want, $l_ai_Tried)
		EndIf
		If Leveler_HenchmanCount() >= $l_i_Want Then ExitLoop
		Sleep(400)
	Next

	Out("[Party] Henchmen in party: " & Leveler_HenchmanCount() & "/" & $l_i_Want)
	Return Leveler_HenchmanCount() > 0
EndFunc

; True when Forming A Party already has its three henchmen.
Func Leveler_HasFormingPartyHenchmen()
	Return Leveler_HenchmanCount() >= 3
EndFunc

; $a_b_LeaveFirst False before Enter Challenge — Party_LeaveGroup + Enter disconnects.
Func Leveler_EnsureFormingPartyHenchmen($a_b_LeaveFirst = True)
	If Leveler_HasFormingPartyHenchmen() Then
		Out("[Party] Forming A Party henchmen are already in the party (" & Leveler_HenchmanCount() & ")")
		Return True
	EndIf
	Local $l_ai_Hench = Leveler_FormingPartyHenchIDs()
	If $a_b_LeaveFirst Then
		Party_LeaveGroup(True)
		Sleep(500)
	EndIf
	Leveler_AddHenchmanList($l_ai_Hench)
	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < 5000
		If Leveler_HasFormingPartyHenchmen() Then ExitLoop
		Sleep(250)
	WEnd
	If Leveler_HasFormingPartyHenchmen() Then
		Out("[Party] Forming A Party henchmen ready (" & Leveler_HenchmanCount() & ")")
		Return True
	EndIf
	Out("[Party] Forming A Party needs Yuun, Mai, and Lukas; have " & Leveler_HenchmanCount() & ". Retrying.")
	Return False
EndFunc

; Always Party_LeaveGroup, then invite the map's hench list.
; Skipping Leave when HenchmanCount looks full left new characters without henchmen
; when the count API was stale, which breaks Forming A Party.
; Outside an outpost the party is left alone. Henchmen cannot be invited there.
Func Leveler_PrepareForBattle()
	$g_b_UAIReady = False
	Leveler_EquipSkillBar()
	Ui_SetDifficulty(False)

	If Not Leveler_IsOutpost() Then
		Out("[Party] Not in an outpost. Keeping the current party.")
		Leveler_PrepareCombatAI()
		Return True
	EndIf

	Local $l_ai_Want = Leveler_HenchmenForMap()
	Party_LeaveGroup(True)
	Sleep(800)
	Leveler_AddHenchmanList($l_ai_Want)
	Local $l_h_Join = TimerInit()
	While Leveler_HenchmanCount() < 1 And TimerDiff($l_h_Join) < 3000
		Sleep(200)
	WEnd
	Out("[Party] Henchmen in party: " & Leveler_HenchmanCount() & "/" & UBound($l_ai_Want))

	Leveler_PrepareCombatAI()
	If Leveler_HenchmanCount() < 1 Then
		Out("[Party] No henchmen joined. Not leaving this outpost with an empty party.")
		Return False
	EndIf
	Return True
EndFunc

; Add missing mission henchmen without leaving the party (Enter Challenge path).
Func Leveler_PrepareMissionParty()
	Local $l_ai_Want = Leveler_HenchmenForMap()
	Local $l_i_Want = UBound($l_ai_Want)
	If Leveler_HenchmanCount() < $l_i_Want Then
		; Do not Party_LeaveGroup here. Kick + Enter Mission disconnects.
		Leveler_AddHenchmanList($l_ai_Want)
		Local $l_h_Timer = TimerInit()
		While TimerDiff($l_h_Timer) < 5000
			If Leveler_HenchmanCount() >= $l_i_Want Then ExitLoop
			Sleep(250)
		WEnd
		Out("[Party] Henchmen in party: " & Leveler_HenchmanCount() & "/" & $l_i_Want)
	Else
		Out("[Party] Mission henchmen already in the party")
	EndIf
	If Leveler_HenchmanCount() < 1 Then
		Out("[Party] Mission party has no henchmen.")
		Return False
	EndIf
	Return True
EndFunc

#EndRegion Henchmen
