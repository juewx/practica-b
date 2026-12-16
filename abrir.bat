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
echo            [%esc%[92m1%esc%[0m]  Marcar respuestas en el test abierto
echo            [ H]  Ayuda
echo            [ F]  Salir del menu
echo.
echo       Deja visible una sola ventana con el test de PracticaTest.
echo.
choice /n /c 1HF0 /m "      Pulsa 1, H o F: "
if "%errorlevel%"=="2" goto ayuda
if not "%errorlevel%"=="1" exit /b 0
echo.
echo Leyendo el test...
powershell.exe -NoProfile -Command ^
  "$ErrorActionPreference='Stop'; Add-Type -AssemblyName UIAutomationClient,UIAutomationTypes;" ^
  "function Find-Controls($parent, $type) {" ^
  "  $property=[Windows.Automation.AutomationElement]::ControlTypeProperty;" ^
  "  $filter=New-Object Windows.Automation.PropertyCondition($property,[Windows.Automation.ControlType]::$type);" ^
  "  $parent.FindAll([Windows.Automation.TreeScope]::Descendants,$filter)" ^
  "};" ^
  "function Find-PracticePages {" ^
  "  $root=[Windows.Automation.AutomationElement]::RootElement;" ^
  "  $windows=$root.FindAll([Windows.Automation.TreeScope]::Children,[Windows.Automation.Condition]::TrueCondition);" ^
  "  foreach ($window in $windows) {" ^
  "    if ($window.Current.IsOffscreen -or $window.Current.Name -notmatch 'Conaset|PracticaTest') {continue};" ^
  "    $browser=Get-Process -Id $window.Current.ProcessId -ErrorAction SilentlyContinue;" ^
  "    if ($browser.ProcessName -notin 'brave','chrome','msedge') {continue};" ^
  "    foreach ($doc in Find-Controls $window Document) {" ^
  "      if ($doc.Current.IsOffscreen) {continue};" ^
  "      $url=$doc.GetCurrentPropertyValue([Windows.Automation.ValuePattern]::ValueProperty);" ^
  "      if ($url -match '^https://practicatest\.cl/examen-teorico/clase-B/test-online/?(?:[?#]|$)') {$doc}" ^
  "    }" ^
  "  }" ^
  "};" ^
  "function Get-PracticeOption($list) {" ^
  "  $items=@(Find-Controls $list ListItem);" ^
  "  if ($items.Count -lt 2 -or $items.Count -gt 9) {return};" ^
  "  $seen=@{}; $answer=$null; $group=$null;" ^
  "  foreach ($item in $items) {" ^
  "    $id=$item.Current.AutomationId;" ^
  "    if ($id -notmatch '^([0-9]+)([1-9])([01])$') {return};" ^
  "    if (!$group) {$group=$Matches[1]};" ^
  "    $number=[int]$Matches[2];" ^
  "    if ($group -ne $Matches[1] -or $number -gt $items.Count -or $seen[$number]) {return};" ^
  "    $seen[$number]=$true;" ^
  "    if ($Matches[3] -eq '1') {if ($answer) {return}; $answer=$item}" ^
  "  }" ^
  "  return $answer" ^
  "};" ^
  "try {" ^
  "  $pages=@(Find-PracticePages);" ^
  "  if (!$pages.Count) {Write-Host 'Selecciona la pestana del test Clase B y vuelve a pulsar 1.'; exit 1};" ^
  "  if ($pages.Count -gt 1) {Write-Host 'Hay varios tests. Minimiza las otras ventanas y pulsa 1.'; exit 1};" ^
  "  $lists=@(Find-Controls $pages[0] List | Where-Object {$_.Current.ClassName -match '\btest_simple\b'});" ^
  "  if (!$lists.Count) {Write-Host 'No se encontraron opciones. Espera a que cargue el test.'; exit 1};" ^
  "  $pending=@(); $index=0;" ^
  "  foreach ($list in $lists) {" ^
  "    $index++; $answer=Get-PracticeOption $list;" ^
  "    if (!$answer) {$pending+=$index; continue};" ^
  "    if ($answer.Current.ClassName -match '\bactive\b') {continue};" ^
  "    if ($list.Current.ClassName -match '\bread_only\b') {$pending+=$index; continue};" ^
  "    $links=@(Find-Controls $answer Hyperlink);" ^
  "    if ($links.Count -ne 1 -or !$links[0].Current.IsEnabled -or $links[0].Current.Name -notmatch '^[A-I]\)') {$pending+=$index; continue};" ^
  "    $links[0].GetCurrentPattern([Windows.Automation.InvokePattern]::Pattern).Invoke();" ^
  "    for ($retry=0; $retry -lt 10 -and $answer.Current.ClassName -notmatch '\bactive\b'; $retry++) {Start-Sleep -Milliseconds 50};" ^
  "    if ($answer.Current.ClassName -notmatch '\bactive\b') {$pending+=$index}" ^
  "  };" ^
  "  Write-Host ($lists.Count-$pending.Count) 'de' $lists.Count 'respuestas marcadas.';" ^
  "  if ($pending.Count) {Write-Host 'Revisa las preguntas' ($pending -join ', ')}" ^
  "} catch {Write-Host 'No se pudo completar la lectura. Revisa el test y vuelve a pulsar 1.'; Write-Host $_.Exception.Message; exit 1}"
echo.
pause
goto menu

:ayuda
cls
echo.
echo       1. Deja el simulador Clase B abierto en PracticaTest Chile.
echo       2. Vuelve a este menu y pulsa 1. Espera el recuento.
echo       3. Revisa las respuestas en la pagina.
echo.
echo       Para salir del menu pulsa F. La pagina sigue abierta.
echo       Si hay varios tests, minimiza las otras ventanas.
echo       Si faltan datos, se indicaran las preguntas pendientes.
echo.
pause
goto menu
