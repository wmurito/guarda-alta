# Custos do projeto

O projeto foi configurado para não gerar custo. Regras para todos os agentes:

| Recurso | Situação | Regra |
| --- | --- | --- |
| GitHub Actions | Grátis (repositório público, runner padrão) | Só `ubuntu-latest`. Nunca usar runner maior, macOS ou Windows no CI. CI só em PR para a `master` e no push da `master`, com `timeout-minutes` e `concurrency` |
| Artefatos e cache do Actions | Não usados | Não adicionar `upload-artifact` nem `cache` sem aprovação do Murito |
| Git LFS | Não usado | Não ativar (tem cota e cobrança) |
| GitHub Codespaces e Packages | Não usados | Não criar |
| Serviços pagos (APIs, nuvem, assets) | Nenhum | Só sons gerados por script ou CC0, ferramentas gratuitas. Qualquer coisa paga precisa de aprovação registrada no `docs/HANDOFF.md` |

Se o repositório virar privado, os minutos do Actions passam a contar na cota do plano. Nesse caso, manter
estas regras e conferir o uso em GitHub → Settings → Billing.
