"""Aplica a resposta do Gemini (arquivos no formato === ARQUIVO: caminho === ... === FIM ===).

Uso: python3 tools/aplicar_resposta.py <resposta.txt> <relatorio_saida.md>
Só aceita caminhos dentro de data/ ou docs/. JSON é validado antes de gravar.
"""
import json
import re
import sys
from pathlib import Path

PERMITIDOS = ("data/", "docs/")
RAIZ = Path.cwd().resolve()


def main() -> int:
    texto = Path(sys.argv[1]).read_text(encoding="utf-8")
    saida_relatorio = Path(sys.argv[2])

    blocos = re.findall(r"=== ARQUIVO: (.+?) ===\n(.*?)\n=== FIM ===", texto, flags=re.S)
    relatorio = re.search(r"=== RELATORIO ===\n(.*?)\n=== FIM ===", texto, flags=re.S)
    linhas = [relatorio.group(1).strip() if relatorio else "(sem relatório)", "", "Arquivos:"]

    for caminho, conteudo in blocos:
        caminho = caminho.strip()
        destino = (RAIZ / caminho).resolve()
        if not caminho.startswith(PERMITIDOS) or RAIZ not in destino.parents:
            linhas.append(f"- IGNORADO (fora de data/ ou docs/): `{caminho}`")
            continue
        conteudo = re.sub(r"^```\w*\n|\n```$", "", conteudo.strip()) + "\n"
        if caminho.endswith(".json"):
            try:
                json.loads(conteudo)
            except json.JSONDecodeError as erro:
                linhas.append(f"- IGNORADO (JSON inválido: {erro}): `{caminho}`")
                continue
        destino.parent.mkdir(parents=True, exist_ok=True)
        destino.write_text(conteudo, encoding="utf-8")
        linhas.append(f"- alterado: `{caminho}`")

    saida_relatorio.write_text("\n".join(linhas) + "\n", encoding="utf-8")
    print("\n".join(linhas))
    return 0


if __name__ == "__main__":
    sys.exit(main())
