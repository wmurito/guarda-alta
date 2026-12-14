"""Cria os labels da orquestração e transforma as fichas docs/tarefas/T-*.md em issues.

Uso (precisa do gh autenticado): python3 tools/criar_issues.py <owner/repo>
Idempotente: não recria labels existentes nem issues cujo título já exista.
"""
import json
import re
import subprocess
import sys
from pathlib import Path

LABELS = {
    "agente:claude": ("D97757", "História, lore e orquestração"),
    "agente:gpt": ("10A37F", "Desenvolvimento (GPT-6 Astra)"),
    "agente:gemini": ("4285F4", "Testes e validação (Gemini 4 Neon)"),
    "status:a-fazer": ("EDEDED", "Na fila"),
    "status:fazendo": ("FBCA04", "Em execução"),
    "status:revisar": ("C5DEF5", "Aguardando validação"),
    "status:feito": ("0E8A16", "Concluída"),
    "despachar:claude": ("D97757", "Gatilho: Claude executa"),
    "despachar:gpt": ("10A37F", "Gatilho: GPT-6 Astra executa"),
    "despachar:gemini": ("4285F4", "Gatilho: Gemini executa"),
    "precisa-murito": ("B60205", "Precisa de decisão do Murito"),
}
STATUS = {"A FAZER": "status:a-fazer", "FAZENDO": "status:fazendo", "REVISAR": "status:revisar", "FEITO": "status:feito"}


def gh(*args: str) -> str:
    return subprocess.run(["gh", *args], check=True, capture_output=True, text=True).stdout


def main() -> int:
    repo = sys.argv[1]
    existentes = {l["name"] for l in json.loads(gh("label", "list", "--repo", repo, "--limit", "200", "--json", "name"))}
    for nome, (cor, descricao) in LABELS.items():
        if nome not in existentes:
            gh("label", "create", nome, "--repo", repo, "--color", cor, "--description", descricao)
            print("label criado:", nome)

    issues = json.loads(gh("issue", "list", "--repo", repo, "--state", "all", "--limit", "200", "--json", "number,title"))
    por_titulo = {i["title"]: i["number"] for i in issues}
    mapa: dict[str, int] = {}

    for ficha in sorted(Path("docs/tarefas").glob("T-*.md")):
        texto = ficha.read_text(encoding="utf-8")
        tid = ficha.stem
        titulo = texto.splitlines()[0].lstrip("# ").strip()
        papel = re.search(r"\*\*Papel:\*\* (\w+)", texto).group(1)
        status = re.search(r"\*\*Status:\*\* ([A-Z ]+)", texto).group(1).strip()
        corpo = re.sub(r"\b(T-\d{3})\b", lambda m: f"#{mapa[m.group(1)]} ({m.group(1)})" if m.group(1) in mapa else m.group(1), texto)
        corpo += f"\n\n---\nFicha original: `docs/tarefas/{tid}.md`"

        if titulo in por_titulo:
            mapa[tid] = por_titulo[titulo]
            print("já existe:", titulo)
            continue
        Path("/tmp/corpo.md").write_text(corpo, encoding="utf-8")
        url = gh("issue", "create", "--repo", repo, "--title", titulo, "--body-file", "/tmp/corpo.md",
                 "--label", f"agente:{papel}", "--label", STATUS.get(status, "status:a-fazer")).strip()
        numero = int(url.rsplit("/", 1)[-1])
        mapa[tid] = numero
        print(f"issue #{numero}: {titulo}")
        # O protótipo base (T-001) já está na master: registra e fecha.
        if status in ("REVISAR", "FEITO"):
            gh("issue", "close", str(numero), "--repo", repo, "--comment", "Já está na master (commit inicial).")
            gh("issue", "edit", str(numero), "--repo", repo, "--remove-label", STATUS[status], "--add-label", "status:feito")
    return 0


if __name__ == "__main__":
    sys.exit(main())
