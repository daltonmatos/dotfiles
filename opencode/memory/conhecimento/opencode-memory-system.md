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

Cada bucket tem os **2 lugares** (a convenção é a mesma dentro de cada um):

- `conhecimento/*.md` — **memórias globais** (receitas/achados transversais, sem dono de card).
- `plans/card/<CARD-KEY>/plan.md` — o **plano de execução** de cada card (1 pasta por card).

Tudo com **frontmatter**: `name`, `description`, `type` (`plan`|`knowledge`), `visibility`, `cards`, `repos`, `tags`, `updated`.

## `visibility` (público × privado)
Campo do frontmatter que **declara a intenção** de um conhecimento. O **bucket manda** —
é o repo (o symlink) que decide o que é publicado — mas o campo permite marcar uma
intenção diferente:

| Bucket | `visibility` | Significado |
|---|---|---|
| `personal/` | `public` | normal (o esperado) |
| `personal/` | `private` | ⚠️ **alerta** — privado no repo público |
| `work/` | `private` | normal (o esperado) |
| `work/` | `public` | 📤 **fila de promoção** — genérico, pode ir pro público |

- **Na criação**, o agente **pergunta ao Dalton** quando houver dúvida entre público e
  privado — a resposta decide o **bucket** e o campo (então o campo nasce igual ao path).
- **Divergência** (campo ≠ bucket) é sempre **intenção de mover**, nunca autorização pra
  publicar. Um `grep -rl 'visibility: public' memory/work/conhecimento/` é a fila de
  promoção.
- A checagem é por **convenção** (sem hook): o agente aplica ao criar/atualizar.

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
  (privado) — evita colisão de número entre os dois buckets.
- **`opencode.json`:** `instructions: ["~/.config/opencode/rules/*/*.md"]`.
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

## Como o agente usa (a regra vive no `AGENTS.md`)
- **Nada é injetado automaticamente** — só o **índice** (no `AGENTS.md`) entra no contexto; o conteúdo é lido **sob demanda**.
- **Ler barato:** `ls`/`glob` em `memory/*/plans/card/` (os **nomes das pastas = os CARD-KEYs**); `grep` no **frontmatter** em `memory/*/conhecimento/`.
- **Criar/atualizar:** plano ao começar um card (e **atualiza o mesmo** enquanto ele estiver aberto); conhecimento p/ achado **transversal** (não duplica). **Na dúvida** entre card-tied e conhecimento → **perguntar**.
- **Sincronizar card × plano:** o **plano** é a **fonte da verdade**; o **card** é a **vista do time**. O plano tem **2 partes** (team-facing no topo; interna no fim). **Sob pedido**, a descrição do card fica **igual à parte team-facing** (não um resumo).

## Hierarquia (Pai × `cards:`)
- **Regra:** o plano de um sub-card registra `**Pai:** <KEY>` (1ª linha do corpo, logo após o frontmatter) **e** `cards: [<sub>, <pai>]`. Assim `grep 'cards:.*<pai>'` acha o pai e os filhos.
- **Aplicado em todos os `.md` da pasta do card** (o `plan.md` e os anexos), não só no `plan.md`.
- ⚠️ **Gap conhecido (e aceito):** o frontmatter só guarda o **pai direto** — não dá pra enumerar todos os filhos pela memória (só os diretos, e só os que **têm plano**).
- **Regra:** **hierarquia** (quem é filho de quem, "o que falta") → a fonte é o **Jira** (`parent = <KEY>`); a memória só responde **"o que temos"**. Não duplicar a árvore no frontmatter (envelhece).

## Por que assim
- **Independe do path do código** — fim do resquício do Claude Code (que era por projeto, `~/.claude/projects/<path>/memory`).
- **Consultável de qualquer sessão**, sem **engordar** o contexto (nada é injetado; busca-se quando precisa).
- **Buckets por visibilidade** — o mesmo sistema serve a máquina pessoal e a de trabalho, e o que é privado nunca vaza pro público.

## Futuro (a fazer)
- **Registrar o trabalho em andamento** para poder perguntar *"Onde paramos?"* e o agente saber onde o Dalton estava na **última sessão**. Rascunho: um `memory/current/` (ou um `memory/current.md`) com a **frente ativa** (o card em foco, o **passo atual**, o **próximo passo**, o último commit/PR) — atualizado ao longo da sessão e lido **só** quando ele perguntar.
- **Revisar as pastas `memory/` antigas** (resquício do Claude Code, fora deste acervo) — podem ter planos e conhecimentos importantes. A lista está no doc de acervo (privado).

## Histórico
- **2026-11-30 — migração do acervo:** o acervo antigo (Claude Code, por projeto) foi **copiado** pra cá: 24 planos + 13 conhecimentos, com frontmatter novo; as pastas originais foram arquivadas (`.tar.gz` em `~/Documents/`) e aposentadas. Ficaram de fora as `feedback_*`/`MEMORY.md` (viraram regras/índices) e os arquivos efêmeros.
- **2026-12-04 — dois repos + buckets `personal/work`:** `AGENTS.md` + regras sanitizadas no público (`a2637b1`, `1444baf`, `f365259`); layout migrado (`0c51661`).
- *A premissa antiga — "o `~/.config/opencode/` é versionado" — **não** vale mais: hoje é versionado em pedaços (público × privado).*

## Retomar / descobrir a sessão (backup)
- **Sessão que criou e validou este sistema:** **`ses_e2aeb98efffeRvU9oVOANxQGYg`** → retomar com `opencode -s ses_e2aeb98efffeRvU9oVOANxQGYg`.
  - **Por quê:** se uma sessão **nova** não conseguir continuar o memory system, dá pra **voltar** nesta pelo ID. (O Dalton prefere **sempre abrir sessão nova** — estressa/testa o sistema.)
- **Como descobrir o ID/pasta de qualquer sessão:** a env **`OPENCODE_SESSION_ID`** (`echo $OPENCODE_SESSION_ID`); o resto (dir, título, datas) está no SQLite `~/.local/share/opencode/opencode.db`, tabela **`session_v2`** — ler com o módulo **`sqlite3` do Python** (o CLI `sqlite3` **não** está instalado).
- **`-s` funciona de QUALQUER pasta** (provado 2026-11-30): a sessão é achada **globalmente pelo ID** — o `opencode session list` é **escopado ao projeto** (não acha sessão de outro projeto), mas `-s`/`session export` acham por ID. E a sessão **mantém o próprio `directory`**: continuar de outra pasta roda no dir **da sessão**, não no dir de onde você lançou.
