# Obake 0.5.0

[English](../Obake.md) | Español | [Índice](../../README.es.md#documentación)

Obake permite editar etiquetas ASS, crear transiciones y dividir líneas animadas. Selecciona líneas de diálogo sin comentar y abre **Obake**. Elige una acción y pulsa **Ejecutar**. **Ayuda** muestra las instrucciones de la acción elegida. Puedes cambiar de idioma sin perder la selección. **Obake/Help** también funciona sin líneas seleccionadas.

## Comandos

Los diez comandos están en `: Kite Hotkeys :/Obake/`. Si DependencyControl usa un menú personalizado, búscalos dentro de ese menú. Los nombres de los atajos se mantienen en inglés.

| Acción | Atajo | Resultado |
| --- | --- | --- |
| Apply chain | `build t() chain` | Agrega una cadena de transformaciones. |
| Retime transforms | `retime t() tags` | Adapta los tiempos de las transformaciones a la duración actual. |
| In-Out tags | `create in/out t() tags` | Extrae los extremos de una línea o crea una transición por par. |
| Gunfight of Tags | `randomize numeric tags / FBF` | Varía los valores elegidos por línea o fotograma. |
| ZigZag lines | `alternate selected lines by frames` | Alterna dos o más líneas. |
| Animation FX | `apply animation presets` | Aplica un efecto de animación. |
| Border layers | `create border layers` | Coloca el relleno sobre los bordes acumulados. |
| Color preset | `apply color-layer preset` | Separa el relleno, el borde, el brillo o la sombra. |
| Transform Splitter | `Transform Splitter` | Divide la animación en el fotograma activo. |
| Tag Editor | `Tag Editor` | Copia, filtra y ajusta etiquetas o alinea posiciones. |

Cada acción se deshace en un paso. Si se cancela o falla una escritura, se restaura la selección original sin cambios en las líneas. Obake selecciona las líneas que genera.

## Cadenas de transformaciones

Copia las etiquetas de la cuadrícula o escríbelas sin llaves. Cada fila contiene un tiempo y las etiquetas que se deben alcanzar en ese momento. Hay ocho filas por página. **Anterior** y **Siguiente** conservan los cambios. **Add+** duplica la última fila y abre su página. **Rem-** quita la última fila y deja al menos dos. **Restablecer** recupera la cadena inicial.

Activa **Quitar `\t` existentes** para sustituir las transformaciones del texto. Obake coloca la cadena en el bloque inicial o crea uno antes del texto. La aceleración debe ser positiva. Si escribes cero, Obake usa el valor predeterminado.

| Forma | Uso del campo Valor |
| --- | --- |
| Fotogramas clave manuales | Usa los tiempos de las filas. Omite Valor y Retardo. |
| Una vez | Pasa del primer estado al último. |
| Ida y vuelta | Dedica la mitad del tiempo a cada dirección. |
| Yoyo (N ciclos) | Repite el recorrido completo al menos una vez. |
| Pulso (ms) | Fija la duración de cada medio ciclo, desde 1 ms. |
| Pasos (N) | Calcula dos o más estados a lo largo de la transición. |

En el modo manual, usa **Porcentaje** o **ms desde inicio**. Obake limita los tiempos a la duración de la línea y ordena las filas por tiempo. Si dos filas coinciden, usa la última. La primera fila da el estado inicial y cada fila siguiente crea una transformación. Si queda un solo estado, lo aplica sin animación.

Los demás modos usan la primera y la última fila. **Retardo** desplaza el inicio de la animación sin mover la línea. Puedes elegir milisegundos, un porcentaje o el fotograma actual. Si el retardo ocupa toda la línea, no queda tiempo para animarla.

**Pasos** calcula valores, colores y clips rectangulares a partir de las etiquetas y del estilo. Por ejemplo, cuatro pasos de `\fscx100\fscy50` a `\fscx200\fscy150` alcanzan las escalas 125/75, 150/100, 175/125 y 200/150. Cada paso es una transformación. Obake comprueba la selección completa y se detiene si una línea dura cero.

## Animation FX

Elige un efecto y ajusta el paso en milisegundos, la cantidad, la aceleración o los colores según la tabla. Activa **Quitar `\t` existentes** para reemplazar las transformaciones anteriores en los efectos que agregan una nueva.

Con karaoke válido, el inicio del segundo bloque define un punto temporal interior. `\kt` fija un inicio absoluto y, si un bloque contiene varias duraciones, se usa la última. Comentarios y etiquetas dentro de transformaciones no crean puntos de karaoke. Los efectos que utilizan ese punto retiran las etiquetas de karaoke y conservan el resto. Sin él, las operaciones por fotograma usan el cursor de video.

| Preajuste | Resultado y controles |
| --- | --- |
| Blur In / Blur Out | Desenfoque 8 → 0 o 0 → 8. Aceleración opcional. |
| Fade In / Fade Out | Alfa global FF → 00 o 00 → FF. Aceleración opcional. |
| Scale Up / Scale Down | Escala X/Y 100 → 115 o 115 → 100. Aceleración opcional. |
| Pop In / Pop Out | Escala 40 → 100 con aparición, o 100 → 40 con desaparición. Aceleración opcional. |
| Color Flash | Color 1 → Color 2 en el primer 30 % y regreso. |
| Color Pulse | Alterna los dos colores. Paso fija la duración de medio ciclo. |
| To Color (frame) | Lleva relleno, borde y sombra a Color 1 desde el punto de karaoke/cursor hasta el final. |
| To Style (frame) | Parte de Color 1 y alcanza los colores del estilo en ese punto. |
| Border Pulse | Una transición de borde 2 → 6. Aceleración opcional. |
| Glow Pulse | Una transición de desenfoque 1 → 8 y borde 2 → 4. Aceleración opcional. |
| Shake V / H / XY | Giro Z alternado alrededor de un origen desplazado. Paso controla medio ciclo y Cantidad, el ángulo. |
| Wobble (frz) | Alterna el giro en Z según el paso y la cantidad. |
| Glitch | Varía la inclinación y el espaciado según el paso y la cantidad. |
| Dramatic Pulse | Usa Color 1 y Paso para crear una capa de brillo que se desvanece y otra que recupera su escala inicial. |
| Flashback (fad) | Entrada y salida de 200 ms. |
| Split Line | Revela la segunda parte en el punto de separación con dos líneas consecutivas. |
| Split Line Fad | Conserva la primera parte y añade la segunda en una capa superior con entrada de 250 ms. |
| Split Title | Oculta el relleno en la capa inferior y quita el borde de la superior. |

Color Pulse, Shake, Wobble y Glitch admiten pasos desde 1 ms. Dramatic Pulse reserva tiempo para que la escala vuelva al 100 % incluso en líneas cortas. Flashback reemplaza el fundido anterior. To Style aplica de inmediato los colores del estilo si el fotograma coincide con el inicio.

Shake usa la posición explícita o la que indican el estilo y los márgenes. Para simular la sacudida gira el texto alrededor de un origen lejano. Usa una línea sin rotación ni cambios de estilo con `\r`.

Para **Split Line** o **Split Line Fad**, escribe `{\k20}Uno{\k80}Dos` o separa las dos partes con `|` y sitúa el cursor dentro de la línea. Con `\k20`, la segunda parte aparece a los 200 ms y sigue visible hasta el final. Split Line Fad le da una entrada de 250 ms en una capa superior. Todas las líneas deben tener un punto de separación válido.

## Capas de color y borde

| Color preset | Capas |
| --- | --- |
| Decompose (Fill + Border) | Abajo oculta relleno y conserva borde/sombra. Arriba conserva relleno y elimina borde/sombra. |
| Blur + Glow | Abajo usa blur 3 y alfa global 80. Arriba añade blur 0.6 si no existe un blur explícito fuera de transformaciones. |
| Sombra de contorno | La sombra de abajo queda hueca. La copia de arriba queda sin sombra. |
| Shadow Trick | La capa inferior termina en `\alpha&HFF&\4a&H00&\xshad0.001\yshad0\1a&HFE&`. La sombra cubre también el interior de las letras. |
| Double Border Blur | Relleno arriba, borde normal con blur 0.4 en medio y borde doble con blur 2 abajo. |
| Clean Layers (Flatten) | Retira alfas y marcadores CAL, y lleva cada línea a capa 0. |

**Double Border Blur** usa el mayor borde explícito de la línea. Si falta, toma el borde del estilo o 2 si tampoco encuentra el estilo.

En **Border layers**, activa hasta cuatro bordes y asigna un grosor y un color a cada uno. Con B1 en 1 y B2 en 2, el borde interior mide 1 y el exterior mide 3. El relleno queda encima. Si todos los bordes están desactivados, la línea queda intacta.

Obake añade un marcador `[CAL-NNN]` en **Efecto** y conserva el resto del campo. Para fijar los valores de cada capa, quita las etiquetas que podrían anularlos, incluso dentro de las transformaciones, y los vuelve a aplicar después de `\r`.

Para comparar las sombras, oculta la copia superior. **Clean Layers** quita también las etiquetas de alfa dentro de `\t` y conserva las demás transformaciones. Cada línea queda por separado.

## Retime transforms

Usa **Recalcular tiempos de t()** para ajustar la animación a la duración actual de la línea. Obake toma el mayor tiempo final positivo de las etiquetas `\t`, aunque aparezca en la primera. No guarda la duración anterior ni cambia el inicio o el fin de la línea.

Por ejemplo, con `\t(100,500,\blur4)` en una línea de 1.000 ms, el resultado es `\t(200,1000,\blur4)`. Si habías dejado los últimos 500 ms en reposo, ese margen desaparece. Mover los dos extremos por igual conserva la duración. Cambiar solo uno la modifica. En ambos casos, Obake calcula la proporción a partir de las etiquetas actuales.

`\t(etiquetas)` y `\t(aceleración,etiquetas)` ya siguen la duración de la línea. Un fin de 0 significa hasta el final. Si conoces la duración anterior, puedes pasar `retime_source` a `dispatch` en milisegundos para conservar un margen proporcional. También se admiten `retime_target` y `retime_info`. Una transformación con argumentos inválidos detiene toda la operación.

## Transform Splitter

Para cortar una animación, sitúa el cursor dentro de las líneas y ejecuta **Divisor de transformaciones**. El fotograma activo queda en el segundo tramo. El atajo usa el corte de Aegisub, redondeado a centésimas. Con `dispatch`, `split_time` indica un tiempo absoluto del video en milisegundos.

En una línea de 1.000 ms, prueba `{\1c&H0000FF&\t(0,400,\1c&H00FF00&)\t(400,1000,\1c&HFF0000&)}Texto`. Al cortar a los 600 ms, el cambio de rojo a verde ya terminó. El segundo tramo mantiene la curva original. Empieza a un tercio del cambio de verde a azul. El intervalo `-200,400` indica que ya pasaron 200 ms de esa transición. El valor negativo evita que vuelva a empezar.

El divisor conserva la aceleración, las transformaciones simultáneas, `\move`, `\fad` y `\fade`. Cada línea debe incluir una transformación y abarcar el corte. Se rechazan el karaoke, las transformaciones anidadas y los cortes en los extremos. Si alguna línea falla, ninguna se divide.

## In-Out tags

**Una línea.** Abre el video y selecciona una línea. Obake comenta el original y deja una muestra de un fotograma en cada extremo, con un hueco entre ambas si hay fotogramas intermedios. Si solo hay un fotograma, crea una sola muestra. A 25 fps, una línea de 0 a 1.000 ms deja visibles los fotogramas 0 y 24. Edita la segunda muestra, selecciona las dos y vuelve a ejecutar el comando para unirlas.

**Dos o más líneas.** Cada valor de **Efecto** debe aparecer dos veces. Cuatro líneas con el campo vacío forman un grupo inválido. Obake ordena cada par por tiempo y luego por fila. Comenta las fuentes y selecciona la transición, que cubre desde el primer inicio hasta el último fin, incluidos los huecos.

Usa el mismo estilo, capa, márgenes y etiquetas fijas. Coloca `\r` antes de las demás etiquetas. Si defines un valor al inicio, escríbelo también al final aunque coincida con el estilo. Las etiquetas iniciales compatibles pasan a `\t`. Da la posición en ambos extremos o deja que los dos la hereden. Solo se pueden interpolar clips rectangulares del mismo tipo. Los clips vectoriales deben coincidir.

Antes de unir, resuelve o retira `\t`, `\fade` y las etiquetas de karaoke. Un `\fad` inicial aporta la entrada de la primera línea y la salida de la segunda. Si cambia el texto, puedes elegir cuál conservar. Si el texto coincide, las etiquetas intermedias también deben coincidir. Obake comprueba todos los pares antes de escribir.

## Gunfight of Tags

Marca las etiquetas que quieras variar. El número junto a cada una indica cuántas veces aparece en la selección. **Todas** y **Ninguna** cambian las casillas. Obake trabaja con las etiquetas escritas en las líneas.

| Control | Uso |
| --- | --- |
| Mín. y Máx. | Límites del cambio que se suma. Si los inviertes, Obake los ordena. |
| Paso y Dec | El paso fija el incremento. Con cero, el cambio es continuo. Dec controla la precisión de 0 a 8 decimales. |
| Semilla | Repite el resultado con la misma selección y ajustes. El cero elige otra semilla. |
| Vínculo | Varía cada valor o comparte el cambio por etiqueta, línea o eje. |
| Eje X, Eje Y | Elige las coordenadas. La escala de un clip vectorial se conserva. |
| Escalares y discretos | Incluye valores simples, colores y alfa. |
| Tiempos | Permite cambiar los tiempos de las etiquetas marcadas. Marcar `\k` conserva `\kt`. |
| Dentro de `\t` | Modifica las etiquetas seleccionadas dentro de las transformaciones. |
| Parámetros de `\t` | Permite ajustar los tiempos y la aceleración de `\t`. |
| Bloques `{*}` | Incluye bloques que empiezan por `*` o `>`. |
| Mínimo 0 y Proteger enteros | Evitan negativos en propiedades que lo requieren y respetan los valores discretos. |
| Período FBF | Fotogramas por tramo o filas por grupo. |
| Usar la selección como secuencia FBF | Con varias líneas, conserva los tiempos y agrupa las filas en orden. |
| Informe | Muestra la semilla, los valores modificados y el número de líneas. |

Con una línea o con la casilla de secuencia desactivada, Obake divide cada línea modificada según los tiempos del video. Aplica la variación antes de evaluar el movimiento, el color y el fundido en el primer fotograma visible del tramo. Mantiene ese estado hasta el siguiente tramo. Usa un período de 1 para evaluar cada fotograma.

El inicio y el fin de la línea se conservan. El fotograma del límite final queda fuera. Por ejemplo, de 0 a 120 ms a 25 fps hay tres fotogramas, en 0, 40 y 80 ms. Los cortes de edición pueden quedar entre dos fotogramas. Si el intervalo no contiene fotogramas o la precisión de ASS impide separarlos, la operación se detiene.

Los comentarios y los números sueltos junto a una etiqueta se conservan. Escribe las etiquetas en bloques que empiecen con `\`. Algunos reproductores también interpretan barras invertidas dentro de comentarios.

## ZigZag lines

Selecciona dos o más estados. Se alternan en orden de filas desde el inicio mínimo hasta el fin máximo, incluidos huecos. El período fija la longitud de cada fragmento en fotogramas. Las fuentes se sustituyen y la secuencia queda seleccionada.

Obake calcula cada estado en el instante de presentación del primer fotograma del tramo, respecto al inicio de la línea que le corresponde. Si la misma línea reaparece, su animación continúa. Usa tiempos iguales para sincronizar todas las líneas.

## Tag Editor

Abre **Obake → Editor de etiquetas**. Al abrirse por primera vez, Obake importa los ajustes del editor de Rhea y reasigna los atajos y favoritos que reconoce. Si falta un atajo, asígnalo a `: Kite Hotkeys :/Obake/Tag Editor` en las preferencias de Aegisub.

Selecciona líneas sin comentar. Usa **Copiar etiquetas** o **Conservar solo** con las categorías marcadas. Para **Ajustar / transformar** y **Alinear posiciones**, elige la acción y pulsa **Ejecutar**.

### Copy Tags

Obake agrupa las líneas por **Efecto**. La primera de cada grupo con varias líneas aporta las etiquetas. Los campos vacíos forman un solo grupo. Si todos los valores son distintos, la primera línea seleccionada aporta las etiquetas al resto.

**Leer todos los bloques de origen** incluye las etiquetas posteriores al primer bloque. **Reemplazar etiquetas equivalentes** sustituye solo las categorías presentes en el origen, incluidas alternativas como `\pos` y `\move`. **Añadir al final del primer bloque** añade las etiquetas al final del primer bloque. **Mostrar resultado** muestra las categorías copiadas y el número de líneas modificadas.

### Keep Only

Conserva las categorías marcadas y elimina las demás. Obake mantiene el texto, los comentarios y el modo de dibujo. El filtro también afecta a las etiquetas dentro de las transformaciones. Revisa las casillas antes de aplicar la operación.

### Resize / transform

Marca una categoría para excluirla si Obake ya la detectó o para añadirla si falta. Por ejemplo, puedes excluir el tamaño de fuente detectado y añadir la posición. Obake toma del estilo algunos valores ausentes.

| Modo | Cálculo |
| --- | --- |
| Sumar | `valor + cantidad` |
| Porcentaje | `valor × (1 + cantidad / 100)` |
| Transformar | Añade una `\t` que abarca la duración de la línea para las etiquetas numéricas compatibles. |

Al seleccionar una transformación, el ajuste abarca sus tiempos y los valores numéricos internos. Los colores y nombres de fuente se conservan. Las coordenadas de los clips vectoriales cambian en su propia escala de dibujo. Usa valores válidos para etiquetas como la alineación, que solo admiten ciertos números.

En **Sumar** y **Porcentaje**, los ajustes de tamaño de fuente, espaciado y escala conservan las cuatro esquinas del cartel en perspectiva. Si Obake no puede recuperar el plano, deja la selección intacta.

### Pos Align

La primera línea señala el destino y la segunda sirve de referencia. Obake resta la segunda posición de la primera y desplaza todas las líneas a partir de la segunda por esa distancia. Usa `\pos`, el inicio de `\move` o la posición que definen el estilo y los márgenes.

**Conservar org** desplaza la posición o la trayectoria. **Mover org** también desplaza el origen y los clips, incluso dentro de las transformaciones. Si las posiciones coinciden y ambas líneas tienen orígenes explícitos distintos, Obake puede usar la diferencia entre ellos.

## Dependencias

DependencyControl instala `a-mo.Line`, ASSFoundation, Yutils, Perspective, `kite.Core`, `kite.UI`, `kite.AssContext` y `kite.ShapeOptimizer`. Consulta la [lista de dependencias](Dependencies.md).
