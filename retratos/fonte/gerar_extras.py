"""Gera Guardião, Oráculo e Demônio do Tempo no estilo do pacote.
uso: python3 gerar_extras.py <gerador_portraits.py> <pasta_saida>"""
import importlib.util, subprocess, sys, os
GEN = sys.argv[1]; OUTDIR = sys.argv[2]
spec = importlib.util.spec_from_file_location("gerador_portraits", GEN)
g = importlib.util.module_from_spec(spec); spec.loader.exec_module(g)
P, L, C, T, F, E, mirror, both = g.P, g.L, g.C, g.T, g.F, g.E, g.mirror, g.both
OUT = g.OUT

def guardiao():
    c = g.Char("guardiao", "Guardião do Tempo", "#8fd3c8", skin="#c99a78", face="normal", iris="#2f5d57")
    c.std_body("#1f3b3a"); c.layers["body"].append(L("M400,700 L400,1100", OUT, 3, 0.6))
    c.layers["body"].append(L("M330,700 Q400,780 470,700", "#8fd3c8", 6, 0.9))
    c.rim_body(); c.std_neck(); c.std_head()
    c.eyes("calm"); c.brows("#2a2a2a", 9); c.nose_mouth("neutral")
    c.layers["hair"].append(P("M333,352 Q338,270 400,262 Q462,270 467,352 Q430,318 400,324 Q370,318 333,352 Z", "#2a2a2a", 5))
    c.emblem_glow(f'<circle cx="640" cy="330" r="80" fill="#e8fffb" stroke="#8fd3c8" stroke-width="8"/><path d="M640,330 L640,280 M640,330 L680,350" stroke="#1f3b3a" stroke-width="10" stroke-linecap="round"/>' + T(640, 470, "GUARDIÃO", 34, "#e8fffb"))
    return c

def oraculo():
    c = g.Char("oraculo", "Oráculo", "#7fd6ff", skin="#aee6ff", face="soft", iris="#0b3a5a")
    c.std_body("#10243a"); c.layers["body"].append(L("M400,700 L400,1100", "#7fd6ff", 3, 0.7))
    c.layers["body"].append(L("M300,760 L500,760 M290,860 L510,860", "#7fd6ff", 3, 0.5))
    c.rim_body(); c.std_neck(); c.std_head()
    c.eyes("calm"); c.brows("#7fd6ff", 7); c.nose_mouth("neutral")
    # capuz luminoso + terceiro olho
    c.layers["hair"].append(P("M322,420 Q310,270 400,250 Q490,270 478,420 Q470,330 400,318 Q330,330 322,420 Z", "#10243a", 6))
    c.layers["hair"].append(P("M390,330 Q400,318 410,330 Q400,342 390,330 Z", "#e8fbff", 3))
    bin_ = "".join(T(560 + (k % 4) * 46, 250 + (k // 4) * 64, "01"[(k * 7 + k // 3) % 2], 52, "#e8fbff") for k in range(12))
    c.emblem_glow(bin_)
    return c

def demonio():
    c = g.Char("demonio", "Demônio do Tempo", "#ff4d6d", skin="#7c2a44", face="long", iris="#ffd23f")
    c.std_body("#1c0b16"); c.layers["body"].append(L("M400,700 L400,1100", "#ff4d6d", 3, 0.6))
    c.rim_body(); c.std_neck(); c.std_head()
    c.eyes("stern"); c.brows("#12060c", 11); c.nose_mouth("neutral")
    # chifres curvos e cabelo em chamas
    c.layers["hair"] += both(P, "M338,350 Q300,290 316,214 Q344,262 366,318 Z", "#2a1a22", 5)
    c.layers["hair"].append(P("M340,352 Q350,290 400,276 Q450,290 460,352 Q430,312 400,314 Q370,312 340,352 Z", "#12060c", 5))
    c.emblem_glow(f'<circle cx="640" cy="330" r="90" fill="none" stroke="#ff4d6d" stroke-width="12"/><path d="M640,330 L640,262 M640,330 L596,356" stroke="#ffd0d8" stroke-width="12" stroke-linecap="round"/>' + T(640, 470, "O INSTANTE", 30, "#ffd0d8"))
    return c

os.makedirs(OUTDIR, exist_ok=True)
for fn in (guardiao, oraculo, demonio):
    c = fn()
    svg = os.path.join(OUTDIR, f"{c.key}.svg")
    open(svg, "w").write(c.svg())
    subprocess.run(["rsvg-convert", "-z", "1.5", "-o", os.path.join(OUTDIR, f"{c.key}.png"), svg], check=True)
print("ok")
