# Audio

[English](../AutoTiming.md) | Español | [Hephaestus](Hephaestus.md)

Abre **Automation → Hephaestus → Automata → Audio**.

## Timing

Selecciona diálogos con duración positiva. El texto puede estar vacío. **Full Timing** detecta voz, ajusta los márgenes y alinea los tiempos con los fotogramas clave. **Raw Timing** usa los límites de voz. **Post-Timing** ajusta los tiempos existentes. Para detectar voz, elige **Lazy** con forma de onda o **Busy** con señales. Puedes generarlas desde la pista seleccionada o importar archivos.

Aegisub espera mientras Timing está abierto. Pulsa **Preview timing** y revisa la propuesta antes de elegir **Apply to selection**. **Back** vuelve a los ajustes. **Manual correction** abre la línea de tiempo. La longitud del texto influye en el aviso de velocidad de lectura.

## Tools

Exporta formas de onda, señales, voces o fotogramas clave mientras editas en Aegisub. Los intervalos seleccionados conservan los tiempos que tenían al abrir Tools. **All files** incluye la separación de voces. Audio incluye Silero VAD para generar señales de voz. Elige Fast o Quality al instalar el separador.

## Keyframes

Full y Post pueden usar los fotogramas clave de Aegisub, detectar cortes o importar un registro v1. Para ver un registro exportado, ábrelo desde el menú Vídeo de Aegisub.

## Detect loud lines

Elige la selección o todo el diálogo y pulsa **Analyze**. Revisa y aplica las marcas [SCREAM] en Effect. Se conservan el texto y los tiempos. Si cambias los tiempos, repite el análisis con **Replace previous flags** activado.
