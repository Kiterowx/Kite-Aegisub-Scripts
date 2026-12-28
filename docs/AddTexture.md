# AddTexture in Rhea Signs

English | [Español](es/AddTexture.md) | [Rhea Signs](RheaSigns.md#shapes)

AddTexture fits a vector texture to the visible outline of text or a drawing. It keeps the original line and selects the new texture lines.

## Apply a texture

1. Copy an ASS drawing, a rectangular or vector clip, or `Dialogue:` or `Comment:` rows containing drawings.
2. Select one or more uncommented lines with static geometry. Open **Rhea Signs**, choose **Shapes → AddTexture** and click **Execute**. The direct command is `: Kite Hotkeys :/Rhea Signs/Shapes/AddTexture`.
3. Check the input and set the options. **Paste clipboard** reads the clipboard again. If you edit a shortened preview, Rhea uses only your edits. Leave the preview untouched to use the entire drawing.
4. Click **Execute** and check the result. **Edit → Undo** removes the inserted lines.

To add two horizontal stripes to a square, select the drawing and paste `m 0 0 l 40 0 40 10 0 10 m 0 20 l 40 20 40 30 0 30`. Use **Extra tags** to adjust the border or blur.

## Options

| Option | Effect |
| --- | --- |
| Preserve colors | Keep the primary colors of the pasted drawings. Only consecutive drawings of the same color share a line. Red, green, red gives three lines in that order. Turn this off to use the target's primary color. |
| Cut to outline | Trim the paths to the visible outline. Leave this off to keep an editable `\clip`. |
| Copy alpha and fades | Copy the target's initial alpha, fades and alpha transforms to the whole texture. |
| Extra tags | Enter overrides without braces. The default is `\bord0\shad0`. Omit alignment, position, motion, clips, drawing mode, baseline shifts and resets. |
| Text tolerance | Simplify the target outline. Smaller values preserve more detail. |
| Texture tolerance | Simplify the texture and cut edges. Use zero for the finest detail. |
| Layer offset | Add a nonnegative integer to the target layer. The default is 1. |

Rhea scales the texture uniformly and centers it over the target. A single static `\clip` or `\iclip` on the target limits the visible area. If a group falls entirely outside the cut, Rhea skips it. Rhea asks for confirmation above 20,000 potential output lines.

Use closed paths with `m`, `l` and `b`. Pasted drawings can include scale, rotation and a static clip. Split moving targets, animated geometry and inline changes of shape into static lines first. Separate text and drawings. Remove karaoke, style resets and `\pbo` from target lines.

## Moving from the standalone macro

Install or update **Rhea Signs** through DependencyControl and reload Automation. Since version 3.1.0, Rhea transfers recognized AddTexture shortcuts and favorites. It uses saved AddTexture options for settings you have yet to set in Rhea.

After checking the new command, use **DependencyControl → Uninstall Script** to remove **AddTexture**. If you installed it manually and it is missing from the list, close Aegisub and move `kite.AddTexture.moon` out of `autoload`. Restart Aegisub and check any custom shortcuts.
