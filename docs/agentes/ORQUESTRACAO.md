# Orquestração automática dos agentes

Os três agentes trabalham sozinhos, coordenados pelo GitHub. O quadro oficial são as
**issues** com labels; o Murito só entra quando aparece o label `precisa-murito`.

## O ciclo

```
 issue fechada / todo dia 08:47 / manual
            │
            ▼
 ┌─────────────────────────┐   cria issues do próximo sprint (com aprovação do Murito)
 │ Claude: orquestrador    │── despacha 1 tarefa por agente com o label despachar:<agente>
 └──────────┬──────────────┘
            │
  ┌─────────┼──────────────────────────┬───────────────────────────┐
  ▼                                    ▼                           ▼
 despachar:gpt                   despachar:claude             despachar:gemini
 comenta "@codex ..." na issue   Claude escreve lore/diálogos Gemini ajusta balanceamento
 (em nome do Murito)             e abre PR                    e abre PR (precisa-murito)
  │
  ▼
 GPT-6 Astra (Codex) implementa e abre PR "Closes #N"
            │
            ▼
 ┌──────────────────────────────┐
 │ Gemini: validar e revisar PR │  roda tools/validate.sh + revisão
 └──────────┬───────────────────┘
     aprovado│              │reprovado
            ▼              ▼
   merge automático    "@codex corrija" (ou @claude), até 3 rodadas
   issue fecha ──┐     depois: precisa-murito
                 └──► orquestrador roda de novo
```

## Labels

| Label | Significado |
| --- | --- |
| `agente:claude` / `agente:gpt` / `agente:gemini` | Dono da tarefa |
| `status:a-fazer` / `status:fazendo` / `status:revisar` / `status:feito` | Estado |
| `despachar:<agente>` | Gatilho: o workflow do agente começa a tarefa |
| `precisa-murito` | O ciclo parou e espera uma decisão sua |
| `rodada-N` | Quantas vezes o PR foi reprovado |

## Workflows (`.github/workflows/`)

| Arquivo | Quem | Quando |
| --- | --- | --- |
| `claude-orquestrador.yml` | Claude | Issue fechada, todo dia 08:47, manual |
| `claude-tarefa.yml` | Claude | Label `despachar:claude` |
| `claude-mencao.yml` | Claude | Alguém escreve `@claude` |
| `gpt-despacho.yml` | GPT-6 Astra (Codex) | Label `despachar:gpt` |
| `gemini-validacao.yml` | Gemini | Todo PR aberto ou atualizado |
| `gemini-tarefa.yml` | Gemini | Label `despachar:gemini` |
| `configurar-agentes.yml` | — | Uma vez, na configuração |
| `validar.yml` | — | Todo push |

## Configuração (uma vez)

### 1. Claude

No computador, com o Claude Code instalado: `claude setup-token`. Copie o token.
Em **Settings > Secrets and variables > Actions > New repository secret**:
`CLAUDE_CODE_OAUTH_TOKEN` = o token.

### 2. GPT-6 Astra (Codex)

1. Em [chatgpt.com/codex](https://chatgpt.com/codex), conecte o GitHub e autorize o repositório `guarda-alta`.
2. Crie um **ambiente** para o repositório. No script de configuração do ambiente, cole:
   ```
   curl -sSL -o /tmp/godot.zip https://github.com/godotengine/godot/releases/download/4.4.1-stable/Godot_v4.4.1-stable_linux.x86_64.zip
   unzip -q /tmp/godot.zip -d /usr/local/bin && mv /usr/local/bin/Godot_v4.4.1-stable_linux.x86_64 /usr/local/bin/godot
   ```
3. Escolha o GPT-6 Astra como modelo padrão do Codex.

### 3. Gemini

1. Crie uma chave em [Google AI Studio](https://aistudio.google.com/apikey).
2. Secret `GEMINI_API_KEY` = a chave.
3. Variável (aba **Variables**) `GEMINI_MODEL` = o identificador do Gemini 4 Neon no AI Studio.

### 4. Token de orquestração

Crie um **fine-grained personal access token** em GitHub > Settings > Developer settings, só para o
repositório `guarda-alta`, com permissão de leitura e escrita em **Contents**, **Issues**,
**Pull requests** e **Actions**. Secret `AGENTES_PAT` = o token.

Ele é necessário porque ações feitas com o token padrão do GitHub não disparam outros workflows,
e porque o `@codex` precisa ser escrito por uma conta ligada ao ChatGPT (a sua).

### 5. Ligar

1. Variável `ORQUESTRACAO_ATIVA` = `true`.
2. Actions > **Configurar agentes (rodar uma vez)** > Run workflow.

Para pausar tudo: mude `ORQUESTRACAO_ATIVA` para `false`.

## Limites de segurança

- Uma tarefa de código por vez (o orquestrador só despacha nova quando a anterior termina).
- No máximo 3 rodadas de correção por PR; depois o ciclo para e chama o Murito.
- Novo sprint só é despachado depois que o Murito fecha a issue "Sprint N planejado".
- Mudanças de balanceamento (PRs do Gemini) sempre esperam o Murito.
- O Claude orquestrador nunca altera código de jogo.
