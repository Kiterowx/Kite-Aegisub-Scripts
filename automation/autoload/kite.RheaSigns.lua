local function initializeScript()
package.preload["Yutils"] = package.preload["Yutils"] or function() return require("tstools.Yutils") end

script_name        = "Rhea Signs"
script_description = "Edit signs, masks, drawing paths and perspective planes"
script_author      = "Kiterow"
script_version     = "2.5.0"
script_namespace   = "kite.RheaSigns"
local rheaZeroEpsilon = 1e-9
local rheaDimensionEpsilon = 0.0001
local hotkeyMenuRoot = ": Kite Hotkeys :"
local hotkeyMenuScript = script_name
include("karaskel.lua")
local DependencyControl = require("l0.DependencyControl")
local depRec = DependencyControl{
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
        { "kite.Core", version = "2.1.0",
          url  = "https://github.com/Kiterowx/Kite-Aegisub-Scripts",
          feed = "https://raw.githubusercontent.com/Kiterowx/Kite-Aegisub-Scripts/main/DependencyControl.json" },
        { "kite.UI", version = "2.0.5",
          url  = "https://github.com/Kiterowx/Kite-Aegisub-Scripts",
          feed = "https://raw.githubusercontent.com/Kiterowx/Kite-Aegisub-Scripts/main/DependencyControl.json" },
        { "kite.PyBridge", version = "2.0.5",
          url  = "https://github.com/Kiterowx/Kite-Aegisub-Scripts",
          feed = "https://raw.githubusercontent.com/Kiterowx/Kite-Aegisub-Scripts/main/DependencyControl.json" },
        { "kite.EventOps", version = "1.4.1",
          url  = "https://github.com/Kiterowx/Kite-Aegisub-Scripts",
          feed = "https://raw.githubusercontent.com/Kiterowx/Kite-Aegisub-Scripts/main/DependencyControl.json" },
        { "kite.ShapeOptimizer", version = "2.0.2",
          url  = "https://github.com/Kiterowx/Kite-Aegisub-Scripts",
          feed = "https://raw.githubusercontent.com/Kiterowx/Kite-Aegisub-Scripts/main/DependencyControl.json" },
        { "kite.AssContext", version = "2.1.0", feed= "https://raw.githubusercontent.com/Kiterowx/Kite-Aegisub-Scripts/main/DependencyControl.json"},
        { "arch.Util", version = "0.1.0", feed= "https://raw.githubusercontent.com/TypesettingTools/arch1t3cht-Aegisub-Scripts/main/DependencyControl.json"},
    },
}
local _, ASS, Functional, ArchPersp, LineCollection, AMLine, Core, KiteUI, PyBridge, EventOps, ShapeOptimizer, AssContext, ArchUtil = depRec:requireModules()
local LineOps = Core.LineOps
local function ConfigHandler(interface, fileName, _, version)
    return KiteUI.dialogHandler(interface, script_namespace, version, {
        { path = "?user/" .. fileName, format = "json_sections" },
    })
end
local AssDrawing = ShapeOptimizer.AssDrawing
local Color = AssContext.Color
local LANG = {
    en = {
        mask_err_name = "Enter a mask name without colons or line breaks.",
        mask_err_drawing = "The selection contains no valid ASS drawing.",
        sh_perimeter_sequence_hint = "Enter unit numbers separated by spaces or commas; they repeat in this order.",
        tool_style_tags = "Style to Tags",
        tool_zero_tags = "Remove redundant zero tags (selection)",
        tool_zero_done = "Removed %d redundant zero tags from %d selected lines.",
        tool_zero_undo = "Rhea Signs: remove redundant zero tags",
        title_perspectiva = "PERSPECTIVE",
        title_signlayout = "SIGN",
        title_masks = "MASKS",
        title_colorbar = "COLORS",
        title_toolbox = "TOOLBOX",
        lbl_color = "Color:",
        lbl_language = "Language:",
        lbl_action = "Action:",
        lbl_align = "Align:",
        lbl_mode = "Mode:",
        lbl_map = "Map:",
        lbl_org = "Org:",
        lbl_preset = "Preset:",
        lbl_shape = "Shape:",
        lbl_steps = "Steps:",
        lbl_delay = "Delay:",
        lbl_time = "Time:",
        lbl_step = "Step:",
        lbl_amount = "Amount:",
        lbl_quad = "Quad%:",
        lbl_sign = "Sign:",
        lbl_type = "Type:",
        lbl_rot = "Rot:",
        lbl_radius = "Radius:",
        lbl_track = "Track:",
        lbl_vertical_gap = "Y spacing:",
        lbl_mask = "Mask:",
        lbl_source = "Source:",
        lbl_tag = "Tag:",
        lbl_stops = "Stops:",
        btn_execute = "Execute",
        btn_mass_signs = "Signs Editor",
        btn_fastsigns = "Sign Builder",
        btn_tagops = "Tag Editor",
        btn_config = "Config",
        btn_help = "Help",
        btn_save = "Execute",
        btn_cancel = "Cancel",
        btn_continue = "Execute",
        btn_ok = "OK",
        err_no_selection = "No selection.",
        tool_font_manager = "Font Manager",
        tool_fade_suite = "Frame Fades",
        tool_shuffle_line_text = "Text Shuffler",
        tool_err_shuffle_lines = "Select at least two dialogue lines.",
        tool_undo_shuffle_line_text = "Rhea Signs: shuffle line text",
        lbl_initial = "Initial",
        lbl_final = "Final",
        lbl_kf = "KF",
        lbl_name = "Name",
        lbl_x = "x",
        lbl_y = "y",
        lbl_accel = "Accel",
        lbl_strip = "Strip",
        lbl_char = "Char",
        lbl_layer = "Layer",
        lbl_inv = "Inv",
        lbl_del = "Del",
        lbl_replace = "Replace",
        lbl_alpha = "Alpha",
        lbl_center = "Center",
        lbl_text = "Text",
        lbl_border = "Border",
        lbl_shadow = "Shadow",
        lbl_blur = "Blur",
        lbl_box = "Box",
        lbl_glow = "Glow",
        lbl_fade = "Fade",
        lbl_pad_x = "Pad X",
        lbl_pad_y = "Pad Y",
        lbl_top = "Top",
        lbl_gap = "Gap",
        lbl_max_width = "Max %",
        lbl_box_blur = "Box blur",
        lbl_glow_border = "Glow b",
        lbl_glow_blur = "Glow blur",
        lbl_text_blur = "Text blur",
        tagops_title = "TAG EDITOR",
        tagops_replace = "Replace matching tags",
        tagops_read_all = "Read all source blocks",
        tagops_append = "Append inside first block",
        tagops_show_result = "Show result",
        tagops_err_copy_select = "Select at least two dialogue lines. Same Effect copies within each group; otherwise the first selected line is the source.",
        tagops_err_select_tag = "Select at least one tag.",
        tagops_err_source_tag = "The source line does not contain any selected tag.",
        tagops_err_adjust_select = "Select at least one line.",
        tagops_err_numeric = "Value must be numeric.",
        tagops_err_no_adjust_tags = "No adjustable numeric tags or style values found.",
        tagops_line = "Line",
        tagops_copied = "Copied",
        tagops_targets = "Targets changed",
        tagops_lines_changed = "Lines changed",
        tagops_tags_changed = "Tags changed",
    },
    es = {
        mask_err_name = "Escribe un nombre de máscara sin dos puntos ni saltos de línea.",
        mask_err_drawing = "La selección no contiene un dibujo ASS válido.",
        sh_perimeter_sequence_hint = "Escribe los números de unidad separados por espacios o comas; se repetirán en ese orden.",
        tool_style_tags = "Estilo a tags",
        tool_zero_tags = "Eliminar tags cero redundantes (selección)",
        tool_zero_done = "Se eliminaron %d tags cero redundantes de %d líneas seleccionadas.",
        tool_zero_undo = "Rhea Signs: eliminar tags cero redundantes",
        title_perspectiva = "PERSPECTIVA",
        title_signlayout = "CARTEL",
        title_masks = "MASCARAS",
        title_colorbar = "COLORES",
        title_toolbox = "HERRAMIENTAS",
        lbl_color = "Color:",
        lbl_language = "Idioma:",
        lbl_action = "Accion:",
        lbl_align = "Alinear:",
        lbl_mode = "Modo:",
        lbl_map = "Mapa:",
        lbl_org = "Org:",
        lbl_preset = "Preset:",
        lbl_shape = "Forma:",
        lbl_steps = "Pasos:",
        lbl_delay = "Retardo:",
        lbl_time = "Tiempo:",
        lbl_step = "Paso:",
        lbl_amount = "Cantidad:",
        lbl_quad = "Quad%:",
        lbl_sign = "Cartel:",
        lbl_type = "Tipo:",
        lbl_rot = "Rot:",
        lbl_radius = "Radio:",
        lbl_track = "Track:",
        lbl_vertical_gap = "Espacio Y:",
        lbl_mask = "Mascara:",
        lbl_source = "Fuente:",
        lbl_tag = "Tag:",
        lbl_stops = "Pasos:",
        btn_execute = "Execute",
        btn_mass_signs = "Editor de carteles",
        btn_fastsigns = "Sign Builder",
        btn_tagops = "Tag Editor",
        btn_config = "Config",
        btn_help = "Ayuda",
        btn_save = "Execute",
        btn_cancel = "Cancel",
        btn_continue = "Execute",
        btn_ok = "OK",
        err_no_selection = "Sin seleccion.",
        tool_font_manager = "Gestor de fuentes y estilos",
        tool_fade_suite = "Frame Fades",
        tool_shuffle_line_text = "Mezclar textos",
        tool_err_shuffle_lines = "Selecciona al menos dos líneas de diálogo.",
        tool_undo_shuffle_line_text = "Rhea Signs: mezclar texto de líneas",
        lbl_initial = "Inicial",
        lbl_final = "Final",
        lbl_kf = "KF",
        lbl_name = "Nombre",
        lbl_x = "x",
        lbl_y = "y",
        lbl_accel = "Accel",
        lbl_strip = "Quitar",
        lbl_char = "Caracter",
        lbl_layer = "Capa",
        lbl_inv = "Inv",
        lbl_del = "Borrar",
        lbl_replace = "Reemplazar",
        lbl_alpha = "Alfa",
        lbl_center = "Centro",
        lbl_text = "Texto",
        lbl_border = "Borde",
        lbl_shadow = "Sombra",
        lbl_blur = "Blur",
        lbl_box = "Caja",
        lbl_glow = "Brillo",
        lbl_fade = "Fade",
        lbl_pad_x = "Pad X",
        lbl_pad_y = "Pad Y",
        lbl_top = "Arriba",
        lbl_gap = "Espacio",
        lbl_max_width = "Max %",
        lbl_box_blur = "Blur caja",
        lbl_glow_border = "Borde glow",
        lbl_glow_blur = "Blur glow",
        lbl_text_blur = "Blur texto",
        tagops_title = "TAG EDITOR",
        tagops_replace = "Reemplazar tags iguales",
        tagops_read_all = "Leer todos los bloques",
        tagops_append = "Anexar en primer bloque",
        tagops_show_result = "Mostrar resultado",
        tagops_err_copy_select = "Selecciona al menos dos lineas de dialogo. Mismo Effect copia dentro de cada grupo; si no, la primera seleccionada es la fuente.",
        tagops_err_select_tag = "Selecciona al menos un tag.",
        tagops_err_source_tag = "La linea fuente no contiene ningun tag seleccionado.",
        tagops_err_adjust_select = "Selecciona al menos una linea.",
        tagops_err_numeric = "El valor debe ser numerico.",
        tagops_err_no_adjust_tags = "No se encontraron tags numericos ni valores de estilo ajustables.",
        tagops_line = "Linea",
        tagops_copied = "Copiados",
        tagops_targets = "Destinos cambiados",
        tagops_lines_changed = "Lineas cambiadas",
        tagops_tags_changed = "Tags cambiados",
    },
    pt = {
        mask_err_name = "Digite um nome de máscara sem dois-pontos nem quebras de linha.",
        mask_err_drawing = "A seleção não contém um desenho ASS válido.",
        sh_perimeter_sequence_hint = "Digite os números das unidades separados por espaços ou vírgulas; eles se repetem nessa ordem.",
        tool_style_tags = "Estilo para tags",
        tool_zero_tags = "Remover tags zero redundantes (seleção)",
        tool_zero_done = "Removidas %d tags zero redundantes de %d linhas selecionadas.",
        tool_zero_undo = "Rhea Signs: remover tags zero redundantes",
        title_perspectiva = "PERSPECTIVA",
        title_signlayout = "PLACA",
        title_masks = "MASCARAS",
        title_colorbar = "CORES",
        title_toolbox = "FERRAMENTAS",
        lbl_color = "Cor:",
        lbl_language = "Idioma:",
        lbl_action = "Acao:",
        lbl_align = "Alinhar:",
        lbl_mode = "Modo:",
        lbl_map = "Mapa:",
        lbl_org = "Org:",
        lbl_preset = "Preset:",
        lbl_shape = "Forma:",
        lbl_steps = "Passos:",
        lbl_delay = "Atraso:",
        lbl_time = "Tempo:",
        lbl_step = "Passo:",
        lbl_amount = "Valor:",
        lbl_quad = "Quad%:",
        lbl_sign = "Placa:",
        lbl_type = "Tipo:",
        lbl_rot = "Rot:",
        lbl_radius = "Raio:",
        lbl_track = "Track:",
        lbl_vertical_gap = "Espaço Y:",
        lbl_mask = "Mascara:",
        lbl_source = "Fonte:",
        lbl_tag = "Tag:",
        lbl_stops = "Passos:",
        btn_execute = "Execute",
        btn_mass_signs = "Editor de placas",
        btn_fastsigns = "Sign Builder",
        btn_tagops = "Tag Editor",
        btn_config = "Config",
        btn_help = "Ajuda",
        btn_save = "Execute",
        btn_cancel = "Cancel",
        btn_continue = "Execute",
        btn_ok = "OK",
        err_no_selection = "Sem selecao.",
        tool_font_manager = "Gerenciador de fontes e estilos",
        tool_fade_suite = "Frame Fades",
        tool_shuffle_line_text = "Embaralhar textos",
        tool_err_shuffle_lines = "Selecione ao menos duas falas.",
        tool_undo_shuffle_line_text = "Rhea Signs: embaralhar texto das linhas",
        lbl_initial = "Inicial",
        lbl_final = "Final",
        lbl_kf = "KF",
        lbl_name = "Nome",
        lbl_x = "x",
        lbl_y = "y",
        lbl_accel = "Accel",
        lbl_strip = "Remover",
        lbl_char = "Caractere",
        lbl_layer = "Camada",
        lbl_inv = "Inv",
        lbl_del = "Apagar",
        lbl_replace = "Substituir",
        lbl_alpha = "Alfa",
        lbl_center = "Centro",
        lbl_text = "Texto",
        lbl_border = "Borda",
        lbl_shadow = "Sombra",
        lbl_blur = "Blur",
        lbl_box = "Caixa",
        lbl_glow = "Brilho",
        lbl_fade = "Fade",
        lbl_pad_x = "Pad X",
        lbl_pad_y = "Pad Y",
        lbl_top = "Topo",
        lbl_gap = "Espaco",
        lbl_max_width = "Max %",
        lbl_box_blur = "Blur caixa",
        lbl_glow_border = "Borda glow",
        lbl_glow_blur = "Blur glow",
        lbl_text_blur = "Blur texto",
        tagops_title = "TAG EDITOR",
        tagops_replace = "Substituir tags iguais",
        tagops_read_all = "Ler todos os blocos",
        tagops_append = "Anexar no primeiro bloco",
        tagops_show_result = "Mostrar resultado",
        tagops_err_copy_select = "Selecione ao menos duas linhas de dialogo. Mesmo Effect copia dentro de cada grupo; senao, a primeira selecionada e a fonte.",
        tagops_err_select_tag = "Selecione ao menos um tag.",
        tagops_err_source_tag = "A linha fonte nao contem nenhum tag selecionado.",
        tagops_err_adjust_select = "Selecione ao menos uma linha.",
        tagops_err_numeric = "O valor deve ser numerico.",
        tagops_err_no_adjust_tags = "Nenhum tag numerico ou valor de estilo ajustavel encontrado.",
        tagops_line = "Linha",
        tagops_copied = "Copiados",
        tagops_targets = "Destinos alterados",
        tagops_lines_changed = "Linhas alteradas",
        tagops_tags_changed = "Tags alterados",
    },
}
local extraLang = {
    en = {
        lang_en = "English", lang_es = "Spanish", lang_pt = "Portuguese",
        btn_delete = "Delete", btn_apply = "Execute", btn_copy_tags = "Copy Tags", btn_keep_only = "Keep Only",
        op_apply_chain = "Apply chain", op_apply_mask = "Apply mask", op_create_layer = "Create layer",
        op_replace_mask = "Replace mask", op_save_shape = "Save shape", op_delete_shape = "Delete shape",
        op_typewriter = "Typewriter", op_vertical_drop = "Vertical drop", op_circle_text = "Circle text", op_curve_text = "Curve text",
        choice_frame = "Frame", choice_duration = "Duration", choice_normal = "Normal",
        choice_inverted = "Inverted", choice_vertical = "Vertical", choice_from_clip = "From clip",
        pk_copy_exact = "Copy exact (same plane)", pk_copy_static = "Copy static plane (keep \\pos)", pk_copy_move_plane = "Copy move plane (whole plane)",
        pk_copy_swap = "Copy with corner swap", pk_copy_translate = "Copy translate (keep \\pos)", pk_copy_transport = "Copy transport (\\org -> \\pos)",
        pk_rotate = "Rotate current plane", pk_rotate_map = "Choose BCDA, CDAB or DABC to rotate, or BADC or DCBA to mirror.",
        pk_rotate_skipped = "Lines skipped (animated, mixed or invalid geometry): %d.",
        pk_mass_fsc = "Mass FSC (lock quad)", pk_scale_quad = "Scale quad (3D box)",
        pk_bake_extra = "Bake extradata", pk_restore_extra = "Restore extradata",
        pk_identity = "Identity reproject", map_abcd = "ABCD (exact copy)", map_badc = "BADC (horizontal mirror)",
        map_dcba = "DCBA (vertical mirror)", map_cdab = "CDAB (rotate 180)", map_bcda = "BCDA (rotate 90 CW)",
        map_dabc = "DABC (rotate 90 CCW)", map_abdc = "ABDC (swap CD)", map_bacd = "BACD (swap AB)",
        map_ab_cd = "AB source + CD target", map_cd_ab = "CD source + AB target", map_ac_bd = "AC source + BD target",
        map_bd_ac = "BD source + AC target", org_keep = "Keep target org", org_center = "Quad center", org_min_fax = "Minimize fax",
        shape_once = "Once (one-way)", shape_round = "Out and back", shape_yoyo = "Yoyo (N cycles)",
        shape_pulse = "Pulse (ms)", shape_steps = "Steps (N)", shape_custom = "Custom keyframes",
        delay_none = "No delay", delay_ms = "ms from start", delay_frame = "Current frame", delay_percent = "Percent (%)",
        fx_blur_in = "Blur in", fx_blur_out = "Blur out", fx_fade_in = "Fade in", fx_fade_out = "Fade out",
        fx_scale_up = "Scale up", fx_scale_down = "Scale down", fx_pop_in = "Pop in", fx_pop_out = "Pop out",
        fx_color_flash = "Color flash", fx_color_pulse = "Color pulse", fx_to_color = "To color (frame)",
        fx_to_style = "To style (frame)", fx_border_pulse = "Border pulse", fx_glow_pulse = "Glow pulse",
        fx_shake_v = "Shake V", fx_shake_h = "Shake H", fx_shake_xy = "Shake XY", fx_wobble = "Wobble (frz)",
        fx_glitch = "Glitch", fx_dramatic_pulse = "Dramatic pulse", fx_flashback = "Flashback (fad)", fx_split_line = "Split line",
        fx_split_line_fad = "Split line fad", fx_split_title = "Split title",
        tagops_adjust = "Resize / transform",
        tagops_transform = "Transform",
        tagops_copy_no_change = "Copy Tags: no target lines changed.",
        tagops_adjust_no_change = "Resize / transform: no values changed.",
        tagops_keep_only_changed = "Keep Only changed %d line(s).",
        tagops_keep_only_no_change = "Keep Only: no tags were removed.",
        tagops_pos_align = "Pos align", tagops_add = "Add", tagops_percent = "Percent",
        tagops_keep_org = "Keep org (pos only)", tagops_move_org = "Move org",
        tagops_err_align_select = "Select at least two dialogue lines. The first selected line is the source and the second is the reference.",
        tagops_err_source_pos = "The first selected line has no \\pos.",
        tagops_err_reference_pos = "The second selected line has no \\pos.",
        tagops_align_no_delta = "The first and second selected lines have no usable \\pos or \\org delta.",
        tagops_align_done = "Pos Align moved %d lines.",
        msg_layout_mismatch_layout = "LayoutResY (%s) does not match PlayResY (%s).",
        msg_layout_mismatch_play = "PlayResY (%s) does not match the video height (%s).",
        msg_layout_depth_scale = "Perspective will use depth scale %.4f. If the script or video resolution is wrong, the generated plane can appear outside the clip.",
        msg_layout_recommended = "Recommended: resample the script or set LayoutResY/PlayResY to match before applying.",
        msg_continue_anyway = "Continue anyway?",
        msg_need_two_copy_lines = "Select >=2 lines. Same Effect = group; empty Effect = one group; otherwise first line copies to all.",
        msg_no_video = "No video loaded.",
        msg_frame_time_unresolved = "Unable to resolve frame time.",
        msg_line_duration_zero = "Line %d: duration 0",
        msg_frame_unavailable = "Frame unavailable.",
        msg_frame_out_of_range = "Frame %dms out of range (%d-%d).",
        msg_line_frame_out_of_range = "Line %d: frame out of range (%d-%d)",
        msg_style_not_found = "style not found",
        msg_missing_pipe = "missing | marker",
        msg_marker_error = "marker error",
        msg_no_vector_curve = "No vector clip found in selection for curve.",
        msg_no_vector_align = "No vector clip found in selection for align.",
        msg_no_usable_path_align = "Vector clip has no usable path for align.",
        signs_editor_title = "== SIGNS EDITOR ==",
        signs_lerp = "Regenerate detected per-character numeric tags (frz, fsp, scale...)",
        signs_fit = "Fit font size inside the original area (sign plane)",
        signs_fit_hint = "Measures original and edited glyphs with libass, before perspective. Keeps position, perspective and clips. Limits width and height. Animated geometry is skipped.",
        signs_plain_only = "Enter plain text only; use \\N for a line break. Braces and override tags are not allowed. No changes applied.",
        signs_fit_skipped = "%d lines could not be fitted reliably. Their text was edited; their font size was preserved.",
        signs_skip_vec = "Skip vector drawings (\\p1)",
        signs_auto_gbc = "Detect and regenerate color/alpha gradients",
        signs_use_cap = "Apply character limit",
        signs_no_editable = "No editable lines found in selection.",
        signs_original = "ORIGINAL (read-only)",
        signs_modified = "MODIFIED (edit here)",
        signs_regen_gbc = "Regenerate detected color/alpha gradients",
        signs_info = "%d unique texts, %d total lines. %d lines with per-character patterns.",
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
        sh_show_summary = "Show summary", sh_hint_action = "Choose one shape operation.", sh_hint_perimeter_mode = "Used only when placing units on a perimeter.",
        sh_hint_optimizer_mode = "Color reduction strategy.", sh_hint_intensity = "Preset error tolerance.", sh_hint_threshold = "OKLab threshold; 0 uses the intensity preset.", sh_hint_bands = "Maximum bands for full-gradient mode.",
        sh_apply = "Apply", sh_cancel = "Cancel", sh_no_reduction = "No safe reduction was found with these parameters.", sh_confirm_apply = "Apply direct replacement?",
        sh_undo_unify = "Rhea Signs: unify shape positions", sh_undo_perimeter = "Rhea Signs: place shapes on perimeter", sh_undo_optimizer = "Rhea Signs: shape color optimizer",
        sh_err_open_block = "The leading override block is not closed.", sh_err_initial_tags = "The drawing needs leading tags with \\pos and \\pN.",
        sh_err_static_drawing = "Only one static drawing and an optional final {\\p0} are supported.", sh_err_empty_drawing = "The line contains no drawing data.",
        sh_err_exact_pos = "Each line must have exactly one \\pos(x,y).", sh_err_path_command = "The drawing contains the unsupported command '%s'.",
        sh_err_path_data = "The drawing contains data that could not be parsed.", sh_err_coordinates = "The drawing has an invalid coordinate count.",
        sh_err_drawing_scale = "Drawing mode must be \\p1 or higher.", sh_err_positive_scale = "\\fscx and \\fscy must be greater than zero.",
        sh_err_style = "Line %d: style '%s' was not found.", sh_err_line = "Line %d: %s",
        sh_unify_err_selection = "Select at least two drawing lines.", sh_unify_err_tag = "\\%s is not supported because the compensation would not have one static pivot.",
        sh_unify_err_style_rotation = "The style has rotation; use an unrotated drawing first.", sh_unify_err_replace_pos = "The line's \\pos could not be replaced.",
        sh_perimeter_err_before_command = "Coordinates appear before the first drawing command.", sh_perimeter_err_move_pair = "Each %s command must contain exactly one coordinate pair.",
        sh_perimeter_err_line_start = "An l command appears before the initial m command.", sh_perimeter_err_line_pairs = "The l command requires coordinate pairs.",
        sh_perimeter_err_bezier_start = "A b command appears before the initial m command.", sh_perimeter_err_bezier_groups = "The b command requires groups of six coordinates.",
        sh_perimeter_err_spline = "Spline commands s/p/c must first be converted to lines or b Beziers.", sh_perimeter_err_no_contour = "No valid contour was found.",
        sh_perimeter_err_tag = "\\%s is not supported in input geometry.", sh_perimeter_err_style_rotation = "The style has rotation; use unrotated geometry.",
        sh_perimeter_err_alignment = "An effective \\an1..\\an9 could not be determined.", sh_perimeter_err_extent = "The drawing has no geometric extent.",
        sh_perimeter_err_closed = "The perimeter contour must be closed.", sh_perimeter_err_segments = "The perimeter contour has no segments.",
        sh_perimeter_err_zero_length = "The perimeter contour has zero length.", sh_perimeter_err_base_closed = "The base shape contains no usable closed contour.",
        sh_perimeter_err_visible = "The base shape contains no usable visible perimeter.", sh_perimeter_err_selection = "Select the base shape first, followed by at least one unit.",
        sh_perimeter_err_base_line = "Base line %d: %s", sh_perimeter_err_base_exterior = "Base line %d contains no usable exterior contour.",
        sh_perimeter_err_shared_pos = "All layers in a unit must share exactly the same \\pos.", sh_perimeter_err_no_units = "No units were detected after the base shape.",
        sh_perimeter_err_zero_width = "A unit has zero visible width.", sh_perimeter_err_empty_period = "The period cannot be empty.", sh_perimeter_err_invalid_unit = "The period contains an invalid unit.",
        sh_perimeter_custom = "Custom...", sh_perimeter_err_period_length = "The period length is invalid.", sh_perimeter_err_cycles = "The repetition count for contour %d is invalid.", sh_perimeter_err_tangent = "A tangent could not be calculated for contour %d.",
        sh_perimeter_err_advance = "Contour %d has too many repetitions: the advance between units is no longer positive.", sh_perimeter_err_closure = "Pattern closure does not match contour %d.",
        sh_perimeter_err_replace_pos = "A layer's \\pos could not be replaced.", sh_perimeter_err_rotation = "A layer's rotation could not be inserted.",
        sh_perimeter_err_template = "Template line %d: %s",
        sh_perimeter_detected = "Detected units: %d", sh_perimeter_summary = "Exteriors: %d (%s px) | Holes: %d (%s px)", sh_perimeter_pattern = "Periodic pattern:",
        sh_perimeter_close_hint = "Each contour closes its period independently.", sh_perimeter_order_hint = "Order: units 1, 2, 3... by their first \\pos in the selection.", sh_perimeter_err_pattern = "Choose a valid periodic pattern.",
    },
    es = {
        lang_en = "Ingles", lang_es = "Espanol", lang_pt = "Portugues",
        btn_delete = "Borrar", btn_apply = "Execute", btn_copy_tags = "Copiar tags", btn_keep_only = "Keep Only",
        op_apply_chain = "Aplicar cadena", op_apply_mask = "Aplicar mascara", op_create_layer = "Crear capa",
        op_replace_mask = "Reemplazar mascara", op_save_shape = "Guardar forma", op_delete_shape = "Borrar forma",
        op_typewriter = "Maquina de escribir", op_vertical_drop = "Caida vertical", op_circle_text = "Texto circular", op_curve_text = "Texto en curva",
        choice_frame = "Frame", choice_duration = "Duracion", choice_normal = "Normal",
        choice_inverted = "Invertido", choice_vertical = "Vertical", choice_from_clip = "Desde clip",
        pk_copy_exact = "Copiar exacto (mismo plano)", pk_copy_static = "Copiar plano estatico (mantener \\pos)", pk_copy_move_plane = "Copiar plano con \\move",
        pk_copy_swap = "Copiar intercambiando esquinas", pk_copy_translate = "Copiar traslacion (mantener \\pos)", pk_copy_transport = "Transportar copia (\\org -> \\pos)",
        pk_rotate = "Rotar plano actual", pk_rotate_map = "Elige BCDA, CDAB o DABC para girar, o BADC o DCBA para reflejar.",
        pk_rotate_skipped = "Líneas omitidas por geometría animada, mixta o inválida: %d.",
        pk_mass_fsc = "FSC masivo (bloquear quad)", pk_scale_quad = "Escalar quad (caja 3D)",
        pk_bake_extra = "Guardar extradata", pk_restore_extra = "Restaurar extradata",
        pk_identity = "Reproyectar identidad", map_abcd = "ABCD (copia exacta)", map_badc = "BADC (espejo horizontal)",
        map_dcba = "DCBA (espejo vertical)", map_cdab = "CDAB (rotar 180)", map_bcda = "BCDA (rotar 90 horario)",
        map_dabc = "DABC (rotar 90 antihorario)", map_abdc = "ABDC (intercambiar CD)", map_bacd = "BACD (intercambiar AB)",
        map_ab_cd = "AB fuente + CD destino", map_cd_ab = "CD fuente + AB destino", map_ac_bd = "AC fuente + BD destino",
        map_bd_ac = "BD fuente + AC destino", org_keep = "Mantener org destino", org_center = "Centro del quad", org_min_fax = "Minimizar fax",
        shape_once = "Una vez (ida)", shape_round = "Ida y vuelta", shape_yoyo = "Yoyo (N ciclos)",
        shape_pulse = "Pulso (ms)", shape_steps = "Pasos (N)", shape_custom = "Keyframes personalizados",
        delay_none = "Sin retardo", delay_ms = "ms desde inicio", delay_frame = "Frame actual", delay_percent = "Porcentaje (%)",
        fx_blur_in = "Blur entrada", fx_blur_out = "Blur salida", fx_fade_in = "Fade entrada", fx_fade_out = "Fade salida",
        fx_scale_up = "Escalar arriba", fx_scale_down = "Escalar abajo", fx_pop_in = "Pop entrada", fx_pop_out = "Pop salida",
        fx_color_flash = "Flash de color", fx_color_pulse = "Pulso de color", fx_to_color = "A color (frame)",
        fx_to_style = "A estilo (frame)", fx_border_pulse = "Pulso de borde", fx_glow_pulse = "Pulso de brillo",
        fx_shake_v = "Sacudir V", fx_shake_h = "Sacudir H", fx_shake_xy = "Sacudir XY", fx_wobble = "Tambaleo (frz)",
        fx_glitch = "Glitch", fx_dramatic_pulse = "Pulso dramatico", fx_flashback = "Flashback (fad)", fx_split_line = "Dividir linea",
        fx_split_line_fad = "Dividir linea con fad", fx_split_title = "Dividir titulo",
        tagops_adjust = "Redimensionar / transformar",
        tagops_transform = "Transformar",
        tagops_copy_no_change = "Copiar tags: no cambio ninguna linea destino.",
        tagops_adjust_no_change = "Redimensionar / transformar: no cambio ningun valor.",
        tagops_keep_only_changed = "Keep Only cambio %d linea(s).",
        tagops_keep_only_no_change = "Keep Only: no se quitaron tags.",
        tagops_pos_align = "Alinear pos", tagops_add = "Sumar", tagops_percent = "Porcentaje",
        tagops_keep_org = "Conservar org (solo pos)", tagops_move_org = "Mover org",
        tagops_err_align_select = "Selecciona al menos dos lineas de dialogo. La primera seleccionada es la fuente y la segunda es la referencia.",
        tagops_err_source_pos = "La primera linea seleccionada no tiene \\pos.",
        tagops_err_reference_pos = "La segunda linea seleccionada no tiene \\pos.",
        tagops_align_no_delta = "La primera y segunda linea seleccionadas no tienen delta usable de \\pos ni de \\org.",
        tagops_align_done = "Pos Align movio %d lineas.",
        msg_layout_mismatch_layout = "LayoutResY (%s) no coincide con PlayResY (%s).",
        msg_layout_mismatch_play = "PlayResY (%s) no coincide con la altura del video (%s).",
        msg_layout_depth_scale = "Perspectiva usara escala de profundidad %.4f. Si la resolucion del script o del video esta mal, el plano generado puede quedar fuera del clip.",
        msg_layout_recommended = "Recomendado: remuestrea el script o ajusta LayoutResY/PlayResY para que coincidan antes de aplicar.",
        msg_continue_anyway = "Continuar de todos modos?",
        msg_need_two_copy_lines = "Selecciona >=2 lineas. Mismo Effect = grupo; Effect vacio = un grupo; si no, la primera copia a todas.",
        msg_no_video = "No hay video cargado.",
        msg_frame_time_unresolved = "No se pudo resolver el tiempo del frame.",
        msg_line_duration_zero = "Linea %d: duracion 0",
        msg_frame_unavailable = "Frame no disponible.",
        msg_frame_out_of_range = "Frame %dms fuera de rango (%d-%d).",
        msg_line_frame_out_of_range = "Linea %d: frame fuera de rango (%d-%d)",
        msg_style_not_found = "estilo no encontrado",
        msg_missing_pipe = "sin marcador |",
        msg_marker_error = "error con marcador",
        msg_no_vector_curve = "No se encontro clip vectorial en la seleccion para curva.",
        msg_no_vector_align = "No se encontro clip vectorial en la seleccion para alinear.",
        msg_no_usable_path_align = "El clip vectorial no tiene ruta usable para alinear.",
        signs_editor_title = "== EDITOR DE CARTELES ==",
        signs_lerp = "Regenerar tags numéricos detectados por letra (frz, fsp, escala...)",
        signs_fit = "Ajustar tamaño de fuente al área original (plano del cartel)",
        signs_fit_hint = "Mide los glifos originales y editados con libass, antes de la perspectiva. Conserva posición, perspectiva y clips. Limita ancho y altura. Omite geometría animada.",
        signs_plain_only = "Introduce solo texto; usa \\N para un salto. No se admiten llaves ni tags. No se aplicaron cambios.",
        signs_fit_skipped = "No se pudo ajustar con fiabilidad el tamaño de %d líneas. Se editó su texto y se conservó su tamaño de fuente.",
        signs_skip_vec = "Omitir dibujos vectoriales (\\p1)",
        signs_auto_gbc = "Detectar y regenerar gradientes de color y alfa",
        signs_use_cap = "Aplicar limite de caracteres",
        signs_no_editable = "No se encontraron lineas editables en la seleccion.",
        signs_original = "ORIGINAL (referencia)",
        signs_modified = "MODIFICADO (editar aqui)",
        signs_regen_gbc = "Regenerar gradientes de color y alfa detectados",
        signs_info = "%d textos unicos, %d lineas totales. %d líneas con patrones por letra.",
        signs_skipped_vectors = " %d vectores omitidos.",
        signs_skipped_over_limit = " %d omitidas por limite.",
        signs_line_mismatch = "Cantidad de lineas incorrecta: se esperaban %d, hay %d.\nNo se aplicaron cambios.",
        fade_prompt = "Elige una operacion de fade:", fade_action_intro = "Entrada", fade_action_outro = "Salida",
        fade_action_cleanup = "Limpiar", fade_cancel = "Cancelar", fade_err_selection = "Selecciona al menos una linea de dialogo.",
        fade_err_frame_read = "No se pudo leer el frame de video actual.", fade_err_no_frame = "No hay un frame de video activo.",
        fade_err_frame_ms = "No se pudo convertir el frame actual a milisegundos.", fade_err_frame_inside = "El frame actual debe estar dentro de todas las lineas seleccionadas.",
        fade_err_line = "La linea %d contiene un tag \\fad invalido.", fade_err_cleanup_groups = "Selecciona al menos dos grupos de tiempos.",
        fade_undo_intro = "Rhea Signs: fade de entrada desde el frame actual", fade_undo_outro = "Rhea Signs: fade de salida desde el frame actual",
        fade_undo_cleanup = "Rhea Signs: limpiar fades continuos",
        title_shapes = "SHAPES", lbl_perimeter = "Perimetro:", lbl_intensity = "Intensidad:", lbl_threshold = "Umbral:", lbl_bands = "Bandas:",
        sh_action_unify = "Unificar pivotes de dibujos", sh_action_perimeter = "Pegar al perimetro", sh_action_optimizer = "Optimizar color de shapes",
        sh_perimeter_exterior = "Solo contornos exteriores", sh_perimeter_holes = "Contornos exteriores y huecos",
        sh_mode_auto = "Auto", sh_mode_similar = "Colores similares", sh_mode_gradient = "Gradiente completo",
        sh_intensity_balanced = "Equilibrado", sh_intensity_fidelity = "Fidelidad", sh_intensity_aggressive = "Agresivo",
        sh_show_summary = "Mostrar resumen", sh_hint_action = "Elige una operacion de shapes.", sh_hint_perimeter_mode = "Se usa solo al colocar unidades en un perimetro.",
        sh_hint_optimizer_mode = "Estrategia de reduccion de colores.", sh_hint_intensity = "Tolerancia de error predefinida.", sh_hint_threshold = "Umbral OKLab; 0 usa la intensidad.", sh_hint_bands = "Maximo de bandas para gradiente completo.",
        sh_apply = "Aplicar", sh_cancel = "Cancelar", sh_no_reduction = "No se encontro una reduccion segura con estos parametros.", sh_confirm_apply = "Aplicar el reemplazo directo?",
        sh_undo_unify = "Rhea Signs: unificar posiciones de shapes", sh_undo_perimeter = "Rhea Signs: pegar shapes al perimetro", sh_undo_optimizer = "Rhea Signs: optimizar color de shapes",
        sh_err_open_block = "El bloque inicial de tags no esta cerrado.", sh_err_initial_tags = "El dibujo necesita tags iniciales con \\pos y \\pN.",
        sh_err_static_drawing = "Solo se admite un dibujo estatico y un {\\p0} final opcional.", sh_err_empty_drawing = "La linea no contiene datos de dibujo.",
        sh_err_exact_pos = "Cada linea debe tener exactamente un \\pos(x,y).", sh_err_path_command = "El dibujo contiene el comando no compatible '%s'.",
        sh_err_path_data = "El dibujo contiene datos que no se pudieron interpretar.", sh_err_coordinates = "El dibujo tiene una cantidad invalida de coordenadas.",
        sh_err_drawing_scale = "El modo de dibujo debe ser \\p1 o superior.", sh_err_positive_scale = "\\fscx y \\fscy deben ser mayores que cero.",
        sh_err_style = "Linea %d: no se encontro el estilo '%s'.", sh_err_line = "Linea %d: %s",
        sh_unify_err_selection = "Selecciona al menos dos lineas de dibujo.", sh_unify_err_tag = "No se admite \\%s porque la compensacion no tendria un unico pivote estatico.",
        sh_unify_err_style_rotation = "El estilo tiene rotacion; usa primero un dibujo sin rotacion.", sh_unify_err_replace_pos = "No se pudo reemplazar el \\pos de la linea.",
        sh_perimeter_err_before_command = "Hay coordenadas antes del primer comando del dibujo.", sh_perimeter_err_move_pair = "Cada comando %s debe tener exactamente un par de coordenadas.",
        sh_perimeter_err_line_start = "Hay un comando l sin un m inicial.", sh_perimeter_err_line_pairs = "El comando l necesita pares de coordenadas.",
        sh_perimeter_err_bezier_start = "Hay un comando b sin un m inicial.", sh_perimeter_err_bezier_groups = "El comando b necesita grupos de seis coordenadas.",
        sh_perimeter_err_spline = "Los comandos spline s/p/c deben convertirse primero a lineas o Bezier b.", sh_perimeter_err_no_contour = "No se encontro ningun contorno valido.",
        sh_perimeter_err_tag = "No se admite \\%s en la geometria de entrada.", sh_perimeter_err_style_rotation = "El estilo tiene rotacion; usa una geometria sin rotacion.",
        sh_perimeter_err_alignment = "No se pudo determinar un \\an1..\\an9 efectivo.", sh_perimeter_err_extent = "El dibujo no tiene extension geometrica.",
        sh_perimeter_err_closed = "El contorno del perimetro debe estar cerrado.", sh_perimeter_err_segments = "El contorno del perimetro no tiene segmentos.",
        sh_perimeter_err_zero_length = "El contorno del perimetro tiene longitud cero.", sh_perimeter_err_base_closed = "La shape base no contiene un contorno cerrado utilizable.",
        sh_perimeter_err_visible = "La shape base no contiene un perimetro visible utilizable.", sh_perimeter_err_selection = "Selecciona primero la shape base y despues al menos una unidad.",
        sh_perimeter_err_base_line = "Linea base %d: %s", sh_perimeter_err_base_exterior = "Linea base %d: no contiene un contorno exterior utilizable.",
        sh_perimeter_err_shared_pos = "Las capas de una unidad deben compartir exactamente el mismo \\pos.", sh_perimeter_err_no_units = "No se detectaron unidades despues de la shape base.",
        sh_perimeter_err_zero_width = "Una unidad tiene ancho visible cero.", sh_perimeter_err_empty_period = "El periodo no puede estar vacio.", sh_perimeter_err_invalid_unit = "El periodo contiene una unidad invalida.",
        sh_perimeter_custom = "Personalizado...", sh_perimeter_err_period_length = "La longitud del periodo no es valida.", sh_perimeter_err_cycles = "La cantidad de repeticiones del contorno %d no es valida.", sh_perimeter_err_tangent = "No se pudo calcular una tangente del contorno %d.",
        sh_perimeter_err_advance = "Demasiadas repeticiones en el contorno %d: el avance entre unidades deja de ser positivo.", sh_perimeter_err_closure = "El cierre del patron no coincide con el contorno %d.",
        sh_perimeter_err_replace_pos = "No se pudo reemplazar el \\pos de una capa.", sh_perimeter_err_rotation = "No se pudo insertar la rotacion de una capa.",
        sh_perimeter_err_template = "Linea plantilla %d: %s",
        sh_perimeter_detected = "Unidades detectadas: %d", sh_perimeter_summary = "Exteriores: %d (%s px) | Huecos: %d (%s px)", sh_perimeter_pattern = "Patron periodico:",
        sh_perimeter_close_hint = "Cada contorno cierra su periodo de forma independiente.", sh_perimeter_order_hint = "Orden: unidades 1, 2, 3... segun su primer \\pos en la seleccion.", sh_perimeter_err_pattern = "Elige un patron periodico valido.",
    },
    pt = {
        lang_en = "Ingles", lang_es = "Espanhol", lang_pt = "Portugues",
        btn_delete = "Apagar", btn_apply = "Execute", btn_copy_tags = "Copiar tags", btn_keep_only = "Keep Only",
        op_apply_chain = "Aplicar cadeia", op_apply_mask = "Aplicar mascara", op_create_layer = "Criar camada",
        op_replace_mask = "Substituir mascara", op_save_shape = "Salvar forma", op_delete_shape = "Apagar forma",
        op_typewriter = "Maquina de escrever", op_vertical_drop = "Queda vertical", op_circle_text = "Texto circular", op_curve_text = "Texto em curva",
        choice_frame = "Frame", choice_duration = "Duracao", choice_normal = "Normal",
        choice_inverted = "Invertido", choice_vertical = "Vertical", choice_from_clip = "Do clip",
        pk_copy_exact = "Copiar exato (mesmo plano)", pk_copy_static = "Copiar plano estatico (manter \\pos)", pk_copy_move_plane = "Copiar plano com \\move",
        pk_copy_swap = "Copiar trocando cantos", pk_copy_translate = "Copiar translacao (manter \\pos)", pk_copy_transport = "Transportar copia (\\org -> \\pos)",
        pk_rotate = "Girar plano atual", pk_rotate_map = "Escolha BCDA, CDAB ou DABC para girar, ou BADC ou DCBA para espelhar.",
        pk_rotate_skipped = "Linhas ignoradas por geometria animada, mista ou inválida: %d.",
        pk_mass_fsc = "FSC em lote (travar quad)", pk_scale_quad = "Escalar quad (caixa 3D)",
        pk_bake_extra = "Gravar extradata", pk_restore_extra = "Restaurar extradata",
        pk_identity = "Reprojetar identidade", map_abcd = "ABCD (copia exata)", map_badc = "BADC (espelho horizontal)",
        map_dcba = "DCBA (espelho vertical)", map_cdab = "CDAB (rotacionar 180)", map_bcda = "BCDA (rotacionar 90 horario)",
        map_dabc = "DABC (rotacionar 90 anti-horario)", map_abdc = "ABDC (trocar CD)", map_bacd = "BACD (trocar AB)",
        map_ab_cd = "AB fonte + CD destino", map_cd_ab = "CD fonte + AB destino", map_ac_bd = "AC fonte + BD destino",
        map_bd_ac = "BD fonte + AC destino", org_keep = "Manter org destino", org_center = "Centro do quad", org_min_fax = "Minimizar fax",
        shape_once = "Uma vez (ida)", shape_round = "Ida e volta", shape_yoyo = "Yoyo (N ciclos)",
        shape_pulse = "Pulso (ms)", shape_steps = "Passos (N)", shape_custom = "Keyframes personalizados",
        delay_none = "Sem atraso", delay_ms = "ms desde inicio", delay_frame = "Frame atual", delay_percent = "Porcentagem (%)",
        fx_blur_in = "Blur entrada", fx_blur_out = "Blur saida", fx_fade_in = "Fade entrada", fx_fade_out = "Fade saida",
        fx_scale_up = "Escalar acima", fx_scale_down = "Escalar abaixo", fx_pop_in = "Pop entrada", fx_pop_out = "Pop saida",
        fx_color_flash = "Flash de cor", fx_color_pulse = "Pulso de cor", fx_to_color = "Para cor (frame)",
        fx_to_style = "Para estilo (frame)", fx_border_pulse = "Pulso de borda", fx_glow_pulse = "Pulso de brilho",
        fx_shake_v = "Tremer V", fx_shake_h = "Tremer H", fx_shake_xy = "Tremer XY", fx_wobble = "Oscilar (frz)",
        fx_glitch = "Glitch", fx_dramatic_pulse = "Pulso dramatico", fx_flashback = "Flashback (fad)", fx_split_line = "Dividir linha",
        fx_split_line_fad = "Dividir linha com fad", fx_split_title = "Dividir titulo",
        tagops_adjust = "Redimensionar / transformar",
        tagops_transform = "Transformar",
        tagops_copy_no_change = "Copiar tags: nenhuma linha destino foi alterada.",
        tagops_adjust_no_change = "Redimensionar / transformar: nenhum valor foi alterado.",
        tagops_keep_only_changed = "Keep Only alterou %d linha(s).",
        tagops_keep_only_no_change = "Keep Only: nenhuma tag foi removida.",
        tagops_pos_align = "Alinhar pos", tagops_add = "Somar", tagops_percent = "Porcentagem",
        tagops_keep_org = "Manter org (so pos)", tagops_move_org = "Mover org",
        tagops_err_align_select = "Selecione ao menos duas linhas de dialogo. A primeira selecionada e a fonte e a segunda e a referencia.",
        tagops_err_source_pos = "A primeira linha selecionada nao tem \\pos.",
        tagops_err_reference_pos = "A segunda linha selecionada nao tem \\pos.",
        tagops_align_no_delta = "A primeira e segunda linhas selecionadas nao tem delta usavel de \\pos nem de \\org.",
        tagops_align_done = "Pos Align moveu %d linhas.",
        msg_layout_mismatch_layout = "LayoutResY (%s) nao coincide com PlayResY (%s).",
        msg_layout_mismatch_play = "PlayResY (%s) nao coincide com a altura do video (%s).",
        msg_layout_depth_scale = "Perspectiva usara escala de profundidade %.4f. Se a resolucao do script ou do video estiver errada, o plano gerado pode ficar fora do clip.",
        msg_layout_recommended = "Recomendado: reamostre o script ou ajuste LayoutResY/PlayResY para coincidirem antes de aplicar.",
        msg_continue_anyway = "Continuar mesmo assim?",
        msg_need_two_copy_lines = "Selecione >=2 linhas. Mesmo Effect = grupo; Effect vazio = um grupo; senao, a primeira copia para todas.",
        msg_no_video = "Nao ha video carregado.",
        msg_frame_time_unresolved = "Nao foi possivel resolver o tempo do frame.",
        msg_line_duration_zero = "Linha %d: duracao 0",
        msg_frame_unavailable = "Frame indisponivel.",
        msg_frame_out_of_range = "Frame %dms fora do intervalo (%d-%d).",
        msg_line_frame_out_of_range = "Linha %d: frame fora do intervalo (%d-%d)",
        msg_style_not_found = "estilo nao encontrado",
        msg_missing_pipe = "sem marcador |",
        msg_marker_error = "erro com marcador",
        msg_no_vector_curve = "Nenhum clip vetorial encontrado na selecao para curva.",
        msg_no_vector_align = "Nenhum clip vetorial encontrado na selecao para alinhar.",
        msg_no_usable_path_align = "O clip vetorial nao tem caminho usavel para alinhar.",
        signs_editor_title = "== EDITOR DE PLACAS ==",
        signs_lerp = "Regenerar tags numéricas detectadas por letra (frz, fsp, escala...)",
        signs_fit = "Ajustar tamanho da fonte à área original (plano da placa)",
        signs_fit_hint = "Mede os glifos originais e editados com libass antes da perspectiva. Mantém posição, perspectiva e clips. Limita largura e altura. Ignora geometria animada.",
        signs_plain_only = "Digite apenas texto; use \\N para uma quebra. Chaves e tags não são permitidas. Nenhuma alteração aplicada.",
        signs_fit_skipped = "Não foi possível ajustar %d linhas com confiança. O texto foi editado; o tamanho da fonte foi mantido.",
        signs_skip_vec = "Ignorar desenhos vetoriais (\\p1)",
        signs_auto_gbc = "Detectar e regenerar gradientes de cor e alfa",
        signs_use_cap = "Aplicar limite de caracteres",
        signs_no_editable = "Nenhuma linha editavel encontrada na selecao.",
        signs_original = "ORIGINAL (referência)",
        signs_modified = "MODIFICADO (editar aqui)",
        signs_regen_gbc = "Regenerar gradientes de cor e alfa detectados",
        signs_info = "%d textos unicos, %d linhas totais. %d linhas com padrões por letra.",
        signs_skipped_vectors = " %d vetores ignorados.",
        signs_skipped_over_limit = " %d ignoradas por limite.",
        signs_line_mismatch = "Quantidade de linhas incorreta: esperadas %d, recebidas %d.\nNenhuma alteracao aplicada.",
        fade_prompt = "Escolha uma operacao de fade:", fade_action_intro = "Entrada", fade_action_outro = "Saida",
        fade_action_cleanup = "Limpar", fade_cancel = "Cancelar", fade_err_selection = "Selecione ao menos uma linha de dialogo.",
        fade_err_frame_read = "Nao foi possivel ler o frame de video atual.", fade_err_no_frame = "Nao ha um frame de video ativo.",
        fade_err_frame_ms = "Nao foi possivel converter o frame atual em milissegundos.", fade_err_frame_inside = "O frame atual deve estar dentro de todas as linhas selecionadas.",
        fade_err_line = "A linha %d contem uma tag \\fad invalida.", fade_err_cleanup_groups = "Selecione ao menos dois grupos de tempos.",
        fade_undo_intro = "Rhea Signs: fade de entrada desde o frame atual", fade_undo_outro = "Rhea Signs: fade de saida desde o frame atual",
        fade_undo_cleanup = "Rhea Signs: limpar fades continuos",
        title_shapes = "FORMAS", lbl_perimeter = "Perimetro:", lbl_intensity = "Intensidade:", lbl_threshold = "Limiar:", lbl_bands = "Faixas:",
        sh_action_unify = "Unificar pivôs de desenhos", sh_action_perimeter = "Colocar no perimetro", sh_action_optimizer = "Otimizar cores de formas",
        sh_perimeter_exterior = "Somente contornos exteriores", sh_perimeter_holes = "Contornos exteriores e furos",
        sh_mode_auto = "Auto", sh_mode_similar = "Cores semelhantes", sh_mode_gradient = "Gradiente completo",
        sh_intensity_balanced = "Equilibrado", sh_intensity_fidelity = "Fidelidade", sh_intensity_aggressive = "Agressivo",
        sh_show_summary = "Mostrar resumo", sh_hint_action = "Escolha uma operacao de formas.", sh_hint_perimeter_mode = "Usado somente ao colocar unidades em um perimetro.",
        sh_hint_optimizer_mode = "Estrategia de reducao de cores.", sh_hint_intensity = "Tolerancia de erro predefinida.", sh_hint_threshold = "Limiar OKLab; 0 usa a intensidade.", sh_hint_bands = "Maximo de faixas para gradiente completo.",
        sh_apply = "Aplicar", sh_cancel = "Cancelar", sh_no_reduction = "Nenhuma reducao segura foi encontrada com estes parametros.", sh_confirm_apply = "Aplicar a substituicao direta?",
        sh_undo_unify = "Rhea Signs: unificar posicoes de formas", sh_undo_perimeter = "Rhea Signs: colocar formas no perimetro", sh_undo_optimizer = "Rhea Signs: otimizar cores de formas",
        sh_err_open_block = "O bloco inicial de tags nao esta fechado.", sh_err_initial_tags = "O desenho precisa de tags iniciais com \\pos e \\pN.",
        sh_err_static_drawing = "Somente um desenho estatico e um {\\p0} final opcional sao aceitos.", sh_err_empty_drawing = "A linha nao contem dados de desenho.",
        sh_err_exact_pos = "Cada linha deve ter exatamente um \\pos(x,y).", sh_err_path_command = "O desenho contem o comando incompativel '%s'.",
        sh_err_path_data = "O desenho contem dados que nao puderam ser interpretados.", sh_err_coordinates = "O desenho tem uma quantidade invalida de coordenadas.",
        sh_err_drawing_scale = "O modo de desenho deve ser \\p1 ou superior.", sh_err_positive_scale = "\\fscx e \\fscy devem ser maiores que zero.",
        sh_err_style = "Linha %d: o estilo '%s' nao foi encontrado.", sh_err_line = "Linha %d: %s",
        sh_unify_err_selection = "Selecione ao menos duas linhas de desenho.", sh_unify_err_tag = "\\%s nao e aceito porque a compensacao nao teria um unico pivo estatico.",
        sh_unify_err_style_rotation = "O estilo tem rotacao; use primeiro um desenho sem rotacao.", sh_unify_err_replace_pos = "Nao foi possivel substituir o \\pos da linha.",
        sh_perimeter_err_before_command = "Ha coordenadas antes do primeiro comando do desenho.", sh_perimeter_err_move_pair = "Cada comando %s deve ter exatamente um par de coordenadas.",
        sh_perimeter_err_line_start = "Ha um comando l sem um m inicial.", sh_perimeter_err_line_pairs = "O comando l precisa de pares de coordenadas.",
        sh_perimeter_err_bezier_start = "Ha um comando b sem um m inicial.", sh_perimeter_err_bezier_groups = "O comando b precisa de grupos de seis coordenadas.",
        sh_perimeter_err_spline = "Os comandos spline s/p/c devem ser convertidos primeiro em linhas ou Bezier b.", sh_perimeter_err_no_contour = "Nenhum contorno valido foi encontrado.",
        sh_perimeter_err_tag = "\\%s nao e aceito na geometria de entrada.", sh_perimeter_err_style_rotation = "O estilo tem rotacao; use uma geometria sem rotacao.",
        sh_perimeter_err_alignment = "Nao foi possivel determinar um \\an1..\\an9 efetivo.", sh_perimeter_err_extent = "O desenho nao tem extensao geometrica.",
        sh_perimeter_err_closed = "O contorno do perimetro deve estar fechado.", sh_perimeter_err_segments = "O contorno do perimetro nao tem segmentos.",
        sh_perimeter_err_zero_length = "O contorno do perimetro tem comprimento zero.", sh_perimeter_err_base_closed = "A forma base nao contem um contorno fechado utilizavel.",
        sh_perimeter_err_visible = "A forma base nao contem um perimetro visivel utilizavel.", sh_perimeter_err_selection = "Selecione primeiro a forma base e depois ao menos uma unidade.",
        sh_perimeter_err_base_line = "Linha base %d: %s", sh_perimeter_err_base_exterior = "A linha base %d nao contem um contorno exterior utilizavel.",
        sh_perimeter_err_shared_pos = "As camadas de uma unidade devem compartilhar exatamente o mesmo \\pos.", sh_perimeter_err_no_units = "Nenhuma unidade foi detectada depois da forma base.",
        sh_perimeter_err_zero_width = "Uma unidade tem largura visivel zero.", sh_perimeter_err_empty_period = "O periodo nao pode estar vazio.", sh_perimeter_err_invalid_unit = "O periodo contem uma unidade invalida.",
        sh_perimeter_custom = "Personalizado...", sh_perimeter_err_period_length = "O comprimento do periodo e invalido.", sh_perimeter_err_cycles = "A quantidade de repeticoes do contorno %d e invalida.", sh_perimeter_err_tangent = "Nao foi possivel calcular uma tangente para o contorno %d.",
        sh_perimeter_err_advance = "O contorno %d tem repeticoes demais: o avanco entre unidades deixa de ser positivo.", sh_perimeter_err_closure = "O fechamento do padrao nao coincide com o contorno %d.",
        sh_perimeter_err_replace_pos = "Nao foi possivel substituir o \\pos de uma camada.", sh_perimeter_err_rotation = "Nao foi possivel inserir a rotacao de uma camada.",
        sh_perimeter_err_template = "Linha modelo %d: %s",
        sh_perimeter_detected = "Unidades detectadas: %d", sh_perimeter_summary = "Exteriores: %d (%s px) | Furos: %d (%s px)", sh_perimeter_pattern = "Padrao periodico:",
        sh_perimeter_close_hint = "Cada contorno fecha seu periodo de forma independente.", sh_perimeter_order_hint = "Ordem: unidades 1, 2, 3... conforme o primeiro \\pos na selecao.", sh_perimeter_err_pattern = "Escolha um padrao periodico valido.",
    },
}
for code, tbl in pairs(extraLang) do
    LANG[code] = LANG[code] or {}
    for key, value in pairs(tbl) do LANG[code][key] = value end
end
local currentLang = "en"
local function L(key)
    local localValue = (LANG[currentLang] and LANG[currentLang][key]) or LANG.en[key]
    if localValue then return localValue end
    return key
end
local function sectionTitle(key)
    return "== " .. L(key) .. " =="
end
local defaultConfig = {
    language = "en",
    mask_color = "#000000",
    fastsign_box_color = "#151515", fastsign_box_alpha = "80",
    fastsign_text_color = "#FFFFFF", fastsign_glow_color = "#000000",
    fastsign_glow_alpha = "20", fastsign_fade_ms = 250,
    fastsign_margin_h = 24, fastsign_margin_v = 16,
    fastsign_top_offset = 30, fastsign_horz_gap = 35,
    fastsign_max_width = 95, fastsign_box_blur = 1.5,
    fastsign_glow_border = 2.5, fastsign_glow_blur = 3,
    fastsign_text_blur = 0.2,
    tagops_action = "Resize / transform", tagops_amount = 0, tagops_mode = "Add",
    tagops_align_org = "Keep org",
    tagops_replace = true, tagops_all_blocks = false, tagops_append = false, tagops_info = false,
    tagops_pos = false, tagops_move = false, tagops_org = false, tagops_clip = false, tagops_iclip = false,
    tagops_fad = false, tagops_fade = false, tagops_t = false, tagops_r = false, tagops_an = false,
    tagops_a = false, tagops_q = false, tagops_fn = false, tagops_fs = false, tagops_fsp = false,
    tagops_fscx = false, tagops_fscy = false, tagops_frz = false, tagops_frx = false, tagops_fry = false,
    tagops_fax = false, tagops_fay = false, tagops_bord = false, tagops_xbord = false, tagops_ybord = false,
    tagops_shad = false, tagops_xshad = false, tagops_yshad = false, tagops_blur = false, tagops_be = false,
    tagops_b = false, tagops_i = false, tagops_u = false, tagops_s = false, tagops_c = false,
    tagops_2c = false, tagops_3c = false, tagops_4c = false, tagops_alpha = false,
    tagops_1a = false, tagops_2a = false, tagops_3a = false, tagops_4a = false,
    tagops_k = false, tagops_kf = false, tagops_ko = false, tagops_p = false, tagops_pbo = false,
    tagops_fe = false,
}
local configHandler
local Rhea = {
    Config = { defaults = {}, sections = {} },
    Foundation = {},
    Selection = {},
    Lines = {},
    Macros = {},
    Operations = {
        Perspective = {},
        Masks = {},
        Sign = {},
        Tools = {},
        TagOps = { U = {} },
    },
}
local RheaConfig = Rhea.Config
local configLoaded = false
local currentConfig = Functional.table.union(defaultConfig)
function RheaConfig.load()
    if not configHandler then
        local section = {}
        local function addConfigValue(k, v)
            section[k] = { value = v, config = true, name = k, class = "edit" }
        end
        for k, v in pairs(defaultConfig) do addConfigValue(k, v) end
        if RheaConfig and RheaConfig.defaults and RheaConfig.key then
            for prefix, defaults in pairs(RheaConfig.defaults) do
                for key, value in pairs(defaults or {}) do
                    addConfigValue(RheaConfig.key(prefix, key), value)
                end
            end
        end
        configHandler = ConfigHandler({ rhea = section }, "rhea_signs_config.json", true, script_version)
    end
    if configLoaded then return true end
    local ok, loaded, err = pcall(configHandler.read, configHandler)
    local loadError = configHandler.store and configHandler.store.loadError
    if not ok or loaded == false or loadError then
        KiteUI.message(tostring(loadError or err or loaded))
    end
    currentConfig = configHandler.configuration.rhea
    currentLang = currentConfig.language or "en"
    configLoaded = true
    return true
end
function RheaConfig.save()
    if configHandler then
        local ok, saved, err = pcall(configHandler.write, configHandler)
        if ok and saved then return true end
        KiteUI.message((currentLang == "es" and "No se pudo guardar la configuración." or currentLang == "pt" and "Não foi possível salvar a configuração." or "Could not save settings.") .. "\n" .. tostring(err or saved or ""))
    end
    return false
end
function RheaConfig.resolve()
    RheaConfig.load()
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
Rhea.roundTo          = function(n, d) return Functional.math.round(tonumber(n) or 0, d or 0) end
Rhea.cloneLine = LineOps.cloneLine
function Rhea.stripTags(t) return LineOps.analyzeText(t).plain end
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
Rhea.styleMap = LineOps.styleMap
function Rhea.formatNum(value, decimals)
    return Core.formatNumber(value, decimals or 4)
end
function Rhea.firstBlock(text)
    return tostring(text or ""):match("^({%s*\\[^}]*})") or ""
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
function RheaFoundation.iterTagBlocks(text)
    local blocks, i = {}, 1
    text = tostring(text or "")
    while true do
        local s = text:find("{", i, true); if not s then break end
        local e = text:find("}", s + 1, true); if not e then break end
        blocks[#blocks + 1] = {
            openPos = s, closePos = e,
            content = text:sub(s + 1, e - 1),
        }
        i = e + 1
    end
    return blocks
end
function RheaFoundation.parseTagBlock(block)
    block = tostring(block or "")
    if not block:match("^%s*\\") then return {} end
    local first = block:find("\\", 1, true)
    local tags = {}
    for _, token in ipairs(LineOps.overrideTokens(block:sub(first))) do
        tags[#tags + 1] = {
            name = token.raw:sub(2, #token.raw_name + 1),
            raw = token.raw, value = token.value,
            startPos = token.start_position + first - 1,
            endPos = token.end_position + first - 1,
        }
    end
    return tags
end
function RheaFoundation.parseLine(textOrLine)
    if type(textOrLine) == "table" and textOrLine.class == ASS.LineContents then return textOrLine end
    return ASS:parse(AssContext.toLine(textOrLine, AMLine))
end
function RheaFoundation.removeTags(text, rawNames)
    return AssContext.removeTags(text, rawNames, ASS, AMLine)
end
function RheaFoundation.insertTags(text, payload, mode)
    if not payload or payload == "" then return text end
    if mode == "append" then
        local fb = Rhea.firstBlock(text)
        if fb ~= "" then
            return fb:sub(1, -2) .. payload .. "}" .. text:sub(#fb + 1)
        end
        return "{" .. payload .. "}" .. text
    end
    return Rhea.injectFirst(text, payload)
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
function RheaFoundation.clipPoints(clip)
    if not clip then return nil end
    if clip.topLeft and clip.bottomRight then
        local tl, br = clip.topLeft, clip.bottomRight
        return { { tl.x, tl.y }, { br.x, tl.y }, { br.x, br.y }, { tl.x, br.y } }
    end
    local pts = {}
    local function addPoint(p)
        local x = tonumber(p and (p.x or p[1]))
        local y = tonumber(p and (p.y or p[2]))
        if x and y then pts[#pts + 1] = { x, y } end
    end
    for _, cmd in ipairs(RheaFoundation.clipCommandList(clip)) do
        local usedGetter = false
        if type(cmd.getPoints) == "function" then
            local ok, points = pcall(function() return cmd:getPoints(true) end)
            if ok and type(points) == "table" then
                for _, p in ipairs(points) do addPoint(p) end
                usedGetter = true
            end
        end
        if not usedGetter and cmd.x and cmd.y then addPoint(cmd) end
    end
    return pts
end
function RheaFoundation.clipBBox(clip)
    if not clip then return nil end
    if clip.topLeft and clip.bottomRight then
        local tl, br = clip.topLeft, clip.bottomRight
        return math.min(tl.x, br.x), math.min(tl.y, br.y), math.max(tl.x, br.x), math.max(tl.y, br.y)
    end
    local minx, miny, maxx, maxy = math.huge, math.huge, -math.huge, -math.huge
    for _, p in ipairs(RheaFoundation.clipPoints(clip) or {}) do
        local x, y = p[1], p[2]
        if x < minx then minx = x end
        if y < miny then miny = y end
        if x > maxx then maxx = x end
        if y > maxy then maxy = y end
    end
    if minx == math.huge then return nil end
    return minx, miny, maxx, maxy
end
function RheaFoundation.anchorPointFromAlign(an, x1, y1, x2, y2)
    an = tonumber(an) or 5
    local h = (an - 1) % 3
    local v = math.floor((an - 1) / 3)
    local x = h == 0 and x1 or (h == 1 and (x1 + x2) / 2 or x2)
    local y = v == 0 and y2 or (v == 1 and (y1 + y2) / 2 or y1)
    return x, y
end
function RheaFoundation.setPositionTag(text, x, y, opts)
    text = tostring(text or "")
    if opts and opts.keepMove and LineOps.hasTag(text, "move", true) then return text end
    local pos = string.format("\\pos(%.3f,%.3f)", tonumber(x) or 0, tonumber(y) or 0)
    local replaced, changed = LineOps.replaceTagCall(text, "pos", pos, true)
    if changed then return replaced end
    return Rhea.injectFirst(text, pos)
end
function RheaFoundation.setAlignTag(text, an)
    text = tostring(text or "")
    local align = string.format("\\an%d", tonumber(an) or 5)
    if text:match("\\an[1-9]") then return (text:gsub("\\an[1-9]", align, 1)) end
    return Rhea.injectFirst(text, align)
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
function RheaFoundation.lineBoundsSize(line, text, style)
    if not line then return nil end
    local sample = Rhea.cloneLine(line)
    if text ~= nil then sample.text = tostring(text or "") end
    local ok, bw, bh = pcall(function()
        local data = RheaFoundation.parseLine(sample)
        local bounds = data:getLineBounds(true)
        if bounds then return bounds.w, bounds.h end
    end)
    if ok and bw and bh then return bw, bh end
    style = style or line.styleref or line.styleRef
    if style then
        local w, h = RheaFoundation.multilineTextExtents(style, sample.text)
        local outline = tonumber(style.outline) or 0
        return w + outline * 2, h + outline * 2
    end
    return nil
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
    local cfg = RheaConfig.read(prefix, defaults)
    for key, value in pairs(updates or {}) do
        if not defaults or defaults[key] ~= nil then
            currentConfig[RheaConfig.key(prefix, key)] = value
            cfg[key] = value
        else
            currentConfig[RheaConfig.key(prefix, key)] = nil
        end
    end
    RheaConfig.save()
    return cfg
end
function RheaConfig.section(prefix, defaults)
    local section = {
        read = function() return RheaConfig.read(prefix, defaults) end,
        write = function(updates) return RheaConfig.write(prefix, updates, defaults) end,
        defaults = defaults,
    }
    RheaConfig.defaults[prefix] = defaults
    RheaConfig.sections[prefix] = section
    return section
end
function RheaFoundation.choose(value, items, defaultValue)
    for _, item in ipairs(items or {}) do
        if value == item then return value end
    end
    return defaultValue or items and items[1]
end
function RheaFoundation.chooseAlias(value, aliases, items, defaultValue)
    local aliased = aliases and aliases[tostring(value or "")] or value
    return RheaFoundation.choose(aliased, items, defaultValue)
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
Rhea.Selection.dialogueIndices = EventOps.dialogueIndices
RheaFoundation.selectionDialogueIndices = Rhea.Selection.dialogueIndices
function RheaFoundation.currentFrameMs()
    if not aegisub or type(aegisub.project_properties) ~= "function" or type(aegisub.ms_from_frame) ~= "function" then
        return nil, "fade_err_frame_read"
    end
    local okProperties, properties = pcall(aegisub.project_properties)
    if not okProperties then return nil, "fade_err_frame_read" end
    local frame = properties and tonumber(properties.video_position)
    if not frame then return nil, "fade_err_no_frame" end
    local okMilliseconds, milliseconds = pcall(aegisub.ms_from_frame, frame)
    milliseconds = tonumber(milliseconds)
    if not okMilliseconds or not milliseconds or milliseconds ~= milliseconds or math.abs(milliseconds) == math.huge then
        return nil, "fade_err_frame_ms"
    end
    return milliseconds
end
local ShapeCore = assert(ShapeOptimizer and ShapeOptimizer.geometry)
RheaFoundation.Shapes = ShapeCore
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
function RheaFoundation.tagValue(tag, defaultValue)
    if type(tag) == "table" then
        local n = tonumber(tag.value)
        if n == nil then n = tonumber(tag.dim_value) end
        if n ~= nil then return n end
    end
    return defaultValue
end
function RheaFoundation.setTagValue(tag, value)
    if type(tag) ~= "table" then return end
    local n = tonumber(value) or 0
    tag.value = n
    tag.dim_value = n
end
function RheaFoundation.syncDimTags(tags)
    if type(tags) ~= "table" then return tags end
    for _, name in ipairs({"align", "scale_x", "scale_y", "angle", "angle_x", "angle_y", "shear_x", "shear_y", "fontsize", "outline_x", "outline_y", "shadow_x", "shadow_y"}) do
        if type(tags[name]) == "table" then RheaFoundation.setTagValue(tags[name], RheaFoundation.tagValue(tags[name], 0)) end
    end
    return tags
end
function RheaFoundation.assNumber(n)
    n = tonumber(n)
    if not n then return "0" end
    return tostring(Rhea.roundTo(n))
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
function RheaFoundation.atan2(dy, dx)
    dy, dx = tonumber(dy) or 0, tonumber(dx) or 0
    if math.atan2 then return math.atan2(dy, dx) end
    if dx > 0 then return math.atan(dy / dx) end
    if dx < 0 and dy >= 0 then return math.atan(dy / dx) + math.pi end
    if dx < 0 then return math.atan(dy / dx) - math.pi end
    if dy > 0 then return math.pi / 2 end
    if dy < 0 then return -math.pi / 2 end
    return 0
end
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
function RheaFoundation.replaceCollectedLines(lines, replacements, selectLast)
    local toDelete = {}
    local deletedBefore, insertedBefore = 0, 0
    for _, entry in ipairs(Rhea.Lines.sortedEntries(replacements)) do
        local insertAt = entry.line.number - deletedBefore + insertedBefore
        for i, newLine in ipairs(entry.newLines) do
            local selected = selectLast == nil and true or (selectLast and i == #entry.newLines)
            lines:addLine(newLine, function() return true end, selected, insertAt + i - 1)
        end
        toDelete[#toDelete + 1] = entry.line
        deletedBefore = deletedBefore + 1
        insertedBefore = insertedBefore + #entry.newLines
    end
    lines:deleteLines(toDelete, false)
    lines:insertLines()
    local newSel = lines:getSelection()
    return #newSel > 0 and newSel or nil
end
function RheaFoundation.insertCollectedLinesAfter(lines, additions, selectLast)
    lines:replaceLines()
    local insertedBefore = 0
    for _, entry in ipairs(Rhea.Lines.sortedEntries(additions)) do
        local insertAt = entry.line.number + insertedBefore + 1
        for i, newLine in ipairs(entry.newLines) do
            local selected = selectLast == nil and true or (selectLast and i == #entry.newLines)
            lines:addLine(newLine, function() return true end, selected, insertAt + i - 1)
        end
        insertedBefore = insertedBefore + #entry.newLines
    end
    lines:insertLines()
    local newSel = lines:getSelection()
    return #newSel > 0 and newSel or nil
end
local RheaOps = Rhea.Operations
do
local Quad, transformPoints, tagsFromQuad = ArchPersp.Quad, ArchPersp.transformPoints, ArchPersp.tagsFromQuad
local prepareForPerspective = ArchPersp.prepareForPerspective
local DEFAULTS = {
    mode = "Copy w/ corner swap", map = "ABCD (exact copy)",
    orgm = "3 minimize fax",
    set_sx = false, sx = 100, set_sy = false, sy = 100, qscale = 100,
}
local MODE_ITEMS = {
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
    local scale = 1
    if play_y and layoutY and play_y > 0 and layoutY > 0 then
        scale = play_y / layoutY
    end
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
    v = tonumber(v) or 0
    return { value = v, dim_value = v }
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
local function perspectiveStyle(style, name)
    local out = {}
    if type(style) == "table" then
        for k, v in pairs(style) do out[k] = v end
    end
    local raw = out.raw
    out.class = out.class or "style"
    out.name = out.name or name or "Default"
    out.fontname = out.fontname or "Arial"
    out.fontsize = tonumber(out.fontsize) or 20
    out.scale_x = tonumber(out.scale_x) or 100
    out.scale_y = tonumber(out.scale_y) or 100
    out.angle = tonumber(out.angle) or 0
    out.spacing = tonumber(out.spacing) or 0
    out.outline = tonumber(out.outline) or 0
    out.shadow = tonumber(out.shadow) or 0
    out.margin_l = tonumber(out.margin_l) or 0
    out.margin_r = tonumber(out.margin_r) or 0
    out.margin_t = tonumber(out.margin_t or out.margin_v) or 0
    out.align = tonumber(out.align) or 5
    out.bold = out.bold or false
    out.italic = out.italic or false
    out.underline = out.underline or false
    out.strikeout = out.strikeout or false
    out.color1 = out.color1 or "&H00FFFFFF"
    out.color2 = out.color2 or "&H00FFFFFF"
    out.color3 = out.color3 or "&H00000000"
    out.color4 = out.color4 or "&H00000000"
    out.raw = raw or table.concat({
        out.name, out.fontname, out.fontsize, out.scale_x, out.scale_y, out.angle,
        out.spacing, out.outline, out.shadow, out.margin_l, out.margin_r, out.margin_t,
        out.align, tostring(out.bold), tostring(out.italic), tostring(out.underline),
        tostring(out.strikeout), out.color1, out.color2, out.color3, out.color4,
    }, "|")
    return out
end
local function perspectiveStyles(styles, lineStyle, style)
    local out = {}
    if type(styles) == "table" then
        for name, st in pairs(styles) do
            if type(st) == "table" then
                out[name] = perspectiveStyle(st, name)
            end
        end
    end
    local styleName = lineStyle or (type(style) == "table" and style.name) or "Default"
    out[styleName] = perspectiveStyle(type(style) == "table" and style or out[styleName], styleName)
    if not out.Default then out.Default = out[styleName] end
    return out
end
local function lineForPerspective(line, style, meta, styles)
    local copy = {}
    for k, v in pairs(line or {}) do copy[k] = v end
    copy.text = tostring(copy.text or "")
    copy.style = copy.style or (type(style) == "table" and style.name) or "Default"
    local pstyles = perspectiveStyles(styles, copy.style, style)
    copy.styleRef = pstyles[copy.style] or pstyles.Default
    copy.parentCollection = {
        meta = perspectiveMeta(meta),
        styles = pstyles,
    }
    return copy
end
local function buildTags(line, style, meta, styles)
    local pmeta = perspectiveMeta(meta)
    local prepared = lineForPerspective(line, style, pmeta, styles)
    local eff = AssContext.effectiveTags(prepared, ASS, AMLine)
    local x, y, err = AssContext.position(prepared)
    assert(x and y, err)
    local ox, oy = AssContext.origin(prepared)
    local pos, org = {x=x, y=y}, {x=ox, y=oy}
    return {
        align     = dimTag(AssContext.alignment(line.text, style)),
        scale_x   = eff.scale_x  or dimTag(style and style.scale_x or 100),
        scale_y   = eff.scale_y  or dimTag(style and style.scale_y or 100),
        angle     = eff.angle    or dimTag(style and style.angle or 0),
        angle_x   = eff.angle_x  or dimTag(0),
        angle_y   = eff.angle_y  or dimTag(0),
        shear_x   = eff.shear_x  or dimTag(0),
        shear_y   = eff.shear_y  or dimTag(0),
        fontsize  = eff.fontsize or dimTag(style and style.fontsize or 20),
        position  = { x = pos.x, y = pos.y },
        origin    = { x = org.x, y = org.y },
        outline_x = eff.outline_x or eff.outline or dimTag(style and style.outline or 0),
        outline_y = eff.outline_y or eff.outline or dimTag(style and style.outline or 0),
        shadow_x  = eff.shadow_x or eff.shadow or dimTag(style and style.shadow or 0),
        shadow_y  = eff.shadow_y or eff.shadow or dimTag(style and style.shadow or 0),
    }
end
local function planeTransformTags(t)
    RheaFoundation.syncDimTags(t)
    return string.format(
        "\\frx%.4f\\fry%.4f\\frz%.4f\\fax%.6f\\fay%.6f\\fscx%.4f\\fscy%.4f",
        RheaFoundation.tagValue(t.angle_x, 0), RheaFoundation.tagValue(t.angle_y, 0), RheaFoundation.tagValue(t.angle, 0),
        RheaFoundation.tagValue(t.shear_x, 0), RheaFoundation.tagValue(t.shear_y, 0),
        RheaFoundation.tagValue(t.scale_x, 100), RheaFoundation.tagValue(t.scale_y, 100))
end
local function serializeInto(line, t)
    local stripped = RheaFoundation.removeTags(line.text,
        {"fr","frx","fry","frz","fax","fay","fscx","fscy","pos","org"})
    local s = planeTransformTags(t) .. string.format("\\org(%.3f,%.3f)\\pos(%.3f,%.3f)",
        t.origin.x, t.origin.y, t.position.x, t.position.y)
    if stripped:match("^{") then
        line.text = stripped:gsub("^{", "{" .. s, 1)
    else
        line.text = "{" .. s .. "}" .. stripped
    end
    line.text = line.text:gsub("{}", "")
end
local function parsePlanePoints(raw)
    local points = {}
    raw = tostring(raw or ""):gsub("#7C", "|"):gsub("^e", "")
    for pair in (raw .. "|"):gmatch("(.-)|") do
        local x, y = pair:match("^%s*([^;]+);([^;]+)%s*$")
        x, y = Core.finiteNumber(x), Core.finiteNumber(y)
        if not x or not y then return nil end
        points[#points + 1] = {x, y}
    end
    return #points == 4 and points or nil
end
local function parseBakedPlane(text)
    local body = tostring(text or ""):match("{\\_persp%(([^%)]*)%)}")
    if not body then return nil end
    local values, points = LineOps.splitArguments(body), {}
    if #values ~= 8 then return nil end
    for index = 1, #values, 2 do
        local x, y = Core.finiteNumber(values[index]), Core.finiteNumber(values[index + 1])
        if not x or not y then return nil end
        points[#points + 1] = {x, y}
    end
    return points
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
    if type(line.extra) ~= "table" then line.extra = {} end
    line.extra["_aegi_perspective_ambient_plane"] = plane
    return true
end
local function bakeExtradata(line)
    if type(line.extra) ~= "table" then return false end
    local pts = parsePlanePoints(line.extra["_aegi_perspective_ambient_plane"])
    local comment = planeMarker(pts)
    if comment then
        if line.text:match("^{\\_persp%(") then
            line.text = line.text:gsub("^{\\_persp%([^%)]+%)}", comment, 1)
        else
            line.text = comment .. line.text
        end
        return true
    end
    return false
end
local function restoreExtradata(line)
    if not line or not line.text then return false end
    local pts = parseBakedPlane(line.text)
    local plane = planeExtraString(pts)
    if plane then
        if type(line.extra) ~= "table" then line.extra = {} end
        line.extra["_aegi_perspective_ambient_plane"] = plane
        line.text = line.text:gsub("{\\_persp%([^%)]+%)}", "")
        return true
    end
    return false
end
local function finite(n)
    return type(n) == "number" and n == n and n ~= math.huge and n ~= -math.huge
end
local function validDim(n)
    return finite(n) and n > rheaDimensionEpsilon
end
local function validQuad(q)
    if type(q) ~= "table" or #q ~= 4 then return false end
    for i = 1, 4 do
        if type(q[i]) ~= "table" or not finite(q[i][1]) or not finite(q[i][2]) then return false end
    end
    local area = 0
    for i = 2, 3 do
        area = area + (q[i][1] - q[1][1]) * (q[i + 1][2] - q[1][2])
            - (q[i + 1][1] - q[1][1]) * (q[i][2] - q[1][2])
    end
    return finite(area) and math.abs(area) > rheaDimensionEpsilon * rheaDimensionEpsilon
end
local function tagsAreFinite(tags)
    local scalarTags = {"scale_x", "scale_y", "angle", "angle_x", "angle_y", "shear_x", "shear_y"}
    for _, name in ipairs(scalarTags) do
        if not tags[name] or not finite(RheaFoundation.tagValue(tags[name])) then return false end
    end
    return tags.position and tags.origin
        and finite(tags.position.x) and finite(tags.position.y)
        and finite(tags.origin.x) and finite(tags.origin.y)
end
local function applyTagsFromQuad(tags, quad, w, h, orgMode)
    if not validQuad(quad) or not validDim(w) or not validDim(h) then
        return false
    end
    RheaFoundation.syncDimTags(tags)
    local ok = pcall(function()
        local Q = Quad{quad[1], quad[2], quad[3], quad[4]}
        tagsFromQuad(tags, Q, w, h, orgMode or 3, layoutScale)
    end)
    if not ok then return false end
    RheaFoundation.syncDimTags(tags)
    return tagsAreFinite(tags)
end
local function removeClipTag(text)
    return RheaFoundation.removeTags(text, {"clip","iclip"})
end
local function shapeExtentsForPerspective(text)
    if not Rhea.isVectorLine(text) then return nil end
    local body = LineOps.analyzeText(text).drawing
    local minx, maxx, miny, maxy = math.huge, -math.huge, math.huge, -math.huge
    local found = false
    for sx, sy in body:gmatch("([%+%-]?[%d%.]+[eE%+%-]*)%s+([%+%-]?[%d%.]+[eE%+%-]*)") do
        local x, y = tonumber(sx), tonumber(sy)
        if x and y then
            found = true
            if x < minx then minx = x end
            if x > maxx then maxx = x end
            if y < miny then miny = y end
            if y > maxy then maxy = y end
        end
    end
    if not found then return nil end
    return math.max(maxx - minx, 0.01), math.max(maxy - miny, 0.01)
end
local function measureStyleForPerspective(line, style)
    local s = {}
    for k, v in pairs(style or {}) do s[k] = v end
    local head = tostring(line and line.text or ""):match("^{(.-)}") or ""
    RheaFoundation.applyInlineStyleTags(s, head)
    local fn = head:match("\\fn([^\\}]*)")
    if fn and fn ~= "" then s.fontname = fn end
    local b = head:match("\\b([01])")
    if b then s.bold = (b == "1") end
    local i = head:match("\\i([01])")
    if i then s.italic = (i == "1") end
    return s
end
local function getExtents(line, style, tags)
    local sw, sh = shapeExtentsForPerspective(line and line.text)
    if validDim(sw) and validDim(sh) then return sw, sh end
    local clean = Rhea.visibleText(line and line.text or "")
    if clean == "" or clean:match("^%s*$") then return 100, 100 end
    local measureStyle = measureStyleForPerspective(line, style)
    local ok, w, h = pcall(RheaFoundation.multilineTextExtents, measureStyle, line and line.text or "")
    if not ok or not validDim(w) or not validDim(h) then return 100, 100 end
    local sx = RheaFoundation.tagValue(tags and tags.scale_x, tonumber(measureStyle.scale_x) or 100)
    local sy = RheaFoundation.tagValue(tags and tags.scale_y, tonumber(measureStyle.scale_y) or 100)
    if validDim(sx) then w = w / (sx / 100) end
    if validDim(sy) then h = h / (sy / 100) end
    if not validDim(w) or not validDim(h) then return 100, 100 end
    return math.max(w, 0.01), math.max(h, 0.01)
end
local function prepareTagsForPerspective(line, style, meta, styles)
    local data = RheaFoundation.parseLine(lineForPerspective(line, style, meta, styles))
    if type(prepareForPerspective) == "function" then
        local ok, tags, w, h = pcall(prepareForPerspective, ASS, data)
        if ok and tags and validDim(w) and validDim(h) then
            if tostring(line and line.text or ""):find("\\N", 1, true)
                or tostring(line and line.text or ""):find("\\n", 1, true) then
                local mw, mh = getExtents(line, style, tags)
                if validDim(mw) and validDim(mh) then w, h = mw, mh end
            end
            return tags, w, h
        end
    end
    local tags = buildTags(line, style, meta, styles)
    local w, h = getExtents(line, style, tags)
    return tags, w, h
end
local function buildQuadFor(line, style, meta, styles)
    local t, w, h = prepareTagsForPerspective(line, style, meta, styles)
    RheaFoundation.syncDimTags(t)
    local pts = transformPoints(t, w, h, nil, layoutScale)
    local q = {}
    for i = 1, 4 do q[i] = {pts[i][1], pts[i][2]} end
    return q, t, w, h
end
local function safeBuildQuadFor(line, style, meta, styles)
    if not line or not style or not line.text then return nil end
    local ok, q, t, w, h = pcall(buildQuadFor, line, style, meta, styles)
    if not ok then return nil end
    if not validQuad(q) or not validDim(w) or not validDim(h) then
        return nil
    end
    return q, t, w, h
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
    {"ABDC (swap CD)",     {1,2,4,3}},
    {"BACD (swap AB)",     {2,1,3,4}},
    {"AB src + CD dst",    "AB_src_CD_dst"},
    {"CD src + AB dst",    "CD_src_AB_dst"},
    {"AC src + BD dst",    "AC_src_BD_dst"},
    {"BD src + AC dst",    "BD_src_AC_dst"},
}
local function mapNames()
    return Functional.list.map(MAPPINGS, function(v) return v[1] end)
end
local function findMapping(name)
    for _, v in ipairs(MAPPINGS) do
        if v[1] == name then return v[2] end
    end
    return {1,2,3,4}
end
local function normalizePerspectiveMode(mode)
    if type(mode) == "string" and mode:find("Copy Exact", 1, true) then
        return "Copy Exact (same plane)"
    end
    if type(mode) == "string" and (mode:find("Copy Static Plane", 1, true) or mode:find("Copy Translate", 1, true)) then
        return "Copy Static Plane (keep \\pos)"
    end
    if type(mode) == "string" and (mode:find("Copy Move Plane", 1, true) or mode:find("Copy Transport", 1, true)) then
        return "Copy Move Plane (whole plane)"
    end
    return mode
end
local function normalizePerspectiveMap(name)
    name = tostring(name or "")
    if name:find("^ABCD") then return "ABCD (exact copy)" end
    if name:find("^BADC") then return "BADC (h-mirror)" end
    if name:find("^DCBA") then return "DCBA (v-mirror)" end
    if name:find("^CDAB") then return "CDAB (rot 180)" end
    if name:find("^BCDA") then return "BCDA (rot 90 CW)" end
    if name:find("^DABC") then return "DABC (rot 90 CCW)" end
    if name:find("^ABDC") then return "ABDC (swap CD)" end
    if name:find("^BACD") then return "BACD (swap AB)" end
    if name:find("^AB src") or name:find("^AB source") then return "AB src + CD dst" end
    if name:find("^CD src") or name:find("^CD source") then return "CD src + AB dst" end
    if name:find("^AC src") or name:find("^AC source") then return "AC src + BD dst" end
    if name:find("^BD src") or name:find("^BD source") then return "BD src + AC dst" end
    return name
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
local function quadFromTags(tags, w, h)
    if not validDim(w) or not validDim(h) then return nil end
    RheaFoundation.syncDimTags(tags)
    local ok, pts = pcall(transformPoints, tags, w, h, nil, layoutScale)
    if not ok or type(pts) ~= "table" then return nil end
    local q = {}
    for i = 1, 4 do
        if type(pts[i]) ~= "table" then return nil end
        q[i] = {pts[i][1], pts[i][2]}
    end
    return validQuad(q) and q or nil
end
local function applyCopiedPlane(line, tags, w, h, removeClip)
    if not tagsAreFinite(tags) then return false end
    local q = quadFromTags(tags, w, h)
    if not q then return false end
    serializeInto(line, tags)
    setPlaneExtra(line, q)
    if removeClip then line.text = removeClipTag(line.text) end
    return true
end
local rotateGeometry = {"fr","frx","fry","frz","fax","fay","fscx","fscy","pos","move","org"}
local function rotateCurrentPlane(line, style, meta, styles, mapping, orgMode)
    local text = line.text
    local head = 0
    while text:sub(head + 1, head + 1) == "{" do
        local close = text:find("}", head + 1, true)
        if not close then break end
        head = close
    end
    local positions = 0
    for _, call in ipairs(LineOps.tagCalls(text, {"fr","frx","fry","frz","fax","fay","fscx","fscy",
            "pos","move","org","an","a","r","fs","fn","fsp","b","i","pbo"})) do
        if not call.top_level or call.name == "r" or call.start > head then return false end
        if call.name == "move" or call.name == "pos" then positions = positions + 1 end
    end
    if positions > 1 then return false end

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
    local endQuad, alignment
    if move then
        orgMode = 1
        if fixedOrigin then
            tags.position.x, tags.position.y = tonumber(move[3]), tonumber(move[4])
            local last = quadFromTags(tags, w, h)
            if not last then return false end
            endQuad = remapQuad(last, last, mapping)
        else
            alignment = 7 + (tags.align.value - 1) % 3
            local pivot = Quad(target):uv_to_xy({(alignment - 7) / 2, 0})
            tags.origin.x, tags.origin.y = pivot[1], pivot[2]
            RheaFoundation.setTagValue(tags.align, alignment)
        end
    elseif orgMode == 3 and tags.angle_x.value == 0 and tags.angle_y.value == 0 then
        orgMode = 2
    end
    if not applyTagsFromQuad(tags, target, w, h, orgMode) then return false end
    local x, y = tags.position.x, tags.position.y
    local payload = planeTransformTags(tags)
    if not alignment then
        payload = payload .. string.format("\\org(%.3f,%.3f)", tags.origin.x, tags.origin.y)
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
    text = text:gsub("{\\_persp%([^%)]+%)}", planeMarker(target))
    line.text = LineOps.prependTag(text, payload)
    setPlaneExtra(line, target)
    return true
end
local function applyQuad(line, tags, quad, w, h, orgMode, removeClip)
    if not applyTagsFromQuad(tags, quad, w, h, orgMode) then
        return false
    end
    serializeInto(line, tags)
    setPlaneExtra(line, quad)
    if removeClip then line.text = removeClipTag(line.text) end
    return true
end
local function applyQuadLockedScale(line, tags, quad, w, h, targetFscx, targetFscy, removeClip)
    if (targetFscx and not validDim(targetFscx)) or (targetFscy and not validDim(targetFscy)) then
        return false
    end
    local probe = {}
    for k, v in pairs(tags) do
        if type(v) == "table" then
            probe[k] = {}
            for k2, v2 in pairs(v) do probe[k][k2] = v2 end
        end
    end
    if not applyTagsFromQuad(probe, quad, w, h, 3) then
        return false
    end
    local natSx = RheaFoundation.tagValue(probe.scale_x, 100)
    local natSy = RheaFoundation.tagValue(probe.scale_y, 100)
    local fakeW, fakeH = w, h
    if targetFscx then fakeW = w * natSx / targetFscx end
    if targetFscy then fakeH = h * natSy / targetFscy end
    if not applyTagsFromQuad(tags, quad, fakeW, fakeH, 3) then
        return false
    end
    if targetFscx then RheaFoundation.setTagValue(tags.scale_x, targetFscx) end
    if targetFscy then RheaFoundation.setTagValue(tags.scale_y, targetFscy) end
    if not tagsAreFinite(tags) then return false end
    serializeInto(line, tags)
    setPlaneExtra(line, quad)
    if removeClip then line.text = removeClipTag(line.text) end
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
    return buildStyles(subs)
end
function RheaOps.Perspective.isPerspectiveLine(line)
    if type(line) ~= "table" then return false end
    if type(line.extra) == "table"
        and parsePlanePoints(line.extra["_aegi_perspective_ambient_plane"]) then
        return true
    end
    local text = tostring(line.text or "")
    if parseBakedPlane(text) then return true end
    return text:match("\\frx") ~= nil
        or text:match("\\fry") ~= nil
        or text:match("\\fax") ~= nil
        or text:match("\\fay") ~= nil
end
function RheaOps.Perspective.captureQuad(line, style, meta, styles)
    if not RheaOps.Perspective.isPerspectiveLine(line) then return nil end
    local q = safeBuildQuadFor(line, style, meta, styles)
    return q
end
function RheaOps.Perspective.reprojectLineToQuad(line, style, meta, styles, quad, selected)
    if not validQuad(quad) then return false end
    local tags, w, h = prepareTagsForPerspective(line, style, meta, styles)
    if not tags or not validDim(w) or not validDim(h) then return false end
    local targetSx = selected and selected.fscx and RheaFoundation.tagValue(tags.scale_x, 100) or nil
    local targetSy = selected and selected.fscy and RheaFoundation.tagValue(tags.scale_y, 100) or nil
    if targetSx or targetSy then
        return applyQuadLockedScale(line, tags, quad, w, h, targetSx, targetSy, false)
    end
    return applyQuad(line, tags, quad, w, h, 3, false)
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
    local removeCopyClip = false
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
                for _, i in ipairs(g.targets) do
                    LineOps.checkCancelled()
                    local line = subs[i]
                    local style = perspectivePickStyle(styles, line.style)
                    if style then
                        local dstQ, dstT, dstW, dstH = safeBuildQuadFor(line, style, meta, styles)
                        if dstQ then
                            if isExact then
                                copyPerspectiveState(dstT, srcT)
                                dstT.position = { x = srcT.position.x, y = srcT.position.y }
                                dstT.origin = { x = srcT.origin.x, y = srcT.origin.y }
                                if applyCopiedPlane(line, dstT, dstW, dstH, removeCopyClip) then
                                    subs[i] = line
                                    pairsDone = pairsDone + 1
                                else
                                    skipped = skipped + 1
                                end
                            elseif isStatic then
                                copyPerspectiveState(dstT, srcT)
                                dstT.origin = { x = srcT.origin.x, y = srcT.origin.y }
                                if applyCopiedPlane(line, dstT, dstW, dstH, removeCopyClip) then
                                    subs[i] = line
                                    pairsDone = pairsDone + 1
                                else
                                    skipped = skipped + 1
                                end
                            elseif isMovePlane then
                                copyPerspectiveState(dstT, srcT)
                                local dx = dstT.position.x - srcT.position.x
                                local dy = dstT.position.y - srcT.position.y
                                dstT.position = { x = srcT.position.x + dx, y = srcT.position.y + dy }
                                dstT.origin = { x = srcT.origin.x + dx, y = srcT.origin.y + dy }
                                if applyCopiedPlane(line, dstT, dstW, dstH, removeCopyClip) then
                                    subs[i] = line
                                    pairsDone = pairsDone + 1
                                else
                                    skipped = skipped + 1
                                end
                            else
                                local outQ = remapQuad(srcQ, dstQ, mapping)
                                if applyQuad(line, dstT, outQ, dstW, dstH, orgMode, removeCopyClip) then
                                    subs[i] = line
                                    pairsDone = pairsDone + 1
                                else
                                    skipped = skipped + 1
                                end
                            end
                        else
                            skipped = skipped + 1
                        end
                    else
                        skipped = skipped + 1
                    end
                end
                groupsDone = groupsDone + 1
            else
                skipped = skipped + 1
            end
    end
    local tag = isExact and "exact" or (isStatic and "static-plane" or (isMovePlane and "move-plane" or "copy"))
    return perspectiveFinish(
        string.format("Rhea Signs - Perspective: %s (%d grupos, %d destinos, %d omitidos)",
            tag, groupsDone, pairsDone, skipped),
        pairsDone,
        string.format("Perspective Copy: 0 lines changed (%d groups, %d skipped).", groupsDone, skipped)
    )
end
local function pkDispatch(subs, sel, opts)
    sel = RheaFoundation.selectionDialogueIndices(subs, sel)
    return Rhea.Lines.atomic(subs, function()
        if not subs or not sel or #sel == 0 then return end
        local meta, styles = buildStyles(subs)
        layoutScale = computeLayoutScale(meta)
        local C = pkConfig.read()
        C = Functional.table.union(opts or {}, C, DEFAULTS)
        C.mode = normalizePerspectiveMode(C.mode)
        C.map = normalizePerspectiveMap(C.map)
        C.mode = RheaFoundation.choose(C.mode, MODE_ITEMS, DEFAULTS.mode)
        C.map = RheaFoundation.choose(C.map, mapNames(), DEFAULTS.map)
        C.orgm = RheaFoundation.choose(C.orgm, orgItems, DEFAULTS.orgm)
        for _, key in ipairs({"sx", "sy", "qscale"}) do
            C[key] = RheaFoundation.configNumber(C[key], DEFAULTS[key], rheaDimensionEpsilon)
        end
        pkConfig.write(C)
        local res = C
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
        if res.mode == "Bake Extradata" then
            local done = 0
            for _, i in ipairs(sel) do
            LineOps.checkCancelled()
                local line = subs[i]
                if bakeExtradata(line) then
                    subs[i] = line
                    done = done + 1
                end
            end
            return perspectiveFinish("Rhea Signs - Perspective Bake Extradata", done,
                "Bake Extradata: 0 lines changed (no perspective ambient plane data).")
        end
        if res.mode == "Restore Extradata" then
            local done = 0
            for _, i in ipairs(sel) do
            LineOps.checkCancelled()
                local line = subs[i]
                if restoreExtradata(line) then
                    subs[i] = line
                    done = done + 1
                end
            end
            return perspectiveFinish("Rhea Signs - Perspective Restore Extradata", done,
                "Restore Extradata: 0 lines changed (no baked \\_persp marker).")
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
        if res.mode == "Scale Quad (3D Box)" then
            local changed, skipped = 0, 0
            for _, i in ipairs(sel) do
            LineOps.checkCancelled()
                local line = subs[i]
                local style = perspectivePickStyle(styles, line.style)
                if style then
                    local q, t, w, h = safeBuildQuadFor(line, style, meta, styles)
                    if q then
                        local nq = scaleQuad(q, res.qscale)
                        if applyQuad(line, t, nq, w, h, orgMode, false) then
                            subs[i] = line
                            changed = changed + 1
                        else
                            skipped = skipped + 1
                        end
                    else
                        skipped = skipped + 1
                    end
                else
                    skipped = skipped + 1
                end
            end
            return perspectiveFinish("Rhea Signs - Perspective Scale Quad", changed,
                string.format("Scale Quad: 0 lines changed (%d skipped).", skipped))
        end
        if res.mode == "Identity reproject" then
            local changed, skipped = 0, 0
            for _, i in ipairs(sel) do
            LineOps.checkCancelled()
                local line = subs[i]
                local style = perspectivePickStyle(styles, line.style)
                if style then
                    local q, t, w, h = safeBuildQuadFor(line, style, meta, styles)
                    if q then
                        if applyQuad(line, t, q, w, h, orgMode, false) then
                            subs[i] = line
                            changed = changed + 1
                        else
                            skipped = skipped + 1
                        end
                    else
                        skipped = skipped + 1
                    end
                else
                    skipped = skipped + 1
                end
            end
            return perspectiveFinish("Rhea Signs - Perspective Identity Reproject", changed,
                string.format("Identity reproject: 0 lines changed (%d skipped).", skipped))
        end
        if res.mode == "Mass FSC (lock quad)" then
            local changed, skipped = 0, 0
            for _, i in ipairs(sel) do
            LineOps.checkCancelled()
                local line = subs[i]
                local style = perspectivePickStyle(styles, line.style)
                if style then
                    local q, t, w, h = safeBuildQuadFor(line, style, meta, styles)
                    if q then
                        local fx = res.set_sx and res.sx or RheaFoundation.tagValue(t.scale_x, 100)
                        local fy = res.set_sy and res.sy or RheaFoundation.tagValue(t.scale_y, 100)
                        if applyQuadLockedScale(line, t, q, w, h, fx, fy, false) then
                            subs[i] = line
                            changed = changed + 1
                        else
                            skipped = skipped + 1
                        end
                    else
                        skipped = skipped + 1
                    end
                else
                    skipped = skipped + 1
                end
            end
            return perspectiveFinish("Rhea Signs - Perspective Mass FSC", changed,
                string.format("Mass FSC: 0 lines changed (%d skipped).", skipped))
        end
        if res.mode and res.mode:match("^Copy") then
            return runCopyMode(subs, sel, styles, res, orgMode, meta)
        end
    end)
end
RheaOps.Perspective.run = pkDispatch
RheaOps.Perspective.loadConfig = function()
    local C = pkConfig.read()
    C = Functional.table.union(C, DEFAULTS)
    C.mode = normalizePerspectiveMode(C.mode)
    C.map = normalizePerspectiveMap(C.map)
    C.mode = RheaFoundation.choose(C.mode, MODE_ITEMS, DEFAULTS.mode)
    C.map = RheaFoundation.choose(C.map, mapNames(), DEFAULTS.map)
    C.orgm = RheaFoundation.choose(C.orgm, orgItems, DEFAULTS.orgm)
    return C
end
RheaOps.Perspective.modes = MODE_ITEMS
RheaOps.Perspective.mapNames = mapNames
RheaOps.Perspective.orgModes = orgItems
end
do
local maskFile = aegisub.decode_path("?user") .. "/dramaturgy_masks.txt"
local builtinMasks = [[mask:square:m -50 -50 l 50 -50 50 50 -50 50:
mask:rounded:m -100 -25 b -100 -92 -92 -100 -25 -100 l 25 -100 b 92 -100 100 -92 100 -25 l 100 25 b 100 92 92 100 25 100 l -25 100 b -92 100 -100 92 -100 25 l -100 -25:
mask:circle:m -100 -100 b -45 -155 45 -155 100 -100 b 155 -45 155 45 100 100 b 46 155 -45 155 -100 100 b -155 45 -155 -45 -100 -100:
mask:triangle:m -120 70 l 120 70 l 0 -140:
]]
local function clipCommandsToLocalDrawing(cmds, ox, oy)
    local parts = {}
    for _, cmd in ipairs(cmds or {}) do
        parts[#parts + 1] = cmd.type
        for i = 1, #cmd.pts, 2 do
            parts[#parts + 1] = RheaFoundation.assNumber(cmd.pts[i] - ox)
            parts[#parts + 1] = RheaFoundation.assNumber(cmd.pts[i + 1] - oy)
        end
    end
    return table.concat(parts, " ")
end
local function extractClipMaskShape(text)
    local clip = RheaFoundation.firstClipTag(text)
    if not clip then return nil end
    local x1, y1, x2, y2 = RheaFoundation.clipBBox(clip)
    if not x1 or not y1 or not x2 or not y2 then return nil end
    local cmds = RheaFoundation.clipCommands(clip)
    if not cmds or #cmds == 0 then return nil end
    return clipCommandsToLocalDrawing(cmds, x1, y1), x1, y1, x2, y2
end
local function replaceDrawing(lineText, shape)
    local text = tostring(lineText or "")
    for _, section in ipairs(LineOps.scanSections(text)) do
        if section.type == "drawing" then
            return text:sub(1, section.start - 1) .. "{\\p1\\fscx100\\fscy100}" .. shape .. text:sub(section.finish + 1)
        end
    end
    return text
end
local drDefaults = {
    mask_source = "from clip", alignment = "an7",
    create_layer = true, replace_mask = false, bicubic = false,
    use_alpha = false, alpha_value = "80",
    use_color = true,  color_value = "#000000",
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
local function insertedMaskSelection(sel, additions)
    local entries = {}
    for line in pairs(additions) do entries[#entries + 1] = line.number end
    table.sort(entries)
    local selected = {}
    for _, i in ipairs(sel) do
        local lo, hi = 1, #entries + 1
        while lo < hi do
            local mid = math.floor((lo + hi) / 2)
            if entries[mid] < i then lo = mid + 1 else hi = mid end
        end
        selected[#selected + 1] = i + lo - 1
    end
    for offset, n in ipairs(entries) do
        selected[#selected + 1] = n + offset
    end
    return selected
end
local function applyMask(subs, sel, opts)
    local masks, _ = loadMaskLibrary()
    local lines = LineCollection(subs, RheaFoundation.selectionDialogueIndices(subs, sel), Rhea.isDialogue)
    local lineMeta = lines.meta or {}
    local placementContext = AssContext.fromSubtitles(subs)
    placementContext.meta = lineMeta
    local additions = {}
    local changed = false
    lines:runCallback(function(_, line)
        LineOps.checkCancelled()
        local text = line.text or ""
        local sourceText = text
        local colorTag = opts.use_color and ("\\c" .. Rhea.htmlToAss(opts.color_value or "#000000")) or ""
        local alphaTag = opts.use_alpha and ("\\alpha&H" .. RheaFoundation.sanitizeAlpha(opts.alpha_value) .. "&") or ""
        local target = line
        local sourceIsClip = opts.mask_source == "from clip"
        local clipPath, x1, y1, x2, y2
        if sourceIsClip then
            clipPath, x1, y1, x2, y2 = extractClipMaskShape(sourceText)
        end
        local libraryShape
        if not sourceIsClip then
            libraryShape = findMaskShape(masks, opts.mask_source)
            if not libraryShape then return end
            local px, py = AssContext.position(line, placementContext)
            if not px or not py then return end
        end
        if opts.create_layer and not opts.replace_mask then
            if sourceIsClip then
                if not clipPath then return end
            end
            local baseLayer = tonumber(line.layer) or 0
            local maskLine = Rhea.cloneLine(line)
            if baseLayer <= 0 then
                line.layer = 1
                maskLine.layer = 0
                changed = true
            else
                maskLine.layer = baseLayer - 1
            end
            if sourceIsClip then
                maskLine.text = RheaFoundation.removeTags(maskLine.text or "", {"clip", "iclip"})
                line.text = RheaFoundation.removeTags(line.text or "", {"clip", "iclip"})
            end
            additions[line] = maskLine
            changed = true
            target = maskLine
            text = sourceText
        end
        if opts.replace_mask then
            if not Rhea.isVectorLine(text) then return end
            if sourceIsClip then
                if not clipPath then return end
                local an = tonumber(tostring(opts.alignment or "an7"):match("an([1-9])")) or 7
                local cx, cy = RheaFoundation.anchorPointFromAlign(an, x1, y1, x2, y2)
                target.text = RheaFoundation.removeTags(target.text, {"clip", "iclip"})
                target.text = replaceDrawing(target.text, clipPath)
                target.text = RheaFoundation.setAlignTag(target.text, an)
                target.text = RheaFoundation.setPositionTag(target.text, cx, cy)
                target.text = LineOps.prependTag(LineOps.removeTags(target.text, {"org", "frz", "fr", "frx", "fry", "fax", "fay"}), "\\frz0\\frx0\\fry0\\fax0\\fay0")
            else
                target.text = replaceDrawing(target.text, libraryShape)
            end
            changed = true
        elseif sourceIsClip then
            if not clipPath then return end
            local an = tonumber(tostring(opts.alignment or "an7"):match("an([1-9])")) or 7
            local cx, cy = RheaFoundation.anchorPointFromAlign(an, x1, y1, x2, y2)
            target.text = string.format(
                "{\\an%d\\blur1\\bord0\\shad0\\fscx100\\fscy100\\frz0\\frx0\\fry0\\fax0\\fay0%s%s\\pos(%.3f,%.3f)\\p1}%s",
                an, colorTag, alphaTag, cx, cy, clipPath)
            changed = true
        else
            local rotTags = {}
            for _, call in ipairs(LineOps.tagCalls(text, {"org", "frz", "fr", "frx", "fry"})) do
                if call.top_level then rotTags[#rotTags + 1] = call.raw end
            end
            local px, py = AssContext.position(line, placementContext)
            if not px or not py then return end
            target.text = string.format(
                "{\\%s\\bord0\\shad0\\blur1%s\\pos(%s,%s)%s%s\\p1}%s",
                opts.alignment, table.concat(rotTags), Rhea.formatNum(px), Rhea.formatNum(py), colorTag, alphaTag, libraryShape)
            changed = true
        end
        if opts.bicubic then
            if target.text:match("\\q2") then
                target.text = target.text:gsub("\\q2", ""):gsub("{}", "")
            else
                target.text = "{\\q2}" .. target.text
                target.text = target.text:gsub("\\q2}{\\", "\\q2\\")
            end
            changed = true
        end
    end)
    if not changed then return sel, false end
    if opts.create_layer and not opts.replace_mask then
        RheaFoundation.insertCollectedLinesAfter(lines, additions, true)
        return insertedMaskSelection(sel, additions), true
    end
    lines:replaceLines()
    return sel, true
end
local function drDispatch(subs, sel, opts)
    return Rhea.Lines.atomic(subs, function()
        if not sel or #sel == 0 then showMsg(L("err_no_selection")); return nil, false end
        local cfg = drConfig.read()
        cfg = Functional.table.union(opts or {}, cfg, drDefaults)
        local saved, saveErr = pcall(drConfig.write, cfg)
        if not saved and aegisub and aegisub.log then
            aegisub.log(1, "Rhea Signs: could not save mask settings: %s\n", tostring(saveErr))
        end
        local newSel, changed = applyMask(subs, sel, cfg)
        if changed then aegisub.set_undo_point("Rhea Signs - Masks Apply") end
        return newSel, changed == true
    end)
end
RheaOps.Masks.run = drDispatch
RheaOps.Masks.maskNames = function() local _, names = loadMaskLibrary(); return names end
RheaOps.Masks.defaults = drDefaults
RheaOps.Masks.loadConfig = drConfig.read
RheaOps.Masks.saveConfig = drConfig.write
RheaOps.Masks.saveMask = saveMask
RheaOps.Masks.deleteMask = deleteMask
RheaOps.Masks.actionItems = {"Apply Mask", "Create Layer", "Replace Mask", "Save Shape", "Delete Shape"}
RheaOps.Masks.actions = {
    Apply = "Apply Mask",
    Create = "Create Layer",
    Replace = "Replace Mask",
    Save = "Save Shape",
    Delete = "Delete Shape",
}
RheaOps.Masks.alignments = {"an1", "an2", "an3", "an4", "an5", "an6", "an7", "an8", "an9"}
RheaOps.Masks.alphaValues = {"00", "20", "40", "60", "80", "A0", "C0", "E0", "FF"}
end
do
local signGeomTags = {"clip","iclip","pos","move","org","an","frx","fry","frz","fr","fax","fay"}
local function stripGeneratedGeometry(tags)
    return RheaFoundation.removeTags(tostring(tags or ""), signGeomTags)
end
local function tagsWithGeometry(tags, geom)
    local cleaned = stripGeneratedGeometry(tags)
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
local signRotItems = {"Normal", "Invertido", "Vertical"}
local signTypeAliases = { ["Duracion"] = "Duration", ["Duracao"] = "Duration" }
local signRotAliases = { ["Inverted"] = "Invertido" }
local function normalizeSignConfig(cfg)
    cfg = Functional.table.union(cfg or {}, DEFAULTS)
    cfg.type_mode = RheaFoundation.chooseAlias(cfg.type_mode, signTypeAliases, signTypeItems, DEFAULTS.type_mode)
    cfg.circ_rot = RheaFoundation.chooseAlias(cfg.circ_rot, signRotAliases, signRotItems, DEFAULTS.circ_rot)
    for _, key in ipairs({"vertical_gap", "circ_radio", "circ_track"}) do
        cfg[key] = Core.finiteNumber(cfg[key]) or DEFAULTS[key]
    end
    return cfg
end
local soConfig = RheaConfig.section("so", DEFAULTS)
local function prepareSignLine(subs, meta, styles, line)
    pcall(karaskel.preproc_line, subs, meta, styles, line)
    line.styleref = line.styleref or styles[line.style] or styles.Default
    if not line.styleref then return false end
    line.x, line.y = AssContext.position(line, {styles = styles, meta = meta, sub = subs})
    return line.x ~= nil and line.y ~= nil
end
local function typewriterOffset(line, index, count, mode)
    local startMs = tonumber(line and line.start_time) or 0
    local endMs = tonumber(line and line.end_time) or startMs
    local duration = math.max(0, endMs - startMs)
    if mode == "Frame" and aegisub.frame_from_ms and aegisub.ms_from_frame then
        local okFrame, startFrame = pcall(aegisub.frame_from_ms, startMs)
        if okFrame and Core.finiteNumber(startFrame) then
            local okLast, lastFrame = pcall(aegisub.frame_from_ms, math.max(startMs, endMs - 1))
            local targetFrame = okLast and Core.finiteNumber(lastFrame) and math.min(startFrame + index, lastFrame) or startFrame + index
            local okTime, frameMs = pcall(aegisub.ms_from_frame, targetFrame)
            if okTime and Core.finiteNumber(frameMs) then
                return math.max(0, math.min(math.max(0, duration - 1), math.floor(frameMs - startMs + 0.5)))
            end
        end
    end
    return math.max(0, math.min(math.max(0, duration - 1),
        math.floor(index * duration / math.max(1, count))))
end
local function applyTypewriter(subs, sel, cfg)
    local cnt = 0
    local changedSelection = {}
    for _, i in ipairs(RheaFoundation.selectionDialogueIndices(subs, sel)) do
        LineOps.checkCancelled()
        local line = subs[i]
        local startMs = Core.finiteNumber(line.start_time)
        local endMs = Core.finiteNumber(line.end_time)
        if not line.comment and startMs and endMs and endMs > startMs then
            local tokens = Rhea.tokenize(line.text or "")
            local nchars = 0
            for _, tk in ipairs(tokens) do if tk.type == "char" then nchars = nchars + 1 end end
            if nchars > 0 then
                local out, idx = {}, 0
                for _, tk in ipairs(tokens) do
        LineOps.checkCancelled()
        if tk.type == "tag" then
                        local cleaned = RheaFoundation.removeTags(tk.content, {"alpha","1a","2a","3a","4a"})
                        if cleaned ~= "{}" then out[#out + 1] = cleaned end
                    elseif tk.type == "break" or tk.type == "drawing" then
                        out[#out + 1] = tk.content
                    else
                        local ts = typewriterOffset(line, idx, nchars, cfg.type_mode)
                        out[#out + 1] = string.format("{\\alpha&HFF&\\t(%d,%d,\\alpha&H00&)}%s", ts, ts + 1, tk.content)
                        idx = idx + 1
                    end
                end
                line.text = table.concat(out)
                subs[i] = line
                cnt = cnt + 1
                changedSelection[#changedSelection + 1] = i
            end
        end
    end
    if cnt > 0 then aegisub.set_undo_point("SignOps: Typewriter") end
    return cnt, cnt > 0 and changedSelection or nil
end
local function applyVertical(subs, sel, cfg)
    local meta, styles = karaskel.collect_head(subs, false)
    local lines = LineCollection(subs, sel, function(line)
        return Rhea.isDialogue(line) and not line.comment
    end)
    local replacements = {}
    local cnt = 0
    local verticalGap = tonumber(cfg.vertical_gap) or 0
    lines:runCallback(function(_, line)
        LineOps.checkCancelled()
        if not prepareSignLine(subs, meta, styles, line) then return end
        local px, py = LineOps.tagPair(line.text, "pos", line.x, line.y, true)
        local chars = {}
        local currentTags = ""
        local currentStyle = {}
        local currentBaseStyle = line.styleref
        for key, value in pairs(line.styleref) do currentStyle[key] = value end
        for _, token in ipairs(Rhea.tokenize(line.text or "")) do
            if token.type == "tag" then
                currentTags = currentTags .. token.content
                currentStyle, currentBaseStyle = RheaFoundation.applyInlineStyleTags(currentStyle, token.content, styles, currentBaseStyle, line.styleref)
            elseif token.type == "char" then
                local charStyle = {}
                for key, value in pairs(currentStyle) do charStyle[key] = value end
                chars[#chars + 1] = {content = token.content, tags = currentTags, style = charStyle}
            end
        end
        if #chars == 0 then return end
        local cy = 0
        local new_lines = {}
        for _, char in ipairs(chars) do
        LineOps.checkCancelled()
            local nline = Rhea.cloneLine(line)
            local _, chH = RheaFoundation.textExtents(char.style, char.content)
            local chh = Core.finiteNumber(chH) or 0
            local geom = string.format("\\an5\\pos(%.1f,%.1f)", px, py + cy)
            nline.text = tagsWithGeometry(char.tags, geom) .. char.content
            cy = cy + chh + verticalGap
            new_lines[#new_lines + 1] = nline
        end
        if #new_lines > 0 then
            replacements[line] = new_lines
            cnt = cnt + 1
        end
    end, true)
    if cnt <= 0 then return 0 end
    local newSel = RheaFoundation.replaceCollectedLines(lines, replacements, true)
    if cnt > 0 then aegisub.set_undo_point("SignOps: Vertical") end
    return cnt, cnt > 0 and (newSel or sel) or nil
end
local function applyCircle(subs, sel, cfg)
    local meta, styles = karaskel.collect_head(subs, false)
    local lines = LineCollection(subs, sel, function(line)
        return Rhea.isDialogue(line) and not line.comment
    end)
    local replacements, additions = {}, {}
    local cnt = 0
    lines:runCallback(function(_, line)
        LineOps.checkCancelled()
        if not prepareSignLine(subs, meta, styles, line) then return end
        local px, py, posCall = LineOps.tagPair(line.text, "pos", nil, nil, true)
        local ox, oy, orgCall = LineOps.tagPair(line.text, "org", nil, nil, true)
        if not (posCall and orgCall and px and py and ox and oy) then
        else
            local rad = math.sqrt((px - ox)^2 + (py - oy)^2) + (cfg.circ_radio or 0)
            local ang = RheaFoundation.atan2(py - oy, px - ox)
            if rad > rheaDimensionEpsilon then
                local parts = Rhea.tokenize(line.text)
                local curStyle = {}
                local currentBaseStyle = line.styleref
                for k,v in pairs(line.styleref) do curStyle[k]=v end
                local letters = {}
                local aw = 0
                local ht = ""
                local bordVal = LineOps.tagNumber(line.text, "bord", line.styleref.outline or 0, true)
                local ro = rad + (curStyle.fontsize / 2.2)
                for _, p in ipairs(parts) do
                    if p.type == "tag" then
                        ht = ht .. p.content
                        curStyle, currentBaseStyle = RheaFoundation.applyInlineStyleTags(curStyle, p.content, styles, currentBaseStyle, line.styleref)
                    elseif p.type == "char" then
                        local ch = p.content
                        local w = RheaFoundation.textExtents(curStyle, ch)
                        local sx = curStyle.scale_x / 100
                        local ar = w + (cfg.circ_track or 0) + ((curStyle.outline or bordVal) * 2 * sx)
                        local ac = ar / ro
                        table.insert(letters, {char = ch, angle_rad = ac, tags = ht})
                        aw = aw + ac
                    end
                end
                if #letters > 0 then aw = aw - ((cfg.circ_track or 0) / ro) end
                local pd = (py < oy) and 1 or -1
                if cfg.circ_invert then pd = pd * -1 end
                local acur = ang - (pd * (aw / 2))
                local new_lines = {}
                for _, let in ipairs(letters) do
        LineOps.checkCancelled()
                    if not let.char:match("^%s*$") then
                        local am = acur + (pd * (let.angle_rad / 2))
                        local fx = ox + rad * math.cos(am)
                        local fy = oy + rad * math.sin(am)
                        local rot = -math.deg(am) - 90
                        if cfg.circ_rot == "Vertical" then rot = 0
                        elseif cfg.circ_rot == "Invertido" then rot = rot + 180 end
                        local nline = Rhea.cloneLine(line)
                        local geom = string.format("\\an5\\pos(%.2f,%.2f)\\frz%.2f", fx, fy, rot)
                        nline.text = tagsWithGeometry(let.tags, geom) .. let.char
                        nline.layer = (tonumber(line.layer) or 0) + 1
                        table.insert(new_lines, nline)
                    end
                    acur = acur + (pd * let.angle_rad)
                end
                if #new_lines > 0 then
                    if cfg.circ_delete then
                        replacements[line] = new_lines
                    else
                        line.comment = true
                        line.text = "{Origin} " .. line.text
                        additions[line] = new_lines
                    end
                    cnt = cnt + 1
                end
            end
        end
    end)
    if cnt <= 0 then return 0 end
    if cfg.circ_delete then
        local newSel = RheaFoundation.replaceCollectedLines(lines, replacements, true)
        if cnt > 0 then aegisub.set_undo_point("SignOps: Circle") end
        return cnt, newSel or sel
    else
        local newSel = RheaFoundation.insertCollectedLinesAfter(lines, additions, true)
        if cnt > 0 then aegisub.set_undo_point("SignOps: Circle") end
        return cnt, newSel or sel
    end
end
local function parseVectorClip(text)
    return RheaFoundation.clipCommands(RheaFoundation.firstClipTag(text))
end
local function applyCurve(subs, sel)
    local meta, styles = karaskel.collect_head(subs, false)
    local lines = LineCollection(subs, sel, function(line)
        return Rhea.isDialogue(line) and not line.comment
    end)
    local replacements = {}
    local globalClipCmds = nil
    for _, i in ipairs(RheaFoundation.selectionDialogueIndices(subs, sel)) do
        LineOps.checkCancelled()
        globalClipCmds = parseVectorClip(subs[i].text)
        if globalClipCmds then break end
    end
    if not globalClipCmds then
        showMsg(L("msg_no_vector_curve"))
        return 0
    end
    local cnt = 0
    lines:runCallback(function(_, line)
        LineOps.checkCancelled()
        local clipCmds = parseVectorClip(line.text) or globalClipCmds
        local sampledPath, totalLen = RheaFoundation.samplePath(clipCmds, 40)
        if totalLen > 0 then
            if not prepareSignLine(subs, meta, styles, line) then return end
            local parts = Rhea.tokenize(line.text)
            local curStyle = {}
                local currentBaseStyle = line.styleref
            for k,v in pairs(line.styleref) do curStyle[k]=v end
            local letters = {}
            local totalW = 0
            local ht = ""
            local bordVal = LineOps.tagNumber(line.text, "bord", line.styleref.outline or 0, true)
            for _, p in ipairs(parts) do
                if p.type == "tag" then
                    ht = ht .. p.content
                    curStyle, currentBaseStyle = RheaFoundation.applyInlineStyleTags(curStyle, p.content, styles, currentBaseStyle, line.styleref)
                elseif p.type == "char" then
                    local ch = p.content
                    local w = RheaFoundation.textExtents(curStyle, ch)
                    local sx = curStyle.scale_x / 100
                    local ar = w + ((curStyle.outline or bordVal) * 2 * sx)
                    table.insert(letters, {char = ch, width = ar, tags = ht})
                    totalW = totalW + ar
                end
            end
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
    if cnt <= 0 then return 0 end
    local newSel = RheaFoundation.replaceCollectedLines(lines, replacements, true)
    if cnt > 0 then aegisub.set_undo_point("SignOps: Curve Text") end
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
RheaOps.Sign.defaults = DEFAULTS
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
    local result, active = {}, false
    for i, unit in ipairs(units) do
        local visible = not space(unit) and unit ~= "\\N" and unit ~= "\\n"
        if visible and not active then result[#result + 1] = {first=i-1, last=i} end
        if visible then result[#result].last = i end
        active = visible
    end
    return result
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
    model.words = words(model.units)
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
        local count = 0
        for _, unit in ipairs(model.units) do
            if not space(unit) and unit ~= "\\N" and unit ~= "\\n" then count = count + 1 end
        end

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

    if #source.words == #target.words then
        for i, word in ipairs(source.words) do
            if offset == word.first then return target.words[i].first end
            if offset == word.last then return target.words[i].last end
        end
    end
    return math.floor(offset * #target.units / math.max(1, #source.units) + 0.5)
end
local function sample(channel, x, name)
    local points = channel.points
    if x <= points[1].x then return points[1].value end
    for i=2,#points do
        local a, b = points[i-1], points[i]
        if x <= b.x then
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
    end
    return points[#points].value
end
function Editor.replace(text, visible, options)
    options = options or {}
    local source = Editor.analyze(text)
    if visible == source.plain then return text, source end
    if visible:find("[{}\r\n]") then return nil, "plain_text" end
    local target = {units=LineOps.graphemes(visible)}
    target.words = words(target.units)
    local selected = {}
    for _, name in ipairs(source.names) do
        if (colors[name] or alphas[name]) and options.gradients or numeric[name] and options.lerp then
            selected[name] = true
        end
    end
    local buckets = {}
    for _, block in ipairs(source.blocks) do
        local raw = block.raw
        if not block.drawing then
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
RheaOps.Tools.signsEditor = Editor

local function groupVisible(lines, opts)
    local order, groups = {}, {}
    local stats = {omit_vec=0, omit_cap=0}
    local capLimit = math.max(1, Core.finiteNumber(opts.cap_limit) or 150)
    lines:runCallback(function(_, line, i)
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
        group[#group+1] = {visible=visible, line=line, idx=i, isGBC=#model.names>0}
    end, true)
    return groups, order, stats
end
local function main(sub, sel)
    RheaConfig.resolve()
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
    local styles = Rhea.styleMap(sub)
    local resX, resY = LineOps.scriptResolution(sub)
    if aegisub.video_size then
        local vx, vy = aegisub.video_size()
        resX, resY = vx or resX, vy or resY
    end
    local lines = LineCollection(sub, sel)
    local groups, order, stats = groupVisible(lines, res1)
    if #order == 0 then
        showMsg(L("signs_no_editable"))
        return false
    end
    local gbcCount, totalGrouped = 0, 0
    for _, vis in ipairs(order) do
        for _, d in ipairs(groups[vis]) do
            totalGrouped = totalGrouped + 1
            if d.isGBC then gbcCount = gbcCount + 1 end
        end
    end
    local originalText = table.concat(order, "\n")
    local info = string.format(L("signs_info"), #order, totalGrouped, gbcCount)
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
                    for _, item in ipairs(groups[vis]) do
                        LineOps.checkCancelled()
                        local text, reason = Editor.replace(item.line.text, newVis,
                            {gradients=res2.do_gbc, lerp=res2.do_lerp})
                        if not text then failed = reason; break end
                        if res2.fit_width and newVis ~= "" then
                            local style = styles[item.line.style]
                            local function measure(probeText)
                                local probe = Rhea.cloneLine(item.line)
                                probe.text = probeText
                                local data = RheaFoundation.parseLine(probe)
                                local bounds = data:getLineBounds(false)
                                if bounds and bounds[1] then
                                    return {x=bounds[1].x, y=bounds[1].y, w=bounds.w, h=bounds.h,
                                        res_x=resX, res_y=resY}
                                end
                            end
                            local ok, fitted = pcall(function()
                                local key = item.line.style .. "\31" .. Editor.measurementText(item.line.text, style, styles, 1)
                                    .. "\31" .. Editor.measurementText(text, style, styles, 1)
                                local cached = fitCache[key]
                                if cached then
                                    return cached.factor == 1 and text or Editor.resizeFont(text, style, styles, cached.factor)
                                end
                                local output, report = Editor.fit(item.line.text, text, style, styles, measure)
                                if output then fitCache[key] = report end
                                return output
                            end)
                            LineOps.checkCancelled()
                            if ok and fitted then text = fitted else fitSkipped = fitSkipped+1 end
                        end
                        pending[#pending+1] = {line=item.line, text=text}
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
local function fastSignsCleanText(text)
    local cleaned = Rhea.stripTags(text):gsub("\\n", "\\N")
    cleaned = cleaned:gsub("%s*\\N%s*", "\\N"):gsub("^\\N+", ""):gsub("\\N+$", "")
    return cleaned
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
local function fastSignsMeasure(line, style, text)
    local bw, bh = RheaFoundation.lineBoundsSize(line, text, style)
    return bw or 0, bh or ((style and style.fontsize) or 0)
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
    RheaConfig.resolve()
    if not sel or #sel == 0 then showMsg(L("err_no_selection")); return end
    local cfg = fastSignsConfig()
    local meta, styles = karaskel.collect_head(subs, false)
    local vidW = fastSignsRes(meta)
    if not vidW then showMsg("Sign Builder could not determine the script or video resolution."); return end
    local clusters = {}
    local candidates = {}
    local lines = LineCollection(subs, sel, function(line)
        return Rhea.isDialogue(line) and not line.comment
    end)
    lines:runCallback(function(_, line)
        LineOps.checkCancelled()
        if line.text and line.text ~= "" and tonumber(line.end_time) and tonumber(line.start_time)
            and line.end_time > line.start_time then
            local clean = fastSignsCleanText(line.text)
            if clean ~= "" and not clean:match("^%s*$") then candidates[#candidates + 1] = {idx = line.number, line = line, clean = clean} end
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
    local outputItems = {}
    for _, cluster in ipairs(clusters) do
        local totalW = 0
        for _, item in ipairs(cluster.lines) do
            local style = styles[item.line.style] or styles.Default
            local textW, textH = fastSignsMeasure(item.line, style, item.clean)
            local boxW = math.min(textW + cfg.fastsign_margin_h * 2, vidW * (cfg.fastsign_max_width / 100))
            local boxH = textH + cfg.fastsign_margin_v * 2
            item.box_w, item.box_h = boxW, boxH
            totalW = totalW + boxW
        end
        totalW = totalW + cfg.fastsign_horz_gap * (#cluster.lines - 1)
        local currentX = (vidW / 2) - (totalW / 2)
        for _, item in ipairs(cluster.lines) do
            item.center_x = currentX + item.box_w / 2
            item.center_y = cfg.fastsign_top_offset + item.box_h / 2
            currentX = currentX + item.box_w + cfg.fastsign_horz_gap
        end
    end
    for _, cluster in ipairs(clusters) do
        for _, item in ipairs(cluster.lines) do outputItems[#outputItems + 1] = item end
    end
    local additions = {}
    for _, item in ipairs(outputItems) do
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
            shapeX, shapeY, fadeMs, fadeMs, cfg.fastsign_box_blur, Rhea.htmlToAss(cfg.fastsign_box_color), cfg.fastsign_box_alpha, boxShape)
        glow.layer = base_layer + 1
        glow.comment = false
        glow.text = string.format("{\\an5\\frz0\\pos(%.1f,%.1f)\\fad(%d,%d)\\bord%.2f\\shad0\\blur%.2f\\1c%s\\3c%s\\1a&HFF&\\3a&H%s&}%s",
            item.center_x, item.center_y, fadeMs, fadeMs, cfg.fastsign_glow_border, cfg.fastsign_glow_blur,
            Rhea.htmlToAss(cfg.fastsign_text_color), Rhea.htmlToAss(cfg.fastsign_glow_color), cfg.fastsign_glow_alpha, item.clean)
        text.layer = base_layer + 2
        text.comment = false
        text.text = string.format("{\\an5\\frz0\\pos(%.1f,%.1f)\\fad(%d,%d)\\bord0\\shad0\\blur%.2f\\1c%s\\1a&H%s&}%s",
            item.center_x, item.center_y, fadeMs, fadeMs, cfg.fastsign_text_blur, Rhea.htmlToAss(cfg.fastsign_text_color), RheaFoundation.colorAlpha(cfg.fastsign_text_color), item.clean)
        line.comment = true
        additions[line] = {box, glow, text}
    end
    local result = Rhea.Lines.atomic(subs, function() return RheaFoundation.insertCollectedLinesAfter(lines, additions) end)
    aegisub.set_undo_point("Rhea Signs - Sign Builder")
    return result
end
RheaOps.Tools.fastSigns = runFastSigns
local TagOps = RheaOps.TagOps
local tagopsDefs = {
    { key="pos",   label="pos",    names={"pos"},        remove={"pos","move"},    animatable=false },
    { key="move",  label="move",   names={"move"},       remove={"move","pos"},    animatable=false },
    { key="org",   label="org",    names={"org"},        remove={"org"},           animatable=false },
    { key="clip",  label="clip",   names={"clip"},       remove={"clip","iclip"},  animatable=true  },
    { key="iclip", label="iclip",  names={"iclip"},      remove={"iclip","clip"},  animatable=true  },
    { key="fad",   label="fad",    names={"fad"},        remove={"fad","fade"},    animatable=false },
    { key="fade",  label="fade",   names={"fade"},       remove={"fade","fad"},    animatable=false },
    { key="t",     label="t",      names={"t"},          remove={"t"},             animatable=false },
    { key="r",     label="r",      names={"r"},          remove={"r"},             animatable=false },
    { key="an",    label="an",     names={"an"},         remove={"an","a"},        animatable=false },
    { key="a",     label="a",      names={"a"},          remove={"a","an"},        animatable=false },
    { key="q",     label="q",      names={"q"},          remove={"q"},             animatable=false },
    { key="fn",    label="fn",     names={"fn"},         remove={"fn"},            animatable=false },
    { key="fs",    label="fs",     names={"fs"},         remove={"fs"},            animatable=true  },
    { key="fsp",   label="fsp",    names={"fsp"},        remove={"fsp"},           animatable=true  },
    { key="fscx",  label="fscx",   names={"fscx"},       remove={"fscx"},          animatable=true  },
    { key="fscy",  label="fscy",   names={"fscy"},       remove={"fscy"},          animatable=true  },
    { key="frz",   label="frz/fr", names={"frz","fr"},   remove={"frz","fr"},      animatable=true  },
    { key="frx",   label="frx",    names={"frx"},        remove={"frx"},           animatable=true  },
    { key="fry",   label="fry",    names={"fry"},        remove={"fry"},           animatable=true  },
    { key="fax",   label="fax",    names={"fax"},        remove={"fax"},           animatable=true  },
    { key="fay",   label="fay",    names={"fay"},        remove={"fay"},           animatable=true  },
    { key="bord",  label="bord",   names={"bord"},       remove={"bord"},          animatable=true  },
    { key="xbord", label="xbord",  names={"xbord"},      remove={"xbord"},         animatable=true  },
    { key="ybord", label="ybord",  names={"ybord"},      remove={"ybord"},         animatable=true  },
    { key="shad",  label="shad",   names={"shad"},       remove={"shad"},          animatable=true  },
    { key="xshad", label="xshad",  names={"xshad"},      remove={"xshad"},         animatable=true  },
    { key="yshad", label="yshad",  names={"yshad"},      remove={"yshad"},         animatable=true  },
    { key="blur",  label="blur",   names={"blur"},       remove={"blur"},          animatable=true  },
    { key="be",    label="be",     names={"be"},         remove={"be"},            animatable=true  },
    { key="b",     label="b",      names={"b"},          remove={"b"},             animatable=false },
    { key="i",     label="i",      names={"i"},          remove={"i"},             animatable=false },
    { key="u",     label="u",      names={"u"},          remove={"u"},             animatable=false },
    { key="s",     label="s",      names={"s"},          remove={"s"},             animatable=false },
    { key="c",     label="c/1c",   names={"c","1c"},     remove={"c","1c"},        animatable=true  },
    { key="2c",    label="2c",     names={"2c"},         remove={"2c"},            animatable=true  },
    { key="3c",    label="3c",     names={"3c"},         remove={"3c"},            animatable=true  },
    { key="4c",    label="4c",     names={"4c"},         remove={"4c"},            animatable=true  },
    { key="alpha", label="alpha",  names={"alpha"},      remove={"alpha"},         animatable=true  },
    { key="1a",    label="1a",     names={"1a"},         remove={"1a"},            animatable=true  },
    { key="2a",    label="2a",     names={"2a"},         remove={"2a"},            animatable=true  },
    { key="3a",    label="3a",     names={"3a"},         remove={"3a"},            animatable=true  },
    { key="4a",    label="4a",     names={"4a"},         remove={"4a"},            animatable=true  },
    { key="k",     label="k",      names={"k"},          remove={"k"},             animatable=false },
    { key="kf",    label="kf/K",   names={"kf","K"},     remove={"kf","K"},        animatable=false },
    { key="ko",    label="ko",     names={"ko"},         remove={"ko"},            animatable=false },
    { key="p",     label="p",      names={"p"},          remove={"p"},             animatable=false },
    { key="pbo",   label="pbo",    names={"pbo"},        remove={"pbo"},           animatable=false },
    { key="fe",    label="fe",     names={"fe"},         remove={"fe"},            animatable=false },
}
local tagopsByKey, tagopsNameToKeys = {}, {}
for _, def in ipairs(tagopsDefs) do
    tagopsByKey[def.key] = def
    for _, n in ipairs(def.names) do
        tagopsNameToKeys[n] = tagopsNameToKeys[n] or {}
        tagopsNameToKeys[n][#tagopsNameToKeys[n] + 1] = def.key
    end
end
TagOps.U.alert = showMsg
local function tagopsAppendLeadingTags(text, payload)
    text = tostring(text or "")
    payload = tostring(payload or "")
    if payload == "" then return text end
    local pos, lastClose, leadingClose = 1, nil, nil
    while text:sub(pos, pos) == "{" do
        local close = text:find("}", pos + 1, true)
        if not close then break end
        leadingClose = close
        if text:sub(pos + 1, pos + 1) ~= "*" then lastClose = close end
        pos = close + 1
    end
    if lastClose then
        return text:sub(1, lastClose - 1) .. payload .. "}" .. text:sub(lastClose + 1)
    end
    if leadingClose then
        return text:sub(1, leadingClose) .. "{" .. payload .. "}" .. text:sub(leadingClose + 1)
    end
    return "{" .. payload .. "}" .. text
end
local function tagopsRemoveNames(selected)
    return Functional.list.reduce(tagopsDefs, {}, function(names, def)
        if selected[def.key] then Functional.list.makeSet(def.remove or def.names, names) end
        return names
    end)
end
local function tagopsExtractTags(text, selected, allBlocks)
    local out, found = {}, {}
    for blockIndex, block in ipairs(RheaFoundation.iterTagBlocks(text)) do
        if allBlocks or blockIndex == 1 then
            for _, tag in ipairs(RheaFoundation.parseTagBlock(block.content)) do
                local keys = tagopsNameToKeys[tag.name]
                if keys then
                    for _, key in ipairs(keys) do
                        if selected[key] then
                            out[#out + 1] = tag.raw
                            found[key] = true
                            break
                        end
                    end
                end
            end
        end
        if not allBlocks then break end
    end
    return table.concat(out), found
end
local function tagopsHasAnySelected(selected)
    return next(selected or {}) ~= nil
end
local function tagopsMergeFound(dst, src)
    for key, value in pairs(src or {}) do
        if value then dst[key] = true end
    end
end
function TagOps.opCopy(subs, sel, opts)
    sel = RheaFoundation.selectionDialogueIndices(subs, sel)
    return Rhea.Lines.atomic(subs, function()
        if not sel or #sel < 2 then TagOps.U.alert(L("tagops_err_copy_select")); return false end
        opts = opts or {}
        local selected = opts.selected or {}
        if not tagopsHasAnySelected(selected) then TagOps.U.alert(L("tagops_err_select_tag")); return false end
        local groups = RheaFoundation.selectionCopyGroups(subs, sel)
        if #groups == 0 then TagOps.U.alert(L("tagops_err_copy_select")); return false end
        local names = tagopsRemoveNames(selected)
        local changed, found = 0, {}
        local anySourceTags = false
        for _, group in ipairs(groups) do
            if #group.targets > 0 then
                local source = subs[group.source]
                local tags, groupFound = tagopsExtractTags(source.text or "", selected, opts.all_blocks)
                if tags ~= "" then
                    anySourceTags = true
                    tagopsMergeFound(found, groupFound)
                    for _, i in ipairs(group.targets) do
                        LineOps.checkCancelled()
                        local line = subs[i]
                        local text = line.text or ""
                        if opts.replace then text = RheaFoundation.removeTags(text, names) end
                        local nextText = RheaFoundation.insertTags(text, tags, opts.append and "append" or nil)
                        if nextText ~= line.text then
                            line.text = nextText
                            subs[i] = line
                            changed = changed + 1
                        end
                    end
                end
            end
        end
        if not anySourceTags then TagOps.U.alert(L("tagops_err_source_tag")); return false end
        if changed == 0 then TagOps.U.alert(L("tagops_copy_no_change")); return false end
        aegisub.set_undo_point("TagOps - Copy")
        if opts.info then
            local copied = Functional.list.map(Functional.list.filter(tagopsDefs, function(def)
                return found[def.key]
            end), function(def) return def.label end)
            TagOps.U.alert(string.format("%s: %s\n%s: %d", L("tagops_copied"), table.concat(copied, ", "), L("tagops_targets"), changed))
        end
        return true
    end)
end
local function tagopsTagSelected(name, selected)
    local keys = tagopsNameToKeys[name]
    if not keys then return false end
    for _, key in ipairs(keys) do if selected[key] then return true end end
    return false
end
local function tagopsIsOverrideBlock(content)
    return tostring(content or ""):match("^[*>]?\\") ~= nil
end
local function tagopsKeepOnlyContent(content, selected)
    content = tostring(content or "")
    local prefix = ""
    local first = content:sub(1, 1)
    if first == "*" or first == ">" then
        prefix = first
        content = content:sub(2)
    end
    local out, pos = {}, 1
    for _, tag in ipairs(RheaFoundation.parseTagBlock(content)) do
        out[#out + 1] = content:sub(pos, tag.startPos - 1)
        if tagopsTagSelected(tag.name, selected) then
            out[#out + 1] = tag.raw
        end
        pos = tag.endPos + 1
    end
    out[#out + 1] = content:sub(pos)
    local cleaned = table.concat(out)
    if cleaned:match("^%s*$") then return "" end
    return prefix .. cleaned
end
local function tagopsKeepOnlyText(text, selected)
    text = tostring(text or "")
    local out, pos = {}, 1
    for _, block in ipairs(RheaFoundation.iterTagBlocks(text)) do
        out[#out + 1] = text:sub(pos, block.openPos - 1)
        if tagopsIsOverrideBlock(block.content) then
            local cleaned = tagopsKeepOnlyContent(block.content, selected)
            if cleaned ~= "" then out[#out + 1] = "{" .. cleaned .. "}" end
        else
            out[#out + 1] = text:sub(block.openPos, block.closePos)
        end
        pos = block.closePos + 1
    end
    out[#out + 1] = text:sub(pos)
    return (table.concat(out):gsub("{}", ""))
end
function TagOps.opKeepOnly(subs, sel, opts)
    sel = RheaFoundation.selectionDialogueIndices(subs, sel)
    return Rhea.Lines.atomic(subs, function()
        if not sel or #sel == 0 then TagOps.U.alert(L("tagops_err_adjust_select")); return false end
        opts = opts or {}
        local selected = opts.selected or {}
        if not tagopsHasAnySelected(selected) then TagOps.U.alert(L("tagops_err_select_tag")); return false end
        local changed = 0
        for _, i in ipairs(sel) do
            LineOps.checkCancelled()
            local line = subs[i]
            if Rhea.isDialogue(line) then
                local nextText = tagopsKeepOnlyText(line.text or "", selected)
                if nextText ~= line.text then
                    line.text = nextText
                    subs[i] = line
                    changed = changed + 1
                end
            end
        end
        if changed == 0 then
            TagOps.U.alert(L("tagops_keep_only_no_change"))
            return false
        end
        aegisub.set_undo_point("TagOps - Keep Only")
        if opts.info then TagOps.U.alert(string.format(L("tagops_keep_only_changed"), changed)) end
        return true
    end)
end
local tagopsAutoAdjustKeys = {
    fs=true, fsp=true, fscx=true, fscy=true,
    frz=true, frx=true, fry=true, fax=true, fay=true,
    bord=true, xbord=true, ybord=true,
    shad=true, xshad=true, yshad=true,
    blur=true, be=true, pbo=true,
}
local tagopsManualAdjustKeys = {
    pos=true, move=true, org=true, clip=true, iclip=true,
    fad=true, fade=true, t=true, an=true, a=true, q=true,
    fs=true, fsp=true, fscx=true, fscy=true,
    frz=true, frx=true, fry=true, fax=true, fay=true,
    bord=true, xbord=true, ybord=true,
    shad=true, xshad=true, yshad=true,
    blur=true, be=true, k=true, kf=true, ko=true, pbo=true,
}
local tagopsStyleAdjustOrder = {"fs", "fsp", "fscx", "fscy", "bord", "shad"}
local tagopsStyleAdjust = {
    fs   = { tag="fs",   field="fontsize", default=20 },
    fsp  = { tag="fsp",  field="spacing",  default=0  },
    fscx = { tag="fscx", field="scale_x",  default=100 },
    fscy = { tag="fscy", field="scale_y",  default=100 },
    bord = { tag="bord", field="outline",  default=0  },
    shad = { tag="shad", field="shadow",   default=0  },
}
local tagopsPerspectiveReprojectKeys = { fs=true, fsp=true, fscx=true, fscy=true }
local function tagopsAdjustKeyForName(name)
    for _, key in ipairs(tagopsNameToKeys[name] or {}) do
        if tagopsAutoAdjustKeys[key] then return key end
    end
    return nil
end
local function tagopsTransformInner(token)
    local tagStart = tostring(token or ""):find("\\", 4, true)
    if not tagStart then return nil end
    local tagEnd = token:sub(-1) == ")" and #token - 1 or #token
    return token:sub(tagStart, tagEnd)
end
local function tagopsCollectAdjustKeysFromBlock(block, selected)
    local pending, cursor = { block }, 1
    while cursor <= #pending do
        local current = pending[cursor]
        cursor = cursor + 1
        for _, tag in ipairs(RheaFoundation.parseTagBlock(current)) do
            if tag.name == "t" then
                local inner = tagopsTransformInner(tag.raw)
                if inner then pending[#pending + 1] = inner end
            else
                local key = tagopsAdjustKeyForName(tag.name)
                if key and Core.finiteNumber(tag.value) then
                    selected[key] = true
                end
            end
        end
    end
end
local function tagopsCollectAdjustKeysFromText(text, selected)
    for _, block in ipairs(RheaFoundation.iterTagBlocks(text)) do
        tagopsCollectAdjustKeysFromBlock(block.content, selected)
    end
end
local function tagopsLineStyle(line, styles)
    if not line then return nil end
    return line.styleref or line.styleRef or (styles and (styles[line.style] or styles.Default)) or nil
end
local function tagopsStyleDefaultValue(style, spec)
    if not style or not spec then return nil end
    local value = tonumber(style[spec.field])
    if value == nil then value = spec.default end
    return value
end
local function tagopsCollectStyleAdjustKeys(line, styles, selected)
    local style = tagopsLineStyle(line, styles)
    if not style then return end
    for _, key in ipairs(tagopsStyleAdjustOrder) do
        local value = tagopsStyleDefaultValue(style, tagopsStyleAdjust[key])
        if value and math.abs(value) > rheaZeroEpsilon then selected[key] = true end
    end
end
local function tagopsAutoAdjustSelected(subs, sel, styles)
    local selected = {}
    for _, i in ipairs(sel or {}) do
        local line = subs[i]
        if Rhea.isDialogue(line) then
            tagopsCollectAdjustKeysFromText(line.text or "", selected)
            tagopsCollectStyleAdjustKeys(line, styles, selected)
        end
    end
    return selected
end
local function tagopsResolveAdjustSelected(autoSelected, manualSelected)
    local selected = {}
    for key in pairs(autoSelected or {}) do selected[key] = true end
    for key, value in pairs(manualSelected or {}) do
        if value and tagopsManualAdjustKeys[key] then
            if selected[key] then
                selected[key] = nil
            else
                selected[key] = true
            end
        end
    end
    return selected
end
local function tagopsAdjustNeedsPerspectiveReproject(selected)
    for key in pairs(tagopsPerspectiveReprojectKeys) do
        if selected and selected[key] then return true end
    end
    return false
end
local function tagopsTextHasLeadingName(text, names)
    local set = {}
    for _, name in ipairs(names or {}) do set[name] = true end
    text = tostring(text or "")
    local pos = 1
    while text:sub(pos, pos) == "{" do
        local close = text:find("}", pos + 1, true)
        if not close then break end
        local content = text:sub(pos + 1, close - 1)
        if content:sub(1, 1) ~= "*" then
            for _, tag in ipairs(RheaFoundation.parseTagBlock(content)) do
                if set[tag.name] then return true end
            end
        end
        pos = close + 1
    end
    return false
end
local function tagopsAdjustNumber(raw, amount, mode)
    local n = Core.finiteNumber(raw)
    if not n then return raw end
    if mode == "Percent" then n = n * (1 + amount / 100) else n = n + amount end
    assert(Core.finiteNumber(n), L("tagops_err_numeric"))
    return Rhea.formatNum(n, 6)
end
local function tagopsAdjustToken(token, amount, mode)
    local text, edits = "{" .. token .. "}", {}
    for _, call in ipairs(LineOps.tagCalls(text)) do
        local value, finish = call.value, call.finish
        local first = call.start + #call.raw_name + 1
        local updated
        if call.name == "t" then
            local payload = value:find("\\", 1, true)
            if payload then value, finish = value:sub(1, payload - 1), first + payload - 2 end
            updated = value:gsub("[^,%s()]+", function(number) return tagopsAdjustNumber(number, amount, mode) end)
        elseif tagopsManualAdjustKeys[call.name] or tagopsAutoAdjustKeys[call.name] then
            if value:sub(1, 1) == "(" then
                local args = LineOps.splitArguments(value)
                local path = args[#args]
                if (call.name == "clip" or call.name == "iclip") and (#args == 1 or #args == 2) and AssDrawing.validatePath(path) then
                    args[#args] = AssDrawing.mapCoordinates(path, function(x, y)
                        return tonumber(tagopsAdjustNumber(x, amount, mode)), tonumber(tagopsAdjustNumber(y, amount, mode))
                    end, 6)
                else
                    for i, number in ipairs(args) do args[i] = tagopsAdjustNumber(number, amount, mode) end
                end
                updated = "(" .. table.concat(args, ",") .. ")"
            else updated = tagopsAdjustNumber(value, amount, mode) end
        end
        if updated and updated ~= value then edits[#edits + 1] = {first = first, last = finish, value = updated} end
    end
    local chunks, cursor = {}, 1
    for _, edit in ipairs(edits) do
        chunks[#chunks + 1] = text:sub(cursor, edit.first - 1)
        chunks[#chunks + 1] = edit.value
        cursor = edit.last + 1
    end
    chunks[#chunks + 1] = text:sub(cursor)
    return table.concat(chunks):sub(2, -2)
end
local function tagopsAdjustBlock(block, selected, amount, mode)
    local function frameFor(content, prefix, suffix)
        return {
            block = content,
            tags = RheaFoundation.parseTagBlock(content),
            index = 1,
            pos = 1,
            out = {},
            changed = 0,
            prefix = prefix or "",
            suffix = suffix or "",
        }
    end
    local stack = { frameFor(block) }
    while #stack > 0 do
        local frame = stack[#stack]
        local tag = frame.tags[frame.index]
        if not tag then
            frame.out[#frame.out + 1] = frame.block:sub(frame.pos)
            local adjusted = table.concat(frame.out)
            local changed = frame.changed
            table.remove(stack)
            if #stack == 0 then return adjusted, changed end
            local parent = stack[#stack]
            parent.out[#parent.out + 1] = frame.prefix .. adjusted .. frame.suffix
            parent.changed = parent.changed + changed
        else
            frame.out[#frame.out + 1] = frame.block:sub(frame.pos, tag.startPos - 1)
            frame.pos = tag.endPos + 1
            frame.index = frame.index + 1
            if tagopsTagSelected(tag.name, selected) then
                local adjusted = tagopsAdjustToken(tag.raw, amount, mode)
                frame.out[#frame.out + 1] = adjusted
                if adjusted ~= tag.raw then frame.changed = frame.changed + 1 end
            elseif tag.name == "t" then
                local tagStart = tag.raw:find("\\", 4, true)
                if not tagStart then
                    frame.out[#frame.out + 1] = tag.raw
                else
                    local tagEnd = tag.raw:sub(-1) == ")" and #tag.raw - 1 or #tag.raw
                    stack[#stack + 1] = frameFor(
                        tag.raw:sub(tagStart, tagEnd),
                        tag.raw:sub(1, tagStart - 1),
                        tag.raw:sub(tagEnd + 1)
                    )
                end
            else
                frame.out[#frame.out + 1] = tag.raw
            end
        end
    end
    return block, 0
end
local function tagopsAdjustText(text, selected, amount, mode)
    local out, pos, changed = {}, 1, 0
    for _, block in ipairs(RheaFoundation.iterTagBlocks(text)) do
        out[#out + 1] = text:sub(pos, block.openPos - 1)
        local nb, c = tagopsAdjustBlock(block.content, selected, amount, mode)
        if nb ~= "" then out[#out + 1] = "{" .. nb .. "}" end
        changed = changed + c
        pos = block.closePos + 1
    end
    out[#out + 1] = text:sub(pos)
    return table.concat(out), changed
end
local function tagopsInjectStyleAdjustments(text, selected, amount, mode, style)
    local payload = {}
    for _, key in ipairs(tagopsStyleAdjustOrder) do
        if selected[key] then
            local spec = tagopsStyleAdjust[key]
            local base = tagopsStyleDefaultValue(style, spec)
            local names = (tagopsByKey[key] and tagopsByKey[key].names) or { spec.tag }
            if base and not tagopsTextHasLeadingName(text, names) then
                local adjusted = tagopsAdjustNumber(tostring(base), amount, mode)
                local adjustedNumber = tonumber(adjusted)
                if adjustedNumber and math.abs(adjustedNumber - base) > rheaZeroEpsilon then
                    payload[#payload + 1] = "\\" .. spec.tag .. adjusted
                end
            end
        end
    end
    if #payload == 0 then return text, 0 end
    return tagopsAppendLeadingTags(text, table.concat(payload)), #payload
end
local function tagopsTransformKeyForName(name, selected)
    for _, key in ipairs(tagopsNameToKeys[name] or {}) do
        local def = tagopsByKey[key]
        if selected[key] and def and def.animatable then return key end
    end
    return nil
end
local function tagopsTransformText(text, selected, amount, style)
    local targets = {}
    for _, block in ipairs(RheaFoundation.iterTagBlocks(text)) do
        for _, tag in ipairs(RheaFoundation.parseTagBlock(block.content)) do
            if tag.name ~= "t" then
                local key = tagopsTransformKeyForName(tag.name, selected)
                if key and Core.finiteNumber(tag.value) then
                    local adjusted = tagopsAdjustToken(tag.raw, amount, "Add")
                    if adjusted ~= tag.raw then targets[key] = adjusted end
                end
            end
        end
    end
    for _, key in ipairs(tagopsStyleAdjustOrder) do
        if selected[key] and not targets[key] then
            local spec = tagopsStyleAdjust[key]
            local base = tagopsStyleDefaultValue(style, spec)
            if base then
                local adjusted = tagopsAdjustNumber(tostring(base), amount, "Add")
                if tonumber(adjusted) and math.abs(tonumber(adjusted) - base) > rheaZeroEpsilon then
                    targets[key] = "\\" .. spec.tag .. adjusted
                end
            end
        end
    end
    local payload = {}
    for _, def in ipairs(tagopsDefs) do
        if targets[def.key] then payload[#payload + 1] = targets[def.key] end
    end
    if #payload == 0 then return text, 0 end
    return tagopsAppendLeadingTags(text, "\\t(" .. table.concat(payload) .. ")"), #payload
end
function TagOps.opAdjust(subs, sel, opts)
    sel = RheaFoundation.selectionDialogueIndices(subs, sel)
    return Rhea.Lines.atomic(subs, function()
        if not sel or #sel == 0 then TagOps.U.alert(L("tagops_err_adjust_select")); return false end
        opts = opts or {}
        local amount = Core.finiteNumber(opts.amount)
        if not amount then TagOps.U.alert(L("tagops_err_numeric")); return false end
        local styles = Rhea.styleMap(subs)
        local selected = tagopsResolveAdjustSelected(tagopsAutoAdjustSelected(subs, sel, styles), opts.selected)
        if not tagopsHasAnySelected(selected) then TagOps.U.alert(L("tagops_err_no_adjust_tags")); return false end
        local transformMode = opts.mode == "Transform"
        local perspectiveAware = not transformMode and tagopsAdjustNeedsPerspectiveReproject(selected)
        local perspectiveMeta, perspectiveStyles, perspectiveContextLoaded
        local function getPerspectiveContext()
            if not perspectiveContextLoaded then
                if RheaOps.Perspective.context then
                    perspectiveMeta, perspectiveStyles = RheaOps.Perspective.context(subs)
                end
                perspectiveMeta = perspectiveMeta or {}
                perspectiveStyles = perspectiveStyles or styles
                perspectiveContextLoaded = true
            end
            return perspectiveMeta, perspectiveStyles
        end
        local linesChanged, tagsChanged = 0, 0
        for _, i in ipairs(sel) do
            LineOps.checkCancelled()
            local line = subs[i]
            local style = tagopsLineStyle(line, styles)
            local perspectiveQuad, perspectiveStyle, perspectiveMetaForLine, perspectiveStylesForLine
            if perspectiveAware
                and RheaOps.Perspective.isPerspectiveLine
                and RheaOps.Perspective.isPerspectiveLine(line) then
                perspectiveMetaForLine, perspectiveStylesForLine = getPerspectiveContext()
                perspectiveStyle = tagopsLineStyle(line, perspectiveStylesForLine) or style
                if perspectiveStyle and RheaOps.Perspective.captureQuad then
                    perspectiveQuad = RheaOps.Perspective.captureQuad(line, perspectiveStyle, perspectiveMetaForLine, perspectiveStylesForLine)
                end
            end
            local nt, c
            if transformMode then
                nt, c = tagopsTransformText(line.text or "", selected, amount, style)
            else
                nt, c = tagopsAdjustText(line.text or "", selected, amount, opts.mode)
                local injected, injectedCount = tagopsInjectStyleAdjustments(nt, selected, amount, opts.mode, style)
                nt, c = injected, c + injectedCount
            end
            if c > 0 and nt ~= line.text then
                line.text = nt
                if perspectiveQuad and RheaOps.Perspective.reprojectLineToQuad then
                    if RheaOps.Perspective.reprojectLineToQuad(line, perspectiveStyle,
                        perspectiveMetaForLine, perspectiveStylesForLine, perspectiveQuad, selected) then
                        c = c + 1
                    end
                end
                subs[i] = line
                linesChanged = linesChanged + 1
                tagsChanged = tagsChanged + c
            end
        end
        if linesChanged == 0 then TagOps.U.alert(L("tagops_adjust_no_change")); return false end
        aegisub.set_undo_point("TagOps - Resize/Transform")
        if opts.info then
            TagOps.U.alert(string.format("%s: %d\n%s: %d", L("tagops_lines_changed"), linesChanged, L("tagops_tags_changed"), tagsChanged))
        end
        return true
    end)
end
local function tagopsCoord(value)
    return Rhea.formatNum(value, 2)
end
local function tagopsFirstPos(text)
    return AssContext.explicitPosition(text)
end
local function tagopsFirstOrg(text)
    local call = AssContext.firstTag(text, "org")
    if not call then return nil end
    local args = LineOps.splitArguments(call.value)
    if #args ~= 2 then return nil end
    return Core.finiteNumber(args[1]), Core.finiteNumber(args[2])
end
local function tagopsPosAlignDelta(sourceLine, referenceLine, moveGeometry, context)
    if not (Rhea.isDialogue(sourceLine) and Rhea.isDialogue(referenceLine)) then
        return nil, nil, L("tagops_err_align_select")
    end
    local sourceX, sourceY = tagopsFirstPos(sourceLine.text)
    if not sourceX then sourceX, sourceY = AssContext.position(sourceLine, context) end
    if not sourceX then return nil, nil, L("tagops_err_source_pos") end
    local referenceX, referenceY = tagopsFirstPos(referenceLine.text)
    if not referenceX then referenceX, referenceY = AssContext.position(referenceLine, context) end
    if not referenceX then return nil, nil, L("tagops_err_reference_pos") end
    local dx, dy = sourceX - referenceX, sourceY - referenceY
    if dx == 0 and dy == 0 and moveGeometry then
        local sourceOrgX, sourceOrgY = tagopsFirstOrg(sourceLine.text)
        local referenceOrgX, referenceOrgY = tagopsFirstOrg(referenceLine.text)
        if sourceOrgX and referenceOrgX then
            dx, dy = sourceOrgX - referenceOrgX, sourceOrgY - referenceOrgY
        end
    end
    if dx == 0 and dy == 0 then return nil, nil, L("tagops_align_no_delta") end
    return dx, dy, nil
end
local function tagopsShiftAlignText(text, dx, dy, moveGeometry)
    local wanted = moveGeometry and {"pos", "move", "org", "clip", "iclip"} or {"pos", "move"}
    return LineOps.mapTagCalls(text, wanted, function(call)
        local clip = call.name == "clip" or call.name == "iclip"
        if not call.top_level and not clip then return nil end
        local args = LineOps.splitArguments(call.value)
        local scale, path = 1, nil
        if clip and #args == 1 then path = args[1]
        elseif clip and #args == 2 then scale, path = Core.finiteNumber(args[1]), args[2] end
        if path then
            if not scale or scale < 1 or scale ~= math.floor(scale) then return nil end
            local factor = Core.finiteNumber(2 ^ (scale - 1))
            if not factor or not AssDrawing.validatePath(path) then return nil end
            local shifted = AssDrawing.mapCoordinates(path, function(x, y) return x + dx * factor, y + dy * factor end, 2)
            return "\\" .. call.raw_name .. "(" .. (#args == 2 and args[1] .. "," or "") .. shifted .. ")"
        end
        local pairs = (clip or call.name == "move") and 2 or 1
        if #args ~= pairs * 2 and not (call.name == "move" and #args == 6) then return nil end
        for _, value in ipairs(args) do if not Core.finiteNumber(value) then return nil end end
        for i = 1, pairs * 2, 2 do
            args[i], args[i + 1] = tagopsCoord(tonumber(args[i]) + dx), tagopsCoord(tonumber(args[i + 1]) + dy)
        end
        return "\\" .. call.raw_name .. "(" .. table.concat(args, ",") .. ")"
    end, {top_level_only = false})
end
function TagOps.opPosAlign(subs, sel, opts)
    return Rhea.Lines.atomic(subs, function()
        local indices = RheaFoundation.selectionDialogueIndices(subs, sel)
        if #indices < 2 then TagOps.U.alert(L("tagops_err_align_select")); return false end
        local moveGeometry = opts and opts.align_org == "Move org"
        local sourceIndex, referenceIndex = indices[1], indices[2]
        local context = AssContext.fromSubtitles(subs)
        local dx, dy, err = tagopsPosAlignDelta(subs[sourceIndex], subs[referenceIndex], moveGeometry, context)
        if err then TagOps.U.alert(err); return false end
        local changed = 0
        for _, i in ipairs(indices) do
            LineOps.checkCancelled()
            if i ~= sourceIndex then
                local line = subs[i]
                local text = line.text or ""
                if not tagopsFirstPos(text) then
                    local px, py = AssContext.position(line, context)
                    if px and py then text = LineOps.prependTag(text, string.format("\\pos(%s,%s)", Rhea.formatNum(px), Rhea.formatNum(py))) end
                end
                local nextText = tagopsShiftAlignText(text, dx, dy, moveGeometry)
                if nextText ~= line.text then
                    line.text = nextText
                    subs[i] = line
                    changed = changed + 1
                end
            end
        end
        if changed == 0 then TagOps.U.alert(L("tagops_align_no_delta")); return false end
        aegisub.set_undo_point("TagOps - Pos Align")
        if opts and opts.info then TagOps.U.alert(string.format(L("tagops_align_done"), changed)) end
        return changed > 0
    end)
end
TagOps.defs = tagopsDefs
TagOps.actions = {"Resize / transform", "Pos Align"}
local function tagopsNormalizeAction(action)
    action = tostring(action or "")
    if action == "Adjust tags" or action == "Copy tags" or action == "Copy Tags" then return "Resize / transform" end
    if action == "" then return "" end
    return RheaFoundation.choose(action, TagOps.actions, "Resize / transform")
end
local helpTexts = {
en = [[
RHEA SIGNS - USER GUIDE
Main panel:
Mask and Perspective are on the top row; Shapes and Sign are below them.
Each module has an Action field. Leave Action empty to skip that module.
Mask:
Apply Mask, Create Layer, Replace Mask, Save Shape, and Delete Shape.
The built-in square, rounded, circle, and triangle masks are centered around
their own origin, so they behave predictably with the line position.
Perspective:
Copies, remaps, scales quads, bakes, restores, or reprojects perspective tags.
Rotate current plane applies Map to each selected line. BCDA turns clockwise,
CDAB turns halfway and DABC turns counterclockwise. Moving lines retain their motion.
Map controls corner order. Org controls the destination origin. X, Y, and Quad
drive the scale operations.
Sign:
Typewriter reveals characters. Vertical Drop distributes text vertically; Y
spacing adjusts the distance between generated elements and accepts negatives.
Circle Text creates character lines on a circle. Curve Text places character
lines along a vector clip.
Shapes:
Unify Drawing Pivots gives selected ASS drawings one shared pivot without moving
their rendered geometry. Place on Perimeter repeats multilayer units along all
visible exterior contours, with an optional mode for real nonzero-winding holes.
Shape Color Optimizer merges nearby colors or reduces reliable gradients. Its
mode, intensity, OKLab threshold, band limit, and summary option are editable in
the main panel and saved in Config.
Auxiliary buttons:
Signs Editor edits repeated sign text in bulk. Sign Builder creates box, glow, and
front text layers. Tag Editor handles tag copy, keep-only, numeric recalculation,
untimed transforms, and position alignment. Config stores language, mask color,
FastSigns settings, and the Shapes controls.
Toolbox:
Remove redundant zero tags cleans only selected lines, respecting styles, resets
and earlier overrides. Animated targets and positioning tags are retained.
Font Manager replaces fonts in styles and optional \fn tags,
batch-edits style fields and colors, clones styles, and
refreshes the detected font and style lists. In Frame Fades, In sets fade-in from
the current video frame, Out sets fade-out, and Clean removes internal fade edges at
exact shared timing boundaries between selected groups. Fade-in and fade-out
preserve the other duration and unrelated tags.
Text Shuffler redistributes text among selected dialogue rows without moving
their timing or metadata. Leave the dropdown empty to skip it.

Split at Visual Changes (Toolbox): splits one line at visual changes inside a rectangular
video region. Uses the native video frames; a static rectangular clip can guide
the region. Review detected runs before generating. Keep animation retimes tags;
Freeze samples the first frame of each run. Karaoke and unsupported temporal
effects are rejected before writing. The original may be kept commented.
Simplify Drawing (Shapes): removes redundant line points and converts nearly
straight cubic Beziers to lines. Maximum deviation defaults to 0.05 drawing
units at p1 (before scale/perspective); zero only removes collinear geometry.
Controls and original points bound the error within each pass. Extrema, corners,
backtracking, separate contours and detailed curves are retained. Splines stay
unchanged. Operates on selected drawing sections, preserving text and tags.
]],
es = [[
RHEA SIGNS - GUIA DE USO
Panel principal:
Mask y Perspective estan arriba; Shapes y Sign estan debajo. Cada modulo tiene
un campo Accion. Deja Accion vacia para omitir ese modulo.
Mask:
Apply Mask, Create Layer, Replace Mask, Save Shape y Delete Shape.
Las mascaras internas square, rounded, circle y triangle estan centradas sobre
su propio origen para comportarse de forma predecible con la posicion de linea.
Perspective:
Copia, remapea, escala quads, guarda, restaura o reproyecta tags de perspectiva.
Rotar plano actual aplica Mapa a cada línea seleccionada. BCDA gira a la derecha,
CDAB da media vuelta y DABC gira a la izquierda. Las líneas con \move conservan el movimiento.
Map controla el orden de esquinas. Org controla el origen destino. X, Y y Quad
controlan las operaciones de escala.
Sign:
Typewriter revela caracteres. Vertical Drop distribuye texto en vertical;
Espacio Y ajusta la distancia entre elementos y acepta valores negativos.
Circle Text genera lineas por caracter en circulo. Curve Text coloca lineas por
caracter sobre un clip vectorial.
Shapes:
Unificar posiciones da a los dibujos ASS seleccionados un pivote compartido sin
mover su geometria renderizada. Pegar al perimetro repite unidades multicapa por
todos los contornos exteriores visibles, con un modo opcional para huecos reales
segun nonzero winding. Optimizar color de shapes fusiona colores cercanos o
reduce gradientes fiables. Modo, intensidad, umbral OKLab, limite de bandas y
resumen se editan en el panel principal y se guardan en Config.
Botones auxiliares:
Editor de carteles edita texto repetido en lote. Sign Builder crea capas de caja,
glow y texto frontal. Tag Editor maneja copiar tags, Keep Only, recalculo numerico,
transformaciones sin tiempos y alineacion de posicion. Config guarda idioma,
color de mascara, ajustes de FastSigns y controles de Shapes.
Herramientas:
Eliminar tags cero redundantes limpia solo las líneas seleccionadas, respetando
estilos, resets y tags previos. Conserva los destinos de animación y la posición.
El gestor de fuentes y estilos cambia fuentes en estilos y tags \fn opcionales,
edita campos y colores en lote, clona
estilos y actualiza las listas detectadas. En Frame Fades, Entrada fija la entrada
desde el frame actual, Salida fija la salida y Limpiar elimina los bordes internos del
limite temporal exacto entre grupos seleccionados. La entrada y la salida no
alteran la otra duracion ni los demas tags. Mezclar
texto de lineas redistribuye el texto sin mover tiempos ni metadatos. Deja el
dropdown vacio para omitirlo.

Split at Visual Changes (Herramientas): divide una línea por cambios visuales dentro de
una región rectangular del vídeo. Usa frames nativos; un clip rectangular fijo
puede servir de guía. Revisa los tramos antes de generar. Conservar animación
reajusta los tags; Congelar evalúa el primer frame de cada tramo. Rechaza karaoke
y efectos temporales no compatibles antes de escribir. Puede guardar la original
comentada.
Simplify Drawing (Shapes): elimina puntos redundantes y convierte Bézier cúbicas
casi rectas en rectas. La desviación máxima predeterminada es 0.05 unidades de
dibujo en p1, antes de escala/perspectiva; cero solo elimina geometría colineal.
Comprueba los puntos y controles originales para limitar el error en cada pasada.
Conserva extremos, esquinas, retrocesos, contornos y curvas con detalle. No cambia
splines. Actúa en los dibujos seleccionados y conserva el texto y los tags.
]],
pt = [[
RHEA SIGNS - GUIA DE USO
Painel principal:
Mask e Perspective ficam acima; Formas e Sign ficam abaixo. Cada modulo tem um
campo Acao. Deixe Acao vazio para ignorar esse modulo.
Mask:
Apply Mask, Create Layer, Replace Mask, Save Shape e Delete Shape.
As mascaras internas square, rounded, circle e triangle ficam centradas no
proprio origem para agir de forma previsivel com a posicao da linha.
Perspective:
Copia, remapeia, escala quads, grava, restaura ou reprojeta tags de perspectiva.
Girar plano atual aplica o mapa a cada linha selecionada. BCDA gira para a direita,
CDAB dá meia-volta e DABC gira para a esquerda. Linhas com \move mantêm o movimento.
Map controla a ordem dos cantos. Org controla a origem de destino. X, Y e Quad
controlam as operacoes de escala.
Sign:
Typewriter revela caracteres. Vertical Drop distribui texto na vertical; Espaço
Y ajusta a distância entre elementos e aceita valores negativos.
Circle Text gera linhas por caractere em circulo. Curve Text coloca linhas por
caractere sobre um clip vetorial.
Formas:
Unificar posicoes fornece aos desenhos ASS selecionados um pivo compartilhado
sem mover a geometria renderizada. Colocar no perimetro repete unidades em
camadas por todos os contornos exteriores visiveis, com um modo opcional para
furos reais segundo nonzero winding. Otimizar cores combina cores proximas ou
reduz gradientes confiaveis. Modo, intensidade, limiar OKLab, limite de faixas e
resumo sao editados no painel principal e salvos em Config.
Botoes auxiliares:
Editor de placas edita texto repetido em lote. FastSigns cria camadas de caixa,
glow e texto frontal. Tag Editor cuida de copiar tags, Keep Only, recalculo numerico,
transformacoes sem tempos e alinhamento de posicao. Config guarda idioma, cor da
mascara, ajustes de FastSigns e controles de Formas.
Ferramentas:
Remover tags zero redundantes limpa apenas as linhas selecionadas, respeitando
estilos, resets e tags anteriores. Preserva destinos de animação e posições.
O gerenciador de fontes e estilos troca fontes em estilos e etiquetas \fn
opcionais, edita campos e cores em lote, clona estilos
e atualiza as listas detectadas. Em Frame Fades, Entrada define a entrada desde o
frame atual, Saida define a saida e Limpar remove as bordas internas no limite de tempo
exato entre grupos selecionados. A entrada e a saida nao alteram a outra duracao
nem as demais tags. Embaralhar texto das
linhas redistribui o texto sem mover tempos nem metadados. Deixe o dropdown vazio
para ignora-lo.

Split at Visual Changes (Ferramentas): divide uma linha nas mudanças visuais de uma região
retangular do vídeo. Usa frames nativos e aceita um clip retangular fixo como
guia. Revise os trechos antes de gerar. Preservar animação reajusta tags;
Congelar avalia o primeiro frame de cada trecho. Karaoke e efeitos temporais
incompatíveis são rejeitados antes de gravar. Pode guardar a original comentada.
Simplify Drawing (Formas): remove pontos redundantes e converte Béziers cúbicas
quase retas em retas. O desvio padrão é 0.05 unidades de desenho em p1, antes de
escala/perspectiva; zero remove apenas geometria colinear. Os pontos e controles
originais limitam o erro por passagem. Preserva extremos, cantos, retrocessos,
contornos e curvas detalhadas. Splines ficam intactas. Preserva texto e tags.
]],
}
local function helpText()
    return helpTexts[currentLang] or helpTexts.en
end
local choiceKeys = {
    ["en"] = "lang_en", ["es"] = "lang_es", ["pt"] = "lang_pt",
    ["Apply Mask"] = "op_apply_mask", ["Create Layer"] = "op_create_layer",
    ["Replace Mask"] = "op_replace_mask", ["Save Shape"] = "op_save_shape", ["Delete Shape"] = "op_delete_shape",
    ["Typewriter"] = "op_typewriter", ["Vertical Drop"] = "op_vertical_drop", ["Circle Text"] = "op_circle_text", ["Curve Text"] = "op_curve_text",
    ["Frame"] = "choice_frame", ["Duration"] = "choice_duration", ["Normal"] = "choice_normal",
    ["Invertido"] = "choice_inverted", ["Vertical"] = "choice_vertical", ["from clip"] = "choice_from_clip",
    ["Copy Exact (same plane)"] = "pk_copy_exact", ["Copy Static Plane (keep \\pos)"] = "pk_copy_static", ["Copy Move Plane (whole plane)"] = "pk_copy_move_plane",
    ["Copy w/ corner swap"] = "pk_copy_swap", ["Copy Translate (keep \\pos)"] = "pk_copy_translate", ["Copy Transport (\\org -> \\pos)"] = "pk_copy_transport",
    ["Rotate current plane"] = "pk_rotate", ["Mass FSC (lock quad)"] = "pk_mass_fsc", ["Scale Quad (3D Box)"] = "pk_scale_quad",
    ["Bake Extradata"] = "pk_bake_extra", ["Restore Extradata"] = "pk_restore_extra",
    ["Identity reproject"] = "pk_identity", ["ABCD (exact copy)"] = "map_abcd", ["BADC (h-mirror)"] = "map_badc",
    ["DCBA (v-mirror)"] = "map_dcba", ["CDAB (rot 180)"] = "map_cdab", ["BCDA (rot 90 CW)"] = "map_bcda",
    ["DABC (rot 90 CCW)"] = "map_dabc", ["ABDC (swap CD)"] = "map_abdc", ["BACD (swap AB)"] = "map_bacd",
    ["AB src + CD dst"] = "map_ab_cd", ["CD src + AB dst"] = "map_cd_ab", ["AC src + BD dst"] = "map_ac_bd",
    ["BD src + AC dst"] = "map_bd_ac", ["1 keep dst org"] = "org_keep", ["2 quad center"] = "org_center", ["3 minimize fax"] = "org_min_fax",
    ["Resize / transform"] = "tagops_adjust", ["Adjust tags"] = "tagops_adjust",
    ["Pos Align"] = "tagops_pos_align",
    ["Add"] = "tagops_add", ["Percent"] = "tagops_percent", ["Transform"] = "tagops_transform",
    ["Keep org"] = "tagops_keep_org", ["Move org"] = "tagops_move_org",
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
    ["Font Manager"] = "tool_font_manager",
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
            local shown = string.format("%d. %s", n, choiceLabel(raw))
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
        FontStyles = "Font Manager",
        Fades = "Frame Fades",
        Shuffle = "Text Shuffler",
    },
    Shapes = {
        Unify = "Unify Drawing Pivots",
        Perimeter = "Place on Perimeter",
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
    local tokens = ShapeCore.tokenizePath(path)
    if not tokens then return path, 0 end
    local rawTokens = {}
    for token in path:gmatch("%S+") do rawTokens[#rawTokens+1] = token end
    local segments, current, command, index = {}, nil, nil, 1
    local minX, maxX, minY, maxY
    local function remember(point)
        if not minX or point.x < minX.x then minX = point end
        if not maxX or point.x > maxX.x then maxX = point end
        if not minY or point.y < minY.y then minY = point end
        if not maxY or point.y > maxY.y then maxY = point end
    end
    while index <= #tokens do
        if tokens[index].kind == "command" then command = tokens[index].value; index = index + 1 end
        if command == "s" or command == "p" or command == "c" then return path, 0 end
        local segment = {command=command, first=current, points={}}
        local count = command == "b" and 3 or 1
        for _ = 1, count do
            local point = {x=tokens[index].value, y=tokens[index+1].value, rawX=rawTokens[index], rawY=rawTokens[index+1]}
            segment.points[#segment.points+1] = point
            remember(point)
            index = index + 2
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
    for _, index in ipairs(RheaFoundation.selectionDialogueIndices(subs, sel)) do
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
local hasPlainTag = ShapeCore.hasPlainTag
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
local mapPath
mapPath = function(path, mapX, mapY)
  local tokens, err = tokenizePath(path)
  if not (tokens) then
    return nil, err
  end
  if not (validatePathTokens(tokens)) then
    return nil, tr("sh_err_coordinates", "The drawing has an invalid coordinate count.")
  end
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
local shiftPath
shiftPath = function(path, dx, dy)
  return mapPath(path, (function(value)
    return value + dx
  end), (function(value)
    return value + dy
  end))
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
  return mapPath(prepared.drawing, mapX, mapY)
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
  local _list_0 = {
    "move",
    "org",
    "clip",
    "iclip",
    "t",
    "fr",
    "fax",
    "fay",
    "r"
  }
  for _index_0 = 1, #_list_0 do
    local tag = _list_0[_index_0]
    if hasPlainTag(prefix, tag) then
      return nil, tr("sh_unify_err_tag", "\\%s is not supported because the compensation would not have one static pivot.", tag)
    end
  end
  local position, posErr = parsePosition(prefix)
  if not (position) then
    return nil, posErr
  end
  local drawingScale = lastNumericTag(prefix, "p")
  if not (drawingScale and drawingScale == math.floor(drawingScale) and drawingScale >= 1 and drawingScale <= 10) then
    return nil, tr("sh_err_drawing_scale", "Drawing mode must be \\p1 or higher.")
  end
  local styleAngle = finite(style.angle) or 0
  if math.abs(styleAngle) >= EPSILON then
    return nil, tr("sh_unify_err_style_rotation", "The style has rotation; use an unrotated drawing first.")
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
local styleMap = ShapeCore.styleMaps
local selectionIndices = ShapeCore.selectionIndices
local unifySelection
unifySelection = function(subs, sel, activeLine)
  local indices = selectionIndices(subs, sel)
  if #indices < 2 then
    return nil, tr("sh_unify_err_selection", "Select at least two drawing lines.")
  end
  local styles, stylesFolded = styleMap(subs)
  local prepared = { }
  for _index_0 = 1, #indices do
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
  shiftPath = shiftPath,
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
local hasPlainTag = ShapeCore.hasPlainTag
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
transformSegment = function(segment, transform)
  local map
  map = function(p)
    return point(transform.ox + p.x * transform.sx, transform.oy + p.y * transform.sy)
  end
  if segment.kind == "line" then
    return lineSegment(map(segment.p0), map(segment.p1))
  else
    return cubicSegment(map(segment.p0), map(segment.p1), map(segment.p2), map(segment.p3))
  end
end
local transformContours
transformContours = function(contours, transform)
  local output = { }
  for _index_0 = 1, #contours do
    local contour = contours[_index_0]
    local mapped = {
      start = point(transform.ox + contour.start.x * transform.sx, transform.oy + contour.start.y * transform.sy),
      closed = contour.closed,
      segments = { }
    }
    local _list_0 = contour.segments
    for _index_1 = 1, #_list_0 do
      local segment = _list_0[_index_1]
      mapped.segments[#mapped.segments + 1] = transformSegment(segment, transform)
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
  local _list_0 = {
    "move",
    "org",
    "clip",
    "iclip",
    "t",
    "fr",
    "fax",
    "fay",
    "r",
    "pbo"
  }
  for _index_0 = 1, #_list_0 do
    local tag = _list_0[_index_0]
    if hasPlainTag(prefix, tag) then
      return nil, tr("sh_perimeter_err_tag", "\\%s is not supported in input geometry.", tag)
    end
  end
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
  if math.abs(finite(style.angle) or 0) >= EPSILON then
    return nil, tr("sh_perimeter_err_style_rotation", "The style has rotation; use unrotated geometry.")
  end
  local alignment = lastNumericTag(prefix, "an") or finite(style.align)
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
  local transform = {
    sx = sx,
    sy = sy,
    ox = position.x - rawBounds.width * sx * ax,
    oy = position.y - rawBounds.height * sy * ay
  }
  local screenContours = transformContours(contours, transform)
  local screenBounds = pathBounds(screenContours)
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
    local candidate = arcs[_index_0]
    local containers, outsideWinding = 0, 0
    for _index_1 = 1, #arcs do
      local container = arcs[_index_1]
      if container ~= candidate and arcContains(container, candidate) then
        containers = containers + 1
        outsideWinding = outsideWinding + (function()
          if container.area > 0 then
            return 1
          else
            return -1
          end
        end)()
      end
    end
    local ownWinding
    if candidate.area > 0 then
      ownWinding = 1
    else
      ownWinding = -1
    end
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
  if target < 0 then
    target = target + length
  end
  local _list_0 = arc.boundaries
  for _index_0 = 1, #_list_0 do
    local boundary = _list_0[_index_0]
    local delta = math.abs(target - boundary.distance)
    delta = math.min(delta, length - delta)
    if delta <= cornerEpsilon then
      return {
        point = boundary.point,
        tangent = cornerTangent(boundary.incoming, boundary.outgoing),
        distance = target,
        corner = true
      }
    end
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
local styleMap = ShapeCore.styleMaps
local selectionIndices = ShapeCore.selectionIndices
local prepareLine
prepareLine = function(line, index, styles, folded)
  local style_name = tostring(line.style or "")
  local style = ShapeCore.styleFor(styles, folded, style_name)
  if not (style) then
    return nil, tr("sh_err_style", "Line %d: style '%s' was not found.", index, style_name)
  end
  local shape, err = prepareShape(line.text, style)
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
  local styles, folded = styleMap(subs)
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
    local index = indices[offset]
    local item, itemErr = prepareLine(subs[index], index, styles, folded)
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
local copyPattern
copyPattern = function(source)
  local _accum_0 = { }
  local _len_0 = 1
  for _index_0 = 1, #source do
    local value = source[_index_0]
    _accum_0[_len_0] = value
    _len_0 = _len_0 + 1
  end
  return _accum_0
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
  local items, patterns, seen = { }, { }, { }
  local addPattern
  addPattern = function(pattern)
    local key = table.concat(pattern, ",")
    if seen[key] then
      return
    end
    seen[key] = true
    local label = patternLabel(pattern)
    items[#items + 1] = label
    patterns[label] = copyPattern(pattern)
  end
  for shift = 0, count - 1 do
    local pattern = { }
    for offset = 0, count - 1 do
      pattern[#pattern + 1] = ((shift + offset) % count) + 1
    end
    addPattern(pattern)
  end
  for shift = 0, count - 1 do
    local pattern = { }
    for offset = 0, count - 1 do
      pattern[#pattern + 1] = ((shift - offset) % count) + 1
    end
    addPattern(pattern)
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
        showMsg(tr("sh_perimeter_err_period_length", "The period length is invalid."))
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
    pattern = copyPattern(pattern),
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
  local lines = { }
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
      local line = copyLine(item.line)
      line.text = text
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
return {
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
local function translated(context, key, fallback)
    if context and type(context.translate) == "function" then
        local value = context.translate(key)
        if value and value ~= key then return value end
    end
    return fallback
end
local function optimize(subs, sel, options, context)
    ShapeOptimizer.setLanguage(context and context.language or "en")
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
local fontLanguages = {
    en = {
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
        edit_title = "Edit %d style(s)",
        edit_hint = "Only marked fields are applied.",
        choose_edit = "Styles to edit",
        choose_colors = "Styles whose colors will change",
        colors_title = "Change colors in %d style(s)",
        alpha_hint = "The picker includes the alpha channel.",
        copy_suffix = " - copy",
        clone_title = "Clone style",
        origin = "Source",
        name = "Name",
        mode = "Mode",
        font_summary = "%d style(s) · %d \\fn tag(s)",
        header = "%s · %d styles · %d fonts",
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
    },
    es = {
        title = "Gestor de fuentes y estilos",
        button_swap = "Cambiar",
        button_refresh = "Actualizar",
        button_edit = "Editar",
        button_colors = "Colores",
        button_clone = "Clonar",
        button_close = "Cerrar",
        button_next = "Siguiente",
        button_all = "Todos",
        button_apply = "Aplicar",
        button_cancel = "Cancelar",
        button_ok = "Aceptar",
        no_change = "No cambiar",
        bool_on = "Activar",
        bool_off = "Desactivar",
        clone_exact = "Copia exacta",
        clone_colors = "Cambiar sólo colores",
        err_source_font = "Selecciona una fuente de origen.",
        err_target_font = "Escribe la fuente de destino.",
        err_unknown_styles = "Estos estilos no existen:\n\n%s",
        err_select_style = "Selecciona al menos un estilo.",
        err_no_styles = "El archivo no contiene estilos ASS.",
        err_empty_font = "La fuente no puede quedar vacía.",
        err_invalid_number = "Valor numérico no válido: %s.",
        err_select_field = "Marca al menos un campo para aplicar.",
        err_select_color = "Marca al menos un color para aplicar.",
        err_clone_source = "El estilo de origen ya no existe.",
        err_clone_name = "Escribe un nombre para el clon.",
        err_clone_chars = "El nombre del estilo no puede contener comas ni saltos de línea.",
        err_clone_exists = "Ya existe un estilo con ese nombre.",
        err_base_style = "Selecciona un estilo base válido.",
        one_style_per_line = "Un estilo por línea. Borra los que no quieras modificar.",
        mixed = "mixto",
        field_font = "Fuente",
        field_size = "Tamaño",
        field_scale_x = "Escala X",
        field_scale_y = "Escala Y",
        field_spacing = "Espaciado",
        field_angle = "Ángulo",
        field_outline = "Contorno",
        field_shadow = "Sombra",
        field_margin_l = "Margen izquierdo",
        field_margin_r = "Margen derecho",
        field_margin_v = "Margen vertical",
        field_encoding = "Codificación",
        field_bold = "Negrita",
        field_italic = "Cursiva",
        field_underline = "Subrayado",
        field_strikeout = "Tachado",
        field_primary = "Primario",
        field_secondary = "Secundario",
        field_border = "Borde",
        field_alignment = "Alineación",
        apply = "Aplicar",
        border_outline = "1 - Contorno",
        border_opaque = "3 - Caja opaca",
        edit_title = "Editar %d estilo(s)",
        edit_hint = "Sólo se aplican los campos marcados.",
        choose_edit = "Estilos para editar",
        choose_colors = "Estilos cuyos colores cambiarán",
        colors_title = "Cambiar colores en %d estilo(s)",
        alpha_hint = "El selector incluye el canal alfa.",
        copy_suffix = " - copia",
        clone_title = "Clonar estilo",
        origin = "Origen",
        name = "Nombre",
        mode = "Modo",
        font_summary = "%d estilo(s) · %d etiqueta(s) \\fn",
        header = "%s · %d estilos · %d fuentes",
        detected_font = "Fuente detectada",
        new_font = "Nueva fuente",
        exact_font_hint = "Escribe el nombre exacto de la fuente.",
        replace_inline = "También reemplazar etiquetas \\fn en diálogos",
        using_styles = "Estilos que usan la fuente seleccionada",
        base_style = "Estilo base para clonar",
        no_matches = "No había coincidencias que cambiar.",
        swap_done = "Fuente actualizada.\n\nEstilos: %d\nEtiquetas \\fn: %d en %d línea(s)",
        edit_done = "%d estilo(s) actualizado(s).\n%d valor(es) cambiado(s).",
        colors_done = "%d estilo(s) actualizado(s).\n%d color(es) cambiado(s).",
        clone_created = "Estilo creado: %s",
        undo_swap = "Gestor de fuentes y estilos: cambiar fuente",
        undo_edit = "Gestor de fuentes y estilos: editar estilos",
        undo_colors = "Gestor de fuentes y estilos: cambiar colores",
        undo_clone = "Gestor de fuentes y estilos: clonar estilo",
    },
    pt = {
        title = "Gerenciador de fontes e estilos",
        button_swap = "Trocar",
        button_refresh = "Atualizar",
        button_edit = "Editar",
        button_colors = "Cores",
        button_clone = "Clonar",
        button_close = "Fechar",
        button_next = "Avançar",
        button_all = "Todos",
        button_apply = "Aplicar",
        button_cancel = "Cancelar",
        button_ok = "OK",
        no_change = "Não alterar",
        bool_on = "Ativar",
        bool_off = "Desativar",
        clone_exact = "Cópia exata",
        clone_colors = "Alterar somente as cores",
        err_source_font = "Selecione uma fonte de origem.",
        err_target_font = "Digite a fonte de destino.",
        err_unknown_styles = "Estes estilos não existem:\n\n%s",
        err_select_style = "Selecione ao menos um estilo.",
        err_no_styles = "O arquivo não contém estilos ASS.",
        err_empty_font = "A fonte não pode ficar vazia.",
        err_invalid_number = "Valor numérico inválido: %s.",
        err_select_field = "Marque ao menos um campo para aplicar.",
        err_select_color = "Marque ao menos uma cor para aplicar.",
        err_clone_source = "O estilo de origem não existe mais.",
        err_clone_name = "Digite um nome para o clone.",
        err_clone_chars = "O nome do estilo não pode conter vírgulas nem quebras de linha.",
        err_clone_exists = "Já existe um estilo com esse nome.",
        err_base_style = "Selecione um estilo base válido.",
        one_style_per_line = "Um estilo por linha. Remova os que não deseja editar.",
        mixed = "misto",
        field_font = "Fonte",
        field_size = "Tamanho",
        field_scale_x = "Escala X",
        field_scale_y = "Escala Y",
        field_spacing = "Espaçamento",
        field_angle = "Ângulo",
        field_outline = "Contorno",
        field_shadow = "Sombra",
        field_margin_l = "Margem esquerda",
        field_margin_r = "Margem direita",
        field_margin_v = "Margem vertical",
        field_encoding = "Codificação",
        field_bold = "Negrito",
        field_italic = "Itálico",
        field_underline = "Sublinhado",
        field_strikeout = "Tachado",
        field_primary = "Primária",
        field_secondary = "Secundária",
        field_border = "Borda",
        field_alignment = "Alinhamento",
        apply = "Aplicar",
        border_outline = "1 - Contorno",
        border_opaque = "3 - Caixa opaca",
        edit_title = "Editar %d estilo(s)",
        edit_hint = "Somente os campos marcados serão aplicados.",
        choose_edit = "Estilos para editar",
        choose_colors = "Estilos cujas cores serão alteradas",
        colors_title = "Alterar cores em %d estilo(s)",
        alpha_hint = "O seletor inclui o canal alfa.",
        copy_suffix = " - cópia",
        clone_title = "Clonar estilo",
        origin = "Origem",
        name = "Nome",
        mode = "Modo",
        font_summary = "%d estilo(s) · %d etiqueta(s) \\fn",
        header = "%s · %d estilos · %d fontes",
        detected_font = "Fonte detectada",
        new_font = "Nova fonte",
        exact_font_hint = "Digite o nome exato da fonte.",
        replace_inline = "Também substituir etiquetas \\fn nas falas",
        using_styles = "Estilos que usam a fonte selecionada",
        base_style = "Estilo base para clonar",
        no_matches = "Nenhuma referência de fonte correspondente foi encontrada.",
        swap_done = "Fonte atualizada.\n\nEstilos: %d\nEtiquetas \\fn: %d em %d linha(s)",
        edit_done = "%d estilo(s) atualizado(s).\n%d valor(es) alterado(s).",
        colors_done = "%d estilo(s) atualizado(s).\n%d cor(es) alterada(s).",
        clone_created = "Estilo criado: %s",
        undo_swap = "Gerenciador de fontes e estilos: trocar fonte",
        undo_edit = "Gerenciador de fontes e estilos: editar estilos",
        undo_colors = "Gerenciador de fontes e estilos: alterar cores",
        undo_clone = "Gerenciador de fontes e estilos: clonar estilo",
    },
}
local currentLanguage = "en"
local function T(key, ...)
    local value = (fontLanguages[currentLanguage] and fontLanguages[currentLanguage][key]) or LANG.en[key] or key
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
    local list, byName, byKey = {}, {}, {}
    for index = 1, #subs do
        local line = subs[index]
        if type(line) == "table" and line.class == "style" and trim(line.name) ~= "" then
            local record = { index = index, name = line.name, style = line }
            list[#list + 1] = record
            byName[line.name] = record
            byKey[textKey(line.name)] = record
        end
    end
    table.sort(list, function(left, right)
        local leftKey, rightKey = textKey(left.name), textKey(right.name)
        if leftKey == rightKey then return left.name < right.name end
        return leftKey < rightKey
    end)
    return list, byName, byKey
end
local function scanInlineFonts(subs)
    local fonts = {}
    for index = 1, #subs do
        LineOps.checkCancelled()
        local line = subs[index]
        if type(line) == "table" and line.class == "dialogue" then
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
local function collectFonts(subs, styles)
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
    for key, inline in pairs(scanInlineFonts(subs)) do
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
local function replaceInlineText(text, sourceFont, targetFont)
    local sourceKey, replacements = textKey(sourceFont), 0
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
        local changedStyles, changedTags, changedLines = 0, 0, 0
        for index = 1, #subs do
            LineOps.checkCancelled()
            local line = subs[index]
            if type(line) == "table" and line.class == "style"
                and textKey(styleValue(line, "fontname")) == textKey(sourceFont)
                and tostring(styleValue(line, "fontname")) ~= targetFont then
                line.fontname = targetFont
                subs[index] = line
                changedStyles = changedStyles + 1
            elseif replaceInline and type(line) == "table" and line.class == "dialogue" then
                local updated, count = replaceInlineText(line.text, sourceFont, targetFont)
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
local function chooseStyles(subs, initialNames, title)
    local styles, _, byKey = collectStyles(subs)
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
local function recordsForNames(subs, names)
    local _, _, byKey = collectStyles(subs)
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
    { key = "fontname", label_key = "field_font", class = "edit", width = 7 },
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
local function applyStyleValues(subs, names, values)
    return Rhea.Lines.atomic(subs, function()
        local records = recordsForNames(subs, names)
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
local function editProperties(subs, names)
    local records = recordsForNames(subs, names)
    if #records == 0 then return false end
    local dialog = {
        { class = "label", label = T("edit_title", #records), x = 0, y = 0, width = 11, height = 1 },
        { class = "label", label = T("edit_hint"), x = 0, y = 1, width = 11, height = 1 },
        { class = "textbox", text = table.concat(names, "\n"), x = 0, y = 2, width = 11, height = math.min(5, math.max(2, #names)) },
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
                    if fontname == "" then
                        showMessage(T("err_empty_font"))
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
                local changedStyles, changedFields = applyStyleValues(subs, names, values)
                return true, changedStyles, changedFields
            end
        end
    end
end
local function editColors(subs, names)
    local records = recordsForNames(subs, names)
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
            local changedStyles, changedFields = applyStyleValues(subs, names, values)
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
local function styleInsertPosition(subs)
    local lastStyle, firstDialogue
    for index = 1, #subs do
        local class = subs[index] and subs[index].class
        if class == "style" then lastStyle = index end
        if class == "dialogue" and not firstDialogue then firstDialogue = index end
    end
    if lastStyle then return lastStyle + 1 end
    if firstDialogue then return firstDialogue end
    return #subs + 1
end
local function cloneStyle(subs, sourceName, newName, colors)
    local _, _, byKey = collectStyles(subs)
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
    local insert_at = styleInsertPosition(subs)
    subs.insert(insert_at, clone)
    return insert_at, clone
end
local function cloneDialog(subs, sourceName)
    local _, _, byKey = collectStyles(subs)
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
        local insert_at, cloneOrError = cloneStyle(subs, source.name, result.new_name, colors)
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
    currentLanguage = fontLanguages[context.language] and context.language or "en"
    local state = { selected_font = nil, target_font = "", base_style = nil, replace_inline = false }
    local activeSelection = selection or {}
    local activeLine = active
    while true do
        local styles = collectStyles(subs)
        if #styles == 0 then
            showMessage(T("err_no_styles"))
            return activeSelection, activeLine
        end
        local fonts, fontMap = collectFonts(subs, styles)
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
                aegisub.set_undo_point(T("undo_swap"))
                showMessage(T("swap_done", counts.styles, counts.tags, counts.lines))
                state.selected_font = trim(state.target_font)
                state.target_font = ""
            end
        elseif button == buttonEdit then
            local targets = chooseStyles(subs, matchingStyleNames(collectStyles(subs), state.selected_font), T("choose_edit"))
            if targets then
                local applied, changedStyles, changedFields = editProperties(subs, targets)
                if applied then
                    if changedStyles > 0 then aegisub.set_undo_point(T("undo_edit")) end
                    showMessage(T("edit_done", changedStyles, changedFields))
                end
            end
        elseif button == buttonColors then
            local targets = chooseStyles(subs, matchingStyleNames(collectStyles(subs), state.selected_font), T("choose_colors"))
            if targets then
                local applied, changedStyles, changedFields = editColors(subs, targets)
                if applied then
                    if changedStyles > 0 then aegisub.set_undo_point(T("undo_colors")) end
                    showMessage(T("colors_done", changedStyles, changedFields))
                end
            end
        elseif button == buttonClone then
            local insert_at, clone = cloneDialog(subs, state.base_style)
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
local function editableIndices(subs, sel)
    local indices = {}
    for _, index in ipairs(EventOps.dialogueIndices(subs, sel)) do
        if subs[index] and not subs[index].comment then indices[#indices + 1] = index end
    end
    return indices
end
local function currentFrameMs(context)
    if context and type(context.current_frame_ms) == "function" then
        return context.current_frame_ms()
    end
    return RheaFoundation.currentFrameMs()
end
local function undo(context, key, fallback, legacy)
    if context and type(context.undo) == "function" then
        context.undo(key, fallback)
    elseif aegisub and aegisub.set_undo_point then
        aegisub.set_undo_point(legacy)
    end
end
function Fades.applyFrameFade(subs, sel, mode, context)
    return Rhea.Lines.atomic(subs, function()
        local indices = editableIndices(subs, sel)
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
            local line = subs[index]
            local startTime, endTime = Core.finiteNumber(line.start_time), Core.finiteNumber(line.end_time)
            if not startTime or not endTime or frameMs < startTime or frameMs >= endTime then
                notify(context, "fade_err_frame_inside", "The current frame must be inside every selected line.")
                return sel, false
            end
            local duration = mode == "in" and frameMs - startTime or endTime - frameMs
            local updated, updateError = EventOps.setFadeComponent(line.text, mode, math.floor(duration + 0.5))
            if not updated then
                local fallback = updateError == "invalid_fad"
                    and "Line %d contains an invalid \\fad tag."
                    or "Line %d could not be updated."
                notify(context, "fade_err_line", fallback, index)
                return sel, false
            end
            updates[#updates + 1] = {index = index, text = updated}
        end
        for _, update in ipairs(updates) do
            LineOps.checkCancelled()
            local line = subs[update.index]
            line.text = update.text
            subs[update.index] = line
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
    local indices = EventOps.dialogueIndices(subs, sel)
    local groups, count = {}, 0
    for _, index in ipairs(indices) do
        local line = subs[index]
        local key = tostring(line.start_time) .. "\31" .. tostring(line.end_time)
        if not groups[key] then groups[key], count = true, count + 1 end
    end
    if count < 2 then
        notify(context, "fade_err_cleanup_groups", "Select at least two timing groups.")
        return sel, false
    end
    local result, changed = LineOps.transaction(subs, "", function()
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
    local indices = EventOps.dialogueIndices(subs, sel)
    if #indices < 2 then
        if type(context.notify) == "function" then
            context.notify("tool_err_shuffle_lines", "Select at least two dialogue lines.")
        end
        return sel
    end
    local result, changed = LineOps.transaction(subs, "", function()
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
    local state, removed, deletions, blocks = initialState(baseStyle), 0, {}, {}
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
                        deletions[call.start], blocks[call.block_start] = true, true
                        removed = removed + 1
                    end

                    for _, field in ipairs(fields) do state[field] = call.top_level and value or nil end
                end
            end
        end
    end
    if removed == 0 then return text, 0 end
    local chunks, cursor = {}, 1
    for _, block in ipairs(RheaFoundation.iterTagBlocks(text)) do
        if blocks[block.openPos] then
            chunks[#chunks + 1] = text:sub(cursor, block.openPos - 1)
            local cleaned = LineOps.mapTagCalls("{" .. block.content .. "}", nil, function(call)
                if deletions[block.openPos + call.start - 1] then return "" end
            end)
            if not cleaned:match("^{%s*}$") then chunks[#chunks + 1] = cleaned end
            cursor = block.closePos + 1
        end
    end
    chunks[#chunks + 1] = text:sub(cursor)
    return table.concat(chunks), removed
end
function ZeroTags.main(subs, sel, _, context)
    local tagsChanged, linesChanged = 0, 0
    local styles = Rhea.styleMap(subs)
    Rhea.Lines.atomic(subs, function()
        for _, index in ipairs(RheaFoundation.selectionDialogueIndices(subs, sel)) do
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
local FREEZE, KEEP = "Congelar por tramo", "Conservar animación"
local defaults = {tolerance = 8, global_percent = 0.5, block_percent = 25,
    mode = FREEZE, keep_original = true, remove_guide = false}
local settings = UI.settings(script_namespace .. ".FrameChanges", script_version, {main = defaults}, {})
local floor, ceil, min, max, abs = math.floor, math.ceil, math.min, math.max, math.abs
local finite, copy = Core.finiteNumber, LineOps.deepCopy

local function requireValue(condition, message)
    if not condition then error(message, 0) end
end

local function numericArgs(call)
    local values = LineOps.splitArguments(call.value)
    for i, value in ipairs(values) do
        values[i] = finite(value)
        requireValue(values[i], "Argumento no numérico en " .. call.raw)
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
        requireValue(out[key], "Introduce un número válido en " .. key .. ".")
    end
    requireValue(out.x1 >= 0 and out.y1 >= 0 and out.x2 <= resX and out.y2 <= resY
        and out.x2 > out.x1 and out.y2 > out.y1,
        "La región debe tener área positiva y estar dentro de la resolución del ASS.")
    requireValue(out.tolerance >= 0 and out.tolerance <= 255, "La tolerancia debe estar entre 0 y 255.")
    requireValue(out.global_percent >= 0 and out.global_percent <= 100
        and out.block_percent >= 0 and out.block_percent <= 100, "Los porcentajes deben estar entre 0 y 100.")
    requireValue(out.mode == FREEZE or out.mode == KEEP, "Modo de salida desconocido.")
    requireValue(not out.remove_guide or guide, "No hay un único clip rectangular estático que pueda retirarse como guía.")
    out.keep_original, out.remove_guide = out.keep_original == true, out.remove_guide == true
    local rect = {x1 = floor(out.x1 * videoW / resX), y1 = floor(out.y1 * videoH / resY),
        x2 = min(videoW, ceil(out.x2 * videoW / resX)), y2 = min(videoH, ceil(out.y2 * videoH / resY))}
    rect.width, rect.height = rect.x2 - rect.x1, rect.y2 - rect.y1
    return out, rect
end



function FC.sample(frame, rect)
    requireValue(frame and type(frame.getPixel) == "function",
        "Esta versión de Aegisub no ofrece frame:getPixel con tres valores RGB numéricos.")
    local width, height = rect.width, rect.height
    local function row(y)
        LineOps.checkCancelled()
        local raw, filtered = {}, {}
        for x = 0, width - 1 do
            local r, g, b = frame:getPixel(rect.x1 + x, rect.y1 + y)
            requireValue(type(r) == "number" and type(g) == "number" and type(b) == "number"
                and r >= 0 and r <= 255 and g >= 0 and g <= 255 and b >= 0 and b <= 255,
                "getPixel no devolvió tres canales RGB válidos (0–255).")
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
    local pixels = {}
    for y = 0, height - 1 do
        local offset = y * width * 3
        for i = 1, width * 3 do pixels[offset + i] = (above[i] + 2 * current[i] + below[i]) / 16 end
        above, current = current, below
        if y + 2 < height then below = row(y + 2) else below = current end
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
    requireValue(first and finish and finish > first, "La línea no cubre frames de vídeo disponibles.")
    local runs, previous, anchor = {}, nil, nil
    local started = os.clock()
    for frameNumber = first, finish - 1 do
        LineOps.progress("Split at Visual Changes: analizando frame " .. frameNumber, 100 * (frameNumber - first) / (finish - first))
        local ok, frame = pcall(aegisub.get_frame, frameNumber, false)
        requireValue(ok and frame, "No se pudo leer el frame " .. frameNumber .. ".")
        local pixels = FC.sample(frame, rect)
        frame = nil
        local changed = not previous or FC.different(pixels, previous, rect.width, rect.height, options)
            or (anchor ~= previous and FC.different(pixels, anchor, rect.width, rect.height, options))
        if changed then
            local boundary = #runs == 0 and source.start_time or Media.msFromFrame(frameNumber)
            requireValue(finite(boundary) and boundary >= source.start_time and boundary < source.end_time,
                "Los timecodes producen un corte fuera de la línea.")
            if #runs > 0 then
                requireValue(boundary > runs[#runs].start_time, "Los timecodes producen un tramo vacío.")
                runs[#runs].end_time, runs[#runs].end_frame = boundary, frameNumber
            end
            runs[#runs + 1] = {first_frame = frameNumber, start_time = boundary}
            anchor = pixels
        end
        previous = pixels
    end
    runs[#runs].end_time, runs[#runs].end_frame = source.end_time, finish
    LineOps.progress("Split at Visual Changes: análisis terminado", 100)
    return {runs = runs, first_frame = first, end_frame = finish, frame_count = finish - first,
        cpu_seconds = os.clock() - started, rect = rect}
end

function FC.validateAnimation(source, mode)
    local duration = source.end_time - source.start_time
    requireValue(not tostring(source.effect or ""):lower():match("^%s*scroll")
        and not tostring(source.effect or ""):lower():match("^%s*banner"),
        "Los efectos temporales Scroll y Banner no se pueden dividir en esta versión.")
    local counts = {}
    for _, call in ipairs(LineOps.tagCalls(source.text)) do
        local name = call.name
        if name == "k" or name == "kf" or name == "ko" or name == "kt" then
            requireValue(false, "Esta versión no divide karaoke (" .. call.raw .. ").")
        elseif name == "t" then
            requireValue(call.top_level, "Las transformaciones anidadas requieren una evaluación que esta versión no garantiza.")
            local transform, err = Context.transform(call.value, duration, 0)
            requireValue(transform, err)
            requireValue(transform.accel > 0 and transform.endTime > transform.startTime,
                "La transformación debe tener aceleración positiva y un intervalo creciente.")

            for _, nested in ipairs(LineOps.tagCalls("{" .. transform.payload .. "}")) do
                if nested.name == "clip" or nested.name == "iclip" then
                    local ok, args = pcall(numericArgs, nested)
                    requireValue(ok and #args == 4, "ASS no interpola clips vectoriales dentro de \\t; usa un clip rectangular animado.")
                elseif nested.name == "move" or nested.name == "fad" or nested.name == "fade" then
                    requireValue(false, "Etiqueta temporal no admitida dentro de \\t: " .. nested.raw)
                end
            end
        elseif name == "move" or name == "fad" or name == "fade" then
            counts[name] = (counts[name] or 0) + 1
            local args = numericArgs(call)
            requireValue(call.top_level and counts[name] == 1, "Etiqueta temporal duplicada o anidada: " .. call.raw)
            requireValue((name == "move" and (#args == 4 or #args == 6))
                or (name == "fad" and #args == 2) or (name == "fade" and #args == 7), "Argumentos inválidos en " .. call.raw)
            if name == "fad" then
                requireValue(args[1] >= 0 and args[2] >= 0 and args[1] + args[2] <= duration,
                    "Los dos fundidos de \\fad deben ser no negativos y no solaparse.")
            elseif name == "fade" then
                requireValue(args[1] >= 0 and args[1] <= 255 and args[2] >= 0 and args[2] <= 255
                    and args[3] >= 0 and args[3] <= 255 and args[4] <= args[5]
                    and args[5] <= args[6] and args[6] <= args[7], "Valores o tiempos inválidos en " .. call.raw)
            end
        end
    end
    requireValue(not (counts.fad and counts.fade), "Usa un único fundido: \\fad o \\fade.")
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
            "El clip guía ya no coincide con la línea analizada.")
        base.text = LineOps.removeTagCalls(base.text, {clip=true})
    end
    local samplingSource = Core.copy(base)
    samplingSource.parentCollection = context
    local output = {}
    for _, run in ipairs(analysis.runs) do
        LineOps.checkCancelled()
        local line = copy(base)
        line.start_time, line.end_time = run.start_time, run.end_time
        if options.mode == KEEP then
            Context.retimeSlice(line, base)
        else
            local now = Util.exact_ms_from_frame(run.first_frame) - floor((base.start_time + 5) / 10) * 10
            line.text = freezeText(samplingSource, now, context)
        end
        output[#output + 1] = line
    end
    return output
end

function FC.apply(subs, index, source, output, keepOriginal)
    requireValue(#output > 0, "No se generaron líneas.")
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
        {class="label", label="Región fija en coordenadas ASS (" .. resX .. " × " .. resY .. "). Solo se analiza el vídeo.", x=0,y=0,width=8},
        {class="label", label=guide and "Clip rectangular detectado. Puedes ajustar la región sin alterar ese clip." or "Introduce las coordenadas; también puedes dibujar un clip rectangular estático y volver a abrir la macro.", x=0,y=1,width=8},
    }
    for i, key in ipairs({"x1", "y1", "x2", "y2"}) do
        controls[#controls+1] = {class="label", label=key, x=(i-1)*2,y=2,width=1}
        controls[#controls+1] = {class="edit", name=key, value=tostring(values[key] or ""), x=(i-1)*2+1,y=2,width=1}
    end
    local fields = {{"tolerance", "Diferencia de color (0–255):"}, {"global_percent", "Cambio mínimo en toda la región (%):"}, {"block_percent", "Cambio mínimo en un bloque de 8 × 8 (%):"}}
    for i, field in ipairs(fields) do
        controls[#controls+1] = {class="label", label=field[2], x=0,y=i+2,width=5}
        controls[#controls+1] = {class="floatedit", name=field[1], value=values[field[1]], min=0,max=i==1 and 255 or 100,x=5,y=i+2,width=3}
    end
    controls[#controls+1] = {class="label", label="Salida:", x=0,y=6,width=2}
    controls[#controls+1] = {class="dropdown", name="mode", items={FREEZE,KEEP}, value=values.mode,x=2,y=6,width=6}
    controls[#controls+1] = {class="checkbox", name="keep_original", label="Conservar original comentada",value=values.keep_original,x=0,y=7,width=8}
    if guide then controls[#controls+1] = {class="checkbox",name="remove_guide",label="Retirar de la salida el clip usado como guía",value=values.remove_guide,x=0,y=8,width=8} end
    controls[#controls+1] = {class="label",label="El movimiento dentro de la región cuenta como cambio. Se conservan estados de un solo frame.",x=0,y=9,width=8}
    return aegisub.dialog.display(controls, {"Analizar", "Cancelar"}, {ok="Analizar",close="Cancelar"})
end

function FC.report(analysis, options)
    local rows = {string.format("%d frames → %d líneas. Región: %d × %d píxeles. CPU: %.3f s.",
        analysis.frame_count, #analysis.runs, analysis.rect.width, analysis.rect.height, analysis.cpu_seconds),
        "Modo: " .. options.mode, "Frames absolutos, numeración desde 0; el último frame indicado está incluido.", ""}
    for i, run in ipairs(analysis.runs) do
        rows[#rows+1] = string.format("%d. Frames %d–%d (%d) | %.0f–%.0f ms", i, run.first_frame,
            run.end_frame - 1, run.end_frame - run.first_frame, run.start_time, run.end_time)
    end
    return table.concat(rows, "\n")
end

function FC.run(subs, selection)
    requireValue(#selection == 1 and subs[selection[1]].class == "dialogue" and not subs[selection[1]].comment,
        "Selecciona una única línea de diálogo sin comentar; puede estar vacía.")
    local index, source = selection[1], copy(subs[selection[1]])
    requireValue(finite(source.start_time) and finite(source.end_time) and source.end_time > source.start_time,
        "La línea debe tener duración positiva.")
    requireValue(type(aegisub.get_frame) == "function", "Se necesita Aegisub con acceso nativo a frames.")
    local props = aegisub.project_properties()
    requireValue(props and props.video_file and props.video_file ~= "", "Carga un vídeo antes de analizar.")
    local videoW, videoH = aegisub.video_size()
    local resX, resY = LineOps.scriptResolution(subs)
    requireValue(finite(videoW) and finite(videoH) and videoW > 0 and videoH > 0
        and finite(resX) and finite(resY) and resX > 0 and resY > 0, "No se pudieron determinar las resoluciones del vídeo y del ASS.")
    local guide = FC.guide(source.text)
    local values = settings:values("main")
    values.remove_guide = false
    if guide then for _, key in ipairs({"x1","y1","x2","y2"}) do values[key] = guide[key] end end
    while true do
        local button, entered = optionsDialog(values, resX, resY, guide)
        if button ~= "Analizar" then return selection end
        entered.remove_guide = guide and entered.remove_guide or false
        values = entered
        local ok, options, rect = pcall(FC.options, values, resX, resY, videoW, videoH, guide)
        if not ok then UI.message(options, {title=toolName})
        else
            local valid, problem = pcall(FC.validateAnimation, source, options.mode)
            if not valid then UI.message(problem, {title=toolName})
            else
                local analysis = FC.analyze(source, rect, options)
                local output = FC.buildOutput(source, analysis, options, Context.fromSubtitles(subs), guide)
                local action = UI.message(FC.report(analysis, options), {title=toolName,
                    buttons={"Generar", "Ajustar", "Cancelar"}, close="Cancelar", width=65,height=18})
                if action == "Generar" then
                    local result, active = FC.apply(subs, index, source, output, options.keep_original)
                    settings:update("main", options)
                    local saved, saveError = settings:write()
                    if not saved then UI.message("Las líneas se generaron, pero no se pudieron guardar las preferencias:\n" .. tostring(saveError), {title=toolName}) end
                    return result, active
                elseif action ~= "Ajustar" then return selection end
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

FC.defaults, FC.FREEZE, FC.KEEP = defaults, FREEZE, KEEP
return FC
end)()

RheaOps.AEKeyframes = {main=function(subs, sel)
    if not PyBridge then showMsg("After Effects Keyframes requires kite.PyBridge."); return end
    local FPS = 24000 / 1001
    if aegisub.ms_from_frame then
        local ok0, first = pcall(aegisub.ms_from_frame, 0)
        local ok1, last = pcall(aegisub.ms_from_frame, 1)
        if ok0 and ok1 and type(first)=="number" and type(last)=="number" and last>first then FPS=1000/(last-first) end
    end
    local vw, vh = 1920, 1080
    if aegisub and type(aegisub.video_size) == "function" then
        local ok, first, second = pcall(aegisub.video_size)
        if ok then
            if type(first) == "table" then
                vw = tonumber(first.width or first.x) or vw
                vh = tonumber(first.height or first.y) or vh
            else
                vw = tonumber(first) or vw
                vh = tonumber(second) or vh
            end
        end
    end
    local frameMs = 1000 / FPS
    local outPos = { "Adobe After Effects 6.0 Keyframe Data\n", "\tUnits Per Second\t" .. FPS .. "\n",
                      "\tSource Width\t" .. vw .. "\n", "\tSource Height\t" .. vh .. "\n",
                      "\tSource Pixel Aspect Ratio\t1\n", "\tComp Pixel Aspect Ratio\t1\n\n",
                      "Position\n\tFrame\tX pixels\tY pixels\tZ pixels\n" }
    local outScale = { "\nScale\n\tFrame\tX percent\tY percent\tZ percent\n" }
    local outRot   = { "\nRotation\n\tFrame\tDegrees\n" }
    local gframe = 0
    for _, idx in ipairs(sel) do
        local line = subs[idx]
        if type(line)=="table" and line.class=="dialogue" and line.start_time and line.end_time and line.end_time>line.start_time then
            local text = tostring(line.text or "")
            local nf = math.max(1, math.floor((line.end_time - line.start_time) / frameMs + 0.5))
            local position = LineOps and LineOps.lastTagCall(text, "pos") or nil
            local positionArgs = position and LineOps.splitArguments(position.value) or {}
            local x = tonumber(positionArgs[1]) or vw / 2
            local y = tonumber(positionArgs[2]) or vh / 2
            local move = LineOps and LineOps.lastTagCall(text, "move") or nil
            local moveArgs = move and LineOps.splitArguments(move.value) or {}
            local mx1, my1, mx2, my2 = tonumber(moveArgs[1]), tonumber(moveArgs[2]), tonumber(moveArgs[3]), tonumber(moveArgs[4])
            local mt1 = tonumber(moveArgs[5]) or 0
            local mt2 = tonumber(moveArgs[6]) or (line.end_time - line.start_time)
            local function positionAt(elapsed)
                if not (mx1 and my1 and mx2 and my2) then return x, y end
                if mt2 <= mt1 then return elapsed < mt1 and mx1 or mx2, elapsed < mt1 and my1 or my2 end
                local ratio = math.max(0, math.min(1, (elapsed - mt1) / (mt2 - mt1)))
                return mx1 + (mx2 - mx1) * ratio, my1 + (my2 - my1) * ratio
            end
            local function numericTag(name, fallback)
                local call = LineOps and LineOps.lastTagCall(text, name) or nil
                return call and tonumber(call.value) or fallback
            end
            local fscx = numericTag("fscx", 100)
            local fscy = numericTag("fscy", 100)
            local frz = numericTag("frz", 0)
            for localFrame = 0, nf - 1 do
                local px, py = positionAt(localFrame * frameMs)
                table.insert(outPos,   string.format("\t%d\t%s\t%s\t0\n", gframe, px, py))
                table.insert(outScale, string.format("\t%d\t%s\t%s\t%s\n", gframe, fscx, fscy, fscx))
                table.insert(outRot,   string.format("\t%d\t%s\n", gframe, frz))
                gframe = gframe + 1
            end
        end
    end
    table.insert(outRot, "\nEnd of Keyframe Data")
    local payload = table.concat(outPos) .. table.concat(outScale) .. table.concat(outRot)
    if aegisub.dialog and type(aegisub.dialog.save) == "function" then
        local savePath = aegisub.dialog.save("Save AE keyframe data", "", "ae_keyframes.txt", "*.txt", false)
        if not savePath or savePath == "" then return end
        local ok, message = PyBridge.writeFile(savePath, payload)
        if ok then showMsg("After Effects Keyframes: " .. savePath); return end
        showMsg("Cannot write: " .. savePath .. "\n" .. tostring(message or ""))
        return
    end
    if aegisub.log then aegisub.log(payload) end
end}

RheaOps.StyleTags = {main=function(subs, sel, _, context) return AssContext.styleBake.run(subs,sel,context) end}
Rhea.Actions.Tools.AEKeyframes = "After Effects Keyframes"
Rhea.Actions.Tools.StyleTags = "Style to Tags"
Rhea.Actions.Tools.FrameChanges = "Split at Visual Changes"
Rhea.Actions.Tools.ZeroTags = "Remove Redundant Zero Tags"
RheaOps.ToolboxActions = {
    Rhea.Actions.Tools.AEKeyframes,
    Rhea.Actions.Tools.FrameChanges,
    Rhea.Actions.Tools.StyleTags,
    Rhea.Actions.Tools.ZeroTags,
    Rhea.Actions.Tools.FontStyles,
    Rhea.Actions.Tools.Fades,
    Rhea.Actions.Tools.Shuffle,
}
RheaOps.Registry = {
    [Rhea.Actions.Tools.AEKeyframes] = RheaOps.AEKeyframes,
    [Rhea.Actions.Tools.FrameChanges] = RheaOps.FrameChanges,
    [Rhea.Actions.Tools.StyleTags] = RheaOps.StyleTags,
    [Rhea.Actions.Tools.ZeroTags] = RheaOps.ZeroTags,
    [Rhea.Actions.Tools.Shapes] = RheaOps.Shapes,
    [Rhea.Actions.Tools.FontStyles] = RheaOps.FontStyles,
    [Rhea.Actions.Tools.Fades] = RheaOps.Fades,
    [Rhea.Actions.Tools.Shuffle] = RheaOps.Shuffle,
}
function RheaOps.context()
    return {
        language = currentLang,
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
function RheaOps.Tools.main(subs, sel, active)
    RheaConfig.resolve()
    if not sel or #sel == 0 then showMsg(L("err_no_selection")); return end
    local pkc = RheaOps.Perspective.loadConfig()
    local drc = Functional.table.union(RheaOps.Masks.loadConfig() or {}, RheaOps.Masks.defaults or {})
    local soc = RheaOps.Sign.loadConfig()
    local shc = shapeConfig.read()
    local state = {
        pk_action = "", pk_map = pkc.map or "ABCD (exact copy)", pk_orgm = pkc.orgm or "3 minimize fax",
        pk_set_sx = pkc.set_sx or false, pk_sx = pkc.sx or 100,
        pk_set_sy = pkc.set_sy or false, pk_sy = pkc.sy or 100,
        pk_qscale = pkc.qscale or 100,
        dr_action = "", dr_mask_source = drc.mask_source or "from clip",
        dr_alignment = drc.alignment or "an7", dr_create_layer = drc.create_layer ~= false,
        dr_replace_mask = drc.replace_mask or false, dr_bicubic = drc.bicubic or false,
        dr_use_alpha = drc.use_alpha or false, dr_alpha_value = drc.alpha_value or "80",
        dr_use_color = drc.use_color ~= false, dr_mask_color = drc.color_value or "#000000", dr_save_name = "",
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
    local function syncMainGlobalColors()
        if currentConfig.mask_color ~= nil then state.dr_mask_color = currentConfig.mask_color end
    end
    syncMainGlobalColors()
    while true do
        local menus = {
            perspectiveAction = RheaOps.Tools.dropdownMenu(RheaOps.Perspective.modes),
            perspectiveMap = RheaOps.Tools.dropdownMenu(RheaOps.Perspective.mapNames()),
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
        local columns = {mask = 0, perspective = 5, shape = 0, sign = 5}
        local d = {
            { class="label", label=sectionTitle("title_masks"), x=columns.mask, y=0, width=5, height=1 },
            { class="label", label=L("lbl_mask"), x=columns.mask, y=1, width=1, height=1 },
            { class="dropdown", name="dr_action", items=menus.maskAction.items, value=shownChoice(menus.maskAction.shown, state.dr_action), x=columns.mask + 1, y=1, width=4, height=1 },
            { class="label", label=L("lbl_source"), x=columns.mask, y=2, width=1, height=1 },
            { class="dropdown", name="dr_mask_source", items=menus.maskSource.items, value=shownChoice(menus.maskSource.shown, state.dr_mask_source), x=columns.mask + 1, y=2, width=4, height=1 },
            { class="label", label=L("lbl_align"), x=columns.mask, y=3, width=1, height=1 },
            { class="dropdown", name="dr_alignment", items=menus.maskAlignment.items, value=shownChoice(menus.maskAlignment.shown, state.dr_alignment), x=columns.mask + 1, y=3, width=1, height=1 },
            { class="label", label=L("lbl_alpha"), x=columns.mask + 2, y=3, width=1, height=1 },
            { class="dropdown", name="dr_alpha_value", items=menus.maskAlpha.items, value=shownChoice(menus.maskAlpha.shown, state.dr_alpha_value), x=columns.mask + 3, y=3, width=2, height=1 },
            { class="checkbox", name="dr_create_layer", label=L("lbl_layer"), value=state.dr_create_layer, x=columns.mask, y=4, width=2, height=1 },
            { class="checkbox", name="dr_replace_mask", label=L("lbl_replace"), value=state.dr_replace_mask, x=columns.mask + 2, y=4, width=3, height=1 },
            { class="checkbox", name="dr_bicubic", label="q2", value=state.dr_bicubic, x=columns.mask, y=5, width=1, height=1 },
            { class="checkbox", name="dr_use_color", label=L("lbl_color"), value=state.dr_use_color, x=columns.mask + 1, y=5, width=1, height=1 },
            { class="color", name="dr_mask_color", value=state.dr_mask_color, x=columns.mask + 2, y=5, width=2, height=1 },
            { class="checkbox", name="dr_use_alpha", label="A", value=state.dr_use_alpha, x=columns.mask + 4, y=5, width=1, height=1 },
            { class="label", label=L("lbl_name"), x=columns.mask, y=6, width=1, height=1 },
            { class="edit", name="dr_save_name", value=state.dr_save_name, x=columns.mask + 1, y=6, width=4, height=1 },
            { class="label", label=sectionTitle("title_perspectiva"), x=columns.perspective, y=0, width=5, height=1 },
            { class="label", label=L("lbl_mode"), x=columns.perspective, y=1, width=1, height=1 },
            { class="dropdown", name="pk_action", items=menus.perspectiveAction.items, value=shownChoice(menus.perspectiveAction.shown, state.pk_action), x=columns.perspective + 1, y=1, width=4, height=1 },
            { class="label", label=L("lbl_map"), x=columns.perspective, y=2, width=1, height=1 },
            { class="dropdown", name="pk_map", items=menus.perspectiveMap.items, value=shownChoice(menus.perspectiveMap.shown, state.pk_map), x=columns.perspective + 1, y=2, width=4, height=1 },
            { class="label", label=L("lbl_org"), x=columns.perspective, y=3, width=1, height=1 },
            { class="dropdown", name="pk_orgm", items=menus.perspectiveOrigin.items, value=shownChoice(menus.perspectiveOrigin.shown, state.pk_orgm), x=columns.perspective + 1, y=3, width=4, height=1 },
            { class="checkbox", name="pk_set_sx", label=L("lbl_x"), value=state.pk_set_sx, x=columns.perspective, y=4, width=1, height=1 },
            { class="floatedit", name="pk_sx", value=state.pk_sx, min=rheaDimensionEpsilon, x=columns.perspective + 1, y=4, width=2, height=1 },
            { class="checkbox", name="pk_set_sy", label=L("lbl_y"), value=state.pk_set_sy, x=columns.perspective, y=5, width=1, height=1 },
            { class="floatedit", name="pk_sy", value=state.pk_sy, min=rheaDimensionEpsilon, x=columns.perspective + 1, y=5, width=2, height=1 },
            { class="label", label=L("lbl_quad"), x=columns.perspective, y=6, width=1, height=1 },
            { class="floatedit", name="pk_qscale", value=state.pk_qscale, min=rheaDimensionEpsilon, x=columns.perspective + 1, y=6, width=2, height=1 },
            { class="label", label=sectionTitle("title_shapes"), x=columns.shape, y=7, width=5, height=1 },
            { class="label", label=L("lbl_action"), x=columns.shape, y=8, width=1, height=1 },
            { class="dropdown", name="shape_action", items=menus.shapeAction.items, value=shownChoice(menus.shapeAction.shown, state.shape_action), hint=L("sh_hint_action"), x=columns.shape + 1, y=8, width=4, height=1 },
            { class="label", label=L("lbl_perimeter"), x=columns.shape, y=9, width=1, height=1 },
            { class="dropdown", name="shape_perimeter_mode", items=menus.shapePerimeter.items, value=shownChoice(menus.shapePerimeter.shown, state.shape_perimeter_mode), hint=L("sh_hint_perimeter_mode"), x=columns.shape + 1, y=9, width=4, height=1 },
            { class="label", label=L("lbl_mode"), x=columns.shape, y=10, width=1, height=1 },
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
            { class="dropdown", name="so_action", items=menus.signAction.items, value=shownChoice(menus.signAction.shown, state.so_action), x=columns.sign + 1, y=8, width=4, height=1 },
            { class="label", label=L("lbl_type"), x=columns.sign, y=9, width=1, height=1 },
            { class="dropdown", name="so_type_mode", items=menus.signType.items, value=shownChoice(menus.signType.shown, state.so_type_mode), x=columns.sign + 1, y=9, width=4, height=1 },
            { class="label", label=L("lbl_rot"), x=columns.sign, y=10, width=1, height=1 },
            { class="dropdown", name="so_circ_rot", items=menus.signRotation.items, value=shownChoice(menus.signRotation.shown, state.so_circ_rot), x=columns.sign + 1, y=10, width=4, height=1 },
            { class="label", label=L("lbl_radius"), x=columns.sign, y=11, width=1, height=1 },
            { class="floatedit", name="so_circ_radio", value=state.so_circ_radio, x=columns.sign + 1, y=11, width=2, height=1 },
            { class="checkbox", name="so_circ_invert", label=L("lbl_inv"), value=state.so_circ_invert, x=columns.sign + 3, y=11, width=2, height=1 },
            { class="label", label=L("lbl_track"), x=columns.sign, y=12, width=1, height=1 },
            { class="floatedit", name="so_circ_track", value=state.so_circ_track, x=columns.sign + 1, y=12, width=2, height=1 },
            { class="checkbox", name="so_circ_delete", label=L("lbl_del"), value=state.so_circ_delete, x=columns.sign + 3, y=12, width=2, height=1 },
            { class="label", label=L("lbl_vertical_gap"), x=columns.sign, y=13, width=2, height=1 },
            { class="floatedit", name="so_vertical_gap", value=state.so_vertical_gap, x=columns.sign + 2, y=13, width=3, height=1 },
            { class="label", label=sectionTitle("title_toolbox"), x=0, y=14, width=2, height=1 },
            { class="dropdown", name="tool_action", items=menus.tool.items, value=shownChoice(menus.tool.shown, state.tool_action), x=2, y=14, width=8, height=1 },
        }
        local buttons = { L("btn_execute"), L("btn_mass_signs"), L("btn_fastsigns"), L("btn_tagops"), L("btn_config"), L("btn_help"), L("btn_cancel") }
        local b, r = aegisub.dialog.display(d, buttons)
        if not b or b == L("btn_cancel") then return end
        for k, v in pairs(r) do
            local m = dropdownMaps[k]
            state[k] = m and rawChoice(m, v) or v
        end
        r = state
        if b == L("btn_help") then
            aegisub.dialog.display({
                { class="textbox", text=helpText(), x=0, y=0, width=50, height=22 }
            }, { L("btn_ok") })
        elseif b == L("btn_mass_signs") then
            if RheaOps.Tools.massSigns(subs, sel) then return end
        elseif b == L("btn_fastsigns") then
            return RheaOps.Tools.fastSigns(subs, sel)
        elseif b == L("btn_tagops") then
            if RheaOps.Tools.tagOpsGui(subs, sel) then return end
        elseif b == L("btn_config") then
            if RheaOps.Tools.configGui() then syncMainGlobalColors() end
        elseif b == L("btn_execute") then
            local tsel = sel
            local anyRun = (r.pk_action ~= "" or r.dr_action ~= "" or r.shape_action ~= "" or r.so_action ~= "" or r.tool_action ~= "")
            if not anyRun then return end
            local function updateChainSelection(result, changed)
                if changed ~= false and type(result) == "table" then tsel = result end
            end
            if r.pk_action ~= "" then
                local perspectiveResult = RheaOps.Perspective.run(subs, tsel, {
                    mode = r.pk_action, map = r.pk_map, orgm = r.pk_orgm,
                    set_sx = r.pk_set_sx, sx = tonumber(r.pk_sx) or 100,
                    set_sy = r.pk_set_sy, sy = tonumber(r.pk_sy) or 100,
                    qscale = tonumber(r.pk_qscale) or 100,
                })
                if perspectiveResult ~= true then return end
            end
            if r.dr_action ~= "" then
                local drcfg = {
                    mask_source = r.dr_mask_source, alignment = r.dr_alignment,
                    create_layer = r.dr_create_layer, replace_mask = r.dr_replace_mask,
                    bicubic = r.dr_bicubic, use_alpha = r.dr_use_alpha,
                    alpha_value = r.dr_alpha_value, use_color = r.dr_use_color,
                    color_value = r.dr_mask_color,
                }
                if r.dr_mask_color and r.dr_mask_color ~= currentConfig.mask_color then
                    currentConfig.mask_color = r.dr_mask_color
                    RheaConfig.save()
                end
                if r.dr_action == RheaOps.Masks.actions.Save then
                    local name = Rhea.trim(r.dr_save_name or "")
                    if name ~= "" and tsel[1] then
                        local ok, err = RheaOps.Masks.saveMask(name, subs[tsel[1]].text)
                        if not ok then showMsg(tostring(err or "No se pudo guardar la máscara.")) end
                    end
                    RheaOps.Masks.saveConfig(drcfg)
                elseif r.dr_action == RheaOps.Masks.actions.Delete then
                    local name = Rhea.trim(r.dr_save_name or "")
                    if name ~= "" then
                        local ok, err = RheaOps.Masks.deleteMask(name)
                        if not ok then showMsg(tostring(err or "No se pudo eliminar la máscara.")) end
                    end
                    RheaOps.Masks.saveConfig(drcfg)
                else
                    if r.dr_action == RheaOps.Masks.actions.Create then drcfg.create_layer = true; drcfg.replace_mask = false
                    elseif r.dr_action == RheaOps.Masks.actions.Replace then drcfg.replace_mask = true end
                    local result, changed = RheaOps.Masks.run(subs, tsel, drcfg)
                    updateChainSelection(result, changed)
                end
            end
            if r.shape_action ~= "" then
                shapeConfig.write({
                    perimeter_mode = r.shape_perimeter_mode,
                    optimizer_mode = r.shape_optimizer_mode,
                    intensity = r.shape_intensity,
                    threshold = tonumber(r.shape_threshold) or shapeDefaults.threshold,
                    max_bands = tonumber(r.shape_max_bands) or shapeDefaults.max_bands,
                    show_summary = r.shape_show_summary == true,
                })
                local shapeActive, activeSelected = tonumber(active), false
                for _, index in ipairs(tsel or {}) do
                    if index == shapeActive then activeSelected = true; break end
                end
                if not activeSelected then shapeActive = tsel and tsel[1] end
                local tool = RheaOps.Registry[Rhea.Actions.Tools.Shapes]
                if not tool then return end
                local result, changed = tool.main(subs, tsel, shapeActive, {
                    action = r.shape_action,
                    perimeter_mode = r.shape_perimeter_mode,
                    mode = r.shape_optimizer_mode,
                    intensity = r.shape_intensity,
                    threshold = tonumber(r.shape_threshold) or 0,
                    max_bands = tonumber(r.shape_max_bands) or 8,
                    show_summary = r.shape_show_summary == true,
                }, RheaOps.context())
                updateChainSelection(result, changed)
            end
            if r.so_action ~= "" then
                local sop = RheaOps.Sign.actions[r.so_action]
                local result, changed = RheaOps.Sign.run(subs, tsel, {
                    op = sop, type_mode = r.so_type_mode,
                    vertical_gap = tonumber(r.so_vertical_gap) or 0,
                    circ_rot = r.so_circ_rot,
                    circ_radio = tonumber(r.so_circ_radio) or 0,
                    circ_track = tonumber(r.so_circ_track) or 0,
                    circ_invert = r.so_circ_invert,
                    circ_delete = r.so_circ_delete,
                })
                updateChainSelection(result, changed)
            end
            if r.tool_action ~= "" then
                local tool = RheaOps.Registry[r.tool_action]
                if tool then return tool.main(subs, tsel, nil, RheaOps.context()) end
            end
            return tsel, tsel and tsel[1]
        end
    end
end
function RheaOps.Tools.tagOpsGui(subs, sel)
    RheaConfig.resolve()
    if not sel or #sel == 0 then showMsg(L("err_no_selection")); return false end
    local actionItems, actionMap, actionShown = dropdownData(TagOps.actions)
    local modeItems, modeMap, modeShown = dropdownData({"Add", "Percent", "Transform"})
    local alignOrgItems, alignOrgMap, alignOrgShown = dropdownData({"Keep org", "Move org"})
    local savedAction = tagopsNormalizeAction(currentConfig.tagops_action or "Resize / transform")
    local state = {
        tagops_action = savedAction,
        tagops_amount = currentConfig.tagops_amount or 0,
        tagops_mode = currentConfig.tagops_mode or "Add",
        tagops_align_org = currentConfig.tagops_align_org or "Keep org",
        tagops_replace = currentConfig.tagops_replace ~= false,
        tagops_all_blocks = currentConfig.tagops_all_blocks or false,
        tagops_append = currentConfig.tagops_append or false,
        tagops_info = currentConfig.tagops_info or false,
    }
    for _, def in ipairs(TagOps.defs) do
        state["tagops_" .. def.key] = currentConfig["tagops_" .. def.key] or false
    end
    local d = {
        {class="label", label=L("tagops_title"), x=0, y=0, width=8, height=1},
        {class="label", label=L("lbl_action"), x=0, y=1, width=2, height=1},
        {class="dropdown", name="tagops_action", items=actionItems, value=shownChoice(actionShown, state.tagops_action), x=2, y=1, width=4, height=1},
        {class="label", label=L("lbl_org"), x=0, y=2, width=2, height=1},
        {class="dropdown", name="tagops_align_org", items=alignOrgItems, value=shownChoice(alignOrgShown, state.tagops_align_org), x=2, y=2, width=4, height=1},
        {class="label", label=L("lbl_amount"), x=0, y=3, width=2, height=1},
        {class="floatedit", name="tagops_amount", value=state.tagops_amount, x=2, y=3, width=1, height=1},
        {class="dropdown", name="tagops_mode", items=modeItems, value=shownChoice(modeShown, state.tagops_mode), x=3, y=3, width=3, height=1},
        {class="checkbox", name="tagops_replace", label=L("tagops_replace"), value=state.tagops_replace, x=0, y=4, width=6, height=1},
        {class="checkbox", name="tagops_all_blocks", label=L("tagops_read_all"), value=state.tagops_all_blocks, x=0, y=5, width=6, height=1},
        {class="checkbox", name="tagops_append", label=L("tagops_append"), value=state.tagops_append, x=0, y=6, width=6, height=1},
        {class="checkbox", name="tagops_info", label=L("tagops_show_result"), value=state.tagops_info, x=0, y=7, width=6, height=1},
    }
    for index, def in ipairs(TagOps.defs) do
        local col = (index - 1) % 6
        local row = math.floor((index - 1) / 6)
        d[#d + 1] = {class="checkbox", name="tagops_" .. def.key, label=def.label, value=state["tagops_" .. def.key], x=col, y=9 + row, width=1, height=1}
    end
    local b, r = aegisub.dialog.display(d, {L("btn_execute"), L("btn_copy_tags"), L("btn_keep_only"), L("btn_cancel")})
    if b ~= L("btn_execute") and b ~= L("btn_copy_tags") and b ~= L("btn_keep_only") then return false end
    r.tagops_action = tagopsNormalizeAction(rawChoice(actionMap, r.tagops_action))
    r.tagops_mode = rawChoice(modeMap, r.tagops_mode)
    r.tagops_align_org = rawChoice(alignOrgMap, r.tagops_align_org)
    currentConfig.tagops_action = r.tagops_action
    currentConfig.tagops_amount = r.tagops_amount
    currentConfig.tagops_mode = r.tagops_mode
    currentConfig.tagops_align_org = r.tagops_align_org
    currentConfig.tagops_replace = r.tagops_replace
    currentConfig.tagops_all_blocks = r.tagops_all_blocks
    currentConfig.tagops_append = r.tagops_append
    currentConfig.tagops_info = r.tagops_info
    local selected = {}
    for _, def in ipairs(TagOps.defs) do
        local enabled = r["tagops_" .. def.key] or false
        currentConfig["tagops_" .. def.key] = enabled
        if enabled then selected[def.key] = true end
    end
    RheaConfig.save()
    local opts = {
        selected = selected,
        amount = r.tagops_amount,
        mode = r.tagops_mode,
        align_org = r.tagops_align_org,
        replace = r.tagops_replace,
        all_blocks = r.tagops_all_blocks,
        append = r.tagops_append,
        info = r.tagops_info,
    }
    local applied = false
    if b == L("btn_copy_tags") then
        applied = TagOps.opCopy(subs, sel, opts)
    elseif b == L("btn_keep_only") then
        applied = TagOps.opKeepOnly(subs, sel, opts)
    elseif r.tagops_action == "Resize / transform" then
        applied = TagOps.opAdjust(subs, sel, opts)
    elseif r.tagops_action == "Pos Align" then
        applied = TagOps.opPosAlign(subs, sel, opts)
    end
    return applied == true
end
function RheaOps.Tools.configGui()
    RheaConfig.resolve()
    local langItems, langMap, langShown = dropdownData({"en", "es", "pt"})
    local state = Functional.table.union(currentConfig, defaultConfig)
    local d = {
        {class="label", label=L("btn_config"), x=0, y=0, width=8, height=1},
        {class="label", label=L("lbl_language"), x=0, y=1, width=2, height=1},
        {class="dropdown", name="language", items=langItems, value=shownChoice(langShown, state.language), x=2, y=1, width=2, height=1},
        {class="label", label=sectionTitle("title_colorbar"), x=0, y=2, width=4, height=1},
        {class="label", label=L("lbl_mask"), x=0, y=3, width=1, height=1},
        {class="color", name="mask_color", value=state.mask_color, x=1, y=3, width=1, height=1},
        {class="label", label=L("btn_fastsigns"), x=0, y=4, width=8, height=1},
        {class="label", label=L("lbl_box"), x=0, y=5, width=1, height=1},
        {class="color", name="fastsign_box_color", value=state.fastsign_box_color, x=1, y=5, width=1, height=1},
        {class="label", label=L("lbl_text"), x=2, y=5, width=1, height=1},
        {class="coloralpha", name="fastsign_text_color", value=state.fastsign_text_color, x=3, y=5, width=1, height=1},
        {class="label", label=L("lbl_glow"), x=4, y=5, width=1, height=1},
        {class="color", name="fastsign_glow_color", value=state.fastsign_glow_color, x=5, y=5, width=1, height=1},
        {class="label", label=L("lbl_alpha"), x=0, y=6, width=2, height=1},
        {class="edit", name="fastsign_box_alpha", value=state.fastsign_box_alpha, x=2, y=6, width=2, height=1},
        {class="label", label=L("lbl_glow") .. " A", x=4, y=6, width=2, height=1},
        {class="edit", name="fastsign_glow_alpha", value=state.fastsign_glow_alpha, x=6, y=6, width=2, height=1},
        {class="label", label=L("lbl_fade"), x=8, y=6, width=2, height=1},
        {class="intedit", name="fastsign_fade_ms", value=state.fastsign_fade_ms, min=0, x=10, y=6, width=3, height=1},
        {class="label", label=L("lbl_pad_x"), x=0, y=7, width=2, height=1},
        {class="intedit", name="fastsign_margin_h", value=state.fastsign_margin_h, min=0, x=2, y=7, width=3, height=1},
        {class="label", label=L("lbl_pad_y"), x=5, y=7, width=2, height=1},
        {class="intedit", name="fastsign_margin_v", value=state.fastsign_margin_v, min=0, x=7, y=7, width=3, height=1},
        {class="label", label=L("lbl_top"), x=10, y=7, width=2, height=1},
        {class="intedit", name="fastsign_top_offset", value=state.fastsign_top_offset, min=0, x=12, y=7, width=3, height=1},
        {class="label", label=L("lbl_gap"), x=0, y=8, width=2, height=1},
        {class="intedit", name="fastsign_horz_gap", value=state.fastsign_horz_gap, min=0, x=2, y=8, width=3, height=1},
        {class="label", label=L("lbl_max_width"), x=5, y=8, width=2, height=1},
        {class="intedit", name="fastsign_max_width", value=state.fastsign_max_width, min=10, max=100, x=7, y=8, width=3, height=1},
        {class="label", label=L("lbl_box_blur"), x=10, y=8, width=3, height=1},
        {class="floatedit", name="fastsign_box_blur", value=state.fastsign_box_blur, min=0, x=13, y=8, width=3, height=1},
        {class="label", label=L("lbl_glow_border"), x=0, y=9, width=3, height=1},
        {class="floatedit", name="fastsign_glow_border", value=state.fastsign_glow_border, min=0, x=3, y=9, width=3, height=1},
        {class="label", label=L("lbl_glow_blur"), x=6, y=9, width=3, height=1},
        {class="floatedit", name="fastsign_glow_blur", value=state.fastsign_glow_blur, min=0, x=9, y=9, width=3, height=1},
        {class="label", label=L("lbl_text_blur"), x=0, y=10, width=3, height=1},
        {class="floatedit", name="fastsign_text_blur", value=state.fastsign_text_blur, min=0, x=3, y=10, width=3, height=1},
    }
    local b, r = aegisub.dialog.display(d, {L("btn_save"), L("btn_cancel")})
    if b ~= L("btn_save") then return false end
    r.language = rawChoice(langMap, r.language)
    for key in pairs(defaultConfig) do
        if r[key] ~= nil then currentConfig[key] = r[key] end
    end
    currentLang = currentConfig.language or currentLang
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
        RheaConfig.resolve()
        if not sel or #sel == 0 then showMsg(L("err_no_selection")); return end
        local tool = RheaOps.Registry[name]
        if tool then return tool.main(subs, sel, active, RheaOps.context()) end
    end
end
function Rhea.Macros.fade(action)
    return function(subs, sel)
        RheaConfig.resolve()
        if not sel or #sel == 0 then showMsg(L("err_no_selection")); return end
        local tool = RheaOps.Registry[Rhea.Actions.Tools.Fades]
        if tool and type(tool.run) == "function" then
            return tool.run(subs, sel, action, RheaOps.context())
        end
    end
end
function Rhea.Macros.shapes(action)
    return function(subs, sel, active)
        RheaConfig.resolve()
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
    [Rhea.Macros.hotkeyPath("Frame Fades and Cleanup/In")] = Rhea.Macros.hotkeyPath("Frame Fades/In"),
    [Rhea.Macros.hotkeyPath("Frame Fades and Cleanup/Out")] = Rhea.Macros.hotkeyPath("Frame Fades/Out"),
    [Rhea.Macros.hotkeyPath("Frame Fades and Cleanup/Clean")] = Rhea.Macros.hotkeyPath("Frame Fades/Clean"),

    [Rhea.Macros.hotkeyPath("TagOps")] = Rhea.Macros.hotkeyPath("Tag Editor"),
    [Rhea.Macros.hotkeyPath("Fast Fades")] = Rhea.Macros.hotkeyPath("Frame Fades"),
    [Rhea.Macros.hotkeyPath("Fast Signs")] = Rhea.Macros.hotkeyPath("Sign Builder"),
    [Rhea.Macros.hotkeyPath("Tools/Frame Changes")] = Rhea.Macros.hotkeyPath("Tools/Split at Visual Changes"),
    [Rhea.Macros.hotkeyPath("Shapes/Unify Positions")] = Rhea.Macros.hotkeyPath("Shapes/Unify Drawing Pivots"),
    [Rhea.Macros.hotkeyPath("Fast Fades/In")] = Rhea.Macros.hotkeyPath("Frame Fades/In"),
    [Rhea.Macros.hotkeyPath("Fast Fades/Out")] = Rhea.Macros.hotkeyPath("Frame Fades/Out"),
    [Rhea.Macros.hotkeyPath("Fast Fades/Clean")] = Rhea.Macros.hotkeyPath("Frame Fades/Clean"),
})

KiteUI.actions.rename("kite.ChronoSuite", {
    [": Kite Hotkeys :/Chrono Suite/After Effects Keyframes"] = Rhea.Macros.hotkeyPath("Tools/After Effects Keyframes"),
    ["Chrono Suite/Tools/After Effects Keyframes"] = Rhea.Macros.hotkeyPath("Tools/After Effects Keyframes"),
    [": Kite Hotkeys :/Chrono Suite/AE Export"] = Rhea.Macros.hotkeyPath("Tools/After Effects Keyframes"),
    ["Chrono Suite/Tools/AE Export"] = Rhea.Macros.hotkeyPath("Tools/After Effects Keyframes"),
}, script_namespace)

local rheaMacros = {
    { Rhea.Macros.hotkeyPath("Tools/After Effects Keyframes"), "Export After Effects keyframe data", Rhea.Macros.tool(Rhea.Actions.Tools.AEKeyframes) },
    { Rhea.Macros.hotkeyPath("Tools/Split at Visual Changes"), "Split a line at visual changes in a video region", Rhea.Macros.tool(Rhea.Actions.Tools.FrameChanges) },
    { Rhea.Macros.hotkeyPath("Tools/Style to Tags"), "Convert style values to override tags", Rhea.Macros.tool(Rhea.Actions.Tools.StyleTags) },
    { Rhea.Macros.hotkeyPath("Tools/Remove Redundant Zero Tags"), "Remove harmless zero overrides from selected lines", Rhea.Macros.tool(Rhea.Actions.Tools.ZeroTags) },
    { Rhea.Macros.path(""), script_description, RheaOps.Tools.main },
    { Rhea.Macros.hotkeyPath("Tag Editor"), "Tag operations", RheaOps.Tools.tagOpsGui },
    { Rhea.Macros.hotkeyPath("Sign Builder"), "Generate fast signs", RheaOps.Tools.fastSigns },
    { Rhea.Macros.hotkeyPath("Signs Editor"), "Edit repeated sign text", RheaOps.Tools.massSigns },
    { Rhea.Macros.hotkeyPath("Shapes/Simplify Drawing"), "Reduce nearly straight drawing segments with bounded deviation", Rhea.Macros.shapes(Rhea.Actions.Shapes.Simplify) },
    { Rhea.Macros.hotkeyPath("Shapes/Unify Drawing Pivots"), "Unify ASS drawing pivots", Rhea.Macros.shapes(Rhea.Actions.Shapes.Unify) },
    { Rhea.Macros.hotkeyPath("Shapes/Place on Perimeter"), "Repeat multilayer shapes along a perimeter", Rhea.Macros.shapes(Rhea.Actions.Shapes.Perimeter) },
    { Rhea.Macros.hotkeyPath("Shapes/Shape Color Optimizer"), "Optimize drawing colors", Rhea.Macros.shapes(Rhea.Actions.Shapes.Optimize) },
    { Rhea.Macros.hotkeyPath("Font Manager"), "Manage fonts and styles", Rhea.Macros.tool(Rhea.Actions.Tools.FontStyles) },
    { Rhea.Macros.hotkeyPath("Frame Fades"), "Open frame fades and continuous cleanup", Rhea.Macros.tool(Rhea.Actions.Tools.Fades) },
    { Rhea.Macros.hotkeyPath("Frame Fades/In"), "Set fade in from the current frame", Rhea.Macros.fade(Rhea.Actions.Fades.In) },
    { Rhea.Macros.hotkeyPath("Frame Fades/Out"), "Set fade out from the current frame", Rhea.Macros.fade(Rhea.Actions.Fades.Out) },
    { Rhea.Macros.hotkeyPath("Frame Fades/Clean"), "Clean continuous fades", Rhea.Macros.fade(Rhea.Actions.Fades.Clean) },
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
