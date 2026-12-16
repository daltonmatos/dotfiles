---
name: tokens-no-contexto-por-sessao
description: Como ver quantos tokens estão no contexto de uma sessão do opencode a partir do sessionID — o status da TUI (<leader>s) e o cálculo pela API (último passo = input + cache.read + cache.write), por que session.tokens é acumulado e NÃO é o contexto, e o endpoint /context/usage que ainda não existe no servidor instalado.
type: knowledge
visibility: public
repos: []
cards: []
tags: [opencode, api, sessao, tokens, contexto, compaction, tui, session-id]
updated: 2026-12-16
---

# opencode: quantos tokens estão no contexto de uma sessão

## O que "contexto" quer dizer aqui
Não é o total gasto na sessão — é o **prompt que vai ser enviado no próximo passo**: system
prompt + tools + histórico ativo (o que sobrou depois da última compaction). É esse número que
compara com a janela do modelo e decide quando a compaction dispara.

## Na TUI (sem API)
- **`<leader>s`** (default: **Ctrl+X, s**) → **View status** (`opencode.status`) — mostra
  atividade, modelo e **uso de contexto**.
- No **`opencode mini`**, o rodapé mostra o mesmo com `mini.footer: "show"`.
- Em `cli.json`, `debug.turn_tokens: true` (ou `"verbose"`) mostra o uso por turno.

## Pela API, com o `sessionID`

O tamanho do contexto é o **último passo já contabilizado**: `input + cache.read + cache.write`
da mensagem assistente mais recente que tem `tokens`. (`input` = parte não-cacheada do prompt;
`cache.read` = a parte que veio do cache de prompt; a soma é o prompt inteiro daquele passo.)

```sh
SES=ses_xxxxxxxx

opencode api get "/api/session/$SES/message?order=desc&limit=10" \
| jq '[.data[] | select(.type=="assistant" and .tokens)][0].tokens
      | {input, cache_read: .cache.read, cache_write: .cache.write,
         contexto: (.input + .cache.read + .cache.write)}'
```

Exemplo real (sessão curta, ~10 passos): `{"input": 13454, "cache_read": 80512,
"cache_write": 0, "contexto": 93966}` → **~94k tokens** no contexto.

Variações úteis:
- **O que compõe** o contexto (as mensagens ativas, já considerando compaction):
  `opencode api get "/api/session/$SES/context"` — devolve as mensagens, **sem** contagem de tokens.
- **Só o prompt do próximo passo** já inclui o que foi adicionado depois do último passo
  (tool results novos, sua mensagem nova), então o número é um **piso**, não o valor exato.

## A pegadinha: `session.tokens` NÃO é o contexto
`GET /api/session/{sessionID}` devolve um campo `tokens`, e é tentador ler como "contexto
atual". **Não é**: é o **acumulado da sessão**, somado sobre todos os passos (por isso cresce
sem parar e costuma ter `cache.read` na casa das centenas de milhares/milhões). Confirmado na
prática: a soma dos `tokens` de cada mensagem assistente bate com o `tokens` da sessão.

Resumindo os três números:

| Onde | Campo | Significa |
|---|---|---|
| `GET /api/session/{id}` | `tokens` | **acumulado** da sessão (soma dos passos) |
| `GET /api/session/{id}/message` | `tokens` de **uma** mensagem assistente | uso **daquele passo** (último = contexto) |
| `GET /api/experimental/session/{id}/context/usage` | `estimatedTotal` | contexto, medido (ver abaixo) |

## Interpretar o número
O que importa é a razão com a janela do modelo e o gatilho da compaction
([compaction](https://opencode.ai/docs/compaction/)): `buffer` (default `"15%"`, no mínimo 16k)
é o que fica **livre** — ou seja, a compaction começa em ~85% da janela. Então ~94k num modelo de
128k já está perto do gatilho (~109k), e num de 1M é folgado.

## O endpoint dedicado (ainda não no servidor instalado)
A [API do opencode](https://opencode.ai/docs/build/api) documenta exatamente essa pergunta:

```
GET /api/experimental/session/{sessionID}/context/usage
```

Devolve `estimatedTotal` (contexto estimado), `window.measured` / `window.limit` /
`window.compactionTrigger` (quanto falta até a compaction), `cache`, `media` e a quebra por
**buckets** (system, tools, skills, mcp, codemode, chat…) e por **passo** (`steps[].delta`).
Tem também `?topItems=N` e `?includeText=true`.

**Estado (2026-12-16):** nessa máquina ele responde **404** — o `openapi.json` do servidor que
está rodando (CLI `v2.3.0`, servidor `v2.4.3`) só expõe `/api/session/{sessionID}/context` e
`/api/experimental/session/stats`; não tem `/context/usage` nem `/context/raw`. Ou seja: por
enquanto vale o cálculo do último passo; depois de um `opencode upgrade`, conferir se o
endpoint apareceu (`opencode api get /openapi.json | jq -r '.paths | keys[]' | grep context`).

## Descobrir o `sessionID`
A env **`OPENCODE_SESSION_ID`** (`echo $OPENCODE_SESSION_ID`) dá o da sessão atual; o resto
(dir, título, datas) está no SQLite `~/.local/share/opencode/opencode.db`. Detalhe e como
retomar uma sessão antiga: `opencode-memory-system.md` (`## Retomar / descobrir a sessão`).

## Ver também
- **Sistema de memória** (buckets, `visibility`, versionamento): `opencode-memory-system.md`.
- **Regras/`AGENTS.md` no config**: `opencode-instructions-setup.md`.
