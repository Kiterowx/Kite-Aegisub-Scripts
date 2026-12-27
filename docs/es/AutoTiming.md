# Audio

[English](../AutoTiming.md) | Español | [Hephaestus](Hephaestus.md)

Abre **Automation → Hephaestus → Automata → Audio**.

## Timing

Selecciona diálogos con duración positiva. Puedes incluir líneas vacías. Elige el modo según los tiempos que quieras conservar.

| Modo | Detección de voz | Márgenes y fotogramas clave |
| --- | --- | --- |
| Full Timing | Busca el inicio y el final de la voz. | Ajusta los límites detectados. |
| Raw Timing | Busca el inicio y el final de la voz. | Usa directamente los límites de voz. |
| Post-Timing | Parte de los tiempos existentes. | Ajusta esos tiempos sin detectar la voz. |

En **Full Timing** y **Raw Timing**, elige **Lazy** para usar una forma de onda o **Busy** para trabajar con señales de voz y energía. Selecciona **Audio** o **Vocals** para generar los datos a partir de una pista disponible. Con **Import** puedes cargar un archivo Wave2json o, en Busy, varios archivos de señales. Si la onda cubre solo un fragmento de la pista, comprueba que incluya las líneas seleccionadas.

En **Settings** puedes ajustar los márgenes de entrada y salida, los intervalos de búsqueda de fotogramas clave, la duración mínima, la detección de voz y **CPS limit**. Los tiempos se expresan en milisegundos. El límite de CPS controla el aviso de velocidad de lectura.

Pulsa **Preview timing** para revisar los cambios. **Back** vuelve a los ajustes. **Apply to selection** aplica los tiempos propuestos. **Manual correction** abre la línea de tiempo. Aegisub espera mientras Timing está abierto.

## Tools

Elige una tarea, selecciona el archivo y la pista de origen, indica la carpeta en **Output folder** y pulsa **Export**. Activa **Overwrite files** solo si quieres reemplazar archivos existentes. Puedes seguir editando en Aegisub durante la exportación. Tools usa los tiempos que tenía la selección al abrir la ventana.

| Tarea | Resultado y opciones |
| --- | --- |
| Waveform | Exporta la pista completa con **Full audio**, un intervalo con **Selected span** o un archivo por evento seleccionado con **Each line**. |
| Separate vocals | Elige **Fast** o **Quality** y guarda las voces en **Opus** o **WAV**. Fast viene incluido. Para Quality, importa los pesos originales de BS-RoFormer 317 en **Settings → Import model**. |
| Signals | Genera señales de voz y energía para Busy. Audio incluye Silero VAD. |
| Keyframes | Selecciona la pista de vídeo abierta en Aegisub y exporta un registro v1 de los cambios de escena. |
| All files | Incluye forma de onda, señales, voces y fotogramas clave. Selecciona el audio, el vídeo y un perfil de separación de voces. |

## Keyframes

En Full Timing o Post-Timing, elige **Aegisub** para usar los fotogramas clave cargados, **Detect cuts** para analizar el vídeo o **Import log** para leer un archivo v1. Para mostrar en Aegisub los fotogramas clave exportados, abre el registro desde el menú Vídeo.

## Detect loud lines

Elige **Selected lines** o **All dialogue**. Ajusta **Average dB**, **Peak dB**, **Loud %**, **Samples** y **Min Z**, y pulsa **Analyze**. Revisa las marcas `[SCREAM]` propuestas y elige **Apply to selection** o **Apply to all dialogue**. La herramienta añade las marcas en Effect y conserva el texto y los tiempos.

Si cambias los tiempos, repite el análisis con **Replace previous flags** activado. Aegisub espera mientras la ventana está abierta.
