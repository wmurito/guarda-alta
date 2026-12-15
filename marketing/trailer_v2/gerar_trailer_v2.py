#!/usr/bin/env python3
"""Trailer v2 de Guarda Alta (30 s, 1920x1080, 30 fps) com a academia em vista 3/4 e o elenco animado.

Uso: python3 marketing/trailer_v2/gerar_trailer_v2.py [--quadros 3.0,10.0,...]
Lê a arte do próprio jogo (assets/, data/arte.json). Requer Pillow, numpy, opencv-python e ffmpeg.
Roteiro e tempos em ROTEIRO.md.
"""
import json, math, os, random, subprocess, sys, wave
import numpy as np, cv2
from PIL import Image, ImageDraw, ImageFont

AQUI = os.path.dirname(os.path.abspath(__file__)); RAIZ = os.path.dirname(os.path.dirname(AQUI))
W, H, ESC, FPS, DUR = 640, 360, 3, 30, 30.0
CONT, AM, BR, VD, VM = (33, 28, 49), (246, 196, 83), (250, 244, 232), (120, 220, 120), (214, 64, 69)

def fonte(t):
    return ImageFont.truetype(os.path.join(RAIZ, "marketing/trailer/fontes/press-start-2p-latin-400-normal.woff"), t,
                              layout_engine=ImageFont.Layout.BASIC)

ARTE = json.load(open(os.path.join(RAIZ, "data/arte.json")))
_c = {}
def quadros(pers, anim, flip=False):
    k = (pers, anim, flip)
    if k not in _c:
        a = ARTE[pers]["animacoes"][anim]
        tira = Image.open(os.path.join(RAIZ, "assets/sprites", pers, a["arquivo"])).convert("RGBA")
        fw, fh = a["largura"], a["altura"]
        qs = [tira.crop((i * fw, 0, (i + 1) * fw, fh)) for i in range(a["quadros"])]
        _c[k] = [q.transpose(Image.FLIP_LEFT_RIGHT) for q in qs] if flip else qs
    return _c[k]

def img(rel):
    if rel not in _c:
        _c[rel] = Image.open(os.path.join(RAIZ, rel)).convert("RGBA")
    return _c[rel]

def ator(c, pers, anim, t, x, y, fps, flip=False, fase=0.0, seq=None):
    qs = quadros(pers, anim, flip); n = len(seq) if seq else len(qs)
    i = int(t * fps + fase * n) % n; i = seq[i] if seq else i
    q = qs[i]
    sh = Image.new("RGBA", (W, H)); ImageDraw.Draw(sh).ellipse((x - 13, y - 3, x + 13, y + 3), fill=(10, 6, 18, 110))
    c.alpha_composite(sh); c.alpha_composite(q, (int(x - q.width / 2), int(y - q.height)))
    return i

CIDA_SEQ = [0, 0, 1, 2, 2, 3, 4, 0, 5, 5]
MARCAO_SEQ = [0, 1, 2, 3, 3, 4, 4, 5, 5, 0]
DAVI_PORTAO, DAVI_TATAME = (95, 262), (226, 206)

def academia(t, davi="auto", t_entrada=0.0):
    """Mundo 640x360 da academia com o elenco. davi: auto (entra andando e faz sombra), sombra, corda."""
    c = img("assets/cenarios/academia_34/fundo.png").copy()
    ator(c, "bia", "sparring", t, 532, 186, 7)
    ator(c, "tuta", "sparring", t, 584, 184, 7, flip=True, fase=0.33)
    c.alpha_composite(img("assets/cenarios/academia_34/frente_ringue.png"))
    fila = []
    td = t - t_entrada
    if davi == "auto" and td < 2.6:
        k = max(0.0, td) / 2.6; x = DAVI_PORTAO[0] + (DAVI_TATAME[0] - DAVI_PORTAO[0]) * k
        y = DAVI_PORTAO[1] + (DAVI_TATAME[1] - DAVI_PORTAO[1]) * k
        fila.append((y, lambda: ator(c, "davi", "andar_luvas", t, x, y, 10)))
    elif davi == "corda":
        fila.append((DAVI_TATAME[1], lambda: ator(c, "davi", "corda", t, *DAVI_TATAME, 9)))
    else:
        fila.append((DAVI_TATAME[1], lambda: ator(c, "davi", "sombra", t, *DAVI_TATAME, 7)))
    fila.append((212, lambda: ator(c, "dona_cida", "instrucoes", t, 292, 212, 4, flip=True, seq=CIDA_SEQ)))
    fila.append((250, lambda: ator(c, "marcao", "pneu", t, 388, 250, 6, fase=0.3, seq=MARCAO_SEQ)))
    fila.append((292, lambda: ator(c, "figurante", "corda", t, 520, 292, 9, fase=0.5)))
    for _, f in sorted(fila, key=lambda a: a[0]):
        f()
    return c

YY, XX = np.mgrid[0:H, 0:W]
VIN = np.clip((np.sqrt(((XX - 320) / 320) ** 2 + ((YY - 180) / 180) ** 2) - 0.6) / 0.6, 0, 1)
def clima(c, t, escuro=0.4):
    a = np.array(c).astype(np.float32); luz = np.zeros((H, W, 3), np.float32)
    for lx, ly, ph in ((205, 40, 0), (425, 40, 1.7)):
        d = np.sqrt((XX - lx) ** 2 + ((YY - ly) * 0.7) ** 2)
        luz += np.clip(1 - d / 120, 0, 1)[..., None] ** 2 * np.array([55, 38, 14], np.float32) * (1 + 0.05 * math.sin(t * 7 + ph))
    a[..., :3] = np.clip(a[..., :3] + luz, 0, 255) * (1 - escuro * VIN)[..., None]
    c = Image.fromarray(a.astype(np.uint8)); d = ImageDraw.Draw(c); r = random.Random(5)
    for _ in range(60):
        x, y, v, ph = r.uniform(40, 620), r.uniform(30, 300), r.uniform(3, 9), r.uniform(0, 6)
        d.point((x + 3 * math.sin(t * 0.8 + ph), (y - v * t) % 280 + 30), fill=(255, 230, 170, 150))
    return c

def tinta(c, cor, alfa):
    c.alpha_composite(Image.new("RGBA", c.size, cor + (int(alfa),)))

def texto(d, xy, s, tam, cor=BR, borda=2, ancora="la", sombra=None):
    f = fonte(tam)
    if sombra:
        d.text((xy[0] + 3, xy[1] + 3), s, font=f, fill=sombra, anchor=ancora, stroke_width=borda, stroke_fill=sombra)
    d.text(xy, s, font=f, fill=cor, anchor=ancora, stroke_width=borda, stroke_fill=CONT)

def letreiro(ui, s, y, tam, t, cor=AM, entra=0.12):
    if t < 0: return
    k = 1.0 if t >= entra else 1.0 + 0.6 * (1 - t / entra)
    cam = Image.new("RGBA", (W, 120)); d = ImageDraw.Draw(cam); d.fontmode = "1"
    texto(d, (W // 2, 60), s, tam, cor, 3, "mm", VM)
    if k != 1.0: cam = cam.resize((int(W * k), int(120 * k)), Image.NEAREST)
    ui.alpha_composite(cam, (int(W / 2 - cam.width / 2), int(y - cam.height / 2)))

def balao(d, x, y, s):
    w = 8 * len(s) + 12
    d.rounded_rectangle((x, y, x + w, y + 18), radius=4, fill=BR + (255,), outline=CONT + (255,))
    d.polygon([(x + 10, y + 18), (x + 18, y + 18), (x + 8, y + 25)], fill=BR + (255,))
    d.line([(x + 10, y + 18), (x + 8, y + 25), (x + 18, y + 18)], fill=CONT + (255,))
    d.text((x + 6, y + 6), s, font=fonte(8), fill=CONT)

def faixa(ui, nome, papel, t):
    larg = max(16 * len(nome), 8 * len(papel)) + 50
    x = int(-larg + min(1, t / 0.15) * larg); d = ImageDraw.Draw(ui); d.fontmode = "1"
    d.polygon([(x, 274), (x + larg + 10, 274), (x + larg - 10, 322), (x, 322)], fill=VM + (255,))
    d.polygon([(x, 268), (x + larg, 268), (x + larg - 20, 314), (x, 314)], fill=(24, 20, 38, 255))
    texto(d, (x + 20, 276), nome, 16, AM, 0); d.text((x + 20, 298), papel, font=fonte(8), fill=BR)

def linhas(c, t, cor):
    r = random.Random(int(t * 15)); d = ImageDraw.Draw(c)
    for _ in range(46):
        a = r.uniform(0, 2 * math.pi); r0 = r.uniform(140, 220)
        d.line([(320 + math.cos(a) * r0, 180 + math.sin(a) * r0), (320 + math.cos(a) * 500, 180 + math.sin(a) * 500)],
               fill=cor + (255,), width=r.choice([1, 2, 3]))

# ---------------------------------------------------------------- blocos
def b_relogio(t):
    c = Image.new("RGBA", (W, H), (8, 6, 14, 255)); ui = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(ui); d.fontmode = "1"
    if int(t * 4) % 2 == 0 or t > 1.6:
        texto(d, (W // 2, H // 2 - 8), "04:00", 48, VM, 3, "mm")
    if t > 1.2:
        d.text((W // 2, H // 2 + 46), "Davi acorda antes do sol.", font=fonte(8), fill=(150, 140, 170), anchor="mm")
    return c, ui, (1, W / 2, H / 2, 0)

MARC = {"padaria": (111, 249), "academia": (103, 96), "casa": (421, 276), "praca": (322, 180), "quadra": (505, 107)}
def b_mapa(t):
    c = img("assets/mapa/vila_estrela.png").copy(); ui = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(ui); d.fontmode = "1"
    for i, (nome, rot) in enumerate((("padaria", "Padaria"), ("casa", "Casa"), ("praca", "Praça"), ("academia", "Academia"), ("quadra", "Quadra"))):
        tt = t - 0.5 - i * 0.45
        if tt > 0:
            x, y = MARC[nome]; r = 5 + (3 if tt < 0.15 else 0)
            d.ellipse((x - r, y - r, x + r, y + r), fill=AM + (255,), outline=CONT + (255,), width=2)
            d.text((x + 9, y - 4), rot, font=fonte(8), fill=BR, stroke_width=1, stroke_fill=CONT)
    letreiro(ui, "VILA ESTRELA", 44, 32, t - 0.2)
    if t > 1.3:
        d.text((W // 2, 330), "Um bairro. Uma padaria. Um sonho.", font=fonte(8), fill=BR, anchor="mm", stroke_width=1, stroke_fill=CONT)
    k = max(0, t - 3.4) / 0.6
    z = 1.0 + 0.08 * t / 3.4 + 2.5 * k ** 2
    cx = 320 + (MARC["academia"][0] - 320) * min(1, k * 1.4); cy = 180 + (MARC["academia"][1] - 180) * min(1, k * 1.4)
    if t > 3.4: ui = Image.new("RGBA", (W, H))
    if t > 3.9: tinta(c, BR, 255 * (t - 3.9) / 0.1)
    return c, ui, (z, cx, cy, 0)

def b_academia(t):
    c = clima(academia(t, "auto", 0.0), t); ui = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(ui); d.fontmode = "1"
    if t < 0.08: tinta(c, BR, 255 * (1 - t / 0.08))
    if CIDA_SEQ[int(t * 4) % 10] in (2, 3): balao(d, 262, 124, "Guarda alta!")
    if int(t * 7 + 2) % 6 in (2, 3): balao(d, 546, 98, "Ai!")
    if t > 2.8:
        texto(d, (20, 300), "ACADEMIA ESTRELA", 16, AM, 2)
        d.text((20, 324), "Uma garagem. Uma treinadora. Nenhum aplauso.", font=fonte(8), fill=BR, stroke_width=1, stroke_fill=CONT)
    return c, ui, (1.0 + 0.1 * t / 6, 300, 200, 0)

CORTES = [  # (nome, papel, centro da câmera, zoom, davi, balão)
    ("Dona Cida", "A treinadora que ninguém aplaudiu", (292, 180), 2.2, "sombra", ((262, 124), "Guarda alta!")),
    ("Bia", "Língua afiada. Jab, mais ainda", (540, 160), 2.4, "sombra", None),
    ("Tuta", "O primeiro a cair. E a levantar", (580, 158), 2.4, "sombra", ((546, 98), "Tô bem! Tô bem!")),
    ("Marcão", "Mecânico de dia, pesado de madrugada", (388, 205), 2.2, "sombra", ((360, 150), "Mais um!")),
    ("Davi", "Padeiro às 4h. Boxe às 18h", (226, 170), 2.4, "corda", None),
    ("Davi", "Ainda não sabe bater. Mas não cai", (226, 170), 2.6, "sombra", None),
]
def b_montagem(t):
    i = min(len(CORTES) - 1, int(t / (7.0 / len(CORTES)))); tt = t - i * 7.0 / len(CORTES)
    nome, papel, (cx, cy), z, davi, fala = CORTES[i]
    c = clima(academia(t + 3, davi, -10), t, 0.55); ui = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(ui); d.fontmode = "1"
    faixa(ui, nome, papel, tt)
    if fala and tt > 0.25:
        (bx, by), s = fala; zx = (bx - cx) * z + 320; zy = (by - cy) * z + 180
        balao(d, int(min(max(zx, 8), 600 - 8 * len(s))), int(max(zy, 30)), s)
    return c, ui, (z + 0.12 * tt, cx, cy, 3 if tt < 0.08 else 0)

def b_drama(t):
    if t < 2.0:
        c = clima(academia(t + 9, "sombra", -10), t, 0.7); tinta(c, (70, 0, 12), 150)
        ui = Image.new("RGBA", (W, H)); letreiro(ui, "25 dias.", 70, 40, t - 0.2, BR)
        if t > 1.0: letreiro(ui, "Primeira luta.", 300, 24, t - 1.0)
        return c, ui, (1.6 + 0.2 * t, 240, 175, 0)
    tt = t - 2.0
    c = Image.new("RGBA", (W, H), (190, 40, 50, 255)); linhas(c, t, (250, 210, 120))
    q = quadros("davi", "sombra")[int(t * 7) % 6]; q = q.resize((q.width * 4, q.height * 4), Image.NEAREST)
    c.alpha_composite(q, (int(320 - q.width / 2), int(400 - q.height)))
    if tt < 0.06: c = Image.new("RGBA", (W, H), BR + (255,))
    ui = Image.new("RGBA", (W, H)); letreiro(ui, "Guarda alta.", 70, 40, tt - 0.1)
    return c, ui, (1, W / 2, H / 2, max(0, 6 * (1 - tt / 0.5)))

def b_logo(t):
    c = academia(t + 20, "sombra", -10); tinta(c, (12, 8, 22), 175); c = clima(c, t, 0.6)
    ui = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(ui); d.fontmode = "1"
    if t >= 0.5: letreiro(ui, "GUARDA ALTA", 150, 40, t - 0.5)
    if t > 1.3: d.text((W // 2, 214), "Bate. Levanta. Cresce.", font=fonte(16), fill=BR, anchor="mm")
    if t > 2.1: d.text((W // 2, 300), "EM BREVE", font=fonte(16), fill=AM, anchor="mm")
    if t < 0.06 or 0.5 <= t < 0.56: tinta(c, BR, 255)
    return c, ui, (1.0 + 0.03 * t, W / 2, H / 2, 4 if 0.5 <= t < 0.75 else 0)

ROTEIRO = [(0.0, 2.5, b_relogio), (2.5, 6.5, b_mapa), (6.5, 13.0, b_academia), (13.0, 20.0, b_montagem),
           (20.0, 24.5, b_drama), (24.5, 30.0, b_logo)]

def montar(t):
    for a, b, f in ROTEIRO:
        if a <= t < b:
            c, ui, (z, cx, cy, tr) = f(t - a); break
    vw, vh = W / z, H / z
    x0 = min(max(cx - vw / 2, 0), W - vw); y0 = min(max(cy - vh / 2, 0), H - vh)
    if tr:
        r = random.Random(int(t * 60)); x0 += r.uniform(-tr, tr) / z; y0 += r.uniform(-tr, tr) / z
    M = np.float32([[z * ESC, 0, -x0 * z * ESC], [0, z * ESC, -y0 * z * ESC]])
    out = cv2.warpAffine(np.asarray(c.convert("RGB")), M, (W * ESC, H * ESC), flags=cv2.INTER_NEAREST, borderMode=cv2.BORDER_REPLICATE)
    u = cv2.resize(np.asarray(ui), (W * ESC, H * ESC), interpolation=cv2.INTER_NEAREST)
    al = u[..., 3:4].astype(np.uint16)
    return ((out.astype(np.uint16) * (255 - al) + u[..., :3].astype(np.uint16) * al) // 255).astype(np.uint8)

# ---------------------------------------------------------------- trilha (chiptune sintetizado)
SR = 44100
def trilha(caminho):
    n = int(SR * DUR); s = np.zeros(n); rng = np.random.default_rng(7)
    def add(t0, o):
        i = int(t0 * SR); j = min(n, i + len(o))
        if 0 <= i < n: s[i:j] += o[: j - i]
    def env(d, at=0.005, q=None):
        k = np.arange(int(d * SR)) / SR; return k, np.minimum(1, k / at) * (np.exp(-k / q) if q else 1)
    def quad(f, d, v, q=0.15, duty=0.5):
        k, e = env(d, q=q); return v * e * np.where((k * f) % 1 < duty, 1, -1)
    def tri(f, d, v, q=0.3):
        k, e = env(d, q=q); return v * e * (2 * np.abs(2 * ((k * f) % 1) - 1) - 1)
    def bumbo(v=0.9):
        k, e = env(0.35, 0.001, 0.09); f = 50 + 120 * np.exp(-k * 30); return v * e * np.sin(2 * np.pi * np.cumsum(f) / SR)
    def ruido(d, v, q):
        k, e = env(d, 0.001, q); return v * e * rng.uniform(-1, 1, len(k))
    def caixa(v=0.5): return ruido(0.2, v, 0.05) + tri(190, 0.2, v * 0.5, 0.04)
    def chimbal(v=0.1): return ruido(0.05, v, 0.012)
    def nota(m): return 440 * 2 ** ((m - 69) / 12)
    def vupt(t0, v=0.12):
        k = np.arange(int(0.18 * SR)) / SR; f = 300 + 2500 * k / 0.18; add(t0 - 0.12, v * np.sin(2 * np.pi * np.cumsum(f) / SR) * (k / 0.18))
    for k in range(6): add(0.25 + k * 0.32 + (0.3 if k >= 3 else 0), quad(1760, 0.12, 0.18, 1.0))
    b = 0.5; ac = [(45, [57, 60, 64]), (41, [53, 57, 60]), (43, [55, 59, 62]), (40, [52, 55, 59])]
    t0, p = 2.5, 0
    while t0 < 20.0 - 1e-6:  # mapa: suave; academia: batida leve; montagem: cheia
        raiz, a = ac[(p // 8) % 4]; cheio = t0 >= 13.0; meio = t0 >= 6.5
        if p % 2 == 0: add(t0, bumbo(0.8 if cheio else 0.45 if meio else 0.25))
        if meio and p % 4 == 2: add(t0, caixa(0.45 if cheio else 0.25))
        add(t0, chimbal(0.09 if meio else 0.04))
        add(t0, quad(nota(raiz - 12 + (12 if p % 2 else 0)), b / 2, 0.14 if meio else 0.08, 0.12, 0.5))
        for q in range(4 if cheio else 2):
            add(t0 + q * b / (4 if cheio else 2), quad(nota(a[(p * 4 + q) % 3] + 24), b / 4, 0.04, 0.05, 0.25))
        t0 += b / 2; p += 1
    vupt(6.5, 0.2)
    for cte in np.arange(13.0, 20.0, 7.0 / 6): vupt(cte)
    for h in np.arange(20.2, 22.0, 0.55): add(h, bumbo(0.6)); add(h + 0.16, bumbo(0.4))
    add(20.0, tri(nota(36), 1.2, 0.5, 0.6)); k = np.arange(int(1.6 * SR)) / SR
    add(20.4, 0.25 * (k / 1.6) ** 2 * rng.uniform(-1, 1, len(k)))
    add(22.0, bumbo(1.0)); add(22.0, ruido(0.6, 0.55, 0.12)); add(22.0, tri(nota(33), 0.8, 0.4, 0.4))
    t0 = 22.0
    while t0 < 24.5 - 1e-6:
        add(t0, bumbo(0.9)); add(t0 + 0.25, caixa(0.5)); add(t0, chimbal(0.1)); add(t0 + 0.125, chimbal(0.06)); t0 += 0.5
    add(25.0, bumbo(1.0)); add(25.0, ruido(1.4, 0.35, 0.4))
    for m in (45, 57, 60, 64, 69):
        add(25.0, tri(nota(m), 4.5, 0.11, 1.4)); add(25.0, quad(nota(m + 12), 4.5, 0.02, 1.2, 0.25))
    s = np.tanh(s * 1.2) * 0.85; s[-int(0.5 * SR):] *= np.linspace(1, 0, int(0.5 * SR))
    with wave.open(caminho, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((s * 32767).astype(np.int16).tobytes())

def main():
    saida = os.path.join(AQUI, "saida"); os.makedirs(saida, exist_ok=True)
    if len(sys.argv) > 2 and sys.argv[1] == "--quadros":
        for x in sys.argv[2].split(","):
            cv2.imwrite(os.path.join(saida, f"quadro_{x}.jpg"), cv2.cvtColor(montar(float(x)), cv2.COLOR_RGB2BGR))
        return
    wav = os.path.join(saida, "trilha.wav"); trilha(wav)
    tmp = os.path.join(saida, "video_tmp.mp4")
    p = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W*ESC}x{H*ESC}",
                          "-r", str(FPS), "-i", "-", "-c:v", "libx264", "-crf", "22", "-preset", "veryfast", "-tune", "animation",
                          "-pix_fmt", "yuv420p", tmp], stdin=subprocess.PIPE)
    for f in range(int(DUR * FPS)):
        p.stdin.write(montar(f / FPS).tobytes())
    p.stdin.close()
    if p.wait() != 0: sys.exit("ffmpeg falhou")
    final = os.path.join(saida, "guarda_alta_trailer_v2.mp4")
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", tmp, "-i", wav, "-map", "0:v", "-map", "1:a", "-c:v", "copy",
                    "-c:a", "aac", "-b:a", "192k", "-shortest", "-movflags", "+faststart", final + ".tmp.mp4"], check=True)
    os.replace(final + ".tmp.mp4", final); os.remove(tmp); print("pronto:", final)

if __name__ == "__main__":
    main()
