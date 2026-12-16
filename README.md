# Práctica Clase B desde CMD

En Windows, deja visible el test de Clase B de PracticaTest Chile. Abre CMD y pega este comando.

```cmd
"%LOCALAPPDATA%\PracticaClaseB\abrir.bat"
```

Cada pulsación marca **una sola pregunta**. El menú busca la primera pregunta pendiente que pueda identificar y respeta las respuestas que ya elegiste.

- **0** marca ahora.
- **1** espera un minuto.
- **2** espera dos minutos.
- **F** durante la cuenta regresiva cancela la espera y vuelve al menú.
- **H** abre la ayuda. **F** desde el menú sale y deja la pestaña abierta.

Mantén visible la misma pestaña durante la espera. Si contestas mientras corre el reloj, el menú cancela esa acción. Para responder otra pregunta, vuelve a pulsar **0**, **1** o **2**.

## Instalar o actualizar en otra PC

Copia las líneas en CMD y pulsa Enter. La descarga se guarda en la carpeta temporal y el menú queda en `%LOCALAPPDATA%\PracticaClaseB`.

```cmd
cd /d "%TEMP%" && curl.exe -fL https://github.com/juewx/practica-b/archive/main.zip -o practica-b.zip && tar.exe -xf practica-b.zip
call "%TEMP%\practica-b-main\instalar.bat" && call "%LOCALAPPDATA%\PracticaClaseB\abrir.bat"
```

También puedes [descargar el ZIP](https://github.com/juewx/practica-b/archive/main.zip), extraerlo y ejecutar `abrir.bat` directamente. Si tenías el menú anterior abierto, sal con **F** antes de usar la nueva versión.

## Cómo se comprueban las selecciones

El menú usa los controles de accesibilidad de Windows en una pestaña visible de PracticaTest. Funciona sin instalar una extensión. Identifica la opción que indica el simulador y comprueba que quedó seleccionada. El menú muestra el número de la pregunta marcada. La corrección final se hace en la página.

Si hay varios tests abiertos, minimiza las otras ventanas. Si la página cambia de estructura o faltan identificadores, el menú puede saltarse preguntas. Revísalas en la página.

Probado en Brave en un test de 35 preguntas. La detección incluye Chrome y Edge, pendientes de prueba completa. En la extensión opcional, elige **Ahora**, **1 minuto** o **2 minutos** y pulsa **Marcar una**. Durante la espera puedes pulsar **Cancelar**.
