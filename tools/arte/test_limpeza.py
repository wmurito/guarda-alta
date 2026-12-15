"""Testes sem escrita nos recursos do jogo."""
import unittest

import numpy as np
from PIL import Image
from scipy import ndimage as nd

from limpar_sprites import RAIZ, checar, ler
from recorte import paineis, separar

ARTE = RAIZ / "docs/arte"


class TesteLimpeza(unittest.TestCase):
    def test_folhas(self):
        treino = [6, 6, 8, 6, 6, 6, 6, 6, 6]
        for nome, esperado in (("folha_treino_v1", treino), ("folha_treino_v2", treino),
                               ("davi_andar_avental", [8])):
            with Image.open(ARTE / "brutos" / (nome + ".png")) as imagem:
                partes = paineis(np.array(imagem.convert("RGB")))
            self.assertEqual([len(list(separar(p))) for p in partes], esperado, nome)

    def test_fundo_fechado_e_efeito(self):
        rgb = np.full((100, 100, 3), 190, dtype=np.uint8)
        rgb[10:90, 20:80] = 30
        rgb[20:70, 30:70] = 190
        rgb[10:15, 5:10] = (250, 170, 10)
        rgb[95, 5] = 0
        for efeitos in (True, False):
            mascara = next(separar(rgb, efeitos))[1]
            self.assertEqual(mascara[12, 7], efeitos)
            self.assertFalse(mascara[95, 5])
            self.assertFalse(mascara[40, 40])

    def test_rejeitar_defeitos(self):
        fundo = np.full(3, 190.)
        bom = np.zeros((20, 10, 4), dtype=np.uint8)
        bom[2:, 2:8] = (25, 25, 25, 255)
        for defeito in ("Alfa", "Franja", "Pés", "Altura", "Mais de 32"):
            ruim = bom.copy()
            if defeito == "Alfa":
                ruim[3, 3, 3] = 128
            elif defeito == "Franja":
                ruim[3, 2, :3] = 190
            elif defeito == "Pés":
                ruim[-2:] = 0
            elif defeito == "Altura":
                ruim[:7] = 0
            else:
                ruim[3:13, 3:7, 0] = np.arange(40).reshape(10, 4)
            with self.assertRaisesRegex(ValueError, defeito):
                checar([(bom, fundo, 2), (ruim, fundo, 2)], False, 18, set())

    def test_saidas(self):
        catalogo = ler(RAIZ / "data/arte.json")
        cores = {}
        for chave, receita in ler(ARTE / "receitas.json").items():
            id_ator = receita["personagem"]
            nome = chave.removeprefix(id_ator + "_")
            dados = catalogo[id_ator]["animacoes"][nome]
            with Image.open(RAIZ / "assets/sprites" / id_ator / dados["arquivo"]) as imagem:
                w, h = dados["largura"], dados["altura"]
                self.assertEqual(imagem.size, (w * dados["quadros"], h))
                self.assertEqual((w % 2, h % 2), (0, 0))
                rgba = np.array(imagem)
            self.assertEqual(set(np.unique(rgba[:, :, 3])), {0, 255})
            paleta = cores.setdefault(id_ator, set())
            paleta.update(map(tuple, rgba[rgba[:, :, 3] > 0, :3]))
            self.assertLessEqual(len(paleta), 32)
            if receita.get("pulo"):
                pes = []
                for quadro in np.hsplit(rgba, dados["quadros"]):
                    corpo = nd.binary_opening(quadro[:, :, 3] > 0, iterations=2)
                    pes.append(np.where(corpo)[0].max())
                self.assertGreater(np.ptp(pes), 3)
                self.assertEqual(rgba[h // 4, w // 4, 3], 0)
            with Image.open(ARTE / "previas" / (chave + ".gif")) as gif:
                self.assertEqual(gif.n_frames, dados["quadros"])
            with Image.open(ARTE / "previas" / (chave + ".png")) as previa:
                self.assertEqual(previa.size, (w * dados["quadros"] * 4, h * 4))
