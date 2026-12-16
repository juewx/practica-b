@echo off
setlocal
set "destino=%LocalAppData%\PracticaClaseB"
if not exist "%destino%\extension" mkdir "%destino%\extension"
if not exist "%destino%\extension" exit /b 1
for %%F in (manifest.json marcar.js) do (
  copy /Y "%~dp0%%F" "%destino%\extension\%%F" >nul || exit /b 1
)
copy /Y "%~dp0abrir.bat" "%destino%\abrir.bat" >nul || exit /b 1
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop'; $link=Join-Path ([Environment]::GetFolderPath('DesktopDirectory')) 'Practica Clase B.lnk'; if ((Test-Path -LiteralPath $link -PathType Leaf) -and (New-Object -ComObject WScript.Shell).CreateShortcut($link).TargetPath -eq (Join-Path $env:destino 'abrir.bat')) {Remove-Item -LiteralPath $link}"
if errorlevel 1 exit /b 1
echo Instalado. Para abrir el menu desde CMD ejecuta:
echo "%destino%\abrir.bat"
exit /b 0
