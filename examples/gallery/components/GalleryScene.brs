' The gallery: a menu of pages, and a screen to simulate. Up/down change the page, left/right change the
' screen, OK changes the font scale. The layout itself is made with tokens, in px of a 1920x1080 mock-up.

sub init()
    m.ink = "0xF4F1E8FF"
    m.dim = "0x9AA6B8FF"
    m.lamp = "0xFFC53DFF"
    m.panel = "0x17273DFF"
    m.bar = "0x5B7393FF"

    m.ad = AppDimens()                       ' this TV, reference mode: mock-up px → coordinates
    m.background = m.top.findNode("background")
    m.background.width = m.ad.surfaceWidth
    m.background.height = m.ad.surfaceHeight
    m.menu = m.top.findNode("menu")
    m.content = m.top.findNode("content")

    m.pages = ["Departures", "Strategies", "Axes and conditions", "Text", "Your own strategy", "Coordinates and safe zones", "Units and fitting"]
    m.screens = [
        { name: "TV, 960 x 540 dp", options: { width: 1920, height: 1080, mode: "tv" } }
        { name: "Tablet, 800 x 1280 dp", options: { width: 800, height: 1280, mode: "pixel", uiMode: "tablet" } }
        { name: "Phone, 360 x 740 dp", options: { width: 360, height: 740, mode: "pixel", uiMode: "phone" } }
        { name: "Phone on its side, 740 x 360 dp", options: { width: 740, height: 360, mode: "pixel", uiMode: "phone" } }
        { name: "Split window, 360 x 400 dp", options: { width: 360, height: 400, mode: "pixel", uiMode: "phone", multiWindow: true } }
    ]
    loadStrategies()
    m.top.setFocus(true)
    render()
end sub

' Three ways to write a strategy: the JSON document shared with every platform, code, and a text formula.
sub loadStrategies()
    err = AppDimens_LoadStrategies(ReadAsciiFile("pkg:/config/strategies.json"))
    if err <> "" then print "strategies.json: "; err
    AppDimens_CustomFactor("product", function(s)
        f = s.width / 360.0
        if f < 0.85 then return 0.85
        if f > 1.8 then return 1.8
        return f
    end function)
    m.formula = "base * clamp(pow(sw / 360, 0.6), 0.85, 1.6)"
end sub

' The simulated screen: an instance of its own, next to the one of this TV.
function simulated() as object
    options = {}
    options.Append(m.screens[m.top.screenIndex].options)
    options.fontScale = m.top.fontScale
    ad = AppDimens_Create(options)
    AppDimens_InstallCustom(ad)
    return ad
end function

sub render()
    if m.pages = invalid then return
    m.shown = {}
    m.shown.SetModeCaseSensitive()
    m.menu.removeChildrenIndex(m.menu.getChildCount(), 0)
    m.content.removeChildrenIndex(m.content.getChildCount(), 0)
    safe = m.ad.safeRect("action")
    m.left = safe.x + sdp(440)               ' where the page starts
    m.y = safe.y
    m.wide = safe.x + safe.width - m.left

    drawText(m.menu, "AppDimens", safe.x, safe.y, 40, m.ink, true)
    for i = 0 to m.pages.Count() - 1
        color = m.dim
        if i = m.top.page then color = m.lamp
        drawText(m.menu, m.pages[i], safe.x, safe.y + sdp(100 + i * 60), 28, color, i = m.top.page)
    end for
    help = ["Up, down: page", "Left, right: screen", "OK: font size"]
    for i = 0 to 2
        drawText(m.menu, help[i], safe.x, safe.y + safe.height - sdp(120 - i * 40), 24, m.dim)
    end for

    page = m.top.page
    if page = 0 then
        departuresPage(safe)
    else if page = 1 then
        strategiesPage()
    else if page = 2 then
        conditionsPage()
    else if page = 3 then
        textPage()
    else if page = 4 then
        customPage()
    else if page = 5 then
        coordinatesPage(safe)
    else
        measurePage()
    end if
    m.top.values = FormatJson(m.shown)
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if not press then return false
    if key = "down" then
        m.top.page = (m.top.page + 1) mod m.pages.Count()
    else if key = "up" then
        m.top.page = (m.top.page + m.pages.Count() - 1) mod m.pages.Count()
    else if key = "right" then
        m.top.screenIndex = (m.top.screenIndex + 1) mod m.screens.Count()
    else if key = "left" then
        m.top.screenIndex = (m.top.screenIndex + m.screens.Count() - 1) mod m.screens.Count()
    else if key = "OK" then
        steps = { "1": 1.3, "1.3": 1.6 }
        nextScale = steps[Str(m.top.fontScale).Trim()]
        if nextScale = invalid then nextScale = 1.0
        m.top.fontScale = nextScale
    else
        return false
    end if
    return true
end function

' ── Drawing ─────────────────────────────────────────────────────────────────────────────────

function drawText(parent as object, value as string, x as float, y as float, size as float, color as string, bold = false as boolean, width = 0.0 as float) as object
    label = CreateObject("roSGNode", "Label")
    label.font = "font:MediumSystemFont"
    if bold then label.font = "font:MediumBoldSystemFont"
    label.font.size = m.ad.fontSize(size)    ' fonts take whole sizes
    label.color = color
    label.translation = [x, y]
    if width > 0 then
        label.width = width
        label.wrap = true
    end if
    label.text = value
    parent.appendChild(label)
    return label
end function

sub drawBox(parent as object, x as float, y as float, width as float, height as float, color as string)
    rect = CreateObject("roSGNode", "Rectangle")
    rect.translation = [x, y]
    rect.width = width
    rect.height = height
    rect.color = color
    parent.appendChild(rect)
end sub

sub heading(title as string, note as string)
    drawText(m.content, title, m.left, m.y, 40, m.ink, true)
    drawText(m.content, note, m.left, m.y + sdp(58), 24, m.dim, false, m.wide)
    m.y = m.y + sdp(140)
end sub

function screenNote() as string
    return m.screens[m.top.screenIndex].name + ", font size " + Int(m.top.fontScale * 100 + 0.5).ToStr() + " %"
end function

' One value: its call, a bar and the number. The number also goes to `values`.
sub valueRow(call as string, meaning as string, value as float, largest as float, unit = " dp" as string)
    m.shown[call] = value
    drawText(m.content, call, m.left, m.y, 24, m.ink)
    x = m.left + sdp(400)
    if largest > 0 then
        drawBox(m.content, x, m.y + sdp(6), sdp(560) * value / largest, sdp(20), m.bar)
    else
        drawText(m.content, meaning, x, m.y, 24, m.dim)
    end if
    drawText(m.content, decimals(value) + unit, m.left + m.wide - sdp(140), m.y, 24, m.lamp)
    m.y = m.y + sdp(48)
end sub

function decimals(value as float) as string
    hundredths = Int(value * 100 + 0.5)
    rest = (hundredths mod 100).ToStr()
    if Len(rest) = 1 then rest = "0" + rest
    return Int(hundredths / 100).ToStr() + "." + rest
end function
