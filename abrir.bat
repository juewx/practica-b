@echo off
setlocal EnableExtensions
title Practica Clase B - Brave
set "perfil=%~dp0perfil"
set "extension=%~dp0extension"
set "brave=%ProgramFiles%\BraveSoftware\Brave-Browser\Application\brave.exe"
if not exist "%brave%" set "brave=%LocalAppData%\BraveSoftware\Brave-Browser\Application\brave.exe"
for /F "delims=" %%E in ('echo prompt $E^| cmd /d /q') do set "esc=%%E"
set "mensaje=Elige una opcion."

:menu
cls
echo.
echo.
echo       %esc%[90m--------------------------------------------------------%esc%[0m
echo.
echo            %esc%[96mPRACTICA CLASE B%esc%[0m                    Brave
echo.
echo            [%esc%[92m67%esc%[0m]  Abrir o mostrar la ventana de practica
echo            [ F]  Cerrar la ventana de practica y salir
echo            [ 0]  Salir solo del menu
echo.
echo       %esc%[90m--------------------------------------------------------%esc%[0m
echo.
echo            %mensaje%
echo.
choice /n /c 6F0 /m "           Pulsa 67, F o 0: "
if errorlevel 3 exit /b 0
if errorlevel 2 goto terminar
if not errorlevel 1 exit /b 1
choice /n /c 70 /m "           Pulsa 7 para abrir o 0 para volver: "
if errorlevel 2 goto menu
if not errorlevel 1 exit /b 1
set "accion=mostrar"
call :ventana
if errorlevel 2 goto errorVentana
if not errorlevel 1 (
  set "mensaje=La ventana ya estaba abierta."
  goto menu
)
if not exist "%brave%" (
  set "mensaje=No se encontro Brave en este equipo."
  goto menu
)
if not exist "%extension%\manifest.json" (
  set "mensaje=Ejecuta instalar.bat antes de abrir el programa."
  goto menu
)
ver >nul
start "" "%brave%" --no-first-run --user-data-dir="%perfil%" --load-extension="%extension%" "about:blank"
if errorlevel 1 goto errorVentana
set "mensaje=Brave iniciado. Vuelve aqui y pulsa F al terminar."
goto menu

:terminar
echo Si Brave pregunta, confirma Cerrar todo en la ventana de practica.
set "accion=cerrar"
call :ventana
if errorlevel 2 goto errorVentana
exit /b 0

:errorVentana
set "mensaje=Revisa Brave y cierra la ventana de practica manualmente."
goto menu

:ventana
powershell.exe -NoProfile -Command ^
  "$ErrorActionPreference='Stop'; try {" ^
  "$arg='--user-data-dir=' + [char]34 + $env:perfil + [char]34;" ^
  "$proc=Get-CimInstance Win32_Process -Filter 'Name=''brave.exe''' | Where-Object { $_.CommandLine -and $_.CommandLine.Contains($arg) -and $_.CommandLine -notmatch ' --type=' } | Select-Object -First 1;" ^
  "if (!$proc) {exit 1}; $browser=Get-Process -Id $proc.ProcessId;" ^
  "if ($env:accion -eq 'mostrar') { if (!$browser.MainWindowHandle) {exit 1}; (New-Object -ComObject WScript.Shell).AppActivate($browser.Id) | Out-Null; exit 0 };" ^
  "if (!$browser.MainWindowHandle -or !$browser.CloseMainWindow()) {exit 2};" ^
  "if (!$browser.WaitForExit(30000)) {exit 2}; exit 0" ^
  "} catch {Write-Host $_.Exception.Message; exit 2}"
exit /b %errorlevel%
