# Kite Aegisub Scripts

[English](README.md) | Español

Desarrollo estas herramientas para trabajar con carteles, texto, timing y exportación en Aegisub. En este repositorio mantengo los scripts, sus módulos compartidos y las guías de uso. Puedes instalar cada macro por separado con sus dependencias.

## Scripts

| Script                                  | Versión | Función                                                                                                            |
| --------------------------------------- | ------- | ------------------------------------------------------------------------------------------------------------------ |
| [Allure](docs/es/Allure.md)             | 1.2.9   | Biblioteca de carteles, movimiento y animación.                                                                    |
| [Chrono Suite](docs/es/ChronoSuite.md)  | 1.8.3   | Revisión, utilidades de texto, Import Lines, Cleanup, Joinator y Final Data.                                       |
| [Cliptomaniac](docs/es/Cliptomaniac.md) | 0.5.0   | Editar clips, completar cuadriláteros y seguir el movimiento del texto.                                            |
| [Gradient Row](docs/es/GradientRow.md)  | 2.0.0   | Crea degradados por canal de color y ajusta las franjas al editar el texto.                                        |
| [Hephaestus](docs/es/Hephaestus.md)     | 2.2.1   | Dibujo, máscaras, seguimiento, perspectiva, ajuste de tiempos, desenfoque y muxing en Matroska.                    |
| [Hotkeys](docs/es/Hotkeys.md)           | 2.0.5   | Atajos, favoritos y preferencias compartidas.                                                                      |
| [Kiri-Shot](docs/es/KiriShot.md)        | 1.0.1   | Capturas PNG, secuencias, máscaras y vídeo social.                                                                 |
| [Moka Motion](docs/es/MokaMotion.md)    | 3.8.3   | Aplicar el seguimiento de Mocha a la posición, escala, rotación y perspectiva de los subtítulos.                   |
| [Obake](docs/es/Obake.md)               | 0.5.0   | Edita etiquetas, crea transiciones y divide líneas animadas.                                                       |
| [Rhea Signs](docs/es/RheaSigns.md)      | 3.1.0   | Edita carteles, ajusta la perspectiva, crea máscaras y aplica [texturas](docs/es/AddTexture.md) a texto y dibujos. |
| [Selesub](docs/es/Selesub.md)           | 2.2.1   | Filtrar, seleccionar y asignar campos por grupos con Fields.                                                       |
| [Zheus Color](docs/es/Zheus.md)         | 1.0.1   | Paletas por actor, degradados y comparación de colores.                                                            |

### Hephaestus

Consulta las [siete herramientas de Hephaestus](docs/es/Hephaestus.md) y [cómo instalarlas en Windows](docs/es/HephaestusInstall.md).

## Instalación

Instala Aegisub y DependencyControl y revisa las [dependencias de cada script](docs/es/Dependencies.md#dependencias-por-script). Puedes instalar las macros desde el catálogo de Kite o copiar los archivos en tu perfil de Aegisub.

### 1. Aegisub y DependencyControl

La distribución recomendada es [Aegisub de arch1t3cht — Migration Release 04](https://github.com/arch1t3cht/Aegisub/releases/tag/migration04-01), basada en [TypesettingTools/Aegisub](https://github.com/TypesettingTools/Aegisub). Hephaestus y las funciones de Rhea que analizan el video necesitan acceso a los píxeles de cada fotograma. Conserva las carpetas y bibliotecas de Automation incluidas en Aegisub.

Si DependencyControl no aparece o falla después de instalar Aegisub Migration, puede repararse con la [versión 0.9.1](https://github.com/TypesettingTools/DependencyControl/releases/tag/v0.9.1):

1. Descargar **[DependencyControl-v0.9.1.zip](https://github.com/TypesettingTools/DependencyControl/releases/download/v0.9.1/DependencyControl-v0.9.1.zip)** desde los assets de la versión. Los enlaces **Source code** contienen el repositorio, no el paquete de instalación.
2. Cerrar Aegisub y extraer el contenido del paquete en `%APPDATA%\Aegisub\automation`, fusionando sus carpetas `autoload` e `include` con las existentes. No debe quedar otro nivel `automation\automation`.
3. Abrir Aegisub y comprobar que esté disponible **DependencyControl → Install Script** dentro de Automation. Para recargar scripts también se puede usar **Automation → Rescan Autoload Dir**.

Se utiliza la carpeta del perfil de usuario, no la de `Program Files`, donde las actualizaciones pueden fallar por permisos. Una instalación portátil debe usar sus rutas de Automation configuradas. En Linux la ruta habitual es `~/.aegisub/automation`; en macOS, `~/Library/Application Support/Aegisub/automation`.

En Aegisub 3.4 o posterior, los paquetes de DependencyControl 0.9.1 para Windows y macOS incluyen DownloadManager, BadMutex y PreciseTimer. ZF instala **requireffi**. Consulta la [guía de instalación de DependencyControl](https://github.com/TypesettingTools/DependencyControl/blob/v0.9.1/README.md).

### 2. Bibliotecas del entorno

Comprueba estos componentes antes de instalar los módulos de terceros de la sección siguiente.

| Componente                                                                                                 | Dónde se obtiene y cuándo se necesita                                                                                                                                                                                                                                                                                                                                                                                                                             |
| ---------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `karaskel.lua`, `utils.lua`, `aegisub.re`, `aegisub.unicode`, `aegisub.clipboard` y cargador de MoonScript | Forman parte del entorno de Automation de Aegisub. Se conservan los archivos de su distribución; no se buscan como módulos de este catálogo.                                                                                                                                                                                                                                                                                                                      |
| [Yutils (tstools)](https://github.com/TypesettingTools/Yutils)                                             | Se instala como **Yutils (tstools)** (`tstools.Yutils`) desde DependencyControl. Lo requieren las macros de geometría y las bibliotecas que usan Yutils. Los scripts conservan compatibilidad con `require("Yutils")`. Requiere LuaJIT; libpng solo se necesita para su lector de PNG.                                                                                                                                                                            |
| [LuaJSON](https://github.com/harningt/luajson) (`json`)                                                    | El módulo **Line** de Aegisub-Motion, Gradient Row y Smart Split de Chrono usan LuaJSON. Timing de Hephaestus lo usa para leer formas de onda. Si falta, se copian `json.lua` y la carpeta `json` del directorio [lua del proyecto](https://github.com/harningt/luajson/tree/master/lua) a `automation/include`. Necesita LPeg (`lpeg`), incluido en el entorno Lua de las distribuciones recomendadas. Conserva la carpeta `json` completa. dkjson usa otra API. |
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

Descarga el [repositorio](https://github.com/Kiterowx/Kite-Aegisub-Scripts) y localiza la carpeta `automation`.

```text
automation/
├── autoload/           12 scripts (.lua y .moon)
└── include/
    └── kite/          módulos compartidos
```

Copia el contenido de `automation` en `%APPDATA%\Aegisub\automation` y combina las carpetas. También puedes copiarlas por separado.

| Origen en el repositorio   | Destino en Aegisub                           |
| -------------------------- | -------------------------------------------- |
| `automation/autoload/`     | `%APPDATA%\Aegisub\automation\autoload\`     |
| `automation/include/kite/` | `%APPDATA%\Aegisub\automation\include\kite\` |

Para una instalación parcial, copia solo las macros que necesites en `autoload` y conserva la carpeta `include/kite` completa. Copia los archivos `.moon` tal como están.

### 5. Programas externos y Hephaestus

| Programa         | Uso                                                                                                                                                                              |
| ---------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| FFmpeg y FFprobe | Procesamiento de medios en Hephaestus y exportaciones de Moka Motion y Kiri-Shot. FFprobe lee pistas y metadatos. El render ASS necesita libass y la exportación H.264, libx264. |
| x264             | Alternativa opcional en **Moka Motion → Create Video Clip**.                                                                                                                     |

Descarga `hephaestus.exe` desde la [página de versiones de Hephaestus](https://github.com/Kiterowx/Hephaestus/releases). Elige la versión que corresponda a la macro. Cierra Aegisub, ejecuta el instalador y selecciona las herramientas y el perfil. El paquete incluye la macro Lua y sus módulos.

Moka Motion y Kiri-Shot permiten elegir FFmpeg en sus ajustes. También puedes añadirlo a `PATH`; reinicia Aegisub después de cambiar esa variable. En Windows se necesita PowerShell para supervisar los procesos externos. Drawing de Hephaestus puede convertir imágenes sin FFmpeg.

### Actualizar scripts y módulos

Actualiza cada macro junto con sus [módulos](docs/es/Dependencies.md#modulos-incluidos). Kite y Hephaestus comparten ocho módulos en `include/kite`. Conserva una sola copia de cada archivo en el perfil activo y guarda los respaldos fuera de las carpetas de Automation.

Si usas **AddTexture**, instala o actualiza **Rhea Signs** y recarga Automation. Abre [Shapes → AddTexture](docs/es/AddTexture.md). Una vez que compruebes que funciona, retira la macro independiente con **DependencyControl → Uninstall Script**. Si la copiaste a mano y no figura en la lista, mueve `kite.AddTexture.moon` fuera de `autoload` con Aegisub cerrado.

Para actualizar **Hephaestus**, usa el [instalador de Windows](docs/es/HephaestusInstall.md) en el mismo perfil. El ejecutable, la macro y `kite.Automatons` deben coincidir en la versión 2.2.1. DependencyControl distribuye los archivos Lua. El instalador también actualiza el motor y sus componentes.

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
| `hephaestus.exe` funciona en la terminal, pero falla en Aegisub | Comprobar la carpeta de instalación en **Hephaestus → Manage → Settings**, ejecutar **Manage → Check** y conservar el diagnóstico.                                                                    |
| No se encuentra FFmpeg o FFprobe                                | En Hephaestus, volver a ejecutar el instalador y seleccionar la herramienta afectada. En Moka Motion o Kiri-Shot, revisar la ruta configurada para FFmpeg.                                            |

## Inicio, memoria y caché

Cada macro de `autoload` se carga al iniciar o volver a escanear Automation. Aegisub crea un entorno Lua por script, de modo que las bibliotecas usadas por varias macros pueden cargarse en varios entornos. El tiempo y la memoria dependen del conjunto instalado y del equipo; no hay un coste fijo por archivo.

Para reducir la carga, se mantienen en `autoload` solo las macros necesarias. Las demás pueden guardarse fuera de todas las rutas de autoload configuradas. Se conservan los módulos que necesiten las macros activas.

DependencyControl guarda los catálogos descargados en `%APPDATA%\Aegisub\cache\l0.DependencyControl\feeds` con la configuración predeterminada. Esa caché evita repetir descargas; borrarla en cada inicio puede provocar más trabajo de red. La primera consulta de feeds, una actualización o una conexión lenta pueden añadir espera. Esta caché es distinta de la de audio/vídeo de Aegisub y de los modelos instalados de Mask.

La política de actualización se guarda en `%APPDATA%\Aegisub\config\l0.DependencyControl.json`. En `updates.mode`, `auto-update` permite comprobaciones automáticas; `dependency-resolution` instala lo requerido sin las comprobaciones periódicas; `user-requested` limita la actividad a las acciones solicitadas en el Toolbox. Este último modo exige instalar manualmente las dependencias que falten. `off` también impide instalaciones. Los valores y sus efectos se describen en la [documentación de DependencyControl](https://github.com/TypesettingTools/DependencyControl/blob/v0.9.1/README.md#configuration).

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
