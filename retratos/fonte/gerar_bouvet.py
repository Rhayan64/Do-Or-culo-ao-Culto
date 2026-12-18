"""Gera o retrato do padre Joachim Bouvet no mesmo estilo do pacote de retratos.
Carrega o gerador original por caminho de arquivo (sem alterá-lo)."""
import importlib.util, subprocess, sys, os
GEN = sys.argv[1]; OUTDIR = sys.argv[2]
spec = importlib.util.spec_from_file_location("gerador_portraits", GEN)
g = importlib.util.module_from_spec(spec); spec.loader.exec_module(g)
P, L, C, T, F, E, mirror, both = g.P, g.L, g.C, g.T, g.F, g.E, g.mirror, g.both
OUT = g.OUT

def bouvet():
    c = g.Char("bouvet", "Joachim Bouvet", "#9fb4d9", skin="#e6bd9a", face="soft", iris="#3f3a30")
    grey = "#b9b4ac"
    cass = "#18151f"
    c.std_body(cass)
    # botões da batina e prega central
    c.layers["body"].append(L("M400,740 L400,1100", OUT, 3, 0.6))
    for y in range(790, 1100, 62):
        c.layers["body"].append(C(400, y, 7, "#3a3442", 3))
    # ombros em "capa curta" (cintura da batina)
    c.layers["body"].append(L("M300,700 Q290,900 270,1100 M500,700 Q510,900 530,1100", c.shade(cass, 0.3), 5, 0.7))
    c.rim_body()
    c.std_neck()
    # colarinho romano (tabuinha branca na base do pescoço)
    c.layers["neck"] += [P("M382,648 L418,648 L416,690 Q400,697 384,690 Z", "#f7f4ee", 4),
                         L("M391,655 L391,684 M409,655 L409,684", "#d8d2c6", 2, 0.6)]
    # cruz peitoral
    c.layers["body"] += [L("M350,676 Q400,860 450,676", "#c9c2b0", 4, 0.9),
                         P("M394,776 L406,776 L406,794 L424,794 L424,806 L406,806 L406,836 L394,836 L394,806 L376,806 L376,794 L394,794 Z", "#d8c58a", 3)]
    c.std_head()
    c.eyes("calm"); c.brows("#9a948a", 8); c.nose_mouth("neutral")
    # cabelo grisalho nas laterais + solidéu preto
    c.layers["hair"] += both(P, "M334,396 Q322,436 330,470 L346,450 Q340,424 344,402 Z", grey, 4)
    c.layers["hair"].append(P("M333,352 Q338,276 400,266 Q462,276 467,352 Q400,330 333,352 Z", "#15121a", 5))
    c.layers["hair"].append(L("M352,298 Q400,280 448,298", "#4a4452", 3, 0.8))
    # rugas leves na testa
    c.layers["face"].append(L("M368,372 Q400,364 432,372 M374,384 Q400,378 426,384", c.shade(c.skin, 0.5), 3, 0.5))
    # símbolo: hexagrama do I Ching (linhas inteiras = 1, partidas = 0)
    glow = "#dfe8ff"
    hexa = "101001"
    em = ""
    for k, bit in enumerate(hexa):
        y = 210 + k * 52
        if bit == "1":
            em += f'<rect x="540" y="{y}" width="200" height="26" rx="4" fill="{glow}" stroke="#9fb4d9" stroke-width="5"/>'
        else:
            em += f'<rect x="540" y="{y}" width="82" height="26" rx="4" fill="{glow}" stroke="#9fb4d9" stroke-width="5"/>'
            em += f'<rect x="658" y="{y}" width="82" height="26" rx="4" fill="{glow}" stroke="#9fb4d9" stroke-width="5"/>'
    c.emblem_glow(em + T(640, 560, "I CHING", 40, "#eef3ff"))
    return c

c = bouvet()
os.makedirs(OUTDIR, exist_ok=True)
for kind, data in (("", c.svg()), ("_aura", c.aura_svg())):
    svg = os.path.join(OUTDIR, f"bouvet{kind}.svg")
    open(svg, "w").write(data)
    subprocess.run(["rsvg-convert", "-z", "1.5", "-o", os.path.join(OUTDIR, f"bouvet{kind}.png"), svg], check=True)
print("ok")
