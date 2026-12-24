extends RefCounted
## Shared v1.0 brand tokens. Gameplay tile colors are deliberately independent.
const ACCENT := Color("#24E5DF")
const MAGENTA := Color("#FF38B8")
const VIOLET := Color("#8438E8")
const ROYAL := Color("#4920A2")
const BACKGROUND := Color("#180B35")
const TEXT := Color("#E5FFFD")
const MUTED := Color("#C5AFE8")
const SURFACE := Color("#2C1D49")
const OUTLINE := Color("#8B72BC")
const DANGER := Color("#FF90A7")
static func panel(fill: Color, opacity: float, emphasized: bool = false) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = Color(fill.r,fill.g,fill.b,opacity)
    style.set_corner_radius_all(18)
    style.border_color = ACCENT if emphasized else OUTLINE
    style.set_border_width_all(2)
    return style

static func button(primary: bool = false) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = ACCENT if primary else SURFACE
    style.border_color = ACCENT if primary else OUTLINE
    style.set_corner_radius_all(14)
    style.set_border_width_all(2)
    return style

static func button_text(primary: bool = false) -> Color:
    return BACKGROUND if primary else TEXT

static func ratio(value: int, target: int) -> float:
    return clampf(float(value)/float(maxi(1,target)),0.0,1.0)
