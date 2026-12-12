# Dependencies

English | [Español](es/Dependencies.md)

Install a macro through its normal entry or the Kite catalog and update its required libraries with DependencyControl. Third-party dependencies resolve from their own feeds. See [installation](../README.md#installation).

## Dependencies by script

This table includes direct declarations and dependencies inherited through Kite modules. Aegisub libraries belong to the Automation environment.

| Script | Third-party modules |
| --- | --- |
| [AddTexture](AddTexture.md) | **ZF main**, **aka.command**, **ASSFoundation**, **Yutils (tstools)** |
| [Allure](Allure.md) | **aka.command**, **dkjson** |
| [Chrono Suite](ChronoSuite.md) | **aka.command** |
| [Cliptomaniac](Cliptomaniac.md) | **ZF main**, **Line**, **aka.command**, **Perspective**, **Util**, **ASSFoundation**, **Yutils (tstools)** |
| [Gradient Row](GradientRow.md) | **SubInspector**, **Line**, **LineCollection**, **aka.command**, **ArchMath**, **Perspective**, **ASSFoundation**, **Yutils (tstools)**, **ILL Library** (only for **Cut to shapes**) |
| [Hotkeys](Hotkeys.md) | **aka.command** |
| [Moka Motion](MokaMotion.md) | **ZF main**, **LineCollection**, **Tags**, **aka.command**, **ArchMath**, **Perspective**, **Util**, **ASSFoundation**, **Yutils (tstools)** |
| [Obake](Obake.md) | **Line**, **aka.command**, **ASSFoundation**, **Yutils (tstools)** |
| [Rhea Signs](RheaSigns.md) | **Line**, **LineCollection**, **aka.command**, **Perspective**, **Util**, **ASSFoundation**, **(Almost) Functional Suite**, **Yutils (tstools)** |
| [Selesub](Selesub.md) | **aka.command**, **ASS Parser** |
| [Kiri-Shot](KiriShot.md) | **LineCollection**, **aka.command**, **ASSFoundation**, **ASS Parser**, **Yutils (tstools)** |
| [Zheus Color](Zheus.md) | **aka.command** |
| [Hephaestus](Hephaestus.md) | **ZF main**, **LineCollection**, **Tags**, **aka.command**, **ArchMath**, **Perspective**, **Util**, **ASSFoundation**, **dkjson**, **Yutils (tstools)** |

Aegisub supplies `karaskel`, `utils`, `aegisub.*`, LPeg and MoonScript. Keep the full LuaJSON (`json`) package for Timing and Gradient Row. DependencyControl includes `l0.dkjson`. The `Yutils` alias points to `tstools.Yutils` when no other loader has registered it. **ASSFoundation** uses **SubInspector**. Gradient Row needs it for **Refit Gradient**.

## Third-party catalogs

In **DependencyControl → Install Script**, use **Modules:** for libraries and **Automation Scripts:** for macros. Add required feeds through **Manage Feeds**. Installed modules can be inspected in the update options.

| Name in Modules | Identifier | Catalog |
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

## Included modules

| Module | Version | Responsibility |
| --- | --- | --- |
| `kite.Core` | 2.1.0 | Primitives and ASS text; Core.LineOps. |
| `kite.UI` | 2.0.5 | Dialogs, actions, shortcuts and UI.Settings. |
| `kite.PyBridge` | 2.0.5 | Processes, files and PyBridge.Media. |
| `kite.AssContext` | 2.1.0 | ASS state, temporal evaluation and AssContext.Color. |
| `kite.ShapeOptimizer` | 2.0.2 | Geometry optimization and ShapeOptimizer.AssDrawing. |
| `kite.EventOps` | 1.4.1 | Event operations, cleanup and Final Data. |
| `kite.Timing` | 1.5.4 | Voice detection, waveform analysis, subtitle reconstruction and localization. |
| `kite.Automatons` | 2.2.1 | Manages Hephaestus installation, settings and diagnostics. Connects its editors to Aegisub video frames and registers Warp commands. |
| `kite.MotionEngine` | 3.9.3 | Shared engine for Moka Motion and Hephaestus Motion. |

## Shared APIs

Use the following imports in Lua scripts.

| Import | Use |
| --- | --- |
| `require("kite.Core").LineOps` | Copy a line with `cloneLine`, look up styles with `styleMap` or split visible text into graphemes. |
| `require("kite.AssContext")` | Resolve ASS tags and frame ranges. Rhea and Obake use `tagNames` and `removeTags` for tag aliases and clip types. |
| `require("kite.AssContext").Color` | Parse ASS colors. Use `normalizeStrict` to reject invalid input. |
| `require("kite.UI").Settings` | Read and save preferences by namespace and section. |
| `require("kite.PyBridge").Media` | Convert between timestamps and video frames with `frameFromMs` and `msFromFrame`. |
| `require("kite.ShapeOptimizer").AssDrawing` | Validate ASS drawing paths with `validatePath`. |

Moka Motion and Hephaestus Motion use `kite.MotionEngine`. Chrono Suite and Hephaestus Audio use `kite.Timing`. Keep one copy of each shared module in the active profile.

## Hephaestus

See the [Windows installation guide](HephaestusInstall.md) for the Hephaestus executable and its components.
