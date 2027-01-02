#include-once

; Pathfinder, travel, NPC talk, combat waits, punch-out, and wipe recover.

; Eye of the North is map 642, or map 821 while the event outpost is active.
Func Leveler_IsEotnMap($a_i_Map = -1)
	If $a_i_Map < 0 Then $a_i_Map = Map_GetMapID()
	Return $a_i_Map = $MAP_EOTN Or $a_i_Map = $MAP_EOTN_EVENT
EndFunc

Func Leveler_EotnUnlocked()
	Return Map_IsMapUnlocked($MAP_EOTN) Or Map_IsMapUnlocked($MAP_EOTN_EVENT)
EndFunc

; Prefer the event outpost when the character is there or that map is unlocked.
Func Leveler_EotnMapId()
	Local $l_i_Map = Map_GetMapID()
	If $l_i_Map = $MAP_EOTN_EVENT Then Return $MAP_EOTN_EVENT
	If $l_i_Map = $MAP_EOTN Then Return $MAP_EOTN
	If Map_IsMapUnlocked($MAP_EOTN_EVENT) Then Return $MAP_EOTN_EVENT
	Return $MAP_EOTN
EndFunc

; Lion's Arch is map 55, or map 809 while Wintersday replaces the outpost.
Func Leveler_IsLionsArchMap($a_i_Map = -1)
	If $a_i_Map < 0 Then $a_i_Map = Map_GetMapID()
	Return $a_i_Map = $MAP_LIONS_ARCH Or $a_i_Map = $MAP_LIONS_ARCH_WINTERSDAY
EndFunc

Func Leveler_LionsArchUnlocked()
	Return Map_IsMapUnlocked($MAP_LIONS_ARCH) Or Map_IsMapUnlocked($MAP_LIONS_ARCH_WINTERSDAY)
EndFunc

; Prefer the Wintersday outpost when the character is there or that map is unlocked.
Func Leveler_LionsArchMapId()
	Local $l_i_Map = Map_GetMapID()
	If $l_i_Map = $MAP_LIONS_ARCH_WINTERSDAY Then Return $MAP_LIONS_ARCH_WINTERSDAY
	If $l_i_Map = $MAP_LIONS_ARCH Then Return $MAP_LIONS_ARCH
	If Map_IsMapUnlocked($MAP_LIONS_ARCH_WINTERSDAY) Then Return $MAP_LIONS_ARCH_WINTERSDAY
	Return $MAP_LIONS_ARCH
EndFunc

; Kamadan is map 449, or map 819 while Wintersday replaces the outpost.
Func Leveler_IsKamadanMap($a_i_Map = -1)
	If $a_i_Map < 0 Then $a_i_Map = Map_GetMapID()
	Return $a_i_Map = $MAP_KAMADAN Or $a_i_Map = $MAP_KAMADAN_WINTERSDAY
EndFunc

Func Leveler_KamadanUnlocked()
	Return Map_IsMapUnlocked($MAP_KAMADAN) Or Map_IsMapUnlocked($MAP_KAMADAN_WINTERSDAY)
EndFunc

; Prefer the Wintersday outpost when the character is there or that map is unlocked.
Func Leveler_KamadanMapId()
	Local $l_i_Map = Map_GetMapID()
	If $l_i_Map = $MAP_KAMADAN_WINTERSDAY Then Return $MAP_KAMADAN_WINTERSDAY
	If $l_i_Map = $MAP_KAMADAN Then Return $MAP_KAMADAN
	If Map_IsMapUnlocked($MAP_KAMADAN_WINTERSDAY) Then Return $MAP_KAMADAN_WINTERSDAY
	Return $MAP_KAMADAN
EndFunc

; Wait until either Eye of the North outpost has loaded.
Func Leveler_WaitForEotn($a_i_Timeout = 45000)
	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < $a_i_Timeout
		If Leveler_IsEotnMap() And Not Map_GetInstanceInfo("IsLoading") Then Return Leveler_WaitUntilMapReady()
		Sleep(200)
	WEnd
	If Leveler_IsEotnMap() Then Return Leveler_WaitUntilMapReady()
	Out("[Move] Timed out waiting for Eye of the North (still " & Map_GetMapID() & ")")
	Return False
EndFunc

#Region Movement
; Coordinate walks, mesh support, and portal exits.
; Explorables walk the destination XY first. The mesh is used when that walk stalls, and on mission bridges.
; Bridges need the mesh layer of each waypoint. Rebuilding the route, or finishing on layer 0, walks back off the bridge.

; Fight in explorables, missions, and punch-out instances. Stay pacifist in outposts.
; Mission instances can keep instance Type 0, so this uses Leveler_InFightInstance.
Func Leveler_ShouldFightHere()
	If Map_GetInstanceInfo("IsLoading") Then Return False
	If Leveler_IsPunchoutMap() Then Return True
	Return Leveler_InFightInstance()
EndFunc

; Clear the outpost stall timer so the next walk starts a fresh 20-second wait.
Func Leveler_OutpostStuckReset()
	$g_h_OutpostStuck = 0
	$g_f_OutpostStuckX = 0
	$g_f_OutpostStuckY = 0
EndFunc

; True when this outpost walk has been still for 20 seconds and the district was changed.
; Callers then rebuild the walk from the new spawn.
Func Leveler_OutpostUnstickIfNeeded()
	If $g_b_OutpostUnsticking Then Return False
	If Map_GetInstanceInfo("IsLoading") Then
		Leveler_OutpostStuckReset()
		Return False
	EndIf
	If Not Leveler_IsOutpost() Then
		Leveler_OutpostStuckReset()
		Return False
	EndIf
	If $g_b_LevelerPaused Then
		Leveler_OutpostStuckReset()
		Return False
	EndIf

	Local $l_f_X = Agent_GetAgentInfo(-2, "X")
	Local $l_f_Y = Agent_GetAgentInfo(-2, "Y")
	If $g_h_OutpostStuck = 0 Then
		$g_h_OutpostStuck = TimerInit()
		$g_f_OutpostStuckX = $l_f_X
		$g_f_OutpostStuckY = $l_f_Y
		Return False
	EndIf

	Local $l_f_Moved = Sqrt(($l_f_X - $g_f_OutpostStuckX) ^ 2 + ($l_f_Y - $g_f_OutpostStuckY) ^ 2)
	If $l_f_Moved >= $LEVELER_OUTPOST_STUCK_MOVE Then
		$g_h_OutpostStuck = TimerInit()
		$g_f_OutpostStuckX = $l_f_X
		$g_f_OutpostStuckY = $l_f_Y
		$g_i_OutpostUnstickTries = 0
		Return False
	EndIf

	If TimerDiff($g_h_OutpostStuck) < $LEVELER_OUTPOST_STUCK_MS Then Return False
	If $g_i_OutpostUnstickTries >= $LEVELER_OUTPOST_UNSTICK_MAX Then Return False

	$g_i_OutpostUnstickTries += 1
	$g_b_OutpostUnsticking = True
	Out("[Move] Stuck while moving in the outpost. Changing district to reload position.")
	Agent_CancelAction()
	Local $l_i_Map = Map_GetMapID()
	Leveler_Travel($l_i_Map, True)
	If Map_GetMapID() = $l_i_Map Then Leveler_WaitUntilMapReady()
	Leveler_WaitForLivePosition()
	$g_b_OutpostUnsticking = False
	Leveler_OutpostStuckReset()
	Return Leveler_IsOutpost() And Map_GetMapID() = $l_i_Map
EndFunc

; True in an explorable. Missions, punch-out, and outposts keep their own walk.
; Cho / Zen / Vizunah / Nahpui can keep the lobby map id, so those ids stay on the mesh walk.
Func Leveler_ExplorableCoordWalk()
	If Not Leveler_ShouldFightHere() Then Return False
	If Leveler_IsPunchoutMap() Then Return False
	Switch Map_GetMapID()
		Case $MAP_CHO_OUTPOST, $MAP_CHO_MISSION, $MAP_ZEN_OP, $MAP_ZEN_MISSION, $MAP_VIZUNAH, $MAP_VIZUNAH_MISSION, $MAP_NAHPUI, $MAP_NAHPUI_MISSION
			Return False
	EndSwitch
	Return True
EndFunc

; Remember the instance a walk started in. A nested walk keeps the outer instance.
Func Leveler_BeginWalkGuard()
	If $g_i_LevelerWalkDepth = 0 Then
		$g_b_LevelerWalkLeft = False
		$g_i_LevelerWalkMap = Map_GetMapID()
		$g_b_LevelerWalkFight = Leveler_InFightInstance()
	EndIf
	$g_i_LevelerWalkDepth += 1
	Leveler_NoteWalkInstance()
EndFunc

Func Leveler_EndWalkGuard()
	If $g_i_LevelerWalkDepth > 0 Then $g_i_LevelerWalkDepth -= 1
EndFunc

; Latch a load, a map change, or a fight-instance change. A later return to Gunnar's Hold
; still counts as having left, so the old Kilroy path does not resume.
Func Leveler_NoteWalkInstance()
	If $g_i_LevelerWalkDepth <= 0 Then Return
	If Map_GetInstanceInfo("IsLoading") Then
		$g_b_LevelerWalkLeft = True
		Return
	EndIf
	If Map_GetMapID() <> $g_i_LevelerWalkMap Then $g_b_LevelerWalkLeft = True
	If Leveler_InFightInstance() <> $g_b_LevelerWalkFight Then $g_b_LevelerWalkLeft = True
EndFunc

; True when a Punch-Out or Kilroy walk should stop instead of continuing its coordinates.
Func Leveler_FarmWalkBroken()
	If Not $g_b_FarmMode And Not $g_b_KilroyMode Then Return False
	Leveler_NoteWalkInstance()
	If Map_GetInstanceInfo("IsLoading") Then Return True
	If $g_b_LevelerWalkLeft Then Return True
	If Leveler_IsPunchoutMap() Then Return False
	If Map_GetMapID() <> $MAP_GUNNAR Then Return True
	If Agent_GetAgentPtr(-2) <> 0 And Agent_GetAgentInfo(-2, "IsDead") Then Return True
	Return False
EndFunc

; After a downed return, wait until Gunnar's Hold is loaded, the character is up, and XY has settled.
; Then the farm starts a new walk to Kilroy from that spawn.
Func Leveler_SettleGunnarFarm()
	$g_b_KilroyRecovery = False
	If Map_GetInstanceInfo("IsLoading") Or Map_GetMapID() <> $MAP_GUNNAR Then
		If Not Leveler_WaitUntilMapReady() And Map_GetMapID() <> $MAP_GUNNAR Then
			If Not Leveler_Travel($MAP_GUNNAR) Then Return False
		EndIf
	EndIf
	If Map_GetMapID() <> $MAP_GUNNAR Then
		If Not Leveler_Travel($MAP_GUNNAR) Then Return False
	EndIf
	If Not Leveler_WaitOutpostSettled($MAP_GUNNAR) Then Return False
	Local $l_h_Alive = TimerInit()
	While Agent_GetAgentPtr(-2) <> 0 And Agent_GetAgentInfo(-2, "IsDead") And TimerDiff($l_h_Alive) < 15000
		If $g_b_LevelerPaused Then Return False
		Sleep(250)
	WEnd
	If Agent_GetAgentPtr(-2) <> 0 And Agent_GetAgentInfo(-2, "IsDead") Then Return False
	If Not Leveler_WaitStablePosition() Then Return False
	$g_b_LevelerWalkLeft = False
	$g_i_LevelerWalkDepth = 0
	Return Map_GetMapID() = $MAP_GUNNAR And Leveler_IsOutpost()
EndFunc

; $a_b_Combat True = fight while walking. False is ignored in explorables.
; Outposts never fight. Returns True if we arrived or the map changed.
; Explorables walk the destination coordinate first. The mesh is used when that walk stalls.
; Missions still walk the mesh: a loaded mesh is walked once, in order, on each waypoint's layer.
; Pathfinder_MoveTo is not used: it rebuilds the path every second and ends on layer 0, which walks back and forth on a bridge.
Func Leveler_MoveTo($a_f_X, $a_f_Y, $a_b_Combat = False)
	; FLT_MAX and other non-map points crash the client if they are clicked.
	If Not Leveler_MapXYOk($a_f_X, $a_f_Y) Then
		Out("[Move] Ignoring a destination that is not on the map")
		Return False
	EndIf
	If Leveler_IsOutpost() Then
		$g_i_OutpostUnstickTries = 0
		Leveler_OutpostStuckReset()
	EndIf
	If $g_b_LevelerPaused Then Return False
	Leveler_BeginWalkGuard()
	; Punch-Out farming stays in Gunnar's Hold. Norrhart is the Savage Nornbear fight.
	If Leveler_FarmWalkBroken() Then
		Out("[Farm] Kilroy walk left Gunnar's Hold or the character is down. Stopping the path.")
		Leveler_EndWalkGuard()
		Return False
	EndIf
	If $g_b_KilroyMode Or $g_b_FarmMode Or Leveler_IsPunchoutMap() Then Leveler_HandleKilroyDeath()
	If Leveler_IsWiped() Then
		Leveler_EndWalkGuard()
		Return False
	EndIf
	; A path built from the previous map's XY aims at the wrong place on this one.
	If Not Leveler_WaitForLivePosition() Then
		Leveler_EndWalkGuard()
		Return False
	EndIf
	If Leveler_FarmWalkBroken() Then
		Leveler_EndWalkGuard()
		Return False
	EndIf

	If Leveler_ShouldFightHere() Then
		$a_b_Combat = True
	ElseIf Leveler_IsOutpost() Then
		$a_b_Combat = False
	EndIf

	; Punch-out arenas: AU3 Runner_MoveAndFight (walk, clear foes, resume). No Pathfinder/UAI.
	If Leveler_IsPunchoutMap() And $a_b_Combat Then
		Local $l_b_Punch = Leveler_MoveAndFight($a_f_X, $a_f_Y)
		Leveler_EndWalkGuard()
		Return $l_b_Punch
	EndIf

	; A shortest mesh walk on these roads leaves the pathing mesh. Follow the recorded road instead.
	If Not $g_b_LevelerRoadWalk And Agent_GetDistanceToXY($a_f_X, $a_f_Y) >= 500 Then
		Local $l_i_Road = Leveler_TryWalkRoad($a_f_X, $a_f_Y, $a_b_Combat)
		If $l_i_Road <> 0 Then
			Local $l_b_Road = $l_i_Road > 0 And Not Leveler_FarmWalkBroken()
			Leveler_EndWalkGuard()
			Return $l_b_Road
		EndIf
	EndIf

	Local $l_i_StartMap = Map_GetMapID()
	Local $l_b_Mission = Leveler_InMissionInstance()
	Local $l_b_Explorable = Leveler_ShouldFightHere()
	Leveler_EnsurePathfinder()

	Local $l_v_Obstacles = 0
	If $a_b_Combat Then
		Leveler_PrepareCombatAI()
		; Mission bridges are single-file. Enemy obstacles block A* on the only walkable strip.
		If Not $l_b_Mission Then $l_v_Obstacles = "Leveler_GetObstacles"
	EndIf

	$g_b_LevelerPathCombat = $a_b_Combat

	Local $l_b_Ok = False
	Local $l_b_HaveMesh = Leveler_PathMeshReady()
	Local $l_b_CoordFirst = Leveler_ExplorableCoordWalk()
	If $l_b_CoordFirst Then
		; Stop a blocked coordinate walk after 10 seconds without progress so the mesh can help.
		$l_b_Ok = Leveler_MoveDirect($a_f_X, $a_f_Y, 90000, $a_b_Combat, 10000)
		If Not $l_b_Ok And Map_GetMapID() = $l_i_StartMap And Agent_GetDistanceToXY($a_f_X, $a_f_Y) >= $LEVELER_ARRIVE_RANGE Then
			If $l_b_HaveMesh Then
				Out("[Move] Coordinate walk stalled; using the path mesh")
				$l_b_Ok = Leveler_TryMeshWalk($a_f_X, $a_f_Y, $l_v_Obstacles, $a_b_Combat, $l_i_StartMap)
			EndIf
		EndIf
	ElseIf $l_b_HaveMesh Then
		$l_b_Ok = Leveler_TryMeshWalk($a_f_X, $a_f_Y, $l_v_Obstacles, $a_b_Combat, $l_i_StartMap)
	Else
		If ($l_b_Mission Or $l_b_Explorable) And Not $g_b_LevelerPathfinderGaveUp And Not $g_b_LevelerPathfinderDeferred Then
			Out("[Move] No path mesh for map " & $l_i_StartMap & "; creeping across bridges on the current layer")
		EndIf
		$l_b_Ok = Leveler_MoveDirect($a_f_X, $a_f_Y, 90000, $a_b_Combat)
	EndIf

	If Leveler_FarmWalkBroken() Then
		Leveler_EndWalkGuard()
		Return False
	EndIf
	If Map_GetMapID() <> $l_i_StartMap Then
		Leveler_EndWalkGuard()
		Return True
	EndIf
	If Leveler_IsWiped() Then
		Leveler_EndWalkGuard()
		Return False
	EndIf
	If $a_b_Combat And Not Map_GetInstanceInfo("IsLoading") And Not $g_b_KilroyRecovery Then Leveler_LootNearby(0, 1800, 7000)
	If Agent_GetDistanceToXY($a_f_X, $a_f_Y) < $LEVELER_ARRIVE_RANGE Then
		Leveler_EndWalkGuard()
		Return True
	EndIf
	Leveler_EndWalkGuard()
	Return $l_b_Ok
EndFunc

; Run to a point without stopping to fight. One path is followed to the end.
; Enemy obstacles are used for the first path so Destroyers are skirted when the mesh allows.
; Rebuilding that path every tick, and cancelling the move, only stepped two waypoints at a time.
Func Leveler_RunTo($a_f_X, $a_f_Y, $a_i_Timeout = 180000)
	If $g_b_LevelerPaused Then Return False
	If Not Leveler_WaitForLivePosition() Then Return False
	Leveler_SetPacifist()
	Leveler_EnsurePathfinder()
	Local $l_i_StartMap = Map_GetMapID()
	Local $l_b_Avoid = True
	Local $l_a_Path = Leveler_BuildRunPath($a_f_X, $a_f_Y, True)
	If Not IsArray($l_a_Path) Or UBound($l_a_Path) = 0 Then
		$l_b_Avoid = False
		$l_a_Path = Leveler_BuildRunPath($a_f_X, $a_f_Y, False)
		Out("[Move] No path around enemies. Running straight to " & Round($a_f_X) & ", " & Round($a_f_Y))
	Else
		Out("[Move] Running to " & Round($a_f_X) & ", " & Round($a_f_Y) & " (" & UBound($l_a_Path) & " waypoints, no fighting)")
	EndIf

	Local $l_i_Index = 0
	Local $l_h_Timer = TimerInit()
	Local $l_h_Stuck = TimerInit()
	Local $l_f_StuckX = Agent_GetAgentInfo(-2, "X")
	Local $l_f_StuckY = Agent_GetAgentInfo(-2, "Y")

	While TimerDiff($l_h_Timer) < $a_i_Timeout
		If $g_b_LevelerPaused Then Return False
		If Leveler_IsWiped() Then Return False
		If Leveler_SkipCinematic() Then
			Sleep(250)
			ContinueLoop
		EndIf
		If Map_GetMapID() <> $l_i_StartMap Then Return True
		Leveler_RememberLivePosition()
		If Agent_GetDistanceToXY($a_f_X, $a_f_Y) < $LEVELER_ARRIVE_RANGE Then Return True
		If Leveler_OutpostUnstickIfNeeded() Then
			$l_a_Path = Leveler_BuildRunPath($a_f_X, $a_f_Y, $l_b_Avoid)
			$l_i_Index = 0
			$l_h_Timer = TimerInit()
			$l_h_Stuck = TimerInit()
			$l_f_StuckX = Agent_GetAgentInfo(-2, "X")
			$l_f_StuckY = Agent_GetAgentInfo(-2, "Y")
			ContinueLoop
		EndIf

		If IsArray($l_a_Path) Then
			While $l_i_Index < UBound($l_a_Path)
				If Agent_GetDistanceToXY($l_a_Path[$l_i_Index][0], $l_a_Path[$l_i_Index][1]) >= 300 Then ExitLoop
				$l_i_Index += 1
			WEnd
		EndIf

		Local $l_f_GoX = $a_f_X
		Local $l_f_GoY = $a_f_Y
		Local $l_i_GoLayer = Agent_GetAgentInfo(-2, "Plane")
		If IsArray($l_a_Path) And $l_i_Index < UBound($l_a_Path) Then
			$l_f_GoX = $l_a_Path[$l_i_Index][0]
			$l_f_GoY = $l_a_Path[$l_i_Index][1]
			$l_i_GoLayer = Leveler_MeshMovePlane($l_a_Path, $l_a_Path[$l_i_Index][2])
		EndIf
		Map_MoveLayer($l_f_GoX, $l_f_GoY, $l_i_GoLayer)

		If TimerDiff($l_h_Stuck) > 2500 Then
			Local $l_f_NowX = Agent_GetAgentInfo(-2, "X")
			Local $l_f_NowY = Agent_GetAgentInfo(-2, "Y")
			Local $l_f_Moved = Sqrt(($l_f_NowX - $l_f_StuckX) ^ 2 + ($l_f_NowY - $l_f_StuckY) ^ 2)
			If $l_f_Moved < 120 Then
				If $l_b_Avoid Then
					$l_b_Avoid = False
					Out("[Move] Avoid path is blocked. Running through to " & Round($a_f_X) & ", " & Round($a_f_Y))
				EndIf
				$l_a_Path = Leveler_BuildRunPath($a_f_X, $a_f_Y, False)
				$l_i_Index = 0
			EndIf
			$l_f_StuckX = $l_f_NowX
			$l_f_StuckY = $l_f_NowY
			$l_h_Stuck = TimerInit()
		EndIf
		Sleep(50)
	WEnd
	If Map_GetMapID() <> $l_i_StartMap Then Return True
	Return Agent_GetDistanceToXY($a_f_X, $a_f_Y) < $LEVELER_ARRIVE_RANGE
EndFunc

; Mesh walk, then a retry without enemy obstacles. Only the last stretch is crept if the destination is close.
Func Leveler_TryMeshWalk($a_f_X, $a_f_Y, $a_v_Obstacles, $a_b_Combat, $a_i_StartMap)
	Local $l_b_Ok = Leveler_WalkMesh($a_f_X, $a_f_Y, $a_v_Obstacles, $a_b_Combat)
	If Not $l_b_Ok And Map_GetMapID() = $a_i_StartMap And Agent_GetDistanceToXY($a_f_X, $a_f_Y) >= $LEVELER_ARRIVE_RANGE Then
		If $a_v_Obstacles <> 0 Then
			Out("[Move] Retrying mesh route without combat obstacles")
			$l_b_Ok = Leveler_WalkMesh($a_f_X, $a_f_Y, 0, $a_b_Combat)
		EndIf
	EndIf
	If Not $l_b_Ok And Map_GetMapID() = $a_i_StartMap And Agent_GetDistanceToXY($a_f_X, $a_f_Y) >= $LEVELER_ARRIVE_RANGE Then
		; Outposts use the client's own pathing. A failed mesh query still leaves a walkable floor.
		If Leveler_IsOutpost() Then
			Out("[Move] Mesh walk did not arrive in the outpost; walking directly to " & Round($a_f_X) & ", " & Round($a_f_Y))
			$l_b_Ok = Leveler_MoveDirect($a_f_X, $a_f_Y, 45000, $a_b_Combat)
		; A long straight creep leaves the road. Only the last stretch is walked directly.
		ElseIf Agent_GetDistanceToXY($a_f_X, $a_f_Y) < 700 Then
			Out("[Move] Mesh walk did not arrive; creeping the last stretch")
			$l_b_Ok = Leveler_MoveDirect($a_f_X, $a_f_Y, 20000, $a_b_Combat)
		Else
			Out("[Move] Mesh walk did not arrive and the destination is still far")
		EndIf
	EndIf
	Return $l_b_Ok
EndFunc

; True when a pathfinder layer on this route is the plane the character is standing on.
; Bridges use that numbering. Eye of the North reports client plane 18 while the floor mesh is layer 22.
Func Leveler_MeshUsesClientPlane(Const ByRef $a_a_Path)
	If Not IsArray($a_a_Path) Or UBound($a_a_Path) = 0 Then Return False
	Local $l_i_Plane = Int(Agent_GetAgentInfo(-2, "Plane"))
	Local $i
	For $i = 0 To UBound($a_a_Path) - 1
		If Int($a_a_Path[$i][2]) = $l_i_Plane Then Return True
	Next
	Return False
EndFunc

; Plane for Map_MoveLayer. A mesh layer that is not a client plane crashes the client.
Func Leveler_MeshMovePlane(Const ByRef $a_a_Path, $a_i_MeshLayer)
	If Leveler_MeshUsesClientPlane($a_a_Path) Then Return $a_i_MeshLayer
	Return Agent_GetAgentInfo(-2, "Plane")
EndFunc

; One mesh route, walked in order. Do not rebuild it every second: the new first point is
; often the ramp behind the character, and that is the bridge back-and-forth.
Func Leveler_WalkMesh($a_f_X, $a_f_Y, $a_v_Obstacles, $a_b_Combat)
	If Not Leveler_WaitForLivePosition() Then Return False
	Local $l_i_StartMap = Map_GetMapID()
	Local $l_a_Path = Leveler_BuildMeshPath($a_f_X, $a_f_Y, $a_v_Obstacles)
	If UBound($l_a_Path) = 0 Then
		Out("[Move] No mesh route to " & Round($a_f_X) & ", " & Round($a_f_Y))
		Return False
	EndIf
	Out("[Move] Mesh route to " & Round($a_f_X) & ", " & Round($a_f_Y) & " (" & UBound($l_a_Path) & " waypoints)")
	If Not Leveler_MeshUsesClientPlane($l_a_Path) Then
		Out("[Move] Mesh layer " & Int($l_a_Path[0][2]) & " is not client plane " & Int(Agent_GetAgentInfo(-2, "Plane")) & "; walking on the client plane")
	EndIf

	Local $l_i_Index = 0
	Local $l_i_Layer = Leveler_MeshMovePlane($l_a_Path, $l_a_Path[0][2])
	Local $l_h_Timer = TimerInit()
	Local $l_h_Stuck = TimerInit()
	Local $l_f_StuckX = Agent_GetAgentInfo(-2, "X")
	Local $l_f_StuckY = Agent_GetAgentInfo(-2, "Y")
	Local $l_f_Best = Agent_GetDistanceToXY($a_f_X, $a_f_Y)
	Local $l_h_Best = TimerInit()
	Local $l_b_Creep = False
	Local $l_b_Rebuilt = False
	Local $l_i_Forced = 0

	While TimerDiff($l_h_Timer) < 180000
		If $g_b_LevelerPaused Then Return False
		If Leveler_IsWiped() Or Leveler_FarmWalkBroken() Then Return False
		If Leveler_SkipCinematic() Then
			Sleep(250)
			ContinueLoop
		EndIf
		If Map_GetMapID() <> $l_i_StartMap Then Return True
		Leveler_RememberLivePosition()
		If Leveler_IsDownOnWalk() Then
			If Not Leveler_WaitWalkRevive() Then Return False
			$l_h_Timer = TimerInit()
			$l_h_Best = TimerInit()
			$l_h_Stuck = TimerInit()
			ContinueLoop
		EndIf
		If Agent_GetDistanceToXY($a_f_X, $a_f_Y) < $LEVELER_ARRIVE_RANGE Then Return True
		Leveler_ConsumableTick()
		Leveler_SummonTick()
		If Leveler_OutpostUnstickIfNeeded() Then
			If Not Leveler_WaitForLivePosition() Then Return False
			$l_a_Path = Leveler_BuildMeshPath($a_f_X, $a_f_Y, $a_v_Obstacles)
			If UBound($l_a_Path) = 0 Then Return False
			Out("[Move] Mesh route to " & Round($a_f_X) & ", " & Round($a_f_Y) & " (" & UBound($l_a_Path) & " waypoints)")
			If Not Leveler_MeshUsesClientPlane($l_a_Path) Then
				Out("[Move] Mesh layer " & Int($l_a_Path[0][2]) & " is not client plane " & Int(Agent_GetAgentInfo(-2, "Plane")) & "; walking on the client plane")
			EndIf
			$l_i_Index = 0
			$l_i_Layer = Leveler_MeshMovePlane($l_a_Path, $l_a_Path[0][2])
			$l_h_Timer = TimerInit()
			$l_h_Stuck = TimerInit()
			$l_f_StuckX = Agent_GetAgentInfo(-2, "X")
			$l_f_StuckY = Agent_GetAgentInfo(-2, "Y")
			$l_f_Best = Agent_GetDistanceToXY($a_f_X, $a_f_Y)
			$l_h_Best = TimerInit()
			$l_b_Creep = False
			$l_b_Rebuilt = False
			$l_i_Forced = 0
			ContinueLoop
		EndIf

		If $a_b_Combat Or $g_b_SpiritRiftWatch Then
			Local $l_b_Fighting = $a_b_Combat And Leveler_ShouldFightHere() And Leveler_CountFightEnemies($LEVELER_AGGRO) > 0
			Leveler_PathCombat()
			If $l_b_Fighting Then
				$l_h_Best = TimerInit()
				$l_f_Best = Agent_GetDistanceToXY($a_f_X, $a_f_Y)
				$l_h_Stuck = TimerInit()
				$l_f_StuckX = Agent_GetAgentInfo(-2, "X")
				$l_f_StuckY = Agent_GetAgentInfo(-2, "Y")
				$l_b_Creep = False
				If Not Leveler_InDanger($LEVELER_AGGRO) And Not Map_GetInstanceInfo("IsLoading") And Not $g_b_KilroyRecovery Then
					Leveler_LootNearby(0, 1800, 7000)
				EndIf
			EndIf
		EndIf

		Local $l_f_Dist = Agent_GetDistanceToXY($a_f_X, $a_f_Y)
		If $l_f_Dist + 80 < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_h_Best = TimerInit()
			$l_b_Creep = False
			$l_i_Forced = 0
		ElseIf TimerDiff($l_h_Best) > 25000 Then
			Return False
		EndIf

		$l_i_Index = Leveler_MeshIndex($l_a_Path, $l_i_Index)
		Local $l_f_MyX = Agent_GetAgentInfo(-2, "X")
		Local $l_f_MyY = Agent_GetAgentInfo(-2, "Y")
		Local $l_f_GoX = $a_f_X
		Local $l_f_GoY = $a_f_Y
		If $l_i_Index < UBound($l_a_Path) Then
			$l_f_GoX = $l_a_Path[$l_i_Index][0]
			$l_f_GoY = $l_a_Path[$l_i_Index][1]
			$l_i_Layer = Leveler_MeshMovePlane($l_a_Path, $l_a_Path[$l_i_Index][2])
		EndIf
		; A long click toward the next mesh point cuts the corner. Step along that line instead.
		Local $l_f_Hop = Sqrt(($l_f_GoX - $l_f_MyX) ^ 2 + ($l_f_GoY - $l_f_MyY) ^ 2)
		If $l_f_Hop > 240 Then
			$l_f_GoX = $l_f_MyX + ($l_f_GoX - $l_f_MyX) / $l_f_Hop * 240
			$l_f_GoY = $l_f_MyY + ($l_f_GoY - $l_f_MyY) / $l_f_Hop * 240
		EndIf
		; The last stretch of an exit stays on the plane we reached. Forcing layer 0 here walks back off the bridge.
		If $l_f_Dist < 400 Then $l_i_Layer = Agent_GetAgentInfo(-2, "Plane")

		If TimerDiff($l_h_Stuck) > 2000 Then
			Local $l_f_Moved = Sqrt(($l_f_MyX - $l_f_StuckX) ^ 2 + ($l_f_MyY - $l_f_StuckY) ^ 2)
			If $l_f_Moved < 120 Then
				If Not $l_b_Creep Then
					$l_b_Creep = True
				ElseIf $l_i_Index < UBound($l_a_Path) Then
					$l_i_Index += 1
					$l_i_Forced += 1
					$l_b_Creep = False
				EndIf
				If $l_i_Forced >= 3 And Not $l_b_Rebuilt Then
					$l_b_Rebuilt = True
					$l_i_Forced = 0
					$l_a_Path = Leveler_BuildMeshPath($a_f_X, $a_f_Y, 0)
					$l_i_Index = 0
					If UBound($l_a_Path) = 0 Then Return False
					Out("[Move] Rebuilt mesh route to " & Round($a_f_X) & ", " & Round($a_f_Y) & " (" & UBound($l_a_Path) & " waypoints)")
				EndIf
			Else
				$l_b_Creep = False
			EndIf
			$l_f_StuckX = $l_f_MyX
			$l_f_StuckY = $l_f_MyY
			$l_h_Stuck = TimerInit()
		EndIf

		If $l_b_Creep Then
			Local $l_f_Dx = $l_f_GoX - $l_f_MyX
			Local $l_f_Dy = $l_f_GoY - $l_f_MyY
			Local $l_f_Len = Sqrt($l_f_Dx ^ 2 + $l_f_Dy ^ 2)
			If $l_f_Len > 220 Then
				$l_f_GoX = $l_f_MyX + $l_f_Dx / $l_f_Len * 220
				$l_f_GoY = $l_f_MyY + $l_f_Dy / $l_f_Len * 220
			EndIf
		EndIf
		Map_MoveLayer($l_f_GoX, $l_f_GoY, $l_i_Layer)
		Sleep(50)
	WEnd
	If Map_GetMapID() <> $l_i_StartMap Then Return True
	Return Agent_GetDistanceToXY($a_f_X, $a_f_Y) < $LEVELER_ARRIVE_RANGE
EndFunc

; Drop waypoints we have already passed so a bridge ramp behind us is not the next click.
Func Leveler_MeshIndex($a_a_Path, $a_i_Index)
	Local $l_i_N = UBound($a_a_Path)
	Local $l_f_X = Agent_GetAgentInfo(-2, "X")
	Local $l_f_Y = Agent_GetAgentInfo(-2, "Y")
	While $a_i_Index < $l_i_N
		Local $l_f_D = Sqrt(($l_f_X - $a_a_Path[$a_i_Index][0]) ^ 2 + ($l_f_Y - $a_a_Path[$a_i_Index][1]) ^ 2)
		If $l_f_D < 100 Then
			$a_i_Index += 1
			ContinueLoop
		EndIf
		If $a_i_Index + 1 < $l_i_N Then
			Local $l_f_D2 = Sqrt(($l_f_X - $a_a_Path[$a_i_Index + 1][0]) ^ 2 + ($l_f_Y - $a_a_Path[$a_i_Index + 1][1]) ^ 2)
			If $l_f_D2 + 120 < $l_f_D Then
				$a_i_Index += 1
				ContinueLoop
			EndIf
		EndIf
		ExitLoop
	WEnd
	Return $a_i_Index
EndFunc

; Mesh path with bridge ramps kept. The plugin default of 1250 deletes the layer change.
Func Leveler_BuildMeshPath($a_f_X, $a_f_Y, $a_v_Obstacles)
	Local $l_v_Obs = 0
	If IsString($a_v_Obstacles) And $a_v_Obstacles <> "" And $a_v_Obstacles <> "0" Then
		$l_v_Obs = Call($a_v_Obstacles)
	ElseIf IsArray($a_v_Obstacles) Then
		$l_v_Obs = $a_v_Obstacles
	EndIf
	; 120 keeps the walk on the mesh. 450 lets the next click cut a corner off the road.
	Return Leveler_FindPath($a_f_X, $a_f_Y, $l_v_Obs, 120)
EndFunc

; Pathfinder path to a point. $a_b_Avoid adds nearby obstacles so the run steps around them.
Func Leveler_BuildRunPath($a_f_X, $a_f_Y, $a_b_Avoid)
	Local $l_a_None[0][4]
	If Not Leveler_PathMeshReady() Then Return $l_a_None
	Local $l_v_Obs = 0
	If $a_b_Avoid Then $l_v_Obs = Leveler_GetObstacles(400, 2500)
	Return Leveler_FindPath($a_f_X, $a_f_Y, $l_v_Obs, 120)
EndFunc

; Heroes avoid combat so they follow the run instead of pulling Destroyers. 0 = Fight, 2 = Avoid.
; Restoring Fight puts Ogden back on Guard and the other heroes back on Fight.
Func Leveler_SetHeroesBehavior($a_i_Behavior)
	If $a_i_Behavior = 0 Then
		Leveler_ApplyHeroTeamBehavior()
		Return
	EndIf
	Local $l_i_Count = Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
	If $l_i_Count < 1 Then Return
	Local $i
	For $i = 1 To $l_i_Count
		If Party_GetMyPartyHeroInfo($i, "AgentID") = 0 Then ContinueLoop
		Ui_SetHeroBehavior($i, $a_i_Behavior)
	Next
EndFunc

; Straight move on the current layer. A long click stops at a bridge ramp, so a stall
; becomes short steps. One attempt uses the other plane; flipping every tick is the back-and-forth.
; $a_i_StallMs > 0 returns False when the walk stops getting closer, so a mesh route can take over.
Func Leveler_MoveDirect($a_f_X, $a_f_Y, $a_i_Timeout = 30000, $a_b_Combat = False, $a_i_StallMs = 0)
	If Not Leveler_WaitForLivePosition() Then Return False
	If Leveler_IsOutpost() And $a_i_Timeout < 45000 Then $a_i_Timeout = 45000
	Local $l_i_StartMap = Map_GetMapID()
	Local $l_h_Timer = TimerInit()
	Local $l_h_Stuck = TimerInit()
	Local $l_f_StuckX = Agent_GetAgentInfo(-2, "X")
	Local $l_f_StuckY = Agent_GetAgentInfo(-2, "Y")
	Local $l_f_Best = Agent_GetDistanceToXY($a_f_X, $a_f_Y)
	Local $l_h_Best = TimerInit()
	Local $l_b_Creep = False
	Local $l_b_TriedOtherPlane = False
	While TimerDiff($l_h_Timer) < $a_i_Timeout
		If $g_b_LevelerPaused Then Return False
		If Leveler_IsWiped() Or Leveler_FarmWalkBroken() Then Return False
		If Map_GetInstanceInfo("IsLoading") And ($g_b_FarmMode Or $g_b_KilroyMode) Then Return False
		If Leveler_SkipCinematic() Then
			$l_h_Best = TimerInit()
			Sleep(250)
			ContinueLoop
		EndIf
		If Map_GetMapID() <> $l_i_StartMap Then Return True
		Leveler_RememberLivePosition()
		If Agent_GetDistanceToXY($a_f_X, $a_f_Y) < $LEVELER_ARRIVE_RANGE Then Return True
		If Leveler_OutpostUnstickIfNeeded() Then
			$l_h_Timer = TimerInit()
			$l_h_Stuck = TimerInit()
			$l_f_StuckX = Agent_GetAgentInfo(-2, "X")
			$l_f_StuckY = Agent_GetAgentInfo(-2, "Y")
			$l_f_Best = Agent_GetDistanceToXY($a_f_X, $a_f_Y)
			$l_h_Best = TimerInit()
			$l_b_Creep = False
			$l_b_TriedOtherPlane = False
			ContinueLoop
		EndIf
		Leveler_ConsumableTick()
		Leveler_SummonTick()
		If $a_b_Combat Then
			Local $l_b_WasFighting = Leveler_CountFightEnemies($LEVELER_AGGRO) > 0
			Leveler_CombatTick()
			If $l_b_WasFighting And Not Leveler_InDanger($LEVELER_AGGRO) Then
				If Not Map_GetInstanceInfo("IsLoading") And Not $g_b_KilroyRecovery Then Leveler_LootNearby(0, 1800, 7000)
			EndIf
		EndIf

		Local $l_f_MyX = Agent_GetAgentInfo(-2, "X")
		Local $l_f_MyY = Agent_GetAgentInfo(-2, "Y")
		Local $l_i_Plane = Agent_GetAgentInfo(-2, "Plane")
		Local $l_f_Dist = Agent_GetDistanceToXY($a_f_X, $a_f_Y)
		If $l_f_Dist + 80 < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_h_Best = TimerInit()
			$l_b_Creep = False
			$l_b_TriedOtherPlane = False
		ElseIf $a_i_StallMs > 0 Then
			; A fight holds the character in place. Count that as progress so the mesh is not started mid-pull.
			If $a_b_Combat And Leveler_CountFightEnemies($LEVELER_AGGRO) > 0 Then
				$l_h_Best = TimerInit()
				$l_f_Best = $l_f_Dist
			ElseIf TimerDiff($l_h_Best) > $a_i_StallMs Then
				Return False
			EndIf
		EndIf
		If TimerDiff($l_h_Stuck) > 2000 Then
			If Sqrt(($l_f_MyX - $l_f_StuckX) ^ 2 + ($l_f_MyY - $l_f_StuckY) ^ 2) < 120 Then $l_b_Creep = True
			$l_f_StuckX = $l_f_MyX
			$l_f_StuckY = $l_f_MyY
			$l_h_Stuck = TimerInit()
		EndIf

		Local $l_f_GoX = $a_f_X
		Local $l_f_GoY = $a_f_Y
		Local $l_i_GoPlane = $l_i_Plane
		If $l_b_Creep Then
			Local $l_f_Dx = $a_f_X - $l_f_MyX
			Local $l_f_Dy = $a_f_Y - $l_f_MyY
			Local $l_f_Len = Sqrt($l_f_Dx ^ 2 + $l_f_Dy ^ 2)
			If $l_f_Len > 350 Then
				$l_f_GoX = $l_f_MyX + $l_f_Dx / $l_f_Len * 350
				$l_f_GoY = $l_f_MyY + $l_f_Dy / $l_f_Len * 350
			EndIf
			If Not $l_b_TriedOtherPlane And TimerDiff($l_h_Best) > 4000 Then
				$l_b_TriedOtherPlane = True
				If $l_i_Plane = 0 Then
					$l_i_GoPlane = 1
				Else
					$l_i_GoPlane = 0
				EndIf
			EndIf
		EndIf
		Map_MoveLayer($l_f_GoX, $l_f_GoY, $l_i_GoPlane)
		Sleep(250)
	WEnd
	Return Agent_GetDistanceToXY($a_f_X, $a_f_Y) < $LEVELER_ARRIVE_RANGE
EndFunc

; Walk to X/Y, open the NPC, and send a dialog.
Func Leveler_MoveAndDialog($a_f_X, $a_f_Y, $a_i_Dialog, $a_b_Combat = False, $a_i_NpcModel = 0)
	Local $l_i_StartMap = Map_GetMapID()
	If Not Leveler_MoveTo($a_f_X, $a_f_Y, $a_b_Combat) And Map_GetMapID() = $l_i_StartMap Then Return False
	If Map_GetMapID() <> $l_i_StartMap Then Return True

	Local $l_i_Npc = Leveler_ResolveTalkNpc($a_f_X, $a_f_Y, $a_i_NpcModel)
	If $l_i_Npc = 0 Then
		Out("[Move] No NPC near " & Round($a_f_X) & ", " & Round($a_f_Y))
		Return False
	EndIf

	Return Leveler_TalkAndDialog($l_i_Npc, $a_i_Dialog)
EndFunc
#EndRegion Movement

#Region Eye Of The North
; Jora on Ice Cliff and Hall of Monuments hero talk.

Func Leveler_TalkHomHero($a_i_Model, $a_f_X, $a_f_Y, $a_i_Dialog, $a_s_Name)
	Out("[Step] Talking to " & $a_s_Name)
	Leveler_MoveTo($a_f_X, $a_f_Y, False)
	Local $l_i_Npc = Leveler_GetAgentByModel($a_i_Model)
	If $l_i_Npc = 0 Then $l_i_Npc = Leveler_GetNearestNPCAt($a_f_X, $a_f_Y, 500)
	If $l_i_Npc = 0 Then
		Out("[Step] " & $a_s_Name & " not found (model " & $a_i_Model & ")")
		Return False
	EndIf
	Local $l_i_Id = Number(Agent_GetAgentInfo($l_i_Npc, "ID"))
	If $l_i_Id = 0 Then $l_i_Id = Number($l_i_Npc)
	Agent_ChangeTarget($l_i_Id)
	Sleep(250)
	If Number(Agent_GetCurrentTarget()) <> $l_i_Id Then Agent_ChangeTarget($l_i_Npc)
	Sleep(150)
	Agent_GoNPC($l_i_Id)
	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < 8000
		If Agent_GetDistance($l_i_Npc) < $LEVELER_ARRIVE_RANGE Then ExitLoop
		Map_Move(Agent_GetAgentInfo($l_i_Npc, "X"), Agent_GetAgentInfo($l_i_Npc, "Y"), 20)
		Sleep(250)
	WEnd
	If Agent_GetDistance($l_i_Npc) >= $LEVELER_ARRIVE_RANGE Then
		Out("[Step] Could not reach " & $a_s_Name)
		Return False
	EndIf
	Sleep(500)
	Out("[Step] " & $a_s_Name & " dialog 0x" & Hex($a_i_Dialog, 6))
	Ui_Dialog($a_i_Dialog)
	Sleep(800)
	Return True
EndFunc

; Jora's agent id, matched by model then by name.
Func Leveler_GetJora()
	Local $l_i_Npc = Leveler_GetAgentByModel($MODEL_JORA)
	If $l_i_Npc = 0 Then $l_i_Npc = Leveler_GetAgentByModel($MODEL_JORA_ALT)
	If $l_i_Npc = 0 Then $l_i_Npc = Leveler_GetAgentByName("Jora")
	Return $l_i_Npc
EndFunc

; True when a living agent name contains this text. Intro NPCs are not always talk NPCs.
Func Leveler_AgentNamePresent($a_s_Name)
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $i
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		If Agent_GetAgentInfo($i, "IsDead") Then ContinueLoop
		If StringInStr(Agent_GetAgentInfo($i, "Name"), $a_s_Name) Then Return True
	Next
	Return False
EndFunc

; Speak with Jora is done once her marker is gone and the compass has left her first spot.
; Reads the log only. RequestInfos stays with the talk, not this poll.
Func Leveler_JoraSpeakDone()
	If Not Leveler_HasQuest($QUEST_AGAINST_DESTROYERS) Then Return False
	Local $l_i_Jora = Leveler_GetJora()
	If $l_i_Jora <> 0 And Agent_GetAgentInfo($l_i_Jora, "HasQuest") Then Return False
	Local $l_f_MX = Quest_GetQuestInfo($QUEST_AGAINST_DESTROYERS, "MarkerX")
	Local $l_f_MY = Quest_GetQuestInfo($QUEST_AGAINST_DESTROYERS, "MarkerY")
	; A missing marker is not proof the talk already happened.
	If Not Leveler_MapXYOk($l_f_MX, $l_f_MY) Then Return False
	If $l_f_MX = 0 And $l_f_MY = 0 Then Return False
	Local $l_f_DX = $l_f_MX - $JORA_DESTROYERS_X
	Local $l_f_DY = $l_f_MY - $JORA_DESTROYERS_Y
	If Sqrt($l_f_DX * $l_f_DX + $l_f_DY * $l_f_DY) < 2500 Then Return False
	Return True
EndFunc

; Compass marker is still on Jora's first Ice Cliff spot.
Func Leveler_JoraMarkerStillHere()
	Local $l_f_MX = Quest_GetQuestInfo($QUEST_AGAINST_DESTROYERS, "MarkerX")
	Local $l_f_MY = Quest_GetQuestInfo($QUEST_AGAINST_DESTROYERS, "MarkerY")
	If Not Leveler_MapXYOk($l_f_MX, $l_f_MY) Then Return False
	If $l_f_MX = 0 And $l_f_MY = 0 Then Return False
	Local $l_f_DX = $l_f_MX - $JORA_DESTROYERS_X
	Local $l_f_DY = $l_f_MY - $JORA_DESTROYERS_Y
	Return Sqrt($l_f_DX * $l_f_DX + $l_f_DY * $l_f_DY) < 2500
EndFunc

; First visit plays Jora, Olaf, and Sif. Quest packets during that scene can drop the client.
Func Leveler_WaitIceCliffIntro($a_b_JustEntered)
	Local $l_i_Limit = 12000
	If $a_b_JustEntered Then $l_i_Limit = 45000
	Local $l_h_Timer = TimerInit()
	Local $l_b_SawScene = False
	Local $l_h_Clear = 0
	Out("[Step] Waiting for the Ice Cliff Chasms introduction")
	While TimerDiff($l_h_Timer) < $l_i_Limit
		If $g_b_LevelerPaused Then Return False
		If Leveler_ClientDisconnected() Then Return False
		If Leveler_IsWiped() Then Return False
		If Leveler_SkipCinematic() Then
			$l_b_SawScene = True
			$l_h_Clear = 0
			Sleep(250)
			ContinueLoop
		EndIf
		Local $l_b_SceneNpc = Leveler_AgentNamePresent("Olaf Olafson") Or Leveler_AgentNamePresent("Sif Shadowhunter")
		If $l_b_SceneNpc Then $l_b_SawScene = True
		Local $l_i_Jora = Leveler_GetJora()
		If $l_i_Jora <> 0 And Not $l_b_SceneNpc Then
			If $l_h_Clear = 0 Then $l_h_Clear = TimerInit()
			Local $l_i_Need = 2500
			If $a_b_JustEntered And Not $l_b_SawScene Then $l_i_Need = 20000
			If TimerDiff($l_h_Clear) >= $l_i_Need Then Return True
		Else
			$l_h_Clear = 0
		EndIf
		Sleep(250)
	WEnd
	If Leveler_GetJora() = 0 Then
		Out("[Step] Jora is not in Ice Cliff Chasms after the introduction wait")
		Return False
	EndIf
	Out("[Step] Ice Cliff introduction wait ended. Talking to Jora.")
	Return True
EndFunc

; Send Against the Destroyers dialog 0x839104 once or twice. Extra copies can error 007.
Func Leveler_TalkJoraAgainstDestroyers()
	If Leveler_JoraSpeakDone() Then
		Out("[Step] Jora has already been spoken to for Against the Destroyers")
		Return True
	EndIf
	Local $l_h_Quest = TimerInit()
	While Not Leveler_HasQuest($QUEST_AGAINST_DESTROYERS) And TimerDiff($l_h_Quest) < 10000
		If $g_b_LevelerPaused Or Leveler_ClientDisconnected() Then Return False
		Sleep(250)
	WEnd
	; Do not set the quest active or request its info until it is in the log.
	If Leveler_HasQuest($QUEST_AGAINST_DESTROYERS) Then
		Ui_ActiveQuest($QUEST_AGAINST_DESTROYERS)
		Quest_RequestInfos($QUEST_AGAINST_DESTROYERS)
		Sleep(400)
	EndIf
	If Leveler_JoraSpeakDone() Then
		Out("[Step] Jora has already been spoken to for Against the Destroyers")
		Return True
	EndIf

	Local $l_i_Sent = 0
	Local $l_h_Talk = TimerInit()
	While $l_i_Sent < 2 And TimerDiff($l_h_Talk) < 30000
		If $g_b_LevelerPaused Or Leveler_ClientDisconnected() Or Leveler_IsWiped() Then Return False
		If Leveler_SkipCinematic() Then
			Sleep(250)
			ContinueLoop
		EndIf
		Local $l_i_Jora = Leveler_GetJora()
		If $l_i_Jora = 0 Then
			Leveler_MoveTo($JORA_DESTROYERS_X, $JORA_DESTROYERS_Y, True)
			$l_i_Jora = Leveler_GetJora()
		EndIf
		If $l_i_Jora = 0 Then
			Out("[Step] Jora not found for Against the Destroyers")
			Sleep(500)
			ContinueLoop
		EndIf
		Local $l_f_X = Agent_GetAgentInfo($l_i_Jora, "X")
		Local $l_f_Y = Agent_GetAgentInfo($l_i_Jora, "Y")
		If Agent_GetDistance($l_i_Jora) >= $LEVELER_ARRIVE_RANGE Then Leveler_MoveTo($l_f_X, $l_f_Y, True)
		If Map_GetMapID() <> $MAP_ICE_CLIFF Then Return Leveler_IsEotnMap()
		$l_i_Jora = Leveler_GetJora()
		If $l_i_Jora = 0 Then ContinueLoop
		Local $l_i_Id = Number(Agent_GetAgentInfo($l_i_Jora, "ID"))
		If $l_i_Id = 0 Then $l_i_Id = Number($l_i_Jora)
		Agent_ChangeTarget($l_i_Id)
		Sleep(150)
		Agent_GoNPC($l_i_Id)
		Local $l_h_Reach = TimerInit()
		While TimerDiff($l_h_Reach) < 8000
			If Agent_GetDistance($l_i_Jora) < $LEVELER_ARRIVE_RANGE Then ExitLoop
			Map_MoveLayer(Agent_GetAgentInfo($l_i_Jora, "X"), Agent_GetAgentInfo($l_i_Jora, "Y"), Agent_GetAgentInfo(-2, "Plane"))
			Sleep(250)
		WEnd
		If Agent_GetDistance($l_i_Jora) >= $LEVELER_ARRIVE_RANGE Then
			Out("[Step] Could not reach Jora")
			ContinueLoop
		EndIf
		If Leveler_SkipCinematic() Then ContinueLoop
		Sleep(500)
		Out("[Step] Jora dialog 0x" & Hex($DIALOG_DESTROYERS_STEP1, 6))
		Ui_Dialog($DIALOG_DESTROYERS_STEP1)
		$l_i_Sent += 1
		Sleep(800)
		If Leveler_HasQuest($QUEST_AGAINST_DESTROYERS) Then Quest_RequestInfos($QUEST_AGAINST_DESTROYERS)
		Local $l_h_Done = TimerInit()
		While TimerDiff($l_h_Done) < 4000
			Local $l_i_After = Leveler_GetJora()
			Local $l_b_MarkerGone = $l_i_After <> 0 And Not Agent_GetAgentInfo($l_i_After, "HasQuest")
			If Leveler_JoraSpeakDone() Or ($l_b_MarkerGone And Not Leveler_JoraMarkerStillHere()) Then
				Out("[Step] Spoke with Jora for Against the Destroyers")
				Return True
			EndIf
			Sleep(250)
		WEnd
	WEnd
	If Leveler_JoraSpeakDone() Then Return True
	Out("[Step] Jora did not take the Against the Destroyers dialog")
	Return False
EndFunc

; Jora is in Ice Cliff Chasms at 2825, -481. Tracking the Nornbear is 0x832801.
Func Leveler_ExitEotnToIceCliff()
	If Map_GetMapID() = $MAP_ICE_CLIFF Then Return True
	If Map_GetMapID() = $MAP_HOM Then
		If Not Leveler_Travel($MAP_EOTN) Then Return False
	EndIf
	If Not Leveler_IsEotnMap() Then
		If Not Leveler_Travel($MAP_EOTN) Then Return False
	EndIf
	Out("[Step] Leaving Eye of the North for Ice Cliff Chasms")
	Local $l_ai_Hench[3] = [4, 5, 6]
	Leveler_PrepareHeroTeam($l_ai_Hench)
	; Walk the recorded exit. The last hops cross the Ice Cliff portal at 787, 1053.
	If Not Leveler_WalkRouteTo($g_af_EotnIceRoute, 1522, 464, False, "Eye of the North road") Then
		If Map_GetMapID() <> $MAP_ICE_CLIFF Then Return False
	EndIf
	If Not Leveler_WaitForMap($MAP_ICE_CLIFF, 30000) Then Return False
	Return Map_GetMapID() = $MAP_ICE_CLIFF
EndFunc

; Reach Ice Cliff Chasms and take Tracking the Nornbear from Jora.
Func Leveler_TalkJoraOnIceCliff()
	If Leveler_HasNornbearTracking() Then
		Out("[Step] Tracking the Nornbear is already handled")
		Return True
	EndIf
	If Map_GetMapID() <> $MAP_ICE_CLIFF Then
		If Not Leveler_ExitEotnToIceCliff() Then Return False
	EndIf
	If Map_GetMapID() <> $MAP_ICE_CLIFF Then
		Out("[Step] Failed to reach Ice Cliff Chasms for Jora")
		Return False
	EndIf

	Out("[Step] Talking to Jora in Ice Cliff Chasms. Sending 0x832801.")
	Leveler_MoveTo($JORA_ICE_CLIFF_X, $JORA_ICE_CLIFF_Y, True)
	Local $l_i_Jora = Leveler_GetJora()
	Local $l_f_X = $JORA_ICE_CLIFF_X
	Local $l_f_Y = $JORA_ICE_CLIFF_Y
	If $l_i_Jora <> 0 Then
		$l_f_X = Agent_GetAgentInfo($l_i_Jora, "X")
		$l_f_Y = Agent_GetAgentInfo($l_i_Jora, "Y")
		Out("[Step] Jora at " & Round($l_f_X) & ", " & Round($l_f_Y))
	EndIf
	If Not Leveler_TalkHomHero($MODEL_JORA, $l_f_X, $l_f_Y, $DIALOG_NORNBEAR_ACCEPT, "Jora") Then
		If Not Leveler_TalkHomHero($MODEL_JORA_ALT, $l_f_X, $l_f_Y, $DIALOG_NORNBEAR_ACCEPT, "Jora") Then
			$l_i_Jora = Leveler_GetJora()
			If $l_i_Jora = 0 Or Not Leveler_TalkAndDialog($l_i_Jora, $DIALOG_NORNBEAR_ACCEPT) Then
				Out("[Step] Failed to take Tracking the Nornbear from Jora")
				Return False
			EndIf
		EndIf
	EndIf
	Ui_Dialog($DIALOG_NORNBEAR_ACCEPT)
	Sleep(800)
	If Not Leveler_HasNornbearTracking() Then
		Out("[Step] Tracking the Nornbear is not in the log after talking to Jora")
		Return False
	EndIf
	Out("[Step] Tracking the Nornbear accepted from Jora")
	Return True
EndFunc
#EndRegion Eye Of The North

#Region Agents
; NPC lookup, talk, Lost Treasure follow, gadgets, loot.

; Target the living NPC, walk into talk range, then send the dialog.
Func Leveler_TalkAndDialog($a_i_Npc, $a_i_Dialog)
	If $a_i_Npc = 0 Then Return False
	Agent_ChangeTarget($a_i_Npc)
	Sleep(150)
	Agent_GoNPC($a_i_Npc)

	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < 5000
		If Agent_GetDistance($a_i_Npc) < $LEVELER_ARRIVE_RANGE Then ExitLoop
		Sleep(100)
	WEnd
	If Agent_GetDistance($a_i_Npc) >= $LEVELER_ARRIVE_RANGE Then
		Out("[Move] Could not reach NPC model " & Agent_GetAgentInfo($a_i_Npc, "PlayerNumber"))
		Return False
	EndIf

	Sleep(500)
	Ui_Dialog($a_i_Dialog)
	Sleep(600)
	Return True
EndFunc

#EndRegion Agents

#Region Travel
; Map_TravelTo, step outposts, and portal exits.

; Walk to a portal coordinate and wait for the destination map.
Func Leveler_MoveAndExit($a_f_X, $a_f_Y, $a_i_MapID, $a_b_Combat = False)
	Local $l_i_StartMap = Map_GetMapID()
	Local $l_b_EotnDest = Leveler_IsEotnMap($a_i_MapID)
	If $l_b_EotnDest And Leveler_IsEotnMap($l_i_StartMap) Then Return True
	If $l_i_StartMap = $a_i_MapID Then Return True

	Out("[Move] Exit to map " & $a_i_MapID & " via " & Round($a_f_X) & ", " & Round($a_f_Y))
	Leveler_RememberLivePosition()
	If Not Leveler_MoveTo($a_f_X, $a_f_Y, $a_b_Combat) Then
		If ($l_b_EotnDest And Leveler_IsEotnMap()) Or Map_GetMapID() = $a_i_MapID Then Return Leveler_WaitUntilMapReady()
		Out("[Move] Did not reach the portal at " & Round($a_f_X) & ", " & Round($a_f_Y))
	EndIf
	If ($l_b_EotnDest And Leveler_IsEotnMap()) Or Map_GetMapID() = $a_i_MapID Then Return Leveler_WaitUntilMapReady()

	; Step past the portal on the plane we are already on. Stopping on the coordinate
	; is what turns the character around at a bridge exit.
	Local $i
	Local $l_f_DirX = 0
	Local $l_f_DirY = 0
	For $i = 1 To 12
		If Map_GetMapID() <> $l_i_StartMap Then ExitLoop
		Leveler_RememberLivePosition()
		Local $l_f_MyX = Agent_GetAgentInfo(-2, "X")
		Local $l_f_MyY = Agent_GetAgentInfo(-2, "Y")
		Local $l_f_Dx = $a_f_X - $l_f_MyX
		Local $l_f_Dy = $a_f_Y - $l_f_MyY
		Local $l_f_Len = Sqrt($l_f_Dx ^ 2 + $l_f_Dy ^ 2)
		If $l_f_Len > 80 Then
			$l_f_DirX = $l_f_Dx / $l_f_Len
			$l_f_DirY = $l_f_Dy / $l_f_Len
		EndIf
		If $l_f_DirX = 0 And $l_f_DirY = 0 Then
			Map_MoveLayer($a_f_X, $a_f_Y, Agent_GetAgentInfo(-2, "Plane"))
		Else
			Map_MoveLayer($a_f_X + $l_f_DirX * 300, $a_f_Y + $l_f_DirY * 300, Agent_GetAgentInfo(-2, "Plane"))
		EndIf
		Sleep(400)
	Next
	If ($l_b_EotnDest And Leveler_IsEotnMap()) Or Map_GetMapID() = $a_i_MapID Then Return Leveler_WaitUntilMapReady()
	If $l_b_EotnDest Then Return Leveler_WaitForEotn()
	If Not Map_WaitMapLoading($a_i_MapID) Then
		Out("[Move] Timed out waiting for map " & $a_i_MapID & " (still " & Map_GetMapID() & ")")
		Return False
	EndIf
	Return Leveler_WaitUntilMapReady()
EndFunc

; Pathfinder to a portal, then walk through it.
Func Leveler_PathToExit($a_f_X, $a_f_Y, $a_i_MapID, $a_b_Combat = False)
	; The walk up to the portal can already have gone through it.
	If Map_GetInstanceInfo("IsLoading") And Not Leveler_WaitUntilMapReady() Then Return False
	If Map_GetMapID() = $a_i_MapID Then Return Leveler_WaitUntilMapReady()
	Out("[Path] Pathfinder to portal " & Round($a_f_X) & ", " & Round($a_f_Y) & " → map " & $a_i_MapID)
	Leveler_RememberLivePosition()
	If Not Leveler_WaitForLivePosition() Then Return False
	If Map_GetMapID() = $a_i_MapID Then Return Leveler_WaitUntilMapReady()
	If Not Leveler_MoveTo($a_f_X, $a_f_Y, $a_b_Combat) Then
		If Map_GetMapID() = $a_i_MapID Then Return Leveler_WaitUntilMapReady()
		Out("[Path] Pathfinder did not reach the portal. Walking the last stretch.")
	EndIf
	If Map_GetMapID() = $a_i_MapID Then Return Leveler_WaitUntilMapReady()
	If Not Leveler_MoveAndExit($a_f_X, $a_f_Y, $a_i_MapID, $a_b_Combat) Then
		Out("[Path] Did not load map " & $a_i_MapID & " (now " & Map_GetMapID() & ")")
		Return False
	EndIf
	Return Leveler_WaitUntilMapReady()
EndFunc

; Marketplace → Wajjun Bazaar portal (same coords as the Python leveler).
Func Leveler_GoToWajjun()
	If Map_GetMapID() = $MAP_WAJJUN Then Return True
	If Not Leveler_Travel($MAP_MARKETPLACE) Then Return False
	If Not Leveler_WaitUntilMapReady() Then Return False
	Leveler_PrepareForBattle()
	If Not Leveler_WaitUntilMapReady() Then Return False
	Out("[Step] Exiting The Marketplace to Wajjun Bazaar")
	If Not Leveler_PathToExit(11430.00, 15200.00, $MAP_WAJJUN, False) Then Return False
	Return True
EndFunc

; Walk the Lost Treasure entrance portal back to Ran Musu. Used when a completed
; Lost Treasure restart dumped the character in Cho explorable with Tengu still open.
Func Leveler_LeaveChoExplorableToRanMusu()
	If Map_GetMapID() = $MAP_RAN_MUSU Then Return True
	If Map_GetMapID() <> $MAP_CHO_EXPLORABLE Then Return True
	If Not Leveler_WaitUntilMapReady() Then Return False
	Out("[Recover] Pathing Lost Treasure exit to Ran Musu Gardens")
	If Not Leveler_EquipTrainerSkills(False) Then Return False
	Sleep(1500)
	If Not Leveler_CacheUtilityAIForMap($MAP_CHO_EXPLORABLE) Then Return False
	If Not Leveler_MoveTo(-17979.38, -493.08, True) Then
		If Map_GetMapID() <> $MAP_CHO_EXPLORABLE Then Return Map_GetMapID() = $MAP_RAN_MUSU
		Out("[Recover] Could not reach the Cho explorable portal")
		Return False
	EndIf
	If Not Leveler_MoveAndExit(-17979.38, -493.08, $MAP_RAN_MUSU, True) Then Return False
	Return Leveler_WaitUntilMapReady()
EndFunc

; $a_b_Rezone True = leave and re-enter the outpost so we spawn at the portal
; instead of pathing across town from the last NPC (bag merchant, crafter, ...).
Func Leveler_Travel($a_i_MapID, $a_b_Rezone = False)
	Local $l_b_EotnDest = Leveler_IsEotnMap($a_i_MapID)
	Local $l_b_LaDest = Leveler_IsLionsArchMap($a_i_MapID)
	Local $l_b_KamadanDest = Leveler_IsKamadanMap($a_i_MapID)
	If $l_b_EotnDest Then $a_i_MapID = Leveler_EotnMapId()
	If $l_b_LaDest Then $a_i_MapID = Leveler_LionsArchMapId()
	If $l_b_KamadanDest Then $a_i_MapID = Leveler_KamadanMapId()
	Local $l_i_FromMap = Map_GetMapID()
	Local $l_f_FromX = Agent_GetAgentInfo(-2, "X")
	Local $l_f_FromY = Agent_GetAgentInfo(-2, "Y")
	If (($l_b_EotnDest And Leveler_IsEotnMap()) Or ($l_b_LaDest And Leveler_IsLionsArchMap()) Or ($l_b_KamadanDest And Leveler_IsKamadanMap()) Or Map_GetMapID() = $a_i_MapID) And Leveler_IsOutpost() Then
		If Not $a_b_Rezone Then
			If Map_GetMapID() = $MAP_SEITUNG Then Return Leveler_LeaveSeitungSpawn()
			Return True
		EndIf
		Out("[Move] Rezoning map " & $a_i_MapID & " to reset position")
		If Map_RndTravel($a_i_MapID, True, True) Then
			; District travel keeps the same map id. The next walk must not use the position from before the swap.
			; Gunnar's Hold paths built from that position pass through the Norrhart portal.
			If Not Leveler_WaitUntilMapReady() Then Return False
			If Not Leveler_WaitPositionLeft($l_f_FromX, $l_f_FromY) Then
				Local $l_f_NowX = Agent_GetAgentInfo(-2, "X")
				Local $l_f_NowY = Agent_GetAgentInfo(-2, "Y")
				If Not Leveler_ClientIsReady() Or Leveler_PositionIsBlank($l_f_NowX, $l_f_NowY) Then Return False
				If Abs($l_f_NowX - $l_f_FromX) <= 80 And Abs($l_f_NowY - $l_f_FromY) <= 80 Then Return False
			EndIf
			$g_b_LevelerHaveLivePos = False
			Leveler_RememberLivePosition()
			If Map_GetMapID() = $MAP_SEITUNG And Leveler_IsOutpost() Then Return Leveler_LeaveSeitungSpawn()
			Return True
		EndIf
		Out("[Move] Rezone failed; walking from the current position")
		If Map_GetMapID() = $MAP_SEITUNG And Leveler_IsOutpost() Then Return Leveler_LeaveSeitungSpawn()
		Return True
	EndIf
	If Leveler_InFightInstance() Then
		Out("[Move] Leaving explorable map " & Map_GetMapID() & " to travel to " & $a_i_MapID)
		If Map_TravelTo($a_i_MapID) Then
			If Not Leveler_WaitUntilMapReady() Then Return False
			If ($l_b_EotnDest And Leveler_IsEotnMap()) Or ($l_b_LaDest And Leveler_IsLionsArchMap()) Or ($l_b_KamadanDest And Leveler_IsKamadanMap()) Or Map_GetMapID() = $a_i_MapID Then Return Leveler_WaitTravelPosition($l_i_FromMap, $l_f_FromX, $l_f_FromY)
		EndIf
		If $l_b_EotnDest And $a_i_MapID = $MAP_EOTN_EVENT And Map_TravelTo($MAP_EOTN) Then
			If Not Leveler_WaitUntilMapReady() Then Return False
			If Leveler_IsEotnMap() Then Return Leveler_WaitTravelPosition($l_i_FromMap, $l_f_FromX, $l_f_FromY)
		ElseIf $l_b_EotnDest And $a_i_MapID = $MAP_EOTN And Map_TravelTo($MAP_EOTN_EVENT) Then
			If Not Leveler_WaitUntilMapReady() Then Return False
			If Leveler_IsEotnMap() Then Return Leveler_WaitTravelPosition($l_i_FromMap, $l_f_FromX, $l_f_FromY)
		ElseIf $l_b_LaDest And $a_i_MapID = $MAP_LIONS_ARCH_WINTERSDAY And Map_TravelTo($MAP_LIONS_ARCH) Then
			If Not Leveler_WaitUntilMapReady() Then Return False
			If Leveler_IsLionsArchMap() Then Return Leveler_WaitTravelPosition($l_i_FromMap, $l_f_FromX, $l_f_FromY)
		ElseIf $l_b_LaDest And $a_i_MapID = $MAP_LIONS_ARCH And Map_TravelTo($MAP_LIONS_ARCH_WINTERSDAY) Then
			If Not Leveler_WaitUntilMapReady() Then Return False
			If Leveler_IsLionsArchMap() Then Return Leveler_WaitTravelPosition($l_i_FromMap, $l_f_FromX, $l_f_FromY)
		ElseIf $l_b_KamadanDest And $a_i_MapID = $MAP_KAMADAN_WINTERSDAY And Map_TravelTo($MAP_KAMADAN) Then
			If Not Leveler_WaitUntilMapReady() Then Return False
			If Leveler_IsKamadanMap() Then Return Leveler_WaitTravelPosition($l_i_FromMap, $l_f_FromX, $l_f_FromY)
		ElseIf $l_b_KamadanDest And $a_i_MapID = $MAP_KAMADAN And Map_TravelTo($MAP_KAMADAN_WINTERSDAY) Then
			If Not Leveler_WaitUntilMapReady() Then Return False
			If Leveler_IsKamadanMap() Then Return Leveler_WaitTravelPosition($l_i_FromMap, $l_f_FromX, $l_f_FromY)
		EndIf
		Chat_SendChat("resign", "/")
		Sleep(1200)
		If Party_GetPartyContextInfo("IsDefeated") Then Map_ReturnToOutpost(False)
		Map_WaitMapLoading()
		Sleep(800)
		If Not Leveler_WaitUntilMapReady() Then Return False
	EndIf
	Leveler_RememberLivePosition()
	Out("[Move] Travel to map " & $a_i_MapID)
	If Not Map_TravelTo($a_i_MapID) Then
		If $l_b_EotnDest And $a_i_MapID = $MAP_EOTN_EVENT Then
			Out("[Move] Eye of the North event map " & $MAP_EOTN_EVENT & " did not accept travel. Trying map " & $MAP_EOTN & ".")
			$a_i_MapID = $MAP_EOTN
			If Not Map_TravelTo($a_i_MapID) Then Return False
		ElseIf $l_b_EotnDest And $a_i_MapID = $MAP_EOTN Then
			Out("[Move] Eye of the North map " & $MAP_EOTN & " did not accept travel. Trying event map " & $MAP_EOTN_EVENT & ".")
			$a_i_MapID = $MAP_EOTN_EVENT
			If Not Map_TravelTo($a_i_MapID) Then Return False
		ElseIf $l_b_LaDest And $a_i_MapID = $MAP_LIONS_ARCH_WINTERSDAY Then
			Out("[Move] Lion's Arch Wintersday map " & $MAP_LIONS_ARCH_WINTERSDAY & " did not accept travel. Trying map " & $MAP_LIONS_ARCH & ".")
			$a_i_MapID = $MAP_LIONS_ARCH
			If Not Map_TravelTo($a_i_MapID) Then Return False
		ElseIf $l_b_LaDest And $a_i_MapID = $MAP_LIONS_ARCH Then
			Out("[Move] Lion's Arch map " & $MAP_LIONS_ARCH & " did not accept travel. Trying Wintersday map " & $MAP_LIONS_ARCH_WINTERSDAY & ".")
			$a_i_MapID = $MAP_LIONS_ARCH_WINTERSDAY
			If Not Map_TravelTo($a_i_MapID) Then Return False
		ElseIf $l_b_KamadanDest And $a_i_MapID = $MAP_KAMADAN_WINTERSDAY Then
			Out("[Move] Kamadan Wintersday map " & $MAP_KAMADAN_WINTERSDAY & " did not accept travel. Trying map " & $MAP_KAMADAN & ".")
			$a_i_MapID = $MAP_KAMADAN
			If Not Map_TravelTo($a_i_MapID) Then Return False
		ElseIf $l_b_KamadanDest And $a_i_MapID = $MAP_KAMADAN Then
			Out("[Move] Kamadan map " & $MAP_KAMADAN & " did not accept travel. Trying Wintersday map " & $MAP_KAMADAN_WINTERSDAY & ".")
			$a_i_MapID = $MAP_KAMADAN_WINTERSDAY
			If Not Map_TravelTo($a_i_MapID) Then Return False
		Else
			Return False
		EndIf
	EndIf
	If Not Leveler_WaitUntilMapReady() Then Return False
	If Not Leveler_WaitTravelPosition($l_i_FromMap, $l_f_FromX, $l_f_FromY) Then Return False
	If $l_b_EotnDest Then Return Leveler_IsEotnMap()
	If $l_b_LaDest Then Return Leveler_IsLionsArchMap()
	If $l_b_KamadanDest Then Return Leveler_IsKamadanMap()
	If Map_GetMapID() = $MAP_SEITUNG And Leveler_IsOutpost() Then
		If Not Leveler_LeaveSeitungSpawn() Then Return False
	EndIf
	Return Map_GetMapID() = $a_i_MapID
EndFunc

; True when both coordinates are still the loading placeholder.
Func Leveler_PositionIsBlank($a_f_X, $a_f_Y)
	Return Abs($a_f_X) < 5 And Abs($a_f_Y) < 5
EndFunc

; Save XY only while it still belongs to the instance we last accepted.
; After a portal the map id or instance changes first, and the old XY must stay frozen until the new one arrives.
; Cho and Zen can keep the outpost map id, so the fight instance is part of that check.
Func Leveler_RememberLivePosition()
	Leveler_NoteWalkInstance()
	If Not Leveler_ClientIsReady() Then Return
	Local $l_i_Map = Map_GetMapID()
	Local $l_b_Fight = Leveler_InFightInstance()
	Local $l_f_X = Agent_GetAgentInfo(-2, "X")
	Local $l_f_Y = Agent_GetAgentInfo(-2, "Y")
	If Leveler_PositionIsBlank($l_f_X, $l_f_Y) Then Return
	If $g_b_LevelerHaveLivePos And ($l_i_Map <> $g_i_LevelerLiveMap Or $l_b_Fight <> $g_b_LevelerLiveFight) Then Return
	$g_i_LevelerLiveMap = $l_i_Map
	$g_b_LevelerLiveFight = $l_b_Fight
	$g_f_LevelerLiveX = $l_f_X
	$g_f_LevelerLiveY = $l_f_Y
	$g_b_LevelerHaveLivePos = True
EndFunc

; True once XY has left the previous instance position and settled.
Func Leveler_WaitPositionLeft($a_f_X, $a_f_Y, $a_i_Timeout = 12000)
	Local $l_h_Timer = TimerInit()
	Local $l_b_Moved = False
	Local $l_f_StableX = 0
	Local $l_f_StableY = 0
	Local $l_h_Stable = TimerInit()
	While TimerDiff($l_h_Timer) < $a_i_Timeout
		If $g_b_LevelerPaused Then Return False
		If Leveler_ClientIsReady() Then
			Local $l_f_X = Agent_GetAgentInfo(-2, "X")
			Local $l_f_Y = Agent_GetAgentInfo(-2, "Y")
			Local $l_b_LeftOld = Abs($l_f_X - $a_f_X) > 80 Or Abs($l_f_Y - $a_f_Y) > 80
			If $l_b_LeftOld And Not Leveler_PositionIsBlank($l_f_X, $l_f_Y) Then
				If Not $l_b_Moved Or Abs($l_f_X - $l_f_StableX) > 40 Or Abs($l_f_Y - $l_f_StableY) > 40 Then
					$l_b_Moved = True
					$l_f_StableX = $l_f_X
					$l_f_StableY = $l_f_Y
					$l_h_Stable = TimerInit()
				ElseIf TimerDiff($l_h_Stable) >= 1000 Then
					Return True
				EndIf
			EndIf
		EndIf
		Sleep(100)
	WEnd
	Out("[Move] Position stayed at " & Round($a_f_X) & ", " & Round($a_f_Y) & " after the instance changed")
	Return False
EndFunc

; Wait until XY is a real, steady position. Used after a death return, when the map id can
; already be Gunnar's Hold while the previous path is still the one to stop.
Func Leveler_WaitStablePosition($a_i_Timeout = 12000)
	Local $l_h_Timer = TimerInit()
	Local $l_b_Have = False
	Local $l_f_StableX = 0
	Local $l_f_StableY = 0
	Local $l_h_Stable = TimerInit()
	While TimerDiff($l_h_Timer) < $a_i_Timeout
		If $g_b_LevelerPaused Then Return False
		If Leveler_ClientIsReady() And Not Map_GetInstanceInfo("IsLoading") Then
			Local $l_f_X = Agent_GetAgentInfo(-2, "X")
			Local $l_f_Y = Agent_GetAgentInfo(-2, "Y")
			If Not Leveler_PositionIsBlank($l_f_X, $l_f_Y) Then
				If Not $l_b_Have Or Abs($l_f_X - $l_f_StableX) > 40 Or Abs($l_f_Y - $l_f_StableY) > 40 Then
					$l_b_Have = True
					$l_f_StableX = $l_f_X
					$l_f_StableY = $l_f_Y
					$l_h_Stable = TimerInit()
				ElseIf TimerDiff($l_h_Stable) >= 1000 Then
					$g_b_LevelerHaveLivePos = False
					Leveler_RememberLivePosition()
					Return $g_b_LevelerHaveLivePos
				EndIf
			EndIf
		EndIf
		Sleep(100)
	WEnd
	Out("[Move] Position did not settle after returning to the outpost")
	Return False
EndFunc

; True once the character XY is the current instance's position, not the one just left.
; Pathfinder and route picks read that XY, so every walk waits here after a zone.
Func Leveler_WaitForLivePosition($a_i_Timeout = 12000)
	If Map_GetInstanceInfo("IsLoading") Or Not Leveler_ClientIsReady() Then Return False
	If Not $g_b_LevelerHaveLivePos Then
		Leveler_RememberLivePosition()
		Return $g_b_LevelerHaveLivePos
	EndIf
	If Map_GetMapID() = $g_i_LevelerLiveMap And Leveler_InFightInstance() = $g_b_LevelerLiveFight Then
		Leveler_RememberLivePosition()
		Return True
	EndIf
	Out("[Move] Waiting for position on map " & Map_GetMapID() & " after leaving map " & $g_i_LevelerLiveMap)
	If Map_GetMapID() <> $g_i_LevelerLiveMap Then
		If Not Leveler_WaitTravelPosition($g_i_LevelerLiveMap, $g_f_LevelerLiveX, $g_f_LevelerLiveY, $a_i_Timeout) Then Return False
	Else
		If Not Leveler_WaitPositionLeft($g_f_LevelerLiveX, $g_f_LevelerLiveY, $a_i_Timeout) Then Return False
	EndIf
	$g_b_LevelerHaveLivePos = False
	Leveler_RememberLivePosition()
	Return $g_b_LevelerHaveLivePos
EndFunc

; Map travel can report the new map while the player XY is still the previous map's position,
; or briefly 0, 0. A walk started then follows a path for the wrong place. Gunnar's Hold
; paths from those coordinates pass through the Norrhart portal.
Func Leveler_WaitTravelPosition($a_i_FromMap, $a_f_X, $a_f_Y, $a_i_Timeout = 12000)
	If Map_GetMapID() = $a_i_FromMap Then Return True
	Local $l_h_Timer = TimerInit()
	Local $l_b_Moved = False
	Local $l_f_StableX = 0
	Local $l_f_StableY = 0
	Local $l_h_Stable = TimerInit()
	While TimerDiff($l_h_Timer) < $a_i_Timeout
		If $g_b_LevelerPaused Then Return False
		If Leveler_ClientIsReady() And Map_GetMapID() <> $a_i_FromMap Then
			Local $l_f_X = Agent_GetAgentInfo(-2, "X")
			Local $l_f_Y = Agent_GetAgentInfo(-2, "Y")
			Local $l_b_LeftOld = Abs($l_f_X - $a_f_X) > 80 Or Abs($l_f_Y - $a_f_Y) > 80
			If $l_b_LeftOld And Not Leveler_PositionIsBlank($l_f_X, $l_f_Y) Then
				If Not $l_b_Moved Or Abs($l_f_X - $l_f_StableX) > 40 Or Abs($l_f_Y - $l_f_StableY) > 40 Then
					$l_b_Moved = True
					$l_f_StableX = $l_f_X
					$l_f_StableY = $l_f_Y
					$l_h_Stable = TimerInit()
				ElseIf TimerDiff($l_h_Stable) >= 1000 Then
					Return True
				EndIf
			EndIf
		EndIf
		Sleep(100)
	WEnd
	Out("[Move] Position stayed at " & Round($a_f_X) & ", " & Round($a_f_Y) & " after leaving map " & $a_i_FromMap)
	Return False
EndFunc

; Destination outpost for the step. Prefer an unlocked town over walking there.
Func Leveler_StepOutpost($a_i_Step)
	Switch $a_i_Step
		Case $LEVELER_STEP_PARTY, $LEVELER_STEP_SECONDARY, $LEVELER_STEP_XUNLAI, $LEVELER_STEP_WEAPON, $LEVELER_STEP_ARMOR, $LEVELER_STEP_DESTROY, $LEVELER_STEP_BAGS, $LEVELER_STEP_SKILLS, $LEVELER_STEP_SKILLS2, $LEVELER_STEP_THREAT, $LEVELER_STEP_ROAD
			Return $MAP_SHING_JEA
		Case $LEVELER_STEP_TO_CHO
			; Cho unlocks on the first visit. Until Kayao can take the reward, stay on the Sunqua walk and speak to Master Togo.
			If Leveler_FormalIntroductionTurnedIn() Or Leveler_QuestReadyForReward($QUEST_FORMAL_INTRO) Then
				If Map_IsMapUnlocked($MAP_CHO_OUTPOST) Then Return $MAP_CHO_OUTPOST
			EndIf
			Return $MAP_SHING_JEA
		Case $LEVELER_STEP_CHO_MISSION
			If Map_IsMapUnlocked($MAP_CHO_OUTPOST) Then Return $MAP_CHO_OUTPOST
			Return $MAP_CHO_OUTPOST
		Case $LEVELER_STEP_ATTR_1, $LEVELER_STEP_TENGU
			Return $MAP_RAN_MUSU
		Case $LEVELER_STEP_SEITUNG, $LEVELER_STEP_DESTROY_MON, $LEVELER_STEP_ATTR_2
			Return $MAP_SEITUNG
		Case $LEVELER_STEP_TO_ZEN
			If Map_IsMapUnlocked($MAP_ZEN_OP) Then Return $MAP_ZEN_OP
			Return $MAP_SEITUNG
		Case $LEVELER_STEP_ZEN_MISSION
			Return $MAP_ZEN_OP
		Case $LEVELER_STEP_TO_MARKET
			If Map_IsMapUnlocked($MAP_MARKETPLACE) Then Return $MAP_MARKETPLACE
			If Map_GetMapID() = $MAP_SEITUNG And Map_GetInstanceInfo("IsOutpost") Then Return $MAP_SEITUNG
			If Map_GetMapID() = $MAP_KAINENG_DOCKS Then Return $MAP_KAINENG_DOCKS
			Return $MAP_ZEN_OP
		Case $LEVELER_STEP_BURDEN
			If Map_IsMapUnlocked($MAP_MARKETPLACE) Then Return $MAP_MARKETPLACE
			If Map_IsMapUnlocked($MAP_KAINENG) Then Return $MAP_KAINENG
			Return $MAP_SEITUNG
		Case $LEVELER_STEP_TO_KC
			If Map_IsMapUnlocked($MAP_KAINENG) Then Return $MAP_KAINENG
			Return $MAP_MARKETPLACE
		Case $LEVELER_STEP_MAX_ARMOR, $LEVELER_STEP_DESTROY_SEITUNG, $LEVELER_STEP_CURE, $LEVELER_STEP_UNLOCK_MOX, $LEVELER_STEP_TO_BOREAL
			Return $MAP_KAINENG
		Case $LEVELER_STEP_TO_EOTN
			If Leveler_EotnUnlocked() Then Return Leveler_EotnMapId()
			Return $MAP_BOREAL
		Case $LEVELER_STEP_EOTN_POOL, $LEVELER_STEP_TO_GUNNAR
			Return Leveler_EotnMapId()
		Case $LEVELER_STEP_KILROY, $LEVELER_STEP_FARM_20
			Return $MAP_GUNNAR
		Case $LEVELER_STEP_TO_LA
			If Leveler_LionsArchUnlocked() Then Return Leveler_LionsArchMapId()
			Return $MAP_GUNNAR
		Case $LEVELER_STEP_TO_KAMADAN
			; Sunspears finishes at Sun Docks. After that, Kamadan is the outpost even if the unlock bit has not updated yet.
			If Leveler_KamadanUnlocked() Or Leveler_IsQuestDone($QUEST_SUNSPEARS_CANTHA) Or Map_GetMapID() = $MAP_SUN_DOCKS Or Leveler_IsKamadanMap() Then Return Leveler_KamadanMapId()
			Return Leveler_LionsArchMapId()
		Case $LEVELER_STEP_TO_DOCKS
			If Map_IsMapUnlocked($MAP_DOCKS) Then Return $MAP_DOCKS
			Return Leveler_KamadanMapId()
		Case $LEVELER_STEP_UNLOCK_OLIAS
			If Leveler_OliasReadyToTurnIn() Then Return Leveler_KamadanMapId()
			If Leveler_HasQuest($QUEST_OLIAS) Then Return Leveler_LionsArchMapId()
			Return $MAP_DOCKS
		Case $LEVELER_STEP_UNLOCK_PROFS
			Return $MAP_GTOB
	EndSwitch
	Return 0
EndFunc

; Stay only if already at the destination outpost or inside that step's instance.
; Approach towns (Sunqua, Jaya, ...) are not enough once the dest outpost is unlocked.
Func Leveler_StepAllowsMap($a_i_Step, $a_i_Map)
	Local $l_i_Outpost = Leveler_StepOutpost($a_i_Step)
	If $l_i_Outpost <> 0 And $a_i_Map = $l_i_Outpost Then Return True
	Switch $a_i_Step
		Case $LEVELER_STEP_OVERLOOK
			Return $a_i_Map = $MAP_MONASTERY_OVERLOOK Or $a_i_Map = 285 Or $a_i_Map = 416
		Case $LEVELER_STEP_PARTY
			Return $a_i_Map = $MAP_SUNQUA_VALE
		Case $LEVELER_STEP_SECONDARY
			Return $a_i_Map = $MAP_LINNOK
		Case $LEVELER_STEP_TO_CHO
			If Leveler_FormalIntroductionTurnedIn() Or Leveler_QuestReadyForReward($QUEST_FORMAL_INTRO) Then
				Return $a_i_Map = $MAP_CHO_OUTPOST Or $a_i_Map = $MAP_SUNQUA_VALE
			EndIf
			Return $a_i_Map = $MAP_SHING_JEA Or $a_i_Map = $MAP_SUNQUA_VALE Or $a_i_Map = $MAP_CHO_OUTPOST
		Case $LEVELER_STEP_CHO_MISSION
			Return $a_i_Map = $MAP_CHO_OUTPOST Or $a_i_Map = $MAP_CHO_MISSION Or $a_i_Map = $MAP_RAN_MUSU Or $a_i_Map = $MAP_SUNQUA_VALE Or $a_i_Map = $MAP_CHO_EXPLORABLE
		Case $LEVELER_STEP_ATTR_1
			Return $a_i_Map = $MAP_CHO_EXPLORABLE Or $a_i_Map = $MAP_KINYA
		Case $LEVELER_STEP_TENGU
			Return $a_i_Map = $MAP_KINYA Or $a_i_Map = $MAP_CHO_EXPLORABLE Or $a_i_Map = $MAP_RAN_MUSU
		Case $LEVELER_STEP_THREAT
			Return $a_i_Map = $MAP_KINYA Or $a_i_Map = $MAP_SUNQUA_VALE Or $a_i_Map = $MAP_TSUMEI Or $a_i_Map = $MAP_PANJIANG
		Case $LEVELER_STEP_ROAD
			Return $a_i_Map = $MAP_LINNOK Or $a_i_Map = $MAP_SAOSHANG Or $a_i_Map = $MAP_SEITUNG
		Case $LEVELER_STEP_SEITUNG
			Return $a_i_Map = $MAP_SHING_JEA Or $a_i_Map = $MAP_SEITUNG
		Case $LEVELER_STEP_TO_ZEN
			If Map_IsMapUnlocked($MAP_ZEN_OP) Then Return $a_i_Map = $MAP_ZEN_OP
			Return $a_i_Map = $MAP_SEITUNG Or $a_i_Map = $MAP_JAYA Or $a_i_Map = $MAP_HAIJU
		Case $LEVELER_STEP_ZEN_MISSION
			Return $a_i_Map = $MAP_ZEN_EXP Or $a_i_Map = $MAP_ZEN_OP Or $a_i_Map = $MAP_ZEN_MISSION Or $a_i_Map = $MAP_HAIJU
		Case $LEVELER_STEP_TO_MARKET
			If Map_IsMapUnlocked($MAP_MARKETPLACE) Then Return $a_i_Map = $MAP_MARKETPLACE
			Return $a_i_Map = $MAP_KAINENG_DOCKS
		Case $LEVELER_STEP_BURDEN
			; Kaineng Center is where the previous steps finish. Leave it and map-travel to The Marketplace.
			Return $a_i_Map = $MAP_WAJJUN Or $a_i_Map = $MAP_KAINENG_DOCKS Or $a_i_Map = $MAP_MARKETPLACE Or $a_i_Map = $MAP_SEITUNG
		Case $LEVELER_STEP_TO_KC
			If Map_IsMapUnlocked($MAP_KAINENG) Then Return $a_i_Map = $MAP_KAINENG
			Return $a_i_Map = $MAP_BUKDEK Or $a_i_Map = $MAP_WAJJUN Or $a_i_Map = $MAP_MARKETPLACE
		Case $LEVELER_STEP_CURE
			Return $a_i_Map = $MAP_WAJJUN Or $a_i_Map = $MAP_KAINENG_DOCKS Or $a_i_Map = $MAP_MARKETPLACE Or $a_i_Map = $MAP_KAINENG
		Case $LEVELER_STEP_UNLOCK_MOX, $LEVELER_STEP_TO_BOREAL
			Return $a_i_Map = $MAP_TUNNELS
		Case $LEVELER_STEP_TO_EOTN
			If Leveler_EotnUnlocked() Then Return Leveler_IsEotnMap($a_i_Map) Or $a_i_Map = $MAP_HOM
			Return $a_i_Map = $MAP_ICE_CLIFF
		Case $LEVELER_STEP_EOTN_POOL
			If Leveler_HomHeroesTalked() Then Return Leveler_IsEotnMap($a_i_Map) Or $a_i_Map = $MAP_ICE_CLIFF Or $a_i_Map = $MAP_NORRHART Or $a_i_Map = $MAP_GUNNAR
			Return $a_i_Map = $MAP_HOM
		Case $LEVELER_STEP_ATTR_2
			Return $a_i_Map = $MAP_ZEN_EXP
		Case $LEVELER_STEP_TO_GUNNAR
			Return $a_i_Map = $MAP_GUNNAR Or $a_i_Map = $MAP_ICE_CLIFF Or $a_i_Map = $MAP_NORRHART
		Case $LEVELER_STEP_KILROY
			Return $a_i_Map = $MAP_KILROY
		Case $LEVELER_STEP_FARM_20
			Return $a_i_Map = $MAP_GUNNAR Or $a_i_Map = $MAP_FRONIS
		Case $LEVELER_STEP_TO_LA
			If Leveler_LionsArchUnlocked() Then Return Leveler_IsLionsArchMap($a_i_Map)
			Return $a_i_Map = $MAP_BEJUNKAN Or $a_i_Map = $MAP_LIONS_GATE Or Leveler_IsLionsArchMap($a_i_Map)
		Case $LEVELER_STEP_TO_KAMADAN
			If Leveler_KamadanUnlocked() Or Leveler_IsQuestDone($QUEST_SUNSPEARS_CANTHA) Then Return Leveler_IsKamadanMap($a_i_Map) Or $a_i_Map = $MAP_SUN_DOCKS
			Return $a_i_Map = $MAP_KC_SUNSPEARS Or $a_i_Map = $MAP_SUN_DOCKS
		Case $LEVELER_STEP_TO_DOCKS
			If Map_IsMapUnlocked($MAP_DOCKS) Then Return $a_i_Map = $MAP_DOCKS
			Return Leveler_IsKamadanMap($a_i_Map) Or $a_i_Map = $MAP_SUN_DOCKS Or $a_i_Map = $MAP_CONSULATE
		Case $LEVELER_STEP_UNLOCK_OLIAS
			If Leveler_OliasReadyToTurnIn() Then Return Leveler_IsKamadanMap($a_i_Map) Or Leveler_IsLionsArchMap($a_i_Map)
			Return $a_i_Map = $MAP_BLOODSTONE_FEN Or Leveler_IsLionsArchMap($a_i_Map) Or $a_i_Map = $MAP_DOCKS Or $a_i_Map = $MAP_CONSULATE
	EndSwitch
	Return False
EndFunc

; Map-travel to the step outpost. Stay in the explorable if the step's quest is already in the log.
Func Leveler_EnsureStepOutpost($a_i_Step)
	If $a_i_Step = $LEVELER_STEP_DONE Then Return True
	If Map_GetInstanceInfo("IsLoading") Then Return Leveler_WaitUntilMapReady()
	If Not Leveler_WaitUntilMapReady() Then Return False
	Local $l_i_Map = Map_GetMapID()
	Local $l_i_Outpost = Leveler_StepOutpost($a_i_Step)
	If $l_i_Outpost = 0 Then Return True
	If (($l_i_Map = $l_i_Outpost) Or (Leveler_IsEotnMap($l_i_Map) And Leveler_IsEotnMap($l_i_Outpost)) Or (Leveler_IsLionsArchMap($l_i_Map) And Leveler_IsLionsArchMap($l_i_Outpost)) Or (Leveler_IsKamadanMap($l_i_Map) And Leveler_IsKamadanMap($l_i_Outpost))) And Leveler_IsOutpost() Then Return True
	If $l_i_Map = $l_i_Outpost And Leveler_InFightInstance() Then Return True
	If Leveler_StepAllowsMap($a_i_Step, $l_i_Map) Then Return True
	If $g_b_ExplorableResume And Not Leveler_IsOutpost() And Leveler_StepHasActiveQuest($a_i_Step) And Leveler_StepAllowsMap($a_i_Step, $l_i_Map) Then
		Out("[Move] Restart recovery: quest is in the log on map " & $l_i_Map & ". Resuming '" & $g_as_StepNames[$a_i_Step] & "' from here.")
		Return True
	EndIf
	If $a_i_Step < $LEVELER_STEP_TO_GUNNAR And Leveler_HasIncompleteQuest($QUEST_AGAINST_DESTROYERS) And Not Leveler_HomHeroesTalked() And (Leveler_IsEotnMap($l_i_Map) Or $l_i_Map = $MAP_HOM) And Not Leveler_IsEotnMap($l_i_Outpost) And $l_i_Outpost <> $MAP_HOM Then
		Out("[Move] Against the Destroyers is in the log. Not map-traveling to " & $l_i_Outpost & " for '" & $g_as_StepNames[$a_i_Step] & "'.")
		Return True
	EndIf
	If Leveler_IsEotnMap($l_i_Outpost) Then
		If Not Leveler_EotnUnlocked() Then
			Out("[Move] Need Eye of the North for '" & $g_as_StepNames[$a_i_Step] & "' but it is not unlocked yet")
			Return True
		EndIf
	ElseIf Leveler_IsLionsArchMap($l_i_Outpost) Then
		If Not Leveler_LionsArchUnlocked() Then
			Out("[Move] Need Lion's Arch for '" & $g_as_StepNames[$a_i_Step] & "' but it is not unlocked yet")
			Return True
		EndIf
	ElseIf Leveler_IsKamadanMap($l_i_Outpost) Then
		If Not Leveler_KamadanUnlocked() Then
			Out("[Move] Need Kamadan for '" & $g_as_StepNames[$a_i_Step] & "' but it is not unlocked yet")
			Return True
		EndIf
	ElseIf $a_i_Step <> $LEVELER_STEP_UNLOCK_PROFS And Not Map_IsMapUnlocked($l_i_Outpost) Then
		Out("[Move] Need map " & $l_i_Outpost & " for '" & $g_as_StepNames[$a_i_Step] & "' but it is not unlocked yet")
		Return True
	EndIf
	Out("[Move] Map-traveling to " & $l_i_Outpost & " for '" & $g_as_StepNames[$a_i_Step] & "' (was map " & $l_i_Map & ")")
	If Not Leveler_Travel($l_i_Outpost) Then
		Out("[Move] Map travel to " & $l_i_Outpost & " failed")
		Return False
	EndIf
	If Leveler_IsEotnMap($l_i_Outpost) Then
		If Not Leveler_IsEotnMap() Then
			Out("[Move] Map travel did not arrive at Eye of the North (now " & Map_GetMapID() & ")")
			Return False
		EndIf
	ElseIf Leveler_IsLionsArchMap($l_i_Outpost) Then
		If Not Leveler_IsLionsArchMap() Then
			Out("[Move] Map travel did not arrive at Lion's Arch (now " & Map_GetMapID() & ")")
			Return False
		EndIf
	ElseIf Leveler_IsKamadanMap($l_i_Outpost) Then
		If Not Leveler_IsKamadanMap() Then
			Out("[Move] Map travel did not arrive at Kamadan (now " & Map_GetMapID() & ")")
			Return False
		EndIf
	ElseIf Map_GetMapID() <> $l_i_Outpost Then
		Out("[Move] Map travel did not arrive at " & $l_i_Outpost & " (now " & Map_GetMapID() & ")")
		Return False
	EndIf
	Return Leveler_WaitUntilMapReady()
EndFunc

#EndRegion Travel

#Region Agents
; Name / model lookup and talk helpers.

; Headmaster Greico on Kaineng Docks is a quest ally. Town-NPC lookup skips him.
Func Leveler_GetGreico()
	Local $l_i_Named = Leveler_GetQuestNpcByName("Greico")
	If $l_i_Named <> 0 Then Return $l_i_Named

	Local $l_i_Marked = 0
	Local $l_f_Marked = 400
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $l_i_Me = Agent_GetMyID()
	Local $i
	For $i = 1 To $l_i_Max - 1
		If $i = $l_i_Me Or Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		If Agent_GetAgentInfo($i, "IsDead") Then ContinueLoop
		If Not Agent_GetAgentInfo($i, "IsNPC") Then ContinueLoop
		If Leveler_IsPartyAgent($i) Then ContinueLoop
		Local $l_i_Allegiance = Agent_GetAgentInfo($i, "Allegiance")
		If $l_i_Allegiance <> $GC_I_ALLEGIANCE_NPC And $l_i_Allegiance <> $GC_I_ALLEGIANCE_ALLY Then ContinueLoop
		If Not Agent_GetAgentInfo($i, "HasQuest") Then ContinueLoop
		Local $l_f_Dist = Agent_GetDistanceToXY($GREICO_DOCKS_X, $GREICO_DOCKS_Y, $i)
		If $l_f_Dist < $l_f_Marked Then
			$l_f_Marked = $l_f_Dist
			$l_i_Marked = $i
		EndIf
	Next
	Return $l_i_Marked
EndFunc

; Quest allies are not always town-NPC allegiance. "Su" must match exactly.
Func Leveler_GetQuestNpcByName($a_s_Name, $a_b_Exact = False)
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $i
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		If Agent_GetAgentInfo($i, "IsDead") Then ContinueLoop
		If Not Agent_GetAgentInfo($i, "IsNPC") Then ContinueLoop
		Local $l_i_Allegiance = Agent_GetAgentInfo($i, "Allegiance")
		If $l_i_Allegiance <> $GC_I_ALLEGIANCE_NPC And $l_i_Allegiance <> $GC_I_ALLEGIANCE_ALLY Then ContinueLoop
		If Leveler_IsPartyAgent($i) Then ContinueLoop
		Local $l_s_Name = Agent_GetAgentInfo($i, "Name")
		If $a_b_Exact Then
			If $l_s_Name = $a_s_Name Then Return $i
		ElseIf StringInStr($l_s_Name, $a_s_Name) Then
			Return $i
		EndIf
	Next
	Return 0
EndFunc

; First talk NPC whose name contains the string.
Func Leveler_GetAgentByName($a_s_Name)
	Local $l_i_Max = Agent_GetMaxAgents()
	For $i = 1 To $l_i_Max - 1
		If Not Leveler_IsTalkNpc($i) Then ContinueLoop
		If StringInStr(Agent_GetAgentInfo($i, "Name"), $a_s_Name) Then Return $i
	Next
	Return 0
EndFunc

; Town NPCs only. Skip party henchmen/heroes, who are also IsNPC.
Func Leveler_IsTalkNpc($a_i_Agent)
	If $a_i_Agent = 0 Then Return False
	If Agent_GetAgentPtr($a_i_Agent) = 0 Then Return False
	If Agent_GetAgentInfo($a_i_Agent, "IsDead") Then Return False
	If Not Agent_GetAgentInfo($a_i_Agent, "IsNPC") Then Return False
	If Agent_GetAgentInfo($a_i_Agent, "Allegiance") <> $GC_I_ALLEGIANCE_NPC Then Return False
	Return True
EndFunc

; NPC nearest to the player. Prefer Leveler_GetNearestNPCAt for dialogs.
Func Leveler_GetNearestNPC($a_f_Range = 250)
	Return Leveler_GetNearestNPCAt(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $a_f_Range)
EndFunc

; NPC nearest to a map coordinate, not to the player.
Func Leveler_GetNearestNPCAt($a_f_X, $a_f_Y, $a_f_Range = 250)
	Local $l_i_Best = 0
	Local $l_f_Best = $a_f_Range
	Local $l_i_Max = Agent_GetMaxAgents()
	For $i = 1 To $l_i_Max - 1
		If Not Leveler_IsTalkNpc($i) Then ContinueLoop
		Local $l_f_Dist = Agent_GetDistanceToXY($a_f_X, $a_f_Y, $i)
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $i
		EndIf
	Next
	Return $l_i_Best
EndFunc

; First living agent whose PlayerNumber matches the model.
Func Leveler_GetAgentByModel($a_i_Model)
	If $a_i_Model = 0 Then Return 0
	Local $l_i_Max = Agent_GetMaxAgents()
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		If Agent_GetAgentInfo($i, "IsDead") Then ContinueLoop
		If Agent_GetAgentInfo($i, "PlayerNumber") = $a_i_Model Then Return $i
	Next
	Return 0
EndFunc

; True for the known Master Togo model IDs.
Func Leveler_IsTogoModel($a_i_Model)
	If $a_i_Model = $MODEL_TOGO_1 Then Return True
	If $a_i_Model = $MODEL_TOGO_2 Then Return True
	If $a_i_Model = $MODEL_TOGO_3 Then Return True
	If $a_i_Model = $MODEL_TOGO_4 Then Return True
	If $a_i_Model = $MODEL_TOGO_CHO Then Return True
	Return False
EndFunc

; Escort Togo can change allegiance after the dialog. Do not require town-NPC flags.
Func Leveler_GetTogo($a_f_NearX = 0, $a_f_NearY = 0)
	Local $l_i_Best = 0
	Local $l_f_Best = 999999
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $i
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		If Agent_GetAgentInfo($i, "IsDead") Then ContinueLoop
		Local $l_s_Name = Agent_GetAgentInfo($i, "Name")
		Local $l_i_Model = Agent_GetAgentInfo($i, "PlayerNumber")
		If Not Leveler_IsTogoModel($l_i_Model) And StringInStr($l_s_Name, "Togo") = 0 Then ContinueLoop
		If $a_f_NearX = 0 And $a_f_NearY = 0 Then Return $i
		Local $l_f_Dist = Agent_GetDistanceToXY($a_f_NearX, $a_f_NearY, $i)
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $i
		EndIf
	Next
	If $l_i_Best <> 0 Then Return $l_i_Best
	Return 0
EndFunc

; True when this agent is Master Togo. The Sunqua escort is not a town NPC.
Func Leveler_AgentIsMasterTogo($a_i_Agent)
	If $a_i_Agent = 0 Then Return False
	If Agent_GetAgentPtr($a_i_Agent) = 0 Then Return False
	If Agent_GetAgentInfo($a_i_Agent, "IsDead") Then Return False
	If Leveler_IsTogoModel(Agent_GetAgentInfo($a_i_Agent, "PlayerNumber")) Then Return True
	If StringInStr(Agent_GetAgentInfo($a_i_Agent, "Name"), "Togo") Then Return True
	Return False
EndFunc

; Master Togo by name or model. Does not fall back to a nearby stranger.
Func Leveler_FindMasterTogo($a_f_NearX = 0, $a_f_NearY = 0)
	Local $l_i_Best = 0
	Local $l_f_Best = 999999
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $l_i_Me = Agent_GetMyID()
	Local $i
	For $i = 1 To $l_i_Max - 1
		If $i = $l_i_Me Then ContinueLoop
		If Not Leveler_AgentIsMasterTogo($i) Then ContinueLoop
		If $a_f_NearX = 0 And $a_f_NearY = 0 Then Return $i
		Local $l_f_Dist = Agent_GetDistanceToXY($a_f_NearX, $a_f_NearY, $i)
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $i
		EndIf
	Next
	Return $l_i_Best
EndFunc

; Log living agents near a point when Master Togo was not identified.
Func Leveler_LogAgentsNear($a_f_X, $a_f_Y, $a_f_Range = 1200)
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $l_i_Me = Agent_GetMyID()
	Local $l_i_Shown = 0
	Local $i
	For $i = 1 To $l_i_Max - 1
		If $i = $l_i_Me Then ContinueLoop
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		If Agent_GetAgentInfo($i, "IsDead") Then ContinueLoop
		Local $l_f_Dist = Agent_GetDistanceToXY($a_f_X, $a_f_Y, $i)
		If $l_f_Dist > $a_f_Range Then ContinueLoop
		Out("[Step] Nearby agent " & Agent_GetAgentInfo($i, "Name") & " model " & Agent_GetAgentInfo($i, "PlayerNumber") & " at " & Round(Agent_GetAgentInfo($i, "X")) & ", " & Round(Agent_GetAgentInfo($i, "Y")))
		$l_i_Shown += 1
		If $l_i_Shown >= 8 Then ExitLoop
	Next
EndFunc

; Master Togo for A Master's Burden. No nearest-NPC fallback: a missing Togo is not a random peasant.
Func Leveler_GetBurdenTogo()
	Local $l_i_Best = 0
	Local $l_f_Best = 999999
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $i
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		If Agent_GetAgentInfo($i, "IsDead") Then ContinueLoop
		Local $l_s_Name = Agent_GetAgentInfo($i, "Name")
		Local $l_i_Model = Agent_GetAgentInfo($i, "PlayerNumber")
		If Not Leveler_IsTogoModel($l_i_Model) And StringInStr($l_s_Name, "Togo") = 0 Then ContinueLoop
		Local $l_f_Dist = Agent_GetDistanceToXY($TOGO_WAJJUN_X, $TOGO_WAJJUN_Y, $i)
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $i
		EndIf
	Next
	Return $l_i_Best
EndFunc

; Yijo's mother in Wajjun. Match the name. Model 3307 is shared with Canthan Peasants.
Func Leveler_GetJia()
	Local $l_i_Best = 0
	Local $l_f_Best = 999999
	Local $l_i_Marked = 0
	Local $l_f_Marked = 999999
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $i
	For $i = 1 To $l_i_Max - 1
		If Not Leveler_IsTalkNpc($i) Then ContinueLoop
		Local $l_s_Name = Agent_GetAgentInfo($i, "Name")
		; Exact name, or "Jia " plus a title. "Jiaju" is a different NPC.
		If $l_s_Name <> "Jia" And StringLeft($l_s_Name, 4) <> "Jia " Then ContinueLoop
		Local $l_f_Dist = Agent_GetDistanceToXY($JIA_WAJJUN_X, $JIA_WAJJUN_Y, $i)
		If Agent_GetAgentInfo($i, "HasQuest") And $l_f_Dist < $l_f_Marked Then
			$l_f_Marked = $l_f_Dist
			$l_i_Marked = $i
		EndIf
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $i
		EndIf
	Next
	If $l_i_Marked <> 0 Then Return $l_i_Marked
	Return $l_i_Best
EndFunc

; Model ID of the Togo agent currently on this map, or 0.
Func Leveler_TogoModel()
	Local $l_i_Togo = Leveler_GetTogo()
	If $l_i_Togo = 0 Then Return 0
	Return Agent_GetAgentInfo($l_i_Togo, "PlayerNumber")
EndFunc

; Gate guards are not always town-NPC allegiance. Match by name, then any living NPC on the tile.
Func Leveler_GetTsukaro()
	Local $l_i_Best = 0
	Local $l_f_Best = 999999
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $l_i_Me = Agent_GetMyID()
	Local $i
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		If $i = $l_i_Me Then ContinueLoop
		If Agent_GetAgentInfo($i, "IsDead") Then ContinueLoop
		If StringInStr(Agent_GetAgentInfo($i, "Name"), "Tsukaro") = 0 Then ContinueLoop
		Local $l_f_Named = Agent_GetDistanceToXY($TSUKARO_LINNOK_X, $TSUKARO_LINNOK_Y, $i)
		If $l_f_Named < $l_f_Best Then
			$l_f_Best = $l_f_Named
			$l_i_Best = $i
		EndIf
	Next
	If $l_i_Best <> 0 Then Return $l_i_Best
	$l_f_Best = 700
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		If $i = $l_i_Me Then ContinueLoop
		If Agent_GetAgentInfo($i, "IsDead") Then ContinueLoop
		If Not Agent_GetAgentInfo($i, "IsNPC") Then ContinueLoop
		Local $l_f_Dist = Agent_GetDistanceToXY($TSUKARO_LINNOK_X, $TSUKARO_LINNOK_Y, $i)
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $i
		EndIf
	Next
	If $l_i_Best <> 0 Then Return $l_i_Best
	Return Leveler_GetNearestNPCAt($TSUKARO_LINNOK_X, $TSUKARO_LINNOK_Y, 700)
EndFunc

; True when this agent is one of the party's henchmen or heroes.
Func Leveler_IsPartyAgent($a_i_Agent)
	Local $i
	For $i = 1 To Party_GetMyPartyInfo("ArrayHenchmanPartyMemberSize")
		If Party_GetMyPartyHenchmanInfo($i, "AgentID") = $a_i_Agent Then Return True
	Next
	For $i = 1 To Party_GetMyPartyInfo("ArrayHeroPartyMemberSize")
		If Party_GetMyPartyHeroInfo($i, "AgentID") = $a_i_Agent Then Return True
	Next
	Return False
EndFunc

; Guardsman Zui at the Minister Cho's Estate gate. Gate guards are not always town-NPC allegiance.
Func Leveler_GetZui()
	Local $l_i_Named = 0
	Local $l_f_Named = 999999
	Local $l_i_Marked = 0
	Local $l_f_Marked = 800
	Local $l_i_Near = 0
	Local $l_f_Near = 500
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $l_i_Me = Agent_GetMyID()
	Local $i
	For $i = 1 To $l_i_Max - 1
		If $i = $l_i_Me Or Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		If Not Agent_GetAgentInfo($i, "IsLivingType") Or Not Agent_GetAgentInfo($i, "IsNPC") Then ContinueLoop
		If Agent_GetAgentInfo($i, "IsDead") Then ContinueLoop
		Local $l_i_Allegiance = Agent_GetAgentInfo($i, "Allegiance")
		If $l_i_Allegiance <> $GC_I_ALLEGIANCE_NPC And $l_i_Allegiance <> $GC_I_ALLEGIANCE_ALLY Then ContinueLoop
		Local $l_f_Dist = Agent_GetDistanceToXY($ZUI_SUNQUA_X, $ZUI_SUNQUA_Y, $i)
		If $l_f_Dist > 2500 Then ContinueLoop
		If Leveler_AgentIsMasterTogo($i) Or Leveler_IsPartyAgent($i) Then ContinueLoop
		Local $l_s_Name = Agent_GetAgentInfo($i, "Name")
		If StringInStr($l_s_Name, "Zui") Then
			If $l_f_Dist < $l_f_Named Then
				$l_f_Named = $l_f_Dist
				$l_i_Named = $i
			EndIf
			ContinueLoop
		EndIf
		If StringInStr($l_s_Name, "Yijo") Then ContinueLoop
		If Agent_GetAgentInfo($i, "HasQuest") And $l_f_Dist < $l_f_Marked Then
			$l_f_Marked = $l_f_Dist
			$l_i_Marked = $i
		EndIf
		If $l_f_Dist < $l_f_Near Then
			$l_f_Near = $l_f_Dist
			$l_i_Near = $i
		EndIf
	Next
	If $l_i_Named <> 0 Then Return $l_i_Named
	If $l_i_Marked <> 0 Then Return $l_i_Marked
	Return $l_i_Near
EndFunc

; One step toward an agent on that agent's plane. Map_Move always walks on plane 0, which stalls on stairs.
Func Leveler_StepTowardAgent($a_i_Agent)
	Map_MoveLayer(Agent_GetAgentInfo($a_i_Agent, "X"), Agent_GetAgentInfo($a_i_Agent, "Y"), Agent_GetAgentInfo($a_i_Agent, "Plane"))
EndFunc

; Walk a short mesh stretch toward an agent without stopping to fight.
Func Leveler_MeshStepTowardAgent($a_i_Agent, $a_i_Ms = 2500)
	Local $l_f_X = Agent_GetAgentInfo($a_i_Agent, "X")
	Local $l_f_Y = Agent_GetAgentInfo($a_i_Agent, "Y")
	Local $l_a_Path = Leveler_BuildMeshPath($l_f_X, $l_f_Y, 0)
	If Not IsArray($l_a_Path) Or UBound($l_a_Path) = 0 Then
		Leveler_StepTowardAgent($a_i_Agent)
		Sleep(500)
		Return
	EndIf
	Local $l_i_Index = 0
	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < $a_i_Ms
		If $g_b_LevelerPaused Or Agent_GetAgentPtr($a_i_Agent) = 0 Then Return
		If Agent_GetDistance($a_i_Agent) < $LEVELER_ARRIVE_RANGE Then Return
		$l_i_Index = Leveler_MeshIndex($l_a_Path, $l_i_Index)
		If $l_i_Index < UBound($l_a_Path) Then
			Map_MoveLayer($l_a_Path[$l_i_Index][0], $l_a_Path[$l_i_Index][1], Leveler_MeshMovePlane($l_a_Path, $l_a_Path[$l_i_Index][2]))
		Else
			Leveler_StepTowardAgent($a_i_Agent)
		EndIf
		Sleep(100)
	WEnd
EndFunc

; Stay on Master Togo until he stops near Guardsman Zui.
; Togo waits on the estate stairs, which can be well over 400 from Zui's tile.
Func Leveler_FollowTogo($a_i_Timeout = 300000)
	Local $l_i_StartMap = Map_GetMapID()
	Local $l_h_Timer = TimerInit()
	Local $l_f_LastX = $TOGO_SUNQUA_X
	Local $l_f_LastY = $TOGO_SUNQUA_Y
	Local $l_i_LastPlane = Agent_GetAgentInfo(-2, "Plane")
	Local $l_i_Togo = Leveler_FindMasterTogo($l_f_LastX, $l_f_LastY)
	If $l_i_Togo <> 0 Then
		$l_f_LastX = Agent_GetAgentInfo($l_i_Togo, "X")
		$l_f_LastY = Agent_GetAgentInfo($l_i_Togo, "Y")
	EndIf
	Out("[Move] Following Master Togo from " & Round($l_f_LastX) & ", " & Round($l_f_LastY))

	Local $l_f_StillX = $l_f_LastX
	Local $l_f_StillY = $l_f_LastY
	Local $l_h_Still = TimerInit()
	Local $l_f_MyX = Agent_GetAgentInfo(-2, "X")
	Local $l_f_MyY = Agent_GetAgentInfo(-2, "Y")
	Local $l_h_My = TimerInit()
	Local $l_h_Check = TimerInit()

	While TimerDiff($l_h_Timer) < $a_i_Timeout
		If $g_b_LevelerPaused Then Return False
		If Leveler_IsWiped() Then Return False
		If Map_GetMapID() <> $l_i_StartMap Or Map_GetMapID() = $MAP_CHO_OUTPOST Then
			Out("[Move] Followed Togo to map " & Map_GetMapID())
			Return True
		EndIf

		$l_i_Togo = Leveler_FindMasterTogo($l_f_LastX, $l_f_LastY)
		If $l_i_Togo = 0 Then
			If Agent_GetDistanceToXY($ZUI_SUNQUA_X, $ZUI_SUNQUA_Y) < 3000 Then
				Out("[Move] Togo left near Guardsman Zui")
				Return True
			EndIf
			Map_MoveLayer($l_f_LastX, $l_f_LastY, $l_i_LastPlane)
			Sleep(400)
			ContinueLoop
		EndIf

		Local $l_f_X = Agent_GetAgentInfo($l_i_Togo, "X")
		Local $l_f_Y = Agent_GetAgentInfo($l_i_Togo, "Y")
		Local $l_f_Dist = Agent_GetDistance($l_i_Togo)
		$l_f_LastX = $l_f_X
		$l_f_LastY = $l_f_Y
		$l_i_LastPlane = Agent_GetAgentInfo($l_i_Togo, "Plane")

		If Sqrt(($l_f_X - $l_f_StillX) ^ 2 + ($l_f_Y - $l_f_StillY) ^ 2) > 80 Then
			$l_f_StillX = $l_f_X
			$l_f_StillY = $l_f_Y
			$l_h_Still = TimerInit()
		EndIf

		Local $l_f_FromStart = Sqrt(($l_f_X - $TOGO_SUNQUA_X) ^ 2 + ($l_f_Y - $TOGO_SUNQUA_Y) ^ 2)
		Local $l_f_Still = TimerDiff($l_h_Still)
		; He has not been spoken to. Do not follow a stationary Togo and then restart the quest.
		If $l_f_FromStart < 300 And $l_f_Still > 20000 Then
			Out("[Move] Master Togo is still waiting at the monastery gate.")
			Return False
		EndIf
		Local $l_f_Zui = Agent_GetDistanceToXY($ZUI_SUNQUA_X, $ZUI_SUNQUA_Y, $l_i_Togo)
		If $l_f_Zui < 400 And $l_f_Dist < 350 Then
			Out("[Move] Togo reached Guardsman Zui")
			Return True
		EndIf

		If $l_f_FromStart > 2000 And $l_f_Zui < 3000 And TimerDiff($l_h_Check) > 1000 Then
			$l_h_Check = TimerInit()
			Local $l_i_Zui = Leveler_GetZui()
			Local $l_b_Marked = $l_i_Zui <> 0 And Agent_GetAgentInfo($l_i_Zui, "HasQuest")
			If $l_b_Marked And $l_f_Zui < 1800 And $l_f_Still > 4000 Then
				Out("[Move] Guardsman Zui is ready. Togo stopped " & Round($l_f_Zui) & " from him.")
				Return True
			EndIf
			If $l_f_Zui < 1800 And $l_f_Still > 6000 Then
				Out("[Move] Togo stopped " & Round($l_f_Zui) & " from Guardsman Zui. Going to Zui.")
				Return True
			EndIf
		EndIf

		If $l_f_Dist > 180 Then
			Leveler_StepTowardAgent($l_i_Togo)
			If TimerDiff($l_h_My) > 2500 Then
				Local $l_f_NowX = Agent_GetAgentInfo(-2, "X")
				Local $l_f_NowY = Agent_GetAgentInfo(-2, "Y")
				If $l_f_Dist > 350 And Sqrt(($l_f_NowX - $l_f_MyX) ^ 2 + ($l_f_NowY - $l_f_MyY) ^ 2) < 100 Then
					Leveler_MeshStepTowardAgent($l_i_Togo)
				EndIf
				$l_f_MyX = Agent_GetAgentInfo(-2, "X")
				$l_f_MyY = Agent_GetAgentInfo(-2, "Y")
				$l_h_My = TimerInit()
			EndIf
		Else
			$l_f_MyX = Agent_GetAgentInfo(-2, "X")
			$l_f_MyY = Agent_GetAgentInfo(-2, "Y")
			$l_h_My = TimerInit()
		EndIf

		Sleep(250)
	WEnd

	Out("[Move] Follow Togo timed out on map " & Map_GetMapID())
	If Map_GetMapID() <> $l_i_StartMap Then Return True
	If Agent_GetDistanceToXY($ZUI_SUNQUA_X, $ZUI_SUNQUA_Y) < 1800 And Leveler_FormalTogoNearZui(1800) Then Return True
	Return False
EndFunc

; Talk NPC nearest to X/Y that still has a quest marker.
Func Leveler_GetQuestNpcAt($a_f_X, $a_f_Y, $a_f_Range = 500)
	Local $l_i_Best = 0
	Local $l_f_Best = $a_f_Range
	Local $l_i_Marked = 0
	Local $l_f_Marked = $a_f_Range
	Local $l_i_Max = Agent_GetMaxAgents()
	For $i = 1 To $l_i_Max - 1
		If Not Leveler_IsTalkNpc($i) Then ContinueLoop
		Local $l_f_Dist = Agent_GetDistanceToXY($a_f_X, $a_f_Y, $i)
		If $l_f_Dist >= $a_f_Range Then ContinueLoop
		If Agent_GetAgentInfo($i, "HasQuest") And $l_f_Dist < $l_f_Marked Then
			$l_f_Marked = $l_f_Dist
			$l_i_Marked = $i
		EndIf
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $i
		EndIf
	Next
	If $l_i_Marked <> 0 Then Return $l_i_Marked
	Return $l_i_Best
EndFunc

; Pick a talk NPC by model, then by coordinate, then nearest to the player.
Func Leveler_ResolveTalkNpc($a_f_X, $a_f_Y, $a_i_NpcModel = 0)
	Local $l_i_Npc = 0
	If $a_i_NpcModel <> 0 Then $l_i_Npc = Leveler_GetAgentByModel($a_i_NpcModel)
	If $l_i_Npc = 0 Then $l_i_Npc = Leveler_GetQuestNpcAt($a_f_X, $a_f_Y, 500)
	If $l_i_Npc = 0 Then $l_i_Npc = Leveler_GetNearestNPCAt($a_f_X, $a_f_Y, 400)
	Return $l_i_Npc
EndFunc

; Walk to X/Y and Agent_GoNPC the nearest talk NPC.
Func Leveler_InteractNpcAt($a_f_X, $a_f_Y, $a_b_Combat = False)
	If Not Leveler_MoveTo($a_f_X, $a_f_Y, $a_b_Combat) Then Return False
	Local $l_i_Npc = Leveler_ResolveTalkNpc($a_f_X, $a_f_Y)
	If $l_i_Npc = 0 Then Return False
	Agent_ChangeTarget($l_i_Npc)
	Sleep(150)
	Agent_GoNPC($l_i_Npc)
	Sleep(800)
	Return True
EndFunc
#EndRegion Agents

#Region Combat
; Aggro waits, spirit-rift interrupt, and danger checks.

; True when the party is defeated.
; In a mission the player can be revived, so a death waits and is a wipe only after defeat.
Func Leveler_IsWiped()
	; Punch-Out knockdowns stand back up. A death in Norrhart during the farm is a wipe.
	If Leveler_IsPunchoutMap() Then Return False
	If Map_GetInstanceInfo("IsLoading") Then Return False
	If Party_GetPartyContextInfo("IsDefeated") Then Return True
	If Leveler_InMissionInstance() Then
		If Agent_GetAgentInfo(-2, "IsDead") Then
			If Not Leveler_WaitMissionRevive() Then Return Party_GetPartyContextInfo("IsDefeated")
		EndIf
		Return False
	EndIf
	If Party_IsWiped() Then Return True
	Return False
EndFunc

; Dead in a mission: stay put until revived, defeated, paused, or the instance ends.
; True when the player is alive again or no longer in the mission.
Func Leveler_WaitMissionRevive()
	If Not Agent_GetAgentInfo(-2, "IsDead") Then Return True
	If Party_GetPartyContextInfo("IsDefeated") Then Return False
	Out("[Step] Dead in the mission. Waiting to be revived.")
	While Agent_GetAgentInfo(-2, "IsDead")
		If $g_b_LevelerPaused Then Return False
		If Party_GetPartyContextInfo("IsDefeated") Then Return False
		If Map_GetInstanceInfo("IsLoading") Then
			Sleep(250)
			ContinueLoop
		EndIf
		If Not Leveler_InMissionInstance() Then Return True
		Sleep(250)
	WEnd
	Out("[Step] Revived. Continuing the mission.")
	Return True
EndFunc

; Dead in an explorable while the party still fights. Missions wait in Leveler_IsWiped, and
; punch-out maps stand back up with skill 8.
Func Leveler_IsDownOnWalk()
	If Leveler_IsPunchoutMap() Then Return False
	If Map_GetInstanceInfo("IsLoading") Or Not Leveler_InFightInstance() Then Return False
	Return Agent_GetAgentInfo(-2, "IsDead") <> 0
EndFunc

; Stay put until the party revives the character. False if it wiped or nobody did in time.
Func Leveler_WaitWalkRevive($a_i_Timeout = 120000)
	Out("[Move] Dead at " & Round(Agent_GetAgentInfo(-2, "X")) & ", " & Round(Agent_GetAgentInfo(-2, "Y")) & ". Waiting for the party to revive")
	Local $l_i_StartMap = Map_GetMapID()
	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < $a_i_Timeout
		If $g_b_LevelerPaused Or Leveler_IsWiped() Then Return False
		If Map_GetMapID() <> $l_i_StartMap Or Not Leveler_IsDownOnWalk() Then Return True
		Sleep(250)
	WEnd
	Out("[Move] Nobody revived the character")
	Return False
EndFunc

; Dynamic obstacles for Pathfinder_MoveTo. Living enemies in detection range.
Func Leveler_GetObstacles($a_f_Radius = 100, $a_f_DetectionRange = 4000)
	Local $l_i_MyID = Agent_GetMyID()
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $l_i_Count = 0
	Local $l_af_Obs[1][3]
	Local $i
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		If Agent_GetAgentInfo($i, "IsDead") Then ContinueLoop
		If Agent_GetAgentInfo($i, "Allegiance") <> $GC_I_ALLEGIANCE_ENEMY Then ContinueLoop
		If Agent_GetDistance($i, $l_i_MyID) > $a_f_DetectionRange Then ContinueLoop
		ReDim $l_af_Obs[$l_i_Count + 1][3]
		$l_af_Obs[$l_i_Count][0] = Agent_GetAgentInfo($i, "X")
		$l_af_Obs[$l_i_Count][1] = Agent_GetAgentInfo($i, "Y")
		$l_af_Obs[$l_i_Count][2] = $a_f_Radius
		$l_i_Count += 1
	Next
	If $l_i_Count = 0 Then Return 0
	Return $l_af_Obs
EndFunc

; One fight tick at the player's current position.
; Punch-out maps use brawling skills (old Kilroy_Fight); everywhere else uses UtilityAI.
Func Leveler_CombatTick()
	Leveler_NoteWalkInstance()
	Leveler_ConsumableTick()
	Leveler_SummonTick()
	If Leveler_SkipCinematic() Then Return
	If $g_b_KilroyMode Or $g_b_FarmMode Or Leveler_IsPunchoutMap() Then
		If Leveler_HandleKilroyDeath() Then Return
		If Leveler_IsPunchoutMap() Then
			Leveler_KilroyCombatTick(1500, True)
			Return
		EndIf
	EndIf
	If Not Leveler_ShouldFightHere() Then Return
	If Not Leveler_PrepareCombatAI() Then Return
	Leveler_UAI_Fight(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $LEVELER_AGGRO, $LEVELER_FIGHT_RANGE_OUT)
	Leveler_NoteWalkInstance()
EndFunc

; Drop cached enemy names when the map changes. Agent ids are reused.
Func Leveler_EnsureDestroyerNameCache()
	Local $l_i_Map = Map_GetMapID()
	If $g_i_DestroyerNameMap = $l_i_Map And IsObj($g_o_DestroyerName) Then Return
	$g_o_DestroyerName = ObjCreate("Scripting.Dictionary")
	$g_i_DestroyerNameMap = $l_i_Map
EndFunc

; Decoded agent name, read once per agent on this map.
Func Leveler_CachedAgentName($a_v_Agent)
	Leveler_EnsureDestroyerNameCache()
	Local $l_i_ID = Agent_ConvertID($a_v_Agent)
	If $l_i_ID = 0 Then Return Agent_GetAgentInfo($a_v_Agent, "Name")
	Local $l_s_Key = String($l_i_ID)
	If IsObj($g_o_DestroyerName) And $g_o_DestroyerName.Exists($l_s_Key) Then Return $g_o_DestroyerName.Item($l_s_Key)
	Local $l_s_Name = Agent_GetAgentInfo($a_v_Agent, "Name")
	If IsObj($g_o_DestroyerName) Then $g_o_DestroyerName.Add($l_s_Key, $l_s_Name)
	Return $l_s_Name
EndFunc

; True when this enemy's name contains Destroyer. An empty name is not treated as a Destroyer.
Func Leveler_IsDestroyer($a_v_Agent)
	If $a_v_Agent = 0 Then Return False
	If Agent_GetAgentInfo($a_v_Agent, "Allegiance") <> $GC_I_ALLEGIANCE_ENEMY Then Return False
	Return StringInStr(Leveler_CachedAgentName($a_v_Agent), "Destroyer") <> 0
EndFunc

; UtilityAI filter. False for an enemy whose name contains Destroyer.
Func Leveler_Filter_NotDestroyer($a_i_AgentID)
	Return Not Leveler_IsDestroyer($a_i_AgentID)
EndFunc

; UtilityAI filter. During an escort, only enemies beside the escorted NPC are fought.
Func Leveler_Filter_EscortLeash($a_v_Agent)
	If $g_i_EscortAgent = 0 Or $a_v_Agent = 0 Then Return True
	If Agent_GetAgentInfo($a_v_Agent, "Allegiance") <> $GC_I_ALLEGIANCE_ENEMY Then Return True
	If Agent_GetAgentPtr($g_i_EscortAgent) = 0 Then Return True
	Return Agent_GetDistance($a_v_Agent, $g_i_EscortAgent) <= $g_f_EscortEnemyRange
EndFunc

; Nearest living enemy to an agent within a range, or 0.
Func Leveler_EnemyNearAgent($a_i_Agent, $a_f_Range)
	Local $l_i_Best = 0
	Local $l_f_Best = $a_f_Range
	Local $l_i_Max = Agent_GetMaxAgents()
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		If Not Agent_GetAgentInfo($i, "IsLivingType") Then ContinueLoop
		If Agent_GetAgentInfo($i, "Allegiance") <> $GC_I_ALLEGIANCE_ENEMY Then ContinueLoop
		If Agent_GetAgentInfo($i, "IsDead") Then ContinueLoop
		Local $l_f_Dist = Agent_GetDistance($i, $a_i_Agent)
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $i
		EndIf
	Next
	Return $l_i_Best
EndFunc

; True when a living enemy is inside aggro range. Destroyers do not count.
Func Leveler_InDanger($a_f_Range = $LEVELER_AGGRO)
	Local $l_i_MyID = Agent_GetMyID()
	Local $l_i_Max = Agent_GetMaxAgents()
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		If Agent_GetAgentInfo($i, "IsDead") Then ContinueLoop
		If Agent_GetAgentInfo($i, "Allegiance") <> $GC_I_ALLEGIANCE_ENEMY Then ContinueLoop
		If Leveler_IsDestroyer($i) Then ContinueLoop
		If Agent_GetDistance($i, $l_i_MyID) < $a_f_Range Then Return True
	Next
	Return False
EndFunc

; Wait until no enemies are in aggro range, or the timeout.
Func Leveler_WaitOutOfCombat($a_i_Timeout = 120000)
	Local $l_h_Timer = TimerInit()
	Local $l_h_Clear = 0
	While TimerDiff($l_h_Timer) < $a_i_Timeout
		If $g_b_LevelerPaused Then Return False
		If Leveler_IsWiped() Then Return False
		If Leveler_SkipCinematic() Then
			Sleep(250)
			ContinueLoop
		EndIf
		If $g_b_SpiritRiftWatch Then Leveler_InterruptSpiritRifts()
		If Not Leveler_InDanger($LEVELER_AGGRO) Then
			If $l_h_Clear = 0 Then $l_h_Clear = TimerInit()
			If TimerDiff($l_h_Clear) >= 2000 Then
				If Not Map_GetInstanceInfo("IsLoading") And Not $g_b_KilroyRecovery Then Leveler_LootNearby(0, 1800, 7000)
				Return True
			EndIf
		Else
			$l_h_Clear = 0
			Leveler_CombatTick()
		EndIf
		Sleep(250)
	WEnd
	Return Not Leveler_InDanger($LEVELER_AGGRO)
EndFunc

#EndRegion Combat

#Region Lost Treasure
; Follow Raitahn Nem through Cho explorable.

; Wait until the NPC model shows a quest marker.
Func Leveler_WaitUntilModelHasQuest($a_i_Model, $a_i_Timeout = 180000)
	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < $a_i_Timeout
		If $g_b_LevelerPaused Then Return False
		If Leveler_IsWiped() Then Return False
		Local $l_i_Npc = Leveler_GetAgentByModel($a_i_Model)
		If $l_i_Npc <> 0 And Agent_GetAgentInfo($l_i_Npc, "HasQuest") Then Return True
		Sleep(400)
	WEnd
	Out("[Move] Timed out waiting for model " & $a_i_Model & " quest marker")
	Return False
EndFunc

; True when Raitahn Nem himself has finished the escort in the cave.
; The player's own distance does not count: the path outside the cave passes close to the end.
Func Leveler_LostTreasureAtRouteEnd($a_i_Npc = 0)
	If $a_i_Npc = 0 Then $a_i_Npc = Leveler_GetAgentByModel($MODEL_LOST_TREASURE_GUARD)
	If $a_i_Npc = 0 Then Return False
	If Leveler_QuestReadyForReward($QUEST_LOST_TREASURE) Then Return True
	If Agent_GetDistanceToXY($LOST_CHO_END_X, $LOST_CHO_END_Y, $a_i_Npc) >= $LOST_CHO_END_RANGE Then Return False
	Return Agent_GetAgentInfo($a_i_Npc, "HasQuest")
EndFunc

; True if this character is already at Raitahn Nem's hand-in after a disconnect or script stop.
Func Leveler_NearLostTreasureHandIn($a_f_Range = $LOST_CHO_END_RANGE)
	If Map_GetMapID() <> $MAP_CHO_EXPLORABLE Then Return False
	Local $l_i_Npc = Leveler_GetAgentByModel($MODEL_LOST_TREASURE_GUARD)
	If Not Leveler_LostTreasureAtRouteEnd($l_i_Npc) Then Return False
	Return Agent_GetDistance($l_i_Npc) < $a_f_Range
EndFunc

; Leave Cho explorable so the next attempt starts Lost Treasure in a fresh instance.
Func Leveler_RestartLostTreasure($a_s_Reason)
	Out("[Path] " & $a_s_Reason & " Restarting Lost Treasure from Ran Musu Gardens.")
	If Not Leveler_Travel($MAP_RAN_MUSU) Then Leveler_LeaveChoExplorableToRanMusu()
	Return False
EndFunc

; Fight only the enemies beside Raitahn Nem, and return to him when pulled away.
Func Leveler_EscortFight($a_i_Npc, $a_f_EnemyRange)
	If Not Leveler_ShouldFightHere() Or Not Leveler_PrepareCombatAI() Then Return False
	$g_i_EscortAgent = $a_i_Npc
	$g_f_EscortEnemyRange = $a_f_EnemyRange
	$g_i_BestTarget = 0
	$g_i_ForceTarget = 0
	$g_i_AttackTarget = 0
	$g_i_LastCalledTarget = 0
	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < 8000
		If $g_b_LevelerPaused Or Leveler_IsWiped() Or Agent_GetAgentInfo(-2, "IsDead") Then ExitLoop
		If Agent_GetAgentPtr($a_i_Npc) = 0 Or Agent_GetAgentInfo($a_i_Npc, "IsDead") Then ExitLoop
		If Agent_GetDistance($a_i_Npc) > $LOST_ESCORT_PLAYER_RANGE Then ExitLoop
		Local $l_i_Enemy = Leveler_EnemyNearAgent($a_i_Npc, $a_f_EnemyRange)
		If $l_i_Enemy = 0 Then ExitLoop
		If Agent_GetDistance($l_i_Enemy) >= $LEVELER_AGGRO Then ExitLoop
		Leveler_UAI_UseSkills(Agent_GetAgentInfo($a_i_Npc, "X"), Agent_GetAgentInfo($a_i_Npc, "Y"), $LEVELER_AGGRO, $LEVELER_AGGRO)
		Sleep(50)
	WEnd
	$g_i_EscortAgent = 0
	Return True
EndFunc

; Follow Raitahn Nem to the cave at 20660.90, -9207.07. Stay beside him the whole way.
Func Leveler_FollowLostTreasurePath($a_i_Timeout = 900000)
	Out("[Path] Follow Raitahn Nem to " & Round($LOST_CHO_END_X) & ", " & Round($LOST_CHO_END_Y))
	Leveler_EnsurePathfinder()
	Local $l_h_Timer = TimerInit()
	Local $l_h_Missing = 0
	Local $l_f_StillX = 0
	Local $l_f_StillY = 0
	Local $l_h_Still = TimerInit()
	Local $l_i_Nudges = 0
	Local $l_f_MyX = Agent_GetAgentInfo(-2, "X")
	Local $l_f_MyY = Agent_GetAgentInfo(-2, "Y")
	Local $l_h_My = TimerInit()

	While TimerDiff($l_h_Timer) < $a_i_Timeout
		If $g_b_LevelerPaused Then Return False
		If Leveler_IsWiped() Then Return False
		If Map_GetMapID() <> $MAP_CHO_EXPLORABLE Then Return False
		Local $l_i_Npc = Leveler_GetAgentByModel($MODEL_LOST_TREASURE_GUARD)
		If $l_i_Npc = 0 Then
			If $l_h_Missing = 0 Then $l_h_Missing = TimerInit()
			If TimerDiff($l_h_Missing) > 20000 Then Return Leveler_RestartLostTreasure("Raitahn Nem is gone.")
			Leveler_CombatTick()
			Sleep(400)
			ContinueLoop
		EndIf
		$l_h_Missing = 0

		Local $l_f_X = Agent_GetAgentInfo($l_i_Npc, "X")
		Local $l_f_Y = Agent_GetAgentInfo($l_i_Npc, "Y")
		Local $l_f_Dist = Agent_GetDistance($l_i_Npc)
		Local $l_f_End = Agent_GetDistanceToXY($LOST_CHO_END_X, $LOST_CHO_END_Y, $l_i_Npc)

		If Sqrt(($l_f_X - $l_f_StillX) ^ 2 + ($l_f_Y - $l_f_StillY) ^ 2) > 300 Then
			$l_f_StillX = $l_f_X
			$l_f_StillY = $l_f_Y
			$l_h_Still = TimerInit()
			$l_i_Nudges = 0
		EndIf

		If Agent_GetAgentInfo(-2, "IsDead") Then
			$l_h_Still = TimerInit()
			Sleep(500)
			ContinueLoop
		EndIf

		Local $l_f_Still = TimerDiff($l_h_Still)
		Local $l_f_EnemyRange = $LOST_ESCORT_ENEMY_RANGE
		; A stalled Nem may be waiting on an enemy just outside the usual leash.
		If $l_f_Still > 20000 Then $l_f_EnemyRange = $LEVELER_AGGRO
		Local $l_i_Enemy = Leveler_EnemyNearAgent($l_i_Npc, $l_f_EnemyRange)

		If $l_i_Enemy = 0 Then
			If Leveler_LostTreasureAtRouteEnd($l_i_Npc) Then
				Out("[Path] Raitahn Nem has the Lost Treasure reward at " & Round($l_f_X) & ", " & Round($l_f_Y))
				Return True
			EndIf
			; Nem and Jaje Niya talk for a while before the reward appears.
			If $l_f_End < 800 And $l_f_Still > 30000 Then
				Out("[Path] Raitahn Nem stopped at his final location")
				Return True
			EndIf
		EndIf

		If $l_i_Enemy <> 0 And $l_f_Dist <= $LOST_ESCORT_PLAYER_RANGE And Agent_GetDistance($l_i_Enemy) < $LEVELER_AGGRO Then
			Local $l_h_Fight = TimerInit()
			Leveler_EscortFight($l_i_Npc, $l_f_EnemyRange)
			; Fighting time does not count toward a stall.
			If TimerDiff($l_h_Fight) > 500 Then $l_h_Still = TimerInit()
			Sleep(100)
			$l_f_MyX = Agent_GetAgentInfo(-2, "X")
			$l_f_MyY = Agent_GetAgentInfo(-2, "Y")
			$l_h_My = TimerInit()
			ContinueLoop
		EndIf

		Local $l_f_Follow = $LEVELER_AREA_RANGE
		If $l_i_Enemy <> 0 Then $l_f_Follow = 150
		If $l_f_Dist > $l_f_Follow Then
			If $l_f_Dist > 1500 Then
				Leveler_MeshStepTowardAgent($l_i_Npc, 1500)
			Else
				Leveler_StepTowardAgent($l_i_Npc)
			EndIf
			If TimerDiff($l_h_My) > 2500 Then
				Local $l_f_NowX = Agent_GetAgentInfo(-2, "X")
				Local $l_f_NowY = Agent_GetAgentInfo(-2, "Y")
				If Sqrt(($l_f_NowX - $l_f_MyX) ^ 2 + ($l_f_NowY - $l_f_MyY) ^ 2) < 100 Then Leveler_MeshStepTowardAgent($l_i_Npc)
				$l_f_MyX = Agent_GetAgentInfo(-2, "X")
				$l_f_MyY = Agent_GetAgentInfo(-2, "Y")
				$l_h_My = TimerInit()
			EndIf
		Else
			$l_f_MyX = Agent_GetAgentInfo(-2, "X")
			$l_f_MyY = Agent_GetAgentInfo(-2, "Y")
			$l_h_My = TimerInit()
		EndIf

		If $l_i_Enemy = 0 And $l_f_Still > 40000 And $l_i_Nudges = 0 Then
			$l_i_Nudges = 1
			Out("[Path] Raitahn Nem has stopped at " & Round($l_f_X) & ", " & Round($l_f_Y) & " (" & Round($l_f_End) & " from the end). Giving him room.")
			If Agent_GetDistanceToXY($LOST_CHO_START_X, $LOST_CHO_START_Y, $l_i_Npc) < 3500 Or Agent_GetAgentInfo($l_i_Npc, "HasQuest") Then
				Leveler_TalkAndDialog($l_i_Npc, $DIALOG_LOST_TREASURE_STEP)
				Agent_CancelAction()
			EndIf
			; Step off Nem's tile so the party is not blocking him.
			Local $l_f_Dx = Agent_GetAgentInfo(-2, "X") - $l_f_X
			Local $l_f_Dy = Agent_GetAgentInfo(-2, "Y") - $l_f_Y
			Local $l_f_Len = Sqrt($l_f_Dx ^ 2 + $l_f_Dy ^ 2)
			If $l_f_Len < 1 Then
				$l_f_Dx = 1
				$l_f_Dy = 0
				$l_f_Len = 1
			EndIf
			Map_MoveLayer($l_f_X + $l_f_Dx / $l_f_Len * 450, $l_f_Y + $l_f_Dy / $l_f_Len * 450, Agent_GetAgentInfo($l_i_Npc, "Plane"))
			Sleep(4000)
			ContinueLoop
		EndIf
		If $l_i_Enemy = 0 And $l_f_End < $LOST_CHO_END_RANGE And $l_f_Still > 90000 Then
			Out("[Path] Raitahn Nem stopped near the end. Trying the reward.")
			Return True
		EndIf
		If $l_f_Still > 120000 Then
			Return Leveler_RestartLostTreasure("Raitahn Nem stayed stuck at " & Round($l_f_X) & ", " & Round($l_f_Y) & ".")
		EndIf

		Sleep(250)
	WEnd
	If Leveler_LostTreasureAtRouteEnd() Then Return True
	Return Leveler_RestartLostTreasure("Follow timed out before Raitahn Nem's final location.")
EndFunc

#EndRegion Lost Treasure

#Region Gadgets
; Mission gadgets and ground loot.

; Nearest gadget/signpost agent.
Func Leveler_GetNearestGadget($a_f_Range = 400)
	Return Leveler_GetNearestGadgetAt(Agent_GetAgentInfo(-2, "X"), Agent_GetAgentInfo(-2, "Y"), $a_f_Range)
EndFunc

; Nearest gadget or signpost within range of a point.
; $a_i_GadgetID 0 accepts any gadget. A non-zero id keeps only that gadget.
Func Leveler_GetNearestGadgetAt($a_f_X, $a_f_Y, $a_f_Range = 400, $a_i_GadgetID = 0)
	Local $l_i_Best = 0
	Local $l_f_Best = $a_f_Range
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $i
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		If Not Agent_GetAgentInfo($i, "IsGadgetType") Then ContinueLoop
		If $a_i_GadgetID <> 0 And Agent_GetAgentInfo($i, "GadgetID") <> $a_i_GadgetID Then ContinueLoop
		Local $l_f_Dist = Agent_GetDistanceToXY($a_f_X, $a_f_Y, $i)
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $i
		EndIf
	Next
	Return $l_i_Best
EndFunc

; Walk to X/Y and use the nearest gadget.
Func Leveler_InteractGadgetAt($a_f_X, $a_f_Y, $a_b_Combat = False)
	If Not Leveler_MoveTo($a_f_X, $a_f_Y, $a_b_Combat) Then Return False
	Local $l_i_Gadget = Leveler_GetNearestGadget(400)
	If $l_i_Gadget = 0 Then
		Out("[Move] No gadget near " & Round($a_f_X) & ", " & Round($a_f_Y))
		Return False
	EndIf
	Agent_GoSignpost($l_i_Gadget)
	Sleep(800)
	Return True
EndFunc

; Nearest pick-up item matching the model (0 = any).
Func Leveler_GetGroundItemByModel($a_i_Model, $a_f_Range = 2500)
	Local $l_i_MyID = Agent_GetMyID()
	Local $l_i_Best = 0
	Local $l_f_Best = $a_f_Range
	Local $l_i_Max = Agent_GetMaxAgents()
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		If Not Agent_GetAgentInfo($i, "IsItemType") Then ContinueLoop
		If Not Agent_GetAgentInfo($i, "CanPickUp") Then ContinueLoop
		Local $l_i_ItemID = Agent_GetAgentInfo($i, "ItemID")
		If $l_i_ItemID = 0 Then ContinueLoop
		If $a_i_Model <> 0 And Item_GetItemInfoByItemID($l_i_ItemID, "ModelID") <> $a_i_Model Then ContinueLoop
		Local $l_f_Dist = Agent_GetDistance($i, $l_i_MyID)
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $i
		EndIf
	Next
	Return $l_i_Best
EndFunc

; Pick up nearby ground items and gold. Sellable drops are sold later, in town.
Func Leveler_LootNearby($a_i_Model = 0, $a_f_Range = 2000, $a_i_Timeout = 10000)
	Local $l_h_Timer = TimerInit()
	Local $l_i_Picked = 0
	Local $l_i_Misses = 0
	While TimerDiff($l_h_Timer) < $a_i_Timeout
		If $g_b_KilroyMode Or $g_b_FarmMode Then Leveler_HandleKilroyDeath()
		If $g_b_KilroyRecovery Then ExitLoop
		If Leveler_IsWiped() Then Return False
		If Leveler_InventoryIsFull() Then
			If Not $g_b_LootFullLogged Then
				Out("[Move] Bags are full. Leaving loot on the ground until it can be sold.")
				$g_b_LootFullLogged = True
			EndIf
			ExitLoop
		EndIf
		Local $l_i_Agent = Leveler_GetGroundItemByModel($a_i_Model, $a_f_Range)
		If $l_i_Agent = 0 Then ExitLoop
		If Agent_GetDistance($l_i_Agent) > $LEVELER_ARRIVE_RANGE Then
			Map_Move(Agent_GetAgentInfo($l_i_Agent, "X"), Agent_GetAgentInfo($l_i_Agent, "Y"), 20)
			Sleep(250)
		EndIf
		Local $l_i_ItemID = Agent_GetAgentInfo($l_i_Agent, "ItemID")
		Item_PickUpItem($l_i_Agent)
		Sleep(450)
		If Agent_GetAgentPtr($l_i_Agent) <> 0 And Agent_GetAgentInfo($l_i_Agent, "ItemID") = $l_i_ItemID Then
			$l_i_Misses += 1
			If $l_i_Misses >= 4 Then ExitLoop
			ContinueLoop
		EndIf
		$l_i_Misses = 0
		$l_i_Picked += 1
	WEnd
	If $l_i_Picked > 0 Then
		Out("[Move] Looted " & $l_i_Picked & " item(s)")
		$g_i_WhiteSellMap = -1
	EndIf
	Return True
EndFunc

; True when the Auto Sell box is ticked.
Func Leveler_WantsAutoSell()
	If $g_h_AutoSellCheckbox = 0 Then Return False
	Return GetChecked($g_h_AutoSellCheckbox)
EndFunc

; Merchant-sellable drops of any rarity. Materials and equipped armor or weapons stay.
Func Leveler_IsMerchantSellDrop($a_p_Item)
	If $a_p_Item = 0 Then Return False
	If Item_GetItemInfoByPtr($a_p_Item, "Equipped") <> 0 Then Return False
	If Item_GetItemInfoByPtr($a_p_Item, "IsMaterial") Then Return False
	If Item_GetItemInfoByPtr($a_p_Item, "Value") <= 0 Then Return False
	Switch Item_GetItemInfoByPtr($a_p_Item, "ItemType")
		Case $GC_I_TYPE_MATERIAL_AND_ZCOINS, $GC_I_TYPE_QUEST_ITEM, $GC_I_TYPE_KIT, _
				$GC_I_TYPE_BAG, $GC_I_TYPE_GOLD_COINS, $GC_I_TYPE_BUNDLE, $GC_I_TYPE_KEY
			Return False
	EndSwitch
	Return True
EndFunc

; True when this town NPC buys drops. Named merchants such as Aiko count. Traders do not.
Func Leveler_IsTownMerchantName($a_s_Name)
	If $a_s_Name = "" Then Return False
	If StringInStr($a_s_Name, "Material") Then Return False
	If StringInStr($a_s_Name, "Rare") Then Return False
	If StringInStr($a_s_Name, "Dye") Then Return False
	If StringInStr($a_s_Name, "Rune") Then Return False
	If $a_s_Name = "Merchant" Then Return True
	If StringInStr($a_s_Name, "Merchant") Then Return True
	If $a_s_Name = "Aiko" Then Return True
	Return False
EndFunc

; Nearest town merchant. Named merchants such as Aiko count. Material traders stay skipped.
Func Leveler_FindTownMerchant()
	Local $l_i_Best = 0
	Local $l_f_Best = 999999
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $i
	For $i = 1 To $l_i_Max - 1
		If Not Leveler_IsTalkNpc($i) Then ContinueLoop
		If Not Leveler_IsTownMerchantName(Agent_GetAgentInfo($i, "Name")) Then ContinueLoop
		Local $l_f_Dist = Agent_GetDistance($i)
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $i
		EndIf
	Next
	If $l_i_Best = 0 And Map_GetMapID() = $MAP_SEITUNG Then
		$l_i_Best = Leveler_GetNearestNPCAt($SEITUNG_MERCHANT_X, $SEITUNG_MERCHANT_Y, 400)
	EndIf
	Return $l_i_Best
EndFunc

; Count merchant-sellable drops currently in bags 1-4.
Func Leveler_CountMerchantSellDrops()
	Local $l_i_Count = 0
	Local $l_i_Bag, $l_i_Slot, $l_p_Item
	For $l_i_Bag = 1 To 4
		If Item_GetBagPtr($l_i_Bag) = 0 Then ContinueLoop
		For $l_i_Slot = 1 To Item_GetBagInfo($l_i_Bag, "Slots")
			$l_p_Item = Item_GetItemBySlot($l_i_Bag, $l_i_Slot)
			If Leveler_IsMerchantSellDrop($l_p_Item) Then $l_i_Count += 1
		Next
	Next
	Return $l_i_Count
EndFunc

; Once per outpost visit, sell merchant-sellable drops. Materials and equipped gear stay.
; Full bags sell again even if this visit already sold, so later loot can be picked up.
Func Leveler_MaybeSellWhiteDrops()
	If Not Leveler_WantsAutoSell() Then Return True
	If Not Leveler_IsOutpost() Or Map_GetInstanceInfo("IsLoading") Then
		$g_i_WhiteSellMap = -1
		Return True
	EndIf
	If Map_GetMapID() = $MAP_SEITUNG Then Leveler_LeaveSeitungSpawn()
	If $g_i_WhiteSellMap = Map_GetMapID() And Not Leveler_InventoryIsFull() Then Return True

	Local $l_ai_Ids[32]
	Local $l_i_Bag, $l_i_Slot, $l_p_Item, $l_i_Count = 0
	For $l_i_Bag = 1 To 4
		If Item_GetBagPtr($l_i_Bag) = 0 Then ContinueLoop
		For $l_i_Slot = 1 To Item_GetBagInfo($l_i_Bag, "Slots")
			$l_p_Item = Item_GetItemBySlot($l_i_Bag, $l_i_Slot)
			If Not Leveler_IsMerchantSellDrop($l_p_Item) Then ContinueLoop
			If $l_i_Count >= UBound($l_ai_Ids) Then ReDim $l_ai_Ids[$l_i_Count + 16]
			$l_ai_Ids[$l_i_Count] = Item_GetItemInfoByPtr($l_p_Item, "ItemID")
			$l_i_Count += 1
		Next
	Next
	If $l_i_Count = 0 Then
		$g_i_WhiteSellMap = Map_GetMapID()
		Return True
	EndIf

	Local $l_i_Merchant = Leveler_FindTownMerchant()
	If $l_i_Merchant = 0 Then
		Out("[Sell] No merchant in this outpost yet. Drops stay in the bags.")
		Return True
	EndIf

	Out("[Sell] Selling " & $l_i_Count & " drop(s)")
	If Not Leveler_MoveTo(Agent_GetAgentInfo($l_i_Merchant, "X"), Agent_GetAgentInfo($l_i_Merchant, "Y"), False) Then
		Out("[Sell] Could not reach the merchant")
		Return True
	EndIf
	$l_i_Merchant = Leveler_FindTownMerchant()
	If $l_i_Merchant = 0 Then Return True
	Agent_ChangeTarget($l_i_Merchant)
	Sleep(150)
	Agent_GoNPC($l_i_Merchant)
	If Not Leveler_WaitForMerchantWindow(5000) Then
		Agent_GoNPC($l_i_Merchant)
		If Not Leveler_WaitForMerchantWindow(4000) Then
			Out("[Sell] Merchant window did not open")
			Return True
		EndIf
	EndIf

	Local $l_i_Sold = 0
	Local $i
	For $i = 0 To $l_i_Count - 1
		$l_p_Item = Item_GetItemPtr($l_ai_Ids[$i])
		If Not Leveler_IsMerchantSellDrop($l_p_Item) Then ContinueLoop
		If Merchant_SellItem($l_ai_Ids[$i]) Then
			$l_i_Sold += 1
			Sleep(200)
		EndIf
	Next
	If Leveler_CountMerchantSellDrops() = 0 Or Not Leveler_InventoryIsFull() Then
		$g_i_WhiteSellMap = Map_GetMapID()
	EndIf
	If Not Leveler_InventoryIsFull() Then $g_b_LootFullLogged = False
	Out("[Sell] Sold " & $l_i_Sold & " drop(s)")
	Return True
EndFunc

#EndRegion Gadgets

#Region Spirit Rifts
; Zen Daijun rift interrupt while pathing.

; Pathfinder callback: interrupt nearby Spirit Rift casts.
Func Leveler_InterruptSpiritRifts()
	If Map_GetMapID() <> $MAP_ZEN_OP Then Return
	If $g_h_RiftCooldown <> 0 And TimerDiff($g_h_RiftCooldown) < 1000 Then Return

	Local $l_i_Max = Agent_GetMaxAgents()
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		If Agent_GetAgentInfo($i, "IsDead") Then ContinueLoop
		If Agent_GetAgentInfo($i, "Allegiance") <> $GC_I_ALLEGIANCE_ENEMY Then ContinueLoop
		If Agent_GetAgentInfo($i, "Skill") <> $SKILL_SPIRIT_RIFT Then ContinueLoop

		Local $l_ai_Skills[4] = [$SKILL_CRY_OF_FRUSTRATION, $SKILL_POWER_DRAIN, $SKILL_SIGNET_OF_DISRUPTION, $SKILL_LEECH_SIGNET]
		For $s = 0 To 3
			Local $l_i_Slot = Skill_GetSlotByID($l_ai_Skills[$s])
			If $l_i_Slot > 0 Then
				Agent_ChangeTarget($i)
				Skill_UseSkill($l_i_Slot, $i)
				$g_h_RiftCooldown = TimerInit()
				Return
			EndIf
		Next
	Next
EndFunc

; Open the first agent with this model and send a dialog.
Func Leveler_TalkModel($a_i_Model, $a_i_Dialog)
	Local $l_i_Npc = Leveler_GetAgentByModel($a_i_Model)
	If $l_i_Npc = 0 Then $l_i_Npc = Leveler_GetNearestNPC(400)
	If $l_i_Npc = 0 Then
		Out("[Move] No NPC for model " & $a_i_Model)
		Return False
	EndIf
	Agent_GoNPC($l_i_Npc)
	Sleep(800)
	Ui_Dialog($a_i_Dialog)
	Sleep(600)
	Return True
EndFunc
#EndRegion Spirit Rifts

#Region Cinematic
; Skip every cinematic. First-time videos can be skipped. Henchmen and heroes vote yes.

; Wine can report a live cinematic pointer that is actually null. Do not treat that as a video.
Func Leveler_InCinematic()
	Local $l_p_Ptr = Game_GetGameInfo("Cinematic")
	If $l_p_Ptr = 0 Then Return False
	If Memory_Read($l_p_Ptr) = 0 And Memory_Read($l_p_Ptr + 0x4) = 0 Then Return False
	Return True
EndFunc

; True while a cinematic is on screen and the client is not loading.
; Uses Leveler_InCinematic so a null Wine pointer is not read as a video.
Func Leveler_PlayingCinematic()
	If Map_GetInstanceInfo("IsLoading") Then Return False
	Return Leveler_InCinematic()
EndFunc

; Send one skip vote. True while the cinematic is still playing.
Func Leveler_SkipCinematic()
	If Not Leveler_PlayingCinematic() Then
		$g_b_CinematicSkipLogged = False
		Return False
	EndIf
	If $g_h_CinematicSkip <> 0 And TimerDiff($g_h_CinematicSkip) < 250 Then Return True
	Cinematic_SkipCinematic()
	$g_h_CinematicSkip = TimerInit()
	If Not $g_b_CinematicSkipLogged Then
		Out("[Move] Skipping cinematic")
		$g_b_CinematicSkipLogged = True
	EndIf
	Return True
EndFunc

; True on the known cinematic map ids used after the scrying pool.
Func Leveler_OnCinematicMap()
	Local $l_i_Map = Map_GetMapID()
	If $l_i_Map >= 679 And $l_i_Map <= 685 Then Return True
	If $l_i_Map = 689 Or $l_i_Map = 694 Then Return True
	Return False
EndFunc

; Wait for a cinematic to start, then keep skipping until it ends.
Func Leveler_WaitCinematic($a_i_StartTimeout = 8000, $a_i_PlayTimeout = 240000)
	Local $l_h_Timer = TimerInit()
	Local $l_b_Saw = False
	While TimerDiff($l_h_Timer) < $a_i_StartTimeout
		If $g_b_LevelerPaused Then Return False
		If Leveler_PlayingCinematic() Or Leveler_OnCinematicMap() Then
			$l_b_Saw = True
			ExitLoop
		EndIf
		Sleep(150)
	WEnd
	If Not $l_b_Saw Then Return True

	; The skip vote is accepted a moment after the cinematic starts.
	Other_PingSleep(1500)
	$l_h_Timer = TimerInit()
	While Leveler_PlayingCinematic() Or Map_GetInstanceInfo("IsLoading") Or Leveler_OnCinematicMap()
		If $g_b_LevelerPaused Then Return False
		If TimerDiff($l_h_Timer) > $a_i_PlayTimeout Then
			Out("[Move] Cinematic skip timed out")
			Return False
		EndIf
		Leveler_SkipCinematic()
		Sleep(250)
	WEnd
	Out("[Move] Cinematic skipped")
	Sleep(500)
	Return True
EndFunc

; After a mission fight, keep sending skip until the end cinematic ends or the map changes.
; The Lost Boy cinematic after the Diseased Minister can stay on screen while the
; cinematic flag already reads clear, so this does not wait on that flag.
Func Leveler_SkipEndCinematic($a_i_StartMap, $a_i_Timeout = 120000)
	Out("[Move] Fight complete. Skipping the end cinematic.")
	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < $a_i_Timeout
		If $g_b_LevelerPaused Then Return False
		If Map_GetMapID() <> $a_i_StartMap Then Return True
		If Map_GetInstanceInfo("IsLoading") Then Return True
		Cinematic_SkipCinematic()
		Sleep(250)
	WEnd
	Out("[Move] End cinematic skip wait finished on map " & Map_GetMapID())
	Return True
EndFunc
#EndRegion Cinematic

#Region Scrying Pool
; Eye of the North pool gadget / living agent.

; Model 5959 may be living or gadget. Do not match ExtraType (garbage on other agents).
Func Leveler_GetScryingPool()
	Local $l_i_Best = 0
	Local $l_f_Best = 999999
	Local $l_i_Max = Agent_GetMaxAgents()
	Local $i
	For $i = 1 To $l_i_Max - 1
		If Agent_GetAgentPtr($i) = 0 Then ContinueLoop
		Local $l_i_Model = Number(Agent_GetAgentInfo($i, "PlayerNumber"))
		Local $l_i_GadgetID = Number(Agent_GetAgentInfo($i, "GadgetID"))
		Local $l_b_Gadget = Agent_GetAgentInfo($i, "IsGadgetType")
		If $l_i_Model <> $MODEL_EOTN_POOL And Not ($l_b_Gadget And $l_i_GadgetID = $MODEL_EOTN_POOL) Then ContinueLoop
		Local $l_f_Dist = Agent_GetDistanceToXY($EOTN_POOL_TILE_X, $EOTN_POOL_TILE_Y, $i)
		If $l_f_Dist < $l_f_Best Then
			$l_f_Best = $l_f_Dist
			$l_i_Best = $i
		EndIf
	Next
	If $l_i_Best <> 0 Then Return $l_i_Best
	$l_i_Best = Leveler_GetNearestGadgetAt($EOTN_POOL_TILE_X, $EOTN_POOL_TILE_Y, 350)
	If $l_i_Best <> 0 Then Return $l_i_Best
	Return Leveler_GetNearestGadgetAt($EOTN_POOL_X, $EOTN_POOL_Y, 350)
EndFunc

; Target an agent and wait until the client reports that target.
Func Leveler_SelectAgent($a_i_Agent, $a_i_Timeout = 6000)
	If $a_i_Agent = 0 Then Return False
	Local $l_i_Id = Number(Agent_GetAgentInfo($a_i_Agent, "ID"))
	If $l_i_Id = 0 Then $l_i_Id = Number($a_i_Agent)
	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < $a_i_Timeout
		If $g_b_LevelerPaused Then Return False
		Agent_ChangeTarget($l_i_Id)
		Sleep(250)
		Local $l_i_Cur = Number(Agent_GetCurrentTarget())
		If $l_i_Cur = $l_i_Id Or $l_i_Cur = Number($a_i_Agent) Then Return True
		Agent_ChangeTarget($a_i_Agent)
		Sleep(250)
		$l_i_Cur = Number(Agent_GetCurrentTarget())
		If $l_i_Cur = $l_i_Id Or $l_i_Cur = Number($a_i_Agent) Then Return True
	WEnd
	Out("[Move] Did not select pool agent " & $a_i_Agent & " id " & $l_i_Id & " (current " & Agent_GetCurrentTarget() & ", rejects " & Agent_GetTargetRejectCount() & ")")
	Return False
EndFunc

; True once the pool vision has started: cinematic, cinematic map, or leaving the Hall.
Func Leveler_PoolVisionStarted()
	If Leveler_PlayingCinematic() Then Return True
	If Leveler_OnCinematicMap() Then Return True
	If Map_GetMapID() <> $MAP_HOM Then Return True
	If Map_GetInstanceInfo("IsLoading") Then Return True
	Return False
EndFunc

; Quest pages can sit in front of the pool buttons. Then 0x64C Look deep, then 0x64E.
Func Leveler_SendScryingPoolDialogs()
	Local $l_i_Page
	For $l_i_Page = 1 To 3
		If Leveler_PoolVisionStarted() Then Return True
		Out("[Move] Sending 0x839104 pool page " & $l_i_Page)
		Game_Dialog($DIALOG_DESTROYERS_STEP1)
		Sleep(800)
	Next
	If Leveler_PoolVisionStarted() Then Return True
	Out("[Move] Sending 0x64C for Look deep into the pool")
	Game_Dialog($DIALOG_POOL_LOOK_DEEP)
	Sleep(1000)
	If Leveler_PoolVisionStarted() Then Return True
	Out("[Move] Sending 0x64E to keep looking")
	Game_Dialog($DIALOG_POOL_EYES_OPEN)
	Sleep(700)
	Return Leveler_PoolVisionStarted()
EndFunc

; Stand on the pool tile, select it, interact, then send 0x64C.
Func Leveler_UseScryingPool()
	Out("[Move] Walking to the scrying pool tile")
	Leveler_MoveTo($EOTN_POOL_TILE_X, $EOTN_POOL_TILE_Y, False)
	Local $l_i_Pool = Leveler_GetScryingPool()
	If $l_i_Pool = 0 Then
		Leveler_MoveTo($EOTN_POOL_X, $EOTN_POOL_Y, False)
		$l_i_Pool = Leveler_GetScryingPool()
	EndIf
	If $l_i_Pool = 0 Then
		$l_i_Pool = Leveler_GetNearestGadget(400)
	EndIf
	If $l_i_Pool = 0 Then
		Out("[Move] Scrying pool was not found")
		Return False
	EndIf

	Local $l_i_Id = Number(Agent_GetAgentInfo($l_i_Pool, "ID"))
	If $l_i_Id = 0 Then $l_i_Id = Number($l_i_Pool)
	Local $l_f_X = Agent_GetAgentInfo($l_i_Pool, "X")
	Local $l_f_Y = Agent_GetAgentInfo($l_i_Pool, "Y")

	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < 20000
		If $g_b_LevelerPaused Then Return False
		If Agent_GetDistance($l_i_Pool) < 180 Then ExitLoop
		Map_Move($l_f_X, $l_f_Y, 20)
		Sleep(250)
		$l_i_Pool = Leveler_GetScryingPool()
		If $l_i_Pool = 0 Then $l_i_Pool = Leveler_GetNearestGadget(400)
		If $l_i_Pool = 0 Then ExitLoop
		$l_f_X = Agent_GetAgentInfo($l_i_Pool, "X")
		$l_f_Y = Agent_GetAgentInfo($l_i_Pool, "Y")
		$l_i_Id = Number(Agent_GetAgentInfo($l_i_Pool, "ID"))
		If $l_i_Id = 0 Then $l_i_Id = Number($l_i_Pool)
	WEnd

	If Not Leveler_SelectAgent($l_i_Pool) Then Return False

	If Agent_GetAgentInfo($l_i_Pool, "IsGadgetType") Then
		Agent_GoSignpost($l_i_Id)
	Else
		Agent_GoNPC($l_i_Id)
	EndIf
	Sleep(800)
	If Number(Agent_GetCurrentTarget()) <> $l_i_Id Then Agent_ChangeTarget($l_i_Id)
	If Agent_GetAgentInfo($l_i_Pool, "IsGadgetType") Then
		Agent_GoNPC($l_i_Id)
	Else
		Agent_GoSignpost($l_i_Id)
	EndIf
	Sleep(1000)
	Local $l_i_Attempt
	For $l_i_Attempt = 1 To 2
		Leveler_SendScryingPoolDialogs()
		Local $l_h_Vision = TimerInit()
		While TimerDiff($l_h_Vision) < 8000
			If $g_b_LevelerPaused Then Return False
			If Leveler_PoolVisionStarted() Then
				Out("[Move] Scrying pool vision started")
				Return True
			EndIf
			Sleep(200)
		WEnd
		Out("[Move] Scrying pool vision did not start after attempt " & $l_i_Attempt)
		If $l_i_Attempt = 1 Then
			If Not Leveler_SelectAgent($l_i_Pool) Then Return False
			If Agent_GetAgentInfo($l_i_Pool, "IsGadgetType") Then
				Agent_GoSignpost($l_i_Id)
			Else
				Agent_GoNPC($l_i_Id)
			EndIf
			Sleep(1000)
		EndIf
	Next
	Return False
EndFunc

; Character level from the player agent, then the world context.
Func Leveler_PlayerLevel()
	Local $l_i_Level = Agent_GetAgentInfo(-2, "Level")
	If $l_i_Level = 0 Then $l_i_Level = World_GetWorldInfo("Level")
	Return $l_i_Level
EndFunc
#EndRegion Scrying Pool

#Region Map Ready
; Client load, disconnect, and outpost waits.

; Walk a list of [X,Y] points. In KilroyMode, handle KO between points.
Func Leveler_FollowCoords(ByRef $a_af_Path, $a_b_Combat = False)
	Local $l_i_StartMap = Map_GetMapID()
	Local $i
	For $i = 0 To UBound($a_af_Path) - 1
		If $g_b_LevelerPaused Then Return False
		If Leveler_IsWiped() Then Return False
		If $g_b_KilroyMode Then Leveler_HandleKilroyDeath()
		If Map_GetMapID() <> $l_i_StartMap Then Return True
		Leveler_MoveTo($a_af_Path[$i][0], $a_af_Path[$i][1], $a_b_Combat)
	Next
	Return Not Leveler_IsWiped()
EndFunc

; Outpost click-move. Pathfinder on Eye of the North stops short of the Hall portal.
Func Leveler_OutpostMove($a_f_X, $a_f_Y, $a_i_ExitMap = 0, $a_i_Timeout = 45000)
	$g_i_OutpostUnstickTries = 0
	Leveler_OutpostStuckReset()
	Local $l_i_StartMap = Map_GetMapID()
	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < $a_i_Timeout
		If $g_b_LevelerPaused Then Return False
		If Leveler_SkipCinematic() Then
			Sleep(250)
			ContinueLoop
		EndIf
		Local $l_i_Map = Map_GetMapID()
		If $a_i_ExitMap <> 0 And $l_i_Map = $a_i_ExitMap Then Return True
		If $l_i_Map <> $l_i_StartMap Then Return True
		If Agent_GetDistanceToXY($a_f_X, $a_f_Y) < $LEVELER_ARRIVE_RANGE Then Return True
		If Leveler_OutpostUnstickIfNeeded() Then
			$l_h_Timer = TimerInit()
			ContinueLoop
		EndIf
		Map_Move($a_f_X, $a_f_Y, 0)
		Sleep(250)
	WEnd
	If $a_i_ExitMap <> 0 And Map_GetMapID() = $a_i_ExitMap Then Return True
	Return Agent_GetDistanceToXY($a_f_X, $a_f_Y) < $LEVELER_ARRIVE_RANGE
EndFunc

; Sleep in 250 ms slices, aborting on pause/wipe or handling a Kilroy KO.
Func Leveler_WaitMs($a_i_Ms)
	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < $a_i_Ms
		If $g_b_LevelerPaused Then Return False
		If Leveler_IsWiped() And Not $g_b_KilroyMode Then Return False
		If Leveler_SkipCinematic() Then
			Sleep(250)
			ContinueLoop
		EndIf
		If $g_b_KilroyMode Then Leveler_HandleKilroyDeath()
		Leveler_ConsumableTick()
		Leveler_SummonTick()
		If Leveler_ShouldFightHere() Then Leveler_CombatTick()
		Sleep(50)
	WEnd
	Return True
EndFunc

; Turn combat on and wait the given milliseconds.
Func Leveler_CombatBurst($a_i_Ms)
	Return Leveler_WaitMs($a_i_Ms)
EndFunc

; Wait until Map_GetMapID equals the target.
; Lion's Arch accepts map 55 and the Wintersday map 809.
Func Leveler_WaitForMap($a_i_MapID, $a_i_Timeout = 45000)
	If Leveler_IsLionsArchMap($a_i_MapID) Then
		Local $l_h_Timer = TimerInit()
		While TimerDiff($l_h_Timer) < $a_i_Timeout
			If Leveler_IsLionsArchMap() And Not Map_GetInstanceInfo("IsLoading") Then Return Leveler_WaitUntilMapReady()
			Sleep(200)
		WEnd
		If Leveler_IsLionsArchMap() Then Return Leveler_WaitUntilMapReady()
		Out("[Move] Timed out waiting for Lion's Arch (still " & Map_GetMapID() & ")")
		Return False
	EndIf
	If Leveler_IsKamadanMap($a_i_MapID) Then
		Local $l_h_Kamadan = TimerInit()
		While TimerDiff($l_h_Kamadan) < $a_i_Timeout
			If Leveler_IsKamadanMap() And Not Map_GetInstanceInfo("IsLoading") Then Return Leveler_WaitUntilMapReady()
			Sleep(200)
		WEnd
		If Leveler_IsKamadanMap() Then Return Leveler_WaitUntilMapReady()
		Out("[Move] Timed out waiting for Kamadan (still " & Map_GetMapID() & ")")
		Return False
	EndIf
	If Map_GetMapID() <> $a_i_MapID Then
		If Not Map_WaitMapLoading($a_i_MapID, -1, $a_i_Timeout) Then Return False
	EndIf
	If Map_GetMapID() <> $a_i_MapID Then Return False
	; Map id can match while the instance is still loading. Cache only after it can fight.
	Return Leveler_WaitUntilMapReady()
EndFunc

; After a disconnect the client can sit on a loading / zero map. Wait until we can act.
Func Leveler_ClientIsReady()
	If Map_GetMapID() <= 0 Then Return False
	If Map_GetInstanceInfo("IsLoading") Then Return False
	If Agent_GetAgentPtr(-2) = 0 Then Return False
	If Agent_GetAgentInfo(-2, "X") = 0 And Agent_GetAgentInfo(-2, "Y") = 0 Then Return False
	Return True
EndFunc

; True when the map ID is gone or the player agent pointer is missing.
Func Leveler_ClientDisconnected()
	If Map_GetMapID() <= 0 Then Return True
	If Agent_GetAgentPtr(-2) = 0 And Not Map_GetInstanceInfo("IsLoading") Then Return True
	Return False
EndFunc

; Drop the old path and continue from the live character XY after a reconnect.
Func Leveler_ResumeFromCurrentPosition()
	Pathfinder_Shutdown()
	$g_b_UAIReady = False
	$g_i_LastUAIMap = 0
	If Not Leveler_ClientIsReady() Then Return False
	Local $l_i_Map = Map_GetMapID()
	Local $l_f_X = Agent_GetAgentInfo(-2, "X")
	Local $l_f_Y = Agent_GetAgentInfo(-2, "Y")
	Out("[Recover] Connection resumed. Map " & $l_i_Map & "  Pos " & Round($l_f_X) & ", " & Round($l_f_Y) & ". Continuing from here.")
	Sleep(2000)
	If Not Leveler_CacheIfFightMap() Then Return False
	$g_b_ConnectionLost = False
	Return True
EndFunc

; Wait until the client can act, resuming from XY after a reconnect.
Func Leveler_WaitUntilMapReady($a_i_Timeout = 45000)
	Local $l_b_Dropped = Leveler_ClientDisconnected()
	If $l_b_Dropped Then $g_b_ConnectionLost = True
	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < $a_i_Timeout
		If $g_b_LevelerPaused Then Return False
		If Leveler_SkipCinematic() Then
			Sleep(250)
			ContinueLoop
		EndIf
		If Leveler_ClientDisconnected() Then $g_b_ConnectionLost = True
		If Leveler_ClientIsReady() Then
			If $g_b_ConnectionLost Then Return Leveler_ResumeFromCurrentPosition()
			If Not Leveler_WaitForLivePosition() Then Return False
			Return Leveler_CacheIfFightMap()
		EndIf
		Sleep(250)
	WEnd
	If Leveler_ClientIsReady() Then
		If $g_b_ConnectionLost Then Return Leveler_ResumeFromCurrentPosition()
		If Not Leveler_WaitForLivePosition() Then Return False
		Return Leveler_CacheIfFightMap()
	EndIf
	Return False
EndFunc
#EndRegion Map Ready

#Region Punch Out
; Kilroy / Fronis instance and brass knuckles.

Func Leveler_IsPunchoutMap($a_i_Map = 0)
	If $a_i_Map = 0 Then $a_i_Map = Map_GetMapID()
	Return $a_i_Map = $MAP_KILROY Or $a_i_Map = $MAP_FRONIS
EndFunc

; Wait until Punch the Clown has finished loading.
Func Leveler_WaitKilroyInstance($a_i_Timeout = 45000)
	Return Leveler_WaitPunchoutInstance($MAP_KILROY, $a_i_Timeout)
EndFunc

; Wait until a punch-out map is loaded and the client is ready.
Func Leveler_WaitPunchoutInstance($a_i_MapID, $a_i_Timeout = 45000)
	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < $a_i_Timeout
		If $g_b_LevelerPaused Then Return False
		If Map_GetMapID() = $a_i_MapID And Not Map_GetInstanceInfo("IsLoading") And Not Map_GetInstanceInfo("IsOutpost") And Leveler_ClientIsReady() Then Return True
		Sleep(200)
	WEnd
	Return Map_GetMapID() = $a_i_MapID And Not Map_GetInstanceInfo("IsLoading") And Not Map_GetInstanceInfo("IsOutpost") And Leveler_ClientIsReady()
EndFunc

; Same equip path as the Clairvoyant Staff: wait for bags, then Leveler_EquipModel.
Func Leveler_EquipBrassKnuckles()
	If Not Leveler_IsPunchoutMap() Then
		Out("[Kilroy] Brass knuckles wait until the punch-out map is loaded")
		Return False
	EndIf
	If Leveler_IsModelEquipped($MODEL_BRASS_KNUCKLES) Then
		Out("[Kilroy] Brass knuckles already equipped")
		Return True
	EndIf
	; Granted on Punch the Clown load — same wait used after crafting the staff.
	If Not Leveler_WaitForBagModel($MODEL_BRASS_KNUCKLES, 20000) Then
		Out("[Kilroy] Brass knuckles (24897) did not appear in bags")
		Return False
	EndIf
	Out("[Kilroy] Equipping brass knuckles via Leveler_EquipModel(24897)")
	Return Leveler_EquipModel($MODEL_BRASS_KNUCKLES)
EndFunc

; UtilityAI brawling skills (API/Plugins/UtilityAI + GwAu3_Const_Skill):
; BRAWLING, BLOCK, JAB1/2, STRAIGHT_RIGHT, HOOK1/2, UPPERCUT, COMBO_PUNCH, HEADBUTT, STAND_UP.
Func Leveler_IsBrawlingSkillID($a_i_SkillID)
	Return $a_i_SkillID >= $GC_I_SKILL_ID_BRAWLING And $a_i_SkillID <= $GC_I_SKILL_ID_STAND_UP
EndFunc

; True when the live bar has Stand Up or another brawling skill.
Func Leveler_HasBrawlingBar()
	If Skill_GetSkillbarInfo(8, "SkillID") = $GC_I_SKILL_ID_STAND_UP Then Return True
	Local $i
	For $i = 1 To 7
		If Leveler_IsBrawlingSkillID(Skill_GetSkillbarInfo($i, "SkillID")) Then Return True
	Next
	Return False
EndFunc

; After Cache_SkillBar: read UAI static IDs, find STAND UP + fight slots (Punch_Out order).
Func Leveler_ResolveKilroySlotsFromCache()
	$g_i_KilroyStandUpSlot = 0
	$g_ai_KilroyFightSlots[0] = 0

	Local $i
	For $i = 1 To 8
		Local $l_i_ID = UAI_GetStaticSkillInfo($i, $GC_UAI_STATIC_SKILL_SkillID)
		If $l_i_ID = 0 Then $l_i_ID = Skill_GetSkillbarInfo($i, "SkillID")
		If $l_i_ID = $GC_I_SKILL_ID_STAND_UP Then
			$g_i_KilroyStandUpSlot = $i
			ExitLoop
		EndIf
	Next
	If $g_i_KilroyStandUpSlot = 0 Then $g_i_KilroyStandUpSlot = 8

	; Punch_Out_Farm / Kilroy.au3 cast order: slots 1,2,3,5,6,4 (skip STAND UP).
	Local $l_ai_Order[6] = [1, 2, 3, 5, 6, 4]
	Local $l_i_Count = 0
	For $i = 0 To 5
		Local $l_i_Slot = $l_ai_Order[$i]
		Local $l_i_ID = UAI_GetStaticSkillInfo($l_i_Slot, $GC_UAI_STATIC_SKILL_SkillID)
		If $l_i_ID = 0 Then $l_i_ID = Skill_GetSkillbarInfo($l_i_Slot, "SkillID")
		If Not Leveler_IsBrawlingSkillID($l_i_ID) Then ContinueLoop
		If $l_i_ID = $GC_I_SKILL_ID_STAND_UP Then ContinueLoop
		$l_i_Count += 1
		$g_ai_KilroyFightSlots[$l_i_Count] = $l_i_Slot
	Next
	$g_ai_KilroyFightSlots[0] = $l_i_Count
	Return $l_i_Count > 0
EndFunc

; Cache_SkillBar() from UtilityAI, then resolve brawling slots from the static cache.
Func Leveler_PrepareKilroyCombat()
	$g_b_UAIReady = False
	$g_i_LastUAIMap = 0
	$g_ai_KilroyFightSlots[0] = 0
	If Not Leveler_WaitBrawlingBar() Then
		Out("[Kilroy] Brawling skills are not on the bar yet")
		Return False
	EndIf

	; UtilityAI only: Cache_SkillBar (binds CanUse_Brawling* / BestTarget_Brawling*).
	If Not Leveler_CacheUtilityAIForMap(Map_GetMapID()) Then
		Out("[Kilroy] Cache_SkillBar failed")
		Return False
	EndIf
	If Not Leveler_ResolveKilroySlotsFromCache() Then
		Out("[Kilroy] No brawling fight skills in UtilityAI skill-bar cache")
		Return False
	EndIf

	Return True
EndFunc

; Wait until the punch-out brawling bar replaces the normal bar.
Func Leveler_WaitBrawlingBar($a_i_Timeout = 8000)
	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < $a_i_Timeout
		If $g_b_LevelerPaused Then Return False
		If Leveler_HasBrawlingBar() Then Return True
		Sleep(200)
	WEnd
	Return Leveler_HasBrawlingBar()
EndFunc

; Enemy filter for punch-out brawling (Allegiance enemy, living). Destroyers are ignored.
Func Leveler_KilroyEnemyFilter($a_p_Agent)
	If Agent_GetAgentInfo($a_p_Agent, "Allegiance") <> $GC_I_ALLEGIANCE_ENEMY Then Return False
	If Agent_GetAgentInfo($a_p_Agent, "HP") <= 0 Then Return False
	If Agent_GetAgentInfo($a_p_Agent, "IsDead") Then Return False
	If Leveler_IsDestroyer($a_p_Agent) Then Return False
	Return True
EndFunc

; Nearest living enemy in punch-out range.
Func Leveler_KilroyNearestFoe($a_i_Range = 1500)
	Return GetAgents(-2, $a_i_Range, $GC_I_AGENT_TYPE_LIVING, 1, "Leveler_KilroyEnemyFilter")
EndFunc

; How many living enemies are inside punch-out range.
Func Leveler_KilroyFoeCount($a_i_Range = 1200)
	Return GetAgents(-2, $a_i_Range, $GC_I_AGENT_TYPE_LIVING, 0, "Leveler_KilroyEnemyFilter")
EndFunc

; UAI_CanUse checks recharge and adrenaline. CanUse_Brawling* then holds the jabs
; while Straight Right or a finisher is ready, so the rest of the bar gets used.
Func Leveler_KilroyUseSkill($a_i_Slot, $a_v_Target = -2, $a_i_Range = 300)
	If Agent_GetAgentInfo(-2, "IsDead") Then Return False
	Leveler_UAI_RefreshSkillCache()
	If Not UAI_CanUse($a_i_Slot) Then Return False
	If $a_i_Slot >= 1 And $a_i_Slot <= 8 And $g_as_CanUseCache[$a_i_Slot] <> "" Then
		If Not Call($g_as_CanUseCache[$a_i_Slot]) Then Return False
	EndIf
	Return Leveler_UAI_UseSkillEx($a_i_Slot, $a_v_Target, $a_i_Range)
EndFunc

; The skillbar array entry moves when the character is knocked down. Re-find it without wiping CanUse.
Func Leveler_RebindSkillbarPtr()
	Local $l_p_Array = World_GetWorldInfo("SkillbarArray")
	Local $l_i_Size = World_GetWorldInfo("SkillbarArraySize")
	If $l_p_Array = 0 Or $l_i_Size = 0 Then Return False
	Local $l_i_MyID = Agent_GetMyID()
	Local $i
	For $i = 0 To $l_i_Size - 1
		Local $l_p_Ptr = $l_p_Array + (0xBC * $i)
		If Memory_Read($l_p_Ptr, "long") = $l_i_MyID Then
			$g_p_StaticSkillbarPtr = $l_p_Ptr
			Return True
		EndIf
	Next
	Return False
EndFunc

; True when the cached skill IDs and CanUse names still match the live bar.
Func Leveler_KilroyCacheMatchesBar()
	If Not $g_b_UAIReady Or $g_p_StaticSkillbarPtr = 0 Then Return False
	If Memory_Read($g_p_StaticSkillbarPtr, "long") <> Agent_GetMyID() Then Return False
	Local $i
	For $i = 1 To 8
		Local $l_i_Live = Skill_GetSkillbarInfo($i, "SkillID")
		If $l_i_Live <> UAI_GetStaticSkillInfo($i, $GC_UAI_STATIC_SKILL_SkillID) Then Return False
		If $l_i_Live <> 0 And $g_as_CanUseCache[$i] = "" Then Return False
	Next
	Return True
EndFunc

; Rebuild the brawling cache only once the skills are back on the bar. An empty downed bar must not wipe it.
Func Leveler_EnsureKilroySkillCache()
	Leveler_RebindSkillbarPtr()
	If Leveler_KilroyCacheMatchesBar() Then
		UAI_CacheDynamicSkillbarInfo()
		Return True
	EndIf
	If Not Leveler_HasBrawlingBar() Then Return False
	If Not Leveler_CacheSkillBarNow() Then Return False
	$g_i_LastUAIMap = Map_GetMapID()
	$g_b_UAIReady = True
	Leveler_ResolveKilroySlotsFromCache()
	UAI_CacheDynamicSkillbarInfo()
	Out("[Kilroy] Skill cache restored")
	Return True
EndFunc

; Energy at 0: skill 8 until the bar is 100% of MaxEnergy. The maximum grows as foes die.
Func Leveler_KilroyRecoverTick()
	If Map_GetInstanceInfo("IsLoading") Then Return False
	; Stand Up belongs to the punch-out instance. A downed return to Gunnar's Hold must not keep skill 8 going while the Kilroy path resumes.
	If Not Leveler_IsPunchoutMap() Then
		$g_b_KilroyRecovery = False
		Return False
	EndIf

	Local $l_f_Energy = Agent_GetAgentInfo(-2, "CurrentEnergy")
	Local $l_f_MaxEnergy = Agent_GetAgentInfo(-2, "MaxEnergy")
	Local $l_b_EnergyFull = ($l_f_MaxEnergy > 0 And $l_f_Energy >= $l_f_MaxEnergy) Or Agent_GetAgentInfo(-2, "EnergyPercent") >= 1

	If $l_f_Energy <= 0 And Not $g_b_KilroyRecovery Then
		$g_b_KilroyRecovery = True
		Out("[Kilroy] Energy is 0. Using skill 8 until energy is 100% (" & $l_f_MaxEnergy & ").")
	EndIf
	If Not $g_b_KilroyRecovery Then Return False

	; Keep the dynamic recharge/adrenaline cache on the live skillbar while downed.
	Leveler_RebindSkillbarPtr()
	If $g_p_StaticSkillbarPtr <> 0 Then UAI_CacheDynamicSkillbarInfo()

	If $l_b_EnergyFull Then
		$g_b_KilroyRecovery = False
		Leveler_EnsureKilroySkillCache()
		Out("[Kilroy] Energy is 100% (" & Round($l_f_Energy, 1) & "/" & $l_f_MaxEnergy & "). Stood up. Continuing combat.")
		Return False
	EndIf

	Skill_UseSkill(8, -2)
	Return True
EndFunc

; One pass of Punch_Out_Farm Brawling_Fight: stand up, close to 150, then slots 1, 2, 3, 5, 6, 4.
Func Leveler_KilroyCombatTick($a_i_Range = 1500, $a_b_Chase = True)
	If Map_GetInstanceInfo("IsLoading") Then Return False
	If Not Leveler_IsPunchoutMap() Then Return False
	; Energy at 0: skill 8 until the bar is 100%, then slots 1, 2, 3, 5, 6, 4.
	If Leveler_KilroyRecoverTick() Then Return True

	If Not Leveler_EnsureKilroySkillCache() Then
		If $g_b_UAIReady And Not Leveler_HasBrawlingBar() Then Return True
		If Not Leveler_PrepareKilroyCombat() Then Return False
	EndIf

	Local $l_p_Target = Leveler_KilroyNearestFoe($a_i_Range)
	If $l_p_Target = 0 Then Return False
	Local $l_i_Target = Agent_ConvertID($l_p_Target)
	If $l_i_Target = 0 Then Return False

	Local $l_f_Dist = Agent_GetDistance($l_i_Target, Agent_GetMyID())
	If $l_f_Dist > 150 Then
		Agent_ChangeTarget($l_p_Target)
		Agent_Attack($l_p_Target)
		Sleep(250)
		$l_f_Dist = Agent_GetDistance($l_i_Target, Agent_GetMyID())
		If $a_b_Chase And $l_f_Dist > 200 Then
			Map_Move(Agent_GetAgentInfo($l_i_Target, "X"), Agent_GetAgentInfo($l_i_Target, "Y"), 0)
		EndIf
		Return True
	EndIf

	If $l_f_Dist >= 300 Then Return True

	UAI_UpdateAgentCache($a_i_Range)
	Leveler_UAI_RefreshSkillCache()
	; Auto-attack sets the skill-bar cast flag and only builds adrenaline. Skills still have to go out.
	If Not Leveler_UAI_GetIsIdle(-2) Then Return True
	If Agent_GetAgentInfo($l_p_Target, "HP") <= 0 Then Return True

	If Agent_GetCurrentTarget() <> $l_i_Target Then
		Agent_ChangeTarget($l_p_Target)
		Agent_Attack($l_p_Target)
		Sleep(250)
	EndIf

	Local $l_ai_Order[6] = [1, 2, 3, 5, 6, 4]
	Local $l_i_Count = $g_ai_KilroyFightSlots[0]
	Local $i
	If $l_i_Count > 0 Then
		For $i = 1 To $l_i_Count
			If Leveler_KilroyUseSkill($g_ai_KilroyFightSlots[$i], $l_i_Target, 300) Then Return True
		Next
	Else
		For $i = 0 To 5
			If Leveler_KilroyUseSkill($l_ai_Order[$i], $l_i_Target, 300) Then Return True
		Next
	EndIf
	Return True
EndFunc

; Walk to X/Y. In punch-out, clear foes with the Punch_Out_Farm brawling loop, then resume.
Func Leveler_MoveAndFight($a_f_X, $a_f_Y, $a_i_ArriveRange = 250, $a_i_TimeoutMS = 120000)
	If $g_b_LevelerPaused Then Return False
	Local $l_i_StartMap = Map_GetMapID()
	Local $l_h_Timer = TimerInit()
	Local $l_h_MoveRefresh = TimerInit()
	Local $l_i_Plane = Agent_GetAgentInfo(-2, "Plane")
	; Randomize=0 — Map_Move(..., 50) re-rolls the target every call and looks like stutter-stepping.
	Map_MoveLayer($a_f_X, $a_f_Y, $l_i_Plane)

	While TimerDiff($l_h_Timer) < $a_i_TimeoutMS
		If $g_b_LevelerPaused Then Return False
		If Leveler_SkipCinematic() Then
			Sleep(250)
			ContinueLoop
		EndIf
		If Map_GetMapID() <> $l_i_StartMap Then Return True
		If Leveler_LeaveFarmAtLevel20() Then Return True
		; A move cancels Stand Up. Stay on skill 8 from energy 0 until energy is 100%.
		If Leveler_IsPunchoutMap() And ($g_b_KilroyRecovery Or Agent_GetAgentInfo(-2, "CurrentEnergy") <= 0) Then
			Leveler_KilroyRecoverTick()
			Sleep(50)
			ContinueLoop
		EndIf

		If Agent_GetDistanceToXY($a_f_X, $a_f_Y) <= $a_i_ArriveRange Then Return True

		; Punch_Out_Farm Brawling_ClearArea: fight anything within 1500, then resume the walk.
		If Leveler_IsPunchoutMap() And Leveler_KilroyFoeCount(1500) > 0 Then
			Local $l_h_Fight = TimerInit()
			While (Leveler_KilroyFoeCount(1500) > 0 Or $g_b_KilroyRecovery) And TimerDiff($l_h_Fight) < 180000
				If $g_b_LevelerPaused Or Map_GetMapID() <> $l_i_StartMap Then ExitLoop
				If Map_GetInstanceInfo("IsLoading") Then ExitLoop
				If Leveler_LeaveFarmAtLevel20() Then Return True
				Leveler_KilroyCombatTick(1500, True)
				Sleep(50)
			WEnd
			If $g_b_KilroyRecovery Then ContinueLoop
			If Not Map_GetInstanceInfo("IsLoading") Then Leveler_LootNearby(0, 1800, 7000)
			Map_MoveLayer($a_f_X, $a_f_Y, Agent_GetAgentInfo(-2, "Plane"))
			$l_h_MoveRefresh = TimerInit()
		ElseIf TimerDiff($l_h_MoveRefresh) > 2000 Then
			Map_MoveLayer($a_f_X, $a_f_Y, Agent_GetAgentInfo(-2, "Plane"))
			$l_h_MoveRefresh = TimerInit()
		EndIf

		Sleep(100)
	WEnd
	If Map_GetMapID() <> $l_i_StartMap Then Return True
	Return Agent_GetDistanceToXY($a_f_X, $a_f_Y) <= $a_i_ArriveRange
EndFunc

; One stand-up tick. Callers keep looping; a move during this cancels skill 8.
Func Leveler_HandleKilroyDeath()
	Return Leveler_KilroyRecoverTick()
EndFunc
#EndRegion Punch Out

#Region Recovery
; Resign, return to outpost, retry the current step.

; Resign or travel back after a wipe. Punch-out stays in the instance and stands up.
; A mission death does not resign: the player can be revived. $a_b_LeaveMission resigns
; only when the mission itself has failed and the party has to leave.
Func Leveler_RecoverWipe($a_b_LeaveMission = False)
	If Leveler_IsPunchoutMap() Then
		Out("[Recover] Downed in punch-out. Staying in the instance and using skill 8.")
		Leveler_HandleKilroyDeath()
		Return True
	EndIf

	; Stay in the mission and keep the combat cache. The player can be revived.
	If Not $a_b_LeaveMission And Leveler_InMissionInstance() And Not Party_GetPartyContextInfo("IsDefeated") Then
		If Agent_GetAgentInfo(-2, "IsDead") Then
			Out("[Recover] Dead in the mission. Waiting to be revived.")
			Leveler_WaitMissionRevive()
		EndIf
		Return True
	EndIf

	$g_b_SpiritRiftWatch = False
	$g_b_UAIReady = False
	$g_i_LastUAIMap = 0

	If Not $a_b_LeaveMission And Leveler_InMissionInstance() Then
		Out("[Recover] Mission party defeated. Returning to outpost.")
		If Not Leveler_ReturnFromDefeat() Then
			Out("[Recover] Failed to reach an outpost.")
			Return False
		EndIf
		Out("[Recover] Back in outpost. Settling before retry: " & $g_s_CurrentHeader)
		Sleep(3000)
		Return True
	EndIf

	Out("[Recover] Party wiped or dead. Resigning and returning to outpost.")
	Chat_SendChat("resign", "/")
	Sleep(1500)
	If Not Leveler_ReturnFromDefeat() Then
		Out("[Recover] Failed to reach an outpost.")
		Return False
	EndIf
	Out("[Recover] Back in outpost. Settling before retry: " & $g_s_CurrentHeader)
	Sleep(3000)
	Return True
EndFunc

; Send ReturnToOutpost once, then wait. Do not spam it — that disconnects on re-enter.
Func Leveler_ReturnFromDefeat()
	Local $l_b_SentReturn = False
	Local $l_h_Timer = TimerInit()
	While TimerDiff($l_h_Timer) < 60000
		If $g_b_LevelerPaused Then Return False
		If Map_GetInstanceInfo("IsLoading") Then
			Sleep(250)
			ContinueLoop
		EndIf
		If Map_GetInstanceInfo("IsOutpost") Then
			Sleep(1000)
			Return True
		EndIf
		If Party_GetPartyContextInfo("IsDefeated") And Not $l_b_SentReturn Then
			Out("[Recover] Returning to outpost")
			Map_ReturnToOutpost(False)
			$l_b_SentReturn = True
			Sleep(2000)
			ContinueLoop
		EndIf
		Sleep(500)
	WEnd
	If Map_GetInstanceInfo("IsOutpost") Then Return True
	Return False
EndFunc
#EndRegion Recovery
