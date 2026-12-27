# Hephaestus 2.4.0

English | [Español](es/Hephaestus.md) | [Index](../README.md#documentation)

Hephaestus adds seven tools to Aegisub’s Automation menu. Use the [installer for your platform](HephaestusInstall.md) for version 2.4.0. **Install all** includes the seven tools and the Fast profile. Quality accepts locally imported weights.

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

Select the layers of the sign. **Warp → Open editor** and **Warp → Corner Pin** both open the four-corner editor. Choose **3D surfaces** to edit faces and meshes. **Apply motion track** reads a JSON track saved by Motion. **Restore originals** recovers the original subtitle events.

In **Faces**, choose the whole sign, a layer or a glyph before assigning a face. Assigning a face to the whole sign or layer also moves glyphs with individual face assignments in that selection. In **Texture**, Alt-click a visible glyph to select it directly. Drag the depth slider for a visual adjustment, or click the number and enter an exact value.

Scale the content around the movable pivot. Unlock **Aspect** to adjust each axis separately. Clips stay fixed by default. Enable **Deform clips** to move them with the sign.

## Muxing

Both modes use the bundled MKVToolNix tools. When selecting fonts for ASS text, Muxing checks the requested weight and italics. If the exact variant is unavailable, it looks for the closest match that covers the text.

If MKVToolNix completes with a warning, the result dialog shows the output path and the warning. The file is saved after its track, chapter and attachment inventory passes verification.

**Muxing → Open** includes unsaved edits to subtitle lines. Save any changes to embedded fonts or graphics first, since Muxing reads those from the ASS file. Choose the tracks, chapter source, fonts and output file. To use only the chapters from another MKV, add it with **Add tracks**, clear its track checkboxes and select it under **Chapters**.

For **Muxing → Tagged release**, select one video track, one audio track and one ASS track. Enter the title, track languages and chapters. Type a release group or choose a saved one. Leave the episode blank for a film. Muxing saves the group after a successful export and includes the CRC32 in the filename.

## Settings

**Manage → Settings** shows the installation folder and lets you choose the processing device and optional vocal separator. **Manage → Check** shows the selected tools and available components. See the [installation guide](HephaestusInstall.md) for command-line options and included tools.
