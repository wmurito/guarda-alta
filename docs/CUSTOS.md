# Custos do projeto

O projeto não gera custo nenhum. **Não há automação no GitHub:** o GitHub Actions foi removido, e toda
validação, build e merge é feito à mão (pelo Murito ou pelos agentes na máquina dele).

| Recurso | Situação | Regra |
| --- | --- | --- |
| GitHub Actions | Removido (sem `.github/workflows/`) | Não criar workflows. A validação é local: `./tools/validate.sh` (ou `tools\validate.ps1`), com o resultado colado no PR |
| Artefatos e cache do Actions | Não usados | Não criar |
| Git LFS | Não usado | Não ativar (tem cota e cobrança) |
| GitHub Codespaces e Packages | Não usados | Não criar |
| Serviços pagos (APIs, nuvem, assets) | Nenhum | Só sons gerados por script ou CC0, ferramentas gratuitas. Qualquer coisa paga precisa de aprovação registrada no `docs/HANDOFF.md` |
| Builds (Windows/Linux) | Locais | Exportadas na máquina do Murito com o Godot, nunca em servidor pago |
