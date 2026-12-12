initializeScript = ->
  package.preload["Yutils"] or= -> require "tstools.Yutils"

  export script_name = "Gradient Row"
  export script_description = "Create gradients by channel or character and refit strips after editing text."
  export script_author = "Kiterow"
  export script_namespace = "kite.GradientRow"
  export script_version = "2.0.0"

  DependencyControl = require "l0.DependencyControl"
  depctrl = DependencyControl{
    feed: "https://raw.githubusercontent.com/Kiterowx/Kite-Aegisub-Scripts/main/DependencyControl.json",
    {
      {"tstools.Yutils", version: "1.0.0", feed: "https://raw.githubusercontent.com/TypesettingTools/Yutils/master/DependencyControl.json"}
      {"a-mo.LineCollection", version: "1.3.0", url: "https://github.com/TypesettingTools/Aegisub-Motion",
        feed: "https://raw.githubusercontent.com/TypesettingTools/Aegisub-Motion/DepCtrl/DependencyControl.json"},
      {"a-mo.Line", version: "1.5.3", url: "https://github.com/TypesettingTools/Aegisub-Motion",
        feed: "https://raw.githubusercontent.com/TypesettingTools/Aegisub-Motion/DepCtrl/DependencyControl.json"},
      {"l0.ASSFoundation", version: "0.5.0", url: "https://github.com/TypesettingTools/ASSFoundation",
        feed: "https://raw.githubusercontent.com/TypesettingTools/ASSFoundation/master/DependencyControl.json"},
      {"arch.Perspective", version: "1.2.1", url: "https://github.com/TypesettingTools/arch1t3cht-Aegisub-Scripts",
        feed: "https://raw.githubusercontent.com/TypesettingTools/arch1t3cht-Aegisub-Scripts/main/DependencyControl.json"},
      {"kite.Core", version: "2.1.0", url: "https://github.com/Kiterowx/Kite-Aegisub-Scripts",
        feed: "https://raw.githubusercontent.com/Kiterowx/Kite-Aegisub-Scripts/main/DependencyControl.json"},
      {"kite.UI", version: "2.0.5", url: "https://github.com/Kiterowx/Kite-Aegisub-Scripts",
        feed: "https://raw.githubusercontent.com/Kiterowx/Kite-Aegisub-Scripts/main/DependencyControl.json"},
      {"SubInspector.Inspector", version: "0.6.0", url: "https://github.com/TypesettingTools/SubInspector",
        feed: "https://raw.githubusercontent.com/TypesettingTools/SubInspector/master/DependencyControl.json",
        optional: true},
      {"kite.AssContext", version: "2.1.0", feed: "https://raw.githubusercontent.com/Kiterowx/Kite-Aegisub-Scripts/main/DependencyControl.json"}
      {"json"}
      {"arch.Math", version: "0.1.8", feed: "https://raw.githubusercontent.com/TypesettingTools/arch1t3cht-Aegisub-Scripts/main/DependencyControl.json"}
      {"ILL.ILL", version: "1.8.2", optional: true, feed: "https://raw.githubusercontent.com/TypesettingTools/ILL-Aegisub-Scripts/main/DependencyControl.json"}
    }
  }

  _, LineCollection, Line, ASS, ArchPerspective, Core, KiteUI, SubInspector, AssContext, json, ArchMath, ILL = depctrl\requireModules!
  LineOps, Color = Core.LineOps, AssContext.Color
  logger = depctrl\getLogger!
  haveSubInspector = depctrl\checkOptionalModules "SubInspector.Inspector"

  colorSlots = {"c", "2c", "3c", "4c"}
  channelMode, refitMode = "[Extra] Channel Gradients", "[Extra] Refit Gradient"
  spatialModes = {"Horizontal", "Vertical", "Rotated"}
  gradientModes = {"Horizontal", "Vertical", "Rotated", "Char Line", "Char Selection", channelMode, refitMode}
  geometryEpsilon = 0.0005
  boundarySearchIterations = 12
  minStripSize = 1
  palettePageSize = 8
  minimumPerspectiveExtent = 0.01
  perspectivePadding = 4
  rotatedMinPadding = 1
  rotatedMaxPadding = 4
  rotatedPaddingRatio = 0.25

  makeDefaultSlots = ->
    slots = {}
    for slot in *colorSlots
      slots[slot] = slot == "c"
    slots

  readSlots = (res) ->
    slots = makeDefaultSlots!
    if res
      for slot in *colorSlots
        slots[slot] = res[slot] and true or false
    slots

  finiteNumber = (value, fallback = nil) ->
    Core.finiteNumber(value) or fallback

  normalizeGuiColor = (value) ->
    normalized = Color.normalizeStrict value
    Color.toHex normalized if normalized

  normalizeState = (state) ->
    state or= {}
    state.mode or= "Horizontal"
    state.mode = refitMode if state.mode == "[Extra] Extend Strips"
    knownMode = false
    for mode in *gradientModes
      if state.mode == mode
        knownMode = true
        break
    state.mode = "Horizontal" unless knownMode
    state.use_between = state.use_between and true or false
    state.skip2 = state.skip2 != false
    state.bake = state.bake == true
    state.strip = math.max(minStripSize, math.floor(finiteNumber(state.strip, 2)))
    state.accel = finiteNumber state.accel, 1
    state.accel = 1 if state.accel <= 0
    state.angle = finiteNumber state.angle, 0
    defaults = makeDefaultSlots!
    state.slots or= {}
    for slot in *colorSlots
      if state.slots[slot] == nil
        state.slots[slot] = defaults[slot]
      else
        state.slots[slot] = state.slots[slot] and true or false
    colors = {}
    for color in *(state.colors or {})
      normalized = normalizeGuiColor color
      colors[#colors + 1] = normalized if normalized
    state.colors = colors
    if #state.colors < 2
      state.colors = {"#FFFFFF", "#FF0000"}
    state

  defaultState = ->
    normalizeState {
      mode: "Horizontal"
      use_between: false
      strip: 2
      accel: 1
      angle: 0
      slots: makeDefaultSlots!
      colors: {"#FFFFFF", "#FF0000"}
    }

  legacyGradient = (loaded) ->
    state = {
      mode: loaded.mode
      use_between: loaded.use_between
      strip: loaded.strip
      accel: loaded.accel
      angle: loaded.angle
      slots: {}
      colors: {}
    }
    for slot in *colorSlots
      state.slots[slot] = loaded["slot_#{slot}"]
    for color in tostring(loaded.colors or "")\gmatch "[^,]+"
      normalized = normalizeGuiColor color
      state.colors[#state.colors + 1] = normalized if normalized
    normalizeState state

  gradientSettings = KiteUI.settings script_namespace, script_version, {main: defaultState!}, {
    {path: "?user/kite.GradientRow.conf", format: "key_value", target: "main", transform: legacyGradient}
  }

  saveState = (state) ->
    gradientSettings\update "main", normalizeState(state)
    gradientSettings\write!

  loadState = ->
    normalizeState gradientSettings\values "main"

  windowError = (message) ->
    KiteUI.message message
    aegisub.cancel!

  formatNum = (value) ->
    value = finiteNumber value
    error "Gradient Row could not format a vector clip coordinate." unless value
    value = 0 if math.abs(value) < geometryEpsilon
    ("%.2f")\format value

  assColor = (color) ->
    Color.fromRGB color.r, color.g, color.b

  tagValue = (tag, fallback = 0) ->
    return finiteNumber(tag, fallback) unless type(tag) == "table"
    return finiteNumber(tag.value, fallback) if tag.value != nil
    fallback

  layoutScaleForLine = (line) ->
    _, videoHeight = aegisub.video_size!
    AssContext.layoutScale line, nil, videoHeight

  positionFromText = (text) ->
    AssContext.explicitPosition text

  implicitPositionTag = (line) ->
    x, y = positionFromText line.text
    return nil if x != nil and y != nil
    x, y, err = AssContext.position line
    error err, 0 unless x and y
    "\\pos(#{formatNum x},#{formatNum y})"

  originFromText = (line) ->
    x, y = AssContext.origin line
    if x and y then {:x, :y} else nil

  rotationFromText = (line) ->
    rotation, call = LineOps.tagNumber line.text, "frz", nil, true
    rotation = LineOps.tagNumber(line.text, "fr", nil, true) unless call
    style = line.styleRef or line.styleref or {}
    finiteNumber(rotation) or finiteNumber(style.angle, 0)

  rotatePoint = (point, origin, angle) ->
    radians = math.rad angle
    cosA, sinA = math.cos(radians), math.sin(radians)
    dx, dy = point.x - origin.x, point.y - origin.y
    {
      x: origin.x + dx * cosA - dy * sinA
      y: origin.y + dx * sinA + dy * cosA
    }

  numberTag = (text, tag, fallback) ->
    value = LineOps.tagNumber text, tag, finiteNumber(fallback, 0), true
    finiteNumber value, finiteNumber(fallback, 0)

  textPad = (line) ->
    style = line.styleRef or line.styleref or {}
    outline = numberTag(line.text, "bord", style.outline or 0)
    shadow = numberTag(line.text, "shad", style.shadow or 0)
    math.abs(outline) + math.abs(shadow) + 2

  anchoredTextBounds = (line, width, height, pad) ->
    x, y = AssContext.position line
    return nil unless x and y and width and height

    style = line.styleRef or line.styleref or {}
    align = AssContext.alignment line.text, style
    pad or= textPad line

    hAnchor = align % 3
    left = switch hAnchor
      when 1 then x
      when 2 then x - width / 2
      else x - width
    right = left + width

    vAnchor = math.ceil(align / 3)
    top = switch vAnchor
      when 3 then y
      when 2 then y - height / 2
      else y - height
    bottom = top + height

    {left - pad, top - pad, right + pad, bottom + pad}

  measuredTextBounds = (line) ->
    okParse, data = pcall -> ASS\parse line
    return nil unless okParse and data
    ok, width, height = pcall -> data\getTextExtents true
    width, height = finiteNumber(width), finiteNumber(height)
    return nil unless ok and width and height and width > 0 and height > 0
    anchoredTextBounds line, width, height, textPad line

  removeColorTagText = (text, slot) ->
    names = if slot == "c" then {"c", "1c"} else {slot}
    LineOps.mapTagCalls text, names, (call) ->
      return "" if call.top_level and Color.parseAss(call.value)
      call.raw

  roughTextBounds = (line) ->
    style = line.styleRef or line.styleref or {}
    visible = LineOps.visibleText line.text
    charCount = 0
    charCount += 1 for _ in visible\gmatch "[%z\1-\127\194-\244][\128-\191]*"
    charCount = math.max 1, charCount
    fs = math.max(geometryEpsilon, math.abs(numberTag(line.text, "fs", style.fontsize or 40)))
    fscx = math.abs(numberTag(line.text, "fscx", style.scale_x or 100)) / 100
    fscy = math.abs(numberTag(line.text, "fscy", style.scale_y or 100)) / 100

    width = math.max(fs * 0.75, charCount * fs * 0.58 * fscx)
    height = fs * 1.15 * fscy
    anchoredTextBounds line, width, height, textPad line

  normalizeBounds = (bounds) ->
    return nil unless type(bounds) == "table"
    left, top, right, bottom = unpack bounds
    left, top = finiteNumber(left), finiteNumber(top)
    right, bottom = finiteNumber(right), finiteNumber(bottom)
    return nil unless left and top and right and bottom
    left, right = right, left if left > right
    top, bottom = bottom, top if top > bottom
    {left, top, right, bottom}

  validBounds = (bounds) ->
    normalized = normalizeBounds bounds
    return nil unless normalized
    return nil unless normalized[3] - normalized[1] > geometryEpsilon and normalized[4] - normalized[2] > geometryEpsilon
    normalized

  boundsToRect = (bounds) ->
    return nil unless type(bounds) == "table"
    x, y = finiteNumber(bounds.x), finiteNumber(bounds.y)
    width, height = finiteNumber(bounds.w), finiteNumber(bounds.h)
    if x and y and width and height and width > 0 and height > 0
      return normalizeBounds {x, y, x + width, y + height}
    if bounds[1] and bounds[2]
      x1, y1 = finiteNumber(bounds[1].x), finiteNumber(bounds[1].y)
      x2, y2 = finiteNumber(bounds[2].x), finiteNumber(bounds[2].y)
      return normalizeBounds {x1, y1, x2, y2} if x1 and y1 and x2 and y2
    left = bounds.left or bounds.l
    top = bounds.top or bounds.t
    right = bounds.right or bounds.r
    bottom = bounds.bottom or bounds.b
    if left and top and right and bottom
      return normalizeBounds {left, top, right, bottom}
    nil

  drawingLocalBounds = (data) ->
    left, top, right, bottom = nil, nil, nil, nil
    data\callback (section) ->
      if section.instanceOf and section.instanceOf[ASS.Section.Drawing]
        ok, ext = pcall -> section\getExtremePoints true
        if ok and ext and ext.left and ext.top and ext.right and ext.bottom
          left = ext.left.x if not left or ext.left.x < left
          top = ext.top.y if not top or ext.top.y < top
          right = ext.right.x if not right or ext.right.x > right
          bottom = ext.bottom.y if not bottom or ext.bottom.y > bottom
    return nil unless left and top and right and bottom
    normalizeBounds {left, top, right, bottom}

  rectClipFromText = (text) ->
    args, call = LineOps.tagArguments text, "clip", true
    return nil unless call and #args == 4
    validBounds {args[1], args[2], args[3], args[4]}

  rectClipTag = (bounds) ->
    left, top, right, bottom = unpack(validBounds(bounds) or error("Gradient Row received empty clip bounds."))
    "\\clip(#{math.floor(left)},#{math.floor(top)},#{math.ceil(right)},#{math.ceil(bottom)})"

  rectPoints = (bounds) ->
    left, top, right, bottom = unpack(validBounds(bounds) or error("Gradient Row received empty geometry bounds."))
    {
      {x: left, y: top}
      {x: right, y: top}
      {x: right, y: bottom}
      {x: left, y: bottom}
    }

  vectorClipTag = (points) ->
    "\\clip(m #{formatNum points[1].x} #{formatNum points[1].y} l #{formatNum points[2].x} #{formatNum points[2].y} l #{formatNum points[3].x} #{formatNum points[3].y} l #{formatNum points[4].x} #{formatNum points[4].y})"

  lerpPoint = (a, b, factor) ->
    {
      x: a.x + (b.x - a.x) * factor
      y: a.y + (b.y - a.y) * factor
    }

  pointDistance = (a, b) ->
    dx, dy = b.x - a.x, b.y - a.y
    math.sqrt dx * dx + dy * dy

  normalizeVector = (x, y) ->
    length = math.sqrt x * x + y * y
    return {x: 0, y: 0} if length < geometryEpsilon
    {x: x / length, y: y / length}

  outwardEdgeNormal = (a, b) ->
    normalizeVector b.y - a.y, -(b.x - a.x)

  offsetEdge = (a, b, amount) ->
    normal = outwardEdgeNormal a, b
    {
      {x: a.x + normal.x * amount, y: a.y + normal.y * amount}
      {x: b.x + normal.x * amount, y: b.y + normal.y * amount}
    }

  lineIntersection = (a1, a2, b1, b2) ->
    dax, day = a2.x - a1.x, a2.y - a1.y
    dbx, dby = b2.x - b1.x, b2.y - b1.y
    denominator = dax * dby - day * dbx
    return nil if math.abs(denominator) < geometryEpsilon
    t = ((b1.x - a1.x) * dby - (b1.y - a1.y) * dbx) / denominator
    {x: a1.x + dax * t, y: a1.y + day * t}

  expandQuadScreen = (quad, padX, padY) ->
    return quad unless quad and #quad >= 4
    pads = {padY, padX, padY, padX}
    edges = {}
    for i = 1, 4
      nextI = i == 4 and 1 or i + 1
      edges[i] = offsetEdge quad[i], quad[nextI], pads[i]
    expanded = {}
    for i = 1, 4
      prevI = i == 1 and 4 or i - 1
      point = lineIntersection edges[prevI][1], edges[prevI][2], edges[i][1], edges[i][2]
      unless point
        prevNormal = outwardEdgeNormal quad[prevI], quad[i]
        nextI = i == 4 and 1 or i + 1
        nextNormal = outwardEdgeNormal quad[i], quad[nextI]
        point = {
          x: quad[i].x + prevNormal.x * pads[prevI] + nextNormal.x * pads[i]
          y: quad[i].y + prevNormal.y * pads[prevI] + nextNormal.y * pads[i]
        }
      expanded[i] = point
    expanded

  extractVectorPoints = (data) ->
    clipTable = data\getTags "clip_vect"
    return {} if #clipTable == 0
    points = {}
    for contour in *clipTable[1].contours
      for command in *contour.commands
        gotPoints = false
        if command.getPoints
          ok, commandPoints = pcall -> command\getPoints true
          if ok and commandPoints
            for point in *commandPoints
              x, y = finiteNumber(point.x), finiteNumber(point.y)
              if x and y
                points[#points + 1] = {:x, :y}
                gotPoints = true
        unless gotPoints
          x, y = command\get!
          x, y = finiteNumber(x), finiteNumber(y)
          if x and y
            points[#points + 1] = {:x, :y}
    points

  boundsFromPoints = (points) ->
    return nil unless type(points) == "table" and #points > 0
    for point in *points
      return nil unless point and finiteNumber(point.x) != nil and finiteNumber(point.y) != nil
    left, top, right, bottom = points[1].x, points[1].y, points[1].x, points[1].y
    for point in *points
      left = math.min(left, point.x)
      top = math.min(top, point.y)
      right = math.max(right, point.x)
      bottom = math.max(bottom, point.y)
    {left, top, right, bottom}

  tryParseLine = (line) ->
    ok, data = pcall -> ASS\parse line
    return data if ok
    nil, data

  projectLocalPoints = nil

  warnPerspective = (line, warnings) ->
    return unless warnings
    for warning in *warnings
      name, detail = warning[1], warning[2]
      switch name
        when "zero_size"
          logger\warn "Gradient Row: text has zero size; perspective clips may be inaccurate."
        when "text_and_drawings"
          logger\warn "Gradient Row: line mixes text and drawings; perspective clips may be inaccurate."
        when "move"
          logger\warn "Gradient Row: line uses \\move; perspective clips use the prepared position only."
        when "multiple_tags"
          logger\warn "Gradient Row: tag \\#{detail} appears multiple times; perspective clips may be inaccurate."
        when "transform"
          logger\warn "Gradient Row: tag \\#{detail} is used inside \\t; perspective clips may be inaccurate."

  preparePerspectiveLine = (line) ->
    data = tryParseLine line
    return nil unless data
    ok, tags, width, height, warnings = pcall -> ArchPerspective.prepareForPerspective ASS, data
    return nil unless ok and tags and width and height
    warnPerspective line, warnings
    data, tags, width, height

  screenPaddingForLine = (line, tags) ->
    blur = numberTag line.text, "blur", 0
    blurPad = math.abs(finiteNumber(blur, 0)) * 2
    padX = math.max(math.abs(tagValue(tags.outline_x)), math.abs(tagValue(tags.shadow_x)), 0) + blurPad + perspectivePadding
    padY = math.max(math.abs(tagValue(tags.outline_y)), math.abs(tagValue(tags.shadow_y)), 0) + blurPad + perspectivePadding
    padX, padY

  baseLocalRectForPerspective = (data, width, height) ->
    bounds = drawingLocalBounds data
    width, height = finiteNumber(width, minimumPerspectiveExtent), finiteNumber(height, minimumPerspectiveExtent)
    bounds or {0, 0, math.max(width, minimumPerspectiveExtent), math.max(height, minimumPerspectiveExtent)}

  projectedQuadForLine = (line, data, tags, width, height, layoutScale) ->
    bounds = baseLocalRectForPerspective data, width, height
    quad = projectLocalPoints tags, width, height, rectPoints(bounds), layoutScale
    return nil unless quad and #quad == 4
    padX, padY = screenPaddingForLine line, tags
    expandQuadScreen quad, padX, padY

  inspectorFor = (sub) ->
    w, h = aegisub.video_size!
    return SubInspector(sub) unless w and h
    header, layout = {}, {}
    for i = 1, #sub
      line = sub[i]
      break if line.class == "dialogue"
      if line.class == "info"
        layout[line.key\lower!] = tonumber line.value
      header[#header + 1] = line
    if not (layout.layoutresx and layout.layoutresy) and (w != layout.playresx or h != layout.playresy)
      for key, size in pairs {LayoutResX: w, LayoutResY: h}
        unless layout[key\lower!]
          table.insert header, 1, {class: "info", :key, value: tostring(size), raw: "#{key}: #{size}"}
    SubInspector header

  subinspectorBounds = (sub, line) ->
    return nil unless haveSubInspector and SubInspector
    assi = inspectorFor sub
    return nil unless assi
    probe = LineOps.copy line
    probe.assi_exhaustive = true
    bounds = assi\getBounds {probe}
    return nil unless bounds and bounds[1]
    b = bounds[1]
    boundsToRect b

  lineBounds = (sub, line) ->
    if bounds = rectClipFromText line.text
      return bounds

    data, parseErr = tryParseLine line
    if data
      if points = extractVectorPoints data
        if #points > 0
          return boundsFromPoints points

      data\removeTags {"clip_rect", "iclip_rect", "clip_vect", "iclip_vect"}
      ok, bounds = pcall -> data\getLineBounds false, true
      if ok
        if rect = boundsToRect bounds
          return rect

    ok, bounds = pcall subinspectorBounds, sub, line
    return bounds if ok and bounds

    if bounds = measuredTextBounds line
      return bounds

    if bounds = roughTextBounds line
      return bounds

    if parseErr
      logger\warn "ASSFoundation could not parse line for bounds: #{parseErr}"
    windowError "Could not determine a clip or rendered text area for the selected line."

  parseColor = (value) ->
    r, g, b = Color.toRGB value
    {:r, :g, :b}

  interpolateColor = (a, b, factor) ->
    factor = LineOps.clamp factor, 0, 1
    {
      r: LineOps.round(a.r + (b.r - a.r) * factor)
      g: LineOps.round(a.g + (b.g - a.g) * factor)
      b: LineOps.round(a.b + (b.b - a.b) * factor)
    }

  paletteColor = (colors, factor) ->
    factor = LineOps.clamp factor, 0, 1
    return colors[1] if #colors == 1
    scaled = factor * (#colors - 1)
    index = math.floor(scaled) + 1
    return colors[#colors] if index >= #colors
    interpolateColor colors[index], colors[index + 1], scaled - math.floor(scaled)

  interpolationFactor = (index, total, accel) ->
    return 1 if total < 2
    ((index - 1) / (total - 1)) ^ accel

  gradientSegmentCount = (span, strip) ->
    span, strip = finiteNumber(span), finiteNumber(strip)
    windowError "Gradient Row received an invalid span or strip size." unless span and strip and span > geometryEpsilon and strip > 0
    sections = math.max 1, math.ceil(span / strip)
    sections

  useFill = (slots) -> slots.c and not (slots["3c"] or slots["4c"]) or false

  inkProbeForLine = (sub, line, cache, slots) ->
    return unless haveSubInspector and SubInspector
    return if #LineOps.tagCalls(line.text, {"t", "move", "k", "kf", "ko", "kt"}) > 0
    effect = (line.effect or "")\lower!
    return if effect\match("^scroll") or effect\match("^banner")
    if cache.inspector == nil
      ok, inspector = pcall inspectorFor, sub
      cache.inspector = ok and inspector or false
    return unless cache.inspector
    probe = Line line, line.parentCollection, {}
    text = LineOps.removeTagCalls line.text, {"fad", "fade"}
    local fillText
    if useFill slots
      disableEffects = "\\bord0\\shad0\\blur0\\be0"
      fillText = LineOps.removeTagCalls text, {"bord", "xbord", "ybord", "shad", "xshad", "yshad", "blur", "be"}
      fillText = LineOps.mapTagCalls fillText, "r", (call) -> call.raw .. disableEffects
      fillText = LineOps.prependTag fillText, disableEffects
    position = implicitPositionTag(line) or ""
    times = {math.floor((line.start_time + line.end_time) / 2)}
    (clip, fillOnly) ->
      return nil if fillOnly and not fillText
      LineOps.checkCancelled!
      probe.text = LineOps.prependTag (if fillOnly then fillText else text), clip .. position
      probe\createRaw!
      ok, bounds = pcall -> cache.inspector\getBounds {probe}, times
      return nil unless ok and bounds
      bounds[1]

  inkInterval = (probe, clipAt, span, fillOnly = false) ->
    return unless probe and probe(clipAt(0, 1), fillOnly)
    edge = (fromEnd) ->
      low, high = 0, 1
      for _ = 1, boundarySearchIterations
        break if (high - low) * span < 0.125
        mid = (low + high) / 2
        clip = if fromEnd then clipAt(mid, 1) else clipAt(0, mid)
        ink = probe clip, fillOnly
        return nil if ink == nil
        if (fromEnd and ink) or (not fromEnd and not ink)
          low = mid
        else
          high = mid
      (low + high) / 2
    first, last = edge(false), edge(true)
    return unless first and last and last > first
    first, last

  clipGrid = (sub, line) ->
    playX, playY = LineOps.scriptResolution line
    unless playX and playY
      playX, playY = LineOps.scriptResolution sub, 384, 288
    w, h = aegisub.video_size!
    w, h = w or playX, h or playY
    grid = {x: playX / w, y: playY / h, :w, :h, bounds: {0, 0, w, h}}
    grid.scale = if playX % w == 0 and playY % h == 0 then 4 else 7
    grid

  pixelBounds = (grid, x1, y1, x2, y2) ->
    {math.max(0, math.floor(x1) - 2), math.max(0, math.floor(y1) - 2),
      math.min(grid.w, math.ceil(x2) + 2), math.min(grid.h, math.ceil(y2) + 2)}

  rectMask = (rects, grid) ->
    inset = 0.125
    scale = 2 ^ (grid.scale - 1)
    paths = {}
    for rect in *rects
      x1, y1, x2, y2 = unpack rect
      if #rects == 1 and not grid.rectTag
        l, t, r, b = x1 * grid.x, y1 * grid.y, x2 * grid.x, y2 * grid.y
        if l % 1 == 0 and t % 1 == 0 and r % 1 == 0 and b % 1 == 0
          return rectClipTag {l, t, r, b}
      l = math.floor((x1 + inset) * grid.x * scale + 0.5)
      r = math.floor((x2 - inset) * grid.x * scale + 0.5)
      t = math.floor((y1 + inset) * grid.y * scale + 0.5)
      b = math.floor((y2 - inset) * grid.y * scale + 0.5)
      loop = "#{r} #{t} #{r} #{b} #{l} #{b}"
      paths[#paths + 1] = "m #{l} #{t} l #{loop} #{l} #{t} #{loop}"
    return {} if #paths == 0
    (grid.rectTag or "") .. "\\clip(#{grid.scale},#{table.concat(paths, ' ')})"

  pixelBand = (a, b, grid, swap, first, last) ->
    ux, uy = grid.x, grid.y
    ux, uy = 1, 1 if grid.manual
    coords = (point) ->
      x, y = point.x / ux, point.y / uy
      if swap then y, x else x, y
    cut = (edge, inside) ->
      x1, y1 = coords edge[1]
      x2, y2 = coords edge[2]
      ix, iy = coords inside
      dx, dy = x2 - x1, y2 - y1
      side = dx * (iy - y1) - dy * (ix - x1)
      if math.abs(dy) < 1e-9
        return (y, l, r) ->
          if (y >= y1) == (side * dx >= 0) then l, r else l, l
      slope = dx / dy
      keepRight = side * dy < 0
      (y, l, r) ->
        edgeX = math.ceil(x1 + (y - y1) * slope - 0.5)
        if keepRight then math.max(l, edgeX), r else l, math.min(r, edgeX)
    left, top, right, bottom = unpack grid.bounds
    if swap
      left, top, right, bottom = top, left, bottom, right
    lower = cut(a, lerpPoint(b[1], b[2], 0.5)) unless first
    upper = cut(b, lerpPoint(a[1], a[2], 0.5)) unless last
    manualRange = (y, l, r, direction) ->
      return l, (if direction < 0 then r else l) if #grid.manual.edges == 0
      for edge in *grid.manual.edges
        nx, ny, c, margin = unpack edge
        nx, ny = ny, nx if swap
        limit = direction * margin - c - ny * y
        if nx > 0
          l = math.max(l, math.ceil(limit / nx - 0.5))
        elseif nx < 0
          r = math.min(r, math.floor(limit / nx - 0.5) + 1)
        elseif limit > 0
          return l, l
      l, r
    rects, active = {}, {}
    addRun = (index, y, l, r) ->
      prev = active[index]
      if prev and prev[1] == l and prev[3] == r
        prev[4] = y + 1
      elseif r > l
        rect = {l, y, r, y + 1, fringe: index != 1}
        rects[#rects + 1], active[index] = rect, rect
      else
        active[index] = nil
    for y = top, bottom - 1
      l, r = left, right
      l, r = lower(y + 0.5, l, r) if lower
      l, r = upper(y + 0.5, l, r) if upper
      l, r = math.min(right, l), math.max(left, r)
      if grid.manual
        lo, hi = manualRange y + 0.5, l, r, -1
        il, ir = manualRange y + 0.5, lo, hi, 1
        il, ir = hi, hi if il >= ir
        addRun 1, y, il, ir
        addRun 2, y, lo, il
        addRun 3, y, ir, hi
      else
        addRun 1, y, l, r
    if swap
      for v in *rects
        v[1], v[2], v[3], v[4] = v[2], v[1], v[4], v[3]
    if grid.manual
      snapX = (x) -> math.floor(x / grid.x + 0.5)
      snapY = (y) -> math.floor(y / grid.y + 0.5)
      interior, clips = {}, {}
      for v in *rects
        l, t, r, b = unpack v
        if not v.fringe
          l, t, r, b = snapX(l), snapY(t), snapX(r), snapY(b)
          interior[#interior + 1] = {l, t, r, b} if r > l and b > t
        else
          rect = rectClipTag v
          if not grid.manual.measure or grid.manual.measure(rectClipTag {l - 1, t - 1, r + 1, b + 1}) != false
            clips[#clips + 1] = rect .. grid.manual.tag
      clips[#clips + 1] = rectMask interior, grid if #interior > 0
      return clips
    rectMask rects, grid

  createRectClips = (bounds, mode, strip, fill, grid) ->
    bounds = validBounds bounds
    windowError "The selected line has empty gradient bounds." unless bounds
    left, top, right, bottom = unpack bounds
    startPos, endPos = if mode == "Vertical" then top, bottom else left, right
    if fill
      startPos, endPos = if mode == "Vertical" then fill[2], fill[4] else fill[1], fill[3]
    span = endPos - startPos
    vertical = mode == "Vertical"
    unit = if vertical then grid.y else grid.x
    sections = grid.count or gradientSegmentCount(span, strip)
    pixels = math.max(1, math.floor(endPos/unit + 0.5) - math.floor(startPos/unit + 0.5))
    sections = math.min(sections, pixels) unless grid.count
    stride = if fill or grid.count or span > sections * strip then span / sections else strip
    clips = {}
    snap = (v) -> math.floor(v / unit + 0.5) * unit
    edge = (v) ->
      if vertical then {{x: left, y: v}, {x: right, y: v}} else {{x: v, y: top}, {x: v, y: bottom}}
    a = if vertical then top else left
    for i = 1, sections
      LineOps.checkCancelled!
      b = if i == sections
        if vertical then bottom else right
      elseif sections > pixels and pixels > 1 and not grid.geometryOnly and not grid.weights
        sample = math.ceil((i - 0.5) * (pixels - 1) / (sections - 1))
        snap(startPos) + sample * unit
      else
        v = startPos + (if grid.weights then span * grid.weights[i] else i * stride)
        if grid.geometryOnly then v else snap(v)
      x1, y1, x2, y2 = if vertical then left, a, right, b else a, top, b, bottom
      rect = {x1, y1, x2, y2}
      grid.bands[i] = {edge(a), edge(b), :rect, :mode}
      if grid.geometryOnly
        clips[i] = true
      elseif b <= a
        clips[i] = {}
      elseif a % 1 == 0 and b % 1 == 0
        clips[i] = rectClipTag rect
      else
        l, t = math.floor(x1 / grid.x + 0.5), math.floor(y1 / grid.y + 0.5)
        r, bot = math.floor(x2 / grid.x + 0.5), math.floor(y2 / grid.y + 0.5)
        clips[i] = if r > l and bot > t then rectMask({{l,t,r,bot}}, grid) else {}
      a = b
    clips

  createQuadBands = (boundaryAt, mode, strip, probe, grid) ->
    first, last = boundaryAt(0), boundaryAt(1)
    spanBetween = (a, b) -> (pointDistance(a[1], b[1]) + pointDistance(a[2], b[2])) / 2
    span = spanBetween first, last
    return nil if span <= geometryEpsilon
    clipAt = (t1, t2) ->
      a, b = boundaryAt(t1), boundaryAt(t2)
      if mode == "Vertical"
        vectorClipTag {a[1], a[2], b[2], b[1]}
      else
        vectorClipTag {a[1], b[1], b[2], a[2]}
    startT, endT = inkInterval probe, clipAt, span, true
    unless startT
      startT, endT = inkInterval probe, clipAt, span
    startT, endT = startT or 0, endT or 1
    extent = spanBetween boundaryAt(startT), boundaryAt(endT)
    sections = grid.count or gradientSegmentCount(extent, math.max(strip, math.min(grid.x, grid.y)))
    stepT = (endT - startT) / sections
    clips = {}
    startEdge = boundaryAt startT
    swap = math.abs(first[2].y - first[1].y) / grid.y > math.abs(first[2].x - first[1].x) / grid.x
    for i = 1, sections
      LineOps.checkCancelled!
      endEdge = boundaryAt(startT + (if grid.weights then grid.weights[i] * (endT - startT) else i * stepT))
      j = #clips + 1
      tag = if grid.geometryOnly then true else pixelBand startEdge, endEdge, grid, swap, j == 1, i == sections
      if not grid.count and not grid.sourcePoints and type(tag) == "table"
        grid.steps = sections
        continue
      grid.bands[j] = {startEdge, endEdge, first: j == 1, last: i == sections, :swap, step: i}
      clips[j], startEdge = tag, endEdge
    if grid.steps and #clips > 0
      tail = grid.bands[#clips]
      tail[2], tail.last, tail.step = boundaryAt(endT), true, sections
    clips

  createQuadClips = (quad, mode, strip, probe, grid) ->
    return nil unless quad and #quad >= 4
    boundaryAt = (t) ->
      if mode == "Vertical"
        {lerpPoint(quad[1], quad[4], t), lerpPoint(quad[2], quad[3], t)}
      else
        {lerpPoint(quad[1], quad[2], t), lerpPoint(quad[4], quad[3], t)}
    createQuadBands boundaryAt, mode, strip, probe, grid

  projectPoint = (point, axis) ->
    point.x * axis.x + point.y * axis.y

  pointOnStrip = (axis, perp, along, across) ->
    {
      x: axis.x * along + perp.x * across
      y: axis.y * along + perp.y * across
    }

  matrixPoint = (point) ->
    return nil unless point
    x, y = tonumber(point.x), tonumber(point.y)
    if x == nil and type(point) == "table"
      x = tonumber point[1]
    if y == nil and type(point) == "table"
      y = tonumber point[2]
    if (x == nil or y == nil) and type(point) == "table"
      unless x
        okX, valueX = pcall -> point\x!
        x = tonumber valueX if okX
      unless y
        okY, valueY = pcall -> point\y!
        y = tonumber valueY if okY
    return nil unless x and y
    {:x, :y}

  projectLocalPoints = (tags, width, height, points, layoutScale) ->
    source = [{point.x, point.y} for point in *points]
    ok, projected = pcall -> ArchPerspective.transformPoints tags, width, height, source, layoutScale
    return nil unless ok and projected
    out = {}
    for i = 1, #points
      point = matrixPoint projected[i]
      return nil unless point
      out[#out + 1] = point
    out

  quadUvPoint = (quad, u, v) ->
    ok, point = pcall -> quad\uv_to_xy {u, v}
    return nil unless ok and point
    matrixPoint point

  validPoint = (point) ->
    point and finiteNumber(point.x) != nil and finiteNumber(point.y) != nil

  createQuadMeshClips = (points, mode, strip, probe, grid) ->
    return nil unless points and #points >= 4 and ArchPerspective and ArchPerspective.Quad
    ok, quad = pcall -> ArchPerspective.Quad {
      {points[1].x, points[1].y}
      {points[2].x, points[2].y}
      {points[3].x, points[3].y}
      {points[4].x, points[4].y}
    }
    return nil unless ok and quad
    boundaryAt = (t) ->
      if mode == "Vertical"
        {quadUvPoint(quad, 0, t), quadUvPoint(quad, 1, t)}
      else
        {quadUvPoint(quad, t, 0), quadUvPoint(quad, t, 1)}
    for t in *{0, 0.5, 1}
      edge = boundaryAt t
      return nil unless validPoint(edge[1]) and validPoint(edge[2])
    createQuadBands boundaryAt, mode, strip, probe, grid

  createRotatedClips = (points, strip, angle, probe, grid) ->
    angle = finiteNumber angle, 0
    windowError "Could not create rotated clips from the selected line." unless points and #points >= 3
    for point in *points
      windowError "Could not create rotated clips from the selected line." unless validPoint point

    radians = math.rad angle
    axis = {x: math.cos(radians), y: math.sin(radians)}
    perp = {x: -math.sin(radians), y: math.cos(radians)}

    minProj, maxProj = projectPoint(points[1], axis), projectPoint(points[1], axis)
    minAcross, maxAcross = projectPoint(points[1], perp), projectPoint(points[1], perp)
    for point in *points
      projection = projectPoint point, axis
      minProj = math.min(minProj, projection)
      maxProj = math.max(maxProj, projection)
      across = projectPoint point, perp
      minAcross = math.min(minAcross, across)
      maxAcross = math.max(maxAcross, across)

    span = maxProj - minProj
    windowError "The selected line has an empty gradient span." unless span > geometryEpsilon
    acrossPad = math.min(rotatedMaxPadding, math.max(rotatedMinPadding, strip * rotatedPaddingRatio))
    minAcross -= acrossPad
    maxAcross += acrossPad
    boundaryAt = (t) ->
      along = minProj + span * t
      {pointOnStrip(axis, perp, along, minAcross), pointOnStrip(axis, perp, along, maxAcross)}
    createQuadBands boundaryAt, "Horizontal", strip, probe, grid

  intersectPerpendicular = (points) ->
    x1, y1 = points[1].x, points[1].y
    x2, y2 = points[2].x, points[2].y
    x3, y3 = points[3].x, points[3].y
    denominator = (x2 - x1) ^ 2 + (y2 - y1) ^ 2
    return nil if math.abs(denominator) <= geometryEpsilon
    k = ((x3 - x1) * (x2 - x1) + (y3 - y1) * (y2 - y1)) / denominator
    {
      x: x1 + k * (x2 - x1)
      y: y1 + k * (y2 - y1)
    }

  angleFromVectorClip = (line) ->
    data = tryParseLine line
    return nil unless data
    points = extractVectorPoints data
    return nil if #points < 3
    foot = intersectPerpendicular points
    return nil unless foot
    math.deg math.atan2(points[3].y - foot.y, points[3].x - foot.x)

  gradientAxisAngle = (state, lineRotation) ->
    base = switch state.mode
      when "Vertical" then 90
      when "Rotated" then state.angle
      else 0
    base - lineRotation

  lineNeedsProjectedClips = (line) ->
    text = tostring(line.text or "")
    return true if LineOps.hasDrawing text
    return true if math.abs(rotationFromText line) >= geometryEpsilon
    for pattern in *{"\\frx", "\\fry", "\\frz", "\\fr", "\\fax", "\\fay", "\\fscx", "\\fscy", "\\xbord", "\\ybord", "\\xshad", "\\yshad", "\\org"}
      return true if text\find pattern, 1, true
    false

  projectedClipTagsForLine = (line, state, probe, grid) ->
    return nil unless lineNeedsProjectedClips line
    data, tags, width, height = preparePerspectiveLine line
    return nil unless data and tags and width and height
    layoutScale = layoutScaleForLine line
    quad = projectedQuadForLine line, data, tags, width, height, layoutScale
    return nil unless quad and #quad == 4
    clips = if state.mode == "Rotated"
      createRotatedClips quad, math.max(1, state.strip), (tonumber(state.angle) or 0), probe, grid
    else
      createQuadMeshClips(quad, state.mode, state.strip, probe, grid) or createQuadClips quad, state.mode, state.strip, probe, grid
    return clips if clips and #clips > 0
    nil

  explicitClipInfo = (line) ->
    if bounds = rectClipFromText line.text
      points = rectPoints bounds
      return {:bounds, :points, is_vector_clip: false}

    data = tryParseLine line
    if data
      points = extractVectorPoints data
      if points and #points > 0
        if #points == 5
          first, last = points[1], points[#points]
          if math.abs(first.x - last.x) <= geometryEpsilon and math.abs(first.y - last.y) <= geometryEpsilon
            table.remove points, #points
        windowError "Gradient Row supports rectangular or four-corner vector clips. Simplify this clip to four corners before applying a spatial gradient." unless #points == 4
        bounds = boundsFromPoints points
        return {:bounds, :points, is_vector_clip: true}
    nil

  gradientPointsForLine = (line, bounds) ->
    data = tryParseLine line
    if data
      points = extractVectorPoints data
      return points if #points >= 4

    rotation = rotationFromText line
    if math.abs(rotation) >= geometryEpsilon
      textBounds = measuredTextBounds(line) or roughTextBounds(line)
      if textBounds
        origin = originFromText line
        if origin
          return [rotatePoint point, origin, -rotation for point in *rectPoints textBounds]

    rectPoints bounds

  clipTagsForLine = (sub, line, state, cache = {}) ->
    grid = clipGrid sub, line
    grid.bands, grid.geometryOnly, grid.count = {}, state.geometryOnly, state.count
    grid.weights = state.weights
    cache.grid = grid
    if info = line.text\lower!\find("\\clip", 1, true) and explicitClipInfo(line)
      l, t, r, b = unpack info.bounds
      grid.bounds = pixelBounds grid, l / grid.x, t / grid.y, r / grid.x, b / grid.y
      grid.sourcePoints = info.points
      if info.is_vector_clip
        _, call = LineOps.tagArguments line.text, "clip", true
        cx, cy = 0, 0
        for p in *info.points
          cx += p.x / 4
          cy += p.y / 4
        edges = {}
        for i = 1, 4
          a, nextPoint = info.points[i], info.points[i % 4 + 1]
          nx, ny = a.y - nextPoint.y, nextPoint.x - a.x
          nx, ny = -nx, -ny if nx * (cx - a.x) + ny * (cy - a.y) < 0
          convex = true
          for p in *info.points
            convex = false if nx * (p.x - a.x) + ny * (p.y - a.y) < -geometryEpsilon
          if not convex or (nx == 0 and ny == 0)
            edges = {}
            break
          edges[i] = {nx, ny, -nx * a.x - ny * a.y, math.abs(nx) * (2 * grid.x + 0.5) + math.abs(ny) * (2 * grid.y + 0.5)}
        measure = inkProbeForLine sub, line, cache, state.slots
        grid.manual = {tag: call.raw, :edges, :measure}
        if ink = measure and measure("")
          l, t = math.max(l, ink.x * grid.x - 2 * grid.x), math.max(t, ink.y * grid.y - 2 * grid.y)
          r, b = math.min(r, (ink.x + ink.w + 2) * grid.x), math.min(b, (ink.y + ink.h + 2) * grid.y)
        grid.bounds = {math.max(0, math.floor(l) - 2), math.max(0, math.floor(t) - 2),
          math.min(math.ceil(grid.w * grid.x), math.ceil(r) + 2), math.min(math.ceil(grid.h * grid.y), math.ceil(b) + 2)}
      elseif state.mode == "Rotated" or math.abs(rotationFromText line) >= geometryEpsilon
        grid.rectTag = rectClipTag info.bounds
      strip = math.max(1, state.strip)
      lineRotation = rotationFromText line
      if info.is_vector_clip and #info.points >= 4 and state.mode != "Rotated"
        if clips = createQuadMeshClips(info.points, state.mode, strip, nil, grid) or createQuadClips info.points, state.mode, strip, nil, grid
          return clips
      if state.mode == "Rotated" or math.abs(lineRotation) >= geometryEpsilon
        angle = if state.mode == "Rotated" then gradientAxisAngle(state, lineRotation) else angleFromVectorClip(line) or gradientAxisAngle(state, lineRotation)
        return createRotatedClips info.points, strip, angle, nil, grid
      return createRectClips info.bounds, state.mode, strip, nil, grid

    probe = inkProbeForLine sub, line, cache, state.slots
    ink = probe("") if probe
    windowError "Refit Gradient requires visible, static text or drawings and SubInspector." if grid.count and not ink
    if ink
      grid.bounds = pixelBounds grid, ink.x, ink.y, ink.x + ink.w, ink.y + ink.h
    if clips = not state.screenAxis and projectedClipTagsForLine(line, state, probe, grid)
      return clips

    local bounds, fill
    if ink
      playX, playY = LineOps.scriptResolution line
      if playX and playY
        sx, sy = playX / cache.inspector.resX, playY / cache.inspector.resY
        toScript = (b) -> {b.x * sx, b.y * sy, (b.x + b.w) * sx, (b.y + b.h) * sy}
        bounds = toScript ink
        fill = bounds
        if body = probe "", true
          fill = toScript body
        bounds = {bounds[1] - 1, bounds[2] - 1, bounds[3] + 1, bounds[4] + 1}
    bounds or= lineBounds sub, line
    strip = math.max(1, state.strip)
    lineRotation = rotationFromText line
    if not state.screenAxis and (state.mode == "Rotated" or math.abs(lineRotation) >= geometryEpsilon)
      points = if fill then rectPoints bounds else gradientPointsForLine line, bounds
      angle = if state.mode == "Rotated" then gradientAxisAngle(state, lineRotation) else angleFromVectorClip(line) or gradientAxisAngle(state, lineRotation)
      return createRotatedClips points, strip, angle, probe, grid
    createRectClips bounds, state.mode, strip, fill, grid

  firstTagBlock = (text) ->
    tostring(text or "")\match("^({[^}]*})") or ""

  removeSelectedColorTags = (text, activeSlots) ->
    for slot in *activeSlots
      text = removeColorTagText text, slot
    text

  removeSelectedColorTagsClean = (text, activeSlots) ->
    (removeSelectedColorTags text, activeSlots)\gsub "{}", ""

  colorTagsForSlots = (activeSlots, color) ->
    tags = {}
    for slot in *activeSlots
      tagText = if slot == "c" then "\\c#{assColor color}" else "\\#{slot}#{assColor color}"
      tags[#tags + 1] = tagText
    table.concat tags

  colorTagForSlot = (slot, color) ->
    if slot == "c" then "\\c#{assColor color}" else "\\#{slot}#{assColor color}"

  tokenizeVisible = (text) ->
    tokens = {}
    text = tostring(text or "")
    for section in *LineOps.scanSections text
      if section.type == "override" or section.type == "comment"
        tokens[#tokens + 1] = {type: "tag", content: text\sub(section.start, section.finish)}
      else
        for content in *LineOps.graphemes section.text
          kind = if content == "\\N" or content == "\\n" or content == "\\h" then "break" else "char"
          tokens[#tokens + 1] = {type: kind, :content}
    tokens

  countCharTokens = (tokens) ->
    total = 0
    for token in *tokens
      total += 1 if token.type == "char"
    total

  charEntryForLine = (line, offset = 0) ->
    return false if LineOps.hasDrawing line.text
    head = firstTagBlock line.text
    body = tostring(line.text or "")\sub #head + 1
    tokens = tokenizeVisible body
    charCount = countCharTokens tokens
    return nil if charCount == 0
    {:line, :head, :tokens, char_count: charCount, :offset}

  applyPaletteToCharEntry = (entry, activeSlots, palette, accel, total) ->
    total or= entry.char_count
    result, charIndex = {}, 0
    for token in *entry.tokens
      switch token.type
        when "tag"
          result[#result + 1] = removeSelectedColorTagsClean token.content, activeSlots
        when "break"
          result[#result + 1] = token.content
        else
          charIndex += 1
          colorIndex = (entry.offset or 0) + charIndex
          color = paletteColor palette, interpolationFactor colorIndex, total, accel
          result[#result + 1] = "{#{colorTagsForSlots activeSlots, color}}#{token.content}"
    entry.line.text = removeSelectedColorTagsClean(entry.head, activeSlots) .. table.concat result
    true

  blockColorTags = (content) ->
    colors = {}
    for call in *LineOps.tagCalls content, {"c", "1c", "2c", "3c", "4c"}
      if call.top_level
        normalized = Color.parseAss call.value
        if normalized
          r, g, b = Color.toRGB normalized
          slot = if call.name == "1c" then "c" else call.name
          colors[slot] = {:r, :g, :b}
    colors

  collectBetweenAnchors = (entries) ->
    anchors = {slot, {} for slot in *colorSlots}
    for entry in *entries
      nextChar = 1
      addAnchors = (content) ->
        colors = blockColorTags content
        return unless next colors
        anchorIndex = entry.offset + math.max(1, math.min(nextChar, entry.char_count))
        for slot, color in pairs colors
          anchors[slot][#anchors[slot] + 1] = {index: anchorIndex, :color}
      addAnchors entry.head
      for token in *entry.tokens
        switch token.type
          when "tag"
            addAnchors token.content
          when "char"
            nextChar += 1
    anchors

  usableSlotsFromAnchors = (anchors) ->
    usable = {}
    for slot in *colorSlots
      list = anchors[slot] or {}
      compact = {}
      for anchor in *list
        if #compact > 0 and compact[#compact].index == anchor.index
          compact[#compact] = anchor
        else
          compact[#compact + 1] = anchor
      anchors[slot] = compact
      usable[#usable + 1] = slot if #compact >= 2
    usable

  betweenColorAt = (anchors, index) ->
    return nil unless anchors and #anchors > 0
    return anchors[1].color if index <= anchors[1].index
    i = anchors.cursor or 1
    while i < #anchors and index > anchors[i + 1].index
      i += 1
    anchors.cursor = i
    return anchors[i].color if i == #anchors
    a, b = anchors[i], anchors[i + 1]
    interpolateColor a.color, b.color, (index - a.index) / (b.index - a.index)

  betweenColorTags = (usableSlots, anchors, index) ->
    tags = {}
    for slot in *usableSlots
      if color = betweenColorAt anchors[slot], index
        tags[#tags + 1] = colorTagForSlot slot, color
    table.concat tags

  applyBetweenToCharEntry = (entry, usableSlots, anchors) ->
    result, charIndex = {}, 0
    for token in *entry.tokens
      switch token.type
        when "tag"
          result[#result + 1] = removeSelectedColorTagsClean token.content, usableSlots
        when "break"
          result[#result + 1] = token.content
        else
          charIndex += 1
          globalIndex = (entry.offset or 0) + charIndex
          result[#result + 1] = "{#{betweenColorTags usableSlots, anchors, globalIndex}}#{token.content}"
    entry.line.text = removeSelectedColorTagsClean(entry.head, usableSlots) .. table.concat result
    true

  collectCharEntries = (sub, sel, globalOffsets = false) ->
    entries, total = {}, 0
    for index in *sel
      line = LineOps.copy sub[index]
      if line and (line.class == nil or line.class == "dialogue")
        offset = if globalOffsets then total else 0
        if entry = charEntryForLine line, offset
          entry.index = index
          entries[#entries + 1] = entry
          total += entry.char_count
    entries, total

  applyPaletteCharLine = (sub, sel, activeSlots, palette, state) ->
    entries = collectCharEntries sub, sel, false
    changed = false
    for entry in *entries
      aegisub.cancel! if aegisub.progress.is_cancelled!
      if applyPaletteToCharEntry entry, activeSlots, palette, state.accel, entry.char_count
        sub[entry.index] = entry.line
        changed = true
    logger\warn "Gradient Row: no visible text characters found for Char Line." unless changed
    sel

  applyPaletteCharSelection = (sub, sel, activeSlots, palette, state) ->
    entries, total = collectCharEntries sub, sel, true
    changed = false
    for entry in *entries
      aegisub.cancel! if aegisub.progress.is_cancelled!
      if applyPaletteToCharEntry entry, activeSlots, palette, state.accel, total
        sub[entry.index] = entry.line
        changed = true
    logger\warn "Gradient Row: no visible text characters found for Char Selection." unless changed
    sel

  applyBetweenCharLine = (sub, sel) ->
    changed = false
    for index in *sel
      aegisub.cancel! if aegisub.progress.is_cancelled!
      line = LineOps.copy sub[index]
      if line and (line.class == nil or line.class == "dialogue")
        if entry = charEntryForLine line, 0
          anchors = collectBetweenAnchors {entry}
          usableSlots = usableSlotsFromAnchors anchors
          if #usableSlots > 0 and applyBetweenToCharEntry entry, usableSlots, anchors
            sub[index] = entry.line
            changed = true
    logger\warn "Gradient Row: Use colors between letters found no channel with at least two color states." unless changed
    sel

  applyBetweenCharSelection = (sub, sel) ->
    entries = collectCharEntries sub, sel, true
    anchors = collectBetweenAnchors entries
    usableSlots = usableSlotsFromAnchors anchors
    unless #usableSlots > 0
      logger\warn "Gradient Row: Use colors between letters found no channel with at least two color states."
      return sel
    for entry in *entries
      aegisub.cancel! if aegisub.progress.is_cancelled!
      if applyBetweenToCharEntry entry, usableSlots, anchors
        sub[entry.index] = entry.line
    sel

  applyCharGradient = (sub, sel, activeSlots, palette, state) ->
    if state.use_between
      return if state.mode == "Char Selection" then applyBetweenCharSelection sub, sel else applyBetweenCharLine sub, sel
    if state.mode == "Char Selection"
      applyPaletteCharSelection sub, sel, activeSlots, palette, state
    else
      applyPaletteCharLine sub, sel, activeSlots, palette, state

  collectSources = (sub, sel) ->
    collection = LineCollection sub, sel, ((line) -> line.class == "dialogue"), false
    byIndex = {line.number, line for line in *collection.lines}
    sources = {}
    for selectedIndex in *sel
      source = byIndex[selectedIndex]
      windowError "Gradient Row could not resolve selected dialogue line #{selectedIndex}." unless source
      sources[#sources + 1] = {index: selectedIndex, line: source}
    sources, collection

  collectActiveSlots = (slots) ->
    active = [slot for slot in *colorSlots when slots[slot]]
    windowError "Select at least one color slot." if #active == 0
    active

  sideOf = (a, b, p) -> (b.x - a.x) * (p.y - a.y) - (b.y - a.y) * (p.x - a.x)

  halfPolygon = (points, a, b, sign) ->
    result = {}
    prev = points[#points]
    d = sign * sideOf(a, b, prev)
    for p in *points
      e = sign * sideOf(a, b, p)
      if (d < 0) != (e < 0)
        result[#result + 1] = lerpPoint prev, p, d / (d - e)
      result[#result + 1] = p if e >= 0
      prev, d = p, e
    return result if #result >= 3

  polygonRects = (points, grid) ->
    _, top, _, bottom = unpack boundsFromPoints points
    rects = {}
    snap = (v) -> math.ceil(v - 0.5 - 1e-8)
    for y = math.max(0, snap(top / grid.y)), math.min(grid.h, snap(bottom / grid.y)) - 1
      scan = (y + 0.5) * grid.y
      lo, hi = math.huge, -math.huge
      a = points[#points]
      for b in *points
        if (a.y > scan) != (b.y > scan)
          x = a.x + (b.x - a.x) * (scan - a.y) / (b.y - a.y)
          lo, hi = math.min(lo, x), math.max(hi, x)
        a = b
      if hi > lo
        l, r = math.max(0, snap(lo / grid.x)), math.min(grid.w, snap(hi / grid.x))
        if r > l
          prev = rects[#rects]
          if prev and prev[1] == l and prev[3] == r and prev[4] == y
            prev[4] += 1
          else
            rects[#rects + 1] = {l, y, r, y + 1}
    rects

  channelLayouts = (channels) ->
    layouts = {}
    for stage in *channels
      angle = if stage.mode == "Rotated" then stage.angle % 360 else 0
      local layout
      for candidate in *layouts
        if candidate.mode == stage.mode and candidate.strip == stage.strip and candidate.angle == angle
          layout = candidate
          break
      unless layout
        layout = {mode: stage.mode, strip: stage.strip, :angle, slots: {}, stages: {}}
        layouts[#layouts + 1] = layout
      for slot, enabled in pairs stage.slots
        layout.slots[slot] = true if enabled
      layout.stages[#layout.stages + 1] = {slots: stage.slots, accel: stage.accel, palette: [parseColor(v) for v in *stage.colors]}
    layouts

  colorsForBand = (layout, index, count) ->
    colors = {}
    for stage in *layout.stages
      color = paletteColor stage.palette, interpolationFactor(index, count, stage.accel)
      for slot, enabled in pairs stage.slots
        colors[slot] = color if enabled
    colors

  coloredCells = (sub, source, layouts, cache, emit) ->
    plans, specs = {}, {}
    for layout in *layouts
      layout.geometryOnly = true
      clips = clipTagsForLine sub, source, layout, cache
      colors = layout.samples or [colorsForBand(layout, i, #clips) for i = 1, #clips]
      plans[#plans + 1] = {bands: cache.grid.bands, :colors, count: #clips}
      specs[#specs + 1] = {mode: layout.mode, angle: layout.angle, strip: layout.strip, slots: layout.slots, count: #clips}
    grid = cache.grid
    domain = grid.sourcePoints
    unless domain
      l, t, r, b = unpack grid.bounds
      bounds = {l * grid.x, t * grid.y, r * grid.x, b * grid.y}
      if plans[1].bands[1] and plans[1].bands[1].rect
        head, tail = plans[1].bands[1].rect, plans[1].bands[plans[1].count].rect
        bounds = {head[1], head[2], tail[3], tail[4]}
      domain = rectPoints bounds
    else
      for i = 1, #domain
        a, b = domain[i], domain[i % #domain + 1]
        sign = sideOf a, b, domain[(i + 1) % #domain + 1]
        windowError "Channel gradients and shape cuts require a convex source clip." if sign * sideOf(a, b, domain[(i + 2) % #domain + 1]) <= 0
      domain = rectPoints(boundsFromPoints(domain)) if grid.manual
    indices = {}
    visit = (stage, polygon, lo, hi) ->
      LineOps.checkCancelled!
      plan = plans[stage]
      if lo == hi
        indices[stage] = lo
        if stage == #plans
          emit polygon, plans, indices, grid
        else
          visit stage + 1, polygon, 1, plans[stage + 1].count
        return
      mid = math.floor((lo + hi) / 2)
      band = plan.bands[mid]
      edge = band[2]
      ref = lerpPoint band[1][1], band[1][2], 0.5
      sign = if sideOf(edge[1], edge[2], ref) >= 0 then 1 else -1
      if left = halfPolygon polygon, edge[1], edge[2], sign
        visit stage, left, lo, mid
      if right = halfPolygon polygon, edge[1], edge[2], -sign
        visit stage, right, mid + 1, hi
    visit 1, domain, 1, plans[1].count
    specs

  cellColors = (plans, indices) ->
    colors = {}
    for i, plan in ipairs plans
      sample = plan.colors[indices[i]]
      windowError "A channel color is missing from the selected gradient." unless sample
      for slot, color in pairs sample
        colors[slot] = color
    colors

  colorTemplate = (text, slots) ->
    body = LineOps.mapTagCalls text, {"c","1c","2c","3c","4c","r"}, (call) ->
      return call.raw .. "\0" if call.name == "r"
      slot = if call.name == "1c" then "c" else call.name
      if slots[slot] then "" else call.raw
    body = body\gsub "{}", ""
    (colors) ->
      tags = ""
      for slot in *colorSlots
        if color = colors[slot]
          tags ..= "\\#{slot}#{assColor color}"
      LineOps.prependTag (body\gsub("%z", tags)), tags

  combinedSlots = (layouts) ->
    slots = {}
    for layout in *layouts
      for name, enabled in pairs layout.slots
        slots[name] = true if enabled
    slots

  extraKey = "kite.GradientRow.strip"
  meshKey = extraKey .. ".mesh"

  shapeCutter = (ass, source, slots) ->
    raw = LineOps.copy source
    raw.text = LineOps.stripClips raw.text
    raw.styleref, raw.data = nil, nil
    raw.isShape = ILL.Util.isShape raw.text
    ILL.Line.extend ass, raw
    parts, layers = {}, {{}, {}, {}}
    ILL.Line.callBackExpand ass, raw, nil, (part) ->
      data = part.data
      x, y = unpack data.pos
      dx, dy = ILL.Line.solveShadow part
      part.tags\remove "clip", "iclip"
      ILL.Ass.setText part
      head = firstTagBlock part.text
      bx, by = data.outline, data.outline
      for tag in *LineOps.tagCalls head, {"bord","xbord","ybord"}
        bx = finiteNumber(tag.value, bx) unless tag.name == "ybord"
        by = finiteNumber(tag.value, by) unless tag.name == "xbord"
      hasBorder = bx > 0 or by > 0
      clean = LineOps.removeTagCalls head, {"bord","xbord","ybord","shad","xshad","yshad"}
      clean = LineOps.prependTag clean, "\\bord0\\shad0"
      append = (path, layer, slot, tags) ->
        parts[#parts + 1] = {geom: path\convertToClipper!, box: path\boundingBox!, :x, :y, :layer, :slot, :tags}
      effect = (path, layer, channel) ->
        slot = "#{channel}c"
        tags = LineOps.removeTagCalls clean, {"c","1c","1a"}
        alpha = data["alpha#{channel}"]
        for tag in *LineOps.tagCalls head, {"alpha","#{channel}a"}
          alpha = tag.value
        tags = tags\sub(1,-2) .. "\\1a#{alpha}}"
        tags = LineOps.prependTag(tags, "\\c#{data['color'..channel]}") unless slots[slot]
        append path, layer, slot, tags
      body = ILL.Path(part.shape)\move(x, y)
      shadow = body
      if hasBorder
        silhouette = body\clone!
        if bx == by
          silhouette\offset bx, "round"
        else
          bx, by = math.max(bx,0.01), math.max(by,0.01)
          silhouette\scale(100/bx,100/by)\offset(1,"round")\scale(100*bx,100*by)
        outline = silhouette
        if data.alpha1 != "&H00&" or data.alpha != "&H00&"
          outline = silhouette\clone!\difference body
        effect outline, 2, 3
        shadow = if data.alpha1 == "&HFF&" then outline else silhouette
      if dx != 0 or dy != 0
        effect shadow\clone!\move(dx,dy), 1, 4
      clean = LineOps.removeTagCalls(clean, {"blur","be"}) if hasBorder
      if data.alpha1 != "&HFF&" or not hasBorder
        append body, 3, "c", clean
        parts[#parts].paint = colorTemplate clean, slots

    local outerCut
    consume = (poly, colors, grid) ->
      rects = polygonRects poly, grid
      return if #rects == 0
      path = ILL.Path!
      for v in *rects
        x1, y1, x2, y2 = v[1] * grid.x, v[2] * grid.y, v[3] * grid.x, v[4] * grid.y
        path.path[#path.path + 1] = {ILL.Point(x1,y1), ILL.Point(x2,y1), ILL.Point(x2,y2), ILL.Point(x1,y2)}
      cut = path\convertToClipper!
      if grid.sourcePoints
        unless outerCut
          outer = ILL.Path!
          outer.path[1] = [ILL.Point(p.x, p.y) for p in *grid.sourcePoints]
          outerCut = outer\convertToClipper!
        cut = cut\intersection outerCut
      bounds = path\boundingBox!
      for part in *parts
        continue if part.done
        split = slots[part.slot] or (part.paint and slots["2c"])
        local result
        if split
          box = part.box
          continue if bounds.r <= box.l or bounds.l >= box.r or bounds.b <= box.t or bounds.t >= box.b
          result = part.geom\intersection cut
        else
          part.done = true
          result = if outerCut then part.geom\intersection(outerCut) else part.geom
        continue if result\len! == 0
        tags = part.tags
        if split
          tags = if part.paint then part.paint(colors) else LineOps.prependTag(tags, "\\c#{assColor colors[part.slot]}")
        drawing = ILL.Path.convertFromClipper(result)\move(-part.x, -part.y)\export!
        table.insert layers[part.layer], tags .. drawing
    consume, layers

  clipSignature = (tag) ->
    a, b = 1, 0
    for i = 1, #tag
      a = (a + tag\byte(i)) % 65521
      b = (b + a) % 65521
    "#{#tag}-#{a}-#{b}"

  blankClip = "\\clip(0,0,0,0)"

  stripGroup = (index, layout, count) ->
    id = "#{os.time!}-#{math.floor(os.clock! * 1000000)}-#{index}"
    {:id, :count, mode: layout.mode, angle: layout.angle, strip: layout.strip, fill: useFill(layout.slots)}

  rememberStrip = (line, tag, band, grid, group = nil, index = nil, weight = nil) ->
    return unless band and (not grid.sourcePoints or (band.rect and not grid.manual))
    data = {:group, :index, :weight, signature: clipSignature(tag)}
    if band.rect or band.axis
      data.band = {rect: band.rect, mode: band.mode, axis: band.axis}
    else
      data.band = {a: band[1], b: band[2], first: band.first, last: band.last, swap: band.swap}
      data.bounds, data.sx, data.sy = grid.bounds, grid.x, grid.y
    line.extra or= {}
    line.extra[meshKey] = nil
    line.extra[extraKey] = json.encode data

  rememberCell = (line, cell, mesh) ->
    line.extra or= {}
    line.extra[extraKey] = json.encode {cell: cell.key, signature: clipSignature(cell.tag)}
    line.extra[meshKey] = mesh

  meshCells = (sub, source, layouts, cache, paint, existing = {}) ->
    cells = {}
    specs = coloredCells sub, source, layouts, cache, (poly, plans, indices, grid) ->
      raster = if grid.manual then {x: 1, y: 1, w: math.ceil(grid.w * grid.x), h: math.ceil(grid.h * grid.y)} else grid
      rects = polygonRects poly, raster
      return if #rects == 0
      key = table.concat indices, ","
      body = paint(cellColors(plans, indices)) unless existing[key]
      if grid.manual
        for v in *rects
          cells[#cells + 1] = {:body, tag: rectClipTag(v) .. grid.manual.tag}
      else
        cells[#cells + 1] = {:key, :body, tag: rectMask(rects, grid)}
    cells, specs

  clipQuad = (line) ->
    args, call = LineOps.tagArguments line.text, "clip", true
    return unless call
    if #args == 4
      if bounds = rectClipFromText line.text
        return rectPoints bounds
    return unless #args == 1 or #args == 2
    path = args[#args]
    return unless path\match("^%s*m%s") and not path\find("[^%d%s%.%+%-ml]") and not path\match("m.*m")
    scale = if #args == 2 then tonumber(args[1]) else 1
    return unless scale and scale >= 1 and scale <= 31
    vals = {}
    for v in path\gmatch "[%+%-]?[%d%.]+"
      value = finiteNumber v
      return unless value and #vals < 10
      vals[#vals + 1] = value / 2^(scale - 1)
    if #vals == 10 and vals[9] == vals[1] and vals[10] == vals[2]
      vals[9], vals[10] = nil, nil
    return unless #vals == 8
    q = [{x: vals[i], y: vals[i + 1]} for i = 1, 7, 2]
    for i = 1, 4
      a, b, c, d = q[i], q[i % 4 + 1], q[(i + 1) % 4 + 1], q[(i + 2) % 4 + 1]
      return if sideOf(a, b, c) * sideOf(a, b, d) <= 0
    q

  edgeKey = (a, b) ->
    dx, dy = b.x - a.x, b.y - a.y
    dx, dy = -dx, -dy if dx < 0 or (dx == 0 and dy < 0)
    length = math.sqrt(dx * dx + dy * dy)
    nx, ny = -dy / length, dx / length
    ("%.8f,%.8f,%.6f")\format(nx + 0, ny + 0, (nx * a.x + ny * a.y) + 0)

  overlapsEdge = (a, b, other) ->
    return false if math.abs(sideOf(a,b,other[1])) > geometryEpsilon or math.abs(sideOf(a,b,other[2])) > geometryEpsilon
    dx, dy = b.x - a.x, b.y - a.y
    projected = (p) -> dx * (p.x - a.x) + dy * (p.y - a.y)
    u, v = projected(other[1]), projected(other[2])
    math.min(dx * dx + dy * dy, math.max(u,v)) > math.max(0, math.min(u,v))

  familyKey = (line, unclipped) ->
    geometry = LineOps.removeTagCalls unclipped, {"c", "1c", "2c", "3c", "4c"}
    table.concat {line.start_time, line.end_time, line.layer, line.style, line.actor or "", line.effect or "",
      line.margin_l, line.margin_r, line.margin_t, geometry}, "\0"

  readStrip = (line, index) ->
    calls = LineOps.tagCalls line.text, {"clip", "iclip"}
    return unless #calls == 1 and calls[1].name == "clip" and calls[1].top_level
    call = calls[1]
    return if call.block_start > 1 and LineOps.visibleText(line.text\sub(1, call.block_start - 1))\match("%S")
    before, after = line.text\sub(1, call.start - 1), line.text\sub(call.finish + 1)
    entry = {:line, :index, :before, :after, tag: call.raw, family: familyKey(line, before .. after)}
    if raw = line.extra and line.extra[extraKey]
      ok, data = pcall json.decode, raw
      if ok and type(data) == "table" and data.signature == clipSignature(call.raw)
        if data.cell and line.extra[meshKey]
          entry.cell, entry.mesh = data.cell, line.extra[meshKey]
        elseif type(data.band) == "table"
          if data.band.rect
            data.band.a, data.band.b = nil, nil
          entry.record = data
      entry.stale = true unless entry.cell or entry.record
    entry

  stripQuad = (entry) ->
    band = entry.record and entry.record.band
    if band and band.a and band.b
      return {band.a[1], band.b[1], band.b[2], band.a[2]}
    if band and band.rect and validBounds(band.rect)
      return rectPoints band.rect
    clipQuad entry.line

  linkStrips = (sub, byIndex, wanted) ->
    families = {}
    for i = 1, #sub
      LineOps.checkCancelled! if i % 256 == 0
      line = sub[i]
      continue unless line.class == "dialogue" and not line.comment and wanted[line.start_time]
      continue unless line.text\lower!\find("\\clip", 1, true)
      entry = byIndex[i] or readStrip(line, i)
      continue unless entry and wanted[line.start_time][entry.family]
      continue if entry.cell or (entry.record and entry.record.group)
      q = stripQuad entry
      continue unless q
      entry.rect = (entry.record and entry.record.band.rect) or (not (entry.record and entry.record.band.a) and rectClipFromText(entry.line.text))
      entry.q, entry.links = q, {}
      edges = families[entry.family] or {}
      families[entry.family] = edges
      for j = 1, 4
        a, b, c = q[j], q[j % 4 + 1], q[(j + 1) % 4 + 1]
        key = edgeKey a, b
        edges[key] or= {{}, {}}
        sign = sideOf(a,b,c)
        side = if (a.x < b.x or (a.x == b.x and a.y < b.y)) == (sign > 0) then 1 else 2
        for other in *edges[key][3 - side]
          continue unless overlapsEdge a, b, other
          for current in *{{entry, j, other.entry}, {other.entry, other.edge, entry}}
            row, edge, neighbor = unpack current
            axis = if edge % 2 == 1 then 1 else 2
            row.ambiguous = true if row.links[edge] or (row.axis and row.axis != axis)
            row.links[edge], row.axis = neighbor, axis
        table.insert edges[key][side], {a, b, :entry, edge: j}

  extendQuad = (q, axis, ink) ->
    a, b, c, d = q[axis], q[axis % 4 + 1], q[(axis + 1) % 4 + 1], q[(axis + 2) % 4 + 1]
    corners = rectPoints ink
    cap = (p, t, inside) ->
      nx, ny = t.y - p.y, p.x - t.x
      nx, ny = -nx, -ny if nx * (inside.x - p.x) + ny * (inside.y - p.y) > 0
      dist = 0
      for v in *corners
        dist = math.max dist, nx * (v.x - p.x) + ny * (v.y - p.y)
      delta = dist / (nx * nx + ny * ny)
      move = (v) -> {x: v.x + nx * delta, y: v.y + ny * delta}
      move(p), move(t), delta
    p, t, left = cap d, a, b
    u, v, right = cap b, c, a
    return if left == 0 and right == 0
    out = {lineIntersection(a,b,p,t), lineIntersection(a,b,u,v), lineIntersection(c,d,u,v), lineIntersection(c,d,p,t)}
    for i = 1, 4
      windowError "The clip has parallel or degenerate end caps." unless out[i]
    for i = 1, 4
      windowError "The extension crosses a perspective vanishing point." unless sideOf(out[i], out[i % 4 + 1], out[(i + 1) % 4 + 1]) * sideOf(a,b,c) > 0
    bounds = boundsFromPoints out
    if (a.x == b.x and c.x == d.x and b.y == c.y and d.y == a.y) or (a.y == b.y and c.y == d.y and b.x == c.x and d.x == a.x)
      return rectClipTag(bounds), (if a.y == b.y then 1 else 2)
    scale = 64
    pts = [("%d %d")\format(math.floor(p.x * scale + 0.5), math.floor(p.y * scale + 0.5)) for p in *out]
    "\\clip(7,m #{pts[1]} l #{table.concat pts, ' ', 2})", 1

  closeOuterBand = (band, box) ->
    return unless band.first or band.last
    a, b = band[1], band[2]
    vp = lineIntersection a[1], a[2], b[1], b[2]
    corners = rectPoints box
    tangent = (edge, inside) ->
      ax, ay = edge[2].x - edge[1].x, edge[2].y - edge[1].y
      sign = if sideOf(edge[1], edge[2], inside) >= 0 then 1 else -1
      for p in *corners
        dx, dy = ax, ay
        if vp
          dx, dy = p.x - vp.x, p.y - vp.y
          dx, dy = -dx, -dy if dx * ax + dy * ay < 0
        len = math.sqrt(dx * dx + dy * dy)
        continue if len < geometryEpsilon
        u, v = {x: p.x - dx / len, y: p.y - dy / len}, {x: p.x + dx / len, y: p.y + dy / len}
        valid = true
        for q in *corners
          valid = false if sideOf(u,v,q) * sign < -geometryEpsilon
        return {u,v} if valid
      windowError "The original strip spans a perspective vanishing point."
    band[1] = tangent(a, lerpPoint(b[1], b[2], 0.5)) if band.first
    band[2] = tangent(b, lerpPoint(a[1], a[2], 0.5)) if band.last
    band.first, band.last = false, false

  extendOne = (sub, entry, cache) ->
    line, rec = entry.line, entry.record
    grid = clipGrid sub, line
    full = Line line, line.parentCollection, {text: entry.before .. entry.after}
    probe = inkProbeForLine sub, full, cache, {}
    ink = probe("") if probe
    windowError "Line #{entry.index} needs visible, static text and SubInspector." unless ink
    sx, sy = grid.w * grid.x / cache.inspector.resX, grid.h * grid.y / cache.inspector.resY
    box = {ink.x * sx - 1, ink.y * sy - 1, (ink.x + ink.w) * sx + 1, (ink.y + ink.h) * sy + 1}
    local tag, band
    if rec and rec.band.a and rec.band.b
      band = rec.band
      band[1], band[2] = band.a, band.b
      l, t, r, b = unpack rec.bounds
      grown = {math.floor(math.min(l * rec.sx, box[1]) / grid.x), math.floor(math.min(t * rec.sy, box[2]) / grid.y),
        math.ceil(math.max(r * rec.sx, box[3]) / grid.x), math.ceil(math.max(b * rec.sy, box[4]) / grid.y)}
      grid.bounds = {math.max(0, grown[1]), math.max(0, grown[2]), math.min(grid.w, grown[3]), math.min(grid.h, grown[4])}
      return if rec.sx == grid.x and rec.sy == grid.y and l == grid.bounds[1] and t == grid.bounds[2] and r == grid.bounds[3] and b == grid.bounds[4]
      closeOuterBand band, {l * rec.sx, t * rec.sy, r * rec.sx, b * rec.sy}
      tag = pixelBand band[1], band[2], grid, band.swap, band.first, band.last
    else
      return if entry.tag == blankClip and rec
      q = entry.q or stripQuad entry
      axis = entry.axis
      if rec
        axis = rec.band.axis or (if rec.band.mode == "Vertical" then 1 else 2)
      windowError "Line #{entry.index} has no unique strip direction. Select the complete gradient." unless q and axis and not entry.ambiguous
      local outputAxis
      tag, outputAxis = extendQuad q, axis, box
      band = {axis: outputAxis}
      if tag and rec and rec.band.rect
        band = {rect: rectClipFromText("{#{tag}}"), mode: rec.band.mode}
    if type(tag) == "string" and tag != entry.tag
      line.text = entry.before .. tag .. entry.after
      rememberStrip line, tag, band, grid, (rec and rec.group), (rec and rec.index), (rec and rec.weight)
      sub[entry.index] = line

  legacyChain = (entry, byIndex) ->
    rows, seen = {}, {}
    cursor = entry
    while cursor
      windowError "Line #{cursor.index} belongs to an ambiguous clip grid." if cursor.ambiguous or seen[cursor]
      seen[cursor] = true
      return unless byIndex[cursor.index] and cursor.axis
      rows[#rows + 1] = cursor
      nextRow = cursor.links[cursor.axis] or cursor.links[cursor.axis + 2]
      if #rows > 1 and nextRow == rows[#rows - 1]
        nextRow = cursor.links[cursor.axis + 2]
        nextRow = nil if nextRow == rows[#rows - 1]
      cursor = nextRow
    return unless #rows > 1
    ends, recorded = 0, false
    for row in *rows
      if row.record and row.record.band.a
        band, recorded = row.record.band, true
        ends += 1 if band.first or band.last
    return if recorded and ends != 2
    rows

  legacyLayout = (rows) ->
    boundaries = {}
    for i, row in ipairs rows
      q = row.q
      edge = row.axis
      if row.links[edge] == rows[i + 1]
        edge += 2
      left = {q[edge], q[edge % 4 + 1]}
      right = {q[(edge + 2) % 4 + 1], q[(edge + 1) % 4 + 1]}
      if i > 1
        prev = boundaries[i]
        if pointDistance(prev[1], left[1]) > pointDistance(prev[1], left[2])
          left, right = {left[2], left[1]}, {right[2], right[1]}
        if not row.rect and (pointDistance(prev[1], left[1]) > 0.02 or pointDistance(prev[2], left[2]) > 0.02)
          windowError "Strip ends do not form a common plane."
      boundaries[i], boundaries[i + 1] = left, right
    head, tail = boundaries[1], boundaries[#boundaries]
    rect = true
    for row in *rows
      rect = false unless row.rect
    if rect
      key = if head[1].x == head[2].x then "x" else "y"
      if tail[1][key] < head[1][key]
        rows[i], rows[#rows-i+1] = rows[#rows-i+1], rows[i] for i = 1, math.floor(#rows / 2)
        boundaries = [boundaries[i] for i = #boundaries, 1, -1]
      first = boundaries[1][1][key]
      span = boundaries[#boundaries][1][key] - first
      weights = [(boundaries[i + 1][1][key] - first) / span for i = 1, #rows]
      return {mode: (if key == "x" then "Horizontal" else "Vertical"), screenAxis: true}, weights
    plane = {head[1], tail[1], tail[2], head[2]}
    quad = ArchPerspective.Quad [{p.x,p.y} for p in *plane]
    weights = {}
    for i = 1, #rows
      a, b = unpack boundaries[i + 1]
      u = (quad\xy_to_uv ArchMath.Point(a.x,a.y))[1]
      v = (quad\xy_to_uv ArchMath.Point(b.x,b.y))[1]
      windowError "The strips do not share a perspective axis." unless finiteNumber(u) and finiteNumber(v) and math.abs(u-v) < 0.005 and u > (weights[i-1] or 0)
      weights[i] = (u + v) / 2
    weights[#rows] = 1
    {mode: "Projected", :plane}, weights

  fitPlane = (sub, full, state, cache) ->
    grid = clipGrid sub, full
    grid.bands, grid.count, grid.weights = {}, state.count, state.weights
    cache.grid = grid
    probe = inkProbeForLine sub, full, cache, state.slots
    ink = probe("") if probe
    windowError "Refit Gradient needs visible, static text and SubInspector." unless ink
    grid.bounds = pixelBounds grid, ink.x, ink.y, ink.x + ink.w, ink.y + ink.h
    l, t, r, b = unpack grid.bounds
    quad = ArchPerspective.Quad [{p.x,p.y} for p in *state.plane]
    uv = {}
    for p in *rectPoints {l * grid.x, t * grid.y, r * grid.x, b * grid.y}
      v = matrixPoint quad\xy_to_uv ArchMath.Point(p.x,p.y)
      windowError "Cannot project the new text onto this plane." unless validPoint v
      uv[#uv + 1] = v
    bounds = validBounds boundsFromPoints uv
    windowError "Empty projected gradient." unless bounds
    plane = [quadUvPoint(quad,p.x,p.y) for p in *rectPoints(bounds)]
    for i = 1, 4
      a, b, c, d = plane[i], plane[i%4+1], plane[(i+1)%4+1], plane[(i+2)%4+1]
      windowError "The new text crosses the perspective horizon." unless validPoint(a) and validPoint(b) and validPoint(c) and validPoint(d) and sideOf(a,b,c) * sideOf(a,b,d) > 0
    createQuadMeshClips plane, "Horizontal", 1, probe, grid

  fitGroup = (sub, rows, group, weights, cache) ->
    first = rows[1]
    full = Line first.line, first.line.parentCollection, {text: first.before .. first.after}
    state = {mode: group.mode, angle: group.angle or 0, strip: group.strip or 1, slots: {c: group.fill}, count: #rows,
      screenAxis: group.screenAxis, plane: group.plane, :weights}
    clips = if state.plane then fitPlane(sub, full, state, cache) else clipTagsForLine(sub, full, state, cache)
    windowError "The gradient could not be mapped onto the selected text." unless clips and #clips == #rows
    for i, entry in ipairs rows
      LineOps.checkCancelled!
      line, tag = entry.line, clips[i]
      tag = blankClip if type(tag) == "table"
      continue if tag == entry.tag and entry.record and entry.record.group
      line.text = entry.before .. tag .. entry.after
      rememberStrip line, tag, cache.grid.bands[i], cache.grid, group, i, (weights and weights[i])
      sub[entry.index] = line

  fitMesh = (sub, rows, cache, additions) ->
    first = rows[1]
    ok, mesh = pcall json.decode, first.mesh
    windowError "Invalid channel gradient data." unless ok and type(mesh) == "table" and type(mesh.layouts) == "table"
    windowError "Select the complete set of channel gradients." unless mesh.count == #rows
    byKey = {}
    for layout in *mesh.layouts
      windowError "Invalid channel strip count." unless type(layout.count) == "number" and layout.count >= 1 and layout.count <= #rows
      layout.samples = {}
    for row in *rows
      LineOps.checkCancelled!
      windowError "Duplicate gradient cell." if byKey[row.cell]
      byKey[row.cell] = row
      colors = blockColorTags firstTagBlock(row.before .. row.after)
      i = 0
      for value in row.cell\gmatch "%d+"
        i += 1
        layout, index = mesh.layouts[i], tonumber(value)
        windowError "Invalid gradient cell on line #{row.index}." unless layout and index >= 1 and index <= layout.count
        sample = layout.samples[index] or {}
        for name, enabled in pairs layout.slots
          continue unless enabled
          color = colors[name]
          windowError "Missing or inconsistent channel color on line #{row.index}." unless color and (not sample[name] or assColor(sample[name]) == assColor(color))
          sample[name] = color
        layout.samples[index] = sample
      windowError "Missing channel on line #{row.index}." unless i == #mesh.layouts
    full = Line first.line, first.line.parentCollection, {text: first.before .. first.after}
    paint = colorTemplate full.text, combinedSlots(mesh.layouts)
    cells = meshCells sub, full, mesh.layouts, cache, paint, byKey
    newCells = {}
    for cell in *cells
      if row = byKey[cell.key]
        row.newTag = cell.tag
      else
        newCells[#newCells + 1] = cell
    packed = first.mesh
    if #newCells > 0
      for layout in *mesh.layouts
        layout.samples, layout.geometryOnly = nil, nil
      mesh.count += #newCells
      packed = json.encode mesh
    for row in *rows
      tag = row.newTag or blankClip
      continue if tag == row.tag and packed == first.mesh
      line = row.line
      line.text = row.before .. tag .. row.after
      rememberCell line, {key: row.cell, :tag}, packed
      sub[row.index] = line
    for cell in *newCells
      line = Line first.line, first.line.parentCollection, {text: LineOps.prependTag(cell.body, cell.tag)}
      rememberCell line, cell, packed
      additions[#additions + 1] = {index: rows[#rows].index, :line}

  refitGradient = (sub, sel) ->
    sources = collectSources sub, sel
    groups, wanted, byIndex, cache, meshes, additions = {}, {}, {}, {}, {}, {}
    for item in *sources
      LineOps.checkCancelled!
      entry = readStrip item.line, item.index
      windowError "Line #{item.index} needs one static strip clip before the text. Baked shapes and compound clips cannot be refitted." unless entry
      byIndex[item.index] = entry
      windowError "The clip on line #{item.index} was edited. Its saved gradient geometry no longer matches." if entry.stale
      rec = entry.record
      if entry.mesh
        key = entry.family .. "\0" .. entry.mesh
        meshes[key] or= {}
        table.insert meshes[key], entry
      elseif rec and rec.group
        group = rec.group
        windowError "Invalid strip data on line #{item.index}." unless type(group) == "table" and type(group.id) == "string" and type(group.count) == "number" and type(rec.index) == "number" and rec.index >= 1 and rec.index <= group.count and rec.index % 1 == 0
        key = entry.family .. "\0" .. group.id
        batch = groups[key] or {rows: {}, :group, selected: 0}
        groups[key] = batch
        windowError "Duplicate or inconsistent gradient strips." if batch.rows[rec.index] or batch.group.count != group.count
        batch.rows[rec.index] = entry
        batch.selected += 1
      else
        start = item.line.start_time
        wanted[start] or= {}
        wanted[start][entry.family] = true
    for _, rows in pairs meshes
      fitMesh sub, rows, cache, additions
    for _, batch in pairs groups
      if batch.selected == batch.group.count
        weights = [row.record.weight for row in *batch.rows] if batch.rows[1].record.weight
        fitGroup sub, batch.rows, batch.group, weights, cache
      else
        logger\warn "Only #{batch.selected} of #{batch.group.count} strips selected. Select the whole gradient to redistribute colors."
        for _, entry in pairs batch.rows
          extendOne sub, entry, cache
    if next wanted
      linkStrips sub, byIndex, wanted
      for index in *sel
        entry = byIndex[index]
        continue if entry.done or entry.mesh or (entry.record and entry.record.group)
        continue if entry.axis and entry.links[entry.axis] and entry.links[entry.axis + 2] and not entry.ambiguous
        rows = legacyChain entry, byIndex
        if rows
          layout, weights = legacyLayout rows
          group = stripGroup index, {mode: layout.mode, slots: {}}, #rows
          group.screenAxis, group.plane = layout.screenAxis, layout.plane
          fitGroup sub, rows, group, weights, cache
          row.done = true for row in *rows
      for index in *sel
        entry = byIndex[index]
        extendOne sub, entry, cache unless entry.done or entry.mesh or (entry.record and entry.record.group)
    return sel if #additions == 0
    table.sort additions, (a, b) -> a.index < b.index
    selection, offset = {}, 0
    for index in *sel
      selection[#selection+1] = index + offset
      while additions[offset+1] and additions[offset+1].index == index
        offset += 1
        sub.insert index + offset, additions[offset].line
        selection[#selection+1] = index + offset
    selection

  buildGui = (state, x = nil, page = 1, slot = nil, lastSlot = false) ->
    state = normalizeState state
    pages = math.max 1, math.ceil(#state.colors / palettePageSize)
    page = LineOps.clamp page, 1, pages
    primary = if slot and not lastSlot then "Next" else "Execute"
    buttons = {primary, "Add+", "Rem-"}
    if pages > 1
      buttons[#buttons + 1] = if slot then "Previous page" else "Previous"
      buttons[#buttons + 1] = if slot then "Next page" else "Next"
    buttons[#buttons + 1] = if slot then "Skip" else "Reset"
    buttons[#buttons + 1] = "Cancel"
    x or= if pages > 1 then 13 else 8
    first = (page - 1) * palettePageSize + 1
    last = math.min(first + palettePageSize - 1, #state.colors)
    gui = {
      {class: "label", label: (if slot then "Gradient for \\#{slot}:" else "Gradient Type:"), :x, y: 0, width: 3}
      {class: "dropdown", name: "mode", items: (if slot then spatialModes else gradientModes), value: state.mode, :x, y: 1, width: 3,
        hint: (unless slot then "Refit Gradient redistributes all selected strips of a complete gradient. A partial selection only extends the strips.")}
      {class: "label", label: "Pixels per strip:", :x, y: 4, width: 3}
      {class: "intedit", name: "strip", min: 1, value: state.strip, :x, y: 5, width: 3}
      {class: "label", label: "Acceleration:", :x, y: 6, width: 3}
      {class: "floatedit", name: "accel", min: 0, hint: "Positive values only; 1 is linear.", value: state.accel, :x, y: 7, width: 3}
      {class: "label", label: "Angle:", :x, y: 8, width: 3}
      {class: "floatedit", name: "angle", value: state.angle, :x, y: 9, width: 3}
    }
    unless slot
      for item in *gui
        item.y += 1 if item.y >= 4
      gui[#gui + 1] = {class: "checkbox", name: "use_between", label: "Inline color stops", hint: "Use inline colors in Char modes. Spatial modes use the palette.", value: state.use_between, :x, y: 2, width: 3}
      gui[#gui + 1] = {class: "checkbox", name: "bake", label: "Cut to shapes", hint: "Intersect drawings with spatial gradient strips.", value: state.bake, :x, y: 3, width: 3}
      gui[#gui + 1] = {class: "checkbox", name: "skip2", label: "Skip \\2c in multi", value: state.skip2, :x, y: 4, width: 3}
      gui[#gui + 1] = {class: "label", label: "Color slots:", :x, y: 12, width: 3}
      for i, name in ipairs colorSlots
        gui[#gui + 1] = {class: "checkbox", :name, label: "\\#{name}", value: state.slots[name], :x, y: 12 + i, width: 3}
    colorsY = if slot then 11 else 14 + #colorSlots
    paletteLabel = if pages > 1 then "Colors: #{first}-#{last} / #{#state.colors}" else "Colors:"
    gui[#gui + 1] = {class: "label", label: paletteLabel, :x, y: colorsY, width: 3}
    for i = first, last
      gui[#gui + 1] = {class: "color", name: "color#{i}", hint: "Color #{i} / #{#state.colors}", value: state.colors[i], :x, y: colorsY + (i - first) * 2 + 1, width: 3, height: 2}
    gui, buttons

  readState = (res, colorCount, previous = {}) ->
    state = {}
    state.bake, state.skip2 = res.bake, res.skip2
    state.mode = res.mode
    state.use_between = res.use_between and true or false
    state.strip = res.strip
    state.accel = res.accel
    state.angle = res.angle
    state.slots = readSlots res
    state.colors = {}
    for i = 1, colorCount
      state.colors[i] = res["color#{i}"] or previous[i] or "#FFFFFF"
    normalizeState state

  editDialog = (state, slot = nil, lastSlot = false) ->
    page = 1
    while true
      gui, buttons = buildGui state, nil, page, slot, lastSlot
      button, res = aegisub.dialog.display gui, buttons, {ok: buttons[1], close: "Cancel"}
      return nil if button == "Cancel" or not button
      return false if slot and button == "Skip"
      if button == "Reset"
        state, page = defaultState!, 1
        continue
      state = readState res, #state.colors, state.colors
      button = "Next page" if button == "Next" and not slot
      switch button
        when "Add+"
          state.colors[#state.colors + 1] = state.colors[#state.colors]
          page = math.ceil(#state.colors / palettePageSize)
        when "Rem-"
          table.remove state.colors if #state.colors > 2
          page = math.min page, math.ceil(#state.colors / palettePageSize)
        when "Previous page", "Previous"
          page = math.max 1, page - 1
        when "Next page"
          page = math.min math.ceil(#state.colors / palettePageSize), page + 1
        when "Execute", "Next"
          return state

  createDialog = ->
    state = editDialog loadState!
    return unless state
    channels = {}
    if state.mode == channelMode
      for slot in *colorSlots
        continue if slot == "2c" and state.skip2
        stage = editDialog {mode: "Horizontal", strip: state.strip, accel: state.accel, angle: state.angle, colors: state.colors}, slot, slot == "4c"
        return if stage == nil
        if stage
          stage.slots = {[slot]: true}
          channels[#channels + 1] = stage
    unless state.mode == channelMode or state.mode == refitMode or (state.use_between and state.mode\match("^Char "))
      collectActiveSlots state.slots
    saved, saveError = saveState state
    logger\warn "Preferences could not be saved: #{tostring saveError}" unless saved
    return if state.mode == channelMode and #channels == 0
    state.channels = channels
    state

  isCharMode = (mode) ->
    mode == "Char Line" or mode == "Char Selection"

  validate = (sub, sel) ->
    records = LineOps.selectedLines sub, sel, ((line) -> line and line.class == "dialogue" and not line.comment), true
    return false unless records
    #records >= 1

  main = (sub, sel) ->
    windowError "Select only uncommented dialogue lines." unless validate sub, sel
    state = createDialog!
    return unless state
    sel = LineOps.normalizeIndices sub, sel
    if state.mode == refitMode
      return LineOps.transaction sub, script_name, -> refitGradient sub, sel
    unless isCharMode state.mode
      for index in *sel
        text = tostring(sub[index].text or "")
        visibleStarted = false
        for section in *LineOps.scanSections text
          if section.type == "override"
            for call in *LineOps.tagCalls "{#{section.text}}", {"clip", "iclip"}
              windowError "Animated clips inside \\t are not supported because generating strips would discard their animation." unless call.top_level
              windowError "Spatial gradients require the source clip before visible content; split lines that change clip between runs." if visibleStarted
          elseif section.type == "text" or section.type == "drawing"
            visiblePart = tostring(section.text or "")\gsub("\\[Nnh]", "")
            visibleStarted = true if visiblePart\match "%S"
        windowError "Inverse clips are not supported because replacing an \\iclip would invert the gradient area." if #LineOps.tagCalls(text, "iclip") > 0
        clipCount = #LineOps.tagCalls(text, "clip")
        windowError "Use at most one clip per line before applying Gradient Row." if clipCount > 1
    LineOps.transaction sub, script_name, ->
      if isCharMode state.mode
        activeSlots = if state.use_between then {} else collectActiveSlots state.slots
        palette = [parseColor color for color in *state.colors]
        return applyCharGradient sub, sel, activeSlots, palette, state
      layouts = channelLayouts(if state.mode == channelMode then state.channels else {state})
      slots = combinedSlots layouts
      if state.bake
        windowError "Cut to shapes requires ILL.ILL (the library used by Shapery)." unless depctrl\checkOptionalModules "ILL.ILL"
      sources, collection = collectSources sub, sel
      plans, measurement = {}, {}
      ass = ILL.Ass(sub, sel, sel[1]) if state.bake
      for lineNo, sourceInfo in ipairs sources
        aegisub.cancel! if aegisub.progress.is_cancelled!
        plan = {source_info: sourceInfo}
        if state.bake or #layouts > 1
          if state.bake and #LineOps.tagCalls(sourceInfo.line.text, {"move", "t", "k", "kf", "ko", "kt"}) > 0
            windowError "Cut to shapes requires static geometry and color. Split animated lines before cutting."
        else
          plan.clips = clipTagsForLine sub, sourceInfo.line, layouts[1], measurement
          plan.grid = measurement.grid
          windowError "No gradient clips were generated." unless plan.clips and #plan.clips > 0
        plans[#plans + 1] = plan
        aegisub.progress.set math.floor(40 * lineNo / math.max(#sources, 1))

      generatedSelection = {}
      insertedBefore = 0

      for lineNo, plan in ipairs plans
        aegisub.cancel! if aegisub.progress.is_cancelled!
        sourceInfo = plan.source_info
        sourceIndex = sourceInfo.index + insertedBefore
        source = sourceInfo.line
        clips = plan.clips

        insertAt = sourceIndex + 1

        produced = 0
        insertLine = (line) ->
          LineOps.checkCancelled!
          if line.extra and source.extra and line.extra[extraKey] == source.extra[extraKey]
            line.extra[extraKey], line.extra[meshKey] = nil, nil
          sub.insert insertAt, line
          generatedSelection[#generatedSelection + 1] = insertAt
          insertAt += 1
          produced += 1

        local paint
        unless state.bake
          base = LineOps.prependTag LineOps.stripClips(source.text), implicitPositionTag(source) or ""
          paint = colorTemplate base, slots
        if clips
          layout = layouts[1]
          group = stripGroup sourceIndex, layout, #clips
          for i, band in ipairs clips
            LineOps.checkCancelled!
            geometry, steps = plan.grid.bands[i], plan.grid.steps
            weight = geometry.step / steps if steps
            sample = if steps and i > 1 then geometry.step else i
            colored = paint colorsForBand(layout, sample, steps or #clips)
            parts = if type(band) == "table" then band else {band}
            for clipTag in *parts
              line = Line source, collection
              line.text = LineOps.prependTag colored, clipTag
              rememberStrip line, clipTag, geometry, plan.grid, group, i, weight
              insertLine line
        else
          if state.bake
            cut, layers = shapeCutter ass, sub[sourceIndex], slots
            coloredCells sub, source, layouts, measurement, (poly, plans, indices, grid) ->
              cut poly, cellColors(plans, indices), grid
            for layer in *layers
              for text in *layer
                insertLine Line(source, collection, {:text})
          else
            cells, specs = meshCells sub, source, layouts, measurement, paint
            group = stripGroup sourceIndex, layouts[1], #cells
            mesh = json.encode {id: group.id, count: #cells, layouts: specs}
            for cell in *cells
              line = Line source, collection
              line.text = LineOps.prependTag cell.body, cell.tag
              rememberCell line, cell, mesh if cell.key
              insertLine line
        if produced > 0
          commented = Line source, collection
          commented.comment = true
          sub[sourceIndex] = commented
        else
          generatedSelection[#generatedSelection + 1] = sourceIndex
        insertedBefore += produced
        aegisub.progress.set 40 + math.floor(60 * lineNo / math.max(#plans, 1))

      generatedSelection
  depctrl\registerMacro main, validate

  KiteUI.publishActions()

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
