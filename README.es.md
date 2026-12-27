# Kite Aegisub Scripts

[English](README.md) | Español

Desarrollo estas herramientas para trabajar con carteles, texto, timing y exportación en Aegisub. En este repositorio mantengo los scripts, sus módulos compartidos y las guías de uso. Puedes instalar cada macro por separado con sus dependencias.

## Scripts

| Script                                  | Versión | Función                                                                                                            |
| --------------------------------------- | ------- | ------------------------------------------------------------------------------------------------------------------ |
| [Allure](docs/es/Allure.md)             | 1.2.10   | Biblioteca de carteles, movimiento y animación.                                                                    |
| [Chrono Suite](docs/es/ChronoSuite.md)  | 1.8.5   | Revisión, utilidades de texto, Import Lines, Cleanup, Joinator y Final Data.                                       |
| [Cliptomaniac](docs/es/Cliptomaniac.md) | 0.5.1   | Editar clips, completar cuadriláteros y seguir el movimiento del texto.                                            |
| [Gradient Row](docs/es/GradientRow.md)  | 2.0.1   | Crea degradados por canal de color y ajusta las franjas al editar el texto.                                        |
| [Hotkeys](docs/es/Hotkeys.md)           | 2.0.6   | Atajos, favoritos y preferencias compartidas.                                                                      |
| [Kiri-Shot](docs/es/KiriShot.md)        | 1.0.2   | Capturas PNG, secuencias, máscaras y vídeo social.                                                                 |
| [Moka Motion](docs/es/MokaMotion.md)    | 3.8.4   | Aplicar el seguimiento de Mocha a la posición, escala, rotación y perspectiva de los subtítulos.                   |
| [Obake](docs/es/Obake.md)               | 0.5.1   | Edita etiquetas, crea transiciones y divide líneas animadas.                                                       |
| [Rhea Signs](docs/es/RheaSigns.md)      | 3.1.1   | Edita carteles, ajusta la perspectiva, crea máscaras y aplica [texturas](docs/es/AddTexture.md) a texto y dibujos. |
| [Selesub](docs/es/Selesub.md)           | 2.2.2   | Filtrar, seleccionar y asignar campos por grupos con Fields.                                                       |
| [Zheus Color](docs/es/Zheus.md)         | 1.0.2   | Paletas por actor, degradados y comparación de colores.                                                            |

### Hephaestus

Usa el [paquete independiente sin conexión](docs/es/HephaestusInstall.md) para instalar y actualizar las [siete herramientas de Hephaestus](docs/es/Hephaestus.md).

## Instalación

**ZIP universal**. Windows x64, Linux x64 y macOS arm64 usan los mismos scripts. Instala Aegisub de 64 bits con LuaJIT, compatibilidad con Lua 5.2 y MoonScript 0.3.0 o posterior. Cierra el editor y revisa tus cambios locales. Combina el contenido de `dependencies/automation/include` con `automation/include` del perfil y sigue la [instalación manual](#instalación-manual). Conserva la estructura de las bibliotecas nativas de las tres plataformas. La copia incluida de DependencyControl ofrece `json` mediante `l0.dkjson` y módulos de compatibilidad para el temporizador, el bloqueo y las descargas. Hephaestus incluye sus propios módulos y funciona sin DependencyControl. Conserva las bibliotecas de Automation que vienen con Aegisub. La instalación en línea desde el catálogo de GitHub es opcional para los demás scripts.

Para trabajar sin conexión, cambia solo `config.updates.mode` a `"off"` en `?user/config/l0.DependencyControl.json`. Si el archivo aún no existe, créalo con `{"config":{"updates":{"mode":"off"}}}`. Esta opción desactiva las instalaciones y actualizaciones de DependencyControl para todos los scripts del perfil.

Kiri-Shot y Moka Motion requieren un FFmpeg completo para algunas exportaciones.

### 1. Aegisub y DependencyControl

La distribución recomendada es [Aegisub de arch1t3cht — Migration Release 06](https://github.com/arch1t3cht/Aegisub/releases/tag/migration06-01), basada en [TypesettingTools/Aegisub](https://github.com/TypesettingTools/Aegisub). Rhea necesita acceso a los píxeles para analizar el vídeo. Hephaestus también puede leer fotogramas de un archivo local mediante FFmpeg. Conserva las carpetas y bibliotecas de Automation incluidas en Aegisub.

Si DependencyControl no aparece o falla después de instalar Aegisub Migration, puede repararse con la [versión 0.9.1](https://github.com/TypesettingTools/DependencyControl/releases/tag/v0.9.1):

1. Descargar **[DependencyControl-v0.9.1.zip](https://github.com/TypesettingTools/DependencyControl/releases/download/v0.9.1/DependencyControl-v0.9.1.zip)** desde los assets de la versión. Los enlaces **Source code** contienen el repositorio, no el paquete de instalación.
2. Cerrar Aegisub y extraer el contenido del paquete en `?user/automation`, fusionando sus carpetas `autoload` e `include` con las existentes. No debe quedar otro nivel `automation/automation`.
3. Abrir Aegisub y comprobar que esté disponible **DependencyControl → Install Script** dentro de Automation. Para recargar scripts también se puede usar **Automation → Rescan Autoload Dir**.

Usa el perfil seleccionado en Aegisub. `?user` representa ese perfil. Las versiones portátiles y las rutas personalizadas pueden usar otra carpeta.

| Sistema | Carpeta de Automation habitual |
| --- | --- |
| Windows | `%APPDATA%\Aegisub\automation` |
| Linux | `~/.aegisub/automation` |
| macOS | `~/Library/Application Support/Aegisub/automation` |

En Aegisub 3.4 o posterior, los paquetes de DependencyControl 0.9.1 para Windows y macOS incluyen DownloadManager, BadMutex y PreciseTimer. ZF instala **requireffi**. Consulta la [guía de instalación de DependencyControl](https://github.com/TypesettingTools/DependencyControl/blob/v0.9.1/README.md).

### 2. Bibliotecas del entorno

Comprueba estos componentes antes de instalar los módulos de terceros de la sección siguiente.

| Componente                                                                                                 | Dónde se obtiene y cuándo se necesita                                                                                                                                                                                                                                                                                                                                                                                                                             |
| ---------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `karaskel.lua`, `utils.lua`, `aegisub.re`, `aegisub.unicode`, `aegisub.clipboard` y cargador de MoonScript | Forman parte del entorno de Automation de Aegisub. Se conservan los archivos de su distribución; no se buscan como módulos de este catálogo.                                                                                                                                                                                                                                                                                                                      |
| [Yutils (tstools)](https://github.com/TypesettingTools/Yutils)                                             | Se instala como **Yutils (tstools)** (`tstools.Yutils`) desde DependencyControl. Lo requieren las macros de geometría y las bibliotecas que usan Yutils. Los scripts conservan compatibilidad con `require("Yutils")`. Requiere LuaJIT; libpng solo se necesita para su lector de PNG.                                                                                                                                                                            |
| [LuaJSON](https://github.com/harningt/luajson) (`json`)                                                    | El ZIP ya resuelve el nombre `json` mediante `l0.dkjson`. En instalaciones manuales sin ese alias puedes usar LuaJSON. Copia `json.lua` y el directorio `json` completo de [lua](https://github.com/harningt/luajson/tree/master/lua) a `automation/include`. LuaJSON requiere LPeg. |
| Fuentes tipográficas                                                                                       | Deben estar disponibles tanto para Aegisub como para el renderizador usado al exportar.                                                                                                                                                                                                                                                                                                                                                                           |
| VSFilterMod                                                                                                | Los degradados de cuatro esquinas de Zheus requieren un renderizador compatible con esas extensiones. Instalar un módulo Lua no añade ese soporte a libass.                                                                                                                                                                                                                                                                                                       |

### 3. Módulos de terceros desde DependencyControl

En **DependencyControl → Install Script** se elige el desplegable **Modules:**. **Automation Scripts:** es otro selector y contiene macros, no las bibliotecas de esta tabla. El nombre suele ir seguido de la versión y, si procede, del canal.

Se instala **aka.command** como dependencia común de los módulos Kite. Después se añaden los módulos de los scripts elegidos según la [tabla por script](docs/es/Dependencies.md#dependencias-por-script). DependencyControl incluye **dkjson**. Allure lo declara expresamente. Instala solo las bibliotecas que necesita cada macro.

| Nombre en **Modules**         | Identificador en el código   | Catálogo de origen                                                                                                                                                                               |
| ----------------------------- | ---------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Yutils (tstools)**          | `tstools.Yutils`             | [TypesettingTools/Yutils](https://github.com/TypesettingTools/Yutils) · [feed](https://raw.githubusercontent.com/TypesettingTools/Yutils/master/DependencyControl.json)                          |
| **ZF main**                   | `ZF.main`                    | [zeref](https://github.com/TypesettingTools/zeref-Aegisub-Scripts) · [feed](https://raw.githubusercontent.com/TypesettingTools/zeref-Aegisub-Scripts/main/DependencyControl.json)                |
| **ASSFoundation**             | `l0.ASSFoundation`           | [ASSFoundation](https://github.com/TypesettingTools/ASSFoundation) · [feed](https://raw.githubusercontent.com/TypesettingTools/ASSFoundation/master/DependencyControl.json)                      |
| **(Almost) Functional Suite** | `l0.Functional`              | [Functional](https://github.com/TypesettingTools/Functional) · [feed](https://raw.githubusercontent.com/TypesettingTools/Functional/master/DependencyControl.json)                               |
| **Line**                      | `a-mo.Line`                  | [Aegisub-Motion](https://github.com/TypesettingTools/Aegisub-Motion) · [feed](https://raw.githubusercontent.com/TypesettingTools/Aegisub-Motion/DepCtrl/DependencyControl.json)                  |
| **LineCollection**            | `a-mo.LineCollection`        | [Aegisub-Motion](https://github.com/TypesettingTools/Aegisub-Motion) · [feed](https://raw.githubusercontent.com/TypesettingTools/Aegisub-Motion/DepCtrl/DependencyControl.json)                  |
| **Log**                       | `a-mo.Log`                   | [Aegisub-Motion](https://github.com/TypesettingTools/Aegisub-Motion) · [feed](https://raw.githubusercontent.com/TypesettingTools/Aegisub-Motion/DepCtrl/DependencyControl.json)                  |
| **Tags**                      | `a-mo.Tags`                  | [Aegisub-Motion](https://github.com/TypesettingTools/Aegisub-Motion) · [feed](https://raw.githubusercontent.com/TypesettingTools/Aegisub-Motion/DepCtrl/DependencyControl.json)                  |
| **ArchMath**                  | `arch.Math`                  | [arch1t3cht](https://github.com/TypesettingTools/arch1t3cht-Aegisub-Scripts) · [feed](https://raw.githubusercontent.com/TypesettingTools/arch1t3cht-Aegisub-Scripts/main/DependencyControl.json) |
| **Perspective**               | `arch.Perspective`           | [arch1t3cht](https://github.com/TypesettingTools/arch1t3cht-Aegisub-Scripts) · [feed](https://raw.githubusercontent.com/TypesettingTools/arch1t3cht-Aegisub-Scripts/main/DependencyControl.json) |
| **Util**                      | `arch.Util`                  | [arch1t3cht](https://github.com/TypesettingTools/arch1t3cht-Aegisub-Scripts) · [feed](https://raw.githubusercontent.com/TypesettingTools/arch1t3cht-Aegisub-Scripts/main/DependencyControl.json) |
| **SubInspector**              | `SubInspector.Inspector`     | [SubInspector](https://github.com/TypesettingTools/SubInspector) · [feed](https://raw.githubusercontent.com/TypesettingTools/SubInspector/master/DependencyControl.json)                         |
| **ILL Library**               | `ILL.ILL`                    | [ILL](https://github.com/TypesettingTools/ILL-Aegisub-Scripts) · [feed](https://raw.githubusercontent.com/TypesettingTools/ILL-Aegisub-Scripts/main/DependencyControl.json)                      |
| **aka.command**               | `aka.command`                | [Akatsumekusa](https://github.com/Akatmks/Akatsumekusa-Aegisub-Scripts) · [feed](https://raw.githubusercontent.com/Akatmks/Akatsumekusa-Aegisub-Scripts/master/DependencyControl.json)           |
| **ASS Parser**                | `myaa.ASSParser`             | [Myaamori](https://github.com/TypesettingTools/Myaamori-Aegisub-Scripts) · [feed](https://raw.githubusercontent.com/TypesettingTools/Myaamori-Aegisub-Scripts/master/DependencyControl.json)     |
| **dkjson**                    | `l0.dkjson`                  | [DependencyControl](https://github.com/TypesettingTools/DependencyControl) · [feed](https://raw.githubusercontent.com/TypesettingTools/DependencyControl/publish/DependencyControl.json)         |
| **polyclipping**              | `zpolyclipping.polyclipping` | [zeref](https://github.com/TypesettingTools/zeref-Aegisub-Scripts) · [feed](https://raw.githubusercontent.com/TypesettingTools/zeref-Aegisub-Scripts/main/DependencyControl.json)                |
| **zimg**                      | `zimg.main`                  | [zeref](https://github.com/TypesettingTools/zeref-Aegisub-Scripts) · [feed](https://raw.githubusercontent.com/TypesettingTools/zeref-Aegisub-Scripts/main/DependencyControl.json)                |
| **Transform**                 | `a-mo.Transform`             | [Aegisub-Motion](https://github.com/TypesettingTools/Aegisub-Motion) · [feed](https://raw.githubusercontent.com/TypesettingTools/Aegisub-Motion/DepCtrl/DependencyControl.json)                  |
| **petzkuLib**                 | `petzku.util`                | [petzku](https://github.com/petzku/Aegisub-Scripts) · [feed](https://raw.githubusercontent.com/petzku/Aegisub-Scripts/refs/heads/master/DependencyControl.json)                                  |
| **requireffi**                | `requireffi.requireffi`      | [ffi-experiments](https://github.com/TypesettingTools/ffi-experiments) · [feed](https://raw.githubusercontent.com/TypesettingTools/ffi-experiments/master/DependencyControl.json)                |

Por ejemplo, `l0.Functional` se busca como **(Almost) Functional Suite** y `myaa.ASSParser` como **ASS Parser**.

Si falta un catálogo, su enlace **feed** se añade desde **Manage Feeds**. Se revisan los avisos de confianza y se actualiza la lista. Un módulo ya instalado puede no aparecer en el selector de instalación: se comprueba en las opciones de actualización de DependencyControl. Las dependencias que requieran esas bibliotecas se resuelven desde sus propios feeds; no es necesario instalar la macro Aegisub-Motion para obtener **LineCollection**, por ejemplo.

DependencyControl instala **petzkuLib** con **aka.command**, **polyclipping**, **zimg** y **requireffi** con **ZF main**, y **Transform** con **Line**. **ASSFoundation** requiere **SubInspector**. Gradient Row lo usa para reajustar degradados. Para **Cut to shapes**, instala **ILL Library** 1.8.2 o posterior.

### 4. Instalar los scripts

En **DependencyControl → Manage Feeds**, añade el catálogo de Kite si aún no aparece.

```text
https://raw.githubusercontent.com/Kiterowx/Kite-Aegisub-Scripts/main/DependencyControl.json
```

Abre **DependencyControl → Install Script** y elige la macro en **Automation Scripts:**. Para actualizar una macro instalada, usa **Update Script**. Reinicia Aegisub o selecciona **Automation → Rescan Autoload Dir** para cargar los cambios.

#### Instalación manual

Localiza la carpeta `automation` en el repositorio o el ZIP universal.

```text
automation/
├── autoload/           11 scripts (.lua y .moon)
└── include/
    └── kite/          módulos compartidos
```

Copia el contenido de `automation` en `?user/automation` y combina las carpetas. También puedes copiarlas por separado.

| Origen en el repositorio   | Destino en Aegisub                           |
| -------------------------- | -------------------------------------------- |
| `automation/autoload/`     | `?user/automation/autoload/`     |
| `automation/include/kite/` | `?user/automation/include/kite/` |

Para una instalación parcial, copia solo las macros que necesites en `autoload` y conserva la carpeta `include/kite` completa. Copia los archivos `.moon` tal como están.

### 5. Programas externos y Hephaestus

| Programa         | Uso                                                                                                                                                                              |
| ---------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| FFmpeg y FFprobe | Procesamiento de medios en Hephaestus y exportaciones de Moka Motion y Kiri-Shot. FFprobe lee pistas y metadatos. El render ASS necesita libass y la exportación H.264, libx264. |
| x264             | Alternativa opcional en **Moka Motion → Create Video Clip**.                                                                                                                     |

Elige el [paquete de Hephaestus sin conexión](docs/es/HephaestusInstall.md) de tu plataforma. Cierra Aegisub y selecciona el mismo perfil. El paquete incluye la macro y sus módulos.

Selecciona FFmpeg en los ajustes de Moka Motion y Kiri-Shot o añádelo al `PATH` del editor. Finder puede iniciar aplicaciones con un `PATH` reducido. Para exportar vídeo H.264 subtitulado usa FFmpeg con libass y libx264. Las herramientas de medios de Hephaestus cubren las operaciones propias de esa aplicación. Windows usa CreateProcessW para exportar. Linux y macOS inician los programas con argumentos separados mediante POSIX.

### Actualizar scripts y módulos

Actualiza cada macro junto con sus [módulos](docs/es/Dependencies.md#modulos-incluidos). Mantén una sola copia de cada archivo en `automation/include/kite` y guarda los respaldos fuera de Automation.

Si usas **AddTexture**, instala o actualiza **Rhea Signs** y recarga Automation. Abre [Shapes → AddTexture](docs/es/AddTexture.md). Una vez que compruebes que funciona, retira la macro independiente con **DependencyControl → Uninstall Script**. Si la copiaste a mano y no figura en la lista, mueve `kite.AddTexture.moon` fuera de `autoload` con Aegisub cerrado.

Para actualizar **Hephaestus**, abre el [paquete completo de tu plataforma](docs/es/HephaestusInstall.md) y selecciona el mismo destino. La versión 2.4.0 conserva los módulos privados en `Hephaestus` y funciona con o sin DependencyControl. El paquete de Hephaestus incluye la macro de inicio y las siete herramientas.

## Consultar dependencias en el código

Los `.lua` y `.moon` se pueden abrir con un editor de texto. Cerca del inicio suele estar el bloque `DependencyControl`, con los nombres de módulo y sus versiones mínimas. También se pueden buscar `require`, `requireModules` e `include`. Por ejemplo, `a-mo.LineCollection` se instala como **LineCollection**, aunque el identificador y el nombre del archivo sean distintos.

En [DependencyControl.json](DependencyControl.json), cada script declara `requiredModules`. Cuando aparece un módulo `kite.*`, se sigue su entrada en `modules` para consultar sus dependencias. Las bibliotecas de terceros también pueden requerir otros módulos.

## Problemas de instalación

| Síntoma                                                         | Qué revisar                                                                                                                                                                                           |
| --------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| DependencyControl no aparece                                    | Usar el ZIP de la versión, comprobar la ruta de usuario y los errores de carga en Automation. Comprobar si sobra algún nivel de carpetas o hay otra copia de Toolbox en autoload.                     |
| **Bad DependencyControl record**                                | Instalar el paquete completo 0.9.1 y volver a cargar. Si el mensaje identifica un módulo instalado a mano, comprobar su número de versión.                                                            |
| `module '…' not found` o una macro no aparece                   | Buscar el identificador en la tabla, instalar el módulo correspondiente y revisar `include/kite`. Para `Yutils` o bibliotecas incluidas con Aegisub, revisar su instalación por separado.             |
| Un módulo no sale en **Modules:**                               | Comprobar si ya está instalado, si su feed está añadido y habilitado, y si hay un aviso de confianza o un fallo de red. Revisar también que se esté usando **Modules:** y no **Automation Scripts:**. |
| Error HTTP, TLS o al descargar                                  | Revisar conexión, proxy, antivirus y acceso al feed indicado por el error. El registro de DependencyControl está en la carpeta `log` del perfil de Aegisub.                                           |
| Error de DLL, FFI o carga de una biblioteca nativa              | Comprobar la compatibilidad del módulo con la versión y arquitectura de Aegisub. Reinstalar el paquete completo adecuado; cambiar de nombre una DLL no resuelve esa incompatibilidad.                 |
| Función inexistente en `kite.UI` u otro módulo Kite             | Actualizar también los módulos de `include/kite`; copiar solo la macro puede mezclar versiones incompatibles.                                                                                         |
| Entradas duplicadas en Automation                               | Buscar copias de la misma macro en las rutas de autoload configuradas. Conservar una sola copia activa.                                                                                               |
| Hephaestus funciona en la terminal, pero falla en Aegisub | Comprobar la carpeta de instalación en **Hephaestus → Manage → Settings**, ejecutar **Manage → Check** y conservar el diagnóstico.                                                                    |
| No se encuentra FFmpeg o FFprobe                                | En Hephaestus, volver a ejecutar el instalador y seleccionar la herramienta afectada. En Moka Motion o Kiri-Shot, revisar la ruta configurada para FFmpeg.                                            |

## Inicio, memoria y caché

Cada macro de `autoload` se carga al iniciar o volver a escanear Automation. Aegisub crea un entorno Lua por script, de modo que las bibliotecas usadas por varias macros pueden cargarse en varios entornos. El tiempo y la memoria dependen del conjunto instalado y del equipo; no hay un coste fijo por archivo.

Para reducir la carga, se mantienen en `autoload` solo las macros necesarias. Las demás pueden guardarse fuera de todas las rutas de autoload configuradas. Se conservan los módulos que necesiten las macros activas.

DependencyControl guarda los catálogos descargados en `?user/cache/l0.DependencyControl/feeds` con la configuración predeterminada. Esa caché evita repetir descargas; borrarla en cada inicio puede provocar más trabajo de red. La primera consulta de feeds, una actualización o una conexión lenta pueden añadir espera. Esta caché es distinta de la de audio/vídeo de Aegisub y de los modelos instalados de Mask.

La política de actualización se guarda en `?user/config/l0.DependencyControl.json`. En `updates.mode`, `auto-update` permite comprobaciones automáticas; `dependency-resolution` instala lo requerido sin las comprobaciones periódicas; `user-requested` limita la actividad a las acciones solicitadas en el Toolbox. Este último modo exige instalar manualmente las dependencias que falten. `off` también impide instalaciones. Los valores y sus efectos se describen en la [documentación de DependencyControl](https://github.com/TypesettingTools/DependencyControl/blob/v0.9.1/README.md#configuration).

## Soporte

El [Discord de soporte](https://discord.gg/Egq8us4xZC) recibe consultas sobre los scripts. Para revisar un fallo se necesitan el nombre y versión de la macro, la versión de Aegisub, el mensaje completo y los pasos que lo producen.

## Enlaces

- [Sitio del catálogo](https://kiterowx.github.io/Kite-Aegisub-Scripts-Guide/)
- [Chrono Generators](https://github.com/Kiterowx/Chrono-Generators-Scripts)
- [Arquitectura del Timing](https://kiterowx.github.io/Arquitectura-del-Timing/)

## Documentación

Las guías de cada script están enlazadas en el [catálogo de scripts](#scripts). La [guía de dependencias](docs/es/Dependencies.md) detalla los módulos necesarios para cada uno.

## Licencia

MIT. Véase [LICENSE](LICENSE).
