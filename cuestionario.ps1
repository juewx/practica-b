param([ValidateRange(0,3)][int]$Mode = 0)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName UIAutomationClient,UIAutomationTypes
$descendants = [Windows.Automation.TreeScope]::Descendants
$children = [Windows.Automation.TreeScope]::Children
$control = [Windows.Automation.ControlType]
$radio = $control::RadioButton
$check = $control::CheckBox

function Find-Controls($parent, $type) {
    $property = [Windows.Automation.AutomationElement]::ControlTypeProperty
    $filter = New-Object Windows.Automation.PropertyCondition($property, $type)
    $parent.FindAll($descendants, $filter)
}

function Get-DocumentUrl($document) {
    $document.GetCurrentPropertyValue([Windows.Automation.ValuePattern]::ValueProperty)
}

function Find-QuizPages {
    $root = [Windows.Automation.AutomationElement]::RootElement
    $windows = $root.FindAll($children, [Windows.Automation.Condition]::TrueCondition)
    $browsers = @(Get-Process -Name chrome,brave,msedge -ErrorAction SilentlyContinue)
    foreach ($window in $windows) {
        if ($window.Current.IsOffscreen -or $window.Current.ProcessId -notin $browsers.Id) { continue }
        foreach ($doc in Find-Controls $window $control::Document) {
            if ($doc.Current.IsOffscreen) { continue }
            $url = Get-DocumentUrl $doc
            if ($url -notmatch '^(https?://|file:///.*\.html?(?:[?#]|$))') { continue }
            $practice = $url -match '^https://practicatest\.cl/examen-teorico/[^/]+/test-online/?(?:[?#]|$)'
            if (!$practice -and !(Find-Controls $doc $radio) -and !(Find-Controls $doc $check)) { continue }
            [pscustomobject]@{ Document = $doc; Url = $url; Practice = $practice }
        }
    }
}

function Select-QuizPage {
    $pages = @(Find-QuizPages)
    if (!$pages.Count) {
        Start-Sleep -Milliseconds 450
        $pages = @(Find-QuizPages)
    }
    if (!$pages.Count) { throw 'Deja visible una pagina de preguntas con opciones en Chrome, Edge o Brave.' }
    if ($pages.Count -eq 1) { return $pages[0] }
    for ($i = 0; $i -lt $pages.Count; $i++) {
        $title = $pages[$i].Document.Current.Name -replace '[\x00-\x1f]', ' '
        Write-Host ('[{0}] {1}' -f ($i+1), $title)
    }
    $selection = Read-Host 'Elige la ventana del test y pulsa Enter (F para cancelar)'
    if ($selection -notmatch '^\d{1,3}$' -or [int]$selection -lt 1 -or [int]$selection -gt $pages.Count) { exit 0 }
    $pages[[int]$selection-1]
}

function Test-CancelKey {
    return ![Console]::IsInputRedirected -and [Console]::KeyAvailable -and [Console]::ReadKey($true).Key -eq 'F'
}

function Wait-PracticeDelay($minutes) {
    $seconds = 60 * $minutes
    $timer = [Diagnostics.Stopwatch]::StartNew()
    Write-Host 'Manten el test visible. Pulsa F en esta ventana para cancelar.'
    $previous = 0
    while ($timer.Elapsed.TotalSeconds -lt $seconds) {
        if (Test-CancelKey) { Write-Host '  Cancelado.'; exit 0 }
        $remaining = $seconds - [math]::Floor($timer.Elapsed.TotalSeconds)
        if ($remaining -ne $previous) {
            $previous = $remaining
            $time = [TimeSpan]::FromSeconds($remaining)
            [Console]::Write(([string][char]13 + 'Tiempo restante {0:mm\:ss}  ' -f $time))
        }
        Start-Sleep -Milliseconds 100
    }
    Write-Host ([string][char]13 + 'Comprobando pregunta...   ')
}

function Get-PracticeOption($list) {
    if ($list.Current.ClassName -match '\bread_only\b') { return }
    $items = @(Find-Controls $list $control::ListItem)
    if ($items.Count -lt 2 -or $items.Count -gt 9) { return }
    $seen = @{}
    $answer = $null
    $group = $null
    foreach ($item in $items) {
        if ($item.Current.ClassName -match '\bactive\b') { return }
        if ($item.Current.AutomationId -notmatch '^([0-9]+)([1-9])([01])$') { return }
        if (!$group) { $group = $Matches[1] }
        $number = [int]$Matches[2]
        if ($group -ne $Matches[1] -or $number -gt $items.Count -or $seen[$number]) { return }
        $seen[$number] = $true
        if ($Matches[3] -eq '1') {
            if ($answer) { return }
            $answer = $item
        }
    }
    return $answer
}

function Read-PracticeQuestions($document) {
    $number = 0
    foreach ($list in Find-Controls $document $control::List) {
        if ($list.Current.ClassName -notmatch '\btest_simple\b') { continue }
        $number++
        $answer = Get-PracticeOption $list
        if ($answer) {
            [pscustomobject]@{ Number = $number; List = $list; Id = $answer.Current.AutomationId }
        }
    }
}

function Set-PracticeAnswer($question) {
    $answer = Get-PracticeOption $question.List
    if (!$answer -or $answer.Current.AutomationId -ne $question.Id) { return $false }
    $links = @(Find-Controls $answer $control::Hyperlink)
    if ($links.Count -ne 1 -or !$links[0].Current.IsEnabled -or $links[0].Current.Name -notmatch '^[A-I]\)') { return $false }
    $links[0].GetCurrentPattern([Windows.Automation.InvokePattern]::Pattern).Invoke()
    for ($retry=0; $retry -lt 10 -and $answer.Current.ClassName -notmatch '\bactive\b'; $retry++) {
        Start-Sleep -Milliseconds 50
    }
    return $answer.Current.ClassName -match '\bactive\b'
}

function Test-Selected($item) {
    if ($item.Current.ControlType -eq $radio) {
        return $item.GetCurrentPattern([Windows.Automation.SelectionItemPattern]::Pattern).Current.IsSelected
    }
    return $item.GetCurrentPattern([Windows.Automation.TogglePattern]::Pattern).Current.ToggleState -ne [Windows.Automation.ToggleState]::Off
}

function Test-QuestionText([string]$value) {
    return $value -match '[?\u00bf]|^\s*(\d+[.)]|pregunta\s+\d+|question\s+\d+|elige\b|selecciona\b|indica\b|choose\b|select the\b)'
}

function New-QuizQuestion($prompt, $items, $container) {
    if (!$prompt -or $items.Count -lt 2 -or $items.Count -gt 12) { return }
    $names = @()
    $hasSelection = $false
    foreach ($item in $items) {
        $label = $item.Current.Name.Trim()
        if (!$label -or $label -in $names -or $label -eq $prompt -or !$item.Current.IsEnabled) { return }
        if ($item.Current.ControlType -ne $items[0].Current.ControlType) { return }
        if (Test-Selected $item) { $hasSelection = $true }
        $names += $label
    }
    if ($prompt -match 'varias respuestas|todas las que|select all that|multiple answers') { return }
    if ($items[0].Current.ControlType -eq $check -and (!(Test-QuestionText $prompt) -or $prompt -match 'acepto|estoy de acuerdo|terminos|condiciones|consent|agree|accept')) { return }
    $walker = [Windows.Automation.TreeWalker]::ControlViewWalker
    $parent = $walker.GetParent($items[0])
    if ($parent.Current.ControlType -eq $control::ListItem) { $parent = $walker.GetParent($parent) }
    $hasImage = $parent.Current.ControlType -eq $control::Group -and
        @(Find-Controls $parent $control::Image).Count -gt 0
    [pscustomobject]@{
        Text = $prompt
        Options = $names
        Controls = $items
        Container = $container
        Key = $items[0].GetRuntimeId() -join '-'
        Answered = $hasSelection
        HasImage = $hasImage
    }
}

function Read-QuizQuestions($document) {
    # A fieldset or ARIA group normally has its own name. Flat forms use a
    # question heading followed by radio buttons and duplicate label text.
    $walker = [Windows.Automation.TreeWalker]::ControlViewWalker
    $prompt = ''
    $container = $null
    $items = @()
    foreach ($node in $document.FindAll($descendants, [Windows.Automation.Condition]::TrueCondition)) {
        $kind = $node.Current.ControlType
        if ($kind -eq $radio -or $kind -eq $check) {
            $parent = $walker.GetParent($node)
            if ($parent.Current.ControlType -eq $control::ListItem) {
                $parent = $walker.GetParent($parent)
            }
            $key = $parent.GetRuntimeId() -join '-'
            if ($items.Count -and ($key -ne $container -or $items[0].Current.ControlType -ne $kind)) {
                New-QuizQuestion $prompt $items $container
                $items = @()
                $prompt = ''
            }
            if (!$items.Count) {
                $container = $key
                if ($parent.Current.ControlType -eq $control::Group -and $parent.Current.Name.Trim()) {
                    $prompt = $parent.Current.Name.Trim()
                }
            }
            $items += $node
            continue
        }
        if ($kind -eq $control::Text) {
            $text = $node.Current.Name.Trim()
            if (!$text -or $text -in $items.Current.Name) { continue }
            if (!(Test-QuestionText $text) -and $node.Current.LocalizedControlType -notmatch 'heading|t.tulo|encabezado') { continue }
        } elseif ($kind -eq $control::Group -and $node.Current.Name.Trim()) {
            $text = $node.Current.Name.Trim()
        } elseif ($kind -in $control::Edit,$control::Button,$control::ComboBox) {
            $text = ''
        } else { continue }
        if ($items.Count) { New-QuizQuestion $prompt $items $container }
        $items = @()
        $prompt = $text
    }
    if ($items.Count) { New-QuizQuestion $prompt $items $container }
}

function Set-QuizAnswer($question, [int]$index) {
    if ($index -lt 0 -or $index -ge $question.Controls.Count) { return $false }
    foreach ($item in $question.Controls) {
        if (!$item.Current.IsEnabled -or (Test-Selected $item)) { return $false }
    }
    $target = $question.Controls[$index]
    if ($target.Current.ControlType -eq $radio) {
        $target.GetCurrentPattern([Windows.Automation.SelectionItemPattern]::Pattern).Select()
    } elseif ($target.Current.ControlType -eq $check) {
        $target.GetCurrentPattern([Windows.Automation.TogglePattern]::Pattern).Toggle()
    } else { return $false }
    for ($retry=0; $retry -lt 10 -and !(Test-Selected $target); $retry++) { Start-Sleep -Milliseconds 50 }
    return Test-Selected $target
}

function Invoke-PracticeRun($page, [int]$minutes, [bool]$all) {
    $questions = @(Read-PracticeQuestions $page.Document)
    if (!$questions.Count) { Write-Host 'No quedan preguntas pendientes detectables.'; return }
    if (!$all) { $questions = @($questions[0]) }
    if ($minutes) { Wait-PracticeDelay $minutes }
    $current = @(Find-QuizPages | Where-Object {$_.Practice})
    if ($current.Count -ne 1 -or ![Windows.Automation.Automation]::Compare($page.Document,$current[0].Document)) {
        Write-Host 'Cambio de pestaña. Operación cancelada.'
        return
    }
    $done = 0
    foreach ($question in $questions) {
        if (Set-PracticeAnswer $question) { $done++ }
    }
    Write-Host "$done de $($questions.Count) respuestas marcadas."
    if ($done -lt $questions.Count) { Write-Host 'Revisa las preguntas en la página.' }
}

function Invoke-GeneralRun($page, [int]$minutes, [bool]$all) {
    $questions = @(Read-QuizQuestions $page.Document)
    $pending = @($questions | Where-Object {!$_.Answered})
    if (!$pending.Count) { Write-Host 'No detecté preguntas pendientes con opciones claras.'; return }
    if (!$all) { $pending = @($pending[0]) }
    Write-Host "$($pending.Count) preguntas legibles. Consultando la IA local..."
    $answers = @(Get-QuizAnswers $pending)
    if ($answers.Count -ne $pending.Count) { throw 'La IA no devolvió una respuesta por pregunta.' }
    if ($minutes) { Wait-PracticeDelay $minutes }
    $current = @(Find-QuizPages | Where-Object {$_.Url -eq $page.Url})
    if ($current.Count -ne 1 -or ![Windows.Automation.Automation]::Compare($page.Document,$current[0].Document)) {
        Write-Host 'La pestaña cambió. Operación cancelada.'
        return
    }
    $done = 0
    $skipped = 0
    for ($index=0; $index -lt $pending.Count; $index++) {
        if ($answers[$index] -lt 0) { $skipped++; continue }
        $question = $pending[$index]
        if (Set-QuizAnswer $question $answers[$index]) { $done++ } else { $skipped++ }
    }
    Write-Host "$done de $($pending.Count) respuestas seleccionadas."
    if ($skipped) { Write-Host "$skipped preguntas sin respuesta segura, revisalas en la página." }
}

if ($MyInvocation.InvocationName -ne '.') {
    if ($Mode -lt 0 -or $Mode -gt 3) { throw 'Opcion de modo invalida.' }
    . (Join-Path $PSScriptRoot 'modelo.ps1')
    $page = Select-QuizPage
    if ($Mode -eq 3) {
        if ($page.Practice) { Invoke-PracticeRun $page 0 $true }
        else { Invoke-GeneralRun $page 0 $true }
    } else {
        if ($page.Practice) { Invoke-PracticeRun $page $Mode $false }
        else { Invoke-GeneralRun $page $Mode $false }
    }
}
