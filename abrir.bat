@echo off
setlocal EnableExtensions
title Cuestionarios desde CMD
for /F "delims=" %%E in ('echo prompt $E^| cmd /d /q') do set "esc=%%E"
:menu
cls
echo.
echo       %esc%[90m--------------------------------------------------------%esc%[0m
echo            %esc%[96mRESPUESTAS DE PRACTICA%esc%[0m
echo       %esc%[90m--------------------------------------------------------%esc%[0m
echo.
echo            [%esc%[92m0%esc%[0m]  Una respuesta ahora
echo            [%esc%[92m1%esc%[0m]  Una respuesta en 1 minuto
echo            [%esc%[92m2%esc%[0m]  Una respuesta en 2 minutos
echo            [%esc%[92m3%esc%[0m]  Responder todas ahora
echo            [ H]  Ayuda
echo            [ F]  Salir
echo.
echo       Chrome, Edge o Brave. Deja visible la pagina del test.
echo.
choice /n /c 0123HF /m "      Pulsa 0, 1, 2, 3, H o F: "
set "opcionQuiz=%errorlevel%"
if "%opcionQuiz%"=="5" goto ayuda
if "%opcionQuiz%"=="6" exit /b 0
set /a modoQuiz=opcionQuiz-1
echo.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0cuestionario.ps1" -Mode %modoQuiz%
echo.
pause
goto menu

:ayuda
cls
echo.
echo       0 responde una pregunta ahora.
echo       1 o 2 esperan 1 o 2 minutos y responden una pregunta.
echo       3 resuelve todas las pendientes de una vez.
echo.
echo       En otros tests se necesita Ollama y el modelo gemma3:4b.
echo       Ejecuta en CMD: ollama pull gemma3:4b
echo       Ollama procesa el texto localmente en esta PC.
echo       Revisa las respuestas en la pagina antes de enviar el test.
echo.
pause
goto menu
