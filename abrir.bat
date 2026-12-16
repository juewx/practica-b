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
echo       Una pregunta por pulsacion.
echo            [%esc%[92m0%esc%[0m]  Marcar ahora
echo            [%esc%[92m1%esc%[0m]  Marcar en 1 minuto
echo            [%esc%[92m2%esc%[0m]  Marcar en 2 minutos
echo            [ H]  Ayuda
echo            [ F]  Salir del menu
echo.
echo       Deja visible una sola ventana con el test de PracticaTest.
echo.
echo       F cancela la espera o sale del menu.
:elegir
echo.
choice /n /c 012HF /m "      Pulsa 0, 1, 2, H o F: "
set "opcionPractica=%errorlevel%"
if "%opcionPractica%"=="4" goto ayuda
if %opcionPractica% gtr 3 exit /b 0
if %opcionPractica% lss 1 exit /b 0
set /a minutosPractica=opcionPractica-1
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
  "  if ($list.Current.ClassName -match '\bread_only\b') {return};" ^
  "  $items=@(Find-Controls $list ListItem);" ^
  "  if ($items.Count -lt 2 -or $items.Count -gt 9) {return};" ^
  "  $seen=@{}; $answer=$null; $group=$null;" ^
  "  foreach ($item in $items) {" ^
  "    if ($item.Current.ClassName -match '\bactive\b') {return};" ^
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
  "function Wait-PracticeDelay {" ^
  "  $seconds=60 * [int]$env:minutosPractica;" ^
  "  $timer=[Diagnostics.Stopwatch]::StartNew();" ^
  "  Write-Host 'Manten el test visible. Pulsa F en esta ventana para cancelar.';" ^
  "  $previous=0;" ^
  "  while ($timer.Elapsed.TotalSeconds -lt $seconds) {" ^
  "    if (![Console]::IsInputRedirected -and [Console]::KeyAvailable -and [Console]::ReadKey($true).Key -eq 'F') {Write-Host '  Cancelado.'; exit 0};" ^
  "    $remaining=$seconds-[math]::Floor($timer.Elapsed.TotalSeconds);" ^
  "    if ($remaining -ne $previous) {" ^
  "      $previous=$remaining;" ^
  "      $time=[TimeSpan]::FromSeconds($remaining);" ^
  "      [Console]::Write(([string][char]13 + 'Tiempo restante {0:mm\:ss}  ' -f $time))" ^
  "    };" ^
  "    Start-Sleep -Milliseconds 100" ^
  "  };" ^
  "  Write-Host ([string][char]13 + 'Comprobando pregunta...   ')" ^
  "};" ^
  "try {" ^
  "  $pages=@(Find-PracticePages);" ^
  "  if (!$pages.Count) {Write-Host 'Selecciona la pestana del test Clase B y elige el tiempo.'; exit 1};" ^
  "  if ($pages.Count -gt 1) {Write-Host 'Hay varios tests. Minimiza las otras ventanas y vuelve a intentarlo.'; exit 1};" ^
  "  $lists=@(Find-Controls $pages[0] List | Where-Object {$_.Current.ClassName -match '\btest_simple\b'});" ^
  "  if (!$lists.Count) {Write-Host 'No se encontraron opciones. Espera a que cargue el test.'; exit 1};" ^
  "  for ($index=0; $index -lt $lists.Count; $index++) {" ^
  "    $list=$lists[$index]; $answer=Get-PracticeOption $list;" ^
  "    if ($answer) {break}" ^
  "  };" ^
  "  if (!$answer) {Write-Host 'No quedan preguntas detectables sin responder.'; exit 0};" ^
  "  $number=$index+1; $optionId=$answer.Current.AutomationId;" ^
  "  Write-Host 'Pregunta' $number 'de' $lists.Count;" ^
  "  if ([int]$env:minutosPractica -gt 0) {Wait-PracticeDelay};" ^
  "  $current=@(Find-PracticePages);" ^
  "  if ($current.Count -ne 1 -or ![Windows.Automation.Automation]::Compare($pages[0],$current[0])) {" ^
  "    Write-Host 'Cambio de pestana. Operacion cancelada.'; exit 1" ^
  "  };" ^
  "  $answer=Get-PracticeOption $list;" ^
  "  if (!$answer -or $answer.Current.AutomationId -ne $optionId) {" ^
  "    Write-Host 'La pregunta cambio o ya fue respondida. Operacion cancelada.'; exit 1" ^
  "  };" ^
  "  $links=@(Find-Controls $answer Hyperlink);" ^
  "  if ($links.Count -ne 1 -or !$links[0].Current.IsEnabled -or $links[0].Current.Name -notmatch '^[A-I]\)') {" ^
  "    Write-Host 'No se pudo identificar la alternativa.'; exit 1" ^
  "  };" ^
  "  $links[0].GetCurrentPattern([Windows.Automation.InvokePattern]::Pattern).Invoke();" ^
  "  for ($retry=0; $retry -lt 10 -and $answer.Current.ClassName -notmatch '\bactive\b'; $retry++) {Start-Sleep -Milliseconds 50};" ^
  "  if ($answer.Current.ClassName -match '\bactive\b') {Write-Host 'Pregunta' $number 'marcada.'}" ^
  "  else {Write-Host 'Revisa la pregunta' $number 'en la pagina.'}" ^
  "} catch {Write-Host 'Revisa la pestana de practica antes de volver a intentarlo.'; Write-Host $_.Exception.Message; exit 1}"
goto elegir

:ayuda
cls
echo.
echo       1. Deja visible el test de Clase B de PracticaTest Chile.
echo       2. Pulsa 0 para responder ahora, 1 para un minuto o 2 para dos.
echo       3. Para la siguiente pregunta vuelve a elegir el tiempo.
echo.
echo       El programa salta las preguntas ya contestadas.
echo       Durante la cuenta atras, F cancela y vuelve al menu.
echo       En el menu, F sale y deja la pagina abierta.
echo.
pause
goto menu
