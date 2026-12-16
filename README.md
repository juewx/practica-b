# Respuestas de practica desde CMD

## Uso

Deja visible el test en Chrome, Edge o Brave. En CMD pega:

    "%LOCALAPPDATA%\PracticaClaseB\abrir.bat"

Elige un modo:

- **0** marca una pregunta ahora.
- **1** marca una pregunta después de un minuto.
- **2** marca una pregunta después de dos minutos.
- **3** responde todas las preguntas pendientes de la página.
- **H** muestra ayuda y **F** sale del menú.

El programa selecciona respuestas, pero no envía ni finaliza el formulario.

## Primera instalación o actualización

Pega esto en CMD. El ZIP se descarga en %TEMP% y el programa se instala en %LOCALAPPDATA%.

    cd /d "%TEMP%" && curl.exe -fL https://github.com/juewx/practica-b/archive/main.zip -o practica-b.zip && tar.exe -xf practica-b.zip
    call "%TEMP%\practica-b-main\instalar.bat" && call "%LOCALAPPDATA%\PracticaClaseB\abrir.bat"

En los tests genéricos se necesita Ollama y el modelo local gemma3:4b. Instala Ollama si hace falta, abre CMD y ejecuta una vez:

    ollama pull gemma3:4b

La descarga ocupa varios GB. Ollama analiza las preguntas localmente en esa PC. El simulador de PracticaTest usa su propia clave y no necesita IA.

El programa usa los controles de accesibilidad de Windows. El test debe exponer pregunta y opciones como texto y botones de opción o casillas. Conserva las opciones que ya estaban seleccionadas, y deja pendientes preguntas ambiguas, subjetivas, con varias respuestas, con imágenes no leídas o con opciones que no puede reconocer. La IA local puede equivocarse. Revisa las selecciones antes de entregar el test.
