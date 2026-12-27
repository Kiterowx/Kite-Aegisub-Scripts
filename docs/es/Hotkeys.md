# Hotkeys 2.0.6

[English](../Hotkeys.md) | Español | [Índice](../../README.es.md#documentación)

Hotkeys permite consultar acciones, gestionar favoritos, migrar atajos y editar preferencias compartidas. Sus entradas predeterminadas son **: Kite Hotkeys :/Sync** y **: Kite Hotkeys :/Config**. La raíz guardada o un menú personalizado de DependencyControl pueden cambiar su ubicación. Hotkeys requiere `kite.UI` 2.0.6 o posterior.

## Sincronizar atajos existentes

Sync lee el JSON de atajos de Aegisub y la configuración de DependencyControl. Propone actualizar rutas por cambios conocidos de nombre, espacio de nombres o menú personalizado. Conserva cada contexto de teclado y sus teclas; para asignar teclas nuevas, usa las preferencias de Aegisub. Sync conserva la ruta cuando no puede identificar dónde empieza el comando.

Revisa las rutas actuales y las propuestas. Pulsa **Apply** para cambiar los atajos o **Close/Cancel** para dejarlos como están. Si varias rutas llevan al mismo comando, Sync combina las teclas sin duplicarlas. Si A pasa a B y B a C, las teclas de A solo pasan a B.

Si el archivo de atajos cambia durante la revisión, vuelve a ejecutar **Sync**. Antes de aplicar los cambios, Sync crea un respaldo con fecha y hora (`.bak-...`). El informe indica dónde encontrarlo. Si falla la copia, los atajos quedan intactos. Reinicia Aegisub si los nuevos atajos no se activan de inmediato.

La migración depende de los registros de DependencyControl y de las rutas reconocidas. Revisa los cambios de menú propuestos; los comandos ausentes de esos registros pueden necesitar reasignación manual. Sync no modifica la preferencia `customMenu` de DependencyControl.

## Rutas y favoritos

Config contiene las rutas del archivo de atajos y de DependencyControl, y las raíces del menú y de favoritos. Los valores iniciales usan las carpetas de usuario de Aegisub. **Registered** muestra acciones de los catálogos registrados por los scripts, las asignaciones existentes y los favoritos guardados. Un catálogo puede seguir presente después de retirar una macro o antes de volver a cargarla.

Elige **Source**, escribe **Favorite path** y pulsa **Add Favorite**. La ruta es relativa a la raíz de favoritos: `Timing/Join` crea un subgrupo. Si está vacía, se usa el nombre final de la acción. Reutilizar una ruta cambia su origen. Las rutas completas se normalizan para evitar raíces duplicadas, incluso cuando contienen varios niveles.

Para activar el favorito, recarga Automation. Si falta el script de origen, el favorito queda guardado y podrás usarlo cuando instales y cargues ese script.

**Remove Favorite** borra la asignación guardada; recarga para retirar una entrada ya registrada. **Save** guarda rutas y raíces. **Registered** y **Settings** regresan al formulario conservando los cambios pendientes. Cerrar descarta esos cambios, pero no revierte favoritos ya guardados por Add/Remove. Los fallos de escritura vuelven al borrador con un mensaje.

## Preferencias compartidas

**Settings** muestra los espacios de nombres y sus secciones. Selecciona una y pulsa Edit para cambiar sus valores JSON. Conserva claves y tipos: el JSON inválido o los cambios de estructura se rechazan sin perder el borrador. Save guarda la sección; Back vuelve sin guardarla. Puede ser necesario reabrir o recargar la macro propietaria para que lea los valores nuevos.

Hotkeys guarda los ajustes y los favoritos en `kite.settings.json`. Cuando Hotkeys está instalado, Hephaestus lee los favoritos del perfil de Aegisub y comparte su lista de comandos en `cache/kite.actions`. Cada herramienta de Hephaestus guarda sus preferencias en `Hephaestus/config`. Puedes usar los demás scripts sin instalar Hotkeys.
