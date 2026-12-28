# Install Hephaestus

English | [Español](es/HephaestusInstall.md) | [Hephaestus](Hephaestus.md)

Use the complete Hephaestus 2.4.0 package for your platform and a 64-bit Aegisub with LuaJIT and Automation 4. The package works offline with or without DependencyControl. Install and update the launcher through the Hephaestus package.

## Portable copy

Close Aegisub. Back up your scripts and settings. Merge the `automation` and `Hephaestus` folders into the same destination. Preserve the editor's `config.json` and other scripts. Keep a single active `automation/autoload/kite.Hephaestus.lua`.

| Platform | Destination |
| --- | --- |
| Windows x64 | The writable folder containing `aegisub.exe`. Use a separate folder if the installation folder is protected. |
| Linux x64 | The Automation profile, usually `~/.aegisub`, or a portable editor folder that loads its own `automation/autoload`. Keep executable permissions. Hephaestus needs glibc 2.35+ and Vulkan. |
| macOS 14+ on Apple Silicon | The Automation profile, usually `~/Library/Application Support/Aegisub`. Keep both `.app` bundles intact and preserve executable permissions. |

For a separate folder, open **Automation → Auto-load path** in Aegisub preferences. Keep the existing list, append `|` and the full path to the new `automation/autoload` folder, then restart Aegisub.

Open **Automation → Hephaestus → Automata**. Use **Manage → Check** to inspect the installation. The program stores settings and optional models inside `Hephaestus`. Aegisub keeps its own profile.

If you only see **Install**, check that the folder where you copied `automation` also contains `Hephaestus/native.json`. On Linux, [check the portable copy from a terminal](https://github.com/Kiterowx/Hephaestus#check-a-portable-copy-on-linux) to identify missing libraries.

## Install or update selected tools

Close Aegisub and open `Hephaestus.exe`, `Hephaestus` or `Hephaestus.app` from a fresh copy of the full package. Select **Install → Choose Aegisub folder** and check the destination. Select the tools you need or use **Install all**. For an update, use **Update installed** or **Update all** in the same destination. Run **Check → Check installed**.

The installer updates the program, macro and private modules together. Keep the shared `automation/include/kite` files used by other scripts. Back up local changes before replacing a macro.

### Upgrading from 2.2.0 or 2.2.1 on Windows

Close Aegisub and back up your profile. Open the new package, choose your existing Aegisub profile and confirm that the destination matches your current Hephaestus folder. Use **Update installed**. The installer keeps the previous release and its resources, copies tool preferences and reuses the Quality model if its checksum matches. If the file is missing or damaged, import a valid copy in **Settings**. For NVIDIA inference, import the CUDA provider for this version.

Run **Check → Check installed** and open the tools in Aegisub before archiving the old release. Keep the active folder listed in `native.json`, the new `config` and `providers` folders, and the profile's `Hephaestus/location.txt` file. If an update stops midway, restart the same installer and select the same destination.

## Optional components

Fast is included. For Quality, open **Settings → Import model** and select the original BS-RoFormer 317 checkpoint. Inference runs locally without Python or PyTorch. For NVIDIA inference on Windows or Linux, install the matching drivers, CUDA 12 and cuDNN 9 runtime libraries, then use **Import CUDA folder** with the ONNX Runtime 1.24.4 provider for your platform.

With an editor that lacks `get_frame`, Blur, Mask and Warp can use FFmpeg on a local file with a single video stream. Check frame alignment and colors when working with filters or alternative decoders.

See [Hephaestus](https://github.com/Kiterowx/Hephaestus) for the command line, runtime requirements and build instructions.
