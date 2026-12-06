# Hephaestus

English | [Español](es/Hephaestus.md) | [Index](../README.md#documentation)

Hephaestus adds seven tools to Aegisub's Automation menu. On 64-bit Windows, close Aegisub and run [`hephaestus.exe`](https://github.com/Kiterowx/Hephaestus/releases/latest/download/hephaestus.exe). Choose **Install all** to install the tools, their models and the Aegisub macro. Use the installer to keep the executable and the Lua modules on the same version.

Open **Hephaestus → Automata** and choose a tool.

| Tool | What it does |
| --- | --- |
| [Blur](AutoBlur.md) | Match an ASS line's blur to changes in video sharpness. |
| [Drawing](AutoDrawing.md) | Convert an image or a sequence into ASS drawings. |
| [Mask](AutoMask.md) | Segment a video frame and export a clip, drawing or repair patch. |
| [Motion](AutoMotion.md) | Track a region, apply its movement to subtitle lines and save the track with the project. |
| [Audio](AutoTiming.md) | Adjust dialogue timing, export waveforms, generate audio signals and extract keyframes. |
| [Warp](#warp) | Shape a layered sign with four corner pins or a 3D mesh. |
| [Muxing](#muxing) | Package subtitles, video, audio, chapters, fonts and other attachments in a Matroska file. |

## Warp

Select the sign's text and layers, then open **Warp → Corner Pin** or **Warp → 3D surfaces**. For a moving sign, choose **Apply motion track** and select the track JSON saved by Motion. **Restore originals** recovers the subtitle events that make up the sign.

In **Faces**, choose the whole sign, a layer or a glyph before assigning a face. Assigning a face to the whole sign or layer also moves glyphs with individual face assignments in that selection. In **Texture**, Alt-click a visible glyph to select it directly. Drag the depth slider for a visual adjustment, or click the number and enter an exact value.

Fit the mesh to the sign, then scale the content around a movable pivot. Enable **Deform clips** to transform clips together with the sign.

## Muxing

Both modes use the included MKVToolNix tools.

If MKVToolNix completes with a warning, the result dialog shows the output path and the warning. The file is saved after its track, chapter and attachment inventory passes verification.

**Muxing → Open** includes unsaved edits to subtitle lines. Save any changes to embedded fonts or graphics first, since Muxing reads those from the ASS file. Choose the tracks, chapter source, fonts and output file. To use only the chapters from another MKV, add it with **Add tracks**, clear its track checkboxes and select it under **Chapters**.

In **Muxing → Tagged release**, enter the title, track languages and chapters. Type a release group or choose a saved one. A successful mux saves the group for next time. Leave the episode blank for a film. The filename includes the resolution, codecs and CRC32.

## Settings

**Manage → Settings** shows the installation folder and lets you choose the processing device and optional vocal separator. **Manage → Check** shows the selected tools and available components. See the [installation guide](HephaestusInstall.md) for command-line options and included tools.
