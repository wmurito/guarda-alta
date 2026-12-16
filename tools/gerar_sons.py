"""Síntese original da Academia Estrela. Usa apenas a biblioteca padrão."""
from array import array
from math import exp, sin, tau
from pathlib import Path
from random import Random
import sys
import wave

PASTA = Path(__file__).resolve().parents[1] / "assets/sons"
TAXA = 24000
sorteio = Random(27)


def gravar(nome, duracao, tocar):
    total = round(TAXA * duracao)
    dados = array("h")
    for i in range(total):
        t = i / TAXA
        janela = min(1, i / 24, (total - 1 - i) / 96)
        amostra = tocar(t, sorteio.uniform(-1, 1))
        dados.append(round(30000 * janela * max(-1, min(1, amostra))))
    if sys.byteorder != "little":
        dados.byteswap()
    with wave.open(str(PASTA / (nome + ".wav")), "wb") as arquivo:
        arquivo.setparams((1, 2, TAXA, 0, "NONE", ""))
        arquivo.writeframes(dados.tobytes())


def batida(t, ruido, tom, peso):
    corpo = sin(tau * tom * t + 7 * (1 - exp(-65*t)))
    return peso * (.73 * corpo * exp(-19*t) + .44 * ruido * exp(-55*t))


def musica(t, ruido, treino=False):
    passo = int(t * 8)
    u = t - passo / 8
    pulso = passo % 16
    base = [110, 87.307, 130.813, 98][passo // 16]
    nota = [0, 7, 12, 15, 7, 10, 12, 7][passo % 8]
    janela = min(1, u * 300, (.125 - u) * 120)
    if treino:
        onda = (base * 2 * 2**(nota / 12) * u) % 1
        return janela * (.21 * (1 if onda < .25 else -.33) * exp(-15*u)
                         + .21 * ruido * exp(-60*u))
    som = 0
    if pulso in (0, 3, 8, 10):
        som += batida(u, ruido, 55, .74)
    if pulso in (4, 12):
        som += ruido * .48 * exp(-24*u)
    if pulso % 2 == 0:
        som += .18 * (4 * abs((base * u) % 1 - .5) - 1)
    if pulso in (2, 6, 11, 14):
        som += .13 * sin(tau * base * 2**(nota / 12) * u)
    return janela * som


if __name__ == "__main__":
    for nome, tom, peso in [
        ("fraco", 133, .51), ("bom", 96, .79), ("perfeito", 72, 1),
        ("luva", 162, .66), ("passo", 84, .32), ("marreta", 48, .96)
    ]:
        gravar(nome, .29, lambda t, r: batida(t, r, tom, peso))
    gravar("corda", .13, lambda t, r: r * .51 * exp(-45*t))
    gravar("clique", .08, lambda t, r: .34 * sin(tau*920*t) * exp(-60*t))
    gravar("sino", 1.6, lambda t, r: exp(-3*t) * (
        .39*sin(tau*784*t) + .21*sin(tau*1583*t) + .14*sin(tau*2301*t)))
    gravar("uff", .4, lambda t, r: sin(tau*(151-81*t)*t) *
           (.26 + .29*r) * sin(tau*1.25*t)**2)
    gravar("ventilador", 4, lambda t, r: (.24*sin(tau*60*t) + .09*r)
           * (.8 + .2*sin(tau*6*t)))
    gravar("rua", 8, lambda t, r: (.12*r + .17*sin(tau*95*t + 28*sin(tau*t/8)))
           * (.58 - .42*sin(tau*t/8)))
    gravar("estrela", 8, musica)
    gravar("treino", 8, lambda t, r: musica(t, r, True))
