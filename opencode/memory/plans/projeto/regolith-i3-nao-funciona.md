---
name: regolith-i3-nao-funciona
description: Regolith (i3) não sobe/atende nesta máquina; diagnóstico 2026-12-09 = não está instalado após o upgrade 24.04→26.04.
type: plan
cards: []
repos: [dotfiles]
tags: [regolith, i3, desktop, ubuntu, dotfiles]
updated: 2026-12-10
status: ativo
---

# Regolith (i3) não funciona nesta máquina

## Objetivo
Fazer o regolith (i3) funcionar nesta máquina. Hoje **uso o GNOME**.

## Situação
- **Máquina:** Ubuntu **26.04.1 LTS (resolute)** — antes era 24.04 (noble), ou seja,
  houve **upgrade de release** desde a última tentativa.
- **Nenhum pacote Regolith instalado** (`dpkg -l | grep regolith` vazio), **sem**
  `/etc/regolith`, **sem** keyring, **sem** `/etc/apt/sources.list.d/regolith.*`.
- **`/usr/share/xsessions/` não existe** — só há a sessão Wayland do GNOME
  (`/usr/share/wayland-sessions/ubuntu.desktop`). GDM3 (`50.3`) em Wayland.
- **DOTFILES/i3** intactos: `~/.i3` → `~/.dotfiles/i3`; `~/.config/regolith3` **não
  existe** (a regra está no `install.conf.yaml`).

## Diagnóstico (2026-12-09)
O "não funciona" **agora** é simples: **o Regolith não está instalado**. O
`do-release-upgrade` desabilita repositórios de terceiros e remove os pacotes de
sessão do Regolith — não sobrou nada da instalação 3.4 do noble.

O primeiro release com suporte a 26.04 é o **Regolith 3.5** (`stable resolute v3.5`).
Pacotes confirmados no repo: `regolith-desktop 4.11.0`, `regolith-session-flashback
1.3.1`, `regolith-look-dracula 0.11.0`, `regolith-wm-config 4.13.1`.

Base do X11 presente e sã: `xserver-xorg-core 21.1.22`, `Xorg`, driver
`xserver-xorg-video-nvidia-580` (940MX, `nvidia` carregado) + Intel `i915` (Kaby Lake).
Falta o metapacote `xserver-xorg`/`xinit` — vem como dependência do
`regolith-session-flashback` (dep: `xorg`, `i3-wm`, `gnome-flashback`, `xrescat`).

## Pistas / pendências de config
- **Look pinado em dracula** em `i3/regolith/Xresources`
  (`regolith.look.path: /usr/share/regolith-look/dracula`) → instalar
  **`regolith-look-dracula`**, **não** `-lascaille` (que é o default da doc).
- **`~/.config/regolith3` ausente** → symlink para `~/.dotfiles/i3/regolith/`
  (regra já existe no `install.conf.yaml`; dá para criar na mão).
- **Partials de usuário** em `~/.dotfiles/i3/regolith/i3/config.d/`
  (`80_keybindings.conf`, `99_polybar.conf`, `99_window.conf`) — Regolith 3 lê
  `~/.config/regolith3/i3/config.d/` em ordem alfabética (extensão é irrelevante).
- **Binários que a config espera e não existem:**
  `picom` (ok: vem via `regolith-compositor-picom-glx`), `maim` e `xbacklight`
  (usados em `i3/config`: Print e teclas de brilho — só afetam o i3 puro),
  `gnome-screenshot` (usado em `80_keybindings.conf` no `Print` do Regolith).
  Já instalados: `polybar`, `rofi`, `dunst`, `xfce4-terminal`, `chromium` (snap).
- **`99_polybar.conf`** roda polybar por cima do bar do Regolith (i3xrocks/i3bar) —
  se der bar duplicado/conflito, é aqui que se mexe.
- O "teste local não commitado" citado antes **não existe mais**: `git status` do
  dotfiles está limpo em `i3/`.

## Progresso (2026-12-10, 1ª sessão no Regolith X11)
Instalado (script) e logado em **Regolith on X11**. Ajustes já feitos no dotfiles
(sem commit):

- `zsh/zshenv`: `. ~/.cargo/env` agora é condicional (rust não instalado).
- `i3/regolith/Xresources`: `wm.bar.mode: hide` (mata a barra dupla i3bar/i3xrocks ×
  polybar; o look dracula não define `wm.bar.mode` e o `i3-wm.bar.mode` do xrdb é
  chave legada, ignorada no 3.x).
- `i3/regolith/i3/config.d/80_keybindings.conf`: removido `$mod+v` (menu VPN) —
  duplicava o `split vertical` do `40_workspace-config`; o i3 descartava o do usuário.
  `i3 -C -c /etc/regolith/i3/config` agora sai **sem erros**.
- `i3/polybar/scripts/mic-volume.sh`: reescrito para **`pactl`**.
  **`pacmd` não funciona com PipeWire** (protocolo CLI do daemon PA não é
  implementado pelo `pipewire-pulse`), então instalar `pulseaudio-utils` só resolveu
  o `pactl`.
- Teclado: no Regolith 3.5 (GNOME Flashback) o layout vem do **gsettings**
  (`org.gnome.desktop.input-sources`), **não** do `scripts/setxkbmap.sh`; hoje está
  `us+alt-intl` + `de`. Decisão (2026-12-10): **não mexer agora**.

### 2ª rodada (2026-12-10, ainda sem commit)

- **Terminal (`super+Return`)**: o default do Regolith é `x-terminal-emulator`, que no
  26.04 aponta para o **ptyxis** — e o ptyxis **sai na hora** nesta sessão (exit 0, sem
  janela). Fixado `wm.program.terminal: xfce4-terminal` no `Xresources`.
- **Barra do Regolith**: `mode hide` = barra aparece **enquanto o Super está
  pressionado**; `mode invisible` nunca aparece. Porém o `super+i` (`bar mode toggle`)
  só alterna `dock` ↔ `hide`, **nunca volta** para `invisible` — um `super+i` acidental
  reabria o problema. Solução: removido o pacote **`regolith-i3-i3xrocks`** (é só
  `Recommends` do `regolith-session-flashback`/`regolith-i3-root-config`; simulação
  mostrou 1 pacote, sem cascata). Sem ele: não há bloco `bar {}`, não sobe i3bar,
  some o `super+i`. A chave `wm.bar.mode: invisible` ficou no `Xresources` como no-op
  documentado (protege caso o pacote volte).
- **Atalhos no padrão do dotfiles** (`i3/regolith/i3/config.d/80_keybindings.conf` +
  `Xresources`): `super+space` = rofi janelas (`listpick-wide`), `super+r` = rofi run
  (`listpick`), `super+p` = powermenu do dotfiles. Para liberar as teclas, o ilia apps
  foi para **`super+F12`** (`wm.binding.launcher.app`) e o **resize mode** para
  **`super+u`** (`wm.binding.resize_mode`). `super+ctrl+space` (ilia windows) e
  `super+shift+space` (ilia terminal) seguem como o Regolith os define.
- **`i3 -C` é falso positivo com `set_from_resource`**: o checker **não lê o
  Xresources** (prova: bind de teste com default `ZZTOP` acusou duplicata com
  `$mod+ZZTOP`). Validar atalho **na sessão** (xdotool + janela), não no `-C`.
- **Notificações**: `dunst` rodava **sem `dunstrc`** (tema default, feio). Escolha do
  Dalton: **`xfce4-notifyd`**. `dunst.service` foi **mascarada**
  (`~/.config/systemd/user/dunst.service` → `/dev/null`) e há override de D-Bus em
  `~/.local/share/dbus-1/services/org.freedesktop.Notifications.service`
  (`Exec=/usr/lib/x86_64-linux-gnu/xfce4/notifyd/xfce4-notifyd`), necessário porque o
  `org.knopwob.dunst.service` e o do xfce reivindicam o **mesmo** nome.
- **Screenshot (`Print`)**: `80_keybindings.conf` agora aponta para **`flameshot gui`**
  (toolbar com anotação/copiar). A UI do GNOME Shell **não existe** aqui (sessão é GNOME
  Flashback, sem `gnome-shell`); o `gnome-screenshot -a` que estava lá era o crosshair
  simples. Instalados `xfce4-notifyd` + `flameshot` (33 pacotes, 19,2 MB).
- **Touchpad**: `tap-to-click` já é `true` no gsettings; daemon de gestos do Regolith
  rodando → o `enable-touch-click.sh` do dotfiles **não é necessário** nesta sessão.


## Passo atual
Regolith 3.5 rodando (sessão X11). Fechados: terminal, barra dupla (pacote removido),
`$mod+v`, `mic-volume` (`pactl`), notificações (`xfce4-notifyd`), screenshot
(`flameshot`) e launchers rofi. Falta testar o resto do checklist com o Dalton.

## Próximo passo
1. Dalton testar: `super+Escape` (lock), `super+c` (Settings, já OK), teclas de
   volume/mute + OSD, `super+Tab`/workspace (no Regolith o default é outro).
2. Brilho: só dá para validar com a tampa aberta (hoje `lid: closed` + HDMI-1, o
   `intel_backlight` está em 0). `xbacklight` instalado; se não mexer, ver `brightnessctl`.
3. `super+p` (powermenu) — validar o script `~/.i3/polybar/scripts/powermenu/main.sh`.
4. Override de D-Bus do xfce4-notifyd **versionado** no dotfiles:
   `desktop/dbus/org.freedesktop.Notifications.service` + link no `install.conf.yaml`
   para `~/.local/share/dbus-1/services/` (precedência sobre `/usr/share`, então o
   dunst nem sobe — testado com o `dunst.service` desmascarado; fixado em
   `desktop/README.md`).
5. Ver teclado (us+intl / br+abnt2 via gsettings) quando o Dalton quiser.
6. Fechar: atualizar plano/`current.md` e pedir review para commit (p-01).

## Links
- Instalação: https://regolith-desktop.com/docs/using-regolith/install/
- Upgrade 26.04: https://regolith-desktop.com/docs/howtos/upgrade-ubuntu-to-26-04/
- 3.5 release notes: https://regolith-desktop.com/docs/reference/releases/regolith-3.5-release-notes/
- Customizar i3: https://regolith-desktop.com/docs/howtos/customize-i3-configuration/
