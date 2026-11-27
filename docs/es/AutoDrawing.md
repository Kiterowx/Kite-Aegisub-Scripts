# Drawing

[English](../AutoDrawing.md) | Español | [Índice](../../README.es.md#documentación)

**Hephaestus Fansubber → Automata → Drawing → Convert** convierte imágenes en líneas de dibujo ASS. Selecciona una línea de diálogo que no esté marcada como comentario. Drawing usará su estilo, sus tiempos y su capa.

## Convertir una imagen

1. Elige una imagen fija o un SVG. Drawing admite PNG, JPEG, WebP, BMP, TIFF, GIF y TGA. Si la imagen es animada o tiene varias páginas, exporta primero cada fotograma o página como imagen independiente.
2. Elige el modo. **Alpha** traza el contorno según la opacidad. **White matte** y **Dark matte** separan la figura del fondo según el brillo. **Color** conserva varios colores. Ajusta la posición de salida y compara **Original** y **ASS** en la vista previa.
3. Pulsa **Apply** para insertar el dibujo debajo de la línea de origen. Puedes deshacer la inserción en Aegisub.

## Secuencias

Carga el vídeo para que Drawing asigne a cada imagen los tiempos de su fotograma. Selecciona las líneas de destino y abre las imágenes correspondientes en orden. Si las dimensiones de las imágenes y la resolución del ASS difieren, comprueba la posición y el tamaño en la vista previa.

[Herramientas de Hephaestus](Hephaestus.md)
