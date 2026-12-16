"""Segmentação de folhas RGB sobre cinza, com ou sem faixas de título."""
import numpy as np
from PIL import Image
from scipy import ndimage as nd

TINTA = (33, 28, 49)
VIZINHOS = np.ones((3, 3), bool)


def intervalos(linha):
    return [s for s, in nd.find_objects(nd.label(linha)[0])]


def paineis(rgb):
    escuro = rgb.mean(2) < 130
    faixas = []
    for y in intervalos(escuro.mean(1) > .29):
        colunas = [x for x in intervalos(escuro[y].mean(0) > .35)
                   if x.stop - x.start > rgb.shape[1] * .15]
        if colunas:
            faixas.append((y, colunas))
    partes = []
    for i, (y, colunas) in enumerate(faixas):
        if y.stop - y.start < 5:
            continue  # linha fina que fecha o painel
        fim = faixas[i + 1][0].start if i + 1 < len(faixas) else len(rgb)
        for x in colunas:
            partes.append(rgb[y.stop:fim, x.start + 5:x.stop - 5])
    if partes:
        return partes
    # Formato v1: linhas finas entre fileiras e um título à esquerda.
    linhas = intervalos((rgb.mean(2) < 170).mean(1) < .68)
    if len(linhas) < 2:
        return [rgb]
    for y in linhas:
        painel = rgb[y]
        blocos = intervalos((painel.mean(2) < 100).mean(0) > .1)
        if blocos and blocos[0].start < rgb.shape[1] * .05 and (
                blocos[0].stop - blocos[0].start > rgb.shape[1] * .09):
            painel = painel[:, blocos[0].stop + 3:]
        partes.append(painel)
    return partes


def separar(rgb, efeitos=False):
    fundo = np.median(rgb.reshape(-1, 3), axis=0)
    # A distância independe de haver caminho até a borda (ex. interior da corda).
    perto = np.max(abs(rgb - fundo), axis=2) < 24
    rotulos, _ = nd.label(perto)
    mascara = ~perto | (np.bincount(rotulos.ravel())[rotulos] < 5)
    borda = mascara & ~nd.binary_erosion(mascara)
    franja = (np.ptp(rgb, axis=2) < 20) & (rgb.mean(2) > 120)
    mascara &= ~(borda & franja)
    grupos, _ = nd.label(mascara, VIZINHOS)
    areas = np.bincount(grupos.ravel())
    # Só o corpo define os intervalos. Faíscas e sombras não criam quadros.
    corpos = mascara & (areas[grupos] > len(rgb)**2 * .035)
    faixas = intervalos(corpos.any(0))
    if not faixas:
        raise ValueError("Nenhum corpo encontrado no painel")
    cortes = [0] + [(a.stop + b.start) // 2 for a, b in zip(faixas, faixas[1:])] + [rgb.shape[1]]
    for inicio, fim in zip(cortes, cortes[1:]):
        x = slice(inicio, fim)
        visivel = corpos[:, x].copy()
        if efeitos:
            visivel |= mascara[:, x] & (areas[grupos[:, x]] >= 12)
        yield rgb[:, x], visivel, fundo, inicio, corpos[:, x]


def reduzir(painel, receita, altura):
    poses = []
    for i, (rgb, mascara, fundo, inicio, principal) in enumerate(separar(painel, receita.get("efeitos")), 1):
        # A abertura ignora o fio da corda ao medir o corpo, sem apagar o fio da arte.
        corpo = nd.binary_opening(principal, iterations=max(1, len(rgb) // 40))
        y, x = np.where(corpo)
        topo, pe = int(y.min()), int(y.max())
        centro = np.median(x[y < topo + len(rgb) * .15])
        ajuste = receita.get("cabecas", {}).get(str(i))
        if ajuste:
            centro, topo = ajuste[0] - inicio, ajuste[1]
        if not receita.get("pulo"):
            if not receita.get("efeitos"):
                # Uma faísca pode encostar no rosto apenas pela diagonal.
                partes, _ = nd.label(mascara)
                mascara &= np.bincount(partes.ravel())[partes] > len(rgb)**2 * .01
            # Sombras finas ligadas às solas não formam uma plataforma.
            faixa = slice(pe - len(rgb) // 12, None)
            mascara[faixa] &= nd.binary_opening(mascara, iterations=2)[faixa]
        if receita.get("personagem") == "davi":
            rgb = rgb.copy()
            cabelo = rgb[:topo + int((pe - topo) * .16)]
            escuro = cabelo.max(2) < 112
            tom = cabelo.mean(2)[escuro].astype("uint8")
            cabelo[escuro] = np.column_stack((tom * .7, tom * .8, tom + 22))
        if receita.get("luvas_chao"):
            mascara[:pe - (pe - topo) // 3] = principal[:pe - (pe - topo) // 3]
        poses.append((rgb, mascara, fundo, centro, topo, pe))
    chao = max(p[-1] for p in poses)
    for rgb, mascara, fundo, centro, topo, pe in poses:
        referencia = max(p[5] - p[4] + 1 for p in poses) if receita.get("pulo") else pe - topo + 1
        fator = altura / referencia
        h, w = mascara.shape
        tamanho = round(w * fator), round(h * fator)
        rgba = np.dstack((rgb, mascara * 255)).astype("uint8")
        mini = np.array(Image.fromarray(rgba).resize(tamanho, Image.Resampling.BOX))
        visivel = mini[:, :, 3] >= (55 if receita.get("pulo") else 128)
        if not receita.get("efeitos"):
            grupos, _ = nd.label(visivel, VIZINHOS)
            visivel &= np.bincount(grupos.ravel())[grupos] >= 6
        mini[:, :, 3] = visivel * 255
        mini[~visivel] = 0
        mini[visivel & ~nd.binary_erosion(visivel)] = (*TINTA, 255)
        y = np.where(visivel)[0]
        base = int(y.max()) + 1
        if receita.get("pulo"):
            base = round((pe + 1) * tamanho[1] / h) + round((chao - pe) * fator)
        pivo = round((centro + .5) * tamanho[0] / w)
        yield mini, pivo, base, fundo, round(topo * tamanho[1] / h)


def alinhar(poses):
    caixas = [Image.fromarray(p[0]).getbbox() for p in poses]
    raio = max(max(x - esq, direita - x)
               for (_, x, *_), (esq, _, direita, _) in zip(poses, caixas))
    acima = max(p[2] - caixa[1] for p, caixa in zip(poses, caixas))
    abaixo = max(0, max(caixa[3] - p[2] for p, caixa in zip(poses, caixas)))
    altura = acima + abaixo
    altura += altura % 2
    for mini, x, y, fundo, topo in poses:
        imagem = Image.new("RGBA", (2 * raio, altura))
        dy = altura - abaixo - y
        imagem.paste(Image.fromarray(mini), (raio - x, dy))
        yield np.array(imagem), fundo, topo + dy
