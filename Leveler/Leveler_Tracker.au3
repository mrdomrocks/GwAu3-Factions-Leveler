#include-once

; Live quest log list, and the hand-in step that still owns each route quest.
; A quest the route carries into a later step stays listed and does not hold the step that accepted it.

Global Const $LEVELER_TRACK_MAX = 48
Global Const $LEVELER_TRACK_POLL_MS = 350
Global Const $LEVELER_TRACK_EMPTY_MS = 2500
Global Const $LEVELER_TRACK_OPEN = 1
Global Const $LEVELER_TRACK_REWARD = 2
Global Const $LEVELER_TRACK_HANDED = 3

Global $g_h_QuestList = 0
Global $g_ai_TrackId[$LEVELER_TRACK_MAX]
Global $g_ai_TrackState[$LEVELER_TRACK_MAX]
Global $g_i_TrackCount = 0
Global $g_ai_QuestRowState[$LEVELER_TRACK_MAX]
Global $g_i_QuestRowCount = 0
Global $g_s_QuestListSig = ""
Global $g_h_QuestPoll = 0
Global $g_h_QuestEmpty = 0
Global $g_b_QuestBaseline = False
Global $g_i_QuestBlockId = 0
Global $g_h_QuestBlockLog = 0
Global $g_i_LiveQuestId[$LEVELER_TRACK_MAX]
Global $g_i_LiveQuestState[$LEVELER_TRACK_MAX]
Global $g_i_LiveQuestCount = 0
Global $g_i_PrevQuestId[$LEVELER_TRACK_MAX]
Global $g_i_PrevQuestState[$LEVELER_TRACK_MAX]
Global $g_i_PrevQuestCount = 0

; English quest name from the GwAu3 label table. Falls back to the quest id.
Func Leveler_QuestDisplayName($a_i_QuestID)
	If $a_i_QuestID >= 0 And $a_i_QuestID < UBound($g_as_QuestLabels) Then
		Local $l_s_Name = $g_as_QuestLabels[$a_i_QuestID]
		If $l_s_Name <> "" Then Return $l_s_Name
	EndIf
	Return "Quest #" & $a_i_QuestID
EndFunc

; True when this quest is one the leveler route accepts or hands in.
Func Leveler_IsRouteQuest($a_i_QuestID)
	Switch $a_i_QuestID
		Case $QUEST_FORMING_A_PARTY, $QUEST_SECONDARY, $QUEST_FORMAL_INTRO, $QUEST_LOST_TREASURE, _
				$QUEST_WARNING_TENGU, $QUEST_THREAT_GROWS, $QUEST_JOURNEY_MASTER, $QUEST_ROAD_LESS, _
				$QUEST_LOOKING_TROUBLE, $QUEST_TO_RESCUE, $QUEST_TO_ZEN, $QUEST_SEARCH_CURE, _
				$QUEST_BROTHER_TOSAI, $QUEST_MASTERS_BURDEN, $QUEST_EARTH_MOVE, $QUEST_AGAINST_DESTROYERS, _
				$QUEST_MISSING_VANGUARD, $QUEST_NORTHERN_ALLIES, $QUEST_KNOWLEDGEABLE_ASURA, _
				$QUEST_UNWELCOME, $QUEST_NORNBEAR, $QUEST_PUNCH_CLOWN, $QUEST_PUNCH_EXTRAVAGANZA, _
				$QUEST_CHAOS_KRYTA, $QUEST_SUNSPEARS_CANTHA, $QUEST_OLIAS
			Return True
	EndSwitch
	Return False
EndFunc

; Step that must see this quest handed in before the route leaves it, or -1 when the route leaves the quest open.
Func Leveler_QuestHandInStep($a_i_QuestID)
	Switch $a_i_QuestID
		Case $QUEST_FORMING_A_PARTY
			Return $LEVELER_STEP_PARTY
		Case $QUEST_SECONDARY
			Return $LEVELER_STEP_SECONDARY
		Case $QUEST_FORMAL_INTRO
			Return $LEVELER_STEP_TO_CHO
		Case $QUEST_LOST_TREASURE
			Return $LEVELER_STEP_ATTR_1
		Case $QUEST_WARNING_TENGU
			Return $LEVELER_STEP_TENGU
		Case $QUEST_THREAT_GROWS
			Return $LEVELER_STEP_THREAT
		Case $QUEST_JOURNEY_MASTER, $QUEST_ROAD_LESS
			Return $LEVELER_STEP_ROAD
		Case $QUEST_LOOKING_TROUBLE, $QUEST_TO_RESCUE, $QUEST_TO_ZEN
			Return $LEVELER_STEP_TO_ZEN
		Case $QUEST_SEARCH_CURE
			Return $LEVELER_STEP_CURE
		Case $QUEST_MASTERS_BURDEN
			Return $LEVELER_STEP_BURDEN
		Case $QUEST_PUNCH_CLOWN
			Return $LEVELER_STEP_KILROY
		Case $QUEST_UNWELCOME
			Return $LEVELER_STEP_ATTR_2
		Case $QUEST_CHAOS_KRYTA
			Return $LEVELER_STEP_TO_LA
		Case $QUEST_SUNSPEARS_CANTHA
			Return $LEVELER_STEP_TO_KAMADAN
		Case $QUEST_OLIAS
			Return $LEVELER_STEP_UNLOCK_OLIAS
	EndSwitch
	Return -1
EndFunc

; Create the quest list on the Leveler tab, beside the step list. Column text is filled by the poll.
Func Leveler_TrackerCreateGui($a_i_X, $a_i_Y, $a_i_W, $a_i_H)
	$g_h_QuestList = GUICtrlCreateListView("Quest|State", $a_i_X, $a_i_Y, $a_i_W, $a_i_H, BitOR($LVS_REPORT, $LVS_SINGLESEL, $LVS_SHOWSELALWAYS, $LVS_NOSORTHEADER), $WS_EX_CLIENTEDGE)
	_GUICtrlListView_SetExtendedListViewStyle($g_h_QuestList, $LVS_EX_FULLROWSELECT)
	_GUICtrlListView_SetColumnWidth($g_h_QuestList, 0, $a_i_W - 108)
	_GUICtrlListView_SetColumnWidth($g_h_QuestList, 1, 92)
	Leveler_TrackerReset()
EndFunc

; Drop the session list. The next poll treats the current log as the baseline.
Func Leveler_TrackerReset()
	Local $i
	$g_i_TrackCount = 0
	$g_i_QuestRowCount = 0
	$g_s_QuestListSig = ""
	$g_h_QuestPoll = 0
	$g_h_QuestEmpty = 0
	$g_b_QuestBaseline = False
	$g_i_QuestBlockId = 0
	$g_i_LiveQuestCount = 0
	$g_i_PrevQuestCount = 0
	For $i = 0 To $LEVELER_TRACK_MAX - 1
		$g_ai_TrackId[$i] = 0
		$g_ai_TrackState[$i] = 0
		$g_ai_QuestRowState[$i] = 0
		$g_i_LiveQuestId[$i] = 0
		$g_i_LiveQuestState[$i] = 0
		$g_i_PrevQuestId[$i] = 0
		$g_i_PrevQuestState[$i] = 0
	Next
	If $g_h_QuestList <> 0 Then _GUICtrlListView_DeleteAllItems(GUICtrlGetHandle($g_h_QuestList))
EndFunc

; Row state for the quest list custom draw. 0 when the row is past the list.
Func Leveler_QuestRowState($a_i_Row)
	If $a_i_Row < 0 Or $a_i_Row >= $g_i_QuestRowCount Then Return 0
	Return $g_ai_QuestRowState[$a_i_Row]
EndFunc

; Read the live quest log into the poll buffers. False when the client is not readable.
Func Leveler_ReadLiveQuestLog()
	$g_i_LiveQuestCount = 0
	If $g_p_BasePointer = 0 Then Return False
	Local $l_p_Log = World_GetWorldInfo("QuestLog")
	Local $l_i_Size = World_GetWorldInfo("QuestLogSize")
	If $l_i_Size < 0 Then $l_i_Size = 0
	If $l_i_Size > $LEVELER_TRACK_MAX Then $l_i_Size = $LEVELER_TRACK_MAX
	If $l_p_Log = 0 Or $l_i_Size = 0 Then Return True
	Local $i
	For $i = 0 To $l_i_Size - 1
		Local $l_p_Entry = $l_p_Log + ($i * 0x34)
		Local $l_i_Id = Memory_Read($l_p_Entry, "long")
		If $l_i_Id <= 0 Then ContinueLoop
		Local $l_i_State = $LEVELER_TRACK_OPEN
		If BitAND(Memory_Read($l_p_Entry + 0x4, "long"), 0x2) <> 0 Then $l_i_State = $LEVELER_TRACK_REWARD
		$g_i_LiveQuestId[$g_i_LiveQuestCount] = $l_i_Id
		$g_i_LiveQuestState[$g_i_LiveQuestCount] = $l_i_State
		$g_i_LiveQuestCount += 1
		If $g_i_LiveQuestCount >= $LEVELER_TRACK_MAX Then ExitLoop
	Next
	Return True
EndFunc

; Index of a quest in the previous poll, or -1.
Func Leveler_PrevQuestIndex($a_i_QuestID)
	Local $i
	For $i = 0 To $g_i_PrevQuestCount - 1
		If $g_i_PrevQuestId[$i] = $a_i_QuestID Then Return $i
	Next
	Return -1
EndFunc

; Put the last committed poll back into the live buffers after a held empty read.
Func Leveler_TrackerRestorePrev()
	Local $i
	$g_i_LiveQuestCount = $g_i_PrevQuestCount
	For $i = 0 To $g_i_LiveQuestCount - 1
		$g_i_LiveQuestId[$i] = $g_i_PrevQuestId[$i]
		$g_i_LiveQuestState[$i] = $g_i_PrevQuestState[$i]
	Next
EndFunc

; Copy the live poll into the previous-poll buffers.
Func Leveler_TrackerRememberLive()
	Local $i
	$g_i_PrevQuestCount = $g_i_LiveQuestCount
	For $i = 0 To $LEVELER_TRACK_MAX - 1
		$g_i_PrevQuestId[$i] = 0
		$g_i_PrevQuestState[$i] = 0
	Next
	For $i = 0 To $g_i_LiveQuestCount - 1
		$g_i_PrevQuestId[$i] = $g_i_LiveQuestId[$i]
		$g_i_PrevQuestState[$i] = $g_i_LiveQuestState[$i]
	Next
EndFunc

; Index of a quest in the session tracker, or -1.
Func Leveler_TrackIndex($a_i_QuestID)
	Local $i
	For $i = 0 To $g_i_TrackCount - 1
		If $g_ai_TrackId[$i] = $a_i_QuestID Then Return $i
	Next
	Return -1
EndFunc

; Remember a quest that is in the log, or update its state.
Func Leveler_TrackRemember($a_i_QuestID, $a_i_State)
	Local $l_i_At = Leveler_TrackIndex($a_i_QuestID)
	If $l_i_At >= 0 Then
		$g_ai_TrackState[$l_i_At] = $a_i_State
		Return
	EndIf
	If $g_i_TrackCount >= $LEVELER_TRACK_MAX Then Return
	$g_ai_TrackId[$g_i_TrackCount] = $a_i_QuestID
	$g_ai_TrackState[$g_i_TrackCount] = $a_i_State
	$g_i_TrackCount += 1
EndFunc

; State text shown in the quest list.
Func Leveler_TrackStateText($a_i_State)
	If $a_i_State = $LEVELER_TRACK_REWARD Then Return "Reward ready"
	If $a_i_State = $LEVELER_TRACK_HANDED Then Return "Handed in"
	Return "In progress"
EndFunc

; Signature of the rows the quest list should show.
Func Leveler_TrackerSignature()
	Local $l_s_Sig = ""
	Local $i
	For $i = 0 To $g_i_LiveQuestCount - 1
		$l_s_Sig &= $g_i_LiveQuestId[$i] & ":" & $g_i_LiveQuestState[$i] & ";"
	Next
	For $i = 0 To $g_i_TrackCount - 1
		If $g_ai_TrackState[$i] = $LEVELER_TRACK_HANDED Then $l_s_Sig &= "h" & $g_ai_TrackId[$i] & ";"
	Next
	Return $l_s_Sig
EndFunc

; Redraw the quest list when the live log or a hand-in changed.
Func Leveler_TrackerRedraw()
	If $g_h_QuestList = 0 Then Return
	Local $l_s_Sig = Leveler_TrackerSignature()
	If $l_s_Sig = $g_s_QuestListSig And ($l_s_Sig <> "" Or $g_i_QuestRowCount = 0) Then Return
	Local $l_i_Row = 0
	Local $i
	_GUICtrlListView_DeleteAllItems(GUICtrlGetHandle($g_h_QuestList))
	For $i = 0 To $g_i_LiveQuestCount - 1
		GUICtrlCreateListViewItem(Leveler_QuestDisplayName($g_i_LiveQuestId[$i]) & "|" & Leveler_TrackStateText($g_i_LiveQuestState[$i]), $g_h_QuestList)
		$g_ai_QuestRowState[$l_i_Row] = $g_i_LiveQuestState[$i]
		$l_i_Row += 1
	Next
	For $i = 0 To $g_i_TrackCount - 1
		If $g_ai_TrackState[$i] <> $LEVELER_TRACK_HANDED Then ContinueLoop
		If $l_i_Row >= $LEVELER_TRACK_MAX Then ExitLoop
		GUICtrlCreateListViewItem(Leveler_QuestDisplayName($g_ai_TrackId[$i]) & "|Handed in", $g_h_QuestList)
		$g_ai_QuestRowState[$l_i_Row] = $LEVELER_TRACK_HANDED
		$l_i_Row += 1
	Next
	$g_i_QuestRowCount = $l_i_Row
	$g_s_QuestListSig = $l_s_Sig
	_WinAPI_RedrawWindow(GUICtrlGetHandle($g_h_QuestList))
EndFunc

; Poll the quest log and keep the list current. Safe to call while paused.
Func Leveler_TrackerTick($a_b_Force = False)
	If Not $g_b_BotCoreInitialized Then Return
	If $g_h_QuestList = 0 Then Return
	If Not $a_b_Force And $g_h_QuestPoll <> 0 And TimerDiff($g_h_QuestPoll) < $LEVELER_TRACK_POLL_MS Then Return
	$g_h_QuestPoll = TimerInit()
	If Not Leveler_ReadLiveQuestLog() Then Return

	; A map load can empty the log for a moment. Keep the last list until that settles.
	Local $l_b_HoldEmpty = False
	If Map_GetInstanceInfo("IsLoading") And $g_i_LiveQuestCount = 0 And $g_b_QuestBaseline Then $l_b_HoldEmpty = True
	If $g_i_LiveQuestCount = 0 And $g_b_QuestBaseline And $g_i_PrevQuestCount > 0 Then
		If $g_h_QuestEmpty = 0 Then $g_h_QuestEmpty = TimerInit()
		If TimerDiff($g_h_QuestEmpty) < $LEVELER_TRACK_EMPTY_MS Then
			$l_b_HoldEmpty = True
		Else
			$g_h_QuestEmpty = 0
		EndIf
	Else
		$g_h_QuestEmpty = 0
	EndIf
	If $l_b_HoldEmpty Then
		Leveler_TrackerRestorePrev()
		Return
	EndIf

	Local $i
	For $i = 0 To $g_i_LiveQuestCount - 1
		Local $l_i_Id = $g_i_LiveQuestId[$i]
		Local $l_i_State = $g_i_LiveQuestState[$i]
		Local $l_i_Was = Leveler_PrevQuestIndex($l_i_Id)
		If Leveler_IsRouteQuest($l_i_Id) Then Leveler_TrackRemember($l_i_Id, $l_i_State)
		If $g_b_QuestBaseline And $l_i_Was < 0 Then
			Out("[Quest] Picked up " & Leveler_QuestDisplayName($l_i_Id))
		ElseIf $g_b_QuestBaseline And $l_i_Was >= 0 And $g_i_PrevQuestState[$l_i_Was] = $LEVELER_TRACK_OPEN And $l_i_State = $LEVELER_TRACK_REWARD Then
			Out("[Quest] " & Leveler_QuestDisplayName($l_i_Id) & " is ready for reward")
		EndIf
	Next

	If $g_b_QuestBaseline Then
		For $i = 0 To $g_i_PrevQuestCount - 1
			Local $l_b_Still = False
			Local $j
			For $j = 0 To $g_i_LiveQuestCount - 1
				If $g_i_LiveQuestId[$j] = $g_i_PrevQuestId[$i] Then $l_b_Still = True
			Next
			If Not $l_b_Still Then Out("[Quest] Handed in " & Leveler_QuestDisplayName($g_i_PrevQuestId[$i]))
		Next
	EndIf

	For $i = 0 To $g_i_TrackCount - 1
		If $g_ai_TrackState[$i] = $LEVELER_TRACK_HANDED Then ContinueLoop
		Local $l_b_Open = False
		Local $k
		For $k = 0 To $g_i_LiveQuestCount - 1
			If $g_i_LiveQuestId[$k] = $g_ai_TrackId[$i] Then $l_b_Open = True
		Next
		If Not $l_b_Open Then $g_ai_TrackState[$i] = $LEVELER_TRACK_HANDED
	Next

	Leveler_TrackerRememberLive()
	$g_b_QuestBaseline = True
	Leveler_TrackerRedraw()
EndFunc

; True when this route quest is allowed to stay in the log after its usual hand-in step.
Func Leveler_QuestHandInWaived($a_i_QuestID, $a_i_Step)
	If $a_i_QuestID = $QUEST_FORMING_A_PARTY And Leveler_IsQuestDone($QUEST_FORMING_A_PARTY) Then Return True
	If $a_i_QuestID = $QUEST_OLIAS And Leveler_HasOliasUnlocked() Then Return True
	If $a_i_QuestID = $QUEST_PUNCH_CLOWN And Leveler_PunchClownDone() Then Return True
	If Leveler_ReachedGunnarsHold() And ($a_i_Step = $LEVELER_STEP_EOTN_POOL Or $a_i_Step = $LEVELER_STEP_TO_GUNNAR) Then
		If $a_i_QuestID = $QUEST_AGAINST_DESTROYERS Or $a_i_QuestID = $QUEST_NORNBEAR Then Return True
	EndIf
	Return False
EndFunc

; Quest id that still blocks this step, or 0 when every due quest has been handed in.
; A map load returns -1 so the step stays put until the log can be read again.
Func Leveler_TrackedQuestBlockingStep($a_i_Step)
	If Map_GetInstanceInfo("IsLoading") Then Return -1
	Leveler_TrackerTick(True)
	If $g_h_QuestEmpty <> 0 Then Return -1
	Local $i
	For $i = 0 To $g_i_LiveQuestCount - 1
		Local $l_i_Id = $g_i_LiveQuestId[$i]
		Local $l_i_Owner = Leveler_QuestHandInStep($l_i_Id)
		If $l_i_Owner < 0 Then ContinueLoop
		If $a_i_Step < $l_i_Owner Then ContinueLoop
		If Leveler_QuestHandInWaived($l_i_Id, $a_i_Step) Then ContinueLoop
		If Not Leveler_QuestNeedsHandIn($l_i_Id) Then ContinueLoop
		Return $l_i_Id
	Next
	; The log scan can miss a quest that Quest_GetQuestInfo still reports.
	Local $l_ai_Due[16] = [$QUEST_FORMING_A_PARTY, $QUEST_SECONDARY, $QUEST_FORMAL_INTRO, $QUEST_LOST_TREASURE, _
			$QUEST_WARNING_TENGU, $QUEST_THREAT_GROWS, $QUEST_JOURNEY_MASTER, $QUEST_ROAD_LESS, _
			$QUEST_LOOKING_TROUBLE, $QUEST_TO_RESCUE, $QUEST_TO_ZEN, $QUEST_SEARCH_CURE, _
			$QUEST_MASTERS_BURDEN, $QUEST_UNWELCOME, $QUEST_CHAOS_KRYTA, $QUEST_SUNSPEARS_CANTHA]
	For $i = 0 To 15
		Local $l_i_Due = $l_ai_Due[$i]
		Local $l_i_DueOwner = Leveler_QuestHandInStep($l_i_Due)
		If $a_i_Step < $l_i_DueOwner Then ContinueLoop
		If Leveler_QuestHandInWaived($l_i_Due, $a_i_Step) Then ContinueLoop
		If Leveler_QuestNeedsHandIn($l_i_Due) Then Return $l_i_Due
	Next
	If $a_i_Step >= $LEVELER_STEP_KILROY And Not Leveler_QuestHandInWaived($QUEST_PUNCH_CLOWN, $a_i_Step) And Leveler_QuestNeedsHandIn($QUEST_PUNCH_CLOWN) Then Return $QUEST_PUNCH_CLOWN
	If $a_i_Step >= $LEVELER_STEP_UNLOCK_OLIAS And Not Leveler_QuestHandInWaived($QUEST_OLIAS, $a_i_Step) And Leveler_QuestNeedsHandIn($QUEST_OLIAS) Then Return $QUEST_OLIAS
	Return 0
EndFunc

; Log the blocking quest at most once every few seconds.
Func Leveler_LogTrackedQuestBlock($a_i_Step, $a_i_QuestID)
	If $a_i_QuestID = $g_i_QuestBlockId And $g_h_QuestBlockLog <> 0 And TimerDiff($g_h_QuestBlockLog) < 5000 Then Return
	$g_i_QuestBlockId = $a_i_QuestID
	$g_h_QuestBlockLog = TimerInit()
	If $a_i_QuestID < 0 Then
		Out("[Step] Quest log is still loading. Staying on '" & $g_as_StepNames[$a_i_Step] & "'.")
		Return
	EndIf
	Out("[Step] " & Leveler_QuestDisplayName($a_i_QuestID) & " is tracked and not handed in. Staying on '" & $g_as_StepNames[$a_i_Step] & "'.")
EndFunc
