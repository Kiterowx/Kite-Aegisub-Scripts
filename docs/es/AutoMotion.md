# Motion

[English](../AutoMotion.md) | Español | [Índice](../../README.es.md#documentación)

Motion sigue una región del vídeo y aplica su movimiento a las líneas seleccionadas. Comparte el módulo MotionEngine con [Moka Motion](MokaMotion.md). Moka importa datos de seguimiento y Motion los calcula a partir del vídeo. Forma parte de [Hephaestus](Hephaestus.md).

## Generar y aplicar

1. Guarda el ASS para que Motion pueda crear la biblioteca junto al proyecto y carga el vídeo correspondiente.
2. Selecciona las líneas del cartel. El intervalo debe abarcar entre 2 y 5000 fotogramas. Si es más largo, divídelo por escenas.
3. Abre **Hephaestus → Automata → Motion → Track and apply**.
4. Arrastra los cuatro puntos de las esquinas hasta los bordes de la superficie. También puedes pulsar **Pick four corners** y marcar las esquinas en orden alrededor de la superficie. Haz clic derecho para quitar el último punto o pulsa Escape para descartar el contorno nuevo.
5. Elige **Transform** para seguir la posición, la escala y la rotación, o **Corner pin** para seguir la perspectiva. Pulsa **Track**. La barra indica cuántos fotogramas se han procesado. **Stop** interrumpe el seguimiento y mantiene abierto el editor.
6. Arrastra el indicador de la línea de tiempo o pulsa **Next weak span** para revisar el resultado. La línea verde muestra el número de puntos de seguimiento. Las franjas ámbar indican que hay menos de diez puntos o que el error supera los 1,2 px. Las rojas señalan fotogramas sin medición. Motion puede interpolar hasta cinco fotogramas consecutivos entre dos mediciones.
7. Arrastra una esquina para corregir el contorno. Para desplazar las cuatro esquinas a la vez, elige **Move region** y arrastra dentro del contorno. **Drag sensitivity** regula ambos ajustes. Al 25 %, la región se desplaza la cuarta parte de la distancia habitual.
8. Al arrastrar una esquina o la región, el fotograma actual queda como referencia. **Set reference frame** también permite conservar el contorno tal como aparece. Pulsa **Track** para recalcular los fotogramas afectados. Si cambias el modo de seguimiento o la zona de exclusión, Motion vuelve a procesar todo el intervalo. Pulsa **Apply** para aplicar el resultado a las líneas seleccionadas.

Para excluir un objeto que tape la superficie, pulsa **Exclude region** y arrastra un rectángulo alrededor del objeto.

En **Hephaestus → Manage → Settings** puedes elegir el dispositivo de procesamiento. **Transform** ofrece estabilización de 0,25 o 0,5 px y también permite usar el seguimiento sin filtrar.

Motion guarda las líneas originales y las muestras de todo el intervalo seleccionado. Las etiquetas de perspectiva `\fax`, `\fay`, `\frx` y `\fry` conservan sus valores. La posición `\pos` y el origen `\org` siguen el movimiento calculado.

## Biblioteca del proyecto

Junto al ASS se crean `AutoMotion Library.index.json` y la carpeta `AutoMotion Library`. Consérvalos con el proyecto. El JSON de cada seguimiento contiene los datos de After Effects, la referencia y las líneas originales.

En **Project history** aparecen los seguimientos del ASS actual y los vinculados a sus líneas. Si guardas varios proyectos en una carpeta, revisa el nombre del archivo antes de restaurar. Motion impide borrar registros de otro proyecto y restaurar grupos que se solapan.

Para volver a aplicar un seguimiento, abre **Project history**, elige un registro y pulsa **Reapply**.

| Opción | Cómo se aplica |
| --- | --- |
| Original frames | Usa el intervalo de fotogramas original y comprueba la referencia al vídeo de origen. |
| Align to selection start | Alinea el inicio del seguimiento con el de la selección para usarlo en otro punto. |

Las líneas de destino deben quedar dentro del intervalo que cubren las muestras. Al reaplicar se usan los datos guardados.

## Restaurar

**Remove track from selection** recupera las líneas originales de un mismo seguimiento. Selecciona todos los fragmentos de cada línea que quieras restaurar.

**Delete and restore** restaura las líneas vinculadas al seguimiento en el proyecto y borra su JSON. Al restaurar se pierden las ediciones hechas en esas líneas después de aplicar el movimiento. Deshacer en Aegisub recupera las líneas que había antes de la restauración. Para recuperar el JSON borrado necesitas una copia del archivo.
