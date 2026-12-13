; Reinhard Code — Setup para instalação em outro PC (esposa)
; Compilar: makensis.exe ReinhardCode.nsi   (NSIS 3.x, a partir desta pasta)

Unicode true
RequestExecutionLevel user

!define APPNAME "Reinhard Code"
!define APPVERSION "0.2.0"
!define PUBLISHER "Reinhard"
!define PAYLOAD "payload"

Name "${APPNAME} ${APPVERSION}"
OutFile "Reinhard-Code-Setup.exe"
InstallDir "$LOCALAPPDATA\Programs\Reinhard Code"
InstallDirRegKey HKCU "Software\ReinhardCode" "InstallDir"

!include "MUI2.nsh"
!include "LogicLib.nsh"
!include "nsDialogs.nsh"

!define MUI_ABORTWARNING
!define MUI_ICON "..\src-tauri\icons\icon.ico"
!define MUI_UNICON "..\src-tauri\icons\icon.ico"
!define MUI_FINISHPAGE_RUN "$INSTDIR\Reinhard Code.exe"
!define MUI_FINISHPAGE_RUN_TEXT "Abrir o Reinhard Code agora"
!define MUI_FINISHPAGE_LINK "Guia rápido (LEIA-ME)"
!define MUI_FINISHPAGE_LINK_LOCATION "$INSTDIR\LEIA-ME.txt"

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

!insertmacro MUI_LANGUAGE "PortugueseBR"

VIProductVersion "0.2.0.0"
VIAddVersionKey "ProductName" "${APPNAME}"
VIAddVersionKey "CompanyName" "${PUBLISHER}"
VIAddVersionKey "FileVersion" "${APPVERSION}"
VIAddVersionKey "ProductVersion" "${APPVERSION}"

Var OllamaExe

Function .onInit
  ; Update silencioso (auto-update do app): nunca repete os extras pesados.
  ${If} ${Silent}
    SectionSetFlags 2 0
    SectionSetFlags 3 0
    SectionSetFlags 4 0
  ${EndIf}
  ; Teste silencioso sem downloads gigantes: RC_NO_EXTRAS=1 no ambiente.
  ReadEnvStr $0 "RC_NO_EXTRAS"
  ${If} $0 == "1"
    ; Índices: 0=principal, 1=atalho, 2=Ollama, 3=Modelo, 4=Voz
    SectionSetFlags 2 0
    SectionSetFlags 3 0
    SectionSetFlags 4 0
  ${EndIf}
  StrCpy $OllamaExe "$LOCALAPPDATA\Programs\Ollama\ollama.exe"
FunctionEnd

Section "Reinhard Code (obrigatório)" SEC_MAIN
  SectionIn RO
  SetOutPath "$INSTDIR"

  ; --- WebView2 Runtime (pré-requisito do Tauri) ---
  ClearErrors
  ReadRegStr $0 HKLM "SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}" "pv"
  ${If} $0 == ""
    ReadRegStr $0 HKCU "Software\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}" "pv"
  ${EndIf}
  ${If} $0 == ""
    DetailPrint "Baixando o WebView2 Runtime (pré-requisito)..."
    NSISdl::download "https://go.microsoft.com/fwlink/p/?LinkId=2124703" "$TEMP\MicrosoftEdgeWebview2Setup.exe"
    Pop $0
    ${If} $0 == "success"
      DetailPrint "Instalando o WebView2 Runtime..."
      ExecWait '"$TEMP\MicrosoftEdgeWebview2Setup.exe" /silent /install' $1
      Delete "$TEMP\MicrosoftEdgeWebview2Setup.exe"
    ${Else}
      DetailPrint "Aviso: não consegui baixar o WebView2 agora. Se o app não abrir, instale-o em https://developer.microsoft.com/microsoft-edge/webview2/"
    ${EndIf}
  ${EndIf}

  File "${PAYLOAD}\Reinhard Code.exe"
  File "LEIA-ME.txt"

  ; --- Atalhos do Menu Iniciar (sempre) ---
  CreateDirectory "$SMPROGRAMS\Reinhard Code"
  CreateShortcut "$SMPROGRAMS\Reinhard Code\Reinhard Code.lnk" "$INSTDIR\Reinhard Code.exe" "" "$INSTDIR\Reinhard Code.exe" 0
  CreateShortcut "$SMPROGRAMS\Reinhard Code\Desinstalar.lnk" "$INSTDIR\Uninstall.exe" "" "$INSTDIR\Uninstall.exe" 0

  ; --- Configuração inicial (só na primeira instalação) ---
  ${IfNot} ${FileExists} "$APPDATA\com.reinhard.code\settings.json"
    CreateDirectory "$APPDATA\com.reinhard.code"
    FileOpen $0 "$APPDATA\com.reinhard.code\settings.json" w
    FileWrite $0 '{"provider":"combo","local_model":"qwen3:8b","local_base_url":"http://localhost:11434/v1","provider_models":{"combo":"deepseek-v4.1-flash-free"},"system_prompt_preset":"combo2x_folha_ofensiva_v5","theme":"zinc","accent":"rose","max_tokens":4096,"close_to_tray":true,"local_engine":{"runtime":"ollama","num_ctx":8192,"num_thread":0,"num_gpu":-1,"num_batch":512,"flash_attention":true,"kv_cache_q8":true,"use_mmap":true,"keep_alive":"30m","temperature":0.7,"top_p":0.9,"num_predict":-1,"repeat_penalty":1.05,"auto_tune":true,"warmup":true,"num_parallel":1,"max_loaded":1,"think":"off"}}'
    FileClose $0
    DetailPrint "Configuração inicial criada (provedor Combo, modelo local qwen3:8b)."
  ${EndIf}

  ; --- Desinstalador + registro ---
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  WriteRegStr HKCU "Software\ReinhardCode" "InstallDir" "$INSTDIR"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ReinhardCode" "DisplayName" "${APPNAME}"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ReinhardCode" "DisplayVersion" "${APPVERSION}"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ReinhardCode" "Publisher" "${PUBLISHER}"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ReinhardCode" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ReinhardCode" "DisplayIcon" "$INSTDIR\Reinhard Code.exe"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ReinhardCode" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ReinhardCode" "NoModify" 1
  WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ReinhardCode" "NoRepair" 1
  WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ReinhardCode" "EstimatedSize" 16000
SectionEnd

Section "Atalho na Área de Trabalho" SEC_SHORTCUT
  CreateShortcut "$DESKTOP\Reinhard Code.lnk" "$INSTDIR\Reinhard Code.exe" "" "$INSTDIR\Reinhard Code.exe" 0
SectionEnd

Section "Ollama — motor de IA local (2 GB)" SEC_OLLAMA
  ${IfNot} ${FileExists} "$OllamaExe"
    DetailPrint "Baixando o instalador do Ollama (pode demorar)..."
    NSISdl::download "https://ollama.com/download/OllamaSetup.exe" "$TEMP\OllamaSetup.exe"
    Pop $0
    ${If} $0 == "success"
      DetailPrint "Instalando o Ollama... (se uma janela do Ollama abrir, conclua-a)"
      ExecWait '"$TEMP\OllamaSetup.exe" /S' $1
      Delete "$TEMP\OllamaSetup.exe"
    ${Else}
      DetailPrint "Aviso: download do Ollama falhou. Baixe depois em https://ollama.com/download"
    ${EndIf}
  ${Else}
    DetailPrint "Ollama já está instalado neste PC."
  ${EndIf}
SectionEnd

Section "Modelo local Qwen3 8B (~5 GB, roda sem internet)" SEC_MODEL
  ${If} ${FileExists} "$OllamaExe"
    DetailPrint "Baixando o modelo Qwen3 8B pelo Ollama (demora; não feche a janela)..."
    nsExec::ExecToLog '"$OllamaExe" pull qwen3:8b'
    Pop $0
    DetailPrint "Código de saída do download do modelo: $0"
  ${Else}
    DetailPrint "Pulando: Ollama não encontrado (marque a caixa do Ollama ou instale-o depois)."
  ${EndIf}
SectionEnd

Section "Voz por microfone — Whisper (~490 MB)" SEC_VOICE
  CreateDirectory "$APPDATA\com.reinhard.code\tools\whisper"
  SetOutPath "$APPDATA\com.reinhard.code\tools\whisper"
  File "${PAYLOAD}\whisper\whisper-cli.exe"
  File "${PAYLOAD}\whisper\*.dll"
  ${IfNot} ${FileExists} "$APPDATA\com.reinhard.code\tools\whisper\ggml-small.bin"
    DetailPrint "Baixando o modelo de voz ggml-small (488 MB)..."
    NSISdl::download "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-small.bin" "$APPDATA\com.reinhard.code\tools\whisper\ggml-small.bin"
    Pop $0
    ${If} $0 != "success"
      DetailPrint "Aviso: o modelo de voz não baixou agora. O ditado por voz precisa dele (488 MB) — baixe depois pelo app."
      Delete "$APPDATA\com.reinhard.code\tools\whisper\ggml-small.bin"
    ${EndIf}
  ${EndIf}
  SetOutPath "$INSTDIR"
SectionEnd

; --- Desinstalador ---
Section "Uninstall"
  Delete "$DESKTOP\Reinhard Code.lnk"
  RMDir /r "$SMPROGRAMS\Reinhard Code"
  Delete "$INSTDIR\Reinhard Code.exe"
  Delete "$INSTDIR\LEIA-ME.txt"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
  DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ReinhardCode"
  DeleteRegKey HKCU "Software\ReinhardCode"
  ; Dados do usuário em %APPDATA%\com.reinhard.code são mantidos de propósito.
SectionEnd
