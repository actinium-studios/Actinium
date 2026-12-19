
!include "MUI2.nsh"
!include "LogicLib.nsh"

!define APPNAME "Actinium"
!ifndef VERSION
  !error "VERSION was not supplied; run package/windows/build.ps1."
!endif
!ifndef BINARY_PATH
  !define BINARY_PATH "target/x86_64-pc-windows-gnu/release/Actinium.exe"
!endif
!ifndef OUTPUT_PATH
  !define OUTPUT_PATH "dist/Actinium-Setup.exe"
!endif
!define APPID "top.actinium.Actinium"
!define PUBLISHER "Actinium Studio"

Name "${APPNAME}"
OutFile "${OUTPUT_PATH}"
InstallDir "$PROGRAMFILES64\Actinium"
InstallDirRegKey HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${APPID}" "InstallLocation"

RequestExecutionLevel admin
Unicode True
SetCompressor /SOLID lzma

Icon "package/windows/Actinium.ico"
UninstallIcon "package/windows/Actinium.ico"

!define MUI_ABORTWARNING
!define MUI_ICON "package/windows/Actinium.ico"
!define MUI_UNICON "package/windows/Actinium.ico"

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_LICENSE "LICENSE"
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

!insertmacro MUI_LANGUAGE "English"

Section "Actinium" MainSection

    SetOutPath "$INSTDIR"

    File "${BINARY_PATH}"
    File "LICENSE"

    CreateDirectory "$SMPROGRAMS\Actinium"
    CreateShortcut "$SMPROGRAMS\Actinium\Actinium.lnk" "$INSTDIR\Actinium.exe"

    WriteUninstaller "$INSTDIR\Uninstall.exe"

    WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${APPID}" "DisplayName" "${APPNAME}"
    WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${APPID}" "DisplayVersion" "${VERSION}"
    WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${APPID}" "Publisher" "${PUBLISHER}"
    WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${APPID}" "InstallLocation" "$INSTDIR"
    WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${APPID}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
    WriteRegDWORD HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${APPID}" "NoModify" 1
    WriteRegDWORD HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${APPID}" "NoRepair" 1

SectionEnd

Section "Desktop shortcut" DesktopShortcut
    CreateShortcut "$DESKTOP\Actinium.lnk" "$INSTDIR\Actinium.exe"
SectionEnd

Section "Uninstall"

    Delete "$INSTDIR\Actinium.exe"
    Delete "$INSTDIR\LICENSE"
    Delete "$INSTDIR\Uninstall.exe"

    Delete "$SMPROGRAMS\Actinium\Actinium.lnk"
    RMDir "$SMPROGRAMS\Actinium"

    Delete "$DESKTOP\Actinium.lnk"

    DeleteRegKey HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${APPID}"

    RMDir "$INSTDIR"

SectionEnd
