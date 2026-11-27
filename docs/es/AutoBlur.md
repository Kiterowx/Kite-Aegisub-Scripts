# Blur

[English](../AutoBlur.md) | Español | [Índice](../../README.es.md#documentación)

Blur mide cómo cambia la nitidez del fondo durante una línea de diálogo y escribe una curva de desenfoque en el ASS. Abre **Hephaestus Fansubber → Automata → Blur**. Para instalarlo, consulta la [guía de Hephaestus](Hephaestus.md#instalacion).

## Uso

1. Carga el vídeo, selecciona una línea de diálogo y sitúa el cursor de vídeo dentro de su intervalo.
2. Haz clic en un punto del fondo con textura cerca del cartel, o introduce sus coordenadas de subtítulo en **Sample X (ASS)** y **Sample Y (ASS)**. Evita el propio subtítulo, los cortes de escena y los objetos que se muevan por separado.
3. Pulsa **Measure** y recorre la gráfica para revisar el resultado. Con **Show sign** puedes mostrar u ocultar el cartel.
4. Pulsa **Apply** para escribir la curva en la línea o **Cancel** para cerrar el editor y conservar la línea original.

Para proponer el punto inicial, Blur busca, en orden, el primer clip vectorial estático, una posición o un movimiento explícitos, un par de coordenadas en el portapapeles como `640, 360` y, por último, la alineación y los márgenes del estilo.

## Seguimiento

**Import track** abre datos de posición exportados desde After Effects o un JSON de Motion con datos de posición. **Paste track** los lee del portapapeles. El seguimiento debe cubrir toda la línea. Activa **Follow position track** para que el punto de muestreo siga el movimiento tomando como referencia el fotograma actual de Aegisub. Desactívalo para medir siempre en el mismo punto.

## Controles

| Control | Efecto |
| --- | --- |
| Radius (px) | Ajusta el tamaño de las cinco zonas de muestreo en píxeles del vídeo. |
| Maximum blur | Fija el valor máximo de desenfoque en el ASS. |
| Exponent | Ajusta cuánto cambia el desenfoque ante una variación de nitidez. |
| Quantization | Redondea el desenfoque a múltiplos del valor indicado. Con 0 conserva la precisión completa. |
| Smoothing (frames) | Promedia las muestras de ese número de fotogramas. Con 1 conserva cada muestra. |
| Minimum run (frames) | Fija cuánto debe durar un nivel de desenfoque en el modo **Discrete**. |
| Transition (ms) | Fija la duración de cada cambio. Con 0 se escribe un cambio de un milisegundo. |
| Continuous / Discrete | **Continuous** conserva cada cambio. **Discrete** descarta los cambios que duran menos que el mínimo. |
| Replace existing blur | Elimina las etiquetas de desenfoque del primer bloque de etiquetas al inicio de la línea, incluidas las que están dentro de transformaciones. Las etiquetas posteriores pueden modificar el resultado. |

Blur mide la variación de luminancia en cada zona y toma el percentil 95 como referencia de nitidez. Los cambios de luz o textura influyen en la estimación. Si la zona permanece uniforme durante toda la línea, falta una referencia. Los tiempos de las transformaciones se cuentan desde el inicio de la línea ASS. Al pulsar **Apply**, el editor guarda los ajustes de muestreo y de la curva.
