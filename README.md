# Práctica Clase B

## Cada vez que quieras practicar

1. Abre el simulador de Clase B en PracticaTest Chile. Deja visible una sola ventana con el test.
2. En CMD, ejecuta `"%LOCALAPPDATA%\PracticaClaseB\abrir.bat"`.
3. Pulsa **1**. El resultado aparece en la página. También puedes pulsar **Marcar respuestas** en el test.

Pulsa **H** para ver la ayuda en el menú y **F** para salir.

## Primera vez en otra PC con Windows

1. [Descarga el ZIP](https://github.com/juewx/practica-b/archive/main.zip). Elige **Extraer todo** y abre la carpeta `practica-b-main`.
2. Ejecuta `instalar.bat`. El programa se instala en `%LOCALAPPDATA%\PracticaClaseB`.
3. En la barra de direcciones del navegador que usas, escribe `chrome://extensions` para Chrome, `edge://extensions` para Edge o `brave://extensions` para Brave.
4. Activa **Modo de desarrollador** y elige **Cargar descomprimida** o **Cargar sin empaquetar**.
5. Pega esta ruta en el selector de carpetas y pulsa **Seleccionar carpeta**.

```text
%LOCALAPPDATA%\PracticaClaseB\extension
```

Abre el test. Si ya estaba abierto, recarga la página cuando puedas reiniciar la práctica.

## Si ya tenías otra versión

Ejecuta el nuevo instalador, cierra el menú anterior y abre el menú desde CMD. El instalador retira el acceso directo anterior del programa. En la página de extensiones, pulsa **Recargar** en **Práctica Clase B**. Después recarga el test.

El programa usa la clave de respuestas que incluye el simulador. Comprueba el contador de respuestas marcadas en la página. La detección de ventanas se ha probado en Brave. Falta verificar el funcionamiento completo en Chrome y Edge.
