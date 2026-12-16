@echo off
setlocal
echo Se quitara Practica Clase B y su acceso directo. Quita tambien la extension desde el navegador.
choice /c SN /n /m "Desinstalar [S/N]? "
if not "%errorlevel%"=="1" exit /b 0
powershell.exe -NoProfile -Command ^
  "$ErrorActionPreference='Stop'; $base=Join-Path $env:LOCALAPPDATA 'PracticaClaseB';" ^
  "$profileArg='--user-data-dir=' + [char]34 + (Join-Path $base 'perfil') + [char]34;" ^
  "if (Get-CimInstance Win32_Process -Filter 'Name=''brave.exe''' | Where-Object { $_.CommandLine -and $_.CommandLine.Contains($profileArg) }) {Write-Host 'Cierra primero la ventana de Brave de practica.'; exit 1};" ^
  "$link=Join-Path ([Environment]::GetFolderPath('DesktopDirectory')) 'Practica Clase B.lnk';" ^
  "if ((Test-Path -LiteralPath $link) -and (New-Object -ComObject WScript.Shell).CreateShortcut($link).TargetPath -eq (Join-Path $base 'abrir.bat')) {Remove-Item -LiteralPath $link};" ^
  "foreach ($name in 'abrir.bat','extension\manifest.json','extension\marcar.js') { $file=Join-Path $base $name; if (Test-Path -LiteralPath $file -PathType Leaf) {Remove-Item -LiteralPath $file} }"
if errorlevel 1 exit /b 1
echo Programa desinstalado.
