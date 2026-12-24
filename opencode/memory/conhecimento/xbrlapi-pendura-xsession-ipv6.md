---
name: xbrlapi-pendura-xsession-ipv6
description: Tela preta no login X11 (Regolith/i3) quando o xbrlapi do Xsession pendura no connect [::1]:4101 — lo sem ::1 (sysctl 99-disable-ipv6.conf) + IPv6 ativo na wifi; causas, diagnóstico, correção (purge + pin negativo) e linha do tempo.
type: knowledge
visibility: public
repos: [dotfiles]
cards: []
tags: [x11, xsession, gdm, xbrlapi, brltty, ipv6, sysctl, networkmanager, regolith, i3, apt, dotfiles]
updated: 2026-12-24
---

# xbrlapi pendurando o Xsession: tela preta no login X11

> Achado em 2026-12-24 (Ubuntu 24.04, Regolith 3.5 / i3 4.23). Caso real e linha do tempo no
> plano `plans/projeto/regolith-i3-no-ubuntu.md` (34ª rodada); ideia de post em
> `ideias/blogpost-tela-preta-login-x11-xbrlapi.md`.

## Sintoma

Depois do boot, o login em qualquer sessão **X11** (Regolith / i3, inclusive o i3 "with debug
log") fica em **tela preta**: o Xorg sobe, mas nada carrega (sem WM, sem barra, sem wallpaper).
Uma sessão **Wayland** (GNOME) funciona normalmente. O Xorg fica vivo (o log não termina em
crash; só em "Server terminated successfully" quando o usuário desiste) até o reboot/logout.

## O caminho do login X11 (onde ele para)

1. O GDM (Wayland) chama `/usr/libexec/gdm-x-session` e o daemon `gdm3` dispara
   `/etc/gdm3/Xsession "<Exec do .desktop>"` — ex.: `/usr/bin/regolith-session-x11-launch`
   (sessão Regolith) ou `i3-with-shmlog` (sessão i3 "with debug log").
2. `/etc/gdm3/Xsession` faz `command="$@"` (linha 26) e **sourceia** os scripts de
   `/etc/X11/Xsession.d/` em ordem (loop na linha 213) — antes de executar o
   `eval exec $command` (linha 248). O `echo "Setup done, will execute: ..."` (linha 246)
   **não** aparece se algo antes travar.
3. `20x11-common_process-args` (linha 39) seta `STARTUP="$1"` (o Exec); o
   `50x11-common_determine-startup` só preenche um fallback (`x-session-manager` →
   `/usr/bin/gnome-session`, linhas 27–29) se `STARTUP` estiver vazio.
4. O **último** script, `99x11-common_start` (linha 5), faz `exec $STARTUP`. Aí sim começa o
   `regolith-session-x11-launch` → `gnome-session --session=regolith-x11` → systemd user
   `regolith-x11.service` → `regolith-session-x11` → `i3 -c /etc/regolith/i3/config`; ou o
   `i3` da sessão de debug.
5. Consequência: **qualquer script do Xsession.d que bloqueie** segura o login inteiro — o
   Xorg sobe (e fica com a root window preta), mas WM/sessão nunca começam.

## A causa raiz

O script **`/etc/X11/Xsession.d/90xbrlapi`** (pacote `xbrlapi` 6.6-4ubuntu5 — a ponte X ↔
BrlAPI para display braille) executa `/bin/xbrlapi` **em foreground, sem timeout**, no meio
do loop:

```sh
if [ -x "${xbrlapi}" ]; then
  if "${xbrlapi}" 2>/dev/null ; then
    # xbrlapi could connect to BrlAPI, try to start brltty with AtSpi2 driver.
    if [ -x "${brltty}" -a \
         -e "$drivers_directory/libbrlttybba.so" -a \
         -e "$drivers_directory/libbrlttyxa2.so" ]; then
      "${brltty}" -b ba -s no -x a2 -N 2>/dev/null
    fi
  fi
fi
```

O `xbrlapi` tenta conectar ao daemon BrlAPI (que não existe nesta máquina) em três
endereços:

| alvo | resultado |
|---|---|
| unix `/var/lib/BrlAPI/0` | ENOENT (instantâneo) |
| `127.0.0.1:4101` (IPv4) | ECONNREFUSED (instantâneo) |
| `[::1]:4101` (IPv6) | **pendura** — SYN sem resposta, timeout de minutos |

Por que o `::1` pendura: `/etc/sysctl.d/99-disable-ipv6.conf` (imagem, 18/06/2026) tem

```
net.ipv6.conf.all.disable_ipv6 = 1
net.ipv6.conf.default.disable_ipv6 = 1
net.ipv6.conf.lo.disable_ipv6 = 1      # <- lo sem ::1
```

…mas o **NetworkManager reabilita o IPv6 na wifi**: perfil com `ipv6.method: auto` →
`net.ipv6.conf.wlp0s20f3.disable_ipv6 = 0` e um endereço global (ex.: `2804:…` via RA). Com
o `lo` sem `::1` e IPv6 ativo em outra interface, o kernel **não recusa** a conexão a `::1` —
o SYN se perde e o `connect()` fica bloqueado. O `all.disable_ipv6=1` não adianta contra o
que o NM re-habilita por interface.

**Sem IPv6 na wifi** (rede IPv4-only, ou wifi ainda não conectada), o connect ao `::1` falha
rápido (erro de rota/rede) → o `xbrlapi` sai com status ≠ 0 → o `if` do script é falso → o
Xsession segue → a sessão sobe. É por isso que o bug é **intermitente**.

## Diagnóstico (a receita)

1. **Comparar os journals** (o do sistema pede sudo / grupo `systemd-journal` ou `adm`;
   `journalctl -b -N` sem sudo é só o do **usuário**):
   ```sh
   sudo journalctl --system -b -N | grep -E 'gdm-x-session|gnome-session|regolith-x11|Beginning session setup' | grep -vE '\(II\)|\(WW\)|\(==\)'
   ```
   Sintoma: o `gdm-x-session` sobe o Xorg (eDP-1 connected; `(++) using VT number 2`), o
   `/etc/gdm3/Xsession: Beginning session setup...` aparece, os scripts do Xsession.d vão
   até `90x11-common_ssh-agent` — e **nada** de `gnome-session` / `regolith-x11.service` /
   `i3`. O log do Xorg (`~/.local/share/xorg/Xorg.0.log`) só termina em "Server terminated
   successfully" quando o usuário desiste.
2. **Reproduzir num X virtual** (sem derrubar a sessão atual): `Xephyr :98 -screen 1280x800 -ac`
   + rodar `/etc/gdm3/Xsession "<Exec>"` com bus e `XDG_RUNTIME_DIR` isolados
   (`dbus-run-session`, `XDG_RUNTIME_DIR=/tmp/...`) e o trace em fd separado:
   `exec 9>trace.log; BASH_XTRACEFD=9 bash -x /etc/gdm3/Xsession <Exec>`. O trace mostra a
   parada em `++ /bin/xbrlapi`, antes do `exec $STARTUP`.
   - **Não** usar `bash -x` direto: o xtrace vai para o stderr, o `source_with_error_check`
     do GDM captura e dispara o `/etc/gdm3/config-error-dialog.sh` (um zenity) — falso
     positivo de "Error found when loading /etc/profile".
3. **Testar o xbrlapi sozinho:** `timeout 3 /bin/xbrlapi` → `rc=124` (trava);
   `strace -f -e trace=connect,socket /bin/xbrlapi` → ENOENT no unix, ECONNREFUSED no IPv4,
   `connect(::1:4101)` pendurado; em Python: `127.0.0.1:4101` refused em 0.00 s × `::1:4101`
   timeout.
4. **Estado do IPv6:** `sysctl net.ipv6.conf.lo.disable_ipv6 net.ipv6.conf.wlp0s20f3.disable_ipv6`
   (`lo=1`, `wlp=0`), `ip -6 addr show lo` (vazio — sem `::1`) × `ip -6 addr show wlp0s20f3`
   (global `2804:…`), `nmcli -f ipv6.method con show '<perfil>'` (`auto`).
5. **Linha do tempo (por que "funcionava antes"):** cruzar no journal a hora do login
   (`gdm-password.*session opened`) com a hora em que o IPv6 subiu
   (`NetworkManager.*default for IPv6 routing`, `avahi.*wlp.*IPv6` com endereço global):
   - 15/12 (rede só IPv4, `192.168.5.x`) → login 13:41 → funcionou;
   - 24/12 09:38 → login 09:38:57 **antes** da wifi conectar (wifi só às 09:45; IPv6 global
     às 09:48) → funcionou;
   - 24/12 18:09 → IPv6 global 18:09:04, login 18:09:12 → travou;
   - 24/12 18:12 → IPv6 18:12:40, login 18:12:57 → travou;
   - 24/12 18:15 → GNOME Wayland (não passa pelo Xsession) → funcionou.

## Correção

**Definitiva (independe de rede):**
```sh
sudo apt-get purge xbrlapi     # o remove deixa o conffile /etc/X11/Xsession.d/90xbrlapi; o purge tira
```
- O pacote veio em 18/06/2026 como dependência automática do `ubuntu-desktop`
  (`orca` tem `Recommends: xbrlapi`; `brltty` idem) — não é usado.
- **Pin negativo** em `/etc/apt/preferences.d/no-xbrlapi` (com o porquê comentado):
  ```
  Package: xbrlapi
  Pin: release *
  Pin-Priority: -1
  ```
  - `apt-cache policy xbrlapi` → `Installed: (none)`, `Candidate: (none)`;
  - `apt-get -s install xbrlapi` → `E: Package 'xbrlapi' has no installation candidate`;
  - `apt-get -s install --reinstall orca` → não puxa o xbrlapi.
  - (`-1` = "nunca instala" — nem como `Recommends`, nem em upgrade/reinstall.)
- Reforço opcional se alguém instalar o .deb na mão: `dpkg-divert --local --rename --add
  /etc/X11/Xsession.d/90xbrlapi`.

**Raiz do IPv6 (opcional, decidir à parte):** reativar o IPv6 no loopback (tirar
`net.ipv6.conf.lo.disable_ipv6 = 1` de `/etc/sysctl.d/99-disable-ipv6.conf` ou pôr `0`) → o
`::1` volta a existir e o connect dá ECONNREFUSED na hora; qualquer programa que tente `::1`
deixa de pendurar. (O sysctl "desativa IPv6 globalmente", mas o NM reabilita na wifi — a
configuração fica inconsistente.)

**Paliativo (sem remover o pacote):** desabilitar o IPv6 no perfil da rede
(`nmcli con mod '<perfil>' ipv6.method disabled && nmcli con up '<perfil>'`) → sem IPv6 na
wifi o `xbrlapi` falha rápido e o login X11 sobe. "Esquecer" a rede também funciona enquanto
não houver IPv6, mas perde a senha e qualquer rede com IPv6 traz o bug de volta.

## Lições

- Tela preta com **Xorg vivo** no X11 ⇒ desconfiar de **script do Xsession.d** (roda antes do
  `exec $STARTUP`); o Wayland não passa por esse caminho — bom teste de contraste.
- `connect(::1)` **pode pendurar** quando o loopback não tem `::1` mas outra interface tem
  IPv6 — um "desabilita IPv6 globalmente" que o NM reabilita por interface.
- `apt remove` ≠ `apt purge` para conffiles (`/etc/...`); pin negativo (`Pin-Priority: -1`)
  para "nunca mais voltar".
