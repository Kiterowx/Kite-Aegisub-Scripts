# Timing

[English](../AutoTiming.md) | Español | [Índice](../../README.es.md#documentación)

Selecciona las líneas de diálogo y abre **Hephaestus Fansubber → Automata → Timing → Open**. Revisa la forma de onda y los límites de los fotogramas. Puedes escuchar el audio original o las voces aisladas antes de pulsar **Apply** para aplicar los tiempos propuestos. **Timing modes** abre los ajustes de detección y márgenes.

| Comando | Función |
| --- | --- |
| Audio → Separate vocals | Exporta las voces con el perfil rápido o el de calidad. |
| Audio → Signals | Genera señales para el ajuste de tiempos, marcas de silencio y de voz, la envolvente RMS o datos espectrales a partir de una pista vocal. |
| Audio → Complete | Separa las voces, genera las señales y permite extraer fotogramas clave de un vídeo. |
| Scream Detector | Marca para revisión las líneas con audio de intensidad elevada. |
| Keyframes | Exporta un registro de fotogramas clave con SCXvid. |
| Waveform | Guarda la forma de onda de toda la pista, del intervalo seleccionado o de cada línea por separado. |

## Preparar el audio

Timing mide las posiciones desde el inicio de la pista de audio decodificada. Si el contenedor retrasa la pista con respecto al vídeo, usa un archivo de audio que incluya ese retraso como silencio inicial. Conserva también ese silencio en la pista vocal. Consulta los [perfiles de separación y sus modelos](FansubAutomatons.md#herramientas-y-modelos).

En **Signals**, **Timing set** guarda la forma de onda, la envolvente RMS, los intervalos de silencio y de voz y las marcas de flujo espectral. **Spectrum** escribe un TSV aparte con la energía por banda de frecuencia y una puntuación de voz para cada ventana de análisis. En **Audio → Complete**, pulsa **Clear video** si quieres omitir la extracción de fotogramas clave.

Al separar voces, **Auto** puede continuar en CPU si se agota la memoria de la GPU con CUDA. Reintenta el segmento de audio en curso y conserva los segmentos procesados. Elige **CUDA** si toda la exportación debe ejecutarse en la GPU.

## Timing

En **Timing modes**, el método **Lazy** detecta actividad vocal a partir de un JSON de picos de la forma de onda. **Busy** combina silencios, detección de voz (VAD), flujo espectral, envolvente RMS y, si está disponible, la forma de onda. Usa el módulo incluido `kite.Timing`.

| Modo de Lazy y Busy | Qué hace |
| --- | --- |
| Full + polish | Detecta la voz, añade márgenes, encadena líneas y ajusta sus tiempos a fotogramas clave del vídeo. |
| Raw voice | Ajusta la entrada y la salida de cada línea a la voz detectada, sin añadir márgenes. |
| Post current | Parte de los tiempos actuales de cada línea y aplica los márgenes, el encadenado y el ajuste a fotogramas clave. |

En **Waveform JSON**, escribe la ruta del archivo de picos o selecciónalo con **Browse...**. Se guarda en caché durante la sesión. **Reload waveform cache** vuelve a leerlo. **Full + polish** y **Post current** requieren los fotogramas clave del vídeo cargado en Aegisub. **Raw voice** funciona con la detección de voz.

**Busy Files...** permite elegir los archivos que utiliza Busy. La ventana se abre al procesar con Busy si faltan tanto el JSON como los archivos de señales. **Legacy...** abre el selector de métodos de Legacy y sus archivos de silencios. Legacy alinea los límites de las líneas con grupos de silencios, prescinde de fotogramas clave y escribe marcas `[LZ ...]`.

**Style filter** admite **All**, **All Default**, **Default + Alt** o un nombre de estilo exacto. El campo adicional permite indicar un segundo estilo. En el campo Effect aparecen marcas `[TM-...]` cuando falta voz, la coincidencia es débil, hay solapamientos o la línea queda demasiado corta o con demasiados caracteres por segundo. Las marcas se limpian en la siguiente ejecución.

## Detección y márgenes

Lazy suaviza la envolvente de picos, aplica un umbral y elimina detecciones breves antes de fijar el intervalo de voz. Busy aplica los mismos márgenes finales al intervalo que obtiene al combinar las señales.

| Control | Qué ajusta |
| --- | --- |
| Search ± (ms) | Cuánto se extiende la búsqueda de voz antes y después de la línea. Con 0 se limita al intervalo de la línea. |
| Smoothing (ms) | La duración de la ventana de suavizado de la envolvente. |
| Auto threshold (Otsu) | Calcula el umbral entre voz y silencio. Al desactivarlo se usa una sensibilidad basada en percentiles. |
| Bridge gaps ≤ (ms) / Drop islands < (ms) | Rellena silencios breves dentro de la voz y descarta pulsos aislados antes de medir el intervalo. |
| Trim small edge spill | Descarta un pulso débil y separado de la voz en el borde de la línea para que no alargue su duración. |
| Margins · post-timing | Ajusta los márgenes de entrada y salida, los límites del encadenado y del ajuste a fotogramas clave, el recorte de voz permitido, la duración mínima y el umbral de caracteres por segundo. |

## Keyframes

Elige el vídeo y la carpeta de salida. FFmpeg decodifica el vídeo y SCXvid genera el registro de fotogramas clave. Cárgalo en Aegisub antes de usar los modos que ajustan los tiempos a esos fotogramas. En **Settings** puedes cambiar el sufijo del archivo, que inicialmente es `_keyframes.log`.

Para exportar datos de movimiento a After Effects, consulta [After Effects Keyframes en Rhea Signs](RheaSigns.md#after-effects-keyframes).

## Scream Detector

Scream Detector usa el filtro `astats` de FFmpeg sobre el audio o vídeo cargado y escribe la marca `[SCREAM]` en las líneas cuya intensidad destaca frente al resto del conjunto analizado.

| Control | Qué ajusta |
| --- | --- |
| Average line dB | Umbral de potencia media durante la línea. Un valor más cercano a 0 es más exigente. |
| Strong sample dB | Nivel a partir del cual una muestra cuenta como intensa. |
| Strong sample ratio (%) | Porcentaje mínimo del tiempo analizado durante el cual el nivel alcanza o supera el umbral de **Strong sample dB**. |
| Minimum samples | Número mínimo de muestras que debe tener una línea para evaluarla. |
| Robust z-score | Aplica un umbral adicional basado en la mediana y la desviación absoluta mediana de los niveles medios de las líneas. Con 0 se desactiva. |
| Apply to | Permite analizar todos los diálogos o solo las líneas seleccionadas. |
| Clear previous SCREAM marks | Elimina las marcas anteriores dentro del conjunto elegido antes de escribir las nuevas. |
| Reuse existing analysis log | Permite ajustar los umbrales sin volver a ejecutar FFmpeg si el registro corresponde a la ruta del archivo actual. |

## Waveform

| Comando | Intervalo exportado |
| --- | --- |
| Full audio | Un archivo con la forma de onda de toda la pista. |
| Selected span | Desde el inicio más temprano hasta el final más tardío de las líneas seleccionadas, incluidos los huecos. |
| Each selected line | Un archivo por cada línea seleccionada. |

El exportador lee el audio cargado o el del vídeo con la configuración compartida de FFmpeg. Si el subtítulo se llama `Episodio.ass`, la exportación completa guarda `Episodio.waveform.json` en la misma carpeta. Si aún no has guardado el ASS, se usan el nombre y la carpeta del archivo multimedia. En las exportaciones parciales, el nombre incluye el intervalo en milisegundos. **Each selected line** también añade un número de línea.

Cada exportación terminada sustituye al archivo anterior del mismo nombre. Con **Each selected line**, si una línea falla, se conservan los archivos que ya se terminaron de escribir.

El audio se decodifica en PCM mono de 16 bits a 48 kHz. El nivel base guarda un par de amplitudes mínima y máxima por milisegundo. Los demás niveles agrupan pares vecinos. `sourceStartMs` sitúa una exportación parcial en la línea de tiempo original. Timing y Smart Split de Chrono respetan ese desplazamiento.

`peaks` contiene pares de mínimos y máximos enteros. `pointMs` debe ser positivo y finito. La amplitud ayuda a localizar actividad. Escucha el audio para identificar lo que se dice.

### Ejemplo de una exportación parcial

Si seleccionas dos líneas que abarcan de 10,0 a 11,5 s y de 12,0 a 13,0 s, **Selected span** exporta de 10,0 a 13,0 s con el hueco intermedio. **Each selected line** crea dos archivos, cada uno con su propio desplazamiento.
