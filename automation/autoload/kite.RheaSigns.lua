local function initializeScript()
package.preload["Yutils"] = package.preload["Yutils"] or function() return require("tstools.Yutils") end

script_name        = "Rhea Signs"
script_description = "Edit signs, masks, drawing paths and perspective planes"
script_author      = "Kiterow"
script_version     = "3.1.1"
script_namespace   = "kite.RheaSigns"
local rheaZeroEpsilon = 1e-9
local rheaDimensionEpsilon = 0.0001
local hotkeyMenuRoot = ": Kite Hotkeys :"
local hotkeyMenuScript = script_name
include("karaskel.lua")
local DependencyControl = require("l0.DependencyControl")
local depRec = DependencyControl{
    name = script_name, description = script_description, author = script_author,
    namespace = script_namespace, version = script_version,
    url = "https://github.com/Kiterowx/Kite-Aegisub-Scripts",
    feed        = "https://raw.githubusercontent.com/Kiterowx/Kite-Aegisub-Scripts/main/DependencyControl.json",
    {
        {"tstools.Yutils", version = "1.0.0", feed = "https://raw.githubusercontent.com/TypesettingTools/Yutils/master/DependencyControl.json"},
        { "l0.ASSFoundation", version = "0.5.0",
          url  = "https://github.com/TypesettingTools/ASSFoundation",
          feed = "https://raw.githubusercontent.com/TypesettingTools/ASSFoundation/master/DependencyControl.json" },
        { "l0.Functional",   version = "0.6.0",
          url  = "https://github.com/TypesettingTools/Functional",
          feed = "https://raw.githubusercontent.com/TypesettingTools/Functional/master/DependencyControl.json" },
        { "arch.Perspective", version = "1.2.1",
          url  = "https://github.com/TypesettingTools/arch1t3cht-Aegisub-Scripts",
          feed = "https://raw.githubusercontent.com/TypesettingTools/arch1t3cht-Aegisub-Scripts/main/DependencyControl.json" },
        { "a-mo.LineCollection", version = "1.3.0",
          url  = "https://github.com/TypesettingTools/Aegisub-Motion",
          feed = "https://raw.githubusercontent.com/TypesettingTools/Aegisub-Motion/DepCtrl/DependencyControl.json" },
        { "a-mo.Line", version = "1.5.3",
          url  = "https://github.com/TypesettingTools/Aegisub-Motion",
          feed = "https://raw.githubusercontent.com/TypesettingTools/Aegisub-Motion/DepCtrl/DependencyControl.json" },
        { "kite.Core", version = "2.1.2",
          url  = "https://github.com/Kiterowx/Kite-Aegisub-Scripts",
          feed = "https://raw.githubusercontent.com/Kiterowx/Kite-Aegisub-Scripts/main/DependencyControl.json" },
        { "kite.UI", version = "2.0.6",
          url  = "https://github.com/Kiterowx/Kite-Aegisub-Scripts",
          feed = "https://raw.githubusercontent.com/Kiterowx/Kite-Aegisub-Scripts/main/DependencyControl.json" },
        { "kite.PyBridge", version = "2.0.6",
          url  = "https://github.com/Kiterowx/Kite-Aegisub-Scripts",
          feed = "https://raw.githubusercontent.com/Kiterowx/Kite-Aegisub-Scripts/main/DependencyControl.json" },
        { "kite.EventOps", version = "1.4.3",
          url  = "https://github.com/Kiterowx/Kite-Aegisub-Scripts",
          feed = "https://raw.githubusercontent.com/Kiterowx/Kite-Aegisub-Scripts/main/DependencyControl.json" },
        { "kite.ShapeOptimizer", version = "2.0.3",
          url  = "https://github.com/Kiterowx/Kite-Aegisub-Scripts",
          feed = "https://raw.githubusercontent.com/Kiterowx/Kite-Aegisub-Scripts/main/DependencyControl.json" },
        { "kite.AssContext", version = "2.1.1", feed= "https://raw.githubusercontent.com/Kiterowx/Kite-Aegisub-Scripts/main/DependencyControl.json"},
        { "arch.Util", version = "0.1.0", feed= "https://raw.githubusercontent.com/TypesettingTools/arch1t3cht-Aegisub-Scripts/main/DependencyControl.json"},
        { "arch.Math", version = "0.1.10",
          url = "https://github.com/TypesettingTools/arch1t3cht-Aegisub-Scripts",
          feed = "https://raw.githubusercontent.com/TypesettingTools/arch1t3cht-Aegisub-Scripts/main/DependencyControl.json" },
        { "ZF.main", version = "2.3.0",
          url = "https://github.com/TypesettingTools/zeref-Aegisub-Scripts",
          feed = "https://raw.githubusercontent.com/TypesettingTools/zeref-Aegisub-Scripts/main/DependencyControl.json" },
    },
}
local Yutils, ASS, Functional, ArchPersp, LineCollection, AMLine, Core, KiteUI, PyBridge, EventOps, ShapeOptimizer, AssContext, ArchUtil, Arch, ZF = depRec:requireModules()
local LineOps = Core.LineOps
local AssDrawing = ShapeOptimizer.AssDrawing
local Color = AssContext.Color
local labels = {
    mask_err_name = "Enter a mask name without colons or line breaks.",
    mask_err_drawing = "The selection contains no valid ASS drawing.",
    sh_perimeter_sequence_hint = "Enter unit numbers separated by spaces or commas; they repeat in this order.",
    tool_style_tags = "Style to Tags",
    tool_zero_tags = "Remove Redundant Zero Tags",
    tool_zero_done = "Removed %d redundant zero tags from %d selected lines.",
    tool_zero_undo = "Rhea Signs: remove redundant zero tags",
    title_perspectiva = "PERSPECTIVE",
    title_signlayout = "SIGN",
    title_masks = "MASKS",
    title_colorbar = "COLORS",
    title_toolbox = "TOOLBOX",
    lbl_color = "Color:",
    lbl_action = "Action:",
    lbl_align = "Align:",
    lbl_mode = "Mode:",
    lbl_map = "Map:",
    lbl_org = "Origin:",
    lbl_quad = "Quad (%):",
    lbl_sign = "Sign:",
    lbl_type = "Typewriter:",
    lbl_rot = "Circle rotation:",
    lbl_radius = "Radius offset (px):",
    lbl_track = "Tracking (px):",
    lbl_vertical_gap = "Vertical gap (px):",
    lbl_mask = "Mask:",
    lbl_source = "Source:",
    btn_execute = "Execute",
    btn_mass_signs = "Signs Editor",
    btn_fastsigns = "Sign Builder",
    btn_config = "Config",
    btn_help = "Help",
    btn_save = "Save",
    btn_cancel = "Cancel",
    btn_continue = "Execute",
    btn_ok = "OK",
    err_no_selection = "No selection.",
    tool_fade_suite = "Frame Fades",
    tool_shuffle_line_text = "Text Shuffler",
    tool_err_shuffle_lines = "Select at least two dialogue lines.",
    tool_undo_shuffle_line_text = "Rhea Signs: shuffle line text",
    lbl_name = "Name",
    lbl_x = "Lock FSC X",
    lbl_y = "Lock FSC Y",
    lbl_inv = "Reverse",
    lbl_del = "Delete source",
    lbl_alpha = "Box alpha",
    lbl_text = "Text",
    lbl_box = "Box",
    lbl_glow = "Glow",
    lbl_fade = "Fade (ms)",
    lbl_pad_x = "Pad X (px)",
    lbl_pad_y = "Pad Y (px)",
    lbl_top = "Top (px)",
    lbl_gap = "Gap (px)",
    lbl_max_width = "Max width (%)",
    lbl_box_blur = "Box blur",
    lbl_glow_border = "Glow border",
    lbl_glow_blur = "Glow blur",
    lbl_text_blur = "Text blur",
    btn_apply = "Execute",
    op_typewriter = "Typewriter", op_vertical_drop = "Vertical drop", op_circle_text = "Circle text", op_curve_text = "Curve text",
    choice_frame = "Frame", choice_duration = "Duration", choice_normal = "Normal",
    choice_inverted = "Inverted", choice_vertical = "Vertical", choice_from_clip = "From clip",
    pk_copy_exact = "Copy exact (same plane)", pk_copy_static = "Copy static plane (keep \\pos)", pk_copy_move_plane = "Copy move plane (whole plane)",
    pk_copy_swap = "Copy with corner swap",
    pk_rotate = "Rotate current plane", pk_rotate_map = "Choose BCDA, CDAB or DABC to rotate, or BADC or DCBA to mirror.",
    pk_rotate_skipped = "Lines skipped (animated, mixed or invalid geometry): %d.",
    pk_mass_fsc = "Mass FSC (lock quad)", pk_scale_quad = "Scale quad (3D box)",
    pk_bake_extra = "Bake extradata", pk_restore_extra = "Restore extradata",
    pk_identity = "Identity reproject", map_abcd = "ABCD (exact copy)", map_badc = "BADC (horizontal mirror)",
    map_dcba = "DCBA (vertical mirror)", map_cdab = "CDAB (rotate 180)", map_bcda = "BCDA (rotate 90 CW)",
    map_dabc = "DABC (rotate 90 CCW)",
    map_ab_cd = "AB source + CD target", map_cd_ab = "CD source + AB target", map_ac_bd = "AC source + BD target",
    map_bd_ac = "BD source + AC target", org_keep = "Keep target org", org_center = "Quad center", org_min_fax = "Minimize fax",
    msg_layout_mismatch_layout = "LayoutResY (%s) does not match PlayResY (%s).",
    msg_layout_mismatch_play = "PlayResY (%s) does not match the video height (%s).",
    msg_layout_depth_scale = "Perspective will use depth scale %.4f. If the script or video resolution is wrong, the generated plane can appear outside the clip.",
    msg_layout_recommended = "Recommended: resample the script or set LayoutResY/PlayResY to match before applying.",
    msg_continue_anyway = "Continue anyway?",
    msg_need_two_copy_lines = "Select >=2 lines. Same Effect = group; empty Effect = one group; otherwise first line copies to all.",
    msg_no_vector_curve = "No vector clip found in selection for curve.",
    signs_editor_title = "== SIGNS EDITOR ==",
    signs_lerp = "Regenerate detected per-character numeric tags (frz, fsp, scale...)",
    signs_fit = "Fit replacement text to the original width and height",
    signs_fit_hint = "Rhea measures the text before perspective and keeps its position and clips.\nDrawings and lines with animated geometry keep their font size.",
    signs_plain_only = "Enter plain text only; use \\N for a line break. Braces and override tags are not allowed. No changes applied.",
    signs_fit_skipped = "%d lines could not be fitted reliably. Their text was edited; their font size was preserved.",
    signs_skip_vec = "Skip drawings",
    signs_auto_gbc = "Detect and regenerate color/alpha gradients",
    signs_use_cap = "Apply character limit",
    signs_no_editable = "No editable lines found in selection.",
    signs_original = "Original (reference only)",
    signs_modified = "Replacement text",
    signs_regen_gbc = "Regenerate detected color/alpha gradients",
    signs_info = "Unique texts: %d     Lines: %d     Lines with per-character patterns: %d",
    signs_skipped_vectors = " Skipped %d vectors.",
    signs_skipped_over_limit = " Skipped %d over limit.",
    signs_line_mismatch = "Line count mismatch: expected %d, got %d.\nNo changes applied.",
    fade_prompt = "Choose a fade operation:", fade_action_intro = "In", fade_action_outro = "Out",
    fade_action_cleanup = "Clean", fade_cancel = "Cancel", fade_err_selection = "Select at least one dialogue line.",
    fade_err_frame_read = "The current video frame could not be read.", fade_err_no_frame = "There is no active video frame.",
    fade_err_frame_ms = "The current frame could not be converted to milliseconds.", fade_err_frame_inside = "The current frame must be inside every selected line.",
    fade_err_line = "Line %d contains an invalid \\fad tag.", fade_err_cleanup_groups = "Select at least two timing groups.",
    fade_undo_intro = "Rhea Signs: fade in from current frame", fade_undo_outro = "Rhea Signs: fade out from current frame",
    fade_undo_cleanup = "Rhea Signs: continuous fade cleanup",
    title_shapes = "SHAPES", lbl_perimeter = "Perimeter:", lbl_intensity = "Intensity:", lbl_threshold = "Threshold:", lbl_bands = "Bands:",
    sh_action_unify = "Unify drawing pivots", sh_action_perimeter = "Place on perimeter", sh_action_optimizer = "Shape color optimizer",
    sh_perimeter_exterior = "Exterior contours only", sh_perimeter_holes = "Exterior contours and holes",
    sh_mode_auto = "Auto", sh_mode_similar = "Similar colors", sh_mode_gradient = "Full gradient",
    sh_intensity_balanced = "Balanced", sh_intensity_fidelity = "Fidelity", sh_intensity_aggressive = "Aggressive",
    sh_show_summary = "Show optimizer summary", sh_hint_action = "Repeat Inside and AddTexture open their own settings. Text to Shape uses the current line geometry.", sh_hint_perimeter_mode = "Used only when placing units on a perimeter.",
    sh_hint_optimizer_mode = "Color reduction strategy.", sh_hint_intensity = "Color optimizer error tolerance.", sh_hint_threshold = "Color optimizer threshold in OKLab. Use 0 for the intensity preset.", sh_hint_bands = "Maximum bands for full-gradient mode.",
    sh_apply = "Apply", sh_cancel = "Cancel", sh_no_reduction = "No safe reduction was found with these parameters.", sh_confirm_apply = "Apply direct replacement?",
    sh_undo_unify = "Rhea Signs: unify shape positions", sh_undo_perimeter = "Rhea Signs: place shapes on perimeter", sh_undo_optimizer = "Rhea Signs: shape color optimizer",
    sh_err_open_block = "The leading override block is not closed.", sh_err_initial_tags = "The drawing needs leading tags with \\pos and \\pN.",
    sh_err_static_drawing = "Only one static drawing and an optional final {\\p0} are supported.", sh_err_empty_drawing = "The line contains no drawing data.",
    sh_err_exact_pos = "Each line must have exactly one \\pos(x,y).", sh_err_path_command = "The drawing contains the unsupported command '%s'.",
    sh_err_path_data = "The drawing contains data that could not be parsed.", sh_err_coordinates = "The drawing has an invalid coordinate count.",
    sh_err_drawing_scale = "Drawing mode must be \\p1 or higher.", sh_err_positive_scale = "\\fscx and \\fscy must be greater than zero.",
    sh_err_style = "Line %d: style '%s' was not found.", sh_err_line = "Line %d: %s",
    sh_unify_err_selection = "Select at least two drawing lines.", sh_unify_err_tag = "\\%s is not supported because the compensation would not have one static pivot.",
    sh_unify_err_replace_pos = "The line's \\pos could not be replaced.",
    sh_perimeter_err_before_command = "Coordinates appear before the first drawing command.", sh_perimeter_err_move_pair = "Each %s command must contain exactly one coordinate pair.",
    sh_perimeter_err_line_start = "An l command appears before the initial m command.", sh_perimeter_err_line_pairs = "The l command requires coordinate pairs.",
    sh_perimeter_err_bezier_start = "A b command appears before the initial m command.", sh_perimeter_err_bezier_groups = "The b command requires groups of six coordinates.",
    sh_perimeter_err_spline = "Spline commands s/p/c must first be converted to lines or b Beziers.", sh_perimeter_err_no_contour = "No valid contour was found.",
    sh_perimeter_err_tag = "\\%s is not supported in input geometry.",
    sh_perimeter_err_alignment = "An effective \\an1..\\an9 could not be determined.", sh_perimeter_err_extent = "The drawing has no geometric extent.",
    sh_perimeter_err_closed = "The perimeter contour must be closed.", sh_perimeter_err_segments = "The perimeter contour has no segments.",
    sh_perimeter_err_zero_length = "The perimeter contour has zero length.", sh_perimeter_err_base_closed = "The base shape contains no usable closed contour.",
    sh_perimeter_err_visible = "The base shape contains no usable visible perimeter.", sh_perimeter_err_selection = "Select the base shape first, followed by at least one unit.",
    sh_perimeter_err_base_line = "Base line %d: %s", sh_perimeter_err_base_exterior = "Base line %d contains no usable exterior contour.",
    sh_perimeter_err_shared_pos = "All layers in a unit must share exactly the same \\pos.", sh_perimeter_err_no_units = "No units were detected after the base shape.",
    sh_perimeter_err_zero_width = "A unit has zero visible width.", sh_perimeter_err_empty_period = "The period cannot be empty.", sh_perimeter_err_invalid_unit = "The period contains an invalid unit.",
    sh_perimeter_custom = "Custom...", sh_perimeter_err_period_length = "Enter unit numbers from 1 to %d, separated by commas or spaces.", sh_perimeter_err_cycles = "The repetition count for contour %d is invalid.", sh_perimeter_err_tangent = "A tangent could not be calculated for contour %d.",
    sh_perimeter_err_advance = "Contour %d has too many repetitions: the advance between units is no longer positive.", sh_perimeter_err_closure = "Pattern closure does not match contour %d.",
    sh_perimeter_err_replace_pos = "A layer's \\pos could not be replaced.", sh_perimeter_err_rotation = "A layer's rotation could not be inserted.",
    sh_perimeter_err_template = "Template line %d: %s",
    sh_perimeter_detected = "Place on Perimeter     Units: %d", sh_perimeter_summary = "Exteriors: %d (%s px) | Holes: %d (%s px)", sh_perimeter_pattern = "Periodic pattern:",
    sh_perimeter_close_hint = "Each contour closes its period independently.", sh_perimeter_order_hint = "Order: units 1, 2, 3... by their first \\pos in the selection.", sh_perimeter_err_pattern = "Choose a valid periodic pattern.",
}
local function L(key)
    return labels[key] or key
end
local function sectionTitle(key)
    return "== " .. L(key) .. " =="
end
local defaultConfig = {
    mask_color = "#000000",
    ae_output = "Text file", matte_output = "Clip",
    repeat_distribution = "Ordered", repeat_axis = "Horizontal", repeat_fit = 4,
    fastsign_box_color = "#151515", fastsign_box_alpha = "80",
    fastsign_text_color = "#FFFFFF", fastsign_glow_color = "#000000",
    fastsign_glow_alpha = "20", fastsign_fade_ms = 250,
    fastsign_margin_h = 24, fastsign_margin_v = 16,
    fastsign_top_offset = 30, fastsign_horz_gap = 35,
    fastsign_max_width = 95, fastsign_box_blur = 1.5,
    fastsign_glow_border = 2.5, fastsign_glow_blur = 3,
    fastsign_text_blur = 0.2,
}
local configHandler
local Rhea = {
    Config = { defaults = {} },
    Foundation = {},
    Lines = {},
    Macros = {},
    Operations = {
        Perspective = {},
        Masks = {},
        Sign = {},
        Tools = {},
    },
}
local RheaConfig = Rhea.Config
local configLoaded = false
local currentConfig = Functional.table.union(defaultConfig)
function RheaConfig.load()
    if configLoaded then return true end
    if not configHandler then
        local section = {}
        local function addConfigValue(k, v)
            section[k] = { value = v, config = true, name = k, class = "edit" }
        end
        for k, v in pairs(defaultConfig) do addConfigValue(k, v) end
        for prefix, defaults in pairs(RheaConfig.defaults) do
            if prefix == "texture" then
                defaults = KiteUI.settings("kite.AddTexture", "2.2.2", {main = defaults}):values("main")
            end
            for key, value in pairs(defaults) do addConfigValue(RheaConfig.key(prefix, key), value) end
        end
        local settings = KiteUI.Settings.readJson("?user/config/kite.settings.json")
        local previous = settings and settings[script_namespace]
        for key, value in pairs(previous and previous.rhea or {}) do
            if not section[key] then addConfigValue(key, value) end
        end
        configHandler = KiteUI.dialogHandler({rhea = section}, script_namespace, script_version)
    end
    local ok, loaded, err = pcall(configHandler.read, configHandler)
    local loadError = configHandler.store and configHandler.store.loadError
    if not ok or loaded == false or loadError then
        KiteUI.message(tostring(loadError or err or loaded))
    end
    currentConfig = configHandler.configuration.rhea
    configLoaded = true
    return true
end
function RheaConfig.save()
    if configHandler then
        local ok, saved, err = pcall(configHandler.write, configHandler)
        if ok and saved then return true end
        KiteUI.message("Could not save settings.\n" .. tostring(err or saved or ""))
    end
    return false
end
local function showMsg(msg, buttons, opts, dialogOpts)
    opts = opts or {}
    return aegisub.dialog.display({{
        class = "label", label = tostring(msg),
        x = 0, y = 0, width = opts.width or 25, height = opts.height or 4,
    }}, buttons or {L("btn_ok")}, dialogOpts)
end
Rhea.trim             = Core.trim
Rhea.clamp            = Core.clamp
function Rhea.cloneLine(line)
    if line.parentCollection then return AMLine(line, line.parentCollection, {}) end
    return LineOps.cloneLine(line)
end
function Rhea.clearPlane(line)
    if line.extra and line.extra._aegi_perspective_ambient_plane then
        line.extra = Core.copy(line.extra)
        line.extra._aegi_perspective_ambient_plane = nil
    end
    if line.text:find("\\_persp",1,true) then line.text = LineOps.removeTagCalls(line.text,"_persp") end
end
Rhea.visibleText = LineOps.visibleText
function Rhea.visibleLines(t)
    local lines = LineOps.visibleLines(t)
    for i, line in ipairs(lines) do lines[i] = line ~= "" and line or " " end
    return #lines > 0 and lines or {" "}
end
function Rhea.isDialogue(l) return type(l) == "table" and (l.class == nil or l.class == "dialogue") end
function Rhea.htmlToAss(value)
    return Color.parseAss(value) or Color.normalizeStrict(value) or "&H000000&"
end
function Rhea.header(subs)
    local styles, meta = {}, {}
    for i = 1, #subs do
        local row = subs[i]
        if row.class == "dialogue" then break end
        if row.class == "style" then styles[row.name] = row
        elseif row.class == "info" then meta[row.key] = row.value end
    end
    local x,y = LineOps.scriptResolution(subs)
    meta.PlayResX,meta.PlayResY = x or meta.PlayResX,y or meta.PlayResY
    return {sub=subs, styles=styles, meta=meta}
end
function Rhea.formatNum(value, decimals)
    return Core.formatNumber(value, decimals or 4)
end
Rhea.injectFirst = LineOps.prependTag
function Rhea.isVectorLine(text)
    return LineOps.hasDrawing(text)
end
function Rhea.tokenize(text)
    local tokens = {}
    for _, section in ipairs(LineOps.scanSections(text)) do
        if section.type == "override" or section.type == "comment" then
            tokens[#tokens + 1] = {type = "tag", content = "{" .. section.text .. "}"}
        elseif section.type == "drawing" then
            tokens[#tokens + 1] = {type = "drawing", content = section.text}
        else
            for _, value in ipairs(LineOps.graphemes(section.text)) do
                local isBreak = value == "\\N" or value == "\\n" or value == "\\h"
                tokens[#tokens + 1] = {type = isBreak and "break" or "char", content = value}
            end
        end
    end
    return tokens
end
local RheaFoundation = setmetatable(Rhea.Foundation, { __index = Rhea })
function RheaFoundation.colorAlpha(value)
    value = tostring(value or "")
    return value:match("^#%x%x%x%x%x%x(%x%x)$") or value:match("^&[Hh](%x%x)%x%x%x%x%x%x&?$") or "00"
end
function RheaFoundation.retainDialog(dialog, values)
    for _, item in ipairs(dialog) do
        if item.name and values[item.name] ~= nil then
            if item.class == "edit" or item.class == "textbox" then item.text = values[item.name]
            else item.value = values[item.name] end
        end
    end
end
function Rhea.Lines.atomic(subs, callback)
    return LineOps.transaction(subs, "", function()
        LineOps.checkCancelled()
        local function pack(...) return {n = select("#", ...), ...} end
        local result = pack(callback())
        LineOps.checkCancelled()
        return unpack(result, 1, result.n)
    end)
end
function RheaFoundation.parseLine(textOrLine)
    if type(textOrLine) == "table" and textOrLine.class == ASS.LineContents then return textOrLine end
    return ASS:parse(AssContext.toLine(textOrLine, AMLine))
end

function RheaFoundation.firstClipTag(textOrLine)
    local ok, eff = pcall(function()
        local data = RheaFoundation.parseLine(textOrLine)
        return data:getEffectiveTags(-1, false, true, false).tags
    end)
    if not ok or not eff then return nil end
    return eff.clip_vect or eff.iclip_vect or eff.clip_rect or eff.iclip_rect
end
function RheaFoundation.clipCommandList(clip)
    if not clip then return {} end
    if clip.commands then return clip.commands end
    local out = {}
    for _, contour in ipairs(clip.contours or {}) do
        for _, cmd in ipairs(contour.commands or contour) do
            out[#out + 1] = cmd
        end
    end
    return out
end
function RheaFoundation.anchorPointFromAlign(an, x1, y1, x2, y2)
    an = tonumber(an) or 5
    local h = (an - 1) % 3
    local v = math.floor((an - 1) / 3)
    local x = h == 0 and x1 or (h == 1 and (x1 + x2) / 2 or x2)
    local y = v == 0 and y2 or (v == 1 and (y1 + y2) / 2 or y1)
    return x, y
end
function RheaFoundation.clipCommands(clip)
    if not clip then return nil end
    if clip.topLeft and clip.bottomRight then
        local tl, br = clip.topLeft, clip.bottomRight
        return {
            { type = "m", pts = { tl.x, tl.y } },
            { type = "l", pts = { br.x, tl.y, br.x, br.y, tl.x, br.y, tl.x, tl.y } },
        }
    end
    local out = {}
    for _, cmd in ipairs(RheaFoundation.clipCommandList(clip)) do
        local t = cmd.__tag and cmd.__tag.name
        if t == "m" or t == "l" or t == "n" then
            out[#out + 1] = { type = t == "n" and "m" or t, pts = { cmd.x, cmd.y } }
        elseif t == "b" then
            out[#out + 1] = { type = "b", pts = {
                cmd.x1 or cmd.p1 and cmd.p1.x, cmd.y1 or cmd.p1 and cmd.p1.y,
                cmd.x2 or cmd.p2 and cmd.p2.x, cmd.y2 or cmd.p2 and cmd.p2.y,
                cmd.x or cmd.p3 and cmd.p3.x, cmd.y or cmd.p3 and cmd.p3.y,
            } }
        end
    end
    return #out > 0 and out or nil
end

function RheaFoundation.textExtents(style, text)
    return aegisub.text_extents(style, tostring(text or ""))
end
function RheaFoundation.multilineTextExtents(style, text)
    local width, height = 0, 0
    for _, line in ipairs(Rhea.visibleLines(text)) do
        local w, h = RheaFoundation.textExtents(style, line)
        width = math.max(width, tonumber(w) or 0)
        height = height + math.max(tonumber(h) or 0, 0)
    end
    return width, height
end
function RheaConfig.key(prefix, key)
    return tostring(prefix or "rhea") .. "_" .. tostring(key)
end
function RheaConfig.read(prefix, defaults)
    local cfg = {}
    for key, value in pairs(defaults or {}) do
        local globalKey = RheaConfig.key(prefix, key)
        if currentConfig[globalKey] == nil then currentConfig[globalKey] = value end
        cfg[key] = currentConfig[globalKey]
    end
    return cfg
end
function RheaConfig.write(prefix, updates, defaults)
    local changed = false
    for key, value in pairs(updates) do
        local color = prefix == "dr" and key == "color_value"
        local field = color and "mask_color" or RheaConfig.key(prefix, key)
        if (color or defaults[key] ~= nil) and currentConfig[field] ~= value then
            currentConfig[field], changed = value, true
        end
    end
    if changed then RheaConfig.save() end
end
function RheaConfig.section(prefix, defaults)
    local section = {
        read = function() return RheaConfig.read(prefix, defaults) end,
        write = function(updates) return RheaConfig.write(prefix, updates, defaults) end,
        defaults = defaults,
    }
    RheaConfig.defaults[prefix] = defaults
    return section
end
function RheaFoundation.choose(value, items, defaultValue)
    for _, item in ipairs(items or {}) do
        if value == item then return value end
    end
    return defaultValue or items and items[1]
end
RheaConfig.options = {
    ae_output = {"Text file","Aegisub window"},
    matte_output = {"Clip","iClip","Shape"},
    repeat_distribution = {"Ordered","Random"},
    repeat_axis = {"Horizontal","Vertical"},
}
function RheaConfig.choice(key)
    return RheaFoundation.choose(currentConfig[key], RheaConfig.options[key], defaultConfig[key])
end
function RheaConfig.fitCount()
    return math.floor(RheaFoundation.configNumber(currentConfig.repeat_fit, defaultConfig.repeat_fit, 1, 10000))
end
function RheaFoundation.selectionEffectGroups(subs, sel)
    local groups, order = {}, {}
    for _, i in ipairs(sel or {}) do
        local line = subs[i]
        if Rhea.isDialogue(line) then
            local effect = Rhea.trim(tostring(line.effect or ""))
            local key = "effect:" .. effect
            local group = groups[key]
            if not group then
                group = { key = key, effect = effect, source = i, targets = {}, indices = { i } }
                groups[key] = group
                order[#order + 1] = group
            else
                group.targets[#group.targets + 1] = i
                group.indices[#group.indices + 1] = i
            end
        end
    end
    return order
end
RheaFoundation.selectionDialogueIndices = EventOps.dialogueIndices
function RheaFoundation.currentFrameMs()
    if not aegisub or type(aegisub.project_properties) ~= "function" or type(aegisub.ms_from_frame) ~= "function" then
        return nil, "fade_err_frame_read"
    end
    local okProperties, properties = pcall(aegisub.project_properties)
    if not okProperties then return nil, "fade_err_frame_read" end
    local frame = properties and tonumber(properties.video_position)
    if not frame or frame < 0 then return nil, "fade_err_no_frame" end
    local okMilliseconds, milliseconds = pcall(ArchUtil.exact_ms_from_frame, frame)
    milliseconds = tonumber(milliseconds)
    if not okMilliseconds or not milliseconds or milliseconds ~= milliseconds or math.abs(milliseconds) == math.huge then
        return nil, "fade_err_frame_ms"
    end
    return milliseconds
end
local ShapeCore = assert(ShapeOptimizer and ShapeOptimizer.geometry)
function RheaFoundation.selectionCopyGroups(subs, sel)
    local runGroups, skipped = {}, 0
    for _, group in ipairs(RheaFoundation.selectionEffectGroups(subs, sel)) do
        if #group.targets > 0 then
            runGroups[#runGroups + 1] = group
        else
            skipped = skipped + #group.indices
        end
    end
    if #runGroups == 0 then
        local indices = RheaFoundation.selectionDialogueIndices(subs, sel)
        if #indices >= 2 then
            local targets = {}
            for n = 2, #indices do targets[#targets + 1] = indices[n] end
            runGroups[1] = { key = "selection:first", effect = "", source = indices[1], targets = targets, indices = indices }
            skipped = 0
        end
    end
    return runGroups, skipped
end

function RheaFoundation.configNumber(value, defaultValue, minValue, maxValue)
    local n = Core.finiteNumber(value)
    if n == nil then n = Core.finiteNumber(defaultValue) or 0 end
    if minValue ~= nil and n < minValue then n = minValue end
    if maxValue ~= nil and n > maxValue then n = maxValue end
    return n
end
function RheaFoundation.sanitizeAlpha(a, defaultAlpha)
    local fallback = tostring(defaultAlpha or "80"):upper():match("^%x%x$") or "80"
    local value = tostring(a or ""):upper()
    return value:match("^%x%x$") or value:match("^&H(%x%x)&$") or fallback
end
RheaFoundation.atan2 = math.atan2
function RheaFoundation.bezierPoint(t, p0, p1, p2, p3)
    local u = 1 - t
    local tt = t * t
    local uu = u * u
    local uuu = uu * u
    local ttt = tt * t
    return {
        x = uuu * p0.x + 3 * uu * t * p1.x + 3 * u * tt * p2.x + ttt * p3.x,
        y = uuu * p0.y + 3 * uu * t * p1.y + 3 * u * tt * p2.y + ttt * p3.y,
    }
end
function RheaFoundation.bezierDerivative(t, p0, p1, p2, p3)
    local u = 1 - t
    local uu = u * u
    local tt = t * t
    return {
        x = 3 * uu * (p1.x - p0.x) + 6 * u * t * (p2.x - p1.x) + 3 * tt * (p3.x - p2.x),
        y = 3 * uu * (p1.y - p0.y) + 6 * u * t * (p2.y - p1.y) + 3 * tt * (p3.y - p2.y),
    }
end
function RheaFoundation.samplePath(cmds, segments, atan2fn)
    local pts = {}
    local cur = {x=0, y=0}
    local atan = atan2fn or RheaFoundation.atan2
    segments = math.max(1, math.floor(Core.finiteNumber(segments) or 30))
    for _, cmd in ipairs(cmds or {}) do
        LineOps.checkCancelled()
        if cmd.type == "m" and #cmd.pts >= 2 then
            cur = {x = cmd.pts[1], y = cmd.pts[2]}
            pts[#pts + 1] = {p = cur, dist = 0, angle = 0}
        elseif cmd.type == "l" then
            if #pts == 0 then pts[#pts + 1] = {p = cur, dist = 0, angle = 0} end
            for i=1, #cmd.pts - 1, 2 do
                local nx, ny = cmd.pts[i], cmd.pts[i+1]
                local dx, dy = nx - cur.x, ny - cur.y
                local dist = math.sqrt(dx*dx + dy*dy)
                if dist > 0 then
                    local ang = atan(dy, dx)
                    if pts[#pts].dist == 0 then pts[#pts].angle = ang end
                    pts[#pts + 1] = {p = {x = nx, y = ny}, dist = dist, angle = ang, linear = true}
                end
                cur = {x = nx, y = ny}
            end
        elseif cmd.type == "b" then
            if #pts == 0 then pts[#pts + 1] = {p = cur, dist = 0, angle = 0} end
            for i=1, #cmd.pts - 5, 6 do
                local p1 = {x = cmd.pts[i], y = cmd.pts[i+1]}
                local p2 = {x = cmd.pts[i+2], y = cmd.pts[i+3]}
                local p3 = {x = cmd.pts[i+4], y = cmd.pts[i+5]}
                if pts[#pts].dist == 0 then
                    local direction = RheaFoundation.bezierDerivative(0, cur, p1, p2, p3)
                    pts[#pts].angle = atan(direction.y, direction.x)
                end
                for j=1, segments do
                    LineOps.checkCancelled()
                    local t = j / segments
                    local pt = RheaFoundation.bezierPoint(t, cur, p1, p2, p3)
                    local dp = RheaFoundation.bezierDerivative(t, cur, p1, p2, p3)
                    local prev = pts[#pts] and pts[#pts].p or cur
                    pts[#pts + 1] = {
                        p = pt,
                        dist = math.sqrt((pt.x - prev.x)^2 + (pt.y - prev.y)^2),
                        angle = atan(dp.y, dp.x),
                    }
                end
                cur = p3
            end
        end
    end
    local totalDist = 0
    for i=2, #pts do
        totalDist = totalDist + pts[i].dist
        pts[i].accDist = totalDist
    end
    if #pts > 0 then pts[1].accDist = 0 end
    return pts, totalDist
end
function RheaFoundation.pointOnPath(sampled, targetDist)
    if #sampled == 0 then return nil end
    if targetDist <= 0 then return sampled[1] end
    if targetDist >= sampled[#sampled].accDist then return sampled[#sampled] end
    local lo, hi = 2, #sampled
    while lo < hi do
        local mid = math.floor((lo + hi) / 2)
        if sampled[mid].accDist < targetDist then lo = mid + 1 else hi = mid end
    end
    local p1, p2 = sampled[lo - 1], sampled[lo]
    local distance = p2.accDist - p1.accDist
    if distance <= 0 then return p2 end
    local ratio = (targetDist - p1.accDist) / distance
    local angleDelta = (p2.angle - p1.angle + math.pi) % (2 * math.pi) - math.pi
    return {p = {x = p1.p.x + (p2.p.x - p1.p.x) * ratio,
        y = p1.p.y + (p2.p.y - p1.p.y) * ratio}, angle = p2.linear and p2.angle or p1.angle + angleDelta * ratio}
end
RheaFoundation.applyInlineStyleTags = AssContext.applyInlineStyleTags
function Rhea.Lines.sortedEntries(map)
    local entries = {}
    for line, newLines in pairs(map or {}) do
        if newLines and newLines.class then newLines = { newLines } end
        if type(newLines) == "table" and #newLines > 0 then
            entries[#entries + 1] = { line = line, newLines = newLines }
        end
    end
    table.sort(entries, function(a, b) return a.line.number < b.line.number end)
    return entries
end
function RheaFoundation.writeCollectedLines(lines, changes, replace)
    local removed, result, offset = {}, {}, 0
    if not replace then lines:replaceLines() end
    for _, entry in ipairs(Rhea.Lines.sortedEntries(changes)) do
        local start = entry.line.number + offset
        if replace then
            removed[#removed+1] = entry.line
            offset = offset-1
        else
            start = start+1
        end
        for i, line in ipairs(entry.newLines) do
            local index = start+i-1
            Rhea.clearPlane(line)
            lines:addLine(line, nil, true, index)
            result[#result+1] = index
        end
        offset = offset+#entry.newLines
    end
    if replace then lines:deleteLines(removed, false) end
    lines:insertLines()
    return result
end
local RheaOps = Rhea.Operations
do
local Quad, transformPoints, tagsFromQuad = ArchPersp.Quad, ArchPersp.transformPoints, ArchPersp.tagsFromQuad
local DEFAULTS = {
    mode = "Copy w/ corner swap", map = "ABCD (exact copy)",
    orgm = "3 minimize fax",
    set_sx = false, sx = 100, set_sy = false, sy = 100, qscale = 100, remove_guide = true,
}
local MODE_ITEMS = {
    "Clip to Perspective",
    "Perspective to Clip",
    "Copy Exact (same plane)",
    "Copy Static Plane (keep \\pos)",
    "Copy Move Plane (whole plane)",
    "Copy w/ corner swap",
    "Rotate current plane",
    "Mass FSC (lock quad)",
    "Scale Quad (3D Box)",
    "Bake Extradata",
    "Restore Extradata",
    "Identity reproject",
}
local orgItems = {"1 keep dst org", "2 quad center", "3 minimize fax"}
local layoutScale = 1
local layoutScaleInfo = { scale = 1 }
local pkLayoutWarned = {}
local function computeLayoutScale(meta)
    meta = meta or {}
    local play_y = Core.finiteNumber(meta.PlayResY or meta.playresy or meta.res_y)
    local layoutY = Core.finiteNumber(meta.LayoutResY or meta.layoutresy)
    local source = layoutY and "LayoutResY" or "video height"
    if not layoutY and aegisub.video_size then
        local ok, _, video_y = pcall(aegisub.video_size)
        if ok then layoutY = Core.finiteNumber(video_y) end
    end
    local scale = AssContext.layoutScale(nil,{meta = meta},layoutY)
    layoutScaleInfo = {
        scale = scale,
        play_y = play_y,
        layout_y = layoutY,
        source = source,
    }
    return scale
end
local function perspectiveModeUsesLayoutScale(mode)
    return mode == "Scale Quad (3D Box)"
        or mode == "Rotate current plane"
        or mode == "Identity reproject"
        or mode == "Mass FSC (lock quad)"
        or (type(mode) == "string" and mode:match("^Copy") ~= nil)
end
local function layoutWarningKey()
    local filename = ""
    if aegisub.file_name then
        local ok, name = pcall(aegisub.file_name)
        if ok then filename = tostring(name or "") end
    end
    local info = layoutScaleInfo or {}
    return table.concat({
        filename,
        tostring(info.play_y or ""),
        tostring(info.layout_y or ""),
        tostring(info.source or ""),
    }, "|")
end
local function confirmLayoutScale()
    local info = layoutScaleInfo or {}
    local scale = tonumber(info.scale) or 1
    if math.abs(scale - 1) < rheaDimensionEpsilon then return true end
    local key = layoutWarningKey()
    if pkLayoutWarned[key] then return true end
    local detail
    if info.source == "LayoutResY" then
        detail = string.format(L("msg_layout_mismatch_layout"),
            tostring(info.layout_y or "?"), tostring(info.play_y or "?"))
    else
        detail = string.format(L("msg_layout_mismatch_play"),
            tostring(info.play_y or "?"), tostring(info.layout_y or "?"))
    end
    local msg = detail
        .. string.format("\n\n" .. L("msg_layout_depth_scale"), scale)
        .. "\n\n" .. L("msg_layout_recommended")
        .. "\n\n" .. L("msg_continue_anyway")
    local continue = L("btn_continue")
    local cancel = L("btn_cancel")
    local pressed = aegisub.dialog.display(
        {{class="label", label=msg, x=0, y=0, width=56, height=8}},
        {cancel, continue},
        {cancel=cancel, close=cancel, ok=continue}
    )
    if pressed ~= continue then return false end
    pkLayoutWarned[key] = true
    return true
end
local pkConfig = RheaConfig.section("pk", DEFAULTS)
local function dimTag(v)
    return {value=tonumber(v) or 0}
end
local function perspectiveMeta(meta)
    meta = meta or {}
    local out = {}
    for k, v in pairs(meta) do out[k] = v end
    local playX = tonumber(out.PlayResX or out.playresx or out.res_x)
    local playY = tonumber(out.PlayResY or out.playresy or out.res_y)
    if (not playX or playX <= 0 or not playY or playY <= 0) and aegisub.video_size then
        local ok, videoX, videoY = pcall(aegisub.video_size)
        if ok then
            playX = playX and playX > 0 and playX or tonumber(videoX)
            playY = playY and playY > 0 and playY or tonumber(videoY)
        end
    end
    out.PlayResX = playX and playX > 0 and playX or 0
    out.PlayResY = playY and playY > 0 and playY or 0
    if out.LayoutResY == nil then out.LayoutResY = out.layoutresy end
    return out
end
local projectionFields = {fr="angle",frz="angle",frx="angle_x",fry="angle_y",fax="shear_x",fay="shear_y",
    fscx="scale_x",fscy="scale_y",xshad="shadow_x",yshad="shadow_y",shad="shadow"}
local function buildTags(line,style,meta,calls)
    local context = {style=style,meta=meta}
    local x,y,err = AssContext.position(line,context)
    assert(x and y,err)
    local ox,oy = AssContext.origin(line,context)
    local tags = {
        align=dimTag(AssContext.alignment(line.text,style)),
        position={x=x,y=y},origin={x=ox,y=oy},
        scale_x=dimTag(style.scale_x or 100),scale_y=dimTag(style.scale_y or 100),
        angle=dimTag(style.angle),angle_x=dimTag(0),angle_y=dimTag(0),
        shear_x=dimTag(0),shear_y=dimTag(0),
        shadow_x=dimTag(style.shadow),shadow_y=dimTag(style.shadow)
    }
    for _,call in ipairs(calls or LineOps.tagCalls(line.text,projectionFields)) do
        local field = projectionFields[call.name]
        if field and call.top_level then
            local v = Core.finiteNumber(call.value)
            if field == "shadow" then
                local shadow = v and math.max(0,v) or tonumber(style.shadow) or 0
                tags.shadow_x.value,tags.shadow_y.value = shadow,shadow
            else
                tags[field].value = v or tonumber(style[field]) or 0
            end
        end
    end
    return tags
end
local function planeTransformTags(t)
    return string.format(
        "\\frx%.4f\\fry%.4f\\frz%.4f\\fax%.6f\\fay%.6f\\fscx%.4f\\fscy%.4f",
        t.angle_x.value,t.angle_y.value,t.angle.value,t.shear_x.value,t.shear_y.value,
        t.scale_x.value,t.scale_y.value)
end
local function serializeInto(line, t)
    local stripped = LineOps.removeTagCalls(line.text,
        {"fr","frx","fry","frz","fax","fay","fscx","fscy","pos","org"})
    local s = planeTransformTags(t) .. string.format("\\org(%.3f,%.3f)\\pos(%.3f,%.3f)",
        t.origin.x+t.dx, t.origin.y+t.dy, t.position.x, t.position.y)
    line.text = LineOps.prependTag(stripped, s):gsub("{}", "")
end
local function finite(n)
    return type(n) == "number" and Core.finiteNumber(n) ~= nil
end
local function validDim(n)
    return finite(n) and n > rheaDimensionEpsilon
end
local function validQuad(q)
    if type(q) ~= "table" or #q ~= 4 then return false end
    for i = 1, 4 do
        if type(q[i]) ~= "table" or not finite(q[i][1]) or not finite(q[i][2]) then return false end
    end
    local sign
    for i = 1,4 do
        local a,b,c = q[i],q[i%4+1],q[(i+1)%4+1]
        local cross = (b[1]-a[1])*(c[2]-b[2]) - (b[2]-a[2])*(c[1]-b[1])
        if not finite(cross) or math.abs(cross) <= rheaDimensionEpsilon^2 or sign and sign*cross < 0 then
            return false
        end
        sign = cross
    end
    return sign
end
RheaFoundation.quadWinding = validQuad
local function parsePlanePoints(raw)
    local points = {}
    raw = tostring(raw or ""):gsub("#7C", "|"):gsub("^e", "")
    for pair in (raw .. "|"):gmatch("(.-)|") do
        local x, y = pair:match("^%s*([^;]+);([^;]+)%s*$")
        x, y = Core.finiteNumber(x), Core.finiteNumber(y)
        if not x or not y then return nil end
        points[#points + 1] = {x, y}
    end
    return validQuad(points) and points or nil
end
local function parseBakedPlane(text)
    local values = LineOps.tagArguments(text, "_persp")
    if not values or #values ~= 8 then return nil end
    local points = {}
    for index = 1, #values, 2 do
        local x, y = Core.finiteNumber(values[index]), Core.finiteNumber(values[index + 1])
        if not x or not y then return nil end
        points[#points + 1] = {x, y}
    end
    return validQuad(points) and points or nil
end
local function planeExtraString(pts)
    if type(pts) ~= "table" or #pts < 4 then return nil end
    return string.format("%.3f;%.3f|%.3f;%.3f|%.3f;%.3f|%.3f;%.3f",
        pts[1][1], pts[1][2], pts[2][1], pts[2][2],
        pts[3][1], pts[3][2], pts[4][1], pts[4][2])
end
local function planeMarker(pts)
    if type(pts) ~= "table" or #pts < 4 then return nil end
    return string.format("{\\_persp(%.3f,%.3f,%.3f,%.3f,%.3f,%.3f,%.3f,%.3f)}",
        pts[1][1], pts[1][2], pts[2][1], pts[2][2],
        pts[3][1], pts[3][2], pts[4][1], pts[4][2])
end
local function setPlaneExtra(line, quad)
    local plane = planeExtraString(quad)
    if not plane then return false end
    line.extra = Core.copy(line.extra or {})
    line.extra["_aegi_perspective_ambient_plane"] = plane
    if line.text:find("\\_",1,true) then
        line.text = LineOps.mapTagCalls(line.text, "_persp", function()
            return planeMarker(quad):sub(2,-2)
        end)
    end
    return true
end
local function bakeExtradata(line)
    local pts = line.extra and parsePlanePoints(line.extra["_aegi_perspective_ambient_plane"])
    if not pts then return false end
    local text = planeMarker(pts) .. LineOps.removeTagCalls(line.text, "_persp")
    if text == line.text then return false end
    line.text = text
    return true
end
local function restoreExtradata(line)
    local pts = parseBakedPlane(line.text)
    if not pts then return false end
    line.text = LineOps.removeTagCalls(line.text, "_persp")
    return setPlaneExtra(line, pts)
end
local function tagsAreFinite(tags)
    local scalarTags = {"scale_x", "scale_y", "angle", "angle_x", "angle_y", "shear_x", "shear_y"}
    for _, name in ipairs(scalarTags) do
        if not finite(tags[name].value) then return false end
    end
    return tags.position and tags.origin
        and finite(tags.position.x) and finite(tags.position.y)
        and finite(tags.origin.x) and finite(tags.origin.y)
end
local function multilineShear(tags)
    return tags.multi and (math.abs(tags.shear_x.value) > .0001 or math.abs(tags.shear_y.value) > .0001)
end
local function applyTagsFromQuad(tags, quad, w, h, orgMode)
    if tags.multi and not tags.fitClip and (tags.shear_x.value~=0 or tags.shear_y.value~=0) then
        return false, "This text has line breaks and already uses \\fax or \\fay.\nRemove the shear or project each row with its own clip."
    end
    if not validQuad(quad) or not validDim(w) or not validDim(h) then
        return false
    end
    local ok = pcall(function()
        local Q = Quad{quad[1], quad[2], quad[3], quad[4]}
        orgMode = orgMode or 3
        tagsFromQuad(tags, Q, w, h, orgMode, layoutScale)
        if tags.fitClip and orgMode ~= 3 and multilineShear(tags) then
            tagsFromQuad(tags, Q, w, h, 3, layoutScale)
        end
        if tags.path then
            tags.position.x = tags.position.x - (tags.left + tags.shear_x.value*tags.top)*tags.scale_x.value/100
            tags.position.y = tags.position.y - (tags.top + tags.shear_y.value*tags.left)*tags.scale_y.value/100
        end
    end)
    if not ok then return false end
    if multilineShear(tags) then
        return false, "This clip still needs shear (\\fax) after Minimize fax.\nRhea can't apply it across line breaks (\\N).\nProject each row separately with its own clip."
    end
    return tagsAreFinite(tags)
end
local function shadowScale(meta)
    local scaled = tostring(meta.scaledborderandshadow or meta.ScaledBorderAndShadow):lower()
    return (scaled == "yes" or scaled == "1") and 1 or layoutScale
end
local function lineBreaks(raw,wrap)
    return (raw:gsub("\\N","\n"):gsub("\\n",wrap == 2 and "\n" or " "):gsub("\n[ \t]*$",""))
end
local rotateGeometry = {"fr","frx","fry","frz","fax","fay","fscx","fscy","pos","move","org"}
local geometryCalls = {"fr","frx","fry","frz","fax","fay","fsc","fscx","fscy","pos","move","org","an","a",
    "r","fs","fn","fsp","b","i","pbo","p","shad","xshad","yshad","q"}
local function prepareTagsForPerspective(line, style, meta, styles, guide)
    local text, body, drawing, head = line.text, {}, nil, 0
    for _, section in ipairs(LineOps.scanSections(text)) do
        if section.type == "drawing" and section.text:match("%S") then
            if drawing or #body > 0 then return nil end
            drawing = section
        elseif section.type == "text" then
            if drawing and section.text:match("%S") then return nil end
            body[#body+1] = section.text
        elseif not drawing and #body == 0 then
            head = section.finish
        end
    end
    local position, origin, weight, wrap = false, false, nil, tonumber(meta.wrapstyle or meta.WrapStyle or meta.wrap_style)
    local calls = LineOps.tagCalls(text,geometryCalls)
    for _, call in ipairs(calls) do
        local name = call.name
        if not call.top_level or name == "move" or name == "r" or name == "pbo" or name == "fsc" then return nil end
        if call.start > head and not (name == "p" and tonumber(call.value) == 0) then return nil end
        if name == "pos" then
            if position then return nil end
            position = true
        elseif name == "org" then
            if origin then return nil end
            origin = true
        elseif name == "b" then weight = tonumber(call.value)
        elseif name == "q" then wrap = tonumber(call.value) end
    end
    local tags = buildTags(line,style,meta,calls)
    if not guide and (not validDim(tags.scale_x.value) or not validDim(tags.scale_y.value)) then return nil end
    local factor = shadowScale(meta)
    tags.dx,tags.dy = tags.shadow_x.value*factor,tags.shadow_y.value*factor
    tags.origin.x,tags.origin.y = tags.origin.x-tags.dx,tags.origin.y-tags.dy
    local w,h = 0,0
    if drawing then
        if drawing.drawing > 30 or not AssDrawing.validatePath(drawing.text) then return nil end
        local x,y,r,b = Yutils.shape.bounding(drawing.text)
        local scale = 2^(drawing.drawing-1)
        tags.left,tags.top,tags.path = x/scale,y/scale,drawing
        w,h = (r-x)/scale,(b-y)/scale
    else
        local metrics = AssContext.applyInlineStyleTags(Core.copy(style),text:sub(1,head),styles,style,style)
        if weight then metrics.bold = weight == 1 or weight > 600 end
        metrics.scale_x,metrics.scale_y = 100,100
        tags.size,tags.spacing = metrics.fontsize,metrics.spacing or 0
        local raw = lineBreaks(table.concat(body),guide and 2 or wrap)
        tags.multi = raw:find("\n",1,true) ~= nil
        tags.fitClip = guide
        for part in (raw.."\n"):gmatch("(.-)\n") do
            local row = LineOps.trim(part):gsub("\\h"," ")
            local width,height = aegisub.text_extents(metrics,row == "" and " " or row)
            if row ~= "" then w = math.max(w,width) end
            h = h + height*(part == "" and .5 or 1)
        end
    end
    if not validDim(w) or not validDim(h) then return nil end
    return tags,w,h
end
local function quadFromTags(tags, w, h)
    local points
    if tags.path then
        local x,y = tags.left,tags.top
        points = {{x,y},{x+w,y},{x+w,y+h},{x,y+h}}
    end
    local ok, pts = pcall(transformPoints,tags,w,h,points,layoutScale)
    if not ok then return nil end
    local q = {}
    for i = 1,4 do q[i] = {pts[i][1],pts[i][2]} end
    return validQuad(q) and q or nil
end
local function safeBuildQuadFor(line, style, meta, styles)
    if not line or not style then return nil end
    local ok,t,w,h = pcall(prepareTagsForPerspective,line,style,meta,styles)
    if not ok or not t then return nil end
    return quadFromTags(t,w,h),t,w,h
end
local function getQuadCenter(q)
    local cx, cy = 0, 0
    for i=1,4 do cx=cx+q[i][1]; cy=cy+q[i][2] end
    return cx/4, cy/4
end
local function scaleQuad(q, scalePct)
    local cx, cy = getQuadCenter(q)
    local f = scalePct / 100
    local nq = {}
    for i=1,4 do
        nq[i] = {
            cx + (q[i][1] - cx) * f,
            cy + (q[i][2] - cy) * f
        }
    end
    return nq
end
local MAPPINGS = {
    {"ABCD (exact copy)",  {1,2,3,4}},
    {"BADC (h-mirror)",    {2,1,4,3}},
    {"DCBA (v-mirror)",    {4,3,2,1}},
    {"CDAB (rot 180)",     {3,4,1,2}},
    {"BCDA (rot 90 CW)",   {2,3,4,1}},
    {"DABC (rot 90 CCW)",  {4,1,2,3}},
    {"AB src + CD dst",    "AB_src_CD_dst"},
    {"CD src + AB dst",    "CD_src_AB_dst"},
    {"AC src + BD dst",    "AC_src_BD_dst"},
    {"BD src + AC dst",    "BD_src_AC_dst"},
}
local mapNames = Functional.list.map(MAPPINGS, function(v) return v[1] end)
local function findMapping(name)
    for _, v in ipairs(MAPPINGS) do
        if v[1] == name then return v[2] end
    end
    return {1,2,3,4}
end
local function remapQuad(srcQ, dstQ, m)
    if type(m) == "string" then
        if m == "AB_src_CD_dst" then return {srcQ[1], srcQ[2], dstQ[3], dstQ[4]}
        elseif m == "CD_src_AB_dst" then return {dstQ[1], dstQ[2], srcQ[3], srcQ[4]}
        elseif m == "AC_src_BD_dst" then return {srcQ[1], dstQ[2], srcQ[3], dstQ[4]}
        elseif m == "BD_src_AC_dst" then return {dstQ[1], srcQ[2], dstQ[3], srcQ[4]}
        end
    end
    return {srcQ[m[1]], srcQ[m[2]], srcQ[m[3]], srcQ[m[4]]}
end
local function copyTagValue(v)
    if type(v) ~= "table" then return v end
    local out = {}
    for k, value in pairs(v) do out[k] = value end
    return out
end
local perspectiveCopyTags = {"angle", "angle_x", "angle_y", "shear_x", "shear_y", "scale_x", "scale_y"}
local function copyPerspectiveState(dst, src)
    for _, key in ipairs(perspectiveCopyTags) do
        dst[key] = copyTagValue(src[key])
    end
end
local function applyCopiedPlane(line, tags, w, h)
    if not tagsAreFinite(tags) then return false end
    local q = quadFromTags(tags, w, h)
    if not q then return false end
    serializeInto(line, tags)
    setPlaneExtra(line, q)
    return true
end
local function rotateCurrentPlane(line, style, meta, styles, mapping, orgMode)
    local text = line.text

    local move = LineOps.tagArguments(text, "move")
    local fixedOrigin = LineOps.hasTag(text, "org")
    local sample = line
    if move then
        if #move ~= 4 and #move ~= 6 then return false end
        for _, value in ipairs(move) do
            if not Core.finiteNumber(value) then return false end
        end
        sample = Core.copy(line)
        sample.text = LineOps.replaceTagCall(text, "move", "\\pos(" .. move[1] .. "," .. move[2] .. ")")
    end
    local q, tags, w, h = safeBuildQuadFor(sample, style, meta, styles)
    if not q then return false end
    local target = remapQuad(q, q, mapping)
    local endQuad, alignment, plane, u, v
    if move then
        orgMode = 1
        if fixedOrigin then
            tags.position.x, tags.position.y = tonumber(move[3]), tonumber(move[4])
            local last = quadFromTags(tags, w, h)
            if not last then return false end
            endQuad = remapQuad(last, last, mapping)
        else
            alignment = 7 + (tags.align.value - 1) % 3
            plane = Quad(target)
            u,v = (alignment-7)/2-(tags.left or 0)/w,-(tags.top or 0)/h
            local pivot = plane:uv_to_xy({u,v})
            tags.origin.x, tags.origin.y = pivot[1], pivot[2]
            tags.align.value = alignment
        end
    elseif orgMode == 3 and tags.angle_x.value == 0 and tags.angle_y.value == 0 then
        orgMode = 2
    end
    if not applyTagsFromQuad(tags, target, w, h, orgMode) then return false end
    if plane and (tags.dx~=0 or tags.dy~=0) then
        for i=1,6 do
            local yoff = tags.dy*100/tags.scale_y.value
            local xoff = tags.dx*100/tags.scale_x.value-tags.shear_x.value*yoff
            local pivot = plane:uv_to_xy({u-xoff/w,v-yoff/h})
            tags.origin.x,tags.origin.y = pivot[1],pivot[2]
            if not applyTagsFromQuad(tags,target,w,h,1) then return false end
            if math.abs(tags.position.x-tags.dx-pivot[1])+math.abs(tags.position.y-tags.dy-pivot[2])<.001 then break end
            if i==6 then return false end
        end
    end
    local x, y = tags.position.x, tags.position.y
    local payload = planeTransformTags(tags)
    if not alignment then
        payload = payload .. string.format("\\org(%.3f,%.3f)", tags.origin.x+tags.dx, tags.origin.y+tags.dy)
    end
    if move then
        local ex, ey = x + (move[3] - move[1]), y + (move[4] - move[2])
        if endQuad then
            if not applyTagsFromQuad(tags, endQuad, w, h, 1) then return false end
            ex, ey = tags.position.x, tags.position.y
        end
        local times = #move == 6 and ("," .. move[5] .. "," .. move[6]) or ""
        payload = payload .. string.format("\\move(%.3f,%.3f,%.3f,%.3f%s)", x, y, ex, ey, times)
    else
        payload = payload .. string.format("\\pos(%.3f,%.3f)", x, y)
    end
    if alignment then
        text = LineOps.removeTagCalls(text, {"a","an"})
        payload = "\\an" .. alignment .. payload
    end
    text = LineOps.removeTagCalls(text, rotateGeometry)
    line.text = LineOps.prependTag(text, payload)
    setPlaneExtra(line, target)
    return true
end
local function applyQuad(line, tags, quad, w, h, orgMode)
    local ok, reason = applyTagsFromQuad(tags, quad, w, h, orgMode)
    if not ok then return false, reason end
    serializeInto(line, tags)
    setPlaneExtra(line, quad)
    return true
end
local function lockScale(line,t,quad,sx,sy)
    local kx = sx and t.scale_x.value/sx
    local ky = sy and t.scale_y.value/sy
    if not (kx or ky) or kx and not validDim(kx) or ky and not validDim(ky) then return false end
    if t.path then
        kx,ky = kx or 1,ky or 1
        local p = t.path
        local path = AssDrawing.mapCoordinates(p.text,function(x,y) return x*kx,y*ky end,5)
        line.text = line.text:sub(1,p.start-1)..path..line.text:sub(p.finish+1)
        t.shear_x.value = t.shear_x.value*kx/ky
        t.shear_y.value = t.shear_y.value*ky/kx
    else
        if kx and ky and math.abs(kx/ky-1) > .0001 then return false end
        kx,ky = kx or ky,ky or kx
        local size = t.size*kx
        if not validDim(size) or size < 1 then return false end
        local payload = string.format("\\fs%.5f",size)
        if t.spacing ~= 0 then payload = payload..string.format("\\fsp%.5f",t.spacing*kx) end
        line.text = LineOps.prependTag(LineOps.removeTagCalls(line.text,{"fs","fsp"}),payload)
    end
    t.scale_x.value,t.scale_y.value = t.scale_x.value/kx,t.scale_y.value/ky
    serializeInto(line,t)
    setPlaneExtra(line,quad)
    return true
end
local function buildStyles(subs)
    local meta, styles = karaskel.collect_head(subs, false)
    return meta or {}, styles or {}
end
local function perspectivePickStyle(styles, name)
    if type(styles) ~= "table" then return nil end
    local style = styles[name]
    if type(style) ~= "table" then style = styles.Default end
    if type(style) ~= "table" then return nil end
    return style
end
function RheaOps.Perspective.context(subs)
    local meta, styles = buildStyles(subs)
    layoutScale = computeLayoutScale(meta)
    return meta, styles
end
local function perspectiveFinish(label, changed, zeroMsg)
    if (tonumber(changed) or 0) <= 0 then
        if zeroMsg and zeroMsg ~= "" then showMsg(zeroMsg) end
        return false
    end
    aegisub.set_undo_point(label)
    return true
end
local function runCopyMode(subs, sel, styles, res, orgMode, meta)
    local isExact = res.mode == "Copy Exact (same plane)"
    local isStatic = res.mode == "Copy Static Plane (keep \\pos)"
    local isMovePlane = res.mode == "Copy Move Plane (whole plane)"
    if not sel or #sel < 2 then
        showMsg(L("msg_need_two_copy_lines"))
        return false
    end
    local mapping = findMapping(res.map)
    local pairsDone, groupsDone = 0, 0
    local run_groups, skipped = RheaFoundation.selectionCopyGroups(subs, sel)
    if #run_groups == 0 then
        showMsg(L("msg_need_two_copy_lines"))
        return false
    end
    for _, g in ipairs(run_groups) do
        local srcLine = subs[g.source]
        local srcStyle = perspectivePickStyle(styles, srcLine.style)
        local srcQ, srcT = safeBuildQuadFor(srcLine, srcStyle, meta, styles)
        if srcQ then
            groupsDone = groupsDone + 1
            for _, i in ipairs(g.targets) do
                LineOps.checkCancelled()
                local line = subs[i]
                local style = perspectivePickStyle(styles, line.style)
                local q, t, w, h = safeBuildQuadFor(line, style, meta, styles)
                local done
                if q and (isExact or isStatic or isMovePlane) then
                    copyPerspectiveState(t, srcT)
                    local dx,dy = 0,0
                    if isExact then
                        t.position = { x = srcT.position.x, y = srcT.position.y }
                    elseif isMovePlane then
                        dx,dy = t.position.x - srcT.position.x,t.position.y - srcT.position.y
                    end
                    t.origin = { x = srcT.origin.x + dx, y = srcT.origin.y + dy }
                    done = applyCopiedPlane(line, t, w, h)
                elseif q then
                    done = applyQuad(line, t, remapQuad(srcQ, q, mapping), w, h, orgMode)
                end
                if done then
                    subs[i] = line
                    pairsDone = pairsDone + 1
                else
                    skipped = skipped + 1
                end
            end
        else
            skipped = skipped + #g.targets
        end
    end
    local tag = isExact and "exact" or (isStatic and "static-plane" or (isMovePlane and "move-plane" or "copy"))
    return perspectiveFinish(
        string.format("Rhea Signs - Perspective: %s (%d groups, %d targets, %d skipped)",
            tag, groupsDone, pairsDone, skipped),
        pairsDone,
        string.format("Perspective Copy: 0 lines changed (%d groups, %d skipped).", groupsDone, skipped)
    )
end
local function perspectiveConfig(opts)
    local cfg = Functional.table.union(opts or {}, pkConfig.read(), DEFAULTS)
    cfg.mode = RheaFoundation.choose(cfg.mode, MODE_ITEMS, DEFAULTS.mode)
    cfg.map = RheaFoundation.choose(cfg.map, mapNames, DEFAULTS.map)
    cfg.orgm = RheaFoundation.choose(cfg.orgm, orgItems, DEFAULTS.orgm)
    for _, key in ipairs({"sx", "sy", "qscale"}) do
        cfg[key] = RheaFoundation.configNumber(cfg[key], DEFAULTS[key], rheaDimensionEpsilon)
    end
    return cfg
end
local function projectGuide(line, quad, meta, styles, cfg)
    local style = styles[line.style]
    if not style then error("Missing style "..line.style..".",0) end
    local tags,w,h = prepareTagsForPerspective(line,style,meta,styles,true)
    if not tags then error("Use one drawing or one text style with static geometry and a measurable size.",0) end
    local map = findMapping(cfg.map)
    if type(map) ~= "table" then
        error("Choose ABCD, a rotation or a mirror for a single clip.",0)
    end
    local mapped = remapQuad(quad,nil,map)
    line.text = LineOps.removeTagCalls(line.text, {"_persp"})
    if cfg.remove_guide then line.text = LineOps.stripClips(line.text) end
    if not tags.path then
        line.text = LineOps.prependTag(LineOps.removeTagCalls(line.text, {"q"}),"\\q2")
    end
    local ok, reason = applyQuad(line,tags,mapped,w,h,tonumber(cfg.orgm:sub(1,1)))
    if not ok then error(reason or "Cannot project this line onto the four corners.",0) end
end

local function clipFromPlane(line,meta,styles)
    RheaOps.Guide.checkStatic(line)
    local q = line.extra and parsePlanePoints(line.extra["_aegi_perspective_ambient_plane"])
    if not validQuad(q) then q = parseBakedPlane(line.text) end
    if not validQuad(q) then
        local style = styles[line.style]
        local drawing = Rhea.isVectorLine(line.text)
        local rotated = style and tonumber(style.angle) or 0
        local projected = drawing
        for _,tag in ipairs(LineOps.tagCalls(line.text,{"fr","frz","frx","fry","fax","fay"})) do
            if tag.top_level then
                local v = tonumber(tag.value) or 0
                if tag.name == "fr" or tag.name == "frz" then rotated = v
                elseif v ~= 0 then projected = true end
            end
        end
        if not projected and rotated == 0 or not drawing and not Rhea.visibleText(line.text):match("%S") then
            error("Select a line with a plane, rotation, shear or drawing.",0)
        end
        q = safeBuildQuadFor(line,style,meta,styles)
    end
    if not validQuad(q) then error("Cannot reconstruct a four-corner plane.",0) end
    local points = {}
    for i,p in ipairs(q) do
        points[i] = Core.formatNumber(p[1]) .. " " .. Core.formatNumber(p[2])
    end
    local name = LineOps.hasTag(line.text,"iclip",true) and "iclip" or "clip"
    local text = LineOps.removeTagCalls(line.text, {"_persp"})
    line.text = LineOps.prependTag(LineOps.stripClips(text),"\\"..name.."(m "..points[1].." l "..table.concat(points," ",2)..")")
    setPlaneExtra(line,q)
end

local function runGuides(subs, sel, cfg)
    local mask,reverse = cfg.autoMask, cfg.mode == "Perspective to Clip"
    local project = cfg.mode == "Clip to Perspective"
    local title = mask and (project and "Clip2Sign" or "AutoMask Simple") or cfg.mode
    local function prepare()
        local meta,styles
        if project or reverse then
            meta,styles = RheaOps.Perspective.context(subs)
            meta = perspectiveMeta(meta)
        end
        local rows, frame = {}, nil
        for _,index in ipairs(sel) do
            RheaOps.Guide.poll()
            local source = subs[index]
            if not source.comment then
                local line = mask and project and Core.copy(source) or source
                if reverse then clipFromPlane(line,meta,styles) end
                local guide
                if project or mask then
                    RheaOps.Guide.checkStatic(source)
                    guide = RheaOps.Guide.readClip(line.text,mask,project)
                    if project then projectGuide(line,guide,meta,styles,cfg) end
                end
                if mask then
                    frame = frame or RheaOps.Guide.frame(subs)
                    local drawings = RheaOps.Guide.paint(source,guide,frame)
                    local hasText = project or LineOps.analyzeText(source.text).plain ~= ""
                    if project then
                        line.layer = line.layer+1
                    else
                        local layer = hasText and math.max(0,source.layer-1) or source.layer
                        for _,drawing in ipairs(drawings) do
                            drawing.layer = layer
                            drawing.text = LineOps.prependTag(drawing.text,"\\b0\\fsp0\\blur1")
                        end
                        if hasText then
                            line = Core.copy(source)
                            line.layer = layer+1
                            line.text = LineOps.stripClips(source.text)
                        end
                    end
                    if hasText then drawings[#drawings+1] = line end
                    rows[#rows+1] = {index=index, line=source, lines=drawings, hasText=hasText}
                else
                    rows[#rows+1] = {index=index, line=line}
                end
            end
        end
        if #rows == 0 then error("Select an uncommented dialogue line.",0) end
        return RheaOps.Guide.commit(subs,rows,title,mask)
    end
    return RheaOps.Guide.attempt(prepare)
end
local function pkDispatch(subs, sel, opts)
    sel = ShapeCore.selectionIndices(subs, sel)
    if #sel == 0 then return false end
    if opts.mode == "AutoMask" then return runGuides(subs,sel,opts) end
    local res = perspectiveConfig(opts)
    if res.mode == "Clip to Perspective" or res.mode == "Perspective to Clip" then
        local ok, rows, active = runGuides(subs, sel, res)
        if ok then pkConfig.write(res) end
        return ok, rows, active
    end
    return Rhea.Lines.atomic(subs, function()
        local meta, styles = RheaOps.Perspective.context(subs)
        pkConfig.write(res)
        local orgMode = tonumber(res.orgm:sub(1,1)) or 3
        if res.mode ~= "Bake Extradata" and res.mode ~= "Restore Extradata" then
            local resolvedMeta = perspectiveMeta(meta)
            if resolvedMeta.PlayResX <= 0 or resolvedMeta.PlayResY <= 0 then
                showMsg("Perspective tools need a valid script resolution or loaded video dimensions.")
                return false
            end
            meta = resolvedMeta
        end
        if perspectiveModeUsesLayoutScale(res.mode) and not confirmLayoutScale() then
            return
        end
        if res.mode == "Bake Extradata" or res.mode == "Restore Extradata" then
            local bake = res.mode == "Bake Extradata"
            local convert = bake and bakeExtradata or restoreExtradata
            local done = 0
            for _, i in ipairs(sel) do
                LineOps.checkCancelled()
                local line = subs[i]
                if convert(line) then subs[i], done = line, done + 1 end
            end
            return perspectiveFinish("Rhea Signs - " .. res.mode, done,
                bake and "No stored perspective plane to bake or update." or "No baked perspective marker found.")
        end
        if res.mode == "Rotate current plane" then
            local rotations = {BCDA=true, CDAB=true, DABC=true, BADC=true, DCBA=true}
            if not rotations[res.map:sub(1, 4)] then
                showMsg(L("pk_rotate_map"))
                return false
            end
            local mapping = findMapping(res.map)
            local changed = 0
            for _, i in ipairs(sel) do
                LineOps.checkCancelled()
                local line = subs[i]
                local style = perspectivePickStyle(styles, line.style)
                if rotateCurrentPlane(line, style, meta, styles, mapping, orgMode) then
                    subs[i] = line
                    changed = changed + 1
                end
            end
            if changed < #sel then showMsg(string.format(L("pk_rotate_skipped"), #sel - changed)) end
            return perspectiveFinish("Rhea Signs - " .. L("pk_rotate"), changed)
        end
        local mass, scale = res.mode == "Mass FSC (lock quad)", res.mode == "Scale Quad (3D Box)"
        if mass and not (res.set_sx or res.set_sy) then
            showMsg("Choose X or Y for Mass FSC. To lock both on text, keep the original scale ratio.")
            return false
        end
        if mass or scale or res.mode == "Identity reproject" then
            local changed = 0
            for _, i in ipairs(sel) do
                LineOps.checkCancelled()
                local line = subs[i]
                local style = perspectivePickStyle(styles, line.style)
                local q, t, w, h = safeBuildQuadFor(line, style, meta, styles)
                if q then
                    local applied
                    if mass then
                        applied = lockScale(line,t,q,res.set_sx and res.sx,res.set_sy and res.sy)
                    else
                        applied = applyQuad(line, t, scale and scaleQuad(q, res.qscale) or q, w, h, orgMode)
                    end
                    if applied then subs[i], changed = line, changed + 1 end
                end
            end
            if changed<#sel then
                local reason = mass and "Use one axis or proportional X and Y scales on text." or "Use one static text style or a single drawing."
                showMsg(string.format("Skipped %d of %d lines. %s",#sel-changed,#sel,reason))
                if changed==0 then return false end
            end
            return perspectiveFinish("Rhea Signs - " .. res.mode, changed)
        end
        if res.mode and res.mode:match("^Copy") then
            return runCopyMode(subs, sel, styles, res, orgMode, meta)
        end
    end)
end
do
local TextShape = {}
RheaOps.TextShape = TextShape
local geometry = {"a","an","pos","org","move","fr","frx","fry","frz","fax","fay","fsc","fscx","fscy",
    "fn","fs","fsp","fe","b","i","u","s","p","pbo","r","k","kf","ko","kt","_persp"}

local function glyphs(style, text, align, cache, limit)
    local key = table.concat({style.fontname, style.fontsize, style.spacing, tostring(style.bold), tostring(style.italic),
        tostring(style.underline), tostring(style.strikeout)}, "\0")
    if key ~= cache.key then
        cache.font = Yutils.decode.create_font(style.fontname, style.bold, style.italic, style.underline,
            style.strikeout, style.fontsize, 1, 1, style.spacing)
        cache.key,cache.runs = key,{}
    end
    local font, parts, width, height = cache.font, {}, 0, 0
    for row in (text.."\n"):gmatch("(.-)\n") do
        local blank,breakable = row == "",limit and row:find("%S%s+%S")
        row = LineOps.trim(row):gsub("\\h"," ")
        local run = cache.runs[row]
        if not run then
            run = font.text_extents(row ~= "" and row or " ")
            run.path = font.text_to_shape(row):gsub(" c","")
            cache.runs[row] = run
        end
        if breakable and run.width > limit then
            error("This line may wrap automatically. Set explicit breaks with \\N or disable wrapping with \\q2.",0)
        end
        if row == "" then
            height = height+run.height*(blank and 0.5 or 1)
        else
            parts[#parts+1] = {path=run.path,w=run.width,y=height}
            width,height = math.max(width,run.width),height+run.height
        end
    end
    for _,run in ipairs(parts) do run.x = (width-run.w)*((align-1)%3)/2 end
    return parts,width,height
end

local function projectPaths(tags, width, height, paths, scale)
    local quad = transformPoints(tags,width,height,nil,scale)
    if not validQuad(quad) then error("The outline has no usable projection.",0) end
    local fax,fay = tags.shear_x.value,tags.shear_y.value
    local inv = 1/(1-fax*fay)
    local bx,cx,dx,by,cy,dy = Quad(quad):unwrap_rel()
    local det = (bx-cx)*(dy-cy)-(by-cy)*(dx-cx)
    local g,h = (dx*cy-dy*cx)/det,(cx*by-cy*bx)/det
    local function project(x,y)
        local u,v = x/width,y/height
        local w = 1+(g-1)*u+(h-1)*v
        if w <= rheaZeroEpsilon then error("Part of the outline falls behind the camera.",0) end
        return quad[1][1]+(g*bx*u+h*dx*v)/w,quad[1][2]+(g*by*u+h*dy*v)/w
    end
    local output = {}
    for _,run in ipairs(paths) do
        if run.path ~= "" then
            local dx,dy = (run.x-fax*run.y)*inv,(run.y-fay*run.x)*inv
            output[#output+1] = AssDrawing.mapCoordinates(run.path,function(x,y)
                return project(x+dx,y+dy)
            end,2)
        end
    end
    if #output == 0 then error("The line has no visible outline.",0) end
    return table.concat(output," ")
end

function TextShape.crop(path,clip)
    local shape,scale = TextShape.clipPath(clip.value,true)
    if scale ~= 1 then
        local q = 2^(scale-1)
        shape = AssDrawing.mapCoordinates(shape,function(x,y) return x/q,y/q end,3)
    end
    return ZF.clipper(path,shape,true):clipper(clip.name == "iclip" and "difference" or "intersection","non_zero")
end

function TextShape.context(subs)
    local meta,styles = RheaOps.Perspective.context(subs)
    return {meta=meta,styles=styles,scale=layoutScale,shadowScale=shadowScale(meta)}
end

local function projection(line,style,cache)
    local tags = buildTags(line,style,cache.meta)
    if tags.angle.value ~= 0 or tags.angle_x.value ~= 0 or tags.angle_y.value ~= 0 then
        for _,call in ipairs(LineOps.tagCalls(line.text,{"shad","xshad","yshad"})) do
            if not call.top_level then error("Split animated shadows on rotated lines before converting them.",0) end
        end
        tags.origin.x = tags.origin.x-tags.shadow_x.value*cache.shadowScale
        tags.origin.y = tags.origin.y-tags.shadow_y.value*cache.shadowScale
    end
    return tags
end

local function projectDrawing(tags,path,drawing,scale)
    local bounds = ZF.shape(path)
    local q = 2^(drawing-1)
    tags.scale_x,tags.scale_y = dimTag(tags.scale_x.value/q),dimTag(tags.scale_y.value/q)
    return projectPaths(tags,bounds.w,bounds.h,{{path=path,x=0,y=0}},scale)
end

function TextShape.pasted(path,drawing,head,cache)
    for _,call in ipairs(LineOps.tagCalls(head,geometry)) do
        if not call.top_level or call.name == "move" or call.name == "pbo" then
            error("Paste static drawings without movement or baseline shifts.",0)
        end
    end
    local line = {style="Default",text=head..path}
    if not LineOps.hasTag(head,"pos") then line.text = LineOps.prependTag(line.text,"\\pos(0,0)") end
    return projectDrawing(projection(line,{align=7},cache),path,drawing,cache.scale)
end

function TextShape.outline(line,cache,tolerance)
    local style = cache.styles[line.style]
    if not style then return nil,"Missing style "..line.style.."." end
    local text, blocks, content, drawing = line.text, {}, {}
    for _,section in ipairs(LineOps.scanSections(text)) do
        if section.type == "override" then
            if #content>0 and not (drawing and section.text:match("^%s*\\p0%s*$")) and
                (not tolerance or LineOps.hasTag("{"..section.text.."}",geometry)) then
                return nil,"Split lines with inline style changes before converting them."
            end
            if #content==0 then blocks[#blocks+1] = section.text end
        elseif section.type == "drawing" or section.type == "text" and section.text:match("%S") then
            if section.type == "drawing" then
                if not tolerance or #content>0 then return nil,"Select text with one style per line." end
                drawing = section.drawing
            elseif drawing then return nil,"Separate text and drawing runs first." end
            content[#content+1] = section.text
        end
    end
    local head = "{"..table.concat(blocks).."}"
    if #content == 0 then return nil,"Select a line with visible text." end
    if LineOps.hasTag(head,{"move","k","kf","ko","kt","r","pbo"}) then
        return nil,"Remove movement, karaoke, style resets and baseline shifts before converting the line."
    end
    local weight
    for _,call in ipairs(LineOps.tagCalls(head,geometry)) do
        if not call.top_level then return nil,"Split animated geometry into static lines first." end
        if call.name == "b" then weight = tonumber(call.value) end
    end
    local tags = projection(line,style,cache)
    local path
    if drawing then
        if not AssDrawing.validatePath(content[1]) or content[1]:find("[nspc]") or drawing>30 then
            return nil,"Use a target drawing with m, l or b commands."
        end
        path = projectDrawing(tags,content[1],drawing,cache.scale)
    else
        local metrics = AssContext.applyInlineStyleTags(Core.copy(style),head,cache.styles,style,style)
        if weight then metrics.bold = weight == 1 or weight > 600 end
        local wrap = LineOps.tagNumber(head,"q",tonumber(cache.meta.wrapstyle))
        local limit = tonumber(cache.meta.res_x or cache.meta.playresx)
        if wrap ~= 2 and limit and tags.scale_x.value > 0 then
            local left = line.margin_l ~= 0 and line.margin_l or style.margin_l or 0
            local right = line.margin_r ~= 0 and line.margin_r or style.margin_r or 0
            limit = (limit-left-right)*100/tags.scale_x.value
        else
            limit = nil
        end
        local paths,w,h = glyphs(metrics,lineBreaks(table.concat(content),wrap),tags.align.value,cache,limit)
        path = projectPaths(tags,w,h,paths,cache.scale)
    end
    if tolerance then
        local clips = LineOps.tagCalls(text,{"clip","iclip"})
        if #clips > 1 or clips[1] and not clips[1].top_level then error("Use one static clip on the target.",0) end
        local cut = clips[1] and TextShape.crop(path,clips[1]) or ZF.clipper(path):simplify()
        return LineOps.trim(cut:build("line",tolerance)),nil,head
    end
    local prefix = LineOps.removeTagCalls(head,geometry):gsub("[{}]","")
    local angle = style.angle ~= 0 and "\\frz0" or ""
    return path,nil,"{\\an7\\pos(0,0)\\fscx100\\fscy100"..angle..prefix.."\\p1}"
end

function TextShape.main(subs,sel)
    local ok,result = RheaOps.Guide.attempt(function()
        local rows = LineOps.selectedLines(subs,sel,function(line) return line.class=="dialogue" and not line.comment end)
        if #rows==0 then error("Select at least one uncommented text line.",0) end
        local cache = TextShape.context(subs)
        for _,row in ipairs(rows) do
            RheaOps.Guide.poll()
            local path,err,head = TextShape.outline(row.line,cache)
            if not path then error(err,0) end
            local shape = Core.copy(row.line)
            shape.text = head..path
            Rhea.clearPlane(shape)
            row.lines = {shape}
        end
        return RheaOps.Guide.commit(subs,rows,"Text to Shape")
    end)
    return result or sel,ok
end
end
RheaOps.Perspective.run = pkDispatch
RheaOps.Perspective.loadConfig = perspectiveConfig
RheaOps.Perspective.modes = MODE_ITEMS
RheaOps.Perspective.mapNames = mapNames
RheaOps.Perspective.orgModes = orgItems
end
do
local Guide = {}
RheaOps.Guide = Guide
local copy = Core.copy
local abs, min, max, floor, sqrt = math.abs, math.min, math.max, math.floor, math.sqrt
local fmt = string.format

local function check(ok, message)
    if not ok then error({message or "The PNG is damaged or incomplete."}, 0) end
    return ok
end

local function poll()
    if aegisub.progress.is_cancelled() then error(false, 0) end
end

local function progress(percent)
    poll()
    aegisub.progress.set(percent)
end

local function checkStatic(line)
    local effect = line.effect:lower()
    check(not (effect:match("^banner") or effect:match("^scroll") or
        LineOps.hasTag(line.text, {"move","t","fade","fad","k","kf","ko","kt"})),
        "Use a static line without moves, fades, transforms or karaoke.")
end

Guide.checkStatic = checkStatic
Guide.poll = poll

function Guide.attempt(prepare)
    local ok, selected, active = pcall(prepare)
    if ok then return selected ~= nil,selected,active end
    if selected and not aegisub.progress.is_cancelled() then
        local reason = type(selected) == "table" and selected[1] or tostring(selected)
        showMsg(reason)
    end
    return false
end

function Guide.commit(subs, rows, title, focusText)
    poll()
    return LineOps.transaction(subs,script_name.." - "..title,function()
        local groups,selected = {},{}
        for i, row in ipairs(rows) do
            if row.lines then
                row.line.comment = true
                groups[i] = {index=row.index+1,lines=row.lines}
            end
            subs[row.index] = row.line
            selected[i] = row.index
        end
        if #groups > 0 then
            local inserted = LineOps.insertLines(subs,groups)
            if focusText then
                selected = {}
                local offset = 0
                for i,group in ipairs(groups) do
                    local last = offset+#group.lines
                    local first = rows[i].hasText and last or offset+1
                    for j = first,last do selected[#selected+1] = inserted[j] end
                    offset = last
                end
            else
                selected = inserted
            end
        end
        poll()
        return selected,selected[1]
    end)
end

local square = {{0,0}, {1,0}, {1,1}, {0,1}}

local function corners(inner)
    local invalid = "Use a rectangle or a convex quadrilateral with straight edges."
    local xy = {}
    local scale, drawing = inner:match("^%s*(%d+)%s*,%s*(m.*)")
    if not drawing then drawing = inner:match("^%s*(m.*)") end
    if drawing then
        scale = tonumber(scale or "1")
        check(scale >= 1 and scale <= 30, invalid)
        check(drawing:match("^m%s"), invalid)
        local line = false
        for token in drawing:sub(2):gmatch("%S+") do
            if token == "l" then
                check(#xy >= 2 and #xy % 2 == 0 and not line, invalid)
                line = true
            else
                check(#xy < 10 and (#xy ~= 2 or line) and token:match("^%-?%d+%.?%d*$"), invalid)
                xy[#xy+1] = check(Core.finiteNumber(token),invalid) / 2^(scale-1)
                line = false
            end
        end
        check(not line and (#xy == 8 or (#xy == 10 and xy[9] == xy[1] and xy[10] == xy[2])), invalid)
    else
        for token in (inner..","):gmatch("([^,]*),") do
            xy[#xy+1] = check(Core.finiteNumber(token), invalid)
        end
        check(#xy == 4, invalid)
        xy = {xy[1],xy[2],xy[3],xy[2],xy[3],xy[4],xy[1],xy[4]}
    end
    local q = {}
    for i = 1, 8, 2 do q[#q+1] = {xy[i], xy[i+1]} end
    local sign = check(RheaFoundation.quadWinding(q),invalid)
    if sign < 0 then q[2],q[4] = q[4],q[2] end
    local best, start = -math.huge
    for i = 1, 4 do
        local a,b,c = q[i],q[i%4+1],q[(i+1)%4+1]
        local dx,dy = b[1]-a[1],b[2]-a[2]
        local ex,ey = c[1]-b[1],c[2]-b[2]
        local score = dx/sqrt(dx*dx+dy*dy) + ey/sqrt(ex*ex+ey*ey)
        if score > best then best,start = score,i end
    end
    return {q[start], q[start%4+1], q[(start+1)%4+1], q[(start+2)%4+1]}
end

function Guide.readClip(text,mask,project)
    local clips = LineOps.tagCalls(text, {"clip","iclip"})
    local clip = clips[1]
    local inner = #clips == 1 and (not mask or clip.name == "clip") and clip.top_level and clip.value:match("^%s*%((.*)%)%s*$")
    if mask and not project then
        check(inner,"Draw one regular clip for AutoMask Simple.")
        local scale,path = inner:match("^%s*(%d+)%s*,%s*(m.*)")
        path = path or inner:match("^%s*(m.*)")
        if path then
            local ok,quad = pcall(corners,inner)
            if ok then return quad end
            scale = tonumber(scale or "1")
            check(scale >= 1 and scale <= 30 and #path <= 32768 and not path:find("[nspc]") and AssDrawing.validatePath(path),
                "Use closed contours made of straight lines or cubic Bezier curves.")
            return {drawing=path,scale=scale,clip="\\clip("..inner..")"}
        end
    end
    return corners(check(inner, "Draw one rectangular or four-corner clip."))
end

local function region(guide,f)
    local edges,perimeter = {},0
    local x1,y1,x2,y2 = f.w,f.h,0,0
    local factor = 2^(guide.scale-1)
    local function connect(a,b)
        local dx,dy = b.x-a.x,b.y-a.y
        local len = sqrt(dx*dx+dy*dy)
        if len == 0 then return end
        check(#edges < 1024,"Simplify the clip before sampling it.")
        perimeter = perimeter+len
        edges[#edges+1] = {x=a.x,y=a.y,dx=dx,dy=dy,nx=-dy/len,ny=dx/len,len=len,stop=perimeter}
        x1,y1,x2,y2 = min(x1,a.x),min(y1,a.y),max(x2,a.x),max(y2,a.y)
    end
    local start,last,first
    local function close()
        if first then
            connect(last,first)
            check(#edges-start >= 3,"Each contour needs at least three edges.")
        end
    end
    for cmd,args in guide.drawing:gmatch("([mlb])([^mlb]+)") do
        poll()
        local controls = {}
        for a,b in args:gmatch("(%S+)%s+(%S+)") do
            local pt = {x=tonumber(a)*f.sx/factor,y=tonumber(b)*f.sy/factor}
            if cmd == "m" then
                close()
                start,first,last = #edges,pt,pt
            elseif cmd == "l" then
                connect(last,pt)
                last = pt
            else
                controls[#controls+1] = pt
                if #controls == 3 then
                    local p0,p1,p2 = last,controls[1],controls[2]
                    local ax,ay = p0.x-2*p1.x+p2.x,p0.y-2*p1.y+p2.y
                    local bx,by = p1.x-2*p2.x+pt.x,p1.y-2*p2.y+pt.y
                    local steps = max(3,math.ceil(sqrt(1.5*sqrt(max(ax*ax+ay*ay,bx*bx+by*by)))))
                    check(steps <= 1024-#edges,"Simplify the clip before sampling it.")
                    for j = 1,steps do
                        local p = RheaFoundation.bezierPoint(j/steps,p0,p1,p2,pt)
                        connect(last,p)
                        last = p
                    end
                    controls = {}
                end
            end
        end
    end
    close()
    check(x1 >= 0 and y1 >= 0 and x2 <= f.w and y2 <= f.h and x2>x1 and y2>y1,"Keep the clip inside the video frame.")
    local q = {{x1,y1},{x2,y1},{x2,y2},{x1,y2},outline=guide}
    guide.edges,guide.length = edges,perimeter
    if #edges >= 64 then
        local bins, step = {}, (y2-y1)/16
        for i = 1,16 do bins[i] = {} end
        for _,e in ipairs(edges) do
            local a,b = e.y,e.y+e.dy
            local low = 1+floor((min(a,b)-3-y1)/step)
            local high = 1+floor((max(a,b)+3-y1)/step)
            for i = max(1,low),min(16,high) do
                local bin = bins[i]
                bin[#bin+1] = e
            end
        end
        guide.bins,guide.y,guide.step = bins,y1,step
    end
    function q:uv_to_xy(uv)
        return {x1+(x2-x1)*uv[1],y1+(y2-y1)*uv[2]}
    end
    return q
end

local function insideContour(outline,x,y)
    local winding = 0
    local edges = outline.bins and outline.bins[1+floor((y-outline.y)/outline.step)] or outline.edges
    for _,e in ipairs(edges) do
        local dx,dy = x-e.x,y-e.y
        local d = dx*e.nx+dy*e.ny
        if abs(d)<2.2 then
            local along = dx*e.ny-dy*e.nx
            if along >= -2 and along <= e.len+2 then return false end
        end
        if dy >= 0 and dy < e.dy and d > 0 then winding = winding+1
        elseif dy < 0 and dy >= e.dy and d < 0 then winding = winding-1 end
    end
    return winding ~= 0
end

local function rgbAt(frame,x,y)
    local r,g,b = frame:getPixel(x,y)
    check(type(r) == "number" and type(g) == "number" and type(b) == "number"
        and min(r,g,b) >= 0 and max(r,g,b) <= 255, "Cannot sample this pixel.")
    return r,g,b
end

local function orderThree(a,b,c)
    local low,high = min(a,b),max(a,b)
    return min(low,c),max(low,min(high,c)),max(high,c)
end

local function patchStats(t)
    local a,b,c = orderThree(t[1],t[2],t[3])
    local d,e,f = orderThree(t[4],t[5],t[6])
    local g,h,i = orderThree(t[7],t[8],t[9])
    local low,second,lo = orderThree(a,d,g)
    local first,mid,last = orderThree(b,e,h)
    local hi,eighth,high = orderThree(c,f,i)
    local _,median = orderThree(lo,mid,hi)
    return median,max(max(eighth,last)-min(second,first),(high-low)/3)
end

local function patch(frame, x, y, channels)
    local n = 0
    for j = y-1,y+1 do
        for i = x-1,x+1 do
            n = n+1
            channels[1][n],channels[2][n],channels[3][n] = rgbAt(frame,i,j)
        end
    end
    local rough,rgb = 0,{}
    for k = 1,3 do
        local median,spread = patchStats(channels[k])
        rough = max(rough,spread)
        rgb[k] = median
    end
    return rgb,rough
end

local function coordinates(q,edges,rect,x,y)
    if rect then return {(x-q[1][1])/edges[1].dx,(y-q[1][2])/edges[2].dy} end
    return q:xy_to_uv(Arch.Point(x,y))
end

local function sampler(frame, q, w, h)
    local rect = q[1][2] == q[2][2] and q[3][2] == q[4][2] and q[1][1] == q[4][1] and q[2][1] == q[3][1]
    local edges, used = {}, {}
    local channels = {{},{},{}}
    for i = 1,4 do
        local a,b = q[i],q[i%4+1]
        local x,y = b[1]-a[1],b[2]-a[2]
        local len = sqrt(x*x+y*y)
        edges[i] = {x=a[1],y=a[2],dx=x,dy=y,nx=-y/len,ny=x/len,len=len}
    end
    local function sample(list, x, y, side)
        x,y = floor(x),floor(y)
        if x < 2 or y < 2 or x+1 >= w or y+1 >= h then return end
        for _,e in ipairs(edges) do
            if (x+.5-e.x)*e.nx + (y+.5-e.y)*e.ny < 2.2 then return end
        end
        if q.outline and not insideContour(q.outline,x+.5,y+.5) then return end
        local key = y*w+x
        for j = -1,1 do
            for i = -1,1 do if used[key+j*w+i] then return end end
        end
        for j = -1,1 do
            for i = -1,1 do used[key+j*w+i] = true end
        end
        local xy = {x+.5,y+.5}
        local uv = coordinates(q,edges,rect,xy[1],xy[2])
        local rgb,rough = patch(frame,x,y,channels)
        local point = {xy=xy, uv=uv, rgb=rgb, rough=rough, side=side}
        list[#list+1] = point
        return point
    end
    local function ring(inset, offset)
        local list = {}
        if q.outline then
            local shape = q.outline
            local k,count = 1,96-8*offset
            for n = 1,count do
                local dist = (n-.5)*shape.length/count
                while dist > shape.edges[k].stop do k=k+1 end
                local e = shape.edges[k]
                local t = 1-(e.stop-dist)/e.len
                local x,y = e.x+t*e.dx,e.y+t*e.dy
                local side = 1+floor(4*(n-1)/count)
                if not sample(list,x+inset*e.nx,y+inset*e.ny,side) then
                    sample(list,x-inset*e.nx,y-inset*e.ny,side)
                end
            end
        else
            for i,e in ipairs(edges) do
                local count = min(27,max(9,floor(e.len/16)-1))-offset
                for n = 1,count do
                    local f = (n-.5)/count
                    sample(list, e.x+e.dx*f+inset*e.nx, e.y+e.dy*f+inset*e.ny, i)
                end
            end
        end
        check(#list >= 24, "Use a larger clip with visible background around the letters.")
        return list
    end
    return ring,sample,rect,edges
end

local function axis(m, q)
    local domain = m.space == "uv" and square or q
    local lo,hi = math.huge,-math.huge
    for i,p in ipairs(domain) do
        local t = m.x*p[1]+m.y*p[2]
        if t < lo then lo,m.first = t,i end
        hi = max(hi,t)
    end
    m.lo,m.span = lo,hi-lo
    m.domain = domain
    return m
end

local function position(m,p)
    return (p[1]*m.x+p[2]*m.y-m.lo)/m.span
end

local function solid(samples, q)
    local m = axis({space="xy", x=1, y=0, base={}, delta={0,0,0}, range=0},q)
    for k = 1,3 do
        local values = {}
        for i,p in ipairs(samples) do values[i] = p.rgb[k] end
        m.base[k] = Core.median(values,true)
    end
    return m
end

local function fit(samples, q, space, curve)
    local a,b,c = {},{},{}
    local xx,xy,yy,sx,sy,w
    local r,rx,ry
    for pass = 1,6 do
        xx,xy,yy,sx,sy,w = 0,0,0,0,0,0
        r,rx,ry = {0,0,0},{0,0,0},{0,0,0}
        for _,p in ipairs(samples) do
            local x,y = p[space][1],p[space][2]
            if curve then
                x = position(curve,p[space])
                y = x*(1-x)
            end
            local err = 0
            if pass > 1 then
                for k = 1,3 do err = max(err,abs(p.rgb[k]-c[k]-a[k]*x-b[k]*y)) end
            end
            local weight = 1/(1+(err/4)^2)
            local wx,wy = weight*x,weight*y
            sx,sy,w = sx+wx,sy+wy,w+weight
            xx,xy,yy = xx+wx*x,xy+wx*y,yy+wy*y
            for k = 1,3 do
                local v = p.rgb[k]
                r[k],rx[k],ry[k] = r[k]+weight*v,rx[k]+wx*v,ry[k]+wy*v
            end
        end
        sx,sy = sx/w,sy/w
        xx,xy,yy = xx-w*sx*sx,xy-w*sx*sy,yy-w*sy*sy
        local det = xx*yy-xy*xy
        check(det > 1e-9, "Insufficient samples to estimate the background.")
        for k = 1,3 do
            rx[k],ry[k] = rx[k]-r[k]*sx,ry[k]-r[k]*sy
            a[k],b[k] = (yy*rx[k]-xy*ry[k])/det,(xx*ry[k]-xy*rx[k])/det
            c[k] = r[k]/w-a[k]*sx-b[k]*sy
        end
    end
    if curve then
        local m = axis({space=space,x=curve.x,y=curve.y,base=c,delta=a,bend=b,range=0},q)
        for k = 1,3 do
            if abs(b[k]) > 1.1*abs(a[k])+4 then return nil end
            m.range = max(m.range,abs(a[k])+abs(b[k]))
        end
        return m
    end
    local diff,cross,power = 0,0,0
    for k = 1,3 do
        diff = diff+a[k]^2-b[k]^2
        cross = cross+2*a[k]*b[k]
        power = power+a[k]^2+b[k]^2
    end
    local theta = .5*math.atan2(cross,diff)
    local x,y = math.cos(theta),math.sin(theta)
    local amp = sqrt(power/w)
    if abs(x)*amp*sqrt(xx) < .15 then x,y = 0,1
    elseif abs(y)*amp*sqrt(yy) < .15 then x,y = 1,0 end
    local m = axis({space=space,x=x,y=y,base={},delta={},range=0},q)
    local variance = x*x*xx+2*x*y*xy+y*y*yy
    for k = 1,3 do
        local slope = (x*rx[k]+y*ry[k])/variance
        m.base[k] = r[k]/w + slope*(m.lo-sx*x-sy*y)
        m.delta[k] = slope*m.span
        m.range = max(m.range,abs(m.delta[k]))
    end
    return m
end

local function predict(m,t,k)
    return m.base[k]+t*m.delta[k]+(m.bend and t*(1-t)*m.bend[k] or 0)
end

local function section(m,q,t)
    local points = {}
    for i = 1,4 do
        local a,b = m.domain[i],m.domain[i%4+1]
        local ta,tb = position(m,a),position(m,b)
        if (ta < t) ~= (tb < t) then
            local f = (t-ta)/(tb-ta)
            local p = {a[1]+f*(b[1]-a[1]),a[2]+f*(b[2]-a[2])}
            points[#points+1] = m.space == "uv" and q:uv_to_xy(p) or p
        end
    end
    return points[1],points[2]
end

local function assess(m, samples)
    local score,good = 0,0
    local totals,hits = {0,0,0,0},{0,0,0,0}
    local rim,clear,center = 0,0,0
    for _,p in ipairs(samples) do
        local t = position(m,p[m.space])
        local s = m.light and p.uv[m.across] or 0
        local err,sum = 0,0
        for k = 1,3 do
            local d = abs(p.rgb[k]-predict(m,t,k)-(m.light and 4*s*(1-s)*m.light[k] or 0))
            err,sum = max(err,d),sum+d*d
        end
        score = score + min(12,sqrt(sum/3))
        local u,v = p.uv[1],p.uv[2]
        local depth = min(u,v,1-u,1-v)
        if depth < .08 then rim = rim+1 end
        local region = p.side or (1+(u>.5 and 1 or 0)+(v>.5 and 2 or 0))
        totals[region] = totals[region]+1
        if err <= (m.light and 14 or 8) and p.rough <= (m.light and 23 or 16) then
            good,hits[region] = good+1,hits[region]+1
            if depth < .08 then clear = clear+1 end
            if depth > .22 then center = center+1 end
        end
    end
    local supported = 0
    for i = 1,4 do
        local minimum = samples[1].side and .5*totals[i] or (m.across and 1 or .12*totals[i])
        if totals[i] >= 3 and hits[i] >= minimum then
            supported = supported+1
        end
    end
    return score/#samples,good/#samples,supported,rim < 8 or clear >= rim*.8,center
end

local function consistentRim(frame, q, w, h, edges, model)
    local conflicts = 0
    for _,edge in ipairs(edges) do
        local misses = 0
        for i = 1,8 do
            local t = (i-.5)/8
            for depth = .5,1.5 do
                local x = floor(edge.x+t*edge.dx+depth*edge.nx)
                local y = floor(edge.y+t*edge.dy+depth*edge.ny)
                local inside = x > 0 and x < w and y > 0 and y < h
                for _,e in ipairs(edges) do
                    if (x+.5-e.x)*e.nx+(y+.5-e.y)*e.ny <= 0 then inside = false break end
                end
                if inside then
                    local p = model.space == "uv" and q:xy_to_uv(Arch.Point(x+.5,y+.5)) or {x+.5,y+.5}
                    local f = position(model,p)
                    local r,g,b = rgbAt(frame,x,y)
                    if max(abs(r-predict(model,f,1)),abs(g-predict(model,f,2)),abs(b-predict(model,f,3))) > 14 then
                        misses = misses+1
                        break
                    end
                end
            end
        end
        if misses >= 6 then conflicts = conflicts+1 end
    end
    return conflicts < 2
end

local function outerModel(frame,q,w,h,edges,rect)
    local best,loss = nil,math.huge
    for side = 1,2 do
        local train,test,rim = {},{},{}
        local function pixel(e,t,d)
            local x,y = floor(e.x+t*e.dx+d*e.nx),floor(e.y+t*e.dy+d*e.ny)
            if x > 0 and y > 0 and x < w and y < h then
                local r,g,b = rgbAt(frame,x,y)
                return {xy={x+.5,y+.5},rgb={r,g,b},rough=0}
            end
        end
        local enough = true
        for i = side,side+2,2 do
            local e,n = edges[i],#train
            local count = min(24,2*floor(e.len/5))
            for j = 1,count do
                local f = (j-.5)/count
                local a,b = pixel(e,f,-3.5),pixel(e,f,-5.5)
                if a and b then
                    local c = pixel(e,f,.5)
                    for k = 1,3 do
                        a.rough = max(a.rough,abs(a.rgb[k]-b.rgb[k]))
                        a.rgb[k] = (a.rgb[k]+b.rgb[k])*.5
                    end
                    for k = 1,2 do a.xy[k] = (a.xy[k]+b.xy[k])*.5 end
                    a.uv = coordinates(q,edges,rect,a.xy[1],a.xy[2])
                    a.side = i
                    if j%2 == 0 then
                        if a.rough <= 12 then train[#train+1] = a end
                    else
                        test[#test+1] = a
                    end
                    if c then
                        c.uv,c.side = coordinates(q,edges,rect,c.xy[1],c.xy[2]),i
                        rim[#rim+1] = c
                    end
                end
            end
            if #train-n < max(4,count*.35) then enough = false end
        end
        if enough and #rim >= 12 then
            local function consider(m,penalty)
                local score,ratio,sides = assess(m,test)
                local weak = score > 3.25 or ratio < .8
                if weak then penalty = penalty+2 end
                if score+penalty >= loss or score > 4.5 or ratio < .72 or sides ~= 2 then return end
                local _,inside = assess(m,rim)
                if inside >= .4 then
                    m.across,m.weak = 3-side,weak
                    best,loss = m,score+penalty
                end
            end
            consider(solid(train,q),0)
            consider(fit(train,q,"xy"),.3)
            if not rect then consider(fit(train,q,"uv"),.38) end
        end
    end
    return best
end

local function crossLight(m,train,test)
    if m.range < 35 then return end
    local values = {{},{},{}}
    local left,right = 0,0
    for _,samples in ipairs({train,test}) do
        for _,p in ipairs(samples) do
            local s = p.uv[m.across]
            local f = 4*s*(1-s)
            if f > .35 and p.rough <= 22 then
                local t = position(m,p[m.space])
                local d = {}
                for k = 1,3 do d[k] = p.rgb[k]-predict(m,t,k) end
                if max(abs(d[1]),abs(d[2]),abs(d[3])) <= 60 then
                    if s < .5 then left = left+1 else right = right+1 end
                    for k = 1,3 do values[k][left+right] = d[k]/f end
                end
            end
        end
    end
    if min(left,right) < 5 or left+right < 14 then return end
    local light,peak = {},0
    for k = 1,3 do
        light[k] = Core.median(values[k],true)
        peak = max(peak,abs(light[k]))
    end
    if peak >= 12 and peak <= 55 then m.light = light end
end

local function sampleInterior(q,wide,model,sample,inner)
    local flat = model.range == 0
    local columns,rows = flat and 15 or 10,flat and 6 or 9
    local above,rough,other = {},0,0
    local nx,ny,dx,dy = 0,0,0,0
    for i = 1,columns do
        local prev,a,b
        local t = (i-.5)/columns
        if not flat then a,b = section(model,q,t) end
        for j = 1,rows do
            local dark,p
            if flat then
                local u = t+.38*math.sin(41*i+17*j)/columns
                local v = (j-.5+.38*math.sin(31*i+13*j))/rows
                local pt = q:uv_to_xy(wide and {u,v} or {v,u})
                p = sample(inner,pt[1],pt[2])
            else
                local f = (j-.5+.36*math.sin(31*i+13*j))/rows
                p = sample(inner,a[1]+(b[1]-a[1])*f,a[2]+(b[2]-a[2])*f)
            end
            if p then
                local d = 0
                for k = 1,3 do d = max(d,abs(p.rgb[k]-predict(model,t,k))) end
                dark = d > 20
                if d <= 8 and p.rough > 28 then rough = rough+1 end
                if dark and p.rough <= 16 then other = other+1 end
                if prev ~= nil then ny=ny+1 if dark ~= prev then dy=dy+1 end end
                if above[j] ~= nil then nx=nx+1 if dark ~= above[j] then dx=dx+1 end end
            end
            prev,above[j] = dark,dark
        end
    end
    local alternating = dx > nx/3 and dy > ny/3
        or rough > #inner/8 and dx+dy > (nx+ny)/3
    return rough*3 <= #inner and not (alternating and other+rough > #inner/4)
end

local uncertain = "Can't separate the lettering from the background.\nTry a clearer frame or draw a smaller clip around one row of text."

local function edgeModel(frame,q,w,h,ring,sample,rect,edges)
    local train = ring(4,0)
    progress(30)
    local flat,xy = solid(train,q),fit(train,q,"xy")
    local uv = not rect and fit(train,q,"uv") or nil
    local test = ring(9,1)
    progress(55)
    local sf,sx = assess(flat,test),assess(xy,test)
    local sv = uv and assess(uv,test) or sx
    local best = sv+.08 < sx and uv or xy
    if best.range < 2.2 or sf-min(sx,sv) < .20 then best = flat end
    local loss = min(sf,sx,sv)
    if loss > 2.5 then
        local limit = min(2.2,loss*.6)
        for _,m in ipairs({xy,uv}) do
            if m.range >= 8 then
                local curve = fit(train,q,m.space,m)
                if curve then
                    local err,ratio,sides = assess(curve,test)
                    if err < limit and ratio >= .9 and sides == 4 then
                        best,limit = curve,err-.08
                    end
                end
            end
        end
    end
    local score,ratio,sides = assess(best,test)
    local reliable = score <= 4.5 and ratio >= .72 and sides == 4
    if q.outline then
        local _,support = assess(best,train)
        check(score <= 5 and ratio >= 2/3 and sides >= 3 and support >= .65,uncertain)
        reliable = true
    end
    local outer
    if not reliable then
        outer = outerModel(frame,q,w,h,edges,rect)
        if not outer then return end
        best = outer
    end
    local inner = {}
    if not sampleInterior(q,edges[1].len >= edges[2].len,best,sample,inner) then return end
    progress(75)
    if q.outline and #inner < 20 then
        for i = 1,160 do
            local p = q:uv_to_xy({(i*.754877666)%1,(i*.569840296)%1})
            sample(inner,p[1],p[2])
            if #inner >= 24 then break end
        end
    end
    if #inner < 20 then return end
    local _,inside,zones,clear,center = assess(best,inner)
    if q.outline then
        check(inside >= .4 and zones >= 2,uncertain)
        return best
    end
    if reliable and (inside < .40 or zones < 3 or not clear or not consistentRim(frame,q,w,h,edges,best)) then
        outer = outerModel(frame,q,w,h,edges,rect)
        if not outer then return end
        best = outer
        _,inside,zones,clear,center = assess(best,inner)
    end
    if best.weak and (inside < .4 or zones < 3) then return end
    if outer and best.range >= 35 and (inside < .1 or zones < 2) then
        crossLight(best,train,test)
        if not best.light then return end
        _,inside,zones,clear,center = assess(best,inner)
    end
    if center < 4 or zones < 2 or inside < .1 then
        for i = 1,6 do
            for j = 1,6 do
                local u = .2+.1*(i-.5+.31*math.sin(11*i+13*j))
                local v = .2+.1*(j-.5+.31*math.sin(11*j+13*i))
                local p = q:uv_to_xy({u,v})
                sample(inner,p[1],p[2])
            end
        end
        _,inside,zones,clear,center = assess(best,inner)
    end
    if center >= 3 and zones >= (outer and 3 or 2) and (inside >= .08 or center >= 6) then
        return best,inside
    end
end

local function basis(u,v)
    local x,y = 2*u-1,2*v-1
    return {1,x,y,x*x,x*y,y*y}
end

local function value(c,p)
    return c[1]+c[2]*p[2]+c[3]*p[3]+c[4]*p[4]+c[5]*p[5]+c[6]*p[6]
end

local function fitSurface(samples)
    local rgb = {}
    for pass = 1,8 do
        poll()
        local a,b = {},{}
        for i = 1,6 do a[i] = {0,0,0,0,0,0} end
        for k = 1,3 do b[k] = {0,0,0,0,0,0} end
        local scale = max(5,35-5*pass)
        for _,p in ipairs(samples) do
            local z,err = p.basis,0
            for k,c in ipairs(rgb) do err = max(err,abs(value(c,z)-p.rgb[k])) end
            local w = 1/((1+(p.rough/8)^2)*(1+(err/scale)^2))
            for i = 1,6 do
                local wi = w*z[i]
                for j = 1,6 do a[i][j] = a[i][j]+wi*z[j] end
                for k = 1,3 do b[k][i] = b[k][i]+wi*p.rgb[k] end
            end
        end
        local lu,order = Arch.Matrix(a):lu()
        if not lu then return end
        for k = 1,3 do rgb[k] = lu:luPreim(b[k],order) end
    end
    return rgb
end

local function sampleBorders(frame,q,w,h,edges,rect,train)
    local channels = {{},{},{}}
    local function nearEdge(e,t,d)
        local x,y = floor(e.x+e.dx*t+d*e.nx),floor(e.y+e.dy*t+d*e.ny)
        if x<1 or x+1>=w or y<1 or y+1>=h then return end
        local uv = coordinates(q,edges,rect,x+.5,y+.5)
        local color,rough = patch(frame,x,y,channels)
        return {uv=uv,basis=basis(uv[1],uv[2]),rgb=color,rough=rough}
    end
    for _,e in ipairs(edges) do
        for i = 1,20 do
            local t = (i-.5)/20
            local a,b = nearEdge(e,t,3),nearEdge(e,t,-3)
            if a then train[#train+1] = a end
            if a and b and max(abs(a.rgb[1]-b.rgb[1]),abs(a.rgb[2]-b.rgb[2]),abs(a.rgb[3]-b.rgb[3])) < 12 then
                train[#train+1] = b
            end
        end
    end
end

local function surfaceGrid(q,wide,rgb,train)
    local corrections = {}
    for _,p in ipairs(train) do
        if p.rough < 16 then
            local d = {}
            for k,c in ipairs(rgb) do d[k] = p.rgb[k]-value(c,p.basis) end
            if max(abs(d[1]),abs(d[2]),abs(d[3])) < 18 then
                corrections[#corrections+1] = {u=p.uv[1],v=p.uv[2],d=d}
            end
        end
    end
    local lo,hi = {255,255,255},{0,0,0}
    local grid = {}
    local nx,ny = 8,6
    if not wide then nx,ny = ny,nx end
    for y = 0,ny do
        local row = {}
        grid[y+1] = row
        for x = 0,nx do
            local u,v = x/nx,y/ny
            local p = basis(u,v)
            local node = {xy=q:uv_to_xy({u,v})}
            local adjust,weight = {0,0,0},1
            for _,r in ipairs(corrections) do
                local z = 1/((1+100*((u-r.u)^2+(v-r.v)^2))^2)
                for k = 1,3 do adjust[k] = adjust[k]+r.d[k]*z end
                weight = weight+z
            end
            for k,c in ipairs(rgb) do
                local t = value(c,p)+adjust[k]/weight
                if not (t >= -15 and t <= 270) then return end
                node[k] = t
                lo[k],hi[k] = min(lo[k],t),max(hi[k],t)
            end
            row[x+1] = node
        end
    end
    local key = 1
    for k = 2,3 do if hi[k]-lo[k] > hi[key]-lo[key] then key = k end end
    return grid,key,lo[key],hi[key]-lo[key]
end

local function shadeGrid(grid,key,low,range)
    local m = {range=range,base={},delta={},grid=grid}
    local sum,sum2,n = 0,0,#grid*#grid[1]
    local colors,products = {0,0,0},{0,0,0}
    for _,row in ipairs(grid) do
        for _,node in ipairs(row) do
            local t = (node[key]-low)/range
            node.xy[3] = t
            sum,sum2 = sum+t,sum2+t*t
            for k = 1,3 do
                colors[k],products[k] = colors[k]+node[k],products[k]+t*node[k]
            end
        end
    end
    for k = 1,3 do
        m.delta[k] = (products[k]-colors[k]*sum/n)/(sum2-sum*sum/n)
        m.base[k] = (colors[k]-sum*m.delta[k])/n
    end
    for _,row in ipairs(grid) do
        for i,node in ipairs(row) do
            for k = 1,3 do
                if abs(node[k]-predict(m,node.xy[3],k)) > 11 then return end
            end
            row[i] = node.xy
        end
    end
    return m
end

local function surfaceModel(frame,q,w,h,edges,rect,previous)
    local _,sample = sampler(frame,q,w,h)
    local train,test = {},{}
    local cols,rows = 24,16
    if edges[1].len < edges[2].len then cols,rows = rows,cols end
    for j = 1,rows do
        poll()
        for i = 1,cols do
            local u = (i-.5+.28*math.sin(47*i+21*j))/cols
            local v = (j-.5+.28*math.cos(17*i+52*j))/rows
            local xy = q:uv_to_xy({u,v})
            local p = sample((i+j)%3==0 and test or train,xy[1],xy[2])
            if p then p.basis = basis(p.uv[1],p.uv[2]) end
        end
    end
    if #train < 48 or #test < 24 then return end
    local rgb = fitSurface(train)
    if not rgb then return end
    local hits,cover = {},{}
    for i = 1,16 do hits[i],cover[i] = 0,0 end
    local good,dark,light,rg,bg,power,loss = 0,0,0,0,0,0,0
    for _,list in ipairs({train,test}) do
        for _,p in ipairs(list) do
            local err,sum = 0,0
            for k,c in ipairs(rgb) do
                local d = abs(value(c,p.basis)-p.rgb[k])
                err,sum = max(err,d),sum+d*d
            end
            if list == test then loss = loss+min(12,sqrt(sum/3)) end
            local cell = 1+floor(4*p.uv[1])+4*floor(4*p.uv[2])
            if p.rough <= 22 and err <= 10 then
                if list == test then good = good+1 end
                hits[cell] = hits[cell]+1
            elseif p.rough < 12 and err > 22 then
                cover[cell] = cover[cell]+1
                local lum = p.rgb[1]+2*p.rgb[2]+p.rgb[3]
                local bgLum = value(rgb[1],p.basis)+2*value(rgb[2],p.basis)+value(rgb[3],p.basis)
                if lum < bgLum then dark = dark+1 else light = light+1 end
                local a,b = p.rgb[1]-p.rgb[2],p.rgb[3]-p.rgb[2]
                rg,bg,power = rg+a,bg+b,power+a*a+b*b
            end
        end
    end
    local ink,total = light+dark,#train+#test
    local background = 0
    for i = 1,16 do
        background = background+hits[i]
        if cover[i] >= 8 and cover[i] > 3*hits[i] then return nil,true end
    end
    if ink > .08*total and power/ink-(rg*rg+bg*bg)/(ink*ink) > 50^2 then return nil,true end
    local ratio = good/#test
    if ratio < .4 then
        if not previous and good >= 8 and ink < .03*total then
            local outer = outerModel(frame,q,w,h,edges,rect)
            if outer and not outer.weak and outer.range < 8 then
                local _,support,zones = assess(outer,test)
                if support >= .12 and zones >= 3 then return outer end
            end
        end
        return
    end
    if min(unpack(hits)) < 2 or ink >= background then return end
    if previous and assess(previous,test) <= loss/#test+.25 then return end
    sampleBorders(frame,q,w,h,edges,rect,train)
    local grid,key,low,range = surfaceGrid(q,edges[1].len >= edges[2].len,rgb,train)
    if not grid or ratio < .5 and (range < 16 or min(light,dark) > .1*ink) then return end
    if range < 4 then return solid(train,q) end
    return shadeGrid(grid,key,low,range)
end

local function estimate(frame,q,w,h)
    local ring,sample,rect,edges = sampler(frame,q,w,h)
    local best,ratio = edgeModel(frame,q,w,h,ring,sample,rect,edges)
    if not q.outline and (not best or ratio < .6) then
        local surface,conflict = surfaceModel(frame,q,w,h,edges,rect,best)
        check(not conflict,"Part of the clip differs from the surrounding background.\nChoose a frame with a clear view of the sign or trace a smaller area.")
        best = surface or best
    end
    return check(best,uncertain),rect
end

local function boundary(m, q, t)
    local a,b = section(m,q,t)
    local nx,ny = b[2]-a[2],a[1]-b[1]
    local len = sqrt(nx*nx+ny*ny)
    local low = q[m.first]
    if (low[1]-a[1])*nx+(low[2]-a[2])*ny > 0 then len = -len end
    return function(p) return ((p[1]-a[1])*nx+(p[2]-a[2])*ny)/len end
end

local function cut(poly, dist, side, bleed)
    local result = {}
    for i,a in ipairs(poly) do
        local b = poly[i%#poly+1]
        local da,db = side*dist(a)+bleed,side*dist(b)+bleed
        if da >= 0 then result[#result+1] = a end
        if (da < 0) ~= (db < 0) then
            local f = da/(da-db)
            result[#result+1] = {a[1]+f*(b[1]-a[1]), a[2]+f*(b[2]-a[2]), a[3] and a[3]+f*(b[3]-a[3])}
        end
    end
    return result
end

local function surfaceBands(grid,count,path)
    local bands = {}
    for i = 1,count do bands[i] = {} end
    local function level(p) return p[3]*count end
    local function triangle(a,b,c)
        local lo,hi = min(level(a),level(b),level(c)),max(level(a),level(b),level(c))
        local tri = {a,b,c}
        for n = max(1,floor(lo)),min(count,floor(hi)+1) do
            local poly = cut(cut(tri,level,1,1-n),level,-1,n+1)
            if #poly >= 3 then bands[n][#bands[n]+1] = path(poly) end
        end
    end
    for y = 2,#grid do
        poll()
        local a,b = grid[y-1],grid[y]
        for x = 2,#a do
            triangle(a[x-1],a[x],b[x])
            triangle(a[x-1],b[x],b[x-1])
        end
    end
    return bands
end

local function masks(line, q, m, sx, sy, rect)
    local rows,prev = {}
    local columns = m.light and 5 or 1
    local count = max(1,min(floor(112/columns),math.ceil(m.range/2)))
    local clip = count > 1 and (q.outline and q.outline.clip or rect) or ""
    local scale = q.outline and count == 1 and q.outline.scale or 4
    check(#clip*count <= 524288,"Simplify the clip before creating a gradient.")
    local left,right = {},{}
    if m.light then
        local x = m.across == 1 and 1 or 0
        local cross = axis({space="uv",x=x,y=1-x},q)
        for i = 1,columns-1 do
            local u = (1-sqrt(1-i/columns))/2
            left[i],right[i] = boundary(cross,q,u),boundary(cross,q,1-u)
        end
    end
    local function path(poly)
        local points = {}
        for i,p in ipairs(poly) do
            points[i] = fmt("%d %d",floor(p[1]*8/sx+.5),floor(p[2]*8/sy+.5))
        end
        return #poly >= 3 and "m "..points[1].." l "..table.concat(points," ",2) or ""
    end
    local bands = m.grid and surfaceBands(m.grid,count,path)
    for n = 1,count do
        if n%16 == 0 then progress(75+20*n/count) end
        local poly = prev and cut(q,prev,1,0) or q
        if not bands and n < count then
            prev = boundary(m,q,n/count)
            poly = cut(poly,prev,-1,6)
        end
        for i = columns,1,-1 do
            local drawing
            if bands then
                drawing = table.concat(bands[n]," ")
            elseif columns == 1 then
                drawing = q.outline and count == 1 and q.outline.drawing or path(poly)
            elseif i == columns then
                drawing = path(cut(cut(poly,left[i-1],1,3),right[i-1],-1,3))
            else
                local a,b = cut(poly,left[i],-1,0),cut(poly,right[i],1,0)
                if i > 1 then a,b = cut(a,left[i-1],1,3),cut(b,right[i-1],-1,3) end
                drawing = Core.trim(path(a).." "..path(b))
            end
            if drawing ~= "" then
                local function channel(k)
                    local v = predict(m,(n-.5)/count,k)+(m.light and m.light[k]*(i-.5)/columns or 0)
                    return min(255,max(0,floor(v+.5)))
                end
                local row = copy(line)
                row.actor,row.effect,row.extra = "","",{}
                row.text = fmt("{\\an7\\pos(0,0)\\frz0\\fscx100\\fscy100\\i0\\u0\\s0\\bord0\\shad0\\alpha&H00&\\1c&H%02X%02X%02X&%s\\p%d}%s",
                    channel(3),channel(2),channel(1),clip,scale,drawing)
                rows[#rows+1] = row
            end
        end
    end
    return rows
end

function Guide.frame(subs)
    local px,py = LineOps.scriptResolution(subs)
    check(px and py and px>0 and py>0, "Set PlayResX and PlayResY in Script Properties.")
    local w,h = aegisub.video_size()
    local props = LineOps.projectProperties()
    check(props.video_file and props.video_file ~= "" and props.video_position and props.video_position>=0 and w and h and w>0 and h>0,
        "Open a video and select a frame that shows the sign.")
    check(type(aegisub.get_frame) == "function", "This build of Aegisub lacks video frame access.")
    local success,frame = pcall(aegisub.get_frame,props.video_position,false)
    check(success and frame and type(frame.getPixel) == "function", "Cannot read the video frame without subtitles.")
    if frame.width and frame.height then
        check(frame:width() == w and frame:height() == h, "The frame size differs from the video resolution.")
    end
    return {image=frame,w=w,h=h,sx=w/px,sy=h/py,playX=px,playY=py}
end

function Guide.paint(source,quad,f)
    local pixels = {}
    for i,p in ipairs(quad) do
        check(p[1] >= 0 and p[2] >= 0 and p[1] <= f.playX and p[2] <= f.playY, "Keep the clip inside the video frame.")
        pixels[i] = {p[1]*f.sx,p[2]*f.sy}
    end
    local q = quad.drawing and region(quad,f) or ArchPersp.Quad(pixels)
    if q.unwrap_rel then
        local x2,x3,x4,y2,y3,y4 = q:unwrap_rel()
        q.unwrap_rel = function() return x2,x3,x4,y2,y3,y4 end
    end
    progress(10)
    local model,axisAligned = estimate(f.image,q,f.w,f.h)
    local rect
    if axisAligned and model.range > 0 then
        local x,y,r,b = quad[1][1],quad[1][2],quad[3][1],quad[3][2]
        if x%1 == 0 and y%1 == 0 and r%1 == 0 and b%1 == 0 then
            rect = fmt("\\clip(%d,%d,%d,%d)",min(x,r),min(y,b),max(x,r),max(y,b))
        end
    end
    return masks(source,q,model,f.sx,f.sy,rect)
end

local function pngReader()
    local ffi,bit = require("ffi"),require("bit")
    local function be(s, i)
        local a, b, c, d = s:byte(i, i+3)
        return ((a*256+b)*256+c)*256+d
    end

    local xor, shift = bit.bxor, bit.rshift
    local crc_table = {}
    for i = 0, 255 do
        local v = i
        for _ = 1, 8 do
            v = xor(shift(v, 1), v%2 == 1 and 0xedb88320 or 0)
        end
        crc_table[i] = v
    end

    local function crc32(s, first, last)
        local crc = 0xffffffff
        for i = first, last do
            crc = xor(shift(crc, 8), crc_table[xor(crc, s:byte(i))%256])
        end
        return xor(crc, 0xffffffff)%4294967296
    end

    local function chunks(bytes, w, h, native)
        check(#bytes >= 33 and bytes:sub(1,8) == "\137PNG\r\n\26\n" and
              be(bytes,9) == 13 and bytes:sub(13,16) == "IHDR", "Invalid PNG file.")
        check(be(bytes,17) == w and be(bytes,21) == h, ("Expected a %d × %d PNG."):format(w,h))
        check(bytes:sub(25,29) == string.char(8,0,0,0,0),
              "Use non-interlaced 8-bit grayscale PNGs without alpha.")
        local parts, i, found = {}, 9, false
        while i+11 <= #bytes do
            local n, kind = be(bytes,i), bytes:sub(i+4,i+7)
            local stop = i+8+n
            check(stop+3 <= #bytes and crc32(bytes,i+4,stop-1) == be(bytes,stop))
            if kind == "IDAT" then
                found = true
                if not native then parts[#parts+1] = bytes:sub(i+8,stop-1) end
            elseif kind == "IEND" then
                check(n == 0 and stop+3 == #bytes and found)
                return parts
            elseif i ~= 9 then
                check(kind:match("^%l") and kind ~= "tRNS", "Unsupported PNG data.")
            end
            i = stop+4
        end
        check(false)
    end

    local function tree(lengths, n)
        local trie, code = {}, 0
        for size = 1, 15 do
            code = code*2
            for symbol = 0, n-1 do
                if lengths[symbol] == size then
                    check(code < 2^size)
                    trie[2^size+code] = symbol
                    code = code+1
                end
            end
        end
        return trie
    end

    local function inflate(data, limit)
        check(#data >= 6 and data:byte(1)%16 == 8 and data:byte(1) < 128 and
              data:byte(2)%64 < 32 and (data:byte(1)*256+data:byte(2))%31 == 0)
        local pos, buf, left = 3, 0, 0
        local function take(n)
            while left < n do
                check(pos <= #data-4)
                buf, pos, left = buf+data:byte(pos)*2^left, pos+1, left+8
            end
            local k = 2^n
            local value = buf%k
            buf, left = floor(buf/k), left-n
            return value
        end
        local function symbol(trie)
            local node = 1
            for _ = 1, 15 do
                node = node*2+take(1)
                if trie[node] then return trie[node] end
            end
            check(false)
        end
        local function codes(kind)
            local a, d = {}, {}
            if kind == 1 then
                for k = 0, 287 do a[k] = k < 144 and 8 or k < 256 and 9 or k < 280 and 7 or 8 end
                for k = 0, 31 do d[k] = 5 end
                return tree(a,288), tree(d,32)
            end
            check(kind == 2)
            local na, nd, nc = take(5)+257, take(5)+1, take(4)+4
            check(na <= 286)
            local order = {16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,1,15}
            local c = {}
            for i = 1, nc do c[order[i]] = take(3) end
            c = tree(c,19)
            local k = 0
            while k < na+nd do
                local value, count = symbol(c), 1
                if value == 16 then
                    check(k > 0)
                    value, count = a[k-1], take(2)+3
                elseif value == 17 then value, count = 0, take(3)+3
                elseif value == 18 then value, count = 0, take(7)+11 end
                check(k+count <= na+nd)
                for j = k, k+count-1 do a[j] = value end
                k = k+count
            end
            check(a[256] > 0)
            for j = 0, nd-1 do d[j] = a[na+j] end
            return tree(a,na), tree(d,nd)
        end

        local values, n = ffi.new("uint8_t[?]",limit+1), 0
        local base = {3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,35,43,51,59,67,83,99,115,131,163,195,227,258}
        repeat
            poll()
            local last, kind = take(1), take(2)
            if kind == 0 then
                left, buf = 0, 0
                local len = take(16)
                check(take(16) == 65535-len and n+len <= limit and pos+len <= #data-3)
                ffi.copy(values+n+1, data:sub(pos,pos+len-1), len)
                n, pos = n+len, pos+len
            else
                local a, d = codes(kind)
                while true do
                    local x = symbol(a)
                    if x == 256 then break end
                    if x < 256 then
                        check(n < limit)
                        n = n+1
                        values[n] = x
                    else
                        check(x <= 285)
                        local len = base[x-256]+take(x == 285 and 0 or math.max(0,floor((x-261)/4)))
                        local di = symbol(d)
                        check(di < 30)
                        local bits = math.max(0,floor(di/2)-1)
                        local dist = di < 4 and di+1 or (2+di%2)*2^bits+take(bits)+1
                        check(dist <= n and n+len <= limit)
                        for j = n+1, n+len do values[j] = values[j-dist] end
                        n = n+len
                    end
                end
            end
        until last == 1
        check(n == limit and pos == #data-3)
        local a, b = 1, 0
        for start = 1,n,5552 do
            for i = start,min(start+5551,n) do
                a = a+values[i]
                b = b+a
            end
            a,b = a%65521,b%65521
        end
        check(be(data,pos) == a+b*65536)
        return values
    end

    local function gray8(parts, w, h)
        local src = inflate(table.concat(parts), (w+1)*h)
        for y = 0, h-1 do
            if y%64 == 0 then poll() end
            local i = y*(w+1)+1
            local filter, a, c = src[i], 0, 0
            check(filter <= 4)
            for x = 0, w-1 do
                local j = y*w+x
                local up, v = y > 0 and src[j-w] or 0, src[i+1+x]
                if filter == 1 then v = v+a
                elseif filter == 2 then v = v+up
                elseif filter == 3 then v = v+floor((a+up)/2)
                elseif filter == 4 then
                    local pa, pb, pc = abs(up-c), abs(a-c), abs(a+up-2*c)
                    v = v+((pa <= pb and pa <= pc) and a or pb <= pc and up or c)
                end
                a, c = v%256, up
                src[j] = a
            end
        end
        return src
    end

    local function four(src, i)
        if src[i] < 128 then
            if src[i+1] < 128 and src[i+2] < 128 and src[i+3] < 128 then return 0 end
        elseif src[i+1] >= 128 and src[i+2] >= 128 and src[i+3] >= 128 then
            return 1
        end
    end

    local high = bit.tobit(0x80808080)
    local function contour(src, w, h, shape)
        local group = four
        if w%4 == 0 then
            local words = ffi.cast("const uint32_t *",src)
            group = function(_, i)
                local mask = bit.band(words[i/4],high)
                if mask == 0 then return 0 elseif mask == high then return 1 end
            end
        end
        local step = w+1
        local edges, starts, raw, pixels = {}, {}, 0, 0
        local left,top = 0,0
        if shape then left,top = w,h end
        local complex = "The matte has too many edges. Simplify the image before tracing it."
        local function edge(k, direction)
            if raw == 262144 then check(false,complex) end
            local first = edges[k]
            if first then
                edges[k] = {first,direction}
            else
                edges[k] = direction
                starts[#starts+1] = k
                if shape then left,top = min(left,k%step),min(top,floor(k/step)) end
            end
            raw = raw+1
        end
        for y = 0, h-1 do
            if y%64 == 0 then poll() end
            local row = y*w
            for x = 0, w-1, 4 do
                local i = row+x
                local mask = x+4 <= w and group(src,i)
                if mask == 1 and x > 0 and x+4 < w and y > 0 and y+1 < h and
                   src[i-1] >= 128 and src[i+4] >= 128 and group(src,i-w) == 1 and group(src,i+w) == 1 then
                    pixels = pixels+4
                elseif mask ~= 0 then
                    for j = x, math.min(x+3,w-1) do
                        local p = row+j
                        if src[p] >= 128 then
                            pixels = pixels+1
                            local k = y*step+j
                            if y == 0 or src[p-w] < 128 then edge(k,1) end
                            if j == w-1 or src[p+1] < 128 then edge(k+1,step) end
                            if y == h-1 or src[p+w] < 128 then edge(k+step+1,-1) end
                            if j == 0 or src[p-1] < 128 then edge(k+step,-step) end
                        end
                    end
                end
            end
        end

        local paths, area, used = {}, 0, 0
        local right = {[1]=step, [step]=-1, [-1]=-step, [-step]=1}
        for i,start in ipairs(starts) do
            if i%2048 == 0 then poll() end
            while edges[start] do
                local p, last, signed = start, nil, 0
                local points = {}
                repeat
                    local dir = edges[p]
                    if type(dir) == "table" then
                        local take = dir[1] == right[last] and 1 or 2
                        edges[p],dir = dir[3-take],dir[take]
                    else
                        edges[p] = nil
                    end
                    if used%4096 == 0 then poll() end
                    if dir ~= last then points[#points+1] = p end
                    if dir == step then signed = signed+p%step
                    elseif dir == -step then signed = signed-p%step end
                    p, last, used = p+dir, dir, used+1
                until p == start
                area = area+signed
                for i, k in ipairs(points) do
                    if i%4096 == 0 then poll() end
                    points[i] = (i == 1 and "m " or i == 2 and "l " or "") .. (k%step-left) .. " " .. (floor(k/step)-top)
                end
                paths[#paths+1] = table.concat(points," ")
            end
        end
        check(used == raw and area == pixels, "Cannot close the outline.")
        return table.concat(paths," "),left,top
    end

    local function native_reader()
        local hash = DependencyControl.Hash
        if not hash then return end
        local libraries = {
            ["Windows-x64"]={"lodepng.dll","d4d4296926aa5cdce6302e53b584faa96061f236"},
            ["Linux-x64"]={"liblodepng.so","22a58b4cce2f202c7e96d3518fa35868793aac43"},
            ["OSX-arm64"]={"liblodepng.dylib","3d112ff2e7d5ff1b93c44415003800e6e701e07f"},
        }
        local build = libraries[ffi.os .. "-" .. ffi.arch]
        if not build then return end
        local root = LineOps.decodedPath("?user")
        if not root then return end
        local png
        for _,item in ipairs({
            {"zimg/main",build[2]},
            {"ILL/IMG",ffi.os=="Windows" and "61a65e04b034ee094637e23720718791ca1865f5"}
        }) do
            local path = root .. "/automation/include/" .. item[1] .. "/lodepng/lodepng/" .. build[1]
            local file = PyBridge.readFile(path)
            if file and item[2] and hash.verify(hash.HashType.Sha1,file,item[2]) then
                local ok,lib = pcall(ffi.load,path)
                if ok then png = lib break end
            end
        end
        if not png then return end
        ffi.cdef[[
            unsigned lodepng_decode_memory(unsigned char **, unsigned *, unsigned *,
                                           const unsigned char *, size_t, int, unsigned);
            void free(void *);
        ]]
        local crt = ffi.os=="Windows" and ffi.load("msvcrt") or ffi.C
        return function(bytes,w,h,shape)
            local data = ffi.new("unsigned char *[1]")
            local size = ffi.new("unsigned[2]")
            local rc = png.lodepng_decode_memory(data,size,size+1,bytes,#bytes,0,8)
            local ok,path,x,y
            if rc == 0 and data[0] ~= nil and size[0] == w and size[1] == h then
                ok,path,x,y = pcall(contour,data[0],w,h,shape)
            end
            crt.free(data[0])
            if ok == false then error(path,0) end
            check(ok)
            return path,x,y
        end
    end

    local ok,fast = pcall(native_reader)
    return function(path,w,h,shape)
        check(w*h <= 67108864 and (PyBridge.fileSize(path) or 0) <= 134217728,
            "Use a PNG up to 128 MiB with no more than 67,108,864 pixels.")
        local bytes = check(PyBridge.readFile(path), "Cannot read the file.")
        local parts = chunks(bytes,w,h,ok and fast)
        if ok and fast then return fast(bytes,w,h,shape) end
        return contour(gray8(parts,w,h),w,h,shape)
    end
end
local function sequence(files, count, grouped)
    check(#files == count, fmt("Expected %d PNG files for %d %s. Selected %d.",
        count,count,grouped and "time groups" or "frames",#files))
    if count == 1 then return {{path=files[1]}} end
    local series, prefix = {}
    for _, path in ipairs(files) do
        local stem, digits = path:match("^(.-)(%d+)%.[pP][nN][gG]$")
        check(stem, "Each PNG name must end with a number.")
        check(not prefix or stem == prefix, "Select one PNG sequence in the same folder.")
        prefix = stem
        series[#series+1] = {path=path, number=tonumber(digits)}
    end
    table.sort(series, function(a,b) return a.number < b.number end)
    for i = 2, count do
        local previous = series[i-1].number
        check(series[i].number ~= previous, "Duplicate PNG number " .. previous .. ".")
        if not grouped then check(series[i].number == previous+1, "Missing PNG number " .. (previous+1) .. ".") end
    end
    return series
end

local function timesFor(source,first,stop)
    local times = {source.start_time}
    for frame = first+1,stop-1 do
        local ms = check(aegisub.ms_from_frame(frame), "Missing timecode for frame " .. frame .. ".")
        local rounded = floor((ms+4)/10)*10
        if ms-rounded == 5 and aegisub.frame_from_ms(rounded) ~= frame then rounded = rounded+10 end
        check(rounded > times[#times] and aegisub.frame_from_ms(rounded) == frame,
            "Cannot isolate frame " .. frame .. " at ASS time precision.")
        times[#times+1] = rounded
    end
    check(source.end_time > times[#times], "The last frame has no duration.")
    times[#times+1] = source.end_time
    return times
end

local white = "{\\an7\\pos(%d,%d)\\fscx100\\fscy100\\frz0\\fsp0\\b0\\i0\\u0\\s0\\bord0\\shad0\\1c&HFFFFFF&\\1a&H00&\\p1}"
local readMatte
local function matteGroups(rows)
    local groups, byTime = {}, {}
    for _,entry in ipairs(rows) do
        poll()
        local line = entry.line
        check(line.end_time > line.start_time,"Each selected line must have a positive duration.")
        local key = line.start_time .. ":" .. line.end_time
        local group = byTime[key]
        if not group then
            group = {start=line.start_time, stop=line.end_time}
            byTime[key] = group
            groups[#groups+1] = group
        end
        group[#group+1] = entry
    end
    table.sort(groups,function(a,b)
        if a.start ~= b.start then return a.start < b.start end
        return a.stop < b.stop
    end)
    return groups
end

local function matte(rows,groups,mode,px,py)
    local w,h = aegisub.video_size()
    check(w and h and w > 0 and h > 0,"Open a video in Aegisub.")
    check(px == w and py == h,fmt("The ASS and PNG dimensions must match the video (%d × %d).",w,h))
    for _,entry in ipairs(rows) do
        if mode ~= "shape" then
            check(not LineOps.hasTag(entry.line.text,{"clip","iclip"},false),
                "Remove existing clips from the selected lines before importing a matte.")
        end
        entry.lines = {}
    end
    local prompt = #rows == 1 and "Select one PNG for the whole line or one per frame"
        or fmt("Select %d PNG%s",#groups,#groups == 1 and "" or "s")
    local title = fmt("%s (%d × %d, 8-bit grayscale)",prompt,w,h)
    local files = aegisub.dialog.open(title,"","","PNG (*.png)|*.png",true,true)
    if not files or #files == 0 then return end
    if type(files) == "string" then files = {files} end
    local byFrame = #rows == 1 and #files > 1
    local count,first,stop = #groups
    if byFrame then
        local source = rows[1].line
        if mode ~= "shape" then checkStatic(source) end
        first,stop = aegisub.frame_from_ms(source.start_time),aegisub.frame_from_ms(source.end_time)
        check(first and stop and first >= 0 and stop > first, "The line must cover at least one frame.")
        count = stop-first
    end
    local series = sequence(files,count,not byFrame)
    local times = byFrame and timesFor(rows[1].line,first,stop)
    readMatte = readMatte or pngReader()
    for i,file in ipairs(series) do
        poll()
        local name = file.path:match("[^/\\]+$")
        aegisub.progress.task(fmt("%d/%d  %s",i,#series,name))
        local ok,path,x,y = pcall(readMatte,file.path,w,h,mode == "shape")
        if not ok then
            if not path then error(false,0) end
            check(false,name .. "\n" .. (type(path) == "table" and path[1] or "Cannot trace this PNG."))
        end
        local targets = byFrame and rows or groups[i]
        local tag = mode ~= "shape" and path ~= "" and ("\\" .. mode .. "(" .. path .. ")")
        for j = 1,mode == "shape" and 1 or #targets do
            local entry = targets[j]
            local row = copy(entry.line)
            if times then row.start_time,row.end_time = times[i],times[i+1] end
            if mode == "shape" then
                row.effect,row.extra = "",{}
                row.text = path == "" and "" or fmt(white,x,y) .. path
                row.comment = path == ""
            elseif tag then
                row.text = LineOps.prependTag(row.text,tag)
            else
                row.comment = mode == "clip"
            end
            entry.lines[#entry.lines+1] = row
        end
        progress(100*i/#series)
    end
    return rows
end

RheaOps.Matte = {main=function(subs, selection)
    local ok, selected, active = Guide.attempt(function()
        local rows = LineOps.selectedLines(subs,selection,function(line)
            return line.class == "dialogue" and not line.comment
        end)
        check(#rows > 0,"Select at least one uncommented line.")
        local groups = matteGroups(rows)
        local timing = #rows > 1 and fmt("Lines  %d     Time groups  %d     PNGs in numeric order\nLayers with the same start and end share a clip.",#rows,#groups)
            or "Choose one PNG for the whole line or one per video frame.\nFor a sequence, Clip and iClip require a static line."
        local target = RheaConfig.choice("matte_output")
        local buttons = {target}
        for _,name in ipairs(RheaConfig.options.matte_output) do
            if name ~= target then buttons[#buttons+1] = name end
        end
        buttons[#buttons+1] = "Cancel"
        local choice = aegisub.dialog.display({{class="label",x=0,y=0,width=1,height=7,
            label=timing .. "\nClip shows the white area. iClip hides it.\nShape creates one white drawing per PNG.\nUse full-size 8-bit grayscale PNGs.\nOriginal lines stay as comments.\nPress Enter for "..target.."."}},
            buttons,{ok=target,close="Cancel"})
        if not choice or choice == "Cancel" then return end
        if matte(rows,groups,choice:lower(),LineOps.scriptResolution(subs)) then
            return Guide.commit(subs,rows,"Matte2Draw / "..choice)
        end
    end)
    if ok then return selected,active end
end}
end
do
local maskFile = aegisub.decode_path("?user") .. "/dramaturgy_masks.txt"
local builtinMasks = [[mask:square:m -50 -50 l 50 -50 50 50 -50 50:
mask:rounded:m -100 -25 b -100 -92 -92 -100 -25 -100 l 25 -100 b 92 -100 100 -92 100 -25 l 100 25 b 100 92 92 100 25 100 l -25 100 b -92 100 -100 92 -100 25 l -100 -25:
mask:circle:m -100 -100 b -45 -155 45 -155 100 -100 b 155 -45 155 45 100 100 b 46 155 -45 155 -100 100 b -155 45 -155 -45 -100 -100:
mask:triangle:m -120 70 l 120 70 l 0 -140:
]]
local function localDrawing(path, scale, an)
    local x,y,r,b = Yutils.shape.bounding(path)
    if not x or x >= r or y >= b then error("Use a drawing with nonempty bounds.",0) end
    local factor = 2^(scale - 1)
    if factor ~= 1 or x ~= 0 or y ~= 0 then
        path = AssDrawing.mapCoordinates(path,function(px,py) return (px-x)/factor,(py-y)/factor end,4)
    end
    if not an then return path end
    local cx,cy = RheaFoundation.anchorPointFromAlign(an,x,y,r,b)
    return path,cx/factor,cy/factor
end
local function clipDrawing(text, an)
    local clips = LineOps.tagCalls(text,{"clip","iclip"})
    if #clips == 0 then return end
    if #clips ~= 1 or not clips[1].top_level then error("Use a single clip outside transforms for each mask.",0) end
    local path,scale = RheaOps.TextShape.clipPath(clips[1].value)
    return localDrawing(path,scale,an)
end
local flatRotation = "\\frz0\\frx0\\fry0\\fax0\\fay0"
local function replaceDrawing(text, shape, placement)
    text = LineOps.removeTagCalls(text, "_persp")
    if placement then
        text = LineOps.removeTagCalls(text, {"clip","iclip","move","pos","org","a","an"})
        placement = placement .. flatRotation .. "\\pbo0"
    end
    local first
    for _, section in ipairs(LineOps.scanSections(text)) do
        if (section.type == "drawing" or section.type == "text") and section.text:find("%S") then
            if placement and (first or section.type == "text") then
                error("To replace a mask from a clip, put the drawing on its own line. The clip sets the position of the entire line.",0)
            end
            if section.type == "drawing" then
                first = section
                if not placement then break end
            end
        end
    end
    if not first then return end
    local head = text:sub(1, first.start - 1)
    if placement then
        head = LineOps.mapTagCalls(head,{"p","pbo","fscx","fscy","frz","fr","frx","fry","fax","fay"},function() return false end)
        head = head:gsub("{%s*}","")
    end
    return head .. "{" .. (placement or "") .. "\\p1\\fscx100\\fscy100}" .. shape .. text:sub(first.finish + 1)
end
local drDefaults = {
    mask_source = "from clip", alignment = "an7",
    use_alpha = false, alpha_value = "80",
    use_color = true,
}
local drConfig = RheaConfig.section("dr", drDefaults)
local function loadMaskLibrary()
    local source = builtinMasks .. (PyBridge.readFile(maskFile) or "")
    local masks, names, positions = {}, {"from clip"}, {}
    for record in source:gmatch("[^\r\n]+") do
        local name, shape = record:match("^mask:([^:]+):([^:]+):%s*$")
        if name and AssDrawing.validatePath(shape) then
            if not positions[name] then
                positions[name] = #masks + 1
                names[#names + 1] = name
            end
            masks[positions[name]] = {name = name, shape = shape}
        end
    end
    return masks, names
end
local function updateMaskLibrary(name, shape)
    local content, readError = PyBridge.readFile(maskFile)
    if not content and PyBridge.fileExists(maskFile) then return false, readError end
    local records = {}
    for record in tostring(content or ""):gmatch("[^\r\n]+") do
        if record:match("^mask:([^:]+):") ~= name then records[#records + 1] = record end
    end
    if shape then records[#records + 1] = "mask:" .. name .. ":" .. shape .. ":" end
    local updated = #records > 0 and table.concat(records, "\n") .. "\n" or ""
    if updated == (content or "") then return true end
    return PyBridge.writeFile(maskFile, updated)
end
local function saveMask(name, shapeText)
    name = Rhea.trim(name)
    if name == "" or name == "from clip" or name:match("[:\r\n]") then return false, L("mask_err_name") end
    local paths = {}
    for _, section in ipairs(LineOps.scanSections(shapeText)) do
        if section.type == "drawing" then
            local scale = Core.finiteNumber(2 ^ (section.drawing - 1))
            if not scale or scale <= 0 or not AssDrawing.validatePath(section.text) then return false, L("mask_err_drawing") end
            paths[#paths + 1] = AssDrawing.mapCoordinates(section.text, function(x, y) return x / scale, y / scale end)
        end
    end
    if #paths == 0 then return false, L("mask_err_drawing") end
    return updateMaskLibrary(name, table.concat(paths, " "))
end
local function deleteMask(name)
    name = Rhea.trim(name)
    if name == "" or name:match("[:\r\n]") then return false, L("mask_err_name") end
    return updateMaskLibrary(name)
end
local function findMaskShape(masks, name)
    for i = #(masks or {}), 1, -1 do
        local m = masks[i]
        if m.name == name then return m.shape end
    end
    return nil
end
local function prepareMasks(subs, sel, opts)
    local rows = LineOps.selectedLines(subs,sel,Rhea.isDialogue)
    local changes, additions, shifted = {}, {}, {}
    local sourceIsClip = opts.mask_source == "from clip"
    local colorTag = opts.use_color and ("\\c" .. Rhea.htmlToAss(opts.color_value or "#000000")) or ""
    local alphaTag = opts.use_alpha and ("\\alpha&H" .. RheaFoundation.sanitizeAlpha(opts.alpha_value) .. "&") or ""
    local an = tonumber(tostring(opts.alignment):match("an([1-9])")) or 7
    local libraryShape, context
    if not sourceIsClip then
        local shape = findMaskShape(loadMaskLibrary(), opts.mask_source)
        if not shape then return end
        libraryShape = localDrawing(shape,1)
        if not opts.replace_mask then context = Rhea.header(subs) end
    end
    local function prepare(row)
        local line, index = row.line, row.index
        local text = line.text
        if line.comment or (opts.replace_mask and not Rhea.isVectorLine(text)) then return end
        local x,y,rotation
        local shape = libraryShape
        if sourceIsClip then
            shape,x,y = clipDrawing(text,an)
            if not shape then return end
            rotation = flatRotation
        elseif not opts.replace_mask then
            x,y = AssContext.position(line,context)
            if not x or not y then return end
            local tags = {}
            for _, call in ipairs(LineOps.tagCalls(text, {"org","frz","fr","frx","fry"})) do
                if call.top_level then tags[#tags + 1] = call.raw end
            end
            rotation = table.concat(tags)
        end
        local placement = x and string.format("\\an%d\\pos(%s,%s)",an,Rhea.formatNum(x),Rhea.formatNum(y))
        local target = line
        if opts.create_layer then
            target = Rhea.cloneLine(line)
            target.layer = math.max(0,line.layer-1)
            line.layer = target.layer+1
            if sourceIsClip then line.text = LineOps.stripClips(text) end
            additions[#additions+1] = {index=index+1,lines={target}}
        end
        if opts.replace_mask then
            local updated = replaceDrawing(text,shape,placement)
            if not updated then return end
            target.text = updated
        else
            target.text = "{" .. placement .. "\\blur1\\bord0\\shad0\\fscx100\\fscy100" .. rotation .. colorTag .. alphaTag .. "\\p1}" .. shape
        end
        Rhea.clearPlane(target)
        changes[#changes+1] = row
    end
    for _,row in ipairs(rows) do
        RheaOps.Guide.poll()
        shifted[row.index] = row.index+#additions
        prepare(row)
    end
    if #changes == 0 then return end
    local selected = {}
    for i,index in ipairs(sel) do selected[i] = shifted[index] or index end
    return selected,{changes=changes,additions=additions}
end
local function applyMask(subs, sel, opts)
    local ok,selected,plan = RheaOps.Guide.attempt(function() return prepareMasks(subs,sel,opts) end)
    if not ok then return sel,false end
    for _,row in ipairs(plan.changes) do
        LineOps.checkCancelled()
        subs[row.index] = row.line
    end
    for _,index in ipairs(LineOps.insertLines(subs,plan.additions)) do selected[#selected+1] = index end
    return selected,true
end
local function drDispatch(subs, sel, opts)
    return Rhea.Lines.atomic(subs, function()
        if not sel or #sel == 0 then showMsg(L("err_no_selection")); return nil, false end
        local newSel, changed = applyMask(subs, sel, opts)
        if changed then
            drConfig.write(opts)
            aegisub.set_undo_point("Rhea Signs - Masks Apply")
        end
        return newSel, changed == true
    end)
end
RheaOps.Masks.run = drDispatch
RheaOps.Masks.maskNames = function() local _, names = loadMaskLibrary(); return names end
RheaOps.Masks.loadConfig = drConfig.read
RheaOps.Masks.saveMask = saveMask
RheaOps.Masks.deleteMask = deleteMask
RheaOps.Masks.actionItems = {"Create Mask", "Convert to Mask", "Replace Mask", "AutoMask", "Save Shape", "Delete Shape"}
RheaOps.Masks.alignments = {"an1", "an2", "an3", "an4", "an5", "an6", "an7", "an8", "an9"}
RheaOps.Masks.alphaValues = {"00", "20", "40", "60", "80", "A0", "C0", "E0", "FF"}
end
do
local signGeomTags = {"pos","move","org","an","a","frx","fry","frz","fr","fax","fay"}
local function tagsWithGeometry(cleaned, geom)
    if cleaned == "" then return "{" .. geom .. "}" end
    if not cleaned:find("{", 1, true) then return "{" .. cleaned .. geom .. "}" end
    local prefix, finalOverride = cleaned:match("^(.*){(\\[^}]*)}$")
    if finalOverride then return prefix .. "{" .. finalOverride .. geom .. "}" end
    return cleaned .. "{" .. geom .. "}"
end
local DEFAULTS = {
    type_mode = "Frame",
    vertical_gap = 0,
    circ_rot = "Normal",
    circ_radio = 0,
    circ_track = 0,
    circ_invert = false,
    circ_delete = false
}
local signTypeItems = {"Frame", "Duration"}
local signRotItems = {"Normal", "Inverted", "Vertical"}
local function normalizeSignConfig(cfg)
    cfg = Functional.table.union(cfg or {}, DEFAULTS)
    cfg.type_mode = RheaFoundation.choose(cfg.type_mode, signTypeItems, DEFAULTS.type_mode)
    cfg.circ_rot = RheaFoundation.choose(cfg.circ_rot, signRotItems, DEFAULTS.circ_rot)
    for _, key in ipairs({"vertical_gap", "circ_radio", "circ_track"}) do
        cfg[key] = Core.finiteNumber(cfg[key]) or DEFAULTS[key]
    end
    return cfg
end
local soConfig = RheaConfig.section("so", DEFAULTS)
local function signLines(subs, sel)
    return LineCollection(subs, sel, function(line)
        return Rhea.isDialogue(line) and not line.comment
    end, false)
end
local function signLetters(line, styles, track, radius, curve)
    local base = line.styleRef or styles[line.style] or styles.Default
    if not base or LineOps.hasDrawing(line.text) then return {}, 0 end
    local style, reset = Core.copy(base), base
    local tags = ""
    local letters, total = {}, 0
    local divisor = radius and radius + base.fontsize / 2.2 or 1
    local outline = LineOps.tagNumber(line.text, "bord", base.outline or 0, true)
    for _, token in ipairs(Rhea.tokenize(line.text)) do
        if token.type == "tag" then
            local block = LineOps.removeTagCalls(token.content, signGeomTags)
            if curve then block = LineOps.stripClips(block) end
            tags = tags .. block:gsub("\\t%([%d.%s,%-]*%)",""):gsub("{%s*}","")
            style, reset = RheaFoundation.applyInlineStyleTags(style, token.content, styles, reset, base)
        elseif token.type == "char" or token.type == "break" and (token.content == "\\h" or radius or curve) then
            LineOps.checkCancelled()
            local char = token.type == "break" and " " or token.content
            local w, h = RheaFoundation.textExtents(style, char)
            local width = (w + (style.outline or outline) * 2 * (style.scale_x / 100)) / divisor
            letters[#letters + 1] = {char=char, tags=tags, width=width, height=h, advance=width + track / divisor}
            total = total + width + track / divisor
        end
    end
    return letters, total - track / divisor
end
local function typewriterTiming(line, count, mode)
    local duration = line.end_time - line.start_time
    local first, finish = AssContext.frameRange(line)
    local last = first and PyBridge.Media.msFromFrame(finish - 1)
    local limit = math.max(0, math.min(duration - 1, last and last - line.start_time or duration - 1))
    return function(index)
        if index == 0 then return 0 end
        if mode == "Frame" and first then
            if first + index >= finish - 1 then return limit end
            local ms = PyBridge.Media.msFromFrame(first + index)
            if ms then return math.max(0, math.min(limit, ms - line.start_time)) end
        end
        return math.min(limit, math.floor(index * duration / count))
    end
end
local function typewriterAlpha(styles, base)
    local style, alpha, target = base, {}
    return function(tags)
        for _, call in ipairs(LineOps.tagCalls(tags, {"r","alpha","1a","2a","3a","4a"})) do
            if not call.top_level then return nil end
            if call.name == "r" then
                style, alpha = styles[call.value] or base, {}
            else
                local value = tonumber(call.value:match("&[Hh](%x+)") or "", 16)
                local channel = tonumber(call.name:sub(1,1))
                for i=channel or 1,channel or 4 do
                    alpha[i] = value and string.format("%02X", value % 256)
                end
            end
            target = nil
        end
        if not target then
            local a = {}
            for i=1,4 do a[i] = alpha[i] or RheaFoundation.colorAlpha(style["color"..i]) end
            if a[1] == a[2] and a[1] == a[3] and a[1] == a[4] then
                target = "\\alpha&H"..a[1].."&"
            else
                target = string.format("\\1a&H%s&\\2a&H%s&\\3a&H%s&\\4a&H%s&", unpack(a))
            end
        end
        return target
    end
end
local function applyTypewriter(subs, sel, cfg)
    local styles = Rhea.header(subs).styles
    local updates, changedSelection = {}, {}
    for _, i in ipairs(ShapeCore.selectionIndices(subs, sel)) do
        LineOps.checkCancelled()
        local line = subs[i]
        if line.end_time > line.start_time then
            local tokens, count = Rhea.tokenize(line.text), 0
            for _, tk in ipairs(tokens) do if tk.type == "char" then count = count + 1 end end
            if count > 1 then
                local out, idx = {}, 0
                local offset = typewriterTiming(line, count, cfg.type_mode)
                local alpha = typewriterAlpha(styles, styles[line.style] or styles.Default or {})
                local target = alpha("")
                for _, tk in ipairs(tokens) do
                    LineOps.checkCancelled()
                    if tk.type == "tag" then
                        target = alpha(tk.content)
                        if not target then
                            showMsg("Typewriter cannot combine character reveals with animated alpha. Remove the alpha transform on line " .. i .. ".")
                            return 0
                        end
                    elseif tk.type == "char" then
                        local ts = offset(idx)
                        if ts > 0 then out[#out + 1] = string.format("{\\alpha&HFF&\\t(%d,%d,%s)}", ts - 1, ts, target) end
                        idx = idx + 1
                    elseif tk.type == "drawing" and idx > 1 then
                        out[#out + 1] = "{" .. target .. "}"
                    end
                    out[#out + 1] = tk.content
                end
                local text = table.concat(out)
                if text ~= line.text then
                    line.text, updates[i] = text, line
                    changedSelection[#changedSelection + 1] = i
                end
            end
        end
    end
    if #changedSelection == 0 then return 0 end
    for _, i in ipairs(changedSelection) do subs[i] = updates[i] end
    aegisub.set_undo_point("SignOps: Typewriter")
    return #changedSelection, changedSelection
end
local function applyVertical(subs, sel, cfg)
    local lines = signLines(subs, sel)
    local replacements = {}
    local cnt = 0
    local verticalGap = tonumber(cfg.vertical_gap) or 0
    lines:runCallback(function(_, line)
        LineOps.checkCancelled()
        local px, py, position = AssContext.position(line)
        if not px or not py then return end
        local move = position and position.name == "move" and LineOps.splitArguments(position.value)
        local cy, new_lines = 0, {}
        for _, letter in ipairs(signLetters(line, lines.styles, 0)) do
            if not letter.char:match("^%s*$") then
                local nline = Rhea.cloneLine(line)
                local geom
                if move then
                    local args = Core.copy(move)
                    args[2], args[4] = Rhea.formatNum(move[2]+cy), Rhea.formatNum(move[4]+cy)
                    geom = "\\an5\\move(" .. table.concat(args,",") .. ")"
                else
                    geom = string.format("\\an5\\pos(%.1f,%.1f)", px, py + cy)
                end
                nline.text = tagsWithGeometry(letter.tags, geom) .. letter.char
                new_lines[#new_lines + 1] = nline
            end
            cy = cy + (Core.finiteNumber(letter.height) or 0) + verticalGap
        end
        if #new_lines > 0 then
            replacements[line] = new_lines
            cnt = cnt + 1
        end
    end, true)
    if cnt <= 0 then return 0 end
    local newSel = RheaFoundation.writeCollectedLines(lines, replacements, true)
    aegisub.set_undo_point("SignOps: Vertical")
    return cnt, newSel or sel
end
local function applyCircle(subs, sel, cfg)
    local lines = signLines(subs, sel)
    local replacements, additions = {}, {}
    local cnt = 0
    lines:runCallback(function(_, line)
        LineOps.checkCancelled()
        local px, py, posCall = LineOps.tagPair(line.text, "pos", nil, nil, true)
        local ox, oy, orgCall = LineOps.tagPair(line.text, "org", nil, nil, true)
        if posCall and orgCall and px and py and ox and oy then
            local rad = math.sqrt((px - ox)^2 + (py - oy)^2) + (cfg.circ_radio or 0)
            local ang = RheaFoundation.atan2(py - oy, px - ox)
            if rad > rheaDimensionEpsilon then
                local letters, aw = signLetters(line, lines.styles, cfg.circ_track, rad)
                local pd = (py < oy) and 1 or -1
                if cfg.circ_invert then pd = pd * -1 end
                local acur = ang - (pd * (aw / 2))
                local new_lines = {}
                for _, let in ipairs(letters) do
                    LineOps.checkCancelled()
                    if not let.char:match("^%s*$") then
                        local am = acur + (pd * (let.width / 2))
                        local fx = ox + rad * math.cos(am)
                        local fy = oy + rad * math.sin(am)
                        local rot = -math.deg(am) + (py < oy and -90 or 90)
                        if cfg.circ_rot == "Vertical" then rot = 0
                        elseif cfg.circ_rot == "Inverted" then rot = rot + 180 end
                        local nline = Rhea.cloneLine(line)
                        local geom = string.format("\\an5\\pos(%.2f,%.2f)\\frz%.2f", fx, fy, rot)
                        nline.text = tagsWithGeometry(let.tags, geom) .. let.char
                        nline.layer = (tonumber(line.layer) or 0) + 1
                        table.insert(new_lines, nline)
                    end
                    acur = acur + (pd * let.advance)
                end
                if #new_lines > 0 then
                    if cfg.circ_delete then
                        replacements[line] = new_lines
                    else
                        line.comment = true
                        additions[line] = new_lines
                    end
                    cnt = cnt + 1
                end
            end
        end
    end)
    if cnt <= 0 then return 0 end
    if cfg.circ_delete then
        local newSel = RheaFoundation.writeCollectedLines(lines, replacements, true)
        aegisub.set_undo_point("SignOps: Circle")
        return cnt, newSel or sel
    else
        local newSel = RheaFoundation.writeCollectedLines(lines, additions)
        aegisub.set_undo_point("SignOps: Circle")
        return cnt, newSel or sel
    end
end
local function parseVectorClip(text)
    if not text or not text:find("clip", 1, true) then return nil end
    local calls = LineOps.tagCalls(text, {"clip","iclip"})
    if #calls ~= 1 or not calls[1].top_level then return nil end
    local clip = RheaFoundation.firstClipTag(text)
    if clip and not clip.topLeft then return RheaFoundation.clipCommands(clip) end
end
local function applyCurve(subs, sel)
    local lines = signLines(subs, sel)
    local replacements = {}
    local guide, paths = nil, {}
    for _, i in ipairs(ShapeCore.selectionIndices(subs, sel)) do
        LineOps.checkCancelled()
        local commands = parseVectorClip(subs[i].text)
        if commands then
            paths[i] = {RheaFoundation.samplePath(commands, 40)}
            guide = guide or paths[i]
        end
    end
    if not guide then
        showMsg(L("msg_no_vector_curve"))
        return 0
    end
    local cnt, tooShort = 0, nil
    lines:runCallback(function(_, line)
        LineOps.checkCancelled()
        if tooShort then return end
        local sampledPath, totalLen = unpack(paths[line.number] or guide)
        local letters, totalW = signLetters(line, lines.styles, 0, nil, paths[line.number])
        if totalW > totalLen then tooShort = line.number; return end
        if totalLen > 0 then
            local new_lines = {}
            local curDist = (totalLen - totalW) / 2
            for _, let in ipairs(letters) do
                LineOps.checkCancelled()
                if not let.char:match("^%s*$") then
                    local charCenterDist = curDist + let.width / 2
                    local pathPt = RheaFoundation.pointOnPath(sampledPath, charCenterDist)
                    if pathPt then
                        local rot = -math.deg(pathPt.angle)
                        local px = pathPt.p.x
                        local py = pathPt.p.y
                        local nline = Rhea.cloneLine(line)
                        local geom = string.format("\\an5\\pos(%.2f,%.2f)\\frz%.2f", px, py, rot)
                        nline.text = tagsWithGeometry(let.tags, geom) .. let.char
                        nline.layer = (tonumber(line.layer) or 0) + 1
                        table.insert(new_lines, nline)
                    end
                end
                curDist = curDist + let.width
            end
            if #new_lines > 0 then
                replacements[line] = new_lines
                cnt = cnt + 1
            end
        end
    end)
    if tooShort then
        showMsg("The clip is too short for line " .. tooShort .. ". Extend the path or reduce the font size.")
        return 0
    end
    if cnt <= 0 then return 0 end
    local newSel = RheaFoundation.writeCollectedLines(lines, replacements, true)
    aegisub.set_undo_point("SignOps: Curve Text")
    return cnt, newSel or sel
end
local function soDispatch(subs, sel, opts)
    return Rhea.Lines.atomic(subs, function()
        if not sel or #sel == 0 then return false end
        local cfg = soConfig.read()
        cfg = normalizeSignConfig(Functional.table.union(opts or {}, cfg, DEFAULTS))
        soConfig.write(cfg)
        local op = opts and opts.op or ""
        local n, newSel = 0, nil
        if     op == "typewriter"    then n, newSel = applyTypewriter(subs, sel, cfg)
        elseif op == "vertical_drop" then n, newSel = applyVertical(subs, sel, cfg)
        elseif op == "circle_text"   then n, newSel = applyCircle(subs, sel, cfg)
        elseif op == "curve_text"    then n, newSel = applyCurve(subs, sel) end
        n = n or 0
        return n > 0 and (newSel or true) or false, n > 0
    end)
end
RheaOps.Sign.run = soDispatch
RheaOps.Sign.loadConfig = function()
    local cfg = soConfig.read()
    return normalizeSignConfig(cfg)
end
RheaOps.Sign.actionItems = {"Typewriter", "Vertical Drop", "Circle Text", "Curve Text"}
RheaOps.Sign.actions = {
    ["Typewriter"] = "typewriter",
    ["Vertical Drop"] = "vertical_drop",
    ["Circle Text"] = "circle_text",
    ["Curve Text"] = "curve_text",
}
RheaOps.Sign.typeModes = signTypeItems
RheaOps.Sign.rotations = signRotItems
end
do

local Editor = {}
local numeric = {frz=true, frx=true, fry=true, fax=true, fay=true, fsp=true,
    fs=true, fscx=true, fscy=true, bord=true, xbord=true, ybord=true,
    shad=true, xshad=true, yshad=true, blur=true, be=true}
local colors = {c=true, ["1c"]=true, ["2c"]=true, ["3c"]=true, ["4c"]=true}
local alphas = {alpha=true, ["1a"]=true, ["2a"]=true, ["3a"]=true, ["4a"]=true}
local angles = {frz=true, frx=true, fry=true}
local function canonical(name)
    if name == "1c" then return "c" end
    if name == "fr" then return "frz" end
    return name
end
local function valueOf(token)
    local name = canonical(token.name)
    if numeric[name] then return tonumber(token.value) end
    if colors[name] or alphas[name] then
        local hex = token.value:match("^%s*&[Hh](%x+)&?%s*$")
        if hex then return tonumber(hex, 16) end
    end
end
local function number(value) return Core.formatNumber(value, 4) end
local function tagValue(name, value)
    if colors[name] then return string.format("&H%06X&", math.floor(value + 0.5)) end
    if alphas[name] then return string.format("&H%02X&", math.floor(value + 0.5)) end
    return number(value)
end
local function space(unit) return unit == "\\h" or unit:match("^%s+$") ~= nil end
local function words(units)
    local result, active, count = {}, false, 0
    for i, unit in ipairs(units) do
        local visible = not space(unit) and unit ~= "\\N" and unit ~= "\\n"
        if visible and not active then result[#result + 1] = {first=i-1, last=i} end
        if visible then result[#result].last = i; count = count + 1 end
        active = visible
    end
    return result, count
end
function Editor.analyze(text)
    local model = {units={}, blocks={}, channels={}, plain="", drawing=false}
    local reset = false
    for _, section in ipairs(LineOps.scanSections(text)) do
        if section.type == "text" then
            for _, unit in ipairs(LineOps.graphemes(section.text)) do
                model.units[#model.units + 1] = unit
            end
        else
            local block = {offset=#model.units, raw=section.type == "drawing" and section.text or "{"..section.text.."}",
                drawing=section.type == "drawing", starred=section.text:match("^%*") ~= nil}
            model.blocks[#model.blocks + 1] = block
            if block.drawing then model.drawing = true end
            if section.type == "override" then
                for _, token in ipairs(LineOps.overrideTokens(section.text)) do
                    local name, value = canonical(token.name), valueOf(token)
                    if name == "r" then reset = true end
                    if value ~= nil then
                        local channel = model.channels[name] or {points={}, marked=false}
                        model.channels[name] = channel
                        local points = channel.points
                        local point = {x=#model.units, value=value}
                        if points[#points] and points[#points].x == point.x then points[#points] = point
                        else points[#points+1] = point end
                        channel.marked = channel.marked or block.starred
                    end
                end
            end
        end
    end
    model.plain = table.concat(model.units)
    local count
    model.words, count = words(model.units)
    model.names = {}
    for name, channel in pairs(model.channels) do
        local points, covered, distinct = {}, 0, false
        for _, point in ipairs(channel.points) do

            if point.x < #model.units then
                points[#points+1] = point
                if #points > 1 and point.value ~= points[1].value then distinct = true end
                if not space(model.units[point.x+1]) then covered = covered + 1 end
            end
        end
        channel.points = points
        channel.detected = not reset and distinct and #points >= 2 and
            (channel.marked or (#points >= math.min(3, count) and covered >= count * 0.65))
        if channel.detected then model.names[#model.names+1] = name end
    end
    table.sort(model.names)
    return model
end
local function mapOffset(offset, source, target)
    if offset == 0 then return 0 end
    if offset >= #source.units then return #target.units end

    local anchor = target.anchors and target.anchors[offset]
    if anchor then return anchor end
    return math.floor(offset * #target.units / math.max(1, #source.units) + 0.5)
end
local function sample(channel, x, name)
    local points = channel.points
    if x <= points[1].x then return points[1].value end
    if x >= points[#points].x then return points[#points].value end
    local i = channel.nextPoint or 2
    while x > points[i].x do i = i + 1 end
    channel.nextPoint = i
    local a, b = points[i-1], points[i]
    if x == b.x then return b.value end
    local t = (x-a.x)/(b.x-a.x)
    if colors[name] then
        local result = 0
        for shift=0,2 do
            local div = 256^shift
            local left, right = math.floor(a.value/div)%256, math.floor(b.value/div)%256
            result = result + math.floor(left+(right-left)*t+0.5)*div
        end
        return result
    end
    local delta = b.value-a.value
    if angles[name] then delta = (delta+180)%360-180 end
    return a.value+delta*t
end
function Editor.replace(text, visible, options)
    options = options or {}
    local source = Editor.analyze(text)
    if visible == source.plain then return text, source end
    if visible:find("[{}\r\n]") then return nil, "plain_text" end
    local target = {units=LineOps.graphemes(visible)}
    target.words = words(target.units)
    if #source.blocks > 0 and #source.words == #target.words then
        target.anchors = {}
        for i, word in ipairs(source.words) do
            target.anchors[word.first] = target.words[i].first
            target.anchors[word.last] = target.words[i].last
        end
    end
    local selected = {}
    for _, name in ipairs(source.names) do
        if (colors[name] or alphas[name]) and options.gradients or numeric[name] and options.lerp then
            selected[name] = true
        end
    end
    local buckets = {}
    for _, block in ipairs(source.blocks) do
        local raw = block.raw
        if not block.drawing and next(selected) then
            raw = LineOps.mapTagCalls(raw, nil, function(call)
                if selected[canonical(call.name)] then return "" end
            end)
            if raw ~= block.raw and raw:match("^{%*?%s*}$") then raw = "" end
        end
        local offset = mapOffset(block.offset, source, target)
        buckets[offset] = (buckets[offset] or "") .. raw
    end
    local result = {}
    for offset=0,#target.units do
        result[#result+1] = buckets[offset] or ""
        local unit = target.units[offset+1]
        if unit then
            local tags = {}
            if unit ~= "\\N" and unit ~= "\\n" then
                local x = #target.units <= 1 and 0 or offset*(#source.units-1)/(#target.units-1)
                for _, name in ipairs(source.names) do
                    if selected[name] and x >= source.channels[name].points[1].x then
                        tags[#tags+1] = "\\"..name..tagValue(name, sample(source.channels[name], x, name))
                    end
                end
            end
            if #tags > 0 then result[#result+1] = "{"..(offset > 0 and offset < #target.units-1 and "*" or "")..table.concat(tags).."}" end
            result[#result+1] = unit
        end
    end
    return table.concat(result), source
end

local probeRemove = {pos=true, move=true, org=true, clip=true, iclip=true, an=true, a=true,
    fr=true, frz=true, frx=true, fry=true, fax=true, fay=true, q=true, t=true,
    bord=true, xbord=true, ybord=true, shad=true, xshad=true, yshad=true, blur=true, be=true,
    alpha=true, ["1a"]=true, ["2a"]=true, ["3a"]=true, ["4a"]=true, fad=true, fade=true,
    k=true, kf=true, ko=true, kt=true}
local probeDefaults = "\\frz0\\frx0\\fry0\\fax0\\fay0\\bord0\\shad0\\blur0\\be0\\alpha&H00&"
local function resetStyle(call, base, styles)
    local name = LineOps.trim(call.value)
    return name == "" and base or styles[name]
end

function Editor.measurementText(text, style, styles, scale)
    local mapped = LineOps.mapTagCalls(text, nil, function(call)
        if probeRemove[call.name] then return "" end
        if call.name == "r" then
            local reset = resetStyle(call, style, styles)
            assert(reset, "Unknown reset style")
            return call.raw..probeDefaults.."\\q2\\fscx"..number((reset.scale_x or 100)*scale).."\\fscy"..number((reset.scale_y or 100)*scale)
        end
        if call.name == "fscx" or call.name == "fscy" then
            return "\\"..call.raw_name..number(assert(tonumber(call.value))*scale)
        end
    end)
    return "{\\an7\\pos(32,32)\\q2"..probeDefaults.."\\fscx"..number((style.scale_x or 100)*scale)..
        "\\fscy"..number((style.scale_y or 100)*scale).."}"..mapped
end
function Editor.resizeFont(text, style, styles, factor)
    local mapped = LineOps.mapTagCalls(text, {fs=true, r=true}, function(call)
        if call.name == "r" then
            local reset = resetStyle(call, style, styles)
            assert(reset and tonumber(reset.fontsize), "Unknown reset style")
            return call.raw.."\\fs"..number(reset.fontsize*factor)
        end
        assert(not call.value:match("^%s*[+-]"), "Relative font size")
        return "\\fs"..number(assert(tonumber(call.value))*factor)
    end)
    return "{\\fs"..number(assert(tonumber(style.fontsize))*factor).."}"..mapped
end
function Editor.fit(original, edited, style, styles, measure)
    if original == edited then return edited, {factor=1} end
    for _, call in ipairs(LineOps.tagCalls(edited)) do
        if call.name == "t" then
            for _, target in ipairs(LineOps.overrideTokens(call.value:match("(\\.*)%)$") or "")) do
                if numeric[canonical(target.name)] or target.name == "clip" then return nil, "animated_geometry" end
            end
        end
    end
    if LineOps.hasDrawing(edited) then return nil, "drawing" end
    local function dimensions(text)
        local scale, previous = 2, nil
        for _=1,10 do
            LineOps.checkCancelled()
            local ok, bounds = pcall(measure, Editor.measurementText(text, style, styles, scale))
            if not ok or not bounds or not bounds.w or bounds.w <= 0 then return nil end
            local measured = bounds.w/scale
            if bounds.x >= 16 and bounds.y >= 16 and bounds.x+bounds.w < bounds.res_x-8 and bounds.y+bounds.h < bounds.res_y-8 then

                local height = bounds.h/scale
                if previous and math.abs(measured-previous.w) <= math.max(2/scale, measured*0.005)
                    and math.abs(height-previous.h) <= math.max(2/scale, height*0.005) then
                    return previous.w, previous.h, previous.quantum
                end
                previous = {w=measured, h=height, quantum=1/scale}
            else
                previous = nil
            end
            scale = scale/2
        end
    end
    local target, targetHeight, quantum = dimensions(original)
    if not target then return nil, "measurement" end
    local current, currentHeight = dimensions(edited)
    if not current then return nil, "measurement" end
    local function errorRatio(w,h) return math.max(w/target, h/targetHeight)-1 end
    local tolerance = math.max(quantum*1.5/math.min(target,targetHeight), 0.01)
    if math.abs(errorRatio(current,currentHeight)) <= tolerance then
        return edited, {factor=1, before=target, after=current, height_before=targetHeight, height_after=currentHeight}
    end
    local lo, hi = 0.02, math.max(2, math.min(16, math.min(target/current,targetHeight/currentHeight)*2))
    local best, report, errorValue
    for _=1,16 do
        local factor = (lo+hi)/2
        local ok, candidate = pcall(Editor.resizeFont, edited, style, styles, factor)
        if not ok then return nil, "font_size" end
        local measured, height, step = dimensions(candidate)
        if not measured then return nil, "measurement" end
        local ratio = errorRatio(measured,height)
        local err = math.abs(ratio)
        if not errorValue or err < errorValue then
            best, errorValue = candidate, err
            report = {factor=factor, before=target, after=measured, height_before=targetHeight, height_after=height}
        end
        if err <= math.max(tolerance, step*1.5/math.min(target,targetHeight)) then return best, report end
        if ratio > 0 then hi = factor else lo = factor end
    end
    return nil, "fit_range"
end

local function groupVisible(lines, opts)
    local order, groups = {}, {}
    local stats = {omit_vec=0, omit_cap=0, total=0, gradients=0}
    local capLimit = math.max(1, Core.finiteNumber(opts.cap_limit) or 150)
    lines:runCallback(function(_, line)
        LineOps.checkCancelled()
        if line.comment or not line.text or line.text == "" then return end
        if opts.skip_vec and Rhea.isVectorLine(line.text) then
            stats.omit_vec = stats.omit_vec+1
            return
        end
        local model = Editor.analyze(line.text)
        local visible = model.plain
        if visible == "" then return end
        if opts.use_cap and #model.units > capLimit then
            stats.omit_cap = stats.omit_cap+1
            return
        end
        if not groups[visible] then groups[visible]={}; order[#order+1]=visible end
        local group = groups[visible]
        group[#group+1] = line
        stats.total = stats.total + 1
        if #model.names > 0 then stats.gradients = stats.gradients + 1 end
    end, true)
    return groups, order, stats
end
local function main(sub, sel)
    RheaConfig.load()
    if not sel or #sel == 0 then showMsg(L("err_no_selection")); return false end
    local cfgDlg = {
        {class="label", x=0, y=0, width=4, height=1, label=L("signs_editor_title")},
        {class="checkbox", x=0, y=1, width=3, name="skip_vec", label=L("signs_skip_vec"), value=true},
        {class="checkbox", x=0, y=2, width=3, name="auto_gbc", label=L("signs_auto_gbc"), value=true},
        {class="checkbox", x=0, y=3, width=4, name="auto_lerp", label=L("signs_lerp"), value=true},
        {class="checkbox", x=0, y=4, width=2, name="use_cap", label=L("signs_use_cap"), value=false},
        {class="intedit", x=2, y=4, width=1, name="cap_limit", value=150, min=1},
    }
    local continue, cancel = L("btn_continue"), L("btn_cancel")
    local btn1, res1 = aegisub.dialog.display(cfgDlg, {continue, cancel}, {ok=continue, close=cancel})
    if btn1 ~= continue then return false end
    local resX, resY = LineOps.scriptResolution(sub)
    if aegisub.video_size then
        local vx, vy = aegisub.video_size()
        resX, resY = vx or resX, vy or resY
    end
    local lines = LineCollection(sub, sel)
    local styles = lines.styles
    local groups, order, stats = groupVisible(lines, res1)
    if #order == 0 then
        showMsg(L("signs_no_editable"))
        return false
    end
    local originalText = table.concat(order, "\n")
    local info = string.format(L("signs_info"), #order, stats.total, stats.gradients)
    if stats.omit_vec > 0 then info = info .. string.format(L("signs_skipped_vectors"), stats.omit_vec) end
    if stats.omit_cap > 0 then info = info .. string.format(L("signs_skipped_over_limit"), stats.omit_cap) end
    local editDlg = {
        {class="label", x=0, y=0, width=24, height=1, label=L("signs_original")},
        {class="textbox", x=0, y=1, width=24, height=12, name="original", text=originalText},
        {class="label", x=25, y=0, width=24, height=1, label=L("signs_modified")},
        {class="textbox", x=25, y=1, width=24, height=12, name="modified", text=originalText},
        {class="label", x=0, y=13, width=49, height=1, label=info},
        {class="checkbox", x=0, y=14, width=49, name="do_gbc", label=L("signs_regen_gbc"), value=res1.auto_gbc},
        {class="checkbox", x=0, y=15, width=49, name="do_lerp", label=L("signs_lerp"), value=res1.auto_lerp},
        {class="checkbox", x=0, y=16, width=49, name="fit_width", label=L("signs_fit"), value=false},
        {class="label", x=0, y=17, width=49, height=2, label=L("signs_fit_hint")},
    }
    local apply = L("btn_apply")
    while true do
        local btn2, res2 = aegisub.dialog.display(editDlg, {apply, cancel}, {ok=apply, close=cancel})
        if btn2 ~= apply then return false end
        RheaFoundation.retainDialog(editDlg, res2)
        local modifiedLines = {}
        for value in (tostring(res2.modified or ""):gsub("\r\n", "\n"):gsub("\r", "\n") .. "\n"):gmatch("([^\n]*)\n") do
            modifiedLines[#modifiedLines + 1] = value
        end
        while #modifiedLines > #order and modifiedLines[#modifiedLines] == "" do table.remove(modifiedLines) end
        if #modifiedLines ~= #order then
            showMsg(string.format(L("signs_line_mismatch"), #order, #modifiedLines))
        else
            local pending, fitSkipped = {}, 0
            local failed, fitCache = nil, {}
            for i, vis in ipairs(order) do
                local newVis = modifiedLines[i]
                if newVis ~= vis then
                    for _, line in ipairs(groups[vis]) do
                        LineOps.checkCancelled()
                        local text, reason = Editor.replace(line.text, newVis,
                            {gradients=res2.do_gbc, lerp=res2.do_lerp})
                        if not text then failed = reason; break end
                        if res2.fit_width and newVis ~= "" then
                            local style = styles[line.style]
                            local function measure(probeText)
                                local probe = Rhea.cloneLine(line)
                                probe.text = probeText
                                local data = RheaFoundation.parseLine(probe)
                                local bounds = data:getLineBounds(false)
                                if bounds and bounds[1] then
                                    return {x=bounds[1].x, y=bounds[1].y, w=bounds.w, h=bounds.h,
                                        res_x=resX, res_y=resY}
                                end
                            end
                            local ok, fitted = pcall(function()
                                local key = line.style .. "\31" .. Editor.measurementText(line.text, style, styles, 1)
                                    .. "\31" .. Editor.measurementText(text, style, styles, 1)
                                local cacheable = not text:find("\\t", 1, true)
                                local cached = cacheable and fitCache[key]
                                if cached then
                                    return cached.factor == 1 and text or Editor.resizeFont(text, style, styles, cached.factor)
                                end
                                local output, report = Editor.fit(line.text, text, style, styles, measure)
                                if cacheable and output then fitCache[key] = report end
                                return output
                            end)
                            LineOps.checkCancelled()
                            if ok and fitted then text = fitted else fitSkipped = fitSkipped+1 end
                        end
                        pending[#pending+1] = {line=line, text=text}
                    end
                end
                if failed then break end
            end
            if failed then
                showMsg(L("signs_plain_only"))
            else
                if #pending == 0 then return false end
                LineOps.checkCancelled()
                for _, item in ipairs(pending) do item.line.text = item.text end
                Rhea.Lines.atomic(sub, function() lines:replaceLines() end)
                if fitSkipped > 0 then showMsg(string.format(L("signs_fit_skipped"), fitSkipped)) end
                break
            end
        end
    end
    aegisub.set_undo_point("Signs Editor")
    return true
end
RheaOps.Tools.massSigns = main
end
local function fastSignsCleanText(text, wrap)
    local parts = {}
    for _, section in ipairs(LineOps.scanSections(text)) do
        if section.type == "text" then parts[#parts + 1] = section.text end
    end
    local hard = LineOps.tagNumber(text, "q", tonumber(wrap) or 0, true) == 2
    local clean = table.concat(parts):gsub("\\n", hard and "\\N" or " ")
    return Core.trim(clean:gsub("%s*\\N%s*", "\\N"):gsub("^\\N", ""):gsub("\\N$", ""))
end
local function fastSignsRes(meta)
    local xres = tonumber(meta and (meta.res_x or meta.PlayResX))
    local yres = tonumber(meta and (meta.res_y or meta.PlayResY))
    if (not xres or xres <= 0 or not yres or yres <= 0) and aegisub.video_size then
        local ok, videoX, videoY = pcall(aegisub.video_size)
        if ok then
            xres = xres and xres > 0 and xres or tonumber(videoX)
            yres = yres and yres > 0 and yres or tonumber(videoY)
        end
    end
    if not xres or xres <= 0 or not yres or yres <= 0 then return nil, nil end
    return xres, yres
end
local function fastSignsRect(w, h)
    local wi = Rhea.formatNum(math.max(1, math.floor((Core.finiteNumber(w) or 0) + 0.5)), 0)
    local hi = Rhea.formatNum(math.max(1, math.floor((Core.finiteNumber(h) or 0) + 0.5)), 0)
    return string.format("m 0 0 l %s 0 l %s %s l 0 %s", wi, wi, hi, hi)
end
local function fastSignsConfig()
    local cfg = {}
    for k, v in pairs(defaultConfig) do
        if tostring(k):match("^fastsign_") then cfg[k] = currentConfig[k] ~= nil and currentConfig[k] or v end
    end
    cfg.fastsign_box_alpha = RheaFoundation.sanitizeAlpha(cfg.fastsign_box_alpha, defaultConfig.fastsign_box_alpha)
    cfg.fastsign_glow_alpha = RheaFoundation.sanitizeAlpha(cfg.fastsign_glow_alpha, defaultConfig.fastsign_glow_alpha)
    cfg.fastsign_fade_ms = RheaFoundation.configNumber(cfg.fastsign_fade_ms, defaultConfig.fastsign_fade_ms, 0)
    cfg.fastsign_margin_h = RheaFoundation.configNumber(cfg.fastsign_margin_h, defaultConfig.fastsign_margin_h, 0)
    cfg.fastsign_margin_v = RheaFoundation.configNumber(cfg.fastsign_margin_v, defaultConfig.fastsign_margin_v, 0)
    cfg.fastsign_top_offset = RheaFoundation.configNumber(cfg.fastsign_top_offset, defaultConfig.fastsign_top_offset, 0)
    cfg.fastsign_horz_gap = RheaFoundation.configNumber(cfg.fastsign_horz_gap, defaultConfig.fastsign_horz_gap, 0)
    cfg.fastsign_max_width = RheaFoundation.configNumber(cfg.fastsign_max_width, defaultConfig.fastsign_max_width, 10, 100)
    cfg.fastsign_box_blur = RheaFoundation.configNumber(cfg.fastsign_box_blur, defaultConfig.fastsign_box_blur, 0)
    cfg.fastsign_glow_border = RheaFoundation.configNumber(cfg.fastsign_glow_border, defaultConfig.fastsign_glow_border, 0)
    cfg.fastsign_glow_blur = RheaFoundation.configNumber(cfg.fastsign_glow_blur, defaultConfig.fastsign_glow_blur, 0)
    cfg.fastsign_text_blur = RheaFoundation.configNumber(cfg.fastsign_text_blur, defaultConfig.fastsign_text_blur, 0)
    return cfg
end
local function runFastSigns(subs, sel)
    RheaConfig.load()
    if not sel or #sel == 0 then showMsg(L("err_no_selection")); return end
    local cfg = fastSignsConfig()
    local lines = LineCollection(subs, sel, function(line)
        return Rhea.isDialogue(line) and not line.comment
    end, false)
    local styles = lines.styles
    local vidW, vidH = fastSignsRes(lines.meta)
    if not vidW then showMsg("Sign Builder could not determine the script or video resolution."); return end
    local clusters = {}
    local candidates = {}
    lines:runCallback(function(_, line)
        LineOps.checkCancelled()
        if line.text and line.text ~= "" and tonumber(line.end_time) and tonumber(line.start_time)
            and line.end_time > line.start_time then
            local clean = fastSignsCleanText(line.text, lines.meta.wrap_style or lines.meta.WrapStyle)
            if clean:gsub("\\[Nh]", ""):find("%S") then candidates[#candidates + 1] = {idx = line.number, line = line, clean = clean} end
        end
    end)
    if #candidates == 0 then
        showMsg("Sign Builder found no eligible non-comment dialogue lines.")
        return false
    end
    table.sort(candidates, function(a, b)
        local as, bs = a.line.start_time or 0, b.line.start_time or 0
        local ae, be = a.line.end_time or 0, b.line.end_time or 0
        if as ~= bs then return as < bs end
        if ae ~= be then return ae < be end
        return a.idx < b.idx
    end)
    for _, item in ipairs(candidates) do
        local line = item.line
        local added = false
        local startTime = line.start_time or 0
        local endTime = line.end_time or startTime
        if #clusters > 0 then
            local last = clusters[#clusters]
            if startTime < last.end_time and endTime > last.start_time then
                last.lines[#last.lines + 1] = item
                last.end_time = math.max(last.end_time, endTime)
                added = true
            end
        end
        if not added then
            clusters[#clusters + 1] = {
                start_time = startTime,
                end_time = endTime,
                lines = { item },
            }
        end
    end
    local spaceW = vidW * cfg.fastsign_max_width / 100 - 2 * cfg.fastsign_margin_h
    local spaceH = vidH - cfg.fastsign_top_offset - 2 * cfg.fastsign_margin_v
    for _, cluster in ipairs(clusters) do
        local padding = 2 * cfg.fastsign_margin_h * #cluster.lines + cfg.fastsign_horz_gap * (#cluster.lines - 1)
        if spaceW <= 0 or spaceH <= 0 or padding >= vidW then
            showMsg("Sign Builder has no room for the text. Reduce the margins or gap, or increase the maximum width.")
            return false
        end
        local totalW = 0
        for _, item in ipairs(cluster.lines) do
            LineOps.checkCancelled()
            local style = styles[item.line.style] or styles.Default
            local w,h = RheaFoundation.multilineTextExtents(style, item.clean)
            item.style, item.w, item.h = style,w,h
            item.scale = math.min(1, spaceW / math.max(w,1), spaceH / math.max(h,1))
            totalW = totalW + w * item.scale
        end
        local fit = math.min(1, (vidW - padding) / math.max(totalW,1))
        local currentX = (vidW - totalW * fit - padding) / 2
        for _, item in ipairs(cluster.lines) do
            local scale = item.scale * fit
            item.box_w = item.w * scale + 2 * cfg.fastsign_margin_h
            item.box_h = item.h * scale + 2 * cfg.fastsign_margin_v
            item.format = scale < 1 and string.format("\\fscx%.3f\\fscy%.3f", item.style.scale_x * scale, item.style.scale_y * scale) or ""
            item.center_x = currentX + item.box_w / 2
            item.center_y = cfg.fastsign_top_offset + item.box_h / 2
            currentX = currentX + item.box_w + cfg.fastsign_horz_gap
        end
    end
    local additions = {}
    local boxColor, textColor = Rhea.htmlToAss(cfg.fastsign_box_color), Rhea.htmlToAss(cfg.fastsign_text_color)
    local glowColor, textAlpha = Rhea.htmlToAss(cfg.fastsign_glow_color), RheaFoundation.colorAlpha(cfg.fastsign_text_color)
    for _, item in ipairs(candidates) do
        LineOps.checkCancelled()
        local line = item.line
        local lineDuration = math.max(0, (tonumber(line.end_time) or 0) - (tonumber(line.start_time) or 0))
        local fadeMs = math.min(cfg.fastsign_fade_ms, math.floor(lineDuration / 2))
        local shapeX = item.center_x - item.box_w / 2
        local shapeY = item.center_y - item.box_h / 2
        local boxShape = fastSignsRect(item.box_w, item.box_h)
        local base_layer = tonumber(line.layer) or 0
        local box = Rhea.cloneLine(line)
        local glow = Rhea.cloneLine(line)
        local text = Rhea.cloneLine(line)
        box.layer = base_layer
        box.comment = false
        box.text = string.format("{\\an7\\pos(%.1f,%.1f)\\fad(%d,%d)\\bord0\\shad0\\blur%.2f\\fscx100\\fscy100\\frz0\\1c%s\\1a&H%s&\\p1}%s",
            shapeX, shapeY, fadeMs, fadeMs, cfg.fastsign_box_blur, boxColor, cfg.fastsign_box_alpha, boxShape)
        glow.layer = base_layer + 1
        glow.comment = false
        glow.text = string.format("{\\an5\\q2\\frz0\\pos(%.1f,%.1f)\\fad(%d,%d)\\bord%.2f\\shad0\\blur%.2f\\1c%s\\3c%s\\1a&HFF&\\3a&H%s&%s}%s",
            item.center_x, item.center_y, fadeMs, fadeMs, cfg.fastsign_glow_border, cfg.fastsign_glow_blur,
            textColor, glowColor, cfg.fastsign_glow_alpha, item.format, item.clean)
        text.layer = base_layer + 2
        text.comment = false
        text.text = string.format("{\\an5\\q2\\frz0\\pos(%.1f,%.1f)\\fad(%d,%d)\\bord0\\shad0\\blur%.2f\\1c%s\\1a&H%s&%s}%s",
            item.center_x, item.center_y, fadeMs, fadeMs, cfg.fastsign_text_blur, textColor, textAlpha, item.format, item.clean)
        line.comment = true
        additions[line] = {box, glow, text}
    end
    local result = Rhea.Lines.atomic(subs, function() return RheaFoundation.writeCollectedLines(lines, additions) end)
    aegisub.set_undo_point("Rhea Signs - Sign Builder")
    return result
end
RheaOps.Tools.fastSigns = runFastSigns
local helpText = [[Rhea Signs

Choose an action in each section you need. Leave the other action menus blank.
Execute runs Perspective, Masks, Shapes, Sign and Toolbox in that order. Each action has its own undo step. Later actions use the original selection and leave new masks alone. If two actions conflict, clear one before trying again. Direct buttons run only their own tool.

Repeat Inside
Draw a regular clip on a static ASS drawing. Alternatively, select a guide followed by the drawing to repeat. A separate guide can be a clip or a drawing with \pos. Start with an unrotated drawing and set the rotation in this window.

Distribution sets the placement. Ordered fills rows or columns. Random tries positions across the guide and checks the gaps between copies. It can leave open space. To start with your usual distribution, axis and count, set them in Config.

Fit axis and Fit count set the maximum size before rotation and gaps. For example, Horizontal and 4 on a 400 px guide give a borderless circle a diameter of 100 px at 100% of Fit. A scale range of 60 to 100 gives diameters from 60 to 100 px. The number of copies depends on the space available.

Enter one value for a fixed setting. Add a maximum to randomize it. Gap X and Gap Y use pixels. Positive rotation turns counterclockwise. A range of -30 to 30 allows both directions. Scale must be above 0% and cannot exceed 100%.

Check fit shows the copy count, seed and size at 100% without editing. A seed of 0 picks a new seed when you open the window. Enter the displayed seed to reuse a layout with the same inputs. Apply keeps the template as a comment and selects the copies.

Rhea checks the rotated shapes against the guide and its holes. It reserves space for borders, shadows and blur. If no copy fits, increase Fit count or reduce the scale. Curves use short segments for placement. The guide clip stays on each copy.

Clip2Sign
Pause on a frame where the whole sign is visible. Type the replacement and trace the face of the sign with a rectangle or a convex four-corner clip. Keep the frame of the sign outside the clip. Check Map before pressing Clip2Sign. ABCD keeps the original orientation. BADC mirrors the text horizontally. The source stays as a comment and the projected text remains selected above the mask.

Clip2Sign and AutoMask Simple use the current frame. For a four-corner clip, Rhea can estimate a smooth gradient from the background visible between the letters. If the sign moves or something passes in front of it, check the mask throughout the shot.

Masks
AutoMask Simple samples the current frame. Draw one clip around the area to cover. Use straight edges or cubic Béziers for irregular outlines and holes. Keep borders and artwork outside the clip. If letters cover the whole area, their color can look like the background. Review reflections and textures after applying the mask.

AutoMask Simple keeps the original as a comment. If the line contains text, Rhea copies it one layer above the mask and selects the copy. It removes the clip and keeps the text's position and formatting. If the line has no text, Rhea selects the mask.

Create Mask adds a drawing below the text. From clip uses one static clip and removes it from the source. Convert to Mask replaces the line. Replace Mask needs a single drawing when working from a clip. With a library shape it replaces the first drawing. Color and Alpha apply to new manual masks. Save Shape and Delete Shape use the Name field.

Perspective
Clip to Perspective fits one drawing or one text style to four corners. Map controls orientation regardless of text length. Separate drawings from text and use static geometry. Remove clip drops the guide after fitting. Perspective to Clip reads the stored plane, the baked marker or the line geometry, in that order.
If text with line breaks (\N) needs shear, Clip2Sign and Clip to Perspective retry with Minimize fax for that line only. Your Origin setting stays the same. If the clip still needs shear, project each row separately with its own clip.
Copy uses the first line in each repeated Effect group. Blank Effect values form one group. If every Effect is unique, the first line supplies the rest.
Map sets the corner order. BCDA and DABC turn the plane a quarter turn. CDAB turns it halfway. BADC and DCBA mirror it. Origin sets the rotation center. Quad scales the plane around its center. Bake and Restore move plane data between extra data and an ASS marker.

Mass FSC keeps the plane fixed. For text, lock X or Y. Rhea adjusts font size, spacing and the other scale. To lock both axes on text, keep their original ratio. Drawings allow independent values.

Text to Shape
Select static text with one style per line. Rhea converts the glyphs to a drawing with the current position, scale, shear and rotation already applied. The drawing keeps the clip, colors and fades. The source stays as a comment. Use \N to set line breaks or \q2 to disable wrapping. Font substitution, kerning and antialiasing can change the edges.

AddTexture
Select text or drawings with static geometry. Paste an ASS drawing, a clip or lines from the subtitle grid. Rhea fits the texture over the visible outline and keeps the original line. A clip on the target limits the texture. Pasted drawings can use m, l and b commands, rotation and a static clip. Keep positioning, alignment, clips and resets out of Extra tags.

Turn on Preserve colors for multicolor artwork. Otherwise the texture takes the target's primary color. Cut to outline trims the paths. Leave it off to keep an editable clip. Copy alpha and fades follows the target's visibility. Smaller tolerances retain more points. Layer offset sets the new layer relative to the target.

Other shape tools
Place on Perimeter repeats drawings along a contour. Select the base first, then the templates. Layers with the same \pos form one unit. The output limit is 10,000 lines or 16 MiB.
Unify Drawing Pivots changes the pivot and keeps screen clips in place. Simplify Drawing removes points within a tolerance. Optimizer, Intensity, Threshold, Bands and Show optimizer summary apply only to Shape Color Optimizer.

Sign
Typewriter reveals characters by frame or duration and restores each channel’s alpha. Split animated alpha first. Vertical Drop stacks them with the vertical gap you set. Circle Text uses the distance between \pos and \org plus the radius offset. Reverse changes direction. Delete source removes the original instead of keeping a comment. Curve Text needs a vector path long enough for the text.

Matte2Draw
Use full-size, non-interlaced 8-bit grayscale PNGs without alpha. The video, script and images must have the same dimensions.
One line and one PNG keep the full duration. Clip and iClip preserve animation while the clip stays fixed on screen. For a sequence on one line, select one PNG per frame. Clip and iClip then require a static line.
For multiple lines, select one PNG for each distinct pair of start and end times. Rhea sorts files by number and intervals by start, then end. Layers in one interval share the clip. Shape creates one drawing per PNG.

Other tools
Sign Builder fits the text and glow to a box and keeps explicit line breaks. Config sets its defaults and the mask color.
Font Manager checks fonts and styles throughout the file.
Split at Visual Changes compares an area of the video across frames. Either the region or block threshold can trigger a split.
After Effects Keyframes exports position, scale and rotation. In Config, choose Text file to save a .txt file or Aegisub window to select and copy the data.
Config also sets which Matte2Draw button responds to Enter.
Style to Tags writes style values as overrides. Remove Redundant Zero Tags respects resets and transforms.
Frame Fades ends a fade-in or starts a fade-out at the current frame. Fade Actions has direct commands for In, Out and Clean. Clean removes inner fades between adjoining groups.
Text Shuffler moves text between lines.
Signs Editor edits repeated text and can fit the replacement to the original area.]]
local choiceKeys = {
    ["Typewriter"] = "op_typewriter", ["Vertical Drop"] = "op_vertical_drop", ["Circle Text"] = "op_circle_text", ["Curve Text"] = "op_curve_text",
    ["Frame"] = "choice_frame", ["Duration"] = "choice_duration", ["Normal"] = "choice_normal",
    ["Inverted"] = "choice_inverted", ["Vertical"] = "choice_vertical", ["from clip"] = "choice_from_clip",
    ["Copy Exact (same plane)"] = "pk_copy_exact", ["Copy Static Plane (keep \\pos)"] = "pk_copy_static", ["Copy Move Plane (whole plane)"] = "pk_copy_move_plane",
    ["Copy w/ corner swap"] = "pk_copy_swap",
    ["Rotate current plane"] = "pk_rotate", ["Mass FSC (lock quad)"] = "pk_mass_fsc", ["Scale Quad (3D Box)"] = "pk_scale_quad",
    ["Bake Extradata"] = "pk_bake_extra", ["Restore Extradata"] = "pk_restore_extra",
    ["Identity reproject"] = "pk_identity", ["ABCD (exact copy)"] = "map_abcd", ["BADC (h-mirror)"] = "map_badc",
    ["DCBA (v-mirror)"] = "map_dcba", ["CDAB (rot 180)"] = "map_cdab", ["BCDA (rot 90 CW)"] = "map_bcda",
    ["DABC (rot 90 CCW)"] = "map_dabc",
    ["AB src + CD dst"] = "map_ab_cd", ["CD src + AB dst"] = "map_cd_ab", ["AC src + BD dst"] = "map_ac_bd",
    ["BD src + AC dst"] = "map_bd_ac", ["1 keep dst org"] = "org_keep", ["2 quad center"] = "org_center", ["3 minimize fax"] = "org_min_fax",
    ["Unify Drawing Pivots"] = "sh_action_unify",
    ["Place on Perimeter"] = "sh_action_perimeter",
    ["Shape Color Optimizer"] = "sh_action_optimizer",
    ["Exterior contours only"] = "sh_perimeter_exterior",
    ["Exterior contours and holes"] = "sh_perimeter_holes",
    ["Auto"] = "sh_mode_auto",
    ["Similar colors"] = "sh_mode_similar",
    ["Full gradient"] = "sh_mode_gradient",
    ["Balanced"] = "sh_intensity_balanced",
    ["Fidelity"] = "sh_intensity_fidelity",
    ["Aggressive"] = "sh_intensity_aggressive",
    ["Frame Fades"] = "tool_fade_suite",
    ["Text Shuffler"] = "tool_shuffle_line_text",
    ["Style to Tags"] = "tool_style_tags",
    ["Remove Redundant Zero Tags"] = "tool_zero_tags",
}
local function choiceLabel(raw)
    local key = choiceKeys[raw]
    if key then
        local translated = L(key)
        if translated ~= key then return translated end
    end
    return tostring(raw or "")
end
local function dropdownData(items)
    local out, toRaw, toShown = {""}, {[""] = ""}, {[""] = ""}
    local n = 1
    for _, raw in ipairs(items or {}) do
        if raw ~= nil and raw ~= "" then
            local label = items == RheaOps.Masks.actionItems and raw == "AutoMask" and "AutoMask Simple" or choiceLabel(raw)
            local shown = string.format("%d. %s", n, label)
            out[#out + 1] = shown
            toRaw[shown] = raw
            toRaw[raw] = raw
            toShown[raw] = shown
            n = n + 1
        end
    end
    return out, toRaw, toShown
end
local function shownChoice(toShown, raw)
    return (toShown and toShown[raw]) or raw or ""
end
local function rawChoice(toRaw, shown)
    return (toRaw and toRaw[shown]) or shown or ""
end
Rhea.Actions = {
    Tools = {
        Shapes = "Shapes",
        FontStyles = "Font Manager (whole file)",
        Fades = "Frame Fades",
        Shuffle = "Text Shuffler",
    },
    Shapes = {
        Unify = "Unify Drawing Pivots",
        Perimeter = "Place on Perimeter",
        Inside = "Repeat Inside",
        ToShape = "Text to Shape",
        Texture = "AddTexture",
        Optimize = "Shape Color Optimizer",
        Simplify = "Simplify Drawing",
        PerimeterModes = {"Exterior contours only", "Exterior contours and holes"},
    },
    Fades = {
        In = "Fade In from Current Frame",
        Out = "Fade Out from Current Frame",
        Clean = "Remove Inner Fades",
    },
}
Rhea.Actions.Shapes.Items = {
    Rhea.Actions.Shapes.Unify,
    Rhea.Actions.Shapes.Perimeter,
    Rhea.Actions.Shapes.Optimize,
    Rhea.Actions.Shapes.Simplify,
    Rhea.Actions.Shapes.Inside,
    Rhea.Actions.Shapes.ToShape,
    Rhea.Actions.Shapes.Texture,
}
RheaOps.DrawingPoints = (function()
local Points = {}

local function distance(point, first, last)
    local dx, dy = last.x - first.x, last.y - first.y
    local length = dx * dx + dy * dy
    local ratio = length > 0 and ((point.x-first.x)*dx + (point.y-first.y)*dy) / length or 0
    if length > 0 and ratio >= 0 and ratio <= 1 then
        return math.abs((point.x-first.x)*dy-(point.y-first.y)*dx)/math.sqrt(length), ratio
    end
    local t = Rhea.clamp(ratio, 0, 1)
    local x, y = point.x-first.x-t*dx, point.y-first.y-t*dy
    return math.sqrt(x*x+y*y), ratio
end

function Points.path(path, tolerance)
    if not AssDrawing.validatePath(path) then return path, 0 end
    local nextToken = path:gmatch("%S+")
    local segments, current, command = {}, nil, nil
    local minX, maxX, minY, maxY
    local function remember(point)
        if not minX or point.x < minX.x then minX = point end
        if not maxX or point.x > maxX.x then maxX = point end
        if not minY or point.y < minY.y then minY = point end
        if not maxY or point.y > maxY.y then maxY = point end
    end
    local token = nextToken()
    while token do
        if not tonumber(token) then command, token = token, nextToken() end
        if command == "s" or command == "p" or command == "c" then return path, 0 end
        local segment = {command=command, first=current, points={}}
        local count = command == "b" and 3 or 1
        for _ = 1, count do
            local y = nextToken()
            local point = {x=tonumber(token), y=tonumber(y), rawX=token, rawY=y}
            segment.points[#segment.points+1] = point
            remember(point)
            token = nextToken()
        end
        current = segment.points[#segment.points]
        segments[#segments+1] = segment
    end
    local protected = {[minX]=true, [maxX]=true, [minY]=true, [maxY]=true}
    local removed = 0
    for _, segment in ipairs(segments) do
        if segment.command == "b" and segment.first then
            local a, b, finish = unpack(segment.points)
            local da, ta = distance(a, segment.first, finish)
            local db, tb = distance(b, segment.first, finish)
            if da <= tolerance and db <= tolerance and ta >= 0 and tb >= ta and tb <= 1
                and not protected[a] and not protected[b] then
                segment.command, segment.original = "l", segment.points
                segment.points = {finish}
                removed = removed + 2
            end
        end
    end
    local output, cursor = {}, 1
    local function append(commandName, points)
        output[#output+1] = commandName
        for _, point in ipairs(points) do
            output[#output+1], output[#output+2] = point.rawX, point.rawY
        end
    end
    while cursor <= #segments do
        local segment = segments[cursor]
        if segment.command ~= "l" or not segment.first then
            append(segment.command, segment.points)
            cursor = cursor + 1
        else
            local run, constraints = {segment.first}, {}
            while cursor <= #segments and segments[cursor].command == "l" do
                local nextSegment = segments[cursor]
                run[#run+1] = nextSegment.points[1]
                constraints[#run] = nextSegment.original or nextSegment.points
                cursor = cursor + 1
            end
            local keep, stack = {[1]=true, [#run]=true}, {{1,#run}}
            while #stack > 0 do
                LineOps.checkCancelled()
                local range = table.remove(stack)
                local a, b = range[1], range[2]
                if b > a + 1 then
                    local split, worst, previous = nil, tolerance, 0
                    for i = a+1, b do
                        for _, point in ipairs(constraints[i]) do
                            local deviation, ratio = distance(point, run[a], run[b])
                            if ratio < previous or ratio < 0 or ratio > 1 then deviation = math.huge end
                            previous = ratio
                            if deviation > worst then worst, split = deviation, math.min(i, b-1) end
                        end
                        if i < b and protected[run[i]] then split = i; break end
                    end
                    if split then
                        keep[split] = true
                        stack[#stack+1], stack[#stack+2] = {a,split}, {split,b}
                    end
                end
            end
            local reduced = {}
            for i = 2, #run do
                if keep[i] then reduced[#reduced+1] = run[i] else removed = removed + 1 end
            end
            append("l", reduced)
        end
    end
    if removed == 0 then return path, 0 end
    return table.concat(output, " "), removed
end

function Points.text(text, tolerance)
    local out, removed = {}, 0
    for _, section in ipairs(LineOps.scanSections(text)) do
        local value = text:sub(section.start, section.finish)
        if section.type == "drawing" then
            local count
            value, count = Points.path(value, tolerance * 2 ^ (section.drawing - 1))
            removed = removed + count
        end
        out[#out+1] = value
    end
    return table.concat(out), removed
end

function Points.main(subs, sel)
    local button, values = aegisub.dialog.display({
        {class="label", label="Simplify Drawing: removes points on nearly straight paths.\nCurved Béziers, corners, extrema and separate contours are preserved.", x=0,y=0,width=2,height=2},
        {class="label", label="Maximum deviation (drawing units at p1):",x=0,y=2,width=1},
        {class="floatedit", name="tolerance", value=0.05,min=0,max=0.25,step=0.01,x=1,y=2,width=1},
    }, {"Simplify", "Cancel"}, {close="Cancel"})
    if button ~= "Simplify" then return sel, false end
    local tolerance = Core.finiteNumber(values.tolerance)
    if not tolerance or tolerance < 0 or tolerance > 0.25 then return sel, false end
    local replacements, total = {}, 0
    for _, index in ipairs(ShapeCore.selectionIndices(subs, sel)) do
        LineOps.checkCancelled()
        local line = subs[index]
        local text, removed = Points.text(line.text, tolerance)
        if removed > 0 then line.text = text; replacements[index] = line; total = total + removed end
    end
    if total == 0 then showMsg("Simplify Drawing: no removable points."); return sel, false end
    LineOps.transaction(subs, "Rhea Signs - Simplify Drawing", function()
        for index, line in pairs(replacements) do LineOps.checkCancelled(); subs[index] = line end
    end)
    showMsg("Simplify Drawing: " .. total .. " points removed.")
    return sel, true
end
return Points
end)()

RheaOps.Shapes = (function()
local function shapeStyles(subs)
  local ctx = RheaOps.TextShape.context(subs)
  local folded = {}
  for name,style in pairs(ctx.styles) do
    if type(name)=="string" then folded[name:lower()] = style end
  end
  return ctx.styles,folded,ctx.shadowScale
end
local function geometryIssue(prefix,style,pivot)
  local angle = tonumber(style.angle) or 0
  for _,tag in ipairs(LineOps.tagCalls(prefix,{"move","org","clip","iclip","t","fr","frz","frx","fry","fax","fay",
      "pbo","r","p","fsc","fscx","fscy","an","a","pos"})) do
    local name = tag.name
    if name == "clip" or name == "iclip" or name == "t" or name == "org" then
      if not pivot then return name end
    elseif not tag.top_level or name == "move" or name == "r" or name == "fsc" then
      return name
    elseif name == "fr" or name == "frz" then
      angle = tonumber(tag.value)
    elseif name == "frx" or name == "fry" or name == "fax" or name == "fay" or name == "pbo" then
      if tonumber(tag.value) ~= 0 then return name end
    end
  end
  if angle ~= 0 then return "frz" end
end
local Unify = (function()
local undoName = "Unify Shape Positions"
local EPSILON = ShapeCore.epsilon
local currentContext = nil
local tr
tr = function(key, fallback, ...)
  return ShapeCore.translate(currentContext, key, fallback, ...)
end
local setContext
setContext = function(context)
  currentContext = context or { }
end
local finite = ShapeCore.finite
local formatNumber = ShapeCore.formatNumber
local copyLine = Rhea.cloneLine
local splitShapeText
splitShapeText = function(text)
  return ShapeCore.splitText(text, tr, "The drawing needs leading tags, including \\pos and \\pN.")
end
local lastNumericTag = ShapeCore.lastNumericTag
local parsePosition
parsePosition = function(prefix)
  return ShapeCore.parsePosition(prefix, tr, "Each line must have exactly one leading \\pos(x,y).")
end
local tokenizePath
tokenizePath = function(path)
  return ShapeCore.tokenizePath(path, tr)
end
local validatePathTokens
validatePathTokens = function(tokens)
  local command, count = nil, 0
  local validGroup
  validGroup = function()
    if not (command) then
      return true
    end
    if command == "c" then
      return count == 0
    end
    if command == "b" then
      return count >= 6 and count % 6 == 0
    end
    if command == "s" then
      return count >= 6 and count % 2 == 0
    end
    return count >= 2 and count % 2 == 0
  end
  for _index_0 = 1, #tokens do
    local token = tokens[_index_0]
    if token.kind == "command" then
      if not (validGroup()) then
        return false
      end
      command, count = token.value, 0
    else
      if not (command) then
        return false
      end
      count = count + 1
    end
  end
  return validGroup()
end
local function mapPath(tokens, mapX, mapY)
  local output, coordinate = { }, 0
  for _index_0 = 1, #tokens do
    local token = tokens[_index_0]
    if token.kind == "command" then
      output[#output + 1] = token.value
      coordinate = 0
    else
      coordinate = coordinate + 1
      local mapper
      if coordinate % 2 == 1 then
        mapper = mapX
      else
        mapper = mapY
      end
      output[#output + 1] = formatNumber(mapper(token.value))
    end
  end
  return table.concat(output, " ")
end
local roundFixed
roundFixed = function(value)
  return math.floor(value * 64 + 0.5)
end
local rebasePath
rebasePath = function(prepared, pivot)
  local factor = 2 ^ (prepared.drawing_scale - 1)
  local screenScaleX = prepared.scale_x / (100 * factor)
  local screenScaleY = prepared.scale_y / (100 * factor)
  local deltaX = roundFixed(prepared.position.x) - roundFixed(pivot.x)
  local deltaY = roundFixed(prepared.position.y) - roundFixed(pivot.y)
  local mapX
  mapX = function(value)
    return (roundFixed(value * screenScaleX) + deltaX) / (64 * screenScaleX)
  end
  local mapY
  mapY = function(value)
    return (roundFixed(value * screenScaleY) + deltaY) / (64 * screenScaleY)
  end
  return mapPath(prepared.tokens, mapX, mapY)
end
local prepareText
prepareText = function(text, style)
  if style == nil then
    style = { }
  end
  local parts, err = splitShapeText(text)
  if not (parts) then
    return nil, err
  end
  local prefix = parts.prefix
  local tag = geometryIssue(prefix,style,true)
  if tag then return nil, tr("sh_unify_err_tag", "\\%s is not supported because the compensation would not have one static pivot.", tag) end
  local position, posErr = parsePosition(prefix)
  if not (position) then
    return nil, posErr
  end
  local drawingScale = lastNumericTag(prefix, "p")
  if not (drawingScale and drawingScale == math.floor(drawingScale) and drawingScale >= 1 and drawingScale <= 10) then
    return nil, tr("sh_err_drawing_scale", "Drawing mode must be \\p1 or higher.")
  end
  local scaleX = lastNumericTag(prefix, "fscx") or finite(style.scale_x) or 100
  local scale_y = lastNumericTag(prefix, "fscy") or finite(style.scale_y) or 100
  if not (scaleX > 0 and scale_y > 0) then
    return nil, tr("sh_err_positive_scale", "\\fscx and \\fscy must be greater than zero.")
  end
  local tokens, tokenErr = tokenizePath(parts.drawing)
  if not (tokens) then
    return nil, tokenErr
  end
  if not (validatePathTokens(tokens)) then
    return nil, tr("sh_err_coordinates", "The drawing has an invalid coordinate count.")
  end
  return {
    tokens = tokens,
    text = tostring(text),
    prefix = prefix,
    drawing = parts.drawing,
    suffix = parts.suffix,
    position = position,
    drawing_scale = drawingScale,
    scale_x = scaleX,
    scale_y = scale_y
  }
end
local replacePosition
replacePosition = function(prefix, position, pattern)
  local replacement = "\\pos(" .. tostring(formatNumber(position.x)) .. "," .. tostring(formatNumber(position.y)) .. ")"
  local mapped, count = prefix:gsub(pattern, replacement)
  if count ~= 1 then
    return nil, tr("sh_unify_err_replace_pos", "The line's \\pos could not be replaced.")
  end
  return mapped
end
local unifyPrepared
unifyPrepared = function(prepared, pivot)
  local factor = 2 ^ (prepared.drawing_scale - 1)
  local dx = (prepared.position.x - pivot.x) * factor * 100 / prepared.scale_x
  local dy = (prepared.position.y - pivot.y) * factor * 100 / prepared.scale_y
  local drawing = prepared.drawing
  if math.abs(dx) >= EPSILON or math.abs(dy) >= EPSILON then
    local err
    drawing, err = rebasePath(prepared, pivot)
    if not (drawing) then
      return nil, err
    end
  end
  local prefix, err = replacePosition(prepared.prefix, pivot, prepared.position.pattern)
  if not (prefix) then
    return nil, err
  end
  return prefix .. drawing .. prepared.suffix
end
local selectionIndices = ShapeCore.selectionIndices
local unifySelection
unifySelection = function(subs, sel, activeLine)
  local indices = selectionIndices(subs, sel)
  if #indices < 2 then
    return nil, tr("sh_unify_err_selection", "Select at least two drawing lines.")
  end
  local styles, stylesFolded = shapeStyles(subs)
  local prepared = { }
  for _index_0 = 1, #indices do
    LineOps.checkCancelled()
    local index = indices[_index_0]
    local line = subs[index]
    local style_name = tostring(line.style or "")
    local style = ShapeCore.styleFor(styles, stylesFolded, style_name)
    if not (style) then
      return nil, tr("sh_err_style", "Line %d: style '%s' was not found.", index, style_name)
    end
    local data, err = prepareText(line.text, style)
    if not (data) then
      return nil, tr("sh_err_line", "Line %d: %s", index, err)
    end
    prepared[#prepared + 1] = {
      index = index,
      line = line,
      data = data
    }
  end
  local reference = prepared[1]
  activeLine = tonumber(activeLine)
  if activeLine then
    for _index_0 = 1, #prepared do
      local item = prepared[_index_0]
      if item.index == activeLine then
        reference = item
        break
      end
    end
  end
  local pivot = {
    x = reference.data.position.x,
    y = reference.data.position.y
  }
  local updates = { }
  for _index_0 = 1, #prepared do
    local item = prepared[_index_0]
    local newText, err = unifyPrepared(item.data, pivot)
    if not (newText) then
      return nil, tr("sh_err_line", "Line %d: %s", item.index, err)
    end
    local line = copyLine(item.line)
    line.text = newText
    updates[#updates + 1] = {
      index = item.index,
      line = line
    }
  end
  for _index_0 = 1, #updates do
    local update = updates[_index_0]
    LineOps.checkCancelled()
    subs[update.index] = update.line
  end
  return {
    selection = sel,
    pivot = pivot,
    count = #updates
  }
end
local main
main = function(subs, sel, activeLine, context)
  setContext(context)
  local result, err = Rhea.Lines.atomic(subs, function() return unifySelection(subs, sel, activeLine) end)
  if not (result) then
    return sel, false, err
  end
  if context and context.undo then
    context.undo("sh_undo_unify", "Rhea Signs: unify shape positions")
  elseif aegisub and aegisub.set_undo_point then
    aegisub.set_undo_point(undoName)
  end
  return result.selection, true, result
end
return {
  setContext = setContext,
  prepareText = prepareText,
  unifyPrepared = unifyPrepared,
  unifySelection = unifySelection,
  main = main
}
end)()
local Perimeter = (function()
local undoName = "Place Shapes on Perimeter"
local EPSILON = ShapeCore.epsilon
local curveTolerance = 0.01
local maxCurveDepth = 18
local cornerEpsilon = 0.00001
local currentContext = nil
local tr
tr = function(key, fallback, ...)
  return ShapeCore.translate(currentContext, key, fallback, ...)
end
local setContext
setContext = function(context)
  currentContext = context or { }
end
local finite = ShapeCore.finite
local formatNumber = ShapeCore.formatNumber
local copyLine = Rhea.cloneLine
local point
point = function(x, y)
  return {
    x = x,
    y = y
  }
end
local samePoint
samePoint = function(a, b, epsilon)
  if epsilon == nil then
    epsilon = EPSILON
  end
  return a and b and math.abs(a.x - b.x) <= epsilon and math.abs(a.y - b.y) <= epsilon
end
local distance
distance = function(a, b)
  local dx, dy = b.x - a.x, b.y - a.y
  return math.sqrt(dx * dx + dy * dy)
end
local normalize
normalize = function(x, y)
  local length = math.sqrt(x * x + y * y)
  if not finite(length) or length <= EPSILON then
    return nil
  end
  return {
    x = x / length,
    y = y / length
  }
end
local atan2 = RheaFoundation.atan2
local splitShapeText
splitShapeText = function(text)
  return ShapeCore.splitText(text, tr, "The drawing needs leading tags with \\pos and \\pN.")
end
local lastNumericTag = ShapeCore.lastNumericTag
local parsePosition
parsePosition = function(prefix)
  return ShapeCore.parsePosition(prefix, tr)
end
local tokenizePath
tokenizePath = function(path)
  return ShapeCore.tokenizePath(path, tr)
end
local commandGroups
commandGroups = function(tokens)
  local groups, current = { }, nil
  for _index_0 = 1, #tokens do
    local token = tokens[_index_0]
    if token.kind == "command" then
      current = {
        command = token.value,
        values = { }
      }
      groups[#groups + 1] = current
    else
      if not (current) then
        return nil, tr("sh_perimeter_err_before_command", "Coordinates appear before the first drawing command.")
      end
      current.values[#current.values + 1] = token.value
    end
  end
  return groups
end
local lineSegment
lineSegment = function(a, b)
  return {
    kind = "line",
    p0 = a,
    p1 = b
  }
end
local cubicSegment
cubicSegment = function(a, b, c, d)
  return {
    kind = "cubic",
    p0 = a,
    p1 = b,
    p2 = c,
    p3 = d
  }
end
local parseContours
parseContours = function(path)
  local tokens, tokenErr = tokenizePath(path)
  if not (tokens) then
    return nil, tokenErr
  end
  local groups, groupErr = commandGroups(tokens)
  if not (groups) then
    return nil, groupErr
  end
  local contours, current, currentPoint = { }, nil, nil
  local finishContour
  finishContour = function()
    if not (current) then
      return
    end
    if current.closed and currentPoint and not samePoint(currentPoint, current.start) then
      current.segments[#current.segments + 1] = lineSegment(currentPoint, current.start)
    end
    contours[#contours + 1] = current
    current, currentPoint = nil, nil
  end
  for _index_0 = 1, #groups do
    local group = groups[_index_0]
    local command, values = group.command, group.values
    if command == "m" or command == "n" then
      if #values ~= 2 then
        return nil, tr("sh_perimeter_err_move_pair", "Each %s command must contain exactly one coordinate pair.", command)
      end
      finishContour()
      currentPoint = point(values[1], values[2])
      current = {
        start = currentPoint,
        segments = { },
        closed = command == "m"
      }
    elseif command == "l" then
      if not (current and currentPoint) then
        return nil, tr("sh_perimeter_err_line_start", "An l command appears before the initial m command.")
      end
      if not (#values >= 2 and #values % 2 == 0) then
        return nil, tr("sh_perimeter_err_line_pairs", "The l command requires coordinate pairs.")
      end
      for index = 1, #values, 2 do
        local nextPoint = point(values[index], values[index + 1])
        if not (samePoint(currentPoint, nextPoint)) then
          current.segments[#current.segments + 1] = lineSegment(currentPoint, nextPoint)
        end
        currentPoint = nextPoint
      end
    elseif command == "b" then
      if not (current and currentPoint) then
        return nil, tr("sh_perimeter_err_bezier_start", "A b command appears before the initial m command.")
      end
      if not (#values >= 6 and #values % 6 == 0) then
        return nil, tr("sh_perimeter_err_bezier_groups", "The b command requires groups of six coordinates.")
      end
      for index = 1, #values, 6 do
        local controlA = point(values[index], values[index + 1])
        local controlB = point(values[index + 2], values[index + 3])
        local nextPoint = point(values[index + 4], values[index + 5])
        current.segments[#current.segments + 1] = cubicSegment(currentPoint, controlA, controlB, nextPoint)
        currentPoint = nextPoint
      end
    else
      return nil, tr("sh_perimeter_err_spline", "Spline commands s/p/c must first be converted to lines or b Beziers.")
    end
  end
  finishContour()
  if #contours == 0 then
    return nil, tr("sh_perimeter_err_no_contour", "No valid contour was found.")
  end
  return contours
end
local newBounds
newBounds = function()
  return {
    l = math.huge,
    t = math.huge,
    r = -math.huge,
    b = -math.huge
  }
end
local includePoint
includePoint = function(bounds, p)
  bounds.l = math.min(bounds.l, p.x)
  bounds.t = math.min(bounds.t, p.y)
  bounds.r = math.max(bounds.r, p.x)
  bounds.b = math.max(bounds.b, p.y)
end
local cubicPoint
cubicPoint = function(segment, t)
  return RheaFoundation.bezierPoint(t, segment.p0, segment.p1, segment.p2, segment.p3)
end
local cubicDerivative
cubicDerivative = function(segment, t)
  return RheaFoundation.bezierDerivative(t, segment.p0, segment.p1, segment.p2, segment.p3)
end
local quadraticRoots
quadraticRoots = function(a, b, c)
  local roots = { }
  if math.abs(a) < EPSILON then
    if math.abs(b) >= EPSILON then
      roots[1] = -c / b
    end
    return roots
  end
  local discriminant = b * b - 4 * a * c
  if discriminant < 0 then
    return roots
  end
  local root = math.sqrt(math.max(0, discriminant))
  roots[#roots + 1] = (-b - root) / (2 * a)
  if root > EPSILON then
    roots[#roots + 1] = (-b + root) / (2 * a)
  end
  return roots
end
local cubicExtrema
cubicExtrema = function(p0, p1, p2, p3)
  local a = -p0 + 3 * p1 - 3 * p2 + p3
  local b = 3 * p0 - 6 * p1 + 3 * p2
  local c = -3 * p0 + 3 * p1
  return quadraticRoots(3 * a, 2 * b, c)
end
local includeSegmentBounds
includeSegmentBounds = function(bounds, segment)
  includePoint(bounds, segment.p0)
  if segment.kind == "line" then
    includePoint(bounds, segment.p1)
    return
  end
  includePoint(bounds, segment.p3)
  local _list_0 = cubicExtrema(segment.p0.x, segment.p1.x, segment.p2.x, segment.p3.x)
  for _index_0 = 1, #_list_0 do
    local t = _list_0[_index_0]
    if t > EPSILON and t < 1 - EPSILON then
      includePoint(bounds, cubicPoint(segment, t))
    end
  end
  local _list_1 = cubicExtrema(segment.p0.y, segment.p1.y, segment.p2.y, segment.p3.y)
  for _index_0 = 1, #_list_1 do
    local t = _list_1[_index_0]
    if t > EPSILON and t < 1 - EPSILON then
      includePoint(bounds, cubicPoint(segment, t))
    end
  end
end
local pathBounds
pathBounds = function(contours)
  local bounds = newBounds()
  for _index_0 = 1, #contours do
    local contour = contours[_index_0]
    local _list_0 = contour.segments
    for _index_1 = 1, #_list_0 do
      local segment = _list_0[_index_1]
      includeSegmentBounds(bounds, segment)
    end
  end
  if bounds.l == math.huge then
    return nil
  end
  bounds.width = bounds.r - bounds.l
  bounds.height = bounds.b - bounds.t
  return bounds
end
local alignmentFactors
alignmentFactors = function(alignment)
  alignment = tonumber(alignment)
  if not (alignment and alignment >= 1 and alignment <= 9) then
    return nil
  end
  local ax
  if alignment == 1 or alignment == 4 or alignment == 7 then
    ax = 0
  elseif alignment == 2 or alignment == 5 or alignment == 8 then
    ax = 0.5
  else
    ax = 1
  end
  local ay
  if alignment >= 7 then
    ay = 0
  elseif alignment >= 4 then
    ay = 0.5
  else
    ay = 1
  end
  return ax, ay
end
local transformSegment
transformSegment = function(segment, map)
  if segment.kind == "line" then
    return lineSegment(map(segment.p0), map(segment.p1))
  else
    return cubicSegment(map(segment.p0), map(segment.p1), map(segment.p2), map(segment.p3))
  end
end
local transformContours
transformContours = function(contours, transform)
  local map = transform.map or function(p)
    return point(transform.ox + p.x * transform.sx, transform.oy + p.y * transform.sy)
  end
  local output = { }
  for _index_0 = 1, #contours do
    local contour = contours[_index_0]
    local mapped = {
      start = map(contour.start),
      closed = contour.closed,
      segments = { }
    }
    local _list_0 = contour.segments
    for _index_1 = 1, #_list_0 do
      local segment = _list_0[_index_1]
      mapped.segments[#mapped.segments + 1] = transformSegment(segment, map)
    end
    output[#output + 1] = mapped
  end
  return output
end
local prepareShape
prepareShape = function(text, style)
  if style == nil then
    style = { }
  end
  local parts, partsErr = splitShapeText(text)
  if not (parts) then
    return nil, partsErr
  end
  local prefix = parts.prefix
  local tag = geometryIssue(prefix,style)
  if tag then return nil, tr("sh_perimeter_err_tag", "\\%s is not supported in input geometry.", tag) end
  prefix = LineOps.removeTagCalls(prefix,{"fr","frz"})
  local position, posErr = parsePosition(prefix)
  if not (position) then
    return nil, posErr
  end
  local drawingScale = lastNumericTag(prefix, "p")
  if not (drawingScale and drawingScale == math.floor(drawingScale) and drawingScale >= 1 and drawingScale <= 10) then
    return nil, tr("sh_err_drawing_scale", "Drawing mode must be \\p1 or higher.")
  end
  local scaleX = lastNumericTag(prefix, "fscx") or finite(style.scale_x) or 100
  local scale_y = lastNumericTag(prefix, "fscy") or finite(style.scale_y) or 100
  if not (scaleX > 0 and scale_y > 0) then
    return nil, tr("sh_err_positive_scale", "\\fscx and \\fscy must be greater than zero.")
  end
  local alignment = AssContext.alignment(prefix,style)
  local ax, ay = alignmentFactors(alignment)
  if not (ax and ay) then
    return nil, tr("sh_perimeter_err_alignment", "An effective \\an1..\\an9 could not be determined.")
  end
  local contours, contourErr = parseContours(parts.drawing)
  if not (contours) then
    return nil, contourErr
  end
  local rawBounds = pathBounds(contours)
  if not (rawBounds and rawBounds.width > EPSILON and rawBounds.height > EPSILON) then
    return nil, tr("sh_perimeter_err_extent", "The drawing has no geometric extent.")
  end
  local factor = 2 ^ (drawingScale - 1)
  local sx, sy = scaleX / (100 * factor), scale_y / (100 * factor)
  local width, height = rawBounds.width, rawBounds.height
  if ax ~= 0 or ay ~= 0 then
    local box = Core.copy(rawBounds)
    for _, contour in ipairs(contours) do
      for _, seg in ipairs(contour.segments) do
        if seg.kind == "cubic" then
          includePoint(box, seg.p1)
          includePoint(box, seg.p2)
        end
      end
    end
    width, height = box.r - box.l, box.b - box.t
  end
  local transform = {
    sx = sx,
    sy = sy,
    ox = position.x - width * sx * ax,
    oy = position.y - height * sy * ay
  }
  local screenContours = transformContours(contours, transform)
  local screenBounds = {
    l = transform.ox + rawBounds.l * sx, r = transform.ox + rawBounds.r * sx,
    t = transform.oy + rawBounds.t * sy, b = transform.oy + rawBounds.b * sy,
    width = rawBounds.width * sx, height = rawBounds.height * sy
  }
  return {
    text = tostring(text),
    prefix = prefix,
    drawing = parts.drawing,
    suffix = parts.suffix,
    position = position,
    alignment = alignment,
    drawing_scale = drawingScale,
    scale_x = scaleX,
    scale_y = scale_y,
    contours = contours,
    raw_bounds = rawBounds,
    screen_contours = screenContours,
    screen_bounds = screenBounds
  }
end
local lerpPoint
lerpPoint = function(a, b, t)
  return point(a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t)
end
local splitCubic
splitCubic = function(segment)
  local p01 = lerpPoint(segment.p0, segment.p1, 0.5)
  local p12 = lerpPoint(segment.p1, segment.p2, 0.5)
  local p23 = lerpPoint(segment.p2, segment.p3, 0.5)
  local p012 = lerpPoint(p01, p12, 0.5)
  local p123 = lerpPoint(p12, p23, 0.5)
  local middle = lerpPoint(p012, p123, 0.5)
  return cubicSegment(segment.p0, p01, p012, middle), cubicSegment(middle, p123, p23, segment.p3)
end
local flattenCubic
flattenCubic = function(segment, tolerance)
  if tolerance == nil then
    tolerance = curveTolerance
  end
  local samples = {
    {
      t = 0,
      p = segment.p0
    }
  }
  local recurse
  recurse = function(curve, t0, t1, depth)
    local chord = distance(curve.p0, curve.p3)
    local polygon = distance(curve.p0, curve.p1) + distance(curve.p1, curve.p2) + distance(curve.p2, curve.p3)
    if depth >= maxCurveDepth or polygon - chord <= tolerance then
      samples[#samples + 1] = {
        t = t1,
        p = curve.p3
      }
      return
    end
    local left, right = splitCubic(curve)
    local middle = (t0 + t1) * 0.5
    recurse(left, t0, middle, depth + 1)
    return recurse(right, middle, t1, depth + 1)
  end
  recurse(segment, 0, 1, 0)
  return samples
end
local segmentStartTangent
segmentStartTangent = function(segment)
  if segment.kind == "line" then
    return normalize(segment.p1.x - segment.p0.x, segment.p1.y - segment.p0.y)
  end
  local tangent = cubicDerivative(segment, 0)
  return normalize(tangent.x, tangent.y) or normalize(segment.p3.x - segment.p0.x, segment.p3.y - segment.p0.y)
end
local segmentEndTangent
segmentEndTangent = function(segment)
  if segment.kind == "line" then
    return normalize(segment.p1.x - segment.p0.x, segment.p1.y - segment.p0.y)
  end
  local tangent = cubicDerivative(segment, 1)
  return normalize(tangent.x, tangent.y) or normalize(segment.p3.x - segment.p0.x, segment.p3.y - segment.p0.y)
end
local buildArc
buildArc = function(contour)
  if not (contour.closed) then
    return nil, tr("sh_perimeter_err_closed", "The perimeter contour must be closed.")
  end
  if #contour.segments == 0 then
    return nil, tr("sh_perimeter_err_segments", "The perimeter contour has no segments.")
  end
  local pieces, starts, total = { }, { }, 0
  for index, segment in ipairs(contour.segments) do
    starts[index] = total
    if segment.kind == "line" then
      local length = distance(segment.p0, segment.p1)
      if length > EPSILON then
        pieces[#pieces + 1] = {
          kind = "line",
          segment = segment,
          start = total,
          length = length,
          p0 = segment.p0,
          p1 = segment.p1
        }
        total = total + length
      end
    else
      local samples = flattenCubic(segment)
      for sampleIndex = 2, #samples do
        local a, b = samples[sampleIndex - 1], samples[sampleIndex]
        local length = distance(a.p, b.p)
        if length > EPSILON then
          pieces[#pieces + 1] = {
            kind = "cubic",
            segment = segment,
            t0 = a.t,
            t1 = b.t,
            start = total,
            length = length,
            p0 = a.p,
            p1 = b.p
          }
          total = total + length
        end
      end
    end
  end
  if not finite(total) or total <= EPSILON then
    return nil, tr("sh_perimeter_err_zero_length", "The perimeter contour has zero length.")
  end
  local boundaries = { }
  local count = #contour.segments
  for index, segment in ipairs(contour.segments) do
    local previous = contour.segments[((index - 2) % count) + 1]
    local incoming = segmentEndTangent(previous)
    local outgoing = segmentStartTangent(segment)
    boundaries[#boundaries + 1] = {
      distance = starts[index],
      point = segment.p0,
      incoming = incoming,
      outgoing = outgoing
    }
  end
  return {
    contour = contour,
    pieces = pieces,
    boundaries = boundaries,
    length = total
  }
end
local arcArea
arcArea = function(arc)
  local points = { }
  points[#points + 1] = arc.pieces[1].p0
  local _list_0 = arc.pieces
  for _index_0 = 1, #_list_0 do
    local piece = _list_0[_index_0]
    points[#points + 1] = piece.p1
  end
  local area = 0
  for index, a in ipairs(points) do
    local b = points[(index % #points) + 1]
    area = area + (a.x * b.y - b.x * a.y)
  end
  return area * 0.5
end
local arcPoints
arcPoints = function(arc)
  local points = {
    arc.pieces[1].p0
  }
  local _list_0 = arc.pieces
  for _index_0 = 1, #_list_0 do
    local piece = _list_0[_index_0]
    points[#points + 1] = piece.p1
  end
  return points
end
local arcBounds
arcBounds = function(arc)
  local bounds = newBounds()
  local _list_0 = arcPoints(arc)
  for _index_0 = 1, #_list_0 do
    local p = _list_0[_index_0]
    includePoint(bounds, p)
  end
  return bounds
end
local pointOnSegment
pointOnSegment = function(p, a, b)
  local dx, dy = b.x - a.x, b.y - a.y
  local cross = dx * (p.y - a.y) - dy * (p.x - a.x)
  if math.abs(cross) > cornerEpsilon * math.max(1, math.abs(dx) + math.abs(dy)) then
    return false
  end
  local dot = (p.x - a.x) * dx + (p.y - a.y) * dy
  return dot >= -cornerEpsilon and dot <= dx * dx + dy * dy + cornerEpsilon
end
local pointInArc
pointInArc = function(p, arc)
  local points = arcPoints(arc)
  local inside = false
  for index = 1, #points - 1 do
    local a, b = points[index], points[index + 1]
    if pointOnSegment(p, a, b) then
      return -1
    end
    if (a.y > p.y) ~= (b.y > p.y) then
      local crossingX = a.x + (p.y - a.y) * (b.x - a.x) / (b.y - a.y)
      if crossingX > p.x then
        inside = not inside
      end
    end
  end
  if not samePoint(points[#points], points[1]) then
    local a, b = points[#points], points[1]
    if pointOnSegment(p, a, b) then
      return -1
    end
    if (a.y > p.y) ~= (b.y > p.y) then
      local crossingX = a.x + (p.y - a.y) * (b.x - a.x) / (b.y - a.y)
      if crossingX > p.x then
        inside = not inside
      end
    end
  end
  if inside then
    return 1
  else
    return 0
  end
end
local arcContains
arcContains = function(outer, inner)
  if not finite(outer.area) or not finite(inner.area) or math.abs(outer.area) <= math.abs(inner.area) + EPSILON then
    return false
  end
  if inner.bounds.l < outer.bounds.l - cornerEpsilon or inner.bounds.t < outer.bounds.t - cornerEpsilon then
    return false
  end
  if inner.bounds.r > outer.bounds.r + cornerEpsilon or inner.bounds.b > outer.bounds.b + cornerEpsilon then
    return false
  end
  local strictlyInside = false
  local _list_0 = arcPoints(inner)
  for _index_0 = 1, #_list_0 do
    local p = _list_0[_index_0]
    local state = pointInArc(p, outer)
    if state == 0 then
      return false
    end
    if state == 1 then
      strictlyInside = true
    end
  end
  return strictlyInside
end
local outerArcs
outerArcs = function(contours, includeHoles)
  if includeHoles == nil then
    includeHoles = false
  end
  local arcs = { }
  for source_index, contour in ipairs(contours) do
    if contour.closed then
      local arc = buildArc(contour)
      if arc then
        arc.area = arcArea(arc)
        arc.bounds = arcBounds(arc)
        arc.source_index = source_index
        arcs[#arcs + 1] = arc
      end
    end
  end
  if #arcs == 0 then
    return nil, tr("sh_perimeter_err_base_closed", "The base shape contains no usable closed contour.")
  end
  local selected = { }
  for _index_0 = 1, #arcs do
    LineOps.checkCancelled()
    local candidate = arcs[_index_0]
    local containers, outsideWinding = 0, 0
    for _index_1 = 1, #arcs do
      local container = arcs[_index_1]
      if container ~= candidate and arcContains(container, candidate) then
        containers = containers + 1
        outsideWinding = outsideWinding + (container.area > 0 and 1 or -1)
      end
    end
    local ownWinding = candidate.area > 0 and 1 or -1
    local insideWinding = outsideWinding + ownWinding
    candidate.depth = containers
    candidate.visible_boundary = (outsideWinding == 0) ~= (insideWinding == 0)
    candidate.is_hole = candidate.visible_boundary and outsideWinding ~= 0 and insideWinding == 0
    if candidate.visible_boundary and (includeHoles or not candidate.is_hole) then
      selected[#selected + 1] = candidate
    end
  end
  if #selected == 0 then
    return nil, tr("sh_perimeter_err_visible", "The base shape contains no usable visible perimeter.")
  end
  return selected
end
local outerArc
outerArc = function(contours)
  local arcs, arcsErr = outerArcs(contours)
  if not (arcs) then
    return nil, arcsErr
  end
  local best, bestArea = nil, -math.huge
  for _index_0 = 1, #arcs do
    local arc = arcs[_index_0]
    local area = math.abs(arc.area)
    if area > bestArea then
      best, bestArea = arc, area
    end
  end
  return best
end
local cornerTangent
cornerTangent = function(incoming, outgoing)
  if not (incoming and outgoing) then
    return outgoing or incoming
  end
  local bisector = normalize(incoming.x + outgoing.x, incoming.y + outgoing.y)
  return bisector or outgoing
end
local arcPoint
arcPoint = function(arc, target)
  local length = arc.length
  target = target % length
  local boundaries = arc.boundaries
  local left, right = 1, #boundaries
  if length - target > cornerEpsilon then
    while left < right do
      local mid = math.floor((left + right) / 2)
      if target - boundaries[mid].distance > cornerEpsilon then left = mid + 1 else right = mid end
    end
  end
  local boundary = boundaries[left]
  if math.abs(target - boundary.distance) <= cornerEpsilon or length - target <= cornerEpsilon then
    return {
      point = boundary.point,
      tangent = cornerTangent(boundary.incoming, boundary.outgoing),
      distance = target,
      corner = true
    }
  end
  local low, high = 1, #arc.pieces
  while low < high do
    local middle = math.floor((low + high) * 0.5)
    local piece = arc.pieces[middle]
    if target >= piece.start + piece.length then
      low = middle + 1
    else
      high = middle
    end
  end
  local piece = arc.pieces[low]
  local ratio = math.max(0, math.min(1, (target - piece.start) / piece.length))
  if piece.kind == "line" then
    local tangent = normalize(piece.p1.x - piece.p0.x, piece.p1.y - piece.p0.y)
    return {
      point = lerpPoint(piece.p0, piece.p1, ratio),
      tangent = tangent,
      distance = target,
      corner = false
    }
  end
  local t = piece.t0 + (piece.t1 - piece.t0) * ratio
  local position = cubicPoint(piece.segment, t)
  local derivative = cubicDerivative(piece.segment, t)
  local tangent = normalize(derivative.x, derivative.y) or normalize(piece.p1.x - piece.p0.x, piece.p1.y - piece.p0.y)
  return {
    point = position,
    tangent = tangent,
    distance = target,
    corner = false,
    t = t
  }
end
local selectionIndices = ShapeCore.selectionIndices
local function margins(text,style,factor)
  local bx,by = style.outline or 0,style.outline or 0
  local sx,sy = style.shadow or 0,style.shadow or 0
  local blur,be = 0,0
  for _,tag in ipairs(LineOps.tagCalls(text,{"bord","xbord","ybord","shad","xshad","yshad","blur","be"})) do
    local name,v = tag.name,finite(tag.value)
    if not v then return nil,"Use numeric values for border, shadow and blur." end
    if name == "bord" then bx,by = v,v
    elseif name == "xbord" then bx = v
    elseif name == "ybord" then by = v
    elseif name == "shad" then sx,sy = v,v
    elseif name == "xshad" then sx = v
    elseif name == "yshad" then sy = v
    elseif name == "blur" then blur = v
    else be = v end
  end
  sx,sy = sx*factor,sy*factor
  local pad = math.max(0,bx,by)*factor+math.ceil(4*math.max(blur,0)+math.max(be,0)*factor)
  return {left=pad+math.max(0,-sx),top=pad+math.max(0,-sy),w=2*pad+math.abs(sx),h=2*pad+math.abs(sy),shadowX=sx,shadowY=sy}
end
local prepareLine
prepareLine = function(line, index, styles, folded, factor)
  local style_name = tostring(line.style or "")
  local style = ShapeCore.styleFor(styles, folded, style_name)
  if not (style) then
    return nil, tr("sh_err_style", "Line %d: style '%s' was not found.", index, style_name)
  end
  local shape, err = prepareShape(line.text, style)
  if shape and factor then
    shape.pad,err = margins(shape.prefix,style,factor)
    if not shape.pad then return nil,err end
  end
  if not (shape) then
    return nil, tr("sh_err_line", "Line %d: %s", index, err)
  end
  return {
    index = index,
    line = line,
    shape = shape
  }
end
local extendBounds
extendBounds = function(target, source)
  target.l = math.min(target.l, source.l)
  target.t = math.min(target.t, source.t)
  target.r = math.max(target.r, source.r)
  target.b = math.max(target.b, source.b)
end
local analyzeSelection
analyzeSelection = function(subs, sel)
  local indices = selectionIndices(subs, sel)
  if #indices < 2 then
    return nil, tr("sh_perimeter_err_selection", "Select the base shape first, followed by at least one unit.")
  end
  local styles, folded, factor = shapeStyles(subs)
  local base, baseErr = prepareLine(subs[indices[1]], indices[1], styles, folded)
  if not (base) then
    return nil, baseErr
  end
  local allArcs, arcsErr = outerArcs(base.shape.screen_contours, true)
  if not (allArcs) then
    return nil, tr("sh_perimeter_err_base_line", "Base line %d: %s", indices[1], arcsErr)
  end
  local arcs, holes = { }, { }
  for _index_0 = 1, #allArcs do
    local arc = allArcs[_index_0]
    if arc.is_hole then
      holes[#holes + 1] = arc
    else
      arcs[#arcs + 1] = arc
    end
  end
  if #arcs == 0 then
    return nil, tr("sh_perimeter_err_base_exterior", "Base line %d contains no usable exterior contour.", indices[1])
  end
  local groups, order = { }, { }
  for offset = 2, #indices do
    LineOps.checkCancelled()
    local index = indices[offset]
    local item, itemErr = prepareLine(subs[index], index, styles, folded, factor)
    if not (item) then
      return nil, itemErr
    end
    local position = item.shape.position
    local key = tostring(formatNumber(position.x)) .. ":" .. tostring(formatNumber(position.y))
    local group = groups[key]
    if not (group) then
      group = {
        key = key,
        position = {
          x = position.x,
          y = position.y
        },
        lines = { },
        bounds = newBounds()
      }
      groups[key] = group
      order[#order + 1] = group
    end
    if not (math.abs(position.x - group.position.x) <= EPSILON and math.abs(position.y - group.position.y) <= EPSILON) then
      return nil, tr("sh_perimeter_err_shared_pos", "All layers in a unit must share exactly the same \\pos.")
    end
    group.lines[#group.lines + 1] = item
    extendBounds(group.bounds, item.shape.screen_bounds)
  end
  if #order == 0 then
    return nil, tr("sh_perimeter_err_no_units", "No units were detected after the base shape.")
  end
  local patternWidth = 0
  for _index_0 = 1, #order do
    local group = order[_index_0]
    group.min_x = group.bounds.l - group.position.x
    group.max_x = group.bounds.r - group.position.x
    group.width = group.max_x - group.min_x
    group.height = group.bounds.b - group.bounds.t
    if not finite(group.width) or group.width <= EPSILON then
      return nil, tr("sh_perimeter_err_zero_width", "A unit has zero visible width.")
    end
    patternWidth = patternWidth + group.width
  end
  local perimeterLength, allPerimeterLength = 0, 0
  for _index_0 = 1, #arcs do
    local arc = arcs[_index_0]
    perimeterLength = perimeterLength + arc.length
  end
  for _index_0 = 1, #allArcs do
    local arc = allArcs[_index_0]
    allPerimeterLength = allPerimeterLength + arc.length
  end
  return {
    indices = indices,
    base = base,
    arc = arcs[1],
    arcs = arcs,
    all_arcs = allArcs,
    holes = holes,
    perimeter_length = perimeterLength,
    all_perimeter_length = allPerimeterLength,
    units = order,
    pattern_width = patternWidth,
    template_indices = (function()
      local _accum_0 = { }
      local _len_0 = 1
      for index = 2, #indices do
        _accum_0[_len_0] = indices[index]
        _len_0 = _len_0 + 1
      end
      return _accum_0
    end)()
  }
end
local defaultPattern
defaultPattern = function(analysis)
  local pattern = { }
  for index = 1, #analysis.units do
    pattern[#pattern + 1] = index
  end
  return pattern
end
local patternLabel
patternLabel = function(pattern)
  return table.concat(pattern, " -> ")
end
local patternWidth
patternWidth = function(analysis, pattern)
  if not (pattern and #pattern > 0) then
    return nil, tr("sh_perimeter_err_empty_period", "The period cannot be empty.")
  end
  local width = 0
  for _index_0 = 1, #pattern do
    local unitIndex = pattern[_index_0]
    if not (unitIndex == math.floor(unitIndex) and analysis.units[unitIndex]) then
      return nil, tr("sh_perimeter_err_invalid_unit", "The period contains an invalid unit.")
    end
    width = width + analysis.units[unitIndex].width
  end
  return width
end
local perimeterArcs
perimeterArcs = function(analysis, includeHoles)
  if includeHoles == nil then
    includeHoles = false
  end
  if includeHoles and analysis.all_arcs then
    return analysis.all_arcs
  else
    return analysis.arcs or {
      analysis.arc
    }
  end
end
local automaticCycles
automaticCycles = function(analysis, pattern, includeHoles)
  if includeHoles == nil then
    includeHoles = false
  end
  if not (pattern) then
    pattern = defaultPattern(analysis)
  end
  local width, widthErr = patternWidth(analysis, pattern)
  if not (width) then
    return nil, widthErr
  end
  local arcs = perimeterArcs(analysis, includeHoles)
  local cycles
  do
    local _accum_0 = { }
    local _len_0 = 1
    for _index_0 = 1, #arcs do
      local arc = arcs[_index_0]
      _accum_0[_len_0] = math.max(1, math.floor(arc.length / width + 0.5))
      _len_0 = _len_0 + 1
    end
    cycles = _accum_0
  end
  if #cycles == 1 then
    return cycles[1]
  else
    return cycles
  end
end
local buildPatternOptions
buildPatternOptions = function(analysis)
  local count = #analysis.units
  local items, patterns = {}, {}
  local function addPattern(pattern)
    local label = patternLabel(pattern)
    if patterns[label] then return end
    items[#items + 1] = label
    patterns[label] = pattern
  end
  for _, direction in ipairs({1, -1}) do
    for shift = 0, count - 1 do
      LineOps.checkCancelled()
      local pattern = {}
      for offset = 0, count - 1 do
        pattern[#pattern + 1] = ((shift + direction * offset) % count) + 1
      end
      addPattern(pattern)
    end
  end
  if count > 2 then
    local pattern = defaultPattern(analysis)
    for index = count - 1, 2, -1 do
      pattern[#pattern + 1] = index
    end
    addPattern(pattern)
  end
  for unitIndex = 1, count do
    addPattern({
      unitIndex
    })
  end
  local customLabel = tr("sh_perimeter_custom", "Custom...")
  items[#items + 1] = customLabel
  return items, patterns, customLabel
end
local customPatternDialog
customPatternDialog = function(analysis)
    local sequence = {}
    for i = 1, #analysis.units do sequence[i] = tostring(i) end
    local gui = {
        {class = "label", label = tr("sh_perimeter_sequence_hint", "Enter unit numbers separated by spaces or commas; they repeat in this order."), x = 0, y = 0, width = 40, height = 2},
        {class = "textbox", name = "pattern", text = table.concat(sequence, ", "), x = 0, y = 2, width = 40, height = 5},
    }
    local apply, cancel = tr("sh_apply", "Apply"), tr("sh_cancel", "Cancel")
    while true do
        local button, values = aegisub.dialog.display(gui, {apply, cancel}, {ok = apply, close = cancel})
        if button ~= apply then return nil end
        RheaFoundation.retainDialog(gui, values)
        local pattern, invalid = {}, false
        for value in tostring(values.pattern or ""):gmatch("[^,%s]+") do
            local index = Core.finiteNumber(value)
            if not index or index ~= math.floor(index) or not analysis.units[index] then invalid = true; break end
            pattern[#pattern + 1] = index
        end
        if not invalid and #pattern > 0 then return pattern end
        showMsg(tr("sh_perimeter_err_period_length", "Enter unit numbers from 1 to %d.", #analysis.units))
    end
end
local buildLayout
buildLayout = function(analysis, cycles, pattern, includeHoles)
  if includeHoles == nil then
    includeHoles = false
  end
  if not (pattern) then
    pattern = defaultPattern(analysis)
  end
  local width, widthErr = patternWidth(analysis, pattern)
  if not (width) then
    return nil, widthErr
  end
  local units = analysis.units
  local arcs = perimeterArcs(analysis, includeHoles)
  local placements, gaps, cycleCounts, totalCount = { }, { }, { }, 0
  for arcIndex, arc in ipairs(arcs) do
    local arcCycles
    if type(cycles) == "table" then
      arcCycles = Core.finiteNumber(cycles[arcIndex])
    else
      arcCycles = Core.finiteNumber(cycles)
    end
    if not (arcCycles and arcCycles == math.floor(arcCycles) and arcCycles >= 1) then
      return nil, tr("sh_perimeter_err_cycles", "The repetition count for contour %d is invalid.", arcIndex)
    end
    local count = #pattern * arcCycles
    if totalCount+count > 10000 then return nil,"More than 10,000 copies would be needed. Increase the template width." end
    local gap = (arc.length - width * arcCycles) / count
    local first = units[pattern[1]]
    local startDistance = -first.min_x + gap * 0.5
    local cursor = startDistance
    for placementIndex = 1, count do
      LineOps.checkCancelled()
      local patternIndex = ((placementIndex - 1) % #pattern) + 1
      local nextPatternIndex = (patternIndex % #pattern) + 1
      local unitIndex = pattern[patternIndex]
      local nextIndex = pattern[nextPatternIndex]
      local unit, nextUnit = units[unitIndex], units[nextIndex]
      local sample = arcPoint(arc, cursor)
      if not (sample and sample.tangent) then
        return nil, tr("sh_perimeter_err_tangent", "A tangent could not be calculated for contour %d.", arcIndex)
      end
      local angle = -atan2(sample.tangent.y, sample.tangent.x) * 180 / math.pi
      placements[#placements + 1] = {
        unit = unit,
        unit_index = unitIndex,
        point = sample.point,
        tangent = sample.tangent,
        angle = angle,
        distance = sample.distance,
        corner = sample.corner,
        arc_index = arcIndex
      }
      local advance = unit.max_x - nextUnit.min_x + gap
      if not finite(advance) or advance <= EPSILON then
        return nil, tr("sh_perimeter_err_advance", "Contour %d has too many repetitions: the advance between units is no longer positive.", arcIndex)
      end
      cursor = cursor + advance
    end
    local expected = startDistance + arc.length
    if math.abs(cursor - expected) > 0.001 then
      return nil, tr("sh_perimeter_err_closure", "Pattern closure does not match contour %d.", arcIndex)
    end
    gaps[arcIndex] = gap
    cycleCounts[arcIndex] = arcCycles
    totalCount = totalCount + count
  end
  local gap
  if #gaps == 1 then
    gap = gaps[1]
  else
    gap = nil
  end
  local normalizedCycles
  if #cycleCounts == 1 then
    normalizedCycles = cycleCounts[1]
  else
    normalizedCycles = cycleCounts
  end
  return {
    placements = placements,
    gap = gap,
    gaps = gaps,
    cycles = normalizedCycles,
    count = totalCount,
    pattern = Core.copy(pattern),
    pattern_width = width
  }
end
local replacePosition
replacePosition = function(prefix, shape, position)
  local replacement = "\\pos(" .. tostring(formatNumber(position.x)) .. "," .. tostring(formatNumber(position.y)) .. ")"
  local mapped, count = prefix:gsub(shape.position.pattern, replacement)
  if count ~= 1 then
    return nil, tr("sh_perimeter_err_replace_pos", "A layer's \\pos could not be replaced.")
  end
  return mapped
end
local placeText
placeText = function(shape, placement)
  local prefix, err = replacePosition(shape.prefix, shape, placement.point)
  if not (prefix) then
    return nil, err
  end
  local angle = placement.angle % 360
  if angle > 180 then
    angle = angle - 360
  end
  local rotation = "\\frz" .. tostring(formatNumber(angle))
  if angle~=0 and shape.pad and (shape.pad.shadowX~=0 or shape.pad.shadowY~=0) then
    rotation = rotation.."\\org("..formatNumber(placement.point.x+shape.pad.shadowX)..","..formatNumber(placement.point.y+shape.pad.shadowY)..")"
  end
  local count
  prefix, count = prefix:gsub("^{", "{" .. tostring(rotation), 1)
  if count ~= 1 then
    return nil, tr("sh_perimeter_err_rotation", "A layer's rotation could not be inserted.")
  end
  return prefix .. shape.drawing .. shape.suffix
end
local buildOutput
buildOutput = function(analysis, cycles, pattern, includeHoles)
  if includeHoles == nil then
    includeHoles = false
  end
  local layout, layoutErr = buildLayout(analysis, cycles, pattern, includeHoles)
  if not (layout) then
    return nil, layoutErr
  end
  local lines,bytes = {},0
  local _list_1 = layout.placements
  for _index_0 = 1, #_list_1 do
    local placement = _list_1[_index_0]
    local _list_2 = placement.unit.lines
    for _index_1 = 1, #_list_2 do
      local item = _list_2[_index_1]
      LineOps.checkCancelled()
      local text, textErr = placeText(item.shape, placement)
      if not (text) then
        return nil, tr("sh_perimeter_err_template", "Template line %d: %s", item.index, textErr)
      end
      bytes = bytes+#text
      if #lines>=10000 or bytes>16*1024*1024 then return nil,"The output exceeds 10,000 lines or 16 MiB. Use a larger or simpler template." end
      local line = copyLine(item.line)
      line.text = text
      Rhea.clearPlane(line)
      lines[#lines + 1] = line
    end
  end
  return {
    lines = lines,
    layout = layout
  }
end
local optionsDialog
optionsDialog = function(analysis, includeHoles)
  if includeHoles == nil then
    includeHoles = false
  end
  local patternItems, patterns, customLabel = buildPatternOptions(analysis)
  local defaultChoice = patternItems[1]
  local arcs = analysis.arcs or {
    analysis.arc
  }
  local holes = analysis.holes or { }
  local perimeterLength = analysis.perimeter_length or analysis.arc.length
  local holeLength = (analysis.all_perimeter_length or perimeterLength) - perimeterLength
  local gui = {
    {
      class = "label",
      label = tr("sh_perimeter_detected", "Detected units: %d", #analysis.units),
      x = 0,
      y = 0,
      width = 2,
      height = 1
    },
    {
      class = "label",
      label = tr("sh_perimeter_summary", "Exteriors: %d (%s px) | Holes: %d (%s px)", #arcs, formatNumber(perimeterLength, 2), #holes, formatNumber(holeLength, 2)),
      x = 0,
      y = 1,
      width = 2,
      height = 1
    },
    {
      class = "label",
      label = tr("sh_perimeter_pattern", "Periodic pattern:"),
      x = 0,
      y = 2,
      width = 1,
      height = 1
    },
    {
      class = "dropdown",
      name = "pattern",
      items = patternItems,
      value = defaultChoice,
      x = 1,
      y = 2,
      width = 1,
      height = 1
    },
    {
      class = "label",
      label = tr("sh_perimeter_close_hint", "Each contour closes its period independently."),
      x = 0,
      y = 3,
      width = 2,
      height = 1
    },
    {
      class = "label",
      label = tr("sh_perimeter_order_hint", "Order: units 1, 2, 3... by their first \\pos in the selection."),
      x = 0,
      y = 4,
      width = 2,
      height = 1
    }
  }
  local apply, cancel = tr("sh_apply", "Apply"), tr("sh_cancel", "Cancel")
  local button, values = aegisub.dialog.display(gui, {
    apply,
    cancel
  }, {
    ok = apply,
    cancel = cancel
  })
  if button ~= apply then
    return nil
  end
  local choice = values.pattern
  local pattern
  if choice == customLabel then
    local patternErr
    pattern, patternErr = customPatternDialog(analysis)
    if patternErr then
      return nil, patternErr
    end
    if not (pattern) then
      return nil
    end
  else
    pattern = patterns[choice]
  end
  if not (pattern) then
    return nil, tr("sh_perimeter_err_pattern", "Choose a valid periodic pattern.")
  end
  local cycles, cyclesErr = automaticCycles(analysis, pattern, includeHoles)
  if not (cycles) then
    return nil, cyclesErr
  end
  return {
    cycles = cycles,
    pattern = pattern,
    include_holes = includeHoles
  }
end
local applyOutput
applyOutput = function(subs, analysis, output)
  LineOps.deleteIndices(subs, analysis.template_indices)
  return LineOps.insertLines(subs, {{index = analysis.base.index + 1, lines = output.lines}})
end
local main
main = function(subs, sel, _, context, settings)
  if settings == nil then
    settings = { }
  end
  setContext(context)
  local analysis, analysisErr = analyzeSelection(subs, sel)
  if not (analysis) then
    return sel, false, analysisErr
  end
  local options, optionsErr = optionsDialog(analysis, settings.include_holes == true)
  if optionsErr then
    return sel, false, optionsErr
  end
  if not (options) then
    return sel, false
  end
  local output, outputErr = buildOutput(analysis, options.cycles, options.pattern, options.include_holes)
  if not (output) then
    return sel, false, outputErr
  end
  local new_selection = Rhea.Lines.atomic(subs, function() return applyOutput(subs, analysis, output) end)
  if context and context.undo then
    context.undo("sh_undo_perimeter", "Rhea Signs: place shapes on perimeter")
  elseif aegisub and aegisub.set_undo_point then
    aegisub.set_undo_point(undoName)
  end
  return new_selection, true, output
end
local repeatInside = (function()
  local function drawing(line, styles, folded, factor)
    local style = ShapeCore.styleFor(styles, folded, line.style)
    if not style then error("Missing style: "..line.style, 0) end
    local text = line.text
    if factor and not LineOps.hasTag(text, "pos") then text = LineOps.prependTag(text,"\\pos(0,0)") end
    local shape, err = prepareShape(text, style)
    if not shape then error(err, 0) end
    if factor then
      shape.pad,err = margins(shape.prefix,style,factor)
      if not shape.pad then error(err,0) end
    end
    return shape
  end

  local function readGuide(line, styles, folded, single)
    local tags = LineOps.tagCalls(line.text, {"clip","iclip"})
    if #tags == 0 then
      if single then error("Draw a clip on the template or select a guide above it.", 0) end
      local base = drawing(line, styles, folded)
      local a, b = base.screen_bounds, base.raw_bounds
      local path = AssDrawing.mapCoordinates(base.drawing, function(x,y)
        return (a.l + (x-b.l)*a.width/b.width)*8, (a.t + (y-b.t)*a.height/b.height)*8
      end, 0)
      return base.screen_contours, "\\clip(4,"..path..")"
    end
    local ok, g = pcall(RheaOps.Guide.readClip, line.text, true, false)
    if not ok then error("Use one regular clip with a rectangle, straight edges or cubic Beziers.", 0) end
    local path = g.drawing
    if not path then
      local xy = {}
      for i,p in ipairs(g) do xy[i] = p[1].." "..p[2] end
      path = "m "..xy[1].." l "..table.concat(xy, " ", 2)
    end
    local contours, err = parseContours(path)
    if not contours then error(err, 0) end
    local scale = 2^(1-(g.scale or 1))
    local mapped = transformContours(contours, {ox=0,oy=0,sx=scale,sy=scale})
    local clip = tags[1].raw
    if not clip:find("m",1,true) then
      local b = pathBounds(mapped)
      clip = "\\clip("..table.concat({b.l,b.t,b.r,b.b},",")..")"
    end
    return mapped, clip
  end

  local function edges(contours, vertical, left, top)
    local list = {}
    left,top = left or 0,top or 0
    local function add(a,b)
      local x,y,u,v = a.x-left,a.y-top,b.x-left,b.y-top
      if vertical then x,y,u,v = y,x,v,u end
      if math.abs(y-v) > EPSILON then
        list[#list+1] = {x=x,y=y,slope=(u-x)/(v-y),lo=math.min(y,v),hi=math.max(y,v),sign=y<v and 1 or -1}
      end
    end
    for _,contour in ipairs(contours) do
      if not contour.closed then error("Use closed contours starting with m.", 0) end
      for _,s in ipairs(contour.segments) do
        if s.kind == "line" then add(s.p0, s.p1)
        else
          local samples = flattenCubic(s, 0.0002)
          for j=2,#samples do add(samples[j-1].p,samples[j].p) end
        end
      end
    end
    table.sort(list,function(a,b) return a.lo < b.lo end)
    return list
  end

  local function sweep(list, offset, cuts, height)
    local active, nextEdge = {}, 1
    for _,e in ipairs(list) do
      local lo,hi = e.lo-offset,e.hi-offset
      if lo >= height then break end
      if lo > 0 then cuts[#cuts+1] = lo end
      if hi > 0 and hi < height then cuts[#cuts+1] = hi end
    end
    return function(top,bottom)
      local y = (top+bottom)/2 + offset
      while list[nextEdge] and list[nextEdge].lo <= y do
        active[#active+1] = list[nextEdge]
        nextEdge = nextEdge+1
      end
      for i=#active,1,-1 do
        local e = active[i]
        if e.hi <= y then
          active[i] = active[#active]
          active[#active] = nil
        else
          e.mid = e.x+(y-e.y)*e.slope
          local dx = (bottom-top)*e.slope/2
          e.a,e.b = e.mid-dx,e.mid+dx
        end
      end
      table.sort(active,function(a,b) return a.mid < b.mid end)
      local spans, winding, previous = {},0
      for _,e in ipairs(active) do
        if previous and (previous.a > e.a+EPSILON or previous.b > e.b+EPSILON) then
          return nil, top+(previous.a-e.a)/(e.slope-previous.slope)
        end
        previous = e
        if winding == 0 then spans[#spans+1] = e end
        winding = winding + e.sign
        if winding == 0 then spans[#spans+1] = e end
      end
      return spans
    end
  end

  local function intersect(spans,outer,l,r)
    local keep,i = {},1
    for k=1,#outer,2 do
      local left,right = outer[k],outer[k+1]
      local low = math.max(left.a-l.a,left.b-l.b)
      local high = math.min(right.a-r.a,right.b-r.b)
      while spans[i] and spans[i][1] <= high+EPSILON do
        local a,b = math.max(low,spans[i][1]),math.min(high,spans[i][2])
        if a <= b+EPSILON then keep[#keep+1] = {a,b} end
        if spans[i][2] > high then break end
        i = i+1
      end
    end
    return keep
  end

  local function fitRow(guide, tile, y, height, first, last)
    local cuts, allowed = {0,height}, {{first,last}}
    local background = sweep(guide,y,cuts,height)
    local pattern = sweep(tile,0,cuts,height)
    table.sort(cuts)
    local hasInk = false
    local j = 2
    while j <= #cuts do
      if j%128 == 0 then LineOps.checkCancelled() end
      local a,b = cuts[j-1],cuts[j]
      if b-a <= EPSILON then
        j = j+1
      else
        local outer,cross1 = background(a,b)
        local inner,cross2 = pattern(a,b)
        local cross = cross1 or cross2
        if cross then
          if cross <= a or cross >= b then error("Could not separate overlapping contours.",0) end
          table.insert(cuts,j,cross)
        else
          for n=1,#inner,2 do
            local l,r = inner[n],inner[n+1]
            if r.mid-l.mid > EPSILON then
              hasInk = true
              allowed = intersect(allowed,outer,l,r)
              if #allowed == 0 then return allowed end
            end
          end
          j = j+1
        end
      end
    end
    return hasInk and allowed or {}
  end

  local function boxEdges(w,h)
    return {{x=0,y=0,lo=0,hi=h,sign=1,slope=0},{x=w,y=0,lo=0,hi=h,sign=-1,slope=0}}
  end

  local function stamp(shape,scale,angle,vertical,rectangle)
    local pad = shape.pad
    local sx,sy = shape.scale_x*scale,shape.scale_y*scale
    local factor = 100*2^(shape.drawing_scale-1)
    local cos,sin = math.cos(math.rad(angle)),math.sin(math.rad(angle))
    local function map(p)
      local x,y = p.x*sx/factor,p.y*sy/factor
      return point(x*cos+y*sin,y*cos-x*sin)
    end
    local contours = transformContours(shape.contours,{map=map})
    local box = pathBounds(contours)
    local w,h = box.width+pad.w,box.height+pad.h
    if vertical then w,h = h,w end
    local tile
    if not rectangle then
      if pad.w+pad.h > 0 then
        tile = boxEdges(w,h)
      else
        tile = edges(contours,vertical,box.l,box.t)
      end
    end
    return {w=w,h=h,tile=tile,dx=box.l-pad.left,dy=box.t-pad.top,sx=sx,sy=sy,angle=angle},contours
  end

  local function rectangleGuide(guide)
    if #guide ~= 1 or #guide[1].segments ~= 4 then return false end
    for _,s in ipairs(guide[1].segments) do
      if s.kind ~= "line" or (s.p0.x ~= s.p1.x and s.p0.y ~= s.p1.y) then return false end
    end
    return true
  end

  local function layout(guide,bounds,shape,opts,seed)
    local vertical = opts.axis == "Vertical"
    local size,pad = shape.screen_bounds,shape.pad
    local fit = vertical and (bounds.height/opts.fit-pad.h)/size.height or (bounds.width/opts.fit-pad.w)/size.width
    local function random(lo,hi)
      if hi == lo then return lo end
      seed = seed*48271 % 2147483647
      return lo+(hi-lo)*seed/2147483647
    end
    local function range(key,min,max)
      local lo,hi = finite(opts[key.."min"]),Rhea.trim(opts[key.."max"])
      if hi == "" then hi = lo else hi = finite(hi) end
      if not lo or not hi or lo < min or hi < lo or hi > max then return end
      return function() return random(lo,hi) end,lo,hi
    end
    local gx,_,xmax = range("x",0,math.huge)
    local gy,_,ymax = range("y",0,math.huge)
    local turn,amin,amax = range("a",-360,360)
    local percent,smin,smax = range("s",0,100)
    if not gx or not gy then return nil,"Gaps must be zero or greater.\nThe maximum cannot be below the minimum." end
    if not turn then return nil,"Enter angles from -360 to 360 degrees.\nEnter the smaller value first." end
    if not percent or smin <= 0 then return nil,"Scale must be above 0% and at most 100% of Fit.\nEnter the smaller value first." end
    if not finite(fit) or math.min(size.width,size.height)*fit*smin/100 < 0.01 then
      return nil,"The drawing is too small.\nReduce the Fit count or increase the minimum scale."
    end
    local rectangle = rectangleGuide(guide)
    local area = not rectangle and edges(guide,vertical)
    local x,y,right,bottom = bounds.l,bounds.t,bounds.r,bounds.b
    if vertical then
      x,y,right,bottom = y,x,bottom,right
      gx,gy = gy,gx
      xmax,ymax = ymax,xmax
    end
    local points = {}
    local function add(col,row,copy)
      if #points >= 10000 then error("Too many copies. Reduce the Fit count or increase the gaps.",0) end
      local p = vertical and point(row,col) or point(col,row)
      p.copy = copy
      points[#points+1] = p
    end
    local function spans(copy,row,start)
      local last = right-copy.w
      if start > last+EPSILON or row+copy.h > bottom+EPSILON then return {} end
      if rectangle then return {{start,last}} end
      return fitRow(area,copy.tile,row,copy.h,start,last)
    end
    local fixed = amin == amax and smin == smax
    local function scatter()
      local copy,contours,box,tile
      local function sample(scale)
        copy,contours = stamp(shape,fit*scale/100,turn(),vertical,true)
        box,tile = not rectangle and boxEdges(copy.w,copy.h),nil
      end
      local function outline()
        if pad.w+pad.h > 0 then return box end
        tile = tile or edges(contours,vertical,copy.dx,copy.dy)
        return tile
      end
      local function contains(col,row)
        if rectangle or #fitRow(area,box,row,copy.h,col,col) > 0 then return true end
        return pad.w+pad.h == 0 and #fitRow(area,outline(),row,copy.h,col,col) > 0
      end
      sample(percent())
      local diagonal = math.sqrt(size.width^2+size.height^2)*fit*smax/100+math.max(pad.w,pad.h)
      local cw = 2*((fixed and copy.w or diagonal)+xmax)
      local ch = 2*((fixed and copy.h or diagonal)+ymax)
      local stride = math.ceil((right-x)/cw)+2
      local cells = {}
      local function score(cx,cy,hw,hh,key)
        local nearest = 1
        for i=-1,1 do
          for j=key+i*stride-1,key+i*stride+1 do
            local cell = cells[j]
            if cell then
              for _,p in ipairs(cell) do
                local dx,dy = math.abs(cx-p.x),math.abs(cy-p.y)
                if dx < hw+p.hw and dy < hh+p.hh then return 0 end
                nearest = math.min(nearest,(dx/cw)^2+(dy/ch)^2)
              end
            end
          end
        end
        return nearest
      end
      local misses = 0
      while misses < 12 do
        LineOps.checkCancelled()
        local w,h = copy.w,copy.h
        local hw,hh = (w+gx())/2,(h+gy())/2
        local best,px,py,bucket = 0
        if w <= right-x+EPSILON and h <= bottom-y+EPSILON then
          for attempt=1,12 do
            local row = random(y,bottom-h)
            local col = random(x,right-w)
            if #points == 0 and misses >= 8 and not rectangle then
              if attempt <= 3 then row = y+(bottom-h-y)*(attempt-1)/2 end
              local slots = fitRow(area,outline(),row,h,x,right-w)
              if #slots > 0 then
                local slot = slots[1+math.floor(random(0,#slots))]
                col = random(slot[1],slot[2])
              end
            end
            local cx,cy = col+w/2,row+h/2
            local key = math.floor((cx-x)/cw)+stride*math.floor((cy-y)/ch)
            local d = score(cx,cy,hw,hh,key)
            if d > best and contains(col,row) then
              best,px,py,bucket = d,cx,cy,key
              if best == 1 then break end
            end
          end
        end
        if bucket then
          local cell = cells[bucket] or {}
          cells[bucket] = cell
          cell[#cell+1] = {x=px,y=py,hw=hw,hh=hh}
          add(px-w/2,py-h/2,copy)
          misses = 0
        else
          misses = misses+1
        end
        if not fixed and misses < 12 then sample(#points == 0 and misses >= 8 and smin or percent()) end
      end
    end
    local function varied()
      local step = math.max((bottom-y)/160,math.min(size.width,size.height)*fit*smin/400)
      local row = y
      while row < bottom-EPSILON do
        LineOps.checkCancelled()
        local col,height,space = x,0,right-x
        local first = #points+1
        while col < right-EPSILON do
          local copy,span
          for attempt=1,5 do
            LineOps.checkCancelled()
            local angle = turn()
            local scale = attempt == 5 and smin or percent()
            copy = stamp(shape,fit*scale/100,angle,vertical,rectangle)
            span = spans(copy,row,col)[1]
            if span then break end
          end
          if not span then break end
          add(span[1],row,copy)
          height = math.max(height,copy.h)
          space = math.min(space,span[2]-span[1])
          col = span[1]+copy.w+gx()
        end
        for i=first,#points do
          local p = points[i]
          local center = rectangle and (height-p.copy.h)/2 or 0
          if vertical then p.y,p.x = p.y+space/2,p.x+center
          else p.x,p.y = p.x+space/2,p.y+center end
        end
        row = row+(height > 0 and height+gy() or step)
      end
    end
    local function uniform()
      local copy = stamp(shape,fit*smin/100,amin,vertical,rectangle)
      local w,h = copy.w,copy.h
      local function positions(first,last,size,gap)
        local values = {}
        local p = first
        while p <= last+EPSILON do
          if #values >= 10000 then error("Too many copies. Reduce Fit or increase the gaps.",0) end
          values[#values+1] = p
          p = p+size+gap()
        end
        local shift = #values > 0 and (last-values[#values])/2 or 0
        for i,x in ipairs(values) do values[i] = x+shift end
        return values,shift
      end
      local function columns(row)
        local values, nextX = {}, x
        for _,span in ipairs(spans(copy,row,x)) do
          local cells = positions(math.max(nextX,span[1]),span[2],w,gx)
          for _,col in ipairs(cells) do values[#values+1] = col end
          if #cells > 0 then nextX = cells[#cells]+w+gx() end
        end
        return values
      end
      local rows,margin = positions(y,bottom-h,h,gy)
      local minShift,preferred = -margin,0
      for _,center in ipairs(rows) do
        LineOps.checkCancelled()
        local row = center+preferred
        local startSeed = seed
        local cells = columns(row)
        if margin > EPSILON and #cells < opts.fit then
          for _,shift in ipairs({minShift,math.max(0,minShift),margin}) do
            if row ~= center+shift then
              local previousSeed = seed
              seed = startSeed
              local candidate = columns(center+shift)
              if #candidate > #cells then row,cells = center+shift,candidate
              else seed = previousSeed end
            end
          end
        end
        if #cells > 0 then minShift,preferred = row-center,row-center end
        for _,col in ipairs(cells) do
          add(col,row,copy)
        end
      end
    end
    if opts.distribution == "Random" then scatter()
    elseif fixed then uniform() else varied() end
    if #points == 0 then return nil,"No valid position found.\nIncrease the Fit count or reduce the scale or rotation." end
    return points,fit
  end

  local function choose(guide,bounds,shape)
    local size = shape.screen_bounds
    local status = {class="label",x=0,y=12,width=6,height=2,
      label="Check fit shows the copy count and the size at 100%.\nApply uses the same layout until you change a setting."}
    local dialog = {
      {class="label",x=0,y=0,width=6,height=1,label=string.format("Guide %.2f × %.2f px       Original drawing %.2f × %.2f px",bounds.width,bounds.height,size.width,size.height)},
      {class="label",x=0,y=1,width=2,height=1,label="Distribution"},
      {class="dropdown",x=2,y=1,width=2,height=1,name="distribution",items=RheaConfig.options.repeat_distribution,value=RheaConfig.choice("repeat_distribution")},
      {class="label",x=0,y=2,width=2,height=1,label="Fit axis"},
      {class="dropdown",x=2,y=2,width=2,height=1,name="axis",items=RheaConfig.options.repeat_axis,value=RheaConfig.choice("repeat_axis")},
      {class="label",x=4,y=2,width=1,height=1,label="Fit count"},
      {class="intedit",x=5,y=2,width=1,height=1,name="fit",min=1,max=10000,value=RheaConfig.fitCount()},
      {class="label",x=0,y=3,width=6,height=1,label="Fit limits size before rotation. Random uses gaps as minimum distances."},
      {class="label",x=0,y=4,width=2,height=1,label="Setting"},
      {class="label",x=2,y=4,width=2,height=1,label="Fixed value or min"},
      {class="label",x=4,y=4,width=2,height=1,label="Max (optional)"},
      {class="label",x=0,y=9,width=6,height=2,label="Leave Max blank for a fixed value. Enter a range to vary it.\nPositive angles turn counterclockwise. Scale cannot exceed 100%."},
      {class="label",x=0,y=11,width=2,height=1,label="Random seed"},
      {class="intedit",x=2,y=11,width=2,height=1,name="seed",min=0,max=2147483646,value=0},
      {class="label",x=4,y=11,width=2,height=1,label="0 = new seed"},
      status
    }
    for i,field in ipairs({{"x","Gap X (px)"},{"y","Gap Y (px)"},{"a","Rotation (°)"},{"s","Scale (% of Fit)"}}) do
      local y = 4+i
      dialog[#dialog+1] = {class="label",x=0,y=y,width=2,height=1,label=field[2]}
      dialog[#dialog+1] = {class="edit",x=2,y=y,width=2,height=1,name=field[1].."min",text=i == 4 and "100" or "0"}
      dialog[#dialog+1] = {class="edit",x=4,y=y,width=2,height=1,name=field[1].."max",text=""}
    end
    local initial = (os.time()+math.floor(os.clock()*1000000))%2147483646+1
    while true do
      local button,opts = aegisub.dialog.display(dialog,{"Apply","Check fit","Cancel"},{close="Cancel"})
      if button ~= "Apply" and button ~= "Check fit" then return end
      local seed = opts.seed == 0 and initial or opts.seed
      local points,fit = layout(guide,bounds,shape,opts,seed)
      if points and button == "Apply" then return points end
      RheaFoundation.retainDialog(dialog,opts)
      status.label = points and string.format("%d %s     Seed %d\nDrawing at 100%% of Fit before rotation     %.2f × %.2f px",
        #points,#points == 1 and "copy" or "copies",seed,size.width*fit,size.height*fit) or fit
    end
  end

  return function(subs,sel,context)
    setContext(context)
    local ok, selected = RheaOps.Guide.attempt(function()
      local indices = selectionIndices(subs,sel)
      if #indices < 1 or #indices > 2 then
        error("Select a drawing with a clip, or a guide followed by one drawing.",0)
      end
      local styles, folded, factor = shapeStyles(subs)
      local index = indices[#indices]
      local source = subs[index]
      local guide,clip = readGuide(subs[indices[1]],styles,folded,#indices==1)
      local bounds = pathBounds(guide)
      if not bounds or bounds.width <= EPSILON or bounds.height <= EPSILON then error("The guide has no area.",0) end
      local template = copyLine(source)
      if #indices == 1 then template.text = LineOps.stripClips(template.text) end
      local shape = drawing(template,styles,folded,factor)
      local b = shape.raw_bounds
      local outline = edges(shape.contours,false,b.l,b.t)
      if #fitRow(boxEdges(b.width,b.height),outline,0,b.height,0,0) == 0 then
        error("The drawing has no filled area. Use a closed shape.",0)
      end
      local points = choose(guide,bounds,shape)
      if not points then return end
      local body = LineOps.removeTagCalls(template.text,{"pos","an","a","fscx","fscy","fr","frz"})
      if (#clip+#body+128)*#points > 16*1024*1024 then
        error("The copies exceed 16 MiB of ASS text. Simplify the paths or reduce Fit.",0)
      end
      local lines = {}
      for i,p in ipairs(points) do
        LineOps.checkCancelled()
        local copy = p.copy
        local x,y = p.x-copy.dx,p.y-copy.dy
        local pos = "\\pos("..formatNumber(x)..","..formatNumber(y)..")"
        local tags = "\\an7\\fscx"..formatNumber(copy.sx).."\\fscy"..formatNumber(copy.sy)
        tags = tags.."\\frz"..formatNumber(copy.angle)
        if copy.angle ~= 0 then
          if shape.pad.shadowX ~= 0 or shape.pad.shadowY ~= 0 then
            tags = tags.."\\org("..formatNumber(x+shape.pad.shadowX)..","..formatNumber(y+shape.pad.shadowY)..")"
          end
        end
        lines[i] = copyLine(source)
        lines[i].text = LineOps.prependTag(body,pos..tags..clip)
        Rhea.clearPlane(lines[i])
      end
      return RheaOps.Guide.commit(subs,{{index=index,line=source,lines=lines}},"Repeat Inside")
    end)
    return selected or sel,ok
  end
end)()
return {
  repeatInside = repeatInside,
  setContext = setContext,
  prepareShape = prepareShape,
  parseContours = parseContours,
  pathBounds = pathBounds,
  buildArc = buildArc,
  outerArcs = outerArcs,
  outerArc = outerArc,
  arcPoint = arcPoint,
  analyzeSelection = analyzeSelection,
  defaultPattern = defaultPattern,
  patternWidth = patternWidth,
  perimeterArcs = perimeterArcs,
  automaticCycles = automaticCycles,
  buildPatternOptions = buildPatternOptions,
  buildLayout = buildLayout,
  buildOutput = buildOutput,
  optionsDialog = optionsDialog,
  applyOutput = applyOutput,
  main = main
}
end)()
do
local config = RheaConfig.section("texture", {
    clip_tolerance=1, shape_tolerance=1, layer_offset=1, user_tags="\\bord0\\shad0",
    preserve_colors=false, cut_to_text_shape=false, copy_visibility_tags=false,
})
local trim, fmt = Core.trim, string.format

local function clipboardText()
    local ok, clipboard = pcall(require, "aegisub.clipboard")
    if not ok or not clipboard.get then return "" end
    local read, text = pcall(clipboard.get)
    if not read or type(text) ~= "string" then return "" end
    return (text:gsub("\r\n?", "\n"))
end

local function dialog(context)
    local opts = config.read()
    local spec = {
        {class="label",label="AddTexture",x=0,y=0,width=8},
        {class="label",x=0,y=1,width=8},
        {class="textbox",name="shape_input",x=0,y=2,width=8,height=8},
        {class="checkbox",name="preserve_colors",label="Preserve colors",x=0,y=10,width=4,
            hint="Keep the primary colors of the pasted drawings in their original order."},
        {class="checkbox",name="cut_to_text_shape",label="Cut to outline",x=4,y=10,width=4,
            hint="Cut the drawing along the outline. Leave unchecked to keep an editable \\clip."},
        {class="checkbox",name="copy_visibility_tags",label="Copy alpha and fades",x=0,y=11,width=8,
            hint="Copy alpha, fades and animated alpha from each target."},
        {class="label",label="Extra tags",x=0,y=12,width=2},
        {class="edit",name="user_tags",x=2,y=12,width=6,hint="Enter ASS tags without braces."},
        {class="label",label="Text tolerance",x=0,y=13,width=3},
        {class="floatedit",name="clip_tolerance",min=0,x=3,y=13,width=1,
            hint="Simplify the target outline. Smaller values keep more detail."},
        {class="label",label="Texture tolerance",x=4,y=13,width=3},
        {class="floatedit",name="shape_tolerance",min=0,x=7,y=13,width=1,
            hint="Simplify the texture and cut edges. Smaller values keep more detail."},
        {class="label",label="Layer offset",x=0,y=14,width=3},
        {class="intedit",name="layer_offset",min=0,x=3,y=14,width=1,
            hint="Add this number to each target layer."},
    }
    while true do
        RheaFoundation.retainDialog(spec, opts)
        local input = clipboardText()
        local limit = 12000
        while limit > 0 and input:sub(limit+1,limit+1):find("[\128-\191]") do limit = limit-1 end
        local preview = input:sub(1,limit)
        spec[2].label = #preview < #input and "Clipboard preview. Editing it replaces the full input."
            or "Paste an ASS drawing, a clip or Dialogue/Comment lines."
        spec[3].text = preview
        local button, values = context.dialog(spec, {"Execute","Paste clipboard","Cancel"}, {ok="Execute",close="Cancel"})
        if button == "Execute" then
            if values.shape_input:gsub("\r\n?", "\n") == preview then values.shape_input = input end
            for _,key in ipairs({"clip_tolerance","shape_tolerance","layer_offset"}) do
                values[key] = RheaFoundation.configNumber(values[key],config.defaults[key],0)
            end
            values.layer_offset = Core.round(values.layer_offset)
            return values
        end
        if button ~= "Paste clipboard" then return end
        opts = values
    end
end

local function checkedShape(path)
    local shape = ZF.shape(path)
    if not (Core.finiteNumber(shape.w) and Core.finiteNumber(shape.h) and shape.w > 0 and shape.h > 0) then
        error("The drawing has empty bounds.",0)
    end
    return shape
end

local function drawingPath(path,scale,allowOpen)
    path = trim(path:lower():gsub("([mnlb])", " %1 "))
    if not allowOpen and path:find("n") then error("Close open contours before using them as a texture.",0) end
    if not scale or scale < 1 or scale > 30 or scale%1 ~= 0 or path:find("[spc]") or not AssDrawing.validatePath(path) then
        error("Use a valid ASS drawing with m, l or b commands.",0)
    end
    return path
end

function RheaOps.TextShape.clipPath(value,forTexture)
    local args = LineOps.splitArguments(value)
    if #args == 4 then
        for i=1,4 do args[i] = Core.finiteNumber(args[i]) end
        local x,y,r,b = unpack(args,1,4)
        if not (x and y and r and b and x ~= r and y ~= b) then error("Use a nonempty rectangular clip.",0) end
        return fmt("m %s %s l %s %s %s %s %s %s",x,y,r,y,r,b,x,b),1
    end
    local scale = #args == 1 and 1 or #args == 2 and tonumber(args[1])
    return drawingPath(args[#args],scale,not forTexture),scale
end

local function readPayload(text, append, cache)
    if not text:find("{",1,true) then
        if text:find("\\i?clip%(") then text = "{"..text.."}"
        else text = text:gsub("^%s*(\\p%d+)", "{%1}") end
    end
    local parts,clip = LineOps.scanSections(text)
    if text:find("\\i?clip%(") then
        for _,part in ipairs(parts) do
            if part.type == "drawing" or part.type == "text" and part.text:find("^%s*[mnMN]%s*[%d%.%-]") then
                local clips = LineOps.tagCalls(text,{"clip","iclip"})
                clip = clips[1]
                if clips[2] or clip and not clip.top_level then error("Use one static clip per pasted drawing.",0) end
                break
            end
        end
    end
    local color, align, pos, sx, sy = nil,7,nil,100,100
    local head = (text:find("\\f[ra]") or text:find("\\t%(") or text:find("\\move%(") or text:find("\\pbo")) and {}
    for _,part in ipairs(parts) do
        if part.type == "override" then
            if head then head[#head+1] = part.text end
            for _,tag in ipairs(LineOps.overrideTokens(part.text)) do
                local name, value = tag.name, tag.value
                if name == "1c" or name == "c" then color = Color.parseAss(value)
                elseif name == "an" then align = tonumber(value) or 7
                elseif name == "pos" then pos = LineOps.splitArguments(value)
                elseif name == "fscx" then sx = tonumber(value) or 100
                elseif name == "fscy" then sy = tonumber(value) or 100
                elseif name == "r" then color,sx,sy = nil,100,100
                elseif not clip and (name == "clip" or name == "iclip") then
                    local path, scale = RheaOps.TextShape.clipPath(value,true)
                    append(path,scale,color,100,100)
                end
            end
        elseif part.type == "drawing" or part.type == "text" then
            local path = part.text:gsub("\\[Nn]", " "):gsub(",", " "):lower()
            if path:find("^%s*[mn]%s*[%d%.%-]") then
                local scale = part.type == "drawing" and part.drawing or 1
                path = drawingPath(path,scale)
                if head then
                    path = RheaOps.TextShape.pasted(path,scale,"{"..table.concat(head).."}",cache)
                    append(path,1,color,100,100,nil,nil,clip)
                else
                    append(path,scale,color,sx,sy,pos,align,clip)
                end
            end
        end
    end
end

local function texture(opts,cache)
    local groups, left, top, right, bottom = {},math.huge,math.huge,-math.huge,-math.huge
    local hidden
    local function append(path,scale,color,sx,sy,pos,align,clip)
        LineOps.checkCancelled()
        local shape = checkedShape(path)
        local factor = 2^(scale-1)
        if factor ~= 1 or sx ~= 100 or sy ~= 100 then shape:scale(sx/factor,sy/factor):setBoudingBox() end
        if pos then shape:setPosition(align,"tcp",tonumber(pos[1]),tonumber(pos[2])):setBoudingBox() end
        if clip then
            local cut = trim(RheaOps.TextShape.crop(shape:build(),clip):build())
            if cut == "" then hidden = true; return end
            shape = checkedShape(cut)
        end
        left,top = math.min(left,shape.l),math.min(top,shape.t)
        right,bottom = math.max(right,shape.r),math.max(bottom,shape.b)
        if not opts.preserve_colors then color = nil end
        local group = groups[#groups]
        if not group or group.color ~= color then
            group = {color=color}
            groups[#groups+1] = group
        end
        group[#group+1] = shape
    end
    local input = trim(opts.shape_input):gsub("\r\n?", "\n")
    if ("\n"..input):find("\n%s*Dialogue:") or ("\n"..input):find("\n%s*Comment:") then
        for line in input:gmatch("[^\n]+") do
            if line:find("^%s*Dialogue:") or line:find("^%s*Comment:") then
                line = line:match("^[^,]*,[^,]*,[^,]*,[^,]*,[^,]*,[^,]*,[^,]*,[^,]*,[^,]*,(.*)$") or ""
            end
            readPayload(line,append,cache)
        end
    else
        readPayload(input,append,cache)
    end
    if #groups == 0 then
        error(hidden and "The pasted clips hide the entire texture." or "Paste an ASS drawing, a clip or Dialogue/Comment lines containing drawings.",0)
    end
    if not (right > left and bottom > top) then error("The texture has empty bounds.",0) end
    for i,group in ipairs(groups) do
        LineOps.checkCancelled()
        for k,shape in ipairs(group) do group[k] = shape:move(-left,-top):build() end
        local path = table.concat(group," ")
        local simplified = trim(ZF.clipper(path):simplify():build("line",opts.shape_tolerance))
        groups[i] = {color=group.color,path=simplified ~= "" and simplified or path}
    end
    return groups,right-left,bottom-top
end

local function visibility(tags)
    local out = {}
    for _,tag in ipairs(LineOps.overrideTokens(tags)) do
        if tag.name == "alpha" or tag.name:match("^[1234]a$") or tag.name == "fad" or tag.name == "fade" then
            out[#out+1] = tag.raw
        elseif tag.name == "t" then
            local prefix,body = tag.value:match("^%((.-)(\\.*)%)$")
            local nested = body and visibility(body) or ""
            if nested ~= "" then out[#out+1] = "\\t("..prefix..nested..")" end
        end
    end
    return table.concat(out)
end

local function overlayTags(head,style,opts,x,y)
    local primary = LineOps.lastTagCall(head,{"c","1c"})
    local color = primary and Color.parseAss(primary.value) or Color.parseAss(style.color1) or "&HFFFFFF&"
    local tags = fmt("{\\an7\\pos(%s,%s)\\fscx100\\fscy100\\frz0%s",Rhea.formatNum(x),Rhea.formatNum(y),opts.user_tags)
    if opts.copy_visibility_tags then tags = tags..visibility(head:sub(2,-2)) end
    return tags.."\\1c",color
end

local function overlays(line,style,head,clip,groups,w,h,opts)
    local lines = {}
    if clip == "" then return lines end
    local box = checkedShape(clip)
    local scale = math.max(box.w/w,box.h/h)
    local x,y = box.l+(box.w-w*scale)/2,box.t+(box.h-h*scale)/2
    local tags,color = overlayTags(head,style,opts,x,y)
    local crop = opts.cut_to_text_shape and box:move(-x,-y):build()
    local suffix = (crop and "" or "\\clip("..clip..")").."\\p1}"
    for _,group in ipairs(groups) do
        LineOps.checkCancelled()
        if group.scale ~= scale then
            group.fitted = scale == 1 and group.path or trim(ZF.shape(group.path,false):scale(scale*100,scale*100):build())
            group.scale = scale
        end
        local path = group.fitted
        if crop then path = trim(ZF.clipper(path,crop,true):clipper("intersection","non_zero"):build("line",opts.shape_tolerance)) end
        if path ~= "" then
            local overlay = Rhea.cloneLine(line)
            overlay.layer = (line.layer or 0)+opts.layer_offset
            overlay.text = tags..(group.color or color)..suffix..path
            Rhea.clearPlane(overlay)
            lines[#lines+1] = overlay
        end
    end
    return lines
end

local function prepare(subs,targets,opts,context)
    if opts.user_tags:find("[{}]") or LineOps.hasTag("{"..opts.user_tags.."}",{"a","an","clip","iclip","pos","move","p","pbo","r"},false) then
        error("Enter extra tags without braces, alignment, positioning, clips, drawing mode or style resets.",0)
    end
    local cache = RheaOps.TextShape.context(subs)
    local groups,w,h = texture(opts,cache)
    local total = #targets * #groups
    if total > 20000 and not context.confirm(fmt("AddTexture can insert up to %d lines. Continue?",total)) then return end
    local inserts,skipped,empty = {},0,0
    for i,target in ipairs(targets) do
        LineOps.progress(fmt("Texturing line %d of %d",i,#targets),100*(i-1)/#targets)
        local line = target.line
        local clip,err,head = RheaOps.TextShape.outline(line,cache,opts.clip_tolerance)
        if not clip then error(err or "Cannot get the target outline.",0) end
        local lines = overlays(line,cache.styles[line.style],head,clip,groups,w,h,opts)
        if #lines < #groups then skipped,empty = skipped+#groups-#lines,empty+1 end
        if #lines > 0 then inserts[#inserts+1] = {index=target.index+1,lines=lines} end
    end
    if #inserts == 0 then error("The texture does not intersect any selected outline.",0) end
    LineOps.progress("AddTexture",100)
    if skipped > 0 then
        return inserts,fmt("Skipped %d empty intersection%s on %d selected line%s.",
            skipped,skipped == 1 and "" or "s",empty,empty == 1 and "" or "s")
    end
    return inserts
end

RheaOps.Texture = {}
function RheaOps.Texture.main(subs,sel,active,context)
    local targets = LineOps.selectedLines(subs,sel,function(line) return Rhea.isDialogue(line) and not line.comment end)
    if #targets == 0 then return sel,false,"Select at least one uncommented dialogue line." end
    RheaConfig.load()
    local opts = dialog(context)
    if not opts then return sel,false end
    local ok,inserts,message = pcall(prepare,subs,targets,opts,context)
    if not ok then
        if inserts and not aegisub.progress.is_cancelled() then
            return sel,false,type(inserts) == "table" and inserts[1] or tostring(inserts)
        end
        return sel,false
    end
    if not inserts then return sel,false end
    local result = LineOps.transaction(subs,"Rhea Signs - AddTexture",function()
        return LineOps.insertLines(subs,inserts)
    end)
    config.write(opts)
    return result,true,message
end
end
local function translated(context, key, fallback)
    if context and type(context.translate) == "function" then
        local value = context.translate(key)
        if value and value ~= key then return value end
    end
    return fallback
end
local function optimize(subs, sel, options, context)
    ShapeOptimizer.setLanguage("en")
    local normalized = ShapeOptimizer.normalizeOptions(options or {})
    local report, err = ShapeOptimizer.analyzeSelection(subs, sel, normalized)
    if not report then return sel, false, err end
    local summary = ShapeOptimizer.summaryText(report)
    if not report.changed then
        if context and context.show then context.show(translated(context, "sh_no_reduction", "No safe reduction was found with these parameters.") .. "\n\n" .. summary) end
        return sel, false, report
    end
    if normalized.show_summary and context and context.confirm then
        local prompt = summary .. "\n\n" .. translated(context, "sh_confirm_apply", "Apply direct replacement?")
        if not context.confirm(prompt) then return sel, false, report end
    end
    local newSelection = LineOps.transaction(subs, "", function()
        return ShapeOptimizer.applyReport(subs, report)
    end)
    if context and context.undo then context.undo("sh_undo_optimizer", "Rhea Signs: shape color optimizer") end
    if context and context.show and not context.silent then context.show(summary) end
    return newSelection, true, report
end
local function main(subs, sel, active, options, context)
    options = options or {}
    context = context or {}
    local result, changed, payload
    if options.action == Rhea.Actions.Shapes.Simplify then
        result, changed, payload = RheaOps.DrawingPoints.main(subs, sel)
    elseif options.action == Rhea.Actions.Shapes.Unify then
        result, changed, payload = Unify.main(subs, sel, active, context)
    elseif options.action == Rhea.Actions.Shapes.Perimeter then
        result, changed, payload = Perimeter.main(subs, sel, active, context, {
            include_holes = options.perimeter_mode == "Exterior contours and holes"
        })
    elseif options.action == Rhea.Actions.Shapes.Inside then
        result, changed, payload = Perimeter.repeatInside(subs, sel, context)
    elseif options.action == Rhea.Actions.Shapes.ToShape then
        result, changed, payload = RheaOps.TextShape.main(subs, sel)
    elseif options.action == Rhea.Actions.Shapes.Texture then
        result, changed, payload = RheaOps.Texture.main(subs, sel, active, context)
    elseif options.action == Rhea.Actions.Shapes.Optimize then
        result, changed, payload = optimize(subs, sel, options, context)
    else
        return sel, false
    end
    if type(payload) == "string" and context.show then context.show(payload) end
    return result, changed, payload
end
return {
    main = main,
    optimize = optimize,
    unify = Unify,
    perimeter = Perimeter,
    colorOptimizer = ShapeOptimizer,
}
end)()
RheaOps.FontStyles = (function()
local FontStyles = {}
local fontLabels = {
        title = "Font Manager",
        button_swap = "Swap",
        button_refresh = "Refresh",
        button_edit = "Edit",
        button_colors = "Colors",
        button_clone = "Clone",
        button_close = "Close",
        button_next = "Next",
        button_all = "All",
        button_apply = "Apply",
        button_cancel = "Cancel",
        button_ok = "OK",
        no_change = "No change",
        bool_on = "Enable",
        bool_off = "Disable",
        clone_exact = "Exact copy",
        clone_colors = "Change colors only",
        err_source_font = "Select a source font.",
        err_target_font = "Enter the target font.",
        err_font_chars = "Font names cannot contain commas, braces, backslashes or line breaks.",
        err_unknown_styles = "These styles do not exist:\n\n%s",
        err_select_style = "Select at least one style.",
        err_no_styles = "The file contains no ASS styles.",
        err_empty_font = "The font cannot be empty.",
        err_invalid_number = "Invalid numeric value: %s.",
        err_select_field = "Mark at least one field to apply.",
        err_select_color = "Mark at least one color to apply.",
        err_clone_source = "The source style no longer exists.",
        err_clone_name = "Enter a name for the cloned style.",
        err_clone_chars = "The style name cannot contain commas or line breaks.",
        err_clone_exists = "A style with that name already exists.",
        err_base_style = "Select a valid base style.",
        one_style_per_line = "One style per line. Remove any style you do not want to edit.",
        mixed = "mixed",
        field_font = "Font",
        field_size = "Size",
        field_scale_x = "Scale X",
        field_scale_y = "Scale Y",
        field_spacing = "Spacing",
        field_angle = "Angle",
        field_outline = "Outline",
        field_shadow = "Shadow",
        field_margin_l = "Left margin",
        field_margin_r = "Right margin",
        field_margin_v = "Vertical margin",
        field_encoding = "Encoding",
        field_bold = "Bold",
        field_italic = "Italic",
        field_underline = "Underline",
        field_strikeout = "Strikeout",
        field_primary = "Primary",
        field_secondary = "Secondary",
        field_border = "Border",
        field_alignment = "Alignment",
        apply = "Apply",
        border_outline = "1 - Outline",
        border_opaque = "3 - Opaque box",
        edit_title = "Styles to edit: %d",
        edit_hint = "Check Apply beside each value you want to change.\nSelect No change to keep a switch as it is.",
        choose_edit = "Styles to edit",
        choose_colors = "Styles whose colors will change",
        colors_title = "Styles to recolor: %d",
        alpha_hint = "The picker includes the alpha channel.",
        copy_suffix = " - copy",
        clone_title = "Clone style",
        origin = "Source",
        name = "Name",
        mode = "Mode",
        font_summary = "Styles: %d     Inline \\fn tags: %d",
        header = "%s     Styles: %d     Fonts: %d",
        detected_font = "Detected font",
        new_font = "New font",
        exact_font_hint = "Enter the exact font name.",
        replace_inline = "Also replace \\fn tags in dialogue lines",
        using_styles = "Styles using the selected font",
        base_style = "Base style to clone",
        no_matches = "No matching font references were found.",
        swap_done = "Font updated.\n\nStyles: %d\n\\fn tags: %d in %d line(s)",
        edit_done = "%d style(s) updated.\n%d value(s) changed.",
        colors_done = "%d style(s) updated.\n%d color(s) changed.",
        clone_created = "Style created: %s",
        undo_swap = "Font Manager: swap font",
        undo_edit = "Font Manager: edit styles",
        undo_colors = "Font Manager: change colors",
        undo_clone = "Font Manager: clone style",
 }
local function T(key, ...)
    local value = fontLabels[key] or L(key)
    if select("#", ...) == 0 then return value end
    return string.format(value, ...)
end
local styleDefaults = {
    fontname = "Arial",
    fontsize = 20,
    color1 = "&H00FFFFFF&",
    color2 = "&H000000FF&",
    color3 = "&H00000000&",
    color4 = "&H00000000&",
    bold = false,
    italic = false,
    underline = false,
    strikeout = false,
    scale_x = 100,
    scale_y = 100,
    spacing = 0,
    angle = 0,
    borderstyle = 1,
    outline = 2,
    shadow = 0,
    align = 2,
    margin_l = 10,
    margin_r = 10,
    margin_t = 10,
    encoding = 1,
}
local trim = Core.trim
local function textKey(value)
    return trim(value):lower()
end
local function copyTable(source)
    local copy = Core.copy(source or {})
    copy.raw = nil
    return copy
end
local function showMessage(message)
    return KiteUI.message(message, {button=T("button_ok")})
end
local function styleValue(style, key)
    local value = style[key]
    if key == "margin_t" and value == nil then
        value = style.margin_v
        if value == nil then value = style.margin_b end
    end
    if value == nil then value = styleDefaults[key] end
    return value
end
local function setStyleValue(style, key, value)
    style[key] = value
    if key == "margin_t" then
        style.margin_b = value
    end
end
local function collectStyles(subs)
    local list, byKey, last = {}, {}, 0
    for index = 1, #subs do
        local line = subs[index]
        if line.class == "dialogue" then break end
        if type(line) == "table" and line.class == "style" and trim(line.name) ~= "" then
            local record = { index = index, name = line.name, style = line }
            list[#list + 1] = record
            last = index
            byKey[textKey(line.name)] = record
        end
    end
    table.sort(list, function(left, right)
        local leftKey, rightKey = textKey(left.name), textKey(right.name)
        if leftKey == rightKey then return left.name < right.name end
        return leftKey < rightKey
    end)
    return list, last, byKey
end
local function scanInlineFonts(subs)
    local fonts = {}
    for index = 1, #subs do
        LineOps.checkCancelled()
        local line = subs[index]
        if type(line) == "table" and line.class == "dialogue" and line.text:find("\\[fF][nN]") then
            for _, call in ipairs(LineOps.tagCalls(line.text, "fn")) do
                local fontname = trim(call.value)
                if call.top_level and fontname ~= "" then
                    local key = textKey(fontname)
                    local entry = fonts[key] or {name = fontname, count = 0}
                    entry.count = entry.count + 1
                    fonts[key] = entry
                end
            end
        end
    end
    return fonts
end
local function collectFonts(inlineFonts, styles)
    local fonts = {}
    for _, record in ipairs(styles) do
        local fontname = trim(styleValue(record.style, "fontname"))
        if fontname ~= "" then
            local key = textKey(fontname)
            local entry = fonts[key]
            if not entry then
                entry = { name = fontname, style_count = 0, inline_count = 0 }
                fonts[key] = entry
            end
            entry.style_count = entry.style_count + 1
        end
    end
    for key, inline in pairs(inlineFonts) do
        local entry = fonts[key]
        if not entry then
            entry = { name = inline.name, style_count = 0, inline_count = 0 }
            fonts[key] = entry
        end
        entry.inline_count = inline.count
    end
    local list = {}
    for _, entry in pairs(fonts) do list[#list + 1] = entry end
    table.sort(list, function(left, right)
        return textKey(left.name) < textKey(right.name)
    end)
    return list, fonts
end
local function styleNames(styles)
    local names = {}
    for _, record in ipairs(styles) do names[#names + 1] = record.name end
    return names
end
local function matchingStyleNames(styles, fontname)
    local names, wanted = {}, textKey(fontname)
    for _, record in ipairs(styles) do
        if textKey(styleValue(record.style, "fontname")) == wanted then
            names[#names + 1] = record.name
        end
    end
    return names
end
local function replaceInlineText(text, sourceKey, targetFont)
    local replacements = 0
    local updated = LineOps.mapTagCalls(text, "fn", function(call)
        if textKey(call.value) == sourceKey and call.value ~= targetFont then
            replacements = replacements + 1
            return "\\fn" .. targetFont
        end
    end)
    return updated, replacements
end
local function applyFontSwap(subs, sourceFont, targetFont, replaceInline)
    return Rhea.Lines.atomic(subs, function()
        sourceFont, targetFont = trim(sourceFont), trim(targetFont)
        if sourceFont == "" then return nil, T("err_source_font") end
        if targetFont == "" then return nil, T("err_target_font") end
        if targetFont:find("[,{}\\\r\n]") then return nil, T("err_font_chars") end
        local sourceKey = textKey(sourceFont)
        local changedStyles, changedTags, changedLines = 0, 0, 0
        for index = 1, #subs do
            LineOps.checkCancelled()
            local line = subs[index]
            if not replaceInline and line.class == "dialogue" then break end
            if type(line) == "table" and line.class == "style"
                and textKey(styleValue(line, "fontname")) == sourceKey
                and tostring(styleValue(line, "fontname")) ~= targetFont then
                line.fontname = targetFont
                subs[index] = line
                changedStyles = changedStyles + 1
            elseif replaceInline and type(line) == "table" and line.class == "dialogue" and line.text:find("\\[fF][nN]") then
                local updated, count = replaceInlineText(line.text, sourceKey, targetFont)
                if count > 0 then
                    line.text = updated
                    subs[index] = line
                    changedTags = changedTags + count
                    changedLines = changedLines + 1
                end
            end
        end
        return {
            styles = changedStyles,
            tags = changedTags,
            lines = changedLines,
        }
    end)
end
local function parseTargetNames(text, byKey)
    local names, seen, unknown = {}, {}, {}
    text = tostring(text or ""):gsub("\r\n", "\n"):gsub("\r", "\n")
    for row in (text .. "\n"):gmatch("(.-)\n") do
        local name = trim(row)
        if name ~= "" then
            local key = textKey(name)
            local record = byKey[key]
            if record and not seen[key] then
                names[#names + 1] = record.name
                seen[key] = true
            elseif not record then
                unknown[#unknown + 1] = name
            end
        end
    end
    return names, unknown
end
local function populatedLineCount(text)
    local count = 0
    text = tostring(text or ""):gsub("\r\n", "\n"):gsub("\r", "\n")
    for row in (text .. "\n"):gmatch("(.-)\n") do
        if trim(row) ~= "" then count = count + 1 end
    end
    return count
end
local function chooseStyles(styles, byKey, initialNames, title)
    local allNames = styleNames(styles)
    local current = table.concat(initialNames or {}, "\n")
    local buttonNext, buttonAll, buttonCancel = T("button_next"), T("button_all"), T("button_cancel")
    while true do
        local listHeight = math.min(12, math.max(4, populatedLineCount(current)))
        local button, result = aegisub.dialog.display({
            { class = "label", label = title, x = 0, y = 0, width = 10, height = 1 },
            { class = "label", label = T("one_style_per_line"), x = 0, y = 1, width = 10, height = 1 },
            { class = "textbox", name = "targets", text = current, x = 0, y = 2, width = 10, height = listHeight },
        }, { buttonNext, buttonAll, buttonCancel }, { ok = buttonNext, close = buttonCancel })
        if button == buttonCancel or not button then return nil end
        if button == buttonAll then
            current = table.concat(allNames, "\n")
        else
            local names, unknown = parseTargetNames(result.targets, byKey)
            if #unknown > 0 then
                showMessage(T("err_unknown_styles", table.concat(unknown, "\n")))
                current = result.targets
            elseif #names == 0 then
                showMessage(T("err_select_style"))
                current = result.targets
            else
                return names
            end
        end
    end
end
local function recordsForNames(byKey, names)
    local records = {}
    for _, name in ipairs(names or {}) do
        local record = byKey[textKey(name)]
        if record then records[#records + 1] = record end
    end
    return records
end
local function commonValue(records, key)
    local first = styleValue(records[1].style, key)
    for index = 2, #records do
        if styleValue(records[index].style, key) ~= first then
            return first, true
        end
    end
    return first, false
end
local function mixedLabel(label, mixed)
    return mixed and (label .. "  [" .. T("mixed") .. "]") or label
end
local propertyFields = {
    { key = "fontname", label_key = "field_font", class = "edit", width = 17 },
    { key = "fontsize", label_key = "field_size", class = "floatedit", min = rheaDimensionEpsilon },
    { key = "scale_x", label_key = "field_scale_x", class = "floatedit", min = 0 },
    { key = "scale_y", label_key = "field_scale_y", class = "floatedit", min = 0 },
    { key = "spacing", label_key = "field_spacing", class = "floatedit" },
    { key = "angle", label_key = "field_angle", class = "floatedit" },
    { key = "outline", label_key = "field_outline", class = "floatedit", min = 0 },
    { key = "shadow", label_key = "field_shadow", class = "floatedit" },
    { key = "margin_l", label_key = "field_margin_l", class = "intedit", min = 0 },
    { key = "margin_r", label_key = "field_margin_r", class = "intedit", min = 0 },
    { key = "margin_t", label_key = "field_margin_v", class = "intedit", min = 0 },
    { key = "encoding", label_key = "field_encoding", class = "intedit", min = 0, max = 255 },
}
local booleanFields = {
    { key = "bold", label_key = "field_bold" },
    { key = "italic", label_key = "field_italic" },
    { key = "underline", label_key = "field_underline" },
    { key = "strikeout", label_key = "field_strikeout" },
}
local colorFields = {
    { key = "color1", label_key = "field_primary" },
    { key = "color2", label_key = "field_secondary" },
    { key = "color3", label_key = "field_outline" },
    { key = "color4", label_key = "field_shadow" },
}
local function applyStyleValues(subs, records, values)
    return Rhea.Lines.atomic(subs, function()
        local changedStyles, changedFields = 0, 0
        for _, record in ipairs(records) do
            LineOps.checkCancelled()
            local style, changed = record.style, false
            for key, value in pairs(values or {}) do
                if styleValue(style, key) ~= value then
                    setStyleValue(style, key, value)
                    changed = true
                    changedFields = changedFields + 1
                end
            end
            if changed then
                subs[record.index] = style
                changedStyles = changedStyles + 1
            end
        end
        return changedStyles, changedFields
    end)
end
local function editProperties(subs, names, byKey)
    local records = recordsForNames(byKey, names)
    if #records == 0 then return false end
    local dialog = {
        { class = "label", label = T("edit_title", #records), x = 0, y = 0, width = 11, height = 1 },
        { class = "label", label = T("edit_hint"), x = 0, y = 1, width = 22, height = 2 },
        { class = "textbox", text = table.concat(names, "\n"), x = 0, y = 3, width = 22, height = math.min(5, math.max(2, #names)) },
    }
    local row = 3 + math.min(5, math.max(2, #names))
    for _, field in ipairs(propertyFields) do
        local value, mixed = commonValue(records, field.key)
        dialog[#dialog + 1] = { class = "label", label = mixedLabel(T(field.label_key), mixed), x = 0, y = row, width = 3, height = 1 }
        dialog[#dialog + 1] = { class = "checkbox", name = "apply_" .. field.key, label = T("apply"), value = false, x = 3, y = row, width = 2, height = 1 }
        local control = {
            class = field.class,
            name = field.key,
            x = 5,
            y = row,
            width = field.width or 6,
            height = 1,
        }
        if field.class == "edit" or field.class == "textbox" then
            control.text = value
        else
            control.value = value
        end
        if field.min ~= nil then control.min = field.min end
        if field.max ~= nil then control.max = field.max end
        if field.step ~= nil then control.step = field.step end
        dialog[#dialog + 1] = control
        row = row + 1
    end
    for _, field in ipairs(booleanFields) do
        local _, mixed = commonValue(records, field.key)
        dialog[#dialog + 1] = { class = "label", label = mixedLabel(T(field.label_key), mixed), x = 0, y = row, width = 3, height = 1 }
        dialog[#dialog + 1] = { class = "dropdown", name = field.key, items = { T("no_change"), T("bool_on"), T("bool_off") }, value = T("no_change"), x = 3, y = row, width = 8, height = 1 }
        row = row + 1
    end
    local border, borderMixed = commonValue(records, "borderstyle")
    dialog[#dialog + 1] = { class = "label", label = mixedLabel(T("field_border"), borderMixed), x = 0, y = row, width = 3, height = 1 }
    dialog[#dialog + 1] = { class = "checkbox", name = "apply_borderstyle", label = T("apply"), value = false, x = 3, y = row, width = 2, height = 1 }
    dialog[#dialog + 1] = { class = "dropdown", name = "borderstyle", items = { T("border_outline"), T("border_opaque") }, value = tonumber(border) == 3 and T("border_opaque") or T("border_outline"), x = 5, y = row, width = 6, height = 1 }
    row = row + 1
    local align, alignMixed = commonValue(records, "align")
    local alignItems = { "1", "2", "3", "4", "5", "6", "7", "8", "9" }
    dialog[#dialog + 1] = { class = "label", label = mixedLabel(T("field_alignment"), alignMixed), x = 0, y = row, width = 3, height = 1 }
    dialog[#dialog + 1] = { class = "checkbox", name = "apply_align", label = T("apply"), value = false, x = 3, y = row, width = 2, height = 1 }
    dialog[#dialog + 1] = { class = "dropdown", name = "align", items = alignItems, value = tostring(tonumber(align) or 2), x = 5, y = row, width = 6, height = 1 }
    local buttonApply, buttonCancel = T("button_apply"), T("button_cancel")
    while true do
        local button, result = aegisub.dialog.display(dialog, { buttonApply, buttonCancel }, { ok = buttonApply, close = buttonCancel })
        if button ~= buttonApply then return false end
        RheaFoundation.retainDialog(dialog, result)
        local values = {}
        for _, field in ipairs(propertyFields) do
            if result["apply_" .. field.key] then
                if field.key == "fontname" then
                    local fontname = trim(result.fontname)
                    if fontname == "" or fontname:find("[,{}\\\r\n]") then
                        showMessage(T(fontname == "" and "err_empty_font" or "err_font_chars"))
                        values = nil
                        break
                    end
                    values.fontname = fontname
                else
                    local value = Core.finiteNumber(result[field.key])
                    if not value or (field.min and value < field.min) or (field.max and value > field.max)
                        or (field.class == "intedit" and value ~= math.floor(value)) then
                        showMessage(T("err_invalid_number", T(field.label_key)))
                        values = nil
                        break
                    end
                    values[field.key] = value
                end
            end
        end
        if values then
            for _, field in ipairs(booleanFields) do
                if result[field.key] == T("bool_on") then values[field.key] = true end
                if result[field.key] == T("bool_off") then values[field.key] = false end
            end
            if result.apply_borderstyle then values.borderstyle = tonumber(tostring(result.borderstyle):match("^%d+")) end
            if result.apply_align then values.align = tonumber(result.align) end
            if next(values) == nil then
                showMessage(T("err_select_field"))
            else
                local changedStyles, changedFields = applyStyleValues(subs, records, values)
                return true, changedStyles, changedFields
            end
        end
    end
end
local function editColors(subs, names, byKey)
    local records = recordsForNames(byKey, names)
    if #records == 0 then return false end
    local dialog = {
        { class = "label", label = T("colors_title", #records), x = 0, y = 0, width = 9, height = 1 },
        { class = "label", label = T("alpha_hint"), x = 0, y = 1, width = 9, height = 1 },
    }
    local row = 2
    for _, field in ipairs(colorFields) do
        local value, mixed = commonValue(records, field.key)
        dialog[#dialog + 1] = { class = "label", label = mixedLabel(T(field.label_key), mixed), x = 0, y = row, width = 3, height = 1 }
        dialog[#dialog + 1] = { class = "checkbox", name = "apply_" .. field.key, label = T("apply"), value = false, x = 3, y = row, width = 2, height = 1 }
        dialog[#dialog + 1] = { class = "coloralpha", name = field.key, value = value, x = 5, y = row, width = 4, height = 1 }
        row = row + 1
    end
    local buttonApply, buttonCancel = T("button_apply"), T("button_cancel")
    while true do
        local button, result = aegisub.dialog.display(dialog, { buttonApply, buttonCancel }, { ok = buttonApply, close = buttonCancel })
        if button ~= buttonApply then return false end
        RheaFoundation.retainDialog(dialog, result)
        local values = {}
        for _, field in ipairs(colorFields) do
            if result["apply_" .. field.key] then values[field.key] = result[field.key] end
        end
        if next(values) == nil then
            showMessage(T("err_select_color"))
        else
            local changedStyles, changedFields = applyStyleValues(subs, records, values)
            return true, changedStyles, changedFields
        end
    end
end
local function nextCloneName(sourceName, byKey)
    local base = trim(sourceName) .. T("copy_suffix")
    local candidate, suffix = base, 2
    while byKey[textKey(candidate)] do
        candidate = base .. " " .. suffix
        suffix = suffix + 1
    end
    return candidate
end
local function cloneStyle(subs, sourceName, newName, colors, byKey, insert_at)
    local source = byKey[textKey(sourceName)]
    if not source then return nil, T("err_clone_source") end
    newName = trim(newName)
    if newName == "" then return nil, T("err_clone_name") end
    if newName:find("[,\r\n]") then return nil, T("err_clone_chars") end
    if byKey[textKey(newName)] then return nil, T("err_clone_exists") end
    local clone = copyTable(source.style)
    clone.class = "style"
    clone.name = newName
    for key, value in pairs(colors or {}) do setStyleValue(clone, key, value) end
    subs.insert(insert_at, clone)
    return insert_at, clone
end
local function cloneDialog(subs, sourceName, byKey, insertAt)
    local source = byKey[textKey(sourceName)]
    if not source then
        showMessage(T("err_base_style"))
        return nil
    end
    local defaultName = nextCloneName(source.name, byKey)
    local style = source.style
    local buttonClone, buttonCancel = T("button_clone"), T("button_cancel")
    local dialog = {
            { class = "label", label = T("clone_title"), x = 0, y = 0, width = 8, height = 1 },
            { class = "label", label = T("origin"), x = 0, y = 1, width = 2, height = 1 },
            { class = "label", label = source.name, x = 2, y = 1, width = 6, height = 1 },
            { class = "label", label = T("name"), x = 0, y = 2, width = 2, height = 1 },
            { class = "edit", name = "new_name", text = defaultName, x = 2, y = 2, width = 6, height = 1 },
            { class = "label", label = T("mode"), x = 0, y = 3, width = 2, height = 1 },
            { class = "dropdown", name = "mode", items = { T("clone_exact"), T("clone_colors") }, value = T("clone_colors"), x = 2, y = 3, width = 6, height = 1 },
            { class = "label", label = T("field_primary"), x = 0, y = 4, width = 2, height = 1 },
            { class = "coloralpha", name = "color1", value = styleValue(style, "color1"), x = 2, y = 4, width = 6, height = 1 },
            { class = "label", label = T("field_secondary"), x = 0, y = 5, width = 2, height = 1 },
            { class = "coloralpha", name = "color2", value = styleValue(style, "color2"), x = 2, y = 5, width = 6, height = 1 },
            { class = "label", label = T("field_outline"), x = 0, y = 6, width = 2, height = 1 },
            { class = "coloralpha", name = "color3", value = styleValue(style, "color3"), x = 2, y = 6, width = 6, height = 1 },
            { class = "label", label = T("field_shadow"), x = 0, y = 7, width = 2, height = 1 },
            { class = "coloralpha", name = "color4", value = styleValue(style, "color4"), x = 2, y = 7, width = 6, height = 1 },
    }
    while true do
        local button, result = aegisub.dialog.display(dialog, {buttonClone, buttonCancel}, {ok = buttonClone, close = buttonCancel})
        if button ~= buttonClone then return nil end
        local colors
        if result.mode == T("clone_colors") then
            colors = {
                color1 = result.color1,
                color2 = result.color2,
                color3 = result.color3,
                color4 = result.color4,
            }
        end
        local insert_at, cloneOrError = cloneStyle(subs, source.name, result.new_name, colors, byKey, insertAt)
        if insert_at then return insert_at, cloneOrError end
        showMessage(cloneOrError)
        RheaFoundation.retainDialog(dialog, result)
    end
end
local function shiftSelection(selection, insert_at)
    local shifted = {}
    for _, index in ipairs(selection or {}) do
        shifted[#shifted + 1] = index >= insert_at and (index + 1) or index
    end
    return shifted
end
local function fontSummary(entry)
    if not entry then return "" end
    return T("font_summary", entry.style_count, entry.inline_count)
end
local function chooseExisting(value, items, fallback)
    local wanted = textKey(value)
    for _, item in ipairs(items) do
        if textKey(item) == wanted then return item end
    end
    return fallback or items[1]
end
local function main(subs, selection, active, context)
    context = context or {}
    local state = { selected_font = nil, target_font = "", base_style = nil, replace_inline = false }
    local activeSelection = selection or {}
    local activeLine = active
    local inlineFonts
    while true do
        local styles, lastStyle, byKey = collectStyles(subs)
        if #styles == 0 then
            showMessage(T("err_no_styles"))
            return activeSelection, activeLine
        end
        inlineFonts = inlineFonts or scanInlineFonts(subs)
        local fonts, fontMap = collectFonts(inlineFonts, styles)
        local fontItems = {}
        for _, entry in ipairs(fonts) do fontItems[#fontItems + 1] = entry.name end
        local allStyleNames = styleNames(styles)
        state.selected_font = chooseExisting(state.selected_font, fontItems, fontItems[1])
        state.base_style = chooseExisting(state.base_style, allStyleNames, allStyleNames[1])
        local matching = matchingStyleNames(styles, state.selected_font)
        local entry = fontMap[textKey(state.selected_font)]
        local styleListHeight = math.min(8, math.max(3, #matching))
        local baseStyleRow = 6 + styleListHeight
        local buttonSwap = T("button_swap")
        local buttonRefresh = T("button_refresh")
        local buttonEdit = T("button_edit")
        local buttonColors = T("button_colors")
        local buttonClone = T("button_clone")
        local buttonClose = T("button_close")
        local button, result = aegisub.dialog.display({
            { class = "label", label = T("header", T("title"), #styles, #fonts), x = 0, y = 0, width = 10, height = 1 },
            { class = "label", label = T("detected_font"), x = 0, y = 1, width = 3, height = 1 },
            { class = "dropdown", name = "source_font", items = fontItems, value = state.selected_font, x = 3, y = 1, width = 7, height = 1 },
            { class = "label", label = fontSummary(entry), x = 0, y = 2, width = 10, height = 1 },
            { class = "label", label = T("new_font"), x = 0, y = 3, width = 3, height = 1 },
            { class = "edit", name = "target_font", text = state.target_font, hint = T("exact_font_hint"), x = 3, y = 3, width = 7, height = 1 },
            { class = "checkbox", name = "replace_inline", label = T("replace_inline"), value = state.replace_inline, x = 0, y = 4, width = 10, height = 1 },
            { class = "label", label = T("using_styles"), x = 0, y = 5, width = 10, height = 1 },
            { class = "textbox", text = table.concat(matching, "\n"), x = 0, y = 6, width = 10, height = styleListHeight },
            { class = "label", label = T("base_style"), x = 0, y = baseStyleRow, width = 3, height = 1 },
            { class = "dropdown", name = "base_style", items = allStyleNames, value = state.base_style, x = 3, y = baseStyleRow, width = 7, height = 1 },
        }, { buttonSwap, buttonRefresh, buttonEdit, buttonColors, buttonClone, buttonClose }, { ok = buttonSwap, close = buttonClose })
        if button == buttonClose or not button then return activeSelection, activeLine end
        state.selected_font = result.source_font
        state.target_font = result.target_font
        state.base_style = result.base_style
        state.replace_inline = result.replace_inline == true
        if button == buttonSwap then
            local counts, errorMessage = applyFontSwap(subs, state.selected_font, state.target_font, state.replace_inline)
            if not counts then
                showMessage(errorMessage)
            elseif counts.styles + counts.tags == 0 then
                showMessage(T("no_matches"))
            else
                if counts.tags > 0 then inlineFonts = nil end
                aegisub.set_undo_point(T("undo_swap"))
                showMessage(T("swap_done", counts.styles, counts.tags, counts.lines))
                state.selected_font = trim(state.target_font)
                state.target_font = ""
            end
        elseif button == buttonEdit then
            local targets = chooseStyles(styles, byKey, matchingStyleNames(styles, state.selected_font), T("choose_edit"))
            if targets then
                local applied, changedStyles, changedFields = editProperties(subs, targets, byKey)
                if applied then
                    if changedStyles > 0 then aegisub.set_undo_point(T("undo_edit")) end
                    showMessage(T("edit_done", changedStyles, changedFields))
                end
            end
        elseif button == buttonColors then
            local targets = chooseStyles(styles, byKey, matchingStyleNames(styles, state.selected_font), T("choose_colors"))
            if targets then
                local applied, changedStyles, changedFields = editColors(subs, targets, byKey)
                if applied then
                    if changedStyles > 0 then aegisub.set_undo_point(T("undo_colors")) end
                    showMessage(T("colors_done", changedStyles, changedFields))
                end
            end
        elseif button == buttonClone then
            local insert_at, clone = cloneDialog(subs, state.base_style, byKey, lastStyle + 1)
            if insert_at then
                activeSelection = shiftSelection(activeSelection, insert_at)
                if activeLine and activeLine >= insert_at then activeLine = activeLine + 1 end
                aegisub.set_undo_point(T("undo_clone"))
                state.base_style = clone.name
                showMessage(T("clone_created", clone.name))
            end
        end
    end
end
FontStyles.main = main
return FontStyles
end)()
RheaOps.Fades = (function()
local Fades = {}
local frameErrors = {
    fade_err_frame_read = "The current video frame could not be read.",
    fade_err_no_frame = "There is no active video frame.",
    fade_err_frame_ms = "The current frame could not be converted to milliseconds.",
}
local function translate(context, key, fallback, ...)
    local value = fallback
    if context and type(context.translate) == "function" then
        local translated = context.translate(key)
        if translated and translated ~= key then value = translated end
    end
    if select("#", ...) == 0 then return value end
    return string.format(value, ...)
end
local function notify(context, key, fallback, ...)
    local message = translate(context, key, fallback, ...)
    if context and type(context.show) == "function" then
        context.show(message)
    elseif context and type(context.notify_message) == "function" then
        context.notify_message(message)
    elseif context and type(context.notify) == "function" then
        context.notify(key, message)
    elseif aegisub and aegisub.dialog and aegisub.dialog.display then
        aegisub.dialog.display({
            {class = "label", label = message, x = 0, y = 0, width = 45, height = 2},
        }, {translate(context, "btn_ok", "OK")})
    end
    return message
end
local function currentFrameMs(context)
    if context and type(context.current_frame_ms) == "function" then
        return context.current_frame_ms()
    end
    return RheaFoundation.currentFrameMs()
end
local function undo(context, key, fallback, label)
    if context and type(context.undo) == "function" then
        context.undo(key, fallback)
    elseif aegisub and aegisub.set_undo_point then
        aegisub.set_undo_point(label)
    end
end
function Fades.applyFrameFade(subs, sel, mode, context)
    return Rhea.Lines.atomic(subs, function()
        local indices = ShapeCore.selectionIndices(subs, sel)
        if #indices == 0 then
            notify(context, "fade_err_selection", "Select at least one dialogue line.")
            return sel, false
        end
        local frameMs, frameError = currentFrameMs(context)
        if not Core.finiteNumber(frameMs) then
            notify(context, frameError, frameErrors[frameError] or frameErrors.fade_err_frame_read)
            return sel, false
        end
        local updates = {}
        for _, index in ipairs(indices) do
            LineOps.checkCancelled()
            local line = subs[index]
            local startTime, endTime = Core.finiteNumber(line.start_time), Core.finiteNumber(line.end_time)
            if not startTime or not endTime or frameMs < startTime or frameMs >= endTime then
                notify(context, "fade_err_frame_inside", "The current frame must be inside every selected line.")
                return sel, false
            end
            local duration = mode == "in" and frameMs - startTime or endTime - frameMs
            local fades = LineOps.tagCalls(line.text, {"fad","fade"})
            if #fades > 1 or fades[1] and (not fades[1].top_level or fades[1].name == "fade") then
                notify(context, "fade_conflict", "Use a single static \\fad tag on line %d.", index)
                return sel, false
            end
            local other = 0
            if fades[1] then
                local args = LineOps.splitArguments(fades[1].value)
                other = tonumber(args[mode == "in" and 2 or 1])
                if other and other + duration > endTime - startTime then
                    notify(context, "fade_overlap", "The fades would overlap on line %d. Move the video cursor or shorten the other fade.", index)
                    return sel, false
                end
            end
            local updated, updateError = EventOps.setFadeComponent(line.text, mode, math.floor(duration + 0.5))
            if not updated then
                local fallback = updateError == "invalid_fad"
                    and "Line %d contains an invalid \\fad tag."
                    or "Line %d could not be updated."
                notify(context, "fade_err_line", fallback, index)
                return sel, false
            end
            if duration == 0 and other == 0 then updated = fades[1] and LineOps.removeTagCalls(line.text,"fad") or line.text end
            if updated ~= line.text then
                line.text = updated
                updates[#updates + 1] = {index=index, line=line}
            end
        end
        if #updates == 0 then return sel, false end
        for _, update in ipairs(updates) do
            LineOps.checkCancelled()
            subs[update.index] = update.line
        end
        local intro = mode == "in"
        undo(
            context,
            intro and "fade_undo_intro" or "fade_undo_outro",
            intro and "Rhea Signs: fade in from current frame" or "Rhea Signs: fade out from current frame",
            intro and "Frame Fades - fade in" or "Frame Fades - fade out"
        )
        return sel, true
    end)
end
function Fades.cleanup(subs, sel, context)
    local indices = ShapeCore.selectionIndices(subs, sel)
    local groups, count = {}, 0
    for _, index in ipairs(indices) do
        local line = subs[index]
        local key = tostring(line.start_time) .. "\31" .. tostring(line.end_time)
        if not groups[key] then groups[key], count = true, count + 1 end
        if count == 2 then break end
    end
    if count < 2 then
        notify(context, "fade_err_cleanup_groups", "Select at least two timing groups.")
        return sel, false
    end
    local result, changed = Rhea.Lines.atomic(subs, function()
        return EventOps.continuousFadeCleanup(subs, indices)
    end)
    if changed > 0 then
        undo(context, "fade_undo_cleanup", "Rhea Signs: continuous fade cleanup", "Frame Fades - continuous cleanup")
    end
    return result, changed > 0
end
function Fades.run(subs, sel, action, context)
    if action == Rhea.Actions.Fades.In then return Fades.applyFrameFade(subs, sel, "in", context) end
    if action == Rhea.Actions.Fades.Out then return Fades.applyFrameFade(subs, sel, "out", context) end
    if action == Rhea.Actions.Fades.Clean then return Fades.cleanup(subs, sel, context) end
    return sel, false
end
function Fades.main(subs, sel, _, context)
    local fadeIn = translate(context, "fade_action_intro", "In")
    local fadeOut = translate(context, "fade_action_outro", "Out")
    local clean = translate(context, "fade_action_cleanup", "Clean")
    local cancel = translate(context, "fade_cancel", "Cancel")
    local display = context and context.dialog or aegisub.dialog.display
    local button = display({
        {
            class = "label",
            label = translate(context, "fade_prompt", "Choose a fade operation:"),
            x = 0, y = 0, width = 22, height = 1,
        },
    }, {fadeIn, fadeOut, clean, cancel}, {close = cancel})
    if not button or button == cancel then return sel, false end
    if button == fadeIn then return Fades.run(subs, sel, Rhea.Actions.Fades.In, context) end
    if button == fadeOut then return Fades.run(subs, sel, Rhea.Actions.Fades.Out, context) end
    if button == clean then return Fades.run(subs, sel, Rhea.Actions.Fades.Clean, context) end
    return sel, false
end
return Fades
end)()
RheaOps.Shuffle = (function()
local function main(subs, sel, _, context)
    context = context or {}
    local indices = ShapeCore.selectionIndices(subs, sel)
    if #indices < 2 then
        if type(context.notify) == "function" then
            context.notify("tool_err_shuffle_lines", "Select at least two dialogue lines.")
        end
        return sel
    end
    local result, changed = Rhea.Lines.atomic(subs, function()
        return EventOps.shuffleLineText(subs, indices)
    end)
    if changed > 0 and type(context.undo) == "function" then
        context.undo("tool_undo_shuffle_line_text", "Rhea Signs: shuffle line text")
    end
    return result
end
return { main = main }
end)()
RheaOps.ZeroTags = (function()
local ZeroTags = {}
local styleFields = {
    xbord = "outline", ybord = "outline", xshad = "shadow", yshad = "shadow",
    frz = "angle", fsp = "spacing", b = "bold", i = "italic", u = "underline", s = "strikeout",
}
local intrinsicZeros = {frx=0, fry=0, fax=0, fay=0, blur=0, be=0, pbo=0}
local families = {bord={"xbord", "ybord"}, shad={"xshad", "yshad"}, fr={"frz"},
    alpha={"1a", "2a", "3a", "4a"}}
for name in pairs(styleFields) do families[name] = {name} end
for name in pairs(intrinsicZeros) do families[name] = {name} end
for channel = 1, 4 do families[channel .. "a"] = {channel .. "a"} end
local function initialState(style)
    if not style then return {} end
    local state = Core.copy(intrinsicZeros)
    for name, field in pairs(styleFields) do
        local value = style[field]
        state[name] = type(value) == "boolean" and (value and 1 or 0) or Core.finiteNumber(value)
    end
    for channel = 1, 4 do
        local alpha = tostring(style["color" .. channel] or ""):match("^&[Hh](%x%x)%x%x%x%x%x%x&?$")
        state[channel .. "a"] = alpha and tonumber(alpha, 16) or nil
    end
    return state
end
local function tagValue(call)
    if call.name == "alpha" or call.name:match("^[1234]a$") then
        local hex = call.value:match("^%s*&[Hh](%x+)&?%s*$")
        return hex and tonumber(hex, 16) or nil
    end
    if call.value:match("^%s*[+-]?%d*%.?%d*%s*$") then return Core.finiteNumber(call.value) end
end
function ZeroTags.cleanText(text, baseStyle, styles)
    text = tostring(text or "")
    local state, removed, deletions = initialState(baseStyle), 0, {}
    for _, call in ipairs(LineOps.tagCalls(text)) do
        if call.raw:sub(2, #call.name + 1) == call.name then
            if call.name == "r" then
                local name = Rhea.trim(call.value)
                state = call.top_level and initialState(name == "" and baseStyle or (styles or {})[name]) or {}
            else
                local fields = families[call.name]
                if fields then
                    local value = tagValue(call)
                    local redundant = call.top_level and value == 0
                    for _, field in ipairs(fields) do
                        if state[field] ~= 0 then redundant = false end
                    end
                    if redundant then
                        deletions[#deletions + 1] = call
                        removed = removed + 1
                    end

                    for _, field in ipairs(fields) do state[field] = call.top_level and value or nil end
                end
            end
        end
    end
    if removed == 0 then return text, 0 end
    local chunks, cursor = {}, 1
    local i = 1
    while i <= #deletions do
        local block = deletions[i]
        chunks[#chunks + 1] = text:sub(cursor, block.block_start - 1)
        local keep = {}
        cursor = block.block_start
        repeat
            local call = deletions[i]
            keep[#keep + 1] = text:sub(cursor, call.start - 1)
            cursor, i = call.finish + 1, i + 1
        until not deletions[i] or deletions[i].block_start ~= block.block_start
        keep[#keep + 1] = text:sub(cursor, block.block_finish)
        local cleaned = table.concat(keep)
        if not cleaned:match("^{%s*}$") then chunks[#chunks + 1] = cleaned end
        cursor = block.block_finish + 1
    end
    chunks[#chunks + 1] = text:sub(cursor)
    return table.concat(chunks), removed
end
function ZeroTags.main(subs, sel, _, context)
    local tagsChanged, linesChanged = 0, 0
    local styles = Rhea.header(subs).styles
    Rhea.Lines.atomic(subs, function()
        for _, index in ipairs(ShapeCore.selectionIndices(subs, sel)) do
            LineOps.checkCancelled()
            local line = subs[index]
            local text, count = ZeroTags.cleanText(line.text, styles[line.style], styles)
            if count > 0 then
                line.text = text
                subs[index] = line
                tagsChanged, linesChanged = tagsChanged + count, linesChanged + 1
            end
        end
    end)
    if linesChanged > 0 then context.undo("tool_zero_undo", "Rhea Signs: remove redundant zero tags") end
    context.show(string.format(context.translate("tool_zero_done"), tagsChanged, linesChanged))
    return sel
end
return ZeroTags
end)()
RheaOps.FrameChanges = (function()
local Context, UI, Line = AssContext, KiteUI, AMLine
local Media, Util = PyBridge.Media, ArchUtil
local toolName = "Rhea Signs - Split at Visual Changes"
local FC = {}
local FREEZE, KEEP = "Freeze each segment", "Keep animation"
local defaults = {tolerance = 8, global_percent = 0.5, block_percent = 25,
    mode = FREEZE, keep_original = true, remove_guide = false}
local settings
local floor, ceil, min, max, abs = math.floor, math.ceil, math.min, math.max, math.abs
local finite, copy = Core.finiteNumber, LineOps.deepCopy

local function requireValue(condition, message)
    if not condition then error(message, 0) end
end

local function numericArgs(call)
    local values = LineOps.splitArguments(call.value)
    for i, value in ipairs(values) do
        values[i] = finite(value)
        requireValue(values[i], "Non-numeric argument in " .. call.raw)
    end
    return values
end

function FC.guide(text)
    local guide, count, animated = nil, 0, false
    for _, call in ipairs(LineOps.tagCalls(text, {"clip", "iclip"})) do
        if not call.top_level then animated = true
        else
            count = count + 1
            if call.name == "clip" then
                local ok, values = pcall(numericArgs, call)
                if ok and #values == 4 then
                    guide = {x1 = values[1], y1 = values[2], x2 = values[3], y2 = values[4], call = call}
                end
            end
        end
    end
    if count == 1 and not animated then return guide end
end

function FC.options(values, resX, resY, videoW, videoH, guide)
    local out = copy(values)
    for _, key in ipairs({"x1", "y1", "x2", "y2", "tolerance", "global_percent", "block_percent"}) do
        out[key] = finite(out[key])
        requireValue(out[key], "Enter a valid number for " .. key .. ".")
    end
    requireValue(out.x1 >= 0 and out.y1 >= 0 and out.x2 <= resX and out.y2 <= resY
        and out.x2 > out.x1 and out.y2 > out.y1,
        "Choose a nonempty region inside the script resolution.")
    requireValue(out.tolerance >= 0 and out.tolerance <= 255, "Color tolerance must be between 0 and 255.")
    requireValue(out.global_percent >= 0 and out.global_percent <= 100
        and out.block_percent >= 0 and out.block_percent <= 100, "Percentages must be between 0 and 100.")
    requireValue(out.mode == FREEZE or out.mode == KEEP, "Unknown output mode.")
    requireValue(not out.remove_guide or guide, "Only one static rectangular guide can be removed.")
    out.keep_original, out.remove_guide = out.keep_original == true, out.remove_guide == true
    local rect = {x1 = max(1, floor(out.x1 * videoW / resX)), y1 = max(1, floor(out.y1 * videoH / resY)),
        x2 = min(videoW, ceil(out.x2 * videoW / resX)), y2 = min(videoH, ceil(out.y2 * videoH / resY))}
    rect.width, rect.height = rect.x2 - rect.x1, rect.y2 - rect.y1
    requireValue(rect.width > 0 and rect.height > 0, "Choose a region beyond the first pixel row and column.")
    return out, rect
end

function FC.sample(frame, rect, pixels)
    requireValue(frame and type(frame.getPixel) == "function",
        "This build of Aegisub needs frame:getPixel with three numeric RGB channels.")
    local width, height = rect.width, rect.height
    if frame.width and frame.height then
        requireValue(rect.x1 + width <= frame:width() and rect.y1 + height <= frame:height(), "Sample region exceeds the video frame.")
    end
    local raw = {}
    local function row(y, filtered)
        LineOps.checkCancelled()
        filtered = filtered or {}
        for x = 0, width - 1 do
            local r, g, b = frame:getPixel(rect.x1 + x, rect.y1 + y)
            requireValue(type(r) == "number" and type(g) == "number" and type(b) == "number"
                and r >= 0 and r <= 255 and g >= 0 and g <= 255 and b >= 0 and b <= 255,
                "getPixel returned invalid RGB channels.")
            local i = x * 3
            raw[i + 1], raw[i + 2], raw[i + 3] = r, g, b
        end
        for x = 0, width - 1 do
            local i, left, right = x * 3, max(0, x - 1) * 3, min(width - 1, x + 1) * 3
            for channel = 1, 3 do
                filtered[i + channel] = raw[left + channel] + 2 * raw[i + channel] + raw[right + channel]
            end
        end
        return filtered
    end
    local current = row(0)
    local above, below = current, height > 1 and row(1) or current
    pixels = pixels or {}
    for y = 0, height - 1 do
        local offset = y * width * 3
        for i = 1, width * 3 do pixels[offset + i] = (above[i] + 2 * current[i] + below[i]) / 16 end
        local reuse = above ~= current and above or nil
        above, current = current, below
        if y + 2 < height then below = row(y + 2, reuse) else below = current end
    end
    return pixels
end

function FC.different(left, right, width, height, options)
    local globalLimit = max(1, ceil(width * height * options.global_percent / 100))
    local total = 0
    for by = 0, height - 1, 8 do
        LineOps.checkCancelled()
        for bx = 0, width - 1, 8 do
            local lastX, lastY = min(width - 1, bx + 7), min(height - 1, by + 7)
            local blockLimit = max(1, ceil((lastX - bx + 1) * (lastY - by + 1) * options.block_percent / 100))
            local changed = 0
            for y = by, lastY do
                for x = bx, lastX do
                    local i = (y * width + x) * 3
                    if max(abs(left[i + 1] - right[i + 1]), abs(left[i + 2] - right[i + 2]),
                        abs(left[i + 3] - right[i + 3])) > options.tolerance then
                        changed, total = changed + 1, total + 1
                        if changed >= blockLimit or total >= globalLimit then return true end
                    end
                end
            end
        end
    end
    return false
end

function FC.analyze(source, rect, options)
    local first, finish = Context.frameRange(source)
    requireValue(first and finish and finish > first, "The line covers no available video frames.")
    local runs, previous, anchor = {}, nil, nil
    local available, new = pcall(require, "table.new")
    local buffers = {}
    local started = os.clock()
    for frameNumber = first, finish - 1 do
        LineOps.progress("Split at Visual Changes · Reading frame " .. frameNumber, 100 * (frameNumber - first) / (finish - first))
        local ok, frame = pcall(aegisub.get_frame, frameNumber, false)
        requireValue(ok and frame, "Cannot read frame " .. frameNumber .. ".")
        local slot = 1
        while buffers[slot] and (buffers[slot] == previous or buffers[slot] == anchor) do slot = slot+1 end
        local pixels = FC.sample(frame, rect, buffers[slot] or (available and new(rect.width * rect.height * 3, 0) or {}))
        buffers[slot] = pixels
        frame = nil
        local changed = not previous or FC.different(pixels, previous, rect.width, rect.height, options)
            or (anchor ~= previous and FC.different(pixels, anchor, rect.width, rect.height, options))
        if changed then
            local boundary = #runs == 0 and source.start_time or Media.msFromFrame(frameNumber)
            requireValue(finite(boundary) and boundary >= source.start_time and boundary < source.end_time,
                "The timecodes place a cut outside the line.")
            if #runs > 0 then
                requireValue(boundary > runs[#runs].start_time, "The timecodes produce an empty segment.")
                runs[#runs].end_time, runs[#runs].end_frame = boundary, frameNumber
            end
            runs[#runs + 1] = {first_frame = frameNumber, start_time = boundary}
            anchor = pixels
        end
        previous = pixels
    end
    runs[#runs].end_time, runs[#runs].end_frame = source.end_time, finish
    LineOps.progress("Split at Visual Changes complete", 100)
    return {runs = runs, first_frame = first, end_frame = finish, frame_count = finish - first,
        cpu_seconds = os.clock() - started, rect = rect}
end

function FC.validateAnimation(source, mode)
    local duration = source.end_time - source.start_time
    requireValue(not tostring(source.effect or ""):lower():match("^%s*scroll")
        and not tostring(source.effect or ""):lower():match("^%s*banner"),
        "Split at Visual Changes cannot split Scroll or Banner effects.")
    local counts = {}
    for _, call in ipairs(LineOps.tagCalls(source.text)) do
        local name = call.name
        if name == "k" or name == "kf" or name == "ko" or name == "kt" then
            requireValue(false, "Cannot split karaoke (" .. call.raw .. ").")
        elseif name == "t" then
            requireValue(call.top_level, "Nested transforms are unsupported.")
            local transform, err = Context.transform(call.value, duration, 0)
            requireValue(transform, err)
            requireValue(transform.accel > 0 and transform.endTime > transform.startTime,
                "Use positive acceleration and increasing transform times.")

            for _, nested in ipairs(LineOps.tagCalls("{" .. transform.payload .. "}")) do
                if nested.name == "clip" or nested.name == "iclip" then
                    local ok, args = pcall(numericArgs, nested)
                    requireValue(ok and #args == 4, "Use a rectangular clip for animation inside \\t.")
                elseif nested.name == "move" or nested.name == "fad" or nested.name == "fade" then
                    requireValue(false, "Unsupported timed tag inside \\t, " .. nested.raw)
                end
            end
        elseif name == "clip" or name == "iclip" then
            if call.top_level then
                requireValue(not counts.clip, "Use one base clip.")
                counts.clip = call
            else
                requireValue(not counts.animatedClip or counts.animatedClip == name, "Use one clip type for all transforms.")
                counts.animatedClip = name
            end
        elseif name == "pos" then
            requireValue(call.top_level and not counts.pos, "Use one static position.")
            counts.pos = 1
        elseif name == "move" or name == "fad" or name == "fade" then
            counts[name] = (counts[name] or 0) + 1
            local args = numericArgs(call)
            requireValue(call.top_level and counts[name] == 1, "Duplicate or nested timed tag, " .. call.raw)
            requireValue((name == "move" and (#args == 4 or #args == 6))
                or (name == "fad" and #args == 2) or (name == "fade" and #args == 7), "Invalid arguments in " .. call.raw)
            if name == "fad" then
                requireValue(args[1] >= 0 and args[2] >= 0 and args[1] + args[2] <= duration,
                    "Use nonnegative, nonoverlapping durations for \\fad.")
            elseif name == "fade" then
                requireValue(args[1] >= 0 and args[1] <= 255 and args[2] >= 0 and args[2] <= 255
                    and args[3] >= 0 and args[3] <= 255 and args[4] <= args[5]
                    and args[5] <= args[6] and args[6] <= args[7], "Invalid values or times in " .. call.raw)
            end
        end
    end
    requireValue(not (counts.fad and counts.fade), "Use either \\fad or \\fade.")
    requireValue(not (counts.pos and counts.move), "Use either \\pos or \\move.")
    if counts.animatedClip and counts.clip then
        local ok, args = pcall(numericArgs, counts.clip)
        requireValue(ok and #args == 4 and counts.clip.name == counts.animatedClip, "Use matching rectangular clips for animation.")
    end
end

local samplingASS = setmetatable({}, {__index = ASS})
function samplingASS:parse(line)
    local parsed = ASS:parse(line)
    local function colors(collection)
        local result = Core.copy(collection)
        result.tags = Core.copy(collection.tags)
        for name, tag in pairs(result.tags) do
            if tag.class == ASS.Tag.Color then
                tag = tag:copy()
                for _, channel in ipairs({"r", "g", "b"}) do
                    tag[channel].lerp = function(self, target, factor)
                        local value = self:copy()
                        value.value = (1 - factor) * self.value + target.value * factor
                        return value
                    end
                end
                result.tags[name] = tag
            end
        end
        return result
    end
    return {getEffectiveTags = function(_, ...) return colors(parsed:getEffectiveTags(...)) end,
        getDefaultTags = function(_, ...) return colors(parsed:getDefaultTags(...)) end}
end

local function freezeText(source, now, context)
    local text = Context.sampleTransforms(source, now, samplingASS, Line, context)
    if text:find("clip",1,true) then
        text = LineOps.mapTagCalls(text, {"clip","iclip"}, function(_, i, calls)
            if i < #calls then return false end
        end):gsub("{%s*}", "")
    end
    local duration = source.end_time - source.start_time
    local x, y = Context.explicitPosition(text, duration, now)
    text = Context.samplePosition(text, duration, now)
    if x then

        text = LineOps.mapTagCalls(text, "pos", function(call)
            if call.top_level then return string.format("\\pos(%.9f,%.9f)", x, y) end
        end)
    end
    text = LineOps.mapTagCalls(text, {"fad", "fade"}, function(call)
        if not call.top_level then return end
        local v = numericArgs(call)
        if call.name == "fad" then v = {255, 0, 255, 0, v[1], duration - v[2], duration} end
        local a1, a2, a3, t1, t2, t3, t4 = unpack(v)
        local alpha

        if now < t1 then alpha = a1
        elseif now < t2 then local factor = (now - t1) / (t2 - t1); alpha = a1 * (1 - factor) + a2 * factor
        elseif now < t3 then alpha = a2
        elseif now < t4 then local factor = (now - t3) / (t4 - t3); alpha = a2 * (1 - factor) + a3 * factor
        else alpha = a3 end
        alpha = floor(alpha)
        return string.format("\\fade(%d,%d,%d,0,0,0,0)", alpha, alpha, alpha)
    end)

    return Context.sampleFade(source, text, now)
end

function FC.buildOutput(source, analysis, options, context, guide)
    FC.validateAnimation(source, options.mode)
    local base = copy(source)
    if options.remove_guide then
        requireValue(guide and base.text:sub(guide.call.start, guide.call.finish) == guide.call.raw,
            "The guide no longer matches the analyzed line.")
        base.text = LineOps.removeTagCalls(base.text, {clip=true})
    end
    local samplingSource = Core.copy(base)
    samplingSource.parentCollection = context
    local start = Util.round_to_cs(base.start_time)
    local duration = Util.round_to_cs(base.end_time) - start
    local output = {}
    for _, run in ipairs(analysis.runs) do
        LineOps.checkCancelled()
        local line = copy(base)
        line.start_time, line.end_time = Util.round_to_cs(run.start_time), Util.round_to_cs(run.end_time)
        requireValue(line.end_time > line.start_time, "The segment is shorter than ASS timing precision.")
        if options.mode == KEEP then
            line.text = Context.retimeText(base.text, duration, line.start_time - start)
        else
            local now = Util.exact_ms_from_frame(run.first_frame) - start
            line.text = freezeText(samplingSource, now, context)
        end
        output[#output + 1] = line
    end
    return output
end

function FC.apply(subs, index, source, output, keepOriginal)
    requireValue(#output > 0, "No lines generated.")
    return LineOps.transaction(subs, toolName, function()
        local insertAt = index
        if keepOriginal then
            local original = copy(source)
            original.comment = true
            subs[index] = original
            insertAt = index + 1
        else subs.delete(index) end
        local selection = LineOps.insertLines(subs, {{index = insertAt, lines = output}})
        LineOps.checkCancelled()
        return selection, selection[1]
    end)
end

local function optionsDialog(values, resX, resY, guide)
    local controls = {
        {class="label", label="Fixed region in ASS coordinates (" .. resX .. " × " .. resY .. "). Only the video is sampled.", x=0,y=0,width=8},
        {class="label", label=guide and "Rectangular clip detected. Adjust the sample region without changing the clip." or "Enter coordinates or draw a static rectangular clip and reopen this tool.", x=0,y=1,width=8},
    }
    for i, key in ipairs({"x1", "y1", "x2", "y2"}) do
        controls[#controls+1] = {class="label", label=key, x=(i-1)*2,y=2,width=1}
        controls[#controls+1] = {class="edit", name=key, value=tostring(values[key] or ""), x=(i-1)*2+1,y=2,width=1}
    end
    local fields = {{"tolerance", "Color difference (0–255)"}, {"global_percent", "Minimum change across the region (%)"}, {"block_percent", "Minimum change per 8 × 8 block (%)"}}
    for i, field in ipairs(fields) do
        controls[#controls+1] = {class="label", label=field[2], x=0,y=i+2,width=5}
        controls[#controls+1] = {class="floatedit", name=field[1], value=values[field[1]], min=0,max=i==1 and 255 or 100,x=5,y=i+2,width=3}
    end
    controls[#controls+1] = {class="label", label="Output", x=0,y=6,width=2}
    controls[#controls+1] = {class="dropdown", name="mode", items={FREEZE,KEEP}, value=values.mode,x=2,y=6,width=6}
    controls[#controls+1] = {class="checkbox", name="keep_original", label="Keep the original as a comment",value=values.keep_original,x=0,y=7,width=8}
    if guide then controls[#controls+1] = {class="checkbox",name="remove_guide",label="Remove the guide clip from the result",value=values.remove_guide,x=0,y=8,width=8} end
    controls[#controls+1] = {class="label",label="Motion counts as a change. Single-frame segments are preserved.",x=0,y=9,width=8}
    return aegisub.dialog.display(controls, {"Analyze", "Cancel"}, {ok="Analyze",close="Cancel"})
end

function FC.report(analysis, options)
    local rows = {string.format("Frames: %d. Output lines: %d. Region: %d × %d pixels. CPU time: %.3f s.",
        analysis.frame_count, #analysis.runs, analysis.rect.width, analysis.rect.height, analysis.cpu_seconds),
        "Mode · " .. options.mode, "Frame numbers start at zero and include the last frame shown.", ""}
    for i, run in ipairs(analysis.runs) do
        rows[#rows+1] = string.format("%d. Frames %d–%d (%d) | %.0f–%.0f ms", i, run.first_frame,
            run.end_frame - 1, run.end_frame - run.first_frame, run.start_time, run.end_time)
    end
    return table.concat(rows, "\n")
end

function FC.run(subs, selection)
    requireValue(#selection == 1 and subs[selection[1]].class == "dialogue" and not subs[selection[1]].comment,
        "Select one uncommented dialogue line. Empty text is allowed.")
    local index, source = selection[1], copy(subs[selection[1]])
    requireValue(finite(source.start_time) and finite(source.end_time) and source.end_time > source.start_time,
        "The line must have a positive duration.")
    requireValue(type(aegisub.get_frame) == "function", "Use an Aegisub build with video frame access.")
    local props = aegisub.project_properties()
    requireValue(props and props.video_file and props.video_file ~= "", "Open a video before analysis.")
    local videoW, videoH = aegisub.video_size()
    local resX, resY = LineOps.scriptResolution(subs)
    requireValue(finite(videoW) and finite(videoH) and videoW > 0 and videoH > 0
        and finite(resX) and finite(resY) and resX > 0 and resY > 0, "Cannot determine the video and script resolutions.")
    local guide = FC.guide(source.text)
    settings = settings or UI.settings(script_namespace .. ".FrameChanges", script_version, {main = defaults}, {})
    local values = settings:values("main")
    values.mode = values.mode == KEEP and KEEP or FREEZE
    values.remove_guide = false
    if guide then for _, key in ipairs({"x1","y1","x2","y2"}) do values[key] = guide[key] end end
    while true do
        local button, entered = optionsDialog(values, resX, resY, guide)
        if button ~= "Analyze" then return selection end
        entered.remove_guide = guide and entered.remove_guide or false
        values = entered
        local ok, options, rect = pcall(FC.options, values, resX, resY, videoW, videoH, guide)
        if not ok then UI.message(options, {title=toolName})
        else
            local valid, problem = pcall(FC.validateAnimation, source, options.mode)
            if not valid then UI.message(problem, {title=toolName})
            else
                local analysis = FC.analyze(source, rect, options)
                local action = UI.message(FC.report(analysis, options), {title=toolName,
                    buttons={"Generate", "Adjust", "Cancel"}, close="Cancel", width=65,height=18})
                if action == "Generate" then
                    local output = FC.buildOutput(source, analysis, options, options.mode == FREEZE and Rhea.header(subs) or nil, guide)
                    local result, active = FC.apply(subs, index, source, output, options.keep_original)
                    settings:update("main", options)
                    local saved, saveError = settings:write()
                    if not saved then UI.message("Lines created. Cannot save preferences.\n" .. tostring(saveError), {title=toolName}) end
                    return result, active
                elseif action ~= "Adjust" then return selection end
            end
        end
    end
end

function FC.main(subs, selection)
    local ok, result, active = pcall(FC.run, subs, selection)
    if ok then return result, active end
    if aegisub.progress.is_cancelled() then return selection end
    UI.message(tostring(result), {title=toolName})
    return selection
end

return FC
end)()

RheaOps.AEKeyframes = {main=function(subs, sel)
    if not PyBridge then showMsg("After Effects Keyframes requires kite.PyBridge."); return end
    local FPS = PyBridge.Media.frameRate(1, 241) or PyBridge.Media.frameRate(1, 2) or 24000 / 1001
    local context = Rhea.header(subs)
    local sx, sy = fastSignsRes(context.meta)
    local vw, vh
    if aegisub.video_size then vw,vh = aegisub.video_size() end
    vw, vh = vw and vw > 0 and vw or sx, vh and vh > 0 and vh or sy
    if not sx or not sy then showMsg("Cannot determine the script resolution."); return end
    local frameMs = 1000 / FPS
    local outPos = { "Adobe After Effects 6.0 Keyframe Data\n", "\tUnits Per Second\t" .. FPS .. "\n",
                      "\tSource Width\t" .. vw .. "\n", "\tSource Height\t" .. vh .. "\n",
                      "\tSource Pixel Aspect Ratio\t1\n", "\tComp Pixel Aspect Ratio\t1\n\n",
                      "Position\n\tFrame\tX pixels\tY pixels\tZ pixels\n" }
    local outScale = { "\nScale\n\tFrame\tX percent\tY percent\tZ percent\n" }
    local outRot   = { "\nRotation\n\tFrame\tDegrees\n" }
    local gframe = 0
    for _, idx in ipairs(ShapeCore.selectionIndices(subs,sel)) do
        LineOps.checkCancelled()
        local line = subs[idx]
        local duration = line.end_time - line.start_time
        if duration > 0 then
            local first, finish = AssContext.frameRange(line)
            local nf = first and finish - first or math.max(1, math.floor(duration / frameMs + 0.5))
            local px,py,position = AssContext.position(line,context)
            if not px or not py then showMsg("Cannot determine the position of line " .. idx .. "."); return end
            local motion = position and position.name == "move" and "{" .. position.raw .. "}"
            local head = line.text
            for _, section in ipairs(LineOps.scanSections(head)) do
                if section.type == "drawing" or section.type == "text" and section.text:find("%S") then
                    head = head:sub(1,section.start - 1)
                    break
                end
            end
            local base = context.styles[line.style] or context.styles.Default or {}
            local fscx, fscy, frz, animated
            local function sample(elapsed)
                local function reset(style)
                    fscx, fscy, frz = style.scale_x or 100, style.scale_y or 100, style.angle or 0
                end
                reset(base)
                AssContext.visitTags(head,duration,elapsed,function(tag,factor,nested)
                    if tag.name == "r" then reset(context.styles[tag.value] or base); return end
                    local v = Core.finiteNumber(tag.value)
                    if not v then return end
                    if tag.name == "fscx" then fscx = fscx + (v - fscx) * factor
                    elseif tag.name == "fscy" then fscy = fscy + (v - fscy) * factor
                    elseif tag.name == "frz" or tag.name == "fr" then frz = frz + (v - frz) * factor
                    else return end
                    animated = animated or nested
                end)
            end
            sample(0)
            for localFrame = 0, nf - 1 do
                if localFrame % 128 == 0 then LineOps.checkCancelled() end
                if motion or animated then
                    local elapsed = first and math.max(0,ArchUtil.exact_ms_from_frame(first + localFrame) - line.start_time) or localFrame * frameMs
                    if motion then px, py = AssContext.explicitPosition(motion,duration,elapsed) end
                    if animated and (elapsed > 0 or localFrame > 0) then sample(elapsed) end
                end
                outPos[#outPos+1] = string.format("\t%d\t%s\t%s\t0\n", gframe, px*vw/sx, py*vh/sy)
                outScale[#outScale+1] = string.format("\t%d\t%s\t%s\t%s\n", gframe, fscx, fscy, fscx)
                outRot[#outRot+1] = string.format("\t%d\t%s\n", gframe, frz)
                gframe = gframe + 1
            end
        end
    end
    if gframe == 0 then showMsg("Select a non-comment line with a positive duration."); return end
    LineOps.checkCancelled()
    table.insert(outRot, "\nEnd of Keyframe Data")
    local payload = table.concat(outPos) .. table.concat(outScale) .. table.concat(outRot)
    if RheaConfig.choice("ae_output") == "Aegisub window" or type(aegisub.dialog.save) ~= "function" then
        aegisub.dialog.display({
            {class="label", label="After Effects Keyframes\nClick the text, then press Ctrl+A and Ctrl+C to copy it.", x=0, y=0, width=42, height=2},
            {class="textbox", name="keyframes", text=payload, x=0, y=2, width=42, height=16}
        }, {"Close"}, {close="Close"})
        return
    end
    local savePath = aegisub.dialog.save("Save AE keyframe data", "", "ae_keyframes.txt", "*.txt", false)
    if not savePath or savePath == "" then return end
    local ok, message = PyBridge.writeFile(savePath, payload)
    if ok then showMsg("After Effects Keyframes: " .. savePath); return end
    showMsg("Cannot write: " .. savePath .. "\n" .. tostring(message or ""))
end}

RheaOps.StyleTags = {main=function(subs, sel, _, context) return AssContext.styleBake.run(subs,ShapeCore.selectionIndices(subs,sel),context) end}
Rhea.Actions.Tools.AEKeyframes = "After Effects Keyframes"
Rhea.Actions.Tools.StyleTags = "Style to Tags"
Rhea.Actions.Tools.FrameChanges = "Split at Visual Changes"
Rhea.Actions.Tools.ZeroTags = "Remove Redundant Zero Tags"
Rhea.Actions.Tools.Builder = "Sign Builder"
Rhea.Actions.Tools.Matte = "Matte2Draw"
RheaOps.ToolboxActions = {}
RheaOps.Registry = {[Rhea.Actions.Tools.Shapes] = RheaOps.Shapes}
local function addTool(name, tool)
    RheaOps.ToolboxActions[#RheaOps.ToolboxActions+1] = name
    RheaOps.Registry[name] = tool
end
RheaOps.Registry[Rhea.Actions.Tools.Matte] = RheaOps.Matte
addTool(Rhea.Actions.Tools.Builder, {main = RheaOps.Tools.fastSigns})
addTool(Rhea.Actions.Tools.AEKeyframes, RheaOps.AEKeyframes)
addTool(Rhea.Actions.Tools.FrameChanges, RheaOps.FrameChanges)
addTool(Rhea.Actions.Tools.StyleTags, RheaOps.StyleTags)
addTool(Rhea.Actions.Tools.ZeroTags, RheaOps.ZeroTags)
addTool(Rhea.Actions.Tools.FontStyles, RheaOps.FontStyles)
addTool(Rhea.Actions.Tools.Fades, RheaOps.Fades)
addTool(Rhea.Actions.Tools.Shuffle, RheaOps.Shuffle)
function RheaOps.context()
    return {
        translate = L,
        ["current_frame_ms"] = RheaFoundation.currentFrameMs,
        dialog = function(spec, buttons, options)
            return aegisub.dialog.display(spec, buttons, options)
        end,
        notify = function(key, fallback)
            local message = L(key)
            if message == key then message = fallback end
            if aegisub and aegisub.log then pcall(aegisub.log, tostring(message or "") .. "\n") end
        end,
        ["notify_message"] = function(message)
            if aegisub and aegisub.log then pcall(aegisub.log, tostring(message or "") .. "\n") end
        end,
        undo = function(key, fallback)
            local label = L(key)
            if label == key then label = fallback end
            if aegisub and aegisub.set_undo_point then aegisub.set_undo_point(label) end
        end,
        show = function(message)
            return showMsg(tostring(message or ""), nil, {width=60, height=8})
        end,
        confirm = function(message)
            local apply, cancel = L("sh_apply"), L("sh_cancel")
            local button = aegisub.dialog.display({
                {class="textbox", value=tostring(message or ""), x=0, y=0, width=56, height=10}
            }, {apply, cancel}, {ok=apply, close=cancel})
            return button == apply
        end,
    }
end
local shapeDefaults = {
    perimeter_mode = "Exterior contours only",
    optimizer_mode = "Auto",
    intensity = "Balanced",
    threshold = 0,
    max_bands = 8,
    show_summary = false,
}
local shapeConfig = RheaConfig.section("sh", shapeDefaults)
function RheaOps.Tools.dropdownMenu(items)
    local values, raw, shown = dropdownData(items)
    return {items = values, raw = raw, shown = shown}
end
local function conflict(r)
    local p, m, h, s, t = r.pk_action, r.dr_action, r.shape_action, r.so_action, r.tool_action
    local tools, shapes = Rhea.Actions.Tools, Rhea.Actions.Shapes
    local function warn(a,b,why)
        return a .. " + " .. b .. "\n" .. why .. "\nClear one action and press Execute again."
    end
    local edit = t ~= "" and t ~= tools.FontStyles
    local maskLabel = m == "AutoMask" and "AutoMask Simple" or m
    local create = m == "Create Mask"
    local manual = create or m == "Convert to Mask" or m == "Replace Mask"
    local fromClip = manual and r.dr_mask_source == "from clip"
    local project, reverse = p == "Clip to Perspective", p == "Perspective to Clip"
    if project and m == "AutoMask" then
        return "Clip to Perspective + AutoMask Simple\nBoth actions need the original guide.\nUse the Clip2Sign button to create the text and mask."
    end
    if reverse and (fromClip or m == "AutoMask" or s == "Curve Text") then
        return warn(p, (fromClip or m == "AutoMask") and maskLabel or s, "Run Perspective to Clip first, then check the new guide.")
    end
    if project and fromClip then return warn(p,m,"Both actions use the same guide.") end
    if fromClip and (h == shapes.Inside or h == shapes.Texture or h == shapes.ToShape) then
        return warn(m,h,"Create Mask removes the clip from the source line.")
    end
    if fromClip and s == "Curve Text" then return warn(m,s,"Curve Text needs the clip used by the mask.") end
    if m == "AutoMask" or m == "Convert to Mask" then
        local other = p ~= "" and p or h ~= "" and h or s ~= "" and s or edit and t
        if other then return warn(maskLabel,other,m == "AutoMask" and "AutoMask Simple comments out the original line." or "The mask replaces the original content.") end
    end
    if m == "Replace Mask" then
        local other = p ~= "" and p or h ~= "" and h or s ~= "" and s
        if other then return warn(m,other,"Replace Mask changes the drawing and its geometry.") end
    end
    if p ~= "" and h ~= "" and h ~= shapes.Simplify then
        return warn(p,h,"Both actions change drawing geometry.")
    end
    if s ~= "" and s ~= "Typewriter" and p ~= "" then
        return warn(p,s,"The character layout replaces the original geometry.")
    end
    local replaces = h == shapes.Perimeter or h == shapes.Optimize or h == shapes.Inside
        or h == shapes.Texture or h == shapes.ToShape
    if replaces or s ~= "" and s ~= "Typewriter" then
        local split = replaces and h or s
        local other = split == h and s ~= "" and s or edit and t
        if other then return warn(split,other,"The first action changes which lines are active.") end
    end
    if t == tools.Builder or t == tools.Shuffle then
        local other = p ~= "" and p or h ~= "" and h or s ~= "" and s or manual and not create and m
        if other then return warn(other,t,"The Toolbox action replaces or moves the original content.") end
    end
end

local function execute(subs, sel, active, r, count)
    if count>1 then
        sel = ShapeCore.selectionIndices(subs,sel)
        if #sel==0 then showMsg("Select an uncommented dialogue line."); return end
    end
    local rows, first = sel, active or sel[1]
    if r.pk_action ~= "" then
        local ok, result = RheaOps.Perspective.run(subs,sel,{
            mode = r.pk_action, map = r.pk_map, orgm = r.pk_orgm,
            set_sx = r.pk_set_sx, sx = tonumber(r.pk_sx) or 100,
            set_sy = r.pk_set_sy, sy = tonumber(r.pk_sy) or 100,
            qscale = tonumber(r.pk_qscale) or 100, remove_guide = r.pk_remove_guide,
        })
        if not ok then return end
        if type(result) == "table" then rows, first = result, result[1] end
    end
    local mask = r.dr_action
    if mask == "AutoMask" then
        local ok, result = RheaOps.Perspective.run(subs,sel,{mode=mask,autoMask=true})
        if not ok then return end
        rows, first = result, result[1]
    elseif mask == "Save Shape" or mask == "Delete Shape" then
        local name = Rhea.trim(r.dr_save_name or "")
        local ok, err
        if mask == "Save Shape" then
            ok,err = RheaOps.Masks.saveMask(name,subs[sel[1]].text)
        else
            ok,err = RheaOps.Masks.deleteMask(name)
        end
        if not ok then showMsg(tostring(err or "Cannot update the shape library.")) return rows, first end
    elseif mask ~= "" then
        local result, changed = RheaOps.Masks.run(subs, sel, {
            mask_source = r.dr_mask_source, alignment = r.dr_alignment,
            create_layer = mask == "Create Mask", replace_mask = mask == "Replace Mask",
            use_alpha = r.dr_use_alpha, alpha_value = r.dr_alpha_value,
            use_color = r.dr_use_color, color_value = r.dr_mask_color,
        })
        if not changed then return rows, first end
        rows, first = result, result[1]
        if mask == "Create Mask" and (r.shape_action ~= "" or r.so_action ~= "" or r.tool_action ~= "") then
            local original = {}
            for i, index in ipairs(sel) do
                original[i] = result[i]
                if index == active then first = result[i] end
            end
            sel, active, rows = original, first, original
        end
    end
    if r.shape_action ~= "" then
        local opts = {
            perimeter_mode = r.shape_perimeter_mode, optimizer_mode = r.shape_optimizer_mode,
            intensity = r.shape_intensity, threshold = tonumber(r.shape_threshold) or shapeDefaults.threshold,
            max_bands = tonumber(r.shape_max_bands) or shapeDefaults.max_bands,
            show_summary = r.shape_show_summary == true,
        }
        shapeConfig.write(opts)
        opts.action, opts.mode = r.shape_action, opts.optimizer_mode
        local result, changed = RheaOps.Shapes.main(subs, sel, active, opts, RheaOps.context())
        if not changed then return rows, first end
        rows, first = result, result[1]
    end
    if r.so_action ~= "" then
        local result, changed = RheaOps.Sign.run(subs, sel, {
            op = RheaOps.Sign.actions[r.so_action], type_mode = r.so_type_mode,
            vertical_gap = tonumber(r.so_vertical_gap) or 0, circ_rot = r.so_circ_rot,
            circ_radio = tonumber(r.so_circ_radio) or 0, circ_track = tonumber(r.so_circ_track) or 0,
            circ_invert = r.so_circ_invert, circ_delete = r.so_circ_delete,
        })
        if not changed then return rows, first end
        rows, first = result, result[1]
    end
    if r.tool_action ~= "" then
        if r.tool_action == Rhea.Actions.Tools.FontStyles then sel, active = rows, first end
        local result, focus = RheaOps.Registry[r.tool_action].main(subs, sel, active, RheaOps.context())
        if type(result) == "table" and #result > 0 then
            return result, type(focus) == "number" and focus or result == sel and active or result[1]
        end
        if count == 1 then return end
    end
    return rows, first
end

function RheaOps.Tools.main(subs, sel, active)
    RheaConfig.load()
    if not sel or #sel == 0 then showMsg(L("err_no_selection")); return end
    local pkc = RheaOps.Perspective.loadConfig()
    local drc = RheaOps.Masks.loadConfig()
    local soc = RheaOps.Sign.loadConfig()
    local shc = shapeConfig.read()
    local state = {
        pk_action = "", pk_map = pkc.map or "ABCD (exact copy)", pk_orgm = pkc.orgm or "3 minimize fax",
        pk_set_sx = pkc.set_sx or false, pk_sx = pkc.sx or 100,
        pk_set_sy = pkc.set_sy or false, pk_sy = pkc.sy or 100,
        pk_qscale = pkc.qscale or 100, pk_remove_guide = pkc.remove_guide ~= false,
        dr_action = "", dr_mask_source = drc.mask_source or "from clip",
        dr_alignment = drc.alignment or "an7",
        dr_use_alpha = drc.use_alpha or false, dr_alpha_value = drc.alpha_value or "80",
        dr_use_color = drc.use_color ~= false, dr_mask_color = currentConfig.mask_color, dr_save_name = "",
        so_action = "", so_type_mode = soc.type_mode or "Frame",
        so_vertical_gap = tonumber(soc.vertical_gap) or 0,
        so_circ_rot = soc.circ_rot or "Normal", so_circ_radio = soc.circ_radio or 0,
        so_circ_track = soc.circ_track or 0, so_circ_invert = soc.circ_invert or false,
        so_circ_delete = soc.circ_delete or false,
        shape_action = "",
        shape_perimeter_mode = RheaFoundation.choose(shc.perimeter_mode, Rhea.Actions.Shapes.PerimeterModes, shapeDefaults.perimeter_mode),
        shape_optimizer_mode = RheaFoundation.choose(shc.optimizer_mode, ShapeOptimizer.modes, shapeDefaults.optimizer_mode),
        shape_intensity = RheaFoundation.choose(shc.intensity, ShapeOptimizer.intensities, shapeDefaults.intensity),
        shape_threshold = RheaFoundation.configNumber(shc.threshold, shapeDefaults.threshold, 0, 0.25),
        shape_max_bands = RheaFoundation.configNumber(shc.max_bands, shapeDefaults.max_bands, 2),
        shape_show_summary = shc.show_summary == true,
        tool_action = "",
    }
    local menus = {
        perspectiveAction = RheaOps.Tools.dropdownMenu(RheaOps.Perspective.modes),
        perspectiveMap = RheaOps.Tools.dropdownMenu(RheaOps.Perspective.mapNames),
        perspectiveOrigin = RheaOps.Tools.dropdownMenu(RheaOps.Perspective.orgModes),
        signAction = RheaOps.Tools.dropdownMenu(RheaOps.Sign.actionItems),
        signType = RheaOps.Tools.dropdownMenu(RheaOps.Sign.typeModes),
        signRotation = RheaOps.Tools.dropdownMenu(RheaOps.Sign.rotations),
        maskAction = RheaOps.Tools.dropdownMenu(RheaOps.Masks.actionItems),
        maskSource = RheaOps.Tools.dropdownMenu(RheaOps.Masks.maskNames()),
        maskAlignment = RheaOps.Tools.dropdownMenu(RheaOps.Masks.alignments),
        maskAlpha = RheaOps.Tools.dropdownMenu(RheaOps.Masks.alphaValues),
        shapeAction = RheaOps.Tools.dropdownMenu(Rhea.Actions.Shapes.Items),
        shapePerimeter = RheaOps.Tools.dropdownMenu(Rhea.Actions.Shapes.PerimeterModes),
        shapeMode = RheaOps.Tools.dropdownMenu(ShapeOptimizer.modes),
        shapeIntensity = RheaOps.Tools.dropdownMenu(ShapeOptimizer.intensities),
        tool = RheaOps.Tools.dropdownMenu(RheaOps.ToolboxActions),
    }
    local dropdownMaps = {
        pk_action = menus.perspectiveAction.raw, pk_map = menus.perspectiveMap.raw, pk_orgm = menus.perspectiveOrigin.raw,
        so_action = menus.signAction.raw, so_type_mode = menus.signType.raw, so_circ_rot = menus.signRotation.raw,
        dr_action = menus.maskAction.raw, dr_mask_source = menus.maskSource.raw, dr_alignment = menus.maskAlignment.raw, dr_alpha_value = menus.maskAlpha.raw,
        shape_action = menus.shapeAction.raw, shape_perimeter_mode = menus.shapePerimeter.raw,
        shape_optimizer_mode = menus.shapeMode.raw, shape_intensity = menus.shapeIntensity.raw,
        tool_action = menus.tool.raw,
    }
    while true do
        local columns = {mask = 0, perspective = 5, shape = 0, sign = 5}
        local d = {
            { class="label", label=sectionTitle("title_masks"), x=columns.mask, y=0, width=5, height=1 },
            { class="label", label=L("lbl_mask"), x=columns.mask, y=1, width=1, height=1 },
            { class="dropdown", name="dr_action", hint="Create Mask keeps the text. Convert to Mask replaces it. Replace Mask edits a drawing. AutoMask Simple samples the frame and copies any text above the mask without the clip.", items=menus.maskAction.items, value=shownChoice(menus.maskAction.shown, state.dr_action), x=columns.mask + 1, y=1, width=4, height=1 },
            { class="label", label=L("lbl_source"), x=columns.mask, y=2, width=1, height=1 },
            { class="dropdown", name="dr_mask_source", hint="Manual masks use the selected source. AutoMask Simple reads a single clip, including closed curves and holes.", items=menus.maskSource.items, value=shownChoice(menus.maskSource.shown, state.dr_mask_source), x=columns.mask + 1, y=2, width=4, height=1 },
            { class="label", label=L("lbl_align"), x=columns.mask, y=3, width=1, height=1 },
            { class="dropdown", name="dr_alignment", hint="Sets the anchor of a manual drawing.", items=menus.maskAlignment.items, value=shownChoice(menus.maskAlignment.shown, state.dr_alignment), x=columns.mask + 1, y=3, width=1, height=1 },
            { class="checkbox", name="dr_use_alpha", hint="Override the opacity of a new manual mask.", label="Alpha", value=state.dr_use_alpha, x=columns.mask + 2, y=3, width=1, height=1 },
            { class="dropdown", name="dr_alpha_value", hint="00 is opaque. FF is transparent.", items=menus.maskAlpha.items, value=shownChoice(menus.maskAlpha.shown, state.dr_alpha_value), x=columns.mask + 3, y=3, width=2, height=1 },
            { class="checkbox", name="dr_use_color", hint="Override the primary color of a new manual mask.", label=L("lbl_color"), value=state.dr_use_color, x=columns.mask, y=4, width=1, height=1 },
            { class="color", name="dr_mask_color", hint="Used by Create Mask and Convert to Mask.", value=state.dr_mask_color, x=columns.mask + 1, y=4, width=4, height=1 },
            { class="label", label=L("lbl_name"), x=columns.mask, y=5, width=1, height=1 },
            { class="edit", name="dr_save_name", hint="Enter a library name for Save Shape or Delete Shape. Save Shape reads the first line.", value=state.dr_save_name, x=columns.mask + 1, y=5, width=4, height=1 },
            { class="label", label="AutoMask Simple accepts polygons and Bézier curves.", x=columns.mask, y=6, width=5, height=1 },
            { class="label", label=sectionTitle("title_perspectiva"), x=columns.perspective, y=0, width=5, height=1 },
            { class="label", label=L("lbl_mode"), x=columns.perspective, y=1, width=1, height=1 },
            { class="dropdown", name="pk_action", hint="Clip to Perspective fits the sign. Perspective to Clip recovers the plane. Use the Clip2Sign button for text and a mask.", items=menus.perspectiveAction.items, value=shownChoice(menus.perspectiveAction.shown, state.pk_action), x=columns.perspective + 1, y=1, width=4, height=1 },
            { class="label", label=L("lbl_map"), x=columns.perspective, y=2, width=1, height=1 },
            { class="dropdown", name="pk_map", hint="Use ABCD for the original order. Hybrid maps require a source and a target.", items=menus.perspectiveMap.items, value=shownChoice(menus.perspectiveMap.shown, state.pk_map), x=columns.perspective + 1, y=2, width=4, height=1 },
            { class="label", label=L("lbl_org"), x=columns.perspective, y=3, width=1, height=1 },
            { class="dropdown", name="pk_orgm", hint="Choose the origin for projection or reprojection.", items=menus.perspectiveOrigin.items, value=shownChoice(menus.perspectiveOrigin.shown, state.pk_orgm), x=columns.perspective + 1, y=3, width=4, height=1 },
            { class="checkbox", name="pk_set_sx", hint="Lock horizontal scale when running Mass FSC.", label=L("lbl_x"), value=state.pk_set_sx, x=columns.perspective, y=4, width=1, height=1 },
            { class="floatedit", name="pk_sx", value=state.pk_sx, min=rheaDimensionEpsilon, x=columns.perspective + 1, y=4, width=2, height=1 },
            { class="checkbox", name="pk_set_sy", hint="Lock vertical scale when running Mass FSC.", label=L("lbl_y"), value=state.pk_set_sy, x=columns.perspective, y=5, width=1, height=1 },
            { class="floatedit", name="pk_sy", value=state.pk_sy, min=rheaDimensionEpsilon, x=columns.perspective + 1, y=5, width=2, height=1 },
            { class="label", label=L("lbl_quad"), x=columns.perspective, y=6, width=1, height=1 },
            { class="floatedit", name="pk_qscale", hint="Scale Quad changes the plane size about its center. 100 keeps the current size.", value=state.pk_qscale, min=rheaDimensionEpsilon, x=columns.perspective + 1, y=6, width=2, height=1 },
            { class="checkbox", name="pk_remove_guide", hint="Remove the guide from the projected line. Clip2Sign keeps the original as a comment.", label="Remove clip", value=state.pk_remove_guide, x=columns.perspective + 3, y=4, width=2, height=1 },
            { class="label", label=sectionTitle("title_shapes"), x=columns.shape, y=7, width=5, height=1 },
            { class="label", label=L("lbl_action"), x=columns.shape, y=8, width=1, height=1 },
            { class="dropdown", name="shape_action", items=menus.shapeAction.items, value=shownChoice(menus.shapeAction.shown, state.shape_action), hint=L("sh_hint_action"), x=columns.shape + 1, y=8, width=4, height=1 },
            { class="label", label=L("lbl_perimeter"), x=columns.shape, y=9, width=1, height=1 },
            { class="dropdown", name="shape_perimeter_mode", items=menus.shapePerimeter.items, value=shownChoice(menus.shapePerimeter.shown, state.shape_perimeter_mode), hint=L("sh_hint_perimeter_mode"), x=columns.shape + 1, y=9, width=4, height=1 },
            { class="label", label="Optimizer:", x=columns.shape, y=10, width=1, height=1 },
            { class="dropdown", name="shape_optimizer_mode", items=menus.shapeMode.items, value=shownChoice(menus.shapeMode.shown, state.shape_optimizer_mode), hint=L("sh_hint_optimizer_mode"), x=columns.shape + 1, y=10, width=4, height=1 },
            { class="label", label=L("lbl_intensity"), x=columns.shape, y=11, width=1, height=1 },
            { class="dropdown", name="shape_intensity", items=menus.shapeIntensity.items, value=shownChoice(menus.shapeIntensity.shown, state.shape_intensity), hint=L("sh_hint_intensity"), x=columns.shape + 1, y=11, width=4, height=1 },
            { class="label", label=L("lbl_threshold"), x=columns.shape, y=12, width=1, height=1 },
            { class="floatedit", name="shape_threshold", value=state.shape_threshold, min=0, max=0.25, step=0.005, hint=L("sh_hint_threshold"), x=columns.shape + 1, y=12, width=1, height=1 },
            { class="label", label=L("lbl_bands"), x=columns.shape + 2, y=12, width=1, height=1 },
            { class="intedit", name="shape_max_bands", value=state.shape_max_bands, min=2, hint=L("sh_hint_bands"), x=columns.shape + 3, y=12, width=2, height=1 },
            { class="checkbox", name="shape_show_summary", label=L("sh_show_summary"), value=state.shape_show_summary, x=columns.shape, y=13, width=5, height=1 },
            { class="label", label=sectionTitle("title_signlayout"), x=columns.sign, y=7, width=5, height=1 },
            { class="label", label=L("lbl_sign"), x=columns.sign, y=8, width=1, height=1 },
            { class="dropdown", name="so_action", hint="Reveal characters, stack text vertically or place it around a circle or along a clip.", items=menus.signAction.items, value=shownChoice(menus.signAction.shown, state.so_action), x=columns.sign + 1, y=8, width=4, height=1 },
            { class="label", label=L("lbl_type"), x=columns.sign, y=9, width=1, height=1 },
            { class="dropdown", name="so_type_mode", hint="Typewriter can advance one character per frame or use the line duration.", items=menus.signType.items, value=shownChoice(menus.signType.shown, state.so_type_mode), x=columns.sign + 1, y=9, width=4, height=1 },
            { class="label", label=L("lbl_rot"), x=columns.sign, y=10, width=1, height=1 },
            { class="dropdown", name="so_circ_rot", items=menus.signRotation.items, value=shownChoice(menus.signRotation.shown, state.so_circ_rot), x=columns.sign + 1, y=10, width=4, height=1 },
            { class="label", label=L("lbl_radius"), x=columns.sign, y=11, width=1, height=1 },
            { class="floatedit", name="so_circ_radio", hint="Add this value to the distance between the position and the rotation origin.", value=state.so_circ_radio, x=columns.sign + 1, y=11, width=2, height=1 },
            { class="checkbox", name="so_circ_invert", hint="Reverse the direction of Circle Text.", label=L("lbl_inv"), value=state.so_circ_invert, x=columns.sign + 3, y=11, width=2, height=1 },
            { class="label", label=L("lbl_track"), x=columns.sign, y=12, width=1, height=1 },
            { class="floatedit", name="so_circ_track", value=state.so_circ_track, x=columns.sign + 1, y=12, width=2, height=1 },
            { class="checkbox", name="so_circ_delete", hint="Circle Text keeps the source as a comment unless you check this box.", label=L("lbl_del"), value=state.so_circ_delete, x=columns.sign + 3, y=12, width=2, height=1 },
            { class="label", label=L("lbl_vertical_gap"), x=columns.sign, y=13, width=2, height=1 },
            { class="floatedit", name="so_vertical_gap", hint="Additional vertical spacing in script pixels. Negative values reduce the gap.", value=state.so_vertical_gap, x=columns.sign + 2, y=13, width=3, height=1 },
            { class="label", label=sectionTitle("title_toolbox"), x=0, y=14, width=2, height=1 },
            { class="dropdown", name="tool_action", hint="Font Manager scans the entire file.", items=menus.tool.items, value=shownChoice(menus.tool.shown, state.tool_action), x=2, y=14, width=8, height=1 },
        }
        local buttons = { L("btn_execute"), L("btn_mass_signs"), "Clip2Sign", "Matte2Draw", L("btn_config"), L("btn_help"), L("btn_cancel") }
        local b, r = aegisub.dialog.display(d, buttons)
        if not b or b == L("btn_cancel") then return end
        for k, v in pairs(r) do
            local m = dropdownMaps[k]
            state[k] = m and rawChoice(m, v) or v
        end
        r = state
        if b == L("btn_help") then
            aegisub.dialog.display({
                { class="textbox", text=helpText, x=0, y=0, width=50, height=22 }
            }, { L("btn_ok") })
        elseif b == L("btn_mass_signs") then
            if RheaOps.Tools.massSigns(subs, sel) then return end
        elseif b == "Clip2Sign" then
            local ok, rows, first = RheaOps.Perspective.run(subs, sel, {
                mode = "Clip to Perspective", autoMask = true, map = r.pk_map,
                orgm = r.pk_orgm, remove_guide = r.pk_remove_guide,
            })
            if ok then return rows, first end
            if aegisub.progress.is_cancelled() then return end
        elseif b == "Matte2Draw" then
            return RheaOps.Matte.main(subs, sel)
        elseif b == L("btn_config") then
            if RheaOps.Tools.configGui() then state.dr_mask_color = currentConfig.mask_color end
        elseif b == L("btn_execute") then
            if aegisub.progress.is_cancelled() then return end
            local count = 0
            for _, action in ipairs({r.pk_action, r.dr_action, r.shape_action, r.so_action, r.tool_action}) do
                if action ~= "" then count = count+1 end
            end
            if count == 0 then return end
            local warning = count > 1 and conflict(r)
            if not warning then return execute(subs, sel, active, r, count) end
            showMsg(warning)
        end
    end
end
function RheaOps.Tools.configGui()
    RheaConfig.load()
    local state = Functional.table.union(currentConfig, defaultConfig)
    local d = {
        {class="label", label=L("btn_config"), x=0, y=0, width=8, height=1},
        {class="label", label=sectionTitle("title_colorbar"), x=0, y=1, width=4, height=1},
        {class="label", label=L("lbl_mask"), x=0, y=2, width=1, height=1},
        {class="color", name="mask_color", value=state.mask_color, x=1, y=2, width=1, height=1},
        {class="label", label="Matte2Draw", x=4, y=1, width=5, height=1},
        {class="label", label="Enter key", x=4, y=2, width=2, height=1},
        {class="dropdown", name="matte_output", items=RheaConfig.options.matte_output, value=RheaConfig.choice("matte_output"), x=6, y=2, width=3, height=1},
        {class="label", label="After Effects Keyframes", x=9, y=1, width=7, height=1},
        {class="label", label="Output", x=9, y=2, width=2, height=1},
        {class="dropdown", name="ae_output", items=RheaConfig.options.ae_output, value=RheaConfig.choice("ae_output"), x=11, y=2, width=5, height=1},
        {class="label", label=L("btn_fastsigns"), x=0, y=3, width=8, height=1},
        {class="label", label=L("lbl_box"), x=0, y=4, width=1, height=1},
        {class="color", name="fastsign_box_color", value=state.fastsign_box_color, x=1, y=4, width=1, height=1},
        {class="label", label=L("lbl_text"), x=2, y=4, width=1, height=1},
        {class="coloralpha", name="fastsign_text_color", value=state.fastsign_text_color, x=3, y=4, width=1, height=1},
        {class="label", label=L("lbl_glow"), x=4, y=4, width=1, height=1},
        {class="color", name="fastsign_glow_color", value=state.fastsign_glow_color, x=5, y=4, width=1, height=1},
        {class="label", label=L("lbl_alpha"), x=0, y=5, width=2, height=1},
        {class="edit", name="fastsign_box_alpha", hint="00 is opaque. FF is transparent.", value=state.fastsign_box_alpha, x=2, y=5, width=2, height=1},
        {class="label", label="Glow alpha", x=4, y=5, width=2, height=1},
        {class="edit", name="fastsign_glow_alpha", hint="00 is opaque. FF is transparent.", value=state.fastsign_glow_alpha, x=6, y=5, width=2, height=1},
        {class="label", label=L("lbl_fade"), x=8, y=5, width=2, height=1},
        {class="intedit", name="fastsign_fade_ms", value=state.fastsign_fade_ms, min=0, x=10, y=5, width=3, height=1},
        {class="label", label=L("lbl_pad_x"), x=0, y=6, width=2, height=1},
        {class="intedit", name="fastsign_margin_h", value=state.fastsign_margin_h, min=0, x=2, y=6, width=3, height=1},
        {class="label", label=L("lbl_pad_y"), x=5, y=6, width=2, height=1},
        {class="intedit", name="fastsign_margin_v", value=state.fastsign_margin_v, min=0, x=7, y=6, width=3, height=1},
        {class="label", label=L("lbl_top"), x=10, y=6, width=2, height=1},
        {class="intedit", name="fastsign_top_offset", value=state.fastsign_top_offset, min=0, x=12, y=6, width=3, height=1},
        {class="label", label=L("lbl_gap"), x=0, y=7, width=2, height=1},
        {class="intedit", name="fastsign_horz_gap", value=state.fastsign_horz_gap, min=0, x=2, y=7, width=3, height=1},
        {class="label", label=L("lbl_max_width"), x=5, y=7, width=2, height=1},
        {class="intedit", name="fastsign_max_width", value=state.fastsign_max_width, min=10, max=100, x=7, y=7, width=3, height=1},
        {class="label", label=L("lbl_box_blur"), x=10, y=7, width=3, height=1},
        {class="floatedit", name="fastsign_box_blur", value=state.fastsign_box_blur, min=0, x=13, y=7, width=3, height=1},
        {class="label", label=L("lbl_glow_border"), x=0, y=8, width=3, height=1},
        {class="floatedit", name="fastsign_glow_border", value=state.fastsign_glow_border, min=0, x=3, y=8, width=3, height=1},
        {class="label", label=L("lbl_glow_blur"), x=6, y=8, width=3, height=1},
        {class="floatedit", name="fastsign_glow_blur", value=state.fastsign_glow_blur, min=0, x=9, y=8, width=3, height=1},
        {class="label", label=L("lbl_text_blur"), x=0, y=9, width=3, height=1},
        {class="floatedit", name="fastsign_text_blur", value=state.fastsign_text_blur, min=0, x=3, y=9, width=3, height=1},
        {class="label", label="Repeat Inside defaults", x=0, y=10, width=16, height=1},
        {class="label", label="Distribution", x=0, y=11, width=3, height=1},
        {class="dropdown", name="repeat_distribution", items=RheaConfig.options.repeat_distribution, value=RheaConfig.choice("repeat_distribution"), x=3, y=11, width=3, height=1},
        {class="label", label="Fit axis", x=6, y=11, width=2, height=1},
        {class="dropdown", name="repeat_axis", items=RheaConfig.options.repeat_axis, value=RheaConfig.choice("repeat_axis"), x=8, y=11, width=3, height=1},
        {class="label", label="Fit count", x=11, y=11, width=2, height=1},
        {class="intedit", name="repeat_fit", value=RheaConfig.fitCount(), min=1, max=10000, x=13, y=11, width=3, height=1},
    }
    local b, r = aegisub.dialog.display(d, {L("btn_save"), L("btn_cancel")})
    if b ~= L("btn_save") then return false end
    for key in pairs(defaultConfig) do
        if r[key] ~= nil then currentConfig[key] = r[key] end
    end
    RheaConfig.save()
    return true
end
function Rhea.Macros.path(name)
    if name == "" then return script_name end
    return script_name .. "/" .. name
end
function Rhea.Macros.hotkeyPath(name)
    return hotkeyMenuRoot .. "/" .. hotkeyMenuScript .. "/" .. name
end
function Rhea.Macros.tool(name)
    return function(subs, sel, active)
        RheaConfig.load()
        if not sel or #sel == 0 then showMsg(L("err_no_selection")); return end
        local tool = RheaOps.Registry[name]
        if tool then return tool.main(subs, sel, active, RheaOps.context()) end
    end
end
function Rhea.Macros.fade(action)
    return function(subs, sel)
        RheaConfig.load()
        if not sel or #sel == 0 then showMsg(L("err_no_selection")); return end
        local tool = RheaOps.Registry[Rhea.Actions.Tools.Fades]
        if tool and type(tool.run) == "function" then
            return tool.run(subs, sel, action, RheaOps.context())
        end
    end
end
function Rhea.Macros.shapes(action)
    return function(subs, sel, active)
        RheaConfig.load()
        if not sel or #sel == 0 then showMsg(L("err_no_selection")); return end
        local cfg = shapeConfig.read()
        local tool = RheaOps.Registry[Rhea.Actions.Tools.Shapes]
        if not tool then return end
        return tool.main(subs, sel, active, {
            action = action,
            perimeter_mode = RheaFoundation.choose(cfg.perimeter_mode, Rhea.Actions.Shapes.PerimeterModes, shapeDefaults.perimeter_mode),
            mode = RheaFoundation.choose(cfg.optimizer_mode, ShapeOptimizer.modes, shapeDefaults.optimizer_mode),
            intensity = RheaFoundation.choose(cfg.intensity, ShapeOptimizer.intensities, shapeDefaults.intensity),
            threshold = RheaFoundation.configNumber(cfg.threshold, shapeDefaults.threshold, 0, 0.25),
            max_bands = RheaFoundation.configNumber(cfg.max_bands, shapeDefaults.max_bands, 2),
            show_summary = cfg.show_summary == true,
        }, RheaOps.context())
    end
end
KiteUI.actions.rename(script_namespace, {
    [Rhea.Macros.hotkeyPath("Frame Fades and Cleanup")] = Rhea.Macros.hotkeyPath("Frame Fades"),
    [Rhea.Macros.hotkeyPath("Font and Style Manager")] = Rhea.Macros.hotkeyPath("Font Manager"),
    [Rhea.Macros.hotkeyPath("Shuffle Line Text")] = Rhea.Macros.hotkeyPath("Text Shuffler"),
    [Rhea.Macros.hotkeyPath("Frame Fades/In")] = Rhea.Macros.hotkeyPath("Fade Actions/In"),
    [Rhea.Macros.hotkeyPath("Frame Fades and Cleanup/In")] = Rhea.Macros.hotkeyPath("Fade Actions/In"),
    [Rhea.Macros.hotkeyPath("Frame Fades/Out")] = Rhea.Macros.hotkeyPath("Fade Actions/Out"),
    [Rhea.Macros.hotkeyPath("Frame Fades and Cleanup/Out")] = Rhea.Macros.hotkeyPath("Fade Actions/Out"),
    [Rhea.Macros.hotkeyPath("Frame Fades/Clean")] = Rhea.Macros.hotkeyPath("Fade Actions/Clean"),
    [Rhea.Macros.hotkeyPath("Frame Fades and Cleanup/Clean")] = Rhea.Macros.hotkeyPath("Fade Actions/Clean"),

    [Rhea.Macros.hotkeyPath("Tools/Matte to Draw")] = Rhea.Macros.hotkeyPath("Matte2Draw"),
    [Rhea.Macros.hotkeyPath("Fast Fades")] = Rhea.Macros.hotkeyPath("Frame Fades"),
    [Rhea.Macros.hotkeyPath("Fast Signs")] = Rhea.Macros.hotkeyPath("Sign Builder"),
    [Rhea.Macros.hotkeyPath("Tools/Frame Changes")] = Rhea.Macros.hotkeyPath("Tools/Split at Visual Changes"),
    [Rhea.Macros.hotkeyPath("Shapes/Unify Positions")] = Rhea.Macros.hotkeyPath("Shapes/Unify Drawing Pivots"),
    [Rhea.Macros.hotkeyPath("Fast Fades/In")] = Rhea.Macros.hotkeyPath("Fade Actions/In"),
    [Rhea.Macros.hotkeyPath("Fast Fades/Out")] = Rhea.Macros.hotkeyPath("Fade Actions/Out"),
    [Rhea.Macros.hotkeyPath("Fast Fades/Clean")] = Rhea.Macros.hotkeyPath("Fade Actions/Clean"),
})

KiteUI.actions.rename("kite.ChronoSuite", {
    [": Kite Hotkeys :/Chrono Suite/After Effects Keyframes"] = Rhea.Macros.hotkeyPath("Tools/After Effects Keyframes"),
    ["Chrono Suite/Tools/After Effects Keyframes"] = Rhea.Macros.hotkeyPath("Tools/After Effects Keyframes"),
    [": Kite Hotkeys :/Chrono Suite/AE Export"] = Rhea.Macros.hotkeyPath("Tools/After Effects Keyframes"),
    ["Chrono Suite/Tools/AE Export"] = Rhea.Macros.hotkeyPath("Tools/After Effects Keyframes"),
}, script_namespace)

KiteUI.actions.rename("kite.AddTexture", {
    AddTexture = Rhea.Macros.hotkeyPath("Shapes/AddTexture"),
}, script_namespace)

local rheaMacros = {
    { Rhea.Macros.hotkeyPath("Tools/After Effects Keyframes"), "Export After Effects keyframe data", Rhea.Macros.tool(Rhea.Actions.Tools.AEKeyframes) },
    { Rhea.Macros.hotkeyPath("Tools/Split at Visual Changes"), "Split a line at visual changes in a video region", Rhea.Macros.tool(Rhea.Actions.Tools.FrameChanges) },
    { Rhea.Macros.hotkeyPath("Tools/Style to Tags"), "Convert style values to override tags", Rhea.Macros.tool(Rhea.Actions.Tools.StyleTags) },
    { Rhea.Macros.hotkeyPath("Tools/Remove Redundant Zero Tags"), "Remove harmless zero overrides from selected lines", Rhea.Macros.tool(Rhea.Actions.Tools.ZeroTags) },
    { Rhea.Macros.path(""), script_description, RheaOps.Tools.main },
    { Rhea.Macros.hotkeyPath("Sign Builder"), "Create box, glow and text layers", Rhea.Macros.tool(Rhea.Actions.Tools.Builder) },
    { Rhea.Macros.hotkeyPath("Matte2Draw"), "Trace a PNG sequence as clips, inverse clips or drawings", Rhea.Macros.tool(Rhea.Actions.Tools.Matte) },
    { Rhea.Macros.hotkeyPath("Clip2Sign"), "Fit the text and sample its background", function(subs, sel)
        RheaConfig.load()
        local ok, rows, first = RheaOps.Perspective.run(subs, sel, {mode = "Clip to Perspective", autoMask = true})
        if ok then return rows, first end
    end },
    { Rhea.Macros.hotkeyPath("Signs Editor"), "Edit repeated sign text", RheaOps.Tools.massSigns },
    { Rhea.Macros.hotkeyPath("Shapes/Simplify Drawing"), "Reduce nearly straight drawing segments with bounded deviation", Rhea.Macros.shapes(Rhea.Actions.Shapes.Simplify) },
    { Rhea.Macros.hotkeyPath("Shapes/Unify Drawing Pivots"), "Unify ASS drawing pivots", Rhea.Macros.shapes(Rhea.Actions.Shapes.Unify) },
    { Rhea.Macros.hotkeyPath("Shapes/Place on Perimeter"), "Repeat multilayer shapes along a perimeter", Rhea.Macros.shapes(Rhea.Actions.Shapes.Perimeter) },
    { Rhea.Macros.hotkeyPath("Shapes/Repeat Inside"), "Fit complete copies of a drawing inside a clip or shape", Rhea.Macros.shapes(Rhea.Actions.Shapes.Inside) },
    { Rhea.Macros.hotkeyPath("Shapes/Text to Shape"), "Convert text to a drawing in screen coordinates", Rhea.Macros.shapes(Rhea.Actions.Shapes.ToShape) },
    { Rhea.Macros.hotkeyPath("Shapes/AddTexture"), "Fit a vector texture to text or drawings", Rhea.Macros.shapes(Rhea.Actions.Shapes.Texture) },
    { Rhea.Macros.hotkeyPath("Shapes/Shape Color Optimizer"), "Optimize drawing colors", Rhea.Macros.shapes(Rhea.Actions.Shapes.Optimize) },
    { Rhea.Macros.hotkeyPath("Font Manager"), "Manage fonts and styles", Rhea.Macros.tool(Rhea.Actions.Tools.FontStyles) },
    { Rhea.Macros.hotkeyPath("Frame Fades"), "Open frame fades and continuous cleanup", Rhea.Macros.tool(Rhea.Actions.Tools.Fades) },
    { Rhea.Macros.hotkeyPath("Fade Actions/In"), "Set fade in from the current frame", Rhea.Macros.fade(Rhea.Actions.Fades.In) },
    { Rhea.Macros.hotkeyPath("Fade Actions/Out"), "Set fade out from the current frame", Rhea.Macros.fade(Rhea.Actions.Fades.Out) },
    { Rhea.Macros.hotkeyPath("Fade Actions/Clean"), "Clean continuous fades", Rhea.Macros.fade(Rhea.Actions.Fades.Clean) },
    { Rhea.Macros.hotkeyPath("Text Shuffler"), "Shuffle selected line text", Rhea.Macros.tool(Rhea.Actions.Tools.Shuffle) },
}
for _, entry in ipairs(rheaMacros) do
    local callback = entry[3]
    entry[3] = function(subs, sel, active)
        local result, nextActive = callback(subs, sel, active)
        if type(result) ~= "table" then return end
        local indices = RheaFoundation.selectionDialogueIndices(subs, result)
        if #indices == 0 then return indices end
        if type(nextActive) ~= "number" then nextActive = active end
        for _, index in ipairs(indices) do if index == nextActive then return indices, nextActive end end
        return indices, indices[1]
    end
end
depRec:registerMacros(rheaMacros, false)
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
