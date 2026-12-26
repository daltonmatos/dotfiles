---
name: blogpost-tela-preta-login-x11-xbrlapi
description: Ideia de post contando a tela preta no login X11 (Regolith/i3) causada pelo xbrlapi pendurado no connect ::1 — com o sysctl de IPv6 furado — e a solução (purge + pin negativo do apt).
type: idea
cards: []
repos: [dotfiles]
tags: [blog, blogpost, x11, xsession, gdm, regolith, i3, xbrlapi, brltty, ipv6, sysctl, networkmanager, apt, dotfiles]
updated: 2026-12-24
---

# Post: tela preta no login X11 — o xbrlapi, o ::1 e o Xsession

## O que é

Um post para o blog pessoal contando o incidente de 24/12/2026: depois de um boot, o login
nas sessões **X11** (Regolith e i3 "with debug log") ficava em **tela preta** (o Xorg sobe,
nada carrega), enquanto o GNOME Wayland funcionava. A investigação, a causa raiz e a
correção.

O fio do post, na ordem desejada:

1. **O sintoma:** login nas duas sessões X11 → tela preta, sem WM, sem barra, sem wallpaper;
   Wayland ok. O "de manhã funcionava" (o usuário jura que não mudou nada) — o gancho de que
   algo intermitente/de timing está por trás.
2. **O que os logs mostram (e o que não mostram):** o Xorg sobe igual aos boots que
   funcionavam (eDP-1 connected, HDMI-1 disconnected, `VT number 2`); o
   `/etc/gdm3/Xsession` começa, os scripts do `Xsession.d` vão até o `90x11-common_ssh-agent`
   e param — nenhum `gnome-session`, `regolith-x11.service` ou `i3` no journal. O Xorg fica
   vivo (root window preta) até o reboot. O contraste: Wayland não passa pelo Xsession.
3. **O culpado:** reprodução num X virtual (Xephyr) + trace (`BASH_XTRACEFD`) → parada em
   `/etc/X11/Xsession.d/90xbrlapi`, que roda `/bin/xbrlapi` em foreground **antes** do
   `exec $STARTUP` (`99x11-common_start`). O `xbrlapi` é a ponte X ↔ BrlAPI (display braille,
   pacote `xbrlapi`, do `ubuntu-desktop`/`orca`) e tenta o daemon BrlAPI: unix `/var/lib/BrlAPI/0`
   (ENOENT), IPv4 `127.0.0.1:4101` (refused na hora), IPv6 `[::1]:4101` — **pendura**.
4. **O plot twist do IPv6 (por que o ::1 pendura):** `/etc/sysctl.d/99-disable-ipv6.conf`
   (da imagem, 18/06) tem `net.ipv6.conf.lo.disable_ipv6 = 1` (o `lo` sem `::1`), mas o
   NetworkManager reabilita o IPv6 na wifi (`ipv6.method: auto` → `wlp0s20f3.disable_ipv6 = 0`,
   endereço global `2804:…`). Com `::1` ausente no `lo` e IPv6 ativo na wifi, o kernel não
   recusa o connect ao `::1` → SYN no vazio → timeout de minutos (o `xbrlapi` não tem
   timeout). Sem IPv6 na wifi, o connect falha rápido → o `xbrlapi` sai → o Xsession segue.
5. **Por que "funcionava antes":** era timing/rede — o login X11 só trava quando acontece
   **depois** do IPv6 da wifi subir. Linha do tempo: 15/12 (rede só IPv4) ok; 24/12 09:38
   (login 09:38:57, wifi só às 09:45, IPv6 global às 09:48) ok; 24/12 18:09 (IPv6 global
   18:09:04, login 18:09:12) travou; 18:12 idem; 18:15 GNOME Wayland (não passa pelo Xsession)
   ok.
6. **A correção:** `sudo apt-get purge xbrlapi` — o `remove` deixava o **conffile**
   `/etc/X11/Xsession.d/90xbrlapi`; o `purge` tira — + **pin negativo** em
   `/etc/apt/preferences.d/no-xbrlapi` (`Package: xbrlapi` / `Pin: release *` /
   `Pin-Priority: -1`, com o porquê comentado) para nunca voltar (nem como `Recommends` do
   `orca`/`ubuntu-desktop`). Verificação: `apt-cache policy xbrlapi` (`Installed: (none)`,
   `Candidate: (none)`), `apt-get -s install xbrlapi` ("no installation candidate"),
   `--reinstall orca` não puxa. E a raiz opcional: reativar o IPv6 no `lo` (tirar o
   `lo.disable_ipv6 = 1`) → o `::1` volta a dar refused na hora; qualquer programa que tente
   `::1` deixa de pendurar.
7. **Lições / kit de diagnóstico:** o caminho do login X11 (GDM → `/etc/gdm3/Xsession` →
   `Xsession.d` → `99x11-common_start` → `gnome-session`/`i3`); o que é BrlAPI/brltty/xbrlapi;
   `apt remove` × `purge` (conffile); pin negativo (`-1`) do apt; `connect(::1)` pendurado com
   loopback sem IPv6; `journalctl --system` × journal do usuário; reprodução no Xephyr com
   `BASH_XTRACEFD`; `timeout 3 /bin/xbrlapi` e `strace` no connect.

## Conhecimento técnico

O achado completo (com `arquivo:linha`, trecho do `90xbrlapi`, evidências do `strace`/teste
em Python, estado sysctl × NetworkManager, linha do tempo por boot e receita de
correção/verificação) está em:

- `conhecimento/xbrlapi-pendura-xsession-ipv6.md`

No plano do regolith: `plans/projeto/regolith-i3-no-ubuntu.md` (34ª rodada) e a nota no
runbook `regolith-install-quicknotes.md` §9.

## Por que pode valer

- É um "tela preta" com causa improvável e didática: um script de acessibilidade (braille)
  antigo, o loopback sem `::1`, o IPv6 que o NetworkManager reabilita por baixo de um sysctl
  que diz "desativa IPv6 globalmente", e um `connect()` que **pendura** em vez de recusar.
- Tem método de diagnóstico reutilizável: contraste X11 × Wayland, journal do sistema × do
  usuário, reprodução num X virtual com trace em fd separado, `timeout 3 /bin/xbrlapi`,
  `strace` no connect.
- As lições de apt (`remove` × `purge`, pin `-1`) servem para qualquer um que já se perguntou
  "como faço esse pacote nunca voltar".


## Dúvidas que podem ser uteis resonder

- Porque mesmo com o ipv6 desligado no lo (loopback) o SYN fica no vazio por causa de ua interface wifi com ipv6 ativado? Porque uma coisa influencia na outra? Não dar o connectin refused imediato no [::1]:4141 é uma falha do kernl?
- Se temos a opção ipv6.method: auto significa que podemos ter uma config fixa que desabilita o ipv6 em todas as interfaces wifi atuais e futuras?
- Faz sentido considerar que o script de inicialização do brlapi está errado? Conectar sem timeout, no geral, é uma má pratica, certo?



## Gatilho para retomar

Quando o Dalton quiser escrever o próximo post (depois do do `monitor-input-switch`) ou
contar a história do "por que a tela ficou preta". O caso está resolvido e verificado em
24/12/2026 (login X11 volta mesmo com IPv6 ativo — o `xbrlapi` não existe mais).
