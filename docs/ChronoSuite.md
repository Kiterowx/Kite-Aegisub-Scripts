# Chrono Suite 1.8.6


English | [Español](es/ChronoSuite.md) | [Index](../README.md#documentation)

Open **Chrono Suite** to use the main panel. **Chrono Suite/Config** opens the settings and **Chrono Suite/Help** opens the guide. Under `: Kite Hotkeys :/Chrono Suite/` you can assign shortcuts to Audit Markers, the utilities, Karaoke and the individual tools.

## Start with the intended operation

- To review existing timing: select dialogue, choose an Audit preset, inspect markers in Effect and correct flagged lines. Use the audit flags to guide a review of the scene.
- To time dialogue, open [Hephaestus → Automata → Audio → Timing](AutoTiming.md#timing). Use **Raw Timing** for speech boundaries or **Full Timing** to adjust margins and snap to keyframes. **Lazy** uses a waveform. **Busy** uses voice and energy signals.
- To edit text: choose a utility and execute with the intended selection. Multiple nonempty sections execute in the panel's defined order; leave unrelated sections empty.
- To prepare delivery properties: open Final Data. Editing credits is separate from its optional whole-file cleanup; this option deliberately exceeds the current selection.

Most text tools skip comments and drawings. Timing and tag operations can include drawings. Sorting, folding and comment tools each have their own scope. Deleting or splitting lines updates the selection. Use **Count CPS**, **Select Time Range** and **Copy Fold** to inspect or select lines. Use **Undo** to review changes, especially when combining tools.

The main panel places Audit Markers on the left and Utility Tools on the right, with Data Import and Extra Tools below. Most audit results appear in the Effect field.

## Main panel

Hover over **Keyframe seal** to see its marker codes.

The panel is organized around the current selection. Actions are triggered by pressing EXECUTE. The buttons are ordered **Execute, Cleanup, Joinator, Final Data, Config, Help, Cancel**. Cleanup opens Text and Tag Cleanup.

- **Apply to:** defines the subset on which the panel sections act.
- **Filter:** text or numeric value paired with Apply to.
- **Audit Markers:** presets, thresholds, keyframe mode, and Single Marker.
- **Utility Tools:** seven independent sections (Case, Punct/Text, Tags/Comments, Smart, Split/Join, Time/Sort, and Karaoke).
- **Data Import:** import data from text pasted into the box.
- **Tools:** Text Replacer and mpv QC. Cleanup, Joinator and Final Data have direct buttons.

An empty dropdown skips its section during execution.

## Apply to / Filter

- **All Selected:** uses the selection as it is.
- **By Style:** keeps lines whose style matches Filter.
- **By Actor:** keeps lines whose actor matches Filter.
- **By Effect:** keeps lines whose Effect contains the filter text (partial match).
- **By Layer:** keeps lines whose Layer equals the number written in Filter.

Gap and overlap checks use only the lines that pass the filter. Chrono compares consecutive lines by start time, even if unselected rows sit between them in the grid. A single selected line has no gap to check.

**Copy Fold** and **Select Time Range** can expand the selection returned to Aegisub. Other checks and edits in the same **Execute** keep their original scope.

## Audit presets

Each preset applies the thresholds defined in Config → Audit Presets and writes its markers to the Effect field.

- **Ends Only:** checks line end times against nearby keyframes. Writes only Miss KF and Twin KF markers.
- **Start Only:** equivalent check applied to line start times.
- **Full Audit:** general check covering text, layout, timing, CPS, gaps, and structure.
- **Duration:** checks each line against the Short and Long thresholds.
- **CPS:** checks reading speed against the configured maximum.
- **Short Gaps:** checks line-to-line gaps against the Short gap threshold.
- **Large Gaps:** checks line-to-line gaps against the Large gap threshold.
- **Both Gaps:** runs both gap checks. Markers are written on both adjacent lines and include the detected millisecond value.
- **Overtime:** marks lines that exceed the configured maximum duration.

## Audit numeric fields

- **Short (ms) / Long (ms):** minimum and maximum duration thresholds.
- **Twin KF (ms)** looks for a second keyframe within this distance when a line edge already falls on a keyframe.
- **Miss KF (ms):** distance for identifying a missed keyframe.
- **Overtime (ms):** threshold exclusive to the Overtime preset.
- **Min CPS / Max CPS:** reading speed range.
- **Short gap (ms) / Large gap (ms):** line-to-line gap thresholds.
- **Max Width (px):** visual line width used as a review criterion.

## Keyframe mode and direction

- **KF Mode:** selects which edge is checked against keyframes: Start Only, End Only, or Both.
- **KF Dir:** search direction for Near/Missed keyframes: Back, Forward, or Both. An empty value defaults to Back.
- **Keyframe Seal:** independent option that writes START-ON-KF or END-ON-KF when an edge lands on a keyframe.
- **Mark continuous (0 ms):** includes zero-millisecond gaps in the check.
- **Ignore gap on KF:** skips gaps whose edge lands on a keyframe.
- **Clear previous markers** removes earlier audit markers and keeps other text in Effect.

**Twin KF** and **Miss KF** skip the keyframe at the opposite edge of the same line. For a line from 1000 to 1200 ms, **Ends Only** ignores the keyframe at 1000 ms. **Start Only** ignores the one at 1200 ms. The search continues in the chosen direction within the preset or manual range. **Keyframe Seal** still reports exact matches.

## Single Marker

Overrides the chosen preset and runs a single check. The matching tag is written to the Effect field.

### Numbering and identification

- Number Effects: sequential numbering (1, 2, 3...).
- Add Identifier: 14-digit unique identifier per line.

### Text and punctuation

- UPPERCASE: entire line in uppercase.
- THREE-LINES: line displayed across three rows.
- NO-END-PUNCT: line without ending punctuation.
- FINAL-COMMA: line ending with a comma.
- UNPAIRED-PUNCT: punctuation marks without a counterpart.
- STRONG-EXCL: visible exclamation sign ("¡", "!" or fullwidth variant).
- STRONG-QUEST: word containing both opening "¿" and closing "?".
- MIXED-EMPHASIS: word combining two openings (¡¿) or two closings (?!).
- SEMICOLON: line containing ";".
- STUTTER: word containing the X-X pattern (same letter repeated with a hyphen).

### Layout and structure

- SHORT-LAST-LINE: visually short last line.
- BROKEN-TAG: empty or malformed override block.
- OVERLAP: overlap with another line.
- DEFAULT-STYLE: line using the Default style.
- ITALIC-ERROR: inconsistency in italics usage.
- PARENTHESES: parentheses without a counterpart.
- NAME-PREFIX: detected speaker-name prefix.
- MULTI-SENTENCE: more than one sentence in a single line.

### Override tag presence

- LINE-BREAK, POSITION-TAG, CLIP-TAG, FADE-TAG, TRANSFORM-TAG, KARAOKE-TAG.
- DRAWING-CLIP: vector drawing that also carries \clip or \iclip. Available as a Single Marker.

### Cleanup and content

- COMMENT-BLOCK: comment block embedded in the text.
- HAS-DIGITS: digits present.
- HAS-CJK: CJK characters or kana.
- FULL-ITALIC: entire line in italics.
- DOUBLE-SPACE: double spaces in the text.
- EDGE-SPACE: spaces at the start or end of the line.

## Utility Tools

Each section offers an independent dropdown. An empty value skips that section during execution.

### Case

- Toggle \an8: toggles the top alignment \an8.
- Toggle Italics: toggles italics.
- Uppercase: converts the entire text to uppercase.
- Lowercase: converts the entire text to lowercase.
- Title Case: capitalizes each word.
- Sentence Case: capitalizes the first word of each sentence.
- Capitalize First: capitalizes the first visible character.
- Lowercase First: converts the first visible character to lowercase.

### Punct / Text

- Toggle ¡!: toggles the opening exclamation mark.
- Toggle ¿?: toggles the opening question mark.
- Toggle ¡¿?!: toggles both opening signs.
- Normalize Ellipsis: standardizes ellipsis characters.
- Add Ellipsis: appends an ellipsis at the end of the line.
- Erase Leading Ellipsis: removes an ellipsis at the start of the line.
- Erase Inner Ellipsis: removes ellipsis inside the sentence while preserving a final ellipsis.
- Ellipsis to Comma: replaces final ellipsis with a comma.
- Ellipsis to Period: replaces final ellipsis with a period.
- Unify Quotes: standardizes quotation marks.
- Latin Quotes («»): converts quotes to Latin guillemets.
- Normalize Dashes: standardizes hyphens, en-dashes, and em-dashes.
- Trim Trailing Spaces: removes trailing spaces.
- Remove Duplicate Letters: removes consecutive duplicate letters.
- Add Stutter: inserts stutter formatting in the text.
- **Add Ah Prefix** adds `Ah,` and a space at the start of the dialogue. It removes the prefix if the line already starts with `Ah,` or `ah,`.
- Normalize Stutter: normalizes repeated initials and applies stutter to [TT] rows.

### Tags / Comments

- Fold by Identifier: groups lines sharing the same identifier into folds. A fold is created only when the group contains two or more lines.
- Extract Tags: moves override tags from the text into the Effect field.
- Reinsert Tags: returns override tags from Effect to the text and converts semicolons to commas inside override blocks.
- Remove Tags: deletes override blocks from the visible dialogue.
- Merge Tags: merges adjacent override tag blocks, deleting the }{ between them ({\an5}{\blur2} becomes {\an5\blur2}). Comment blocks and non-adjacent blocks are left untouched.
- Remove Inline Comments: deletes comment blocks within the text.
- Extract Actors and Split: extracts actor information from the text.
- Swap Text and Comments: exchanges visible text and inline comments while preserving override tags.
- Delete Comment Lines: deletes lines flagged as comments.
- Comments to Top: reorders comments to the top of the selection.
- Comments to Bottom: reorders comments to the bottom of the selection.
- Effects to Top: moves lines with a non-empty Effect to the top of the selection while preserving their relative order.

### Smart

- Smart Break: balances visual width and natural pauses.
- Smart Split: waveform-based sentence splitting.
- Bidirectional Snapping: snaps both start and end to the nearest keyframe within the configured frame range.
- Remove Honorifics: wraps Japanese honorifics in {…} comment blocks so they stay in the source but disappear from the visual render.
- Caption Clarifier: standardizes caption brackets and indications.
- **Complete Sentences** joins compatible selected rows when an unfinished sentence continues in lowercase. Review [POSSIBLE-JOIN] when an overlap or a change of formatting prevents the join.
- **Erase Blank Lines** removes rows with only spaces or line breaks. It keeps hard spaces, tags, comments and rows with Actor, Effect or attached data.
- Current Frame to Effect: appends the current video-frame number to Effect.
- Copy Fold: displays ASS event rows from the fold containing the first selected line for copying, then selects that fold.

### Split / Join

When Chrono divides the duration by text length, it reserves at least one ASS centisecond for each part and keeps the original end time. If the line is too short, it stays intact.

- Split by Sentence: splits the line by sentence.
- Split by Comma: splits the line by comma.
- Pivot \N: shifts the \N break within the line.
- Remove \N: removes every \N from the line, collapsing whitespace.
- **Join Same Text** joins adjacent selected rows whose text, style, layer, margins, Actor, Effect and attached data match.
- Join Overlaps: joins selected groups whose times overlap, expands the kept line to the group bounds, and preserves each source text separated by \N.
- Join Overlap Sentences: joins selected overlapping groups in grid order as one sentence, keeps the first grid line as base, and extends the end time to the group end.
- Divide by \N: splits the line on every existing \N break.

### Time / Sort

- Copy Times: copies timing from one line to others.
- Select Time Range: selects lines within a time range.
- Sort by Text Length: sorts the lines by visible length.
- Sort by CPS: sorts the lines by reading speed.
- Sort Odd Even: sorts by the numeric value of the Effect field (odd and even).
- Count CPS: shows the average CPS across the selection.
- **Import Text** replaces selected rows in order and inserts any extra rows after the selection. Plain text keeps the destination times. Complete ASS rows carry their own times.
- **Kite Timing** adjusts lead-in, lead-out and chaining on selected rows. It keeps neighboring rows outside the selection in place.
- Align to First Start: shifts from the second selected row to align its start to the first row, retaining relative spacing.
- Start Snap Back: snaps the start to the previous keyframe.
- Start Snap Forward: snaps the start to the next keyframe.
- End Snap Back: snaps the end to the previous keyframe.
- End Snap Forward: snaps the end to the next keyframe.
- Add Lead-In Left: moves the start back by the configured step (Config → Lead-In / Lead-Out). A neighbour chained at gap 0 moves its end along to keep the chain; with a positive gap the start only advances until it touches the neighbour, never overlapping it.
- Add Lead-In Right: moves the start forward by the configured step. A neighbour chained at gap 0 moves its end along to keep the chain.
- Add Lead-Out Left: moves the end back by the configured step. A chained next line moves its start along to keep the chain.
- Add Lead-Out Right: moves the end forward by the configured step, pushing the start of a chained next line.
- Chain Left: extends the start back to the previous line's end (creates gap 0), within the configured max distance.
- Chain Right: extends the end to the next line's start (creates gap 0), within the configured max distance.

### Karaoke

- Romaji Karaoker (Word → \k): generates word-level romaji karaoke with {\k} tags.

## Data Import

Paste complete ASS event rows into Data Import. An empty box skips this section. The four overlap modes skip comment events. Import Text skips drawings. Import Tags matches drawings to drawings and text to text. Extradata IDs refer to the original file and are not copied.

| Option | Result |
| --- | --- |
| Import Effects | Append nonempty Effect values from overlapping sources in pasted order. |
| Import Text | Append text from overlapping sources in pasted order. |
| Import Actor | Copy the nonempty actor with the greatest time overlap. |
| Import Tags | Merge the initial tags from the source with the greatest positive overlap. The first pasted source wins a tie. |
| Import Lines | Replace each selected dialogue with a copy of the entire pasted ASS group. Every copy takes its destination times and keeps the source fields, including comments, tags and spaces. |
| Song Sync | Align each group to one sync time marked by a layer 50 Comment. The selected Effect is added to ordinary effects. Functional effects such as Banner and Scroll stay intact. Conflicting sync times or a negative start cancel the import. |
| Same Layers | Restrict Import Effects, Import Text, Import Actor and Import Tags to matching layers. |
| Text as {...} | Wrap each addition from Import Text in a comment block. The checkbox reads **Texto en {...}** in Spanish and **Texto em {...}** in Portuguese. |

**Import Lines** requires complete ASS rows. **Same Layers** and **Text as {...}** do not affect it.

**Import Tags** preserves the text, comments, inline tags and unrelated initial tags. For example, importing `\bord3` into `{\pos(200,180)\bord1}Sign` keeps the position and changes the border to 3. A `\move` replaces `\pos`, and `\iclip` replaces `\clip`. Imported `\t` transforms are appended. If the chosen source has no initial tags or the time ranges only touch, the destination stays unchanged.

## Tools and direct buttons

- To export [After Effects Keyframes](RheaSigns.md#after-effects-keyframes), open **Rhea Signs** and choose the action under **Toolbox**.
- **Text Replacer:** replaces visible text while preserving override tags.
- **mpv QC** reads `[hh:mm:ss.ms] [Type] Observation {suggested text}`. It puts the note in Effect and plain suggestions in inline comments. With zero tolerance the timestamp must fall at or after the start and before the end. Suggestions containing tags stay in the note.
- **Text and Tag Cleanup:** removes selected visible signs, spacing tokens, comments, and known override tags without toggling them back on when absent.
- **Final Data** edits the title and credits. Optional cleanup applies to the entire file.

## Config

Global configuration persisted between sessions.

- **Language:** en, es, pt.
- **Lead-In / Lead-Out / Chain:** step in milliseconds for the lead utilities and max distance for Chain Left/Right.
- **Kite Timing:** base and maximum lead-in, base and maximum lead-out, chain out, and maximum chain gap.
- **Bidirectional Snapping:** frame range for the bidirectional snap, and directional range in milliseconds for the Start/End Snap tools.
- **Audit Presets:** Twin/Miss pairs for Start, End, and Full; Short/Long thresholds; maximum CPS; Short, Large, and Both gap presets; overtime; maximum width.

Both options under **Audit Markers** are off by default. They apply to **Execute** with an active audit and to the **Audit Markers** shortcut.

- **Clear Effect before marking** clears the entire field once after filtering, before utilities, imports and checks. This removes notes, identifiers, karaoke commands, Banner and Scroll, even on rows that receive no marker. Values added during the same run stay in Effect.
- **Move marked lines to the top by start time** puts matches from the current audit first in the filtered selection. Ties and unmarked lines keep their original order. Rows outside the selection stay in place.

## Support

[Support Discord](https://discord.gg/Egq8us4xZC).

## Final Data in detail

Paste eight lines into **Final Data** in this order. Leave a blank line for any field you want to leave empty.

1. Title
2. Original script
3. Translation
4. Editing
5. Timing
6. Sync point
7. Updated by
8. Update details

**Add episode from filename** needs a saved subtitle file with an episode number and a nonempty title. It recognizes `SxxExx`, ignores bracketed resolution and hash suffixes and keeps long episode numbers. **Save** applies the changes. **Cancel** leaves the properties unchanged.

**Clean the whole subtitle file** removes comment events, inline comments, empty dialogue and event extradata. It clears Actor and Effect but retains Banner and Scroll. Text that starts transparent, drawings and hard spaces remain in place.

Use a copy when comments contain karaoke sources or timing notes. Aegisub may write linked media paths again when you save. Check the saved file before sharing it.

## Worked examples and boundaries

- Joinator with rows at 4–5 s and 1–2 s retains text in grid order but produces an event at 1–5 s. It preserves the first row's initial tags and metadata, not every row's inline formatting. Join Same Text additionally requires compatible style and adjacent selected rows.

## Persistence and requirements

Preferences are saved for each tool.

The interface supports English, Spanish and Portuguese. Stable English action IDs keep existing hotkeys usable while display labels are localized.

## Joining, splitting and shifting

Open **Joinator** and choose the text to keep.

- **Join:** joins visible text, keeps the first row's initial tags and lowercases a continuation after a comma or ellipsis.
- **Keep Second:** requires two rows and copies the second text exactly.
- **Keep Last:** copies the last selected text exactly.
- **No Inner ...:** joins and removes internal ellipses.
- **One Phrase:** changes sentence periods to commas and lowers the next initial: `Hola. ¿Cómo estás?` → `Hola, ¿cómo estás?`. Also accepts one row. Protects common abbreviations, decimals, acronyms and ellipses; review proper names.

All modes keep the first row's other fields and span the earliest start and latest end. Text follows grid order. Join, No Inner ... and One Phrase stop if a row contains a drawing or if the join would discard hidden text.

**Smart → Smart Split** uses a Wave2json waveform. Choose **Examinar...** to select the JSON file. Check **Recargar onda** if you replaced its contents. **Continuo** keeps the outer times and splits at the midpoint of each pause. **Raw** trims each phrase to speech. Choose **Dividir** and review `[CS-*]` markers in Effect for uncertain cuts. Smart Split skips drawings, karaoke and timed animation. **Smart Break** balances line width and pauses while preserving existing line breaks.

**Karaoke → Shift Following Lines** shifts the rows below the active row as a group, including comments. The first starts **100 ms** after the active row ends. The shift preserves order, durations and spacing and stops if a time would become negative. Include the active row in the selection. Run actions that reorder, split or delete rows separately.


**Normalize Stutter** normalizes repeated initials and applies stutter to `[TT]` lines. It is a direct action.
