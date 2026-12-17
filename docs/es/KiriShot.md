# Kiri-Shot 1.0.1

[English](../KiriShot.md) | Español | [Índice](../../README.es.md#documentación)

Kiri-Shot guarda capturas y secuencias PNG, recorta clips y dibujos y exporta vídeo o subtítulos a partir de máscaras ASS. Instala `automation/autoload/kite.KiriShot.lua` con sus [dependencias](Dependencies.md#dependencias-por-script).

## Interfaz por tareas

Abre **Kiri-Shot**, elige una tarea y pulsa **Abrir tarea**. La cabecera muestra el vídeo, su resolución y la cantidad de diálogos seleccionados. Cada panel presenta los controles de su tarea.

| Tarea | Resultado |
| --- | --- |
| Capturas · líneas seleccionadas | PNG en el punto medio, inicio/final, inicio/medio/final o fotograma actual de los diálogos seleccionados. |
| Capturas · lista de fotogramas | Captura los fotogramas indicados. La numeración empieza en cero. Por ejemplo, `120f, 130f` selecciona dos fotogramas. |
| Capturas · secuencia PNG | Intervalo completo de la selección. Puede generar vídeo limpio, vídeo con subtítulos y subtítulos transparentes. |
| Recorte · clip o dibujo | Rectángulo del clip o alfa renderizado de clip/dibujo; con recorte o cuadro completo. |
| Recorte · rectángulo manual | PNG de una región X/Y/ancho/alto, expresada en píxeles del vídeo. |
| Captura · mayor superposición | Primer fotograma con más diálogos seleccionados simultáneos. |
| Vídeo social | Exportación MP4/MKV o del diálogo adaptado como ASS, usando las máscaras del guion. |
| Preparar máscaras | Crear máscaras, ajustar su altura, centrar subtítulos en X o eliminar vistas Y. |

**Cambiar tarea** vuelve al selector y conserva el borrador de la sesión. **Ajustes** abre la configuración común. Si cancelas, solo se descartan los cambios de ese panel. **Cerrar** no ejecuta ninguna operación. Las capturas dejan los eventos intactos. Puedes deshacer los cambios en máscaras y subtítulos. Si la edición falla, Kiri-Shot restaura las líneas originales.

## Capturas y secuencias

Pulsa **Capturar PNG** para ejecutar. Las capturas se guardan en `Snapshots`, junto al proyecto, con la carpeta del script o vídeo como alternativa. Puedes añadir el texto del subtítulo al nombre y agrupar las imágenes en la raíz. Los lotes reciben nombres que evitan colisiones.

Una secuencia requiere al menos una salida activada. Incluye los huecos entre los eventos seleccionados. La selección define el intervalo; la variante con subtítulos renderiza todos los eventos no comentados que coinciden con él. Se comprueba cada PNG generado.

La lista de fotogramas se conserva al navegar entre paneles de la misma sesión y se regenera al volver a ejecutar la macro. Los rectángulos se validan únicamente en las tareas que los utilizan.

Consulta los [detalles del motor de capturas](KiriShotCaptures.md) para la precisión temporal, clips animados, alfa, nombres y archivos parciales al cancelar.

## Máscaras y vídeo social

En **Preparar máscaras**, elige una tarea y pulsa **Aplicar**. **Crear máscaras** usa los tiempos seleccionados y conserva los eventos originales. **Corregir Y** y **Centrar subs X** modifican la selección. **Limpiar vistas Y** solo retira eventos auxiliares con el efecto `Kite Social Y Preview` y funciona sin vídeo.

Los paneles de máscaras y vídeo comparten el formato de salida. **Exportar vídeo** genera un MP4 con diálogo adaptado o con la composición ASS original, o un MKV con diálogo ASS que puedes activar o desactivar. **Solo ASS** guarda los subtítulos adaptados sin codificar vídeo. Consulta los [perfiles de vídeo y las máscaras](KiriShotVideo.md).

## Ajustes y atajos

**Ajustes** contiene una ruta común de FFmpeg, FFprobe, velocidad de libx264 y tasa AAC. FFmpeg se usa tanto en capturas como en vídeo. FFmpeg debe incluir PNG, libass y los filtros de cada operación; el vídeo usa libx264 y AAC.

Kiri-Shot guarda por separado las preferencias de captura, vídeo y uso común. Para conservar los cambios, ejecuta una tarea o pulsa **Guardar**. Si el selector indica que hay dos rutas de FFmpeg, revisa la ruta común en **Ajustes**.

Puedes asignar atajos a `: Kite Hotkeys :/Kiri-Shot/Capturas` y `: Kite Hotkeys :/Kiri-Shot/Vídeo social`.
