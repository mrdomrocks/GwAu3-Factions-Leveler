#include-once

; Download the leveler scripts from GitHub when this copy is behind main.
; Progress files stay. A checkout with a .git folder is left alone. -noupdate skips the check.
Global Const $LEVELER_UPDATE_REPO = "mrdomrocks/GwAu3-Factions-Leveler"
Global Const $LEVELER_UPDATE_BRANCH = "main"

; True when GitHub had a newer copy and this process should exit after the relaunch.
Func Leveler_CheckUpdate()
	If Leveler_UpdateSkipped() Then Return False
	If FileExists(@ScriptDir & "\.git") Then
		Out("This folder is a git checkout, so the GitHub update is skipped.")
		Return False
	EndIf

	Out("Checking GitHub for a leveler update...")
	Local $l_s_Remote = Leveler_UpdateRemoteSha()
	If $l_s_Remote = "" Then
		Out("Could not check GitHub for an update. Starting with the copy already here.")
		Return False
	EndIf

	Local $l_s_Local = StringStripWS(FileRead(@ScriptDir & "\update.sha"), 3)
	If $l_s_Local = $l_s_Remote Then
		Out("The leveler is up to date.")
		Return False
	EndIf

	Out("A newer leveler is on GitHub. Downloading it...")
	If Not Leveler_UpdateDownload() Then
		Out("The leveler update did not download. Starting with the copy already here.")
		Return False
	EndIf
	If Not Leveler_UpdateUnpack() Then
		Leveler_UpdateCleanup()
		Out("The leveler update did not unpack. Starting with the copy already here.")
		Return False
	EndIf

	Local $l_s_Root = Leveler_UpdateRoot(@ScriptDir & "\update.unpacking")
	If $l_s_Root = "" Or Not FileExists($l_s_Root & "\Factions_Character_Leveler.au3") Then
		Leveler_UpdateCleanup()
		Out("The leveler update is missing the main script. Starting with the copy already here.")
		Return False
	EndIf

	Local $l_b_Changed = Not Leveler_UpdateSameTree($l_s_Root)
	If $l_b_Changed And Not Leveler_UpdateApply($l_s_Root) Then
		Leveler_UpdateCleanup()
		Out("The leveler update could not replace the scripts. Starting with the copy already here.")
		Return False
	EndIf
	Leveler_UpdateCleanup()
	If Not Leveler_UpdateWriteSha($l_s_Remote) Then
		Out("The update was copied, but the version file could not be written.")
	EndIf
	If Not $l_b_Changed Then
		Out("The leveler is up to date.")
		Return False
	EndIf

	Out("Update installed. Restarting the leveler.")
	If Not Leveler_UpdateRelaunch() Then
		Out("The update is installed. Start the leveler again to use it.")
		Return False
	EndIf
	Return True
EndFunc

Func Leveler_UpdateSkipped()
	For $l_i = 1 To $CmdLine[0]
		If $CmdLine[$l_i] = "-noupdate" Then
			Out("GitHub update skipped.")
			Return True
		EndIf
	Next
	Return False
EndFunc

; Latest commit on main, or "" when GitHub does not answer.
Func Leveler_UpdateRemoteSha()
	HttpSetUserAgent("GwAu3-Factions-Leveler")
	Local $l_d_Json = InetRead("https://api.github.com/repos/" & $LEVELER_UPDATE_REPO & "/commits/" & $LEVELER_UPDATE_BRANCH, 1)
	If @error Or BinaryLen($l_d_Json) < 20 Then Return ""
	Local $l_a_Sha = StringRegExp(BinaryToString($l_d_Json, 4), '"sha"\s*:\s*"([0-9a-f]{40})"', 1)
	If @error Or Not IsArray($l_a_Sha) Then Return ""
	Return $l_a_Sha[0]
EndFunc

Func Leveler_UpdateDownload()
	Local $l_s_Zip = @ScriptDir & "\update.zip"
	FileDelete($l_s_Zip)
	Local $l_i_Bytes = InetGet("https://codeload.github.com/" & $LEVELER_UPDATE_REPO & "/zip/refs/heads/" & $LEVELER_UPDATE_BRANCH, $l_s_Zip, 1)
	If @error Or $l_i_Bytes < 100 Or Not FileExists($l_s_Zip) Then
		FileDelete($l_s_Zip)
		Return False
	EndIf
	Local $l_h_Zip = FileOpen($l_s_Zip, 16)
	If $l_h_Zip = -1 Then Return False
	Local $l_d_Head = FileRead($l_h_Zip, 2)
	FileClose($l_h_Zip)
	If $l_d_Head <> Binary("0x504B") Then
		FileDelete($l_s_Zip)
		Return False
	EndIf
	Return True
EndFunc

; Windows tar, else 7-Zip, else WinRAR. Wine uses the host's bsdtar, unzip, or unar.
Func Leveler_UpdateUnpack()
	Local $l_s_Zip = @ScriptDir & "\update.zip"
	Local $l_s_Tmp = @ScriptDir & "\update.unpacking"
	Local $l_s_Prog64 = EnvGet("ProgramW6432") = "" ? @ProgramFilesDir : EnvGet("ProgramW6432")
	Local $l_a_Tools[6][2] = [ _
			[@WindowsDir & "\Sysnative\tar.exe", '-xf "%z" -C "%d"'], _
			[@SystemDir & "\tar.exe", '-xf "%z" -C "%d"'], _
			[$l_s_Prog64 & "\7-Zip\7z.exe", 'x -y -o"%d" "%z"'], _
			[@ProgramFilesDir & "\7-Zip\7z.exe", 'x -y -o"%d" "%z"'], _
			[$l_s_Prog64 & "\WinRAR\UnRAR.exe", 'x -o+ -inul "%z" "%d\"'], _
			[@ProgramFilesDir & "\WinRAR\UnRAR.exe", 'x -o+ -inul "%z" "%d\"']]
	DirRemove($l_s_Tmp, 1)
	DirCreate($l_s_Tmp)
	For $l_i = 0 To UBound($l_a_Tools) - 1
		If Not FileExists($l_a_Tools[$l_i][0]) Then ContinueLoop
		DirRemove($l_s_Tmp, 1)
		DirCreate($l_s_Tmp)
		Local $l_s_Args = StringReplace(StringReplace($l_a_Tools[$l_i][1], "%z", $l_s_Zip), "%d", $l_s_Tmp)
		Local $l_i_Pid = Run('"' & $l_a_Tools[$l_i][0] & '" ' & $l_s_Args, @ScriptDir, @SW_HIDE)
		If $l_i_Pid = 0 Then ContinueLoop
		Local $l_h_Wait = TimerInit()
		While ProcessExists($l_i_Pid) And TimerDiff($l_h_Wait) < 60000
			Sleep(100)
		WEnd
		If Leveler_UpdateRoot($l_s_Tmp) <> "" Then Return True
	Next
	If Leveler_IsWine() And FileExists("Z:\bin\sh") Then Return Leveler_UpdateWineUnpack()
	Return False
EndFunc

Func Leveler_UpdateWineUnpack()
	Local $l_s_Tmp = @ScriptDir & "\update.unpacking"
	Local $l_s_Script = @ScriptDir & "\update.unpack.sh"
	Local $l_s_Done = @ScriptDir & "\update.unpack.done"
	Local $l_s_UZip = Leveler_WineUnixPath(@ScriptDir & "\update.zip")
	Local $l_s_UTmp = Leveler_WineUnixPath($l_s_Tmp)
	Local $l_s_UDone = Leveler_WineUnixPath($l_s_Done)
	If $l_s_UZip = "" Or $l_s_UTmp = "" Or $l_s_UDone = "" Then Return False
	If StringInStr($l_s_UZip & $l_s_UTmp & $l_s_UDone, "'") Then Return False
	DirRemove($l_s_Tmp, 1)
	DirCreate($l_s_Tmp)
	FileDelete($l_s_Done)
	Local $l_h_Sh = FileOpen($l_s_Script, 2)
	If $l_h_Sh = -1 Then Return False
	FileWrite($l_h_Sh, "PATH=/usr/local/bin:/usr/bin:/bin" & @LF & _
			"if command -v bsdtar >/dev/null 2>&1; then bsdtar -xf '" & $l_s_UZip & "' -C '" & $l_s_UTmp & "'" & @LF & _
			"elif command -v unzip >/dev/null 2>&1; then unzip -q -o '" & $l_s_UZip & "' -d '" & $l_s_UTmp & "'" & @LF & _
			"elif command -v unar >/dev/null 2>&1; then unar -q -f -o '" & $l_s_UTmp & "' '" & $l_s_UZip & "'" & @LF & _
			"else false; fi" & @LF & _
			"echo $? > '" & $l_s_UDone & "'" & @LF)
	FileClose($l_h_Sh)
	If Run('"Z:\bin\sh" "' & Leveler_WineUnixPath($l_s_Script) & '"', @ScriptDir, @SW_HIDE) = 0 Then
		FileDelete($l_s_Script)
		Return False
	EndIf
	Local $l_h_Wait = TimerInit()
	While Not FileExists($l_s_Done) And TimerDiff($l_h_Wait) < 60000
		Sleep(100)
	WEnd
	Local $l_s_Exit = StringStripWS(FileRead($l_s_Done), 3)
	FileDelete($l_s_Done)
	FileDelete($l_s_Script)
	Return $l_s_Exit = "0" And Leveler_UpdateRoot($l_s_Tmp) <> ""
EndFunc

; Folder that holds Factions_Character_Leveler.au3 inside the unpack, or "".
Func Leveler_UpdateRoot($a_s_Tmp)
	If FileExists($a_s_Tmp & "\Factions_Character_Leveler.au3") Then Return $a_s_Tmp
	Local $l_h_Find = FileFindFirstFile($a_s_Tmp & "\*")
	If $l_h_Find = -1 Then Return ""
	Local $l_s_Root = ""
	While True
		Local $l_s_Name = FileFindNextFile($l_h_Find)
		If @error Then ExitLoop
		If $l_s_Name = "." Or $l_s_Name = ".." Then ContinueLoop
		If FileExists($a_s_Tmp & "\" & $l_s_Name & "\Factions_Character_Leveler.au3") Then
			$l_s_Root = $a_s_Tmp & "\" & $l_s_Name
			ExitLoop
		EndIf
	WEnd
	FileClose($l_h_Find)
	Return $l_s_Root
EndFunc

; True when the downloaded scripts already match the files this launch is running.
Func Leveler_UpdateSameTree($a_s_Root)
	If Not Leveler_UpdateSameFile($a_s_Root & "\Factions_Character_Leveler.au3", @ScriptDir & "\Factions_Character_Leveler.au3") Then Return False
	If Not Leveler_UpdateSameFile($a_s_Root & "\maps-rename.txt", @ScriptDir & "\maps-rename.txt") Then Return False
	If Not Leveler_UpdateSameDir($a_s_Root & "\Leveler", @ScriptDir & "\Leveler") Then Return False
	Return Leveler_UpdateSameDir(@ScriptDir & "\Leveler", $a_s_Root & "\Leveler")
EndFunc

Func Leveler_UpdateSameDir($a_s_From, $a_s_To)
	Local $l_h_Find = FileFindFirstFile($a_s_From & "\*.au3")
	If $l_h_Find = -1 Then Return False
	Local $l_b_Same = True
	While True
		Local $l_s_Name = FileFindNextFile($l_h_Find)
		If @error Then ExitLoop
		If Not Leveler_UpdateSameFile($a_s_From & "\" & $l_s_Name, $a_s_To & "\" & $l_s_Name) Then
			$l_b_Same = False
			ExitLoop
		EndIf
	WEnd
	FileClose($l_h_Find)
	Return $l_b_Same
EndFunc

Func Leveler_UpdateSameFile($a_s_A, $a_s_B)
	If Not FileExists($a_s_A) Or Not FileExists($a_s_B) Then Return False
	If FileGetSize($a_s_A) <> FileGetSize($a_s_B) Then Return False
	Local $l_h_A = FileOpen($a_s_A, 16)
	Local $l_h_B = FileOpen($a_s_B, 16)
	If $l_h_A = -1 Or $l_h_B = -1 Then
		If $l_h_A <> -1 Then FileClose($l_h_A)
		If $l_h_B <> -1 Then FileClose($l_h_B)
		Return False
	EndIf
	Local $l_b_Same = FileRead($l_h_A) = FileRead($l_h_B)
	FileClose($l_h_A)
	FileClose($l_h_B)
	Return $l_b_Same
EndFunc

; Copy the downloaded scripts over this folder. Progress is left where it is.
Func Leveler_UpdateApply($a_s_Root)
	If Not Leveler_UpdateCopy($a_s_Root & "\Factions_Character_Leveler.au3", @ScriptDir & "\Factions_Character_Leveler.au3") Then Return False
	If FileExists($a_s_Root & "\README.md") Then
		If Not Leveler_UpdateCopy($a_s_Root & "\README.md", @ScriptDir & "\README.md") Then Return False
	EndIf
	If FileExists($a_s_Root & "\maps-rename.txt") Then
		If Not Leveler_UpdateCopy($a_s_Root & "\maps-rename.txt", @ScriptDir & "\maps-rename.txt") Then Return False
	EndIf
	DirCreate(@ScriptDir & "\Leveler")
	Local $l_h_Find = FileFindFirstFile($a_s_Root & "\Leveler\*.au3")
	If $l_h_Find = -1 Then Return False
	Local $l_b_Ok = True
	While True
		Local $l_s_Name = FileFindNextFile($l_h_Find)
		If @error Then ExitLoop
		If Not Leveler_UpdateCopy($a_s_Root & "\Leveler\" & $l_s_Name, @ScriptDir & "\Leveler\" & $l_s_Name) Then
			$l_b_Ok = False
			ExitLoop
		EndIf
	WEnd
	FileClose($l_h_Find)
	If Not $l_b_Ok Then Return False
	Leveler_UpdateDropRemoved($a_s_Root & "\Leveler")
	Return True
EndFunc

Func Leveler_UpdateCopy($a_s_From, $a_s_To)
	If FileCopy($a_s_From, $a_s_To, 1) Then Return True
	; The running script can refuse a straight overwrite. Replace it through a side copy.
	Local $l_s_Side = $a_s_To & ".new"
	FileDelete($l_s_Side)
	If Not FileCopy($a_s_From, $l_s_Side, 1) Then Return False
	If FileMove($l_s_Side, $a_s_To, 1) Then Return True
	FileDelete($l_s_Side)
	Return False
EndFunc

; Remove a Leveler module that the new copy no longer ships.
Func Leveler_UpdateDropRemoved($a_s_New)
	Local $l_h_Find = FileFindFirstFile(@ScriptDir & "\Leveler\*.au3")
	If $l_h_Find = -1 Then Return
	While True
		Local $l_s_Name = FileFindNextFile($l_h_Find)
		If @error Then ExitLoop
		If Not FileExists($a_s_New & "\" & $l_s_Name) Then FileDelete(@ScriptDir & "\Leveler\" & $l_s_Name)
	WEnd
	FileClose($l_h_Find)
EndFunc

Func Leveler_UpdateWriteSha($a_s_Sha)
	Local $l_h_File = FileOpen(@ScriptDir & "\update.sha", 2)
	If $l_h_File = -1 Then Return False
	FileWrite($l_h_File, $a_s_Sha)
	FileClose($l_h_File)
	Return True
EndFunc

Func Leveler_UpdateCleanup()
	FileDelete(@ScriptDir & "\update.zip")
	DirRemove(@ScriptDir & "\update.unpacking", 1)
	FileDelete(@ScriptDir & "\update.unpack.sh")
	FileDelete(@ScriptDir & "\update.unpack.done")
EndFunc

; Start this script again with the same arguments. False when AutoIt could not be started.
Func Leveler_UpdateRelaunch()
	Local $l_s_Args = ""
	If Not @Compiled Then $l_s_Args = '"' & @ScriptFullPath & '"'
	For $l_i = 1 To $CmdLine[0]
		Local $l_s_One = $CmdLine[$l_i]
		If StringInStr($l_s_One, " ") Or StringInStr($l_s_One, @TAB) Or $l_s_One = "" Then $l_s_One = '"' & $l_s_One & '"'
		If $l_s_Args <> "" Then $l_s_Args &= " "
		$l_s_Args &= $l_s_One
	Next
	Return Run('"' & @AutoItExe & '" ' & $l_s_Args, @ScriptDir) <> 0
EndFunc
