initializeScript = ->
  package.preload["Yutils"] or= -> require "tstools.Yutils"

  export script_name = "Obake"
  export script_description = "Edit ASS tags, build transitions and split animated lines."
  export script_author = "Kiterow"
  export script_namespace = "kite.Obake"
  export script_version = "0.5.0"

  Obake = {
    Foundation: {}
    Tags: {}
    Selection: {}
    Lines: {}
    Operations: {}
    FX: {
      handlers: {}
      specs: {
        {name: "Blur In", label_es: "Desenfoque de entrada", handler: "blur_in"}
        {name: "Blur Out", label_es: "Desenfoque de salida", handler: "blur_out"}
        {name: "Fade In", label_es: "Fundido de entrada", handler: "fade_in"}
        {name: "Fade Out", label_es: "Fundido de salida", handler: "fade_out"}
        {name: "Scale Up", label_es: "Aumentar escala", handler: "scale_up"}
        {name: "Scale Down", label_es: "Reducir escala", handler: "scale_down"}
        {name: "Pop In", label_es: "Pop de entrada", handler: "pop_in"}
        {name: "Pop Out", label_es: "Pop de salida", handler: "pop_out"}
        {name: "Color Flash", label_es: "Flash de color", handler: "color_flash"}
        {name: "Color Pulse", label_es: "Pulso de color", handler: "color_pulse"}
        {name: "To Color (frame)", label_es: "A color (fotograma)", handler: "to_color_frame"}
        {name: "To Style (frame)", label_es: "A estilo (fotograma)", handler: "to_style_frame", needs_styles: true}
        {name: "Border Pulse", label_es: "Pulso de borde", handler: "border_pulse"}
        {name: "Glow Pulse", label_es: "Pulso de brillo", handler: "glow_pulse"}
        {name: "Shake V", label_es: "Sacudida V", handler: "shake_v"}
        {name: "Shake H", label_es: "Sacudida H", handler: "shake_h"}
        {name: "Shake XY", label_es: "Sacudida XY", handler: "shake_xy"}
        {name: "Wobble (frz)", label_es: "Tambaleo (frz)", handler: "wobble"}
        {name: "Glitch", label_es: "Glitch", handler: "glitch", needs_random: true}
        {name: "Dramatic Pulse", label_es: "Pulso dramático", handler: "dramatic_pulse", output: "lines"}
        {name: "Flashback (fad)", label_es: "Flashback (fad)", handler: "flashback"}
        {name: "Split Line", label_es: "dividir línea", handler: "split_line", output: "lines"}
        {name: "Split Line Fad", label_es: "dividir línea con fad", handler: "split_line_fad", output: "lines"}
        {name: "Split Title", label_es: "dividir título", handler: "split_title", output: "lines"}
      }
      by_name: {}
      by_label_es: {}
    }
    StylePresets: {
      handlers: {}
      specs: {
        {name: "Decompose (Fill + Border)", label_es: "Separar relleno + borde", handler: "decompose"}
        {name: "Blur + Glow", label_es: "Blur + glow", handler: "blur_glow"}
        {name: "Shadtrick (Shadow Layer)", label_en: "Contour Shadow", label_es: "Sombra de contorno", handler: "shadtrick"}
        {name: "Double Border Blur", label_es: "Doble borde con blur", handler: "double_border_blur"}
        {name: "Clean Layers (Flatten)", label_es: "Limpiar capas", handler: "clean_layers"}
        {name: "Shadow Trick", label_es: "Shadow Trick", handler: "shadow_trick"}
      }
      by_name: {}
      by_label_es: {}
    }
  }
  local ASS, AMLine, KiteCore, LineOps

  DependencyControl = require "l0.DependencyControl"
  depctrl = DependencyControl{
    feed: "https://raw.githubusercontent.com/Kiterowx/Kite-Aegisub-Scripts/main/DependencyControl.json"
    {
      {"tstools.Yutils", version: "1.0.0", feed: "https://raw.githubusercontent.com/TypesettingTools/Yutils/master/DependencyControl.json"}
      {"l0.ASSFoundation", version: "0.5.0", url: "https://github.com/TypesettingTools/ASSFoundation",
        feed: "https://raw.githubusercontent.com/TypesettingTools/ASSFoundation/master/DependencyControl.json"}
      {"a-mo.Line", version: "1.5.3", url: "https://github.com/TypesettingTools/Aegisub-Motion",
        feed: "https://raw.githubusercontent.com/TypesettingTools/Aegisub-Motion/DepCtrl/DependencyControl.json"}
      {"kite.Core", version: "2.1.0", url: "https://github.com/Kiterowx/Kite-Aegisub-Scripts",
        feed: "https://raw.githubusercontent.com/Kiterowx/Kite-Aegisub-Scripts/main/DependencyControl.json"}
      {"kite.UI", version: "2.0.5", url: "https://github.com/Kiterowx/Kite-Aegisub-Scripts",
        feed: "https://raw.githubusercontent.com/Kiterowx/Kite-Aegisub-Scripts/main/DependencyControl.json"}
      {"kite.AssContext", version: "2.1.0", feed: "https://raw.githubusercontent.com/Kiterowx/Kite-Aegisub-Scripts/main/DependencyControl.json"}
      {"arch.Perspective", version: "1.2.1", feed: "https://raw.githubusercontent.com/TypesettingTools/arch1t3cht-Aegisub-Scripts/main/DependencyControl.json"}
      {"kite.ShapeOptimizer", version: "2.0.2", feed: "https://raw.githubusercontent.com/Kiterowx/Kite-Aegisub-Scripts/main/DependencyControl.json"}
    }
  }
  Yutils, ASS, AMLine, KiteCore, Obake.UI, AssContext, Perspective, ShapeOptimizer = depctrl\requireModules!
  Drawing = ShapeOptimizer.AssDrawing
  LineOps = KiteCore.LineOps
  Color = AssContext.Color

  Obake.ConfigHandler = (interface, fileName, _has_sections, version) ->
    storage = switch fileName
      when "kite-gunfight.json" then "gunfight"
      when "kite-obake-zigzag.json" then "zigzag"
      else "language"
    Obake.UI.dialogHandler interface, script_namespace, version, {
      {path: "?user/" .. fileName, format: "json_sections", section: "main", target: storage}
    }, {main: storage}

  CONSTANTS = {
    HOTKEY_MENU_ROOT: ": Kite Hotkeys :"
    HOTKEY_MENU_SCRIPT: "Obake"
    CONFIG_FILE: "kite-obake.json"
    DEFAULT_LANGUAGE: "en"
    MAX_FORMAT_DECIMALS: 8
    MAX_RANDOM_SEED: 999999999
    RNG_CLOCK_SCALE: 1000000
    CHAIN_PAGE_ROWS: 8
    SHAKE_ORIGIN_DISTANCE: 1500
    SPLIT_FADE_IN_MS: 250
    RNG_MODULUS: 2147483647
    RNG_MULTIPLIER: 48271
  }
  current_language = CONSTANTS.DEFAULT_LANGUAGE
  languageConfigHandler = nil

  OPERATIONS = {
    "Apply chain"
    "Retime transforms"
    "In-Out tags"
    "Gunfight of Tags"
    "ZigZag lines"
    "Animation FX"
    "Border layers"
    "Color preset"
    "Transform Splitter"
    "Tag Editor"
  }

  operationLabels = {
    en: {
      ["Apply chain"]: "build t() chain"
      ["Retime transforms"]: "retime t() tags"
      ["In-Out tags"]: "create in/out t() tags"
      ["Gunfight of Tags"]: "randomize numeric tags / FBF"
      ["ZigZag lines"]: "alternate selected lines by frames"
      ["Animation FX"]: "apply animation presets"
      ["Border layers"]: "create border layers"
      ["Color preset"]: "apply color-layer preset"
      ["Transform Splitter"]: "Transform Splitter"
      ["Tag Editor"]: "Tag Editor"
    }
    es: {
      ["Apply chain"]: "crear una cadena de t()"
      ["Retime transforms"]: "recalcular tiempos de t()"
      ["In-Out tags"]: "preparar o unir extremos con t()"
      ["Gunfight of Tags"]: "variar etiquetas numéricas / FBF"
      ["ZigZag lines"]: "alternar líneas por fotogramas"
      ["Animation FX"]: "aplicar efectos de animación"
      ["Border layers"]: "crear capas de borde"
      ["Color preset"]: "crear capas de color"
      ["Transform Splitter"]: "Divisor de transformaciones"
      ["Tag Editor"]: "Editor de etiquetas"
    }
  }

  actionHelp = {
    en: {
      ["Apply chain"]: "Builds one or more transform segments and injects them in the first override block. Add+ and Rem- control the number of keyframes. In manual mode, the first row is the initial state and each later row becomes one timed \\t()."
      ["Retime transforms"]: "Obake uses the largest positive end time in the \\t tags to scale the animation to the current line duration. It does not store the previous duration. This removes any pause after the last transform."
      ["Transform Splitter"]: "Place the video cursor inside each selected line. The current frame starts the second part. Transforms, moves and fades continue at their original speed. Each line needs a \\t tag."
      ["Tag Editor"]: "Copy or filter tags, adjust values, create transforms or align positions to the first line."
      ["In-Out tags"]: "With a video open, select one line to sample its first and last frames. A one-frame line gives one sample. To create a transition, select two lines with the same Effect. Use a different Effect for each pair. Obake comments the sources."
      ["Gunfight of Tags"]: "Vary the selected tag values. One line produces a frame sequence. With multiple lines, keep the existing timing or split each line separately."
      ["ZigZag lines"]: "Cycle through the selected lines every N frames, from the earliest start to the latest end."
      ["Animation FX"]: "Choose an effect for the selected lines. Some effects use the current frame or the second karaoke cue."
      ["Border layers"]: "Create up to four outlines. Widths B1 to B4 add up, with the fill on top."
      ["Color preset"]: "Shadow Trick fills the shadow behind the text. Contour Shadow keeps just the outline. Other presets separate the fill and outline, add glow or a double border, or flatten layers."
    }
    es: {
      ["Apply chain"]: "Agrega transformaciones al primer bloque de etiquetas. Usa Add+ o Rem- para añadir o quitar filas. En modo manual, la primera fila fija el estado inicial y cada fila siguiente crea una transformación."
      ["Retime transforms"]: "Obake usa el mayor tiempo final positivo de las etiquetas \\t para ajustar la animación a la duración actual de la línea. No guarda la duración anterior. Si había una pausa al final, se pierde."
      ["Transform Splitter"]: "Coloca el cursor del video dentro de todas las líneas seleccionadas. El fotograma activo inicia el segundo tramo. Las transformaciones, los movimientos y los fundidos conservan su ritmo. Cada línea debe tener una etiqueta \\t."
      ["Tag Editor"]: "Copia o filtra etiquetas, ajusta valores, crea transformaciones o alinea posiciones con la primera línea."
      ["In-Out tags"]: "Abre el video y selecciona una línea para extraer el primer y el último fotograma. Si dura un solo fotograma, obtienes una muestra. Para crear una transición, selecciona dos líneas con el mismo valor en Efecto. Usa un valor distinto para cada par. Obake comenta las líneas de origen."
      ["Gunfight of Tags"]: "Varía los valores de las etiquetas elegidas. Con una línea, crea una secuencia por fotogramas. Con varias, puedes conservar sus tiempos o dividir cada línea por separado."
      ["ZigZag lines"]: "Alterna las líneas cada N fotogramas, desde el primer inicio hasta el último fin."
      ["Animation FX"]: "Elige un efecto para las líneas seleccionadas. Algunos usan el fotograma activo o la segunda marca de karaoke."
      ["Border layers"]: "Crea hasta cuatro bordes. Los grosores de B1 a B4 se suman y el relleno queda encima."
      ["Color preset"]: "Shadow Trick rellena la sombra detrás del texto. Sombra de contorno deja el centro hueco. Los demás ajustes separan relleno y borde, añaden brillo o doble borde, o aplanan las capas."
    }
  }

  fxItems = {""}
  for spec in *Obake.FX.specs
    Obake.FX.by_name[spec.name] = spec
    Obake.FX.by_label_es[spec.label_es] = spec if spec.label_es
    fxItems[#fxItems + 1] = spec.name

  LANG = {
    en: {
      run: "Execute"
      help: "Help"
      cancel: "Cancel"
      close: "Close"
      apply: "Execute"
      reset: "Reset"
      language: "Español"
      action: "Action:"
      time_unit: "Time unit:"
      strip_existing_t: "Strip existing \\t"
      shape: "Shape:"
      value: "Value:"
      accel: "Accel"
      delay: "Delay:"
      time: "T"
      tags: "Tags"
      common_tags: "Common tags"
      color1: "Color 1:"
      color2: "Color 2:"
      step_ms: "Step ms:"
      amount: "Amount:"
      preset: "Preset:"
      select_action: "Select an action and press Execute."
      no_transform_chain: "No transform chain was applied."
      no_border_layers: "No border layers were created."
      no_color_preset: "No color preset was applied."
      no_fx_preset: "Select an FX preset."
      no_lines_changed: "No lines were changed."
      no_t_ret: "No timed \\t() tags were retimed."
      no_numeric_tags: "No numeric override tags were found."
      select_gun_tag: "Select at least one tag."
      gun_report: "Values changed: %d\nSource lines: %d\nSeed: %d"
      gun_frames: "Each selected line covers one frame."
      gun_produced: "FBF lines created: %d"
      gun_skipped: "Unchanged lines: %d"
      gun_no_change: "No selected numeric tags were changed."
      fbf_period: "FBF period:"
      selection_as_fbf_unit: "Count selection as FBF unit"
      missing_style: "The line style is missing."
      pair_body: "Make the inline tags match before merging the two lines."
      pair_fields: "Use matching values for %s."
      pair_timed: "Resolve or remove these tags before merging: %s."
      pair_inline_fad: "Put \\fad in the leading override block."
      pair_fixed: "These static tags must match: %s."
      pair_fad: "Use two nonnegative durations in \\fad."
      pair_placement: "Use either \\pos or \\move on each line."
      pair_clips: "Keep either \\clip or \\iclip on each line."
      pair_clip_kind: "Use the same clip type at both ends."
      pair_vector: "Keep vector paths identical or use two rectangular clips."
      pair_rectangle: "A rectangular clip needs four numeric coordinates."
      pair_motion: "Check the arguments of \\pos and \\move."
      pair_position: "Set both positions explicitly or inherit both from the style."
      shake_rotation: "Shake needs an unrotated line without style resets."
      need_split: "Place | at the break and select a frame inside the line, or use two karaoke cues."
      mismatch_tags: "Use explicit values at both ends and put style resets before the other tags."
      outside: "Select a frame inside the line."
      tag_replace: "Replace matching tags"
      tag_all: "Read all source blocks"
      tag_append: "Append inside first block"
      tag_info: "Show result"
      tag_selected: "Select at least one tag."
      tag_two: "Select at least two dialogue lines."
      tag_number: "Enter a number other than zero."
      tag_plane: "Cannot preserve the perspective on line %d. Check the geometry and scale."
      tag_changes: "Changed lines: %d"
      tag_copy: "Copied tags: "
      tag_position: "Cannot resolve the position of line %d."
      not_applied: "No changes were saved. "
      invalid_t: "Check the transform times, acceleration and tags."
      invalid_cut: "Choose a frame inside each selected line with a transform. Karaoke and nested transforms cannot be split."
      frame_api_missing: "Open a video and check the frame times for the selected lines."
      no_fbf_slices: "The line covers no frames."
      zigzag_period: "Frames:"
      zigzag_need_lines: "Select at least two dialogue lines."
      zigzag_created: "Lines created with ZigZag: %d"
      use_line1: "Use line 1"
      use_line2: "Use line 2"
      choose_text: "The two lines have different text. Which text should be kept?"
      in_out_need_pairs: "Select one line or pairs with matching Effect values."
      in_out_bad_pairs: "Each Effect must identify exactly two selected dialogue lines. Invalid groups: %s."
      in_out_created: "Transitions created: %d."
      line: "Line"
      zero_duration: "zero duration."
      transform_s: "transforms."
    }
    es: {
      ["Manual keyframes"]: "Fotogramas clave manuales"
      ["Once (one-way)"]: "Una vez"
      ["Out and back"]: "Ida y vuelta"
      ["Yoyo (N cycles)"]: "Yoyo (N ciclos)"
      ["Pulse (ms)"]: "Pulso (ms)"
      ["Steps (N)"]: "Pasos (N)"
      ["No delay"]: "Sin retardo"
      ["ms from start"]: "ms desde inicio"
      ["Current frame"]: "Fotograma actual"
      ["Percent (%)"]: "Porcentaje (%)"
      ["Percent"]: "Porcentaje"
      run: "Ejecutar"
      help: "Ayuda"
      cancel: "Cancelar"
      close: "Cerrar"
      apply: "Ejecutar"
      reset: "Restablecer"
      language: "English"
      action: "Acción:"
      time_unit: "Unidad:"
      strip_existing_t: "Quitar \\t existentes"
      shape: "Forma:"
      value: "Valor:"
      accel: "Acel."
      delay: "Retardo:"
      time: "T"
      tags: "Etiquetas"
      common_tags: "Etiquetas comunes"
      color1: "Color 1:"
      color2: "Color 2:"
      step_ms: "Paso (ms):"
      amount: "Cantidad:"
      preset: "Ajuste:"
      select_action: "Selecciona una acción y pulsa Ejecutar."
      no_transform_chain: "No se aplicó ninguna cadena de transformaciones."
      no_border_layers: "No se crearon capas de borde."
      no_color_preset: "No se aplicó ningún ajuste de color."
      no_fx_preset: "Selecciona un ajuste de FX."
      ["Copy Tags"]: "Copiar etiquetas"
      ["Keep Only"]: "Conservar solo"
      ["Pos Align"]: "Alinear posiciones"
      ["Resize / transform"]: "Ajustar / transformar"
      ["Keep org"]: "Conservar org"
      ["Move org"]: "Mover org"
      ["Add"]: "Sumar"
      ["Transform"]: "Transformar"
      missing_style: "Falta el estilo de la línea."
      pair_body: "Iguala las etiquetas intermedias antes de unir las dos líneas."
      pair_fields: "Usa los mismos valores en %s."
      pair_timed: "Aplica o quita estas etiquetas antes de unir las líneas: %s."
      pair_inline_fad: "Coloca \\fad en el bloque inicial."
      pair_fixed: "Estas etiquetas fijas deben coincidir: %s."
      pair_fad: "Usa dos duraciones iguales a cero o mayores en \\fad."
      pair_placement: "Usa solo \\pos o \\move en cada línea."
      pair_clips: "Deja solo \\clip o \\iclip en cada línea."
      pair_clip_kind: "Usa el mismo tipo de clip en ambos extremos."
      pair_vector: "Usa el mismo trazado vectorial o dos clips rectangulares."
      pair_rectangle: "El clip rectangular necesita cuatro coordenadas numéricas."
      pair_motion: "Revisa los valores de \\pos y \\move."
      pair_position: "Define las dos posiciones o deja que ambas usen el estilo."
      shake_rotation: "Shake necesita una línea sin rotación ni cambios de estilo con \\r."
      need_split: "Pon | en el punto de separación y elige un fotograma interior de la línea, o usa dos marcas de karaoke."
      mismatch_tags: "Especifica los valores en ambos extremos y coloca \\r antes de las demás etiquetas."
      outside: "Selecciona un fotograma dentro de la línea."
      no_numeric_tags: "La selección no contiene etiquetas con valores numéricos."
      select_gun_tag: "Selecciona al menos una etiqueta."
      gun_report: "Valores modificados: %d\nLíneas de origen: %d\nSemilla: %d"
      gun_frames: "Cada línea seleccionada ocupa un fotograma."
      gun_produced: "Líneas FBF creadas: %d"
      gun_skipped: "Líneas sin cambios: %d"
      gun_no_change: "Los valores elegidos no cambiaron."
      fbf_period: "Período FBF:"
      selection_as_fbf_unit: "Usar la selección como secuencia FBF"
      zigzag_period: "Fotogramas:"
      zigzag_created: "Líneas creadas con ZigZag: %d"
      zigzag_need_lines: "Selecciona al menos dos líneas de diálogo."
      ["Min"]: "Mín."
      ["Max"]: "Máx."
      ["Step"]: "Paso"
      ["Seed"]: "Semilla"
      ["Link"]: "Vínculo"
      ["All"]: "Todas"
      ["Clear"]: "Ninguna"
      ["Times"]: "Tiempos"
      ["Report"]: "Informe"
      ["Each value"]: "Cada valor"
      ["Same per tag"]: "Por etiqueta"
      ["Same per line"]: "Por línea"
      ["Axis per line"]: "Por eje y línea"
      ["Axis per tag"]: "Por eje y etiqueta"
      ["Scalar/discrete"]: "Escalares y discretos"
      ["X coords"]: "Eje X"
      ["Y coords"]: "Eje Y"
      ["Inside \\t"]: "Dentro de \\t"
      ["\\t args"]: "Parámetros de \\t"
      ["{*} blocks"]: "Bloques {*}"
      ["Clamp >=0"]: "Mínimo 0"
      ["Discrete safe"]: "Proteger enteros"
      ["Tags in the selection and their counts"]: "Etiquetas de la selección y número de apariciones"
      tag_replace: "Reemplazar etiquetas equivalentes"
      tag_all: "Leer todos los bloques de origen"
      tag_append: "Añadir al final del primer bloque"
      tag_info: "Mostrar resultado"
      tag_selected: "Selecciona al menos una etiqueta."
      tag_two: "Selecciona al menos dos líneas de diálogo."
      tag_number: "Escribe un número distinto de cero."
      tag_plane: "No se pudo conservar la perspectiva en la línea %d. Revisa la geometría y la escala."
      tag_changes: "Líneas modificadas: %d"
      tag_copy: "Etiquetas copiadas: "
      tag_position: "No se pudo calcular la posición de la línea %d."
      not_applied: "No se guardaron los cambios. "
      invalid_t: "Revisa los tiempos, la aceleración y las etiquetas de la transformación."
      invalid_cut: "Elige un fotograma interior de cada línea con transformaciones. No se admiten karaoke ni transformaciones anidadas."
      frame_api_missing: "Abre un video con tiempos de fotograma válidos."
      no_fbf_slices: "La línea no ocupa ningún fotograma."
      no_lines_changed: "No se modificó ninguna línea."
      no_t_ret: "No se recalculó ningún \\t() con tiempo."
      use_line1: "Usar línea 1"
      use_line2: "Usar línea 2"
      choose_text: "Las dos líneas tienen texto distinto. ¿Qué texto quieres conservar?"
      in_out_need_pairs: "Elige una línea o pares con el mismo valor en Efecto."
      in_out_bad_pairs: "Cada grupo de Efecto debe tener dos líneas. Revisa estos grupos: %s."
      in_out_created: "Transiciones creadas: %d."
      line: "Línea"
      zero_duration: "duración cero."
      transform_s: "transformaciones."
    }
  }

  chainShapes = {
    "Manual keyframes"
    "Once (one-way)"
    "Out and back"
    "Yoyo (N cycles)"
    "Pulse (ms)"
    "Steps (N)"
  }

  delayModes = {
    "No delay"
    "ms from start"
    "Current frame"
    "Percent (%)"
  }

  timeUnits = {"Percent", "ms from start"}

  CAL_PRESETS = {}
  for spec in *Obake.StylePresets.specs
    Obake.StylePresets.by_name[spec.name] = spec
    Obake.StylePresets.by_label_es[spec.label_es] = spec if spec.label_es
    Obake.StylePresets.by_name[spec.label_en] = spec if spec.label_en
    CAL_PRESETS[#CAL_PRESETS + 1] = spec.name
  Obake.StylePresets.by_label_es.Shadtrick = Obake.StylePresets.by_name[CAL_PRESETS[3]]

  commonTags = {
    "\\fscx100\\fscy100"
    "\\fs50"
    "\\fsp0"
    "\\bord1"
    "\\shad1"
    "\\blur1"
    "\\be1"
    "\\frz0"
    "\\frx0"
    "\\fry0"
    "\\fax0"
    "\\fay0"
    "\\alpha&H00&"
    "\\c&HFFFFFF&"
    "\\3c&H000000&"
    "\\4c&H000000&"
  }

  CHAIN_DIALOG_W = 24
  commonTagColumns = 4
  COMMON_TAG_W = CHAIN_DIALOG_W / commonTagColumns

  DEFAULTS = {
    operation: "Apply chain"
    time_unit: "Percent"
    chain_shape: "Manual keyframes"
    strip_existing: true
    use_accel: false
    accel: 1.0
    shape_val: 3
    delay_mode: "No delay"
    delay_val: 0
    fx_preset: ""
    fx_step_ms: 50
    fx_amount: 0.12
    fx_color: "#FFCC00"
    fx_color2: "#00CCFF"
    cal_preset: CAL_PRESETS[1]
    bord1: 2
    bord2: 4
    bord3: 0
    bord4: 0
    use_bord1: true
    use_bord2: false
    use_bord3: false
    use_bord4: false
    color1: "#FFFFFF"
    color2: "#000000"
    color3: "#FF0000"
    color4: "#00FF00"
  }

  gunConfigFile = "kite-gunfight.json"
  gunConfigVersion = "1.0.0"
  zigzagConfigFile = "kite-obake-zigzag.json"

  GUN_RANDOM_SCOPES = {
    "Each value"
    "Same per tag"
    "Same per line"
    "Axis per tag"
    "Axis per line"
  }

  gunTagDefs = {
    {key: "pos", label: "pos", names: {"pos"}}
    {key: "move", label: "move", names: {"move"}}
    {key: "org", label: "org", names: {"org"}}
    {key: "clip", label: "clip", names: {"clip"}}
    {key: "iclip", label: "iclip", names: {"iclip"}}
    {key: "fad", label: "fad", names: {"fad"}}
    {key: "fade", label: "fade", names: {"fade"}}
    {key: "t", label: "t args", names: {"t"}}
    {key: "an", label: "an", names: {"an"}}
    {key: "a", label: "a", names: {"a"}}
    {key: "q", label: "q", names: {"q"}}
    {key: "fs", label: "fs", names: {"fs"}}
    {key: "fsp", label: "fsp", names: {"fsp"}}
    {key: "fscx", label: "fscx", names: {"fscx"}}
    {key: "fscy", label: "fscy", names: {"fscy"}}
    {key: "frz", label: "frz/fr", names: {"frz", "fr"}}
    {key: "frx", label: "frx", names: {"frx"}}
    {key: "fry", label: "fry", names: {"fry"}}
    {key: "fax", label: "fax", names: {"fax"}}
    {key: "fay", label: "fay", names: {"fay"}}
    {key: "bord", label: "bord", names: {"bord"}}
    {key: "xbord", label: "xbord", names: {"xbord"}}
    {key: "ybord", label: "ybord", names: {"ybord"}}
    {key: "shad", label: "shad", names: {"shad"}}
    {key: "xshad", label: "xshad", names: {"xshad"}}
    {key: "yshad", label: "yshad", names: {"yshad"}}
    {key: "blur", label: "blur", names: {"blur"}}
    {key: "be", label: "be", names: {"be"}}
    {key: "b", label: "b", names: {"b"}}
    {key: "i", label: "i", names: {"i"}}
    {key: "u", label: "u", names: {"u"}}
    {key: "s", label: "s", names: {"s"}}
    {key: "c", label: "c/1c", names: {"c", "1c"}}
    {key: "2c", label: "2c", names: {"2c"}}
    {key: "3c", label: "3c", names: {"3c"}}
    {key: "4c", label: "4c", names: {"4c"}}
    {key: "alpha", label: "alpha", names: {"alpha"}}
    {key: "1a", label: "1a", names: {"1a"}}
    {key: "2a", label: "2a", names: {"2a"}}
    {key: "3a", label: "3a", names: {"3a"}}
    {key: "4a", label: "4a", names: {"4a"}}
    {key: "k", label: "k", names: {"k"}}
    {key: "kf", label: "kf/K", names: {"kf", "K"}}
    {key: "ko", label: "ko", names: {"ko"}}
    {key: "p", label: "p", names: {"p"}}
    {key: "pbo", label: "pbo", names: {"pbo"}}
    {key: "fe", label: "fe", names: {"fe"}}
  }

  gunNameToKey = {}
  for def in *gunTagDefs
    for name in *def.names
      gunNameToKey[name] = def.key

  gunColorKeys = {c: true, ["2c"]: true, ["3c"]: true, ["4c"]: true}
  gunAlphaKeys = {alpha: true, ["1a"]: true, ["2a"]: true, ["3a"]: true, ["4a"]: true}

  gunTagSpec = {
    an: {integer: true, min: 1, max: 9}
    a: {integer: true, min: 1, max: 11}
    q: {integer: true, min: 0, max: 3}
    fs: {nonnegative: true}
    fscx: {nonnegative: true}
    fscy: {nonnegative: true}
    bord: {nonnegative: true}
    xbord: {nonnegative: true}
    ybord: {nonnegative: true}
    shad: {nonnegative: true}
    blur: {nonnegative: true}
    be: {integer: true, nonnegative: true}
    i: {integer: true, min: 0, max: 1}
    u: {integer: true, min: 0, max: 1}
    s: {integer: true, min: 0, max: 1}
    b: {integer: true, min: 0, max: 900}
    k: {integer: true, nonnegative: true}
    kf: {integer: true, nonnegative: true}
    ko: {integer: true, nonnegative: true}
    p: {integer: true, nonnegative: true}
    fe: {integer: true, nonnegative: true}
    fade_alpha: {integer: true, min: 0, max: 255}
    color_channel: {integer: true, min: 0, max: 255}
    time: {integer: true, nonnegative: true}
    accel: {min: 0.001}
  }

  gunDefaults = {
    min_delta: -5
    max_delta: 10
    step: 0
    decimals: 3
    seed: 0
    random_scope: "Each value"
    use_x: true
    use_y: true
    use_scalar: true
    use_time: false
    include_transform_inner: true
    include_transform_args: false
    include_auto_blocks: false
    clamp_nonnegative: true
    protect_discrete: true
    show_report: true
    fbf_period: 1
    selection_as_fbf_unit: true
  }

  ZIGZAG_DEFAULTS = {
    period_frames: 3
  }

  editorTags = {}
  for def in *gunTagDefs
    editorTags[#editorTags + 1] = {key: "r", label: "r"} if def.key == "an"
    editorTags[#editorTags + 1] = {key: "fn", label: "fn"} if def.key == "fs"
    editorTags[#editorTags + 1] = {key: def.key, label: if def.key == "t" then "t" else def.label}

  editorDefaults = {
    tagops_action: "Resize / transform", tagops_amount: 0, tagops_mode: "Add", tagops_align_org: "Keep org"
    tagops_replace: true, tagops_all_blocks: false, tagops_append: false, tagops_info: false
  }
  editorDefaults["tagops_" .. def.key] = false for def in *editorTags

  Obake.settings = Obake.UI.settings script_namespace, script_version, {
    main: {
      operation: DEFAULTS.operation
    }
    chain: {
      time_unit: DEFAULTS.time_unit
      chain_shape: DEFAULTS.chain_shape
      strip_existing: DEFAULTS.strip_existing
      use_accel: DEFAULTS.use_accel
      accel: DEFAULTS.accel
      shape_val: DEFAULTS.shape_val
      delay_mode: DEFAULTS.delay_mode
      delay_val: DEFAULTS.delay_val
      rows: {
        {time: 0, tags: "\\fscx100\\fscy100"}
        {time: 100, tags: "\\fscx110\\fscy110"}
      }
    }
    fx: {
      fx_preset: DEFAULTS.fx_preset
      strip_existing: DEFAULTS.strip_existing
      use_accel: DEFAULTS.use_accel
      accel: DEFAULTS.accel
      fx_step_ms: DEFAULTS.fx_step_ms
      fx_amount: DEFAULTS.fx_amount
      fx_color: DEFAULTS.fx_color
      fx_color2: DEFAULTS.fx_color2
    }
    preset: {
      cal_preset: DEFAULTS.cal_preset
    }
    border: {
      use_bord1: DEFAULTS.use_bord1
      bord1: DEFAULTS.bord1
      color1: DEFAULTS.color1
      use_bord2: DEFAULTS.use_bord2
      bord2: DEFAULTS.bord2
      color2: DEFAULTS.color2
      use_bord3: DEFAULTS.use_bord3
      bord3: DEFAULTS.bord3
      color3: DEFAULTS.color3
      use_bord4: DEFAULTS.use_bord4
      bord4: DEFAULTS.bord4
      color4: DEFAULTS.color4
    }
    editor: editorDefaults
  }, {
    {path: "?user/config/kite.settings.json", format: "json", section: "kite.RheaSigns", target: "editor", transform: (saved) -> saved.rhea}
  }
  Obake.settings\load!

  (->
    cloneLine = (line) ->
      return nil unless type(line) == "table"
      src = KiteCore.copy line
      src.class = src.class or "dialogue"
      src.comment = src.comment or false
      src.layer = tonumber(src.layer) or 0
      src.start_time = tonumber(src.start_time) or 0
      src.end_time = tonumber(src.end_time) or src.start_time
      src.style = src.style or "Default"
      src.actor = src.actor or ""
      src.margin_l = tonumber(src.margin_l) or 0
      src.margin_r = tonumber(src.margin_r) or 0
      src.margin_t = tonumber(src.margin_t or src.margin_v) or 0
      src.effect = src.effect or ""
      src.text = tostring(src.text or "")
      wrapped = AMLine src, line.parentCollection or src.parentCollection, {}
      for k, v in pairs src
        wrapped[k] = v if wrapped[k] == nil
      wrapped

    isDialogue = (line) ->
      type(line) == "table" and (line.class == nil or line.class == "dialogue") and not line.comment

    trim = KiteCore.trim
    finiteNumber = KiteCore.finiteNumber
    clamp = KiteCore.clamp

    formatNumber = KiteCore.formatNumber

    formatMilliseconds = (value) ->
      tostring(math.floor((finiteNumber(value) or 0) + 0.5))

    tagText = (name, ...) ->
      tostring(ASS\createTag(name, ...))

    rgbFromColor = (value) ->
      Color.toRGB Color.parseAss(value) or Color.normalize(value)

    colorTagText = (name, value) ->
      r, g, b = rgbFromColor value
      tagText name, b, g, r

    assColorValue = (value) ->
      colorTagText("color1", value)\match("&H%x%x%x%x%x%x&") or "&HFFFFFF&"

    Obake.Foundation.cloneLine = cloneLine
    Obake.Foundation.isDialogue = isDialogue
    Obake.Foundation.finiteNumber = finiteNumber
    Obake.Foundation.formatNumber = formatNumber
    Obake.Foundation.formatMilliseconds = formatMilliseconds

    Obake.L = (key) ->
      lang = LANG[current_language] or LANG.en
      lang[key] or LANG.en[key] or tostring(key or "")

    colorPreset = (value) ->
      Obake.StylePresets.by_name[CAL_PRESETS[tonumber(value)] or value] or Obake.StylePresets.by_label_es[value]

    Obake.presetSpec = (value) ->
      raw = tostring(value or "")
      Obake.FX.by_name[raw] or Obake.StylePresets.by_name[raw]

    Obake.choiceLabel = (value) ->
      raw = tostring(value or "")
      return raw if raw == ""
      preset = Obake.presetSpec raw
      return preset.label_es if preset and current_language == "es" and preset.label_es
      return preset.label_en if preset and preset.label_en
      lang = LANG[current_language] or LANG.en
      lang[raw] or raw

    Obake.choiceRaw = (value) ->
      shown = tostring(value or "")
      return Obake.StylePresets.by_name[shown].name if Obake.StylePresets.by_name[shown]
      return shown if current_language == CONSTANTS.DEFAULT_LANGUAGE
      preset = Obake.FX.by_label_es[shown] or Obake.StylePresets.by_label_es[shown]
      return preset.name if preset
      for raw, label in pairs LANG[current_language] or {}
        return raw if label == shown
      shown

    Obake.localizedItems = (items) ->
      [Obake.choiceLabel item for item in *(items or {})]

    Obake.validLanguage = (value) ->
      if value == "es" then "es" else "en"

    Obake.configInterface = ->
      {
        main: {
          language: {class: "edit", name: "language", value: current_language, config: true}
        }
      }

    Obake.languageConfig = ->
      return nil unless Obake.ConfigHandler
      languageConfigHandler or= Obake.ConfigHandler Obake.configInterface!, CONSTANTS.CONFIG_FILE, true, script_version
      languageConfigHandler

    Obake.loadLanguage = ->
      options = Obake.languageConfig!
      return current_language unless options
      pcall -> options\read!
      lang = options.configuration and options.configuration.main and options.configuration.main.language
      current_language = Obake.validLanguage lang
      current_language

    Obake.writeConfig = (options) ->
      ok, saved, err = pcall -> options\write!
      unless ok and saved
        message = if current_language == "es" then "No se pudo guardar la configuración. Los valores siguen disponibles en esta sesión." else "Could not save settings. The values remain available for this session."
        Obake.UI.message message .. "\n" .. tostring(err or saved or ""), {button: Obake.L("close")}
        return false
      true

    Obake.saveLanguage = ->
      options = Obake.languageConfig!
      return false unless options
      pcall -> options\read!
      options.configuration or= {}
      options.configuration.main or= {}
      options.configuration.main.language = Obake.validLanguage current_language
      Obake.writeConfig options

    Obake.toggleLanguage = ->
      current_language = if current_language == "es" then "en" else "es"
      Obake.saveLanguage!
      current_language

    Obake.loadLanguage!

    showMessage = (message) ->
      Obake.UI.message message, {button: Obake.L("close")}

    enumValue = (value, items, fallback) ->
      value = Obake.choiceRaw value
      for item in *(items or {})
        return item if value == item
      fallback or (items and items[1]) or value

    Obake.operationLabel = (operation) ->
      labels = operationLabels[current_language] or operationLabels.en
      labels[operation] or operationLabels.en[operation] or tostring(operation or "")

    Obake.actionHelp = (operation) ->
      help = actionHelp[current_language] or actionHelp.en
      help[operation] or actionHelp.en[operation] or ""

    Obake.normalizeOperation = (operation) ->
      enumValue operation, OPERATIONS, DEFAULTS.operation

    Obake.dropdownData = (items, labeler) ->
      out, to_raw, toShown = {""}, {[""]: ""}, {[""]: ""}
      n = 1
      for raw in *(items or {})
        if raw != nil and raw != ""
          shown = "#{n}. #{if labeler then labeler(raw) else Obake.choiceLabel(raw)}"
          out[#out + 1] = shown
          to_raw[shown] = raw
          to_raw[raw] = raw
          toShown[raw] = shown
          n += 1
      out, to_raw, toShown

    Obake.shownChoice = (toShown, raw) ->
      (toShown and toShown[raw]) or raw or ""

    Obake.rawChoice = (to_raw, shown) ->
      (to_raw and to_raw[shown]) or Obake.choiceRaw(shown) or ""

    Obake.rawOperationChoice = (to_raw, shown) ->
      Obake.normalizeOperation Obake.rawChoice(to_raw, shown)

    firstBlock = (text) ->
      tostring(text or "")\match("^({%s*\\[^}]*})") or ""

    injectFirst = LineOps.prependTag

    injectTransformFirst = (text, payload) ->
      return text unless payload and payload != ""
      text = tostring(text or "")
      fb = firstBlock text
      if fb != ""
        return fb\sub(1, -2) .. payload .. "}" .. text\sub(#fb + 1)
      "{" .. payload .. "}" .. text

    alphaTags = {"alpha", "alpha1", "alpha2", "alpha3", "alpha4"}

    stripKaraokeTags = (text) ->
      (LineOps.mapTagCalls text, {"k", "kf", "ko", "kt"}, (call) -> false if text\match("^%s*\\", call.block_start + 1))

    inOverride = (text, call) ->
      text\match "^%s*\\", call.block_start + 1

    stripTransforms = (text) ->
      (LineOps.mapTagCalls text, "t", (call) -> false if inOverride(text, call))

    transformTag = (t1, t2, tags, accel = nil) ->
      tags = tostring(tags or "")
      return "" if tags == ""
      a = math.floor((tonumber(t1) or 0) + 0.5)
      b = math.floor((tonumber(t2) or 0) + 0.5)
      a, b = b, a if b < a
      prefix = "\\t(" .. a .. "," .. b .. ","
      accel = finiteNumber accel
      prefix ..= tostring(accel) .. "," if accel and accel > 0 and accel != 1
      prefix .. tags .. ")"

    timedTransforms = (text, duration, splitting = false) ->
      events, last = {}, 0
      names = if splitting then {"t", "move", "fade", "fad", "k", "kf", "kt", "ko"} else "t"
      for call in *LineOps.tagCalls(text, names)
        unless inOverride text, call
          return nil, Obake.L("invalid_cut") if splitting
          continue
        return nil, Obake.L("invalid_cut") unless call.top_level and not call.name\match("^k")
        return nil, Obake.L("invalid_t") unless call.value\match "^%b()$"
        parts = LineOps.splitArguments call.value
        if call.name != "t"
          expected = switch call.name
            when "move" then #parts == 4 or #parts == 6
            when "fade" then #parts == 7
            when "fad" then #parts == 2
          return nil, Obake.L("invalid_t") unless expected
          for value in *parts
            return nil, Obake.L("invalid_t") unless finiteNumber value
          continue
        t = AssContext.transform call.value, duration, 0
        unless t and t.accel > 0 and t.startTime <= t.endTime and t.payload\match("^%s*\\%d?%a")
          return nil, Obake.L("invalid_t")
        if #parts >= 3 and tonumber(parts[2]) != 0
          last = math.max last, t.endTime
        events[#events + 1] = {:call, :parts}
      events, last

    retimeTransformText = (text, events, source, target) ->
      out, cursor, count = {}, 1, 0
      scale = target / source
      for event in *events
        call, parts = event.call, event.parts
        continue if #parts < 3
        for i = 1, 2
          old = tonumber parts[i]
          scaled = KiteCore.round(old * scale)
          scaled = (if old < 0 then -1 else 1) if i == 2 and old != 0 and scaled == 0
          parts[i] = tostring(scaled) if scaled != old
        replacement = "\\t(" .. table.concat(parts, ",") .. ")"
        continue if replacement == call.raw
        out[#out + 1] = text\sub cursor, call.start - 1
        out[#out + 1] = replacement
        cursor = call.finish + 1
        count += 1
      out[#out + 1] = text\sub cursor
      table.concat(out), count

    stripTags = (text) -> LineOps.analyzeText(text).plain

    splitLeadingTagBlocks = (text) ->
      text = tostring(text or "")
      blocks, i = {}, 1
      while i <= #text and text\sub(i, i) == "{"
        closePos = text\find "}", i + 1, true
        break unless closePos
        content = text\sub i + 1, closePos - 1
        break unless content\match "^%s*\\"
        blocks[#blocks + 1] = text\sub i, closePos
        i = closePos + 1
      table.concat(blocks), text\sub(i)

    parseTagBlock = (blocks) ->
      [call for call in *LineOps.tagCalls(blocks) when call.top_level]

    tagNumbers = (value) ->
      nums = {}
      for raw in *LineOps.splitArguments(value)
        number = finiteNumber raw
        return {} unless number
        nums[#nums + 1] = number
      nums

    roundInteger = KiteCore.round

    gunChoiceOrDefault = (value, items, defaultValue) ->
      for item in *(items or {})
        return item if value == item
      defaultValue

    gunIterTagBlocks = (text) ->
      blocks = {}
      text = tostring(text or "")
      i = 1
      while true
        s = text\find "{", i, true
        break unless s
        e = text\find "}", s + 1, true
        break unless e
        blocks[#blocks + 1] = {
          open_pos: s
          close_pos: e
          content: text\sub s + 1, e - 1
        }
        i = e + 1
      blocks

    gunParseTagBlock = (block) ->
      block = tostring(block or "")
      tags = {}
      for call in *LineOps.tagCalls("{" .. block .. "}")
        continue unless call.top_level
        tags[#tags + 1] = {
          name: call.raw\sub(2, #call.raw_name + 1)
          raw: call.raw
          value: call.value
          start_pos: call.start - 1
          end_pos: call.finish - 1
        }
      tags

    gunBlockEnabled = (content, includeAuto) ->
      content\match("^%s*\\") or (includeAuto and content\match("^%s*[*>]%s*\\"))

    gunIsDigit = (c) ->
      c and c\match("%d") != nil

    gunScanNumbers = (text) ->
      text = tostring(text or "")
      tokens = {}
      i = 1
      while i <= #text
        c = text\sub i, i
        nextC = text\sub i + 1, i + 1
        canStart = gunIsDigit(c) or ((c == "+" or c == "-") and (gunIsDigit(nextC) or nextC == ".")) or (c == "." and gunIsDigit(nextC))
        unless canStart
          i += 1
          continue
        start_pos = i
        i += 1 if c == "+" or c == "-"
        digits = 0
        while i <= #text and gunIsDigit text\sub(i, i)
          i += 1
          digits += 1
        if i <= #text and text\sub(i, i) == "."
          i += 1
          while i <= #text and gunIsDigit text\sub(i, i)
            i += 1
            digits += 1
        if digits == 0
          i = start_pos + 1
          continue
        expStart = i
        if i <= #text and (text\sub(i, i) == "e" or text\sub(i, i) == "E")
          j = i + 1
          j += 1 if text\sub(j, j) == "+" or text\sub(j, j) == "-"
          expDigits = 0
          while j <= #text and gunIsDigit text\sub(j, j)
            j += 1
            expDigits += 1
          if expDigits > 0
            i = j
          else
            i = expStart
        raw = text\sub start_pos, i - 1
        tokens[#tokens + 1] = {
          start_pos: start_pos
          end_pos: i - 1
          raw: raw
          value: tonumber raw
        }
      tokens

    gunIsSelected = (key, selected) ->
      selected and selected[key] == true

    gunCategoryEnabled = (category, cfg) ->
      switch category
        when "x" then cfg.use_x
        when "y" then cfg.use_y
        when "time" then cfg.use_time
        when "accel" then cfg.use_scalar and cfg.include_transform_args
        when "pathscale" then false
        else cfg.use_scalar

    gunClipHasVectorCommands = (value) ->
      tostring(value or "")\match("[mnlbspcMNLBSPC]") != nil

    gunClassifyNumber = (key, index, offset, count) ->
      if key == "t"
        return if count == 1 or index == 3 then "accel" else "time"
      return "x" if key == "fscx" or key == "xbord" or key == "xshad" or key == "fax"
      return "y" if key == "fscy" or key == "ybord" or key == "yshad" or key == "fay"
      return "time" if key == "fad" or key == "k" or key == "kf" or key == "ko"
      if key == "pos" or key == "org"
        return if index % 2 == 1 then "x" else "y"
      if key == "move"
        return "time" if index >= 5
        return if index % 2 == 1 then "x" else "y"
      if key == "clip" or key == "iclip"
        return "pathscale" if offset == 1 and index == 1
        coordIndex = index - offset
        return if coordIndex % 2 == 1 then "x" else "y"
      if key == "fade"
        return if index <= 3 then "scalar" else "time"
      "scalar"

    gunSpecFor = (key, category) ->
      return gunTagSpec.time if category == "time"
      return gunTagSpec.accel if category == "accel"
      return gunTagSpec.fade_alpha if key == "fade" and category == "scalar"
      gunTagSpec[key] or {}

    gunDeltaKey = (ctx, category, tokenIndex, cfg) ->
      scope = cfg.random_scope or "Each value"
      if scope == "Each value"
        ctx.value_counter = (ctx.value_counter or 0) + 1
        return "v:" .. tostring(ctx.line_index) .. ":" .. tostring(ctx.value_counter)
      if scope == "Same per line"
        return "line:" .. tostring(ctx.line_index)
      if scope == "Same per tag"
        return "tag:" .. tostring(ctx.line_index) .. ":" .. tostring(ctx.block_index) .. ":" .. tostring(ctx.tag_index)
      if scope == "Axis per line"
        if category == "x" or category == "y"
          return "line-axis:" .. tostring(ctx.line_index) .. ":" .. category
        return "line:" .. tostring(ctx.line_index)
      if scope == "Axis per tag"
        if category == "x" or category == "y"
          return "tag-axis:" .. tostring(ctx.line_index) .. ":" .. tostring(ctx.block_index) .. ":" .. tostring(ctx.tag_index) .. ":" .. category
        return "tag:" .. tostring(ctx.line_index) .. ":" .. tostring(ctx.block_index) .. ":" .. tostring(ctx.tag_index)
      "fallback:" .. tostring(ctx.line_index) .. ":" .. tostring(ctx.block_index) .. ":" .. tostring(ctx.tag_index) .. ":" .. tostring(tokenIndex)

    gunRandomDelta = (ctx, category, tokenIndex, cfg) ->
      cacheKey = gunDeltaKey ctx, category, tokenIndex, cfg
      return ctx.cache[cacheKey] if ctx.cache[cacheKey] != nil
      min_delta, max_delta = finiteNumber(cfg.min_delta) or 0, finiteNumber(cfg.max_delta) or 0
      if min_delta > max_delta
        min_delta, max_delta = max_delta, min_delta
      random = ctx.random
      sample = if random then random! else 0.5
      delta = min_delta + sample * (max_delta - min_delta)
      step = finiteNumber(cfg.step) or 0
      if step > 0
        delta = roundInteger(delta / step) * step
        delta = clamp delta, min_delta, max_delta
      ctx.cache[cacheKey] = delta
      delta

    gunApplyLimits = (value, spec, cfg) ->
      spec or= {}
      if cfg.protect_discrete and spec.integer
        value = roundInteger value
      if cfg.clamp_nonnegative and spec.nonnegative
        value = math.max 0, value
      value = math.max spec.min, value if spec.min != nil
      value = math.min spec.max, value if spec.max != nil
      value

    gunApplyNumber = (token, key, category, index, cfg, ctx) ->
      return token.raw unless gunCategoryEnabled category, cfg
      value = finiteNumber token.value
      return token.raw unless value
      delta = gunRandomDelta ctx, category, index, cfg
      return token.raw if delta == 0 or not finiteNumber(value + delta)
      spec = gunSpecFor key, category
      value = gunApplyLimits value + delta, spec, cfg
      decimals = clamp math.floor(finiteNumber(cfg.decimals) or 3), 0, CONSTANTS.MAX_FORMAT_DECIMALS
      decimals = 0 if cfg.protect_discrete and spec.integer
      if key == "a" and cfg.protect_discrete and (value == 4 or value == 8)
        value += if delta > 0 then 1 else -1
      value = math.max(value, 10 ^ -decimals) if category == "accel"
      formatted = formatNumber value, decimals
      if tonumber(formatted) == token.value then token.raw else formatted

    gunNormalizeHex = (hex, width) ->
      hex = tostring(hex or "")\upper!
      hex = hex\gsub "[^0-9A-F]", ""
      hex = hex\sub -width if #hex > width
      while #hex < width
        hex = "0" .. hex
      hex

    gunHexByte = (hex, start_pos) ->
      tonumber(hex\sub(start_pos, start_pos + 1), 16) or 0

    gunApplyByte = (value, index, cfg, ctx) ->
      return value unless gunCategoryEnabled "scalar", cfg
      delta = gunRandomDelta ctx, "scalar", index, cfg
      roundInteger gunApplyLimits value + delta, gunTagSpec.color_channel, cfg

    gunProcessAlphaTag = (tag, cfg, ctx) ->
      hex = tag.raw\match "&[Hh]([%x]+)&?"
      return tag.raw, 0 unless hex
      hex = gunNormalizeHex hex, 2
      old = gunHexByte hex, 1
      newValue = gunApplyByte old, 1, cfg, ctx
      return tag.raw, 0 if newValue == old
      nextHex = ("&H%02X&")\format newValue
      (tag.raw\gsub "&[Hh][%x]+&?", nextHex, 1), 1

    gunProcessColorTag = (tag, cfg, ctx) ->
      hex = tag.raw\match "&[Hh]([%x]+)&?"
      return tag.raw, 0 unless hex
      hex = gunNormalizeHex hex, 6
      values = {gunHexByte(hex, 1), gunHexByte(hex, 3), gunHexByte(hex, 5)}
      changed = 0
      for i = 1, 3
        newValue = gunApplyByte values[i], i, cfg, ctx
        if newValue != values[i]
          values[i] = newValue
          changed += 1
      return tag.raw, 0 if changed == 0
      nextHex = ("&H%02X%02X%02X&")\format values[1], values[2], values[3]
      (tag.raw\gsub "&[Hh][%x]+&?", nextHex, 1), changed

    gunReplaceNumberTokens = (raw, numbers, key, cfg, ctx, value) ->
      return raw, 0 unless numbers and #numbers > 0
      out = {}
      pos = 1
      changed = 0
      offset = if (key == "clip" or key == "iclip") and value\match("^%(%s*%d+%s*,%s*[mM]") then 1 else 0
      for index, token in ipairs numbers
        out[#out + 1] = raw\sub pos, token.start_pos - 1
        category = gunClassifyNumber key, index, offset, #numbers
        nextRaw = gunApplyNumber token, key, category, index, cfg, ctx
        out[#out + 1] = nextRaw
        changed += 1 if nextRaw != token.raw
        pos = token.end_pos + 1
      out[#out + 1] = raw\sub pos
      table.concat(out), changed

    gunTransformParts = (raw) ->
      inner = tostring(raw or "")\match "^\\t%((.*)%)$"
      return nil unless inner
      tagStart = inner\find "\\", 1, true
      unless tagStart
        return inner, "", ""
      inner\sub(1, tagStart - 1), inner\sub(tagStart), inner

    gunProcessBlockContent = nil

    gunProcessTransformTag = (tag, selected, cfg, ctx) ->
      prefix, mods = gunTransformParts tag.raw
      return tag.raw, 0 unless prefix != nil
      changed = 0
      nextPrefix = prefix
      if gunIsSelected("t", selected) and cfg.include_transform_args
        nextPrefix, c = gunReplaceNumberTokens prefix, gunScanNumbers(prefix), "t", cfg, ctx
        changed += c
      nextMods = mods
      if mods != "" and cfg.include_transform_inner
        nextMods, c = gunProcessBlockContent mods, selected, cfg, ctx
        changed += c
      "\\t(" .. nextPrefix .. nextMods .. ")", changed

    gunProcessTag = (tag, selected, cfg, ctx) ->
      key = gunNameToKey[tag.name]
      return gunProcessTransformTag tag, selected, cfg, ctx if tag.name == "t"
      return tag.raw, 0 unless key and gunIsSelected key, selected
      return gunProcessColorTag tag, cfg, ctx if gunColorKeys[key]
      return gunProcessAlphaTag tag, cfg, ctx if gunAlphaKeys[key]
      value = tag.value
      unless value\sub(1, 1) == "("
        value = value\match "^%s*[+-]?%d*%.?%d+[eE]?[+-]?%d*"
        return tag.raw, 0 unless value
      result, changed = gunReplaceNumberTokens value, gunScanNumbers(value), key, cfg, ctx, value
      "\\" .. tag.name .. result .. tag.value\sub(#value + 1), changed

    gunProcessBlockContent = (content, selected, cfg, ctx) ->
      content = tostring(content or "")
      tags = gunParseTagBlock content
      return content, 0 if #tags == 0
      out = {}
      pos = 1
      changed = 0
      for tag in *tags
        ctx.tag_index += 1
        out[#out + 1] = content\sub pos, tag.start_pos - 1
        nextRaw, c = gunProcessTag tag, selected, cfg, ctx
        out[#out + 1] = nextRaw
        changed += c
        pos = tag.end_pos + 1
      out[#out + 1] = content\sub pos
      table.concat(out), changed

    gunProcessText = (text, selected, cfg, line_index = 1, shared_cache = nil, random = nil) ->
      text = tostring(text or "")
      out = {}
      pos = 1
      changed = 0
      ctx = {line_index: line_index, cache: shared_cache or {}, value_counter: 0, random: random}
      blocks = gunIterTagBlocks text
      for blockIndex, block in ipairs blocks
        ctx.block_index = blockIndex
        out[#out + 1] = text\sub pos, block.open_pos - 1
        ctx.tag_index = 0
        unless gunBlockEnabled block.content, cfg.include_auto_blocks
          out[#out + 1] = text\sub block.open_pos, block.close_pos
        else
          nextContent, c = gunProcessBlockContent block.content, selected, cfg, ctx
          out[#out + 1] = "{" .. nextContent .. "}"
          changed += c
        pos = block.close_pos + 1
      out[#out + 1] = text\sub pos
      table.concat(out), changed

    gunMarkKey = (found, key) ->
      return unless key
      found[key] or= {count: 0}
      found[key].count += 1

    gunCollectFromBlock = nil

    gunCollectFromTransform = (tag, found) ->
      prefix, mods = gunTransformParts tag.raw
      gunMarkKey found, "t" if prefix != nil and #gunScanNumbers(prefix) > 0
      gunCollectFromBlock mods, found if mods and mods != ""

    gunCollectFromBlock = (content, found) ->
      for tag in *gunParseTagBlock content
        if tag.name == "t"
          gunCollectFromTransform tag, found
        else
          key = gunNameToKey[tag.name]
          if key and (gunColorKeys[key] or gunAlphaKeys[key])
            gunMarkKey found, key if tag.raw\match "&[Hh][%x]+&?"
          elseif key and tag.value\match "^%s*%(?%s*[%d%.%+%-mM]"
            gunMarkKey found, key

    gunCollectNumericTags = (subs, sel, includeAuto = false) ->
      found = {}
      for index in *Obake.Selection.dialogueIndices subs, sel
        line = subs[index]
        for block in *gunIterTagBlocks(line.text or "")
          continue unless gunBlockEnabled block.content, includeAuto
          gunCollectFromBlock block.content, found
      found

    gunHasAnySelected = (selected) ->
      for _, value in pairs selected or {}
        return true if value
      false

    makeRandom = (seed) ->
      seed = finiteNumber(seed) or 0
      if seed <= 0
        clockPart = if os.clock then math.floor(os.clock! * CONSTANTS.RNG_CLOCK_SCALE) else 0
        seed = os.time! * CONSTANTS.RNG_CLOCK_SCALE + clockPart
      seed = (math.floor(math.abs(seed)) - 1) % CONSTANTS.MAX_RANDOM_SEED + 1
      state = seed
      random = ->
        state = (state * CONSTANTS.RNG_MULTIPLIER) % CONSTANTS.RNG_MODULUS
        state / CONSTANTS.RNG_MODULUS
      random, seed

    Obake.Tags.iterBlocks = gunIterTagBlocks
    Obake.Tags.parseBlock = gunParseTagBlock
    Obake.Tags.clipIsVector = gunClipHasVectorCommands

    transitionCanon = {fr: "frz", ["1c"]: "c"}

    transitionAnimatable = {
      clip: true, iclip: true
      fs: true, fsp: true, fscx: true, fscy: true
      frz: true, frx: true, fry: true, fax: true, fay: true
      bord: true, xbord: true, ybord: true
      shad: true, xshad: true, yshad: true
      blur: true, be: true
      c: true, ["2c"]: true, ["3c"]: true, ["4c"]: true
      alpha: true, ["1a"]: true, ["2a"]: true, ["3a"]: true, ["4a"]: true
    }

    transitionCanonical = (name) ->
      transitionCanon[name] or name

    parseTransitionTags = (blocks) ->
      tags, order = {}, {}
      for t in *parseTagBlock blocks
        key = transitionCanonical t.name
        order[#order + 1] = key unless tags[key]
        tags[key] = {name: t.name, key: key, value: t.value, raw: t.raw}
      tags, order

    transitionClipKind = (tag) ->
      return nil unless tag
      return "vector" if Obake.Tags.clipIsVector tag.value
      numbers = tagNumbers tag.value
      return "rectangle" if #numbers == 4 and numbers[1] and numbers[2] and numbers[3] and numbers[4]
      "invalid"

    transitionPosition = (tags, final) ->
      t = tags.pos
      if t
        nums = tagNumbers t.value
        return {x: nums[1], y: nums[2]} if #nums == 2
      t = tags.move
      if t
        nums = tagNumbers t.value
        if #nums == 4 or #nums == 6
          xIndex = if final then 3 else 1
          yIndex = if final then 4 else 2
          return {x: nums[xIndex], y: nums[yIndex]}
      nil

    transitionFadValue = (tag, slot) ->
      return 0 unless tag and tag.key == "fad"
      nums = tagNumbers tag.value
      math.max 0, math.floor((nums[slot] or 0) + 0.5)

    transitionTagText = (tag) ->
      "\\" .. tag.name .. tostring(tag.value or "")

    transitionSpecial = {pos: true, move: true, fad: true}

    transitionStaticMismatches = (tags1, tags2, order1, order2) ->
      mismatches, seen = {}, {}
      inspect = (key) ->
        return if seen[key]
        seen[key] = true
        return if transitionAnimatable[key] or transitionSpecial[key]
        first, second = tags1[key], tags2[key]
        mismatches[#mismatches + 1] = "\\#{key}" unless first and second and first.raw == second.raw
      inspect key for key in *order1
      inspect key for key in *order2
      mismatches

    transitionFadValid = (tag) ->
      return true unless tag
      numbers = tagNumbers tag.value
      #numbers == 2 and numbers[1] >= 0 and numbers[2] >= 0

    chooseTransitionBody = (body1, body2) ->
      return body1 if body1 == body2
      if stripTags(body1) == stripTags(body2)
        showMessage Obake.L("pair_body")
        return nil
      b1, b2, bc = Obake.L("use_line1"), Obake.L("use_line2"), Obake.L("cancel")
      button = aegisub.dialog.display {
        {class: "textbox", text: Obake.L("choose_text"), x: 0, y: 0, width: 34, height: 4}
      }, {b1, b2, bc}, {cancel: bc, close: bc}
      if button == b2 then body2 elseif button == b1 then body1 else nil

    Obake.collectInOutPairs = (subs, sel) ->
      return nil unless subs and sel and #sel >= 2
      selected = Obake.Selection.dialogueRecords subs, sel, true
      return nil unless selected and #selected >= 2
      groups, effectOrder = {}, {}
      for record in *selected
        index, line = record.index, record.line
        effect = tostring line.effect or ""
        unless groups[effect]
          groups[effect] = {}
          effectOrder[#effectOrder + 1] = effect
        groups[effect][#groups[effect] + 1] = {index: index, line: line}
      pairs, invalidEffects = {}, {}
      for effect in *effectOrder
        records = groups[effect]
        if #records != 2
          invalidEffects[#invalidEffects + 1] = effect
        else
          table.sort records, (a, b) ->
            at, bt = tonumber(a.line.start_time) or 0, tonumber(b.line.start_time) or 0
            if at == bt then a.index < b.index else at < bt
          pairs[#pairs + 1] = records
      return nil, invalidEffects if #invalidEffects > 0
      pairs

    Obake.buildInOutPair = (records) ->
      idx1, idx2 = records[1].index, records[2].index
      line1, line2 = cloneLine(records[1].line), cloneLine(records[2].line)
      unless isDialogue(line1) and isDialogue(line2)
        showMessage Obake.L("in_out_need_pairs")
        return nil
      visualFields = {"style", "effect", "layer", "margin_l", "margin_r", "margin_t", "margin_b", "margin_v"}
      exactVisualFields = {style: true, effect: true}
      differing_fields = {}
      for field in *visualFields
        first = line1[field]
        second = line2[field]
        same = if exactVisualFields[field] then tostring(first or "") == tostring(second or "") else (tonumber(first) or 0) == (tonumber(second) or 0)
        differing_fields[#differing_fields + 1] = field unless same
      if #differing_fields > 0
        showMessage string.format Obake.L("pair_fields"), table.concat(differing_fields, ", ")
        return false
      tagsText1, body1 = splitLeadingTagBlocks line1.text
      tagsText2, body2 = splitLeadingTagBlocks line2.text
      finalText = chooseTransitionBody body1, body2
      return false unless finalText

      tags1, order1 = parseTransitionTags tagsText1
      tags2, order2 = parseTransitionTags tagsText2
      for blocks in *{tagsText1, tagsText2}
        for n, tag in ipairs parseTagBlock(blocks)
          if n > 1 and tag.name == "r"
            showMessage Obake.L("mismatch_tags")
            return false
      for key in *order1
        if transitionAnimatable[key] and not tags2[key] and key != "clip" and key != "iclip"
          showMessage Obake.L("mismatch_tags")
          return false
      timed_tags = {}
      for text in *{line1.text, line2.text}
        for tag in *LineOps.tagCalls(text, {"t", "fade", "k", "kf", "ko", "kt"})
          continue unless inOverride text, tag
          timed_tags[#timed_tags + 1] = "\\" .. tag.name
      if #timed_tags > 0
        showMessage string.format Obake.L("pair_timed"), table.concat(timed_tags, ", ")
        return false
      if #LineOps.tagCalls(body1, "fad") > 0 or #LineOps.tagCalls(body2, "fad") > 0
        showMessage Obake.L("pair_inline_fad")
        return false
      mismatches = transitionStaticMismatches tags1, tags2, order1, order2
      if #mismatches > 0
        showMessage string.format Obake.L("pair_fixed"), table.concat(mismatches, ", ")
        return false
      unless transitionFadValid(tags1.fad) and transitionFadValid(tags2.fad)
        showMessage Obake.L("pair_fad")
        return false
      if (tags1.pos and tags1.move) or (tags2.pos and tags2.move)
        showMessage Obake.L("pair_placement")
        return false
      if (tags1.clip and tags1.iclip) or (tags2.clip and tags2.iclip)
        showMessage Obake.L("pair_clips")
        return false
      firstClipKey = if tags1.clip then "clip" elseif tags1.iclip then "iclip" else nil
      secondClipKey = if tags2.clip then "clip" elseif tags2.iclip then "iclip" else nil
      if firstClipKey != secondClipKey
        showMessage Obake.L("pair_clip_kind")
        return false
      for key in *{"clip", "iclip"}
        firstClip, secondClip = tags1[key], tags2[key]
        if firstClip or secondClip
          changedClip = not firstClip or not secondClip or firstClip.raw != secondClip.raw
          if changedClip
            firstKind = transitionClipKind firstClip
            secondKind = transitionClipKind secondClip
            if firstKind == "vector" or secondKind == "vector"
              showMessage Obake.L("pair_vector")
              return false
            if firstKind == "invalid" or secondKind == "invalid"
              showMessage Obake.L("pair_rectangle")
              return false
      parts, used = {}, {}
      pos1 = transitionPosition tags1, false
      pos2 = transitionPosition tags2, true
      hasPos1 = tags1.pos or tags1.move
      hasPos2 = tags2.pos or tags2.move
      if (hasPos1 and not pos1) or (hasPos2 and not pos2)
        showMessage Obake.L("pair_motion")
        return false
      if (pos1 and not pos2) or (pos2 and not pos1)
        showMessage Obake.L("pair_position")
        return false
      if pos1 and pos2 and (pos1.x != pos2.x or pos1.y != pos2.y)
        parts[#parts + 1] = "\\move(" .. formatNumber(pos1.x, 3) .. "," .. formatNumber(pos1.y, 3) .. "," .. formatNumber(pos2.x, 3) .. "," .. formatNumber(pos2.y, 3) .. ")"
      elseif pos1
        parts[#parts + 1] = "\\pos(" .. formatNumber(pos1.x, 3) .. "," .. formatNumber(pos1.y, 3) .. ")"

      for key in *order1
        t1, t2 = tags1[key], tags2[key]
        if transitionAnimatable[key]
          parts[#parts + 1] = transitionTagText t1
          parts[#parts + 1] = "\\t(" .. transitionTagText(t2) .. ")" if t2 and t1.raw != t2.raw
          used[key] = true
        elseif not transitionSpecial[key]
          parts[#parts + 1] = transitionTagText t1
          used[key] = true

      for key in *order2
        if transitionAnimatable[key] and not used[key]
          parts[#parts + 1] = "\\t(" .. transitionTagText(tags2[key]) .. ")"
          used[key] = true

      fadIn = transitionFadValue tags1.fad, 1
      fadOut = transitionFadValue tags2.fad, 2
      parts[#parts + 1] = "\\fad(" .. fadIn .. "," .. fadOut .. ")" if fadIn > 0 or fadOut > 0

      new_line = cloneLine line1
      new_line.start_time = math.min line1.start_time, line2.start_time
      new_line.end_time = math.max line1.end_time, line2.end_time
      new_line.comment = false
      new_line.text = (if #parts > 0 then "{" .. table.concat(parts) .. "}" else "") .. finalText
      line1.comment = true
      line2.comment = true
      {
        idx1: idx1
        idx2: idx2
        insert_after: math.max(idx1, idx2)
        line1: line1
        line2: line2
        new_line: new_line
      }

    applyInOutTags = (subs, sel, cfg = {}) ->
      return Obake.prepareEndpoints subs, sel[1] if #sel == 1
      pairs, invalidEffects = Obake.collectInOutPairs subs, sel
      unless pairs
        if invalidEffects and #invalidEffects > 0
          labels = [(if effect == "" then "<empty>" else effect) for effect in *invalidEffects]
          showMessage string.format Obake.L("in_out_bad_pairs"), table.concat(labels, ", ")
        else
          showMessage Obake.L("in_out_need_pairs")
        return false
      plans = {}
      for records in *pairs
        plan = Obake.buildInOutPair records
        return false unless plan
        plans[#plans + 1] = plan
      table.sort plans, (a, b) -> a.insert_after > b.insert_after
      okApply, apply_error = pcall ->
        LineOps.transaction subs, "Obake - In-Out tags", ->
          for plan in *plans
            LineOps.checkCancelled!
            subs[plan.idx1] = plan.line1
            subs[plan.idx2] = plan.line2
            subs.insert plan.insert_after + 1, plan.new_line
      unless okApply
        showMessage Obake.L("not_applied") .. tostring(apply_error)
        return false
      Obake.Lines.resultSelection = [plans[n].insert_after + #plans - n + 1 for n = #plans, 1, -1]
      showMessage string.format(Obake.L("in_out_created"), #plans) unless cfg.quiet
      true

    htmlToAss = (value) ->
      assColorValue value

    colorNorm = (value) ->
      assColorValue value

    colorFromStyle = (value) ->
      if type(value) == "string"
        return assColorValue value
      if type(value) == "number"
        n = value
        n += 4294967296 if n < 0
        return assColorValue string.format("&H%06X&", n % 16777216)
      "&HFFFFFF&"

    styleMap = LineOps.styleMap

    lineDuration = (line) ->
      math.max 0, (tonumber(line and line.end_time) or 0) - (tonumber(line and line.start_time) or 0)

    Obake.Foundation.styleMap = styleMap
    Obake.Foundation.lineDuration = lineDuration

    currentFrameMs = ->
      return nil, Obake.L("frame_api_missing") unless aegisub and aegisub.project_properties
      okProps, props = pcall aegisub.project_properties
      return nil, Obake.L("frame_api_missing") unless okProps
      frame = props and props.video_position
      return nil, Obake.L("frame_api_missing") unless frame
      if aegisub.ms_from_frame
        okMs, ms = pcall aegisub.ms_from_frame, frame
        ms = finiteNumber ms
        return ms, nil if okMs and ms
        return nil, Obake.L("frame_api_missing")
      nil, Obake.L("frame_api_missing")

    assTime = (ms) -> 10 * math.floor(ms / 10 + 0.5)

    videoTime = (convert, value) ->
      ok, result = pcall convert, value
      finiteNumber result if ok

    presentationTime = (frame, a, b) ->
      return unless a and b and b > a
      while b - a > 1
        middle = math.floor((a + b) / 2)
        index = videoTime aegisub.frame_from_ms, middle
        return unless index
        if index <= frame then a = middle else b = middle
      a if (videoTime aegisub.frame_from_ms, a) == frame

    frameSlices = (startMs, endMs, period_frames = 1, endpoints = false) ->
      startMs, endMs = finiteNumber(startMs), finiteNumber(endMs)
      return {}, nil unless startMs and endMs and endMs > startMs
      first = videoTime aegisub.frame_from_ms, startMs
      limit = videoTime aegisub.frame_from_ms, endMs
      return nil, Obake.L("frame_api_missing") unless first and limit and first >= 0
      period = math.max 1, roundInteger(finiteNumber(period_frames) or 1)
      slices = {}
      frame = first
      while frame < limit
        LineOps.checkCancelled!
        nextFrame = math.min frame + period, limit
        a = videoTime aegisub.ms_from_frame, frame
        b = videoTime aegisub.ms_from_frame, nextFrame
        return nil, Obake.L("frame_api_missing") unless a and b and b > a and nextFrame > frame
        start = if frame == first then startMs else assTime a
        stop = if nextFrame == limit then endMs else assTime b
        return nil, Obake.L("frame_api_missing") unless stop > start and start >= startMs and stop <= endMs
        boundary = if nextFrame == frame + 1 then b else videoTime aegisub.ms_from_frame, frame + 1
        sample = presentationTime frame, a, boundary
        unless sample and sample >= start and sample < stop and (videoTime aegisub.frame_from_ms, start) == frame and (videoTime aegisub.frame_from_ms, stop) == nextFrame
          return nil, Obake.L("frame_api_missing")
        slices[#slices + 1] = {start_time: start, end_time: stop, :sample}
        frame = if endpoints then math.max(nextFrame, limit - 1) else nextFrame
      slices, nil

    Obake.Foundation.currentFrameMs = currentFrameMs
    Obake.Foundation.frameSlices = frameSlices

    lineIsSingleFrame = (line) ->
      return false unless line.end_time > line.start_time
      first = videoTime aegisub.frame_from_ms, line.start_time
      first and (videoTime aegisub.frame_from_ms, line.end_time) == first + 1

    selectionIsSingleFrameFbf = (subs, indices) ->
      return false unless aegisub and aegisub.frame_from_ms and aegisub.ms_from_frame
      return false unless indices and #indices > 0
      for index in *indices
        return false unless lineIsSingleFrame subs[index]
      true

    resolveOffset = (line, dur, cfg) ->
      mode = cfg.delay_mode or "No delay"
      return 0 if mode == "No delay"
      if mode == "ms from start"
        return clamp cfg.delay_val, 0, dur
      if mode == "Percent (%)"
        return math.floor(dur * clamp((tonumber(cfg.delay_val) or 0) / 100, 0, 1) + 0.5)
      if mode == "Current frame"
        fms = currentFrameMs!
        return clamp((fms or line.start_time) - line.start_time, 0, dur) if fms
      0

    interpolateSimple = (ini, fin, factor, line) ->
      ini, fin = tostring(ini or ""), tostring(fin or "")
      return fin if fin == ""
      probe = cloneLine line
      prefix = "{" .. ini
      probe.text = prefix .. "\\t(0,1," .. fin .. ")}"
      probe.start_time, probe.end_time = 0, 1
      sampled = AssContext.sampleTransforms probe, factor, ASS, AMLine
      sampled\sub #prefix + 1, -2

    chainDefaultRows = ->
      {
        {time: 0, tags: "\\fscx100\\fscy100"}
        {time: 100, tags: "\\fscx110\\fscy110"}
      }

    normalizeChainState = (state) ->
      state or= {}
      state.time_unit = enumValue state.time_unit, timeUnits, DEFAULTS.time_unit
      state.chain_shape = enumValue state.chain_shape, chainShapes, DEFAULTS.chain_shape
      state.strip_existing = state.strip_existing != false
      state.use_accel = state.use_accel and true or false
      state.accel = finiteNumber(state.accel) or DEFAULTS.accel
      state.accel = DEFAULTS.accel unless state.accel > 0
      state.shape_val = finiteNumber(state.shape_val) or DEFAULTS.shape_val
      state.delay_mode = enumValue state.delay_mode, delayModes, DEFAULTS.delay_mode
      state.delay_val = finiteNumber(state.delay_val) or 0
      rows = {}
      for row in *(state.rows or chainDefaultRows!)
        tags = tostring(row.tags or "")
        time = finiteNumber(row.time)
        if time != nil or tags != ""
          rows[#rows + 1] = {time: time or 0, tags: tags}
      rows = chainDefaultRows! if #rows < 2
      state.rows = rows
      state

    buildShapeChain = (line, state) ->
      dur = lineDuration line
      return "" unless dur > 0
      rows = state.rows or chainDefaultRows!
      tagsIni = rows[1] and rows[1].tags or ""
      tagsFin = rows[#rows] and rows[#rows].tags or ""
      accel = if state.use_accel then state.accel else nil
      offset = resolveOffset line, dur, state
      effDur = dur - offset
      return "" unless effDur > 0
      tEnd = offset + effDur
      payload = {tagsIni}
      switch state.chain_shape
        when "Once (one-way)"
          payload[#payload + 1] = transformTag offset, tEnd, tagsFin, accel if tagsFin != ""
        when "Out and back"
          mid = offset + effDur / 2
          payload[#payload + 1] = transformTag offset, mid, tagsFin, accel if tagsFin != ""
          payload[#payload + 1] = transformTag mid, tEnd, tagsIni, accel if tagsIni != ""
        when "Yoyo (N cycles)"
          cycles = math.max 1, math.floor(tonumber(state.shape_val) or 1)
          seg = effDur / (cycles * 2)
          for i = 0, cycles * 2 - 1
            LineOps.checkCancelled!
            t1 = offset + seg * i
            t2 = offset + seg * (i + 1)
            payload[#payload + 1] = transformTag(t1, t2, if i % 2 == 0 then tagsFin else tagsIni, accel)
        when "Pulse (ms)"
          half = math.max 1, math.floor(finiteNumber(state.shape_val) or 200)
          t, forward = offset, true
          while t < tEnd
            LineOps.checkCancelled!
            t2 = math.min t + half, tEnd
            payload[#payload + 1] = transformTag(t, t2, if forward then tagsFin else tagsIni, accel)
            t = t2
            forward = not forward
        when "Steps (N)"
          steps = math.max 2, math.floor(finiteNumber(state.shape_val) or 4)
          for i = 1, steps
            LineOps.checkCancelled!
            factor = i / steps
            t1 = offset + (effDur / steps) * (i - 1)
            t2 = offset + (effDur / steps) * i
            payload[#payload + 1] = transformTag t1, t2, interpolateSimple(tagsIni, tagsFin, factor, line), accel
      table.concat payload

    buildManualChain = (line, state) ->
      dur = lineDuration line
      return "" unless dur > 0
      rows = {}
      for order, row in ipairs(state.rows or {})
        tags = tostring(row.tags or "")
        continue if tags == ""
        rawTime = finiteNumber(row.time) or 0
        t = if state.time_unit == "Percent" then dur * rawTime / 100 else rawTime
        t = clamp t, 0, dur
        rows[#rows + 1] = {time: t, tags: tags, order: order}
      table.sort rows, (a, b) -> if a.time == b.time then a.order < b.order else a.time < b.time
      compact = {}
      for row in *rows
        if #compact > 0 and compact[#compact].time == row.time
          compact[#compact] = row
        else
          compact[#compact + 1] = row
      rows = compact
      return "" if #rows == 0
      accel = if state.use_accel then state.accel else nil
      payload = {rows[1].tags}
      for i = 2, #rows
        prev = rows[i - 1]
        row = rows[i]
        payload[#payload + 1] = transformTag prev.time, row.time, row.tags, accel
      table.concat payload

    buildChain = (line, state) ->
      state = normalizeChainState state
      if state.chain_shape == "Manual keyframes"
        buildManualChain line, state
      else
        buildShapeChain line, state

    applyChain = (subs, sel, state) ->
      updates, errors = {}, {}
      state = normalizeChainState state
      collection = AssContext.fromSubtitles subs
      for i in *Obake.Selection.dialogueIndices subs, sel
        LineOps.checkCancelled!
        line = AssContext.toLine subs[i], AMLine, {collection: collection}
        dur = lineDuration line
        if dur <= 0
          errors[#errors + 1] = "#{Obake.L('line')} #{i}: #{Obake.L('zero_duration')}"
        else
          payload = buildChain line, state
          if payload != ""
            text = line.text or ""
            text = stripTransforms text if state.strip_existing
            line.text = injectTransformFirst text, payload
            updates[#updates + 1] = {index: i, line: line}
      if #errors > 0
        showMessage table.concat errors, "\n"
        return false
      if #updates > 0
        okApply, apply_error = Obake.Lines.commitUpdates subs, updates, "Obake - Apply chain"
        unless okApply
          showMessage Obake.L("not_applied") .. tostring(apply_error)
          return false
        return true
      showMessage Obake.L("no_transform_chain")
      false

    readChainState = (res, count, previous = {}) ->
      state = {
        time_unit: res.time_unit
        chain_shape: res.chain_shape
        strip_existing: res.strip_existing
        use_accel: res.use_accel
        accel: res.accel
        shape_val: res.shape_val
        delay_mode: res.delay_mode
        delay_val: res.delay_val
        rows: {}
      }
      for i = 1, count
        row = previous[i] or {}
        state.rows[#state.rows + 1] = {
          time: finiteNumber(res["time#{i}"]) or row.time or 0
          tags: tostring(res["tags#{i}"] or row.tags or "")
        }
      normalizeChainState state

    commonTagRows = ->
      math.ceil #commonTags / commonTagColumns

    addCommonTagGrid = (gui, y) ->
      gui[#gui + 1] = {class: "label", label: Obake.L("common_tags"), x: 0, y: y, width: CHAIN_DIALOG_W}
      for i, tag in ipairs commonTags
        index = i - 1
        col = index % commonTagColumns
        row = math.floor index / commonTagColumns
        gui[#gui + 1] = {
          class: "textbox"
          name: "common#{i}"
          text: tag
          x: col * COMMON_TAG_W
          y: y + 1 + row
          width: COMMON_TAG_W
          height: 1
        }
      y + 1 + commonTagRows!

    buildChainGui = (state, page = 1) ->
      state = normalizeChainState state
      shape_items, shapeMap, shapeShown = Obake.dropdownData chainShapes
      delay_items, delayMap, delayShown = Obake.dropdownData delayModes
      gui = {}
      controls_y = addCommonTagGrid(gui, 0) + 1
      gui[#gui + 1] = {class: "label", label: Obake.L("time_unit"), x: 0, y: controls_y, width: 3}
      gui[#gui + 1] = {class: "dropdown", name: "time_unit", items: Obake.localizedItems(timeUnits), value: Obake.choiceLabel(state.time_unit), x: 3, y: controls_y, width: 5}
      gui[#gui + 1] = {class: "checkbox", name: "strip_existing", label: Obake.L("strip_existing_t"), value: state.strip_existing, x: 9, y: controls_y, width: 8}
      gui[#gui + 1] = {class: "checkbox", name: "use_accel", label: Obake.L("accel"), value: state.use_accel, x: 18, y: controls_y, width: 2}
      gui[#gui + 1] = {class: "floatedit", name: "accel", value: state.accel, min: 0, x: 20, y: controls_y, width: 3}
      gui[#gui + 1] = {class: "label", label: Obake.L("shape"), x: 0, y: controls_y + 1, width: 3}
      gui[#gui + 1] = {class: "dropdown", name: "chain_shape", items: shape_items, value: Obake.shownChoice(shapeShown, state.chain_shape), x: 3, y: controls_y + 1, width: 7}
      gui[#gui + 1] = {class: "label", label: Obake.L("value"), x: 11, y: controls_y + 1, width: 3}
      gui[#gui + 1] = {class: "floatedit", name: "shape_val", value: state.shape_val, min: 0, x: 14, y: controls_y + 1, width: 3}
      gui[#gui + 1] = {class: "label", label: Obake.L("delay"), x: 0, y: controls_y + 2, width: 3}
      gui[#gui + 1] = {class: "dropdown", name: "delay_mode", items: delay_items, value: Obake.shownChoice(delayShown, state.delay_mode), x: 3, y: controls_y + 2, width: 7}
      gui[#gui + 1] = {class: "floatedit", name: "delay_val", value: state.delay_val, min: 0, x: 11, y: controls_y + 2, width: 3}
      header_y = controls_y + 4
      gui[#gui + 1] = {class: "label", label: Obake.L("time"), x: 0, y: header_y, width: 3}
      gui[#gui + 1] = {class: "label", label: Obake.L("tags"), x: 3, y: header_y, width: CHAIN_DIALOG_W - 3}
      y = header_y + 1
      first = (page - 1) * CONSTANTS.CHAIN_PAGE_ROWS + 1
      last = math.min #state.rows, first + CONSTANTS.CHAIN_PAGE_ROWS - 1
      gui[#gui + 1] = {class: "label", label: "#{first}-#{last} / #{#state.rows}", x: 0, y: y, width: CHAIN_DIALOG_W}
      y += 1
      for i = first, last
        row = state.rows[i]
        gui[#gui + 1] = {class: "edit", name: "time#{i}", value: formatNumber(row.time, 3), x: 0, y: y + i - first, width: 3}
        gui[#gui + 1] = {class: "textbox", name: "tags#{i}", text: row.tags, x: 3, y: y + i - first, width: CHAIN_DIALOG_W - 3, height: 1}
      gui, shapeMap, delayMap

    showChainOptions = ->
      state = normalizeChainState Obake.settings\values "chain"
      page = 1
      while true
        page = clamp page, 1, math.ceil(#state.rows / CONSTANTS.CHAIN_PAGE_ROWS)
        gui, shapeMap, delayMap = buildChainGui state, page
        previous = if current_language == "es" then "Anterior" else "Previous"
        following = if current_language == "es" then "Siguiente" else "Next"
        button, res = aegisub.dialog.display gui, {Obake.L("apply"), "Add+", "Rem-", previous, following, Obake.L("reset"), Obake.L("cancel")}, {ok: Obake.L("apply"), close: Obake.L("cancel")}
        return nil if button == Obake.L("cancel") or not button
        if button == Obake.L("reset")
          state = normalizeChainState {}
          continue
        res.time_unit = Obake.choiceRaw res.time_unit
        res.chain_shape = Obake.rawChoice shapeMap, res.chain_shape
        res.delay_mode = Obake.rawChoice delayMap, res.delay_mode
        state = readChainState res, #state.rows, state.rows
        switch button
          when "Add+"
            last = state.rows[#state.rows]
            state.rows[#state.rows + 1] = {time: last.time, tags: last.tags}
            page = math.ceil #state.rows / CONSTANTS.CHAIN_PAGE_ROWS
          when "Rem-"
            table.remove state.rows if #state.rows > 2
          when previous
            page -= 1
          when following
            page += 1
          when Obake.L("apply")
            Obake.settings\update "chain", state
            Obake.writeConfig Obake.settings
            return state

    htmlColorControls = (x, y, color1, color2 = nil) ->
      out = {
        {class: "label", label: Obake.L("color1"), x: x, y: y, width: 2}
        {class: "color", name: "fx_color", value: color1, x: x + 2, y: y, width: 2, height: 2}
      }
      if color2 != nil
        out[#out + 1] = {class: "label", label: Obake.L("color2"), x: x + 5, y: y, width: 2}
        out[#out + 1] = {class: "color", name: "fx_color2", value: color2, x: x + 7, y: y, width: 2, height: 2}
      out

    showFxOptions = ->
      saved = Obake.settings\values "fx"
      fx_items, fxMap, fxShown = Obake.dropdownData fxItems
      gui = {
        {class: "label", label: "FX:", x: 0, y: 0, width: 2}
        {class: "dropdown", name: "fx_preset", items: fx_items, value: Obake.shownChoice(fxShown, saved.fx_preset), x: 2, y: 0, width: 8}
        {class: "checkbox", name: "strip_existing", label: Obake.L("strip_existing_t"), value: saved.strip_existing, x: 0, y: 1, width: 6}
        {class: "checkbox", name: "use_accel", label: Obake.L("accel"), value: saved.use_accel, x: 6, y: 1, width: 2}
        {class: "floatedit", name: "accel", value: saved.accel, min: 0, x: 8, y: 1, width: 3}
        {class: "label", label: Obake.L("step_ms"), x: 0, y: 2, width: 2}
        {class: "intedit", name: "fx_step_ms", value: saved.fx_step_ms, min: 1, x: 2, y: 2, width: 3}
        {class: "label", label: Obake.L("amount"), x: 6, y: 2, width: 2}
        {class: "floatedit", name: "fx_amount", value: saved.fx_amount, x: 8, y: 2, width: 3}
      }
      for item in *htmlColorControls 0, 4, saved.fx_color, saved.fx_color2
        gui[#gui + 1] = item
      button, res = aegisub.dialog.display gui, {Obake.L("apply"), Obake.L("cancel")}, {ok: Obake.L("apply"), close: Obake.L("cancel")}
      return nil unless button == Obake.L("apply")
      res.fx_preset = Obake.rawChoice fxMap, res.fx_preset
      Obake.settings\update "fx", res
      Obake.writeConfig Obake.settings
      res.fx_color = htmlToAss res.fx_color
      res.fx_color2 = htmlToAss res.fx_color2
      res

    showPresetOptions = ->
      saved = Obake.settings\values "preset"
      preset_items, presetMap, presetShown = Obake.dropdownData CAL_PRESETS
      preset = colorPreset saved.cal_preset
      gui = {
        {class: "label", label: Obake.L("preset"), x: 0, y: 0, width: 2}
        {class: "dropdown", name: "cal_preset", items: preset_items, value: Obake.shownChoice(presetShown, preset and preset.name), x: 2, y: 0, width: 9}
      }
      button, res = aegisub.dialog.display gui, {Obake.L("apply"), Obake.L("cancel")}, {ok: Obake.L("apply"), close: Obake.L("cancel")}
      return nil unless button == Obake.L("apply")
      res.cal_preset = Obake.rawChoice presetMap, res.cal_preset
      Obake.settings\update "preset", res
      Obake.writeConfig Obake.settings
      res

    showBorderOptions = ->
      saved = Obake.settings\values "border"
      gui = {
        {class: "checkbox", name: "use_bord1", label: "B1", value: saved.use_bord1, x: 0, y: 0, width: 2}
        {class: "floatedit", name: "bord1", value: saved.bord1, min: 0, x: 2, y: 0, width: 3}
        {class: "color", name: "color1", value: saved.color1, x: 5, y: 0, width: 2, height: 2}
        {class: "checkbox", name: "use_bord2", label: "B2", value: saved.use_bord2, x: 0, y: 2, width: 2}
        {class: "floatedit", name: "bord2", value: saved.bord2, min: 0, x: 2, y: 2, width: 3}
        {class: "color", name: "color2", value: saved.color2, x: 5, y: 2, width: 2, height: 2}
        {class: "checkbox", name: "use_bord3", label: "B3", value: saved.use_bord3, x: 0, y: 4, width: 2}
        {class: "floatedit", name: "bord3", value: saved.bord3, min: 0, x: 2, y: 4, width: 3}
        {class: "color", name: "color3", value: saved.color3, x: 5, y: 4, width: 2, height: 2}
        {class: "checkbox", name: "use_bord4", label: "B4", value: saved.use_bord4, x: 0, y: 6, width: 2}
        {class: "floatedit", name: "bord4", value: saved.bord4, min: 0, x: 2, y: 6, width: 3}
        {class: "color", name: "color4", value: saved.color4, x: 5, y: 6, width: 2, height: 2}
      }
      button, res = aegisub.dialog.display gui, {Obake.L("apply"), Obake.L("cancel")}, {ok: Obake.L("apply"), close: Obake.L("cancel")}
      return nil unless button == Obake.L("apply")
      Obake.settings\update "border", res
      Obake.writeConfig Obake.settings
      res.color1 = htmlToAss res.color1
      res.color2 = htmlToAss res.color2
      res.color3 = htmlToAss res.color3
      res.color4 = htmlToAss res.color4
      res

    gunConfigState = (interface) ->
      state = {}
      for _, item in pairs interface.main
        if item.config and item.name
          state[item.name] = item.value
      state

    gunBuildInterface = (found, state) ->
      state or= gunDefaults
      main = {
        title: {class: "label", label: "Gunfight of Tags", x: 0, y: 0, width: 16, height: 1}
        min_label: {class: "label", label: Obake.choiceLabel("Min"), x: 0, y: 1, width: 2, height: 1}
        min_delta: {class: "floatedit", name: "min_delta", value: state.min_delta, config: true, x: 2, y: 1, width: 3, height: 1}
        max_label: {class: "label", label: Obake.choiceLabel("Max"), x: 5, y: 1, width: 2, height: 1}
        max_delta: {class: "floatedit", name: "max_delta", value: state.max_delta, config: true, x: 7, y: 1, width: 3, height: 1}
        step_label: {class: "label", label: Obake.choiceLabel("Step"), x: 10, y: 1, width: 2, height: 1}
        step: {class: "floatedit", name: "step", value: state.step, min: 0, config: true, x: 12, y: 1, width: 3, height: 1}
        dec_label: {class: "label", label: "Dec", x: 0, y: 2, width: 2, height: 1}
        decimals: {class: "intedit", name: "decimals", value: state.decimals, min: 0, max: 8, config: true, x: 2, y: 2, width: 2, height: 1}
        seed_label: {class: "label", label: Obake.choiceLabel("Seed"), x: 4, y: 2, width: 2, height: 1}
        seed: {class: "intedit", name: "seed", value: state.seed, min: 0, max: CONSTANTS.MAX_RANDOM_SEED, config: true, x: 6, y: 2, width: 4, height: 1}
        fbf_label: {class: "label", label: Obake.L("fbf_period"), x: 10, y: 2, width: 3, height: 1}
        fbf_period: {class: "intedit", name: "fbf_period", value: state.fbf_period, min: 1, config: true, x: 13, y: 2, width: 3, height: 1}
        scope_label: {class: "label", label: Obake.choiceLabel("Link"), x: 0, y: 3, width: 2, height: 1}
        random_scope: {class: "dropdown", name: "random_scope", items: Obake.localizedItems(GUN_RANDOM_SCOPES), value: Obake.choiceLabel(gunChoiceOrDefault(state.random_scope, GUN_RANDOM_SCOPES, gunDefaults.random_scope)), config: true, x: 2, y: 3, width: 4, height: 1}
        show_report: {class: "checkbox", name: "show_report", label: Obake.choiceLabel("Report"), value: state.show_report, config: true, x: 8, y: 3, width: 3, height: 1}
        selection_as_fbf_unit: {class: "checkbox", name: "selection_as_fbf_unit", label: Obake.L("selection_as_fbf_unit"), value: state.selection_as_fbf_unit != false, config: true, x: 0, y: 4, width: 10, height: 1}
        use_x: {class: "checkbox", name: "use_x", label: Obake.choiceLabel("X coords"), value: state.use_x, config: true, x: 0, y: 5, width: 2, height: 1}
        use_y: {class: "checkbox", name: "use_y", label: Obake.choiceLabel("Y coords"), value: state.use_y, config: true, x: 2, y: 5, width: 2, height: 1}
        use_scalar: {class: "checkbox", name: "use_scalar", label: Obake.choiceLabel("Scalar/discrete"), value: state.use_scalar, config: true, x: 4, y: 5, width: 3, height: 1}
        use_time: {class: "checkbox", name: "use_time", label: Obake.choiceLabel("Times"), value: state.use_time, config: true, x: 7, y: 5, width: 2, height: 1}
        include_transform_inner: {class: "checkbox", name: "include_transform_inner", label: Obake.choiceLabel("Inside \\t"), value: state.include_transform_inner, config: true, x: 0, y: 6, width: 2, height: 1}
        include_transform_args: {class: "checkbox", name: "include_transform_args", label: Obake.choiceLabel("\\t args"), value: state.include_transform_args, config: true, x: 2, y: 6, width: 2, height: 1}
        include_auto_blocks: {class: "checkbox", name: "include_auto_blocks", label: Obake.choiceLabel("{*} blocks"), value: state.include_auto_blocks, config: true, x: 4, y: 6, width: 2, height: 1}
        clamp_nonnegative: {class: "checkbox", name: "clamp_nonnegative", label: Obake.choiceLabel("Clamp >=0"), value: state.clamp_nonnegative, config: true, x: 6, y: 6, width: 2, height: 1}
        protect_discrete: {class: "checkbox", name: "protect_discrete", label: Obake.choiceLabel("Discrete safe"), value: state.protect_discrete, config: true, x: 8, y: 6, width: 2, height: 1}
        note: {class: "label", label: Obake.choiceLabel("Tags in the selection and their counts"), x: 0, y: 7, width: 16, height: 1}
      }
      row0 = 9
      shown = 0
      for def in *gunTagDefs
        meta = found[def.key]
        if meta
          col = shown % 6
          row = math.floor shown / 6
          main["tag_" .. def.key] = {
            class: "checkbox"
            name: "tag_" .. def.key
            label: def.label .. " (" .. tostring(meta.count) .. ")"
            value: state["tag_" .. def.key] == true
            config: true
            x: col * 2
            y: row0 + row
            width: 2
            height: 1
          }
          shown += 1
      main.no_tags = {class: "label", label: Obake.L("no_numeric_tags"), x: 0, y: row0, width: 8, height: 1} if shown == 0
      {main: main}

    gunReadStateFromResult = (result, found) ->
      state = {}
      for key, value in pairs gunDefaults
        state[key] = value
      state.min_delta = finiteNumber(result.min_delta) or gunDefaults.min_delta
      state.max_delta = finiteNumber(result.max_delta) or gunDefaults.max_delta
      state.step = math.max 0, finiteNumber(result.step) or gunDefaults.step
      state.decimals = clamp roundInteger(result.decimals), 0, 8
      state.seed = clamp roundInteger(result.seed), 0, CONSTANTS.MAX_RANDOM_SEED
      state.random_scope = gunChoiceOrDefault Obake.choiceRaw(result.random_scope), GUN_RANDOM_SCOPES, gunDefaults.random_scope
      state.use_x = result.use_x == true
      state.use_y = result.use_y == true
      state.use_scalar = result.use_scalar == true
      state.use_time = result.use_time == true
      state.include_transform_inner = result.include_transform_inner == true
      state.include_transform_args = result.include_transform_args == true
      state.include_auto_blocks = result.include_auto_blocks == true
      state.clamp_nonnegative = result.clamp_nonnegative == true
      state.protect_discrete = result.protect_discrete == true
      state.show_report = result.show_report == true
      state.fbf_period = math.max 1, roundInteger(result.fbf_period)
      state.selection_as_fbf_unit = result.selection_as_fbf_unit == true
      for def in *gunTagDefs
        state["tag_" .. def.key] = result["tag_" .. def.key] == true if found[def.key]
      state

    showGunfightOptions = (subs, sel) ->
      includeAuto = gunDefaults.include_auto_blocks
      found = gunCollectNumericTags subs or {}, sel or {}, includeAuto
      cfg = nil
      while true
        interface = gunBuildInterface found, gunDefaults
        options = Obake.ConfigHandler interface, gunConfigFile, true, gunConfigVersion
        options\read!
        options\updateInterface "main"
        state = gunConfigState interface
        if cfg
          for key, value in pairs cfg
            state[key] = value
        while true
          interface = gunBuildInterface found, state
          button, result = aegisub.dialog.display interface.main, {Obake.L("apply"), Obake.choiceLabel("All"), Obake.choiceLabel("Clear"), Obake.L("cancel")}, {ok: Obake.L("apply"), close: Obake.L("cancel")}
          return nil unless button and button != Obake.L("cancel")
          state = gunReadStateFromResult result, found
          if button == Obake.choiceLabel("All")
            for def in *gunTagDefs
              state["tag_" .. def.key] = true if found[def.key]
            continue
          if button == Obake.choiceLabel("Clear")
            for def in *gunTagDefs
              state["tag_" .. def.key] = false if found[def.key]
            continue
          cfg = state
          break
        if cfg.include_auto_blocks == includeAuto
          options = Obake.ConfigHandler (gunBuildInterface found, cfg), gunConfigFile, true, gunConfigVersion
          options\updateConfiguration cfg, "main"
          Obake.writeConfig options
          cfg.operation = "Gunfight of Tags"
          return cfg
        includeAuto = cfg.include_auto_blocks
        found = gunCollectNumericTags subs or {}, sel or {}, includeAuto

    showZigzagOptions = ->
      gui = {
        period_label: {class: "label", label: Obake.L("zigzag_period"), x: 0, y: 0, width: 2}
        period_frames: {class: "intedit", name: "period_frames", value: ZIGZAG_DEFAULTS.period_frames, min: 1, x: 2, y: 0, width: 2, config: true}
      }
      options = Obake.ConfigHandler {main: gui}, zigzagConfigFile, true, script_version
      options\read!
      options\updateInterface "main"
      button, res = aegisub.dialog.display gui, {Obake.L("apply"), Obake.L("cancel")}, {ok: Obake.L("apply"), close: Obake.L("cancel")}
      return nil unless button == Obake.L("apply")
      res.period_frames = math.max 1, roundInteger(res.period_frames)
      options\updateConfiguration res, "main"
      Obake.writeConfig options
      res

    WINDOW_W = 24
    PICKER_HELP_H = 10

    Obake.pickerHelpText = (operation) ->
      Obake.actionHelp(operation) or Obake.L("select_action")

    Obake.actionPickerGui = (operation) ->
      items, to_raw, toShown = Obake.dropdownData OPERATIONS, Obake.operationLabel
      gui = {
        {class: "label", label: Obake.L("action"), x: 0, y: 0, width: 3}
        {class: "dropdown", name: "operation", items: items, value: Obake.shownChoice(toShown, operation or DEFAULTS.operation), x: 3, y: 0, width: WINDOW_W - 3}
        {class: "textbox", value: Obake.pickerHelpText(operation or DEFAULTS.operation), x: 0, y: 1, width: WINDOW_W, height: PICKER_HELP_H}
      }
      gui, to_raw, toShown

    Obake.actionPicker = ->
      saved = Obake.settings\values "main"
      saveOperation = (chosen) ->
        Obake.settings\update "main", {operation: chosen}
        Obake.writeConfig Obake.settings
      onHelp = (chosen) -> saveOperation chosen
      onLanguage = (chosen) ->
        saveOperation chosen
        Obake.toggleLanguage!
      onRun = (chosen) -> saveOperation chosen
      Obake.UI.chooseAction {
        current: saved.operation
        build: (current) ->
          gui, to_raw = Obake.actionPickerGui current
          gui, {to_raw: to_raw}
        buttons: ->
          run, help, language, cancel = Obake.L("run"), Obake.L("help"), Obake.L("language"), Obake.L("cancel")
          {run: run, help: help, language: language, cancel: cancel, order: {run, help, language, cancel}}
        read: (result, current, context) ->
          Obake.rawOperationChoice context.to_raw, result and result.operation or current
        on_help: onHelp
        on_language: onLanguage
        on_run: onRun
      }

    Obake.actionHelpPicker = ->
      current = DEFAULTS.operation
      while true
        gui, to_raw = Obake.actionPickerGui current
        btn_help, btnLanguage, btn_close = Obake.L("help"), Obake.L("language"), Obake.L("close")
        button, res = aegisub.dialog.display gui, {btn_help, btnLanguage, btn_close}, {ok: btn_help, close: btn_close}
        if button == btn_help
          current = Obake.rawOperationChoice to_raw, res and res.operation or current
        elseif button == btnLanguage
          current = Obake.rawOperationChoice to_raw, res and res.operation or current
          Obake.toggleLanguage!
        else
          return

    Obake.showActionOptions = (operation, subs, sel) ->
      spec = Obake.Operations[operation]
      return nil unless spec
      return {operation: operation} if spec.direct
      spec.options subs, sel if spec.options

    Obake.Selection.dialogueIndices = (subs, sel) ->
      LineOps.normalizeIndices subs, sel, (line) -> isDialogue line

    Obake.Selection.dialogueRecords = (subs, sel, requireAll = false) ->
      records = LineOps.selectedLines subs, sel, ((line) -> isDialogue line), requireAll
      records

    Obake.Selection.descending = (indices) ->
      out = [i for i in *(indices or {})]
      table.sort out, (a, b) -> a > b
      out

    Obake.Lines.replaceOneWithMany = (subs, index, lines) ->
      return false unless lines and #lines > 0
      subs.delete index
      LineOps.insertLines subs, {{index: index, lines: lines}}
      true

    Obake.Lines.commitUpdates = (subs, updates, undoName) ->
      return false, "No updates." unless updates and #updates > 0
      pcall ->
        LineOps.transaction subs, undoName, ->
          for update in *updates
            LineOps.checkCancelled!
            subs[update.index] = update.line
          LineOps.checkCancelled!

    Obake.Lines.commitReplacements = (subs, plans, undoName, onApplied = nil) ->
      return false, "No replacement plans." unless plans and #plans > 0
      ordered = [plan for plan in *plans]
      table.sort ordered, (a, b) -> a.index > b.index
      ok, err = pcall ->
        LineOps.transaction subs, undoName, ->
          for position, plan in ipairs ordered
            LineOps.checkCancelled!
            error "Invalid empty replacement plan for line #{plan.index}." unless plan.lines and Obake.Lines.replaceOneWithMany(subs, plan.index, plan.lines)
            onApplied plan, position, #ordered if onApplied
          LineOps.checkCancelled!
      if ok
        selected, offset = {}, 0
        for n = #ordered, 1, -1
          plan = ordered[n]
          for row = 1, #plan.lines
            selected[#selected + 1] = plan.index + offset + row - 1
          offset += #plan.lines - 1
        Obake.Lines.resultSelection = selected
      ok, err

    Obake.Lines.replacementPlans = (subs, sel, builder) ->
      plans, errors = {}, {}
      for index in *Obake.Selection.dialogueIndices(subs, sel)
        LineOps.checkCancelled!
        lines, err = builder subs[index], index
        if lines and #lines > 0
          plans[#plans + 1] = {index: index, lines: lines}
        elseif err
          errors[#errors + 1] = "#{Obake.L('line')} #{index}: #{err}"
      plans, errors

    gunSelectedTags = (cfg) ->
      selected = {}
      for def in *gunTagDefs
        selected[def.key] = true if cfg["tag_" .. def.key]
      selected

    gunProcessLine = (line, selected, cfg, sequenceIndex, cache = nil, random = nil) ->
      nextText, count = gunProcessText line.text or "", selected, cfg, sequenceIndex, cache, random
      out = cloneLine line
      out.text = nextText
      out, count, nextText != (line.text or "")

    sampleSlice = (source, slice, collection, text = nil) ->
      line = AssContext.toLine source, AMLine, {collection: collection}
      line.text = text if text
      offset = slice.sample - source.start_time
      line.text = AssContext.sampleTransforms line, offset, ASS, AMLine
      if line.text\find "\\move(", 1, true
        line.text = AssContext.samplePosition line.text, lineDuration(source), offset
      line.text = AssContext.sampleFade line, line.text, offset
      AssContext.shiftFrameKaraoke line, source.start_time, slice.start_time
      line.start_time, line.end_time = slice.start_time, slice.end_time
      line

    Obake.prepareEndpoints = (subs, index) ->
      source = subs[index]
      return false unless isDialogue source
      slices, err = frameSlices source.start_time, source.end_time, 1, true
      unless slices and #slices > 0
        showMessage err or Obake.L("no_fbf_slices")
        return false
      collection = AssContext.fromSubtitles subs
      lines = [sampleSlice(source, slice, collection) for slice in *slices]
      source.comment = true
      LineOps.transaction subs, "Obake - In-Out tags", ->
        LineOps.checkCancelled!
        subs[index] = source
        LineOps.insertLines subs, {{index: index + 1, lines: lines}}
      Obake.Lines.resultSelection = [index + n for n = 1, #lines]
      true

    gunFbfLinesForLine = (line, selected, cfg, sequenceStart = 1, random = nil, collection = nil) ->
      slices, err = frameSlices line.start_time, line.end_time, cfg.fbf_period
      return nil, err if err
      return nil, Obake.L("no_fbf_slices") unless slices and #slices > 0
      out = {}
      changed_tags = 0
      changedText = 0
      for n, slice in ipairs slices
        LineOps.checkCancelled!
        text, count = gunProcessText line.text, selected, cfg, sequenceStart + n - 1, nil, random
        out[#out + 1] = sampleSlice line, slice, collection, text
        changed_tags += count
        changedText += 1 if text != line.text
      out, nil, changed_tags, changedText

    applyGunfightOfTags = (subs, sel, cfg) ->
      cfg or= gunDefaults
      selected = gunSelectedTags cfg
      unless gunHasAnySelected selected
        showMessage Obake.L("select_gun_tag")
        return false
      indices = Obake.Selection.dialogueIndices subs, sel
      unless #indices > 0
        showMessage Obake.L("no_lines_changed")
        return false
      if (finiteNumber(cfg.min_delta) or 0) == 0 and (finiteNumber(cfg.max_delta) or 0) == 0
        showMessage Obake.L("gun_no_change")
        return false
      random, seed_used = makeRandom cfg.seed
      changed_lines, changed_tags, produced_lines, skipped = 0, 0, 0, 0
      period = math.max 1, roundInteger(finiteNumber(cfg.fbf_period) or 1)
      recognizedFbf = cfg.show_report and cfg.selection_as_fbf_unit and #indices > 1 and selectionIsSingleFrameFbf(subs, indices)
      if cfg.selection_as_fbf_unit and #indices > 1
        cache, updates = {}, {}
        for n, index in ipairs indices
          LineOps.checkCancelled!
          line = subs[index]
          group = math.floor((n - 1) / period) + 1
          cache = {} if (n - 1) % period == 0
          next_line, count, changed = gunProcessLine line, selected, cfg, group, cache, random
          if changed
            updates[#updates + 1] = {index: index, line: next_line}
            changed_lines += 1
          changed_tags += count
          aegisub.progress.set math.floor 100 * n / math.max(1, #indices)
        if #updates > 0
          okApply, apply_error = Obake.Lines.commitUpdates subs, updates, "Obake - Gunfight of Tags"
          unless okApply
            showMessage Obake.L("not_applied") .. tostring(apply_error)
            return false
      else
        plans = {}
        collection = AssContext.fromSubtitles subs
        for index in *indices
          line = subs[index]
          lines, err, count, changedText = gunFbfLinesForLine line, selected, cfg, 1, random, collection
          if err
            showMessage "#{Obake.L('line')} #{index}: #{err}"
            return false
          if changedText and changedText > 0
            plans[#plans + 1] = {index: index, lines: lines, count: count or 0}
          else
            skipped += 1
        if #plans > 0
          okApply, apply_error = Obake.Lines.commitReplacements subs, plans, "Obake - Gunfight of Tags", (plan, completed, total) ->
            produced_lines += #plan.lines
            changed_lines += 1
            changed_tags += plan.count
            aegisub.progress.set math.floor 100 * completed / math.max(1, total)
          unless okApply
            showMessage Obake.L("not_applied") .. tostring(apply_error)
            return false
      if changed_lines == 0 and produced_lines == 0
        showMessage Obake.L("gun_no_change")
        return false
      if cfg.show_report
        detail = string.format Obake.L("gun_report"), changed_tags, changed_lines, seed_used
        detail ..= "\n" .. Obake.L("gun_frames") if recognizedFbf
        detail ..= "\n" .. string.format(Obake.L("gun_produced"), produced_lines) if produced_lines > 0
        detail ..= "\n" .. string.format(Obake.L("gun_skipped"), skipped) if skipped > 0
        showMessage detail
      true

    applyZigzagLines = (subs, sel, cfg) ->
      cfg or= ZIGZAG_DEFAULTS
      indices = Obake.Selection.dialogueIndices subs, sel
      unless #indices >= 2
        showMessage Obake.L("zigzag_need_lines")
        return false
      templates = {}
      collection = AssContext.fromSubtitles subs
      startMs, endMs = nil, nil
      for index in *indices
        line = cloneLine subs[index]
        templates[#templates + 1] = line
        startMs = line.start_time if not startMs or line.start_time < startMs
        endMs = line.end_time if not endMs or line.end_time > endMs
      slices, err = frameSlices startMs, endMs, cfg.period_frames
      if err
        showMessage err
        return false
      unless slices and #slices > 0
        showMessage Obake.L("no_fbf_slices")
        return false
      out = {}
      for n, slice in ipairs slices
        LineOps.checkCancelled!
        source = templates[((n - 1) % #templates) + 1]
        line = sampleSlice source, slice, collection
        line.comment = false
        out[#out + 1] = line
      insertAt = indices[1]
      okApply, apply_error = pcall ->
        LineOps.transaction subs, "Obake - ZigZag lines", ->
          for index in *Obake.Selection.descending indices
            subs.delete index
          LineOps.insertLines subs, {{index: insertAt, lines: out}}
      unless okApply
        showMessage Obake.L("not_applied") .. tostring(apply_error)
        return false
      Obake.Lines.resultSelection = [insertAt + n - 1 for n = 1, #out]
      showMessage string.format Obake.L("zigzag_created"), #out
      true

    stampMarker = (line, prefix, seq) ->
      line.effect = line.effect or ""
      cleaned = trim tostring(line.effect)\gsub("%[" .. prefix .. "%-%d+%]", "")\gsub("%s+", " ")
      marker = string.format "[%s-%03d]", prefix, tonumber(seq) or 1
      line.effect = if cleaned != "" then marker .. " " .. cleaned else marker

    markerCounter = 0
    nextMarker = ->
      markerCounter += 1
      markerCounter

    resetMarkers = ->
      markerCounter = 0

    lineLayer = (line) ->
      tonumber(line and line.layer) or 0

    Obake.OUTLINE_TAGS = {"outline", "outline_x", "outline_y"}
    Obake.SHADOW_TAGS = {"shadow", "shadow_x", "shadow_y"}

    Obake.layerOverrideBlock = (content) ->
      raw = trim tostring(content or "")
      first = raw\sub 1, 1
      first == "\\" or ((first == "*" or first == ">") and raw\sub(2, 2) == "\\")

    Obake.removeLayerTagsFromBlock = (block, removeSet) ->
      frameFor = (content, prefix = "", suffix = "", require_tag = false) ->
        {
          block: content
          tags: Obake.Tags.parseBlock content
          index: 1
          pos: 1
          out: {}
          prefix: prefix
          suffix: suffix
          require_tag: require_tag
        }

      stack = {frameFor block}
      while #stack > 0
        frame = stack[#stack]
        tag = frame.tags[frame.index]
        unless tag
          frame.out[#frame.out + 1] = frame.block\sub frame.pos
          cleaned = table.concat frame.out
          table.remove stack
          return cleaned if #stack == 0
          parent = stack[#stack]
          if not frame.require_tag or cleaned\find("\\", 1, true)
            parent.out[#parent.out + 1] = frame.prefix .. cleaned .. frame.suffix
          continue

        frame.out[#frame.out + 1] = frame.block\sub frame.pos, tag.start_pos - 1
        frame.pos = tag.end_pos + 1
        frame.index += 1
        canonical = AssContext.tagName tag.name
        continue if removeSet[canonical]

        raw = tag.raw
        if canonical == "transform"
          openPos = raw\find "(", 1, true
          if openPos and raw\sub(-1) == ")"
            inner = raw\sub openPos + 1, -2
            tagPos = inner\find "\\", 1, true
            if tagPos
              prefix = raw\sub(1, openPos) .. inner\sub(1, tagPos - 1)
              stack[#stack + 1] = frameFor inner\sub(tagPos), prefix, ")", true
              continue
        frame.out[#frame.out + 1] = raw
      ""

    Obake.removeLayerTags = (text, names) ->
      removeSet = {}
      removeSet[name] = true for name in *AssContext.tagNames names
      text = tostring(text or "")
      out = {}
      pos = 1
      for block in *Obake.Tags.iterBlocks text
        out[#out + 1] = text\sub pos, block.open_pos - 1
        if Obake.layerOverrideBlock block.content
          cleaned = Obake.removeLayerTagsFromBlock block.content, removeSet
          out[#out + 1] = "{" .. cleaned .. "}" if trim(cleaned) != ""
        else
          out[#out + 1] = text\sub block.open_pos, block.close_pos
        pos = block.close_pos + 1
      out[#out + 1] = text\sub pos
      table.concat out

    Obake.appendLayerTags = (text, payload) ->
      return tostring(text or "") unless payload and payload != ""
      text = tostring(text or "")
      out = {}
      pos = 1
      hasInitialOverride = false
      for block in *Obake.Tags.iterBlocks text
        out[#out + 1] = text\sub pos, block.open_pos - 1
        if Obake.layerOverrideBlock block.content
          out[#out + 1] = "{" .. block.content .. payload .. "}"
          hasInitialOverride = true if block.open_pos == 1
        else
          out[#out + 1] = text\sub block.open_pos, block.close_pos
        pos = block.close_pos + 1
      out[#out + 1] = text\sub pos
      result = table.concat out
      result = "{" .. payload .. "}" .. result unless hasInitialOverride
      result

    Obake.rewriteLayerTags = (text, names, payload) ->
      Obake.appendLayerTags Obake.removeLayerTags(text, names), payload

    Obake.fillOnlyText = (text) ->
      names = {}
      names[#names + 1] = name for name in *Obake.OUTLINE_TAGS
      names[#names + 1] = name for name in *Obake.SHADOW_TAGS
      Obake.rewriteLayerTags text, names, tagText("outline", 0) .. tagText("shadow", 0)

    Obake.borderOnlyText = (text, outline = nil, color = nil, clearShadow = true) ->
      names = {"color1", "alpha1"}
      payload = tagText "alpha1", 255
      if outline != nil
        names[#names + 1] = name for name in *Obake.OUTLINE_TAGS
        payload ..= tagText "outline", outline
      if color != nil
        names[#names + 1] = "color3"
        payload ..= colorTagText "color3", color
      if clearShadow
        names[#names + 1] = name for name in *Obake.SHADOW_TAGS
        payload ..= tagText "shadow", 0
      Obake.rewriteLayerTags text, names, payload

    Obake.withoutShadowText = (text) ->
      Obake.rewriteLayerTags text, Obake.SHADOW_TAGS, tagText("shadow", 0)

    Obake.exactBlurText = (text, value) ->
      Obake.rewriteLayerTags text, "blur", tagText("blur", value)

    Obake.explicitOutlineSize = (text, fallback = 2) ->
      largest = nil
      for block in *Obake.Tags.iterBlocks text
        continue unless Obake.layerOverrideBlock block.content
        for tag in *Obake.Tags.parseBlock block.content
          if tag.name == "bord" or tag.name == "xbord" or tag.name == "ybord"
            value = tonumber trim tag.value
            if value and value >= 0
              largest = math.max largest or 0, value
      if largest != nil then largest else fallback

    makeBorderLayers = (line, cfg) ->
      baseLayer = lineLayer line
      layers = {
        {use: cfg.use_bord1, size: tonumber(cfg.bord1) or 0, color: cfg.color1}
        {use: cfg.use_bord2, size: tonumber(cfg.bord2) or 0, color: cfg.color2}
        {use: cfg.use_bord3, size: tonumber(cfg.bord3) or 0, color: cfg.color3}
        {use: cfg.use_bord4, size: tonumber(cfg.bord4) or 0, color: cfg.color4}
      }
      used = [layer for layer in *layers when layer.use]
      return nil if #used == 0
      mid = nextMarker!
      out = {}
      fill = cloneLine line
      fill.text = Obake.fillOnlyText fill.text
      fill.layer = baseLayer + #used
      stampMarker fill, "CAL", mid
      out[#out + 1] = fill
      accumulated = 0
      depth = #used - 1
      for layer in *used
        accumulated += tonumber(layer.size) or 0
        border = cloneLine line
        border.text = Obake.borderOnlyText border.text, accumulated, layer.color
        border.layer = baseLayer + depth
        depth -= 1
        stampMarker border, "CAL", mid
        out[#out + 1] = border
      table.sort out, (a, b) -> lineLayer(a) < lineLayer(b)
      out

    applyBorderLayers = (subs, sel, cfg) ->
      cfg or= DEFAULTS
      resetMarkers!
      plans = Obake.Lines.replacementPlans subs, sel, (line) -> makeBorderLayers line, cfg
      if #plans > 0
        okApply, apply_error = Obake.Lines.commitReplacements subs, plans, "Obake - Border layers"
        unless okApply
          showMessage Obake.L("not_applied") .. tostring(apply_error)
          return false
        return true
      showMessage Obake.L("no_border_layers")
      false

    Obake.StylePresets.handlers.decompose = (line, context) ->
      border = cloneLine line
      fill = cloneLine line
      border.text = Obake.borderOnlyText border.text, nil, nil, false
      border.layer = context.base
      stampMarker border, "CAL", context.marker
      fill.text = Obake.fillOnlyText fill.text
      fill.layer = context.base + 1
      stampMarker fill, "CAL", context.marker
      {border, fill}

    Obake.StylePresets.handlers.blurGlow = (line, context) ->
      glow = cloneLine line
      fill = cloneLine line
      glow.text = Obake.rewriteLayerTags glow.text, {"blur", "alpha"}, tagText("blur", 3) .. tagText("alpha", 128)
      glow.layer = context.base
      stampMarker glow, "CAL", context.marker
      fill.text = Obake.appendLayerTags fill.text, tagText("blur", 0.6) unless AssContext.firstTag fill.text, "blur"
      fill.layer = context.base + 1
      stampMarker fill, "CAL", context.marker
      {glow, fill}

    Obake.StylePresets.handlers.shadow_trick = (line, context) ->
      Obake.StylePresets.handlers.shadtrick line, context, true

    Obake.StylePresets.handlers.shadtrick = (line, context, classic = false) ->
      shad = cloneLine line
      front = cloneLine line
      shad.text = Obake.rewriteLayerTags shad.text,
        {"color1", "color2", "color3", "alpha", "alpha1", "alpha2", "alpha3", "alpha4", "shadow", "shadow_x", "shadow_y"},
        tagText("alpha", 255) .. tagText("alpha4", 0) .. tagText("shadow_x", 0.001) .. tagText("shadow_y", 0) .. (if classic then tagText("alpha1", 254) else "")
      shad.layer = context.base
      stampMarker shad, "CAL", context.marker
      front.text = Obake.withoutShadowText front.text
      front.layer = context.base + 1
      stampMarker front, "CAL", context.marker
      {shad, front}

    Obake.StylePresets.handlers.doubleBorderBlur = (line, context) ->
      top = cloneLine line
      middle = cloneLine line
      bottom = cloneLine line
      bord = Obake.explicitOutlineSize line.text, context.outline
      top.text = Obake.fillOnlyText top.text
      top.layer = context.base + 2
      stampMarker top, "CAL", context.marker
      middle.text = Obake.exactBlurText Obake.borderOnlyText(middle.text), 0.4
      middle.layer = context.base + 1
      stampMarker middle, "CAL", context.marker
      bottom.text = Obake.exactBlurText Obake.borderOnlyText(bottom.text, bord * 2), 2
      bottom.layer = context.base
      stampMarker bottom, "CAL", context.marker
      {bottom, middle, top}

    Obake.StylePresets.handlers.cleanLayers = (line) ->
      clean = cloneLine line
      clean.text = Obake.removeLayerTags clean.text, alphaTags
      clean.effect = trim tostring(clean.effect or "")\gsub("%[CAL%-%d+%]", "")\gsub("%s+", " ")
      clean.layer = 0
      {clean}

    presetLayers = (line, preset, styles) ->
      spec = colorPreset preset
      handler = spec and Obake.StylePresets.handlers[spec.handler]
      return nil unless handler
      style = styles and (styles[line.style] or styles.Default)
      handler line, {marker: nextMarker!, base: lineLayer(line), outline: finiteNumber(style and style.outline) or 2}

    applyColorPreset = (subs, sel, cfg) ->
      cfg or= DEFAULTS
      resetMarkers!
      styles = styleMap subs
      plans = Obake.Lines.replacementPlans subs, sel, (line) -> presetLayers line, cfg.cal_preset, styles
      if #plans > 0
        okApply, apply_error = Obake.Lines.commitReplacements subs, plans, "Obake - Color preset"
        unless okApply
          showMessage Obake.L("not_applied") .. tostring(apply_error)
          return false
        return true
      showMessage Obake.L("no_color_preset")
      false

    karaokeCue = (text) ->
      elapsed, seen = 0, 0
      text = tostring(text or "")
      for section in *LineOps.scanSections(text)
        if section.type == "override" and Obake.layerOverrideBlock(section.text)
          duration = nil
          for call in *LineOps.tagCalls("{" .. section.text .. "}", {"k", "kf", "ko", "kt"})
            continue unless call.top_level
            value = finiteNumber call.value
            continue unless value and value >= 0
            if call.name == "kt"
              elapsed = value * 10
            else
              duration = math.floor(value * 10 + 0.5)
          if duration
            seen += 1
            if seen == 2
              return elapsed, stripKaraokeTags(text\sub(1, section.start - 1)), stripKaraokeTags(text\sub(section.start))
            elapsed += duration
      nil

    fxOffset = (line) ->
      offset = karaokeCue line.text
      dur = lineDuration line
      if offset and offset > 0 and offset < dur then offset, true else 0, false

    fxText = (line, usesKaraoke) ->
      if usesKaraoke then stripKaraokeTags(line.text) else line.text

    injectFx = (line, payload, strip) ->
      line.text = stripTransforms line.text if strip
      line.text = injectTransformFirst line.text, payload
      line

    fxFromIniFin = (ini, fin) ->
      (line, cfg) ->
        dur = lineDuration line
        return nil, Obake.L("zero_duration") unless dur > 0
        offset, usesKaraoke = fxOffset line
        line.text = fxText line, usesKaraoke
        accel = if cfg.use_accel then cfg.accel else nil
        payload = ini .. transformTag(offset, dur, fin, accel)
        injectFx line, payload, cfg.strip_existing

    Obake.FX.handlers.blurIn = fxFromIniFin "\\blur8", "\\blur0"
    Obake.FX.handlers.blurOut = fxFromIniFin "\\blur0", "\\blur8"
    Obake.FX.handlers.fadeIn = fxFromIniFin "\\alpha&HFF&", "\\alpha&H00&"
    Obake.FX.handlers.fadeOut = fxFromIniFin "\\alpha&H00&", "\\alpha&HFF&"
    Obake.FX.handlers.scaleUp = fxFromIniFin "\\fscx100\\fscy100", "\\fscx115\\fscy115"
    Obake.FX.handlers.scaleDown = fxFromIniFin "\\fscx115\\fscy115", "\\fscx100\\fscy100"
    Obake.FX.handlers.popIn = fxFromIniFin "\\fscx40\\fscy40\\alpha&HFF&", "\\fscx100\\fscy100\\alpha&H00&"
    Obake.FX.handlers.popOut = fxFromIniFin "\\fscx100\\fscy100\\alpha&H00&", "\\fscx40\\fscy40\\alpha&HFF&"
    Obake.FX.handlers.borderPulse = fxFromIniFin "\\bord2", "\\bord6"
    Obake.FX.handlers.glowPulse = fxFromIniFin "\\blur1\\bord2", "\\blur8\\bord4"

    applyColorFlash = (line, cfg) ->
      dur = lineDuration line
      return nil, Obake.L("zero_duration") unless dur > 0
      offset, usesKaraoke = fxOffset line
      line.text = fxText line, usesKaraoke
      c1 = colorNorm cfg.fx_color or "&HFFFFFF&"
      c2 = colorNorm cfg.fx_color2 or "&H0000FF&"
      mid = offset + math.floor((dur - offset) * 0.3)
      payload = "\\c" .. c1 .. transformTag(offset, mid, "\\c" .. c2) .. transformTag(mid, dur, "\\c" .. c1)
      injectFx line, payload, cfg.strip_existing

    applyColorPulseFx = (line, cfg) ->
      dur = lineDuration line
      return nil, Obake.L("zero_duration") unless dur > 0
      offset, usesKaraoke = fxOffset line
      line.text = fxText line, usesKaraoke
      c1 = colorNorm cfg.fx_color or "&HFFFFFF&"
      c2 = colorNorm cfg.fx_color2 or "&H00CCFF&"
      step = math.max 1, math.floor(finiteNumber(cfg.fx_step_ms) or 250)
      payload = {"\\c" .. c1}
      t, toFin = offset, true
      while t < dur
        LineOps.checkCancelled!
        t2 = math.min t + step, dur
        payload[#payload + 1] = transformTag t, t2, "\\c" .. (if toFin then c2 else c1)
        t = t2
        toFin = not toFin
      injectFx line, table.concat(payload), cfg.strip_existing

    fxFrameOffset = (line) ->
      offset, karaoke = fxOffset line
      return offset, true if karaoke
      props = aegisub.project_properties and aegisub.project_properties!
      frame = props and props.video_position
      return unless frame
      a = videoTime aegisub.ms_from_frame, frame
      b = videoTime aegisub.ms_from_frame, frame + 1
      ms = presentationTime frame, a, b
      return unless ms and ms >= line.start_time and ms < line.end_time
      ms - line.start_time, false

    applyToColorFrame = (line, cfg) ->
      dur = lineDuration line
      return nil, Obake.L("zero_duration") unless dur > 0
      offset, usesKaraoke = fxFrameOffset line
      return nil, Obake.L("outside") unless offset
      line.text = fxText line, usesKaraoke
      color = colorNorm cfg.fx_color or "&HFFCC00&"
      injectFx line, transformTag(offset, dur, "\\c" .. color .. "\\3c" .. color .. "\\4c" .. color), cfg.strip_existing

    applyToStyleFrame = (line, cfg, styles) ->
      dur = lineDuration line
      return nil, Obake.L("zero_duration") unless dur > 0
      offset, usesKaraoke = fxFrameOffset line
      return nil, Obake.L("outside") unless offset
      style = styles[line.style] or styles.Default
      return nil, Obake.L("missing_style") unless style
      line.text = fxText line, usesKaraoke
      color = colorNorm cfg.fx_color or "&HFFCC00&"
      sc1 = colorFromStyle style.color1
      sc3 = colorFromStyle style.color3
      sc4 = colorFromStyle style.color4
      init = "\\c" .. color .. "\\3c" .. color .. "\\4c" .. color
      target = "\\c" .. sc1 .. "\\3c" .. sc3 .. "\\4c" .. sc4
      injectFx line, (if offset == 0 then target else init .. transformTag(0, offset, target)), cfg.strip_existing

    effectPosition = (line, subs) ->
      x, y, err = AssContext.position line, {sub: subs}
      error err, 0 unless x and y
      x, y

    applyShake = (line, cfg, axis, context) ->
      dur = lineDuration line
      return nil, Obake.L("zero_duration") unless dur > 0
      offset, usesKaraoke = fxOffset line
      line.text = fxText line, usesKaraoke
      px, py = effectPosition line, context.subs
      context.styles or= styleMap context.subs
      style = context.styles[line.style]
      rotated = style and (tonumber(style.angle) or 0) != 0
      for call in *LineOps.tagCalls(line.text, {"fr", "frz", "frx", "fry", "r"})
        if call.name == "r" or (finiteNumber(call.value) or 0) != 0
          rotated = true
          break
      return nil, Obake.L("shake_rotation") if rotated
      line.text = LineOps.removeTagCalls line.text, {"org"}
      distance = CONSTANTS.SHAKE_ORIGIN_DISTANCE
      orgX, orgY = math.floor(px), math.floor(py)
      orgX -= distance if axis == "V" or axis == "XY"
      orgY -= distance if axis == "H" or axis == "XY"
      step = math.max 1, math.floor(finiteNumber(cfg.fx_step_ms) or 50)
      amount = finiteNumber(cfg.fx_amount) or 0.12
      payload = {string.format "\\org(%d,%d)", orgX, orgY}
      t, dir = offset, 1
      while t < dur
        LineOps.checkCancelled!
        t2 = math.min t + step, dur
        payload[#payload + 1] = transformTag t, t2, string.format("\\frz%.3f", amount * dir)
        t = t2
        dir = -dir
      injectFx line, table.concat(payload), cfg.strip_existing

    applyWobble = (line, cfg) ->
      dur = lineDuration line
      return nil, Obake.L("zero_duration") unless dur > 0
      offset, usesKaraoke = fxOffset line
      line.text = fxText line, usesKaraoke
      step = math.max 1, math.floor(finiteNumber(cfg.fx_step_ms) or 120)
      amount = finiteNumber(cfg.fx_amount) or 4.0
      payload, t, dir = {}, offset, 1
      while t < dur
        LineOps.checkCancelled!
        t2 = math.min t + step, dur
        payload[#payload + 1] = transformTag t, t2, string.format("\\frz%.2f", amount * dir)
        t = t2
        dir = -dir
      injectFx line, table.concat(payload), cfg.strip_existing

    applyGlitch = (line, cfg, random) ->
      dur = lineDuration line
      return nil, Obake.L("zero_duration") unless dur > 0
      offset, usesKaraoke = fxOffset line
      line.text = fxText line, usesKaraoke
      step = math.max 1, math.floor(finiteNumber(cfg.fx_step_ms) or 60)
      amount = finiteNumber(cfg.fx_amount) or 6.0
      random or= makeRandom!
      payload, t = {}, offset
      while t < dur
        LineOps.checkCancelled!
        t2 = math.min t + step, dur
        fax = (random! - 0.5) * amount * 0.05
        fsp = math.floor((random! - 0.5) * amount)
        payload[#payload + 1] = transformTag t, t2, string.format("\\fax%.3f\\fsp%d", fax, fsp)
        t = t2
      injectFx line, table.concat(payload), cfg.strip_existing

    dramaticPulseLines = (line, cfg) ->
      dur = lineDuration line
      return nil, Obake.L("zero_duration") unless dur > 0
      offset, usesKaraoke = fxOffset line
      base = fxText line, usesKaraoke
      return nil, Obake.L("zero_duration") if dur - offset < 2
      pulseEnd = offset + math.min(math.floor((dur - offset) / 2), math.max(120, math.floor(tonumber(cfg.fx_step_ms) or 220)))
      settleEnd = math.min dur, offset + math.max(180, math.floor((tonumber(cfg.fx_step_ms) or 220) * 1.8))
      color = colorNorm cfg.fx_color or "&HFFFFFF&"
      glow = cloneLine line
      top = cloneLine line
      glow.layer = lineLayer line
      top.layer = lineLayer(line) + 1
      glow.text = base
      top.text = base
      glowTags = "\\c" .. color .. "\\3c" .. color .. "\\blur2\\bord3\\alpha&H20&" .. transformTag(offset, pulseEnd, "\\fscx170\\fscy170\\blur9\\bord8\\alpha&HFF&")
      topTags = "\\alpha&H00&" .. transformTag(offset, pulseEnd, "\\fscx122\\fscy122") .. transformTag(pulseEnd, settleEnd, "\\fscx100\\fscy100")
      {injectFx(glow, glowTags, cfg.strip_existing), injectFx(top, topTags, cfg.strip_existing)}

    retimeSlice = AssContext.retimeSlice

    splitLineLines = (line, mode) ->
      kOffset, kBefore, kAfter = karaokeCue line.text
      fms = nil
      unless kOffset
        fms = currentFrameMs!
        fms = assTime(fms) if fms
        return nil, Obake.L("need_split") unless fms and fms > line.start_time and fms < line.end_time
      splitTime = if kOffset then line.start_time + kOffset else fms
      return nil, Obake.L("need_split") unless splitTime > line.start_time and splitTime < line.end_time
      head = firstBlock line.text
      body = line.text\sub(#head + 1)
      before, after = body\match "^(.-)%|(.*)$"
      if kOffset
        head, before, after = "", kBefore, kAfter
      return nil, Obake.L("need_split") unless before and after and before != "" and after != ""
      l1 = cloneLine line
      l2 = cloneLine line
      hidden = (text) -> Obake.rewriteLayerTags text, alphaTags, "\\alpha&HFF&"
      l1.text = head .. before .. hidden(after)
      l2.start_time = splitTime
      if mode == "Split Line"
        l1.end_time = splitTime
        l2.text = head .. before .. after
        retimeSlice l1, line
        retimeSlice l2, line
      else
        l2.layer = lineLayer(line) + 1
        l2.text = hidden(head .. before) .. "{\\alpha&H00&}" .. after
        l2.text = LineOps.removeTagCalls l2.text, {"fad", "fade"}
        retimeSlice l2, line
        l2.text = injectFirst l2.text, "\\fad(#{CONSTANTS.SPLIT_FADE_IN_MS},0)"
      {l1, l2}

    splitTitleLines = (line) ->
      l1, l2 = cloneLine(line), cloneLine(line)
      l2.layer = lineLayer(line) + 1
      l1.text = Obake.rewriteLayerTags line.text, {"alpha1"}, "\\1a&HFF&"
      l2.text = Obake.rewriteLayerTags line.text, Obake.OUTLINE_TAGS, "\\bord0"
      {l1, l2}

    Obake.FX.handlers.colorFlash = applyColorFlash
    Obake.FX.handlers.colorPulse = applyColorPulseFx
    Obake.FX.handlers.toColorFrame = applyToColorFrame
    Obake.FX.handlers.toStyleFrame = (line, cfg, context) -> applyToStyleFrame line, cfg, context.styles
    Obake.FX.handlers.shakeV = (line, cfg, context) -> applyShake line, cfg, "V", context
    Obake.FX.handlers.shakeH = (line, cfg, context) -> applyShake line, cfg, "H", context
    Obake.FX.handlers.shakeXy = (line, cfg, context) -> applyShake line, cfg, "XY", context
    Obake.FX.handlers.wobble = applyWobble
    Obake.FX.handlers.glitch = (line, cfg, context) -> applyGlitch line, cfg, context.random
    Obake.FX.handlers.dramaticPulse = dramaticPulseLines
    Obake.FX.handlers.flashback = (line) ->
      line.text = injectFirst LineOps.removeTagCalls(line.text, {"fad", "fade"}), "\\fad(200,200)"
      line
    Obake.FX.handlers.splitLine = (line) -> splitLineLines line, "Split Line"
    Obake.FX.handlers.splitLineFad = (line) -> splitLineLines line, "Split Line Fad"
    Obake.FX.handlers.splitTitle = splitTitleLines

    applyFx = (subs, sel, cfg) ->
      cfg or= DEFAULTS
      presetName = cfg.fx_preset
      spec = Obake.FX.by_name[presetName]
      handler = spec and Obake.FX.handlers[spec.handler]
      unless spec and handler
        showMessage Obake.L("no_fx_preset")
        return false
      context = {subs: subs}
      context.styles = styleMap subs if spec.needs_styles
      context.random = makeRandom! if spec.needs_random
      undoName = "Obake - Animation FX " .. presetName
      if spec.output == "lines"
        plans, errors = Obake.Lines.replacementPlans subs, sel, (source) ->
          handler cloneLine(source), cfg, context
        if #errors > 0
          showMessage table.concat errors, "\n"
          return false
        if #plans > 0
          okApply, apply_error = Obake.Lines.commitReplacements subs, plans, undoName
          unless okApply
            showMessage Obake.L("not_applied") .. tostring(apply_error)
            return false
          return true
        showMessage Obake.L("no_lines_changed")
        return false
      updates, errors = {}, {}
      for i in *Obake.Selection.dialogueIndices subs, sel
        LineOps.checkCancelled!
        out, err = handler cloneLine(subs[i]), cfg, context
        if out
          updates[#updates + 1] = {index: i, line: out}
        elseif err
          errors[#errors + 1] = "#{Obake.L('line')} #{i}: #{err}"
      if #errors > 0
        showMessage table.concat errors, "\n"
        return false
      if #updates > 0
        okApply, apply_error = Obake.Lines.commitUpdates subs, updates, undoName
        unless okApply
          showMessage Obake.L("not_applied") .. tostring(apply_error)
          return false
        return true
      showMessage Obake.L("no_lines_changed")
      false

    applyRetime = (subs, sel, cfg) ->
      cfg or= {}
      updates = {}
      report = {}
      for i in *Obake.Selection.dialogueIndices subs, sel
        LineOps.checkCancelled!
        line = cloneLine subs[i]
        target = finiteNumber(cfg.retime_target) or 0
        target = lineDuration line if target <= 0
        events, last = timedTransforms line.text, target
        unless events and target > 0
          showMessage "#{Obake.L('line')} #{i}: #{if events then Obake.L('zero_duration') else last}"
          return false
        source = finiteNumber(cfg.retime_source) or 0
        source = last if source <= 0
        if source > 0 and source != target
          newText, tags_changed = retimeTransformText line.text, events, source, target
          if tags_changed > 0 and newText != line.text
            line.text = newText
            updates[#updates + 1] = {index: i, line: line}
            report[#report + 1] = "#{Obake.L('line')} #{i}: #{formatMilliseconds(source)} -> #{formatMilliseconds(target)} ms, #{tags_changed} #{Obake.L('transform_s')}"
      if #updates > 0
        okApply, apply_error = Obake.Lines.commitUpdates subs, updates, "Obake - Retime transforms"
        unless okApply
          showMessage Obake.L("not_applied") .. tostring(apply_error)
          return false
        showMessage table.concat(report, "\n") if cfg.retime_info
        return true
      showMessage Obake.L("no_t_ret")
      false

    applySplitter = (subs, sel, cfg = {}) ->
      cut = if cfg.split_time != nil then finiteNumber(cfg.split_time) else currentFrameMs!
      unless cut
        showMessage Obake.L("frame_api_missing")
        return false
      cut = assTime cut
      plans, errors = Obake.Lines.replacementPlans subs, sel, (source) ->
        return nil, Obake.L("invalid_cut") unless source.start_time < cut and cut < source.end_time
        events, err = timedTransforms source.text, lineDuration(source), true
        return nil, err unless events
        return nil, Obake.L("invalid_cut") if #events == 0
        left, right = cloneLine(source), cloneLine(source)
        left.end_time, right.start_time = cut, cut
        {AssContext.retimeSlice(left, source), AssContext.retimeSlice(right, source)}
      if #errors > 0
        showMessage table.concat errors, "\n"
        return false
      ok, err = Obake.Lines.commitReplacements subs, plans, "Obake - Transform Splitter"
      showMessage err unless ok
      ok


    (->
      tagKey = (tag) -> gunNameToKey[tag.name] or tag.name
      conflicts = {pos: "move", move: "pos", clip: "iclip", iclip: "clip", fad: "fade", fade: "fad", a: "an", an: "a"}
      styleKeys = {"fs", "fsp", "fscx", "fscy", "bord", "shad"}
      styleFields = {fs: "fontsize", fsp: "spacing", fscx: "scale_x", fscy: "scale_y", bord: "outline", shad: "shadow"}
      auto = {fs: true, fsp: true, fscx: true, fscy: true, frz: true, frx: true, fry: true, fax: true, fay: true, bord: true, xbord: true, ybord: true, shad: true, xshad: true, yshad: true, blur: true, be: true, pbo: true}
      manual = {pos: true, move: true, org: true, clip: true, iclip: true, fad: true, fade: true, t: true, an: true, a: true, q: true, k: true, kf: true, ko: true}

      mapBlocks = (text, edit) ->
        out = {}
        for section in *LineOps.scanSections text
          if section.type == "override" and Obake.layerOverrideBlock section.text
            value = edit section.text, section.drawing > 0
            out[#out + 1] = "{" .. value .. "}" if value\find("\\", 1, true)
          else
            out[#out + 1] = text\sub section.start, section.finish
        table.concat out

      mapTags = (content, edit) ->
        out, cursor = {}, 1
        for tag in *gunParseTagBlock content
          out[#out + 1] = content\sub cursor, tag.start_pos - 1
          out[#out + 1] = edit(tag, tagKey(tag)) or tag.raw
          cursor = tag.end_pos + 1
        out[#out + 1] = content\sub cursor
        table.concat out

      keepTags = (content, selected, drawing) ->
        mapTags content, (tag, key) ->
          wasDrawing = drawing
          drawing = (tonumber(tag.value) or 0) > 0 if key == "p"
          drawing = false if key == "r"
          return tag.raw if selected[key] or key == "p"
          return "\\p0" if key == "r" and wasDrawing
          if key == "t"
            prefix, inner = gunTransformParts tag.raw
            if inner
              value = keepTags inner, selected, false
              return "\\t(" .. prefix .. value .. ")" if value\find("\\", 1, true)
          ""

      copiedTags = (subs, indices, cfg, found) ->
        groups, repeated = {}, false
        for index in *indices
          effect = trim(subs[index].effect or "")
          groups[effect] or= {}
          group = groups[effect]
          group[#group + 1] = index
          repeated = true if #group > 1
        groups = {indices} unless repeated
        sources = {}
        for _, group in pairs groups
          continue if #group < 2
          parts, remove = {}, {}
          for block in *LineOps.overrideBlocks subs[group[1]].text
            continue unless Obake.layerOverrideBlock block.text
            for tag in *gunParseTagBlock block.text
              key = tagKey tag
              if cfg.selected[key]
                found[key], remove[key] = true, true
                remove[conflicts[key]] = true if conflicts[key]
                parts[#parts + 1] = tag.raw
            break unless cfg.all_blocks
          continue if #parts == 0
          source = {text: table.concat(parts), :remove}
          sources[group[i]] = source for i = 2, #group
        (line, index) ->
          src = sources[index]
          return line.text unless src
          text = line.text
          if cfg.replace
            text = mapBlocks text, (block) ->
              mapTags block, (tag, key) -> if src.remove[key] then "" else tag.raw
          pos = 1
          for block in *LineOps.scanSections text
            break unless block.type == "comment"
            pos = block.finish + 1
          head, body = text\sub(1, pos - 1), text\sub(pos)
          initial = firstBlock body
          return head .. initial\sub(1, -2) .. src.text .. body\sub(#initial) if cfg.append and initial != ""
          head .. injectFirst(body, src.text)

      shiftedTags = (subs, indices, cfg, context) ->
        first, second = subs[indices[1]], subs[indices[2]]
        x, y = AssContext.position first, context
        x2, y2 = AssContext.position second, context
        unless x and x2
          return nil, string.format(Obake.L("tag_position"), if x then indices[2] else indices[1])
        dx, dy = x - x2, y - y2
        geometry = cfg.align_org == "Move org"
        if geometry and dx == 0 and dy == 0 and AssContext.firstTag(first.text, "org") and AssContext.firstTag(second.text, "org")
          ox, oy = AssContext.origin first, context
          x2, y2 = AssContext.origin second, context
          dx, dy = ox - x2, oy - y2
        return nil, Obake.L("no_lines_changed") if dx == 0 and dy == 0
        names = if geometry then {"pos", "move", "org", "clip", "iclip"} else {"pos", "move"}
        shift = (call) ->
          clip = call.name == "clip" or call.name == "iclip"
          return unless call.top_level or clip
          args = LineOps.splitArguments call.value
          if clip and (#args == 1 or #args == 2)
            scale = if #args == 2 then finiteNumber(args[1]) else 1
            return unless scale and scale >= 1 and scale <= 30 and scale % 1 == 0 and Drawing.validatePath(args[#args])
            factor = 2 ^ (scale - 1)
            args[#args] = Drawing.mapCoordinates args[#args], ((x, y) -> x + dx * factor, y + dy * factor), 2
          else
            n = if clip or call.name == "move" then 4 else 2
            return unless #args == n or (call.name == "move" and #args == 6)
            for i = 1, n
              value = finiteNumber args[i]
              return unless value
              args[i] = formatNumber(value + (if i % 2 == 1 then dx else dy), 2)
          "\\" .. call.raw_name .. "(" .. table.concat(args, ",") .. ")"
        (line, index) ->
          return line.text if index == indices[1]
          text = line.text
          unless AssContext.explicitPosition text
            px, py = AssContext.position line, context
            return nil, string.format(Obake.L("tag_position"), index) unless px and py
            text = injectFirst text, "\\pos(#{px},#{py})"
          (LineOps.mapTagCalls text, names, shift, {top_level_only: false})

      styleFor = (line, styles) -> styles[line.style] or styles.Default
      adjustKeys = (subs, indices, selected, styles) ->
        keys = {}
        for i in *indices
          LineOps.checkCancelled!
          line = subs[i]
          for call in *LineOps.tagCalls line.text
            key = transitionCanonical call.name
            keys[key] = true if auto[key] and finiteNumber(call.value)
          style = styleFor line, styles
          if style
            for key in *styleKeys
              keys[key] = true if (finiteNumber(style[styleFields[key]]) or 0) != 0
        for key, enabled in pairs selected
          keys[key] = not keys[key] if enabled and (auto[key] or manual[key])
        keys

      adjustedNumber = (raw, cfg) ->
        n = finiteNumber raw
        return raw unless n
        value = if cfg.mode == "Percent" then n * (1 + cfg.amount / 100) else n + cfg.amount
        assert finiteNumber(value), Obake.L("tag_number")
        formatNumber value, 6

      adjustBlock = (block, cfg, keys, all = false) ->
        mapTags block, (tag, key) ->
          chosen = keys[key] or all
          if key == "t"
            prefix, inner = gunTransformParts tag.raw
            return tag.raw unless inner
            prefix = prefix\gsub("[^,%s]+", (n) -> adjustedNumber(n, cfg)) if chosen
            return "\\t(" .. prefix .. adjustBlock(inner, cfg, keys, chosen) .. ")"
          return tag.raw unless chosen and (auto[key] or manual[key])
          value = tag.value
          if value\sub(1, 1) == "("
            args = LineOps.splitArguments value
            if (key == "clip" or key == "iclip") and #args <= 2
              return tag.raw unless Drawing.validatePath args[#args]
              adjust = (x, y) -> tonumber(adjustedNumber(x, cfg)), tonumber(adjustedNumber(y, cfg))
              args[#args] = Drawing.mapCoordinates args[#args], adjust, 6
            else
              args[i] = adjustedNumber(n, cfg) for i, n in ipairs args
            value = "(" .. table.concat(args, ",") .. ")"
          else
            value = adjustedNumber value, cfg
            value = "+" .. value if key == "fs" and tag.value\match("^[+-]") and tonumber(value) and tonumber(value) >= 0
          "\\" .. tag.name .. value

      adjustText = (line, cfg, keys, style, styles) ->
        text = mapBlocks line.text, (block) -> adjustBlock block, cfg, keys
        names, afterReset = {}, nil
        for section in *LineOps.scanSections text
          break if section.type == "text" or section.type == "drawing"
          continue unless section.type == "override" and Obake.layerOverrideBlock(section.text)
          for tag in *gunParseTagBlock section.text
            if tag.name == "r"
              names, afterReset = {}, section.start + tag.end_pos
              style = styles[trim(tag.value)] or styleFor(line, styles)
            else
              names[tag.name] = true
        payload = {}
        for key in *styleKeys
          base = style and finiteNumber style[styleFields[key]]
          if keys[key] and base and not names[key]
            value = adjustedNumber base, cfg
            payload[#payload + 1] = "\\" .. key .. value if tonumber(value) != base
        return text if #payload == 0
        tags = table.concat payload
        return text\sub(1, afterReset) .. tags .. text\sub(afterReset + 1) if afterReset
        injectFirst text, tags

      transformText = (line, cfg, keys, style, styles) ->
        targets, size, out = {}, nil, {}
        reset = (base) ->
          targets, size = {}, (base and base.fontsize or 20)
          for key in *styleKeys
            value = base and finiteNumber base[styleFields[key]]
            targets[key] = "\\" .. key .. adjustedNumber(value, cfg) if keys[key] and value
        reset style
        for section in *LineOps.scanSections line.text
          if section.type == "override" and Obake.layerOverrideBlock(section.text)
            for tag in *gunParseTagBlock section.text
              key = tagKey tag
              if key == "r"
                reset styles[trim(tag.value)] or style
              elseif keys[key] and transitionAnimatable[key] and finiteNumber(tag.value)
                val = tonumber tag.value
                if key == "fs"
                  size = if tag.value\match("^[+-]") then size * (1 + val / 10) else val
                  val = size
                targets[key] = "\\" .. tag.name .. adjustedNumber(val, cfg)
          elseif (section.type == "text" or section.type == "drawing") and next(targets)
            payload = [targets[def.key] for def in *editorTags when targets[def.key]]
            out[#out + 1] = "{\\t(" .. table.concat(payload) .. ")}"
            targets = {}
          out[#out + 1] = line.text\sub section.start, section.finish
        table.concat out


      planeKey = "_aegi_perspective_ambient_plane"
      rotation = {"fr", "frx", "fry", "frz", "fax", "fay", "fscx", "fscy", "pos", "org"}
      geometry = {"fr", "frx", "fry", "frz", "fax", "fay", "fscx", "fscy", "pos", "org", "move", "an", "a", "r", "fs", "fn", "fsp", "b", "i", "pbo", "p", "shad", "xshad", "yshad", "q"}
      plane = (line, style, context, layout) ->
        head, body, drawing = 0, {}, nil
        for section in *LineOps.scanSections line.text
          if section.type == "drawing" and section.text\match("%S")
            return if drawing or #body > 0
            drawing = section
          elseif section.type == "text"
            return if drawing and section.text\match("%S")
            body[#body + 1] = section.text
          elseif not drawing and #body == 0
            head = section.finish
        seen = {}
        for call in *LineOps.tagCalls(line.text, geometry)
          key = call.name
          return if not call.top_level or key == "move" or key == "r" or key == "pbo"
          return if call.start > head and not (key == "p" and tonumber(call.value) == 0)
          return if (key == "org" or key == "pos") and seen[key]
          seen[key] = tonumber(call.value) or true
        t = AssContext.effectiveTags line, ASS, AMLine, {collection: context}
        return unless t.scale_x.value > 0 and t.scale_y.value > 0
        x, y = AssContext.position line, context
        ox, oy = AssContext.origin line, context
        scaled = tostring(context.meta.ScaledBorderAndShadow or "")\lower!
        factor = if scaled == "yes" or scaled == "1" then 1 else layout
        dx, dy = t.shadow_x.value * factor, t.shadow_y.value * factor
        t.position, t.origin = {:x, :y}, {x: ox - dx, y: oy - dy}
        w, h, left, top, multi = 0, 0, 0, 0, false
        metrics = AssContext.applyInlineStyleTags KiteCore.copy(style), line.text\sub(1, head), context.styles, style, style
        if drawing
          return if drawing.drawing > 30 or not Drawing.validatePath(drawing.text)
          l, b, r, d = Yutils.shape.bounding drawing.text
          scale = 2 ^ (drawing.drawing - 1)
          w, h, left, top = (r - l) / scale, (d - b) / scale, l / scale, b / scale
        else
          metrics.scale_x, metrics.scale_y = 100, 100
          metrics.bold = seen.b == 1 or seen.b > 600 if seen.b
          wrap = seen.q or tonumber(context.meta.WrapStyle)
          raw = table.concat(body)\gsub("\\N", "\n")\gsub("\\n", if wrap == 2 then "\n" else " ")\gsub("\n[ \t]*$", "")
          multi = raw\find "\n", 1, true
          for part in (raw .. "\n")\gmatch "(.-)\n"
            row = trim(part)\gsub "\\h", " "
            width, height = aegisub.text_extents metrics, (if row == "" then " " else row)
            w = math.max(w, width) if row != ""
            h += height * (if part == "" then 0.5 else 1)
        return unless w > 0 and h > 0
        return if multi and (t.shear_x.value != 0 or t.shear_y.value != 0)
        {:t, :w, :h, :left, :top, :drawing, :metrics, :dx, :dy, :multi}

      reproject = (line, text, style, context, selected) ->
        _, height = aegisub.video_size!
        layout = AssContext.layoutScale line, context, height
        original = plane line, style, context, layout
        return unless original
        with original
          x, y, w, h = .left, .top, .w, .h
          corners = {{x,y}, {x+w,y}, {x+w,y+h}, {x,y+h}}
          .points = Perspective.transformPoints .t, w, h, corners, layout
        points = original.points
        quad = [ {p[1], p[2]} for p in *points ]
        line.text = text
        target = plane line, style, context, layout
        return unless target
        t = target.t
        sx = selected.fscx and t.scale_x.value
        sy = selected.fscy and t.scale_y.value
        Perspective.tagsFromQuad t, quad, target.w, target.h, 3, layout
        return if target.multi and (math.abs(t.shear_x.value) > 0.0001 or math.abs(t.shear_y.value) > 0.0001)
        t.position.x -= (target.left + t.shear_x.value * target.top) * t.scale_x.value / 100
        t.position.y -= (target.top + t.shear_y.value * target.left) * t.scale_y.value / 100
        if sx or sy
          kx = sx and t.scale_x.value / sx
          ky = sy and t.scale_y.value / sy
          p = target.drawing
          if p
            kx, ky = kx or 1, ky or 1
            raw = Drawing.mapCoordinates p.text, ((x, y) -> x * kx, y * ky), 5
            text = text\sub(1, p.start - 1) .. raw .. text\sub(p.finish + 1)
            t.shear_x.value *= kx / ky
            t.shear_y.value *= ky / kx
          else
            return if kx and ky and math.abs(kx / ky - 1) > 0.0001
            kx, ky = kx or ky, ky or kx
            size, spacing = target.metrics.fontsize * kx, (target.metrics.spacing or 0) * kx
            return unless finiteNumber(size) and size >= 1
            payload = string.format "\\fs%.5f", size
            payload ..= string.format("\\fsp%.5f", spacing) if spacing != 0
            text = injectFirst LineOps.removeTagCalls(text, {"fs", "fsp"}), payload
          t.scale_x.value /= kx
          t.scale_y.value /= ky
        values = {t.angle_x.value, t.angle_y.value, t.angle.value, t.shear_x.value, t.shear_y.value, t.scale_x.value, t.scale_y.value, t.origin.x + target.dx, t.origin.y + target.dy, t.position.x, t.position.y}
        for n in *values
          return unless finiteNumber n
        tags = string.format "\\frx%.4f\\fry%.4f\\frz%.4f\\fax%.6f\\fay%.6f\\fscx%.4f\\fscy%.4f\\org(%.3f,%.3f)\\pos(%.3f,%.3f)", unpack(values)
        coords = [string.format("%.3f;%.3f", p[1], p[2]) for p in *points]
        line.extra = KiteCore.copy(line.extra or {})
        line.extra[planeKey] = table.concat coords, "|"
        marker = table.concat(coords, ",")\gsub ";", ","
        text = LineOps.mapTagCalls text, "_persp", -> "\\_persp(" .. marker .. ")"
        (injectFirst(LineOps.removeTagCalls(text, rotation), tags)\gsub("{}", ""))

      editorAdjustment = (subs, indices, cfg, context) ->
        cfg.amount = finiteNumber cfg.amount
        return nil, Obake.L("tag_number") unless cfg.amount and cfg.amount != 0
        keys = adjustKeys subs, indices, cfg.selected, context.styles
        resize = keys.fs or keys.fsp or keys.fscx or keys.fscy
        (line, index) ->
          style = styleFor line, context.styles
          if cfg.mode == "Transform"
            return transformText line, cfg, keys, style, context.styles
          text = adjustText line, cfg, keys, style, context.styles
          if resize and text != line.text and ((line.extra and line.extra[planeKey]) or AssContext.firstTag(line.text, {"frx", "fry", "fax", "fay", "_persp"}))
            ok, result = pcall reproject, line, text, style, context, keys
            return nil, string.format(Obake.L("tag_plane"), index) unless ok and result
            return result
          text

      applyEditor = (subs, sel, cfg = {}) ->
        indices = Obake.Selection.dialogueIndices subs, sel
        action = cfg.action
        cfg.selected or= {}
        if (action == "Copy Tags" or action == "Keep Only") and not gunHasAnySelected(cfg.selected)
          showMessage Obake.L("tag_selected")
          return false
        if (action == "Copy Tags" or action == "Pos Align") and #indices < 2
          showMessage Obake.L("tag_two")
          return false
        updates, found = {}, {}
        local edit, err
        switch action
          when "Copy Tags" then edit = copiedTags subs, indices, cfg, found
          when "Keep Only" then edit = (line) -> mapBlocks line.text, (block, drawing) -> keepTags block, cfg.selected, drawing
          when "Pos Align" then edit, err = shiftedTags subs, indices, cfg, AssContext.fromSubtitles(subs)
          when "Resize / transform" then edit, err = editorAdjustment subs, indices, cfg, AssContext.fromSubtitles(subs)
        unless edit
          showMessage err or Obake.L("select_action")
          return false
        for index in *indices
          LineOps.checkCancelled!
          line = subs[index]
          original = line.text
          text, problem = edit line, index
          unless text
            showMessage problem
            return false
          if text != original
            line.text = text
            updates[#updates + 1] = {:index, :line}
        if #updates == 0
          showMessage Obake.L("no_lines_changed")
          return false
        ok, problem = Obake.Lines.commitUpdates subs, updates, "Obake - " .. action
        unless ok
          showMessage problem
          return false
        if cfg.info
          message = string.format Obake.L("tag_changes"), #updates
          if next found
            labels = [def.label for def in *editorTags when found[def.key]]
            message = Obake.L("tag_copy") .. table.concat(labels, ", ") .. "\n" .. message
          showMessage message
        true

      editorOptions = ->
        saved = Obake.settings\values "editor"
        gui = {{class: "label", label: Obake.operationLabel("Tag Editor"), x: 0, y: 0, width: 6}}
        choices = {}
        option = (name, items, label, row, x = 2) ->
          list, lookup, shown = Obake.dropdownData items
          choices[name] = lookup
          gui[#gui + 1] = {class: "label", :label, x: 0, y: row, width: 2}
          gui[#gui + 1] = {class: "dropdown", :name, items: list, value: shown[saved[name]] or list[2], :x, y: row, width: 6 - x}
        option "tagops_action", {"Resize / transform", "Pos Align"}, Obake.L("action"), 1
        option "tagops_align_org", {"Keep org", "Move org"}, "org", 2
        option "tagops_mode", {"Add", "Percent", "Transform"}, Obake.L("amount"), 3, 3
        gui[#gui + 1] = {class: "floatedit", name: "tagops_amount", value: saved.tagops_amount, x: 2, y: 3, width: 1}
        for i, key in ipairs {"replace", "all_blocks", "append", "info"}
          name = "tagops_" .. key
          label = Obake.L(if key == "all_blocks" then "tag_all" else "tag_" .. key)
          gui[#gui + 1] = {class: "checkbox", :name, :label, value: saved[name], x: 0, y: i + 3, width: 6}
        for i, def in ipairs editorTags
          name = "tagops_" .. def.key
          gui[#gui + 1] = {class: "checkbox", :name, label: def.label, value: saved[name], x: (i - 1) % 6, y: 8 + math.floor((i - 1) / 6), width: 1}
        copy, keep = Obake.choiceLabel("Copy Tags"), Obake.choiceLabel("Keep Only")
        button, result = aegisub.dialog.display gui, {Obake.L("run"), copy, keep, Obake.L("cancel")}
        return unless button == Obake.L("run") or button == copy or button == keep
        for key, lookup in pairs choices
          result[key] = Obake.rawChoice lookup, result[key]
        Obake.settings\update "editor", result
        Obake.writeConfig Obake.settings
        selected = {}
        for def in *editorTags
          selected[def.key] = true if result["tagops_" .. def.key]
        action = if button == copy then "Copy Tags" elseif button == keep then "Keep Only" else result.tagops_action
        {
          :action, :selected, amount: result.tagops_amount, mode: result.tagops_mode, align_org: result.tagops_align_org
          replace: result.tagops_replace, all_blocks: result.tagops_all_blocks, append: result.tagops_append, info: result.tagops_info
        }

      Obake.Operations["Tag Editor"] = {run: applyEditor, options: editorOptions}
    )!

    Obake.Operations["Transform Splitter"] = {run: applySplitter, direct: true}
    Obake.Operations["Apply chain"] = {run: applyChain, options: -> showChainOptions!}
    Obake.Operations["Animation FX"] = {run: applyFx, options: -> showFxOptions!}
    Obake.Operations["Color preset"] = {run: applyColorPreset, options: -> showPresetOptions!}
    Obake.Operations["Border layers"] = {run: applyBorderLayers, options: -> showBorderOptions!}
    Obake.Operations["Retime transforms"] = {run: applyRetime, direct: true}
    Obake.Operations["In-Out tags"] = {run: applyInOutTags, direct: true}
    Obake.Operations["Gunfight of Tags"] = {run: applyGunfightOfTags, options: (subs, sel) -> showGunfightOptions subs, sel}
    Obake.Operations["ZigZag lines"] = {run: applyZigzagLines, options: -> showZigzagOptions!}

    Obake.dispatch = (subs, sel, active, operation, opts) ->
      Obake.Lines.resultSelection = nil
      spec = Obake.Operations[operation]
      if spec and spec.run then spec.run subs, sel, opts else false

    Obake.runOperation = (subs, sel, active, operation) ->
      opts = Obake.showActionOptions operation, subs, sel, active
      return unless opts
      opts.operation = operation
      ok = Obake.dispatch subs, sel, active, operation, opts
      LineOps.checkCancelled!
      aegisub.cancel! unless ok
      result = Obake.Lines.resultSelection or Obake.Selection.dialogueIndices(subs, sel)
      result, result[1] or active

    Obake.main = (subs, sel, active) ->
      while true
        operation = Obake.actionPicker!
        return unless operation
        result, current = Obake.runOperation subs, sel, active, operation
        return result, current if result != nil

    Obake.validate = (subs, sel) ->
      return false unless sel and #sel > 0
      records = Obake.Selection.dialogueRecords subs, sel, true
      records != nil and #records == #sel

    Obake.validateAny = ->
      true

    Obake.validateInOut = (subs, sel) ->
      return false unless Obake.validate subs, sel
      return true if #sel == 1
      pairs = Obake.collectInOutPairs subs, sel
      pairs != nil

    Obake.validateZigzag = (subs, sel) ->
      Obake.validate(subs, sel) and #sel >= 2

    Obake.validateAction = (operation) ->
      if operation == "In-Out tags"
        Obake.validateInOut
      elseif operation == "ZigZag lines"
        Obake.validateZigzag
      else
        Obake.validate

    Obake.actionMacro = (operation) ->
      (subs, sel, active) ->
        Obake.runOperation subs, sel, active, operation

    Obake.hotkeyMenuPath = (operation) ->
      CONSTANTS.HOTKEY_MENU_ROOT .. "/" .. CONSTANTS.HOTKEY_MENU_SCRIPT .. "/" .. (operationLabels.en[operation] or operation)

    Obake.helpMacro = ->
      Obake.actionHelpPicker!

    for group in *{Obake.StylePresets, Obake.FX}
      for spec in *group.specs
        alias = spec.handler\gsub "_(%a)", string.upper
        group.handlers[spec.handler] or= group.handlers[alias]
  )!

  registerMacro = (name, description, process, validate) ->
    depctrl\registerMacro name, description, process, validate, nil, false

  registerMacro "Obake", script_description, Obake.main, Obake.validate
  registerMacro "Obake/Help", "Show the Obake action help.", Obake.helpMacro, Obake.validateAny
  for operation in *OPERATIONS
    registerMacro Obake.hotkeyMenuPath(operation), Obake.actionHelp(operation), Obake.actionMacro(operation), Obake.validateAction(operation)

  Obake.UI.actions.rename "kite.RheaSigns", {
    [": Kite Hotkeys :/Rhea Signs/TagOps"]: Obake.hotkeyMenuPath("Tag Editor")
    [": Kite Hotkeys :/Rhea Signs/Tag Editor"]: Obake.hotkeyMenuPath("Tag Editor")
  }, script_namespace
  Obake.UI.publishActions()

registrations = {}
registerMacro = aegisub.register_macro
loadScript = ->
  registrations = {}
  aegisub.register_macro = (name, description, callback, validate, active) ->
    registrations[#registrations + 1] = {name, description, callback, validate, active}
  ok, message = pcall initializeScript
  aegisub.register_macro = registerMacro
  available, control = pcall require, "l0.DependencyControl"
  control.updater\releaseLock! if available and control.updater
  ok, message
loaded, failure = loadScript!
if loaded
  registerMacro unpack(action, 1, 5) for action in *registrations
else
  registerMacro script_name, script_description, (subs, selection, active) ->
    unless loaded
      available, control = pcall require, "l0.DependencyControl"
      error control, 0 unless available
      loader = require "l0.DependencyControl.ModuleLoader"
      for _, task in pairs control.updater.tasks[control.Domain.ScriptType.Module]
        loader.removeDummyRef task.record unless task.updated or task.running
      loaded, failure = loadScript!
      error failure, 0 unless loaded
    choices, actions = {}, {}
    for action in *registrations
      if not action[4] or action[4] subs, selection, active
        choices[#choices + 1] = action[1]
        actions[action[1]] = action[3]
    return selection, active if #choices == 0
    return actions[choices[1]] subs, selection, active if #choices == 1
    button, values = aegisub.dialog.display {
      {class: "dropdown", name: "action", items: choices, value: choices[1], x: 0, y: 0, width: 1, height: 1}
    }, {"Run", "Cancel"}, {ok: "Run", close: "Cancel"}
    return actions[values.action] subs, selection, active if button == "Run"
    selection, active
