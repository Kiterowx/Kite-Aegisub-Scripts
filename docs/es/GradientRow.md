# Gradient Row 2.0.0

[English](../GradientRow.md) | Español | [Índice](../../README.es.md#documentación)

Gradient Row crea degradados mediante copias recortadas en franjas o colores entre grafemas visibles. Selecciona uno o varios diálogos sin comentar y abre **Gradient Row**.

## Modos

| Modo | Resultado |
| --- | --- |
| Horizontal | Franjas que avanzan por el ancho. |
| Vertical | Franjas que avanzan por la altura. |
| Rotated | Franjas según el ángulo elegido y la orientación de la línea. |
| Char Line | Reinicia el degradado de caracteres en cada línea. |
| Char Selection | Extiende un degradado por las líneas en el orden recibido. |
| [Extra] Channel Gradients | Define un degradado espacial para cada canal de color ASS. |
| [Extra] Refit Gradient | Ajusta las franjas existentes al texto editado. |

Los modos espaciales comentan las fuentes e insertan copias recortadas y coloreadas, que quedan seleccionadas. Los modos de caracteres editan las líneas y conservan la selección; omiten dibujos vectoriales. Los espacios normales consumen una posición de color. `\N`, `\n` y `\h` se conservan sin consumirla. Los grafemas mantienen juntas las marcas combinantes, los emoji unidos y las parejas de bandera.

## Paleta y controles

La paleta muestra ocho colores por página. **Add+** copia el último color y abre su página. **Rem-** lo quita hasta que quedan dos. Usa los botones de página para revisar la paleta. **Reset** restablece los valores del borrador. **Cancel** descarta los cambios. **Execute** guarda los ajustes y aplica el degradado.

**Pixels per strip** es un grosor entero de al menos un píxel. Aumentarlo reduce las líneas generadas y hace más visibles los escalones. **Acceleration** es un exponente positivo: 1 interpola linealmente; valores mayores prolongan los colores iniciales. Los valores guardados no positivos se sustituyen por 1. **Angle** se aplica a Rotated. Se pueden elegir los canales primario, secundario, borde y sombra; el alfa no cambia.

Entre negro y blanco, tres posiciones con aceleración 1 sitúan el centro cerca de RGB 128/128/128. La aceleración cambia el centro, pero conserva los extremos. La proporción se calcula antes de elevarla para evitar desbordamientos con exponentes grandes.

## Colores intermedios como puntos de referencia

**Inline color stops** funciona en Char Line y Char Selection. Usa etiquetas de color estáticas explícitas situadas antes o entre letras. Interpola los canales con al menos dos posiciones distintas y deja los demás intactos. Si coinciden varias etiquetas en una posición, prevalece la última. Se utilizan esos canales independientemente de las casillas de la paleta.

En `{\c&H000000&}AB{\c&HFFFFFF&}CD`, A y C son los puntos de referencia del color primario. Char Line reinicia el cálculo por línea; Char Selection usa posiciones acumuladas. Los colores dentro de transformaciones no se toman como referencias estáticas y se ignoran los escritos en comentarios ASS. Los resets se conservan, pero sus estilos no aportan colores implícitos: añade etiquetas explícitas si un reset debe marcar un límite.

## Geometría y perspectiva

Los modos espaciales admiten líneas sin clip, con un clip rectangular o con un clip vectorial de cuatro esquinas antes del texto visible. Se rechazan clips múltiples, intermedios, inversos o animados. Los clips curvos o con varios contornos deben convertirse antes a una geometría admitida.

Cuando el texto carece de clip, Gradient Row mide el área visible con SubInspector o la estima con las métricas de la fuente. El estilo, la alineación y los márgenes determinan la posición si faltan coordenadas explícitas. Los modos con giro y perspectiva proyectan las franjas sobre el plano del cartel.

Las franjas usan geometría preparada para un estado del cartel. Si cambia con movimiento o transformaciones, revisa toda la duración o conviértela primero por fotogramas con [Cliptomaniac](Cliptomaniac.md). Las medidas aproximadas no son contornos exactos; fuentes y renderizador afectan al resultado.

Los comentarios iniciales se conservan al insertar clips y colores. La sustitución de colores estáticos respeta las transformaciones anidadas. Los demás campos y tiempos se copian a cada fila generada.

## Channel Gradients

Selecciona **[Extra] Channel Gradients** y pulsa **Execute**. Los cuadros siguientes corresponden al color primario (`\c`), al secundario (`\2c`), al borde (`\3c`) y a la sombra (`\4c`). Desmarca **Skip \2c in multi** para incluir el secundario.

Elige la paleta, la dirección, el grosor y la aceleración de cada canal. **Next** acepta el canal, **Skip** conserva su color y **Execute** termina el último. Los canales cuyas franjas coinciden comparten líneas. Cuando las franjas se cruzan, las intersecciones forman celdas y pueden generar más líneas.

## Refit Gradient

Después de editar el texto de las copias, selecciona las franjas y ejecuta **[Extra] Refit Gradient**. Si seleccionas el grupo completo, Gradient Row reparte las franjas sobre el nuevo texto. Una selección parcial extiende las franjas elegidas y conserva su separación. En una cuadrícula multicanal, selecciona todo el grupo.

El ajuste requiere texto estático visible y **SubInspector**. Conserva intactos los clips que generó la macro. Si el degradado carece de datos geométricos, selecciona franjas vecinas que permitan determinar su dirección. Si resulta ambigua, vuelve a generar el degradado desde el original.

## Cut to shapes

Instala **ILL Library** (`ILL.ILL`) 1.8.2 o posterior para usar esta opción. Recorta los dibujos estáticos por los límites de cada franja. Antes de recortar, divide las líneas que tengan movimiento, transformaciones o karaoke. El suavizado de los bordes puede variar. Conserva las copias con clips si piensas reajustar el degradado.

## Salida y preferencias

No hay un límite fijo de franjas por fuente ni de líneas por operación. Se puede cancelar durante la generación y la inserción; un error o cancelación restaura el archivo. Para reducir memoria y tiempo, aumenta el grosor de franja cuando el resultado visual lo permita.

Consulta los nombres de los módulos y sus fuentes de instalación en [Dependencias](Dependencies.md).
