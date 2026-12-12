# Drawing

[English](../AutoDrawing.md) | Español | [Índice](../../README.es.md#documentación)

**Hephaestus → Automata → Drawing** convierte imágenes en líneas de dibujo ASS. Selecciona una línea de diálogo que no esté marcada como comentario. Drawing usará su estilo, sus tiempos y su capa.

## Convertir una imagen

1. Elige una imagen fija o un SVG. Drawing admite PNG, JPEG, WebP, BMP, TIFF, GIF y TGA. Si la imagen es animada o tiene varias páginas, exporta primero cada fotograma o página como imagen independiente.
2. Elige el modo. **Alpha** traza el contorno según la opacidad. **White matte** y **Dark matte** separan la figura del fondo según el brillo. **Color** conserva varios colores. Ajusta la posición de salida y compara **Original** y **ASS** en la vista previa.
3. En imágenes de varios colores, elige **Compact palette (lossy)** y selecciona **Light**, **Medium** o **Strong**. Drawing calcula la paleta según la imagen. Esta opción agrupa tonos y opacidades similares. Revisa los detalles y los bordes antes de aplicar. Ajusta el porcentaje de tamaño para redimensionar el resultado.
4. Pulsa **Apply** para insertar el dibujo debajo de la línea de origen. Si la línea de origen pertenece a Motion o Warp, el dibujo se inserta sin vincularlo a ese grupo. Puedes deshacer la inserción en Aegisub.

## Secuencias

Carga el vídeo, selecciona las líneas de destino y abre una imagen por cada fotograma que abarquen esas líneas. Drawing ordena las imágenes por nombre de archivo, de modo que `frame2.png` va antes que `frame10.png`. Si las dimensiones de las imágenes y la resolución del ASS difieren, comprueba la posición y el tamaño en la vista previa.

Pulsa **First**, **Middle** o **Last** para comparar fotogramas con los mismos ajustes. Si hay dos fotogramas, aparecen **First** y **Last**. Pulsa **Apply** para convertir la secuencia completa. La barra indica cuántos fotogramas se han convertido. Puedes pulsar **Cancel** durante la conversión para descartar los dibujos.

[Herramientas de Hephaestus](Hephaestus.md)
