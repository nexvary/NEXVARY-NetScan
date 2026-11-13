; Optional Linux-buildable preview installer. Production packaging remains Inno Setup.
Unicode true
!include "MUI2.nsh"
!include "LogicLib.nsh"
!include "x64.nsh"
!include "WinVer.nsh"

Name "NEXVARY NetScan"
OutFile "..\artifacts\installer\NEXVARY-NetScan-Setup-v0.2.9-preview.exe"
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
VIAddVersionKey "FileDescription" "NEXVARY NetScan preview installer"
VIAddVersionKey "FileVersion" "0.2.9.0"
VIAddVersionKey "CompanyName" "Nexvary Inc"
VIAddVersionKey "LegalCopyright" "Nexvary Inc"

!define MUI_ICON "..\src\NEXVARY.NetScan\Assets\AppIcon.ico"
!define MUI_UNICON "..\src\NEXVARY.NetScan\Assets\AppIcon.ico"
!define MUI_ABORTWARNING
!define MUI_WELCOMEPAGE_TEXT "$(PreviewNotice)"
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

LangString PreviewNotice ${LANG_ARABIC} "سيتم تثبيت NEXVARY NetScan 0.2.9 على حسابك الحالي.$\r$\n$\r$\nنسخة تجريبية: لم يكتمل التحقق من التشغيل والتثبيت على Windows. احتفظ بنسخة احتياطية من بياناتك قبل التجربة."
LangString PreviewNotice ${LANG_ENGLISH} "Install NEXVARY NetScan 0.2.9 for the current user.$\r$\n$\r$\nPreview: Windows execution and installation verification is incomplete. Back up your data before testing."
LangString LegacyPresent ${LANG_ARABIC} "توجد نسخة مثبتة باستخدام المثبت السابق. أزلها من إعدادات تطبيقات Windows أولًا، ثم أعد تشغيل هذا المثبت. لن يحذف هذا المثبت سجل الأجهزة أو نتائج الأمان المحفوظة."
LangString LegacyPresent ${LANG_ENGLISH} "An Inno Setup installation already exists. Uninstall it from Windows Apps first, then run this preview installer. This installer does not delete device history or security results."
LangString CloseApp ${LANG_ARABIC} "أغلق NEXVARY NetScan ثم أعد المحاولة. لم تتم إزالة بياناتك."
LangString CloseApp ${LANG_ENGLISH} "Close NEXVARY NetScan and try again. Your application data has not been removed."

Function .onInit
  ${IfNot} ${RunningX64}
    MessageBox MB_OK|MB_ICONSTOP "NEXVARY NetScan requires 64-bit Windows."
    Abort
  ${EndIf}
  ${IfNot} ${AtLeastBuild} 17763
    MessageBox MB_OK|MB_ICONSTOP "NEXVARY NetScan requires Windows 10 version 1809 or newer."
    Abort
  ${EndIf}
  SetRegView 64
FunctionEnd

Section "NEXVARY NetScan" Main
  ; Never overwrite a legacy uninstaller or silently remove an earlier installation.
  ${If} ${FileExists} "$INSTDIR\unins000.exe"
    MessageBox MB_OK|MB_ICONEXCLAMATION "$(LegacyPresent)"
    Abort
  ${EndIf}
  SetShellVarContext current
  SetOutPath "$INSTDIR"
  SetOverwrite on
  ClearErrors
  File "..\artifacts\publish\NEXVARY-NetScan.exe"
  ${If} ${Errors}
    MessageBox MB_OK|MB_ICONSTOP "$(CloseApp)"
    Abort
  ${EndIf}
  WriteUninstaller "$INSTDIR\Uninstall-NetScan.exe"
  CreateDirectory "$SMPROGRAMS\NEXVARY NetScan"
  CreateShortcut "$SMPROGRAMS\NEXVARY NetScan\NEXVARY NetScan.lnk" "$INSTDIR\NEXVARY-NetScan.exe"
  WriteRegStr HKCU "Software\NEXVARY\NetScan" "InstallDir" "$INSTDIR"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NEXVARYNetScanPreview" "DisplayName" "NEXVARY NetScan 0.2.9 (Preview)"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NEXVARYNetScanPreview" "UninstallString" '$\"$INSTDIR\Uninstall-NetScan.exe$\"'
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NEXVARYNetScanPreview" "QuietUninstallString" '$\"$INSTDIR\Uninstall-NetScan.exe$\" /S'
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NEXVARYNetScanPreview" "DisplayIcon" "$INSTDIR\NEXVARY-NetScan.exe"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NEXVARYNetScanPreview" "DisplayVersion" "0.2.9"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NEXVARYNetScanPreview" "Publisher" "Nexvary Inc"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NEXVARYNetScanPreview" "URLInfoAbout" "https://nexvary.com/"
  WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NEXVARYNetScanPreview" "NoModify" 1
  WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NEXVARYNetScanPreview" "NoRepair" 1
SectionEnd

Section "Uninstall"
  SetShellVarContext current
  SetRegView 64
  ClearErrors
  Delete "$INSTDIR\NEXVARY-NetScan.exe"
  ${If} ${Errors}
    MessageBox MB_OK|MB_ICONSTOP "$(CloseApp)"
    Abort
  ${EndIf}
  Delete "$SMPROGRAMS\NEXVARY NetScan\NEXVARY NetScan.lnk"
  RMDir "$SMPROGRAMS\NEXVARY NetScan"
  Delete "$INSTDIR\Uninstall-NetScan.exe"
  RMDir "$INSTDIR"
  DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NEXVARYNetScanPreview"
  DeleteRegValue HKCU "Software\NEXVARY\NetScan" "InstallDir"
  DeleteRegKey /ifempty HKCU "Software\NEXVARY\NetScan"
  ; Deliberately retain LocalAppData\NEXVARY\NetScan and all user-created files.
SectionEnd
