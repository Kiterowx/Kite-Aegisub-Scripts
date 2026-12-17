# Rhea Signs 3.1.0

[English](../RheaSigns.md) | Español | [Índice](../../README.es.md#documentación)

Con Rhea Signs puedes ajustar el texto de un cartel, cambiar su perspectiva, cubrir las letras originales o convertir contornos en dibujos ASS. Selecciona las líneas en Aegisub y abre **Automation → Rhea Signs**. Los controles están en inglés.

## Comandos

Los comandos directos están en `: Kite Hotkeys :/Rhea Signs`. Si personalizaste el menú de DependencyControl, la ruta puede llevar un prefijo. Puedes asignar atajos en Aegisub sin instalar la macro Hotkeys.

| Comando | Función |
| --- | --- |
| Rhea Signs | Elegir y combinar acciones en el panel principal. |
| Clip2Sign | Ajustar el texto a cuatro esquinas y tomar muestras del fondo para crear una máscara. |
| Signs Editor | Reemplazar textos repetidos y ajustar efectos por carácter. |
| Sign Builder | Colocar el texto sobre un recuadro con resplandor. |
| Shapes/Repeat Inside | Distribuir copias de un dibujo dentro de un clip o contorno. |
| Shapes/Text to Shape | Convertir texto en un dibujo en la misma posición. |
| [Shapes/AddTexture](AddTexture.md) | Aplicar una textura vectorial a un texto o dibujo. |
| Shapes/Unify Drawing Pivots | Asignar un pivote común a varios dibujos sin moverlos en pantalla. |
| Shapes/Place on Perimeter | Repetir grupos de dibujos a lo largo de contornos cerrados. |
| Shapes/Shape Color Optimizer | Unir colores parecidos o reducir las franjas de un degradado. |
| Shapes/Simplify Drawing | Reducir el número de puntos de un dibujo. |
| Matte2Draw | Convertir imágenes PNG en escala de grises en clips o dibujos. |
| Tools/Style to Tags | Pasar propiedades del estilo a etiquetas ASS. |
| Tools/After Effects Keyframes | Exportar posición, escala y rotación. |
| Tools/Split at Visual Changes | Dividir una línea cuando cambia una zona del video. |
| Tools/Remove Redundant Zero Tags | Quitar etiquetas con valor cero que no afectan a la imagen. |
| Font Manager | Revisar las fuentes y editar o clonar estilos de todo el archivo. |
| Frame Fades | Elegir una operación de fundido. |
| Fade Actions/In | Terminar el fundido de entrada en el fotograma actual. |
| Fade Actions/Out | Empezar el fundido de salida en el fotograma actual. |
| Fade Actions/Clean | Quitar fundidos intermedios entre grupos de líneas contiguos. |
| Text Shuffler | Mezclar los textos de la selección sin cambiar los tiempos ni los demás campos. |

## Panel principal

Elige una acción en cada sección que necesites y deja las demás en blanco. Al pulsar **Execute**, Rhea aplica **Perspective**, **Masks**, **Shapes**, **Sign** y **Toolbox**, en ese orden. Puedes deshacer cada paso por separado. Por ejemplo, si creas una máscara y aplicas un efecto al texto, solo el texto original recibe el efecto.

Si dos acciones necesitan la misma guía o una reemplaza la línea que necesita la otra, Rhea te pide que cambies la combinación. Los botones de la parte inferior funcionan por separado.

## Clip2Sign

1. Pausa el video en un fotograma donde se vea todo el cartel. Escribe la traducción en una línea estática. Traza un clip rectangular o un cuadrilátero convexo sobre la cara del cartel. Deja fuera el marco y las ilustraciones.
2. Revisa **Map** en el panel principal. **ABCD** conserva la orientación original. **BADC** invierte el texto en el eje horizontal.
3. Pulsa **Clip2Sign**. Rhea comenta la línea original y selecciona el texto proyectado sobre la nueva máscara. Comprueba los bordes y los reflejos en el video.

Para proyectar solo el texto, elige **Clip to Perspective**. Para cubrir las letras originales sin cambiar la perspectiva de tu texto, usa **AutoMask Simple**. Tanto Clip2Sign como AutoMask Simple necesitan una versión de Aegisub que permita leer los píxeles del video.

Con un clip de cuatro esquinas, ambas herramientas pueden estimar un degradado suave a partir del fondo que se ve entre las letras. Puedes calcar el cartel hasta el borde. Rhea compara los colores a ambos lados del trazo. En carteles con iluminación desigual, la máscara puede ocupar hasta 112 líneas de dibujo.

La máscara es estática. Revisa toda la toma por si el cartel se mueve, cambian los reflejos o algún objeto pasa por delante. Si Rhea no logra distinguir las letras del fondo, busca un fotograma más claro o trabaja por renglones.

## Signs Editor

Selecciona las líneas del cartel y abre **Signs Editor**. El editor omite los comentarios. **Skip drawings** está activo de forma predeterminada. **Apply character limit** excluye las líneas que superan el límite elegido, inicialmente de 150 grafemas.

Las líneas con el mismo texto visible comparten una fila. Escribe la traducción en **Replacement text**, a la derecha. Conserva una fila por grupo y usa `\N` para los saltos de línea. Para borrar el texto de un grupo, deja su fila vacía. Introduce texto sin llaves ni etiquetas.

Rhea solo actualiza los grupos que cambias. Si conservas el número de palabras, mantiene las etiquetas que separan una palabra de otra. Para las demás, calcula la posición según la longitud del nuevo texto. Puedes regenerar los degradados de color y alfa por separado de los patrones numéricos de rotación, espaciado o escala.

**Fit replacement text to the original width and height** ajusta el tamaño de la fuente antes de aplicar la perspectiva. La posición y los clips se mantienen fijos. Si Rhea no puede medir bien una línea, aplica el texto nuevo con el tamaño de fuente original. Al terminar, indica cuántas líneas quedaron sin ajustar.

## Masks

Elige **From clip** o un dibujo de la biblioteca. Para las máscaras manuales, ajusta la alineación, el color y el alfa ASS.

| Acción | Resultado |
| --- | --- |
| Create Mask | Inserta un dibujo una capa por debajo del original. Si el original está en la capa cero, lo sube a la uno. |
| Convert to Mask | Reemplaza la línea por un dibujo. |
| Replace Mask | Sustituye el primer dibujo por una figura de la biblioteca. Si usas un clip, coloca el dibujo en una línea aparte. |
| AutoMask Simple | Toma muestras del fotograma actual, cubre la zona del clip y conserva el original como comentario. |
| Save Shape | Guarda el dibujo de la primera línea seleccionada con el nombre que escribas en **Name**. |
| Delete Shape | Elimina la figura guardada con ese nombre. |

**From clip** usa un único clip estático. **Create Mask** quita ese clip del original. Un clip inverso aporta el contorno de la zona excluida. Si usas una figura de la biblioteca, el original conserva su clip.

Para **AutoMask Simple**, traza un clip normal alrededor de las letras. Puedes usar rectas, curvas de Bézier cúbicas y huecos. Deja fondo visible dentro del clip y evita incluir bordes e ilustraciones. Si el fondo tiene una trama o un reflejo, revisa el resultado a tamaño real.

Si la línea contiene texto, AutoMask Simple selecciona una copia sin el clip. La copia conserva los tiempos, la posición, el estilo y las demás etiquetas. La máscara va una capa por debajo del texto. Si el original está en la capa 0, la máscara queda en la 0 y el texto pasa a la 1. La máscara usa su propio color y `\bord0\shad0\blur1`.

Para crear solo la máscara, usa una línea que contenga únicamente el clip. Rhea selecciona todos los dibujos de la máscara en la capa original. Puedes dejar **Name** vacío. Solo se usa con **Save Shape** y **Delete Shape**.

Rhea guarda los dibujos a escala `\p1` en `dramaturgy_masks.txt`, en la carpeta de usuario de Aegisub. Los nombres no admiten dos puntos ni saltos de línea. El nombre `from clip` está reservado. Si repites un nombre, reemplazas la figura guardada. Si borras una versión personalizada de `square`, `rounded`, `circle` o `triangle`, recuperas la figura original.

## Distribución del texto

### Typewriter

Revela un grafema a la vez. **Frame** usa los tiempos de los fotogramas del video. **Duration** reparte los pasos a lo largo de la línea. Rhea también usa la duración cuando faltan los tiempos del video. El primer carácter aparece al inicio. Los dibujos y saltos de línea no consumen pasos. Rhea restaura el alfa de cada canal. Divide primero las líneas que tengan el alfa animado.

### Vertical Drop

Coloca los caracteres visibles en una columna. **Vertical gap** añade espacio tras medir cada carácter y admite valores negativos. Los espacios desplazan el siguiente carácter sin crear una línea visible. Si el original se mueve, cada carácter sigue el mismo desplazamiento.

### Circle Text

Define `\pos` y `\org`. La distancia entre ambos más el ajuste del radio debe ser positiva. **Tracking** añade espacio entre caracteres. Elige rotación normal, invertida o vertical y usa **Reverse** para cambiar de sentido. Rhea conserva el original como comentario a menos que marques **Delete source**.

### Curve Text

Dibuja un clip vectorial en cada línea o comparte el primer trazado válido de la selección. Rhea centra el texto sobre el trazado, gira cada glifo según la tangente y sustituye el original por líneas en la capa siguiente. Si el texto no cabe, alarga el trazado o reduce el tamaño de fuente.

## Perspective

Usa líneas estáticas para convertir clips. Quita movimientos, fundidos, transformaciones y karaoke. Para **Clip to Perspective**, usa un dibujo o un solo estilo de texto. Separa los dibujos del texto.

Si la proyección de un texto con saltos de línea (`\N`) requiere `\fax`, **Clip2Sign** y **Clip to Perspective** vuelven a intentarlo con **3. Minimize fax** solo para esa línea. Rhea conserva tu ajuste de **Origin**. Si aún hace falta `\fax`, proyecta cada renglón por separado con su propio clip.

| Modo | Operación |
| --- | --- |
| Clip to Perspective | Ajusta la línea a un rectángulo o cuadrilátero convexo. **Remove clip** elimina la guía tras la proyección. |
| Perspective to Clip | Recupera el plano a partir de los datos extra, la marca guardada en el texto o la geometría actual, en ese orden. |
| Copy exact (same plane) | Copia la perspectiva, la posición y el origen. |
| Copy static plane (keep `\pos`) | Conserva la posición del destino. |
| Copy move plane (whole plane) | Traslada el plano copiado y su origen a la posición de destino. |
| Copy with corner swap | Reordena las esquinas del original según **Map**. |
| Rotate current plane | Gira o refleja cada línea en su propio plano. |
| Mass FSC (lock quad) | Ajusta la escala sin desplazar las cuatro esquinas. |
| Scale quad (3D box) | Cambia el tamaño del cuadrilátero desde su centro. |
| Bake extradata | Guarda el plano en el texto con una marca `\_persp`. |
| Restore extradata | Recupera el plano a partir de la marca. |
| Identity reproject | Recalcula las etiquetas para el plano actual. |

Los modos de copia agrupan por **Efecto** igual que [Copy Tags en Obake](Obake.md#copy-tags). Elige **BCDA** para girar 90° en sentido horario, **DABC** para girar 90° en sentido antihorario o **CDAB** para girar 180°. **BADC** refleja el plano en horizontal y **DCBA** en vertical. **Rotate current plane** conserva los tiempos de `\move` y omite los planos inválidos y las líneas con geometría mixta o animada.

Para **Mass FSC**, fija X o Y en el texto. Rhea ajusta el tamaño de fuente, el espaciado y la otra escala. Para fijar ambos ejes, conserva la proporción original. Los dibujos admiten valores independientes.

**Origin** permite mantener el origen del destino, usar el centro del cuadrilátero o minimizar el cizallamiento horizontal. Si aparece el aviso de escala de profundidad, compara `PlayResY` con `LayoutResY` o con la altura del video antes de continuar.

## Shapes

### Repeat Inside

Añade un clip normal a un dibujo estático sin rotación. También puedes seleccionar una guía y, a continuación, el dibujo que usarás como plantilla. La guía puede ser un clip o un dibujo con `\pos`.

Elige **Ordered** para distribuir las copias en filas o columnas, o **Random** para probar posiciones al azar dentro de la guía. **Fit axis** y **Fit count** fijan el tamaño antes de aplicar la rotación y la separación. Por ejemplo, en una guía de 400 px de ancho, si eliges el eje horizontal y fijas **Fit count** en 4, cada círculo sin borde mide 100 px de diámetro a escala completa. Con escalas entre 60 y 100, los diámetros varían entre 60 y 100 px.

Deja **Max** en blanco para usar un valor fijo. Los ángulos positivos giran en sentido antihorario. **Check fit** muestra la cantidad, el tamaño y la semilla sin editar las líneas. Usa la misma semilla y los mismos ajustes para repetir una distribución. **Apply** comenta la plantilla y selecciona las copias. Si no cabe ninguna, aumenta **Fit count** o reduce la escala. Rhea reserva espacio para el borde, la sombra y el desenfoque.

### Text to Shape

Selecciona texto estático con un solo estilo por línea. Rhea convierte los glifos en un dibujo y aplica la posición, la escala, el cizallamiento y la rotación. Conserva colores, clips y fundidos y comenta el original. Usa `\N` para los saltos de línea o `\q2` para desactivar el ajuste automático de renglones. Revisa los bordes si el renderizador sustituye una fuente o cambia el espaciado.

### AddTexture

Pega un dibujo o un clip para cubrir texto o dibujos. Activa **Cut to outline** para recortar los trazos o desactívalo para conservar un clip editable. Consulta las [opciones de AddTexture y la guía de migración](AddTexture.md).

### Unify Drawing Pivots

Selecciona al menos dos dibujos estáticos con posiciones explícitas. La línea activa aporta el pivote si forma parte de la selección. Rhea ajusta las coordenadas locales para mantener los dibujos en su sitio. Los clips en pantalla se quedan fijos. Divide primero las líneas con geometría animada.

### Place on Perimeter

Selecciona el contorno base y después las plantillas. Las capas con la misma posición forman una unidad. Puedes usar solo los contornos exteriores o incluir los huecos. Elige un patrón de repetición o escribe los números de las unidades en **Custom**, por ejemplo `1, 2, 2, 3`. Rhea conserva la base y reemplaza las plantillas por las copias. El límite es de 10 000 líneas o 16 MiB.

### Shape Color Optimizer

Para dibujos estáticos compatibles, elige **Auto**, **Similar colors** o **Full gradient**. Si dejas el umbral de OKLab en cero, Rhea usa la intensidad seleccionada. **Bands** fija la cantidad deseada de franjas, con un mínimo de dos. Si el degradado cambia el orden de los dibujos superpuestos, Rhea prueba **Similar colors**. Activa **Show optimizer summary** para revisar la reducción antes de aplicarla.

### Simplify Drawing

Reduce puntos en los segmentos rectos y convierte en rectas las curvas de Bézier cúbicas casi planas. La tolerancia inicial es de 0,05 unidades de dibujo a `\p1` antes de aplicar escala o perspectiva. Usa cero para quitar solo los puntos que están en una misma recta. Las curvas B-spline se conservan. Amplía el dibujo para revisar los bordes.

## Sign Builder

Rhea agrupa las líneas que coinciden en el tiempo y coloca sus recuadros uno junto a otro cerca del borde superior del video. Comenta cada original y usa su capa para el fondo, la siguiente para el resplandor y la tercera para el texto. Las líneas nuevas conservan los tiempos y los saltos de línea explícitos.

En **Config** puedes ajustar los colores, el alfa, los márgenes, la separación, el ancho máximo, el desenfoque y los fundidos. Rhea reduce el texto hasta que quepa en el espacio disponible. Cada fundido dura como máximo la mitad de la línea.

## Font Manager

Font Manager revisa los estilos y las etiquetas `\fn` que están fuera de las transformaciones en todo el archivo. **Swap** cambia una fuente en los estilos y, si lo eliges, también en las etiquetas del texto. **Refresh** actualiza la lista. Con **Edit** o **Colors** puedes modificar solo los campos marcados de los estilos seleccionados. Escribe un nombre de estilo por fila.

**Clone** copia un estilo con sus colores originales o con otros nuevos. Elige un nombre único sin comas ni saltos de línea. Al cerrar el administrador, se conservan los cambios aplicados.

## Toolbox

**Style to Tags** escribe los valores elegidos del estilo como etiquetas. Puedes proteger las etiquetas existentes, omitir ceros y expandir los cambios de estilo con `\r`. **Remove Redundant Zero Tags** revisa estilos, restablecimientos y transformaciones antes de quitar etiquetas.

**Frame Fades** abre los controles de fundido. En **Fade Actions**, **In** y **Out** usan el fotograma actual, que debe estar dentro de todas las líneas seleccionadas. Cada acción conserva la duración del fundido opuesto. **Clean** quita los fundidos intermedios entre grupos contiguos. Selecciona al menos dos grupos con tiempos idénticos entre las líneas de cada grupo.

## Matte2Draw

Abre el video y usa imágenes PNG de 8 bits en escala de grises, sin entrelazado ni canal alfa. Las imágenes, el video y el guion deben tener las mismas dimensiones. **Clip** muestra la zona blanca, **iClip** la oculta y **Shape** crea un dibujo blanco. Rhea conserva los originales como comentarios.

Para una línea, elige un PNG para toda su duración o un PNG numerado por fotograma. Las secuencias en modo **Clip** o **iClip** requieren texto o dibujos estáticos. Quita primero los clips existentes. Para varias líneas, elige un PNG numerado por cada combinación distinta de inicio y fin. Usa una misma carpeta y un mismo prefijo para toda la secuencia. Para una sola línea, numera las imágenes sin saltos. Rhea ordena los archivos por número y los intervalos por inicio y después por fin. Las capas de un mismo intervalo comparten el clip. **Shape** crea un dibujo por imagen.

## Configuración

En **Config** puedes definir el color de las máscaras, los ajustes de Sign Builder, los valores iniciales de Repeat Inside, el botón predeterminado de Matte2Draw y la salida para After Effects. Rhea guarda las preferencias entre sesiones.

## Split at Visual Changes

Abre el video y selecciona una línea. En **Toolbox**, elige **Split at Visual Changes**. Define una zona de muestra rectangular o usa un clip rectangular fijo. Ajusta la diferencia de color y los umbrales de la zona completa y de cada bloque. Revisa los cortes propuestos antes de aplicarlos.

**Keep animation** ajusta los tiempos de las etiquetas compatibles. **Freeze each segment** toma los valores del primer fotograma de cada segmento. Puedes conservar el original como comentario y quitar el clip de guía. Retira primero el karaoke y los efectos temporizados incompatibles.

## After Effects Keyframes

Selecciona las líneas de movimiento y elige **After Effects Keyframes** en **Toolbox**. En **Config**, elige **Text file** para guardar un archivo `.txt` o **Aegisub window** para seleccionar y copiar los datos.

Rhea exporta **Position**, **Scale** y **Rotation** en el orden de la selección y numera las muestras desde cero. Lee `\pos` o `\move`, las etiquetas de escala y las de rotación, incluidas las transformaciones compatibles de los bloques iniciales. Si el cartel tiene perspectiva, compara el resultado con el video. Para extraer cambios de escena, usa [Timing de Hephaestus](AutoTiming.md#keyframes).
