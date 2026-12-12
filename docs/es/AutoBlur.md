# Blur

[English](../AutoBlur.md) | Español | [Índice](../../README.es.md#documentación)

Blur mide cómo cambia la nitidez del fondo durante una línea de diálogo y escribe una curva de desenfoque en el ASS. Abre **Hephaestus → Automata → Blur**. Para instalarlo, consulta la [guía de Hephaestus](Hephaestus.md#instalacion).

## Uso

1. Carga el vídeo, selecciona una línea de diálogo y sitúa el cursor de vídeo dentro de su intervalo.
2. Haz clic en un punto del fondo con textura cerca del cartel, o introduce sus coordenadas de subtítulo en **Sample X (ASS)** y **Sample Y (ASS)**. Evita el propio subtítulo, los cortes de escena y los objetos que se muevan por separado.
3. Pulsa **Measure** y recorre la gráfica para revisar el resultado. Con **Show sign** puedes mostrar u ocultar el cartel.
4. Pulsa **Apply** para escribir la curva en la línea o **Cancel** para cerrar el editor y conservar la línea original.

El primer clip vectorial estático fija el punto de muestreo. En su ausencia, la muestra sigue `\move` o usa `\pos`. Si faltan ambas etiquetas, Blur usa la alineación y los márgenes. Haz clic en la vista previa para fijar un punto.

## Seguimiento

Usa **Import track** para abrir un JSON de Motion o datos de fotogramas clave de After Effects. **Paste track** lee el portapapeles. Para los datos de After Effects, usa Position con Scale y Rotation opcionales, o incluye los cuatro puntos de Corner Pin. El seguimiento debe cubrir toda la línea. **Follow track** desplaza la muestra con respecto al fotograma actual. Desactívalo para medir un punto fijo.

## Controles

| Control | Efecto |
| --- | --- |
| Radius (px) | Define el radio de muestreo en píxeles de vídeo. Blur parte de 60 px y elige hasta cinco zonas por su contraste. |
| Maximum blur | Fija el valor máximo de desenfoque en el ASS. |
| Exponent | Ajusta cuánto cambia el desenfoque ante una variación de nitidez. |
| Quantization | Redondea el desenfoque a múltiplos del valor indicado. Con 0 conserva la precisión completa. |
| Smoothing (frames) | Promedia las muestras de ese número de fotogramas. Con 1 conserva cada muestra. |
| Minimum run (frames) | Fija cuánto debe durar un nivel de desenfoque en el modo **Discrete**. |
| Transition (ms) | Fija la duración de cada cambio. Con 0 se escribe un cambio de un milisegundo. |
| Continuous / Discrete | **Continuous** conserva cada cambio. **Discrete** descarta los cambios que duran menos que el mínimo. |
| Replace existing blur | Quita `\blur` y `\be` de los bloques previos al texto, incluso dentro de transformaciones. Conserva las etiquetas que aparecen después de empezar el texto. |

Blur mide la variación de luminancia en cada zona y toma el percentil 95 como referencia de nitidez. Los cambios de luz o textura influyen en la estimación. Si la zona permanece uniforme durante toda la línea, falta una referencia. Los tiempos de las transformaciones se cuentan desde el inicio de la línea ASS. Al pulsar **Apply**, el editor guarda los ajustes de muestreo y de la curva.
