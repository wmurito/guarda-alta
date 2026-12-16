"""Gera tiras, catálogo e prévias a partir das receitas de arte."""
import argparse
import json
import re
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage as nd
from scipy.spatial import cKDTree

from recorte import TINTA, alinhar, paineis, reduzir

RAIZ = Path(__file__).resolve().parents[2]


def ler(arquivo):
    return json.loads(arquivo.read_text(encoding="utf-8"))


def pintar(quadros):
    pixels = np.concatenate([q[q[:, :, 3] > 0, :3] for q in quadros])
    amostra = Image.fromarray(pixels.reshape(-1, 1, 3)).quantize(31)
    cores = np.array(amostra.getpalette()).reshape(-1, 3)
    paleta = np.vstack((TINTA, cores))
    arvore = cKDTree(paleta)
    for quadro in quadros:
        visivel = quadro[:, :, 3] > 0
        _, indices = arvore.query(quadro[visivel, :3])
        quadro[visivel, :3] = paleta[indices]


def checar(poses, pulo, altura, cores):
    pes, alturas = [], []
    for quadro, fundo, topo in poses:
        alfa = quadro[:, :, 3]
        if not np.isin(alfa, [0, 255]).all() or not alfa.any():
            raise ValueError("Alfa inválido ou quadro vazio")
        visivel = alfa > 0
        borda = visivel & ~nd.binary_erosion(visivel, np.ones((3, 3)))
        if np.any(np.max(abs(quadro[borda, :3] - fundo), axis=1) < 24):
            raise ValueError("Franja cinza no contorno")
        cores.update(map(tuple, quadro[visivel, :3]))
        if len(cores) > 32:
            raise ValueError("Mais de 32 cores no personagem")
        linhas = np.where(visivel)[0]
        pe = int(linhas.max())
        pes.append(pe)
        # Desconta acessórios acima da cabeça, como a marreta levantada.
        alturas.append(pe - max(topo, int(linhas.min())) + 1)
    if not pulo:
        if max(pes) - min(pes) > 1 or len(alfa) - 1 - min(pes) > 1:
            raise ValueError(f"Pés fora da base: {pes}")
        if np.ptp(alturas) > 3 or max(abs(h - altura) for h in alturas) > 3:
            raise ValueError(f"Altura irregular: {alturas}")


def tira(imagens):
    w, h = imagens[0].size
    folha = Image.new(imagens[0].mode, (w * len(imagens), h))
    for i, quadro in enumerate(imagens):
        folha.paste(quadro, (i * w, 0))
    return folha


def salvar(chave, receita, poses, catalogo, previas):
    personagem = receita["personagem"]
    nome = chave.removeprefix(personagem + "_")
    pasta = RAIZ / "assets/sprites" / personagem
    pasta.mkdir(exist_ok=True, parents=True)
    imagens = [Image.fromarray(p[0]) for p in poses]
    w, h = imagens[0].size
    tira(imagens).save(pasta / f"{nome}.png")
    dados = catalogo.setdefault(personagem, dict(largura=w, altura=h, escala=1, animacoes={}))
    dados["animacoes"][nome] = dict(arquivo=f"{nome}.png", quadros=len(imagens),
                                    fps=receita["fps"], loop=receita["loop"],
                                    largura=w, altura=h, escala=1, olha=receita["olha"])
    ampliadas = []
    for imagem in imagens:
        fundo = Image.new("RGB", imagem.size, "#95b6ae")
        fundo.paste(imagem, mask=imagem)
        ampliadas.append(fundo.resize((w * 4, h * 4), Image.Resampling.NEAREST))
    tira(ampliadas).save(previas / f"{chave}.png")
    ampliadas[0].save(previas / f"{chave}.gif", save_all=True, append_images=ampliadas[1:],
                      duration=10 * round(100 / receita["fps"]),
                      **({"loop": 0} if receita["loop"] else {}))
    print(f"{chave}: {len(imagens)} quadros de {w}x{h}")


def executar(arquivo):
    receitas = ler(arquivo)
    escalas = ler(arquivo.with_name("escalas.json"))
    destino = RAIZ / "data/arte.json"
    catalogo = ler(destino)
    folhas, animacoes, elenco = {}, {}, {}
    for chave, receita in receitas.items():
        personagem = receita["personagem"]
        if not re.fullmatch("[a-z0-9_]+", personagem) or not re.fullmatch(personagem + "_[a-z0-9_]+", chave):
            raise ValueError(f"Identificador inválido: {chave}")
        if receita["olha"] not in ("dir", "esq") or receita["fps"] <= 0 or type(receita["loop"]) is not bool:
            raise ValueError(f"{chave}: confira olha, fps e loop")
        fonte = arquivo.parent / "brutos" / receita["fonte"]
        chave_fonte = (fonte, "painel" in receita or "linha" in receita)
        if chave_fonte not in folhas:
            with Image.open(fonte) as imagem:
                rgb = np.array(imagem.convert("RGB"))
                folhas[chave_fonte] = paineis(rgb) if chave_fonte[1] else [rgb]
        numero = receita.get("linha", receita.get("painel", 1))
        if not 1 <= numero <= len(folhas[chave_fonte]):
            raise ValueError(f"{chave}: painel {numero} inexistente")
        painel = folhas[chave_fonte][numero - 1]
        poses = list(alinhar(list(reduzir(painel, receita, escalas.get(chave, escalas[personagem])))))
        animacoes[chave] = poses
        elenco.setdefault(personagem, []).append(chave)

    for personagem, chaves in elenco.items():
        pintar([p[0] for chave in chaves for p in animacoes[chave]])
        cores = set()
        for chave in chaves:
            try:
                checar(animacoes[chave], receitas[chave].get("pulo"), escalas.get(chave, escalas[personagem]), cores)
            except ValueError as erro:
                raise ValueError(f"{chave}: {erro}") from erro

    previas = arquivo.with_name("previas")
    previas.mkdir(exist_ok=True)
    for chave, receita in receitas.items():
        salvar(chave, receita, animacoes[chave], catalogo, previas)
    # Mantém a convenção do catálogo de uma animação por linha.
    texto = json.dumps(catalogo, ensure_ascii=False, indent=2)
    texto = re.sub(r'\{\n        "arquivo"[^{}]+\}', lambda m: json.dumps(
        json.loads(m[0]), ensure_ascii=False), texto)
    destino.write_text(texto + "\n", encoding="utf-8", newline="\n")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("receitas", type=Path)
    executar(parser.parse_args().receitas)
