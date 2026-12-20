"""Writes icon.svg, the app icon: the arms of the three realms under a crown.

One shield parted in three, as the realms' banners are painted on the title screen and the
website: Vardmark's silver keep on blue above left, Kharzan's crimson sun over teal water on
saffron above right, Ryumon's three crossed arrows in a black disc on red below. A brass rim,
and over it a brass crown set with a jewel in each realm's colour, for the climb from
commoner to king. All on the night of the boot splash.

    python3 tools/icon.py                                   # writes icon.svg
    godot --headless --path . -s tools/render_icons.gd      # renders the app icons from it

icon.svg is 128 x 128 (the size Godot imports it at, for the window and the editor) drawn
on a 1024 grid. Its night is marked off from the arms, so render_icons.gd can render the
two apart for Android's adaptive layers. The glow fades to the splash colour at the edges,
so the opaque icons (the corners filled with that colour) show no seam where iOS rounds them.
"""
import math
import os

NIGHT = "#0e1322"
CREAM = "#f8f3e6"
INK = "#10131e"

# The heater shield on the 1024 grid, before the arms are placed: 560 wide, its top at 300,
# its point at 920. The fields meet at J; the lower lines leave J along DIAG.
SHIELD = "M232 300 H792 V560 C792 760 640 860 512 920 C384 860 232 760 232 560 Z"
J = (512, 600)
DIAG = (332, 212)
# Where the arms sit: scaled about the middle, (512, CY) of the arms' own grid at the centre.
SCALE, CY = 0.96, 522

DEFS = """<defs>
  <radialGradient id="glow" cx="512" cy="470" r="600" gradientUnits="userSpaceOnUse">
    <stop offset="0" stop-color="#1f2c4f"/><stop offset="0.6" stop-color="#141b32"/><stop offset="1" stop-color="%s"/>
  </radialGradient>
  <linearGradient id="vard" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#4677db"/><stop offset="1" stop-color="#2b4ba2"/></linearGradient>
  <linearGradient id="ryu" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#cb4535"/><stop offset="1" stop-color="#9d2a20"/></linearGradient>
  <linearGradient id="khar" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#eeb03c"/><stop offset="1" stop-color="#c98422"/></linearGradient>
  <linearGradient id="brass" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#f6d97a"/><stop offset="0.5" stop-color="#d9a944"/><stop offset="1" stop-color="#a77b2e"/></linearGradient>
</defs>""" % NIGHT


def f(v):
    return ("%.1f" % v).rstrip("0").rstrip(".")


def pts(points):
    return " L".join("%s %s" % (f(x), f(y)) for x, y in points)


def poly(points, fill, extra=""):
    return '<path d="M%s Z" fill="%s"%s/>' % (pts(points), fill, extra)


def wave(x0, x1, y, amp, length, step=3):
    out, x = [], x0
    while x <= x1 + 0.01:
        out.append((x, y - math.sin((x - x0) / length * math.tau) * amp))
        x += step
    return " ".join("%s,%s" % (f(px), f(py)) for px, py in out)


def cubic(p0, p1, p2, p3, n=40):
    out = []
    for i in range(1, n + 1):
        t = i / n
        a, b, c, d = (1 - t) ** 3, 3 * (1 - t) ** 2 * t, 3 * (1 - t) * t ** 2, t ** 3
        out.append((a * p0[0] + b * p1[0] + c * p2[0] + d * p3[0], a * p0[1] + b * p1[1] + c * p2[1] + d * p3[1]))
    return out


def shield_outline():
    """SHIELD as a polygon, for cutting the fields to it (Godot's SVG renderer drops some
    shapes inside a clip-path, so the fields are cut here instead)."""
    out = [(232, 300), (792, 300), (792, 560)]
    out += cubic((792, 560), (792, 760), (640, 860), (512, 920))
    out += cubic((512, 920), (384, 860), (232, 760), (232, 560))
    return out


def clip(subject, clipper):
    """Sutherland-Hodgman: the polygon `subject` cut to the convex polygon `clipper`."""
    n = len(clipper)
    area = sum(clipper[i][0] * clipper[(i + 1) % n][1] - clipper[(i + 1) % n][0] * clipper[i][1] for i in range(n))
    sign = 1 if area > 0 else -1

    def inside(p, a, b):
        return sign * ((b[0] - a[0]) * (p[1] - a[1]) - (b[1] - a[1]) * (p[0] - a[0])) >= 0

    def meet(p, q, a, b):
        den = (p[0] - q[0]) * (a[1] - b[1]) - (p[1] - q[1]) * (a[0] - b[0])
        t = ((p[0] - a[0]) * (a[1] - b[1]) - (p[1] - a[1]) * (a[0] - b[0])) / den
        return (p[0] + t * (q[0] - p[0]), p[1] + t * (q[1] - p[1]))

    out = subject
    for i in range(n):
        a, b = clipper[i], clipper[(i + 1) % n]
        inp, out = out, []
        if not inp:
            break
        s = inp[-1]
        for e in inp:
            if inside(e, a, b):
                if not inside(s, a, b):
                    out.append(meet(s, e, a, b))
                out.append(e)
            elif inside(s, a, b):
                out.append(meet(s, e, a, b))
            s = e
    return out


def line_in(a, b, width, within):
    """A straight line `width` thick from a to b, cut to `within`."""
    dx, dy = b[0] - a[0], b[1] - a[1]
    n = math.hypot(dx, dy)
    ox, oy = -dy / n * width / 2, dx / n * width / 2
    return poly(clip([(a[0] + ox, a[1] + oy), (b[0] + ox, b[1] + oy), (b[0] - ox, b[1] - oy), (a[0] - ox, a[1] - oy)], within), INK)


def keep(x, y, k):
    """Vardmark's keep (its banner's own drawing, scripts/ui/heraldry.gd), centred on (x, y)."""
    return ('<g transform="translate(%s %s) scale(%s) translate(-42 -56)">'
            '<path d="M24 84 V48 H30 V40 H36 V48 H48 V40 H54 V48 H60 V84 Z" fill="#eef0f5"/>'
            '<path d="M36 84 V70 A6 6 0 0 1 48 70 V84 Z" fill="#2f51ab"/>'
            '<path d="M33 30 H51 L42 18 Z" fill="#eef0f5"/><rect x="41" y="9" width="2" height="10" fill="#eef0f5"/>'
            '<path d="M43 9 H52 L49 12 L52 15 H43 Z" fill="#d8493e"/></g>') % (f(x), f(y), f(k))


def sun(x, y, r, wave_w):
    """Kharzan's sun, radius `r`, with two rows of water beneath it."""
    s = ['<circle cx="%s" cy="%s" r="%s" fill="#a8261c"/>' % (f(x), f(y), f(r))]
    for i in range(8):
        dx, dy = math.cos(math.tau * i / 8), math.sin(math.tau * i / 8)
        s.append('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="#a8261c" stroke-width="%s" stroke-linecap="round"/>' % (
            f(x + dx * r * 1.43), f(y + dy * r * 1.43), f(x + dx * r * 1.92), f(y + dy * r * 1.92), f(r * 0.29)))
    for j, dy in enumerate((r * 2.7, r * 3.45)):
        s.append('<polyline points="%s" fill="none" stroke="#1f8476" stroke-width="%s" stroke-linecap="round"/>' % (
            wave(x - wave_w / 2 + j * r * 0.25, x + wave_w / 2 - j * r * 0.25, y + dy, r * 0.21, r * 1.55), f(r * 0.31)))
    return "\n".join(s)


def arrows(x, y, k):
    """Ryumon's three crossed arrows in their black disc, centred on (x, y)."""
    s = ['<g transform="translate(%s %s) scale(%s) translate(-33 -62)">' % (f(x), f(y), f(k)),
         '<circle cx="33" cy="62" r="25" fill="#14161f"/>']
    for a in (0, -38, 38):
        s.append('<g transform="rotate(%d 33 62)"><line x1="33" y1="80" x2="33" y2="47" stroke="%s" stroke-width="2.8"/>'
                 '<path d="M33 39 L27.2 49 H38.8 Z" fill="%s"/>'
                 '<path d="M33 73 L27.5 79 M33 73 L38.5 79 M33 77.5 L27.5 83.5 M33 77.5 L38.5 83.5" stroke="%s" stroke-width="2.2" stroke-linecap="round"/></g>' % (
                     a, CREAM, CREAM, CREAM))
    s.append("</g>")
    return "\n".join(s)


def crown(cx, y, w):
    """A brass crown `w` wide, its band's foot at `y`, a jewel in each realm's colour."""
    h = w * 0.5
    l, r = cx - w / 2, cx + w / 2
    outline = [(l, y), (l, y - h * 0.32), (l - w * 0.03, y - h), (l + w * 0.2, y - h * 0.55), (cx - w * 0.22, y - h * 1.05),
               (cx, y - h * 0.62), (cx + w * 0.22, y - h * 1.05), (r - w * 0.2, y - h * 0.55), (r + w * 0.03, y - h), (r, y - h * 0.32), (r, y)]
    s = [poly(outline, "url(#brass)", ' stroke="#5e4318" stroke-width="%s" stroke-linejoin="round"' % f(w * 0.02))]
    s.append('<rect x="%s" y="%s" width="%s" height="%s" fill="#b88a35"/>' % (f(l), f(y - h * 0.3), f(w), f(h * 0.06)))
    for px, py in [(l - w * 0.03, y - h), (cx - w * 0.22, y - h * 1.05), (cx + w * 0.22, y - h * 1.05), (r + w * 0.03, y - h)]:
        s.append('<circle cx="%s" cy="%s" r="%s" fill="#f6d97a" stroke="#5e4318" stroke-width="%s"/>' % (f(px), f(py), f(w * 0.055), f(w * 0.016)))
    for dx, colour in [(-0.27, "#3f6fd3"), (0, "#c54032"), (0.27, "#e7a834")]:
        jx, jy, jr = cx + dx * w, y - h * 0.15, w * 0.045
        s.append(poly([(jx, jy - jr * 1.3), (jx + jr, jy), (jx, jy + jr * 1.3), (jx - jr, jy)], colour,
                      ' stroke="#5e4318" stroke-width="%s"' % f(w * 0.01)))
    return "\n".join(s)


def arms():
    sh = shield_outline()
    lf = (J[0] - DIAG[0] * 4, J[1] + DIAG[1] * 4)
    rf = (J[0] + DIAG[0] * 4, J[1] + DIAG[1] * 4)
    s = [crown(512, 272, 300)]
    s.append(poly(clip([(-500, -500), (J[0], -500), J, lf, (-500, lf[1])], sh), "url(#vard)"))
    s.append(poly(clip([(J[0], -500), (1600, -500), (1600, rf[1]), rf, J], sh), "url(#khar)"))
    s.append(poly(clip([J, rf, (1600, rf[1]), (1600, 2000), (-500, 2000), (-500, lf[1]), lf], sh), "url(#ryu)"))
    s.append(keep(372, 472, 3.0))
    s.append(sun(652, 420, 40, 200))
    s.append(arrows(512, 752, 2.85))
    for a, b in [((512, 290), J), (J, (J[0] - DIAG[0], J[1] + DIAG[1])), (J, (J[0] + DIAG[0], J[1] + DIAG[1]))]:
        s.append(line_in(a, b, 7, sh))
    s.append('<path d="%s" fill="none" stroke="url(#brass)" stroke-width="22" stroke-linejoin="round"/>' % SHIELD)
    s.append('<path d="%s" fill="none" stroke="#3b2a10" stroke-width="4" stroke-linejoin="round"/>' % SHIELD)
    return "\n".join(s)


def icon_svg():
    return """<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 1024 1024">
<!-- Written by tools/icon.py: change that and run it again rather than editing this. -->
%s
<!-- night -->
<rect width="1024" height="1024" rx="192" fill="url(#glow)"/>
<!-- /night -->
<!-- arms -->
<g transform="translate(512 512) scale(%s) translate(-512 -%d)">
%s
</g>
<!-- /arms -->
</svg>
""" % (DEFS, f(SCALE), CY, arms())


if __name__ == "__main__":
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "icon.svg")
    with open(path, "w") as out:
        out.write(icon_svg())
    print("Wrote icon.svg")
