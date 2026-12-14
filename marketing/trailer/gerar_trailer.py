#!/usr/bin/env python3
"""Gera o mini trailer de Guarda Alta (30 s, 1920x1080, 30 fps) a partir dos sprites e cenários.

Uso:  python3 marketing/trailer/gerar_trailer.py [--quadros 2.6,14.0,...]
Requer: Pillow, numpy, opencv-python e ffmpeg no PATH.
Tudo é desenhado em 640x360 (a resolução do jogo) e ampliado 3x sem suavização.
O roteiro e os tempos estão em ROTEIRO.md.
"""
import math, os, random, subprocess, sys, wave
import numpy as np
import cv2
from PIL import Image, ImageDraw, ImageFont

AQUI = os.path.dirname(os.path.abspath(__file__))
W, H, ESC, FPS, DUR = 640, 360, 3, 30, 30.0
CHAO = 300
CONTORNO = (33, 28, 49)
AMARELO = (246, 196, 83)
VERMELHO = (214, 64, 69)
BRANCO = (250, 244, 232)

# largura, altura do quadro e para que lado o desenho original olha
SPRITES = {
    "davi": (120, 96, "dir"), "vo_zilda": (64, 80, "esq"), "dona_cida": (96, 88, "esq"),
    "jaguar": (130, 100, "esq"), "bia": (120, 96, "esq"), "marcao": (140, 104, "dir"),
    "tuta": (120, 96, "dir"), "livia": (96, 88, "esq"), "caio": (120, 96, "dir"),
}

def fonte(tam):  # Press Start 2P: nítida em múltiplos de 8 px
    return ImageFont.truetype(os.path.join(AQUI, "fontes", "press-start-2p-latin-400-normal.woff"), tam,
                              layout_engine=ImageFont.Layout.BASIC)  # sem ligaduras ("fi" quebra)

_cache = {}
def cenario(nome):
    if nome not in _cache:
        _cache[nome] = Image.open(os.path.join(AQUI, "cenarios", nome + ".png")).convert("RGBA")
    return _cache[nome]

def quadro(nome, t, olhar="dir", fps=4):
    chave = (nome, olhar)
    if chave not in _cache:
        fw, fh, lado = SPRITES[nome]
        tira = Image.open(os.path.join(AQUI, "sprites", nome + ".png")).convert("RGBA")
        qs = [tira.crop((i * fw, 0, (i + 1) * fw, fh)) for i in range(tira.width // fw)]
        if lado != olhar:
            qs = [q.transpose(Image.FLIP_LEFT_RIGHT) for q in qs]
        _cache[chave] = qs
    qs = _cache[chave]
    return qs[int(t * fps) % len(qs)]

def por(tela, nome, t, x, olhar="dir", esc=2, chao=CHAO, cor=None):
    q = quadro(nome, t, olhar)
    q = q.resize((q.width * esc, q.height * esc), Image.NEAREST)
    if cor is not None:  # silhueta
        a = q.split()[3]
        q = Image.new("RGBA", q.size, cor + (255,)); q.putalpha(a)
    tela.alpha_composite(q, (int(x - q.width / 2), int(chao - q.height)))

def tinta(tela, cor, alfa):
    tela.alpha_composite(Image.new("RGBA", tela.size, cor + (int(alfa),)))

def texto(d, xy, s, f, cor=BRANCO, borda=2, ancora="la", sombra=None):
    if sombra:
        d.text((xy[0] + sombra[0], xy[1] + sombra[1]), s, font=f, fill=sombra[2], anchor=ancora,
               stroke_width=borda, stroke_fill=sombra[2])
    d.text(xy, s, font=f, fill=cor, anchor=ancora, stroke_width=borda, stroke_fill=CONTORNO)

def caixa_fala(ui, quem, fala, t, vel=38):
    d = ImageDraw.Draw(ui); d.fontmode = "1"
    d.rectangle((20, 282, 620, 346), fill=(24, 20, 38, 235), outline=AMARELO, width=2)
    d.rectangle((28, 272, 28 + 8 * len(quem) + 20, 290), fill=AMARELO, outline=CONTORNO, width=2)
    d.text((38, 278), quem, font=fonte(8), fill=CONTORNO)
    n = max(0, int(t * vel))
    d.text((36, 306), fala[:n], font=fonte(8), fill=BRANCO)

def letreiro(ui, s, y, tam, t, cor=AMARELO, entra=0.12):
    """Texto grande que entra com um 'carimbo' (encolhe até o tamanho final)."""
    k = 1.0 if t >= entra else 1.0 + 0.6 * (1 - t / entra)
    camada = Image.new("RGBA", (W, 120), (0, 0, 0, 0))
    d = ImageDraw.Draw(camada); d.fontmode = "1"
    texto(d, (W // 2, 60), s, fonte(tam), cor, borda=3, ancora="mm", sombra=(3, 3, VERMELHO))
    if k != 1.0:
        camada = camada.resize((int(W * k), int(120 * k)), Image.NEAREST)
    ui.alpha_composite(camada, (int(W / 2 - camada.width / 2), int(y - camada.height / 2)))

def faixa_nome(ui, nome, papel, t):
    larg = max(16 * len(nome), 8 * len(papel)) + 50
    x = int(-larg + min(1, t / 0.15) * larg)
    d = ImageDraw.Draw(ui); d.fontmode = "1"
    d.polygon([(x, 238), (x + larg + 10, 238), (x + larg - 10, 286), (x, 286)], fill=VERMELHO + (255,))
    d.polygon([(x, 232), (x + larg, 232), (x + larg - 20, 278), (x, 278)], fill=(24, 20, 38, 255))
    texto(d, (x + 20, 240), nome, fonte(16), AMARELO, borda=0)
    d.text((x + 20, 262), papel, font=fonte(8), fill=BRANCO)

def linhas_velocidade(tela, t, cx=W / 2, cy=H / 2, n=46, cor=BRANCO):
    rnd = random.Random(int(t * 15))
    d = ImageDraw.Draw(tela)
    for _ in range(n):
        a = rnd.uniform(0, 2 * math.pi); r0 = rnd.uniform(150, 230)
        p0 = (cx + math.cos(a) * r0, cy + math.sin(a) * r0)
        p1 = (cx + math.cos(a) * 500, cy + math.sin(a) * 500)
        d.line([p0, p1], fill=cor + (255,), width=rnd.choice([1, 2, 3]))

def vinheta(tela, forca=170):
    if "vinheta" not in _cache:
        yy, xx = np.mgrid[0:H, 0:W]
        r = np.sqrt(((xx - W / 2) / (W / 2)) ** 2 + ((yy - H / 2) / (H / 2)) ** 2)
        _cache["vinheta"] = np.clip((r - 0.55) / 0.6, 0, 1)
    a = (_cache["vinheta"] * forca).astype(np.uint8)
    v = np.zeros((H, W, 4), np.uint8); v[..., 3] = a
    tela.alpha_composite(Image.fromarray(v, "RGBA"))

# ---------------------------------------------------------------- cenas
# cada cena devolve (tela 640x360, ui 640x360, camera) ; camera = (zoom, cx, cy, tremor)

def cena_relogio(t):
    tela = Image.new("RGBA", (W, H), (8, 6, 14, 255)); ui = Image.new("RGBA", (W, H))
    d = ImageDraw.Draw(ui); d.fontmode = "1"
    if int(t * 4) % 2 == 0 or t > 1.6:
        texto(d, (W // 2, H // 2 - 8), "04:00", fonte(48), VERMELHO, borda=3, ancora="mm")
    if t > 1.2:
        d.text((W // 2, H // 2 + 46), "Vila Estrela, Pedra Alta", font=fonte(8), fill=(150, 140, 170), anchor="mm")
    return tela, ui, (1, W / 2, H / 2, 0)

def cena_padaria(t):
    tela = cenario("padaria").copy(); ui = Image.new("RGBA", (W, H))
    por(tela, "davi", t, 250, "dir"); por(tela, "vo_zilda", t, 410, "esq")
    caixa_fala(ui, "Vó Zilda", "Esse pão aqui tem quarenta anos de bairro, Davi.", t - 0.4)
    z = 1.0 + 0.10 * (t / 4.5)
    return tela, ui, (z, 330, 210, 0)

def cena_rua(t):
    base = cenario("rua"); ox = int(640 * (t / 2.5))
    tela = base.crop((ox, 0, ox + W, H)).copy(); ui = Image.new("RGBA", (W, H))
    por(tela, "davi", t, 200 + 40 * t, "dir", chao=332)
    letreiro(ui, "De dia, padeiro.", 70, 32, t - 0.2)
    return tela, ui, (1, W / 2, H / 2, 0)

def cena_desafio(t):
    tela = cenario("quadra").copy(); ui = Image.new("RGBA", (W, H))
    por(tela, "davi", t, 210, "dir"); por(tela, "jaguar", t, 440, "esq")
    tinta(tela, (20, 8, 30), 60)
    caixa_fala(ui, "Jaguar", "Até o menino do pão tem mais coragem que vocês.", t - 0.6)
    z = 1.0 + 0.35 * min(1, t / 3.6) ** 2
    return tela, ui, (z, 320 + 90 * min(1, t / 3.6), 200, 0)

def cena_impacto(t):
    if t < 0.07:
        return Image.new("RGBA", (W, H), BRANCO + (255,)), Image.new("RGBA", (W, H)), (1, W / 2, H / 2, 0)
    tela = Image.new("RGBA", (W, H), (190, 40, 50, 255)) if t < 1.3 else cenario("quadra").copy()
    if t < 1.3:
        linhas_velocidade(tela, t, cor=(250, 210, 120))
        por(tela, "davi", t, W / 2, "dir", esc=4, chao=430)
        cam = (1.0, W / 2, H / 2, max(0, 6 * (1 - t / 0.6)))
    else:
        por(tela, "davi", t, 230, "dir"); por(tela, "jaguar", t, 450, "esq")
        por(tela, "livia", t, 70, "dir", esc=3, chao=400, cor=(10, 8, 16))  # Lívia em primeiro plano
        cam = (1.0, W / 2, H / 2, 0)
    ui = Image.new("RGBA", (W, H))
    letreiro(ui, "Não caiu.", 70, 40, t - 0.15)
    if 1.3 <= t < 1.42:
        tinta(tela, BRANCO, 230)  # flash da câmera da Lívia
    return tela, ui, cam

MONTAGEM = [
    ("academia", "dona_cida", "esq", 430, "Dona Cida", "A treinadora que ninguém aplaudiu", "\"Guarda alta.\""),
    ("hub_padaria", "marcao", "esq", 450, "Marcão", "Mecânico de dia, pesado de madrugada", "212 degraus. 5h."),
    ("academia", "bia", "esq", 430, "Bia", "Língua afiada. Jab, mais ainda", "\"Garoto do pão.\""),
    ("oficina", "tuta", "dir", 300, "Tuta", "O primeiro a cair. E a levantar", "\"Relaxa, parceiro!\""),
    ("hub_noite", "livia", "esq", 420, "Lívia", "Fotografa o que o bairro esquece", "\"Não parece medo.\""),
    ("quarto", "davi", "dir", 330, "Davi", "Entregador. Padeiro. Lutador?", "25 dias."),
    ("quadra", "caio", "dir", 320, "???", "Caio \"Relâmpago\". Invicto.", ""),
]

def cena_montagem(t):
    i = min(len(MONTAGEM) - 1, int(t / 1.0)); tt = t - i
    fundo, quem, olhar, x, nome, papel, frase = MONTAGEM[i]
    tela = cenario(fundo).copy(); ui = Image.new("RGBA", (W, H))
    if quem == "caio":
        tinta(tela, (6, 4, 12), 170)
        por(tela, "caio", t, x, olhar, cor=(5, 4, 10))
        d = ImageDraw.Draw(tela)
        if int(tt * 10) % 3 == 0:  # relâmpago
            d.line([(x + 30, 60), (x + 10, 140), (x + 36, 150), (x + 4, 250)], fill=BRANCO + (255,), width=3)
    else:
        if quem == "dona_cida":
            por(tela, "davi", t, 230, "dir")
        if quem == "marcao":
            por(tela, "davi", t, 330, "dir")
        por(tela, quem, t, x, olhar)
    if fundo == "quarto":
        tinta(tela, (20, 14, 50), 90)
    faixa_nome(ui, nome, papel, tt)
    if frase:
        d = ImageDraw.Draw(ui); d.fontmode = "1"
        texto(d, (W - 24, 40), frase, fonte(16), BRANCO, borda=2, ancora="ra")
    z = 1.04 + 0.06 * tt
    return tela, ui, (z, W / 2, H / 2, 3 if tt < 0.1 else 0)

def cena_contagem(t):
    tela = cenario("quadra").copy()
    if t < 2.0:
        q = quadro("davi", 0, "dir").rotate(90, expand=True)
        q = q.resize((q.width * 2, q.height * 2), Image.NEAREST)
        tela.alpha_composite(q, (W // 2 - q.width // 2, CHAO - q.height + 30))
        tinta(tela, (60, 0, 10), 150); vinheta(tela, 230)
        cam = (1.25 + 0.05 * t, W / 2, 240, 0)
    else:
        linhas_velocidade(tela, t, cor=AMARELO)
        por(tela, "davi", t, W / 2, "dir", esc=3, chao=360)
        cam = (1.0, W / 2, H / 2, max(0, 5 * (1 - (t - 2) / 0.4)))
    ui = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(ui); d.fontmode = "1"
    if t < 1.0:
        texto(d, (W // 2, 120), "8", fonte(64), BRANCO, borda=4, ancora="mm")
    elif t < 2.0:
        texto(d, (W // 2, 120), "9", fonte(64), BRANCO, borda=4, ancora="mm")
        vozes = ["Levanta, meu filho!", "Levanta, Davi!", "Guarda alta. De pé."]
        for k, v in enumerate(vozes):
            if t - 1.0 > k * 0.25:
                d.text((40 + k * 190, 300 - (k % 2) * 30), v, font=fonte(8), fill=(255, 220, 220))
    else:
        letreiro(ui, "Levanta.", 60, 40, t - 2.0)
    if 2.0 <= t < 2.08:
        tela = Image.new("RGBA", (W, H), BRANCO + (255,))
    return tela, ui, cam

def cena_logo(t):
    tela = cenario("quadra").copy(); tinta(tela, (12, 8, 22), 175); vinheta(tela, 220)
    ui = Image.new("RGBA", (W, H))
    if t >= 0.5:
        letreiro(ui, "GUARDA ALTA", 150, 40, t - 0.5)
    d = ImageDraw.Draw(ui); d.fontmode = "1"
    if t > 1.3:
        d.text((W // 2, 214), "Bate. Levanta. Cresce.", font=fonte(16), fill=BRANCO, anchor="mm")
    if t > 2.1:
        d.text((W // 2, 300), "EM BREVE", font=fonte(16), fill=AMARELO, anchor="mm")
    if t < 0.06 or 0.5 <= t < 0.56:
        tinta(tela, BRANCO, 255)
    return tela, ui, (1.0 + 0.03 * t, W / 2, H / 2, 4 if 0.5 <= t < 0.75 else 0)

ROTEIRO = [  # (início, fim, cena)
    (0.0, 2.5, cena_relogio), (2.5, 7.0, cena_padaria), (7.0, 9.5, cena_rua),
    (9.5, 13.5, cena_desafio), (13.5, 16.0, cena_impacto), (16.0, 23.0, cena_montagem),
    (23.0, 26.5, cena_contagem), (26.5, 30.0, cena_logo),
]

def montar(t):
    for a, b, f in ROTEIRO:
        if a <= t < b:
            tela, ui, (z, cx, cy, tr) = f(t - a); break
    vw, vh = W / z, H / z
    x0 = min(max(cx - vw / 2, 0), W - vw); y0 = min(max(cy - vh / 2, 0), H - vh)
    if tr:
        rnd = random.Random(int(t * 60)); x0 += rnd.uniform(-tr, tr); y0 += rnd.uniform(-tr, tr)
    arr = np.asarray(tela.convert("RGB"))
    M = np.float32([[z * ESC, 0, -x0 * z * ESC], [0, z * ESC, -y0 * z * ESC]])
    img = cv2.warpAffine(arr, M, (W * ESC, H * ESC), flags=cv2.INTER_NEAREST, borderMode=cv2.BORDER_REPLICATE)
    u = np.asarray(ui)
    u = cv2.resize(u, (W * ESC, H * ESC), interpolation=cv2.INTER_NEAREST)
    a = u[..., 3:4].astype(np.uint16)
    img = ((img.astype(np.uint16) * (255 - a) + u[..., :3].astype(np.uint16) * a) // 255).astype(np.uint8)
    for a_, b_, _ in ROTEIRO:  # mergulho rápido no preto nas viradas de bloco
        if a_ > 0 and 0 <= a_ - t < 1 / FPS:
            img = (img * 0.35).astype(np.uint8)
    return img

# ---------------------------------------------------------------- som (chiptune sintetizado)
SR = 44100
def som():
    n = int(SR * DUR); s = np.zeros(n)
    tt = np.arange(n) / SR
    def add(t0, onda):
        i = int(t0 * SR); j = min(n, i + len(onda))
        if i < n: s[i:j] += onda[: j - i]
    def env(dur, ataque=0.005, queda=None):
        k = np.arange(int(dur * SR)) / SR
        e = np.minimum(1, k / ataque) * (np.exp(-k / queda) if queda else 1)
        return k, e
    def quadrada(f, dur, vol, queda=0.15, duty=0.5):
        k, e = env(dur, queda=queda); return vol * e * np.where((k * f) % 1 < duty, 1, -1)
    def tri(f, dur, vol, queda=0.3):
        k, e = env(dur, queda=queda); return vol * e * (2 * np.abs(2 * ((k * f) % 1) - 1) - 1)
    def bumbo(vol=0.9):
        k, e = env(0.35, 0.001, 0.09); f = 50 + 120 * np.exp(-k * 30)
        return vol * e * np.sin(2 * np.pi * np.cumsum(f) / SR)
    rng = np.random.default_rng(7)
    def ruido(dur, vol, queda):
        k, e = env(dur, 0.001, queda); return vol * e * rng.uniform(-1, 1, len(k))
    def caixa(vol=0.5): return ruido(0.2, vol, 0.05) + tri(190, 0.2, vol * 0.5, 0.04)
    def chimbal(vol=0.12): return ruido(0.05, vol, 0.012)
    def nota(m): return 440 * 2 ** ((m - 69) / 12)

    for k in range(6):  # despertador
        add(0.25 + k * 0.32 + (0.3 if k >= 3 else 0), quadrada(1760, 0.12, 0.18, 1.0))
    bpm = 120; b = 60 / bpm
    acordes = [(45, [57, 60, 64]), (41, [53, 57, 60]), (43, [55, 59, 62]), (40, [52, 55, 59])]  # Am F G Em
    # padaria e rua: baixo suave + arpejo baixinho
    t0 = 2.5
    while t0 < 9.5:
        c = int((t0 - 2.5) / (4 * b)) % 4; raiz, ac = acordes[c]
        add(t0, tri(nota(raiz), b * 0.95, 0.30, 0.25))
        for q in range(2):
            add(t0 + q * b / 2, quadrada(nota(ac[(int(t0 / b * 2) + q) % 3] + 12), b / 2, 0.035, 0.08, 0.25))
        if (t0 - 2.5) % (2 * b) < 1e-6: add(t0, bumbo(0.35))
        add(t0 + b / 2, chimbal(0.05)); t0 += b
    # digitação das falas
    for ini, txt in ((2.9, 48), (10.1, 48)):
        for k in range(txt):
            if k % 2 == 0: add(ini + k / 38, quadrada(900 + 60 * (k % 3), 0.02, 0.05, 0.01))
    # tensão no desafio: zumbido grave, batida de coração, subida de ruído
    i0, i1 = int(9.5 * SR), int(13.5 * SR); k = tt[i0:i1] - 9.5
    s[i0:i1] += 0.10 * np.sin(2 * np.pi * 55 * k) * np.minimum(1, k)
    for h in np.arange(9.7, 13.4, 0.8): add(h, bumbo(0.55)); add(h + 0.18, bumbo(0.35))
    k = np.arange(int(1.6 * SR)) / SR
    add(11.9, 0.25 * (k / 1.6) ** 2 * rng.uniform(-1, 1, len(k)))
    # impacto
    add(13.5, bumbo(1.0)); add(13.5, ruido(0.6, 0.55, 0.12)); add(13.5, tri(nota(33), 0.8, 0.4, 0.4))
    add(14.8, ruido(0.04, 0.5, 0.008)); add(14.86, ruido(0.06, 0.35, 0.02))  # obturador
    # montagem: batida entra em 14.2 e fica cheia de 16.0 a 23.0
    t0 = 16.0 - 4 * b; passo = 0
    while t0 < 23.0 - 1e-6:
        raiz, ac = acordes[(passo // 8) % 4]
        if t0 >= 14.2:
            if passo % 2 == 0: add(t0, bumbo(0.8 if t0 >= 16 else 0.4))
            if passo % 4 == 2 and t0 >= 16: add(t0, caixa(0.45))
            add(t0, chimbal(0.09)); add(t0 + b / 4, chimbal(0.05))
            add(t0, quadrada(nota(raiz - 12 + (12 if passo % 2 else 0)), b / 2, 0.16, 0.12, 0.5))
            if t0 >= 16:
                for q in range(4):
                    add(t0 + q * b / 4, quadrada(nota(ac[(passo * 4 + q) % 3] + 24), b / 4, 0.045, 0.05, 0.25))
        t0 += b / 2; passo += 1
    for c in np.arange(16.0, 23.0, 1.0):  # "vupt" em cada corte
        k = np.arange(int(0.18 * SR)) / SR; f = 300 + 2500 * k / 0.18
        add(c - 0.12, 0.12 * np.sin(2 * np.pi * np.cumsum(f) / SR) * (k / 0.18))
    # contagem: só coração e o tambor da contagem
    add(23.0, tri(nota(36), 0.9, 0.5, 0.5)); add(24.0, tri(nota(35), 0.9, 0.5, 0.5))
    for h in np.arange(23.2, 24.9, 0.55): add(h, bumbo(0.6)); add(h + 0.16, bumbo(0.4))
    add(25.0, bumbo(1.0)); add(25.0, ruido(0.9, 0.5, 0.25))
    for q in range(6): add(25.0 + q * 0.25, quadrada(nota([57, 60, 64, 69, 72, 76][q]), 0.25, 0.07, 0.15))
    # logo
    add(27.0, bumbo(1.0)); add(27.0, ruido(1.4, 0.35, 0.4))
    for m in (45, 57, 60, 64, 69):
        add(27.0, tri(nota(m), 3.0, 0.11, 1.2)); add(27.0, quadrada(nota(m + 12), 3.0, 0.02, 1.0, 0.25))
    s = np.tanh(s * 1.2) * 0.85
    s[-int(0.4 * SR):] *= np.linspace(1, 0, int(0.4 * SR))
    pcm = (s * 32767).astype(np.int16)
    caminho = os.path.join(AQUI, "saida", "trilha.wav")
    with wave.open(caminho, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(pcm.tobytes())
    return caminho

def main():
    saida = os.path.join(AQUI, "saida"); os.makedirs(saida, exist_ok=True)
    if len(sys.argv) > 2 and sys.argv[1] == "--quadros":
        for x in sys.argv[2].split(","):
            cv2.imwrite(os.path.join(saida, f"quadro_{x}.jpg"), cv2.cvtColor(montar(float(x)), cv2.COLOR_RGB2BGR))
        return
    trilha = som()
    video = os.path.join(saida, "video_tmp.mp4")
    p = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24",
                          "-s", f"{W*ESC}x{H*ESC}", "-r", str(FPS), "-i", "-", "-c:v", "libx264", "-crf", "23",
                          "-preset", "veryfast", "-tune", "animation", "-pix_fmt", "yuv420p", video], stdin=subprocess.PIPE)
    for f in range(int(DUR * FPS)):
        p.stdin.write(montar(f / FPS).tobytes())
    p.stdin.close()
    if p.wait() != 0:
        sys.exit("ffmpeg falhou no vídeo")
    final = os.path.join(saida, "guarda_alta_trailer.mp4")
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", video, "-i", trilha, "-map", "0:v", "-map", "1:a",
                    "-c:v", "copy", "-c:a", "aac", "-b:a", "192k", "-shortest", "-movflags", "+faststart",
                    final + ".tmp.mp4"], check=True)
    os.replace(final + ".tmp.mp4", final); os.remove(video)
    print("pronto:", final)

if __name__ == "__main__":
    main()
