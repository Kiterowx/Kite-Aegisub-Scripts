# Kite Aegisub Scripts

English | [Español](README.es.md)

I develop these tools for typesetting, text editing, timing and media export in Aegisub. This repository contains the scripts, their shared modules and usage guides. Each macro can be installed separately with its dependencies.

## Scripts

| Script                               | Version | Purpose                                                                                                     |
| ------------------------------------ | ------- | ----------------------------------------------------------------------------------------------------------- |
| [Allure](docs/Allure.md)             | 1.2.9   | Sign library, movement and animation.                                                                       |
| [Chrono Suite](docs/ChronoSuite.md)  | 1.8.3   | Audit, text utilities, Import Lines, Cleanup, Joinator and Final Data.                                      |
| [Cliptomaniac](docs/Cliptomaniac.md) | 0.5.0   | Edit clips, complete quadrilaterals and follow moving text.                                                 |
| [Gradient Row](docs/GradientRow.md)  | 2.0.0   | Apply gradients by color channel and refit strips after editing text.                                       |
| [Hephaestus](docs/Hephaestus.md)     | 2.2.1   | Drawing, masking, tracking, perspective, timing, blur and Matroska muxing.                                  |
| [Hotkeys](docs/Hotkeys.md)           | 2.0.5   | Shortcuts, favorites and shared preferences.                                                                |
| [Kiri-Shot](docs/KiriShot.md)        | 1.0.1   | PNG captures, sequences, masks and social video.                                                            |
| [Moka Motion](docs/MokaMotion.md)    | 3.8.3   | Apply Mocha tracking to subtitle position, scale, rotation and perspective.                                 |
| [Obake](docs/Obake.md)               | 0.5.0   | Edit tags, build transitions and split animated lines.                                                      |
| [Rhea Signs](docs/RheaSigns.md)      | 3.1.0   | Edit signs, adjust perspective, create masks and apply [textures](docs/AddTexture.md) to text and drawings. |
| [Selesub](docs/Selesub.md)           | 2.2.1   | Filter, select and assign grouped field values with Fields.                                                 |
| [Zheus Color](docs/Zheus.md)         | 1.0.1   | Actor palettes, gradients and color comparison.                                                             |

### Hephaestus

See the [seven Hephaestus tools](docs/Hephaestus.md) and [how to install them on Windows](docs/HephaestusInstall.md).

## Installation

Install Aegisub and DependencyControl, then check the [dependencies for the scripts you need](docs/Dependencies.md#dependencies-by-script). You can install the scripts from the Kite feed or copy them into your Aegisub profile.

### 1. Aegisub and DependencyControl

The recommended build is [arch1t3cht's Aegisub — Migration Release 04](https://github.com/arch1t3cht/Aegisub/releases/tag/migration04-01), based on [TypesettingTools/Aegisub](https://github.com/TypesettingTools/Aegisub). Hephaestus and Rhea's video analysis tools need access to frame pixels. Keep the Automation folders and libraries supplied with Aegisub.

If DependencyControl is missing or fails after installing Aegisub Migration, it can be repaired with [version 0.9.1](https://github.com/TypesettingTools/DependencyControl/releases/tag/v0.9.1):

1. Download **[DependencyControl-v0.9.1.zip](https://github.com/TypesettingTools/DependencyControl/releases/download/v0.9.1/DependencyControl-v0.9.1.zip)** from the release assets. The **Source code** archives contain the repository, not the installation package.
2. Close Aegisub and extract the package contents into `%APPDATA%\Aegisub\automation`, merging its `autoload` and `include` folders with the existing ones. Avoid an extra `automation\automation` level.
3. Open Aegisub and check for **DependencyControl → Install Script** under Automation. Scripts can also be reloaded with **Automation → Rescan Autoload Dir**.

Use the user-profile folder, not the installation folder under `Program Files`, where updates can fail because of permissions. Portable installations use their configured Automation paths. The usual Linux path is `~/.aegisub/automation`; on macOS it is `~/Library/Application Support/Aegisub/automation`.

On Aegisub 3.4 or later, the Windows and macOS packages of DependencyControl 0.9.1 include DownloadManager, BadMutex and PreciseTimer. ZF installs **requireffi**. See the [DependencyControl installation guide](https://github.com/TypesettingTools/DependencyControl/blob/v0.9.1/README.md).

### 2. Environment libraries

Check these components before installing the third-party modules listed below.

| Component                                                                                                   | Source and use                                                                                                                                                                                                                                                                                                                                                                                                                                          |
| ----------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `karaskel.lua`, `utils.lua`, `aegisub.re`, `aegisub.unicode`, `aegisub.clipboard` and the MoonScript loader | Part of Aegisub's Automation environment. Keep the files supplied with Aegisub; these are not entries to install from this module catalog.                                                                                                                                                                                                                                                                                                              |
| [Yutils (tstools)](https://github.com/TypesettingTools/Yutils)                                              | Install **Yutils (tstools)** (`tstools.Yutils`) through DependencyControl for geometry macros and libraries that use Yutils. The scripts retain compatibility with `require("Yutils")`. It requires LuaJIT; libpng is only needed for its PNG reader.                                                                                                                                                                                                   |
| [LuaJSON](https://github.com/harningt/luajson) (`json`)                                                     | Aegisub-Motion's **Line** module, Gradient Row and Chrono's Smart Split use LuaJSON. Hephaestus Timing uses it to read waveforms. If missing, copy `json.lua` and the `json` folder from the project's [lua directory](https://github.com/harningt/luajson/tree/master/lua) into `automation/include`. It needs LPeg (`lpeg`), supplied by the Lua environment of the recommended builds. Keep the complete `json` folder. dkjson uses a different API. |
| Fonts                                                                                                       | Must be available to Aegisub and to the renderer used for exports.                                                                                                                                                                                                                                                                                                                                                                                      |
| VSFilterMod                                                                                                 | Zheus four-corner gradients require a renderer that supports those extensions. Installing a Lua module does not add that support to libass.                                                                                                                                                                                                                                                                                                             |

### 3. Third-party modules from DependencyControl

Open **DependencyControl → Install Script** and use the **Modules:** dropdown. **Automation Scripts:** is a separate selector for macros. Entries normally show a version after the module name and may also show a channel.

Install **aka.command**, a shared dependency of the Kite modules. Then install the modules for the chosen scripts using the [per-script table](docs/Dependencies.md#dependencies-by-script). DependencyControl includes **dkjson**. Allure lists it explicitly. Install only the libraries each macro needs.

| Name in **Modules**           | Identifier in code           | Source catalog                                                                                                                                                                                   |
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

For example, `l0.Functional` is listed as **(Almost) Functional Suite**, and `myaa.ASSParser` as **ASS Parser**.

If a catalog is missing, add its **feed** link through **Manage Feeds**, review any trust prompt and refresh the list. Already installed modules may be absent from the installation dropdown; check DependencyControl's update options instead. Dependencies of these libraries are resolved from their own feeds. Installing the Aegisub-Motion macro is not necessary just to obtain **LineCollection**, for example.

DependencyControl installs **petzkuLib** with **aka.command**, **polyclipping**, **zimg** and **requireffi** with **ZF main**, and **Transform** with **Line**. **ASSFoundation** requires **SubInspector**. Gradient Row uses it to refit gradients. Install **ILL Library** 1.8.2 or later for **Cut to shapes**.

### 4. Install the scripts

Open **DependencyControl → Manage Feeds** and add the Kite feed if it is missing.

```text
https://raw.githubusercontent.com/Kiterowx/Kite-Aegisub-Scripts/main/DependencyControl.json
```

Open **DependencyControl → Install Script** and choose a macro under **Automation Scripts:**. To update an installed macro, use **Update Script**. Restart Aegisub or choose **Automation → Rescan Autoload Dir** to load the changes.

#### Manual installation

Download the [repository](https://github.com/Kiterowx/Kite-Aegisub-Scripts) and locate its `automation` folder.

```text
automation/
├── autoload/           12 scripts (.lua and .moon)
└── include/
    └── kite/          shared modules
```

Merge the contents of `automation` into `%APPDATA%\Aegisub\automation`. You can also copy the two folders separately.

| Repository source          | Aegisub destination                          |
| -------------------------- | -------------------------------------------- |
| `automation/autoload/`     | `%APPDATA%\Aegisub\automation\autoload\`     |
| `automation/include/kite/` | `%APPDATA%\Aegisub\automation\include\kite\` |

For a partial installation, copy only the macros you need into `autoload` and keep the entire `include/kite` folder. Copy `.moon` files as supplied.

### 5. External programs and Hephaestus

| Program            | Use                                                                                                                                                                   |
| ------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| FFmpeg and FFprobe | Media processing in Hephaestus and exports from Moka Motion and Kiri-Shot. FFprobe reads tracks and metadata. ASS rendering needs libass; H.264 export needs libx264. |
| x264               | Optional alternative in **Moka Motion → Create Video Clip**.                                                                                                          |

Download `hephaestus.exe` from the [Hephaestus releases](https://github.com/Kiterowx/Hephaestus/releases). Choose the version that matches the macro. Close Aegisub, run the installer and select the tools and profile. The package includes the Lua macro and its modules.

Moka Motion and Kiri-Shot let you select FFmpeg in their settings. You can also add it to `PATH`; restart Aegisub after changing that variable. Windows uses PowerShell to supervise external processes. Hephaestus Drawing can convert images without FFmpeg.

### Updating scripts and modules

Update each macro with its [modules](docs/Dependencies.md#included-modules). Kite and Hephaestus share eight modules in `include/kite`. Keep one copy of each file in the active profile and store backups outside the Automation folders.

If you use **AddTexture**, install or update **Rhea Signs** and reload Automation. Open [Shapes → AddTexture](docs/AddTexture.md). Once you have tried it, remove the standalone macro with **DependencyControl → Uninstall Script**. If you copied it manually and it is missing from the list, close Aegisub and move `kite.AddTexture.moon` out of `autoload`.

To update **Hephaestus**, run the [Windows installer](docs/HephaestusInstall.md) for the same profile. The executable, macro and `kite.Automatons` must all be at version 2.2.1. DependencyControl supplies the Lua files. The installer also updates the engine and its components.

## Finding dependencies in the source

Open a `.lua` or `.moon` file in a text editor. Its `DependencyControl` block is usually near the beginning and lists module identifiers and minimum versions. Search for `require`, `requireModules` and `include` as well. For example, `a-mo.LineCollection` is installed as **LineCollection**, even though its identifier and filename differ.

In [DependencyControl.json](DependencyControl.json), each script declares `requiredModules`. Follow any `kite.*` entry into `modules` to inspect its dependencies. Third-party libraries can require further modules too.

## Installation problems

| Symptom                                                   | Checks                                                                                                                                                                                                     |
| --------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| DependencyControl is missing                              | Use the release ZIP, check the user directory and inspect Automation's load errors. Check for extra folder levels or a second copy of Toolbox in an autoload folder.                                       |
| **Bad DependencyControl record**                          | Install the full 0.9.1 package and reload. Check the version string of any manually installed module named in the error.                                                                                   |
| `module '…' not found`, or a macro is missing             | Find the identifier in the table, install its module and check `include/kite`. Check Yutils and Aegisub's bundled libraries separately.                                                                    |
| A module is absent from **Modules:**                      | Check whether it is already installed, whether its feed is added and enabled, and whether a trust prompt or network error is pending. Make sure the selector is **Modules:**, not **Automation Scripts:**. |
| HTTP, TLS or download error                               | Check the connection, proxy, antivirus and access to the feed named in the error. DependencyControl's logs are in the Aegisub profile's `log` folder.                                                      |
| DLL, FFI or native-library load error                     | Check compatibility with the Aegisub version and architecture. Reinstall the appropriate complete package; renaming a DLL does not resolve an architecture mismatch.                                       |
| Missing function in `kite.UI` or another Kite module      | Update the modules under `include/kite` too. Copying only the macro can mix incompatible versions.                                                                                                         |
| Duplicate Automation entries                              | Check the configured autoload paths for copies of the same macro. Keep one active copy.                                                                                                                    |
| `hephaestus.exe` works in a terminal but fails in Aegisub | Check the installation folder in **Hephaestus → Manage → Settings**, run **Manage → Check** and retain its diagnostics.                                                                                    |
| FFmpeg or FFprobe cannot be found                         | For Hephaestus, rerun its installer and select the affected tool. For Moka Motion or Kiri-Shot, check the configured FFmpeg path.                                                                          |

## Startup, memory and cache

Each `autoload` macro loads when Aegisub starts or rescans Automation. Aegisub creates a Lua environment per script, so libraries used by several macros can be loaded into several environments. Time and memory use depend on the installed set and the computer; there is no fixed cost per file.

To reduce loading, keep only the required macros in `autoload`. Others can be stored outside every configured autoload path. Keep the modules needed by active macros.

With the default settings, DependencyControl caches downloaded catalogs under `%APPDATA%\Aegisub\cache\l0.DependencyControl\feeds`. This avoids repeated downloads; clearing it at every startup can cause more network activity. Initial feed discovery, an update or a slow connection can add waiting time. This cache is separate from Aegisub's audio/video cache and Mask's installed models.

Update policy is stored in `%APPDATA%\Aegisub\config\l0.DependencyControl.json`. For `updates.mode`, `auto-update` allows automatic checks; `dependency-resolution` installs required dependencies without scheduled checks; `user-requested` limits activity to explicit Toolbox actions. The last mode requires missing dependencies to be installed manually. `off` prevents installation too. See [DependencyControl's configuration documentation](https://github.com/TypesettingTools/DependencyControl/blob/v0.9.1/README.md#configuration) for the settings and their effects.

## Support

Questions can be posted in the [support Discord](https://discord.gg/Egq8us4xZC). For errors, include the macro name and version, the Aegisub build, the full message and the steps that reproduce it.

## Links

- [Catalog site](https://kiterowx.github.io/Kite-Aegisub-Scripts-Guide/)
- [Chrono Generators](https://github.com/Kiterowx/Chrono-Generators-Scripts)
- [Timing guide](https://kiterowx.github.io/Arquitectura-del-Timing/)

## Documentation

Individual guides are linked in the [script catalog](#scripts). The [dependency guide](docs/Dependencies.md) lists the modules required by each script.

## License

MIT. See [LICENSE](LICENSE).
