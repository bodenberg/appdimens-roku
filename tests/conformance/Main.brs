' Answers the shared AppDimens conformance cases (github.com/bodenberg/appdimens, conformance/).
' Run with `npm run conformance`: tests/conformance.mjs packages this file with the library.

sub Main(args as dynamic)
    documents = {}
    documents.SetModeCaseSensitive()
    for each line in ReadAsciiFile("pkg:/requests.jsonl").Split(Chr(10))
        if line <> "" then
            request = ParseJson(line)
            out = Answer(request.op, request["in"], documents)
            out.id = request.id
            for each key in ["value", "factor", "dp", "spDp", "first", "last"]
                if out[key] <> invalid then out[key] = Precise(out[key])
            end for
            print "ANSWER "; FormatJson(out)
        end if
    end for
end sub

' FormatJson writes six digits of a float, and more of a double.
function Precise(value as double) as double
    return value
end function

function Window(s as object) as object
    ad = AppDimens_Metrics(s.width, s.height, s.density, s.fontScale, s.multiWindow, s.smallestWidth, s.landscape)
    ad.mode = "tv"
    AppDimens__InstallMethods(ad)
    return ad
end function

function Snapshot(s as object) as object
    return AppDimens_CustomScreen(s.width, s.height, s.density, s.fontScale, s.device, s.multiWindow, s.smallestWidth, s.landscape)
end function

function IndexOf(names as object, name as string) as integer
    for i = 0 to names.Count() - 1
        if names[i] = name then return i
    end for
    return -1
end function

function UpTo(size as float, limit as dynamic) as boolean
    return size <= limit
end function

function Answer(op as string, c as object, documents as object) as object
    if op = "factor" then
        qualifier = IndexOf(["SMALL_WIDTH", "HEIGHT", "WIDTH"], c.qualifier)
        inverter = IndexOf(["DEFAULT", "PH_TO_LW", "PW_TO_LH", "LH_TO_PW", "LW_TO_PH", "SW_TO_LH", "SW_TO_LW", "SW_TO_PH", "SW_TO_PW"], c.inverter)
        strategy = IndexOf(AppDimens_Strategies(), c.strategy)
        return { value: AppDimens_ComputeFactor(Window(c.screen), strategy, qualifier, inverter, c.ignoreMultiWindow, c.aspectRatio, c.sensitivity) }
    else if op = "name" then
        ad = Window(c.screen)
        if ad.DoesExist(c.name) then return { value: ad[c.name](c.base) }
        value = ad.resolve(c.name, c.base)
        if value = invalid then return { unsupported: "name " + c.name }
        return { value: value }
    else if op = "size" then
        token = AppDimens_Prefixes()[IndexOf(AppDimens_Strategies(), c.strategy)] + { dp: "sdp", sp: "ssp", em: "sem" }[c.kind]
        if c.px then token = token + "Px"
        return { value: Window(c.screen).resolve(token, c.base) }
    else if op = "space" then
        ad = Window(c.screen)
        if c.axis = "WIDTH" then return { value: ad.spaceW(c.percent) }
        if c.axis = "HEIGHT" then return { value: ad.spaceH(c.percent) }
        return { value: ad.spaceSw(c.percent) }
    else if op = "unit" then
        dp = AppDimens_PhysicalDp(c.value, c.unit, c.density, c.ppi, c.fontScale)
        if c["to"] = "px" then return { value: dp * c.density }
        if c["to"] = "sp" then return { value: dp / c.fontScale }
        return { value: dp }
    else if op = "radius" then
        return { value: AppDimens_Radius(c.value, c.unit, c.density, c.ppi, c.fontScale, c.from = "circumference") }
    else if op = "resize" then
        return { value: AppDimens_LargestFitting(AppDimens_ResizeSteps(c.min, c.max, c["step"]), UpTo, c.limit) }
    else if op = "resizeSteps" then
        steps = AppDimens_ResizeSteps(c.min, c.max, c["step"])
        return { count: steps.Count(), first: steps[0], last: steps[steps.Count() - 1] }
    else if op = "expression" then
        strategy = AppDimens_Formula(c.formula)
        if strategy = invalid then return { error: true }
        value = AppDimens_ScaleResolved(AppDimens_ResolveStrategy(strategy, Snapshot(c.screen)), c.base)
        if value <> value or Abs(value) > 3.4e38 then return { nonFinite: true }
        return { value: value }
    else if op = "document" then
        AppDimens_ResetStrategies()
        return { accepted: AppDimens_LoadStrategies(c.document) = "" }
    else if op = "custom" then
        decoded = documents[c.document]
        if decoded = invalid then
            decoded = AppDimens_DecodeStrategies(c.document)
            documents[c.document] = decoded
        end if
        r = AppDimens_ResolveStrategy(decoded.strategies[c.strategy], Snapshot(c.screen))
        return { factor: r.factor, dp: AppDimens_ScaleResolved(r, c.base), spDp: AppDimens_ScaleSpResolved(r, c.base), rules: r.rules }
    end if
    return { unsupported: "operation " + op }
end function
