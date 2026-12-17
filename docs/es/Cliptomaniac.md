# Cliptomaniac 0.5.0

[English](../Cliptomaniac.md) | Español | [Índice](../../README.es.md#documentación)

Abre **Cliptomaniac** para editar clips ASS, colocar texto con guías o trabajar fotograma a fotograma. **Cliptomaniac/Help** explica las 41 acciones. Puedes asignar atajos en **: Kite Hotkeys :/Cliptomaniac/**.

## Elegir la geometría de origen

| Objetivo | Entrada y acción |
| --- | --- |
| Ajustar un recorte al texto | Autofit clip to text ajusta uno existente; Create clip around text puede empezar sin clip. |
| Usar contornos | Text to clip usa la fuente; Shape to clip usa el dibujo ASS. |
| Mover varias líneas juntas | Guía recta de dos puntos y Clip to reposition. |
| Cambiar giro o inclinación | Una guía define FRZ, FAX o FAY. Debe tener longitud y dirección utilizables. |
| Ajustar perspectiva | Clip to perspective usa cuatro esquinas; Complete quadrilateral parte de tres. |
| Seguir un `\move` | Move clip with line desplaza el clip con el texto o cubre todo el recorrido. |
| Convertir animación | Animated clip to FBF muestrea por fotogramas; Export clip track to AE exporta datos. |
| Revisar geometría | Clip diagnostics informa del clip; Measure clip mide longitudes y ángulos. |

La mayoría de las acciones usa el primer clip o guía válido. Comprueba si la acción admite un rectángulo, un trazado vectorial o un clip inverso. Las coordenadas corresponden a la resolución del guion. Si el dibujo tiene otra escala, tenla en cuenta al medir distancias en píxeles.

Si la línea no lleva `\pos`, Cliptomaniac calcula su posición a partir de la alineación, los márgenes y la resolución del guion. Los márgenes de la línea tienen prioridad sobre los del estilo.

Selecciona las líneas de diálogo y elige una acción. Las acciones directas se ejecutan de inmediato. Si abriste las opciones desde el panel principal, **Cancel** te devuelve a ese panel. Para cambiar de idioma, pulsa **Español** o **English**.

Cliptomaniac guarda las preferencias por acción e importa los ajustes anteriores de `kite-cliptomaniac.json`. Si no puedes guardar un cambio, revisa el registro. La macro Hotkeys es opcional.

## Fotogramas y franjas

FBF usa las marcas de tiempo del video desde el inicio de la línea hasta antes del final. Conserva los tiempos exteriores de la línea original. Si no hay fotogramas visibles o los cortes no se pueden guardar en centésimas de segundo, la selección queda intacta. **Unir iguales** combina eventos consecutivos idénticos. **Máx. de fotogramas** limita el total de eventos FBF de la selección después de unirlos. El valor inicial es 400. Usa 0 para quitar el límite. **Comentar original** conserva la línea de origen como comentario.

Activa **Crear líneas** para obtener una copia por franja. Usa **Comentar original** para ocultar la línea de origen. Si desactivas **Crear líneas**, solo se aplica la primera franja a la línea original.

**Horizontal** divide el ancho y **Vertical** divide el alto. Para evitar huecos, cada franja rectangular se extiende medio píxel más allá del borde compartido. El límite de fotogramas no se aplica a las franjas. Un tamaño pequeño puede generar muchas líneas. Al cancelar, se recuperan la selección y las líneas originales.

## Acciones

Los nombres siguientes coinciden con la interfaz inglesa. Las acciones indicadas como directas no abren opciones.

### Add clip points

Añade puntos conservando la forma. **Add by** elige distancia o cantidad. **Distance** inserta cada intervalo de píxeles y conserva el resto antes del siguiente punto original. **Points** añade esa cantidad uniformemente por segmento.

### Adjust by clip scale

Usa dos trazos como medidas de origen y destino. En **Eje**, elige el ancho, el alto o ambos. Puedes ajustar `fscx`, `fscy`, `fs`, `fsp`, `bord` y `shad`. La casilla `blur` ajusta tanto `\blur` como `\be`. Activa **Mostrar reporte** para ver el porcentaje aplicado.

### Align to clip

Acción directa. Lleva la posición al punto más cercano del trayecto.

### Animated clip to FBF

Carga un video y selecciona una línea con clip y movimiento, transformaciones, fundido o karaoke. Si el clip está animado, se necesita un rectángulo inicial y otros del mismo tipo en las transformaciones. Un clip fijo conserva su posición aunque el texto se mueva. Para que lo acompañe, usa **Mover clip con la línea**.

**Solo clip** calcula el clip en cada fotograma y ajusta los tiempos de las demás transformaciones. **Línea completa** también calcula los valores de esas transformaciones. Ambos modos calculan la posición de `\move` y ajustan los tiempos de karaoke.

### Autofit clip to text

Ajusta el clip al texto. **Mode** elige la parte; **Section axis**, división horizontal o vertical; **Margin**, expansión o reducción; **Tolerance**, simplificación; **Sections**, cantidad; **Index**, sección personalizada; **Bleed**, solape entre secciones; **No shrink**, impide reducir respecto al clip anterior; **Style pad**, incluye borde, sombra y desenfoque.

**Incluir movimiento y transformaciones** mide los límites renderizados de todos los fotogramas, respeta `\an` e ignora clips solo durante la medida. Necesita video. Consolida clips en uno estático conservando su tipo.

### Bezier clip to curved text

Convierte una Bézier cúbica en giro y espaciado por carácter. **Curve depth** al 100 % genera un arco circular compensado; al 0 %, una recta; valores mayores aumentan la profundidad. **Extra fsp** añade espaciado. **Remove guide clip** retira la guía.

### Calibrate clip X

Acción directa. Hace horizontal el primer trazo.

### Calibrate clip Y

Acción directa. Hace vertical el primer trazo.

### Circle from 2 points

Acción directa. Usa el primer trazo como diámetro de un círculo.

### Clip boolean with text/shape

Combina el clip con el contorno del texto o dibujo. **Boolean mode** conserva la intersección o resta la forma al clip. **Tolerance** simplifica y **Close paths** cierra contornos abiertos antes de combinar.

### Clip diagnostics

Acción directa. Muestra tipo, tamaño, puntos y estado del plano de perspectiva.

### Clip to FAX

Convierte el primer trazo en inclinación X. **Remove guide clip** retira la guía.

### Clip to FAY

Convierte el primer trazo vertical en inclinación Y. **Remove guide clip** retira la guía.

### Clip to FRZ

Convierte el primer trazo en giro Z. **Remove guide clip** retira la guía.

### Clip to move

Convierte una posición fija en movimiento usando el primer trazo. **Remove guide clip** retira la guía.

### Clip to perspective

Usa un rectángulo o cuatro lados rectos. Cliptomaniac ordena las esquinas por su posición en pantalla, sin depender de la longitud del texto. **Corner order** permite girar o invertir ese orden. **Origin** elige el ancla. **Remove guide clip** quita la guía después de proyectar.

Puedes conservar las transformaciones de color. Aplica la perspectiva antes de animar la posición, la escala o el giro, o usa fotogramas con geometría fija.

### Clip to reposition

Traza una recta de dos puntos desde la posición de origen hasta el destino. La primera guía desplaza todas las líneas seleccionadas, sus clips y los planos de perspectiva guardados. **Remove guide clip** quita solo esa guía.

### Clip to shape

Acción directa. Convierte el primer clip en dibujo editable.

### Complete quadrilateral

Traza dos lados rectos en un mismo clip vectorial. Con tres puntos, Cliptomaniac elige la unión más probable sin depender del orden del trazo. Para indicar cuál es la esquina común, dibuja dos trazos que compartan un extremo, por ejemplo `m 30 120 l 30 40 m 30 40 l 180 40`. Deja abierta la cuarta esquina.

La acción usa primero el plano guardado o `\_persp`. Si la línea ya tiene giro en X o Y, puede usar el plano del texto proyectado. En los demás casos estima la cuarta esquina a partir de los tres puntos, incluso sin video. Varios planos pueden dar los mismos tres puntos. Comprueba el resultado sobre el cartel antes de aplicar **Clip to perspective**. Si alguna línea tiene una guía o un plano guardado inválidos, la selección queda intacta.

### Copy clip/iclip

Copia el primer clip fijo a las líneas correspondientes o desde la primera al resto. Omite destinos con clips animados o con varios clips.

### Merge clip/iclip

Acción directa, llamada **combinar clip/iclip** en español. La primera línea de diálogo seleccionada por orden del subtítulo aporta su primer clip; cada línea de diálogo seleccionada posterior que tenga clip recibe todos sus trazos. La fuente queda intacta. Cada destino conserva su tipo `clip` o `iclip` y su escala vectorial; los rectángulos se convierten en trayectos y las coordenadas de la fuente se adaptan a la escala del destino. El campo Effect no cambia la fuente.

Los trazos se añaden como contornos separados, conservando guías abiertas, curvas y formas múltiples. Por ejemplo, `m 0 50 l 100 50` y `m 50 0 l 50 100` quedan como dos trazos en cruz. Se añade geometría, sin hacer una unión de polígonos ni cambiar el sentido de los contornos. Solo se usa el primer clip de cada línea; se omiten comentarios, líneas no seleccionadas, líneas sin clip utilizable y clips dentro de `\t(...)`.

### Create clip around text

Crea un clip alrededor del texto, incluida inclinación y perspectiva. **Margin** amplía o reduce; **Tolerance** simplifica; **Style pad** incluye borde, sombra y desenfoque. **Replace existing clip** sustituye el primero.

**Incluir movimiento y transformaciones** combina los límites renderizados de todos los fotogramas, con video cargado. Respeta `\an`, ignora clips durante la medida y ya incluye la apariencia visible del estilo. Al reemplazar, consolida todos los clips en uno estático y conserva clip o iclip.

### Create strip clips

Selecciona un rectángulo, un vector de cuatro lados o texto sin guía. **Franjas** define la dirección y **Tamaño** fija el grosor aproximado en píxeles. Sin guía, **Incluir movimiento y transformaciones** mide el área que ocupa el texto durante toda la animación. Esta opción requiere video.

### Expand clip margin

Un **Margin** positivo amplía el clip y uno negativo lo reduce. Si el margen elimina el ancho o el alto, el clip queda intacto. **Tolerance** controla la simplificación del trazado.

### Export clip track to AE

Selecciona las líneas con clip. El comando concatena las muestras en orden temporal y muestra los datos de Position, Scale y Rotation de After Effects en la consola. Cuenta los fotogramas según los tiempos del video. Si no detecta una tasa constante, indica los FPS de la composición de After Effects. Sin tiempos de video, estima la cantidad de fotogramas a partir de esa tasa y la duración de cada línea.

### Extract clip as mask line

Crea un dibujo una capa por debajo de la línea original con el contorno del clip fijo, el color del estilo y `\bord0\shad0\blur1`. El texto y sus etiquetas quedan en la línea original. Si estaba en la capa 0, pasa a la 1 para dejar la máscara en la 0.

### Fit text to clip guide

Usa la primera guía clip/iclip para ajustar texto. En **X axis**, su distancia horizontal define el ancho máximo; en **Y axis**, la vertical define y equilibra los renglones. Conserva alineación y tipo de clip sin retirarlo.

### Measure & transform clip

Usa dos trazos como medidas anterior y posterior para añadir una animación de tamaño. **Axis** elige ancho o alto; **Angle mode** decide si también cambia el giro; **Show report** muestra las medidas.

### Measure clip

Mide los dos primeros trazos en píxeles del guion y muestra sus ángulos. Si comparten un extremo, también indica el ángulo interior que se ve en la imagen.

### Move clip with line

Dibuja un solo clip fijo alrededor del texto en la posición inicial de `\move`. Selecciona la línea y elige la salida en **Mover clip con la línea**.

- **Automática** añade un `\t` al rectángulo con los tiempos del movimiento. Los vectores siguen a la línea fotograma a fotograma. Los saltos instantáneos en un tiempo mayor que cero también usan fotogramas.
- **Cubrir todo el recorrido** crea un rectángulo fijo que abarca el clip al inicio y al final. Deja visible el espacio entre ambos extremos, incluso fuera de la forma original. Requiere un `\clip` normal.
- **Fotograma a fotograma** calcula la posición de la línea y desplaza el clip la misma distancia. También admite `\iclip`. Carga un video para las salidas que usan fotogramas.

Con `\move(100,100,200,150,100,600)\clip(80,90,120,110)`, **Automática** añade `\t(100,600,\clip(180,140,220,160))`. **Cubrir todo el recorrido** cambia el clip por `\clip(80,90,220,160)`. Ambas conservan el `\move` original.

Esta acción traslada el clip. Para incluir cambios de tamaño o giro del texto, usa **Crear clip alrededor del texto** con **Incluir movimiento y transformaciones**. Si el clip ya está animado, usa **Clip animado a FBF**. Convierte los segmentos de spline en rectas o curvas cúbicas antes de mover el clip.

### New clip shape

Acción directa. Inicia otra forma desde el último punto del trayecto.

### Perspective to clip

Acción directa. Reconstruye cuatro puntos desde el plano guardado o la geometría proyectada actual.

### Position at clip midpoint

Acción directa. Lleva las líneas al punto medio de su clip o del primero seleccionado.

### Rect clip to vector

Convierte un rectángulo fijo en un trazado editable. ASS no admite animar un clip vectorial con `\t`. Para convertir rectángulos animados, aplica primero **Clip animado a FBF**.

### Rectangle from diagonal

Acción directa. Construye un rectángulo a partir del primer trazo diagonal.

### Remove clip points

Acción directa. Elimina puntos alternos conservando la validez de cada forma.

### Rescale by rectangle clip

Dibuja un `\clip` o `\iclip` rectangular y elige qué propiedades ajustar. Si tienes una guía vectorial y te sirve el rectángulo que la contiene, usa primero **Clip vectorial a rectangular**.

- **Encajar** mantiene el texto dentro del rectángulo. **Rellenar** cubre el área. **Estirar** ajusta ancho y alto por separado.
- **Centrar** coloca `\pos` según la alineación. Las líneas con `\move` conservan su movimiento.
- **Quitar clip guía** elimina el rectángulo después del ajuste.
- **Ancho** y **alto** modifican `\fscx` y `\fscy`. El espaciado sigue la escala horizontal.
- El borde, la sombra y el desenfoque usan la media geométrica de ambas escalas. Las etiquetas de borde y sombra con valores separados para X e Y siguen la escala de cada eje.
- **Mostrar reporte** indica los porcentajes aplicados en X e Y.

### Shape to clip

Acción directa. Usa el dibujo como área de recorte.

### Text to clip

Usa el contorno real de texto o dibujo. **Clip type** elige clip, iclip o tipo actual. **Margin** ajusta el borde; **Tolerance** simplifica; **Close paths** cierra huecos; **Replace existing clip** sustituye el primero; **Comment source** conserva el original comentado y crea una copia recortada.

### Toggle clip/iclip

Acción directa. Alterna entre mostrar y ocultar el interior.

### Vector clip to rect

Acción directa. Convierte el trayecto en su rectángulo envolvente mínimo.

## Ejemplos y límites

- Una guía de (100,200) a (140,220) representa (+40,+20) en Clip to reposition.
- Trazos de longitud 100 y 150 dan una proporción 1.5. Adjust by clip scale la aplica; Measure & transform clip la anima.
- Un evento de 120 ms a 25 FPS genera tres intervalos por fotograma sin unir. Un límite de 2 lo rechaza sin editar; cero lo permite.
- Las medidas aproximadas de fuente requieren revisión visual. La medición del movimiento y las transformaciones abarca cada fotograma y puede tardar en eventos largos.
- Se admiten inclinaciones de magnitud superior a 100 si son finitas y no singulares. Guías degeneradas, denominadores casi nulos y dimensiones inutilizables se rechazan.

## Dependencias

Sigue los [pasos de instalación](../../README.es.md#instalación) e instala los [módulos de Cliptomaniac](Dependencies.md#dependencias-por-script). De Aegisub-Motion, selecciona el módulo **Line** (`a-mo.Line`).

Los contornos y la perspectiva dependen de la fuente instalada, el renderizador y el cartel.
