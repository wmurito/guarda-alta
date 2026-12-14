# Como usar o GPT-6 Astra no Guarda Alta

O GPT-6 Astra é o **criador principal**: implementa minigames, cenas, UI e sistemas,
e escreve diálogos e textos. Claude orquestra e revisa; Gemini testa e balanceia.

## 1. Codex (para código — recomendado)

O Codex lê o `AGENTS.md` da raiz do repositório automaticamente. Selecione o modelo
GPT-6 Astra, abra o repositório `wmurito/guarda-alta` e peça:

> Siga o AGENTS.md. Pegue a próxima tarefa `A FAZER` atribuída a `gpt` em
> docs/tarefas/BOARD.md e execute o fluxo completo, incluindo ./tools/validate.sh.

Cada tarefa vira uma branch `gpt/T-XXX-resumo`. Depois, peça a revisão ao Gemini
(`/revisar-tarefa` no Antigravity) ou ao Claude (`/revisar T-XXX` no Claude Code).

## 2. ChatGPT (para texto e criação de conteúdo)

Use para diálogos, nomes, descrições e ideias. Cole este prompt junto com os arquivos pedidos:

```
Você é o criador principal do jogo Guarda Alta. Regras do projeto (AGENTS.md):
<cole AGENTS.md>

Tarefa (ficha):
<cole docs/tarefas/T-XXX.md>

Contexto:
<cole os trechos do docs/GDD.md citados na ficha e os arquivos de data/ envolvidos>

Entregue: (1) o arquivo novo ou alterado completo, (2) o texto para a seção
"Registro de execução" da ficha, (3) riscos ou dúvidas para o Murito.
```

Depois, aplique o arquivo no repositório, rode `./tools/validate.sh` e faça o commit
`T-XXX: descrição (via ChatGPT)`.
