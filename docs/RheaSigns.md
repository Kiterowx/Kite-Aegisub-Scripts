# Rhea Signs 3.1.0

English | [Español](es/RheaSigns.md) | [Index](../README.md#documentation)

Use Rhea Signs to fit text to a sign, edit its perspective, cover the original lettering or turn outlines into ASS drawings. Select the lines in Aegisub and open **Automation → Rhea Signs**. The controls are in English.

## Commands

Direct commands appear under `: Kite Hotkeys :/Rhea Signs`. A custom DependencyControl menu can add a prefix. You can assign shortcuts in Aegisub without installing the Hotkeys macro.

| Command | Purpose |
| --- | --- |
| Rhea Signs | Choose and combine actions in the main panel. |
| Clip2Sign | Fit text to four corners and sample the background for a mask. |
| Signs Editor | Replace repeated text and adjust per-character effects. |
| Sign Builder | Place text over a box with a glow. |
| Shapes/Repeat Inside | Fit copies of a drawing inside a clip or outline. |
| Shapes/Text to Shape | Convert text into a drawing at its current position. |
| [Shapes/AddTexture](AddTexture.md) | Fit a vector texture to text or a drawing. |
| Shapes/Unify Drawing Pivots | Give drawings a common pivot without moving them on screen. |
| Shapes/Place on Perimeter | Repeat drawing units around closed contours. |
| Shapes/Shape Color Optimizer | Merge similar colors or reduce gradient bands. |
| Shapes/Simplify Drawing | Reduce the number of points in a drawing. |
| Matte2Draw | Trace grayscale PNGs as clips or drawings. |
| Tools/Style to Tags | Write selected style properties as ASS overrides. |
| Tools/After Effects Keyframes | Export position, scale and rotation. |
| Tools/Split at Visual Changes | Split a line when a region of the video changes. |
| Tools/Remove Redundant Zero Tags | Remove zero values that have no visual effect. |
| Font Manager | Inspect fonts and edit or clone styles throughout the file. |
| Frame Fades | Choose a fade operation. |
| Fade Actions/In | End the fade-in at the current frame. |
| Fade Actions/Out | Start the fade-out at the current frame. |
| Fade Actions/Clean | Remove inner fades between adjoining timing groups. |
| Text Shuffler | Shuffle the text of selected lines while keeping their timing and other fields. |

## Main panel

Choose one action in each section you need. Leave the others blank. **Execute** runs **Perspective**, **Masks**, **Shapes**, **Sign** and **Toolbox** in that order. Each action has its own undo step. For example, if you create a mask and apply a text effect together, the effect applies to the original text and leaves the new mask alone.

If two actions need the same guide or one replaces the other's source, Rhea asks you to change the combination. The buttons at the bottom run individually.

## Clip2Sign

1. Pause on a frame where the whole sign is visible. Type the replacement text on a static line. Trace the face of the sign with a rectangle or a convex four-corner clip. Keep borders and artwork outside the clip.
2. Check **Map** in the main panel. **ABCD** keeps the original orientation. **BADC** mirrors the text horizontally.
3. Click **Clip2Sign**. Rhea keeps the source as a comment and selects the projected text above the new mask. Check the edges and any reflections in the video.

For projection alone, choose **Clip to Perspective**. To cover the original lettering without changing the perspective of your text, choose **AutoMask Simple**. Both Clip2Sign and AutoMask Simple need a build of Aegisub with access to video frame pixels.

For a four-corner clip, both tools can estimate a smooth gradient from the background visible between the letters. You can trace the sign right up to its edges. Rhea checks nearby colors on both sides of the outline. If the lighting varies across the sign, the mask can contain up to 112 drawings.

The mask is static. Check the whole shot for movement, reflections and objects passing in front of the sign. If Rhea can't separate the lettering from the background, try a clearer frame or work on one row at a time.

## Signs Editor

Select the sign lines and open **Signs Editor**. The editor skips comments. **Skip drawings** is on by default. **Apply character limit** excludes lines longer than the chosen limit, initially 150 graphemes.

Lines with the same visible text share one row. Edit **Replacement text** on the right. Keep one row per group and use `\N` for a line break. Leave a row blank to clear its text. Enter plain text without braces or override tags.

Rhea updates only changed groups. When the word count stays the same, it keeps tags at matching word boundaries. Other positions follow the relative length of the replacement. You can regenerate detected color and alpha gradients separately from numeric patterns such as rotation, spacing and scale.

**Fit replacement text to the original width and height** adjusts the font size before perspective. The position and clips stay fixed. If Rhea cannot measure a line reliably, it applies the new text at the original font size and reports how many lines it skipped during fitting.

## Masks

Choose **From clip** or a library drawing. For manual masks, set the alignment, color and ASS alpha as needed.

| Action | Result |
| --- | --- |
| Create Mask | Insert a drawing one layer below the source. At layer zero, the source moves up to layer one. |
| Convert to Mask | Replace the line with a drawing. |
| Replace Mask | Replace the first drawing with a library shape. When using a clip, put the drawing on its own line. |
| AutoMask Simple | Sample the current frame, cover the clipped area and keep the original as a comment. |
| Save Shape | Save the first selected line's drawing under **Name**. |
| Delete Shape | Remove the saved definition under **Name**. |

**From clip** uses one static clip. **Create Mask** removes that clip from the source. An inverse clip supplies the outline of the excluded region. A library mask leaves the source clip in place.

For **AutoMask Simple**, draw a regular clip around the lettering. You can use straight edges, cubic Béziers and holes. Leave background visible inside the clip and keep borders and artwork outside it. If the background has a pattern or a reflection, check the result at full size.

If the line contains text, AutoMask Simple selects a copy without the clip. The copy keeps its timing, position, style and other tags. The mask goes one layer below the text. If the source is on layer 0, the mask stays on layer 0 and the text goes on layer 1. The mask uses its own color and `\bord0\shad0\blur1`.

For a mask alone, use a line with just the clip. Rhea selects all the mask drawings on the original layer. Leave **Name** blank unless you use **Save Shape** or **Delete Shape**.

Rhea stores saved drawings at `\p1` in `dramaturgy_masks.txt` in the Aegisub user folder. Names cannot contain colons or line breaks. The name `from clip` is reserved. Saving under an existing name replaces that definition. Deleting an override of `square`, `rounded`, `circle` or `triangle` restores the built-in shape.

## Sign layout

### Typewriter

Reveal one grapheme at a time. **Frame** uses the loaded video's frame timing. **Duration** distributes the steps over the event. Rhea also uses the duration when frame timing is unavailable. The first character appears at the start. Drawings and line breaks use no reveal steps. Rhea restores each channel's alpha. Split lines with animated alpha first.

### Vertical Drop

Stack visible characters vertically. **Vertical gap** adds space after each measured character and can be negative. Spaces advance the layout without creating a visible line. If the source moves, each character follows the same displacement.

### Circle Text

Set `\pos` and `\org`. Their distance plus the radius offset must be positive. **Tracking** adds space between characters. Choose normal, inverted or vertical rotation and use **Reverse** to switch direction. Rhea keeps the source as a comment unless you select **Delete source**.

### Curve Text

Use a vector clip on each line or share the first usable path in the selection. Rhea centers the text along the path, turns each glyph to match the tangent and replaces the source with lines on the next layer. If the text is too wide, extend the path or reduce the font size.

## Perspective

Use a static line for clip conversion. Remove moves, fades, transforms and karaoke first. For **Clip to Perspective**, use one drawing or one text style. Separate drawings from text.

If text with line breaks (`\N`) needs shear (`\fax`), **Clip2Sign** and **Clip to Perspective** automatically retry with **3. Minimize fax** for that line. Your **Origin** setting stays the same. If the clip still needs shear, project each row separately with its own clip.

| Mode | Operation |
| --- | --- |
| Clip to Perspective | Fit the line to a rectangle or convex quadrilateral. **Remove clip** discards the guide after projection. |
| Perspective to Clip | Recover the plane from extradata, a baked marker or the current geometry, in that order. |
| Copy exact (same plane) | Copy perspective, position and origin. |
| Copy static plane (keep `\pos`) | Keep the destination position. |
| Copy move plane (whole plane) | Move the copied plane and origin to the destination position. |
| Copy with corner swap | Reorder the source corners according to **Map**. |
| Rotate current plane | Rotate or mirror each line on its own plane. |
| Mass FSC (lock quad) | Adjust scale while preserving the four corners. |
| Scale quad (3D box) | Scale the quadrilateral about its center. |
| Bake extradata | Store the plane in a `\_persp` marker in the text. |
| Restore extradata | Restore the plane from the marker. |
| Identity reproject | Recalculate the tags for the current plane. |

Copy modes use the same **Effect** groups as [Copy Tags in Obake](Obake.md#copy-tags). Choose **BCDA** for 90° clockwise, **DABC** for 90° counterclockwise or **CDAB** for 180°. **BADC** mirrors horizontally and **DCBA** vertically. **Rotate current plane** preserves `\move` timing and skips invalid planes and mixed or animated geometry.

For **Mass FSC**, lock X or Y on text. Rhea adjusts the font size, spacing and the other scale. To lock both, preserve their original ratio. Drawings allow independent values.

**Origin** can keep the destination origin, use the center of the quad or minimize horizontal shear. If the depth scale warning appears, compare `PlayResY` with `LayoutResY` or the video height before continuing.

## Shapes

### Repeat Inside

Put a regular clip on a static, unrotated drawing. You can also select a guide followed by a template drawing. A separate guide can be a clip or a drawing with `\pos`.

Choose **Ordered** for rows or columns, or **Random** to try positions throughout the guide. **Fit axis** and **Fit count** set the size before rotation and gaps. On a 400 px wide guide, a horizontal count of 4 gives a borderless circle a diameter of 100 px at full scale. A scale range of 60 to 100 gives diameters of 60 to 100 px.

Leave **Max** blank for a fixed value. Positive rotation turns counterclockwise. **Check fit** shows the count, size and seed without editing. Reuse the seed with the same settings to repeat a layout. **Apply** keeps the template as a comment and selects the copies. If none fit, increase **Fit count** or reduce the scale. Rhea allows space for borders, shadows and blur.

### Text to Shape

Select static text with one style per line. Rhea converts the glyphs to a drawing with position, scale, shear and rotation applied. It preserves colors, clips and fades and keeps the source as a comment. Use `\N` for explicit breaks or `\q2` to disable wrapping. Check the edges if the renderer substitutes a font or changes the spacing.

### AddTexture

Paste a drawing or a clip to cover text or drawings. Choose **Cut to outline** for trimmed paths or leave it off for an editable clip. See [AddTexture options and migration](AddTexture.md).

### Unify Drawing Pivots

Select at least two static drawings with explicit positions. The active line supplies the pivot when it belongs to the selection. Rhea compensates the local coordinates to keep the drawings in place. Screen clips stay fixed. Split animated geometry first.

### Place on Perimeter

Select the base contour first, then the templates. Layers with the same position form a unit. Use only outer contours or include holes. Choose a repeating pattern or enter unit numbers under **Custom**, for example `1, 2, 2, 3`. Rhea keeps the base and replaces the templates with copies. The output limit is 10,000 lines or 16 MiB.

### Shape Color Optimizer

Choose **Auto**, **Similar colors** or **Full gradient** for compatible static drawings. A zero OKLab threshold uses the selected intensity. **Bands** sets a target of at least two bands. If a gradient would change the order of overlapping drawings, Rhea tries **Similar colors**. Enable **Show optimizer summary** to review the reduction before applying it.

### Simplify Drawing

Reduce points on straight segments and flatten nearly straight cubic Béziers. The default tolerance is 0.05 drawing units at `\p1` before scale or perspective. Set it to zero to remove only collinear points. B-splines stay intact. Check enlarged drawings for changes along the edges.

## Sign Builder

Rhea groups lines that overlap in time and fits their boxes side by side near the top of the frame. Each source becomes a comment. The new lines use the original layer for the background, the next for the glow and the third for the text. They keep the original timing and explicit line breaks.

Set colors, alpha, margins, gap, maximum width, blur and fades in **Config**. Rhea reduces the text size to fit the available space. Each fade lasts at most half the line duration.

## Font Manager

Font Manager scans styles and top-level `\fn` tags throughout the file. **Swap** replaces a font in styles and optionally in inline overrides. **Refresh** updates the list. Use **Edit** or **Colors** to apply only the checked fields to the selected styles. Enter one style name per row.

**Clone** copies a style with its original colors or new ones. Choose a unique name without commas or line breaks. Closing the manager keeps completed edits.

## Toolbox

**Style to Tags** writes selected style values as overrides. You can protect existing tags, omit zero values and expand resets. **Remove Redundant Zero Tags** checks styles, resets and transforms before removing overrides.

**Frame Fades** opens the fade controls. Under **Fade Actions**, **In** and **Out** use the current video frame, which must fall inside every selected line. Each preserves the other fade duration. **Clean** removes inner fades between adjoining groups with matching times within each group. Select at least two timing groups.

## Matte2Draw

Open the video and use non-interlaced, 8-bit grayscale PNGs without alpha. The images, video and script must have the same dimensions. **Clip** shows the white area, **iClip** hides it and **Shape** creates a white drawing. Rhea keeps the originals as comments.

For one line, select one PNG for the entire duration or one numbered PNG per frame. A sequence in **Clip** or **iClip** mode requires static text or drawings. Remove existing clips first. For several lines, select one numbered PNG per distinct start and end time pair. Use the same folder and filename prefix for the entire sequence. For one line, number the images consecutively. Rhea sorts files numerically and intervals by start time, then end time. Layers in the same interval share a clip. **Shape** creates one drawing per image.

## Configuration

In **Config**, set the mask color, Sign Builder options, Repeat Inside defaults, the default Matte2Draw button and the output for After Effects. Rhea saves preferences between sessions.

## Split at Visual Changes

Open the video and select one line. In **Toolbox**, choose **Split at Visual Changes**. Set a rectangular sample region or use a static rectangular clip. Adjust the color difference and the thresholds for the whole region and individual blocks. Review the proposed segments before applying them.

**Keep animation** retimes supported tags. **Freeze each segment** samples its first frame. You can retain the original as a comment and remove the guide clip. Remove karaoke and unsupported timed effects first.

## After Effects Keyframes

Select the motion lines and choose **After Effects Keyframes** in **Toolbox**. In **Config**, choose **Text file** to save a `.txt` file or **Aegisub window** to select and copy the data.

Rhea exports **Position**, **Scale** and **Rotation** in selection order, numbering samples from zero. It reads `\pos` or `\move`, scale and rotation tags, including supported transforms in the initial blocks. Check the result against the video when the sign has perspective. To extract scene changes, use [Hephaestus Timing](AutoTiming.md#keyframes).
