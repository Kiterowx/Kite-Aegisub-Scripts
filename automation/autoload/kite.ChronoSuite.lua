local function initializeScript()
script_name        = "Chrono Suite"
script_description = "Subtitle timing, quality checks and text editing"
script_author      = "Kiterow"
script_version     = "1.8.6"
script_namespace   = "kite.ChronoSuite"

include("karaskel.lua")

local utf8CharPattern          = "[%z\1-\127\194-\244][\128-\191]*"
local NBSP                       = string.char(0xC2, 0xA0)
local invQuestion               = string.char(0xC2, 0xBF)
local invExclamation            = string.char(0xC2, 0xA1)
local cjkPeriod                 = string.char(0xE3, 0x80, 0x82)
local cjkComma                  = string.char(0xE3, 0x80, 0x81)
local fullwidthQuestion         = string.char(0xEF, 0xBC, 0x9F)
local fullwidthExclamation      = string.char(0xEF, 0xBC, 0x81)
local fullwidthComma            = string.char(0xEF, 0xBC, 0x8C)
local fullwidthSemicolon        = string.char(0xEF, 0xBC, 0x9B)
local fullwidthPeriod           = string.char(0xEF, 0xBC, 0x8E)
local fullwidthColon            = string.char(0xEF, 0xBC, 0x9A)
local horizontalEllipsis        = string.char(0xE2, 0x80, 0xA6)
local twoDotLeader             = string.char(0xE2, 0x80, 0xA5)
local leftDoubleQuote          = string.char(0xE2, 0x80, 0x9C)
local rightDoubleQuote         = string.char(0xE2, 0x80, 0x9D)
local doubleLowQuote           = string.char(0xE2, 0x80, 0x9E)
local doubleHighReversedQuote = string.char(0xE2, 0x80, 0x9F)
local leftSingleQuote          = string.char(0xE2, 0x80, 0x98)
local rightSingleQuote         = string.char(0xE2, 0x80, 0x99)
local singleLowQuote           = string.char(0xE2, 0x80, 0x9A)
local singleHighReversedQuote = string.char(0xE2, 0x80, 0x9B)
local leftGuillemet             = string.char(0xC2, 0xAB)
local rightGuillemet            = string.char(0xC2, 0xBB)
local leftSingleGuillemet      = string.char(0xE2, 0x80, 0xB9)
local rightSingleGuillemet     = string.char(0xE2, 0x80, 0xBA)
local enDash                    = string.char(0xE2, 0x80, 0x93)
local emDash                    = string.char(0xE2, 0x80, 0x94)
local horizontalBar             = string.char(0xE2, 0x80, 0x95)
local minusSign                 = string.char(0xE2, 0x88, 0x92)

local sentenceSplitChars = {
    ["."] = true, ["?"] = true, ["!"] = true,
    [cjkPeriod] = true, [fullwidthQuestion] = true, [fullwidthExclamation] = true,
    [fullwidthPeriod] = true, [horizontalEllipsis] = true, [twoDotLeader] = true,
}
local commaSplitChars = {
    [","] = true, [":"] = true, [";"] = true,
    [cjkComma] = true, [fullwidthComma] = true, [fullwidthColon] = true, [fullwidthSemicolon] = true,
}
local utf8PunctuationChars = {
    [invQuestion] = true, [invExclamation] = true,
    [cjkPeriod] = true, [cjkComma] = true,
    [fullwidthQuestion] = true, [fullwidthExclamation] = true,
    [fullwidthComma] = true, [fullwidthSemicolon] = true,
    [fullwidthPeriod] = true, [fullwidthColon] = true,
    [horizontalEllipsis] = true, [twoDotLeader] = true,
    [leftDoubleQuote] = true, [rightDoubleQuote] = true,
    [leftSingleQuote] = true, [rightSingleQuote] = true,
    [leftGuillemet] = true, [rightGuillemet] = true,
    [string.char(0xE3,0x80,0x8C)] = true, [string.char(0xE3,0x80,0x8D)] = true,
    [string.char(0xE3,0x80,0x8E)] = true, [string.char(0xE3,0x80,0x8F)] = true,
    [string.char(0xE3,0x80,0x90)] = true, [string.char(0xE3,0x80,0x91)] = true,
    [string.char(0xEF,0xBC,0x88)] = true, [string.char(0xEF,0xBC,0x89)] = true,
    [string.char(0xEF,0xBC,0xBB)] = true, [string.char(0xEF,0xBC,0xBD)] = true,
}
local terminalPunctuation = {
    ["."] = true, ["?"] = true, ["!"] = true, [","] = true,
    [cjkPeriod] = true, [cjkComma] = true,
    [fullwidthPeriod] = true, [fullwidthQuestion] = true, [fullwidthExclamation] = true, [fullwidthComma] = true,
    [horizontalEllipsis] = true,
}
local closingPunctuation  = {
    [")"] = true, ["]"] = true, ["}"] = true, ["\""] = true, ["'"] = true,
    [rightDoubleQuote] = true, [rightSingleQuote] = true, [rightGuillemet] = true,
}

local DependencyControl = require("l0.DependencyControl")
local depRec = DependencyControl({
    feed        = "https://raw.githubusercontent.com/Kiterowx/Kite-Aegisub-Scripts/main/DependencyControl.json",
    {
        { "kite.UI", version = "2.0.6",
          url  = "https://github.com/Kiterowx/Kite-Aegisub-Scripts",
          feed = "https://raw.githubusercontent.com/Kiterowx/Kite-Aegisub-Scripts/main/DependencyControl.json" },
        { "kite.Timing", version = "1.5.5",
          url  = "https://github.com/Kiterowx/Kite-Aegisub-Scripts",
          feed = "https://raw.githubusercontent.com/Kiterowx/Kite-Aegisub-Scripts/main/DependencyControl.json" },
        { "kite.PyBridge", version = "2.0.6",
          url  = "https://github.com/Kiterowx/Kite-Aegisub-Scripts",
          feed = "https://raw.githubusercontent.com/Kiterowx/Kite-Aegisub-Scripts/main/DependencyControl.json" },
        { "kite.Core", version = "2.1.2",
          url  = "https://github.com/Kiterowx/Kite-Aegisub-Scripts",
          feed = "https://raw.githubusercontent.com/Kiterowx/Kite-Aegisub-Scripts/main/DependencyControl.json" },
        { "kite.EventOps", version = "1.4.3",
          url  = "https://github.com/Kiterowx/Kite-Aegisub-Scripts",
          feed = "https://raw.githubusercontent.com/Kiterowx/Kite-Aegisub-Scripts/main/DependencyControl.json" },
    },
})
local KiteUI, Timing, bridge, core, eventOps = depRec:requireModules()
local Kite = {Media = bridge.Media, Core = core, LineOps = core.LineOps, EventOps = eventOps}
local unicode = require("aegisub.unicode")

local defaultConfig = {
    language          = "en",
    lead_step_ms      = 100,
    chain_max_ms      = 2000,

    kt_lead_in_base   = 150,
    kt_lead_in_max    = 300,
    kt_lead_out_base  = 350,
    kt_lead_out_max   = 600,
    kt_lead_out_chain = 500,
    kt_chain_gap_max  = 800,
    bidir_snap_f      = 2,
    edge_snap_protect_ms = 250,

    preset_start_twin_ms = 300,
    preset_start_miss_ms = 300,
    preset_end_twin_ms = 1000,
    preset_end_miss_ms = 1000,
    preset_full_twin_ms = 1000,
    preset_full_miss_ms = 1000,
    preset_full_short_ms = 500,
    preset_full_long_ms = 7000,
    preset_full_max_cps = 20,
    preset_full_short_gap_ms = 300,
    preset_full_large_gap_ms = 800,
    preset_full_max_width = 1200,
    preset_duration_short_ms = 500,
    preset_duration_long_ms = 7000,
    preset_cps_max = 20,
    preset_gap_short_ms = 300,
    preset_gap_large_ms = 800,
    preset_overtime_ms = 5500,
    audit_clear_effect = false,
    audit_marked_first = false,
}

local currentConfig = {}
local currentLang = "en"
local chronoSettings = KiteUI.settings(script_namespace, script_version, { main = defaultConfig }, {
    { path = "?user/chrono_suite_config.lua", format = "lua_table", target = "main" },
})

local function loadConfig()
    currentConfig = {}
    local loaded = chronoSettings:values("main")
    for k, v in pairs(defaultConfig) do currentConfig[k] = loaded[k] == nil and v or loaded[k] end
    currentLang = currentConfig.language or "en"
end

local function saveConfig(values)
    chronoSettings:update("main", values)
    local saved, message = chronoSettings:write()
    if saved then
        for k, v in pairs(values) do currentConfig[k] = v end
    else
        chronoSettings:update("main", currentConfig)
    end
    return saved, message
end

loadConfig()

local L, UI = Timing.Locale.new(function() return currentLang end)
UI.labels.en["Import Lines"] = "Import lines"
UI.labels.es["Import Lines"] = "Importar líneas"
UI.labels.pt["Import Lines"] = "Importar linhas"
UI.labels.en.invalid_ass_row = "Invalid ASS row %d. Copy complete subtitle rows."
UI.labels.es.invalid_ass_row = "La fila ASS %d no es válida. Copia filas completas."
UI.labels.pt.invalid_ass_row = "A linha ASS %d é inválida. Copie linhas completas."
UI.labels.en.unsupported_comment = "Cannot turn this row into a text comment."
UI.labels.es.unsupported_comment = "Esta fila no se puede convertir en un comentario de texto."
UI.labels.pt.unsupported_comment = "Não é possível converter esta linha em um comentário de texto."
UI.labels.en.song_anchor = "Song Sync requires a single sync point on layer 50."
UI.labels.es.song_anchor = "Song Sync requiere un único punto de sincronía en la capa 50."
UI.labels.pt.song_anchor = "Song Sync exige um único ponto de sincronização na camada 50."
UI.labels.en.song_negative = "Song Sync would place a row before 0 ms."
UI.labels.es.song_negative = "Song Sync dejaría una fila antes de 0 ms."
UI.labels.pt.song_negative = "Song Sync deixaria uma linha antes de 0 ms."
UI.labels.en.shift_active = "Run Shift Following Lines separately with the active line selected."
UI.labels.es.shift_active = "Ejecuta Shift Following Lines por separado con la línea activa seleccionada."
UI.labels.pt.shift_active = "Execute Shift Following Lines separadamente com a linha ativa selecionada."
UI.labels.en.audit_clear_effect = "Clear Effect before marking"
UI.labels.es.audit_clear_effect = "Vaciar Effect antes de marcar"
UI.labels.pt.audit_clear_effect = "Limpar Effect antes de marcar"
UI.labels.en.audit_clear_hint = "Clears the entire Effect field, including karaoke commands, Banner and Scroll, once per audit."
UI.labels.es.audit_clear_hint = "Borra todo el contenido de Effect una vez por revisión, incluidas las instrucciones de karaoke, Banner y Scroll."
UI.labels.pt.audit_clear_hint = "Apaga todo o conteúdo de Effect uma vez por revisão, inclusive os comandos de karaokê, Banner e Scroll."
UI.labels.en.audit_marked_first = "Move marked lines to the top by start time"
UI.labels.es.audit_marked_first = "Subir las líneas marcadas por tiempo de inicio"
UI.labels.pt.audit_marked_first = "Linhas marcadas no topo, por ordem de início"

local function resolveConfig()
    currentLang = currentConfig.language or currentLang or "en"
end

local function showMsg(msg)
    msg = tostring(msg)
    local lines, maxLen = 0, 0
    for line in (msg .. "\n"):gmatch("(.-)\n") do
        lines = lines + 1
        if #line > maxLen then maxLen = #line end
    end
    if lines > 4 or maxLen > 70 or #msg > 180 then
        local width = math.max(45, math.min(90, math.floor(maxLen / 2) + 8))
        local height = math.max(8, math.min(26, lines + 4))
        aegisub.dialog.display({{class="textbox", text=msg, x=0, y=0, width=width, height=height}}, {L("btn_ok")})
    else
        local width = math.max(30, math.min(70, maxLen + 4))
        local height = math.max(3, math.min(8, lines + 2))
        aegisub.dialog.display({{class="label", label=msg, x=0, y=0, width=width, height=height}}, {L("btn_ok")})
    end
end
local suiteHelp = {
    en = [[
CHRONO SUITE · USER GUIDE
__________________________

A suite of timing, audit, cleanup, import, and editing utilities for
Aegisub. The interface consists of a main panel and auxiliary dialogs
(Cleanup, Joinator, Final Data, Config, and Help). The main
panel operates on the current selection and is split into two columns:
Audit Markers (left) and Utility Tools (right), with Data Import and
Extra Tools at the bottom. Most audit results are written to the Effect
field.


1. MAIN PANEL
_____________

Choose the sections to run and press Execute. Cleanup, Joinator and
Final Data open directly. Apply to and Filter determine the target
selection. The optional cleanup in Final Data affects the entire file.

   1.1. Apply to: defines the subset on which the panel sections act.
   1.2. Filter: text or numeric value paired with Apply to.
   1.3. Audit Markers: presets, thresholds, keyframe mode, and Single
        Marker.
   1.4. Utility Tools: seven independent sections (Case, Punct/Text,
        Tags/Comments, Smart, Split/Join, Time/Sort, and Karaoke).
   1.5. Data Import: import data from text pasted into the box.
   1.6. Tools: Text Replacer and mpv QC. The other editors have direct buttons.

An empty dropdown skips its section during execution.


2. APPLY TO / FILTER
____________________

   2.1. All Selected: uses the selection as it is.
   2.2. By Style: keeps lines whose style matches Filter.
   2.3. By Actor: keeps lines whose actor matches Filter.
   2.4. By Effect: keeps lines whose Effect contains the filter text
        (partial match).
   2.5. By Layer: keeps lines whose Layer equals the number written in
        Filter.


3. AUDIT PRESETS
________________

Each preset applies the thresholds defined in Config → Audit Presets
and writes its markers to the Effect field.

   3.1. Ends Only: checks line end times against nearby keyframes.
        Writes only Miss KF and Twin KF markers.
   3.2. Start Only: equivalent check applied to line start times.
   3.3. Full Audit: general check covering text, layout, timing, CPS,
        gaps, and structure.
   3.4. Duration: checks each line against the Short and Long
        thresholds.
   3.5. CPS: checks reading speed against the configured maximum.
   3.6. Short Gaps: checks line-to-line gaps against the Short gap
        threshold.
   3.7. Large Gaps: checks line-to-line gaps against the Large gap
        threshold.
   3.8. Both Gaps runs both checks. All gap checks compare consecutive
        lines by start time within the filtered selection. Both lines
        receive the gap in milliseconds.
   3.9. Overtime: marks lines that exceed the configured maximum
        duration.


4. AUDIT NUMERIC FIELDS
_______________________

   4.1. Short (ms) / Long (ms): minimum and maximum duration
        thresholds.
   4.2. Twin KF (ms): when an edge falls on a keyframe, look for a
        second keyframe within this distance.
   4.3. Miss KF (ms): distance for identifying a missed keyframe.
   4.4. Overtime (ms): threshold exclusive to the Overtime preset.
   4.5. Min CPS / Max CPS: reading speed range.
   4.6. Short gap (ms) / Large gap (ms): line-to-line gap thresholds.
   4.7. Max Width (px): visual line width used as a review criterion.


5. KEYFRAME MODE AND DIRECTION
______________________________

   5.1. KF Mode: selects which edge is checked against keyframes:
        Start Only, End Only, or Both.
   5.2. KF Dir: search direction for Near/Missed keyframes: Back,
        Forward, or Both. An empty value defaults to Back.
   5.3. Keyframe Seal: independent option that writes START-ON-KF or
        END-ON-KF when an edge lands on a keyframe.
   5.4. Mark continuous (0 ms): includes zero-millisecond gaps in the
        check.
   5.5. Ignore gap on KF: skips gaps whose edge lands on a keyframe.
   5.6. Clear previous markers removes only previous audit markers.

Twin KF and Miss KF ignore the keyframe at the other end of the
same line. This applies to presets and custom ranges in milliseconds.

Config → Audit Markers has two options, both off by default.
   - Clear Effect before marking clears the entire field once,
     before utilities and imports. This also removes karaoke
     commands, Banner and Scroll, even on lines without issues.
   - Move marked lines to the top by start time puts the current
     matches first within the filtered selection. Other lines keep
     their relative order.


6. SINGLE MARKER
________________

Overrides the chosen preset and runs a single check. The matching tag
is written to the Effect field.

   6.1. Numbering and identification
        - Number Effects: sequential numbering (1, 2, 3...).
        - Add Identifier: 14-digit unique identifier per line.

   6.2. Text and punctuation
        - UPPERCASE: entire line in uppercase.
        - THREE-LINES: line displayed across three rows.
        - NO-END-PUNCT: line without ending punctuation.
        - FINAL-COMMA: line ending with a comma.
        - UNPAIRED-PUNCT: punctuation marks without a counterpart.
        - STRONG-EXCL: visible exclamation sign ("¡", "!" or fullwidth
          variant).
        - STRONG-QUEST: word containing both opening "¿" and closing
          "?".
        - MIXED-EMPHASIS: word combining two openings (¡¿) or two
          closings (?!).
        - SEMICOLON: line containing ";".
        - STUTTER: word containing the X-X pattern (same letter
          repeated with a hyphen).

   6.3. Layout and structure
        - SHORT-LAST-LINE: visually short last line.
        - BROKEN-TAG: empty or malformed override block.
        - OVERLAP: overlap with another line.
        - DEFAULT-STYLE: line using the Default style.
        - ITALIC-ERROR: inconsistency in italics usage.
        - PARENTHESES: parentheses without a counterpart.
        - NAME-PREFIX: detected speaker-name prefix.
        - MULTI-SENTENCE: more than one sentence in a single line.

   6.4. Override tag presence
        - LINE-BREAK, POSITION-TAG, CLIP-TAG, FADE-TAG, TRANSFORM-TAG,
          KARAOKE-TAG.
        - DRAWING-CLIP: vector drawing that also carries \clip or
          \iclip. Available as a Single Marker.

   6.5. Cleanup and content
        - COMMENT-BLOCK: comment block embedded in the text.
        - HAS-DIGITS: digits present.
        - HAS-CJK: CJK characters or kana.
        - FULL-ITALIC: entire line in italics.
        - DOUBLE-SPACE: double spaces in the text.
        - EDGE-SPACE: spaces at the start or end of the line.


7. UTILITY TOOLS
________________

Each section offers an independent dropdown. An empty value skips that
section during execution.

7.1. CASE
    - Toggle \an8: toggles the top alignment \an8.
    - Toggle Italics: toggles italics.
    - Uppercase: converts the entire text to uppercase.
    - Lowercase: converts the entire text to lowercase.
    - Title Case: capitalizes each word.
    - Sentence Case: capitalizes the first word of each sentence.
    - Capitalize First: capitalizes the first visible character.
    - Lowercase First: converts the first visible character to
      lowercase.

7.2. PUNCT / TEXT
    - Toggle ¡!: toggles the opening exclamation mark.
    - Toggle ¿?: toggles the opening question mark.
    - Toggle ¡¿?!: toggles both opening signs.
    - Normalize Ellipsis: standardizes ellipsis characters.
    - Add Ellipsis: appends an ellipsis at the end of the line.
    - Erase Leading Ellipsis: removes an ellipsis at the start of the
      line.
    - Erase Inner Ellipsis: removes ellipsis inside the sentence while
      preserving a final ellipsis.
    - Ellipsis to Comma: replaces final ellipsis with a comma.
    - Ellipsis to Period: replaces final ellipsis with a period.
    - Unify Quotes: standardizes quotation marks.
    - Latin Quotes («»): converts quotes to Latin guillemets.
    - Normalize Dashes: standardizes hyphens, en-dashes, and em-dashes.
    - Trim Trailing Spaces: removes trailing spaces.
    - Remove Duplicate Letters: removes consecutive duplicate letters.
    - Add Stutter: inserts stutter formatting in the text.
    - Add Ah Prefix: inserts an "ah" prefix at the start of the
      dialogue.
    - Normalize Stutter: normalizes repeated initials and applies stutter to [TT] lines.

7.3. TAGS / COMMENTS
    - Fold by Identifier: groups lines sharing the same identifier into
      folds. A fold is created only when the group contains two or more
      lines.
    - Extract Tags: moves override tags from the text into the Effect
      field.
    - Reinsert Tags: returns override tags from Effect to the text and
      converts semicolons to commas inside override blocks.
    - Remove Tags: deletes override blocks from the visible dialogue.
    - Merge Tags: merges adjacent override tag blocks, deleting the
      }{ between them ({\an5}{\blur2} becomes {\an5\blur2}). Comment
      blocks and non-adjacent blocks are left untouched.
    - Remove Inline Comments: deletes comment blocks within the text.
    - Extract Actors and Split: extracts actor information from the text.
    - Swap Text and Comments: exchanges visible text with inline comments; override tags remain in place.
    - Delete Comment Lines: deletes lines flagged as comments.
    - Comments to Top: reorders comments to the top of the selection.
    - Comments to Bottom: reorders comments to the bottom of the
      selection.
    - Effects to Top: moves lines with a non-empty Effect to the top of
      the selection while preserving their relative order.

7.4. SMART
    - Bidirectional Snapping: snaps both start and end to the nearest
      keyframe within the configured frame range.
    - Remove Honorifics: wraps Japanese honorifics in {…} comment
      blocks so they stay in the source but disappear from the visual
      render.
    - Caption Clarifier: standardizes caption brackets and indications.
    - Complete Sentences: joins an incomplete line with the next line
      when the next text starts lowercase. Overlaps or non-lowercase
      continuations are marked as [POSSIBLE-JOIN] instead.
    - Erase Blank Lines skips tags, comments, hard spaces and rows
      with Actor, Effect or attached data.
    - Current Frame to Effect: appends the current video-frame number to Effect.
    - Copy Fold: displays ASS event rows from the fold containing the
      first selected line for copying, then selects that fold.

7.5. SPLIT / JOIN
    - Split by Sentence: splits the line by sentence.
    - Split by Comma: splits the line by comma.
    - Pivot \N: shifts the \N break within the line.
    - Remove \N: removes every \N from the line, collapsing whitespace.
    - Join Same Text joins adjacent rows with matching text, style,
      layer, margins, Actor, Effect and attached data.
    - Join Overlaps: joins selected groups whose times overlap,
      expands the kept line to the group bounds, and preserves each
      source text separated by \N.
    - Join Overlap Sentences: joins selected overlapping groups in grid
      order as one sentence, keeps the first grid line as base, and
      extends the end time to the group end.
    - Divide by \N: splits the line on every existing \N break.

7.6. TIME / SORT
    - Copy Times: copies timing from one line to others.
    - Select Time Range: selects lines within a time range.
    - Sort by Text Length: sorts the lines by visible length.
    - Sort by CPS: sorts the lines by reading speed.
    - Sort Odd Even: sorts by the numeric value of the Effect field
      (odd and even).
    - Count CPS: shows the average CPS across the selection.
    - Import Text replaces selected rows in order. Plain text keeps
      the destination times. Complete ASS rows carry their own times.
      Extra rows are inserted after the selection.
    - Kite Timing: applies the Kite Timing algorithm (adaptive lead-in
      and lead-out, chaining, and edge protection) using the values
      from Config.
    - Align to First Start: shifts rows after the first so the second starts
      at the first row start; preserves their relative spacing.
    - Start Snap Back: snaps the start to the previous keyframe.
    - Start Snap Forward: snaps the start to the next keyframe.
    - End Snap Back: snaps the end to the previous keyframe.
    - End Snap Forward: snaps the end to the next keyframe.
    - Add Lead-In Left: moves the start back by the configured step
      (Config → Lead-In / Lead-Out). A neighbour chained at gap 0
      moves its end along to keep the chain; with a positive gap the
      start only advances until it touches the neighbour, never
      overlapping it.
    - Add Lead-In Right: moves the start forward by the configured
      step. A neighbour chained at gap 0 moves its end along to keep
      the chain.
    - Add Lead-Out Left: moves the end back by the configured step.
      A chained next line moves its start along to keep the chain.
    - Add Lead-Out Right: moves the end forward by the configured
      step, pushing the start of a chained next line.
    - Chain Left: extends the start back to the previous line's end
      (creates gap 0), within the configured max distance.
    - Chain Right: extends the end to the next line's start (creates
      gap 0), within the configured max distance.

7.7. KARAOKE
    - Romaji Karaoker (Word → \k): generates word-level romaji karaoke
      with {\k} tags.


8. DATA IMPORT
______________

The import source is the text pasted into the Data Import box. An
empty box skips this section.

   8.1. Import Effects appends nonempty Effect values from overlapping
        rows in pasted order.
   8.2. Import Text appends the text of overlapping rows in pasted order.
   8.3. Import Actor copies the nonempty actor with the greatest overlap.
   8.4. Import Tags uses the source with the greatest positive overlap.
        The first pasted row wins a tie. Matching initial tags and their
        alternatives are replaced. For example, \move replaces \pos.
        Other initial tags, comments, text and inline tags stay in place.
        Imported \t transforms are appended. If the chosen row has no
        initial tags, the destination stays unchanged.
   8.5. Import lines replaces each selected dialogue with the complete
        pasted ASS group. Each copy takes its destination times and
        preserves the source fields, including comments and spaces.
   8.6. Song Sync uses a Comment row on layer 50 as the sync point.
        Use one sync time. The group must start at or after 0 ms.
        Functional effects such as Banner and Scroll stay intact.
   8.7. Same Layers limits the first four actions to matching layers.
   8.8. Text as {...} wraps each addition from Import Text in a comment.


9. TOOLS AND DIRECT BUTTONS
___________________________

   9.1. Text Replacer changes visible text and preserves override tags.
   9.2. mpv QC reads [hh:mm:ss.ms] [Type] Observation {suggested text}.
        The note goes in Effect as [QC: …]. Suggested text goes in a
        comment. Set the matching tolerance in milliseconds.
   9.3. Cleanup removes the selected punctuation, spaces, comments
        and tags.
   9.4. Joinator joins text in grid order and uses the earliest start
        and latest end. Join keeps the first row's initial tags.
        Keep Second needs exactly two rows. Keep Last uses the last
        selected text. No Inner ... removes internal ellipses.
        One Phrase joins sentences with commas and lowercases the next
        initial. It accepts a single row. Check proper names.
   9.5. Final Data takes eight lines in the order shown. Leave a blank
        line for an empty field. Add episode from filename needs a saved
        file with an episode number and a nonempty title.
        Cleanup removes comments, empty dialogue and event data.
        It clears Actor and Effect except for Banner and Scroll.
        Initially transparent text, hard spaces and drawings stay.
        Aegisub may save linked file paths again. Work on a copy.


10. SPLITTING AND SHIFTING
__________________________

Smart → Smart Split uses a Wave2json file. Choose Examinar... to open it
and Recargar onda to reload a changed file. Continuo keeps the outer
times and splits at the midpoint of pauses. Raw trims each phrase to
speech. Choose Dividir and check [CS-*] flags in Effect for uncertain
cuts. Smart Split skips drawings, karaoke and timed animation.

Smart → Smart Break balances width and pauses while keeping line breaks.

Karaoke → Shift Following Lines moves all dialogue rows below the
active row together, including comments. The first starts 100 ms
after the active row ends. Negative times cancel the operation.


11. AUDIO AND KEYFRAMES
_______________________

Open Hephaestus → Automata → Audio. In Timing, use Full Timing to detect
speech and adjust margins and keyframes, Raw Timing for voice boundaries
or Post-Timing to adjust existing times. Lazy uses a waveform. Busy uses
voice and energy signals. Choose Preview timing to review the result
or Manual correction to open the timeline.

To export scene cuts, open Tools → Keyframes and choose Export.
Load the v1 log from the Video menu in Aegisub or use Import log in
Timing. Detect loud lines marks Effect with [SCREAM] and keeps the times.

To export motion for After Effects, use Rhea Signs → Tools →
After Effects Keyframes.


12. CONFIG
__________

Config saves language, Lead-In and Lead-Out steps, Chain distance,
Kite Timing margins and chaining, snapping ranges and Audit Presets.
Adjust voice detection in Hephaestus → Automata → Audio → Timing →
Settings.

Support at https://discord.gg/Egq8us4xZC
]],
    es = [[
CHRONO SUITE · GUÍA DE USO
___________________________

Suite de timing, auditoría, limpieza, importación y utilidades de
edición para Aegisub. La interfaz se compone de un panel principal y
diálogos auxiliares (Cleanup, Joinator, Final Data, Config
y Ayuda). El panel principal opera sobre la selección actual y se
divide en dos columnas: Marcadores de Auditoría (izquierda) y
Utilidades (derecha), con Importar Datos y Herramientas Extra en la
parte inferior. La mayoría de los resultados de auditoría se inscribe
en el campo Effect.


1. PANEL PRINCIPAL
__________________

Elige las secciones y pulsa Ejecutar. Cleanup, Joinator y Final Data
se abren directamente. Aplicar a y Filtro determinan la selección.
La limpieza opcional de Final Data afecta a todo el archivo.

   1.1. Aplicar a: define el subconjunto sobre el que actúan las
        secciones del panel.
   1.2. Filtro: campo de texto o número asociado al criterio de
        Aplicar a.
   1.3. Marcadores de Auditoría: presets, tolerancias, modo de
        keyframe y Marcador único.
   1.4. Utilidades: siete secciones independientes (Caja, Puntuación,
        Tags/Comentarios, Smart, Dividir/Unir, Tiempo/Orden y Karaoke).
   1.5. Importar Datos: importación desde texto pegado en la caja
        correspondiente.
   1.6. Tools: Reemplazar texto y mpv QC. Los demás editores tienen botones.

Un desplegable vacío omite la sección durante la ejecución.


2. APLICAR A / FILTRO
_____________________

   2.1. Toda la selección: utiliza la selección sin filtrar.
   2.2. Por estilo: conserva las líneas cuyo estilo coincide con
        Filtro.
   2.3. Por actor: conserva las líneas cuyo actor coincide con Filtro.
   2.4. Por Effect: conserva las líneas cuyo Effect contiene el texto
        del filtro (coincidencia parcial).
   2.5. Por capa: conserva las líneas cuyo Layer es igual al número
        escrito en Filtro.


3. PRESETS DE AUDITORÍA
_______________________

Cada preset configura las tolerancias indicadas en Config → Presets de
auditoría e inscribe sus marcadores en el campo Effect.

   3.1. Solo finales: contrasta el final de las líneas con keyframes
        cercanos. Inscribe únicamente Miss KF y Twin KF.
   3.2. Solo inicios: equivalente al anterior aplicado al inicio de las
        líneas.
   3.3. Auditoría completa: revisión general de texto, composición,
        timing, CPS, gaps y estructura.
   3.4. Duración: contrasta cada línea con los umbrales Corto y Largo.
   3.5. CPS: revisa velocidad de lectura contra el umbral configurado.
   3.6. Gaps cortos: revisa los espacios entre líneas contra el umbral
        de Gap corto.
   3.7. Gaps largos: revisa los espacios entre líneas contra el umbral
        de Gap largo.
   3.8. Ambos gaps combina las dos revisiones. Para medir los huecos,
        Chrono compara líneas consecutivas por tiempo de inicio dentro
        de la selección filtrada. Marca ambas con el valor en ms.
   3.9. Sobretiempo: marca las líneas que superan la duración máxima
        configurada.


4. CAMPOS NUMÉRICOS DE AUDITORÍA
________________________________

   4.1. Corto (ms) / Largo (ms): umbrales mínimo y máximo de duración.
   4.2. Twin KF (ms): si un borde cae en un fotograma clave, busca
        otro fotograma clave a esta distancia o menos.
   4.3. Miss KF (ms): distancia para identificar omisión de keyframe.
   4.4. Sobretiempo (ms): umbral exclusivo del preset Sobretiempo.
   4.5. CPS mín / CPS máx: rangos de velocidad de lectura.
   4.6. Gap corto (ms) / Gap largo (ms): umbrales de separación entre
        líneas.
   4.7. Ancho máximo (px): ancho visual de la línea utilizado como
        criterio de revisión.


5. MODO Y DIRECCIÓN DE KEYFRAME
_______________________________

   5.1. Modo KF: define el borde contrastado contra los keyframes:
        Solo inicio, Solo final o Ambos.
   5.2. Dir KF: dirección de búsqueda para Near/Missed KF: Atrás,
        Adelante o Ambos. El valor vacío equivale a Atrás.
   5.3. Sello Keyframe: opción independiente que inscribe START-ON-KF
        o END-ON-KF cuando el borde coincide con un keyframe.
   5.4. Marcar continuas (0 ms): incluye los gaps de cero milisegundos
        en la revisión.
   5.5. Ignorar gap en KF: omite los gaps cuyo borde coincide con un
        keyframe.
   5.6. Limpiar marcadores previos quita solo las marcas de auditoría.

Twin KF y Miss KF ignoran el fotograma clave del otro extremo de
la misma línea, tanto en los presets como en los rangos manuales.

Config → Marcadores de auditoría ofrece dos opciones desactivadas
por defecto.
   - Vaciar Effect antes de marcar borra todo el campo una sola vez,
     antes de las utilidades y la importación. También elimina las
     instrucciones de karaoke, Banner y Scroll en líneas sin marcas.
   - Subir las líneas marcadas por tiempo de inicio coloca primero
     las coincidencias de esta revisión dentro de la selección
     filtrada. Las demás conservan su orden relativo.


6. MARCADOR ÚNICO
_________________

Anula el preset elegido y ejecuta una sola comprobación. Su etiqueta se
inscribe en Effect.

   6.1. Numeración e identificación
        - Number Effects: numeración correlativa (1, 2, 3...).
        - Add Identifier: identificador único de 14 dígitos por línea.

   6.2. Texto y puntuación
        - UPPERCASE: línea íntegramente en mayúsculas.
        - THREE-LINES: línea con tres renglones visibles.
        - NO-END-PUNCT: línea sin puntuación final.
        - FINAL-COMMA: línea terminada en coma.
        - UNPAIRED-PUNCT: signos de puntuación sin contraparte.
        - STRONG-EXCL: signo de exclamacion visible ("¡", "!" o
          variante fullwidth).
        - STRONG-QUEST: palabra con "¿" de apertura y "?" de cierre.
        - MIXED-EMPHASIS: palabra con dos aperturas (¡¿) o dos
          cierres (?!).
        - SEMICOLON: línea con ";".
        - STUTTER: palabra con el patrón X-X (misma letra repetida
          con guion).

   6.3. Composición y estructura
        - SHORT-LAST-LINE: última línea visualmente corta.
        - BROKEN-TAG: bloque de override vacío o malformado.
        - OVERLAP: solapamiento con otra línea.
        - DEFAULT-STYLE: línea con estilo Default.
        - ITALIC-ERROR: incoherencia en el uso de cursivas.
        - PARENTHESES: paréntesis sin contraparte.
        - NAME-PREFIX: prefijo de nombre detectado.
        - MULTI-SENTENCE: varias oraciones en una misma línea.

   6.4. Presencia de override tags
        - LINE-BREAK, POSITION-TAG, CLIP-TAG, FADE-TAG, TRANSFORM-TAG,
          KARAOKE-TAG.
        - DRAWING-CLIP: dibujo vectorial que además lleva \clip o
          \iclip. Disponible como Marcador único.

   6.5. Limpieza y contenido
        - COMMENT-BLOCK: bloque de comentario en el texto.
        - HAS-DIGITS: presencia de dígitos.
        - HAS-CJK: caracteres CJK o kana.
        - FULL-ITALIC: línea íntegramente en cursiva.
        - DOUBLE-SPACE: espacios dobles en el texto.
        - EDGE-SPACE: espacios al inicio o al final.


7. UTILIDADES
_____________

Cada sección ofrece un desplegable independiente. El valor vacío omite
la sección durante la ejecución.

7.1. CAJA
    - Toggle \an8: alterna la posición superior \an8.
    - Toggle Italics: alterna cursiva.
    - Uppercase: conversión total a mayúsculas.
    - Lowercase: conversión total a minúsculas.
    - Title Case: capitalización por palabra.
    - Sentence Case: capitalización por oración.
    - Capitalize First: capitaliza el primer carácter visible.
    - Lowercase First: convierte el primer carácter visible a
      minúscula.

7.2. PUNTUACIÓN / TEXTO
    - Toggle ¡!: alterna el signo de exclamación de apertura.
    - Toggle ¿?: alterna el signo de interrogación de apertura.
    - Toggle ¡¿?!: alterna ambos signos de apertura.
    - Normalize Ellipsis: unifica los puntos suspensivos.
    - Add Ellipsis: añade puntos suspensivos al final de la línea.
    - Erase Leading Ellipsis: elimina puntos suspensivos iniciales.
    - Erase Inner Ellipsis: elimina puntos suspensivos internos y
      conserva los finales.
    - Ellipsis to Comma: sustituye puntos suspensivos finales por coma.
    - Ellipsis to Period: sustituye puntos suspensivos finales por
      punto.
    - Unify Quotes: unifica comillas.
    - Latin Quotes («»): convierte las comillas a guillemets latinos.
    - Normalize Dashes: normaliza guiones y rayas.
    - Trim Trailing Spaces: elimina espacios finales.
    - Remove Duplicate Letters: elimina letras consecutivas repetidas.
    - Add Stutter: inserta tartamudeo.
    - Add Ah Prefix: añade el prefijo "ah" al inicio del diálogo.
    - Normalize Stutter normaliza las iniciales repetidas y aplica
      tartamudeo a las líneas con [TT].

7.3. TAGS / COMENTARIOS
    - Fold by Identifier: agrupa en folds las líneas que comparten un
      identificador. El fold se crea cuando el grupo tiene dos o más
      líneas.
    - Extract Tags: traslada los override tags desde el texto al campo
      Effect.
    - Reinsert Tags: devuelve los tags desde Effect al texto y
      normaliza los signos de punto y coma como coma dentro de los
      bloques de override.
    - Remove Tags: elimina los bloques de override del diálogo
      visible.
    - Merge Tags: une bloques de override contiguos borrando el }{
      entre ellos ({\an5}{\blur2} pasa a {\an5\blur2}). Respeta los
      bloques de comentario y los no contiguos.
    - Remove Inline Comments: elimina los bloques de comentario dentro del
      texto.
    - Extract Actors and Split: procesa información de actor a partir del texto.
    - Swap Text and Comments: intercambia texto visible y comentarios internos; conserva los tags.
    - Delete Comment Lines: elimina las líneas marcadas como
      comentario.
    - Comments to Top: reordena los comentarios al inicio de la
      selección.
    - Comments to Bottom: reordena los comentarios al final de la
      selección.
    - Effects to Top: sube las líneas con Effect no vacío al inicio de
      la selección conservando el orden relativo.

7.4. SMART
    - Bidirectional Snapping: ajusta inicio y final al keyframe más
      próximo dentro del rango configurado en frames.
    - Remove Honorifics: envuelve los honoríficos japoneses en
      bloques de comentario {…} para que permanezcan en la fuente
      pero desaparezcan visualmente.
    - Caption Clarifier: normaliza acotaciones de subtitulado.
    - Complete Sentences: une una línea incompleta con la siguiente
      cuando el texto posterior empieza en minúscula. Los solapes o
      continuaciones sin minúscula se marcan como [POSSIBLE-JOIN].
    - Erase Blank Lines conserva etiquetas, comentarios, espacios
      duros y filas con Actor, Effect o datos adjuntos.
    - Current Frame to Effect: inscribe en Effect el número de frame
      actual del vídeo, sin borrar el contenido previo.
    - Copy Fold: muestra las filas ASS del fold de la primera línea
      seleccionada para copiarlas y selecciona ese grupo.

7.5. DIVIDIR / UNIR
    - Split by Sentence: divide la línea por oraciones.
    - Split by Comma: divide la línea por comas.
    - Pivot \N: desplaza el salto \N dentro de la línea.
    - Remove \N: elimina todos los \N de la línea y compacta espacios.
    - Join Same Text une filas contiguas si coinciden texto, estilo,
      capa, márgenes, Actor, Effect y datos adjuntos.
    - Join Overlaps: une grupos seleccionados cuyos tiempos se solapan,
      expande la línea conservada a los límites del grupo y mantiene
      cada texto separado por \N.
    - Join Overlap Sentences: une grupos seleccionados solapados en
      orden del grid como una sola frase, conserva la primera línea del
      grid como base y extiende el final al cierre del grupo.
    - Divide by \N: divide la línea por cada \N existente.

7.6. TIEMPO / ORDEN
    - Copy Times: copia los tiempos de una línea a otras.
    - Select Time Range: selecciona líneas comprendidas en un rango.
    - Sort by Text Length: ordena las líneas por longitud.
    - Sort by CPS: ordena las líneas por velocidad de lectura.
    - Sort Odd Even: ordena por valor numérico del Effect (impares y
      pares).
    - Count CPS: muestra el promedio de CPS sobre la selección.
    - Import Text reemplaza las filas seleccionadas en orden. El texto
      simple conserva los tiempos de destino. Las filas ASS completas
      aportan sus tiempos. Las filas extra se insertan al final de la
      selección.
    - Kite Timing: aplica el algoritmo Kite Timing (lead-in y lead-out
      adaptativos, encadenado y protección de bordes) según los
      valores definidos en Config.
    - Align to First Start: desplaza desde la segunda fila para que empiece
      en el inicio de la primera; conserva las distancias relativas.
    - Start Snap Back: ajusta el inicio al keyframe anterior.
    - Start Snap Forward: ajusta el inicio al keyframe siguiente.
    - End Snap Back: ajusta el final al keyframe anterior.
    - End Snap Forward: ajusta el final al keyframe siguiente.
    - Add Lead-In Left: adelanta el inicio hacia la izquierda por el
      paso configurado (Config → Lead-In / Lead-Out). Si hay una
      vecina encadenada con gap 0, su final se mueve junto con el
      inicio para mantener la cadena; si el gap es positivo, el inicio
      solo avanza hasta tocar a la vecina (gap 0), nunca la solapa.
    - Add Lead-In Right: mueve el inicio hacia la derecha por el paso
      configurado. Si hay una vecina encadenada con gap 0, su final se
      mueve junto para mantener la cadena.
    - Add Lead-Out Left: mueve el final hacia la izquierda por el paso
      configurado. La siguiente línea encadenada mueve su inicio para
      mantener la cadena.
    - Add Lead-Out Right: mueve el final hacia la derecha por el paso
      configurado, empujando el inicio de la siguiente línea si está
      encadenada.
    - Chain Left: extiende el inicio hasta el final de la línea
      anterior (crea gap 0), dentro de la distancia máxima
      configurada.
    - Chain Right: extiende el final hasta el inicio de la línea
      siguiente (crea gap 0), dentro de la distancia máxima
      configurada.

7.7. KARAOKE
    - Romaji Karaoker (Word → \k): genera karaoke simple por palabra
      en romaji con etiquetas {\k}.


8. IMPORTAR DATOS
_________________

La importación toma como fuente el texto pegado en la caja. La caja
vacía omite esta sección.

   8.1. Import Effects añade los valores no vacíos de Effect de las
        líneas que se solapan, en el orden en que se pegaron.
   8.2. Import Text añade el texto de las líneas que se solapan en ese
        mismo orden.
   8.3. Import Actor copia el actor de la línea con mayor solapamiento
        entre las que tienen actor.
   8.4. Import Tags usa la línea de mayor solapamiento positivo.
        En caso de empate, gana la primera que se pegó. Sustituye las
        etiquetas iniciales coincidentes y sus alternativas. Por ejemplo,
        \move sustituye a \pos. Conserva las otras etiquetas iniciales,
        los comentarios, el texto y las etiquetas intermedias. Añade las
        transformaciones \t. Si la línea elegida no tiene etiquetas
        iniciales, el destino queda intacto.
   8.5. Importar líneas sustituye cada diálogo seleccionado por el grupo
        ASS completo. Cada copia toma los tiempos de su destino y conserva
        los campos de origen, incluidos los comentarios y los espacios.
   8.6. Song Sync usa una línea Comment de capa 50 como referencia.
        Usa un único tiempo de sincronía. El grupo debe empezar en
        0 ms o después. Conserva efectos como Banner y Scroll.
   8.7. Same Layers limita las cuatro primeras acciones a la misma capa.
   8.8. Texto en {...} encierra en un comentario cada texto que añade
        Import Text.


9. HERRAMIENTAS Y BOTONES DIRECTOS
__________________________________

   9.1. Text Replacer modifica el texto visible y conserva las etiquetas.
   9.2. mpv QC lee [hh:mm:ss.ms] [Tipo] Observación {sugerencia}.
        Escribe la nota en Effect como [QC: …] y añade la sugerencia
        como comentario en el texto. La tolerancia se expresa en ms.
   9.3. Cleanup retira los signos, espacios, comentarios y etiquetas
        que elijas.
   9.4. Joinator une el texto en el orden de la lista y abarca desde
        el primer inicio hasta el último final. Unir conserva las
        etiquetas iniciales de la primera fila. Conservar segunda
        requiere dos filas. Conservar última usa el último texto.
        Sin ... internos elimina los puntos suspensivos intermedios.
        Una frase une oraciones con comas y pasa la inicial siguiente
        a minúscula. Admite una sola fila. Revisa los nombres propios.
   9.5. Final Data admite ocho líneas en el orden indicado. Deja una
        línea en blanco por cada campo vacío. Añadir episodio desde
        el nombre del archivo requiere un título y un archivo guardado
        con número de episodio. Limpiar todo el archivo de subtítulos
        quita comentarios, diálogos vacíos y datos de los eventos.
        Vacía Actor y Effect, salvo los efectos Banner y Scroll.
        Conserva texto inicialmente transparente, espacios duros
        y dibujos. Aegisub puede volver a guardar las rutas de los
        archivos vinculados. Trabaja en una copia.


10. DIVISIÓN Y DESPLAZAMIENTO
_____________________________

En Smart → Smart Split, pulsa Examinar... para elegir el archivo JSON
de Wave2json. Marca Recargar onda si cambió su contenido. Continuo
conserva los extremos y corta en el centro de las pausas. Raw ajusta
cada frase a la voz. Pulsa Dividir y revisa las marcas [CS-*] en
Effect para localizar cortes dudosos. Smart Split omite dibujos,
karaoke y animaciones temporales.

Smart → Smart Break equilibra el ancho y las pausas sin alterar los
saltos existentes.

Karaoke → Shift Following Lines desplaza en bloque los diálogos que
están debajo de la línea activa, incluidos los comentarios. El primero
empieza 100 ms después del final de la línea activa. Si algún tiempo
quedara en negativo, la operación se cancela.


11. AUDIO Y FOTOGRAMAS CLAVE
____________________________

Abre Hephaestus → Automata → Audio. En Timing, Full Timing detecta la
voz y ajusta márgenes y fotogramas clave. Raw Timing usa los límites
de voz. Post-Timing ajusta los tiempos existentes. Lazy usa una forma
de onda y Busy usa señales de voz y energía. Pulsa Preview timing
para revisar los cambios o Manual correction para abrir la línea de
tiempo.

Para exportar los cortes de escena, elige Tools → Keyframes y pulsa
Export. Abre el registro v1 desde el menú Vídeo de Aegisub o elige
Import log en Timing. Detect loud lines añade [SCREAM] en Effect sin
cambiar los tiempos.

Para exportar movimiento a After Effects, abre Rhea Signs → Tools →
After Effects Keyframes.


12. CONFIG
__________

Config guarda el idioma, los pasos de Lead-In y Lead-Out, la distancia
de Chain, los márgenes y el encadenado de Kite Timing, los intervalos
de ajuste y los preajustes de revisión. Para configurar la detección
de voz, abre Hephaestus → Automata → Audio → Timing → Settings.

Soporte en https://discord.gg/Egq8us4xZC
]],
    pt = [[
CHRONO SUITE · GUIA DE USO
___________________________

Conjunto de timing, auditoria, limpeza, importação e utilidades de
edição para o Aegisub. A interface é composta por um painel principal
e diálogos auxiliares (Cleanup, Joinator, Final Data,
Config e Ajuda). O painel principal opera sobre a seleção atual e se
divide em duas colunas: Marcadores de Auditoria (esquerda) e
Utilidades (direita), com Importar Dados e Ferramentas Extras na
parte inferior. A maior parte dos resultados de auditoria é escrita
no campo Effect.


1. PAINEL PRINCIPAL
___________________

Escolha as seções e clique em Executar. Cleanup, Joinator e Final Data
abrem diretamente. Aplicar em e Filtro definem a seleção. A limpeza
opcional do Final Data afeta o arquivo inteiro.

   1.1. Aplicar em: define o subconjunto sobre o qual as seções do
        painel atuam.
   1.2. Filtro: campo de texto ou número associado ao critério de
        Aplicar em.
   1.3. Marcadores de Auditoria: presets, tolerâncias, modo de
        keyframe e Marcador único.
   1.4. Utilidades: sete seções independentes (Caixa, Pont/Texto,
        Tags/Comentários, Smart, Dividir/Unir, Tempo/Ordem e Karaokê).
   1.5. Importar Dados: importação a partir de texto colado na caixa
        correspondente.
   1.6. Tools: Substituir texto e mpv QC. Os outros editores têm botões.

Um dropdown vazio salta sua seção durante a execução.


2. APLICAR EM / FILTRO
______________________

   2.1. Toda a seleção: usa a seleção sem filtrar.
   2.2. Por estilo: mantém as linhas cujo estilo coincide com Filtro.
   2.3. Por ator: mantém as linhas cujo ator coincide com Filtro.
   2.4. Por Effect: mantém as linhas cujo Effect contém o texto do
        filtro (coincidência parcial).
   2.5. Por camada: mantém as linhas cujo Layer é igual ao número
        escrito em Filtro.


3. PRESETS DE AUDITORIA
_______________________

Cada preset aplica as tolerâncias definidas em Config → Presets de
auditoria e inscreve seus marcadores no campo Effect.

   3.1. Só finais: verifica o fim das linhas contra keyframes
        próximos. Inscreve apenas Miss KF e Twin KF.
   3.2. Só inícios: verificação equivalente aplicada ao início das
        linhas.
   3.3. Auditoria completa: revisão geral de texto, composição,
        timing, CPS, gaps e estrutura.
   3.4. Duração: verifica cada linha contra os limites Curto e Longo.
   3.5. CPS: verifica a velocidade de leitura contra o máximo
        configurado.
   3.6. Gaps curtos: verifica os espaços entre linhas contra o limite
        de Gap curto.
   3.7. Gaps longos: verifica os espaços entre linhas contra o limite
        de Gap longo.
   3.8. Ambos gaps combina as duas verificações. Para medir os
        intervalos, o Chrono compara linhas consecutivas por tempo
        de início na seleção filtrada. Marca as duas com o valor em ms.
   3.9. Sobretempo: marca as linhas que ultrapassam a duração máxima
        configurada.


4. CAMPOS NUMÉRICOS DE AUDITORIA
________________________________

   4.1. Curto (ms) / Longo (ms): limites mínimo e máximo de duração.
   4.2. Twin KF (ms): se uma borda coincide com um quadro-chave,
        procura outro quadro-chave dentro dessa distância.
   4.3. Miss KF (ms): distância para identificar omissão de keyframe.
   4.4. Sobretempo (ms): limite exclusivo do preset Sobretempo.
   4.5. Min CPS / Max CPS: faixa de velocidade de leitura.
   4.6. Gap curto (ms) / Gap longo (ms): limites de separação entre
        linhas.
   4.7. Largura máx (px): largura visual da linha usada como critério
        de revisão.


5. MODO E DIREÇÃO DE KEYFRAME
_____________________________

   5.1. Modo KF: define a borda verificada contra os keyframes: Só
        início, Só final ou Ambos.
   5.2. Dir KF: direção de busca para Near/Missed KF: Para trás,
        Para frente ou Ambos. O valor vazio equivale a Para trás.
   5.3. Selo de Keyframe: opção independente que inscreve START-ON-KF
        ou END-ON-KF quando a borda coincide com um keyframe.
   5.4. Marcar contínuas (0 ms): inclui os gaps de zero milissegundos
        na revisão.
   5.5. Ignorar gap em KF: descarta os gaps cuja borda coincide com
        um keyframe.
   5.6. Limpar marcadores anteriores remove apenas as marcas de auditoria.

Twin KF e Miss KF ignoram o quadro-chave da outra extremidade da
mesma linha, tanto nos presets quanto nos intervalos manuais.

Config → Marcadores de auditoria tem duas opções desativadas por padrão.
   - Limpar Effect antes de marcar apaga todo o campo uma única vez,
     antes dos utilitários e da importação. Também remove os comandos
     de karaokê, Banner e Scroll, mesmo nas linhas sem marcas.
   - Linhas marcadas no topo, por ordem de início coloca as linhas
     marcadas nesta revisão no início da seleção filtrada.
     As demais mantêm a ordem relativa.


6. MARCADOR ÚNICO
_________________

Anula o preset escolhido e executa uma única verificação. Sua
etiqueta é inscrita no campo Effect.

   6.1. Numeração e identificação
        - Number Effects: numeração sequencial (1, 2, 3...).
        - Add Identifier: identificador único de 14 dígitos por linha.

   6.2. Texto e pontuação
        - UPPERCASE: linha inteira em maiúsculas.
        - THREE-LINES: linha exibida em três fileiras.
        - NO-END-PUNCT: linha sem pontuação final.
        - FINAL-COMMA: linha terminada em vírgula.
        - UNPAIRED-PUNCT: sinais de pontuação sem contraparte.
        - STRONG-EXCL: sinal de exclamação visível ("¡", "!" ou
          variante fullwidth).
        - STRONG-QUEST: palavra com "¿" de abertura e "?" de
          fechamento.
        - MIXED-EMPHASIS: palavra com duas aberturas (¡¿) ou dois
          fechamentos (?!).
        - SEMICOLON: linha contém ";".
        - STUTTER: palavra com o padrão X-X (mesma letra repetida com
          hífen).

   6.3. Composição e estrutura
        - SHORT-LAST-LINE: última linha visualmente curta.
        - BROKEN-TAG: bloco de override vazio ou malformado.
        - OVERLAP: sobreposição com outra linha.
        - DEFAULT-STYLE: linha com estilo Default.
        - ITALIC-ERROR: inconsistência no uso de itálico.
        - PARENTHESES: parênteses sem contraparte.
        - NAME-PREFIX: prefixo de nome detectado.
        - MULTI-SENTENCE: mais de uma frase em uma mesma linha.

   6.4. Presença de override tags
        - LINE-BREAK, POSITION-TAG, CLIP-TAG, FADE-TAG, TRANSFORM-TAG,
          KARAOKE-TAG.
        - DRAWING-CLIP: desenho vetorial que também traz \clip ou
          \iclip. Disponível como Marcador único.

   6.5. Limpeza e conteúdo
        - COMMENT-BLOCK: bloco de comentário embutido no texto.
        - HAS-DIGITS: presença de dígitos.
        - HAS-CJK: caracteres CJK ou kana.
        - FULL-ITALIC: linha inteira em itálico.
        - DOUBLE-SPACE: espaços duplos no texto.
        - EDGE-SPACE: espaços no início ou no final.


7. UTILIDADES
_____________

Cada seção oferece um dropdown independente. O valor vazio salta a
seção durante a execução.

7.1. CAIXA
    - Toggle \an8: alterna o alinhamento superior \an8.
    - Toggle Italics: alterna itálico.
    - Uppercase: converte todo o texto para maiúsculas.
    - Lowercase: converte todo o texto para minúsculas.
    - Title Case: capitaliza cada palavra.
    - Sentence Case: capitaliza a primeira palavra de cada frase.
    - Capitalize First: capitaliza o primeiro caractere visível.
    - Lowercase First: converte o primeiro caractere visível para
      minúscula.

7.2. PONTUAÇÃO / TEXTO
    - Toggle ¡!: alterna o sinal de exclamação de abertura.
    - Toggle ¿?: alterna o sinal de interrogação de abertura.
    - Toggle ¡¿?!: alterna ambos os sinais de abertura.
    - Normalize Ellipsis: unifica as reticências.
    - Add Ellipsis: adiciona reticências no final da linha.
    - Erase Leading Ellipsis: remove reticências iniciais.
    - Erase Inner Ellipsis: remove reticências internas e conserva as
      finais.
    - Ellipsis to Comma: substitui reticências finais por vírgula.
    - Ellipsis to Period: substitui reticências finais por ponto.
    - Unify Quotes: unifica as aspas.
    - Latin Quotes («»): converte as aspas para guillemets latinos.
    - Normalize Dashes: padroniza hifens, travessões e meias-riscas.
    - Trim Trailing Spaces: remove espaços finais.
    - Remove Duplicate Letters: remove letras consecutivas repetidas.
    - Add Stutter: insere gagueira no texto.
    - Add Ah Prefix: insere o prefixo "ah" no início do diálogo.
    - Normalize Stutter: normaliza iniciais repetidas e aplica gagueira a linhas [TT].

7.3. TAGS / COMENTÁRIOS
    - Fold by Identifier: agrupa em folds as linhas que compartilham
      um identificador. O fold é criado quando o grupo contém duas
      ou mais linhas.
    - Extract Tags: move os override tags do texto para o campo
      Effect.
    - Reinsert Tags: devolve os tags do Effect ao texto e normaliza
      os pontos e vírgulas como vírgulas dentro dos blocos de
      override.
    - Remove Tags: apaga os blocos de override do diálogo visível.
    - Merge Tags: une blocos de override contíguos apagando o }{
      entre eles ({\an5}{\blur2} vira {\an5\blur2}). Preserva os
      blocos de comentário e os não contíguos.
    - Remove Inline Comments: apaga os blocos de comentário dentro do texto.
    - Extract Actors and Split: extrai informação de ator a partir do texto.
    - Swap Text and Comments: troca texto visível e comentários internos; preserva as tags.
    - Delete Comment Lines: apaga as linhas marcadas como comentário.
    - Comments to Top: reordena os comentários ao início da seleção.
    - Comments to Bottom: reordena os comentários ao final da
      seleção.
    - Effects to Top: sobe as linhas com Effect não vazio ao início
      da seleção, preservando a ordem relativa.

7.4. SMART
    - Bidirectional Snapping: ajusta início e fim ao keyframe mais
      próximo dentro do alcance configurado em frames.
    - Remove Honorifics: envolve os honoríficos japoneses em blocos
      de comentário {…} para que permaneçam na fonte mas desapareçam
      visualmente.
    - Caption Clarifier: padroniza indicações de legendagem.
    - Complete Sentences: une uma linha incompleta com a seguinte
      quando o texto posterior começa em minúscula. Sobreposições ou
      continuações sem minúscula são marcadas como [POSSIBLE-JOIN].
    - Erase Blank Lines preserva tags, comentários, espaços fixos e
      linhas com Actor, Effect ou dados anexos.
    - Current Frame to Effect: inscreve em Effect o número de frame
      atual do vídeo, sem apagar o conteúdo anterior.
    - Copy Fold: mostra as linhas ASS do fold da primeira linha
      selecionada para copiar e seleciona esse grupo.

7.5. DIVIDIR / UNIR
    - Split by Sentence: divide a linha por frase.
    - Split by Comma: divide a linha por vírgula.
    - Pivot \N: desloca a quebra \N dentro da linha.
    - Remove \N: remove todos os \N da linha e compacta espaços.
    - Join Same Text une linhas vizinhas com texto, estilo, camada,
      margens, Actor, Effect e dados anexos iguais.
    - Join Overlaps: une grupos selecionados cujos tempos se sobrepõem,
      expande a linha preservada aos limites do grupo e mantém cada
      texto separado por \N.
    - Join Overlap Sentences: une grupos selecionados sobrepostos em
      ordem da grade como uma só frase, preserva a primeira linha da
      grade como base e estende o fim ao encerramento do grupo.
    - Divide by \N: divide a linha em cada \N existente.

7.6. TEMPO / ORDEM
    - Copy Times: copia os tempos de uma linha para outras.
    - Select Time Range: seleciona linhas dentro de um intervalo.
    - Sort by Text Length: ordena as linhas por comprimento.
    - Sort by CPS: ordena as linhas por velocidade de leitura.
    - Sort Odd Even: ordena pelo valor numérico do Effect (ímpares e
      pares).
    - Count CPS: mostra o CPS médio da seleção.
    - Import Text substitui as linhas selecionadas na ordem da lista.
      O texto simples mantém os tempos de destino. Linhas ASS completas
      trazem seus próprios tempos. As linhas extras entram após a seleção.
    - Kite Timing: aplica o algoritmo Kite Timing (lead-in e
      lead-out adaptativos, encadeamento e proteção de bordas) com
      os valores de Config.
    - Align to First Start: desloca desde a segunda linha para começar
      no início da primeira, mantendo as distâncias relativas.
    - Start Snap Back: ajusta o início ao keyframe anterior.
    - Start Snap Forward: ajusta o início ao keyframe seguinte.
    - End Snap Back: ajusta o fim ao keyframe anterior.
    - End Snap Forward: ajusta o fim ao keyframe seguinte.
    - Add Lead-In Left: antecipa o início para a esquerda pelo passo
      configurado (Config → Lead-In / Lead-Out). Se houver uma
      vizinha encadeada com gap 0, o fim dela se move junto para
      manter a cadeia; com gap positivo, o início só avança até tocar
      a vizinha (gap 0), nunca a sobrepõe.
    - Add Lead-In Right: move o início para a direita pelo passo
      configurado. Se houver uma vizinha encadeada com gap 0, o fim
      dela se move junto para manter a cadeia.
    - Add Lead-Out Left: move o fim para a esquerda pelo passo
      configurado. A próxima linha encadeada move o início para
      manter a cadeia.
    - Add Lead-Out Right: move o fim para a direita pelo passo
      configurado, empurrando o início da linha seguinte se estiver
      encadeada.
    - Chain Left: estende o início até o fim da linha anterior (cria
      gap 0), dentro da distância máxima configurada.
    - Chain Right: estende o fim até o início da linha seguinte (cria
      gap 0), dentro da distância máxima configurada.

7.7. KARAOKÊ
    - Romaji Karaoker (Word → \k): gera karaokê simples por palavra
      em romaji com tags {\k}.


8. IMPORTAR DADOS
_________________

A importação toma como fonte o texto colado na caixa de Importar
Dados. A caixa vazia salta esta seção.

   8.1. Import Effects acrescenta os valores não vazios de Effect das
        linhas sobrepostas na ordem em que foram coladas.
   8.2. Import Text acrescenta o texto das linhas sobrepostas nessa ordem.
   8.3. Import Actor copia o ator da linha com a maior sobreposição
        entre as que têm ator.
   8.4. Import Tags usa a linha com a maior sobreposição positiva.
        Em caso de empate, vale a primeira linha colada. Substitui as
        tags iniciais correspondentes e suas alternativas. Por exemplo,
        \move substitui \pos. Mantém as demais tags iniciais, comentários,
        texto e tags intermediárias. Acrescenta as transformações \t.
        Se a linha escolhida não tiver tags iniciais, o destino fica
        intacto.
   8.5. Importar linhas substitui cada diálogo selecionado pelo grupo
        ASS completo. Cada cópia usa os tempos de destino e preserva
        os campos de origem, inclusive comentários e espaços.
   8.6. Song Sync usa uma linha Comment na camada 50 como referência.
        Use um único tempo de sincronia. O grupo deve começar em
        0 ms ou depois. Preserva efeitos como Banner e Scroll.
   8.7. Same Layers limita as quatro primeiras ações à mesma camada.
   8.8. Texto em {...} coloca cada texto acrescentado por Import Text
        em um bloco de comentário.


9. FERRAMENTAS E BOTÕES DIRETOS
_______________________________

   9.1. Text Replacer altera o texto visível e mantém as tags.
   9.2. mpv QC lê [hh:mm:ss.ms] [Tipo] Observação {sugestão}. A nota
        aparece em Effect como [QC: …] e a sugestão entra no texto
        como comentário. A tolerância é definida em milissegundos.
   9.3. Cleanup remove a pontuação, os espaços, comentários e tags
        que você selecionar.
   9.4. Joinator une o texto na ordem da lista, do primeiro início
        ao último fim. Unir mantém as tags iniciais da primeira linha.
        Manter segunda exige duas linhas. Manter última usa o último
        texto. Sem ... internos remove as reticências internas.
        Uma frase une orações com vírgulas e põe a inicial seguinte
        em minúscula. Aceita uma só linha. Confira os nomes próprios.
   9.5. Final Data aceita oito linhas na ordem indicada. Deixe uma linha
        em branco para cada campo vazio. Adicionar episódio pelo nome do
        arquivo exige um título e um arquivo salvo com número de episódio.
        A limpeza remove comentários, diálogos vazios e dados extras
        dos eventos. Limpa Actor e Effect, exceto Banner e Scroll.
        Preserva texto inicialmente transparente, espaços fixos e
        desenhos. O Aegisub pode voltar a salvar os caminhos dos
        arquivos vinculados. Trabalhe em uma cópia.


10. DIVISÃO E DESLOCAMENTO
__________________________

Em Smart → Smart Split, clique em Examinar... para escolher o arquivo
JSON do Wave2json. Marque Recargar onda se o conteúdo mudou. Continuo
mantém os limites externos e divide no meio das pausas. Raw ajusta
cada frase à fala. Clique em Dividir e confira as marcas [CS-*] em
Effect para localizar cortes incertos. Smart Split ignora desenhos,
karaokê e animações temporais.

Smart → Smart Break equilibra a largura e as pausas e preserva as
quebras de linha existentes.

Karaoke → Shift Following Lines desloca em bloco os diálogos abaixo da
linha ativa, inclusive comentários. O primeiro começa 100 ms após o fim
da linha ativa. Se algum tempo ficar negativo, a operação é cancelada.


11. ÁUDIO E QUADROS-CHAVE
_________________________

Abra Hephaestus → Automata → Audio. Em Timing, Full Timing detecta
a fala e ajusta margens e quadros-chave. Raw Timing usa os limites da
fala. Post-Timing ajusta os tempos existentes. Lazy usa a forma de
onda e Busy usa sinais de voz e energia. Clique em Preview timing
para conferir os ajustes ou em Manual correction para abrir a linha
do tempo.

Para exportar os cortes de cena, escolha Tools → Keyframes e clique
em Export. Abra o arquivo v1 pelo menu Vídeo do Aegisub ou escolha
Import log em Timing. Detect loud lines marca Effect com [SCREAM]
sem alterar os tempos.

Para exportar movimento para o After Effects, abra Rhea Signs →
Tools → After Effects Keyframes.


12. CONFIG
__________

Config salva o idioma, os passos de Lead-In e Lead-Out, a distância
de Chain, as margens e o encadeamento de Kite Timing, os intervalos
de ajuste e as predefinições de revisão. Para configurar a detecção
de voz, abra Hephaestus → Automata → Audio → Timing → Settings.

Suporte em https://discord.gg/Egq8us4xZC
]],
}
local function showHelp()
    aegisub.dialog.display({{class="textbox", text=(suiteHelp[currentLang] or suiteHelp.en), x=0, y=0, width=45, height=25}}, {L("help_btn_close")})
end

local function showConfigDialog()
    resolveConfig()
    local cfgUi = {
        language = UI.options({"en","es","pt"}, currentConfig.language),
    }
    local dlg = {
        { class="label", label=L("cfg_lbl_language"), x=0, y=0, width=2, height=1 },
        { class="dropdown", name="language", items=cfgUi.language.items, value=cfgUi.language.value, x=2, y=0, width=2, height=1 },
        { class="label", label=L("cfg_lbl_leadutil"), x=0, y=1, width=4, height=1 },
        { class="label", label=L("cfg_lbl_lead_step"), x=0, y=2, width=1, height=1 },
        { class="intedit", name="lead_step_ms", value=currentConfig.lead_step_ms, x=1, y=2, width=1, min=1 },
        { class="label", label=L("cfg_lbl_chain_cap"), x=2, y=2, width=1, height=1 },
        { class="intedit", name="chain_max_ms", value=currentConfig.chain_max_ms, x=3, y=2, width=1, min=0 },
        { class="label", label=L("cfg_lbl_kite"), x=0, y=3, width=4, height=1 },
        { class="intedit", name="kt_lead_in_base", value=currentConfig.kt_lead_in_base, x=0, y=4, width=1, min=0 },
        { class="intedit", name="kt_lead_in_max", value=currentConfig.kt_lead_in_max, x=1, y=4, width=1, min=0 },
        { class="intedit", name="kt_lead_out_base", value=currentConfig.kt_lead_out_base, x=2, y=4, width=1, min=0 },
        { class="intedit", name="kt_lead_out_max", value=currentConfig.kt_lead_out_max, x=3, y=4, width=1, min=0 },
        { class="intedit", name="kt_lead_out_chain", value=currentConfig.kt_lead_out_chain, x=0, y=5, width=1, min=0 },
        { class="intedit", name="kt_chain_gap_max", value=currentConfig.kt_chain_gap_max, x=1, y=5, width=1, min=0 },
        { class="label", label=L("cfg_lbl_bidir"), x=0, y=6, width=4, height=1 },
        { class="label", label=L("cfg_lbl_bidir_snap"), x=0, y=7, width=2, height=1 },
        { class="intedit", name="bidir_snap_f", value=currentConfig.bidir_snap_f, x=2, y=7, width=1, min=0 },
        { class="label", label=L("cfg_lbl_snap_protect"), x=0, y=8, width=2, height=1 },
        { class="intedit", name="edge_snap_protect_ms", value=currentConfig.edge_snap_protect_ms, x=2, y=8, width=1, min=0 },
        { class="label", label=L("title_markers"), x=0, y=9, width=4, height=1 },
        { class="checkbox", name="audit_clear_effect", label=UI.text("audit_clear_effect"), hint=UI.text("audit_clear_hint"),
          value=currentConfig.audit_clear_effect, x=0, y=10, width=4, height=1 },
        { class="checkbox", name="audit_marked_first", label=UI.text("audit_marked_first"),
          value=currentConfig.audit_marked_first, x=0, y=11, width=4, height=1 },
        { class="label", label=L("cfg_lbl_presets"), x=4, y=1, width=4, height=1 },
        { class="label", label=L("cfg_lbl_preset_start"), x=4, y=2, width=2, height=1 },
        { class="intedit", name="preset_start_twin_ms", value=currentConfig.preset_start_twin_ms, x=6, y=2, width=1, min=0 },
        { class="intedit", name="preset_start_miss_ms", value=currentConfig.preset_start_miss_ms, x=7, y=2, width=1, min=0 },
        { class="label", label=L("cfg_lbl_preset_end"), x=4, y=3, width=2, height=1 },
        { class="intedit", name="preset_end_twin_ms", value=currentConfig.preset_end_twin_ms, x=6, y=3, width=1, min=0 },
        { class="intedit", name="preset_end_miss_ms", value=currentConfig.preset_end_miss_ms, x=7, y=3, width=1, min=0 },
        { class="label", label=L("cfg_lbl_preset_full_kf"), x=4, y=4, width=2, height=1 },
        { class="intedit", name="preset_full_twin_ms", value=currentConfig.preset_full_twin_ms, x=6, y=4, width=1, min=0 },
        { class="intedit", name="preset_full_miss_ms", value=currentConfig.preset_full_miss_ms, x=7, y=4, width=1, min=0 },
        { class="label", label=L("cfg_lbl_preset_full_time"), x=4, y=5, width=2, height=1 },
        { class="intedit", name="preset_full_short_ms", value=currentConfig.preset_full_short_ms, x=6, y=5, width=1, min=0 },
        { class="intedit", name="preset_full_long_ms", value=currentConfig.preset_full_long_ms, x=7, y=5, width=1, min=0 },
        { class="label", label=L("cfg_lbl_preset_full_read"), x=4, y=6, width=2, height=1 },
        { class="intedit", name="preset_full_max_cps", value=currentConfig.preset_full_max_cps, x=6, y=6, width=1, min=0 },
        { class="intedit", name="preset_full_max_width", value=currentConfig.preset_full_max_width, x=7, y=6, width=1, min=0 },
        { class="label", label=L("cfg_lbl_preset_full_gap"), x=4, y=7, width=2, height=1 },
        { class="intedit", name="preset_full_short_gap_ms", value=currentConfig.preset_full_short_gap_ms, x=6, y=7, width=1, min=0 },
        { class="intedit", name="preset_full_large_gap_ms", value=currentConfig.preset_full_large_gap_ms, x=7, y=7, width=1, min=0 },
        { class="label", label=L("cfg_lbl_preset_duration"), x=4, y=8, width=2, height=1 },
        { class="intedit", name="preset_duration_short_ms", value=currentConfig.preset_duration_short_ms, x=6, y=8, width=1, min=0 },
        { class="intedit", name="preset_duration_long_ms", value=currentConfig.preset_duration_long_ms, x=7, y=8, width=1, min=0 },
        { class="label", label=L("cfg_lbl_preset_cps"), x=4, y=9, width=2, height=1 },
        { class="intedit", name="preset_cps_max", value=currentConfig.preset_cps_max, x=6, y=9, width=1, min=0 },
        { class="label", label=L("cfg_lbl_preset_overtime"), x=4, y=10, width=2, height=1 },
        { class="intedit", name="preset_overtime_ms", value=currentConfig.preset_overtime_ms, x=6, y=10, width=1, min=0 },
        { class="label", label=L("cfg_lbl_preset_gaps"), x=4, y=11, width=2, height=1 },
        { class="intedit", name="preset_gap_short_ms", value=currentConfig.preset_gap_short_ms, x=6, y=11, width=1, min=0 },
        { class="intedit", name="preset_gap_large_ms", value=currentConfig.preset_gap_large_ms, x=7, y=11, width=1, min=0 },
    }
    local pressed, result = aegisub.dialog.display(dlg, {L("btn_save"), L("btn_cancel")}, {ok=L("btn_save"), close=L("btn_cancel")})
    if pressed == L("btn_save") then
        local oldLang = currentConfig.language
        result.language = UI.from(cfgUi.language, result.language)
        local saved, message = saveConfig(result)
        resolveConfig()
        showMsg(saved and L("cfg_msg_saved") or tostring(message or "Could not save configuration."))
        if oldLang ~= currentConfig.language then showMsg(L("cfg_msg_lang_changed")) end
    end
end


local function normalizeString(v) if type(v)=="string" then return v end if v==nil then return "" end return tostring(v) end
local function normalizeNumber(v, fallback)
    local number = tonumber(v)
    if not number or number ~= number or math.abs(number) == math.huge then return fallback end
    return number
end
local function escapeLuaPattern(t) return normalizeString(t):gsub("(%W)", "%%%1") end

local function splitUtf8Chars(text)
    local out = {}
    for c in normalizeString(text):gmatch(utf8CharPattern) do out[#out+1] = c end
    return out
end
local function joinRange(chars, a, b) if a > b then return "" end; return table.concat(chars, "", a, b) end
local function unicodeLenSafe(t) return unicode.len(normalizeString(t)) end
local function unicodeUpper(t) return unicode.to_upper_case(normalizeString(t)) end
local function unicodeLower(t) return unicode.to_lower_case(normalizeString(t)) end
local function unicodeSub(text, fromIdx, toIdx)
    text = normalizeString(text)
    local chars = splitUtf8Chars(text)
    local a = fromIdx or 1; local b = toIdx or #chars
    if a < 0 then a = #chars + a + 1 end
    if b < 0 then b = #chars + b + 1 end
    return joinRange(chars, math.max(1, a), math.min(#chars, b))
end
local trimText = Kite.Core.trim
local function isWhitespaceChar(c) return c ~= nil and (c == NBSP or (#c == 1 and c:match("^%s$") ~= nil)) end
local function isPunctuationChar(c) return utf8PunctuationChars[c] == true or (#c == 1 and c:match("^%p$") ~= nil) end
local function isLetter(c)
    c = normalizeString(c); if c == "" then return false end
    return unicodeLower(c) ~= unicodeUpper(c)
end
local function startsWith(t, p) t = normalizeString(t); p = normalizeString(p); return p == "" or t:sub(1, #p) == p end
local function endsWith(t, s)   t = normalizeString(t); s = normalizeString(s); return s == "" or t:sub(-#s) == s end
local function countChar(text, target)
    local n = 0; for _, c in ipairs(splitUtf8Chars(text)) do if c == target then n = n + 1 end end; return n
end
local cloneLine = Kite.LineOps.cloneLine

local function clockToMs(h, m, s, frac)
    h, m, s = tonumber(h), tonumber(m), tonumber(s)
    if not h or not m or not s or h < 0 or m < 0 or m >= 60 or s < 0 or s >= 60 then return nil end
    local base = (h * 3600 + m * 60 + s) * 1000
    if frac and frac ~= "" then
        if not tostring(frac):match("^%d+$") then return nil end
        return base + tonumber((frac .. "000"):sub(1, 3))
    end
    return base
end

local function splitEventLine(line)
    local prefix = line:match("^(Dialogue):") or line:match("^(Comment):")
    if not prefix then return nil end
    local fields, startPos = {}, #prefix + 2
    for _ = 1, 9 do
        local comma = line:find(",", startPos, true); if not comma then return nil end
        fields[#fields+1] = line:sub(startPos, comma - 1); startPos = comma + 1
    end
    fields[10] = line:sub(startPos)
    return prefix, fields
end

local function msToAssTime(ms)
    local h = math.floor(ms / 3600000)
    local m = math.floor((ms % 3600000) / 60000)
    local s = math.floor((ms % 60000) / 1000)
    local cs = math.floor((ms % 1000) / 10)
    return string.format("%d:%02d:%02d.%02d", h, m, s, cs)
end
local function assTimeToMs(t)
    local h, m, s, cs = normalizeString(t):match("^%s*(%d+):(%d+):(%d+)%.(%d+)%s*$")
    if not h then return nil end
    return clockToMs(h, m, s, cs)
end

local function stripTags(text)
    text = normalizeString(text)
    return (text:gsub("(%b{})", function(b)
        return b:match("^%{%s*\\") and "" or b
    end))
end

local function stripComments(text)
    text = normalizeString(text)
    return text:gsub("{([^}]*)}", function(inner)
        if inner:match("^%s*\\") then return "{" .. inner .. "}" end
        return ""
    end)
end

local visibleText = Kite.LineOps.visibleText

local function countCharacters(text)
    local n = 0
    for _, c in ipairs(splitUtf8Chars(visibleText(text))) do
        if not isWhitespaceChar(c) and not isPunctuationChar(c) then n = n + 1 end
    end
    return n
end

local function countWords(text)
    local n, inWord = 0, false
    for _, c in ipairs(splitUtf8Chars(visibleText(text))) do
        if not isWhitespaceChar(c) and not isPunctuationChar(c) then
            if not inWord then n = n + 1; inWord = true end
        else
            inWord = false
        end
    end
    return n
end

local function validateDuration(l) return l.end_time and l.start_time and l.end_time > l.start_time end

local function addEffectMarker(line, marker)
    marker = normalizeString(marker); if marker == "" then return end
    local effect = normalizeString(line.effect)
    if not effect:find(escapeLuaPattern(marker), 1) then
        line.effect = (effect == "" and marker or effect .. " " .. marker)
    end
end

local function isOverrideBlock(block) return normalizeString(block):match("^%{%s*\\") ~= nil end

local function mutateOverrideBlocks(text, blockMutator)
    text = normalizeString(text)
    local out, cursor = {}, 1
    for startIdx, block, endIdx in text:gmatch("()(%b{})()") do
        if startIdx > cursor then out[#out+1] = text:sub(cursor, startIdx - 1) end
        if isOverrideBlock(block) then out[#out+1] = blockMutator(block) else out[#out+1] = block end
        cursor = endIdx
    end
    out[#out+1] = text:sub(cursor)
    return table.concat(out)
end

local function hasOverridePattern(text, pattern)
    text = normalizeString(text)
    for block in text:gmatch("(%b{})") do
        if isOverrideBlock(block) and block:match(pattern) then return true end
    end
    return false
end

local function removeOverridePattern(text, pattern)
    return mutateOverrideBlocks(text, function(block)
        local inner = block:sub(2, -2):gsub(pattern, "")
        if inner:match("^%s*$") then return "" end
        return "{" .. inner .. "}"
    end)
end

local function insertOverrideAfterLeadingComments(text, tagBlock)
    text = normalizeString(text); local cursor = 1
    while text:sub(cursor, cursor) == "{" do
        local s, e = text:find("%b{}", cursor)
        if not s or s ~= cursor then break end
        if isOverrideBlock(text:sub(s, e)) then break end
        cursor = e + 1
    end
    return text:sub(1, cursor - 1) .. tagBlock .. text:sub(cursor)
end

local function splitLeadingTagBlocks(text)
    text = normalizeString(text)
    local cursor, chunks = 1, {}
    while text:sub(cursor, cursor) == "{" do
        local s, e = text:find("%b{}", cursor); if not s or s ~= cursor then break end
        local block = text:sub(s, e)
        if block:match("^%{%s*\\") then chunks[#chunks+1] = block else break end
        cursor = e + 1
    end
    return table.concat(chunks, ""), text:sub(cursor)
end

local function splitLeadingBraceBlocks(text)
    text = normalizeString(text)
    local cursor = 1
    while text:sub(cursor, cursor) == "{" do
        local s, e = text:find("%b{}", cursor)
        if not s or s ~= cursor then break end
        cursor = e + 1
    end
    return text:sub(1, cursor - 1), text:sub(cursor)
end

local function extractLeadingTagBlocks(text)
    text = normalizeString(text)
    local cursor, chunks = 1, {}
    while text:sub(cursor, cursor) == "{" do
        local s, e = text:find("%b{}", cursor); if not s or s ~= cursor then break end
        local block = text:sub(s, e)
        if block:match("^%{%s*\\") then chunks[#chunks+1] = block end
        cursor = e + 1
    end
    return table.concat(chunks, "")
end

local function extractEffectParts(effect, pattern, accept)
    effect = normalizeString(effect)
    local removed, kept, cursor = {}, {}, 1
    for first, block, after in effect:gmatch(pattern) do
        if accept(block, first, after) then
            removed[#removed+1] = block
            if first > cursor then kept[#kept+1] = effect:sub(cursor, first-1) end
            if after > #effect and #kept > 0 then
                kept[#kept] = kept[#kept]:gsub(" $", "")
            elseif effect:sub(after, after) == " " and (#kept == 0 or kept[#kept]:sub(-1) == " ") then
                after = after + 1
            end
            cursor = after
        end
    end
    kept[#kept+1] = effect:sub(cursor)
    return table.concat(removed), table.concat(kept)
end

local function extractEffectTagBlocks(effect)
    return extractEffectParts(effect, "()(%b{})()", isOverrideBlock)
end

local function splitTrailingTagBlocks(text)
    text = trimText(text); local tags = {}
    while true do
        local s, e = text:find("%b{}%s*$"); if not s then break end
        table.insert(tags, 1, trimText(text:sub(s, e)))
        text = trimText(text:sub(1, s - 1))
    end
    return text, table.concat(tags, "")
end

local function mutateTextOutsideBlocks(text, sectionMutator)
    text = normalizeString(text)
    local out = {}
    for _, section in ipairs(Kite.LineOps.scanSections(text)) do
        out[#out+1] = section.type == "text" and sectionMutator(section.text)
            or text:sub(section.start, section.finish)
    end
    return table.concat(out)
end

local function mutateTextSections(line, sectionMutator)
    line.text = mutateTextOutsideBlocks(line.text, sectionMutator)
end

local function isDialogue(l) return type(l) == "table" and l.class == "dialogue" end
local function isEditableDialogue(l) return isDialogue(l) and not l.comment end
local function isVectorDrawing(line)
    local text = normalizeString(line and line.text or "")
    return hasOverridePattern(text, "\\p%s*%+?0*[1-9]")
        or (text:find("\\p", 1, true) ~= nil and Kite.LineOps.hasDrawing(text))
end

local collectSelection = Kite.LineOps.normalizeIndices
local function collectEditableSelection(subs, sel)
    return collectSelection(subs, sel, isEditableDialogue)
end
local function collectEditableTextSelection(subs, sel)
    return collectSelection(subs, sel, function(line)
        return isEditableDialogue(line) and not isVectorDrawing(line)
    end)
end
local collectDialogueSelection = Kite.EventOps.dialogueIndices

local function getTargetedSelection(subs, sel, c)
    local selected = collectDialogueSelection(subs, sel)
    if not c or c.mode == "All Selected" then return selected end
    local f = {}
    for _, i in ipairs(selected) do
        local l = subs[i]; local m = false
        if isDialogue(l) then
            if     c.mode == "By Style"  and normalizeString(l.style) == normalizeString(c.value) then m = true
            elseif c.mode == "By Actor"  and normalizeString(l.actor) == normalizeString(c.value) then m = true
            elseif c.mode == "By Layer"  and (tonumber(l.layer) or 0) == tonumber(c.value) then m = true
            elseif c.mode == "By Effect" and normalizeString(l.effect):find(normalizeString(c.value), 1, true) then m = true
            end
        end
        if m then table.insert(f, i) end
    end
    return f
end

local function remapSelectionAfterDeletion(_, originalSel, deleteSet)
    local delSorted = {}
    for k in pairs(deleteSet or {}) do delSorted[#delSorted+1] = k end
    table.sort(delSorted)
    local sortedSel = {}
    for _, v in ipairs(originalSel or {}) do sortedSel[#sortedSel+1] = v end
    table.sort(sortedSel)
    local newSel, shift = {}, 0
    for _, i in ipairs(sortedSel) do
        if not (deleteSet and deleteSet[i]) then
            while delSorted[shift+1] and delSorted[shift+1] < i do shift = shift + 1 end
            newSel[#newSel+1] = i - shift
        end
    end
    return newSel
end

local function splitTextAtLinebreaks(text)
    local parts, current = {}, ""
    text = normalizeString(text)
    local cursor = 1
    while cursor <= #text do
        local bs, be = text:find("%b{}", cursor)
        local ns, ne = text:find("\\[Nn]", cursor)
        if bs and (not ns or bs < ns) then
            current = current .. text:sub(cursor, be)
            cursor = be + 1
        elseif ns then
            parts[#parts+1] = current .. text:sub(cursor, ns - 1)
            current, cursor = "", ne + 1
        else
            current = current .. text:sub(cursor)
            break
        end
    end
    parts[#parts+1] = current
    return parts
end

local function joinTextParts(parts)
    local clean = {}
    for _, p in ipairs(parts) do
        local v = trimText(normalizeString(p):gsub("[ \t-\r]+", " "))
        if v ~= "" then clean[#clean+1] = v end
    end
    local t = table.concat(clean, " ")
    t = t:gsub("[ \t-\r]+", " ")
    t = t:gsub("[ \t-\r]+([,;:%)%.%!%?])", "%1")
    t = t:gsub("([%(])[ \t-\r]+", "%1")
    t = t:gsub("(" .. invExclamation .. ")[ \t-\r]+", "%1")
    t = t:gsub("(" .. invQuestion .. ")[ \t-\r]+", "%1")
    return trimText(t)
end

local function normalizeRepeatedLetters(value)
    local chars = Kite.LineOps.graphemes(value); if #chars < 3 then return value end
    local out, i = {}, 1
    while i <= #chars do
        local cur = chars[i]
        if cur:sub(1,1) ~= "\\" and isLetter(cur) then
            local j = i + 1
            while j <= #chars and chars[j] == cur do j = j + 1 end
            local run = j - i
            if run >= 3 then out[#out+1] = cur
            else for k = i, j - 1 do out[#out+1] = chars[k] end end
            i = j
        else
            out[#out+1] = cur; i = i + 1
        end
    end
    return table.concat(out)
end
local function stripLeadingEllipsisText(value)
    value = normalizeString(value)
    local prefix, rest = value:match("^(%s*)(.*)$")
    while startsWith(rest, invQuestion) or startsWith(rest, invExclamation) do
        local c = unicodeSub(rest, 1, 1)
        prefix = prefix .. c
        rest = rest:sub(#c+1):gsub("^%s+", "")
    end
    local original = rest
    repeat
        local before = rest
        rest = rest:gsub("^%.%.%.+[ \t-\r]*", ""):gsub("^"..horizontalEllipsis.."[ \t-\r]*", ""):gsub("^"..twoDotLeader.."[ \t-\r]*", "")
    until rest == before
    return rest == original and value or prefix .. rest
end

local auditLines, applyPreset, singleMarkerItems, writeMarkers, clearEffects
local TextOperations, TagOperations, SmartOperations, TimingOperations, MarkerOperations

local function getKeyframes()
    if aegisub and type(aegisub.keyframes) == "function" then
        local ok, k = pcall(aegisub.keyframes)
        if ok and type(k) == "table" then table.sort(k); return k end
    end
    return nil
end

local msToFrame, frameToMs = Kite.Media.frameFromMs, Kite.Media.msFromFrame

local function keyframeNeighbors(frame, kfs, opposite)
    if not frame then return false end
    local lo, hi = 1, #kfs + 1
    while lo < hi do
        local mid = math.floor((lo + hi) / 2)
        if kfs[mid] < frame then lo = mid + 1 else hi = mid end
    end
    local prev, hit = lo - 1, kfs[lo] == frame
    while kfs[lo] == frame do lo = lo + 1 end
    if opposite then
        while kfs[prev] == opposite do prev = prev - 1 end
        while kfs[lo] == opposite do lo = lo + 1 end
    end
    return hit, kfs[prev], kfs[lo]
end

local function reservedEffect(effect)
    effect = trimText(effect):lower()
    local command = effect:match("^%S+")
    return command == "code" or command == "template" or effect == "karaoke" or effect == "kfx" or effect == "fx"
        or effect:match("^banner%s*;") or effect:match("^scroll up%s*;") or effect:match("^scroll down%s*;")
end

do
local auditMarkers = {
    ["TOO-SHORT"]=true,["TOO-LONG"]=true,["ZERO-LENGTH"]=true,
    ["FAST-CPS"]=true,["SLOW-CPS"]=true,["DEFAULT-STYLE"]=true,
    ["THREE-LINES"]=true,["SHORT-LAST-LINE"]=true,["TOO-WIDE"]=true,
    ["BROKEN-TAG"]=true,["PUNCT-ERROR"]=true,["UNPAIRED-PUNCT"]=true,
    ["NO-END-PUNCT"]=true,["FINAL-COMMA"]=true,["OVERLAP"]=true,["SHORT-GAP"]=true,["LARGE-GAP"]=true,
    ["UPPERCASE"]=true,["EMPTY"]=true,["DRAWING"]=true,["DRAWING-CLIP"]=true,
    ["COMMENT"]=true,["TOO-LONG-TIME"]=true,
    ["END-ON-KF"]=true,["START-ON-KF"]=true,["NEAR-END-KF"]=true,["NEAR-START-KF"]=true,
    ["MISSED-END-KF"]=true,["MISSED-START-KF"]=true,
    ["ITALIC-ERROR"]=true,["PARENTHESES"]=true,["NAME-PREFIX"]=true,
    ["LINE-BREAK"]=true,["POSITION-TAG"]=true,["CLIP-TAG"]=true,["FADE-TAG"]=true,
    ["TRANSFORM-TAG"]=true,["KARAOKE-TAG"]=true,["COMMENT-BLOCK"]=true,["HAS-DIGITS"]=true,["HAS-CJK"]=true,
    ["FULL-ITALIC"]=true,["DOUBLE-SPACE"]=true,["EDGE-SPACE"]=true,
    ["STRONG-EXCL"]=true,["STRONG-QUEST"]=true,["MIXED-EMPHASIS"]=true,["SEMICOLON"]=true,
    ["STUTTER"]=true,
}

local function hasTerminalPunctuation(text)
    local chars = splitUtf8Chars(trimText(visibleText(text)))
    for i = #chars, 1, -1 do
        local c = chars[i]
        if isWhitespaceChar(c) or closingPunctuation[c] then
        else
            return terminalPunctuation[c] == true
        end
    end
    return true
end

local function hasFinalComma(text)
    local chars = splitUtf8Chars(trimText(visibleText(text)))
    for i = #chars, 1, -1 do
        local c = chars[i]
        if isWhitespaceChar(c) or closingPunctuation[c] then
        else
            return c == "," or c == fullwidthComma or c == cjkComma
        end
    end
    return false
end

SmartOperations = {}
SmartOperations.completeSentences = function(subs, sel)
    local function incomplete(text)
        local clean = trimText(visibleText(text))
        return clean ~= "" and (hasFinalComma(clean) or not hasTerminalPunctuation(clean))
    end
    local function startsLower(text)
        local chars = splitUtf8Chars(trimText(visibleText(text)))
        for _, c in ipairs(chars) do
            if isLetter(c) then return c == unicodeLower(c) end
        end
        return false
    end
    local function itemSort(a, b)
        if a.line.start_time == b.line.start_time then return a.index < b.index end
        return (a.line.start_time or 0) < (b.line.start_time or 0)
    end
    local function collectItems()
        local selected = {}
        for _, i in ipairs(sel or {}) do selected[i] = true end
        local all, picked = {}, {}
        for i = 1, #subs do
            local l = subs[i]
            if isEditableDialogue(l) and not isVectorDrawing(l) and l.start_time and l.end_time then
                local item = { index = i, line = l, selected = selected[i] == true }
                all[#all+1] = item
                if item.selected then picked[#picked+1] = item end
            end
        end
        table.sort(all, itemSort); table.sort(picked, itemSort)
        return all, picked
    end
    local function hasBlocker(all, first, second)
        local spanStart, spanEnd = first.line.start_time, second.line.end_time
        if second.line.start_time < spanStart then spanStart = second.line.start_time end
        if first.line.end_time > spanEnd then spanEnd = first.line.end_time end
        for _, item in ipairs(all) do
            if item.index ~= first.index and item.index ~= second.index then
                local s, e = item.line.start_time or 0, item.line.end_time or 0
                if s < spanEnd and e > spanStart then return true end
            end
        end
        return false
    end
    local function compatible(a, b)
        if not validateDuration(a) or not validateDuration(b) or reservedEffect(a.effect) then return false end
        for _, key in ipairs({"style","actor","effect","layer","margin_l","margin_r","margin_t","margin_b","margin_v"}) do
            if a[key] ~= b[key] then return false end
        end
        if (a.extra and next(a.extra)) or (b.extra and next(b.extra)) then return false end
        local tags, left = splitLeadingTagBlocks(a.text)
        local other, right = splitLeadingTagBlocks(b.text)
        return tags == other and not left:find("[{}]") and not right:find("[{}]")
            and not tags:find("\\[kK]") and not tags:find("\\move") and not tags:find("\\fad") and not tags:find("\\t%(")
    end
    local function markSuspect(index)
        local line = subs[index]
        if reservedEffect(line.effect) then return end
        addEffectMarker(line, "[POSSIBLE-JOIN]")
        subs[index] = line
    end
    local function applyJoin(action)
        local first, second = subs[action.first], subs[action.second]
        local merged = cloneLine(first)
        local tags, p1 = splitLeadingTagBlocks(first.text)
        local _, p2 = splitLeadingTagBlocks(second.text)
        merged.end_time = math.max(first.end_time or 0, second.end_time or 0)
        merged.text = tags .. joinTextParts({ p1, p2 })
        addEffectMarker(merged, "[COMPLETE-SENTENCE]")
        subs[action.first] = merged
        subs.delete(action.second)
    end
    sel = collectEditableTextSelection(subs, sel)
    if #sel < 2 then return sel end
    local all, picked = collectItems()
    local actions, deleteSet, used = {}, {}, {}
    for pos = 1, #picked - 1 do
        local first, second = picked[pos], picked[pos + 1]
        if not used[first.index] and not used[second.index] and incomplete(first.line.text) then
            local overlaps = (second.line.start_time or 0) < (first.line.end_time or 0)
            local canJoin = not overlaps and first.index < second.index and startsLower(second.line.text)
                and compatible(first.line, second.line) and not hasBlocker(all, first, second)
            if canJoin then
                actions[#actions+1] = { first = first.index, second = second.index }
                used[first.index], used[second.index] = true, true
            else
                markSuspect(first.index); markSuspect(second.index)
            end
        end
    end
    table.sort(actions, function(a, b) return a.second > b.second end)
    for _, action in ipairs(actions) do applyJoin(action); deleteSet[action.second] = true end
    return #actions > 0 and remapSelectionAfterDeletion(subs, sel, deleteSet) or sel
end

local function hasUnpaired(text, pairsToCheck)
    local depth = {}
    for _, close in pairs(pairsToCheck) do depth[close] = 0 end
    for c in text:gmatch(utf8CharPattern) do
        local close = pairsToCheck[c]
        if close then
            depth[close] = (depth[close] or 0) + 1
        elseif depth[c] then
            depth[c] = depth[c] - 1
            if depth[c] < 0 then return true end
        end
    end
    for _, n in pairs(depth) do if n ~= 0 then return true end end
    return false
end
local function hasPunctuationBalanceIssue(text)
    local v = visibleText(text):gsub(fullwidthQuestion, "?"):gsub(fullwidthExclamation, "!")
    return countChar(v, '"') % 2 ~= 0 or hasUnpaired(v, {
        [invQuestion]="?", [invExclamation]="!", ["("]=")", ["["]="]",
        [leftDoubleQuote]=rightDoubleQuote, [leftSingleQuote]=rightSingleQuote, [leftGuillemet]=rightGuillemet,
    })
end

local function hasOrphanTag(text)
    text = normalizeString(text)
    if text:match("{%s*}") or text:match("{%s*\\%s*}") then return true end
    if text:find("\\", 1, true) then
        local grouped = {pos=true,move=true,org=true,clip=true,iclip=true,fad=true,fade=true,t=true}
        for _, call in ipairs(Kite.LineOps.tagCalls(text, grouped)) do
            if not call.value:match("^%s*%b()") then return true end
        end
    end
    local depth = 0
    for c in text:gmatch("[{}]") do
        if c == "{" then
            if depth > 0 then return true end
            depth = 1
        else
            if depth == 0 then return true end
            depth = 0
        end
    end
    return depth ~= 0
end

local function getLineWidth(text, style)
    local clean = visibleText(text)
    if aegisub and type(aegisub.text_extents) == "function" and type(style) == "table" then
        local ok, w = pcall(function() return aegisub.text_extents(style, clean) end)
        if ok and type(w) == "number" then return w end
    end
    return unicodeLenSafe(clean) * 15
end

local function italicStatus(text, style, styles)
    local base = style and style.italic or false
    local active, previous, pending = base, nil, false
    local repeated, full, hasText = false, true, false
    for _, part in ipairs(Kite.LineOps.scanSections(text)) do
        if part.type == "override" then
            for _, call in ipairs(Kite.LineOps.tagCalls("{" .. part.text .. "}", {i=true,r=true})) do
                if call.top_level then
                    if call.name == "r" then
                        local reset = styles[trimText(call.value)] or style
                        active, previous, pending = reset and reset.italic or false, nil, false
                    else
                        local n = tonumber(call.value)
                        active = (n == 1 or n == -1) or (n == nil and base)
                        if pending or previous == active then repeated = true end
                        previous, pending = active, true
                    end
                end
            end
        elseif part.type == "text" and part.text:gsub("\\[Nnh]", ""):find("%S") then
            full, hasText, pending = full and active, true, false
        end
    end
    return repeated, full and hasText
end

local function hasNamePrefix(text)
    return visibleText(text):match("^%[.-%]:") ~= nil
end

local function hasLineBreakTag(text) return #splitTextAtLinebreaks(text) > 1 end
local function hasPosTag(text)        return hasOverridePattern(text, "\\pos%(") or hasOverridePattern(text, "\\move%(") end
local function hasClipTag(text)       return hasOverridePattern(text, "\\i?clip%(") end
local function hasFadeTag(text)       return hasOverridePattern(text, "\\fade?%(") end
local function hasTransformTag(text)  return hasOverridePattern(text, "\\t%(") end
local function hasKaraokeTag(text)    return hasOverridePattern(text, "\\[kK][fot]?%s*%d") end
local function hasCommentBlock(text)
    text = normalizeString(text)
    for block in text:gmatch("{([^}]*)}") do
        local trimmed = block:gsub("^%s+", "")
        if trimmed ~= "" and trimmed:sub(1,1) ~= "\\" then return true end
    end
    return false
end
local function hasNumeric(text)         return visibleText(text):find("%d") ~= nil end
local function hasDoubleSpaceText(text) return stripComments(stripTags(text)):find("[ \t][ \t]") ~= nil end
local function hasEdgeSpace(text)
    local s = stripComments(stripTags(text)); if s == "" then return false end
    return s:match("^[ \t]") ~= nil or s:match("[ \t]$") ~= nil
end
local function hasCJKChars(text)
    for c in visibleText(text):gmatch(utf8CharPattern) do
        local n = Kite.LineOps.firstCodepoint(c)
        if (n >= 0x3040 and n <= 0x30FF) or (n >= 0x31F0 and n <= 0x31FF)
            or (n >= 0x3400 and n <= 0x4DBF) or (n >= 0x4E00 and n <= 0x9FFF)
            or (n >= 0xAC00 and n <= 0xD7A3) or (n >= 0xF900 and n <= 0xFAFF)
            or (n >= 0xFF66 and n <= 0xFF9F) or (n >= 0x20000 and n <= 0x323AF) then return true end
    end
    return false
end

local function wordHasAny(word, needles)
    for _, n in ipairs(needles) do if word:find(n, 1, true) then return true end end
    return false
end

local function hasStrongExclamation(text)
    return wordHasAny(visibleText(text), { invExclamation, "!", fullwidthExclamation })
end

local function hasStrongQuestion(text)
    local clean = visibleText(text)
    for word in clean:gmatch("%S+") do
        if wordHasAny(word, { invQuestion }) and wordHasAny(word, { "?", fullwidthQuestion }) then
            return true
        end
    end
    return false
end

local function hasMixedEmphasis(text)
    local clean = visibleText(text):gsub(fullwidthQuestion, "?"):gsub(fullwidthExclamation, "!")
    return wordHasAny(clean, { invExclamation .. invQuestion, invQuestion .. invExclamation, "?!", "!?" })
end

local function hasSemicolon(text)
    local clean = visibleText(text)
    return clean:find(";", 1, true) ~= nil or clean:find(fullwidthSemicolon, 1, true) ~= nil
end

local function hasStutter(text)
    local clean = visibleText(text)
    for word in clean:gmatch("[^ \t-\r]+") do
        local chars = splitUtf8Chars(word)
        for i = 1, #chars - 2 do
            if chars[i+1] == "-" and isLetter(chars[i]) and isLetter(chars[i+2])
               and unicodeLower(chars[i]) == unicodeLower(chars[i+2]) then
                return true
            end
        end
    end
    return false
end

local function countSentences(text)
    local clean = visibleText(text)
    local chars, count, content = splitUtf8Chars(clean), 0, false
    for i,c in ipairs(chars) do
        if sentenceSplitChars[c] then
            local decimal = c == "." and (chars[i-1] or ""):match("%d") and (chars[i+1] or ""):match("%d")
            if content and not decimal then count, content = count + 1, false end
        elseif not isWhitespaceChar(c) and not isPunctuationChar(c) then
            content = true
        end
    end
    return count + (content and 1 or 0)
end

local function isUppercaseText(text)
    local letters = 0
    for _, c in ipairs(splitUtf8Chars(visibleText(text))) do
        if isLetter(c) then
            letters = letters + 1
            if c ~= unicodeUpper(c) then return false end
        end
    end
    return letters >= 2
end

local function cleanAuditMarkers(effect)
    effect = normalizeString(effect)
    local _, rest = extractEffectParts(effect, "()(%b[])()", function(marker, first, after)
        if first > 1 and effect:sub(first-1,first-1):match("%S") then return false end
        if after <= #effect and effect:sub(after,after):match("%S") then return false end
        local key = marker:sub(2,-2)
        return auditMarkers[key] or key:match("^%d+%-SENTENCES$")
            or key:match("^SHORT%-GAP %d+ms$") or key:match("^LARGE%-GAP %d+ms$")
    end)
    return rest
end

local function gapMarker(kind, gap)
    return string.format("[%s %dms]", kind, math.floor((tonumber(gap) or 0) + 0.5))
end

local function applyIssues(line, issues, clearOld)
    local effect = clearOld and cleanAuditMarkers(line.effect) or normalizeString(line.effect)
    if reservedEffect(effect) then line.effect = effect; return end
    local markers, counts = {}, {}
    for marker in effect:gmatch("%b[]") do
        counts[marker] = (counts[marker] or 0) + 1
    end
    for _, marker in ipairs(issues) do
        if (counts[marker] or 0) > 0 then
            counts[marker] = counts[marker] - 1
        else
            markers[#markers+1] = marker
        end
    end
    local prefix = table.concat(markers, " ")
    if prefix ~= "" and effect ~= "" then line.effect = prefix .. " " .. effect
    elseif prefix ~= "" then               line.effect = prefix
    else                                   line.effect = effect end
end

local function addIssue(issues, marker) issues[#issues+1] = marker end

local function collectHead(subs)
    if karaskel and type(karaskel.collect_head) == "function" then
        local ok, meta, styles = pcall(karaskel.collect_head, subs, false)
        if ok then return meta, styles or {} end
    end
    return nil, {}
end
local function preprocLine(subs, meta, styles, line)
    if karaskel and type(karaskel.preproc_line) == "function" then
        pcall(karaskel.preproc_line, subs, meta, styles, line)
    end
end

local function byStartTime(a, b)
    if a.line.start_time == b.line.start_time then return a.index < b.index end
    return (a.line.start_time or 0) < (b.line.start_time or 0)
end

local function buildAdjacentSelection(subs, sel)
    local items = {}
    for _, i in ipairs(sel) do
        local l = subs[i]
        if isEditableDialogue(l) and validateDuration(l) then
            items[#items+1] = { index = i, line = l }
        end
    end
    table.sort(items, byStartTime)
    return items
end

singleMarkerItems = {
    "", "Number Effects","Add Identifier",
    "UPPERCASE","THREE-LINES","NO-END-PUNCT","FINAL-COMMA","UNPAIRED-PUNCT",
    "SHORT-LAST-LINE","TOO-WIDE","BROKEN-TAG","OVERLAP","DEFAULT-STYLE",
    "ITALIC-ERROR","PARENTHESES","NAME-PREFIX","MULTI-SENTENCE",
    "STRONG-EXCL","STRONG-QUEST","MIXED-EMPHASIS","SEMICOLON","STUTTER",
    "LINE-BREAK","POSITION-TAG","CLIP-TAG","DRAWING-CLIP","FADE-TAG","TRANSFORM-TAG","KARAOKE-TAG",
    "COMMENT-BLOCK","HAS-DIGITS","HAS-CJK","FULL-ITALIC","DOUBLE-SPACE","EDGE-SPACE",
}
local singleToChecks = {
    ["UPPERCASE"]={"check_uppercase"},     ["THREE-LINES"]={"check_3liner"},
    ["NO-END-PUNCT"]={"check_missing_punct"}, ["FINAL-COMMA"]={"check_final_comma"},
    ["UNPAIRED-PUNCT"]={"check_punct_balance"},
    ["SHORT-LAST-LINE"]={"check_orphan_word"}, ["BROKEN-TAG"]={"check_orphan_tag"},
    ["OVERLAP"]={"check_overlap"},         ["DEFAULT-STYLE"]={"check_unstyled"},
    ["ITALIC-ERROR"]={"check_double_italics"},     ["PARENTHESES"]={"check_parentheses"},
    ["NAME-PREFIX"]={"check_name_prefix"},        ["MULTI-SENTENCE"]={"check_sentences"},
    ["TOO-WIDE"]={"check_needs_split"},
    ["STRONG-EXCL"]={"check_strong_excl"}, ["STRONG-QUEST"]={"check_strong_quest"},
    ["MIXED-EMPHASIS"]={"check_mixed_emphasis"}, ["SEMICOLON"]={"check_semicolon"},
    ["STUTTER"]={"check_stutter"},
    ["LINE-BREAK"]={"check_has_n"},   ["POSITION-TAG"]={"check_has_pos"},
    ["CLIP-TAG"]={"check_has_clip"}, ["DRAWING-CLIP"]={"check_draw_clip"}, ["FADE-TAG"]={"check_has_fad"},
    ["TRANSFORM-TAG"]={"check_has_t"},   ["KARAOKE-TAG"]={"check_has_k"},
    ["COMMENT-BLOCK"]={"check_has_comment"}, ["HAS-DIGITS"]={"check_has_num"},
    ["HAS-CJK"]={"check_has_cjk"}, ["FULL-ITALIC"]={"check_full_italic"},
    ["DOUBLE-SPACE"]={"check_dbl_space"}, ["EDGE-SPACE"]={"check_edge_space"},
}
local function applySingleMarkerOverride(config)
    local sm = config.single_marker; if not sm or sm == "" then return end
    local allChecks = {
        "check_uppercase","check_3liner","check_missing_punct","check_final_comma","check_punct_balance",
        "check_orphan_word","check_orphan_tag","check_overlap","check_unstyled",
        "check_double_italics","check_parentheses","check_name_prefix","check_sentences",
        "check_needs_split","check_empty",
        "check_strong_excl","check_strong_quest","check_mixed_emphasis","check_semicolon","check_stutter",
        "check_has_n","check_has_pos","check_has_clip","check_has_fad",
        "check_has_t","check_has_k","check_has_comment","check_has_num",
        "check_has_cjk","check_full_italic","check_dbl_space","check_edge_space","check_draw_clip",
    }
    for _, k in ipairs(allChecks) do config[k] = false end
    config.short_ms = 0
    config.long_ms = 0
    config.overtime_ms = 0
    config.max_cps = 0
    config.min_cps = 0
    config.gap_ms = 0
    config.large_gap_ms = 0
    config.gap_mark_continuous = false
    config.kf_seal = false
    config.twin_kf_ms = 0
    config.miss_kf_ms = 0
    config.kf_dir = ""
    local checks = singleToChecks[sm]
    if checks then for _, k in ipairs(checks) do config[k] = true end end
end

local function presetNumber(key)
    return tonumber(currentConfig and currentConfig[key]) or tonumber(defaultConfig[key]) or 0
end

function applyPreset(result, preset)
    if result.single_marker and result.single_marker ~= "" then return result end
    result.keyframes_only = preset == "Ends Only" or preset == "Start Only"
    result.short_ms = 0; result.long_ms = 0; result.overtime_ms = 0
    result.min_cps = 0; result.max_cps = 0; result.gap_ms = 0; result.large_gap_ms = 0
    result.max_width = 0
    result.twin_kf_ms = 0; result.miss_kf_ms = 0
    result.check_uppercase=false; result.check_3liner=false; result.check_missing_punct=false; result.check_final_comma=false
    result.check_punct_balance=false; result.check_orphan_word=false; result.check_orphan_tag=false
    result.check_overlap=false; result.check_unstyled=false; result.check_double_italics=false
    result.check_parentheses=false; result.check_name_prefix=false; result.check_sentences=false
    result.check_needs_split=false; result.check_empty=false; result.check_dbl_space=false; result.check_edge_space=false
    result.check_strong_excl=false; result.check_strong_quest=false; result.check_mixed_emphasis=false; result.check_semicolon=false
    result.check_stutter=false
    if preset == "Ends Only" then
        result.twin_kf_ms = presetNumber("preset_end_twin_ms"); result.miss_kf_ms = presetNumber("preset_end_miss_ms"); result.kf_mode = "End Only"
    elseif preset == "Start Only" then
        result.twin_kf_ms = presetNumber("preset_start_twin_ms"); result.miss_kf_ms = presetNumber("preset_start_miss_ms"); result.kf_mode = "Start Only"
    elseif preset == "Full Audit" then
        result.twin_kf_ms = presetNumber("preset_full_twin_ms"); result.miss_kf_ms = presetNumber("preset_full_miss_ms")
        result.short_ms = presetNumber("preset_full_short_ms"); result.long_ms = presetNumber("preset_full_long_ms"); result.max_cps = presetNumber("preset_full_max_cps"); result.gap_ms = presetNumber("preset_full_short_gap_ms"); result.large_gap_ms = presetNumber("preset_full_large_gap_ms"); result.max_width = presetNumber("preset_full_max_width")
        result.check_uppercase = true;     result.check_3liner = true
        result.check_missing_punct = true; result.check_punct_balance = true
        result.check_orphan_word = true;   result.check_orphan_tag = true
        result.check_overlap = true;       result.check_unstyled = true
        result.check_double_italics = true;result.check_parentheses = true
        result.check_name_prefix = true;   result.check_sentences = true
        result.check_needs_split = true;   result.check_empty = true
        result.check_dbl_space = true;     result.check_edge_space = true
    elseif preset == "Overtime" then
        result.overtime_ms = presetNumber("preset_overtime_ms")
    elseif preset == "Duration" then
        result.short_ms = presetNumber("preset_duration_short_ms"); result.long_ms = presetNumber("preset_duration_long_ms")
    elseif preset == "CPS" then
        result.max_cps = presetNumber("preset_cps_max")
    elseif preset == "Short Gaps" then
        result.gap_ms = presetNumber("preset_gap_short_ms")
    elseif preset == "Large Gaps" then
        result.large_gap_ms = presetNumber("preset_gap_large_ms")
    elseif preset == "Both Gaps" or preset == "Gaps" then
        result.gap_ms = presetNumber("preset_gap_short_ms"); result.large_gap_ms = presetNumber("preset_gap_large_ms")
    end
    return result
end

function clearEffects(subs, sel)
    if not currentConfig.audit_clear_effect then return end
    for _, index in ipairs(sel) do
        local line = subs[index]
        if isDialogue(line) and line.effect ~= "" then
            line.effect = ""
            subs[index] = line
        end
    end
end

function writeMarkers(subs, sel, apply)
    local marked = currentConfig.audit_marked_first and {}
    for _, index in ipairs(sel) do
        local line = subs[index]
        if isDialogue(line) and not reservedEffect(line.effect) then
            local before = line.effect
            local hit = apply(line, index)
            if marked and hit then marked[index] = true end
            if line.effect ~= before then subs[index] = line end
        end
    end
    if marked and next(marked) then
        MarkerOperations.moveMatchingLines(subs, sel, function(_, i) return marked[i] end, true, byStartTime)
    end
end

function auditLines(subs, sel, config)
    config = config or {}
    if config.single_marker == "Number Effects" then
        MarkerOperations.numberEffects(subs, sel)
        return
    elseif config.single_marker == "Add Identifier" then
        MarkerOperations.randomEffects(subs, sel)
        return
    end
    config.gap_ms      = math.max(normalizeNumber(config.gap_ms) or 0, 0)
    config.large_gap_ms= math.max(normalizeNumber(config.large_gap_ms) or 0, 0)
    config.short_ms    = tonumber(config.short_ms)    or 0
    config.long_ms     = tonumber(config.long_ms)     or 0
    config.max_cps     = tonumber(config.max_cps)     or 0
    config.min_cps     = tonumber(config.min_cps)     or 0
    config.max_width   = tonumber(config.max_width)   or 0
    config.clear_old   = config.clear_old ~= false and not currentConfig.audit_clear_effect
    config.overtime_ms = tonumber(config.overtime_ms) or 0
    config.twin_kf_ms  = tonumber(config.twin_kf_ms)  or 0
    config.miss_kf_ms  = tonumber(config.miss_kf_ms)  or 0
    config.kf_seal     = config.kf_seal or false
    config.kf_mode     = config.kf_mode or ""
    config.kf_dir      = config.kf_dir or ""
    config.gap_mark_continuous = config.gap_mark_continuous or false
    config.gap_ignore_kf       = config.gap_ignore_kf       or false

    applySingleMarkerOverride(config)
    if config.single_marker == "TOO-WIDE" and config.max_width <= 0 then
        config.max_width = presetNumber("preset_full_max_width")
    end

    local meta, styles = collectHead(subs)
    local activeKfMode = config.kf_mode ~= "" and config.kf_mode or ((config.kf_seal or config.twin_kf_ms > 0 or config.miss_kf_ms > 0) and "Both" or "")
    local kfs = config.keyframes or ((activeKfMode ~= "" or config.gap_ignore_kf) and getKeyframes())
    local activeKfDir = config.kf_dir ~= "" and config.kf_dir or "KF Back"
    local checkEnd   = (activeKfMode == "End Only"   or activeKfMode == "Both")
    local checkStart = (activeKfMode == "Start Only" or activeKfMode == "Both")
    local stats, linesWithIssues = {}, 0
    local issueMap = {}
    local function auditEdge(ms, frame, opposite, enabled)
        if not enabled then return false end
        local hit, prev, following = keyframeNeighbors(frame, kfs, opposite)
        local range = hit and config.twin_kf_ms or config.miss_kf_ms
        if range <= 0 then return hit end
        local function near(frame)
            local value = frame and frameToMs(frame)
            return value and math.abs(value - ms) <= range
        end
        return hit, (activeKfDir ~= "KF Forward" and near(prev)) or (activeKfDir ~= "KF Back" and near(following))
    end

    for _, index in ipairs(sel) do
        local line = subs[index]
        if isDialogue(line) then
            local issues = {}
            issueMap[index] = issues
            local duration = (tonumber(line.end_time) or 0) - (tonumber(line.start_time) or 0)

            if line.comment then
                if config.check_empty ~= false then addIssue(issues, "[COMMENT]") end
            else
                local drawing = isVectorDrawing(line)
                local analysis = not drawing and Kite.LineOps.analyzeText(line.text)
                local clean = analysis and analysis.visible

                if duration <= 0 then
                    if config.check_empty ~= false or config.short_ms > 0 or config.long_ms > 0 then addIssue(issues, "[ZERO-LENGTH]") end
                elseif not drawing then
                    if config.short_ms > 0 and duration < config.short_ms then addIssue(issues, "[TOO-SHORT]") end
                    if config.long_ms > 0 and duration > config.long_ms  then addIssue(issues, "[TOO-LONG]")  end
                    if config.overtime_ms > 0 and duration > config.overtime_ms then
                        addIssue(issues, "[TOO-LONG-TIME]")
                    end
                    if config.max_cps > 0 or config.min_cps > 0 then
                        local cps = countCharacters(line.text) / (duration / 1000)
                        if config.max_cps > 0 and cps > config.max_cps then addIssue(issues, "[FAST-CPS]") end
                        if config.min_cps > 0 and cps < config.min_cps then addIssue(issues, "[SLOW-CPS]") end
                    end
                end

                if kfs and (checkEnd or checkStart) then
                    local startFrame, endFrame = msToFrame(line.start_time), msToFrame(line.end_time)
                    local endHit, endNear = auditEdge(line.end_time, endFrame, startFrame, checkEnd)
                    local startHit, startNear = auditEdge(line.start_time, startFrame, endFrame, checkStart)
                    if endHit and config.kf_seal then addIssue(issues, "[END-ON-KF]") end
                    if startHit and config.kf_seal then addIssue(issues, "[START-ON-KF]") end
                    if endHit and endNear then addIssue(issues, "[NEAR-END-KF]") end
                    if startHit and startNear then addIssue(issues, "[NEAR-START-KF]") end
                    if not endHit and endNear then addIssue(issues, "[MISSED-END-KF]") end
                    if not startHit and startNear then addIssue(issues, "[MISSED-START-KF]") end
                end

                if not drawing and normalizeString(line.style) == "Default" then
                    if config.check_unstyled ~= false then addIssue(issues, "[DEFAULT-STYLE]") end
                end

                if drawing then
                    if config.check_empty ~= false then addIssue(issues, "[DRAWING]") end
                    if config.check_draw_clip and hasClipTag(line.text) then addIssue(issues, "[DRAWING-CLIP]") end
                else
                    if trimText(clean) == "" then
                        if config.check_empty ~= false and analysis.plain == "" and not line.text:find("\\h", 1, true) then
                            addIssue(issues, "[EMPTY]")
                        end
                    else
                        if config.check_uppercase ~= false and isUppercaseText(clean) then addIssue(issues, "[UPPERCASE]") end
                        if config.check_missing_punct ~= false and not hasTerminalPunctuation(clean) then addIssue(issues, "[NO-END-PUNCT]") end
                        if config.check_final_comma == true and hasFinalComma(clean) then addIssue(issues, "[FINAL-COMMA]") end
                    end

                    local parts = Kite.LineOps.visibleLines(line.text)
                    if #parts >= 3 then
                        if config.check_3liner ~= false then addIssue(issues, "[THREE-LINES]") end
                    elseif #parts == 2 then
                        local lastPart = parts[#parts]
                        if config.check_orphan_word ~= false and (countWords(lastPart) <= 1 or countCharacters(lastPart) < 4) then
                            addIssue(issues, "[SHORT-LAST-LINE]")
                        end
                    end
                    local style = line.styleref or styles[normalizeString(line.style)]
                    if config.check_needs_split ~= false and config.max_width > 0 then
                        if not style then
                            preprocLine(subs, meta, styles, line)
                            style = line.styleref
                        end
                        for _, part in ipairs(parts) do
                            if getLineWidth(part, style) > config.max_width then
                                addIssue(issues, "[TOO-WIDE]")
                                break
                            end
                        end
                    end

                    if config.check_orphan_tag    ~= false and hasOrphanTag(line.text)         then addIssue(issues, "[BROKEN-TAG]") end
                    if config.check_punct_balance ~= false and hasPunctuationBalanceIssue(line.text) then addIssue(issues, "[UNPAIRED-PUNCT]") end
                    if config.check_double_italics ~= false or config.check_full_italic then
                        local repeated, full = italicStatus(line.text, style, styles)
                        if config.check_double_italics ~= false and repeated then addIssue(issues, "[ITALIC-ERROR]") end
                        if config.check_full_italic and full then addIssue(issues, "[FULL-ITALIC]") end
                    end
                    if config.check_parentheses ~= false and hasUnpaired(clean, {["("]=")"}) then addIssue(issues, "[PARENTHESES]") end
                    if config.check_name_prefix    ~= false and hasNamePrefix(line.text)       then addIssue(issues, "[NAME-PREFIX]") end
                    if config.check_sentences      ~= false then
                        local sc = countSentences(clean)
                        if sc >= 2 then addIssue(issues, "[" .. sc .. "-SENTENCES]") end
                    end

                    if config.check_has_n     and hasLineBreakTag(line.text) then addIssue(issues, "[LINE-BREAK]") end
                    if config.check_has_pos   and hasPosTag(line.text)       then addIssue(issues, "[POSITION-TAG]") end
                    if config.check_has_clip  and hasClipTag(line.text)      then addIssue(issues, "[CLIP-TAG]") end
                    if config.check_has_fad   and hasFadeTag(line.text)      then addIssue(issues, "[FADE-TAG]") end
                    if config.check_has_t     and hasTransformTag(line.text) then addIssue(issues, "[TRANSFORM-TAG]") end
                    if config.check_has_k     and hasKaraokeTag(line.text)   then addIssue(issues, "[KARAOKE-TAG]") end
                    if config.check_has_comment and hasCommentBlock(line.text) then addIssue(issues, "[COMMENT-BLOCK]") end
                    if config.check_has_num   and hasNumeric(line.text)      then addIssue(issues, "[HAS-DIGITS]") end
                    if config.check_has_cjk   and hasCJKChars(line.text)     then addIssue(issues, "[HAS-CJK]") end

                    if config.check_dbl_space  ~= false and hasDoubleSpaceText(line.text) then addIssue(issues, "[DOUBLE-SPACE]") end
                    if config.check_edge_space ~= false and hasEdgeSpace(line.text)       then addIssue(issues, "[EDGE-SPACE]") end

                    if config.check_strong_excl     and hasStrongExclamation(clean) then addIssue(issues, "[STRONG-EXCL]") end
                    if config.check_strong_quest    and hasStrongQuestion(clean)    then addIssue(issues, "[STRONG-QUEST]") end
                    if config.check_mixed_emphasis  and hasMixedEmphasis(clean)     then addIssue(issues, "[MIXED-EMPHASIS]") end
                    if config.check_semicolon       and hasSemicolon(line.text)     then addIssue(issues, "[SEMICOLON]") end
                    if config.check_stutter         and hasStutter(clean)           then addIssue(issues, "[STUTTER]") end
                end
            end
        end
    end

    local checkGaps = config.gap_ms > 0 or config.large_gap_ms > 0 or config.gap_mark_continuous
    local adjacent = (checkGaps or config.check_overlap ~= false) and buildAdjacentSelection(subs, sel) or {}
    if config.check_overlap ~= false then
        local latest, overlapSet = nil, {}
        for _, item in ipairs(adjacent) do
            if latest and item.line.start_time < latest.line.end_time then
                overlapSet[latest.index], overlapSet[item.index] = true, true
            end
            if not latest or item.line.end_time > latest.line.end_time then latest = item end
        end
        for index in pairs(overlapSet) do addIssue(issueMap[index], "[OVERLAP]") end
    end
    for i = 1, checkGaps and #adjacent - 1 or 0 do
        local prev, line = adjacent[i], adjacent[i + 1]
        local gap = line.line.start_time - prev.line.end_time
        local short = (gap == 0 and config.gap_mark_continuous) or (gap > 0 and gap <= config.gap_ms)
        local large = config.large_gap_ms > 0 and gap > config.large_gap_ms
        if (short or large) and not (config.gap_ignore_kf and kfs
            and (keyframeNeighbors(msToFrame(prev.line.end_time), kfs) or keyframeNeighbors(msToFrame(line.line.start_time), kfs))) then
            local marker = gapMarker(short and "SHORT-GAP" or "LARGE-GAP", gap)
            addIssue(issueMap[prev.index], marker)
            addIssue(issueMap[line.index], marker)
        end
    end

    writeMarkers(subs, sel, function(line, index)
        local issues = issueMap[index] or {}
        if #issues > 0 or config.clear_old then applyIssues(line, issues, config.clear_old) end
        if #issues == 0 then return false end
        linesWithIssues = linesWithIssues + 1
        for _, iss in ipairs(issues) do stats[iss] = (stats[iss] or 0) + 1 end
        return true
    end)

    local statList = {}
    for marker, count in pairs(stats) do table.insert(statList, marker .. ": " .. count) end
    table.sort(statList)
    local msg = string.format(L("msg_audit_done"), #sel, linesWithIssues,
                              #statList > 0 and table.concat(statList, "\n") or "—")
    showMsg(msg)
end

end

local DataImportOps = {}
do
TextOperations   = {}
TagOperations    = {}
TimingOperations = {}
MarkerOperations = {}

local function remapSelectionAfterInsertion(originalSel, insertedByIndex)
    local asc = {}
    for _, v in ipairs(originalSel or {}) do asc[#asc+1] = v end
    table.sort(asc)
    local newSel, shift = {}, 0
    for _, i in ipairs(asc) do
        local n = insertedByIndex[i] or 0
        for k = 0, n do newSel[#newSel+1] = i + shift + k end
        shift = shift + n
    end
    return newSel
end

function MarkerOperations.appendEffectText(line, value)
    value = trimText(value)
    if value == "" then return end
    local effect = normalizeString(line.effect)
    line.effect = effect == "" and value or effect .. " " .. value
end

function MarkerOperations.effectNumber(line)
    local effect = stripTags(line and line.effect or "")
    for sign, num in effect:gmatch("(%-?)(%d+)") do
        if #num ~= 14 then return tonumber(sign .. num) end
    end
    return nil
end

function MarkerOperations.effectRandomNumber(line)
    return stripTags(line and line.effect or ""):match("%f[%d](%d%d%d%d%d%d%d%d%d%d%d%d%d%d)%f[%D]")
end

function MarkerOperations.retainFoldEdge(line, pos, count)
    local extra = line.extra
    local fold = extra and extra._aegi_folddata
    if not fold then return end
    local side = fold:match("^([01]);")
    if (side == "0" and pos > 1) or (side == "1" and pos < count) then
        line.extra = Kite.LineOps.copy(extra)
        line.extra._aegi_folddata = nil
    end
end

function MarkerOperations.normalizeEffectTagSeparators(tags)
    return normalizeString(tags):gsub("%b{}", function(block)
        if block:match("^%{%s*\\") then return block:gsub(";", ",") end
        return block
    end)
end

local function hasVisibleSegmentText(text)
    local clean = stripComments(stripTags(text)):gsub("\\[Nnh]", " ")
    for _, c in ipairs(splitUtf8Chars(clean)) do
        if not isWhitespaceChar(c) then return true end
    end
    return false
end

local function ensureInheritedTags(segment, tags)
    segment = trimText(segment); tags = normalizeString(tags)
    if segment == "" then return "" end
    if tags ~= "" and not startsWith(segment, tags) then return tags .. segment end
    return segment
end

local function caseTextForSelection(subs, sel, mode)
    for _, index in ipairs(sel) do
        local line = subs[index]
        local inWord, pending, done = false, true, false
        mutateTextSections(line, function(value)
            local chars, i = splitUtf8Chars(value), 1
            while i <= #chars do
                local c = chars[i]
                if c == "\\" and chars[i+1] and chars[i+1]:match("^[Nnh]$") then
                    inWord = false
                    i = i + 2
                else
                    if isLetter(c) then
                        if mode == "upper" then chars[i] = unicodeUpper(c)
                        elseif mode == "lower" then chars[i] = unicodeLower(c)
                        elseif mode == "title" then chars[i] = not inWord and unicodeUpper(c) or unicodeLower(c)
                        elseif mode == "sentence" then chars[i] = pending and unicodeUpper(c) or unicodeLower(c)
                        elseif not done then chars[i] = mode == "first_upper" and unicodeUpper(c) or unicodeLower(c) end
                        inWord, pending, done = true, false, true
                    else
                        if isWhitespaceChar(c) or isPunctuationChar(c) then inWord = false end
                        if sentenceSplitChars[c] then pending = true
                        elseif not isWhitespaceChar(c) and not isPunctuationChar(c) then pending = false end
                    end
                    i = i + 1
                end
            end
            return table.concat(chars)
        end)
        subs[index] = line
    end
end

local function changeFirstLetter(value, upper)
    local chars = splitUtf8Chars(value)
    for i, c in ipairs(chars) do
        if isLetter(c) then
            chars[i] = upper and unicodeUpper(c) or unicodeLower(c)
            return table.concat(chars), true
        end
    end
    return table.concat(chars), false
end

local function addEndingEllipsisText(value)
    local tags, body = splitLeadingBraceBlocks(value)
    body = trimText(body)
    local trailingTags
    body, trailingTags = splitTrailingTagBlocks(body)
    if body == "" then return value end
    local suffix, changed = "", true
    while changed do
        changed = false
        if endsWith(body, "?") or endsWith(body, "!") then
            suffix = body:sub(-1) .. suffix
            body = trimText(body:sub(1, -2))
            changed = true
        end
    end
    local stripping = true
    while stripping do
        stripping = false
        local b = body:gsub("[ \t-\r]*%.+[ \t-\r]*$", "")
        if b ~= body then body = b; stripping = true end
        if endsWith(body, horizontalEllipsis) or endsWith(body, twoDotLeader) then
            body = trimText(unicodeSub(body, 1, -2)); stripping = true
        end
    end
    return tags .. trimText(body) .. "..." .. suffix .. trailingTags
end

local function normalizeQuotesText(v)
    return normalizeString(v)
        :gsub(leftDoubleQuote,"\""):gsub(rightDoubleQuote,"\"")
        :gsub(doubleLowQuote,"\""):gsub(doubleHighReversedQuote,"\"")
        :gsub(leftGuillemet,"\""):gsub(rightGuillemet,"\"")
        :gsub(leftSingleGuillemet,"\""):gsub(rightSingleGuillemet,"\"")
        :gsub(leftSingleQuote,"'"):gsub(rightSingleQuote,"'")
        :gsub(singleLowQuote,"'"):gsub(singleHighReversedQuote,"'")
end

local function toLatinQuotesText(value, state)
    local chars = splitUtf8Chars(normalizeString(value))
    local out = {}
    for i, ch in ipairs(chars) do
        local prev, nxt = chars[i-1], chars[i+1]
        local letterContext = prev and nxt and isLetter(prev) and isLetter(nxt)
        if ch == leftDoubleQuote or ch == doubleLowQuote then
            out[#out+1] = leftGuillemet
        elseif ch == rightDoubleQuote or ch == doubleHighReversedQuote then
            out[#out+1] = rightGuillemet
        elseif ch == leftSingleGuillemet then
            out[#out+1] = leftGuillemet
        elseif ch == rightSingleGuillemet then
            out[#out+1] = rightGuillemet
        elseif ch == leftSingleQuote or ch == singleLowQuote then
            out[#out+1] = leftGuillemet
        elseif ch == rightSingleQuote or ch == singleHighReversedQuote then
            if letterContext then out[#out+1] = "'" else out[#out+1] = rightGuillemet end
        elseif ch == "\"" then
            if state.double then out[#out+1] = rightGuillemet; state.double = false
            else out[#out+1] = leftGuillemet; state.double = true end
        elseif ch == "'" then
            if letterContext then out[#out+1] = "'"
            elseif state.single then out[#out+1] = rightGuillemet; state.single = false
            else out[#out+1] = leftGuillemet; state.single = true end
        else
            out[#out+1] = ch
        end
    end
    return table.concat(out)
end

local function normalizeDashesText(v)
    v = normalizeString(v):gsub(enDash,"-"):gsub(emDash,"-"):gsub(horizontalBar,"-"):gsub(minusSign,"-")
    v = v:gsub("[ \t-\r]+%-[ \t-\r]+", " - "):gsub("[ \t-\r]+%-%-", "--")
    return v
end

local function toggleWrappedPunctuation(text, opening, closing)
    local tags, body = splitLeadingBraceBlocks(text)
    body = trimText(body)
    if body == "" then return text end
    local trailingTags
    body, trailingTags = splitTrailingTagBlocks(body)
    if startsWith(body, opening) and endsWith(body, closing) then
        body = body:sub(#opening + 1, #body - #closing); body = trimText(body)
        if body ~= "" and not (body:match("[%.%!%?]$") or endsWith(body, horizontalEllipsis)) then
            body = body .. "."
        end
        return tags .. body .. trailingTags
    end
    if startsWith(body, opening) and not endsWith(body, closing) then
        local clean = stripTags(body):sub(#opening + 1)
        if not clean:find(closing, 1, true) then return tags .. body .. closing .. trailingTags end
        return text
    end
    if not startsWith(body, opening) and endsWith(body, closing) then
        local clean = stripTags(body); clean = clean:sub(1, #clean - #closing)
        local paired = false
        if #opening > 1 then
            for c in opening:gmatch(utf8CharPattern) do
                if clean:find(c, 1, true) then paired = true; break end
            end
        else
            if clean:find(opening, 1, true) then paired = true end
        end
        if not paired then return tags .. opening .. trimText(body) .. trailingTags end
        return text
    end
    if not body:match("%.%.[ \t-\r]*$") and not endsWith(trimText(body), horizontalEllipsis) then
        body = body:gsub("%.[ \t-\r]*$", "")
    end
    return tags .. opening .. trimText(body) .. closing .. trailingTags
end

function TextOperations.toggleAlignment(subs, sel)
    for _, i in ipairs(sel) do
        local line = subs[i]; local text = normalizeString(line.text)
        if hasOverridePattern(text, "\\an8") then
            text = removeOverridePattern(text, "\\an8")
        else
            text = removeOverridePattern(text, "\\an%d")
            local leading, body = splitLeadingBraceBlocks(text)
            local applied = false
            text = mutateOverrideBlocks(leading, function(block)
                if applied then return block end
                local inner = block:sub(2, -2); inner = "\\an8" .. inner
                applied = true; return "{" .. inner .. "}"
            end) .. body
            if not applied then text = insertOverrideAfterLeadingComments(text, "{\\an8}") end
        end
        line.text = text; subs[i] = line
    end
end

function TextOperations.toggleItalics(subs, sel)
    for _, i in ipairs(sel) do
        local line = subs[i]; local text = normalizeString(line.text)
        if hasOverridePattern(text, "\\i1") then
            text = removeOverridePattern(text, "\\i[01]")
        else
            local leading, body = splitLeadingBraceBlocks(text)
            local applied = false
            text = mutateOverrideBlocks(leading, function(block)
                if applied then return block end
                local inner = block:sub(2, -2)
                if inner:match("\\i%d") then inner = inner:gsub("\\i%d", "\\i1", 1)
                else inner = inner .. "\\i1" end
                applied = true; return "{" .. inner .. "}"
            end) .. body
            if not applied then text = insertOverrideAfterLeadingComments(text, "{\\i1}") end
        end
        line.text = text; subs[i] = line
    end
end

function TextOperations.toUppercase(subs, sel) caseTextForSelection(subs, sel, "upper") end
function TextOperations.toLowercase(subs, sel) caseTextForSelection(subs, sel, "lower") end
function TextOperations.toTitleCase(subs, sel) caseTextForSelection(subs, sel, "title") end
function TextOperations.toSentenceCase(subs, sel) caseTextForSelection(subs, sel, "sentence") end
function TextOperations.capitalizeFirst(subs, sel) caseTextForSelection(subs, sel, "first_upper") end
function TextOperations.lowercaseFirst(subs, sel) caseTextForSelection(subs, sel, "first_lower") end

function TextOperations.formatEllipsis(subs, sel)
    for _, i in ipairs(sel) do
        local l = subs[i]
        mutateTextSections(l, function(t)
            t = t:gsub(horizontalEllipsis, "...")
            t = t:gsub(twoDotLeader, "...")
            t = t:gsub("%.%.+", "...")
            t = t:gsub("[ \t-\r]+%.%.%.", "...")
            return t
        end)
        subs[i] = l
    end
end
function TextOperations.eraseLeadingEllipsis(subs, sel)
    for _, i in ipairs(sel) do
        local l = subs[i]
        local tags, body = splitLeadingBraceBlocks(l.text)
        l.text = tags .. stripLeadingEllipsisText(body)
        subs[i] = l
    end
end
local function splitTrailingTextSuffix(value)
    local text = normalizeString(value)
    local suffix = ""
    local peeling = true
    while peeling and text ~= "" do
        peeling = false
        local trailingSpace = text:match("([ \t-\r]+)$")
        if trailingSpace then
            text = text:sub(1, #text - #trailingSpace)
            suffix = trailingSpace .. suffix
            peeling = true
        end
        local s = text:find("%b{}$")
        if s then
            suffix = text:sub(s) .. suffix
            text = text:sub(1, s - 1)
            peeling = true
        else
            local chars = splitUtf8Chars(text)
            local last = chars[#chars]
            if last and closingPunctuation[last] then
                suffix = last .. suffix
                text = joinRange(chars, 1, #chars - 1)
                peeling = true
            end
        end
    end
    return text, suffix
end
local function eraseInnerEllipsisText(value)
    local text, suffix = splitTrailingTextSuffix(value)
    local punctuation = text:match("[!?]+$")
    if punctuation then text, suffix = text:sub(1, -#punctuation - 1), punctuation .. suffix end
    local ending = ""
    local dots = text:match("(%.%.%.+)$")
    if dots then
        ending = dots
        text = text:sub(1, #text - #dots)
    elseif endsWith(text, horizontalEllipsis) or endsWith(text, twoDotLeader) then
        local chars = splitUtf8Chars(text)
        ending = chars[#chars]
        text = joinRange(chars, 1, #chars - 1)
    end
    local function normalizeDots(part)
        return part:gsub(horizontalEllipsis, "..."):gsub(twoDotLeader, "...")
    end
    local plain, offset = normalizeDots(stripComments(stripTags(text))), 0
    text = mutateTextOutsideBlocks(text, function(part)
        part = normalizeDots(part)
        local changed = part:gsub("()%.%.%.+()", function(first, last)
            local left, right = plain:sub(1, offset + first - 1), plain:sub(offset + last)
            if left == "" or right == "" or left:match("%s$") or right:match("^[%s,;:.!?]")
               or left:match("\\[Nnh]$") or right:match("^\\[Nnh]") then return "" end
            return " "
        end)
        offset = offset + #part
        return changed
    end)
    return text .. ending .. suffix
end
function TextOperations.eraseInnerEllipsis(subs, sel)
    for _, i in ipairs(sel) do
        local l = subs[i]
        l.text = eraseInnerEllipsisText(l.text)
        subs[i] = l
    end
end
function TextOperations.addEndingEllipsis(subs, sel)
    for _, i in ipairs(sel) do local l = subs[i]; l.text = addEndingEllipsisText(l.text); subs[i] = l end
end
local function replaceFinalEllipsisText(value, replacement)
    local text, suffix = splitTrailingTextSuffix(value)
    local changed
    text, changed = text:gsub("%.%.+$", replacement, 1)
    if changed == 0 then text, changed = text:gsub(horizontalEllipsis .. "$", replacement, 1) end
    if changed == 0 then text, changed = text:gsub(twoDotLeader .. "$", replacement, 1) end
    if changed == 0 then return value end
    return text .. suffix
end
local function replaceFinalEllipsisForSelection(subs, sel, replacement)
    for _, i in ipairs(sel) do
        local l = subs[i]
        l.text = replaceFinalEllipsisText(l.text, replacement)
        subs[i] = l
    end
end
function TextOperations.ellipsisToComma(subs, sel) replaceFinalEllipsisForSelection(subs, sel, ",") end
function TextOperations.ellipsisToPeriod(subs, sel) replaceFinalEllipsisForSelection(subs, sel, ".") end
function TextOperations.normalizeQuotes(subs, sel)
    for _, i in ipairs(sel) do local l = subs[i]; mutateTextSections(l, normalizeQuotesText); subs[i] = l end
end
function TextOperations.toLatinQuotes(subs, sel)
    for _, i in ipairs(sel) do
        local line, state = subs[i], {}
        mutateTextSections(line, function(value) return toLatinQuotesText(value, state) end)
        subs[i] = line
    end
end
function TextOperations.normalizeDashes(subs, sel)
    for _, i in ipairs(sel) do local l = subs[i]; mutateTextSections(l, normalizeDashesText); subs[i] = l end
end
function TextOperations.trimTrailingSpaces(subs, sel)
    for _, i in ipairs(sel) do
        local l = subs[i]
        mutateTextSections(l, function(value) return value:gsub("[ \t]*\\([Nn])[ \t]*", "\\%1") end)
        local sections = Kite.LineOps.scanSections(l.text)
        for pos = #sections, 1, -1 do
            local part = sections[pos]
            if part.type == "text" then
                l.text = l.text:sub(1, part.start - 1) .. part.text:gsub("[ \t]+$", "") .. l.text:sub(part.finish + 1)
                if part.text:find("%S") then break end
            end
        end
        subs[i] = l
    end
end

local function togglePunctuationForSelection(subs, sel, opening, closing)
    for _, i in ipairs(sel) do local l = subs[i]; l.text = toggleWrappedPunctuation(l.text, opening, closing); subs[i] = l end
end
function TextOperations.toggleExclamation(subs, sel) togglePunctuationForSelection(subs, sel, invExclamation, "!") end
function TextOperations.toggleQuestion(subs, sel)    togglePunctuationForSelection(subs, sel, invQuestion, "?") end
function TextOperations.toggleBothSigns(subs, sel)   togglePunctuationForSelection(subs, sel, invExclamation .. invQuestion, "?!") end

function TextOperations.removeDuplicateLetters(subs, sel)
    for _, i in ipairs(sel) do local l = subs[i]; mutateTextSections(l, normalizeRepeatedLetters); subs[i] = l end
end

function TagOperations.extractTags(subs, sel)
    for _, i in ipairs(sel) do
        local l = subs[i]
        local initialTags, rest = splitLeadingTagBlocks(l.text)
        if initialTags ~= "" and not reservedEffect(l.effect) then
            local cur = normalizeString(l.effect)
            initialTags = initialTags:gsub(",", ";")
            l.effect = (cur ~= "" and (initialTags .. " " .. cur) or initialTags)
            l.text = rest
            subs[i] = l
        end
    end
end

function TagOperations.reinsertTags(subs, sel)
    for _, i in ipairs(sel) do
        local l = subs[i]
        local saved, rest = extractEffectTagBlocks(l.effect)
        if saved ~= "" and not reservedEffect(l.effect) then
            l.text = MarkerOperations.normalizeEffectTagSeparators(saved) .. normalizeString(l.text)
            l.effect = rest
            subs[i] = l
        end
    end
end

function MarkerOperations.numberEffects(subs, sel)
    local n = 0
    writeMarkers(subs, collectDialogueSelection(subs, sel), function(line)
        n = n + 1
        MarkerOperations.appendEffectText(line, tostring(n))
        return true
    end)
end

function MarkerOperations.collectRandomNumbers(subs)
    local used = {}
    for i = 1, #subs do
        local line = subs[i]
        local effect = normalizeString(line and line.effect or "")
        for n in effect:gmatch("%f[%d](%d%d%d%d%d%d%d%d%d%d%d%d%d%d)%f[%D]") do used[n] = true end
    end
    return used
end

function MarkerOperations.makeRandomNumber(used)
    local n
    repeat
        local out = {}
        for i = 1, 14 do out[i] = tostring(math.random(0, 9)) end
        n = table.concat(out)
    until not used[n]
    used[n] = true
    return n
end

function MarkerOperations.randomEffects(subs, sel)
    math.randomseed(os.time() + math.floor(os.clock() * 1000000) + (#sel * 7919))
    math.random(); math.random(); math.random()
    local used = MarkerOperations.collectRandomNumbers(subs)
    writeMarkers(subs, sel, function(line)
        MarkerOperations.appendEffectText(line, MarkerOperations.makeRandomNumber(used))
        return true
    end)
end

function MarkerOperations.collectFoldIds(subs)
    local used, grouped = {}, {}
    for i = 1, #subs do
        local line = subs[i]
        local extra = line and line.extra
        local data = type(extra) == "table" and extra["_aegi_folddata"] or nil
        local id = data and data:match("^%d+;%d+;(%d+)$")
        if id then
            used[tonumber(id)] = true
            local key = MarkerOperations.effectRandomNumber(line)
            if key then grouped[key] = true end
        end
    end
    return used, grouped
end

function MarkerOperations.nextFoldId(used)
    local id = math.floor(os.time() % 1000000000)
    if id < 1 then id = 1 end
    while used[id] do id = id + 1 end
    used[id] = true
    return id
end

function MarkerOperations.setFoldData(line, side, id)
    if type(line.extra) ~= "table" then line.extra = {} end
    line.extra["_aegi_folddata"] = tostring(side) .. ";0;" .. tostring(id)
end

function MarkerOperations.randomFolds(subs, sel)
    local used, grouped = MarkerOperations.collectFoldIds(subs)
    local groups, order, first, last = {}, {}
    local function flush()
        local index = first
        for _, group in ipairs(order) do
            if #group > 1 then
                local foldId = MarkerOperations.nextFoldId(used)
                MarkerOperations.setFoldData(group[1].line, 0, foldId)
                MarkerOperations.setFoldData(group[#group].line, 1, foldId)
            end
            for _, entry in ipairs(group) do
                if index ~= entry.index or #group > 1 then subs[index] = entry.line end
                index = index + 1
            end
        end
        groups, order, first, last = {}, {}, nil, nil
    end
    for _, i in ipairs(collectDialogueSelection(subs, sel)) do
        local line = subs[i]
        local id = MarkerOperations.effectRandomNumber(line) or i
        if grouped[id] or (line.extra and line.extra._aegi_folddata) then
            flush()
        else
            if last and i ~= last + 1 then flush() end
            first, last = first or i, i
            if not groups[id] then
                groups[id] = {}
                order[#order+1] = groups[id]
            end
            local group = groups[id]
            group[#group+1] = { index = i, line = cloneLine(line) }
        end
    end
    flush()
    return sel
end

function TagOperations.removeAllTags(subs, sel)
    for _, i in ipairs(sel) do
        local line = subs[i]; line.text = stripTags(line.text); subs[i] = line
    end
end

function TagOperations.removeComments(subs, sel)
    for _, i in ipairs(sel) do
        local line = subs[i]; line.text = stripComments(line.text); subs[i] = line
    end
end

local function mergeAdjacentTagBlocks(text)
    text = normalizeString(text)
    local out, last = {}, 0
    local i, n = 1, #text
    while i <= n do
        if text:sub(i, i) == "{" then
            local close = text:find("}", i, true)
            if not close then out[#out+1] = text:sub(i); break end
            local block = text:sub(i, close)
            local isTag = isOverrideBlock(block)
            if isTag and last > 0 then
                out[last] = out[last]:sub(1, -2) .. block:sub(2)
            else
                out[#out+1] = block
                last = isTag and #out or 0
            end
            i = close + 1
        else
            local nextBrace = text:find("{", i, true)
            local stop = nextBrace and nextBrace - 1 or n
            out[#out+1] = text:sub(i, stop)
            last = 0
            i = stop + 1
        end
    end
    return table.concat(out)
end

function TagOperations.mergeTags(subs, sel)
    for _, i in ipairs(sel) do
        local l = subs[i]
        local merged = mergeAdjacentTagBlocks(l.text)
        if merged ~= normalizeString(l.text) then
            l.text = merged
            subs[i] = l
        end
    end
end

function TagOperations.parseActor(subs, sel)
    local function allocDur(seg, T)
        T = math.floor(tonumber(T) or 0)
        if #seg == 0 or T < #seg * 10 then return nil end
        local c = 0
        for _, s in ipairs(seg) do
            local txt = visibleText(s.text):gsub("[ \t-\r]+", "")
            c = c + unicodeLenSafe(txt)
        end
        local remaining = math.floor(T / 10) - #seg
        local d, r = {}, remaining
        if c == 0 then
            local share = math.floor(remaining / #seg)
            for i = 1, #seg do d[i] = 1 + share end
            d[#seg] = d[#seg] + remaining - share * #seg
        else
            for i, s in ipairs(seg) do
                local txt = visibleText(s.text):gsub("[ \t-\r]+", "")
                local len = unicodeLenSafe(txt)
                if i == #seg then d[i] = 1 + r
                else local v = math.floor(remaining * len / c); d[i] = 1 + v; r = r - v end
            end
        end
        for i = 1, #d do d[i] = d[i] * 10 end
        d[#d] = d[#d] + T % 10
        return d
    end
    local function parseActorsAndSplit(text)
        local segments = {}
        local currentText, currentActor = "", nil
        local i, len = 1, text:len()
        local patterns = {
            "^%s*（(.-)）", "^%s*%((.-)%)", "^%s*%[(.-)%]",
            "^%s*【(.-)】", "^%s*［(.-)］", "^%s*｛(.-)｝",
            "^%s*〈(.-)〉", "^%s*《(.-)》", "^%s*「(.-)」",
            "^%s*『(.-)』", "^%s*〔(.-)〕",
        }
        while i <= len do
            local blockEnd = text:sub(i, i) == "{" and select(2, text:find("^%b{}", i))
            if blockEnd then
                currentText = currentText .. text:sub(i, blockEnd)
                i = blockEnd + 1
            else
                local sub = text:sub(i)
                local actorMatch, matchLen = nil, 0
                for _, pat in ipairs(patterns) do
                    local s, e, cap = sub:find(pat)
                    if s then actorMatch = cap; matchLen = e - s + 1; break end
                end
                if actorMatch then
                    local colon = sub:sub(matchLen + 1):match("^%s*:%s*")
                    matchLen = matchLen + #(colon or "")
                end
                if actorMatch and (not currentActor or hasVisibleSegmentText(currentText))
                   and trimText(actorMatch) ~= "" and not actorMatch:find("[,{}]")
                   and hasVisibleSegmentText(sub:sub(matchLen + 1)) then
                    if hasVisibleSegmentText(currentText) then
                        table.insert(segments, { actor = currentActor, text = currentText })
                        currentText = ""
                    end
                    i = i + matchLen; currentActor = trimText(actorMatch)
                else
                    local b = text:byte(i)
                    local cl = (b >= 240) and 4 or (b >= 224) and 3 or (b >= 192) and 2 or 1
                    currentText = currentText .. text:sub(i, i + cl - 1)
                    i = i + cl
                end
            end
        end
        if currentText ~= "" then table.insert(segments, { actor = currentActor, text = currentText }) end
        return segments
    end
    local lastActor = nil
    table.sort(sel)
    local shifts = 0
    local inserted = {}
    for pos, ix in ipairs(sel) do
        if pos > 1 and ix ~= sel[pos-1] + 1 then lastActor = nil end
        local i = ix + shifts
        local l = subs[i]
        if trimText(l.actor) ~= "" then lastActor = l.actor end
        local text = normalizeString(l.text)
        text = mutateTextOutsideBlocks(text, function(value)
            return value:gsub("<([^>]+)>", "{\\i1}%1{\\i0}"):gsub("＜(.-)＞", "{\\i1}%1{\\i0}")
        end)
        local prefix, payload = splitLeadingBraceBlocks(text)
        local simpleActor, simpleRest = payload:match("^%s*%[([^%]]+)%]%s*:%s*(.+)$")
        if not simpleActor then
            simpleActor, simpleRest = payload:match("^%s*([^:%[%(]+):%s*(.+)$")
            if simpleActor and (payload:match("^%s*[%a][%w+%.%-]*://") or simpleActor:match("^%s*%d+%s*$")
               or unicodeLenSafe(trimText(simpleActor)) > 24) then
                simpleActor, simpleRest = nil, nil
            end
        end
        if simpleActor and hasVisibleSegmentText(simpleRest) and not simpleActor:find("[\\{},]")
           and not simpleRest:find("[%[%(]") and not simpleRest:find("（", 1, true) then
            l.actor = trimText(simpleActor)
            l.text = prefix .. simpleRest
            lastActor = l.actor
            subs[i] = l
        else
            local parts = parseActorsAndSplit(text)
            local inherited = extractLeadingTagBlocks(text)
            for position, part in ipairs(parts) do
                local leading, body = splitLeadingBraceBlocks(trimText(part.text))
                part.text = leading .. trimText(body)
                if position > 1 then part.text = ensureInheritedTags(part.text, inherited) end
            end
            if #parts == 0 then
                if lastActor and trimText(l.actor) == "" then l.actor = lastActor; subs[i] = l end
            elseif #parts == 1 then
                local p = parts[1]
                if p.actor then l.actor = p.actor; lastActor = p.actor
                elseif lastActor and trimText(l.actor) == "" then l.actor = lastActor end
                l.text = p.text:gsub("^[ \t-\r]+", ""):gsub("[ \t-\r]+$", "")
                subs[i] = l
            else
                local dur = allocDur(parts, l.end_time - l.start_time)
                if dur then
                    local t = l.start_time
                    for j, p in ipairs(parts) do
                        local nl = cloneLine(l)
                        MarkerOperations.retainFoldEdge(nl, j, #parts)
                        nl.start_time = t; nl.end_time = t + dur[j]; t = nl.end_time
                        if p.actor then nl.actor = p.actor; lastActor = p.actor
                        elseif lastActor and trimText(nl.actor) == "" then nl.actor = lastActor end
                        nl.text = p.text:gsub("^[ \t-\r]+", ""):gsub("[ \t-\r]+$", "")
                        if j == 1 then subs[i] = nl else subs.insert(i + j - 1, nl); shifts = shifts + 1 end
                    end
                    inserted[ix] = #parts - 1
                end
            end
        end
    end
    return remapSelectionAfterInsertion(sel, inserted)
end

function TagOperations.swapComment(subs, sel)
    for _, i in ipairs(sel) do
        local l = subs[i]; local text = normalizeString(l.text); local out = {}; local lastIdx = 1
        for s, block, e in text:gmatch("()(%b{})()") do
            local before = text:sub(lastIdx, s - 1)
            if before ~= "" then
                if before:match("^%s+$") then out[#out+1] = before
                else out[#out+1] = "{" .. before .. "}" end
            end
            if block:match("^%{%s*\\") then out[#out+1] = block else out[#out+1] = block:sub(2, -2) end
            lastIdx = e
        end
        local tail = text:sub(lastIdx)
        if tail ~= "" then
            if tail:match("^%s+$") then out[#out+1] = tail else out[#out+1] = "{" .. tail .. "}" end
        end
        l.text = table.concat(out); subs[i] = l
    end
end

local function addStutterToText(value)
    local chars = splitUtf8Chars(value)
    if #chars == 0 then return value, false end
    local target, depth = nil, 0
    for idx, ch in ipairs(chars) do
        if ch == "{" then depth = depth + 1
        elseif ch == "}" then depth = math.max(0, depth - 1)
        elseif depth == 0 and isLetter(ch) and not (chars[idx-1] == "\\" and ch:match("[Nnh]")) then target = idx; break end
    end
    if not target then return value, false end
    if chars[target+1] == "-" and chars[target+2] and unicodeLower(chars[target+2]) == unicodeLower(chars[target]) then
        table.remove(chars, target + 2)
        table.remove(chars, target + 1)
        return table.concat(chars), true
    end
    local out = {}
    for idx, ch in ipairs(chars) do
        if idx == target then out[#out+1] = ch; out[#out+1] = "-"; out[#out+1] = ch
        else out[#out+1] = ch end
    end
    return table.concat(out), true
end

local function addAhPrefixToText(value)
    local chars = splitUtf8Chars(value)
    if #chars == 0 then return value, false end
    local prefix, idx = {}, 1
    while idx <= #chars do
        local ch = chars[idx]
        if ch == "\\" and chars[idx+1] and chars[idx+1]:match("[Nnh]") then
            prefix[#prefix+1] = ch .. chars[idx+1]
            idx = idx + 2
        elseif ch == invQuestion or ch == invExclamation then prefix[#prefix+1] = ch; idx = idx + 1
        elseif ch == "." then
            local dots, j = 0, idx
            while j <= #chars and chars[j] == "." do dots = dots + 1; j = j + 1 end
            if dots >= 2 then
                for _ = 1, dots do prefix[#prefix+1] = "." end
                idx = j
                while idx <= #chars and (chars[idx] == " " or chars[idx] == "\t") do idx = idx + 1 end
            else break end
        elseif ch == horizontalEllipsis or ch == twoDotLeader then
            prefix[#prefix+1] = ch; idx = idx + 1
            while idx <= #chars and (chars[idx] == " " or chars[idx] == "\t") do idx = idx + 1 end
        elseif ch == " " or ch == "\t" then idx = idx + 1
        else break end
    end
    if idx > #chars then return value, false end
    local firstLetter, depth = nil, 0
    for k = idx, #chars do
        if chars[k] == "{" then depth = depth + 1
        elseif chars[k] == "}" then depth = math.max(0, depth - 1)
        elseif depth == 0 and isLetter(chars[k]) then firstLetter = k; break end
    end
    if not firstLetter then return value, false end
    local matchA, matchB = true, true
    local lower = {"a","h",","}; local upper = {"A","h",","}
    for m = 1, 3 do
        local ci = firstLetter + m - 1
        if ci > #chars then matchA = false; matchB = false; break end
        if chars[ci] ~= lower[m] then matchA = false end
        if chars[ci] ~= upper[m] then matchB = false end
    end
    if matchA or matchB then
        for _ = 1, 3 do table.remove(chars, firstLetter) end
        while chars[firstLetter] == " " or chars[firstLetter] == "\t" do table.remove(chars, firstLetter) end
        if chars[firstLetter] then chars[firstLetter] = unicodeUpper(chars[firstLetter]) end
        return table.concat(chars), true
    end
    chars[firstLetter] = unicodeLower(chars[firstLetter])
    local out = {}
    for k = 1, #prefix do out[#out+1] = prefix[k] end
    out[#out+1] = "Ah, "
    for k = idx, #chars do out[#out+1] = chars[k] end
    return table.concat(out), true
end

local function mutateFirstText(subs, sel, transform)
    for _, i in ipairs(sel) do
        local line, done = subs[i], false
        mutateTextSections(line, function(value)
            if done then return value end
            local replaced, changed = transform(value)
            done = changed
            return replaced
        end)
        subs[i] = line
    end
end

function SmartOperations.injectStutter(subs, sel) mutateFirstText(subs, sel, addStutterToText) end
function SmartOperations.injectAhPrefix(subs, sel) mutateFirstText(subs, sel, addAhPrefixToText) end

function SmartOperations.removeHonorifics(subs, sel)
    local function removeFromText(text)
        return normalizeString(text)
            :gsub("%-san%f[%A]",      "{-san}")
            :gsub("%-tan%f[%A]",      "{-tan}")
            :gsub("%-chan%f[%A]",     "{-chan}")
            :gsub("%-kun%f[%A]",      "{-kun}")
            :gsub("%-sama%f[%A]",     "{-sama}")
            :gsub("%-niisan%f[%A]",   "{-niisan}")
            :gsub("%-oniisan%f[%A]",  "{-oniisan}")
            :gsub("%-oniichan%f[%A]", "{-oniichan}")
            :gsub("%-oneesan%f[%A]",  "{-oneesan}")
            :gsub("%-oneechan%f[%A]", "{-oneechan}")
            :gsub("%-neesama%f[%A]",  "{-neesama}")
            :gsub("%-sensei%f[%A]",   "{-sensei}")
            :gsub("%-se[mn]pai%f[%A]","{%0}")
            :gsub("%-dono%f[%A]",     "{-dono}")
            :gsub("{{", "{")
            :gsub("}}", "}")
            :gsub("({[^{}]-){(%-%a-)}([^{}]-})", "%1%2%3")
    end
    for _, i in ipairs(sel) do
        local l = subs[i]
        l.text = mutateTextOutsideBlocks(l.text, removeFromText)
        subs[i] = l
    end
end

function TimingOperations.removeLinebreaks(subs, sel)
    for _, i in ipairs(sel) do
        local line = subs[i]
        mutateTextSections(line, function(value) return value:gsub("\\[Nn]", " "):gsub("[ \t]+", " ") end)
        line.text = trimText(line.text)
        subs[i] = line
    end
end

function SmartOperations.clarifyCaption(subs, sel)
    for _, i in ipairs(sel) do
        local line, first = subs[i], true
        mutateTextSections(line, function(value)
            local clean = value:gsub("%b[]", ""):gsub("[ \t-\r]+", " ")
            if first then clean = clean:gsub("^%s+", ""); first = clean == "" end
            return clean
        end)
        line.text = trimText(line.text)
        subs[i] = line
    end
end

function SmartOperations.eraseBlankLines(subs, sel)
    local toDelete, deleteSet = {}, {}
    for _, i in ipairs(sel) do
        local l = subs[i]
        local clean = normalizeString(l.text):gsub("\\[Nn]", ""):gsub("[ \t-\r]+", "")
        if clean == "" and trimText(l.effect) == "" and trimText(l.actor) == "" and not next(l.extra or {}) then
            toDelete[#toDelete+1] = i
            deleteSet[i] = true
        end
    end
    table.sort(toDelete, function(a, b) return a > b end)
    for _, i in ipairs(toDelete) do subs.delete(i) end
    return remapSelectionAfterDeletion(subs, sel, deleteSet)
end

function SmartOperations.deleteCommentLines(subs, sel)
    local deleteSet = {}
    table.sort(sel, function(a, b) return a > b end)
    for _, i in ipairs(sel) do
        local l = subs[i]
        if isDialogue(l) and l.comment then
            subs.delete(i); deleteSet[i] = true
        end
    end
    return remapSelectionAfterDeletion(subs, sel, deleteSet)
end

function MarkerOperations.moveMatchingLines(subs, sel, predicate, toStart, compare)
    local selected, matching, other = {}, {}, {}
    for _, i in ipairs(sel) do selected[#selected+1] = { index = i, line = cloneLine(subs[i]) } end
    table.sort(selected, function(a, b) return a.index < b.index end)
    for _, item in ipairs(selected) do
        local target = predicate(item.line, item.index) and matching or other
        target[#target+1] = item
    end
    if compare then table.sort(matching, compare) end
    local first, second = toStart and matching or other, toStart and other or matching
    for _, item in ipairs(second) do first[#first+1] = item end
    for position, item in ipairs(selected) do
        if item.index ~= first[position].index then subs[item.index] = first[position].line end
    end
end
local function moveCommentLines(subs, sel, toStart)
    MarkerOperations.moveMatchingLines(subs, sel, function(line) return isDialogue(line) and line.comment end, toStart)
end
function SmartOperations.commentsToTop(subs, sel) moveCommentLines(subs, sel, true) end
function SmartOperations.commentsToBottom(subs, sel) moveCommentLines(subs, sel, false) end
function TagOperations.effectsToTop(subs, sel)
    MarkerOperations.moveMatchingLines(subs, sel, function(line) return isDialogue(line) and trimText(line.effect) ~= "" end, true)
end

function TimingOperations.keyframeIndex(kfs, frame)
    local lo, hi = 1, #kfs + 1
    while lo < hi do
        local mid = math.floor((lo + hi) / 2)
        if kfs[mid] < frame then lo = mid + 1 else hi = mid end
    end
    return lo
end

local function nearestKeyframe(frame, kfs, range)
    local pos = TimingOperations.keyframeIndex(kfs, frame)
    local left, right = kfs[pos-1], kfs[pos]
    local best = left and (not right or frame-left <= right-frame) and left or right
    if best and math.abs(best-frame) <= range then return best, math.abs(best-frame) end
end

function TimingOperations.directionalKeyframeMs(targetMs, kfs, limitMs, direction)
    local frame = msToFrame(targetMs)
    if not frame then return nil end
    local pos = direction == "back" and TimingOperations.keyframeIndex(kfs, frame) - 1 or TimingOperations.keyframeIndex(kfs, frame+1)
    local kfMs = kfs[pos] and frameToMs(kfs[pos])
    if kfMs then
        kfMs = math.max(0, kfMs)
        local dist = math.abs(kfMs - targetMs)
        if dist <= limitMs then return kfMs, dist end
    end
end

function SmartOperations.bidirectionalSnapping(subs, sel)
    local kfs = getKeyframes()
    if not kfs or #kfs == 0 then showMsg(L("err_no_keyframes")); return end
    local range = tonumber(currentConfig.bidir_snap_f) or 2
    if range < 0 then range = 0 end
    local modified, starts, ends = 0, 0, 0
    for _, i in ipairs(sel) do
        local line = subs[i]
        if isDialogue(line) and validateDuration(line) then
            local sf, ef = msToFrame(line.start_time), msToFrame(line.end_time)
            local skf, sdist, ekf, edist
            if sf then skf, sdist = nearestKeyframe(sf, kfs, range) end
            if ef then ekf, edist = nearestKeyframe(ef, kfs, range) end
            local oldStart, oldEnd = line.start_time, line.end_time
            local snapStart = skf and frameToMs(skf) or nil
            local snapEnd = ekf and frameToMs(ekf) or nil
            if snapStart then snapStart = math.max(0, snapStart) end
            local newStart = snapStart or oldStart
            local newEnd = snapEnd or oldEnd
            if snapStart or snapEnd then
                if newEnd <= newStart then
                    if snapStart and (not snapEnd or sdist <= edist) and oldEnd > snapStart then
                        newStart, newEnd = snapStart, oldEnd
                    elseif snapEnd and snapEnd > oldStart then
                        newStart, newEnd = oldStart, snapEnd
                    else
                        newStart, newEnd = oldStart, oldEnd
                    end
                end
                if newStart ~= oldStart or newEnd ~= oldEnd then
                    if newStart ~= oldStart then starts = starts + 1 end
                    if newEnd ~= oldEnd then ends = ends + 1 end
                    line.start_time, line.end_time = newStart, newEnd
                    subs[i] = line
                    modified = modified + 1
                end
            end
        end
    end
    showMsg(string.format(L("msg_bidir_done"), modified, starts, ends, range))
end

local function directionalSnap(subs, sel, edge, direction)
    local kfs = getKeyframes()
    if not kfs or #kfs == 0 then showMsg(L("err_no_keyframes")); return end
    local limit = tonumber(currentConfig.edge_snap_protect_ms) or defaultConfig.edge_snap_protect_ms
    limit = math.max(0, limit)
    if limit == 0 then return end
    for _, i in ipairs(sel) do
        local line = subs[i]
        if isDialogue(line) and validateDuration(line) then
            local oldStart, oldEnd = line.start_time, line.end_time
            local target = edge == "start" and oldStart or oldEnd
            local snapped = TimingOperations.directionalKeyframeMs(target, kfs, limit, direction)
            if snapped then
                if edge == "start" then
                    if snapped < oldEnd and snapped ~= oldStart then
                        line.start_time = snapped
                        subs[i] = line
                    end
                elseif snapped > oldStart and snapped ~= oldEnd then
                    line.end_time = snapped
                    subs[i] = line
                end
            end
        end
    end
end

function SmartOperations.startSnapBack(subs, sel) directionalSnap(subs, sel, "start", "back") end
function SmartOperations.startSnapForward(subs, sel) directionalSnap(subs, sel, "start", "forward") end
function SmartOperations.endSnapBack(subs, sel) directionalSnap(subs, sel, "end", "back") end
function SmartOperations.endSnapForward(subs, sel) directionalSnap(subs, sel, "end", "forward") end

function TimingOperations.timelineSnapshot(subs)
    local arr = {}
    for i = 1, #subs do
        local l = subs[i]
        if isEditableDialogue(l) and validateDuration(l) then
            arr[#arr+1] = { i = i, s = l.start_time, e = l.end_time }
        end
    end
    return arr
end

local function applySnapshotTime(subs, rec, s, e)
    local line = subs[rec.i]
    line.start_time, line.end_time = s, e
    subs[rec.i] = line
    rec.s, rec.e = s, e
end

local function selectionByStart(all, sel)
    local byIdx = {}
    for _, r in ipairs(all) do byIdx[r.i] = r end
    local order = {}
    for _, i in ipairs(sel) do if byIdx[i] then order[#order+1] = byIdx[i] end end
    table.sort(order, function(a, b)
        if a.s == b.s then return a.i < b.i end
        return a.s < b.s
    end)
    return order
end

local minNeighborDuration = 10

local function nudgeLead(subs, sel, edge)
    local step = normalizeNumber(currentConfig.lead_step_ms, defaultConfig.lead_step_ms)
    if step <= 0 then step = defaultConfig.lead_step_ms end
    local all = TimingOperations.timelineSnapshot(subs)
    for _, rec in ipairs(selectionByStart(all, sel)) do
        local bound, chained = nil, {}
        if edge == "in" then
            for _, r in ipairs(all) do
                if r ~= rec then
                    if r.e == rec.s and r.s < rec.s then chained[#chained+1] = r
                    elseif r.e < rec.s and (not bound or r.e > bound) then bound = r.e end
                end
            end
            local move
            if #chained > 0 then
                move = step
                for _, r in ipairs(chained) do move = math.min(move, r.e - r.s - minNeighborDuration) end
                move = math.min(move, rec.s - (bound or 0))
                if move > 0 then
                    for _, r in ipairs(chained) do applySnapshotTime(subs, r, r.s, r.e - move) end
                end
            else
                move = math.min(step, rec.s - (bound or 0))
            end
            if move > 0 then applySnapshotTime(subs, rec, rec.s - move, rec.e) end
        else
            for _, r in ipairs(all) do
                if r ~= rec then
                    if r.s == rec.e and r.e > rec.e then chained[#chained+1] = r
                    elseif r.s > rec.e and (not bound or r.s < bound) then bound = r.s end
                end
            end
            local move
            if #chained > 0 then
                move = bound and math.min(step, bound - rec.e) or step
                for _, r in ipairs(chained) do move = math.min(move, r.e - r.s - minNeighborDuration) end
                if move > 0 then
                    for _, r in ipairs(chained) do applySnapshotTime(subs, r, r.s + move, r.e) end
                end
            else
                move = bound and math.min(step, bound - rec.e) or step
            end
            if move > 0 then applySnapshotTime(subs, rec, rec.s, rec.e + move) end
        end
    end
end

local function nudgeLeadInward(subs, sel, edge)
    local step = normalizeNumber(currentConfig.lead_step_ms, defaultConfig.lead_step_ms)
    if step <= 0 then step = defaultConfig.lead_step_ms end
    local all = TimingOperations.timelineSnapshot(subs)
    for _, rec in ipairs(selectionByStart(all, sel)) do
        local move = math.min(step, rec.e - rec.s - minNeighborDuration)
        if move > 0 then
            if edge == "in" then
                local oldStart = rec.s
                for _, r in ipairs(all) do
                    if r ~= rec and r.e == oldStart and r.s < oldStart then
                        applySnapshotTime(subs, r, r.s, r.e + move)
                    end
                end
                applySnapshotTime(subs, rec, rec.s + move, rec.e)
            else
                local oldEnd = rec.e
                for _, r in ipairs(all) do
                    if r ~= rec and r.s == oldEnd and r.e > oldEnd then
                        applySnapshotTime(subs, r, r.s - move, r.e)
                    end
                end
                applySnapshotTime(subs, rec, rec.s, rec.e - move)
            end
        end
    end
end

local function chainToNeighbor(subs, sel, side)
    local cap = normalizeNumber(currentConfig.chain_max_ms, defaultConfig.chain_max_ms)
    cap = math.max(0, cap)
    if cap == 0 then return end
    local all = TimingOperations.timelineSnapshot(subs)
    for _, rec in ipairs(selectionByStart(all, sel)) do
        if side == "left" then
            local bound
            for _, r in ipairs(all) do
                if r ~= rec and r.e <= rec.s and (not bound or r.e > bound) then bound = r.e end
            end
            if bound and bound < rec.s and rec.s - bound <= cap then applySnapshotTime(subs, rec, bound, rec.e) end
        else
            local bound
            for _, r in ipairs(all) do
                if r ~= rec and r.s >= rec.e and (not bound or r.s < bound) then bound = r.s end
            end
            if bound and bound > rec.e and bound - rec.e <= cap then applySnapshotTime(subs, rec, rec.s, bound) end
        end
    end
end

function TimingOperations.addLeadIn(subs, sel)  nudgeLead(subs, sel, "in") end
function TimingOperations.addLeadInRight(subs, sel) nudgeLeadInward(subs, sel, "in") end
function TimingOperations.addLeadOutLeft(subs, sel) nudgeLeadInward(subs, sel, "out") end
function TimingOperations.addLeadOut(subs, sel) nudgeLead(subs, sel, "out") end
function TimingOperations.chainLeft(subs, sel)  chainToNeighbor(subs, sel, "left") end
function TimingOperations.chainRight(subs, sel) chainToNeighbor(subs, sel, "right") end
local function allocateDurationsByWeights(weights, totalDuration)
    local duration = math.floor(normalizeNumber(totalDuration, 0))
    local slots, count = math.floor(duration / 10), #weights
    if count == 0 or slots < count then return nil end
    local normalized, sum = {}, 0
    for i = 1, count do
        normalized[i] = math.max(0, normalizeNumber(weights[i], 0))
        sum = sum + normalized[i]
    end
    local alloc, used, cumulative = {}, 0, 0
    for i = 1, count - 1 do
        cumulative = cumulative + normalized[i]
        local fraction = sum > 0 and cumulative / sum or i / count
        local boundary = Kite.Core.clamp(Kite.Core.round(slots * fraction), used + 1, slots - (count - i))
        alloc[i] = (boundary - used) * 10
        used = boundary
    end
    alloc[count] = duration - used * 10
    return alloc
end

local function allocateTimeDuration(segments, totalDuration)
    local w = {}; for i, s in ipairs(segments) do w[i] = countCharacters(s) end
    return allocateDurationsByWeights(w, totalDuration)
end

local function canJoinSameText(a, b)
    if trimText(a.text) == "" or a.text ~= b.text then return false end
    for _, key in ipairs({"style","layer","actor","effect","margin_l","margin_r","margin_t","margin_b"}) do
        if a[key] ~= b[key] then return false end
    end
    return Kite.Core.shallowEqual(a.extra, b.extra)
end

function TimingOperations.copyTimes(subs, sel)
    table.sort(sel); if #sel < 2 then return end
    local src = subs[sel[1]]
    for n = 2, #sel do
        local l = subs[sel[n]]
        l.start_time, l.end_time = src.start_time, src.end_time
        subs[sel[n]] = l
    end
end

function TimingOperations.joinSameText(subs, sel)
    local selected, deleteSet = {}, {}
    for _, i in ipairs(sel) do selected[i] = true end
    table.sort(sel)
    Kite.LineOps.transaction(subs, function()
        for pos = #sel, 1, -1 do
            Kite.LineOps.checkCancelled()
            local i = sel[pos]
            if selected[i-1] then
                local l, prev = subs[i], subs[i-1]
                if isEditableDialogue(l) and isEditableDialogue(prev) and canJoinSameText(l, prev) then
                    prev.start_time = math.min(prev.start_time, l.start_time)
                    prev.end_time   = math.max(prev.end_time,   l.end_time)
                    subs[i-1] = prev; subs.delete(i); deleteSet[i] = true
                end
            end
        end
    end)
    return remapSelectionAfterDeletion(subs, sel, deleteSet)
end

local function joinableText(text)
    local content = Kite.LineOps.analyzeText(text)
    if content.has_drawing or content.visible == "" or content.visible ~= content.plain then return nil end
    return content.visible
end

local function joinOverlapSentenceParts(lines)
    local parts = {}
    for pos, entry in ipairs(lines) do
        local text = joinableText(entry.line.text)
        if not text then return "" end
        text = trimText(text:gsub("[ \t-\r]+", " "))
        if text ~= "" then
            if pos < #lines then text = replaceFinalEllipsisText(text, ",") end
            if pos > 1 then text = changeFirstLetter(text, false) end
            parts[#parts+1] = text
        end
    end
    return joinTextParts(parts)
end

local function joinOverlapGroups(subs, sel, sentences)
    if not sel or #sel < 2 then return sel end
    local entries = {}
    for _, index in ipairs(sel) do
        local line = subs[index]
        if isEditableDialogue(line) and validateDuration(line) and (not sentences or not isVectorDrawing(line)) then
            entries[#entries+1] = {
                index = index,
                line = line,
                start_time = line.start_time,
                end_time = line.end_time,
            }
        end
    end
    if #entries < 2 then return sel end
    table.sort(entries, function(a, b)
        if a.start_time ~= b.start_time then return a.start_time < b.start_time end
        if a.end_time ~= b.end_time then return a.end_time < b.end_time end
        return a.index < b.index
    end)

    local groups, current = {}, nil
    for _, entry in ipairs(entries) do
        if not current then
            current = { start_time = entry.start_time, end_time = entry.end_time, lines = { entry } }
        elseif entry.start_time < current.end_time then
            current.lines[#current.lines+1] = entry
            if entry.end_time > current.end_time then current.end_time = entry.end_time end
        else
            groups[#groups+1] = current
            current = { start_time = entry.start_time, end_time = entry.end_time, lines = { entry } }
        end
    end
    if current then groups[#groups+1] = current end

    local replacements, deleteSet, deleted = {}, {}, {}
    for _, group in ipairs(groups) do
        if #group.lines > 1 then
            if sentences then table.sort(group.lines, function(a, b) return a.index < b.index end) end
            local base = group.lines[1]
            local joined = cloneLine(base.line)
            local text
            if sentences then
                text = joinOverlapSentenceParts(group.lines)
                if text ~= "" then text = extractLeadingTagBlocks(base.line.text) .. text end
            else
                local parts = {}
                for _, entry in ipairs(group.lines) do parts[#parts+1] = entry.line.text or "" end
                text = table.concat(parts, "\\N")
            end
            if not sentences or text ~= "" then
                joined.start_time, joined.end_time = group.start_time, group.end_time
                joined.text = text
                replacements[#replacements+1] = { index = base.index, line = joined }
                for pos = 2, #group.lines do
                    local index = group.lines[pos].index
                    deleteSet[index] = true
                    deleted[#deleted+1] = index
                end
            end
        end
    end
    if #deleted == 0 then return sel end

    local function applyJoinPlan()
        for _, replacement in ipairs(replacements) do subs[replacement.index] = replacement.line end
        table.sort(deleted, function(a, b) return a > b end)
        for _, index in ipairs(deleted) do subs.delete(index) end
    end
    Kite.LineOps.transaction(subs, applyJoinPlan)
    return remapSelectionAfterDeletion(subs, sel, deleteSet)
end

function TimingOperations.joinOverlaps(subs, sel) return joinOverlapGroups(subs, sel, false) end
function TimingOperations.joinOverlapSentences(subs, sel) return joinOverlapGroups(subs, sel, true) end

function TimingOperations.sortByLength(subs, sel)
    table.sort(sel)
    local items = {}
    for _, i in ipairs(sel) do
        items[#items+1] = { index = i, line = cloneLine(subs[i]), count = countCharacters(subs[i].text) }
    end
    table.sort(items, function(a, b)
        if a.count == b.count and a.line.text == b.line.text then return a.index < b.index end
        if a.count == b.count then return normalizeString(a.line.text) < normalizeString(b.line.text) end
        return a.count > b.count
    end)
    for idx, i in ipairs(sel) do subs[i] = items[idx].line end
end

local function calcCPS(line)
    local d = (line.end_time - line.start_time) / 1000
    if d <= 0 then return 0 end
    return countCharacters(line.text) / d
end

function TimingOperations.sortByCPS(subs, sel)
    table.sort(sel)
    local items = {}
    for _, i in ipairs(sel) do
        items[#items+1] = { index = i, line = cloneLine(subs[i]), cps = calcCPS(subs[i]) }
    end
    table.sort(items, function(a, b)
        if a.cps == b.cps and a.line.text == b.line.text then return a.index < b.index end
        if a.cps == b.cps then return normalizeString(a.line.text) < normalizeString(b.line.text) end
        return a.cps > b.cps
    end)
    for idx, i in ipairs(sel) do subs[i] = items[idx].line end
end

function TimingOperations.sortByEvenOdd(subs, sel)
    local sorted = {}
    for _, i in ipairs(sel) do sorted[#sorted+1] = i end
    table.sort(sorted)
    local odds, evens, others = {}, {}, {}
    for _, i in ipairs(sorted) do
        local line = cloneLine(subs[i])
        local n = MarkerOperations.effectNumber(line)
        if n == nil then
            others[#others+1] = line
        elseif math.abs(n) % 2 == 1 then
            odds[#odds+1] = line
        else
            evens[#evens+1] = line
        end
    end
    local out = {}
    for _, line in ipairs(odds) do out[#out+1] = line end
    for _, line in ipairs(evens) do out[#out+1] = line end
    for _, line in ipairs(others) do out[#out+1] = line end
    for pos, i in ipairs(sorted) do subs[i] = out[pos] end
    return sel
end

function TimingOperations.showCPS(subs, sel)
    local totalChars, totalMs, maxCps, maxIdx = 0, 0, 0, nil
    local measured = 0
    for _, i in ipairs(sel) do
        local l = subs[i]
        if validateDuration(l) then
            measured = measured + 1
            local c = countCharacters(l.text)
            local cps = calcCPS(l)
            totalChars = totalChars + c
            totalMs    = totalMs    + (l.end_time - l.start_time)
            if cps > maxCps then maxCps = cps; maxIdx = i end
        end
    end
    local avg = totalMs > 0 and totalChars / (totalMs / 1000) or 0
    showMsg(string.format(L("msg_avg_cps"), measured, avg) .. string.format("\nMax CPS: %.2f%s", maxCps,
        maxIdx and (" on line " .. tostring(maxIdx)) or ""))
end

function TimingOperations.timePicker(subs, sel)
    if #sel == 0 then showMsg(L("err_no_selection")); return sel end
    table.sort(sel)

    local btn, res = aegisub.dialog.display({
        { class="checkbox", name="include_partial", label=L("lbl_include_partial"), value=true, x=0, y=0, width=6, height=1 },
    }, { L("btn_ok"), L("btn_cancel") }, { close = L("btn_cancel") })
    if btn ~= L("btn_ok") then return sel end

    local minStart, maxEnd
    for _, i in ipairs(sel) do
        local l = subs[i]
        if isEditableDialogue(l) and validateDuration(l) then
            if not minStart or l.start_time < minStart then minStart = l.start_time end
            if not maxEnd or l.end_time > maxEnd then maxEnd = l.end_time end
        end
    end
    if not minStart or not maxEnd then showMsg(L("err_no_active_dialogue")); return sel end

    local includePartial = res.include_partial
    local newSel = {}
    for i = 1, #subs do
        local l = subs[i]
        if isEditableDialogue(l) and validateDuration(l) then
            local inRange
            if includePartial then
                inRange = l.start_time < maxEnd and l.end_time > minStart
            else
                inRange = l.start_time >= minStart and l.end_time <= maxEnd
            end
            if inRange then newSel[#newSel+1] = i end
        end
    end
    showMsg(string.format(
        "Time range: %s - %s\nMode: %s\nActive dialogue lines selected: %d",
        msToAssTime(minStart),
        msToAssTime(maxEnd),
        includePartial and "partial overlap" or "fully contained",
        #newSel
    ))
    return newSel
end

local function parseDialogueRaw(line)
    local prefix, fields = splitEventLine(line:gsub("^\239\187\191", ""):gsub("^%s+", ""))
    if not prefix then return nil end
    local function time(value)
        value = trimText(value)
        if value:match("^%d+:%d+:%d+$") then value = value .. ".00" end
        return assTimeToMs(value)
    end
    local startTime, endTime = time(fields[2]), time(fields[3])
    if not startTime or not endTime or endTime < startTime then return nil end
    for _, index in ipairs({1,6,7,8}) do
        local value = trimText(fields[index])
        if value ~= "" and not value:match("^[+-]?%d+$") then return nil end
    end
    return {
        class="dialogue", comment=prefix=="Comment", layer=tonumber(fields[1]) or 0,
        start_time=startTime, end_time=endTime, style=fields[4], actor=fields[5],
        margin_l=tonumber(fields[6]) or 0, margin_r=tonumber(fields[7]) or 0,
        margin_t=tonumber(fields[8]) or 0, effect=fields[9], text=fields[10]:gsub("^%{=%d+[=%d]*%}", ""),
    }
end

function DataImportOps.splitImportLines(content, allowText)
    local lines = {}
    for line in normalizeString(content):gmatch("[^\r\n]+") do
        Kite.LineOps.checkCancelled()
        line = line:gsub("^\239\187\191", "")
        if trimText(line) ~= "" then
            local parsed = parseDialogueRaw(line)
            if not parsed then
                if not allowText or line:match("^%s*Dialogue:") or line:match("^%s*Comment:") then
                    error(string.format(UI.text("invalid_ass_row"), #lines + 1), 0)
                end
                parsed = {text=trimText(line)}
            end
            lines[#lines+1] = parsed
        end
    end
    return lines
end

function DataImportOps.importComment(text)
    if text:match("^%{[^{}\\]+%}$") then return text end
    local plain = Kite.LineOps.analyzeText(text).plain
    if plain == "" or plain:find("[{}\\]") then error(UI.text("unsupported_comment"), 0) end
    return "{" .. plain .. "}"
end

function TimingOperations.importText(subs, sel)
    table.sort(sel); if #sel == 0 then return end
    local btn, res = aegisub.dialog.display({
        { class="label",    label=L("lbl_paste_dialogue"), x=0, y=0, width=8, height=1 },
        { class="textbox",  name="content", text="", x=0, y=1, width=80, height=16 },
        { class="checkbox", name="as_comment", label=L("lbl_import_as_comments"), value=false, x=0, y=17, width=8, height=1 }
    }, { L("btn_import"), L("btn_cancel") })
    if btn ~= L("btn_import") then return end
    local entries = DataImportOps.splitImportLines(res.content, true)
    if #entries == 0 then return end
    local insertAfter = sel[#sel]
    local source = subs[insertAfter]
    return Kite.LineOps.transaction(subs, function()
        local newSel = {}
        for _, i in ipairs(sel) do newSel[#newSel+1] = i end
        for idx, entry in ipairs(entries) do
            Kite.LineOps.checkCancelled()
            local line = cloneLine(sel[idx] and subs[sel[idx]] or source)
            if entry.style then
                for key, value in pairs(entry) do line[key] = value end
            else
                line.text = res.as_comment and DataImportOps.importComment(entry.text) or entry.text
            end
            if idx >= #sel and #entries > #sel then
                if idx > #sel then line.extra = {_aegi_folddata=source.extra and source.extra._aegi_folddata} end
                MarkerOperations.retainFoldEdge(line, idx - #sel + 1, #entries - #sel + 1)
            end
            if sel[idx] then subs[sel[idx]] = line
            else
                local index = insertAfter + idx - #sel
                subs.insert(index, line)
                newSel[#newSel+1] = index
            end
        end
        return newSel
    end)
end

function TimingOperations.joinLines(subs, sel, mode)
    sel = collectEditableSelection(subs, sel)
    if #sel < (mode == "phrase" and 1 or 2) or (mode == "second" and #sel ~= 2) then return sel end
    table.sort(sel)
    local first = subs[sel[1]]
    local merged = cloneLine(first)
    if mode == "second" or mode == "last" then
        merged.text = subs[sel[#sel]].text
    else
        local parts = {}
        for _, i in ipairs(sel) do
            local text = joinableText(subs[i].text)
            if not text then
                showMsg(({en="Joinator cannot combine drawings, hidden text or rows without visible text.",
                    es="Joinator no puede combinar dibujos, texto oculto ni filas sin texto visible.",
                    pt="O Joinator não pode combinar desenhos, texto oculto ou linhas sem texto visível."})[currentLang])
                return sel
            end
            parts[#parts+1] = text
        end
        local mergedText = TimingOperations.Join.text(parts, mode)
        if mergedText == "" then return sel end
        merged.text = extractLeadingTagBlocks(first.text) .. mergedText
    end
    for _, index in ipairs(sel) do
        merged.start_time = math.min(merged.start_time, subs[index].start_time)
        merged.end_time = math.max(merged.end_time, subs[index].end_time)
    end
    subs[sel[1]] = merged
    for k = #sel, 2, -1 do subs.delete(sel[k]) end
    return { sel[1] }
end

SmartOperations.Split = (function()
local Core, LineOps, UI = Kite.Core, Kite.LineOps, KiteUI
local Split = {}
local floor, ceil, min, max, abs, log = math.floor, math.ceil, math.min, math.max, math.abs, math.log
local trim, clamp = trimText, Core.clamp
local settings = UI.settings(script_namespace .. ".SmartSplit", script_version, {main={mode="Continuo", wave_path=""}})
local cache = {}
local CANCEL = {}
local function checkCancelled()
    if aegisub.progress and aegisub.progress.is_cancelled and aegisub.progress.is_cancelled() then error(CANCEL, 0) end
end
local function progress(label, percent)
    checkCancelled()
    LineOps.progress(label, percent)
end
local function round10(value) return Core.round(value / 10) * 10 end
local function addFlag(flags, flag) flags[flag] = true end


local terminals, closers = sentenceSplitChars, closingPunctuation
local whitespace = isWhitespaceChar
local hasText = hasVisibleSegmentText
Split.abbreviations = {sr=true, sra=true, srta=true, dr=true, dra=true, prof=true, ud=true, uds=true, etc=true}

local function internalPunctuation(chars, i)
    local ch = chars[i]
    if (ch == "." or ch == "," or ch == ":") and (chars[i-1] or ""):match("%d") and (chars[i+1] or ""):match("%d") then
        return true
    end
    if ch ~= "." or chars[i+1] == "." then return false end
    local from = i
    while from > 1 and isLetter(chars[from-1]) do from = from - 1 end
    local word = joinRange(chars, from, i-1)
    if Split.abbreviations[unicodeLower(word)] then return true end
    if word:match("^[A-Z][A-Z]?$") then
        local before = joinRange(chars, math.max(1, from-4), from-1)
        local after = joinRange(chars, i+1, math.min(i+4, #chars))
        return before:match("%u%u?%.%s*$") or after:match("^%s*%u%u?%.")
    end
    return false
end

function Split.inheritedTags(block)
    return LineOps.removeTagCalls(block, {"k", "kf", "ko", "kt"})
end

function Split.sentences(text, comma)
    local chars, output, part, history = splitUtf8Chars(text), {}, {}, {}
    local inherited, i = "", 1
    local function flush()
        local value = trim(table.concat(part))
        if hasText(value) then
            output[#output+1] = inherited .. value
        elseif value ~= "" and #output > 0 then
            output[#output] = output[#output] .. value
        end
        part = {}
        inherited = table.concat(history)
    end
    while i <= #chars do
        if chars[i] == "{" then
            local block = {}
            repeat
                local ch = chars[i]
                block[#block+1] = ch
                i = i + 1
                if ch == "}" then break end
            until i > #chars
            block = table.concat(block)
            part[#part+1] = block
            if isOverrideBlock(block) then history[#history+1] = Split.inheritedTags(block) end
        else
            local ch = chars[i]
            part[#part+1] = ch
            local split = terminals[ch] or (comma and commaSplitChars[ch]) or (ch == "-" and chars[i-1] == " " and chars[i+1] == " ")
            if split and internalPunctuation(chars, i) then split = false end
            i = i + 1
            if split then
                while terminals[chars[i]] or (comma and commaSplitChars[chars[i]]) do part[#part+1] = chars[i]; i = i+1 end
                while closers[chars[i]] do part[#part+1] = chars[i]; i = i+1 end
                flush()
                while whitespace(chars[i]) or (chars[i] == "\\" and (chars[i+1] == "N" or chars[i+1] == "n")) do
                    i = i + (chars[i] == "\\" and 2 or 1)
                end
            end
        end
    end
    flush()
    return output
end

local function textWeight(text)
    local n = 0
    for _, ch in ipairs(LineOps.graphemes(LineOps.visibleText(text))) do
        if not whitespace(ch) and not ch:match("^%p$") and not utf8PunctuationChars[ch] then n = n+1 end
    end
    return max(1, n)
end



function Split.readWave(path)
    return Timing.Waveform.read(path, progress, checkCancelled)
end

local function runs(mask)
    local result, i = {}, 1
    while i <= #mask do
        local first, value = i, mask[i]
        repeat i=i+1 until i>#mask or mask[i] ~= value
        result[#result+1] = {a=first, b=i-1, active=value}
    end
    return result
end
local function percentile(sorted, fraction)
    return sorted[max(1, min(#sorted, floor((#sorted-1)*fraction+1.5)))]
end
local function threshold(values)
    local sorted = {}
    for i,v in ipairs(values) do sorted[i]=v end
    table.sort(sorted)
    local lo, hi = percentile(sorted, 0.01), percentile(sorted, 0.99)
    if hi-lo < 0.15 then return hi, lo, hi, false end
    local bins, total, weighted = {}, #values, 0
    for i=1,96 do bins[i]=0 end
    for _,v in ipairs(values) do
        local bin = clamp(floor((v-lo)/(hi-lo)*95)+1, 1, 96)
        bins[bin]=bins[bin]+1
        weighted=weighted+bin
    end
    local left, sum, best, cut = 0, 0, -1, 1
    for i=1,95 do
        left=left+bins[i]; sum=sum+i*bins[i]
        if left>0 and left<total then
            local difference=sum/left-(weighted-sum)/(total-left)
            local score=left*(total-left)*difference*difference
            if score>best then best,cut=score,i end
        end
    end
    return lo+(cut-0.5)*(hi-lo)/96, lo, hi, true
end

function Split.analyze(wave, startMs, endMs)
    if startMs < wave.origin or endMs > wave.origin+wave.duration+0.001 then return nil, "COVERAGE" end
    local step = max(10, wave.point_ms)
    local values, edges = {}, {startMs}
    local time = startMs
    while time < endMs do
        local finish = min(endMs, time+step)
        local a = clamp(floor((time-wave.origin)/wave.point_ms), 0, wave.n-1)
        local b = clamp(ceil((finish-wave.origin)/wave.point_ms), a+1, wave.n)
        values[#values+1] = log(1+(wave.prefix[b]-wave.prefix[a])/(b-a))
        edges[#edges+1] = finish
        time=finish
        if #values % 10000 == 0 then checkCancelled() end
    end
    local high, noise, peak, structured = threshold(values)
    local low = noise + (high-noise)*0.45
    local support, raw = {}, {}
    for i,v in ipairs(values) do support[i] = structured and v>low; raw[i]=false end

    for _,run in ipairs(runs(support)) do
        if run.active then
            local seeded=false
            for i=run.a,run.b do if values[i]>=high then seeded=true; break end end
            if seeded then for i=run.a,run.b do raw[i]=true end end
        end
    end
    local clean = {}
    for i,v in ipairs(raw) do clean[i]=v end
    local rawRuns=runs(raw)
    for index,run in ipairs(rawRuns) do
        if not run.active and index>1 and index<#rawRuns and edges[run.b+1]-edges[run.a]<=60 then
            for i=run.a,run.b do clean[i]=true end
        end
    end
    local cleaned=runs(clean)
    for index,run in ipairs(cleaned) do
        if run.active and index>2 and index<#cleaned-1 and edges[run.b+1]-edges[run.a]<60 then
            for i=run.a,run.b do clean[i]=false end
        end
    end
    local prefix, nextActive, prevActive = {[0]=0}, {}, {}
    local last
    for i,v in ipairs(raw) do
        prefix[i]=prefix[i-1]+(v and edges[i+1]-edges[i] or 0)
        if v then last=i end
        prevActive[i]=last
    end
    last=nil
    for i=#raw,1,-1 do
        if raw[i] then last=i end
        nextActive[i]=last
    end
    if prefix[#raw]<=0 then return nil, "NO-AUDIO" end
    return {values=values, edges=edges, raw=raw, clean=clean, runs=rawRuns,
        prefix=prefix, nextActive=nextActive, prevActive=prevActive,
        step=step, high=high, low=low, noise=noise, peak=peak, n=#raw,
        first=edges[nextActive[1]], last=edges[prevActive[#raw]+1]}
end

local function indexAt(analysis, time)
    return clamp(floor((time-analysis.edges[1])/analysis.step)+1, 1, analysis.n)
end
local function activityAt(analysis, time)
    if time<=analysis.edges[1] then return 0 end
    if time>=analysis.edges[analysis.n+1] then return analysis.prefix[analysis.n] end
    local i=indexAt(analysis,time)
    return analysis.prefix[i-1]+(analysis.raw[i] and time-analysis.edges[i] or 0)
end
local function activeSpan(analysis, a, b)
    local first=analysis.nextActive[indexAt(analysis,a)]
    local last=analysis.prevActive[indexAt(analysis,b-0.00001)]
    if not first or not last or first>last then return nil end
    local s,e=max(a,analysis.edges[first]),min(b,analysis.edges[last+1])
    if e<=s then return nil end
    return s,e
end

function Split.candidates(analysis, weights, startMs, endMs)
    local byTime={}
    local function add(time, cost, kind, gapA, gapB)
        time=round10(time)
        if time<=startMs or time>=endMs then return end
        if gapA and (time<gapA or time>gapB) then kind,cost="VALLEY",max(cost,2) end
        local old=byTime[time]
        if not old or cost<old.cost then byTime[time]={t=time,cost=cost,kind=kind,gap_a=gapA,gap_b=gapB} end
    end
    for index,run in ipairs(analysis.runs) do
        if not run.active and index>1 and index<#analysis.runs then
            local a,b=analysis.edges[run.a],analysis.edges[run.b+1]
            local sum=0
            for i=run.a,run.b do sum=sum+analysis.values[i] end
            local depth=clamp((analysis.high-sum/(run.b-run.a+1))/max(0.01,analysis.high-analysis.noise),0,1)
            local stable=false
            for i=run.a,run.b do if not analysis.clean[i] then stable=true; break end end
            local quality=0.65*min(1,(b-a)/250)+0.35*depth
            add((a+b)/2,1-quality+(stable and 0 or 0.25),stable and "GAP" or "MICRO",a,b)
        end
    end


    local stride=max(1,ceil(80/analysis.step))
    for first=2,analysis.n-1,stride do
        local best=first
        for i=first,min(analysis.n-1,first+stride-1) do
            if analysis.values[i]<analysis.values[best] then best=i end
        end
        if analysis.raw[best] then
            local energy=clamp((analysis.values[best]-analysis.noise)/max(0.01,analysis.peak-analysis.noise),0,1)
            add((analysis.edges[best]+analysis.edges[best+1])/2,2+energy,"VALLEY")
        end
    end
    local total, accumulated=0,0
    for _,w in ipairs(weights) do total=total+w end
    for i=1,#weights-1 do
        accumulated=accumulated+weights[i]
        local target=analysis.prefix[analysis.n]*accumulated/total
        local lo,hi=1,analysis.n
        while lo<hi do
            local mid=floor((lo+hi)/2)
            if analysis.prefix[mid]<target then lo=mid+1 else hi=mid end
        end
        add(analysis.edges[lo]+target-analysis.prefix[lo-1],2.75,"VALLEY")
        add(startMs+(endMs-startMs)*accumulated/total,3,"ESTIMATED")
    end
    local candidates={{t=startMs,cost=0,kind="EDGE"}}
    for _,candidate in pairs(byTime) do candidates[#candidates+1]=candidate end
    candidates[#candidates+1]={t=endMs,cost=0,kind="EDGE"}
    table.sort(candidates,function(a,b) return a.t<b.t end)
    for _,candidate in ipairs(candidates) do candidate.u=activityAt(analysis,candidate.t) end
    return candidates
end

local function ratePenalty(actual, expected)
    return min(2,abs(log(max(0.000001,actual)/max(0.000001,expected))))
end

function Split.align(analysis, weights, candidates)
    local count, size=#weights,#candidates
    local total, cumulative=0,{[0]=0}
    for i,w in ipairs(weights) do total=total+w; cumulative[i]=total end
    local voice=analysis.prefix[analysis.n]
    local extent=analysis.last-analysis.first
    local previous={[1]={{score=0}}}
    local layers={}
    local operations=0

    for phrase=1,count do
        local current={}
        local jFirst,jLast=2,size-1
        if phrase==count then jFirst,jLast=size,size end
        for j=jFirst,jLast do
            local right=candidates[j]
            local best,second
            for i=1,j-1 do
                local states=previous[i]
                local left=candidates[i]
                if states and right.t-left.t>=10 and right.u>left.u then
                    local a,b=activeSpan(analysis,left.t,right.t)
                    if a then
                        local expected=weights[phrase]/total
                        local penalty=0.55*ratePenalty((right.u-left.u)/voice,expected)
                            +0.20*ratePenalty((b-a)/extent,expected)
                        if phrase<count then
                            penalty=penalty+right.cost+0.15*abs(right.u/voice-cumulative[phrase]/total)
                        end
                        for rank,state in ipairs(states) do
                            local candidate={score=state.score+penalty, previous=i, rank=rank}
                            if not best or candidate.score<best.score then second,best=best,candidate
                            elseif not second or candidate.score<second.score then second=candidate end
                        end
                    end
                end
                operations=operations+1
                if operations%20000==0 then checkCancelled() end
            end
            if best then current[j]={best,second} end
        end
        layers[phrase]=current
        previous=current
    end
    local final=previous[size]
    if not final then return nil end
    local function recover(rank)
        local cuts,position={},size
        for phrase=count,1,-1 do
            local state=layers[phrase][position][rank]
            cuts[phrase]=position
            position,rank=state.previous,state.rank
        end
        cuts[0]=1
        return cuts
    end
    local cuts,uncertain=recover(1),{}
    if final[2] and final[2].score-final[1].score<=max(0.10,0.05*abs(final[1].score)) then
        local alternative=recover(2)
        for i=1,count-1 do
            if abs(candidates[cuts[i]].t-candidates[alternative[i]].t)>=80 then uncertain[i]=true end
        end
    end
    return {cuts=cuts, uncertain=uncertain, score=final[1].score,
        second_score=final[2] and final[2].score, candidates=candidates}
end

local function estimated(weights,startMs,endMs)
    local count,total=#weights,0
    for _,w in ipairs(weights) do total=total+w end
    local boundaries,accumulated={[0]=startMs},0
    for i=1,count-1 do
        accumulated=accumulated+weights[i]
        local lower=ceil((boundaries[i-1]+10)/10)*10
        local upper=floor((endMs-(count-i)*10)/10)*10
        if lower>upper then return nil end
        boundaries[i]=clamp(round10(startMs+(endMs-startMs)*accumulated/total),lower,upper)
    end
    boundaries[count]=endMs
    return boundaries
end

function Split.planLine(line,wave,mode)
    local phrases=Split.sentences(line.text)
    if #phrases<2 then return nil,"ONE-SENTENCE" end
    local startMs,endMs=Core.finiteNumber(line.start_time),Core.finiteNumber(line.end_time)
    if not startMs or not endMs or startMs<0 or endMs-startMs<#phrases*10 then return nil,"DURATION" end
    local weights={}
    for i,text in ipairs(phrases) do weights[i]=textWeight(text) end
    local fallback=estimated(weights,startMs,endMs)
    if not fallback then return nil,"DURATION" end
    local analysis,reason=Split.analyze(wave,startMs,endMs)
    local alignment
    if analysis then alignment=Split.align(analysis,weights,Split.candidates(analysis,weights,startMs,endMs)) end
    if not alignment and not reason then reason="NO-PATH" end
    local results={}
    for i,text in ipairs(phrases) do
        local flags={}
        local a,b=fallback[i-1],fallback[i]
        if alignment then
            local left,right=alignment.candidates[alignment.cuts[i-1]],alignment.candidates[alignment.cuts[i]]
            a,b=left.t,right.t
            if (i>1 and left.kind~="GAP") or (i<#phrases and right.kind~="GAP") then addFlag(flags,"CUT") end
            if alignment.uncertain[i-1] or alignment.uncertain[i] then addFlag(flags,"AMBIGUOUS") end
            if mode=="Raw" then
                local voiceA,voiceB=activeSpan(analysis,a,b)
                local trimmedA=max(a,floor(voiceA/10)*10)
                local trimmedB=min(b,ceil(voiceB/10)*10)

                if i~=1 or voiceA-startMs>=max(30,2*analysis.step) then a=trimmedA end
                if i~=#phrases or endMs-voiceB>=max(30,2*analysis.step) then b=trimmedB end
            end
            if analysis.step>20 then addFlag(flags,"RESOLUTION") end
        else
            addFlag(flags,"ESTIMATED"); addFlag(flags,reason)
        end
        local new=LineOps.copy(line)
        MarkerOperations.retainFoldEdge(new, i, #phrases)
        new.text,new.start_time,new.end_time=text,a,b
        local names={}
        for flag in pairs(flags) do names[#names+1]=flag end
        table.sort(names)
        local effect=tostring(new.effect or "")
        for _,flag in ipairs(names) do
            local marker="[CS-"..flag.."]"
            if not effect:find(marker,1,true) then effect=effect..(effect~="" and " " or "")..marker end
        end
        new.effect=effect
        results[i]={line=new,flags=names}
    end
    return {segments=results,analysis=analysis,alignment=alignment,estimated=not alignment}
end

local function skipReason(line)
    if line.class~="dialogue" or line.comment then return "COMMENT" end
    if LineOps.hasDrawing(line.text) then return "DRAWING" end
    if reservedEffect(line.effect) then return "FX" end
    local effect=tostring(line.effect or ""):lower()
    if effect:find("template",1,true) or effect:find("karaoke",1,true) or effect:match("^code") then return "FX" end
    for _,call in ipairs(LineOps.tagCalls(line.text)) do
        local name=call.name:lower()
        if name=="k" or name=="kf" or name=="ko" or name=="kt" or name=="t" or name=="move" or name=="fad" or name=="fade" then return "FX" end
    end
end

function Split.process(subs,selection,wave,mode)
    local indices=LineOps.normalizeIndices(subs,selection)
    local plans,summary={}, {split=0,created=0,flagged=0,estimated=0,skipped=0,reasons={}}
    for position,index in ipairs(indices) do
        progress("Smart Split: analizando línea "..position.."/"..#indices,15+70*(position-1)/max(1,#indices))
        local line=subs[index]
        local reason=skipReason(line)
        local plan
        if not reason then plan,reason=Split.planLine(line,wave,mode) end
        if plan then
            plans[index]=plan
            summary.split=summary.split+1
            summary.created=summary.created+#plan.segments
            if plan.estimated then summary.estimated=summary.estimated+1 end
            for _,segment in ipairs(plan.segments) do if #segment.flags>0 then summary.flagged=summary.flagged+1 end end

            plan.analysis,plan.alignment=nil,nil
        else
            summary.skipped=summary.skipped+1
            summary.reasons[reason]=(summary.reasons[reason] or 0)+1
        end
    end
    checkCancelled()
    if summary.split==0 then return indices,summary end
    local remapped={}
    local offset=0
    for _,index in ipairs(indices) do
        local count=plans[index] and #plans[index].segments or 1
        for i=0,count-1 do remapped[#remapped+1]=index+offset+i end
        offset=offset+count-1
    end
    LineOps.transaction(subs,"Smart Split - "..mode,function()
        for i=#indices,1,-1 do
            checkCancelled()
            local index=indices[i]
            local plan=plans[index]
            if plan then
                subs[index]=plan.segments[1].line
                for j=#plan.segments,2,-1 do subs.insert(index+1,plan.segments[j].line) end
            end
        end
    end)
    return remapped,summary
end

local reasonNames={COMMENT="Comentarios u otras filas",DRAWING="Dibujos",FX="Karaoke/efectos temporales",["ONE-SENTENCE"]="Una sola frase",DURATION="Duración insuficiente o inválida"}
function Split.main(subs,selection)
    local cfg=settings:values("main")
    local path=cfg.wave_path or ""
    local mode=cfg.mode=="Raw" and "Raw" or "Continuo"
    while true do
        local button,result=UI.workflow("Smart Split","Frases en orden · islas de voz · CPS como orientación",{
            {class="label",label="JSON de onda:",x=0,y=0,width=7,height=1},
            {class="edit",name="wave_path",text=path,x=7,y=0,width=33,height=1},
            {class="label",label="Modo:",x=0,y=1,width=7,height=1},
            {class="dropdown",name="mode",items={"Continuo","Raw"},value=mode,x=7,y=1,width=12,height=1},
            {class="checkbox",name="reload",label="Recargar onda",value=false,x=20,y=1,width=20,height=1},
            {class="label",label="Continuo conserva los extremos y corta en el centro de las pausas.",x=0,y=2,width=40,height=1},
            {class="label",label="Raw ajusta cada frase a su actividad. Las dudas se marcan en Effect.",x=0,y=3,width=40,height=1},
        },{"Dividir","Examinar...","Cancelar"},{ok="Dividir",close="Cancelar"})
        if not button or button=="Cancelar" then return selection end
        path,mode=trim(result.wave_path),result.mode=="Raw" and "Raw" or "Continuo"
        if button=="Examinar..." then
            local picked=aegisub.dialog.open("Elige el JSON de Wave2json","",path,"JSON (*.json)|*.json",false,true)
            if picked and picked~="" then path=picked end
        elseif button=="Dividir" then
            if path=="" then UI.message("Selecciona el JSON de onda.") else
                local ok,newSelection,summary=pcall(function()
                    if result.reload or cache.path~=path or not cache.wave then
                        local wave=Split.readWave(path)
                        cache={path=path,wave=wave}
                        collectgarbage("collect")
                    end
                    return Split.process(subs,selection,cache.wave,mode)
                end)
                if not ok then
                    if newSelection==CANCEL then return selection end
                    UI.message("Smart Split: "..tostring(newSelection))
                    return selection
                end
                settings:update("main",{mode=mode,wave_path=path})
                local saved,message=settings:write()
                local lines={string.format("Divididas: %d | Frases: %d | Frases marcadas: %d\nOriginales con reparto estimado: %d | Omitidas: %d",summary.split,summary.created,summary.flagged,summary.estimated,summary.skipped)}
                local reasons={}
                for reason,count in pairs(summary.reasons) do reasons[#reasons+1]=(reasonNames[reason] or reason)..": "..count end
                table.sort(reasons)
                for _,reason in ipairs(reasons) do lines[#lines+1]=reason end
                if not saved then lines[#lines+1]="No se guardaron las preferencias: "..tostring(message) end
                UI.message(table.concat(lines,"\n"))
                return newSelection,newSelection[1]
            end
        else return selection end
    end
end

return Split
end)()

TimingOperations.Join = {}
do
    local Join = TimingOperations.Join
    function Join.continues(text)
        local chars = splitUtf8Chars(trimText(text))
        while #chars > 0 and (closingPunctuation[chars[#chars]] or isWhitespaceChar(chars[#chars])) do table.remove(chars) end
        local last = chars[#chars]
        return last == "," or last == horizontalEllipsis or last == twoDotLeader
            or (#chars >= 3 and last == "." and chars[#chars-1] == "." and chars[#chars-2] == ".")
    end

    function Join.onePhrase(text)
        local chars, output = splitUtf8Chars(text), {}
        local lower, index = false, 1
        local abbreviations = SmartOperations.Split.abbreviations
        while index <= #chars do
            local char = chars[index]
            if char == "." and chars[index-1] ~= "." and chars[index+1] ~= "." and isWhitespaceChar(chars[index+1]) then
                local word, cursor = {}, index - 1
                while cursor > 0 and isLetter(chars[cursor]) do table.insert(word, 1, chars[cursor]); cursor = cursor - 1 end
                local nextIndex = index + 1
                while isWhitespaceChar(chars[nextIndex]) do nextIndex = nextIndex + 1 end
                if chars[nextIndex] and #word > 1 and not abbreviations[unicodeLower(table.concat(word))] then
                    char, lower = ",", true
                end
            elseif lower and isLetter(char) then
                local word, cursor = {}, index
                while chars[cursor] and isLetter(chars[cursor]) do word[#word+1] = chars[cursor]; cursor = cursor + 1 end
                local value = table.concat(word)
                if #word == 1 or unicodeUpper(value) ~= value then char = unicodeLower(char) end
                lower = false
            end
            output[#output+1] = char
            index = index + 1
        end
        return table.concat(output)
    end

    function Join.text(parts, mode)
        local values, previous = {}, nil
        for _, part in ipairs(parts) do
            local value = trimText(part):gsub("[ \t-\r]+", " ")
            if value ~= "" then
                if previous and Join.continues(previous) then value = changeFirstLetter(value, false) end
                values[#values+1], previous = value, value
            end
        end
        local text = joinTextParts(values)
        if mode == "clean" then
            local ending = text:match("(%.%.%.+)$") or (endsWith(text, horizontalEllipsis) and horizontalEllipsis)
                or (endsWith(text, twoDotLeader) and twoDotLeader) or ""
            if ending ~= "" then text = text:sub(1, #text - #ending) end
            text = trimText(text:gsub(horizontalEllipsis, " "):gsub(twoDotLeader, " "):gsub("%.%.%.+", " ")):gsub("[ \t-\r]+", " ") .. ending
        elseif mode == "phrase" then text = Join.onePhrase(text) end
        return text
    end
end

function TimingOperations.joinDialog(subs, sel)
    local labels = {
        en = {"Join", "Keep Second", "Keep Last", "No Inner ...", "One Phrase", "Cancel",
            "Join: combines text. Keep Second: exactly two rows; keeps the second text.\nKeep Last: keeps the last selected text. No Inner ...: removes inner ellipses.\nOne Phrase: joins sentences with commas and lowers the next initial.\nKeeps the first row's fields and expands its time range. Review names in One Phrase."},
        es = {"Unir", "Conservar segunda", "Conservar última", "Sin ... internos", "Una frase", "Cancelar",
            "Unir: combina textos. Segunda: exige dos filas y conserva el segundo texto.\nÚltima: conserva el último texto seleccionado. Sin ...: quita puntos suspensivos internos.\nUna frase: une oraciones con comas y baja la inicial siguiente.\nConserva los campos de la primera fila y amplía sus tiempos. Revisa nombres en Una frase."},
        pt = {"Unir", "Manter segunda", "Manter última", "Sem ... internos", "Uma frase", "Cancelar",
            "Unir: combina textos. Segunda: exige duas linhas e mantém o segundo texto.\nÚltima: mantém o último texto selecionado. Sem ...: remove reticências internas.\nUma frase: une orações com vírgulas e baixa a inicial seguinte.\nMantém os campos da primeira linha e amplia os tempos. Revise nomes em Uma frase."},
    }
    local text = labels[currentConfig.language] or labels.en
    local button = aegisub.dialog.display({{class="label", label=text[7], x=0, y=0, width=1, height=4}},
        {text[1],text[2],text[3],text[4],text[5],text[6]}, {close=text[6]})
    local modes = {[text[1]]="normal", [text[2]]="second", [text[3]]="last", [text[4]]="clean", [text[5]]="phrase"}
    local mode = modes[button]
    if not mode then return sel end
    local indices = Kite.LineOps.normalizeIndices(subs, sel, isEditableDialogue)
    if #indices < (mode == "phrase" and 1 or 2) or (mode == "second" and #indices ~= 2) then
        showMsg(mode == "second" and "Keep Second: select exactly two dialogue lines." or "Select at least two dialogue lines.")
        return sel
    end
    return Kite.LineOps.transaction(subs, "Chrono Suite - Joinator", function()
        Kite.LineOps.checkCancelled()
        return TimingOperations.joinLines(subs, indices, mode)
    end)
end

function TimingOperations.shiftBlock(subs, indices, delta, undoName)
    if delta == 0 then return end
    for _, index in ipairs(indices) do
        Kite.LineOps.checkCancelled()
        local line = subs[index]
        if line.start_time + delta < 0 or line.end_time + delta < 0 then
            showMsg(({en="Cannot shift the block. A time would fall before 0 ms.",
                es="No se puede desplazar el bloque. Un tiempo quedaría antes de 0 ms.",
                pt="Não é possível deslocar o bloco. Um tempo ficaria antes de 0 ms."})[currentLang])
            return
        end
    end
    Kite.LineOps.transaction(subs, undoName, function()
        for _, index in ipairs(indices) do
            Kite.LineOps.checkCancelled()
            local line = subs[index]
            line.start_time, line.end_time = line.start_time + delta, line.end_time + delta
            subs[index] = line
        end
    end)
end

function TimingOperations.shiftFollowing(subs, sel, active)
    if not active or active < 1 or active >= #subs or not isDialogue(subs[active]) then return sel, active end
    local indices = {}
    for index = active + 1, #subs do
        if isDialogue(subs[index]) then indices[#indices+1] = index end
    end
    if #indices > 0 then
        local delta = subs[active].end_time + 100 - subs[indices[1]].start_time
        TimingOperations.shiftBlock(subs, indices, delta, "Chrono Suite - Shift Following Lines")
    end
    return sel, active
end

local function linebreakSegments(text)
    local segments, inherited, pending = {}, "", ""
    for _, part in ipairs(splitTextAtLinebreaks(text)) do
        local value = pending .. trimText(part)
        if hasVisibleSegmentText(value) then
            segments[#segments+1] = ensureInheritedTags(value, inherited)
            for block in value:gmatch("%b{}") do
                if isOverrideBlock(block) then inherited = inherited .. SmartOperations.Split.inheritedTags(block) end
            end
            pending = ""
        else
            pending = value
        end
    end
    if #segments > 0 then segments[#segments] = segments[#segments] .. pending end
    return segments
end

local function splitSelectedLines(subs, sel, split, comma)
    table.sort(sel)
    local inserted = {}
    Kite.LineOps.transaction(subs, function()
        for pos = #sel, 1, -1 do
            Kite.LineOps.checkCancelled()
            local i = sel[pos]
            local line = subs[i]
            if isEditableDialogue(line) and validateDuration(line) then
                local parts = split(line.text, comma)
                local durations = #parts >= 2 and allocateTimeDuration(parts, line.end_time - line.start_time)
                if durations then
                    local start = line.start_time
                    for k, text in ipairs(parts) do
                        local new = cloneLine(line)
                        MarkerOperations.retainFoldEdge(new, k, #parts)
                        new.text, new.start_time, new.end_time = text, start, start + durations[k]
                        if k == 1 then subs[i] = new else subs.insert(i + k - 1, new) end
                        start = new.end_time
                    end
                    inserted[i] = #parts - 1
                end
            end
        end
    end)
    return remapSelectionAfterInsertion(sel, inserted)
end

function TimingOperations.splitBySentence(subs, sel) return splitSelectedLines(subs, sel, SmartOperations.Split.sentences, false) end
function TimingOperations.splitByComma(subs, sel)    return splitSelectedLines(subs, sel, SmartOperations.Split.sentences, true) end
function TimingOperations.splitByLinebreak(subs, sel) return splitSelectedLines(subs, sel, linebreakSegments) end

local function pivotLinebreakText(text)
    local parts = splitTextAtLinebreaks(text)
    if #parts < 2 then return text, false end
    local output, gaps = {}, {}
    local seen, gap, before
    local function space()
        if seen and not gap then
            output[#output+1] = " "
            gap = #output
        end
    end
    for i, part in ipairs(parts) do
        if i > 1 then
            before = before or (seen and #gaps+1 or 0)
            space()
        end
        for _, section in ipairs(Kite.LineOps.scanSections(part)) do
            if section.type == "text" then
                for spaces, word in section.text:gmatch("([ \t]*)([^ \t]*)") do
                    if spaces ~= "" then space() end
                    if word ~= "" then
                        if gap then gaps[#gaps+1] = gap end
                        seen, gap = true, nil
                        output[#output+1] = word
                    end
                end
            else
                output[#output+1] = part:sub(section.start, section.finish)
            end
        end
    end
    if #gaps == 0 then return text, false end
    output[gaps[before+1] or gaps[1]] = " \\N"
    return trimText(table.concat(output)), true
end

function TimingOperations.pivotLinebreak(subs, sel)
    for _, i in ipairs(sel) do
        local l = subs[i]
        if isEditableDialogue(l) and normalizeString(l.text):find("\\[Nn]") then
            local changed
            l.text, changed = pivotLinebreakText(l.text)
            if changed then subs[i] = l end
        end
    end
end


function TimingOperations.smartLineBreak(subs, sel)
    local meta, styles
    if karaskel and type(karaskel.collect_head) == "function" then
        local ok, m, s = pcall(karaskel.collect_head, subs, false)
        if ok then meta, styles = m, s end
    end
    local scriptWidth = meta and normalizeNumber(meta.res_x, 0) or 0
    if scriptWidth <= 0 then
        local ok, w = pcall(function() return aegisub.video_size() end)
        scriptWidth = ok and normalizeNumber(type(w) == "table" and w.width or w, 0) or 0
        if scriptWidth <= 0 then scriptWidth = 1920 end
    end
    local tagTokens, sections = Kite.LineOps.overrideTokens, Kite.LineOps.scanSections
    local function tokenize(text)
        local tokens, hasBreak, hasDrawing = {}, false, false
        for _, section in ipairs(sections(text)) do
            if section.type ~= "text" then
                tokens[#tokens+1] = {kind=section.type, raw=text:sub(section.start, section.finish),
                    tags=section.type == "override" and tagTokens(section.text) or {}}
                hasDrawing = hasDrawing or section.type == "drawing"
            else
                local cursor = 1
                while cursor <= #section.text do
                    local a, b = section.text:find("[ \t]+", cursor)
                    local e = section.text:find("\\[Nnh]", cursor)
                    if e and (not a or e < a) then a, b = e, e+1 end
                    if not a then a, b = #section.text+1, #section.text end
                    if a > cursor then
                        tokens[#tokens+1] = {kind="text", raw=section.text:sub(cursor, a-1)}
                    end
                    if a <= #section.text then
                        local raw = section.text:sub(a, b)
                        local kind = raw == "\\h" and "hardspace"
                            or (raw == "\\N" or raw == "\\n") and "break" or "space"
                        tokens[#tokens+1] = {kind=kind, raw=raw}
                        hasBreak = hasBreak or kind == "break"
                    end
                    cursor = b+1
                end
            end
        end
        return tokens, hasBreak, hasDrawing
    end
    local function join(tokens)
        local out = {}; for _, token in ipairs(tokens) do out[#out+1] = token.raw end
        return table.concat(out)
    end
    local function normalizeBreaks(tokens)
        for i, token in ipairs(tokens) do
            if token.kind == "break" and token.raw == "\\N" then
                local j = i-1
                while j > 0 do
                    local previous = tokens[j]
                    if previous.kind == "space" then previous.raw = ""
                    elseif previous.kind ~= "override" and previous.kind ~= "comment" then break end
                    j = j-1
                end
                local previous = tokens[j]
                if previous and previous.kind == "text" and not endsWith(previous.raw, NBSP) then
                    token.raw = " \\N"
                end
                j = i+1
                while tokens[j] do
                    local following = tokens[j]
                    if following.kind == "space" then following.raw = ""
                    elseif following.kind ~= "override" and following.kind ~= "comment" then break end
                    j = j+1
                end
            end
        end
    end
    local numericTags = {fs="fontsize", fscx="scale_x", fscy="scale_y", fsp="spacing"}
    local function measureRuns(tokens, baseStyle)
        local style, runs, plain = cloneLine(baseStyle), {}, {}
        local resetStyle = baseStyle
        for i, token in ipairs(tokens) do
            local previousStyle = style
            if token.tags and #token.tags > 0 then style = cloneLine(style) end
            local changed = false
            for _, tag in ipairs(token.tags or {}) do
                local value, field = trimText(tag.value), numericTags[tag.name]
                if tag.name == "r" then
                    resetStyle = (value ~= "" and styles and styles[value]) or baseStyle
                    style = cloneLine(resetStyle)
                    changed = true
                elseif tag.name == "fn" then
                    style.fontname = value ~= "" and value ~= "0" and value or resetStyle.fontname; changed = true
                elseif field then
                    local number = tonumber(value)
                    if tag.name == "fs" and value:match("^[+-]") then
                        number = (tonumber(style.fontsize) or 24) * (1 + (number or 0) / 10)
                    end
                    if tag.name == "fs" and number and number <= 0 then number = nil end
                    if (tag.name == "fscx" or tag.name == "fscy") and number then number = math.max(0, number) end
                    style[field] = number or resetStyle[field]; changed = true
                elseif tag.name == "b" or tag.name == "i" then
                    local key = tag.name == "b" and "bold" or "italic"
                    style[key] = value == "" and resetStyle[key] or (tonumber(value) or 0) ~= 0
                    changed = true
                end
            end
            if not changed then style = previousStyle end
            local visible = token.kind == "hardspace" and NBSP
                or (token.kind == "text" or token.kind == "space") and token.raw or ""
            token.visible = visible
            plain[#plain+1] = visible
            if visible ~= "" then
                local run = runs[#runs]
                if not run or run.style ~= style then
                    run = {first=i, last=i, style=style, cache={}}; runs[#runs+1] = run
                end
                run.last = i
            end
        end
        local function width(first, last)
            local total = 0
            for _, run in ipairs(runs) do
                local a, b = math.max(first, run.first), math.min(last, run.last)
                if a <= b then
                    local parts = {}
                    for i = a, b do parts[#parts+1] = tokens[i].visible end
                    local text = table.concat(parts)
                    local w = run.cache[text]
                    if not w then
                        local ok, measured = pcall(function() return aegisub.text_extents(run.style, text) end)
                        w = ok and normalizeNumber(measured, nil) or nil
                        if not w or w < 0 then
                            w = unicodeLenSafe(text) * (tonumber(run.style.fontsize) or 24) * 0.5
                                * (tonumber(run.style.scale_x) or 100) / 100
                        end
                        run.cache[text] = w
                    end
                    total = total + w
                end
            end
            return total
        end
        return width, table.concat(plain)
    end
    local function breakWords(text)
        local words = {}
        for word, finish in text:gmatch("([^ \t-\r]+)()") do
            local tail = word
            while closingPunctuation[unicodeSub(tail, -1)] do tail = unicodeSub(tail, 1, -2) end
            local punctuation = unicodeSub(tail, -1)
            local chars = splitUtf8Chars(word)
            while #chars > 0 and isPunctuationChar(chars[1]) do table.remove(chars, 1) end
            while #chars > 0 and isPunctuationChar(chars[#chars]) do table.remove(chars) end
            if #chars > 0 then
                words[#words+1] = {finish=finish-1,
                    pause=sentenceSplitChars[punctuation] and 2 or commaSplitChars[punctuation] and 1 or 0}
            end
        end
        return words
    end
    local function chooseBreak(candidates, byWord, words, total, available)

        local sizes, previous, gap = {}, 0, 0
        for j, word in ipairs(words) do
            local boundary = byWord[j]
            local prefix = boundary and boundary.upper or total
            word.width = math.max(0, prefix-previous-gap)
            sizes[#sizes+1] = word.width
            previous = prefix
            gap = boundary and math.max(0, total-boundary.upper-boundary.lower) or 0
        end
        if #sizes == 0 then return nil end
        table.sort(sizes)
        local median = math.max(1e-6, (sizes[math.ceil(#sizes/2)] + sizes[math.floor(#sizes/2)+1])/2)
        for _, word in ipairs(words) do word.compact = math.max(0, 1-word.width/median) end
        local function affordable(candidate, completed)
            return completed and completed.overflow <= candidate.overflow
                and completed.maximum <= candidate.maximum + available*0.10
        end
        for _, candidate in ipairs(candidates) do
            local j = candidate.words
            local left, right = words[j], words[j+1]
            local share = candidate.upper/math.max(1e-6, candidate.upper+candidate.lower)
            local cost = 4000*(share-0.51)^2
            if left.pause == 0 then
                cost = cost + 16*right.compact^3

                local valley = math.min(left.compact, right.compact)
                if words[j-1] and words[j+2] and words[j-1].pause == 0 and right.pause == 0 then
                    local scale = math.max(1e-6, math.min(words[j-1].width, words[j+2].width))
                    valley = math.max(valley, math.max(0, 1-2*math.max(left.width,right.width)/scale))
                end
                cost = cost + 24*valley
                if share < 0.5 then
                    local head = j+1
                    while words[head] and words[head].compact > 0.5 and words[head].pause == 0 do head = head+1 end
                    if affordable(candidate, byWord[head]) then
                        local scale = math.max(1e-6, words[head].width)
                        local cohesion, start = math.max(0, 1-2*left.width/scale), j
                        while cohesion > 0 and words[start-1] and words[start-1].width < scale/2 and words[start-1].pause == 0 do
                            start = start-1
                            cohesion = 1-(1-cohesion)*2*words[start].width/scale
                        end

                        cost = cost + 64*cohesion^2*math.min(1, (1-2*share)/0.04)
                    end
                end
            end
            if math.min(j,#words-j) < 2 then cost = cost+150
            elseif math.abs(2*share-1) <= 0.20 then
                if left.pause == 2 then cost = cost-40
                elseif left.pause == 1 then
                    cost = cost-40*math.min(1,available/math.max(1e-6,candidate.upper+candidate.lower))^2
                end
            end
            candidate.cost, candidate.groupPenalty = cost, 0
        end
        local function protect(first, last)
            for _, candidate in ipairs(candidates) do
                if candidate.words >= first and candidate.words < last and affordable(candidate,byWord[last]) then
                    candidate.groupPenalty = 40
                end
            end
        end
        local previousPause, span = nil, 0
        for j, word in ipairs(words) do
            span = span+word.width
            if word.pause > 0 then

                if previousPause and span <= total*0.20 then protect(previousPause+1,j) end
                if word.pause == 1 and words[j+3] and words[j+1].pause == 0 and words[j+2].pause == 0
                    and words[j+2].width < math.min(words[j+1].width,words[j+3].width)/2 then
                    protect(j+1,j+3)
                end
                previousPause, span = word.pause == 1 and j or nil, 0
            end
        end
        local best, bestCost, bestOverflow = nil, math.huge, math.huge
        for _, candidate in ipairs(candidates) do
            local cost = candidate.cost+candidate.groupPenalty
            if candidate.overflow < bestOverflow or (candidate.overflow == bestOverflow and cost < bestCost) then
                best, bestCost, bestOverflow = candidate.index, cost, candidate.overflow
            end
        end
        return best
    end
    for _, i in ipairs(sel) do
        local line = subs[i]
        if isEditableDialogue(line) then
            local tokens, hasBreak, hasDrawing = tokenize(normalizeString(line.text))

            if not hasDrawing then
                if hasBreak then
                    normalizeBreaks(tokens)
                    local text = join(tokens)
                    if text ~= line.text then line.text = text; subs[i] = line end
                else
                    local style = (styles and styles[line.style]) or line.styleref or {}
                    local mL, mR = normalizeNumber(line.margin_l, 0), normalizeNumber(line.margin_r, 0)
                    if mL <= 0 then mL = normalizeNumber(style.margin_l, 0) end
                    if mR <= 0 then mR = normalizeNumber(style.margin_r, 0) end
                    local available = scriptWidth - mL - mR
                    local width, plain = measureRuns(tokens, style)
                    local total = width(1, #tokens)
                    if available > 0 and total > available then
                        local words, candidates, byWord = breakWords(plain), {}, {}
                        local offset, n1 = 0, 0
                        for k, token in ipairs(tokens) do
                            if token.kind == "space" then
                                while words[n1+1] and words[n1+1].finish <= offset do n1 = n1+1 end
                                local n2 = #words-n1
                                if n1 > 0 and n2 > 0 then
                                    local w1, w2 = width(1, k-1), width(k+1, #tokens)
                                    local overflow = math.max(0, w1-available, w2-available)
                                    local candidate = {index=k, words=n1, upper=w1, lower=w2,
                                        maximum=math.max(w1,w2), overflow=overflow}
                                    candidates[#candidates+1], byWord[n1] = candidate, candidate
                                end
                            end
                            offset = offset + #token.visible
                        end
                        local best = chooseBreak(candidates, byWord, words, total, available)
                        if best then
                            tokens[best].kind, tokens[best].raw = "break", "\\N"
                            normalizeBreaks(tokens)
                            line.text = join(tokens); subs[i] = line
                        end
                    end
                end
            end
        end
    end
end

end

local function timeInt(s1, e1, s2, e2)
    local s, e = math.max(s1, s2), math.min(e1, e2)
    return s < e and (e - s) or 0
end

local function sameLayerMatch(line, src, sameLayers)
    if not sameLayers then return true end
    return (tonumber(line.layer) or 0) == (tonumber(src.layer) or 0)
end

function DataImportOps.importLines(subs, sel, source)
    if #source == 0 then return sel end
    local indices = Kite.LineOps.normalizeIndices(subs, sel, isEditableDialogue)
    if #indices == 0 then return sel end
    return Kite.LineOps.transaction(subs, function()
        for n=#indices,1,-1 do
            local index = indices[n]
            local target = subs[index]
            for k=#source,1,-1 do
                Kite.LineOps.checkCancelled()
                local line = Kite.Core.copy(source[k])
                line.start_time, line.end_time = target.start_time, target.end_time
                if k == 1 then line.extra = target.extra
                elseif k == #source then line.extra = {_aegi_folddata=target.extra and target.extra._aegi_folddata} end
                MarkerOperations.retainFoldEdge(line, k, #source)
                if k == 1 then subs[index] = line else subs.insert(index+1,line) end
            end
        end
        local selected = {}
        for n,index in ipairs(indices) do
            local first = index + (n-1)*(#source-1)
            for offset=0,#source-1 do selected[#selected+1]=first+offset end
        end
        return selected
    end)
end

function DataImportOps.splitInitial(text)
    local comments, tags, cursor = {}, {}, 1
    text = normalizeString(text)
    for _, section in ipairs(Kite.LineOps.scanSections(text)) do
        if section.type ~= "override" and section.type ~= "comment" then break end
        if section.type == "override" then tags[#tags + 1] = section.text
        else comments[#comments + 1] = text:sub(section.start, section.finish) end
        cursor = section.finish + 1
    end
    return table.concat(comments), table.concat(tags), text:sub(cursor)
end

local importTagPeers = {clip="iclip", iclip="clip", pos="move", move="pos", fad="fade", fade="fad", c="1c", ["1c"]="c", fr="frz", frz="fr", a="an", an="a"}
function DataImportOps.mergeInitialTags(text, importedInner)
    text = normalizeString(text)
    if importedInner == "" then return text, false end
    local names = {}
    for _, tag in ipairs(Kite.LineOps.overrideTokens(importedInner)) do
        if tag.name ~= "t" then
            names[tag.name] = true
            names[importTagPeers[tag.name] or tag.name] = true
        end
    end
    local comments, initial, rest = DataImportOps.splitInitial(text)
    initial = Kite.LineOps.mapTagCalls("{" .. initial .. "}", names, function() return "" end)
    local merged = comments .. initial:sub(1, -2) .. importedInner .. "}" .. rest
    return merged, merged ~= normalizeString(text)
end

function DataImportOps.importOverlap(subs, sel, raw, mode, sameLayers, comment)
    local sources = {}
    for _, line in ipairs(raw) do
        if not line.comment and line.end_time > line.start_time then
            local value
            if mode == "Import Tags" then
                local _, tags = DataImportOps.splitInitial(line.text)
                value = tags
            elseif mode == "Import Actor" then value = trimText(line.actor)
            elseif mode == "Import Effects" then value = trimText(line.effect)
            elseif mode == "Import Text" and trimText(line.text) ~= "" and not isVectorDrawing(line) then
                value = comment and DataImportOps.importComment(line.text) or trimText(line.text)
            end
            if value and (value ~= "" or mode == "Import Tags") then
                if mode == "Import Tags" then line.drawing = isVectorDrawing(line) end
                line.value = value
                sources[#sources+1] = line
            end
        end
    end
    if #sources == 0 then return 0 end
    return Kite.LineOps.transaction(subs, function()
        local changes = 0
        local targets = mode == "Import Text" and collectEditableTextSelection(subs, sel) or collectEditableSelection(subs, sel)
        for _, index in ipairs(targets) do
            Kite.LineOps.checkCancelled()
            local line, best, overlap, additions = subs[index], nil, 0, {}
            local drawing = mode == "Import Tags" and isVectorDrawing(line)
            for _, source in ipairs(sources) do
                if sameLayerMatch(line, source, sameLayers) and (mode ~= "Import Tags" or drawing == source.drawing) then
                    local shared = timeInt(line.start_time, line.end_time, source.start_time, source.end_time)
                    if shared > 0 then
                        if mode == "Import Effects" or mode == "Import Text" then
                            additions[#additions+1] = source.value
                        elseif shared > overlap then best, overlap = source.value, shared end
                    end
                end
            end
            local key, value
            if best then
                if mode == "Import Tags" then key, value = "text", DataImportOps.mergeInitialTags(line.text, best)
                else key, value = "actor", best end
            elseif #additions > 0 then
                key = mode == "Import Effects" and "effect" or "text"
                if line[key] ~= "" then table.insert(additions, 1, line[key]) end
                value = table.concat(additions, key == "effect" and "; " or " ")
            end
            if key and line[key] ~= value and not (key == "effect" and reservedEffect(line.effect)) then
                line[key] = value
                subs[index] = line
                changes = changes + 1
            end
        end
        return changes
    end)
end

local function antSongs(subs, sel, group)
    if not sel or #sel == 0 then return 0 end
    local syncPoint, earliest = nil, math.huge
    for _, line in ipairs(group) do
        if line.comment and line.layer == 50 then
            if syncPoint and syncPoint ~= line.start_time then
                showMsg(UI.text("song_anchor"))
                return 0
            end
            syncPoint = line.start_time
        end
        earliest = math.min(earliest, line.start_time)
    end
    if not syncPoint then showMsg(L("err_no_sync_point")); return 0 end
    for _, index in ipairs(sel) do
        if earliest + subs[index].start_time < syncPoint then
            showMsg(UI.text("song_negative"))
            return 0
        end
    end
    return Kite.LineOps.transaction(subs, function()
        local insertPos = sel[#sel] + 1
        for idx = #sel, 1, -1 do
            local target = subs[sel[idx]]
            local shift = target.start_time - syncPoint
            local marker = target.effect or ""
            for i = #group, 1, -1 do
                Kite.LineOps.checkCancelled()
                local line = Kite.Core.copy(group[i])
                line.start_time, line.end_time = line.start_time + shift, line.end_time + shift
                if marker ~= "" and not reservedEffect(line.effect) then line.effect = line.effect ~= "" and (marker .. "; " .. line.effect) or marker end
                subs.insert(insertPos, line)
            end
        end
        return #sel * #group
    end)
end

local function toFrame(t)
    return assert(msToFrame(t), L("err_no_video"))
end
local function toMs(f)
    return assert(frameToMs(f), L("err_no_video"))
end
local function ktSnap(t) return toMs(toFrame(t)) end
local function ktIsOnKf(tMs, kfs)
    local f = toFrame(tMs)
    return kfs[TimingOperations.keyframeIndex(kfs, f)] == f
end

local function ktCalcLeadIn(start, boundary, kfs, cfg)
    if ktIsOnKf(start, kfs) then return start, true end
    local hard = math.max(boundary or 0, start - cfg.kt_lead_in_max)
    if hard >= start then return start end
    local kf = TimingOperations.directionalKeyframeMs(start, kfs, cfg.kt_lead_in_max, "back")
    if kf and kf >= hard then return kf, true end
    if cfg.kt_lead_in_base == 0 then return start end
    local base = math.max(start - cfg.kt_lead_in_base, hard)
    return Kite.Core.clamp(ktSnap(base), hard, start)
end

local function ktCalcLeadOut(finish, boundary, kfs, cfg)
    if ktIsOnKf(finish, kfs) then return finish, true end
    local hard = finish + cfg.kt_lead_out_max
    if boundary then hard = math.min(hard, boundary) end
    if hard <= finish then return finish end
    local kf = TimingOperations.directionalKeyframeMs(finish, kfs, cfg.kt_lead_out_max, "forward")
    if kf and kf <= hard then return kf, true end
    if cfg.kt_lead_out_base == 0 then return finish end
    local base = math.min(finish + cfg.kt_lead_out_base, hard)
    return Kite.Core.clamp(ktSnap(base), finish, hard)
end

local function ktPair(finish, start, kfs, cfg)
    local left, fixedLeft = ktCalcLeadOut(finish, start, kfs, cfg)
    local right, fixedRight = ktCalcLeadIn(start, finish, kfs, cfg)
    local chain = start - finish <= cfg.kt_chain_gap_max
    if fixedLeft and fixedRight then
        return left, right
    elseif fixedLeft then
        if right < left or (chain and start - left <= cfg.kt_lead_in_max) then right = left end
    elseif fixedRight then
        if left > right or (chain and right - finish <= cfg.kt_lead_out_chain) then left = right end
    else
        local low = math.max(finish, start - cfg.kt_lead_in_max)
        local high = math.min(start, finish + cfg.kt_lead_out_chain)
        if chain and low <= high then
            right = Kite.Core.clamp(right, low, high)
            left = right
        elseif left > right then
            right = Kite.Core.clamp(ktSnap((left + right) / 2), right, left)
            left = right
        end
    end
    return left, right
end

local function kiteTiming(subs, sel)
    resolveConfig()
    if not msToFrame(0) or not frameToMs(0) then showMsg(L("err_no_video")); return end
    sel = collectEditableSelection(subs, sel or {})
    if #sel == 0 then showMsg(L("err_no_selection")); return end
    local kfs, cfg, selected = getKeyframes() or {}, currentConfig, {}
    for _, i in ipairs(sel) do selected[i] = true end
    local all = TimingOperations.timelineSnapshot(subs)
    table.sort(all, function(a, b) return a.s < b.s or (a.s == b.s and a.i < b.i) end)
    local changed, previousEnd = 0, 0
    Kite.LineOps.transaction(subs, function()
        for pos, rec in ipairs(all) do
            local prev, nextRow = all[pos-1], all[pos+1]
            if selected[rec.i] then
                Kite.LineOps.checkCancelled()
                if not prev or not selected[prev.i] then
                    rec.s = ktCalcLeadIn(rec.s, previousEnd, kfs, cfg)
                end
                if rec.e >= previousEnd and (not nextRow or rec.e < nextRow.s) then
                    if nextRow and selected[nextRow.i] then
                        rec.e, nextRow.s = ktPair(rec.e, nextRow.s, kfs, cfg)
                    else
                        rec.e = ktCalcLeadOut(rec.e, nextRow and nextRow.s, kfs, cfg)
                    end
                end
                local line = subs[rec.i]
                if line.start_time ~= rec.s or line.end_time ~= rec.e then
                    line.start_time, line.end_time = rec.s, rec.e
                    subs[rec.i] = line
                    changed = changed + 1
                end
            end
            previousEnd = math.max(previousEnd, rec.e)
        end
    end)
    showMsg(string.format(L("msg_kite_done"), changed, #sel))
end

local function frameToEffect(subs, sel)
    local props = aegisub.project_properties()
    if not props or not props.video_position or not msToFrame(0) then showMsg(L("err_no_video")); return end
    local frame = tostring(props.video_position)
    for _, i in ipairs(sel) do
        local l = subs[i]
        if isEditableDialogue(l) and not reservedEffect(l.effect) then
            MarkerOperations.appendEffectText(l, frame)
            subs[i] = l
        end
    end
end

local function splitRomaji(w)
    local chars, keys = Kite.LineOps.graphemes(w), {}
    local vowels = { ["ā"]="a", ["ī"]="i", ["ū"]="u", ["ē"]="e", ["ō"]="o" }
    for i, char in ipairs(chars) do
        local lower = unicodeLower(char)
        keys[i] = vowels[lower] or lower:sub(1, 1)
    end
    local key, t, pos, len, prefix = table.concat(keys), {}, 1, #chars, ""
    local function peek(n) return pos + n - 1 <= len and key:sub(pos, pos + n - 1) or nil end
    local function consume(n) local s = joinRange(chars, pos, pos + n - 1); pos = pos + n; return s end
    local function isVowel(c) return c and c:match("[aiueo]") end
    while pos <= len do
        local found = false
        local c1, c2, c3, c4 = peek(1), peek(2), peek(3), peek(4)
        if c4 then
            local p4 = { "kky[auo]","ssy[auo]","tty[auo]","ppy[auo]","ggy[auo]","zzy[auo]",
                         "ddy[auo]","bby[auo]","mmy[auo]","nny[auo]","rry[auo]","hhy[auo]" }
            for _, p in ipairs(p4) do if c4:match("^" .. p .. "$") then t[#t+1] = consume(4); found = true; break end end
        end
        if not found and c3 then
            local p3 = { "nn[aiueo]","mm[aiueo]","kk[aiueo]","ss[aiueo]","tt[aiueo]","pp[aiueo]",
                         "gg[aiueo]","zz[aiueo]","dd[aiueo]","bb[aiueo]","rr[aiueo]","hh[aiueo]","yy[aiueo]",
                         "kya","kyu","kyo","gya","gyu","gyo","sha","shu","sho","cha","chu","cho",
                         "nya","nyu","nyo","hya","hyu","hyo","bya","byu","byo","pya","pyu","pyo",
                         "mya","myu","myo","rya","ryu","ryo","tsu","shi","chi",
                         "tta","kka","ssa","ppa","gga","zza","dda","bba","mma","nna","rra","hha","yya" }
            for _, p in ipairs(p3) do if c3:match("^" .. p .. "$") then t[#t+1] = consume(3); found = true; break end end
        end
        if not found and c2 then
            local p2 = { "ka","ki","ku","ke","ko","ga","gi","gu","ge","go","sa","si","su","se","so",
                         "fu","ja","ji","ju","je","jo","za","zi","zu","ze","zo","ta","ti","tu","te","to","da","di","du","de","do",
                         "na","ni","nu","ne","no","ha","hi","hu","he","ho","ba","bi","bu","be","bo",
                         "pa","pi","pu","pe","po","ma","mi","mu","me","mo","ya","yu","yo",
                         "ra","ri","ru","re","ro","wa","wi","wu","we","wo","nn","n'",
                         "aa","ii","uu","ee","oo","ou","oa","oe","oi","ue","ua","ui","ai","au","ei",
                         "ia","ie","iu","uo" }
            for _, p in ipairs(p2) do
                if c2:match("^" .. p .. "$") then
                    if p == "nn" and isVowel(peek(3)) then t[#t+1] = consume(1); found = true; break
                    else t[#t+1] = consume(2); found = true; break end
                end
            end
        end
        if not found and c1 then
            if c1:match("[aiueon]") then t[#t+1] = consume(1); found = true end
        end
        if not found then
            local char = consume(1)
            if isPunctuationChar(char) then
                if #t > 0 then t[#t] = t[#t] .. char else prefix = prefix .. char end
            else
                t[#t+1] = char
            end
        end
    end
    if #t == 0 then return nil end
    t[1] = prefix .. t[1]
    return t
end

local function romajiKara(subs, sel)
    aegisub.progress.task("Romaji Karaoker (Kana-Beat \\\\k)...")
    local function tokenize(text)
        local tokens, i, n = {}, 1, #text
        while i <= n do
            local first = text:sub(i, i)
            if first == "{" then
                local close = text:find("}", i + 1, true)
                if close then
                    tokens[#tokens+1] = { raw = text:sub(i, close) }
                    i = close + 1
                else
                    tokens[#tokens+1] = { raw = text:sub(i), syllables = splitRomaji(text:sub(i)) }
                    break
                end
            elseif first:match("[ \t-\r]") then
                local j = i + 1
                while j <= n and text:sub(j, j):match("[ \t-\r]") do j = j + 1 end
                tokens[#tokens+1] = { raw = text:sub(i, j - 1) }
                i = j
            elseif first == "\\" and text:sub(i + 1, i + 1):match("[Nnh]") then
                tokens[#tokens+1] = { raw = text:sub(i, i + 1) }
                i = i + 2
            else
                local j = i
                while j <= n do
                    local char = text:sub(j, j)
                    if char == "{" or char:match("[ \t-\r]") or (char == "\\" and text:sub(j + 1, j + 1):match("[Nnh]")) then break end
                    j = j + 1
                end
                local raw = text:sub(i, j - 1)
                tokens[#tokens+1] = { raw = raw, syllables = splitRomaji(raw) }
                i = j
            end
        end
        return tokens
    end

    local updates = {}
    for idx, i in ipairs(sel) do
        aegisub.progress.set(idx / #sel * 100)
        Kite.LineOps.checkCancelled()
        local ln = subs[i]
        local text = normalizeString(ln.text)
        local tokens = (not hasOverridePattern(text, "\\[kK][fot]?%s*%d") and validateDuration(ln)) and tokenize(text) or {}
        local total = 0
        for _, token in ipairs(tokens) do total = total + (token.syllables and #token.syllables or 0) end
        if total > 0 then
            local cs = math.max(0, math.floor((ln.end_time - ln.start_time) / 10 + 0.5))
            local base, rem = math.floor(cs / total), cs % total
            local out, kix = {}, 1
            for _, token in ipairs(tokens) do
                if token.syllables then
                    for _, syllable in ipairs(token.syllables) do
                        local duration = base + (kix <= rem and 1 or 0)
                        out[#out+1] = "{\\k" .. duration .. "}" .. syllable
                        kix = kix + 1
                    end
                else
                    out[#out+1] = token.raw
                end
            end
            local updated = cloneLine(ln)
            updated.text = table.concat(out)
            updates[#updates+1] = { index = i, line = updated }
        end
    end
    local function applyUpdates()
        for _, update in ipairs(updates) do subs[update.index] = update.line end
    end
    if #updates > 0 then Kite.LineOps.transaction(subs, applyUpdates) end
end

local function foldCopy(subs, sel)
    if #sel == 0 then showMsg(L("err_no_lines_selected")); return end
    local act = sel[1]
    local function parseLineFold(line)
        if not line.extra then return nil end
        local info = line.extra["_aegi_folddata"]; if not info then return nil end
        local side, collapsed, id = info:match("^(%d+);(%d+);(%d+)$")
        if not side then return nil end
        return { side = tonumber(side), collapsed = tonumber(collapsed), id = tonumber(id) }
    end
    local foldStack, newSelection, foldAroundLine, closed = {}, {}
    for i = 1, #subs do
        if subs[i].class == "dialogue" then
            local line = subs[i]
            local fd = parseLineFold(line)
            if fd and fd.side == 0 then table.insert(foldStack, { index = i, id = fd.id }) end
            if i == act then
                if #foldStack == 0 then
                    showMsg(L("err_not_inside_fold"))
                    return
                end
                foldAroundLine = foldStack[#foldStack]
                newSelection = {}
                for j = foldAroundLine.index, i do table.insert(newSelection, j) end
            elseif i > act and foldAroundLine then
                table.insert(newSelection, i)
            end
            if fd and fd.side == 1 then
                if #foldStack > 0 and foldStack[#foldStack].id == fd.id then
                    local opening = table.remove(foldStack)
                    if foldAroundLine == opening then closed = true; break end
                end
            end
        end
    end
    if not closed or #newSelection == 0 then
        showMsg(L("err_no_fold_group")); return
    end
    local clipboard = {}
    for _, idx in ipairs(newSelection) do
        local l = subs[idx]
        if l.class == "dialogue" then
            local s = string.format("%s: %d,%s,%s,%s,%s,%d,%d,%d,%s,%s",
                l.comment and "Comment" or "Dialogue",
                l.layer, msToAssTime(l.start_time), msToAssTime(l.end_time),
                l.style, l.actor, l.margin_l or 0, l.margin_r or 0, l.margin_t or l.margin_v or 0,
                l.effect, l.text)
            table.insert(clipboard, s)
        end
    end
    local txt = table.concat(clipboard, "\n")
    aegisub.dialog.display({
        { class = "label", label = string.format("Fold group found (%d lines).\nCopy text below:", #newSelection), x = 0, y = 0, width = 40, height = 1 },
        { class = "textbox", name = "clipboard", text = txt, x = 0, y = 1, width = 40, height = 20 },
    }, { L("btn_ok") })
    return newSelection
end


local function normalizeStutter(subs, sel)
    for _, i in ipairs(sel) do
        local l = subs[i]
        local hasTT = normalizeString(l.effect):find("%[TT%]") ~= nil
        local pre, text = splitLeadingBraceBlocks(l.text)
        local punct, rest = "", text
        local scanning = true
        while scanning do
            if startsWith(rest, invExclamation) then punct = punct .. invExclamation; rest = rest:sub(#invExclamation + 1)
            elseif startsWith(rest, invQuestion) then punct = punct .. invQuestion; rest = rest:sub(#invQuestion + 1)
            elseif rest:match("^%s") then punct = punct .. rest:sub(1, 1); rest = rest:sub(2)
            else scanning = false end
        end
        local chars = {}
        for c in rest:gmatch(utf8CharPattern) do table.insert(chars, c) end
        if #chars > 0 and isLetter(chars[1]) then
            local first = chars[1]
            local base = unicodeUpper(first)
            local firstLower = unicodeLower(first)
            local isStutter = (#chars >= 3 and chars[2] == "-" and unicodeLower(chars[3]) == firstLower)
            if isStutter then
                local res, mode = {}, true
                for _, c in ipairs(chars) do
                    if mode then
                        if c == "-" then table.insert(res, "-")
                        elseif unicodeLower(c) == firstLower then table.insert(res, base)
                        else mode = false; table.insert(res, c) end
                    else
                        table.insert(res, c)
                    end
                end
                l.text = pre .. punct .. table.concat(res)
            elseif hasTT then
                local tail = table.concat(chars, "", 2)
                l.text = pre .. punct .. base .. "-" .. base .. tail
            end
        end
        subs[i] = l
    end
end

local function remplacer(subs, sel)
    if #sel < 1 then showMsg(L("err_no_selection")); return end
    local dlg = {
        { class="label",   x=0,  y=0,  width=40, height=1, label = L("lbl_original_text") },
        { class="textbox", x=0,  y=1,  width=40, height=10, name="original", text="" },
        { class="label",   x=41, y=0,  width=40, height=1, label = L("lbl_replacement_text") },
        { class="textbox", x=41, y=1,  width=40, height=10, name="replacement", text="" },
        { class="label",   x=0,  y=11, width=81, height=1, label = L("lbl_replacer_help") },
    }
    local ret, res = aegisub.dialog.display(dlg, { L("btn_replace_all"), L("btn_cancel") }, { ok = L("btn_replace_all"), close = L("btn_cancel") })
    if ret ~= L("btn_replace_all") or not ret then return end
    local function rows(value)
        value = value:gsub("\r\n", "\n"):gsub("\r", "\n"):gsub("\n$", "")
        local result = {}
        for row in (value .. "\n"):gmatch("(.-)\n") do result[#result+1] = row end
        return result
    end
    local origs, reps = rows(res.original), rows(res.replacement)
    local map = {}
    if #origs ~= #reps then showMsg(L("lbl_replacer_help")); return end
    for index, original in ipairs(origs) do
        local replacement = reps[index]
        if (original == "") ~= (replacement == "") or (map[original] and map[original] ~= replacement) then
            showMsg(L("lbl_replacer_help")); return
        end
        if original ~= "" then map[original] = replacement end
    end
    local function replaceVisible(text)
        local info = Kite.LineOps.analyzeText(text)
        local repl = map[info.visible]
        if not repl or repl == info.visible or info.has_drawing or info.visible ~= info.plain
           or hasOverridePattern(text, "\\[kK][fot]?%s*%d") then return end
        local first, last
        for _, section in ipairs(info.sections) do
            if section.type == "text" then
                first = first or section.start
                last = section.finish
            end
        end
        if first and not text:sub(first, last):find("%b{}") and not info.visible_raw:find("\\[Nnh]") then
            return text:sub(1, first-1) .. repl .. text:sub(last+1)
        end
        local words, index = {}, 0
        for word in repl:gmatch("[^ \t-\r]+") do words[#words+1] = word end
        local replaced = mutateTextOutsideBlocks(text, function(value)
            return value:gsub("(\\?)([^ \t-\r\\]+)", function(escape, word)
                local prefix = ""
                if escape ~= "" then
                    if #word == 1 or not word:find("^[Nnh]") then return end
                    prefix, word = escape .. word:sub(1,1), word:sub(2)
                end
                index = index + 1
                return prefix .. (words[index] or word)
            end)
        end)
        if index == #words and visibleText(replaced) == repl then return replaced end
    end
    local mod = 0
    for _, i in ipairs(sel) do
        local line = subs[i]
        if isEditableDialogue(line) and not isVectorDrawing(line) then
            local replaced = replaceVisible(normalizeString(line.text))
            if replaced then
                line.text = replaced
                if not reservedEffect(line.effect) then addEffectMarker(line, "[REPLACED]") end
                subs[i] = line; mod = mod + 1
            end
        end
    end
    showMsg(string.format(L("msg_replacer_done"), mod))
end

local function shiftToFirst(subs, sel)
    if #sel < 2 then showMsg(L("err_shift_min_two")); return end
    local line1 = subs[sel[1]]
    local line2 = subs[sel[2]]
    if not isDialogue(line1) or not isDialogue(line2) then
        showMsg(L("err_shift_first_two"))
        return
    end
    local indices = {}
    for k = 2, #sel do
        if isDialogue(subs[sel[k]]) then indices[#indices+1] = sel[k] end
    end
    TimingOperations.shiftBlock(subs, indices, line1.start_time - line2.start_time)
end

local utilitySections = {
    {
        id    = "case",
        label_key = "lbl_section_case",
        items = {
            { name="",                                  func = nil },
            { name="Toggle \\an8",                      func = TextOperations.toggleAlignment,      includeVector = true },
            { name="Toggle Italics",                    func = TextOperations.toggleItalics },
            { name="Uppercase",                         func = TextOperations.toUppercase },
            { name="Lowercase",                         func = TextOperations.toLowercase },
            { name="Title Case",                        func = TextOperations.toTitleCase },
            { name="Sentence Case",                     func = TextOperations.toSentenceCase },
            { name="Capitalize First",                  func = TextOperations.capitalizeFirst },
            { name="Lowercase First",                   func = TextOperations.lowercaseFirst },
        },
    },
    {
        id    = "punct",
        label_key = "lbl_section_punct",
        items = {
            { name="" },
            { name="Toggle " .. invExclamation .. "!",                       func = TextOperations.toggleExclamation },
            { name="Toggle " .. invQuestion .. "?",                          func = TextOperations.toggleQuestion },
            { name="Toggle " .. invExclamation .. invQuestion .. "?!",      func = TextOperations.toggleBothSigns },
            { name="Normalize Ellipsis",                func = TextOperations.formatEllipsis },
            { name="Add Ellipsis",                      func = TextOperations.addEndingEllipsis },
            { name="Erase Leading Ellipsis",            func = TextOperations.eraseLeadingEllipsis },
            { name="Erase Inner Ellipsis",              func = TextOperations.eraseInnerEllipsis },
            { name="Ellipsis to Comma",                 func = TextOperations.ellipsisToComma },
            { name="Ellipsis to Period",                func = TextOperations.ellipsisToPeriod },
            { name="Unify Quotes",                      func = TextOperations.normalizeQuotes },
            { name="Latin Quotes (" .. leftGuillemet .. rightGuillemet .. ")", func = TextOperations.toLatinQuotes },
            { name="Normalize Dashes",                  func = TextOperations.normalizeDashes },
            { name="Trim Trailing Spaces",              func = TextOperations.trimTrailingSpaces },
            { name="Remove Duplicate Letters",          func = TextOperations.removeDuplicateLetters },
            { name="Add Stutter",                       func = SmartOperations.injectStutter },
            { name="Add Ah Prefix",                     func = SmartOperations.injectAhPrefix },
            { name="Normalize Stutter",                   func = normalizeStutter },
        },
    },
    {
        id    = "tags",
        label_key = "lbl_section_tags",
        items = {
            { name="" },
            { name="Fold by Identifier",               func = MarkerOperations.randomFolds,         includeComments = true, includeVector = true, returnsSelection = true },
            { name="Extract Tags",                      func = TagOperations.extractTags,           includeVector = true },
            { name="Reinsert Tags",                     func = TagOperations.reinsertTags,          includeVector = true },
            { name="Remove Tags",                       func = TagOperations.removeAllTags },
            { name="Merge Tags",                        func = TagOperations.mergeTags,             includeVector = true },
            { name="Remove Inline Comments",                   func = TagOperations.removeComments },
            { name="Extract Actors and Split",                      func = TagOperations.parseActor,            returnsSelection = true },
            { name="Swap Text and Comments",                      func = TagOperations.swapComment },
            { name="Delete Comment Lines",              func = SmartOperations.deleteCommentLines,  includeComments = true, includeVector = true, returnsSelection = true },
            { name="Comments to Top",                   func = SmartOperations.commentsToTop,       includeComments = true, includeVector = true },
            { name="Comments to Bottom",                func = SmartOperations.commentsToBottom,    includeComments = true, includeVector = true },
            { name="Effects to Top",                    func = TagOperations.effectsToTop,          includeComments = true, includeVector = true },
        },
    },
    {
        id    = "smart",
        label_key = "lbl_section_smart",
        items = {
            { name="" },
            { name="Smart Break", func = TimingOperations.smartLineBreak },
            { name="Smart Split", func = SmartOperations.Split.main, returnsSelection = true, mutates = false },
            { name="Bidirectional Snapping",            func = SmartOperations.bidirectionalSnapping, includeComments = true, includeVector = true },
            { name="Remove Honorifics",                 func = SmartOperations.removeHonorifics },
            { name="Caption Clarifier",                 func = SmartOperations.clarifyCaption },
            { name="Complete Sentences",                func = SmartOperations.completeSentences, returnsSelection = true },
            { name="Erase Blank Lines",                 func = SmartOperations.eraseBlankLines,     returnsSelection = true },
            { name="Current Frame to Effect",     func = frameToEffect,                     includeVector = true },
            { name="Copy Fold",    func = foldCopy,                           includeComments = true, includeVector = true, returnsSelection = true, mutates = false },
        },
    },
    {
        id    = "split",
        label_key = "lbl_section_split",
        items = {
            { name="" },
            { name="Split by Sentence",                 func = TimingOperations.splitBySentence,    returnsSelection = true },
            { name="Split by Comma",                    func = TimingOperations.splitByComma,       returnsSelection = true },
            { name="Pivot \\N",                         func = TimingOperations.pivotLinebreak },
            { name="Remove \\N",                        func = TimingOperations.removeLinebreaks },
            { name="Join Same Text",                    func = TimingOperations.joinSameText,       returnsSelection = true },
            { name="Join Overlaps",                     func = TimingOperations.joinOverlaps,       returnsSelection = true },
            { name="Join Overlap Sentences",            func = TimingOperations.joinOverlapSentences, returnsSelection = true },
            { name="Divide by \\N",                     func = TimingOperations.splitByLinebreak,   returnsSelection = true },
        },
    },
    {
        id    = "time",
        label_key = "lbl_section_time",
        items = {
            { name="" },
            { name="Copy Times",                        func = TimingOperations.copyTimes,          includeVector = true },
            { name="Select Time Range",                       func = TimingOperations.timePicker,         returnsSelection = true, includeVector = true, mutates = false },
            { name="Sort by Text Length",                    func = TimingOperations.sortByLength },
            { name="Sort by CPS",                       func = TimingOperations.sortByCPS },
            { name="Sort Odd Even",                     func = TimingOperations.sortByEvenOdd,      includeComments = true, includeVector = true },
            { name="Count CPS",                         func = TimingOperations.showCPS, mutates = false },
            { name="Import Text",               func = TimingOperations.importText,         returnsSelection = true },
            { name="Kite Timing", func = kiteTiming,                       includeVector = true },
            { name="Align to First Start",  func = shiftToFirst,                      includeComments = true },
            { name="Start Snap Back",                   func = SmartOperations.startSnapBack, includeComments = true, includeVector = true },
            { name="Start Snap Forward",                func = SmartOperations.startSnapForward, includeComments = true, includeVector = true },
            { name="End Snap Back",                     func = SmartOperations.endSnapBack, includeComments = true, includeVector = true },
            { name="End Snap Forward",                  func = SmartOperations.endSnapForward, includeComments = true, includeVector = true },
            { name="Add Lead-In Left",                  func = TimingOperations.addLeadIn, includeVector = true },
            { name="Add Lead-In Right",                 func = TimingOperations.addLeadInRight, includeVector = true },
            { name="Add Lead-Out Left",                 func = TimingOperations.addLeadOutLeft, includeVector = true },
            { name="Add Lead-Out Right",                func = TimingOperations.addLeadOut, includeVector = true },
            { name="Chain Left",                        func = TimingOperations.chainLeft, includeVector = true },
            { name="Chain Right",                       func = TimingOperations.chainRight, includeVector = true },
        },
    },
    {
        id    = "kara",
        label_key = "lbl_section_kara",
        items = {
            { name="" },
            { name="Shift Following Lines", func = TimingOperations.shiftFollowing, includeComments = true, includeVector = true, mutates = false, preserveActive = true },
            { name="Romaji Karaoker (Word → \\k)",      func = romajiKara },
        },
    },
}

local function findUtilityEntry(sectionId, name)
    for _, sec in ipairs(utilitySections) do
        if sec.id == sectionId then
            for _, it in ipairs(sec.items) do
                if it.name == name then return it end
            end
        end
    end
    return nil
end

local function runUtilityEntry(entry, subs, sel, active)
    if not entry or not entry.func or #sel == 0 then return sel end
    local target
    if entry.includeComments then target = collectDialogueSelection(subs, sel)
    elseif entry.includeVector   then target = collectEditableSelection(subs, sel)
    else                          target = collectEditableTextSelection(subs, sel) end
    if #target == 0 then return sel end
    local result = entry.func(subs, target, active)
    if entry.returnsSelection and type(result) == "table" then return result end
    return sel
end

function MarkerOperations.parseMpvQcTime(value)
    local h, m, s, ms = normalizeString(value):match("%[(%d+):(%d+):(%d+)%.(%d+)%]")
    if not h then h, m, s = normalizeString(value):match("%[(%d+):(%d+):(%d+)%]") end
    if not h then return nil end
    return clockToMs(h, m, s, ms)
end

function MarkerOperations.parseMpvQc(raw, tolerance)
    local out = {}
    tolerance = tolerance or 1000
    for rawLine in normalizeString(raw):gmatch("[^\r\n]+") do
        local line = trimText(rawLine)
        local timeStr, kind, comment = line:match("(%[%d+:%d+:%d+%.?%d*%])%s*%[([^%]]+)%]%s*(.*)")
        if timeStr and comment and comment ~= "" then
            local time = MarkerOperations.parseMpvQcTime(timeStr)
            if time then
                out[#out+1] = {
                    time = time,
                    kind = trimText(kind),
                    comment = trimText(comment),
                    start_time = time - tolerance,
                    end_time = time + tolerance,
                }
            end
        end
    end
    return out
end

function MarkerOperations.splitQcComment(comment)
    local suggestions = {}
    local observation = normalizeString(comment):gsub("%b{}", function(block)
        local inner = trimText(block:sub(2, -2))
        if inner:find("[{}\\]") then return (block:gsub("{", "("):gsub("}", ")")) end
        if inner ~= "" then suggestions[#suggestions+1] = "{" .. inner .. "}" end
        return " "
    end)
    observation = trimText(observation:gsub("[ \t-\r]+", " "))
    return observation, suggestions
end

function MarkerOperations.addQcSuggestion(line, suggestion)
    local text = normalizeString(line.text)
    if suggestion ~= "" and not text:find(escapeLuaPattern(suggestion), 1) then
        line.text = text .. (text == "" and "" or " ") .. suggestion
    end
end

local function mpvQcTool(subs, sel)
    local state = { tolerance = "1000", raw = "" }
    while true do
        local dlg = {
            { class="label", label=L("lbl_mpvqc_title"), x=0, y=0, width=4, height=1 },
            { class="label", label=L("lbl_mpvqc_tolerance"), x=0, y=1, width=1, height=1 },
            { class="edit", name="tolerance", value=state.tolerance, x=1, y=1, width=1 },
            { class="label", label=L("lbl_mpvqc_paste"), x=0, y=2, width=4, height=1 },
            { class="textbox", name="raw", text=state.raw, x=0, y=3, width=65, height=14 },
        }
        local button, result = aegisub.dialog.display(dlg, { L("btn_apply"), L("btn_cancel") })
        if button ~= L("btn_apply") then return end
        state = result
        local tolerance = tonumber(result.tolerance)
        if not tolerance or tolerance < 0 then
            showMsg(L("err_tolerance_positive"))
        elseif trimText(result.raw) == "" then
            showMsg(L("err_paste_mpvqc"))
        else
            local comments = MarkerOperations.parseMpvQc(result.raw, tolerance)
            if #comments == 0 then
                showMsg(L("err_no_mpvqc_comments"))
            else
                local modified = 0
                for _, i in ipairs(collectEditableSelection(subs, sel)) do
                    Kite.LineOps.checkCancelled()
                    local line = subs[i]
                    if validateDuration(line) and not reservedEffect(line.effect) then
                        local effect, text = line.effect, line.text
                        for _, qc in ipairs(comments) do
                            if (tolerance == 0 and line.start_time <= qc.time and qc.time < line.end_time)
                                or timeInt(line.start_time, line.end_time, qc.start_time, qc.end_time) > 0 then
                                local observation, suggestions = MarkerOperations.splitQcComment(qc.comment)
                                if observation == "" then observation = qc.kind ~= "" and qc.kind or "Observation" end
                                addEffectMarker(line, "[QC: " .. observation:gsub(",", ";") .. "]")
                                if not isVectorDrawing(line) then
                                    for _, suggestion in ipairs(suggestions) do MarkerOperations.addQcSuggestion(line, suggestion) end
                                end
                            end
                        end
                        if line.effect ~= effect or line.text ~= text then subs[i] = line; modified = modified + 1 end
                    end
                end
                showMsg(string.format(L("msg_mpvqc_done"), modified))
                return
            end
        end
    end
end

local RemoverOps = {}

function RemoverOps.anySelected(opts)
    for k, v in pairs(opts or {}) do
        if type(k) == "string" and k:match("^rem_") and v == true then return true end
    end
    return false
end

function RemoverOps.removeVisibleSet(value, set)
    local out, changed = {}, false
    for _, c in ipairs(splitUtf8Chars(normalizeString(value))) do
        if set[c] then changed = true else out[#out+1] = c end
    end
    return table.concat(out), changed
end

function RemoverOps.removeStutterText(value)
    local chars, out, i = Kite.LineOps.graphemes(normalizeString(value)), {}, 1
    while i <= #chars do
        if i + 2 <= #chars and (not isLetter(chars[i-1]) or chars[i-1]:match("^\\[Nnh]$"))
           and isLetter(chars[i]) and not chars[i]:match("^\\[Nnh]$") and chars[i + 1] == "-"
           and isLetter(chars[i + 2]) and unicodeLower(chars[i]) == unicodeLower(chars[i + 2]) then
            i = i + 2
        else
            out[#out+1] = chars[i]
            i = i + 1
        end
    end
    return table.concat(out)
end

RemoverOps.removeDuplicateLettersText = normalizeRepeatedLetters
RemoverOps.removeLeadingEllipsisText = stripLeadingEllipsisText

function RemoverOps.cleanTextSection(value, opts)
    local t = normalizeString(value)
    if opts.rem_n then t = t:gsub("[ \t]*\\[Nn][ \t]*", " ") end
    if opts.rem_h then t = t:gsub("[ \t]*\\h[ \t]*", " "):gsub("[ \t]*" .. NBSP .. "[ \t]*", " ") end
    if opts.rem_combo then
        t = t:gsub(invExclamation .. invQuestion, ""):gsub(invQuestion .. invExclamation, "")
        for _, q in ipairs({"?", fullwidthQuestion}) do
            for _, ex in ipairs({"!", fullwidthExclamation}) do
                t = t:gsub("%" .. q .. ex, ""):gsub(ex .. "%" .. q, "")
            end
        end
    end
    if opts.rem_excl then
        t = RemoverOps.removeVisibleSet(t, {
            [invExclamation]=true, ["!"]=true, [fullwidthExclamation]=true,
        })
    end
    if opts.rem_quest then
        t = RemoverOps.removeVisibleSet(t, {
            [invQuestion]=true, ["?"]=true, [fullwidthQuestion]=true,
        })
    end
    if opts.rem_all_commas then t = RemoverOps.removeVisibleSet(t, { [","]=true, [cjkComma]=true, [fullwidthComma]=true }) end
    if opts.rem_quotes then
        t = RemoverOps.removeVisibleSet(t, {
            ["\""]=true, [leftDoubleQuote]=true, [rightDoubleQuote]=true,
            [doubleLowQuote]=true, [doubleHighReversedQuote]=true,
            [string.char(0xEF,0xBC,0x82)]=true,
            [leftGuillemet]=true, [rightGuillemet]=true,
            [string.char(0xE3,0x80,0x8C)]=true, [string.char(0xE3,0x80,0x8D)]=true,
            [string.char(0xE3,0x80,0x8E)]=true, [string.char(0xE3,0x80,0x8F)]=true,
        })
    end
    if opts.rem_apostrophes then
        t = RemoverOps.removeVisibleSet(t, {
            ["'"]=true, [leftSingleQuote]=true, [rightSingleQuote]=true,
            [singleLowQuote]=true, [singleHighReversedQuote]=true,
            [string.char(0xEF,0xBC,0x87)]=true,
            [leftSingleGuillemet]=true, [rightSingleGuillemet]=true,
        })
    end
    if opts.rem_stutter then t = RemoverOps.removeStutterText(t) end
    if opts.rem_dup_letters then t = RemoverOps.removeDuplicateLettersText(t) end
    if opts.rem_ellipsis then
        t = t:gsub(horizontalEllipsis, ""):gsub(twoDotLeader, ""):gsub("%.%.%.+", "")
    end
    if opts.rem_double_space then t = t:gsub("[ \t][ \t]+", " ") end
    return t
end

function RemoverOps.trimVisibleEdges(text)
    local leading, body = splitLeadingBraceBlocks(text)
    local core, trailing = splitTrailingTagBlocks(body)
    core = core:gsub("^[ \t]+", ""):gsub("[ \t]+$", "")
    return leading .. core .. trailing
end

function RemoverOps.removeOneFinalComma(text)
    local tokens, cursor = {}, 1
    text = normalizeString(text)
    while cursor <= #text do
        local s, e = text:find("%b{}", cursor)
        if not s then
            for _, c in ipairs(Kite.LineOps.graphemes(text:sub(cursor))) do tokens[#tokens+1] = { c, true } end
            break
        end
        if s > cursor then
            for _, c in ipairs(Kite.LineOps.graphemes(text:sub(cursor, s - 1))) do tokens[#tokens+1] = { c, true } end
        end
        tokens[#tokens+1] = { text:sub(s, e), false }
        cursor = e + 1
    end
    for i = #tokens, 1, -1 do
        if tokens[i][2] then
            local c = tokens[i][1]
            if isWhitespaceChar(c) or c:match("^\\[Nnh]$") or closingPunctuation[c] then
            elseif c == "," or c == cjkComma or c == fullwidthComma then
                table.remove(tokens, i)
                local out = {}
                for _, token in ipairs(tokens) do out[#out+1] = token[1] end
                return table.concat(out), true
            else
                return text, false
            end
        end
    end
    return text, false
end

function RemoverOps.removeFinalComma(text)
    local current = normalizeString(text)
    while true do
        local nextText, removed = RemoverOps.removeOneFinalComma(current)
        if not removed then return current end
        current = nextText
    end
end

function RemoverOps.cleanLine(line, opts)
    local before = normalizeString(line.text)
    if opts.rem_inline_comments then line.text = stripComments(line.text) end
    if opts.rem_italic_tags then line.text = removeOverridePattern(line.text, "\\i[01]") end
    if opts.rem_q_tags then line.text = removeOverridePattern(line.text, "\\q%d") end
    if opts.rem_an8 then line.text = removeOverridePattern(line.text, "\\an8") end
    if opts.rem_leading_ellipsis then
        local leading, rest = splitLeadingBraceBlocks(line.text)
        line.text = leading .. RemoverOps.removeLeadingEllipsisText(rest)
    end
    mutateTextSections(line, function(value) return RemoverOps.cleanTextSection(value, opts) end)
    if opts.rem_final_commas then line.text = RemoverOps.removeFinalComma(line.text) end
    if opts.rem_edge_space then line.text = RemoverOps.trimVisibleEdges(line.text) end
    return before ~= normalizeString(line.text)
end

function RemoverOps.gui(subs, sel)
    local dlg = {
        { class="label", label=L("lbl_remover_title"), x=0, y=0, width=6, height=1 },
        { class="label", label=L("lbl_remover_text"), x=0, y=1, width=3, height=1 },
        { class="checkbox", name="rem_n", label=L("chk_rem_n"), value=false, x=0, y=2, width=2, height=1 },
        { class="checkbox", name="rem_h", label=L("chk_rem_h"), value=false, x=2, y=2, width=2, height=1 },
        { class="checkbox", name="rem_double_space", label=L("chk_rem_double_space"), value=false, x=4, y=2, width=2, height=1 },
        { class="checkbox", name="rem_edge_space", label=L("chk_rem_edge_space"), value=false, x=0, y=3, width=2, height=1 },
        { class="checkbox", name="rem_excl", label=L("chk_rem_excl"), value=false, x=2, y=3, width=2, height=1 },
        { class="checkbox", name="rem_quest", label=L("chk_rem_quest"), value=false, x=4, y=3, width=2, height=1 },
        { class="checkbox", name="rem_combo", label=L("chk_rem_combo"), value=false, x=0, y=4, width=2, height=1 },
        { class="checkbox", name="rem_final_commas", label=L("chk_rem_final_commas"), value=false, x=2, y=4, width=2, height=1 },
        { class="checkbox", name="rem_all_commas", label=L("chk_rem_all_commas"), value=false, x=4, y=4, width=2, height=1 },
        { class="checkbox", name="rem_quotes", label=L("chk_rem_quotes"), value=false, x=0, y=5, width=2, height=1 },
        { class="checkbox", name="rem_apostrophes", label=L("chk_rem_apostrophes"), value=false, x=2, y=5, width=2, height=1 },
        { class="checkbox", name="rem_stutter", label=L("chk_rem_stutter"), value=false, x=4, y=5, width=2, height=1 },
        { class="checkbox", name="rem_dup_letters", label=L("chk_rem_dup_letters"), value=false, x=0, y=6, width=2, height=1 },
        { class="checkbox", name="rem_leading_ellipsis", label=L("chk_rem_leading_ellipsis"), value=false, x=2, y=6, width=2, height=1 },
        { class="checkbox", name="rem_ellipsis", label=L("chk_rem_ellipsis"), value=false, x=4, y=6, width=2, height=1 },
        { class="label", label=L("lbl_remover_tags"), x=0, y=7, width=3, height=1 },
        { class="checkbox", name="rem_italic_tags", label=L("chk_rem_italic_tags"), value=false, x=0, y=8, width=2, height=1 },
        { class="checkbox", name="rem_q_tags", label=L("chk_rem_q_tags"), value=false, x=2, y=8, width=2, height=1 },
        { class="checkbox", name="rem_an8", label=L("chk_rem_an8"), value=false, x=4, y=8, width=2, height=1 },
        { class="label", label=L("lbl_remover_comments"), x=0, y=9, width=3, height=1 },
        { class="checkbox", name="rem_comment_lines", label=L("chk_rem_comment_lines"), value=false, x=0, y=10, width=3, height=1 },
        { class="checkbox", name="rem_inline_comments", label=L("chk_rem_inline_comments"), value=false, x=3, y=10, width=3, height=1 },
    }
    local button, result = aegisub.dialog.display(dlg, { L("btn_apply"), L("btn_cancel") })
    if button ~= L("btn_apply") then return false end
    local state = result
    if not RemoverOps.anySelected(state) then showMsg(L("err_remover_none")); return false end
    local modified, deleted, deleteSet = 0, 0, {}
    for _, i in ipairs(sel) do
        local line = subs[i]
        if isDialogue(line) and not line.comment then
            if RemoverOps.cleanLine(line, state) then
                subs[i] = line
                modified = modified + 1
            end
        end
    end
    if state.rem_comment_lines then
        for _, i in ipairs(sel) do
            local line = subs[i]
            if isDialogue(line) and line.comment then deleteSet[i] = true end
        end
        local sorted = {}
        for i in pairs(deleteSet) do sorted[#sorted+1] = i end
        table.sort(sorted, function(a, b) return a > b end)
        for _, i in ipairs(sorted) do subs.delete(i); deleted = deleted + 1 end
    end
    showMsg(string.format(L("msg_remover_done"), modified, deleted))
    return remapSelectionAfterDeletion(subs, sel, deleteSet)
end

local primaryTools = {
    { name = "Joinator", func = TimingOperations.joinDialog, returnsSelection = true, mutates = false },
    { name = "Text and Tag Cleanup", button = "Cleanup", func = RemoverOps.gui, returnsSelection = true },
    { name = "Final Data", func = function(subs, sel) return Kite.EventOps.properties.run(subs, sel, {language=currentConfig.language}) end, mutates=false, returnsSelection=true },
}
local suiteTools = {
    { name = "" },
    { name = "Text Replacer", func = remplacer },
    { name = "mpv QC", func = mpvQcTool },
}
local suiteToolNames = {}
for _, t in ipairs(suiteTools) do suiteToolNames[#suiteToolNames+1] = t.name end

local function findSuiteTool(name)
    for _, t in ipairs(suiteTools) do if t.name == name then return t end end
end

local function rowMasterGui(subs, sel, active)
    if not sel or #sel == 0 then showMsg(L("err_no_selection")); return end

    resolveConfig()

    local state = {
        tm = "All Selected", tv = "",

        preset = "", kf_mode = "", kf_dir = "", single_marker = "",
        short_ms = 0, long_ms = 0, twin_kf_ms = 0, miss_kf_ms = 0,
        overtime_ms = 0, min_cps = 0, max_cps = 0,
        gap_ms = 0, large_gap_ms = 0, max_width = 0,
        kf_seal = false, gap_mark_continuous = false, gap_ignore_kf = false, clear_old = true,
        sec_case = "", sec_punct = "", sec_tags = "", sec_smart = "", sec_split = "", sec_time = "", sec_kara = "",

        mr = "", mm = "Import Effects", mc = false, same_layers = false,
        ct = "",
    }

    while true do
        local ui = {
            tm = UI.options({ "All Selected","By Style","By Actor","By Effect","By Layer" }, state.tm),
            preset = UI.options({ "","Ends Only","Start Only","Full Audit","Duration","CPS","Short Gaps","Large Gaps","Both Gaps","Overtime" }, state.preset),
            kf_mode = UI.options({ "","End Only","Start Only","Both" }, state.kf_mode),
            kf_dir = UI.options({ "","KF Back","KF Forward","KF Both" }, state.kf_dir),
            sec_case = UI.utilityOptions(utilitySections[1], state.sec_case),
            sec_punct = UI.utilityOptions(utilitySections[2], state.sec_punct),
            sec_tags = UI.utilityOptions(utilitySections[3], state.sec_tags),
            sec_smart = UI.utilityOptions(utilitySections[4], state.sec_smart),
            sec_split = UI.utilityOptions(utilitySections[5], state.sec_split),
            sec_time = UI.utilityOptions(utilitySections[6], state.sec_time),
            sec_kara = UI.utilityOptions(utilitySections[7], state.sec_kara),
            single_marker = UI.options(singleMarkerItems, state.single_marker),
            mm = UI.options({ "Import Effects","Import Text","Import Actor","Import Tags","Import Lines","Song Sync" }, state.mm),
            ct = UI.options(suiteToolNames, state.ct),
        }
        local d = {
            { class="label",    label=L("lbl_apply_to"),                                              x=0,  y=0, width=4, height=1 },
            { class="dropdown", name="tm", items=ui.tm.items, value=ui.tm.value, x=4, y=0, width=8, height=1 },
            { class="label",    label=L("lbl_filter"),                                                x=12, y=0, width=4, height=1 },
            { class="edit",     name="tv", value=state.tv,                                            x=16, y=0, width=8, height=1 },

            { class="label", label=L("title_markers"),   x=0,  y=1, width=11, height=1 },
            { class="label", label="│",                   x=11, y=1, width=1,  height=1 },
            { class="label", label=L("title_utilities"), x=12, y=1, width=12, height=1 },

            { class="label",    label=L("lbl_preset"),                                                x=0, y=2, width=3, height=1 },
            { class="dropdown", name="preset", items=ui.preset.items, value=ui.preset.value, x=3, y=2, width=8, height=1 },
            { class="label",    label="│",                                                            x=11, y=2, width=1, height=1 },

            { class="label",    label=L("lbl_short_ms"),                                              x=0, y=3, width=3, height=1 },
            { class="intedit",  name="short_ms", value=state.short_ms, min=0,                         x=3, y=3, width=3, height=1 },
            { class="label",    label=L("lbl_long_ms"),                                               x=6, y=3, width=3, height=1 },
            { class="intedit",  name="long_ms",  value=state.long_ms,  min=0,                         x=9, y=3, width=2, height=1 },
            { class="label",    label="│",                                                            x=11, y=3, width=1, height=1 },

            { class="label",    label=L("lbl_kf_mode"),                                               x=0, y=4, width=2, height=1 },
            { class="dropdown", name="kf_mode", items=ui.kf_mode.items, value=ui.kf_mode.value, x=2, y=4, width=4, height=1 },
            { class="label",    label=L("lbl_kf_dir"),                                                x=6, y=4, width=2, height=1 },
            { class="dropdown", name="kf_dir", items=ui.kf_dir.items, value=ui.kf_dir.value, x=8, y=4, width=3, height=1 },
            { class="label",    label="│",                                                            x=11, y=4, width=1, height=1 },

            { class="label",    label=L("lbl_twin_ms"),                                               x=0, y=5, width=3, height=1 },
            { class="intedit",  name="twin_kf_ms", value=state.twin_kf_ms, min=0,                     x=3, y=5, width=3, height=1 },
            { class="label",    label=L("lbl_miss_ms"),                                               x=6, y=5, width=3, height=1 },
            { class="intedit",  name="miss_kf_ms", value=state.miss_kf_ms, min=0,                     x=9, y=5, width=2, height=1 },
            { class="label",    label="│",                                                            x=11, y=5, width=1, height=1 },

            { class="checkbox", name="kf_seal", label=L("chk_kf_seal"), hint="[START-ON-KF/END-ON-KF]", value=state.kf_seal,          x=0, y=6, width=5, height=1 },
            { class="label",    label=L("lbl_overtime"),                                              x=5, y=6, width=3, height=1 },
            { class="intedit",  name="overtime_ms", value=state.overtime_ms, min=0,                   x=8, y=6, width=3, height=1 },
            { class="label",    label="│",                                                            x=11, y=6, width=1, height=1 },

            { class="label",    label=L("lbl_section_cps_gap"),                                       x=0, y=7, width=11, height=1 },
            { class="label",    label="│",                                                            x=11, y=7, width=1, height=1 },

            { class="label",    label=L("lbl_min_cps"),                                               x=0, y=8, width=3, height=1 },
            { class="intedit",  name="min_cps", value=state.min_cps, min=0,                           x=3, y=8, width=3, height=1 },
            { class="label",    label=L("lbl_max_cps"),                                               x=6, y=8, width=3, height=1 },
            { class="intedit",  name="max_cps", value=state.max_cps, min=0,                           x=9, y=8, width=2, height=1 },
            { class="label",    label="│",                                                            x=11, y=8, width=1, height=1 },

            { class="label",    label=L("lbl_gap_ms"),                                                x=0, y=9, width=3, height=1 },
            { class="intedit",  name="gap_ms", value=state.gap_ms, min=0,                             x=3, y=9, width=3, height=1 },
            { class="label",    label=L("lbl_max_width"),                                             x=6, y=9, width=3, height=1 },
            { class="intedit",  name="max_width", value=state.max_width, min=0,                       x=9, y=9, width=2, height=1 },
            { class="label",    label="│",                                                            x=11, y=9, width=1, height=1 },

            { class="label",    label=L("lbl_large_gap"),                                             x=0, y=10, width=3, height=1 },
            { class="intedit",  name="large_gap_ms", value=state.large_gap_ms, min=0,                 x=3, y=10, width=3, height=1 },
            { class="checkbox", name="gap_mark_continuous", label=L("chk_gap_continuous"),            value=state.gap_mark_continuous, x=6, y=10, width=5, height=1 },
            { class="label",    label="│",                                                            x=11, y=10, width=1, height=1 },

            { class="checkbox", name="gap_ignore_kf",       label=L("chk_gap_ignore_kf"),             value=state.gap_ignore_kf,       x=0, y=11, width=5, height=1 },
            { class="checkbox", name="clear_old", label=L("chk_clear_old"), value=state.clear_old,    x=5, y=11, width=6, height=1 },
            { class="label",    label="│",                                                            x=11, y=11, width=1, height=1 },

            { class="label",    label=L("lbl_section_case"),    x=12, y=2, width=4, height=1 },
            { class="dropdown", name="sec_case",  items=ui.sec_case.items, value=ui.sec_case.value,  x=16, y=2, width=8, height=1 },

            { class="label",    label=L("lbl_section_punct"),   x=12, y=3, width=4, height=1 },
            { class="dropdown", name="sec_punct", items=ui.sec_punct.items, value=ui.sec_punct.value, x=16, y=3, width=8, height=1 },

            { class="label",    label=L("lbl_section_tags"),    x=12, y=4, width=4, height=1 },
            { class="dropdown", name="sec_tags",  items=ui.sec_tags.items, value=ui.sec_tags.value,  x=16, y=4, width=8, height=1 },

            { class="label",    label=L("lbl_section_smart"),   x=12, y=5, width=4, height=1 },
            { class="dropdown", name="sec_smart", items=ui.sec_smart.items, value=ui.sec_smart.value, x=16, y=5, width=8, height=1 },

            { class="label",    label=L("lbl_section_split"),   x=12, y=6, width=4, height=1 },
            { class="dropdown", name="sec_split", items=ui.sec_split.items, value=ui.sec_split.value, x=16, y=6, width=8, height=1 },

            { class="label",    label=L("lbl_section_time"),    x=12, y=7, width=4, height=1 },
            { class="dropdown", name="sec_time",  items=ui.sec_time.items, value=ui.sec_time.value,  x=16, y=7, width=8, height=1 },

            { class="label",    label=L("lbl_section_kara"),    x=12, y=8, width=4, height=1 },
            { class="dropdown", name="sec_kara",  items=ui.sec_kara.items, value=ui.sec_kara.value,  x=16, y=8, width=8, height=1 },

            { class="label",    label=L("lbl_marker_dd"),       x=12, y=9, width=4, height=1 },
            { class="dropdown", name="single_marker", items=ui.single_marker.items, value=ui.single_marker.value, x=16, y=9, width=8, height=1 },

            { class="label",    label=string.format(L("lbl_selection"), #sel),        x=12, y=10, width=12, height=1 },
            { class="label",    label=L("lbl_dropdown_skip_hint"),                    x=12, y=11, width=12, height=1 },

            { class="label",    label=L("title_data_import"),                                       x=0, y=12, width=24, height=1 },
            { class="label",    label=L("lbl_data_import_mode"),                                    x=0, y=13, width=4, height=1 },
            { class="dropdown", name="mm", items=ui.mm.items, value=ui.mm.value, x=4, y=13, width=8, height=1 },
            { class="checkbox", name="mc", label=L("chk_data_import_cmt"), hint=L("lbl_import_as_comments"), value=state.mc,
                                                                                                  x=12, y=13, width=4, height=1 },
            { class="checkbox", name="same_layers", label=L("chk_data_import_same_layers"), value=state.same_layers,
                                                                                                  x=16, y=13, width=8, height=1 },
            { class="textbox",  name="mr", text=state.mr,                                         x=0, y=14, width=24, height=4 },
            { class="label",    label=L("chk_data_import_skip") .. "  ·  " .. L("data_import_paste_hint"),
                                                                                                  x=0, y=18, width=24, height=1 },

            { class="label",    label=L("title_tools"),                                           x=0, y=19, width=24, height=1 },
            { class="label",    label=L("lbl_suite_tool"),                                        x=0, y=20, width=4, height=1 },
            { class="dropdown", name="ct", items=ui.ct.items, value=ui.ct.value,              x=4, y=20, width=20, height=1 },
        }

        local buttons = { L("btn_execute"), "Cleanup", "Joinator", "Final Data", L("btn_config"), L("btn_help"), L("btn_cancel") }
        local b, r = aegisub.dialog.display(d, buttons, {close=L("btn_cancel")})
        if b == L("btn_cancel") or not b then return end

        r.tm = UI.from(ui.tm, r.tm)
        r.preset = UI.from(ui.preset, r.preset)
        r.kf_mode = UI.from(ui.kf_mode, r.kf_mode)
        r.kf_dir = UI.from(ui.kf_dir, r.kf_dir)
        r.sec_case = UI.from(ui.sec_case, r.sec_case)
        r.sec_punct = UI.from(ui.sec_punct, r.sec_punct)
        r.sec_tags = UI.from(ui.sec_tags, r.sec_tags)
        r.sec_smart = UI.from(ui.sec_smart, r.sec_smart)
        r.sec_split = UI.from(ui.sec_split, r.sec_split)
        r.sec_time = UI.from(ui.sec_time, r.sec_time)
        r.sec_kara = UI.from(ui.sec_kara, r.sec_kara)
        r.single_marker = UI.from(ui.single_marker, r.single_marker)
        r.mm = UI.from(ui.mm, r.mm)
        r.ct = UI.from(ui.ct, r.ct)

        for k, v in pairs(r) do state[k] = v end

        if b == L("btn_config") then
            showConfigDialog()
        elseif b == L("btn_help") then
            showHelp()
        elseif b == "Joinator" or b == "Cleanup" or b == "Final Data" then
            local targeted = getTargetedSelection(subs, sel, {mode=r.tm,value=r.tv})
            if #targeted == 0 then showMsg(L("err_filter_zero"))
            else
                for _, tool in ipairs(primaryTools) do
                    if b == (tool.button or UI.text(tool.name)) then
                        local result = tool.func(subs, targeted)
                        if tool.mutates ~= false then aegisub.set_undo_point("Chrono Suite - " .. tool.name) end
                        return result
                    end
                end
            end
        elseif b == L("btn_execute") then
            local twinVal = tonumber(r.twin_kf_ms)
            if not twinVal or twinVal < 0 then showMsg(L("err_invalid_twin")) else
                local missVal = tonumber(r.miss_kf_ms)
                if not missVal or missVal < 0 then showMsg(L("err_invalid_miss")) else
                    local ovVal = tonumber(r.overtime_ms)
                    if not ovVal or ovVal < 0 then showMsg(L("err_invalid_ov")) else
                        local toolActive = (r.ct and r.ct ~= "")
                        local sectionActive = (r.sec_case ~= "" or r.sec_punct ~= "" or r.sec_tags ~= ""
                            or r.sec_smart ~= "" or r.sec_split ~= "" or r.sec_time ~= "" or r.sec_kara ~= "")
                        local importActive = (r.mr and r.mr:gsub("%s", "") ~= "")
                        local otherChecks = (r.gap_mark_continuous or ovVal > 0
                            or (tonumber(r.short_ms) or 0) > 0 or (tonumber(r.long_ms) or 0) > 0
                            or (tonumber(r.min_cps) or 0) > 0 or (tonumber(r.max_cps) or 0) > 0
                            or (tonumber(r.gap_ms) or 0) > 0 or (tonumber(r.large_gap_ms) or 0) > 0
                            or (tonumber(r.max_width) or 0) > 0)
                        local auditActive = r.preset ~= "" or r.single_marker ~= "" or r.kf_seal or twinVal > 0 or missVal > 0 or otherChecks

                        if not (toolActive or sectionActive or importActive or auditActive) then return end

                        local tsel = getTargetedSelection(subs, sel, { mode = r.tm, value = r.tv })
                        if #tsel == 0 then
                            showMsg(L("err_filter_zero"))
                        else
                            aegisub.progress.task("Chrono Suite - Executing...")

                            if toolActive then
                                local tool = findSuiteTool(r.ct)
                                if tool and tool.func then
                                    local result = tool.func(subs, tsel)
                                    if tool.returnsSelection and type(result) == "table" then
                                        if tool.mutates ~= false then aegisub.set_undo_point("Chrono Suite - " .. r.ct) end
                                        return result
                                    end
                                end
                                if tool and tool.mutates ~= false then aegisub.set_undo_point("Chrono Suite - " .. r.ct) end
                                return
                            end

                            if r.sec_kara == "Shift Following Lines" then
                                local found = false
                                for _, index in ipairs(tsel) do if index == active then found = true end end
                                local unstable = false
                                for _, id in ipairs({"tags", "smart", "split", "time"}) do
                                    local entry = findUtilityEntry(id, r["sec_" .. id])
                                    if entry and (entry.returnsSelection or entry.name:match("^Sort ") or entry.name:match(" to Top$") or entry.name:match(" to Bottom$")) then
                                        unstable = true
                                    end
                                end
                                if not found or unstable then
                                    showMsg(UI.text("shift_active"))
                                    return
                                end
                            end
                            local source = importActive and DataImportOps.splitImportLines(r.mr)
                            local currentSel = tsel
                            local returnedSel
                            local auditCfg
                            if auditActive then
                                auditCfg = {
                                    short_ms = tonumber(r.short_ms) or 0,
                                    long_ms = tonumber(r.long_ms) or 0,
                                    twin_kf_ms = twinVal, miss_kf_ms = missVal, overtime_ms = ovVal,
                                    min_cps = tonumber(r.min_cps) or 0,
                                    max_cps = tonumber(r.max_cps) or 0,
                                    gap_ms = tonumber(r.gap_ms) or 0,
                                    large_gap_ms = tonumber(r.large_gap_ms) or 0,
                                    max_width = tonumber(r.max_width) or 0,
                                    kf_seal = r.kf_seal, kf_mode = r.kf_mode, kf_dir = r.kf_dir,
                                    gap_mark_continuous = r.gap_mark_continuous,
                                    gap_ignore_kf = r.gap_ignore_kf,
                                    clear_old = r.clear_old,
                                    keyframes_only = r.single_marker == "" and not otherChecks,
                                    single_marker = r.single_marker,
                                    check_uppercase=false, check_3liner=false, check_missing_punct=false,
                                    check_punct_balance=false, check_orphan_word=false, check_orphan_tag=false,
                                    check_overlap=false, check_unstyled=false, check_double_italics=false,
                                    check_parentheses=false, check_name_prefix=false, check_sentences=false,
                                    check_needs_split=(tonumber(r.max_width) or 0) > 0, check_empty=false,
                                    check_has_n=false, check_has_pos=false, check_has_clip=false, check_has_fad=false,
                                    check_has_t=false, check_has_k=false, check_has_comment=false, check_has_num=false,
                                    check_has_cjk=false, check_full_italic=false,
                                    check_dbl_space=false, check_edge_space=false,
                                }
                                if r.preset and r.preset ~= "" then
                                    auditCfg = applyPreset(auditCfg, r.preset)
                                    if r.kf_dir and r.kf_dir ~= "" then auditCfg.kf_dir = r.kf_dir end
                                end
                                if auditCfg.keyframes_only then
                                    auditCfg.keyframes = getKeyframes()
                                    if not auditCfg.keyframes or #auditCfg.keyframes == 0 or not msToFrame(0) then
                                        showMsg(L("err_no_keyframes"))
                                        return
                                    end
                                end
                                clearEffects(subs, currentSel)
                            end

                            local mutated = importActive or auditActive
                            if sectionActive then
                                local sectionDd = {
                                    { id = "case",  pick = r.sec_case  },
                                    { id = "punct", pick = r.sec_punct },
                                    { id = "tags",  pick = r.sec_tags  },
                                    { id = "smart", pick = r.sec_smart },
                                    { id = "split", pick = r.sec_split },
                                    { id = "time",  pick = r.sec_time  },
                                    { id = "kara",  pick = r.sec_kara  },
                                }
                                for _, s in ipairs(sectionDd) do
                                    if s.pick and s.pick ~= "" then
                                        local entry = findUtilityEntry(s.id, s.pick)
                                        if entry and entry.mutates ~= false then mutated = true end
                                        local result = runUtilityEntry(entry, subs, currentSel, active)
                                        if entry and entry.returnsSelection then
                                            returnedSel = result
                                            if entry.mutates ~= false then currentSel = result end
                                        end
                                    end
                                end
                            end

                            if importActive and #currentSel > 0 then
                                if r.mm == "Import Lines" then currentSel = DataImportOps.importLines(subs, currentSel, source); returnedSel = currentSel
                                elseif r.mm == "Song Sync" then antSongs(subs, currentSel, source)
                                else DataImportOps.importOverlap(subs, currentSel, source, r.mm, r.same_layers, r.mc) end
                            end

                            if auditCfg and #currentSel > 0 then auditLines(subs, currentSel, auditCfg) end

                            if mutated then aegisub.set_undo_point("Chrono Suite - Executed") end
                            return returnedSel
                        end
                    end
                end
            end
        end
    end
end

local function macroPath(name)
    if name == "" then return script_name end
    return script_name .. "/" .. name
end

local HotkeyMenu = { root = ": Kite Hotkeys :", script = script_name, migrations = {} }

function HotkeyMenu.path(name)
    return HotkeyMenu.root .. "/" .. HotkeyMenu.script .. "/" .. name
end

function HotkeyMenu.addMigration(oldMacroName, newMacroName)
    HotkeyMenu.migrations[oldMacroName] = newMacroName
end

function HotkeyMenu.migrate()
    KiteUI.actions.rename(script_namespace, HotkeyMenu.migrations)
end

local macros = {
    { macroPath(""),                   script_description,                  rowMasterGui },
    { macroPath("Config"),             "Chrono Suite settings",             showConfigDialog },
    { macroPath("Help"),               "Chrono Suite help",                 showHelp },

    { macroPath("Audit/Markers"),       "Run audit markers with current config", function(subs, sel)
            resolveConfig()
            clearEffects(subs, sel)
            auditLines(subs, sel, applyPreset({}, "Full Audit"))
            aegisub.set_undo_point("Chrono Suite - Audit/Markers")
        end, hotkeyName = "Audit Markers" },
}

local function registerMacro(name, description, process)
    depRec:registerMacro(name, description, process, nil, nil, false)
end

for _, m in ipairs(macros) do
    if m.hotkeyName then
        local newPath = HotkeyMenu.path(m.hotkeyName)
        registerMacro(newPath, "Hotkey action. " .. m[2], m[3])
        HotkeyMenu.addMigration(m[1], newPath)
    else
        registerMacro(m[1], m[2], m[3])
    end
end

local utilityMacroGroups = {
    case  = "Case",
    punct = "Punctuation",
    tags  = "Tags",
    smart = "Smart",
    split = "Split Join",
    time  = "Timing",
    kara  = "Karaoke",
}

local function makeUtilityMacro(entry)
    return function(subs, sel, active)
        local result = runUtilityEntry(entry, subs, sel, active)
        if entry.mutates ~= false then aegisub.set_undo_point("Chrono Suite - " .. entry.name) end
        if entry.preserveActive then return result, active end
        return result
    end
end

for _, sec in ipairs(utilitySections) do
    local group = utilityMacroGroups[sec.id] or sec.id
    for _, entry in ipairs(sec.items) do
        if entry.name and entry.name ~= "" and entry.func then
            local root = sec.id == "kara" and "Karaoke" or ("Utility/" .. group)
            local process = makeUtilityMacro(entry)
            local newPath = HotkeyMenu.path(root .. "/" .. entry.name)
            registerMacro(newPath, "Hotkey action. " .. entry.name, process)
            HotkeyMenu.addMigration(macroPath(root .. "/" .. entry.name), newPath)
        end
    end
end

local function makeSuiteToolMacro(tool)
    return function(subs, sel)
        local result = tool.func(subs, sel)
        if tool.mutates ~= false then aegisub.set_undo_point("Chrono Suite - " .. tool.name) end
        if tool.returnsSelection and type(result) == "table" then return result end
    end
end

local shortcutTools = {}
for _, tool in ipairs(primaryTools) do shortcutTools[#shortcutTools+1] = tool end
for _, tool in ipairs(suiteTools) do shortcutTools[#shortcutTools+1] = tool end
for _, tool in ipairs(shortcutTools) do
    if tool.name and tool.name ~= "" and tool.func then
        local process = makeSuiteToolMacro(tool)
        local newPath = HotkeyMenu.path(tool.name)
        registerMacro(newPath, "Hotkey action. " .. tool.name, process)
        HotkeyMenu.addMigration(macroPath("Tools/" .. tool.name), newPath)
    end
end

for _, name in ipairs({"Line Merge and Cleanup", "Properties and Cleanup"}) do
    local target = name == "Line Merge and Cleanup" and "Joinator" or "Final Data"
    HotkeyMenu.addMigration(HotkeyMenu.path(name), HotkeyMenu.path(target))
    HotkeyMenu.addMigration(macroPath("Tools/" .. name), HotkeyMenu.path(target))
end

HotkeyMenu.addMigration(HotkeyMenu.path("Utility/Split Join/Smart Break"), HotkeyMenu.path("Utility/Smart/Smart Break"))
HotkeyMenu.addMigration(HotkeyMenu.path("Utility/Punctuation/Stutter Manager"), HotkeyMenu.path("Utility/Punctuation/Normalize Stutter"))

HotkeyMenu.addMigration(HotkeyMenu.path("Utility/Smart/Frame Effect"), HotkeyMenu.path("Utility/Smart/Current Frame to Effect"))
HotkeyMenu.addMigration(HotkeyMenu.path("Utility/Timing/Shift First"), HotkeyMenu.path("Utility/Timing/Align to First Start"))

HotkeyMenu.addMigration(": Kite Hotkeys :/Chrono Suite/Utility/Split Join/Join Lines", ": Kite Hotkeys :/Chrono Suite/Joinator")
HotkeyMenu.addMigration("Chrono Suite/Utility/Split Join/Join Lines", ": Kite Hotkeys :/Chrono Suite/Joinator")
HotkeyMenu.addMigration(": Kite Hotkeys :/Chrono Suite/Join Lines", ": Kite Hotkeys :/Chrono Suite/Joinator")
HotkeyMenu.addMigration("Chrono Suite/Tools/Join Lines", ": Kite Hotkeys :/Chrono Suite/Joinator")
HotkeyMenu.addMigration(": Kite Hotkeys :/Chrono Suite/Remover Assistant", ": Kite Hotkeys :/Chrono Suite/Text and Tag Cleanup")
HotkeyMenu.addMigration("Chrono Suite/Tools/Remover Assistant", ": Kite Hotkeys :/Chrono Suite/Text and Tag Cleanup")
HotkeyMenu.addMigration(": Kite Hotkeys :/Chrono Suite/Utility/Tags/Actor Parser", ": Kite Hotkeys :/Chrono Suite/Utility/Tags/Extract Actors and Split")
HotkeyMenu.addMigration("Chrono Suite/Utility/Tags/Actor Parser", ": Kite Hotkeys :/Chrono Suite/Utility/Tags/Extract Actors and Split")
HotkeyMenu.addMigration(": Kite Hotkeys :/Chrono Suite/Utility/Tags/Swap Comment", ": Kite Hotkeys :/Chrono Suite/Utility/Tags/Swap Text and Comments")
HotkeyMenu.addMigration("Chrono Suite/Utility/Tags/Swap Comment", ": Kite Hotkeys :/Chrono Suite/Utility/Tags/Swap Text and Comments")
HotkeyMenu.addMigration(": Kite Hotkeys :/Chrono Suite/Utility/Tags/Remove Comments", ": Kite Hotkeys :/Chrono Suite/Utility/Tags/Remove Inline Comments")
HotkeyMenu.addMigration("Chrono Suite/Utility/Tags/Remove Comments", ": Kite Hotkeys :/Chrono Suite/Utility/Tags/Remove Inline Comments")
HotkeyMenu.addMigration(": Kite Hotkeys :/Chrono Suite/Utility/Timing/Time Picker", ": Kite Hotkeys :/Chrono Suite/Utility/Timing/Select Time Range")
HotkeyMenu.addMigration("Chrono Suite/Utility/Timing/Time Picker", ": Kite Hotkeys :/Chrono Suite/Utility/Timing/Select Time Range")
HotkeyMenu.addMigration(": Kite Hotkeys :/Chrono Suite/Utility/Timing/Sort by Length", ": Kite Hotkeys :/Chrono Suite/Utility/Timing/Sort by Text Length")
HotkeyMenu.addMigration("Chrono Suite/Utility/Timing/Sort by Length", ": Kite Hotkeys :/Chrono Suite/Utility/Timing/Sort by Text Length")
HotkeyMenu.addMigration(": Kite Hotkeys :/Chrono Suite/Utility/Smart/Start Frame to Effect", ": Kite Hotkeys :/Chrono Suite/Utility/Smart/Current Frame to Effect")
HotkeyMenu.addMigration("Chrono Suite/Utility/Smart/Start Frame to Effect", ": Kite Hotkeys :/Chrono Suite/Utility/Smart/Current Frame to Effect")

HotkeyMenu.migrate()

KiteUI.publishActions()

end
local registrations = {}
local registerMacro = aegisub.register_macro
local function loadScript()
    registrations = {}
    aegisub.register_macro = function(name, description, callback, validate, active)
        registrations[#registrations+1] = {name, description, callback, validate, active}
    end
    local ok, message = pcall(initializeScript)
    aegisub.register_macro = registerMacro
    local available, control = pcall(require, "l0.DependencyControl")
    if available and control.updater then control.updater:releaseLock() end
    return ok, message
end
local loaded, failure = loadScript()
if loaded then
    for _, action in ipairs(registrations) do registerMacro(unpack(action, 1, 5)) end
else
    registerMacro(script_name, script_description, function(subs, selection, active)
        if not loaded then
            local available, control = pcall(require, "l0.DependencyControl")
            if not available then error(control, 0) end
            local loader = require("l0.DependencyControl.ModuleLoader")
            for _, task in pairs(control.updater.tasks[control.Domain.ScriptType.Module]) do
                if not task.updated and not task.running then loader.removeDummyRef(task.record) end
            end
            loaded, failure = loadScript()
            if not loaded then error(failure, 0) end
        end
        local choices, actions = {}, {}
        for _, action in ipairs(registrations) do
            if not action[4] or action[4](subs, selection, active) then
                choices[#choices+1] = action[1]
                actions[action[1]] = action[3]
            end
        end
        if #choices == 0 then return selection, active end
        if #choices == 1 then return actions[choices[1]](subs, selection, active) end
        local button, values = aegisub.dialog.display({
            {class="dropdown", name="action", items=choices, value=choices[1], x=0,y=0,width=1,height=1}
        }, {"Run","Cancel"}, {ok="Run",close="Cancel"})
        if button == "Run" then return actions[values.action](subs, selection, active) end
        return selection, active
    end)
end
