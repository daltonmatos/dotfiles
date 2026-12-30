# Regras do Dalton — índice

> Regras em `~/.config/opencode/rules/`, em dois buckets: `personal/` e `work/` (cada um
> linkado do seu repo privado; a máquina pessoal não tem o `work/`). O opencode carrega via
> `opencode.json` → `instructions` (`rules/*/*.md`) — **o texto completo de cada regra já está
> no contexto**.
>
> O **detalhe do sistema** (os três repos, versionamento, hierarquia) está
> no conhecimento `opencode-memory-system`, em `memory/personal/conhecimento/`.

## A REGRA (a mais importante): review do Dalton antes de commitar (p-01)

**NUNCA** `git commit`/`git push`/`gh pr create`/`gh pr edit` sem o OK explícito do Dalton **depois**
de ele revisar no editor — mostrar o diff e ouvir "confirma" **não** é o OK, e vale igual para texto
externo (PR/Jira/Slack). Detalhe: `rules/personal/p-01-review-antes-de-commitar.md`.

## Ao criar uma regra nova

Prefixo `p-` nas **pessoais** (bucket `personal/`) e `w-` nas de **trabalho** (bucket
`work/`). A numeração é **independente por bucket**
(cada um começa em `01`), então o que identifica a regra é o **key** (`p-01`, `w-02`).
O **H1** do arquivo e as **referências** entre regras usam esse key: `# p-07. Respostas`,
`# w-02. …`; cite outra regra como `(p-01)`, `(w-02)` — **nunca "regra N"** (o número
sozinho colide entre os buckets: `p-01` e `w-01` são regras diferentes).

**Direção das referências:** uma regra `w-*` pode citar `p-*` (e outra `w-*`); uma regra
**`p-*` NUNCA cita `w-*`** — a máquina pessoal não monta o `work/`, então a referência
ficaria pendurada. Se a `p-*` precisa do conteúdo, escreva-o nela (sem apontar pra `w-*`).

## Skills (versionadas)

As **skills** do opencode vivem nos repos privados de memória, com o mesmo split personal × work: `~/.memory/personal/skills/` e `~/.memory/work/skills/`, linkadas em `~/.config/opencode/skills/{personal,work}`. O **ID** é a pasta que tem `SKILL.md` (o `personal/`/`work/` não entra no ID) e os arquivos de apoio (`scripts/`, `references/`) moram dentro da pasta da skill. **Agentes** não são versionados (uso raro; decisão de 29/12 — sem `agents/` nos repos de memória).

> **Regra de ouro: skill nova só aparece pro opencode depois de reiniciar o processo.** O scan das skills roda no **boot**; sessão nova no mesmo processo reusa a lista em cache — a skill criada depois não entra no `available_skills` (o agente nem tenta carregá-la, e não é problema de descrição/gatilho). Crie a skill, feche e reabra o opencode, e **só então** valide numa sessão nova. (Achado em 2026-12-21; detalhe no doc do sistema, `## Skills`.)

## Memórias (NÃO ler automaticamente)

Planos de card, planos de projeto, ideias, **watches** (itens externos acompanhados),
**dailies** (o registro do dia) e conhecimentos globais ficam em `~/.config/opencode/memory/`,
em dois buckets privados: `personal/` e `work/` (a máquina pessoal só tem o `personal/`).
**Plano de card só existe no `work/`** (é do Jira); os demais podem estar nos dois.

> **Ao criar/atualizar um conhecimento** — ou ao mexer na **estrutura/convenção** da memória
> — **leia antes** o doc do sistema (`memory/personal/conhecimento/opencode-memory-system.md`):
> é onde estão o porquê e as convenções (buckets). **Plano não precisa** — as
> regras dele estão aqui embaixo.

> **Não leia esses arquivos no início da sessão.** Leia-os **só** quando o usuário pedir algo ligado a um card/tema específico (ex.: "o plano do PROJ-123", "como faço o auth do serviço X em staging").
>
> Para **localizar barato** (sem engordar o contexto), **não** faça `read` em vários arquivos "pra ver":
> - **Listar os cards com plano** → `ls`/`glob` em `memory/*/plans/card/`: **os nomes dos arquivos são os CARD-KEYs** (não leia os `<CARD-KEY>.md`).
> - **Card em foco** → vá **direto** no path `memory/*/plans/card/<CARD-KEY>.md` e leia o arquivo.
> - **Listar os projetos com plano** → `ls`/`glob` em `memory/*/plans/projeto/`: **o nome do arquivo é o slug** (não leia os `.md`). Projeto em foco → `memory/*/plans/projeto/<slug>.md`.
> - **Listar as ideias** → `ls`/`glob` em `memory/*/ideias/` (o nome do arquivo é o slug).
- **Listar os dailies** → `ls`/`glob` em `memory/*/daily/` (o nome do arquivo é a data `YYYY-MM-DD`); pra um dia específico, vá direto no path. Resumo de uma semana = leia os `daily/*.md` do intervalo.
> - **Listar os watches** → `ls`/`glob` em `memory/*/watches/` (nome do arquivo = slug); filtre por `kind`/`last_checked` com `grep` no frontmatter.
> - **Buscar conhecimento por tema/repo** → **`grep` no frontmatter** (`tags:`, `description:`, `repos:`, `cards:`) em `memory/*/conhecimento/*.md`; leia **só o arquivo que casar** — e só quando o usuário quiser o conteúdo. Pra um "você tem conhecimento sobre X?", **o `grep` já responde** (não precisa abrir o arquivo).
> - **"Com quem falar sobre X" / canal, time ou pessoa** → é conhecimento **nosso**, não web: `grep` em `memory/*/conhecimento/*.md` e ler o arquivo que casar **antes** de ir pra docs/GitHub/Discord/web.

### Hierarquia × memória

- Para **quem é filho de quem** (a árvore do épico, "o que falta"), a fonte é o **Jira** (busca por `parent = <CARD-KEY>`). A memória **não** enumera filhos — **sem acesso ao Jira na sessão, avise**, não invente a árvore.
- `grep 'cards:.*<CARD-KEY>'` responde **"o que temos sobre esse card/épico"** — e só conhece os cards que **têm plano** (os sem plano não aparecem).

### Criar / atualizar

- **Plano de card:** ao começar a trabalhar num card, crie `memory/work/plans/card/<CARD-KEY>.md` (`<CARD-KEY>` = a chave do Jira). Puxe o contexto do card (Jira) e escreva: objetivo, impedimentos, tarefas, links. Enquanto o card estiver aberto, **atualize esse mesmo arquivo** (não crie outro).
- **Plano de projeto:** ao começar um projeto pessoal (não-card), crie `memory/{personal,work}/plans/projeto/<slug>.md` (slug kebab-case = **nome do arquivo**; não repetir em campo). Objetivo, tarefas, próximo passo, links, e `status` no frontmatter. Enquanto o projeto estiver aberto, **atualize esse mesmo arquivo**.
- **Ideia:** para registrar algo que **ainda não** virou tarefa nem projeto, crie `memory/{personal,work}/ideias/<slug>.md` — template mínimo (o que é, por que pode valer, gatilho pra retomar), **sem** tarefas nem próximo passo. Promover = **mover o arquivo**: `ideias/x.md` → `plans/projeto/x.md` (troca `type: idea` → `type: plan` e adiciona `status`).
- **Watch:** pra **acompanhar um item externo** (thread/canal do Slack, PR, issue, Jira, página), crie `memory/{personal,work}/watches/<slug>.md` (`type: watch`): `kind` (`slack-thread`|`slack-channel`|`github-pr`|`github-issue`|`jira`|`generic`), `url`, **âncoras do `kind`** (`slack-thread` = `slack.channel_id`+`slack.thread_ts`; `slack-channel` = `slack.channel_id`; `github-*` = `repo`+`number`; `jira` = `key`; `generic` = só `url`), `status` (`ativo`|`arquivado`), `last_seen_ts` (âncora do último item **visto**; por `kind`; ausente no `generic`), `last_checked` (ISO, quando olhei por último) e `retorno` (opcional, `YYYY-MM-DD` — data do próximo checkpoint; ver `p-16`). Slug: `slack-thread`/`slack-channel`/`generic` = tópico (no `generic`, o título da página em kebab-case); `github-*` = `<repo>-pr<num>`/`<repo>-issue<num>`; `jira` = a `<KEY>`.
- **Daily:** pra **registrar o dia** (o que foi feito), crie `memory/work/daily/<YYYY-MM-DD>.md` (`type: daily`; `name` = a data) — é **síntese derivada** (a fonte é o plano/PR), **1 arquivo por dia**, **sob demanda** (**buracos ok**). Cada item fecha com os **ponteiros** (o plano `plans/card/<KEY>.md` + os links de PR/thread/watch) — o daily é um **índice navegável** do dia. **Bucket: sempre `work/`** (ver `p-15`), salvo pedido explícito do Dalton pra `personal/`. Resumo de uma semana = leia os `daily/*.md` do intervalo.
- **Discriminador:** `card` = tem Jira; `projeto` = comprometido, sem Jira, tem próximo passo; `ideia` = **não** comprometido, sem execução; `watch` = **ponteiro** pra item externo que se acompanha (não é trabalho meu); `daily` = **registro datado** do dia (o eixo é a **data**). Na dúvida projeto × ideia, a pergunta é "vou trabalhar nisso agora?": não → ideia.
- **Sub-card:** cada card (o sub incluído) tem o seu próprio `<CARD-KEY>.md`. Registre o **pai** numa linha `**Pai:** <CARD-KEY>` (no topo) **e** inclua **os dois** em `cards:` — assim `grep 'cards:.*<pai>'` acha o pai e os filhos de uma vez.
- **Conhecimento:** quando surgir um achado/receita **transversal** (não preso a um card), crie `memory/{personal,work}/conhecimento/<slug>.md` (slug em kebab-case, ex.: `auth-servico-x-stg.md`) — `work/` se citar trabalho, `personal/` se for genérico. **Na dúvida entre pessoal e trabalho, PERGUNTE ao Dalton.** Se já houver um sobre o tema, **atualize** em vez de duplicar.
- **Nunca** crie memória fora do `memory/` (nem no repo, nem no lugar antigo do Claude).
- **Artefato citado pela memória não mora no `/tmp`** — ver `p-14` (conhecimento versionado dentro da memória; runtime num dir estável do usuário).
- **Frontmatter obrigatório**: `name` (slug), `description` (1 linha), `type` (`plan`|`knowledge`|`idea`|`watch`|`daily`), `cards` (lista; vazia nos não-card), `repos` (lista), `tags` (lista), `updated` (YYYY-MM-DD). **Só nos planos não-card e nos watches**, também `status` (planos: `ativo`|`pausado`|`concluido`|`abandonado`; watches: `ativo`|`arquivado`) — plano de card não precisa (o Jira tem). **Só nos watches**, também `kind`, `url`, `last_checked`, `last_seen_ts` (por `kind`), `retorno` (opcional, `YYYY-MM-DD` — data do próximo checkpoint, p-16) e as **âncoras do `kind`**.
  - **Matriz por tipo:** `knowledge` → sem campo extra (o bucket é o path); `plan` de card → `cards: [<KEY>]`, sem `status`; `plan` de projeto → +`status`, `cards: []`; `idea` → sem `status`, `cards: []`; `watch` → +`kind`/`url`/`last_checked`/`last_seen_ts` (por `kind`)/`retorno`/âncoras do `kind`; `daily` → sem `status`, `cards: []`. Tabela completa: doc do sistema, `## Campos do frontmatter`.
  - **Valores em prosa (`description` etc.) SEMPRE entre aspas simples:** `description: 'texto livre'` (`'` interno vira `''`). Sem aspas o YAML quebra com `: ` (dois-pontos+espaço) no meio do texto ou valor começando com `[`/`{` — o opencode lê linha-a-linha e passa, mas parser estrito falha (37/124 em 28/12).
- **Na dúvida** entre *card-tied* (plano), *projeto*, *ideia*, *watch* e *conhecimento*: **pergunte** ao Dalton antes de criar.
- Ao **criar/atualizar**, mostre o **path** e o **conteúdo** ao Dalton (pra ele conferir).

### Card × plano (sincronizar)

- O **plano local** (`memory/work/plans/card/<CARD-KEY>.md`) é a **fonte da verdade**; o **card do Jira** é a **vista do time**.
- O plano tem **2 partes**: no **topo**, a parte **team-facing** (objetivo, impedimentos, decisões, tarefas, links); no **fim**, a parte **interna** (worktree, comandos locais, notas do agente).
- Quando o Dalton pedir *"atualize o card com o plano local"*, a **descrição do card** deve ficar **igual à parte team-facing do plano** (substituindo o que estava) — **não** um resumo.
- A parte **interna** fica **só no plano**; **nunca** vai pro card.
- Toda mudança relevante entra **primeiro no plano**; o card só é atualizado **sob pedido**. Não invente no card o que não está no plano.

### Watches (`watches/`) — acompanhar itens externos

Um `watch` é um **ponteiro curado** pra algo externo (thread/canal do Slack, PR, issue, Jira, página) — `type: watch`, com `kind`, `url`, as **âncoras do `kind`** e **dois tempos** (`last_seen_ts`, `last_checked`).

- **Campos de tempo:** `last_seen_ts` = âncora do **último item visto** (o que já foi lido; formato por `kind` — no `slack-thread`, o ts da mensagem; no `slack-channel`, o ts da última mensagem vista); `last_checked` = quando o agente **olhou por último** (ISO). Numa checagem os dois avançam. (São coisas diferentes: uma thread movimentada que você nunca abre tem `last_seen_ts` recente, mas `last_checked` velho.)
- **`retorno` (opcional, `YYYY-MM-DD`):** data em que precisamos **olhar o watch de novo** (compromisso de cobrança — `p-16`). É a **fonte do grep**: `grep -rn '^retorno:' memory/*/watches/*.md` — sem depender da prosa ("retorno em" × "retorno na"). Ao mudar a data, atualize campo **e** nota no corpo.
- **"link da thread/PR/página sobre X"** → `grep` no frontmatter (`description`/`tags`/`repos`/`kind`) em `memory/*/watches/*.md` → devolva a `url`.
- **"teve novas na <Y>?"** → ache o `.md`, leia pelo `kind` e reporte o que veio **depois** de `last_seen_ts`; ao final **atualize** `last_seen_ts` (nova última) e `last_checked` (agora). **Postar na thread também atualiza** (a tua mensagem vira a "última vista") — ver `p-11`.
- **"não vejo há >N dias"** → `grep last_checked` em `memory/*/watches/*.md` + filtro de data.
- **MCP:** ler um watch usa a integração do `kind` (**Slack**, **GitHub**, **Jira**). Se o MCP faltar, vale a **`p-13`** (avise e não invente): devolva só o `url` que já está no arquivo.

### Frentes ativas (`current.md`) — "o que temos pra fazer?"

Cada bucket tem um **`current.md`** (`memory/personal/current.md` e `memory/work/current.md`) com as **frentes ativas** daquele bucket (card ou projeto — **ideia não é frente**; passo atual, próximo passo, último commit/PR). É um **ponteiro**; a fonte da verdade é o `<CARD-KEY>.md`.

- Quando o Dalton perguntar **"o que temos pra fazer?" / "onde paramos?" / "o que vem?"**, leia **os dois** `current.md` e liste **todas** as frentes, dizendo de qual bucket veio (pessoal × trabalho). Arquivo ausente = bucket sem frente (ignore).
- **Mantenha o `current.md` do bucket relevante atualizado** ao longo da sessão: registre a frente ao começar/avançar/bloquear; ao fechar o card, remova a frente.
- **Sem frontmatter** (não é acervo): só o cabeçalho e a linha `> Atualizado: <data>`.
- **Formato de cada frente** (sempre igual):
  - **Cabeça:** `- **<KEY|slug>** — <título curto> · **<status>** (<tipo>[, pai]).`
  - **Campos** (sub-bullets): `Passo atual:` · `Próximo passo:` · `Fonte:` · `Último commit/PR:`.
  - `status` = o do **Jira** (card) ou o do **frontmatter** (projeto: `ativo`/`pausado`/`concluido`/`abandonado`).
  - `Fonte` aponta o `<CARD-KEY>.md` (card) ou o `.md` do projeto.
  - Sem frentes: `_(nenhuma frente ativa)_`.
