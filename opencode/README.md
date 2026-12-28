# opencode — mapa (regras, skills, memórias)

Este diretório é a **configuração pública** do opencode (`AGENTS.md`, `README.md`, `plugins/`).
As regras, skills e memórias vivem em repositórios privados — um para o bucket `personal/` e outro
para o `work/` (só na máquina de trabalho) —, linkados em `~/.config/opencode/{rules,skills,memory}/`.

> **Este README é pra leitura humana.** O texto **completo** de cada regra é injetado na sessão via
> `opencode.json` → `instructions` (`rules/*/*.md`) — por isso o mapa abaixo **não** mora no
> `AGENTS.md` (que também é injetado): lá fica só o que **não** é regra (as convenções de criar
> regra, as skills e as memórias).

## Regras — `~/.config/opencode/rules/`

Dois buckets, cada um linkado do seu repo privado de memória: **`personal/`** (as `p-*`) e
**`work/`** (as `w-*`, só na máquina de trabalho).

### p-01 — a mais importante: review do Dalton antes de commitar

**NUNCA** `git commit` / `git push` / `gh pr create` / `gh pr edit` sem o OK explícito do Dalton
**depois** de ele revisar a mudança no editor. Mostrar o diff/plano e ouvir "confirma" **NÃO** é
esse OK; nem um "siga" anterior (o "siga" cobre a direção, não o commit). Deixar no working tree,
informar worktree/branch, dizer o resultado de build/testes e **PARAR**. Vale igual para texto
externo (PR/Jira/Slack). Na dúvida, perguntar.

### As demais (públicas)

- `p-02-commits.md` — pt-BR, conventional, ≤72, sem menção a IA/`Co-Authored-By`; rebase: avisar antes e esperar OK (squash idem).
- `p-03-comentarios-portugues.md` — comentários de código em português.
- `p-04-producao-infra.md` — infra real só com OK; mostrar a request em escrita.
- `p-05-git-worktrees.md` — trabalhar em worktrees + link da memória; `-buildvcs=false`.
- `p-06-verificacao.md` — API/CLI do Temporal; `curl --max-time`; nunca `until`.
- `p-07-respostas.md` — pt-BR, fatos com `arquivo:linha`, dizer worktree/branch; item com link vira texto clicável (`[texto](url)`, nunca URL crua; no Slack `<url|texto>`); ao responder alguém, citar pela menção/handle (`@handle` no GitHub, `<@U…>` no Slack), nunca o nome solto; resposta a review cita o hash (`Feito. <hash>` quando é só o pedido; `ref: <hash>` no fim quando há explicação).
- `p-08-jira-subtarefas.md` — subtarefas no Jira (criar enxuto, herdar do pai, sessão do MCP expira).
- `p-09-fluxo-commits-e2e-pr.md` — ordem de entrega: commits → E2E locais → PR (o PR nasce com os resultados dos E2E).
- `p-10-instalacoes.md` — instalações (global/local) **só com OK**: dizer o que falta, por quê, o comando exato e o impacto; preferir o que já existe.
- `p-11-slack.md` — Slack via MCP: a entrada é Markdown (negrito = `**...**`); citar pessoa = menção `<@…>`, não o nome solto; não há editar/apagar; rascunho + OK antes de enviar; **nada de busca sem OK**; mensagem nova = título + corpo em thread; postar num watch atualiza o watch.
- `p-12-gh-cli.md` — quirk do `gh pr edit` (versão ≥ 2.82.1) + fallback `gh api`.
- `p-13-mcp-indisponivel.md` — avisar (e não inventar) quando faltar um MCP.
- `p-14-artefatos-da-memoria.md` — artefato citado pela memória não mora no `/tmp`: conhecimento versionado dentro da memória, runtime num dir estável.

## Skills — `~/.config/opencode/skills/`

As **skills** vivem nos repos privados de memória, com o mesmo split personal × work, linkadas em
`~/.config/opencode/skills/{personal,work}`. O **ID** é a pasta que tem `SKILL.md`, e os arquivos de
apoio (`scripts/`, `references/`) moram dentro dela. **Agentes** ainda não são versionados (ver o
doc do sistema, `## Futuro`).

## Plugins — `plugins/`

Plugins TUI/CLI versionados no dotfiles (o caso de servidor fica no `opencode.json`, que
não é versionado aqui). Cada plugin é uma pasta com `package.json` (export `./tui`) e o
entrypoint. Em `~/.config/opencode/plugins/<nome>/` o diretório precisa ser **real**, com
os arquivos linkados um a um via `install.conf.yaml` (symlink no diretório do plugin
quebra a resolução do `@opentui/solid` no loader local), e a ativação fica em
`cli.json` → `plugins`.

- `a-mcp-sidebar-status/` — a seção MCP da sidebar ordenada por status (`connected` →
  `pending` → `needs_auth` → `failed` → `disabled`, depois por nome). Substitui o
  embutido `opencode.sidebar.mcp`, desabilitado com `"-opencode.sidebar.mcp"` no
  `cli.json`. Clicar numa linha abre o dialog de MCPs (`/mcps`). O nome com prefixo `a-`
  faz o auto-discovery registrar antes dos demais plugins da sidebar e ficar acima deles;
  e o diretório em `~/.config/opencode/plugins/` precisa ser real, com os
  arquivos linkados um a um (`package.json` e `tui.js`): symlink no diretório do plugin
  quebra a resolução do `@opentui/solid` no loader local. O `name` do `package.json` casa
  com o nome do diretório. A env `OPENCODE_MCP_SIDEBAR_HIDDEN` (nomes separados por
  vírgula/espaço) oculta MCPs da seção — o valor é da máquina e mora fora do dotfiles
  (ex.: `~/.shell-extras.sh`); mudar exige relançar o TUI.

## Memórias — `~/.config/opencode/memory/`

Planos de card, planos de projeto, ideias, watches e conhecimentos, em `personal/` e `work/` (repos
privados de memória). As convenções completas estão no `AGENTS.md` (injetado) e no doc do sistema —
`memory/personal/conhecimento/opencode-memory-system.md`.
