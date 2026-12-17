# Cliptomaniac 0.5.0

English | [Español](es/Cliptomaniac.md) | [Index](../README.md#documentation)

Open **Cliptomaniac** to edit ASS clips, place text with drawn guides or work frame by frame. **Cliptomaniac/Help** lists all 41 actions. Each has a shortcut entry under **: Kite Hotkeys :/Cliptomaniac/**.

## Choose the source geometry first

| Intended result | Useful input and action |
| --- | --- |
| Fit a crop to text | Autofit clip to text adjusts an existing clip; Create clip around text can start without one. |
| Use the glyph outline | Text to clip uses font contours; Shape to clip uses ASS drawing geometry. |
| Reposition several lines together | Draw a straight two-point guide from origin to destination, then Clip to reposition. |
| Change rotation or shear | A straight guide gives direction to FRZ, FAX or FAY. A zero-length or singular guide cannot establish the requested geometry. |
| Fit a planar sign | Clip to perspective requires four corners; Complete quadrilateral starts from three. |
| Follow a `\move` | Move clip with line moves a clip with the text or covers its whole path. |
| Follow a changing clip | Animated clip to FBF samples the event at video frames; use Export clip track to AE for tracking data. |
| Inspect an unexpected result | Clip diagnostics reports geometry; Measure clip reports guide lengths and angles. |

Most actions use the first valid clip or guide. Check whether the action accepts a rectangle, a vector path or an inverse clip. Clip coordinates use the script resolution. For scaled drawings, account for the drawing scale before reading distances in pixels.

If a line has no `\pos` tag, Cliptomaniac uses its alignment, margins and script resolution to find its position. Line margins take precedence over style margins.

Select the dialogue lines and choose an action. Direct actions run immediately. For actions with settings, **Cancel** takes you back to the main panel if you started there. To switch languages, click **Español** or **English**.

Cliptomaniac saves preferences by action and imports previous settings from `kite-cliptomaniac.json`. If it cannot save a change, check the log. The Hotkeys macro is optional.

## Frame generation and strips

FBF uses video timestamps from the start of the line up to, but excluding, its end. It keeps the outside times of the original line. If the line contains no frames or its cuts cannot be saved in ASS centiseconds, the selection stays unchanged. **Merge identical** joins matching adjacent events. **Max frames** limits the resulting FBF events across the selection after merging. The default is 400. Set it to 0 for no limit. **Comment source** keeps the original as a comment.

Enable **Create new lines** for one copy per strip. Choose **Comment source** to hide the original. With **Create new lines** off, only the first strip applies to the original line.

**Horizontal** divides the width and **Vertical** divides the height. Each rectangular strip extends half a pixel past each shared edge to prevent gaps. The frame limit does not apply to strips. Small strip sizes can produce many lines. Canceling restores the selection and its original lines.

## Action reference

### Add clip points

Opens options. Adds points between existing clip points while preserving the current shape.

- Add by: choose fixed pixel spacing or a fixed number of inserted points per original segment.
- Distance: when adding by distance, insert points at this pixel interval and leave any final remainder before the next original point.
- Points: when adding by count, insert this many evenly spaced points between each pair of original points.

### Adjust by clip scale

Opens options. Uses two guide strokes as rulers and resizes the selected text values.

- Axis: choose width, height, or both.
- fscx: resize the text width.
- fscy: resize the text height.
- fs: resize the font size.
- fsp: resize letter spacing.
- bord: resize the outline.
- shad: resize the shadow.
- **blur** scales both `\blur` and `\be`.
- Show report: show the percentage that was applied.

### Align to clip

Runs immediately. Moves the line position onto the nearest point of the clip path.

### Animated clip to FBF

Load a video and select a clipped line with motion, transforms, a fade or karaoke. An animated clip needs an initial rectangle and target rectangles of the same type. A fixed clip stays in place even when the text moves. For a clip that travels with the text, use **Move clip with line**.

**Clip only** calculates the clip at each frame and shifts the timing of other transforms. **Full line** samples the other transforms as well. Both modes sample `\move` and adjust karaoke timing.

### Autofit clip to text

Opens options. Makes the clip fit around the visible text, with padding, section choices, and optional full-duration transform bounds.

- Mode: choose which part of the text the new clip should cover.
- Section axis: split the text from left to right or from top to bottom.
- Margin: add or remove extra pixels around the fitted clip.
- Tolerance: higher values make the result simpler; lower values keep more detail.
- Sections: how many equal parts to split the text into.
- Index: which part to use when Mode is Custom section.
- Bleed: overlap between neighboring sections so tiny gaps do not appear.
- No shrink: never make the new clip smaller than the old one.
- Style pad: include outline, shadow, and blur in the fitted area.
- **Include motion and transforms** measures the area covered by `\move` and `\t` across the video frames. It respects `\an` and ignores clips while measuring.
- Load a video for this option. Rendered bounds already include visible style and are not padded twice.
- The temporal result consolidates every clip/iclip into one static clip and preserves its kind.

### Bezier clip to curved text

Opens options. Converts one cubic Bezier clip directly into clean per-character rotation and spacing tags.

- Curve depth: 100% builds a compensated circular arc from the clip; 0% straightens it and larger values deepen it.
- Extra fsp: add uniform spacing to the line's effective letter spacing.
- Remove guide clip: delete the clip after converting the curve.

### Calibrate clip X

Runs immediately. Makes the first guide stroke perfectly horizontal.

### Calibrate clip Y

Runs immediately. Makes the first guide stroke perfectly vertical.

### Circle from 2 points

Runs immediately. Makes a circle using the first guide stroke as its diameter.

### Clip boolean with text/shape

Opens options. Combines the current clip with the selected text or drawing outline.

- Boolean mode: keep only the overlap, or cut the text shape out of the clip.
- Tolerance: higher values make the result simpler.
- Close paths: connect open outlines before combining.

### Clip diagnostics

Runs immediately. Shows clip type, size, points, and perspective-plane status.

### Clip to FAX

Opens options. Turns the first guide stroke into the line slant.

- Remove guide clip: delete the clip after it has been used as a guide.

### Clip to FAY

Opens options. Turns the first vertical guide stroke into the line Y slant.

- Remove guide clip: delete the clip after it has been used as a guide.

### Clip to FRZ

Opens options. Turns the first guide stroke into the line rotation.

- Remove guide clip: delete the clip after it has been used as a guide.

### Clip to move

Opens options. Changes a fixed position into movement using the first guide stroke.

- Remove guide clip: delete the clip after it has been used as a guide.

### Clip to perspective

Use a rectangle or four straight sides. Cliptomaniac orders the corners by their position on screen, independently of text length. Set **Corner order** to rotate or reverse that order. **Origin** sets the anchor. **Remove guide clip** removes the guide after projection.

Color transforms can stay on the line. Apply the projection before animating position, scale or rotation, or use frames with fixed geometry.

### Clip to reposition

Draw a straight two-point guide from the old position to the new one. The first guide moves all selected lines, including their clips and saved perspective planes. **Remove guide clip** removes just that guide.

### Clip to shape

Runs immediately. Turns the first clip into an editable drawing.

### Complete quadrilateral

Draw two straight sides in a single vector clip. With three points, Cliptomaniac picks the likely joint regardless of the drawing order. To specify the joint, draw two strokes with one endpoint in common, for example `m 30 120 l 30 40 m 30 40 l 180 40`. Leave the fourth corner open.

The action uses a saved plane or `\_persp` first. With an existing X or Y tilt it can use the projected text plane. Otherwise it estimates the fourth corner from the three points alone, without video. Different planes can produce the same three points. Check the result against the sign before using **Clip to perspective**. If any selected dialogue has an invalid guide or saved plane, the selection stays unchanged.

### Copy clip/iclip

Copies the first static clip to matching selected lines or from the first line to the rest. Skips destinations with animated or multiple clips.

### Merge clip/iclip

Runs immediately. The first selected dialogue line in subtitle order supplies its first clip; every later selected dialogue line with a clip receives all of its paths. The source stays unchanged. The destination keeps its own `clip` or `iclip` type and vector scale; rectangles become vector paths, and source coordinates are rescaled to match the destination. Effect groups do not change the source.

Paths are appended as separate contours, preserving open guides, curves and multiple shapes. For example, `m 0 50 l 100 50` and `m 50 0 l 50 100` become two strokes forming a cross. This appends geometry, without performing a polygon union or changing contour winding. Only the first clip on each line is used; comments, unselected lines, lines without a usable clip and clips inside `\t(...)` are skipped.

### Create clip around text

Opens options. Creates a new clip around the visible text, including tilted, perspective, or transformed text.

- Margin: add or remove extra pixels around the text.
- Tolerance: higher values make regular text clips simpler.
- Style pad: include outline, shadow, and blur in the clipped area.
- Replace existing clip: overwrite the first clip; when measuring motion and transforms, consolidate all clips into one static clip.
- **Include motion and transforms** measures the area covered by `\move` and `\t` across the video frames. It respects `\an` and ignores clips while measuring.
- Load a video for this option. Rendered bounds include visible style and preserve clip or iclip when replacing.

### Create strip clips

Select a rectangle, a four-sided vector or text without a guide. **Strip mode** sets the direction and **Strip size** sets the approximate width in pixels. With no guide, **Include motion and transforms** measures the area covered by the text throughout the animation. This requires a video.

### Expand clip margin

A positive **Margin** expands the clip. A negative value shrinks it. A margin that would collapse its width or height leaves it unchanged. **Tolerance** controls path simplification.

### Export clip track to AE

Select the clip lines in the subtitle grid. The command joins their samples in chronological order and prints After Effects Position, Scale and Rotation data in the console. It counts frames using the loaded timecodes. If it cannot identify a constant frame rate, enter the rate of your After Effects composition. Without timecodes, the command estimates frame counts from the event durations at that rate.

### Extract clip as mask line

Creates a drawing one layer below the source using the static clip outline, the style color and `\bord0\shad0\blur1`. The original text and tags stay on the source. A source on layer 0 moves to layer 1 so the mask can use layer 0.

### Fit text to clip guide

Opens options. Uses the first clip or inverse-clip guide to wrap text on X or balance rows on Y without changing alignment.

- X axis: use the guide's horizontal distance as the maximum line width.
- Y axis: use the guide's vertical distance to choose and balance the row count.
- Keep the effective alignment and preserve clip or iclip without converting or removing it.

### Measure & transform clip

Opens options. Uses two guide strokes as a before and after ruler, then adds a size animation.

- Axis: choose whether the ruler changes width or height.
- Angle mode: choose if the guide also sets rotation.
- Show report: show the measured sizes after applying.

### Measure clip

Measures the first two strokes in script pixels and shows their angles. If they share an endpoint, the report also gives the interior angle in the image.

### Move clip with line

Draw one static clip around the line at the start of `\move`. Select the line and choose **Output**.

- **Automatic** adds a matching `\t` to a rectangle. A vector follows the line frame by frame. An instantaneous jump at a positive time also uses frames.
- **Cover full move** creates a fixed rectangle around the clip at both ends of the move. This includes the space between them, even outside the original shape. It requires a regular `\clip`.
- **Frame by frame** samples the position and moves the clip by the same amount. It also works for `\iclip`. Load a video for any output that uses frames.

For `\move(100,100,200,150,100,600)\clip(80,90,120,110)`, Automatic adds `\t(100,600,\clip(180,140,220,160))`. Cover full move replaces the clip with `\clip(80,90,220,160)`. Both keep the original `\move`.

This action translates the clip. To include changes in text size or rotation, use **Create clip around text** with **Include motion and transforms**. For an already animated clip use **Animated clip to FBF**. Convert spline segments to lines or cubic curves first.

### New clip shape

Runs immediately. Starts a new clip shape from the last point of the current clip path.

### Perspective to clip

Runs immediately. Recreates a four-point clip from the stored perspective plane or current projected geometry.

### Position at clip midpoint

Runs immediately. Moves selected lines to the middle of their clip path, or to the first selected clip.

### Rect clip to vector

Turns a fixed rectangle into an editable path. ASS cannot animate a vector clip with `\t`. Use **Animated clip to FBF** before converting animated rectangles.

### Rectangle from diagonal

Runs immediately. Makes a rectangle from the first diagonal guide stroke.

### Remove clip points

Runs immediately. Removes alternating clip points while keeping each shape valid.

### Rescale by rectangle clip

Draw a rectangular `\clip` or `\iclip` and choose which properties to scale. For a vector guide, use **Vector clip to rect** first if its bounding rectangle suits the text.

- **Fit** keeps the text inside the rectangle. **Fill** covers the rectangle. **Stretch** adjusts width and height separately.
- **Center** places `\pos` according to the alignment. Lines with `\move` keep their motion.
- **Remove guide clip** deletes the rectangle after scaling.
- **Width** and **height** scale `\fscx` and `\fscy`. Spacing follows the horizontal scale.
- Outline, shadow and blur use the geometric mean of the two scale factors. Separate X and Y border and shadow tags follow their respective axes.
- **Show report** lists the percentages applied on each axis.

### Shape to clip

Runs immediately. Uses the selected drawing as a clipping area.

### Text to clip

Opens options. Uses the actual text or drawing outline as the clip shape.

- Clip type: choose normal clip, inverse clip, or keep the current kind.
- Margin: add or remove extra pixels around the text outline.
- Tolerance: higher values make the outline simpler.
- Close paths: connect outline gaps when building the clip.
- Replace existing clip: overwrite the first clip already on the line.
- Comment source: keep the original line off and create a clipped copy.

### Toggle clip/iclip

Runs immediately. Switches between showing inside the clip and hiding inside the clip.

### Vector clip to rect

Runs immediately. Turns an editable path clip into the smallest rectangle around it.

## Examples and interpretation

- A clip guide from (100,200) to (140,220) describes a displacement of (+40,+20) for Clip to reposition. Its absolute endpoints do not automatically become every selected line's final position.
- Two guide strokes with lengths 100 and 150 give a 1.5 size ratio. Adjust by clip scale applies the selected dimensions; Measure & transform clip creates the size animation instead.
- For a 120 ms event at 25 fps, unmerged FBF covers three exclusive frame intervals. A configured budget of 2 rejects that output without editing the original; a budget of 0 allows it.
- Text fitting requires usable font measurement. Rough fallback extents are estimates; inspect wrapping and perspective on the target font. Measuring motion and transforms checks every frame with clips temporarily ignored and can be expensive on long events.
- Shear values above magnitude 100 are accepted when the guide defines a finite, nonsingular angle. Near-singular trigonometric denominators remain rejected. Degenerate quadrilaterals and unusable dimensions also remain invalid geometry.

## Requirements

Follow the [installation steps](../README.md#installation) and install the [modules listed for Cliptomaniac](Dependencies.md#dependencies-by-script). For Aegisub-Motion, select the **Line** module (`a-mo.Line`).

Font outlines and perspective appearance depend on the installed font, renderer and input sign.
