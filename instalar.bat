@echo off
setlocal
set "destino=%LocalAppData%\PracticaClaseB"
if not exist "%destino%\extension" mkdir "%destino%\extension"
if not exist "%destino%\extension" exit /b 1
for %%F in (manifest.json marcar.js) do (
  copy /Y "%~dp0%%F" "%destino%\extension\%%F" >nul || exit /b 1
)
copy /Y "%~dp0abrir.bat" "%destino%\abrir.bat" >nul || exit /b 1
powershell.exe -NoProfile -Command "$shell = New-Object -ComObject WScript.Shell; $link = $shell.CreateShortcut((Join-Path ([Environment]::GetFolderPath('DesktopDirectory')) 'Practica Clase B.lnk')); $link.TargetPath = Join-Path $env:destino 'abrir.bat'; $link.WorkingDirectory = $env:destino; $link.Save()"
if errorlevel 1 exit /b 1
echo Instalado. Usa Practica Clase B en el escritorio.
call "%destino%\abrir.bat"
