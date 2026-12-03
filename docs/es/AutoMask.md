# Mask

[English](../AutoMask.md) | Español | [Índice](../../README.es.md#documentación)

**Hephaestus Fansubber → Automata → Mask → Open** toma una muestra del fotograma actual y crea un clip vectorial, un clip inverso, un dibujo o un parche de reparación. Sitúa el cursor de vídeo en el fotograma que quieres usar y selecciona la línea de diálogo que recibirá el resultado.

1. Marca la figura y el fondo con puntos o delimita la figura con un rectángulo. Pulsa **Segment** y revisa el contorno en la vista previa.
2. Para una superficie plana, abre **Mask → Surface profiles**. Puedes definir la superficie con un clip completo o usar un clip para limitar la búsqueda a su interior. Los controles de tinta permiten elegir qué trazos se eliminan al reconstruir el fondo.
3. Elige **Clip**, **Inverse clip**, **Shape** o **Repair patch**. Pulsa **Apply** para aplicar el resultado a las líneas seleccionadas.

## Salidas

**Clip** y **Inverse clip** conservan el texto y las demás etiquetas de la línea. **Shape** inserta el contorno después de cada línea de origen, en la capa inmediatamente superior. **Repair patch** sustituye cada línea seleccionada por los dibujos que reconstruyen el fondo y conserva sus tiempos y su capa. Puedes deshacer la operación en Aegisub.

## Lazo magnético

Con **Magnetic lasso**, haz clic para colocar puntos de anclaje. El trazo sigue los bordes del fotograma. Mantén Alt al colocar un punto para trazar un segmento recto. **Add** incorpora el área delimitada y **Subtract** la resta. Para corregir un borde con **Correct edge**, coloca el primer y el último punto sobre el mismo contorno y traza entre ambos el borde que debe sustituirlo.

Pulsa Enter para terminar el trazo, Retroceso para quitar el último punto o Escape para descartar el trazo en curso. Cada trazo terminado se puede deshacer en un solo paso. Usa la rueda para acercar o alejar la vista alrededor del puntero y arrastra con el botón central para desplazarte.

## Ajustes del contorno

En **Advanced**, **Contour tolerance** regula el número de vértices de un clip o una forma. Con 0 px conserva el contorno exacto de los píxeles. Un valor mayor puede reducir el tamaño del dibujo ASS. Si la simplificación fusionaría regiones o cerraría un hueco, Mask conserva el contorno exacto. **Patch tolerance** se aplica a los dibujos de reparación.

Arrastra un control deslizante para ajustar su valor. Mantén Mayús para hacer ajustes más finos o haz clic en el número, escribe el valor y pulsa Enter.

Para usar **Find surface inside clip**, cada línea seleccionada debe tener una etiqueta `\clip` fuera de las transformaciones y ninguna `\iclip` en ese nivel. **Classic AutoGrask** requiere exactamente un clip de ese tipo por línea y usa el perfil de papel claro. Al instalar Mask se incluyen los modelos de segmentación y reconstrucción.

Durante **Video / ASS patch** y **Apply**, Mask indica la etapa en curso y muestra el porcentaje cuando puede medir el avance. Si aplicas el resultado a varias regiones, también indica en cuál está trabajando. Pulsa Escape o **Cancel** para detener la operación. Si un modelo o libass está procesando una imagen, es posible que Mask espere a que termine. **Close without applying** cierra la sesión y descarta el resultado.

**Apply** puede reutilizar el dibujo de **Video / ASS patch**. Al editar la región o cambiar sus ajustes de reparación, Mask descarta ese dibujo.

[Herramientas de Hephaestus](Hephaestus.md)
