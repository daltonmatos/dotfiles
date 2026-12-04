# 12. `gh` CLI

- `gh pr edit` **funciona** desde que o `gh` seja **≥ 2.82.1** (versões antigas pediam
  o campo `projectCards`, descontinuado → o `pr edit` falhava).
- Se voltar a falhar com "Projects (classic) is being deprecated", o fallback é
  `gh api -X PATCH repos/<org>/<repo>/pulls/<n> -F body=@arquivo`.
