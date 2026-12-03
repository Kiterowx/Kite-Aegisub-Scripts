# Install Hephaestus

English | [Español](es/FansubAutomatons.md) | [Hephaestus](Hephaestus.md)

Download [`hephaestus.exe`](https://github.com/Kiterowx/Fansub-Automatons/releases/latest/download/hephaestus.exe) from the [Fansub Automatons release](https://github.com/Kiterowx/Fansub-Automatons/releases/latest). The installer downloads the selected tools and models into the Hephaestus installation folder on Windows x64.

1. Close Aegisub and open `hephaestus.exe`.
2. Choose **Install all** or select individual tools and choose **Install selected**. On a new PC the installer can download Aegisub. For a portable installation, choose the existing Aegisub profile.
3. Start Aegisub and open **Automation → Hephaestus Fansubber → Automata**.

To install Drawing from PowerShell, run `./hephaestus.exe install --modules drawing 2>&1 | Out-Host`. Separate module names with commas. The available names are `blur`, `drawing`, `mask`, `motion`, `timing`, `muxing` and `warp`. Use `all` to install every tool. The `--home` and `--aegisub` options select the installation folder and profile.

**Configure → Check → All automatons** lists the installed tools and their dependencies. To update or repair them, close Aegisub and rerun the installer with the same folders. Choose **Update installed**. If all seven tools and both vocal profiles are installed, the button reads **Update all**. The installer reuses matching files.

When upgrading from the Python edition (1.2.0 or 1.2.1), select your existing installation folder and Aegisub profile. The installer checks the new tools before removing files it recognizes from the previous version. It keeps projects, locally modified files and Python environments with extra packages. If an old tool is still open, close it and run the installer again.

## Tools and models

Timing includes SCXvid for keyframe export and can generate signals from an existing vocal track. **Install all** includes both vocal separation profiles. If you select a missing profile during vocal export, Timing offers to download it and its runtime. To install a profile from PowerShell, use `--modules timing --vocals fast` for MDX-Net or `--modules timing --vocals quality` for BS-RoFormer.

Muxing includes MKVToolNix and the tagged release workflow. Open **Automata → Muxing → Tagged release** to set the title, group, track languages and chapters. Use **Configure → Muxing engine** to select a custom engine.
