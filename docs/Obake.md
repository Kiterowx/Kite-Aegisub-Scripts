# Obake 0.5.0

English | [Español](es/Obake.md) | [Index](../README.md#documentation)

Select uncommented dialogue and open **Obake**. Choose an action and click **Execute** to run it or open its options. **Help** shows instructions for the selected action. Switching languages keeps your choice. **Obake/Help** works without a selection.

## Commands

The ten shortcuts appear under `: Kite Hotkeys :/Obake/`, inside your custom DependencyControl menu if you have one.

| Action | Shortcut | Result |
| --- | --- | --- |
| Apply chain | `build t() chain` | Add a chain of transforms. |
| Retime transforms | `retime t() tags` | Fit transform times to the current duration. |
| In-Out tags | `create in/out t() tags` | Sample one line or merge pairs into transitions. |
| Gunfight of Tags | `randomize numeric tags / FBF` | Vary selected values by line or frame. |
| ZigZag lines | `alternate selected lines by frames` | Cycle through two or more lines. |
| Animation FX | `apply animation presets` | Apply an animation preset. |
| Border layers | `create border layers` | Place the fill above cumulative outlines. |
| Color preset | `apply color-layer preset` | Separate fill, border, glow or shadow. |
| Transform Splitter | `Transform Splitter` | Split an animation at the current frame. |
| Tag Editor | `Tag Editor` | Copy, filter or adjust tags and align positions. |

Each action takes one undo step. If you cancel or a write fails, the original lines stay intact. Obake selects the generated lines.

## Transform chains

Copy tags from the grid or type them without braces. Enter a time and the tags to reach at that time in each row. The editor shows eight rows per page. **Previous** and **Next** keep your edits. **Add+** copies the last row and opens its page. **Rem-** removes the last row, leaving at least two. **Reset** restores the default chain.

Select **Strip existing `\t`** to replace the current transforms. Obake adds the chain to the leading override block or creates one before the text. Use a positive acceleration. Zero selects the default.

| Shape | Interpretation of Value |
| --- | --- |
| Manual keyframes | Uses all rows. Value and Delay do not define the row timeline |
| Once (one-way) | First row to last row over the available interval |
| Out and back | First to last, then back to first, in two equal halves |
| Yoyo (N cycles) | Integer number of forward/back cycles, minimum one |
| Pulse (ms) | Duration of each alternating half-cycle, minimum one millisecond |
| Steps (N) | Number of interpolated target states, minimum two |

Manual times use **Percent** of the line duration or **ms from start**, and are confined to that line's interval. Rows are sorted by time. The last row wins when several share a time. The earliest payload is the initial state, followed by transforms between consecutive retained rows. A single retained nonempty payload acts as a static initial state.

The other shapes use the first and last payloads. Delay can be zero, milliseconds from the start, a percentage, or the current frame. It shifts the animation start and preserves the event times. A delay at the line's end leaves no animation interval.

The **Steps** option calculates values, colors and rectangular clips from the style and tags, including resets. For example, four steps from `\fscx100\fscy50` to `\fscx200\fscy150` target 125/75, 150/100, 175/125 and 200/150. Each step is a transform. ASS's restrictions on transformable properties still apply.

Obake checks the entire selection and stops if any line has zero duration.

## Animation FX

The form provides Preset, Strip existing transforms, optional Acceleration, Step in milliseconds, Amount and two colors. Each preset uses the controls described below. Unused controls do not affect that preset. Generated effects retain the original text unless the preset explicitly splits it.

When valid karaoke cues are present, the start of the second karaoke block supplies an internal cue. Its time must lie strictly inside the line. `\kt` establishes an absolute karaoke start, and repeated duration tags in one override block use the last duration. Comments and tags nested inside transforms do not become cues. Presets using that cue remove the karaoke tags while keeping other formatting. Otherwise, frame-dependent actions use the current video frame.

| Preset | Result and relevant controls |
| --- | --- |
| Blur In | Blur 8 → 0. Optional acceleration |
| Blur Out | Blur 0 → 8. Optional acceleration |
| Fade In | Global alpha FF → 00. Optional acceleration |
| Fade Out | Global alpha 00 → FF. Optional acceleration |
| Scale Up | X/Y scale 100 → 115. Optional acceleration |
| Scale Down | X/Y scale 115 → 100. Optional acceleration |
| Pop In | X/Y scale 40 → 100 and alpha FF → 00. Optional acceleration |
| Pop Out | X/Y scale 100 → 40 and alpha 00 → FF. Optional acceleration |
| Color Flash | Color 1 → Color 2 over the first 30% of the available interval, then back |
| Color Pulse | Alternates Color 1 and Color 2. Step sets the length of each half-cycle. |
| To Color (frame) | Transforms primary, outline and shadow colors to Color 1 from the cue/current frame until the end |
| To Style (frame) | Starts those channels at Color 1 and reaches the line style's colors at the cue/current frame |
| Border Pulse | One transition of outline 2 → 6. Optional acceleration |
| Glow Pulse | One transition of blur 1 → 8 and outline 2 → 4. Optional acceleration |
| Shake V / H / XY | Rotates around a displaced origin. Step sets the half-cycle and Amount sets the angle. |
| Wobble (frz) | Alternates the direction of rotation using Step and Amount |
| Glitch | Varies shear and spacing using Step and Amount |
| Dramatic Pulse | Uses Color 1 and Step to create a fading glow and a second layer that returns to its original scale |
| Flashback (fad) | Replaces existing fades with a 200 ms fade at each end |
| Split Line | Reveals the second text part at the cue/current frame using two consecutive events |
| Split Line Fad | Keeps the first part and introduces the second on a higher layer with a 250 ms fade |
| Split Title | Hides the fill on the lower layer and removes the outline from the upper layer |

Color Pulse, Shake, Wobble and Glitch accept steps as short as 1 ms. Dramatic Pulse reserves time to return to 100% scale even on short lines. Flashback replaces existing fades. To Style applies the style colors immediately when the current frame coincides with the start.

Shake uses the explicit position or the position set by the style and margins. It rotates the text around a distant origin. Use an unrotated line without `\r` resets.

For **Split Line** and **Split Line Fad**, use `{\k20}First{\k80}Second` or place `|` between the two parts and move the video cursor inside the line. With `\k20`, the second part appears at 200 ms and stays visible until the end. Split Line Fad gives it a 250 ms fade on a higher layer. Every selected line needs a valid break.

## Color and border layers

| Color preset | Layer behavior |
| --- | --- |
| Decompose (Fill + Border) | Lower copy hides fill while retaining border/shadow. Upper copy keeps fill and removes outline/shadow |
| Blur + Glow | Lower copy uses blur 3 and global alpha 80. Upper copy gains blur 0.6 only when no explicit top-level blur exists |
| Contour Shadow | The lower layer draws a hollow shadow. The upper copy has no shadow. |
| Shadow Trick | The lower layer ends in `\alpha&HFF&\4a&H00&\xshad0.001\yshad0\1a&HFE&`. The shadow also covers the inside of the letters. |
| Double Border Blur | Fill on top, normal border with blur 0.4 in the middle, doubled outline with blur 2 below |
| Clean Layers (Flatten) | Each selected line loses alpha tags and CAL markers and moves to layer 0 |

Double Border Blur uses the largest nonnegative border value set on the line. If none is set, it uses the style outline or 2 when the style is unavailable.

Border layers provide four individually enabled controls B1–B4 with nonnegative sizes and colors. Sizes are cumulative in enabled order. For B1=1 and B2=2, the inner outline is 1 and the outer outline is 3. The fill sits above all borders. No enabled border produces no replacement. Generated groups receive `[CAL-NNN]` markers while preserving unrelated Effect content.

Obake removes conflicting tags from each layer, including those inside `\t`, and reapplies the new values after `\r`. Other tags and comments stay intact.

Hide the upper copy to compare the two shadows. **Clean Layers** also removes alpha overrides inside `\t` while keeping other transform targets. Each line stays separate.

## Retime transforms

Use **retime t() tags** to fit an animation to the current line duration. Obake uses the largest positive end time in the `\t` tags, even if that tag comes first. It does not store the previous duration or move the line boundaries.

For example, `\t(100,500,\blur4)` on a 1,000 ms line becomes `\t(200,1000,\blur4)`. If the last 500 ms were a deliberate pause, retiming removes that pause. Moving both boundaries by the same amount keeps the duration. Moving just one changes it. In both cases Obake uses the current tags to infer the source duration.

`\t(tags)` and `\t(accel,tags)` already follow the line duration. An end time of 0 means the end of the line. If you know the previous duration, pass `retime_source` in milliseconds to `dispatch` to preserve a proportional pause. It also accepts `retime_target` and `retime_info`. Invalid transform arguments stop the entire operation.

## Transform Splitter

Move the video cursor inside the selected lines and run **Transform Splitter**. The current frame belongs to the second part. The shortcut uses Aegisub's frame boundary rounded to centiseconds. In `dispatch`, `split_time` is an absolute video time in milliseconds.

Try `{\1c&H0000FF&\t(0,400,\1c&H00FF00&)\t(400,1000,\1c&HFF0000&)}Text` on a 1,000 ms line. At 600 ms the change from red to green is complete. The second part starts one third of the way from green to blue and follows the original curve. The interval `-200,400` tells the renderer that 200 ms of the transition have already elapsed.

The splitter preserves acceleration, overlapping transforms, `\move`, `\fad` and `\fade`. Each line must contain a transform and span the cut. Karaoke, nested transforms and cuts at either boundary stop the operation before any line changes.

## In-Out tags

**One line.** Open a video and select a line. Obake comments the source and creates one sample at each end. The intervening frames stay empty. A one-frame line produces one sample. At 25 fps a line from 0 to 1,000 ms leaves frames 0 and 24 visible. Edit the second sample, select both and run the command again to merge them.

**Two or more lines.** Select two lines per **Effect** value. Four blank values form an invalid group. Obake sorts each pair by time, then by row. It comments the sources and selects the transition, which spans the earliest start to the latest end, including gaps.

Match the style, layer, margins and static tags. Put `\r` before the other tags. If you specify a value at the start, write it at the end too, even if it matches the style. Supported leading tags become `\t` targets. Either specify both positions or inherit both. Only matching types of rectangular clips can change. Vector clips must be identical.

Resolve or remove `\t`, `\fade` and karaoke tags before merging. Leading `\fad` contributes the first entrance and the second exit. When the text differs, choose which one to keep. With identical text the inline overrides must also match. Obake checks all pairs before writing.

## Gunfight of Tags

The form lists numeric and hexadecimal tags actually found in the selection, with occurrence counts. Select the tags to change, or use **All/Clear**. It does not synthesize absent style tags merely because the style has corresponding values.

| Control | Meaning |
| --- | --- |
| Min / Max | Random additive change. Reversed bounds are normalized |
| Step | Quantization of the random change. Zero permits continuous values |
| Dec | Output decimal precision, 0–8 |
| Seed | A repeatable seed. Zero chooses a fresh local seed |
| Link | Share the change per value, line, tag, line axis or tag axis |
| X / Y | Enable the corresponding coordinate components |
| Scalar/discrete | Enable scalar, discrete and color/alpha values |
| Times | Enable supported timing arguments |
| Inside `\t` | Change selected target tags within transforms |
| `\t args` | Change transform time/acceleration arguments according to enabled categories |
| `{*}` blocks | Include the explicitly requested special blocks in the numeric-tag pass |
| Clamp ≥0 | Prevent negative values for properties whose specifications require that |
| Discrete safe | Round discrete tag values appropriately |
| FBF period | Number of frames per generated slice, or selected rows per linked group |
| Count selection as FBF unit | Treat a multiple-line selection as an existing sequence instead of splitting each event |
| Report | Show changed values, source lines, seed and generated/recognized frame information |

With multiple lines and **Count selection as FBF unit** enabled, Obake keeps the original times and groups consecutive selected rows by period. The lines can have different durations.

With one line or the option off, Obake splits each changed source using the video timecodes. It applies the variation before sampling motion, colors and fades at the presentation time of the first frame in each slice. A period of 1 samples every frame. Longer periods hold each sample until the next slice.

The outer boundaries stay in place. The end is exclusive. At 25 fps, a line from 0 to 120 ms covers three frames at 0, 40 and 80 ms, even if Aegisub places the cuts between frames. Obake stops if a range contains no frames or ASS timing cannot separate them.

Gunfight preserves vector clip scale, comments and numbers after a tag value. Selecting `\k` leaves `\kt` intact. Start override blocks with `\`. Some renderers can interpret backslashes inside comments.

## ZigZag lines

Select two or more visual states. The output covers the minimum selected start through the maximum selected end, including gaps, and cycles through the states in normalized row order. The period sets each slice's frame length. Originals are replaced and the resulting sequence is selected.

Obake evaluates each state at the presentation time of the first frame in the slice relative to its source line. When a template appears again, its animation continues. Use matching time ranges to synchronize all the states.

## Tag Editor

Open **Obake → Tag Editor**. On first use, Obake imports your Tag Editor settings from Rhea and transfers the shortcuts and favorites it recognizes. If a binding is missing, assign it to `: Kite Hotkeys :/Obake/Tag Editor` in Aegisub preferences.

Select uncommented lines. Use **Copy Tags** or **Keep Only** for the checked categories. For **Resize / transform** and **Pos Align**, select the action and click **Execute**.

### Copy Tags

Lines with the same **Effect** form a group. The first line in each repeated group supplies the tags. Blank values form one group. If every value is unique, the first selected line supplies all the others.

**Read all source blocks** includes overrides after the first block. **Replace matching tags** removes only categories found on the source, including alternatives such as `\pos` and `\move`. **Append inside first block** puts the copied tags at the end of the first block. **Show result** reports the categories copied and the number of changed lines.

### Keep Only

Keep the checked categories and remove the others. Obake preserves text, comments and drawing mode. It filters the tags inside transforms too. Check the selected categories before applying this operation.

### Resize / transform

The checkboxes toggle categories in the detected set. For example, you can exclude an automatically detected font size and add position. Some missing values come from the style.

| Mode | Calculation |
| --- | --- |
| Add | `value + amount` |
| Percent | `value × (1 + amount / 100)` |
| Transform | Append a `\t` over the line's duration for supported numeric tags. |

A selected transform includes timing parameters and numeric values inside it. Colors and font names stay intact. Vector clip coordinates change in their own drawing scale. Use valid values for discrete tags such as alignment.

In **Add** and **Percent** modes, adjustments to font size, spacing or scale preserve the four corners of a sign in perspective. If Obake cannot recover the plane, it leaves the selection unchanged.

### Pos Align

The first line sets the destination, and the second is the reference. Obake subtracts the second position from the first and shifts every line after the first by that amount. It uses `\pos`, the start of `\move` or the position set by the style and margins.

**Keep org** moves the position or motion path. **Move org** also shifts the origin and clips, including clips inside transforms. If the positions coincide, different explicit origins can supply the offset.

## Dependencies

DependencyControl installs `a-mo.Line`, ASSFoundation, Yutils, Perspective, `kite.Core`, `kite.UI`, `kite.AssContext` and `kite.ShapeOptimizer`. See the [dependency list](Dependencies.md).
