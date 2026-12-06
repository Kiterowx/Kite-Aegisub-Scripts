# Hephaestus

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

En Windows de 64 bits, cierra Aegisub y ejecuta [`hephaestus.exe`](https://github.com/Kiterowx/Hephaestus/releases/latest/download/hephaestus.exe). Elige **Install all** para instalar las siete herramientas, sus modelos y la macro. Usa el instalador para mantener el ejecutable y los módulos Lua en la misma versión. Consulta la [guía de instalación](HephaestusInstall.md) para elegir herramientas o actualizar una instalación anterior.

## Warp

Selecciona las líneas de texto y las capas del cartel. Abre **Warp → Corner Pin** para colocar sus cuatro esquinas o **Warp → 3D surfaces** para editar la malla. Si el cartel se mueve, **Apply motion track** aplica el seguimiento que guardaste con Motion en un archivo JSON. **Restore originals** recupera las líneas originales del cartel.

En **Faces**, elige el cartel completo, una capa o un glifo antes de asignarle una cara. Si eliges el cartel o la capa, la asignación también afecta a los glifos de esa selección que ya tenían una cara propia. En **Texture**, mantén Alt y haz clic en un glifo visible para seleccionarlo. Arrastra el control de profundidad o haz clic en el número para escribir el valor exacto.

Ajusta la malla al cartel y escala el contenido alrededor del pivote móvil. Activa **Deform clips** para transformar también los clips.

## Muxing

Ambos modos usan las herramientas de MKVToolNix incluidas.

Si MKVToolNix termina con una advertencia, el cuadro de resultados muestra la ruta de salida y el aviso. El archivo se guarda después de comprobar las pistas, los capítulos y los adjuntos.

**Muxing → Open** incluye los cambios que aún no has guardado en las líneas de subtítulos. Si modificaste fuentes o gráficos incrustados, guarda primero el ASS, porque Muxing los lee del archivo. Elige las pistas, el origen de los capítulos, las fuentes y el archivo de salida. Para usar solo los capítulos de otro MKV, añádelo con **Add tracks**, desmarca sus pistas y selecciónalo en **Chapters**.

En **Muxing → Tagged release**, indica el título, los idiomas de las pistas y los capítulos. Escribe el nombre del grupo o elige uno guardado. El último grupo queda guardado cuando termina el mux. Para una película, deja vacío el episodio. El nombre del archivo incluye la resolución, los códecs y la suma CRC32.

## Diagnóstico

**Manage → Settings** muestra la carpeta de instalación y permite elegir el dispositivo de procesamiento y el separador de voces. **Manage → Check** muestra las herramientas seleccionadas y los componentes disponibles.
