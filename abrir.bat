@echo off
setlocal
set "brave=%ProgramFiles%\BraveSoftware\Brave-Browser\Application\brave.exe"
if not exist "%brave%" set "brave=%LocalAppData%\BraveSoftware\Brave-Browser\Application\brave.exe"
if not exist "%brave%" (
  echo No se encontro Brave.
  exit /b 1
)
start "" "%brave%" --no-first-run --user-data-dir="%LocalAppData%\PracticaClaseB\perfil" --load-extension="%LocalAppData%\PracticaClaseB\extension" "about:blank"
