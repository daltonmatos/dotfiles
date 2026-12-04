# p-12. `gh` CLI

- `gh pr edit` **funciona** desde que o `gh` seja **≥ 2.82.1** (versões antigas pediam
  o campo `projectCards`, descontinuado → o `pr edit` falhava). No Dalton, atualizado
  em 2026-11-10 para **2.103.3** (via o repo oficial `cli.github.com/packages`).
- Se voltar a falhar com "Projects (classic) is being deprecated", o fallback é
  `gh api -X PATCH repos/<org>/<repo>/pulls/<n> -F body=@arquivo`.
