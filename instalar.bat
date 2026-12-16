@echo off
setlocal
set "destino=%LocalAppData%\PracticaClaseB"
if not exist "%destino%" mkdir "%destino%"
if not exist "%destino%" exit /b 1
copy /Y "%~dp0abrir.bat" "%destino%\abrir.bat" >nul || exit /b 1
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop'; $link=Join-Path ([Environment]::GetFolderPath('DesktopDirectory')) 'Practica Clase B.lnk'; if ((Test-Path -LiteralPath $link -PathType Leaf) -and (New-Object -ComObject WScript.Shell).CreateShortcut($link).TargetPath -eq (Join-Path $env:destino 'abrir.bat')) {Remove-Item -LiteralPath $link}"
if errorlevel 1 exit /b 1
echo Instalado. Para abrir el menu desde CMD ejecuta:
echo "%destino%\abrir.bat"
exit /b 0
