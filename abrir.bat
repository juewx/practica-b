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
echo            [%esc%[92m1%esc%[0m]  Marcar respuestas en la practica abierta
echo            [ F]  Salir del menu
echo.
echo       Deja visible el test de practica de Clase B.
echo       Si falta el boton, carga la extension en brave://extensions
echo       %LocalAppData%\PracticaClaseB\extension
echo.
choice /n /c 1F0 /m "      Pulsa 1 o F: "
if not "%errorlevel%"=="1" exit /b 0
powershell.exe -NoProfile -Command ^
  "$ErrorActionPreference='Stop'; Add-Type -AssemblyName UIAutomationClient,UIAutomationTypes;" ^
  "$scope=[Windows.Automation.TreeScope]::Descendants;" ^
  "$name=New-Object Windows.Automation.PropertyCondition([Windows.Automation.AutomationElement]::NameProperty,'Practica Clase B - Marcar respuestas');" ^
  "$docs=New-Object Windows.Automation.PropertyCondition([Windows.Automation.AutomationElement]::ControlTypeProperty,[Windows.Automation.ControlType]::Document);" ^
  "$foundTest=$false; $buttons=@(foreach ($p in Get-Process -Name brave -ErrorAction SilentlyContinue) {" ^
  "if (!$p.MainWindowHandle -or $p.MainWindowTitle -notmatch 'Conaset|PracticaTest') {continue};" ^
  "$window=[Windows.Automation.AutomationElement]::FromHandle($p.MainWindowHandle);" ^
  "foreach ($doc in $window.FindAll($scope,$docs)) { if ($doc.GetCurrentPropertyValue([Windows.Automation.ValuePattern]::ValueProperty) -notmatch '^https://practicatest\.cl/examen-teorico/clase-B/test-online(?:[?#]|$)') {continue}; $foundTest=$true; foreach ($button in $doc.FindAll($scope,$name)) {" ^
  "if ($button.Current.ControlType -eq [Windows.Automation.ControlType]::Button -and $button.Current.IsEnabled) {$button} } } });" ^
  "if (!$foundTest) {Write-Host 'Deja la pestana del simulador Clase B visible en Brave.'; exit 1}; if ($buttons.Count -eq 0) {Write-Host 'Test detectado. Recarga la extension en brave://extensions y despues la pagina cuando puedas reiniciar la practica.'; exit 1};" ^
  "if ($buttons.Count -gt 1) {Write-Host 'Deja un solo test visible en Brave.'; exit 1};" ^
  "$buttons[0].GetCurrentPattern([Windows.Automation.InvokePattern]::Pattern).Invoke();" ^
  "Write-Host 'Solicitud enviada. Comprueba el resultado en la pagina.'"
echo.
pause
goto menu
