# Práctica Clase B desde CMD

En Windows, deja visible el test de Clase B de PracticaTest Chile. Abre CMD y pega este comando.

```cmd
"%LOCALAPPDATA%\PracticaClaseB\abrir.bat"
```

- **1** espera un minuto antes de marcar las respuestas.
- **2** espera dos minutos.
- **F** durante la cuenta regresiva cancela la espera y vuelve al menú.
- **H** abre la ayuda. **F** desde el menú sale y deja la pestaña abierta.

La espera se aplica una sola vez al inicio. Mantén la misma pestaña visible durante la cuenta regresiva.

## Instalar o actualizar en otra PC

Copia las líneas en CMD y pulsa Enter. La descarga se guarda en la carpeta temporal y el menú queda en `%LOCALAPPDATA%\PracticaClaseB`.

```cmd
cd /d "%TEMP%" && curl.exe -fL https://github.com/juewx/practica-b/archive/main.zip -o practica-b.zip && tar.exe -xf practica-b.zip
call "%TEMP%\practica-b-main\instalar.bat" && call "%LOCALAPPDATA%\PracticaClaseB\abrir.bat"
```

También puedes [descargar el ZIP](https://github.com/juewx/practica-b/archive/main.zip), extraerlo y ejecutar `abrir.bat` directamente. Si tenías el menú anterior abierto, sal con **F** antes de usar la nueva versión.

## Cómo se comprueban las selecciones

El menú usa los controles de accesibilidad de Windows en una pestaña visible de PracticaTest. Funciona sin instalar una extensión. Identifica la opción que indica el simulador y comprueba que quedó seleccionada. El contador muestra selecciones verificadas. La corrección final se hace en la página.

Si hay varios tests abiertos, minimiza las otras ventanas. Si la página cambia la estructura o faltan identificadores, revisa las preguntas que el menú muestre como pendientes. El menú también puede actualizar respuestas elegidas previamente en preguntas editables.

Probado en Brave con las 35 preguntas de la práctica. La detección incluye Chrome y Edge, pendientes de prueba completa. Quienes ya usaban la extensión pueden conservarla de forma opcional.
