# Chrono Suite 1.8.6


[English](../ChronoSuite.md) | Español | [Índice](../../README.es.md#documentación)

Chrono Suite reúne herramientas de sincronización, revisión, limpieza, importación y edición. Abre **Chrono Suite** para usar el panel, o **Chrono Suite/Config** y **Chrono Suite/Help**. Bajo **: Kite Hotkeys :/Chrono Suite/** están Audit Markers, las utilidades y las herramientas adicionales. [Timing](AutoTiming.md) se abre desde Hephaestus.

La interfaz admite inglés, español y portugués. Los identificadores de las acciones permanecen en inglés para conservar atajos. Esta guía mantiene los nombres ingleses como referencia.

## Elegir una operación

- Para revisar tiempos, selecciona diálogos, aplica un preajuste de Audit y revisa las marcas de Effect. Usa esas marcas para orientar la revisión de la escena.
- Para sincronizar el diálogo, abre [Hephaestus → Automata → Audio → Timing](AutoTiming.md#timing). Usa **Raw Timing** para detectar cuándo empieza y termina la voz. Con **Full Timing** también puedes añadir márgenes y ajustar las líneas a los fotogramas clave. **Lazy** usa una forma de onda. **Busy** usa señales de voz y energía.
- Para editar texto, activa la utilidad deseada. Las secciones no vacías se ejecutan en el orden del panel; deja vacías las demás.
- Para preparar créditos y propiedades, abre Final Data. Su limpieza opcional afecta al archivo completo.

La mayoría de las utilidades de texto excluyen comentarios y dibujos. Las operaciones de tiempo y etiquetas pueden incluir dibujos; ordenación, plegado y gestión de comentarios tienen su propio alcance. Borrado y división actualizan la selección. Count CPS, Select Time Range y Copy Fold permiten consultar o seleccionar datos. Usa Deshacer para revisar cambios, especialmente si combinas utilidades.

## Panel principal

Audit Markers aparece a la izquierda; Utility Tools, a la derecha; Data Import y Extra Tools, abajo. **EXECUTE** aplica las secciones activas. Los botones están ordenados **Execute, Cleanup, Joinator, Final Data, Config, Help, Cancel**. Cleanup abre Text and Tag Cleanup.

Pasa el puntero por **Keyframe seal** para consultar los códigos de las marcas.

## Apply to y Filter

| Apply to | Selección utilizada |
| --- | --- |
| All Selected | Toda la selección. |
| By Style | Estilo igual a Filter. |
| By Actor | Actor igual a Filter. |
| By Effect | Effect contiene el texto de Filter. |
| By Layer | Capa igual al número de Filter. |

Chrono revisa los huecos y solapes solo entre las líneas que pasan el filtro. Compara las líneas consecutivas por tiempo de inicio, aunque en la cuadrícula haya filas sin seleccionar entre ellas. Si seleccionas una sola línea, no hay huecos que revisar.

**Copy Fold** y **Select Time Range** pueden ampliar la selección que recibe Aegisub al terminar. Las demás operaciones de ese mismo **Execute** conservan su alcance original.

## Preajustes de revisión

Los umbrales se definen en **Config > Audit Presets** y las marcas se escriben en Effect.

| Preajuste | Revisión |
| --- | --- |
| Ends Only / Start Only | Fin o inicio respecto a fotogramas clave cercanos; escribe Miss KF y Twin KF. |
| Full Audit | Texto, composición, tiempos, CPS, huecos y estructura. |
| Duration | Duraciones frente a Short y Long. |
| CPS | Velocidad frente al máximo configurado. |
| Short Gaps / Large Gaps | Huecos cortos o largos. |
| Both Gaps | Ambas comprobaciones; marca las dos líneas vecinas con el valor en milisegundos. |
| Overtime | Duración por encima de su máximo específico. |

**Short/Long** miden la duración. Si un borde cae en un fotograma clave, **Twin KF** busca otro cercano. **Miss KF** detecta fotogramas clave cercanos que el borde no alcanzó. **Overtime** tiene su propio umbral. **Min/Max CPS** indican la velocidad de lectura y **Short/Large gap** miden los huecos. **Max Width** indica el ancho visual en píxeles. Los tiempos se expresan en milisegundos.

## Fotogramas clave

- **KF Mode**: Start Only, End Only o Both.
- **KF Dir**: búsqueda hacia Back, Forward o Both. Vacío utiliza Back.
- **Keyframe Seal**: añade `START-ON-KF` o `END-ON-KF` si el borde coincide.
- **Mark continuous (0 ms)**: incluye huecos de cero milisegundos.
- **Ignore gap on KF**: omite huecos cuyo borde coincide con un fotograma clave.
- **Clear previous markers** quita las marcas de auditoría anteriores y conserva el resto de Effect.

**Twin KF** y **Miss KF** omiten el fotograma clave del extremo opuesto de la misma línea. En una línea de 1000 a 1200 ms, **Ends Only** ignora el fotograma clave de 1000 ms y **Start Only** ignora el de 1200 ms. La búsqueda continúa en la dirección elegida dentro del rango del preajuste o del que escribas en milisegundos. **Keyframe Seal** sigue indicando las coincidencias exactas.

## Single Marker

Sustituye al preajuste por una comprobación individual. Las marcas se escriben en Effect.

| Marca o acción | Criterio |
| --- | --- |
| Number Effects | Numeración consecutiva. |
| Add Identifier | Identificador único de 14 dígitos por línea. |
| UPPERCASE | Texto completo en mayúsculas. |
| THREE-LINES | Texto mostrado en tres renglones. |
| NO-END-PUNCT / FINAL-COMMA | Ausencia de puntuación final / coma final. |
| UNPAIRED-PUNCT | Signos sin pareja. |
| STRONG-EXCL | Exclamación visible, incluida su variante de ancho completo. |
| STRONG-QUEST | Palabra con apertura `¿` y cierre `?`. |
| MIXED-EMPHASIS | Palabra con aperturas `¡¿` o cierres `?!` combinados. |
| SEMICOLON | Presencia de `;`. |
| STUTTER | Patrón X-X con la misma letra y un guion. |
| SHORT-LAST-LINE | Último renglón visualmente corto. |
| BROKEN-TAG | Bloque de etiquetas vacío o mal formado. |
| OVERLAP | Solape con otra línea. |
| DEFAULT-STYLE | Estilo Default. |
| ITALIC-ERROR | Inconsistencia de cursiva. |
| PARENTHESES | Paréntesis sin pareja. |
| NAME-PREFIX | Prefijo de nombre de hablante. |
| MULTI-SENTENCE | Más de una oración. |
| LINE-BREAK, POSITION-TAG, CLIP-TAG, FADE-TAG, TRANSFORM-TAG, KARAOKE-TAG | Presencia de salto o etiqueta correspondiente. |
| DRAWING-CLIP | Dibujo vectorial que también tiene `\clip` o `\iclip`. |
| COMMENT-BLOCK / HAS-DIGITS / HAS-CJK | Comentario interno / dígitos / caracteres CJK o kana. |
| FULL-ITALIC | Línea completa en cursiva. |
| DOUBLE-SPACE / EDGE-SPACE | Espacios dobles / espacios iniciales o finales. |

## Utility Tools

Cada sección tiene un desplegable independiente. Dejarlo vacío omite la sección.

### Case

| Acción | Resultado |
| --- | --- |
| Toggle `\an8` / Toggle Italics | Alterna alineación superior / cursiva. |
| Uppercase / Lowercase | Convierte todo el texto a mayúsculas / minúsculas. |
| Title Case | Inicial mayúscula por palabra. |
| Sentence Case | Inicial mayúscula por oración. |
| Capitalize First / Lowercase First | Cambia el primer carácter visible. |

### Punct / Text

| Acción | Resultado |
| --- | --- |
| Toggle ¡! / Toggle ¿? / Toggle ¡¿?! | Alterna signos de apertura. |
| Normalize Ellipsis | Unifica puntos suspensivos. |
| Add Ellipsis | Añade puntos suspensivos al final. |
| Erase Leading Ellipsis | Retira los iniciales. |
| Erase Inner Ellipsis | Retira los interiores y conserva los finales. |
| Ellipsis to Comma / Ellipsis to Period | Cambia los finales por coma / punto. |
| Unify Quotes / Latin Quotes («») | Unifica comillas / usa comillas angulares. |
| Normalize Dashes | Normaliza guiones y rayas. |
| Trim Trailing Spaces | Elimina espacios finales. |
| Remove Duplicate Letters | Elimina letras consecutivas repetidas. |
| Add Stutter / Normalize Stutter | Añade tartamudeo / normaliza iniciales y aplica [TT]. |
| Add Ah Prefix | Añade `Ah,` y un espacio al inicio del diálogo. Quita el prefijo si la línea ya empieza por `Ah,` o `ah,`. |

### Tags / Comments

| Acción | Resultado |
| --- | --- |
| Fold by Identifier | Pliega grupos de al menos dos líneas con el mismo identificador. |
| Extract Tags | Traslada etiquetas del texto a Effect. |
| Reinsert Tags | Devuelve etiquetas de Effect al texto y cambia punto y coma por coma dentro de los bloques. |
| Remove Tags | Retira bloques de etiquetas. |
| Merge Tags | Une bloques de etiquetas adyacentes: `{\an5}{\blur2}` pasa a `{\an5\blur2}`. Conserva comentarios y bloques separados. |
| Remove Inline Comments | Retira comentarios internos. |
| Extract Actors and Split | Extrae información del actor del texto. |
| Swap Text and Comments | Intercambia texto visible y comentarios internos; conserva los tags. |
| Delete Comment Lines | Elimina filas comentadas. |
| Comments to Top / Comments to Bottom | Lleva los comentarios al inicio o al final de la selección. |
| Effects to Top | Lleva arriba las filas con Effect, conservando su orden relativo. |

### Smart

| Acción | Resultado |
| --- | --- |
| Smart Break | Equilibra ancho visual y pausas. |
| Smart Split | Divide frases con la onda de audio. |
| Bidirectional Snapping | Ajusta inicio y fin al fotograma clave más próximo dentro del alcance configurado. |
| Remove Honorifics | Encierra honoríficos japoneses en `{…}` para ocultarlos sin borrarlos de la fuente. |
| Caption Clarifier | Normaliza corchetes e indicaciones. |
| Complete Sentences | Une filas seleccionadas compatibles si una oración incompleta continúa en minúscula. Revisa [POSSIBLE-JOIN] cuando haya un solape o cambie el formato. |
| Erase Blank Lines | Elimina filas que solo contienen espacios o saltos de línea. Conserva espacios duros, etiquetas, comentarios y filas con Actor, Effect o datos adjuntos. |
| Current Frame to Effect | Añade el fotograma actual del vídeo a Effect. |
| Copy Fold | Muestra filas ASS del pliegue de la primera línea seleccionada para copiarlas y selecciona ese pliegue. |

### Split / Join

Cuando Chrono reparte la duración según la longitud del texto, reserva al menos una centésima de segundo por fragmento y conserva el final original. Si falta tiempo, deja la línea intacta.

| Acción | Resultado |
| --- | --- |
| Split by Sentence / Split by Comma | Divide por oración o por coma. |
| Pivot `\N` | Desplaza el salto. |
| Remove `\N` | Retira los saltos y consolida espacios. |
| Join Same Text | Une filas seleccionadas contiguas si coinciden el texto, el estilo, la capa, los márgenes, Actor, Effect y los datos adjuntos. |
| Join Overlaps | Une grupos superpuestos, abarca sus límites y separa textos con `\N`. |
| Join Overlap Sentences | Une grupos superpuestos como oración en orden de filas; conserva la primera como base y amplía el final. |
| Divide by `\N` | Divide en cada salto existente. |

### Time / Sort

| Acción | Resultado |
| --- | --- |
| Copy Times | Copia tiempos de una línea a otras. |
| Select Time Range | Selecciona por intervalo. |
| Sort by Text Length / Sort by CPS | Ordena por longitud del texto visible o por velocidad de lectura. |
| Sort Odd Even | Ordena según el valor numérico par o impar de Effect. |
| Count CPS | Muestra CPS promedio. |
| Import Text | Sustituye las filas seleccionadas por orden e inserta las que sobren. El texto simple conserva los tiempos de destino. Las filas ASS completas aportan sus tiempos. |
| Kite Timing | Ajusta márgenes y encadenado en las filas seleccionadas. Conserva los tiempos de las filas vecinas que quedan fuera de la selección. |
| Align to First Start | Desplaza desde la segunda fila para alinear su inicio al de la primera, conservando las distancias relativas. |
| Start Snap Back / Start Snap Forward | Ajusta el inicio al fotograma clave anterior o siguiente. |
| End Snap Back / End Snap Forward | Ajusta el final al fotograma clave anterior o siguiente. |
| Add Lead-In Left / Add Lead-In Right | Adelanta o retrasa el inicio según el paso configurado. Si la línea anterior termina justo donde empieza esta, también mueve su final. Si hay un hueco, el inicio solo puede adelantarse hasta el final de la anterior. |
| Add Lead-Out Left / Add Lead-Out Right | Adelanta o retrasa el final. Si la línea siguiente empieza justo en ese punto, también mueve su inicio. |
| Chain Left / Chain Right | Extiende el inicio hasta el final de la línea anterior o el final hasta el inicio de la siguiente, dentro de la distancia máxima configurada. |

### Karaoke

**Romaji Karaoker (Word → `\k`)** genera karaoke de romaji por palabra con etiquetas `{\k}`.

## Data Import

Pega filas ASS completas en Data Import. Si dejas el cuadro vacío, se omite la sección. Los cuatro modos por solapamiento omiten eventos comentados. Import Text omite dibujos. Import Tags combina dibujos con dibujos y texto con texto. Los identificadores de datos extra pertenecen al archivo de origen y no se copian.

| Opción | Función |
| --- | --- |
| Import Effects | Añade los valores no vacíos de Effect de las líneas que se solapan, en el orden en que se pegaron. |
| Import Text | Añade el texto de las líneas que se solapan, en el orden en que se pegaron. |
| Import Actor | Copia el actor de la línea con mayor solapamiento entre las que tienen actor. |
| Import Tags | Combina las etiquetas iniciales con las de la línea de mayor solapamiento positivo. En caso de empate, usa la primera que se pegó. |
| Import Lines | Sustituye cada diálogo seleccionado por una copia del grupo ASS completo. Cada copia toma los tiempos de su destino y conserva los campos de origen, incluidos comentarios, etiquetas y espacios. |
| Song Sync | Alinea el grupo con la referencia Comment de capa 50. Añade el Effect de la fila elegida a los efectos ordinarios y conserva efectos funcionales como Banner y Scroll. Si hay distintas referencias de tiempo o alguna fila empezaría antes de 0 ms, cancela la importación. |
| Same Layers | Limita Import Effects, Import Text, Import Actor e Import Tags a las líneas de la misma capa. |
| Text as {...} | En la interfaz en español se llama **Texto en {...}**. Encierra en un comentario cada texto que añade Import Text. |

Para **Import Lines** (**Importar líneas**), pega filas ASS completas. Las casillas **Same Layers** y **Texto en {...}** no afectan a esta operación.

**Import Tags** conserva el texto, los comentarios, las etiquetas intermedias y las etiquetas iniciales que no sustituye. Por ejemplo, al importar `\bord3` en `{\pos(200,180)\bord1}Cartel` se conserva la posición y el borde pasa a 3. Una etiqueta `\move` sustituye a `\pos` y `\iclip` sustituye a `\clip`. Las transformaciones `\t` importadas se añaden a las existentes. Si la línea de origen elegida no tiene etiquetas iniciales o los intervalos solo se tocan, el destino queda intacto.

## Tools y botones directos

- Para exportar [After Effects Keyframes](RheaSigns.md#after-effects-keyframes), abre **Rhea Signs** y elige la acción en **Toolbox**.
- **Text Replacer**: sustituye texto visible conservando etiquetas.
- **mpv QC** lee `[hh:mm:ss.ms] [Tipo] Observación {sugerencia}`. Añade la nota a Effect y la sugerencia de texto como comentario. Con tolerancia cero incluye el instante inicial y excluye el final. Las sugerencias con etiquetas quedan en la nota.
- **Text and Tag Cleanup**: elimina los signos, espacios, comentarios y etiquetas elegidos.
- **Final Data**: edita título y créditos, con limpieza opcional de todo el archivo.

## Config

Guarda idioma (`en`, `es`, `pt`), pasos Lead-In/Lead-Out, distancias Chain, parámetros Kite Timing y alcances de ajuste a fotogramas clave. Audit Presets guarda umbrales Twin/Miss, duración, CPS, huecos, overtime y ancho.

Las dos casillas de **Marcadores de auditoría** vienen desactivadas. Se aplican al pulsar **Ejecutar** con una revisión activa y al usar el atajo **Audit Markers**.

- **Vaciar Effect antes de marcar** limpia todo el campo una sola vez después de filtrar, antes de ejecutar las utilidades, importar datos y revisar las líneas. Borra notas, identificadores, instrucciones de karaoke, Banner y Scroll, incluso en las filas que no reciban marcas. Conserva los valores añadidos durante la misma ejecución.
- **Subir las líneas marcadas por tiempo de inicio** coloca las coincidencias de la revisión actual al principio de la selección filtrada. Las líneas con el mismo inicio mantienen su orden relativo, al igual que las que no recibieron marcas. Las filas fuera de la selección permanecen en su sitio.

## Final Data

Pega ocho líneas en **Final Data** en el orden indicado. Deja una línea en blanco por cada campo que quieras dejar vacío.

1. Título
2. Guion original
3. Traducción
4. Edición
5. Tiempos
6. Punto de sincronía
7. Actualizado por
8. Detalles de actualización

**Añadir episodio desde el nombre del archivo** requiere un archivo guardado con número de episodio y un título que no esté vacío. Reconoce `SxxExx`, omite los sufijos de resolución y hash entre corchetes y conserva los números de episodio largos. **Guardar** aplica los cambios. **Cancelar** deja las propiedades intactas.

**Limpiar todo el archivo de subtítulos** elimina eventos comentados, comentarios internos, diálogos vacíos y datos extra de los eventos. Vacía Actor y Effect, salvo los efectos Banner y Scroll. Conserva el texto que empieza transparente, los dibujos y los espacios duros.

Trabaja en una copia si los comentarios contienen fuentes de karaoke o notas de sincronía. Aegisub puede volver a escribir las rutas de medios vinculados al guardar. Revisa el archivo guardado antes de compartirlo.

## Ejemplos y límites

- Joinator con filas a 4–5 s y 1–2 s produce un evento a 1–5 s y mantiene el texto en orden de filas. Conserva etiquetas iniciales y metadatos de la primera, no todo el formato intermedio de las demás.

## Preferencias y soporte

Se guardan las preferencias de cada herramienta.

[Discord de soporte](https://discord.gg/Egq8us4xZC).

## Unión, división y desplazamiento

Abre **Joinator** y elige qué texto conservar.

- **Join:** combina texto visible, conserva los tags iniciales de la primera fila y baja la inicial tras coma o puntos suspensivos.
- **Keep Second:** exige dos filas y copia el segundo texto completo.
- **Keep Last:** copia el texto completo de la última fila seleccionada.
- **No Inner ...:** une y retira los puntos suspensivos internos.
- **One Phrase:** cambia puntos entre oraciones por comas y baja la inicial siguiente: `Hola. ¿Cómo estás?` → `Hola, ¿cómo estás?`. También acepta una sola fila. Conserva abreviaturas comunes, decimales, siglas y puntos suspensivos; revisa los nombres propios.

Todos conservan los demás campos de la primera fila y abarcan el inicio mínimo y el final máximo. El texto sigue el orden de las filas. Join, No Inner ... y One Phrase se detienen si encuentran un dibujo o si la unión descartaría texto oculto.

**Smart → Smart Split** usa una forma de onda de Wave2json. Pulsa **Examinar...** para elegir el archivo JSON. Marca **Recargar onda** si cambiaste su contenido. **Continuo** conserva los extremos y corta en el centro de cada pausa. **Raw** ajusta cada frase a la voz. Pulsa **Dividir** y revisa las marcas `[CS-*]` en Effect para localizar cortes dudosos. Smart Split omite dibujos, karaoke y animaciones temporales. **Smart Break** equilibra el ancho visual y las pausas sin alterar los saltos existentes.

**Karaoke → Shift Following Lines** desplaza en bloque las filas que están debajo de la activa, incluidos los comentarios. La primera empieza **100 ms** después del final de la activa. Conserva el orden, las duraciones y la separación. Si algún tiempo quedara en negativo, cancela el desplazamiento. Incluye la fila activa en la selección. Ejecuta por separado las acciones que reordenen, dividan o borren filas.


**Normalize Stutter** normaliza las iniciales repetidas y aplica tartamudeo a las líneas con `[TT]`; es una acción directa.
