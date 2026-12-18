#!/usr/bin/env python3
"""Gera retratos estilo "boon screen" (Hades) para personagens da computação.
Saída: SVG + PNG transparente por personagem e uma camada de aura separada."""
import math, os, subprocess, sys

OUT = "#1a1020"
W, H = 800, 1100
CX = 400


# ---------------------------------------------------------------- utilidades
def hx(c):
    c = c.lstrip("#"); return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4))

def mix(a, b, t):
    a, b = hx(a), hx(b)
    return "#%02x%02x%02x" % tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))

def P(d, fill, sw=5, extra=""):
    return (f'<path d="{d}" fill="{fill}" stroke="{OUT}" stroke-width="{sw}" '
            f'stroke-linejoin="round" stroke-linecap="round" {extra}/>')

def F(d, fill, op=1.0, extra=""):
    return f'<path d="{d}" fill="{fill}" opacity="{op}" {extra}/>'

def L(d, col=OUT, sw=4, op=1.0, extra=""):
    return (f'<path d="{d}" fill="none" stroke="{col}" stroke-width="{sw}" opacity="{op}" '
            f'stroke-linecap="round" stroke-linejoin="round" {extra}/>')

def C(x, y, r, fill, sw=4, extra=""):
    st = "" if "stroke=" in extra else f'stroke="{OUT}" '
    sw_ = "" if "stroke-width" in extra else f'stroke-width="{sw}" '
    return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{fill}" {st}{sw_}{extra}/>'

def E(x, y, rx, ry, fill, sw=4, extra=""):
    return f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="{fill}" stroke="{OUT}" stroke-width="{sw}" {extra}/>'

def T(x, y, s, size, fill, extra=""):
    return (f'<text x="{x}" y="{y}" font-family="DejaVu Serif" font-weight="bold" font-size="{size}" '
            f'text-anchor="middle" fill="{fill}" {extra}>{s}</text>')

def mirror(d):
    """Espelha um path (apenas comandos absolutos M L Q C Z com pares x,y) no eixo x=400."""
    import re
    out, toks = [], re.findall(r"[A-Za-z]|-?\d+(?:\.\d+)?", d)
    i, expect_x = 0, True
    for t in toks:
        if t.isalpha():
            out.append(t); expect_x = True; continue
        v = float(t)
        if expect_x:
            out.append(f"{2 * CX - v:g}")
        else:
            out.append(f"{v:g}")
        expect_x = not expect_x
    res, k = [], 0
    while k < len(out):
        if out[k].isalpha():
            res.append(out[k]); k += 1
        else:
            res.append(out[k] + "," + out[k + 1]); k += 2
    return " ".join(res)

def both(fn, d, *a, **kw):
    return [fn(d, *a, **kw), fn(mirror(d), *a, **kw)]

def gear(cx, cy, r, teeth, fill, sw=4, hole=0.35):
    pts = []
    n = teeth * 4
    for i in range(n):
        ang = 2 * math.pi * i / n
        rr = r if (i % 4) in (0, 1) else r * 0.78
        pts.append(f"{cx + rr * math.cos(ang):.1f},{cy + rr * math.sin(ang):.1f}")
    d = "M" + " L".join(pts) + " Z"
    return P(d, fill, sw) + C(cx, cy, r * hole, OUT, 0)


# ---------------------------------------------------------------- anatomia
FACES = {
    "normal": "M334,330 L331,440 L350,503 L384,546 L416,546 L450,503 L469,440 L466,330 Q400,282 334,330 Z",
    "long":   "M336,322 L333,445 L352,518 L386,564 L414,564 L448,518 L467,445 L464,322 Q400,276 336,322 Z",
    "round":  "M326,335 Q320,452 350,512 Q380,556 400,557 Q420,556 450,512 Q480,452 474,335 Q400,284 326,335 Z",
    "soft":   "M338,335 Q333,440 352,500 Q378,546 400,549 Q422,546 448,500 Q467,440 462,335 Q400,288 338,335 Z",
}
BODIES = {
    "male":   "M188,1100 L203,800 Q220,700 330,660 L470,660 Q580,700 597,800 L612,1100 Z",
    "female": "M222,1100 L232,815 Q248,718 345,672 L455,672 Q552,718 568,815 L578,1100 Z",
}


class Char:
    def __init__(self, key, name, glow, skin="#e8b896", face="normal", body="male",
                 iris="#5a3a28"):
        self.key, self.name, self.glow, self.skin = key, name, glow, skin
        self.face, self.body, self.iris = face, body, iris
        self.deep = mix(glow, "#140a1c", 0.72)          # cor de sombra tingida pelo "deus"
        self.layers = {k: [] for k in ("back", "body", "neck", "head", "face",
                                       "beard", "hair", "acc", "emblem")}

    def shade(self, c, t=0.42):
        return mix(c, self.deep, t)

    def light(self, c, t=0.35):
        return mix(c, mix(self.glow, "#ffffff", 0.5), t)

    # --- partes padrão
    def std_body(self, fill, shadow=True):
        d = BODIES[self.body]
        s = [P(d, fill, 6)]
        if shadow:
            s.append(F("M470,660 Q520,760 500,1100 L640,1100 L640,660 Z", self.shade(fill, 0.55), 0.85,
                       f'clip-path="url(#{self.key}_body)"'))
        self.layers["body"] += s

    def std_neck(self):
        d = "M366,515 L364,668 Q400,690 436,668 L434,515 Z"
        self.layers["neck"] += [P(d, self.skin, 5),
                                F("M364,520 L436,520 L436,600 Q400,575 364,600 Z", self.shade(self.skin, 0.5), 0.9),
                                F("M412,520 L436,520 L436,668 L414,672 Z", self.shade(self.skin, 0.4), 0.6)]

    def std_head(self, ears=True):
        fd = FACES[self.face]
        s = []
        if ears:
            for x in (331, 469):
                s.append(E(x, 445, 15, 30, self.skin, 4))
            s.append(E(469, 445, 11, 24, self.shade(self.skin, 0.4), 0))
        s.append(P(fd, self.skin, 6))
        clip = f'clip-path="url(#{self.key}_face)"'
        sh = self.shade(self.skin, 0.45)
        s.append(F("M424,270 Q446,400 404,570 L540,570 L540,270 Z", sh, 0.9, clip))      # lado direito
        s.append(F("M352,452 Q370,468 388,462 L384,480 Q362,484 350,470 Z", sh, 0.35, clip))  # maçã do rosto
        s.append(F("M300,505 Q400,560 500,505 L500,580 L300,580 Z", sh, 0.5, clip))       # mandíbula
        # luz de contorno do lado esquerdo
        s.append(L("M341,340 L339,440 L357,498", self.light(self.glow, 0.2), 6, 0.85))
        self.layers["head"] += s

    def eyes(self, mood="calm", lids=True):
        s = []
        for side in (-1, 1):
            x = CX + side * 32
            white = (f"M{x - 22 * side},428 Q{x - 2 * side},413 {x + 22 * side},425 "
                     f"Q{x + 2 * side},437 {x - 22 * side},428 Z")
            s.append(F(white, "#f3ebe3"))
            ix = x - 3 * side
            s.append(f'<circle cx="{ix}" cy="426" r="8.5" fill="{self.iris}"/>')
            s.append(f'<circle cx="{ix}" cy="426" r="4" fill="{OUT}"/>')
            s.append(f'<circle cx="{ix - 3}" cy="423" r="2.2" fill="#ffffff"/>')
            s.append(L(f"M{x - 24 * side},430 Q{x - 2 * side},410 {x + 24 * side},424", OUT, 6))
            if lids:
                s.append(L(f"M{x - 18 * side},436 Q{x},440 {x + 18 * side},431", OUT, 2.5, 0.55))
            # sobrancelhas
            if mood == "calm":
                b = f"M{x - 26 * side},404 Q{x},392 {x + 26 * side},400"
            elif mood == "stern":
                b = f"M{x - 26 * side},398 Q{x},398 {x + 26 * side},408"
            elif mood == "raised":
                b = f"M{x - 26 * side},400 Q{x},384 {x + 26 * side},396"
            else:  # smirk: uma levantada
                b = (f"M{x - 26 * side},400 Q{x},386 {x + 26 * side},394" if side < 0 else
                     f"M{x - 26 * side},402 Q{x},398 {x + 26 * side},406")
            self.browline = getattr(self, "browline", [])
            self.browline.append(b)
        self.layers["face"] += s

    def brows(self, col, sw=9):
        for b in self.browline:
            self.layers["face"].append(L(b, col, sw))
            self.layers["face"].append(L(b, OUT, 2, 0.6))

    def nose_mouth(self, mouth="neutral", lips=None):
        s = [L("M399,434 L391,480 Q399,489 411,481", OUT, 4),
             F("M402,440 L414,478 L404,480 Z", self.shade(self.skin, 0.5), 0.5)]
        if lips:
            s.append(F("M380,512 Q392,505 400,509 Q408,505 420,512 Q400,528 380,512 Z", lips))
        if mouth == "neutral":
            s.append(L("M381,513 Q400,517 419,512", OUT, 4))
        elif mouth == "smirk":
            s.append(L("M381,514 Q402,518 422,506", OUT, 4))
        elif mouth == "smile":
            s.append(L("M378,508 Q400,526 422,508", OUT, 4))
        elif mouth == "firm":
            s.append(L("M383,514 L417,514", OUT, 5))
        s.append(L("M392,527 Q400,530 408,527", OUT, 3, 0.45))
        self.layers["face"] += s

    def glasses(self, kind="round", col="#2a2230"):
        s = []
        for side in (-1, 1):
            x = CX + side * 32
            if kind == "round":
                s.append(f'<circle cx="{x}" cy="428" r="26" fill="#bfe8ff" fill-opacity="0.12" '
                         f'stroke="{col}" stroke-width="5"/>')
            else:
                s.append(f'<rect x="{x - 29}" y="408" width="58" height="38" rx="8" fill="#bfe8ff" '
                         f'fill-opacity="0.12" stroke="{col}" stroke-width="5"/>')
            s.append(L(f"M{x - 16},416 L{x - 4},412", "#ffffff", 3, 0.6))
        s.append(L("M386,424 Q400,416 414,424", col, 5))
        s.append(L("M342,424 L334,430", col, 5) + L("M458,424 L466,430", col, 5))
        self.layers["acc"] += s

    def rim_body(self):
        d = ("M214,820 Q230,712 334,672" if self.body == "male" else "M242,830 Q258,728 348,684")
        self.layers["body"].append(L(d, self.light(self.glow, 0.2), 8, 0.9))

    def emblem_glow(self, inner):
        self.layers["emblem"].append(f'<g filter="url(#{self.key}_glow)">{inner}</g>')

    # --- montagem
    def svg(self, parts=("back", "body", "neck", "head", "face", "beard", "hair", "acc")):
        defs = f'''<defs>
<clipPath id="{self.key}_face"><path d="{FACES[self.face]}"/></clipPath>
<clipPath id="{self.key}_body"><path d="{BODIES[self.body]}"/></clipPath>
<filter id="{self.key}_glow" x="-50%" y="-50%" width="200%" height="200%">
  <feGaussianBlur stdDeviation="9" in="SourceGraphic" result="b"/>
  <feMerge><feMergeNode in="b"/><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge>
</filter>
</defs>'''
        order = parts
        HEAD_T = 'transform="translate(400,604) scale(1.22) translate(-400,-546)"'
        def tf(k):
            if k in ("back", "head", "face", "beard", "hair", "acc"):
                return HEAD_T
            if k == "emblem":
                return 'transform="translate(28,-10)"'
            return ""
        body = "\n".join(f'<g id="{k}" {tf(k)}>' + "\n".join(self.layers[k]) + "</g>" for k in order)
        return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}">'
                f'{defs}\n{body}</svg>')

    def aura_svg(self):
        g, rays = self.glow, []
        cx, cy = 400, 430
        n = 44
        for i in range(n):
            a = 2 * math.pi * i / n + 0.04
            length = 470 if i % 2 == 0 else 330
            if i % 4 == 1: length = 400
            wdt = 0.018 if i % 2 == 0 else 0.012
            r0 = 120
            p1 = (cx + r0 * math.cos(a - wdt * 3), cy + r0 * math.sin(a - wdt * 3))
            p2 = (cx + length * math.cos(a), cy + length * math.sin(a))
            p3 = (cx + r0 * math.cos(a + wdt * 3), cy + r0 * math.sin(a + wdt * 3))
            rays.append(f'<path d="M{p1[0]:.1f},{p1[1]:.1f} L{p2[0]:.1f},{p2[1]:.1f} '
                        f'L{p3[0]:.1f},{p3[1]:.1f} Z" fill="{mix(g, "#ffffff", 0.35)}" opacity="0.85"/>')
        return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}">
<defs><radialGradient id="rg" cx="{cx}" cy="{cy}" r="460" gradientUnits="userSpaceOnUse">
<stop offset="0" stop-color="{mix(g, '#ffffff', 0.6)}" stop-opacity="0.95"/>
<stop offset="0.35" stop-color="{g}" stop-opacity="0.55"/>
<stop offset="1" stop-color="{g}" stop-opacity="0"/></radialGradient>
<filter id="soft"><feGaussianBlur stdDeviation="2"/></filter></defs>
<circle cx="{cx}" cy="{cy}" r="460" fill="url(#rg)"/>
<g filter="url(#soft)">{''.join(rays)}</g>
<circle cx="{cx}" cy="{cy}" r="190" fill="none" stroke="{mix(g, '#ffffff', 0.5)}" stroke-width="3" opacity="0.6"/>
</svg>'''


# ---------------------------------------------------------------- personagens
def coat_with_lapels(c, coat, shirt, tie=None, lapel=None, buttons=None):
    c.std_body(coat)
    lap = lapel or c.light(coat, 0.18)
    c.layers["body"] += [
        P("M352,662 L400,820 L448,662 Z", shirt, 5),
        P("M342,662 L298,700 L374,930 L400,820 Z", lap, 5),
        P("M458,662 L502,700 L426,930 L400,820 Z", c.shade(lap, 0.35), 5),
    ]
    if tie:
        c.layers["body"] += [P("M390,690 L410,690 L417,800 L400,826 L383,800 Z", tie, 4),
                             P("M386,668 L414,668 L410,692 L390,692 Z", c.shade(tie, 0.3), 4)]
    if buttons:
        for y in (960, 1030):
            c.layers["body"].append(C(400, y, 9, buttons, 3))
    c.rim_body()


def leibniz():
    c = Char("leibniz", "Gottfried Wilhelm Leibniz", "#f2c14e", iris="#4a3020")
    wig, wd = "#5a3b26", "#3a2418"
    # peruca barroca: massa de trás + cachos
    c.layers["back"].append(P("M300,330 Q292,232 400,214 Q508,232 500,330 L548,520 Q566,650 520,742 "
                              "L470,712 L466,420 L334,420 L330,712 L280,742 Q234,650 252,520 Z", wd, 6))
    curls = []
    for i, y in enumerate(range(300, 760, 46)):
        off = 18 * math.sin(i * 1.3)
        for x0 in (282 + off, 518 - off):
            curls.append(C(x0, y, 34, wig, 4))
            curls.append(L(f"M{x0 - 16},{y - 10} Q{x0},{y - 24} {x0 + 14},{y - 8}", c.light(wig, 0.4), 4, 0.8))
    for x0 in range(318, 500, 40):
        y0 = 238 + abs(x0 - 400) * 0.35
        curls.append(C(x0, y0, 32, wig, 4))
        curls.append(L(f"M{x0 - 14},{y0 - 8} Q{x0},{y0 - 22} {x0 + 14},{y0 - 6}", c.light(wig, 0.4), 4, 0.8))
    c.layers["back"] += curls
    # casaco barroco
    coat = "#7a2335"
    c.std_body(coat)
    gold = "#e6b84a"
    c.layers["body"] += [
        L("M360,668 L346,1100", gold, 10), L("M440,668 L454,1100", gold, 10),
        L("M360,668 L346,1100", OUT, 2), L("M440,668 L454,1100", OUT, 2),
        P("M360,668 L440,668 L454,1100 L346,1100 Z", "#efe3cf", 5),
    ]
    for y in (760, 840, 920, 1000):
        c.layers["body"].append(C(400, y, 8, gold, 3))
    # jabot de renda
    for k, y in enumerate((655, 700, 745)):
        w = 44 - k * 6
        c.layers["body"].append(P(f"M{400 - w},{y} Q{400 - w / 2},{y - 14} 400,{y - 4} Q{400 + w / 2},{y - 14} "
                                  f"{400 + w},{y} Q{400 + w * 0.8},{y + 40} 400,{y + 46} Q{400 - w * 0.8},{y + 40} {400 - w},{y} Z",
                                  "#fbf6ee", 4))
    c.rim_body()
    c.std_neck(); c.std_head(ears=False)
    c.eyes("raised"); c.brows("#3a2418", 8); c.nose_mouth("smirk")
    # franja da peruca
    c.layers["hair"].append(P("M330,350 Q330,262 400,252 Q470,262 470,350 Q446,318 400,322 Q354,318 330,350 Z", wig, 5))
    for x0 in (342, 372, 402, 432, 458):
        c.layers["hair"].append(L(f"M{x0},{300 + abs(x0 - 400) * .2} q12,-18 24,0", c.light(wig, 0.4), 4, 0.8))
    c.emblem_glow(C(640, 300, 74, "none", 0, f'stroke="{gold}" stroke-width="6"') +
                  T(640, 335, "∫", 104, "#fff6d6") + T(640, 210, "0 1", 40, gold) +
                  T(640, 420, "dx", 34, gold))
    return c


def lovelace():
    c = Char("lovelace", "Ada Lovelace", "#c77dff", skin="#f0c9b0", face="soft", body="female", iris="#3b2a4a")
    hair = "#2b1a16"
    c.layers["back"] += [P("M322,360 Q314,262 400,250 Q486,262 478,360 L484,480 L316,480 Z", hair, 6),
                         P("M352,236 Q400,196 448,236 Q440,270 400,268 Q360,270 352,236 Z", hair, 5)]
    # ombros nus + vestido fora do ombro
    c.std_body(c.skin)
    dress = "#5b2a86"
    c.layers["body"] += [
        P("M222,1100 L226,830 Q300,795 400,812 Q500,795 574,830 L578,1100 Z", dress, 6),
        F("M470,800 L600,820 L600,1100 L470,1100 Z", c.shade(dress, 0.5), 0.8, f'clip-path="url(#lovelace_body)"'),
        L("M228,832 Q300,798 400,814 Q500,798 572,832", "#f3e8ff", 10),
        L("M228,832 Q300,798 400,814 Q500,798 572,832", OUT, 2),
        L("M360,672 Q400,720 440,672", "#e9d6a8", 4),
        C(400, 724, 11, "#c77dff", 3),
    ]
    c.rim_body()
    c.std_neck(); c.std_head(ears=False)
    c.eyes("calm"); c.brows(hair, 7); c.nose_mouth("neutral", lips="#b85a6a")
    # risca ao meio e cachos laterais
    c.layers["hair"] += [P("M400,290 Q342,292 328,370 Q330,420 338,442 Q344,372 400,302 Z", hair, 5),
                         P(mirror("M400,290 Q342,292 328,370 Q330,420 338,442 Q344,372 400,302 Z"), hair, 5),
                         L("M372,306 Q350,330 342,380", c.light(hair, 0.5), 4, 0.7)]
    for y in (440, 482, 524):
        for x in (322, 478):
            c.layers["hair"].append(E(x, y, 15, 22, hair, 4))
            c.layers["hair"].append(L(f"M{x - 6},{y - 12} q8,6 0,18", c.light(hair, 0.5), 3, 0.7))
    c.layers["hair"].append(C(452, 300, 13, "#e9d6a8", 3) + C(452, 300, 5, "#c77dff", 0))
    # cartão perfurado
    card = '<g transform="translate(640,300) rotate(-12)">'
    card += '<path d="M-90,-60 L70,-60 L90,-40 L90,60 L-90,60 Z" fill="#f3e8ff" stroke="#c77dff" stroke-width="6"/>'
    for r in range(4):
        for k in range(8):
            if (r * 3 + k * 5) % 7 < 3:
                card += f'<rect x="{-76 + k * 20}" y="{-44 + r * 24}" width="9" height="15" fill="#5b2a86"/>'
    card += '</g>' + T(640, 430, "B₇", 40, "#f3e8ff")
    c.emblem_glow(card)
    return c


def babbage():
    c = Char("babbage", "Charles Babbage", "#e09f3e", skin="#e7b48f", iris="#4b5a66")
    grey = "#9c938a"
    coat_with_lapels(c, "#22202c", "#f4efe6", lapel="#2e2b3a")
    c.layers["body"] += [P("M362,640 L348,712 L396,694 Z", "#f4efe6", 4), P(mirror("M362,640 L348,712 L396,694 Z"), "#f4efe6", 4),
                         P("M362,694 Q400,676 438,694 L428,770 Q400,782 372,770 Z", "#141218", 4)]
    c.std_neck(); c.std_head()
    # testa calva com rugas
    c.layers["head"] += [L("M368,350 Q400,340 432,350", OUT, 2.5, 0.4), L("M374,368 Q400,360 426,368", OUT, 2.5, 0.35)]
    c.eyes("stern"); c.brows("#7c746c", 11); c.nose_mouth("firm")
    side = "M330,348 Q314,404 328,452 L344,440 Q336,398 348,362 Z"
    chops = "M331,430 L324,506 Q338,552 382,566 L386,540 Q362,522 356,474 L350,430 Z"
    c.layers["hair"] += both(P, side, grey, 4) + both(P, chops, grey, 5)
    c.layers["hair"] += both(L, "M336,460 Q340,500 356,530", c.light(grey, 0.5), 3, 0.8)
    c.emblem_glow(gear(610, 290, 70, 12, "#e09f3e") + gear(700, 380, 46, 9, "#f6c97a") +
                  gear(690, 215, 30, 7, "#c27c1e"))
    return c


def hopper():
    c = Char("hopper", "Grace Hopper", "#4cc9f0", skin="#efc6a8", face="soft", body="female", iris="#3a5a78")
    hair = "#cfcad2"
    navy = "#1b2648"
    coat_with_lapels(c, navy, "#f4f6fb", tie="#111522", lapel="#24305a")
    c.layers["body"] += [C(400, 960, 8, "#e8c45a", 3), C(400, 1030, 8, "#e8c45a", 3),
                         L("M245,1060 L320,1060", "#e8c45a", 9), L("M245,1080 L320,1080", "#e8c45a", 5)]
    star = "M0,-14 L4,-4 L14,-4 L6,3 L9,13 L0,7 L-9,13 L-6,3 L-14,-4 L-4,-4 Z"
    c.layers["body"].append(f'<path transform="translate(330,700)" d="{star}" fill="#e8c45a" stroke="{OUT}" stroke-width="2"/>')
    c.std_neck(); c.std_head()
    c.eyes("raised"); c.brows("#9a949e", 7); c.nose_mouth("smile", lips="#b86a6a")
    c.layers["hair"].append(P("M330,392 Q314,300 360,270 Q400,252 440,270 Q486,300 470,392 Q462,338 430,326 "
                              "Q400,334 370,326 Q338,338 330,392 Z", hair, 5))
    for x, y in ((340, 330), (360, 300), (390, 284), (420, 284), (448, 300), (462, 330), (372, 322), (430, 322), (402, 314)):
        c.layers["hair"].append(L(f"M{x - 12},{y + 4} q12,-18 24,0", c.shade(hair, 0.35), 3.5))
    c.layers["acc"] += [C(331, 470, 6, "#f8f4ec", 2), C(469, 470, 6, "#f8f4ec", 2)]
    moth = '<g transform="translate(640,300)">'
    moth += '<path d="M0,-4 Q-60,-80 -100,-40 Q-96,10 0,8 Z" fill="#a7e6f8" stroke="#4cc9f0" stroke-width="5"/>'
    moth += '<path d="M0,-4 Q60,-80 100,-40 Q96,10 0,8 Z" fill="#a7e6f8" stroke="#4cc9f0" stroke-width="5"/>'
    moth += '<path d="M0,8 Q-50,70 -80,50 Q-70,20 0,8 Z" fill="#7fd6f0" stroke="#4cc9f0" stroke-width="5"/>'
    moth += '<path d="M0,8 Q50,70 80,50 Q70,20 0,8 Z" fill="#7fd6f0" stroke="#4cc9f0" stroke-width="5"/>'
    moth += '<ellipse cx="0" cy="10" rx="9" ry="34" fill="#1b2648"/>'
    moth += '<path d="M-3,-22 Q-20,-55 -30,-60 M3,-22 Q20,-55 30,-60" stroke="#1b2648" stroke-width="4" fill="none"/></g>'
    c.emblem_glow(moth + T(640, 420, "BUG", 40, "#e8fbff"))
    return c


def boole():
    c = Char("boole", "George Boole", "#80ed99", skin="#e9bb98", face="long", iris="#4a3a2a")
    hair = "#2c1f19"
    coat_with_lapels(c, "#1f2d27", "#f4efe6", lapel="#2a3b33")
    c.layers["body"] += [P("M364,640 L350,708 L396,692 Z", "#f4efe6", 4), P(mirror("M364,640 L350,708 L396,692 Z"), "#f4efe6", 4),
                         P("M400,700 L360,682 L360,722 Z", "#121a16", 4), P("M400,700 L440,682 L440,722 Z", "#121a16", 4),
                         C(400, 702, 8, "#121a16", 3)]
    c.std_neck(); c.std_head()
    c.eyes("calm"); c.brows(hair, 8); c.nose_mouth("neutral")
    c.layers["hair"].append(P("M332,392 Q316,296 382,272 Q452,258 480,316 Q486,364 470,400 Q462,338 428,326 "
                              "Q392,318 360,344 Q342,360 332,392 Z", hair, 5))
    c.layers["hair"] += [L("M360,300 Q410,280 456,306", c.light(hair, 0.45), 4, 0.8),
                         L("M346,330 Q380,300 420,302", c.light(hair, 0.45), 3, 0.6)]
    c.layers["hair"] += both(P, "M333,420 L329,490 L344,500 L348,430 Z", hair, 4)
    c.emblem_glow(T(600, 300, "∧", 80, "#e6ffe9") + T(690, 300, "∨", 80, "#e6ffe9") + T(645, 395, "¬", 80, "#e6ffe9") +
                  C(645, 320, 110, "none", 0, 'stroke="#80ed99" stroke-width="5"'))
    return c


def turing():
    c = Char("turing", "Alan Turing", "#ff5d73", skin="#ecc0a0", face="long", iris="#4b5a72")
    hair = "#3a2618"
    tweed = "#7a6248"
    coat_with_lapels(c, tweed, "#f2f0ea", tie="#6b1f2c", lapel="#86704f")
    for i in range(14):
        x = 220 + i * 28
        c.layers["body"].append(L(f"M{x},800 l14,260", c.shade(tweed, 0.3), 2.5, 0.45,
                                  'clip-path="url(#turing_body)"'))
    c.std_neck(); c.std_head()
    c.eyes("calm"); c.brows(hair, 8); c.nose_mouth("smirk")
    c.layers["hair"].append(P("M330,396 Q316,300 372,274 Q440,258 474,300 Q488,344 470,396 Q460,346 428,334 "
                              "Q392,326 362,336 Q344,352 330,396 Z", hair, 5))
    c.layers["hair"] += [L("M372,280 Q366,300 360,338", OUT, 3, 0.7),
                         L("M392,282 Q440,282 464,318", c.light(hair, 0.45), 4, 0.8),
                         L("M342,330 q8,-16 18,-22", c.light(hair, 0.45), 3, 0.7)]
    tape = '<g transform="translate(640,320)">'
    for k, s in enumerate("10110"):
        x = -120 + k * 48
        tape += f'<rect x="{x}" y="-28" width="48" height="56" fill="#ffe3e8" stroke="#ff5d73" stroke-width="5"/>'
        tape += f'<text x="{x + 24}" y="15" font-family="DejaVu Sans Mono" font-weight="bold" font-size="36" text-anchor="middle" fill="#6b1f2c">{s}</text>'
    tape += '<path d="M-20,-90 L20,-90 L0,-44 Z" fill="#ff5d73" stroke="#ffe3e8" stroke-width="4"/></g>'
    c.emblem_glow(tape + T(640, 420, "q₀ → q₁", 34, "#ffe3e8"))
    return c


def von_neumann():
    c = Char("vonneumann", "John von Neumann", "#ff9f1c", skin="#ebbd99", face="round", iris="#4a3a2a")
    hair = "#2e2420"
    coat_with_lapels(c, "#2b3040", "#f6f4ef", tie="#8a2e2e", lapel="#353b4f")
    c.layers["body"] += [P("M300,880 L346,872 L340,900 L300,906 Z", "#f6f4ef", 3),
                         L("M392,720 l18,16 M390,750 l20,18 M388,780 l22,18", "#c95b3b", 3)]
    c.std_neck(); c.std_head()
    c.eyes("calm"); c.brows(hair, 8); c.nose_mouth("smile")
    c.layers["hair"] += both(P, "M330,404 Q324,334 352,312 Q350,360 346,400 Z", hair, 4)
    c.layers["hair"].append(P("M356,316 Q400,294 444,316 Q420,310 400,312 Q380,310 356,316 Z", hair, 3))
    c.layers["head"] += [L("M370,352 Q400,344 430,352", OUT, 2, 0.3)]
    diag = '<g transform="translate(640,300)" font-family="DejaVu Sans" font-weight="bold">'
    diag += '<rect x="-110" y="-50" width="90" height="70" rx="8" fill="#fff0db" stroke="#ff9f1c" stroke-width="5"/>'
    diag += '<rect x="20" y="-50" width="90" height="70" rx="8" fill="#fff0db" stroke="#ff9f1c" stroke-width="5"/>'
    diag += '<text x="-65" y="-6" font-size="24" text-anchor="middle" fill="#5a3200">CPU</text>'
    diag += '<text x="65" y="-6" font-size="24" text-anchor="middle" fill="#5a3200">MEM</text>'
    diag += '<path d="M-20,-28 L20,-28 M-20,-2 L20,-2" stroke="#fff0db" stroke-width="6"/>'
    diag += '<rect x="-45" y="50" width="90" height="50" rx="8" fill="#fff0db" stroke="#ff9f1c" stroke-width="5"/>'
    diag += '<text x="0" y="83" font-size="22" text-anchor="middle" fill="#5a3200">I/O</text>'
    diag += '<path d="M-65,20 L-30,50 M65,20 L30,50" stroke="#fff0db" stroke-width="6"/></g>'
    c.emblem_glow(diag)
    return c


def ritchie():
    c = Char("ritchie", "Dennis Ritchie", "#3a86ff", skin="#e8b896", iris="#3a2a1a")
    hair = "#2a1b12"
    c.layers["back"].append(P("M316,360 Q308,264 400,252 Q492,264 484,360 L504,600 Q486,660 442,646 "
                              "L460,420 L340,420 L358,646 Q314,660 296,600 Z", hair, 6))
    c.std_body("#2c3e66")
    c.layers["body"] += [P("M346,664 L400,730 L454,664 L470,700 L400,760 L330,700 Z", "#c9d6ee", 5),
                         L("M400,760 L400,1100", OUT, 3, 0.6)]
    for x in range(220, 600, 46):
        c.layers["body"].append(L(f"M{x},780 L{x},1100", c.shade("#2c3e66", 0.4), 6, 0.5, 'clip-path="url(#ritchie_body)"'))
    c.rim_body()
    c.std_neck(); c.std_head(ears=False)
    c.eyes("calm"); c.brows(hair, 8); c.nose_mouth("neutral")
    c.layers["beard"] += [P("M333,438 L338,522 Q360,612 400,622 Q440,612 462,522 L467,438 Q452,482 440,502 "
                            "Q420,524 400,522 Q380,524 360,502 Q348,482 333,438 Z", hair, 5),
                          P("M372,500 Q400,488 428,500 Q414,512 400,507 Q386,512 372,500 Z", hair, 4),
                          L("M362,540 q6,30 20,50 M418,590 q16,-20 20,-50 M398,560 l0,40", c.light(hair, 0.4), 3, 0.7)]
    c.layers["hair"].append(P("M330,384 Q328,288 400,278 Q472,288 470,384 Q452,328 400,322 Q348,328 330,384 Z", hair, 5))
    c.layers["hair"] += [L("M352,300 Q390,290 430,300", c.light(hair, 0.4), 3, 0.7),
                         P("M330,384 L322,470 L338,470 L340,400 Z", hair, 4), P(mirror("M330,384 L322,470 L338,470 L340,400 Z"), hair, 4)]
    c.emblem_glow(T(640, 360, "C", 170, "#e6f0ff", 'stroke="#3a86ff" stroke-width="6"') +
                  T(640, 430, "{ ; }", 40, "#cfe0ff"))
    return c


def thompson():
    c = Char("thompson", "Ken Thompson", "#2dc653", skin="#ebbb98", iris="#44607a")
    grey = "#bdb6ac"
    sweater = "#4a5a3a"
    c.std_body(sweater)
    c.layers["body"] += [P("M342,664 Q400,712 458,664 L470,690 Q400,744 330,690 Z", c.shade(sweater, 0.2), 5),
                         P("M368,664 L400,700 L432,664 Z", "#e8e2d6", 4)]
    for y in range(760, 1100, 30):
        c.layers["body"].append(L(f"M200,{y} L600,{y}", c.shade(sweater, 0.35), 3, 0.5, 'clip-path="url(#thompson_body)"'))
    c.rim_body()
    c.std_neck(); c.std_head()
    c.eyes("calm"); c.brows("#8f887e", 8); c.nose_mouth("smirk")
    c.layers["beard"] += [P("M333,444 L340,512 Q362,580 400,588 Q438,580 460,512 L467,444 Q452,484 440,500 "
                            "Q420,520 400,518 Q380,520 360,500 Q348,484 333,444 Z", grey, 5),
                          P("M372,500 Q400,490 428,500 Q414,511 400,506 Q386,511 372,500 Z", grey, 4),
                          L("M366,540 q8,22 20,32 M418,566 q12,-12 18,-30", c.shade(grey, 0.4), 3, 0.7)]
    c.layers["hair"] += both(P, "M330,410 Q320,330 360,304 Q356,350 346,404 Z", grey, 4)
    c.layers["hair"].append(P("M360,304 Q400,286 440,304 Q424,322 400,318 Q376,322 360,304 Z", grey, 4))
    c.glasses("rect")
    term = '<g transform="translate(640,310)">'
    term += '<rect x="-110" y="-80" width="220" height="150" rx="12" fill="#06130a" stroke="#2dc653" stroke-width="6"/>'
    term += '<rect x="-110" y="-80" width="220" height="26" rx="12" fill="#2dc653"/>'
    term += '<text x="-90" y="-10" font-family="DejaVu Sans Mono" font-weight="bold" font-size="34" fill="#b8ffca">$ ed</text>'
    term += '<text x="-90" y="40" font-family="DejaVu Sans Mono" font-weight="bold" font-size="34" fill="#b8ffca">$ _</text></g>'
    c.emblem_glow(term + T(640, 440, "UNIX", 34, "#d6ffe0"))
    return c


def torvalds():
    c = Char("torvalds", "Linus Torvalds", "#ffd60a", skin="#f0c4a2", iris="#4c6a88")
    hair = "#a37b52"
    tee = "#1f2a3a"
    c.std_body(tee)
    c.layers["body"] += [L("M346,664 Q400,712 454,664", c.light(tee, 0.3), 10), L("M346,664 Q400,712 454,664", OUT, 2),
                         L("M246,960 L280,1100 M554,960 L520,1100", c.shade(tee, 0.5), 5, 0.6)]
    c.rim_body()
    c.std_neck(); c.std_head()
    c.eyes("raised"); c.brows("#8a6640", 7); c.nose_mouth("smirk")
    c.layers["hair"].append(P("M334,378 Q326,302 370,286 Q400,280 430,286 Q474,302 466,378 Q454,330 430,320 "
                              "Q412,332 400,326 Q386,332 370,320 Q346,330 334,378 Z", hair, 5))
    c.layers["hair"] += [L("M352,302 q10,-8 24,-8 M410,292 q14,0 26,8", c.light(hair, 0.45), 3.5, 0.8)]
    c.glasses("rect", "#3a2e28")
    git = '<g transform="translate(640,300)" stroke="#ffd60a" stroke-width="8" fill="none">'
    git += '<path d="M-60,-100 L-60,110 M-60,-30 Q40,-30 40,40 L40,60 M40,60 Q40,100 -60,110"/></g>'
    for x, y in ((580, 200), (580, 270), (580, 410), (680, 350)):
        git += C(x, y, 18, "#fff6c2", 5, 'stroke="#ffd60a"')
    c.emblem_glow(git + T(705, 230, "git", 40, "#fff6c2"))
    return c


def napier():
    c = Char("napier", "John Napier", "#f4a261", skin="#e5b48e", face="long", iris="#4a5a50")
    grey = "#c9c2b6"
    c.std_body("#20181c")
    for y in (820, 900, 980, 1060):
        c.layers["body"].append(C(400, y, 8, "#d9a441", 3))
    c.layers["body"] += [L("M300,700 L280,1100 M500,700 L520,1100", "#3a2a2e", 6, 0.8)]
    c.rim_body()
    c.std_neck(); c.std_head()
    c.eyes("stern"); c.brows("#a69f94", 9); c.nose_mouth("firm")
    # gola de rufos
    ruff = [E(400, 650, 150, 44, "#f6f1e7", 5)]
    for k in range(18):
        a = 2 * math.pi * k / 18
        x, y = 400 + 140 * math.cos(a), 650 + 38 * math.sin(a)
        ruff.append(C(round(x), round(y), 16, "#f6f1e7", 3))
    c.layers["body"] += ruff
    c.layers["beard"] += [P("M333,444 L340,540 Q360,690 400,736 Q440,690 460,540 L467,444 Q452,490 432,506 "
                            "Q400,518 368,506 Q348,490 333,444 Z", grey, 5),
                          P("M368,500 Q400,486 432,500 Q446,520 450,530 Q420,512 400,510 Q380,512 350,530 Q354,520 368,500 Z", grey, 4)]
    for x in (370, 390, 410, 430):
        c.layers["beard"].append(L(f"M{x},560 Q{x + (400 - x) * .3},640 {400 + (x - 400) * .4},700", c.shade(grey, 0.4), 3, 0.7))
    c.layers["hair"] += both(P, "M334,390 Q322,440 330,500 L344,470 Q340,430 344,396 Z", grey, 4)
    c.layers["hair"].append(P("M334,346 Q336,266 400,258 Q464,266 466,346 Q400,324 334,346 Z", "#141014", 5))
    c.layers["hair"].append(L("M352,300 Q400,280 448,300", "#4a3e48", 3, 0.8))
    rods = ""
    for k, col in enumerate("3719"):
        x = 560 + k * 44
        rods += f'<rect x="{x}" y="190" width="38" height="230" rx="4" fill="#fbe7d2" stroke="#f4a261" stroke-width="5"/>'
        rods += f'<text x="{x + 19}" y="226" font-family="DejaVu Serif" font-weight="bold" font-size="28" text-anchor="middle" fill="#6a3416">{col}</text>'
        for j in range(1, 4):
            v = int(col) * (j + 1)
            rods += f'<path d="M{x + 38},{226 + j * 52 - 30} L{x},{226 + j * 52 + 10}" stroke="#f4a261" stroke-width="2"/>'
            rods += f'<text x="{x + 19}" y="{226 + j * 52}" font-family="DejaVu Sans" font-weight="bold" font-size="20" text-anchor="middle" fill="#6a3416">{v}</text>'
    c.emblem_glow(rods + T(645, 470, "log", 40, "#fff0e2"))
    return c


def protagonista():
    c = Char("protagonista", "Inspetor Temporal (original)", "#7df9ff", skin="#f0c39f", iris="#c98a1a")
    hair = "#d4622a"
    coat = "#45285a"
    c.std_body(coat)
    vest = "#d8a73a"
    c.layers["body"] += [
        P("M352,664 L400,760 L448,664 L462,1100 L338,1100 Z", vest, 5),
        P("M370,664 L400,700 L430,664 Z", "#f4f1ea", 4),
        L("M360,880 Q400,930 440,880", "#f2d27a", 4), C(440, 880, 7, "#f2d27a", 2),
        P("M336,664 L292,700 L330,1100 L346,1100 L356,720 Z", c.light(coat, 0.2), 5),
        P(mirror("M336,664 L292,700 L330,1100 L346,1100 L356,720 Z"), c.shade(coat, 0.3), 5),
        # gola alta virada (forro turquesa)
        P("M334,672 L296,548 L350,602 L370,668 Z", "#1f8a92", 5),
        P(mirror("M334,672 L296,548 L350,602 L370,668 Z"), "#16656b", 5),
        # bolsos e engenhocas
        P("M232,930 L300,924 L304,990 L236,996 Z", c.shade(coat, 0.2), 4),
        P("M500,924 L568,930 L564,996 L496,990 Z", c.shade(coat, 0.45), 4),
        L("M240,940 L298,935", "#d8a73a", 3), L("M502,935 L560,940", "#d8a73a", 3),
    ]
    for y in (800, 860, 940, 1010):
        c.layers["body"].append(C(400, y, 6, "#f4f1ea", 2))
    # ombreira de bronze com braço mecânico
    c.layers["body"] += [P("M216,790 Q236,700 320,676 L330,740 Q270,750 240,812 Z", "#b9873a", 5),
                         gear(262, 740, 26, 8, "#d8a73a", 3),
                         L("M240,720 L196,620 L232,560", "#8c6a3a", 10), L("M240,720 L196,620 L232,560", OUT, 2),
                         C(196, 620, 10, "#d8a73a", 3), C(240, 548, 24, "#bff8ff", 5, 'fill-opacity="0.5"'),
                         L("M224,536 l10,-6", "#ffffff", 3)]
    c.rim_body()
    c.std_neck(); c.std_head()
    c.eyes("smirk"); c.brows("#b5501f", 8); c.nose_mouth("smirk")
    c.layers["face"].append(L("M352,462 l4,0 M362,468 l3,0 M440,464 l4,0", "#c0704a", 3, 0.7))  # sardas
    c.layers["hair"].append(P("M328,392 L318,330 L344,340 L338,288 L370,304 L380,258 L406,294 L432,254 L442,298 "
                              "L474,282 L462,330 L484,326 L472,392 Q456,346 420,338 Q390,346 360,338 Q340,350 328,392 Z", hair, 5))
    c.layers["hair"] += [L("M352,300 L372,318 M408,276 L414,306 M444,292 L438,316", c.light(hair, 0.45), 4, 0.8)]
    # óculos de proteção com lentes-relógio na testa
    gog = [L("M326,352 Q400,330 474,352", "#5a3a22", 16), L("M326,352 Q400,330 474,352", OUT, 2)]
    for x in (368, 432):
        gog += [C(x, 344, 28, "#b9873a", 5), C(x, 344, 19, "#9ff4ff", 3),
                L(f"M{x},344 L{x},331 M{x},344 L{x + 10},349", OUT, 3)]
    c.layers["acc"] += gog
    watch = '<g transform="translate(640,310)">'
    watch += '<circle r="86" fill="#0e3a40" stroke="#d8a73a" stroke-width="10"/><circle r="70" fill="#bff8ff"/>'
    for k in range(12):
        a = 2 * math.pi * k / 12
        watch += f'<path d="M{62 * math.cos(a):.1f},{62 * math.sin(a):.1f} L{52 * math.cos(a):.1f},{52 * math.sin(a):.1f}" stroke="#0e3a40" stroke-width="5"/>'
    watch += '<path d="M0,0 L0,-46 M0,0 L32,18" stroke="#0e3a40" stroke-width="7" stroke-linecap="round"/>'
    watch += '<circle cx="0" cy="-96" r="12" fill="none" stroke="#d8a73a" stroke-width="6"/>'
    watch += '<path d="M-120,40 Q-70,-10 -96,-60 M120,-40 Q70,10 96,60" stroke="#7df9ff" stroke-width="5" fill="none"/></g>'
    c.emblem_glow(watch)
    return c


BUILDERS = [leibniz, lovelace, babbage, hopper, boole, turing, von_neumann,
            ritchie, thompson, torvalds, napier, protagonista]


def main(outdir):
    for sub in ("personagens", "extras/auras", "extras/simbolos", "svg"):
        os.makedirs(os.path.join(outdir, sub), exist_ok=True)
    meta = []
    for b in BUILDERS:
        c = b()
        jobs = (("", c.svg(), "personagens"),
                ("_aura", c.aura_svg(), "extras/auras"),
                ("_simbolo", c.svg(parts=("emblem",)), "extras/simbolos"))
        for kind, data, folder in jobs:
            svg_path = os.path.join(outdir, "svg", f"{c.key}{kind}.svg")
            with open(svg_path, "w") as f:
                f.write(data)
            png = os.path.join(outdir, folder, f"{c.key}{kind}.png")
            subprocess.run(["rsvg-convert", "-z", "1.5", "-o", png, svg_path], check=True)
        meta.append((c.key, c.name, c.glow))
    return meta


if __name__ == "__main__":
    import json
    print(json.dumps(main(sys.argv[1])))
