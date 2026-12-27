# Hephaestus 2.4.0

[English](../Hephaestus.md) | Español | [Índice](../../README.es.md#documentación)

Hephaestus reúne siete herramientas en **Automation → Hephaestus → Automata**.

| Herramienta | Para qué sirve |
| --- | --- |
| [Blur](AutoBlur.md) | Ajusta el desenfoque de una línea ASS según la nitidez del fondo. |
| [Drawing](AutoDrawing.md) | Convierte una imagen o una secuencia en dibujos ASS. |
| [Mask](AutoMask.md) | Delimita una región del fotograma y la convierte en un clip, un dibujo o un parche para reconstruir el fondo. |
| [Motion](AutoMotion.md) | Sigue una región del vídeo, aplica su movimiento a las líneas seleccionadas y guarda el seguimiento con el proyecto. |
| [Audio](AutoTiming.md) | Ajusta los tiempos de diálogo, exporta formas de onda, genera señales de audio y extrae fotogramas clave. |
| [Warp](#warp) | Deforma un cartel de varias capas mediante cuatro esquinas o una malla 3D. |
| [Muxing](#muxing) | Reúne subtítulos, vídeo, audio, capítulos, fuentes y otros adjuntos en un archivo Matroska. |

<a id="instalacion"></a>

## Instalación

Usa el [instalador de tu plataforma](HephaestusInstall.md) para la versión 2.4.0. **Install all** instala las siete herramientas y el perfil Fast. Quality admite la importación de pesos locales.

## Warp

Selecciona las capas del cartel. **Warp → Open editor** y **Warp → Corner Pin** abren el editor de cuatro esquinas. Elige **3D surfaces** para editar caras y mallas. **Apply motion track** carga el seguimiento que guardaste en Motion como archivo JSON. **Restore originals** recupera los eventos originales.

En **Faces**, elige el cartel completo, una capa o un glifo antes de asignarle una cara. Si eliges el cartel o la capa, la asignación también afecta a los glifos de esa selección que ya tenían una cara propia. En **Texture**, mantén Alt y haz clic en un glifo visible para seleccionarlo. Arrastra el control de profundidad o haz clic en el número para escribir el valor exacto.

Escala el contenido alrededor del pivote móvil. Desbloquea **Aspect** para ajustar cada eje por separado. Los clips permanecen fijos de forma predeterminada. Activa **Deform clips** para que se muevan con el cartel.

## Muxing

Ambos modos usan las herramientas de MKVToolNix incluidas. Al elegir las fuentes del ASS, Muxing tiene en cuenta el grosor y la cursiva. Si falta la variante exacta, busca la más cercana que incluya los caracteres del texto.

Si MKVToolNix termina con una advertencia, el cuadro de resultados muestra la ruta de salida y el aviso. El archivo se guarda después de comprobar las pistas, los capítulos y los adjuntos.

**Muxing → Open** incluye los cambios que aún no has guardado en las líneas de subtítulos. Si modificaste fuentes o gráficos incrustados, guarda primero el ASS, porque Muxing los lee del archivo. Elige las pistas, el origen de los capítulos, las fuentes y el archivo de salida. Para usar solo los capítulos de otro MKV, añádelo con **Add tracks**, desmarca sus pistas y selecciónalo en **Chapters**.

Para **Muxing → Tagged release**, selecciona una pista de vídeo, una de audio y una de subtítulos ASS. Indica el título, los idiomas de las pistas y los capítulos. Escribe el nombre del grupo o elige uno guardado. Para una película, deja vacío el episodio. Al terminar la exportación, Muxing guarda el grupo e incluye el CRC32 en el nombre del archivo.

## Diagnóstico

**Manage → Settings** muestra la carpeta de instalación y permite elegir el dispositivo de procesamiento y el separador de voces. **Manage → Check** muestra las herramientas seleccionadas y los componentes disponibles.
