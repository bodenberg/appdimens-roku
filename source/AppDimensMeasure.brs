' ─────────────────────────────────────────────────────────────────────────────────────────────
' AppDimens for Roku — physical units and automatic fitting (optional file, no dependencies).
'
'   dp = AppDimens_PhysicalDp(12, "mm", ad.density, ppi)          ' a Roku does not report the ppi of the TV
'   steps = AppDimens_ResizeSteps(24, 72, 2)
'   size = AppDimens_LargestFitting(steps, fits, label)            ' fits(size, label) as boolean
'
' Copyright 2026 Jean Bodenberg — Apache-2.0
' ─────────────────────────────────────────────────────────────────────────────────────────────

' Length in dp: unit "mm", "cm", "inch", "dp", "px" or "sp". `ppi` is the pixels per inch of the screen
' (screen width in px / screen width in inches); without it, 160 × density, as if one dp were 1/160 inch.
function AppDimens_PhysicalDp(value as float, unit as string, density = 1.0 as float, ppi = 0.0 as float, fontScale = 1.0 as float) as float
    if not (density > 0.0) then density = 1.0
    if not (ppi > 0.0) then ppi = 160.0 * density
    if unit = "mm" then return value / 25.4 * ppi / density
    if unit = "cm" then return value / 2.54 * ppi / density
    if unit = "inch" then return value * ppi / density
    if unit = "px" then return value / density
    if unit = "sp" then return value * fontScale
    return value
end function

' Radius in dp of a circle given by its diameter, or by its circumference.
function AppDimens_Radius(value as float, unit = "dp" as string, density = 1.0 as float, ppi = 0.0 as float, fontScale = 1.0 as float, circumference = false as boolean) as float
    dp = AppDimens_PhysicalDp(value, unit, density, ppi, fontScale)
    if circumference then return dp / 6.283185307179586
    return dp / 2.0
end function

' Candidate sizes from the smaller to the larger bound, `stepSize` apart, both ends included (at most 4096).
function AppDimens_ResizeSteps(minSize as float, maxSize as float, stepSize as float) as object
    lo = minSize
    hi = maxSize
    if lo > hi then
        lo = maxSize
        hi = minSize
    end if
    if not (stepSize > 0.0) then return [lo]
    room = (hi - lo) / stepSize
    capacity = 4096
    if room < 4094.0 then capacity = Int(room) + 2
    epsilon = stepSize * 0.0001
    steps = []
    ' lo + i * step in double precision, not a running sum: thousands of additions would drift.
    first# = lo
    stride# = stepSize
    limit# = hi
    limit# = limit# + epsilon
    while steps.Count() < capacity
        x# = first# + steps.Count() * stride#
        if not (x# <= limit#) then exit while
        x! = x#
        if x! > hi then x! = hi
        steps.Push(x!)
    end while
    if steps.Count() = 0 then steps.Push(lo)
    if steps[steps.Count() - 1] < hi - epsilon and steps.Count() < capacity then steps.Push(hi)
    return steps
end function

' Largest candidate accepted by fits(size, context); 0 when none is. `steps` must be ascending.
function AppDimens_LargestFitting(steps as object, fits as function, context = invalid as dynamic) as float
    best = 0.0
    left = 0
    right = steps.Count() - 1
    while left <= right
        middle = (left + right) \ 2
        if fits(steps[middle], context) then
            best = steps[middle]
            left = middle + 1
        else
            right = middle - 1
        end if
    end while
    return best
end function
