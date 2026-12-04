Unicode true
!include "MUI2.nsh"
!include "LogicLib.nsh"
!include "x64.nsh"
!include "WinVer.nsh"
!include "FileFunc.nsh"

!define LEGACY_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\{A6521DA2-54C8-4A3F-9EB5-69A97F8B7422}_is1"
!define UNINSTALL_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\NEXVARYNetScan"

Name "NEXVARY NetScan"
OutFile "..\artifacts\installer\NEXVARY-NetScan-Setup-v0.2.9.exe"
InstallDir "$LOCALAPPDATA\Programs\NEXVARY NetScan"
InstallDirRegKey HKCU "Software\NEXVARY\NetScan" "InstallDir"
RequestExecutionLevel user
SetCompressor /SOLID lzma
SetCompressorDictSize 32
ShowInstDetails show
ShowUninstDetails show
BrandingText "Nexvary Inc"
VIProductVersion "0.2.9.0"
VIAddVersionKey "ProductName" "NEXVARY NetScan"
VIAddVersionKey "FileDescription" "NEXVARY NetScan installer"
VIAddVersionKey "FileVersion" "0.2.9.0"
VIAddVersionKey "CompanyName" "Nexvary Inc"
VIAddVersionKey "LegalCopyright" "Nexvary Inc"

!define MUI_ICON "..\src\NEXVARY.NetScan\Assets\AppIcon.ico"
!define MUI_UNICON "..\src\NEXVARY.NetScan\Assets\AppIcon.ico"
!define MUI_ABORTWARNING
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_RUN "$INSTDIR\NEXVARY-NetScan.exe"
!define MUI_FINISHPAGE_RUN_NOTCHECKED
!define MUI_FINISHPAGE_LINK "nexvary.com"
!define MUI_FINISHPAGE_LINK_LOCATION "https://nexvary.com/"
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_UNPAGE_FINISH
!insertmacro MUI_LANGUAGE "Arabic"
!insertmacro MUI_LANGUAGE "English"

LangString LegacyBlocked ${LANG_ARABIC} "تعذرت ترقية التثبيت السابق تلقائيًا. أغلق التطبيق، ثم أزل التثبيت السابق من إعدادات تطبيقات Windows وأعد المحاولة."
LangString LegacyBlocked ${LANG_ENGLISH} "The previous installation could not be upgraded automatically. Close NetScan, uninstall the previous version in Windows Apps, and retry."
LangString CloseApp ${LANG_ARABIC} "أغلق NEXVARY NetScan ثم أعد المحاولة. لم تتم إزالة بياناتك."
LangString CloseApp ${LANG_ENGLISH} "Close NEXVARY NetScan and try again. Your application data has not been removed."

Function .onInit
  ${IfNot} ${RunningX64}
    MessageBox MB_OK|MB_ICONSTOP "NEXVARY NetScan requires 64-bit Windows." /SD IDOK
    SetErrorLevel 1
    Abort
  ${EndIf}
  ${IfNot} ${AtLeastBuild} 17763
    MessageBox MB_OK|MB_ICONSTOP "NEXVARY NetScan requires Windows 10 version 1809 or newer." /SD IDOK
    SetErrorLevel 1
    Abort
  ${EndIf}
  SetRegView 64
  ReadRegStr $0 HKCU "${LEGACY_KEY}" "InstallLocation"
  ${If} $0 != ""
    ; Use the registered legacy directory, including installations in a custom path.
    GetFullPathName $0 "$0\NEXVARY-NetScan.exe"
    ${GetParent} "$0" $INSTDIR
  ${EndIf}
FunctionEnd

Section "NEXVARY NetScan" Main
  StrCpy $3 11
  ReadRegStr $0 HKLM "${LEGACY_KEY}" "UninstallString"
  ${If} $0 != ""
    Goto legacy_blocked
  ${EndIf}
  ReadRegStr $0 HKCU "${LEGACY_KEY}" "InstallLocation"
  ${If} $0 != ""
    GetFullPathName $0 "$0\NEXVARY-NetScan.exe"
    ${GetParent} "$0" $0
    ReadRegStr $1 HKCU "${LEGACY_KEY}" "UninstallString"
    StrCpy $3 12
    ${If} $0 != $INSTDIR
      Goto legacy_blocked
    ${EndIf}
    StrCpy $3 13
    ${If} $1 != '"$0\unins000.exe"'
    ${OrIfNot} ${FileExists} "$0\unins000.exe"
      Goto legacy_blocked
    ${EndIf}
    ClearErrors
    ExecWait '"$0\unins000.exe" /VERYSILENT /SUPPRESSMSGBOXES /NORESTART' $2
    StrCpy $3 14
    ${If} ${Errors}
    ${OrIf} $2 != 0
      Goto legacy_blocked
    ${EndIf}
    StrCpy $3 15
    StrCpy $2 0
    wait_legacy_exit:
      ReadRegStr $1 HKCU "${LEGACY_KEY}" "UninstallString"
      ${If} $1 != ""
      ${OrIf} ${FileExists} "$0\unins000.exe"
        IntOp $2 $2 + 1
        ${If} $2 >= 40
          Goto legacy_blocked
        ${EndIf}
        Sleep 250
        Goto wait_legacy_exit
      ${EndIf}
  ${ElseIf} ${FileExists} "$INSTDIR\unins000.exe"
    Goto legacy_blocked
  ${EndIf}
  SetShellVarContext current
  SetOutPath "$INSTDIR"
  SetOverwrite on
  ClearErrors
  File "..\artifacts\publish\NEXVARY-NetScan.exe"
  ${If} ${Errors}
    MessageBox MB_OK|MB_ICONSTOP "$(CloseApp)" /SD IDOK
    SetErrorLevel 1
    Abort
  ${EndIf}
  WriteUninstaller "$INSTDIR\Uninstall-NetScan.exe"
  CreateDirectory "$SMPROGRAMS\NEXVARY NetScan"
  CreateShortcut "$SMPROGRAMS\NEXVARY NetScan\NEXVARY NetScan.lnk" "$INSTDIR\NEXVARY-NetScan.exe"
  WriteRegStr HKCU "Software\NEXVARY\NetScan" "InstallDir" "$INSTDIR"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayName" "NEXVARY NetScan"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "UninstallString" '$\"$INSTDIR\Uninstall-NetScan.exe$\"'
  WriteRegStr HKCU "${UNINSTALL_KEY}" "QuietUninstallString" '$\"$INSTDIR\Uninstall-NetScan.exe$\" /S'
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayIcon" "$INSTDIR\NEXVARY-NetScan.exe"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayVersion" "0.2.9"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "Publisher" "Nexvary Inc"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "URLInfoAbout" "https://nexvary.com/"
  WriteRegDWORD HKCU "${UNINSTALL_KEY}" "NoModify" 1
  WriteRegDWORD HKCU "${UNINSTALL_KEY}" "NoRepair" 1
  DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NEXVARYNetScanPreview"
  Goto install_done

  legacy_blocked:
    MessageBox MB_OK|MB_ICONSTOP "$(LegacyBlocked)" /SD IDOK
    SetErrorLevel $3
    Abort

  install_done:
SectionEnd

Section "Uninstall"
  SetShellVarContext current
  SetRegView 64
  ClearErrors
  Delete "$INSTDIR\NEXVARY-NetScan.exe"
  ${If} ${Errors}
    MessageBox MB_OK|MB_ICONSTOP "$(CloseApp)" /SD IDOK
    SetErrorLevel 1
    Abort
  ${EndIf}
  Delete "$SMPROGRAMS\NEXVARY NetScan\NEXVARY NetScan.lnk"
  RMDir "$SMPROGRAMS\NEXVARY NetScan"
  Delete "$INSTDIR\Uninstall-NetScan.exe"
  RMDir "$INSTDIR"
  DeleteRegKey HKCU "${UNINSTALL_KEY}"
  DeleteRegValue HKCU "Software\NEXVARY\NetScan" "InstallDir"
  DeleteRegKey /ifempty HKCU "Software\NEXVARY\NetScan"
  ; Deliberately retain LocalAppData\NEXVARY\NetScan and all user-created files.
SectionEnd
