# Install Hephaestus

English | [Español](es/HephaestusInstall.md) | [Hephaestus](Hephaestus.md)

1. Close Aegisub. On the [Windows x64 releases page](https://github.com/Kiterowx/Hephaestus/releases), choose the version that matches the macro and download **hephaestus.exe**.
2. Run the installer under the account that uses Aegisub. Select the profile and tools or choose **Install all**. The installer downloads and verifies the selected resources.
3. Open Aegisub. Use **Automation → Hephaestus → Manage** to install tools, run diagnostics or change settings.

To update, close any open tools and select the same folder and profile. If the installer reports a modified script, move that file to a backup folder outside Automation before retrying. Reassign shortcuts for commands whose menu paths changed. If you also use Kite scripts, update the shared modules in the same profile.

DependencyControl supplies the Lua files. The editors and models require the Windows installer. See the [installer options](https://github.com/Kiterowx/Hephaestus#install).
