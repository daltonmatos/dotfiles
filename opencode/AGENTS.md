# Regras do Dalton — índice

> Regras em `~/.config/opencode/rules/`, em dois buckets: `personal/` (público) e
> `work/` (privado). O opencode carrega via `opencode.json` → `instructions`
> (`rules/*/*.md`). Abaixo, o essencial + os ponteiros.

## A REGRA (a mais importante): review do Dalton antes de commitar

**NUNCA** `git commit` / `git push` / `gh pr create` / `gh pr edit` sem o OK explícito
do Dalton **depois** de ele revisar a mudança no editor. Mostrar o diff/plano e ouvir
"confirma" **NÃO é** esse OK; nem um "siga" anterior (o "siga" cobre a direção, não o
commit). Deixar no working tree, informar worktree/branch, dizer o resultado de
build/testes e **PARAR**. Vale igual para texto externo (PR/Jira/Slack). Na dúvida,
perguntar. → detalhe em `rules/p-01-review-antes-de-commitar.md`.

## Demais regras (detalhe em `rules/personal/`)

- `p-02-commits.md` — pt-BR, conventional, ≤72, sem menção a IA/`Co-Authored-By`.
- `p-03-comentarios-portugues.md` — comentários de código em português.
- `p-04-producao-infra.md` — infra real só com OK; mostrar a request em escrita.
- `p-05-git-worktrees.md` — trabalhar em worktrees + link da memória; `-buildvcs=false`.
- `p-06-verificacao.md` — API/CLI do Temporal; `curl --max-time`; nunca `until`.
- `p-07-respostas.md` — pt-BR, fatos com `arquivo:linha`, dizer worktree/branch.
- `p-08-jira-subtarefas.md` — subtarefas no Jira (criar enxuto, herdar do pai, sessão do MCP expira).
- `p-09-fluxo-commits-e2e-pr.md` — ordem de entrega: commits → E2E locais → PR (o PR nasce com os resultados dos E2E).
- `p-10-instalacoes.md` — instalações (global/local) **só com OK**: dizer o que falta, por quê, o comando exato e o impacto; preferir o que já existe.
- `p-11-slack.md` — Slack via MCP: a entrada é Markdown (negrito = `**...**`); não há editar/apagar; rascunho + OK antes de enviar.
- `p-12-gh-cli.md` — quirk do `gh pr edit` (versão ≥ 2.82.1) + fallback `gh api`.

## Layout: dois repos (público × privado)
O `~/.config/opencode/` é montado por **dois repos dotfiles** de **mesma estrutura**,
cada um linkado pelo seu próprio `install.conf.yaml` (dotbot):

- `~/.dotfiles` (**público**) → linka `AGENTS.md`, `rules/personal`, `memory/personal`.
- `~/.dotfiles-work` (**privado**) → linka `rules/work`, `memory/work`.

- **Regra de visibilidade:** `personal/` **é publicado** (porta de mão única); o que
  citar trabalho vai pro `work/`. Na dúvida, `work/`.
- **Os repos não se citam** — a máquina pessoal tem só o público e continua funcionando
  (glob que não casa é ignorado).

## Memórias (NÃO ler automaticamente)

Planos de cards e conhecimentos globais ficam em `~/.config/opencode/memory/`, em dois
buckets: `personal/` (público) e `work/` (privado — onde vive o acervo de trabalho):

- `memory/work/plans/card/<CARD-KEY>/` — o **plano de execução** de cada card (1 pasta por card; ex.: `PROJ-123/plan.md`).
- `memory/{personal,work}/conhecimento/*.md` — **memórias globais** (receitas/achados transversais, sem dono de card).

> **Não leia esses arquivos no início da sessão.** Leia-os **só** quando o usuário pedir algo ligado a um card/tema específico (ex.: "o plano do PROJ-123", "como faço o auth do serviço X em staging").
>
> Para **localizar barato** (sem engordar o contexto), **não** faça `read` em vários arquivos "pra ver":
> - **Listar os cards com plano** → `ls`/`glob` em `memory/*/plans/card/`: **os nomes das pastas são os CARD-KEYs** (não leia os `plan.md`).
> - **Card em foco** → vá **direto** no path `memory/*/plans/card/<CARD-KEY>/` e leia o `plan.md`.
> - **Buscar conhecimento por tema/repo** → **`grep` no frontmatter** (`tags:`, `description:`, `repos:`, `cards:`) em `memory/*/conhecimento/*.md`; leia **só o arquivo que casar** — e só quando o usuário quiser o conteúdo. Pra um "você tem conhecimento sobre X?", **o `grep` já responde** (não precisa abrir o arquivo).
> - Todo arquivo tem frontmatter: `name`, `description`, `type` (`plan`|`knowledge`), `cards`, `repos`, `tags`, `updated`.

### Hierarquia × memória

- Para **quem é filho de quem** (a árvore do épico, "o que falta"), a fonte é o **Jira** — `searchJiraIssuesUsingJql` com `parent = <KEY>`. A memória **não** enumera filhos.
- `grep 'cards:.*<KEY>'` responde **"o que temos sobre esse card/épico"** — e só conhece os cards que **têm plano** (os sem plano não aparecem). Não confunda com a árvore do Jira: a memória é um **cache do que a gente trabalhou**, não um espelho da hierarquia.

### Criar / atualizar

- **Plano de card:** ao começar a trabalhar num card, crie `memory/work/plans/card/<CARD-KEY>/plan.md` (`<CARD-KEY>` = a chave do Jira). Puxe o contexto do card (Jira) e escreva: objetivo, impedimentos, tarefas, links. Enquanto o card estiver aberto, **atualize esse mesmo arquivo** (não crie outro).
- **Sub-card:** cada card (o sub incluído) tem o seu próprio `plan.md`. Registre o **pai** numa linha `**Pai:** <CARD-KEY>` (no topo) **e** inclua **os dois** em `cards:` — assim `grep 'cards:.*<pai>'` acha o pai e os filhos de uma vez.
- **Conhecimento:** quando surgir um achado/receita **transversal** (não preso a um card), crie `memory/{work,personal}/conhecimento/<slug>.md` (slug em kebab-case, ex.: `auth-servico-x-stg.md`) — `work/` se citar trabalho, `personal/` se for genérico. **Na dúvida entre público e privado, PERGUNTE ao Dalton** — a resposta decide o bucket (`personal/` = público, `work/` = privado) **e** o `visibility`. Se já houver um sobre o tema, **atualize** em vez de duplicar.
- **Nunca** crie memória fora do `memory/` (nem no repo, nem no lugar antigo do Claude).
- **Frontmatter obrigatório** (nos dois): `name` (slug), `description` (1 linha), `type` (`plan`|`knowledge`), `visibility` (ver abaixo), `cards` (lista), `repos` (lista), `tags` (lista), `updated` (YYYY-MM-DD).
- **Na dúvida** entre *card-tied* (plano) e *conhecimento*: **pergunte** ao Dalton antes de criar.
- Ao **criar/atualizar**, mostre o **path** e o **conteúdo** ao Dalton (pra ele conferir).

### `visibility` (público × privado)
Campo do frontmatter que **declara a intenção** de um conhecimento. O **bucket manda** (é
o repo que decide o que é publicado), mas o campo permite marcar uma intenção diferente:

- `personal/` + `public` e `work/` + `private` → o normal.
- `work/` + `public` → 📤 **fila de promoção**: é genérico, pode ir pro público.
- `personal/` + `private` → ⚠️ **alerta**: algo privado no repo público.

Ao criar um conhecimento, **na dúvida, pergunte ao Dalton** — a resposta decide o bucket
**e** o campo. Divergência (campo ≠ bucket) é sempre **intenção de mover**, nunca uma
autorização pra publicar.

### Card × plano (sincronizar)

- O **plano local** (`memory/work/plans/card/<CARD-KEY>/plan.md`) é a **fonte da verdade**; o **card do Jira** é a **vista do time**.
- O plano tem **2 partes**: no **topo**, a parte **team-facing** (objetivo, impedimentos, decisões, tarefas, links); no **fim**, a parte **interna** (worktree, comandos locais, notas do agente).
- Quando o Dalton pedir *"atualize o card com o plano local"*, a **descrição do card** deve ficar **igual à parte team-facing do plano** (substituindo o que estava) — **não** um resumo.
- A parte **interna** fica **só no plano**; **nunca** vai pro card.
- Toda mudança relevante entra **primeiro no plano**; o card só é atualizado **sob pedido**. Não invente no card o que não está no plano.
