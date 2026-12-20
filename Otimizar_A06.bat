@echo off
setlocal EnableExtensions EnableDelayedExpansion
title Otimizador Galaxy A06 - Backup + Otimizacao sem reset
cd /d "%~dp0"

rem ================================================================
rem  Otimizador Galaxy A06 (funciona em outros Samsung/Android 11+)
rem  Requisitos: ADB (Platform Tools) nesta pasta ou no PATH,
rem  e "Depuracao USB" ativada no celular.
rem  Nada e apagado do celular. Tudo pode ser desfeito (opcao 4).
rem ================================================================

set "ADB=adb"
if exist "%~dp0adb.exe" set "ADB=%~dp0adb.exe"

"%ADB%" version >nul 2>&1
if errorlevel 1 (
  echo.
  echo  [ERRO] ADB nao encontrado.
  echo  Baixe o "SDK Platform-Tools for Windows" no site oficial:
  echo  https://developer.android.com/tools/releases/platform-tools
  echo  Extraia e coloque este .bat DENTRO da pasta platform-tools.
  echo.
  pause
  exit /b 1
)
"%ADB%" start-server >nul 2>&1

for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyy-MM-dd_HHmm"') do set "DATA=%%i"

rem Apps pre-instalados que podem ser desativados com seguranca (reversivel)
set "LISTA=com.facebook.appmanager com.facebook.services com.facebook.system com.samsung.android.app.tips com.samsung.android.game.gamehome com.samsung.android.game.gametools com.samsung.android.app.spage com.samsung.android.ardrawing com.samsung.android.aremoji com.sec.android.app.kidshome com.samsung.android.kidsinstaller com.samsung.android.app.watchmanagerstub com.samsung.android.bixby.agent com.samsung.android.bixby.wakeup com.samsung.android.visionintelligence com.samsung.android.bixbyvision.framework"

:menu
cls
echo ================================================================
echo           OTIMIZADOR GALAXY A06  -  sem resetar
echo ================================================================
call :verificar || goto :fim
echo.
echo   1 - Backup dos arquivos (fotos, videos, docs, downloads, WhatsApp)
echo   2 - Otimizacao segura (cache, TRIM, apps, animacoes)
echo   3 - Desativar apps pre-instalados inuteis (opcional)
echo   4 - Desfazer (reativar apps e voltar animacoes ao normal)
echo   5 - Fazer TUDO: backup + otimizacao
echo   0 - Sair
echo.
choice /c 123450 /n /m "Escolha uma opcao: "
if errorlevel 6 goto :fim
if errorlevel 5 (call :backup & call :otimizar & goto :pausa)
if errorlevel 4 (call :desfazer & goto :pausa)
if errorlevel 3 (call :bloat & goto :pausa)
if errorlevel 2 (call :otimizar & goto :pausa)
if errorlevel 1 (call :backup & goto :pausa)

:pausa
echo.
pause
goto :menu

rem ----------------------------------------------------------------
:verificar
"%ADB%" get-state 2>nul | find "device" >nul
if errorlevel 1 (
  echo.
  echo  [!] Celular nao detectado ou nao autorizado.
  echo      1. Ligue o cabo USB (de preferencia o original^)
  echo      2. No celular, ative a Depuracao USB
  echo      3. Toque em "Permitir" na janela que aparece no celular
  echo.
  choice /c TS /n /m "  [T] Tentar de novo   [S] Sair : "
  if errorlevel 2 exit /b 1
  goto :verificar
)
for /f "delims=" %%m in ('"%ADB%" shell getprop ro.product.model') do set "MODELO=%%m"
for /f "delims=" %%v in ('"%ADB%" shell getprop ro.build.version.release') do set "ANDROID=%%v"
echo   Conectado: !MODELO!  ^|  Android !ANDROID!
exit /b 0

rem ----------------------------------------------------------------
:backup
set "BK=%~dp0Backup_A06_%DATA%"
mkdir "%BK%" 2>nul
echo.
echo === BACKUP para: %BK%
echo     (nada sera apagado do celular)
echo.
for %%p in (DCIM Pictures Movies Music Documents Download Recordings "Android/media/com.whatsapp/WhatsApp/Media" "Android/media/com.whatsapp.w4b/WhatsApp Business/Media") do call :puxar %%p
"%ADB%" shell pm list packages -3 > "%BK%\lista_apps_instalados.txt"
echo.
echo   Tamanho total copiado:
powershell -NoProfile -Command "'   {0:N2} GB' -f ((Get-ChildItem -LiteralPath '%BK%' -Recurse -File | Measure-Object Length -Sum).Sum/1GB)"
echo.
echo   Backup concluido. Confira as fotos no PC ANTES de apagar algo do celular.
echo   Contatos e mensagens: use a conta Google/Samsung e o backup do WhatsApp.
exit /b 0

:puxar
set "SRC=%~1"
set "DST=!SRC:/=_!"
set "DST=!DST: =_!"
"%ADB%" shell "[ -d '/sdcard/!SRC!' ] && echo SIM" 2>nul | find "SIM" >nul
if errorlevel 1 (
  echo   [pulando] /sdcard/!SRC! nao existe
  exit /b 0
)
echo   Copiando /sdcard/!SRC! ...
mkdir "%BK%\!DST!" 2>nul
"%ADB%" pull -a "/sdcard/!SRC!/." "%BK%\!DST!"
exit /b 0

rem ----------------------------------------------------------------
:otimizar
echo.
echo === OTIMIZACAO SEGURA (nao apaga fotos, apps nem contas)
echo.
echo   Espaco ANTES:
"%ADB%" shell df -h /data
echo.
echo [1/6] Limpando o cache de todos os apps...
"%ADB%" shell pm trim-caches 999G
echo [2/6] Fechando apps em segundo plano...
"%ADB%" shell am kill-all
echo [3/6] Deixando as animacoes mais rapidas (0.5x)...
"%ADB%" shell settings put global window_animation_scale 0.5
"%ADB%" shell settings put global transition_animation_scale 0.5
"%ADB%" shell settings put global animator_duration_scale 0.5
echo [4/6] Manutencao do armazenamento (TRIM)...
"%ADB%" shell sm idle-maint run
echo [5/6] Otimizando o codigo dos apps. Pode levar de 10 a 30 min.
echo       NAO desconecte o cabo. Pode usar o PC normalmente.
"%ADB%" shell cmd package bg-dexopt-job
echo [6/6] Pronto.
echo.
echo   Espaco DEPOIS:
"%ADB%" shell df -h /data
echo.
echo   Dica: reinicie o celular agora para completar a otimizacao.
choice /c SN /n /m "  Reiniciar o celular agora? [S/N] : "
if errorlevel 2 exit /b 0
"%ADB%" reboot
exit /b 0

rem ----------------------------------------------------------------
:bloat
echo.
echo === DESATIVAR APPS PRE-INSTALADOS (reversivel pela opcao 4)
echo.
"%ADB%" shell pm list packages > "%TEMP%\a06_pkgs.txt"
set "ACHADOS="
for %%a in (%LISTA%) do (
  findstr /b /c:"package:%%a" "%TEMP%\a06_pkgs.txt" >nul && (
    echo   - %%a
    set "ACHADOS=!ACHADOS! %%a"
  )
)
if not defined ACHADOS (
  echo   Nenhum app da lista encontrado neste aparelho.
  exit /b 0
)
echo.
echo   Sao apps do Facebook de sistema, Dicas, Game Launcher, Samsung Free,
echo   AR Emoji, Kids e Bixby. Nao afetam ligacoes, camera nem WhatsApp.
choice /c SN /n /m "  Desativar esses apps? [S/N] : "
if errorlevel 2 exit /b 0
for %%a in (!ACHADOS!) do (
  "%ADB%" shell pm disable-user --user 0 %%a >nul 2>&1 && (
    echo   [ok] %%a desativado
    echo %%a>> "%~dp0apps_desativados.txt"
  ) || echo   [falhou] %%a
)
exit /b 0

rem ----------------------------------------------------------------
:desfazer
echo.
echo === DESFAZER
if exist "%~dp0apps_desativados.txt" (
  for /f "usebackq delims=" %%a in ("%~dp0apps_desativados.txt") do (
    "%ADB%" shell pm enable --user 0 %%a >nul 2>&1 && echo   [ok] %%a reativado
  )
  del "%~dp0apps_desativados.txt"
) else (
  echo   Nenhum app desativado por este script.
)
"%ADB%" shell settings put global window_animation_scale 1
"%ADB%" shell settings put global transition_animation_scale 1
"%ADB%" shell settings put global animator_duration_scale 1
echo   Animacoes voltaram ao normal (1x).
exit /b 0

:fim
endlocal
exit /b 0
