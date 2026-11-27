# Blur

English | [Español](es/AutoBlur.md) | [Index](../README.md#documentation)

Blur measures background sharpness over one dialogue event and writes an ASS blur curve. Open **Hephaestus Fansubber → Automata → Blur** in Aegisub. See the [Hephaestus guide](Hephaestus.md) for installation.

1. Load the video, select one dialogue line and move the playhead inside it.
2. Click on textured background near the sign, or enter its subtitle coordinates in **Sample X (ASS)** and **Sample Y (ASS)**. Keep the sampling area clear of subtitles, cuts and unrelated moving objects.
3. Choose **Measure**. Scrub the graph to inspect the result. **Show sign** toggles the subtitle overlay.
4. Choose **Apply** to write the curve to the selected line. **Cancel** closes the editor without editing subtitles.

The initial point comes from the first static vector clip, an explicit position or move, a clipboard coordinate such as `640, 360`, or the style's alignment and margins, in that order.

## Tracking

Use **Import track** to open an After Effects Position export or a Motion JSON file with a Position track. **Paste track** reads the clipboard. The track must cover the selected event. **Follow position track** moves the sample relative to its position at the current Aegisub frame. Clear this option to sample a fixed point.

## Controls

| Control | Effect |
| --- | --- |
| Radius (px) | Sets the size of the five sample patches in video pixels. |
| Maximum blur | Caps the ASS blur value. |
| Exponent | Adjusts the response to changes in sharpness. |
| Quantization | Rounds blur values to this interval. Set to 0 to keep the full precision. |
| Smoothing (frames) | Averages the samples over this many frames. Set to 1 to keep individual values. |
| Minimum run (frames) | Sets how long a blur level must last in **Discrete** mode. |
| Transition (ms) | Sets how long each change takes. A value of 0 writes a one-millisecond step. |
| Continuous / Discrete | **Continuous** keeps each change in blur. **Discrete** suppresses short runs. |
| Replace existing blur | Removes blur and edge-blur tags in the first leading override block, including tags inside transforms. Later overrides can still change the result. |

Blur measures luminance variation in each patch and uses the 95th percentile as its sharpness reference. Changes to lighting or texture can affect the estimate. A flat patch throughout the event gives no reference. The generated transforms use times relative to the start of the ASS event. The editor remembers the sampling and curve settings after **Apply**.
