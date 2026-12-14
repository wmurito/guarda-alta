# Como usar o GPT-6 Astra (desenvolvimento) no Guarda Alta

O GPT-6 Astra é o **desenvolvedor**: implementa todo o código do jogo. A história, os
diálogos e a lore vêm prontos do Claude (`data/dialogos/`, `docs/lore/`), que também valida
os PRs antes do merge.

## 1. Codex (para código — recomendado)

Configuração (uma vez): em chatgpt.com/codex, conecte o GitHub, autorize o `guarda-alta` e crie
um ambiente com este script de configuração, para o Codex conseguir rodar a validação:

```
curl -sSL -o /tmp/godot.zip https://github.com/godotengine/godot/releases/download/4.4.1-stable/Godot_v4.4.1-stable_linux.x86_64.zip
unzip -q /tmp/godot.zip -d /usr/local/bin && mv /usr/local/bin/Godot_v4.4.1-stable_linux.x86_64 /usr/local/bin/godot
```

O Codex lê o `AGENTS.md` da raiz do repositório automaticamente. Selecione o modelo
GPT-6 Astra, abra o repositório `wmurito/guarda-alta` e peça:

> Siga o AGENTS.md. Pegue a próxima tarefa `A FAZER` atribuída a `gpt` em
> docs/tarefas/BOARD.md e execute o fluxo completo, incluindo ./tools/validate.sh.

Cada tarefa vira uma branch `gpt/T-XXX-resumo`. Depois, avise o Murito: o Claude valida o PR antes do merge.

## 2. ChatGPT (para dúvidas rápidas de código)

Use para destravar um problema pontual. Cole o `AGENTS.md`, a ficha da tarefa e os
arquivos envolvidos, e peça o arquivo completo corrigido. Aplique no repositório, rode
`./tools/validate.sh` e faça o commit `T-XXX: descrição (via ChatGPT)`.

Diálogos e textos do jogo não são feitos aqui: são do Claude.
