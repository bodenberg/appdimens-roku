sub init()
    ' Design values are px on a 1920x1080 mock-up (reference mode, the default).
    ad = AppDimens()
    safe = ad.safeRect("title")

    card = m.top.findNode("card")
    card.translation = [safe.x, safe.y]
    card.width = sdp(720)                 ' global token functions, like sdp(16) on the Web
    card.height = sdp(360)

    title = m.top.findNode("title")
    title.font = "font:MediumBoldSystemFont"
    title.font.size = ad.fontSize(48)
    title.translation = [safe.x + sdp(40), safe.y + sdp(40)]

    body = m.top.findNode("body")
    body.font = "font:MediumSystemFont"
    body.font.size = ad.fontSize(28, "logarithmic")    ' TV-friendly growth for long text
    body.width = sdp(640)
    body.translation = [safe.x + sdp(40), safe.y + asdp(120)]

    m.top.summary = "space=" + ad.surfaceWidth.ToStr() + "x" + ad.surfaceHeight.ToStr() + " card=" + card.width.ToStr() + " font=" + title.font.size.ToStr()
    m.top.ready = true
end sub
