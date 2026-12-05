---
name: opencode-memory-system
description: Como funciona a memória do Dalton no opencode — memory/{personal,work}/{conhecimento,plans}/, frontmatter, regras de ler/criar/atualizar/sincronizar o plano com o card do Jira; e o versionamento em dois dotfiles (público × privado, buckets personal/work).
type: knowledge
visibility: public
repos: []
cards: []
tags: [opencode, memoria, agents, planos, conhecimento, meta, processo, dotfiles, publico-privado]
updated: 2026-12-04
---

# Sistema de memória do Dalton no opencode (meta)

## Onde fica
`~/.config/opencode/memory/` (dir real) com **buckets por visibilidade**:

- `memory/personal/` — bucket **público** (linkado do repo `~/.dotfiles`).
- `memory/work/` — bucket **privado** (linkado do repo `~/.dotfiles-work`).

Cada bucket tem os **3 lugares** (a convenção é a mesma dentro de cada um):

- `conhecimento/*.md` — **memórias globais** (receitas/achados transversais, sem dono de card).
- `plans/card/<CARD-KEY>/plan.md` — o **plano de execução** de cada card (1 pasta por card).
- `current.md` — as **frentes ativas** daquele bucket (ponteiro pro "onde paramos?"); **não** é acervo.

`conhecimento/` e `plans/` têm **frontmatter**: `name`, `description`, `type` (`plan`|`knowledge`), `cards`, `repos`, `tags`, `updated` — e, **só nos conhecimentos**, `visibility`. O `current.md` **não** tem frontmatter (só o cabeçalho e a linha `> Atualizado: <data>`).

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
    └── plans/card/<KEY>/...
```

Layout local (máquina de trabalho):
```
~/.config/opencode/
├── AGENTS.md        -> dotfiles/opencode/AGENTS.md
├── opencode.json    (local, por máquina)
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
- **`opencode.json`:** `instructions: ["~/.config/opencode/rules/*/*.md"]` (o porquê e o valor exato: ver `opencode-instructions-setup.md`).
- **Máquina pessoal:** só o `~/.dotfiles` → `rules/personal/` + `memory/personal/`.
  Setup completo sem o privado. Glob que não casa é **ignorado** (docs), então o
  **mesmo `opencode.json` serve nas duas máquinas** (o que é por máquina é o resto:
  MCP/provider, que citam endpoints internos).
- **dotbot:** **um `install.conf.yaml` por repo** — o público **nunca** cita o privado
  (senão quebra numa máquina sem ele). O público linka `AGENTS.md`, `rules/personal`,
  `memory/personal`; o privado linka `rules/work`, `memory/work`.
- **Regra de ouro:** o repo público é **porta de mão única** (fica no histórico) — na
  dúvida, o arquivo vai pro privado. O bucket `personal/` **é publicado** no push.
- **Nunca** guardar token/senha na memória (vai pro keyvault).

### Achados verificados
- **O `instructions` do opencode aceita glob aninhado.** Probe real: um arquivo em
  `rules.probe/sub/probe.md` virou instrução de verdade → `rules/*/*.md` funciona.
  (Sem isso, `rules/{personal,work}` não seria viável.)
- **O glob aninhado também atravessa symlink de diretório** (confirmado em produção):
  `rules/*/*.md` carrega `rules/personal/p-*.md` (symlink → `~/.dotfiles`) e
  `rules/work/w-*.md` (symlink → `~/.dotfiles-work`). O probe inicial só cobriu dir real.
- **`memory/conhecimento/` NÃO passa pelo config do opencode** — é convenção lida pelo
  **agente** com `glob`/`grep`, que suportam aninhamento nativamente. Só as `rules/`
  dependem de glob do opencode.
- **Sanitização:** o bucket `personal/` é limpo antes de virar público — sem nomes
  internos de sistemas, chaves de projeto nem identificadores de conta.

## Como o agente usa
**As regras operacionais vivem no `AGENTS.md`** (ele é injetado em toda sessão) — aqui
fica só o **porquê**:
- **Nada é injetado automaticamente** — só o **índice** (no `AGENTS.md`) entra no contexto; o conteúdo é lido **sob demanda**.
- **Busca barata:** `ls`/`glob` em `memory/*/plans/card/` (os nomes das pastas = os CARD-KEYs) e `grep` no frontmatter em `memory/*/conhecimento/`.
- **"Onde paramos?"** — lê os **dois** `current.md` (`memory/*/current.md`) e lista as frentes ativas de cada bucket (pessoal × trabalho).

## Onde mexer (manutenção deste sistema)
Quando for melhorar o memory system, o alvo depende do **tipo** de mudança:

> **Muda o que o agente DEVE FAZER** → `AGENTS.md` (normativo, injetado).
> **Muda o PORQUÊ / o desenho / a história** → **este doc** (descritivo, sob demanda).
> **É regra de um tema específico** → o arquivo em `rules/{personal,work}/` (o `AGENTS.md` só indexa).

| Melhoria | Onde mexe |
|---|---|
| Nova regra de um tema ("sempre rodar X antes de Y") | `rules/personal/p-NN-<tema>.md` **+ 1 linha** no índice do `AGENTS.md` |
| Mudar o **comportamento** da memória (perguntar antes de criar, `visibility` obrigatório) | `AGENTS.md` (seção `Memórias`) |
| Mudar a **estrutura/layout** (novo bucket, renomear `personal/`, mudar o glob) | **este doc** + `AGENTS.md` (caminhos) + `opencode.json` (glob) + os dois `install.conf.yaml` |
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
- **Planos para tarefas avulsas (não-card):** hoje um plano é sempre `memory/work/plans/card/<CARD-KEY>/` — preso a um card do Jira. Falta acomodar **planos do que não é card** (um projeto pessoal, um estudo, um experimento). Questões em aberto: **onde moram** (bucket `personal/`? um `plans/<slug>/` sem o nível `card/`?), **como fica o frontmatter** (o `cards:` vazio? um `slug`?), e o que muda no `AGENTS.md` (hoje diz "planos só existem no `work/`") e na hierarquia (hoje `parent = <CARD-KEY>`). O nome da pasta deixa de ser necessariamente um CARD-KEY.
- **Revisar as pastas `memory/` antigas** (resquício do Claude Code, fora deste acervo) — podem ter planos e conhecimentos importantes. A lista está no doc de acervo (privado).

## Histórico
- **2026-11-30 — migração do acervo:** o acervo antigo (Claude Code, por projeto) foi **copiado** pra cá: 24 planos + 13 conhecimentos, com frontmatter novo; as pastas originais foram arquivadas (`.tar.gz` em `~/Documents/`) e aposentadas. Ficaram de fora as `feedback_*`/`MEMORY.md` (viraram regras/índices) e os arquivos efêmeros.
- **2026-12-04 — dois repos + buckets `personal/work`:** `AGENTS.md` + regras sanitizadas no público (`a2637b1`, `1444baf`, `f365259`); layout migrado (`0c51661`).
- **2026-12-04 — key como identidade das regras:** o `H1` e as referências passaram a usar o key (`# p-NN.` / `# w-NN.`; cita-se `(p-01)`, `(w-02)`), nunca "regra N"; as regras de trabalho foram renumeradas pra começar em `01` (`w-01`/`w-02`).
- **2026-12-04 — `current.md` (frentes ativas):** cada bucket ganhou um `current.md` com as frentes ativas; o agente lê os **dois** no "o que temos pra fazer?/onde paramos?" e mantém o do bucket relevante atualizado. Fecha o débito "Onde paramos?".
- *A premissa antiga — "o `~/.config/opencode/` é versionado" — **não** vale mais: hoje é versionado em pedaços (público × privado).*

## Retomar / descobrir a sessão (backup)
- **Sessão que criou e validou este sistema:** **`ses_e2aeb98efffeRvU9oVOANxQGYg`** → retomar com `opencode -s ses_e2aeb98efffeRvU9oVOANxQGYg`.
  - **Por quê:** se uma sessão **nova** não conseguir continuar o memory system, dá pra **voltar** nesta pelo ID. (O Dalton prefere **sempre abrir sessão nova** — estressa/testa o sistema.)
- **Como descobrir o ID/pasta de qualquer sessão:** a env **`OPENCODE_SESSION_ID`** (`echo $OPENCODE_SESSION_ID`); o resto (dir, título, datas) está no SQLite `~/.local/share/opencode/opencode.db`, tabela **`session_v2`** — ler com o módulo **`sqlite3` do Python** (o CLI `sqlite3` **não** está instalado).
- **`-s` funciona de QUALQUER pasta** (provado 2026-11-30): a sessão é achada **globalmente pelo ID** — o `opencode session list` é **escopado ao projeto** (não acha sessão de outro projeto), mas `-s`/`session export` acham por ID. E a sessão **mantém o próprio `directory`**: continuar de outra pasta roda no dir **da sessão**, não no dir de onde você lançou.
