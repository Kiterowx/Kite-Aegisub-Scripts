# Dependencias

[English](../Dependencies.md) | Español

Instala la macro desde su entrada normal o el catálogo Kite y actualiza las bibliotecas requeridas con DependencyControl. Las dependencias de terceros se resuelven desde sus propios catálogos. [Instalación](../../README.es.md#instalación).

## Dependencias por script

La tabla incluye las dependencias declaradas directamente y las que llegan a través de los módulos Kite. Las bibliotecas de Aegisub pertenecen al entorno de Automation.

| Script | Módulos de terceros |
| --- | --- |
| [AddTexture](AddTexture.md) | **ZF main**, **aka.command**, **ASSFoundation**, **Yutils (tstools)** |
| [Allure](Allure.md) | **aka.command**, **dkjson** |
| [Chrono Suite](ChronoSuite.md) | **aka.command** |
| [Cliptomaniac](Cliptomaniac.md) | **ZF main**, **Line**, **aka.command**, **Perspective**, **Util**, **ASSFoundation**, **Yutils (tstools)** |
| [Gradient Row](GradientRow.md) | **SubInspector**, **Line**, **LineCollection**, **aka.command**, **ArchMath**, **Perspective**, **ASSFoundation**, **Yutils (tstools)**, **ILL Library** (solo para **Cut to shapes**) |
| [Hotkeys](Hotkeys.md) | **aka.command** |
| [Moka Motion](MokaMotion.md) | **ZF main**, **LineCollection**, **Tags**, **aka.command**, **ArchMath**, **Perspective**, **Util**, **ASSFoundation**, **Yutils (tstools)** |
| [Obake](Obake.md) | **Line**, **aka.command**, **ASSFoundation**, **Yutils (tstools)** |
| [Rhea Signs](RheaSigns.md) | **Line**, **LineCollection**, **aka.command**, **Perspective**, **Util**, **ASSFoundation**, **(Almost) Functional Suite**, **Yutils (tstools)** |
| [Selesub](Selesub.md) | **aka.command**, **ASS Parser** |
| [Kiri-Shot](KiriShot.md) | **LineCollection**, **aka.command**, **ASSFoundation**, **ASS Parser**, **Yutils (tstools)** |
| [Zheus Color](Zheus.md) | **aka.command** |
| [Hephaestus](Hephaestus.md) | **ZF main**, **LineCollection**, **Tags**, **aka.command**, **ArchMath**, **Perspective**, **Util**, **ASSFoundation**, **dkjson**, **Yutils (tstools)** |

Aegisub incluye `karaskel`, `utils`, `aegisub.*`, LPeg y MoonScript. Conserva el paquete completo de LuaJSON (`json`) para Timing y Gradient Row. DependencyControl incluye `l0.dkjson`. El alias `Yutils` apunta a `tstools.Yutils` cuando ningún otro cargador lo ha registrado. **ASSFoundation** usa **SubInspector**. Gradient Row lo necesita para **Refit Gradient**.

## Catálogos de terceros

En **DependencyControl → Install Script**, usa **Modules:** para las bibliotecas y **Automation Scripts:** para las macros. Añade los feeds necesarios desde **Manage Feeds**. Un módulo instalado se revisa desde las opciones de actualización.

| Nombre en Modules | Identificador | Catálogo |
| --- | --- | --- |
| **Yutils (tstools)** | `tstools.Yutils` | [TypesettingTools/Yutils](https://github.com/TypesettingTools/Yutils) · [feed](https://raw.githubusercontent.com/TypesettingTools/Yutils/master/DependencyControl.json) |
| **ZF main** | `ZF.main` | [zeref](https://github.com/TypesettingTools/zeref-Aegisub-Scripts) · [feed](https://raw.githubusercontent.com/TypesettingTools/zeref-Aegisub-Scripts/main/DependencyControl.json) |
| **ASSFoundation** | `l0.ASSFoundation` | [ASSFoundation](https://github.com/TypesettingTools/ASSFoundation) · [feed](https://raw.githubusercontent.com/TypesettingTools/ASSFoundation/master/DependencyControl.json) |
| **(Almost) Functional Suite** | `l0.Functional` | [Functional](https://github.com/TypesettingTools/Functional) · [feed](https://raw.githubusercontent.com/TypesettingTools/Functional/master/DependencyControl.json) |
| **Line** | `a-mo.Line` | [Aegisub-Motion](https://github.com/TypesettingTools/Aegisub-Motion) · [feed](https://raw.githubusercontent.com/TypesettingTools/Aegisub-Motion/DepCtrl/DependencyControl.json) |
| **LineCollection** | `a-mo.LineCollection` | [Aegisub-Motion](https://github.com/TypesettingTools/Aegisub-Motion) · [feed](https://raw.githubusercontent.com/TypesettingTools/Aegisub-Motion/DepCtrl/DependencyControl.json) |
| **Log** | `a-mo.Log` | [Aegisub-Motion](https://github.com/TypesettingTools/Aegisub-Motion) · [feed](https://raw.githubusercontent.com/TypesettingTools/Aegisub-Motion/DepCtrl/DependencyControl.json) |
| **Tags** | `a-mo.Tags` | [Aegisub-Motion](https://github.com/TypesettingTools/Aegisub-Motion) · [feed](https://raw.githubusercontent.com/TypesettingTools/Aegisub-Motion/DepCtrl/DependencyControl.json) |
| **ArchMath** | `arch.Math` | [arch1t3cht](https://github.com/TypesettingTools/arch1t3cht-Aegisub-Scripts) · [feed](https://raw.githubusercontent.com/TypesettingTools/arch1t3cht-Aegisub-Scripts/main/DependencyControl.json) |
| **Perspective** | `arch.Perspective` | [arch1t3cht](https://github.com/TypesettingTools/arch1t3cht-Aegisub-Scripts) · [feed](https://raw.githubusercontent.com/TypesettingTools/arch1t3cht-Aegisub-Scripts/main/DependencyControl.json) |
| **Util** | `arch.Util` | [arch1t3cht](https://github.com/TypesettingTools/arch1t3cht-Aegisub-Scripts) · [feed](https://raw.githubusercontent.com/TypesettingTools/arch1t3cht-Aegisub-Scripts/main/DependencyControl.json) |
| **SubInspector** | `SubInspector.Inspector` | [SubInspector](https://github.com/TypesettingTools/SubInspector) · [feed](https://raw.githubusercontent.com/TypesettingTools/SubInspector/master/DependencyControl.json) |
| **ILL Library** | `ILL.ILL` | [ILL](https://github.com/TypesettingTools/ILL-Aegisub-Scripts) · [feed](https://raw.githubusercontent.com/TypesettingTools/ILL-Aegisub-Scripts/main/DependencyControl.json) |
| **aka.command** | `aka.command` | [Akatsumekusa](https://github.com/Akatmks/Akatsumekusa-Aegisub-Scripts) · [feed](https://raw.githubusercontent.com/Akatmks/Akatsumekusa-Aegisub-Scripts/master/DependencyControl.json) |
| **ASS Parser** | `myaa.ASSParser` | [Myaamori](https://github.com/TypesettingTools/Myaamori-Aegisub-Scripts) · [feed](https://raw.githubusercontent.com/TypesettingTools/Myaamori-Aegisub-Scripts/master/DependencyControl.json) |
| **dkjson** | `l0.dkjson` | [DependencyControl](https://github.com/TypesettingTools/DependencyControl) · [feed](https://raw.githubusercontent.com/TypesettingTools/DependencyControl/publish/DependencyControl.json) |
| **polyclipping** | `zpolyclipping.polyclipping` | [zeref](https://github.com/TypesettingTools/zeref-Aegisub-Scripts) · [feed](https://raw.githubusercontent.com/TypesettingTools/zeref-Aegisub-Scripts/main/DependencyControl.json) |
| **zimg** | `zimg.main` | [zeref](https://github.com/TypesettingTools/zeref-Aegisub-Scripts) · [feed](https://raw.githubusercontent.com/TypesettingTools/zeref-Aegisub-Scripts/main/DependencyControl.json) |
| **Transform** | `a-mo.Transform` | [Aegisub-Motion](https://github.com/TypesettingTools/Aegisub-Motion) · [feed](https://raw.githubusercontent.com/TypesettingTools/Aegisub-Motion/DepCtrl/DependencyControl.json) |
| **petzkuLib** | `petzku.util` | [petzku](https://github.com/petzku/Aegisub-Scripts) · [feed](https://raw.githubusercontent.com/petzku/Aegisub-Scripts/refs/heads/master/DependencyControl.json) |
| **requireffi** | `requireffi.requireffi` | [ffi-experiments](https://github.com/TypesettingTools/ffi-experiments) · [feed](https://raw.githubusercontent.com/TypesettingTools/ffi-experiments/master/DependencyControl.json) |

<a id="modulos-incluidos"></a>

## Módulos incluidos

| Módulo | Versión | Función |
| --- | --- | --- |
| `kite.Core` | 2.1.0 | Primitivas, texto ASS y `Core.LineOps`. |
| `kite.UI` | 2.0.5 | Diálogos, acciones, atajos y `UI.Settings`. |
| `kite.PyBridge` | 2.0.5 | Procesos, archivos y `PyBridge.Media`. |
| `kite.AssContext` | 2.1.0 | Estado ASS, evaluación temporal y `AssContext.Color`. |
| `kite.ShapeOptimizer` | 2.0.2 | Optimización geométrica y `ShapeOptimizer.AssDrawing`. |
| `kite.EventOps` | 1.4.1 | Operaciones sobre eventos, limpieza y Final Data. |
| `kite.Timing` | 1.5.4 | Detección de voz, análisis de ondas, reconstrucción de subtítulos y traducción de la interfaz. |
| `kite.Automatons` | 2.2.1 | Gestiona la instalación, los ajustes y el diagnóstico de Hephaestus. Proporciona fotogramas de Aegisub a los editores y registra los comandos de Warp. |
| `kite.MotionEngine` | 3.9.3 | Motor común de Moka Motion y Motion de Hephaestus. |

## API compartida

Para usar estas funciones en un script Lua, importa el módulo correspondiente.

| Importación | Uso |
| --- | --- |
| `require("kite.Core").LineOps` | Copiar líneas con `cloneLine`, consultar estilos con `styleMap` o separar el texto visible en grafemas. |
| `require("kite.AssContext")` | Interpretar etiquetas ASS e intervalos de fotogramas. Rhea y Obake usan `tagNames` y `removeTags` para reconocer alias y tipos de clip. |
| `require("kite.AssContext").Color` | Interpretar colores ASS. Usa `normalizeStrict` para rechazar valores inválidos. |
| `require("kite.UI").Settings` | Leer y guardar las preferencias de cada macro por sección. |
| `require("kite.PyBridge").Media` | Convertir tiempos en fotogramas y viceversa con `frameFromMs` y `msFromFrame`. |
| `require("kite.ShapeOptimizer").AssDrawing` | Validar trazados ASS con `validatePath`. |

Moka Motion y Motion de Hephaestus usan `kite.MotionEngine`. Chrono Suite y Audio de Hephaestus usan `kite.Timing`. Conserva una copia de cada módulo compartido en el perfil activo.

## Hephaestus

La [guía de instalación en Windows](HephaestusInstall.md) describe el ejecutable de Hephaestus y sus componentes.
