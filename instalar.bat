@echo off
setlocal
set "destino=%LocalAppData%\PracticaClaseB"
if not exist "%destino%" mkdir "%destino%"
if not exist "%destino%" exit /b 1
for %%F in (abrir.bat cuestionario.ps1 modelo.ps1) do (
  copy /Y "%~dp0%%F" "%destino%\%%F" >nul || exit /b 1
)
echo Instalado. En CMD abre:
echo "%destino%\abrir.bat"
exit /b 0
