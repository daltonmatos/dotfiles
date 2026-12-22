---
name: automacoes-opencode-sessao-criadora
description: Automações do opencode (automation.create) só entregam o resultado na sessão que as criou — como o Dalton abre uma sessão nova por dia, não servem como lembrete; anotar o retorno com data na memória (watch/current.md/daily).
type: knowledge
visibility: public
repos: []
cards: []
tags: [opencode, automacoes, sessoes, memoria, lembretes]
updated: 2026-12-22
---

# opencode: automação só retorna na sessão criadora

## O achado (2026-12-22)

A automação do opencode (`tools.automation.create`, action `code`) roda um script recorrente
sem modelo e pode devolver um `send` (o prompt que "steers the creating session"). Esse retorno
**só chega à sessão que criou a automação**. Como o **Dalton abre uma sessão nova por dia**
(de propósito, para estressar/testar o sistema de memória), a automação **não é efetiva** como
lembrete/ping para uma sessão futura: não há ninguém na sessão antiga para receber o `send`.

Testado em 22/12/2026: uma automação semanal para checar uma thread do Slack foi criada e
**removida no mesmo dia** (`tools.automation.delete`) — o `send` só chegaria à sessão criadora.

## Regra prática

- **Não criar automação** como lembrete/check recorrente enquanto o Dalton troca de sessão
  diariamente.
- **Anotar o compromisso na memória**, com a **data de retorno explícita** (ex.: "retornar em
  29/12/2026"):
  - no **watch** do item (`last_seen_ts`/`last_checked` + nota no corpo);
  - no **`current.md`** (`Próximo passo`);
  - na **daily** do dia.
- Na data marcada, procurar esses compromissos (ex.: `grep` de "retornar em" em
  `memory/*/watches/*.md` e nos `current.md`).

> Uma automação com ação fixa (ex.: chamar um MCP direto) até roda, mas não "acorda" o agente
> na sessão nova nem substitui a memória — e ações externas (Slack/Jira/PR) continuam exigindo
> o OK do Dalton (p-01/p-11).

## Ver também

- **Regra `p-16`** — não criar automação como lembrete entre sessões; anotar o retorno com data na memória.
- `opencode-memory-system.md` — sistema de memória e o porquê de sessão nova.
- `tokens-no-contexto-por-sessao.md` — como ver o contexto de uma sessão.
