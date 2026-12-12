# Gradient Row 2.0.0

English | [Español](es/GradientRow.md) | [Index](../README.md#documentation)

Open **Gradient Row** with one or more uncommented dialogue events selected. It creates gradients either by splitting the visible area into clipped duplicate lines or by inserting colors between visible graphemes.

## Choose a mode

| Mode | Result |
| --- | --- |
| Horizontal | Spatial strips advance across the horizontal extent. |
| Vertical | Spatial strips advance across the vertical extent. |
| Rotated | Spatial strips follow the configured angle and the line's orientation. |
| Char Line | A complete character gradient restarts on each selected line. |
| Char Selection | One character gradient spans the selected lines in their input order. |
| [Extra] Channel Gradients | Set a separate spatial gradient for each ASS color channel. |
| [Extra] Refit Gradient | Fit existing strips to the edited text. |

Spatial modes comment each source and insert colored clipped copies, selecting the generated rows. Character modes edit the selected lines in place and keep their selection. Character modes skip vector drawing lines. Spaces count as gradient positions; ASS `\N`, `\n` and `\h` remain intact but do not consume a color position. Graphemes keep combining marks, joined emoji and flag pairs together.

## Palette and controls

The palette shows eight colors per page. **Add+** copies the last color and opens its page. **Rem-** removes it until two colors remain. Use the page buttons to review the palette. **Reset** restores the draft defaults. **Cancel** discards changes. **Execute** saves the settings and applies the gradient.

**Pixels per strip** sets integer spatial thickness, minimum one pixel. Larger values create fewer rows and a more visibly stepped gradient. **Acceleration** is a positive interpolation exponent; 1 is linear, larger values hold the earlier colors longer. Nonpositive stored input falls back to 1. Small positive values below 0.01 are accepted. **Angle** applies to Rotated mode. Choose one or more ASS color channels: primary, secondary, outline and shadow. These controls change colors and preserve alpha.

For a three-position black-to-white gradient with acceleration 1, the center is approximately RGB 128/128/128. Raising acceleration changes the center while retaining the endpoints. The ratio is calculated before exponentiation so large exponents do not overflow into an undefined result.

## Inline color stops

**Inline color stops** applies to Char Line and Char Selection. It derives anchors from static explicit color tags before and between letters. Channels with at least two distinct anchor positions are interpolated; channels without enough anchors stay unchanged. If several color tags occupy one anchor, the last one in source order wins. This mode uses the qualifying inline channels, independently of the palette channel checkboxes.

For example, `{\c&H000000&}AB{\c&HFFFFFF&}CD` supplies primary-color anchors at A and C. Char Line restarts that interpretation per line; Char Selection uses offsets across the selection. Existing transforms remain transforms; their colors are not used as static stops. Colors written inside ASS comments are ignored. Style resets are preserved, but this mode's anchors come from explicit color tags rather than inferred style colors. Add explicit stops where a reset should define a gradient boundary.

## Geometry and perspective

Spatial modes accept no source clip, one rectangular clip, or one four-corner vector clip before visible content. Multiple clips, inline clip changes, inverse clips and animated clips are rejected because replacing them with ordinary strips would change their semantics. Curved or multi-contour clips must first be converted to supported geometry.

For text without a clip, Gradient Row measures the visible area with SubInspector or estimates it from font metrics. The style, alignment and margins determine the position when no explicit coordinates are present. Rotated and perspective modes project strips onto the plane of the sign.

A moving or transformed sign can change its geometry over time. Perspective preparation reports those cases because the spatial strips use prepared geometry; inspect the whole event or bake the changing geometry first using [Cliptomaniac](Cliptomaniac.md). Font bounds provide an estimate of the occupied area. Font availability and renderer settings still affect appearance.

Leading comments stay comments when new clip and color tags are inserted. Static color replacement uses the shared tag parser and preserves nested color transforms. Other source metadata and timing are copied into generated rows.

## Channel Gradients

Select **[Extra] Channel Gradients** and choose **Execute**. The next dialogs cover primary (`\c`), secondary (`\2c`), outline (`\3c`) and shadow (`\4c`). Clear **Skip \2c in multi** to include the secondary color.

Choose the palette, direction, thickness and acceleration for each channel. **Next** accepts a channel, **Skip** leaves its color alone and **Execute** finishes the last channel. Channels with the same strip layout share events. Crossing layouts produce smaller cells and can increase the line count.

## Refit Gradient

After changing the text on the generated copies, select the strips and run **[Extra] Refit Gradient**. A complete selection redistributes the strips across the new bounds. A partial selection extends the selected strips and keeps the original spacing. Select the entire group for a multichannel grid.

Refit needs visible static text and **SubInspector**. Keep the generated clips intact. For gradients without saved geometry, select neighboring strips that establish the direction. If the direction is ambiguous, regenerate the gradient from the source.

## Cut to shapes

Install **ILL Library** (`ILL.ILL`) 1.8.2 or later to enable this option. It intersects static drawings with the spatial strips. Split lines with movement, transforms or karaoke before cutting. The resulting drawings can differ at antialiased edges. Keep the clipped copies if you plan to refit the gradient.

## Output size, cancellation and settings

There is no fixed limit on the number of generated strips or lines. Generation checks cancellation while building strips and inserting events. A transaction restores the subtitle file if a failure or cancellation interrupts the operation. Large output still requires proportional memory and Aegisub processing time; increase strip thickness when the visual result permits it.

See [Dependencies](Dependencies.md) for the module names and installation feeds.
