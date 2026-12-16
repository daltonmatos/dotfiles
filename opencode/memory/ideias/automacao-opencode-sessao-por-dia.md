---
name: automacao-opencode-sessao-por-dia
description: Explorar a estrutura de automação do OpenCode (agendamentos que rodam sem modelo) no setup de "uma sessão por dia" — onde o cutuco de uma automação cai na sessão que a criou, e não em qualquer sessão nova.
type: idea
cards: []
repos: []
tags: [opencode, automacao, memoria, sessao, agendamento, daily, watches]
updated: 2026-12-16
---

# Automação do OpenCode × o setup de "uma sessão por dia"

## O que é

O OpenCode tem uma **estrutura de agendamento** (a tool `automation`) que agenda um trabalho pra rodar
sozinho — uma vez (`at`), de tempo em tempo (`every`), por cron (`cron`) ou por **evento** de um MCP
(`event`). O trabalho pode ser:

- **`prompt`** — manda um prompt (com `to` = uma sessão específica ou um subagente);
- **`code`** — um trecho de JS do Code Mode que roda **sem modelo**, num sandbox, podendo chamar só as
  tools **autorizadas na criação**; no fim devolve `{ state?, done?, send? }`;
- **`shell`** — um comando de shell fixo.

O achado desta sessão (16/12): no `code`, o `send: { prompt }` **steer da sessão que criou a
automação** — não existe alvo "a sessão ativa do usuário", e `send` não aceita session id. Na variante
`prompt`, o `to` aceita um **session id explícito** ou um **subagente** (que roda e não reporta).

**Por que isso importa aqui:** o setup é abrir **uma sessão por dia** (às vezes mais) pra exercitar o
sistema de memória. Nesse desenho, uma automação criada na sessão de hoje entrega o cutuco na
**sessão de hoje** — se ela já foi fechada/apagada, o lembrete não chega em lugar nenhum (e não há
como mirar "a próxima sessão"). Ou seja: a automação **não substitui a memória** (`current.md`) como
o mecanismo que sobrevive à sessão.

## Por que pode valer

- O que a automação dá de graça e a memória não: **início sem sessão** (roda sozinha) e **sem
  modelo** (o `code`/`shell` não gasta LLM pra decidir "chegou a hora").
- Candidatos naturais no nosso fluxo: **sweep de watches** ("teve novas?"), **flush/consolidação da
  daily** no fim do dia, e **re-check de pings combinados** (ex.: o do pool do k8s).
- O par `code` (decide barato, sem modelo) + `send` (acorda uma sessão só quando vale) é interessante:
  evita acordar o agente à toa.

## Perguntas em aberto (o que explorar)

- O que acontece **de fato** quando a sessão criadora já não existe na hora do disparo? (`lastOutput`
  registra o erro? o `send` falha silencioso?)
- Vale usar `shell` pra **escrever na memória** sem modelo (ex.: anexar uma linha na daily)? Ou isso
  atropela o julgamento do agente (o "fecho" que decide o que entra)?
- O trigger de **`event`** já funciona pra algum MCP nosso (Slack/GitHub/Jira)? Se sim, "nova mensagem
  na thread X" vira gatilho nativo — e o watch passa a ter um empurrão em vez de poll.
- Dá pra amarrar um **cron de fim de dia** (ex.: 18h dias úteis) que só me cutuca pra **consolidar a
  daily** — e como isso convive com a regra da daily (p-15)?
- Como isso se relaciona com o **`current.md`** (que sobrevive à sessão): o cutuco é *bonus*; a
  pendência de verdade tem que estar na memória.

## Gatilho para retomar

Quando eu quiser automatizar **alguma coisa recorrente** do fluxo de memória — consolidar a daily,
varrer os watches, re-checar um ping combinado — ou quando eu perguntar "dá pra isso rodar sozinho?".
Aí vale desenhar junto com a `p-15` (daily) e revisitar as perguntas em aberto com um teste de verdade.
