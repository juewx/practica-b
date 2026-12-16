@echo off
setlocal EnableExtensions
title Practica Clase B
for /F "delims=" %%E in ('echo prompt $E^| cmd /d /q') do set "esc=%%E"
:menu
cls
echo.
echo       %esc%[90m--------------------------------------------------------%esc%[0m
echo            %esc%[96mPRACTICA CLASE B%esc%[0m        Chrome / Edge / Brave
echo       %esc%[90m--------------------------------------------------------%esc%[0m
echo.
echo            [%esc%[92m1%esc%[0m]  Marcar respuestas en la practica abierta
echo            [ H]  Ver los pasos de instalacion y uso
echo            [ F]  Salir del menu
echo.
echo       Deja visible el test de practica de Clase B.
echo       Carpeta para cargar la extension en el navegador:
echo       %LocalAppData%\PracticaClaseB\extension
echo.
choice /n /c 1HF0 /m "      Pulsa 1, H o F: "
if "%errorlevel%"=="2" goto ayuda
if not "%errorlevel%"=="1" exit /b 0
powershell.exe -NoProfile -Command ^
  "$ErrorActionPreference='Stop'; Add-Type -AssemblyName UIAutomationClient,UIAutomationTypes;" ^
  "$scope=[Windows.Automation.TreeScope]::Descendants;" ^
  "$name=New-Object Windows.Automation.PropertyCondition([Windows.Automation.AutomationElement]::NameProperty,'Practica Clase B - Marcar respuestas');" ^
  "$docs=New-Object Windows.Automation.PropertyCondition([Windows.Automation.AutomationElement]::ControlTypeProperty,[Windows.Automation.ControlType]::Document);" ^
  "$browsers=@{brave='brave://extensions';chrome='chrome://extensions';msedge='edge://extensions'};" ^
  "$root=[Windows.Automation.AutomationElement]::RootElement;" ^
  "$windows=$root.FindAll([Windows.Automation.TreeScope]::Children,[Windows.Automation.Condition]::TrueCondition);" ^
  "$tests=@(foreach ($window in $windows) {" ^
  "if ($window.Current.IsOffscreen -or $window.Current.Name -notmatch 'Conaset|PracticaTest') {continue};" ^
  "$browser=(Get-Process -Id $window.Current.ProcessId -ErrorAction SilentlyContinue).ProcessName;" ^
  "if (!$browser -or !$browsers.ContainsKey($browser)) {continue};" ^
  "foreach ($doc in $window.FindAll($scope,$docs)) {" ^
  "if ($doc.Current.IsOffscreen) {continue};" ^
  "$url=$doc.GetCurrentPropertyValue([Windows.Automation.ValuePattern]::ValueProperty);" ^
  "if ($url -match '^https://practicatest\.cl/examen-teorico/clase-B/test-online/?(?:[?#]|$)') {" ^
  "[pscustomobject]@{Page=$doc; Extensions=$browsers[$browser]} } } });" ^
  "if (!$tests.Count) {Write-Host 'Deja visible el simulador Clase B en Chrome, Edge o Brave.'; exit 1};" ^
  "$ready=@($tests | Where-Object { $_.Page.FindFirst($scope,$name) }); if ($ready.Count -eq 1) {$tests=$ready};" ^
  "if ($tests.Count -gt 1) {Write-Host 'Hay varios tests. Minimiza las otras ventanas y pulsa 1.'; exit 1};" ^
  "$test=$tests[0]; $button=$test.Page.FindFirst($scope,$name);" ^
  "if (!$button -or $button.Current.ControlType -ne [Windows.Automation.ControlType]::Button) {" ^
  "Write-Host 'Test detectado. Carga o actualiza la extension en' $test.Extensions; Write-Host 'Luego recarga la pagina cuando puedas reiniciar la practica.'; exit 1};" ^
  "if (!$button.Current.IsEnabled) {Write-Host 'La practica ya se esta procesando.'; exit 1};" ^
  "$button.GetCurrentPattern([Windows.Automation.InvokePattern]::Pattern).Invoke();" ^
  "Write-Host 'Solicitud enviada. Comprueba el resultado en la pagina.'"
echo.
pause
goto menu

:ayuda
cls
echo.
echo       PRIMERA VEZ EN ESTE NAVEGADOR
echo.
echo       1. Escribe en la barra de direcciones la ruta que corresponda:
echo          Chrome     chrome://extensions
echo          Edge       edge://extensions
echo          Brave      brave://extensions
echo.
echo       2. Activa Modo de desarrollador y elige Cargar descomprimida.
echo          Selecciona esta carpeta:
echo          %LocalAppData%\PracticaClaseB\extension
echo.
echo          Si ya esta instalada, pulsa Recargar en Practica Clase B.
echo.
echo       3. Abre el test o recargalo cuando puedas reiniciarlo.
echo          Deja un solo test visible. Vuelve al menu y pulsa 1.
echo.
pause
goto menu
