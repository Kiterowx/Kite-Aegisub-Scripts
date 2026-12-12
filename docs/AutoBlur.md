# Blur

English | [Español](es/AutoBlur.md) | [Index](../README.md#documentation)

Blur measures background sharpness over one dialogue event and writes an ASS blur curve. Open **Hephaestus → Automata → Blur** in Aegisub. See the [Hephaestus guide](Hephaestus.md) for installation.

1. Load the video, select one dialogue line and move the playhead inside it.
2. Click on textured background near the sign, or enter its subtitle coordinates in **Sample X (ASS)** and **Sample Y (ASS)**. Keep the sampling area clear of subtitles, cuts and unrelated moving objects.
3. Choose **Measure**. Scrub the graph to inspect the result. **Show sign** toggles the subtitle overlay.
4. Choose **Apply** to write the curve to the selected line. **Cancel** closes the editor without editing subtitles.

The first static vector clip sets a fixed sampling point. Otherwise the sample follows `\move` or uses `\pos`. If neither is present, Blur uses the alignment and margins. Click in the preview to set a fixed point.

## Tracking

Choose **Import track** for a Motion JSON file or After Effects keyframes. **Paste track** reads the clipboard. For After Effects, use Position with optional Scale and Rotation, or supply all four Corner Pin points. The track must cover the selected event. **Follow track** moves the sample relative to the current frame. Turn it off to sample a fixed point.

## Controls

| Control | Effect |
| --- | --- |
| Radius (px) | Sets the sampling radius in video pixels. Blur starts at 60 px and selects up to five patches by contrast. |
| Maximum blur | Caps the ASS blur value. |
| Exponent | Adjusts the response to changes in sharpness. |
| Quantization | Rounds blur values to this interval. Set to 0 to keep the full precision. |
| Smoothing (frames) | Averages the samples over this many frames. Set to 1 to keep individual values. |
| Minimum run (frames) | Sets how long a blur level must last in **Discrete** mode. |
| Transition (ms) | Sets how long each change takes. A value of 0 writes a one-millisecond step. |
| Continuous / Discrete | **Continuous** keeps each change in blur. **Discrete** suppresses short runs. |
| Replace existing blur | Removes `\blur` and `\be` from the override blocks before the text, including transforms. Tags after the text starts remain in place. |

Blur measures luminance variation in each patch and uses the 95th percentile as its sharpness reference. Changes to lighting or texture can affect the estimate. A flat patch throughout the event gives no reference. The generated transforms use times relative to the start of the ASS event. The editor remembers the sampling and curve settings after **Apply**.
