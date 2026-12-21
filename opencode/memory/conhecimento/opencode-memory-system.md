---
name: opencode-memory-system
description: Como funciona a memória do Dalton no opencode — memory/{personal,work}/{conhecimento,ideias,watches,daily,plans}/, frontmatter, tipos (card/projeto/ideia/watch/daily), regras de ler/criar/atualizar/sincronizar o plano com o card do Jira; e o versionamento em dois dotfiles (público × privado, buckets personal/work).
type: knowledge
visibility: public
repos: []
cards: []
tags: [opencode, memoria, agents, planos, projetos, ideias, watches, daily, skills, conhecimento, meta, processo, dotfiles, publico-privado]
updated: 2026-12-21
---

# Sistema de memória do Dalton no opencode (meta)

## Onde fica
`~/.config/opencode/memory/` (dir real) com **buckets por visibilidade**:

- `memory/personal/` — bucket **público** (linkado do repo `~/.dotfiles`).
- `memory/work/` — bucket **privado** (linkado do repo `~/.dotfiles-work`).

Cada bucket tem os **lugares** (a convenção é a mesma dentro de cada um):

- `conhecimento/*.md` — **memórias globais** (receitas/achados transversais, sem dono de card).
- `plans/card/<CARD-KEY>.md` — o **plano de execução** de cada card (**1 arquivo** por card, igual ao projeto).
- `plans/projeto/<slug>.md` — o **plano de execução** de um projeto (não-card); **1 arquivo** por projeto.
- `ideias/<slug>.md` — **inbox**: ideia que ainda não é tarefa nem projeto; **1 arquivo** por ideia.
- `watches/<slug>.md` — **ponteiro** pra item externo acompanhado (thread do Slack, PR, issue, Jira, página); **1 arquivo** por watch.
- `daily/<YYYY-MM-DD>.md` — o **registro do dia** (log **datado**): o que foi feito. É **síntese derivada** (a fonte é o plano/PR) — serve pra resgatar "o que fiz no dia X" e resumir uma semana; **1 arquivo por dia**, **sob demanda** (**buracos são ok** — dias sem daily simplesmente não têm arquivo).
- `current.md` — as **frentes ativas** daquele bucket (ponteiro pro "onde paramos?"); **não** é acervo.

> **Arquivos de apoio** (script, payload, patch) de uma memória vão numa pasta de **mesmo slug ao lado** do `.md` — vale para **todos** os tipos, inclusive o plano de card: `plans/card/<KEY>.md` **+** `plans/card/<KEY>/`. **Só texto, pequeno e não-secreto**: binário, log, captura e backup ficam num **dir estável do usuário** (`~/e2e-<fluxo>/`), fora do repo. Regra: `p-14`.

`conhecimento/`, `plans/`, `ideias/`, `watches/` e `daily/` têm **frontmatter**: `name`, `description`, `type` (`plan`|`knowledge`|`idea`|`watch`|`daily`), `cards`, `repos`, `tags`, `updated`; **planos não-card** têm também `status` (`ativo`|`pausado`|`concluido`|`abandonado`); **watches** têm `kind`, `status` (`ativo`|`arquivado`), `url`, `last_checked`, `last_seen_ts` (por `kind`) e as **âncoras do `kind`**; **só os conhecimentos** têm `visibility`. O `current.md` **não** tem frontmatter (só o cabeçalho e a linha `> Atualizado: <data>`).

### Campos do frontmatter

| Campo | `knowledge` | `plan` (card) | `plan` (projeto) | `idea` | `watch` | `daily` |
|---|---|---|---|---|---|---|
| `name` | obrigatório | obrigatório | obrigatório | obrigatório | obrigatório | obrigatório |
| `description` | obrigatório | obrigatório | obrigatório | obrigatório | obrigatório | obrigatório |
| `type` | `knowledge` | `plan` | `plan` | `idea` | `watch` | `daily` |
| `cards` | `[]` | `[<KEY>]` | `[]` | `[]` | `[]` | `[]` |
| `repos` | `[]` | `[]` | `[]` | `[]` | `[]` | `[]` |
| `tags` | `[...]` | `[...]` | `[...]` | `[...]` | `[...]` | `[...]` |
| `updated` | `YYYY-MM-DD` | `YYYY-MM-DD` | `YYYY-MM-DD` | `YYYY-MM-DD` | `YYYY-MM-DD` | `YYYY-MM-DD` |
| `status` | — | — | **obrigatório** | — | **obrigatório** | — |
| `visibility` | **obrigatório** | — | — | — | — | — |
| `kind` | — | — | — | — | **obrigatório** | — |
| `url` | — | — | — | — | **obrigatório** | — |
| `last_seen_ts` | — | — | — | — | **por `kind`** | — |
| `last_checked` | — | — | — | — | **obrigatório** | — |
| âncoras do `kind` | — | — | — | — | **por `kind`** | — |

- **`name` = slug = nome do arquivo** (sem extensão) — não existe campo `slug` separado (duplicar convida à divergência).
- **`cards` é obrigatório mesmo vazio** nos não-card: é o que mantém `grep 'cards:.*<KEY>'` funcionando com um schema só.
- **`status`** ∈ `ativo`|`pausado`|`concluido`|`abandonado` (planos) · `ativo`|`arquivado` (watches); card **não** tem (o Jira é a fonte).
- **`watch`** (`kind`, `url`, `last_checked`, `last_seen_ts`, âncoras): `kind` ∈ `slack-thread`|`github-pr`|`github-issue`|`jira`|`generic`; âncoras por `kind` (`slack: {channel_id, thread_ts}`, `repo`+`number`, `key`); **dois tempos** — `last_seen_ts` = âncora do último item **visto** (por `kind`; ausente no `generic`) e `last_checked` = quando olhei por último (ISO). Ver `## watches/`.
- **`visibility`** só em conhecimento (fila de promoção). Plano e ideia não têm: **a visibilidade é o bucket** — o que é privado vai pro `work/`.

### Exemplos

**Conhecimento** (`conhecimento/<slug>.md`):

```yaml
---
name: opencode-instructions-setup
description: Como o opencode carrega as regras e o AGENTS.md num setup novo.
type: knowledge
visibility: public
repos: []
cards: []
tags: [opencode, config, instructions, setup]
updated: 2026-12-04
---
```

**Plano de card** (`plans/card/<CARD-KEY>.md`) — sem `status` (o Jira tem) e sem `visibility`:

```yaml
---
name: PROJ-123
description: Um plano por card, com a parte team-facing e a parte interna.
type: plan
cards: [PROJ-123]
repos: [servico-x]
tags: [temporal, migracao]
updated: 2026-12-06
---
```

Sub-card: `cards: [PROJ-123, PROJ-456]` e a linha `**Pai:** PROJ-123` no corpo.

**Plano de projeto** (`plans/projeto/<slug>.md`) — ganha `status`:

```yaml
---
name: memory-system-tipos-de-plano
description: Acomodar projeto e ideia como tipos de memória, além do card.
type: plan
cards: []
repos: [dotfiles]
tags: [opencode, memoria, meta]
updated: 2026-12-06
status: ativo
---
```

**Ideia** (`ideias/<slug>.md`) — sem `status`; o corpo é mínimo (o que é / por que pode valer / gatilho pra retomar), sem tarefas nem próximo passo:

```yaml
---
name: memory-system-tipos-de-plano
description: Ideia de abrir tipos de plano além do card (projeto, ideia, task).
type: idea
cards: []
repos: [dotfiles]
tags: [opencode, memoria]
updated: 2026-12-06
---
```

**Watch** (`watches/<slug>.md`) — `kind` + `url` + **dois tempos** (`last_seen_ts`, `last_checked`) + âncoras do `kind`; `status` `ativo`|`arquivado`:

```yaml
---
name: migracao-app-x-aws
description: Migração da app X para AWS (decisões de infra).
type: watch
kind: slack-thread
status: ativo
cards: []
repos: [app-x]
tags: [slack, migracao, aws]
updated: 2026-12-07
last_seen_ts: "1795530847.319919"
last_checked: 2026-12-07T10:59:00-03:00
slack: { channel_id: C0B2N0D38V8, thread_ts: "1795530847.319919" }
url: https://stonepgto.slack.com/archives/C0B2N0D38V8/p1795530847319919
---
```

### Classes × tipos

São **duas classes** de acervo (`knowledge`, `plan`) mais o **inbox** (`idea`) e os **ponteiros** (`watch`):

| `type` | Onde | Tem execução? | Identidade |
|---|---|---|---|
| `knowledge` | `conhecimento/<slug>.md` | não (referência durável) | slug |
| `plan` (card) | `plans/card/<CARD-KEY>.md` | sim | CARD-KEY do Jira |
| `plan` (projeto) | `plans/projeto/<slug>.md` | sim | slug |
| `idea` | `ideias/<slug>.md` | **não** | slug |
| `watch` | `watches/<slug>.md` | **não** (ponteiro pra item externo) | slug |
| `daily` | `daily/<YYYY-MM-DD>.md` | **não** (log **datado**) | a data |

- **Discriminador card × projeto × ideia × watch × daily:** card tem Jira; projeto é comprometido e tem próximo passo; ideia **não** é comprometida e não tem execução; watch é **ponteiro** pra algo externo que se acompanha (não é trabalho meu); **daily** é **registro datado** — o eixo é a **data**, e o conteúdo é **síntese** do dia (não é frente nem acervo).
- **Ideia não é plano** — por isso mora fora de `plans/` e **não** entra no `current.md` como frente. Promover é `mv` de um arquivo só: `ideias/x.md` → `plans/projeto/x.md`, trocando `type: idea` → `type: plan` e somando `status`.
- **Projeto é arquivo, não pasta** — o plano de um projeto é um documento, e material extra vai pra `conhecimento/` (ou pro futuro `decisao`), não pra irmãos do plano. Isso mantém o lookup em `ls plans/projeto/`.

## `visibility` (público × privado)
Campo do frontmatter que registra a **intenção** de um conhecimento. O **bucket manda** —
é o repo (o symlink) que decide o que é publicado — e o campo só diz se aquele
conhecimento **pretende** morar do outro lado.

Ele existe pra permitir marcar um genérico que **ainda** está no `work/` sem precisar
movê-lo — a **fila de promoção**:

```sh
grep -rl 'visibility: public' memory/work/conhecimento/
```

No sentido oposto, um `personal/` com `private` seria um **alerta** (privado no repo
público). A checagem é por **convenção** (sem hook).

> **A regra** (os valores e o que fazer na criação) vive no `AGENTS.md`; aqui fica o porquê.

## Versionamento — público × privado
Dois repos dotfiles com **estrutura idêntica**; a visibilidade fica **no symlink local**,
não dentro do repo:

| Repo | Papel | Conteúdo |
|---|---|---|
| `~/.dotfiles` | **público** (GitHub) | `opencode/AGENTS.md` + `opencode/rules/` + `opencode/memory/` |
| `~/.dotfiles-work` | **privado** | `opencode/rules/` + `opencode/memory/` |

Os dois repos têm a **mesma árvore**:
```
opencode/
├── AGENTS.md          (só no público)
├── rules/*.md
└── memory/
    ├── conhecimento/*.md
    ├── ideias/<slug>.md
    ├── watches/<slug>.md
    ├── daily/<YYYY-MM-DD>.md
    ├── plans/card/<KEY>.md
    ├── plans/card/<KEY>/     (arquivos de apoio, quando houver)
    ├── plans/projeto/<slug>.md
    └── current.md
```

Layout local (máquina de trabalho):
```
~/.config/opencode/
├── AGENTS.md        -> dotfiles/opencode/AGENTS.md
├── opencode.json(c) (local, por máquina; .json ou .jsonc)
├── rules/                      (dir real)
│   ├── personal/    -> dotfiles/opencode/rules/
│   └── work/        -> dotfiles-work/opencode/rules/
└── memory/                     (dir real)
    ├── personal/    -> dotfiles/opencode/memory/
    └── work/        -> dotfiles-work/opencode/memory/
```

- **Prefixos das regras:** `p-` nas **pessoais** (público), `w-` nas de **trabalho**
  (privado). A numeração é **independente por bucket** (cada um começa em `01`), então o
  que identifica uma regra é o **key** (`p-01`, `w-02`) — e é ele que o `H1` e as
  referências usam (norma no `AGENTS.md`).
- **`opencode.json(c)`:** `instructions: ["~/.config/opencode/rules/*/*.md"]` (o porquê, o formato do arquivo e o valor exato: ver `opencode-instructions-setup.md`).
- **Máquina pessoal:** só o `~/.dotfiles` → `rules/personal/` + `memory/personal/`.
  Setup completo sem o privado. Glob que não casa é **ignorado** (docs), então o
  **mesmo `opencode.json(c)` serve nas duas máquinas** (o que é por máquina é o resto:
  MCP/provider, que citam endpoints internos).
- **dotbot:** **um `install.conf.yaml` por repo** — o público **nunca** cita o privado
  (senão quebra numa máquina sem ele). O público linka `AGENTS.md`, `rules/personal`,
  `memory/personal`; o privado linka `rules/work`, `memory/work`.
- **Regra de ouro:** o repo público é **porta de mão única** (fica no histórico) — na
  dúvida, o arquivo vai pro privado. O bucket `personal/` **é publicado** no push.
- **Nunca** guardar token/senha na memória (vai pro keyvault).

### Achados verificados
- **O `instructions` do opencode aceita glob aninhado — mas só resolve relativo ao
  workspace, não ao config.** Probe real: um arquivo em `rules.probe/sub/probe.md` virou
  instrução de verdade → `rules/*/*.md` funciona **quando o workspace é o próprio
  `~/.config/opencode`**. Em qualquer outro workspace (sessão em `~` ou dentro de um
  repo) o glob casa nada e é **ignorado em silêncio**; por isso o valor tem que ser
  `~/.config/opencode/rules/*/*.md`. Custou as regras não carregarem até 2026-12-06.
  (Sem o glob aninhado, `rules/{personal,work}` não seria viável.)
- **O glob aninhado também atravessa symlink de diretório** (confirmado em produção, com
  o valor `~/...`): carrega `rules/personal/p-*.md` (symlink → `~/.dotfiles`) e
  `rules/work/w-*.md` (symlink → `~/.dotfiles-work`). O probe inicial só cobriu dir real.
- **`memory/conhecimento/` NÃO passa pelo config do opencode** — é convenção lida pelo
  **agente** com `glob`/`grep`, que suportam aninhamento nativamente. Só as `rules/`
  dependem de glob do opencode.
- **Sanitização:** o bucket `personal/` é limpo antes de virar público — sem nomes
  internos de sistemas, chaves de projeto nem identificadores de conta.
- **Artefato citado pela memória NÃO mora no `/tmp`** — `/tmp` é limpo no boot, então o ponteiro
  vira link quebrado. **Regra completa: `p-14`.** Achado em 2026-12-07: uma receita de E2E **já
  avisava** ("não usar `/tmp`") e mesmo assim havia ponteiros; e num plano de card os artefatos
  **já tinham sumido** (schema de payload, scripts de E2E) — o conhecimento se perdeu.

## Skills (e agentes) versionados

Além de regras e memória, as **skills** do opencode também vivem nos dotfiles, com o mesmo split personal × work:

```
~/.dotfiles/opencode/skills/<id>/SKILL.md        (personal, público)
~/.dotfiles-work/opencode/skills/<id>/SKILL.md    (work, privado)

~/.config/opencode/skills/personal -> ~/.dotfiles/opencode/skills
~/.config/opencode/skills/work     -> ~/.dotfiles-work/opencode/skills
```

- O **ID** da skill é a **pasta que contém o `SKILL.md`** (`.../work/<id>/SKILL.md` → `<id>`) — o `personal/`/`work/` **não** entra no ID.
- **Verificado (2026-12-07):** o opencode descobre skills **através do symlink** e **recursivamente** — carreguei `keyvault-secret-migrator` pelo ID e o base dir veio como `.../skills/work/keyvault-secret-migrator`.
- **Regra de ouro — verificado (2026-12-21): skill nova só aparece depois de REINICIAR o opencode.** O scan das skills acontece no **boot do processo**; o watcher só se inscreve nos `SKILL.md` que já existiam nesse boot (log: `watcher subscribe path=.../<skill>/SKILL.md`) e não percebe uma pasta nova criada depois dentro do symlink `skills/work/`. Sessão nova aberta no **mesmo processo** reusa a lista em cache (no banco `opencode.db`: `instruction_state` → `core/skill-guidance` → `instruction_blob` já com as 11 skills antigas, sem a nova) — a skill não entra no `available_skills` e o agente nem tenta carregá-la; sintoma real: a sessão foi fazer a tarefa por outro caminho (API do Temporal) e **não** era problema de descrição/gatilho. **Fix:** fechar e reabrir o opencode; conferir numa sessão nova que o `<id>` entrou na lista de skills.
- Arquivos de apoio (`scripts/`, `references/`) moram **dentro** da pasta da skill (também versionados) — ex.: a skill `keyvault-secret-migrator` leva o `scripts/check-secret-keyvault.zsh`.
- Primeira skill: **`keyvault-secret-migrator`** (work) — porta do agente homônimo do Claude (`~/.claude/agents/`).

> **Agentes:** ainda **não** versionados — fazer quando houver caso (ver `## Futuro`). Diferente da skill (instruções carregadas sob demanda pelo agente principal), um **agente** é um **perfil** (modelo/permissões/modo) que roda como sessão própria (primário ou subagente). O análogo seria `~/.config/opencode/agents/{personal,work}/`.

## Como o agente usa
**As regras operacionais vivem no `AGENTS.md`** (ele é injetado em toda sessão) — aqui
fica só o **porquê**:
- **Nada é injetado automaticamente** — só o **índice** (no `AGENTS.md`) entra no contexto; o conteúdo é lido **sob demanda**.
- **Busca barata:** `ls`/`glob` em `memory/*/plans/card/` (nomes das pastas = CARD-KEYs), `memory/*/plans/projeto/`, `memory/*/ideias/` e `memory/*/watches/` (nomes dos arquivos = slugs), e `grep` no frontmatter em `memory/*/conhecimento/`.
- **"Onde paramos?"** — lê os **dois** `current.md` (`memory/*/current.md`) e lista as frentes ativas de cada bucket (pessoal × trabalho).

## `current.md` — as frentes ativas

O `current.md` na raiz de cada bucket lista as **frentes ativas** (card ou projeto; **ideia
não é frente**). O **formato do item é fixo** — pra sair sempre igual — e vive no `AGENTS.md`
(seção "Frentes ativas"); aqui fica só o **porquê**: um formato estável é o que deixa o agente
**ler e reportar as duas frentes** (pessoal × trabalho) sem adivinhar campo.

## `watches/` — itens externos acompanhados

Um `watch` é um **ponteiro curado** pra algo externo (thread do Slack, PR, issue, Jira,
página) que se quer **acompanhar**: `type: watch`, com `kind`, `url`, as **âncoras do
`kind`** e **dois tempos** (`last_seen_ts`, `last_checked`). O agente responde o pedido lendo o
`.md` e, pro conteúdo, usando a **integração do `kind`** (Slack/GitHub/Jira) — **sem o MCP
disponível, avisa e devolve só o `url`** (a regra vive na `p-13`).

**Kinds:** `slack-thread` (`slack.channel_id`+`slack.thread_ts`), `slack-channel`
(`slack.channel_id`; `last_seen_ts` = ts da última mensagem vista), `github-pr`/`github-issue`
(`repo`+`number`), `jira` (`key`), `generic` (só `url`). `kind` é string livre — novos kinds
não mudam o schema.

### Dois tempos: `last_seen_ts` × `last_checked`

São conceitos **diferentes**, e um campo só gerava bug:

- **`last_seen_ts`** = âncora do **último item visto** (o que já foi lido) → responde **"teve novas?"** (o que veio depois). Formato por `kind` (no `slack-thread`, o ts do Slack, que vai direto no `oldest` do `slack_read_thread`); **ausente no `generic`** (não há conteúdo pra "novas").
- **`last_checked`** = quando o agente **olhou por último** (ISO) → responde **"não vejo há >N dias"**.

Por que separar: uma thread **movimentada que você nunca abre** tem `last_seen_ts` recente (não alertaria no filtro de negligência), mas `last_checked` velho (alerta); e uma thread **quieta** tem `last_seen_ts` velho (falso alarme) mas `last_checked` recente. Um campo só acertaria uma pergunta e erraria a outra.

### Decisão: `flat` (não shard por `kind/` nem por ano)

`watches/<slug>.md` **flat**, com `kind` no frontmatter — **não** `watches/<kind>/<slug>.md`.

- O que identifica é o **frontmatter** (o agente já busca por `grep`), não a pasta.
- O filesystem aguenta tranquilo (ext4 com `dir_index` escala a ~10⁵–10⁶ arquivos/dir); o
  custo real é a **saída de `ls`/`glob`** poluir o contexto — e watches são **dezenas**.
- **Escape hatch** (se um dia passar de algumas centenas): shardar por `kind/` ou por ano —
  migração trivial (`mv`). Anotado no `## Futuro`.

## `daily/` — o registro do dia

`daily/<YYYY-MM-DD>.md` é o **log datado** do bucket: **síntese derivada** do que foi feito no
dia. O eixo é a **data** (diferente de `conhecimento/`, que é atemporal). Serve pra **resgatar
"o que fiz no dia X"** e **resumir uma semana** (ler os `daily/*.md` do intervalo).

- **Sob demanda, com buracos:** cria quando pedido; dias sem daily simplesmente não têm arquivo.
- **Não é fonte da verdade:** o detalhe vive no plano (`plans/card/<KEY>.md`), no PR e no watch — o
  daily é a **síntese**; se divergir, vale o plano.
- **Ponteiros:** cada item fecha com um bloco **"Ponteiros"** — o plano e os links (PRs/thread/watch) —
  pra o daily ser um **índice navegável** do dia (ler o resumo e saltar pro detalhe), sem repetir o
  conteúdo do plano.
- **Bucket:** daily de trabalho → `work/` (tem Jira/nome interno; links internos são ok no privado). Num
  daily de `personal/` (público) os links passariam pela **sanitização**. **Sem o bucket `work/`**
  (máquina sem o repo privado — o link nem existe, `## Versionamento`): **não** gravar em silêncio;
  avisar que o bucket não está montado e **perguntar** (`p-15`).
- **Origem:** criado em 2026-12-09 (ver Histórico); avaliou-se uma categoria genérica `journal/`, mas
  optou-se por `daily/` até aparecer o **2º tipo datado**.

## Onde mexer (manutenção deste sistema)
Quando for melhorar o memory system, o alvo depende do **tipo** de mudança:

> **Muda o que o agente DEVE FAZER** → `AGENTS.md` (normativo, injetado).
> **Muda o PORQUÊ / o desenho / a história** → **este doc** (descritivo, sob demanda).
> **É regra de um tema específico** → o arquivo em `rules/{personal,work}/` (o `AGENTS.md` só indexa).

| Melhoria | Onde mexe |
|---|---|
| Nova regra de um tema ("sempre rodar X antes de Y") | `rules/personal/p-NN-<tema>.md` **+ 1 linha** no índice do `AGENTS.md` |
| Mudar o **comportamento** da memória (perguntar antes de criar, `visibility` obrigatório) | `AGENTS.md` (seção `Memórias`) |
| Mudar a **estrutura/layout** (novo bucket, renomear `personal/`, mudar o glob) | **este doc** + `AGENTS.md` (caminhos) + `opencode.json(c)` (glob) + os dois `install.conf.yaml` |
| Novo **campo** no frontmatter | `AGENTS.md` (a lista) + **este doc** (a explicação) |
| Documentar o **porquê**, histórico, achados | **este doc** |
| Mexer no **`current.md`** (frentes ativas) | `AGENTS.md` (regra) + **este doc** (desenho) + o `current.md` de cada bucket |

**A disciplina que evita a "quebra":** quando a mudança toca os dois, o **enunciado
normativo mora num lugar só** (`AGENTS.md`); este doc **explica**, não repete a regra.

## Por que assim
- **Independe do path do código** — fim do resquício do Claude Code (que era por projeto, `~/.claude/projects/<path>/memory`).
- **Consultável de qualquer sessão**, sem **engordar** o contexto (nada é injetado; busca-se quando precisa).
- **Buckets por visibilidade** — o mesmo sistema serve a máquina pessoal e a de trabalho, e o que é privado nunca vaza pro público.

## Futuro (a fazer)
- **Tipos `task` / `decisao` / `estudo`:** ficaram de fora de propósito. `task` = comprometido sem Jira, menor que um projeto; a diferença pra `ideia` é só comprometimento, então só vale se o atrito aparecer. `decisao` (ADR: contexto → opções → decisão → consequências; registro, não plano) é o candidato de maior valor. `estudo` = plano com progresso. **Só criar quando houver dor** — cada tipo custa 1 template + 1 linha no `AGENTS.md`.
- **Revisar as pastas `memory/` antigas** (resquício do Claude Code, fora deste acervo) — podem ter planos e conhecimentos importantes. A lista está no doc de acervo (privado).
- **Shard dos `watches/` se crescer:** hoje é `flat`; se passar de ~algumas centenas de arquivos, shardar por `kind/` ou por ano. Decisão e porquê: `## watches/` acima.
- **Agentes versionados:** portar/versionar **agentes** do opencode nos dotfiles (`opencode/agents/{personal,work}/` + symlinks `~/.config/opencode/agents/{personal,work}`), **quando aparecer um caso** que peça perfil próprio (modelo/permissões/modo) ou **subagente isolado** — não só instruções (isso já é skill). Verificar se a descoberta recursa/atravessa symlink (como fizemos com skills e rules).

## Histórico
- **2026-11-30 — migração do acervo:** o acervo antigo (Claude Code, por projeto) foi **copiado** pra cá: 24 planos + 13 conhecimentos, com frontmatter novo; as pastas originais foram arquivadas (`.tar.gz` em `~/Documents/`) e aposentadas. Ficaram de fora as `feedback_*`/`MEMORY.md` (viraram regras/índices) e os arquivos efêmeros.
- **2026-12-04 — dois repos + buckets `personal/work`:** `AGENTS.md` + regras sanitizadas no público (`a2637b1`, `1444baf`, `f365259`); layout migrado (`0c51661`).
- **2026-12-04 — key como identidade das regras:** o `H1` e as referências passaram a usar o key (`# p-NN.` / `# w-NN.`; cita-se `(p-01)`, `(w-02)`), nunca "regra N"; as regras de trabalho foram renumeradas pra começar em `01` (`w-01`/`w-02`).
- **2026-12-04 — `current.md` (frentes ativas):** cada bucket ganhou um `current.md` com as frentes ativas; o agente lê os **dois** no "o que temos pra fazer?/onde paramos?" e mantém o do bucket relevante atualizado. Fecha o débito "Onde paramos?".
- **2026-12-06 — tipos `projeto` e `ideia`:** `plans/projeto/<slug>.md` (plano de projeto, arquivo único) e `ideias/<slug>.md` (inbox, `type: idea`). O card segue como pasta até a migração (débito no `## Futuro`); `task`/`decisao`/`estudo` ficaram pra depois.
- **2026-12-06 — `instructions` com path relativo não carregava as regras:** o config tinha `"rules/*/*.md"`, que o opencode resolve a partir do **workspace** (não do config) e ignora em silêncio fora do `~/.config/opencode`. Corrigido para `"~/.config/opencode/rules/*/*.md"`; as 12 regras voltaram a entrar. Config pode ser `.json` ou `.jsonc`.
- **2026-12-07 — `plans/card/` vira arquivo (débito do `## Futuro` fechado):** o plano de card passou de `plans/card/<KEY>/plan.md` para `plans/card/<KEY>.md` **+** `plans/card/<KEY>/` (arquivos de apoio) — a mesma forma do projeto e dos demais tipos, e a `p-14` deixou de ter caso especial. 21 planos migrados; **4 pastas tinham só artefatos** (review de PR, e2e results) **sem `plan.md`** e ficaram como container. Referências atualizadas no `AGENTS.md` (4 lugares), nos dois `current.md`, no doc e na `p-14`.
- **2026-12-07 — tipo `watch`:** `watches/<slug>.md` pra **acompanhar itens externos** (thread do Slack, PR, issue, Jira, página) — `kind`, `url`, âncoras do `kind` e **dois tempos** (`last_seen_ts` = último item visto, por `kind`; `last_checked` = quando olhei); `flat` (escape hatch de shard no `## Futuro`). Kinds iniciais: `slack-thread`, `github-pr`, `github-issue`, `jira`, `generic`.
- **2026-12-07 — skills versionadas:** `opencode/skills/{personal,work}/` + symlinks `~/.config/opencode/skills/{personal,work}`; primeira skill **`keyvault-secret-migrator`** (work, porta do agente do Claude). Descoberta via symlink/recursão **verificada**. **Agentes** ficam pro futuro.
- **2026-12-09 — tipo `daily`:** `daily/<YYYY-MM-DD>.md` pra **registrar o dia** (log **datado**, **síntese derivada**) — resgatar "o que fiz no dia X" e resumir uma semana. `type: daily`, **1 arquivo por dia**, **sob demanda** (**buracos ok**). Avaliou-se uma categoria genérica `journal/` (vários tipos datados, ex. `decisao`), mas optou-se por **`daily/` específico** por ora — promover a `journal/` quando aparecer o **2º tipo datado**.
- *A premissa antiga — "o `~/.config/opencode/` é versionado" — **não** vale mais: hoje é versionado em pedaços (público × privado).*

## Retomar / descobrir a sessão (backup)
- **Sessão que criou e validou este sistema:** **`ses_e2aeb98efffeRvU9oVOANxQGYg`** → retomar com `opencode -s ses_e2aeb98efffeRvU9oVOANxQGYg`.
  - **Por quê:** se uma sessão **nova** não conseguir continuar o memory system, dá pra **voltar** nesta pelo ID. (O Dalton prefere **sempre abrir sessão nova** — estressa/testa o sistema.)
- **Como descobrir o ID/pasta de qualquer sessão:** a env **`OPENCODE_SESSION_ID`** (`echo $OPENCODE_SESSION_ID`); o resto (dir, título, datas) está no SQLite `~/.local/share/opencode/opencode.db`, tabela **`session_v2`** — ler com o módulo **`sqlite3` do Python** (o CLI `sqlite3` **não** está instalado).
- **`-s` funciona de QUALQUER pasta** (provado 2026-11-30): a sessão é achada **globalmente pelo ID** — o `opencode session list` é **escopado ao projeto** (não acha sessão de outro projeto), mas `-s`/`session export` acham por ID. E a sessão **mantém o próprio `directory`**: continuar de outra pasta roda no dir **da sessão**, não no dir de onde você lançou.
