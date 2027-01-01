#include-once

; GWPathfinder.dll load, map data setup, and path queries. Everything is read from ..\..\API\Plugins\Pathfinder.
; GWPathfinder v1.0.0 takes no instance type and reads the 2.0.1 maps.rar names as they are.
; v1.1.0 takes an instance type and only loads <id>_<Name>_<Explorable|Outpost>.json. Release 2.0.3 has no
; maps.rar, so 2.0.1's maps.rar is unpacked into maps\ beside the DLL and renamed per maps-rename.txt.
; The GwAu3 plugin folder does not ship that list, so the leveler copies its own maps-rename.txt there.
; ~1.7 GB download, 14 GB on disk.
; FindPathWithObstacles is called here directly: Pathfinder_FindPath takes a different number of arguments in
; GwAu3 before and after 2026-11-09, and a call with the wrong count aborts AutoIt before Start.

Global Const $LEVELER_PF_MIN_FILES = 400 ; a full unpack has about 480 map files; fewer and it didn't finish
Global Const $LEVELER_PF_DOWNLOAD_MB = 16500 ; free space needed to download and unpack (1.7 GB + 14 GB, and some over)
Global Const $LEVELER_PF_UNPACK_MB = 14500 ; free space needed to unpack a maps.rar already here
Global Const $LEVELER_PF_STALL_MS = 600000 ; Wine unpack: no new map file for this long and it is given up
Global $g_b_LevelerPathfinderGaveUp = False ; load or set up failed once this session: walk directly till a restart
Global $g_b_LevelerPathfinderInstance = False ; the loaded DLL takes an instance type (v1.1.0 and later)
Global $g_s_LevelerNoMeshKey = "" ; "map/instance type" the DLL said it has no map data for
Global $g_b_LevelerPathfinderDeferred = False ; maps need setting up, and that waits for an outpost

; Load the DLL once, after its maps are in place. Pathfinder_Initialize() is skipped: its update check
; contacts GitHub on every Start, and the maps it would fetch are set up here instead.
Func Leveler_EnsurePathfinder()
	If $g_hPathfinderDLL <> 0 And $g_hPathfinderDLL <> -1 Then Return True
	If $g_b_LevelerPathfinderGaveUp Then Return False
	If $DLL_PATH = "" Then $DLL_PATH = @ScriptDir & "\..\..\API\Plugins\Pathfinder\GWPathfinder.dll"
	If Not FileExists($DLL_PATH) Then Return Leveler_PathfinderGiveUp("GWPathfinder.dll is not at " & $DLL_PATH)

	Local $l_h_Dll = DllOpen($DLL_PATH)
	If $l_h_Dll = -1 Then Return Leveler_PathfinderGiveUp("GWPathfinder.dll failed to load")
	Local $l_s_Version = Leveler_PathfinderVersion($l_h_Dll)
	$g_b_LevelerPathfinderInstance = Leveler_PathfinderTakesInstance($l_s_Version)

	Local $l_s_Dir = StringLeft($DLL_PATH, StringInStr($DLL_PATH, "\", 0, -1) - 1)
	If $g_b_LevelerPathfinderInstance Then
		; The DLL picks maps.rar or maps\ when it loads, so it is unloaded while the maps are set up.
		; Not loaded without maps: it would say every map is there and then find no path.
		DllClose($l_h_Dll)
		; A missing archive is downloaded here. A fight instance waits, so the unpack does not start mid-combat.
		If Not Leveler_PathfinderMapsReady($l_s_Dir) And Leveler_InFightInstance() Then
			If Not $g_b_LevelerPathfinderDeferred Then Out("[Move] Pathfinder maps are missing. They are downloaded after this fight; walking directly until then.")
			$g_b_LevelerPathfinderDeferred = True
			Return False
		EndIf
		$g_b_LevelerPathfinderDeferred = False
		If Not Leveler_PathfinderGetMaps($l_s_Dir) Then Return False
		$l_h_Dll = DllOpen($DLL_PATH)
		If $l_h_Dll = -1 Then Return Leveler_PathfinderGiveUp("GWPathfinder.dll failed to load")
	ElseIf Not FileExists($l_s_Dir & "\maps.rar") Then
		If Leveler_InFightInstance() Then
			If Not $g_b_LevelerPathfinderDeferred Then Out("[Move] Pathfinder maps.rar is missing. It is downloaded after this fight.")
			$g_b_LevelerPathfinderDeferred = True
			DllClose($l_h_Dll)
			Return False
		EndIf
		DllClose($l_h_Dll)
		If Not Leveler_PathfinderDownload($l_s_Dir) Then Return False
		$l_h_Dll = DllOpen($DLL_PATH)
		If $l_h_Dll = -1 Then Return Leveler_PathfinderGiveUp("GWPathfinder.dll failed to load")
	EndIf

	Local $l_av_Init = DllCall($l_h_Dll, "int:cdecl", "Initialize")
	If @error Or Not IsArray($l_av_Init) Or $l_av_Init[0] = 0 Then
		DllClose($l_h_Dll)
		Return Leveler_PathfinderGiveUp("Initialize failed")
	EndIf
	; 2 = no maps.rar next to v1.0.0. Every map then falls back to direct movement once.
	If $l_av_Init[0] = 2 Then Out("[Move] Pathfinder maps.rar not found; using direct Map_Move until maps are present.")
	$g_hPathfinderDLL = $l_h_Dll
	$g_bPathfinder_Debug = False
	Out("[Move] Pathfinder ready (" & ($l_s_Version = "" ? "GWPathfinder" : $l_s_Version) & ")")
	Return True
EndFunc

Func Leveler_PathfinderGiveUp($a_s_Why)
	$g_b_LevelerPathfinderGaveUp = True
	Out("[Move] No Pathfinder: " & $a_s_Why & ". Using direct Map_Move until a restart.")
	Return False
EndFunc

Func Leveler_PathfinderVersion($a_h_Dll)
	Local $l_av = DllCall($a_h_Dll, "str:cdecl", "GetPathfinderVersion")
	If @error Or Not IsArray($l_av) Then Return ""
	Return $l_av[0]
EndFunc

; v1.1.0 added the instance type. A DLL with no version export predates it.
Func Leveler_PathfinderTakesInstance($a_s_Version)
	Local $l_a_V = StringRegExp($a_s_Version, "v(\d+)\.(\d+)", 1)
	If @error Then Return False
	Return Number($l_a_V[0]) > 1 Or (Number($l_a_V[0]) = 1 And Number($l_a_V[1]) >= 1)
EndFunc

; 0 = outpost, 1 = explorable, -1 = loading or unknown
; A mission can keep Type 0. Ask the DLL for the explorable mesh in that case.
Func Leveler_PathfinderInstance()
	If Map_GetInstanceInfo("IsLoading") Then Return -1
	If Leveler_InFightInstance() Then Return 1
	Local $l_i_Type = Map_GetInstanceInfo("Type")
	Return ($l_i_Type = 0 Or $l_i_Type = 1) ? $l_i_Type : -1
EndFunc

; Map id to ask the DLL for. The Cho and Zen mission areas (257, 258) have no map files of their own;
; they are played on the mission outpost's map, which the maps carry as both outpost and explorable.
Func Leveler_PathfinderMapID()
	Local $l_i_Map = Map_GetMapID()
	Switch $l_i_Map
		Case $MAP_CHO_MISSION
			Return $MAP_CHO_OUTPOST
		Case $MAP_ZEN_MISSION
			Return $MAP_ZEN_OP
		Case $MAP_BLOODSTONE_FEN
			; The published mesh is Bloodstone Fen map 10. The quest instance is map 471.
			Return 10
		Case $MAP_LIONS_ARCH_WINTERSDAY
			Return $MAP_LIONS_ARCH
		Case $MAP_KAMADAN_WINTERSDAY
			Return $MAP_KAMADAN
		Case $MAP_EOTN_EVENT
			Return $MAP_EOTN
	EndSwitch
	Return $l_i_Map
EndFunc

; False while loading, before the DLL loads, and on a map and instance type the DLL has no data for.
Func Leveler_PathMeshReady()
	If Map_GetInstanceInfo("IsLoading") Then Return False
	Local $l_i_Type = Leveler_PathfinderInstance()
	If $l_i_Type < 0 Then Return False
	If $g_s_LevelerNoMeshKey = Leveler_PathfinderMapID() & "/" & $l_i_Type Then Return False
	Return Leveler_EnsurePathfinder()
EndFunc

; Remember the map so the next walk does not call FindPath again.
Func Leveler_NotePathMeshMissing($a_i_Map, $a_i_Type, $a_s_Why)
	Local $l_s_Key = $a_i_Map & "/" & $a_i_Type
	If $l_s_Key = $g_s_LevelerNoMeshKey Then Return
	$g_s_LevelerNoMeshKey = $l_s_Key
	Out("[Move] Map " & $a_i_Map & " has no path mesh for this instance (" & $a_s_Why & "). Using direct movement.")
EndFunc

; Mesh path from the character to a point, as a [n][4] array of x, y, layer, tp_type.
; @error 1 = DLL not loaded or call failed, 2 = DLL error (@extended = its code, 1 = map not in the data, 2 = no path).
; $a_v_Obstacles is a [n][3] array of x, y, radius, or 0.
Func Leveler_FindPath($a_f_X, $a_f_Y, $a_v_Obstacles = 0, $a_f_Simplify = 1250)
	Local $l_a_None[0][4]
	; The query starts at the character XY. After a portal that XY can still be the previous map.
	If Not Leveler_WaitForLivePosition() Then Return SetError(1, 0, $l_a_None)
	If Not Leveler_PathMeshReady() Then Return SetError(1, 0, $l_a_None)
	Local $l_i_Map = Leveler_PathfinderMapID(), $l_i_Type = Leveler_PathfinderInstance()

	Local $l_i_Count = 0, $l_t_Obs = 0, $l_p_Obs = 0
	If IsArray($a_v_Obstacles) And UBound($a_v_Obstacles, 0) = 2 And UBound($a_v_Obstacles, 2) >= 3 And UBound($a_v_Obstacles) > 0 Then
		$l_i_Count = UBound($a_v_Obstacles)
		$l_t_Obs = DllStructCreate("float[" & ($l_i_Count * 3) & "]")
		For $l_i = 0 To $l_i_Count - 1
			DllStructSetData($l_t_Obs, 1, $a_v_Obstacles[$l_i][0], $l_i * 3 + 1)
			DllStructSetData($l_t_Obs, 1, $a_v_Obstacles[$l_i][1], $l_i * 3 + 2)
			DllStructSetData($l_t_Obs, 1, $a_v_Obstacles[$l_i][2], $l_i * 3 + 3)
		Next
		$l_p_Obs = DllStructGetPtr($l_t_Obs)
	EndIf

	Local $l_f_X = Agent_GetAgentInfo(-2, "X"), $l_f_Y = Agent_GetAgentInfo(-2, "Y"), $l_i_Layer = Agent_GetAgentInfo(-2, "Plane")
	Local $l_a_Path = Leveler_QueryPath($l_i_Map, $l_i_Type, $l_f_X, $l_f_Y, $l_i_Layer, $a_f_X, $a_f_Y, $l_p_Obs, $l_i_Count, $a_f_Simplify)
	Local $l_i_QueryError = @error
	; The client plane is not always the mesh layer. Eye of the North's floor is layer 22,
	; and a query locked to another plane finds no route even though the point is on the mesh.
	; The returned waypoint layer is still the mesh layer. A move on that layer crashes the client
	; when it is not the plane the character is standing on.
	If UBound($l_a_Path) = 0 And $l_i_QueryError = 2 And $l_i_Layer >= 0 Then
		Out("[Move] No mesh route on plane " & $l_i_Layer & "; retrying with the mesh layer")
		$l_a_Path = Leveler_QueryPath($l_i_Map, $l_i_Type, $l_f_X, $l_f_Y, -1, $a_f_X, $a_f_Y, $l_p_Obs, $l_i_Count, $a_f_Simplify)
	EndIf
	Return $l_a_Path
EndFunc

; One FindPathWithObstacles call. Start layer -1 lets the mesh pick the trapezoid under the point.
Func Leveler_QueryPath($a_i_Map, $a_i_Type, $a_f_StartX, $a_f_StartY, $a_i_Layer, $a_f_X, $a_f_Y, $a_p_Obs, $a_i_Count, $a_f_Simplify)
	Local $l_a_None[0][4]
	Local $l_av
	If $g_b_LevelerPathfinderInstance Then
		$l_av = DllCall($g_hPathfinderDLL, "ptr:cdecl", "FindPathWithObstacles", "int", $a_i_Map, "int", $a_i_Type, _
				"float", $a_f_StartX, "float", $a_f_StartY, "int", $a_i_Layer, "float", $a_f_X, "float", $a_f_Y, "int", -1, _
				"ptr", $a_p_Obs, "int", $a_i_Count, "float", $a_f_Simplify, "float", 0.0)
	Else
		$l_av = DllCall($g_hPathfinderDLL, "ptr:cdecl", "FindPathWithObstacles", "int", $a_i_Map, _
				"float", $a_f_StartX, "float", $a_f_StartY, "int", $a_i_Layer, "float", $a_f_X, "float", $a_f_Y, "int", -1, _
				"ptr", $a_p_Obs, "int", $a_i_Count, "float", $a_f_Simplify, "float", 0.0)
	EndIf
	If @error Or Not IsArray($l_av) Or $l_av[0] = 0 Then Return SetError(1, 0, $l_a_None)

	Local $l_p_Result = $l_av[0]
	Local $l_t_Result = DllStructCreate($tagPathResult, $l_p_Result)
	Local $l_i_Code = DllStructGetData($l_t_Result, "error_code")
	If $l_i_Code <> 0 Then
		If $l_i_Code = 1 Then Leveler_NotePathMeshMissing($a_i_Map, $a_i_Type, DllStructGetData($l_t_Result, "error_message"))
		Pathfinder_FreePathResult($l_p_Result)
		Return SetError(2, $l_i_Code, $l_a_None)
	EndIf

	Local $l_i_Points = DllStructGetData($l_t_Result, "point_count")
	Local $l_p_Points = DllStructGetData($l_t_Result, "points")
	If $l_i_Points <= 0 Or $l_p_Points = 0 Then
		Pathfinder_FreePathResult($l_p_Result)
		Return SetError(2, 2, $l_a_None)
	EndIf
	If $l_i_Points > 10000 Then $l_i_Points = 10000
	Local $l_a_Path[$l_i_Points][4]
	For $l_i = 0 To $l_i_Points - 1
		Local $l_t_Point = DllStructCreate($tagPathPoint, $l_p_Points + $l_i * 16)
		$l_a_Path[$l_i][0] = DllStructGetData($l_t_Point, "x")
		$l_a_Path[$l_i][1] = DllStructGetData($l_t_Point, "y")
		$l_a_Path[$l_i][2] = DllStructGetData($l_t_Point, "layer")
		$l_a_Path[$l_i][3] = DllStructGetData($l_t_Point, "tp_type")
	Next
	Pathfinder_FreePathResult($l_p_Result)
	Return $l_a_Path
EndFunc

#Region Map data
; True when $a_s_Dir\maps already holds maps v1.1.0 can load. Finishes naming a 2.0.1 folder (no-op when done).
Func Leveler_PathfinderMapsReady($a_s_Dir)
	Local $l_s_Maps = $a_s_Dir & "\maps"
	If Not FileExists($l_s_Maps) Then Return False
	Local $l_s_List = Leveler_PathfinderRenameList($a_s_Dir)
	If $l_s_List = "" Then Return False
	Leveler_PathfinderRename($l_s_Maps, $l_s_List)
	Return Leveler_PathfinderMapCount($l_s_Maps, "*_Explorable.json") > 0
EndFunc

; The rename list beside the DLL. The leveler copies its own maps-rename.txt into that plugin folder.
Func Leveler_PathfinderRenameList($a_s_Dir)
	Local $l_s_Plugin = $a_s_Dir & "\maps-rename.txt"
	Local $l_s_Bundled = @ScriptDir & "\maps-rename.txt"
	If FileExists($l_s_Bundled) Then FileCopy($l_s_Bundled, $l_s_Plugin, 1)
	If FileExists($l_s_Plugin) Then Return $l_s_Plugin
	If FileExists($l_s_Bundled) Then Return $l_s_Bundled
	Return ""
EndFunc

; True when $a_s_Dir\maps holds maps v1.1.0 can load, setting it up first when it is not there yet.
Func Leveler_PathfinderGetMaps($a_s_Dir)
	Local $l_s_Maps = $a_s_Dir & "\maps", $l_s_Rar = $a_s_Dir & "\maps.rar"
	Local $l_s_List = Leveler_PathfinderRenameList($a_s_Dir)
	If $l_s_List = "" Then Return Leveler_PathfinderGiveUp("maps-rename.txt is missing beside the leveler and in " & $a_s_Dir)
	If Leveler_PathfinderMapsReady($a_s_Dir) Then
		If FileExists($l_s_Rar) Then FileDelete($l_s_Rar) ; unpacked: the DLL reads the folder
		Return True
	EndIf

	; A previous unpack can already be in maps\ under the archive names. Name those files and stop.
	If FileExists($l_s_Maps) And Leveler_PathfinderMapCount($l_s_Maps, "*.json") >= $LEVELER_PF_MIN_FILES Then
		Leveler_PathfinderRename($l_s_Maps, $l_s_List)
		If Leveler_PathfinderMapCount($l_s_Maps, "*_Explorable.json") > 0 Then
			If FileExists($l_s_Rar) Then FileDelete($l_s_Rar)
			Out("[Move] Pathfinder maps ready in " & $l_s_Maps & " (" & Leveler_PathfinderMapCount($l_s_Maps, "*.json") & " map files).")
			Return True
		EndIf
	EndIf

	If Not FileExists($l_s_Rar) Then
		If DriveSpaceFree($a_s_Dir) < $LEVELER_PF_DOWNLOAD_MB Then Return Leveler_PathfinderGiveUp("the Pathfinder maps need about " & _
				Round($LEVELER_PF_DOWNLOAD_MB / 1000) & " GB free on drive " & StringLeft($a_s_Dir, 2) & " (" & Round(DriveSpaceFree($a_s_Dir) / 1000) & " GB free)")
		If Not Leveler_PathfinderDownload($a_s_Dir) Then Return False
	ElseIf DriveSpaceFree($a_s_Dir) < $LEVELER_PF_UNPACK_MB Then
		Return Leveler_PathfinderGiveUp("unpacking the Pathfinder maps needs about " & Round($LEVELER_PF_UNPACK_MB / 1000) & _
				" GB free on drive " & StringLeft($a_s_Dir, 2) & " (" & Round(DriveSpaceFree($a_s_Dir) / 1000) & " GB free)")
	EndIf

	Out("[Move] Unpacking the Pathfinder maps into " & $l_s_Maps)
	If Not Leveler_PathfinderUnpack($a_s_Dir) Then Return False
	Leveler_PathfinderRename($l_s_Maps, $l_s_List)
	If Leveler_PathfinderMapCount($l_s_Maps, "*_Explorable.json") = 0 Then Return Leveler_PathfinderGiveUp( _
			"the Pathfinder maps unpacked into " & $l_s_Maps & ", but none of them could be named for the plugin")
	FileDelete($l_s_Rar)
	Out("[Move] Pathfinder maps ready in " & $l_s_Maps & " (" & Leveler_PathfinderMapCount($l_s_Maps, "*.json") & " map files).")
	Return True
EndFunc

; maps.rar from the newest release that has one; its tag goes in maps.version so the plugin's update check is satisfied.
Func Leveler_PathfinderDownload($a_s_Dir)
	Out("[Move] Looking for the Pathfinder maps on GitHub...")
	Local $l_s_Json = BinaryToString(InetRead("https://api.github.com/repos/" & $g_sPathfinder_MapsRepo & "/releases?per_page=20", 1), 4)
	If $l_s_Json <> "" Then
		; Releases come newest first; each one's tag, then its files
		Local $l_a_Releases = StringSplit($l_s_Json, '"tag_name"', 1)
		For $l_i = 2 To $l_a_Releases[0]
			Local $l_a_Tag = StringRegExp($l_a_Releases[$l_i], '^\s*:\s*"([^"]+)"', 1)
			If @error Then ContinueLoop
			Local $l_a_Url = StringRegExp($l_a_Releases[$l_i], '"browser_download_url"\s*:\s*"([^"]*/maps\.rar)"', 1)
			If @error Then ContinueLoop
			If Leveler_PathfinderFetchMaps($a_s_Dir, $l_a_Tag[0], $l_a_Url[0]) Then Return True
			Return False
		Next
	EndIf
	; Release 2.0.3 has no maps.rar. 2.0.1 is the newest archive the plugin can load.
	Out("[Move] GitHub release list had no maps.rar. Downloading the 2.0.1 archive.")
	Return Leveler_PathfinderFetchMaps($a_s_Dir, "2.0.1", "https://github.com/GwAu3-Projects/GwPathfinder-Maps/releases/download/2.0.1/maps.rar")
EndFunc

Func Leveler_PathfinderFetchMaps($a_s_Dir, $a_s_Tag, $a_s_Url)
	Out("[Move] Downloading the Pathfinder maps " & $a_s_Tag & " (one time, about 1.7 GB)...")
	If Not Pathfinder_DownloadMaps($a_s_Dir & "\maps.rar", $a_s_Url) Then
		FileDelete($a_s_Dir & "\maps.rar")
		Return Leveler_PathfinderGiveUp("the download failed")
	EndIf
	Local $l_h_Ver = FileOpen($a_s_Dir & "\maps.version", 2)
	FileWrite($l_h_Ver, $a_s_Tag)
	FileClose($l_h_Ver)
	Return True
EndFunc

; Unpacks to a temp folder, moved in when complete. tar (Win10 1803+), else 7-Zip, else WinRAR.
; Under Wine none of those exist, so the host's bsdtar or unar is run through /bin/sh.
Func Leveler_PathfinderUnpack($a_s_Dir)
	Local $l_s_Rar = $a_s_Dir & "\maps.rar", $l_s_Tmp = $a_s_Dir & "\maps.unpacking"
	Local $l_s_Prog64 = EnvGet("ProgramW6432") = "" ? @ProgramFilesDir : EnvGet("ProgramW6432")
	Local $l_a_Tools[6][2] = [ _
			[@WindowsDir & "\Sysnative\tar.exe", '-xf "%r" -C "%d"'], _
			[@SystemDir & "\tar.exe", '-xf "%r" -C "%d"'], _
			[$l_s_Prog64 & "\7-Zip\7z.exe", 'x -y -o"%d" "%r"'], _
			[@ProgramFilesDir & "\7-Zip\7z.exe", 'x -y -o"%d" "%r"'], _
			[$l_s_Prog64 & "\WinRAR\UnRAR.exe", 'x -o+ -inul "%r" "%d\"'], _
			[@ProgramFilesDir & "\WinRAR\UnRAR.exe", 'x -o+ -inul "%r" "%d\"']]
	Local $l_b_Tried = False
	For $l_i = 0 To UBound($l_a_Tools) - 1
		If Not FileExists($l_a_Tools[$l_i][0]) Then ContinueLoop
		$l_b_Tried = True
		DirRemove($l_s_Tmp, 1)
		DirCreate($l_s_Tmp)
		Local $l_s_Args = StringReplace(StringReplace($l_a_Tools[$l_i][1], "%r", $l_s_Rar), "%d", $l_s_Tmp)
		If Leveler_PathfinderRunUnpack('"' & $l_a_Tools[$l_i][0] & '" ' & $l_s_Args, $l_s_Tmp) And Leveler_PathfinderMoveIn($a_s_Dir) Then Return True
	Next
	If Leveler_IsWine() And FileExists("Z:\bin\sh") Then
		$l_b_Tried = True
		DirRemove($l_s_Tmp, 1)
		DirCreate($l_s_Tmp)
		If Leveler_PathfinderWineUnpack($a_s_Dir) And Leveler_PathfinderMoveIn($a_s_Dir) Then Return True
	EndIf
	DirRemove($l_s_Tmp, 1)
	If Not $l_b_Tried Then Return Leveler_PathfinderGiveUp("nothing on this PC can unpack maps.rar. Install 7-Zip (7-zip.org) and start again")
	If Leveler_IsWine() Then Return Leveler_PathfinderGiveUp("maps.rar couldn't be unpacked. Install bsdtar (libarchive) or unar on the host and start again")
	Return Leveler_PathfinderGiveUp("maps.rar couldn't be unpacked. If this is an older Windows 10, install 7-Zip (7-zip.org) and start again")
EndFunc

Func Leveler_PathfinderMoveIn($a_s_Dir)
	Local $l_s_Tmp = $a_s_Dir & "\maps.unpacking"
	Local $l_s_Got = FileExists($l_s_Tmp & "\maps") ? $l_s_Tmp & "\maps" : $l_s_Tmp
	DirRemove($a_s_Dir & "\maps", 1)
	If Not DirMove($l_s_Got, $a_s_Dir & "\maps") Then Return False
	DirRemove($l_s_Tmp, 1)
	Return True
EndFunc

; Runs one unpacker, showing how far it's got. True when it left a full set of map files.
Func Leveler_PathfinderRunUnpack($a_s_Cmd, $a_s_Into)
	Local $l_i_Pid = Run($a_s_Cmd, $a_s_Into, @SW_HIDE)
	If $l_i_Pid = 0 Then Return False
	Local $l_h_Gui = Leveler_PathfinderUnpackGui()
	Local $l_h_Tick = TimerInit()
	While ProcessExists($l_i_Pid)
		If TimerDiff($l_h_Tick) > 3000 Then
			Leveler_PathfinderUnpackProgress($l_h_Gui, Leveler_PathfinderUnpackCount($a_s_Into))
			$l_h_Tick = TimerInit()
		EndIf
		Sleep(250)
	WEnd
	GUIDelete($l_h_Gui[0])
	Return Leveler_PathfinderUnpackCount($a_s_Into) >= $LEVELER_PF_MIN_FILES
EndFunc

; Wine does not report a Linux process to ProcessExists, so the script leaves a marker file when it ends.
Func Leveler_PathfinderWineUnpack($a_s_Dir)
	Local $l_s_Tmp = $a_s_Dir & "\maps.unpacking", $l_s_Script = $a_s_Dir & "\maps.unpack.sh", $l_s_Done = $a_s_Dir & "\maps.unpack.done"
	Local $l_s_URar = Leveler_WineUnixPath($a_s_Dir & "\maps.rar"), $l_s_UTmp = Leveler_WineUnixPath($l_s_Tmp)
	Local $l_s_UDone = Leveler_WineUnixPath($l_s_Done)
	If $l_s_URar = "" Or $l_s_UTmp = "" Or $l_s_UDone = "" Or StringInStr($l_s_URar & $l_s_UTmp, "'") Then Return False
	FileDelete($l_s_Done)
	Local $l_h_Sh = FileOpen($l_s_Script, 2)
	If $l_h_Sh = -1 Then Return False
	FileWrite($l_h_Sh, "PATH=/usr/local/bin:/usr/bin:/bin" & @LF & _
			"if command -v bsdtar >/dev/null 2>&1; then bsdtar -xf '" & $l_s_URar & "' -C '" & $l_s_UTmp & "'" & @LF & _
			"elif command -v unar >/dev/null 2>&1; then unar -q -f -o '" & $l_s_UTmp & "' '" & $l_s_URar & "'" & @LF & _
			"else false; fi" & @LF & _
			"echo $? > '" & $l_s_UDone & "'" & @LF)
	FileClose($l_h_Sh)
	If Run('"Z:\bin\sh" "' & Leveler_WineUnixPath($l_s_Script) & '"', $a_s_Dir, @SW_HIDE) = 0 Then
		FileDelete($l_s_Script)
		Return False
	EndIf
	Local $l_h_Gui = Leveler_PathfinderUnpackGui()
	Local $l_h_Tick = TimerInit(), $l_h_Stall = TimerInit(), $l_i_Last = -1
	While Not FileExists($l_s_Done) And TimerDiff($l_h_Stall) < $LEVELER_PF_STALL_MS
		If TimerDiff($l_h_Tick) > 3000 Then
			Local $l_i_Count = Leveler_PathfinderUnpackCount($l_s_Tmp)
			If $l_i_Count <> $l_i_Last Then $l_h_Stall = TimerInit()
			$l_i_Last = $l_i_Count
			Leveler_PathfinderUnpackProgress($l_h_Gui, $l_i_Count)
			$l_h_Tick = TimerInit()
		EndIf
		Sleep(250)
	WEnd
	GUIDelete($l_h_Gui[0])
	Local $l_s_Exit = StringStripWS(FileRead($l_s_Done), 3)
	FileDelete($l_s_Done)
	FileDelete($l_s_Script)
	If $l_s_Exit <> "0" Then Out("[Move] Pathfinder unpack ended with exit code " & ($l_s_Exit = "" ? "(none, stalled)" : $l_s_Exit))
	Return $l_s_Exit = "0" And Leveler_PathfinderUnpackCount($l_s_Tmp) >= $LEVELER_PF_MIN_FILES
EndFunc

; Unix path of a Wine DOS path, or "" outside Wine.
Func Leveler_WineUnixPath($a_s_Path)
	Local $l_av = DllCall("kernel32.dll", "ptr:cdecl", "wine_get_unix_file_name", "wstr", $a_s_Path)
	If @error Or Not IsArray($l_av) Or $l_av[0] = 0 Then Return ""
	Local $l_s_Unix = DllStructGetData(DllStructCreate("char[4096]", $l_av[0]), 1)
	Local $l_av_Heap = DllCall("kernel32.dll", "handle", "GetProcessHeap")
	If Not @error Then DllCall("kernel32.dll", "bool", "HeapFree", "handle", $l_av_Heap[0], "dword", 0, "ptr", $l_av[0])
	Return BinaryToString(StringToBinary($l_s_Unix, 1), 4)
EndFunc

Func Leveler_PathfinderUnpackGui()
	Local $l_a_Gui[2]
	$l_a_Gui[0] = GUICreate("Pathfinder - unpacking the maps", 450, 70)
	$l_a_Gui[1] = GUICtrlCreateLabel("Unpacking the Pathfinder maps (about 10 minutes, once)...", 20, 25, 410, 20)
	GUISetState(@SW_SHOW, $l_a_Gui[0])
	Out("[Move] Unpacking the Pathfinder maps (about 10 minutes, once)...")
	Return $l_a_Gui
EndFunc

Func Leveler_PathfinderUnpackProgress($a_a_Gui, $a_i_Count)
	GUICtrlSetData($a_a_Gui[1], "Unpacking the Pathfinder maps (about 10 minutes, once): " & $a_i_Count & " of about 480 map files...")
EndFunc

Func Leveler_PathfinderUnpackCount($a_s_Into)
	Return Leveler_PathfinderMapCount(FileExists($a_s_Into & "\maps") ? $a_s_Into & "\maps" : $a_s_Into, "*.json")
EndFunc

; Renames 2.0.1 files to the DLL's names; extra names (other instance type) are hard links.
Func Leveler_PathfinderRename($a_s_Maps, $a_s_List)
	Local $l_a_Lines = FileReadToArray($a_s_List)
	If @error Then Return
	For $l_i = 0 To UBound($l_a_Lines) - 1
		Local $l_s_Line = StringStripWS($l_a_Lines[$l_i], 3)
		If $l_s_Line = "" Or StringLeft($l_s_Line, 1) = "#" Then ContinueLoop
		Local $l_a_F = StringSplit($l_s_Line, "|", 2)
		If UBound($l_a_F) < 2 Or Not FileExists($a_s_Maps & "\" & $l_a_F[0]) Then ContinueLoop
		Local $l_s_First = $a_s_Maps & "\" & $l_a_F[1]
		; Never over a file already there (a 2.0.3 set carries some maps under both a long and a short name)
		If $l_a_F[0] <> $l_a_F[1] And Not FileExists($l_s_First) And Not FileMove($a_s_Maps & "\" & $l_a_F[0], $l_s_First) Then ContinueLoop
		If Not FileExists($l_s_First) Then ContinueLoop
		For $l_i_N = 2 To UBound($l_a_F) - 1
			Local $l_s_Also = $a_s_Maps & "\" & $l_a_F[$l_i_N]
			If FileExists($l_s_Also) Then ContinueLoop
			If Not FileCreateNTFSLink($l_s_First, $l_s_Also) Then FileCopy($l_s_First, $l_s_Also)
		Next
	Next
EndFunc

Func Leveler_PathfinderMapCount($a_s_Dir, $a_s_Mask)
	Local $l_h_Find = FileFindFirstFile($a_s_Dir & "\" & $a_s_Mask)
	If $l_h_Find = -1 Then Return 0
	Local $l_i_Count = 0
	While True
		FileFindNextFile($l_h_Find)
		If @error Then ExitLoop
		$l_i_Count += 1
	WEnd
	FileClose($l_h_Find)
	Return $l_i_Count
EndFunc
#EndRegion Map data
