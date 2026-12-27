' The pages of the gallery.

' A real screen: everything is sized with tokens, inside the title-safe zone.
sub departuresPage(safe as object)
    drawBox(m.content, m.left, m.y, m.wide, sdp(230), m.lamp)
    drawText(m.content, "Night trains", m.left + sdp(40), m.y + sdp(36), 72, "0x0E1A2BFF", true)
    drawText(m.content, "Beds from 39 EUR", m.left + sdp(40), m.y + sdp(144), 32, "0x0E1A2BFF")
    m.y = m.y + sdp(230 + 24)
    trains = [["21:52", "Vienna", "via Salzburg"], ["22:15", "Zagreb", "via Villach"], ["22:40", "Rome", "via Bologna"], ["23:05", "Hamburg", "via Hannover"]]
    for each train in trains
        drawBox(m.content, m.left, m.y, m.wide, sdp(120), m.panel)
        drawText(m.content, train[0], m.left + sdp(40), m.y + sdp(34), 44, m.lamp, true)
        drawText(m.content, train[1], m.left + sdp(240), m.y + sdp(20), 36, m.ink, true)
        drawText(m.content, train[2], m.left + sdp(240), m.y + sdp(68), 26, m.dim)
        m.y = m.y + sdp(120 + 16)
    end for
    m.shown["bottom"] = m.y
    m.shown["safeBottom"] = safe.y + safe.height
end sub

sub strategiesPage()
    ad = simulated()
    heading("The 12 strategies", "16 through every strategy. " + screenNote())
    names = AppDimens_Strategies()
    prefixes = AppDimens_Prefixes()
    largest = 0.0
    for i = 0 to names.Count() - 1
        value = ad.dp(names[i], 16)
        if value > largest then largest = value
    end for
    for i = 0 to names.Count() - 1
        ' The same as ad.asdp(16), ad.pwsdp(16)… by name.
        valueRow(names[i] + ": " + prefixes[i] + "sdp(16)", "", ad.resolve(prefixes[i] + "sdp", 16), largest)
    end for
end sub

sub conditionsPage()
    ad = simulated()
    heading("Axes and conditions", screenNote())
    valueRow("sdp(16)", "smallest side", ad.sdp(16), 0)
    valueRow("hdp(16)", "height", ad.hdp(16), 0)
    valueRow("wdp(16)", "width", ad.wdp(16), 0)
    valueRow("sdpa(16)", "corrected by the aspect ratio", ad.sdpa(16), 0)
    valueRow("sdpi(16)", "not scaled in a split window", ad.sdpi(16), 0)
    valueRow("sdpPh(16)", "smallest side, but height in portrait", ad.resolve("sdpPh", 16), 0)
    valueRow("16wdpLh", "the text form: width, but height in landscape", ad.dimen("16wdpLh"), 0)
    valueRow("pickOrientation(16, 24)", "24 in landscape", ad.sdp(ad.pickOrientation(16, 24)), 0)
    valueRow("pickMinSw(16, 600, 24)", "24 from 600 dp on", ad.sdp(ad.pickMinSw(16, 600, 24)), 0)
    valueRow("spaceW(10)", "10 % of the width", ad.spaceW(10), 0)
    valueRow("spaceH(10)", "10 % of the height", ad.spaceH(10), 0)
end sub

sub textPage()
    ad = simulated()
    heading("Text", screenNote())
    valueRow("ssp(16)", "follows the font size", ad.ssp(16), 0)
    valueRow("sem(16)", "ignores the font size", ad.sem(16), 0)
    valueRow("logssp(16)", "grows slowly: long text", ad.logssp(16), 0)
    valueRow("fontSize(16)", "a whole number, for Font.size", ad.fontSize(16), 0, " px")
    m.y = m.y + sdp(24)
    sample = "Breakfast is served one hour before arrival."
    for each size in [24, 32, 44]
        drawText(m.content, sample, m.left, m.y, size, m.ink, false, m.wide)
        m.y = m.y + sdp(size * 1.7)
    end for
end sub

sub customPage()
    ad = simulated()
    heading("Your own strategy", "48 through each one. " + screenNote())
    rows = [
        ["JSON: brand", "brand"]
        ["JSON: brandDense", "brandDense"]
        ["Code: product", "product"]
        ["Text formula", m.formula]
        ["Preset: tvSafe", "tvSafe"]
        ["Preset: readableText", "readableText"]
    ]
    largest = 0.0
    for each row in rows
        value = ad.cdp(48, row[1])
        if value > largest then largest = value
    end for
    for each row in rows
        valueRow(row[0], "", ad.cdp(48, row[1]), largest)
    end for
    m.y = m.y + sdp(24)
    drawText(m.content, "pkg:/config/strategies.json is the same file on every platform.", m.left, m.y, 24, m.dim)
    drawText(m.content, "Formula: " + m.formula, m.left, m.y + sdp(44), 24, m.dim)
end sub

' The three modes on this TV, and the zones where every TV shows the picture.
sub coordinatesPage(safe as object)
    space = AppDimens_CoordinateSpace()
    heading("Coordinates and safe zones", "This channel draws in " + space.width.ToStr() + " x " + space.height.ToStr())
    size = { width: space.width, height: space.height }
    for each mode in ["reference", "tv", "pixel"]
        options = { mode: mode }
        options.Append(size)
        ad = AppDimens_Create(options)
        m.shown[mode] = ad.px(ad.sdp(96))
        drawText(m.content, "mode " + mode, m.left, m.y, 24, m.ink)
        drawText(m.content, "sdp(96) covers " + decimals(m.shown[mode]) + " coordinates", m.left + sdp(400), m.y, 24, m.dim)
        m.y = m.y + sdp(48)
    end for
    m.y = m.y + sdp(24)

    ' A small TV with both zones, at 40 % of the size.
    scale = 0.4
    title = m.ad.safeRect("title")
    zones = [
        { x: 0.0, y: 0.0, width: m.ad.surfaceWidth, height: m.ad.surfaceHeight, color: m.panel, name: "Whole picture" }
        { x: safe.x, y: safe.y, width: safe.width, height: safe.height, color: "0x2B4468FF", name: "Action safe, 90 %" }
        { x: title.x, y: title.y, width: title.width, height: title.height, color: "0x3F6496FF", name: "Title safe, 80 %" }
    ]
    legend = m.left + m.ad.surfaceWidth * scale + sdp(32)
    for i = 0 to 2
        zone = zones[i]
        drawBox(m.content, m.left + zone.x * scale, m.y + zone.y * scale, zone.width * scale, zone.height * scale, zone.color)
        drawBox(m.content, legend, m.y + sdp(i * 48 + 4), sdp(24), sdp(24), zone.color)
        drawText(m.content, zone.name, legend + sdp(40), m.y + sdp(i * 48), 24, m.ink)
    end for
    m.shown["titleX"] = title.x
end sub

' Lengths in real centimetres, and text that grows until its box is full (AppDimensMeasure.brs).
sub measurePage()
    heading("Units and fitting", "10 cm at their real size on each TV. A Roku does not report the size of its TV, so ask for it.")
    diagonal = Sqr(m.ad.surfaceWidth * m.ad.surfaceWidth + m.ad.surfaceHeight * m.ad.surfaceHeight)
    for each inches in [32, 43, 65]
        ' With the density at 1, the result is in the coordinates of this channel.
        length = AppDimens_PhysicalDp(10, "cm", 1.0, diagonal / inches)
        m.shown[inches.ToStr() + " inch TV"] = length
        drawText(m.content, inches.ToStr() + " inch TV", m.left, m.y, 24, m.ink)
        drawBox(m.content, m.left + sdp(400), m.y + sdp(6), length, sdp(20), m.lamp)
        m.y = m.y + sdp(48)
    end for
    m.y = m.y + sdp(32)

    sample = "Platform 7"
    steps = AppDimens_ResizeSteps(20, 160, 2)
    for each wide in [240, 480, 960]
        room = { text: sample, width: sdp(wide) - sdp(32), height: sdp(110) }
        size = AppDimens_LargestFitting(steps, textFits, room)
        m.shown["size in " + wide.ToStr()] = size
        drawBox(m.content, m.left, m.y, sdp(wide), sdp(130), m.panel)
        label = drawText(m.content, sample, m.left + sdp(16), m.y + sdp(10), size, m.ink, true)
        m.shown["text in " + wide.ToStr()] = label.boundingRect().width
        m.shown["room in " + wide.ToStr()] = room.width
        m.y = m.y + sdp(130 + 16)
    end for
end sub

' Does the text, in this size, stay inside the room? A label outside the screen measures it.
function textFits(size as float, room as object) as boolean
    if m.ruler = invalid then m.ruler = CreateObject("roSGNode", "Group")
    label = drawText(m.ruler, room.text, 0, 0, size, m.ink, true)
    needs = label.boundingRect()
    m.ruler.removeChild(label)
    return needs.width <= room.width and needs.height <= room.height
end function
