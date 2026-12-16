@echo off
setlocal EnableExtensions
title Practica Clase B
for /F "delims=" %%E in ('echo prompt $E^| cmd /d /q') do set "esc=%%E"
:menu
cls
echo.
echo       %esc%[90m--------------------------------------------------------%esc%[0m
echo            %esc%[96mPRACTICA CLASE B%esc%[0m                   Brave
echo       %esc%[90m--------------------------------------------------------%esc%[0m
echo.
echo            [%esc%[92m67%esc%[0m]  Marcar respuestas en la practica abierta
echo            [ F]  Salir del menu
echo.
echo       Deja visible el test en modo aprendizaje.
echo       Si falta el boton, carga la extension en brave://extensions
echo       %LocalAppData%\PracticaClaseB\extension
echo.
choice /n /c 6F0 /m "      Pulsa 67 o F: "
if not "%errorlevel%"=="1" exit /b 0
choice /n /c 70 /m "      Pulsa 7 para marcar o 0 para volver: "
if not "%errorlevel%"=="1" goto menu
powershell.exe -NoProfile -Command ^
  "$ErrorActionPreference='Stop'; Add-Type -AssemblyName UIAutomationClient,UIAutomationTypes;" ^
  "$scope=[Windows.Automation.TreeScope]::Descendants;" ^
  "$name=New-Object Windows.Automation.PropertyCondition([Windows.Automation.AutomationElement]::NameProperty,'Practica Clase B - Marcar respuestas');" ^
  "$buttons=@(foreach ($p in Get-Process -Name brave -ErrorAction SilentlyContinue) {" ^
  "if (!$p.MainWindowHandle -or $p.MainWindowTitle -notmatch 'Conaset|PracticaTest') {continue};" ^
  "$window=[Windows.Automation.AutomationElement]::FromHandle($p.MainWindowHandle);" ^
  "foreach ($button in $window.FindAll($scope,$name)) {" ^
  "if ($button.Current.ControlType -eq [Windows.Automation.ControlType]::Button -and $button.Current.AutomationId -eq 'practica-estado' -and $button.Current.IsEnabled) {$button} } });" ^
  "if ($buttons.Count -eq 0) {Write-Host 'No se encontro el boton. Revisa la extension y recarga el test.'; exit 1};" ^
  "if ($buttons.Count -gt 1) {Write-Host 'Deja un solo test visible en Brave.'; exit 1};" ^
  "$buttons[0].GetCurrentPattern([Windows.Automation.InvokePattern]::Pattern).Invoke();" ^
  "Write-Host 'Solicitud enviada. Comprueba el resultado en la pagina.'"
echo.
pause
goto menu
