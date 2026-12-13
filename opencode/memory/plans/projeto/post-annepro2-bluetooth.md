---
name: post-annepro2-bluetooth
description: Post no daltonmatos.com ensinando a diagnosticar e resolver o Anne Pro 2 "conectado mas não digita" no Linux.
type: plan
cards: []
repos: [daltonmatos.com]
tags: [blog, hugo, bluetooth, annepro2, linux, bluez, hid]
updated: 2026-12-12
status: concluido
---

# Post: Anne Pro 2 "conectado" mas sem digitar no Linux

## Objetivo

Escrever e publicar no **daltonmatos.com** um post que conte a investigação do
teclado Anne Pro 2 que ficava `Connected: yes` no BlueZ mas não digitava — e a
receita que resolve (pareamento **interativo com confirmação**, `trust`), com as
evidências e as pistas falsas no meio.

## Contexto

O caso está documentado em
`memory/personal/conhecimento/annepro2-bluetooth-linux.md` (pareamento, BLE MTU
23, firmware BLE 1.5.0, o erro `hid-generic -22` e a resolução). O valor do post
é o **raciocínio**: sintoma → hipóteses → como refutar cada uma → causa.

## Ângulo do post

Uma história de depuração, não só uma receita:

1. **O sintoma**: teclado em BT, `Connected: yes`, `ServicesResolved: yes`,
   `Paired/Bonded: yes`… e nenhuma tecla. O cabo funciona.
2. **Como olhar**: `bluetoothctl info`, `/proc/bus/input/devices` (`Bus=0005`),
   `xinput`, `journalctl -k` (`item fetching failed`, `unbalanced collection`,
   `probe failed -22`).
3. **As pistas falsas** (essa parte é o charme):
   - atualização do kernel (`-44` → `-48`) e do bluez (`0.4` → `0.5`) na mesma
     semana; o boot novo como suspeito;
   - `NoInputNoOutput`/just-works parecendo resolver (`Paired: yes`) sem resolver;
   - `timeout N bluetoothctl scan on` que não inicia a descoberta
     (`bluetoothctl --timeout N scan on` é o certo);
   - a descoberta do adaptador QCA6174 ficando "cega" depois de um pair falho
     (`power off`/`power on`).
4. **A evidência**: `btmon` mostrando `Exchange MTU` (**o teclado declara 23**), a
   leitura do `Report Map` e as falhas ATT (`Request attribute has encountered an
   unlikely error`) — o descritor chegando truncado **por falta de autenticação**.
5. **A causa**: bond criado por script (just-works) vs. pareamento interativo com
   `Confirm passkey ... (yes/no): yes`. O bond autenticado funciona.
6. **A receita final** (comandos) + `trust` + a validação (`Bus=0005`,
   `hid-generic ... BLUETOOTH HID v1.10 Keyboard`).
7. **O que ficou em aberto**: `NoInputNoOutput` × script — o teste controlado.

## O que incluir

- comandos e saídas reais (com o MAC como `<MAC>`; sem dados pessoais);
- o prompt `Confirm passkey (yes/no): yes`;
- a pegadinha do scan e o power cycle do adaptador;
- um "TL;DR" no topo (a receita), com a história depois.

## Estado (2026-12-12)

- Post **aprovado e commitado**: `a3af1aa feat(post): Anne Pro 2 no Linux,
  conectado e sem digitar`, na branch `post/annepro2-bluetooth` (base
  `master`), no clone `~/src/daltonmatos.com`. Arquivo com 282 linhas.
- Ajustes de texto já incorporados: TL;DR em 3 passos (setup do `bluetoothctl`
  com `agent NoInputNoOutput` + `default-agent`, scan com `Fn+2` e **cabo
  desconectado**, `pair` + `Confirm passkey ... yes`, `trust`, `connect`);
  aviso do cabo também na receita e nas lições; seção em aberto reescrita.
- Preview validado com **Hugo 0.88.1 extended** de `/tmp/opencode/hugo088/hugo`
  (o `hugo` do apt, 0.154, **não** compila o tema de 2019), em
  `http://localhost:1313/2026/12/anne-pro-2-no-linux-conectado-pareado-e-sem-digitar/`.
- O tema `hyde-hyde` (gitignored) levou 3 correções para o preview:
  `_internal/google_analytics_async` → `/google_analytics`; campos
  `.Site.GoogleAnalytics`/`.Site.DisqusShortname` desligados; e a expressão
  inválida do `highlight-js.html` (`(not X) and Y` → `or (not (isset ...)) ...`).
- **Publicação adiada** (decisão do Dalton): só depois da modernização do blog
  (`modernizar-blog-daltonmatos`). A modernização foi mergeada na `master`
  (`ae2dd71`), o post está lá e o `docs/` foi regenerado; falta o **commit do
  docs + push** (aguardando OK).

## Publicado (2026-12-12)

- Site novo no ar em **https://daltonmatos.com/** (hugo-coder + Hugo 0.154,
  dark, Monokai); Pages build OK (source `master`/`docs`).
- Post: **https://daltonmatos.com/2026/12/anne-pro-2-no-linux-conectado-pareado-e-sem-digitar/**
- Commit de publicação: `ee471c6 docs: publica o blog no hugo-coder`.

## Links

- Repo: `~/src/daltonmatos.com` (GitHub: `daltonmatos/daltonmatos.com`)
- Conhecimento: `memory/personal/conhecimento/annepro2-bluetooth-linux.md`
- Convenção de branch: `post/<slug>` (já existem `post/mudando-shards-...` etc.)

## Notas

- O repo é um **clone flat** (`.git` na raiz, sem o layout `<repo>/main` da
  p-05) e mora em `~/src/daltonmatos.com`. O clone antigo
  (`~/home-stone/src/contrib/daltonmatos.com`) não é usado. Normalizar é
  opcional; **não** mexer sem o OK do Dalton.
- `hugo` não está instalado; instalação passa pela p-10 (pedir OK).
