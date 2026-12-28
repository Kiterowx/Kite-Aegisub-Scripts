# AddTexture en Rhea Signs

[English](../AddTexture.md) | Español | [Rhea Signs](RheaSigns.md#shapes)

AddTexture ajusta una textura vectorial al contorno visible de un texto o dibujo. Conserva la línea original y selecciona las líneas de la textura.

## Aplicar una textura

1. Copia un dibujo ASS, un clip rectangular o vectorial, o líneas `Dialogue:` o `Comment:` que contengan dibujos.
2. Selecciona una o más líneas sin comentar y con geometría estática. Abre **Rhea Signs**, elige **Shapes → AddTexture** y pulsa **Execute**. El acceso directo está en `: Kite Hotkeys :/Rhea Signs/Shapes/AddTexture`.
3. Revisa el contenido y ajusta las opciones. **Paste clipboard** vuelve a leer el portapapeles. Si editas una vista previa abreviada, Rhea usará solo el texto que quede en el cuadro. Déjala intacta para usar el dibujo completo.
4. Pulsa **Execute** y revisa el resultado. **Editar → Deshacer** retira las líneas insertadas.

Para añadir dos franjas horizontales a un cuadrado, selecciona la línea del dibujo y pega `m 0 0 l 40 0 40 10 0 10 m 0 20 l 40 20 40 30 0 30`. Puedes ajustar el borde o el desenfoque en **Extra tags**.

## Opciones

| Opción | Efecto |
| --- | --- |
| Preserve colors | Conserva los colores primarios de los dibujos pegados. Solo agrupa dibujos consecutivos del mismo color. Una secuencia de rojo, verde y rojo genera tres líneas en ese orden. Desactívala para usar el color primario del destino. |
| Cut to outline | Recorta los trazos por el contorno visible. Desactívala para conservar un `\clip` editable. |
| Copy alpha and fades | Copia el alfa inicial, los fundidos y las transformaciones de alfa del destino a toda la textura. |
| Extra tags | Escribe las etiquetas sin llaves. El valor inicial es `\bord0\shad0`. Omite las etiquetas de alineación, posición, movimiento, recorte, modo de dibujo, desplazamiento de línea base y restablecimiento de estilo. |
| Text tolerance | Simplifica el contorno de destino. Cuanto menor sea el valor, más detalle conserva. |
| Texture tolerance | Simplifica la textura y los bordes del recorte. Usa cero para conservar el máximo detalle. |
| Layer offset | Suma un entero no negativo a la capa de destino. El valor inicial es 1. |

Rhea escala la textura de manera uniforme y la centra sobre el destino. Si la línea tiene un solo `\clip` o `\iclip` estático, la textura respeta el área visible. Rhea omite los grupos que quedan por completo fuera del recorte y pide confirmación si estima que puede generar más de 20 000 líneas.

Usa trazados cerrados con `m`, `l` y `b`. Los dibujos pegados admiten escala, giro y un clip estático. Si el destino se mueve o cambia de forma durante la animación o dentro del texto, divídelo en líneas estáticas. Separa el texto de los dibujos y retira el karaoke, los cambios de estilo con `\r` y los desplazamientos con `\pbo`.

## Pasar de la macro independiente a Rhea

Instala o actualiza **Rhea Signs** con DependencyControl y recarga Automation. Desde la versión 3.1.0, Rhea migra los atajos y favoritos de AddTexture que reconoce. Si aún no has configurado una opción en Rhea, la macro toma el valor que guardaste en AddTexture.

Después de probar el comando, retira **AddTexture** desde **DependencyControl → Uninstall Script**. Si la instalaste a mano y no figura en la lista, cierra Aegisub y mueve `kite.AddTexture.moon` fuera de `autoload`. Reinicia Aegisub y revisa los atajos personalizados.
